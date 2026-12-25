/* Semantics follow SDL_GPU so that callers need no changes. Commands execute
 * immediately on the calling thread. Vertex shaders flip Y, which keeps row 0 of
 * every texture at the top (as on Vulkan); only presentation flips back. */
#include <SDL3/SDL.h>
#include <SDL3/SDL_gpu.h>
#include <GLES3/gl32.h>
#include <map>
#include <string>
#include <utility>
#include <array>
#include <map>
#include <vector>
#include "mikupan_glgpu.h"
#include "mikupan_glgpu_impl.h"

#define GL_FUNCS(X) \
    X(glActiveTexture) X(glAttachShader) X(glBindBuffer) X(glBindBufferBase) X(glBindBufferRange) \
    X(glBindFramebuffer) X(glBindSampler) X(glBindTexture) \
    X(glBindVertexArray) X(glBindVertexBuffer) X(glBlendColor) \
    X(glBlendEquationSeparate) X(glBlendFuncSeparate) X(glBlitFramebuffer) \
    X(glBufferData) X(glBufferSubData) X(glMapBufferRange) X(glUnmapBuffer) X(glClearBufferfi) X(glClearBufferfv) \
    X(glClearBufferiv) X(glColorMask) X(glCompileShader) \
    X(glCopyImageSubData) X(glCreateProgram) X(glCreateShader) X(glCullFace) \
    X(glDeleteBuffers) X(glDeleteFramebuffers) X(glFenceSync) X(glClientWaitSync) X(glDeleteSync) X(glFlush) X(glDeleteProgram) X(glDeleteSamplers) \
    X(glDeleteShader) X(glDeleteTextures) X(glDepthFunc) X(glDepthMask) \
    X(glDepthRangef) X(glDisable) X(glDisableVertexAttribArray) \
    X(glDrawArraysInstanced) X(glDrawElementsInstancedBaseVertex) X(glEnable) \
    X(glEnableVertexAttribArray) X(glFramebufferTexture2D) X(glFrontFace) \
    X(glGenBuffers) X(glGenFramebuffers) X(glGenSamplers) X(glGenTextures) \
    X(glGenVertexArrays) X(glGetError) X(glGetProgramInfoLog) \
    X(glGetProgramiv) X(glGetShaderInfoLog) X(glGetShaderiv) \
    X(glGetUniformLocation) X(glLinkProgram) X(glPixelStorei) \
    X(glPolygonOffset) X(glReadPixels) X(glSamplerParameterf) \
    X(glSamplerParameteri) X(glScissor) X(glShaderSource) X(glStencilFunc) \
    X(glStencilFuncSeparate) X(glStencilMask) X(glStencilOpSeparate) \
    X(glTexBuffer) X(glTexParameteri) X(glTexStorage2D) X(glTexSubImage2D) \
    X(glUniform1i) X(glUseProgram) X(glVertexAttribBinding) \
    X(glVertexAttribFormat) X(glVertexAttribIFormat) \
    X(glVertexBindingDivisor) X(glViewport)

