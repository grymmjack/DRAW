#pragma once
// Unicode characters in a TEXTMODE cell (TOOLS/TEXTMODE-UNI, a layer of kind UNICODE).
// A cell keeps its 4 bytes; a character is a code: 0 - 255 as before (CP437), 256 * page + n for
// the n-th character of one of 31 pages of 256 (ASSETS/FONTS/UNIFONT/unifont-pages.bin: GNU
// Unifont, SIL OFL 1.1). The page sits in the cell's flags byte, bits 3 - 7.
// The mosaic characters - quadrants, sextants (U+1FB00), octants (U+1CD00), quarter blocks - are
// one thing here: a mask of 2 x 12 parts, so any of them can be read, painted on, mirrored.
// Braille is dots, a mask of its own. They are drawn exactly at any cell size; the rest scale.
// WIDE: Unifont draws many symbols on 16 x 16. Such a character takes two cells: its own (the head) and
// a blank one right of it (TOOLS/TEXTMODE TM_wide%); with no blank there its halved drawing fits the one.
// Pure: DEV/vector/unit.cpp tests it.
#include <utility>
#include <algorithm>
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include <map>
#include <string>
#include <vector>

namespace uc {
enum { FL_CLEAR = 1, FL_EMPTY = 2, PAGES = 31, HALF = 1, QUAD, SEXT, OCT, BRAIL };
struct page { int32_t cp = 0; uint8_t cov[32] = {0}, g[4096] = {0}, wide[32] = {0}; std::vector<uint8_t> big; };
struct hit { int c, r, mask; uint32_t rgb[8]; };
inline std::vector<page> &pages() { static std::vector<page> p; return p; }
inline std::vector<hit> &hits() { static std::vector<hit> h; return h; }
inline int cols(int res) { return res == HALF ? 1 : 2; }
inline int rows(int res) { return res <= QUAD ? 2 : res == SEXT ? 3 : 4; }

inline int code_of(int cp) {
  auto &p = pages();
  for (size_t i = 0; i < p.size(); i++) if (p[i].cp == cp >> 8) return (int)(i + 1) * 256 + (cp & 255);
  return -1;
}
// the two cells of a wide character, 16 words of 16 px (big-endian); nullptr: it is one cell wide
inline const uint8_t *big(int code) {
  int p = code >> 8, i = code & 255; if (p < 1 || p > (int)pages().size()) return nullptr;
  auto &q = pages()[p - 1]; if (!(q.wide[i >> 3] >> (i & 7) & 1)) return nullptr;
  int n = 0; for (int k = 0; k < i; k++) n += q.wide[k >> 3] >> (k & 7) & 1;
  return (size_t)(n + 1) * 32 <= q.big.size() ? &q.big[(size_t)n * 32] : nullptr;
}
inline int cp_of(int code) { int p = code >> 8; return p < 1 || p > (int)pages().size() ? -1 : pages()[p - 1].cp * 256 + (code & 255); }

// bits (bit = y * w + x) of a w x h grid as 2 x 12 parts
inline int widen(int bits, int w, int h) {
  int m = 0;
  for (int y = 0; y < 12; y++) for (int x = 0; x < 2; x++) if (bits >> (y * h / 12 * w + (w == 2 ? x : 0)) & 1) m |= 1 << (y * 2 + x);
  return m;
}
struct maps { std::map<int, int> to, from; }; // code -> parts, parts -> code (the oldest character wins)
inline maps &M() {
  static maps m; static size_t built = (size_t)-1;
  if (built == pages().size()) return m;
  built = pages().size(); m = maps();
  auto put = [&](int code, int mask) { if (code < 0) return; m.to[code] = mask; m.from.emplace(mask, code); };
  auto cp = [&](int c, int mask) { put(code_of(c), mask); };
  put(32, 0); put(0, 0); put(255, 0); put(219, 0xFFFFFF);
  cp(0x2580, widen(1, 1, 2)); cp(0x2584, widen(2, 1, 2)); // (first: the VGA font's 223 / 220 are 7 and 9 px high)
  put(223, widen(1, 1, 2)); put(220, widen(2, 1, 2)); put(221, widen(5, 2, 2)); put(222, widen(10, 2, 2));
  const int q[] = {4, 8, 1, 13, 9, 7, 11, 2, 6, 14};  // U+2596 - 259F
  for (int i = 0; i < 10; i++) cp(0x2596 + i, widen(q[i], 2, 2));
  cp(0x2582, widen(8, 1, 4)); cp(0x2586, widen(14, 1, 4)); cp(0x1FB82, widen(1, 1, 4)); cp(0x1FB85, widen(7, 1, 4));
  for (int b = 1, c = 0x1FB00; b < 63; b++) if (b != 21 && b != 42) cp(c++, widen(b, 2, 3));
  cp(0x1CEA8, widen(1, 2, 4)); cp(0x1CEAB, widen(2, 2, 4)); cp(0x1CEA3, widen(64, 2, 4)); cp(0x1CEA0, widen(128, 2, 4));
  cp(0x1FBE6, widen(20, 2, 4)); cp(0x1FBE7, widen(40, 2, 4));
  for (int b = 1, c = 0x1CD00; b < 255; b++) {  // the octants: every pattern no older character has, in order
    int w = widen(b, 2, 4);
    bool old = b == 1 || b == 2 || b == 64 || b == 128 || b == 20 || b == 40 || b == 3 || b == 192 || b == 63 || b == 252;
    if (!old) { int p = 0; for (int k = 0; k < 4; k++) if ((b >> (k & 1) >> (k & 2) * 2 & 5) == 5) p |= 1 << k; old = widen(p, 2, 2) == w; }
    if (!old) cp(c++, w);
  }
  return m;
}
inline int parts(int code) { auto &t = M().to; auto i = t.find(code); return i == t.end() ? -1 : i->second; }
inline int from(int mask) { auto &t = M().from; auto i = t.find(mask); return i == t.end() ? -1 : i->second; }
// Braille: its dots as octant bits (y * 2 + x)
inline int dots(int code) {
  int c = cp_of(code); if (c >> 8 != 0x28) return -1;
  const int at[] = {0, 2, 4, 1, 3, 5, 6, 7}; int b = 0;
  for (int i = 0; i < 8; i++) if (c >> i & 1) b |= 1 << at[i];
  return b;
}
inline int braille(int bits) {
  const int at[] = {0, 2, 4, 1, 3, 5, 6, 7}; int c = 0;
  for (int i = 0; i < 8; i++) if (bits >> at[i] & 1) c |= 1 << i;
  return code_of(0x2800 + c);
}
inline int code(const uint8_t *cell) { return cell[0] | (cell[3] >> 3) << 8; }
inline void put(uint8_t *cell, int cd, int fg, int bg, int fl) { cell[0] = cd; cell[1] = fg; cell[2] = bg; cell[3] = (fl & 7) | (cd >> 8) << 3; }

// part k of a cell in grid res: its colour, -1 clear, -2 a picture of its own (a letter)
inline int sub(const uint8_t *cell, int res, int k) {
  int fl = cell[3], bg = fl & FL_CLEAR ? -1 : cell[2], cd = code(cell);
  if (fl & FL_EMPTY) return -1;
  int w = cols(res), h = rows(res), x = k % w, y = k / w, d = dots(cd);
  if (d >= 0) { int n = 0, in = 0; for (int i = 0; i < 8; i++) if ((w == 1 || i % 2 == x) && i / 2 * h / 4 == y) { in++; n += d >> i & 1; } return n * 2 >= in && n ? cell[1] : bg; }
  int m = parts(cd); if (m < 0) return -2;
  int n = 0, in = 0;
  for (int py = 0; py < 12; py++) for (int px = 0; px < 2; px++) if (py * h / 12 == y && (w == 1 || px == x)) { in++; n += m >> (py * 2 + px) & 1; }
  return n * 2 > in ? cell[1] : bg;
}
} // namespace uc

