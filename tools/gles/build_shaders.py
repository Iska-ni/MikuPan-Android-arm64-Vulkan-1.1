#!/usr/bin/env python3
"""Convert MikuPan's SPIR-V shaders to GLSL ES 3.20, then compile and link them.

Run from the repository root, after the SPIR-V has been generated.
Needs the spirv-cross CLI, libEGL and libGLESv2.
"""
import ctypes as C
import os
import re
import subprocess
import sys
from pathlib import Path

SPIRV = Path("resources/shaders/spirv")
OUT = Path("resources/shaders/gles")
TABLE = Path("src/mikupan/rendering/mikupan_shader.cpp")


def programs():
    """(vertex, fragment) pairs, read from the game's own shader table."""
    table = TABLE.read_text().split("shader_file_name[MAX_SHADER_PROGRAMS][3]")[1]
    names = re.findall(r'hlsl/([\w.]+)\.hlsl"', table.split("};")[0])
    return list(zip(names[::2], names[1::2]))


def convert(name):
    cmd = ["spirv-cross", str(SPIRV / f"{name}.spv"), "--es", "--version", "320",
           "--output", str(OUT / f"{name}.glsl")]
    if name.endswith(".vert"):
        cmd.append("--fixup-clipspace")  # Vulkan depth 0..1 -> GL -1..1
    subprocess.run(cmd, check=True)
    path = OUT / f"{name}.glsl"
    path.write_text(use_texture_buffers(path.read_text()))


def use_texture_buffers(source):
    """GLES 3.2 allows zero vertex storage blocks, but always has samplerBuffer.

    Read-only vec4 arrays become texture buffers (RGBA32F on the CPU side).
    """
    block = re.compile(r"layout\([^)]*std430\) readonly buffer \w+\s*"
                       r"\{\s*vec4 _m0\[\];\s*\} (\w+);")
    for name in block.findall(source):
        source = re.sub(rf"\b{name}\._m0\[([^\[\]]+)\]",
                        rf"texelFetch({name}, int(\1))", source)
    return block.sub(r"uniform highp samplerBuffer \1;", source)


class GLES:
    """Headless OpenGL ES 3.2 context, used only for compiling and linking."""

    def __init__(self):
        os.environ.setdefault("EGL_PLATFORM", "surfaceless")
        egl = C.CDLL("libEGL.so.1")
        egl.eglGetDisplay.restype = C.c_void_p
        egl.eglGetDisplay.argtypes = [C.c_void_p]
        egl.eglInitialize.argtypes = [C.c_void_p] * 3
        egl.eglChooseConfig.argtypes = [C.c_void_p, C.c_void_p, C.c_void_p,
                                        C.c_int, C.c_void_p]
        egl.eglCreateContext.restype = C.c_void_p
        egl.eglCreateContext.argtypes = [C.c_void_p] * 4
        egl.eglMakeCurrent.argtypes = [C.c_void_p] * 4
        dpy = egl.eglGetDisplay(None)
        if not egl.eglInitialize(dpy, None, None):
            sys.exit("EGL initialisation failed")
        egl.eglBindAPI(0x30A0)  # OpenGL ES
        cfg, count = C.c_void_p(), C.c_int()
        attrs = (C.c_int * 5)(0x3040, 0x40, 0x3033, 0, 0x3038)
        egl.eglChooseConfig(dpy, attrs, C.byref(cfg), 1, C.byref(count))
        version = (C.c_int * 5)(0x3098, 3, 0x30FB, 2, 0x3038)
        ctx = egl.eglCreateContext(dpy, cfg, None, version)
        if not ctx or not egl.eglMakeCurrent(dpy, None, None, ctx):
            sys.exit("Could not create an OpenGL ES 3.2 context")
        self.gl = C.CDLL("libGLESv2.so.2")

    def _log(self, getter, obj):
        buf = C.create_string_buffer(8192)
        getter(obj, len(buf), None, buf)
        return buf.value.decode(errors="replace")

    def shader(self, kind, source):
        obj = self.gl.glCreateShader(0x8B31 if kind == "vert" else 0x8B30)
        text = C.c_char_p(source.encode())
        self.gl.glShaderSource(obj, 1, C.byref(text), None)
        self.gl.glCompileShader(obj)
        ok = C.c_int()
        self.gl.glGetShaderiv(obj, 0x8B81, C.byref(ok))
        return obj, "" if ok.value else self._log(self.gl.glGetShaderInfoLog, obj)

    def link(self, vert, frag):
        program = self.gl.glCreateProgram()
        self.gl.glAttachShader(program, vert)
        self.gl.glAttachShader(program, frag)
        self.gl.glLinkProgram(program)
        ok = C.c_int()
        self.gl.glGetProgramiv(program, 0x8B82, C.byref(ok))
        return "" if ok.value else self._log(self.gl.glGetProgramInfoLog, program)


def main():
    pairs = programs()
    OUT.mkdir(parents=True, exist_ok=True)
    for name in sorted({n for pair in pairs for n in pair}):
        convert(name)

    gles, failures = GLES(), 0
    for vert, frag in pairs:
        sources = [(OUT / f"{n}.glsl").read_text() for n in (vert, frag)]
        vs, vs_log = gles.shader("vert", sources[0])
        fs, fs_log = gles.shader("frag", sources[1])
        log = vs_log + fs_log or gles.link(vs, fs)
        failures += bool(log)
        note = " [still uses a storage buffer]" if re.search(r"\bbuffer\s+\w+", sources[0]) else ""
        print(f"{'FAIL' if log else 'ok  '} {vert} + {frag}{note}")
        if log:
            print(log)
    print(f"{len(pairs) - failures}/{len(pairs)} programs compiled and linked")
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
