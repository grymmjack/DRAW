#ifndef GJ_FX_SOFT_H
#define GJ_FX_SOFT_H
// -----------------------------------------------------------------------------
// The smooth way of the effects that bend or cut (GUI/IMAGE-ADJ; PLANS/AA-EVERYWHERE.md): the
// effect's own rule asked at several places in a pixel, or how much of it a round edge covers.
// Where every answer is the same the pixel is exactly what the plain way gives.
//   fxs_bend    WAVE (0: amplitude, wavelength), TWIRL (1: degrees), PINCH (2: amount, middle),
//               KALEIDOSCOPE (3: segments, degrees, middle); a middle below 0 = the picture's
//   fxs_edge    OUTLINE (0 outside, 1 inside), GROW (2), SHRINK (3) by t px; col = the outline's
//   fxs_cells   CRYSTALLIZE (lead 0), STAINED GLASS (lead > 0 = the width between panes; < 0: no
//               line, the pane's own see-through)
//   fxs_mosaic  MOSAIC, from the plain way's cells: shape, seeds, the cells' colors
//   fxs_dots    POINTILLIZE
//   fxs_cast    LONG SHADOW: how much of each empty pixel the shadow covers (bytes) + where from
//   fxs_ex_*    EXTRUDE: the blocks drawn n times as big, brought down
// pal: PALETTE ONLY (native/aa_palette.h). DEV/fx/unit.cpp checks it.
// -----------------------------------------------------------------------------
#include <algorithm>
#include <cmath>
#include <cstdint>
#include <vector>
#include "aa_palette.h"
#include "noise_hash.h"

namespace fxs {
struct mean { // of straight-alpha pixels
    double A = 0, R = 0, G = 0, B = 0, n = 0; uint32_t one = 0; bool mixed = false;
    void add(uint32_t p, double k = 1) {
        if (!(p >> 24)) p = 0;
        if (n == 0) one = p; else if (p != one) mixed = true;
        double a = (p >> 24) * k; A += a; R += a * ((p >> 16) & 255); G += a * ((p >> 8) & 255); B += a * (p & 255); n += k;
    }
    uint32_t get() const {
        if (!mixed) return one;
        if (A <= 0) return 0;
        return (uint32_t)(A / n + 0.5) << 24 | (uint32_t)(R / A + 0.5) << 16 | (uint32_t)(G / A + 0.5) << 8 | (uint32_t)(B / A + 0.5);
    }
};
static inline double cl(double v) { return v < 0 ? 0 : v > 1 ? 1 : v; }
static inline int32_t lim(int32_t v, int32_t n) { return v < 0 ? 0 : v >= n ? n - 1 : v; }
static inline uint32_t mixed(uint32_t p, uint32_t was, int32_t pal) { return pal ? aap_fit(p, was) : p; }
// each pixel's share of the shape: its alpha against the most see-through-less one beside it (a
// see-through shape is all shape; a soft edge is as much as it covers)
static void shares(const uint32_t *s, int32_t w, int32_t h, std::vector<float> &a, std::vector<uint8_t> &top) {
    a.assign((size_t)w * h, 0.f); top.assign((size_t)w * h, 0);
    for (int32_t y = 0; y < h; y++) for (int32_t x = 0; x < w; x++) {
        size_t k = (size_t)y * w + x; uint32_t v = s[k] >> 24;
        if (!v) continue;
        uint32_t m = v;
        if (v < 255) for (int32_t j = std::max(0, y - 1); j <= std::min(h - 1, y + 1); j++) for (int32_t i = std::max(0, x - 1); i <= std::min(w - 1, x + 1); i++) m = std::max(m, s[(size_t)j * w + i] >> 24);
        a[k] = v / (float)m; top[k] = (uint8_t)m;
    }
}
static int32_t ex_w, ex_h, ex_n; static std::vector<uint32_t> ex;
}

