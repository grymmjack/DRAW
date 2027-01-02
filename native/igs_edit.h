// igs_edit.h - writes IGS: what TOOLS/IGS-DRAW (drawing on an IGS layer) and TOOLS/IGS-PICK (picking, moving) do to
// a file. The file is the one in the model (native/igs_script.h, igs_load).
//   a place      igs_ed_begin(a, b): items a ... b - 1 are replaced by what is written now (a = b: put in between).
//                `was` is the screen's state there, `want` the one the commands after it count on
//   writing      igs_ed_pen / _mode / _line / _fill / _text write a setting only when it is another one; _cmd adds a
//                command ("L>1,2,3,4:"), _pt + _poly a run of points
//   looking      igs_ed_show runs what is written so far on the screen as it was there
//   the file     igs_ed_done: the settings the later commands need again are written back, the new bytes go in between,
//                every other byte stays. Chains (G#A>...:B>...:) go on
// DEV/vector/unit.cpp tests it.
#ifndef DRAW_IGS_EDIT_H
#define DRAW_IGS_EDIT_H
#include "igs_script.h"

namespace igs {

struct Edit {
    int a, b;               // the items it replaces
    State was, now, want;
    std::string out;        // the commands, each "X>...:"
    std::vector<Pt> pts;
    std::string src;        // the new file
    int added;              // items written
    std::string said;
    bool ready;             // src is made already (native/igs_tune.h)
};
inline Edit &ed() { static Edit e; return e; }

inline std::string text_of(int v) { // a number as a file has it
    std::string d = std::to_string(v & 0xFFFF);
    switch (v >> 20) { case T_RAND1: return "r"; case T_RAND2: return "R"; case T_X: return "x"; case T_Y: return "y"; case T_PLUS: return "+" + d; case T_MINUS: return "-" + d; case T_FROM: return "!" + d; case T_MATH: return d + "]"; }
    return std::to_string(std::max(0, v));
}
inline std::string cmd_of(int c, const std::vector<int> &a, const std::string &t = std::string()) {
    std::string s(1, (char)c); s += '>';
    for (size_t i = 0; i < a.size(); i++) s += (i ? "," : "") + text_of(a[i]);
    return c == 'W' ? s + "," + t + "@" : c == 'X' && !t.empty() ? s + "," + t : s + ":"; // (X 4's text has its own end)
}
inline bool raw_end(const Item &i) { return i.cmd == 'N' || i.cmd == 'X' || i.cmd == '&'; }
// Item i alone, in the chained form.
inline std::string bare(const std::string &src, const Item &i) {
    std::string s = src.substr(i.at + (i.head ? 2 : 0), i.len - (i.head ? 2 : 0)); if (s.size() < 2) return std::string();
    s[1] = '>'; if (!raw_end(i) || i.chained == false) while (s.size() > 2 && (s.back() == 10 || s.back() == 13)) s.pop_back();
    unsigned char k = (unsigned char)s.back(); if (k >= '0' && k <= '9') s += ':'; else if (!raw_end(i) && (k == ' ' || k == ',')) s.back() = ':';
    return s;
}

// Which numbers of a command are places: "01" x y, "." none; "*": x y from there to the end.
inline const char *places(int c) {
    switch (c) { case 'P': case 'D': case 'F': case 'W': case 'O': case 'Q': case 'K': case 'J': case 'V': case 'Y': return "01"; case 'L': case 'Z': case 'B': case 'U': return "0101"; case 'z': case 'f': return ".*"; case 'G': return "G"; }
    return "";
}
// The places in the numbers a of command c (from a[o] on), moved: put(v, down) says what becomes of each.
template <class F> inline void each_place(int c, std::vector<int> &a, size_t o, size_t n, F put) {
    const char *p = places(c); if (c == 'X') { if (n > 6 && a[o] == 4 && a[o + 1] < 48) for (size_t i = 2; i < 6; i++) put(a[o + i], (i & 1) != 0); return; } // (a click zone)
    if (*p == 'G') { size_t k = n > 0 && !(a[o] >> 20) ? (a[o] == 1 ? 0 : a[o] == 2 ? 2 : 6) : 0; if (k && k + 1 < n) { put(a[o + k], false); put(a[o + k + 1], true); } return; }
    for (size_t i = 0; *p && i < n; i++) { if (*p == '*') { for (size_t k = i; k < n; k++) put(a[o + k], ((k - i) & 1) != 0); return; } if (*p != '.') put(a[o + i], *p == '1'); p++; }
}
inline bool pictures(const Item &i) { return i.kind == 'C' && (strchr("PLDzfBZUOQKJVYFWG&", i.cmd) || (i.cmd == 'X' && (i.a[0] == 0 || i.a[0] == 15 || i.a[0] == 11))); }

// ------------------------------------------------------------------ settings

enum { K_PEN0, K_PEN1, K_PEN2, K_PEN3, K_MODE, K_MARK, K_LINE, K_FILL, K_TEXT, K_TO, K_ALL };
inline bool same(const State &p, const State &q, int k) {
    switch (k) {
        case K_PEN0: case K_PEN1: case K_PEN2: case K_PEN3: return p.pen[k] == q.pen[k];
        case K_MODE: return p.mode == q.mode;
        case K_MARK: return p.mtype == q.mtype && p.msize == q.msize;
        case K_LINE: return p.ltype == q.ltype && p.lwide == q.lwide && p.lend == q.lend && p.urow == q.urow;
        case K_FILL: return p.fkind == q.fkind && p.findex == q.findex && p.border == q.border;
        case K_TEXT: return p.effects == q.effects && p.points == q.points && p.turn == q.turn;
        case K_TO: return p.dx == q.dx && p.dy == q.dy;
    }
    return true;
}
// What command c does with setting k: 1 it draws with it, 2 it sets it, 0 neither.
inline int deals(int c, int k0, int k) {
    bool mark = c == 'P' || (c == 'X' && k0 == 0), line = strchr("LDzKJU", c) || (c == 'X' && k0 == 15), fill = strchr("BZfOQVYFU", c) != 0, text = c == 'W' || (c == 'X' && k0 == 13);
    switch (k) {
        case K_PEN0: case K_PEN1: case K_PEN2: case K_PEN3: if (c == 'C' && k0 == k) return 2; if (c == 'I' && (k0 == 0 || k0 == 2)) return 2; return (k == K_PEN0 ? mark : k == K_PEN1 ? line : k == K_PEN2 ? fill : text) ? 1 : 0;
        case K_MODE: if (c == 'M' || c == 'H' || (c == 'I' && (k0 == 0 || k0 == 2))) return 2; return mark || line || fill || text;
        case K_MARK: if (c == 'I' && (k0 == 0 || k0 == 2)) return 2; return mark;
        case K_LINE: if (c == 'I' && (k0 == 0 || k0 == 2)) return 2; return line; // (T has two halves: both are written back)
        case K_FILL: if (c == 'A' || c == 'H' || (c == 'I' && (k0 == 0 || k0 == 2))) return 2; return fill;
        case K_TEXT: if (c == 'E' || (c == 'I' && (k0 == 0 || k0 == 2))) return 2; return text;
        case K_TO: if (c == 'D') return 1; return c == 'P' || c == 'L' || (c == 'X' && k0 == 10) ? 2 : 0;
    }
    return 0;
}
inline bool needed(size_t from, int k) { // does a command after that draw with k before it is set again?
    const std::vector<Item> &v = ru().items;
    for (size_t i = from; i < v.size(); i++) {
        if (v[i].kind != 'C') continue;
        if (v[i].cmd == '&' || (v[i].cmd == 'X' && v[i].a[0] == 9)) return true; // (whatever is in it)
        int d = deals(v[i].cmd, v[i].a.empty() ? 0 : v[i].a[0], k); if (d) return d == 1;
    }
    return false;
}
inline void add(const std::string &c) { ed().out += c; }
inline void take(State &t, const State &f, int k) {
    switch (k) { case K_PEN0: case K_PEN1: case K_PEN2: case K_PEN3: t.pen[k] = f.pen[k]; break; case K_MODE: t.mode = f.mode; break; case K_MARK: t.mtype = f.mtype; t.msize = f.msize; break; case K_LINE: t.ltype = f.ltype; t.lwide = f.lwide; t.lend = f.lend; t.urow = f.urow; break;
        case K_FILL: t.fkind = f.fkind; t.findex = f.findex; t.border = f.border; break; case K_TEXT: t.effects = f.effects; t.points = f.points; t.turn = f.turn; break; case K_TO: t.dx = f.dx; t.dy = f.dy; break; }
}
inline void bring(const State &f, int k) { // setting k becomes what f has
    State &n = ed().now; if (same(n, f, k)) return;
    switch (k) {
        case K_PEN0: case K_PEN1: case K_PEN2: case K_PEN3: add(cmd_of('C', {k, f.pen[k]})); break;
        case K_MODE: add(cmd_of('M', {f.mode})); break;
        case K_MARK: add(cmd_of('T', {1, f.mtype, f.msize})); break;
        case K_LINE: if (f.ltype != n.ltype || f.lwide != n.lwide || f.urow != n.urow) add(cmd_of('T', {2, f.ltype, f.ltype == 7 ? f.urow : f.lwide})); if (f.lend != n.lend) add(cmd_of('T', {2, f.ltype, f.lend})); break;
        case K_FILL: add(cmd_of('A', {f.fkind, f.findex, f.border ? 1 : 0})); break;
        case K_TEXT: add(cmd_of('E', {f.effects, f.points, f.turn})); break;
        case K_TO: add(cmd_of('X', {10, f.dx, f.dy})); break;
    }
    take(n, f, k);
}

// ------------------------------------------------------------------ a place in the file

inline void go_to(size_t n) { Run &r = ru(); while (!r.over && (r.stack.empty() || r.stack[0].i < n || r.in || !r.redo.empty() || r.stack.size() > 1)) r.clock += unit(); }
inline size_t picture_end() { // the place the finished picture ends at (the screen is it then)
    Run &r = ru(); bool any = false; for (const Item &i : r.items) any = any || draws(i);
    if (!any) { go_to(r.items.size()); return r.items.size(); }
    still(); return std::min(r.stop, r.items.size());
}
inline std::string chained(const std::string &s) { // in lines of 78, each a chain: a line's end ends one
    std::string o, line; size_t p = 0;
    while (p < s.size()) { // (the commands end at : or @; text and loops hold none but their own)
        size_t e = p; Reader r(s); Item i; i.cmd = (unsigned char)s[p]; i.mode = 0; r.p = p + 2; command(r, i); while (Reader::digit(r.c()) || r.c() == ':' || r.c() == ',' || r.c() == ' ') r.p++;
        e = std::min(s.size(), std::max(r.p, p + 1));
        std::string c = s.substr(p, e - p); p = e;
        if (!line.empty() && line.size() + c.size() > 76) { o += line + "\r\nG#"; line.clear(); }
        line += c;
    }
    return o + line;
}
inline std::string splice(const std::string &src, const std::vector<Item> &v, size_t a, size_t b, const std::string &cmds) {
    bool goes_on = a > 0 && v[a - 1].kind != 'T' && v[a - 1].chained, next_bare = b < v.size() && v[b].kind != 'T' && !v[b].head;
    std::string t;
    if (!cmds.empty()) { t = (goes_on ? "" : "G#") + chained(cmds); if (!next_bare) t += "\r\n"; }
    else if (goes_on && !next_bare && b > a) t = "\r\n";
    else if (!goes_on && next_bare) t = "G#";
    size_t from = a < v.size() ? v[a].at : src.size(), to = b < v.size() ? v[b].at : src.size();
    return src.substr(0, from) + t + src.substr(to);
}
inline void finish() {
    Edit &e = ed(); if (e.ready) return; for (int k = 0; k < K_ALL; k++) if (!same(e.now, e.want, k) && needed(e.b, k)) bring(e.want, k);
    std::vector<Item> v; if (!e.out.empty()) parse("G#" + chained(e.out), v);
    e.added = (int)v.size(); e.src = splice(ru().src, ru().items, e.a, e.b, e.out);
}
// What is written so far, run on the screen as it was there.
inline void show() {
    Edit &e = ed(); Run keep = std::move(ru()); Run &r = ru(); r = Run(); st() = e.was; st().drew = false;
    parse("G#" + chained(e.out), r.items); Frame f = {&r.items, 0}; r.stack.push_back(f); r.in = false; r.item = 0; r.x = 0; r.clock = r.per = 0; r.over = false; r.units = 0; r.live = r.asking = false; r.stop = 0; r.pass = 0; r.at = 0; r.again = false; r.kind = r.echo = r.redo_n = 0; r.redo_wait = r.until = 0;
    while (!r.over) unit();
    State s = std::move(st()); ru() = std::move(keep); if (!ru().stack.empty()) ru().stack[0].v = &ru().items; st() = std::move(s);
}
// The new file (finish made it) run to where item upto begins, < 0: its finished picture. The screen is that then; the model keeps its file.
inline void look(int upto) {
    int res = st().res; Run keep = std::move(ru()); ru() = Run(); parse(ed().src, ru().items); rewind(res); if (upto < 0) still(); else go_to(upto);
    ru() = std::move(keep); if (!ru().stack.empty()) ru().stack[0].v = &ru().items;
}
// Points that lie within tol of the line between those that stay (Douglas-Peucker), not more than most.
inline std::vector<Pt> thinned(const std::vector<Pt> &p, size_t most, double tol = 0) {
    for (;; tol = tol ? tol * 1.3 : .6) {
        std::vector<char> keep(p.size(), 0); std::vector<std::pair<size_t, size_t>> todo; keep[0] = keep[p.size() - 1] = 1; todo.push_back({0, p.size() - 1});
        while (!todo.empty()) {
            auto [a, b] = todo.back(); todo.pop_back(); double dx = p[b].x - p[a].x, dy = p[b].y - p[a].y, l = dx * dx + dy * dy, best = tol; size_t off = 0;
            for (size_t i = a + 1; i < b; i++) { double t = l > 0 ? std::max(0., std::min(1., ((p[i].x - p[a].x) * dx + (p[i].y - p[a].y) * dy) / l)) : 0, d = hypot(p[i].x - p[a].x - t * dx, p[i].y - p[a].y - t * dy); if (d > best) { best = d; off = i; } }
            if (off) { keep[off] = 1; todo.push_back({a, off}); todo.push_back({off, b}); }
        }
        std::vector<Pt> o; for (size_t i = 0; i < p.size(); i++) if (keep[i]) o.push_back(p[i]);
        if (o.size() <= most) return o;
    }
}
inline std::string run_of(int c, const std::vector<Pt> &p) { std::vector<int> a(1, (int)p.size()); for (const Pt &q : p) { a.push_back(std::max(0, q.x)); a.push_back(std::max(0, q.y)); } return cmd_of(c, a); }
// A number in a file is never below 0: what is left of the screen or above it is cut off.
inline std::vector<Pt> shape_in(std::vector<Pt> p) {
    for (int k = 0; k < 2; k++) {
        std::vector<Pt> o; for (size_t i = 0; i < p.size(); i++) { const Pt &a = p[i], &b = p[(i + 1) % p.size()]; int u = k ? a.y : a.x, v = k ? b.y : b.x; if (u >= 0) o.push_back(a); if ((u < 0) != (v < 0)) { double t = u / (double)(u - v); Pt q = {(int)floor(a.x + (b.x - a.x) * t + .5), (int)floor(a.y + (b.y - a.y) * t + .5)}; o.push_back(q); } }
        p.swap(o);
    }
    return p;
}
inline std::vector<std::vector<Pt>> lines_in(const std::vector<Pt> &p) {
    std::vector<std::vector<Pt>> o; bool on = false;
    for (size_t i = 0; i + 1 < p.size(); i++) {
        double x0 = p[i].x, y0 = p[i].y, x1 = p[i + 1].x, y1 = p[i + 1].y, a = 0, b = 1;
        for (int k = 0; k < 2; k++) { double u = k ? y0 : x0, v = k ? y1 : x1; if (u < 0 && v < 0) { a = 2; break; } if (u < 0) a = std::max(a, u / (u - v)); else if (v < 0) b = std::min(b, u / (u - v)); }
        if (a > b) { on = false; continue; }
        Pt q = {(int)floor(x0 + (x1 - x0) * a + .5), (int)floor(y0 + (y1 - y0) * a + .5)}, r = {(int)floor(x0 + (x1 - x0) * b + .5), (int)floor(y0 + (y1 - y0) * b + .5)};
        if (!on || a > 0) { o.push_back(std::vector<Pt>(1, q)); } o.back().push_back(r); on = b == 1;
    }
    return o;
}
inline int pen_of(int reg) { for (int p = 0; p < 16; p++) if (reg_of(p) == reg) return p; return 0; }

// The object item i belongs to: a line and the D's that go on from it are one.
inline void whole(size_t i, size_t &a, size_t &b) {
    const std::vector<Item> &v = ru().items; a = i; b = i + 1; if (i >= v.size() || v[i].kind != 'C') return;
    while (a > 0 && v[a].cmd == 'D' && v[a - 1].kind == 'C' && strchr("DLP", v[a - 1].cmd)) a--;
    if (strchr("DLP", v[a].cmd)) while (b < v.size() && v[b].kind == 'C' && v[b].cmd == 'D') b++;
}
} // namespace igs

