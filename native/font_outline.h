// font_outline.h - a TrueType / OpenType font's glyphs as path text (PLANS/VECTOR-LAYERS.md,
// Text to outlines). The reader is stb_truetype.h; the size and the baseline are QB64-PE's
// (internal/c/parts/video/font/font.cpp), so an outline lies where _UPRINTSTRING puts the glyph.
// TOOLS/VECTOR-TEXT uses it, DEV/vector/unit.cpp tests it.
#ifndef DRAW_FONT_OUTLINE_H
#define DRAW_FONT_OUTLINE_H
#include <stdint.h>
#include <cmath>
#include <cstdio>
#include <string>
#include <vector>
#if defined(__GNUC__)
#pragma GCC diagnostic push
#pragma GCC diagnostic ignored "-Wunused-function"
#endif
#define STBTT_STATIC
#define STB_TRUETYPE_IMPLEMENTATION
#include "stb_truetype.h"
#if defined(__GNUC__)
#pragma GCC diagnostic pop
#endif

namespace fontol {
struct Font { std::vector<unsigned char> b; stbtt_fontinfo f; bool ok; int asc, em; };
inline Font &font() { static Font v; return v; }
inline std::string &text() { static std::string s; return s; }
inline int s16(const unsigned char *p) { return (int16_t)(p[0] << 8 | p[1]); }
inline void num(std::string &d, double v) {
    char b[32]; snprintf(b, sizeof b, "%.4f", v); std::string s = b;
    while (s.back() == '0') s.pop_back();
    if (s.back() == '.') s.pop_back();
    if (s == "-0") s = "0";
    if (!d.empty() && (d.back() == '.' || (d.back() >= '0' && d.back() <= '9'))) d += ' ';
    d += s;
}
} // namespace fontol

// The font file's bytes, n of them (kept until the next one): 1 = its glyphs can be read.
inline int32_t fo_font(char *data, int32_t n) {
    fontol::Font &F = fontol::font(); F.ok = false; F.b.clear();
    if (n < 12) return 0;
    F.b.assign((unsigned char *)data, (unsigned char *)data + n); F.b.resize((size_t)n + 4096, 0); // (a cut-off table reads zeros)
    int at = stbtt_GetFontOffsetForIndex(F.b.data(), 0);
    if (at < 0 || at + 12 > n || !stbtt_InitFont(&F.f, F.b.data(), at)) return 0;
    const unsigned char *hd = F.b.data() + F.f.head, *hh = F.b.data() + F.f.hhea, *o = 0;
    F.em = hd[18] << 8 | hd[19]; if (!F.em) return 0;
    // the ascender, as FreeType picks it
    uint32_t os = stbtt__find_table(F.b.data(), at, "OS/2"); if (os && os + 78 <= (uint32_t)n) o = F.b.data() + os;
    int as = fontol::s16(hh + 4), ds = fontol::s16(hh + 6);
    if (o && ((o[63] & 128) || (!as && !ds))) {
        as = fontol::s16(o + 68); ds = fontol::s16(o + 70);
        if (!as && !ds) { as = o[74] << 8 | o[75]; }
    }
    F.asc = as; F.ok = true;
    return 1;
}

// Pixels from the top of the cell to the baseline at this font size.
inline int32_t fo_base(int32_t size) {
    fontol::Font &F = fontol::font(); if (!F.ok || !F.em) return 0;
    return (int32_t)((int64_t)F.asc * size / F.em); // (cut off, as _UPRINTSTRING's)
}

// How far the pen goes, whole pixels.
inline int32_t fo_wide(int32_t cp, int32_t size) {
    fontol::Font &F = fontol::font(); if (!F.ok) return 0;
    int a = 0, l = 0; stbtt_GetCodepointHMetrics(&F.f, cp, &a, &l);
    return (int32_t)floor((double)a * size / F.em + .5);
}

// The glyph of a codepoint, the pen on 0, 0 and y down: = the length of its path text (0: nothing to see).
inline int32_t fo_glyph(int32_t cp, int32_t size) {
    fontol::Font &F = fontol::font(); std::string &d = fontol::text(); d.clear(); if (!F.ok) return 0;
    stbtt_vertex *v = 0; int n = stbtt_GetCodepointShape(&F.f, cp, &v); double k = (double)size / F.em, x = 0, y = 0; bool open = false;
    auto put = [&](double a, double b) { fontol::num(d, a * k); fontol::num(d, -b * k); };
    for (int i = 0; i < n; i++) {
        const stbtt_vertex &q = v[i];
        if (q.type == STBTT_vmove) { if (open) d += 'Z'; d += 'M'; put(q.x, q.y); open = true; }
        else if (q.type == STBTT_vline) { if (q.x != x || q.y != y) { d += 'L'; put(q.x, q.y); } }
        else if (q.type == STBTT_vcurve) { d += 'C'; put(x + (q.cx - x) * 2 / 3, y + (q.cy - y) * 2 / 3); put(q.x + (q.cx - q.x) * 2. / 3, q.y + (q.cy - q.y) * 2. / 3); put(q.x, q.y); }
        else if (q.type == STBTT_vcubic) { d += 'C'; put(q.cx, q.cy); put(q.cx1, q.cy1); put(q.x, q.y); }
        x = q.x; y = q.y;
    }
    if (open) d += 'Z';
    if (v) stbtt_FreeShape(&F.f, v);
    return (int32_t)d.size();
}
inline void fo_text(char *dst) { std::string &t = fontol::text(); for (size_t i = 0; i < t.size(); i++) dst[i] = t[i]; }
#endif