inline int32_t uc_load(const char *path) {
  auto &p = uc::pages(); p.clear();
  FILE *f = fopen(path, "rb"); if (!f) return 0;
  char h[4]; int16_t n = 0;
  if (fread(h, 1, 4, f) == 4 && !memcmp(h, "DUF2", 4) && fread(&n, 2, 1, f) == 1 && n > 0 && n <= uc::PAGES)
    for (int i = 0; i < n; i++) {
      uc::page q; if (fread(&q.cp, 4, 1, f) != 1 || fread(q.cov, 1, 32, f) != 32 || fread(q.g, 1, 4096, f) != 4096 || fread(q.wide, 1, 32, f) != 32) break;
      int k = 0; for (int b = 0; b < 256; b++) k += q.wide[b >> 3] >> (b & 7) & 1;
      q.big.resize((size_t)k * 32); if (k && fread(q.big.data(), 32, k, f) != (size_t)k) break;
      p.push_back(q);
    }
  fclose(f); return (int32_t)p.size();
}
inline int32_t uc_code(int32_t cp) { return uc::code_of(cp); }
inline int32_t uc_cp(int32_t code) { return uc::cp_of(code); }
inline int32_t uc_has(int32_t code) { int p = code >> 8, i = code & 255; return p < 1 || (p <= (int)uc::pages().size() && (uc::pages()[p - 1].cov[i >> 3] >> (i & 7) & 1)); }
inline int32_t uc_joins(int32_t code) { int c = uc::cp_of(code); return uc::parts(code) >= 0 || (c >= 0x2500 && c < 0x25A0) || (c >= 0x1FB00 && c < 0x1FBB0) || c >> 8 == 0x1CC; }
// page p's 256 characters, w x h pixels each: a byte a pixel, 1 = ink
inline void uc_bits(int32_t p, int32_t w, int32_t h, char *out) {
  memset(out, 0, 256 * w * h);
  if (p < 1 || p > (int)uc::pages().size()) return;
  auto &q = uc::pages()[p - 1];
  for (int n = 0; n < 256; n++) {
    char *o = out + n * w * h; int cd = p * 256 + n, m = uc::parts(cd), d = uc::dots(cd);
    if (d >= 0) {
      int dw = w / 4 < 1 ? 1 : w / 4, dh = h / 8 < 1 ? 1 : h / 8;
      for (int i = 0; i < 8; i++) if (d >> i & 1) {
        int x0 = i % 2 * w / 2 + (w / 2 - dw) / 2, y0 = i / 2 * h / 4 + (h / 4 - dh) / 2;
        for (int y = y0; y < y0 + dh && y < h; y++) for (int x = x0; x < x0 + dw && x < w; x++) o[y * w + x] = 1;
      }
    } else if (m >= 0) {
      for (int y = 0; y < h; y++) for (int x = 0; x < w; x++) o[y * w + x] = m >> (y * 12 / h * 2 + x * 2 / w) & 1;
    } else for (int y = 0; y < h; y++) for (int x = 0; x < w; x++) {
      int y0 = y * 16 / h, y1 = (y + 1) * 16 / h, x0 = x * 8 / w, x1 = (x + 1) * 8 / w; if (y1 <= y0) y1 = y0 + 1; if (x1 <= x0) x1 = x0 + 1;
      for (int v = y0; v < y1; v++) for (int u = x0; u < x1; u++) if (q.g[n * 16 + v] >> (7 - u) & 1) o[y * w + x] = 1;
    }
  }
}
inline int32_t uc_wide(int32_t code) { return code > 255 && uc::parts(code) < 0 && uc::big(code) ? 1 : 0; }
// 1 = a page with many wide characters: shown in boxes of two cells (a few on a page do not count)
inline int32_t uc_page_wide(int32_t p) { int n = 0; if (p > 0 && p <= (int)uc::pages().size()) for (int i = 0; i < 256; i++) n += uc_wide(p * 256 + i); return n > 32; }
// page p's wide characters over two cells, w x h pixels the two; the others stay empty
inline void uc_bits_wide(int32_t p, int32_t w, int32_t h, char *out) {
  memset(out, 0, 256 * w * h);
  for (int n = 0; n < 256; n++) if (uc_wide(p * 256 + n)) {
    const uint8_t *g = uc::big(p * 256 + n);
    for (int y = 0; y < h; y++) for (int x = 0; x < w; x++) {
      int y0 = y * 16 / h, y1 = (y + 1) * 16 / h, x0 = x * 16 / w, x1 = (x + 1) * 16 / w; if (y1 <= y0) y1 = y0 + 1; if (x1 <= x0) x1 = x0 + 1;
      for (int v = y0; v < y1; v++) for (int u = x0; u < x1; u++) if (g[v * 2 + (u >> 3)] >> (7 - (u & 7)) & 1) out[n * w * h + y * w + x] = 1;
    }
  }
}
// 1 = a terminal gives codepoint cp two columns (East Asian Width W or F; Unicode 17.0.0)
inline int32_t uc_two(int32_t cp) {
  static const int32_t R[][2] = {
    {0x1100, 0x115F}, {0x231A, 0x231B}, {0x2329, 0x232A}, {0x23E9, 0x23EC}, {0x23F0, 0x23F0}, {0x23F3, 0x23F3}, {0x25FD, 0x25FE}, {0x2614, 0x2615}, {0x2630, 0x2637},
    {0x2648, 0x2653}, {0x267F, 0x267F}, {0x268A, 0x268F}, {0x2693, 0x2693}, {0x26A1, 0x26A1}, {0x26AA, 0x26AB}, {0x26BD, 0x26BE}, {0x26C4, 0x26C5}, {0x26CE, 0x26CE},
    {0x26D4, 0x26D4}, {0x26EA, 0x26EA}, {0x26F2, 0x26F3}, {0x26F5, 0x26F5}, {0x26FA, 0x26FA}, {0x26FD, 0x26FD}, {0x2705, 0x2705}, {0x270A, 0x270B}, {0x2728, 0x2728},
    {0x274C, 0x274C}, {0x274E, 0x274E}, {0x2753, 0x2755}, {0x2757, 0x2757}, {0x2795, 0x2797}, {0x27B0, 0x27B0}, {0x27BF, 0x27BF}, {0x2B1B, 0x2B1C}, {0x2B50, 0x2B50},
    {0x2B55, 0x2B55}, {0x2E80, 0x303E}, {0x3041, 0x3247}, {0x3250, 0xA4C6}, {0xA960, 0xA97C}, {0xAC00, 0xD7A3}, {0xF900, 0xFAD9}, {0xFE10, 0xFE19}, {0xFE30, 0xFE6B},
    {0xFF01, 0xFF60}, {0xFFE0, 0xFFE6}, {0x16FE0, 0x18DF2}, {0x1AFF0, 0x1B2FB}, {0x1D300, 0x1D376}, {0x1F004, 0x1F004}, {0x1F0CF, 0x1F0CF}, {0x1F18E, 0x1F18E}, {0x1F191, 0x1F19A},
    {0x1F200, 0x1F320}, {0x1F32D, 0x1F335}, {0x1F337, 0x1F37C}, {0x1F37E, 0x1F393}, {0x1F3A0, 0x1F3CA}, {0x1F3CF, 0x1F3D3}, {0x1F3E0, 0x1F3F0}, {0x1F3F4, 0x1F3F4}, {0x1F3F8, 0x1F43E},
    {0x1F440, 0x1F440}, {0x1F442, 0x1F4FC}, {0x1F4FF, 0x1F53D}, {0x1F54B, 0x1F54E}, {0x1F550, 0x1F567}, {0x1F57A, 0x1F57A}, {0x1F595, 0x1F596}, {0x1F5A4, 0x1F5A4}, {0x1F5FB, 0x1F64F},
    {0x1F680, 0x1F6C5}, {0x1F6CC, 0x1F6CC}, {0x1F6D0, 0x1F6D2}, {0x1F6D5, 0x1F6DF}, {0x1F6EB, 0x1F6EC}, {0x1F6F4, 0x1F6FC}, {0x1F7E0, 0x1F7F0}, {0x1F90C, 0x1F93A}, {0x1F93C, 0x1F945},
    {0x1F947, 0x1F9FF}, {0x1FA70, 0x1FAF8}, {0x20000, 0x3FFFD},
  };
  if (cp < 0x1100) return 0;
  for (auto &r : R) if (cp <= r[1]) return cp >= r[0];
  return 0;
}
// mirrored left - right (0), top - bottom (1), turned a quarter clockwise (2); -1 it has none
inline int32_t uc_flip(int32_t code, int32_t op) {
  int d = uc::dots(code), m = uc::parts(code), o = 0;
  if (d >= 0) {
    if (op == 2) return -1;
    for (int i = 0; i < 8; i++) if (d >> i & 1) o |= 1 << (op ? (3 - i / 2) * 2 + i % 2 : i / 2 * 2 + 1 - i % 2);
    return uc::braille(o);
  }
  if (m < 0) return -1;
  for (int y = 0; y < 12; y++) for (int x = 0; x < 2; x++) {
    int from = op == 0 ? y * 2 + 1 - x : op == 1 ? (11 - y) * 2 + x : (x ? 0 : 6) * 2 + y / 6;  // (a turn: the four quarters)
    if (m >> from & 1) o |= 1 << (y * 2 + x);
  }
  if (op == 2) { int r = 0; for (int y = 0; y < 12; y++) for (int x = 0; x < 2; x++) if (m >> ((y / 6) * 12 + x) & 1) r |= 1 << (y * 2 + x); if (r != m) return -1; }
  return uc::from(o);
}
// the CP437 character nearest it (63, a question mark: none looks like it)
inline int32_t uc_classic(int32_t code) {
  if (code < 256) return code;
  int d = uc::dots(code), m = uc::parts(code), c = uc::cp_of(code);
  if (d >= 0 || m >= 0) {
    float q[4] = {0, 0, 0, 0};
    if (d >= 0) { for (int i = 0; i < 8; i++) if (d >> i & 1) q[i / 4 * 2 + i % 2] += .3f; }
    else for (int i = 0; i < 24; i++) if (m >> i & 1) q[i / 12 * 2 + i % 2] += 1 / 6.f;
    const struct { int ch; float q[4]; } T[] = {{32, {0,0,0,0}}, {176, {.25f,.25f,.25f,.25f}}, {177, {.5f,.5f,.5f,.5f}}, {178, {.75f,.75f,.75f,.75f}}, {219, {1,1,1,1}}, {223, {1,1,0,0}}, {220, {0,0,1,1}}, {221, {1,0,1,0}}, {222, {0,1,0,1}}};
    int best = 32; float bd = 9;
    for (auto &t : T) { float e = 0; for (int i = 0; i < 4; i++) e += (q[i] - t.q[i]) * (q[i] - t.q[i]); if (e < bd - 1e-4f) bd = e, best = t.ch; }
    if (best == 32 && (d > 0 || m > 0)) best = d >= 0 ? 250 : 176;
    return best;
  }
  if (c >= 0x2500 && c < 0x2580) { // lines: heavy, dashed, round as the light ones
    static const char *t = "\xC4\xC4\xB3\xB3\xC4\xC4\xB3\xB3\xC4\xC4\xB3\xB3\xDA\xDA\xDA\xDA\xBF\xBF\xBF\xBF\xC0\xC0\xC0\xC0\xD9\xD9\xD9\xD9"
      "\xC3\xC3\xC3\xC3\xC3\xC3\xC3\xC3\xB4\xB4\xB4\xB4\xB4\xB4\xB4\xB4\xC2\xC2\xC2\xC2\xC2\xC2\xC2\xC2\xC1\xC1\xC1\xC1\xC1\xC1\xC1\xC1\xC5\xC5\xC5\xC5\xC5\xC5\xC5\xC5\xC5\xC5\xC5\xC5\xC5\xC5\xC5\xC5";
    int i = c - 0x2500; if (i < 0x4C) return (uint8_t)t[i];
    if (i < 0x50) return i < 0x4E ? 196 : 179;
    if (i >= 0x6D && i <= 0x70) return "\xDA\xBF\xD9\xC0"[i - 0x6D] & 255;
    if (i == 0x71) return '/'; if (i == 0x72) return '\\'; if (i == 0x73) return 'X';
    if (i >= 0x74) return (i & 1) ^ (i >= 0x7C) ? 179 : 196;
  }
  if (c >= 0x2800) return c >= 0x1FB00 ? 177 : 63;
  if (c == 0x2013 || c == 0x2014) return '-'; if (c == 0x2018 || c == 0x2019) return '\''; if (c == 0x201C || c == 0x201D) return '"'; if (c == 0x2022) return 7; if (c == 0x2026) return '.';
  if (c >= 0x2581 && c <= 0x2583) return 95; if (c >= 0x2585 && c <= 0x2587) return 220; if (c >= 0x2589 && c <= 0x258B) return 221; if (c >= 0x258D && c <= 0x258F) return 179;
  return 63;
}

