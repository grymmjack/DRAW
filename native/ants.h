#ifndef GJ_ANTS_H
#define GJ_ANTS_H
// -----------------------------------------------------------------------------
// The selection's outline at the window's own pixels (OUTPUT/ANTS.BM; Rick 2026-12-27: "a finer
// outline for marquee tools - it obfuscates the edge pixel right now since it's fully chunky").
// The outlines are kept as bars and lines in window px (canvas px x zoom x display scale) and
// painted onto screen 0 after the canvas was enlarged, wherever no panel covers it.
//
// Lists: 0 = drawn anew every frame (the selection), 1 = drawn with the scene (what is being
// dragged), 2 = to be painted at once onto the canvas itself (display scale 1, the lightbox).
// A bar lies OUTSIDE the selected pixels, so the edge pixels show whole. _OFFSET args are intptr_t.
// -----------------------------------------------------------------------------
#include <cstdint>
#include <cmath>
#include <vector>

struct GjAnt {
    int32_t kind;          // 0 a bar x y w h (black / white dashes), 1 a line x y -> w h
    int32_t x, y, w, h;
    uint32_t col;          // a line's color (0 = black / white dashes)
    double at;             // where its dashes start
};
struct GjAntEdge { int32_t side, a, b, c, e1, e2; }; // side 0 top 1 bottom 2 left 3 right; a..b along (b past the end), at c
static std::vector<GjAnt> gj_ant_list[3];
static std::vector<GjAntEdge> gj_ant_edges;

static uint32_t gj_ant_c1 = 0xFFFFFFFFu, gj_ant_c2 = 0xFF000000u; // the dashes' two colors

static inline int32_t gj_ant_r(double v) { return (int32_t)std::floor(v + 0.5); }

extern "C" void gj_ants_look(uint32_t c1, uint32_t c2) { gj_ant_c1 = c1 | 0xFF000000u; gj_ant_c2 = c2 | 0xFF000000u; }
extern "C" void gj_ants_clear(int32_t which) { if (which >= 0 && which < 3) gj_ant_list[which].clear(); }
extern "C" int32_t gj_ants_count(int32_t which) { return which >= 0 && which < 3 ? (int32_t)gj_ant_list[which].size() : 0; }

// one side of a run of pixels, t thick, outside it; e1 / e2 = its ends go round the corner
static void gj_ant_side(int32_t which, int32_t side, int32_t p, int32_t q, int32_t c, int32_t t, int e1, int e2) {
    GjAnt g = {0, 0, 0, 0, 0, 0, 0};
    if (side < 2) {
        g.x = p - (e1 ? t : 0); g.w = q + (e2 ? t : 0) - g.x; g.h = t; g.y = side ? c : c - t;
    } else {
        g.y = p; g.h = q - p; g.w = t; g.x = side == 3 ? c : c - t;
    }
    if (g.w > 0 && g.h > 0) gj_ant_list[which].push_back(g);
}

// a box of canvas px: ox / oy = canvas (0, 0) in window px, z / zy = window px a canvas px
extern "C" void gj_ants_box(int32_t which, double ox, double oy, double z, double zy, int32_t x, int32_t y, int32_t w, int32_t h, int32_t t) {
    if (which < 0 || which > 2 || w < 1 || h < 1) return;
    const int32_t x1 = gj_ant_r(ox + x * z), y1 = gj_ant_r(oy + y * zy);
    int32_t x2 = gj_ant_r(ox + (x + (double)w) * z), y2 = gj_ant_r(oy + (y + (double)h) * zy);
    if (x2 <= x1) x2 = x1 + 1;
    if (y2 <= y1) y2 = y1 + 1;
    gj_ant_side(which, 0, x1, x2, y1, t, 1, 1); gj_ant_side(which, 1, x1, x2, y2, t, 1, 1);
    gj_ant_side(which, 2, y1, y2, x1, t, 0, 0); gj_ant_side(which, 3, y1, y2, x2, t, 0, 0);
}

// a mask's outline (px at least half selected), read once: runs of edge
extern "C" int32_t gj_ants_mask(intptr_t mask, int32_t w, int32_t h) {
    gj_ant_edges.clear();
    if (!mask || w < 1 || h < 1) return 0;
    const uint32_t *m = (const uint32_t *)mask;
    auto sel = [&](int32_t x, int32_t y) { return x >= 0 && y >= 0 && x < w && y < h && (m[(size_t)y * w + x] >> 24) >= 128; };
    for (int32_t y = 0; y < h; ++y) for (int32_t s = 0; s < 2; ++s) {
        const int32_t o = s ? y + 1 : y - 1;
        for (int32_t x = 0; x < w; ++x) {
            if (!sel(x, y) || sel(x, o)) continue;
            const int32_t a = x;
            while (x + 1 < w && sel(x + 1, y) && !sel(x + 1, o)) ++x;
            GjAntEdge e = {s, a, x + 1, s ? y + 1 : y, !sel(a - 1, o) && !sel(a - 1, y), !sel(x + 1, o) && !sel(x + 1, y)};
            gj_ant_edges.push_back(e);
        }
    }
    for (int32_t x = 0; x < w; ++x) for (int32_t s = 0; s < 2; ++s) {
        const int32_t o = s ? x + 1 : x - 1;
        for (int32_t y = 0; y < h; ++y) {
            if (!sel(x, y) || sel(o, y)) continue;
            const int32_t a = y;
            while (y + 1 < h && sel(x, y + 1) && !sel(o, y + 1)) ++y;
            GjAntEdge e = {2 + s, a, y + 1, s ? x + 1 : x, 0, 0};
            gj_ant_edges.push_back(e);
        }
    }
    return (int32_t)gj_ant_edges.size();
}
extern "C" void gj_ants_mask_add(int32_t which, double ox, double oy, double z, double zy, int32_t t) {
    if (which < 0 || which > 2) return;
    for (const GjAntEdge &e : gj_ant_edges) {
        const double u = e.side < 2 ? ox : oy, v = e.side < 2 ? oy : ox, k = e.side < 2 ? z : zy, m = e.side < 2 ? zy : z;
        const int32_t p = gj_ant_r(u + e.a * k), q = gj_ant_r(u + e.b * k), c = gj_ant_r(v + e.c * m);
        gj_ant_side(which, e.side, p, q > p ? q : p + 1, c, t, e.e1, e.e2);
    }
}

