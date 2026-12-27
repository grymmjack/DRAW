// unit.cpp - checks of native/soft_blur.h. g++ -O2 -o /tmp/blur-unit DEV/blur/unit.cpp && /tmp/blur-unit
#include "../../native/soft_blur.h"
#include <cstdio>
#include <chrono>
static int bad = 0;
static void ok(bool b, const char *w, double v = 0) { printf("%s %s (%g)\n", b ? "ok  " : "FAIL", w, v); if (!b) bad++; }
typedef std::vector<uint32_t> Pic;
static void blur(Pic &p, int w, int h, float r, int g) { gj_soft_blur((intptr_t)p.data(), w, h, r, g); }
static double spread(const Pic &p, int w, int h) { // variance across, of the row through the middle
    double s = 0, v = 0; for (int x = 0; x < w; ++x) { double a = p[(size_t)(h / 2) * w + x] & 255; s += a; v += a * (x - w / 2) * (x - w / 2); } return v / s;
}
int main() {
    const int W = 101, H = 101;
    { Pic p(W * H, 0xFF336699u), q = p; blur(p, W, H, 7.3f, 0); ok(p == q, "one color stays, BOX"); blur(p, W, H, 7.3f, 1); ok(p == q, "one color stays, GAUSSIAN"); }
    { Pic p(W * H); for (int i = 0; i < W * H; ++i) p[i] = 0xFF000000u | (i * 2654435761u >> 8); Pic q = p; blur(p, W, H, 0, 1); ok(p == q, "0 = as it was"); }
    { // against the plain mean of the square
        Pic p(W * H); for (int i = 0; i < W * H; ++i) p[i] = 0xFF000000u | (i * 2654435761u >> 8); Pic q = p; blur(p, W, H, 4, 0);
        int most = 0; for (int y = 0; y < H; ++y) for (int x = 0; x < W; ++x) for (int sh = 0; sh < 24; sh += 8) {
            double s = 0; for (int j = -4; j <= 4; ++j) for (int i = -4; i <= 4; ++i) s += (q[(size_t)std::min(H - 1, std::max(0, y + j)) * W + std::min(W - 1, std::max(0, x + i))] >> sh) & 255;
            most = std::max(most, (int)std::fabs(s / 81 - ((p[(size_t)y * W + x] >> sh) & 255))); }
        ok(most <= 1, "BOX = the mean of the square", most); }
    for (float r : {2.0f, 6.0f, 10.5f}) { // a column of light: both kinds spread it as far
        Pic p(W * H, 0xFF000000u); for (int y = 0; y < H; ++y) p[(size_t)y * W + 50] = 0xFFFFFFFFu; Pic q = p;
        blur(p, W, H, r, 0); blur(q, W, H, r, 1); const double a = spread(p, W, H), b = spread(q, W, H), t = r * (r + 1) / 3;
        ok(std::fabs(a / t - 1) < 0.12, "BOX spreads as far as asked", a / t); ok(std::fabs(b / t - 1) < 0.2, "GAUSSIAN as far", b / t);
        const uint32_t *m = &q[50 * W]; ok((m[50] & 255) >= (m[52] & 255) && (m[52] & 255) >= (m[54] & 255) && (m[50] & 255) > (m[50 + (int)r + 1] & 255), "GAUSSIAN falls off from the middle", m[50] & 255);
        ok((p[50 * W + 50] & 255) == (p[50 * W + 51] & 255), "BOX is flat"); }
    { double last = 1e9; bool down = true; for (float r = 0.25f; r < 12; r += 0.25f) { Pic p(W * H, 0xFF000000u); for (int y = 0; y < H; ++y) p[(size_t)y * W + 50] = 0xFFFFFFFFu; blur(p, W, H, r, 1); double v = p[50 * W + 50] & 255; if (v > last) down = false; last = v; } ok(down, "every step of the slider blurs more"); }
    { // see-through: red stays red, nothing dark comes in
        Pic p(W * H, 0x00000000u); for (int y = 0; y < H; ++y) for (int x = 0; x < 50; ++x) p[(size_t)y * W + x] = 0xFFFF0000u; blur(p, W, H, 6, 1);
        bool red = true; for (uint32_t v : p) if ((v >> 24) > 8 && ((v >> 16 & 255) < 250 || (v & 0xFFFF) > 4)) red = false; ok(red, "a see-through edge keeps its color"); ok((p[50 * W + 100] >> 24) == 0 && (p[50 * W] >> 24) == 255, "and is soft there only"); }
    for (int w : {1, 2, 7}) { Pic p(w * 3, 0x80402010u); blur(p, w, 3, 50, 1); ok((p[0] >> 24) == 0x80, "tiny picture, big radius", p[0] & 255); }
    { Pic p(4000 * 3000, 0xFF808080u); auto t = std::chrono::steady_clock::now(); blur(p, 4000, 3000, 40, 1); ok(true, "4000 x 3000 GAUSSIAN 40, ms", std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - t).count()); }
    puts(bad ? "FAILED" : "ALL OK"); return bad != 0;
}
