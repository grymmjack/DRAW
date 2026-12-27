// unit test of native/aa_palette.h: g++ -std=c++17 -fsanitize=address,undefined -Wall -o /tmp/aap DEV/aa/unit.cpp && /tmp/aap
#include "../../native/aa_palette.h"
#include "../../native/aa_resample.h"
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
    printf("%d checks, %d failed\n", n, bad); return bad != 0;
}