// n colours (0xAARRGGBB) in place as the best "want" for them all: median cut, then two rounds of
// means. Left alone when there are no more than that. How many there are now.
inline int32_t uc_reduce(intptr_t px_, int32_t n, int32_t want) {
  uint32_t *px = (uint32_t *)px_; if (!px || n < 1 || want < 1) return 0;
  std::vector<uint32_t> s(px, px + n); std::sort(s.begin(), s.end());
  struct C { int v[3]; int n, at; }; std::vector<C> u;
  for (size_t i = 0; i < s.size(); i++) { if (i && s[i] == s[i - 1]) u.back().n++; else u.push_back({{(int)(s[i] >> 16 & 255), (int)(s[i] >> 8 & 255), (int)(s[i] & 255)}, 1, 0}); }
  if ((int)u.size() <= want) return (int)u.size();
  struct B { int a, b; }; std::vector<B> bx{{0, (int)u.size()}};
  while ((int)bx.size() < want) {
    int pick = -1, ax = 0; double top = 0;
    for (size_t k = 0; k < bx.size(); k++) if (bx[k].b - bx[k].a > 1) for (int c = 0; c < 3; c++) {
      double m = 0, w = 0, e = 0; for (int i = bx[k].a; i < bx[k].b; i++) m += u[i].v[c] * (double)u[i].n, w += u[i].n;
      m /= w; for (int i = bx[k].a; i < bx[k].b; i++) e += (u[i].v[c] - m) * (u[i].v[c] - m) * u[i].n;
      if (e > top) top = e, pick = (int)k, ax = c;
    }
    if (pick < 0) break;
    B b = bx[pick]; std::sort(u.begin() + b.a, u.begin() + b.b, [ax](const C &x, const C &y) { return x.v[ax] < y.v[ax]; });
    double m = 0, w = 0; for (int i = b.a; i < b.b; i++) m += u[i].v[ax] * (double)u[i].n, w += u[i].n;
    m /= w; int at = b.a + 1; while (at < b.b - 1 && u[at].v[ax] <= m) at++;
    bx[pick].b = at; bx.push_back({at, b.b});
  }
  for (size_t k = 0; k < bx.size(); k++) for (int i = bx[k].a; i < bx[k].b; i++) u[i].at = (int)k;
  std::vector<uint32_t> pal(bx.size(), 0xFF000000u);
  for (int pass = 0; pass < 3; pass++) {
    std::vector<double> t(bx.size() * 4, 0.0);
    for (auto &c : u) { for (int k = 0; k < 3; k++) t[c.at * 4 + k] += c.v[k] * (double)c.n; t[c.at * 4 + 3] += c.n; }
    for (size_t k = 0; k < bx.size(); k++) if (t[k * 4 + 3] > 0) { pal[k] = 0xFF000000u; for (int c = 0; c < 3; c++) pal[k] |= (uint32_t)(t[k * 4 + c] / t[k * 4 + 3] + .5) << (16 - c * 8); }
    for (auto &c : u) { int bd = 1 << 30; for (size_t k = 0; k < pal.size(); k++) { int r = c.v[0] - (int)(pal[k] >> 16 & 255), g = c.v[1] - (int)(pal[k] >> 8 & 255), b = c.v[2] - (int)(pal[k] & 255), d = r * r + g * g + b * b; if (d < bd) bd = d, c.at = (int)k; } }
  }
  std::vector<std::pair<uint32_t, uint32_t>> m; for (auto &c : u) m.push_back({0xFF000000u | c.v[0] << 16 | c.v[1] << 8 | c.v[2], pal[c.at]});
  std::sort(m.begin(), m.end());
  for (int i = 0; i < n; i++) px[i] = std::lower_bound(m.begin(), m.end(), std::make_pair(px[i] | 0xFF000000u, 0u))->second;
  return (int)pal.size();
}

