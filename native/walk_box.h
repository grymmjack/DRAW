// native/walk_box.h - the speech bubbles and boxes of a walkthrough (TOOLS/WALK-LOOK): a shape, its tip,
// line, fill and shadow, letters with a line round them, rings. Everything is a distance to a shape, so an
// edge is either smooth (what of the pixel it covers) or made of dots of dot x dot px on the box's own grid.
// Pictures are 32 bit BGRA, 0xAARRGGBB, any alpha.
#pragma once
#include <algorithm>
#include <cmath>
#include <cstdint>
#include <thread>
#include <vector>

namespace wbx {
enum { BOX, ROUND, PILL, CLOUD, NOTE, NONE };
enum { WEDGE, LINE, DOTS, NO_TIP };
enum { NO_SHADOW, HARD, SOFT };
struct look { int shape = 0, tip = 0, shadow = 0, smooth = 0, dot = 1; float line = 0, u = 1; uint32_t fill = 0, edge = 0; int solid = 100; };
inline look L;

// c at a (0-1) over p
inline void over(uint32_t &p, uint32_t c, float a) {
    if (a <= 0.f) return;
    if (a > 1.f) a = 1.f;
    const float b = (float)(p >> 24) / 255.f * (1.f - a), o = a + b;
    uint32_t r = (uint32_t)(o * 255.f + .5f) << 24;
    for (int s = 0; s < 24; s += 8) r |= (uint32_t)((((c >> s) & 255) * a + ((p >> s) & 255) * b) / o + .5f) << s;
    p = r;
}
inline float cover(float d) { return L.smooth ? std::max(0.f, std::min(1.f, .5f - d)) : d < 0.f ? 1.f : 0.f; }
inline float seg(float x, float y, float ax, float ay, float bx, float by) {
    const float dx = bx - ax, dy = by - ay, q = dx * dx + dy * dy, t = q > 0 ? std::max(0.f, std::min(1.f, ((x - ax) * dx + (y - ay) * dy) / q)) : 0.f;
    return std::hypot(x - ax - t * dx, y - ay - t * dy);
}
inline float tri(float x, float y, const float *t) {
    const float d = std::min({seg(x, y, t[0], t[1], t[2], t[3]), seg(x, y, t[2], t[3], t[4], t[5]), seg(x, y, t[4], t[5], t[0], t[1])});
    auto s = [&](int i, int j) { return (t[j] - t[i]) * (y - t[i + 1]) - (t[j + 1] - t[i + 1]) * (x - t[i]); };
    const float a = s(0, 2), b = s(2, 4), c = s(4, 0);
    return (a >= 0 && b >= 0 && c >= 0) || (a <= 0 && b <= 0 && c <= 0) ? -d : d;
}

struct body {
    float x, y, w, h, tx, ty; bool tip = false;
    float r = 0, fold = 0, T[6] = {0}, ex = 0, ey = 0; // corner, NOTE's corner, the wedge, where the tip leaves
    struct ball { float x, y, r; }; std::vector<ball> balls, dots;
    body(float X, float Y, float W, float H, float TX, float TY, bool has) : x(X), y(Y), w(W), h(H), tx(TX), ty(TY) {
        const float u = L.u, m = std::min(w, h) / 2;
        if (L.shape == ROUND) r = std::min(m, 7 * u);
        if (L.shape == PILL) r = m;
        if (L.shape == NOTE) fold = std::min(m, 7 * u);
        if (L.shape == CLOUD) {
            r = std::min(m * .8f, 8 * u + L.line);
            const int nx = std::max(2, (int)std::ceil((w - 2 * r) / (1.55f * r)) + 1), ny = std::max(2, (int)std::ceil((h - 2 * r) / (1.55f * r)) + 1);
            for (int i = 0; i < nx; i++) for (float cy : {y + r, y + h - r}) balls.push_back({x + r + (w - 2 * r) * i / (nx - 1), cy, r});
            for (int i = 1; i < ny - 1; i++) for (float cx : {x + r, x + w - r}) balls.push_back({cx, y + r + (h - 2 * r) * i / (ny - 1), r});
        }
        const float out[4] = {y - ty, ty - y - h, x - tx, tx - x - w}; int side = 0;
        for (int i = 1; i < 4; i++) if (out[i] > out[side]) side = i;
        tip = has && L.tip != NO_TIP && out[side] > 2 * u;
        if (!tip) return;
        const float in = L.shape == NONE ? 0 : std::min(m, L.shape == CLOUD ? r * 1.2f : L.shape == PILL ? m * .7f : 6 * u) + L.line, half = 5 * u + L.line, k = std::min(half + (L.shape == BOX ? 4 * u : r + u), m);
        if (side < 2) { ex = std::max(x + std::min(k, w / 2), std::min(x + w - std::min(k, w / 2), tx)); ey = side ? y + h : y; }
        else { ey = std::max(y + std::min(k, h / 2), std::min(y + h - std::min(k, h / 2), ty)); ex = side == 3 ? x + w : x; }
        const float bx = side == 2 ? ex + in : side == 3 ? ex - in : ex, by = side == 0 ? ey + in : side == 1 ? ey - in : ey;
        const float t[6] = {bx - (side < 2 ? half : 0), by - (side < 2 ? 0 : half), tx, ty, bx + (side < 2 ? half : 0), by + (side < 2 ? 0 : half)};
        std::copy(t, t + 6, T);
        if (L.tip == DOTS) { const float at[3] = {.24f, .54f, .8f}, z[3] = {5, 3.8f, 2.6f}; for (int i = 0; i < 3; i++) dots.push_back({ex + (tx - ex) * at[i], ey + (ty - ey) * at[i], z[i] * u + L.line}); }
    }
    // the distance to its outside; in = as much taken off all round (the fill inside its line)
    float at(float px, float py, float in) const {
        const float cx = std::fabs(px - x - w / 2) - w / 2, cy = std::fabs(py - y - h / 2) - h / 2; float d = 1e9f;
        if (L.shape == BOX || L.shape == NOTE) d = std::max(cx, cy);
        if (L.shape == NOTE) d = std::max(d, (px - x - w + py - y - h + fold) * .70711f);
        if (L.shape == ROUND || L.shape == PILL) d = std::hypot(std::max(cx + r, 0.f), std::max(cy + r, 0.f)) + std::min(std::max(cx + r, cy + r), 0.f) - r;
        if (L.shape == CLOUD) { for (auto &b : balls) d = std::min(d, std::hypot(px - b.x, py - b.y) - b.r); d = std::min(d + in, std::max(cx, cy) + r); d -= in; }
        d += in;
        if (tip && L.tip == WEDGE) d = std::min(d, tri(px, py, T) + in);
        for (auto &b : dots) d = std::min(d, std::hypot(px - b.x, py - b.y) - b.r + in);
        return d;
    }
};
// every dot of the picture within x0 y0 - x1 y1, on the grid of gx gy: f(center x, center y, put) puts a color and
// how much of it. First tile(center, how away its corners are) for each 16 x 16 or so: 1 = nothing there, 2 = done.
template <class T, class F> void each(uint32_t *p, int w, int h, float x0, float y0, float x1, float y1, float gx, float gy, T tile, F f) {
    const int k = L.smooth ? 1 : std::max(1, L.dot), t = k * std::max(1, 16 / k), ox = ((int)gx % k + k) % k - k, oy = ((int)gy % k + k) % k - k;
    const int xe = (int)std::min((float)w, std::ceil(x1)), ye = (int)std::min((float)h, std::ceil(y1));
    const int first = oy + std::max(0, (int)y0 - oy) / k * k, n = (x1 - x0) * (y1 - y0) > 400000.f ? std::min(6, (int)std::thread::hardware_concurrency()) : 1;
    auto rows = [&](int from) { for (int ty = first + from * t; ty < ye; ty += t * std::max(1, n)) for (int tx = ox + std::max(0, (int)x0 - ox) / k * k; tx < xe; tx += t) {
        auto fill = [&](int x, int y, int n, uint32_t c, float a) { if (a > 0.f) for (int j = std::max(0, y); j < std::min(h, y + n); j++) for (int i = std::max(0, x); i < std::min(w, x + n); i++) over(p[(size_t)j * w + i], c, a); };
        if (tile(tx + t * .5f, ty + t * .5f, t * .7072f, [&](uint32_t c, float a) { fill(tx, ty, t, c, a); })) continue;
        for (int y = ty; y < ty + t; y += k) for (int x = tx; x < tx + t; x += k) f(x + k * .5f, y + k * .5f, [&](uint32_t c, float a) { fill(x, y, k, c, a); });
    } };
    std::vector<std::thread> th; for (int i = 1; i < n; i++) th.emplace_back(rows, i);
    rows(0); for (auto &x : th) x.join();
}
}

