// sixel.h - DEC sixel pictures, in and out (DCS P1;P2;P3 q ... ST), for terminals that show them.
// TOOLS/SIXEL (SXL_) feeds it; DEV/vector/unit.cpp tests it.
//   out  raster attributes, RGB registers in percent, a band of 6 rows per colour, runs. A picture
//        with more colours than registers is reduced to them (median cut), dithered or not
//   in   raster attributes (a pixel twice as high as wide too), RGB and HLS registers, runs, a
//        picture in the middle of other terminal output
#ifndef DRAW_SIXEL_H
#define DRAW_SIXEL_H
#include <algorithm>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstring>
#include <string>
#include <unordered_map>
#include <vector>

namespace sxl {
struct Pic { int w, h; std::vector<uint32_t> px; };
inline Pic &pic() { static Pic p; return p; }
inline std::string &out() { static std::string s; return s; }
inline int pc(int v) { return (v * 100 + 127) / 255; }
struct Box { std::vector<std::pair<uint32_t, int> > c; int64_t n; int chan, spread; void measure() { int lo[3] = {255, 255, 255}, hi[3] = {0, 0, 0}; n = 0; for (auto &q : c) { n += q.second; for (int k = 0; k < 3; k++) { int v = q.first >> (16 - 8 * k) & 255; lo[k] = std::min(lo[k], v); hi[k] = std::max(hi[k], v); } } chan = spread = 0; static const int weight[3] = {3, 4, 2}; for (int k = 0; k < 3; k++) if ((hi[k] - lo[k]) * weight[k] > spread) { spread = (hi[k] - lo[k]) * weight[k]; chan = k; } } };
inline std::vector<uint32_t> reduce(const std::unordered_map<uint32_t, int> &count, size_t most) {
    std::vector<Box> b(1); for (auto &q : count) b[0].c.push_back(q); std::sort(b[0].c.begin(), b[0].c.end()); b[0].measure();
    while (b.size() < most) {
        size_t at = 0; double best = 0; for (size_t i = 0; i < b.size(); i++) if (b[i].c.size() > 1 && b[i].spread * std::sqrt((double)b[i].n) > best) { best = b[i].spread * std::sqrt((double)b[i].n); at = i; }
        if (best <= 0) break;
        Box &q = b[at]; int s = 16 - 8 * q.chan; std::stable_sort(q.c.begin(), q.c.end(), [s](const std::pair<uint32_t, int> &x, const std::pair<uint32_t, int> &y) { return (x.first >> s & 255) < (y.first >> s & 255); });
        int64_t half = 0; size_t k = 0; while (k + 1 < q.c.size() && half + q.c[k].second <= q.n / 2) half += q.c[k++].second; k = std::max<size_t>(1, k);
        Box r; r.c.assign(q.c.begin() + (long)k, q.c.end()); q.c.resize(k); q.measure(); r.measure(); b.push_back(r);
    }
    std::vector<uint32_t> o; for (Box &q : b) { double v[3] = {0, 0, 0}; for (auto &x : q.c) for (int k = 0; k < 3; k++) v[k] += (double)(x.first >> (16 - 8 * k) & 255) * x.second; uint32_t c = 0; for (double x : v) c = c << 8 | (uint32_t)(x / (double)q.n + .5); o.push_back(c); } return o;
}
inline uint32_t hls(int h, int l, int s) { // (0 is blue, 120 red, 240 green)
    double L = l / 100., S = s / 100., C = (1 - std::fabs(2 * L - 1)) * S, H = ((h + 240) % 360) / 60., X = C * (1 - std::fabs(std::fmod(H, 2) - 1)), m = L - C / 2, r = 0, g = 0, b = 0;
    if (H < 1) { r = C; g = X; } else if (H < 2) { r = X; g = C; } else if (H < 3) { g = C; b = X; } else if (H < 4) { g = X; b = C; } else if (H < 5) { r = X; b = C; } else { r = C; b = X; }
    auto v = [&](double q) { return (uint32_t)std::max(0., std::min(255., (q + m) * 255 + .5)); }; return 0xFF000000u | v(r) << 16 | v(g) << 8 | v(b);
}
} // namespace sxl

