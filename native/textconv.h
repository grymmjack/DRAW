#ifndef GJ_TEXTCONV_H
#define GJ_TEXTCONV_H
// -----------------------------------------------------------------------------
// Picture -> text art (R4-49, Rick 2026-12-08: "a ANSI converter, ASCII converter and
// PETSCII converter for DRAW though like ~/git/kaleidotron has - so then I could generate
// AI art, right click on the AI layer, convert to > ASCII, ANSI, PETSCII"). The matchers
// are ported from kaleidotron's src/thumb.rs (ansi_shade_grid, petscii_grid /
// petscii_cell_match, ascii_grid / ascii_ramp); TOOLS/TEXTCONV.BM is the DRAW side.
//
// The source is one 32-bit QB64 image (uint32 0xAARRGGBB a pixel), sw x sh. Each
// converter first box-shrinks (alpha weighted) it to the grid's pixels - cols * gw x
// rows * gh, one glyph cell = gw x gh - then picks, per cell, a character + colours.
//
// pal = uint32 0x..RRGGBB colours, palN of them (the layer's own palette: index = what the
// cell stores). glyphs = 256 glyphs * gh rows * gw bytes, non-zero = ink (TM_ATLAS_BITS).
// allowed = 256 bytes, non-zero = the glyph may be used (0 = all may).
// out = cols * rows int32, row-major: ch | fg << 8 | bg << 16, bit 24 = the cell is
// transparent in the source (nothing drawn).
// _OFFSET args arrive as intptr_t.
// -----------------------------------------------------------------------------
#include <cstdint>
#include <cstring>
#include <cmath>
#include <vector>
#include <algorithm>

#pragma GCC push_options
#pragma GCC optimize ("O3")

namespace gjtc {

struct RGBf { float r, g, b; };

static inline float d2(const RGBf &a, const RGBf &b) {
    const float dr = a.r - b.r, dg = a.g - b.g, db = a.b - b.b;
    return dr * dr + dg * dg + db * db;
}

// how differently two colours are TINTED, brightness removed (kaleidotron chroma_dist2)
static inline float chroma_d2(const RGBf &a, const RGBf &b) {
    const float la = (a.r + a.g + a.b) * (1.0f / 3.0f), lb = (b.r + b.g + b.b) * (1.0f / 3.0f);
    const float dr = (a.r - la) - (b.r - lb), dg = (a.g - la) - (b.g - lb), db = (a.b - la) - (b.b - lb);
    return dr * dr + dg * dg + db * db;
}

static inline int nearest(const RGBf &c, const std::vector<RGBf> &pf) {
    int best = 0;
    float bd = 3.4e38f;
    for (size_t i = 0; i < pf.size(); ++i) {
        const float d = d2(c, pf[i]);
        if (d < bd) { bd = d; best = (int)i; }
    }
    return best;
}

static std::vector<RGBf> pal_f(intptr_t pal, int32_t n) {
    std::vector<RGBf> v;
    const uint32_t *p = (const uint32_t *)pal;
    for (int32_t i = 0; i < n; ++i)
        v.push_back({(float)((p[i] >> 16) & 255), (float)((p[i] >> 8) & 255), (float)(p[i] & 255)});
    return v;
}

// median nearest-neighbour squared distance of the palette (kaleidotron palette_spacing)
static float spacing(const std::vector<RGBf> &pf) {
    if (pf.size() < 2) return 20000.0f;
    std::vector<float> nn;
    for (size_t i = 0; i < pf.size(); ++i) {
        float b = 3.4e38f;
        for (size_t j = 0; j < pf.size(); ++j) if (i != j) b = std::min(b, d2(pf[i], pf[j]));
        nn.push_back(b);
    }
    std::sort(nn.begin(), nn.end());
    return nn[nn.size() / 2];
}

// Alpha-weighted box shrink (or nearest grow) of the source to dw x dh. a = coverage 0..255.
struct Px { float r, g, b, a; };
static std::vector<Px> shrink(intptr_t src, int32_t sw, int32_t sh, int32_t dw, int32_t dh) {
    std::vector<Px> out((size_t)dw * dh, Px{0, 0, 0, 0});
    const uint32_t *s = (const uint32_t *)src;
    for (int32_t y = 0; y < dh; ++y) {
        const int32_t sy0 = (int32_t)((int64_t)y * sh / dh);
        const int32_t sy1 = std::min<int32_t>(sh, std::max<int32_t>(sy0 + 1, (int32_t)((int64_t)(y + 1) * sh / dh)));
        for (int32_t x = 0; x < dw; ++x) {
            const int32_t sx0 = (int32_t)((int64_t)x * sw / dw);
            const int32_t sx1 = std::min<int32_t>(sw, std::max<int32_t>(sx0 + 1, (int32_t)((int64_t)(x + 1) * sw / dw)));
            double sr = 0, sg = 0, sb = 0, sa = 0;
            int32_t n = 0;
            for (int32_t yy = sy0; yy < sy1; ++yy) {
                const uint32_t *row = s + (size_t)yy * sw;
                for (int32_t xx = sx0; xx < sx1; ++xx) {
                    const uint32_t p = row[xx];
                    const double a = (double)(p >> 24);
                    sr += ((p >> 16) & 255) * a; sg += ((p >> 8) & 255) * a; sb += (p & 255) * a;
                    sa += a; ++n;
                }
            }
            if (sa > 0 && n > 0)
                out[(size_t)y * dw + x] = Px{(float)(sr / sa), (float)(sg / sa), (float)(sb / sa), (float)(sa / n)};
        }
    }
    return out;
}

static inline bool ok_glyph(const uint8_t *allowed, int g) { return !allowed || allowed[g]; }

static inline int32_t cell(int ch, int fg, int bg, bool clear) {
    return (ch & 255) | ((fg & 255) << 8) | ((bg & 255) << 16) | (clear ? (1 << 24) : 0);
}

} // namespace gjtc

