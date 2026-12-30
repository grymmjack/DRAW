// native/retro_fmt.h - pictures as old machines keep them (rfm_): Apple II, IIGS, Macintosh, C64; the other
// machines in native/retro_sys.h (engines, Atari ST, Sinclair, MSX), retro_micros.h (computers), retro_tiles.h (consoles).
// Plan: PLANS/EXPORT-DIALOG.md. Glue: TOOLS/RETRO-FMT. Unit tests: DEV/retro/unit.cpp.
//
// rfm_convert: a picture (BGRA, straight alpha) + options (KEY=VALUE lines) -> what the machine can show
// (rfm_preview), where the picture broke its rules (rfm_clash_*) and the file's bytes (rfm_data).
// rfm_decode: a file's bytes -> the picture. The two are each other's test: decode(encode(x)) == preview.
//
// Written from the published layouts of each format. (c) 2026 grymmjack - MIT License
#pragma once
#include <math.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <algorithm>
#include <memory>
#include <string>
#include <vector>

typedef std::string rfm_s;
typedef std::vector<uint32_t> rfm_px;

struct rfm_fmt { const char *id, *sys, *name, *ext; int w, h, dw, dh; const char *size, *opts, *note; };
// w, h: the machine's pixels; dw, dh: DRAW's canvas for them (wide pixels doubled); 0: any size
#define RFM_C64 "BORDER=PEN:14:BORDER;"
#define RFM_C64BG "BG=PEN:AUTO:BACKGROUND;" RFM_C64
#define RFM_DOS "HEADER=LIST:NONE:HEADER:NONE,DOS 3.3 BSAVE;"
static const rfm_fmt RFM_F[] = {
    {"A2-HGR", "APPLE ][ HIRES", "HI-RES SCREEN", ".hgr", 280, 192, 280, 192, "8,192", RFM_DOS "LOADER=CHECK:1:BASIC LOADER ON A DISK;", "BLOAD NAME,A$2000. COLORS COME FROM NEIGHBORING DOTS, 7 AT A TIME"},
    {"A2-DHGR", "APPLE ][ DOUBLE HIRES", "DOUBLE HI-RES, 16 COLORS", ".dhgr", 140, 192, 280, 192, "16,384", RFM_DOS, "APPLE //E WITH 128K. THE AUXILIARY HALF, THEN THE MAIN ONE (A2FC)"},
    {"A2-DHGR-MONO", "APPLE ][ DOUBLE HIRES", "DOUBLE HI-RES, MONOCHROME", ".dhgr", 560, 192, 560, 384, "16,384", RFM_DOS, "560 DOTS ACROSS, BLACK AND WHITE"},
    {"A2-LGR", "APPLE ][ LORES", "LO-RES SCREEN", ".lgr", 40, 48, 80, 48, "1,024", RFM_DOS "LOADER=CHECK:1:BASIC LOADER ON A DISK;", "BLOAD NAME,A$400"},
    {"A2-DLGR", "APPLE ][ LORES", "DOUBLE LO-RES SCREEN", ".dlgr", 80, 48, 80, 48, "2,048", RFM_DOS, "APPLE //E WITH 128K. THE AUXILIARY HALF, THEN THE MAIN ONE"},
    {"GS-SHR", "APPLE IIGS", "SUPER HI-RES SCREEN", ".shr", 320, 200, 320, 200, "32,768", "PALETTES=NUM:16:PALETTES:1:16;", "16 COLORS OF 4,096 A LINE, FROM UP TO 16 PALETTES. FILE TYPE $C1, AUX $0000"},
    {"GS-3200", "APPLE IIGS", "3200 COLORS (BROOKS)", ".3200", 320, 200, 320, 200, "38,400", "", "A PALETTE OF ITS OWN FOR EVERY LINE. FILE TYPE $C1, AUX $0002"},
    {"MAC-PAINT", "MAC CLASSIC", "MACPAINT", ".mac", 576, 720, 576, 720, "UP TO 54,000", "MACBINARY=CHECK:1:MACBINARY HEADER;", "A PAGE OF 576 X 720, BLACK AND WHITE. THE HEADER KEEPS ITS TYPE (PNTG) OUTSIDE A MAC"},
    {"C64-KOALA", "C=64 MULTICOLOR", "KOALA PAINTER", ".koa", 160, 200, 320, 200, "10,003", RFM_C64BG, "LOADS AT $6000"},
    {"C64-KOALA-GG", "C=64 MULTICOLOR", "KOALA PAINTER, COMPRESSED", ".gg", 160, 200, 320, 200, "UP TO 10,003", RFM_C64BG, "RUNS OF THE SAME BYTE PACKED"},
    {"C64-OCP", "C=64 MULTICOLOR", "ADVANCED ART STUDIO", ".ocp", 160, 200, 320, 200, "10,018", RFM_C64BG, "LOADS AT $2000. KEEPS THE BORDER TOO"},
    {"C64-AMICA", "C=64 MULTICOLOR", "AMICA PAINT", ".ami", 160, 200, 320, 200, "UP TO 10,260", RFM_C64BG, "LOADS AT $4000, PACKED"},
    {"C64-MC-PRG", "C=64 MULTICOLOR", "PROGRAM THAT SHOWS IT", ".prg", 160, 200, 320, 200, "16,145", RFM_C64BG, "LOAD AND RUN: THE PICTURE, UNTIL A KEY"},
    {"C64-ART", "C=64 HIRES", "ART STUDIO", ".art", 320, 200, 320, 200, "9,009", RFM_C64, "LOADS AT $2000. TWO COLORS IN 8 X 8"},
    {"C64-DOODLE", "C=64 HIRES", "DOODLE", ".dd", 320, 200, 320, 200, "9,218", RFM_C64, "LOADS AT $5C00"},
    {"C64-HBM", "C=64 HIRES", "HIRES BITMAP", ".hbm", 320, 200, 320, 200, "8,002", "", "TWO COLORS IN ALL, LOADS AT $2000"},
    {"C64-HI-PRG", "C=64 HIRES", "PROGRAM THAT SHOWS IT", ".prg", 320, 200, 320, 200, "16,145", RFM_C64, "LOAD AND RUN: THE PICTURE, UNTIL A KEY"},
    {"C64-SPD", "C=64 SPRITES", "SPRITEPAD", ".spd", 0, 0, 0, 0, "64 A SPRITE", "MODE=LIST:AUTO:MODE:AUTO,HIRES,MULTICOLOR;MC1=PEN:AUTO:SHARED COLOR 1;MC2=PEN:AUTO:SHARED COLOR 2;BG=PEN:0:BACKGROUND;", "THE PICTURE CUT INTO 24 X 21 SPRITES, ROW BY ROW"},
    {"C64-SPR", "C=64 SPRITES", "SPRITES, 64 BYTES EACH", ".spr", 0, 0, 0, 0, "64 A SPRITE", "MODE=LIST:AUTO:MODE:AUTO,HIRES,MULTICOLOR;MC1=PEN:AUTO:SHARED COLOR 1;MC2=PEN:AUTO:SHARED COLOR 2;", "THE BYTES A POINTER SHOWS, NOTHING ELSE"},
    {"C64-SPR-ASM", "C=64 SPRITES", "SPRITES FOR AN ASSEMBLER", ".asm", 0, 0, 0, 0, "TEXT", "MODE=LIST:AUTO:MODE:AUTO,HIRES,MULTICOLOR;MC1=PEN:AUTO:SHARED COLOR 1;MC2=PEN:AUTO:SHARED COLOR 2;", ".BYTE LINES, THE COLORS AS COMMENTS"},
    {"C64-SPR-BAS", "C=64 SPRITES", "SPRITES IN BASIC DATA", ".txt", 0, 0, 0, 0, "TEXT", "MODE=LIST:AUTO:MODE:AUTO,HIRES,MULTICOLOR;MC1=PEN:AUTO:SHARED COLOR 1;MC2=PEN:AUTO:SHARED COLOR 2;", "A LISTING FOR PETCAT OR AN EMULATOR'S PASTE, SHOWING UP TO 8"},
};
static const int RFM_N1 = sizeof RFM_F / sizeof *RFM_F; // the rest: RFX_F in native/retro_sys.h (rfm_at, RFM_N)

// DRAW's palettes for them (ASSETS/PALETTES: C=64, APPLE2-LORES; HGR is black, purple, green, blue, orange, white)
static const uint32_t RFM_P64[16] = {0x000000, 0xFFFFFF, 0x813338, 0x75CEC8, 0x8E3C97, 0x56AC4D, 0x2E2C9B, 0xEDF171, 0x8E5029, 0x553800, 0xC46C71, 0x4A4A4A, 0x7B7B7B, 0xA9FF9F, 0x706DEB, 0xB2B2B2};
static const uint32_t RFM_PLO[16] = {0x000000, 0x9A005F, 0x4000E2, 0xCB0BFE, 0x007407, 0x808080, 0x1F98FF, 0xACA4FF, 0x4E5000, 0xF15C00, 0xBFBFBF, 0xFF86E2, 0x09CB01, 0xCFD50B, 0x50F596, 0xFFFFFE};
static const uint32_t RFM_PHI[6] = {0x000000, 0xB63DFF, 0x43C300, 0x10A4E3, 0xEA5D15, 0xFFFFFF};
static const uint32_t RFM_PBW[2] = {0x000000, 0xFFFFFF};

// ---- the state of the last convert / decode ----
struct rfm_box { int x, y, w, h; };
static struct {
    int f, w, h;                 // the format, the preview's size
    rfm_px view; rfm_s data, err, said, opts;
    std::vector<std::pair<rfm_s, rfm_s>> more; rfm_s side; // files that belong beside it (extension, bytes); where the one being read is, without its extension
    std::vector<rfm_box> clash; int lost; // colors of the picture that are not in what it became
    int bg; // the file's own screen-wide background, a color of its machine (-1: none)
} rfm;

