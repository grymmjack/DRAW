#pragma once
// Picture -> UNICODE text art (CONVERT TO > UNICODE..., GUI/TEXTCONV; Rick 2026-12-25): each cell
// becomes one character in two colours. The mosaics (halves, quadrants, sextants, octants) are cut
// where the cell's two farthest colours part; Braille puts its dots on black; letters are
// the ones with their ink where the cell is light, wide ones over two cells where that is nearer. Pure: DEV/textconv/unicode.cpp.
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

struct L { int code; double cov, part[16]; };
// the characters it may use by how their ink lies in 2 x 4 parts of a cell - N one cell wide, Z over two
// (native/uni_cell.h: 4 x 4 parts); two that look the same count once. lo, hi: the least and most ink
struct letters {
  std::vector<L> N, Z; double lo = 0, hi = 1;
  letters(const int16_t *codes, int n, int gw, int gh, const uint8_t *atlas) {
    std::map<std::string, int> seen; std::vector<double> all; std::map<int, std::vector<char>> two;
    for (int i = 0; i < n; i++) {
      const bool wide = uc_wide(codes[i]); const int w = wide ? gw * 2 : gw, px = wide ? 4 : 2, pg = codes[i] >> 8;
      const uint8_t *g;
      if (wide) { auto &b = two[pg]; if (b.empty()) { b.resize((size_t)256 * w * gh); uc_bits_wide(pg, w, gh, b.data()); } g = (const uint8_t *)b.data() + (size_t)(codes[i] & 255) * w * gh; }
      else g = glyph(codes[i], gw, gh, atlas);
      if (!seen.insert({std::string((const char *)g, w * gh), 1}).second) continue;
      L l{codes[i], 0, {0}}; int in[16] = {0};
      for (int y = 0; y < gh; y++) for (int x = 0; x < w; x++) { int k = y * 4 / gh * px + x * px / w; in[k]++; if (g[y * w + x]) l.cov++, l.part[k]++; }
      for (int k = 0; k < px * 4; k++) l.part[k] /= std::max(1, in[k]);
      l.cov /= w * gh; all.push_back(l.cov); (wide ? Z : N).push_back(l);
    }
    if (all.empty()) return;
    std::sort(all.begin(), all.end()); lo = all[0]; hi = std::max(.05, all[(size_t)((all.size() - 1) * .98)]);
  }
};
struct fit { int code = 32; double e = 0; V f{{0, 0, 0}, 0}, b{{0, 0, 0}, 0}; };
// np pieces of one cell (8) or two (16), those of show to be seen: the character that has its ink where
// they are light. behind: the dark ones' colour is its ground, else that is black and bright = much ink
inline fit letter(const V *q, int np, int show, const std::vector<L> &ls, const letters &a, bool behind, int x, int y) {
  fit r; double t[16] = {0}, l[16], c[3] = {0, 0, 0}, ml = 0; int n = 0;
  for (int k = 0; k < np; k++) if (show >> k & 1) { l[k] = lum(q[k]); ml += l[k]; n++; for (int i = 0; i < 3; i++) c[i] += q[k].c[i]; }
  if (!n) return r;
  ml /= n; for (double &v : c) v /= n;
  if (behind) {
    V A{{0, 0, 0}, 0}, B = A; int na = 0;
    for (int k = 0; k < np; k++) { const bool up = l[k] >= ml - 1e-6; na += up; for (int i = 0; i < 3; i++) (up ? A : B).c[i] += q[k].c[i]; }
    for (int i = 0; i < 3; i++) A.c[i] /= na, B.c[i] = na < np ? B.c[i] / (np - na) : A.c[i];
    const double la = lum(A), lb = lum(B);
    int i0 = 0, j0 = 0; double apart = 0;
    if (la - lb < 30) for (int i = 0; i < np; i++) for (int j = i + 1; j < np; j++) { const double d = d2(q[i], q[j]); if (d > apart) apart = d, i0 = i, j0 = j; }
    if (apart > 2500) {  // (as light as each other, but two colours: by those)
      if (lum(q[i0]) < lum(q[j0])) std::swap(i0, j0);
      A = B = V{{0, 0, 0}, 0}; na = 0;
      for (int k = 0; k < np; k++) { const bool up = d2(q[k], q[i0]) < d2(q[k], q[j0]); na += up; t[k] = up; for (int i = 0; i < 3; i++) (up ? A : B).c[i] += q[k].c[i]; }
      for (int i = 0; i < 3; i++) r.f.c[i] = A.c[i] / na, r.b.c[i] = B.c[i] / (np - na);
    } else if (la - lb < 30) { for (int i = 0; i < 3; i++) r.f.c[i] = std::min(255., c[i] * 1.22 + 22), r.b.c[i] = c[i] * .72; for (int k = 0; k < np; k++) t[k] = .45; }
    else { r.f = A; r.b = B; for (int k = 0; k < np; k++) t[k] = std::max(0., std::min(1., (l[k] - lb) / (la - lb))); }
  } else {
    const double top = std::max(c[0], std::max(c[1], c[2])) / 255; if (top < .02) return r;
    const double T = a.lo + (a.hi - a.lo) * std::pow(top, 1.3), up = std::pow(top, .6);
    for (int k = 0; k < np; k++) if (show >> k & 1) t[k] = std::min(1., l[k] / std::max(1., ml) * T);
    for (int i = 0; i < 3; i++) r.f.c[i] = std::min(255., c[i] / up);
  }
  r.e = 1e9; uint32_t h = (uint32_t)x * 73856093u ^ (uint32_t)y * 19349663u;
  for (size_t i = 0; i < ls.size(); i++) {  // (a little by chance: an even area is not one character over and over)
    uint32_t z = h ^ (uint32_t)i * 83492791u; z = (z ^ z >> 15) * 2246822519u; const double by = 1 + .2 * ((z ^ z >> 13) & 1023) / 1023; double e = 0;
    for (int k = 0; k < np && e * by < r.e; k++) e += (t[k] - ls[i].part[k]) * (t[k] - ls[i].part[k]);
    if (e * by < r.e) r.e = e * by, r.code = ls[i].code;
  }
  return r;
}

