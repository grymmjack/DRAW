// rip_compile.h - a picture in 16 colours as the RIPscrip commands that draw it again, pixel for
// pixel (included by rip_script.h; TOOLS/RIP-LAYER RIPL_compile%). Each candidate for an area - a bar,
// an ellipse, a flood, its outline as a polygon with more or fewer corners - is drawn by the
// interpreter itself and the cheapest one taken: its bytes + what putting its mistakes right costs.
// Pixels something later draws anyway are no mistake. Thin things are lines and polylines, 8x8
// letters are text, RIPscrip's fill patterns are found. What still differs at the end is drawn
// over with lines until nothing does. Two orders are tried (areas first / lines first, which lets
// floods in); the shorter wins. DEV/vector/unit.cpp tests it.
#ifndef DRAW_RIP_COMPILE_H
#define DRAW_RIP_COMPILE_H
#include <unordered_map>

namespace rips {

// The pixels line() lays, solid, 1 wide, till f says no. false = it did.
template <class F> inline bool walk(int x1, int y1, int x2, int y2, F f) {
    int dx = abs(x2 - x1), dy = abs(y2 - y1);
    if (!dx || !dy) { for (int y = std::min(y1, y2); y <= std::max(y1, y2); y++) for (int x = std::min(x1, x2); x <= std::max(x1, x2); x++) if (!f(x, y)) return false; return true; }
    if (y1 >= y2) { std::swap(x1, x2); std::swap(y1, y2); }
    bool level = dx >= dy; int side = x1 > x2 ? -1 : 1, step = level ? side : 1, along = level ? x1 : y1, fix = level ? y1 : x1;
    int longer = level ? dx : dy, shorter = level ? dy : dx, whole = longer / shorter, up = longer % shorter, down = shorter * 2, err = up - down;
    up *= 2; int start = whole * step / 2 + step, end = start;
    if (!up && !(whole & 1)) start -= step;
    if (whole & 1) err += shorter;
    auto lay = [&](int n) { for (int k = 0; k != n; k += step) if (level ? !f(along + k, fix) : !f(fix, along + k)) return false; along += n; fix += level ? 1 : side; return true; };
    if (!lay(start)) return false;
    for (int i = 0; i < shorter - 1; i++) { int n = whole * step; err += up; if (err > 0) { n += step; err -= down; } if (!lay(n)) return false; }
    return lay(end);
}

struct Maker {
    double tries;                             // pixels left to look at for better corners
    int w, h, col, fc, fk;                    // the colour, fill colour and pattern in force (-1: not known)
    std::vector<unsigned char> T, px, want;   // the picture; what is drawn so far; what the lines are to cover
    std::vector<unsigned short> cls;          // colour + 16 * pattern (1 = solid)
    std::vector<int> due;                     // when a pixel is drawn for good: 0 = already, or its area's turn; thin = last
    std::string o;
    static std::string m(int v, int n = 2) { std::string s; for (int i = 0; i < n; i++) { s.insert(s.begin(), "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ"[v % 36]); v /= 36; } return s; }
    static std::string xy(int x, int y) { return m(x) + m(y); }
    void draw(const std::string &c) { Args a = {c.data() + 1, c.data() + c.size(), true}; one(0, c[0], a); }
    void put(const std::string &c) { o += '|'; o += c; draw(c); }
    void colour(int c) { if (c != col) { col = c; put("c" + m(c)); } }
    void fill(int k, int c) { if (c != fc || k != fk) { fc = c; fk = k; put(style(k, c)); } }
    std::vector<uint64_t> own; // the picture's own patterns, k = 12 on
    std::string style(int k, int c) { if (k < 12) return "S" + m(k) + m(c); std::string s = "s"; for (int y = 7; y >= 0; y--) s += m(int(own[k - 12] >> (8 * y) & 255)); return s + m(c); }
    void mine(std::map<uint64_t, uint32_t> &tiles) { // 8 x 8 tiles of a colour and 0 that come up often: their pattern -> which colours
        std::map<std::pair<uint64_t, int>, int> n; std::map<int, std::pair<uint64_t, int> > at;
        for (int y = 0; y + 8 <= h; y += 8) for (int x = 0; x + 8 <= w; x += 8) {
            uint64_t v = 0; int c = 0; bool ok = true;
            for (int i = 0; i < 64 && ok; i++) { int t = T[(size_t)(y + (i >> 3)) * w + x + (i & 7)]; v = v << 1 | (t != 0); if (t) { if (c && t != c) ok = false; c = t; } }
            if (ok && c && v != ~(uint64_t)0) at[y * w + x] = std::make_pair(v, c);
        }
        for (auto &e : at) { // (going on to the right and down: an edge does only one of them)
            auto r = at.find(e.first + 8), d = at.find(e.first + 8 * w);
            if (r != at.end() && d != at.end() && r->second == e.second && d->second == e.second) n[e.second]++;
        }
        for (auto &e : n) if (e.second >= 2) { tiles[e.first.first] |= 1u << e.first.second; }
    }

