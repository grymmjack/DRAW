// teletext.h - a teletext page (Level 1): 40 x 25 cells of 7 bit codes, as ETSI EN 300 706 says a
// decoder shows them, and the other way round: the codes for a picture. TOOLS/TELETEXT-LAYER feeds it.
//   the picture  is the truth: a cell is 2 x 3 sixels, each any of the 8 colours, or a character
//                with a foreground and a background; it can flash, be concealed, separated, of double height
//   the solver   ttx_solve: teletext's attributes are serial - a code takes a cell of its own and
//                holds from there on - so each row is a search from left to right over the decoder's
//                states for the codes that show the picture with the fewest sixels wrong. A held
//                mosaic hides most codes. What still differs is a clash (ttx_clash)
//   manual       the codes are the truth, the picture is what they show
// A row keeps its codes until its picture changes, so an imported page goes out as it came in.
//   level 2.5    ttx_level: eight colours of its own (out of 4096), a colour around the page and in the
//                side panels, and up to 208 orders (packets X/26) that say what a cell shows without
//                a code: they mend clashes. DRCS (characters of a page's own) are not made or read
// The glyphs are DRAW's own, in the SAA5050's 5 x 9 dots with its rounding of diagonals.
// DEV/vector/unit.cpp tests it. The image is 480 x 500: 12 x 20 a cell.
#ifndef DRAW_TELETEXT_H
#define DRAW_TELETEXT_H
#include <algorithm>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <string>
#include <vector>

