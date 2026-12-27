// g++ -std=c++17 -O2 -Inative -o /tmp/u DEV/noise/unit.cpp && /tmp/u     (native/noise_hash.h)
#include "noise_hash.h"
#include <cstdio>
#include <vector>
static int bad = 0;
static void ok(bool c, const char *what) { printf("%s %s\n", c ? "ok  " : "FAIL", what); if (!c) bad++; }
const int N = 256;
// the strongest likeness of the picture to itself moved by up to 24 px (0 none, 1 the same)
static double likeness(const std::vector<float> &v, int from) {
    double m = 0, q = 0, best = 0;
    for (float f : v) m += f;
    m /= v.size();
    for (float f : v) q += (f - m) * (f - m);
    q /= v.size();
    for (int dy = 0; dy <= 24; dy++) for (int dx = -24; dx <= 24; dx++) {
        if ((dy == 0 && dx <= 0) || (abs(dx) < from && dy < from)) continue;
        double c = 0; int k = 0;
        for (int y = 0; y + dy < N; y++) for (int x = 24; x < N - 24; x++, k++) c += (v[y * N + x] - m) * (v[(y + dy) * N + x + dx] - m);
        c = fabs(c / k / q); if (c > best) best = c;
    }
    return best;
}
int main() {
    std::vector<float> v(N * N);
    for (int seed = 0; seed < 4; seed++) {
        double m = 0;
        for (int y = 0; y < N; y++) for (int x = 0; x < N; x++) m += v[y * N + x] = gj_noise(x - 100, y - 100, seed);
        ok(fabs(m / v.size() - .5) < .01, "the middle is a half");
        ok(likeness(v, 1) < .05, "no repeat, also round 0");
    }
    for (int y = 0; y < N; y++) for (int x = 0; x < N; x++) v[y * N + x] = gj_noise_value(x * .35f, y * .35f, 7);
    ok(likeness(v, 7) < .1, "smooth noise: no repeat past its own size");
    ok(gj_noise_value(3, 4, 9) == gj_noise(3, 4, 9), "on a whole number: that place's");
    ok(gj_noise(1, 2, 3) == gj_noise(1, 2, 3) && gj_noise(1, 2, 3) != gj_noise(2, 1, 3) && gj_noise(1, 2, 3) != gj_noise(1, 2, 4), "fixed by place and seed");
    bool in = true; for (int i = 0; i < 5000; i++) { int b = gj_noise_bits(i, -i, 1); in = in && b >= 0 && b < 1024; }
    ok(in, "bits: 0..1023");
    puts(bad ? "FAILED" : "ALL OK"); return bad;
}
