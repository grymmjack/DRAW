// vector_pixelart.h - pixel art as smooth shapes (PLANS/VECTOR-LAYERS.md, Tracing), after Johannes Kopf and
// Dani Lischinski, "Depixelizing Pixel Art" (SIGGRAPH 2011), written from the paper. The steps:
//   1. which pixels belong together: neighbours of a like colour, diagonals too; where two diagonals cross,
//      the one kept is the longer line, the rarer colour, the one that would be left alone
//   2. a cell for each pixel, reaching over to the diagonal neighbours it belongs to
//   3. the cells' edges between two colours: smooth curves through them (quadratic B-splines), sharp where
//      two straight runs meet; where three edges meet two go through and the third ends on them
//   4. the curves' points moved a little, to take the wiggles out
// Every edge is made once, for the shapes on both its sides: they fit without gaps.
// TOOLS/VECTOR-TRACE uses it, DEV/vector/unit.cpp tests it.
#ifndef DRAW_VECTOR_PIXELART_H
#define DRAW_VECTOR_PIXELART_H
#include <algorithm>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <map>
#include <string>
#include <vector>

namespace vpixel {
struct V { double x, y; };
inline V operator+(V a, V b) { return {a.x + b.x, a.y + b.y}; }
inline V operator-(V a, V b) { return {a.x - b.x, a.y - b.y}; }
inline V operator*(V a, double k) { return {a.x * k, a.y * k}; }
inline double cross(V a, V b) { return a.x * b.y - a.y * b.x; }
inline double dot(V a, V b) { return a.x * b.x + a.y * b.y; }
inline double len(V a) { return std::sqrt(dot(a, a)); }
inline double turn(V a, V b) { return std::fabs(std::atan2(cross(a, b), dot(a, b))); }

struct Item { uint32_t c; int no; std::string d; double area; };
inline std::vector<Item> &items() { static std::vector<Item> v; return v; }

// A pixel's cell has 8 slots round it, clockwise: 0 its top left corner, 1 its top side, 2 top right ... 7 left.
// A corner slot is an edge only where the pixel is tied to the one across that corner.
const int DX[8] = {-1, 0, 1, 1, 1, 0, -1, -1}, DY[8] = {-1, -1, -1, 0, 1, 1, 1, 0};

struct Art {
    int w, h; const uint32_t *p; bool sharp;
    std::vector<unsigned char> tie; // a pixel's ties, a bit a direction
    std::vector<int> area;          // the shape a pixel is in
    std::vector<V> at, home;        // nodes: two for a corner of the grid (the second only where it is split)
    struct Node { int n; int e[4], to[4]; int a, b; signed char kind; bool still; V s; }; // a, b: the two edges that go through; kind 0 none meet here, 1 smooth, 2 sharp
    std::vector<Node> nd;

    int px(int x, int y) const { return x < 0 || y < 0 || x >= w || y >= h ? -1 : y * w + x; }
    int across(int i, int s) const { return px(i % w + DX[s], i / w + DY[s]); }
    static bool like(uint32_t a, uint32_t b) {
        if (a == b) return true;
        int A = a >> 24, B = b >> 24; if (std::abs(A - B) > 24 || !A || !B) return false;
        double r = (int)(a >> 16 & 255) - (int)(b >> 16 & 255), g = (int)(a >> 8 & 255) - (int)(b >> 8 & 255), l = (int)(a & 255) - (int)(b & 255);
        double y = .299 * r + .587 * g + .114 * l; return std::fabs(y) <= 48 && std::fabs(.492 * (l - y)) <= 7 && std::fabs(.877 * (r - y)) <= 6;
    }
    bool tied(int i, int s) const { return tie[i] >> s & 1; }
    void cut(int i, int s) { int j = across(i, s); tie[i] &= ~(1 << s); tie[j] &= ~(1 << ((s + 4) & 7)); }
    static int bits(unsigned v) { int n = 0; for (; v; v &= v - 1) n++; return n; }

