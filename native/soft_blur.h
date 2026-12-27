#ifndef GJ_SOFT_BLUR_H
#define GJ_SOFT_BLUR_H
// soft_blur.h - BOX and GAUSSIAN blur of a 32-bit picture in place, by any radius (a fraction too).
//
// BOX: every pixel the mean of the square 2r+1 wide round it. GAUSSIAN: three boxes one after
// another, as wide as the one box in all, so changing the kind keeps how much it blurs. The time
// does not grow with the radius. See-through pixels count for nothing: colors never bleed out of
// them. The picture goes on past its edges with its last pixel. Unit: DEV/blur/unit.cpp.
#include <cstdint>
#include <cmath>
#include <vector>
#include <algorithm>
#pragma GCC push_options
#pragma GCC optimize ("O3")
namespace gjsb {
// one box along the rows / down the columns: r whole pixels each way and f of the next
static void pass_h(const uint16_t *s, uint16_t *d, int w, int h, int r, float f) {
    const float k = 1.0f / (2 * r + 1 + 2 * f);
    for (int y = 0; y < h; ++y, s += (size_t)w * 4, d += (size_t)w * 4) {
        auto at = [&](int x) { return s + (size_t)(x < 0 ? 0 : x >= w ? w - 1 : x) * 4; };
        uint32_t a[4] = {0, 0, 0, 0};
        for (int x = -r; x <= r; ++x) { const uint16_t *p = at(x); for (int c = 0; c < 4; ++c) a[c] += p[c]; }
        for (int x = 0; x < w; ++x) {
            const uint16_t *l = at(x - r - 1), *n = at(x + r + 1), *o = at(x - r);
            for (int c = 0; c < 4; ++c) {
                d[(size_t)x * 4 + c] = (uint16_t)(((float)a[c] + f * (float)(l[c] + n[c])) * k + 0.5f);
                a[c] += n[c]; a[c] -= o[c];
            }
        }
    }
}
static void pass_v(const uint16_t *s, uint16_t *d, int w, int h, int r, float f) {
    const float k = 1.0f / (2 * r + 1 + 2 * f);
    const size_t m = (size_t)w * 4;
    std::vector<uint32_t> a(m, 0);
    auto at = [&](int y) { return s + (size_t)(y < 0 ? 0 : y >= h ? h - 1 : y) * m; };
    for (int y = -r; y <= r; ++y) { const uint16_t *p = at(y); for (size_t i = 0; i < m; ++i) a[i] += p[i]; }
    for (int y = 0; y < h; ++y) {
        const uint16_t *l = at(y - r - 1), *n = at(y + r + 1), *o = at(y - r);
        uint16_t *q = d + (size_t)y * m;
        for (size_t i = 0; i < m; ++i) {
            q[i] = (uint16_t)(((float)a[i] + f * (float)(l[i] + n[i])) * k + 0.5f);
            a[i] += n[i]; a[i] -= o[i];
        }
    }
}
} // namespace gjsb

extern "C" void gj_soft_blur(intptr_t imgP, int32_t w, int32_t h, float radius, int32_t gauss) {
    if (!imgP || w < 1 || h < 1 || !(radius > 0.001f)) return;
    uint32_t *p = (uint32_t *)imgP;
    const size_t n = (size_t)w * h;
    radius = std::min(radius, (float)std::min(30000, std::max(w, h)));
    // three boxes of radius b spread as much as one of radius r: 3 b (b + 1) = r (r + 1)
    if (gauss) radius = (std::sqrt(1.0f + 4.0f * radius * (radius + 1) / 3.0f) - 1) / 2;
    const int r = (int)radius; const float f = radius - r;
    std::vector<uint16_t> a(n * 4), b(n * 4);
    for (size_t i = 0; i < n; ++i) {
        const uint32_t v = p[i], al = v >> 24;
        a[i * 4] = (uint16_t)(((v >> 16) & 255) * al); a[i * 4 + 1] = (uint16_t)(((v >> 8) & 255) * al);
        a[i * 4 + 2] = (uint16_t)((v & 255) * al); a[i * 4 + 3] = (uint16_t)(al * 255);
    }
    for (int t = gauss ? 3 : 1; t > 0; --t) {
        gjsb::pass_h(a.data(), b.data(), w, h, r, f);
        gjsb::pass_v(b.data(), a.data(), w, h, r, f);
    }
    for (size_t i = 0; i < n; ++i) {
        const float al = a[i * 4 + 3];
        const uint32_t ai = (uint32_t)(al / 255.0f + 0.5f);
        if (ai == 0) { p[i] = 0; continue; }
        const float k = 255.0f / al;
        auto ch = [&](int c) { return std::min<uint32_t>(255, (uint32_t)(a[i * 4 + c] * k + 0.5f)); };
        p[i] = ai << 24 | ch(0) << 16 | ch(1) << 8 | ch(2);
    }
}
#pragma GCC pop_options
#endif
