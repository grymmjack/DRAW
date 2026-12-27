#ifndef DRAW_RETOUCH_H
#define DRAW_RETOUCH_H
// -----------------------------------------------------------------------------
// The retouch tools' pixel work (TOOLS/RETOUCH.BM; Rick 2026-12-27: "let's add clone, heal, dodge,
// burn, sharpen, blur, pixelate, and scramble tools"). One brush, eight things it does. No DRAW in
// here: images are 32-bit BGRA with straight alpha, as QB64 stores them. Tests: DEV/retouch/unit.cpp.
//
//   rtc_set / rtc_tip_* / rtc_pal    the options, the brush's shape, the palette to stay in
//   rtc_read                         what CLONE and HEAL take from, when that is not the layer
//   rtc_begin, rtc_dab ..., rtc_end  a stroke on a layer
//   rtc_preview                      one dab's result into a small picture, the layer untouched
//   rtc_spot, rtc_heal               HEAL: what stands out; take it out
//   rtc_clone_*                      CLONE's source turned, flipped, scaled; as a brush
//   rtc_loop_*                       HEAL's OUTLINE: points round a thing, all inside goes
//
// Colors are mixed weighted by alpha, so a clear pixel's color never leaks in. ONCE A STROKE: a
// pixel is the picture before the stroke, moved toward the effect by the most the brush covered it
// with; KEEPS GOING reads what is there now, so rubbing adds up. _OFFSET args are intptr_t.
// -----------------------------------------------------------------------------
#include <cstdint>
#include <cstdlib>
#include <cstring>
#include <cmath>
#include <vector>
#include <algorithm>
#include <unordered_map>

enum { RTC_CLONE, RTC_HEAL, RTC_DODGE, RTC_BURN, RTC_SHARPEN, RTC_BLUR, RTC_PIXELATE, RTC_SCRAMBLE };
enum { RTC_O_KEEP, RTC_O_PALETTE, RTC_O_RANGE, RTC_O_BOX, RTC_O_SIZE, RTC_O_AMOUNT, RTC_O_BLOCK, RTC_O_REACH, RTC_O_FIND, RTC_O_ALL, RTC_O_COUNT };

struct RtcImg { uint32_t *p; int32_t w, h; };
struct RtcXY { int32_t x, y; };
static int32_t rtc_opt[RTC_O_COUNT] = {0, 0, 0, 0, 4, 120, 8, 8, 60, 0};
static std::vector<float> rtc_tip;              // the brush: how much it covers, rtc_tw x rtc_th
static int32_t rtc_tw = 0, rtc_th = 0, rtc_tx = 0, rtc_ty = 0; // ... and where its middle is
static std::vector<uint32_t> rtc_pals;
static std::unordered_map<uint32_t, uint32_t> rtc_memo;
static std::vector<uint32_t> rtc_from;          // rtc_read's picture (canvas px), empty = the layer
static int32_t rtc_fw = 0, rtc_fh = 0;
static RtcImg rtc_l = {nullptr, 0, 0};          // the stroke's layer
static std::vector<uint32_t> rtc_base, rtc_src; // it before the stroke; what is read (empty = rtc_base)
static std::vector<float> rtc_done;             // how much each pixel was covered so far
static std::vector<uint8_t> rtc_sel;            // the selection, layer px (empty = all)
static int32_t rtc_ox = 0, rtc_oy = 0, rtc_lock = 0; // canvas (0, 0) on the layer
static uint32_t rtc_seed = 1;
static int32_t rtc_bx1, rtc_by1, rtc_bx2, rtc_by2;
static std::vector<uint8_t> rtc_spots;          // HEAL: what goes, layer px
static int32_t rtc_sx1, rtc_sy1, rtc_sx2, rtc_sy2;

static inline int32_t rtc_a(uint32_t c) { return c >> 24; }
static inline int32_t rtc_r(uint32_t c) { return (c >> 16) & 255; }
static inline int32_t rtc_g(uint32_t c) { return (c >> 8) & 255; }
static inline int32_t rtc_b(uint32_t c) { return c & 255; }
static inline int32_t rtc_cl(float v) { return v <= 0 ? 0 : v >= 255 ? 255 : (int32_t)(v + 0.5f); }
static inline uint32_t rtc_px(float a, float r, float g, float b) { return (uint32_t)rtc_cl(a) << 24 | (uint32_t)rtc_cl(r) << 16 | (uint32_t)rtc_cl(g) << 8 | (uint32_t)rtc_cl(b); }
static inline float rtc_hash(int32_t x, int32_t y, uint32_t salt) {
    uint32_t h = (uint32_t)x * 374761393u + (uint32_t)y * 668265263u + (rtc_seed + salt) * 974711u;
    h = (h ^ h >> 15) * 2246822519u; h = (h ^ h >> 13) * 3266489917u; h ^= h >> 16;
    return h / 4294967296.0f;
}

extern "C" void rtc_set(int32_t id, int32_t v) { if (id >= 0 && id < RTC_O_COUNT) rtc_opt[id] = v; }

// a round brush: r px from the middle, soft over the outer feather %
extern "C" void rtc_tip_round(int32_t r, int32_t feather) {
    if (r < 1) r = 1;
    rtc_tw = rtc_th = 2 * r + 1; rtc_tx = rtc_ty = r; rtc_tip.assign((size_t)rtc_tw * rtc_th, 0.0f);
    const float f = feather / 100.0f;
    for (int32_t y = -r; y <= r; ++y) for (int32_t x = -r; x <= r; ++x) {
        const float d = std::sqrt((float)(x * x + y * y)) / r;
        float v = d >= 1 ? 0.0f : 1.0f;
        if (v > 0 && f > 0 && d > 1 - f) { const float t = (1 - d) / f; v = t * t * (3 - 2 * t); }
        rtc_tip[(size_t)(y + r) * rtc_tw + x + r] = v;
    }
}
// any picture as the brush: its alpha; mx, my = its middle
extern "C" void rtc_tip_image(intptr_t img, int32_t w, int32_t h, int32_t mx, int32_t my, int32_t fliph, int32_t flipv) {
    if (!img || w < 1 || h < 1) return;
    const uint32_t *p = (const uint32_t *)img;
    rtc_tw = w; rtc_th = h; rtc_tx = mx; rtc_ty = my; rtc_tip.resize((size_t)w * h);
    for (int32_t y = 0; y < h; ++y) for (int32_t x = 0; x < w; ++x)
        rtc_tip[(size_t)y * w + x] = rtc_a(p[(size_t)(flipv ? h - 1 - y : y) * w + (fliph ? w - 1 - x : x)]) / 255.0f;
}
extern "C" int32_t rtc_tip_w() { return rtc_tw; }
extern "C" int32_t rtc_tip_h() { return rtc_th; }
extern "C" int32_t rtc_tip_x() { return rtc_tx; }
extern "C" int32_t rtc_tip_y() { return rtc_ty; }
extern "C" int32_t rtc_tip_at(int32_t x, int32_t y) { return x < 0 || y < 0 || x >= rtc_tw || y >= rtc_th ? 0 : (int32_t)(rtc_tip[(size_t)y * rtc_tw + x] * 255 + 0.5f); }

