// A stroke as a shape of its own: what a line of a width covers, with its caps, joins, miter limit
// and dashes (Outline Stroke, the vector Eraser). Every side is offset on both sides with curves
// that stay within TOL of the true offset; where a bend is tighter than half the width the inner
// offset runs backwards, and that part is a piece of its own. All pieces (sides, corners, ends) go
// one way round and are made one shape by vector_bool.h. In and out: path text (M L C Z).
// Header-only; DEV/vector/unit.cpp + offset-fuzz.cpp test it. Used by DECLARE LIBRARY
// (TOOLS/VECTOR-OUTLINE).
#ifndef DRAW_VECTOR_OFFSET_H
#define DRAW_VECTOR_OFFSET_H
#include "vector_bool.h"

namespace voff {
using namespace vbool;

struct Line { std::vector<Cub> v; bool closed; P dot; };         // v empty: a dot
struct Pen { double r; int cap, join; double ml; };
const double TOL = .02;

inline P add(P a, P b, double k) { P r = {a.x + b.x * k, a.y + b.y * k}; return r; }
inline P unit(P a) { double l = std::hypot(a.x, a.y); P r = {l > 0 ? a.x / l : 1, l > 0 ? a.y / l : 0}; return r; }
inline P normal(P t) { P r = {-t.y, t.x}; return r; }            // (y runs down: on the line's right)
inline P way(const Cub &c, double t) {                           // the direction it goes at t
    P s = slope(c, t); double z = 1e-6 * (1 + dist(c.a, c.b) + dist(c.b, c.c) + dist(c.c, c.d));
    if (std::hypot(s.x, s.y) > z) return unit(s);
    double a = std::max(0., t - 1e-3), b = std::min(1., t + 1e-3); P p = at(c, a), q = at(c, b), r = {q.x - p.x, q.y - p.y}; return unit(r);
}
inline double curve(const Cub &c, double t) {                    // its curvature (+ = turns to its right)
    if (c.line) return 0;
    P s = slope(c, t); double u = 1 - t, l = std::hypot(s.x, s.y);
    double x = 6 * u * (c.c.x - 2 * c.b.x + c.a.x) + 6 * t * (c.d.x - 2 * c.c.x + c.b.x), y = 6 * u * (c.c.y - 2 * c.b.y + c.a.y) + 6 * t * (c.d.y - 2 * c.c.y + c.b.y);
    return l < 1e-9 ? 0 : (s.x * y - s.y * x) / (l * l * l);
}

// The offset of c by k along its normal as one curve. = how far it is off.
inline double side(const Cub &c, double k, Cub &o) {
    P t0 = way(c, 0), t1 = way(c, 1); o.line = false; o.a = add(c.a, normal(t0), k); o.d = add(c.d, normal(t1), k);
    double a11 = 0, a12 = 0, a22 = 0, b1 = 0, b2 = 0; P q[9], n[9];
    for (int i = 1; i < 9; i++) {
        double t = i / 9., u = 1 - t, m1 = 3 * u * u * t, m2 = 3 * u * t * t, e0 = u * u * u + m1, e3 = t * t * t + m2;
        n[i] = normal(way(c, t)); q[i] = add(at(c, t), n[i], k);
        P d = {q[i].x - e0 * o.a.x - e3 * o.d.x, q[i].y - e0 * o.a.y - e3 * o.d.y};
        a11 += m1 * m1; a12 += m1 * m2 * (t0.x * t1.x + t0.y * t1.y); a22 += m2 * m2; b1 += m1 * (d.x * t0.x + d.y * t0.y); b2 += m2 * (d.x * t1.x + d.y * t1.y);
    }
    double det = a11 * a22 - a12 * a12, h0 = 0, h1 = 0;
    if (det > 1e-9) { h0 = (b1 * a22 - b2 * a12) / det; h1 = (a11 * b2 - a12 * b1) / det; }
    o.b = add(o.a, t0, h0); o.c = add(o.d, t1, h1); double e = 0;
    for (int i = 1; i < 9; i++) { // across the line: along it the two may run at their own pace
        P p = at(o, i / 9.); double dx = p.x - q[i].x, dy = p.y - q[i].y, x = std::fabs(dx * n[i].x + dy * n[i].y), y = std::fabs(dx * n[i].y - dy * n[i].x);
        e = std::max(e, x + y * .1);
    }
    return e;
}

struct Maker {
    Pen pen; std::string o;
    void loop(std::vector<Cub> &v) { // one closed piece, always the same way round
        double a = 0; for (size_t i = 0; i < v.size(); i++) { P p = v[i].a; int n = v[i].line ? 1 : 8; for (int k = 1; k <= n; k++) { P q = at(v[i], (double)k / n); a += p.x * q.y - q.x * p.y; p = q; } }
        if (std::fabs(a) < 1e-9) return;
        Out u; u.closed = true; u.area = a; u.v = v;
        if (a < 0) { std::reverse(u.v.begin(), u.v.end()); for (size_t i = 0; i < u.v.size(); i++) u.v[i] = turned(u.v[i]); }
        text(o, u);
    }
    void arc(std::vector<Cub> &v, P m, P from, P to, bool right) { // round m
        double a = std::atan2(from.y - m.y, from.x - m.x), b = std::atan2(to.y - m.y, to.x - m.x), d = b - a, r = pen.r;
        if (right) { while (d < 0) d += 2 * PI; } else while (d > 0) d -= 2 * PI;
        int n = std::max(1, (int)std::ceil(std::fabs(d) / (PI / 2) - 1e-6)); double h = 4. / 3 * std::tan(d / n / 4) * r; P p = from;
        for (int i = 1; i <= n; i++) {
            double x = a + d * (i - 1) / n, y = a + d * i / n; Cub c; c.line = false; c.a = p; P e = {m.x + r * std::cos(y), m.y + r * std::sin(y)}; if (i == n) e = to;
            c.b.x = p.x - std::sin(x) * h; c.b.y = p.y + std::cos(x) * h; c.c.x = e.x + std::sin(y) * h; c.c.y = e.y - std::cos(y) * h; c.d = e; v.push_back(c); p = e;
        }
    }
    void disc(P m) { std::vector<Cub> v; P a = {m.x + pen.r, m.y}, b = {m.x - pen.r, m.y}; arc(v, m, a, b, true); arc(v, m, b, a, true); loop(v); }
    void box(P a, P b, P t, double e0, double e1) { // the side a-b, e0 / e1 longer at its ends
        P n = normal(t); a = add(a, t, -e0); b = add(b, t, e1); P q[4] = {add(a, n, -pen.r), add(b, n, -pen.r), add(b, n, pen.r), add(a, n, pen.r)};
        std::vector<Cub> v; for (int i = 0; i < 4; i++) v.push_back(straight(q[i], q[(i + 1) % 4])); loop(v);
    }
    void part(const Cub &c, bool back, int deep) { // one bend; back: its inner offset runs backwards
        P t0 = way(c, 0), t1 = way(c, 1); Cub l, r; bool wide = t0.x * t1.x + t0.y * t1.y < -.05;
        double e = wide ? 9 : std::max(side(c, -pen.r, l), side(c, pen.r, r));
        if (e > TOL && deep < 9) { P s = slope(c, .5); if (std::hypot(s.x, s.y) < .02 * (dist(c.a, c.b) + dist(c.b, c.c) + dist(c.c, c.d))) disc(at(c, .5)); /* (it stops and turns there) */ part(cut(c, 0, .5), back, deep + 1); part(cut(c, .5, 1), back, deep + 1); return; }
        if (wide) { disc(at(c, .5)); if (dist(c.a, c.d) > 1e-6) { P d = {c.d.x - c.a.x, c.d.y - c.a.y}; box(c.a, c.d, unit(d), 0, 0); } return; } // (a cusp)
        std::vector<Cub> v; v.push_back(l); v.push_back(straight(l.d, r.d)); v.push_back(turned(r)); v.push_back(straight(r.a, l.a));
        if (!back) { loop(v); return; }
        Out u; u.closed = true; u.v = v; State &s = st(); std::string keep; keep.swap(s.out); int n = s.parts;
        s.d[0].clear(); text(s.d[0], u); s.evenodd[0] = false; shapes(0, false); o += s.out; s.out.swap(keep); s.parts = n;
    }
    void bend(const Cub &c) { // a curve: cut where an offset turns back
        std::vector<double> t(1, 0.); const int N = 48; double u = 0, f = 1 - std::fabs(curve(c, 0)) * pen.r;
        for (int i = 1; i <= N; i++) {
            double v = (double)i / N, g = 1 - std::fabs(curve(c, v)) * pen.r;
            if ((f < 0) != (g < 0)) { double a = u, b = v; for (int k = 0; k < 40; k++) { double m = (a + b) / 2; if ((1 - std::fabs(curve(c, m)) * pen.r < 0) == (f < 0)) a = m; else b = m; } if (a > t.back() + 1e-4 && a < 1 - 1e-4) t.push_back(a); }
            u = v; f = g;
        }
        t.push_back(1);
        for (size_t i = 0; i + 1 < t.size(); i++) part(cut(c, t[i], t[i + 1]), std::fabs(curve(c, (t[i] + t[i + 1]) / 2)) * pen.r > 1, 0);
    }
    void corner(P m, P t0, P t1) {
        double cr = t0.x * t1.y - t0.y * t1.x, dt = t0.x * t1.x + t0.y * t1.y; if (std::fabs(cr) < 1e-7 && dt > 0) return;
        double k = cr > 0 ? -pen.r : pen.r; P a = add(m, normal(t0), k), b = add(m, normal(t1), k); std::vector<Cub> v; // the outer side
        double half = std::sqrt(std::max(0., (1 + dt) / 2)); v.push_back(straight(m, a));
        if (dt > .9998) v.push_back(straight(a, b)); // (as good as smooth)
        else if (pen.join == 1) arc(v, m, a, b, cr > 0);
        else if (pen.join == 0 && half > 1e-6 && 1 / half <= pen.ml) { P d = {(a.x + b.x) / 2 - m.x, (a.y + b.y) / 2 - m.y}, x = add(m, unit(d), pen.r / half); v.push_back(straight(a, x)); v.push_back(straight(x, b)); }
        else v.push_back(straight(a, b));
        v.push_back(straight(b, m)); loop(v);
    }
    void end(P m, P t) { // t: outwards
        P n = normal(t), a = add(m, n, -pen.r), b = add(m, n, pen.r); std::vector<Cub> v;
        if (pen.cap == 1) { arc(v, m, a, b, true); v.push_back(straight(b, a)); loop(v); }
        else if (pen.cap == 2) box(m, m, t, 0, pen.r);
    }
    void line(const Line &l) {
        if (l.v.empty()) { P t = {1, 0}; if (pen.cap == 1) disc(l.dot); else if (pen.cap == 2) box(l.dot, l.dot, t, pen.r, pen.r); return; }
        size_t n = l.v.size();
        for (size_t i = 0; i < n; i++) {
            const Cub &c = l.v[i];
            if (c.line || bend_(c)) box(c.a, c.d, way(straight(c.a, c.d), 0), 0, 0); else bend(c);
            if (i + 1 < n || l.closed) corner(c.d, out(c, 1), out(l.v[(i + 1) % n], 0));
        }
        if (!l.closed) { P t = out(l.v[0], 0), u = {-t.x, -t.y}; end(l.v[0].a, u); end(l.v[n - 1].d, out(l.v[n - 1], 1)); }
    }
    static bool bend_(const Cub &c) { // a curve that is a straight line from end to end
        if (vbool::bend(c) > 1e-4) return false;
        P d = {c.d.x - c.a.x, c.d.y - c.a.y}; double l = d.x * d.x + d.y * d.y, a = ((c.b.x - c.a.x) * d.x + (c.b.y - c.a.y) * d.y) / (l + 1e-30), b = ((c.c.x - c.a.x) * d.x + (c.c.y - c.a.y) * d.y) / (l + 1e-30);
        return a > -1e-6 && b > -1e-6 && a < 1 + 1e-6 && b < 1 + 1e-6;
    }
    static P out(const Cub &c, double t) { return c.line || bend_(c) ? way(straight(c.a, c.d), 0) : way(c, t); }
};

inline void read(const char *s, size_t n, std::vector<Line> &o) {
    const char *e = s + n; P p = {0, 0}, a = p; char cmd = 'M'; Line l; l.closed = false; bool open = false; l.dot = p;
    while (true) {
        while (s < e && (*s == ' ' || *s == ',' || *s == '\n' || *s == '\r' || *s == '\t')) s++;
        if (s >= e) break;
        if (*s == 'M' || *s == 'L' || *s == 'C' || *s == 'Z' || *s == 'z') {
            cmd = *s++;
            if (cmd == 'Z' || cmd == 'z') { if (open) { if (dist(p, a) > 1e-6) l.v.push_back(straight(p, a)); l.closed = !l.v.empty(); o.push_back(l); l.v.clear(); l.closed = false; open = false; } p = a; l.dot = a; continue; }
        }
        if (cmd == 'M') { if (open) o.push_back(l); l.v.clear(); l.closed = false; p.x = num(s, e); p.y = num(s, e); a = p; l.dot = p; open = true; cmd = 'L'; continue; }
        open = true; Cub c;
        if (cmd == 'C') { c.line = false; c.a = p; c.b.x = num(s, e); c.b.y = num(s, e); c.c.x = num(s, e); c.c.y = num(s, e); c.d.x = num(s, e); c.d.y = num(s, e); }
        else { P q; q.x = num(s, e); q.y = num(s, e); c = straight(p, q); }
        p = c.d; if (dist(c.a, c.d) > 1e-6 || (!c.line && dist(c.a, c.b) + dist(c.a, c.c) > 1e-6)) l.v.push_back(c);
    }
    if (open) o.push_back(l);
}

inline void dashes(const std::vector<Line> &in, const std::vector<double> &d0, double off0, std::vector<Line> &out) {
    std::vector<double> d = d0; if (d.size() & 1) d.insert(d.end(), d0.begin(), d0.end());
    double sum = 0; for (size_t i = 0; i < d.size(); i++) sum += d[i];
    for (size_t i = 0; i < in.size(); i++) {
        const Line &l = in[i]; if (l.v.empty()) { out.push_back(l); continue; }
        double off = std::fmod(off0, sum); if (off < 0) off += sum;
        size_t k = 0; while (off >= d[k]) { off -= d[k]; k = (k + 1) % d.size(); if (off <= 0 && d[k] > 0) break; }
        double left = d[k] - off; bool on = !(k & 1), first = on; size_t at0 = out.size(), guard = 0; Line cur; cur.closed = false; cur.dot = l.v[0].a;
        for (size_t j = 0; j < l.v.size(); j++) {
            const Cub &c = l.v[j]; const int N = 64; double len[N + 1]; len[0] = 0; P p = c.a;
            for (int z = 1; z <= N; z++) { P q = at(c, (double)z / N); len[z] = len[z - 1] + dist(p, q); p = q; }
            double pos = 0, t = 0;
            while (len[N] - pos > left && guard++ < 20000) {
                pos += left; int z = (int)(std::upper_bound(len, len + N + 1, pos) - len); z = std::min(std::max(z, 1), N);
                double u = (z - 1 + (pos - len[z - 1]) / std::max(1e-12, len[z] - len[z - 1])) / N;
                if (on) { if (u > t + 1e-9) cur.v.push_back(cut(c, t, u)); out.push_back(cur); cur.v.clear(); }
                cur.dot = at(c, u); on = !on; k = (k + 1) % d.size(); left = d[k]; t = u;
            }
            left -= len[N] - pos; if (on && t < 1 - 1e-9) cur.v.push_back(cut(c, t, 1));
        }
        if (on && !cur.v.empty()) {
            if (l.closed && first && out.size() > at0) { Line &f = out[at0]; f.v.insert(f.v.begin(), cur.v.begin(), cur.v.end()); } // (the last runs into the first)
            else { cur.closed = l.closed && first && out.size() == at0; out.push_back(cur); }
        }
    }
}
inline size_t missing(const std::vector<Line> &l, const std::string &o) { // how many places of the line are outside of o
    std::vector<Src> s; parse(o.data(), o.size(), 0, true, s, 0); std::vector<P> a, b; size_t r = 0;
    for (size_t i = 0; i < s.size(); i++) { int n = s[i].c.line ? 1 : 16; P p = s[i].c.a; for (int k = 1; k <= n; k++) { P q = at(s[i].c, (double)k / n); a.push_back(p); b.push_back(q); p = q; } }
    for (size_t i = 0; i < l.size(); i++) for (size_t j = 0; j < l[i].v.size(); j++) for (int k = 1; k < 8; k += 2) {
        P p = at(l[i].v[j], k / 8. + .0137); int w = 0; p.y += 1.37e-5;
        for (size_t z = 0; z < a.size(); z++) if ((a[z].y <= p.y) != (b[z].y <= p.y) && a[z].x + (p.y - a[z].y) / (b[z].y - a[z].y) * (b[z].x - a[z].x) > p.x) w += b[z].y > a[z].y ? 1 : -1;
        if (w != 1) r++;
    }
    return r;
}
inline std::string &result() { static std::string s; return s; }
} // namespace voff