extern "C" void fxs_bend(intptr_t src_, intptr_t dst_, int32_t w, int32_t h, int32_t kind, int32_t p1, int32_t p2, int32_t mx, int32_t my, int32_t pal) {
    const uint32_t *s = (const uint32_t *)src_; uint32_t *d = (uint32_t *)dst_;
    if (!s || !d || w < 1 || h < 1) return;
    const double cx = mx < 0 ? w / 2.0 : mx, cy = my < 0 ? h / 2.0 : my;
    double R = std::min(cx, cy); if (kind == 2) R = std::max(1.0, std::min(R, std::min(w - cx, h - cy)));
    const double ang = p1 * M_PI / 180, wl = 2 * M_PI / std::max(1, p2), pw = 1 - p1 / 200.0, wedge = 2 * M_PI / std::max(1, p1), rot = p2 * M_PI / 180;
    // (x, y): a place, a pixel's middle is a whole number
    auto look = [&](double x, double y, double &u, double &v) {
        double dx = x - cx, dy = y - cy;
        switch (kind) {
            case 0: u = x + p1 * sin(y * wl); v = y + p1 * sin(x * wl); return;
            case 1: { double r = hypot(dx, dy); if (r >= R) { u = x; v = y; return; } double t = ang * (1 - r / R), c = cos(t), n = sin(t); u = cx + dx * c - dy * n; v = cy + dx * n + dy * c; return; }
            case 2: { double r = hypot(dx, dy); if (r <= 0.5 || r >= R) { u = x; v = y; return; } double k = pow(r / R, pw - 1); u = cx + dx * k; v = cy + dy * k; return; }
            default: { double r = hypot(dx, dy), t = atan2(dy, dx), g = floor(t / wedge), f = t - wedge * g; if ((int64_t)g & 1) f = wedge - f; f += rot; u = cx + cos(f) * r; v = cy + sin(f) * r; return; }
        }
    };
    auto px = [&](double x, double y) { double u, v; look(x, y, u, v); return s[(size_t)fxs::lim((int32_t)floor(v + 0.5), h) * w + fxs::lim((int32_t)floor(u + 0.5), w)]; };
    for (int32_t y = 0; y < h; y++) for (int32_t x = 0; x < w; x++) {
        double u0, v0, u1, v1, u2, v2; look(x - .4, y - .4, u0, v0); look(x + .4, y - .4, u1, v1); look(x - .4, y + .4, u2, v2);
        const double reach = std::max(std::max(fabs(u1 - u0), fabs(v1 - v0)), std::max(fabs(u2 - u0), fabs(v2 - v0)));
        const int n = reach > 3 && reach < 40 ? 8 : 4; fxs::mean m;
        for (int j = 0; j < n; j++) for (int i = 0; i < n; i++) m.add(px(x + (i + .5) / n - .5, y + (j + .5) / n - .5));
        d[(size_t)y * w + x] = m.mixed ? fxs::mixed(m.get(), px(x, y), pal) : m.one;
    }
}