// -----------------------------------------------------------------------------
// ANSI: per cell the best fg / bg pair + shade glyph (space, light / medium / dark shade,
// full block) or half block (upper / lower / left / right). prm (float[8]):
//   0 shading 0..2 (0..1 = how far from a solid colour before shading is allowed;
//     above 1 solids pay a penalty: everything gets textured)
//   1 smooth 0..3 (false-colour avoidance: mixing two hues in a shade costs more)
//   2 detail 0..5 (sharp half blocks on real edges)
//   3 iCE (0 / 1): backgrounds 8-15 allowed (else only 0-7)
//   4 half blocks (0 / 1)   5 light shade (0 / 1)   6 medium   7 dark
// Glyph codes are CP437's (176 177 178 219 / 223 220 221 222).
// -----------------------------------------------------------------------------
extern "C" void gj_tc_ansi(intptr_t src, int32_t sw, int32_t sh, int32_t cols, int32_t rows,
                           int32_t cw, int32_t chh, intptr_t pal, int32_t palN, intptr_t prm,
                           intptr_t allowedP, intptr_t outP) {
    using namespace gjtc;
    if (!src || !outP || !pal || palN < 1 || cols < 1 || rows < 1 || cw < 1 || chh < 1 || sw < 1 || sh < 1) return;
    const float *pr = (const float *)prm;
    const uint8_t *allowed = (const uint8_t *)allowedP;
    int32_t *out = (int32_t *)outP;
    const std::vector<RGBf> pf = pal_f(pal, palN);
    const int gw = cw, gh = chh, W = cols * cw;
    const std::vector<Px> px = shrink(src, sw, sh, W, rows * chh);

    const float amt = std::min(2.0f, std::max(0.0f, pr[0]));
    const float smooth = std::min(3.0f, std::max(0.0f, pr[1]));
    const float detail = std::min(5.0f, std::max(0.0f, pr[2]));
    const bool ice = pr[3] != 0, half = pr[4] != 0;

    struct Cov { float c; int g; };
    std::vector<Cov> covs;
    covs.push_back({0.0f, 32});
    if (pr[5] != 0 && ok_glyph(allowed, 176)) covs.push_back({0.25f, 176});
    if (pr[6] != 0 && ok_glyph(allowed, 177)) covs.push_back({0.50f, 177});
    if (pr[7] != 0 && ok_glyph(allowed, 178)) covs.push_back({0.75f, 178});
    if (ok_glyph(allowed, 219)) covs.push_back({1.0f, 219});

    const float sp = spacing(pf);
    const float maxThr = sp * 0.25f;
    const float threshold = std::max(0.0f, 1.0f - amt) * maxThr;
    const float solidPen = std::max(0.0f, amt - 1.0f) * sp * 0.5f;
    const float chromaW = 0.10f + 0.40f * smooth;
    const bool tiny = gw < 3 || gh < 3;
    std::vector<bool> bgOk(pf.size());
    for (size_t i = 0; i < pf.size(); ++i) bgOk[i] = ice || i < 8 || pf.size() < 16;
    const bool smallPal = pf.size() <= 32;
    std::vector<int> all(pf.size());
    for (size_t i = 0; i < pf.size(); ++i) all[i] = (int)i;
    std::vector<int> cand;

    for (int32_t cy = 0; cy < rows; ++cy) {
        for (int32_t cx = 0; cx < cols; ++cx) {
            float s[3] = {0, 0, 0}, t[3] = {0, 0, 0}, b[3] = {0, 0, 0}, l[3] = {0, 0, 0}, r[3] = {0, 0, 0};
            int n = 0, tn = 0, bn = 0, ln = 0, rn = 0;
            float aSum = 0;
            for (int y = 0; y < gh; ++y) {
                for (int x = 0; x < gw; ++x) {
                    const Px &p = px[(size_t)(cy * gh + y) * W + cx * gw + x];
                    aSum += p.a;
                    if (p.a < 1.0f) continue;
                    const float c[3] = {p.r, p.g, p.b};
                    for (int k = 0; k < 3; ++k) {
                        s[k] += c[k];
                        if (y < gh / 2) t[k] += c[k]; else b[k] += c[k];
                        if (x < gw / 2) l[k] += c[k]; else r[k] += c[k];
                    }
                    ++n; if (y < gh / 2) ++tn; else ++bn; if (x < gw / 2) ++ln; else ++rn;
                }
            }
            int32_t &o = out[(size_t)cy * cols + cx];
            // mostly transparent: nothing drawn (the layers under show)
            if (n == 0 || aSum < 0.5f * 255.0f * gw * gh) { o = cell(32, 0, 0, true); continue; }
            const RGBf avg{s[0] / n, s[1] / n, s[2] / n};
            auto mean = [&](const float *acc, int cnt) { return cnt ? RGBf{acc[0] / cnt, acc[1] / cnt, acc[2] / cnt} : avg; };
            const int solid = nearest(avg, pf);
            if (tiny) { o = cell(219, solid, solid, false); continue; }
            const float solidErr = d2(avg, pf[solid]);
            if (solidErr <= threshold && solidPen <= 0.0f && ok_glyph(allowed, 219)) { o = cell(219, solid, solid, false); continue; }
            const RGBf ta = mean(t, tn), ba = mean(b, bn), la = mean(l, ln), ra = mean(r, rn);

            const std::vector<int> *cs = &all;
            if (!smallPal) {
                cand = all;
                std::sort(cand.begin(), cand.end(), [&](int a, int c) { return d2(pf[a], avg) < d2(pf[c], avg); });
                cand.resize(6);
                cs = &cand;
            }
            int bestCh = 32, bestFg = solid, bestBg = solid;
            float bestErr = 3.4e38f;
            for (int bg : *cs) {
                if (!bgOk[bg]) continue;
                for (int fg : *cs) {
                    const float cpen = chromaW * chroma_d2(pf[fg], pf[bg]);
                    for (const Cov &cv : covs) {
                        const RGBf pred{pf[fg].r * cv.c + pf[bg].r * (1 - cv.c), pf[fg].g * cv.c + pf[bg].g * (1 - cv.c),
                                        pf[fg].b * cv.c + pf[bg].b * (1 - cv.c)};
                        const bool mid = cv.c != 0.0f && cv.c != 1.0f;
                        const float e = d2(avg, pred) + (mid ? cpen : solidPen);
                        if (e < bestErr) { bestErr = e; bestFg = fg; bestBg = bg; bestCh = cv.g; }
                    }
                }
            }
            if (half) {
                struct H { int g; RGBf f, k; } hs[4] = {{223, ta, ba}, {220, ba, ta}, {221, la, ra}, {222, ra, la}};
                float hbErr = 3.4e38f;
                int hg = -1, hf = 0, hb = 0;
                for (const H &h : hs) {
                    if (!ok_glyph(allowed, h.g)) continue;
                    const int fg = nearest(h.f, pf), bg = nearest(h.k, pf);
                    if (!bgOk[bg]) continue;
                    const float err = 0.5f * d2(h.f, pf[fg]) + 0.5f * d2(h.k, pf[bg]);
                    const float contrast = std::min(1.0f, d2(h.f, h.k) / (3.0f * 255.0f * 255.0f));
                    const float need = std::min(1.0f, solidErr / (maxThr * 4.0f));
                    const float bias = 0.5f * detail * contrast * need * maxThr * 6.0f; // usage 0.5: neutral
                    const float e = err - bias;
                    if (e < hbErr) { hbErr = e; hg = h.g; hf = fg; hb = bg; }
                }
                if (hg >= 0 && hbErr <= bestErr) { bestCh = hg; bestFg = hf; bestBg = hb; }
            }
            o = cell(bestCh, bestFg, bestBg, false);
        }
    }
}