extern "C" void rtc_pal_clear() { rtc_pals.clear(); rtc_memo.clear(); }
extern "C" void rtc_pal_add(uint32_t c) { rtc_pals.push_back(c | 0xFF000000u); }
static uint32_t rtc_near(uint32_t c) {
    if (rtc_pals.empty()) return c;
    const uint32_t key = c & 0xFFFFFFu;
    auto it = rtc_memo.find(key);
    uint32_t k;
    if (it != rtc_memo.end()) k = it->second;
    else {
        int64_t best = INT64_MAX; k = rtc_pals[0];
        for (uint32_t p : rtc_pals) {
            const int64_t r = rtc_r(p) - rtc_r(c), g = rtc_g(p) - rtc_g(c), b = rtc_b(p) - rtc_b(c), d = 2 * r * r + 4 * g * g + 3 * b * b;
            if (d < best) { best = d; k = p; }
        }
        if (rtc_memo.size() > 200000) rtc_memo.clear();
        rtc_memo[key] = k;
    }
    return (c & 0xFF000000u) | (k & 0xFFFFFFu);
}
// a result as it is stored: in the palette if it has to be (then no half-clear px where there were none)
static uint32_t rtc_out(uint32_t c, uint32_t was) {
    if (rtc_lock) { if (!rtc_a(was)) return was; c = (c & 0xFFFFFFu) | (was & 0xFF000000u); }
    if (rtc_opt[RTC_O_PALETTE]) {
        const int32_t a = rtc_a(was);
        if (a == 0 || a == 255) c = (c & 0xFFFFFFu) | (rtc_a(c) >= 128 ? 0xFF000000u : 0u);
        c = rtc_near(c);
    }
    return rtc_a(c) ? c : 0;
}

// what CLONE and HEAL read: a picture w x h of canvas px (0 = the layer itself)
extern "C" void rtc_read(intptr_t img, int32_t w, int32_t h) {
    if (!img || w < 1 || h < 1) { rtc_from.clear(); rtc_fw = rtc_fh = 0; return; }
    const uint32_t *p = (const uint32_t *)img;
    rtc_from.assign(p, p + (size_t)w * h); rtc_fw = w; rtc_fh = h;
}

struct RtcF { float a, r, g, b; }; // premultiplied by a (0..1 of 255)
static inline RtcF rtc_f(uint32_t c) { const float a = rtc_a(c) / 255.0f; return {(float)rtc_a(c), rtc_r(c) * a, rtc_g(c) * a, rtc_b(c) * a}; }
static inline uint32_t rtc_u(const RtcF &f) { if (f.a < 0.5f) return 0; const float k = 255.0f / f.a; return rtc_px(f.a, f.r * k, f.g * k, f.b * k); }

static inline uint32_t rtc_edge(const uint32_t *s, int32_t w, int32_t h, int32_t x, int32_t y) {
    x = x < 0 ? 0 : x >= w ? w - 1 : x; y = y < 0 ? 0 : y >= h ? h - 1 : y; return s[(size_t)y * w + x];
}

// s blurred, box x0 y0 w h
static void rtc_blur(const uint32_t *s, int32_t W, int32_t H, int32_t x0, int32_t y0, int32_t w, int32_t h, float rad, int box, std::vector<RtcF> &o) {
    const int32_t n = std::max(1, (int32_t)std::ceil(box ? rad : rad * 2));
    std::vector<float> k(2 * n + 1);
    float t = 0;
    for (int32_t i = -n; i <= n; ++i) t += k[i + n] = box ? 1.0f : std::exp(-(i * i) / (2 * (rad * 0.8f) * (rad * 0.8f)));
    for (float &v : k) v /= t;
    const int32_t hh = h + 2 * n, ww = w + 2 * n;
    std::vector<RtcF> a((size_t)w * hh), row(ww);
    for (int32_t y = 0; y < hh; ++y) {
        for (int32_t x = 0; x < ww; ++x) row[x] = rtc_f(rtc_edge(s, W, H, x0 + x - n, y0 + y - n));
        for (int32_t x = 0; x < w; ++x) {
            RtcF v = {0, 0, 0, 0};
            for (int32_t i = 0; i <= 2 * n; ++i) { const RtcF &q = row[x + i]; v.a += q.a * k[i]; v.r += q.r * k[i]; v.g += q.g * k[i]; v.b += q.b * k[i]; }
            a[(size_t)y * w + x] = v;
        }
    }
    o.assign((size_t)w * h, {0, 0, 0, 0});
    for (int32_t y = 0; y < h; ++y) for (int32_t i = 0; i <= 2 * n; ++i) {
        const RtcF *q = &a[(size_t)(y + i) * w]; RtcF *v = &o[(size_t)y * w]; const float c = k[i];
        for (int32_t x = 0; x < w; ++x) { v[x].a += q[x].a * c; v[x].r += q[x].r * c; v[x].g += q[x].g * c; v[x].b += q[x].b * c; }
    }
}

// ---- CLONE's source: a px dx dy from the middle of the copy is, in the source, M (dx dy) / scale from its point ----
static int32_t rtc_cm[4] = {1, 0, 0, 1}, rtc_cs = 100, rtc_csm = 0, rtc_cax = 0, rtc_cay = 0; // M; scale %; smooth; the copy's middle, canvas px
// 0 as it was, 1 left - right, 2 top - bottom, 3 a quarter turn clockwise, 4 counterclockwise: as the copy is seen now
extern "C" void rtc_clone_turn(int32_t k) {
    int32_t *m = rtc_cm;
    const int32_t a = m[0], b = m[1], c = m[2], d = m[3];
    if (k == 0) { m[0] = m[3] = 1; m[1] = m[2] = 0; }
    else if (k == 1) { m[0] = -a; m[2] = -c; }
    else if (k == 2) { m[1] = -b; m[3] = -d; }
    else if (k == 3) { m[0] = -b; m[1] = a; m[2] = -d; m[3] = c; }
    else if (k == 4) { m[0] = b; m[1] = -a; m[2] = d; m[3] = -c; }
}
extern "C" int32_t rtc_clone_m(int32_t i) { return i < 0 || i > 3 ? 0 : rtc_cm[i]; }
extern "C" void rtc_clone_scale(int32_t pct, int32_t smooth) { rtc_cs = std::max(1, pct); rtc_csm = smooth; }
extern "C" void rtc_clone_at(int32_t x, int32_t y) { rtc_cax = x; rtc_cay = y; }
static inline int32_t rtc_shrink(int32_t v) { return rtc_cs == 100 ? v : (int32_t)std::floor(v * 100.0 / rtc_cs); }
static inline void rtc_clone_uv(int32_t dx, int32_t dy, int32_t &u, int32_t &v) { dx = rtc_shrink(dx); dy = rtc_shrink(dy); u = rtc_cm[0] * dx + rtc_cm[1] * dy; v = rtc_cm[2] * dx + rtc_cm[3] * dy; }
// where the px at canvas x y is copied from (cx cy = the source's point less the copy's middle)
extern "C" int32_t rtc_clone_x(int32_t x, int32_t y, int32_t cx) { int32_t u, v; rtc_clone_uv(x - rtc_cax, y - rtc_cay, u, v); return rtc_cax + cx + u; }
extern "C" int32_t rtc_clone_y(int32_t x, int32_t y, int32_t cy) { int32_t u, v; rtc_clone_uv(x - rtc_cax, y - rtc_cay, u, v); return rtc_cay + cy + v; }
// the copy's px dx dy from its middle; the source's point is sx sy of r. false = nothing there
static bool rtc_clone_px(const uint32_t *r, int32_t W, int32_t H, int32_t sx, int32_t sy, int32_t dx, int32_t dy, RtcF &t) {
    if (rtc_cs == 100 || !rtc_csm) {
        int32_t u, v;
        rtc_clone_uv(dx, dy, u, v); u += sx; v += sy;
        if (u < 0 || v < 0 || u >= W || v >= H) return false;
        t = rtc_f(r[(size_t)v * W + u]); return true;
    }
    const float k = 100.0f / rtc_cs, gx = (dx + 0.5f) * k - 0.5f, gy = (dy + 0.5f) * k - 0.5f;
    float sum = 0;
    t = {0, 0, 0, 0};
    auto add = [&](int32_t x, int32_t y, float w) {
        if (w <= 0) return;
        const int32_t u = sx + rtc_cm[0] * x + rtc_cm[1] * y, v = sy + rtc_cm[2] * x + rtc_cm[3] * y;
        if (u < 0 || v < 0 || u >= W || v >= H) return;
        const RtcF f = rtc_f(r[(size_t)v * W + u]);
        t.a += f.a * w; t.r += f.r * w; t.g += f.g * w; t.b += f.b * w; sum += w;
    };
    if (k > 1) { // smaller: the average of what lands on it
        const int32_t n = (int32_t)std::ceil(k) * 2;
        for (int32_t j = 0; j < n; ++j) for (int32_t i = 0; i < n; ++i) add((int32_t)std::lround(gx + ((i + 0.5f) / n - 0.5f) * k), (int32_t)std::lround(gy + ((j + 0.5f) / n - 0.5f) * k), 1);
    } else { // bigger: between the four px round it
        const int32_t x = (int32_t)std::floor(gx), y = (int32_t)std::floor(gy);
        const float fx = gx - x, fy = gy - y;
        add(x, y, (1 - fx) * (1 - fy)); add(x + 1, y, fx * (1 - fy)); add(x, y + 1, (1 - fx) * fy); add(x + 1, y + 1, fx * fy);
    }
    if (sum <= 0) return false;
    t.a /= sum; t.r /= sum; t.g /= sum; t.b /= sum;
    return true;
}

