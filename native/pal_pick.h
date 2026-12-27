#ifndef GJ_PAL_PICK_H
#define GJ_PAL_PICK_H
// -----------------------------------------------------------------------------
// The palette that stands for a picture best (CREATE PALETTE FROM IMAGE, GUI/PALETTE-LOADER).
//   gj_pp_sample: the picture made smaller (down: the mean of down x down pixels), then cut into
//     squares (rect: the mean of rect x rect of those). Each square is one sample. 1 = not done.
//     Returns how many different colors that leaves; see-through pixels count for nothing.
//   gj_pp_pick: at most n of them. No more there than n: all, from the top left on. Else groups
//     of colors that look alike (k-means in OKLab, started far apart so that small bright areas
//     get one too), of each group the real color nearest its middle; grays first, then by hue,
//     dark to light. The same picture always gives the same palette.
// Unit: DEV/pal-pick/unit.cpp. _OFFSET args arrive as intptr_t. Pixels are QB64's 0xAARRGGBB.
// -----------------------------------------------------------------------------
#include <cstdint>
#include <cmath>
#include <cstring>
#include <vector>
#include <algorithm>
#pragma GCC push_options
#pragma GCC optimize ("O3")
namespace gjpp {
struct Col { uint32_t c; uint32_t n; }; // a color, how many samples
static std::vector<Col> cols;           // the different colors, in reading order
struct Lab { float L, a, b; };
static Lab lab(uint32_t c) {
    static float t[256];
    if (t[255] == 0) for (int i = 0; i < 256; ++i) { double v = i / 255.0; t[i] = (float)(v <= 0.04045 ? v / 12.92 : std::pow((v + 0.055) / 1.055, 2.4)); }
    const float r = t[c >> 16 & 255], g = t[c >> 8 & 255], b = t[c & 255];
    const float l = std::cbrt(0.4122214708f * r + 0.5363325363f * g + 0.0514459929f * b), m = std::cbrt(0.2119034982f * r + 0.6806995451f * g + 0.1073969566f * b),
                s = std::cbrt(0.0883024619f * r + 0.2817188376f * g + 0.6299787005f * b);
    return {0.2104542553f * l + 0.7936177850f * m - 0.0040720468f * s, 1.9779984951f * l - 2.4285922050f * m + 0.4505937099f * s, 0.0259040371f * l + 0.7827717662f * m - 0.8086757660f * s};
}
static inline float dist(const Lab &a, const Lab &b) { const float x = a.L - b.L, y = a.a - b.a, z = a.b - b.b; return x * x + y * y + z * z; }
// the mean of every k x k square; the ones at the right and bottom may be smaller
static void squares(std::vector<uint32_t> &p, const uint32_t *s, int w, int h, int k, int &ow, int &oh) {
    ow = (w + k - 1) / k; oh = (h + k - 1) / k;
    std::vector<uint32_t> o((size_t)ow * oh);
    std::vector<uint64_t> a((size_t)ow * 5);
    for (int by = 0; by < oh; ++by) {
        std::fill(a.begin(), a.end(), 0);
        for (int y = by * k; y < std::min(h, by * k + k); ++y) {
            const uint32_t *r = s + (size_t)y * w;
            for (int bx = 0, x = 0; bx < ow; ++bx) {
                uint64_t *q = &a[(size_t)bx * 5];
                for (const int e = std::min(w, x + k); x < e; ++x) {
                    const uint32_t c = r[x], al = c >> 24;
                    q[0] += (c >> 16 & 255) * al; q[1] += (c >> 8 & 255) * al; q[2] += (c & 255) * al; q[3] += al; q[4]++;
                }
            }
        }
        for (int bx = 0; bx < ow; ++bx) {
            const uint64_t *q = &a[(size_t)bx * 5]; uint32_t c = 0;
            if (q[3] * 2 >= q[4] * 255 || (q[3] > 0 && q[4] == 1)) { const uint64_t n = q[3], f = n / 2; // (at least half of it is there)
                c = (uint32_t)((q[0] + f) / n << 16 | (q[1] + f) / n << 8 | (q[2] + f) / n) | (uint32_t)std::max<uint64_t>(1, q[3] / q[4]) << 24; }
            o[(size_t)by * ow + bx] = c;
        }
    }
    p.swap(o);
}
}
extern "C" int32_t gj_pp_sample(intptr_t img, int32_t w, int32_t h, int32_t down, int32_t rect) {
    using namespace gjpp;
    cols.clear();
    if (!img || w < 1 || h < 1) return 0;
    const uint32_t *s = (const uint32_t *)img; std::vector<uint32_t> p; int ow = w, oh = h;
    if (down > 1) { squares(p, s, w, h, down, ow, oh); s = p.data(); }
    if (rect > 1) { squares(p, s, ow, oh, rect, ow, oh); s = p.data(); }
    std::vector<int32_t> t(4096, -1); size_t mask = 4095; int32_t was = -1; uint32_t wc = 0;
    for (size_t i = 0, n = (size_t)ow * oh; i < n; ++i) {
        if (!(s[i] >> 24)) continue;
        const uint32_t c = s[i] & 0xFFFFFF;
        if (was >= 0 && c == wc) { cols[was].n++; continue; }
        size_t k = (c * 2654435761u >> 8) & mask;
        while (t[k] >= 0 && cols[t[k]].c != c) k = (k + 1) & mask;
        if (t[k] < 0) {
            t[k] = (int32_t)cols.size(); cols.push_back({c, 1});
            if (cols.size() * 2 > mask) { // bigger
                mask = mask * 4 + 3; t.assign(mask + 1, -1);
                for (size_t j = 0; j < cols.size(); ++j) { size_t q = (cols[j].c * 2654435761u >> 8) & mask; while (t[q] >= 0) q = (q + 1) & mask; t[q] = (int32_t)j; }
                was = (int32_t)cols.size() - 1; wc = c; continue;
            }
        } else cols[t[k]].n++;
        was = t[k]; wc = c;
    }
    return (int32_t)cols.size();
}
extern "C" int32_t gj_pp_pick(int32_t n, intptr_t out) {
    using namespace gjpp;
    uint32_t *o = (uint32_t *)out;
    if (n < 1 || !o) return 0;
    if ((size_t)n >= cols.size()) { for (size_t i = 0; i < cols.size(); ++i) o[i] = cols[i].c | 0xFF000000u; return (int32_t)cols.size(); }
    // very many: those that share 5 bits a channel stand as one
    std::vector<Lab> p; std::vector<float> wt; std::vector<int32_t> of(cols.size());
    if (cols.size() > 16384) {
        std::vector<int32_t> bin(32768, -1); std::vector<double> sum;
        for (size_t i = 0; i < cols.size(); ++i) {
            const uint32_t c = cols[i].c, k = (c >> 19 & 31) << 10 | (c >> 11 & 31) << 5 | (c >> 3 & 31);
            if (bin[k] < 0) { bin[k] = (int32_t)(sum.size() / 4); sum.resize(sum.size() + 4, 0); }
            const Lab l = lab(c); double *q = &sum[(size_t)bin[k] * 4]; const double v = cols[i].n;
            q[0] += l.L * v; q[1] += l.a * v; q[2] += l.b * v; q[3] += v; of[i] = bin[k];
        }
        for (size_t i = 0; i < sum.size(); i += 4) { p.push_back({(float)(sum[i] / sum[i + 3]), (float)(sum[i + 1] / sum[i + 3]), (float)(sum[i + 2] / sum[i + 3])}); wt.push_back((float)std::sqrt(sum[i + 3])); }
    } else for (size_t i = 0; i < cols.size(); ++i) { p.push_back(lab(cols[i].c)); wt.push_back(std::sqrt((float)cols[i].n)); of[i] = (int32_t)i; } // (the root: a big area has its say, a small one is not drowned)
    const size_t m = p.size(); const size_t k = std::min((size_t)n, m);
    std::vector<Lab> ce; std::vector<float> d(m, 1e9f); std::vector<int32_t> g(m, 0);
    size_t at = 0; for (size_t i = 1; i < m; ++i) if (wt[i] > wt[at]) at = i;
    while (ce.size() < k) { // the next one: far from all there are, and not a stray pixel if it can be helped
        ce.push_back(p[at]); float most = -1; size_t next = 0;
        for (size_t i = 0; i < m; ++i) { const float e = dist(p[i], ce.back()); if (e < d[i]) { d[i] = e; g[i] = (int32_t)ce.size() - 1; } const float v = d[i] * wt[i]; if (v > most) { most = v; next = i; } }
        at = next;
    }
    for (int it = 0; it < 12; ++it) {
        std::vector<double> s(k * 4, 0);
        for (size_t i = 0; i < m; ++i) { double *q = &s[(size_t)g[i] * 4]; q[0] += p[i].L * wt[i]; q[1] += p[i].a * wt[i]; q[2] += p[i].b * wt[i]; q[3] += wt[i]; }
        for (size_t j = 0; j < k; ++j) if (s[j * 4 + 3] > 0) ce[j] = {(float)(s[j * 4] / s[j * 4 + 3]), (float)(s[j * 4 + 1] / s[j * 4 + 3]), (float)(s[j * 4 + 2] / s[j * 4 + 3])};
        bool ch = false;
        for (size_t i = 0; i < m; ++i) { float b = 1e9f; int32_t w = 0; for (size_t j = 0; j < k; ++j) { const float e = dist(p[i], ce[j]); if (e < b) { b = e; w = (int32_t)j; } } if (w != g[i]) { g[i] = w; ch = true; } }
        if (!ch) break;
    }
    // a color of the picture itself for each
    std::vector<int32_t> r(k, -1); std::vector<float> rd(k, 1e9f);
    for (size_t i = 0; i < cols.size(); ++i) { const int32_t j = g[of[i]]; const float e = dist(lab(cols[i].c), ce[j]); if (e < rd[j]) { rd[j] = e; r[j] = (int32_t)i; } }
    struct Key { int h; float L; uint32_t c; }; std::vector<Key> v;
    for (size_t j = 0; j < k; ++j) if (r[j] >= 0) {
        const Lab l = lab(cols[r[j]].c); const float ch = std::sqrt(l.a * l.a + l.b * l.b); int h = 0;
        if (ch > 0.025f) { float a = std::atan2(l.b, l.a) * 57.29578f; a = a < 0 ? a + 360 : a; h = 1 + ((int)((a + 5) / 30)) % 12; }
        v.push_back({h, l.L, cols[r[j]].c});
    }
    std::sort(v.begin(), v.end(), [](const Key &a, const Key &b) { return a.h != b.h ? a.h < b.h : a.L != b.L ? a.L < b.L : a.c < b.c; });
    for (size_t i = 0; i < v.size(); ++i) o[i] = v[i].c | 0xFF000000u;
    return (int32_t)v.size();
}
#pragma GCC pop_options
#endif