namespace ttx {
enum { W = 40, H = 25, CW = 12, CH = 20, FLASH = 1, CONCEAL = 2, TALL = 4, SEP = 8 };
struct Cell { // ch 0: six sixels, left to right, top to bottom; else a character in c[0] on c[1]
    unsigned char ch, c[6], fl;
    bool operator==(const Cell &o) const { return !memcmp(this, &o, sizeof o); }
};
struct Shown { unsigned char kind, v, fg, bg, fl, half; }; // kind 0 nothing, 1 character v, 2 mosaic v (6 bits); half 1 / 2: a double one's
struct Page {
    Cell art[H][W]; unsigned char code[H][W]; bool stale[H]; unsigned char clash[H][W];
    int set; bool manual; std::string meta; // PN=100;SC=0;FL=...
    int level, clut[8], around, side; // level 2.5: 1; its colours, 0RGB; the colour around the page (0 - 7), columns in each side panel (0 or 8)
    struct Extra { unsigned char on, v, fg, bg; } ex[H][W]; int extras; // on 1 a character, 2 a mosaic: what a cell shows instead of its code; how many orders that takes
};
inline void wipe(Page &p) { memset(p.art, 0, sizeof p.art); memset(p.code, 32, sizeof p.code); memset(p.stale, 0, sizeof p.stale); memset(p.clash, 0, sizeof p.clash); p.set = 0; p.manual = false; p.meta.clear(); static const int own[8] = {0x000, 0xF00, 0x0F0, 0xFF0, 0x00F, 0xF0F, 0x0FF, 0xFFF}; p.level = p.around = p.side = p.extras = 0; memcpy(p.clut, own, sizeof own); memset(p.ex, 0, sizeof p.ex); }
inline int &aside() { static int a = 0; return a; } // 1 = the second page: a file looked at while a layer's page is being worked on
inline int &pen() { static int f = 0; return f; }     // what painted sixels are: FLASH, CONCEAL, SEP
inline Page &pg() { static Page p[2]; static bool on = false; if (!on) { on = true; wipe(p[0]); wipe(p[1]); } return p[aside()]; }

// ------------------------------------------------------------------ glyphs

// Rows of 5 dots from the second dot row on, a digit of base 32 each.
inline const char *plain(int c) {
    static const char *g[96] = {"", "4444404", "AAA", "AAVAVAA", "ELKE5LE", "OP248J3", "8KK8LID", "444", "2488842", "8422248", "4LE4EL4", "044V44", "00000448", "000E", "0000004", "01248G",
        "4AHHHA4", "4C4444E", "EH168GV", "V1261HE", "26AIV22", "VGU11HE", "68GUHHE", "V124888", "EHHEHHE", "EHHF12C", "0040004", "00400448", "248G842", "00V0V", "8421248", "EH24404",
        "EHNLNGE", "4AHHVHH", "UHHUHHU", "EHGGGHE", "UHHHHHU", "VGGUGGV", "VGGUGGG", "EHGGJHF", "HHHVHHH", "E44444E", "11111HE", "HIKOKIH", "GGGGGGV", "HRLLHHH", "HHPLJHH", "EHHHHHE",
        "UHHUGGG", "EHHHLID", "UHHUKIH", "EHGE1HE", "V444444", "HHHHHHE", "HHHAA44", "HHHLLLA", "HHA4AHH", "HHA4444", "V1248GV", "E88888E", "0G8421", "E22222E", "4AH", "000000V",
        "842", "00E1FHF", "GGUHHHU", "00FGGGF", "11FHHHF", "00EHVGE", "244E444", "00FHHHF1E", "GGUHHHH", "40C444E", "404444448", "889ACA9", "C44444E", "00QLLLL", "00UHHHH", "00EHHHE",
        "00UHHHUGG", "00FHHHF11", "00BC888", "00FGE1U", "44E4442", "00HHHHF", "00HHAA4", "00HHLLA", "00HA4AH", "00HHHHF1E", "00V248V", "2448442", "4444444", "8442448", "008L2", "VVVVVVV"};
    return g[c - 32];
}
// The 13 places a country fills its own way: # $ @ [ \ ] ^ _ ` { | } ~ ("." = as it is).
inline const char *national(int set, int c) {
    static const char at[] = "#$@[\\]^_`{|}~"; const char *q = strchr(at, c); if (!q || !c) return nullptr;
    static const char *g[7][13] = {
        {"698S88V", ".", ".", "048V84", "GGGGM1247", "042V24", "04EL44", "AAVAVAA", "000V", "888826AF2", "AAAAAAA", "O4O4Q6AF2", "040V04"},         // English
        {".", ".", "EGEHE1E", "A0EHVHH", "A0EHHHE", "A0HHHHE", ".", ".", "6996", "A0E1FHF", "A0EHHHE", "A0HHHHF", "CIIMHHM"},                      // German
        {".", "0HEAEH", "48VGUGV", "A0EHVHH", "A0EHHHE", "4A4EHVH", "A0HHHHE", ".", "24EHVGE", "A0E1FHF", "A0EHHHE", "4AE1FHF", "A0HHHHF"},      // Swedish, Finnish, Hungarian
        {"698S88V", ".", "24EHVGE", "6996", "00FGGGF24", "042V24", "04EL44", "AAVAVAA", "84HHHHF", "84E1FHF", "84EHHHE", "84EHVGE", "84C444E"},   // Italian
        {"24EHVGE", "A0C444E", "84E1FHF", "A0EHVGE", "4AEHVGE", "84HHHHF", "4AC444E", "AAVAVAA", "84EHVGE", "4AE1FHF", "4AEHHHE", "4AHHHHF", "00FGGGF24"}, // French
        {"00FGGGF24", ".", "4044444", "24E1FHF", "24EHVGE", "24C444E", "24EHHHE", "24HHHHF", "40448HE", "A0HHHHF", "DMUHHHH", "84EHVGE", "84E1FHF"}, // Portuguese, Spanish
        {".", "4AHHHHF", "A4FGGGF", "54E4442", "A4V248V", "24HHHHF1E", "24C444E", "A4BC888", "24EHVGE", "24E1FHF", "A4EHVGE", "24HHHHF", "A4FGE1U"}}; // Czech, Slovak
    if (set < 0 || set > 6) return nullptr;
    const char *s = g[set][q - at]; return *s == '.' && !s[1] ? nullptr : s;
}
struct Glyph { unsigned short row[CH]; }; // 12 dots, the left one the high bit
inline const Glyph &glyph(int set, int c) {
    static Glyph g[8][96]; static bool have[8][96]; set &= 7; c = c < 32 || c > 127 ? 32 : c; Glyph &o = g[set][c - 32]; if (have[set][c - 32]) return o;
    const char *s = national(set, c); if (!s) s = plain(c);
    bool d[12][8] = {{false}}; for (int y = 0; s[y]; y++) { int v = s[y] <= '9' ? s[y] - '0' : s[y] - 'A' + 10; for (int x = 0; x < 5; x++) d[y + 2][x + 2] = (v >> (4 - x)) & 1; }
    for (int y = 0; y < CH; y++) { o.row[y] = 0; for (int x = 0; x < CW; x++) {
        int u = x / 2 + 1, v = y / 2 + 1, a = x & 1 ? 1 : -1, b = y & 1 ? 1 : -1; // a corner between two dots that touch only there is filled in
        if (d[v][u] || (d[v][u + a] && d[v + b][u] && !d[v + b][u + a])) o.row[y] |= 1 << (11 - x);
    } }
    have[set][c - 32] = true; return o;
}
inline int band(int y) { return y < 6 ? 0 : y < 14 ? 1 : 2; } // the sixel row of a cell's dot row
inline int bits(int v) { return v == 32 ? 0 : (v & 31) | ((v & 64) >> 1); } // a mosaic's code as its 6 bits
inline int mosaic(int b) { return 32 + (b & 31) + (b & 32 ? 64 : 0); }

// ------------------------------------------------------------------ what a decoder shows

struct Pen { int mode, fg, bg, hold, sep, flash, conceal, dbl, held, heldsep; };
inline Pen fresh() { Pen p = {0, 7, 0, 0, 0, 0, 0, 0, 0, 0}; return p; }
// Code v at the pen: the cell it shows; the pen goes on.
inline Shown step(Pen &p, int v) {
    Shown o; v &= 127;
    switch (v) { // these are set at their own cell, the others after it
    case 0x09: p.flash = 0; break; case 0x0C: if (p.dbl) p.held = 0; p.dbl = 0; break; case 0x18: p.conceal = 1; break;
    case 0x19: p.sep = 0; break; case 0x1A: p.sep = 1; break; case 0x1C: p.bg = 0; break; case 0x1D: p.bg = p.fg; break; case 0x1E: p.hold = 1; break;
    }
    o.fg = p.fg; o.bg = p.bg; o.half = p.dbl ? 1 : 0; o.fl = (p.flash ? FLASH : 0) | (p.conceal ? CONCEAL : 0) | (p.dbl ? TALL : 0); o.kind = 0; o.v = 0;
    if (v < 32) { if (p.hold && p.mode && p.held) { o.kind = 2; o.v = p.held; if (p.heldsep) o.fl |= SEP; } }
    else if (p.mode && (v & 32)) { o.v = bits(v); o.kind = o.v ? 2 : 0; if (p.sep) o.fl |= SEP; p.held = o.v; p.heldsep = p.sep; }
    else if (v != 32) { o.kind = 1; o.v = v; }
    if (v >= 1 && v <= 7) { if (p.mode) p.held = 0; p.mode = 0; p.fg = v; p.conceal = 0; }
    else if (v >= 0x11 && v <= 0x17) { if (!p.mode) p.held = 0; p.mode = 1; p.fg = v & 7; p.conceal = 0; }
    else if (v == 0x08) p.flash = 1; else if (v == 0x0D) { if (!p.dbl) p.held = 0; p.dbl = 1; } else if (v == 0x1F) p.hold = 0;
    return o;
}
inline void show(const unsigned char code[H][W], Shown s[H][W]) {
    for (int r = 0; r < H; r++) {
        Pen p = fresh(); bool two = false;
        for (int c = 0; c < W; c++) { s[r][c] = step(p, code[r][c]); two |= s[r][c].half != 0; }
        if (!two || r + 1 >= H) continue;
        for (int c = 0; c < W; c++) { Shown o = s[r][c]; if (o.half) o.half = 2; else { o.kind = 0; o.fl = 0; } s[r + 1][c] = o; } // (the row under it has no codes of its own)
        r++;
    }
}
inline void show(const Page &p, Shown s[H][W]) { // ... with the orders of level 2.5
    show(p.code, s); if (!p.level) return;
    for (int r = 0; r < H; r++) for (int c = 0; c < W; c++) if (p.ex[r][c].on && !s[r][c].half) { Shown &o = s[r][c]; o.kind = p.ex[r][c].on; o.v = p.ex[r][c].v; o.fg = p.ex[r][c].fg; o.bg = p.ex[r][c].bg; if (o.kind == 2 && !o.v) o.kind = 0; o.fl &= FLASH; }
}
inline Cell cell(const Shown &s) {
    Cell a; memset(&a, 0, sizeof a); bool ink = s.kind && s.fg != s.bg; // (in its background's colour it is not there)
    if (s.kind == 1 && ink) { a.ch = s.v; a.c[0] = s.fg; a.c[1] = s.bg; } else for (int i = 0; i < 6; i++) a.c[i] = (s.kind == 2 && (s.v >> i) & 1) ? s.fg : s.bg;
    if (s.half != 2) a.fl = ink ? s.fl : s.fl & TALL;
    return a;
}
inline bool twice(const Page &p, int r) { for (int c = 0; c < W; c++) if (p.art[r][c].fl & TALL) return true; return false; }
inline int under(const Page &p, int r) { bool u = false; for (int k = 0; k < r; k++) u = !u && twice(p, k); return u; } // is row r the lower half of the one above

// ------------------------------------------------------------------ the codes for a picture

// What is wrong when a cell that should be a shows s: a sixel is 10.
inline int off(const Cell &a, const Shown &s) {
    int e = 0; bool ink = false;
    if (a.ch > 32) {
        if (s.kind == 1 && s.v == a.ch) e = (s.fg != a.c[0] ? 40 : 0) + (s.bg != a.c[1] ? 40 : 0); else e = 140 + (s.bg != a.c[1] ? 40 : 0) + (s.kind ? 10 : 0);
        ink = s.kind == 1;
    } else {
        int b = a.ch ? a.c[1] : -1;
        if (s.kind == 1) e = 120;
        for (int i = 0; i < 6; i++) { int t = b < 0 ? a.c[i] : b, d = s.kind == 2 && ((s.v >> i) & 1) ? s.fg : s.bg; if (t != d) e += 10; }
        ink = s.kind == 2 && s.fg != s.bg;
    }
    if (ink) e += (((a.fl ^ s.fl) & FLASH) ? 12 : 0) + (((a.fl ^ s.fl) & CONCEAL) ? 30 : 0) + (((a.fl ^ s.fl) & TALL) ? 60 : 0) + (s.kind == 2 && ((a.fl ^ s.fl) & SEP) ? 5 : 0);
    return e;
}
inline int below(const Cell &a, const Shown &s) { // the same cell of the row under a double one
    if (s.half) return 0;
    int e = a.ch > 32 ? 140 : 0; for (int i = 0; i < 6 && a.ch <= 32; i++) e += (a.ch ? a.c[1] : a.c[i]) != s.bg ? 10 : 0;
    return e;
}
struct Node { int cost, from; Pen p; unsigned char code; };
inline void solve_row(const Cell *a, const Cell *lower, unsigned char *out) { // lower: the row under it, when this one has double cells
    int used = 0, inks = 0, text = 0, mos = 0, any = 0;
    for (int c = 0; c < W; c++) {
        if (a[c].ch > 32) { text = 1; used |= 1 << a[c].c[0] | 1 << a[c].c[1]; } else if (a[c].ch) used |= 1 << a[c].c[1];
        else for (int i = 0; i < 6; i++) { used |= 1 << a[c].c[i]; if (a[c].c[i]) mos = 1; }
        any |= a[c].fl; if (lower && !(a[c].fl & TALL)) used |= 1 << (lower[c].ch ? lower[c].c[1] : lower[c].c[0]);
        inks |= used;
    }
    if (inks == 1 && !text) { memset(out, 32, W); return; }
    std::vector<int> todo; // the codes that can be of use in this row
    for (int c = 1; c < 8; c++) if (used >> c & 1) { if (text) todo.push_back(c); if (mos || !text) todo.push_back(16 + c); }
    todo.push_back(0x1D); todo.push_back(0x1C); if (mos) { todo.push_back(0x1E); todo.push_back(0x1F); }
    if (any & SEP) { todo.push_back(0x19); todo.push_back(0x1A); }
    if (any & FLASH) { todo.push_back(8); todo.push_back(9); }
    if (any & CONCEAL) todo.push_back(0x18);
    if (any & TALL) { todo.push_back(0x0C); todo.push_back(0x0D); }
    std::vector<std::vector<Node> > col(W + 1); Node n0 = {0, -1, fresh(), 0}; col[0].push_back(n0);
    static std::vector<int> slot(1 << 20, -1); std::vector<int> keys;
    for (int c = 0; c < W; c++) {
        std::vector<Node> &now = col[c], &next = col[c + 1]; keys.clear();
        if (now.size() > 700) { std::nth_element(now.begin(), now.begin() + 700, now.end(), [](const Node &x, const Node &y) { return x.cost < y.cost; }); now.resize(700); }
        for (size_t i = 0; i < now.size(); i++) {
            auto go = [&](int v, int more) {
                Node n = now[i]; Shown s = step(n.p, v); n.from = (int)i; n.code = (unsigned char)v; n.cost += off(a[c], s) * 100 + more; if (lower) n.cost += below(lower[c], s) * 100;
                if (!n.p.hold && !mos) n.p.held = 0;
                const Pen &p = n.p; int key = p.mode | p.fg << 1 | p.bg << 4 | p.hold << 7 | p.sep << 8 | p.flash << 9 | p.conceal << 10 | p.dbl << 11 | p.held << 12 | p.heldsep << 18;
                int &q = slot[key]; if (q < 0) { q = (int)next.size(); keys.push_back(key); next.push_back(n); } else if (n.cost < next[q].cost) next[q] = n;
            };
            const Pen &p = now[i].p;
            if (a[c].ch > 32) { if (!p.mode || !(a[c].ch & 32)) go(a[c].ch, 0); go(32, 0); }
            else if (!p.mode || a[c].ch) go(32, 0);
            else { int b = 0; for (int k = 0; k < 6; k++) { int t = a[c].c[k]; if (t == p.fg && t != p.bg) b |= 1 << k; else if (t != p.bg && t != 0 && p.bg == 0) b |= 1 << k; } go(mosaic(b), 0); if (b) go(32, 0);
                if (p.fg == p.bg && c + 1 < W && !a[c + 1].ch) { b = 0; for (int k = 0; k < 6; k++) if (a[c + 1].c[k] == p.fg) b |= 1 << k; if (b) go(mosaic(b), 0); } } // (unseen here: for the next cell to hold)
            for (int v : todo) {
                if ((v == 0x1D && p.bg == p.fg) || (v == 0x1C && !p.bg) || (v == 0x1E && p.hold) || (v == 0x1F && !p.hold) || (v == 0x19 && !p.sep) || (v == 0x1A && p.sep) || (v == 8 && p.flash) || (v == 9 && !p.flash)) continue;
                if ((v == 0x18 && p.conceal) || (v == 0x0C && !p.dbl) || (v == 0x0D && p.dbl) || (v < 8 && !p.mode && p.fg == v && !p.conceal) || (v > 16 && v < 24 && p.mode && p.fg == v - 16 && !p.conceal)) continue;
                go(v, 1);
            }
        }
        for (int k : keys) slot[k] = -1;
    }
    int at = 0; for (size_t i = 0; i < col[W].size(); i++) if (col[W][i].cost < col[W][at].cost) at = (int)i;
    for (int c = W; c > 0; c--) { out[c - 1] = col[c][at].code; at = col[c][at].from; }
}
// Level 2.5: the orders (X/26 triplets) that show the page's extras. A colour lasts to the end of the
// row or the next colour code, so the cell after a mended one gets its own back.
struct Order { unsigned char at, mode, data; };
inline int orders(const Page &p, std::vector<Order> *out = nullptr) {
    Shown s[H][W]; show(p.code, s); int n = 0; auto put = [&](int at, int mode, int data) { n++; if (out) { Order o = {(unsigned char)at, (unsigned char)mode, (unsigned char)data}; out->push_back(o); } };
    for (int r = 0; r < H; r++) {
        bool open = false; int fg = -1, bg = -1; // (what an order set last, till a code does)
        for (int c = 0; c < W; c++) {
            const Page::Extra &e = p.ex[r][c]; int v = p.code[r][c]; if (c && ((p.code[r][c - 1] & 127) < 8 || ((p.code[r][c - 1] & 127) > 16 && (p.code[r][c - 1] & 127) < 24)) && p.code[r][c - 1]) fg = -1;
            if (v == 0x1C || v == 0x1D) bg = -1;
            int wf = e.on ? e.fg : s[r][c].fg, wb = e.on ? e.bg : s[r][c].bg, hf = fg < 0 ? s[r][c].fg : fg, hb = bg < 0 ? s[r][c].bg : bg;
            bool ink = e.on ? e.v != 0 && !(e.on == 1 && e.v == 32) : s[r][c].kind != 0; if (!open && !e.on) continue;
            if (!open) { if (r) put(r == 24 ? 40 : 40 + r, 4, 0); else put(63, 7, 0); open = true; }
            if (ink && wf != hf) { put(c, 0, wf); fg = wf; }
            if (wb != hb) { put(c, 3, wb); bg = wb; }
            if (e.on) put(c, e.on == 1 ? 9 : 1, e.on == 1 ? e.v : e.v ? mosaic(e.v) : 32);
        }
    }
    return n;
}
// Clashes that orders can put right, while there are orders left (16 packets of 13).
inline int mend(Page &p, const Shown s[H][W], int n) {
    for (int r = 1; r < H; r++) { if (twice(p, r) || under(p, r)) continue; for (int c = 0; c < W; c++) if (p.clash[r][c]) {
        const Cell &a = p.art[r][c]; Page::Extra &e = p.ex[r][c]; if (a.fl & (CONCEAL | SEP) || ((a.fl & FLASH) != 0) != ((s[r][c].fl & FLASH) != 0)) continue;
        if (a.ch > 32) { e.on = 1; e.v = a.ch; e.fg = a.c[0]; e.bg = a.c[1]; }
        else {
            int bg = a.ch ? a.c[1] : a.c[0], fg = -1, b = 0; bool two = true; for (int i = 0; i < 6 && !a.ch; i++) if (a.c[i] != bg) { if (fg < 0) fg = a.c[i]; if (a.c[i] != fg) two = false; b |= 1 << i; }
            if (!two) { continue; }
            if (fg >= 0 && fg < bg && bg != s[r][c].bg) { std::swap(fg, bg); b ^= 63; } e.on = 2; e.v = (unsigned char)b; e.fg = (unsigned char)(fg < 0 ? s[r][c].fg : fg); e.bg = (unsigned char)bg;
        }
        int o = orders(p); if (o > 207) { e.on = 0; continue; } p.extras = o; p.clash[r][c] = 0; n--;
    } }
    return n;
}
inline int settle(Page &p) { // solves the rows that changed; every row's clashes. How many cells have one.
    p.extras = 0; if (p.manual) { memset(p.clash, 0, sizeof p.clash); if (p.level) p.extras = orders(p); return 0; }
    memset(p.ex, 0, sizeof p.ex);
    for (int r = 0; r < H; r++) {
        bool u = r && under(p, r), d = !u && r + 1 < H && twice(p, r);
        if (u) { memset(p.code[r], 32, W); p.stale[r] = false; continue; }
        if (!p.stale[r] && !(d && p.stale[r + 1])) continue;
        solve_row(p.art[r], d ? p.art[r + 1] : nullptr, p.code[r]); p.stale[r] = false;
    }
    Shown s[H][W]; show(p.code, s); int n = 0; memset(p.clash, 0, sizeof p.clash);
    for (int r = 0; r < H; r++) { bool u = r && under(p, r); for (int c = 0; c < W; c++) { int e = u ? (p.art[r - 1][c].fl & TALL ? 0 : below(p.art[r][c], s[r - 1][c])) : off(p.art[r][c], s[r][c]); p.clash[r][c] = (unsigned char)std::min(255, e); n += e > 0; } }
    return p.level && n ? mend(p, s, n) : n;
}
inline void touch(Page &p, int r) { p.stale[r] = true; if (r) p.stale[r - 1] = true; if (r + 1 < H) p.stale[r + 1] = true; }
inline void read_back(Page &p) { Shown s[H][W]; show(p, s); for (int r = 0; r < H; r++) for (int c = 0; c < W; c++) p.art[r][c] = cell(s[r][c]); memset(p.stale, 0, sizeof p.stale); }

// ------------------------------------------------------------------ painting

inline void sixel(Page &p, int c, int r, int k, int colour) { // sixel k (0 - 5) of the cell
    if (c < 0 || r < 0 || c >= W || r >= H) return;
    if (p.manual) { // (the codes stay; only the pattern of a mosaic changes)
        Pen q = fresh(); for (int i = 0; i < c; i++) step(q, p.code[r][i]); int v = p.code[r][c];
        if (v < 32 || !q.mode || (v & 96) == 64) return;
        int b = bits(v); if (colour == q.bg || (!colour && q.bg == 0)) b &= ~(1 << k); else b |= 1 << k;
        p.code[r][c] = (unsigned char)mosaic(b); return;
    }
    Cell &a = p.art[r][c]; if (a.ch) { int b = a.c[1]; a.ch = 0; memset(a.c, b, 6); }
    int fl = (a.fl & TALL) | (pen() & ~TALL); if (a.c[k] != colour || a.fl != fl) { a.c[k] = (unsigned char)colour; a.fl = (unsigned char)fl; touch(p, r); }
}
inline int base(uint32_t c) { return ((c >> 16 & 255) > 127 ? 1 : 0) | ((c >> 8 & 255) > 127 ? 2 : 0) | ((c & 255) > 127 ? 4 : 0); } // (0 black 1 red 2 green 3 yellow 4 blue 5 magenta 6 cyan 7 white)
inline uint32_t rgb(int c) { const Page &p = pg(); if (p.level) { int v = p.clut[c & 7]; return 0xFF000000u | (uint32_t)((v >> 8 & 15) * 17) << 16 | (uint32_t)((v >> 4 & 15) * 17) << 8 | (uint32_t)((v & 15) * 17); }
    return 0xFF000000u | (c & 1 ? 0xFF0000u : 0) | (c & 2 ? 0xFF00u : 0) | (c & 4 ? 0xFFu : 0); }

inline int nearest(uint32_t c) { // of the page's 8 colours
    if (!pg().level) return base(c);
    int at = 0; int64_t best = INT64_MAX; for (int i = 0; i < 8; i++) { uint32_t q = rgb(i); int64_t e = 0; for (int k = 0; k < 24; k += 8) { int64_t d = (int64_t)(q >> k & 255) - (int64_t)(c >> k & 255); e += d * d * (k == 8 ? 4 : k == 16 ? 3 : 2); } if (e < best) { best = e; at = i; } }
    return at;
}
inline std::string &out() { static std::string s; return s; }
inline const char HEX[] = "0123456789ABCDEF";
inline int hex(int c) { return c >= '0' && c <= '9' ? c - '0' : c >= 'A' && c <= 'F' ? c - 'A' + 10 : 0; }
inline void packed(std::string &o, const std::vector<std::string> &v) { // equal ones after another: ~ and how many more, 3 digits
    for (size_t i = 0; i < v.size();) { size_t k = i; while (k + 1 < v.size() && v[k + 1] == v[i]) k++; o += v[i]; if (k > i) { char b[8]; snprintf(b, sizeof b, "~%03d", (int)(k - i)); o += b; } i = k + 1; }
}
template <class F> inline void unpack(const std::string &t, size_t n, F f) {
    std::string last; int at = 0;
    for (size_t i = 0; i < t.size();) { if (t[i] == '~') { int k = atoi(t.substr(i + 1, 3).c_str()); while (k-- > 0) f(at++, last); i += 4; } else { if (i + n > t.size()) return; last = t.substr(i, n); i += n; f(at++, last); } }
}
} // namespace ttx