struct RtcDab { // where one dab reads and writes
    int32_t tool, W, H, ox, oy;
    const uint32_t *s;            // the effect reads this (layer px)
    const uint32_t *r;            // CLONE reads this
    uint32_t *d; int32_t dx, dy, dw; // writes here: d is the px (dx, dy) of the layer, dw a row
    std::vector<float> *done;     // ONCE A STROKE
    const uint8_t *sel;
    int32_t cx, cy;               // CLONE: how far off its source is
};

static void rtc_run(const RtcDab &q, int32_t x, int32_t y, float k) {
    const int32_t x0 = std::max(0, x - rtc_tx), y0 = std::max(0, y - rtc_ty);
    const int32_t x1 = std::min(q.W, x - rtc_tx + rtc_tw), y1 = std::min(q.H, y - rtc_ty + rtc_th), w = x1 - x0, h = y1 - y0;
    if (w < 1 || h < 1) return;
    auto cover = [&](int32_t X, int32_t Y) -> float {
        const int32_t i = X - x + rtc_tx, j = Y - y + rtc_ty;
        if (i < 0 || j < 0 || i >= rtc_tw || j >= rtc_th) return 0;
        const float v = rtc_tip[(size_t)j * rtc_tw + i];
        return q.sel ? v * q.sel[(size_t)Y * q.W + X] / 255.0f : v;
    };
    if (q.tool == RTC_SCRAMBLE) { // px change places inside the brush
        const int32_t n = std::max(1, rtc_opt[RTC_O_REACH]);
        for (int32_t Y = y0; Y < y1; ++Y) for (int32_t X = x0; X < x1; ++X) {
            float v = cover(X, Y);
            if (v <= 0) continue;
            if (q.done) { // moved once by the time the stroke is over, however many dabs pass
                float &m = (*q.done)[(size_t)Y * q.W + X];
                if (v <= m) continue;
                const float c = (v - m) / (1 - m); m = v; v = c;
            }
            if (rtc_hash(X, Y, 0) >= v * k) continue;
            const int32_t U = X + (int32_t)std::lround((rtc_hash(X, Y, 1) * 2 - 1) * n), V = Y + (int32_t)std::lround((rtc_hash(X, Y, 2) * 2 - 1) * n);
            if (U < x0 || V < y0 || U >= x1 || V >= y1 || cover(U, V) <= 0) continue;
            uint32_t &a = q.d[(size_t)(Y - q.dy) * q.dw + X - q.dx], &b = q.d[(size_t)(V - q.dy) * q.dw + U - q.dx];
            if (rtc_lock && (rtc_a(a) == 0 || rtc_a(b) == 0)) continue;
            const uint32_t ca = a, cb = b;
            if (rtc_lock) { a = (cb & 0xFFFFFFu) | (ca & 0xFF000000u); b = (ca & 0xFFFFFFu) | (cb & 0xFF000000u); } else { a = cb; b = ca; }
        }
        return;
    }
    std::vector<RtcF> e;
    if (q.tool == RTC_BLUR) rtc_blur(q.s, q.W, q.H, x0, y0, w, h, (float)std::max(1, rtc_opt[RTC_O_SIZE]), rtc_opt[RTC_O_BOX], e);
    else if (q.tool == RTC_SHARPEN) {
        rtc_blur(q.s, q.W, q.H, x0, y0, w, h, 2, 0, e);
        const float m = rtc_opt[RTC_O_AMOUNT] / 100.0f;
        for (int32_t j = 0; j < h; ++j) for (int32_t i = 0; i < w; ++i) { // against the blurred color; how clear it is stays
            const uint32_t c = q.s[(size_t)(y0 + j) * q.W + x0 + i];
            RtcF &v = e[(size_t)j * w + i];
            const float u = v.a > 0.5f ? 255.0f / v.a : 0, a = rtc_a(c) / 255.0f;
            const float r = std::min(255.0f, std::max(0.0f, rtc_r(c) + (rtc_r(c) - v.r * u) * m)), g = std::min(255.0f, std::max(0.0f, rtc_g(c) + (rtc_g(c) - v.g * u) * m)), b = std::min(255.0f, std::max(0.0f, rtc_b(c) + (rtc_b(c) - v.b * u) * m));
            v = {(float)rtc_a(c), r * a, g * a, b * a};
        }
    } else if (q.tool == RTC_PIXELATE) { // squares on one grid, from the canvas's corner
        const int32_t n = std::max(1, rtc_opt[RTC_O_BLOCK]);
        e.assign((size_t)w * h, {0, 0, 0, 0});
        auto cell = [n](int32_t v) { return v >= 0 ? v / n : -((-v + n - 1) / n); };
        for (int32_t by = cell(y0 - q.oy); by <= cell(y1 - 1 - q.oy); ++by) for (int32_t bx = cell(x0 - q.ox); bx <= cell(x1 - 1 - q.ox); ++bx) {
            const int32_t ax = std::max(0, bx * n + q.ox), ay = std::max(0, by * n + q.oy), zx = std::min(q.W, (bx + 1) * n + q.ox), zy = std::min(q.H, (by + 1) * n + q.oy);
            RtcF m = {0, 0, 0, 0};
            int32_t c = 0;
            for (int32_t j = ay; j < zy; ++j) for (int32_t i = ax; i < zx; ++i) { const RtcF f = rtc_f(q.s[(size_t)j * q.W + i]); m.a += f.a; m.r += f.r; m.g += f.g; m.b += f.b; ++c; }
            if (c) { m.a /= c; m.r /= c; m.g /= c; m.b /= c; }
            for (int32_t j = std::max(ay, y0); j < std::min(zy, y1); ++j) for (int32_t i = std::max(ax, x0); i < std::min(zx, x1); ++i) e[(size_t)(j - y0) * w + i - x0] = m;
        }
    }
    for (int32_t j = 0; j < h; ++j) for (int32_t i = 0; i < w; ++i) {
        const int32_t X = x0 + i, Y = y0 + j;
        float v = cover(X, Y);
        if (v <= 0) continue;
        const size_t z = (size_t)Y * q.W + X;
        if (q.done) { float &m = (*q.done)[z]; if (v <= m) continue; m = v; }
        v *= k;
        const uint32_t was = q.s[z];
        const RtcF p = rtc_f(was);
        RtcF t;
        if (q.tool == RTC_CLONE) {
            if (!rtc_clone_px(q.r, q.W, q.H, rtc_cax + q.cx + q.ox, rtc_cay + q.cy + q.oy, X - q.ox - rtc_cax, Y - q.oy - rtc_cay, t)) continue; // (nothing there to copy)
        } else if (q.tool == RTC_DODGE || q.tool == RTC_BURN) {
            const float r = (float)rtc_r(was), g = (float)rtc_g(was), b = (float)rtc_b(was), L = (r * 0.3f + g * 0.59f + b * 0.11f) / 255, a = rtc_a(was) / 255.0f;
            const int32_t rg = rtc_opt[RTC_O_RANGE];
            const float c = 0.55f * (rg == 1 ? (1 - L) * (1 - L) : rg == 2 ? 4 * L * (1 - L) : rg == 3 ? L * L : 1.0f);
            t = q.tool == RTC_DODGE ? RtcF{(float)rtc_a(was), (r + (255 - r) * c) * a, (g + (255 - g) * c) * a, (b + (255 - b) * c) * a} : RtcF{(float)rtc_a(was), r * (1 - c) * a, g * (1 - c) * a, b * (1 - c) * a};
        } else t = e[(size_t)j * w + i];
        t = {p.a + (t.a - p.a) * v, p.r + (t.r - p.r) * v, p.g + (t.g - p.g) * v, p.b + (t.b - p.b) * v};
        q.d[(size_t)(Y - q.dy) * q.dw + X - q.dx] = rtc_out(rtc_u(t), was);
    }
}