namespace
{
struct
{
#define DECLARE(n) decltype(&::n) n;
    GL_FUNCS(DECLARE)
#undef DECLARE
} gl;

struct Buffer { GLuint id, view; Uint32 size; };
struct Transfer { std::vector<Uint8> data; };
struct Texture
{
    GLuint id;
    SDL_GPUTextureFormat format;
    int w, h, levels;
};
struct Sampler { GLuint id; };
struct Shader { std::string source; bool vertex; };
struct Pipeline
{
    GLuint program;
    std::vector<SDL_GPUVertexAttribute> attributes;
    std::vector<SDL_GPUVertexBufferDescription> streams;
    GLenum mode;
    SDL_GPURasterizerState raster;
    SDL_GPUDepthStencilState depth;
    SDL_GPUColorTargetBlendState blend;
};

SDL_Window *window;
SDL_GLContext context;
GLuint vao, draw_fbo, read_fbo, ubo[2][4], depth_sampler;
/* One framebuffer per render target {colour, level, depth}. Reattaching a
 * shared one makes Mali revalidate it and flush between passes. */
std::map<std::array<GLuint, 3>, GLuint> pass_fbos;
GLuint last_pass_fbo;
Texture swapchain;
bool present_pending;
int presented, swap_interval = 1;
void (*stable_callback)(void);
std::map<std::pair<std::string, std::string>, GLuint> programs;

/* State between bind and draw. */
const Pipeline *pipeline;
SDL_GPUBufferBinding streams[8];
SDL_GPUBufferBinding indices;
int index_size = 2;
unsigned enabled_attributes;

char dummy; /* address used for the handles that carry no state */
template <class T> T *Dummy() { return reinterpret_cast<T *>(&dummy); }

Buffer *Get(SDL_GPUBuffer *p) { return reinterpret_cast<Buffer *>(p); }
Texture *Get(SDL_GPUTexture *p) { return reinterpret_cast<Texture *>(p); }
Transfer *Get(SDL_GPUTransferBuffer *p)
{
    return reinterpret_cast<Transfer *>(p);
}

bool IsDepth(SDL_GPUTextureFormat f)
{
    return f == SDL_GPU_TEXTUREFORMAT_D16_UNORM
           || f == SDL_GPU_TEXTUREFORMAT_D24_UNORM
           || f == SDL_GPU_TEXTUREFORMAT_D32_FLOAT
           || f == SDL_GPU_TEXTUREFORMAT_D24_UNORM_S8_UINT
           || f == SDL_GPU_TEXTUREFORMAT_D32_FLOAT_S8_UINT;
}
bool HasStencil(SDL_GPUTextureFormat f)
{
    return f == SDL_GPU_TEXTUREFORMAT_D24_UNORM_S8_UINT
           || f == SDL_GPU_TEXTUREFORMAT_D32_FLOAT_S8_UINT;
}
bool IsBGRA(SDL_GPUTextureFormat f)
{
    return f == SDL_GPU_TEXTUREFORMAT_B8G8R8A8_UNORM
           || f == SDL_GPU_TEXTUREFORMAT_B8G8R8A8_UNORM_SRGB;
}

GLenum Internal(SDL_GPUTextureFormat f)
{
    switch (f)
    {
    case SDL_GPU_TEXTUREFORMAT_R8G8B8A8_UNORM:
    case SDL_GPU_TEXTUREFORMAT_B8G8R8A8_UNORM: return GL_RGBA8;
    case SDL_GPU_TEXTUREFORMAT_R8G8B8A8_UNORM_SRGB:
    case SDL_GPU_TEXTUREFORMAT_B8G8R8A8_UNORM_SRGB: return GL_SRGB8_ALPHA8;
    case SDL_GPU_TEXTUREFORMAT_R8_UNORM: return GL_R8;
    case SDL_GPU_TEXTUREFORMAT_D16_UNORM: return GL_DEPTH_COMPONENT16;
    case SDL_GPU_TEXTUREFORMAT_D24_UNORM: return GL_DEPTH_COMPONENT24;
    case SDL_GPU_TEXTUREFORMAT_D32_FLOAT: return GL_DEPTH_COMPONENT32F;
    case SDL_GPU_TEXTUREFORMAT_D24_UNORM_S8_UINT: return GL_DEPTH24_STENCIL8;
    case SDL_GPU_TEXTUREFORMAT_D32_FLOAT_S8_UINT: return GL_DEPTH32F_STENCIL8;
    default: return 0;
    }
}

GLenum Compare(SDL_GPUCompareOp op)
{
    switch (op)
    {
    case SDL_GPU_COMPAREOP_NEVER: return GL_NEVER;
    case SDL_GPU_COMPAREOP_LESS: return GL_LESS;
    case SDL_GPU_COMPAREOP_EQUAL: return GL_EQUAL;
    case SDL_GPU_COMPAREOP_LESS_OR_EQUAL: return GL_LEQUAL;
    case SDL_GPU_COMPAREOP_GREATER: return GL_GREATER;
    case SDL_GPU_COMPAREOP_NOT_EQUAL: return GL_NOTEQUAL;
    case SDL_GPU_COMPAREOP_GREATER_OR_EQUAL: return GL_GEQUAL;
    default: return GL_ALWAYS;
    }
}

GLenum StencilOp(SDL_GPUStencilOp op)
{
    switch (op)
    {
    case SDL_GPU_STENCILOP_ZERO: return GL_ZERO;
    case SDL_GPU_STENCILOP_REPLACE: return GL_REPLACE;
    case SDL_GPU_STENCILOP_INCREMENT_AND_CLAMP: return GL_INCR;
    case SDL_GPU_STENCILOP_DECREMENT_AND_CLAMP: return GL_DECR;
    case SDL_GPU_STENCILOP_INVERT: return GL_INVERT;
    case SDL_GPU_STENCILOP_INCREMENT_AND_WRAP: return GL_INCR_WRAP;
    case SDL_GPU_STENCILOP_DECREMENT_AND_WRAP: return GL_DECR_WRAP;
    default: return GL_KEEP;
    }
}

GLenum Factor(SDL_GPUBlendFactor f)
{
    switch (f)
    {
    case SDL_GPU_BLENDFACTOR_ONE: return GL_ONE;
    case SDL_GPU_BLENDFACTOR_SRC_COLOR: return GL_SRC_COLOR;
    case SDL_GPU_BLENDFACTOR_ONE_MINUS_SRC_COLOR: return GL_ONE_MINUS_SRC_COLOR;
    case SDL_GPU_BLENDFACTOR_DST_COLOR: return GL_DST_COLOR;
    case SDL_GPU_BLENDFACTOR_ONE_MINUS_DST_COLOR: return GL_ONE_MINUS_DST_COLOR;
    case SDL_GPU_BLENDFACTOR_SRC_ALPHA: return GL_SRC_ALPHA;
    case SDL_GPU_BLENDFACTOR_ONE_MINUS_SRC_ALPHA: return GL_ONE_MINUS_SRC_ALPHA;
    case SDL_GPU_BLENDFACTOR_DST_ALPHA: return GL_DST_ALPHA;
    case SDL_GPU_BLENDFACTOR_ONE_MINUS_DST_ALPHA: return GL_ONE_MINUS_DST_ALPHA;
    case SDL_GPU_BLENDFACTOR_CONSTANT_COLOR: return GL_CONSTANT_COLOR;
    case SDL_GPU_BLENDFACTOR_ONE_MINUS_CONSTANT_COLOR:
        return GL_ONE_MINUS_CONSTANT_COLOR;
    case SDL_GPU_BLENDFACTOR_SRC_ALPHA_SATURATE: return GL_SRC_ALPHA_SATURATE;
    default: return GL_ZERO;
    }
}

GLenum BlendOp(SDL_GPUBlendOp op)
{
    switch (op)
    {
    case SDL_GPU_BLENDOP_SUBTRACT: return GL_FUNC_SUBTRACT;
    case SDL_GPU_BLENDOP_REVERSE_SUBTRACT: return GL_FUNC_REVERSE_SUBTRACT;
    case SDL_GPU_BLENDOP_MIN: return GL_MIN;
    case SDL_GPU_BLENDOP_MAX: return GL_MAX;
    default: return GL_FUNC_ADD;
    }
}

struct Format { int count; GLenum type; bool integer, normalised; };
Format VertexFormat(SDL_GPUVertexElementFormat f)
{
#define F(n, c, t, i, no) \
    case SDL_GPU_VERTEXELEMENTFORMAT_##n: return {c, t, i, no};
    switch (f)
    {
        F(INT, 1, GL_INT, true, false) F(INT2, 2, GL_INT, true, false)
        F(INT3, 3, GL_INT, true, false) F(INT4, 4, GL_INT, true, false)
        F(UINT, 1, GL_UNSIGNED_INT, true, false)
        F(UINT2, 2, GL_UNSIGNED_INT, true, false)
        F(UINT3, 3, GL_UNSIGNED_INT, true, false)
        F(UINT4, 4, GL_UNSIGNED_INT, true, false)
        F(FLOAT, 1, GL_FLOAT, false, false) F(FLOAT2, 2, GL_FLOAT, false, false)
        F(FLOAT3, 3, GL_FLOAT, false, false)
        F(FLOAT4, 4, GL_FLOAT, false, false)
        F(BYTE2, 2, GL_BYTE, true, false) F(BYTE4, 4, GL_BYTE, true, false)
        F(UBYTE2, 2, GL_UNSIGNED_BYTE, true, false)
        F(UBYTE4, 4, GL_UNSIGNED_BYTE, true, false)
        F(BYTE2_NORM, 2, GL_BYTE, false, true)
        F(BYTE4_NORM, 4, GL_BYTE, false, true)
        F(UBYTE2_NORM, 2, GL_UNSIGNED_BYTE, false, true)
        F(UBYTE4_NORM, 4, GL_UNSIGNED_BYTE, false, true)
        F(SHORT2, 2, GL_SHORT, true, false) F(SHORT4, 4, GL_SHORT, true, false)
        F(USHORT2, 2, GL_UNSIGNED_SHORT, true, false)
        F(USHORT4, 4, GL_UNSIGNED_SHORT, true, false)
        F(SHORT2_NORM, 2, GL_SHORT, false, true)
        F(SHORT4_NORM, 4, GL_SHORT, false, true)
        F(USHORT2_NORM, 2, GL_UNSIGNED_SHORT, false, true)
        F(USHORT4_NORM, 4, GL_UNSIGNED_SHORT, false, true)
        F(HALF2, 2, GL_HALF_FLOAT, false, false)
        F(HALF4, 4, GL_HALF_FLOAT, false, false)
    default: return {4, GL_FLOAT, false, false};
    }
#undef F
}

/* --- shader text ------------------------------------------------------- */
/* No Y negation here: ImGui's own flip and the GL backend's flip cancel. */
const char *kImGuiVertex =
    "#version 320 es\n"
    "layout(location = 0) in vec2 aPos;\n"
    "layout(location = 1) in vec2 aUV;\n"
    "layout(location = 2) in vec4 aColor;\n"
    "layout(binding = 0, std140) uniform Frame { vec2 scale; vec2 move; };\n"
    "layout(location = 0) out vec4 vColor;\n"
    "layout(location = 1) out vec2 vUV;\n"
    "void main() {\n"
    "  vColor = aColor; vUV = aUV;\n"
    "  gl_Position = vec4(aPos * scale + move, 0.0, 1.0);\n"
    "}\n";
const char *kImGuiFragment =
    "#version 320 es\n"
    "precision highp float;\n"
    "uniform sampler2D uImGui;\n"
    "layout(location = 0) in vec4 vColor;\n"
    "layout(location = 1) in vec2 vUV;\n"
    "layout(location = 0) out vec4 colour;\n"
    "void main() { colour = vColor * texture(uImGui, vUV); }\n";

void Replace(std::string &s, const std::string &from, const std::string &to)
{
    for (size_t at = 0; (at = s.find(from, at)) != std::string::npos;
         at += to.size())
        s.replace(at, from.size(), to);
}

/* Replaces "name." and "} name;" where name is a whole identifier. */
void RenameInstance(std::string &s, const std::string &name)
{
    for (size_t at = 0; (at = s.find(name, at)) != std::string::npos;
         at += name.size())
    {
        const char before = at ? s[at - 1] : ' ';
        const size_t end = at + name.size();
        if (!SDL_isalnum(before) && before != '_' && before != '.'
            && end < s.size() && (s[end] == '.' || s[end] == ';'))
            s.insert(end, "_fs");
    }
}

std::string Adapt(std::string s, bool vertex)
{
    /* A Windows checkout gives these files CRLF endings, and the edits below
     * assume LF: "_fs" would land after the CR and split the block name. */
    Replace(s, "\r", "");
    if (vertex)
    {
        Replace(s, "void main()", "void mp_main()");
        s += "\nvoid main() { mp_main(); gl_Position.y = -gl_Position.y; }\n";
        return s;
    }
    Replace(s, "precision mediump float;", "precision highp float;");
    /* GL has one uniform binding space for both stages; SDL has two. Move
     * the fragment blocks to 4..7 and give them distinct block names. */
    const std::string key = "layout(binding = ";
    for (size_t at = 0; (at = s.find(key, at)) != std::string::npos;)
    {
        const size_t digit = at + key.size();
        const size_t block = s.find("uniform ", digit);
        const size_t end =
            block == std::string::npos ? block : s.find('\n', block);
        if (end != std::string::npos && s.compare(digit + 1, 9, ", std140)") == 0)
        {
            s.insert(end, "_fs");
            s[digit] = static_cast<char>(s[digit] + 4);
            /* The instance name after "}" must differ from the vertex
             * stage's too, since it now has a different block type. */
            const size_t close = s.find("\n} ", end);
            const size_t semi = close == std::string::npos
                                    ? close
                                    : s.find(';', close);
            if (semi != std::string::npos)
                RenameInstance(s, s.substr(close + 3, semi - close - 3));
        }
        at = digit;
    }
    return s;
}

void Report(const char *what);

GLuint Compile(GLenum stage, const std::string &source)
{
    const GLuint shader = gl.glCreateShader(stage);
    const char *text = source.c_str();
    gl.glShaderSource(shader, 1, &text, nullptr);
    gl.glCompileShader(shader);
    GLint ok = 0;
    gl.glGetShaderiv(shader, GL_COMPILE_STATUS, &ok);
    if (ok)
        return shader;
    char log[1024] = "";
    gl.glGetShaderInfoLog(shader, sizeof(log), nullptr, log);
    SDL_SetError("GLES shader: %s", log);
    Report((std::string("Shader compile: ") + log).c_str());
    gl.glDeleteShader(shader);
    return 0;
}

GLuint Program(const std::string &vertex, const std::string &fragment)
{
    const auto key = std::make_pair(vertex, fragment);
    const auto found = programs.find(key);
    if (found != programs.end())
        return found->second;
    programs[key] = 0; /* stays 0 if the build fails: do not retry */

    const GLuint vs = Compile(GL_VERTEX_SHADER, vertex);
    const GLuint fs = vs ? Compile(GL_FRAGMENT_SHADER, fragment) : 0;
    if (!fs)
        return 0;
    const GLuint program = gl.glCreateProgram();
    gl.glAttachShader(program, vs);
    gl.glAttachShader(program, fs);
    gl.glLinkProgram(program);
    gl.glDeleteShader(vs);
    gl.glDeleteShader(fs);
    GLint ok = 0;
    gl.glGetProgramiv(program, GL_LINK_STATUS, &ok);
    if (!ok)
    {
        char log[1024] = "";
        gl.glGetProgramInfoLog(program, sizeof(log), nullptr, log);
        SDL_SetError("GLES link: %s", log);
        Report((std::string("Shader link: ") + log).c_str());
        gl.glDeleteProgram(program);
        return 0;
    }
    gl.glUseProgram(program);
    const std::pair<const char *, int> units[] = {
        {"SPIRV_Cross_CombineduTextureuTextureSampler", 0},
        {"SPIRV_Cross_CombineduAuxTextureuAuxTextureSampler", 1},
        {"uImGui", 0},
        {"uBonePalette", 8},
        {"uPrepassBuffer", 8}};
    for (const auto &unit : units)
    {
        const GLint at = gl.glGetUniformLocation(program, unit.first);
        if (at >= 0)
            gl.glUniform1i(at, unit.second);
    }
    programs[key] = program;
    return program;
}

/* Startup failures are otherwise only visible in the log. Shown once. */
void Report(const char *what)
{
    static bool shown;
    SDL_Log("%s", what);
    if (!shown)
        SDL_ShowSimpleMessageBox(SDL_MESSAGEBOX_ERROR, "OpenGL ES error",
                                 std::string(what).substr(0, 700).c_str(),
                                 window);
    shown = true;
}

/* --- helpers ----------------------------------------------------------- */
bool CreateStorage(Texture &t, SDL_GPUTextureUsageFlags usage)
{
    const GLenum internal = Internal(t.format);
    if (internal == 0)
        return false;
    gl.glGenTextures(1, &t.id);
    gl.glActiveTexture(GL_TEXTURE0);
    gl.glBindTexture(GL_TEXTURE_2D, t.id);
    gl.glTexStorage2D(GL_TEXTURE_2D, t.levels, internal, t.w, t.h);
    if (IsBGRA(t.format) && !(usage & SDL_GPU_TEXTUREUSAGE_COLOR_TARGET))
    {
        gl.glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_SWIZZLE_R, GL_BLUE);
        gl.glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_SWIZZLE_B, GL_RED);
    }
    return true;
}

