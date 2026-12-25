// rip_script.h - reads RIPscrip 1.54 (the BBS vector graphics of 1993), written from
// TeleGrafix's own specification. TOOLS/VECTOR-RIP feeds it. One pass makes both
//   the picture  as a terminal shows it: 16 colours, 640 x 350 (or any w x h)
//   the shapes   as SVG text, which DRAW's vector layers read (TOOLS/VECTOR VEC_read%)
// What has no shape of its own - flood fills, pasted clipboards, text, anything a viewport
// cuts off - becomes the outline of the pixels it drew. A pattern fill becomes the flat mix
// of its two colours. Not read: icon files, sounds, the text window (rip_notes says which of
// them were there). DEV/vector/unit.cpp tests it. How lines, ellipses, curves, stroke fonts and
// buttons lay their pixels is Kaleidotron's (MIT, src/decode/rip.rs), which was matched to other
// readers' pictures of real files. RIP layers (TOOLS/RIP-LAYER) draw with rip_live: the same,
// without the shapes, going on from where the layer's commands ended.
#ifndef DRAW_RIP_SCRIPT_H
#define DRAW_RIP_SCRIPT_H
#include <algorithm>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstring>
#include <map>
#include <string>
#include <vector>
#include "vector_trace.h"

namespace rips {

const double PI = 3.14159265358979323846, ASPECT = .7750; // an EGA pixel is that much wider than high

struct Clip { int w, h; std::vector<unsigned char> px; };

struct Btn { int w, h, orient, bevel, label, shade, bright, dark, surface, uline, corner, flags, flags2; };
struct Hot { int x0, y0, x1, y1; char kind; std::string label, host; int fl; }; // a mouse region / a button that is one (fl: 1 turns its colours, 2 clears the screen)

struct State {
    int w, h;
    std::vector<unsigned char> px, mark; // colours; what the command at hand drew: 1 its fill, 2 its line
    std::vector<unsigned char> ever;     // drawn at all
    std::vector<int> list;               // the marked places
    int pal[16];
    int vx0, vy0, vx1, vy1; bool von;
    int color, fcol, thick, lpat, xorm, mx, my, font, dir, size;
    unsigned char fpat[8];
    Clip clip;
    std::string svg, notes;
    std::string run, runkey; int lx, ly; // strokes with one style, collected
    bool cut;                            // something fell outside the viewport
    int objects;
    std::vector<size_t> at;              // where in svg each object starts
    std::vector<int> own;                // the object that drew each pixel last (-1 = none)
    bool drew;                           // the marked places are not in own yet
    std::string areas;
    bool quiet;                          // only the picture
    std::string fst, lst, fnt;           // the fill, line and font commands in force
    Btn btn; std::vector<Hot> hots;
};
inline State &st() { static State s; return s; }
inline unsigned char *glyphs() { static unsigned char g[2048]; return g; }

inline uint32_t ega(int v) {
    int r = ((v >> 2) & 1) * 170 + ((v >> 5) & 1) * 85, g = ((v >> 1) & 1) * 170 + ((v >> 4) & 1) * 85, b = (v & 1) * 170 + ((v >> 3) & 1) * 85;
    return 0xFF000000u | r << 16 | g << 8 | b;
}
inline void defpal(int *p) { // (the document swaps 7 and 20: 20 is the EGA's brown, 7 its light gray)
    static const int d[16] = {0, 1, 2, 3, 4, 5, 20, 7, 56, 57, 58, 59, 60, 61, 62, 63};
    memcpy(p, d, sizeof d);
}
inline void note(const char *t) { if (st().quiet) return; std::string &n = st().notes; if (n.find(t) == std::string::npos) { if (n.size()) n += ", "; n += t; } }

// ------------------------------------------------------------------ pixels

inline void plot(int x, int y, int c, int pen) { // on the whole picture
    State &s = st();
    if (!s.von || x < s.vx0 || y < s.vy0 || x > s.vx1 || y > s.vy1 || x < 0 || y < 0 || x >= s.w || y >= s.h) { s.cut = true; return; }
    size_t i = (size_t)y * s.w + x;
    if (pen == 2 && s.xorm) s.px[i] ^= c; else s.px[i] = c;
    if (!s.mark[i]) s.list.push_back((int)i);
    s.mark[i] = pen; s.ever[i] = 1;
}
inline void fillpx(int x, int y) { State &s = st(); plot(x, y, (s.fpat[y & 7] >> (7 - (x & 7))) & 1 ? s.fcol : 0, 1); }

// A line laid as whole runs, as the BGI does (a run length per row or column): outlines meet, so a
// flood stays inside. off counts along the line pattern.
inline void run(int fix, int from, int count, bool level, int pat, int &off) {
    State &s = st(); int to = from + count, step = count >= 0 ? 1 : -1, half = s.thick / 2;
    if (count > 0) to--; else { to++; off -= count; }
    int a = std::min(from, to), b = std::max(from, to);
    for (int k = a; k <= b; k++, off += step)
        if ((pat >> (15 - (off & 15))) & 1) for (int t = -half; t <= half; t++) plot(level ? k : fix + t, level ? fix + t : k, s.color, 2);
    if (count < 0) off -= count;
}
inline void line(int x1, int y1, int x2, int y2, bool solid) {
    int dx = abs(x2 - x1), dy = abs(y2 - y1), off = 0, pat = solid ? 0xFFFF : st().lpat;
    if (!pat) return;
    if (!dx) { run(x1, std::min(y1, y2), dy + 1, false, pat, off); return; }
    if (!dy) { run(y1, std::min(x1, x2), dx + 1, true, pat, off); return; }
    if (y1 >= y2) { std::swap(x1, x2); std::swap(y1, y2); }
    bool level = dx >= dy; int side = x1 > x2 ? -1 : 1, step = level ? side : 1, along = level ? x1 : y1, fix = level ? y1 : x1;
    int longer = level ? dx : dy, shorter = level ? dy : dx, whole = longer / shorter, up = longer % shorter, down = shorter * 2, err = up - down;
    up *= 2; int start = whole * step / 2 + step, end = start;
    if (!up && !(whole & 1)) start -= step;
    if (whole & 1) err += shorter;
    run(fix, along, start, level, pat, off); along += start; fix += level ? 1 : side;
    for (int i = 0; i < shorter - 1; i++) {
        int n = whole * step; err += up; if (err > 0) { n += step; err -= down; }
        run(fix, along, n, level, pat, off); along += n; fix += level ? 1 : side;
    }
    run(fix, along, end, level, pat, off);
}

struct Pt { double x, y; };
inline int rnd(double v) { return (int)floor(v + .5); }

inline void polyfill(const std::vector<Pt> &p) { // even-odd, its sides' pixels too
    State &s = st();
    if (p.size() < 2) return;
    double lo = 1e9, hi = -1e9;
    for (size_t i = 0; i < p.size(); i++) { lo = std::min(lo, p[i].y); hi = std::max(hi, p[i].y); }
    std::vector<double> xs;
    for (int y = std::max(-1, (int)ceil(lo)); y <= std::min(s.h, (int)floor(hi)); y++) {
        xs.clear();
        for (size_t i = 0; i < p.size(); i++) {
            Pt a = p[i], b = p[(i + 1) % p.size()];
            if (a.y == b.y) { if (a.y == y) for (int x = std::max(-1, rnd(std::min(a.x, b.x))); x <= std::min(s.w, rnd(std::max(a.x, b.x))); x++) fillpx(x, y); continue; }
            if (a.y > b.y) std::swap(a, b);
            if (y >= a.y && y < b.y) xs.push_back(a.x + (y - a.y) * (b.x - a.x) / (b.y - a.y));
            else if (y == b.y) fillpx(rnd(b.x), y);
        }
        std::sort(xs.begin(), xs.end());
        for (size_t i = 0; i + 1 < xs.size(); i += 2) for (int x = std::max(-1, rnd(xs[i])); x <= std::min(s.w, rnd(xs[i + 1])); x++) fillpx(x, y);
    }
}

inline void arcpts(double cx, double cy, double a0, double a1, double rx, double ry, std::vector<Pt> &v) {
    if (a1 < a0) a1 += 360;
    int n = std::max(8, (int)((a1 - a0) / 360 * std::max(24.0, 3 * std::max(rx, ry))));
    for (int i = 0; i <= n; i++) { double a = (a0 + (a1 - a0) * i / n) * PI / 180; Pt p = {cx + rx * cos(a), cy - ry * sin(a)}; v.push_back(p); }
}
// The outline of an ellipse between two angles (0 = right, up is 90), each pixel handed to f.
template <class F> inline void around(int rx, int ry, int a0, int a1, F f) {
    if (!ry) { ry = 1; rx--; }
    if (rx <= 0) rx = 1;
    int64_t x = 0, y = ry, a = (int64_t)rx * rx, b = (int64_t)ry * ry, c1 = -(a / 4 + rx % 2 + b), c2 = -(b / 4 + ry % 2 + a), c3 = -(b / 4 + ry % 2), t = -(a * y), dx = 0, dy = -2 * a * y;
    bool skip = false, full = a1 - a0 >= 360;
    a0 %= 360; a1 %= 360;
    auto in = [&](int g) { g %= 360; return full || (a1 < a0 ? g <= a1 || g >= a0 : g >= a0 && g <= a1); };
    while (y >= 0 && x <= rx) {
        int g = y ? (int)floor(90 - atan((double)x / y) * 180 / PI + .5) : 0;
        if (!skip) {
            if ((x || y) && in(180 - g)) f((int)-x, (int)-y);
            if (x && y) { if (in(g)) f((int)x, (int)-y); if (in(180 + g)) f((int)-x, (int)y); }
            if (in(360 - g)) f((int)x, (int)y);
        }
        skip = false;
        if (t + b * x <= c1 || t + a * y <= c3) {
            x++; dx += 2 * b; t += dx;
            if (!(t + b * x <= c1 || t + a * y <= c3) && t - a * y > c2) skip = true;
        } else if (t - a * y > c2) {
            y--; dy += 2 * a; t += dy;
            if (t + b * x <= c1 || t + a * y <= c3) skip = true;
        } else { x++; dx += 2 * b; t += dx; y--; dy += 2 * a; t += dy; }
    }
}
inline void ring(int cx, int cy, int rx, int ry, int a0, int a1) {
    int c = st().color; bool fat = st().thick > 1;
    around(rx, ry, a0, a1, [&](int x, int y) {
        plot(cx + x, cy + y, c, 2); if (!fat) return;
        if (abs(x) * ry > abs(y) * rx) { plot(cx + x - 1, cy + y, c, 2); plot(cx + x + 1, cy + y, c, 2); } else { plot(cx + x, cy + y - 1, c, 2); plot(cx + x, cy + y + 1, c, 2); }
    });
}
inline void disc(int cx, int cy, int rx, int ry) {
    std::map<int, std::pair<int, int> > rows;
    around(rx, ry, 0, 360, [&](int x, int y) { auto e = rows.insert(std::make_pair(y, std::make_pair(x, x))).first; e->second.first = std::min(e->second.first, x); e->second.second = std::max(e->second.second, x); });
    for (auto &r : rows) for (int x = r.second.first; x <= r.second.second; x++) fillpx(cx + x, cy + r.first);
}
inline void polyline(const std::vector<Pt> &v, bool closed, bool solid) {
    if (v.size() == 1) line(rnd(v[0].x), rnd(v[0].y), rnd(v[0].x), rnd(v[0].y), solid);
    for (size_t i = 0; i + 1 < v.size() + (closed ? 1 : 0); i++) {
        const Pt &a = v[i], &b = v[(i + 1) % v.size()];
        line(rnd(a.x), rnd(a.y), rnd(b.x), rnd(b.y), solid);
    }
}

inline void flood(int x, int y, int border) {
    State &s = st();
    int x0 = std::max(0, s.vx0), y0 = std::max(0, s.vy0), x1 = std::min(s.w - 1, s.vx1), y1 = std::min(s.h - 1, s.vy1);
    if (!s.von || x < x0 || y < y0 || x > x1 || y > y1) return;
    std::vector<unsigned char> seen((size_t)s.w * s.h, 0);
    std::vector<int> todo(1, y * s.w + x), area;
    auto free = [&](int i) { return !seen[i] && s.px[i] != border; };
    if (!free(todo[0])) return;
    while (!todo.empty()) {
        int i = todo.back(); todo.pop_back();
        if (!free(i)) continue;
        int yy = i / s.w, a = i % s.w, b = a;
        while (a > x0 && free(yy * s.w + a - 1)) a--;
        while (b < x1 && free(yy * s.w + b + 1)) b++;
        for (int k = a; k <= b; k++) { seen[yy * s.w + k] = 1; area.push_back(yy * s.w + k); }
        for (int d = -1; d <= 1; d += 2) {
            int ny = yy + d; if (ny < y0 || ny > y1) continue;
            bool in = false;
            for (int k = a; k <= b; k++) { bool f = free(ny * s.w + k); if (f && !in) todo.push_back(ny * s.w + k); in = f; }
        }
    }
    for (size_t k = 0; k < area.size(); k++) fillpx(area[k] % s.w, area[k] / s.w);
}

// ------------------------------------------------------------------ shapes (colours as \1 index share, filled in at the end)

inline std::string ink(int idx, int share) { std::string t = "\1"; t += (char)('A' + idx); t += (char)('A' + share); return t; }
inline std::string fillink() { // the fill's colour, a pattern as its mix with colour 0
    State &s = st(); int n = 0;
    for (int i = 0; i < 8; i++) for (int b = 0; b < 8; b++) n += (s.fpat[i] >> b) & 1;
    return ink(s.fcol, n >= 64 ? 32 : n / 2);
}
inline std::string f(const char *fmt, double a = 0, double b = 0, double c = 0, double d = 0, double e = 0, double g = 0) {
    char t[256]; snprintf(t, sizeof t, fmt, a, b, c, d, e, g); return t;
}
inline void out(const std::string &t) { State &s = st(); s.at.push_back(s.svg.size()); s.svg += t; s.svg += '\n'; s.objects++; }
inline std::string pen(bool solid) { // the stroke's attributes
    State &s = st();
    std::string t = "stroke=\"" + ink(s.color, 32) + f("\" stroke-width=\"%g\"", s.thick);
    if (solid || s.lpat == 0xFFFF) return t + (s.thick == 1 ? " stroke-linecap=\"square\"" : "") + " stroke-linejoin=\"round\"";
    if (!s.lpat) return t;
    int first = 0; // the pattern from where a dash starts
    while (first < 16 && !(((s.lpat >> (15 - first)) & 1) && !((s.lpat >> (15 - ((first + 15) & 15))) & 1))) first++;
    if (first == 16) return t;
    std::string d; int n = 0, on = 1;
    for (int k = 0; k <= 16; k++) {
        int b = k < 16 ? (s.lpat >> (15 - ((first + k) & 15))) & 1 : !on;
        if (b != on) { d += f(d.empty() ? "%g" : " %g", n); n = 0; on = b; }
        n++;
    }
    return t + " stroke-dasharray=\"" + d + "\"" + (first ? f(" stroke-dashoffset=\"%g\"", 16 - first) : "");
}
inline void flush() {
    State &s = st();
    if (s.quiet || s.run.empty()) return;
    out(s.runkey[0] == 'X' ? "<path d=\"" + s.run + "\" fill=\"" + s.runkey.substr(1) + "\"/>" : "<path d=\"" + s.run + "\" fill=\"none\" " + s.runkey + "/>");
    s.run.clear();
}
inline void begin() { State &s = st(); for (size_t i = 0; i < s.list.size(); i++) s.mark[s.list[i]] = 0; s.list.clear(); s.cut = false; s.drew = true; }

// The command's pixels are the last object's (or the strokes' being collected).
inline void owned() { State &s = st(); if (s.quiet || !s.drew) return; s.drew = false; int k = s.run.empty() ? s.objects - 1 : s.objects; for (size_t i = 0; i < s.list.size(); i++) s.own[s.list[i]] = k; }
// A flood fill as the outline of its pixels. A curve is a smooth one as a shape, up to a pixel off the
// pixels the flood stopped at, and what was behind would show between them: so the fill goes under the lines
// round it (before the first object that is drawn after all that it covers) and on by a pixel below them - as
// it does into a border of its own colour.
inline void flooded() {
    State &s = st(); if (s.quiet || s.list.empty()) return;
    s.drew = false; flush(); int from = -1, x0 = s.w, y0 = s.h, x1 = -1, y1 = -1; std::string col = fillink(); bool plain = (unsigned char)col[2] - 'A' == 32;
    for (size_t i = 0; i < s.list.size(); i++) from = std::max(from, s.own[s.list[i]]);
    from++;
    std::vector<int> more;
    for (size_t i = 0; i < s.list.size(); i++) {
        int x = s.list[i] % s.w, y = s.list[i] / s.w;
        for (int v = std::max(0, y - 1); v <= std::min(s.h - 1, y + 1); v++) for (int u = std::max(0, x - 1); u <= std::min(s.w - 1, x + 1); u++) {
            int k = v * s.w + u; if (s.mark[k]) continue;
            if (s.own[k] >= from || (plain && s.px[k] == s.fcol)) { s.mark[k] = 1; more.push_back(k); }
        }
    }
    size_t own = s.list.size(); s.list.insert(s.list.end(), more.begin(), more.end());
    for (size_t i = 0; i < s.list.size(); i++) { int x = s.list[i] % s.w, y = s.list[i] / s.w; x0 = std::min(x0, x); x1 = std::max(x1, x); y0 = std::min(y0, y); y1 = std::max(y1, y); }
    std::vector<vtrace::Loop> v; std::string d;
    vtrace::loops(x0, y0, x1, y1, [&](int x, int y) { return s.mark[(size_t)y * s.w + x] == 1; }, v);
    vtrace::path(v, d); d = "<path d=\"" + d + "\" fill=\"" + col + "\" fill-rule=\"evenodd\"/>\n";
    size_t p = from < s.objects ? s.at[from] : s.svg.size();
    s.svg.insert(p, d); s.at.insert(s.at.begin() + from, p); s.objects++;
    for (size_t i = from + 1; i < s.at.size(); i++) s.at[i] += d.size();
    for (size_t i = 0; i < s.own.size(); i++) if (s.own[i] >= from) s.own[i]++;
    for (size_t i = 0; i < more.size(); i++) s.mark[more[i]] = 0;
    s.list.resize(own); for (size_t i = 0; i < own; i++) s.own[s.list[i]] = from;
}
// What the command drew with pen as the outline of its pixels.
inline void traced(int which, const std::string &colour) {
    State &s = st(); int x0 = s.w, y0 = s.h, x1 = -1, y1 = -1; if (s.quiet) return;
    for (size_t i = 0; i < s.list.size(); i++) if (s.mark[s.list[i]] == which) {
        int x = s.list[i] % s.w, y = s.list[i] / s.w;
        x0 = std::min(x0, x); x1 = std::max(x1, x); y0 = std::min(y0, y); y1 = std::max(y1, y);
    }
    if (x1 < 0) return;
    std::vector<vtrace::Loop> v; std::string d;
    vtrace::loops(x0, y0, x1, y1, [&](int x, int y) { return s.mark[(size_t)y * s.w + x] == which; }, v);
    vtrace::path(v, d);
    flush(); out("<path d=\"" + d + "\" fill=\"" + colour + "\" fill-rule=\"evenodd\"/>");
}

// The command's shape: el with its fill and / or stroke, or its pixels when the viewport cut it.
inline void shape(const std::string &el, bool fills, bool strokes, bool solid) {
    State &s = st(); if (s.quiet) return;
    if (s.xorm && strokes && !fills) { note("XOR drawing"); return; }
    if (!s.von || s.list.empty()) return;
    if (s.cut) { if (fills) traced(1, fillink()); if (strokes) traced(2, ink(s.color, 32)); return; }
    flush();
    if (!solid && !s.lpat && strokes) { // no outline: the fill goes to the middles of its outermost pixels, and takes them whole
        strokes = false;
        if (fills) { out(el + " fill=\"" + fillink() + "\" stroke=\"" + fillink() + "\" stroke-width=\"1\" stroke-linejoin=\"round\"/>"); return; }
    }
    if (fills || strokes) out(el + " fill=\"" + (fills ? fillink() : std::string("none")) + "\"" + (strokes ? " " + pen(solid) : "") + "/>");
}
// A stroke that joins the ones before it. d = its path without the start.
inline void joins(int x0, int y0, const std::string &d, int x1, int y1) {
    State &s = st(); if (s.quiet) return;
    if (s.xorm) { note("XOR drawing"); return; }
    if (!s.von || s.list.empty()) return;
    if (s.cut) { traced(2, ink(s.color, 32)); return; }
    std::string k = pen(false);
    if (!s.run.empty() && s.runkey == k && s.lpat == 0xFFFF && s.lx == x0 && s.ly == y0) s.run += d;
    else {
        if (s.run.empty() || s.runkey != k || s.run.size() > 20000) flush();
        s.runkey = k; s.run += f("M%g %g", x0 + .5, y0 + .5) + d;
    }
    s.lx = x1; s.ly = y1;
}
inline std::string arcd(double cx, double cy, double a0, double a1, double rx, double ry) { // cubic pieces after its first point
    std::string d; if (a1 < a0) a1 += 360;
    int n = std::max(1, (int)ceil((a1 - a0) / 90 - 1e-9)); double st = (a1 - a0) / n * PI / 180, k = 4.0 / 3 * tan(st / 4);
    for (int i = 0; i < n; i++) {
        double a = a0 * PI / 180 + st * i, b = a + st;
        d += f("C%.3f %.3f %.3f %.3f %.3f %.3f", cx + rx * (cos(a) - k * sin(a)), cy - ry * (sin(a) + k * cos(a)), cx + rx * (cos(b) + k * sin(b)), cy - ry * (sin(b) - k * cos(b)), cx + rx * cos(b), cy - ry * sin(b));
    }
    return d;
}

// ------------------------------------------------------------------ commands

struct Args { // MegaNums
    const char *p, *e; bool ok;
    int n(int digits = 2) {
        int v = 0, k = 0;
        for (; k < digits && p < e; k++, p++) {
            int c = *p; c = c >= '0' && c <= '9' ? c - '0' : c >= 'A' && c <= 'Z' ? c - 'A' + 10 : c >= 'a' && c <= 'z' ? c - 'a' + 10 : -1;
            if (c < 0) break;
            v = v * 36 + c;
        }
        if (!k) ok = false;
        return v;
    }
};

// The BGI's stroke fonts 1 - 10 (Borland .CHR files): a glyph is moves and lines.
struct Chr { bool ok; int high; struct { std::vector<int> s; int w; bool has; } g[256]; };
inline Chr &chr(int n) { static Chr c[11]; return c[n < 1 || n > 10 ? 0 : n]; }
inline int big(int v) { // at the size in force
    static const int up[11] = {1, 6, 2, 3, 1, 4, 5, 2, 5, 3, 4}, down[11] = {1, 10, 3, 4, 1, 3, 3, 1, 2, 1, 1};
    int z = std::min(10, std::max(1, st().size)); return v * up[z] / down[z];
}
inline bool stroked() { State &s = st(); return s.font > 0 && s.font < 11 && chr(s.font).ok; }
inline void measure(const std::string &t, int &w, int &h) {
    State &s = st(); int z = std::min(10, std::max(1, s.size)); w = 0;
    if (!stroked()) { w = 8 * z * (int)t.size(); h = 8 * z; } else {
        Chr &c = chr(s.font); h = big(c.high);
        for (unsigned char k : t) w += big(c.g[k].has ? c.g[k].w : 8);
    }
    if (s.dir) std::swap(w, h);
}
// t from x, y (its top left corner) in the colour in force; how far it went. A stroke font is always thin and whole.
inline int letters(int x, int y, const std::string &t) {
    State &s = st(); int z = std::min(10, std::max(1, s.size)), g = 8 * z, at = 0;
    if (stroked()) {
        Chr &c = chr(s.font); int th = s.thick, h = big(c.high); s.thick = 1;
        for (unsigned char k : t) {
            if (!c.g[k].has) { at += big(8); continue; }
            const std::vector<int> &v = c.g[k].s; int px = s.dir ? x : x + at, py = s.dir ? y + at : y;
            for (size_t i = 0; i + 2 < v.size(); i += 3) {
                int nx = s.dir ? x + big(v[i + 2]) : x + at + big(v[i + 1]), ny = s.dir ? y + at + big(v[i + 1]) : y + h - big(v[i + 2]);
                if (v[i]) line(px, py, nx, ny, true);
                px = nx; py = ny;
            }
            at += big(c.g[k].w);
        }
        s.thick = th; return at;
    }
    if (s.font) note("a font that is not there (drawn with the 8x8 font)");
    for (size_t i = 0; i < t.size(); i++) {
        const unsigned char *q = glyphs() + (unsigned char)t[i] * 8;
        for (int v = 0; v < g; v++) for (int u = 0; u < g; u++) {
            if (!((q[v / z] >> (7 - u / z)) & 1)) continue;
            int along = (int)i * g + u;
            if (s.dir) plot(x + v, y + (int)t.size() * g - 1 - along, s.color, 2); else plot(x + along, y + v, s.color, 2);
        }
    }
    return (int)t.size() * g;
}
inline void text(int x, int y, const std::string &t) {
    State &s = st(); begin();
    int n = letters(s.vx0 + x, s.vy0 + y, t);
    if (s.xorm) note("XOR drawing"); else traced(2, ink(s.color, 32));
    s.mx = s.dir ? x : x + n; s.my = y;
}

// ------------------------------------------------------------------ buttons (RIP_BUTTON; the insets are the specification's table)

inline void box(int x0, int y0, int x1, int y1, int tl, int br) { // its top and left in tl, the rest in br
    for (int x = x0; x <= x1; x++) { plot(x, y0, tl, 3); plot(x, y1, br, 3); }
    for (int y = y0 + 1; y < y1; y++) { plot(x0, y, tl, 3); plot(x1, y, br, 3); }
}
inline void corners(int x0, int y0, int x1, int y1, int c) { plot(x0, y0, c, 3); plot(x1, y0, c, 3); plot(x0, y1, c, 3); plot(x1, y1, c, 3); }
inline void inked() { // the command's pixels as shapes, one a colour
    State &s = st(); if (s.quiet) return;
    bool had[16] = {false}; for (int i : s.list) had[s.px[i] & 15] = true;
    for (int k = 0; k < 16; k++) if (had[k]) { for (int i : s.list) s.mark[i] = s.px[i] == k ? 1 : 3; traced(1, ink(k, 32)); }
}
inline void grab(int x0, int y0, int x1, int y1) {
    State &s = st(); s.clip.w = x1 - x0 + 1; s.clip.h = y1 - y0 + 1; s.clip.px.clear();
    for (int y = y0; y <= y1; y++) for (int x = x0; x <= x1; x++) s.clip.px.push_back(x < 0 || y < 0 || x >= s.w || y >= s.h ? 0 : s.px[(size_t)y * s.w + x]);
}
inline void button(int x0, int y0, int x1, int y1, int hot, int how, const std::string &t) {
    State &s = st(); Btn &b = s.btn; int keep = s.xorm, col = s.color; s.xorm = 0; begin();
    std::string label, host; size_t p = t.find("<>");
    if (p != std::string::npos) { size_t q = t.find("<>", p + 2); label = t.substr(p + 2, q == std::string::npos ? q : q - p - 2); if (q != std::string::npos) host = t.substr(q + 2); }
    if (b.flags & 1) { if (!s.clip.w) { s.xorm = keep; return; } x1 = x0 + s.clip.w - 1; y1 = y0 + s.clip.h - 1; }
    else if (b.w > 0 && b.h > 0) { x1 = x0 + b.w - 1; y1 = y0 + b.h - 1; }
    if (x0 > x1) std::swap(x0, x1);
    if (y0 > y1) std::swap(y0, y1);
    int e = b.flags & 512 ? b.bevel : 0;
    if (b.flags & 16) { box(x0 - e - 2, y0 - e - 2, x1 + e + 2, y1 + e + 2, b.dark, b.bright); corners(x0 - e - 2, y0 - e - 2, x1 + e + 2, y1 + e + 2, b.corner); box(x0 - e - 1, y0 - e - 1, x1 + e + 1, y1 + e + 1, 0, 0); }
    if (b.flags & 128) note("icon files");
    for (int y = y0; y <= y1; y++) for (int x = x0; x <= x1; x++) plot(x, y, b.flags & 1 ? s.clip.px[(size_t)(y - y0) * s.clip.w + x - x0] : b.surface, 3);
    for (int i = 1; i <= e; i++) { box(x0 - i, y0 - i, x1 + i, y1 + i, b.bright, b.dark); corners(x0 - i, y0 - i, x1 + i, y1 + i, b.corner); }
    if (b.flags & 32768) box(x0, y0, x1, y1, b.dark, b.bright);
    if (b.flags & 8) {
        static const int hi[8] = {11, 24, 39, 74, 149, 199, 249, 299}, ix[9] = {1, 3, 4, 6, 7, 8, 10, 11, 13}, iy[9] = {1, 2, 3, 5, 5, 6, 7, 8, 9};
        int k = 0; while (k < 8 && y1 - y0 + 1 > hi[k]) k++;
        box(x0 + ix[k], y0 + iy[k], x1 - ix[k], y1 - iy[k], b.dark, b.bright); box(x0 + ix[k] + 1, y0 + iy[k] + 1, x1 - ix[k] - 1, y1 - iy[k] - 1, b.bright, b.dark);
    }
    if (b.flags & 64) { grab(x0 - e, y0 - e, x1 + e, y1 + e); b.flags = (b.flags & ~(64 | 128 | 256 | 512 | 8 | 32768)) | 1; }
    if (label.size()) {
        int w, h, in = b.flags & 8 ? 20 : 10; measure(label, w, h);
        int x = b.flags2 & 8 ? x0 + in : b.flags2 & 16 ? x1 - in - w : x0 + (x1 - x0 + 1 - w) / 2, y = y0 + (y1 - y0 + 1 - h) / 2;
        if (b.orient == 0) y = y0 - e - h - 2; else if (b.orient == 4) y = y1 + e + 2; else if (b.orient == 1) x = x0 - e - w - 2; else if (b.orient == 3) x = x1 + e + 2;
        if (b.flags & 32) { s.color = b.shade; letters(x + 1, y + 1, label); }
        s.color = b.label; letters(x, y, label);
        size_t k = 0; while (k < label.size() && toupper((unsigned char)label[k]) != toupper(hot)) k++;
        if (k < label.size() && hot && !s.dir) {
            int a, c; measure(label.substr(0, k), a, h); measure(label.substr(k, 1), c, h); s.color = b.uline;
            if (b.flags2 & 2) letters(x + a, y, label.substr(k, 1));
            if (b.flags & 2048) for (int u = 0; u < c - 1; u++) plot(x + a + u, y + h + (strchr("gjpqyQ", label[k]) ? 1 : 0), b.uline, 3);
        }
    }
    if ((how & 1) && (b.flags & 2)) for (int y = y0 - e; y <= y1 + e; y++) for (int x = x0 - e; x <= x1 + e; x++) if (x >= 0 && y >= 0 && x < s.w && y < s.h) plot(x, y, 15 - (s.px[(size_t)y * s.w + x] & 15), 3);
    s.color = col; s.xorm = keep; inked();
    if (b.flags & 1024) { Hot q = {x0 - e, y0 - e, x1 + e, y1 + e, 'U', label, host, (b.flags & 2 ? 1 : 0) | (b.flags & 4 ? 2 : 0)}; s.hots.push_back(q); }
}

inline void wipe(bool all) { // the viewport (all: the screen) in colour 0
    State &s = st(); s.run.clear(); begin();
    if (all || (s.von && s.vx0 <= 0 && s.vy0 <= 0 && s.vx1 >= s.w - 1 && s.vy1 >= s.h - 1)) {
        std::fill(s.px.begin(), s.px.end(), 0); std::fill(s.ever.begin(), s.ever.end(), 0); s.svg.clear(); s.objects = 0; s.at.clear(); s.own.assign(s.quiet ? 0 : s.px.size(), -1);
    } else if (s.von) {
        int k = s.fcol; unsigned char p[8]; memcpy(p, s.fpat, 8); memset(s.fpat, 255, 8); s.fcol = 0;
        for (int y = s.vy0; y <= s.vy1; y++) for (int x = s.vx0; x <= s.vx1; x++) fillpx(x, y);
        traced(1, ink(0, 32)); s.fcol = k; memcpy(s.fpat, p, 8);
    }
}
inline void reset() {
    State &s = st();
    s.vx0 = s.vy0 = 0; s.vx1 = s.w - 1; s.vy1 = s.h - 1; s.von = true; defpal(s.pal); s.clip.w = 0; s.hots.clear(); wipe(true);
}

inline void one(char level, char c, Args a) {
    State &s = st();
    static const unsigned char pats[12][8] = {{0, 0, 0, 0, 0, 0, 0, 0}, {255, 255, 255, 255, 255, 255, 255, 255}, {255, 255, 0, 0, 255, 255, 0, 0}, {1, 2, 4, 8, 16, 32, 64, 128},
        {0xE0, 0xC1, 0x83, 7, 14, 28, 56, 112}, {0xF0, 0x78, 0x3C, 0x1E, 15, 0x87, 0xC3, 0xE1}, {0xA5, 0xD2, 0x69, 0xB4, 0x5A, 0x2D, 0x96, 0x4B}, {255, 0x88, 0x88, 0x88, 255, 0x88, 0x88, 0x88},
        {0x81, 0x42, 0x24, 0x18, 0x18, 0x24, 0x42, 0x81}, {0xCC, 0x33, 0xCC, 0x33, 0xCC, 0x33, 0xCC, 0x33}, {0x80, 0, 8, 0, 0x80, 0, 8, 0}, {0x88, 0, 0x22, 0, 0x88, 0, 0x22, 0}};
    int ox = s.vx0, oy = s.vy0;
    if (level == '1') {
        if (c == 'C') {
            int x0 = a.n() + ox, y0 = a.n() + oy, x1 = a.n() + ox, y1 = a.n() + oy;
            if (!a.ok || x0 < 0 || y0 < 0 || x1 < x0 || y1 < y0 || x1 >= s.w || y1 >= s.h) return;
            grab(x0, y0, x1, y1);
        } else if (c == 'P') {
            int x = a.n() + ox, y = a.n() + oy, how = a.n();
            if (!a.ok || !s.clip.w || x + s.clip.w > s.w) return;
            begin(); int keep = s.xorm; s.xorm = 0;
            for (int v = 0; v < s.clip.h; v++) for (int u = 0; u < s.clip.w; u++) {
                if (y + v < 0 || y + v >= s.h) continue;
                int n = s.clip.px[(size_t)v * s.clip.w + u], o = s.px[(size_t)(y + v) * s.w + x + u];
                n = how == 1 ? n ^ o : how == 2 ? n | o : how == 3 ? n & o : how == 4 ? 15 - n : n;
                plot(x + u, y + v, n, 3);
            }
            s.xorm = keep;
            inked();
        } else if (c == 'M') {
            a.n(); Hot q; q.x0 = a.n() + ox; q.y0 = a.n() + oy; q.x1 = a.n() + ox; q.y1 = a.n() + oy; q.fl = a.n(1) ? 1 : 0; if (a.n(1)) q.fl |= 2; a.n(5);
            if (a.ok) { q.kind = 'M'; q.host = std::string(a.p, a.e); s.hots.push_back(q); note("mouse regions"); }
        } else if (c == 'K') s.hots.clear();
        else if (c == 'B') {
            Btn b; b.w = a.n(); b.h = a.n(); b.orient = a.n(); b.flags = a.n(4); b.bevel = a.n(); b.label = a.n() & 15; b.shade = a.n() & 15; b.bright = a.n() & 15; b.dark = a.n() & 15; b.surface = a.n() & 15;
            a.n(); b.flags2 = a.n(); b.uline = a.n() & 15; b.corner = a.n() & 15; if (a.ok) s.btn = b;
        } else if (c == 'U') {
            int x0 = a.n() + ox, y0 = a.n() + oy, x1 = a.n() + ox, y1 = a.n() + oy, k = a.n(), how = a.n(1); a.n(1);
            if (a.ok) button(x0, y0, x1, y1, k, how, std::string(a.p, a.e));
        }
        else if (c == 'I') note("icon files");
        else if (c == 'T' || c == 't') note("text blocks");
        return;
    }
    if (level) return;
    int x0, y0, x1, y1;
    switch (c) {
    case '*': reset(); break;
    case 'E': wipe(false); break;
    case 'v':
        x0 = a.n(); y0 = a.n(); x1 = a.n(); y1 = a.n(); if (!a.ok) return;
        s.von = x0 || y0 || x1 || y1; s.vx0 = x0; s.vy0 = y0; s.vx1 = x1; s.vy1 = y1;
        if (x0 == 0 && y0 == 0 && x1 >= 639 && y1 >= 349) { s.vx1 = std::max(x1, s.w - 1); s.vy1 = std::max(y1, s.h - 1); }
        break;
    case 'c': x0 = a.n(); if (a.ok) s.color = x0 & 15; break;
    case 'Q': for (int i = 0; i < 16; i++) { x0 = a.n(); if (!a.ok) break; s.pal[i] = x0 & 63; } break;
    case 'a': x0 = a.n(); y0 = a.n(); if (a.ok) s.pal[x0 & 15] = y0 & 63; break;
    case 'W': x0 = a.n(); if (a.ok) s.xorm = x0 & 1; break;
    case 'm': x0 = a.n(); y0 = a.n(); if (a.ok) { s.mx = x0; s.my = y0; } break;
    case 'T': text(s.mx, s.my, std::string(a.p, a.e)); break;
    case '@': x0 = a.n(); y0 = a.n(); if (a.ok) text(x0, y0, std::string(a.p, a.e)); break;
    case 'Y': s.fnt = 'Y' + std::string(a.p, a.e); x0 = a.n(); y0 = a.n(); x1 = a.n(); if (a.ok) { s.font = x0; s.dir = y0; s.size = x1; } break;
    case '=': s.lst = '=' + std::string(a.p, a.e); x0 = a.n(); y0 = a.n(4); x1 = a.n(); if (a.ok) { static const int l[4] = {0xFFFF, 0x3333, 0x1E3F, 0x1F1F}; s.lpat = x0 < 4 ? l[x0] : y0 & 0xFFFF; s.thick = x1 > 1 ? 3 : 1; } break;
    case 'S': s.fst = 'S' + std::string(a.p, a.e); x0 = a.n(); y0 = a.n(); if (a.ok) { memcpy(s.fpat, pats[x0 < 12 ? x0 : 1], 8); s.fcol = y0 & 15; } break;
    case 's': { s.fst = 's' + std::string(a.p, a.e); int v[9]; for (int i = 0; i < 9; i++) v[i] = a.n(); if (a.ok) { for (int i = 0; i < 8; i++) s.fpat[i] = v[i]; s.fcol = v[8] & 15; } break; }
    case 'X': {
        x0 = a.n() + ox; y0 = a.n() + oy; if (!a.ok) return;
        begin(); plot(x0, y0, s.color, 2);
        if (s.list.empty()) return;
        if (s.xorm) { note("XOR drawing"); return; }
        std::string k = "X" + ink(s.color, 32);
        if (s.runkey != k || s.run.size() > 20000) flush();
        s.runkey = k; s.run += f("M%g %gh1v1h-1Z", x0, y0); s.lx = -9999; break;
    }
    case 'L':
        x0 = a.n() + ox; y0 = a.n() + oy; x1 = a.n() + ox; y1 = a.n() + oy; if (!a.ok) return;
        begin(); line(x0, y0, x1, y1, false); joins(x0, y0, f("L%g %g", x1 + .5, y1 + .5), x1, y1); break;
    case 'Z': {
        Pt p[4]; for (int i = 0; i < 4; i++) { p[i].x = a.n() + ox; p[i].y = a.n() + oy; } int n = a.n(); if (p[0].x < 0 || !a.ok) return;
        const double bend = -.15; std::vector<Pt> v; if (n < 1) n = 1; // (whole pixels, cut off, not rounded: as the reference readers)
        for (int i = 0; i <= n; i++) { double t = (double)i / n, u = 1 - t; Pt q = {u * u * u * p[0].x + 3 * u * u * t * p[1].x + 3 * u * t * t * p[2].x + t * t * t * p[3].x, u * u * u * p[0].y + 3 * u * u * t * p[1].y + 3 * u * t * t * p[2].y + t * t * t * p[3].y}; q.x = i == n ? p[3].x : floor(q.x + 1e-9); q.y = i == n ? p[3].y : floor(q.y + 1e-9); v.push_back(q); }
        begin(); polyline(v, false, false);
        // (its pixels are cut off to whole ones, half a pixel up and left on the way: the handles take the curve there)
        joins((int)p[0].x, (int)p[0].y, f("C%.4g %.4g %.4g %.4g %g %g", p[1].x + (n > 1 ? bend : .5), p[1].y + (n > 1 ? bend : .5), p[2].x + (n > 1 ? bend : .5), p[2].y + (n > 1 ? bend : .5), p[3].x + .5, p[3].y + .5), (int)p[3].x, (int)p[3].y); break;
    }
    case 'R': case 'B':
        x0 = a.n() + ox; y0 = a.n() + oy; x1 = a.n() + ox; y1 = a.n() + oy; if (!a.ok) return;
        if (x0 > x1) std::swap(x0, x1);
        if (y0 > y1) std::swap(y0, y1);
        begin();
        if (c == 'B') {
            for (int y = y0; y <= std::min(y1, s.h); y++) for (int x = x0; x <= std::min(x1, s.w); x++) fillpx(x, y);
            shape(f("<rect x=\"%g\" y=\"%g\" width=\"%g\" height=\"%g\"", x0, y0, x1 - x0 + 1, y1 - y0 + 1), true, false, true);
        } else {
            line(x0, y0, x1, y0, false); line(x1, y0, x1, y1, false); line(x1, y1, x0, y1, false); line(x0, y1, x0, y0, false);
            if (x0 == x1 || y0 == y1) shape(f("<path d=\"M%g %gL%g %g\"", x0 + .5, y0 + .5, x1 + .5, y1 + .5), false, true, false);
            else shape(f("<rect x=\"%g\" y=\"%g\" width=\"%g\" height=\"%g\"", x0 + .5, y0 + .5, x1 - x0, y1 - y0), false, true, false);
        }
        break;
    case 'C': case 'O': case 'o': case 'A': case 'V': case 'I': case 'i': {
        double cx = a.n() + ox, cy = a.n() + oy, a0 = 0, a1 = 360, rx, ry;
        if (c != 'C' && c != 'o') { a0 = a.n(); a1 = a.n(); }
        rx = a.n(); ry = c == 'C' || c == 'A' || c == 'I' ? rx * ASPECT : a.n();
        if (!a.ok || a0 == a1) return;
        bool full = a1 - a0 >= 360, pie = c == 'I' || c == 'i', fills = pie || c == 'o';
        int ix = (int)cx, iy = (int)cy, ir = (int)rx, jr = c == 'C' ? (int)ry : rnd(ry);
        begin();
        if (fills && full) disc(ix, iy, ir, jr);
        else if (fills) { std::vector<Pt> v; arcpts(cx, cy, a0, a1, rx, jr, v); Pt m = {cx, cy}; v.push_back(m); polyfill(v); }
        ring(ix, iy, ir, jr, (int)a0, (int)a1 + (a1 < a0 ? 360 : 0));
        if (pie && !full) for (int k = 0; k < 2; k++) { double r = (k ? a1 : a0) * PI / 180; line(ix, iy, ix + rnd(rx * cos(r)), iy - rnd(jr * sin(r)), true); }
        std::string e;
        if (full) e = f("<ellipse cx=\"%g\" cy=\"%g\" rx=\"%g\" ry=\"%g\"", cx + .5, cy + .5, rx, ry);
        else {
            double r = a0 * PI / 180, px = cx + .5 + rx * cos(r), py = cy + .5 - ry * sin(r);
            e = (pie ? f("<path d=\"M%g %gL%.3f %.3f", cx + .5, cy + .5, px, py) : f("<path d=\"M%.3f %.3f", px, py)) + arcd(cx + .5, cy + .5, a0, a1, rx, ry) + (pie ? "Z\"" : "\"");
        }
        shape(e, fills, true, true); break;
    }
    case 'P': case 'p': case 'l': {
        int n = a.n(); std::vector<Pt> v; std::string d;
        for (int i = 0; i < n; i++) { Pt p; p.x = a.n() + ox; p.y = a.n() + oy; if (!a.ok) break; v.push_back(p); d += f(i ? "L%g %g" : "M%g %g", p.x + .5, p.y + .5); }
        if (v.size() < 2) return;
        int lp = s.lpat; if (c == 'p' && !s.color) s.lpat = 0; // (an outline in colour 0 is not drawn: PabloDraw, icy)
        begin(); if (c == 'p') polyfill(v);
        polyline(v, c != 'l', false);
        shape("<path d=\"" + d + (c != 'l' ? "Z\"" : "\"") + (c == 'p' ? " fill-rule=\"evenodd\"" : ""), c == 'p', true, false); s.lpat = lp; break;
    }
    case 'F':
        x0 = a.n() + ox; y0 = a.n() + oy; x1 = a.n(); if (!a.ok) return;
        begin(); flood(x0, y0, x1 & 15); flooded(); break;
    default: break; // (text window: w e g H >; # = no more)
    }
}

// ------------------------------------------------------------------ a picture as polygons (export)

struct Way { int idx, share; };
// Whether k parts of p in 32 over z are colour c (the sum rip_text_len does for a shape filled with a pattern).
inline bool mixes(uint32_t c, uint32_t p, uint32_t z, int k) {
    for (int j = 0; j < 24; j += 8) if ((((p >> j) & 255) * k + ((z >> j) & 255) * (32 - k) + 16) / 32 != ((c >> j) & 255)) return false;
    return true;
}
// Colour c as the nearest of the 16 colours, or one of them in a pattern over colour 0: mix 0 never, 1 when
// that is nearer, 2 only when it is exactly c (a pattern fill of an opened .rip going out again).
inline Way nearest(uint32_t c, int mix) {
    State &s = st(); Way best = {0, 32}; double far_ = 1e18; uint32_t z = ega(s.pal[0]);
    for (int i = 0; i < 16; i++) for (int k = 32; k >= 4; k -= 4) {
        if (k < 32 && (mix != 1 || !i)) break;
        uint32_t p = ega(s.pal[i]); double d = k < 32 ? 200 : 0; // (as good: rather plain)
        for (int j = 0; j < 24; j += 8) { double v = (((p >> j) & 255) * k + ((z >> j) & 255) * (32 - k)) / 32.0 - ((c >> j) & 255); d += v * v; }
        if (d < far_) { far_ = d; best.idx = i; best.share = k; }
    }
    if (mix == 2 && far_ > 0) for (int i = 1; i < 16; i++) for (int k = 31; k > 0; k--) if (mixes(c, ega(s.pal[i]), z, k)) { best.idx = i; best.share = k; return best; }
    return best;
}

typedef std::vector<vtrace::P> Loop;
inline double off(const vtrace::P &p, const vtrace::P &a, const vtrace::P &b) {
    double dx = b.x - a.x, dy = b.y - a.y, l = dx * dx + dy * dy, t = l > 0 ? ((p.x - a.x) * dx + (p.y - a.y) * dy) / l : 0;
    t = std::min(1.0, std::max(0.0, t)); return hypot(p.x - a.x - t * dx, p.y - a.y - t * dy);
}
inline void thinout(const Loop &v, size_t a, size_t b, double tol, Loop &o) { // a and b stay (b not put)
    size_t k = 0; double far_ = tol;
    for (size_t i = a + 1; i < b; i++) { double d = off(v[i], v[a], v[b % v.size()]); if (d > far_) { far_ = d; k = i; } }
    if (k) { thinout(v, a, k, tol, o); thinout(v, k, b, tol, o); } else o.push_back(v[a]);
}
inline Loop simpler(const Loop &v, double tol) {
    if (v.size() < 5) return v;
    size_t k = 0; double far_ = -1; // the corner furthest from the first
    for (size_t i = 1; i < v.size(); i++) { double d = hypot(v[i].x - v[0].x, v[i].y - v[0].y); if (d > far_) { far_ = d; k = i; } }
    Loop o; thinout(v, 0, k, tol, o); thinout(v, k, v.size(), tol, o); return o;
}
// One polygon a connected area: through the middles of its outermost pixels, a hole joined on by
// a side gone there and back. At most 500 corners.
inline void polygons(int x0, int y0, int x1, int y1, const std::vector<unsigned char> &m, int w, double tol, const std::string &head, std::string &out) {
    std::vector<vtrace::Loop> v; std::vector<Loop> o; std::vector<std::pair<int, Loop> > hole;
    vtrace::loops(x0, y0, x1, y1, [&](int x, int y) { return m[(size_t)y * w + x] != 0; }, v);
    for (size_t i = 0; i < v.size(); i++) {
        const vtrace::Loop &l = v[i]; Loop c; double area = 0; size_t n = l.size();
        for (size_t k = 0; k < n; k++) { // corner k: one side upright, one level; the pixel inside both
            const vtrace::P &a = l[(k + n - 1) % n], &b = l[k], &d = l[(k + 1) % n]; vtrace::P q;
            int down = a.x == b.x ? b.y - a.y : d.y - b.y, right = a.y == b.y ? b.x - a.x : d.x - b.x;
            q.x = down > 0 ? b.x - 1 : b.x; q.y = right > 0 ? b.y : b.y - 1;
            c.push_back(q); area += (double)b.x * d.y - (double)d.x * b.y;
        }
        c = simpler(c, tol);
        if (area > 0) { o.push_back(c); continue; }
        size_t lo = 0; for (size_t k = 1; k < c.size(); k++) if (c[k].x < c[lo].x) lo = k;
        std::rotate(c.begin(), c.begin() + lo, c.end()); hole.push_back(std::make_pair(c[0].x, c));
    }
    std::sort(hole.begin(), hole.end(), [](const std::pair<int, Loop> &a, const std::pair<int, Loop> &b) { return a.first < b.first; });
    for (size_t i = 0; i < hole.size(); i++) { // joined on to the nearest side left of it
        const Loop &c = hole[i].second; int hx = c[0].x, hy = c[0].y; double best = -1e9; size_t bi = 0, bk = 0; bool got = false;
        for (size_t j = 0; j < o.size(); j++) for (size_t k = 0; k < o[j].size(); k++) {
            const vtrace::P &a = o[j][k], &b = o[j][(k + 1) % o[j].size()];
            if (std::min(a.y, b.y) > hy || std::max(a.y, b.y) < hy) continue;
            double x = a.y == b.y ? std::max(a.x, b.x) : a.x + (double)(hy - a.y) * (b.x - a.x) / (b.y - a.y);
            if (x <= hx + tol && x > best) { best = x; bi = j; bk = k; got = true; }
        }
        if (!got) continue;
        vtrace::P q = {(int)floor(best + .5), hy}; Loop j(1, q);
        j.insert(j.end(), c.begin(), c.end()); j.push_back(c[0]); j.push_back(q);
        o[bi].insert(o[bi].begin() + bk + 1, j.begin(), j.end());
    }
    char b[32];
    for (size_t i = 0; i < o.size(); i++) {
        Loop c = o[i]; for (double t = tol + .5; c.size() > 500; t *= 1.5) c = simpler(o[i], t);
        out += head; snprintf(b, sizeof b, " %d", (int)c.size()); out += b;
        for (size_t k = 0; k < c.size(); k++) { snprintf(b, sizeof b, " %d %d", c[k].x, c[k].y); out += b; }
        out += '\n';
    }
}

} // namespace rips

