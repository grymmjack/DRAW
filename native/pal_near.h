#ifndef GJ_PAL_NEAR_H
#define GJ_PAL_NEAR_H
// -----------------------------------------------------------------------------
// The two colours of a palette nearest to r, g, b (REMAP TO PALETTE,
// PALETTE_LOADER_remap_image%): the sum of the squared differences, each rounded to a
// whole number first; of equal ones the first. BASIC's checked array reads made a
// 256-colour palette on a big canvas take seconds a preview.
//   pal: n colours, three int32 each. gj_pal_near returns the nearest one's number,
//   gj_pal_second the next one's, gj_pal_dist(0 / 1) their distances (INT32_MAX = none).
// -----------------------------------------------------------------------------
#include <stdint.h>
#include <math.h>
static int32_t gj_pal_sec = 0, gj_pal_d0 = INT32_MAX, gj_pal_d1 = INT32_MAX;
extern "C" int32_t gj_pal_near(float r, float g, float b, uintptr_t pal, int32_t n) {
    const int32_t *p = (const int32_t *)pal;
    int32_t best = 0, sec = 0, d0 = INT32_MAX, d1 = INT32_MAX;
    // exact colours (no error carried): no rounding needed
    int32_t ir = (int32_t)r, ig = (int32_t)g, ib = (int32_t)b;
    bool whole = (float)ir == r && (float)ig == g && (float)ib == b;
    for (int32_t i = 0; i < n; i++, p += 3) {
        int32_t dr, dg, db;
        if (whole) { dr = ir - p[0]; dg = ig - p[1]; db = ib - p[2]; }
        else { dr = (int32_t)lrintf(r - p[0]); dg = (int32_t)lrintf(g - p[1]); db = (int32_t)lrintf(b - p[2]); }
        int32_t d = dr * dr + dg * dg + db * db;
        if (d < d0) { d1 = d0; sec = best; d0 = d; best = i; }
        else if (d < d1) { d1 = d; sec = i; }
    }
    gj_pal_sec = sec; gj_pal_d0 = d0; gj_pal_d1 = d1;
    return best;
}
extern "C" int32_t gj_pal_second(void) { return gj_pal_sec; }
extern "C" int32_t gj_pal_dist(int32_t which) { return which ? gj_pal_d1 : gj_pal_d0; }
#endif