inline double lin(double c) { c /= 255; return c <= .04045 ? c / 12.92 : std::pow((c + .055) / 1.055, 2.4); }
inline V oklab(uint32_t p) {
  double r = lin(p >> 16 & 255), g = lin(p >> 8 & 255), b = lin(p & 255);
  double l = std::cbrt(.4122 * r + .5363 * g + .0514 * b), m = std::cbrt(.2119 * r + .6807 * g + .1074 * b), s = std::cbrt(.0883 * r + .2817 * g + .63 * b);
  return V{{.2105 * l + .7936 * m - .0041 * s, 1.978 * l - 2.4286 * m + .4506 * s, .0259 * l + .7828 * m - .8087 * s}, 1};
}
} // namespace ucv

// way 0-5: half, quadrant, sextant, octant, Braille, letters (codes: n INTEGERs, those it may use).
// behind: letters stand on the colour of the cell's dark parts, else on black.
// colours 0: any (the 240 best), 1: xterm's 256 (its cube and greys), 2: the fixN of fix.
// cells: 4 bytes each; pal: 256 of 0xFFRRGGBB, the first 16 set. The number of colours in it now.
inline int32_t uv_convert(intptr_t src, int32_t sw, int32_t sh, int32_t cols, int32_t rows, int32_t gw, int32_t gh, intptr_t atlas,
                          int32_t way, int32_t colours, intptr_t fix, int32_t fixN, intptr_t codes, int32_t codeN, int32_t behind, intptr_t cellsP, intptr_t palP) {
  using namespace ucv;
  uint8_t *C = (uint8_t *)cellsP; uint32_t *P = (uint32_t *)palP;
  if (!src || !C || !P || sw < 1 || sh < 1 || cols < 1 || rows < 1) return BASE;
  const int sx = way == HALF ? 1 : 2, sy = way <= QUAD ? 2 : way == SEXT ? 3 : 4, np = sx * sy;
  auto S = shrink((const uint32_t *)src, sw, sh, cols * sx, rows * sy);
  std::vector<uint32_t> want((size_t)cols * rows * 2, 0);  // text, background (0: none, black or clear)
  if (way == LETTERS) {
    const letters ls((const int16_t *)codes, codes ? codeN : 0, gw, gh, (const uint8_t *)atlas);
    auto part = [&](int c, int r, int w, V *q) { int show = 0; for (int k = 0; k < 8 * w; k++) { q[k] = S[(size_t)(r * 4 + k / (2 * w)) * cols * 2 + c * 2 + k % (2 * w)]; if (q[k].a >= 128) show |= 1 << k; } return show; };
    auto put = [&](int c, int r, int show, int all, const fit &m, int code) {
      size_t at = (size_t)r * cols + c; if (!show) { uc::put(C + at * 4, 32, 7, 0, uc::FL_EMPTY); return; }
      uc::put(C + at * 4, code, 7, 0, show == all ? 0 : uc::FL_CLEAR); want[at * 2] = rgb(m.f); if (behind && show == all) want[at * 2 + 1] = rgb(m.b);
    };
    for (int r = 0; r < rows; r++) for (int c = 0; c < cols; c++) {
      V q[16]; const int s1 = part(c, r, 1, q); fit a = letter(q, 8, s1, ls.N, ls, behind && s1 == 255, c, r);
      if (c + 1 < cols && s1 && !ls.Z.empty()) {
        const int s2 = part(c + 1, r, 1, q); const fit b = letter(q, 8, s2, ls.N, ls, behind && s2 == 255, c + 1, r);
        const int s = part(c, r, 2, q); const fit z = letter(q, 16, s, ls.Z, ls, behind && s == 65535, c, r);
        if (s2 && z.code != 32 && (ls.N.size() < 2 || z.e < a.e + b.e)) { put(c, r, s, 65535, z, z.code); put(c + 1, r, s, 65535, z, 32); c++; continue; }
      }
      put(c, r, s1, 255, a, a.code);
    }
  } else for (int r = 0; r < rows; r++) for (int c = 0; c < cols; c++) {
    size_t at = (size_t)r * cols + c; uint8_t *cell = C + at * 4; V q[8]; int show = 0, nShow = 0;
    for (int k = 0; k < np; k++) { q[k] = S[(size_t)(r * sy + k / sx) * cols * sx + c * sx + k % sx]; if (q[k].a >= 128) show |= 1 << k, nShow++; }
    uc::put(cell, 32, 7, 0, uc::FL_EMPTY); if (!nShow) continue;
    const bool whole = nShow == np;
    auto mean = [&](int bits) { V s{{0, 0, 0}, 0}; int n = 0; for (int k = 0; k < np; k++) if (bits >> k & 1) { n++; for (int i = 0; i < 3; i++) s.c[i] += q[k].c[i]; } if (n) for (double &v : s.c) v /= n; return s; };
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
  std::map<int, std::vector<char>> two; auto gap = [](const uint8_t *k) { int c = uc::code(k); return k[3] & uc::FL_EMPTY || c == 32 || c == 0 || c == 255; };
  for (int r = 0; r < rows; r++) { const uint8_t *half = nullptr; uint32_t hf = 0; for (int c = 0; c < cols; c++, C += 4) {
    const bool empty = C[3] & uc::FL_EMPTY; const int code = uc::code(C); const uint8_t *g = ucv::glyph(code, gw, gh, (const uint8_t *)atlas); int w = gw;
    uint32_t f = P[C[1]] | 0xFF000000u, b = empty || C[3] & uc::FL_CLEAR ? 0 : P[C[2]] | 0xFF000000u; bool ink = !empty;
    if (half) g = half, f = hf, w = gw * 2, ink = true, half = nullptr;  // (the right half of the one before)
    else if (!empty && c + 1 < cols && uc_wide(code) && gap(C + 4)) {
      auto &v = two[code >> 8]; if (v.empty()) { v.resize((size_t)512 * gw * gh); uc_bits_wide(code >> 8, gw * 2, gh, v.data()); }
      w = gw * 2; g = (const uint8_t *)v.data() + (size_t)(code & 255) * w * gh; half = g + gw; hf = f;
    }
    for (int y = 0; y < gh && r * gh + y < dh; y++) for (int x = 0; x < gw && c * gw + x < dw; x++) D[(size_t)(r * gh + y) * dw + c * gw + x] = ink && g[y * w + x] ? f : b;
  } }
}