    struct Area { int x0, y0, x1, y1, cls, n, size; bool hole; std::vector<int> px; };
    std::vector<Area> areas;

    // Mistakes in the box, as what drawing them over costs. turn: areas after this one are not drawn yet.
    double wrong(int x0, int y0, int x1, int y1, int turn) {
        const std::vector<unsigned char> &p = st().px; double lev = 0, up = 0;
        auto bad = [&](size_t i) { return p[i] != T[i] && due[i] <= turn; };
        for (int y = y0; y <= y1; y++) for (int x = x0, r = 0; x <= x1 + 1; x++) { if (x <= x1 && bad((size_t)y * w + x)) r++; else { if (r) lev += r > 1 ? 10 : 6; r = 0; } }
        if (lev == 0) return 0;
        for (int x = x0; x <= x1; x++) for (int y = y0, r = 0; y <= y1 + 1; y++) { if (y <= y1 && bad((size_t)y * w + x)) r++; else { if (r) up += r > 1 ? 10 : 6; r = 0; } }
        return std::min(lev, up);
    }

    void classes() { // every pixel's colour, or the pattern it lies in
        State &s = st(); size_t n = T.size(); cls.resize(n); bool has[16] = {0};
        for (size_t i = 0; i < n; i++) { cls[i] = T[i] + 16; has[T[i]] = true; }
        std::vector<int> sum((size_t)(w + 1) * (h + 1)); std::vector<unsigned char> in(n); std::vector<int> edge, next;
        std::map<uint64_t, uint32_t> tiles; mine(tiles); std::vector<uint32_t> which(12, 0xFFFE); own.clear();
        for (int k = 1; k < 12; k++) { draw(style(k, 1)); uint64_t v = 0; for (int y = 0; y < 8; y++) v = v << 8 | s.fpat[y]; tiles.erase(v); }
        for (auto &e : tiles) if (own.size() < 60) { own.push_back(e.first); which.push_back(e.second); }
        for (int k = 2; k < (int)which.size(); k++) for (int c = 1; c < 16; c++) if (has[c] && (which[k] >> c & 1)) {
            draw(style(k, c)); unsigned char f[8]; memcpy(f, s.fpat, 8);
            auto is = [&](int x, int y) { int t = T[(size_t)y * w + x]; return t == ((f[y & 7] >> (7 - (x & 7))) & 1 ? c : 0); };
            for (int y = 0; y < h; y++) for (int x = 0, r = 0; x < w; x++) { r += is(x, y); sum[(size_t)(y + 1) * (w + 1) + x + 1] = sum[(size_t)y * (w + 1) + x + 1] + r; }
            std::fill(in.begin(), in.end(), 0); edge.clear(); bool any = false;
            for (int y = 0; y + 8 <= h; y++) for (int x = 0; x + 8 <= w; x++) {
                size_t a = (size_t)y * (w + 1) + x, b = a + (size_t)8 * (w + 1);
                if (sum[b + 8] - sum[b] - sum[a + 8] + sum[a] != 64) continue;
                any = true; for (int v = 0; v < 8; v++) for (int u = 0; u < 8; u++) in[(size_t)(y + v) * w + x + u] = 1;
            }
            if (!any) continue;
            for (size_t i = 0; i < n; i++) if (in[i]) edge.push_back((int)i);
            for (int g = 0; g < 6; g++) { // (its ragged edge)
                next.clear();
                for (int i : edge) { int x = i % w, y = i / w, q[4][2] = {{x - 1, y}, {x + 1, y}, {x, y - 1}, {x, y + 1}};
                    for (auto &e : q) if (e[0] >= 0 && e[1] >= 0 && e[0] < w && e[1] < h && !in[(size_t)e[1] * w + e[0]] && is(e[0], e[1])) { in[(size_t)e[1] * w + e[0]] = 1; next.push_back(e[1] * w + e[0]); } }
                edge.swap(next);
            }
            for (size_t i = 0; i < n; i++) if (in[i] && cls[i] < 32) cls[i] = c + 16 * k;
        }
    }