void Attach(GLenum target, GLuint fbo, GLenum point, GLuint texture, int level)
{
    gl.glBindFramebuffer(target, fbo);
    gl.glFramebufferTexture2D(target, point, GL_TEXTURE_2D, texture, level);
}

void UseContext()
{
    if (context != nullptr && SDL_GL_GetCurrentContext() != context)
        SDL_GL_MakeCurrent(window, context);
}

/* Counters for one 5 second window, printed to the log. */
struct Stats
{
    Uint32 frames, draws, passes, switches, pipelines, uniforms, uploads, readbacks;
    Uint64 upload_bytes, draw_time, upload_time, readback_time, swap_time;
    Uint64 since;
} stats;

struct Timed
{
    Uint64 &total;
    const Uint64 start = SDL_GetPerformanceCounter();
    explicit Timed(Uint64 &t) : total(t) {}
    ~Timed() { total += SDL_GetPerformanceCounter() - start; }
};

void ReportStats()
{
    const Uint64 now = SDL_GetPerformanceCounter();
    const Uint64 freq = SDL_GetPerformanceFrequency();
    stats.frames++;
    if (stats.since != 0 && now - stats.since < freq * 5)
        return;
    if (stats.since != 0)
    {
        const double f = stats.frames;
        const double ms = 1000.0 / freq / f;
        SDL_Log("GLSTATS per frame: draws %.0f, passes %.0f, target switches %.0f, pipelines %.0f, "
                "uniforms %.0f, uploads %.0f (%.0f KB), readbacks %.2f | ms: "
                "draw %.2f, upload %.2f, readback %.2f, swap %.2f",
                stats.draws / f, stats.passes / f, stats.switches / f, stats.pipelines / f,
                stats.uniforms / f, stats.uploads / f,
                stats.upload_bytes / 1024.0 / f, stats.readbacks / f,
                stats.draw_time * ms, stats.upload_time * ms,
                stats.readback_time * ms, stats.swap_time * ms);
    }
    stats = Stats{};
    stats.since = now;
}

void Present()
{
    if (!present_pending)
        return;
    present_pending = false;
    Attach(GL_READ_FRAMEBUFFER, read_fbo, GL_COLOR_ATTACHMENT0, swapchain.id, 0);
    gl.glBindFramebuffer(GL_DRAW_FRAMEBUFFER, 0);
    gl.glDisable(GL_SCISSOR_TEST);
    gl.glBlitFramebuffer(0, 0, swapchain.w, swapchain.h, 0, swapchain.h,
                         swapchain.w, 0, GL_COLOR_BUFFER_BIT, GL_NEAREST);
    {
        Timed timed(stats.swap_time);
        SDL_GL_SwapWindow(window);
    }
    ReportStats();
    if (++presented == 120 && stable_callback != nullptr)
        stable_callback();
}

bool vertex_dirty = true; /* pipeline or vertex buffers changed */

void ApplyVertexState()
{
    if (!vertex_dirty)
        return;
    vertex_dirty = false;
    unsigned wanted = 0;
    for (const SDL_GPUVertexAttribute &a : pipeline->attributes)
    {
        const Format f = VertexFormat(a.format);
        if (f.integer)
            gl.glVertexAttribIFormat(a.location, f.count, f.type, a.offset);
        else
            gl.glVertexAttribFormat(a.location, f.count, f.type,
                                    f.normalised, a.offset);
        gl.glVertexAttribBinding(a.location, a.buffer_slot);
        gl.glEnableVertexAttribArray(a.location);
        wanted |= 1u << a.location;
    }
    for (unsigned i = 0; i < 16; i++)
        if ((enabled_attributes & ~wanted) & (1u << i))
            gl.glDisableVertexAttribArray(i);
    enabled_attributes = wanted;
    for (const SDL_GPUVertexBufferDescription &s : pipeline->streams)
    {
        if (s.slot >= 8 || streams[s.slot].buffer == nullptr)
            continue;
        gl.glBindVertexBuffer(s.slot, Get(streams[s.slot].buffer)->id,
                              streams[s.slot].offset, s.pitch);
        gl.glVertexBindingDivisor(
            s.slot, s.input_rate == SDL_GPU_VERTEXINPUTRATE_INSTANCE ? 1 : 0);
    }
}