// ------------------------------------------------------------------ what BASIC calls

// The page from its text: SET=0;MODE=S;PN=100;...;C=codes;A=picture (M: no picture). "" = an empty one.
inline void ttx_load(const char *t, int32_t len) {
    using namespace ttx; Page &p = pg(); wipe(p); std::string s(t, len), a; size_t i = 0;
    while (i < s.size()) {
        size_t e = s.find(';', i); if (e == std::string::npos) e = s.size();
        std::string w = s.substr(i, e - i); i = e + 1; size_t q = w.find('='); if (q == std::string::npos) continue;
        std::string k = w.substr(0, q), v = w.substr(q + 1);
        if (k == "SET") p.set = atoi(v.c_str()) & 7; else if (k == "MODE") p.manual = v == "M";
        else if (k == "L25") { p.level = 1; for (int j = 0; j < 8 && (size_t)(j * 3 + 2) < v.size(); j++) p.clut[j] = hex(v[j * 3]) << 8 | hex(v[j * 3 + 1]) << 4 | hex(v[j * 3 + 2]); if (v.size() > 26) { p.around = hex(v[24]) & 7; p.side = hex(v[26]) ? 8 : 0; } }
        else if (k == "X") for (size_t j = 0; j + 9 <= v.size(); j += 9) { int r = hex(v[j]) * 16 + hex(v[j + 1]), c = hex(v[j + 2]) * 16 + hex(v[j + 3]); if (r < H && c < W) { Page::Extra &x = p.ex[r][c]; x.on = (unsigned char)(hex(v[j + 4]) & 3); x.v = (unsigned char)(hex(v[j + 5]) * 16 + hex(v[j + 6])); x.fg = (unsigned char)(hex(v[j + 7]) & 7); x.bg = (unsigned char)(hex(v[j + 8]) & 7); } }
        else if (k == "C") unpack(v, 2, [&](int n, const std::string &x) { if (n < H * W) p.code[n / W][n % W] = (unsigned char)(hex(x[0]) * 16 + hex(x[1])) & 127; });
        else if (k == "A") a = v; else p.meta += w + ";";
    }
    if (p.manual || a.empty()) read_back(p);
    else unpack(a, 9, [&](int n, const std::string &x) { if (n >= H * W) return; Cell &q = p.art[n / W][n % W]; q.ch = (unsigned char)(hex(x[0]) * 16 + hex(x[1])); for (int j = 0; j < 6; j++) q.c[j] = (x[2 + j] - '0') & 7; q.fl = (unsigned char)hex(x[8]); });
    settle(p);
}
inline int32_t ttx_save() {
    using namespace ttx; Page &p = pg(); std::vector<std::string> v; std::string &o = out(); o = "SET=" + std::string(1, (char)('0' + p.set)) + (p.manual ? ";MODE=M;" : ";MODE=S;") + p.meta;
    if (p.level) { char b[48]; o += "L25="; for (int c : p.clut) { snprintf(b, sizeof b, "%03X", c & 0xFFF); o += b; } snprintf(b, sizeof b, "%X%02X;", p.around, p.side); o += b; if (p.manual) { o += "X="; for (int i = 0; i < H * W; i++) { const Page::Extra &e = p.ex[i / W][i % W]; if (e.on) { snprintf(b, sizeof b, "%02X%02X%X%02X%X%X", i / W, i % W, e.on, e.v, e.fg, e.bg); o += b; } } o += ";"; } }
    o += "C=";
    for (int i = 0; i < H * W; i++) { int k = p.code[i / W][i % W]; std::string s(1, HEX[k >> 4]); s += HEX[k & 15]; v.push_back(s); }
    packed(o, v); if (p.manual) return (int32_t)o.size();
    v.clear(); for (int i = 0; i < H * W; i++) { const Cell &a = p.art[i / W][i % W]; std::string s(1, HEX[a.ch >> 4]); s += HEX[a.ch & 15]; for (int j = 0; j < 6; j++) s += (char)('0' + a.c[j]); s += HEX[a.fl & 15]; v.push_back(s); }
    o += ";A="; packed(o, v); return (int32_t)o.size();
}
inline void ttx_text(char *dst) { memcpy(dst, ttx::out().data(), ttx::out().size()); }
inline int32_t ttx_solve() { return ttx::settle(ttx::pg()); }
inline int32_t ttx_clash(int32_t c, int32_t r) { return ttx::pg().clash[r][c]; }
inline int32_t ttx_code(int32_t c, int32_t r) { return ttx::pg().code[r][c]; }
inline int32_t ttx_manual(int32_t v) { ttx::Page &p = ttx::pg(); if (v >= 0) { if (v && !p.manual) ttx::settle(p); if (v || p.manual) ttx::read_back(p); p.manual = v != 0; } return p.manual; }
inline int32_t ttx_set(int32_t v) { if (v >= 0) ttx::pg().set = v & 7; return ttx::pg().set; }
// Code v by hand (manual mode): the picture follows.
inline void ttx_put_code(int32_t c, int32_t r, int32_t v) { using namespace ttx; Page &p = pg(); if (c < 0 || r < 0 || c >= W || r >= H) return; p.code[r][c] = (unsigned char)(v & 127); read_back(p); }
// A character, or (ch 0) an empty cell of colour bg.
inline void ttx_char(int32_t c, int32_t r, int32_t ch, int32_t fg, int32_t bg) {
    using namespace ttx; Page &p = pg(); if (c < 0 || r < 0 || c >= W || r >= H) return;
    if (p.manual) { p.code[r][c] = (unsigned char)(ch < 32 ? 32 : ch & 127); read_back(p); return; }
    Cell a = p.art[r][c]; int fl = a.fl; memset(&a, 0, sizeof a); a.fl = (unsigned char)fl; if (ch > 32) { a.ch = (unsigned char)ch; a.c[0] = fg & 7; a.c[1] = bg & 7; } else memset(a.c, bg & 7, 6);
    p.art[r][c] = a; touch(p, r);
}
// Attribute fl (1 flash, 2 conceal, 4 double height, 8 separated) of a cell: on 1 / 0, or -1 = is it on?
inline int32_t ttx_attr(int32_t c, int32_t r, int32_t fl, int32_t on) {
    using namespace ttx; Page &p = pg(); if (c < 0 || r < 0 || c >= W || r >= H) return 0;
    Cell &a = p.art[r][c]; if (on >= 0 && !p.manual) { unsigned char f = on ? a.fl | fl : a.fl & ~fl; if (f != a.fl) { a.fl = f; touch(p, r); } }
    return (a.fl & fl) != 0;
}
// What the page should show at a cell: its character (0 = sixels); sixel k's colour, a character's fg (0) / bg (1).
inline int32_t ttx_char_at(int32_t c, int32_t r) { return ttx::pg().art[r][c].ch; }
inline int32_t ttx_color_at(int32_t c, int32_t r, int32_t k) { return ttx::pg().art[r][c].c[k]; }
// The picture takes what teletext shows of it (one cell, or c < 0: every clash).
inline void ttx_accept(int32_t c, int32_t r) { using namespace ttx; Page &p = pg(); Shown s[H][W]; show(p, s); for (int y = 0; y < H; y++) for (int x = 0; x < W; x++) if (p.clash[y][x] && (c < 0 || (x == c && y == r))) { p.art[y][x] = cell(s[y][x]); } settle(p); }