    void find() { // the areas (what a 3 x 3 block of one class fits in); the rest is thin
        size_t n = T.size(); std::vector<unsigned char> core(n, 0), seen(n, 0);
        for (int y = 0; y + 3 <= h; y++) for (int x = 0; x + 3 <= w; x++) {
            size_t i = (size_t)y * w + x; int c = cls[i]; bool ok = true;
            for (int v = 0; v < 3 && ok; v++) for (int u = 0; u < 3; u++) if (cls[i + (size_t)v * w + u] != c) { ok = false; break; }
            if (ok) for (int v = 0; v < 3; v++) for (int u = 0; u < 3; u++) core[i + (size_t)v * w + u] = 1;
        }
        std::vector<int> todo; std::vector<unsigned char> out;
        for (size_t s = 0; s < n; s++) if (core[s] && !seen[s]) {
            Area a; a.cls = cls[s]; a.x0 = w; a.y0 = h; a.x1 = a.y1 = -1; todo.assign(1, (int)s); seen[s] = 1;
            while (!todo.empty()) {
                int i = todo.back(), x = i % w, y = i / w; todo.pop_back(); a.px.push_back(i);
                a.x0 = std::min(a.x0, x); a.x1 = std::max(a.x1, x); a.y0 = std::min(a.y0, y); a.y1 = std::max(a.y1, y);
                int q[4] = {x ? i - 1 : -1, x < w - 1 ? i + 1 : -1, y ? i - w : -1, y < h - 1 ? i + w : -1};
                for (int e : q) if (e >= 0 && core[e] && !seen[e] && cls[e] == a.cls) { seen[e] = 1; todo.push_back(e); }
            }
            a.n = (int)a.px.size(); a.size = a.n; a.hole = false; holes(a, out); areas.push_back(a);
        }
        std::stable_sort(areas.begin(), areas.end(), [](const Area &a, const Area &b) { return a.size > b.size; });
        due.assign(n, 1 << 30); for (size_t k = 0; k < areas.size(); k++) for (int i : areas[k].px) due[i] = (int)k + 1;
    }
    // The area with its holes filled, in a box of its own with a border of 1; its size with them.
    void holes(Area &a, std::vector<unsigned char> &f) {
        int bw = a.x1 - a.x0 + 3, bh = a.y1 - a.y0 + 3; f.assign((size_t)bw * bh, 1); std::vector<unsigned char> own((size_t)bw * bh, 0);
        for (int i : a.px) own[(size_t)(i / w - a.y0 + 1) * bw + i % w - a.x0 + 1] = 1;
        std::vector<int> todo(1, 0); f[0] = 0; int n = bw * bh, left = n - 1;
        while (!todo.empty()) {
            int i = todo.back(), x = i % bw; todo.pop_back(); int q[4] = {x ? i - 1 : -1, x < bw - 1 ? i + 1 : -1, i - bw, i + bw};
            for (int e : q) if (e >= 0 && e < n && f[e] && !own[e]) { f[e] = 0; left--; todo.push_back(e); }
        }
        a.size = left; a.hole = left > a.n;
    }

