#ifndef GJ_FILL_SOFT_H
#define GJ_FILL_SOFT_H
// -----------------------------------------------------------------------------
// The Fill tool under soft edges (TOOLS/FILL FILL_soft_edges, anti-aliasing on). A flood fill
// stops at an anti-aliased edge's in-between pixels and leaves a rim of the old color. Here
// each of them is taken apart - how much is the thing beside it (c of E), how much the old
// color - and put together again with the new color.
//   fls_find   before / after: the layer (or, for a merged fill, what the canvas showed) and
//              the layer after the flood, w x h; what they differ in was filled. was: the
//              clicked color. The box bounds it. Returns how many edge pixels there are.
//   fls_x, fls_y, fls_c, fls_e   edge pixel i: its place, c (0 - 1), E
//   fls_first, fls_near   the first filled pixel; the color of the filled one nearest to a place
//   fls_mix    c of E and the rest of f, straight alpha
// What is a flat area (3 x 3 alike) is no edge, and neither is a color that no neighbour
// explains: those stay. DEV/fill/unit.cpp checks it.
// -----------------------------------------------------------------------------
#include <cmath>
#include <cstdint>
#include <vector>

struct fls_px { int32_t x, y; float c; uint32_t e; };
static std::vector<fls_px> fls_out;
struct fls_v { float a, r, g, b; };
static inline fls_v fls_pre(uint32_t p) { float a = (p >> 24) / 255.0f; return {(float)(p >> 24), ((p >> 16) & 255) * a, ((p >> 8) & 255) * a, (p & 255) * a}; }
static inline float fls_dot(fls_v p, fls_v q) { return p.a * q.a + p.r * q.r + p.g * q.g + p.b * q.b; }
static inline fls_v fls_sub(fls_v p, fls_v q) { return {p.a - q.a, p.r - q.r, p.g - q.g, p.b - q.b}; }

static uint32_t fls_mix_(float c, uint32_t e, uint32_t f) {
    fls_v p = fls_pre(e), q = fls_pre(f);
    float a = p.a * c + q.a * (1 - c);
    if (a < 0.5f) return 0;
    auto ch = [&](float u, float v) { float t = (u * c + v * (1 - c)) * 255.0f / a + 0.5f; return (uint32_t)(t < 0 ? 0 : t > 255 ? 255 : t); };
    return (uint32_t)(a + 0.5f) << 24 | ch(p.r, q.r) << 16 | ch(p.g, q.g) << 8 | ch(p.b, q.b);
}
extern "C" uint32_t fls_mix(float c, uint32_t e, uint32_t f) { return fls_mix_(c, e, f); }