// -----------------------------------------------------------------------------
// PETSCII: one background for the whole screen, then per cell the glyph + fg colour
// with the least error (every pixel the glyph inks vs fg, every other vs the bg).
//   purity 0..1: 0 strongly prefers block glyphs (each quarter all ink or all paper),
//   1 = the whole font on equal terms. bgIdx < 0: the bg is picked (least total error).
// *bgOut gets the background used.
// -----------------------------------------------------------------------------
extern "C" void gj_tc_petscii(intptr_t src, int32_t sw, int32_t sh, int32_t cols, int32_t rows,
                              int32_t gw, int32_t gh, intptr_t glyphsP, intptr_t pal, int32_t palN,
                              float purity, int32_t bgIdx, intptr_t allowedP, intptr_t outP, intptr_t bgOutP) {
    using namespace gjtc;
    if (!src || !outP || !glyphsP || !pal || palN < 1 || cols < 1 || rows < 1 || gw < 2 || gh < 2 || sw < 1 || sh < 1) return;
    const uint8_t *G = (const uint8_t *)glyphsP;
    const uint8_t *allowed = (const uint8_t *)allowedP;
    int32_t *out = (int32_t *)outP;
    const std::vector<RGBf> pf = pal_f(pal, palN);
    const int W = cols * gw, np = gw * gh;
    const std::vector<Px> px = shrink(src, sw, sh, W, rows * gh);

    // a block glyph: each quarter all ink or all paper
    bool isBlock[256];
    for (int c = 0; c < 256; ++c) {
        const uint8_t *g = G + (size_t)c * np;
        bool blk = true;
        for (int q = 0; q < 4 && blk; ++q) {
            const int x0 = (q & 1) * (gw / 2), x1 = (q & 1) ? gw : gw / 2;
            const int y0 = (q >> 1) * (gh / 2), y1 = (q >> 1) ? gh : gh / 2;
            bool any = false, every = true;
            for (int y = y0; y < y1; ++y)
                for (int x = x0; x < x1; ++x) { const bool on = g[y * gw + x] != 0; any |= on; every &= on; }
            if (any && !every) blk = false;
        }
        isBlock[c] = blk;
    }
    const float penalty = (1.0f - std::min(1.0f, std::max(0.0f, purity))) * np * 3000.0f;

    const int nc = cols * rows;
    std::vector<RGBf> cpx((size_t)nc * np);
    std::vector<bool> clear(nc);
    for (int ci = 0; ci < nc; ++ci) {
        const int cy = ci / cols, cx = ci % cols;
        float aSum = 0;
        for (int y = 0; y < gh; ++y)
            for (int x = 0; x < gw; ++x) {
                const Px &p = px[(size_t)(cy * gh + y) * W + cx * gw + x];
                cpx[(size_t)ci * np + y * gw + x] = RGBf{p.r, p.g, p.b};
                aSum += p.a;
            }
        clear[ci] = aSum < 0.5f * 255.0f * np;
    }

    auto match = [&](int ci, int bg, float pen, bool blockOnly, int &code, int &fgOut) -> float {
        const RGBf &B = pf[bg];
        const RGBf *c = &cpx[(size_t)ci * np];
        float best = 3.4e38f;
        code = 32; fgOut = bg;
        for (int g = 0; g < 256; ++g) {
            if (blockOnly && !isBlock[g]) continue;
            if (!ok_glyph(allowed, g)) continue;
            const uint8_t *m = G + (size_t)g * np;
            float ss[3] = {0, 0, 0}, sq = 0, sn = 0, clr = 0;
            for (int i = 0; i < np; ++i) {
                const RGBf &s = c[i];
                if (m[i]) { ss[0] += s.r; ss[1] += s.g; ss[2] += s.b; sq += s.r * s.r + s.g * s.g + s.b * s.b; sn += 1; }
                else clr += d2(s, B);
            }
            int fi = bg;
            float es = 0;
            if (sn > 0) {
                fi = nearest(RGBf{ss[0] / sn, ss[1] / sn, ss[2] / sn}, pf);
                const RGBf &F = pf[fi];
                es = sq - 2.0f * (F.r * ss[0] + F.g * ss[1] + F.b * ss[2]) + sn * (F.r * F.r + F.g * F.g + F.b * F.b);
            }
            float e = es + clr;
            if (!blockOnly && !isBlock[g]) e += pen;
            if (e < best) { best = e; code = g; fgOut = fi; }
        }
        return best;
    };

    int bg = bgIdx;
    if (bg < 0 || bg >= palN) {
        double bestT = 1e300;
        bg = 0;
        for (int b = 0; b < palN; ++b) {
            double tot = 0;
            int cd, fg;
            for (int ci = 0; ci < nc; ++ci) if (!clear[ci]) tot += match(ci, b, 0.0f, true, cd, fg);
            if (tot < bestT) { bestT = tot; bg = b; }
        }
    }
    if (bgOutP) *(int32_t *)bgOutP = bg;
    for (int ci = 0; ci < nc; ++ci) {
        if (clear[ci]) { out[ci] = cell(32, bg, bg, true); continue; }
        int cd, fg;
        match(ci, bg, penalty, false, cd, fg);
        out[ci] = cell(cd, fg, bg, false);
    }
}

