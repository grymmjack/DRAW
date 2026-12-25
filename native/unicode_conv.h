#pragma once
// Picture -> UNICODE text art (CONVERT TO > UNICODE..., GUI/TEXTCONV; Rick 2026-12-25): each cell
// becomes one character in two colours. The mosaics (halves, quadrants, sextants, octants) are cut
// where the cell's two farthest colours part; Braille puts its dots on black; letters go by how much
// ink they have, the one of that much ink whose shape is nearest. Pure: DEV/textconv/unicode.cpp.
//
// Out: the layer's own cells, 4 bytes each (native/uni_cell.h), and its palette: the first 16
// colours are the caller's and stay, up to 240 more are the picture's.
#include "uni_cell.h"
#include <cmath>
#include <algorithm>
#include <map>
#include <vector>

namespace ucv {
struct V { double c[3]; double a; };
enum { HALF, QUAD, SEXT, OCT, BRAILLE, LETTERS, BASE = 16, MAXPAL = 256 };

inline double d2(const V &p, const V &q) { double s = 0; for (int i = 0; i < 3; i++) s += (p.c[i] - q.c[i]) * (p.c[i] - q.c[i]); return s; }
inline double lum(const V &p) { return .3 * p.c[0] + .59 * p.c[1] + .11 * p.c[2]; }
inline uint32_t rgb(const V &p) { uint32_t r = 0xFF000000u; for (int i = 0; i < 3; i++) r |= (uint32_t)std::min(255., std::max(0., p.c[i] + .5)) << (16 - i * 8); return r; }

// the picture as dw x dh averages, by how much of each pixel shows
inline std::vector<V> shrink(const uint32_t *s, int sw, int sh, int dw, int dh) {
  std::vector<V> o((size_t)dw * dh, V{{0, 0, 0}, 0});
  for (int y = 0; y < dh; y++) for (int x = 0; x < dw; x++) {
    int y0 = (int)((int64_t)y * sh / dh), y1 = std::min(sh, std::max(y0 + 1, (int)((int64_t)(y + 1) * sh / dh)));
    int x0 = (int)((int64_t)x * sw / dw), x1 = std::min(sw, std::max(x0 + 1, (int)((int64_t)(x + 1) * sw / dw)));
    double t[4] = {0, 0, 0, 0}; int n = 0;
    for (int v = y0; v < y1; v++) for (int u = x0; u < x1; u++) {
      uint32_t p = s[(size_t)v * sw + u]; double a = p >> 24; n++; t[3] += a;
      for (int i = 0; i < 3; i++) t[i] += (p >> (16 - i * 8) & 255) * a;
    }
    V &d = o[(size_t)y * dw + x]; if (t[3] > 0) { for (int i = 0; i < 3; i++) d.c[i] = t[i] / t[3]; d.a = t[3] / n; }
  }
  return o;
}

// a character's pixels, w x h (a page 0 one from the layer's font)
inline const uint8_t *glyph(int code, int w, int h, const uint8_t *atlas) {
  static std::map<std::pair<int, int>, std::vector<char>> cache;
  int pg = code >> 8; if (pg < 1) return atlas + (size_t)(code & 255) * w * h;
  auto &g = cache[{pg, w * 1000 + h}];
  if (g.empty()) { g.resize((size_t)256 * w * h); uc_bits(pg, w, h, g.data()); }
  return (const uint8_t *)g.data() + (size_t)(code & 255) * w * h;
}

struct L { int code; double cov, part[8]; };
// the characters it may use, the emptiest first; two that look the same count once
inline std::vector<L> letters(const int16_t *codes, int n, int gw, int gh, const uint8_t *atlas) {
  std::vector<L> v; std::map<std::string, int> seen;
  for (int i = 0; i < n; i++) {
    const uint8_t *g = glyph(codes[i], gw, gh, atlas);
    if (!seen.insert({std::string((const char *)g, gw * gh), 1}).second) continue;
    L l{codes[i], 0, {0}}; int in[8] = {0};
    for (int y = 0; y < gh; y++) for (int x = 0; x < gw; x++) { int k = y * 4 / gh * 2 + x * 2 / gw; in[k]++; if (g[y * gw + x]) l.cov++, l.part[k]++; }
    for (int k = 0; k < 8; k++) l.part[k] /= std::max(1, in[k]);
    l.cov /= gw * gh; v.push_back(l);
  }
  std::stable_sort(v.begin(), v.end(), [](const L &a, const L &b) { return a.cov < b.cov; });
  return v;
}

inline double lin(double c) { c /= 255; return c <= .04045 ? c / 12.92 : std::pow((c + .055) / 1.055, 2.4); }
inline V oklab(uint32_t p) {
  double r = lin(p >> 16 & 255), g = lin(p >> 8 & 255), b = lin(p & 255);
  double l = std::cbrt(.4122 * r + .5363 * g + .0514 * b), m = std::cbrt(.2119 * r + .6807 * g + .1074 * b), s = std::cbrt(.0883 * r + .2817 * g + .63 * b);
  return V{{.2105 * l + .7936 * m - .0041 * s, 1.978 * l - 2.4286 * m + .4506 * s, .0259 * l + .7828 * m - .8087 * s}, 1};
}
} // namespace ucv

