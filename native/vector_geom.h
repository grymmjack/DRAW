// vector_geom.h - DRAW's vector geometry, the native part (PLANS/VECTOR-LAYERS.md):
// a scanline rasterizer for vector layers. TOOLS/VECTOR-RASTER.BM (VECR_) feeds it.
//
// Why not QB64-PE's own SVG loader (nanosvg) for everything: it is always anti-aliased,
// and it draws neither a gradient's spread, nor a radial's focus, nor a conical one.
//
// Paths come as text: M x y, L x y, C x1 y1 x2 y2 x y, Z - absolute, as VEC_d$ writes
// them. Pictures are QB64's 32 bit ones: 0xAARRGGBB, not premultiplied.
//
// Two ways to draw:
//   aa = 1  coverage: 16 rows a pixel, exact across.
//   aa = 0  Pixel-Perfect: a pixel is in or out, by its centre. A fill takes the pixels
//           whose centre it touches (its edge too). A stroke 1 px wide or thinner is a
//           line one pixel wide with no corner pixels too many; a wider one covers as
//           many pixels as it is wide.
// No other header of DRAW is needed; DEV/vector/unit.cpp tests it by itself.
#ifndef DRAW_VECTOR_GEOM_H
#define DRAW_VECTOR_GEOM_H

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <cstdlib>
#include <cstring>
#include <vector>

#pragma GCC push_options
#pragma GCC optimize("O3")