// The page, 480 x 500 32 bit: phase 1 = flashing things are away; reveal: concealed ones show;
// truth: the picture as it was painted, not what the codes show.
inline void ttx_image(uintptr_t dst, int32_t phase, int32_t reveal, int32_t truth) {
    using namespace ttx; Page &p = pg(); uint32_t *d = (uint32_t *)dst; static Shown s[H][W]; show(p, s);
    for (int r = 0; r < H; r++) { bool u = r && under(p, r); for (int c = 0; c < W; c++) {
        const Shown &q = s[r][c]; const Cell *a = nullptr; int half = q.half;
        if (truth && !p.manual) { a = &p.art[r][c]; half = a->fl & TALL && !u ? 1 : 0; if (u && p.art[r - 1][c].fl & TALL) { a = &p.art[r - 1][c]; half = 2; } }
        int kind = a ? (a->ch > 32 ? 1 : 2) : q.kind, fg = a ? a->c[0] : q.fg, bg = a ? (a->ch ? a->c[1] : 0) : q.bg, v = a ? a->ch : q.v, fl = a ? a->fl : q.fl;
        bool away = (fl & FLASH && phase) || (fl & CONCEAL && !reveal); const Glyph &g = glyph(p.set, kind == 1 ? v : 32);
        for (int y = 0; y < CH; y++) for (int x = 0; x < CW; x++) {
            int yy = half ? (half == 2 ? CH / 2 : 0) + y / 2 : y, k = band(yy) * 2 + x / 6, col = bg;
            if (kind == 1) { if (!away && g.row[yy] >> (11 - x) & 1) col = fg; }
            else if (a) { col = a->c[k]; if (away) col = 0; }
            else if (kind == 2 && !away && (v >> k & 1) && !(fl & SEP && (x % 6 < 2 || (yy == 4 || yy == 5 || yy == 12 || yy == 13 || yy > 17)))) col = fg;
            d[(size_t)(r * CH + y) * (W * CW) + c * CW + x] = rgb(col);
        }
    } }
}
// What a tool changed between two pictures of the page, as sixels: one counts when its middle, or a
// third of it, changed; it takes the colour most of its changed dots have. Returns how many.
inline int32_t ttx_stroke(uintptr_t was, uintptr_t now) {
    using namespace ttx; Page &p = pg(); const uint32_t *a = (const uint32_t *)was, *b = (const uint32_t *)now; int32_t n = 0; static const int top[4] = {0, 6, 14, 20};
    static Cell old[H][W]; memcpy(old, p.art, sizeof old); static bool und[H]; for (int r = 0; r < H; r++) und[r] = r && under(p, r);
    for (int r = 0; r < H; r++) for (int c = 0; c < W; c++) {
        bool low = und[r] && old[r - 1][c].fl & TALL, dbl = low || (!und[r] && old[r][c].fl & TALL);
        for (int k = 0; k < 6; k++) {
            int y0 = top[k / 2], y1 = top[k / 2 + 1], cnt[8] = {0}, ch = 0, all = 0; bool mid = false; if (dbl && low) continue;
            if (dbl) { y0 *= 2; y1 *= 2; }
            for (int y = y0; y < y1; y++) for (int x = k % 2 * 6; x < k % 2 * 6 + 6; x++) {
                int yy = r * CH + y; if (yy >= H * CH) continue;
                size_t i = (size_t)yy * (W * CW) + c * CW + x; all++; if (a[i] == b[i]) continue;
                ch++; cnt[b[i] >> 24 < 128 ? 0 : nearest(b[i])]++; if ((y == (y0 + y1) / 2 || y == (y0 + y1) / 2 - 1) && (x % 6 == 2 || x % 6 == 3)) mid = true;
            }
            if (!ch || (!mid && ch * 3 < all)) continue;
            sixel(p, c, r, k, (int)(std::max_element(cnt, cnt + 8) - cnt)); n++;
        }
    }
    if (p.manual) read_back(p);
    return n;
}

