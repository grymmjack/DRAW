#ifndef DRAW_SNAP_BOX_H
#define DRAW_SNAP_BOX_H
// The box round a 32-bit picture's pixels that are not clear (TOOLS/SNAP: SNAP TO OBJECTS on pixel
// layers). Scans from the four sides, so a picture with much in it is quick.
// snb_box(px, stride, x, y, w, h): 1 = there is something, 0 = all clear. snb_at(k): x1, y1, x2, y2 (the last pixels, from x, y).
#include <cstdint>
static int32_t snb_r[4];
extern "C" int32_t snb_box(intptr_t p, int32_t stride, int32_t x0, int32_t y0, int32_t w, int32_t h) {
    const uint32_t* a = (const uint32_t*)p;
    int32_t y1 = 0, y2 = h - 1, x1 = w, x2 = -1;
    if (!a || w < 1 || h < 1) return 0;
    a += (size_t)y0 * stride + x0;
    auto row = [&](int32_t y) { const uint32_t* r = a + (size_t)y * stride; for (int32_t x = 0; x < w; x++) if (r[x] >> 24) return true; return false; };
    while (y1 < h && !row(y1)) y1++;
    if (y1 >= h) return 0;
    while (y2 > y1 && !row(y2)) y2--;
    for (int32_t y = y1; y <= y2; y++) {
        const uint32_t* r = a + (size_t)y * stride;
        for (int32_t x = 0; x < x1; x++) if (r[x] >> 24) { x1 = x; break; }
        for (int32_t x = w - 1; x > x2; x--) if (r[x] >> 24) { x2 = x; break; }
    }
    snb_r[0] = x1; snb_r[1] = y1; snb_r[2] = x2; snb_r[3] = y2;
    return 1;
}
extern "C" int32_t snb_at(int32_t k) { return snb_r[k & 3]; }
#endif