static rfm_s rfm_opt(const rfm_s &o, const char *k, const char *d) {
    rfm_s key = rfm_s(k) + "="; size_t p = 0;
    while (p < o.size()) { size_t e = o.find('\n', p); if (e == rfm_s::npos) e = o.size(); if (o.compare(p, key.size(), key) == 0) return o.substr(p + key.size(), e - p - key.size()); p = e + 1; }
    return d;
}
static int rfm_int(const rfm_s &o, const char *k, int d) { rfm_s v = rfm_opt(o, k, ""); return v.empty() || (!isdigit((unsigned char)v[0]) && v[0] != '-') ? d : atoi(v.c_str()); }

// ---- how far two colors are apart ----
struct rfm_c3 { float a, b, c; };
static bool rfm_ok = false; // OKLab instead of RGB
static rfm_c3 rfm_rgb(uint32_t c) { return {(float)(c >> 16 & 255), (float)(c >> 8 & 255), (float)(c & 255)}; }
static rfm_c3 rfm_space(rfm_c3 c) {
    if (!rfm_ok) return c;
    static float lin[256]; if (lin[255] == 0) for (int i = 0; i < 256; i++) { float v = i / 255.f; lin[i] = v <= .04045f ? v / 12.92f : powf((v + .055f) / 1.055f, 2.4f); }
    auto L = [&](float v) { return lin[v < 0 ? 0 : v > 255 ? 255 : (int)(v + .5f)]; };
    float r = L(c.a), g = L(c.b), b = L(c.c);
    float l = cbrtf(.4122214708f * r + .5363325363f * g + .0514459929f * b), m = cbrtf(.2119034982f * r + .6806995451f * g + .1073969566f * b), s = cbrtf(.0883024619f * r + .2817188376f * g + .6299787005f * b);
    return {400 * (.2104542553f * l + .793617785f * m - .0040720468f * s), 400 * (1.9779984951f * l - 2.428592205f * m + .4505937099f * s), 400 * (.0259040371f * l + .7827717662f * m - .808675766f * s)};
}
static float rfm_d(rfm_c3 p, rfm_c3 q) { float a = p.a - q.a, b = p.b - q.b, c = p.c - q.c; return rfm_ok ? a * a + b * b + c * c : a * a * .9f + b * b * 1.4f + c * c * .7f; }

struct rfm_pal { std::vector<rfm_c3> rgb, sp; std::vector<uint32_t> c; bool gray = true; void add(uint32_t v) { v &= 0xFFFFFF; gray = gray && (v >> 8 & 255) == (v & 255) && v >> 16 == (v & 255); c.push_back(v); rgb.push_back(rfm_rgb(v)); sp.push_back(rfm_space(rgb.back())); } void set(const uint32_t *p, int n) { gray = true; c.clear(); rgb.clear(); sp.clear(); for (int i = 0; i < n; i++) add(p[i]); } };
static int rfm_near(const rfm_pal &p, rfm_c3 c, uint32_t mask = 0xFFFFFFFF) {
    rfm_c3 q = rfm_space(c); int b = -1; float bd = 1e30f;
    for (size_t i = 0; i < p.sp.size(); i++) if (i > 31 || mask >> i & 1) { float d = rfm_d(p.sp[i], q); if (d < bd) bd = d, b = (int)i; }
    return b < 0 ? 0 : b;
}

// a color as bright as c, in gray: with only grays to mix, the color that no mix can give must not count
static rfm_c3 rfm_gray(rfm_c3 c) {
    if (c.a == c.b && c.b == c.c) return c;
    float v = (c.a * .9f + c.b * 1.4f + c.c * .7f) / 3; if (rfm_ok) { v = rfm_space(c).a / 400; v = v * v * v; v = 255 * (v <= .0031308f ? v * 12.92f : 1.055f * powf(v, 1 / 2.4f) - .055f); }
    return {v, v, v};
}

// a screen of one tint, its shades lightest first: black to white spread over them. A shade itself stays
static rfm_c3 rfm_tint(const rfm_pal &p, rfm_c3 c) {
    for (const rfm_c3 &q : p.rgb) if (q.a == c.a && q.b == c.b && q.c == c.c) return c;
    float v = (rfm_ok ? rfm_space(c).a / rfm_space({255, 255, 255}).a : rfm_gray(c).a / 255) * (p.rgb.size() - 1); v = p.rgb.size() - 1 - v; int i = v < 0 ? 0 : (int)v; if (i > (int)p.rgb.size() - 2) i = (int)p.rgb.size() - 2;
    rfm_c3 a = p.rgb[i], b = p.rgb[i + 1]; float t = v - i; return {a.a + (b.a - a.a) * t, a.b + (b.b - a.b) * t, a.c + (b.c - a.c) * t};
}

// ---- dithering: every pixel gets a color of the palette its place has ----
struct rfm_dither { int kind; float k; }; // kind: 0 none, 2 / 4 / 8 Bayer, 10 Floyd-Steinberg, 11 Atkinson
static rfm_dither rfm_dither_of(const rfm_s &o) {
    rfm_s d = rfm_opt(o, "DITHER", "NONE"); float k = rfm_int(o, "DITHER_STRENGTH", 100) / 100.f;
    return {d == "BAYER2" ? 2 : d == "BAYER4" ? 4 : d == "BAYER8" ? 8 : d == "FS" ? 10 : d == "ATKINSON" ? 11 : 0, k < 0 ? 0 : k > 1 ? 1 : k};
}
static float rfm_bayer(int n, int x, int y) { int v = 0; for (int b = n >> 1, m = 1; b; b >>= 1, m <<= 2) v += ((x & b ? 1 : 0) ^ (y & b ? 1 : 0) ? 2 : 0) * m + (y & b ? 1 : 0) * m; return (v + .5f) / (n * n); }
template <class P, class M> static std::vector<uint8_t> rfm_map(const std::vector<rfm_c3> &src, int w, int h, rfm_dither d, P palAt, M maskAt) {
    std::vector<uint8_t> out(w * h);
    if (d.kind < 10) {
        for (int y = 0; y < h; y++) for (int x = 0; x < w; x++) {
            const rfm_pal &p = palAt(x, y); uint32_t m = maskAt(x, y); rfm_c3 c = src[y * w + x]; if (d.kind && p.gray) c = rfm_gray(c); int a = rfm_near(p, c, m);
            if (d.kind && p.gray) { // the gray below and the one above, by where c lies between them
                int lo = -1, hi = -1; for (size_t i = 0; i < p.rgb.size(); i++) if (i > 31 || m >> i & 1) { float g = p.rgb[i].a; if (g <= c.a && (lo < 0 || g > p.rgb[lo].a)) lo = (int)i; if (g >= c.a && (hi < 0 || g < p.rgb[hi].a)) hi = (int)i; }
                if (lo >= 0 && hi >= 0 && p.rgb[hi].a > p.rgb[lo].a && fabsf(c.a - p.rgb[a].a) > 1) { float t = (c.a - p.rgb[lo].a) / (p.rgb[hi].a - p.rgb[lo].a); t = a == lo ? t * d.k : 1 - (1 - t) * d.k; a = rfm_bayer(d.kind, x, y) < t ? hi : lo; }
            } else if (d.kind) { // the color on the other side of c, mixed in by how far along c lies
                rfm_c3 q = p.rgb[a]; float e = fabsf(c.a - q.a) + fabsf(c.b - q.b) + fabsf(c.c - q.c);
                if (e > 3) { int b = a; for (int k = 1; k < 8 && b == a; k = k * 2 + 1) b = rfm_near(p, {c.a + (c.a - q.a) * k, c.b + (c.b - q.b) * k, c.c + (c.c - q.c) * k}, m); if (b != a) { rfm_c3 r = p.rgb[b]; float dx = r.a - q.a, dy = r.b - q.b, dz = r.c - q.c, f = ((c.a - q.a) * dx + (c.b - q.b) * dy + (c.c - q.c) * dz) / (dx * dx + dy * dy + dz * dz); if (rfm_bayer(d.kind, x, y) < f * d.k) a = b; } }
            }
            out[y * w + x] = (uint8_t)a;
        }
        return out;
    }
    std::vector<rfm_c3> e((size_t)(w + 4) * (h + 3), rfm_c3{0, 0, 0});
    auto put = [&](int x, int y, rfm_c3 v, float k) { rfm_c3 &q = e[(size_t)y * (w + 4) + x + 2]; q.a += v.a * k; q.b += v.b * k; q.c += v.c * k; };
    for (int y = 0; y < h; y++) for (int i = 0; i < w; i++) {
        int s = y & 1 ? -1 : 1, x = s > 0 ? i : w - 1 - i; rfm_c3 c = src[y * w + x], q = e[(size_t)y * (w + 4) + x + 2]; const rfm_pal &p = palAt(x, y); if (p.gray) c = rfm_gray(c);
        auto cl = [](float v) { return v < 0 ? 0.f : v > 255 ? 255.f : v; }; c = {cl(c.a + q.a), cl(c.b + q.b), cl(c.c + q.c)};
        int a = rfm_near(p, c, maskAt(x, y)); out[y * w + x] = (uint8_t)a; rfm_c3 r = p.rgb[a], v = {(c.a - r.a) * d.k, (c.b - r.b) * d.k, (c.c - r.c) * d.k};
        if (d.kind == 10) { put(x + s, y, v, 7 / 16.f); put(x - s, y + 1, v, 3 / 16.f); put(x, y + 1, v, 5 / 16.f); put(x + s, y + 1, v, 1 / 16.f); }
        else { put(x + s, y, v, .125f); put(x + 2 * s, y, v, .125f); put(x - s, y + 1, v, .125f); put(x, y + 1, v, .125f); put(x + s, y + 1, v, .125f); put(x, y + 2, v, .125f); }
    }
    return out;
}

