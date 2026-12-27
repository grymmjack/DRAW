// rip_edit.h - a RIP layer's recording ("|c0F|L...") as things that can be picked and changed (TOOLS/RIP-SELECT):
// a region, a button, a text, a drawing. Every change rewrites the thing's own commands where they are, so what
// is drawn over what stays; only a copy goes at the end. No DRAW in it; DEV/vector/unit.cpp tests it.
//   a thing   one command - or more that were one stroke: a fill and its outline, lines that go on where the
//             last one ended, a run of pixels, and the flood fills inside it
//   gone      what a later clear or reset wiped is no thing any more
#ifndef DRAW_RIP_EDIT_H
#define DRAW_RIP_EDIT_H
#include "rip_script.h"

namespace ripe {
using rips::st; using rips::Args;
enum { REGION = 1, BUTTON, TEXT, DRAWN };
enum { C, W, S, L, Y, B, V, STATES }; // the commands whose effect stays: colour, mode, fill, line, font, button style, viewport
struct Cmd { std::string raw; char lv, c; size_t at; int x0, y0, x1, y1; int thing; int state[STATES]; std::vector<int> px; int mx, my, vx, vy; };
struct Thing { int kind; std::vector<int> cmd; int x0, y0, x1, y1; };
struct Doc { std::vector<Cmd> cmd; std::vector<Thing> thing; int last[STATES]; int w, h; bool typed; };
inline Doc &doc() { static Doc d; return d; }
inline std::string &made() { static std::string s; return s; }
inline int &leaks() { static int n = 0; return n; }
inline std::vector<char> &picked() { static std::vector<char> v; return v; }
inline std::vector<std::pair<int, int> > &shifts() { static std::vector<std::pair<int, int> > v; return v; }

inline std::string mega(int v, int n) { std::string o(n, '0'); for (v = std::max(0, v); n-- > 0; v /= 36) o[n] = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ"[v % 36]; return o; }
inline int num(const Cmd &c, size_t off, int n) { Args a = {c.raw.data() + std::min(c.raw.size(), c.at + off), c.raw.data() + c.raw.size(), true}; int v = a.n(n); return a.ok ? v : 0; }
inline bool set(Cmd &c, size_t off, int n, int v) { if (c.at + off + n > c.raw.size()) return false; c.raw.replace(c.at + off, n, mega(v, n)); return true; }
inline std::string plain(const std::string &s) { std::string o; for (size_t i = 0; i < s.size(); i++) { if (s[i] == '\\' && i + 1 < s.size()) i++; o += s[i]; } return o; }
inline std::string esc(const std::string &s) { std::string o; for (char c : s) { if (c == '!' || c == '\\' || c == '|') o += '\\'; if (c != '\n' && c != '\r') o += c; } return o; }

// Where command c has its places: offsets of x y pairs in its numbers.
inline std::vector<size_t> spots(const Cmd &c) {
    std::vector<size_t> v; size_t n = 0, from = 0;
    if (c.lv == '1') { if (c.c == 'M') { n = 2; from = 2; } else if (c.c == 'U') n = 2; else if (c.c == 'P') n = 1; }
    else if (!c.lv) switch (c.c) {
        case 'X': case '@': case 'F': case 'C': case 'o': case 'O': case 'V': case 'A': case 'I': case 'i': n = 1; break;
        case 'L': case 'R': case 'B': n = 2; break;
        case 'Z': n = 4; break;
        case 'P': case 'p': case 'l': n = num(c, 0, 2); from = 2; break;
    }
    for (size_t i = 0; i < n && c.at + from + i * 4 + 4 <= c.raw.size(); i++) v.push_back(from + i * 4);
    return v;
}
inline bool draws(const Cmd &c) { return c.lv == '1' ? strchr("MUP", c.c) != NULL : !c.lv && strchr("XLRBCoOVAIiZPplF@T", c.c); }
inline int state(const Cmd &c) { if (c.lv == '1') return c.c == 'B' ? B : -1; if (c.lv) return -1; switch (c.c) { case 'c': return C; case 'W': return W; case 'S': case 's': return S; case '=': return L; case 'Y': return Y; case 'v': return V; } return -1; }

// A button's style: its flags and bevel, and how far its look goes outside its box.
// (outside this namespace write ripe::Style: [macOS] MacTypes.h has a global Style too)
struct Style { int flags, bevel, w, h, out; };
inline Style style(const Doc &d, const Cmd &c) {
    Style s = {0, 0, 0, 0, 0}; int i = c.state[B]; if (i < 0) return s; const Cmd &b = d.cmd[i];
    s.w = num(b, 0, 2); s.h = num(b, 2, 2); s.flags = num(b, 6, 4); s.bevel = num(b, 10, 2);
    s.out = (s.flags & 512 ? s.bevel : 0) + (s.flags & 16 ? 2 : 0); return s;
}
inline int look(int f) { return f & 16 ? 1 : f & 512 ? 0 : f & 8 ? 2 : f & 32768 ? 3 : 4; }

inline bool ends(const Cmd &c, int which, int &x, int &y) { // where a stroke starts (0), ends (1)
    if (c.lv || !strchr("LZl", c.c)) return false;
    std::vector<size_t> v = spots(c); if (v.size() < 2) return false;
    size_t o = which ? v.back() : v[0]; x = num(c, o, 2); y = num(c, o + 2, 2); return true;
}
inline void grow(Thing &t, int x0, int y0, int x1, int y1) { if (x1 < x0) return; if (t.x1 < t.x0) { t.x0 = x0; t.y0 = y0; t.x1 = x1; t.y1 = y1; return; } t.x0 = std::min(t.x0, x0); t.y0 = std::min(t.y0, y0); t.x1 = std::max(t.x1, x1); t.y1 = std::max(t.y1, y1); }
inline void join(Doc &d, int into, int from) {
    Thing &a = d.thing[into], &b = d.thing[from]; for (int c : b.cmd) { a.cmd.push_back(c); d.cmd[c].thing = into; }
    grow(a, b.x0, b.y0, b.x1, b.y1); b.cmd.clear();
}

inline void parse(const char *p, const char *e, int w, int h, Doc &d) {
    rips::State keep = st(); d.cmd.clear(); d.thing.clear(); d.w = w; d.h = h; d.typed = false; for (int &k : d.last) k = -1;
    rips::fresh(w, h, true); rips::State &s = st();
    while (p < e) {
        if (*p != '|') { p++; continue; }
        Cmd k; std::string c; k.raw = "|"; p++;
        for (; p < e && *p != '|'; p++) { if (*p == '\\' && p + 1 < e) { k.raw += *p++; k.raw += *p; c += *p; continue; } c += *p; k.raw += *p; }
        size_t q = 0; k.lv = 0; while (q < c.size() && c[q] >= '0' && c[q] <= '9') { if (!k.lv) k.lv = c[q]; q++; }
        if (q >= c.size()) continue;
        k.c = c[q]; k.at = q + 2; k.thing = -1; k.x0 = k.y0 = 0; k.x1 = k.y1 = -1; k.mx = s.mx; k.my = s.my; k.vx = s.vx0; k.vy = s.vy0;
        if (!k.lv && k.c == 'T') d.typed = true;
        int n = (int)d.cmd.size(), u = state(k); if (u >= 0) d.last[u] = n;
        size_t hots = s.hots.size(); Args a = {c.data() + q + 1, c.data() + c.size(), true};
        rips::begin(); rips::one(k.lv, k.c, a);
        bool all = !k.lv && (k.c == '*' || (k.c == 'E' && s.vx0 <= 0 && s.vy0 <= 0 && s.vx1 >= w - 1 && s.vy1 >= h - 1));
        if (all) for (Thing &t : d.thing) if (t.kind != REGION || k.c == '*') t.cmd.clear(); // (wiped)
        if (!k.lv && k.c == '*') d.last[V] = -1;
        if (k.lv == '1' && k.c == 'K') for (Thing &t : d.thing) if (t.kind == REGION) t.cmd.clear();
        for (int i = 0; i < STATES; i++) k.state[i] = d.last[i];
        if (draws(k)) {
            k.px = s.list; k.x0 = w; k.y0 = h; k.x1 = k.y1 = -1;
            for (int i : k.px) { int x = i % w, y = i / w; k.x0 = std::min(k.x0, x); k.x1 = std::max(k.x1, x); k.y0 = std::min(k.y0, y); k.y1 = std::max(k.y1, y); }
            Thing t; t.kind = k.lv == '1' && k.c == 'M' ? REGION : k.lv == '1' && k.c == 'U' ? BUTTON : !k.lv && (k.c == '@' || k.c == 'T') ? TEXT : DRAWN;
            if (t.kind == REGION && s.hots.size() > hots) { const rips::Hot &o = s.hots.back(); k.x0 = o.x0; k.y0 = o.y0; k.x1 = o.x1; k.y1 = o.y1; }
            if (t.kind == BUTTON) { d.cmd.push_back(k); Style y = style(d, k); d.cmd.pop_back(); int x0 = num(k, 0, 2) + k.vx, y0 = num(k, 2, 2) + k.vy, x1 = num(k, 4, 2) + k.vx, y1 = num(k, 6, 2) + k.vy; if (x0 > x1) std::swap(x0, x1); if (y0 > y1) std::swap(y0, y1); if (y.w && y.h) { x1 = x0 + y.w - 1; y1 = y0 + y.h - 1; } k.x0 = x0 - y.out; k.y0 = y0 - y.out; k.x1 = x1 + y.out; k.y1 = y1 + y.out; }
            if (k.x1 >= k.x0) {
                t.x0 = k.x0; t.y0 = k.y0; t.x1 = k.x1; t.y1 = k.y1; int into = -1, x, y, u0, v0;
                if (t.kind == DRAWN && n && d.cmd[n - 1].thing >= 0 && d.thing[d.cmd[n - 1].thing].cmd.size()) { // goes on from the command right before it
                    const Cmd &b = d.cmd[n - 1];
                    if (!k.lv && !b.lv && k.c == 'X' && b.c == 'X') into = b.thing;
                    else if (ends(b, 1, x, y) && ends(k, 0, u0, v0) && x == u0 && y == v0) into = b.thing;
                }
                if (into < 0 && !k.lv && k.c == 'F') { // a flood belongs to the smallest thing around it
                    double best = 1e18;
                    for (size_t i = 0; i < d.thing.size(); i++) { const Thing &o = d.thing[i]; double z = (double)(o.x1 - o.x0 + 1) * (o.y1 - o.y0 + 1); if (o.cmd.size() && o.kind == DRAWN && z < best && t.x0 >= o.x0 && t.y0 >= o.y0 && t.x1 <= o.x1 && t.y1 <= o.y1) { best = z; into = (int)i; } }
                }
                if (into >= 0) { k.thing = into; d.thing[into].cmd.push_back(n); grow(d.thing[into], t.x0, t.y0, t.x1, t.y1); }
                else { t.cmd.push_back(n); k.thing = (int)d.thing.size(); d.thing.push_back(t); }
            }
        }
        d.cmd.push_back(k);
    }
    int was = -1; // a fill, then its outline
    for (size_t i = 0; i < d.thing.size(); i++) {
        Thing &t = d.thing[i]; if (t.cmd.empty()) continue;
        if (was >= 0) {
            Thing &o = d.thing[was]; const Cmd &a = d.cmd[o.cmd[0]], &b = d.cmd[t.cmd[0]]; bool near_ = o.kind == DRAWN && t.kind == DRAWN && !a.lv && !b.lv && strchr("Bpoi", a.c) && strchr("RPCOlZL", b.c);
            for (int k = o.cmd.back() + 1; near_ && k < t.cmd[0]; k++) if (state(d.cmd[k]) < 0) near_ = false;
            if (near_ && abs(o.x0 - t.x0) < 4 && abs(o.y0 - t.y0) < 4 && abs(o.x1 - t.x1) < 4 && abs(o.y1 - t.y1) < 4) { join(d, was, (int)i); continue; }
        }
        was = (int)i;
    }
    std::vector<int> now(d.thing.size(), -1); std::vector<Thing> v;
    for (size_t i = 0; i < d.thing.size(); i++) if (d.thing[i].cmd.size()) { std::sort(d.thing[i].cmd.begin(), d.thing[i].cmd.end()); now[i] = (int)v.size(); v.push_back(d.thing[i]); }
    for (Cmd &k : d.cmd) if (k.thing >= 0) k.thing = now[k.thing];
    d.thing = v; st() = keep;
}

inline std::vector<size_t> floods(const Doc &d) { std::vector<size_t> v; for (const Cmd &c : d.cmd) if (!c.lv && c.c == 'F') v.push_back(c.px.size()); return v; }
// A text at the cursor says where it is from here on: the one before it may move.
inline void placed(Doc &d) {
    if (!d.typed) return;
    for (Cmd &k : d.cmd) if (!k.lv && k.c == 'T') { k.raw = "|@" + mega(k.mx, 2) + mega(k.my, 2) + k.raw.substr(k.at); k.c = '@'; k.at = 2; }
    d.typed = false;
}
// The commands as a text; how many floods got much bigger than they were (before).
inline int finish(const Doc &d, const std::vector<size_t> &before) {
    std::string o; for (const Cmd &k : d.cmd) o += k.raw;
    made() = o; Doc n; parse(o.data(), o.data() + o.size(), d.w, d.h, n); std::vector<size_t> v = floods(n); leaks() = 0;
    if (v.size() == before.size()) for (size_t i = 0; i < v.size(); i++) if (v[i] > before[i] + 40 && v[i] > before[i] * 13 / 10) leaks()++;
    return (int)o.size();
}
// dx, dy as far as thing t can go: no number below 0, a region or button whole on the screen, something left of the rest.
inline void fit(const Doc &d, const Thing &t, int &dx, int &dy) {
    int lx = -9999, ly = -9999, hx, hy;
    for (int i : t.cmd) { const Cmd &c = d.cmd[i]; if (!c.lv && c.c == 'T') { lx = std::max(lx, -c.mx); ly = std::max(ly, -c.my); } for (size_t o : spots(c)) { lx = std::max(lx, -num(c, o, 2)); ly = std::max(ly, -num(c, o + 2, 2)); } }
    if (t.kind == BUTTON) { lx = std::max(lx, -t.x0); ly = std::max(ly, -t.y0); }
    bool whole = t.kind == REGION || t.kind == BUTTON; hx = whole ? std::max(0, d.w - 1 - t.x1) : d.w - 4 - t.x0; hy = whole ? std::max(0, d.h - 1 - t.y1) : d.h - 4 - t.y0;
    dx = std::max(std::min(dx, std::max(hx, 0)), std::min(lx, 0)); dy = std::max(std::min(dy, std::max(hy, 0)), std::min(ly, 0));
}
inline void moved(Cmd &c, int dx, int dy) { for (size_t o : spots(c)) { set(c, o, 2, num(c, o, 2) + dx); set(c, o + 2, 2, num(c, o + 2, 2) + dy); } }

// Button u gets style s (a |1B command): its own, when others have the one in force.
inline void restyle(Doc &d, int u, const std::string &s) {
    int b = d.cmd[u].state[B], others = 0, later = 0;
    for (int i = b + 1; i < (int)d.cmd.size(); i++) { if (state(d.cmd[i]) == B) break; if (d.cmd[i].lv == '1' && d.cmd[i].c == 'U' && i != u) { others++; if (i > u) later++; } }
    std::string old = b < 0 ? "|1B" + std::string(36, '0') : d.cmd[b].raw; if (old == s) return;
    Cmd k = d.cmd[u]; k.raw = s; k.c = 'B'; k.lv = '1'; k.at = 3; k.px.clear();
    if (b >= 0 && !others) d.cmd[b].raw = s;
    else { d.cmd.insert(d.cmd.begin() + u, k); if (later) { k.raw = old; d.cmd.insert(d.cmd.begin() + u + 2, k); } }
    std::string now; std::vector<Cmd> v; // one that is in force already, or that no button has: gone
    for (size_t i = 0; i < d.cmd.size(); i++) {
        if (state(d.cmd[i]) == B) {
            bool used = false; size_t j = i + 1; for (; j < d.cmd.size() && state(d.cmd[j]) != B; j++) if (d.cmd[j].lv == '1' && d.cmd[j].c == 'U') { used = true; break; }
            if (d.cmd[i].raw == now || (!used && j < d.cmd.size())) continue;
            now = d.cmd[i].raw;
        }
        v.push_back(d.cmd[i]);
    }
    d.cmd = v;
}
// Button u with the flags f and bevel e it is to have, its outside x0 y0 x1 y1.
inline void rebutton(Doc &d, int u, int f, int e, int x0, int y0, int x1, int y1) {
    int o = (f & 512 ? e : 0) + (f & 16 ? 2 : 0);
    if (x1 - x0 < 2 * o + 3 || y1 - y0 < 2 * o + 3) { f &= ~528; o = 0; }
    Cmd &c = d.cmd[u]; set(c, 0, 2, x0 + o - c.vx); set(c, 2, 2, y0 + o - c.vy); set(c, 4, 2, x1 - o - c.vx); set(c, 6, 2, y1 - o - c.vy);
    int b = c.state[B]; std::string s = b < 0 ? "|1B" + std::string(36, '0') : d.cmd[b].raw; while (s.size() < 3 + 30) s += '0';
    s.replace(3, 4, "0000"); s.replace(9, 4, mega(f, 4)); s.replace(13, 2, mega(e, 2)); restyle(d, u, s);
}
inline void parts(const Cmd &c, std::string p[3]) { // a button's icon, label and what it sends
    std::string t = c.raw.size() > c.at + 12 ? plain(c.raw.substr(c.at + 12)) : ""; for (int i = 0; i < 3; i++) { size_t q = i < 2 ? t.find("<>") : std::string::npos; p[i] = t.substr(0, q); t = q == std::string::npos ? "" : t.substr(q + 2); }
}
inline bool on(const Doc &d, const Thing &t, int x, int y) {
    if (t.kind != DRAWN) return x >= t.x0 && y >= t.y0 && x <= t.x1 && y <= t.y1;
    if (x < t.x0 - 2 || y < t.y0 - 2 || x > t.x1 + 2 || y > t.y1 + 2) return false;
    for (int i : t.cmd) for (int k : d.cmd[i].px) if (abs(k % d.w - x) < 3 && abs(k / d.w - y) < 3) return true;
    return false;
}
inline const std::string &told(int i, int what) {
    static std::string o; o.clear(); Doc &d = doc(); if (i < 0 || i >= (int)d.thing.size()) return o;
    const Thing &t = d.thing[i]; const Cmd &c = d.cmd[t.cmd[0]]; std::string p[3];
    if (t.kind == BUTTON) parts(c, p);
    if (what == 0) o = t.kind == BUTTON ? p[2] : t.kind == REGION && c.raw.size() > c.at + 17 ? plain(c.raw.substr(c.at + 17)) : "";
    else if (what == 1) o = p[1];
    else if (what == 6) { if (t.kind == TEXT) o = plain(c.raw.substr(std::min(c.raw.size(), c.at + (c.c == 'T' ? 0 : 4)))); }
    else if (what == 9) {
        if (t.kind == REGION) o = "REGION"; else if (t.kind == BUTTON) o = "BUTTON"; else if (t.kind == TEXT) o = "TEXT"; else if (c.lv) o = "PASTED PART";
        else switch (c.c) { case 'X': o = t.cmd.size() > 1 ? "DOTS" : "DOT"; break; case 'L': o = t.cmd.size() > 1 ? "LINES" : "LINE"; break; case 'R': o = "BOX"; break; case 'B': o = "BAR"; break; case 'C': o = "CIRCLE"; break; case 'o': case 'O': case 'V': o = "OVAL"; break; case 'A': o = "ARC"; break; case 'I': case 'i': o = "PIE SLICE"; break; case 'Z': o = "CURVE"; break; case 'P': case 'p': o = "POLYGON"; break; case 'l': o = "STROKE"; break; default: o = "FILL"; }
    }
    return o;
}
} // namespace ripe

// Recording t read: how many things there are to pick. Nothing is picked.
inline int32_t rip_ed_read(const char *t, int32_t len, int32_t w, int32_t h) { using namespace ripe; parse(t, t + len, w, h, doc()); picked().assign(doc().thing.size(), 0); shifts().assign(doc().thing.size(), std::make_pair(0, 0)); return (int32_t)doc().thing.size(); }
// Thing i's (from 0): 0 kind (1 region, 2 button, 3 text, 4 drawn), 1 - 4 left top right bottom, 5 look, 6 flash,
// 7 clears the screen, 8 its key's code, 9 the number of its first command.
inline int32_t rip_ed_n(int32_t i, int32_t what) {
    using namespace ripe; Doc &d = doc(); if (i < 0 || i >= (int)d.thing.size()) return 0;
    const Thing &t = d.thing[i]; const Cmd &c = d.cmd[t.cmd[0]]; bool b = t.kind == BUTTON; int f = b ? style(d, c).flags : 0;
    switch (what) { case 0: return t.kind; case 1: return t.x0; case 2: return t.y0; case 3: return t.x1; case 4: return t.y1; case 5: return look(f);
        case 6: return b ? (f & 2 ? 1 : 0) : t.kind == REGION ? num(c, 10, 1) != 0 : 0; case 7: return b ? (f & 4 ? 1 : 0) : t.kind == REGION ? num(c, 11, 1) != 0 : 0; case 8: return b ? num(c, 8, 2) : 0; case 9: return t.cmd[0]; }
    return 0;
}
// The thing that command n (from 0) drew, or the last one before it that did (-1 = none).
inline int32_t rip_ed_of(int32_t n) { const ripe::Doc &d = ripe::doc(); for (int i = std::min(n, (int32_t)d.cmd.size() - 1); i >= 0; i--) if (d.cmd[i].thing >= 0 && d.thing[d.cmd[i].thing].cmd.size()) return d.cmd[i].thing; return -1; }
// Its texts: 0 what it sends, 1 label, 6 a text's own, 9 what it is called.
inline int32_t rip_ed_str_len(int32_t i, int32_t what) { return (int32_t)ripe::told(i, what).size(); }
inline void rip_ed_str(int32_t i, int32_t what, char *d) { const std::string &t = ripe::told(i, what); memcpy(d, t.data(), t.size()); }
// The thing at x, y: regions and buttons first, then the last drawn. under >= 0: the next one below that. -1 = none.
inline int32_t rip_ed_at(int32_t x, int32_t y, int32_t under) {
    using namespace ripe; Doc &d = doc(); std::vector<int> v;
    for (int pass = 0; pass < 2; pass++) for (int i = (int)d.thing.size(); i-- > 0;) if ((d.thing[i].kind <= BUTTON) == !pass && on(d, d.thing[i], x, y)) v.push_back(i);
    if (v.empty()) return -1;
    for (size_t i = 0; under >= 0 && i < v.size(); i++) if (v[i] == under) return v[(i + 1) % v.size()];
    return v[0];
}
inline void rip_ed_pick(int32_t i, int32_t on, int32_t dx, int32_t dy) { using namespace ripe; if (i >= 0 && i < (int)picked().size()) { picked()[i] = (char)on; shifts()[i] = std::make_pair(dx, dy); } }
// How far the picked things can go together towards dx, dy: which 0 across, 1 down.
inline int32_t rip_ed_fit(int32_t dx, int32_t dy, int32_t which) { using namespace ripe; Doc &d = doc(); for (size_t i = 0; i < d.thing.size(); i++) if (picked()[i]) fit(d, d.thing[i], dx, dy); return which ? dy : dx; }
// The recording with the picked things moved (0: each by its own way), gone (1), or copied at its end (2, moved too).
// Its length, for rip_ed_out; rip_ed_leaks says how many flood fills got out.
inline int32_t rip_ed_do(int32_t what) {
    using namespace ripe; Doc d = doc(); std::vector<size_t> was; placed(d);
    if (what == 2) {
        static const char *rest[STATES] = {"|c0F", "|W00", "|S010F", "|=00000001", "|Y00000100", "", "|v0000HR9P"}; int now[STATES]; for (int i = 0; i < STATES; i++) now[i] = d.last[i];
        std::vector<Cmd> add; bool first = true; Cmd k = Cmd(); k.at = 0; k.c = 0; k.lv = 0;
        for (size_t i = 0; i < d.thing.size(); i++) if (picked()[i]) {
            int dx = shifts()[i].first, dy = shifts()[i].second; fit(d, d.thing[i], dx, dy); first = true;
            for (int n : d.thing[i].cmd) {
                Cmd c = d.cmd[n]; bool any = false;
                for (int s = 0; s < STATES; s++) { std::string a = now[s] < 0 ? rest[s] : d.cmd[now[s]].raw, b = c.state[s] < 0 ? rest[s] : d.cmd[c.state[s]].raw; if (a != b && b.size()) { k.raw = b; add.push_back(k); any = true; } now[s] = c.state[s]; }
                if (first && !any && c.c == 'X') { k.raw = c.state[C] < 0 ? rest[C] : d.cmd[c.state[C]].raw; add.push_back(k); } // (or it would go on from the run before it)
                first = false; moved(c, dx, dy); add.push_back(c);
            }
        }
        d.cmd.insert(d.cmd.end(), add.begin(), add.end()); return finish(d, was);
    }
    std::vector<Cmd> v;
    for (Cmd &c : d.cmd) {
        bool sel = c.thing >= 0 && picked()[c.thing]; if (sel && what == 1) continue;
        if (!c.lv && c.c == 'F') was.push_back(c.px.size());
        if (sel) { int dx = shifts()[c.thing].first, dy = shifts()[c.thing].second; fit(doc(), doc().thing[c.thing], dx, dy); moved(c, dx, dy); }
        v.push_back(c);
    }
    d.cmd = v; return finish(d, was);
}
// Region or button i with this outside. The recording's length (rip_ed_out).
inline int32_t rip_ed_box(int32_t i, int32_t x0, int32_t y0, int32_t x1, int32_t y1) {
    using namespace ripe; Doc d = doc(); if (i < 0 || i >= (int)d.thing.size()) return -1;
    const Thing t = d.thing[i]; Cmd &c = d.cmd[t.cmd[0]]; std::vector<size_t> was = floods(d); placed(d); if (x0 > x1) std::swap(x0, x1); if (y0 > y1) std::swap(y0, y1);
    x0 = std::max(x0, c.vx); y0 = std::max(y0, c.vy); x1 = std::min(d.w - 1, std::max(x1, x0 + 3)); y1 = std::min(d.h - 1, std::max(y1, y0 + 3));
    if (t.kind == REGION) { set(c, 2, 2, x0 - c.vx); set(c, 4, 2, y0 - c.vy); set(c, 6, 2, x1 - c.vx); set(c, 8, 2, y1 - c.vy); }
    else if (t.kind == BUTTON) { ripe::Style s = style(d, c); rebutton(d, t.cmd[0], s.flags, s.bevel, x0, y0, x1, y1); }
    return finish(d, was);
}
// One value of thing i: 0 sends, 1 label, 3 look, 4 flash, 5 clear screen, 6 text, 8 key. The recording's length (rip_ed_out).
inline int32_t rip_ed_set(int32_t i, int32_t what, const char *p, int32_t len) {
    using namespace ripe; Doc d = doc(); if (i < 0 || i >= (int)d.thing.size()) return -1;
    std::string v(p, len); const Thing t = d.thing[i]; int u = t.cmd[0]; std::vector<size_t> was = floods(d); placed(d); Cmd &c = d.cmd[u];
    if (t.kind == TEXT && what == 6) { if (v.size()) c.raw = c.raw.substr(0, c.at + 4) + esc(v); }
    else if (t.kind == REGION) {
        while (c.raw.size() < c.at + 17) c.raw += '0';
        if (what == 0) c.raw = c.raw.substr(0, c.at + 17) + esc(v); else if (what == 4 || what == 5) c.raw[c.at + (what == 4 ? 10 : 11)] = v == "1" ? '1' : '0';
    } else if (t.kind == BUTTON) {
        std::string q[3]; parts(c, q); ripe::Style s = style(d, c); int f = s.flags, e = s.bevel;
        if (what < 2) { for (size_t k; (k = v.find("<>")) != std::string::npos;) v.erase(k, 2); q[what ? 1 : 2] = v; while (c.raw.size() < c.at + 12) c.raw += '0'; c.raw = c.raw.substr(0, c.at + 12) + esc(q[0]) + "<>" + esc(q[1]) + "<>" + esc(q[2]); }
        else {
            if (what == 3) { static const int on_[5] = {512, 528, 8, 32768, 0}; int n = std::max(0, std::min(4, atoi(v.c_str()))); f = (f & ~(512 | 16 | 8 | 32768)) | on_[n]; if (n < 2 && !e) e = 2; }
            if (what == 4) f = v == "1" ? f | 2 : f & ~2;
            if (what == 5) f = v == "1" ? f | 4 : f & ~4;
            if (what == 8) { int k = v.size() ? toupper((unsigned char)v[0]) : 0; set(c, 8, 2, k); f = k ? f | 2048 : f & ~2048; }
            rebutton(d, u, f, e, t.x0, t.y0, t.x1, t.y1);
        }
    }
    return finish(d, was);
}
inline void rip_ed_out(char *d) { memcpy(d, ripe::made().data(), ripe::made().size()); }
inline int32_t rip_ed_leaks() { return ripe::leaks(); }
#endif