// Picture src as sixel, each pixel scale x scale: at most colours registers (2 - 256), dith % dither when there are
// more; clear 1 = see-through pixels stay as the terminal is, 0 = they are backdrop. Its length (then sxl_text).
inline int32_t sxl_encode(uintptr_t src, int32_t w, int32_t h, int32_t colours, int32_t dith, int32_t clear, uint32_t backdrop, int32_t scale) {
    using namespace sxl; const uint32_t *p = (const uint32_t *)src; std::string &o = out(); o.clear(); if (w < 1 || h < 1) return 0;
    colours = std::max(2, std::min(256, colours)); scale = std::max(1, scale); std::vector<uint32_t> q((size_t)w * h); std::vector<short> ix(q.size()); std::unordered_map<uint32_t, int> count;
    for (size_t i = 0; i < q.size(); i++) {
        uint32_t c = p[i], a = c >> 24; if (a < 128 && clear) { q[i] = 0; continue; }
        if (a < 255 && !clear) { uint32_t v = 0; for (int k = 16; k >= 0; k -= 8) v = v << 8 | ((c >> k & 255) * a + (backdrop >> k & 255) * (255 - a) + 127) / 255; c = v; }
        q[i] = 0xFF000000u | c; count[c & 0xFFFFFF]++;
    }
    std::vector<uint32_t> pal; bool more = count.size() > (size_t)colours;
    if (more) pal = reduce(count, (size_t)colours); else { for (auto &c : count) pal.push_back(c.first); std::sort(pal.begin(), pal.end()); }
    std::unordered_map<uint32_t, int> known; auto near_ = [&](uint32_t c) { auto f = known.find(c); if (f != known.end()) return f->second; int at = 0; int64_t best = INT64_MAX; for (size_t i = 0; i < pal.size(); i++) { int64_t e = 0; static const int weight[3] = {2, 4, 3}; for (int k = 0; k < 3; k++) { int64_t d = (int64_t)(pal[i] >> 8 * k & 255) - (int64_t)(c >> 8 * k & 255); e += d * d * weight[k]; } if (e < best) { best = e; at = (int)i; } } known[c] = at; return at; };
    std::vector<float> err((size_t)(w + 2) * 2 * 3, 0.f);
    for (int y = 0; y < h; y++) {
        float *e0 = &err[(size_t)(y & 1) * (w + 2) * 3], *e1 = &err[(size_t)(~y & 1) * (w + 2) * 3]; std::fill(e1, e1 + (w + 2) * 3, 0.f);
        for (int x = 0; x < w; x++) {
            size_t i = (size_t)y * w + x; if (!(q[i] >> 24)) { ix[i] = -1; continue; } uint32_t c = q[i] & 0xFFFFFF; float v[3];
            if (more && dith) { uint32_t t = 0; for (int k = 0; k < 3; k++) { v[k] = (float)(c >> (16 - 8 * k) & 255) + e0[(x + 1) * 3 + k]; v[k] = std::max(0.f, std::min(255.f, v[k])); t = t << 8 | (uint32_t)(v[k] + .5f); } c = t; }
            ix[i] = (short)near_(c); if (!more || !dith) continue;
            for (int k = 0; k < 3; k++) { float d = (v[k] - (float)(pal[(size_t)ix[i]] >> (16 - 8 * k) & 255)) * (float)dith / 100.f; e0[(x + 2) * 3 + k] += d * 7 / 16; e1[x * 3 + k] += d * 3 / 16; e1[(x + 1) * 3 + k] += d * 5 / 16; e1[(x + 2) * 3 + k] += d / 16; }
        }
    }
    char b[64]; int W = w * scale, H = h * scale; snprintf(b, sizeof b, "\x1bP0;%d;0q\"1;1;%d;%d", clear ? 1 : 0, W, H); o = b;
    for (size_t i = 0; i < pal.size(); i++) { snprintf(b, sizeof b, "#%d;2;%d;%d;%d", (int)i, pc(pal[i] >> 16 & 255), pc(pal[i] >> 8 & 255), pc(pal[i] & 255)); o += b; }
    std::vector<unsigned char> row((size_t)W); std::vector<char> here(pal.size());
    for (int y = 0; y < H; y += 6) {
        std::fill(here.begin(), here.end(), 0); for (int j = y; j < std::min(H, y + 6); j++) for (int x = 0; x < w; x++) { int v = ix[(size_t)(j / scale) * w + x]; if (v >= 0) here[(size_t)v] = 1; }
        bool first = true; for (size_t c = 0; c < pal.size(); c++) if (here[c]) {
            int end = 0; for (int x = 0; x < W; x++) { int v = 0; for (int j = 0; j < 6 && y + j < H; j++) if (ix[(size_t)((y + j) / scale) * w + x / scale] == (int)c) v |= 1 << j; row[(size_t)x] = (unsigned char)(63 + v); if (v) end = x + 1; }
            if (!first) o += '$'; first = false; o += '#'; o += std::to_string(c);
            for (int x = 0; x < end;) { int n = 1; while (x + n < end && row[(size_t)(x + n)] == row[(size_t)x]) n++; if (n > 3) { o += '!'; o += std::to_string(n); o += (char)row[(size_t)x]; } else o.append((size_t)n, (char)row[(size_t)x]); x += n; }
        }
        if (y + 6 < H) o += '-';
    }
    o += "\x1b\\"; return (int32_t)o.size();
}
inline void sxl_text(char *dst) { memcpy(dst, sxl::out().data(), sxl::out().size()); }
// The first sixel picture in t: 1 = there is one (its size sxl_w / sxl_h, then sxl_image).
inline int32_t sxl_decode(const char *t, int32_t len) {
    using namespace sxl; Pic &p = pic(); p.w = p.h = 0; p.px.clear(); std::string s(t, (size_t)len); size_t i = 0; int P[3] = {0, 0, 0}; bool ok = false;
    for (; i < s.size() && !ok; i++) { // ESC P or 0x90, numbers, q
        size_t k; if (s[i] == 27 && i + 1 < s.size() && s[i + 1] == 'P') k = i + 2; else if ((unsigned char)s[i] == 0x90) k = i + 1; else continue;
        int n = 0; P[0] = P[1] = P[2] = 0; while (k < s.size() && ((s[k] >= '0' && s[k] <= '9') || s[k] == ';')) { if (s[k] == ';') n++; else if (n < 3) P[n] = std::min(9999, P[n] * 10 + s[k] - '0'); k++; }
        if (k < s.size() && s[k] == 'q') { ok = true; i = k; }
    }
    if (!ok) return 0;
    static const int vga[16][3] = {{0, 0, 0}, {20, 20, 80}, {80, 13, 13}, {20, 80, 20}, {80, 20, 80}, {20, 80, 80}, {80, 80, 20}, {53, 53, 53}, {26, 26, 26}, {33, 33, 60}, {60, 26, 26}, {33, 60, 33}, {60, 33, 60}, {33, 60, 60}, {60, 60, 33}, {80, 80, 80}};
    std::vector<uint32_t> reg(1024, 0xFFFFFFFFu); auto pct = [](int v) { return (uint32_t)(std::max(0, std::min(100, v)) * 255 + 50) / 100; }; for (int k = 0; k < 16; k++) reg[(size_t)k] = 0xFF000000u | pct(vga[k][0]) << 16 | pct(vga[k][1]) << 8 | pct(vga[k][2]);
    const int MOST = 16384; int x = 0, y = 0, cur = 0, wide = 0, high = 0, tall = 1, across = 1, cap = 0; std::vector<std::vector<uint32_t> > rows;
    auto num = [&](std::vector<int> &v) { v.assign(1, 0); while (i + 1 < s.size() && ((s[i + 1] >= '0' && s[i + 1] <= '9') || s[i + 1] == ';')) { i++; if (s[i] == ';') v.push_back(0); else v.back() = std::min(99999, v.back() * 10 + s[i] - '0'); } }; std::vector<int> v;
    auto put = [&](int bits, int n) {
        n = std::min(n, MOST - x); if (n <= 0 || y + 6 > MOST) return; cap = std::max(cap, x + n);
        if (bits) { if ((int)rows.size() < y + 6) rows.resize((size_t)y + 6); for (int j = 0; j < 6; j++) if (bits >> j & 1) { std::vector<uint32_t> &r = rows[(size_t)(y + j)]; if ((int)r.size() < x + n) r.resize((size_t)(x + n), 0); std::fill(r.begin() + x, r.begin() + x + n, reg[(size_t)cur]); high = std::max(high, y + j + 1); } }
        x += n;
    };
    for (; i < s.size(); i++) { // (after the q)
        unsigned char c = (unsigned char)s[i]; if (c == 27 || c == 0x9C || c == 24 || c == 26) break;
        if (c >= 63 && c <= 126) put(c - 63, 1);
        else if (c == '!') { num(v); if (i + 1 < s.size() && (unsigned char)s[i + 1] >= 63 && (unsigned char)s[i + 1] <= 126) { i++; put(s[i] - 63, std::max(1, v[0])); } }
        else if (c == '$') x = 0; else if (c == '-') { x = 0; y += 6; }
        else if (c == '#') { num(v); cur = v[0] & 1023; if (v.size() >= 5) reg[(size_t)cur] = v[1] == 1 ? hls(v[2], std::min(100, v[3]), std::min(100, v[4])) : 0xFF000000u | pct(v[2]) << 16 | pct(v[3]) << 8 | pct(v[4]); }
        else if (c == '"') { num(v); if (v.size() > 1 && v[0] > 0 && v[1] > 0) { tall = v[0]; across = v[1]; } if (v.size() > 3) { wide = std::min(MOST, v[2]); high = std::max(high, std::min(MOST, v[3])); } }
    }
    int W = std::max(wide, cap), H = high; if (W < 1 || H < 1) return 0;
    int m = std::max(1, std::min(8, (tall + across / 2) / across)); if ((int64_t)W * H * m > 200000000) return 0; // (pixels higher than wide)
    p.w = W; p.h = H * m; p.px.assign((size_t)p.w * p.h, P[1] == 1 ? 0u : reg[0]); for (int j = 0; j < p.h; j++) if ((size_t)(j / m) < rows.size()) { const std::vector<uint32_t> &r = rows[(size_t)(j / m)]; for (size_t k = 0; k < r.size(); k++) if (r[k]) p.px[(size_t)j * W + k] = r[k]; }
    return 1;
}
inline int32_t sxl_w() { return sxl::pic().w; }
inline int32_t sxl_h() { return sxl::pic().h; }
inline void sxl_image(uintptr_t dst) { memcpy((void *)dst, sxl::pic().px.data(), sxl::pic().px.size() * 4); }
#endif
