// g++ -O2 -o /tmp/pal-unit DEV/pal/unit.cpp && /tmp/pal-unit
// native/pal_near.h: CIEDE2000 against pairs published by Sharma, Wu and Dalal (2005),
// the quick pre-sort against trying every colour, and the khaki that went to gray.
#include "../../native/pal_near.h"
#include <stdio.h>
#include <stdlib.h>
static int bad = 0;
static void ok(bool v, const char *t) { printf("%s %s\n", v ? "ok  " : "FAIL", t); if (!v) bad++; }
int main() {
    const double T[][7] = {{50, 2.6772, -79.7751, 50, 0, -82.7485, 2.0425}, {50, 0, 0, 50, -1, 2, 2.3669}, {50, 2.49, -0.001, 50, -2.49, 0.0009, 7.1792},
        {50, 2.49, -0.001, 50, -2.49, 0.0011, 7.2195}, {50, 2.5, 0, 73, 25, -18, 27.1492}, {60.2574, -34.0099, 36.2677, 60.4626, -34.1751, 39.4387, 1.2644},
        {22.7233, 20.0904, -46.6940, 23.0331, 14.9730, -42.5619, 2.0373}, {90.8027, -2.0831, 1.4410, 91.1528, -1.6435, 0.0447, 1.4441}, {2.0776, 0.0795, -1.1350, 0.9033, -0.0636, -0.5514, 0.9082}};
    bool all = true;
    for (auto &t : T) {
        gj_pal_lab a, b; a.L = t[0]; a.a = t[1]; a.b = t[2]; b.L = t[3]; b.a = t[4]; b.b = t[5];
        if (fabs(sqrt(gj_pal_de(a, b)) - t[6]) > 0.0001) { all = false; printf("  %f, not %f\n", sqrt(gj_pal_de(a, b)), t[6]); }
    }
    ok(all, "the published CIEDE2000 pairs");
    const int32_t A2[] = {0,0,0, 154,0,95, 64,0,226, 203,11,254, 0,116,7, 128,128,128, 31,152,255, 172,164,255, 78,80,0, 241,92,0, 191,191,191, 255,134,226, 9,203,1, 207,213,11, 80,245,150, 255,255,254};
    ok(gj_pal_near(208, 221, 141, (uintptr_t)A2, 16) == 10, "by RGB khaki is nearest to gray");
    ok(gj_pal_look(208, 221, 141, (uintptr_t)A2, 16) == 13, "to the eye it is nearest to yellow");
    ok(gj_pal_look(31, 152, 255, (uintptr_t)A2, 16) == 6, "a colour of the palette stays");
    srand(5); int miss = 0; const int N = 20000; int32_t p[768];
    for (int i = 0; i < 768; i++) p[i] = rand() % 256;
    for (int t = 0; t < N; t++) {
        int32_t r = rand() % 256, g = rand() % 256, b = rand() % 256; gj_pal_lab c = gj_pal_tolab(r, g, b); double m = 1e300;
        int got = gj_pal_look(r, g, b, (uintptr_t)p, 256);
        for (int i = 0; i < 256; i++) m = fmin(m, gj_pal_de(c, gj_pal_tolab(p[3*i], p[3*i+1], p[3*i+2])));
        if (gj_pal_de(c, gj_pal_tolab(p[3*got], p[3*got+1], p[3*got+2])) > m + 1e-9) miss++;
    }
    printf("     the pre-sort lost the best one %d times in %d\n", miss, N);
    ok(miss < N / 100, "the pre-sort keeps the best one (99%)");
    // the colours of a picture, and one of them lit
    uint32_t im[] = {0xFF102030, 0xFF102030, 0x00102030, 0xFFAABBCC, 0x80AABBCC, 0xFFAABBCC, 0xFF000001, 0x00FFFFFF};
    int32_t c[2], k[2];
    ok(gj_pal_count((uintptr_t)im, 8, (uintptr_t)c, (uintptr_t)k, 2) == 2 && c[0] == 0xAABBCC && k[0] == 3 && c[1] == 0x102030 && k[1] == 2, "the most used first, see-through ones left out");
    ok(gj_pal_seen(0) == 3 && gj_pal_seen(1) == 6, "how many in all");
    uint32_t d[8]; memcpy(d, im, sizeof d); gj_pal_lit((uintptr_t)d, (uintptr_t)im, 8, 0xAABBCC);
    ok(d[3] == im[3] && d[4] == im[4] && d[0] == 0xFF04080C && d[7] == 0x003F3F3F, "one colour lit, the rest a quarter, the alpha kept");
    return bad;
}