inline void wbx_look(int32_t shape, int32_t tip, int32_t shadow, int32_t smooth, int32_t dot, float u, float line, uint32_t fill, uint32_t edge, int32_t solid) {
    wbx::L.shape = shape; wbx::L.tip = tip; wbx::L.shadow = shadow; wbx::L.smooth = smooth; wbx::L.dot = dot; wbx::L.u = u; wbx::L.line = line; wbx::L.fill = fill; wbx::L.edge = edge; wbx::L.solid = solid;
}
// A box x y w h with everything the look says; has = it points at tx ty.
inline void wbx_box(intptr_t to, int32_t pw, int32_t ph, int32_t x, int32_t y, int32_t w, int32_t h, int32_t tx, int32_t ty, int32_t has) {
    using namespace wbx; if (w < 1 || h < 1) return;
    uint32_t *p = (uint32_t *)to; const body b((float)x, (float)y, (float)w, (float)h, (float)tx, (float)ty, has != 0);
    const float u = L.u, off = L.shadow == HARD ? 3 * u : 2.4f * u, blur = 3.2f * u, m = 2 + (L.shadow ? off + 2 * blur : 0) + 4 * u;
    const float x0 = std::min((float)x, b.tip ? (float)tx : x) - m, y0 = std::min((float)y, b.tip ? (float)ty : y) - m, x1 = std::max((float)x + w, b.tip ? (float)tx : x) + m, y1 = std::max((float)y + h, b.tip ? (float)ty : y) + m;
    const bool lone = L.shape == NONE;
    const float half = std::max(L.line, 1.4f * u) / 2, fx = b.x + b.w - b.fold, fy = b.y + b.h - b.fold;
    each(p, pw, ph, x0, y0, x1, y1, (float)x, (float)y, [&](float px, float py, float away, auto put) {
        if (b.at(px, py, L.line) < -away - 1 && !(b.fold > 0 && px + away > fx && py + away > fy)) { put(L.fill, L.solid / 100.f); return true; }
        if (b.at(px, py, 0) < away + 1) return false;
        if (b.tip && L.tip == LINE && seg(px, py, b.ex, b.ey, (float)tx, (float)ty) < away + 3 * u + half) return false;
        if (!L.shadow) return true;
        float s = b.at(px - off, py - off, 0); if (b.tip && L.tip == LINE) s = std::min(s, seg(px - off, py - off, b.ex, b.ey, (float)tx, (float)ty) - half);
        return s > away + blur + 1;
    }, [&](float px, float py, auto put) {
        const float d = b.at(px, py, 0), f = L.line > 0 ? cover(b.at(px, py, L.line)) : cover(d), o = std::max(f, cover(d));
        const float t = b.tip && L.tip == LINE ? cover(std::min(seg(px, py, b.ex, b.ey, (float)tx, (float)ty) - half, std::hypot(px - tx, py - ty) - 2.5f * u)) : 0.f;
        if (L.shadow && (!lone || b.tip)) {
            float s = b.at(px - off, py - off, 0); if (b.tip && L.tip == LINE) s = std::min(s, seg(px - off, py - off, b.ex, b.ey, (float)tx, (float)ty) - half);
            s = L.shadow == HARD ? cover(s) * .7f : .6f * (s <= -blur ? 1.f : s >= blur ? 0.f : (.5f - s / blur * (.75f - .25f * s * s / blur / blur)));
            put(0xff000000u, s * (1 - o));
        }
        if (t > 0) put(L.edge, t * (1 - o));
        if (o > 0) { // the line and the fill beside each other, never one through the other
            const float s = f * L.solid / 100.f, a = o - f + s; if (a <= 0) return;
            uint32_t c = 0xff000000u, q = L.fill;
            if (b.fold > 0 && px > fx && py > fy) q = ((q >> 1) & 0x7f7f7fu) + ((q >> 2) & 0x3f3f3fu); // the corner folded over
            for (int i = 0; i < 24; i += 8) c |= (uint32_t)((((L.edge >> i) & 255) * (o - f) + ((q >> i) & 255) * s) / a + .5f) << i;
            put(c, a);
        }
    });
}
// The first and the last row + 1 of sh with something white in them (top, bottom); 0 0 = nothing.
inline void wbx_rows(intptr_t from, int32_t sp, int32_t sw, int32_t sh, int32_t *top, int32_t *bottom) {
    const uint32_t *s = (const uint32_t *)from; *top = *bottom = 0; bool any = false;
    for (int j = 0; j < sh; j++) for (int i = 0; i < sw; i++) if ((s[(size_t)j * sp + i] & 255) > 127) { if (!any) *top = j; any = true; *bottom = j + 1; break; }
}
// What is behind some of the words: a box (0), a rounded one (1), a pill (2) or a key cap (3) x y w h, of dots of
// dot px or smooth. u = what its corners are measured in; line px of the color edge round it, a key's: below it.
// fill or edge 0 = none.
inline void wbx_tag(intptr_t to, int32_t pw, int32_t ph, int32_t x, int32_t y, int32_t w, int32_t h, int32_t shape, int32_t smooth, int32_t dot, float u, uint32_t fill, uint32_t edge, float line) {
    using namespace wbx; if (w < 1 || h < 1) return;
    const look was = L; L.smooth = smooth; L.dot = dot;
    const float half = std::min(w, h) / 2.f, r = shape == 0 ? 0.f : shape == 2 ? half : std::min(half, (shape == 3 ? 1.8f : 2.2f) * u);
    auto at = [&](float px, float py, float X, float Y, float W, float H, float R) {
        const float cx = std::fabs(px - X - W / 2) - W / 2, cy = std::fabs(py - Y - H / 2) - H / 2;
        return std::hypot(std::max(cx + R, 0.f), std::max(cy + R, 0.f)) + std::min(std::max(cx + R, cy + R), 0.f) - R; };
    if (!edge) line = 0;
    each((uint32_t *)to, pw, ph, x - 1.f, y - 1.f, x + w + 1.f, y + h + 1.f, (float)x, (float)y, [](float, float, float, auto) { return false; }, [&](float px, float py, auto put) {
        const float d = at(px, py, (float)x, (float)y, (float)w, (float)h, r), o = cover(d);
        const float f = shape == 3 ? std::min(o, cover(at(px, py, (float)x, (float)y, (float)w, h - line, r))) : line > 0 ? cover(d + line) : o;
        if (o <= 0) return;
        const float e = edge ? o - f : 0.f, i = fill ? f : 0.f, a = e + i; if (a <= 0) return;
        uint32_t c = 0xff000000u; for (int b = 0; b < 24; b += 8) c |= (uint32_t)((((edge >> b) & 255) * e + ((fill >> b) & 255) * i) / a + .5f) << b;
        put(c, a); });
    L = was;
}
// Letters, white on black in src (sw x sh of a picture sp px wide), k px each px of it, at x y; line > 0: so
// many px of the edge color round them. bold = so many px wider, to the right. ink 0 = only the line.
inline void wbx_text(intptr_t to, int32_t pw, int32_t ph, int32_t x, int32_t y, intptr_t from, int32_t sp, int32_t sw, int32_t sh, int32_t k, uint32_t ink, float line, float bold) {
    using namespace wbx; if (sw < 1 || sh < 1 || k < 1) return;
    uint32_t *p = (uint32_t *)to; const uint32_t *s = (const uint32_t *)from; std::vector<uint32_t> fat;
    if (bold > 0) {
        const int w = sw * k, h = sh * k, n = (int)bold; const float part = bold - n; fat.assign((size_t)w * h, 0);
        for (int j = 0; j < h; j++) for (int i = 0; i < w; i++) {
            uint32_t m = 0; for (int q = 0; q <= n && q <= i; q++) m = std::max(m, s[(size_t)(j / k) * sp + (i - q) / k] & 255);
            if (i > n) m = std::max(m, (uint32_t)((s[(size_t)(j / k) * sp + (i - n - 1) / k] & 255) * part));
            fat[(size_t)j * w + i] = m; }
        s = fat.data(); sp = sw = w; sh = h; k = 1;
    }
    if (line > 0) {
        // how away every px round them is from the nearest letter (Felzenszwalb + Huttenlocher, two passes)
        const int m = (int)line + 2, w = sw * k + 2 * m, h = sh * k + 2 * m; const float away = 1e12f; std::vector<float> g((size_t)w * h, away);
        for (int j = 0; j < sh * k; j++) for (int i = 0; i < sw * k; i++) if ((s[(size_t)(j / k) * sp + i / k] & 255) > 127) g[(size_t)(j + m) * w + i + m] = 0;
        std::vector<float> f(std::max(w, h)), z(f.size() + 1); std::vector<int> v(f.size());
        auto pass = [&](float *a, int n, int st) { for (int i = 0; i < n; i++) f[i] = a[(size_t)i * st];
            int q = 0; v[0] = 0; z[0] = -away; z[1] = away;
            for (int i = 1; i < n; i++) { float t; while ((t = ((f[i] + (float)i * i) - (f[v[q]] + (float)v[q] * v[q])) / (2.f * (i - v[q]))) <= z[q] && q > 0) q--; if (t <= z[q]) { v[0] = i; z[0] = -away; z[1] = away; q = 0; continue; } v[++q] = i; z[q] = t; z[q + 1] = away; }
            for (int i = 0, c = 0; i < n; i++) { while (z[c + 1] < i) c++; a[(size_t)i * st] = (float)(i - v[c]) * (i - v[c]) + f[v[c]]; } };
        for (int i = 0; i < w; i++) pass(&g[i], h, w);
        for (int j = 0; j < h; j++) pass(&g[(size_t)j * w], w, 1);
        for (int j = 0; j < h; j++) for (int i = 0; i < w; i++) { const int X = x + i - m, Y = y + j - m; if (X < 0 || Y < 0 || X >= pw || Y >= ph) continue;
            const float d = std::sqrt(g[(size_t)j * w + i]) - line; over(p[(size_t)Y * pw + X], L.edge, L.smooth ? std::max(0.f, std::min(1.f, .5f - d)) : d <= .01f ? 1.f : 0.f); }
    }
    if (!ink) return;
    for (int j = 0; j < sh * k; j++) { const int Y = y + j; if (Y < 0 || Y >= ph) continue;
        for (int i = 0; i < sw * k; i++) { const int X = x + i; if (X < 0 || X >= pw) continue; over(p[(size_t)Y * pw + X], ink, (float)(s[(size_t)(j / k) * sp + i / k] & 255) / 255.f); } }
}
// A round spot of color c, solid 0 - 100 (what is under it shows through), always smooth.
inline void wbx_spot(intptr_t to, int32_t pw, int32_t ph, int32_t cx, int32_t cy, float r, uint32_t c, int32_t solid) {
    using namespace wbx; const float m = r + 2, k = std::max(0, std::min(100, solid)) / 100.f; const int32_t was = L.smooth, dot = L.dot; L.smooth = 1; L.dot = 1;
    each((uint32_t *)to, pw, ph, cx - m, cy - m, cx + m, cy + m, (float)cx, (float)cy, [](float, float, float, auto) { return false; }, [&](float px, float py, auto put) { put(0xff000000u | c, cover(std::hypot(px - cx, py - cy) - r) * k); });
    L.smooth = was; L.dot = dot;
}
// A ring w px wide of radius r round cx cy, a dark line each side of it so it shows on anything.
inline void wbx_ring(intptr_t to, int32_t pw, int32_t ph, int32_t cx, int32_t cy, float r, float w, uint32_t c) {
    using namespace wbx; const float m = r + w * 1.5f + 2;
    each((uint32_t *)to, pw, ph, cx - m, cy - m, cx + m, cy + m, (float)cx, (float)cy, [](float, float, float, auto) { return false; }, [&](float px, float py, auto put) {
        const float d = std::fabs(std::hypot(px - cx, py - cy) - r) - w / 2, a = cover(d); put(0xff000000u, cover(d - w / 2) * .47f * (1 - a)); put(c, a); });
}