// ------------------------------------------------------------------ what BASIC calls

// The 8x8 font: 256 glyphs, 8 bytes each, the left pixel the high bit.
inline void rip_font(const char *g) { memcpy(rips::glyphs(), g, 2048); }
// Stroke font n (1 - 10), a .CHR file's bytes. 0 = it is none.
inline int32_t rip_chr(int32_t n, const char *t, int32_t len) {
    rips::Chr &c = rips::chr(n); const unsigned char *b = (const unsigned char *)t; int p = 0; c.ok = false;
    auto w = [&](int i) { return i + 1 < len ? b[i] | b[i + 1] << 8 : 0; };
    while (p < len && b[p] != 0x1A) p++;
    int h = w(p + 1); if (p >= len || h + 16 >= len || b[h] != '+') return 0;
    int count = w(h + 1), first = b[h + 4], at = h + 16, data = at + count * 3; if (data > len) return 0;
    c.high = abs((signed char)b[h + 8]) + abs((signed char)b[h + 10]);
    for (int i = 0; i < 256; i++) { c.g[i].has = false; c.g[i].s.clear(); }
    for (int i = 0; i < count && first + i < 256; i++) {
        auto &g = c.g[first + i]; g.has = true; g.w = b[at + count * 2 + i];
        for (int q = data + w(at + i * 2); q + 1 < len; q += 2) {
            int x = b[q], y = b[q + 1]; if (!(x & 128) && !(y & 128)) break;
            auto v = [](int k) { return k & 64 ? (k & 63) - 64 : k & 63; };
            g.s.push_back((x & 128) && (y & 128)); g.s.push_back(v(x)); g.s.push_back(v(y));
        }
    }
    c.ok = true; return 1;
}