    void area(const Area &a, int turn) {
        State &s = st(); int c = a.cls & 15, k = a.cls >> 4, x0 = std::max(0, a.x0 - 1), y0 = std::max(0, a.y0 - 1), x1 = std::min(w - 1, a.x1 + 1), y1 = std::min(h - 1, a.y1 + 1), bw = x1 - x0 + 1;
        for (int i : a.px) due[i] = turn;
        double least = wrong(x0, y0, x1, y1, turn); if (least == 0) return; // (it is there: the background, or drawn along with another)
        std::vector<unsigned char> was((size_t)bw * (y1 - y0 + 1)); std::vector<std::string> best;
        for (int y = y0; y <= y1; y++) memcpy(&was[(size_t)(y - y0) * bw], &s.px[(size_t)y * w + x0], bw);
        auto back = [&]() { for (int y = y0; y <= y1; y++) memcpy(&s.px[(size_t)y * w + x0], &was[(size_t)(y - y0) * bw], bw); };
        int edge = k == 1 ? c : 0, ofc = s.fcol, oc = s.color; unsigned char of[8]; memcpy(of, s.fpat, 8);
        draw(style(k, c)); s.color = edge;
        auto see = [&](const std::vector<std::string> &t) { // true: the best so far
            double b = 0; bool is = false; for (const std::string &q : t) { b += q.size() + 1 + (q[0] != 'B' && q[0] != 'F' && edge != col ? 4 : 0); if (b >= least) return false; }
            for (const std::string &q : t) draw(q);
            b += wrong(x0, y0, x1, y1, turn); if (b < least) { least = b; best = t; is = true; }
            back(); return is;
        };
        int l = w, t0 = h, r = -1, b0 = -1; std::vector<Pt> rim; // (a pattern's own pixels: how far its 0s go nobody sees)
        { int row = -1; std::map<int, std::pair<int, int> > rows; for (int i : a.px) if (T[i] == c) { int x = i % w, y = i / w; auto q = rows.insert(std::make_pair(y, std::make_pair(x, x))).first; q->second.first = std::min(q->second.first, x); q->second.second = std::max(q->second.second, x); }
          for (auto &q : rows) { l = std::min(l, q.second.first); r = std::max(r, q.second.second); if (row < 0) t0 = q.first; b0 = row = q.first; }
          auto turn = [&](const Pt &p) { while (rim.size() > 1) { const Pt &u = rim[rim.size() - 2], &v = rim.back(); if ((v.x - u.x) * (p.y - u.y) - (v.y - u.y) * (p.x - u.x) < 0) break; rim.pop_back(); } rim.push_back(p); };
          for (auto &q : rows) { Pt p = {(double)q.second.first, (double)q.first}; turn(p); }
          std::vector<Pt> one = rim; rim.clear(); for (auto q = rows.rbegin(); q != rows.rend(); ++q) { Pt p = {(double)q->second.second, (double)q->first}; turn(p); }
          rim.insert(rim.begin(), one.begin(), one.end()); }
        see(std::vector<std::string>(1, "B" + xy(l, t0) + xy(r, b0)));
        if (rim.size() < 60) { std::string d; for (const Pt &p : rim) d += xy((int)p.x, (int)p.y); see(std::vector<std::string>(1, "p" + m((int)rim.size()) + d)); }
        { // a flood: everything around it is one colour on the screen, and that is not in it
            int b = -1; bool ok = true; for (int i : a.px) {
                int x = i % w, y = i / w, q[4] = {x ? i - 1 : -1, x < w - 1 ? i + 1 : -1, y ? i - w : -1, y < h - 1 ? i + w : -1};
                for (int e : q) if (e >= 0 && due[e] != turn) { if (b < 0) b = s.px[e]; if (s.px[e] != b) { ok = false; break; } }
                if (!ok) break;
            }
            if (b < 0) b = 15;
            if (ok) for (int i : a.px) if (s.px[i] == b) { ok = false; break; }
            if (ok) see(std::vector<std::string>(1, "F" + xy(a.px[0] % w, a.px[0] / w) + m(b)));
        }
        int rx = (r - l) / 2, ry = (b0 - t0) / 2;
        for (int e = 0; e < 4; e++) see(std::vector<std::string>(1, "o" + xy(l + rx, t0 + ry) + xy(rx + (e & 1), ry + (e >> 1))));
        std::vector<unsigned char> f, mask((size_t)w * h, 0); Area t = a; holes(t, f); int fw = a.x1 - a.x0 + 3;
        for (int fills = 1; fills >= (a.hole ? 0 : 1); fills--) { // with its holes filled, and with them
            for (int y = a.y0; y <= a.y1; y++) for (int x = a.x0; x <= a.x1; x++) mask[(size_t)y * w + x] = fills ? f[(size_t)(y - a.y0 + 1) * fw + x - a.x0 + 1] : 0;
            if (!fills) for (int i : a.px) mask[i] = 1;
            static const double tol[7] = {.1, .5, .75, 1, 1.5, 2.5, 4}; std::string last;
            for (double q : tol) {
                std::string l; polygons(a.x0, a.y0, a.x1, a.y1, mask, w, q, "", l); if (l == last) continue;
                last = l; std::vector<std::string> v; const char *p = l.c_str();
                while (*p) {
                    char *e; int n = (int)strtol(p, &e, 10); std::string d; int px = 0, py = 0;
                    for (int i = 0; i < n; i++) { px = (int)strtol(e, &e, 10); py = (int)strtol(e, &e, 10); d += xy(px, py); }
                    p = strchr(e, '\n'); p = p ? p + 1 : e + strlen(e); v.push_back("p" + m(n) + d);
                }
                see(v);
            }
        }
        if (best.size() == 1 && best[0][0] == 'p' && best[0].size() < 100) { // its corners a pixel to a side, while that helps
            auto v = [](char c) { return c <= '9' ? c - '0' : c - 'A' + 10; };
            for (bool on = true; on;) { on = false;
                for (size_t i = 3; i < best[0].size() && least > best[0].size() + 10; i += 4) for (int d = 0; d < 9 && tries > 0; d++) if (d != 4) {
                    std::vector<std::string> t = best; const std::string &q = best[0]; tries -= (double)bw * (y1 - y0 + 1) + 2000;
                    int px = v(q[i]) * 36 + v(q[i + 1]) + d % 3 - 1, py = v(q[i + 2]) * 36 + v(q[i + 3]) + d / 3 - 1;
                    if (px < x0 || py < y0 || px > x1 || py > y1) continue;
                    t[0].replace(i, 4, xy(px, py)); if (see(t)) on = true;
                } }
        }
        s.color = oc; s.fcol = ofc; memcpy(s.fpat, of, 8);
        if (best.empty()) return;
        fill(k, c); for (const std::string &q : best) { if (q[0] != 'B' && q[0] != 'F') colour(edge); put(q); }
    }

