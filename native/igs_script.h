// igs_script.h - reads and draws IGS, Instant Graphics and Sound (Larry G. Mears' Instant Graphics! for the
// Atari ST, 1988 - 2025; the language as PLANS/IGS-REFERENCE.md has it, up to version 2.21). TOOLS/IGS-LAYER feeds it.
//   the items    igs_load cuts a script into its commands and the text between them: every byte belongs to
//                one, so what nobody edits is written back as it was
//   the screen   igs_still runs it to the finished picture; igs_play_begin / igs_play_to run it against a
//                clock, at a modem's speed or at once (what came in early waits, so the tempo stays)
//   the sounds   what b, n and N play, with its time (native/igs_sound.h makes the samples)
// The screen holds the numbers of the ST's colour registers; a pen is a register by pen_reg. Curves are polygons
// and lines are laid with whole numbers, as the ST's VDI did it, so that outlines meet and floods stay inside.
// Patterns and letters are DRAW's own. DEV/vector/unit.cpp tests it, DEV/igs/compare.cpp looks at other readers' pictures.
#ifndef DRAW_IGS_SCRIPT_H
#define DRAW_IGS_SCRIPT_H
#include <algorithm>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <string>
#include <vector>

namespace igs {

// ------------------------------------------------------------------ the items

// A number that is not one yet: its kind above bit 20, its n below.
enum { T_RAND1 = 1, T_RAND2, T_X, T_Y, T_PLUS, T_MINUS, T_FROM, T_MATH };
inline int tagged(int t, int n) { return t << 20 | (n & 0xFFFF); }

struct Item {
    int at, len;            // its bytes
    char kind;              // 'T' text, 'C' a command, '?' not one
    unsigned char cmd;      // its letter
    bool head, chained;     // begins with G#; the next one goes on from it
    bool odd;               // something in it is not as it should be (read all the same)
    std::vector<int> a;     // its numbers (X: the first is which one)
    std::string s;          // W's text, raw bytes, a loop's commands
    char mode;              // & : how it goes (, | @)
    std::vector<std::string> texts; // & with W@: a text a pass
};

inline bool known(int c) { return c && strchr("ABCDEFGHIJKLMNOPQRSTUVWXYZbcdfgiklmnpqrstvwz&<?", c) != 0; }

// How many numbers c takes, as far as the ones read so far say.
inline int arity(int c, const std::vector<int> &a) {
    int n = (int)a.size(), k = n ? a[0] : 0;
    switch (c) {
        case 'I': case 'g': case 'M': case 'H': case 's': case 'r': case 'k': case 'v': case 'w': case 'l': case 'd': case 't': case 'q': return 1;
        case 'R': case 'C': case 'P': case 'D': case 'F': case 'c': case 'p': case 'm': case 'i': case 'W': return 2;
        case 'A': case 'E': case 'O': case '<': return 3;
        case 'S': case 'L': case 'Z': case 'Q': return 4;
        case 'B': case 'U': case 'K': case 'V': return 5;
        case 'J': case 'Y': case 'n': return 6;
        case 'T': return !n ? 1 : k == 1 || k == 2 ? 3 : 1;
        case 'z': case 'f': return !n ? 1 : 1 + 2 * std::min(128, std::max(c == 'z' ? 2 : 1, k));
        case 'b': return !n ? 1 : k == 20 ? 7 : k == 22 || k == 23 ? 2 : 1;
        case 'N': return !n ? 1 : k == 0 || k == 1 || k == 3 || k == 4 ? 2 : k == 6 ? 3 : 1;
        case '?': return !n ? 1 : k == 1 || k == 2 ? 2 : 1;
        case 'G': return n < 2 ? 2 : k == 1 ? 6 : k == 2 ? 4 : 8;
        case '&': return 4; // (the rest is read by hand)
        case 'X':
            if (!n) return 1;
            switch (k) {
                case 0: case 12: return 6;
                case 1: case 10: case 11: return k == 11 && n > 1 && a[1] == 0 ? 4 : 3;
                case 2: return n > 2 && a[1] == a[2] ? 4 : 3;
                case 3: return n < 2 ? 2 : a[1] == 1 ? 3 : a[1] == 2 ? 4 : 2;
                case 4: return n < 2 ? 2 : a[1] < 48 ? 7 : 2;
                case 5: return n < 2 ? 2 : a[1] == 2 || a[1] == 3 ? 4 : 2;
                case 6: case 7: case 9: case 14: return 2;
                case 8: return 5;
                case 13: return n < 2 ? 2 : a[1] == 0 || a[1] == 6 ? 4 : a[1] < 6 ? 5 : n > 2 && a[2] ? 6 : 4;
                case 15: return 10;
            }
            return 1;
    }
    return 0;
}

struct Reader {
    const std::string &t; size_t p; bool odd;
    explicit Reader(const std::string &src) : t(src), p(0), odd(false) {}
    int c(size_t o = 0) const { return p + o < t.size() ? (unsigned char)t[p + o] : -1; }
    static bool digit(int c) { return c >= '0' && c <= '9'; }
    void ends() { while (c() == 13 || c() == 10) p++; }
    // Whether another command begins here: the numbers before it ran out.
    bool cut() const { return (c() == 'G' && c(1) == '#' && known(c(2))) || (c(1) == '>' && known(c()) && !strchr("xyrR", c())) || c() < 0; }
    int digits() { int v = 0, n = 0; for (ends(); digit(c()); p++, ends()) if (++n < 6) v = v * 10 + c() - '0'; if (n > 4) odd = true; return std::min(v, 32767); }
    int number() {
        ends();
        while (c() == '_') { p++; ends(); } // (the ST drops two bytes, CR and LF: a file may have one)
        if (cut()) { odd = true; return 0; }
        int k = c(), v, tag = 0;
        switch (k) { case 'r': tag = T_RAND1; break; case 'R': tag = T_RAND2; break; case 'x': tag = T_X; break; case 'y': tag = T_Y; break; case '+': tag = T_PLUS; break; case '-': tag = T_MINUS; break; case '!': tag = T_FROM; break; }
        if (tag) p++;
        v = tag && tag < T_PLUS ? 0 : digits();
        if (c() == ']') { p++; tag = T_MATH; }
        if (!cut()) p += p < t.size();
        return tag ? tagged(tag, v) : v;
    }
    std::string till(int end, size_t most) { // (the line ends in it are none)
        std::string s;
        for (; p < t.size(); p++) { int k = c(); if (k == end) { p++; break; } if (k == 13 || k == 10) continue; s += (char)k; if (s.size() >= most) { p++; if (c() == end) p++; break; } }
        return s;
    }
    std::string raw(size_t n) { std::string s = t.substr(std::min(p, t.size()), n); p = std::min(t.size(), p + n); return s; }
};

inline int passes(int from, int to, int step) { step = std::max(1, abs(step)); int d = abs(to - from); return d ? (d + step - 1) / step + 1 : 1; }

inline void command(Reader &r, Item &i) { // after its letter and chain byte
    while ((int)i.a.size() < arity(i.cmd, i.a)) i.a.push_back(r.number());
    int k = i.a.empty() ? 0 : i.a[0], k1 = i.a.size() > 1 ? i.a[1] : 0;
    if (i.cmd == 'W') { i.s = r.till('@', 128); if (i.s.empty()) i.s = "@"; }
    else if (i.cmd == 'N' && i.a.size() == 2) i.s = r.raw(k1);
    else if (i.cmd == '&') {
        r.ends();
        if (r.c() == '>') { r.p++; i.s = r.till('@', 128); } else if (r.c() >= 0) { i.s = std::string(1, (char)r.c()); r.p++; }
        i.mode = r.c() < 0 ? ',' : (char)r.c(); r.p = std::min(r.t.size(), r.p + 1);
        int n = std::min(2048, std::max(1, r.number()));
        for (int q = 0; q < n && !(r.cut() && q); q++) i.a.push_back(r.number());
        if (i.mode == '@' && i.s == "W") for (int q = passes(k, k1, i.a[2]); q > 0 && r.p < r.t.size() && q < 9999; q--) i.texts.push_back(r.till('@', 128));
    } else if (i.cmd == 'X') {
        if (k == 3 && k1 == 2) i.s = r.raw((size_t)std::min(80, std::max(1, i.a[3])) + 1);
        else if (k == 4 && i.a.size() == 7) i.s = r.raw((size_t)std::min(80, std::max(1, i.a[6])) + 1);
        else if (k == 7) for (int y = 0; y < 16; y++) { std::string w = r.till('@', 99); w.resize(16, ' '); i.s += w; }
        else if (k == 9 && k1 == 0) { size_t e = r.t.find("||}", r.p); if (e == std::string::npos) e = r.t.size(); i.s = r.raw(e - r.p); r.p = std::min(r.t.size(), r.p + 3); }
        else if (k == 11 && k1) i.s = r.raw(i.a[2] ? 4000 : 32000);
    }
}

inline void parse(const std::string &t, std::vector<Item> &v) {
    Reader r(t); v.clear();
    while (r.p < t.size()) {
        Item i; i.at = (int)r.p; i.cmd = 0; i.mode = 0; i.head = i.chained = i.odd = false;
        if (r.c() != 'G' || r.c(1) != '#') {
            size_t e = t.find("G#", r.p); if (e == std::string::npos) e = t.size();
            i.kind = 'T'; i.s = t.substr(r.p, e - r.p); r.p = e; i.len = (int)i.s.size(); v.push_back(i); continue;
        }
        r.p += 2; i.head = true;
        for (;;) {
            i.cmd = (unsigned char)std::max(0, r.c()); i.kind = known(i.cmd) ? 'C' : '?'; r.p = std::min(t.size(), r.p + 1);
            i.chained = r.c() == '>'; r.p = std::min(t.size(), r.p + 1); r.odd = false;
            if (i.kind == 'C') command(r, i);
            i.odd = r.odd || i.kind == '?';
            if (i.chained) { // what is left of numbers too many is none; the end of the line ends the chain
                size_t b = r.p; while (Reader::digit(r.c()) || r.c() == ':' || r.c() == ',' || r.c() == ' ') r.p++;
                if (r.p > b) i.odd = true;
                if (r.c() == 13 || r.c() == 10 || r.c() < 0 || (r.c() == 'G' && r.c(1) == '#' && r.c(2) != 13)) { if (r.c() == 13) r.p++; if (r.c() == 10) r.p++; i.chained = false; }
            }
            i.len = (int)r.p - i.at; v.push_back(i);
            if (!v.back().chained) break;
            Item n; n.at = (int)r.p; n.cmd = 0; n.mode = 0; n.head = n.chained = n.odd = false; i = n;
        }
    }
}

// Low (0), medium (1) or high (2): what the script says, or what its coordinates need.
inline int guess(const std::vector<Item> &v) {
    int x = 0, low = 0, all = 0;
    auto see = [&](bool down, int n) { if (down) { all++; low += n > 210; } else x = std::max(x, n); };
    for (const Item &i : v) {
        if (i.kind != 'C') continue;
        if (i.cmd == 'R') return i.a[0] == 1 ? 1 : 0;
        if (i.cmd == '&' && i.a.size() > 4) { // a loop: the points in its groups of numbers
            size_t g = i.s == "J" ? 6 : i.s == "L" || i.s == "Z" ? 4 : i.s == "P" || i.s == "D" ? 2 : 0, c = g == 6 ? 2 : g;
            for (size_t k = 4; g && k < i.a.size(); k++) if ((k - 4) % g < c && i.a[k] < 700) see((k - 4) % g & 1, i.a[k]);
            if (i.s == "W") for (size_t k = 4; k < i.a.size(); k += 2) if (int by = i.a[k] >> 20; by == 3 || by == 4) { // text at x (or y): from the loop's start to its last step
                int last = i.a[0] + (i.a[1] < i.a[0] ? -1 : 1) * std::max(1, abs(i.a[2])) * (passes(i.a[0], i.a[1], i.a[2]) - 1);
                for (int at : {i.a[0], last}) if (at < 700) see(false, at);
            }
            continue;
        }
        size_t from = 0, n = 0;
        if (strchr("PDFWOQKJVY", i.cmd)) n = 2; else if (strchr("LZBU", i.cmd)) n = 4; else if (i.cmd == 'z' || i.cmd == 'f') { from = 1; n = i.a.size() - 1; } else if (i.cmd == 'G') { from = 2; n = i.a.size() - 2; }
        for (size_t k = 0; k < n && from + k < i.a.size(); k++) if (i.a[from + k] < 700) see(k & 1, i.a[from + k]);
    }
    return low * 8 > all ? 2 : x > 335 ? 1 : 0; // (some shapes of a 200 line picture hang out below)
}

// ------------------------------------------------------------------ the screen

struct Sound { double t; int kind; std::vector<int> a; std::string s; }; // kind: 'b' 'n' 'N' with its numbers, at t seconds
struct Fill { unsigned short row[16]; int high; };
struct Pt { int x, y; };

struct Zone { int id, x1, y1, x2, y2; std::string s; }; // X 4: what a click there sends

struct State {
    int res, w, h, planes;
    std::vector<Zone> zones; bool loopback;     // loopback: what a zone sends comes back as commands
    std::vector<unsigned char> px, mem[2];      // registers
    int reg[16], first[16];                     // 0RGB, 0 - 7 each; the ones X 8 kept
    int pen[4], mode, mtype, msize, ltype, lwide, lend, urow; // pens: marker, line, fill, text
    int fkind, findex; bool border;
    int effects, points, turn;
    int dx, dy;                                 // the draw-to point
    int scale, sw, sh;
    Fill user[8];
    int lo[2], hi[2]; uint32_t seed; bool cycle; int cyclepen;
    int gx0[2], gy0[2], gx1[2], gy1[2], route, twice;
    int math[128];
    int cx, cy, fg, bg, sx, sy; bool rev, wrap, saved; int esc, e1; // the text console
    std::string bytes;                          // what N and X 9 loaded
    std::string text;                           // the last W's
    bool drew;
    std::vector<Sound> sounds;
};
inline State &st() { static State s; return s; }

inline const int *pen_reg() { static const int r[16] = {0, 15, 1, 2, 4, 6, 3, 5, 7, 8, 9, 10, 12, 14, 11, 13}; return r; }
inline int reg_of(int pen) {
    State &s = st(); pen &= 15;
    if (s.planes == 4) return pen_reg()[pen];
    if (s.planes == 1) return pen ? 1 : 0;
    return pen == 1 || pen > 3 ? 3 : pen ? pen - 1 : 0;
}
inline void palette(int which) { // 1, 3 the VDI's (the desktop's), 2 IG's: by pen
    static const int vdi[16] = {0x777, 0, 0x700, 0x070, 0x007, 0x077, 0x770, 0x707, 0x555, 0x333, 0x733, 0x373, 0x337, 0x377, 0x773, 0x737},
                     ig[16] = {0x777, 0, 0x700, 0x070, 0x007, 0x077, 0, 0x770, 0x546, 0x532, 0x743, 0x043, 0x333, 0x134, 0x030, 0x210};
    State &s = st();
    for (int i = (s.planes == 4 ? 16 : 1 << s.planes) - 1; i >= 0; i--) s.reg[reg_of(i)] = (which == 2 ? ig : vdi)[i];
}
inline uint32_t rgb(int v) { auto l = [](int k) { return (uint32_t)((k & 7) * 255 * 2 + 7) / 14; }; return 0xFF000000u | l(v >> 8) << 16 | l(v >> 4) << 8 | l(v); }

inline void user_default(int k) { // a set of our own: eight weaves
    Fill &f = st().user[k]; f.high = 16;
    for (int y = 0; y < 16; y++) { int b = 0; for (int x = 0; x < 16; x++) { int on = k == 0 ? ((x ^ y) & 4) != 0 : k == 1 ? (x * y) % 5 == 0 : k == 2 ? ((x + y * 3) & 7) < 3 : k == 3 ? (abs(x - 8) + abs(y - 8)) % 6 < 2 : k == 4 ? (x & y) == 0 : k == 5 ? ((x >> 1) + (y >> 1)) % 3 == 0 : k == 6 ? ((x + 5 * y) & 15) < 8 : (x + 3 * y) % 7 < 3; b = b << 1 | on; } f.row[y] = (unsigned short)b; }
}
inline void attributes() {
    State &s = st(); for (int i = 0; i < 4; i++) s.pen[i] = 1;
    s.mode = 1; s.mtype = 1; s.msize = 1; s.ltype = 1; s.lwide = 1; s.lend = 0; s.urow = 0; s.fkind = 1; s.findex = 1; s.border = false; s.effects = 0; s.points = 9; s.turn = 0; s.route = 0; s.twice = 0;
}
inline void size(int res) {
    State &s = st(); s.res = res; s.w = res ? 640 : 320; s.h = res == 2 ? 400 : 200; s.planes = res == 2 ? 1 : res ? 2 : 4;
    s.px.assign((size_t)s.w * s.h, 0); for (int m = 0; m < 2; m++) s.mem[m].assign((size_t)s.w * s.h, 0);
}
inline void fresh(int res) {
    State &s = st(); size(res); attributes(); palette(3); memcpy(s.first, s.reg, sizeof s.first);
    for (int i = 0; i < 8; i++) user_default(i);
    s.dx = s.dy = 0; s.scale = 0; s.sw = s.w; s.sh = s.h; s.lo[0] = s.lo[1] = 0; s.hi[0] = s.hi[1] = 199; s.seed = 20270101; s.cycle = false; s.cyclepen = 0;
    memset(s.gx0, 0, sizeof s.gx0); memset(s.gy0, 0, sizeof s.gy0); memset(s.gx1, 0, sizeof s.gx1); memset(s.gy1, 0, sizeof s.gy1); memset(s.math, 0, sizeof s.math);
    s.cx = s.cy = 0; s.fg = (1 << s.planes) - 1; s.bg = 0; s.sx = s.sy = 0; s.rev = false; s.wrap = true; s.saved = false; s.esc = 0; s.e1 = 0;
    s.bytes.clear(); s.text.clear(); s.drew = false; s.sounds.clear(); s.zones.clear(); s.loopback = false;
}
inline int rnd(int lo, int hi) { State &s = st(); s.seed = s.seed * 1103515245u + 12345u; if (hi < lo) std::swap(lo, hi); return lo + (int)((s.seed >> 16) % (uint32_t)(hi - lo + 1)); }

inline void put(int x, int y, bool on, int reg) { // in the writing mode
    State &s = st(); if (x < 0 || y < 0 || x >= s.w || y >= s.h) return;
    unsigned char &p = s.px[(size_t)y * s.w + x];
    switch (s.mode) { case 1: p = (unsigned char)(on ? reg : 0); break; case 2: if (on) p = (unsigned char)reg; break; case 3: if (on) p ^= (1 << s.planes) - 1; break; default: if (!on) p = (unsigned char)reg; }
}

// ------------------------------------------------------------------ fills

inline Fill pattern(int kind, int index) {
    Fill f; State &s = st(); memset(f.row, 0, sizeof f.row); f.high = 16;
    // kind 2, 9 - 24: DRAW's own drawings of what the names say, 8 or 16 wide
    static const char *const art[16] = {
        ".......#/.......#/.......#/########/...#..../...#..../...#..../########", // bricks
        "...#.../..#.#.../.#...#../#.....#./.#.....#/..#...#./...#.#../....#...", // bricks askew
        "......../..#...../.#...#../......#./......../....#.../#..#..../.#......", // grass
        "...#..../..###.../.#####../...#..../......../#......./##.....#/###...##", // trees
        "#.....#./.#...#../......../......../.#...#../#.....#./......../........", // dashed crosses
        "..###.../.#...#../#.....##/#......#/.#....#./..#####./.#....#./#......#", // cobbles
        "......../....#.../......../.#......./......#./......../..#...../........", // sand
        "##..##../.##..##./..##..##/#..##..#/##..##../#..##..#/..##..##/.##..##.", // a coarse weave
        "#......./.#.....#/..#...#./...#.#../....#.../...#.#../..#...#./.#.....#", // a quilt
        "...#..../...#..../...#..../#######./...#..../...#..../...#..../........", // crosses
        ".#####../#.#####./##.####./#######./#######./.#####../..###.../........", // balls
        "#......#/#......#/.#....#./..####../...##.../...##.../..#..#../.#....#.", // scales upright
        "#....#../.#....#./..#....#/#..#..#./.#..##../..##..#./.##....#/#..#....", // scales askew
        "####..../####..../####..../####..../....####/....####/....####/....####", // a chequerboard
        "...#..../..###.../.#####../#######./.#####../..###.../...#..../........", // full diamonds
        "#...#.../.#.#.#../..#...#./.#.....#/#...#.../.#.#.#../..#...#./.#.....#"}; // herringbone
    auto set = [&](int high, int (*on)(int, int, int), int k) { f.high = high; for (int y = 0; y < high; y++) { int b = 0; for (int x = 0; x < 16; x++) b = b << 1 | (on(x, y, k) ? 1 : 0); f.row[y] = (unsigned short)b; } };
    if (kind == 1 || (kind == 2 && index == 8)) { for (int y = 0; y < 16; y++) f.row[y] = 0xFFFF; return f; }
    if (kind == 2 && index < 8) { // eighths and quarters of the dots, laid on an even lattice
        set(4, [](int x, int y, int k) { int a = (y & 1) ? (x & 3) == ((y & 2) ? 3 : 1) : 0, b = (y & 1) ? x & 1 : 0;
            switch (k) { case 1: return a; case 2: return b; case 3: return (y & 1) ? x & 1 : (int)((x & 3) == ((y & 2) ? 2 : 0)); case 4: return (x ^ y ^ 1) & 1; case 5: return (y & 1) ? (int)((x & 3) != ((y & 2) ? 0 : 2)) : !(x & 1); case 6: return (y & 1) ? 1 : !(x & 1); } return (y & 1) ? 1 : (int)((x & 3) != ((y & 2) ? 1 : 3)); }, index);
        return f;
    }
    if (kind == 2) {
        const char *a = art[index - 9]; int w = (int)(strchr(a, '/') - a); f.high = 8;
        for (int y = 0; y < 8; y++) { int b = 0; for (int x = 0; x < 16; x++) { int c = x & 7; b = b << 1 | (c < w && a[y * (w + 1) + c] == '#'); } f.row[y] = (unsigned short)b; }
        return f;
    }
    if (kind == 3) { // narrow 1 - 6 (8 high), wide 7 - 12 (16 high)
        set(index < 7 ? 8 : 16, [](int x, int y, int k) {
            int m = k < 7 ? 7 : 15, d = (x + y) & m, u = (x - y) & m;
            switch (k) { case 1: return (int)(d == m); case 2: return (int)(d == 1 || d == 2); case 3: return (int)(d == 1 || u == 6); case 4: return (int)((x & 7) == 0); case 5: return (int)((y & 7) == 0); case 6: return (int)((x & 7) == 0 || (y & 7) == 0);
                case 7: return (int)(d == m); case 8: return (int)(d >= m - 3); case 9: return (int)(d == m || u == 0); case 10: return (int)((x & 15) == 0); case 11: return (int)((y & 15) == 0); }
            return (int)((x & 7) == 0 || (y & 7) == 0); }, index);
        return f;
    }
    if (kind == 4) return s.user[index & 7];
    return f;
}
inline Fill filling() { State &s = st(); return pattern(s.fkind, s.findex); }
inline void span(int x0, int x1, int y, const Fill &f, int reg) {
    State &s = st(); if (y < 0 || y >= s.h) return;
    int b = f.row[y & (f.high - 1)]; x0 = std::max(0, x0); x1 = std::min(s.w - 1, x1);
    for (int x = x0; x <= x1; x++) put(x, y, (b >> (15 - (x & 15))) & 1, reg);
}
inline void box(int x0, int y0, int x1, int y1, const Fill &f, int reg) { if (x0 > x1) std::swap(x0, x1); if (y0 > y1) std::swap(y0, y1); for (int y = std::max(0, y0); y <= std::min(st().h - 1, y1); y++) span(x0, x1, y, f, reg); }
// Even-odd by rows, without the first and the last (an outline covers them); where a side crosses a row is counted from its left end, halves up.
inline void polyfill(const std::vector<Pt> &p, const Fill &f, int reg) {
    if (p.empty()) return;
    int lo = p[0].y, hi = p[0].y; for (const Pt &q : p) { lo = std::min(lo, q.y); hi = std::max(hi, q.y); }
    std::vector<int> xs;
    for (int y = std::min(hi - 1, st().h - 1); y > std::max(lo, -1); y--) {
        xs.clear();
        for (size_t i = 0; i < p.size(); i++) {
            Pt a = p[i], b = p[(i + 1) % p.size()]; if (a.y == b.y || y < std::min(a.y, b.y) || y >= std::max(a.y, b.y)) continue;
            if (a.x > b.x) std::swap(a, b);
            int64_t d = abs(b.y - a.y), n = (int64_t)2 * (b.x - a.x) * abs(y - a.y) + d; xs.push_back(a.x + (int)(n / (2 * d)));
        }
        std::sort(xs.begin(), xs.end());
        for (size_t i = 0; i + 1 < xs.size(); i += 2) span(xs[i], xs[i + 1], y, f, reg);
    }
}

// ------------------------------------------------------------------ lines

inline double tall() { return st().res == 1 ? 169.0 / 372 : st().res ? 1 : 338.0 / 372; } // a pixel's width by its height

inline int dashes() {
    State &s = st(); static const int d[7] = {0xFFFF, 0xFFF0, 0xC0C0, 0xFF18, 0xFF00, 0xF191, 0xAAAA};
    if (s.ltype == 7) { int v = s.urow ? s.user[s.urow > 16 ? 7 : 6].row[(s.urow - 1) & 15] : 0; return v ? v : s.urow & 1 ? 0x5555 : 0xAAAA; }
    return d[(s.ltype - 1) % 7];
}
inline void thin(int x0, int y0, int x1, int y1, int pat, int reg, bool last = true) {
    if (x0 > x1) { std::swap(x0, x1); std::swap(y0, y1); }
    int dx = x1 - x0, dy = abs(y1 - y0), up = y1 < y0 ? -1 : 1, n = std::max(dx, dy), k = 0;
    if (!dy) { for (int x = std::max(0, x0); x <= std::min(st().w - 1, x1 - !last); x++) put(x, y0, (pat >> (15 - (x & 15))) & 1, reg); return; }
    int e = -n, a = 2 * std::min(dx, dy), b = 2 * n;
    for (int x = x0, y = y0; k <= n - !last; k++) {
        put(x, y, (pat >> (15 - (k & 15))) & 1, reg); e += a;
        if (dx >= dy) x++; else y += up;
        if (e >= 0) { e -= b; if (dx >= dy) y += up; else x++; }
    }
}
inline void round_pen(int x, int y, int wide, int reg) { // a disc on a real screen
    static const Fill f = pattern(1, 1); double r = wide / 2.0, t = tall(); int h = (int)(r * t + .5);
    for (int v = -h; v <= h; v++) { double q = r * r - (v / t) * (v / t); int u = q > 0 ? (int)sqrt(q) : 0; span(x - u, x + u, y + v, f, reg); }
}
inline void fat(Pt a, Pt b, int wide, int reg) {
    static const Fill f = pattern(1, 1); double t = tall(), dx = b.x - a.x, dy = (b.y - a.y) / t, l = sqrt(dx * dx + dy * dy), r = (wide - 1) / 2.0;
    if (a.y == b.y) { int h = (int)(r * t + .5); box(a.x, a.y - h, b.x, a.y + h, f, reg); return; }
    if (a.x == b.x) { box(a.x - (int)r, a.y, a.x + (int)r, b.y, f, reg); return; }
    int ox = (int)floor(dy / l * r + .5), oy = (int)floor(-dx / l * r * t + .5);
    std::vector<Pt> q = {{a.x + ox, a.y + oy}, {b.x + ox, b.y + oy}, {b.x - ox, b.y - oy}, {a.x - ox, a.y - oy}};
    polyfill(q, f, reg); if (st().mode != 3) for (int i = 0; i < 4; i++) thin(q[i].x, q[i].y, q[(i + 1) & 3].x, q[(i + 1) & 3].y, 0xFFFF, reg);
}
// An arrow's head with its tip at p[0]; the line then begins at its base.
inline void arrow(std::vector<Pt> &p, int reg) {
    double t = tall(), n = st().lwide == 1 ? 8 : 3 * st().lwide - 1, w = n / 2;
    for (size_t i = 1; i < p.size(); i++) {
        double dx = p[i].x - p[0].x, dy = (p[i].y - p[0].y) / t, l = sqrt(dx * dx + dy * dy); if (l < n) continue;
        dx /= l; dy /= l; auto at = [&](double u, double v) { Pt q = {p[0].x + (int)floor(dx * u - dy * v + .5), p[0].y + (int)floor((dy * u + dx * v) * t + .5)}; return q; };
        std::vector<Pt> h = {p[0], at(n, w), at(n, -w)}; static const Fill f = pattern(1, 1);
        polyfill(h, f, reg); if (st().mode != 3) for (int k = 0; k < 3; k++) thin(h[k].x, h[k].y, h[(k + 1) % 3].x, h[(k + 1) % 3].y, 0xFFFF, reg);
        p[0] = at(n, 0); p.erase(p.begin() + 1, p.begin() + i); return;
    }
}
inline void polyline(std::vector<Pt> p) { // the line's pen, style, width and ends
    State &s = st(); int reg = reg_of(s.pen[1]), wide = s.ltype == 1 ? s.lwide : 1, pat = dashes(), e = s.lend, a = 0, b = 0; // 1 arrow, 2 round
    switch (e) { case 50: a = b = 1; break; case 51: a = 1; break; case 52: b = 1; break; case 53: case 64: a = 1; b = 2; break; case 54: case 63: a = 2; b = 1; break; case 60: a = b = 2; break; case 61: a = 2; break; case 62: b = 2; break; }
    if (p.size() < 2) return;
    if (a == 1) arrow(p, reg);
    if (b == 1) { std::reverse(p.begin(), p.end()); arrow(p, reg); std::reverse(p.begin(), p.end()); }
    if (wide < 3) { for (size_t i = 0; i + 1 < p.size(); i++) thin(p[i].x, p[i].y, p[i + 1].x, p[i + 1].y, pat, reg, s.mode != 3 || i + 2 == p.size()); return; }
    for (size_t i = 0; i + 1 < p.size(); i++) { fat(p[i], p[i + 1], wide, reg); if (i && s.mode != 3) round_pen(p[i].x, p[i].y, wide, reg); }
    if (s.mode == 3) return;
    if (a == 2) round_pen(p.front().x, p.front().y, wide, reg);
    if (b == 2) round_pen(p.back().x, p.back().y, wide, reg);
}
inline void outline(const std::vector<Pt> &p) { for (size_t i = 0; i < p.size(); i++) { const Pt &a = p[i], &b = p[(i + 1) % p.size()]; thin(a.x, a.y, b.x, b.y, 0xFFFF, reg_of(st().pen[2]), st().mode != 3); } }
inline void area(const std::vector<Pt> &p) { polyfill(p, filling(), reg_of(st().pen[2])); if (st().border) outline(p); }
inline void marker(int x, int y) {
    State &s = st(); int k = s.msize, r = reg_of(s.pen[0]);
    auto l = [&](int a, int b, int c, int d) { thin(x + a * k, y + b * k, x + c * k, y + d * k, 0xFFFF, r); };
    switch (s.mtype) {
        case 1: put(x, y, true, r); break;
        case 2: l(0, -3, 0, 3); l(-4, 0, 4, 0); break;
        case 4: l(-4, -3, 4, -3); l(4, -3, 4, 3); l(4, 3, -4, 3); l(-4, 3, -4, -3); break;
        case 5: l(-4, -3, 4, 3); l(-4, 3, 4, -3); break;
        case 6: l(-4, 0, 0, -3); l(0, -3, 4, 0); l(4, 0, 0, 3); l(0, 3, -4, 0); break;
        default: l(0, -3, 0, 3); l(3, 2, -3, -2); l(3, -2, -3, 2);
    }
}

// ------------------------------------------------------------------ curves (angles in tenths of a degree, counter-clockwise from 3 o'clock)

inline int sine(int a) { // of 32767
    static int t[92]; if (!t[90]) for (int i = 0; i < 92; i++) t[i] = (int)floor(sin(std::min(i, 90) * 3.14159265358979323846 / 180) * 32767 + .5);
    a = (a % 3600 + 3600) % 3600; int q = a / 900, r = a % 900; if (q & 1) r = 900 - r;
    int v = t[r / 10] + (t[r / 10 + 1] - t[r / 10]) * (r % 10) / 10; return q > 1 ? -v : v;
}
inline int times(int v, int r) { int64_t k = (int64_t)v * r * 2; return (int)((k + (k < 0 ? -32767 : 32767)) / 65534); } // halves away from zero
inline std::vector<Pt> curve(int x, int y, int rx, int ry, int a0, int a1) {
    std::vector<Pt> p; int d = a1 - a0; if (d <= 0) d += 3600;
    int n = std::min(128, std::max(32, std::max(rx, ry) >> 2));
    for (int i = 0; i <= n; i++) { int a = i < n ? a0 + d * i / n : a0 + d; Pt q = {x + times(sine(a + 900), rx), y - times(sine(a), ry)}; p.push_back(q); }
    return p;
}
inline int round_y(int r) { return st().res == 2 ? r : (int)((int64_t)r * (st().res ? 169 : 338) / 372); }
inline std::vector<Pt> rounded(int x0, int y0, int x1, int y1) {
    if (x0 > x1) std::swap(x0, x1);
    if (y0 > y1) std::swap(y0, y1);
    int rx = std::min((st().w - 1) >> 6, (x1 - x0) / 2), ry = std::min(round_y((st().w - 1) >> 6), (y1 - y0) / 2); std::vector<Pt> p;
    for (int q = 0; q < 4; q++) for (int i = 0; i < 5; i++) {
        int a = q * 900 + i * 225, cx = q == 0 || q == 3 ? x1 - rx : x0 + rx, cy = q < 2 ? y0 + ry : y1 - ry; Pt t = {cx + times(sine(a + 900), rx), cy - times(sine(a), ry)}; p.push_back(t);
    }
    return p;
}

inline void flood(int x, int y) {
    State &s = st(); if (x < 0 || y < 0 || x >= s.w || y >= s.h) return;
    int from = s.px[(size_t)y * s.w + x], reg = reg_of(s.pen[2]); Fill f = filling(); std::vector<char> seen((size_t)s.w * s.h, 0); std::vector<int> todo(1, y * s.w + x), all;
    while (!todo.empty()) {
        int i = todo.back(); todo.pop_back(); if (seen[i] || s.px[i] != from) continue;
        int yy = i / s.w, a = i % s.w, b = a; auto in = [&](int k) { return !seen[k] && s.px[k] == from; };
        while (a > 0 && in(yy * s.w + a - 1)) a--;
        while (b < s.w - 1 && in(yy * s.w + b + 1)) b++;
        for (int k = a; k <= b; k++) { seen[yy * s.w + k] = 1; all.push_back(yy * s.w + k); }
        for (int d = -1; d < 2; d += 2) { int v = yy + d; if (v < 0 || v >= s.h) continue; for (int k = a; k <= b; k++) if (in(v * s.w + k) && (k == a || !in(v * s.w + k - 1))) todo.push_back(v * s.w + k); }
    }
    for (int i : all) put(i % s.w, i / s.w, (f.row[(i / s.w) & (f.high - 1)] >> (15 - (i % s.w & 15))) & 1, reg);
}

// ------------------------------------------------------------------ letters

inline unsigned char *font8() { static unsigned char g[2048]; return g; }
inline unsigned char *font16() { static unsigned char g[4096]; return g; }
inline unsigned char *font6() { static unsigned char g[1536]; return g; }
inline bool &rom() { static bool on = false; return on; } // the three are the ST's own (igs_font_st), not the PC's
// Where DRAW's ATARI-ST fonts have the ST's character c: four pairs traded places (DEV/fonts/atari-st.py).
inline int st_at(int c) { return c == 20 ? 188 : c == 188 ? 20 : c == 21 ? 221 : c == 221 ? 21 : c == 197 ? 187 : c == 187 ? 197 : c == 236 ? 223 : c == 223 ? 236 : c; }
// The small letters, 5 x 6 in a cell of 6 x 6: 32 - 126, sixteen side by side.
inline int tiny(int c, int y) {
    if (rom()) return font6()[st_at(c & 255) * 6 + y] >> 2;
    static const char *const art[36] = {
        "......|..#...|.#.#..|.#.#..|..###.|##..#.|.#....|..#...|...#..|.#....|......|......|......|......|......|....#.",
        "......|..#...|.#.#..|#####.|.#....|...#..|#.#...|..#...|..#...|..#...|.#.#..|..#...|......|......|......|...#..",
        "......|..#...|......|.#.#..|..##..|..#...|.#....|......|..#...|..#...|..#...|.###..|......|.###..|......|..#...",
        "......|......|......|#####.|....#.|.#....|#.##..|......|..#...|..#...|.#.#..|..#...|..#...|......|......|.#....",
        "......|..#...|......|.#.#..|.###..|#..##.|.#.#..|......|...#..|.#....|......|......|.#....|......|..#...|#.....",
        "......|......|......|......|......|......|......|......|......|......|......|......|......|......|......|......",
        ".###..|..#...|###...|###...|#..#..|####..|.##...|####..|.##...|.##...|......|......|...#..|......|.#....|.##...",
        "#..##.|.##...|...#..|...#..|#..#..|#.....|#.....|...#..|#..#..|#..#..|..#...|..#...|..#...|.###..|..#...|...#..",
        "#.#.#.|..#...|.##...|.##...|####..|###...|###...|..#...|.##...|.###..|......|......|.#....|......|...#..|..#...",
        "##..#.|..#...|#.....|...#..|...#..|...#..|#..#..|.#....|#..#..|...#..|..#...|..#...|..#...|.###..|..#...|......",
        ".###..|.###..|####..|###...|...#..|###...|.##...|.#....|.##...|.##...|......|.#....|...#..|......|.#....|..#...",
        "......|......|......|......|......|......|......|......|......|......|......|......|......|......|......|......",
        ".###..|.##...|###...|.###..|###...|####..|####..|.###..|#..#..|.###..|...#..|#..#..|#.....|#...#.|#..#..|.##...",
        "#...#.|#..#..|#..#..|#.....|#..#..|#.....|#.....|#.....|#..#..|..#...|...#..|#.#...|#.....|##.##.|##.#..|#..#..",
        "#.###.|####..|###...|#.....|#..#..|###...|###...|#.##..|####..|..#...|...#..|##....|#.....|#.#.#.|#.##..|#..#..",
        "#.....|#..#..|#..#..|#.....|#..#..|#.....|#.....|#..#..|#..#..|..#...|#..#..|#.#...|#.....|#...#.|#..#..|#..#..",
        ".###..|#..#..|###...|.###..|###...|####..|#.....|.###..|#..#..|.###..|.##...|#..#..|####..|#...#.|#..#..|.##...",
        "......|......|......|......|......|......|......|......|......|......|......|......|......|......|......|......",
        "###...|.##...|###...|.###..|.###..|#..#..|#...#.|#...#.|#..#..|#...#.|####..|.##...|#.....|.##...|..#...|......",
        "#..#..|#..#..|#..#..|#.....|..#...|#..#..|#...#.|#...#.|#..#..|.#.#..|...#..|.#....|.#....|..#...|.#.#..|......",
        "###...|#..#..|###...|.##...|..#...|#..#..|#...#.|#.#.#.|.##...|..#...|.##...|.#....|..#...|..#...|......|......",
        "#.....|#.##..|#.#...|...#..|..#...|#..#..|.#.#..|##.##.|#..#..|..#...|#.....|.#....|...#..|..#...|......|......",
        "#.....|.###..|#..#..|###...|..#...|.##...|..#...|#...#.|#..#..|..#...|####..|.##...|....#.|.##...|......|......",
        "......|......|......|......|......|......|......|......|......|......|......|......|......|......|......|#####.",
        "..#...|......|#.....|......|...#..|......|..##..|......|#.....|..#...|...#..|#.....|.#....|......|......|......",
        "...#..|.###..|###...|.###..|.###..|.##...|.#....|.###..|###...|......|......|#..#..|.#....|####..|###...|.##...",
        "......|#..#..|#..#..|#.....|#..#..|####..|###...|#..#..|#..#..|..#...|...#..|###...|.#....|#.#.#.|#..#..|#..#..",
        "......|#..#..|#..#..|#.....|#..#..|#.....|.#....|.###..|#..#..|..#...|...#..|#.#...|.#....|#.#.#.|#..#..|#..#..",
        "......|.####.|###...|.###..|.###..|.###..|.#....|...#..|#..#..|..#...|...#..|#..#..|..#...|#.#.#.|#..#..|.##...",
        "......|......|......|......|......|......|......|.##...|......|......|.##...|......|......|......|......|......",
        "......|......|......|......|.#....|......|......|......|......|......|......|..##..|..#...|.##...|......|......",
        "###...|.###..|#.##..|.###..|###...|#..#..|#...#.|#...#.|#..#..|#..#..|####..|..#...|..#...|..#...|.#.#..|..#...",
        "#..#..|#..#..|##....|##....|.#....|#..#..|#...#.|#.#.#.|.##...|#..#..|..#...|.#....|..#...|...#..|#.#...|.#.#..",
        "#..#..|#..#..|#.....|..##..|.#....|#..#..|.#.#..|#.#.#.|.##...|.###..|.#....|..#...|..#...|..#...|......|#...#.",
        "###...|.###..|#.....|###...|..##..|.###..|..#...|.#.#..|#..#..|...#..|####..|..##..|..#...|.##...|......|#####.",
        "#.....|...#..|......|......|......|......|......|......|......|.##...|......|......|......|......|......|......"};
    if (c < 32 || c > 126) c = c < 32 ? 32 : '?';
    const char *a = art[(c - 32) / 16 * 6 + y] + (c - 32) % 16 * 7; int b = 0; for (int x = 0; x < 6; x++) b = b << 1 | (a[x] == '#'); return b;
}
// The ST's letters beyond ASCII, as the PC's that look like them (the fonts handed over are the PC's).
inline int pc(int c) {
    static const unsigned char low[32] = {0, 24, 25, 26, 27, 254, 254, 4, 251, 9, 13, 14, 24, 25, 47, 92, '0', '1', '2', '3', '4', '5', '6', '7', '8', '9', 238, 17, 218, 191, 192, 217},
        high[80] = {'a', 'o', 237, 237, 'o', 'O', 'A', 'A', 'O', 249, '\'', 197, 20, 'C', 'R', 'T', 'i', 'I', 224, 225, 226, 227, 228, 229, 230, 231, 232, 233, 234, 235, 236, 237, 238, 239, 240, 241, 242, 243, 244, 245, 246, 247, 248, 249, 250, 251, 252, 253, 254, 255,
            224, 225, 226, 227, 228, 229, 230, 231, 232, 233, 234, 21, '^', 236, 224, 225, 226, 227, 228, 229, 230, 231, 232, 233, 234, 235, 236, 237, 238, 239};
    if (c < 32) return low[c];
    if (c < 176 || c == 255) return c;
    if (c < 192) return high[c - 176];
    return c >= 224 ? c : high[50 + (c - 192) % 30];
}

struct Face { int w, h, base, by; }; // a cell, its baseline below its top, doubled or not
inline Face face(int points) {
    if (points >= 20) { Face f = {8, 16, 27, 2}; return f; }
    if (points >= 18) { Face f = {8, 8, 13, 2}; return f; }
    if (points >= 16) { Face f = {6, 6, 9, 2}; return f; }
    if (points >= 10) { Face f = {8, 16, 13, 1}; return f; }
    if (points >= 9) { Face f = {8, 8, 6, 1}; return f; }
    Face f = {6, 6, 4, 1}; return f;
}
// The Atari sign, in two letters.
inline int sign(int c, int y, int high) {
    static const unsigned char outer[16] = {0x18, 0x18, 0x18, 0x18, 0x18, 0x18, 0x18, 0x18, 0x38, 0x30, 0x30, 0x70, 0x60, 0xE0, 0xC0, 0x80};
    int l = outer[high == 16 ? y : y * 2 + 1], r = 0; for (int i = 0; i < 8; i++) r |= ((l >> i) & 1) << (7 - i);
    return c == 14 ? l | 1 : r | 0x80;
}
inline int letter(int c, int y, int high) { if (rom()) return (high == 8 ? font8() : font16())[st_at(c & 255) * high + y]; return c == 14 || c == 15 ? sign(c, y, high) : high == 8 ? font8()[pc(c) * 8 + y] : font16()[pc(c) * 16 + y]; }
inline int glyph(const Face &f, int c, int y) { return f.w == 6 ? tiny(c, y) : letter(c, y, f.h); }

inline void letters(int x, int y, const std::string &t) { // x, y: the left end of the baseline
    State &s = st(); Face f = face(s.points); int reg = reg_of(s.pen[3]), e = s.effects, k = f.by, n = (int)t.find('\0'); if (n < 0) n = (int)t.size();
    int ring = e & 16 ? 1 : 0, cw = f.w * k + 2 * ring, h = f.h * k + 2 * ring, lean = e & 4 ? (h + 1) / 2 : 0, w = cw * n, all = w + lean; if (!n) return;
    std::vector<char> m((size_t)all * h, 0); auto at = [&](int u, int v) -> char & { return m[(size_t)v * all + u]; };
    for (int i = 0; i < n; i++) for (int v = 0; v < f.h * k; v++) {
        int b = glyph(f, (unsigned char)t[i], v / k);
        for (int u = 0; u < f.w * k; u++) if ((b >> (f.w - 1 - u / k)) & 1) for (int q = 0; q <= (e & 1 ? k : 0); q++) if (i * cw + ring + u + q < w) at(i * cw + ring + u + q, v + ring) = 1;
    }
    int base = f.base + ring;
    if (e & 8) for (int v = h - ring - k; v < h - ring; v++) for (int u = 0; u < w; u++) at(u, v) = 1;
    if (ring) { std::vector<char> o = m; for (int v = 0; v < h; v++) for (int u = 0; u < w; u++) { bool close_to = false; for (int b = -1; b < 2; b++) for (int a = -1; a < 2; a++) if (u + a >= 0 && u + a < w && v + b >= 0 && v + b < h && o[(size_t)(v + b) * all + u + a]) close_to = true; at(u, v) = close_to && !o[(size_t)v * all + u]; } }
    if (e & 2) for (int v = 0; v < h; v++) for (int u = 0; u < w; u++) if ((u + v) & 1) at(u, v) = 0;
    if (lean) for (int v = 0; v < h; v++) { int d = (h - 1 - v) / 2; for (int u = all - 1; u >= 0; u--) at(u, v) = u >= d && u - d < w ? at(u - d, v) : 0; }
    int off = lean ? (h - 1 - base) / 2 : 0;
    for (int v = 0; v < h; v++) for (int u = 0; u < all; u++) {
        int a = u - off - ring, b = v - base; bool on = at(u, v) != 0; if (!on && lean && s.mode == 1 && u >= w) continue;
        switch (s.turn & 3) { case 0: put(x + a, y + b, on, reg); break; case 1: put(x + b, y - a, on, reg); break; case 2: put(x - a, y - b, on, reg); break; default: put(x - b, y + a, on, reg); }
    }
}

// ------------------------------------------------------------------ the text console (VT52)

inline int cellh() { return st().res == 2 ? 16 : 8; }
inline int cols() { return st().w / 8; }
inline int rows() { return st().h / cellh(); }
inline void wipe(int c0, int r0, int c1, int r1) { State &s = st(); int h = cellh(); for (int y = r0 * h; y < (r1 + 1) * h; y++) for (int x = c0 * 8; x < (c1 + 1) * 8; x++) if (x < s.w && y < s.h) s.px[(size_t)y * s.w + x] = (unsigned char)s.bg; }
inline void roll(int r0, int by) { // the lines from r0 on, down (by > 0) or up
    State &s = st(); int h = cellh(), last = rows() - 1; size_t line = (size_t)s.w * h; unsigned char *p = s.px.data();
    if (by > 0) { memmove(p + (r0 + 1) * line, p + r0 * line, (last - r0) * line); wipe(0, r0, cols() - 1, r0); } else { memmove(p + r0 * line, p + (r0 + 1) * line, (last - r0) * line); wipe(0, last, cols() - 1, last); }
}
inline void down() { State &s = st(); if (s.cy >= rows() - 1) { s.cy = rows() - 1; roll(0, -1); } else s.cy++; }
inline void type(int c) {
    State &s = st(); int h = cellh(), m = (1 << s.planes) - 1, f = (s.rev ? s.bg : s.fg) & m, b = (s.rev ? s.fg : s.bg) & m;
    for (int y = 0, g; y < h; y++) { g = letter(c, y, h); for (int x = 0; x < 8; x++) s.px[(size_t)(s.cy * h + y) * s.w + s.cx * 8 + x] = (unsigned char)((g >> (7 - x)) & 1 ? f : b); }
    if (c != 32) s.drew = true;
    if (s.cx < cols() - 1) s.cx++; else if (s.wrap) { s.cx = 0; down(); }
}
inline void escape(int c) {
    State &s = st(); int C = cols() - 1, R = rows() - 1;
    switch (c) {
        case 'A': s.cy = std::max(0, s.cy - 1); break; case 'B': s.cy = std::min(R, s.cy + 1); break; case 'C': s.cx = std::min(C, s.cx + 1); break; case 'D': s.cx = std::max(0, s.cx - 1); break;
        case 'E': wipe(0, 0, C, R); s.cx = s.cy = 0; break; case 'H': s.cx = s.cy = 0; break; case 'I': if (s.cy) s.cy--; else roll(0, 1); break;
        case 'J': wipe(s.cx, s.cy, C, s.cy); wipe(0, s.cy + 1, C, R); break; case 'K': wipe(s.cx, s.cy, C, s.cy); break;
        case 'L': roll(s.cy, 1); s.cx = 0; break; case 'M': roll(s.cy, -1); s.cx = 0; break;
        case 'd': wipe(0, 0, C, s.cy - 1); wipe(0, s.cy, s.cx, s.cy); break; case 'l': wipe(0, s.cy, C, s.cy); s.cx = 0; break; case 'o': wipe(0, s.cy, s.cx, s.cy); break;
        case 'j': s.sx = s.cx; s.sy = s.cy; s.saved = true; break; case 'k': s.cx = s.saved ? s.sx : 0; s.cy = s.saved ? s.sy : 0; s.saved = false; break;
        case 'p': s.rev = true; break; case 'q': s.rev = false; break; case 'v': s.wrap = true; break; case 'w': s.wrap = false; break;
    }
}
inline void console(int c) {
    State &s = st();
    switch (s.esc) {
        case 1: s.esc = c == 'Y' ? 2 : c == 'b' ? 4 : c == 'c' ? 5 : 0; if (!s.esc) escape(c); return;
        case 2: s.e1 = c; s.esc = 3; return;
        case 3: s.cy = std::min(rows() - 1, std::max(0, s.e1 - 32)); s.cx = std::min(cols() - 1, std::max(0, c - 32)); s.esc = 0; return;
        case 4: s.fg = c & 15; s.esc = 0; return;
        case 5: s.bg = c & 15; s.esc = 0; return;
    }
    switch (c) {
        case 27: s.esc = 1; break; case 0: case 7: break; case 8: s.cx = std::max(0, s.cx - 1); break; case 9: s.cx = std::min(cols() - 1, (s.cx / 8 + 1) * 8); break;
        case 10: case 11: case 12: down(); break; case 13: s.cx = 0; break; default: type(c);
    }
}

// ------------------------------------------------------------------ blits

inline void copy(const std::vector<unsigned char> &from, std::vector<unsigned char> &to, int op, int x0, int y0, int x1, int y1, int dx, int dy) {
    State &s = st(); int m = (1 << s.planes) - 1; if (x0 > x1) std::swap(x0, x1); if (y0 > y1) std::swap(y0, y1); if (op < 0 || op > 15) op = 3;
    if (x0 < 0) { dx -= x0; x0 = 0; } if (y0 < 0) { dy -= y0; y0 = 0; } x1 = std::min(x1, s.w - 1); y1 = std::min(y1, s.h - 1);
    int w = x1 - x0 + 1, h = y1 - y0 + 1; if (w < 1 || h < 1) return;
    std::vector<unsigned char> t((size_t)w * h); for (int y = 0; y < h; y++) memcpy(&t[(size_t)y * w], &from[(size_t)(y0 + y) * s.w + x0], w);
    for (int y = 0; y < h; y++) for (int x = 0; x < w; x++) {
        int u = dx + x, v = dy + y; if (u < 0 || v < 0 || u >= s.w || v >= s.h) continue;
        unsigned char &d = to[(size_t)v * s.w + u]; int S = t[(size_t)y * w + x], D = d, r;
        r = (op & 1 ? S & D : 0) | (op & 2 ? S & ~D : 0) | (op & 4 ? ~S & D : 0) | (op & 8 ? ~S & ~D : 0); d = (unsigned char)(r & m);
    }
}
inline void blit(const std::vector<int> &a) {
    State &s = st(); int op = a[0], l = a[1], m = s.route & 1, r = s.route; auto n = [&](size_t i) { return i < a.size() ? a[i] : 0; };
    if (op == 0 || op > 4) { if (r < 2) copy(s.px, s.px, l, n(2), n(3), n(4), n(5), n(6), n(7)); return; }
    if (op == 1) { s.gx0[m] = std::min(n(2), n(4)); s.gy0[m] = std::min(n(3), n(5)); s.gx1[m] = std::max(n(2), n(4)); s.gy1[m] = std::max(n(3), n(5)); if (r < 4) copy(r < 2 ? s.px : s.mem[m], r < 2 ? s.mem[m] : s.mem[!m], l, n(2), n(3), n(4), n(5), s.gx0[m], s.gy0[m]); return; }
    if (op == 4) { if (r < 2) copy(s.mem[m], s.mem[m], l, n(2), n(3), n(4), n(5), n(6), n(7)); return; }
    std::vector<unsigned char> &from = r < 2 ? s.mem[m] : r < 4 ? s.mem[!m] : s.px, &to = r < 2 ? s.px : s.mem[m];
    if (op == 2) { if (r < 2 || r > 3) copy(from, to, l, s.gx0[m], s.gy0[m], s.gx1[m], s.gy1[m], n(2), n(3)); } else copy(from, to, l, n(2), n(3), n(4), n(5), n(6), n(7));
}

// ------------------------------------------------------------------ running it

struct Frame { const std::vector<Item> *v; size_t i; }; // a list being run, and where
struct Run {
    std::vector<Item> items, script; std::vector<Frame> stack;
    std::string src;
    bool in;                     // in a loop, a colour rotation or a sweep: item's
    const Item *item; int x, pass; size_t at; bool again; // the loop's value, its pass, its operand; the second time of |
    std::vector<int> redo; double redo_wait; int redo_n;  // a G that is done again after a wait (q 9995 - 9998)
    double clock, until, per;    // now, asked for; seconds a byte (0 = at once)
    bool over; int64_t units;
    size_t stop;                 // the item the finished picture ends before
    bool live, asking; int kind, echo; std::string typed; // live: < waits for an answer (igs_key, igs_click). kind: 0 a key, 1 a line, more: a click
};
inline Run &ru() { static Run r; return r; }

inline int value(int v) {
    Run &r = ru(); State &s = st(); int n = v & 0xFFFF, x = r.x, from = 0, to = 0; if (r.in && r.item) { from = r.item->a[0]; to = r.item->a[1]; }
    switch (v >> 20) { case T_RAND1: return rnd(s.lo[0], s.hi[0]); case T_RAND2: return rnd(s.lo[1], s.hi[1]); case T_X: return x; case T_Y: return from < to ? to - x : from > to ? from - x : 0; case T_PLUS: return x + n; case T_MINUS: return x - n; case T_FROM: return n - x; case T_MATH: return s.math[n & 127]; }
    return v;
}
inline int scaled(int v, bool y) { // g 1: 0 - 9999 over the screen, g 2: twice as far down on a mono one
    State &s = st(); if (v <= 0 || !s.scale) return v;
    if (s.scale == 2) return y && s.res == 2 ? v * 2 : v;
    int d = 9999 / v; if (d < 1) d = 1; return (((y ? s.sh : s.sw) - 1) * 2 / d + 1) / 2;
}
inline void rotate(int a, int b) { State &s = st(); auto r = [&](int i) { return i < 16 ? reg_of(i) : i & 15; }; if (a == b) return; int d = a < b ? 1 : -1, keep = s.reg[r(b)]; for (int i = b; i != a; i -= d) s.reg[r(i)] = s.reg[r(i - d)]; s.reg[r(a)] = keep; }
inline void planes(const std::string &b, int section, std::vector<unsigned char> &to) { // the ST's screen memory: words of sixteen pixels, a word a plane
    State &s = st(); size_t at = section ? (size_t)(section - 1) * 4000 : 0;
    for (size_t k = 0; k + 1 < b.size(); k += 2) {
        size_t o = (at + k) / 2, block = o / s.planes, pl = o % s.planes; int w = (unsigned char)b[k] << 8 | (unsigned char)b[k + 1];
        for (int i = 0; i < 16; i++) { size_t p = block * 16 + i; if (p < to.size()) to[p] = (unsigned char)((to[p] & ~(1 << pl)) | ((w >> (15 - i)) & 1) << pl); }
    }
}
inline void sound(int kind, const std::vector<int> &a, double t, const std::string &b = std::string()) { Sound s; s.t = t; s.kind = kind; s.a = a; s.s = b; st().sounds.push_back(s); }
inline double notes(size_t from, size_t to) { // chip notes from the buffer: how long they take
    State &s = st(); double t = 0;
    for (size_t i = from; i <= to && i * 6 + 5 < s.bytes.size(); i++) { std::vector<int> a; for (int k = 0; k < 6; k++) a.push_back((unsigned char)s.bytes[i * 6 + k]); sound('n', a, ru().clock + t); t += a[4] / 200.0; }
    return t;
}
inline double midi() { State &s = st(); double t = 0; for (size_t i = 0; i + 1 < s.bytes.size(); i += 2) { std::vector<int> a(1, (unsigned char)s.bytes[i]); sound('M', a, ru().clock + t); t += (unsigned char)s.bytes[i + 1] / 200.0; } return t; }

// One command with its numbers worked out: how long it takes, in seconds.
inline double exec(int c, std::vector<int> a, const std::string &t) {
    State &s = st(); auto in = [](int v, int lo, int hi, int other) { return v < lo || v > hi ? other : v; };
    static const char *const coords[] = {"P01", "D01", "L0101", "Z0101", "B0101", "U0101", "F01", "W01", "O010", "Q0101", "K010", "J0101", "V010", "Y0101"};
    if (s.scale) { for (const char *k : coords) if (*k == c) for (size_t i = 0; k[i + 1]; i++) a[i] = scaled(a[i], k[i + 1] == '1'); if (c == 'z' || c == 'f') for (size_t i = 1; i < a.size(); i++) a[i] = scaled(a[i], !(i & 1)); if (c == 'G') for (size_t i = 2; i < a.size(); i++) a[i] = scaled(a[i], i & 1); }
    auto pts = [&]() { std::vector<Pt> p; for (size_t i = 1; i + 1 < a.size(); i += 2) { Pt q = {a[i], a[i + 1]}; p.push_back(q); } return p; };
    auto repeat = [&](int n, int k) { for (n = std::max(1, std::min(n, 500)); n > 0; n--) escape(k); };
    if (strchr("PLDzfBZUOQKJVYFWG", c)) s.drew = true;
    switch (c) {
        case 'I': { int k = in(a[0], 0, 5, 0); if (k < 2) palette(1); if (k == 3) palette(2); if (k == 4) palette(3); if (k == 0 || k == 2) attributes(); break; }
        case 'R': if (a[0] >= 0 && a[0] < 2 && s.res != 2 && a[0] != s.res) { int k[16]; memcpy(k, s.reg, sizeof k); size(a[0]); s.fg = (1 << s.planes) - 1; s.cx = std::min(s.cx, cols() - 1); } if (a[1] > 0 && a[1] < 4) palette(a[1]); break;
        case 'g': s.scale = in(a[0], 0, 2, 0); s.sw = s.w; s.sh = s.h; break;
        case 'S': { int p = in(a[0], 0, 15, 0), v = in(a[1], 0, 7, 0) << 8 | in(a[2], 0, 7, 0) << 4 | in(a[3], 0, 7, 0); if (p < 1 << s.planes) s.reg[reg_of(p)] = v; break; }
        case 'C': s.pen[in(a[0], 0, 3, 0)] = in(a[1], 0, 15, 0); break;
        case 'M': s.mode = in(a[0], 1, 4, 1); break;
        case 'T': if (a[0] == 1) { s.mtype = in(a[1], 1, 7, 3); if (s.mtype == 7) s.mtype = 3; s.msize = in(a[2], 1, 8, 1); }
            if (a[0] == 2) { s.ltype = in(a[1], 1, 7, 1); if (s.ltype == 7) { if (a[2] > 0 && a[2] < 33) s.urow = a[2]; } else if (a[2] > 0 && a[2] < 42) s.lwide = std::min(39, (a[2] - 1) | 1); if (!a[2] || a[2] > 49) s.lend = a[2]; } break;
        case 'A': s.fkind = in(a[0], 0, 4, 0); if (s.fkind == 4) { if (a[1] == 8) for (int y = 0; y < 16; y++) s.user[0].row[y] = (unsigned short)rnd(0, 0x7FFF); if (a[1] > 8) user_default(0); s.findex = a[1] > 7 || a[1] < 0 ? 0 : a[1]; } else s.findex = in(a[1], 1, s.fkind == 3 ? 12 : 24, 1); s.border = a[2] == 1; break;
        case 'H': if (a[0] == 1) { s.fkind = 0; s.mode = 2; s.border = true; } else { s.fkind = 1; s.mode = 1; s.border = false; } break;
        case 'E': s.effects = a[0] & 31; s.points = std::max(8, std::min(20, a[1])); s.turn = in(a[2], 0, 3, 0); break;
        case 'P': marker(a[0], a[1]); s.dx = a[0]; s.dy = a[1]; break;
        case 'L': { std::vector<Pt> p = {{a[0], a[1]}, {a[2], a[3]}}; polyline(p); s.dx = a[2]; s.dy = a[3]; break; }
        case 'D': { std::vector<Pt> p = {{s.dx, s.dy}, {a[0], a[1]}}; polyline(p); s.dx = a[0]; s.dy = a[1]; break; }
        case 'z': polyline(pts()); break;
        case 'f': area(pts()); break;
        case 'B': if (a[4]) area(rounded(a[0], a[1], a[2], a[3])); else { box(a[0], a[1], a[2], a[3], filling(), reg_of(s.pen[2])); if (s.border) { std::vector<Pt> p = {{a[0], a[1]}, {a[2], a[1]}, {a[2], a[3]}, {a[0], a[3]}}; outline(p); } } break;
        case 'Z': box(a[0], a[1], a[2], a[3], filling(), reg_of(s.pen[2])); break;
        case 'U': { std::vector<Pt> p = rounded(a[0], a[1], a[2], a[3]); if (a[4] > 0) area(p); else if (!a[4]) { p.push_back(p[0]); polyline(p); } break; }
        case 'O': area(curve(a[0], a[1], a[2], round_y(a[2]), 0, 3600)); break;
        case 'Q': area(curve(a[0], a[1], a[2], a[3], 0, 3600)); break;
        case 'K': polyline(curve(a[0], a[1], a[2], round_y(a[2]), a[3] * 10, a[4] * 10)); break;
        case 'J': polyline(curve(a[0], a[1], a[2], a[3], a[4] * 10, a[5] * 10)); break;
        case 'V': case 'Y': { bool e = c == 'Y'; std::vector<Pt> p = curve(a[0], a[1], a[2], e ? a[3] : round_y(a[2]), a[3 + e] * 10, a[4 + e] * 10); Pt q = {a[0], a[1]}; p.push_back(q); area(p); break; }
        case 'F': flood(a[0], a[1]); break;
        case 'W': s.text = t; letters(a[0], a[1], t); break;
        case 'G': blit(a); break;
        case 's': { int k = in(a[0], 0, 5, 0); if (k == 5) { s.rev = false; s.bg = 0; s.fg = (1 << s.planes) - 1; }
            if (k == 1) escape('d'); else if (k == 2) escape('J'); else { if (k != 3) escape('E'); if (k == 3 || k == 4) std::fill(s.px.begin(), s.px.end(), 0); } break; }
        case 'c': (a[0] == 1 ? s.fg : s.bg) = a[1] & 15; break;
        case 'p': s.cx = in(a[0], 0, cols() - 1, cols() - 1); s.cy = in(a[1], 0, rows() - 1, rows() - 1); break;
        case 'm': { int k = in(a[0], 0, 4, 0); repeat(a[1], "HABCD"[k]); break; }
        case 'r': escape(a[0] == 1 ? 'k' : 'j'); break;
        case 'v': s.rev = a[0] == 1; break;
        case 'w': s.wrap = a[0] == 1; break;
        case 'l': escape("loK"[in(a[0], 0, 2, 0)]); break;
        case 'd': repeat(a[0], 'M'); break;
        case 'i': repeat(a[1], a[0] == 1 ? 'L' : 'I'); break;
        case 't': return std::max(0, std::min(30, a[0]));
        case 'q': if (a[0] >= 9995 && a[0] <= 9999) { s.twice = 9999 - a[0]; return 2 / 60.0; } return (std::max(1, std::min(180, a[0])) + 1) / 60.0;
        case 'b': sound('b', a, ru().clock); return 0;
        case 'n': sound('n', a, ru().clock); return std::max(0, std::min(9999, a[4])) / 200.0;
        case 'N': if (a.size() == 2) s.bytes = t;
            switch (a[0]) { case 1: case 2: return midi(); case 4: case 5: return notes(0, s.bytes.size() / 6); case 6: return notes(std::max(0, a[1]), std::max(0, a[2])); } break;
        case 'X': switch (a[0]) {
            case 4: if (a[1] == 9999) s.zones.clear(); else if (a[1] == 9998 || a[1] == 9997) s.loopback = a[1] == 9998;
                else if (a.size() > 6 && a[1] >= 0 && a[1] < 48) { Zone z = {a[1], std::min(a[2], a[4]), std::min(a[3], a[5]), std::max(a[2], a[4]), std::max(a[3], a[5]), t.substr(0, (size_t)in(a[6], 0, 80, 0))};
                    for (size_t k = 0; k < s.zones.size(); k++) if (s.zones[k].id == z.id) { s.zones.erase(s.zones.begin() + k); break; }
                    s.zones.push_back(z); }
                break;
            case 0: if (!a[1] || a[2] || a[3] || a[4] || a[5]) { int keep = s.pen[0]; s.drew = true; for (int i = std::max(0, std::min(9999, a[5])); i > 0; i--) { int x = a[1] + rnd(0, std::max(0, a[3])), y = a[2] + rnd(0, std::max(0, a[4])); if (s.cycle) { s.cyclepen = s.cyclepen % ((1 << s.planes) - 1) + 1; s.pen[0] = s.cyclepen; } marker(x, y); } s.pen[0] = keep; } else { s.cycle = true; s.cyclepen = a[1]; }
                if (!a[1] && !a[2] && !a[3] && !a[4] && !a[5]) s.cycle = false;
                break;
            case 1: if (a[2] >= 0) s.reg[a[1] & 15] = a[2] & 0x777; break;
            case 2: { int k = a[1] == a[2]; s.lo[k] = a[1]; s.hi[k] = a[a.size() - 1]; break; }
            case 7: { int k = a[1] & 7; for (int y = 0; y < 16; y++) { int b = 0; for (int x = 0; x < 16; x++) b = b << 1 | ((t[y * 16 + x] | 32) == 'x'); s.user[k].row[y] = (unsigned short)b; } break; }
            case 9: if (a[1] == 0) s.bytes = t; else if (a[1] == 2) s.bytes.clear(); break;
            case 10: s.dx = scaled(a[1], false); s.dy = scaled(a[2], true); break;
            case 11: { std::vector<unsigned char> &m = s.mem[s.route & 1]; int k = a[2] & 15; if (!a[1]) { std::string b; for (int i = 0; i < (k ? 4000 : 32000); i++) b += (char)(a[3] == 256 ? rnd(0, 255) : a[3]); planes(b, k, m); } else planes(t, k, m);
                if (a[1] == 1) { planes(t, k, s.px); s.drew = true; } break; }
            case 12: for (int i = 0; i < 4; i++) s.reg[((a[1] & 3) * 4 + i) & 15] = a[2 + i] & 0x777; break;
            case 13: { auto w = [&](int i) -> int & { return s.math[i & 127]; }; switch (a[1]) { case 0: w(a[3]) = (short)a[2]; break; case 1: w(a[4]) = (short)(a[2] + a[3]); break; case 2: w(a[4]) = (short)(a[2] - a[3]); break; case 3: w(a[4]) = (short)(a[2] * a[3]); break; case 4: w(a[4]) = a[3] ? a[2] / a[3] : 0; break; case 5: w(a[4]) = a[3] ? a[2] % a[3] : 0; break;
                case 6: for (int i = std::max(0, a[2]); i <= std::min(127, a[3]); i++) s.math[i] = 0; break; case 7: { char b[16]; snprintf(b, sizeof b, "%d", w(a[3])); if (a[2] && a.size() > 5) { s.drew = true; letters(a[4], a[5], b); } else { for (char *q = b; *q; q++) console(*q); console(10); } } } break; }
            case 14: s.route = in(a[1], 0, 5, 0); break;
        } break;
    }
    return 0;
}

// The next piece of work (a command, a pass of a loop): how long it takes. Sets over at the end.
inline double unit() {
    Run &r = ru(); State &s = st(); r.units++;
    if (!r.redo.empty()) { blit(r.redo); r.redo.clear(); return 0; }
    if (!r.in) {
        while (!r.stack.empty() && r.stack.back().i >= r.stack.back().v->size()) r.stack.pop_back();
        if (r.stack.empty() || r.units > 3000000) { r.over = true; return 0; }
        const Item &i = (*r.stack.back().v)[r.stack.back().i++];
        if (i.kind == 'T') { for (unsigned char c : i.s) console(c); return 0; }
        if (i.kind == 'C' && i.cmd == '<' && r.live) { r.asking = true; r.kind = value(i.a[1]); r.echo = value(i.a[2]); r.typed.clear(); return 0; }
        if (i.kind != 'C' || i.cmd == '<' || i.cmd == '?') return 0;
        r.item = &i; r.pass = 0; r.at = 4; r.again = false;
        if (i.cmd == '&') { if (i.a.size() < 5 || i.s.empty()) return 0; r.in = true; r.x = i.a[0]; }
        else if (i.cmd == 'X' && i.a[0] == 8) {
            if (i.a[1] == 1 && i.a[2] == 1 && i.a[3] == 1 && i.a[4] == 1) { memcpy(s.first, s.reg, sizeof s.first); return 0; }
            if (!i.a[3]) { memcpy(s.reg, s.first, sizeof s.first); return 0; }
            r.in = true;
        } else if (i.cmd == 'X' && i.a[0] == 15) { r.in = true; r.x = 0; }
        else if (i.cmd == 'X' && i.a[0] == 9 && i.a[1] == 1) { if (r.stack.size() < 2) { parse(s.bytes, r.script); Frame f = {&r.script, 0}; r.stack.push_back(f); } return 0; }
        else {
            std::vector<int> a; for (int v : i.a) a.push_back(value(v));
            double w = exec(i.cmd, a, i.s);
            if (i.cmd == 'G' && s.twice && a[0] != 1 && a[0] != 4) { r.redo = a; w += (s.twice - 1) / 60.0; }
            return w;
        }
    }
    const Item &i = *r.item;
    if (i.cmd == 'X' && i.a[0] == 8) { rotate(i.a[1], i.a[2]); if (++r.pass > i.a[3]) r.in = false; return std::max(0, i.a[4]) / 200.0; }
    if (i.cmd == 'X') { // a fan of lines: anchor, from, axis, to, add, step, frames
        int x = i.a[3], y = i.a[4], &m = i.a[5] ? y : x, to = i.a[6], by = std::max(1, abs(i.a[8])), up = m <= to ? 1 : -1; m += up * r.pass * by; r.pass++;
        if ((m - to) * up >= 0 || r.pass > 2000) { r.in = false; return 0; }
        std::vector<Pt> p = {{i.a[1], i.a[2]}, {x, y}}; s.drew = true; polyline(p); return std::max(0, i.a[9]) / 60.0;
    }
    int c = (unsigned char)i.s[0]; std::vector<int> a, raw; size_t from = r.at, n = i.a.size();
    if (i.s.size() > 1) { int k = value(i.a[r.at++]); c = (unsigned char)i.s[std::max(0, std::min((int)i.s.size() - 1, k))]; }
    while ((int)a.size() < arity(c, a)) a.push_back(r.at < n ? value(i.a[r.at++]) : 0);
    std::string t = s.text; if (c == 'W' && i.mode == '@' && r.pass < (int)i.texts.size()) t = i.texts[r.pass];
    double w = 0;
    if (c == 'X' && a[0] == 8) { for (int k = 0; k <= a[3] && k < 99; k++) rotate(a[1], a[2]); } else if (known(c) && c != '&' && c != '<' && c != '?' && !(c == 'X' && (a[0] == 7 || a[0] == 9 || a[0] == 15 || (a[0] == 11 && a[1]))) && !(c == 'N' && a.size() == 2)) w = exec(c, a, t);
    if (c == 'G' && s.twice && a[0] != 1 && a[0] != 4) { r.redo = a; w += (s.twice - 1) / 60.0; }
    double wait = std::max(0, i.a[3]) / 200.0;
    if (i.mode == '|' && !r.again) { r.again = true; r.at = from; return w + wait; }
    r.again = false;
    if (r.at < n) return w + (i.mode == '|' ? wait : 0);
    int step = std::max(1, abs(i.a[2])), to = i.a[1], up = i.a[0] <= to ? 1 : -1; r.at = 4; r.pass++;
    if ((r.x - to) * up >= 0) r.in = false; else r.x += up * step;
    return w + wait;
}

inline void rewind(int res) { Run &r = ru(); fresh(res); r.stack.clear(); Frame f = {&r.items, 0}; r.stack.push_back(f); r.in = false; r.item = 0; r.x = 0; r.redo.clear(); r.clock = 0; r.per = 0; r.over = false; r.units = 0; r.live = r.asking = false; }

// At a modem's speed a command of the file waits until it is in.
inline void arrive() { Run &r = ru(); if (r.per > 0 && !r.in && r.redo.empty() && r.stack.size() == 1 && r.stack[0].i < r.items.size()) { const Item &i = r.items[r.stack[0].i]; r.clock = std::max(r.clock, (i.at + i.len) * r.per); } }

inline bool draws(const Item &i) { return (i.kind == 'C' && (strchr("PLDzfBUOQKJVYFWG", i.cmd) || (i.cmd == 'Z') || (i.cmd == 'X' && (i.a[0] == 0 || i.a[0] == 11 || i.a[0] == 15)) || (i.cmd == '&' && i.s.find_first_of("PLDzfBZUOQKJVYFWG") != std::string::npos))) || (i.kind == 'T' && i.s.find_first_not_of(" \r\n\t\x1a") != std::string::npos && i.s.find('\x1b') == std::string::npos && i.s.size() > 3); }
inline int shades() { State &s = st(); int n = 0; bool use[16] = {false}; for (unsigned char c : s.px) use[c & 15] = true; for (int i = 0; i < 16; i++) if (use[i]) { bool had = false; for (int k = 0; k < i; k++) if (use[k] && s.reg[k] == s.reg[i]) had = true; n += !had; } return n; }

// How much is on the screen: the pixels that don't have its commonest colour.
inline int content() {
    State &s = st(); int n[16] = {0}, best = 0; for (unsigned char c : s.px) n[c & 15]++;
    for (int i = 0; i < 16; i++) { int k = 0; for (int j = 0; j < 16; j++) if (s.reg[j] == s.reg[i]) k += n[j]; best = std::max(best, k); }
    return (int)s.px.size() - best;
}

// A show that ends with an empty screen: once more, to the last moment that had much on it (600 looks at most).
inline void fullest() {
    Run &r = ru(); int all = (int)st().px.size(), res = st().res, most = 0, every = (int)(r.units / 600) + 1;
    if (content() * 200 > all) return;
    State end = st(), best; size_t stop = r.stop, at = stop; rewind(res);
    while (!r.over && r.stack[0].i < stop) {
        r.clock += unit(); if (r.units % every) continue;
        int k = content(); if (k * 50 > all && k * 10 >= most * 7) { best = st(); at = r.stack.empty() ? stop : r.stack[0].i; }
        most = std::max(most, k);
    }
    if (most * 50 > all) { st() = best; r.stop = at; } else st() = end;
}

// To the finished picture: what comes after the last thing drawn may still set colours, but a screen wiped or
// faded out at the end is not the picture.
inline void still() {
    Run &r = ru(); size_t last = 0; for (size_t k = 0; k < r.items.size(); k++) if (draws(r.items[k])) last = k + 1;
    auto top = [&]() { return r.stack.empty() ? r.items.size() : r.stack[0].i; };
    while (!r.over && (top() < last || r.in || !r.redo.empty() || r.stack.size() > 1)) r.clock += unit();
    State keep = st(); int had = shades();
    while (!r.over && top() < r.items.size()) { const Item &i = r.items[top()]; if (i.kind == 'C' && (i.cmd == 's' || i.cmd == 'I' || i.cmd == 'R')) break; if (i.kind == 'T') break; r.clock += unit(); while (r.in) r.clock += unit(); }
    r.stop = top(); if (shades() * 2 < had) st() = keep;
    fullest();
}

// ------------------------------------------------------------------ in words

inline std::string &said() { static std::string s; return s; }
inline std::string num(int v) { // a number, or what a loop or chance puts there
    int n = v & 0xFFFF; std::string d = std::to_string(n);
    switch (v >> 20) { case T_RAND1: return "RANDOM"; case T_RAND2: return "RANDOM 2"; case T_X: return "X"; case T_Y: return "Y"; case T_PLUS: return "X+" + d; case T_MINUS: return "X-" + d; case T_FROM: return d + "-X"; case T_MATH: return "WORD " + d; }
    return std::to_string(v);
}
inline std::string pick(const char *list, int v, int from = 0) { // the v-th of "A|B|C"
    std::string l = list; size_t p = 0; for (int k = from; k < v; k++) { p = l.find('|', p); if (p == std::string::npos) return num(v); p++; }
    return v < from || v >> 20 ? num(v) : l.substr(p, l.find('|', p) - p);
}
inline std::string xy(const Item &i, size_t k) { return k + 1 < i.a.size() ? num(i.a[k]) + "," + num(i.a[k + 1]) : std::string(); }
inline std::string what(int c) {
    static const char *const n[] = {"AFILL STYLE", "BBOX", "CCOLOR", "DLINE ON", "ETEXT STYLE", "FFLOOD FILL", "GCOPY", "HHOLLOW", "ISTART AGAIN", "JARC", "KARC", "LLINE", "MMODE", "NMUSIC", "OCIRCLE", "PPOINT", "QELLIPSE",
        "RRESOLUTION", "SCOLOR SET", "TPOINT, LINE STYLE", "UROUND BOX", "VPIE", "WTEXT", "XSPECIAL", "YPIE", "ZBAR", "bSOUND", "cTEXT COLOR", "dDELETE LINES", "fPOLYGON", "gSCALE", "iINSERT LINES", "kCURSOR", "lCLEAR LINE", "mCURSOR MOVE",
        "nNOTE", "pCURSOR TO", "qWAIT", "rCURSOR KEPT", "sCLEAR", "tWAIT", "vREVERSE", "wWRAP", "zLINES", "&LOOP", "<ASKS THE CALLER", "?ASKS THE ATARI"};
    for (const char *k : n) if (k[0] == (char)c) return k + 1;
    return "NOT A COMMAND";
}
inline std::string effect(int v) { // " - LONG BELL": the twenty sounds as IG's own manual names them
    return v < 0 || v > 19 ? std::string() : " - " + pick("ALIEN INVASION|RED ALERT|GUNSHOT|LASER 1|JACKHAMMER|TELEPORT|EXPLOSION|LASER 2|LONG BELL|SURPRISE|RADIO BROADCAST|BOUNCE BALL|EERIE SOUND|HARLEY MOTORCYCLE|HELICOPTER|STEAM LOCOMOTIVE|WAVE|ROBOT WALK|PASSING PLANE|LANDING", v);
}
inline std::string words(const Item &i) {
    if (i.kind == 'T') { int n = 0; for (unsigned char c : i.s) n += c > 32; return n ? "TEXT ON THE SCREEN" : "LINE END"; }
    if (i.kind != 'C') return "NOT A COMMAND";
    const std::vector<int> &a = i.a; std::string w = what(i.cmd); auto at = [&](size_t k) { return k < a.size() ? num(a[k]) : std::string("0"); };
    int k = a.empty() ? 0 : a[0], k1 = a.size() > 1 ? a[1] : 0;
    switch (i.cmd) {
        case 'C': return w + " " + at(1) + " FOR " + pick("POINTS|LINES|FILLS|TEXT", k);
        case 'S': return w + " " + at(0) + ": R " + at(1) + " G " + at(2) + " B " + at(3);
        case 'L': return w + " " + xy(i, 0) + " TO " + xy(i, 2);
        case 'B': return (a[4] ? "ROUND " : "") + w + " " + xy(i, 0) + " TO " + xy(i, 2);
        case 'Z': case 'U': return w + " " + xy(i, 0) + " TO " + xy(i, 2);
        case 'D': case 'P': case 'F': case 'p': return w + " " + xy(i, 0);
        case 'O': return w + " " + xy(i, 0) + " RADIUS " + at(2);
        case 'Q': return w + " " + xy(i, 0) + " RADII " + xy(i, 2);
        case 'K': case 'V': return w + " " + xy(i, 0) + " RADIUS " + at(2) + ", " + at(3) + " TO " + at(4) + " DEGREES";
        case 'J': case 'Y': return w + " " + xy(i, 0) + " RADII " + xy(i, 2) + ", " + at(4) + " TO " + at(5) + " DEGREES";
        case 'z': case 'f': return w + " OF " + at(0) + " POINTS";
        case 'W': return w + " " + xy(i, 0) + ": " + i.s;
        case 'A': return w + " " + pick("HOLLOW|SOLID|PATTERN|HATCH|YOUR OWN", k) + (k > 1 ? " " + at(1) : "") + (a[2] ? ", OUTLINED" : "");
        case 'M': return w + " " + pick("REPLACE|TRANSPARENT|XOR|REVERSE TRANSPARENT", k, 1);
        case 'T': return k == 2 ? "LINE STYLE " + pick("SOLID|LONG DASH|DOTS|DASH DOT|DASH|DASH DOT DOT|YOUR OWN", k1, 1) + (a[2] > 0 && a[2] < 42 ? ", " + at(2) + " WIDE" : "") : "POINT STYLE " + pick("POINT|PLUS|STAR|SQUARE|CROSS|DIAMOND", k1, 1);
        case 'E': return w + " " + at(1) + " HIGH" + (k & 1 ? ", BOLD" : "") + (k & 2 ? ", LIGHT" : "") + (k & 4 ? ", SLANTED" : "") + (k & 8 ? ", UNDERLINED" : "") + (k & 16 ? ", OUTLINED" : "") + (a[2] ? ", TURNED" : "");
        case 'H': case 'v': case 'w': case 'g': return w + (k ? " ON" : " OFF");
        case 'R': return w + " " + pick("LOW|MEDIUM", k);
        case 'I': return w + ": " + pick("COLORS AND STYLES|COLORS|STYLES|IG COLORS|VDI COLORS|SCREEN", k);
        case 's': return w + " " + pick("THE SCREEN|TO THE CURSOR|FROM THE CURSOR|THE SCREEN|THE SCREEN|THE SCREEN", k);
        case 'G': return k == 1 ? "COPY SCREEN TO MEMORY" : k == 2 ? "COPY MEMORY TO SCREEN AT " + xy(i, 2) : k == 3 ? "COPY PART OF MEMORY TO " + xy(i, 6) : k == 4 ? "COPY IN MEMORY" : "COPY ON SCREEN TO " + xy(i, 6);
        case 't': return w + " " + at(0) + " S";
        case 'q': return k > 9000 ? std::string("COPIES TWICE") : w + " " + at(0) + " / 60 S";
        case 'c': return w + " " + at(1) + (k ? " FOR LETTERS" : " BEHIND THEM");
        case 'b': return k < 20 || k >> 20 ? w + " " + at(0) + effect(k) : w + ": " + pick("CHANGED|STOP|RESET|HOW OFTEN", k, 20) + (k == 20 && a.size() > 2 ? effect(a[2]) : k == 22 ? effect(k1) : "");
        case 'n': return w + " " + (a[3] >> 20 ? num(a[3]) : !a[3] ? std::string("OFF") : pick("C|C#|D|D#|E|F|F#|G|G#|A|A#|B", a[3] % 12) + std::to_string(a[3] / 12 - 1)) + (a[3] ? effect(k) : "") + ", VOICE " + (k1 >> 20 ? num(k1) : std::to_string(k1 + 1)) + ", " + at(4) + " / 200 S";
        case '<': return w + " FOR A " + (k1 == 0 ? "KEY" : k1 == 1 ? "LINE" : "CLICK");
        case '&': return w + " " + i.s + " FROM " + at(0) + " TO " + at(1) + (a[2] > 1 || a[2] >> 20 ? " BY " + at(2) : "");
        case 'X': switch (k) {
            case 0: return a[3] || a[4] ? "SPRAY " + at(5) + " POINTS" : "COLORS TAKE TURNS";
            case 1: case 12: return k == 1 ? "COLOR REGISTER " + at(1) : std::string("FOUR COLOR REGISTERS");
            case 2: return "RANGE OF RANDOM NUMBERS"; case 3: case 6: return "MOUSE BUTTON"; case 4: return k1 == 9999 ? "NO MOUSE ZONES" : k1 == 9998 ? "ZONES SEND COMMANDS BACK" : k1 == 9997 ? "ZONES SEND TO THE BOARD" : "MOUSE ZONE " + at(1) + " " + xy(i, 2) + " TO " + xy(i, 4); case 5: return "MODEM SETTING"; case 7: return "OWN PATTERN " + at(1);
            case 8: return "TURN COLORS " + at(1) + " TO " + at(2); case 9: return pick("COMMANDS INTO MEMORY|RUN THE COMMANDS IN MEMORY|FORGET THE COMMANDS", k1);
            case 10: return "LINES GO ON FROM " + xy(i, 1); case 11: return k1 ? "PICTURE LOADED" : "MEMORY CLEARED"; case 13: return "ARITHMETIC"; case 14: return "MEMORY SCREEN " + at(1); case 15: return "FAN OF LINES";
        } return w;
    }
    return w;
}

} // namespace igs