extern "C" void fxs_edge(intptr_t src_, intptr_t dst_, int32_t w, int32_t h, int32_t mode, int32_t t, uint32_t col, int32_t pal) {
    const uint32_t *s = (const uint32_t *)src_; uint32_t *d = (uint32_t *)dst_;
    if (!s || !d || w < 1 || h < 1 || t < 1) return;
    std::vector<float> a; std::vector<uint8_t> top; fxs::shares(s, w, h, a, top);
    const bool in = mode == 1 || mode == 3; // (measured from the nothing round the shape)
    // how many pixels that matter lie above and left of each: a window without one is left alone
    std::vector<int32_t> sum((size_t)(w + 1) * (h + 1), 0);
    for (int32_t y = 0; y < h; y++) { int32_t row = 0; for (int32_t x = 0; x < w; x++) { row += in ? a[(size_t)y * w + x] < 1 : a[(size_t)y * w + x] > 0; sum[(size_t)(y + 1) * (w + 1) + x + 1] = sum[(size_t)y * (w + 1) + x + 1] + row; } }
    const int32_t r = t + 1; struct near_ { float d; int32_t x, y; }; std::vector<near_> ring;
    for (int32_t j = -r; j <= r; j++) for (int32_t i = -r; i <= r; i++) { float q = sqrtf((float)(i * i + j * j)); if (q < t + 1) ring.push_back({q, i, j}); }
    std::sort(ring.begin(), ring.end(), [](const near_ &p, const near_ &q) { return p.d < q.d; });
    for (int32_t y = 0; y < h; y++) for (int32_t x = 0; x < w; x++) {
        const size_t k = (size_t)y * w + x; const float me = a[k]; d[k] = s[k];
        if (in ? me <= 0 : me >= 1) continue;
        const int32_t x1 = std::max(0, x - r), y1 = std::max(0, y - r), x2 = std::min(w, x + r + 1), y2 = std::min(h, y + r + 1);
        const int32_t n = sum[(size_t)y2 * (w + 1) + x2] - sum[(size_t)y1 * (w + 1) + x2] - sum[(size_t)y2 * (w + 1) + x1] + sum[(size_t)y1 * (w + 1) + x1];
        if (n == 0 && !(in && (x - r < 0 || y - r < 0 || x + r >= w || y + r >= h))) continue;
        float best = 0; size_t bk = k;
        for (const near_ &q : ring) {
            if (t + 1 - q.d <= best) break; // (sorted: no farther one can cover more)
            const int32_t i = x + q.x, j = y + q.y; float v;
            if (i < 0 || j < 0 || i >= w || j >= h) v = in ? 1.f : 0.f; else v = in ? 1 - a[(size_t)j * w + i] : a[(size_t)j * w + i];
            if (v <= 0) continue;
            const float c = (float)fxs::cl(t + v - q.d);
            if (c > best) { best = c; if (i >= 0 && j >= 0 && i < w && j < h) bk = (size_t)j * w + i; if (best >= 1) break; }
        }
        if (best <= 0) continue;
        fxs::mean m; uint32_t p;
        if (mode == 3) { const uint32_t v = (uint32_t)((s[k] >> 24) * (1 - best) + 0.5f); p = v ? (s[k] & 0xFFFFFFu) | v << 24 : 0; if (pal) p = best > 0.5f ? 0 : s[k]; d[k] = p; continue; }
        const uint32_t body = me > 0 ? (s[k] & 0xFFFFFFu) | (uint32_t)top[k] << 24 : 0; // the shape's own color, unmixed
        const uint32_t ink = mode == 2 ? (s[bk] & 0xFFFFFFu) | (uint32_t)top[bk] << 24 : col;
        if (mode == 1) { m.add(body, me * (1 - best)); m.add(ink, me * best); m.add(0, 1 - me); }
        else { m.add(body, me); m.add(ink, (1 - me) * best); m.add(0, (1 - me) * (1 - best)); }
        p = (me == 0 || me == 1) && best >= 1 ? ink : m.get();
        d[k] = pal ? (p == ink ? p : aap_fit(p, me > 0 ? (mode == 1 ? s[k] : body) : best >= 0.5f ? ink : 0)) : p;
    }
}

