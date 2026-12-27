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
#include <cstdlib>
#include "use_share.h"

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

// -----------------------------------------------------------------------------
// The shape matcher (ANSI + ASCII since 2026-12-08, Rick: "the ANSI conversion sucks ...
// the petscii is AWESOME"): like PETSCII, every candidate glyph's real shape is scored
// against the cell's pixels, with the best fg / bg pair for it solved, not guessed.
// A glyph is scored two ways at once:
//   - on sub-blocks (sbw x sbh pixels) by its ink COVERAGE there: a shade (25 / 50 /
//     75 % ink) then reads as the colour mix it shows from a distance, so smooth areas
//     take shades, not a flat wrong colour;
//   - pixel for pixel (weight pixW, "detail"): edges take the glyph whose shape follows
//     them.
// Both are quadratic in F and B, so per glyph the least-squares F*, B* are solved and
// the nearest few allowed palette colours to each tried exactly. smooth adds a penalty
// for mixing two different hues (false colour). A cell-level error diffusion (dither,
// Floyd-Steinberg weights) carries each cell's left-over colour to the next cells.
// -----------------------------------------------------------------------------
struct MGlyph {
    int code;
    float pen;                  // added to its score (non-block glyphs, by choice)
    std::vector<float> c;       // ink coverage of each sub-block 0..1
    std::vector<uint16_t> on;   // its inked pixels (index y * gw + x)
    float c11, c12, c22, cbar;  // sub-block terms: sum w c^2, w c (1 - c), w (1 - c)^2; mean ink
};

struct MOpts {
    int sbw = 2, sbh = 2;
    float pixW = 0.5f, smooth = 0.5f, dither = 0.5f;
    float toneW = 1.0f; // the whole cell's mean (ink amount) weighed this many times the shape
    float same = 0.0f;  // a bonus for repeating the left / upper cell's glyph (calmer areas)
    int fgFixed = -1, bgFixed = -1;
    bool lab = true;   // match in OKLab (else sRGB)
    std::vector<bool> fgOk, bgOk;
};

// codes (in priority order; identical bitmaps after the first are dropped) -> glyphs
static std::vector<MGlyph> m_glyphs(const uint8_t *G, int gw, int gh, const std::vector<int> &codes,
                                    const std::vector<float> &pens, int sbw, int sbh) {
    const int np = gw * gh, nbx = (gw + sbw - 1) / sbw, nby = (gh + sbh - 1) / sbh;
    std::vector<MGlyph> v;
    std::vector<std::vector<uint8_t>> seen;
    for (size_t i = 0; i < codes.size(); ++i) {
        const uint8_t *g = G + (size_t)codes[i] * np;
        std::vector<uint8_t> bm(np);
        for (int k = 0; k < np; ++k) bm[k] = g[k] != 0;
        if (std::find(seen.begin(), seen.end(), bm) != seen.end()) continue;
        seen.push_back(bm);
        MGlyph m;
        m.code = codes[i]; m.pen = pens[i];
        m.c.assign((size_t)nbx * nby, 0.0f);
        m.c11 = m.c12 = m.c22 = 0; float inked = 0;
        for (int by = 0; by < nby; ++by)
            for (int bx = 0; bx < nbx; ++bx) {
                int n = 0, k = 0;
                for (int y = by * sbh; y < std::min(gh, by * sbh + sbh); ++y)
                    for (int x = bx * sbw; x < std::min(gw, bx * sbw + sbw); ++x) { ++n; k += bm[y * gw + x]; }
                const float c = n ? (float)k / n : 0.0f;
                m.c[(size_t)by * nbx + bx] = c;
                m.c11 += n * c * c; m.c12 += n * c * (1 - c); m.c22 += n * (1 - c) * (1 - c);
                inked += k;
            }
        for (int k = 0; k < np; ++k) if (bm[k]) m.on.push_back((uint16_t)k);
        m.cbar = inked / np;
        v.push_back(std::move(m));
    }
    return v;
}

// the k allowed palette entries nearest t (fixed >= 0: just that one)
static int m_near(const RGBf &t, const std::vector<RGBf> &pf, const std::vector<bool> &ok, int fixed, int k, int *outI) {
    if (fixed >= 0) { outI[0] = fixed; return 1; }
    float bd[4] = {3.4e38f, 3.4e38f, 3.4e38f, 3.4e38f};
    int n = 0;
    for (size_t i = 0; i < pf.size(); ++i) {
        if (!ok[i]) continue;
        const float d = d2(t, pf[i]);
        int j = std::min(n, k);
        if (j == k && d >= bd[k - 1]) continue;
        if (j == k) --j;
        while (j > 0 && bd[j - 1] > d) { bd[j] = bd[j - 1]; outI[j] = outI[j - 1]; --j; }
        bd[j] = d; outI[j] = (int)i;
        if (n < k) ++n;
    }
    return n;
}

// sRGB 0..255 -> OKLab, scaled x 255 (L 0..255, a / b about -100..100): distances and
// mixes there follow what the eye sees (dark browns stay brown, not grey)
static inline float srgb_lin(float c) { c /= 255.0f; return c <= 0.04045f ? c / 12.92f : std::pow((c + 0.055f) / 1.055f, 2.4f); }
static inline RGBf oklab(const RGBf &c) {
    const float r = srgb_lin(c.r), g = srgb_lin(c.g), b = srgb_lin(c.b);
    const float l = std::cbrt(0.4122214708f * r + 0.5363325363f * g + 0.0514459929f * b);
    const float m = std::cbrt(0.2119034982f * r + 0.6806995451f * g + 0.1073969566f * b);
    const float s = std::cbrt(0.0883024619f * r + 0.2817188376f * g + 0.6299787005f * b);
    const float cw = 2.0f; // (tint weighed twice: dark browns stay brown, not grey)
    return RGBf{255.0f * (0.2104542553f * l + 0.7936177850f * m - 0.0040720468f * s),
                cw * 255.0f * (1.9779984951f * l - 2.4285922050f * m + 0.4505937099f * s),
                cw * 255.0f * (0.0259040371f * l + 0.7827717662f * m - 0.8086757660f * s)};
}
// a / b only: how differently two OKLab colours are tinted
static inline float lab_chroma_d2(const RGBf &x, const RGBf &y) { const float da = x.g - y.g, db = x.b - y.b; return da * da + db * db; }

