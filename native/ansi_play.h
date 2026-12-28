// ansi_play.h - an ANSI file as a terminal shows it while it comes in (TOOLS/MODEM): the screen after
// any number of its bytes. Going forward goes on from where it was; going back starts again. The rules
// are INPUT/ANS-PARSE.BM's (which makes the page of a file), after kaleidotron's: one tall page, a full
// row wraps with the next character or cursor code, save / restore, erase line, clear screen, 256 and
// 24-bit colours. DEV/vector/unit.cpp tests it.
#ifndef DRAW_ANSI_PLAY_H
#define DRAW_ANSI_PLAY_H
#include <algorithm>
#include <cstdint>
#include <cstring>
#include <string>
#include <vector>

namespace apl {
struct Cell { unsigned char ch; uint32_t fg, bg; int when; }; // when: how many characters had come before it
struct Look { int fg, bg; bool bold, blink, rev, fgSet, bgSet; uint32_t fgRGB, bgRGB; };
enum { MAX_ROWS = 10000, FAR_OFF = 8191 };
struct Play {
    std::string t; int wrap = 80, rowsAll = 0; bool ice = true; uint32_t pal[16] = {0};
    std::string font; int gw = 8, gh = 16, cw = 8;
    size_t at = 0; bool over = false; int x = 0, y = 0, sx = 0, sy = 0, low = 0; Look k; bool lines = false; int full = 0, ends = 0, runs = 0; // see run(), apl_lines
    int inks = 0, late = 0, since = 0, screens = 0, waits = 0, wait = 0; std::vector<Cell> cell; // low: the furthest row since the last clear
    Cell blank() const { Cell c = {32, pal[7], pal[0], 0}; return c; }
    void plain() { Look z = {7, 0, false, false, false, false, false, 0, 0}; k = z; }
    void fresh() { at = 0; over = false; x = y = sx = sy = low = full = ends = runs = 0; inks = late = since = screens = waits = wait = 0; plain(); cell.clear(); }
};
inline Play &play() { static Play p; return p; }

inline uint32_t color256(const Play &p, int n) {
    n &= 255; if (n < 16) return p.pal[n];
    if (n > 231) { uint32_t v = 8 + (n - 232) * 10; return 0xFF000000u | v << 16 | v << 8 | v; }
    static const int lv[6] = {0, 95, 135, 175, 215, 255}; n -= 16;
    return 0xFF000000u | (uint32_t)lv[n / 36] << 16 | (uint32_t)lv[n / 6 % 6] << 8 | (uint32_t)lv[n % 6];
}
inline uint32_t rgb(const std::vector<int> &v, size_t i) { return 0xFF000000u | (uint32_t)std::min(255, v[i]) << 16 | (uint32_t)std::min(255, v[i + 1]) << 8 | (uint32_t)std::min(255, v[i + 2]); }

inline void sgr(Play &p, const std::vector<int> &v) {
    Look &k = p.k;
    for (size_t i = 0; i < v.size(); i++) {
        int n = v[i];
        if (n == 0) p.plain();
        else if (n == 1) k.bold = true; else if (n == 5 || n == 6) k.blink = true; else if (n == 7) k.rev = true;
        else if (n == 21 || n == 22) k.bold = false; else if (n == 25) k.blink = false; else if (n == 27) k.rev = false;
        else if (n >= 30 && n < 38) { k.fg = n - 30; k.fgSet = false; } else if (n == 39) { k.fg = 7; k.fgSet = false; }
        else if (n >= 40 && n < 48) { k.bg = n - 40; k.bgSet = false; } else if (n == 49) { k.bg = 0; k.bgSet = false; }
        else if (n >= 90 && n < 98) { k.fg = n - 82; k.fgSet = false; } else if (n >= 100 && n < 108) { k.bg = n - 92; k.bgSet = false; }
        else if ((n == 38 || n == 48) && i + 1 < v.size()) {
            uint32_t c = 0; bool ok = false;
            if (v[i + 1] == 5) { if (i + 2 < v.size()) { c = color256(p, v[i + 2]); ok = true; } i += 2; }
            else if (v[i + 1] == 2) { if (i + 4 < v.size()) { c = rgb(v, i + 2); ok = true; } i += 4; }
            if (ok && n == 38) { k.fgRGB = c; k.fgSet = true; } else if (ok) { k.bgRGB = c; k.bgSet = true; }
        }
    }
}

inline void wrap(Play &p) { while (p.x >= p.wrap) { p.x -= p.wrap; p.y++; } }

inline void put(Play &p, unsigned char ch) {
    wrap(p); if (p.y >= MAX_ROWS) { p.over = true; return; }
    size_t need = (size_t)(p.y + 1) * p.wrap; if (p.cell.size() < need) p.cell.resize(need, p.blank());
    uint32_t f = p.k.fgSet ? p.k.fgRGB : p.pal[(p.k.fg | (p.k.bold ? 8 : 0)) & 15], b = p.k.bgSet ? p.k.bgRGB : p.pal[(p.k.bg | (p.ice && p.k.blink ? 8 : 0)) & 15];
    if (p.k.rev) std::swap(f, b);
    Cell c = {ch, f, b, ++p.inks}, &o = p.cell[(size_t)p.y * p.wrap + p.x++];
    if (o.when && p.inks - o.when > p.wrap * 3 && (o.ch != ch || o.fg != f || o.bg != b)) p.late++;
    p.since++; p.wait = 0; o = c;
}

inline void csi(Play &p, char c, const std::vector<int> &v) {
    int n = std::max(1, v[0]);
    if (c == 's' || c == 'u') p.waits = std::max(p.waits, ++p.wait);
    switch (c) {
        case 'm': sgr(p, v); break;
        case 't': if (v.size() > 3 && v[0] == 0) { p.k.bgRGB = rgb(v, 1); p.k.bgSet = true; } else if (v.size() > 3 && v[0] == 1) { p.k.fgRGB = rgb(v, 1); p.k.fgSet = true; } break;
        case 'A': p.y = std::max(0, p.y - n); break;
        case 'B': p.y = std::min<int>(FAR_OFF, p.y + n); break;
        case 'C': p.x = std::min<int>(FAR_OFF, p.x + n); break;
        case 'D': p.x = std::max(0, p.x - n); break;
        case 'G': p.x = std::min<int>(FAR_OFF, n - 1); break;
        case 'd': p.y = std::min<int>(FAR_OFF, n - 1); break;
        case 'H': case 'f': p.y = std::min<int>(FAR_OFF, n - 1); p.x = v.size() > 1 ? std::min<int>(FAR_OFF, std::max(1, v[1]) - 1) : 0; break;
        case 's': p.sx = p.x; p.sy = p.y; break;
        case 'u': p.x = p.sx; p.y = p.sy; break;
        case 'K': {
            size_t r = (size_t)p.y * p.wrap; if (p.cell.size() < r + p.wrap) break;
            int a = v[0] == 0 ? p.x : 0, b = v[0] == 1 ? std::min(p.x + 1, p.wrap) : p.wrap; if (v[0] > 2) break;
            std::fill(p.cell.begin() + r + a, p.cell.begin() + r + b, p.blank()); break; }
        case 'J': if (v[0] == 2) { if (p.since >= 80) p.screens++; p.since = 0; p.cell.clear(); p.x = p.y = p.low = 0; } break;
    }
}

// The screen with the first `limit` bytes in; a code cut by it is not there yet.
inline void run(Play &p, size_t limit) {
    limit = std::min(limit, p.t.size()); if (limit < p.at) p.fresh();
    while (p.at < limit && !p.over) {
        unsigned char b = (unsigned char)p.t[p.at]; size_t q = p.at + 1;
        // a full row wraps with whatever comes next but its line end - a colour too: then the line end
        // is a blank row. (Of 960 files 46 come out different without it, each with too few rows: SAUCE.)
        // But a tool of today ends every row with a colour and a line end, full or not (`lines`).
        bool color = false; if (b == 27 && p.x >= p.wrap && q < limit && p.t[q] == '[') { size_t e = q + 1; while (e < p.t.size() && !(p.t[e] >= 64 && p.t[e] < 127)) e++; color = e < p.t.size() && p.t[e] == 'm'; }
        if (p.x >= p.wrap) { if (b == 13 || b == 10) p.ends += p.full; else if (color) p.full = 1; else p.runs++; } else if (p.full) { if (b == 13 || b == 10) { p.ends++; p.full = 0; } else if (b != 27) { p.runs++; p.full = 0; } }
        if (b != 13 && b != 10 && !(color && p.lines)) wrap(p);
        if (b == 27) {
            if (q >= limit && q < p.t.size()) return;
            char c = q < limit ? p.t[q] : 0;
            if (c == '[') {
                std::vector<int> v(1, 0);
                for (q++; q < limit && !(p.t[q] >= 64 && p.t[q] < 127); q++) { char d = p.t[q]; if (d == ';') { if (v.size() < 32) v.push_back(0); } else if (d >= '0' && d <= '9') v.back() = std::min(32767, v.back() * 10 + d - '0'); }
                if (q >= limit) return;
                csi(p, p.t[q], v); q++;
            } else if (c == '7') { p.sx = p.x; p.sy = p.y; q++; } else if (c == '8') { p.x = p.sx; p.y = p.sy; q++; }
        } else if (b == 10) { p.y = std::min<int>(FAR_OFF, p.y + 1); p.x = 0; } else if (b == 13) p.x = 0;
        else if (b == 9) { if (p.x < FAR_OFF - 7) p.x = (p.x / 8 + 1) * 8; }
        else if (b == 26) { p.over = true; }
        else put(p, b);
        p.at = q; p.low = std::max(p.low, std::min<int>(p.y, MAX_ROWS - 1));
        p.rowsAll = std::max(p.rowsAll, p.low + 1);
    }
}
} // namespace apl