extern "C" int32_t fls_find(intptr_t seen_, intptr_t before_, intptr_t after_, int32_t w, int32_t h, uint32_t was, int32_t bx1, int32_t by1, int32_t bx2, int32_t by2) {
    const uint32_t *s = (const uint32_t *)seen_, *b = (const uint32_t *)before_, *af = (const uint32_t *)after_;
    fls_out.clear();
    if (!s || !b || !af || w < 1 || h < 1) return 0;
    if (bx1 < 0) bx1 = 0;
    if (by1 < 0) by1 = 0;
    if (bx2 > w - 1) bx2 = w - 1;
    if (by2 > h - 1) by2 = h - 1;
    auto in = [&](int x, int y) { return x >= bx1 && y >= by1 && x <= bx2 && y <= by2; };
    auto at = [&](int x, int y) -> uint32_t { return s[(size_t)y * w + x]; };
    auto same = [&](uint32_t p, uint32_t q) { return p == q || (!(p >> 24) && !(q >> 24)); };
    std::vector<uint8_t> st((size_t)w * h, 0);  // 1 filled, 2 looked at
    std::vector<int32_t> now, next;
    for (int y = by1; y <= by2; y++) for (int x = bx1; x <= bx2; x++) if (b[(size_t)y * w + x] != af[(size_t)y * w + x]) st[(size_t)y * w + x] = 1;
    auto flat = [&](int x, int y) {
        uint32_t p = at(x, y);
        for (int oy = y - 2; oy <= y; oy++) for (int ox = x - 2; ox <= x; ox++) {
            if (!in(ox, oy) || !in(ox + 2, oy + 2)) continue;
            bool all = true;
            for (int j = 0; j < 3 && all; j++) for (int i = 0; i < 3; i++) if (!same(at(ox + i, oy + j), p)) { all = false; break; }
            if (all) return true;
        }
        return false;
    };
    const fls_v T = fls_pre(was);
    const bool clear = (was >> 24) == 0;
    // what pixel (x, y) is made of; false = no edge
    auto part = [&](int x, int y, float &c, uint32_t &e) {
        uint32_t p = at(x, y);
        if (same(p, was) || flat(x, y)) return false;
        fls_v P = fls_sub(fls_pre(p), T);
        if (clear) {
            // up to where it is strongest: a brush's soft side can be many pixels wide
            int cx = x, cy = y; uint32_t top = p; bool fl = false;
            for (int n = 0; n < 128 && (top >> 24) < 255; n++) {
                int mx = cx, my = cy;
                for (int j = -1; j <= 1; j++) for (int i = -1; i <= 1; i++) if (in(cx + i, cy + j) && (at(cx + i, cy + j) >> 24) > (at(mx, my) >> 24)) { mx = cx + i; my = cy + j; }
                if (mx == cx && my == cy) break;
                cx = mx; cy = my; top = at(cx, cy);
            }
            fl = (top >> 24) < 255 && flat(cx, cy);
            float m = fl ? (float)(top >> 24) : 255.0f;  // (a see-through thing keeps how see-through it is)
            c = (p >> 24) / m;
            if (c > 0.98f) return false;
            e = (p & 0xFFFFFFu) | (uint32_t)(m + 0.5f) << 24;
            return true;
        }
        float best = 30.0f * 30.0f; bool ok = false;
        for (int j = -3; j <= 3; j++) for (int i = -3; i <= 3; i++) {
            if (!in(x + i, y + j) || st[(size_t)(y + j) * w + x + i] == 1) continue;
            uint32_t q = at(x + i, y + j);
            fls_v D = fls_sub(fls_pre(q), T); float d2 = fls_dot(D, D);
            if (d2 <= best) continue;
            float k = fls_dot(P, D) / d2;
            if (k < 0.02f || k > 0.98f) continue;
            fls_v R = {P.a - k * D.a, P.r - k * D.r, P.g - k * D.g, P.b - k * D.b};
            if (fls_dot(R, R) > 12.0f * 12.0f) continue;
            best = d2; c = k; e = q; ok = true;
        }
        return ok;
    };
    auto look = [&](int x, int y, float from) {
        for (int j = -1; j <= 1; j++) for (int i = -1; i <= 1; i++) {
            if (!in(x + i, y + j)) continue;
            size_t k = (size_t)(y + j) * w + x + i;
            if (st[k]) continue;
            // (inward only: never down the other side into the next area)
            float c; uint32_t e;
            if (from > 0 && fls_dot(fls_sub(fls_pre(s[k]), T), fls_sub(fls_pre(s[k]), T)) < from) continue;
            st[k] = 2;
            if (part(x + i, y + j, c, e)) { fls_out.push_back({x + i, y + j, c, e}); next.push_back((int32_t)k); }
        }
    };
    for (int y = by1; y <= by2; y++) for (int x = bx1; x <= bx2; x++) if (st[(size_t)y * w + x] == 1) look(x, y, 0);
    const int deep = clear ? 128 : 2;
    for (int n = 1; n < deep && !next.empty(); n++) {
        now.swap(next); next.clear();
        for (int32_t k : now) { fls_v D = fls_sub(fls_pre(s[k]), T); look(k % w, k / w, fls_dot(D, D)); }
    }
    return (int32_t)fls_out.size();
}
extern "C" int32_t fls_x(int32_t i) { return fls_out[(size_t)i].x; }
extern "C" int32_t fls_y(int32_t i) { return fls_out[(size_t)i].y; }
extern "C" float fls_c(int32_t i) { return fls_out[(size_t)i].c; }
extern "C" uint32_t fls_e(int32_t i) { return fls_out[(size_t)i].e; }
// the first pixel that was filled (-1 = none), and what the filled one nearest to (x, y) got
// (a pattern or a gradient laid by something else); 0 = none within 8
extern "C" int32_t fls_first(intptr_t before_, intptr_t after_, int32_t n) {
    const uint32_t *b = (const uint32_t *)before_, *a = (const uint32_t *)after_;
    for (int32_t i = 0; i < n; i++) if (a[i] != b[i]) return i;
    return -1;
}
extern "C" uint32_t fls_near(intptr_t before_, intptr_t after_, int32_t w, int32_t h, int32_t x, int32_t y) {
    const uint32_t *b = (const uint32_t *)before_, *a = (const uint32_t *)after_;
    int32_t best = 1 << 30; uint32_t c = 0;
    for (int32_t r = 1; r <= 8 && best > r * r; r++)
        for (int32_t j = -r; j <= r; j++) for (int32_t i = -r; i <= r; i += (j == -r || j == r) ? 1 : 2 * r) {
            int32_t px = x + i, py = y + j, d = i * i + j * j;
            if (px < 0 || py < 0 || px >= w || py >= h || d >= best) continue;
            size_t k = (size_t)py * w + px;
            if (a[k] != b[k]) { best = d; c = a[k]; }
        }
    return c;
}
#endif