static void match_grid(const std::vector<Px> &px, int cols, int rows, int gw, int gh,
                       const std::vector<MGlyph> &gl, const std::vector<RGBf> &pfRGB, const MOpts &o, int32_t *out) {
    std::vector<RGBf> pf(pfRGB.size());
    for (size_t i = 0; i < pf.size(); ++i) pf[i] = o.lab ? oklab(pfRGB[i]) : pfRGB[i];
    const int W = cols * gw, np = gw * gh, nbx = (gw + o.sbw - 1) / o.sbw, nby = (gh + o.sbh - 1) / o.sbh, nb = nbx * nby;
    std::vector<float> bw(nb, 0.0f);
    for (int by = 0; by < nby; ++by)
        for (int bx = 0; bx < nbx; ++bx)
            bw[(size_t)by * nbx + bx] = (float)((std::min(gw, bx * o.sbw + o.sbw) - bx * o.sbw) * (std::min(gh, by * o.sbh + o.sbh) - by * o.sbh));
    std::vector<RGBf> err((size_t)cols * rows, RGBf{0, 0, 0});
    std::vector<RGBf> S(np), Sb(nb);
    const float lim = 96.0f;
    for (int cy = 0; cy < rows; ++cy) {
        for (int cx = 0; cx < cols; ++cx) {
            int32_t &oc = out[(size_t)cy * cols + cx];
            const RGBf e0 = err[(size_t)cy * cols + cx];
            float aSum = 0;
            RGBf Ss{0, 0, 0};
            for (int y = 0; y < gh; ++y)
                for (int x = 0; x < gw; ++x) {
                    const Px &p = px[(size_t)(cy * gh + y) * W + cx * gw + x];
                    aSum += p.a;
                    const RGBf q = o.lab ? oklab(RGBf{p.r, p.g, p.b}) : RGBf{p.r, p.g, p.b};
                    RGBf v{q.r + e0.r, q.g + e0.g, q.b + e0.b};
                    S[y * gw + x] = v; Ss.r += v.r; Ss.g += v.g; Ss.b += v.b;
                }
            if (aSum < 0.5f * 255.0f * np) {
                const int b = o.bgFixed >= 0 ? o.bgFixed : 0, f = o.fgFixed >= 0 ? o.fgFixed : b;
                oc = cell(32, f, b, true); continue;
            }
            for (int by = 0; by < nby; ++by)
                for (int bx = 0; bx < nbx; ++bx) {
                    RGBf a{0, 0, 0};
                    for (int y = by * o.sbh; y < std::min(gh, by * o.sbh + o.sbh); ++y)
                        for (int x = bx * o.sbw; x < std::min(gw, bx * o.sbw + o.sbw); ++x) { const RGBf &v = S[y * gw + x]; a.r += v.r; a.g += v.g; a.b += v.b; }
                    Sb[(size_t)by * nbx + bx] = a; // (a sum: w * mean)
                }
            float best = 3.4e38f;
            int bc = 32, bf = 0, bb = 0;
            // (a see-through neighbour is no character: its blank is not worth repeating)
            auto beside = [&](int x, int y) { const int32_t c = out[(size_t)y * cols + x]; return (c & (1 << 24)) ? -1 : (int)(c & 255); };
            const int lc = cx > 0 ? beside(cx - 1, cy) : -1, uc = cy > 0 ? beside(cx, cy - 1) : -1;
            const float bonus = o.same * np;
            float bcbar = 0;
            for (const MGlyph &g : gl) {
                // A = sum w c S (sub-blocks) + pixW * sum of the inked pixels
                RGBf A{0, 0, 0}, Ap{0, 0, 0};
                for (int k = 0; k < nb; ++k) { const float c = g.c[k]; if (c != 0) { A.r += c * Sb[k].r; A.g += c * Sb[k].g; A.b += c * Sb[k].b; } }
                for (uint16_t i : g.on) { Ap.r += S[i].r; Ap.g += S[i].g; Ap.b += S[i].b; }
                const float non = (float)g.on.size();
                const RGBf At{A.r + o.pixW * Ap.r, A.g + o.pixW * Ap.g, A.b + o.pixW * Ap.b};
                const RGBf Bt{(Ss.r - A.r) + o.pixW * (Ss.r - Ap.r), (Ss.g - A.g) + o.pixW * (Ss.g - Ap.g), (Ss.b - A.b) + o.pixW * (Ss.b - Ap.b)};
                // + the tone: the cell's mean against the glyph's mean ink (weight toneW * np)
                const float tw = o.toneW * np, cb = g.cbar;
                const RGBf At2{At.r + tw * cb * Ss.r / np, At.g + tw * cb * Ss.g / np, At.b + tw * cb * Ss.b / np};
                const RGBf Bt2{Bt.r + tw * (1 - cb) * Ss.r / np, Bt.g + tw * (1 - cb) * Ss.g / np, Bt.b + tw * (1 - cb) * Ss.b / np};
                const float c11 = g.c11 + o.pixW * non + tw * cb * cb, c22 = g.c22 + o.pixW * (np - non) + tw * (1 - cb) * (1 - cb);
                const float c12 = g.c12 + tw * cb * (1 - cb);
                // the least-squares F*, B*
                RGBf Fs, Bs;
                const float det = c11 * c22 - c12 * c12;
                if (c11 < 1e-4f) { Bs = RGBf{Bt2.r / c22, Bt2.g / c22, Bt2.b / c22}; Fs = Bs; }
                else if (c22 < 1e-4f) { Fs = RGBf{At2.r / c11, At2.g / c11, At2.b / c11}; Bs = Fs; }
                else if (std::fabs(det) < 1e-6f) { Fs = RGBf{(At2.r + Bt2.r) / (c11 + c22), (At2.g + Bt2.g) / (c11 + c22), (At2.b + Bt2.b) / (c11 + c22)}; Bs = Fs; }
                else {
                    Fs = RGBf{(c22 * At2.r - c12 * Bt2.r) / det, (c22 * At2.g - c12 * Bt2.g) / det, (c22 * At2.b - c12 * Bt2.b) / det};
                    Bs = RGBf{(c11 * Bt2.r - c12 * At2.r) / det, (c11 * Bt2.g - c12 * At2.g) / det, (c11 * Bt2.b - c12 * At2.b) / det};
                }
                int fi[4], bi[4];
                const int nf = m_near(Fs, pf, o.fgOk, o.fgFixed, 3, fi), nbk = m_near(Bs, pf, o.bgOk, o.bgFixed, 3, bi);
                for (int a = 0; a < nf; ++a) {
                    const RGBf &F = pf[fi[a]];
                    const float fF = -2.0f * (F.r * At2.r + F.g * At2.g + F.b * At2.b) + c11 * (F.r * F.r + F.g * F.g + F.b * F.b);
                    for (int b = 0; b < nbk; ++b) {
                        const RGBf &B = pf[bi[b]];
                        float e = fF - 2.0f * (B.r * Bt2.r + B.g * Bt2.g + B.b * Bt2.b) + c22 * (B.r * B.r + B.g * B.g + B.b * B.b)
                                + 2.0f * c12 * (F.r * B.r + F.g * B.g + F.b * B.b);
                        if (c12 > 0) e += o.smooth * c12 * (o.lab ? lab_chroma_d2(F, B) : chroma_d2(F, B));
                        e += g.pen;
                        if (g.code == lc || g.code == uc) e -= bonus;
                        if (e < best) { best = e; bc = g.code; bf = fi[a]; bb = bi[b]; bcbar = g.cbar; }
                    }
                }
            }
            oc = cell(bc, bf, bb, false);
            if (o.dither > 0) {
                const RGBf &F = pf[bf], &B = pf[bb];
                const float inv = 1.0f / np;
                RGBf r{Ss.r * inv - (bcbar * F.r + (1 - bcbar) * B.r), Ss.g * inv - (bcbar * F.g + (1 - bcbar) * B.g), Ss.b * inv - (bcbar * F.b + (1 - bcbar) * B.b)};
                r.r = std::max(-lim, std::min(lim, r.r * o.dither)); r.g = std::max(-lim, std::min(lim, r.g * o.dither)); r.b = std::max(-lim, std::min(lim, r.b * o.dither));
                auto add = [&](int x, int y, float w) {
                    if (x < 0 || x >= cols || y >= rows) return;
                    RGBf &t = err[(size_t)y * cols + x]; t.r += r.r * w; t.g += r.g * w; t.b += r.b * w;
                };
                add(cx + 1, cy, 7.0f / 16); add(cx - 1, cy + 1, 3.0f / 16); add(cx, cy + 1, 5.0f / 16); add(cx + 1, cy + 1, 1.0f / 16);
            }
        }
    }
}

