// smooth-fuzz.cpp - random blobs through native/vector_smooth.h, drawn again with DRAW's own rasterizer:
// pixels well inside / outside a shape must stay so (a pixel may change only within 1.5 px of an edge).
//   g++ -O2 -o fuzz DEV/vector/smooth-fuzz.cpp && ./fuzz [cases] [first seed]
#include "../../native/vector_geom.h"
#include "../../native/vector_smooth.h"
#include <cstdlib>
#include <random>
int main(int c, char **v) {
    int cases = c > 1 ? atoi(v[1]) : 300, seed0 = c > 2 ? atoi(v[2]) : 1, bad = 0; long nodes = 0;
    for (int s = seed0; s < seed0 + cases; s++) {
        std::mt19937 r(s); auto R = [&](int n) { return (int)(r() % n); };
        int w = 8 + R(70), h = 8 + R(70); std::vector<uint32_t> p((size_t)w * h, 0), q((size_t)w * h);
        int kind = R(4);
        for (int k = 1 + R(9); k > 0; k--) { // boxes, discs, holes, thin lines, noise
            int x = R(w), y = R(h), a = 1 + R(16), b = 1 + R(16); bool on = R(4) > 0;
            for (int j = 0; j < h; j++) for (int i = 0; i < w; i++) {
                bool in = kind == 0 ? abs(i - x) < a && abs(j - y) < b : kind == 1 ? (i - x) * (i - x) + (j - y) * (j - y) < a * a : kind == 2 ? abs((i - x) * b - (j - y) * a) < a + b : R(9) == 0;
                if (in) p[(size_t)j * w + i] = on ? 0xFF000000u : 0;
            }
        }
        int touch = R(3); double round = R(3) * .67, tol = R(3) * .3; vs_options(0, round, tol, touch);
        int n = vs_mask((uintptr_t)p.data(), w, h, 50, 0); vg_begin(w, h, 0); vg_flat(0xFFFFFFFFu);
        for (int i = 0; i < n; i++) { std::string d(vs_d(i), 0); vs_text(i, &d[0]); vg_path(d.c_str(), (int)d.size()); vg_fill(0, 1); nodes += vs_nodes(i); }
        vg_end((uintptr_t)q.data()); int off = 0;
        for (int y = 1; y < h - 1; y++) for (int x = 1; x < w - 1; x++) {
            bool a = p[(size_t)y * w + x] != 0, same = true; for (int j = -1; j <= 1; j++) for (int i = -1; i <= 1; i++) if ((p[(size_t)(y + j) * w + x + i] != 0) != a) same = false;
            if (same && (q[(size_t)y * w + x] != 0) != a) off++;
        }
        if (off > (round > 1 ? 6 : 0)) { // (all curves: a corner may lose a few)
            bad++; if (bad < 9) printf("seed %d (%d x %d, kind %d, touch %d, round %.2f, tol %.1f): %d pixels\n", s, w, h, kind, touch, round, tol, off); }
    }
    printf("%d cases, %d bad, %ld nodes\n", cases, bad, nodes); return bad != 0;
}