    int line(int i, int s) const { // how long a line of pixels with two ties each the tie is part of
        int n = 1, start = i;
        for (int way = 0; way < 2; way++) {
            int a = way ? across(i, s) : i, from = way ? (s + 4) & 7 : s;
            while (bits(tie[a]) == 2 && n < 4096) {
                int d = 0; while (d == from || !tied(a, d)) d++;
                a = across(a, d); from = (d + 4) & 7; n++; if (a == start) return n;
            }
        }
        return n;
    }
    int crowd(int i, int x0, int y0) const { // the pixels it hangs together with in the 8 x 8 round the crossing
        bool seen[64] = {false}; int st[64], n = 0, c = 0;
        auto put = [&](int j) { int x = j % w - x0, y = j / w - y0; if (x < 0 || y < 0 || x > 7 || y > 7 || seen[y * 8 + x]) return; seen[y * 8 + x] = true; st[n++] = j; };
        put(i); while (n) { int j = st[--n]; c++; for (int s = 0; s < 8; s++) if (tied(j, s)) put(across(j, s)); }
        return c;
    }
    void ties() {
        tie.assign((size_t)w * h, 0);
        for (int i = 0; i < w * h; i++) for (int s = 0; s < 8; s++) { int j = across(i, s); if (j >= 0 && like(p[i], p[j])) tie[i] |= 1 << s; }
        for (int y = 0; y + 1 < h; y++) for (int x = 0; x + 1 < w; x++) { // a block of one colour needs no diagonals
            int a = px(x, y), b = a + 1, c = a + w; if (tied(a, 4) && tied(b, 6) && tied(a, 3) && tied(a, 5) && tied(b, 5) && tied(c, 3)) cut(a, 4), cut(b, 6);
        }
        std::vector<std::pair<int, int>> go;
        for (int y = 0; y + 1 < h; y++) for (int x = 0; x + 1 < w; x++) {
            int a = px(x, y), b = a + 1, c = a + w, d = c + 1; if (!tied(a, 4) || !tied(b, 6)) continue;
            double v = line(a, 4) - line(b, 6); v += crowd(b, x - 3, y - 3) - crowd(a, x - 3, y - 3);
            v += 5 * ((bits(tie[a]) == 1) + (bits(tie[d]) == 1) - (bits(tie[b]) == 1) - (bits(tie[c]) == 1));
            if (v <= 0) go.push_back({a, 4});
            if (v >= 0) go.push_back({b, 6});
        }
        for (auto &g : go) cut(g.first, g.second);
        if (!sharp) return;
        go.clear(); // where two straight sides meet: the pixels round the corner need no diagonal, it would cut the corner off
        for (int i = 0; i < w * h; i++) for (int s = 0; s < 8; s += 2) {
            int a = across(i, (s + 7) & 7), b = across(i, s + 1), o = across(i, s); // beside, beside, across
            if (a < 0 || b < 0 || tied(i, (s + 7) & 7) || tied(i, s + 1) || tied(i, s) || !tied(a, (s + 1) & 7) || !tied(o, (s + 3) & 7) || !tied(a, (s + 2) & 7)) continue;
            if (goes_on(i, (s + 5) & 7, (s + 7) & 7) && goes_on(i, (s + 3) & 7, s + 1)) go.push_back({a, (s + 2) & 7});
        }
        for (auto &g : go) cut(g.first, g.second);
    }
    // whether pixel i's side s is as long as its neighbour's that way: straight on for another pixel
    bool goes_on(int i, int s, int out) const { // s: the way to walk; out: the way out of the shape
        int j = across(i, (s & 7)); if (j < 0 || !tied(i, s)) return false;
        int a = across(i, out), b = across(j, out); return b >= 0 && !tied(j, out) && tied(a, s);
    }
    void areas() {
        area.assign((size_t)w * h, -1); std::vector<int> st; int n = 0;
        for (int i = 0; i < w * h; i++) if (area[i] < 0) {
            area[i] = n; st.push_back(i);
            while (!st.empty()) { int a = st.back(); st.pop_back(); for (int s = 0; s < 8; s++) { int b = across(a, s); if (b >= 0 && area[b] < 0 && p[b] == p[a] && (s & 1 || tied(a, s))) area[b] = n, st.push_back(b); } }
            n++;
        }
    }
    // the nodes corner k (0 top left, 1 top right, 2 bottom right, 3 bottom left) of a cell comes to and goes on from
    void corner(int i, int k, int &in, int &out) const {
        int x = i % w + (k == 1 || k == 2), y = i / w + (k > 1), g = 2 * (y * (w + 1) + x), s = k * 2;
        in = out = g;
        if (tied(i, s)) { bool two = k == 0 || k == 3; in = g + two; out = g + !two; if (k == 1) in = g, out = g + 1; return; }
        // not tied across: is the corner split for the other two?
        int o = across(i, k == 0 || k == 2 ? (k == 0 ? 7 : 3) : (k == 1 ? 1 : 5)); // (the neighbour beside it: left, right, above, below)
        if (o >= 0) { int os = k == 0 ? 2 : k == 2 ? 6 : k == 1 ? 4 : 0; if (tied(o, os)) in = out = g + (k < 2); }
    }
    void ends(int i, int s, int &a, int &b) const { int t; if (s & 1) { corner(i, s >> 1, t, a); corner(i, ((s >> 1) + 1) & 3, b, t); } else corner(i, s >> 1, a, b); }
    int edge(int i, int s) const { int j = across(i, s), a = i * 8 + s; if (j < 0) return a; return std::min(a, j * 8 + ((s + 4) & 7)); }
    bool is_edge(int i, int s) const { int j = across(i, s); if (!(s & 1) && (j < 0 || !tied(i, s))) return false; return j < 0 || area[i] != area[j]; }