/* All uniform pushes go into one ring, so a push costs one unsynchronized
 * write instead of a buffer reallocation. */
const GLintptr kRingSize = 8 * 1024 * 1024;
const GLintptr kRingAlign = 256; /* largest alignment ES allows to require */
GLintptr ring_head = -1;         /* -1: storage not allocated yet */
std::vector<Uint8> uniform_copy[2][4];

void WriteUniform(int stage, Uint32 slot)
{
    const std::vector<Uint8> &u = uniform_copy[stage][slot];
    const GLsizeiptr length = u.size();
    void *dst = gl.glMapBufferRange(GL_UNIFORM_BUFFER, ring_head, length,
                                    GL_MAP_WRITE_BIT
                                        | GL_MAP_INVALIDATE_RANGE_BIT
                                        | GL_MAP_UNSYNCHRONIZED_BIT);
    if (dst)
    {
        SDL_memcpy(dst, u.data(), length);
        gl.glUnmapBuffer(GL_UNIFORM_BUFFER);
    }
    else
        gl.glBufferSubData(GL_UNIFORM_BUFFER, ring_head, length, u.data());
    gl.glBindBufferRange(GL_UNIFORM_BUFFER, stage * 4 + slot, ubo[0][0],
                         ring_head, length);
    ring_head += (length + kRingAlign - 1) / kRingAlign * kRingAlign;
}

void PushUniform(int stage, Uint32 slot, const void *data, Uint32 length)
{
    if (slot >= 4 || length == 0)
        return;
    std::vector<Uint8> &u = uniform_copy[stage][slot];
    if (u.size() == length && SDL_memcmp(u.data(), data, length) == 0)
        return; /* same values are already bound */
    const Uint8 *bytes = static_cast<const Uint8 *>(data);
    u.assign(bytes, bytes + length);
    stats.uniforms++;
    gl.glBindBuffer(GL_UNIFORM_BUFFER, ubo[0][0]);
    if (ring_head < 0 || ring_head + static_cast<GLintptr>(length) > kRingSize)
    {
        /* New storage; every bound slot has to be written again. */
        gl.glBufferData(GL_UNIFORM_BUFFER, kRingSize, nullptr, GL_STREAM_DRAW);
        ring_head = 0;
        for (int st = 0; st < 2; st++)
            for (Uint32 sl = 0; sl < 4; sl++)
                if (!uniform_copy[st][sl].empty())
                    WriteUniform(st, sl);
        return;
    }
    WriteUniform(stage, slot);
}
/* A texture readback waiting in a pixel buffer. Reading straight into CPU
 * memory would stall until the GPU had drawn everything queued before it. */
struct Download
{
    GLuint pbo;
    Uint64 number;
    Transfer *transfer;
    size_t offset;
    int w, h, row;
    SDL_GPUTextureFormat format;
};
struct Fence
{
    GLsync sync;
    Uint64 last_download;
};
std::vector<Download> downloads;
Uint64 download_count = 0;

void FinishDownloads(Uint64 up_to)
{
    size_t done = 0;
    for (; done < downloads.size() && downloads[done].number <= up_to; done++)
    {
        const Download &d = downloads[done];
        gl.glBindBuffer(GL_PIXEL_PACK_BUFFER, d.pbo);
        const Uint8 *pixels = static_cast<const Uint8 *>(gl.glMapBufferRange(
            GL_PIXEL_PACK_BUFFER, 0, static_cast<GLsizeiptr>(d.w) * d.h * 4,
            GL_MAP_READ_BIT));
        if (pixels)
        {
            Uint8 *out = d.transfer->data.data() + d.offset;
            const bool single = d.format == SDL_GPU_TEXTUREFORMAT_R8_UNORM;
            const bool swap = IsBGRA(d.format);
            for (int y = 0; y < d.h; y++)
                for (int x = 0; x < d.w; x++)
                {
                    const Uint8 *p =
                        &pixels[(static_cast<size_t>(y) * d.w + x) * 4];
                    const size_t at = static_cast<size_t>(y) * d.row + x;
                    if (single)
                        out[at] = p[0];
                    else
                    {
                        out[at * 4 + 0] = p[swap ? 2 : 0];
                        out[at * 4 + 1] = p[1];
                        out[at * 4 + 2] = p[swap ? 0 : 2];
                        out[at * 4 + 3] = p[3];
                    }
                }
            gl.glUnmapBuffer(GL_PIXEL_PACK_BUFFER);
        }
        gl.glBindBuffer(GL_PIXEL_PACK_BUFFER, 0);
        gl.glDeleteBuffers(1, &d.pbo);
    }
    downloads.erase(downloads.begin(), downloads.begin() + done);
}

} // namespace

static int gles_enabled;
void mpgpu_set_gles(int enabled) { gles_enabled = enabled; }
int mpgpu_is_gles(void) { return gles_enabled; }
void mpgpu_on_stable(void (*callback)(void)) { stable_callback = callback; }

/* --- device and window ------------------------------------------------- */
SDL_GPUDevice *gl_CreateGPUDevice(SDL_GPUShaderFormat, bool, const char *)
{
    return Dummy<SDL_GPUDevice>();
}
/* The Android build patches the game to create its device this way. */
SDL_GPUDevice *gl_CreateGPUDeviceWithProperties(SDL_PropertiesID)
{
    return Dummy<SDL_GPUDevice>();
}
const char *gl_GetGPUDeviceDriver(SDL_GPUDevice *) { return "opengles"; }
const char *gl_GetGPUDriver(int) { return "opengles"; }
int gl_GetNumGPUDrivers(void) { return 1; }
bool gl_GPUSupportsShaderFormats(SDL_GPUShaderFormat, const char *)
{
    return true;
}
SDL_GPUShaderFormat gl_GetGPUShaderFormats(SDL_GPUDevice *)
{
    return SDL_GPU_SHADERFORMAT_PRIVATE; /* GLSL ES text */
}

