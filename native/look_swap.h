#ifndef GJ_LOOK_SWAP_H
#define GJ_LOOK_SWAP_H
// -----------------------------------------------------------------------------
// The colors of THEME, all at once, for the part of DRAW that is drawn next
// (CFG/THEME-COLORS, THC_part%). places = n addresses (one _OFFSET each) of the
// theme's color fields; a TYPE with strings in it packs them, so they are not
// aligned: memcpy. keepAt (0 = no) gets the n colors that are there now, then the
// n colors of useAt (0 = no) are put there.
// -----------------------------------------------------------------------------
#include <algorithm>
#include <cmath>
#include <cstdint>
#include <cstring>

extern "C" void gj_look_swap(intptr_t places_, intptr_t keepAt_, intptr_t useAt_, int32_t n) {
    const intptr_t *places = reinterpret_cast<const intptr_t *>(places_);
    uint32_t *keepAt = reinterpret_cast<uint32_t *>(keepAt_);
    const uint32_t *useAt = reinterpret_cast<const uint32_t *>(useAt_);
    if (!places) return;
    // (all are kept before one is written: a color with two keys, DRAWER_PANEL_BG = BINS_PANEL_BG, is one place)
    for (int32_t i = 0; keepAt && i < n; ++i)
        if (places[i]) std::memcpy(keepAt + i, reinterpret_cast<const void *>(places[i]), 4);
    for (int32_t i = 0; useAt && i < n; ++i)
        if (places[i]) std::memcpy(reinterpret_cast<void *>(places[i]), useAt + i, 4);
}

// A button picture's n pixels through its four sliders, the same sums as a color's
// (THC_filter_by): hue -180..180, saturation -100..100, brightness and contrast -50..50.
extern "C" void gj_look_picture(intptr_t px_, int32_t n, int32_t hue, int32_t sat, int32_t bri, int32_t con) {
    uint32_t *px = reinterpret_cast<uint32_t *>(px_);
    if (!px) return;
    auto lim = [](float v) { return std::min(1.0f, std::max(0.0f, v)); };
    for (int32_t i = 0; i < n; ++i) {
        const uint32_t c = px[i];
        if (!(c >> 24)) continue;
        const float r = ((c >> 16) & 255) / 255.0f, g = ((c >> 8) & 255) / 255.0f, b = (c & 255) / 255.0f;
        const float hi = std::max(r, std::max(g, b)), lo = std::min(r, std::min(g, b)), d = hi - lo;
        float l = (hi + lo) / 2, h = 0, s = 0;
        if (d > 0) {
            s = d / (1 - std::fabs(2 * l - 1));
            h = 60 * (hi == r ? (g - b) / d : hi == g ? 2 + (b - r) / d : 4 + (r - g) / d);
        }
        h = std::fmod(h + hue + 720, 360.0f);
        s = (sat > 0 && s < .02f) ? sat / 250.0f : lim(s * (1 + sat / 100.0f)); // (a gray takes the hue)
        l = lim((l - .5f) * (1 + con / 50.0f) + .5f + bri / 100.0f);
        const float k = (1 - std::fabs(2 * l - 1)) * s, x = k * (1 - std::fabs(std::fmod(h / 60, 2.0f) - 1)), m = l - k / 2;
        float o[3] = {0, 0, 0};
        const int sec = std::min(5, (int)(h / 60));
        static const int A[6] = {0, 1, 1, 2, 2, 0}, B[6] = {1, 0, 2, 1, 0, 2};
        o[A[sec]] = k; o[B[sec]] = x;
        const uint32_t R = (uint32_t)((o[0] + m) * 255 + .5f), G = (uint32_t)((o[1] + m) * 255 + .5f), Bl = (uint32_t)((o[2] + m) * 255 + .5f);
        px[i] = (c & 0xFF000000u) | (R << 16) | (G << 8) | Bl;
    }
}

#endif
