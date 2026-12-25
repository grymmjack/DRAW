// DEV/textconv/unicode.cpp - picture -> UNICODE cells (native/unicode_conv.h) without DRAW, from the repo's folder:
//   g++ -std=c++17 -O2 -Inative -o /tmp/uv-unit DEV/textconv/unicode.cpp && /tmp/uv-unit
#include "unicode_conv.h"
#include <set>
int bad = 0;
#define CHECK(c, m) do { bool k = (c); printf("%s %s\n", k ? "ok  " : "FAIL", m); bad += !k; } while (0)
const uint32_t EGA[16] = {0xFF000000,0xFF0000AA,0xFF00AA00,0xFF00AAAA,0xFFAA0000,0xFFAA00AA,0xFFAA5500,0xFFAAAAAA,0xFF555555,0xFF5555FF,0xFF55FF55,0xFF55FFFF,0xFFFF5555,0xFFFF55FF,0xFFFFFF55,0xFFFFFFFF};
int main() {
  CHECK(uc_load("ASSETS/FONTS/UNIFONT/unifont-pages.bin") == uc::PAGES, "the pages load");
  std::vector<uint8_t> atlas(256 * 128, 0); for (int i = 0; i < 128; i++) atlas[219 * 128 + i] = 1, atlas[223 * 128 + i] = i < 64, atlas[220 * 128 + i] = i >= 64, atlas[221 * 128 + i] = i % 8 < 4, atlas[222 * 128 + i] = i % 8 >= 4;
  uint32_t pal[256]; std::vector<uint8_t> cells; int n = 0; std::vector<int16_t> codes;
  auto run = [&](std::vector<uint32_t> &im, int w, int h, int cols, int rows, int way, int col, const uint32_t *fix = 0, int fixN = 0, int behind = 0) {
    memcpy(pal, EGA, sizeof EGA); cells.assign(cols * rows * 4, 0);
    n = uv_convert((intptr_t)im.data(), w, h, cols, rows, 8, 16, (intptr_t)atlas.data(), way, col, (intptr_t)fix, fixN, (intptr_t)codes.data(), (int)codes.size(), behind, (intptr_t)cells.data(), (intptr_t)pal);
  };
  auto code = [&](int i) { return uc::code(&cells[i * 4]); };
  const uint32_t R = 0xFFC01020, B = 0xFF1040C0;
  // every pattern of 2 x 4 parts comes back as the octant with just those parts
  for (int way = ucv::HALF; way <= ucv::OCT; way++) {
    int sx = way == 0 ? 1 : 2, sy = way < 2 ? 2 : way + 1, all = 1 << sx * sy; std::vector<uint32_t> im(all * sx * sy);
    for (int k = 0; k < all; k++) for (int p = 0; p < sx * sy; p++) im[(p / sx) * all * sx + k * sx + p % sx] = k >> p & 1 ? R : B;
    run(im, all * sx, sy, all, 1, way, 0); int wrong = 0;
    for (int k = 0; k < all; k++) for (int p = 0; p < sx * sy; p++) { int s = uc::sub(&cells[k * 4], way + 1, p); if (s < 0 || pal[s] != (k >> p & 1 ? R : B)) wrong++; }
    CHECK(!wrong && n == 18, way == 0 ? "halves: every pattern, two colours" : way == 1 ? "quadrants" : way == 2 ? "sextants" : "octants: all 256");
    // drawn, it is the picture again
    std::vector<uint32_t> d(all * 8 * 16); uv_render((intptr_t)cells.data(), all, 1, (intptr_t)atlas.data(), 8, 16, (intptr_t)pal, (intptr_t)d.data(), all * 8, 16);
    if (way != ucv::SEXT) { wrong = 0; for (int y = 0; y < 16; y++) for (int x = 0; x < all * 8; x++) wrong += d[y * all * 8 + x] != im[y * sy / 16 * all * sx + x * sx / 8]; CHECK(!wrong, "... and drawn as they were"); }
  }
  // what is clear stays clear
  { std::vector<uint32_t> im = {R, 0, 0, 0, R, 0, 0, 0}; run(im, 4, 2, 2, 1, ucv::QUAD, 0);
    CHECK(cells[3] & uc::FL_CLEAR && uc::sub(&cells[0], uc::QUAD, 0) == 16 && uc::sub(&cells[0], uc::QUAD, 1) == -1, "half a cell clear: its ground is clear");
    CHECK(cells[7] & uc::FL_EMPTY, "a clear cell is empty"); }
  // colours
  { std::vector<uint32_t> im; for (int i = 0; i < 1000; i++) im.push_back(0xFF000000u | (i * 7919 & 0xFFFFFF)); im.insert(im.end(), im.begin(), im.end()); run(im, 1000, 2, 1000, 1, ucv::HALF, 0);
    bool in = true; for (size_t i = 0; i < cells.size(); i += 4) in &= cells[i + 1] < n && cells[i + 2] < n;
    CHECK(n == 256 && in && !memcmp(pal, EGA, sizeof EGA), "a thousand colours: the 240 best, the first 16 left alone");
    run(im, 1000, 2, 1000, 1, ucv::HALF, 1); in = true; for (int i = 16; i < n; i++) for (int k = 0; k < 3; k++) { int v = pal[i] >> k * 8 & 255; in &= v == 0 || v == 95 || v == 135 || v == 175 || v == 215 || v == 255 || (v % 10 == 8 && (pal[i] & 255) == (pal[i] >> 8 & 255)); }
    CHECK(in, "256: xterm's colours only");
    const uint32_t four[] = {0, 0xFF55FF, 0x55FFFF, 0xFFFFFF}; run(im, 1000, 2, 1000, 1, ucv::HALF, 2, four, 4); std::set<uint32_t> s; for (size_t i = 0; i < cells.size(); i += 4) s.insert(pal[cells[i + 1]]);
    CHECK(s.size() <= 4 && n == 16, "PALETTE: its own colours only (here EGA has them all)"); }
  // Braille, letters
  { std::vector<uint32_t> im(8, 0xFFFFFFFF); run(im, 2, 4, 1, 1, ucv::BRAILLE, 0); CHECK(uc_cp(code(0)) == 0x28FF && cells[2] == 0, "Braille: white = eight dots on black");
    for (int c = 33; c < 127; c++) codes.push_back((int16_t)uc_code(c)); codes.push_back(32);
    std::vector<uint32_t> g(16 * 4); for (int y = 0; y < 4; y++) for (int x = 0; x < 16; x++) g[y * 16 + x] = 0xFF000000u | x / 2 * 36 * 0x10101; run(g, 16, 4, 8, 1, ucv::LETTERS, 0);
    auto ink = [&](int i) { const uint8_t *p = ucv::glyph(code(i), 8, 16, atlas.data()); int t = 0; for (int k = 0; k < 128; k++) t += p[k]; return t; };
    CHECK(code(0) == 32 && ink(1) < ink(4) && ink(4) < ink(7), "letters: black = a space, brighter = more ink");
    std::vector<uint32_t> t(8, 0xFF000000u); t[0] = t[1] = t[2] = t[3] = 0xFFFFFFFF; run(t, 2, 4, 1, 1, ucv::LETTERS, 0); const uint8_t *p = ucv::glyph(code(0), 8, 16, atlas.data()); int up = 0, dn = 0; for (int k = 0; k < 128; k++) (k < 64 ? up : dn) += p[k];
    CHECK(up > dn, "letters: a bright top takes a character that is heavy at the top");
    for (int i = 0; i < 4; i++) t[i] = R; for (int i = 4; i < 8; i++) t[i] = B;
    run(t, 2, 4, 1, 1, ucv::LETTERS, 0, 0, 0, 1); CHECK((pal[cells[1]] == R) != (pal[cells[1]] == B) && (pal[cells[2]] == R) != (pal[cells[2]] == B) && cells[1] != cells[2], "COLOR: light on dark, the cell's two colours"); }
  // wide ones: two cells each, the second blank on the same ground, drawn whole
  { codes.clear(); codes.push_back(32); for (int c = 0x24B6; c < 0x24D0; c++) codes.push_back((int16_t)uc_code(c));
    std::vector<uint32_t> im; for (int i = 0; i < 40 * 40; i++) im.push_back(0xFF000000u | (40 + i % 40 * 5) << 16 | (40 + i / 40 * 5) << 8 | 90);
    run(im, 40, 40, 7, 3, ucv::LETTERS, 0, 0, 0, 1); int w = 0, bad2 = 0;
    for (int r = 0; r < 3; r++) for (int c = 0; c < 7; c++) { int i = r * 7 + c; if (uc_wide(code(i))) { w++; if (c == 6 || code(i + 1) != 32 || cells[i * 4 + 2] != cells[i * 4 + 6]) bad2++; } }
    CHECK(w == 9 && !bad2, "wide letters: three pairs a row of seven, each on one ground");
    std::vector<uint32_t> d(56 * 48); uv_render((intptr_t)cells.data(), 7, 3, (intptr_t)atlas.data(), 8, 16, (intptr_t)pal, (intptr_t)d.data(), 56, 48);
    std::vector<char> big(512 * 128); uc_bits_wide(code(0) >> 8, 16, 16, big.data()); int off = 0; for (int y = 0; y < 16; y++) for (int x = 0; x < 16; x++) off += d[y * 56 + x] != pal[cells[big[(code(0) & 255) * 256 + y * 16 + x] ? 1 : 2]];
    CHECK(!off, "... and drawn over both cells"); }
  printf(bad ? "FAILED %d\n" : "ALL OK\n", bad); return bad;
}