// ------------------------------------------------------------------ for BASIC

// Items a ... b - 1 are to be replaced (b < a: nothing is, it goes in before a). a < 0: where the finished picture ends. Returns a.
inline int32_t igs_ed_begin(int32_t a, int32_t b) {
    igs::Edit &e = igs::ed(); int res = igs::st().res; igs::rewind(res); e.out.clear(); e.pts.clear(); e.said.clear(); e.ready = false;
    if (a < 0) { e.a = e.b = (int)igs::picture_end(); e.was = e.now = e.want = igs::st(); return e.a; }
    e.a = a; e.b = std::max(a, b); igs::go_to(e.a); e.was = e.now = igs::st(); igs::go_to(e.b); e.want = igs::st(); igs::st() = e.was; return e.a;
}
inline void igs_ed_again() { igs::Edit &e = igs::ed(); e.out.clear(); e.pts.clear(); e.now = e.was; } // the writing from its start
inline void igs_ed_pen(int32_t which, int32_t pen) { igs::State s = igs::ed().now; s.pen[which & 3] = pen & 15; igs::bring(s, which & 3); }
// The writing mode. only: what is drawn has no gaps, so replace and transparent are the same.
inline void igs_ed_mode(int32_t m, int32_t solid) { igs::State &n = igs::ed().now; if (solid && m < 3 && n.mode < 3) return; if (m == n.mode) return; n.mode = m; igs::add(igs::cmd_of('M', {m})); }
inline void igs_ed_line(int32_t type, int32_t wide, int32_t ends) { igs::State &n = igs::ed().now; if (type != n.ltype || (type == 1 && (std::min(39, (wide - 1) | 1)) != n.lwide)) { n.ltype = type; if (type == 7) { n.urow = 0; wide = 0; } else n.lwide = std::min(39, (wide - 1) | 1); igs::add(igs::cmd_of('T', {2, type, type == 7 ? 0 : n.lwide})); if (type == 7) n.lend = 0; } if (ends != n.lend) { n.lend = ends; igs::add(igs::cmd_of('T', {2, type, ends})); } }
inline void igs_ed_fill(int32_t kind, int32_t index, int32_t border) { igs::State &n = igs::ed().now; if (kind < 2) index = 1; if (kind == n.fkind && (kind < 2 || index == n.findex) && (border != 0) == n.border) return; n.fkind = kind; n.findex = index; n.border = border != 0; igs::add(igs::cmd_of('A', {kind, index, border ? 1 : 0})); }
inline void igs_ed_text(int32_t effects, int32_t size, int32_t turn) { igs::State &n = igs::ed().now; if (effects == n.effects && size == n.points && turn == n.turn) return; n.effects = effects; n.points = size; n.turn = turn; igs::add(igs::cmd_of('E', {effects, size, turn})); }
inline void igs_ed_dot() { igs::State s = igs::ed().now; s.mtype = s.msize = 1; igs::bring(s, igs::K_MARK); } // points are points
inline void igs_ed_cmd(const char *t, int32_t n) { // any command; L, P and D move the draw-to point
    std::string s(t, n); igs::add(s); igs::Reader r(s); igs::Item i; i.cmd = (unsigned char)s[0]; i.mode = 0; r.p = 2; igs::command(r, i);
    igs::State &w = igs::ed().now; size_t k = i.a.size(); if (strchr("PDL", i.cmd) && k >= 2) { w.dx = i.a[k - 2]; w.dy = i.a[k - 1]; }
}
inline void igs_ed_write(int32_t x, int32_t y, const char *t, int32_t n) { std::string s; for (int i = 0; i < n && i < 127; i++) s += t[i] == '@' || t[i] == 13 || t[i] == 10 ? ' ' : t[i]; igs::add(igs::cmd_of('W', {x, y}, s)); }
inline void igs_ed_pt(int32_t x, int32_t y) { std::vector<igs::Pt> &p = igs::ed().pts; igs::Pt q = {x, y}; if (p.empty() || p.back().x != x || p.back().y != y) p.push_back(q); }
inline int32_t igs_ed_points() { return (int32_t)igs::ed().pts.size(); }
// The points so far as a command: 0 lines (128 a command, more go on from the last), 1 a filled shape (128 at most: the flattest corners go). freehand: points on a line go.
inline void igs_ed_poly(int32_t filled, int32_t freehand) {
    igs::Edit &e = igs::ed(); std::vector<igs::Pt> p; p.swap(e.pts); if (p.empty()) return;
    if (filled) { p = igs::shape_in(p); if (p.size() > 1) igs::add(igs::run_of('f', igs::thinned(p, 128))); else if (p.size() == 1) igs::add(igs::cmd_of('Z', {p[0].x, p[0].y, p[0].x, p[0].y})); return; }
    if (p.size() == 1) p.push_back(p[0]);
    if (freehand) p = igs::thinned(p, 100000, .7);
    for (const std::vector<igs::Pt> &l : igs::lines_in(p)) for (size_t k = 0; k + 1 < l.size(); k += 127) {
        std::vector<igs::Pt> q(l.begin() + k, l.begin() + std::min(l.size(), k + 128));
        if (q.size() == 2) { igs::add(igs::cmd_of('L', {q[0].x, q[0].y, q[1].x, q[1].y})); e.now.dx = q[1].x; e.now.dy = q[1].y; } else igs::add(igs::run_of('z', q));
    }
}
// The colour register nearest to c on the screen there; its distance (0 = it is that one) in the upper half.
inline int32_t igs_ed_near(uint32_t c) {
    igs::State &s = igs::ed().was; int best = 1 << 30, at = 0;
    for (int i = 0; i < 1 << s.planes; i++) { uint32_t k = igs::rgb(s.reg[i]); int r = (int)(k >> 16 & 255) - (int)(c >> 16 & 255), g = (int)(k >> 8 & 255) - (int)(c >> 8 & 255), b = (int)(k & 255) - (int)(c & 255), d = r * r * 2 + g * g * 4 + b * b * 3; if (d < best) { best = d; at = i; } }
    return at | std::min(best, 30000) << 16;
}
inline int32_t igs_ed_pen_of(int32_t reg) { return igs::pen_of(reg); }
inline int32_t igs_ed_used(int32_t reg) { for (unsigned char c : igs::ed().was.px) if (c == reg) return 1; for (int i = 0; i < 4; i++) if (igs::reg_of(igs::ed().now.pen[i]) == reg) return 1; return 0; }
// Register reg gets the ST's colour nearest to c, from here on; the colour it then is.
inline uint32_t igs_ed_set(int32_t reg, uint32_t c) { auto l = [](int v) { return (v * 7 + 127) / 255; }; int r = l(c >> 16 & 255), g = l(c >> 8 & 255), b = l(c & 255); igs::add(igs::cmd_of('S', {igs::pen_of(reg), r, g, b})); return igs::rgb(r << 8 | g << 4 | b); }
inline uint32_t igs_ed_st(uint32_t c) { auto l = [](int v) { return (v * 7 + 127) / 255; }; return igs::rgb(l(c >> 16 & 255) << 8 | l(c >> 8 & 255) << 4 | l(c & 255)); } // the ST's colour nearest to c
inline int32_t igs_ed_reg(int32_t reg, uint32_t c) { return (igs::rgb(igs::ed().was.reg[reg & 15]) & 0xFFFFFF) == (c & 0xFFFFFF); } // register reg is that colour
inline int32_t igs_ed_mem(int32_t down) { igs::State &s = igs::ed().was; int m = s.route & 1, n = down ? s.gy1[m] - s.gy0[m] : s.gx1[m] - s.gx0[m]; return s.gx1[m] || s.gy1[m] ? n + 1 : 0; } // how wide (high) the box kept in memory is there
inline int32_t igs_ed_size() { return (int32_t)igs::ed().out.size(); }
inline int32_t igs_ed_last() { return igs::ed().b >= (int)igs::ru().items.size(); } // nothing comes after it
inline void igs_ed_show() { igs::show(); }
// The new file: how long it is (igs_ed_get has it); igs_ed_at: how many of its items are done after what was written.
inline int32_t igs_ed_done() { igs::finish(); return (int32_t)igs::ed().src.size(); }
inline void igs_ed_look(int32_t upto) { igs::look(upto); }
inline int32_t igs_ed_items() { std::vector<igs::Item> v; igs::parse(igs::ed().src, v); return (int32_t)v.size(); }
inline void igs_ed_get(char *d) { memcpy(d, igs::ed().src.data(), igs::ed().src.size()); }
inline int32_t igs_ed_at() { return igs::ed().a + igs::ed().added; }
inline int32_t igs_ed_textw(int32_t n) { igs::State &s = igs::ed().now; igs::Face f = igs::face(s.points); return n * (f.w * f.by + (s.effects & 16 ? 2 : 0)); }
inline int32_t igs_ed_texth(int32_t up) { igs::State &s = igs::ed().now; igs::Face f = igs::face(s.points); return up ? f.base : f.h * f.by; } // (up: above the baseline)
inline int32_t igs_ed_round(int32_t r) { return igs::round_y(r); }

