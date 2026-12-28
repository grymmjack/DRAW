#ifndef GJ_SHARP_ZOOM_H
#define GJ_SHARP_ZOOM_H
// -----------------------------------------------------------------------------
// The canvas at the window's own pixels (OUTPUT/SHARP; PLANS/SHARP-ZOOM.md). DRAW draws its
// screen at window / display scale and enlarges that (native/upscale.h), so a zoomed-out picture
// had 1/scale of the detail the screen can show. Here the picture is shrunk once more, straight to
// screen px (FINE), over what lay under it, and put in place of every enlarged px that still is
// the plain picture: a px something was drawn over (grid, handles, brush, panel) stays enlarged.
//
//   gj_sharp_begin  the screen canvas before the picture is drawn: what is under it
//   gj_sharp_layer  the picture (canvas px) at (dx, dy), stepx / stepy = canvas px a screen px
//   gj_sharp_end    the screen canvas after it: the px to look for (LOW)
//   gj_sharp_put    after a rect was enlarged onto the window: the fine px over it
//
// aa = 1: each screen px is the mean of the part of the picture it covers, by exact area (a px
// half covered counts half), alpha premultiplied; 0: the nearest canvas px. Tested by
// DEV/sharp-zoom/unit.cpp. QB64 ARGB buffers; _OFFSET args arrive as intptr_t.
// -----------------------------------------------------------------------------
#include <algorithm>
#include <cmath>
#include <cstdint>
#include <cstring>
#include <thread>
#include <vector>

#pragma GCC push_options
#pragma GCC optimize ("O3")

namespace shz {
static std::vector<uint32_t> under, low, fine;
static int32_t W = 0, H = 0, SC = 0;              // the screen canvas, the display scale
static int32_t bx1 = 0, by1 = 0, bx2 = -1, by2 = -1; // the picture on it (viewport px, inclusive)
static bool valid = false;

struct span { int32_t a, b; float wa, wb; };       // source px a..b, the first / last one's share
static inline span span_of(int32_t f, double step, int32_t n) {
    const double p = f * step, q = p + step;
    span s;
    s.a = (int32_t)std::floor(p + 1e-6);
    s.b = (int32_t)std::ceil(q - 1e-6) - 1;
    if (s.b < s.a) s.b = s.a;
    s.wa = (float)(std::min(q, (double)s.a + 1) - p);
    s.wb = (float)(q - std::max(p, (double)s.b));
    if (s.a > n - 1) { s.a = s.b = n - 1; }         // past the end: its last px again
    if (s.b > n - 1) { s.b = n - 1; s.wb = 1.f; }
    if (s.a == s.b) s.wa = s.wb = 1.f;
    return s;
}
static inline uint32_t over(uint32_t u, float r, float g, float b, float a) { // premultiplied, 0..255
    const float k = 1.f - a * (1.f / 255.f);
    const int32_t R = (int32_t)(r + ((u >> 16) & 255) * k + .5f), G = (int32_t)(g + ((u >> 8) & 255) * k + .5f),
                  B = (int32_t)(b + (u & 255) * k + .5f);
    return 0xFF000000u | ((uint32_t)std::min(R, 255) << 16) | ((uint32_t)std::min(G, 255) << 8) | (uint32_t)std::min(B, 255);
}
static inline uint32_t over1(uint32_t u, uint32_t c) {
    const uint32_t a = c >> 24;
    if (a == 255) return c;
    if (a == 0) return u | 0xFF000000u;
    const float f = a * (1.f / 255.f);
    return over(u, ((c >> 16) & 255) * f, ((c >> 8) & 255) * f, (c & 255) * f, (float)a);
}
} // namespace shz

extern "C" void gj_sharp_drop() { shz::valid = false; }

extern "C" void gj_sharp_begin(intptr_t canvas, int32_t w, int32_t h, int32_t sc) {
    using namespace shz;
    valid = false;
    if (!canvas || w < 1 || h < 1 || sc < 2) return;
    W = w; H = h; SC = sc;
    under.resize((size_t)w * h); low.resize((size_t)w * h);
    fine.resize((size_t)w * h * sc * sc);
    std::memcpy(under.data(), (const void *)canvas, (size_t)w * h * 4);
    bx1 = w; by1 = h; bx2 = by2 = -1;
}