static void rtc_grow(int32_t x, int32_t y, int32_t m) {
    rtc_bx1 = std::min(rtc_bx1, std::max(0, x - rtc_tx - m)); rtc_by1 = std::min(rtc_by1, std::max(0, y - rtc_ty - m));
    rtc_bx2 = std::max(rtc_bx2, std::min(rtc_l.w - 1, x - rtc_tx + rtc_tw - 1 + m)); rtc_by2 = std::max(rtc_by2, std::min(rtc_l.h - 1, y - rtc_ty + rtc_th - 1 + m));
}
static void rtc_layout(int32_t w, int32_t h, int32_t ox, int32_t oy, intptr_t mask, int32_t mw, int32_t mh, int32_t lock) {
    rtc_ox = ox; rtc_oy = oy; rtc_lock = lock;
    rtc_sel.clear();
    if (mask) {
        rtc_sel.assign((size_t)w * h, 0);
        const uint32_t *m = (const uint32_t *)mask;
        for (int32_t y = 0; y < mh; ++y) for (int32_t x = 0; x < mw; ++x) if (x + ox >= 0 && y + oy >= 0 && x + ox < w && y + oy < h) rtc_sel[(size_t)(y + oy) * w + x + ox] = rtc_a(m[(size_t)y * mw + x]);
    }
}
// rtc_from laid out as the layer is; what lies outside the canvas is the layer's
static void rtc_lay(const uint32_t *l, int32_t w, int32_t h, std::vector<uint32_t> &o) {
    o.assign(l, l + (size_t)w * h);
    for (int32_t y = 0; y < rtc_fh; ++y) for (int32_t x = 0; x < rtc_fw; ++x) if (x + rtc_ox >= 0 && y + rtc_oy >= 0 && x + rtc_ox < w && y + rtc_oy < h) o[(size_t)(y + rtc_oy) * w + x + rtc_ox] = rtc_from[(size_t)y * rtc_fw + x];
}

extern "C" void rtc_begin(intptr_t px, int32_t w, int32_t h, int32_t ox, int32_t oy, intptr_t mask, int32_t mw, int32_t mh, int32_t lock) {
    rtc_l = {(uint32_t *)px, w, h};
    rtc_layout(w, h, ox, oy, mask, mw, mh, lock);
    rtc_base.assign(rtc_l.p, rtc_l.p + (size_t)w * h);
    rtc_src.clear();
    if (!rtc_from.empty()) rtc_lay(rtc_l.p, w, h, rtc_src);
    rtc_done.assign((size_t)w * h, 0.0f);
    rtc_spots.clear();
    rtc_seed += 7919;
    rtc_bx1 = w; rtc_by1 = h; rtc_bx2 = rtc_by2 = -1;
    rtc_sx1 = w; rtc_sy1 = h; rtc_sx2 = rtc_sy2 = -1;
}
// the layer's px may have moved in memory between two frames: said again before each step. 0 = not the same size
extern "C" int32_t rtc_layer(intptr_t px, int32_t w, int32_t h) {
    if (!rtc_l.p || !px || w != rtc_l.w || h != rtc_l.h) return 0;
    rtc_l.p = (uint32_t *)px;
    return 1;
}
// one dab, canvas px; strength 0-1; cx cy = CLONE's source from here
extern "C" void rtc_dab(int32_t tool, int32_t x, int32_t y, double strength, int32_t cx, int32_t cy) {
    if (!rtc_l.p || rtc_tip.empty() || tool == RTC_HEAL) return;
    const bool keep = rtc_opt[RTC_O_KEEP] && tool != RTC_CLONE;
    RtcDab q = {tool, rtc_l.w, rtc_l.h, rtc_ox, rtc_oy, keep ? rtc_l.p : rtc_base.data(), rtc_src.empty() ? rtc_base.data() : rtc_src.data(), rtc_l.p, 0, 0, rtc_l.w, keep ? nullptr : &rtc_done, rtc_sel.empty() ? nullptr : rtc_sel.data(), cx, cy};
    if (tool == RTC_SCRAMBLE) ++rtc_seed;
    // (KEEPS GOING reads and writes one picture: the averages are taken before anything is written)
    rtc_run(q, x + rtc_ox, y + rtc_oy, (float)strength * (keep ? 0.35f : 1.0f));
    rtc_grow(x + rtc_ox, y + rtc_oy, 0);
}
// the stroke so far taken back, the stroke goes on (STAMP: the copy is moved while the button is down)
extern "C" void rtc_again() {
    if (!rtc_l.p) return;
    for (int32_t y = rtc_by1; y <= rtc_by2; ++y) if (rtc_bx2 >= rtc_bx1) {
        const size_t z = (size_t)y * rtc_l.w + rtc_bx1, n = (size_t)(rtc_bx2 - rtc_bx1 + 1);
        std::copy_n(rtc_base.begin() + z, n, rtc_l.p + z); std::fill_n(rtc_done.begin() + z, n, 0.0f);
    }
    rtc_bx1 = rtc_l.w; rtc_by1 = rtc_l.h; rtc_bx2 = rtc_by2 = -1;
}
// a line of dabs, each a quarter of the brush from the last (the first point not: it had its own)
extern "C" void rtc_line(int32_t tool, int32_t x1, int32_t y1, int32_t x2, int32_t y2, double strength, int32_t cx, int32_t cy) {
    const int32_t st = std::max(1, std::min(rtc_tw, rtc_th) / 8), dx = x2 - x1, dy = y2 - y1, n = (int32_t)std::ceil(std::sqrt((double)dx * dx + (double)dy * dy) / st);
    for (int32_t i = 1; i <= n; ++i) {
        const int32_t x = x1 + (int32_t)std::lround((double)dx * i / n), y = y1 + (int32_t)std::lround((double)dy * i / n);
        rtc_dab(tool, x, y, strength, cx, cy);
    }
}
extern "C" void rtc_box(int32_t *x1, int32_t *y1, int32_t *x2, int32_t *y2) { *x1 = rtc_bx1; *y1 = rtc_by1; *x2 = rtc_bx2; *y2 = rtc_by2; }
extern "C" void rtc_end() { rtc_l.p = nullptr; std::vector<uint32_t>().swap(rtc_base); std::vector<uint32_t>().swap(rtc_src); std::vector<float>().swap(rtc_done); }

