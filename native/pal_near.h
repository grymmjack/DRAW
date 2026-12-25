#ifndef GJ_PAL_NEAR_H
#define GJ_PAL_NEAR_H
// -----------------------------------------------------------------------------
// The two colours of a palette nearest to r, g, b (REMAP TO PALETTE,
// PALETTE_LOADER_remap_image%): the sum of the squared differences, each rounded to a
// whole number first; of equal ones the first. BASIC's checked array reads made a
// 256-colour palette on a big canvas take seconds a preview.
//   pal: n colours, three int32 each. gj_pal_near returns the nearest one's number,
//   gj_pal_second the next one's, gj_pal_dist(0 / 1) their distances (INT32_MAX = none).
// -----------------------------------------------------------------------------
//   gj_pal_look: the one that LOOKS nearest (CIEDE2000), for a colour that is taken as it
//   is. RGB distance sent a khaki (208,221,141) to a light gray though the palette had a
//   yellow. The dithers keep gj_pal_near: there the RGB average has to come out right.
//   DEV/pal/unit.cpp checks it against the published CIEDE2000 pairs.
// -----------------------------------------------------------------------------
#include <stdint.h>
#include <math.h>
#include <string.h>
#include <stdlib.h>
#include <algorithm>
#include <vector>
static int32_t gj_pal_sec = 0, gj_pal_d0 = INT32_MAX, gj_pal_d1 = INT32_MAX;
extern "C" int32_t gj_pal_near(float r, float g, float b, uintptr_t pal, int32_t n) {
    const int32_t *p = (const int32_t *)pal;
    int32_t best = 0, sec = 0, d0 = INT32_MAX, d1 = INT32_MAX;
    // exact colours (no error carried): no rounding needed
    int32_t ir = (int32_t)r, ig = (int32_t)g, ib = (int32_t)b;
    bool whole = (float)ir == r && (float)ig == g && (float)ib == b;
    for (int32_t i = 0; i < n; i++, p += 3) {
        int32_t dr, dg, db;
        if (whole) { dr = ir - p[0]; dg = ig - p[1]; db = ib - p[2]; }
        else { dr = (int32_t)lrintf(r - p[0]); dg = (int32_t)lrintf(g - p[1]); db = (int32_t)lrintf(b - p[2]); }
        int32_t d = dr * dr + dg * dg + db * db;
        if (d < d0) { d1 = d0; sec = best; d0 = d; best = i; }
        else if (d < d1) { d1 = d; sec = i; }
    }
    gj_pal_sec = sec; gj_pal_d0 = d0; gj_pal_d1 = d1;
    return best;
}
extern "C" int32_t gj_pal_second(void) { return gj_pal_sec; }
extern "C" int32_t gj_pal_dist(int32_t which) { return which ? gj_pal_d1 : gj_pal_d0; }

