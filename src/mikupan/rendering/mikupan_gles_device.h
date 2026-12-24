#include "mikupan/mikupan_region.h"
#ifndef MIKUPAN_GLES_DEVICE_H
#define MIKUPAN_GLES_DEVICE_H

/* OpenGL ES 3.2 resources: buffers, textures, samplers and programs.
 * No SDL types, so it can be tested on a desktop driver. Every call needs the
 * GLES context to be current on the calling thread. Id 0 means failure. */

MIKUPAN_NAMESPACE_BEGIN

enum class GlesBuffer { Vertex, Index, Uniform, Texel /* RGBA32F palette */ };
enum class GlesFormat { RGBA8, R8, Depth24Stencil8 };

/* Texture units, matching what the converted shaders sample. */
enum { GLES_UNIT_TEXTURE = 0, GLES_UNIT_AUX = 1, GLES_UNIT_PALETTE = 2 };

typedef void *(*GlesGetProc)(const char *name);

bool MikuPan_GlesInit(GlesGetProc get_proc);
void MikuPan_GlesShutdown(void);

unsigned MikuPan_GlesCreateBuffer(GlesBuffer kind);
bool MikuPan_GlesUploadBuffer(unsigned id, unsigned size, const void *data);
void MikuPan_GlesBindUniformBuffer(unsigned id, unsigned binding);
void MikuPan_GlesBindPalette(unsigned id);
void MikuPan_GlesReleaseBuffer(unsigned id);

/* pixels may be NULL (render targets). pitch is in bytes, 0 = tightly packed. */
unsigned MikuPan_GlesCreateTexture(int width, int height, GlesFormat format,
                                   const void *pixels, int pitch, bool repeat,
                                   bool mipmaps);
void MikuPan_GlesUploadTexture(unsigned id, const void *pixels, int pitch);
void MikuPan_GlesBindTexture(unsigned id, int unit, bool nearest);
void MikuPan_GlesReleaseTexture(unsigned id);

/* Returns 0 and fills log on a compile or link failure. */
unsigned MikuPan_GlesCreateProgram(const char *vertex, const char *fragment,
                                   char *log, int log_size);
void MikuPan_GlesUseProgram(unsigned program);
void MikuPan_GlesReleaseProgram(unsigned program);

/* Draws with the resources above into an offscreen texture and reads the
 * pixel back. Returns NULL on success, else the step that failed. Releases
 * every buffer, texture and sampler, so only use it before the game does. */
const char *MikuPan_GlesDeviceCheck(void);

MIKUPAN_NAMESPACE_END
#endif // MIKUPAN_GLES_DEVICE_H