// ------------------------------------------------------------------ for BASIC

inline void igs_font(const char *g8, const char *g16) { memcpy(igs::font8(), g8, 2048); memcpy(igs::font16(), g16, 4096); igs::rom() = false; }
inline void igs_font_st(const char *g6, const char *g8, const char *g16) { memcpy(igs::font6(), g6, 1536); igs_font(g8, g16); igs::rom() = true; } // (a byte a row, the left dot its highest bit)
// A script: how many items it has. res 0 low, 1 medium, 2 high, -1 = what it looks like.
inline int32_t igs_load(const char *t, int32_t n, int32_t res) { igs::Run &r = igs::ru(); r.src.assign(t, n); igs::parse(r.src, r.items); igs::rewind(res < 0 ? igs::guess(r.items) : res); return (int32_t)r.items.size(); }
inline int32_t igs_commands() { int32_t n = 0; for (const igs::Item &i : igs::ru().items) n += i.kind == 'C'; return n; }
inline int32_t igs_res() { return igs::st().res; }
inline int32_t igs_w() { return igs::st().w; }
inline int32_t igs_h() { return igs::st().h; }
inline void igs_still() { igs::still(); }
// From the start, as a modem of baud bits a second brings it (0 = all at once).
inline void igs_play_begin(int32_t res, int32_t baud) { igs::rewind(res); igs::ru().per = baud > 0 ? 10.0 / baud : 0; }
// On to t seconds: 1 = something was drawn, + 2 = that was the end, + 4 = it waits for an answer (igs_live).
inline int32_t igs_play_to(double t) {
    igs::Run &r = igs::ru(); int32_t did = 0;
    while (!r.over) {
        if (r.asking) return did | 4;
        igs::arrive();
        if (r.clock > t) break;
        r.clock += igs::unit(); did = 1;
    }
    return did | (r.over && r.clock <= t ? 2 : 0);
}
// From here on < waits. (A run from the start, for the picture or the sound, passes it by.)
inline void igs_live() { igs::ru().live = true; }
// What it waits for: 0 a key, 1 a line, 2 and more a click; -1 nothing.
inline int32_t igs_asks() { igs::Run &r = igs::ru(); return !r.asking ? -1 : r.kind < 0 ? 0 : r.kind; }
// A key: 1 = that was the answer. ENTER ends every kind, so nothing can hang.
inline int32_t igs_key(int32_t c) {
    igs::Run &r = igs::ru(); if (!r.asking) return 0;
    bool show = r.echo == 1 || r.echo == 2;
    if (r.kind == 1 && c == 8) { if (!r.typed.empty()) { r.typed.pop_back(); if (show) for (char k : std::string("\10 \10")) igs::console(k); } return 0; }
    if (r.kind == 1 && c != 13) { if (c >= 32 && c < 256 && r.typed.size() < 255) { r.typed += (char)c; if (show) igs::console(c); } return 0; }
    if (r.kind > 1 && c != 13) return 0;
    if (show && r.kind < 2) { igs::console(c); if (c == 13) igs::console(10); }
    r.asking = false; return 1;
}
// A click at the picture's x, y: 1 = that was the answer. The lowest zone counts, 47 is "nowhere"; without that one a
// click beside the zones is none.
inline int32_t igs_click(int32_t x, int32_t y) {
    igs::Run &r = igs::ru(); igs::State &s = igs::st(); if (!r.asking || r.kind < 2) return 0;
    const igs::Zone *z = 0;
    for (const igs::Zone &k : s.zones) if (k.id == 47 || (x >= k.x1 && x <= k.x2 && y >= k.y1 && y <= k.y2)) if (!z || k.id < z->id) z = &k;
    if (!z && !s.zones.empty()) return 0;
    r.asking = false; if (!z) return 1;
    std::string t = z->s; if (r.echo == 1 || r.echo == 2) for (unsigned char k : t) igs::console(k);
    if (s.loopback && r.stack.size() < 2) { igs::parse(t, r.script); igs::Frame f = {&r.script, 0}; r.stack.push_back(f); }
    return 1;
}
// In a pause (t) at t seconds: when it is over; -1 = in none.
inline double igs_pause(double t) { igs::Run &r = igs::ru(); return r.item && r.item->cmd == 't' && !r.in && !r.over && r.clock > t ? r.clock : -1; }
// On until n items are done, whatever time that takes (igs_clock says); 2 = that was the end.
inline int32_t igs_play_items(int32_t n) {
    igs::Run &r = igs::ru();
    while (!r.over && (r.stack.empty() || r.stack[0].i < (size_t)std::max(0, n) || r.in || !r.redo.empty() || r.stack.size() > 1)) { igs::arrive(); r.clock += igs::unit(); }
    return r.over ? 2 : 1;
}
// The item that gave the picture's pixel x, y what it has now, -1 = none. It runs the script.
inline int32_t igs_who_by(int32_t x, int32_t y, int32_t upto) { // ... when upto items are done (-1: the finished picture)
    igs::Run &r = igs::ru(); igs::State &s = igs::st(); int res = s.res; if (x < 0 || y < 0 || x >= s.w || y >= s.h) return -1;
    size_t end = upto, at = (size_t)y * s.w + x; if (upto < 0) { igs::rewind(res); igs::still(); end = r.stop; } igs::rewind(res); int32_t who = -1; int was = s.px[at];
    while (!r.over && (r.stack.empty() || r.stack[0].i < end || r.in || !r.redo.empty() || r.stack.size() > 1)) { igs::unit(); if (s.px[at] != was) { was = s.px[at]; who = r.stack.empty() ? -1 : (int32_t)r.stack[0].i - 1; } }
    return who;
}
inline int32_t igs_who(int32_t x, int32_t y) { return igs_who_by(x, y, -1); }
// What item i is and does, in words: how long, then igs_text has it.
inline int32_t igs_words(int32_t i) { std::vector<igs::Item> &v = igs::ru().items; igs::said() = i < 0 || i >= (int32_t)v.size() ? "" : igs::words(v[i]); return (int32_t)igs::said().size(); }
inline void igs_text(char *d) { memcpy(d, igs::said().data(), igs::said().size()); }
// 1 = it has effects or notes in it, 2 = something in it takes time, 4 = it loops.
inline int32_t igs_has() { int32_t f = 0; for (const igs::Item &i : igs::ru().items) if (i.kind == 'C') { if (strchr("bnN", i.cmd) || (i.cmd == '&' && i.s.find_first_of("bnN") != std::string::npos)) f |= 1; if (strchr("tqn", i.cmd) || (i.cmd == 'X' && (i.a[0] == 8 || i.a[0] == 15)) || (i.cmd == '&' && i.a[3] > 0)) f |= 2; if (i.cmd == '&') f |= 4; } return f; }
inline double igs_clock() { return igs::ru().clock; }
inline int32_t igs_at() { igs::Run &r = igs::ru(); return (int32_t)(r.stack.empty() ? r.items.size() : r.stack[0].i); }
inline uint32_t igs_color(int32_t reg) { return igs::rgb(igs::st().reg[reg & 15]); }
inline void igs_image(uintptr_t dst) { igs::State &s = igs::st(); uint32_t c[16], *d = (uint32_t *)dst; for (int i = 0; i < 16; i++) c[i] = igs::rgb(s.reg[i]); for (size_t i = 0; i < s.px.size(); i++) d[i] = c[s.px[i] & 15]; }
// Item i: 0 where its bytes begin, 1 how many, 2 its letter (0 = text), 3 = 1 something is odd in it, 4 how many numbers; 10 + k: number k.
inline int32_t igs_item(int32_t i, int32_t what) {
    std::vector<igs::Item> &v = igs::ru().items; if (i < 0 || i >= (int32_t)v.size()) return -1; const igs::Item &t = v[i];
    switch (what) { case 0: return t.at; case 1: return t.len; case 2: return t.kind == 'T' ? 0 : t.cmd; case 3: return t.odd; case 4: return (int32_t)t.a.size(); }
    return what > 9 && what - 10 < (int32_t)t.a.size() ? t.a[what - 10] : -1;
}
#endif
