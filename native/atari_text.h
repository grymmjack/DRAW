#pragma once
// Atari text art for TEXTMODE layers (TOOLS/TEXTMODE-ATARI): the VT-52 of the ST's TOS and the ATASCII of the
// 8-bit machines' screen editor, read onto cells and written from them. Written from the published
// descriptions (TOS reference, Wikipedia's ATASCII page, SyncTERM's manual); PLANS/ATARI-TEXT.md.
// A cell is TEXTMODE's 4 bytes: character, FG, BG, flags (1 = clear BG, 2 = empty). A VT-52 cell's character is
// CP437 (the ST's is looked up on the way in and out), its colors are the ST's registers. An ATASCII cell's
// character is the byte itself (128 and up: inverse), FG 1 on BG 0.
// Pure: DEV/vector/unit.cpp tests it.
#include <algorithm>
#include <cmath>
#include <set>
#include <stdint.h>
#include <string.h>
#include <string>
#include <vector>

namespace atx {
enum { CLEAR = 1, EMPTY = 2 };
struct Cell { unsigned char ch, fg, bg, fl; };
inline bool same(const Cell &a, const Cell &b) { return a.ch == b.ch && a.fg == b.fg && a.bg == b.bg; }
typedef std::vector<Cell> Grid;
struct Page { int cols = 40, rows = 0; Grid g; };
struct Read { Page page; std::vector<Page> frames; int colors = 16; bool ok = false; };
inline Read &rd() { static Read r; return r; }
inline std::string &made() { static std::string s; return s; }
inline int &lost() { static int n = 0; return n; }

// ------------------------------------------------------------------ the ST's characters

// Code 176 - 255 of the ST as CP437; 0 = CP437 has none (the nearest letter is in nearby()).
inline int st_in(int c) {
    static const unsigned char hi[80] = {
        0, 0, 0, 237, 0, 0, 0, 0, 0, 0, '\'', 197, 0, 0, 0, 0,             // B0: a~ o~ O/ o/ oe OE A` A~ O~ " ' + par (c) (r) tm
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 21, '^', 236, // ij IJ, Hebrew, section, and, infinity
        224, 225, 226, 227, 228, 229, 230, 231, 232, 233, 234, 235, 0, 237, 238, 239,
        240, 241, 242, 243, 244, 245, 246, 247, 248, 249, 250, 251, 252, 253, 254, 0};
    if (c < 32 || c == 127) return 0;
    if (c == 158) return 225;                                              // (sharp s; 225 is the ST's beta)
    return c < 176 ? c : hi[c - 176];
}
// A CP437 code as the ST's; 0 = the ST has no such character.
inline int st_out(int c) {
    static int t[256]; static bool made_ = false;
    if (!made_) { for (int i = 255; i >= 32; i--) { int p = st_in(i); if (p) t[p] = i; } for (int i = 32; i < 127; i++) t[i] = i; t[0] = t[255] = 32; t[20] = 188; t[158] = 0; made_ = true; }
    return t[c & 255];
}
// The letter that stands for an ST character CP437 does not have.
inline int nearby(int c) {
    if (c >= 176 && c < 194) { static const char n[19] = "aoOooOAAO\"\'+PCRTyY"; return n[c - 176]; }
    return c == 236 ? 'o' : c == 255 ? '-' : '?';
}

// The cell as the ST can show it: its character set has no blocks, no shades and no line drawing, so a full
// block is a space on that color, a shade the nearer of its two, lines are - | +. kept: nothing was lost.
inline Cell st_legal(Cell c, int colors, bool *kept = nullptr) {
    bool k = true; int m = colors - 1;
    if (c.fl & EMPTY) { if (kept) *kept = true; return c; }
    c.fg = (unsigned char)(c.fg & m); c.bg = (unsigned char)(c.bg & m);
    if (c.fl & CLEAR) { if (c.ch == 219 || c.ch == 178 || c.ch == 177) { c.bg = c.fg; c.ch = 32; c.fl = 0; } }
    if (c.ch == 0 || c.ch == 255) c.ch = 32;
    else if (c.ch == 219 || c.ch == 178 || c.ch == 177) { k = c.ch == 219; c.bg = c.fg; c.ch = 32; }
    else if (c.ch == 176) { c.ch = 32; k = false; }
    else if (c.ch >= 220 && c.ch <= 223) { c.bg = (c.ch == 220 || c.ch == 222) ? c.fg : c.bg; c.ch = 32; k = false; } // (a half: one color)
    else if (c.ch >= 179 && c.ch <= 218) { c.ch = (unsigned char)(c.ch == 196 ? '-' : c.ch == 205 ? '=' : c.ch == 179 || c.ch == 186 ? '|' : '+'); k = false; }
    else if (!st_out(c.ch)) {
        static const char low[33] = " ooooooooooomfn*><|!PS-|^v><L-^v";
        c.ch = (unsigned char)(c.ch < 32 ? low[c.ch] : c.ch == 127 ? '^' : c.ch == 158 ? 'P' : '?'); k = false;
    }
    if (kept) *kept = k;
    return c;
}

// ------------------------------------------------------------------ reading VT-52

inline std::string body(const char *t, size_t n) { // without a SAUCE record (and the 26 before it)
    std::string s(t, n);
    if (s.size() >= 128 && s.compare(s.size() - 128, 5, "SAUCE") == 0) {
        int notes = (unsigned char)s[s.size() - 24]; size_t cut = s.size() - 128, c = notes ? 5 + (size_t)notes * 64 : 0;
        if (c && cut >= c && s.compare(cut - c, 5, "COMNT") == 0) cut -= c;
        s.resize(cut); if (!s.empty() && s.back() == 26) s.pop_back();
    }
    return s;
}

// Is it VT-52? Its color, cursor and clear codes, and no ANSI, no IGS, no ATASCII.
inline int vt_is(const std::string &s) {
    int sure = 0, maybe = 0;
    for (size_t i = 0; i + 1 < s.size(); i++) {
        if (s[i] == 'G' && s[i + 1] == '#') return 0;
        if (s[i] != 27) continue;
        int c = (unsigned char)s[i + 1];
        if (c == '[' || c == ']' || c == '(' || c == 'P' || c == '_') return 0;
        if (c == 'Y' && i + 3 < s.size() && (unsigned char)s[i + 2] >= 32 && (unsigned char)s[i + 2] < 64 && (unsigned char)s[i + 3] >= 32) sure++, i += 3;
        else if ((c == 'b' || c == 'c') && i + 2 < s.size()) sure++, i += 2;
        else if (c && strchr("EHJKpqefvwjklod", c)) maybe++, i++;
    }
    return sure * 2 + maybe;
}

struct Term { // a page that grows: the screen is its last `high` lines
    int cols, high, top = 0, cx = 0, cy = 0, fg, bg, sx = 0, sy = 0; bool rev = false, wrap = false, saved = false; Grid g;
    Cell fill;
    Term(int c, int h, int f, int b) : cols(c), high(h), fg(f), bg(b) { fill = Cell{32, (unsigned char)f, (unsigned char)b, 0}; g.assign((size_t)c * h, fill); }
    Cell &at(int x, int y) { return g[(size_t)(top + y) * cols + x]; }
    Cell blank() const { return Cell{32, (unsigned char)fg, (unsigned char)bg, 0}; }
    void wipe(int x0, int y0, int x1, int y1) { for (int y = y0; y <= y1; y++) for (int x = x0; x <= x1; x++) at(x, y) = blank(); }
    void down() { if (cy < high - 1) cy++; else if (g.size() < (size_t)cols * 4000) { top++; g.insert(g.end(), cols, blank()); } else { g.erase(g.begin(), g.begin() + cols); g.insert(g.end(), cols, blank()); } }
    void gap(int y) { for (int r = high - 1; r > y; r--) for (int x = 0; x < cols; x++) at(x, r) = at(x, r - 1); wipe(0, y, cols - 1, y); }
    void drop(int y) { for (int r = y; r < high - 1; r++) for (int x = 0; x < cols; x++) at(x, r) = at(x, r + 1); wipe(0, high - 1, cols - 1, high - 1); }
    int used() const { int n = 0; for (const Cell &c : g) n += c.ch != 32 || c.bg != fill.bg; return n; }
};
inline Page page_of(const Term &t) {
    Page p; p.cols = t.cols; p.g = t.g; int rows = (int)(t.g.size() / t.cols);
    while (rows > t.high) { bool any = false; for (int x = 0; x < t.cols && !any; x++) { const Cell &c = t.g[(size_t)(rows - 1) * t.cols + x]; any = c.ch != 32 || c.bg != t.fill.bg; } if (any) break; rows--; }
    p.rows = rows; p.g.resize((size_t)rows * t.cols); return p;
}

// The file's columns (40 or 80) and colors (16 or 4): 40 unless something stands past them.
inline int vt_cols(const std::string &s) {
    int x = 0, dist = 0;
    for (size_t i = 0; i < s.size(); i++) {
        int c = (unsigned char)s[i];
        if (c == 27 && i + 1 < s.size()) {
            int e = s[++i]; if (e == 'Y' && i + 2 < s.size()) { x = (unsigned char)s[i + 2] - 32; i += 2; dist = std::max(dist, x + 1); } else if (e == 'b' || e == 'c') i++; else if (e == 'E' || e == 'H' || e == 'l') x = 0; else if (e == 'C') x++; else if (e == 'D' && x) x--;
        } else if (c == 13) x = 0; else if (c == 9) x = (x / 8 + 1) * 8; else if (c == 8) x -= x > 0; else if (c >= 32) x++;
        dist = std::max(dist, x);
    }
    return dist > 40 ? 80 : 40;
}

inline void keep_frame(Read &r, const Term &t) {
    if (r.frames.size() >= 2000) return;
    Page p = page_of(t); if (r.frames.empty() ? t.used() == 0 : r.frames.back().cols == p.cols && r.frames.back().rows == p.rows && std::equal(p.g.begin(), p.g.end(), r.frames.back().g.begin(), same)) return;
    r.frames.push_back(p);
}

// cols 0: as the file needs. colors 0: 16 on 40 columns, 4 on 80.
inline bool vt_read(const std::string &s, int cols, int colors) {
    Read &r = rd(); r = Read(); if (!cols) cols = vt_cols(s); if (!colors) colors = cols == 40 ? 16 : 4; r.colors = colors;
    int m = colors - 1; Term t(cols, 25, m, 0); bool crs = s.find('\r') != std::string::npos, drew = false; Page most; int mostUsed = 0;
    auto cleared = [&]() { int u = t.used(); if (u > mostUsed) { mostUsed = u; most = page_of(t); } if (drew) keep_frame(r, t); drew = false; };
    for (size_t i = 0; i < s.size(); i++) {
        int c = (unsigned char)s[i], C = cols - 1, R = t.high - 1;
        if (c == 27) {
            if (i + 1 >= s.size()) break;
            c = (unsigned char)s[++i];
            switch (c) {
                case 'A': t.cy = std::max(0, t.cy - 1); break; case 'B': t.cy = std::min(R, t.cy + 1); break;
                case 'C': t.cx = std::min(C, t.cx + 1); break; case 'D': t.cx = std::max(0, t.cx - 1); break;
                case 'E': cleared(); t.g.assign((size_t)cols * t.high, t.blank()); t.top = 0; t.fill = t.blank(); t.cx = t.cy = 0; break;
                case 'H': if (t.cx || t.cy) cleared(); t.cx = t.cy = 0; break;
                case 'I': if (t.cy) t.cy--; else t.gap(0); break;
                case 'J': if (!t.cx && !t.cy) { cleared(); t.fill = t.blank(); } t.wipe(t.cx, t.cy, C, t.cy); if (t.cy < R) t.wipe(0, t.cy + 1, C, R); break;
                case 'K': t.wipe(t.cx, t.cy, C, t.cy); break;
                case 'L': t.gap(t.cy); t.cx = 0; break; case 'M': t.drop(t.cy); t.cx = 0; break;
                case 'd': if (t.cy) t.wipe(0, 0, C, t.cy - 1); t.wipe(0, t.cy, t.cx, t.cy); break;
                case 'l': t.wipe(0, t.cy, C, t.cy); t.cx = 0; break; case 'o': t.wipe(0, t.cy, t.cx, t.cy); break;
                case 'j': t.sx = t.cx; t.sy = t.cy; t.saved = true; break;
                case 'k': if (t.saved) { t.cx = t.sx; t.cy = t.sy; } break;
                case 'p': if (!t.rev) { t.rev = true; std::swap(t.fg, t.bg); } break;
                case 'q': if (t.rev) { t.rev = false; std::swap(t.fg, t.bg); } break;
                case 'v': t.wrap = true; break; case 'w': t.wrap = false; break;
                case 'Y': if (i + 2 < s.size()) { int y = (unsigned char)s[i + 1] - 32, x = (unsigned char)s[i + 2] - 32; i += 2; t.cy = std::min(R, std::max(0, y)); t.cx = std::min(C, std::max(0, x)); } break;
                case 'b': case 'c': if (i + 1 < s.size()) { int k = (unsigned char)s[++i] & m; if ((c == 'b') != t.rev) t.fg = k; else t.bg = k; } break;
            }
            continue;
        }
        if (c == 13) { t.cx = 0; continue; }
        if (c == 10 || c == 11 || c == 12) { t.down(); if (!crs) t.cx = 0; continue; } // (no CR in the whole file: a line end of today)
        if (c == 8) { t.cx = std::max(0, t.cx - 1); continue; }
        if (c == 9) { t.cx = std::min(C, (t.cx / 8 + 1) * 8); continue; }
        if (c < 32) continue;
        int p = st_in(c); if (!p) { p = nearby(c); lost()++; }
        t.at(t.cx, t.cy) = Cell{(unsigned char)p, (unsigned char)t.fg, (unsigned char)t.bg, 0}; drew = true; r.ok = true;
        if (t.cx < C) t.cx++; else if (t.wrap) { t.cx = 0; t.down(); }
    }
    if (drew) keep_frame(r, t);
    r.page = page_of(t); if (t.used() * 10 < mostUsed) r.page = most; // (a show that ends with an empty screen)
    return r.ok;
}

// ------------------------------------------------------------------ writing VT-52

struct Pen { int x = 0, y = 0, fg = -1, bg = -1; };
inline void vt_color(std::string &o, Pen &p, int fg, int bg) {
    if (bg >= 0 && bg != p.bg) { o += "\33c"; o += (char)('0' + bg); p.bg = bg; }
    if (fg >= 0 && fg != p.fg) { o += "\33b"; o += (char)('0' + fg); p.fg = fg; }
}
// One line from column x on, over `was` (what the screen shows there now).
inline void vt_line(std::string &o, Pen &p, const Cell *c, const Cell *was, int cols, int y, bool jump) {
    auto shows = [](const Cell &a, const Cell &b) { return a.ch == b.ch && a.bg == b.bg && (a.ch == 32 || a.fg == b.fg); };
    int end = cols; while (end && shows(c[end - 1], was[end - 1])) end--;
    for (int x = 0; x < end;) {
        int n = x; while (n < end && shows(c[n], was[n])) n++;
        if (n > x) { // (unchanged: over it with its own spaces, the cursor right, or an address)
            bool sp = p.y == y && p.x == x && n - x <= 4; for (int k = x; sp && k < n; k++) sp = c[k].ch == 32 && c[k].bg == p.bg;
            if (sp) o.append(n - x, ' '), p.x = n; else if (p.y == y && p.x == x && (n - x == 1 || !jump)) { for (int k = x; k < n; k++) o += "\33C"; p.x = n; }
            x = n; continue;
        }
        if (p.y != y || p.x != x) { o += "\33Y"; o += (char)(32 + y); o += (char)(32 + x); p.y = y; p.x = x; }
        int e = x; while (e < cols && c[e].ch == 32 && c[e].bg == c[x].bg) e++;
        if (e == cols && e - x > 2) { vt_color(o, p, -1, c[x].bg); o += "\33K"; return; }
        vt_color(o, p, c[x].ch == 32 ? -1 : c[x].fg, c[x].bg); o += (char)st_out(c[x].ch); x++; p.x = std::min(x, cols - 1);
        if (x == cols) p.x = -1; // (wrap is off: the cursor stays on the last column)
    }
}
inline Grid vt_clean(const Cell *c, int n, int colors) { Grid g(c, c + n); for (Cell &k : g) { bool kept; k = st_legal(k, colors, &kept); lost() += !kept; if (k.fl & (EMPTY | CLEAR)) { if (k.fl & EMPTY) k.ch = 32, k.fg = (unsigned char)(colors - 1); k.bg = 0; k.fl = 0; } } return g; }
inline int most_bg(const Grid &g) { int n[16] = {0}; for (const Cell &c : g) n[c.bg & 15] += c.ch == 32; return (int)(std::max_element(n, n + 16) - n); }

// A page: the screen cleared to its commonest color, then what stands on it. More than 25 lines scroll by.
inline std::string vt_write(const Cell *cells, int cols, int rows, int colors) {
    lost() = 0; Grid g = vt_clean(cells, cols * rows, colors); int main = most_bg(g); std::string o; Pen p;
    o = "\33q\33w"; vt_color(o, p, -1, main); o += "\33E"; // (the usual start of a screen: no reverse, no wrap)
    Grid was(cols, Cell{32, 0, (unsigned char)main, 0}); int last = rows; bool tall = rows > 25;
    auto plain = [&](int y) { for (int x = 0; x < cols; x++) if (g[(size_t)y * cols + x].ch != 32 || g[(size_t)y * cols + x].bg != main) return false; return true; };
    if (!tall) while (last && plain(last - 1)) last--;
    for (int y = 0; y < last; y++) {
        if (!tall && plain(y)) continue;
        if (y && (p.y != y || p.x)) {
            if (y - p.y <= 2 || tall || y > 23) { while (p.y < y) { if (tall && p.y >= 24) vt_color(o, p, -1, main); o += p.x ? "\r\n" : "\n"; p.y++; p.x = 0; } }
        }
        vt_line(o, p, &g[(size_t)y * cols], was.data(), cols, y, !tall);
    }
    if (tall) vt_color(o, p, colors - 1, 0);
    return o;
}

// Pages of one screen as one stream: the first whole, then what changes, each begun with the cursor home
// (where a reader cuts it into frames again).
inline std::string vt_show(const Cell *cells, int cols, int rows, int n, int colors) {
    std::string o = vt_write(cells, cols, rows, colors); int miss = lost(); Grid was = vt_clean(cells, cols * rows, colors); size_t size = (size_t)cols * rows; if (rows > 25) return o;
    for (int f = 1; f < n; f++) {
        Grid g = vt_clean(cells + f * size, (int)size, colors); Pen p; p.y = -1; o += "\33H"; p.y = 0;
        for (int y = 0; y < rows; y++) if (!std::equal(g.begin() + y * cols, g.begin() + (y + 1) * cols, was.begin() + y * cols, same)) {
            if (y == 24 && p.y != 24) { while (p.y < 23) { o += "\33B"; p.y++; } o += "\r\33B"; p.y = 24; p.x = 0; }
            vt_line(o, p, &g[(size_t)y * cols], &was[(size_t)y * cols], cols, y, y < 24);
        }
        was = g;
    }
    lost() += miss; return o;
}

// ------------------------------------------------------------------ ATASCII

inline bool at_control(int c) { return (c >= 27 && c <= 31) || (c >= 125 && c <= 127) || (c >= 155 && c <= 159) || c >= 253; }

inline int at_is(const std::string &s) { // its line ends, and none of anyone else's
    int n = 0; for (char c : s) { int b = (unsigned char)c; if (b == 13 || b == 10) return 0; n += b == 155 || b == 125; } return n;
}

inline bool at_read(const std::string &s, int cols) {
    Read &r = rd(); r = Read(); r.colors = 2; if (!cols) cols = 40;
    Term t(cols, cols == 80 ? 25 : 24, 1, 0); std::set<int> tabs; for (int x = 7; x < cols; x += 8) tabs.insert(x); int C = cols - 1, R = t.high - 1; bool esc = false, drew = false; Page most; int mostUsed = 0;
    auto line = [&]() { t.cx = 0; t.down(); };
    for (size_t i = 0; i < s.size(); i++) {
        int c = (unsigned char)s[i];
        if (c == 155) { esc = false; line(); continue; }
        if (!esc && at_control(c)) {
            switch (c) {
                case 27: esc = true; break;
                case 28: t.cy = t.cy ? t.cy - 1 : R; break; case 29: t.cy = t.cy < R ? t.cy + 1 : 0; break;
                case 30: t.cx = t.cx ? t.cx - 1 : C; break; case 31: t.cx = t.cx < C ? t.cx + 1 : 0; break;
                case 125: if (drew) { int u = t.used(); if (u > mostUsed) { mostUsed = u; most = page_of(t); } keep_frame(r, t); } drew = false; t.g.assign((size_t)cols * t.high, t.blank()); t.top = t.cx = t.cy = 0; break;
                case 126: if (t.cx) { t.cx--; t.at(t.cx, t.cy) = t.blank(); } break;
                case 127: { auto k = tabs.upper_bound(t.cx); if (k == tabs.end()) line(); else t.cx = *k; break; }
                case 156: t.drop(t.cy); t.cx = 0; break; case 157: t.gap(t.cy); t.cx = 0; break;
                case 158: tabs.erase(t.cx); break; case 159: tabs.insert(t.cx); break;
                case 254: for (int x = t.cx; x < C; x++) t.at(x, t.cy) = t.at(x + 1, t.cy); t.at(C, t.cy) = t.blank(); break;
                case 255: for (int x = C; x > t.cx; x--) t.at(x, t.cy) = t.at(x - 1, t.cy); t.at(t.cx, t.cy) = t.blank(); break;
            }
            continue;
        }
        esc = false; t.at(t.cx, t.cy) = Cell{(unsigned char)c, 1, 0, 0}; drew = true; r.ok = true;
        if (t.cx < C) t.cx++; else line();
    }
    if (drew) keep_frame(r, t);
    r.page = page_of(t); if (t.used() * 10 < mostUsed) r.page = most;
    return r.ok;
}

// The byte a cell shows: FG on BG the other way round is the inverse one; one color alone a blank of it.
inline int at_code(const Cell &c) {
    if (c.fl & EMPTY) return 32;
    int fg = c.fg & 1, bg = c.fl & CLEAR ? 0 : c.bg & 1;
    if (fg == bg) return fg ? 160 : 32;
    return fg ? c.ch : c.ch ^ 128;
}
inline std::string at_write(const Cell *cells, int cols, int rows) {
    lost() = 0; int high = cols == 80 ? 25 : 24; std::vector<int> g((size_t)cols * rows); for (size_t i = 0; i < g.size(); i++) { g[i] = at_code(cells[i]); if (g[i] == 155) { g[i] = 160; lost()++; } } // (155 is the line's end, even after 27)
    auto put = [](std::string &o, int c) { if (at_control(c)) o += (char)27; o += (char)c; };
    std::string o(1, (char)125); int last = rows; auto len = [&](int y) { int n = cols; while (n && g[(size_t)y * cols + n - 1] == 32) n--; return n; };
    while (last && !len(last - 1)) last--;
    for (int y = 0; y < last; y++) {
        int n = len(y); const int *p = &g[(size_t)y * cols];
        if (n == cols && y == last - 1 && last >= high) { // the last place of the screen would scroll it: one in front of it, then the last but one
            for (int x = 0; x < cols - 2; x++) put(o, p[x]);
            put(o, p[cols - 1]); o += (char)30; o += (char)255; put(o, p[cols - 2]); continue;
        }
        for (int x = 0; x < n; x++) put(o, p[x]);
        if (n < cols && y < last - 1) o += (char)155; // (a full line goes on by itself)
    }
    return o;
}

// ------------------------------------------------------------------ other kinds' characters and colors

// A CP437 code as ATASCII; 0 = it has no such character. inv: the inverse one.
inline int at_from(int c) {
    static const unsigned char g[][2] = {{219, 160}, {178, 160}, {177, 160}, {220, 21}, {223, 149}, {221, 25}, {222, 153}, {254, 20}, {7, 20}, {249, 46}, {250, 46}, {3, 0}, {4, 96}, {5, 16}, {6, 123}, {24, 28}, {25, 29}, {26, 31}, {27, 30},
        {30, 28}, {31, 29}, {16, 31}, {17, 30}, {96, 39}, {123, 40}, {125, 41}, {126, 45}, {196, 18}, {205, 18}, {179, 124}, {186, 124}, {197, 19}, {206, 19}, {215, 19}, {216, 19}};
    static const char *box = "\xDA\xC9\xD5\xD6\x11\xBF\xBB\xB8\xB7\x05\xC0\xC8\xD4\xD3\x1A\xD9\xBC\xBE\xBD\x03\xC3\xCC\xC6\xC7\x01\xB4\xB9\xB5\xB6\x04\xC2\xCB\xD1\xD2\x17\xC1\xCA\xCF\xD0\x18"; // four of a shape, then its code
    for (auto &k : g) if (k[0] == c) return k[1];
    for (int i = 0; i < 40; i += 5) for (int j = 0; j < 4; j++) if ((unsigned char)box[i + j] == c) return (unsigned char)box[i + 4];
    if (c == 0 || c == 255 || c == 176) return 32;
    return c >= 32 && c < 127 ? c : 0;
}
// An ATASCII code as CP437's nearest; inv: with FG and BG the other way round.
inline int at_to(int c, bool &inv) {
    static const unsigned char lo[32] = {3, 195, 222, 217, 180, 191, '/', '\\', 220, 220, 220, 223, 223, 196, '_', 220, 5, 218, 196, 197, 7, 220, 221, 194, 193, 221, 192, 27, 24, 25, 27, 26};
    inv = false; if (c == 160) return 219; if (c == 149) return 223; if (c == 153) return 222; if (c == 130) return 221;
    inv = c > 127; c &= 127; if (c == 32) inv = false;
    return c < 32 ? lo[c] : c == 96 ? 4 : c == 123 ? 6 : c == 124 ? 179 : c == 125 ? 24 : c == 126 ? 17 : c == 127 ? 16 : c;
}
// A C=64 / PET screen code as ATASCII (128 and up: inverse on both).
inline int at_pet(int c) {
    static const unsigned char g[][2] = {{64, 18}, {67, 18}, {91, 19}, {93, 124}, {66, 124}, {107, 1}, {115, 4}, {114, 23}, {113, 24}, {112, 17}, {110, 5}, {109, 26}, {125, 3}, {81, 20}, {87, 20}, {98, 21}, {97, 25}, {83, 0}, {90, 96}, {88, 16}, {65, 123}, {77, 7}, {78, 6}, {30, 28}, {31, 30}};
    int v = c & 127, r = 32; if (v == 32) return c; if (v < 32) r = v + 64; else if (v < 64) r = v; for (auto &k : g) if (k[0] == v) r = k[1];
    return r | (c & 128);
}
inline int lum(uint32_t c) { return (int)((c >> 16 & 255) * 299 + (c >> 8 & 255) * 587 + (c & 255) * 114) / 1000; }
inline int far_of(uint32_t a, uint32_t b) { int r = (int)(a >> 16 & 255) - (int)(b >> 16 & 255), g = (int)(a >> 8 & 255) - (int)(b >> 8 & 255), l = (int)(a & 255) - (int)(b & 255); return r * r * 2 + g * g * 4 + l * l * 3; }

// The cells of a layer of another kind as this one's (to 4 VT-52, 5 ATASCII; from 2 PETSCII, 5 ATASCII, else CP437), pal
// their colors, want the new ones. On two colors a letter stays readable: the brighter of its two is the letters'.
inline void turn(Cell *c, size_t n, int from, int to, const uint32_t *pal, const uint32_t *want, int colors) {
    unsigned char m[256] = {0}; if (to == 4) for (int i = 0; i < 256; i++) { int d = 1 << 30; for (int k = 0; k < colors; k++) { int f = far_of(pal[i], want[k]); if (f < d) { d = f; m[i] = (unsigned char)k; } } }
    for (size_t i = 0; i < n; i++) {
        Cell &k = c[i]; if (k.fl & EMPTY) { if (to == 5) k.fg = 1, k.bg = 0; continue; }
        k.fl &= CLEAR; bool inv = false;
        if (from == 5 && to != 5) { int v = at_to(at_code(k), inv); k.ch = (unsigned char)v; k.fg = inv ? 0 : 1; k.bg = inv ? 1 : 0; }
        if (to == 4) { int f = m[k.fg], b = m[k.bg]; if (f == b && k.fg != k.bg && k.ch != 32 && k.ch != 219) f = lum(want[b]) > 127 ? colors - 1 : 0; k.fg = (unsigned char)f; k.bg = (unsigned char)b; }
        else if (to == 5) {
            bool light = !(k.fl & CLEAR) && lum(pal[k.bg]) > lum(pal[k.fg]); if (k.ch == 32 || !k.ch) light = !(k.fl & CLEAR) && lum(pal[k.bg]) > 127;
            int v = from == 2 ? at_pet(k.ch) : at_from(k.ch); if (!v && k.ch != 3) { v = '?'; lost()++; }
            k.ch = (unsigned char)v; k.fg = light ? 0 : 1; k.bg = light ? 1 : 0;
        }
    }
}

// The 8-bit machines' 128 colors: hue x 8 + brightness (the picture chip's, as DRAW's ATARI-8BIT palette has them).
inline uint32_t gtia(int i) {
    static const uint32_t t[128] = {
        0x000000, 0x222222, 0x444444, 0x666666, 0x888888, 0xAAAAAA, 0xCCCCCC, 0xEEEEEE,
        0x190700, 0x3B2900, 0x5D4B00, 0x7F6D00, 0xA18F1A, 0xC3B13C, 0xE5D35E, 0xFFF582,
        0x310000, 0x531700, 0x753900, 0x975B0A, 0xB97D2C, 0xDB9F4E, 0xFDC170, 0xFFE39C,
        0x420404, 0x600800, 0x822A0D, 0xA44C2F, 0xC66E51, 0xE89073, 0xFFB298, 0xFFD4C4,
        0x410103, 0x61001B, 0x83203C, 0xA5425E, 0xC76480, 0xE986A2, 0xFFA8C8, 0xFFCAEF,
        0x330035, 0x55004C, 0x771D6D, 0x993F8F, 0xBB61B1, 0xDD83D3, 0xFFA5E4, 0xFFC7EE,
        0x1D005C, 0x400074, 0x622195, 0x8443B7, 0xA665D9, 0xC887EB, 0xE9A9EC, 0xFFCBEF,
        0x020071, 0x240B8C, 0x462DAE, 0x684FD0, 0x8A71F2, 0xAC93F7, 0xCEB5F7, 0xF0D7F7,
        0x000068, 0x081B90, 0x2A3DB2, 0x4C5FD4, 0x6E81F6, 0x90A3FF, 0xB2C5FF, 0xD4E7FF,
        0x000A4D, 0x002C79, 0x134EA0, 0x3570C2, 0x5792E4, 0x79B4FF, 0x9BD6FF, 0xBDF8FF,
        0x001A26, 0x003C52, 0x065E7C, 0x28809E, 0x4AA2C0, 0x6CC4E2, 0x8EE6FF, 0xB0FFFF,
        0x01250A, 0x004622, 0x05684D, 0x278A6F, 0x49AC91, 0x6BCEB3, 0x8DF0D5, 0xAFFFF1,
        0x04260D, 0x054713, 0x106B1B, 0x328D3D, 0x54AF5F, 0x76D181, 0x98F3A3, 0xBAFFBF,
        0x00230A, 0x044613, 0x266713, 0x488914, 0x6AAB36, 0x8CCD58, 0xAEEF7A, 0xD0FF97,
        0x001707, 0x1F3908, 0x415B08, 0x637D08, 0x859F1E, 0xA7C140, 0xC9E362, 0xEBFF82,
        0x1B0701, 0x3C2900, 0x5F4C00, 0x816F00, 0xA4921A, 0xC7B43D, 0xEAD760, 0xFFFA84};
    return t[i & 127];
}
// A picture's commonest hue, 1-15, each pixel counted by how colorful it is; 0 = it has no color.
inline int hue_of(const uint32_t *px, size_t n) {
    auto turn = [](uint32_t c, double &a, double &b) { double r = c >> 16 & 255, g = c >> 8 & 255, l = c & 255; a = r - (g + l) / 2; b = (g - l) * 0.866; };
    double ha[16], hb[16], sum[16] = {0}, all = 0, seen = 0;
    for (int h = 1; h < 16; h++) { double a, b; turn(gtia(h * 8 + 3), a, b); double d = std::sqrt(a * a + b * b); ha[h] = a / d; hb[h] = b / d; }
    for (size_t i = 0, step = n / 60000 + 1; i < n; i += step) {
        if ((px[i] >> 24) < 128) continue;
        double a, b; turn(px[i], a, b); double d = std::sqrt(a * a + b * b); seen++; if (d < 8) continue;
        int k = 1; for (int h = 2; h < 16; h++) if (a * ha[h] + b * hb[h] > a * ha[k] + b * hb[k]) k = h;
        sum[k] += d; all += d;
    }
    return seen == 0 || all / seen < 4 ? 0 : (int)(std::max_element(sum + 1, sum + 16) - sum);
}
// px in grays, black to white over what ref (the picture before any change to it) has.
inline void gray(uint32_t *px, size_t n, const uint32_t *ref, size_t rn) {
    size_t cnt[256] = {0}, all = 0; for (size_t i = 0; i < rn; i++) if ((ref[i] >> 24) >= 128) { cnt[std::min(255, lum(ref[i]))]++; all++; }
    int lo = 0, hi = 255; size_t k = 0, cut = all / 200; // (half a percent at each end does not count)
    while (lo < 255 && (k += cnt[lo]) <= cut) lo++;
    k = 0; while (hi > 0 && (k += cnt[hi]) <= cut) hi--;
    if (hi - lo < 16) lo = 0, hi = 255; // (one flat tone stays that tone)
    for (size_t i = 0; i < n; i++) { uint32_t v = (uint32_t)std::min(255, std::max(0, (lum(px[i]) - lo) * 255 / (hi - lo))); px[i] = (px[i] & 0xFF000000u) | v << 16 | v << 8 | v; }
}
inline int gtia_near(uint32_t c) { int b = 0, d = 1 << 30; for (int i = 0; i < 128; i++) { int f = far_of(gtia(i), c); if (f < d) { d = f; b = i; } } return b; }

// ------------------------------------------------------------------ the codes in words (the INSPECTOR)

// The code at byte p of t (kind 4 VT-52, 5 ATASCII): how long it is and what it does; 0 = letters up to the next one.
inline int word(const std::string &t, size_t p, int kind, std::string &w) {
    int c = (unsigned char)t[p]; w.clear();
    if (kind == 5) {
        static const char *lo[5] = {"THE NEXT ONE IS SHOWN", "UP", "DOWN", "LEFT", "RIGHT"}, *mid[3] = {"CLEAR THE SCREEN", "BACKSPACE", "TAB"}, *hi[5] = {"LINE END", "DELETE LINE", "INSERT LINE", "CLEAR TAB", "SET TAB"}, *end[3] = {"BELL", "DELETE CHARACTER", "INSERT CHARACTER"};
        if (c == 27 && p + 1 < t.size() && (unsigned char)t[p + 1] != 155) { w = "CHARACTER " + std::to_string((unsigned char)t[p + 1]); return 2; }
        if (at_control(c)) { w = c < 32 ? lo[c - 27] : c < 128 ? mid[c - 125] : c < 160 ? hi[c - 155] : end[c - 253]; return 1; }
        size_t e = p; while (e < t.size() && !at_control((unsigned char)t[e])) e++; return (int)(p - e);
    }
    if (c == 27 && p + 1 < t.size()) {
        int e = (unsigned char)t[p + 1]; auto n = [&](size_t k) { return p + k < t.size() ? (unsigned char)t[p + k] : 0; };
        if (e == 'Y') { w = "CURSOR TO COLUMN " + std::to_string(n(3) - 31) + ", ROW " + std::to_string(n(2) - 31); return (int)std::min<size_t>(4, t.size() - p); }
        if (e == 'b' || e == 'c') { w = (e == 'b' ? "TEXT COLOR " : "BACKGROUND ") + std::to_string(n(2) & 15); return (int)std::min<size_t>(3, t.size() - p); }
        static const char *k = "ABCDEHIJKLMdefjklopqvw", *v[] = {"UP", "DOWN", "RIGHT", "LEFT", "CLEAR THE SCREEN", "HOME", "UP, THE SCREEN DOWN", "ERASE TO THE END", "ERASE TO THE LINE'S END", "INSERT LINE", "DELETE LINE",
            "ERASE FROM THE START", "CURSOR ON", "CURSOR OFF", "KEEP THE PLACE", "BACK TO THE KEPT PLACE", "ERASE THE LINE", "ERASE FROM THE LINE'S START", "REVERSE ON", "REVERSE OFF", "WRAP ON", "WRAP OFF"};
        const char *q = e ? strchr(k, e) : nullptr; w = q ? v[q - k] : "NOTHING"; return 2;
    }
    if (c < 32) { w = c == 13 ? "LINE START" : c == 10 || c == 11 || c == 12 ? "NEXT LINE" : c == 8 ? "LEFT" : c == 9 ? "TAB" : c == 7 ? "BELL" : "NOTHING"; return 1; }
    size_t e = p; while (e < t.size() && (unsigned char)t[e] >= 32) e++; return (int)(p - e);
}
inline std::string &words() { static std::string s; return s; }
} // namespace atx