namespace rips {
inline void fresh(int w, int h, bool quiet) {
    State &s = st(); s.quiet = quiet;
    s.w = w; s.h = h; s.px.assign((size_t)w * h, 0); s.mark.assign((size_t)w * h, 0); s.ever.assign((size_t)w * h, 0); s.list.clear();
    s.svg.clear(); s.notes.clear(); s.run.clear(); s.runkey.clear(); s.lx = s.ly = -9999; s.objects = 0;
    s.color = 15; s.fcol = 15; s.thick = 1; s.lpat = 0xFFFF; s.xorm = s.mx = s.my = s.font = s.dir = 0; s.size = 1; memset(s.fpat, 255, 8);
    s.fst = "S010F"; s.lst = "=00000001"; s.fnt = "Y00000100"; memset(&s.btn, 0, sizeof s.btn);
    reset();
}
// Reads t: in = inside a line of commands already. Returns how many commands it had.
inline std::string &plain() { static std::string s; return s; }
// (bare: the commands without the lines they are in go to plain(), nothing is drawn.)
inline int feed(const char *p, const char *e, bool in, bool bare = false) {
    int n = 0; bool bol = true;
    while (p < e) {
        if (!in) { // !| starts commands at a line's start (Ctrl+A / Ctrl+B anywhere)
            if (((bol && *p == '!') || *p == 1 || *p == 2) && p + 1 < e && p[1] == '|') { in = true; p++; continue; }
            bol = *p == '\n' || *p == '\r' || (bol && *p == ' '); p++; continue;
        }
        if (*p != '|') { if (*p == '\n' || *p == '\r') { in = false; bol = true; } p++; continue; }
        p++;
        std::string c, raw; bool end = false;
        for (; p < e && *p != '|'; p++) {
            if (*p == '\\' && p + 1 < e) {
                if (p[1] == '\r' || p[1] == '\n') { p++; if (*p == '\r' && p + 1 < e && p[1] == '\n') p++; continue; } // goes on in the next line
                c += *++p; raw += '\\'; raw += *p; continue;
            }
            if (*p == '\n' || *p == '\r') { end = true; break; }
            c += *p; raw += *p;
        }
        if (end) { in = false; bol = true; }
        if (c.empty()) continue;
        size_t q = 0; char lv = 0;
        while (q < c.size() && c[q] >= '0' && c[q] <= '9') { if (!lv) lv = c[q]; q++; }
        if (q >= c.size()) continue;
        if (bare) { if (c[q] != '#') { plain() += '|'; plain() += raw; n++; } continue; }
        Args a = {c.data() + q + 1, c.data() + c.size(), true}; n++;
        one(lv, c[q], a); owned();
    }
    if (!bare) flush();
    return n;
}
} // namespace rips
#include "rip_compile.h"
namespace rips {
struct Kept { std::string text; State s; };
inline Kept &kept() { static Kept k; return k; }
} // namespace rips

