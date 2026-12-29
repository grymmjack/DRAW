// unit test of native/aa_palette.h: g++ -std=c++17 -fsanitize=address,undefined -Wall -o /tmp/aap DEV/aa/unit.cpp && /tmp/aap
#include "../../native/aa_palette.h"
#include "../../native/aa_resample.h"
#include "../../native/xf_soft.h"
#include "../../native/tile_soft.h"
#include <cstdio>
#include <set>
int bad = 0, n = 0;
void ck(bool b, const char *t) { ++n; if (!b) { ++bad; printf("FAIL %s\n", t); } }
int main() {
    const int32_t pal[] = {0,0,0, 255,255,255, 255,0,0, 128,0,0, 0,0,255};
    const uint32_t K = 0xFF000000u, W = 0xFFFFFFFFu, R = 0xFFFF0000u, D = 0xFF800000u, B = 0xFF0000FFu;
    const std::set<uint32_t> in = {K, W, R, D, B, 0u};
    aap_set(0, 0); ck(aap_near(0x123456) == 0x123456, "no palette: as it is");
    aap_set((intptr_t)pal, 5);
    ck(aap_near(0x7F0101) == 0x800000, "nearest"); ck(aap_near(0xFF7F0101u) == 0x800000, "alpha ignored");
    // over nothing: solid or clear
    ck(aap_cover(R, 0.49f, 0) == 0, "under half: clear"); ck(aap_cover(R, 0.5f, 0) == R, "half: solid");
    ck(aap_cover(0x60FF0000u, 0.7f, 0) == 0x60FF0000u, "see-through ink keeps its alpha");
    ck(aap_cover(R, 0, K) == K, "no coverage"); ck(aap_cover(0, 1, K) == K, "clear ink");
    ck(aap_cover(R, 0.5f, K) == D, "red half over black = dark red"); ck(aap_cover(R, 1, K) == R, "full");
    ck(aap_cover(0xFF123456u, 1, K) == 0xFF123456u, "a color not in the palette is kept when not mixed");
    for (uint32_t c : {K, W, R, D, B}) for (uint32_t b : {K, W, R, D, B, 0u}) for (int i = 0; i <= 100; i++)
        ck(in.count(aap_cover(c, i / 100.0f, b)) == 1, "every mix is in the palette");
    ck((aap_cover(R, 0.3f, 0x80000000u) >> 24) == 0x80, "over a see-through pixel: its alpha"); ck((aap_cover(R, 0.6f, 0x80000000u) >> 24) == 255, "... or the ink's");
    // resampled
    ck(aap_fit(0xFF123456u, 0xFF123456u) == 0xFF123456u, "unmixed kept"); ck(aap_fit(0x7FFF0000u, R) == 0, "soft edge: clear"); ck(aap_fit(0x80FF0000u, R) == R, "soft edge: solid");
    ck(aap_fit(0x30FF0000u, 0x40FF0000u) == 0x40FF0000u, "a see-through picture stays so"); ck(aap_fit(0x90FE0000u, 0) == R, "spilled over: the palette's");
    const int SW = 13, SH = 9; std::vector<uint32_t> s(SW * SH, 0u);
    for (int y = 2; y < 8; y++) for (int x = 1; x < 11; x++) s[y * SW + x] = (x + y) % 3 == 0 ? R : (x < 6 ? K : W);
    for (auto z : {std::pair<int,int>{19, 14}, {7, 5}, {13, 22}, {39, 27}, {1, 1}}) {
        std::vector<uint32_t> d(z.first * z.second); int soft = 0;
        gj_aa_resample((intptr_t)d.data(), z.first, z.second, (intptr_t)s.data(), SW, 0, 0, SW, SH);
        for (uint32_t p : d) soft += !in.count(p);
        ck(soft > 0, "the resample mixes");
        aap_fit_image((intptr_t)d.data(), z.first, z.second, (intptr_t)s.data(), SW, 0, 0, SW, SH);
        for (uint32_t p : d) ck(in.count(p) == 1, "resampled: in the palette or clear");
    }
    // brought down from 4 x
    std::vector<uint32_t> h(16 * 8, 0u), o(6 * 4, 0u);
    for (int y = 0; y < 8; y++) for (int x = 0; x < 16; x++) if (x < 6) h[y * 16 + x] = 0xFF224466u; else if (x < 10) h[y * 16 + x] = R; else if (x < 13) h[y * 16 + x] = K;
    aap_box((intptr_t)h.data(), 16, 8, 4, (intptr_t)o.data(), 6, 4, -1, 1);
    ck(o[6 + 0] != 0xFF224466u && in.count(o[6 + 0]) == 1, "two shades: the palette's"); ck(in.count(o[6 + 1]) == 1, "mixed"); ck(o[6 + 2] == 0, "a quarter over nothing: clear"); ck(o[0] == 0, "above: untouched");
    o.assign(24, 0u); aap_box((intptr_t)h.data(), 16, 8, 4, (intptr_t)o.data(), 6, 4, 4, 3); ck(o[3 * 6 + 4] == 0xFF224466u, "one shade kept"); // (and past the edge: no write)
    // xf_soft.h: a solid square turned / moved half a pixel / made small
    {
        const int N = 40; std::vector<uint32_t> s(10 * 10, R), q(N * N, 0u);
        auto sum = [&]() { double a = 0; for (uint32_t c : q) a += (c >> 24) / 255.0; return a; };
        auto turn = [&](double deg, double k) { std::vector<float> m(9, 0.f); double c = cos(deg * M_PI / 180) / (10 * k), t = sin(deg * M_PI / 180) / (10 * k); m[0] = c; m[1] = t; m[2] = 0.5 - 20 * (c + t); m[3] = -t; m[4] = c; m[5] = 0.5 - 20 * (c - t); m[8] = 1; return m; };
        auto draw = [&](std::vector<float> m, float op, int er, int pal) { xfs_draw((intptr_t)s.data(), 10, 10, (intptr_t)q.data(), N, N, (intptr_t)m.data(), 0, 0, N - 1, N - 1, op, 0, 0, er, pal); };
        draw(turn(0, 1), 1, 0, 0); int solid = 0; for (uint32_t c : q) solid += c == R; ck(solid == 100 && sum() == 100, "straight: the same pixels");
        q.assign(N * N, 0u); draw(turn(30, 1), 1, 0, 0); int half = 0, col = 0; for (uint32_t c : q) { half += (c >> 24) > 0 && (c >> 24) < 255; col += (c >> 24) && (c & 0xFFFFFFu) != 0xFF0000u; }
        ck(fabs(sum() - 100) < 1.5 && half > 20 && col == 0, "turned 30: its area, soft edges, its own color");
        q.assign(N * N, 0u); draw(turn(30, 1), 1, 0, 1); half = 0; for (uint32_t c : q) half += c && c != R; ck(half == 0 && fabs(sum() - 100) < 6, "PALETTE ONLY: solid or clear");
        q.assign(N * N, K); draw(turn(30, 1), 1, 1, 0); ck(fabs(1600 - sum() - 100) < 1.5, "erase takes its area away");
        q.assign(N * N, 0u); draw(turn(30, 1), 0.5f, 0, 0); ck(q[20 * N + 20] == 0x80FF0000u, "opacity 50");
        q.assign(N * N, 0u); draw(turn(0, 0.3), 1, 0, 0); ck(fabs(sum() - 9) < 0.7, "made small: its area");
        for (int y = 0; y < 10; y++) for (int x = 0; x < 10; x++) s[y * 10 + x] = (x + y) & 1 ? W : 0u;
        q.assign(N * N, 0u); draw(turn(20, 1), 1, 0, 0); bool ok = true; for (uint32_t c : q) if (c && (c & 0xFFFFFFu) != 0xFFFFFFu) ok = false; ck(ok, "no dark rim from clear pixels");
    }
    // tile_soft.h: a tile read smoothly
    {
        std::vector<uint32_t> t(64, 0u); for (int y = 0; y < 8; y++) for (int x = 0; x < 8; x++) t[y * 8 + x] = x < 4 ? R : W;
        ck(!tls_need(8, 8, 16, 24, 0) && !tls_need(8, 8, 8, 8, 270) && !tls_need(8, 8, 16, 16, -90) && tls_need(8, 8, 12, 8, 0) && tls_need(8, 8, 8, 8, 30) && tls_need(8, 8, 4, 8, 0), "when a tile needs it");
        tls_set((intptr_t)t.data(), 8, 8, 8, 16, 16, 0, 0, 0, 0); bool ok = true;
        for (int y = -20; y < 40; y++) for (int x = -20; x < 40; x++) ok &= tls_px(x, y) == (((x + 160) % 16) < 8 ? R : W) && tls_cover() == 1;
        ck(ok, "twice as large: the same pixels, before the origin too");
        tls_set((intptr_t)t.data(), 8, 8, 8, 8, 8, 0, 1, 0, 0); ck(tls_px(0, 0) == W && tls_px(7, 0) == R, "flipped");
        tls_set((intptr_t)t.data(), 8, 8, 8, 8, 8, 90, 0, 0, 0); ck(tls_px(0, 0) == W && tls_px(0, -1) == R && tls_px(0, -7) == W, "a quarter turn");
        tls_set((intptr_t)t.data(), 8, 8, 8, 8, 8, 30, 0, 0, 0); int mix = 0; double r = 0;
        for (int y = 0; y < 80; y++) for (int x = 0; x < 80; x++) { uint32_t p = tls_px(x, y); mix += p != R && p != W; r += 1 - ((p >> 8) & 255) / 255.0; }
        ck(mix > 800 && fabs(r / 6400 - 0.5) < 0.02, "turned 30: mixed along the edges, half of it each color");
        for (int i = 0; i < 64; i++) t[i] = i % 8 < 4 ? R : 0u;
        tls_set((intptr_t)t.data(), 8, 8, 8, 8, 8, 30, 0, 0, 0); ok = true; double c = 0;
        for (int y = 0; y < 80; y++) for (int x = 0; x < 80; x++) { uint32_t p = tls_px(x, y); c += tls_cover(); if (p && p != R) ok = false; }
        ck(ok && fabs(c / 6400 - 0.5) < 0.02, "clear parts: the color stays, the cover says how much");
        for (int i = 0; i < 64; i++) t[i] = i % 8 < 4 ? R : W;
        std::vector<int32_t> pl{255, 0, 0, 255, 255, 255}; aap_set((intptr_t)pl.data(), 2); tls_set((intptr_t)t.data(), 8, 8, 8, 11, 11, 30, 0, 0, 1); ok = true;
        for (int y = 0; y < 60; y++) for (int x = 0; x < 60; x++) { uint32_t p = tls_px(x, y); ok &= p == R || p == W; }
        ck(ok, "PALETTE ONLY: its colors");
        tls_set((intptr_t)t.data(), 8, 8, 8, 8, 8, 0, 0, 0, 0); tls_ink(B); ck(tls_px(1, 1) == B && tls_px(6, 1) == B, "one ink");
        const int16_t px[] = {0, 20, 0}, py[] = {0, 0, 20}; tls_poly((intptr_t)px, (intptr_t)py, 3);
        ck(tls_poly_cover(5, 5) == 1 && tls_poly_cover(10, 0) == 1 && tls_poly_cover(15, 15) == 0 && fabs(tls_poly_cover(10.5f, 10) - (1 - 0.3536)) < 0.01, "a polygon, soft outside its line");
    }
    printf("%d checks, %d failed\n", n, bad); return bad != 0;
}