// -----------------------------------------------------------------------------
// ASCII: a light -> dark ramp of the font's glyphs by ink coverage, one glyph a cell by
// the cell's darkness. flags: 1 = the upper half (128-255), 2 = control glyphs (0-31),
// 4 = blocks (shades, half blocks, full block), 8 = box drawing (179-218), 16 = colour
// (each cell's fg is its nearest palette colour, else ink), 32 = invert (glyph in paper on
// an fg cell). only / onlyN: when onlyN > 0 exactly those characters are the ramp.
// ink / paper < 0: the palette colour nearest white / black.
// -----------------------------------------------------------------------------
extern "C" void gj_tc_ascii(intptr_t src, int32_t sw, int32_t sh, int32_t cols, int32_t rows,
                            int32_t gw, int32_t gh, intptr_t glyphsP, intptr_t pal, int32_t palN,
                            int32_t flags, int32_t ink, int32_t paper, intptr_t onlyP, int32_t onlyN,
                            intptr_t allowedP, intptr_t outP) {
    using namespace gjtc;
    if (!src || !outP || !glyphsP || !pal || palN < 1 || cols < 1 || rows < 1 || gw < 1 || gh < 1 || sw < 1 || sh < 1) return;
    const uint8_t *G = (const uint8_t *)glyphsP;
    const uint8_t *allowed = (const uint8_t *)allowedP;
    int32_t *out = (int32_t *)outP;
    const std::vector<RGBf> pf = pal_f(pal, palN);
    const int np = gw * gh;
    if (ink < 0 || ink >= palN) ink = nearest(RGBf{255, 255, 255}, pf);
    if (paper < 0 || paper >= palN) paper = nearest(RGBf{0, 0, 0}, pf);
    auto cov = [&](int c) {
        int on = 0;
        const uint8_t *g = G + (size_t)c * np;
        for (int i = 0; i < np; ++i) on += g[i] != 0;
        return on;
    };

    struct R { int g; float c; };
    std::vector<R> ramp;
    if (onlyP && onlyN > 0) {
        const uint8_t *o = (const uint8_t *)onlyP;
        for (int i = 0; i < onlyN; ++i) if (ok_glyph(allowed, o[i])) ramp.push_back({o[i], (float)cov(o[i]) / np});
    } else {
        std::vector<int> order;
        if (flags & 8) for (int c = 179; c <= 218; ++c) order.push_back(c);
        if (flags & 4) { const int bl[9] = {176, 177, 178, 219, 220, 221, 222, 223, 254}; for (int c : bl) order.push_back(c); }
        for (int c = 32; c <= 126; ++c) order.push_back(c);
        if (flags & 1) for (int c = 127; c <= 255; ++c) order.push_back(c);
        if (flags & 2) for (int c = 0; c <= 31; ++c) order.push_back(c);
        std::vector<int> seen(np + 1, -1);
        for (int c : order) {
            if (!ok_glyph(allowed, c)) continue;
            const int k = cov(c);
            if (seen[k] < 0) { seen[k] = c; ramp.push_back({c, (float)k / np}); }
        }
    }
    std::sort(ramp.begin(), ramp.end(), [](const R &a, const R &b) { return a.c < b.c; });
    if (ramp.empty() || ramp[0].c > 0.0f) ramp.insert(ramp.begin(), R{32, 0.0f});

    const bool colour = (flags & 16) != 0, invert = (flags & 32) != 0;
    const std::vector<Px> px = shrink(src, sw, sh, cols * gw, rows * gh);
    const int W = cols * gw;
    for (int32_t cy = 0; cy < rows; ++cy) {
        for (int32_t cx = 0; cx < cols; ++cx) {
            double sr = 0, sg = 0, sb = 0, sa = 0;
            for (int y = 0; y < gh; ++y)
                for (int x = 0; x < gw; ++x) {
                    const Px &p = px[(size_t)(cy * gh + y) * W + cx * gw + x];
                    sr += p.r * p.a; sg += p.g * p.a; sb += p.b * p.a; sa += p.a;
                }
            int32_t &o = out[(size_t)cy * cols + cx];
            if (sa < 0.5 * 255.0 * np) { o = cell(32, invert ? paper : ink, invert ? ink : paper, true); continue; }
            const RGBf avg{(float)(sr / sa), (float)(sg / sa), (float)(sb / sa)};
            // ink coverage = darkness on paper: a light cell takes a dense glyph when the
            // paper is dark (light ink on black), a sparse one when the paper is light
            const float lum = (0.299f * avg.r + 0.587f * avg.g + 0.114f * avg.b) / 255.0f;
            const RGBf &P = pf[paper];
            const float plum = (0.299f * P.r + 0.587f * P.g + 0.114f * P.b) / 255.0f;
            const float want = (plum < 0.5f ? lum : 1.0f - lum) * ramp.back().c; // over the ramp's own range
            int g = 32;
            float bd = 3.4e38f;
            for (const R &e : ramp) { const float d = std::fabs(e.c - want); if (d < bd) { bd = d; g = e.g; } }
            const int fg = colour ? nearest(avg, pf) : ink;
            o = invert ? cell(g, paper, fg, false) : cell(g, fg, paper, false);
        }
    }
}

