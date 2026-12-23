// pixelart-fuzz.cpp - random pixel art through native/vector_pixelart.h: the shapes fill the picture exactly
// (their areas add up to it, no gaps, hardly one turned over) and a pixel's middle stays in its own color
// but for a few.   g++ -O2 -o fuzz DEV/vector/pixelart-fuzz.cpp && ./fuzz [cases] [first seed]
#include "../../native/vector_geom.h"
#include "../../native/vector_pixelart.h"
#include <cstdlib>
#include <random>
int main(int c, char **v) {
    int turned = 0, cases = c > 1 ? atoi(v[1]) : 2000, seed0 = c > 2 ? atoi(v[2]) : 1, bad = 0; double off = 0, all = 0;
    for (int s = seed0; s < seed0 + cases; s++) {
        std::mt19937 r(s); auto R = [&](int n) { return (int)(r() % n); };
        int w = 1 + R(40), h = 1 + R(40), n = 1 + R(6); std::vector<uint32_t> pal(n), p((size_t)w * h), q(p.size() * 64);
        for (auto &k : pal) k = 0xFF000000u | r() >> 8;
        if (n > 2) pal[1] = 0xFF000000u | (pal[0] + 0x020202);
        std::fill(p.begin(), p.end(), pal[0]);
        if (R(3) == 0) for (auto &k : p) k = pal[R(n)];
        else for (int k = 2 + R(9); k > 0; k--) { // lines a pixel wide, boxes
            double x = R(w), y = R(h), a = R(628) / 100.; int l = R(30); uint32_t col = pal[R(n)];
            if (R(2)) for (int i = 0; i < l; i++, x += cos(a), y += sin(a), a += .1) { int X = (int)x, Y = (int)y; if (X >= 0 && Y >= 0 && X < w && Y < h) p[Y * w + X] = col; }
            else for (int j = (int)y; j < std::min(h, (int)y + 8); j++) for (int i = (int)x; i < std::min(w, (int)x + 8); i++) p[j * w + i] = col;
        }
        int m = vp_trace((uintptr_t)p.data(), w, h, R(3) > 0); double sum = 0; bool odd = false;
        vg_begin(w * 8, h * 8, 0);
        for (int i = 0; i < m; i++) {
            sum += vp_area(i); if (vp_area(i) <= 0) odd = true; std::string d(vp_d(i), 0), e; vp_text(i, &d[0]);
            for (size_t k = 0; k < d.size();) { if (isalpha((unsigned char)d[k]) || d[k] == ' ') { e += d[k++]; continue; } char *end; double x = strtod(&d[k], &end) * 8; k = end - &d[0]; char b[40]; snprintf(b, sizeof b, "%.8g", x); e += b; }
            vg_flat(vp_color(i)); vg_path(e.c_str(), (int)e.size()); vg_fill(0, 1);
        }
        vg_end((uintptr_t)q.data()); int miss = 0, hole = 0;
        for (int y = 0; y < h; y++) for (int x = 0; x < w; x++) if (q[(size_t)(y * 8 + 4) * w * 8 + x * 8 + 4] != p[(size_t)y * w + x]) miss++;
        for (auto k : q) if (!k) hole++;
        off += miss; all += w * h;
        if (odd) turned++;
        if (std::fabs(sum - w * h) > 1e-6 || hole) { bad++; if (bad < 9) printf("seed %d (%d x %d): area %.4f of %d, %d holes, %d middles off\n", s, w, h, sum, w * h, hole, miss); }
    }
    printf("%d cases, %d bad, %d with a shape turned over, %.3f %% of the middles in another color\n", cases, bad, turned, 100 * off / all); return bad != 0 || turned > cases / 500;
}