    // 8x8 letters: a cell that holds exactly one, next to others.
    void letters8() {
        State &s = st(); std::unordered_map<uint64_t, int> g; const unsigned char *f = glyphs();
        for (int c = 126; c > 32; c--) { uint64_t v = 0; for (int y = 0; y < 8; y++) v = v << 8 | f[c * 8 + y]; if (v) g[v] = c; }
        std::vector<uint64_t> cell((size_t)w * h); bool has[16] = {0}; for (unsigned char t : T) has[t] = true;
        for (int c = 0; c < 16; c++) if (has[c]) {
            std::vector<unsigned char> row((size_t)w * h, 0);
            for (int y = 0; y < h; y++) { unsigned v = 0; for (int x = w - 1; x >= 0; x--) { v = v >> 1 | (T[(size_t)y * w + x] == c ? 128 : 0); row[(size_t)y * w + x] = (unsigned char)v; } }
            auto at = [&](int x, int y) { if (x + 8 > w) return 0; uint64_t v = 0; for (int r = 0; r < 8; r++) v = v << 8 | row[(size_t)(y + r) * w + x]; if (!v) return 32; auto q = g.find(v); return q == g.end() ? 0 : q->second; };
            for (int y = 0; y + 8 <= h; y++) for (int x = 0; x + 8 <= w; x++) {
                int k = at(x, y); if (k <= 32) continue;
                std::string t; int bits = 0; bool todo = false;
                for (int u = x; (k = at(u, y)) != 0; u += 8) t += (char)k;
                while (t.size() && t[t.size() - 1] == ' ') t.erase(t.size() - 1);
                for (size_t i = 0; i < t.size(); i++) { if (strchr(" -_|=.,':;\"`~!", t[i])) continue; for (int r = 0; r < 8; r++) for (int b = 0; b < 8; b++) bits += (f[(unsigned char)t[i] * 8 + r] >> b) & 1; }
                if (bits < 9) continue;
                for (size_t i = 0; i < t.size() * 8 && !todo; i++) for (int r = 0; r < 8; r++) { size_t q = (size_t)(y + r) * w + x + i; if (T[q] == c && s.px[q] != c) { todo = true; break; } }
                if (!todo) continue;
                std::string e; for (char q : t) { if (q == '!' || q == '\\' || q == '|') e += '\\'; e += q; }
                colour(c); o += "|@" + xy(x, y) + e; draw("@" + xy(x, y) + t); x += (int)t.size() * 8 - 1;
            }
        }
    }

