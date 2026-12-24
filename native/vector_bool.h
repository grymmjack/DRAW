// Shapes made of straight sides and cubic curves put together or cut (union, subtract, intersect,
// exclude), and lines cut by a shape: vector layers' booleans, Merge drawing's cuts, the vector
// Eraser, Outline Stroke. The curves themselves are cut (de Casteljau at the crossings), never
// turned into short straight pieces, and pieces of one curve that stay neighbours are one curve
// again: the result has the nodes it needs.
//   all sides cut into pieces that run one way in x and y -> cut where they meet -> ends that are
//   as good as one point made one -> pieces lying on each other made one -> for every piece: what
//   is on its left and right (how often each shape winds round there) -> the pieces with the
//   result on one side only, walked into outlines.
// In and out: path text (M L C Z), outer outlines clockwise, holes the other way. Header-only, no
// state but the last call's; DEV/vector/unit.cpp tests it. Used by DECLARE LIBRARY
// (TOOLS/VECTOR-BOOL).
#ifndef DRAW_VECTOR_BOOL_H
#define DRAW_VECTOR_BOOL_H
#include <stdint.h>
#include <algorithm>
#include <cmath>
#include <cstdio>
#include <cstring>
#include <map>
#include <string>
#include <vector>

namespace vbool {

struct P { double x, y; };
struct Cub { P a, b, c, d; bool line; };                 // from a to d
struct Src { Cub c; int shape, sub; };                   // a side as it came
struct Piece { Cub c; int src; double t0, t1; int a, b; int w[2]; bool keep; }; // w: + = shape 0 / 1's own way along it
struct Out { std::vector<Cub> v; bool closed; double area; };
const double PI = 3.14159265358979323846, EPS = .002;                                 // (pixels) nearer is the same place

inline double dist(P a, P b) { return std::hypot(a.x - b.x, a.y - b.y); }
inline P mix(P a, P b, double t) { P r = {a.x + (b.x - a.x) * t, a.y + (b.y - a.y) * t}; return r; }
inline P at(const Cub &c, double t) {
    if (c.line) return mix(c.a, c.d, t);
    double u = 1 - t, k = u * u * u, l = 3 * u * u * t, m = 3 * u * t * t, n = t * t * t;
    P r = {k * c.a.x + l * c.b.x + m * c.c.x + n * c.d.x, k * c.a.y + l * c.b.y + m * c.c.y + n * c.d.y}; return r;
}
inline P slope(const Cub &c, double t) {
    if (c.line) { P r = {c.d.x - c.a.x, c.d.y - c.a.y}; return r; }
    double u = 1 - t, k = 3 * u * u, l = 6 * u * t, m = 3 * t * t;
    P r = {k * (c.b.x - c.a.x) + l * (c.c.x - c.b.x) + m * (c.d.x - c.c.x), k * (c.b.y - c.a.y) + l * (c.c.y - c.b.y) + m * (c.d.y - c.c.y)}; return r;
}
inline Cub straight(P a, P d) { Cub c; c.a = a; c.d = d; c.b = mix(a, d, 1. / 3); c.c = mix(a, d, 2. / 3); c.line = true; return c; }
inline Cub cut(const Cub &c, double t0, double t1) { // its part from t0 to t1
    if (c.line) return straight(at(c, t0), at(c, t1));
    Cub r = c;
    if (t1 < 1) { P e = mix(r.a, r.b, t1), f = mix(r.b, r.c, t1), g = mix(r.c, r.d, t1), h = mix(e, f, t1), i = mix(f, g, t1); r.b = e; r.c = h; r.d = mix(h, i, t1); }
    if (t0 > 0) { double t = t1 > 0 ? t0 / t1 : 0; P e = mix(r.a, r.b, t), f = mix(r.b, r.c, t), g = mix(r.c, r.d, t), h = mix(e, f, t), i = mix(f, g, t); r.a = mix(h, i, t); r.b = i; r.c = g; }
    return r;
}
inline Cub turned(const Cub &c) { Cub r = c; r.a = c.d; r.b = c.c; r.c = c.b; r.d = c.a; return r; }
inline double bend(const Cub &c) { // how far from its chord
    if (c.line) return 0;
    double dx = c.d.x - c.a.x, dy = c.d.y - c.a.y, l = std::hypot(dx, dy);
    if (l < 1e-12) return std::max(dist(c.a, c.b), dist(c.a, c.c));
    return std::max(std::fabs((c.b.x - c.a.x) * dy - (c.b.y - c.a.y) * dx), std::fabs((c.c.x - c.a.x) * dy - (c.c.y - c.a.y) * dx)) / l;
}
struct Box { double x0, y0, x1, y1; };
inline Box box(const Cub &c) {
    Box b = {std::min(std::min(c.a.x, c.b.x), std::min(c.c.x, c.d.x)), std::min(std::min(c.a.y, c.b.y), std::min(c.c.y, c.d.y)), std::max(std::max(c.a.x, c.b.x), std::max(c.c.x, c.d.x)), std::max(std::max(c.a.y, c.b.y), std::max(c.c.y, c.d.y))};
    return b;
}
inline bool meet(const Box &a, const Box &b, double e) { return a.x0 <= b.x1 + e && b.x0 <= a.x1 + e && a.y0 <= b.y1 + e && b.y0 <= a.y1 + e; }

// ---------------------------------------------------------------- reading

inline double num(const char *&s, const char *e) {
    while (s < e && (*s == ' ' || *s == ',' || *s == '\n' || *s == '\r' || *s == '\t')) s++;
    double sign = 1, v = 0, f = .1; const char *b = s;
    if (s < e && (*s == '-' || *s == '+')) { if (*s == '-') sign = -1; s++; }
    while (s < e && *s >= '0' && *s <= '9') v = v * 10 + (*s++ - '0');
    if (s < e && *s == '.') { s++; while (s < e && *s >= '0' && *s <= '9') { v += (*s++ - '0') * f; f *= .1; } }
    if (s < e && (*s == 'e' || *s == 'E')) { s++; int k = (int)num(s, e); v *= std::pow(10., k); }
    if (s == b && s < e) s++;
    return sign * v;
}
inline void add(std::vector<Src> &o, const Cub &c, int shape, int sub) {
    if (dist(c.a, c.d) < 1e-9 && (c.line || (dist(c.a, c.b) < 1e-9 && dist(c.a, c.c) < 1e-9))) return;
    Src s; s.c = c; s.shape = shape; s.sub = sub; o.push_back(s);
}
// close: open parts get their last side (a shape); else they stay open (lines).
inline int parse(const char *s, size_t len, int shape, bool close, std::vector<Src> &o, std::vector<bool> *shut) {
    const char *e = s + len; char cmd = 0; P p = {0, 0}, q = p; int sub = -1; bool open = false;
    while (s < e) {
        if (*s == ' ' || *s == ',' || *s == '\n' || *s == '\r' || *s == '\t') { s++; continue; }
        if ((*s >= 'A' && *s <= 'Z') || (*s >= 'a' && *s <= 'z')) cmd = *s++;
        else if (!cmd) { s++; continue; }
        if (cmd == 'Z' || cmd == 'z') { if (open) { add(o, straight(p, q), shape, sub); p = q; if (shut) (*shut)[sub] = true; } open = false; cmd = 0; continue; }
        if (cmd == 'M') { if (open && close) add(o, straight(p, q), shape, sub); p.x = num(s, e); p.y = num(s, e); q = p; sub++; if (shut) shut->push_back(false); open = true; cmd = 'L'; }
        else if (cmd == 'L') { P n; n.x = num(s, e); n.y = num(s, e); add(o, straight(p, n), shape, sub); p = n; }
        else if (cmd == 'C') {
            Cub c; c.a = p; c.b.x = num(s, e); c.b.y = num(s, e); c.c.x = num(s, e); c.c.y = num(s, e); c.d.x = num(s, e); c.d.y = num(s, e); c.line = false;
            if (bend(c) < 1e-6) { double l = dist(c.a, c.d); if (l > 1e-9 && dist(c.a, c.b) <= l && dist(c.d, c.c) <= l && dist(c.a, c.c) <= l && dist(c.d, c.b) <= l) c = straight(c.a, c.d); }
            add(o, c, shape, sub); p = c.d;
        } else cmd = 0;
    }
    if (open && close) add(o, straight(p, q), shape, sub);
    return sub + 1;
}

// ---------------------------------------------------------------- where two pieces meet

inline void roots(double a, double b, double c, std::vector<double> &t) { // a t^2 + b t + c = 0 inside 0..1
    double r[2]; int n = 0;
    if (std::fabs(a) < 1e-12) { if (std::fabs(b) > 1e-12) r[n++] = -c / b; }
    else { double d = b * b - 4 * a * c; if (d >= 0) { d = std::sqrt(d); double q = -.5 * (b + (b < 0 ? -d : d)); r[n++] = q / a; if (std::fabs(q) > 1e-300) r[n++] = c / q; } }
    for (int i = 0; i < n; i++) if (r[i] > 1e-6 && r[i] < 1 - 1e-6) t.push_back(r[i]);
}
inline void oneway(const Cub &c, std::vector<double> &t) { // where it turns in x or y
    if (c.line) return;
    double ax = -c.a.x + 3 * c.b.x - 3 * c.c.x + c.d.x, bx = 2 * (c.a.x - 2 * c.b.x + c.c.x), cx = c.b.x - c.a.x;
    double ay = -c.a.y + 3 * c.b.y - 3 * c.c.y + c.d.y, by = 2 * (c.a.y - 2 * c.b.y + c.c.y), cy = c.b.y - c.a.y;
    roots(ax, bx, cx, t); roots(ay, by, cy, t);
}
struct Hit { double t, u; };
inline void cross(const Cub &a, double t0, double t1, const Cub &b, double u0, double u1, int deep, std::vector<Hit> &h) {
    if (h.size() > 60) return;
    Cub p = cut(a, t0, t1), q = cut(b, u0, u1);
    if (!meet(box(p), box(q), 1e-9)) return;
    double fa = bend(p), fb = bend(q);
    if (deep > 40 || (fa < 1e-3 && fb < 1e-3)) {
        double rx = p.d.x - p.a.x, ry = p.d.y - p.a.y, sx = q.d.x - q.a.x, sy = q.d.y - q.a.y, det = rx * sy - ry * sx;
        double lr = std::hypot(rx, ry), ls = std::hypot(sx, sy); if (std::fabs(det) < 1e-7 * lr * ls + 1e-15) return;
        double t = ((q.a.x - p.a.x) * sy - (q.a.y - p.a.y) * sx) / det, u = ((q.a.x - p.a.x) * ry - (q.a.y - p.a.y) * rx) / det;
        double et = lr > 0 ? EPS / lr : 0, eu = ls > 0 ? EPS / ls : 0;
        if (t < -et || t > 1 + et || u < -eu || u > 1 + eu) return;
        t = t0 + t * (t1 - t0); u = u0 + u * (u1 - u0);
        for (int k = 0; k < 6; k++) { // (nearer: Newton)
            P f = at(a, t), g = at(b, u), df = slope(a, t), dg = slope(b, u); double dx = g.x - f.x, dy = g.y - f.y, de = df.x * dg.y - df.y * dg.x;
            if (std::fabs(de) < 1e-12) break;
            double nt = t + (dx * dg.y - dy * dg.x) / de, nu = u + (dx * df.y - dy * df.x) / de;
            if (std::fabs(nt - t) > .1 || std::fabs(nu - u) > .1) break;
            t = nt; u = nu;
        }
        Hit z = {std::min(1., std::max(0., t)), std::min(1., std::max(0., u))};
        if (dist(at(a, z.t), at(b, z.u)) < EPS * 2) h.push_back(z);
        return;
    }
    double tm = (t0 + t1) / 2, um = (u0 + u1) / 2;
    if (fa >= fb) { cross(a, t0, tm, b, u0, u1, deep + 1, h); cross(a, tm, t1, b, u0, u1, deep + 1, h); }
    else { cross(a, t0, t1, b, u0, um, deep + 1, h); cross(a, t0, t1, b, um, u1, deep + 1, h); }
}
inline double nearest(const Cub &c, P p, double &t) { // the t of the one-way piece c nearest to p, and how far
    if (c.line) {
        double dx = c.d.x - c.a.x, dy = c.d.y - c.a.y, l = dx * dx + dy * dy; t = l > 0 ? ((p.x - c.a.x) * dx + (p.y - c.a.y) * dy) / l : 0;
    } else {
        double best = 1e300; t = 0;
        for (int i = 0; i <= 16; i++) { double d = dist(at(c, i / 16.), p); if (d < best) { best = d; t = i / 16.; } }
        for (double s = 1 / 32.; s > 1e-9; s *= .5) { double a = dist(at(c, std::max(0., t - s)), p), b = dist(at(c, std::min(1., t + s)), p); if (a < best && a <= b) { best = a; t = std::max(0., t - s); } else if (b < best) { best = b; t = std::min(1., t + s); } }
    }
    t = std::min(1., std::max(0., t)); return dist(at(c, t), p);
}

// ---------------------------------------------------------------- the pieces

struct Work {
    std::vector<Src> src; std::vector<Piece> pc; std::vector<P> pt; std::map<std::pair<int, int>, std::vector<int> > grid;
    int point(P p) {
        const double G = .05; int gx = (int)std::floor(p.x / G), gy = (int)std::floor(p.y / G), best = -1; double far_ = EPS * 1.5;
        for (int y = gy - 1; y <= gy + 1; y++) for (int x = gx - 1; x <= gx + 1; x++) {
            std::map<std::pair<int, int>, std::vector<int> >::iterator f = grid.find(std::make_pair(x, y)); if (f == grid.end()) continue;
            for (size_t i = 0; i < f->second.size(); i++) { double d = dist(pt[f->second[i]], p); if (d < far_) { far_ = d; best = f->second[i]; } }
        }
        if (best >= 0) return best;
        pt.push_back(p); grid[std::make_pair(gx, gy)].push_back((int)pt.size() - 1); return (int)pt.size() - 1;
    }
    static void ends(Cub &c, P a, P d) { // moved to begin at a and end at d
        if (c.line) { c = straight(a, d); return; }
        c.b.x += a.x - c.a.x; c.b.y += a.y - c.a.y; c.c.x += d.x - c.d.x; c.c.y += d.y - c.d.y; c.a = a; c.d = d;
    }
    // Every side cut where it turns and where it meets another. lines: shape 0 is only cut (its own crossings do not count).
    void split(bool lines) {
        struct M { Cub c; int src; double t0, t1; Box b; std::vector<double> t; }; std::vector<M> m;
        for (size_t i = 0; i < src.size(); i++) {
            std::vector<double> t(1, 0.); oneway(src[i].c, t); t.push_back(1); std::sort(t.begin(), t.end());
            for (size_t k = 1; k < t.size(); k++) if (t[k] - t[k - 1] > 1e-7) { M n; n.c = cut(src[i].c, t[k - 1], t[k]); n.src = (int)i; n.t0 = t[k - 1]; n.t1 = t[k]; n.b = box(n.c); m.push_back(n); }
        }
        std::vector<int> by(m.size()); for (size_t i = 0; i < m.size(); i++) by[i] = (int)i;
        std::sort(by.begin(), by.end(), [&](int a, int b) { return m[a].b.x0 < m[b].b.x0; });
        for (size_t i = 0; i < by.size(); i++) for (size_t k = i + 1; k < by.size(); k++) {
            M &a = m[by[i]], &b = m[by[k]]; if (b.b.x0 > a.b.x1 + EPS) break;
            if (!meet(a.b, b.b, EPS)) continue;
            if (lines && src[a.src].shape == 0 && src[b.src].shape == 0) continue;
            double t; // an end on the other
            P e[2] = {b.c.a, b.c.d}, f[2] = {a.c.a, a.c.d};
            for (int z = 0; z < 2; z++) { if (nearest(a.c, e[z], t) < EPS) a.t.push_back(t); if (nearest(b.c, f[z], t) < EPS) b.t.push_back(t); }
            std::vector<Hit> h; cross(a.c, 0, 1, b.c, 0, 1, 0, h);
            for (size_t z = 0; z < h.size(); z++) { a.t.push_back(h[z].t); b.t.push_back(h[z].u); }
        }
        for (size_t i = 0; i < src.size(); i++) { point(src[i].c.a); point(src[i].c.d); } // (the shapes' own nodes stay where they are)
        for (size_t i = 0; i < m.size(); i++) {
            M &a = m[i]; a.t.push_back(0); a.t.push_back(1); std::sort(a.t.begin(), a.t.end());
            double t0 = 0; int v0 = point(a.c.a);
            for (size_t k = 1; k < a.t.size(); k++) {
                P p = at(a.c, a.t[k]); int v = point(p); if (v == v0) continue;
                Piece q; q.c = cut(a.c, t0, a.t[k]); ends(q.c, pt[v0], pt[v]); q.src = a.src; q.t0 = a.t0 + t0 * (a.t1 - a.t0); q.t1 = a.t0 + a.t[k] * (a.t1 - a.t0);
                q.a = v0; q.b = v; q.w[0] = q.w[1] = 0; q.w[src[a.src].shape] = 1; q.keep = true; pc.push_back(q); t0 = a.t[k]; v0 = v;
            }
        }
    }
    // Pieces on each other: one, that counts for both.
    void same() {
        std::map<std::pair<int, int>, std::vector<int> > by; std::vector<Piece> o;
        for (size_t i = 0; i < pc.size(); i++) {
            std::pair<int, int> k(std::min(pc[i].a, pc[i].b), std::max(pc[i].a, pc[i].b)); std::vector<int> &l = by[k]; bool got = false;
            for (size_t j = 0; j < l.size() && !got; j++) {
                Piece &q = o[l[j]]; double t; if (nearest(q.c, at(pc[i].c, .5), t) > EPS * 3) continue;
                int d = q.a == pc[i].a ? 1 : -1; q.w[0] += d * pc[i].w[0]; q.w[1] += d * pc[i].w[1]; got = true;
            }
            if (!got) { l.push_back((int)o.size()); o.push_back(pc[i]); }
        }
        pc.swap(o);
    }
    // How often the shapes wind round p, by the pieces beyond it (along x, or along y).
    struct Row { double lo, hi; int i; };
    std::vector<Row> rows[2];
    void index() {
        for (int k = 0; k < 2; k++) {
            rows[k].clear();
            for (size_t i = 0; i < pc.size(); i++) { double a = k ? pc[i].c.a.x : pc[i].c.a.y, b = k ? pc[i].c.d.x : pc[i].c.d.y; if (a == b) continue; Row r = {std::min(a, b), std::max(a, b), (int)i}; rows[k].push_back(r); }
            std::sort(rows[k].begin(), rows[k].end(), [](const Row &a, const Row &b) { return a.lo < b.lo; });
        }
    }
    void winding(P p, bool down, int skip, int w[2]) {
        w[0] = w[1] = 0; double v = down ? p.x : p.y, u = down ? p.y : p.x;
        for (size_t i = 0; i < rows[down].size(); i++) {
            const Row &r = rows[down][i]; if (r.lo > v) break; if (r.hi <= v || r.i == skip) continue;
            const Cub &c = pc[r.i].c; double a = down ? c.a.x : c.a.y, b = down ? c.d.x : c.d.y, lo = 0, hi = 1, t; bool up = b > a;
            double c0 = down ? c.a.y : c.a.x, c1 = down ? c.d.y : c.d.x;
            if (std::max(c0, c1) < u - 1) continue;
            if (std::min(c0, c1) <= u + 1) {
                if (c.line) t = (v - a) / (b - a);
                else { for (int k = 0; k < 50; k++) { t = (lo + hi) / 2; P q = at(c, t); if (((down ? q.x : q.y) < v) == up) lo = t; else hi = t; } t = (lo + hi) / 2; }
                P q = at(c, t); if ((down ? q.y : q.x) <= u) continue;
            }
            int d = up ? 1 : -1; w[0] += d * pc[r.i].w[0]; w[1] += d * pc[r.i].w[1];
        }
    }
};

struct State { std::string d[2]; bool evenodd[2]; std::string out; int parts; };
inline State &st() { static State s; return s; }

inline bool in(const int w[2], int k) { return st().evenodd[k] ? (w[k] & 1) != 0 : w[k] != 0; }
inline bool wanted(int op, const int w[2]) {
    bool a = in(w, 0), b = in(w, 1);
    return op == 1 ? a || b : op == 2 ? a && !b : op == 3 ? a && b : op == 4 ? a != b : a;
}

// ---------------------------------------------------------------- the outlines

inline P away(const Piece &q, bool from_a, double r) { // where it is r from that end
    P o = from_a ? q.c.a : q.c.d; double lo = 0, hi = 1;
    if (q.c.line) { double t = r / dist(q.c.a, q.c.d); return at(q.c, from_a ? t : 1 - t); }
    for (int k = 0; k < 40; k++) { double t = (lo + hi) / 2; if (dist(at(q.c, from_a ? t : 1 - t), o) < r) lo = t; else hi = t; }
    return at(q.c, from_a ? lo : 1 - lo);
}
// Neighbours that are one curve or one line again; first: the place the outline begins at may move.
inline void rejoin(std::vector<Piece> &v, const std::vector<Src> &src, const std::vector<P> &pt, bool closed) {
    if (closed && v.size() > 2) for (size_t k = 0; k < v.size(); k++) { // (begin where nothing is to join)
        const Piece &p = v[(k + v.size() - 1) % v.size()], &q = v[k];
        if (p.src == q.src && std::fabs(p.t1 - q.t0) < 1e-9) continue;
        if (p.c.line && q.c.line) { double t; Cub z = straight(p.c.a, q.c.d); if (nearest(z, q.c.a, t) < EPS && t > 0 && t < 1) continue; }
        std::rotate(v.begin(), v.begin() + k, v.end()); break;
    }
    std::vector<Piece> o;
    for (size_t i = 0; i < v.size(); i++) {
        Piece q = v[i];
        if (!o.empty()) {
            Piece &p = o.back(); double t;
            if (!q.c.line && p.src == q.src && std::fabs(p.t1 - q.t0) < 1e-9 && (o.size() > 1 || p.a != q.b)) {
                p.c = p.t0 <= q.t1 ? cut(src[p.src].c, p.t0, q.t1) : turned(cut(src[p.src].c, q.t1, p.t0));
                Work::ends(p.c, pt[p.a], pt[q.b]); p.t1 = q.t1; p.b = q.b; continue;
            }
            if (q.c.line && p.c.line && p.a != q.b) { Cub z = straight(p.c.a, q.c.d); if (nearest(z, q.c.a, t) < EPS && t > 0 && t < 1) { p.c = z; p.b = q.b; p.t1 = q.t1; continue; } }
        }
        o.push_back(q);
    }
    v.swap(o);
}
inline Piece reversed(const Piece &q) { Piece r = q; r.c = turned(q.c); std::swap(r.t0, r.t1); std::swap(r.a, r.b); return r; }

inline void walk(Work &w, std::vector<Piece> &e, std::vector<Out> &out) { // e: the kept pieces, the result on their right
    std::vector<std::vector<int> > from(w.pt.size()), to(w.pt.size()); std::vector<char> used(e.size(), 0);
    for (size_t i = 0; i < e.size(); i++) { from[e[i].a].push_back((int)i); to[e[i].b].push_back((int)i); }
    for (size_t i = 0; i < e.size(); i++) {
        if (used[i]) continue;
        std::vector<Piece> v; int k = (int)i, start = e[i].a; bool closed = false;
        while (true) {
            used[k] = 1; v.push_back(e[k]); int at_ = e[k].b, next = -1;
            if (at_ == start) { // back again - unless it goes on here before the first piece
                closed = true;
            }
            std::vector<int> &f = from[at_]; double r = .4 * dist(e[k].c.a, e[k].c.d), best = 10;
            for (size_t j = 0; j < f.size(); j++) if (!used[f[j]] || f[j] == (int)i) r = std::min(r, .4 * dist(e[f[j]].c.a, e[f[j]].c.d));
            P b = away(e[k], false, r); double ab = std::atan2(b.y - w.pt[at_].y, b.x - w.pt[at_].x);
            for (size_t j = 0; j < f.size(); j++) {
                if (used[f[j]] && f[j] != (int)i) continue;
                P q = away(e[f[j]], true, r); double g = ab - std::atan2(q.y - w.pt[at_].y, q.x - w.pt[at_].x);
                g = std::fmod(g + 4 * PI, 2 * PI); if (g <= 1e-9) g += 2 * PI;
                if (next < 0 || g < best) { best = g; next = f[j]; }
            }
            if (next == (int)i) { closed = true; break; }
            if (next < 0 && !closed) { // a hair is missing (shapes that nearly touch along a way): over to where the outline goes on
                double far_ = .5; if (dist(w.pt[at_], w.pt[start]) < far_) { far_ = dist(w.pt[at_], w.pt[start]); next = -2; }
                for (size_t j = 0; j < e.size(); j++) if (!used[j] && from[e[j].a].size() > to[e[j].a].size()) { double x = dist(w.pt[at_], w.pt[e[j].a]); if (x < far_) { far_ = x; next = (int)j; } }
                if (next == -2) { closed = true; Piece q = e[k]; q.a = at_; q.b = start; q.c = straight(w.pt[at_], w.pt[start]); v.push_back(q); break; }
                if (next >= 0) { Piece q = e[k]; q.a = at_; q.b = e[next].a; q.c = straight(w.pt[at_], w.pt[q.b]); v.push_back(q); k = next; continue; }
            }
            if (next < 0) break;
            closed = false; k = next;
        }
        if (!closed && dist(v.front().c.a, v.back().c.d) > 1) continue; // (a stray piece)
        rejoin(v, w.src, w.pt, true);
        Out o; o.closed = true; o.area = 0;
        for (size_t j = 0; j < v.size(); j++) { o.v.push_back(v[j].c); P p = v[j].c.a; for (int z = 1; z <= 8; z++) { P q = at(v[j].c, z / 8.); o.area += p.x * q.y - q.x * p.y; p = q; } }
        if (std::fabs(o.area) > .004) out.push_back(o); // (thinner than a hair: nothing)
    }
}

inline void number(std::string &o, double v) { char b[40]; snprintf(b, sizeof b, "%.4f", v); size_t n = strlen(b); while (n && b[n - 1] == '0') n--; if (n && b[n - 1] == '.') n--; b[n] = 0; o += !strcmp(b, "-0") ? "0" : b; }
inline void pair(std::string &o, P p) { number(o, p.x); o += ' '; number(o, p.y); }
inline void text(std::string &o, const Out &u) {
    if (u.v.empty()) return;
    o += 'M'; pair(o, u.v[0].a); size_t n = u.v.size(); if (u.closed && n > 1 && u.v[n - 1].line) n--;
    for (size_t i = 0; i < n; i++) {
        const Cub &c = u.v[i];
        if (c.line) { o += 'L'; pair(o, c.d); } else { o += 'C'; pair(o, c.b); o += ' '; pair(o, c.c); o += ' '; pair(o, c.d); }
    }
    if (u.closed) o += 'Z';
}
inline bool within(const Out &u, P p) {
    bool r = false;
    for (size_t i = 0; i < u.v.size(); i++) { P a = u.v[i].a; for (int k = 1; k <= 24; k++) { P b = at(u.v[i], k / 24.); if ((a.y > p.y) != (b.y > p.y) && p.x < a.x + (p.y - a.y) / (b.y - a.y) * (b.x - a.x)) r = !r; a = b; } }
    return r;
}

// ops 1 union, 2 a without b, 3 both, 4 one of them, 0 a alone (tidied: no crossings).
inline void shapes(int op, bool apart) {
    State &s = st(); Work w; parse(s.d[0].data(), s.d[0].size(), 0, true, w.src, 0); if (op) parse(s.d[1].data(), s.d[1].size(), 1, true, w.src, 0);
    w.split(false); w.same(); w.index(); std::vector<Piece> e; std::vector<Out> out;
    for (size_t i = 0; i < w.pc.size(); i++) {
        const Piece &q = w.pc[i]; if (!q.w[0] && !q.w[1]) continue;
        bool flat = std::fabs(q.c.d.x - q.c.a.x) > std::fabs(q.c.d.y - q.c.a.y); int beyond[2], before[2], d = (flat ? q.c.d.x > q.c.a.x : q.c.d.y > q.c.a.y) ? 1 : -1, say[3];
        for (int z = 0; z < 3; z++) { // (asked at two places, at a third when they do not agree: a ray may graze an end)
            P m = at(q.c, z == 0 ? .5 : z == 1 ? .3719 : .6883);
            w.winding(m, flat, (int)i, beyond); // the side with the greater x (or y); on its other side the piece itself counts too
            before[0] = beyond[0] + d * q.w[0]; before[1] = beyond[1] + d * q.w[1]; say[z] = wanted(op, beyond) * 2 + wanted(op, before);
            if (z == 1 && say[0] == say[1]) break;
            if (z == 2) say[0] = say[2] == say[1] || say[0] == 0 || say[0] == 3 ? say[2] : say[0];
        }
        bool hi = say[0] & 2, lo = say[0] & 1; if (hi == lo) continue;
        // going to greater y the greater x is on the left; going to greater x the greater y is on the right
        bool right = flat ? (d > 0) == hi : (d > 0) != hi;
        e.push_back(right ? q : reversed(q));
    }
    walk(w, e, out);
    std::vector<int> par(out.size(), -1); // a hole belongs to the smallest outline round it
    for (size_t i = 0; i < out.size(); i++) if (out[i].area < 0) for (size_t k = 0; k < out.size(); k++)
        if (out[k].area > 0 && out[k].area > -out[i].area && (par[i] < 0 || out[k].area < out[par[i]].area)) {
            P p = at(out[i].v[0], .5); if (within(out[k], p)) par[i] = (int)k;
        }
    for (size_t i = 0; i < out.size(); i++) if (out[i].area > 0) {
        if (apart && s.parts) s.out += '\n';
        text(s.out, out[i]); s.parts++;
        for (size_t k = 0; k < out.size(); k++) if (par[k] == (int)i) text(s.out, out[k]);
    }
}
// The lines of a that run inside b (keep) / outside it.
inline void lines(bool keep) {
    State &s = st(); Work w; std::vector<bool> shut; parse(s.d[0].data(), s.d[0].size(), 0, false, w.src, &shut); parse(s.d[1].data(), s.d[1].size(), 1, true, w.src, 0);
    w.split(true); std::vector<Piece> a; Work b; // (the winding only by b's pieces)
    b.pt = w.pt;
    for (size_t i = 0; i < w.pc.size(); i++) if (w.src[w.pc[i].src].shape) b.pc.push_back(w.pc[i]); else a.push_back(w.pc[i]);
    b.same(); b.index();
    std::vector<Piece> run; int sub = -1; size_t first = 0; std::vector<std::vector<Piece> > runs;
    for (size_t i = 0; i <= a.size(); i++) {
        bool on = false; int now = i < a.size() ? w.src[a[i].src].sub : -2;
        if (i < a.size()) {
            const Piece &q = a[i]; P m = at(q.c, .5); int k[2]; double t; b.winding(m, false, -1, k); on = in(k, 1);
            for (size_t z = 0; z < b.pc.size() && !on; z++) if (meet(box(b.pc[z].c), box(q.c), EPS) && nearest(b.pc[z].c, m, t) < EPS * 2) { on = true; break; } // (along the edge: inside)
            on = on == keep;
        }
        if (!run.empty() && (!on || now != sub || run.back().b != a[i].a)) { runs.push_back(run); run.clear(); }
        if (now != sub) { // a closed line's last run goes on in its first
            if (sub >= 0 && shut[sub] && runs.size() > first + 1 && runs.back().back().b == runs[first].front().a) { runs[first].insert(runs[first].begin(), runs.back().begin(), runs.back().end()); runs.pop_back(); }
            first = runs.size(); sub = now;
        }
        if (on) run.push_back(a[i]);
    }
    for (size_t i = 0; i < runs.size(); i++) {
        std::vector<Piece> &v = runs[i]; bool closed = v.size() > 1 && v.front().a == v.back().b && shut[w.src[v[0].src].sub];
        rejoin(v, w.src, w.pt, closed); Out o; o.closed = closed; o.area = 0; for (size_t k = 0; k < v.size(); k++) o.v.push_back(v[k].c);
        text(s.out, o); s.parts++;
    }
}

} // namespace vbool

// Shape 0 / 1 as path text; evenodd: how it is filled.
inline void vb_shape(int32_t which, const char *d, int32_t len, int32_t evenodd) { vbool::st().d[which & 1].assign(d, len); vbool::st().evenodd[which & 1] = evenodd != 0; }
// 0 = shape 0 tidied, 1 union, 2 shape 0 without 1, 3 intersect, 4 exclude; 5 / 6 = the lines of
// 0 inside / outside of 1. apart: each separate area on a line of its own. = the result's length.
inline int32_t vb_do(int32_t op, int32_t apart) {
    vbool::State &s = vbool::st(); s.out.clear(); s.parts = 0;
    if (op >= 5) vbool::lines(op == 5); else vbool::shapes(op, apart != 0);
    return (int32_t)s.out.size();
}
inline void vb_text(char *dst) { memcpy(dst, vbool::st().out.data(), vbool::st().out.size()); }
#endif
