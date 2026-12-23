// vector_trace.h - outlines of pixel areas (PLANS/VECTOR-LAYERS.md): where a mask's pixels
// end, as loops along the pixel edges. native/rip_script.h uses it (flood fills, pasted
// pictures) and TOOLS/VECTOR-TRACE. DEV/vector/unit.cpp tests it.
#ifndef DRAW_VECTOR_TRACE_H
#define DRAW_VECTOR_TRACE_H
#include <stdint.h>
#include <cstddef>
#include <cstdint>
#include <cstdio>
#include <cstring>
#include <string>
#include <unordered_map>
#include <vector>

namespace vtrace {

struct P { int x, y; };
typedef std::vector<P> Loop;

// The loops round the pixels of box x0, y0 - x1, y1 (inclusive) for which in(x, y) is true:
// corners only, the inside on the right hand (outer loops clockwise on screen, holes the
// other way). Two pixels that touch by a corner only are two areas.
template <class In> void loops(int x0, int y0, int x1, int y1, In in, std::vector<Loop> &out) {
    int w = x1 - x0 + 2, h = y1 - y0 + 2; // corners
    if (w < 2 || h < 2) return;
    auto on = [&](int x, int y) { return x >= x0 && y >= y0 && x <= x1 && y <= y1 && in(x, y); };
    // sides that start at a corner: bit 0 right, 1 down, 2 left, 3 up
    std::vector<unsigned char> s((size_t)w * h, 0);
    for (int y = y0; y <= y1; y++) for (int x = x0; x <= x1; x++) {
        if (!in(x, y)) continue;
        int i = (y - y0) * w + (x - x0);
        if (!on(x, y - 1)) s[i] |= 1;
        if (!on(x + 1, y)) s[i + 1] |= 2;
        if (!on(x, y + 1)) s[i + w + 1] |= 4;
        if (!on(x - 1, y)) s[i + w] |= 8;
    }
    static const int dx[4] = {1, 0, -1, 0}, dy[4] = {0, 1, 0, -1};
    for (int i = 0; i < w * h; i++) while (s[i]) {
        Loop l;
        int at = i, d = 0;
        while (!(s[at] & (1 << d))) d++;
        int first = d, last = -1; // last: the side before's way
        do {
            if (d != last) { P p = {at % w + x0, at / w + y0}; l.push_back(p); last = d; }
            s[at] &= ~(1 << d);
            at += dx[d] + dy[d] * w;
            // right turn first: areas that meet at a corner stay apart
            int here = s[at] | (at == i ? 1 << first : 0), k = (d + 1) & 3, t = 0;
            while (t < 4 && !(here & (1 << k))) { k = (k + 3) & 3; t++; }
            if (t == 4 || (at == i && k == first)) break;
            d = k;
        } while (true);
        if (l.size() > 1 && last == first) l.erase(l.begin()); // (began in the middle of a side)
        if (l.size() > 2) out.push_back(l);
    }
}

// The same loops point by point, every unit step told, over a whole w x h picture. Where two pixels
// touch by a corner only: touch 1 joins them, 2 keeps them apart, 0 joins them if the pixels are the
// fewer ones round there (the smaller share of a 6 x 6 patch), so thin lines hold together.
template <class In> void steps(int w, int h, In in, int touch, std::vector<Loop> &out) {
    int W = w + 1; auto on = [&](int x, int y) { return x >= 0 && y >= 0 && x < w && y < h && in(x, y); };
    std::vector<unsigned char> s((size_t)W * (h + 1), 0);
    for (int y = 0; y < h; y++) for (int x = 0; x < w; x++) {
        if (!in(x, y)) continue;
        size_t i = (size_t)y * W + x;
        if (!on(x, y - 1)) s[i] |= 1;
        if (!on(x + 1, y)) s[i + 1] |= 2;
        if (!on(x, y + 1)) s[i + W + 1] |= 4;
        if (!on(x - 1, y)) s[i + W] |= 8;
    }
    auto joins = [&](int x, int y) {
        if (touch) return touch == 1;
        int n = 0, all = 0; for (int b = y - 3; b < y + 3; b++) for (int a = x - 3; a < x + 3; a++) if (a >= 0 && b >= 0 && a < w && b < h) { all++; n += in(a, b); }
        return n * 2 <= all;
    };
    static const int dx[4] = {1, 0, -1, 0}, dy[4] = {0, 1, 0, -1};
    for (size_t i = 0; i < s.size(); i++) while (s[i]) {
        Loop l; size_t at = i; int d = 0; while (!(s[at] & (1 << d))) d++;
        do {
            P p = {(int)(at % W), (int)(at / W)}; l.push_back(p); s[at] &= ~(1 << d);
            at = at + dx[d] + (ptrdiff_t)dy[d] * W;
            if (at == i && !(s[at] & (s[at] - 1)) ) { bool more = s[at] != 0; if (!more) break; }
            int two = 0; for (int k = 0; k < 4; k++) two += s[at] >> k & 1;
            if (!two) break;
            if (two > 1 || at == i) { // two ways on (or the start again): the corner's rule
                P q = {(int)(at % W), (int)(at / W)}; bool cornered = on(q.x - 1, q.y - 1) == on(q.x, q.y) && on(q.x, q.y - 1) == on(q.x - 1, q.y);
                int k = cornered && joins(q.x, q.y) ? (d + 3) & 3 : (d + 1) & 3;
                if (!(s[at] & (1 << k))) { if (at == i) break; int t = 0; while (!(s[at] & (1 << k)) && t++ < 4) k = (k + 1) & 3; }
                d = k;
            } else for (d = 0; !(s[at] & (1 << d)); d++) {}
        } while (true);
        out.push_back(l);
    }
}

// Loops as path text (M L Z, H and V told by L).
inline void path(const std::vector<Loop> &v, std::string &d) {
    char b[48];
    for (size_t i = 0; i < v.size(); i++) {
        for (size_t k = 0; k < v[i].size(); k++) {
            snprintf(b, sizeof b, k ? "L%d %d" : "M%d %d", v[i][k].x, v[i][k].y);
            d += b;
        }
        d += 'Z';
    }
}

inline std::string &text() { static std::string s; return s; }

// What vt_split / vt_cells found: a colour's pixels in a box (at: their label), or a plain box.
struct Area { uint32_t c; int x0, y0, x1, y1, no, row, label; };
struct Areas { int w; std::vector<int32_t> at; std::vector<Area> a; };
inline Areas &areas() { static Areas v; return v; }

} // namespace vtrace