    void nodes() {
        size_t n = 2 * (size_t)(w + 1) * (h + 1); at.assign(n, {0, 0}); nd.assign(n, Node{0, {0, 0, 0, 0}, {0, 0, 0, 0}, -1, -1, 0, false, {0, 0}});
        for (int y = 0; y <= h; y++) for (int x = 0; x <= w; x++) {
            size_t g = 2 * ((size_t)y * (w + 1) + x); at[g] = at[g + 1] = {(double)x, (double)y}; int a = px(x - 1, y - 1), b = px(x, y - 1);
            if (a >= 0 && tied(a, 4)) at[g] = {x + .25, y - .25}, at[g + 1] = {x - .25, y + .25};
            else if (b >= 0 && tied(b, 6)) at[g] = {x - .25, y - .25}, at[g + 1] = {x + .25, y + .25};
            nd[g].still = nd[g + 1].still = !x || !y || x == w || y == h;
        }
        home = at;
        for (int i = 0; i < w * h; i++) for (int s = 0; s < 8; s++) if (is_edge(i, s) && edge(i, s) == i * 8 + s) {
            int a, b; ends(i, s, a, b);
            if (nd[a].n < 4) { nd[a].e[nd[a].n] = i * 8 + s; nd[a].to[nd[a].n++] = b; }
            if (nd[b].n < 4) { nd[b].e[nd[b].n] = i * 8 + s; nd[b].to[nd[b].n++] = a; }
        }
        for (size_t v = 0; v < n; v++) {
            Node &N = nd[v]; if (N.n == 2) N.a = 0, N.b = 1, N.kind = 1;
            if (N.n == 3) { // two of one outline go through, else the straightest two
                int real = 0, odd = 0; for (int k = 0; k < 3; k++) if (outline(N.e[k])) real++; else odd = k;
                if (real == 2) N.a = (odd + 1) % 3, N.b = (odd + 2) % 3;
                else { double best = 9; for (int k = 0; k < 3; k++) { int a = (k + 1) % 3, b = (k + 2) % 3; double t = turn(at[v] - at[N.to[a]], at[N.to[b]] - at[v]); if (t < best - 1e-9) best = t, N.a = a, N.b = b; } }
                N.kind = 1;
            }
            if (N.n == 4) N.kind = 2;
            if (N.kind == 1 && at[v].x == std::floor(at[v].x) && at[v].y == std::floor(at[v].y)) { // a corner of the grid
                V a = at[v] - at[N.to[N.a]], b = at[N.to[N.b]] - at[v];
                if (std::fabs(dot(a, b)) < 1e-9) {
                    bool rim = (at[v].x == 0 || at[v].x == w) && (at[v].y == 0 || at[v].y == h);
                    if (rim || (sharp && run((int)v, N.to[N.a]) > 1.7 && run((int)v, N.to[N.b]) > 1.7)) N.kind = 2;
                }
            }
        }
    }
    bool outline(int e) const { int j = across(e / 8, e & 7); return j < 0 || !like(p[e / 8], p[j]); }
    double run(int v, int u) const { // how far the edges go straight on from node v by node u
        V d = home[u] - home[v]; double l = len(d); d = d * (1 / l);
        for (int k = 0; k < 3; k++) {
            int next = -1; for (int j = 0; j < nd[u].n; j++) { V e = home[nd[u].to[j]] - home[u]; if (dot(e, d) > len(e) - 1e-9) next = nd[u].to[j]; }
            if (next < 0) break;
            l += len(home[next] - home[u]); u = next;
        }
        return l;
    }
    double bend(int v) const { const Node &N = nd[v]; return N.kind == 1 ? turn(at[v] - at[N.to[N.a]], at[N.to[N.b]] - at[v]) : 0; }
    void relax() {
        for (int t = 0; t < 12; t++) {
            double r = t < 6 ? .125 : .05; bool any = false;
            for (size_t v = 0; v < nd.size(); v++) {
                const Node &N = nd[v]; if (N.kind != 1 || N.still) continue;
                int a = N.to[N.a], b = N.to[N.b]; if (bend((int)v) < 1e-6 && bend(a) < 1e-6 && bend(b) < 1e-6) continue;
                auto cost = [&]() { V d = at[v] - home[v]; double q = dot(d, d); return bend((int)v) + bend(a) + bend(b) + q * q * 16; };
                V was = at[v], best = was; double least = cost() - 1e-6;
                for (int k = 0; k < 8; k++) { at[v] = was + V{(double)DX[k], (double)DY[k]} * (k & 1 ? r : r * .7071); double c = cost(); if (c < least) least = c - 1e-9, best = at[v]; }
                at[v] = best; if (best.x != was.x || best.y != was.y) any = true;
            }
            if (!any && t >= 6) break;
            if (!any) t = 5;
        }
    }
    V tip(int v, int e) const { const Node &N = nd[v]; return N.n == 3 && N.kind == 1 && N.e[N.a] != e && N.e[N.b] != e ? N.s : at[v]; } // where edge e ends
    V mid(int e) const { int a, b; ends(e / 8, e & 7, a, b); return (tip(a, e) + tip(b, e)) * .5; }
    void joints() { // where the third edge ends: on the curve of the other two
        for (size_t v = 0; v < nd.size(); v++) nd[v].s = at[v];
        for (int t = 0; t < 4; t++) for (size_t v = 0; v < nd.size(); v++) { Node &N = nd[v]; if (N.n == 3 && N.kind == 1) N.s = (mid(N.e[N.a]) + at[v] * 2 + mid(N.e[N.b])) * .25; }
    }

