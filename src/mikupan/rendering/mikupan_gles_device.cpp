#include "mikupan/mikupan_region.h"
#include "mikupan_gles_device.h"

#if defined(__ANDROID__) || defined(MIKUPAN_GLES_HOST_TEST)
#include <GLES3/gl32.h>
#include <cstdio>
#include <cstring>
#include <vector>

MIKUPAN_NAMESPACE_BEGIN

namespace
{
#define GLES_FUNCTIONS(X) \
    X(glActiveTexture) X(glAttachShader) X(glBindBuffer) X(glBindBufferBase) \
    X(glBindFramebuffer) X(glBindSampler) X(glBindTexture) X(glBindVertexArray) \
    X(glBufferData) X(glCheckFramebufferStatus) X(glCompileShader) \
    X(glCreateProgram) X(glCreateShader) X(glDeleteBuffers) \
    X(glDeleteFramebuffers) X(glDeleteProgram) X(glDeleteSamplers) \
    X(glDeleteShader) X(glDeleteTextures) X(glDeleteVertexArrays) \
    X(glDrawArrays) X(glFramebufferTexture2D) X(glGenBuffers) \
    X(glGenFramebuffers) X(glGenSamplers) X(glGenTextures) \
    X(glGenVertexArrays) X(glGenerateMipmap) X(glGetError) \
    X(glGetProgramInfoLog) X(glGetProgramiv) X(glGetShaderInfoLog) \
    X(glGetShaderiv) X(glGetUniformLocation) X(glLinkProgram) \
    X(glPixelStorei) X(glReadPixels) X(glSamplerParameteri) X(glShaderSource) \
    X(glTexBuffer) X(glTexStorage2D) X(glTexSubImage2D) X(glUniform1i) \
    X(glUseProgram) X(glViewport)

/* Looked up at run time: nothing here needs libGLESv3 at link time. */
struct Functions
{
#define DECLARE(name) decltype(&::name) name;
    GLES_FUNCTIONS(DECLARE)
#undef DECLARE
} gl;

struct Buffer
{
    GLuint buffer = 0;
    GLuint view = 0; /* buffer texture, Texel only */
    GLenum target = 0;
};

struct Texture
{
    GLuint texture = 0;
    int width = 0, height = 0;
    GlesFormat format = GlesFormat::RGBA8;
    bool repeat = false, mipmaps = false;
};

std::vector<Buffer> buffers;
std::vector<Texture> textures;
GLuint samplers[8]; /* bit 0 nearest, bit 1 repeat, bit 2 mipmaps */

template <class T> unsigned Store(std::vector<T> &list, const T &item,
                                  GLuint T::*handle)
{
    for (size_t i = 0; i < list.size(); i++)
        if (list[i].*handle == 0)
        {
            list[i] = item;
            return static_cast<unsigned>(i + 1);
        }
    list.push_back(item);
    return static_cast<unsigned>(list.size());
}

template <class T> T *Find(std::vector<T> &list, unsigned id, GLuint T::*handle)
{
    if (id == 0 || id > list.size() || list[id - 1].*handle == 0)
        return nullptr;
    return &list[id - 1];
}

Buffer *FindBuffer(unsigned id) { return Find(buffers, id, &Buffer::buffer); }
Texture *FindTexture(unsigned id) { return Find(textures, id, &Texture::texture); }

GLuint Sampler(int key)
{
    GLuint &sampler = samplers[key];
    if (sampler != 0)
        return sampler;
    const bool nearest = key & 1, repeat = key & 2, mipmaps = key & 4;
    const GLint mag = nearest ? GL_NEAREST : GL_LINEAR;
    const GLint min = !mipmaps ? mag
                      : nearest ? GL_NEAREST_MIPMAP_NEAREST
                                : GL_LINEAR_MIPMAP_LINEAR;
    const GLint wrap = repeat ? GL_REPEAT : GL_CLAMP_TO_EDGE;
    gl.glGenSamplers(1, &sampler);
    gl.glSamplerParameteri(sampler, GL_TEXTURE_MIN_FILTER, min);
    gl.glSamplerParameteri(sampler, GL_TEXTURE_MAG_FILTER, mag);
    gl.glSamplerParameteri(sampler, GL_TEXTURE_WRAP_S, wrap);
    gl.glSamplerParameteri(sampler, GL_TEXTURE_WRAP_T, wrap);
    return sampler;
}

GLuint Compile(GLenum stage, const char *source, char *log, int log_size)
{
    const GLuint shader = gl.glCreateShader(stage);
    gl.glShaderSource(shader, 1, &source, nullptr);
    gl.glCompileShader(shader);
    GLint ok = 0;
    gl.glGetShaderiv(shader, GL_COMPILE_STATUS, &ok);
    if (ok)
        return shader;
    gl.glGetShaderInfoLog(shader, log_size, nullptr, log);
    gl.glDeleteShader(shader);
    return 0;
}

void SetSampler(GLuint program, const char *name, int unit)
{
    const GLint location = gl.glGetUniformLocation(program, name);
    if (location >= 0)
        gl.glUniform1i(location, unit);
}
} // namespace

