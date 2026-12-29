#ifndef GJ_TILE_SOFT_H
#define GJ_TILE_SOFT_H
// -----------------------------------------------------------------------------
// A tiled picture read smoothly (FILL ADJUSTMENT, F8: a pattern or custom brush scaled and
// turned). One canvas pixel is the mean of n x n points looked up in the tile (4 x 4, 8 x 8
// when it gets much smaller), each as much as it covers, so sharp pixels stay sharp inside
// and get smooth edges, also across the seams.
//   tls_set    the tile: w x h pixels in rows of stride, shown bw x bh large, turned by deg,
//              flipped fx / fy; pal: PALETTE ONLY (native/aa_palette.h). The pixels are copied
//   tls_need   0 when a plain lookup is exact: a whole number of times as large, a quarter turn
//   tls_px     the pixel whose top left corner is x, y from the tile's origin
//   tls_cover  how much of it (0 - 1) the tile covered: tls_px's color is that of the covered part
//   tls_ink    every pixel that is there becomes this color
//   tls_poly   a polygon of n 16 bit points (copied); tls_poly_cover: 1 inside it, fading over the
//              pixel outside its line, as the Polygon tool's own soft fill does
// DEV/aa/unit.cpp checks it.
// -----------------------------------------------------------------------------
#include <cmath>
#include <cstdint>
#include <vector>
#include "aa_palette.h"

static struct { std::vector<uint32_t> px; std::vector<double> pts; int w = 0, h = 0, n = 4, pal = 0; double bw = 1, bh = 1, c = 1, s = 0; int fx = 0, fy = 0; float cov = 0; } tls;

extern "C" int32_t tls_need(int32_t w, int32_t h, int32_t bw, int32_t bh, float deg) {
    if (w < 1 || h < 1 || bw < 1 || bh < 1) return 0;
    return bw % w != 0 || bh % h != 0 || std::fabs(std::remainder((double)deg, 90.0)) > 0.001;
}
extern "C" void tls_set(intptr_t px, int32_t w, int32_t h, int32_t stride, int32_t bw, int32_t bh, float deg, int32_t fx, int32_t fy, int32_t pal) {
    const uint32_t *p = (const uint32_t *)px;
    tls.w = tls.h = 0;
    if (!p || w < 1 || h < 1 || bw < 1 || bh < 1) return;
    tls.px.resize((size_t)w * h);
    for (int y = 0; y < h; y++) for (int x = 0; x < w; x++) { uint32_t v = p[(size_t)y * stride + x]; tls.px[(size_t)y * w + x] = (v >> 24) ? v : 0; }
    const double a = deg * 3.14159265358979 / 180.0;
    tls.w = w; tls.h = h; tls.bw = bw; tls.bh = bh; tls.c = std::cos(a); tls.s = std::sin(a); tls.fx = fx; tls.fy = fy; tls.pal = pal;
    tls.n = (double)w * h / ((double)bw * bh) > 6 ? 8 : 4;
}
extern "C" void tls_ink(uint32_t c) { for (uint32_t &p : tls.px) if (p >> 24) p = c; }
extern "C" void tls_poly(intptr_t xs, intptr_t ys, int32_t n) {
    const int16_t *x = (const int16_t *)xs, *y = (const int16_t *)ys; tls.pts.clear();
    for (int i = 0; x && y && i < n; i++) { tls.pts.push_back(x[i]); tls.pts.push_back(y[i]); }
}
extern "C" float tls_poly_cover(float x, float y) {
    const size_t n = tls.pts.size() / 2; bool in = false; double best = 1;
    for (size_t i = 0, j = n - 1; i < n; j = i++) {
        const double ax = tls.pts[i * 2], ay = tls.pts[i * 2 + 1], bx = tls.pts[j * 2], by = tls.pts[j * 2 + 1], dx = bx - ax, dy = by - ay, l = dx * dx + dy * dy;
        if ((ay > y) != (by > y) && x < ax + (y - ay) * dx / dy) in = !in;
        double t = l > 0 ? ((x - ax) * dx + (y - ay) * dy) / l : 0; t = t < 0 ? 0 : t > 1 ? 1 : t;
        const double d = std::hypot(x - ax - t * dx, y - ay - t * dy); if (d < best) best = d;
    }
    return in ? 1.0f : (float)(1 - best);
}
extern "C" float tls_cover() { return tls.cov; }
extern "C" uint32_t tls_px(float x, float y) {
    tls.cov = 0;
    if (tls.w < 1) return 0;
    const int n = tls.n; double A = 0, R = 0, G = 0, B = 0; int hit = 0; uint32_t mid = 0, one = 0; bool first = true, mixed = false;
    for (int j = 0; j < n; j++) for (int i = 0; i < n; i++) {
        const double px = x + (i + 0.5) / n, py = y + (j + 0.5) / n;
        double u = (px * tls.c - py * tls.s) / tls.bw, v = (px * tls.s + py * tls.c) / tls.bh; // (0 - 1 = one tile)
        u -= std::floor(u); v -= std::floor(v);
        int sx = (int)(u * tls.w), sy = (int)(v * tls.h);
        if (sx >= tls.w) sx = tls.w - 1;
        if (sy >= tls.h) sy = tls.h - 1;
        if (tls.fx) sx = tls.w - 1 - sx;
        if (tls.fy) sy = tls.h - 1 - sy;
        const uint32_t p = tls.px[(size_t)sy * tls.w + sx];
        if (first) { one = p; first = false; } else if (p != one) mixed = true;
        if (i == n / 2 && j == n / 2) mid = p;
        const double a = p >> 24;
        if (a > 0) hit++;
        A += a; R += a * ((p >> 16) & 255); G += a * ((p >> 8) & 255); B += a * (p & 255);
    }
    if (!hit) return 0;
    tls.cov = (float)hit / (n * n);
    if (!mixed) return one;
    if (tls.pal) { // (an edge over nothing: there from half on)
        if (hit * 2 < n * n) { tls.cov = 0; return 0; }
        tls.cov = 1;
    }
    uint32_t p = (uint32_t)(A / hit + 0.5) << 24 | (uint32_t)(R / A + 0.5) << 16 | (uint32_t)(G / A + 0.5) << 8 | (uint32_t)(B / A + 0.5);
    if (tls.pal && (p & 0xFFFFFFu) != (mid & 0xFFFFFFu)) p = (p & 0xFF000000u) | aap_near(p);
    return p;
}
#endif
