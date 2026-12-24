// vector_smooth.h - pixels as smooth outlines (PLANS/VECTOR-LAYERS.md, Tracing): the method of
// Peter Selinger's paper "Potrace: a polygon-based tracing algorithm" (2003), written from the
// paper's text and formulas alone. The steps:
//   1. the outline of the pixels, a loop of unit steps (vtrace::steps), specks left out
//   2. the polygon with the fewest sides whose sides are each a straight run of the loop, and
//      of those the one that lies closest to it
//   3. every corner of it moved, half a pixel at most, to where the best lines of its sides meet
//   4. a curve or a corner at each, by how sharp it is; curves in a row made one where that
//      stays within a tolerance (measured here, point by point, not the paper's test)
// vs_mask: dark against light. vs_colors: a picture cut down to n colours, a shape each, stacked
// (each lies on the lighter ones) or side by side. TOOLS/VECTOR-TRACE uses it, DEV/vector/unit.cpp tests it.
#ifndef DRAW_VECTOR_SMOOTH_H
#define DRAW_VECTOR_SMOOTH_H
#include <algorithm>
#include <cmath>
#include "vector_trace.h"

namespace vsmooth {
using vtrace::P;
struct V { double x, y; };
inline V operator+(V a, V b) { return {a.x + b.x, a.y + b.y}; }
inline V operator-(V a, V b) { return {a.x - b.x, a.y - b.y}; }
inline V operator*(V a, double k) { return {a.x * k, a.y * k}; }
inline double cross(V a, V b) { return a.x * b.y - a.y * b.x; }
inline double dot(V a, V b) { return a.x * b.x + a.y * b.y; }
inline double len(V a) { return std::sqrt(a.x * a.x + a.y * a.y); }

struct Options { double speck, round, tol; int touch; }; // touch: vtrace::steps
struct Item { uint32_t c; std::string d; int loops, nodes; };
struct State { Options o; std::vector<Item> items; };
inline State &state() { static State s = {{2, 1, .2, 0}, {}}; return s; }

struct Cubic { V a, b, c, d; };
inline V at(const Cubic &q, double t) {
    double s = 1 - t; return q.a * (s * s * s) + q.b * (3 * s * s * t) + q.c * (3 * s * t * t) + q.d * (t * t * t);
}

// ---- 2. the polygon ------------------------------------------------------------------------

// far[i]: the last k (counted on past n) for which the loop from i to k is straight: every point
// between any two of them lies within one pixel (across or down) of the line joining those two,
// and the run does not go all four ways.
inline void straight(const std::vector<P> &p, std::vector<int> &far_) {
    int n = (int)p.size(); far_.assign(n, 0);
    std::vector<int> f(n);
    for (int i = 0; i < n; i++) {
        // the directions still allowed: from lo round to hi (a cone narrower than half a turn)
        bool any = false; V lo = {0, 0}, hi = {0, 0}; int ways = 0, k = i + 1;
        for (; k < i + n; k++) {
            const P &a = p[(k - 1) % n], &b = p[k % n];
            ways |= b.x > a.x ? 1 : b.x < a.x ? 2 : b.y > a.y ? 4 : 8;
            if (ways == 15) break;
            V v = {(double)(b.x - p[i].x), (double)(b.y - p[i].y)};
            if (any && (cross(lo, v) < 0 || cross(hi, v) > 0)) break;
            if (std::fabs(v.x) <= 1 && std::fabs(v.y) <= 1) continue; // (its square holds the start: all ways)
            // the square one pixel round b, seen from the start: its two outermost corners
            V l = {0, 0}, h = {0, 0}; bool first = true;
            for (int s = 0; s < 4; s++) {
                V c = {v.x + (s & 1 ? 1 : -1), v.y + (s & 2 ? 1 : -1)};
                if (first) { l = h = c; first = false; continue; }
                if (cross(l, c) < 0) l = c;
                if (cross(h, c) > 0) h = c;
            }
            if (!any) { lo = l; hi = h; any = true; }
            else { if (cross(lo, l) > 0) lo = l; if (cross(hi, h) < 0) hi = h; }
            if (cross(lo, hi) < 0) { k++; break; }
        }
        f[i] = k - 1;
    }
    // a run is straight only if every run in it is: the nearest end of those that start later
    int m = f[n - 1] + n; for (int i = 0; i < n; i++) m = std::min(m, f[i] + n);
    std::vector<int> g(2 * n); for (int i = 0; i < 2 * n; i++) g[i] = f[i % n] + (i / n) * n;
    for (int i = 2 * n - 2; i >= 0; i--) g[i] = std::min(g[i], g[i + 1]);
    for (int i = 0; i < n; i++) far_[i] = std::max(g[i], i + 1);
}

struct Sums { std::vector<double> x, y, xx, xy, yy; };

// How far the loop's points i - j lie from the line between the two, times its length.
inline double off(const std::vector<P> &p, const Sums &s, int i, int j) {
    int n = (int)p.size(); double k = j - i + 1;
    auto t = [&](const std::vector<double> &v) { return j < n ? v[j + 1] - v[i] : v[n] - v[i] + v[j - n + 1]; };
    const P &a = p[i], &b = p[j % n]; double ox = (a.x + b.x) / 2., oy = (a.y + b.y) / 2., dx = b.x - a.x, dy = b.y - a.y;
    double X = t(s.x) / k, Y = t(s.y) / k, XX = t(s.xx) / k, XY = t(s.xy) / k, YY = t(s.yy) / k;
    double q = (XX - 2 * ox * X + ox * ox) * dy * dy - 2 * (XY - ox * Y - oy * X + ox * oy) * dx * dy + (YY - 2 * oy * Y + oy * oy) * dx * dx;
    return q > 0 ? std::sqrt(q) : 0;
}

// The best polygon that has point 0 as a corner: the places of its corners.
inline std::vector<int> polygon(const std::vector<P> &p) {
    int n = (int)p.size(); std::vector<int> far_; straight(p, far_);
    Sums s; for (auto v : {&s.x, &s.y, &s.xx, &s.xy, &s.yy}) v->assign(n + 1, 0);
    for (int i = 0; i < n; i++) { double x = p[i].x, y = p[i].y; s.x[i + 1] = s.x[i] + x; s.y[i + 1] = s.y[i] + y; s.xx[i + 1] = s.xx[i] + x * x; s.xy[i + 1] = s.xy[i] + x * y; s.yy[i + 1] = s.yy[i] + y * y; }
    // a side may go from i to j when the run one point longer at both ends is straight
    std::vector<int> reach(n); for (int i = 0; i < n; i++) { int b = i ? i - 1 : n - 1, r = far_[b] - (i ? 0 : n) - 1; reach[i] = std::max(i + 1, std::min(r, i + n - 3)); }
    std::vector<int> cnt(n + 1, 1 << 30), from(n + 1, 0); std::vector<double> pen(n + 1, 0); cnt[0] = 0;
    for (int i = 0; i < n; i++) for (int j = i + 1; j <= reach[i] && j <= n; j++) {
        if (cnt[i] + 1 > cnt[j]) continue;
        double q = pen[i] + off(p, s, i, j);
        if (cnt[i] + 1 < cnt[j] || q < pen[j]) { cnt[j] = cnt[i] + 1; pen[j] = q; from[j] = i; }
    }
    std::vector<int> r; for (int j = n; j > 0; j = from[j]) r.push_back(from[j]);
    std::reverse(r.begin(), r.end()); return r;
}

// ---- 3. its corners ------------------------------------------------------------------------

struct Quad { double a, b, c, d, e, f; }; // a x x + 2 b x y + c y y + 2 d x + 2 e y + f
inline double val(const Quad &q, double x, double y) { return q.a * x * x + 2 * q.b * x * y + q.c * y * y + 2 * q.d * x + 2 * q.e * y + q.f; }

// The squared distance to the line that fits the loop's points i - j best.
inline Quad side(const std::vector<P> &p, int i, int j) {
    int n = (int)p.size(); double k = j - i + 1, X = 0, Y = 0, XX = 0, XY = 0, YY = 0;
    for (int t = i; t <= j; t++) { double x = p[t % n].x, y = p[t % n].y; X += x; Y += y; }
    X /= k; Y /= k;
    for (int t = i; t <= j; t++) { double x = p[t % n].x - X, y = p[t % n].y - Y; XX += x * x; XY += x * y; YY += y * y; }
    double w = std::atan2(2 * XY, XX - YY) / 2, nx = -std::sin(w), ny = std::cos(w), m = -(nx * X + ny * Y);
    return {nx * nx, nx * ny, ny * ny, nx * m, ny * m, m * m};
}

inline V meet(const Quad &q, V m) { // the least of q in the pixel round m
    double dt = q.a * q.c - q.b * q.b;
    if (dt > 1e-9) {
        double x = (q.b * q.e - q.c * q.d) / dt, y = (q.b * q.d - q.a * q.e) / dt;
        if (std::fabs(x - m.x) <= .5 && std::fabs(y - m.y) <= .5) return {x, y};
    }
    V best = m; double least = val(q, m.x, m.y);
    auto look = [&](double x, double y) { double v = val(q, x, y); if (v < least - 1e-12) { least = v; best = {x, y}; } };
    for (int s = -1; s <= 1; s += 2) {
        double x = m.x + s * .5, y = m.y + s * .5;
        if (q.c > 1e-9) look(x, std::max(m.y - .5, std::min(m.y + .5, -(q.b * x + q.e) / q.c)));
        if (q.a > 1e-9) look(std::max(m.x - .5, std::min(m.x + .5, -(q.b * y + q.d) / q.a)), y);
        look(x, m.y - .5); look(x, m.y + .5);
    }
    return best;
}

// ---- 4. curves -----------------------------------------------------------------------------

struct Seg { bool corner; V a; Cubic q; }; // q.a - q.d: from the middle of the side before to the middle of the one after

// How far from the pieces a - b (curves in a row) one curve in their place lies; < 0: it cannot be one.
inline double joined(const std::vector<Seg> &s, int a, int b, double tol, Cubic &out) {
    int n = (int)s.size(); const Cubic &A = s[a % n].q, &B = s[b % n].q; V u = A.b - A.a, w = B.c - B.d, ch = B.d - A.a;
    double turn = cross(u, w * -1.), side0 = 0, all = 0;
    if (std::fabs(turn) < 1e-9 || len(ch) < 1e-9) return -1;
    for (int i = a; i <= b; i++) { // all bend the same way, less than half a turn in all
        V v = s[i % n].a - s[i % n].q.a, z = s[i % n].q.d - s[i % n].a; double c = cross(v, z);
        if (side0 == 0) side0 = c; else if (c * side0 < 0) return -1;
        all += std::fabs(std::atan2(c, dot(v, z)));
    }
    if (all > 3.1) return -1;
    double t = cross(ch, w) / cross(u, w), r = cross(ch, u) / cross(u, w); // where the end tangents meet
    if (t <= 0 || r >= 0) { if (!(t > 0 && r > 0)) return -1; }
    V O = A.a + u * t; V x = O - A.a, y = O - B.d; double T = std::fabs(cross(x, y)) / 2; if (T < 1e-9) return -1;
    // the same area under it: 3 / 10 (4 k - k k) T for handles k of the way to O
    double area = 0; V z = A.a;
    for (int i = a; i <= b; i++) { const Cubic &q = s[i % n].q; const V e[4] = {q.a - z, q.b - z, q.c - z, q.d - z};
        area += .15 * (2 * cross(e[0], e[1]) + cross(e[0], e[2]) + cross(e[1], e[2]) + cross(e[1], e[3]) + 2 * cross(e[2], e[3]) + cross(e[0], e[3]) / 3.); }
    double k = std::fabs(area) / (.3 * T); if (k > 4) return -1;
    k = 2 - std::sqrt(4 - k); if (k <= 0 || k > 1.2) return -1;
    out = {A.a, A.a + x * k, B.d + y * k, B.d};
    int m = 8 * (b - a + 1); std::vector<V> g(m + 1); for (int i = 0; i <= m; i++) g[i] = at(out, (double)i / m);
    double worst = 0; int from = 0;
    for (int i = a; i <= b; i++) for (int j = 1; j <= 8; j++) {
        V v = at(s[i % n].q, j / 8.); double least = 1e30; int g0 = from;
        for (int e = std::max(0, g0 - 2); e < m; e++) {
            V d = g[e + 1] - g[e], f = v - g[e]; double L = dot(d, d), h = L > 0 ? std::max(0., std::min(1., dot(f, d) / L)) : 0, q = len(f - d * h);
            if (q < least) { least = q; from = e; } else if (q > least + 2 * tol + 1) break;
        }
        worst = std::max(worst, least); if (worst > tol) return -1;
    }
    return worst;
}

inline void curves(std::vector<Seg> &s, double tol) { // curves in a row: as few as the tolerance lets
    int n = (int)s.size(), c0 = -1; if (tol <= 0 || n < 2) return;
    for (int i = 0; i < n; i++) if (s[i].corner) { c0 = i; break; }
    int start = c0 < 0 ? 0 : c0; // (all round without a corner: the loop's first point stays)
    std::vector<int> cnt(n + 1, 1 << 30), from(n + 1, 0); std::vector<double> pen(n + 1, 0); std::vector<Cubic> how(n + 1); cnt[0] = 0;
    std::rotate(s.begin(), s.begin() + start, s.end());
    for (int j = 1; j <= n; j++) {
        cnt[j] = cnt[j - 1] + 1; pen[j] = pen[j - 1]; from[j] = j - 1; how[j] = s[j - 1].q; if (s[j - 1].corner) continue;
        for (int i = j - 2; i >= 0 && j - i <= 40; i--) {
            if (s[i].corner) break;
            Cubic q; double e = joined(s, i, j - 1, tol, q); if (e < 0) { if (j - i > 6) break; continue; }
            if (cnt[i] + 1 < cnt[j] || (cnt[i] + 1 == cnt[j] && pen[i] + e < pen[j])) { cnt[j] = cnt[i] + 1; pen[j] = pen[i] + e; from[j] = i; how[j] = q; }
        }
    }
    std::vector<Seg> r; for (int j = n; j > 0; j = from[j]) { Seg g = s[from[j]]; g.q = how[j]; r.push_back(g); }
    std::reverse(r.begin(), r.end()); s.swap(r);
}

inline void num(std::string &d, V v) {
    char b[64]; const double x = std::floor(v.x * 1000 + .5) / 1000, y = std::floor(v.y * 1000 + .5) / 1000;
    if (!d.empty() && d.back() != 'M' && d.back() != 'L' && d.back() != 'C') d += ' ';
    snprintf(b, sizeof b, "%.6g %.6g", x == 0 ? 0 : x, y == 0 ? 0 : y); d += b;
}

// One loop as path text. = its nodes.
inline int loop(std::vector<P> p, const Options &o, std::string &d) {
    int n = (int)p.size(); if (n < 4) return 0;
    std::vector<int> c = polygon(p);
    if (c.size() > 2) { // point 0 had to be a corner: again from the polygon's sharpest
        int m = (int)c.size(), at0 = 0; double most = -1;
        for (int i = 1; i < m; i++) { const P &a = p[c[i - 1]], &b = p[c[i]], &e = p[c[(i + 1) % m]]; V u = {(double)b.x - a.x, (double)b.y - a.y}, w = {(double)e.x - b.x, (double)e.y - b.y};
            double k = std::fabs(std::atan2(cross(u, w), dot(u, w))) * std::min(len(u), len(w)); if (k > most) { most = k; at0 = c[i]; } }
        if (at0) { std::rotate(p.begin(), p.begin() + at0, p.end()); c = polygon(p); }
    }
    int m = (int)c.size(); if (m < 2) return 0;
    std::vector<Quad> q(m); for (int i = 0; i < m; i++) q[i] = side(p, c[i], i + 1 < m ? c[i + 1] : c[0] + n);
    std::vector<V> a(m);
    for (int i = 0; i < m; i++) { const Quad &u = q[(i + m - 1) % m], &w = q[i]; Quad t = {u.a + w.a, u.b + w.b, u.c + w.c, u.d + w.d, u.e + w.e, u.f + w.f}; a[i] = meet(t, {(double)p[c[i]].x, (double)p[c[i]].y}); }
    std::vector<Seg> s(m);
    for (int i = 0; i < m; i++) {
        V b0 = (a[(i + m - 1) % m] + a[i]) * .5, b1 = (a[i] + a[(i + 1) % m]) * .5, ch = b1 - b0; double L = len(ch), k = 4. / 3;
        // the curve must reach the pixel round the corner: how far along the sides its handles go
        if (L > 1e-9) { double h = std::fabs(cross(ch, a[i] - b0)) / L, e = (std::fabs(ch.x) + std::fabs(ch.y)) / L / 2; k = h > e ? (h - e) / h * 4 / 3 : 0; }
        s[i].corner = m < 3 || k > o.round; s[i].a = a[i]; k = std::max(.55, std::min(1., k));
        s[i].q = {b0, b0 + (a[i] - b0) * k, b1 + (a[i] - b1) * k, b1};
    }
    curves(s, o.tol); m = (int)s.size(); int nodes = 0;
    // sides between two corners need no middle point
    for (int i = 0; i < m; i++) {
        bool before = s[(i + m - 1) % m].corner;
        if (i == 0) { d += 'M'; num(d, s[0].corner && before ? s[0].a : s[0].q.a); nodes++; if (s[0].corner && before) continue; }
        if (s[i].corner) { d += 'L'; num(d, s[i].a); nodes++; }
        else {
            if (before && i) { d += 'L'; num(d, s[i].q.a); nodes++; }
            d += 'C'; num(d, s[i].q.b); num(d, s[i].q.c); num(d, s[i].q.d); nodes++;
            continue;
        }
    }
    d += 'Z'; return nodes;
}

// The pixels for which in(x, y) is true, as a shape of colour c (the last item).
template <class In> void shape(int w, int h, In in, uint32_t c, const Options &o) {
    std::vector<vtrace::Loop> l; vtrace::steps(w, h, in, o.touch, l);
    Item t = {c, "", 0, 0};
    for (auto &v : l) {
        double a = 0; int n = (int)v.size(); for (int i = 0; i < n; i++) a += (double)v[i].x * v[(i + 1) % n].y - (double)v[(i + 1) % n].x * v[i].y;
        if (std::fabs(a) / 2 <= o.speck) continue;
        int k = loop(v, o, t.d); if (k) { t.loops++; t.nodes += k; }
    }
    if (t.loops) state().items.push_back(t);
}

struct Lab { double L, a, b; };
inline Lab lab(uint32_t c) { // OKLab
    auto g = [](int v) { double s = v / 255.; return s <= .04045 ? s / 12.92 : std::pow((s + .055) / 1.055, 2.4); };
    double r = g(c >> 16 & 255), e = g(c >> 8 & 255), b = g(c & 255);
    double l = std::cbrt(.4122214708 * r + .5363325363 * e + .0514459929 * b), m = std::cbrt(.2119034982 * r + .6806995451 * e + .1073969566 * b), s = std::cbrt(.0883024619 * r + .2817188376 * e + .6299787005 * b);
    return {.2104542553 * l + .7936177850 * m - .0040720468 * s, 1.9779984951 * l - 2.4285922050 * m + .4505937099 * s, .0259040371 * l + .7827717662 * m - .8086757660 * s};
}
inline double gap(const Lab &a, const Lab &b) { double x = a.L - b.L, y = a.a - b.a, z = a.b - b.b; return x * x + y * y + z * z; }

// The picture's colours cut down to n: pal, and each pixel's place in it (-1 = half clear or more).
// Few colours stay as they are; else the box with the widest spread is halved until there are n, and
// the middles settle.
inline void reduce(const uint32_t *p, size_t N, int n, std::vector<uint32_t> &pal, std::vector<int> &no) {
    struct C { uint32_t c; int k, box; Lab v; };
    std::unordered_map<uint32_t, int> at; std::vector<C> cs; no.assign(N, -1); pal.clear();
    for (size_t i = 0; i < N; i++) { if (p[i] >> 24 < 128) continue; uint32_t c = p[i] | 0xFF000000u; auto r = at.insert({c, (int)cs.size()}); if (r.second) cs.push_back({c, 0, 0, lab(c)}); cs[r.first->second].k++; no[i] = r.first->second; }
    if ((int)cs.size() <= n) { for (auto &c : cs) pal.push_back(c.c); return; }
    std::vector<std::vector<int>> box(1); for (int i = 0; i < (int)cs.size(); i++) box[0].push_back(i);
    auto part = [&](const C &c, int k) { return k == 0 ? c.v.L : k == 1 ? c.v.a : c.v.b; };
    while ((int)box.size() < n) {
        int best = -1, axis = 0; double most = 0;
        for (int b = 0; b < (int)box.size(); b++) for (int k = 0; k < 3; k++) {
            double s = 0, q = 0, w = 0; for (int i : box[b]) { double v = part(cs[i], k); s += v * cs[i].k; q += v * v * cs[i].k; w += cs[i].k; }
            double e = q - s * s / w; if (box[b].size() > 1 && e > most) { most = e; best = b; axis = k; }
        }
        if (best < 0) break;
        double s = 0, w = 0; for (int i : box[best]) { s += part(cs[i], axis) * cs[i].k; w += cs[i].k; }
        std::vector<int> a, b; for (int i : box[best]) (part(cs[i], axis) <= s / w ? a : b).push_back(i);
        if (a.empty() || b.empty()) break;
        box[best] = a; box.push_back(b);
    }
    n = (int)box.size(); std::vector<Lab> mid(n);
    for (int b = 0; b < n; b++) for (int i : box[b]) cs[i].box = b;
    std::vector<double> rgb(n * 3), w(n);
    for (int t = 0; t < 8; t++) {
        std::vector<double> sum(n * 3, 0); std::fill(rgb.begin(), rgb.end(), 0); std::fill(w.begin(), w.end(), 0);
        for (auto &c : cs) { int b = c.box; w[b] += c.k; sum[b * 3] += c.v.L * c.k; sum[b * 3 + 1] += c.v.a * c.k; sum[b * 3 + 2] += c.v.b * c.k; for (int k = 0; k < 3; k++) rgb[b * 3 + k] += (double)(c.c >> (16 - k * 8) & 255) * c.k; }
        for (int b = 0; b < n; b++) if (w[b] > 0) mid[b] = {sum[b * 3] / w[b], sum[b * 3 + 1] / w[b], sum[b * 3 + 2] / w[b]};
        if (t == 7) break;
        for (auto &c : cs) { double least = 1e30; for (int b = 0; b < n; b++) { double g = w[b] > 0 ? gap(c.v, mid[b]) : 1e30; if (g < least) { least = g; c.box = b; } } }
    }
    std::vector<int> to(n, -1);
    for (int b = 0; b < n; b++) if (w[b] > 0) { to[b] = (int)pal.size(); uint32_t v = 0xFF; for (int k = 0; k < 3; k++) v = v << 8 | (uint32_t)(rgb[b * 3 + k] / w[b] + .5); pal.push_back(v); }
    for (size_t i = 0; i < N; i++) if (no[i] >= 0) no[i] = to[cs[no[i]].box];
}
} // namespace vsmooth