// one dab at canvas x y of the layer px, into out (the tip's size, its corner = the tip's): the px that
// change, all else clear. Nothing of the layer is written.
extern "C" void rtc_preview(intptr_t px, int32_t w, int32_t h, int32_t ox, int32_t oy, intptr_t mask, int32_t mw, int32_t mh, int32_t lock, intptr_t out, int32_t tool, int32_t x, int32_t y, double strength, int32_t cx, int32_t cy) {
    if (!px || !out || rtc_tip.empty()) return;
    uint32_t *o = (uint32_t *)out;
    const uint32_t *l = (const uint32_t *)px;
    rtc_layout(w, h, ox, oy, mask, mw, mh, lock);
    std::memset(o, 0, (size_t)rtc_tw * rtc_th * 4);
    const int32_t dx = x + ox - rtc_tx, dy = y + oy - rtc_ty;
    std::vector<uint32_t> was((size_t)rtc_tw * rtc_th, 0), lay;
    for (int32_t j = 0; j < rtc_th; ++j) for (int32_t i = 0; i < rtc_tw; ++i) if (dx + i >= 0 && dy + j >= 0 && dx + i < w && dy + j < h) was[(size_t)j * rtc_tw + i] = l[(size_t)(dy + j) * w + dx + i];
    std::memcpy(o, was.data(), was.size() * 4);
    if (tool == RTC_CLONE && !rtc_from.empty()) rtc_lay(l, w, h, lay);
    RtcDab q = {tool, w, h, ox, oy, l, lay.empty() ? l : lay.data(), o, dx, dy, rtc_tw, nullptr, rtc_sel.empty() ? nullptr : rtc_sel.data(), cx, cy};
    rtc_run(q, x + ox, y + oy, (float)strength * (rtc_opt[RTC_O_KEEP] && tool != RTC_CLONE ? 0.35f : 1.0f));
    for (size_t i = 0; i < was.size(); ++i) if (o[i] == was[i]) o[i] = 0;
}

// what CLONE puts down from canvas sx sy, as a picture of its own (the tip's size): how many px are not clear
extern "C" int32_t rtc_clone_brush(intptr_t px, int32_t w, int32_t h, int32_t ox, int32_t oy, intptr_t out, int32_t sx, int32_t sy) {
    if (!px || !out || rtc_tip.empty()) return 0;
    uint32_t *o = (uint32_t *)out;
    std::vector<uint32_t> lay;
    const uint32_t *l = (const uint32_t *)px;
    rtc_ox = ox; rtc_oy = oy;
    if (!rtc_from.empty()) { rtc_lay(l, w, h, lay); l = lay.data(); }
    int32_t n = 0;
    for (int32_t j = 0; j < rtc_th; ++j) for (int32_t i = 0; i < rtc_tw; ++i) {
        RtcF t;
        uint32_t c = 0;
        const float v = rtc_tip[(size_t)j * rtc_tw + i];
        if (v > 0 && rtc_clone_px(l, w, h, sx + ox, sy + oy, i - rtc_tx, j - rtc_ty, t)) { c = rtc_u(t); c = (c & 0xFFFFFFu) | (uint32_t)rtc_cl(rtc_a(c) * v) << 24; if (!rtc_a(c)) c = 0; }
        o[(size_t)j * rtc_tw + i] = c; n += c != 0;
    }
    return n;
}