namespace vgeom {

struct Pt { double x, y; };
struct Sub { std::vector<Pt> p; bool closed; std::vector<char> line; }; // line[i]: p[i-1]..p[i] is a straight side (not a piece of a curve)
struct Edge { double x0, y0, x1, y1; int dir; };
typedef std::vector<Sub> Path;

// ---------------------------------------------------------------- paths as text

inline double num(const char *&s, const char *e) {
    while (s < e && (*s == ' ' || *s == ',' || *s == '\n' || *s == '\r' || *s == '\t')) s++;
    double sign = 1, v = 0, f = .1;
    const char *b = s;
    if (s < e && (*s == '-' || *s == '+')) { if (*s == '-') sign = -1; s++; }
    while (s < e && *s >= '0' && *s <= '9') v = v * 10 + (*s++ - '0');
    if (s < e && *s == '.') { s++; while (s < e && *s >= '0' && *s <= '9') { v += (*s++ - '0') * f; f *= .1; } }
    if (s == b && s < e) s++; // (nothing readable: go on)
    return sign * v;
}

inline void put(Sub &s, double x, double y, bool line) {
    if (!s.p.empty() && std::fabs(s.p.back().x - x) < 1e-7 && std::fabs(s.p.back().y - y) < 1e-7) return;
    Pt q = {x, y}; s.p.push_back(q); s.line.push_back(line);
}

// A curve as straight pieces no further than tol from it.
inline void curve(Sub &s, double x0, double y0, double x1, double y1, double x2, double y2, double x3, double y3, double tol) {
    double ax = x0 - 2 * x1 + x2, ay = y0 - 2 * y1 + y2, bx = x1 - 2 * x2 + x3, by = y1 - 2 * y2 + y3;
    double m = std::sqrt(std::max(ax * ax + ay * ay, bx * bx + by * by));
    int n = (int)std::ceil(std::sqrt(m * .75 / tol));
    n = std::max(1, std::min(n, 1000));
    for (int i = 1; i <= n; i++) {
        double t = (double)i / n, u = 1 - t, a = u * u * u, b = 3 * u * u * t, c = 3 * u * t * t, d = t * t * t;
        put(s, i == n ? x3 : a * x0 + b * x1 + c * x2 + d * x3, i == n ? y3 : a * y0 + b * y1 + c * y2 + d * y3, false);
    }
}

inline void parse(const char *s, size_t len, double tol, Path &out) {
    const char *e = s + len;
    double x = 0, y = 0;
    out.clear();
    while (s < e) {
        char c = *s++;
        if (c == 'M') {
            x = num(s, e); y = num(s, e);
            out.push_back(Sub()); out.back().closed = false; put(out.back(), x, y, true);
        } else if (out.empty()) {
            continue;
        } else if (c == 'L') {
            x = num(s, e); y = num(s, e); put(out.back(), x, y, true);
        } else if (c == 'C') {
            double a = num(s, e), b = num(s, e), c2 = num(s, e), d = num(s, e), u = num(s, e), v = num(s, e);
            curve(out.back(), x, y, a, b, c2, d, u, v, tol); x = u; y = v;
        } else if (c == 'Z') {
            Sub &q = out.back(); q.closed = true;
            if (q.p.size() > 1 && std::fabs(q.p.back().x - q.p[0].x) < 1e-6 && std::fabs(q.p.back().y - q.p[0].y) < 1e-6) {
                q.line[0] = q.line.back(); q.p.pop_back(); q.line.pop_back();
            }
            x = q.p[0].x; y = q.p[0].y;
        }
    }
}

// ---------------------------------------------------------------- the canvas

struct Paint {
    int kind; // 0 none, 1 flat, 2 gradient, 3 a tile
    uint32_t col;
    int shape, spread; // 1 linear, 2 radial, 3 conical; 0 pad, 1 reflect, 2 repeat
    double x1, y1, x2, y2, fx, fy, m[6]; // m: from the picture to the gradient
    std::vector<uint32_t> lut; // a gradient's colours; a tile's pixels, tw x th (m: from the picture to them)
    int tw, th, soft; // soft: a tile's pixels mixed where the picture's pixel lies over several
    std::vector<float> thr, mu; // a gradient's dither: thresholds of dw x dh pixels; how far lut[i] is from ma[i] to mb[i]
    std::vector<uint32_t> ma, mb;
    int dw, dh; double dk; // dk: how much of it shows
};

struct State {
    int w, h, aa;
    std::vector<std::vector<uint32_t> > layer; // groups being drawn; [0] = the picture
    std::vector<float> cov;                    // this shape's coverage, 0..1
    int bx0, by0, bx1, by1;                    // where cov is not empty
    Paint paint, mask;                         // mask: a transparency (its alphas)
    Path path;
    int side, rule;                            // the next stroke: 1 outside the path, 2 inside it (by this fill rule), 0 on it
    State() : w(0), h(0), aa(1), bx0(0), by0(0), bx1(-1), by1(-1), side(0), rule(0) { paint.kind = 0; mask.kind = 0; paint.soft = 0; }
};
inline State &st() { static State s; return s; }

inline double spread(double t, int how) {
    if (how == 1) { t = t - 2 * std::floor(t / 2); return t > 1 ? 2 - t : t; }
    if (how == 2) return t - std::floor(t);
    return t < 0 ? 0 : t > 1 ? 1 : t;
}

// Where (x, y) is on the gradient (VEC_grad_t# says the same).
inline double grad_t(const Paint &p, double x, double y) {
    const double PI = 3.14159265358979323846;
    double u = p.m[0] * x + p.m[2] * y + p.m[4], v = p.m[1] * x + p.m[3] * y + p.m[5];
    if (p.shape == 2) {
        double r = p.x2;
        if (r <= 0) return 1;
        double fx = p.fx - p.x1, fy = p.fy - p.y1, l = std::sqrt(fx * fx + fy * fy);
        if (l < 1e-6) return std::sqrt((u - p.x1) * (u - p.x1) + (v - p.y1) * (v - p.y1)) / r;
        if (l > r * .99) { fx *= r * .99 / l; fy *= r * .99 / l; }
        double dx = u - p.x1 - fx, dy = v - p.y1 - fy, a = dx * dx + dy * dy;
        if (a < 1e-12) return 0;
        double b = fx * dx + fy * dy, c = fx * fx + fy * fy - r * r;
        return a / (std::sqrt(b * b - a * c) - b);
    }
    double dx = p.x2 - p.x1, dy = p.y2 - p.y1;
    if (p.shape == 3) {
        double a = (std::atan2(v - p.y1, u - p.x1) - std::atan2(dy, dx)) / (2 * PI);
        return a - std::floor(a);
    }
    double l = dx * dx + dy * dy;
    return l < 1e-12 ? 1 : ((u - p.x1) * dx + (v - p.y1) * dy) / l;
}

// The mean of n colours, each as much as it covers.
struct Mix {
    double a, c[3]; int n;
    Mix() : a(0), n(0) { c[0] = c[1] = c[2] = 0; }
    void add(uint32_t s) { double k = s >> 24; n++; a += k; for (int i = 0; i < 3; i++) c[i] += ((s >> (i * 8)) & 255) * k; }
    uint32_t get() const {
        if (a <= 0) return 0;
        uint32_t r = (uint32_t)(int)(a / n + .5) << 24;
        for (int i = 0; i < 3; i++) r |= (uint32_t)(int)(c[i] / a + .5) << (i * 8);
        return r >> 24 ? r : 0;
    }
};
inline uint32_t tile_at(const Paint &p, double x, double y) {
    double u = p.m[0] * x + p.m[2] * y + p.m[4] + 1e-6, v = p.m[1] * x + p.m[3] * y + p.m[5] + 1e-6;
    int a = (int)std::floor(u - std::floor(u / p.tw) * p.tw), b = (int)std::floor(v - std::floor(v / p.th) * p.th);
    return p.lut[(size_t)std::max(0, std::min(p.th - 1, b)) * p.tw + std::max(0, std::min(p.tw - 1, a))];
}
inline uint32_t paint_at(const Paint &p, int x, int y) {
    if (p.lut.empty()) return p.col;
    if (p.kind == 3 && p.soft) {
        Mix m;
        for (int j = 0; j < 4; j++) for (int i = 0; i < 4; i++) m.add(tile_at(p, x + (i + .5) / 4, y + (j + .5) / 4));
        return m.get();
    }
    if (p.kind == 3) { // (a pixel's middle a hair further, so one on a tile pixel's edge is always the same one's)
        return tile_at(p, x + .5, y + .5);
    }
    if (p.kind != 2) return p.col;
    double t = spread(grad_t(p, x + .5, y + .5), p.spread);
    int n = (int)p.lut.size(), i = (int)(t * (n - 1) + .5);
    i = i < 0 ? 0 : i >= n ? n - 1 : i;
    if (p.thr.empty() || (int)p.mu.size() != n) return p.lut[i];
    uint32_t c = p.mu[i] < p.thr[(size_t)(y % p.dh) * p.dw + x % p.dw] ? p.ma[i] : p.mb[i], s = p.lut[i], r = 0;
    if (p.mu[i] <= 0) c = p.ma[i];
    if (p.dk >= 1) return c;
    for (int sh = 0; sh < 32; sh += 8) { double a = (s >> sh) & 255, b = (c >> sh) & 255; r |= (uint32_t)(int)(a + (b - a) * p.dk + .5) << sh; }
    return r;
}

inline void over(uint32_t &d, uint32_t s, double k) {
    double sa = (s >> 24) / 255. * k;
    if (sa <= 0) return;
    if (sa > .9999) { d = s | 0xFF000000u; return; }
    double da = (d >> 24) / 255., oa = sa + da * (1 - sa);
    uint32_t r = 0;
    for (int sh = 0; sh < 24; sh += 8) {
        double c = (((s >> sh) & 255) * sa + ((d >> sh) & 255) * da * (1 - sa)) / oa;
        r |= (uint32_t)(int)(c + .5) << sh;
    }
    d = r | ((uint32_t)(int)(oa * 255 + .5) << 24);
}

inline void cov_clear() {
    State &g = st();
    for (int y = g.by0; y <= g.by1; y++) std::fill(g.cov.begin() + (size_t)y * g.w + g.bx0, g.cov.begin() + (size_t)y * g.w + g.bx1 + 1, 0.f);
    g.bx0 = g.w; g.by0 = g.h; g.bx1 = -1; g.by1 = -1;
}
inline void cov_box(int x0, int y0, int x1, int y1) {
    State &g = st();
    if (x0 < g.bx0) g.bx0 = x0;
    if (y0 < g.by0) g.by0 = y0;
    if (x1 > g.bx1) g.bx1 = x1;
    if (y1 > g.by1) g.by1 = y1;
}
inline void cov_set(int x, int y) {
    State &g = st();
    if (x < 0 || y < 0 || x >= g.w || y >= g.h) return;
    g.cov[(size_t)y * g.w + x] = 1; cov_box(x, y, x, y);
}

// The shape's coverage painted onto the picture (or the group being drawn).
inline void lay(const Paint &p, double op) {
    State &g = st();
    if (p.kind == 0) return;
    std::vector<uint32_t> &d = g.layer.back();
    for (int y = g.by0; y <= g.by1; y++)
        for (int x = g.bx0; x <= g.bx1; x++) {
            float c = g.cov[(size_t)y * g.w + x];
            if (c <= 0) continue;
            double k = std::min(1.f, c) * op;
            if (g.mask.kind == 2) k *= (paint_at(g.mask, x, y) >> 24) / 255.;
            over(d[(size_t)y * g.w + x], paint_at(p, x, y), k);
        }
}

// ---------------------------------------------------------------- filling

inline void edge(std::vector<Edge> &v, Pt a, Pt b) {
    if (a.y == b.y) return;
    Edge e;
    if (a.y < b.y) { e.x0 = a.x; e.y0 = a.y; e.x1 = b.x; e.y1 = b.y; e.dir = 1; }
    else { e.x0 = b.x; e.y0 = b.y; e.x1 = a.x; e.y1 = a.y; e.dir = -1; }
    v.push_back(e);
}
inline bool by_top(const Edge &a, const Edge &b) { return a.y0 < b.y0; }

struct Cross { double x; int dir; };
inline bool by_x(const Cross &a, const Cross &b) { return a.x < b.x; }

// The insides of the edges into the coverage. grow: how a Pixel-Perfect row treats a centre
// that is right on an edge: TRUE takes it (fills), FALSE takes the left / top one (strokes:
// a width of 2 is 2 pixels).
inline void scan(std::vector<Edge> &ed, bool evenodd, bool grow) {
    State &g = st();
    const double EPS = .002;
    if (ed.empty()) return;
    std::sort(ed.begin(), ed.end(), by_top);
    double top = ed[0].y0, bot = top;
    for (size_t i = 0; i < ed.size(); i++) bot = std::max(bot, ed[i].y1);
    int y0 = std::max(0, (int)std::floor(top - 1)), y1 = std::min(g.h - 1, (int)std::ceil(bot + 1));
    int rows = g.aa ? 16 : grow ? 2 : 1;
    std::vector<size_t> act;
    std::vector<Cross> cr;
    size_t nxt = 0;
    for (int y = y0; y <= y1; y++) {
        while (nxt < ed.size() && ed[nxt].y0 < y + 1.01) act.push_back(nxt++);
        size_t k = 0;
        for (size_t i = 0; i < act.size(); i++) if (ed[act[i]].y1 > y - .01) act[k++] = act[i];
        act.resize(k);
        if (act.empty()) continue;
        float *row = &g.cov[(size_t)y * g.w];
        for (int r = 0; r < rows; r++) {
            double sy = g.aa ? y + (r + .5) / rows : grow ? y + .5 + (r ? EPS : -EPS) : y + .5 + EPS;
            cr.clear();
            for (size_t i = 0; i < act.size(); i++) {
                const Edge &e = ed[act[i]];
                if (sy < e.y0 || sy >= e.y1) continue;
                Cross c = {e.x0 + (e.x1 - e.x0) * (sy - e.y0) / (e.y1 - e.y0), e.dir};
                cr.push_back(c);
            }
            std::sort(cr.begin(), cr.end(), by_x);
            int wn = 0; double from = 0;
            for (size_t i = 0; i < cr.size(); i++) {
                bool was = evenodd ? (wn & 1) : wn != 0;
                wn += evenodd ? 1 : cr[i].dir;
                bool is = evenodd ? (wn & 1) : wn != 0;
                if (!was && is) from = cr[i].x;
                if (!was || is) continue;
                double a = std::max(0., from), b = std::min((double)g.w, cr[i].x);
                if (g.aa) {
                    if (b <= a) continue;
                    int xa = (int)a, xb = std::min(g.w - 1, (int)b);
                    float q = 1.f / rows;
                    if (xa == xb) row[xa] += (float)(b - a) * q;
                    else {
                        row[xa] += (float)(xa + 1 - a) * q;
                        for (int x = xa + 1; x < xb; x++) row[x] += q;
                        row[xb] += (float)(b - xb) * q;
                    }
                    cov_box(xa, y, xb, y);
                } else {
                    int xa = (int)std::ceil((from - EPS) - .5), xb = (int)std::floor((grow ? cr[i].x + EPS : cr[i].x - EPS * 2) - .5);
                    xa = std::max(0, xa); xb = std::min(g.w - 1, xb);
                    if (xb < xa) continue;
                    for (int x = xa; x <= xb; x++) row[x] = 1;
                    cov_box(xa, y, xb, y);
                }
            }
        }
    }
}

inline void fill(const Path &p, bool evenodd) {
    std::vector<Edge> ed;
    for (size_t i = 0; i < p.size(); i++) {
        const std::vector<Pt> &q = p[i].p;
        if (q.size() < 3) continue; // a line (a pie's spoke, a pill's divider) has no inside; one edge of it alone would switch the fill
        for (size_t k = 0; k + 1 < q.size(); k++) edge(ed, q[k], q[k + 1]);
        edge(ed, q.back(), q[0]);
    }
    scan(ed, evenodd, true);
}

// ---------------------------------------------------------------- strokes

// A polygon, always the same way round (so all of a stroke's pieces add up).
inline void poly(std::vector<Edge> &ed, const Pt *q, int n) {
    double a = 0;
    for (int i = 0; i < n; i++) { const Pt &u = q[i], &v = q[(i + 1) % n]; a += u.x * v.y - v.x * u.y; }
    if (a == 0) return;
    for (int i = 0; i < n; i++) if (a > 0) edge(ed, q[i], q[(i + 1) % n]); else edge(ed, q[(i + 1) % n], q[i]);
}
inline void disc(std::vector<Edge> &ed, Pt c, double r) {
    int n = std::max(8, std::min(200, (int)std::ceil(3.1416 / std::acos(1 - std::min(.5, .04 / r)))));
    std::vector<Pt> q(n);
    for (int i = 0; i < n; i++) { double a = i * 2 * 3.14159265358979323846 / n; q[i].x = c.x + r * std::cos(a); q[i].y = c.y + r * std::sin(a); }
    poly(ed, &q[0], n);
}

struct Style { double w; int cap, join; double ml; std::vector<double> dash; double dof; };

// Where dashes break a path: pieces of it as subpaths (closed ones whose first and last
// dash meet are joined there).
inline void dashes(const Path &in, const Style &s, Path &out) {
    double sum = 0;
    for (size_t i = 0; i < s.dash.size(); i++) sum += s.dash[i];
    out.clear();
    for (size_t i = 0; i < in.size(); i++) {
        const Sub &b = in[i];
        double off = std::fmod(s.dof, sum * (s.dash.size() & 1 ? 2 : 1));
        if (off < 0) off += sum * (s.dash.size() & 1 ? 2 : 1);
        size_t k = 0; bool on = true;
        while (off >= s.dash[k]) { off -= s.dash[k]; k = (k + 1) % s.dash.size(); on = !on; if (off <= 0 && s.dash[k] > 0) break; }
        double left = s.dash[k] - off;
        bool startOn = on; size_t first = out.size();
        size_t n = b.p.size(), sides = b.closed ? n : n - 1;
        if (n < 2) { if (n == 1) out.push_back(b); continue; }
        if (on) { out.push_back(Sub()); out.back().closed = false; put(out.back(), b.p[0].x, b.p[0].y, true); }
        size_t guard = 0;
        for (size_t j = 0; j < sides; j++) {
            Pt a = b.p[j], c = b.p[(j + 1) % n];
            double l = std::sqrt((c.x - a.x) * (c.x - a.x) + (c.y - a.y) * (c.y - a.y)), at = 0;
            bool ln = b.line[(j + 1) % n];
            while (l - at > left && guard++ < 200000) {
                at += left;
                double x = a.x + (c.x - a.x) * at / l, y = a.y + (c.y - a.y) * at / l;
                if (on) { Sub &q = out.back(); if (q.p.size() == 1 && left == 0) { Pt z = {x, y}; q.p.push_back(z); q.line.push_back(true); } put(q, x, y, ln); }
                else { out.push_back(Sub()); out.back().closed = false; put(out.back(), x, y, ln); }
                on = !on; k = (k + 1) % s.dash.size(); left = s.dash[k];
            }
            left -= l - at;
            if (on) put(out.back(), c.x, c.y, ln);
        }
        if (b.closed && startOn && on && out.size() - first > 1) { // (the last runs into the first)
            Sub &l = out.back(), &f = out[first];
            for (size_t j = 1; j < f.p.size(); j++) put(l, f.p[j].x, f.p[j].y, f.line[j]);
            f = l; out.pop_back();
        }
    }
}

// The stroke of p as pieces that together cover it (non-zero).
inline void outline(const Path &p, const Style &s, bool hard, std::vector<Edge> &ed) {
    double r = s.w / 2;
    for (size_t i = 0; i < p.size(); i++) {
        const Sub &b = p[i];
        size_t n = b.p.size();
        if (n == 0) continue;
        double len = 0;
        size_t sides = b.closed && n > 1 ? n : n - 1;
        std::vector<double> ux(sides), uy(sides);
        for (size_t k = 0; k < sides; k++) {
            Pt a = b.p[k], c = b.p[(k + 1) % n];
            double l = std::sqrt((c.x - a.x) * (c.x - a.x) + (c.y - a.y) * (c.y - a.y));
            if (l < 1e-9) { ux[k] = k ? ux[k - 1] : 1; uy[k] = k ? uy[k - 1] : 0; } else { ux[k] = (c.x - a.x) / l; uy[k] = (c.y - a.y) / l; }
            len += l;
        }
        if (sides == 0 || len < 1e-6) { // (a dot: only round and square ends show)
            Pt c = b.p[0], q[4] = {{c.x - r, c.y - r}, {c.x + r, c.y - r}, {c.x + r, c.y + r}, {c.x - r, c.y + r}};
            if (s.cap == 1) disc(ed, c, r); else if (s.cap == 2) poly(ed, q, 4);
            continue;
        }
        for (size_t k = 0; k < sides; k++) {
            Pt a = b.p[k], c = b.p[(k + 1) % n];
            double e0 = 0, e1 = 0;
            if (!b.closed) { // the ends: square ones reach r further; a hard butt end takes the pixel it stops in the middle of
                double x = s.cap == 2 ? r : (hard && s.cap == 0 ? .25 : 0);
                if (k == 0) e0 = x;
                if (k == sides - 1) e1 = x;
            }
            double nx = -uy[k] * r, ny = ux[k] * r;
            Pt q[4] = {{a.x - ux[k] * e0 + nx, a.y - uy[k] * e0 + ny}, {c.x + ux[k] * e1 + nx, c.y + uy[k] * e1 + ny},
                       {c.x + ux[k] * e1 - nx, c.y + uy[k] * e1 - ny}, {a.x - ux[k] * e0 - nx, a.y - uy[k] * e0 - ny}};
            poly(ed, q, 4);
        }
        if (!b.closed && s.cap == 1) { disc(ed, b.p[0], r); disc(ed, b.p[n - 1], r); }
        for (size_t k = b.closed ? 0 : 1; k < (b.closed ? n : n - 1); k++) { // the corners
            size_t a = (k + sides - 1) % sides, c = k % sides;
            double cr = ux[a] * uy[c] - uy[a] * ux[c], dt = ux[a] * ux[c] + uy[a] * uy[c];
            if (std::fabs(cr) < 1e-9 && dt > 0) continue;
            Pt o = b.p[k];
            bool smooth = !(b.line[k] && b.line[(k + 1) % n]) && dt > .7; // (inside a curve)
            if (s.join == 1 || smooth) { if (r > .3) { if (dt > .98) { double g = cr > 0 ? -1 : 1; Pt t[3] = {o, {o.x - uy[a] * r * g, o.y + ux[a] * r * g}, {o.x - uy[c] * r * g, o.y + ux[c] * r * g}}; poly(ed, t, 3); } else disc(ed, o, r); } continue; }
            double g = cr > 0 ? -1 : 1; // the outer side
            Pt t[4] = {o, {o.x - uy[a] * r * g, o.y + ux[a] * r * g}, {0, 0}, {o.x - uy[c] * r * g, o.y + ux[c] * r * g}};
            double half = std::sqrt(std::max(0., (1 + dt) / 2)); // cos of half the turn = sin of half the corner
            if (s.join == 0 && half > 1e-6 && 1 / half <= s.ml) {
                double bx = (t[1].x + t[3].x) / 2 - o.x, by = (t[1].y + t[3].y) / 2 - o.y, bl = std::sqrt(bx * bx + by * by);
                t[2].x = o.x + bx / bl * r / half; t[2].y = o.y + by / bl * r / half;
                poly(ed, t, 4);
            } else { t[2] = t[3]; poly(ed, t, 3); }
        }
    }
}

// A line one pixel wide along p: the pixels it goes through, no corner pixel where a
// diagonal step does. Dashes by the length walked.
struct Px { int x, y; double at; };
inline void thin(const Path &p, const Style &s) {
    double sum = 0;
    for (size_t i = 0; i < s.dash.size(); i++) sum += s.dash[i];
    double per = sum * (s.dash.size() & 1 ? 2 : 1);
    for (size_t i = 0; i < p.size(); i++) {
        const Sub &b = p[i];
        size_t n = b.p.size(), sides = b.closed && n > 1 ? n : n - 1;
        std::vector<Px> v;
        std::vector<char> keep; // corners of straight sides stay
        double at = 0;
        if (n == 0) continue;
        Px o = {(int)std::floor(b.p[0].x + 1e-6), (int)std::floor(b.p[0].y + 1e-6), 0};
        v.push_back(o); keep.push_back(1);
        for (size_t k = 0; k < sides; k++) {
            Pt a = b.p[k], c = b.p[(k + 1) % n];
            double l = std::sqrt((c.x - a.x) * (c.x - a.x) + (c.y - a.y) * (c.y - a.y));
            bool ln = b.line[(k + 1) % n];
            if (ln) { // from pixel to pixel, as DRAW's LINE
                int x0 = (int)std::floor(a.x + 1e-6), y0 = (int)std::floor(a.y + 1e-6), x1 = (int)std::floor(c.x + 1e-6), y1 = (int)std::floor(c.y + 1e-6);
                int m = std::max(std::abs(x1 - x0), std::abs(y1 - y0));
                for (int j = 1; j <= m; j++) {
                    Px q = {(int)std::floor(x0 + (double)(x1 - x0) * j / m + .5 - 1e-9), (int)std::floor(y0 + (double)(y1 - y0) * j / m + .5 - 1e-9), at + l * j / m};
                    v.push_back(q); keep.push_back(j == m);
                }
                if (!keep.empty()) keep.back() = 1;
            } else {
                int m = std::max(1, (int)std::ceil(l * 8));
                for (int j = 1; j <= m; j++) {
                    Px q = {(int)std::floor(a.x + (c.x - a.x) * j / m + 1e-6), (int)std::floor(a.y + (c.y - a.y) * j / m + 1e-6), at + l * j / m};
                    if (q.x == v.back().x && q.y == v.back().y) continue;
                    v.push_back(q); keep.push_back(0);
                }
            }
            at += l;
        }
        std::vector<Px> w; std::vector<char> kw; // no corner pixels
        for (size_t k = 0; k < v.size(); k++) {
            if (!w.empty() && w.back().x == v[k].x && w.back().y == v[k].y) { kw.back() |= keep[k]; continue; }
            while (w.size() > 1 && !kw.back()) {
                const Px &a = w[w.size() - 2], &m = w.back();
                bool corner = std::abs(a.x - v[k].x) == 1 && std::abs(a.y - v[k].y) == 1 && (m.x == a.x || m.y == a.y) && (m.x == v[k].x || m.y == v[k].y);
                if (!corner) break;
                w.pop_back(); kw.pop_back();
            }
            w.push_back(v[k]); kw.push_back(keep[k]);
        }
        for (size_t k = 0; k < w.size(); k++) {
            if (per > 0) {
                double t = std::fmod(w[k].at + s.dof, per); if (t < 0) t += per;
                size_t d = 0; bool on = true;
                while (t >= s.dash[d] - 1e-6) { t -= s.dash[d]; d = (d + 1) % s.dash.size(); on = !on; if (t < 0) break; }
                if (!on) continue;
            }
            cov_set(w[k].x, w[k].y);
        }
    }
}

inline bool nums(const char *t, size_t len, std::vector<double> &v) {
    const char *s = t, *e = t + len;
    v.clear();
    double sum = 0;
    while (s < e) {
        while (s < e && (*s == ' ' || *s == ',')) s++;
        if (s >= e) break;
        v.push_back(std::max(0., num(s, e))); sum += v.back();
    }
    if (sum < .01) v.clear();
    return !v.empty();
}

inline void stroke(const Path &p, const Style &s, bool band = false) { // band: twice an aligned stroke's width, cut by the fill after
    State &g = st();
    if (!g.aa && !band && s.w <= 1.0001) { thin(p, s); return; }
    Path cut;
    if (!s.dash.empty()) dashes(p, s, cut);
    std::vector<Edge> ed;
    outline(s.dash.empty() ? p : cut, s, !g.aa, ed);
    scan(ed, false, band && !g.aa);
}

// An aligned stroke one pixel wide without the corner pixels a slope's steps would have (as
// thin): the band's pixels that touch the other side of the path by an edge (in: its fill),
// and those a corner of straight sides points at.
inline void slim(const Path &p, const std::vector<float> &in) {
    State &g = st();
    std::vector<char> keep(g.cov.size(), 0);
    for (size_t i = 0; i < p.size(); i++)
        for (size_t k = 0, n = p[i].p.size(); k < n; k++) {
            if (!p[i].line[k] || !p[i].line[(k + 1) % n]) continue;
            Pt a = p[i].p[(k + n - 1) % n], o = p[i].p[k], c = p[i].p[(k + 1) % n];
            double ux = o.x - a.x, uy = o.y - a.y, vx = c.x - o.x, vy = c.y - o.y;
            double ul = std::sqrt(ux * ux + uy * uy), vl = std::sqrt(vx * vx + vy * vy);
            if (ul < 1e-9 || vl < 1e-9 || ux * vx + uy * vy > .7 * ul * vl) continue; // (hardly a turn)
            double tx = ux / ul - vx / vl, ty = uy / ul - vy / vl; // where the corner points
            for (int y = (int)std::ceil(o.y - 1.51); y <= (int)std::floor(o.y + .51); y++)
                for (int x = (int)std::ceil(o.x - 1.51); x <= (int)std::floor(o.x + .51); x++)
                    if (x >= 0 && y >= 0 && x < g.w && y < g.h && (x + .5 - o.x) * tx + (y + .5 - o.y) * ty > .01) keep[(size_t)y * g.w + x] = 1;
        }
    for (int y = g.by0; y <= g.by1; y++)
        for (int x = g.bx0; x <= g.bx1; x++) {
            size_t i = (size_t)y * g.w + x; bool me = in[i] > 0;
            if (g.cov[i] <= 0 || keep[i] || x == 0 || y == 0 || x == g.w - 1 || y == g.h - 1) continue;
            if ((in[i - 1] > 0) == me && (in[i + 1] > 0) == me && (in[i - g.w] > 0) == me && (in[i + g.w] > 0) == me) g.cov[i] = 0;
        }
}

// ---------------------------------------------------------------- a brush along the path

// Is v (nearly) a whole number.
inline bool whole(double v) { return std::fabs(v - std::floor(v + .5)) < 1e-6; }

// The tile p once, its middle at c, its axes (a, b) and (e, f) on the picture. Level and in
// whole steps it lies on whole pixels; else soft = its pixels mixed at the edges.
inline void stamp(std::vector<uint32_t> &d, const Paint &p, Pt c, double a, double b, double e, double f, bool soft) {
    State &g = st();
    double det = a * f - b * e;
    if (std::fabs(det) < 1e-9) return;
    double ox = c.x - (a * p.tw + e * p.th) / 2, oy = c.y - (b * p.tw + f * p.th) / 2;
    bool level = (std::fabs(b) < 1e-9 && std::fabs(e) < 1e-9) || (std::fabs(a) < 1e-9 && std::fabs(f) < 1e-9);
    if (level) { ox = std::floor(ox + .5 - 1e-6); oy = std::floor(oy + .5 - 1e-6); if (whole(a) && whole(b) && whole(e) && whole(f)) soft = false; }
    double x0 = ox + std::min(0., a * p.tw) + std::min(0., e * p.th), x1 = ox + std::max(0., a * p.tw) + std::max(0., e * p.th);
    double y0 = oy + std::min(0., b * p.tw) + std::min(0., f * p.th), y1 = oy + std::max(0., b * p.tw) + std::max(0., f * p.th);
    int px0 = (int)std::max(0., std::floor(x0)), py0 = (int)std::max(0., std::floor(y0)), px1 = (int)std::min(g.w - 1., std::ceil(x1)), py1 = (int)std::min(g.h - 1., std::ceil(y1));
    double sc = std::sqrt(std::fabs(det));
    int n = !soft ? 1 : sc < .5 ? 8 : 4;
    for (int y = py0; y <= py1; y++)
        for (int x = px0; x <= px1; x++) {
            Mix m;
            for (int j = 0; j < n; j++)
                for (int i = 0; i < n; i++) {
                    double u = x + (i + .5) / n - ox, v = y + (j + .5) / n - oy;
                    double s = std::floor((f * u - e * v) / det + 1e-6), t = std::floor((a * v - b * u) / det + 1e-6);
                    m.add(s < 0 || t < 0 || s >= p.tw || t >= p.th ? 0 : p.lut[(size_t)t * p.tw + (size_t)s]);
                }
            uint32_t q = m.get();
            if (q) over(d[(size_t)y * g.w + x], q, 1);
        }
}

// The tile laid along the path: its axes m[0..3] turned with the line (face 0) or as they are
// (1), gap pixels between two; one on every corner and end, the rest spread evenly between
// them. side: 1 outside / 2 inside the closed path (in: the path's fill). How many; without
// d they are only counted.
inline int along(std::vector<uint32_t> *d, const Path &path, const Paint &p, const double *m, double gap, int face, int side, const std::vector<float> &in) {
    State &g = st();
    double ew = std::fabs(m[0]) * p.tw + std::fabs(m[2]) * p.th, eh = std::fabs(m[1]) * p.tw + std::fabs(m[3]) * p.th; // the box round it
    int count = 0;
    for (size_t i = 0; i < path.size(); i++) {
        std::vector<Pt> q = path[i].p;
        bool closed = path[i].closed;
        if (closed && q.size() > 1 && std::fabs(q.front().x - q.back().x) + std::fabs(q.front().y - q.back().y) < 1e-7) q.pop_back();
        size_t n = q.size();
        if (n == 0) continue;
        if (n < 2) { if (d) stamp(*d, p, q[0], m[0], m[1], m[2], m[3], g.aa != 0); count++; continue; }
        size_t sides = closed ? n : n - 1;
        std::vector<Pt> u(sides); std::vector<double> l(sides), r(sides); // each side's direction, length, and that in brushes
        for (size_t k = 0; k < sides; k++) {
            double x = q[(k + 1) % n].x - q[k].x, y = q[(k + 1) % n].y - q[k].y;
            l[k] = std::max(1e-9, std::sqrt(x * x + y * y)); u[k].x = x / l[k]; u[k].y = y / l[k];
            double e = ew;
            if (face) e = std::min(std::fabs(u[k].x) > 1e-9 ? ew / std::fabs(u[k].x) : 1e30, std::fabs(u[k].y) > 1e-9 ? eh / std::fabs(u[k].y) : 1e30);
            r[k] = l[k] / std::max(1., e + gap);
        }
        double out = 0; // which way is outside: along (-u.y, u.x) or against it
        if (side && closed && !in.empty()) {
            double s = 0;
            auto at = [&](double x, double y) { int a = (int)std::floor(x), b = (int)std::floor(y); return a < 0 || b < 0 || a >= g.w || b >= g.h ? 0. : (double)std::min(1.f, in[(size_t)b * g.w + a]); };
            for (size_t k = 0; k < sides; k++) {
                double x = q[k].x + u[k].x * l[k] / 2, y = q[k].y + u[k].y * l[k] / 2;
                s += l[k] * (at(x - u[k].y * 1.5, y + u[k].x * 1.5) - at(x + u[k].y * 1.5, y - u[k].x * 1.5));
            }
            out = (s > 0 ? -1 : 1) * (side == 2 ? -1 : 1);
        }
        auto put = [&](Pt c, Pt v, double longer) {
            double a = m[0], b = m[1], e = m[2], f = m[3];
            if (!face) { a = v.x * m[0] - v.y * m[1]; b = v.y * m[0] + v.x * m[1]; e = v.x * m[2] - v.y * m[3]; f = v.y * m[2] + v.x * m[3]; }
            if (std::fabs(a) < 1e-9) a = 0;
            if (std::fabs(b) < 1e-9) b = 0;
            if (std::fabs(e) < 1e-9) e = 0;
            if (std::fabs(f) < 1e-9) f = 0;
            if (out != 0) {
                double h = (face ? std::fabs(v.y) * ew + std::fabs(v.x) * eh : eh) / 2 * longer * out;
                c.x -= v.y * h; c.y += v.x * h;
            }
            if (d) stamp(*d, p, c, a, b, e, f, g.aa != 0);
            count++;
        };
        std::vector<size_t> fix; // the points a brush always lies on
        for (size_t k = 0; k < n; k++) {
            if (!closed && (k == 0 || k == n - 1)) { fix.push_back(k); continue; }
            Pt a = u[(k + sides - 1) % sides], c = u[k % sides];
            if (a.x * c.x + a.y * c.y < .866) fix.push_back(k); // (a turn of more than 30 degrees)
        }
        bool ring = fix.empty();
        if (ring) fix.push_back(0);
        for (size_t f = 0; f < fix.size(); f++) {
            size_t k = fix[f];
            Pt a = u[(!closed && k == 0) ? 0 : (k + sides - 1) % sides], c = u[(!closed && k == n - 1) ? sides - 1 : k % sides], v = {a.x + c.x, a.y + c.y};
            double w = std::sqrt(v.x * v.x + v.y * v.y);
            if (w < 1e-6) v = c; else { v.x /= w; v.y /= w; }
            put(q[k], v, w < 1e-6 || ring ? 1 : std::min(1.5, 2 / w));
            if (!closed && f + 1 == fix.size()) break;
            size_t last = f + 1 < fix.size() ? fix[f + 1] : fix[0] + n; // up to here
            double sum = 0;
            for (size_t j = k; j < last; j++) sum += r[j % n];
            int many = std::max(1, std::min(100000, (int)std::floor(sum + .5)));
            size_t j = k; double was = 0;
            for (int o = 1; o < many; o++) {
                double t = sum * o / many;
                while (j + 1 < last && was + r[j % n] < t) { was += r[j % n]; j++; }
                double z = (t - was) / r[j % n] * l[j % n];
                Pt b = {q[j % n].x + u[j % n].x * z, q[j % n].y + u[j % n].y * z};
                put(b, u[j % n], 1);
            }
        }
    }
    return count;
}

} // namespace vgeom