extern "C" void fxs_cells(intptr_t src_, intptr_t dst_, int32_t w, int32_t h, int32_t cs, int32_t lead, int32_t pal) {
    const uint32_t *s = (const uint32_t *)src_; uint32_t *d = (uint32_t *)dst_;
    if (!s || !d || w < 1 || h < 1 || cs < 2) return;
    for (int32_t y = 0; y < h; y++) for (int32_t x = 0; x < w; x++) {
        const int32_t gx = x / cs, gy = y / cs; double sx[9], sy[9]; const uint32_t own = s[(size_t)y * w + x];
        for (int k = 0; k < 9; k++) { const int32_t i = gx + k % 3 - 1, j = gy + k / 3 - 1, b = gj_noise_bits(i, j, 0); sx[k] = i * cs + (b & 31) * cs / 32; sy[k] = j * cs + ((b / 32) & 31) * cs / 32; }
        double gap = 0;
        auto at = [&](double fx, double fy) -> uint32_t {
            double b1 = 1e30, b2 = 1e30; int b = 0;
            for (int k = 0; k < 9; k++) { const double q = (fx - sx[k]) * (fx - sx[k]) + (fy - sy[k]) * (fy - sy[k]); if (q < b1) { b2 = b1; b1 = q; b = k; } else if (q < b2) b2 = q; }
            gap = sqrt(b2) - sqrt(b1);
            if (lead > 0 && gap < lead) return (own & 0xFF000000u) | 0x0C0C10u;
            const uint32_t p = s[(size_t)fxs::lim((int32_t)sy[b], h) * w + fxs::lim((int32_t)sx[b], w)];
            if (lead) return p;
            return p >> 24 ? (p & 0xFFFFFFu) | (own & 0xFF000000u) : own;
        };
        const uint32_t mid = at(x, y); uint32_t p = mid;
        if ((lead > 0 ? fabs(gap - lead) : gap) < 2) { fxs::mean m; for (int j = 0; j < 4; j++) for (int i = 0; i < 4; i++) m.add(at(x + (i + .5) / 4 - .5, y + (j + .5) / 4 - .5)); if (m.mixed) p = fxs::mixed(m.get(), mid, pal); else p = m.one; }
        d[(size_t)y * w + x] = p;
    }
}

// id: the plain way's cell of each pixel; col: the cells' colors (0 = none); sx, sy: the seeds
// (hex, voronoi, random); shape 2 = triangles; line: px of grout, in lineCol
extern "C" void fxs_mosaic(intptr_t dst_, int32_t w, int32_t h, intptr_t id_, intptr_t col_, intptr_t n_, intptr_t sx_, intptr_t sy_, int32_t shape, int32_t tw, int32_t th, int32_t cols, int32_t rows, int32_t line, uint32_t lineCol, int32_t pal) {
    uint32_t *d = (uint32_t *)dst_; const int32_t *id = (const int32_t *)id_, *cn = (const int32_t *)n_; const uint32_t *col = (const uint32_t *)col_; const float *sx = (const float *)sx_, *sy = (const float *)sy_;
    if (!d || !id || !col || w < 1 || h < 1) return;
    enum { N = 4 }; const int32_t W = w * N, G = line * N;
    std::vector<int32_t> cur(W), prev(W), up(W, 1 << 29); std::vector<fxs::mean> row(w); std::vector<uint32_t> mid(w);
    for (int32_t y = 0; y < h; y++) {
        for (auto &m : row) m = fxs::mean();
        for (int32_t j = 0; j < N; j++) {
            for (int32_t x = 0; x < w; x++) {
                const int32_t me = id[(size_t)y * w + x]; bool flat = true;
                for (int32_t b = std::max(0, y - 1); flat && b <= std::min(h - 1, y + 1); b++) for (int32_t a = std::max(0, x - 1); a <= std::min(w - 1, x + 1); a++) if (id[(size_t)b * w + a] != me) { flat = false; break; }
                for (int32_t i = 0; i < N; i++) {
                    int32_t c = me;
                    if (!flat) {
                        const double fx = x + (i + .5) / N - .5, fy = y + (j + .5) / N - .5;
                        if (shape == 2) { const double lx = fx - x / tw * tw, ly = fy - y / th * th; c = (me & ~1) + (lx * th + ly * tw >= (double)tw * th - .25 ? 1 : 0); }
                        else if (shape > 2) {
                            const int32_t gx = x / tw, gy = y / th; double best = 1e30;
                            for (int32_t b = std::max(0, gy - 1); b <= std::min(rows - 1, gy + 1); b++) for (int32_t a = std::max(0, gx - 1); a <= std::min(cols - 1, gx + 1); a++) { const int32_t k = b * cols + a; const double p = fx - sx[k], q = (fy - sy[k]) * tw / th, e = p * p + q * q; if (e < best) { best = e; c = k; } }
                        }
                    }
                    cur[x * N + i] = c;
                }
            }
            int32_t left = 1 << 29;
            for (int32_t q = 0; q < W; q++) {
                if (q && cur[q] != cur[q - 1]) left = 0; else left++;
                if ((y || j) && cur[q] != prev[q]) up[q] = 0; else up[q]++;
                const int32_t c = cur[q]; uint32_t p = cn[c] ? col[c] : 0;
                if (!cn[c]) continue;
                if (left < G || up[q] < G) p = (lineCol & 0xFFFFFFu) | (p & 0xFF000000u);
                row[q / N].add(p); if (j == N / 2 && q % N == N / 2) mid[q / N] = p;
            }
            cur.swap(prev);
        }
        for (int32_t x = 0; x < w; x++) if (row[x].n) d[(size_t)y * w + x] = row[x].mixed ? fxs::mixed(row[x].get(), mid[x], pal) : row[x].one;
    }
}

