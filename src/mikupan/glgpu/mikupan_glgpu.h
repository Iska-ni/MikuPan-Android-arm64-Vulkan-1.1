#ifndef MIKUPAN_GLGPU_H
#define MIKUPAN_GLGPU_H
/* OpenGL ES 3.2 stand-in for the SDL_GPU API. Built once, shared by both
 * engines and ImGui, so it is deliberately outside the region namespaces. */
#ifdef __cplusplus
extern "C" {
#endif
void mpgpu_set_gles(int enabled);
int mpgpu_is_gles(void);
/* Called once, after enough frames have reached the screen. */
void mpgpu_on_stable(void (*callback)(void));
#ifdef __cplusplus
}
#endif
#endif