bool gl_ClaimWindowForGPUDevice(SDL_GPUDevice *, SDL_Window *target)
{
    window = target;
    context = SDL_GL_CreateContext(window);
    bool ok = context != nullptr;
    if (ok)
    {
#define LOAD(n) \
    gl.n = reinterpret_cast<decltype(&::n)>(SDL_GL_GetProcAddress(#n)); \
    ok = ok && gl.n != nullptr;
        GL_FUNCS(LOAD)
#undef LOAD
    }
    if (!ok)
    {
        SDL_ShowSimpleMessageBox(
            SDL_MESSAGEBOX_ERROR, "OpenGL ES failed to start",
            "Close and reopen the app to use Vulkan.", window);
        return false;
    }
    gl.glGenVertexArrays(1, &vao);
    gl.glBindVertexArray(vao);
    gl.glGenFramebuffers(1, &draw_fbo);
    gl.glGenFramebuffers(1, &read_fbo);
    gl.glGenBuffers(8, &ubo[0][0]);
    gl.glGenSamplers(1, &depth_sampler);
    gl.glSamplerParameteri(depth_sampler, GL_TEXTURE_MIN_FILTER, GL_NEAREST);
    gl.glSamplerParameteri(depth_sampler, GL_TEXTURE_MAG_FILTER, GL_NEAREST);
    gl.glPixelStorei(GL_UNPACK_ALIGNMENT, 1);
    gl.glPixelStorei(GL_PACK_ALIGNMENT, 1);
    SDL_GL_SetSwapInterval(swap_interval);
    return true;
}

void gl_ReleaseWindowFromGPUDevice(SDL_GPUDevice *, SDL_Window *) {}

void gl_DestroyGPUDevice(SDL_GPUDevice *)
{
    if (context != nullptr)
        SDL_GL_DestroyContext(context); /* frees every GL object */
    context = nullptr;
    window = nullptr;
    swapchain = Texture();
    programs.clear();
    pipeline = nullptr;
    enabled_attributes = 0;
    vertex_dirty = true;
    ring_head = -1;
    downloads.clear();
    pass_fbos.clear();
    last_pass_fbo = 0;
    for (auto &stage : uniform_copy)
        for (auto &u : stage)
            u.clear();
    present_pending = false;
}

bool gl_WindowSupportsGPUPresentMode(SDL_GPUDevice *, SDL_Window *,
                                     SDL_GPUPresentMode mode)
{
    return mode != SDL_GPU_PRESENTMODE_MAILBOX;
}
bool gl_WindowSupportsGPUSwapchainComposition(SDL_GPUDevice *, SDL_Window *,
                                              SDL_GPUSwapchainComposition c)
{
    return c == SDL_GPU_SWAPCHAINCOMPOSITION_SDR;
}
bool gl_SetGPUSwapchainParameters(SDL_GPUDevice *, SDL_Window *,
                                  SDL_GPUSwapchainComposition,
                                  SDL_GPUPresentMode mode)
{
    swap_interval = mode == SDL_GPU_PRESENTMODE_IMMEDIATE ? 0 : 1;
    SDL_GL_SetSwapInterval(swap_interval);
    return true;
}
SDL_GPUTextureFormat gl_GetGPUSwapchainTextureFormat(SDL_GPUDevice *,
                                                     SDL_Window *)
{
    return SDL_GPU_TEXTUREFORMAT_R8G8B8A8_UNORM;
}
bool gl_WaitAndAcquireGPUSwapchainTexture(SDL_GPUCommandBuffer *,
                                          SDL_Window *, SDL_GPUTexture **out,
                                          Uint32 *width, Uint32 *height)
{
    int w = 0, h = 0;
    SDL_GetWindowSizeInPixels(window, &w, &h);
    if (w > 0 && h > 0 && (w != swapchain.w || h != swapchain.h))
    {
        if (swapchain.id)
        {
            /* cached framebuffers may still hold the old texture */
            for (auto &entry : pass_fbos)
                gl.glDeleteFramebuffers(1, &entry.second);
            pass_fbos.clear();
            last_pass_fbo = 0;
            gl.glDeleteTextures(1, &swapchain.id);
        }
        swapchain = {0, SDL_GPU_TEXTUREFORMAT_R8G8B8A8_UNORM, w, h, 1};
        CreateStorage(swapchain, SDL_GPU_TEXTUREUSAGE_COLOR_TARGET);
    }
    present_pending = w > 0 && h > 0;
    *out = present_pending ? reinterpret_cast<SDL_GPUTexture *>(&swapchain)
                           : nullptr;
    if (width)
        *width = w;
    if (height)
        *height = h;
    return true;
}

/* --- command buffers and fences ---------------------------------------- */
SDL_GPUCommandBuffer *gl_AcquireGPUCommandBuffer(SDL_GPUDevice *)
{
    UseContext();
    return Dummy<SDL_GPUCommandBuffer>();
}
bool gl_SubmitGPUCommandBuffer(SDL_GPUCommandBuffer *)
{
    Present();
    return true;
}
bool gl_CancelGPUCommandBuffer(SDL_GPUCommandBuffer *) { return true; }

SDL_GPUFence *gl_SubmitGPUCommandBufferAndAcquireFence(SDL_GPUCommandBuffer *)
{
    Fence *f = new Fence{gl.glFenceSync(GL_SYNC_GPU_COMMANDS_COMPLETE, 0),
                         download_count};
    gl.glFlush();
    Present();
    return reinterpret_cast<SDL_GPUFence *>(f);
}

bool gl_QueryGPUFence(SDL_GPUDevice *, SDL_GPUFence *handle)
{
    const Fence *f = reinterpret_cast<const Fence *>(handle);
    return gl.glClientWaitSync(f->sync, 0, 0) != GL_TIMEOUT_EXPIRED;
}

bool gl_WaitForGPUFences(SDL_GPUDevice *, bool, SDL_GPUFence *const *fences,
                         Uint32 count)
{
    Timed timed(stats.readback_time);
    for (Uint32 i = 0; i < count; i++)
    {
        const Fence *f = reinterpret_cast<const Fence *>(fences[i]);
        while (gl.glClientWaitSync(f->sync, GL_SYNC_FLUSH_COMMANDS_BIT,
                                   1000000000ull)
               == GL_TIMEOUT_EXPIRED)
        {
        }
        FinishDownloads(f->last_download);
    }
    return true;
}

void gl_ReleaseGPUFence(SDL_GPUDevice *, SDL_GPUFence *handle)
{
    Fence *f = reinterpret_cast<Fence *>(handle);
    if (f == nullptr)
        return;
    gl.glDeleteSync(f->sync);
    delete f;
}

bool gl_WaitForGPUIdle(SDL_GPUDevice *)
{
    FinishDownloads(download_count);
    return true;
}

/* --- buffers ------------------------------------------------------------ */
SDL_GPUBuffer *gl_CreateGPUBuffer(SDL_GPUDevice *,
                                  const SDL_GPUBufferCreateInfo *info)
{
    Buffer *b = new Buffer{0, 0, info->size};
    gl.glGenBuffers(1, &b->id);
    /* COPY_WRITE leaves vertex array state alone. */
    gl.glBindBuffer(GL_COPY_WRITE_BUFFER, b->id);
    gl.glBufferData(GL_COPY_WRITE_BUFFER, b->size, nullptr, GL_DYNAMIC_DRAW);
    if (info->usage & SDL_GPU_BUFFERUSAGE_GRAPHICS_STORAGE_READ)
    {
        gl.glGenTextures(1, &b->view);
        gl.glActiveTexture(GL_TEXTURE8);
        gl.glBindTexture(GL_TEXTURE_BUFFER, b->view);
        gl.glTexBuffer(GL_TEXTURE_BUFFER, GL_RGBA32F, b->id);
    }
    return reinterpret_cast<SDL_GPUBuffer *>(b);
}
void gl_ReleaseGPUBuffer(SDL_GPUDevice *, SDL_GPUBuffer *buffer)
{
    Buffer *b = Get(buffer);
    if (b == nullptr)
        return;
    gl.glDeleteBuffers(1, &b->id);
    if (b->view)
        gl.glDeleteTextures(1, &b->view);
    delete b;
}
SDL_GPUTransferBuffer *gl_CreateGPUTransferBuffer(
    SDL_GPUDevice *, const SDL_GPUTransferBufferCreateInfo *info)
{
    Transfer *t = new Transfer;
    t->data.resize(info->size);
    return reinterpret_cast<SDL_GPUTransferBuffer *>(t);
}
void gl_ReleaseGPUTransferBuffer(SDL_GPUDevice *, SDL_GPUTransferBuffer *t)
{
    for (size_t i = downloads.size(); i-- > 0;)
        if (downloads[i].transfer == Get(t))
        {
            gl.glDeleteBuffers(1, &downloads[i].pbo);
            downloads.erase(downloads.begin() + i);
        }
    delete Get(t);
}
void *gl_MapGPUTransferBuffer(SDL_GPUDevice *, SDL_GPUTransferBuffer *t, bool)
{
    return Get(t)->data.data();
}
void gl_UnmapGPUTransferBuffer(SDL_GPUDevice *, SDL_GPUTransferBuffer *) {}

SDL_GPUCopyPass *gl_BeginGPUCopyPass(SDL_GPUCommandBuffer *)
{
    return Dummy<SDL_GPUCopyPass>();
}
void gl_EndGPUCopyPass(SDL_GPUCopyPass *) {}

void gl_UploadToGPUBuffer(SDL_GPUCopyPass *copy_pass,
                          const SDL_GPUTransferBufferLocation *source,
                          const SDL_GPUBufferRegion *target, bool cycle)
{
    stats.uploads++;
    stats.upload_bytes += target->size;
    Timed timed(stats.upload_time);
    Buffer *b = Get(target->buffer);
    const Uint8 *data =
        Get(source->transfer_buffer)->data.data() + source->offset;
    gl.glBindBuffer(GL_COPY_WRITE_BUFFER, b->id);
    /* A NULL copy pass marks a streaming append: no earlier draw reads this
     * range, so write it without waiting for the GPU. */
    if (!copy_pass && !cycle)
    {
        void *dst = gl.glMapBufferRange(
            GL_COPY_WRITE_BUFFER, target->offset, target->size,
            GL_MAP_WRITE_BIT | GL_MAP_INVALIDATE_RANGE_BIT |
                GL_MAP_UNSYNCHRONIZED_BIT);
        if (dst)
        {
            SDL_memcpy(dst, data, target->size);
            gl.glUnmapBuffer(GL_COPY_WRITE_BUFFER);
            return;
        }
    }
    if (cycle && target->offset == 0 && target->size == b->size)
        gl.glBufferData(GL_COPY_WRITE_BUFFER, b->size, data, GL_DYNAMIC_DRAW);
    else if (cycle && target->offset == 0)
    {
        gl.glBufferData(GL_COPY_WRITE_BUFFER, b->size, nullptr,
                        GL_DYNAMIC_DRAW);
        gl.glBufferSubData(GL_COPY_WRITE_BUFFER, 0, target->size, data);
    }
    else
        gl.glBufferSubData(GL_COPY_WRITE_BUFFER, target->offset, target->size,
                           data);
}

/* --- textures and samplers ---------------------------------------------- */
SDL_GPUTexture *gl_CreateGPUTexture(SDL_GPUDevice *,
                                    const SDL_GPUTextureCreateInfo *info)
{
    Texture t = {0, info->format, static_cast<int>(info->width),
                 static_cast<int>(info->height),
                 static_cast<int>(info->num_levels ? info->num_levels : 1)};
    if (info->type != SDL_GPU_TEXTURETYPE_2D
        || info->sample_count != SDL_GPU_SAMPLECOUNT_1
        || !CreateStorage(t, info->usage))
    {
        SDL_SetError("GLES: unsupported texture %d", (int)info->format);
        Report(("Unsupported texture: format " + std::to_string(info->format)
                + ", type " + std::to_string(info->type) + ", samples "
                + std::to_string(info->sample_count))
                   .c_str());
        return nullptr;
    }
    return reinterpret_cast<SDL_GPUTexture *>(new Texture(t));
}
void gl_ReleaseGPUTexture(SDL_GPUDevice *, SDL_GPUTexture *texture)
{
    if (texture)
    {
        const GLuint id = Get(texture)->id;
        for (auto it = pass_fbos.begin(); it != pass_fbos.end();)
            if (it->first[0] == id || it->first[2] == id)
            {
                gl.glDeleteFramebuffers(1, &it->second);
                it = pass_fbos.erase(it);
            }
            else
                ++it;
        last_pass_fbo = 0;
    }
    Texture *t = Get(texture);
    if (t == nullptr || t == &swapchain)
        return;
    gl.glDeleteTextures(1, &t->id);
    delete t;
}
bool gl_GPUTextureSupportsFormat(SDL_GPUDevice *, SDL_GPUTextureFormat f,
                                 SDL_GPUTextureType type,
                                 SDL_GPUTextureUsageFlags)
{
    return type == SDL_GPU_TEXTURETYPE_2D && Internal(f) != 0;
}
bool gl_GPUTextureSupportsSampleCount(SDL_GPUDevice *, SDL_GPUTextureFormat,
                                      SDL_GPUSampleCount count)
{
    return count == SDL_GPU_SAMPLECOUNT_1;
}
Uint32 gl_GPUTextureFormatTexelBlockSize(SDL_GPUTextureFormat f)
{
    return f == SDL_GPU_TEXTUREFORMAT_R8_UNORM    ? 1
           : f == SDL_GPU_TEXTUREFORMAT_D16_UNORM ? 2
                                                  : 4;
}
void gl_UploadToGPUTexture(SDL_GPUCopyPass *,
                           const SDL_GPUTextureTransferInfo *source,
                           const SDL_GPUTextureRegion *target, bool)
{
    Texture *t = Get(target->texture);
    if (t == nullptr || IsDepth(t->format))
        return;
    gl.glActiveTexture(GL_TEXTURE0);
    gl.glBindTexture(GL_TEXTURE_2D, t->id);
    gl.glPixelStorei(GL_UNPACK_ROW_LENGTH, source->pixels_per_row);
    gl.glTexSubImage2D(
        GL_TEXTURE_2D, target->mip_level, target->x, target->y, target->w,
        target->h,
        t->format == SDL_GPU_TEXTUREFORMAT_R8_UNORM ? GL_RED : GL_RGBA,
        GL_UNSIGNED_BYTE,
        Get(source->transfer_buffer)->data.data() + source->offset);
    gl.glPixelStorei(GL_UNPACK_ROW_LENGTH, 0);
}
void gl_DownloadFromGPUTexture(SDL_GPUCopyPass *,
                               const SDL_GPUTextureRegion *source,
                               const SDL_GPUTextureTransferInfo *target)
{
    stats.readbacks++;
    Timed timed(stats.readback_time);
    Texture *t = Get(source->texture);
    if (t == nullptr || IsDepth(t->format))
        return;
    const int w = source->w, h = source->h;
    const int row = target->pixels_per_row ? target->pixels_per_row : w;
    GLuint pbo = 0;
    gl.glGenBuffers(1, &pbo);
    gl.glBindBuffer(GL_PIXEL_PACK_BUFFER, pbo);
    gl.glBufferData(GL_PIXEL_PACK_BUFFER, static_cast<GLsizeiptr>(w) * h * 4,
                    nullptr, GL_STREAM_READ);
    Attach(GL_READ_FRAMEBUFFER, read_fbo, GL_COLOR_ATTACHMENT0, t->id,
           source->mip_level);
    /* RGBA bytes are the one read format ES always accepts. */
    gl.glReadPixels(source->x, source->y, w, h, GL_RGBA, GL_UNSIGNED_BYTE,
                    nullptr);
    gl.glBindBuffer(GL_PIXEL_PACK_BUFFER, 0);
    downloads.push_back({pbo, ++download_count,
                         Get(target->transfer_buffer), target->offset, w, h,
                         row, t->format});
}
void gl_CopyGPUTextureToTexture(SDL_GPUCopyPass *,
                                const SDL_GPUTextureLocation *from,
                                const SDL_GPUTextureLocation *to, Uint32 w,
                                Uint32 h, Uint32, bool)
{
    gl.glCopyImageSubData(Get(from->texture)->id, GL_TEXTURE_2D,
                          from->mip_level, from->x, from->y, 0,
                          Get(to->texture)->id, GL_TEXTURE_2D, to->mip_level,
                          to->x, to->y, 0, w, h, 1);
}

SDL_GPUSampler *gl_CreateGPUSampler(SDL_GPUDevice *,
                                    const SDL_GPUSamplerCreateInfo *info)
{
    Sampler *s = new Sampler{0};
    gl.glGenSamplers(1, &s->id);
    const bool nearest = info->min_filter == SDL_GPU_FILTER_NEAREST;
    const bool blend_mips =
        info->mipmap_mode == SDL_GPU_SAMPLERMIPMAPMODE_LINEAR;
    const GLint min =
        nearest ? (blend_mips ? GL_NEAREST_MIPMAP_LINEAR
                              : GL_NEAREST_MIPMAP_NEAREST)
                : (blend_mips ? GL_LINEAR_MIPMAP_LINEAR
                              : GL_LINEAR_MIPMAP_NEAREST);
    const auto wrap = [](SDL_GPUSamplerAddressMode m) -> GLint {
        return m == SDL_GPU_SAMPLERADDRESSMODE_REPEAT ? GL_REPEAT
               : m == SDL_GPU_SAMPLERADDRESSMODE_MIRRORED_REPEAT
                   ? GL_MIRRORED_REPEAT
                   : GL_CLAMP_TO_EDGE;
    };
    gl.glSamplerParameteri(s->id, GL_TEXTURE_MIN_FILTER, min);
    gl.glSamplerParameteri(
        s->id, GL_TEXTURE_MAG_FILTER,
        info->mag_filter == SDL_GPU_FILTER_NEAREST ? GL_NEAREST : GL_LINEAR);
    gl.glSamplerParameteri(s->id, GL_TEXTURE_WRAP_S, wrap(info->address_mode_u));
    gl.glSamplerParameteri(s->id, GL_TEXTURE_WRAP_T, wrap(info->address_mode_v));
    gl.glSamplerParameterf(s->id, GL_TEXTURE_MIN_LOD, info->min_lod);
    gl.glSamplerParameterf(s->id, GL_TEXTURE_MAX_LOD, info->max_lod);
    if (info->enable_anisotropy)
    {
        /* EXT_texture_filter_anisotropic; drop the error if it is missing. */
        gl.glSamplerParameterf(s->id, 0x84FE, info->max_anisotropy);
        gl.glGetError();
    }
    return reinterpret_cast<SDL_GPUSampler *>(s);
}
void gl_ReleaseGPUSampler(SDL_GPUDevice *, SDL_GPUSampler *sampler)
{
    Sampler *s = reinterpret_cast<Sampler *>(sampler);
    if (s == nullptr)
        return;
    gl.glDeleteSamplers(1, &s->id);
    delete s;
}

/* --- shaders and pipelines ---------------------------------------------- */
SDL_GPUShader *gl_CreateGPUShader(SDL_GPUDevice *,
                                  const SDL_GPUShaderCreateInfo *info)
{
    const bool vertex = info->stage == SDL_GPU_SHADERSTAGE_VERTEX;
    Shader *s = new Shader{"", vertex};
    if (info->format == SDL_GPU_SHADERFORMAT_PRIVATE)
        s->source = Adapt(
            std::string(reinterpret_cast<const char *>(info->code),
                        info->code_size),
            vertex);
    else /* only ImGui still hands over SPIR-V */
        s->source = vertex ? kImGuiVertex : kImGuiFragment;
    return reinterpret_cast<SDL_GPUShader *>(s);
}
void gl_ReleaseGPUShader(SDL_GPUDevice *, SDL_GPUShader *shader)
{
    delete reinterpret_cast<Shader *>(shader);
}

SDL_GPUGraphicsPipeline *gl_CreateGPUGraphicsPipeline(
    SDL_GPUDevice *, const SDL_GPUGraphicsPipelineCreateInfo *info)
{
    const Shader *vs = reinterpret_cast<const Shader *>(info->vertex_shader);
    const Shader *fs = reinterpret_cast<const Shader *>(info->fragment_shader);
    const GLuint program = Program(vs->source, fs->source);
    if (!program)
        return nullptr;
    const SDL_GPUVertexInputState &in = info->vertex_input_state;
    Pipeline *p = new Pipeline();
    p->program = program;
    p->attributes.assign(in.vertex_attributes,
                         in.vertex_attributes + in.num_vertex_attributes);
    p->streams.assign(
        in.vertex_buffer_descriptions,
        in.vertex_buffer_descriptions + in.num_vertex_buffers);
    switch (info->primitive_type)
    {
    case SDL_GPU_PRIMITIVETYPE_TRIANGLESTRIP: p->mode = GL_TRIANGLE_STRIP; break;
    case SDL_GPU_PRIMITIVETYPE_LINELIST: p->mode = GL_LINES; break;
    case SDL_GPU_PRIMITIVETYPE_LINESTRIP: p->mode = GL_LINE_STRIP; break;
    case SDL_GPU_PRIMITIVETYPE_POINTLIST: p->mode = GL_POINTS; break;
    default: p->mode = GL_TRIANGLES;
    }
    p->raster = info->rasterizer_state;
    p->depth = info->depth_stencil_state;
    if (info->target_info.num_color_targets)
        p->blend = info->target_info.color_target_descriptions[0].blend_state;
    return reinterpret_cast<SDL_GPUGraphicsPipeline *>(p);
}
void gl_ReleaseGPUGraphicsPipeline(SDL_GPUDevice *,
                                   SDL_GPUGraphicsPipeline *p)
{
    if (pipeline == reinterpret_cast<Pipeline *>(p))
        pipeline = nullptr;
    delete reinterpret_cast<Pipeline *>(p); /* programs stay cached */
}

/* --- render passes ------------------------------------------------------ */
SDL_GPURenderPass *gl_BeginGPURenderPass(
    SDL_GPUCommandBuffer *, const SDL_GPUColorTargetInfo *colors, Uint32 count,
    const SDL_GPUDepthStencilTargetInfo *ds)
{
    stats.passes++;
    vertex_dirty = true;
    const Texture *color = count ? Get(colors[0].texture) : nullptr;
    const Texture *depth = ds ? Get(ds->texture) : nullptr;
    const std::array<GLuint, 3> key = {
        color ? color->id : 0u,
        color ? static_cast<GLuint>(colors[0].mip_level) : 0u,
        depth ? depth->id : 0u};
    GLuint &fbo = pass_fbos[key];
    if (fbo == 0)
    {
        gl.glGenFramebuffers(1, &fbo);
        Attach(GL_FRAMEBUFFER, fbo, GL_COLOR_ATTACHMENT0, key[0], key[1]);
        if (depth)
            Attach(GL_FRAMEBUFFER, fbo,
                   HasStencil(depth->format) ? GL_DEPTH_STENCIL_ATTACHMENT
                                             : GL_DEPTH_ATTACHMENT,
                   depth->id, 0);
    }
    else
        gl.glBindFramebuffer(GL_FRAMEBUFFER, fbo);
    if (fbo != last_pass_fbo)
        stats.switches++;
    last_pass_fbo = fbo;
    const int w = color ? color->w : depth->w;
    const int h = color ? color->h : depth->h;
    gl.glViewport(0, 0, w, h);
    gl.glDepthRangef(0.0f, 1.0f);
    /* Clears obey the scissor and write masks, so open them first. */
    gl.glDisable(GL_SCISSOR_TEST);
    gl.glColorMask(true, true, true, true);
    gl.glDepthMask(true);
    gl.glStencilMask(0xff);
    if (color && colors[0].load_op == SDL_GPU_LOADOP_CLEAR)
    {
        const GLfloat rgba[4] = {colors[0].clear_color.r,
                                 colors[0].clear_color.g,
                                 colors[0].clear_color.b,
                                 colors[0].clear_color.a};
        gl.glClearBufferfv(GL_COLOR, 0, rgba);
    }
    if (depth && ds->load_op == SDL_GPU_LOADOP_CLEAR)
        gl.glClearBufferfv(GL_DEPTH, 0, &ds->clear_depth);
    if (depth && HasStencil(depth->format)
        && ds->stencil_load_op == SDL_GPU_LOADOP_CLEAR)
    {
        const GLint value = ds->clear_stencil;
        gl.glClearBufferiv(GL_STENCIL, 0, &value);
    }
    gl.glEnable(GL_SCISSOR_TEST);
    gl.glScissor(0, 0, w, h);
    pipeline = nullptr;
    return Dummy<SDL_GPURenderPass>();
}
void gl_EndGPURenderPass(SDL_GPURenderPass *) { pipeline = nullptr; }

void gl_BindGPUGraphicsPipeline(SDL_GPURenderPass *,
                                SDL_GPUGraphicsPipeline *handle)
{
    if (handle != nullptr && reinterpret_cast<Pipeline *>(handle) == pipeline)
        return;
    stats.pipelines++;
    vertex_dirty = true;
    pipeline = reinterpret_cast<Pipeline *>(handle);
    const Pipeline &p = *pipeline;
    gl.glUseProgram(p.program);

    if (p.raster.cull_mode == SDL_GPU_CULLMODE_NONE)
        gl.glDisable(GL_CULL_FACE);
    else
    {
        gl.glEnable(GL_CULL_FACE);
        gl.glCullFace(p.raster.cull_mode == SDL_GPU_CULLMODE_FRONT ? GL_FRONT
                                                                   : GL_BACK);
    }
    /* Reversed, because the Y flip mirrors the winding. */
    gl.glFrontFace(p.raster.front_face == SDL_GPU_FRONTFACE_CLOCKWISE ? GL_CCW
                                                                      : GL_CW);
    if (p.raster.enable_depth_bias)
    {
        gl.glEnable(GL_POLYGON_OFFSET_FILL);
        gl.glPolygonOffset(p.raster.depth_bias_slope_factor,
                           p.raster.depth_bias_constant_factor);
    }
    else
        gl.glDisable(GL_POLYGON_OFFSET_FILL);

    const SDL_GPUDepthStencilState &d = p.depth;
    if (d.enable_depth_test)
        gl.glEnable(GL_DEPTH_TEST);
    else
        gl.glDisable(GL_DEPTH_TEST);
    gl.glDepthFunc(Compare(d.compare_op));
    gl.glDepthMask(d.enable_depth_write);
    if (d.enable_stencil_test)
    {
        gl.glEnable(GL_STENCIL_TEST);
        gl.glStencilMask(d.write_mask);
        const SDL_GPUStencilOpState *faces[2] = {&d.front_stencil_state,
                                                 &d.back_stencil_state};
        for (int i = 0; i < 2; i++)
        {
            const GLenum face = i ? GL_BACK : GL_FRONT;
            gl.glStencilFuncSeparate(face, Compare(faces[i]->compare_op), 0,
                                     d.compare_mask);
            gl.glStencilOpSeparate(face, StencilOp(faces[i]->fail_op),
                                   StencilOp(faces[i]->depth_fail_op),
                                   StencilOp(faces[i]->pass_op));
        }
    }
    else
        gl.glDisable(GL_STENCIL_TEST);

    const SDL_GPUColorTargetBlendState &b = p.blend;
    if (b.enable_blend)
    {
        gl.glEnable(GL_BLEND);
        gl.glBlendFuncSeparate(Factor(b.src_color_blendfactor),
                               Factor(b.dst_color_blendfactor),
                               Factor(b.src_alpha_blendfactor),
                               Factor(b.dst_alpha_blendfactor));
        gl.glBlendEquationSeparate(BlendOp(b.color_blend_op),
                                   BlendOp(b.alpha_blend_op));
    }
    else
        gl.glDisable(GL_BLEND);
    const int mask = b.enable_color_write_mask ? b.color_write_mask : 0xf;
    gl.glColorMask(!!(mask & SDL_GPU_COLORCOMPONENT_R),
                   !!(mask & SDL_GPU_COLORCOMPONENT_G),
                   !!(mask & SDL_GPU_COLORCOMPONENT_B),
                   !!(mask & SDL_GPU_COLORCOMPONENT_A));
}

void gl_SetGPUViewport(SDL_GPURenderPass *, const SDL_GPUViewport *v)
{
    gl.glViewport(static_cast<int>(v->x), static_cast<int>(v->y),
                  static_cast<int>(v->w), static_cast<int>(v->h));
    gl.glDepthRangef(v->min_depth, v->max_depth);
}
void gl_SetGPUScissor(SDL_GPURenderPass *, const SDL_Rect *r)
{
    gl.glScissor(r->x, r->y, r->w, r->h);
}
void gl_SetGPUBlendConstants(SDL_GPURenderPass *, SDL_FColor c)
{
    gl.glBlendColor(c.r, c.g, c.b, c.a);
}
void gl_BindGPUVertexBuffers(SDL_GPURenderPass *, Uint32 first,
                             const SDL_GPUBufferBinding *bindings, Uint32 n)
{
    vertex_dirty = true;
    for (Uint32 i = 0; i < n && first + i < 8; i++)
        streams[first + i] = bindings[i];
}
void gl_BindGPUIndexBuffer(SDL_GPURenderPass *,
                           const SDL_GPUBufferBinding *binding,
                           SDL_GPUIndexElementSize size)
{
    indices = *binding;
    index_size = size == SDL_GPU_INDEXELEMENTSIZE_32BIT ? 4 : 2;
}
void gl_BindGPUVertexStorageBuffers(SDL_GPURenderPass *, Uint32 first,
                                    SDL_GPUBuffer *const *buffers, Uint32 n)
{
    if (first == 0 && n > 0)
    {
        gl.glActiveTexture(GL_TEXTURE8);
        gl.glBindTexture(GL_TEXTURE_BUFFER, Get(buffers[0])->view);
    }
}
void gl_BindGPUFragmentSamplers(SDL_GPURenderPass *, Uint32 first,
                                const SDL_GPUTextureSamplerBinding *b,
                                Uint32 n)
{
    for (Uint32 i = 0; i < n; i++)
    {
        const Texture *t = Get(b[i].texture);
        gl.glActiveTexture(GL_TEXTURE0 + first + i);
        gl.glBindTexture(GL_TEXTURE_2D, t ? t->id : 0);
        /* ES cannot linearly filter a plain depth texture. */
        gl.glBindSampler(first + i,
                         t && IsDepth(t->format)
                             ? depth_sampler
                             : reinterpret_cast<Sampler *>(b[i].sampler)->id);
    }
}
void gl_PushGPUVertexUniformData(SDL_GPUCommandBuffer *, Uint32 slot,
                                 const void *data, Uint32 length)
{
    PushUniform(0, slot, data, length);
}
void gl_PushGPUFragmentUniformData(SDL_GPUCommandBuffer *, Uint32 slot,
                                   const void *data, Uint32 length)
{
    PushUniform(1, slot, data, length);
}
void gl_DrawGPUPrimitives(SDL_GPURenderPass *, Uint32 vertices,
                          Uint32 instances, Uint32 first, Uint32)
{
    stats.draws++;
    Timed timed(stats.draw_time);
    if (pipeline == nullptr)
        return;
    ApplyVertexState();
    gl.glDrawArraysInstanced(pipeline->mode, first, vertices, instances);
}
void gl_DrawGPUIndexedPrimitives(SDL_GPURenderPass *, Uint32 count,
                                 Uint32 instances, Uint32 first,
                                 Sint32 vertex_offset, Uint32)
{
    stats.draws++;
    Timed timed(stats.draw_time);
    if (pipeline == nullptr || indices.buffer == nullptr)
        return;
    ApplyVertexState();
    gl.glBindBuffer(GL_ELEMENT_ARRAY_BUFFER, Get(indices.buffer)->id);
    const size_t offset =
        indices.offset + static_cast<size_t>(first) * index_size;
    gl.glDrawElementsInstancedBaseVertex(
        pipeline->mode, count,
        index_size == 4 ? GL_UNSIGNED_INT : GL_UNSIGNED_SHORT,
        reinterpret_cast<const void *>(offset), instances, vertex_offset);
}

void gl_BlitGPUTexture(SDL_GPUCommandBuffer *, const SDL_GPUBlitInfo *info)
{
    const SDL_GPUBlitRegion &s = info->source, &d = info->destination;
    Attach(GL_READ_FRAMEBUFFER, read_fbo, GL_COLOR_ATTACHMENT0,
           Get(s.texture)->id, s.mip_level);
    Attach(GL_DRAW_FRAMEBUFFER, draw_fbo, GL_COLOR_ATTACHMENT0,
           Get(d.texture)->id, d.mip_level);
    gl.glFramebufferTexture2D(GL_DRAW_FRAMEBUFFER, GL_DEPTH_STENCIL_ATTACHMENT,
                              GL_TEXTURE_2D, 0, 0);
    gl.glDisable(GL_SCISSOR_TEST);
    gl.glColorMask(true, true, true, true);
    if (info->load_op == SDL_GPU_LOADOP_CLEAR)
    {
        const GLfloat rgba[4] = {info->clear_color.r, info->clear_color.g,
                                 info->clear_color.b, info->clear_color.a};
        gl.glClearBufferfv(GL_COLOR, 0, rgba);
    }
    int x0 = s.x, x1 = s.x + s.w, y0 = s.y, y1 = s.y + s.h;
    if (info->flip_mode & SDL_FLIP_HORIZONTAL)
        std::swap(x0, x1);
    if (info->flip_mode & SDL_FLIP_VERTICAL)
        std::swap(y0, y1);
    gl.glBlitFramebuffer(
        x0, y0, x1, y1, d.x, d.y, d.x + d.w, d.y + d.h, GL_COLOR_BUFFER_BIT,
        info->filter == SDL_GPU_FILTER_NEAREST ? GL_NEAREST : GL_LINEAR);
}