// The picture src (sw x sh) at viewport (dx, dy), zw x zh viewport px there.
extern "C" void gj_sharp_layer(intptr_t src_, int32_t sw, int32_t sh, int32_t dx, int32_t dy, int32_t zw, int32_t zh,
                          double stepx, double stepy, int32_t aa) {
    using namespace shz;
    const uint32_t *src = (const uint32_t *)src_;
    if (!src || SC < 2 || sw < 1 || sh < 1 || stepx <= 0 || stepy <= 0) return;
    if (std::fabs(stepx - 1) < 1e-4) stepx = 1;
    if (std::fabs(stepy - 1) < 1e-4) stepy = 1;
    const int32_t vx1 = std::max(0, dx), vy1 = std::max(0, dy), vx2 = std::min(W, dx + zw) - 1, vy2 = std::min(H, dy + zh) - 1;
    if (vx2 < vx1 || vy2 < vy1) return;
    bx1 = std::min(bx1, vx1); by1 = std::min(by1, vy1); bx2 = std::max(bx2, vx2); by2 = std::max(by2, vy2);
    const int32_t fx1 = (vx1 - dx) * SC, n = (vx2 - vx1 + 1) * SC, fw = W * SC;
    static std::vector<span> sx;
    static std::vector<int32_t> nx;
    sx.resize(n); nx.resize(n);
    for (int32_t i = 0; i < n; ++i) {
        sx[i] = span_of(fx1 + i, stepx, sw);
        nx[i] = std::min((int32_t)((fx1 + i + .5) * stepx), sw - 1);
    }
    const int32_t c0 = sx[0].a, cn = sx[n - 1].b - c0 + 1; // the source columns in view
    auto rows = [&](int32_t y1, int32_t y2) {
    std::vector<float> acc((size_t)cn * 4);
    int32_t pa = -1, pb = -1; float pwa = -1, pwb = -1;    // the rows acc holds
    for (int32_t vy = y1; vy <= y2; ++vy) {
        const uint32_t *u = under.data() + (size_t)vy * W + vx1;
        for (int32_t k = 0; k < SC; ++k) {
            const int32_t fy = (vy - dy) * SC + k;
            uint32_t *out = fine.data() + ((size_t)vy * SC + k) * fw + (size_t)vx1 * SC;
            if (!aa || (stepx == 1 && stepy == 1)) { // one canvas px each
                const uint32_t *row = src + (size_t)(stepy == 1 ? std::min(fy, sh - 1) : std::min((int32_t)((fy + .5) * stepy), sh - 1)) * sw;
                const int32_t *ix = nx.data();
                for (int32_t i = 0, v = 0; i < n; ++v) for (int32_t m = 0; m < SC; ++m, ++i) out[i] = over1(u[v], row[ix[i]]);
                continue;
            }
            const span y = span_of(fy, stepy, sh);
            if (y.a != pa || y.b != pb || y.wa != pwa || y.wb != pwb) {
                pa = y.a; pb = y.b; pwa = y.wa; pwb = y.wb;
                std::fill(acc.begin(), acc.end(), 0.f);
                float tot = 0;
                for (int32_t r = y.a; r <= y.b; ++r) tot += r == y.a ? y.wa : r == y.b ? y.wb : 1.f;
                for (int32_t r = y.a; r <= y.b; ++r) {
                    const float w = (r == y.a ? y.wa : r == y.b ? y.wb : 1.f) / tot;
                    if (w <= 0) continue;
                    const uint32_t *row = src + (size_t)r * sw + c0;
                    float *o = acc.data();
                    for (int32_t x = 0; x < cn; ++x) {
                        const uint32_t c = row[x];
                        const float a = (float)(int32_t)(c >> 24), f = a * w * (1.f / 255.f);
                        o[4 * x] += (float)(int32_t)((c >> 16) & 255) * f;
                        o[4 * x + 1] += (float)(int32_t)((c >> 8) & 255) * f;
                        o[4 * x + 2] += (float)(int32_t)(c & 255) * f;
                        o[4 * x + 3] += a * w;
                    }
                }
            } else if (k > 0) { // the same rows as the line above, over the same things
                std::memcpy(out, out - fw, (size_t)n * 4);
                continue;
            }
            for (int32_t i = 0, v = 0; i < n; ++v) for (int32_t m = 0; m < SC; ++m, ++i) {
                const span &s = sx[i];
                const float *p = acc.data() + (size_t)(s.a - c0) * 4;
                float r, g, b, a;
                if (s.a == s.b) { r = p[0]; g = p[1]; b = p[2]; a = p[3]; }
                else {
                    float t = s.wa;
                    r = p[0] * s.wa; g = p[1] * s.wa; b = p[2] * s.wa; a = p[3] * s.wa;
                    for (int32_t x = s.a + 1; x < s.b; ++x) { p += 4; r += p[0]; g += p[1]; b += p[2]; a += p[3]; t += 1; }
                    p += 4; r += p[0] * s.wb; g += p[1] * s.wb; b += p[2] * s.wb; a += p[3] * s.wb; t += s.wb;
                    t = 1.f / t; r *= t; g *= t; b *= t; a *= t;
                }
                out[i] = over(u[v], r, g, b, a);
            }
        }
    }
    };
    // a big view in up to 4 parts at once (a 4K window: 31 ms -> 9)
    const int32_t vh = vy2 - vy1 + 1;
    int32_t parts = (int64_t)n * vh * SC < 400000 ? 1 : std::min(4, (int32_t)std::thread::hardware_concurrency());
    parts = std::max(1, std::min(parts, vh));
    std::vector<std::thread> th;
    for (int32_t i = 1; i < parts; ++i) {
        const int32_t a = vy1 + vh * i / parts, b = vy1 + vh * (i + 1) / parts - 1;
        try { th.emplace_back(rows, a, b); } catch (...) { rows(a, b); }
    }
    rows(vy1, vy1 + vh / parts - 1);
    for (auto &t : th) t.join();
}