// speck: areas up to so many pixels go. round 0 (all corners) - 1.34 (all curves). tol: how far one
// curve may lie from those it takes the place of. touch: vtrace::steps.
inline void vs_options(double speck, double round, double tol, int32_t touch) { vsmooth::state().o = {speck, round, tol, touch}; }

// The pixels darker than light % (inv: lighter; clear ones are paper) as one shape in their mean colour:
// 1, 0 = nothing. Then vs_*.
inline int32_t vs_mask(uintptr_t src, int32_t w, int32_t h, double light, int32_t inv) {
    const uint32_t *p = (const uint32_t *)src; auto &S = vsmooth::state(); S.items.clear();
    std::vector<unsigned char> m((size_t)w * h); double s[3] = {0, 0, 0}, n = 0;
    for (size_t i = 0; i < m.size(); i++) {
        uint32_t c = p[i]; double a = (c >> 24) / 255., r = c >> 16 & 255, g = c >> 8 & 255, b = c & 255, y = (.299 * r + .587 * g + .114 * b) / 2.55;
        if (inv) m[i] = a >= .5 && y >= light; else m[i] = y * a + 100 * (1 - a) < light;
        if (m[i]) { s[0] += r * a; s[1] += g * a; s[2] += b * a; n += a; }
    }
    if (n <= 0) return 0;
    uint32_t c = 0xFF000000u | (uint32_t)(s[0] / n + .5) << 16 | (uint32_t)(s[1] / n + .5) << 8 | (uint32_t)(s[2] / n + .5);
    vsmooth::shape(w, h, [&](int x, int y) { return m[(size_t)y * w + x] != 0; }, c, S.o);
    return (int32_t)S.items.size();
}