// ---- the picture at the machine's size ----
// SIZE: CROP = pixel for pixel from the top left (a smaller one is padded), FIT = all of it, scaled;
// SHRINK=1 = FIT for a picture bigger than the screen, one to one for any other
static std::vector<rfm_c3> rfm_source(const uint32_t *px, int w, int h, const rfm_fmt &f, const rfm_s &o, bool avg) {
    std::vector<rfm_c3> out((size_t)f.w * f.h); rfm_s pad = rfm_opt(o, "PAD_COLOR", f.id[0] == 'M' ? "FFFFFF" : "000000"); rfm_c3 bg = rfm_rgb((uint32_t)strtoul(pad.c_str() + (pad[0] == '#'), 0, 16));
    double sx = (double)f.dw / f.w, sy = (double)f.dh / f.h, ox = 0, oy = 0; // a machine pixel in the picture's
    if (w == f.w && h == f.h) sx = sy = 1;
    else if ((rfm_opt(o, "SIZE", "CROP") == "FIT" && (w != f.dw || h != f.dh)) || (rfm_opt(o, "SHRINK", "0") == "1" && (w > f.dw || h > f.dh))) { double k = std::max((double)w / f.dw, (double)h / f.dh); sx *= k; sy *= k; ox = (w - f.w * sx) / 2; oy = (h - f.h * sy) / 2; avg = true; }
    auto at = [&](int x, int y) -> rfm_c3 { if (x < 0 || y < 0 || x >= w || y >= h) return bg; uint32_t c = px[(size_t)y * w + x]; float a = (c >> 24) / 255.f; rfm_c3 q = rfm_rgb(c); return {q.a * a + bg.a * (1 - a), q.b * a + bg.b * (1 - a), q.c * a + bg.c * (1 - a)}; };
    for (int y = 0; y < f.h; y++) for (int x = 0; x < f.w; x++) {
        double x0 = ox + x * sx, y0 = oy + y * sy; int ax = (int)floor(x0 + 1e-6), ay = (int)floor(y0 + 1e-6), bx = (int)ceil(x0 + sx - 1e-6), by = (int)ceil(y0 + sy - 1e-6);
        if (!avg || bx <= ax + 1 && by <= ay + 1) { out[(size_t)y * f.w + x] = at((int)floor(x0 + (sx - 1) / 2 + 1e-6), (int)floor(y0 + (sy - 1) / 2 + 1e-6)); continue; }
        rfm_c3 s = {0, 0, 0}; int n = 0; for (int j = ay; j < by; j++) for (int i = ax; i < bx; i++) { rfm_c3 c = at(i, j); s.a += c.a; s.b += c.b; s.c += c.c; n++; }
        out[(size_t)y * f.w + x] = {s.a / n, s.b / n, s.c / n};
    }
    return out;
}
static uint32_t rfm_int_of(rfm_c3 c) { return (uint32_t)(c.a + .5f) << 16 | (uint32_t)(c.b + .5f) << 8 | (uint32_t)(c.c + .5f); }

template <class C> static void rfm_show(const rfm_fmt &f, C colorAt) {
    rfm.w = f.dw; rfm.h = f.dh; rfm.view.resize((size_t)f.dw * f.dh);
    for (int y = 0; y < f.dh; y++) for (int x = 0; x < f.dw; x++) rfm.view[(size_t)y * f.dw + x] = 0xFF000000u | colorAt(x * f.w / f.dw, y * f.h / f.dh);
}
static void rfm_mark(const rfm_fmt &f, int x, int y, int w, int h) { int x0 = x * f.dw / f.w, y0 = y * f.dh / f.h; rfm.clash.push_back({x0, y0, (x + w) * f.dw / f.w - x0, (y + h) * f.dh / f.h - y0}); }
static int rfm_shared(const rfm_s &o, const char *k, int d) { rfm_s v = rfm_opt(o, k, ""); return v.empty() || v == "AUTO" ? d : atoi(v.c_str()) & 15; }

// ==== Apple II ====
static int rfm_hgr_at(int y) { return (y & 7) * 0x400 + ((y >> 3) & 7) * 0x80 + (y >> 6) * 0x28; }
static int rfm_lgr_at(int r) { return (r & 7) * 0x80 + (r >> 3) * 0x28; }
// what dot x of a hi-res line looks like: its neighbors, its column, its byte's high bit
static int rfm_hgr_look(int l, int b, int r, int x, int hi) {
    if (b) return l || r ? 5 : (x & 1 ? (hi ? 4 : 2) : (hi ? 3 : 1));
    return l && r ? (x & 1 ? (hi ? 3 : 1) : (hi ? 4 : 2)) : 0;
}
static void rfm_hgr_line(const rfm_c3 *t, uint8_t *out) { // the 280 dots + 40 high bits nearest to t (each choice weighed with all that follow)
    rfm_pal p; p.set(RFM_PHI, 6);
    float cost[8]; static uint8_t from[281][8]; for (int s = 0; s < 8; s++) cost[s] = s & 1 ? 1e30f : 0; // state: the dot before, this dot, the byte's bit
    auto st = [](int prev, int cur, int hi) { return prev | cur << 1 | hi << 2; };
    for (int x = 0; x < 280; x++) {
        float e[6]; rfm_c3 q = rfm_space(t[x]); for (int c = 0; c < 6; c++) e[c] = rfm_d(p.sp[c], q) * (x && x < 279 ? 1 : .25f); // (the edge dots have one neighbor: a flat color would end in a white line)
        float nc[8]; for (int s = 0; s < 8; s++) nc[s] = 1e30f;
        for (int s = 0; s < 8; s++) if (cost[s] < 1e29f) for (int nx = 0; nx < 2; nx++) {
            if (x == 279 && nx) continue;
            int pv = s & 1, cu = s >> 1 & 1, hi = s >> 2; float c = cost[s] + e[rfm_hgr_look(pv, cu, nx, x, hi)];
            for (int nh = 0; nh < 2; nh++) { if ((x + 1) % 7 && nh != hi) continue; int n = st(cu, nx, nh); float cc = c + (nh != hi ? .01f : 0); if (cc < nc[n]) nc[n] = cc, from[x + 1][n] = (uint8_t)s; }
        }
        memcpy(cost, nc, sizeof cost);
    }
    int s = 0; for (int i = 1; i < 8; i++) if (cost[i] < cost[s]) s = i;
    memset(out, 0, 40);
    for (int x = 280; x > 0; x--) { s = from[x][s]; if (s >> 1 & 1) out[(x - 1) / 7] |= 1 << ((x - 1) % 7); if (s >> 2) out[(x - 1) / 7] |= 0x80; }
}
static void rfm_hgr_show(const rfm_fmt &f, const uint8_t *d) {
    std::vector<uint8_t> v(280 * 192);
    for (int y = 0; y < 192; y++) { const uint8_t *l = d + rfm_hgr_at(y); auto b = [&](int x) { return x < 0 || x > 279 ? 0 : l[x / 7] >> (x % 7) & 1; }; for (int x = 0; x < 280; x++) v[y * 280 + x] = (uint8_t)rfm_hgr_look(b(x - 1), b(x), b(x + 1), x, l[x / 7] >> 7); }
    rfm_show(f, [&](int x, int y) { return RFM_PHI[v[y * 280 + x]]; });
}
static const uint8_t RFM_DHI[16] = {0, 1, 8, 9, 4, 5, 12, 13, 2, 3, 10, 11, 6, 7, 14, 15}; // a color's four dots, left = 8
static void rfm_dhgr_show(const rfm_fmt &f, const uint8_t *d) {
    auto dot = [&](int x, int y) { int c = x / 7; return d[(c & 1 ? 8192 : 0) + rfm_hgr_at(y) + c / 2] >> (x % 7) & 1; };
    if (f.w == 560) rfm_show(f, [&](int x, int y) { return RFM_PBW[dot(x, y)]; });
    else rfm_show(f, [&](int x, int y) { int v = 0; for (int i = 0; i < 4; i++) v = v << 1 | dot(x * 4 + i, y); for (int c = 0; c < 16; c++) if (RFM_DHI[c] == v) return RFM_PLO[c]; return 0u; });
}
static void rfm_lgr_show(const rfm_fmt &f, const uint8_t *d) {
    rfm_show(f, [&](int x, int y) {
        int aux = f.w == 80 && !(x & 1), v = d[(f.w == 80 && !aux ? 1024 : 0) + rfm_lgr_at(y / 2) + (f.w == 80 ? x / 2 : x)]; v = y & 1 ? v >> 4 : v & 15;
        return RFM_PLO[aux ? (v << 1 & 15) | v >> 3 : v]; });
}
static rfm_s rfm_dos_head(const rfm_s &o, rfm_s d, int addr) {
    if (rfm_opt(o, "HEADER", "NONE").compare(0, 3, "DOS")) return d;
    char h[4] = {(char)(addr & 255), (char)(addr >> 8), (char)(d.size() & 255), (char)(d.size() >> 8)}; return rfm_s(h, 4) + d;
}
static rfm_s rfm_apple2(const rfm_fmt &f, const std::vector<rfm_c3> &src, const rfm_s &o) {
    rfm_dither di = rfm_dither_of(o); rfm_pal p; auto all = [](int, int) { return 0xFFFFFFFFu; }; auto pal = [&](int, int) -> const rfm_pal & { return p; };
    if (!strcmp(f.id, "A2-HGR")) {
        p.set(RFM_PHI, 6); std::vector<rfm_c3> t = src; std::vector<uint8_t> ideal = rfm_map(src, 280, 192, {0, 1}, pal, all);
        if (di.kind) { std::vector<rfm_c3> half(140 * 192); for (int i = 0; i < 140 * 192; i++) { rfm_c3 a = src[i * 2], b = src[i * 2 + 1]; half[i] = {(a.a + b.a) / 2, (a.b + b.b) / 2, (a.c + b.c) / 2}; } auto m = rfm_map(half, 140, 192, di, pal, all); for (int i = 0; i < 280 * 192; i++) t[i] = p.rgb[m[i / 2]]; }
        rfm_s d(8192, 0); for (int y = 0; y < 192; y++) rfm_hgr_line(&t[y * 280], (uint8_t *)&d[rfm_hgr_at(y)]);
        rfm_hgr_show(f, (const uint8_t *)d.data());
        for (int y = 0; y < 192; y += 8) for (int c = 0; c < 40; c++) { int bad = 0; for (int j = 0; j < 8; j++) for (int i = 0; i < 7; i++) { int k = (y + j) * 280 + c * 7 + i; bad += (rfm.view[k] & 0xFFFFFF) != RFM_PHI[ideal[k]]; } if (bad > 2) rfm_mark(f, c * 7, y, 7, 8); }
        return rfm_dos_head(o, d, 0x2000);
    }
    if (!strcmp(f.id, "A2-LGR") || !strcmp(f.id, "A2-DLGR")) {
        p.set(RFM_PLO, 16); auto v = rfm_map(src, f.w, 48, di, pal, all); rfm_s d(f.w == 80 ? 2048 : 1024, 0);
        for (int y = 0; y < 48; y++) for (int x = 0; x < f.w; x++) { int c = v[y * f.w + x], at = rfm_lgr_at(y / 2) + (f.w == 80 ? x / 2 + (x & 1 ? 1024 : 0) : x); if (f.w == 80 && !(x & 1)) c = c >> 1 | (c & 1) << 3; d[at] |= y & 1 ? c << 4 : c; }
        rfm_lgr_show(f, (const uint8_t *)d.data()); return rfm_dos_head(o, d, 0x400);
    }
    rfm_s d(16384, 0); bool mono = f.w == 560; if (mono) p.set(RFM_PBW, 2); else p.set(RFM_PLO, 16);
    auto v = rfm_map(src, f.w, 192, di, pal, all); auto dot = [&](int x, int y) { int c = x / 7; d[(c & 1 ? 8192 : 0) + rfm_hgr_at(y) + c / 2] |= 1 << (x % 7); };
    for (int y = 0; y < 192; y++) for (int x = 0; x < f.w; x++) { int c = v[y * f.w + x]; if (mono) { if (c) dot(x, y); } else for (int i = 0; i < 4; i++) if (RFM_DHI[c] & 8 >> i) dot(x * 4 + i, y); }
    rfm_dhgr_show(f, (const uint8_t *)d.data()); return rfm_dos_head(o, d, 0x2000);
}

