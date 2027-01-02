// igs_compile.h - a picture as the IGS commands that draw it again, pixel for pixel (TOOLS/IGS-LAYER IGSL_compile%).
//   the colors   the picture's commonest, each the nearest the ST has; the commonest of all is the empty screen
//   the order    from the color with the most pixels to the one with the fewest: what comes later may be drawn over
//   the shapes   from the top down: the box, the filled polygon or the line that puts the most new pixels on the screen for
//                its bytes. Dithers: up to seven patterns the file brings itself (X 7, Instant Graphics 2.18), none of
//                the ST's by number: DRAW's may have other dots, and the picture must be the same there
//   hidden       (if asked for) every pen has the first color while it is drawn, the real ones come last: it is there at once
//   no ties      a side or a line that passes exactly between two pixels may be rounded either way (SyncTERM's went the other
//                way in 14 pixels of a picture): such ones are not used
//   at the end   the file is run and compared. Shorter as the ST's screen memory (X 11, 32000 bytes: IG 2.20 and later)?
//                Then that.
// Nothing here looks at another program's output. DEV/vector/unit.cpp tests it.
#ifndef DRAW_IGS_COMPILE_H
#define DRAW_IGS_COMPILE_H
#include "igs_edit.h"
#include <map>

namespace igs {

struct Compiler {
    int w, h, res; std::vector<unsigned char> T, need; std::vector<int> rank; // the picture (registers); still to be drawn; when a register is drawn
    std::string out, line; int px, py, left, now; // the file, its line; the draw-to point (-1: none); pixels to go; the rank being drawn
    std::vector<int> lx, rx;                      // the run of pixels that may be drawn a pixel is in (-1: none)
    double work;                                  // pixels it may still look at: after that it stops looking for better ones

    bool may(int x, int y) const { return rank[T[(size_t)y * w + x]] >= now; }
    void end() { if (!line.empty()) { out += "G#" + line + "\r\n"; line.clear(); } }
    void add(const std::string &c) { if (!line.empty() && line.size() + c.size() > 76) end(); line += c; }
    static std::string n(int v) { return std::to_string(v); }
    void to(int x0, int y0, int x1, int y1) { // a line; it goes on from the last one in the same file line
        std::string d = "D>" + n(x1) + "," + n(y1) + ":";
        if (px == x0 && py == y0 && !line.empty() && line.size() + d.size() <= 76) line += d; else add("L>" + n(x0) + "," + n(y0) + "," + n(x1) + "," + n(y1) + ":");
        px = x1; py = y1;
    }
    void got(int x, int y) { unsigned char &q = need[(size_t)y * w + x]; if (q) { q = 0; left--; } }
    template <class F> static bool walk(int x0, int y0, int x1, int y1, F f) { // the pixels of thin()
        if (x0 > x1) { std::swap(x0, x1); std::swap(y0, y1); }
        int dx = x1 - x0, dy = abs(y1 - y0), up = y1 < y0 ? -1 : 1, k = std::max(dx, dy), e = -k, a = 2 * std::min(dx, dy), b = 2 * k;
        for (int x = x0, y = y0; k >= 0; k--) { if (!f(x, y)) return false; e += a; if (dx >= dy) x++; else y += up; if (e >= 0) { e -= b; if (dx >= dy) y += up; else x++; } }
        return true;
    }
    static bool tied(int x0, int y0, int x1, int y1) { // a pixel of this line is as near as its neighbour
        int a = abs(x1 - x0), b = abs(y1 - y0), g = a, t = b; while (t) { int q = g % t; g = t; t = q; }
        return g && std::min(a, b) && std::max(a, b) / g % 2 == 0;
    }
    int worth(int x0, int y0, int x1, int y1) { int c = 0; if (x1 < 0 || y1 < 0 || x1 >= w || y1 >= h) return -1; work--; if (tied(x0, y0, x1, y1)) return -1; return walk(x0, y0, x1, y1, [&](int x, int y) { if (!may(x, y)) return false; c += need[(size_t)y * w + x]; return true; }) ? c : -1; }

