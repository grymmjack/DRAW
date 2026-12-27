// g++ -O2 -o /tmp/pp-unit DEV/pal-pick/unit.cpp && /tmp/pp-unit : checks of native/pal_pick.h
#include "../../native/pal_pick.h"
#include <cstdio>
#include <chrono>
static int bad = 0;
static void ok(bool b, const char *w, double v = 0) { printf("%s %s (%g)\n", b ? "ok  " : "FAIL", w, v); if (!b) bad++; }
typedef std::vector<uint32_t> Pic;
static int smp(Pic &p, int w, int h, int d, int r) { return gj_pp_sample((intptr_t)p.data(), w, h, d, r); }
static uint32_t rnd() { static uint32_t s = 12345; s = s * 1664525u + 1013904223u; return s >> 8; }
int main() {
    uint32_t o[256];
    { Pic p{0xFFFF0000u, 0xFF00FF00u, 0, 0xFFFF0000u, 0x800000FFu, 0x00123456u}; ok(smp(p, 3, 2, 1, 1) == 3, "see-through left out, each once"); ok(gj_pp_pick(8, (intptr_t)o) == 3 && o[0] == 0xFFFF0000u && o[1] == 0xFF00FF00u && o[2] == 0xFF0000FFu, "fewer than asked: all, in reading order"); }
    { Pic p(64 * 64); for (int y = 0; y < 64; ++y) for (int x = 0; x < 64; ++x) p[y * 64 + x] = (x + y) & 1 ? 0xFFFFFFFFu : 0xFF000000u; ok(smp(p, 64, 64, 2, 1) == 1, "downsample 2: a checker is one gray"); gj_pp_pick(1, (intptr_t)o); ok((o[0] & 255) == 128, "... the middle one", o[0] & 255); ok(smp(p, 64, 64, 1, 16) == 1, "sample rect 16 too"); ok(smp(p, 64, 64, 1, 1) == 2, "neither: the two"); }
    { Pic p(20 * 20, 0); for (int y = 0; y < 20; ++y) for (int x = 0; x < 10; ++x) p[y * 20 + x] = 0xFF204060u; ok(smp(p, 20, 20, 4, 1) == 1 && (gj_pp_pick(4, (intptr_t)o), o[0] == 0xFF204060u), "half see-through squares do not darken a color", o[0] & 255); }
    { // what Rick's picture had: a tan top, then dark, and a small blue area at the bottom
        Pic p(320 * 320); for (int y = 0; y < 320; ++y) for (int x = 0; x < 320; ++x) { int n = rnd() % 12; uint32_t c = y < 80 ? (170 + n) << 16 | (150 + n) << 8 | (130 + n) : y > 300 && x < 40 ? (30 + n) << 16 | (60 + n) << 8 | (210 + n) : (20 + n) << 16 | (18 + n) << 8 | (28 + n); p[y * 320 + x] = 0xFF000000u | c; }
        smp(p, 320, 320, 2, 8); int k = gj_pp_pick(3, (intptr_t)o), tan = 0, dark = 0, blue = 0; for (int i = 0; i < k; ++i) { int r = o[i] >> 16 & 255, b = o[i] & 255; if (b > 180) blue++; else if (r > 150) tan++; else if (r < 45) dark++; }
        ok(k == 3 && tan == 1 && dark == 1 && blue == 1, "3 colors: tan, dark and the small blue one"); }
    { Pic p(4000 * 3000); for (auto &c : p) c = 0xFF000000u | rnd(); auto t = std::chrono::steady_clock::now(); int n = smp(p, 4000, 3000, 1, 1); double a = std::chrono::duration<double>(std::chrono::steady_clock::now() - t).count(); t = std::chrono::steady_clock::now(); int k = gj_pp_pick(256, (intptr_t)o); double b = std::chrono::duration<double>(std::chrono::steady_clock::now() - t).count();
      printf("     %d colors: sampled in %.2f s, picked %d in %.2f s\n", n, a, k, b); ok(k == 256 && b < 3, "256 of millions", b);
      uint32_t q[256]; gj_pp_pick(256, (intptr_t)q); ok(!memcmp(o, q, sizeof o), "the same again"); t = std::chrono::steady_clock::now(); smp(p, 4000, 3000, 8, 16); gj_pp_pick(32, (intptr_t)o); b = std::chrono::duration<double>(std::chrono::steady_clock::now() - t).count(); ok(b < 0.3, "8 and 16", b); }
    printf(bad ? "%d FAILED\n" : "ALL OK\n", bad); return bad != 0;
}
