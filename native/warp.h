// The Warp tool's pixels (TOOLS/WARP): a picture kept as it was and, for every pixel, where in it
// the pixel comes from. A dab of the brush (push, twirl, pinch, bloat, restore) bends that map, so
// a long stroke samples the picture once and nothing gets softer on the way. The mesh fills the map
// from a grid of points (Catmull-Rom through them). No QB64 in it: DEV/vector/unit.cpp runs it.
#ifndef DRAW_WARP_H
#define DRAW_WARP_H
#include <stdint.h>
#include <math.h>
#include <string.h>
#include <algorithm>
#include <vector>

#pragma GCC push_options
#pragma GCC optimize("O2")

namespace warp {
struct P { double x, y; };
struct State {
    int w = 0, h = 0;
    std::vector<uint32_t> src;
    std::vector<uint8_t> mask;            // what may move (empty = all)
    std::vector<float> bx, by;            // pixel + this = where it comes from
    int nx = 0, ny = 0; double rx = 0, ry = 0, rw = 0, rh = 0; std::vector<P> pt;
    int x0 = 0, y0 = 0, x1 = -1, y1 = -1, was = -1; // what wp_draw still has to draw; hard the last time
    P at = {0, 0};
};
inline State &st() { static State s; return s; }
inline double fall(double d, double r) { double t = d / r; if (t >= 1) return 0; t = 1 - t * t; return t * t; }
inline int cl(int v, int n) { return v < 0 ? 0 : v >= n ? n - 1 : v; }
inline double cover(const State &g, int x, int y) { return g.mask.empty() ? 1 : g.mask[(size_t)y * g.w + x] / 255.; }
// The picture at (x, y), pixel middles on whole numbers. hard: the nearest pixel, its colour as it is.
inline uint32_t sample(const State &g, double x, double y, bool hard) {
    double ix = floor(x + .5), iy = floor(y + .5);
    if (hard || (fabs(x - ix) < .002 && fabs(y - iy) < .002)) return g.src[(size_t)cl((int)iy, g.h) * g.w + cl((int)ix, g.w)];
    int x0 = (int)floor(x), y0 = (int)floor(y); double u = x - x0, v = y - y0, s[4] = {0, 0, 0, 0};
    for (int k = 0; k < 4; k++) {
        uint32_t c = g.src[(size_t)cl(y0 + (k >> 1), g.h) * g.w + cl(x0 + (k & 1), g.w)];
        double f = ((k & 1) ? u : 1 - u) * ((k >> 1) ? v : 1 - v) * (c >> 24);
        s[3] += f; for (int j = 0; j < 3; j++) s[j] += f * ((c >> (8 * j)) & 255);
    }
    uint32_t a = (uint32_t)(s[3] + .5), o = a << 24;
    if (!a) return 0;
    for (int j = 0; j < 3; j++) o |= (uint32_t)std::min(255., s[j] / s[3] + .5) << (8 * j);
    return o;
}
inline uint32_t over(uint32_t d, uint32_t s, double k) {
    double sa = (s >> 24) / 255. * k, da = (d >> 24) / 255., a = sa + da * (1 - sa);
    if (sa <= 0) return d;
    if (sa >= .9999) return s;
    uint32_t o = (uint32_t)(a * 255 + .5) << 24;
    for (int j = 0; j < 24; j += 8) o |= (uint32_t)std::min(255., (((s >> j) & 255) * sa + ((d >> j) & 255) * da * (1 - sa)) / a + .5) << j;
    return o;
}
// Where a dab takes a place: kind 0 push by (vx, vy), 1 twirl by the angle s, 2 pinch, 3 bloat by s.
// back: the other way round (where the pixel at the place comes from).
inline P moved(int kind, P p, P c, P v, double r, double s, double k, bool back) {
    double dx = p.x - c.x, dy = p.y - c.y, f = fall(sqrt(dx * dx + dy * dy), r) * k;
    if (f <= 0) return p;
    if (back) f = -f;
    if (kind == 0) return {p.x + v.x * f * s, p.y + v.y * f * s};
    if (kind == 1) { double a = s * f, co = cos(a), si = sin(a); return {c.x + dx * co - dy * si, c.y + dx * si + dy * co}; }
    double q = 1 + (kind == 2 ? -s : s) * f; return {c.x + dx * q, c.y + dy * q};
}
inline double cr(double a, double b, double c, double d, double t) { return b + .5 * t * (c - a + t * (2 * a - 5 * b + 4 * c - d + t * (3 * (b - c) + d - a))); }
inline P node(const State &g, int i, int j) { // past the edge: as far again
    if (i < 0) { P a = node(g, 0, j), b = node(g, 1, j); return {2 * a.x - b.x, 2 * a.y - b.y}; }
    if (i > g.nx) { P a = node(g, g.nx, j), b = node(g, g.nx - 1, j); return {2 * a.x - b.x, 2 * a.y - b.y}; }
    if (j < 0) { P a = node(g, i, 0), b = node(g, i, 1); return {2 * a.x - b.x, 2 * a.y - b.y}; }
    if (j > g.ny) { P a = node(g, i, g.ny), b = node(g, i, g.ny - 1); return {2 * a.x - b.x, 2 * a.y - b.y}; }
    return g.pt[(size_t)j * (g.nx + 1) + i];
}
inline P surf(const State &g, double u, double v) { // u, v in cells
    int i = std::max(0, std::min(g.nx - 1, (int)floor(u))), j = std::max(0, std::min(g.ny - 1, (int)floor(v))); double s = u - i, t = v - j; P q[4];
    for (int k = 0; k < 4; k++) { P a = node(g, i - 1, j - 1 + k), b = node(g, i, j - 1 + k), c = node(g, i + 1, j - 1 + k), d = node(g, i + 2, j - 1 + k); q[k] = {cr(a.x, b.x, c.x, d.x, s), cr(a.y, b.y, c.y, d.y, s)}; }
    return {cr(q[0].x, q[1].x, q[2].x, q[3].x, t), cr(q[0].y, q[1].y, q[2].y, q[3].y, t)};
}
// The triangle a b c (picture places) filled with where its corners come from.
inline void tri(std::vector<float> &mx, std::vector<float> &my, int w, int h, const P *p, const P *s) {
    double d = (p[1].x - p[0].x) * (p[2].y - p[0].y) - (p[2].x - p[0].x) * (p[1].y - p[0].y);
    if (fabs(d) < 1e-12) return;
    double lx = std::min(p[0].x, std::min(p[1].x, p[2].x)), hx = std::max(p[0].x, std::max(p[1].x, p[2].x)), ly = std::min(p[0].y, std::min(p[1].y, p[2].y)), hy = std::max(p[0].y, std::max(p[1].y, p[2].y));
    if (hx < 0 || hy < 0 || lx > w || ly > h) return;
    int x0 = std::max(0, (int)floor(lx - .5)), x1 = std::min(w - 1, (int)ceil(hx)), y0 = std::max(0, (int)floor(ly - .5)), y1 = std::min(h - 1, (int)ceil(hy));
    for (int y = y0; y <= y1; y++) for (int x = x0; x <= x1; x++) {
        double qx = x + .5 - p[0].x, qy = y + .5 - p[0].y, u = (qx * (p[2].y - p[0].y) - (p[2].x - p[0].x) * qy) / d, v = ((p[1].x - p[0].x) * qy - qx * (p[1].y - p[0].y)) / d;
        if (u < -1e-9 || v < -1e-9 || u + v > 1 + 1e-9) continue;
        mx[(size_t)y * w + x] = (float)(s[0].x + u * (s[1].x - s[0].x) + v * (s[2].x - s[0].x)); my[(size_t)y * w + x] = (float)(s[0].y + u * (s[1].y - s[0].y) + v * (s[2].y - s[0].y));
    }
}
}