    void runs() { for (int y = 0; y < h; y++) { int from = -1; for (int x = 0; x <= w; x++) { bool ok = x < w && may(x, y); if (ok && from < 0) from = x; if (!ok) { for (int k = from < 0 ? x : from; k < x; k++) { lx[(size_t)y * w + k] = from; rx[(size_t)y * w + k] = x - 1; } if (x < w) lx[(size_t)y * w + x] = rx[(size_t)y * w + x] = -1; from = -1; } } } }
    int fresh_in(int x0, int x1, int y) const { int c = 0; for (const unsigned char *q = &need[(size_t)y * w + x0], *e = q + (x1 - x0); q <= e; q++) c += *q; return c; }

    struct Box { int x0, y0, x1, y1, n; };
    Box boxed(int x, int y) { // the box down from there that draws the most
        Box best = {x, y, x, y, 0}; int a = 0, b = w - 1, sum = 0;
        for (int d = y; d < h && lx[(size_t)d * w + x] >= 0; d++) {
            int p = std::max(a, lx[(size_t)d * w + x]), q = std::min(b, rx[(size_t)d * w + x]);
            if (p != a || q != b) { a = p; b = q; if ((long)(b - a + 1) * (h - y) <= best.n) break; sum = 0; for (int i = y; i < d; i++) sum += fresh_in(a, b, i); work -= (d - y) * .1; }
            sum += fresh_in(a, b, d); work -= .1; if (sum > best.n) { Box q2 = {a, y, b, d, sum}; best = q2; }
        }
        // (no wider than what is new in it)
        auto col = [&](int c) { for (int i = best.y0; i <= best.y1; i++) if (need[(size_t)i * w + c]) return true; return false; };
        while (best.x0 < best.x1 && !col(best.x0)) best.x0++;
        while (best.x1 > best.x0 && !col(best.x1)) best.x1--;
        return best;
    }
    // Where the side from a to b crosses row y, as polyfill() has it.
    static int cross(Pt a, Pt b, int y) { if (a.x > b.x) std::swap(a, b); int64_t d = abs(b.y - a.y), k = (int64_t)2 * (b.x - a.x) * abs(y - a.y) + d; return a.x + (int)(k / (2 * d)); }
    static bool tie(Pt a, Pt b, int y) { if (a.x > b.x) std::swap(a, b); int64_t d = abs(b.y - a.y), k = (int64_t)2 * (b.x - a.x) * abs(y - a.y) + d; return k % (2 * d) == 0; }
    // One side of a shape: a corner line from row y0 - 1 to y1 + 1 that stays between lo and hi in each row from y0 to y1.
    std::vector<Pt> side(int y0, const std::vector<int> &lo, const std::vector<int> &hi) {
        std::vector<Pt> o; int m = (int)lo.size(); auto ok = [&](Pt a, Pt b) { for (int y = std::max(a.y, y0); y < b.y && y < y0 + m; y++) { int c = cross(a, b, y); if (c < lo[y - y0] || c > hi[y - y0] || tie(a, b, y)) return false; } work -= .2; return true; };
        auto reach = [&](Pt a, Pt &to) { // as far down as one line goes
            int got = -1, miss = 0;
            for (int y = a.y + 1; y <= y0 + m && miss < 12; y++) {
                int p = y < y0 + m ? lo[y - y0] : lo[m - 1] - 6, q = y < y0 + m ? hi[y - y0] : hi[m - 1] + 6, s = std::max(1, (q - p) / 6); bool any = false;
                for (int x = std::max(0, p); x <= std::min(w - 1, q) && !any; x += s) { Pt b = {x, y}; if (ok(a, b)) { to = b; got = y; any = true; } }
                if (!any && q != p) { Pt b = {std::min(w - 1, q), y}; if (ok(a, b)) { to = b; got = y; any = true; } }
                miss = any ? 0 : miss + 1;
            }
            return got;
        };
        Pt a = {lo[0], y0 - 1}, b = a, best = a, to = a; int far1 = -1; // (the row above is not drawn: the corner there may be where it likes)
        for (int x = lo[0] - 6; x <= hi[0] + 6; x += std::max(1, (hi[0] - lo[0] + 12) / 14)) { if (x < 0 || x >= w) continue; Pt s = {x, y0 - 1}; int g = reach(s, to); if (g > far1) { far1 = g; best = s; b = to; } }
        if (far1 < 0) return std::vector<Pt>();
        o.push_back(best); o.push_back(b); a = b;
        while (a.y < y0 + m) { if (reach(a, b) < 0) return std::vector<Pt>(); o.push_back(b); a = b; if (o.size() > 120) break; }
        return a.y == y0 + m ? o : std::vector<Pt>();
    }
    struct Shape { std::vector<Pt> p; std::vector<int> lo, hi; int y, n; std::string s; };
    Shape shaped(int x, int y) { // the polygon that begins with the run x, y is in
        Shape s; s.y = y; s.n = 0; if (y < 1) return s;
        std::vector<int> L0, L1, R0, R1; int a = lx[(size_t)y * w + x], b = rx[(size_t)y * w + x];
        for (int d = y; d < h - 1; d++) {
            int i = a, k = b; while (i <= b && !need[(size_t)d * w + i]) i++; while (k >= a && !need[(size_t)d * w + k]) k--; // what is new in it must be drawn
            if (i > k) break;
            L0.push_back(a); L1.push_back(i); R0.push_back(k); R1.push_back(b); s.n += fresh_in(i, k, d); work -= .3;
            int p = -1, q = -1, most = 0; for (int c = i; c <= k;) { int l = lx[(size_t)(d + 1) * w + c]; if (l < 0) { c++; continue; } int r = rx[(size_t)(d + 1) * w + c], over = std::min(r, k) - std::max(l, i) + 1; if (over > most) { most = over; p = l; q = r; } c = r + 1; }
            if (most < 1) break;
            a = p; b = q;
        }
        if (L0.size() < 4) { s.n = 0; return s; }
        std::vector<Pt> l = side(y, L0, L1), r = side(y, R0, R1); if (l.empty() || r.empty() || l.size() + r.size() > 127) { s.n = 0; return s; }
        s.p = l; s.p.insert(s.p.end(), r.rbegin(), r.rend()); s.s = "f>" + n((int)s.p.size()); for (const Pt &q : s.p) s.s += "," + n(q.x) + "," + n(q.y); s.s += ":";
        // sides that cross would fill something else: look at it row by row
        for (size_t d = 0; d < L0.size(); d++) { std::vector<int> xs; for (size_t i = 0; i < s.p.size(); i++) { Pt u = s.p[i], v = s.p[(i + 1) % s.p.size()]; int yy = y + (int)d; if (u.y == v.y || yy < std::min(u.y, v.y) || yy >= std::max(u.y, v.y)) continue; xs.push_back(cross(u, v, yy)); } std::sort(xs.begin(), xs.end()); if (xs.size() != 2 || xs[0] < L0[d] || xs[1] > R1[d] || xs[0] > L1[d] || xs[1] < R0[d]) { s.n = 0; return s; } s.lo.push_back(xs[0]); s.hi.push_back(xs[1]); }
        return s;
    }
    void solids(size_t least) { // boxes and polygons, from the top down; a pixel nothing of them is good enough for stays for the lines
        for (int y = 0; y < h; y++) for (int x = 0; x < w; x++) {
            if (!need[(size_t)y * w + x]) continue;
            Box b = boxed(x, y); double bv = 0, sv = 0; std::string bs;
            bool flat = b.x0 == b.x1 || b.y0 == b.y1; bs = (flat ? "L>" : "Z>") + n(b.x0) + "," + n(b.y0) + "," + n(b.x1) + "," + n(b.y1) + ":"; bv = (double)b.n / bs.size();
            Shape s; s.n = 0; if (work > 0 && b.n > 1) { s = shaped(x, y); if (s.n) sv = (double)s.n / s.s.size(); }
            if (sv > bv && s.n >= (int)least) { add(s.s); for (size_t d = 0; d < s.lo.size(); d++) for (int i = s.lo[d]; i <= s.hi[d]; i++) got(i, s.y + (int)d); x--; continue; }
            if (flat || b.n < (int)least) { while (x + 1 < w && need[(size_t)y * w + x + 1]) x++; continue; }
            add(bs); for (int j = b.y0; j <= b.y1; j++) for (int i = b.x0; i <= b.x1; i++) got(i, j);
        }
    }
    Pt nearest(int y0) { // the next pixel to draw: near the last one, else from the top down
        if (px >= 0) for (int r = 0; r < 24; r++) for (int y = std::max(0, py - r); y <= std::min(h - 1, py + r); y++) { int s = y == py - r || y == py + r ? 1 : 2 * r; for (int x = px - r; x <= px + r; x += std::max(1, s)) if (x >= 0 && x < w && need[(size_t)y * w + x]) { Pt q = {x, y}; return q; } }
        for (size_t i = (size_t)y0 * w; i < need.size(); i++) if (need[i]) { Pt q = {(int)(i % w), (int)(i / w)}; return q; }
        Pt q = {-1, -1}; return q;
    }
    struct Stroke { int x0, y0, x1, y1, n; double v; };
    void look(int x0, int y0, int fixed, Stroke &best) { // lines from there; fixed: bytes before the two numbers
        auto take = [&](int x, int y) { int c = worth(x0, y0, x, y); if (c < 1) return false; double v = (double)c / (fixed + n(x).size() + n(y).size() + 2); if (v > best.v) { Stroke s = {x0, y0, x, y, c, v}; best = s; } return true; };
        for (int k = 0; k < 4; k++) { static const int ax[4] = {1, -1, 0, 0}, ay[4] = {0, 0, 1, -1}; int x = x0, y = y0, lastx = -1, lasty = -1; while (x + ax[k] >= 0 && y + ay[k] >= 0 && x + ax[k] < w && y + ay[k] < h && may(x + ax[k], y + ay[k])) { x += ax[k]; y += ay[k]; if (need[(size_t)y * w + x]) { lastx = x; lasty = y; } } if (lastx >= 0) take(lastx, lasty); }
        int r = work > 0 ? 14 : 4; Stroke b = best; best.v = 0;
        for (int y = std::max(0, y0 - r); y <= std::min(h - 1, y0 + r); y++) for (int x = std::max(0, x0 - r); x <= std::min(w - 1, x0 + r); x++) if (need[(size_t)y * w + x]) take(x, y);
        if (best.v > 0) { int dx = best.x1 - x0, dy = best.y1 - y0; for (int k = 2; k < 60 && (dx || dy); k++) { bool any = false; for (int j = -1; j < 2; j++) for (int i = -1; i < 2; i++) { int x = x0 + dx * k + i, y = y0 + dy * k + j; if (x >= 0 && y >= 0 && x < w && y < h && need[(size_t)y * w + x]) any |= take(x, y); } if (!any) break; } }
        if (b.v > best.v) best = b;
    }
    void lines() {
        int top = 0; px = py = -1;
        while (left > 0) {
            while (top < h - 1 && !fresh_in(0, w - 1, top)) top++;
            Stroke s = {0, 0, 0, 0, 0, 0}; if (px >= 0) look(px, py, 2, s);
            Pt q = nearest(top); if (q.x < 0) break;
            Stroke t = {q.x, q.y, q.x, q.y, 1, 1.0 / (4 + 2 * (n(q.x).size() + n(q.y).size() + 1))}; look(q.x, q.y, 4 + (int)(n(q.x) + n(q.y)).size(), t);
            if (t.v > s.v) s = t;
            to(s.x0, s.y0, s.x1, s.y1); walk(s.x0, s.y0, s.x1, s.y1, [&](int x, int y) { got(x, y); return true; });
        }
    }
    // --- dithers ---
    std::vector<unsigned char> hard; // pixels only thin things could draw
    int harden() { int c = 0; hard.assign(need.size(), 0); for (int y = 0; y < h; y++) for (int x = 0; x < w; x++) { size_t i = (size_t)y * w + x; if (!need[i] || rx[i] - lx[i] > 3) continue; int u = y, d = y; while (u > 0 && y - u < 4 && may(x, u - 1)) u--; while (d < h - 1 && d - y < 4 && may(x, d + 1)) d++; if (d - u > 3) continue;
        int by = 0, round = 0; for (int b = std::max(0, y - 3); b <= std::min(h - 1, y + 3); b++) for (int a = std::max(0, x - 3); a <= std::min(w - 1, x + 3); a++) if (need[(size_t)b * w + a]) { by++; if (abs(a - x) < 2 && abs(b - y) < 2) round++; }
        if (round > 1 && by < 9) continue; // (a line is no dither)
        hard[i] = 1; c++; } return c; }
    int weave(const Fill &f, const std::string &set, bool really) { // the boxes this pattern is good for: bytes saved
        std::vector<int> L(need.size(), -1), R(need.size(), -1); int saved = 0, used = 0; std::vector<unsigned char> keep = need; int was = left; std::vector<unsigned char> h0 = hard;
        auto bit = [&](int x, int y) { return f.row[y & (f.high - 1)] >> (15 - (x & 15)) & 1; };
        for (int y = 0; y < h; y++) { int from = -1; for (int x = 0; x <= w; x++) { bool ok = x < w && (!bit(x, y) || may(x, y)); if (ok && from < 0) from = x; if (!ok && from >= 0) { for (int k = from; k < x; k++) { L[(size_t)y * w + k] = from; R[(size_t)y * w + k] = x - 1; } from = -1; } } }
        work -= w * h * .02; std::string o;
        for (int y = 0; y < h; y++) for (int x = 0; x < w; x++) {
            if (!hard[(size_t)y * w + x] || !bit(x, y)) continue;
            int a = 0, b = w - 1, sum = 0, most = 0; Box best = {x, y, x, y, 0}; auto cnt = [&](int p, int q, int r) { int c = 0; for (int i = p; i <= q; i++) c += hard[(size_t)r * w + i] && bit(i, r); return c; };
            for (int d = y, idle = 0; d < h && L[(size_t)d * w + x] >= 0 && idle < 4; d++) {
                int p = std::max(a, L[(size_t)d * w + x]), q = std::min(b, R[(size_t)d * w + x]); if (p != a || q != b) { a = p; b = q; if ((long)(b - a + 1) * (h - y) <= most) break; sum = 0; for (int i = y; i < d; i++) sum += cnt(a, b, i); work -= (d - y) * .1; }
                int c = cnt(a, b, d); idle = c ? 0 : idle + 1; sum += c; work -= .1; if (sum > most) { most = sum; Box q2 = {a, y, b, d, sum}; best = q2; }
            }
            if (most < 12) continue;
            std::string s = "Z>" + n(best.x0) + "," + n(best.y0) + "," + n(best.x1) + "," + n(best.y1) + ":"; saved += most * 6 - (int)s.size(); used++;
            if (really) { if (used == 1) add(set); add(s); }
            for (int j = best.y0; j <= best.y1; j++) for (int i = best.x0; i <= best.x1; i++) if (bit(i, j)) { hard[(size_t)j * w + i] = 0; if (really) got(i, j); }
        }
        if (!really) { hard = h0; need = keep; left = was; }
        return used ? saved - (int)set.size() : 0;
    }
    int own, last; Fill mine[7]; // the picture's own patterns
    void dithers() {
        for (int round = 0; round < 24 && harden() >= 24 && work > 0; round++) {
            int best = 12, kind = 0, index = 0; Fill f = pattern(1, 1), g;
            auto say = [&](int k) { return "A>4," + n(k) + ",0:"; };
            auto define = [&](Fill &q) { for (int y = q.high; y < 16; y++) q.row[y] = q.row[y & (q.high - 1)]; q.high = 16; std::string s = "X>7," + n(own + 1) + ","; for (int y = 0; y < 16; y++) { for (int x = 0; x < 16; x++) s += q.row[y] >> (15 - x) & 1 ? 'X' : '-'; s += '@'; } return s; };
            std::string set;
            for (int i = 0; i < own; i++) { int v = weave(mine[i], say(i + 1), false); if (v > best) { best = v; kind = 4; index = i + 1; f = mine[i]; } }
            auto fresh1 = [&](Fill q) { std::string s = define(q); int v = weave(q, s + say(own + 1), false); if (v > best) { best = v; kind = 4; index = own + 1; f = q; set = s; } };
            if (own < 7) for (int k = 2; k < 4; k++) for (int i = 1; i <= (k == 2 ? 24 : 12); i++) fresh1(pattern(k, i)); // (never by its number: the ST's may have other dots)
            if (own < 7) { // the tile that comes up most among what is left
                std::map<uint64_t, int> c; for (int y = 0; y + 8 <= h; y += 8) for (int x = 0; x + 8 <= w; x += 8) { uint64_t v = 0; int q = 0; for (int i = 0; i < 64; i++) { size_t at = (size_t)(y + (i >> 3)) * w + x + (i & 7); bool on = rank[T[at]] == now; v = v << 1 | on; q += hard[at]; } if (q >= 6) c[v] += q; }
                uint64_t top = 0; int m = 0; for (auto &e : c) if (e.second > m) { m = e.second; top = e.first; }
                if (m * 6 > 300) { g.high = 16; for (int y = 0; y < 16; y++) { int b = (int)(top >> (8 * (7 - (y & 7))) & 255); g.row[y] = (unsigned short)(b << 8 | b); } fresh1(g); }
            }
            if (!kind) break;
            if (!set.empty()) { mine[own++] = f; end(); line = set; end(); }
            weave(f, say(index), true); last = kind;
        }
        if (last != 1) { add("A>1,1,0:"); last = 1; }
    }
};
struct Compiled { std::string s; bool memory, nearest; int colors, own; };
inline Compiled &cp() { static Compiled c; return c; }

inline std::string compile(const uint32_t *p, int w, int h, int res, bool hide) {
    Compiled &o = cp(); o.s = ""; o.memory = o.nearest = false; o.own = 0; fresh(res); State &s = st(); int pens = 1 << s.planes;
    std::map<int, int> n; std::vector<int> v((size_t)w * h); auto q3 = [](int c) { return (c * 7 + 127) / 255; };
    std::map<uint32_t, int> know; for (size_t i = 0; i < v.size(); i++) { uint32_t c = p[i] >> 24 < 128 ? 0 : p[i] & 0xFFFFFF; auto k = know.find(c); if (k == know.end()) k = know.insert(std::make_pair(c, q3(c >> 16 & 255) << 8 | q3(c >> 8 & 255) << 4 | q3(c & 255))).first; v[i] = k->second; n[v[i]]++; if (!o.nearest && (rgb(v[i]) & 0xFFFFFF) != c) o.nearest = true; }
    std::vector<std::pair<int, int>> by; for (auto &e : n) by.push_back(std::make_pair(-e.second, e.first)); std::sort(by.begin(), by.end());
    if ((int)by.size() > pens) { by.resize(pens); o.nearest = true; } o.colors = (int)by.size();
    Compiler c; c.w = w; c.h = h; c.res = res; c.T.resize(v.size()); c.need.resize(v.size()); c.lx.resize(v.size()); c.rx.resize(v.size()); c.rank.assign(16, 0); c.work = 6e7; c.own = 0; c.last = 1; c.px = c.py = -1;
    std::map<int, int> at; std::vector<int> pen(by.size()); c.line = "I>0:"; if (res < 2) c.line += "R>" + std::to_string(res) + ",0:"; c.line += "s>0:M>2:";
    auto dye = [](size_t k, int x) { return "S>" + std::to_string(k) + "," + std::to_string(x >> 8) + "," + std::to_string(x >> 4 & 7) + "," + std::to_string(x & 7) + ":"; };
    for (size_t k = 0; k < by.size(); k++) { pen[k] = (int)k; int reg = reg_of((int)k), x = by[k].second; c.rank[reg] = (int)k; at[x] = reg; c.add(dye(k, hide ? by[0].second : x)); }
    for (size_t i = 0; i < v.size(); i++) { auto k = at.find(v[i]); if (k == at.end()) { int best = 0, d = 1 << 30; for (auto &e : by) { int a = ((v[i] >> 8) - (e.second >> 8)), b = (v[i] >> 4 & 7) - (e.second >> 4 & 7), g = (v[i] & 7) - (e.second & 7), q = 3 * a * a + 6 * b * b + g * g; if (q < d) { d = q; best = at[e.second]; } } k = at.insert(std::make_pair(v[i], best)).first; } c.T[i] = (unsigned char)k->second; }
    std::string head = c.out + "G#" + c.line + "\r\n";
    for (size_t k = 1; k < by.size(); k++) {
        int reg = reg_of((int)k); c.now = (int)k; c.left = 0; for (size_t i = 0; i < v.size(); i++) { c.need[i] = c.T[i] == reg; c.left += c.need[i]; } if (!c.left) continue;
        std::string pn = std::to_string(k); c.add("C>1," + pn + ":"); c.add("C>2," + pn + ":"); c.px = c.py = -1; c.runs(); c.dithers(); if (c.left) c.solids(10); if (c.left) c.lines();
    }
    if (by.size() == 1) c.add("C>2,0:Z>0,0,1,1:"); // (something is drawn: a reader that waits for that has it)
    c.end(); o.own = c.own; std::string tail;
    if (hide && by.size() > 1) { c.out.swap(tail); for (size_t k = 1; k < by.size(); k++) c.add(dye(k, by[k].second)); c.end(); c.out.swap(tail); }
    o.s = c.out + tail;
    auto right = [&]() { Run &r = ru(); igs_load(o.s.data(), (int32_t)o.s.size(), res); while (!r.over) unit(); for (size_t k = 0; k < by.size(); k++) if (rgb(st().reg[reg_of((int)k)]) != rgb(by[k].second)) return false; return st().res == res && st().px == c.T; };
    if (o.s.size() > 32200) {
        std::string b(32000, 0); int pl = res == 2 ? 1 : res ? 2 : 4; // the screen as the ST's memory has it
        for (size_t i = 0; i < c.T.size(); i++) for (int k = 0; k < pl; k++) if (c.T[i] >> k & 1) { size_t word = (i / 16) * pl + k; b[word * 2 + (i % 16 > 7)] |= (char)(128 >> (i % 8)); }
        std::string keep = o.s; o.s = head + "G#X>11,1,0," + b + "\r\n" + tail; o.memory = true; if (right()) { o.own = 0; return o.s; } o.s = keep; o.memory = false;
    }
    return right() ? o.s : o.s = "";
}
}

// ------------------------------------------------------------------ for BASIC

// The picture (32 bit, as wide and high as res has it) as an IGS file: how many bytes, 0 = it did not come back the same.
inline int32_t igs_compile(uintptr_t px, int32_t res, int32_t hide) { int w = res ? 640 : 320, h = res == 2 ? 400 : 200; return (int32_t)igs::compile((const uint32_t *)px, w, h, res, hide != 0).size(); }
inline void igs_compile_get(char *d) { memcpy(d, igs::cp().s.data(), igs::cp().s.size()); }
inline int32_t igs_compile_says(int32_t what) { return what == 0 ? igs::cp().colors : what == 1 ? igs::cp().nearest : what == 2 ? igs::cp().memory : igs::cp().own; } // how many colors, some are only near, it is screen memory, how many patterns of its own
#endif