// --- what is there already ---

// The object of item i: 0 its first item, 1 the one after its last, 2 - 5 the box of what it changes (x0 y0 x1 y1; x1 < x0: nothing).
inline int32_t igs_ob(int32_t i, int32_t what) {
    static int is = -2, r[6]; static std::string of;
    if (i != is || of != igs::ru().src || what < 0) {
        size_t a, b; igs::whole(i, a, b); is = i; of = igs::ru().src; r[0] = (int)a; r[1] = (int)b; r[2] = r[3] = 9999; r[4] = r[5] = -1;
        int res = igs::st().res; igs::rewind(res); igs::go_to(a); std::vector<unsigned char> was = igs::st().px; igs::go_to(b); igs::State &s = igs::st();
        if (was.size() == s.px.size()) for (int y = 0; y < s.h; y++) for (int x = 0; x < s.w; x++) if (was[(size_t)y * s.w + x] != s.px[(size_t)y * s.w + x]) { r[2] = std::min(r[2], x); r[4] = std::max(r[4], x); r[3] = std::min(r[3], y); r[5] = std::max(r[5], y); }
    }
    return what < 0 ? 0 : r[std::min(what, 5)];
}
// The first item from i on that draws (by 1) or the last one before i (by -1), -1 = none.
inline int32_t igs_ob_next(int32_t i, int32_t by) { const std::vector<igs::Item> &v = igs::ru().items; if (by < 0) i--; for (; i >= 0 && i < (int32_t)v.size(); i += by) if (igs::pictures(v[i])) return i; return -1; }
// Items a ... b - 1 moved by dx, dy, in place (then igs_ed_done). 0 = there is nothing to move in them.
inline int32_t igs_ob_move(int32_t a, int32_t b, int32_t dx, int32_t dy) {
    igs_ed_begin(a, b); igs::Edit &e = igs::ed(); int n = 0;
    for (int k = a; k < b; k++) {
        igs::Item i = igs::ru().items[k]; if (i.kind != 'C') return 0;
        auto put = [&](int &v, bool down) { int d = down ? dy : dx, t = v >> 20; if (t && t != igs::T_PLUS && t != igs::T_FROM) return; int x = std::max(0, std::min(9999, (v & 0xFFFF) + d)); v = t ? igs::tagged(t, x) : x; n++; };
        if (i.cmd == '&') { // the places in a loop's groups of numbers
            if (!i.texts.empty() || i.mode == '|') return 0;
            size_t at = 4; while (at < i.a.size()) { int c = (unsigned char)i.s[0]; if (i.s.size() > 1) { int q = i.a[at++]; if (q >> 20) return 0; c = (unsigned char)i.s[std::min<size_t>(i.s.size() - 1, q)]; } std::vector<int> g; while ((int)g.size() < igs::arity(c, g) && at + g.size() < i.a.size()) g.push_back(i.a[at + g.size()]); if (g.empty()) break; igs::each_place(c, i.a, at, g.size(), put); at += g.size(); }
            std::string s = "&>"; for (int q = 0; q < 4; q++) s += igs::text_of(i.a[q]) + ","; s += i.s.size() > 1 ? ">" + i.s + "@" : i.s; s += std::string(1, i.mode) + std::to_string(i.a.size() - 4); for (size_t q = 4; q < i.a.size(); q++) s += "," + igs::text_of(i.a[q]); igs::add(s + ":"); continue;
        }
        igs::each_place(i.cmd, i.a, 0, i.a.size(), put);
        if (*igs::places(i.cmd) || (i.cmd == 'X' && i.a[0] == 4 && i.a.size() > 6)) igs::add(igs::cmd_of(i.cmd, i.a, i.s)); else igs::add(igs::bare(igs::ru().src, i));
        if (strchr("PDL", i.cmd) && i.a.size() > 1) { e.now.dx = i.a[i.a.size() - 2]; e.now.dy = i.a[i.a.size() - 1]; }
    }
    for (int k = 0; k < igs::K_TO; k++) igs::take(e.now, e.want, k);
    return n;
}
// Items a ... b - 1 with pen for what they draw (then igs_ed_done). 0 = nothing in them has one.
inline int32_t igs_ob_pen(int32_t a, int32_t b, int32_t pen) {
    igs_ed_begin(a, b); int n = 0;
    for (int w = 0; w < 4; w++) for (int k = a; k < b; k++) { const igs::Item &i = igs::ru().items[k]; if (i.kind == 'C' && i.cmd != '&' && igs::deals(i.cmd, i.a.empty() ? 0 : i.a[0], w) == 1) { igs_ed_pen(w, pen); n++; break; } }
    for (int k = a; k < b; k++) igs::add(igs::bare(igs::ru().src, igs::ru().items[k]));
    igs::take(igs::ed().now, igs::ed().want, igs::K_TO); return n;
}
// Items a ... b - 1 go (then igs_ed_done). plain: what they set goes too; else the later ones keep what they count on.
inline void igs_ob_cut(int32_t a, int32_t b, int32_t plain) { igs_ed_begin(a, b); if (plain) igs::ed().want = igs::ed().now; }
// Items a ... b - 1 to the place before item to (not one of them), with the settings they have now. The new file's length; igs_ed_at is after them.
inline int32_t igs_ob_order(int32_t a, int32_t b, int32_t to) {
    igs::Run &r = igs::ru(); int res = igs::st().res; if (to >= a && to <= b) return 0;
    igs_ed_begin(a, b); igs::State had = igs::ed().was; std::string body; for (int k = a; k < b; k++) body += igs::bare(r.src, r.items[k]);
    bool use[igs::K_ALL] = {false}; for (int k = a; k < b; k++) { const igs::Item &i = r.items[k]; for (int q = 0; q < igs::K_ALL; q++) if (i.kind == 'C' && (i.cmd == '&' || igs::deals(i.cmd, i.a.empty() ? 0 : i.a[0], q) == 1)) use[q] = true; }
    use[igs::K_TO] = r.items[a].cmd == 'D' || r.items[a].cmd == '&';
    auto put = [&](int at) { igs_ed_begin(at, at); for (int q = 0; q < igs::K_ALL; q++) if (use[q]) igs::bring(had, q); igs::add(body); igs::State &n = igs::ed().now; n.dx = -1; igs::finish(); };
    auto cut = [&](int p, int q) { igs_ob_cut(p, q, 0); igs::finish(); };
    auto load = [&]() { std::string t = igs::ed().src; igs_load(t.data(), (int32_t)t.size(), res); };
    if (to > b) { put(to); int at = igs_ed_at(), add = igs::ed().added; load(); int before = (int)igs::ru().items.size(); cut(a, b); int gone = before; std::vector<igs::Item> v; igs::parse(igs::ed().src, v); gone -= (int)v.size(); igs::ed().a = at - add - gone; igs::ed().added = add; }
    else { put(to); int at = igs_ed_at(), add = igs::ed().added; size_t had_n = igs::ru().items.size(); load(); int more = (int)(igs::ru().items.size() - had_n); cut(a + more, b + more); igs::ed().a = at - add; igs::ed().added = add; }
    return (int32_t)igs::ed().src.size();
}
// Items a ... b - 1 once more, times - 1 times, each dx, dy further and wait 1/200 s after each: after them (then igs_ed_done).
// A loop (&) where one can do it, else the commands themselves. 0 = it cannot be.
inline int32_t igs_ob_loop(int32_t a, int32_t b, int32_t times, int32_t dx, int32_t dy, int32_t wait) {
    igs::Run &r = igs::ru(); if (times < 2 || b <= a) return 0;
    std::string names; std::vector<int> nums; bool can = !dx || !dy || abs(dx) == abs(dy), any = false; int w = 0;
    for (int k = a; k < b; k++) {
        const igs::Item &i = r.items[k]; if (i.kind != 'C' || strchr("&<?N", i.cmd) || (i.cmd == 'X' && strchr("\3\4\5\6\7\11\13", i.a[0]) && i.a[0])) return 0;
        any = true; w += i.cmd == 'W'; size_t at = names.find((char)i.cmd); if (at == std::string::npos) { at = names.size(); names += (char)i.cmd; }
        nums.push_back((int)at); size_t o = nums.size(); nums.insert(nums.end(), i.a.begin(), i.a.end());
        auto put = [&](int &v, bool down) { int d = down ? dy : dx; if (d) { if (v >> 20) can = false; else v = igs::tagged(d > 0 ? igs::T_PLUS : igs::T_FROM, v); } };
        igs::each_place(i.cmd, nums, o, i.a.size(), put);
    }
    if (!any) return 0;
    if (w > 1 || names.size() > 120 || nums.size() > 2000) can = false; // (a loop's W has one text: the last one's)
    int step = std::max(abs(dx), abs(dy));
    if (can) {
        igs_ed_begin(b, b); std::vector<int> n; if (names.size() == 1) { int c = (unsigned char)names[0]; size_t at = 0; while (at < nums.size()) { at++; std::vector<int> g; while ((int)g.size() < igs::arity(c, g) && at < nums.size()) g.push_back(nums[at++]); n.insert(n.end(), g.begin(), g.end()); } } else n = nums;
        std::string s = "&>" + std::to_string(step ? step : 1) + "," + std::to_string((step ? step : 1) * (times - 1)) + "," + std::to_string(step ? step : 1) + "," + std::to_string(wait) + "," + (names.size() > 1 ? ">" + names + "@" : names) + "," + std::to_string(n.size());
        for (int v : n) s += "," + igs::text_of(v); igs::add(s + ":"); igs::ed().now.dx = -1; for (int q = 0; q < igs::K_TO; q++) igs::take(igs::ed().now, igs::ed().want, q); return 1;
    }
    igs_ed_begin(b, b);
    for (int t = 1; t < times; t++) {
        for (int k = a; k < b; k++) { igs::Item i = r.items[k]; bool ok = true; auto put = [&](int &v, bool down) { if (v >> 20) ok = false; else v = std::max(0, v + (down ? dy : dx) * t); }; igs::each_place(i.cmd, i.a, 0, i.a.size(), put); if (!ok) return 0; igs::add(*igs::places(i.cmd) ? igs::cmd_of(i.cmd, i.a, i.s) : igs::bare(r.src, i)); }
        if (wait) igs::add(igs::cmd_of('q', {std::max(1, std::min(180, (wait * 60 + 100) / 200))}));
    }
    igs::ed().now.dx = -1; return 2;
}