// Whether every full row that has a colour after it has its line end then too, and none goes on: the
// line ends are the rows' own, not blank rows.
inline int32_t apl_lines(const char *t, int32_t len, int32_t wrap) {
    apl::Play p; p.t.assign(t, len); p.wrap = std::max(1, wrap); p.fresh(); apl::run(p, p.t.size()); return p.ends > 1 && !p.runs;
}
// Takes a file (SAUCE off): wrap columns, blink as a bright background, its 16 colours in the order of
// ESC[30m ..., 4 bytes each. The most rows it ever has.
inline int32_t apl_load(const char *t, int32_t len, int32_t wrap, int32_t ice, const char *pal) {
    apl::Play &p = apl::play(); p.t.assign(t, len); p.wrap = std::max(1, wrap); p.ice = ice != 0; p.rowsAll = 1;
    memcpy(p.pal, pal, 64); for (uint32_t &c : p.pal) c |= 0xFF000000u;
    p.lines = apl_lines(t, len, wrap); p.fresh(); apl::run(p, p.t.size()); return p.rowsAll;
}
// The letters: 256 of gw x gh, a byte a dot; cw 9 = the VGA's ninth column.
inline void apl_font(const char *bits, int32_t gw, int32_t gh, int32_t cw) { apl::Play &p = apl::play(); p.font.assign(bits, (size_t)256 * gw * gh); p.gw = gw; p.gh = gh; p.cw = cw; }
// Whether a file moves: it clears a screen it had drawn and goes on, writes over what it drew long
// before, or waits (a run of cursor saves is a pause on a modem). Art that only builds its lines with
// the cursor writes over a character right after it, if at all.
inline int32_t apl_moves(const char *t, int32_t len, int32_t wrap) {
    apl::Play p; p.t.assign(t, len); p.wrap = std::max(1, wrap); for (int i = 0; i < 16; i++) p.pal[i] = i; p.lines = apl_lines(t, len, wrap); p.fresh(); apl::run(p, p.t.size());
    return (p.screens && p.since >= 20) || p.late >= 160 || p.waits >= 60;
}
inline void apl_free() { apl::play() = apl::Play(); }
// After `byte` bytes: 0 the cursor's column, 1 its row, 2 the furthest row since the last clear.
inline int32_t apl_n(int32_t byte, int32_t what) { apl::Play &p = apl::play(); apl::run(p, std::max(0, byte)); return what == 0 ? std::min(p.x, p.wrap - 1) : what == 1 ? p.y : p.low; }
// `rows` rows from row `top` as they look then, onto dst, w pixels wide.
inline void apl_draw(int32_t byte, uintptr_t dst, int32_t w, int32_t top, int32_t rows) {
    apl::Play &p = apl::play(); apl::run(p, std::max(0, byte)); uint32_t *d = (uint32_t *)dst; if (p.font.empty()) return;
    std::fill(d, d + (size_t)w * rows * p.gh, p.pal[0]);
    for (int r = 0; r < rows; r++) for (int c = 0; c < p.wrap && (c + 1) * p.cw <= w; c++) {
        size_t i = (size_t)(top + r) * p.wrap + c; if (i >= p.cell.size()) return;
        const apl::Cell &z = p.cell[i]; const char *g = p.font.data() + (size_t)z.ch * p.gw * p.gh; bool join = z.ch >= 192 && z.ch < 224;
        for (int y = 0; y < p.gh; y++, g += p.gw) { uint32_t *o = d + ((size_t)r * p.gh + y) * w + (size_t)c * p.cw; for (int x = 0; x < p.cw; x++) o[x] = (x < p.gw ? g[x] : join && g[p.gw - 1]) ? z.fg : z.bg; }
    }
}
#endif
