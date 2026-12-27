#ifndef GJ_AA_PALETTE_H
#define GJ_AA_PALETTE_H
// -----------------------------------------------------------------------------
// PALETTE ONLY for anti-aliasing (TOOLS/AA): a pixel that would be an in-between color takes
// the palette color that looks nearest (native/pal_near.h) instead, and an edge over nothing
// is solid from half coverage on, clear below it - never half see-through.
//   aap_set    the palette: n colors, three int32 each (copied)
//   aap_near   the nearest palette color to 0xRRGGBB (remembered per color)
//   aap_cover  color col at coverage cov (0 - 1) over pixel bk
//   aap_fit    a resampled pixel, given the source pixel nearest to its place
//   aap_fit_image  the same for a whole picture made by gj_aa_resample
//   aap_box    a picture drawn s times as big, brought down and laid over dst (SS_ssaa_end)
// Colors that were not mixed are kept as they are, palette or not: only in-between ones move.
// DEV/aa/unit.cpp checks it. _OFFSET args arrive as intptr_t.
// -----------------------------------------------------------------------------
#include <cstdint>
#include <unordered_map>
#include <vector>
#include "pal_near.h"

static std::vector<int32_t> aap_pal;
static std::unordered_map<uint32_t, uint32_t> aap_memo;

extern "C" void aap_set(intptr_t p, int32_t n) {
    const int32_t *q = (const int32_t *)p;
    std::vector<int32_t> v;
    if (q && n > 0) v.assign(q, q + (size_t)n * 3);
    if (v == aap_pal) return;
    aap_pal.swap(v);
    aap_memo.clear();
}
extern "C" uint32_t aap_near(uint32_t rgb) {
    rgb &= 0xFFFFFFu;
    if (aap_pal.empty()) return rgb;
    auto it = aap_memo.find(rgb);
    if (it != aap_memo.end()) return it->second;
    if (aap_memo.size() > 200000) aap_memo.clear();
    int32_t i = gj_pal_look((rgb >> 16) & 255, (rgb >> 8) & 255, rgb & 255, (uintptr_t)aap_pal.data(), (int32_t)(aap_pal.size() / 3));
    const int32_t *c = &aap_pal[(size_t)i * 3];
    return aap_memo[rgb] = ((uint32_t)c[0] << 16) | ((uint32_t)c[1] << 8) | (uint32_t)c[2];
}
extern "C" uint32_t aap_cover(uint32_t col, float cov, uint32_t bk) {
    const uint32_t ca = col >> 24, ba = bk >> 24;
    if (cov <= 0 || ca == 0) return bk;
    if (cov > 1) cov = 1;
    if (ba == 0) return cov >= 0.5f ? col : bk;
    const float sa = ca / 255.0f * cov, dw = ba / 255.0f * (1 - sa), oa = sa + dw;
    uint32_t rgb = 0;
    for (int s = 16; s >= 0; s -= 8) {
        int32_t v = (int32_t)((((col >> s) & 255) * sa + ((bk >> s) & 255) * dw) / oa + 0.5f);
        rgb |= (uint32_t)(v < 0 ? 0 : v > 255 ? 255 : v) << s;
    }
    if (rgb != (col & 0xFFFFFFu) && rgb != (bk & 0xFFFFFFu)) rgb = aap_near(rgb);
    return ((cov >= 0.5f && ca > ba ? ca : ba) << 24) | rgb;
}
extern "C" uint32_t aap_fit(uint32_t px, uint32_t src) {
    if (px == src) return px;
    const uint32_t a = px >> 24, na = src >> 24;
    // (a see-through picture keeps how see-through it is: half of that is the edge)
    const uint32_t full = na ? na : 255;
    if (a * 2 < full) return 0;
    uint32_t rgb = px & 0xFFFFFFu;
    if (na == 0 || rgb != (src & 0xFFFFFFu)) rgb = aap_near(rgb);
    return (full << 24) | rgb;
}
extern "C" void aap_fit_image(intptr_t dst_, int32_t dw, int32_t dh, intptr_t src_, int32_t stride,
                              int32_t sx, int32_t sy, int32_t sw, int32_t sh) {
    uint32_t *dst = (uint32_t *)dst_;
    const uint32_t *src = (const uint32_t *)src_;
    if (!dst || !src || dw < 1 || dh < 1 || sw < 1 || sh < 1) return;
    for (int32_t y = 0; y < dh; y++) {
        const uint32_t *row = src + (int64_t)(sy + (int32_t)(((int64_t)y * 2 + 1) * sh / (2 * (int64_t)dh))) * stride + sx;
        for (int32_t x = 0; x < dw; x++) {
            uint32_t &p = dst[(int64_t)y * dw + x];
            p = aap_fit(p, row[((int64_t)x * 2 + 1) * sw / (2 * (int64_t)dw)]);
        }
    }
}
extern "C" void aap_box(intptr_t hi_, int32_t hw, int32_t hh, int32_t s, intptr_t dst_, int32_t dw, int32_t dh, int32_t ox, int32_t oy) {
    const uint32_t *hi = (const uint32_t *)hi_;
    uint32_t *dst = (uint32_t *)dst_;
    if (!hi || !dst || s < 1) return;
    for (int32_t y = 0; y < hh / s; y++) {
        const int32_t ty = oy + y;
        if (ty < 0 || ty >= dh) continue;
        for (int32_t x = 0; x < hw / s; x++) {
            const int32_t tx = ox + x;
            if (tx < 0 || tx >= dw) continue;
            uint32_t n = 0, a = 0, first = 0;
            uint64_t c[3] = {0, 0, 0};
            bool same = true;
            for (int32_t j = 0; j < s; j++) {
                const uint32_t *row = hi + (int64_t)(y * s + j) * hw + x * s;
                for (int32_t i = 0; i < s; i++) {
                    const uint32_t p = row[i], pa = p >> 24;
                    if (!pa) continue;
                    if (!n) first = p; else if (p != first) same = false;
                    n++; a += pa;
                    for (int k = 0; k < 3; k++) c[k] += (uint64_t)((p >> (16 - 8 * k)) & 255) * pa;
                }
            }
            if (!n) continue;
            uint32_t col = first;
            if (!same) {
                uint32_t rgb = 0;
                for (int k = 0; k < 3; k++) rgb = (rgb << 8) | (uint32_t)((c[k] + a / 2) / a);
                col = (((a + n / 2) / n) << 24) | aap_near(rgb);
            }
            uint32_t &d = dst[(int64_t)ty * dw + tx];
            d = aap_cover(col, (float)n / (s * s), d);
        }
    }
}
#endif // GJ_AA_PALETTE_H