// Text t as a w x h picture and shapes. Returns how many commands it had (0 = no RIPscrip).
inline int32_t rip_run(const char *t, int32_t len, int32_t w, int32_t h) { rips::fresh(w, h, false); return rips::feed(t, t + len, false); }

// A RIP layer's commands ("|c0F|L..."), the picture only: on from the text that was kept last when t
// starts with it. keep: this is the one to go on from.
inline void rip_live(const char *t, int32_t len, int32_t w, int32_t h, int32_t keep) {
    using namespace rips; Kept &k = kept(); int32_t n = (int32_t)k.text.size();
    if (n && len >= n && k.s.w == w && k.s.h == h && !memcmp(t, k.text.data(), n) && (len == n || t[n] == '|')) { st() = k.s; feed(t + n, t + len, true); }
    else { fresh(w, h, true); feed(t, t + len, true); }
    if (keep && (int32_t)k.text.size() != len) { k.text.assign(t, len); k.s = st(); }
    else if (keep && memcmp(t, k.text.data(), len)) { k.text.assign(t, len); k.s = st(); }
}
// The border colour that keeps a flood at x, y in the area of its colour, or nearest to it; + 256 when
// it is that area exactly. -1 = none.
inline int32_t rip_border(int32_t x, int32_t y) {
    using namespace rips; State &s = st(); if (x < 0 || y < 0 || x >= s.w || y >= s.h) return -1;
    std::vector<unsigned char> seen; std::vector<int> todo; int own = s.px[(size_t)y * s.w + x], best = -1; size_t least = (size_t)-1;
    auto area = [&](int b, size_t most) { // b < 0: only pixels of its own colour
        seen.assign(s.px.size(), 0); todo.assign(1, y * s.w + x); seen[todo[0]] = 1; size_t n = 0;
        while (!todo.empty() && n < most) {
            int i = todo.back(), u = i % s.w, v = i / s.w; todo.pop_back(); n++;
            int q[4] = {u ? i - 1 : -1, u < s.w - 1 ? i + 1 : -1, v ? i - s.w : -1, v < s.h - 1 ? i + s.w : -1};
            for (int k = 0; k < 4; k++) if (q[k] >= 0 && !seen[q[k]] && (b < 0 ? s.px[q[k]] == own : s.px[q[k]] != b)) { seen[q[k]] = 1; todo.push_back(q[k]); }
        }
        return n;
    };
    size_t want = area(-1, (size_t)-1);
    for (int b = 15; b >= 0; b--) if (b != own) { size_t n = area(b, least); if (n < least) { least = n; best = b; } if (n == want) break; }
    return best < 0 ? -1 : best + (least == want ? 256 : 0);
}
// How far text t goes in the font, size and direction in force: its width, or its height (which 1).
inline int32_t rip_measure(const char *t, int32_t n, int32_t which) { int w = 0, h = 0; rips::measure(std::string(t, n), w, h); return which ? h : w; }
// A .rip file's commands alone, "|c0F|L..." (rip_text 5): how many there are.
inline int32_t rip_strip(const char *t, int32_t len) { rips::plain().clear(); return rips::feed(t, t + len, false, true); }
// Is colour i anywhere in the picture (one that is not may be made another of the 64)?
inline int32_t rip_used(int32_t i) { const std::vector<unsigned char> &p = rips::st().px; return memchr(p.data(), i & 15, p.size()) ? 1 : 0; }
inline int32_t rip_index(int32_t x, int32_t y) { rips::State &s = rips::st(); return x < 0 || y < 0 || x >= s.w || y >= s.h ? -1 : s.px[(size_t)y * s.w + x] & 15; }
inline int32_t rip_ispal(int32_t i) { return rips::st().pal[i & 15]; }
// The picture into dst (32 bit). clear: what was never drawn on stays see-through.
inline void rip_image(uintptr_t dst, int32_t clear) { // clear: never drawn on = see-through (while colour 0 is black: another one is the whole screen's)
    rips::State &s = rips::st(); uint32_t *d = (uint32_t *)dst, c[16];
    for (int i = 0; i < 16; i++) c[i] = rips::ega(s.pal[i]);
    for (size_t i = 0; i < s.px.size(); i++) d[i] = clear && !s.pal[0] && !s.ever[i] ? 0 : c[s.px[i] & 15];
}
inline uint32_t rip_color(int32_t i) { return rips::ega(rips::st().pal[i & 15]); }
inline uint32_t rip_ega(int32_t v) { return rips::ega(v & 63); }
inline int32_t rip_objects() { return rips::st().objects; }
// Colour i of the 16 is v of the EGA's 64.
inline void rip_setpal(int32_t i, int32_t v) { rips::st().pal[i & 15] = v & 63; }
inline int32_t rip_near(uint32_t c, int32_t mix) { rips::Way w = rips::nearest(c, mix); return w.idx * 64 + w.share; }
// The EGA colour (1 - 63) that in a pattern over EGA colour back is exactly c. -1 = none.
inline int32_t rip_unmix(uint32_t c, int32_t back) {
    for (int e = 1; e < 64; e++) for (int k = 31; k > 0; k--) if (e != back && rips::mixes(c, rips::ega(e), rips::ega(back), k)) return e;
    return -1;
}
// A 32 bit picture (its pixels over colour 0) as filled polygons in the 16 colours: lines
// "INDEX SHARE COUNT x y x y ...", a share under 32 = that much of it in a pattern over
// colour 0. The commonest first, under all of it, so nothing opens between them.
inline int32_t rip_areas(uintptr_t src, int32_t w, int32_t h, double tol) {
    using namespace rips; State &s = st(); const uint32_t *p = (const uint32_t *)src; uint32_t z = ega(s.pal[0]);
    std::map<uint32_t, int> known; std::vector<short> cls((size_t)w * h, -1); std::vector<int> n(16 * 64, 0); s.areas.clear();
    int x0 = w, y0 = h, x1 = -1, y1 = -1; bool flat = true; uint32_t one = 0;
    for (int y = 0; y < h; y++) for (int x = 0; x < w; x++) { uint32_t c = p[(size_t)y * w + x]; if (c >> 24 > 15) { if (!one) one = c; if (c != one) { flat = false; } } }
    for (int y = 0; y < h; y++) for (int x = 0; x < w; x++) {
        uint32_t c = p[(size_t)y * w + x], a = c >> 24; if (a < 16) continue;
        std::map<uint32_t, int>::iterator f = known.find(c); int k;
        if (f != known.end()) k = f->second;
        else {
            uint32_t v = 0; for (int j = 0; j < 24; j += 8) v |= ((((c >> j) & 255) * a + ((z >> j) & 255) * (255 - a) + 127) / 255) << j;
            Way q = nearest(v, !flat || a < 255 ? 1 : 2); k = q.idx * 64 + q.share; known[c] = k;
        }
        cls[(size_t)y * w + x] = k; n[k]++;
        x0 = std::min(x0, x); x1 = std::max(x1, x); y0 = std::min(y0, y); y1 = std::max(y1, y);
    }
    if (x1 < 0) return 0;
    int most = (int)(std::max_element(n.begin(), n.end()) - n.begin()); std::vector<unsigned char> m((size_t)w * h, 0);
    for (int pass = -1; pass < (int)n.size(); pass++) {
        int k = pass < 0 ? most : pass; if (!n[k] || pass == most) continue;
        for (size_t i = 0; i < m.size(); i++) m[i] = pass < 0 ? cls[i] >= 0 : cls[i] == k;
        char b[24]; snprintf(b, sizeof b, "%d %d", k / 64, k % 64);
        polygons(x0, y0, x1, y1, m, w, tol, b, s.areas);
    }
    return (int32_t)s.areas.size();
}
namespace rips {
inline const std::string &pick(int which) {
    State &s = st(); static std::string o;
    if (which == 2) return s.areas;
    if (which == 3) { // the hot places: kind x y x y, label, host command, fl (tabs between), a line each
        o.clear(); for (const Hot &h : s.hots) { char b[80]; snprintf(b, sizeof b, "%c\t%d\t%d\t%d\t%d\t", h.kind, h.x0, h.y0, h.x1, h.y1); o += b + h.label + "\t" + h.host + "\t" + (char)(48 + h.fl) + "\n"; }
        return o;
    }
    if (which == 6) return made();
    if (which == 5) return plain();
    if (which == 4) { char b[16]; snprintf(b, sizeof b, "c0%c W0%d ", "0123456789ABCDEF"[s.color], s.xorm); o = b + s.fst + " " + s.lst + " " + s.fnt; return o; } // what is in force
    return which == 1 ? s.notes : s.svg;
}
}
// The shapes as an <svg> (which 0) / what was left out (1) / rip_areas' lines (2) / the hot places (3) / the
// colour, mode, fill, line and font commands in force (4) / rip_strip's commands (5) / rip_compile's (6): first its length, then the text.
inline int32_t rip_text_len(int32_t which, int32_t back) {
    using namespace rips; State &s = st(); if (which) return (int32_t)pick(which).size();
    std::string o = f("<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"%g\" height=\"%g\" viewBox=\"0 0 %g %g\">\n", s.w, s.h, s.w, s.h);
    char t[16];
    if (back) { snprintf(t, sizeof t, "#%06X", ega(s.pal[0]) & 0xFFFFFF); o += f("<rect id=\"background\" x=\"0\" y=\"0\" width=\"%g\" height=\"%g\" fill=\"", s.w, s.h) + t + "\"/>\n"; }
    for (size_t i = 0; i < s.svg.size(); i++) {
        if (s.svg[i] != 1) { o += s.svg[i]; continue; }
        uint32_t c = ega(s.pal[(s.svg[i + 1] - 'A') & 15]), b = ega(s.pal[0]); int k = s.svg[i + 2] - 'A', m[3];
        for (int j = 0; j < 3; j++) m[j] = (((c >> (16 - 8 * j)) & 255) * k + ((b >> (16 - 8 * j)) & 255) * (32 - k) + 16) / 32;
        snprintf(t, sizeof t, "#%02X%02X%02X", m[0], m[1], m[2]); o += t; i += 2;
    }
    s.svg = o + "</svg>"; return (int32_t)s.svg.size();
}
inline void rip_text(int32_t which, char *dst) { const std::string &t = rips::pick(which); memcpy(dst, t.data(), t.size()); }
#endif
