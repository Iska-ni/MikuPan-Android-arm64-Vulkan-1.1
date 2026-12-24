#include "mikupan/mikupan_region.h"
#ifndef MIKUPAN_GLES_TEST_H
#define MIKUPAN_GLES_TEST_H

MIKUPAN_NAMESPACE_BEGIN

/// Android only. Creates a temporary OpenGL ES 3.2 window, clears it, compiles
/// and links every shader program on the device driver, shows the result and
/// tears everything down. Call before the game window exists.
void MikuPan_GLESSelfTest(void);

MIKUPAN_NAMESPACE_END
#endif // MIKUPAN_GLES_TEST_H
