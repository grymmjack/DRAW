#ifndef GJ_XF_SOFT_H
#define GJ_XF_SOFT_H
// -----------------------------------------------------------------------------
// The smooth way of XF_draw (TOOLS/ANIM-MVBRUSH: Move Brush turns, clips, layer lanes): src
// through a square-to-quad projection onto dst. Each pixel is the mean of n x n points looked
// up in src (4 x 4, 8 x 8 when it gets much smaller), so a turned picture keeps its sharp
// pixels and gets smooth edges, and a smaller one loses none of its lines.
//   xfs_draw  inv: 9 floats, dst pixel -> src 0 - 1 (x, y, w); op, tn 0 - 1; tint 0xRRGGBB;
//             erase: src's alpha takes away from dst; pal: PALETTE ONLY (native/aa_palette.h)
// DEV/aa/unit.cpp checks it.
// -----------------------------------------------------------------------------
#include <cmath>
#include <cstdint>
#include "aa_palette.h"

extern "C" void xfs_draw(intptr_t src_, int32_t W, int32_t H, intptr_t dst_, int32_t dw, int32_t dh, intptr_t inv_, int32_t x1, int32_t y1, int32_t x2, int32_t y2, float op, float tn, uint32_t tint, int32_t erase, int32_t pal) {
    const uint32_t *s = (const uint32_t *)src_; uint32_t *d = (uint32_t *)dst_; const float *m = (const float *)inv_;
    if (!s || !d || !m || W < 1 || H < 1) return;
    if (x1 < 0) x1 = 0;
    if (y1 < 0) y1 = 0;
    if (x2 > dw - 1) x2 = dw - 1;
    if (y2 > dh - 1) y2 = dh - 1;
    auto look = [&](double fx, double fy, double &u, double &v) { double w = m[6] * fx + m[7] * fy + m[8]; if (w == 0) return false; u = (m[0] * fx + m[1] * fy + m[2]) / w * W; v = (m[3] * fx + m[4] * fy + m[5]) / w * H; return true; };
    double a0, b0, a1, b1, a2, b2, cx = (x1 + x2 + 1) / 2.0, cy = (y1 + y2 + 1) / 2.0; int n = 4;
    if (look(cx, cy, a0, b0) && look(cx + 1, cy, a1, b1) && look(cx, cy + 1, a2, b2) && fabs((a1 - a0) * (b2 - b0) - (a2 - a0) * (b1 - b0)) > 6) n = 8;
    auto tinted = [&](uint32_t p) { if (tn <= 0) return p; auto ch = [&](int sh) { float v = (float)((p >> sh) & 255); v += ((float)((tint >> sh) & 255) - v) * tn; return (uint32_t)(v + 0.5f) << sh; }; return (p & 0xFF000000u) | ch(16) | ch(8) | ch(0); };
    for (int y = y1; y <= y2; y++) for (int x = x1; x <= x2; x++) {
        double A = 0, R = 0, G = 0, B = 0; uint32_t mid = 0, one = 0; bool first = true, mixed = false;
        for (int j = 0; j < n; j++) for (int i = 0; i < n; i++) {
            double u, v; uint32_t p = 0;
            if (look(x + (i + 0.5) / n, y + (j + 0.5) / n, u, v) && u >= 0 && v >= 0 && u < W && v < H) p = s[(size_t)(int)v * W + (int)u];
            if (!(p >> 24)) p = 0;
            if (first) { one = p; first = false; } else if (p != one) mixed = true;
            if (i == n / 2 && j == n / 2) mid = p;
            double a = p >> 24; A += a; R += a * ((p >> 16) & 255); G += a * ((p >> 8) & 255); B += a * (p & 255);
        }
        if (A <= 0) continue;
        uint32_t p = one;
        if (mixed) {
            p = (uint32_t)(A / (n * n) + 0.5) << 24 | (uint32_t)(R / A + 0.5) << 16 | (uint32_t)(G / A + 0.5) << 8 | (uint32_t)(B / A + 0.5);
            if (pal) p = aap_fit(p, mid);
            if (!(p >> 24)) continue;
        }
        p = tinted(p);
        float sa = (p >> 24) / 255.0f * op; uint32_t &q = d[(size_t)y * dw + x]; float da = (q >> 24) / 255.0f;
        if (erase) { q = (q & 0xFFFFFFu) | (uint32_t)(da * (1 - sa) * 255 + 0.5f) << 24; continue; }
        float oa = sa + da * (1 - sa);
        if (oa <= 0) continue;
        auto ch = [&](int sh) { return (uint32_t)((((p >> sh) & 255) * sa + ((q >> sh) & 255) * da * (1 - sa)) / oa + 0.5f) << sh; };
        q = (uint32_t)(oa * 255 + 0.5f) << 24 | ch(16) | ch(8) | ch(0);
    }
}
#endif
