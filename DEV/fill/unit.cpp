// Unit test of native/fill_soft.h: a picture with soft edges is filled, and compared with the
// same picture drawn on the new color from the start.
//   g++ -std=c++17 -fsanitize=address,undefined -Wall -o /tmp/fill-unit DEV/fill/unit.cpp && /tmp/fill-unit
#include <cstdio>
#include <functional>
#include <cstdlib>
#include "../../native/fill_soft.h"
static int ok = 0, bad = 0;
static void check(const char *t, bool v, const char *more = "", double a = 0, double b = 0) { if (v) ok++; else { bad++; printf("FAIL %s ", t); printf(more, a, b); printf("\n"); } }
const int W = 80, H = 60;
typedef std::vector<uint32_t> pic;
typedef std::function<float(int, int)> cover;
static pic draw(uint32_t ground, uint32_t ink, cover f) { pic p(W * H); for (int y = 0; y < H; y++) for (int x = 0; x < W; x++) p[y * W + x] = fls_mix(f(x, y), ink, ground); return p; }
static float cl(double v) { return v < 0 ? 0 : v > 1 ? 1 : (float)v; }
static double seg(double x, double y, double x0, double y0, double x1, double y1) { double dx = x1 - x0, dy = y1 - y0, t = ((x - x0) * dx + (y - y0) * dy) / (dx * dx + dy * dy); t = t < 0 ? 0 : t > 1 ? 1 : t; return hypot(x - x0 - t * dx, y - y0 - t * dy); }
static pic flood(const pic &p, int x, int y, uint32_t f) { pic q = p; uint32_t t = p[y * W + x]; std::vector<int> st{y * W + x}; while (!st.empty()) { int k = st.back(); st.pop_back(); if (q[k] != t || q[k] == f) continue; q[k] = f; if (k % W) st.push_back(k - 1); if (k % W < W - 1) st.push_back(k + 1); if (k >= W) st.push_back(k - W); if (k < W * (H - 1)) st.push_back(k + W); } return q; }
static int soft(pic &q, const pic &p, uint32_t was, uint32_t f) { int n = fls_find((intptr_t)p.data(), (intptr_t)p.data(), (intptr_t)q.data(), W, H, was, 0, 0, W - 1, H - 1); for (int i = 0; i < n; i++) q[fls_y(i) * W + fls_x(i)] = fls_mix(fls_c(i), fls_e(i), f); return n; }
static double diff(const pic &a, const pic &b, double &mx) { double s = 0; mx = 0; int n = 0; for (size_t i = 0; i < a.size(); i++) { fls_v d = fls_sub(fls_pre(a[i]), fls_pre(b[i])); double v = sqrt(fls_dot(d, d)); if (a[i] != b[i]) n++; s += v; if (v > mx) mx = v; } return n ? s / n : 0; }
int main() {
    struct { const char *n; cover f; double worst; } sh[] = {
        {"a disc", [](int x, int y) { return cl(18.5 - hypot(x - 40, y - 30)); }, 45},
        {"a ring", [](int x, int y) { return cl(3.0 - fabs(hypot(x - 40, y - 30) - 18)); }, 45},
        {"a slanted 3 px line", [](int x, int y) { return cl(2.0 - seg(x, y, -5, 10, 90, 47)); }, 45},
        {"a slanted 1 px line", [](int x, int y) { return cl(1.0 - seg(x, y, -5, 10, 90, 47)); }, 140},
    };
    uint32_t grounds[] = {0, 0xFFFFFFFF, 0xFF2040A0}, inks[] = {0xFF000000, 0xFFC83200}, fills[] = {0xFF00C850, 0xFFFFE040};
    for (auto &s : sh) for (uint32_t g : grounds) for (uint32_t k : inks) for (uint32_t f : fills) {
        pic p = draw(g, k, s.f), want = draw(f, k, s.f), q = flood(p, 1, 58, f); if (s.n[2] == 's' || s.n[2] == 'r') q = flood(q, s.n[2] == 'r' ? 40 : 78, s.n[2] == 'r' ? 30 : 2, f);
        double m0, m1, d0 = diff(q, want, m0); int n = soft(q, p, g, f); double d1 = diff(q, want, m1);
        check(s.n, n > 20 && m1 <= s.worst && d1 < d0 * 0.35, "worst %.0f, mean %.1f", m1, d1);
        if (getenv("V")) printf("%-20s ground %08X ink %08X fill %08X: %3d px, plain worst %.0f mean %.1f -> worst %.0f mean %.1f\n", s.n, g, k, f, n, m0, d0, m1, d1);
    }
    // hard edges, flat colors: nothing to do
    pic p(W * H, 0xFFFFFFFF); for (int y = 10; y < 40; y++) for (int x = 10; x < 40; x++) p[y * W + x] = x < 14 ? 0xFF808080 : 0xFF000000;
    pic q = flood(p, 0, 0, 0xFF00FF00), r = q; check("a hard grey band beside black stays", soft(q, p, 0xFFFFFFFF, 0xFF00FF00) == 0 && q == r);
    // a see-through square: stays as see-through; a soft one keeps its middle, only its rim gets the fill
    pic e(W * H, 0); for (int y = 10; y < 40; y++) for (int x = 10; x < 40; x++) e[y * W + x] = 0x80FF0000;
    q = flood(e, 0, 0, 0xFF00FF00); r = q; check("a see-through square stays", soft(q, e, 0, 0xFF00FF00) == 0 && q == r);
    pic h = draw(0, 0x80FF0000, sh[0].f); q = flood(h, 0, 0, 0xFF0000FF); soft(q, h, 0, 0xFF0000FF); double m; diff(q, draw(0xFF0000FF, 0x80FF0000, sh[0].f), m); check("a see-through disc: its rim", q[30 * W + 40] == 0x80FF0000 && m <= 45, "worst %.0f", m);
    // a wide soft side (an airbrush): all of it
    cover air = [](int x, int y) { return cl((26 - hypot(x - 40, y - 30)) / 16); };
    pic a = draw(0, 0xFF0000FF, air); q = flood(a, 0, 0, 0xFFFFFF00); soft(q, a, 0, 0xFFFFFF00); diff(q, draw(0xFFFFFF00, 0xFF0000FF, air), m); check("an airbrushed disc, 16 px soft", m <= 30, "worst %.0f", m);
    // emptied: the thing keeps its soft edge
    pic t = draw(0xFFFFFFFF, 0xFF000000, sh[0].f); q = flood(t, 0, 0, 0); soft(q, t, 0xFFFFFFFF, 0); diff(q, draw(0, 0xFF000000, sh[0].f), m); check("filled with nothing: soft edge over nothing", m <= 45, "worst %.0f", m);
    // two areas, one line: the other side is not touched
    pic l = draw(0xFFFFFFFF, 0xFF000000, sh[2].f); q = flood(l, 1, 58, 0xFFFF0000); r = q; soft(q, l, 0xFFFFFFFF, 0xFFFF0000); bool far = true; for (int x = 5; x < 75; x++) { int y = (int)(10 + (x + 5) * 37 / 95.0) - 2; for (int j = 0; j < y; j++) if (q[j * W + x] != r[j * W + x]) far = false; } check("the other side of a line stays", far);
    // the box
    pic c = draw(0, 0xFF000000, sh[0].f); q = flood(c, 0, 0, 0xFFFF0000); int n = fls_find((intptr_t)c.data(), (intptr_t)c.data(), (intptr_t)q.data(), W, H, 0, 0, 0, 39, H - 1); bool in = n > 10; for (int i = 0; i < n; i++) if (fls_x(i) > 39) in = false; check("only inside the box", in);
    // a fill laid by something else: where it began, its color beside a place
    pic b0(W * H, 0), b1 = b0; b1[5 * W + 7] = 0xFF010203; b1[5 * W + 9] = 0xFF040506;
    check("first filled", fls_first((intptr_t)b0.data(), (intptr_t)b1.data(), W * H) == 5 * W + 7 && fls_first((intptr_t)b0.data(), (intptr_t)b0.data(), W * H) == -1);
    auto nr = [&](int x, int y) { return fls_near((intptr_t)b0.data(), (intptr_t)b1.data(), W, H, x, y); };
    check("nearest filled", nr(6, 4) == 0xFF010203 && nr(11, 6) == 0xFF040506 && nr(0, 0) == 0xFF010203 && nr(40, 40) == 0);
    printf("%d checks, %d failed\n", ok + bad, bad); return bad != 0;
}