// The light % that parts the picture best in dark and light: the most between the two (Otsu 1979).
inline int32_t vs_light(uintptr_t src, int32_t w, int32_t h) {
    const uint32_t *p = (const uint32_t *)src; double n[101] = {0}, all = 0, sum = 0, w0 = 0, s0 = 0, best = -1; int at = 50, to = 50;
    for (size_t i = 0; i < (size_t)w * h; i++) { uint32_t c = p[i]; if (c >> 24 < 128) continue; n[(int)((.299 * (c >> 16 & 255) + .587 * (c >> 8 & 255) + .114 * (c & 255)) / 2.55 + .001)]++; }
    for (int i = 0; i <= 100; i++) all += n[i], sum += i * n[i];
    for (int i = 0; i < 100; i++) {
        w0 += n[i]; s0 += i * n[i]; if (w0 <= 0 || w0 >= all) continue;
        double d = s0 / w0 - (sum - s0) / (all - w0), v = w0 * (all - w0) * d * d;
        if (v > best * (1 + 1e-9)) best = v, at = to = i; else if (v >= best * (1 - 1e-9)) to = i;
    }
    return (at + to) / 2 + 1;
}

// The picture in n colours, a shape each, the lightest first. stack 1: each covers the darker ones too,
// so nothing shows between them; 0: only its own pixels. = how many.
inline int32_t vs_colors(uintptr_t src, int32_t w, int32_t h, int32_t n, int32_t stack) {
    auto &S = vsmooth::state(); S.items.clear(); std::vector<uint32_t> pal; std::vector<int> no;
    vsmooth::reduce((const uint32_t *)src, (size_t)w * h, n < 1 ? 1 : n, pal, no);
    std::vector<int> by(pal.size()), rank(pal.size()); for (size_t i = 0; i < by.size(); i++) by[i] = (int)i;
    std::stable_sort(by.begin(), by.end(), [&](int a, int b) { return vsmooth::lab(pal[a]).L > vsmooth::lab(pal[b]).L; });
    for (size_t i = 0; i < by.size(); i++) rank[by[i]] = (int)i;
    for (auto &v : no) if (v >= 0) v = rank[v];
    for (int k = 0; k < (int)by.size(); k++) vsmooth::shape(w, h, [&](int x, int y) { int v = no[(size_t)y * w + x]; return stack ? v >= k : v == k; }, pal[by[k]], S.o);
    return (int32_t)S.items.size();
}
inline uint32_t vs_color(int32_t i) { return vsmooth::state().items[i].c; }
inline int32_t vs_nodes(int32_t i) { return vsmooth::state().items[i].nodes; }
inline int32_t vs_d(int32_t i) { return (int32_t)vsmooth::state().items[i].d.size(); } // its path text's length
inline void vs_text(int32_t i, char *dst) { const std::string &t = vsmooth::state().items[i].d; for (size_t k = 0; k < t.size(); k++) dst[k] = t[k]; }
#endif