// DETAIL 0: by the amount of ink alone, as kaleidotron's ascii_grid - per cell the character
// whose ink (its share of the cell) is nearest the cell's lightness (0..1), nothing stretched;
// of characters with as much ink the first in gl. (kaleidotron puts ink where it is DARK, DRAW
// where it is light: its presets come over with INVERT turned round.)
static void ink_grid(const std::vector<Px> &lum, bool flat, int cols, int rows, int gw, int gh,
                     const std::vector<MGlyph> &gl, float dither, int32_t *out) {
    const int W = cols * gw, np = gw * gh;
    std::vector<float> err((size_t)cols * rows, 0.0f);
    for (int cy = 0; cy < rows; ++cy)
        for (int cx = 0; cx < cols; ++cx) {
            float s = 0, a = 0;
            for (int y = 0; y < gh; ++y)
                for (int x = 0; x < gw; ++x) { const Px &p = lum[(size_t)(cy * gh + y) * W + cx * gw + x]; s += p.r * p.a; a += p.a; }
            int32_t &oc = out[(size_t)cy * cols + cx];
            if (a < 0.5f * 255.0f * np) { oc = cell(32, 1, 0, true); continue; }
            const float want = (flat ? a : s / 255.0f) / (255.0f * np) + err[(size_t)cy * cols + cx];
            const MGlyph *b = &gl[0];
            for (const MGlyph &g : gl) if (std::fabs(g.cbar - want) < std::fabs(b->cbar - want)) b = &g;
            oc = cell(b->code, 1, 0, false);
            if (dither <= 0) continue;
            const float e = std::max(-0.4f, std::min(0.4f, (want - b->cbar) * dither));
            auto add = [&](int x, int y, float w) { if (x >= 0 && x < cols && y < rows) err[(size_t)y * cols + x] += e * w; };
            add(cx + 1, cy, 7.0f / 16); add(cx - 1, cy + 1, 3.0f / 16); add(cx, cy + 1, 5.0f / 16); add(cx + 1, cy + 1, 1.0f / 16);
        }
}

} // namespace gjtc