extern "C" void fxs_dots(intptr_t src_, intptr_t dst_, int32_t w, int32_t h, int32_t ds, int32_t pal) { // (dst: the ground color)
    const uint32_t *s = (const uint32_t *)src_; uint32_t *d = (uint32_t *)dst_;
    if (!s || !d || w < 1 || h < 1 || ds < 2) return;
    const int32_t r = std::max(1, ds / 2); std::vector<uint32_t> g(d, d + (size_t)w * h); // g: without PALETTE ONLY's rounding
    std::vector<uint32_t> top(g);
    for (int32_t gy = 0; gy < h; gy += ds) for (int32_t gx = 0; gx < w; gx += ds) {
        const int32_t b = gj_noise_bits(gx, gy, 0), jx = std::min(w - 1, gx + (b & 31) * ds / 32), jy = std::min(h - 1, gy + ((b / 32) & 31) * ds / 32);
        const uint32_t c = s[(size_t)jy * w + jx] | 0xFF000000u;
        for (int32_t y = std::max(0, jy - r - 1); y <= std::min(h - 1, jy + r + 1); y++) for (int32_t x = std::max(0, jx - r - 1); x <= std::min(w - 1, jx + r + 1); x++) {
            const double k = fxs::cl(r + 0.75 - hypot(x - jx, y - jy)); if (k <= 0) continue;
            const size_t q = (size_t)y * w + x; if (k >= 0.5) top[q] = c;
            if (k >= 1) { g[q] = c; continue; }
            fxs::mean m; m.add(c, k); m.add(g[q], 1 - k); g[q] = m.get();
        }
    }
    for (size_t q = 0; q < g.size(); q++) d[q] = pal && g[q] != top[q] ? aap_fit(g[q], top[q]) : g[q];
}

// The shadow a shape throws along (-vx, -vy): cov = how much of a pixel (0 - 255), dist = how far
// along (0 - 255 of len) its nearest part comes from. A pixel the shape covers in part has it too.
extern "C" void fxs_cast(intptr_t src_, int32_t w, int32_t h, int32_t len, double vx, double vy, intptr_t cov_, intptr_t dist_) {
    const uint32_t *s = (const uint32_t *)src_; uint8_t *cov = (uint8_t *)cov_, *dist = (uint8_t *)dist_;
    if (!s || !cov || !dist || w < 1 || h < 1) return;
    std::vector<float> a; std::vector<uint8_t> top; fxs::shares(s, w, h, a, top);
    const double den = std::max(1, len - 1);
    for (int32_t y = 0; y < h; y++) for (int32_t x = 0; x < w; x++) {
        const size_t k = (size_t)y * w + x; cov[k] = 0; dist[k] = 0;
        if (a[k] >= 1) continue;
        double best = 0; int32_t from = 0;
        for (int32_t q = 1; q <= len; q++) {
            const double u = x - q * vx, v = y - q * vy; const int32_t i = (int32_t)floor(u), j = (int32_t)floor(v);
            if (i < -1 || j < -1 || i >= w || j >= h) break;
            const double fu = u - i, fv = v - j; double c = 0;
            for (int b = 0; b < 4; b++) { const int32_t p = i + (b & 1), r = j + (b >> 1); if (p >= 0 && r >= 0 && p < w && r < h) c += a[(size_t)r * w + p] * ((b & 1) ? fu : 1 - fu) * ((b >> 1) ? fv : 1 - fv); }
            if (c > 0 && !from) from = q;
            if (c > best) best = c;
            if (best > 0.999) break;
        }
        cov[k] = (uint8_t)(best * 255 + 0.5); if (from) dist[k] = (uint8_t)std::min(255.0, (from - 1) / den * 255);
    }
}