    struct Pen { // lines in a row are one; quadratic curves as cubic ones
        struct Seg { V a, c, b; bool curve; }; std::vector<Seg> g; V at{0, 0}; double area = 0;
        static bool on(V a, V b, V c) { return std::fabs(cross(b - a, c - b)) < 1e-7 && dot(b - a, c - b) >= 0; }
        void line(V b) {
            if (len(b - at) < 1e-9) return;
            area += cross(at, b) / 2; if (!g.empty() && !g.back().curve && on(g.back().a, at, b)) g.back().b = b; else g.push_back({at, at, b, false});
            at = b;
        }
        void quad(V c, V b) {
            if (on(at, c, b)) { line(b); return; }
            g.push_back({at, c, b, true}); area += cross(at, b) / 2 + cross(c - at, b - at) / 3; at = b;
        }
        static void num(std::string &d, V v) { char b[64]; double x = std::round(v.x * 1e4) / 1e4, y = std::round(v.y * 1e4) / 1e4; snprintf(b, sizeof b, "%.8g %.8g", x == 0 ? 0 : x, y == 0 ? 0 : y); d += b; }
        void close(std::string &d) {
            size_t n = g.size(); if (n < 2) return;
            if (!g[0].curve && !g[n - 1].curve && on(g[n - 1].a, g[0].a, g[0].b)) g[0].a = g[n - 1].a, n--;
            d += 'M'; num(d, g[0].a);
            for (size_t i = 0; i < n; i++) {
                const Seg &q = g[i]; if (!q.curve) { if (i + 1 < n) d += 'L', num(d, q.b); continue; } // (Z draws the last line)
                d += 'C'; num(d, q.a + (q.c - q.a) * (2 / 3.)); d += ' '; num(d, q.b + (q.c - q.b) * (2 / 3.)); d += ' '; num(d, q.b);
            }
            d += 'Z';
        }
    };
    void round(Pen &pen, int v, int e, int f) const { // past node v, from the middle of edge e to that of f
        const Node &N = nd[v]; int a = N.kind == 1 ? N.e[N.a] : -1, b = N.kind == 1 ? N.e[N.b] : -1; V to = mid(f);
        bool ea = e == a || e == b, fa = f == a || f == b;
        if (ea && fa && N.kind == 1) { if (N.n == 2) { pen.quad(at[v], to); return; } pen.quad((mid(e) + at[v]) * .5, N.s); pen.quad((at[v] + to) * .5, to); }
        else if (N.kind == 1 && N.n == 3) { if (ea) pen.quad((mid(e) + at[v]) * .5, N.s); else pen.line(N.s); if (fa) pen.quad((at[v] + to) * .5, to); else pen.line(to); }
        else pen.line(at[v]), pen.line(to);
    }
    void shapes() {
        int n = 0; for (int a : area) n = std::max(n, a + 1);
        std::vector<Item> all(n, Item{0, 0, "", 0}); std::vector<unsigned char> done((size_t)w * h, 0);
        for (int i = 0; i < w * h; i++) for (int s = 0; s < 8; s++) if (p[i] >> 24 && is_edge(i, s) && !(done[i] >> s & 1)) {
            Pen pen; int a = i, t = s; pen.at = mid(edge(i, s));
            do {
                done[a] |= 1 << t; int from, v, e = edge(a, t); ends(a, t, from, v);
                for (;;) { // the next edge of the shape round this node
                    t = (t + 1) & 7; if (!(t & 1) && !tied(a, t)) continue;
                    if (is_edge(a, t)) break;
                    a = across(a, t); t = (t + 4) & 7;
                }
                round(pen, v, e, edge(a, t));
            } while (a != i || t != s);
            Item &I = all[area[i]]; I.c = p[i]; pen.close(I.d); I.area += pen.area;
        }
        std::map<uint32_t, int> no;
        for (auto &I : all) if (!I.d.empty()) { auto f = no.emplace(I.c, (int)no.size()); I.no = f.first->second; items().push_back(std::move(I)); }
    }
};
} // namespace vpixel

// The picture as smooth shapes, an area of one colour each; sharp 0: no corners kept. = how many.
inline int32_t vp_trace(uintptr_t src, int32_t w, int32_t h, int32_t sharp) {
    vpixel::items().clear(); if (w < 1 || h < 1) return 0;
    vpixel::Art a; a.w = w; a.h = h; a.p = (const uint32_t *)src; a.sharp = sharp != 0;
    a.ties(); a.areas(); a.nodes(); a.relax(); a.joints(); a.shapes();
    return (int32_t)vpixel::items().size();
}
inline uint32_t vp_color(int32_t i) { return vpixel::items()[i].c; }
inline int32_t vp_color_no(int32_t i) { return vpixel::items()[i].no; } // 0 ..., in the order they come
inline double vp_area(int32_t i) { return vpixel::items()[i].area; }
inline int32_t vp_d(int32_t i) { return (int32_t)vpixel::items()[i].d.size(); } // its path text's length
inline void vp_text(int32_t i, char *dst) { const std::string &t = vpixel::items()[i].d; for (size_t k = 0; k < t.size(); k++) dst[k] = t[k]; }
#endif
