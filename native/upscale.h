#ifndef GJ_UPSCALE_H
#define GJ_UPSCALE_H
// -----------------------------------------------------------------------------
// Whole-number nearest-pixel upscale of a rect of one 32-bit QB64 image into another
// (OUTPUT/SCREEN.BM SCREEN_upscale_rect: the canvas onto screen 0 at the display scale).
// R4-42, Rick 2026-12-08: "simply moving the mouse over the menu bar is lagged ...
// everything is lagged". QB64-PE's scaling _PUTIMAGE took ~5.8 ms a frame for 958 x 514 ->
// 1916 x 1028 (a general stretch, per pixel); this is a row of copies plus memcpy.
//
// Source rect (x1, y1)-(x2, y2), inclusive, of an image sw px wide goes to
// (x1 * sc, y1 * sc) of an image dw px wide; the caller checks both are 32-bit, the
// destination is exactly sc x the source and the rect is inside both. sc = 1 is a copy.
// _OFFSET args arrive as intptr_t.
// -----------------------------------------------------------------------------
#include <cstdint>
#include <cstring>

#pragma GCC push_options
#pragma GCC optimize ("O3")

extern "C" void gj_upscale_rect(intptr_t src, int32_t sw, intptr_t dst, int32_t dw, int32_t sc,
                                int32_t x1, int32_t y1, int32_t x2, int32_t y2) {
    if (!src || !dst || sc < 1 || x2 < x1 || y2 < y1) return;
    const uint32_t *s = (const uint32_t *)src;
    uint32_t *d = (uint32_t *)dst;
    const int32_t n = x2 - x1 + 1;          // source px a row
    const size_t rowBytes = (size_t)n * sc * 4;
    for (int32_t y = y1; y <= y2; ++y) {
        const uint32_t *sr = s + (size_t)y * sw + x1;
        uint32_t *dr = d + (size_t)y * sc * dw + (size_t)x1 * sc;
        if (sc == 1) {
            std::memcpy(dr, sr, rowBytes);
            continue;
        }
        if (sc == 2) {
            for (int32_t x = 0; x < n; ++x) { const uint32_t p = sr[x]; dr[2 * x] = p; dr[2 * x + 1] = p; }
        } else if (sc == 3) {
            for (int32_t x = 0; x < n; ++x) { const uint32_t p = sr[x]; uint32_t *o = dr + 3 * x; o[0] = p; o[1] = p; o[2] = p; }
        } else {
            uint32_t *o = dr;
            for (int32_t x = 0; x < n; ++x) { const uint32_t p = sr[x]; for (int32_t k = 0; k < sc; ++k) *o++ = p; }
        }
        for (int32_t k = 1; k < sc; ++k) std::memcpy(dr + (size_t)k * dw, dr, rowBytes);
    }
}

#pragma GCC pop_options
#endif