    // What want has of colour c, drawn over with lines that only touch pixels of that colour.
    void lines(int c) {
        std::vector<int> list; size_t n = T.size(); for (size_t i = 0; i < n; i++) if (want[i] && T[i] == c) list.push_back((int)i);
        if (list.empty()) return;
        auto wants = [&](int x, int y) { return x >= 0 && y >= 0 && x < w && y < h && want[(size_t)y * w + x] && T[(size_t)y * w + x] == c; };
        auto may = [&](int x, int y) { return x >= 0 && y >= 0 && x < w && y < h && T[(size_t)y * w + x] == c; };
        static const int D[8][2] = {{1, 0}, {0, 1}, {-1, 0}, {0, -1}, {1, 1}, {-1, 1}, {-1, -1}, {1, -1}};
        std::vector<unsigned char> seen(n, 0); std::vector<int> todo, all;
        for (int s0 : list) if (!seen[s0] && want[s0]) { // rings: an ellipse that touches nothing else
            int x0 = w, y0 = h, x1 = -1, y1 = -1; todo.assign(1, s0); seen[s0] = 1; int cnt = 0;
            while (!todo.empty()) { int i = todo.back(), x = i % w, y = i / w; todo.pop_back(); cnt++; x0 = std::min(x0, x); x1 = std::max(x1, x); y0 = std::min(y0, y); y1 = std::max(y1, y);
                for (auto &d : D) if (wants(x + d[0], y + d[1]) && !seen[(size_t)(y + d[1]) * w + x + d[0]]) { seen[(size_t)(y + d[1]) * w + x + d[0]] = 1; todo.push_back((y + d[1]) * w + x + d[0]); } }
            int rx = (x1 - x0) / 2, ry = (y1 - y0) / 2, cx = x0 + rx, cy = y0 + ry; if (rx < 2 || ry < 2 || cnt < 8) continue;
            for (int k = 0; k < 2; k++) { // (|C takes its height from its width)
                int r2 = k ? ry : (int)(rx * ASPECT); bool ok = true; int got = 0; if (!k && r2 != ry) continue;
                around(rx, r2, 0, 360, [&](int x, int y) { if (!may(cx + x, cy + y)) ok = false; else got += wants(cx + x, cy + y); });
                if (!ok || got < 8 || got * 2 < cnt) continue;
                colour(c); put(k ? "O" + xy(cx, cy) + "00A0" + xy(rx, ry) : "C" + xy(cx, cy) + m(rx));
                around(rx, r2, 0, 360, [&](int x, int y) { want[(size_t)(cy + y) * w + cx + x] = 0; }); break;
            }
        }
        bool more = true;
        for (int pass = 0; more; pass++) { more = false; for (int s0 : list) {
            if (!want[s0]) continue;
            int x = s0 % w, y = s0 / w, near_ = 0; for (auto &d : D) near_ += wants(x + d[0], y + d[1]);
            more = true; if (!pass && near_ > 1) continue; // (ends first)
            std::vector<int> pts(1, s0); want[s0] = 0;
            while (pts.size() < 500) { // the furthest pixel along the way that one line gets to
                std::vector<int> way; int u = x, v = y, pd = -1;
                while (way.size() < 700) {
                    int q = -1; if (pd >= 0 && wants(u + D[pd][0], v + D[pd][1])) q = pd;
                    for (int d = 0; d < 8 && q < 0; d++) if (wants(u + D[d][0], v + D[d][1])) q = d;
                    if (q < 0) break;
                    u += D[q][0]; v += D[q][1]; pd = q; way.push_back(v * w + u); want[(size_t)v * w + u] = 0;
                }
                if (way.empty()) break;
                for (int i : way) want[i] = 1;
                int far_ = (int)way.size() - 1; while (far_ > 0 && !walk(x, y, way[far_] % w, way[far_] / w, may)) far_--;
                int e = way[far_]; walk(x, y, e % w, e / w, [&](int a, int b) { want[(size_t)b * w + a] = 0; return true; });
                x = e % w; y = e / w; pts.push_back(e);
            }
            colour(c);
            if (pts.size() == 1) put("X" + xy(x, y));
            else if (pts.size() == 2) put("L" + xy(pts[0] % w, pts[0] / w) + xy(pts[1] % w, pts[1] / w));
            else { std::string d; for (int i : pts) d += xy(i % w, i / w); put("l" + m((int)pts.size()) + d); }
        } }
    }
    void over(bool thin) { // lines for everything that is wrong (thin: for the thin things only)
        const std::vector<unsigned char> &p = st().px; want.assign(T.size(), 0); int n[16] = {0};
        for (size_t i = 0; i < T.size(); i++) if (p[i] != T[i] && (!thin || due[i] == 1 << 30)) { want[i] = 1; n[T[i]]++; }
        int from = std::max(0, col); for (int k = 0; k < 16; k++) { int c = (from + k) & 15; if (n[c]) lines(c); }
    }