// ---------------------------------------------------------------- what BASIC calls

// A w x h picture starts, all clear.
inline void vg_begin(int32_t w, int32_t h, int32_t aa) {
    vgeom::State &g = vgeom::st();
    g.w = w; g.h = h; g.aa = aa != 0;
    g.layer.assign(1, std::vector<uint32_t>((size_t)w * h, 0));
    g.cov.assign((size_t)w * h, 0.f);
    g.bx0 = w; g.by0 = h; g.bx1 = -1; g.by1 = -1;
    g.paint.kind = 0; g.mask.kind = 0; g.path.clear(); g.side = 0;
}
// The picture into dst (w * h pixels); everything let go.
inline void vg_end(uintptr_t dst) {
    vgeom::State &g = vgeom::st();
    if (dst && !g.layer.empty() && !g.layer[0].empty()) memcpy((void *)dst, &g.layer[0][0], g.layer[0].size() * 4);
    g.layer.clear(); g.cov.clear(); g.path.clear(); g.w = g.h = 0;
}
// A group: what follows is drawn by itself, then laid down with opacity op (and the
// transparency set with vg_grad mask 1).
inline void vg_push() { vgeom::State &g = vgeom::st(); g.layer.push_back(std::vector<uint32_t>((size_t)g.w * g.h, 0)); }
inline void vg_pop(double op) {
    vgeom::State &g = vgeom::st();
    if (g.layer.size() < 2) return;
    std::vector<uint32_t> &s = g.layer[g.layer.size() - 1], &d = g.layer[g.layer.size() - 2];
    for (size_t i = 0; i < s.size(); i++)
        if (s[i] >> 24) vgeom::over(d[i], s[i], g.mask.kind == 2 ? op * (vgeom::paint_at(g.mask, (int)(i % g.w), (int)(i / g.w)) >> 24) / 255. : op);
    g.layer.pop_back();
}
inline void vg_flat(uint32_t col) { vgeom::Paint &p = vgeom::st().paint; p.kind = 1; p.col = col; }
// A gradient for the next paint (mask: as the transparency of what follows, until
// vg_nomask). lut: n colours along it, 4 bytes each. m: picture -> gradient.
inline void vg_grad(int32_t mask, int32_t shape, int32_t spread, double x1, double y1, double x2, double y2, double fx, double fy) {
    vgeom::Paint &p = mask ? vgeom::st().mask : vgeom::st().paint;
    p.kind = 2; p.shape = shape; p.spread = spread; p.x1 = x1; p.y1 = y1; p.x2 = x2; p.y2 = y2; p.fx = fx; p.fy = fy; p.col = 0; p.thr.clear();
}
inline void vg_grad_m(int32_t mask, double a, double b, double c, double d, double e, double f) {
    vgeom::Paint &p = mask ? vgeom::st().mask : vgeom::st().paint;
    double m[6] = {a, b, c, d, e, f}; memcpy(p.m, m, sizeof m);
}
inline void vg_grad_lut(int32_t mask, const char *lut, int32_t n) {
    vgeom::Paint &p = mask ? vgeom::st().mask : vgeom::st().paint;
    p.lut.resize(n); if (n > 0) memcpy(&p.lut[0], lut, (size_t)n * 4);
}
// The gradient just given is dithered: mix = for each of its n colours the stop before, the stop
// after and how far between them it is (a float); thr = w x h thresholds (floats) over the picture;
// k = how much of the dither shows, 0 - 1.
inline void vg_dither(const char *mix, int32_t n, const char *thr, int32_t w, int32_t h, double k) {
    vgeom::Paint &p = vgeom::st().paint;
    p.thr.clear(); if (n < 1 || w < 1 || h < 1 || k <= 0) return;
    p.ma.resize(n); p.mb.resize(n); p.mu.resize(n);
    for (int i = 0; i < n; i++, mix += 12) { memcpy(&p.ma[i], mix, 4); memcpy(&p.mb[i], mix + 4, 4); memcpy(&p.mu[i], mix + 8, 4); }
    p.thr.resize((size_t)w * h); memcpy(&p.thr[0], thr, p.thr.size() * 4);
    p.dw = w; p.dh = h; p.dk = k;
}
// A picture (px: w x h pixels, 4 bytes each; alpha 0 - 255 on top of theirs) as tiles for the
// next paint; vg_grad_m 0 then says where they lie.
inline void vg_tile(const char *px, int32_t w, int32_t h, int32_t alpha) {
    vgeom::Paint &p = vgeom::st().paint;
    p.kind = 3; p.col = 0; p.tw = w; p.th = h; p.soft = 0; p.lut.clear();
    if (w < 1 || h < 1) return;
    p.lut.resize((size_t)w * h); memcpy(&p.lut[0], px, p.lut.size() * 4);
    if (alpha < 255) for (size_t i = 0; i < p.lut.size(); i++) p.lut[i] = (p.lut[i] & 0xFFFFFFu) | ((p.lut[i] >> 24) * alpha + 127) / 255 << 24;
}
// The tiles just given (and laid with vg_grad_m) mix their pixels where they do not lie on whole
// ones: a turned or scaled pattern / brush with soft edges, when the layer is anti-aliased.
inline void vg_soft() {
    vgeom::Paint &p = vgeom::st().paint;
    const double *m = p.m; double det = m[0] * m[3] - m[1] * m[2];
    p.soft = p.kind == 3 && vgeom::st().aa && std::fabs(det) > 1e-9;
    if (!p.soft) return;
    double a = m[3] / det, b = -m[1] / det, c = -m[2] / det, d = m[0] / det, e = -(a * m[4] + c * m[5]), f = -(b * m[4] + d * m[5]);
    if (((std::fabs(b) < 1e-9 && std::fabs(c) < 1e-9) || (std::fabs(a) < 1e-9 && std::fabs(d) < 1e-9)) && vgeom::whole(a) && vgeom::whole(b) && vgeom::whole(c) && vgeom::whole(d) && vgeom::whole(e) && vgeom::whole(f)) p.soft = 0;
}
// The next stroke lies outside (1) / inside (2) the closed path instead of on it.
inline void vg_side(int32_t side, int32_t evenodd) { vgeom::st().side = side; vgeom::st().rule = evenodd; }
inline void vg_nomask() { vgeom::st().mask.kind = 0; }
inline void vg_path(const char *d, int32_t len) { vgeom::parse(d, len, .03, vgeom::st().path); }
// The path filled / stroked with the paint.
inline void vg_fill(int32_t evenodd, double op) {
    vgeom::cov_clear(); vgeom::fill(vgeom::st().path, evenodd != 0); vgeom::lay(vgeom::st().paint, op);
}
inline void vg_stroke(double w, int32_t cap, int32_t join, double ml, const char *dash, int32_t len, double dof, double op) {
    vgeom::Style s; s.w = w; s.cap = cap; s.join = join; s.ml = ml; s.dof = dof;
    if (w <= 0) return;
    vgeom::nums(dash, len, s.dash);
    vgeom::State &g = vgeom::st();
    vgeom::cov_clear();
    if (g.side == 0) { vgeom::stroke(g.path, s); vgeom::lay(g.paint, op); return; }
    // twice as wide, and only the half on that side of the path's own fill
    vgeom::fill(g.path, g.rule != 0);
    std::vector<float> in = g.cov;
    vgeom::cov_clear(); s.w = w * 2;
    // Hard pixels: the fill has the pixels whose middle is right on the path (SNAP TO PIXELS puts
    // it there), so outside the band takes the ones right on its far edge and inside it does not:
    // the same number of pixels on every side.
    if (!g.aa) s.w = std::max(1., w) * 2 + (g.side == 2 ? -.02 : .02);
    vgeom::stroke(g.path, s, true);
    for (int y = g.by0; y <= g.by1; y++)
        for (int x = g.bx0; x <= g.bx1; x++) {
            size_t i = (size_t)y * g.w + x; float f = std::min(1.f, in[i]);
            g.cov[i] = std::min(1.f, g.cov[i]) * (g.side == 2 ? f : 1 - f);
        }
    if (!g.aa && w <= 1.0001) vgeom::slim(g.path, in);
    vgeom::lay(g.paint, op); g.side = 0;
}