// What a stroke changed (was: the pixels before, 0 = any pixel drawn), as parts of cells
inline int32_t uc_hits(intptr_t was_, intptr_t now_, int32_t iw, int32_t ih, int32_t ox, int32_t oy, int32_t cw, int32_t ch, int32_t nc, int32_t nr, int32_t res) {
  const void *was = (const void *)was_, *now = (const void *)now_;
  auto &H = uc::hits(); H.clear();
  const uint32_t *a = (const uint32_t *)was, *b = (const uint32_t *)now; if (!b || cw < 1 || ch < 1) return 0;
  int w = uc::cols(res), h = uc::rows(res);
  for (int r = 0; r < nr; r++) {
    int Y0 = oy + r * ch, Y1 = Y0 + ch; if (Y1 <= 0 || Y0 >= ih) continue;
    bool any = !a; for (int y = Y0 < 0 ? 0 : Y0; a && !any && y < Y1 && y < ih; y++) any = memcmp(a + (size_t)y * iw, b + (size_t)y * iw, iw * 4) != 0;
    if (!any) continue;
    for (int c = 0; c < nc; c++) {
      uc::hit t{c, r, 0, {0}};
      for (int k = 0; k < w * h; k++) {
        int x0 = ox + c * cw + k % w * cw / w, x1 = ox + c * cw + (k % w + 1) * cw / w, y0 = Y0 + (k / w * ch + h - 1) / h, y1 = Y0 + ((k / w + 1) * ch + h - 1) / h;
        int mx0 = (x0 + x1 - 1) / 2, mx1 = (x0 + x1) / 2, my0 = (y0 + y1 - 1) / 2, my1 = (y0 + y1) / 2, n = 0; bool mid = false; uint32_t col = 0, mc = 0;
        for (int y = y0 < 0 ? 0 : y0; y < y1 && y < ih; y++) for (int x = x0 < 0 ? 0 : x0; x < x1 && x < iw; x++) {
          uint32_t p = b[(size_t)y * iw + x]; if (a ? p == a[(size_t)y * iw + x] : !p) continue;
          n++; col = p; if (x >= mx0 && x <= mx1 && y >= my0 && y <= my1) mid = true, mc = p;
        }
        if (mid || (n && n * 2 >= (x1 - x0) * (y1 - y0))) t.mask |= 1 << k, t.rgb[k] = mid ? mc : col;
      }
      if (t.mask) H.push_back(t);
    }
  }
  return (int32_t)H.size();
}
inline int32_t uc_hit(int32_t i, int32_t what) { auto &h = uc::hits()[i]; return what == 0 ? h.c : what == 1 ? h.r : h.mask; }
inline uint32_t uc_hit_rgb(int32_t i, int32_t k) { return uc::hits()[i].rgb[k]; }
inline int32_t uc_sub(char *cell, int32_t res, int32_t k) { return uc::sub((uint8_t *)cell, res, k); }
// Parts mask of a cell painted in the colours idx (an INTEGER each, -1 = erased). Two colours is all
// a cell has: the newest stays, the most of the rest stays, others become that. 1 = it changed.
inline int32_t uc_paint(char *cell, int32_t res, int32_t mask, char *idx) {
  uint8_t *C = (uint8_t *)cell, old[4]; memcpy(old, C, 4); const int16_t *I = (const int16_t *)idx;
  int n = uc::cols(res) * uc::rows(res), cur[8], cnt[257] = {0}, last = -1;
  for (int k = 0; k < n; k++) cur[k] = uc::sub(C, res, k);
  if (cur[0] == -2) for (int k = 0; k < n; k++) cur[k] = C[3] & uc::FL_CLEAR ? -1 : C[2];
  for (int k = 0; k < n; k++) if (mask >> k & 1 && I[k] >= 0) last = I[k];
  if (res == uc::BRAIL) {
    int d = uc::dots(uc::code(C)), bg = C[2], fl = C[3] & uc::FL_CLEAR, fg = last >= 0 ? last : C[1];
    if (C[3] & uc::FL_EMPTY) d = 0, bg = 0, fl = uc::FL_CLEAR;
    else if (d < 0) { d = 0; for (int k = 0; k < n; k++) cnt[cur[k] + 1]++; int b = 0; for (int i = 1; i < 257; i++) if (cnt[i] > cnt[b]) b = i; bg = b ? b - 1 : 0; fl = b ? 0 : uc::FL_CLEAR; }
    for (int k = 0; k < n; k++) if (mask >> k & 1) d = I[k] >= 0 ? d | 1 << k : d & ~(1 << k);
    if (!d) { if (fl) uc::put(C, 32, 7, 0, uc::FL_EMPTY); else uc::put(C, 32, fg, bg, 0); }
    else uc::put(C, uc::braille(d), fg, bg, fl);
    return memcmp(old, C, 4) != 0;
  }
  bool ch = false;
  for (int k = 0; k < n; k++) if (mask >> k & 1 && cur[k] != I[k]) cur[k] = I[k], ch = true;
  if (!ch && !(uc::sub(old, res, 0) == -2)) return 0;
  for (int k = 0; k < n; k++) cnt[cur[k] + 1]++;
  int one = last, two = -2;
  if (one < 0) { int b = -1; for (int i = 1; i < 257; i++) if (cnt[i] && (b < 0 || cnt[i] > cnt[b])) b = i; one = b < 0 ? -1 : b - 1; }
  for (int i = 0; i < 257; i++) if (i - 1 != one && cnt[i] && (two == -2 || cnt[i] > cnt[two + 1])) two = i - 1;
  int bits = 0; for (int k = 0; k < n; k++) if (cur[k] == one) bits |= 1 << k;
  if (one < 0) uc::put(C, 32, 7, 0, uc::FL_EMPTY);
  else if (two == -2) uc::put(C, 219, one, 0, 0);
  else {
    int cd = uc::from(uc::widen(bits, uc::cols(res), uc::rows(res)));
    if (cd < 0) cd = 219;
    uc::put(C, cd, one, two < 0 ? 0 : two, two < 0 ? uc::FL_CLEAR : 0);
  }
  return memcmp(old, C, 4) != 0;
}