// ------------------------------------------------------------------ files

namespace ttx {
inline std::string key(const Page &p, const char *k) { // a value of the page's own text (PN, SC, FL)
    std::string t = ";" + p.meta, w = ";" + std::string(k) + "="; size_t i = t.find(w); if (i == std::string::npos) return "";
    i += w.size(); return t.substr(i, t.find(';', i) - i);
}
inline void put_key(Page &p, const std::string &k, const std::string &v) {
    std::string t = ";" + p.meta, w = ";" + k + "="; size_t i = t.find(w); if (i != std::string::npos) t.erase(i, t.find(';', i + 1) - i);
    p.meta = t.substr(1); if (v.size()) p.meta += k + "=" + v + ";";
}
inline int number(const Page &p) { int n = (int)strtol(key(p, "PN").c_str(), nullptr, 16); return n >= 0x100 && n <= 0x8FF ? n : 0x100; } // 100 - 8FF
inline const unsigned char *ham() { static const unsigned char h[17] = {0x15, 0x02, 0x49, 0x5E, 0x64, 0x73, 0x38, 0x2F, 0xD0, 0xC7, 0x8C, 0x9B, 0xA1, 0xB6, 0xFD, 0xEA, 0}; return h; }
inline int unham(int b) { for (int k = 0; k < 16; k++) { int d = ham()[k] ^ (b & 255), n = 0; while (d) { n += d & 1; d >>= 1; } if (n < 2) return k; } return -1; }
inline char odd(int v) { int n = 0; v &= 127; for (int i = 0; i < 7; i++) n += v >> i & 1; return (char)(n & 1 ? v : v | 128); }
inline const char *b64() { return "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_"; }
inline std::vector<std::string> split(const std::string &s, char c) { std::vector<std::string> v(1); for (char k : s) if (k == c) v.push_back(""); else v.back() += k; return v; }
struct Raw { unsigned char code[H][W]; int set; std::string pn, sc, fl; std::vector<std::vector<int> > x26, x28; Raw() : set(0) { memset(code, 32, sizeof code); } }; // x26 / x28: such a packet's number, then its 13 triplets
// 18 bits with the Hamming code that puts one wrong bit right, 24 bits; and back (-1 = more than one).
inline int ham24(int v) {
    int b[25] = {0}, k = 0; for (int i = 3; i < 24; i++) if (i & (i - 1)) b[i] = v >> k++ & 1;
    for (int p = 1; p < 24; p *= 2) { int x = 1; for (int i = 1; i < 24; i++) if (i & p && i != p) x ^= b[i]; b[p] = x; }
    int x = 1; for (int i = 1; i < 24; i++) x ^= b[i]; b[24] = x; int o = 0; for (int i = 1; i < 25; i++) o |= b[i] << (i - 1); return o;
}
inline int unham24(int w) {
    int b[25], bad = 0, all = 0; for (int i = 1; i < 25; i++) { b[i] = w >> (i - 1) & 1; all ^= b[i]; }
    for (int p = 1; p < 24; p *= 2) { int x = 0; for (int i = 1; i < 24; i++) if (i & p) x ^= b[i]; if (!x) bad |= p; }
    if (bad) { if (all || bad > 23) return -1; b[bad] ^= 1; }
    int v = 0, k = 0; for (int i = 3; i < 24; i++) if (i & (i - 1)) v |= b[i] << k++; return v;
}
// The page's level 2.5 as packets: X/28/0 (colours, screen, side panels), X/26 (orders).
inline void enhanced(const Page &p, std::vector<std::vector<int> > &x26, std::vector<int> &x28) {
    std::vector<bool> b(234, false); size_t at = 0; auto put = [&](int v, int n) { for (int i = 0; i < n; i++) b[at++] = v >> i & 1; };
    put(0, 4); put(0, 3); put(p.set, 7); put(0, 7); put(p.side > 0, 1); put(p.side > 0, 1); put(1, 1); put(8, 4); // (both panels, 8 columns of the 16, their status at level 2.5)
    for (int k = 0; k < 16; k++) { int c = p.clut[k & 7]; put(c >> 8 & 15, 4); put(c >> 4 & 15, 4); put(c & 15, 4); } // (CLUT 2, and 3 the same)
    put(16 + p.around, 5); put(16 + p.around, 5); put(0, 1); put(6, 3); // (fg and bg out of CLUT 2)
    x28.assign(1, 0); for (int i = 0; i < 13; i++) { int v = 0; for (int k = 0; k < 18; k++) v |= (int)b[(size_t)(i * 18 + k)] << k; x28.push_back(v); }
    std::vector<Order> o; orders(p, &o); if (o.empty()) return;
    for (size_t i = 0; i < o.size() || i % 13; i++) { // (what is left of the last packet: the end mark)
        if (i % 13 == 0) { x26.push_back(std::vector<int>(1, (int)(i / 13))); }
        Order q = {63, 31, 7}; if (i < o.size()) { q = o[i]; if (q.mode == 0 || q.mode == 3) q.data = (unsigned char)(16 + q.data); } x26.back().push_back(q.at | q.mode << 6 | q.data << 11);
    }
}
// ... and read: what X/28 and X/26 say, into the page (its codes are there).
inline void enhance(Page &p, const Raw &r) {
    for (const std::vector<int> &x : r.x28) if (x[0] == 0 || x[0] == 4) {
        size_t at = 0; auto get = [&](int n) { int v = 0; for (int i = 0; i < n; i++, at++) v |= (x[1 + at / 18] >> (at % 18) & 1) << i; return v; };
        if (get(4)) { continue; }
        at = 21; int left = get(1), right = get(1); get(1); get(4); int map[2][8], how; for (int k = 0; k < 16; k++) { int a = get(4), b = get(4), c = get(4); map[k / 8][k % 8] = a << 8 | b << 4 | c; }
        int screen = get(5); get(5); get(1); how = get(3); static const int fromFg[8] = {0, 0, 0, 1, 1, 2, 2, 2}; p.level = 1;
        int t = fromFg[how]; if (t > 1) memcpy(p.clut, map[t - 2], sizeof p.clut); else if (t == 1) { static const int half[8] = {0x000, 0x700, 0x070, 0x770, 0x007, 0x707, 0x077, 0x777}; memcpy(p.clut, half, sizeof half); }
        p.around = screen & 7; p.side = left || right ? 8 : 0;
    }
    if (r.x26.empty()) return;
    p.level = 1; Shown s[H][W]; int row = 0, col = 0; bool more = true; std::vector<std::vector<int> > v = r.x26; std::sort(v.begin(), v.end()); static int fg[H][W], bg[H][W], ch[H][W]; memset(fg, -1, sizeof fg); memset(bg, -1, sizeof bg); memset(ch, -1, sizeof ch);
    for (const std::vector<int> &x : v) for (size_t i = 1; i < x.size() && more; i++) {
        if (x[i] < 0) { continue; }
        int a = x[i] & 63, m = x[i] >> 6 & 31, d = x[i] >> 11 & 127;
        if (a >= 40) { if (m == 31) more = false; else if (m == 4 || m == 1) { row = a == 40 ? 24 : a - 40; col = m == 4 ? d : 0; } else if (m == 7) { row = 0; col = 8; } continue; }
        col = a; if (m == 0) fg[row][col] = d & 7; else if (m == 3) bg[row][col] = d & 7; else if (m == 1) ch[row][col] = 256 + d; else if (m == 9 || m == 16) ch[row][col] = d;
    }
    show(p.code, s);
    for (int y = 0; y < H; y++) { int f = -1, b = -1; for (int c = 0; c < W; c++) {
        int was = c ? p.code[y][c - 1] : 32, now = p.code[y][c]; if ((was && was < 8) || (was > 16 && was < 24)) f = -1; if (now == 0x1C || now == 0x1D) b = -1;
        if (fg[y][c] >= 0) { f = fg[y][c]; }
        if (bg[y][c] >= 0) { b = bg[y][c]; }
        const Shown &o = s[y][c]; int k = ch[y][c]; if (o.half) continue;
        if (k < 0 && (f < 0 || f == o.fg) && (b < 0 || b == o.bg)) continue;
        Page::Extra &e = p.ex[y][c]; e.fg = (unsigned char)(f < 0 ? o.fg : f); e.bg = (unsigned char)(b < 0 ? o.bg : b); if (k < 0) { e.on = o.kind == 1 ? 1 : 2; e.v = o.kind ? o.v : 0; } else if (k < 256 && k > 32) { e.on = 1; e.v = (unsigned char)k; } else { e.on = 2; e.v = (unsigned char)(k < 256 ? 0 : bits(k & 127)); }
    } }
}

inline bool from_link(const std::string &t, std::vector<Raw> &v) { // ...#0:base64 of 25 x 40 x 7 bits
    size_t i = t.find("edit.tf/#"); i = i == std::string::npos ? t.find('#') : i + 8; i = i == std::string::npos ? 0 : i + 1; size_t c = t.find(':', i); if (c == std::string::npos || c - i > 2) return false;
    Raw r; r.set = (int)strtol(t.substr(i, c - i).c_str(), nullptr, 16) & 7; int bit = 0, n = 0;
    for (size_t k = c + 1; k < t.size() && n < H * W * 7; k++) {
        const char *q = strchr(b64(), t[k]); if (!q || !t[k]) break;
        int d = (int)(q - b64()); for (int j = 5; j >= 0 && n < H * W * 7; j--, n++) { bit = bit << 1 | (d >> j & 1); if (n % 7 == 6) { r.code[n / 7 / W][n / 7 % W] = (unsigned char)(bit & 127); bit = 0; } }
    }
    if (n < 24 * W * 7) return false;
    v.push_back(r); return true;
}
inline bool from_tti(const std::string &t, std::vector<Raw> &v) {
    Raw r; bool any = false, open = false;
    for (std::string l : split(t, '\n')) {
        while (l.size() && l.back() == '\r') l.erase(l.size() - 1);
        std::string k = l.substr(0, 3), a = l.size() > 3 ? l.substr(3) : "";
        if (k == "PN,") { if (open && any) v.push_back(r); r = Raw(); any = false; open = true; r.pn = a.substr(0, 3); }
        else if (k == "SC,") r.sc = a;
        else if (k == "PS,") { int p = (int)strtol(a.c_str(), nullptr, 16); r.set = (p & 0x80 ? 4 : 0) | (p & 0x100 ? 2 : 0) | (p & 0x200 ? 1 : 0); }
        else if (k == "FL,") r.fl = a;
        else if (k == "OL,") {
            size_t q = a.find(','); int row = atoi(a.c_str()), c = 0; if (q == std::string::npos || row < 0) continue;
            if ((row == 26 || row == 28) && a.size() > q + 39) { std::vector<int> x(1, a[q + 1] & 15); for (size_t i = 0; i < 13 && q + 4 + i * 3 < a.size(); i++) x.push_back((a[q + 2 + i * 3] & 63) | (a[q + 3 + i * 3] & 63) << 6 | (a[q + 4 + i * 3] & 63) << 12); if (x.size() == 14) (row == 26 ? r.x26 : r.x28).push_back(x); }
            if (row >= H) continue;
            any = true; for (size_t i = q + 1; i < a.size() && c < W; i++) { int x = (unsigned char)a[i]; if (x == 27 && i + 1 < a.size()) x = (unsigned char)a[++i] & 31; else if (x == 27) break; r.code[row][c++] = (unsigned char)(x & 127); }
        }
    }
    if (any) v.push_back(r);
    return !v.empty();
}
inline bool from_t42(const std::string &t, std::vector<Raw> &v) {
    if (t.size() < 42 || t.size() % 42) return false;
    int at[8]; for (int &m : at) m = -1;
    for (size_t p = 0; p < t.size(); p += 42) {
        const unsigned char *b = (const unsigned char *)t.data() + p; int a = unham(b[0]), y = unham(b[1]); if (a < 0 || y < 0) continue;
        int mag = a & 7, row = a >> 3 | y << 1; b += 2;
        if (!row) {
            int h[8]; bool ok = true; for (int i = 0; i < 8; i++) { h[i] = unham(b[i]); ok &= h[i] >= 0; } if (!ok) continue;
            if (h[0] == 15 && h[1] == 15) { at[mag] = -1; continue; } // (a header that only fills time)
            Raw r; char s[16]; snprintf(s, sizeof s, "%X%X%X", mag ? mag : 8, h[1], h[0]); r.pn = s; snprintf(s, sizeof s, "%X%X%X%X", h[5] & 3, h[4], h[3] & 7, h[2]); r.sc = s;
            r.set = (h[7] & 2 ? 4 : 0) | (h[7] & 4 ? 2 : 0) | (h[7] & 8 ? 1 : 0); for (int c = 8; c < W; c++) r.code[0][c] = b[c] & 127;
            at[mag] = -1; for (size_t i = 0; i < v.size(); i++) if (v[i].pn == r.pn && v[i].sc == r.sc) { at[mag] = (int)i; r.fl = v[i].fl; memcpy(r.code[1], v[i].code[1], (H - 1) * W); v[i] = r; } // (sent again)
            if (at[mag] < 0) { at[mag] = (int)v.size(); v.push_back(r); }
        } else if (at[mag] >= 0 && row < H) for (int c = 0; c < W; c++) v[at[mag]].code[row][c] = b[c] & 127;
        else if (at[mag] >= 0 && (row == 26 || row == 28)) {
            std::vector<int> x(1, unham(b[0])); for (int i = 0; i < 13; i++) x.push_back(unham24(b[1 + i * 3] | b[2 + i * 3] << 8 | b[3 + i * 3] << 16)); if (x[0] >= 0 && (row == 26 || std::find(x.begin(), x.end(), -1) == x.end())) (row == 26 ? v[at[mag]].x26 : v[at[mag]].x28).push_back(x);
        } else if (at[mag] >= 0 && row == 27 && unham(b[0]) == 0) {
            std::string f; for (int i = 0; i < 6; i++) { int h[6]; bool ok = true; for (int j = 0; j < 6; j++) { h[j] = unham(b[1 + i * 6 + j]); ok &= h[j] >= 0; } int m = ok ? mag ^ ((h[3] >> 3) | (h[5] >> 2 & 3) << 1) : 0; char s[8]; if (!ok || (h[0] == 15 && h[1] == 15)) snprintf(s, sizeof s, "8FF"); else snprintf(s, sizeof s, "%X%X%X", m ? m : 8, h[1], h[0]); f += (i ? "," : "") + std::string(s); }
            v[at[mag]].fl = f;
        }
    }
    return !v.empty();
}
inline bool from_raw(const std::string &t, std::vector<Raw> &v) {
    size_t at = t.size() >= 6 + 24 * W && !t.compare(0, 6, std::string("\xFE\x01\x09\0\0\0", 6)) ? 6 : 0; // Softel's .ep1: six bytes before the page, two after it
    if (t.size() < 24 * W || t.size() > 1100) return false;
    Raw r; size_t n = std::min(t.size() - at, (size_t)(H * W)); for (size_t i = 0; i < n; i++) r.code[i / W][i % W] = (unsigned char)t[at + i] & 127;
    v.push_back(r); return true;
}
} // namespace ttx