// ---- HEAL ----
static inline float rtc_far(uint32_t a, uint32_t b) {
    return std::abs(rtc_r(a) - rtc_r(b)) * 0.3f + std::abs(rtc_g(a) - rtc_g(b)) * 0.55f + std::abs(rtc_b(a) - rtc_b(b)) * 0.15f + std::abs(rtc_a(a) - rtc_a(b)) * 0.5f;
}
// what goes when the brush is at layer x y, into m (the tip's size + 1 px round it)
static bool rtc_find(const uint32_t *s, int32_t W, int32_t H, int32_t x, int32_t y, std::vector<uint8_t> &m) {
    const int32_t w = rtc_tw + 2, h = rtc_th + 2;
    m.assign((size_t)w * h, 0);
    auto in = [&](int32_t i, int32_t j) { const int32_t X = x - rtc_tx + i, Y = y - rtc_ty + j; return rtc_tip[(size_t)j * rtc_tw + i] > 0.02f && X >= 0 && Y >= 0 && X < W && Y < H && (rtc_sel.empty() || rtc_sel[(size_t)Y * W + X] > 0); };
    bool any = false;
    if (rtc_opt[RTC_O_ALL]) {
        for (int32_t j = 0; j < rtc_th; ++j) for (int32_t i = 0; i < rtc_tw; ++i) if (in(i, j)) { m[(size_t)(j + 1) * w + i + 1] = 1; any = true; }
        return any;
    }
    // the picture just outside the brush; a color few of its px have (a scratch running through) says nothing
    std::vector<uint32_t> ring, good;
    const double ra = rtc_tw / 2.0 + 1.5, rb = rtc_th / 2.0 + 1.5;
    const int32_t n = std::max(24, std::min(160, (int32_t)(3 * (ra + rb))));
    for (int32_t i = 0; i < n; ++i) {
        const double t = i * 6.283185307179586 / n;
        const int32_t X = x - rtc_tx + (int32_t)std::floor(rtc_tw / 2.0 + std::cos(t) * ra), Y = y - rtc_ty + (int32_t)std::floor(rtc_th / 2.0 + std::sin(t) * rb);
        if (X >= 0 && Y >= 0 && X < W && Y < H) ring.push_back(s[(size_t)Y * W + X]);
    }
    if (ring.empty()) return false;
    for (uint32_t a : ring) { size_t c = 0; for (uint32_t b : ring) if (rtc_far(a, b) < 20) ++c; if (c * 7 >= ring.size()) good.push_back(a); }
    if (good.empty()) good = ring;
    std::vector<float> d((size_t)rtc_tw * rtc_th, 0.0f);
    float mx = 0;
    for (int32_t j = 0; j < rtc_th; ++j) for (int32_t i = 0; i < rtc_tw; ++i) if (in(i, j)) {
        const uint32_t c = s[(size_t)(y - rtc_ty + j) * W + x - rtc_tx + i];
        float e = 1e9f;
        for (uint32_t g : good) e = std::min(e, rtc_far(g, c));
        d[(size_t)j * rtc_tw + i] = e; mx = std::max(mx, e);
    }
    if (mx <= 8) return false;
    const float lim = std::max(5.0f, mx * (1.02f - rtc_opt[RTC_O_FIND] / 100.0f));
    for (int32_t j = 0; j < rtc_th; ++j) for (int32_t i = 0; i < rtc_tw; ++i) if (d[(size_t)j * rtc_tw + i] >= lim)
        for (int32_t b = 0; b < 3; ++b) for (int32_t a = 0; a < 3; ++a) { // and the px round it: its soft edge
            const int32_t X = x - rtc_tx + i + a - 1, Y = y - rtc_ty + j + b - 1;
            if (X >= 0 && Y >= 0 && X < W && Y < H && (rtc_sel.empty() || rtc_sel[(size_t)Y * W + X] > 0)) { m[(size_t)(j + b) * w + i + a] = 1; any = true; }
        }
    return any;
}
// what HEAL would take out with the brush at canvas x y: out (the tip + 1 px round it) gets col there
extern "C" int32_t rtc_spot(intptr_t px, int32_t w, int32_t h, int32_t ox, int32_t oy, intptr_t mask, int32_t mw, int32_t mh, intptr_t out, uint32_t col, int32_t x, int32_t y) {
    if (!px || rtc_tip.empty()) return 0;
    std::vector<uint8_t> m;
    std::vector<uint32_t> lay;
    rtc_layout(w, h, ox, oy, mask, mw, mh, 0);
    const uint32_t *s = (const uint32_t *)px;
    if (!rtc_from.empty()) { rtc_lay(s, w, h, lay); s = lay.data(); }
    int32_t n = 0;
    if (!rtc_find(s, w, h, x + ox, y + oy, m)) m.assign((size_t)(rtc_tw + 2) * (rtc_th + 2), 0);
    for (size_t i = 0; i < m.size(); ++i) { n += m[i]; if (out) ((uint32_t *)out)[i] = m[i] ? col : 0; }
    return n;
}
// in a stroke (rtc_begin): what is under the brush here goes too. rtc_heal at the end takes all of it out.
extern "C" void rtc_mark(int32_t x, int32_t y) {
    if (!rtc_l.p || rtc_tip.empty()) return;
    std::vector<uint8_t> m;
    if (rtc_spots.empty()) rtc_spots.assign((size_t)rtc_l.w * rtc_l.h, 0);
    x += rtc_ox; y += rtc_oy;
    if (!rtc_find(rtc_src.empty() ? rtc_l.p : rtc_src.data(), rtc_l.w, rtc_l.h, x, y, m)) return;
    const int32_t w = rtc_tw + 2, h = rtc_th + 2;
    for (int32_t j = 0; j < h; ++j) for (int32_t i = 0; i < w; ++i) if (m[(size_t)j * w + i]) {
        const int32_t X = x - rtc_tx - 1 + i, Y = y - rtc_ty - 1 + j;
        rtc_spots[(size_t)Y * rtc_l.w + X] = 1;
        rtc_sx1 = std::min(rtc_sx1, X); rtc_sy1 = std::min(rtc_sy1, Y); rtc_sx2 = std::max(rtc_sx2, X); rtc_sy2 = std::max(rtc_sy2, Y);
    }
}
extern "C" void rtc_mark_line(int32_t x1, int32_t y1, int32_t x2, int32_t y2) {
    const int32_t st = std::max(1, std::min(rtc_tw, rtc_th) / 4), dx = x2 - x1, dy = y2 - y1, n = (int32_t)std::ceil(std::sqrt((double)dx * dx + (double)dy * dy) / st);
    for (int32_t i = 1; i <= n; ++i) rtc_mark(x1 + (int32_t)std::lround((double)dx * i / n), y1 + (int32_t)std::lround((double)dy * i / n));
}
// HEAL THE SELECTION: all of it goes
extern "C" void rtc_mark_sel() {
    if (!rtc_l.p || rtc_sel.empty()) return;
    rtc_spots.assign((size_t)rtc_l.w * rtc_l.h, 0);
    for (int32_t y = 0; y < rtc_l.h; ++y) for (int32_t x = 0; x < rtc_l.w; ++x) if (rtc_sel[(size_t)y * rtc_l.w + x] >= 128) {
        rtc_spots[(size_t)y * rtc_l.w + x] = 1;
        rtc_sx1 = std::min(rtc_sx1, x); rtc_sy1 = std::min(rtc_sy1, y); rtc_sx2 = std::max(rtc_sx2, x); rtc_sy2 = std::max(rtc_sy2, y);
    }
}
// ---- the OUTLINE: canvas px, one after the other; a px's middle is its point ----
static std::vector<RtcXY> rtc_loop;
extern "C" int32_t rtc_loop_n() { return (int32_t)rtc_loop.size(); }
extern "C" void rtc_loop_cut(int32_t n) { if (n >= 0 && n < (int32_t)rtc_loop.size()) rtc_loop.resize(n); }
extern "C" void rtc_loop_add(int32_t x, int32_t y) { if (rtc_loop.empty() || rtc_loop.back().x != x || rtc_loop.back().y != y) rtc_loop.push_back({x, y}); }
extern "C" int32_t rtc_loop_x(int32_t i) { return i < 0 || i >= (int32_t)rtc_loop.size() ? 0 : rtc_loop[i].x; }
extern "C" int32_t rtc_loop_y(int32_t i) { return i < 0 || i >= (int32_t)rtc_loop.size() ? 0 : rtc_loop[i].y; }
// is it round enough to be meant closed: its ends nearer to each other than half the way along it
extern "C" int32_t rtc_loop_round() {
    double len = 0;
    if (rtc_loop.size() < 3) return 0;
    for (size_t i = 1; i < rtc_loop.size(); ++i) len += std::hypot((double)rtc_loop[i].x - rtc_loop[i - 1].x, (double)rtc_loop[i].y - rtc_loop[i - 1].y);
    return std::hypot((double)rtc_loop.back().x - rtc_loop[0].x, (double)rtc_loop.back().y - rtc_loop[0].y) * 2 < len;
}
// every px inside and on the line, w x h, moved by ox oy: put(x, y), some of them more than once. A loop
// that crosses itself is full all the same.
template <class F> static void rtc_loop_each(const std::vector<RtcXY> &p, int32_t ox, int32_t oy, int32_t w, int32_t h, F put) {
    const size_t n = p.size();
    if (!n) return;
    int32_t y1 = p[0].y, y2 = p[0].y;
    for (const RtcXY &q : p) { y1 = std::min(y1, q.y); y2 = std::max(y2, q.y); }
    std::vector<std::pair<double, int>> c;
    for (int32_t y = std::max(y1, -oy); y <= std::min(y2, h - 1 - oy); ++y) {
        c.clear();
        for (size_t i = 0; i < n; ++i) {
            const RtcXY &a = p[i], &b = p[(i + 1) % n];
            if ((a.y <= y) == (b.y <= y)) continue;
            c.push_back({a.x + (double)(y - a.y) * (b.x - a.x) / (b.y - a.y), a.y <= y ? 1 : -1});
        }
        std::sort(c.begin(), c.end());
        int in = 0;
        for (size_t i = 0; i + 1 < c.size(); ++i) {
            in += c[i].second;
            if (in) for (int32_t x = std::max(-ox, (int32_t)std::ceil(c[i].first)); x <= std::min((double)(w - 1 - ox), std::floor(c[i + 1].first)); ++x) put(x + ox, y + oy);
        }
    }
    for (size_t i = 0; i < n; ++i) { // (the line itself)
        const RtcXY &a = p[i], &b = p[(i + 1) % n];
        const int32_t k = std::max(std::abs(b.x - a.x), std::abs(b.y - a.y));
        for (int32_t j = 0; j <= k; ++j) {
            const int32_t x = a.x + ox + (k ? (int32_t)std::lround((double)(b.x - a.x) * j / k) : 0), y = a.y + oy + (k ? (int32_t)std::lround((double)(b.y - a.y) * j / k) : 0);
            if (x >= 0 && y >= 0 && x < w && y < h) put(x, y);
        }
    }
}
// what it holds so far (and the pointer at px py, if more), in color col on a clear picture w x h of canvas
// px; mask = the selection, the same size or 0
extern "C" void rtc_loop_show(intptr_t out, int32_t w, int32_t h, uint32_t col, intptr_t mask, int32_t more, int32_t px, int32_t py) {
    if (!out) return;
    uint32_t *o = (uint32_t *)out;
    const uint32_t *m = (const uint32_t *)mask;
    std::memset(o, 0, (size_t)w * h * 4);
    std::vector<RtcXY> p = rtc_loop;
    if (more) p.push_back({px, py});
    rtc_loop_each(p, 0, 0, w, h, [&](int32_t x, int32_t y) { const size_t z = (size_t)y * w + x; if (!m || rtc_a(m[z])) o[z] = col; });
}
// in a stroke (rtc_begin): all inside goes
extern "C" void rtc_loop_mark() {
    if (!rtc_l.p || rtc_loop.size() < 3) return;
    rtc_spots.assign((size_t)rtc_l.w * rtc_l.h, 0);
    rtc_loop_each(rtc_loop, rtc_ox, rtc_oy, rtc_l.w, rtc_l.h, [&](int32_t x, int32_t y) {
        const size_t z = (size_t)y * rtc_l.w + x;
        if (!rtc_sel.empty() && !rtc_sel[z]) return;
        rtc_spots[z] = 1;
        rtc_sx1 = std::min(rtc_sx1, x); rtc_sy1 = std::min(rtc_sy1, y); rtc_sx2 = std::max(rtc_sx2, x); rtc_sy2 = std::max(rtc_sy2, y);
    });
}
// the marked px so far, canvas w x h, for the red over a drag
extern "C" int32_t rtc_marks(intptr_t out, int32_t w, int32_t h, uint32_t col) {
    if (!out || rtc_spots.empty() || rtc_sx2 < rtc_sx1) return 0;
    uint32_t *o = (uint32_t *)out;
    for (int32_t y = rtc_sy1; y <= rtc_sy2; ++y) for (int32_t x = rtc_sx1; x <= rtc_sx2; ++x) if (rtc_spots[(size_t)y * rtc_l.w + x] && x >= rtc_ox && y >= rtc_oy && x - rtc_ox < w && y - rtc_oy < h) o[(size_t)(y - rtc_oy) * w + x - rtc_ox] = col;
    return 1;
}