// ==== IIGS: 16 of 4,096 colors a line ====
static uint32_t rfm_c12(int v) { return (uint32_t)((v >> 8 & 15) * 17) << 16 | (uint32_t)((v >> 4 & 15) * 17) << 8 | (uint32_t)((v & 15) * 17); }
static int rfm_to12(rfm_c3 c) { auto q = [](float v) { int i = (int)(v / 17 + .5f); return i < 0 ? 0 : i > 15 ? 15 : i; }; return q(c.a) << 8 | q(c.b) << 4 | q(c.c); }
static std::vector<int> rfm_pick16(const std::vector<int> &cnt) { // the 16 of 4,096 that stand for these best
    std::vector<int> have; for (int i = 0; i < 4096; i++) if (cnt[i]) have.push_back(i);
    if (have.size() <= 16) return have;
    struct B { std::vector<int> c; }; std::vector<B> bx(1); bx[0].c = have;
    while (bx.size() < 16) { // median cut: the box with the most spread x weight
        int best = -1, axis = 0; double bs = 0;
        for (size_t b = 0; b < bx.size(); b++) if (bx[b].c.size() > 1) for (int a = 0; a < 3; a++) { int lo = 15, hi = 0; double n = 0; for (int c : bx[b].c) { int v = c >> (a * 4) & 15; lo = std::min(lo, v); hi = std::max(hi, v); n += cnt[c]; } double s = (hi - lo) * (hi - lo) * sqrt(n); if (s > bs) bs = s, best = (int)b, axis = a; }
        if (best < 0) break;
        auto &c = bx[best].c; std::sort(c.begin(), c.end(), [&](int p, int q) { int a = p >> (axis * 4) & 15, b = q >> (axis * 4) & 15; return a != b ? a < b : p < q; });
        double n = 0, s = 0; for (int v : c) n += cnt[v]; size_t k = 0; while (k + 2 < c.size() && s + cnt[c[k]] < n / 2) s += cnt[c[k++]]; B nb; nb.c.assign(c.begin() + k + 1, c.end()); c.resize(k + 1); bx.push_back(nb);
    }
    std::vector<int> pal; for (auto &b : bx) { double r = 0, g = 0, l = 0, n = 0; for (int c : b.c) { double w = cnt[c]; r += (c >> 8) * w; g += (c >> 4 & 15) * w; l += (c & 15) * w; n += w; } pal.push_back((int)(r / n + .5) << 8 | (int)(g / n + .5) << 4 | (int)(l / n + .5)); }
    for (int it = 0; it < 3; it++) { std::vector<double> s(pal.size() * 4, 0); for (int c : have) { int b = 0, bd = 1 << 30; for (size_t i = 0; i < pal.size(); i++) { int x = (c >> 8) - (pal[i] >> 8), y = (c >> 4 & 15) - (pal[i] >> 4 & 15), z = (c & 15) - (pal[i] & 15), d = x * x * 9 + y * y * 14 + z * z * 7; if (d < bd) bd = d, b = (int)i; } double w = cnt[c]; s[b * 4] += (c >> 8) * w; s[b * 4 + 1] += (c >> 4 & 15) * w; s[b * 4 + 2] += (c & 15) * w; s[b * 4 + 3] += w; } for (size_t i = 0; i < pal.size(); i++) if (s[i * 4 + 3] > 0) { double n = s[i * 4 + 3]; pal[i] = (int)(s[i * 4] / n + .5) << 8 | (int)(s[i * 4 + 1] / n + .5) << 4 | (int)(s[i * 4 + 2] / n + .5); } }
    std::sort(pal.begin(), pal.end()); pal.erase(std::unique(pal.begin(), pal.end()), pal.end()); return pal;
}
static rfm_s rfm_iigs(const rfm_fmt &f, const std::vector<rfm_c3> &src, const rfm_s &o) {
    bool brooks = !strcmp(f.id, "GS-3200"); int k = brooks ? 200 : std::max(1, std::min(16, rfm_int(o, "PALETTES", 16)));
    std::vector<std::vector<int>> line(200, std::vector<int>(4096, 0)); std::vector<int> cc(320 * 200), all(4096, 0);
    for (int y = 0; y < 200; y++) { int n = 0; for (int x = 0; x < 320; x++) { int c = rfm_to12(src[y * 320 + x]); cc[y * 320 + x] = c; if (!line[y][c]++) n++; all[c]++; } if (n > 16) rfm_mark(f, 0, y, 320, 1); }
    std::vector<int> use(200); std::vector<std::vector<int>> pal(k); for (int y = 0; y < 200; y++) use[y] = y * k / 200;
    int tot = 0; for (int v : all) tot += v > 0; if (tot <= 16 && !brooks) { k = 1; pal.resize(1); std::fill(use.begin(), use.end(), 0); }
    for (int it = 0; it < (brooks || k == 1 ? 1 : 4); it++) {
        for (int g = 0; g < k; g++) { std::vector<int> c(4096, 0); bool any = false; for (int y = 0; y < 200; y++) if (use[y] == g) { any = true; for (int i = 0; i < 4096; i++) c[i] += line[y][i]; } if (any) pal[g] = rfm_pick16(c); if (pal[g].empty()) pal[g].push_back(0); }
        if (brooks || k == 1 || it == 3) break;
        for (int y = 0; y < 200; y++) { double bd = 1e30; int b = use[y]; for (int g = 0; g < k; g++) { double s = 0; for (int i = 0; i < 4096 && s < bd; i++) if (line[y][i]) { int m = 1 << 30; for (int c : pal[g]) { int r = (i >> 8) - (c >> 8), q = (i >> 4 & 15) - (c >> 4 & 15), l = (i & 15) - (c & 15); m = std::min(m, r * r * 9 + q * q * 14 + l * l * 7); } s += (double)m * line[y][i]; } if (s < bd) bd = s, b = g; } use[y] = b; }
    }
    std::vector<rfm_pal> p(k); for (int g = 0; g < k; g++) { for (int c : pal[g]) p[g].add(rfm_c12(c)); }
    auto v = rfm_map(src, 320, 200, rfm_dither_of(o), [&](int, int y) -> const rfm_pal & { return p[use[y]]; }, [](int, int) { return 0xFFFFu; });
    rfm_s d(brooks ? 38400 : 32768, 0); for (int i = 0; i < 64000; i++) d[i / 2] |= i & 1 ? v[i] : v[i] << 4;
    auto put = [&](int at, int c) { d[at] = (char)(c & 255); d[at + 1] = (char)(c >> 8); };
    if (brooks) { for (int y = 0; y < 200; y++) for (size_t i = 0; i < pal[y].size(); i++) put(32000 + y * 32 + (15 - (int)i) * 2, pal[y][i]); }
    else { for (int y = 0; y < 200; y++) d[32000 + y] = (char)use[y]; for (int g = 0; g < k; g++) for (size_t i = 0; i < pal[g].size(); i++) put(32256 + g * 32 + (int)i * 2, pal[g][i]); }
    return d;
}
static rfm_s rfm_unpackbytes(const rfm_s &s, size_t most) { // the IIgs' own PackBytes (file type $C0, aux $0001)
    rfm_s o; size_t p = 0; while (p < s.size() && o.size() < most) { int c = (uint8_t)s[p++], n = (c & 63) + 1, k = c >> 6; if (k == 0) { o += s.substr(p, n); p += n; } else { size_t u = k == 2 ? 4 : 1; if (p + u > s.size()) break; for (int i = 0; i < (k == 3 ? n * 4 : n); i++) o += s.substr(p, u); p += u; } } return o;
}
static void rfm_iigs_show(const rfm_fmt &f, const uint8_t *d) {
    bool brooks = !strcmp(f.id, "GS-3200");
    rfm_show(f, [&](int x, int y) { int v = d[y * 160 + x / 2]; v = x & 1 ? v & 15 : v >> 4; int at = brooks ? 32000 + y * 32 + (15 - v) * 2 : 32256 + (d[32000 + y] & 15) * 32 + v * 2; return rfm_c12((d[at] | d[at + 1] << 8) & 0xFFF); });
}