extern "C" void gj_sharp_end(intptr_t canvas, int32_t w, int32_t h) {
    using namespace shz;
    if (!canvas || w != W || h != H || bx2 < bx1) return;
    std::memcpy(low.data(), (const void *)canvas, (size_t)w * h * 4);
    valid = true;
}

// Viewport rect (x1, y1)-(x2, y2) was just enlarged from canvas onto dst (dw px wide): the fine px
// over it where the canvas still shows the plain picture and the panels' image gui is clear.
extern "C" void gj_sharp_put(intptr_t canvas, intptr_t gui, intptr_t dst, int32_t w, int32_t h, int32_t dw, int32_t sc,
                        int32_t x1, int32_t y1, int32_t x2, int32_t y2) {
    using namespace shz;
    if (!valid || !canvas || !dst || w != W || h != H || sc != SC || dw != w * sc) return;
    x1 = std::max(x1, bx1); y1 = std::max(y1, by1); x2 = std::min(x2, bx2); y2 = std::min(y2, by2);
    for (int32_t y = y1; y <= y2; ++y) {
        const uint32_t *c = (const uint32_t *)canvas + (size_t)y * w, *l = low.data() + (size_t)y * w;
        const uint32_t *g = gui ? (const uint32_t *)gui + (size_t)y * w : nullptr;
        for (int32_t x = x1; x <= x2;) {
            if (c[x] != l[x] || (g && g[x] >> 24)) { ++x; continue; }
            const int32_t a = x;
            while (x <= x2 && c[x] == l[x] && !(g && g[x] >> 24)) ++x;
            for (int32_t k = 0; k < sc; ++k) {
                const size_t o = ((size_t)y * sc + k) * dw + (size_t)a * sc;
                std::memcpy((uint32_t *)dst + o, fine.data() + o, (size_t)(x - a) * sc * 4);
            }
        }
    }
}

#pragma GCC pop_options
#endif