bool MikuPan_GlesInit(GlesGetProc get_proc)
{
    bool ok = true;
#define LOAD(name) \
    gl.name = reinterpret_cast<decltype(&::name)>(get_proc(#name)); \
    ok = ok && gl.name != nullptr;
    GLES_FUNCTIONS(LOAD)
#undef LOAD
    return ok;
}

void MikuPan_GlesShutdown(void)
{
    for (size_t i = 0; i < buffers.size(); i++)
        MikuPan_GlesReleaseBuffer(static_cast<unsigned>(i + 1));
    for (size_t i = 0; i < textures.size(); i++)
        MikuPan_GlesReleaseTexture(static_cast<unsigned>(i + 1));
    for (GLuint &sampler : samplers)
    {
        if (sampler != 0)
            gl.glDeleteSamplers(1, &sampler);
        sampler = 0;
    }
    buffers.clear();
    textures.clear();
}

unsigned MikuPan_GlesCreateBuffer(GlesBuffer kind)
{
    Buffer b;
    gl.glGenBuffers(1, &b.buffer);
    b.target = kind == GlesBuffer::Vertex    ? GL_ARRAY_BUFFER
               : kind == GlesBuffer::Index   ? GL_ELEMENT_ARRAY_BUFFER
               : kind == GlesBuffer::Uniform ? GL_UNIFORM_BUFFER
                                             : GL_TEXTURE_BUFFER;
    if (kind == GlesBuffer::Texel)
        gl.glGenTextures(1, &b.view);
    return Store(buffers, b, &Buffer::buffer);
}

bool MikuPan_GlesUploadBuffer(unsigned id, unsigned size, const void *data)
{
    Buffer *b = FindBuffer(id);
    if (b == nullptr)
        return false;
    /* An index buffer binding belongs to the bound VAO: do not disturb it. */
    gl.glBindVertexArray(0);
    gl.glBindBuffer(b->target, b->buffer);
    /* Fresh storage each time, so the CPU never waits on an in-flight draw. */
    gl.glBufferData(b->target, size, data, GL_STREAM_DRAW);
    if (b->view != 0)
    {
        gl.glActiveTexture(GL_TEXTURE0 + GLES_UNIT_PALETTE);
        gl.glBindTexture(GL_TEXTURE_BUFFER, b->view);
        gl.glTexBuffer(GL_TEXTURE_BUFFER, GL_RGBA32F, b->buffer);
    }
    return true;
}

void MikuPan_GlesBindUniformBuffer(unsigned id, unsigned binding)
{
    if (Buffer *b = FindBuffer(id))
        gl.glBindBufferBase(GL_UNIFORM_BUFFER, binding, b->buffer);
}

void MikuPan_GlesBindPalette(unsigned id)
{
    if (Buffer *b = FindBuffer(id))
    {
        gl.glActiveTexture(GL_TEXTURE0 + GLES_UNIT_PALETTE);
        gl.glBindTexture(GL_TEXTURE_BUFFER, b->view);
    }
}

void MikuPan_GlesReleaseBuffer(unsigned id)
{
    if (Buffer *b = FindBuffer(id))
    {
        if (b->view != 0)
            gl.glDeleteTextures(1, &b->view);
        gl.glDeleteBuffers(1, &b->buffer);
        *b = Buffer();
    }
}

unsigned MikuPan_GlesCreateTexture(int width, int height, GlesFormat format,
                                   const void *pixels, int pitch, bool repeat,
                                   bool mipmaps)
{
    if (width <= 0 || height <= 0)
        return 0;
    Texture t;
    t.width = width;
    t.height = height;
    t.format = format;
    t.repeat = repeat;
    t.mipmaps = mipmaps && format == GlesFormat::RGBA8;

    int levels = 1;
    for (int side = width > height ? width : height; t.mipmaps && side > 1;
         side >>= 1)
        levels++;

    const GLenum internal = format == GlesFormat::RGBA8 ? GL_RGBA8
                            : format == GlesFormat::R8  ? GL_R8
                                                        : GL_DEPTH24_STENCIL8;
    gl.glGenTextures(1, &t.texture);
    gl.glActiveTexture(GL_TEXTURE0);
    gl.glBindTexture(GL_TEXTURE_2D, t.texture);
    gl.glTexStorage2D(GL_TEXTURE_2D, levels, internal, width, height);
    const unsigned id = Store(textures, t, &Texture::texture);
    if (pixels != nullptr)
        MikuPan_GlesUploadTexture(id, pixels, pitch);
    return id;
}

void MikuPan_GlesUploadTexture(unsigned id, const void *pixels, int pitch)
{
    Texture *t = FindTexture(id);
    if (t == nullptr || t->format == GlesFormat::Depth24Stencil8)
        return;
    const bool rgba = t->format == GlesFormat::RGBA8;
    gl.glActiveTexture(GL_TEXTURE0);
    gl.glBindTexture(GL_TEXTURE_2D, t->texture);
    gl.glPixelStorei(GL_UNPACK_ALIGNMENT, 1);
    gl.glPixelStorei(GL_UNPACK_ROW_LENGTH, pitch / (rgba ? 4 : 1));
    gl.glTexSubImage2D(GL_TEXTURE_2D, 0, 0, 0, t->width, t->height,
                       rgba ? GL_RGBA : GL_RED, GL_UNSIGNED_BYTE, pixels);
    gl.glPixelStorei(GL_UNPACK_ROW_LENGTH, 0);
    if (t->mipmaps)
        gl.glGenerateMipmap(GL_TEXTURE_2D);
}

void MikuPan_GlesBindTexture(unsigned id, int unit, bool nearest)
{
    if (Texture *t = FindTexture(id))
    {
        gl.glActiveTexture(GL_TEXTURE0 + unit);
        gl.glBindTexture(GL_TEXTURE_2D, t->texture);
        gl.glBindSampler(unit, Sampler((nearest ? 1 : 0) | (t->repeat ? 2 : 0)
                                       | (t->mipmaps ? 4 : 0)));
    }
}

void MikuPan_GlesReleaseTexture(unsigned id)
{
    if (Texture *t = FindTexture(id))
    {
        gl.glDeleteTextures(1, &t->texture);
        *t = Texture();
    }
}

unsigned MikuPan_GlesCreateProgram(const char *vertex, const char *fragment,
                                   char *log, int log_size)
{
    const GLuint vs = Compile(GL_VERTEX_SHADER, vertex, log, log_size);
    const GLuint fs =
        vs ? Compile(GL_FRAGMENT_SHADER, fragment, log, log_size) : 0;
    GLuint program = 0;
    if (vs != 0 && fs != 0)
    {
        program = gl.glCreateProgram();
        gl.glAttachShader(program, vs);
        gl.glAttachShader(program, fs);
        gl.glLinkProgram(program);
        GLint ok = 0;
        gl.glGetProgramiv(program, GL_LINK_STATUS, &ok);
        if (!ok)
        {
            gl.glGetProgramInfoLog(program, log_size, nullptr, log);
            gl.glDeleteProgram(program);
            program = 0;
        }
    }
    if (vs != 0)
        gl.glDeleteShader(vs);
    if (fs != 0)
        gl.glDeleteShader(fs);
    if (program != 0)
    {
        /* SPIRV-Cross names; the units are fixed for the program's life. */
        gl.glUseProgram(program);
        SetSampler(program, "SPIRV_Cross_CombineduTextureuTextureSampler",
                   GLES_UNIT_TEXTURE);
        SetSampler(program, "SPIRV_Cross_CombineduAuxTextureuAuxTextureSampler",
                   GLES_UNIT_AUX);
        SetSampler(program, "uBonePalette", GLES_UNIT_PALETTE);
    }
    return program;
}

void MikuPan_GlesUseProgram(unsigned program) { gl.glUseProgram(program); }
void MikuPan_GlesReleaseProgram(unsigned program) { gl.glDeleteProgram(program); }

const char *MikuPan_GlesDeviceCheck(void)
{
    /* Position comes from the palette, colour = texture * uniform. */
    static const char *vertex =
        "#version 320 es\n"
        "uniform highp samplerBuffer uBonePalette;\n"
        "void main() { gl_Position = texelFetch(uBonePalette, gl_VertexID); }\n";
    static const char *fragment =
        "#version 320 es\n"
        "precision highp float;\n"
        "uniform sampler2D SPIRV_Cross_CombineduTextureuTextureSampler;\n"
        "layout(binding = 0, std140) uniform Tint { vec4 tint; };\n"
        "out vec4 colour;\n"
        "void main() {\n"
        "  colour = texture(SPIRV_Cross_CombineduTextureuTextureSampler,\n"
        "                   vec2(0.5)) * tint;\n"
        "}\n";
    const float triangle[12] = {-1, -1, 0, 1, 3, -1, 0, 1, -1, 3, 0, 1};
    const float tint[4] = {1.0f, 0.0f, 1.0f, 1.0f};
    /* 2x2 white, rows padded to 12 bytes to exercise the pitch path. */
    unsigned char white[24];
    memset(white, 255, sizeof(white));

    char log[512] = "";
    const unsigned program =
        MikuPan_GlesCreateProgram(vertex, fragment, log, sizeof(log));
    if (program == 0)
        return "test program";
    const unsigned palette = MikuPan_GlesCreateBuffer(GlesBuffer::Texel);
    const unsigned uniforms = MikuPan_GlesCreateBuffer(GlesBuffer::Uniform);
    const unsigned source = MikuPan_GlesCreateTexture(
        2, 2, GlesFormat::RGBA8, white, 12, true, true);
    const unsigned target = MikuPan_GlesCreateTexture(
        4, 4, GlesFormat::RGBA8, nullptr, 0, false, false);
    const unsigned depth = MikuPan_GlesCreateTexture(
        4, 4, GlesFormat::Depth24Stencil8, nullptr, 0, false, false);
    MikuPan_GlesUploadBuffer(palette, sizeof(triangle), triangle);
    MikuPan_GlesUploadBuffer(uniforms, sizeof(tint), tint);

    GLuint framebuffer = 0, vertex_array = 0;
    gl.glGenFramebuffers(1, &framebuffer);
    gl.glBindFramebuffer(GL_FRAMEBUFFER, framebuffer);
    gl.glFramebufferTexture2D(GL_FRAMEBUFFER, GL_COLOR_ATTACHMENT0,
                              GL_TEXTURE_2D, FindTexture(target)->texture, 0);
    gl.glFramebufferTexture2D(GL_FRAMEBUFFER, GL_DEPTH_STENCIL_ATTACHMENT,
                              GL_TEXTURE_2D, FindTexture(depth)->texture, 0);

    const char *failed = nullptr;
    if (gl.glCheckFramebufferStatus(GL_FRAMEBUFFER) != GL_FRAMEBUFFER_COMPLETE)
        failed = "framebuffer";
    else
    {
        gl.glGenVertexArrays(1, &vertex_array);
        gl.glBindVertexArray(vertex_array);
        gl.glViewport(0, 0, 4, 4);
        MikuPan_GlesUseProgram(program);
        MikuPan_GlesBindPalette(palette);
        MikuPan_GlesBindUniformBuffer(uniforms, 0);
        MikuPan_GlesBindTexture(source, GLES_UNIT_TEXTURE, false);
        gl.glDrawArrays(GL_TRIANGLES, 0, 3);
        unsigned char pixel[4] = {0};
        gl.glReadPixels(1, 1, 1, 1, GL_RGBA, GL_UNSIGNED_BYTE, pixel);
        if (gl.glGetError() != GL_NO_ERROR)
            failed = "GL error";
        else if (pixel[0] != 255 || pixel[1] != 0 || pixel[2] != 255)
            failed = "pixel colour";
    }

    gl.glBindFramebuffer(GL_FRAMEBUFFER, 0);
    gl.glBindVertexArray(0);
    gl.glBindSampler(GLES_UNIT_TEXTURE, 0);
    gl.glDeleteFramebuffers(1, &framebuffer);
    gl.glDeleteVertexArrays(1, &vertex_array);
    MikuPan_GlesReleaseProgram(program);
    MikuPan_GlesShutdown();
    return failed;
}

MIKUPAN_NAMESPACE_END
#endif
