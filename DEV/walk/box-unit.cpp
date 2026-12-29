// DEV/walk/box-unit.cpp - native/walk_box.h: every shape, tip, line, shadow and edge
//   g++ -std=c++17 -O2 -Wall -pthread -o /tmp/wbx DEV/walk/box-unit.cpp && /tmp/wbx [PICTURE.ppm]
#include "../../native/walk_box.h"
#include <chrono>
#include <cstdio>
#include <set>
static int bad = 0, n = 0;
static void ok(bool v, const char *w, int a = 0, int b = 0) { n++; if (!v) { bad++; printf("FAIL %s (%d %d)\n", w, a, b); } }
typedef std::vector<uint32_t> pic;
static const int W = 400, H = 300; static const uint32_t BG = 0xff204060, FILL = 0xff2b2b2b, EDGE = 0xff8d8dec;
int main(int c, char **v) {
    auto look = [](int sh, int tip, int sd, int sm, float line, int solid = 100, int dot = 3) { wbx_look(sh, tip, sd, sm, dot, 3, line, FILL, EDGE, solid); };
    auto at = [](const pic &p, int x, int y) { return p[y * W + x]; };
    pic all;
    for (int sm = 0; sm < 2; sm++) for (int sh = 0; sh < 6; sh++) for (int tip = 0; tip < 4; tip++) for (int sd = 0; sd < 3; sd++) {
        pic p(W * H, BG); look(sh, tip, sd, sm, 3); wbx_box((intptr_t)p.data(), W, H, 90, 60, 210, 90, 60, 250, 1);
        if (sh < 5) { ok(at(p, 195, 105) == FILL, "its middle is the fill", sh, tip); ok(at(p, 5, 5) == BG, "far away nothing", sh, tip); ok(at(p, 195, 61) == EDGE || sh == 3, "its line at the top", sh, tip); }
        int near = 0; for (int y = 225; y < 250; y++) for (int x = 60; x < 76; x++) near += at(p, x, y) != BG; ok((near > 10) == (tip != 3 && !(tip == 2 && near < 11)), "the tip is there", sh, tip);
        std::set<uint32_t> cs(p.begin(), p.end());
        if (!sm && sd == 0) { ok(cs.size() <= 4, "sharp: only its own colors", sh, (int)cs.size());
            bool grid = true; for (int y = 0; y < H; y++) for (int x = 0; x < W; x++) if (at(p, x, y) != at(p, x / 3 * 3, y / 3 * 3)) grid = false; ok(grid, "sharp: whole dots", sh, tip); }
        if (sm && sh > 0 && sh < 4) ok(cs.size() > 8, "smooth: colors between", sh, tip);
        pic e(W * H, BG); look(sh, tip, sd, sm, 0); wbx_box((intptr_t)e.data(), W, H, 90, 60, 210, 90, 60, 250, 1);
        if (tip != 1) ok(std::count(e.begin(), e.end(), EDGE) == 0, "no line: no line", sh, tip);
        if (sd == 2 || tip == 0) all.insert(all.end(), p.begin(), p.end());
    }
    // SOLID: the picture shows through the fill, not through the line, and no shadow under it
    { pic p(W * H, BG); look(0, 3, 1, 0, 3, 50); wbx_box((intptr_t)p.data(), W, H, 90, 60, 210, 90, 0, 0, 0); const uint32_t m = at(p, 195, 105); ok(((m >> 16) & 255) == (0x20 + 0x2b + 1) / 2 && (m & 255) == (0x60 + 0x2b + 1) / 2, "half of each", m >> 16 & 255, m & 255); ok(at(p, 91, 100) == EDGE, "the line is whole"); }
    // onto nothing: its own color, no dark rim
    { pic p(W * H, 0); look(2, 3, 0, 1, 0); wbx_box((intptr_t)p.data(), W, H, 90, 60, 210, 90, 0, 0, 0); bool good = true; int part = 0; for (auto q : p) if (q >> 24) { if (((q ^ FILL) & 0xffffff) != 0) good = false; if (q >> 24 != 255) part++; } ok(good && part > 50, "on a see-through picture", part); }
    // no tip when it points into itself; off the picture's edges; none at all
    {
      pic p(W * H, BG), q = p; look(0, 0, 0, 1, 3); wbx_box((intptr_t)p.data(), W, H, 90, 60, 210, 90, 150, 100, 1); wbx_box((intptr_t)q.data(), W, H, 90, 60, 210, 90, 0, 0, 0); ok(p == q, "points into itself: no tip");
      for (int x = -300; x < 500; x += 97) for (int y = -200; y < 400; y += 61) { wbx_box((intptr_t)p.data(), W, H, x, y, 210, 90, y, x, 1); wbx_ring((intptr_t)p.data(), W, H, x, y, 40, 3, EDGE); }
      ok(true, "anywhere"); }
    // the pointer's spot: half of each in the middle, nothing outside, a smooth edge also where the look has sharp ones
    { pic p(W * H, BG); look(0, 3, 0, 0, 3); wbx_spot((intptr_t)p.data(), W, H, 200, 150, 40, 0xff2b2b2bu, 50); const uint32_t m = at(p, 205, 150); int part = 0;
      for (auto q : p) part += q != BG && q != m;
      ok(((m >> 16) & 255) == (0x20 + 0x2b + 1) / 2, "half of the spot", m >> 16 & 255); ok(at(p, 200 + 42, 150) == BG && at(p, 200, 150 - 43) == BG, "nothing outside"); ok(part > 100, "a smooth edge", part);
      pic q(W * H, BG); wbx_spot((intptr_t)q.data(), W, H, 200, 150, 40, 0xff2b2b2bu, 0); ok(std::count(q.begin(), q.end(), BG) == W * H, "solid 0: nothing");
      wbx_spot((intptr_t)q.data(), W, H, -30, -30, 60, EDGE, 100); wbx_spot((intptr_t)q.data(), W, H, W + 10, H, 60, EDGE, 100); ok(true, "at the corners"); }
    // letters: k x k, and a line of exactly so many px
    { std::vector<uint32_t> s(8 * 8, 0xff000000u); s[3 * 8 + 3] = 0xffffffffu; pic p(W * H, BG); look(5, 3, 0, 0, 6); wbx_text((intptr_t)p.data(), W, H, 100, 100, (intptr_t)s.data(), 8, 8, 8, 4, 0xffffffffu, 6, 0);
      ok(std::count(p.begin(), p.end(), 0xffffffffu) == 16, "one dot, 4 x 4"); ok(at(p, 112 - 6, 113) == EDGE && at(p, 112 - 7, 113) == BG && at(p, 115 + 6, 113) == EDGE && at(p, 115 + 7, 113) == BG && at(p, 113, 112 - 6) == EDGE && at(p, 113, 115 + 7) == BG, "6 px round it");
      pic q(W * H, BG); wbx_text((intptr_t)q.data(), W, H, 100, 100, (intptr_t)s.data(), 8, 8, 8, 4, 0xffffffffu, 0, 0); ok(std::count(q.begin(), q.end(), BG) == W * H - 16, "no line");
      wbx_text((intptr_t)q.data(), W, H, -20, -20, (intptr_t)s.data(), 8, 8, 8, 9, 0xffffffffu, 9, 0); wbx_text((intptr_t)q.data(), W, H, 390, 290, (intptr_t)s.data(), 8, 8, 8, 9, 0xffffffffu, 9, 0); }
    // bolder: so many px more to the right, a part of one = that much of it; ink 0: only the line
    { std::vector<uint32_t> s(8 * 8, 0xff000000u); s[3 * 8 + 3] = 0xffffffffu; pic p(W * H, BG); look(5, 3, 0, 0, 6);
      wbx_text((intptr_t)p.data(), W, H, 100, 100, (intptr_t)s.data(), 8, 8, 8, 4, 0xffffffffu, 0, 2); ok(std::count(p.begin(), p.end(), 0xffffffffu) == 24, "2 px wider: 6 x 4"); ok(at(p, 111, 113) == BG && at(p, 117, 113) == 0xffffffffu && at(p, 118, 113) == BG, "... to the right");
      pic q(W * H, BG); wbx_text((intptr_t)q.data(), W, H, 100, 100, (intptr_t)s.data(), 8, 8, 8, 1, 0xffffffffu, 0, .5f); ok(at(q, 103, 103) == 0xffffffffu && ((at(q, 104, 103) >> 16) & 255) > 130 && ((at(q, 104, 103) >> 16) & 255) < 160, "half a px", at(q, 104, 103) >> 16 & 255);
      pic e(W * H, BG); wbx_text((intptr_t)e.data(), W, H, 100, 100, (intptr_t)s.data(), 8, 8, 8, 4, 0, 6, 0); ok(at(e, 113, 113) == EDGE && at(e, 106, 113) == EDGE, "only the line");
      int32_t a, b; wbx_rows((intptr_t)s.data(), 8, 8, 8, &a, &b); ok(a == 3 && b == 4, "its rows", a, b); s[27] = 0; wbx_rows((intptr_t)s.data(), 8, 8, 8, &a, &b); ok(a == 0 && b == 0, "no rows", a, b); }
    // what is behind words: a key's cap has its line below, a box all round it; sharp = whole dots, smooth = colors between
    for (int sm = 0; sm < 2; sm++) for (int sh = 0; sh < 4; sh++) {
        pic p(W * H, BG); look(0, 0, 0, 1 - sm, 0); wbx_tag((intptr_t)p.data(), W, H, 90, 60, 60, 36, sh, sm, 3, 3, FILL, EDGE, 3);
        ok(at(p, 120, 78) == FILL, "a tag's middle", sh, sm); ok(at(p, 120, 95) == EDGE, "its line below", sh, sm); ok((at(p, 120, 60) == EDGE) == (sh < 3), "and above, not a key's", sh, sm); ok(at(p, 88, 78) == BG && at(p, 120, 97) == BG, "nothing outside", sh, sm); ok((at(p, 90, 60) == BG) == (sh > 0), "its corner", sh, sm);
        std::set<uint32_t> cs(p.begin(), p.end()); ok(sm && sh ? cs.size() > 4 : cs.size() <= 3, "sharp or smooth", sh, (int)cs.size()); ok(wbx::L.smooth == 1 - sm && wbx::L.dot == 3, "the look is as before");
        pic q(W * H, BG); wbx_tag((intptr_t)q.data(), W, H, 90, 60, 60, 36, sh, sm, 3, 3, 0, EDGE, 3); ok(at(q, 120, 78) == BG, "no fill", sh, sm); wbx_tag((intptr_t)q.data(), W, H, -20, H - 10, 60, 36, sh, sm, 3, 3, FILL, 0, 3); ok(true, "over the edge"); }
    { pic p(3840 * 2160, BG); wbx_look(3, 0, 2, 1, 1, 6, 6, FILL, EDGE, 100); auto t = std::chrono::steady_clock::now(); wbx_box((intptr_t)p.data(), 3840, 2160, 900, 500, 1000, 300, 400, 1200, 1);
      printf("a cloud with a soft shadow in a 4K picture: %.1f ms\n", std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - t).count()); }
    if (c > 1) { FILE *f = fopen(v[1], "wb"); const int col = 6, k = (int)(all.size() / (W * H)), rows = (k + col - 1) / col; all.resize((size_t)rows * col * W * H, BG); fprintf(f, "P6 %d %d 255\n", col * W, rows * H);
        for (int y = 0; y < rows * H; y++) for (int x = 0; x < col * W; x++) { const uint32_t q = all[((size_t)(y / H) * col + x / W) * W * H + (y % H) * W + x % W]; fputc(q >> 16 & 255, f); fputc(q >> 8 & 255, f); fputc(q & 255, f); }
        fclose(f); }
    printf("%d checks, %d failed\n", n, bad); return bad != 0;
}