// The outline of a 32 bit picture's pixels with an alpha of least or more, as path text: = its length.
inline int32_t vt_outline(uintptr_t src, int32_t w, int32_t h, int32_t least) {
    const uint32_t *p = (const uint32_t *)src; int x0 = w, y0 = h, x1 = -1, y1 = -1;
    for (int y = 0; y < h; y++) for (int x = 0; x < w; x++) if ((int)(p[(size_t)y * w + x] >> 24) >= least) { if (x < x0) x0 = x; if (x > x1) x1 = x; if (y < y0) y0 = y; y1 = y; }
    std::string &t = vtrace::text(); t.clear(); if (x1 < 0) return 0;
    std::vector<vtrace::Loop> l; vtrace::loops(x0, y0, x1, y1, [&](int x, int y) { return (int)(p[(size_t)y * w + x] >> 24) >= least; }, l);
    vtrace::path(l, t); return (int32_t)t.size();
}
// A 32 bit picture as the areas of one colour each, clear pixels in none: how many (vt_color, vt_color_no,
// vt_color_d tell them). apart 0: an area is all of a colour, in the order the colours turn up; 1: pixels
// that touch by a side.
inline int32_t vt_split(uintptr_t src, int32_t w, int32_t h, int32_t apart) {
    const uint32_t *p = (const uint32_t *)src; vtrace::Areas &v = vtrace::areas(); v.w = w; v.a.clear(); v.at.assign((size_t)w * h, -1);
    std::unordered_map<uint32_t, int> no; std::vector<size_t> todo;
    auto take = [&](size_t i, int k) { int x = (int)(i % w), y = (int)(i / w); vtrace::Area &a = v.a[k]; v.at[i] = k; if (x < a.x0) a.x0 = x; if (x > a.x1) a.x1 = x; if (y < a.y0) a.y0 = y; if (y > a.y1) a.y1 = y; };
    for (size_t i = 0; i < (size_t)w * h; i++) {
        uint32_t c = p[i]; if (!(c >> 24) || v.at[i] >= 0) continue;
        auto r = no.insert({c, (int)no.size()}); int k = apart ? (int)v.a.size() : r.first->second;
        if (k == (int)v.a.size()) { int x = (int)(i % w), y = (int)(i / w); v.a.push_back({c, x, y, x, y, r.first->second, 0, k}); }
        take(i, k); if (!apart) continue;
        todo.push_back(i);
        while (!todo.empty()) {
            size_t q = todo.back(); todo.pop_back(); int x = (int)(q % w);
            auto go = [&](size_t t) { if (v.at[t] < 0 && p[t] == c) { take(t, k); todo.push_back(t); } };
            if (x > 0) go(q - 1);
            if (x < w - 1) go(q + 1);
            if (q >= (size_t)w) go(q - w);
            if (q + w < (size_t)w * h) go(q + w);
        }
    }
    return (int32_t)v.a.size();
}
inline uint32_t vt_color(int32_t i) { return vtrace::areas().a[i].c; }
inline int32_t vt_color_no(int32_t i) { return vtrace::areas().a[i].no; } // which colour, 0 - n
// Area i as path text: = its length.
inline int32_t vt_color_d(int32_t i) {
    vtrace::Areas &v = vtrace::areas(); const vtrace::Area a = v.a[i]; std::vector<vtrace::Loop> l; std::string &t = vtrace::text(); t.clear();
    vtrace::loops(a.x0, a.y0, a.x1, a.y1, [&](int x, int y) { return v.at[(size_t)y * v.w + x] == a.label; }, l);
    vtrace::path(l, t); return (int32_t)t.size();
}