// -----------------------------------------------------------------------------
// Draw a converter's cells (gj_tc_* out) into a 32-bit image dst (dw x dh, at least
// cols * gw x rows * gh): glyph ink in the fg colour, the rest in the bg; a clear
// cell (bit 24) is see-through (0).
// -----------------------------------------------------------------------------
extern "C" void gj_tc_render(intptr_t cellsP, int32_t cols, int32_t rows, intptr_t glyphsP, int32_t gw, int32_t gh,
                             intptr_t pal, int32_t palN, intptr_t dstP, int32_t dw, int32_t dh) {
    if (!cellsP || !glyphsP || !pal || !dstP || palN < 1 || gw < 1 || gh < 1) return;
    const int32_t *cells = (const int32_t *)cellsP;
    const uint8_t *G = (const uint8_t *)glyphsP;
    const uint32_t *P = (const uint32_t *)pal;
    uint32_t *d = (uint32_t *)dstP;
    const int np = gw * gh;
    for (int32_t cy = 0; cy < rows; ++cy) {
        for (int32_t cx = 0; cx < cols; ++cx) {
            const int32_t c = cells[(size_t)cy * cols + cx];
            const uint8_t *m = G + (size_t)(c & 255) * np;
            const int fi = (c >> 8) & 255, bi = (c >> 16) & 255;
            const uint32_t fg = 0xFF000000u | (P[fi < palN ? fi : 0] & 0xFFFFFFu);
            const uint32_t bg = (c & (1 << 24)) ? 0u : (0xFF000000u | (P[bi < palN ? bi : 0] & 0xFFFFFFu));
            for (int y = 0; y < gh; ++y) {
                const int32_t py = cy * gh + y;
                if (py >= dh) break;
                uint32_t *row = d + (size_t)py * dw;
                for (int x = 0; x < gw; ++x) {
                    const int32_t px = cx * gw + x;
                    if (px >= dw) break;
                    row[px] = (c & (1 << 24)) ? 0u : (m[y * gw + x] ? fg : bg);
                }
            }
        }
    }
}