    std::string make(bool first) { // first: the lines before the areas
        State &s = st(); int pal[16]; memcpy(pal, s.pal, sizeof pal); fresh(w, h, true); memcpy(s.pal, pal, sizeof pal);
        o.clear(); col = fc = fk = -1; tries = 6e7; std::vector<int> keep = due;
        if (first) { letters8(); over(true); for (int &d : due) if (d == 1 << 30) d = 0; }
        for (size_t k = 0; k < areas.size(); k++) area(areas[k], (int)k + 1);
        if (!first) letters8();
        due = keep; over(false); return o;
    }
};
inline std::string &made() { static std::string s; return s; }
inline std::vector<unsigned char> &goal() { static std::vector<unsigned char> s; return s; }
} // namespace rips

// The 32 bit picture src in the 16 colours in force (rip_setpal), what is see-through in colour 0:
// its commands go to rip_text 6. Returns their length.
inline int32_t rip_compile(uintptr_t src, int32_t w, int32_t h) {
    using namespace rips; const uint32_t *p = (const uint32_t *)src; Maker k; k.w = w; k.h = h; k.T.resize((size_t)w * h); std::map<uint32_t, int> known;
    for (size_t i = 0; i < k.T.size(); i++) { uint32_t c = p[i]; if (c >> 24 < 128) { k.T[i] = 0; continue; } c |= 0xFF000000u; auto f = known.find(c); if (f == known.end()) f = known.insert(std::make_pair(c, nearest(c, false).idx)).first; k.T[i] = (unsigned char)f->second; }
    State &s = st(); int pal[16]; memcpy(pal, s.pal, sizeof pal); fresh(w, h, true); memcpy(s.pal, pal, sizeof pal);
    k.classes(); k.find(); goal() = k.T;
    std::string a = k.make(false), b = k.make(true); made() = b.size() < a.size() ? b : a; return (int32_t)made().size();
}
// How many pixels a whole .rip file draws otherwise than the picture compiled last.
inline int32_t rip_compile_wrong(const char *t, int32_t len, int32_t w, int32_t h) {
    using namespace rips; fresh(w, h, true); feed(t, t + len, false); int32_t n = 0; const State &s = st();
    if (goal().size() != s.px.size()) return -1;
    for (size_t i = 0; i < s.px.size(); i++) n += s.px[i] != goal()[i];
    return n;
}
#endif