// A picture of cw x ch cells (text art) as boxes: a cell of whole stripes (a full or half block, a line, a
// blank with a background) is a box a stripe, one with the same stripe in the cells beside it; any other
// cell is a box of its commonest colour and, a run of such cells and a colour each, a path of the rest.
// vt_cell(i, k): 0 the row, 1 x, 2 y, 3 w, 4 h (w = 0: a path, vt_color_d); vt_color(i) its colour.
inline int32_t vt_cells(uintptr_t src, int32_t w, int32_t h, int32_t cw, int32_t ch) {
    const uint32_t *p = (const uint32_t *)src; vtrace::Areas &v = vtrace::areas(); v.w = w; v.a.clear(); v.at.assign((size_t)w * h, -1);
    if (cw < 1 || ch < 1) return 0;
    auto px = [&](int x, int y) { return p[(size_t)y * w + x]; };
    for (int r = 0; r * ch + ch <= h; r++) {
        std::vector<vtrace::Area> late; std::vector<size_t> open, next; int y0 = r * ch; std::unordered_map<uint32_t, size_t> run;
        auto box = [&](uint32_t c, int x, int y, int bw, int bh) {
            if (!(c >> 24)) return;
            for (size_t o : open) { vtrace::Area &a = v.a[o]; if (a.c == c && a.y0 == y && a.y1 == bh && a.x0 + a.x1 == x) { a.x1 += bw; next.push_back(o); return; } }
            next.push_back(v.a.size()); v.a.push_back({c, x, y, bw, bh, 1, r, 0});
        };
        for (int c = 0; c * cw + cw <= w; c++) {
            int x0 = c * cw; bool rows = true, cols = true; next.clear();
            for (int y = 0; y < ch; y++) for (int x = 0; x < cw; x++) { uint32_t q = px(x0 + x, y0 + y); if (q != px(x0, y0 + y)) rows = false; if (q != px(x0 + x, y0)) cols = false; }
            if (rows || cols) {
                int n = rows ? ch : cw, from = 0; run.clear();
                for (int k = 1; k <= n; k++) {
                    uint32_t q = rows ? px(x0, y0 + from) : px(x0 + from, y0);
                    if (k < n && q == (rows ? px(x0, y0 + k) : px(x0 + k, y0))) continue;
                    if (rows) box(q, x0, y0 + from, cw, k - from); else box(q, x0 + from, y0, k - from, ch);
                    from = k;
                }
            } else {
                std::unordered_map<uint32_t, int> n; uint32_t bg = px(x0, y0); int most = 0;
                for (int y = 0; y < ch; y++) for (int x = 0; x < cw; x++) { uint32_t q = px(x0 + x, y0 + y); int k = ++n[q]; if (k > most) { most = k; bg = q; } }
                bool under = bg >> 24 == 255; if (under) box(bg, x0, y0, cw, ch);
                for (int y = 0; y < ch; y++) for (int x = 0; x < cw; x++) {
                    uint32_t q = px(x0 + x, y0 + y); if (!(q >> 24) || (under && q == bg)) continue;
                    auto t = run.insert({q, late.size()}); if (t.second) late.push_back({q, x0 + x, y0 + y, x0 + x, y0 + y, 0, r, 0});
                    vtrace::Area &a = late[t.first->second]; int X = x0 + x, Y = y0 + y; if (X < a.x0) a.x0 = X; if (X > a.x1) a.x1 = X; if (Y < a.y0) a.y0 = Y; if (Y > a.y1) a.y1 = Y;
                    v.at[(size_t)Y * w + X] = (int32_t)(r * 65536 + t.first->second); a.label = v.at[(size_t)Y * w + X];
                }
            }
            open.swap(next);
        }
        v.a.insert(v.a.end(), late.begin(), late.end());
    }
    return (int32_t)v.a.size();
}
inline int32_t vt_cell(int32_t i, int32_t k) {
    const vtrace::Area &a = vtrace::areas().a[i];
    switch (k) { case 0: return a.row; case 1: return a.x0; case 2: return a.y0; case 3: return a.no ? a.x1 : 0; default: return a.no ? a.y1 : 0; }
}
inline void vt_text(char *dst) { std::string &t = vtrace::text(); for (size_t i = 0; i < t.size(); i++) dst[i] = t[i]; }
#endif