extern "C" void gj_ants_line(int32_t which, double x1, double y1, double x2, double y2, uint32_t col, double at) {
    if (which < 0 || which > 2) return;
    GjAnt g = {1, gj_ant_r(x1), gj_ant_r(y1), gj_ant_r(x2), gj_ant_r(y2), col, at};
    gj_ant_list[which].push_back(g);
}
extern "C" void gj_ants_ellipse(int32_t which, double cx, double cy, double rx, double ry) {
    int32_t n = (int32_t)((rx + ry) / 2) + 32;
    if (n > 1440) n = 1440;
    double px = cx + rx, py = cy, at = 0;
    for (int32_t i = 1; i <= n; ++i) {
        const double a = i * 6.283185307179586 / n, x = cx + rx * std::cos(a), y = cy + ry * std::sin(a);
        gj_ants_line(which, px, py, x, y, 0, at);
        at += std::fmax(std::fabs(x - px), std::fabs(y - py)); px = x; py = y;
    }
}

// list which onto dst (dw x dh px, sc px a viewport px), inside viewport rect x1 y1 - x2 y2 and
// not where gui (viewport px, 0 = none) has a panel. phase = how far the ants have marched, px
extern "C" void gj_ants_put(int32_t which, intptr_t dst, int32_t dw, int32_t dh, intptr_t gui, int32_t gw, int32_t sc,
                            int32_t x1, int32_t y1, int32_t x2, int32_t y2, int32_t phase, int32_t t) {
    if (which < 0 || which > 2 || !dst || sc < 1) return;
    uint32_t *d = (uint32_t *)dst;
    const uint32_t *g = (const uint32_t *)gui;
    int32_t cx1 = x1 * sc, cy1 = y1 * sc, cx2 = (x2 + 1) * sc - 1, cy2 = (y2 + 1) * sc - 1;
    if (cx1 < 0) cx1 = 0;
    if (cy1 < 0) cy1 = 0;
    if (cx2 > dw - 1) cx2 = dw - 1;
    if (cy2 > dh - 1) cy2 = dh - 1;
    int32_t dash = sc < 2 ? 3 : 2 * sc;
    if (dash < 2 * t) dash = 2 * t; // (a wide one: dashes, not dots)
    auto open = [&](int32_t x, int32_t y) { return !g || (g[(size_t)(y / sc) * gw + x / sc] >> 24) == 0; };
    auto ant = [&](int64_t at) -> uint32_t { int64_t k = (at - phase) % (2 * dash); if (k < 0) k += 2 * dash; return k < dash ? gj_ant_c1 : gj_ant_c2; };
    auto mix = [&](int32_t x, int32_t y, uint32_t c) {
        if (x < cx1 || y < cy1 || x > cx2 || y > cy2 || !open(x, y)) return;
        uint32_t &o = d[(size_t)y * dw + x];
        const uint32_t a = c >> 24;
        uint32_t r = 0xFF000000u;
        for (int s = 0; s < 24; s += 8) r |= ((((c >> s) & 255) * a + ((o >> s) & 255) * (255 - a) + 127) / 255) << s;
        o = a == 255 ? c : r;
    };
    // a colored line has color 2 (black) on both sides of it, so it shows on any color: that of all of them first
    for (int pass = 0; pass < 3; ++pass) for (const GjAnt &a : gj_ant_list[which]) {
        if (a.kind == 0) {
            if (pass < 2) continue;
            const int32_t ax = a.x > cx1 ? a.x : cx1, ay = a.y > cy1 ? a.y : cy1;
            const int32_t bx = a.x + a.w - 1 < cx2 ? a.x + a.w - 1 : cx2, by = a.y + a.h - 1 < cy2 ? a.y + a.h - 1 : cy2;
            for (int32_t y = ay; y <= by; ++y) for (int32_t x = ax; x <= bx; ++x) if (open(x, y)) d[(size_t)y * dw + x] = ant((int64_t)x + y);
            continue;
        }
        if (pass < 2 && !a.col) continue;
        const int32_t dx = a.w - a.x, dy = a.h - a.y, n = std::abs(dx) > std::abs(dy) ? std::abs(dx) : std::abs(dy);
        for (int32_t i = 0; i <= n; ++i) {
            const int32_t px = a.x + (n ? gj_ant_r((double)dx * i / n) : 0) + (pass == 0 ? t : 0), py = a.y + (n ? gj_ant_r((double)dy * i / n) : 0) + (pass == 1 ? t : 0);
            const uint32_t c = !a.col ? ant((int64_t)(a.at + i)) : pass < 2 ? (a.col & 0xFF000000u) | (gj_ant_c2 & 0xFFFFFFu) : a.col;
            for (int32_t v = 0; v < t; ++v) for (int32_t u = 0; u < t; ++u) mix(px + u, py + v, c);
        }
    }
}
#endif