// ==== MacPaint ====
static rfm_s rfm_packbits(const uint8_t *p, int n) {
    rfm_s o; int i = 0;
    while (i < n) { int r = 1; while (i + r < n && r < 128 && p[i + r] == p[i]) r++; if (r > 2) { o += (char)(1 - r); o += (char)p[i]; i += r; continue; } int s = i; while (i < n && i - s < 128 && !(i + 2 < n && p[i] == p[i + 1] && p[i] == p[i + 2])) i++; o += (char)(i - s - 1); o.append((const char *)p + s, i - s); }
    return o;
}
static rfm_s rfm_macpaint(const rfm_fmt &f, const std::vector<rfm_c3> &src, const rfm_s &o) {
    rfm_pal p; p.set(RFM_PBW, 2); auto v = rfm_map(src, 576, 720, rfm_dither_of(o), [&](int, int) -> const rfm_pal & { return p; }, [](int, int) { return 3u; });
    rfm_s d(512, 0); d[3] = 2; static const uint8_t PT[38][8] = {{255, 255, 255, 255, 255, 255, 255, 255}, {221, 255, 119, 255, 221, 255, 119, 255}, {221, 119, 221, 119, 221, 119, 221, 119}, {170, 85, 170, 85, 170, 85, 170, 85}, {85, 255, 85, 255, 85, 255, 85, 255}}; memcpy(&d[4], PT, sizeof PT);
    for (int y = 0; y < 720; y++) { uint8_t r[72] = {0}; for (int x = 0; x < 576; x++) if (!v[y * 576 + x]) r[x / 8] |= 128 >> (x & 7); d += rfm_packbits(r, 72); }
    rfm_show(f, [&](int x, int y) { return RFM_PBW[v[y * 576 + x]]; });
    if (!rfm_int(o, "MACBINARY", 1)) return d;
    rfm_s h(128, 0), nm = rfm_opt(o, "NAME", "PICTURE").substr(0, 31); h[1] = (char)nm.size(); memcpy(&h[2], nm.data(), nm.size()); memcpy(&h[65], "PNTGMPNT", 8);
    size_t n = d.size(); for (int i = 0; i < 4; i++) h[83 + i] = (char)(n >> (24 - 8 * i)); h[122] = h[123] = (char)129; unsigned c = 0; for (int i = 0; i < 124; i++) { c ^= (unsigned)(uint8_t)h[i] << 8; for (int b = 0; b < 8; b++) c = c & 0x8000 ? c << 1 ^ 0x1021 : c << 1; c &= 0xFFFF; } h[124] = (char)(c >> 8); h[125] = (char)c;
    d.resize((n + 127) / 128 * 128, 0); return h + d;
}
static bool rfm_macpaint_show(const rfm_fmt &f, const rfm_s &s) {
    size_t p = 512; if (s.size() > 640 && s[0] == 0 && !s.compare(65, 4, "PNTG")) p += 128; std::vector<uint8_t> r(72 * 720, 0); size_t n = 0;
    while (p < s.size() && n < r.size()) { int c = (int8_t)s[p++]; if (c >= 0) { if (n + c + 1 > r.size()) return false; for (int i = 0; i <= c && p < s.size(); i++) r[n++] = (uint8_t)s[p++]; } else if (c != -128) { if (p >= s.size()) break; if (n + 1 - c > r.size()) return false; for (int i = 0; i < 1 - c; i++) r[n++] = (uint8_t)s[p]; p++; } }
    if (n < r.size()) return false; // exactly a page, no more and no less: .pnt is six other programs' name too, and their bytes come out as noise
    rfm_show(f, [&](int x, int y) { return RFM_PBW[!(r[y * 72 + x / 8] >> (7 - (x & 7)) & 1)]; }); return true;
}

// ==== C64 bitmaps ====
struct rfm_c64 { uint8_t bmp[8000], scr[1000], col[1000]; int bg, border; };
static float rfm_pp[16][16]; // from pen to pen
static rfm_c64 rfm_c64_make(const rfm_fmt &f, const std::vector<rfm_c3> &src, const rfm_s &o, bool two) {
    bool mc = f.w == 160; rfm_c64 r; memset(&r, 0, sizeof r); int cw = mc ? 4 : 8, own = mc ? 3 : 2; rfm_dither di = rfm_dither_of(o);
    rfm_pal p; p.set(RFM_P64, 16); for (int a = 0; a < 16; a++) for (int b = 0; b < 16; b++) rfm_pp[a][b] = rfm_d(p.sp[a], p.sp[b]);
    auto pal = [&](int, int) -> const rfm_pal & { return p; }; auto pens = rfm_map(src, f.w, 200, di, pal, [](int, int) { return 0xFFFFu; }), plain = di.kind ? rfm_map(src, f.w, 200, {0, 1}, pal, [](int, int) { return 0xFFFFu; }) : pens;
    std::vector<std::vector<std::pair<int, int>>> hist(1000); std::vector<uint32_t> mask(1000), set0(1000); int cnt[16] = {0};
    for (int c = 0; c < 1000; c++) { int h[16] = {0}; for (int y = 0; y < 8; y++) for (int x = 0; x < cw; x++) { int at = (c / 40 * 8 + y) * f.w + c % 40 * cw + x; h[pens[at]]++; set0[c] |= 1u << plain[at]; } for (int i = 0; i < 16; i++) if (h[i]) hist[c].push_back({i, h[i]}), cnt[i] += h[i]; }
    // the best own colors for a cell, given one it has for free (-1: none)
    auto best = [&](int c, int fr, uint32_t &m) { auto &h = hist[c]; int need = 0; m = fr >= 0 ? 1u << fr : 0; for (auto &q : h) if (q.first != fr) need++, m |= 1u << q.first; if (need <= own) return 0.f;
        float bd = 1e30f; uint32_t bm = 0; int lim = own == 3 ? 16 : 1; for (int a = 0; a < 16; a++) for (int b = a; b < 16; b++) for (int e = own == 3 ? b : 0; e < lim; e++) { uint32_t t = 1u << a | 1u << b | (own == 3 ? 1u << e : 0) | (fr >= 0 ? 1u << fr : 0); float s = 0; for (auto &q : h) { float d = 1e30f; for (int i = 0; i < 16; i++) if (t >> i & 1) d = std::min(d, rfm_pp[q.first][i]); s += d * q.second; if (s >= bd) break; } if (s < bd) bd = s, bm = t; }
        m = bm; return bd; };
    if (mc) {
        r.bg = rfm_shared(o, "BG", -1);
        if (r.bg < 0) { float bd = 1e30f; int bc = -1; for (int b = 0; b < 16; b++) { float s = 0; uint32_t m; for (int c = 0; c < 1000 && s <= bd; c++) if (hist[c].size() > 3) s += best(c, b, m); if (s < bd || (s == bd && cnt[b] > bc)) bd = s, r.bg = b, bc = cnt[b]; } }
        for (int c = 0; c < 1000; c++) best(c, r.bg, mask[c]);
    } else if (two) { // two colors in all: the picture's own, or black and white when it has more (the file does not keep them)
        int a = 0, b = -1; for (int i = 1; i < 16; i++) if (cnt[i] > cnt[a]) a = i; for (int i = 0; i < 16; i++) if (i != a && (b < 0 || cnt[i] > cnt[b])) b = i; int used = 0; for (int i = 0; i < 16; i++) used += cnt[i] > 0; if (used > 2) a = 0, b = 1; std::fill(mask.begin(), mask.end(), 1u << a | 1u << b);
    } else for (int c = 0; c < 1000; c++) best(c, -1, mask[c]);
    for (int c = 0; c < 1000; c++) { int n = 0; for (int i = 0; i < 16; i++) if (set0[c] >> i & 1 && !(mc && i == r.bg)) n++; if (n > own || (two && (set0[c] & ~mask[0]))) rfm_mark(f, c % 40 * cw, c / 40 * 8, cw, 8); }
    auto v = rfm_map(src, f.w, 200, di, pal, [&](int x, int y) { return mask[y / 8 * 40 + x / cw]; });
    for (int c = 0; c < 1000; c++) { // which color goes where; the bits
        int n = 0, q[4] = {0, 0, 0, 0}, code[16] = {0}; if (mc) { for (int i = 0; i < 16; i++) if (i != r.bg && mask[c] >> i & 1 && n < 3) q[n++] = i; code[r.bg] = 0; for (int i = 0; i < n; i++) code[q[i]] = i + 1; r.scr[c] = (uint8_t)(q[0] << 4 | q[1]); r.col[c] = (uint8_t)q[2]; }
        else { for (int i = 0; i < 16; i++) if (mask[c] >> i & 1 && n < 2) q[n++] = i; if (n == 1) q[1] = q[0]; code[q[1]] = 1; code[q[0]] = 0; r.scr[c] = (uint8_t)(q[1] << 4 | q[0]); }
        for (int y = 0; y < 8; y++) { int b = 0; for (int x = 0; x < cw; x++) { int k = code[v[(c / 40 * 8 + y) * f.w + c % 40 * cw + x]]; b = mc ? b << 2 | k : b << 1 | k; } r.bmp[c * 8 + y] = (uint8_t)b; }
    }
    r.border = rfm_shared(o, "BORDER", 14); return r;
}
static void rfm_c64_show(const rfm_fmt &f, const rfm_c64 &r) {
    rfm_show(f, [&](int x, int y) { bool mc = f.w == 160; int c = y / 8 * 40 + x / (mc ? 4 : 8), b = r.bmp[c * 8 + (y & 7)]; if (!mc) return RFM_P64[b >> (7 - (x & 7)) & 1 ? r.scr[c] >> 4 : r.scr[c] & 15];
        int k = b >> (6 - (x & 3) * 2) & 3; return RFM_P64[k == 0 ? r.bg : k == 1 ? r.scr[c] >> 4 : k == 2 ? r.scr[c] & 15 : r.col[c] & 15]; });
}
static rfm_s rfm_addr(int a) { rfm_s s(2, 0); s[0] = (char)a; s[1] = (char)(a >> 8); return s; }
static rfm_s rfm_by(const uint8_t *p, int n) { return rfm_s((const char *)p, n); }
static const int RFM_VIEW_END = 0x100; // our viewer's code and mark end here ($0901)
static rfm_s rfm_viewer(const rfm_c64 &r, bool mc) {
    rfm_s c; auto b = [&](std::initializer_list<int> l) { for (int v : l) c += (char)v; };
    b({0x0B, 0x08, 0xEA, 0x07, 0x9E, '2', '0', '6', '4', 0, 0, 0, 0, 0, 0}); // 2026 SYS2064; $0810:
    auto poke = [&](int v, int a) { b({0xA9, v, 0x8D, a & 255, a >> 8}); };
    poke(0x3B, 0xD011); poke(mc ? 0x18 : 0x08, 0xD016); poke(0x18, 0xD018); poke(r.border, 0xD020); poke(r.bg, 0xD021); b({0xA2, 0});
    for (int i = 0; i < 8; i++) { int s = (i < 4 ? 0x3F40 : 0x4328) + (i & 3) * 256, d = (i < 4 ? 0x0400 : 0xD800) + (i & 3) * 256; if ((i & 3) == 3) s -= 24, d -= 24; b({0xBD, s & 255, s >> 8, 0x9D, d & 255, d >> 8}); } // (the last quarter overlaps: 1000 bytes, not 1024)
    b({0xE8, 0xD0, 0xCD, 0x20, 0xE4, 0xFF, 0xF0, 0xFB}); poke(0x1B, 0xD011); poke(0xC8, 0xD016); poke(0x15, 0xD018); b({0x4C, 0x44, 0xE5}); // the loop; a key; the text screen back, cleared
    c.resize(RFM_VIEW_END - 8, 0); c += "DRAWPIC"; c += (char)(mc ? 1 : 0); c.resize(0x2000 - 0x0801, 0); c[RFM_VIEW_END] = (char)r.bg; c[RFM_VIEW_END + 1] = (char)r.border;
    return rfm_addr(0x0801) + c + rfm_by(r.bmp, 8000) + rfm_by(r.scr, 1000) + rfm_by(r.col, 1000);
}
static rfm_s rfm_rle(const rfm_s &d, int esc, bool countFirst, int maxRun) {
    rfm_s o; for (size_t i = 0; i < d.size();) { size_t r = 1; while (i + r < d.size() && (int)r < maxRun && d[i + r] == d[i]) r++; if (r > 3 || (uint8_t)d[i] == esc) { o += (char)esc; if (countFirst) { o += (char)r; o += d[i]; } else { o += d[i]; o += (char)r; } } else o.append(r, d[i]); i += r; } return o;
}
static rfm_s rfm_unrle(const rfm_s &d, size_t p, int esc, bool countFirst, size_t want) {
    rfm_s o; while (p < d.size() && o.size() < want) { if ((uint8_t)d[p] != esc) { o += d[p++]; continue; } if (p + 2 >= d.size() + (countFirst ? 1 : 0)) break; int a = (uint8_t)d[p + 1]; if (countFirst && a == 0) break; if (p + 2 >= d.size()) break; int b = (uint8_t)d[p + 2]; o.append(countFirst ? a : b ? b : 256, (char)(countFirst ? b : a)); p += 3; } return o;
}
static rfm_s rfm_c64_file(const rfm_fmt &f, const rfm_c64 &r) {
    rfm_s id = f.id, b = rfm_by(r.bmp, 8000), s = rfm_by(r.scr, 1000), c = rfm_by(r.col, 1000), bg(1, (char)r.bg), bo(1, (char)r.border);
    if (id == "C64-KOALA") return rfm_addr(0x6000) + b + s + c + bg;
    if (id == "C64-KOALA-GG") return rfm_addr(0x6000) + rfm_rle(b + s + c + bg, 0xFE, false, 255);
    if (id == "C64-OCP") return rfm_addr(0x2000) + b + s + bo + bg + rfm_s(14, 0) + c;
    if (id == "C64-AMICA") { rfm_s d = rfm_rle(b + s + c + bg + rfm_s(256, 0), 0xC2, true, 255); d += (char)0xC2; d += (char)0; return rfm_addr(0x4000) + d; }
    if (id == "C64-ART") return rfm_addr(0x2000) + b + s + bo + rfm_s(6, 0);
    if (id == "C64-DOODLE") return rfm_addr(0x5C00) + s + rfm_s(24, 0) + b + rfm_s(192, 0);
    if (id == "C64-HBM") return rfm_addr(0x2000) + b;
    return rfm_viewer(r, f.w == 160);
}

