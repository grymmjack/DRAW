// unit test of native/fx_soft.h: g++ -std=c++17 -O1 -fsanitize=address,undefined -Wall -o /tmp/fxs DEV/fx/unit.cpp && /tmp/fxs
#include "../../native/fx_soft.h"
#include <cstdarg>
#include <cstdio>
#include <functional>
#include <set>
typedef std::vector<uint32_t> pic; const int W = 96, H = 80; int bad = 0, n = 0;
void ck(const char *t, bool b, const char *f = "", ...) { ++n; if (b) return; ++bad; printf("FAIL %s ", t); va_list a; va_start(a, f); vprintf(f, a); va_end(a); puts(""); }
const uint32_t K = 0xFF000000u, R = 0xFFC83200u, B = 0xFF2040A0u, G = 0xFF00C850u;
double cl(double v) { return v < 0 ? 0 : v > 1 ? 1 : v; }
pic disc(double cx, double cy, double r, uint32_t c, bool soft) { pic p(W * H, 0); for (int y = 0; y < H; y++) for (int x = 0; x < W; x++) { double k = cl(r + .5 - hypot(x - cx, y - cy)); if (!soft) k = k >= .5; uint32_t a = (uint32_t)((c >> 24) * k + .5); if (a) p[y * W + x] = (c & 0xFFFFFF) | a << 24; } return p; }
pic sq(int x1, int y1, int x2, int y2, uint32_t c, uint32_t g = 0) { pic p(W * H, g); for (int y = y1; y <= y2; y++) for (int x = x1; x <= x2; x++) p[y * W + x] = c; return p; }
double area(const pic &p) { double a = 0; for (uint32_t c : p) a += (c >> 24) / 255.; return a; }
double area(const pic &p, uint32_t c) { double a = 0; for (uint32_t q : p) if (abs((int)((q >> 16) & 255) - (int)((c >> 16) & 255)) + abs((int)((q >> 8) & 255) - (int)((c >> 8) & 255)) < 6) a += (q >> 24) / 255.; return a; }
int soft(const pic &p) { int a = 0; for (uint32_t c : p) a += (c >> 24) > 0 && (c >> 24) < 255; return a; }
int kinds(const pic &p) { return (int)std::set<uint32_t>(p.begin(), p.end()).size(); }
bool only(const pic &p, std::set<uint32_t> s) { for (uint32_t c : p) if (!s.count(c >> 24 ? c : 0)) return false; return true; } // (a clear pixel has no color)
pic solid(pic p) { for (uint32_t &c : p) if (c >> 24) c |= K; return p; }
intptr_t o(const pic &p) { return (intptr_t)p.data(); }
pic bend(const pic &s, int k, int a, int b, int mx = -1, int my = -1, int pal = 0) { pic d(W * H, 0x12345678); fxs_bend(o(s), o(d), W, H, k, a, b, mx, my, pal); return d; }
pic edge(const pic &s, int m, int t, uint32_t c, int pal = 0) { pic d(W * H, 0x12345678); fxs_edge(o(s), o(d), W, H, m, t, c, pal); return d; }
int main() {
    const int32_t pal[] = {0, 0, 0, 200, 50, 0, 32, 64, 160, 0, 200, 80, 255, 255, 255}; aap_set((intptr_t)pal, 5);
    const std::set<uint32_t> in = {0, K, R, B, G, 0xFFFFFFFF};
    pic two = sq(0, 0, 47, H - 1, R, B); for (int y = 0; y < H; y++) for (int x = 60; x < 70; x++) two[y * W + x] = 0; // three areas, one of them empty
    // bending
    ck("wave of nothing", bend(two, 0, 0, 24) == two); ck("twirl of nothing", bend(two, 1, 0, 0) == two); ck("pinch of nothing", bend(two, 2, 0, 0) == two); ck("kaleidoscope, one segment", bend(two, 3, 1, 0)[40 * W + 80] == two[40 * W + 80]);
    struct { const char *n; int k, a, b, mx, my; } bs[] = {{"wave", 0, 6, 24, -1, -1}, {"twirl", 1, 120, 0, -1, -1}, {"pinch", 2, 60, 0, 40, 36}, {"bulge", 2, -60, 0, -1, -1}, {"kaleidoscope", 3, 6, 20, 50, 40}};
    for (auto &b : bs) {
        pic p = bend(two, b.k, b.a, b.b, b.mx, b.my), q = bend(two, b.k, b.a, b.b, b.mx, b.my, 1); int k = kinds(p); std::set<uint32_t> hues; bool dark = false;
        for (uint32_t c : p) if ((c >> 24) && (c >> 24) < 255 && ((c >> 16) & 255) + ((c >> 8) & 255) + (c & 255) < 200) dark = true;
        ck(b.n, k > 8 && soft(p) > 10 && !dark, "%d colors, %d soft, dark %d", k, soft(p), dark); ck(b.n, only(q, in), "PALETTE ONLY"); ck(b.n, fabs(area(p) - area(q)) < area(p) * .03, "area %.0f, PALETTE ONLY %.0f", area(p), area(q));
        pic f(W * H, R); ck(b.n, bend(f, b.k, b.a, b.b, b.mx, b.my) == f, "one color stays");
    }
    // outline, grow, shrink: straight sides exactly as the plain way, round ones by area
    for (int t = 1; t <= 6; t++) {
        pic s = sq(30, 25, 60, 50, R), g = edge(s, 2, t, 0), l = edge(s, 0, t, B), i = edge(s, 1, t, B), h = edge(s, 3, t, 0);
        ck("grown square: a side", g[(25 - t) * W + 45] == R && g[(24 - t) * W + 45] == 0 && g[40 * W + 60 + t] == R, "t %d", t);
        ck("outlined square", l[(25 - t) * W + 45] == B && l[(24 - t) * W + 45] == 0 && l[25 * W + 45] == R && soft(l) > 0, "t %d", t);
        ck("outlined inside", i[25 * W + 45] == B && i[(24 + t) * W + 45] == B && i[(25 + t) * W + 45] == R && area(i) == area(s) && soft(i) == 0, "t %d", t);
        ck("shrunk square", h[(24 + t) * W + 45] == 0 && h[(25 + t) * W + 45] == R && soft(h) == 0 && area(h) == (31 - 2 * t) * (26 - 2 * t), "t %d: %.0f", t, area(h));
        for (int sf = 0; sf < 2; sf++) {
            pic c = disc(45, 40, 20, R, sf); double r = sf ? 20 : 20.5, up = M_PI * (r + t) * (r + t), dn = M_PI * (20 - t) * (20 - t); // (a hard disc's pixels reach half a pixel farther)
            g = edge(c, 2, t, 0); l = edge(c, 0, t, B); h = edge(c, 3, t, 0); i = edge(c, 1, t, B);
            ck("grown disc", fabs(area(g) - up) < up * .035 && only(edge(c, 2, t, 0, 1), in), "t %d soft %d: %.0f, wanted %.0f", t, sf, area(g), up);
            ck("outlined disc", fabs(area(l) - area(g)) < 3 && l[40 * W + 45] == R && only(edge(c, 0, t, B, 1), in), "t %d soft %d: %.0f", t, sf, area(l));
            ck("shrunk disc", fabs(area(h) - dn) < up * .035 && only(edge(c, 3, t, 0, 1), in), "t %d soft %d: %.0f, wanted %.0f", t, sf, area(h), dn);
            ck("outlined inside, disc", fabs(area(i) - area(c)) < 1 && i[40 * W + 45] == R && only(solid(edge(c, 1, t, B, 1)), in), "t %d soft %d: %.1f, was %.1f", t, sf, area(i), area(c));
            if (sf) { int pale = 0; for (int y = 0; y < H; y++) for (int x = 0; x < W; x++) if (hypot(x - 45, y - 40) < 20 + t - .6 && (l[y * W + x] >> 24) < 250) pale++; ck("no pale rim between a soft disc and its outline", pale == 0, "t %d: %d", t, pale); }
        }
    }
    pic see = disc(45, 40, 20, 0x80C83200, true), so = edge(see, 0, 2, B); ck("a see-through disc stays so", so[40 * W + 45] == 0x80C83200 && so[40 * W + 45 + 21] == B, "%08X %08X", so[40 * W + 45], so[40 * W + 66]);
    ck("a line one pixel wide, outlined", edge(sq(10, 40, 80, 40, R), 0, 2, B)[42 * W + 40] == B); ck("nothing outlined", edge(pic(W * H, 0), 0, 3, B) == pic(W * H, 0)); ck("all full, inside: the picture's edge", edge(pic(W * H, R), 1, 2, B)[1 * W + 40] == B && edge(pic(W * H, R), 1, 2, B)[2 * W + 40] == R);
    // cells
    pic art = two; for (int y = 0; y < H; y++) for (int x = 0; x < W; x++) if ((x / 9 + y / 7) % 3 == 0) art[y * W + x] = G; pic d(W * H, 0), e = d;
    fxs_cells(o(art), o(d), W, H, 14, 0, 0); fxs_cells(o(art), o(e), W, H, 14, 0, 1); bool al = true; for (int k = 0; k < W * H; k++) if ((d[k] >> 24) != (art[k] >> 24)) al = false;
    ck("crystallize", kinds(d) > 6 && al && only(e, in), "%d colors, own alpha %d", kinds(d), al);
    fxs_cells(o(art), o(d), W, H, 20, 3, 0); fxs_cells(o(art), o(e), W, H, 20, 3, 1); { std::set<uint32_t> i2 = in; i2.insert(0xFF0C0C10u); i2.insert(0x000C0C10u); ck("stained glass", kinds(d) > 6 && only(e, i2), "%d", kinds(d)); }
    pic f(W * H, R); fxs_cells(o(f), o(d), W, H, 14, 0, 0); ck("one color stays, cells", d == f);
    // mosaic: squares are the plain way's; hexagons are soft
    for (int shape : {0, 2, 3}) for (int line : {0, 2}) {
        const int T = 10, cols = (W + T - 1) / T, rows = (H + T - 1) / T; std::vector<int32_t> id(W * H), cn(cols * rows * 2 + 8, 1); std::vector<float> sx(cols * rows), sy(cols * rows); pic col(cn.size()), hard(W * H);
        for (int k = 0; k < (int)col.size(); k++) col[k] = k % 3 == 0 ? R : k % 3 == 1 ? B : G;
        for (int k = 0; k < cols * rows; k++) { sx[k] = k % cols * T + 5 + (k / cols & 1) * 5; sy[k] = k / cols * T + 5; }
        for (int y = 0; y < H; y++) for (int x = 0; x < W; x++) { int c = y / T * cols + x / T; if (shape == 2) c = c * 2 + (x % T + y % T >= T); if (shape == 3) { float b = 1e30f; for (int k = 0; k < cols * rows; k++) { float q = (x - sx[k]) * (x - sx[k]) + (y - sy[k]) * (y - sy[k]); if (abs(k % cols - x / T) < 2 && abs(k / cols - y / T) < 2 && q < b) b = q, c = k; } } id[y * W + x] = c; }
        for (int y = 0; y < H; y++) for (int x = 0; x < W; x++) { int c = id[y * W + x]; bool g = false; for (int q = 1; q <= line; q++) g |= (x >= q && id[y * W + x - q] != c) || (y >= q && id[(y - q) * W + x] != c); hard[y * W + x] = g ? K : col[c]; }
        for (int pl = 0; pl < 2; pl++) { fxs_mosaic(o(d), W, H, (intptr_t)id.data(), o(col), (intptr_t)cn.data(), (intptr_t)sx.data(), (intptr_t)sy.data(), shape, T, T, cols, rows, line, 0, pl); int df = 0; for (int k = 0; k < W * H; k++) df += d[k] != hard[k]; if (pl) ck("mosaic, PALETTE ONLY", only(d, in) && df < W * H / 6, "shape %d line %d: %d", shape, line, df); else ck("mosaic", shape ? df > 100 && df < W * H / 2 : df == 0, "shape %d line %d: %d pixels differ", shape, line, df); }
    }
    // dots, a cast shadow, blocks
    d.assign(W * H, 0xFFFFFFFF); fxs_dots(o(two), o(d), W, H, 12, 0); e.assign(W * H, 0xFFFFFFFF); fxs_dots(o(two), o(e), W, H, 12, 1); ck("dots", kinds(d) > 8 && only(e, in) && soft(d) == 0, "%d", kinds(d));
    std::vector<uint8_t> cov(W * H), far(W * H); pic s = sq(30, 25, 50, 45, R); fxs_cast(o(s), W, H, 20, 1, 0, (intptr_t)cov.data(), (intptr_t)far.data()); int half = 0; for (int c : cov) half += c > 0 && c < 255;
    ck("a shadow straight along", half == 0 && cov[30 * W + 51] == 255 && cov[30 * W + 70] == 255 && cov[30 * W + 71] == 0 && far[30 * W + 51] == 0 && far[30 * W + 70] == 255);
    fxs_cast(o(s), W, H, 20, cos(-.7), -sin(-.7), (intptr_t)cov.data(), (intptr_t)far.data()); half = 0; for (int c : cov) half += c > 0 && c < 255; ck("... slanted: soft sides", half > 20 && cov[40 * W + 40] == 0, "%d", half);
    fxs_ex_begin(o(pic(W * H, B)), W, H); fxs_ex_block(20, 40, 35, 55, 0, 0, 0, R); fxs_ex_block(50, 40, 65, 55, 20, -9, -17, R); fxs_ex_end(o(d), 0);
    ck("a flat block", d[40 * W + 20] == R && d[39 * W + 25] == B && d[55 * W + 35] == R && d[56 * W + 30] == B); ck("a tall one's top", d[23 * W + 41] == R && d[38 * W + 56] == R && d[22 * W + 45] == B); ck("... its sides", kinds(d) > 10 && soft(d) == 0 && d[50 * W + 62] != R && d[50 * W + 62] != B, "%d %08X", kinds(d), d[50 * W + 62]);
    printf("%d checks, %d failed\n", n, bad); return bad != 0;
}