// way 0-5: half, quadrant, sextant, octant, Braille, letters (codes: n INTEGERs, those it may use).
// colours 0: any (the 240 best), 1: xterm's 256 (its cube and greys), 2: the fixN of fix.
// cells: 4 bytes each; pal: 256 of 0xFFRRGGBB, the first 16 set. The number of colours in it now.
inline int32_t uv_convert(intptr_t src, int32_t sw, int32_t sh, int32_t cols, int32_t rows, int32_t gw, int32_t gh, intptr_t atlas,
                          int32_t way, int32_t colours, intptr_t fix, int32_t fixN, intptr_t codes, int32_t codeN, intptr_t cellsP, intptr_t palP) {
  using namespace ucv;
  uint8_t *C = (uint8_t *)cellsP; uint32_t *P = (uint32_t *)palP;
  if (!src || !C || !P || sw < 1 || sh < 1 || cols < 1 || rows < 1) return BASE;
  const int sx = way == HALF ? 1 : 2, sy = way <= QUAD ? 2 : way == SEXT ? 3 : 4, np = sx * sy;
  auto S = shrink((const uint32_t *)src, sw, sh, cols * sx, rows * sy);
  std::vector<L> ls; if (way == LETTERS && codes && codeN > 0) ls = letters((const int16_t *)codes, codeN, gw, gh, (const uint8_t *)atlas);
  std::vector<uint32_t> want((size_t)cols * rows * 2, 0);  // text, background (0: none, black or clear)
  for (int r = 0; r < rows; r++) for (int c = 0; c < cols; c++) {
    size_t at = (size_t)r * cols + c; uint8_t *cell = C + at * 4; V q[8]; int show = 0, nShow = 0;
    for (int k = 0; k < np; k++) { q[k] = S[(size_t)(r * sy + k / sx) * cols * sx + c * sx + k % sx]; if (q[k].a >= 128) show |= 1 << k, nShow++; }
    uc::put(cell, 32, 7, 0, uc::FL_EMPTY); if (!nShow) continue;
    const bool whole = nShow == np;
    auto mean = [&](int bits) { V s{{0, 0, 0}, 0}; int n = 0; for (int k = 0; k < np; k++) if (bits >> k & 1) { n++; for (int i = 0; i < 3; i++) s.c[i] += q[k].c[i]; } if (n) for (double &v : s.c) v /= n; return s; };
    if (way == LETTERS) {
      V m = mean(show); double top = std::max(m.c[0], std::max(m.c[1], m.c[2])) / 255 * nShow / np; int code = 32;
      if (top > .02 && !ls.empty()) {
        // how bright = how far along; of those near there, the shape that is nearest
        int n = (int)ls.size(), i0 = std::min(n - 1, (int)(std::pow(top, 1.3) * n)), win = n / 16; double bd = 1e9, ml = std::max(1., lum(m));
        for (int i = std::max(0, i0 - win); i <= std::min(n - 1, i0 + win); i++) {
          double e = 0; for (int k = 0; k < 8; k++) { double t = (show >> k & 1 ? lum(q[k]) / ml : 0) * ls[i0].cov - ls[i].part[k]; e += t * t; }
          e += std::abs(i - i0) * 1e-4; if (e < bd) bd = e, code = ls[i].code;
        }
        double up = std::pow(top, .6) * np / nShow; for (double &v : m.c) v /= up;
      }
      uc::put(cell, code, 7, 0, whole ? 0 : uc::FL_CLEAR); want[at * 2] = rgb(m); continue;
    }
    if (way == BRAILLE) {
      static const double T[8] = {.2, .7, .55, .35, .3, .8, .65, .45}; int on = 0;
      for (int k = 0; k < 8; k++) if (show >> k & 1 && lum(q[k]) / 255 > T[k]) on |= 1 << k;
      if (!on) { uc::put(cell, 32, 7, 0, whole ? 0 : uc::FL_EMPTY); continue; }
      V f = mean(on); double mx = std::max(1., std::max(f.c[0], std::max(f.c[1], f.c[2]))), g = std::sqrt(255 / mx); for (double &v : f.c) v *= g;
      uc::put(cell, uc::braille(on), 7, 0, whole ? 0 : uc::FL_CLEAR); want[at * 2] = rgb(f); continue;
    }
    int on = show; V A = mean(show), B = A; bool two = false;
    if (whole) {
      V a = q[0], b = q[0]; double bd = 0;
      for (int i = 0; i < np; i++) for (int j = i + 1; j < np; j++) { double d = d2(q[i], q[j]); if (d > bd) bd = d, a = q[i], b = q[j]; }
      for (int t = 0; t < 3 && bd > 0; t++) {
        int o = 0; for (int k = 0; k < np; k++) if (d2(q[k], a) < d2(q[k], b)) o |= 1 << k;
        if (!o || o == show) break;
        on = o; A = a = mean(o); B = b = mean(show & ~o); two = true;
      }
      if (two && rgb(A) == rgb(B)) two = false, on = show;
    }
    int code = on == show && whole ? 219 : uc::from(uc::widen(on, sx, sy)); if (code < 0) code = 219;
    uc::put(cell, code, 7, 0, whole ? 0 : uc::FL_CLEAR); want[at * 2] = rgb(A); if (two) want[at * 2 + 1] = rgb(B);
  }
  // the colours: as many as there is room for
  std::vector<uint32_t> px; for (uint32_t w : want) if (w) px.push_back(w);
  std::map<uint32_t, uint32_t> to; for (uint32_t w : px) to[w] = w;
  if (colours == 1 || (colours == 2 && fix && fixN > 0)) {
    std::vector<uint32_t> f;
    if (colours == 2) for (int i = 0; i < fixN; i++) f.push_back(((const uint32_t *)fix)[i] | 0xFF000000u);
    else { const int v[] = {0, 95, 135, 175, 215, 255}; for (int i = 0; i < 216; i++) f.push_back(0xFF000000u | v[i / 36] << 16 | v[i / 6 % 6] << 8 | v[i % 6]); for (int i = 0; i < 24; i++) f.push_back(0xFF000000u | (8 + i * 10) * 0x10101); }
    std::vector<V> lab; for (uint32_t p : f) lab.push_back(oklab(p));
    for (auto &t : to) { V l = oklab(t.first); double bd = 1e9; for (size_t i = 0; i < f.size(); i++) { double d = d2(l, lab[i]); if (d < bd) bd = d, t.second = f[i]; } }
  } else if (to.size() > MAXPAL - BASE) {
    std::vector<uint32_t> was = px; uc_reduce((intptr_t)px.data(), (int32_t)px.size(), MAXPAL - BASE);
    for (size_t i = 0; i < px.size(); i++) to[was[i]] = px[i];
  }
  int n = BASE; std::map<uint32_t, int> slot; for (int i = BASE - 1; i >= 0; i--) slot[P[i] | 0xFF000000u] = i;
  for (auto &t : to) if (!slot.count(t.second)) {
    if (n < MAXPAL) { P[n] = t.second; slot[t.second] = n++; continue; }
    V l = oklab(t.second); double bd = 1e9; int b = 0; for (int i = 0; i < n; i++) { double d = d2(l, oklab(P[i])); if (d < bd) bd = d, b = i; }
    slot[t.second] = b;
  }
  for (size_t i = 0; i < want.size(); i++) if (want[i]) C[i / 2 * 4 + 1 + i % 2] = (uint8_t)slot[to[want[i]]];
  return n;
}

// the cells drawn at the font's size, gw x gh each, into dst (dw x dh of 0xAARRGGBB)
inline void uv_render(intptr_t cellsP, int32_t cols, int32_t rows, intptr_t atlas, int32_t gw, int32_t gh, intptr_t palP, intptr_t dstP, int32_t dw, int32_t dh) {
  const uint8_t *C = (const uint8_t *)cellsP; const uint32_t *P = (const uint32_t *)palP; uint32_t *D = (uint32_t *)dstP;
  if (!C || !P || !D || !atlas) return;
  for (int r = 0; r < rows; r++) for (int c = 0; c < cols; c++, C += 4) {
    const bool empty = C[3] & uc::FL_EMPTY; const uint8_t *g = ucv::glyph(uc::code(C), gw, gh, (const uint8_t *)atlas);
    const uint32_t f = P[C[1]] | 0xFF000000u, b = C[3] & uc::FL_CLEAR ? 0 : P[C[2]] | 0xFF000000u;
    for (int y = 0; y < gh && r * gh + y < dh; y++) for (int x = 0; x < gw && c * gw + x < dw; x++) D[(size_t)(r * gh + y) * dw + c * gw + x] = empty ? 0 : g[y * gw + x] ? f : b;
  }
}