// ==== C64 sprites ====
static rfm_s rfm_sprites(const rfm_fmt &f, const uint32_t *px, int w, int h, const rfm_s &o) {
    int cols = std::max(1, w / 24), rows = std::max(1, h / 21), n = cols * rows, cnt[16] = {0}; rfm_pal p; p.set(RFM_P64, 16);
    std::vector<int8_t> pen((size_t)cols * 24 * rows * 21, -1); int W = cols * 24;
    for (int y = 0; y < rows * 21 && y < h; y++) for (int x = 0; x < W && x < w; x++) { uint32_t c = px[(size_t)y * w + x]; if (c >> 31) pen[y * W + x] = (int8_t)rfm_near(p, rfm_rgb(c)); }
    auto P = [&](int s, int x, int y) { return pen[(s / cols * 21 + y) * W + s % cols * 24 + x]; };
    auto used = [&](int s) { uint32_t m = 0; for (int i = 0; i < 504; i++) { int v = P(s, i % 24, i / 24); if (v >= 0) m |= 1u << v; } return m; };
    while (n > 1 && !used(n - 1)) n--;
    if (n > 256) n = 256;
    rfm_s mode = rfm_opt(o, "MODE", "AUTO"); bool mc = mode == "MULTICOLOR"; if (mode == "AUTO") for (int s = 0; s < n; s++) { uint32_t m = used(s); if (m & (m - 1)) mc = true; }
    for (int s = 0; s < n; s++) { uint32_t m = used(s); if (m & (m - 1)) for (int i = 0; i < 16; i++) if (m >> i & 1) cnt[i]++; } // (shared: in the most sprites that need more than one)
    int bg = rfm_shared(o, "BG", 0), m1 = rfm_shared(o, "MC1", -1), m2 = rfm_shared(o, "MC2", -1);
    auto most = [&](int no) { int b = -1; for (int i = 0; i < 16; i++) if (i != no && cnt[i] && (b < 0 || cnt[i] > cnt[b])) b = i; return b < 0 ? (no == 1 ? 0 : 1) : b; }; if (m1 < 0) m1 = most(m2); if (m2 < 0) m2 = most(m1);
    rfm_fmt g = f; g.w = g.dw = w; g.h = g.dh = h; std::vector<uint32_t> out((size_t)w * h, 0); rfm_s d, txt; char t[200]; std::vector<int> own(n);
    for (int s = 0; s < n; s++) {
        int k[16] = {0}; for (int i = 0; i < 504; i++) { int v = P(s, i % 24, i / 24); if (v >= 0 && !(mc && (v == m1 || v == m2))) k[v]++; } int b = 1, kinds = 0; for (int i = 0; i < 16; i++) { if (k[i]) kinds++; if (k[i] > k[b]) b = i; } own[s] = b;
        uint32_t m = 1u << b | (mc ? 1u << m1 | 1u << m2 : 0); uint8_t by[64] = {0}; bool wide = false;
        for (int y = 0; y < 21; y++) for (int x = 0; x < 24; x += mc ? 2 : 1) {
            int v = P(s, x, y); if (mc && P(s, x + 1, y) != v) wide = true; if (mc && v < 0) v = P(s, x + 1, y);
            int q = v < 0 ? -1 : rfm_near(p, p.rgb[v], m), code = q < 0 ? 0 : !mc ? 1 : q == b ? 2 : q == m1 ? 1 : 3; if (mc) by[y * 3 + x / 8] |= code << (6 - x % 8); else by[y * 3 + x / 8] |= code << (7 - x % 8);
            for (int i = 0; i < (mc ? 2 : 1); i++) { int X = s % cols * 24 + x + i, Y = s / cols * 21 + y; if (q >= 0 && X < w && Y < h) out[(size_t)Y * w + X] = 0xFF000000u | RFM_P64[q]; }
        }
        if (kinds > 1 || wide) rfm.clash.push_back({s % cols * 24, s / cols * 21, 24, 21});
        by[63] = (uint8_t)(b | (mc ? 128 : 0)); d += rfm_by(by, 64);
    }
    rfm.view = out; rfm.w = w; rfm.h = h; snprintf(t, sizeof t, "%d SPRITE%s, %s", n, n == 1 ? "" : "S", mc ? "MULTICOLOR" : "HIRES"); rfm.said = t; rfm_s id = f.id;
    if (id == "C64-SPR") return d;
    if (id == "C64-SPD") { rfm_s q = "SPD"; q += (char)1; q += (char)(n - 1); q += (char)0; q += (char)bg; q += (char)m1; q += (char)m2; q += d; q += (char)0; q += (char)(n - 1); q += (char)4; q += (char)0; return q; } // (one animation: all of them)
    if (id == "C64-SPR-ASM") {
        snprintf(t, sizeof t, "; %d sprites, %s, from DRAW\n; $d025 = %d, $d026 = %d (shared colors)\n", n, mc ? "multicolor ($d01c)" : "hires", m1, m2); txt = t;
        for (int s = 0; s < n; s++) { snprintf(t, sizeof t, "\nsprite_%d: ; color %d\n", s, own[s]); txt += t; for (int i = 0; i < 64; i += 3) { txt += "    .byte "; for (int j = i; j < i + 3 && j < 64; j++) { snprintf(t, sizeof t, "%s$%02x", j > i ? "," : "", (uint8_t)d[s * 64 + j]); txt += t; } txt += "\n"; } } return txt;
    }
    int m = std::min(n, 8); snprintf(t, sizeof t, "10 v=53248:printchr$(147):fors=0to%d:forb=0to62:reada:poke12288+s*64+b,a:next:next\n20 pokev+33,%d:pokev+37,%d:pokev+38,%d:pokev+28,%d:fors=0to%d:readc\n", n - 1, bg, m1, m2, mc ? 255 : 0, m - 1); txt = t;
    txt += "30 poke2040+s,192+s:pokev+39+s,c:pokev+s*2,40+s*30:pokev+s*2+1,120:next:pokev+21,255\n40 end\n"; int ln = 100;
    for (int s = 0; s < n; s++) for (int i = 0; i < 63; i += 9) { snprintf(t, sizeof t, "%d data", ln++); txt += t; for (int j = i; j < i + 9; j++) { snprintf(t, sizeof t, "%s%d", j > i ? "," : "", (uint8_t)d[s * 64 + j]); txt += t; } txt += "\n"; }
    snprintf(t, sizeof t, "%d data", ln); txt += t; for (int s = 0; s < m; s++) { snprintf(t, sizeof t, "%s%d", s ? "," : "", own[s]); txt += t; } return txt + "\n";
}