extern "C" void fxs_ex_begin(intptr_t base_, int32_t w, int32_t h) { // base: the ground between the blocks
    const uint32_t *b = (const uint32_t *)base_; if (!b || w < 1 || h < 1) { fxs::ex_n = 0; return; }
    fxs::ex_w = w; fxs::ex_h = h; fxs::ex_n = (int64_t)w * h <= 4000000 ? 4 : 2; const int32_t n = fxs::ex_n;
    fxs::ex.resize((size_t)w * n * h * n);
    for (int32_t y = 0; y < h * n; y++) for (int32_t x = 0; x < w * n; x++) fxs::ex[(size_t)y * w * n + x] = b[(size_t)(y / n) * w + x / n];
}
extern "C" void fxs_ex_block(int32_t x1, int32_t y1, int32_t x2, int32_t y2, int32_t hgt, int32_t ox, int32_t oy, uint32_t c) { // from (x1, y1)-(x2, y2) up to it moved by (ox, oy)
    const int32_t n = fxs::ex_n, W = fxs::ex_w * n, H = fxs::ex_h * n; if (!n) return;
    auto box = [&](int32_t a, int32_t b, int32_t e, int32_t f, uint32_t v) { for (int32_t y = std::max(0, b); y < std::min(H, f); y++) for (int32_t x = std::max(0, a); x < std::min(W, e); x++) fxs::ex[(size_t)y * W + x] = v; };
    const int32_t a = x1 * n, b = y1 * n, e = (x2 + 1) * n, f = (y2 + 1) * n, k = std::max(std::max(abs(ox), abs(oy)) * n, 1);
    int32_t px = 0, py = 0;
    if (hgt > 0) for (int32_t i = 0; i < k; i++) { // each step: only what the next one leaves
        const double sh = 0.45 + 0.55 * i / k; const uint32_t v = (c & 0xFF000000u) | (uint32_t)(((c >> 16) & 255) * sh) << 16 | (uint32_t)(((c >> 8) & 255) * sh) << 8 | (uint32_t)((c & 255) * sh);
        const int32_t qx = (int32_t)lround((double)ox * n * (i + 1) / k), qy = (int32_t)lround((double)oy * n * (i + 1) / k);
        if (qx > px) box(a + px, b + py, a + qx, f + py, v); else if (qx < px) box(e + qx, b + py, e + px, f + py, v);
        if (qy > py) box(a + px, b + py, e + px, b + qy, v); else if (qy < py) box(a + px, f + qy, e + px, f + py, v);
        px = qx; py = qy;
    }
    box(a + ox * n, b + oy * n, e + ox * n, f + oy * n, c);
}
extern "C" void fxs_ex_end(intptr_t dst_, int32_t pal) {
    uint32_t *d = (uint32_t *)dst_; const int32_t n = fxs::ex_n, W = fxs::ex_w * n; if (!n) return;
    for (int32_t y = 0; y < fxs::ex_h; y++) for (int32_t x = 0; x < fxs::ex_w; x++) {
        fxs::mean m; for (int32_t j = 0; j < n; j++) for (int32_t i = 0; i < n; i++) m.add(fxs::ex[(size_t)(y * n + j) * W + x * n + i]);
        d[(size_t)y * fxs::ex_w + x] = m.mixed ? fxs::mixed(m.get(), fxs::ex[(size_t)(y * n + n / 2) * W + x * n + n / 2], pal) : m.one;
    }
    fxs::ex.clear(); fxs::ex.shrink_to_fit(); fxs::ex_n = 0;
}
#endif