// -----------------------------------------------------------------------------
// ANSI: per cell the glyph + fg / bg the shape matcher (match_grid) finds. The glyphs:
// space, full block, the shades (light / medium / dark) and half blocks (upper / lower /
// left / right) as chosen, and the small square; with allGlyphs > 0 the whole font too,
// paying (1 - allGlyphs) * a penalty each. glyphs = the font (256 * gh * gw bytes).
// prm (float[9]):
//   0 dither 0..1 (cell error diffusion)   1 smooth 0..3 (mixing two hues costs more)
//   2 detail 0..5 (pixel-exact weight: sharper edges, fewer shades)
//   3 iCE (0 / 1): backgrounds 8-15 allowed (else only 0-7)
//   4 half blocks (0 / 1)   5 light shade (0 / 1)   6 medium   7 dark
//   8 all glyphs 0..1
//   9-16 use 0..1 (0.5 = as it is) of light / medium / dark shade, the small square, the upper /
//        lower / left / right half block: lower = used less, higher = more (kaleidotron's F1-F8)
//   17 the small square 254 (0 / 1)   18-21 the upper / lower / left / right half (0 / 1, under 4)
//   22 swap (0 / 1): FG and BG swapped in every cell (kaleidotron's inverse video)
// allowed (256 bytes, 0 = never; null = all): the CHARACTERS picker.
// -----------------------------------------------------------------------------
extern "C" void gj_tc_ansi(intptr_t src, int32_t sw, int32_t sh, int32_t cols, int32_t rows,
                           int32_t gw, int32_t gh, intptr_t glyphsP, intptr_t pal, int32_t palN, intptr_t prm,
                           intptr_t allowedP, intptr_t outP) {
    using namespace gjtc;
    if (!src || !outP || !pal || !glyphsP || palN < 1 || cols < 1 || rows < 1 || gw < 2 || gh < 2 || sw < 1 || sh < 1) return;
    const float *pr = (const float *)prm;
    const uint8_t *allowed = (const uint8_t *)allowedP;
    const std::vector<RGBf> pf = pal_f(pal, palN);
    const float all = std::min(1.0f, std::max(0.0f, pr[8]));
    std::vector<int> codes;
    std::vector<float> pens;
    auto add = [&](int c, float pen) { if (ok_glyph(allowed, c)) { codes.push_back(c); pens.push_back(pen); } };
    add(32, 0); add(219, 0);
    const float shp = 30.0f * gw * gh; // (a shade costs a little: flat areas stay flat)
    // use: 0.5 = no change; 0 costs 600 per pixel, 1 pays 600 per pixel
    auto bias = [&](int i) { const float u = std::min(1.0f, std::max(0.0f, pr[9 + i])); return (0.5f - u) * 2400.0f * gw * gh; };
    if (pr[5] != 0) add(176, shp + bias(0));
    if (pr[6] != 0) add(177, shp + bias(1));
    if (pr[7] != 0) add(178, shp + bias(2));
    if (pr[4] != 0) {
        if (pr[18] != 0) add(223, bias(4));
        if (pr[19] != 0) add(220, bias(5));
        if (pr[20] != 0) add(221, bias(6));
        if (pr[21] != 0) add(222, bias(7));
    }
    if (pr[17] != 0) add(254, bias(3));
    if (all > 0) {
        const float pen = (1.0f - all) * gw * gh * 2500.0f;
        for (int c = 1; c < 256; ++c) {
            if (c == 32 || c == 219 || c == 254 || (c >= 176 && c <= 178) || (c >= 220 && c <= 223)) continue;
            add(c, pen);
        }
    }
    if (codes.empty()) { codes.push_back(32); pens.push_back(0); } // (every one left out: spaces)
    MOpts o;
    o.sbw = std::max(1, gw / 4); o.sbh = std::max(1, gh / 8);
    o.dither = std::min(1.0f, std::max(0.0f, pr[0]));
    o.smooth = std::min(3.0f, std::max(0.0f, pr[1]));
    o.pixW = 0.15f * std::min(5.0f, std::max(0.0f, pr[2]));
    o.toneW = 1.0f;
    o.fgOk.assign(pf.size(), true);
    o.bgOk.assign(pf.size(), true);
    if (pr[3] == 0 && pf.size() >= 16) for (size_t i = 8; i < pf.size(); ++i) o.bgOk[i] = false;
    const std::vector<MGlyph> gl = m_glyphs((const uint8_t *)glyphsP, gw, gh, codes, pens, o.sbw, o.sbh);
    int32_t *out = (int32_t *)outP;
    match_grid(shrink(src, sw, sh, cols * gw, rows * gh), cols, rows, gw, gh, gl, pf, o, out);
    // one colour (fg = bg: every glyph scores the same) = a full block, black a space
    for (size_t i = 0, n = (size_t)cols * rows; i < n; ++i) {
        const int32_t c = out[i];
        const int f = (c >> 8) & 255, b = (c >> 16) & 255;
        if ((c & (1 << 24)) == 0 && f == b) out[i] = (b == 0 || !ok_glyph(allowed, 219)) ? cell(32, f, b, false) : cell(219, f, b, false);
    }
    if (pr[22] != 0) { // swap: the glyph's ink becomes its paper (a bright BG needs iCE: else its dark half)
        for (size_t i = 0, n = (size_t)cols * rows; i < n; ++i) {
            const int32_t c = out[i];
            if (c & (1 << 24)) continue;
            int f = (c >> 8) & 255, b = (c >> 16) & 255;
            std::swap(f, b);
            if (pr[3] == 0 && b >= 8 && pf.size() >= 16) b &= 7;
            out[i] = cell(c & 255, f, b, false);
        }
    }
}