// The shape of a stroke of width w along the path text d (cap 0 butt 1 round 2 square, join 0 miter
// 1 round 2 bevel; dash "4 2"). = its length, 0 = nothing.
inline int32_t vo_stroke(const char *d, int32_t len, double w, int32_t cap, int32_t join, double ml, const char *dash, int32_t dlen, double dof) {
    voff::Maker m; m.pen.r = w / 2; m.pen.cap = cap; m.pen.join = join; m.pen.ml = ml; std::vector<voff::Line> l, k; std::vector<double> v; double sum = 0;
    voff::result().clear(); if (w <= 0) return 0;
    voff::read(d, len, l);
    for (const char *s = dash, *e = dash + dlen; s < e;) { while (s < e && (*s == ' ' || *s == ',')) s++; if (s >= e) break; double x = vbool::num(s, e); if (x < 0) x = 0; v.push_back(x); sum += x; }
    if (sum > 1e-3) { voff::dashes(l, v, dof, k); l.swap(k); }
    // Pieces that lie on each other but for a hair can leave the outline open somewhere: the line
    // itself has to be inside, else again a hair wider.
    size_t best = 0; bool any = false;
    for (int go = 0; go < 6; go++) {
        m.o.clear(); m.pen.r = w / 2 + go * .0031 * (go & 1 ? 1 : -.4); if (m.pen.r <= 0) continue;
        for (size_t i = 0; i < l.size(); i++) m.line(l[i]);
        vb_shape(0, m.o.data(), (int32_t)m.o.size(), 0); vb_do(0, 0);
        size_t bad = voff::missing(l, vbool::st().out);
        if (!any || bad < best) { best = bad; any = true; voff::result() = vbool::st().out; }
        if (!best) break;
    }
    return (int32_t)voff::result().size();
}
inline void vo_text(char *dst) { memcpy(dst, voff::result().data(), voff::result().size()); }
#endif
