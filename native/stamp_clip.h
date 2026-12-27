#ifndef GJ_STAMP_CLIP_H
#define GJ_STAMP_CLIP_H
// -----------------------------------------------------------------------------
// A custom brush stamp kept inside the selection and off a locked layer's transparent pixels
// (CUSTOM_BRUSH_render_in; Rick 2026-12-27: "when i draw a marquee i can paint inside it but also
// outside it"). The pixels under a stamp are put by, the stamp is laid as ever, then each pixel
// gets back as much of its old self as is not selected. _OFFSET args are intptr_t.
// -----------------------------------------------------------------------------
#include <cstdint>
#include <cstddef>
#include <vector>

static std::vector<uint32_t> gj_stamp_px;
static int32_t gj_stamp_x, gj_stamp_y, gj_stamp_w, gj_stamp_h;

// what is in w x h at x, y of img (iw x ih), cut to it
extern "C" void gj_stamp_keep(intptr_t img, int32_t iw, int32_t ih, int32_t x, int32_t y, int32_t w, int32_t h) {
    int32_t x2 = x + w, y2 = y + h;
    if (x < 0) x = 0;
    if (y < 0) y = 0;
    if (x2 > iw) x2 = iw;
    if (y2 > ih) y2 = ih;
    gj_stamp_x = x; gj_stamp_y = y;
    gj_stamp_w = img && x2 > x ? x2 - x : 0; gj_stamp_h = img && y2 > y ? y2 - y : 0;
    if (!gj_stamp_w || !gj_stamp_h) { gj_stamp_w = gj_stamp_h = 0; return; }
    gj_stamp_px.resize((size_t)gj_stamp_w * gj_stamp_h);
    const uint32_t *p = (const uint32_t *)img;
    for (int32_t r = 0; r < gj_stamp_h; ++r) for (int32_t c = 0; c < gj_stamp_w; ++c)
        gj_stamp_px[(size_t)r * gj_stamp_w + c] = p[(size_t)(y + r) * iw + x + c];
}

// a of the way from o to n, in straight alpha (0 = o, 255 = n)
static inline uint32_t gj_stamp_mix(uint32_t o, uint32_t n, uint32_t a) {
    const uint32_t oa = (o >> 24) * (255 - a), na = (n >> 24) * a, t = oa + na;
    if (!t) return 0;
    uint32_t r = ((t + 127) / 255) << 24;
    for (int s = 0; s < 24; s += 8) r |= ((((o >> s) & 255) * oa + ((n >> s) & 255) * na + t / 2) / t) << s;
    return r;
}

// after the stamp. Pixel (0, 0) of img is canvas pixel (ox, oy). Selected = canvas px bx1..bx2, by1..by2 (sel = 0:
// everything), by as much as the mask's alpha where it is white (mask = 0: all of the box). lock: pixels
// that were clear stay clear.
extern "C" void gj_stamp_clip(intptr_t img, int32_t iw, int32_t ox, int32_t oy, int32_t sel, int32_t bx1, int32_t by1, int32_t bx2, int32_t by2,
                              intptr_t mask, int32_t mw, int32_t mh, int32_t lock) {
    if (!img) return;
    uint32_t *p = (uint32_t *)img;
    const uint32_t *m = (const uint32_t *)mask;
    for (int32_t r = 0; r < gj_stamp_h; ++r) for (int32_t c = 0; c < gj_stamp_w; ++c) {
        const uint32_t o = gj_stamp_px[(size_t)r * gj_stamp_w + c];
        uint32_t &d = p[(size_t)(gj_stamp_y + r) * iw + gj_stamp_x + c];
        const int32_t x = gj_stamp_x + c + ox, y = gj_stamp_y + r + oy;
        uint32_t a = 255;
        if (lock && !(o >> 24)) a = 0;
        else if (sel) {
            if (x < bx1 || y < by1 || x > bx2 || y > by2) a = 0;
            else if (m) {
                const uint32_t v = x >= 0 && y >= 0 && x < mw && y < mh ? m[(size_t)y * mw + x] : 0;
                a = (v & 0xFFFFFFu) == 0xFFFFFFu ? v >> 24 : 0;
            }
        }
        if (a == 0) d = o;
        else if (a < 255 && d != o) d = gj_stamp_mix(o, d, a);
    }
    gj_stamp_w = gj_stamp_h = 0;
}
#endif