// Contrast (about mid grey) then saturation (about the pixel's luma) of a 32-bit image, in
// place: 1 / 1 = as it is. Before a conversion: muted pictures reach the 16 colours.
extern "C" void gj_tc_adjust(intptr_t imgP, int32_t w, int32_t h, float sat, float con) {
    if (!imgP || w < 1 || h < 1) return;
    uint32_t *p = (uint32_t *)imgP;
    const size_t n = (size_t)w * h;
    for (size_t i = 0; i < n; ++i) {
        const uint32_t c = p[i];
        float r = (float)((c >> 16) & 255), g = (float)((c >> 8) & 255), b = (float)(c & 255);
        r = (r - 128.0f) * con + 128.0f; g = (g - 128.0f) * con + 128.0f; b = (b - 128.0f) * con + 128.0f;
        const float l = 0.299f * r + 0.587f * g + 0.114f * b;
        r = l + (r - l) * sat; g = l + (g - l) * sat; b = l + (b - l) * sat;
        auto cl = [](float v) { return (uint32_t)(v < 0 ? 0 : v > 255 ? 255 : v + 0.5f); };
        p[i] = (c & 0xFF000000u) | (cl(r) << 16) | (cl(g) << 8) | cl(b);
    }
}

// Area-average shrink (alpha weighted) of a 32-bit image into another (the preview).
extern "C" void gj_tc_shrink(intptr_t src, int32_t sw, int32_t sh, intptr_t dstP, int32_t dw, int32_t dh) {
    if (!src || !dstP || sw < 1 || sh < 1 || dw < 1 || dh < 1) return;
    const std::vector<gjtc::Px> px = gjtc::shrink(src, sw, sh, dw, dh);
    uint32_t *d = (uint32_t *)dstP;
    for (size_t i = 0; i < px.size(); ++i) {
        const gjtc::Px &p = px[i];
        d[i] = ((uint32_t)(p.a + 0.5f) << 24) | ((uint32_t)(p.r + 0.5f) << 16) | ((uint32_t)(p.g + 0.5f) << 8) | (uint32_t)(p.b + 0.5f);
    }
}

#pragma GCC pop_options
#endif