// --- a box that goes over the picture ---

// The box x0 y0 - x1 y1 goes to tx, ty (its corner), step pixels at a time, wait 1/200 s after each, and what it goes
// over comes back: igs_ed_begin was there, igs_ed_done follows. stays: its place keeps a copy, else that gets the
// color most of the box's edge has. The steps, 0 = it is there already.
//   the picture without the box goes into the ST's memory - whole screens, as the width of a memory row is the last
//   grab's; the box itself is on the screen and is copied from step to step, and what it leaves comes out of the
//   memory after that: nothing flickers. To get both, screen and memory change places by three XORs
inline int32_t igs_ed_along(int32_t x0, int32_t y0, int32_t x1, int32_t y1, int32_t tx, int32_t ty, int32_t step, int32_t wait, int32_t stays) {
    igs::Edit &e = igs::ed(); const igs::State &s = e.was; using igs::T_PLUS; using igs::T_FROM;
    x0 = std::max(0, x0); y0 = std::max(0, y0); x1 = std::min(s.w - 1, x1); y1 = std::min(s.h - 1, y1); int w = x1 - x0 + 1, h = y1 - y0 + 1; if (w < 1 || h < 1) return 0;
    tx = std::max(0, std::min(s.w - w, tx)); ty = std::max(0, std::min(s.h - h, ty)); int dx = tx - x0, dy = ty - y0, far1 = std::max(abs(dx), abs(dy)); if (!far1) return 0; step = std::max(1, std::min(step, far1));
    auto G = [&](const std::vector<int> &a) { igs::add(igs::cmd_of('G', a)); };
    // (it came there by such a move, and nothing was drawn since: the memory has the picture without it already)
    const std::vector<unsigned char> &mem = s.mem[0]; bool goes_on = !stays && s.route == 0 && mem.size() == s.px.size() && !s.gx0[0] && !s.gy0[0] && s.gx1[0] == s.w - 1 && s.gy1[0] == s.h - 1, other = false;
    for (int y = 0; y < s.h && goes_on; y++) for (int x = 0; x < s.w; x++) { size_t i = (size_t)y * s.w + x; if (mem[i] == s.px[i]) continue; if (x < x0 || x > x1 || y < y0 || y > y1) { goes_on = false; break; } other = true; }
    goes_on = goes_on && other;
    if (!goes_on) G({1, 3, 0, 0, s.w - 1, s.h - 1});
    if (!stays && !goes_on) {
        int n[16] = {0}, best = 0; auto see = [&](int x, int y) { n[s.px[(size_t)y * s.w + x] & 15]++; };
        for (int x = x0; x <= x1; x++) { see(x, y0); see(x, y1); } for (int y = y0; y <= y1; y++) { see(x0, y); see(x1, y); }
        for (int i = 1; i < 16; i++) if (n[i] > n[best]) best = i;
        igs_ed_pen(2, igs::pen_of(best)); igs_ed_fill(1, 1, 1); igs_ed_mode(1, 1); igs::add(igs::cmd_of('Z', {x0, y0, x1, y1}));
        G({1, 6, 0, 0, s.w - 1, s.h - 1}); G({3, 6, 0, 0, s.w - 1, s.h - 1, 0, 0}); G({1, 6, 0, 0, s.w - 1, s.h - 1});
    }
    auto moves = [&](int x, int y, int sx, int sy) { // one step from x, y: the box, then what it uncovers
        std::vector<std::vector<int>> g; g.push_back({0, 3, x, y, x + w - 1, y + h - 1, x + sx, y + sy});
        if (sx) { int q = std::min(w, abs(sx)), a = sx > 0 ? x : x + w - q; g.push_back({3, 3, a, y, a + q - 1, y + h - 1, a, y}); }
        if (sy && abs(sx) < w) { int q = std::min(h, abs(sy)), a = sy > 0 ? y : y + h - q; g.push_back({3, 3, x, a, x + w - 1, a + q - 1, x, a}); }
        return g;
    };
    int x = x0, y = y0, steps = 0;
    if (!dx || !dy || abs(dx) == abs(dy)) { // a loop can do it
        int n = far1 / step, ux = (dx > 0) - (dx < 0), uy = (dy > 0) - (dy < 0);
        if (n > 1) {
            std::vector<int> a; for (const std::vector<int> &g : moves(x, y, ux * step, uy * step)) for (size_t i = 0; i < g.size(); i++) { int u = i < 2 ? 0 : i & 1 ? uy : ux; a.push_back(u ? igs::tagged(u > 0 ? T_PLUS : T_FROM, g[i]) : g[i]); }
            std::string t = "&>0," + std::to_string((n - 1) * step) + "," + std::to_string(step) + "," + std::to_string(wait) + ",G," + std::to_string(a.size()); for (int v : a) t += "," + igs::text_of(v);
            igs::add(t + ":"); x += ux * step * n; y += uy * step * n; steps = n;
        }
    }
    int fx = x, fy = y, rest = std::max(abs(tx - x), abs(ty - y)), n = (rest + step - 1) / step;
    for (int i = 1; i <= n; i++) {
        int qx = fx + (int)floor((double)(tx - fx) * i / n + .5), qy = fy + (int)floor((double)(ty - fy) * i / n + .5);
        for (const std::vector<int> &g : moves(x, y, qx - x, qy - y)) G(g);
        x = qx; y = qy; steps++; if (wait) igs::add(igs::cmd_of('q', {std::max(1, std::min(180, wait * 60 / 200 - 1))}));
    }
    return steps;
}