// The tile just given laid along the path instead (vg_side counts): a, b, c, d = its axes on the
// picture, gap pixels between two, face 0 turned with the line / 1 as it is. How many there are.
inline int32_t vg_along(double a, double b, double c, double d, double gap, int32_t face, double op) {
    vgeom::State &g = vgeom::st();
    if (g.paint.kind != 3 || g.paint.lut.empty()) { g.side = 0; return 0; }
    double m[4] = {a, b, c, d}; std::vector<float> in;
    vgeom::cov_clear();
    if (g.side) { vgeom::fill(g.path, g.rule != 0); in = g.cov; vgeom::cov_clear(); }
    std::vector<uint32_t> t((size_t)g.w * g.h, 0);
    int n = vgeom::along(&t, g.path, g.paint, m, gap, face, g.side, in);
    std::vector<uint32_t> &o = g.layer.back();
    for (size_t i = 0; i < t.size(); i++)
        if (t[i] >> 24) vgeom::over(o[i], t[i], g.mask.kind == 2 ? op * (vgeom::paint_at(g.mask, (int)(i % g.w), (int)(i / g.w)) >> 24) / 255. : op);
    g.side = 0;
    return n;
}

// --- a picture faded by the mask gradient (TOOLS/FADE): src = without the fade, cur = the
// layer's pixels now (32 bit, w x h) ---
namespace vgeom {
inline uint32_t faded(uint32_t s, uint32_t m) { uint32_t a = ((s >> 24) * m + 127) / 255; return a ? (s & 0xFFFFFFu) | a << 24 : 0; }
inline uint32_t mask_at(int x, int y) { return paint_at(st().mask, x, y) >> 24; }
inline bool alike(uint32_t a, uint32_t b) { return a == b || !((a | b) >> 24); }
inline int &shift_by(int k) { static int d[2]; return d[k]; }
}
inline void vg_fade_mul(uintptr_t src, uintptr_t dst, int32_t w, int32_t h) {
    const uint32_t *s = (const uint32_t *)src; uint32_t *d = (uint32_t *)dst;
    for (int y = 0; y < h; y++) for (int x = 0; x < w; x++, s++, d++) *d = *s >> 24 ? vgeom::faded(*s, vgeom::mask_at(x, y)) : 0;
}
// How much of cur is not src faded: 0 nothing ... 1000 all of what either shows.
inline int32_t vg_fade_diff(uintptr_t src, uintptr_t cur, int32_t w, int32_t h) {
    const uint32_t *s = (const uint32_t *)src, *c = (const uint32_t *)cur; int64_t n = 0, all = 0;
    for (int y = 0; y < h; y++) for (int x = 0; x < w; x++, s++, c++) {
        if (!((*s | *c) >> 24)) continue;
        uint32_t f = *s >> 24 ? vgeom::faded(*s, vgeom::mask_at(x, y)) : 0;
        if ((f | *c) >> 24) all++;
        if (!vgeom::alike(f, *c)) n++;
    }
    return n ? (int32_t)std::max<int64_t>(1, n * 1000 / all) : 0;
}
// The pixels of cur that are others now go into src, what the fade took from them put back.
inline void vg_fade_take(uintptr_t src, uintptr_t cur, int32_t w, int32_t h) {
    uint32_t *s = (uint32_t *)src; const uint32_t *c = (const uint32_t *)cur;
    for (int y = 0; y < h; y++) for (int x = 0; x < w; x++, s++, c++) {
        if (!((*s | *c) >> 24)) continue;
        uint32_t m = vgeom::mask_at(x, y), a = *c >> 24;
        if (vgeom::alike(*s >> 24 ? vgeom::faded(*s, m) : 0, *c)) continue;
        if (m) a = std::min<uint32_t>(255, (a * 255 + m / 2) / m);
        *s = a ? (*c & 0xFFFFFFu) | a << 24 : 0;
    }
}
// 1 when cur is src faded, moved: by vg_fade_dx, vg_fade_dy.
inline int32_t vg_fade_shift(uintptr_t src, uintptr_t cur, int32_t w, int32_t h) {
    if (w < 1 || h < 1) return 0;
    std::vector<uint32_t> f((size_t)w * h); vg_fade_mul(src, (uintptr_t)f.data(), w, h);
    const uint32_t *p[2] = {f.data(), (const uint32_t *)cur}; int b[2][4];
    for (int k = 0; k < 2; k++) {
        b[k][0] = w; b[k][1] = h; b[k][2] = b[k][3] = -1;
        for (int y = 0; y < h; y++) for (int x = 0; x < w; x++) if (p[k][(size_t)y * w + x] >> 24) {
            b[k][0] = std::min(b[k][0], x); b[k][1] = std::min(b[k][1], y); b[k][2] = std::max(b[k][2], x); b[k][3] = std::max(b[k][3], y); }
    }
    int dx = b[1][0] - b[0][0], dy = b[1][1] - b[0][1];
    if (b[0][2] < 0 || b[1][2] - b[0][2] != dx || b[1][3] - b[0][3] != dy) return 0;
    for (int y = b[0][1]; y <= b[0][3]; y++) for (int x = b[0][0]; x <= b[0][2]; x++)
        if (!vgeom::alike(p[0][(size_t)y * w + x], p[1][(size_t)(y + dy) * w + x + dx])) return 0;
    vgeom::shift_by(0) = dx; vgeom::shift_by(1) = dy;
    return 1;
}
inline int32_t vg_fade_dx() { return vgeom::shift_by(0); }
inline int32_t vg_fade_dy() { return vgeom::shift_by(1); }

#pragma GCC pop_options

#endif