// ==== disks ====
static rfm_s rfm_d64(const rfm_s &name, const rfm_s &prg) { // a 35 track 1541 disk with one program
    static const int T0 = 18; auto secs = [](int t) { return t < 18 ? 21 : t < 25 ? 19 : t < 31 ? 18 : 17; }; auto at = [&](int t, int s) { int n = 0; for (int i = 1; i < t; i++) n += secs(i); return (n + s) * 256; };
    rfm_s d(174848, 0); std::vector<std::pair<int, int>> ch; int need = (int)(prg.size() + 253) / 254, t = 17, s = 0; std::vector<uint32_t> fr(36); for (int i = 1; i < 36; i++) fr[i] = (1u << secs(i)) - 1; fr[T0] &= ~3u;
    if (need > 664) return "";
    for (int i = 0; i < need; i++) { while (!fr[t]) { t = t < T0 ? t - 1 : t + 1; if (t == 0) t = 19; s = 0; } while (!(fr[t] >> s & 1)) s = (s + 1) % secs(t); ch.push_back({t, s}); fr[t] &= ~(1u << s); s = (s + 10) % secs(t); }
    for (int i = 0; i < need; i++) { int a = at(ch[i].first, ch[i].second); size_t n = std::min<size_t>(254, prg.size() - i * 254); bool last = i == need - 1; d[a] = (char)(last ? 0 : ch[i + 1].first); d[a + 1] = (char)(last ? n + 1 : ch[i + 1].second); memcpy(&d[a + 2], &prg[i * 254], n); }
    int b = at(18, 0); d[b] = 18; d[b + 1] = 1; d[b + 2] = 0x41; for (int i = 1; i < 36; i++) { int n = 0; for (int k = 0; k < 21; k++) n += fr[i] >> k & 1; d[b + i * 4] = (char)n; for (int k = 0; k < 3; k++) d[b + i * 4 + 1 + k] = (char)(fr[i] >> (8 * k)); }
    memset(&d[b + 0x90], 0xA0, 27); auto nm = [&](int p, rfm_s v, int n) { for (int i = 0; i < n; i++) d[p + i] = i < (int)v.size() ? (char)toupper((unsigned char)v[i]) : (char)0xA0; }; nm(b + 0x90, "DRAW", 16); d[b + 0xA2] = 'D'; d[b + 0xA3] = 'R'; d[b + 0xA5] = '2'; d[b + 0xA6] = 'A';
    b = at(18, 1); d[b + 1] = (char)255; d[b + 2] = (char)0x82; d[b + 3] = (char)ch[0].first; d[b + 4] = (char)ch[0].second; nm(b + 5, name, 16); d[b + 30] = (char)need; d[b + 31] = (char)(need >> 8); return d;
}
static rfm_s rfm_dsk(const rfm_s &name, const rfm_s &data, int addr, bool loader, bool lores) { // a DOS 3.3 data disk: the picture, and HELLO that shows it
    rfm_s d(143360, 0); std::vector<uint16_t> fr(35, 0xFFFF); fr[0] = fr[1] = fr[2] = 0; fr[17] = 0; int t = 18, s = 15; auto at = [](int t, int s) { return (t * 16 + s) * 256; };
    auto take = [&]() { while (!fr[t]) { t++; if (t > 34) t = 3; s = 15; } while (!(fr[t] >> s & 1)) s--; std::pair<int, int> r(t, s); fr[t] &= ~(1 << s); s = s ? s - 1 : 15; return r; };
    struct F { rfm_s n, d; int type; }; std::vector<F> fs;
    if (loader) {
        rfm_s p; int ad = 0x801; auto line = [&](int no, rfm_s b) { ad += (int)b.size() + 5; p += rfm_addr(ad) + rfm_addr(no) + b + rfm_s(1, 0); }; // Applesoft: HGR / GR, PRINT CHR$(4)"BLOAD ...", POKE the text window off, GET, TEXT
        line(10, lores ? "\x88" : "\x91"); line(20, rfm_s("\xBA\xE7(4)\"BLOAD ") + name + (lores ? ",A$400\"" : ",A$2000\"")); line(30, "\xB9" "49234,0"); line(40, "\xBE" "A$:\x89:\x97"); p += rfm_s(2, 0); fs.push_back({"HELLO", rfm_addr((int)p.size()) + p, 2});
    }
    fs.push_back({name, rfm_addr(addr) + rfm_addr((int)data.size()) + data, 4});
    int dir = at(17, 15); for (int i = 15; i > 1; i--) { d[at(17, i) + 1] = 17; d[at(17, i) + 2] = (char)(i - 1); }
    for (size_t k = 0; k < fs.size(); k++) {
        int need = (int)(fs[k].d.size() + 255) / 256; if (need > 122) return ""; auto l = take(); int e = dir + 11 + (int)k * 35; d[e] = (char)l.first; d[e + 1] = (char)l.second; d[e + 2] = (char)fs[k].type; for (int i = 0; i < 30; i++) d[e + 3 + i] = (char)((i < (int)fs[k].n.size() ? toupper((unsigned char)fs[k].n[i]) : ' ') | 0x80); d[e + 33] = (char)(need + 1);
        for (int i = 0; i < need; i++) { auto q = take(); d[at(l.first, l.second) + 12 + i * 2] = (char)q.first; d[at(l.first, l.second) + 13 + i * 2] = (char)q.second; memcpy(&d[at(q.first, q.second)], &fs[k].d[i * 256], std::min<size_t>(256, fs[k].d.size() - i * 256)); }
    }
    int v = at(17, 0); d[v] = 4; d[v + 1] = 17; d[v + 2] = 15; d[v + 3] = 3; d[v + 6] = (char)254; d[v + 0x27] = 122; d[v + 0x30] = 18; d[v + 0x31] = 1; d[v + 0x34] = 35; d[v + 0x35] = 16; d[v + 0x37] = 1; for (int i = 0; i < 35; i++) { d[v + 0x38 + i * 4] = (char)(fr[i] >> 8); d[v + 0x39 + i * 4] = (char)fr[i]; } return d;
}
static rfm_s rfm_disk_name(const rfm_s &o) { rfm_s n; for (char c : rfm_opt(o, "NAME", "PICTURE")) if (isalnum((unsigned char)c) || c == ' ' || c == '-' || c == '.') n += (char)toupper((unsigned char)c); while (n.size() && (n[0] == ' ' || !isalpha((unsigned char)n[0]))) n.erase(0, 1); return n.empty() ? "PICTURE" : n.substr(0, 16); }

#include "retro_sys.h"
static const int RFM_N = RFM_N1 + RFX_N;
static const rfm_fmt &rfm_at(int i) { return i < RFM_N1 ? RFM_F[i] : RFX_F[i - RFM_N1]; }