// --- click zones ---

// The zones there are when upto items are done (-1: in the finished picture): how many. It runs the script.
inline std::vector<std::pair<igs::Zone, int>> &igs_zones_of() { static std::vector<std::pair<igs::Zone, int>> z; return z; }
inline int32_t igs_zones(int32_t upto) {
    igs::Run &r = igs::ru(); int res = igs::st().res; igs::rewind(res); int end = upto; if (upto < 0) end = (int)igs::picture_end(); else igs::go_to(upto);
    auto &o = igs_zones_of(); o.clear();
    for (const igs::Zone &z : igs::st().zones) { int at = -1; for (int i = std::min(end, (int)r.items.size()) - 1; i >= 0 && at < 0; i--) { const igs::Item &c = r.items[i]; if (c.kind == 'C' && c.cmd == 'X' && c.a.size() > 6 && c.a[0] == 4 && c.a[1] == z.id) at = i; } o.push_back(std::make_pair(z, at)); }
    return (int32_t)o.size();
}
inline int32_t igs_zone(int32_t i, int32_t what) { // 0 its number, 1 - 4 x1 y1 x2 y2, 5 its item, 6 how long what it sends is (igs_text has it then)
    auto &o = igs_zones_of(); if (i < 0 || i >= (int32_t)o.size()) return -1; const igs::Zone &z = o[i].first;
    switch (what) { case 0: return z.id; case 1: return z.x1; case 2: return z.y1; case 3: return z.x2; case 4: return z.y2; case 5: return o[i].second; } igs::said() = z.s; return (int32_t)z.s.size();
}
inline int32_t igs_zone_free() { for (int k = 0; k < 47; k++) { bool is = false; for (auto &z : igs_zones_of()) is = is || z.first.id == k; if (!is) return k; } return -1; } // the lowest number none has
inline int32_t igs_fill_row(int32_t fill, int32_t y) { igs::Fill f = igs::pattern(fill / 100, fill % 100); return f.row[y & (f.high - 1)]; } // 16 dots of a pattern, the left one the highest bit
#endif