// one piece of what goes: the place near it whose surroundings fit best is copied in, and the
// difference along the edge is spread smoothly over it
static void rtc_piece(std::vector<uint32_t> &s, std::vector<uint8_t> &gone, int32_t W, int32_t H, const std::vector<RtcXY> &ins, uint32_t *d) {
    int32_t x1 = W, y1 = H, x2 = -1, y2 = -1;
    for (const RtcXY &p : ins) { x1 = std::min(x1, p.x); y1 = std::min(y1, p.y); x2 = std::max(x2, p.x); y2 = std::max(y2, p.y); }
    std::vector<uint8_t> me((size_t)(x2 - x1 + 5) * (y2 - y1 + 5), 0);
    const int32_t mw = x2 - x1 + 5;
    for (const RtcXY &p : ins) me[(size_t)(p.y - y1 + 2) * mw + p.x - x1 + 2] = 1;
    std::vector<RtcXY> edge;
    for (int32_t y = std::max(0, y1 - 2); y <= std::min(H - 1, y2 + 2); ++y) for (int32_t x = std::max(0, x1 - 2); x <= std::min(W - 1, x2 + 2); ++x) {
        if (gone[(size_t)y * W + x]) continue;
        bool k = false;
        for (int32_t b = -2; b < 3 && !k; ++b) for (int32_t a = -2; a < 3 && !k; ++a) { const int32_t i = x + a - x1 + 2, j = y + b - y1 + 2; if (i >= 0 && j >= 0 && i < mw && j < y2 - y1 + 5 && me[(size_t)j * mw + i]) k = true; }
        if (k) edge.push_back({x, y});
    }
    if (edge.empty()) return; // (nothing known beside it: another piece comes first)
    auto fits = [&](int32_t ax, int32_t ay) { // only from px that stay
        if (x1 + ax < 0 || y1 + ay < 0 || x2 + ax >= W || y2 + ay >= H) return false;
        for (size_t i = 0; i < ins.size(); i += ins.size() > 64 ? 3 : 1) if (gone[(size_t)(ins[i].y + ay) * W + ins[i].x + ax]) return false;
        return true;
    };
    auto cost = [&](int32_t ax, int32_t ay, double lim) {
        double c = 0; int32_t n = 0;
        for (size_t i = 0; i < edge.size(); i += edge.size() > 120 ? 2 : 1) {
            const int32_t u = edge[i].x + ax, v = edge[i].y + ay;
            if (u < 0 || v < 0 || u >= W || v >= H || gone[(size_t)v * W + u]) { c += 6000; ++n; continue; }
            const uint32_t p = s[(size_t)edge[i].y * W + edge[i].x], q = s[(size_t)v * W + u];
            const double r = rtc_r(p) - rtc_r(q), g = rtc_g(p) - rtc_g(q), b = rtc_b(p) - rtc_b(q), a = rtc_a(p) - rtc_a(q);
            c += r * r + g * g + b * b + a * a; ++n;
            if (c > lim * edge.size()) return 1e18;
        }
        if (!n) return 1e18;
        c /= n;
        if (c >= lim) return c;
        double o = 0; int32_t k = 0; // what is in it and looks like nothing round the hole: another thing would be copied in
        const size_t si = std::max<size_t>(1, ins.size() / 90), se = std::max<size_t>(1, edge.size() / 24);
        for (size_t i = 0; i < ins.size(); i += si, ++k) {
            const uint32_t q = s[(size_t)(ins[i].y + ay) * W + ins[i].x + ax];
            double m = 1e18;
            for (size_t j = 0; j < edge.size() && m > 0; j += se) {
                const uint32_t p = s[(size_t)edge[j].y * W + edge[j].x];
                const double r = rtc_r(p) - rtc_r(q), g = rtc_g(p) - rtc_g(q), b = rtc_b(p) - rtc_b(q), a = rtc_a(p) - rtc_a(q);
                m = std::min(m, r * r + g * g + b * b + a * a);
            }
            o += m;
        }
        return c + o / k;
    };
    double best = 1e17; int32_t bx = 0, by = 0; bool have = false;
    const int32_t span = std::max(x2 - x1, y2 - y1) + 1, reach = std::max(12, (int32_t)(span * 2.5));
    for (int32_t t = 0; t < 1400; ++t) {
        const int32_t away = t < 1000 ? reach : reach * 4;
        const int32_t ax = (int32_t)std::lround((rtc_hash(t, x1, 11) * 2 - 1) * away), ay = (int32_t)std::lround((rtc_hash(t, y1, 12) * 2 - 1) * away);
        if ((ax == 0 && ay == 0) || !fits(ax, ay)) continue;
        const double c = cost(ax, ay, best);
        if (c < best) { best = c; bx = ax; by = ay; have = true; }
    }
    if (have) for (int32_t r = 0; r < 12; ++r) { // and a px or two from the best one
        bool better = false;
        const int32_t ox = bx, oy = by;
        for (int32_t b = -1; b < 2; ++b) for (int32_t a = -1; a < 2; ++a) if (a || b) { if (!fits(ox + a, oy + b)) continue; const double c = cost(ox + a, oy + b, best); if (c < best) { best = c; bx = ox + a; by = oy + b; better = true; } }
        if (!better) break;
    }
    struct Dif { float x, y, r, g, b; };
    std::vector<Dif> dif;
    const size_t step = std::max<size_t>(1, edge.size() / 80);
    for (size_t i = 0; i < edge.size(); i += step) {
        const uint32_t p = s[(size_t)edge[i].y * W + edge[i].x];
        if (!rtc_a(p)) continue; // (a clear px has no color to go by)
        Dif f = {(float)edge[i].x, (float)edge[i].y, (float)rtc_r(p), (float)rtc_g(p), (float)rtc_b(p)};
        if (have) {
            const int32_t u = edge[i].x + bx, v = edge[i].y + by;
            if (u < 0 || v < 0 || u >= W || v >= H || gone[(size_t)v * W + u] || !rtc_a(s[(size_t)v * W + u])) continue;
            const uint32_t q = s[(size_t)v * W + u]; f.r -= rtc_r(q); f.g -= rtc_g(q); f.b -= rtc_b(q);
        }
        dif.push_back(f);
    }
    std::vector<uint32_t> o(ins.size());
    for (size_t i = 0; i < ins.size(); ++i) {
        float w = 0, r = 0, g = 0, b = 0;
        for (const Dif &e : dif) { const float q = (e.x - ins[i].x) * (e.x - ins[i].x) + (e.y - ins[i].y) * (e.y - ins[i].y) + 0.5f, k = 1 / (q * std::sqrt(q)); w += k; r += e.r * k; g += e.g * k; b += e.b * k; }
        if (w > 0) { r /= w; g /= w; b /= w; }
        const uint32_t q = have ? s[(size_t)(ins[i].y + by) * W + ins[i].x + bx] : 0xFF000000u;
        o[i] = !rtc_a(q) ? 0 : rtc_px((float)rtc_a(q), rtc_r(q) + r, rtc_g(q) + g, rtc_b(q) + b);
    }
    for (size_t i = 0; i < ins.size(); ++i) {
        const size_t z = (size_t)ins[i].y * W + ins[i].x;
        s[z] = o[i]; gone[z] = 0;
        uint32_t c = o[i];
        if (!rtc_sel.empty() && rtc_sel[z] < 255) { const float v = rtc_sel[z] / 255.0f; const RtcF p = rtc_f(d[z]), t = rtc_f(c); c = rtc_u({p.a + (t.a - p.a) * v, p.r + (t.r - p.r) * v, p.g + (t.g - p.g) * v, p.b + (t.b - p.b) * v}); }
        d[z] = rtc_out(c, d[z]);
    }
}
// take out all that was marked; how many px. Big ones go in pieces, from the outside in.
extern "C" int32_t rtc_heal() {
    if (!rtc_l.p || rtc_spots.empty() || rtc_sx2 < rtc_sx1) return 0;
    const int32_t W = rtc_l.w, H = rtc_l.h;
    std::vector<uint32_t> s = rtc_src.empty() ? rtc_base : rtc_src;
    std::vector<uint8_t> gone = rtc_spots;
    int32_t total = 0;
    // pieces: what hangs together; a big one in squares
    std::vector<uint8_t> seen((size_t)W * H, 0);
    std::vector<std::vector<RtcXY>> pcs;
    for (int32_t y = rtc_sy1; y <= rtc_sy2; ++y) for (int32_t x = rtc_sx1; x <= rtc_sx2; ++x) {
        if (!gone[(size_t)y * W + x] || seen[(size_t)y * W + x]) continue;
        std::vector<RtcXY> q; q.push_back({x, y}); seen[(size_t)y * W + x] = 1;
        int32_t x1 = x, y1 = y, x2 = x, y2 = y;
        for (size_t i = 0; i < q.size(); ++i) {
            const RtcXY p = q[i];
            x1 = std::min(x1, p.x); y1 = std::min(y1, p.y); x2 = std::max(x2, p.x); y2 = std::max(y2, p.y);
            for (int32_t b = -1; b < 2; ++b) for (int32_t a = -1; a < 2; ++a) {
                const int32_t u = p.x + a, v = p.y + b;
                if (u < 0 || v < 0 || u >= W || v >= H || !gone[(size_t)v * W + u] || seen[(size_t)v * W + u]) continue;
                seen[(size_t)v * W + u] = 1; q.push_back({u, v});
            }
        }
        total += (int32_t)q.size();
        const int32_t big = std::max(x2 - x1, y2 - y1) + 1;
        if (big <= 48) { pcs.push_back(q); continue; }
        const int32_t n = 24, nx = (x2 - x1) / n + 1;
        std::vector<std::vector<RtcXY>> cells((size_t)nx * ((y2 - y1) / n + 1));
        for (const RtcXY &p : q) cells[(size_t)((p.y - y1) / n) * nx + (p.x - x1) / n].push_back(p);
        for (auto &c : cells) if (!c.empty()) pcs.push_back(c);
    }
    std::vector<uint8_t> did(pcs.size(), 0);
    std::vector<double> known(pcs.size(), -2); // (counted again only where something beside it was filled)
    std::vector<int32_t> own((size_t)W * H, -1);
    for (size_t i = 0; i < pcs.size(); ++i) for (const RtcXY &p : pcs[i]) own[(size_t)p.y * W + p.x] = (int32_t)i;
    for (size_t k = 0; k < pcs.size(); ++k) { // the piece with the most known px beside it is next
        size_t pick = pcs.size(); double most = -1;
        for (size_t i = 0; i < pcs.size(); ++i) if (!did[i]) {
            if (known[i] < -1) {
                int32_t c = 0;
                for (const RtcXY &p : pcs[i]) for (int32_t b = -1; b < 2; ++b) for (int32_t a = -1; a < 2; ++a) { const int32_t u = p.x + a, v = p.y + b; if (u >= 0 && v >= 0 && u < W && v < H && !gone[(size_t)v * W + u]) ++c; }
                known[i] = c / std::sqrt((double)pcs[i].size());
            }
            if (known[i] > most) { most = known[i]; pick = i; }
        }
        did[pick] = 1; rtc_piece(s, gone, W, H, pcs[pick], rtc_l.p);
        for (const RtcXY &p : pcs[pick]) for (int32_t b = -1; b < 2; ++b) for (int32_t a = -1; a < 2; ++a) { const int32_t u = p.x + a, v = p.y + b; if (u >= 0 && v >= 0 && u < W && v < H && own[(size_t)v * W + u] >= 0) known[own[(size_t)v * W + u]] = -2; }
    }
    rtc_bx1 = std::min(rtc_bx1, rtc_sx1); rtc_by1 = std::min(rtc_by1, rtc_sy1); rtc_bx2 = std::max(rtc_bx2, rtc_sx2); rtc_by2 = std::max(rtc_by2, rtc_sy2);
    rtc_spots.clear();
    return total;
}
#endif