// kind: 4 VT-52, 5 ATASCII
inline int32_t atx_is(const char *t, int32_t n, int32_t kind) { std::string s = atx::body(t, (size_t)n); return kind == 5 ? atx::at_is(s) : atx::vt_is(s); }
inline int32_t atx_read(const char *t, int32_t n, int32_t kind, int32_t cols, int32_t colors) { std::string s = atx::body(t, (size_t)n); atx::lost() = 0; return (kind == 5 ? atx::at_read(s, cols) : atx::vt_read(s, cols, colors)) ? 1 : 0; }
inline int32_t atx_cols() { return atx::rd().page.cols; }
inline int32_t atx_rows() { return atx::rd().page.rows; }
inline int32_t atx_colors() { return atx::rd().colors; }
inline int32_t atx_frames() { return (int32_t)atx::rd().frames.size(); }
inline int32_t atx_frame_rows(int32_t f) { return f < 0 || f >= atx_frames() ? 0 : atx::rd().frames[f].rows; }
inline void atx_cells(int32_t f, char *o, int32_t n) { const atx::Page &p = f < 0 || f >= atx_frames() ? atx::rd().page : atx::rd().frames[f]; size_t k = std::min((size_t)n, p.g.size() * 4); if (k) memcpy(o, p.g.data(), k); }
inline int32_t atx_write(const char *cells, int32_t cols, int32_t rows, int32_t frames, int32_t kind, int32_t colors) {
    const atx::Cell *c = (const atx::Cell *)cells; atx::made() = kind == 5 ? atx::at_write(c, cols, rows) : frames > 1 ? atx::vt_show(c, cols, rows, frames, colors) : atx::vt_write(c, cols, rows, colors); return (int32_t)atx::made().size();
}
inline void atx_made(char *o) { memcpy(o, atx::made().data(), atx::made().size()); }
inline int32_t atx_lost() { return atx::lost(); }
inline int32_t atx_legal(char *cell, int32_t kind, int32_t colors) { // in place; 1: it is what it was
    atx::Cell c; memcpy(&c, cell, 4); bool k = true;
    if (kind == 4) c = atx::st_legal(c, colors, &k); else if (!(c.fl & atx::EMPTY)) { int b = atx::at_code(c); c = atx::Cell{(unsigned char)b, 1, 0, (unsigned char)(b == 32 ? c.fl : 0)}; }
    memcpy(cell, &c, 4); return k ? 1 : 0;
}
inline int32_t atx_word(const char *t, int32_t n, int32_t p, int32_t kind) { if (p < 0 || p >= n) return 0; return atx::word(std::string(t, (size_t)n), (size_t)p, kind, atx::words()); }
inline int32_t atx_words() { return (int32_t)atx::words().size(); }
inline void atx_words_get(char *o) { memcpy(o, atx::words().data(), atx::words().size()); }
inline int32_t atx_code(int32_t cp437) { int c = atx::at_from(cp437 & 255); return c || cp437 == 3 ? c : 63; }
inline int32_t atx_cp(int32_t code) { bool inv; int c = atx::at_to(code & 255, inv); return inv ? c | 256 : c; }
inline uint32_t atx_rgb(int32_t i) { return 0xFF000000u | atx::gtia(i); }
inline int32_t atx_near(uint32_t c) { return atx::gtia_near(c); }
inline int32_t atx_lum(uint32_t c) { return atx::lum(c); }
inline int32_t atx_hue_of(intptr_t img, int32_t w, int32_t h) { return img && w > 0 && h > 0 ? atx::hue_of((const uint32_t *)img, (size_t)w * h) : 0; }
inline void atx_gray(intptr_t img, int32_t w, int32_t h, intptr_t ref, int32_t rw, int32_t rh) { if (img && ref && w > 0 && h > 0 && rw > 0 && rh > 0) atx::gray((uint32_t *)img, (size_t)w * h, (const uint32_t *)ref, (size_t)rw * rh); }
inline void atx_turn(char *cells, int32_t n, int32_t from, int32_t to, const char *pal, const char *want, int32_t colors) { // pal: 256 x 4 bytes, want: colors x 4
    std::vector<uint32_t> p(256), w(std::max(1, colors)); memcpy(p.data(), pal, 1024); memcpy(w.data(), want, (size_t)colors * 4); atx::lost() = 0; atx::turn((atx::Cell *)cells, (size_t)n, from, to, p.data(), w.data(), colors);
}