// ==== the calls ====
static int rfm_find(const char *id) { for (int i = 0; i < RFM_N; i++) if (!strcmp(rfm_at(i).id, id)) return i; return -1; }
static int32_t rfm_count() { return RFM_N; }
static const char *rfm_info(int32_t i, const char *k) { // ID SYS NAME EXT SIZE OPTS NOTE DISK W H
    static rfm_s s; if (i < 0 || i >= RFM_N) return ""; const rfm_fmt &f = rfm_at(i); rfm_s q = k;
    s = q == "ID" ? f.id : q == "SYS" ? f.sys : q == "NAME" ? f.name : q == "EXT" ? f.ext : q == "SIZE" ? f.size : q == "OPTS" ? f.opts : q == "NOTE" ? f.note : q == "W" ? std::to_string(f.dw) : q == "H" ? std::to_string(f.dh) : q == "NW" ? std::to_string(f.w) : "";
    if (q == "DISK") s = !strncmp(f.id, "C64", 3) && f.w ? ".d64" : !strncmp(f.id, "A2-", 3) ? ".dsk" : i >= RFM_N1 ? rfu_disk(f) : ""; return s.c_str();
}
static int32_t rfm_convert(uintptr_t px, int32_t w, int32_t h, const char *id, const char *opts) { // TRUE when there is a file
    int i = rfm_find(id); rfm.view.clear(); rfm.data.clear(); rfm.err.clear(); rfm.said.clear(); rfm.more.clear(); rfm.clash.clear(); rfm.lost = 0; rfm.f = i; rfm.w = rfm.h = 0; if (i < 0 || w < 1 || h < 1) { rfm.err = "NO SUCH FORMAT"; return 0; }
    const rfm_fmt &f = rfm_at(i); rfm_s o = opts, d; rfm.opts = o; rfm_ok = rfm_opt(o, "MATCH", "OKLAB") != "RGB"; const uint32_t *p = (const uint32_t *)px; rfm_s sys(id);
    if (!f.w) d = rfm_sprites(f, p, w, h, o);
    else {
        std::vector<rfm_c3> src = rfm_source(p, w, h, f, o, rfm_dither_of(o).kind != 0);
        if (i >= RFM_N1) rfx_encode(f, src, o, d);
        else if (sys.compare(0, 2, "A2") == 0) d = rfm_apple2(f, src, o);
        else if (sys.compare(0, 2, "GS") == 0) { d = rfm_iigs(f, src, o); rfm_iigs_show(f, (const uint8_t *)d.data()); }
        else if (sys == "MAC-PAINT") d = rfm_macpaint(f, src, o);
        else { rfm_c64 r = rfm_c64_make(f, src, o, sys == "C64-HBM"); if (sys == "C64-HBM") { int q = r.scr[0]; rfm_s t = "COLORS "; rfm.said = t + std::to_string(q >> 4) + " AND " + std::to_string(q & 15) + " (THE FILE DOES NOT KEEP THEM)"; } rfm_c64_show(f, r); d = rfm_c64_file(f, r); if (f.w == 160) rfm.said = "BACKGROUND " + std::to_string(r.bg); }
        std::vector<uint32_t> a(src.size()), b(rfm.view.size()), l; for (size_t k = 0; k < src.size(); k++) a[k] = rfm_int_of(src[k]); for (size_t k = 0; k < b.size(); k++) b[k] = rfm.view[k] & 0xFFFFFF;
        std::sort(a.begin(), a.end()); a.erase(std::unique(a.begin(), a.end()), a.end()); std::sort(b.begin(), b.end()); b.erase(std::unique(b.begin(), b.end()), b.end()); for (uint32_t c : a) if (!std::binary_search(b.begin(), b.end(), c)) rfm.lost++;
    }
    rfm_s into = rfm_opt(o, "INTO", "FILE");
    if (into == "DISK") {
        if (sys.compare(0, 3, "C64") == 0 && f.w) d = rfm_d64(rfm_disk_name(o), d);
        else if (sys.compare(0, 3, "A2-") == 0) { bool hd = rfm_opt(o, "HEADER", "NONE").compare(0, 3, "DOS") == 0; bool lo = strstr(id, "LGR") != 0; d = rfm_dsk(rfm_disk_name(o), hd ? d.substr(4) : d, lo ? 0x400 : 0x2000, rfm_int(o, "LOADER", 0) != 0 && (sys == "A2-HGR" || sys == "A2-LGR"), lo); }
        if (d.empty()) rfm.err = "IT DOES NOT FIT ON A DISK";
    }
    rfm.data = d; return !d.empty();
}
static int32_t rfm_more() { return (int32_t)rfm.more.size(); }
static const char *rfm_more_ext(int32_t i) { return i < 0 || i >= rfm_more() ? "" : rfm.more[i].first.c_str(); }
static double rfm_more_size(int32_t i) { return i < 0 || i >= rfm_more() ? 0 : (double)rfm.more[i].second.size(); }
static void rfm_more_data(int32_t i, void *p) { if (i >= 0 && i < rfm_more()) memcpy(p, rfm.more[i].second.data(), rfm.more[i].second.size()); }
static void rfm_beside(const char *stem) { rfm.side = stem; }
static int32_t rfm_w() { return rfm.w; }
static int32_t rfm_h() { return rfm.h; }
static void rfm_preview(uintptr_t px) { memcpy((void *)px, rfm.view.data(), rfm.view.size() * 4); }
static double rfm_size() { return (double)rfm.data.size(); }
static void rfm_data(void *p) { memcpy(p, rfm.data.data(), rfm.data.size()); }
static int32_t rfm_clashes() { return (int32_t)rfm.clash.size(); }
static int32_t rfm_lost() { return rfm.lost; }
static const char *rfm_said() { return rfm.said.c_str(); }
static const char *rfm_error() { return rfm.err.c_str(); }
static void rfm_clash_box(int32_t i, int32_t *x, int32_t *y, int32_t *w, int32_t *h) { if (i < 0 || i >= (int)rfm.clash.size()) { *x = *y = *w = *h = 0; return; } rfm_box b = rfm.clash[i]; *x = b.x; *y = b.y; *w = b.w; *h = b.h; }

// A file's bytes -> rfm_preview (rfm_w x rfm_h). ext: ".koa". FALSE: it is none of these.
static int32_t rfm_decode(const char *bytes, int32_t n, const char *ext) {
    rfm_s d(bytes, n), e, id; for (const char *p = ext; *p; p++) e += (char)tolower((unsigned char)*p); rfm.err.clear(); rfm.clash.clear(); rfm.said.clear(); rfm.f = -1; rfm.bg = -1;
    auto load = [&](int a) { return n > 2 && ((uint8_t)d[0] | (uint8_t)d[1] << 8) == a; }; auto is = [&](const char *l) { rfm_s t = rfm_s(" ") + l + " "; return t.find(" " + e + " ") != rfm_s::npos; };
    if (is(".hgr .dhgr .dhr .a2fc .lgr .dlgr .hbin") && n > 4) { int len = (uint8_t)d[2] | (uint8_t)d[3] << 8; if (len == n - 4 && (len == 8192 || len == 8184 || len == 16384 || len == 1024 || len == 2048)) { d.erase(0, 4); n = len; } }
    id = rfx_which(d, e);
    if (!id.empty()) { rfm.f = rfm_find(id.c_str()); if (rfx_decode(rfm_at(rfm.f), d)) return 1; rfm.f = -1; return 0; }
    if (is(".hgr .hbin") && (n == 8192 || n == 8184)) id = "A2-HGR"; else if (is(".dhgr .dhr .a2fc") && n == 16384) id = "A2-DHGR"; else if (is(".lgr") && n == 1024) id = "A2-LGR"; else if (is(".dlgr") && n == 2048) id = "A2-DLGR";
    else if (is(".shr .sh .pic") && n == 32768) id = "GS-SHR"; else if (is(".3200 .sh3 .shr") && n == 38400) id = "GS-3200"; else if (is(".mac .pntg .pnt .macp") && n > 512) id = "MAC-PAINT"; else if (is(".shr") && n > 200 && n < 38400) { rfm_s u = rfm_unpackbytes(d, 40000); if (u.size() != 32768) return 0; d = u; n = 32768; id = "GS-SHR"; }
    else if (is(".koa .kla .koala") && n == 10003) id = "C64-KOALA"; else if (is(".gg") && load(0x6000)) id = "C64-KOALA-GG"; else if (n == 10018 && (is(".ocp .mpi .mpic") || (is(".koala .koa .kla .aas .art") && load(0x2000)))) id = "C64-OCP"; else if (is(".ami") && load(0x4000)) id = "C64-AMICA";
    else if (is(".art .aas") && (n == 9009 || (n == 9002 && load(0x2000)))) id = "C64-ART"; else if (is(".dd .ddp") && n == 9218) id = "C64-DOODLE"; else if (is(".hbm .hpi .fgs") && n == 8002) id = "C64-HBM"; else if (is(".prg") && n == 16145 && !d.compare(2 + RFM_VIEW_END - 8, 7, "DRAWPIC")) id = d[2 + RFM_VIEW_END - 1] ? "C64-MC-PRG" : "C64-HI-PRG"; else return 0;
    int i = rfm_find(id.c_str()); const rfm_fmt &f = rfm_at(i); const uint8_t *p = (const uint8_t *)d.data(); rfm.f = i;
    if (id == "A2-HGR") { d.resize(8192, 0); rfm_hgr_show(f, (const uint8_t *)d.data()); return 1; }
    if (id == "A2-DHGR") { rfm_dhgr_show(f, p); return 1; }
    if (id == "A2-LGR" || id == "A2-DLGR") { rfm_lgr_show(f, p); return 1; }
    if (id[0] == 'G') { rfm_iigs_show(f, p); return 1; }
    if (id == "MAC-PAINT") { if (rfm_macpaint_show(f, d)) return 1; rfm.f = -1; return 0; }
    rfm_c64 r; memset(&r, 0, sizeof r); rfm_s u; if (id == "C64-KOALA-GG") u = rfm_unrle(d, 2, 0xFE, false, 10001); else if (id == "C64-AMICA") u = rfm_unrle(d, 2, 0xC2, true, 10257); else u = d.substr(2);
    if (id == "C64-HBM") { memcpy(r.bmp, u.data(), 8000); memset(r.scr, 0x10, 1000); rfm_c64_show(f, r); return 1; }
    if (id == "C64-ART") { memcpy(r.bmp, u.data(), 8000); memcpy(r.scr, u.data() + 8000, 1000); rfm_c64_show(f, r); return 1; }
    if (id == "C64-DOODLE") { memcpy(r.scr, u.data(), 1000); memcpy(r.bmp, u.data() + 1024, 8000); rfm_c64_show(f, r); return 1; }
    size_t c = 0; if (f.sys[5] == 'M') { if (id == "C64-OCP") { r.bg = u[9001] & 15; c = 9016; } else if (id == "C64-MC-PRG") { r.bg = u[RFM_VIEW_END] & 15; u.erase(0, 0x2000 - 0x0801); c = 9000; } else { if (u.size() < 10001) return 0; r.bg = u[10000] & 15; c = 9000; } memcpy(r.col, u.data() + c, 1000); rfm.bg = r.bg; } else u.erase(0, 0x2000 - 0x0801);
    memcpy(r.bmp, u.data(), 8000); memcpy(r.scr, u.data() + 8000, 1000); rfm_c64_show(f, r); return 1;
}
static int32_t rfm_knows(const char *ext) { rfm_s e = " "; for (const char *p = ext; *p; p++) e += (char)tolower((unsigned char)*p); return e.size() > 2 && (" .hgr .dhgr .dhr .a2fc .lgr .dlgr .hbin .shr .sh .pic .3200 .sh3 .mac .pntg .pnt .macp .koa .kla .koala .gg .ocp .mpi .mpic .ami .art .aas .dd .ddp .hbm .hpi .fgs .prg " + rfm_s(RFX_EXTS) + " ").find(e + " ") != rfm_s::npos; } // may a file named so be one of these
static int32_t rfm_decoded_bg() { return rfm.f < 0 ? -1 : rfm.bg; }
static const char *rfm_decoded() { return rfm.f < 0 ? "" : rfm_at(rfm.f).id; }