// The w x h picture to bend (32 bit); src 0: none, only places are moved.
inline void wp_open(uintptr_t src, int32_t w, int32_t h) {
    warp::State &g = warp::st(); g.w = std::max(0, w); g.h = std::max(0, h); size_t n = (size_t)g.w * g.h;
    g.mask.clear(); g.pt.clear(); g.nx = g.ny = 0; g.was = -1;
    if (src && n) { g.src.assign((const uint32_t *)src, (const uint32_t *)src + n); g.bx.assign(n, 0); g.by.assign(n, 0); } else { g.src.clear(); g.bx.clear(); g.by.clear(); }
}
inline void wp_close() { warp::st() = warp::State(); }
// Only what is in the box moves ...
inline void wp_box(int32_t x, int32_t y, int32_t w, int32_t h) {
    warp::State &g = warp::st(); if (g.src.empty()) return;
    g.mask.assign(g.src.size(), 0);
    for (int j = std::max(0, y); j < std::min(g.h, y + h); j++) for (int i = std::max(0, x); i < std::min(g.w, x + w); i++) g.mask[(size_t)j * g.w + i] = 255;
}
// ... and in the mask (its alpha; mw x mh, its corner at x, y).
inline void wp_mask(uintptr_t m, int32_t mw, int32_t mh, int32_t x, int32_t y) {
    warp::State &g = warp::st(); if (g.src.empty() || !m) return;
    if (g.mask.empty()) g.mask.assign(g.src.size(), 255);
    for (int j = 0; j < g.h; j++) for (int i = 0; i < g.w; i++) {
        int a = i - x, b = j - y; uint32_t c = a >= 0 && b >= 0 && a < mw && b < mh ? ((const uint32_t *)m)[(size_t)b * mw + a] : 0;
        if ((c & 0xFFFFFF) != 0xFFFFFF) c = 0;
        g.mask[(size_t)j * g.w + i] = (uint8_t)(g.mask[(size_t)j * g.w + i] * (c >> 24) / 255);
    }
}
// A dab with its middle at (x, y), radius r. kind 4: back to how it was, by s.
inline void wp_dab(int32_t kind, double x, double y, double vx, double vy, double r, double s) {
    using namespace warp; State &g = st(); if (g.src.empty() || r < .5) return;
    if (kind == 0) { // (a long push in short ones, or it tears)
        int n = (int)(sqrt(vx * vx + vy * vy) / (r * .2)) + 1; if (n > 400) n = 400;
        if (n > 1) { for (int k = 1; k <= n; k++) wp_dab(0, x - vx * (1 - (double)k / n), y - vy * (1 - (double)k / n), vx / n, vy / n, r, s); return; }
    }
    int x0 = std::max(0, (int)(x - r) - 1), x1 = std::min(g.w - 1, (int)(x + r) + 1), y0 = std::max(0, (int)(y - r) - 1), y1 = std::min(g.h - 1, (int)(y + r) + 1);
    if (x1 < x0 || y1 < y0) return;
    if (g.x1 < g.x0) { g.x0 = x0; g.y0 = y0; g.x1 = x1; g.y1 = y1; } else { g.x0 = std::min(g.x0, x0); g.y0 = std::min(g.y0, y0); g.x1 = std::max(g.x1, x1); g.y1 = std::max(g.y1, y1); }
    std::vector<float> nx, ny; size_t bw = (size_t)(x1 - x0 + 1); nx.resize(bw * (y1 - y0 + 1)); ny = nx;
    for (int j = y0; j <= y1; j++) for (int i = x0; i <= x1; i++) {
        size_t o = (size_t)(j - y0) * bw + (i - x0), a = (size_t)j * g.w + i; double k = cover(g, i, j); P p = {i + .5, j + .5};
        if (kind == 4) { double f = 1 - std::min(1., fall(sqrt((p.x - x) * (p.x - x) + (p.y - y) * (p.y - y)), r) * k * s); nx[o] = (float)(g.bx[a] * f); ny[o] = (float)(g.by[a] * f); continue; }
        P q = moved(kind, p, {x, y}, {vx, vy}, r, s, k, true);
        if (q.x == p.x && q.y == p.y) { nx[o] = g.bx[a]; ny[o] = g.by[a]; continue; }
        double fx = std::max(0., std::min(g.w - 1., q.x - .5)), fy = std::max(0., std::min(g.h - 1., q.y - .5)); int u = (int)fx, v = (int)fy; double s1 = fx - u, t1 = fy - v, sx = 0, sy = 0;
        for (int c = 0; c < 4; c++) { size_t b = (size_t)cl(v + (c >> 1), g.h) * g.w + cl(u + (c & 1), g.w); double f = ((c & 1) ? s1 : 1 - s1) * ((c >> 1) ? t1 : 1 - t1); sx += f * g.bx[b]; sy += f * g.by[b]; }
        nx[o] = (float)(q.x - p.x + sx); ny[o] = (float)(q.y - p.y + sy);
    }
    for (int j = y0; j <= y1; j++) for (int i = x0; i <= x1; i++) { size_t o = (size_t)(j - y0) * bw + (i - x0), a = (size_t)j * g.w + i; g.bx[a] = nx[o]; g.by[a] = ny[o]; }
}
// The bent picture into dst: what changed since the last time (all of it at first).
inline void wp_draw(uintptr_t dst, int32_t hard) {
    using namespace warp; State &g = st(); uint32_t *d = (uint32_t *)dst; if (g.src.empty() || !d) return;
    if (g.was != (hard != 0)) { g.x0 = g.y0 = 0; g.x1 = g.w - 1; g.y1 = g.h - 1; g.was = hard != 0; }
    for (int j = g.y0; j <= g.y1; j++) for (int i = g.x0; i <= g.x1; i++) {
        size_t a = (size_t)j * g.w + i; d[a] = g.bx[a] == 0 && g.by[a] == 0 ? g.src[a] : sample(g, i + (double)g.bx[a], j + (double)g.by[a], hard != 0);
    }
    g.x1 = -1; g.x0 = 0;
}
// A number for a picture (the mesh is found again by it after an undo).
inline int32_t wp_hash(uintptr_t img, int32_t w, int32_t h) {
    const uint32_t *p = (const uint32_t *)img; uint32_t v = 2166136261u; if (p) for (size_t k = 0, n = (size_t)std::max(0, w) * std::max(0, h); k < n; k++) v = (v ^ (p[k] >> 24 ? p[k] : 0)) * 16777619u;
    return (int32_t)(v ? v : 1);
}
// A mesh of nx x ny cells over a box, flat.
inline void wp_mesh(int32_t nx, int32_t ny, double x, double y, double w, double h) {
    warp::State &g = warp::st(); g.nx = std::max(1, std::min(32, nx)); g.ny = std::max(1, std::min(32, ny)); g.rx = x; g.ry = y; g.rw = std::max(1e-6, w); g.rh = std::max(1e-6, h); g.pt.clear();
    for (int j = 0; j <= g.ny; j++) for (int i = 0; i <= g.nx; i++) g.pt.push_back({x + w * i / g.nx, y + h * j / g.ny});
}
inline void wp_mesh_pt(int32_t k, double x, double y) { warp::State &g = warp::st(); if (k >= 0 && (size_t)k < g.pt.size()) g.pt[k] = {x, y}; }
// The picture with what is in the mesh's box bent by it, into dst.
inline void wp_mesh_draw(uintptr_t dst, int32_t hard) {
    using namespace warp; State &g = st(); uint32_t *d = (uint32_t *)dst; if (g.src.empty() || !d || g.pt.empty()) return;
    size_t n = g.src.size(); std::vector<float> mx(n, -1e9f), my(n, 0);
    double big = std::max(g.rw / g.nx, g.rh / g.ny); // (a patch in pieces of about 4 pixels)
    for (size_t k = 0; k < g.pt.size(); k++) { if (k % (g.nx + 1)) big = std::max(big, hypot(g.pt[k].x - g.pt[k - 1].x, g.pt[k].y - g.pt[k - 1].y)); if (k > (size_t)g.nx) big = std::max(big, hypot(g.pt[k].x - g.pt[k - g.nx - 1].x, g.pt[k].y - g.pt[k - g.nx - 1].y)); }
    int m = std::max(2, std::min(64, (int)(big / 4))), cw = g.nx * m, ch = g.ny * m; std::vector<P> grid((size_t)(cw + 1) * (ch + 1));
    for (int j = 0; j <= ch; j++) for (int i = 0; i <= cw; i++) grid[(size_t)j * (cw + 1) + i] = surf(g, (double)i / m, (double)j / m);
    auto from = [&](int i, int j) { return P{g.rx + g.rw * i / cw, g.ry + g.rh * j / ch}; };
    for (int j = 0; j < ch; j++) for (int i = 0; i < cw; i++) {
        P a = grid[(size_t)j * (cw + 1) + i], b = grid[(size_t)j * (cw + 1) + i + 1], c = grid[(size_t)(j + 1) * (cw + 1) + i], e = grid[(size_t)(j + 1) * (cw + 1) + i + 1];
        P p1[3] = {a, b, c}, s1[3] = {from(i, j), from(i + 1, j), from(i, j + 1)}, p2[3] = {b, e, c}, s2[3] = {from(i + 1, j), from(i + 1, j + 1), from(i, j + 1)};
        tri(mx, my, g.w, g.h, p1, s1); tri(mx, my, g.w, g.h, p2, s2);
    }
    for (int j = 0; j < g.h; j++) for (int i = 0; i < g.w; i++) { // what stays
        size_t a = (size_t)j * g.w + i; uint32_t c = g.src[a];
        if (i + .5 >= g.rx && i + .5 < g.rx + g.rw && j + .5 >= g.ry && j + .5 < g.ry + g.rh) { uint32_t k = (uint32_t)((c >> 24) * (1 - cover(g, i, j)) + .5); c = k ? (c & 0xFFFFFF) | k << 24 : 0; }
        d[a] = c;
    }
    for (size_t a = 0; a < n; a++) if (mx[a] > -1e8f) {
        double x = mx[a] - .5, y = my[a] - .5; int u = cl((int)floor(x + .5), g.w), v = cl((int)floor(y + .5), g.h);
        double k = cover(g, u, v); if (k > 0) { uint32_t s = sample(g, x, y, hard != 0); if (s >> 24) d[a] = over(d[a], s, k); }
    }
}
// Where the mesh / a dab takes the place (x, y): wp_x, wp_y.
inline void wp_mesh_at(double x, double y) {
    warp::State &g = warp::st(); g.at = {x, y}; if (g.pt.empty()) return;
    g.at = warp::surf(g, (x - g.rx) / g.rw * g.nx, (y - g.ry) / g.rh * g.ny);
}
inline void wp_dab_at(int32_t kind, double px, double py, double x, double y, double vx, double vy, double r, double s) {
    using namespace warp; P p = {px, py};
    if (r > 0 && kind >= 0 && kind <= 3) {
        int n = kind == 0 ? std::min(400, (int)(sqrt(vx * vx + vy * vy) / (r * .2)) + 1) : 1;
        for (int k = 1; k <= n; k++) p = moved(kind, p, {x - vx * (1 - (double)k / n), y - vy * (1 - (double)k / n)}, {vx / n, vy / n}, r, s, 1, false);
    }
    st().at = p;
}
inline double wp_x() { return warp::st().at.x; }
inline double wp_y() { return warp::st().at.y; }

#pragma GCC pop_options
#endif