struct gj_pal_lab { double L, a, b, ok[3]; };
static double gj_pal_lin(int32_t c) {
    static double t[256];
    if (t[255] == 0) for (int32_t i = 0; i < 256; i++) { double v = i / 255.0; t[i] = v <= 0.04045 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4); }
    return t[c < 0 ? 0 : c > 255 ? 255 : c];
}
static double gj_pal_f(double t) { return t > 0.008856 ? cbrt(t) : 7.787 * t + 16.0 / 116.0; }
static gj_pal_lab gj_pal_tolab(int32_t ir, int32_t ig, int32_t ib) {
    gj_pal_lab o;
    double r = gj_pal_lin(ir), g = gj_pal_lin(ig), b = gj_pal_lin(ib);
    double x = gj_pal_f((0.4124564 * r + 0.3575761 * g + 0.1804375 * b) / 0.95047), y = gj_pal_f(0.2126729 * r + 0.7151522 * g + 0.0721750 * b),
           z = gj_pal_f((0.0193339 * r + 0.1191920 * g + 0.9503041 * b) / 1.08883);
    o.L = 116 * y - 16; o.a = 500 * (x - y); o.b = 200 * (y - z);
    double l = cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b), m = cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b),
           s = cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b);
    o.ok[0] = 0.7 * (0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s); // (lightness counts half: nearer to CIEDE2000)
    o.ok[1] = 1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s;
    o.ok[2] = 0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s;
    return o;
}
// CIEDE2000, squared
static double gj_pal_de(const gj_pal_lab &p, const gj_pal_lab &q) {
    const double R = 3.14159265358979323846 / 180, P7 = 6103515625.0; // 25^7
    double cm = (hypot(p.a, p.b) + hypot(q.a, q.b)) / 2, c7 = cm * cm * cm * cm * cm * cm * cm, g = 1.5 - 0.5 * sqrt(c7 / (c7 + P7));
    double a1 = p.a * g, a2 = q.a * g, c1 = hypot(a1, p.b), c2 = hypot(a2, q.b);
    double h1 = c1 == 0 ? 0 : atan2(p.b, a1) / R, h2 = c2 == 0 ? 0 : atan2(q.b, a2) / R;
    if (h1 < 0) h1 += 360;
    if (h2 < 0) h2 += 360;
    double dh = 0, h = h1 + h2;
    if (c1 * c2 != 0) {
        dh = h2 - h1;
        if (dh > 180) dh -= 360; else if (dh < -180) dh += 360;
        h = fabs(h1 - h2) <= 180 ? h / 2 : h < 360 ? (h + 360) / 2 : (h - 360) / 2;
    }
    double dL = q.L - p.L, dC = c2 - c1, dH = 2 * sqrt(c1 * c2) * sin(dh / 2 * R), L = (p.L + q.L) / 2 - 50, C = (c1 + c2) / 2;
    double T = 1 - 0.17 * cos((h - 30) * R) + 0.24 * cos(2 * h * R) + 0.32 * cos((3 * h + 6) * R) - 0.20 * cos((4 * h - 63) * R);
    double e = (h - 275) / 25, C7 = C * C * C * C * C * C * C, RT = -sin(60 * exp(-e * e) * R) * 2 * sqrt(C7 / (C7 + P7));
    double x = dL / (1 + 0.015 * L * L / sqrt(20 + L * L)), y = dC / (1 + 0.045 * C), z = dH / (1 + 0.015 * C * T);
    return x * x + y * y + z * z + RT * y * z;
}
extern "C" int32_t gj_pal_look(int32_t r, int32_t g, int32_t b, uintptr_t pal, int32_t n) {
    static std::vector<int32_t> was;
    static std::vector<gj_pal_lab> lab;
    const int32_t *p = (const int32_t *)pal;
    if (n < 1) return 0;
    for (int32_t i = 0; i < n; i++) if (p[3 * i] == r && p[3 * i + 1] == g && p[3 * i + 2] == b) return i;
    if ((int32_t)was.size() != 3 * n || memcmp(was.data(), p, 12u * n) != 0) {
        was.assign(p, p + 3 * n); lab.resize(n);
        for (int32_t i = 0; i < n; i++) lab[i] = gj_pal_tolab(p[3 * i], p[3 * i + 1], p[3 * i + 2]);
    }
    gj_pal_lab c = gj_pal_tolab(r, g, b);
    // the 8 nearest by a quick measure (OKLab), then the exact one among them
    const int32_t K = 8;
    int32_t at[K], k = 0;
    double d[K];
    for (int32_t i = 0; i < n; i++) {
        double x = lab[i].ok[0] - c.ok[0], y = lab[i].ok[1] - c.ok[1], z = lab[i].ok[2] - c.ok[2], q = x * x + y * y + z * z;
        if (k == K && q >= d[K - 1]) continue;
        int32_t j = k < K ? k++ : K - 1;
        for (; j > 0 && d[j - 1] > q; j--) { d[j] = d[j - 1]; at[j] = at[j - 1]; }
        d[j] = q; at[j] = i;
    }
    int32_t best = at[0];
    double bd = 1e300;
    for (int32_t j = 0; j < k; j++) {
        double q = gj_pal_de(c, lab[at[j]]);
        if (q < bd || (q == bd && at[j] < best)) { bd = q; best = at[j]; }
    }
    return best;
}

// -----------------------------------------------------------------------------
// The colours of a picture (n pixels, 0xAARRGGBB; see-through ones left out), the most used
// first (of equal ones the smaller number): at most `most` into col / cnt. Returns how many
// that are; gj_pal_seen(0) = the different ones in all, gj_pal_seen(1) = the pixels.
static int32_t gj_pal_all = 0, gj_pal_px = 0;
extern "C" int32_t gj_pal_count(uintptr_t img, int32_t n, uintptr_t col, uintptr_t cnt, int32_t most) {
    const uint32_t *p = (const uint32_t *)img;
    int32_t *oc = (int32_t *)col, *on = (int32_t *)cnt;
    gj_pal_all = gj_pal_px = 0;
    uint32_t *h = (uint32_t *)calloc(1u << 24, 4);
    if (!h) return 0;
    std::vector<uint32_t> all;
    for (int32_t i = 0; i < n; i++) if (p[i] >> 24) { gj_pal_px++; if (h[p[i] & 0xFFFFFF]++ == 0) all.push_back(p[i] & 0xFFFFFF); }
    gj_pal_all = (int32_t)all.size();
    int32_t k = gj_pal_all < most ? gj_pal_all : most;
    std::partial_sort(all.begin(), all.begin() + k, all.end(), [h](uint32_t a, uint32_t b) { return h[a] != h[b] ? h[a] > h[b] : a < b; });
    for (int32_t i = 0; i < k; i++) { oc[i] = (int32_t)all[i]; on[i] = (int32_t)h[all[i]]; }
    free(h);
    return k;
}
extern "C" int32_t gj_pal_seen(int32_t which) { return which ? gj_pal_px : gj_pal_all; }
// Picture img darkened to a quarter wherever src (the same size) has not colour c.
extern "C" void gj_pal_lit(uintptr_t img, uintptr_t src, int32_t n, int32_t c) {
    uint32_t *d = (uint32_t *)img;
    const uint32_t *p = (const uint32_t *)src;
    for (int32_t i = 0; i < n; i++) if ((p[i] & 0xFFFFFF) != (uint32_t)c || p[i] >> 24 == 0) d[i] = (d[i] & 0xFF000000u) | ((d[i] >> 2) & 0x3F3F3Fu);
}
#endif