// -----------------------------------------------------------------------------
// PETSCII: one background for the whole screen, then per cell the glyph + fg colour
// with the least error (every pixel the glyph inks vs fg, every other vs the bg).
//   purity 0..1: 0 strongly prefers block glyphs (each quarter all ink or all paper),
//   1 = the whole font on equal terms. bgIdx < 0: the bg is picked (least total error).
// use (256 floats 0..1; null = all as they are): how much of the picture each glyph gets
// (native/use_share.h: 0.5 = its own cells, 1 = all). Not for finding the background.
// *bgOut gets the background used.
// -----------------------------------------------------------------------------
extern "C" void gj_tc_petscii(intptr_t src, int32_t sw, int32_t sh, int32_t cols, int32_t rows,
                              int32_t gw, int32_t gh, intptr_t glyphsP, intptr_t pal, int32_t palN,
                              float purity, int32_t bgIdx, intptr_t allowedP, intptr_t useP, intptr_t outP, intptr_t bgOutP) {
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

    // glyph g in cell ci on bg: its error, and the colour of its ink
    auto err = [&](int ci, int g, int bg, float pen, int &fgOut) -> float {
        const RGBf &B = pf[bg];
        const RGBf *c = &cpx[(size_t)ci * np];
        const uint8_t *m = G + (size_t)g * np;
        float ss[3] = {0, 0, 0}, sq = 0, sn = 0, clr = 0;
        for (int i = 0; i < np; ++i) {
            const RGBf &s = c[i];
            if (m[i]) { ss[0] += s.r; ss[1] += s.g; ss[2] += s.b; sq += s.r * s.r + s.g * s.g + s.b * s.b; sn += 1; }
            else clr += d2(s, B);
        }
        fgOut = bg;
        float es = 0;
        if (sn > 0) {
            fgOut = nearest(RGBf{ss[0] / sn, ss[1] / sn, ss[2] / sn}, pf);
            const RGBf &F = pf[fgOut];
            es = sq - 2.0f * (F.r * ss[0] + F.g * ss[1] + F.b * ss[2]) + sn * (F.r * F.r + F.g * F.g + F.b * F.b);
        }
        const float e = es + clr;
        return isBlock[g] ? e : e + pen;
    };
    auto match = [&](int ci, int bg, float pen, bool blockOnly, int &code, int &fgOut) -> float {
        float best = 3.4e38f;
        code = 32; fgOut = bg;
        for (int g = 0; g < 256; ++g) {
            if (blockOnly && !isBlock[g]) continue;
            if (!ok_glyph(allowed, g)) continue;
            int fi;
            const float e = err(ci, g, bg, pen, fi);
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

    if (useP) { // (native/use_share.h)
        float use[256];
        for (int g = 0; g < 256; ++g) use[g] = ok_glyph(allowed, g) ? std::max(0.0f, ((const float *)useP)[g]) : -1.0f;
        use_share us(use, 256, nc);
        if (us.on) {
            int fg;
            for (int ci = 0; ci < nc; ++ci)
                for (int g = 0; g < 256 && !clear[ci]; ++g)
                    if (use[g] >= 0) us.add(ci, g, err(ci, g, bg, penalty, fg));
            const std::vector<int> r = us.solve();
            for (int ci = 0; ci < nc; ++ci) {
                if (clear[ci] || r[ci] < 0) { out[ci] = cell(32, bg, bg, clear[ci]); continue; }
                err(ci, r[ci], bg, penalty, fg);
                out[ci] = cell(r[ci], fg, bg, false);
            }
            return;
        }
    }
    for (int ci = 0; ci < nc; ++ci) {
        if (clear[ci]) { out[ci] = cell(32, bg, bg, true); continue; }
        int cd, fg;
        match(ci, bg, penalty, false, cd, fg);
        out[ci] = cell(cd, fg, bg, false);
    }
}

// -----------------------------------------------------------------------------
// ASCII: per cell the character whose ink best follows the picture's lightness there
// (match_grid on coarse blocks + the cell's tone, runs of one letter preferred), on one
// paper colour. The characters are exactly the ones in allowed (256 flags; null = the
// printable 32-126) - or, when onlyN > 0, the ones typed in only -, and a blank always.
// flags: 16 = colour (each cell's ink from the palette, else the one ink), 32 = invert
// (the glyph in paper on a coloured cell).
// ink / paper < 0: the palette colour nearest white / black. prm (float[2]): 0 dither
// 0..1, 1 detail 0..5 (as ANSI's; 0 = ink_grid); null = 0 / 1.
// -----------------------------------------------------------------------------
extern "C" void gj_tc_ascii(intptr_t src, int32_t sw, int32_t sh, int32_t cols, int32_t rows,
                            int32_t gw, int32_t gh, intptr_t glyphsP, intptr_t pal, int32_t palN,
                            int32_t flags, int32_t ink, int32_t paper, intptr_t onlyP, int32_t onlyN,
                            intptr_t prm, intptr_t allowedP, intptr_t outP) {
    using namespace gjtc;
    if (!src || !outP || !glyphsP || !pal || palN < 1 || cols < 1 || rows < 1 || gw < 1 || gh < 1 || sw < 1 || sh < 1) return;
    const float *pr = (const float *)prm;
    const uint8_t *allowed = (const uint8_t *)allowedP;
    const std::vector<RGBf> pf = pal_f(pal, palN);
    if (ink < 0 || ink >= palN) ink = nearest(RGBf{255, 255, 255}, pf);
    if (paper < 0 || paper >= palN) paper = nearest(RGBf{0, 0, 0}, pf);
    // (in this order: of two that look the same the first is taken - a letter before a line)
    std::vector<int> ok{32};
    if (onlyP && onlyN > 0) {
        for (int i = 0; i < onlyN; ++i) ok.push_back(((const uint8_t *)onlyP)[i]);
    } else {
        for (int c = 33; c <= 255; ++c) if (allowed ? allowed[c] != 0 : c <= 126) ok.push_back(c);
        if (allowed) for (int c = 1; c <= 31; ++c) if (allowed[c]) ok.push_back(c);
    }
    std::vector<float> pens(ok.size(), 0.0f);
    const bool colour = (flags & 16) != 0, invert = (flags & 32) != 0;
    MOpts o;
    o.sbw = std::max(1, gw / 2); o.sbh = std::max(1, gh / 4); // (coarse: a letter is picked by its ink, not its outline)
    o.dither = pr ? std::min(1.0f, std::max(0.0f, pr[0])) : 0.0f;
    o.pixW = 0.15f * (pr ? std::min(5.0f, std::max(0.0f, pr[1])) : 1.0f);
    o.smooth = 0;
    o.toneW = 3.0f;
    // ASCII art reads brightness as ink: the glyphs are matched on the picture's
    // lightness alone, white ink on black paper (inverted: black on white), then
    // each takes its colour - the cell's hue, brightened (colour), else the ink
    // (white = the densest glyph there is: the lightness is scaled to the set's ink)
    const std::vector<MGlyph> gl = m_glyphs((const uint8_t *)glyphsP, gw, gh, ok, pens, o.sbw, o.sbh);
    float maxInk = 0.05f;
    for (const MGlyph &g : gl) maxInk = std::max(maxInk, g.cbar);
    // runs of one letter, not a jumble of look-alikes. Scaled to the set's ink: a few thin
    // characters differ by little, and the full bonus made every cell the blank before it
    // (Rick 2026-12-25: 17 picked, none shown)
    o.same = 1500.0f * std::min(1.0f, (maxInk / 0.39f) * (maxInk / 0.39f));
    const std::vector<Px> px = shrink(src, sw, sh, cols * gw, rows * gh);
    // the picture's own lightness range stretched to the glyphs' (1st..99th percentile):
    // its brightest part gets the densest characters, its darkest none
    std::vector<Px> lum(px.size());
    std::vector<int> hist(256, 0);
    long nOp = 0;
    for (size_t i = 0; i < px.size(); ++i) {
        float l = 0.299f * px[i].r + 0.587f * px[i].g + 0.114f * px[i].b;
        if (invert) l = 255.0f - l;
        lum[i] = Px{l, l, l, px[i].a};
        if (px[i].a >= 128) { hist[std::min(255, std::max(0, (int)l))]++; ++nOp; }
    }
    float lo = 0, hi = 255;
    bool flat = false; // one tone on a see-through layer: there is only its shape to show, so it is all ink
    if (nOp > 0) {
        long acc = 0; int k = 0;
        for (; k < 256; ++k) { acc += hist[k]; if (acc >= nOp / 100) break; }
        lo = (float)k; acc = 0;
        for (k = 255; k >= 0; --k) { acc += hist[k]; if (acc >= nOp / 100) break; }
        hi = (float)k;
        if (hi - lo < 32) { lo = 0; hi = 255; flat = nOp < (long)px.size(); }
    }
    const std::vector<Px> raw = (pr && pr[1] <= 0) ? lum : std::vector<Px>(); // (DETAIL 0: the lightness as it is)
    const float eq = 0.3f, gam = 1.2f; // (part histogram-equalised: the subject stands off a dull background; darks kept dark)
    std::vector<float> cdf(256, 0.0f);
    { long acc = 0; for (int k = 0; k < 256; ++k) { acc += hist[k]; cdf[k] = nOp ? (float)acc / nOp : k / 255.0f; } }
    // (from the darkest tone up: a big black background is not a reason to put ink on it)
    const float c0 = cdf[(int)lo];
    for (float &v : cdf) v = c0 < 1.0f ? std::max(0.0f, (v - c0) / (1.0f - c0)) : 0.0f;
    for (Px &q : lum) {
        const float lin = std::min(1.0f, std::max(0.0f, (q.r - lo) / (hi - lo)));
        float l = (1 - eq) * lin + eq * cdf[std::min(255, std::max(0, (int)q.r))];
        l = flat ? 1.0f : powf(l, gam);
        q.r = q.g = q.b = l * 255.0f * maxInk;
    }
    const std::vector<RGBf> bw = {RGBf{0, 0, 0}, RGBf{255, 255, 255}};
    o.lab = false;
    o.fgOk.assign(2, true); o.bgOk.assign(2, true);
    o.fgFixed = 1; o.bgFixed = 0;
    int32_t *out = (int32_t *)outP;
    if (pr && pr[1] <= 0) ink_grid(raw, flat, cols, rows, gw, gh, gl, o.dither, out);
    else match_grid(lum, cols, rows, gw, gh, gl, bw, o, out);
    const int W = cols * gw;
    for (int cy = 0; cy < rows; ++cy)
        for (int cx = 0; cx < cols; ++cx) {
            int32_t &oc = out[(size_t)cy * cols + cx];
            const bool clr = (oc & (1 << 24)) != 0;
            int f = ink;
            if (colour && !clr) {
                double r = 0, g = 0, b = 0, a = 0;
                for (int y = 0; y < gh; ++y)
                    for (int x = 0; x < gw; ++x) {
                        const Px &p = px[(size_t)(cy * gh + y) * W + cx * gw + x];
                        r += p.r * p.a; g += p.g * p.a; b += p.b * p.a; a += p.a;
                    }
                if (a > 0) {
                    RGBf c{(float)(r / a), (float)(g / a), (float)(b / a)};
                    const float mx = std::max(c.r, std::max(c.g, c.b));
                    if (mx > 1.0f) { const float k = powf(255.0f / mx, 0.75f); c.r *= k; c.g *= k; c.b *= k; } // (its hue, brightened most of the way)
                    const RGBf L = oklab(c);
                    float bd = 3.4e38f;
                    for (int i = 0; i < palN; ++i) {
                        if (i == paper) continue;
                        const float d = d2(L, oklab(pf[i]));
                        if (d < bd) { bd = d; f = i; }
                    }
                }
            }
            oc = invert ? cell(oc & 255, paper, f, clr) : cell(oc & 255, f, paper, clr);
        }
}

// -----------------------------------------------------------------------------
// Draw a converter's cells (gj_tc_* out) into a 32-bit image dst (dw x dh, at least
// cols * gw x rows * gh): glyph ink in the fg colour, the rest in the bg; a clear
// cell (bit 24) is see-through (0).
// -----------------------------------------------------------------------------
// nine: 9 px cells (VGA): a ninth column, the eighth repeated for the line-drawing
// characters 192-223, else the background - as DRAW's TEXTMODE layers draw them.
extern "C" void gj_tc_render(intptr_t cellsP, int32_t cols, int32_t rows, intptr_t glyphsP, int32_t gw, int32_t gh,
                             intptr_t pal, int32_t palN, intptr_t dstP, int32_t dw, int32_t dh, int32_t nine) {
    if (!cellsP || !glyphsP || !pal || !dstP || palN < 1 || gw < 1 || gh < 1) return;
    const int32_t *cells = (const int32_t *)cellsP;
    const uint8_t *G = (const uint8_t *)glyphsP;
    const uint32_t *P = (const uint32_t *)pal;
    uint32_t *d = (uint32_t *)dstP;
    const int np = gw * gh;
    const int cw = nine ? gw + 1 : gw;
    for (int32_t cy = 0; cy < rows; ++cy) {
        for (int32_t cx = 0; cx < cols; ++cx) {
            const int32_t c = cells[(size_t)cy * cols + cx];
            const int ch = c & 255;
            const uint8_t *m = G + (size_t)ch * np;
            const int fi = (c >> 8) & 255, bi = (c >> 16) & 255;
            const uint32_t fg = 0xFF000000u | (P[fi < palN ? fi : 0] & 0xFFFFFFu);
            const uint32_t bg = (c & (1 << 24)) ? 0u : (0xFF000000u | (P[bi < palN ? bi : 0] & 0xFFFFFFu));
            const bool line = ch >= 192 && ch <= 223;
            for (int y = 0; y < gh; ++y) {
                const int32_t py = cy * gh + y;
                if (py >= dh) break;
                uint32_t *row = d + (size_t)py * dw;
                for (int x = 0; x < cw; ++x) {
                    const int32_t px = cx * cw + x;
                    if (px >= dw) break;
                    bool ink;
                    if (x < gw) ink = m[y * gw + x] != 0;
                    else ink = line && m[y * gw + gw - 1] != 0;
                    row[px] = (c & (1 << 24)) ? 0u : (ink ? fg : bg);
                }
            }
        }
    }
}

// The adjustments before a conversion, in place on a 32-bit image (0xAARRGGBB): kaleidotron's
// (src/app.rs apply_op, Rick's own presets use them), in its default order. prm (float[11]):
//   0 brightness -1..1   1 contrast -1..1   2 gamma 0.1..3 (1 = as it is)   3 shadows -1..1
//   4 highlights -1..2   5 posterize (levels; < 2 = off)   6 invert 0..1   7 hue -1..1 (x 180 deg)
//   8 saturation -1..3 (x (1 + s))   9 vibrance -1..3   10 sharpen 0..3 (unsharp, 3 x 3 cross)
// All 0 (gamma 1) = as it is. See-through pixels are left alone.
namespace gjtc {
static inline uint8_t cl8(float v) { return (uint8_t)(v < 0 ? 0 : v > 255 ? 255 : v + 0.5f); }
static void lut_apply(uint32_t *p, size_t n, const uint8_t *lut) {
    for (size_t i = 0; i < n; ++i) {
        const uint32_t c = p[i];
        if ((c >> 24) == 0) continue;
        p[i] = (c & 0xFF000000u) | ((uint32_t)lut[(c >> 16) & 255] << 16) | ((uint32_t)lut[(c >> 8) & 255] << 8) | lut[c & 255];
    }
}
static void rgb_hsl(uint32_t c, float &h, float &s, float &l) {
    const float r = ((c >> 16) & 255) / 255.0f, g = ((c >> 8) & 255) / 255.0f, b = (c & 255) / 255.0f;
    const float mx = std::max(r, std::max(g, b)), mn = std::min(r, std::min(g, b));
    l = (mx + mn) / 2; const float d = mx - mn;
    if (d < 1e-6f) { h = 0; s = 0; return; }
    s = std::min(1.0f, std::max(0.0f, d / (1 - std::fabs(2 * l - 1))));
    float hh;
    if (mx == r) { hh = std::fmod((g - b) / d, 6.0f); if (hh < 0) hh += 6; }
    else if (mx == g) hh = (b - r) / d + 2;
    else hh = (r - g) / d + 4;
    h = std::fmod(60 * hh + 360.0f, 360.0f);
}
static uint32_t hsl_rgb(uint32_t a, float h, float s, float l) {
    const float c = (1 - std::fabs(2 * l - 1)) * s, hp = h / 60;
    float m2 = std::fmod(hp, 2.0f); if (m2 < 0) m2 += 2;
    const float x = c * (1 - std::fabs(m2 - 1));
    float r1, g1, b1;
    switch ((int)hp) { case 0: r1 = c; g1 = x; b1 = 0; break; case 1: r1 = x; g1 = c; b1 = 0; break;
        case 2: r1 = 0; g1 = c; b1 = x; break; case 3: r1 = 0; g1 = x; b1 = c; break;
        case 4: r1 = x; g1 = 0; b1 = c; break; default: r1 = c; g1 = 0; b1 = x; }
    const float m = l - c / 2;
    auto to = [&](float v) { v = (v + m) * 255.0f; return (uint32_t)(v < 0 ? 0 : v > 255 ? 255 : v + 0.5f); };
    return (a & 0xFF000000u) | (to(r1) << 16) | (to(g1) << 8) | to(b1);
}
template <class F> static void hsl_apply(uint32_t *p, size_t n, F f) {
    for (size_t i = 0; i < n; ++i) {
        if ((p[i] >> 24) == 0) continue;
        float h, s, l; rgb_hsl(p[i], h, s, l); f(h, s, l); p[i] = hsl_rgb(p[i], h, s, l);
    }
}
} // namespace gjtc

extern "C" void gj_tc_adjust(intptr_t imgP, int32_t w, int32_t h, intptr_t prmP) {
    using namespace gjtc;
    if (!imgP || !prmP || w < 1 || h < 1) return;
    uint32_t *p = (uint32_t *)imgP;
    const float *a = (const float *)prmP;
    const size_t n = (size_t)w * h;
    uint8_t lut[256];
    if (a[0] != 0) { const float b = a[0] * 255; for (int i = 0; i < 256; ++i) lut[i] = cl8(i + b); lut_apply(p, n, lut); }
    if (a[1] != 0) {
        const float c = std::min(255.0f, std::max(-255.0f, a[1] * 255)), cf = (259 * (c + 255)) / (255 * (259 - c));
        for (int i = 0; i < 256; ++i) lut[i] = cl8((i - 128.0f) * cf + 128);
        lut_apply(p, n, lut);
    }
    if (std::fabs(a[2] - 1) >= 1e-4f) { const float inv = 1 / std::max(0.01f, a[2]); for (int i = 0; i < 256; ++i) lut[i] = cl8(std::pow(i / 255.0f, inv) * 255); lut_apply(p, n, lut); }
    if (a[3] != 0) { for (int i = 0; i < 256; ++i) { const float v = i / 255.0f; lut[i] = cl8((v + a[3] * (1 - v) * (1 - v)) * 255); } lut_apply(p, n, lut); }
    if (a[4] != 0) { for (int i = 0; i < 256; ++i) { const float v = i / 255.0f; lut[i] = cl8((v + a[4] * v * v) * 255); } lut_apply(p, n, lut); }
    const float lv = std::round(a[5]);
    if (lv >= 2) { for (int i = 0; i < 256; ++i) { const float v = i / 255.0f; lut[i] = cl8(std::round(v * (lv - 1)) / (lv - 1) * 255); } lut_apply(p, n, lut); }
    if (a[6] > 0) { const float t = std::min(1.0f, a[6]); for (int i = 0; i < 256; ++i) lut[i] = cl8(i * (1 - t) + (255 - i) * t); lut_apply(p, n, lut); }
    if (a[7] != 0) { const float deg = a[7] * 180; hsl_apply(p, n, [&](float &hh, float &, float &) { hh = std::fmod(hh + deg + 720.0f, 360.0f); }); }
    if (a[8] != 0) { const float m = std::max(0.0f, 1 + a[8]); hsl_apply(p, n, [&](float &, float &s, float &) { s = std::min(1.0f, std::max(0.0f, s * m)); }); }
    if (a[9] != 0) { const float v = a[9]; hsl_apply(p, n, [&](float &, float &s, float &) { s = std::min(1.0f, std::max(0.0f, s * (1 + v * (1 - s)))); }); }
    if (a[10] > 0) {
        const std::vector<uint32_t> src(p, p + n);
        const float amt = a[10], ctr = 1 + 4 * amt;
        for (int y = 0; y < h; ++y)
            for (int x = 0; x < w; ++x) {
                const size_t i = (size_t)y * w + x;
                if ((src[i] >> 24) == 0) continue;
                uint32_t o = src[i] & 0xFF000000u;
                for (int sh = 16; sh >= 0; sh -= 8) {
                    const float cv = (float)((src[i] >> sh) & 255);
                    auto nb = [&](int nx, int ny) -> float {
                        if (nx < 0 || ny < 0 || nx >= w || ny >= h) return cv;
                        const uint32_t q = src[(size_t)ny * w + nx];
                        return (q >> 24) == 0 ? cv : (float)((q >> sh) & 255);
                    };
                    o |= (uint32_t)cl8(cv * ctr - amt * (nb(x - 1, y) + nb(x + 1, y) + nb(x, y - 1) + nb(x, y + 1))) << sh;
                }
                p[i] = o;
            }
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
