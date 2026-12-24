#include "mikupan/mikupan_region.h"
#include "mikupan_gles_test.h"

#ifdef __ANDROID__
#include <GLES3/gl32.h>
#include <SDL3/SDL.h>
#include <string>

#include "mikupan/debug/mikupan_logging_c.h"
#include "mikupan/io/mikupan_file_c.h"
#include "mikupan_gles_device.h"
#include "mikupan_shader.h"

MIKUPAN_NAMESPACE_BEGIN

/* Defined in mikupan_shader.cpp. */
extern const char *shader_file_name[MAX_SHADER_PROGRAMS][3];

namespace
{
/* Looked up at run time, so the APK does not link against libGLESv3. */
#define GL(name) \
    reinterpret_cast<decltype(&::name)>(SDL_GL_GetProcAddress(#name))

/* ".../hlsl/sprite.vert.hlsl" -> resources/shaders/gles/sprite.vert.glsl */
GLuint Compile(const char *hlsl_path, GLenum stage, std::string &error)
{
    std::string name = hlsl_path;
    name = name.substr(name.find_last_of('/') + 1);
    name = name.substr(0, name.size() - 5); /* ".hlsl" */
    const std::string relative = "resources/shaders/gles/" + name + ".glsl";

    char path[512];
    size_t size = 0;
    void *source = nullptr;
    if (MikuPan_ResolveBasePath(relative.c_str(), path, sizeof(path)))
        source = SDL_LoadFile(path, &size);
    if (source == nullptr)
    {
        error = "missing " + relative;
        return 0;
    }

    const GLuint shader = GL(glCreateShader)(stage);
    const GLchar *text = static_cast<const GLchar *>(source);
    const GLint length = static_cast<GLint>(size);
    GL(glShaderSource)(shader, 1, &text, &length);
    GL(glCompileShader)(shader);
    SDL_free(source);

    GLint ok = 0;
    GL(glGetShaderiv)(shader, GL_COMPILE_STATUS, &ok);
    if (!ok)
    {
        char log[1024] = "";
        GL(glGetShaderInfoLog)(shader, sizeof(log), nullptr, log);
        error = name + ": " + log;
    }
    return shader;
}

std::string TestPrograms(int &passed)
{
    std::string first_error;
    for (int i = 0; i < MAX_SHADER_PROGRAMS; i++)
    {
        std::string error;
        const GLuint vs =
            Compile(shader_file_name[i][0], GL_VERTEX_SHADER, error);
        GLuint fs = 0;
        if (error.empty())
            fs = Compile(shader_file_name[i][2], GL_FRAGMENT_SHADER, error);

        const GLuint program = GL(glCreateProgram)();
        if (error.empty())
        {
            GL(glAttachShader)(program, vs);
            GL(glAttachShader)(program, fs);
            GL(glLinkProgram)(program);
            GLint ok = 0;
            GL(glGetProgramiv)(program, GL_LINK_STATUS, &ok);
            if (!ok)
            {
                char log[1024] = "";
                GL(glGetProgramInfoLog)(program, sizeof(log), nullptr, log);
                error = std::string("link: ") + log;
            }
        }

        if (error.empty())
            passed++;
        else
        {
            info_log("GLES test, program %d: %s", i, error.c_str());
            if (first_error.empty())
                first_error = error;
        }
        GL(glDeleteProgram)(program);
        GL(glDeleteShader)(vs);
        GL(glDeleteShader)(fs);
    }
    return first_error;
}
void *GetProc(const char *name)
{
    return reinterpret_cast<void *>(SDL_GL_GetProcAddress(name));
}
} // namespace

void MikuPan_GLESSelfTest(void)
{
    SDL_GL_SetAttribute(SDL_GL_CONTEXT_PROFILE_MASK, SDL_GL_CONTEXT_PROFILE_ES);
    SDL_GL_SetAttribute(SDL_GL_CONTEXT_MAJOR_VERSION, 3);
    SDL_GL_SetAttribute(SDL_GL_CONTEXT_MINOR_VERSION, 2);
    SDL_GL_SetAttribute(SDL_GL_DEPTH_SIZE, 24);
    SDL_GL_SetAttribute(SDL_GL_STENCIL_SIZE, 8);

    std::string report;
    SDL_Window *window = SDL_CreateWindow(
        "MikuPan GLES test", 640, 480, SDL_WINDOW_OPENGL | SDL_WINDOW_FULLSCREEN);
    SDL_GLContext context =
        window != nullptr ? SDL_GL_CreateContext(window) : nullptr;

    if (context == nullptr)
    {
        report = std::string("Could not start OpenGL ES 3.2: ") + SDL_GetError();
    }
    else
    {
        int passed = 0;
        const std::string error = TestPrograms(passed);

        GLint vertex_ssbos = 0;
        GL(glGetIntegerv)(GL_MAX_VERTEX_SHADER_STORAGE_BLOCKS, &vertex_ssbos);
        report = std::string(reinterpret_cast<const char *>(
                     GL(glGetString)(GL_RENDERER)))
                 + "\n"
                 + reinterpret_cast<const char *>(GL(glGetString)(GL_VERSION))
                 + "\nShader programs: " + std::to_string(passed) + "/"
                 + std::to_string(static_cast<int>(MAX_SHADER_PROGRAMS))
                 + "\nVertex storage blocks: " + std::to_string(vertex_ssbos);
        const char *resources = MikuPan_GlesInit(GetProc)
                                    ? MikuPan_GlesDeviceCheck()
                                    : "loading functions";
        report += std::string("\nResources: ")
                  + (resources != nullptr ? resources : "ok");
        if (!error.empty())
            report += "\n\n" + error.substr(0, 600);

        /* Green: everything passed. Red: something failed. */
        const bool good =
            passed == MAX_SHADER_PROGRAMS && resources == nullptr;
        GL(glClearColor)(good ? 0.0f : 0.6f, good ? 0.5f : 0.0f, 0.0f, 1.0f);
        GL(glClear)(GL_COLOR_BUFFER_BIT);
        SDL_GL_SwapWindow(window);
        SDL_Delay(1500);
    }

    info_log("GLES test: %s", report.c_str());
    SDL_ShowSimpleMessageBox(SDL_MESSAGEBOX_INFORMATION,
                             "OpenGL ES test (the game will use Vulkan)",
                             report.c_str(), window);

    if (context != nullptr)
        SDL_GL_DestroyContext(context);
    if (window != nullptr)
        SDL_DestroyWindow(window);
    SDL_GL_ResetAttributes();
}

#undef GL

MIKUPAN_NAMESPACE_END
#endif // __ANDROID__