// The pages in file (or edit.tf link) t: page which (from 0) becomes the page. Returns how many there are.
inline int32_t ttx_import(const char *t, int32_t len, int32_t which) {
    using namespace ttx; std::string s(t, len); std::vector<Raw> v;
    if (s.find("\nOL,") != std::string::npos || s.compare(0, 3, "OL,") == 0) from_tti(s, v); else if (!from_t42(s, v) && !from_link(s, v)) from_raw(s, v);
    if (v.empty() || which < 0 || which >= (int)v.size()) return (int32_t)v.size();
    Page &p = pg(); wipe(p); const Raw &r = v[which]; memcpy(p.code, r.code, sizeof p.code); p.set = r.set; put_key(p, "PN", r.pn); put_key(p, "SC", r.sc); put_key(p, "FL", r.fl); enhance(p, r); read_back(p); settle(p); return (int32_t)v.size();
}
// The page as 1 an edit.tf link, 2 .tti, 3 .t42, 4 raw codes: its length (then ttx_text). Page sub (from 0) of many
// (.tti, .t42: a carousel): more = go on after the ones before it.
inline int32_t ttx_export(int32_t kind, int32_t sub, int32_t many, int32_t more) {
    using namespace ttx; Page &p = pg(); std::string &o = out(); static std::string kept; if (!more) kept.clear(); char b[64]; int pn = number(p); std::string l;
    int sc = many > 1 ? (sub + 1) / 10 * 16 + (sub + 1) % 10 : (int)strtol(key(p, "SC").c_str(), nullptr, 16) & 0x3F7F;
    std::vector<std::vector<int> > x26; std::vector<int> x28; if (p.level) enhanced(p, x26, x28);
    if (kind == 1) { snprintf(b, sizeof b, "https://edit.tf/#%X:", p.set); l = b; int d = 0, n = 0; for (int i = 0; i < H * W * 7; i++) { d = d << 1 | (p.code[i / 7 / W][i / 7 % W] >> (6 - i % 7) & 1); if (++n == 6) { l += b64()[d]; d = n = 0; } } if (n) l += b64()[d << (6 - n)]; }
    else if (kind == 2) {
        if (!more) l = "DE,DRAW\r\n";
        snprintf(b, sizeof b, "PN,%03X%02X\r\nSC,%04X\r\n", pn, many > 1 ? sc : 0, sc); l += b; if (many > 1) l += "CT,8,T\r\n";
        snprintf(b, sizeof b, "PS,%04X\r\n", 0x8000 | (p.set & 4 ? 0x80 : 0) | (p.set & 2 ? 0x100 : 0) | (p.set & 1 ? 0x200 : 0)); l += b;
        for (int k = 0; k < 2; k++) for (const std::vector<int> &x : k ? x26 : std::vector<std::vector<int> >(p.level, x28)) { l += k ? "OL,26," : "OL,28,"; l += (char)(64 | x[0]); for (int i = 1; i < 14; i++) for (int j = 0; j < 18; j += 6) l += (char)(64 | (x[i] >> j & 63)); l += "\r\n"; }
        for (int r = 0; r < H; r++) {
            int e = W; while (e && p.code[r][e - 1] == 32) e--; if (!e) continue;
            snprintf(b, sizeof b, "OL,%d,", r); l += b; for (int c = 0; c < W; c++) { int v = p.code[r][c]; if (v < 32) { l += '\x1b'; l += (char)(v + 64); } else l += (char)v; } l += "\r\n";
        }
        if (key(p, "FL").size()) l += "FL," + key(p, "FL") + "\r\n";
    } else if (kind == 3) {
        int mag = (pn >> 8) & 7; auto row = [&](int y) { l += (char)ham()[mag | (y & 1) << 3]; l += (char)ham()[y >> 1]; };
        row(0); int h[8] = {pn & 15, pn >> 4 & 15, sc & 15, (sc >> 4 & 7) | 8, sc >> 8 & 15, sc >> 12 & 3, 0, (p.set & 4 ? 2 : 0) | (p.set & 2 ? 4 : 0) | (p.set & 1 ? 8 : 0)}; for (int v : h) l += (char)ham()[v]; // (C4: the old page away)
        for (int c = 8; c < W; c++) l += odd(p.code[0][c]);
        for (int k = 0; k < 2; k++) for (const std::vector<int> &x : k ? x26 : std::vector<std::vector<int> >(p.level, x28)) { row(k ? 26 : 28); l += (char)ham()[x[0]]; for (int i = 1; i < 14; i++) { int w = ham24(x[i]); l += (char)(w & 255); l += (char)(w >> 8 & 255); l += (char)(w >> 16 & 255); } }
        for (int r = 1; r < H; r++) { int e = W; while (e && p.code[r][e - 1] == 32) e--; if (!e) continue; row(r); for (int c = 0; c < W; c++) l += odd(p.code[r][c]); }
        std::vector<std::string> f = split(key(p, "FL"), ','); if (f.size() > 1) {
            row(27); l += (char)ham()[0]; for (int i = 0; i < 6; i++) { int q = i < (int)f.size() ? (int)strtol(f[i].c_str(), nullptr, 16) : 0x8FF; if (q < 0x100 || q > 0x8FF) q = 0x8FF; int m = (q >> 8 & 7) ^ mag; int k[6] = {q & 15, q >> 4 & 15, 15, 7 | (m & 1) << 3, 15, 3 | (m >> 1) << 2}; for (int v : k) l += (char)ham()[v]; }
            l += (char)ham()[15]; l += '\0'; l += '\0'; l.resize((l.size() + 41) / 42 * 42, 0);
        }
    } else for (int i = 0; i < H * W; i++) l += (char)p.code[i / W][i % W];
    kept += l; o = kept; return (int32_t)o.size();
}
// A value of the page (PN number, SC sub code, FL six links): set 1 = v is it now; its text after (ttx_text).
inline int32_t ttx_key(const char *k, const char *v, int32_t set) { using namespace ttx; if (set) put_key(pg(), k, v); out() = key(pg(), k); return (int32_t)out().size(); }
// An 80 x 75 picture as sixels, dithered by dith % (0 = the nearest colours). Only what is opaque.
inline void ttx_picture(uintptr_t src, int32_t dith) {
    using namespace ttx; Page &p = pg(); const uint32_t *s = (const uint32_t *)src; std::vector<double> e(82 * 77 * 3, 0.0);
    for (int y = 0; y < 75; y++) for (int x = 0; x < 80; x++) {
        uint32_t c = s[y * 80 + x]; if (c >> 24 < 128) continue;
        double v[3]; uint32_t q = 0xFF000000u; for (int j = 0; j < 3; j++) { v[j] = (c >> (16 - 8 * j) & 255) + e[(y * 82 + x + 1) * 3 + j]; q |= (uint32_t)std::max(0.0, std::min(255.0, v[j])) << (16 - 8 * j); }
        int k = nearest(q); uint32_t g = rgb(k);
        for (int j = 0; j < 3; j++) { double d = (v[j] - (g >> (16 - 8 * j) & 255)) * dith / 100; e[(y * 82 + x + 2) * 3 + j] += d * 7 / 16; e[((y + 1) * 82 + x) * 3 + j] += d * 3 / 16; e[((y + 1) * 82 + x + 1) * 3 + j] += d * 5 / 16; e[((y + 1) * 82 + x + 2) * 3 + j] += d / 16; }
        sixel(p, x / 2, y / 3, y % 3 * 2 + x % 2, k);
    }
}
// A picture of any size as sixels: fitted into the page, its middle; every sixel the mean of what it covers.
inline void ttx_from(uintptr_t src, int32_t w, int32_t h, int32_t dith) {
    const uint32_t *s = (const uint32_t *)src; static uint32_t o[80 * 75]; static const int top[4] = {0, 6, 14, 20}; if (w < 1 || h < 1) return;
    double z = std::max(w / 480.0, h / 500.0), ox = (w - 480 * z) / 2, oy = (h - 500 * z) / 2;
    for (int y = 0; y < 75; y++) for (int x = 0; x < 80; x++) {
        int y0 = y / 3 * 20 + top[y % 3], y1 = y / 3 * 20 + top[y % 3 + 1], X0 = (int)std::floor(ox + x * 6 * z), X1 = std::max(X0 + 1, (int)std::floor(ox + (x + 1) * 6 * z)), Y0 = (int)std::floor(oy + y0 * z), Y1 = std::max(Y0 + 1, (int)std::floor(oy + y1 * z));
        double v[4] = {0, 0, 0, 0}; int n = 0; for (int j = Y0; j < Y1; j++) for (int i = X0; i < X1; i++) { n++; if (i < 0 || j < 0 || i >= w || j >= h) continue; uint32_t c = s[(size_t)j * w + i]; double a = (c >> 24) / 255.0; v[3] += a; for (int k = 0; k < 3; k++) v[k] += a * (c >> (16 - 8 * k) & 255); }
        uint32_t q = 0; if (v[3] * 2 >= n) { q = 255; for (int k = 0; k < 3; k++) q = q << 8 | (uint32_t)(v[k] / v[3] + .5); } o[y * 80 + x] = q;
    }
    ttx_picture((uintptr_t)o, dith);
}
// Level 2.5 on (1) / off (0); -1 = is it? Colour i of its 8 as 0RGB, the colour around (i 8), side panels (i 9): v -1 = ask.
inline int32_t ttx_level(int32_t v) { ttx::Page &p = ttx::pg(); if (v >= 0 && (v != 0) != (p.level != 0)) { p.level = v != 0; if (!v) memset(p.ex, 0, sizeof p.ex); } return p.level; }
inline int32_t ttx_own(int32_t i, int32_t v) { ttx::Page &p = ttx::pg(); int &q = i == 9 ? p.side : i == 8 ? p.around : p.clut[i & 7]; if (v >= 0) q = i == 9 ? (v ? 8 : 0) : i == 8 ? v & 7 : v & 0xFFF; return q; }
inline int32_t ttx_extras() { return ttx::pg().extras; } // orders used, of 208
inline uint32_t ttx_rgb(int32_t c) { return ttx::rgb(c & 7); }
inline int32_t ttx_near(uint32_t c) { return ttx::nearest(c); }
inline void ttx_dot(int32_t x, int32_t y, int32_t c) { if (x >= 0 && y >= 0) ttx::sixel(ttx::pg(), x / 2, y / 3, y % 3 * 2 + x % 2, c & 7); } // one of the 80 x 75
inline void ttx_pen(int32_t fl) { ttx::pen() = fl; }
inline void ttx_side(int32_t on) { ttx::aside() = on ? 1 : 0; }
// The page as 240000 bytes, a colour (0 - 7) each: for a GIF.
inline void ttx_pixels(char *dst, int32_t phase) { static std::vector<uint32_t> v(240000); ttx_image((uintptr_t)v.data(), phase, 0, 0); for (size_t i = 0; i < v.size(); i++) dst[i] = (char)ttx::nearest(v[i]) & 7; }
// Clashes put right: 1 the picture takes what teletext shows, 2 the cell keeps to the two colours it has there,
// 3 the cell before a clash gives way to the code. Returns the clashes left.
inline int32_t ttx_fix(int32_t how) {
    using namespace ttx; Page &p = pg(); if (how == 1) { for (int k = 0; k < 4 && settle(p); k++) ttx_accept(-1, 0); return settle(p); }
    int left = settle(p); for (int round = 0; round < 6 && left; round++) {
        static Shown s[H][W]; show(p, s); static unsigned char was[H][W]; memcpy(was, p.clash, sizeof was);
        for (int r = 0; r < H; r++) for (int c = 0; c < W; c++) if (was[r][c]) {
            Cell &a = p.art[r][c]; const Shown &q = s[r][c];
            if (how == 2) { if (a.ch > 32) { a.c[0] = q.fg; a.c[1] = q.bg; } else for (int i = 0; i < 6; i++) if (a.c[i] != q.bg) a.c[i] = a.c[i] == 0 && q.bg ? q.bg : q.fg; touch(p, r); }
            else if (c && !(c > 1 && was[r][c - 1])) { Cell &z = p.art[r][c - 1]; int bg = s[r][c - 1].bg, fl = z.fl & TALL; memset(&z, 0, sizeof z); memset(z.c, bg, 6); z.fl = (unsigned char)fl; touch(p, r); }
        }
        left = settle(p);
    }
    return left;
}
#endif
