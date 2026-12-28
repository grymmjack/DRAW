// native/retro_tiles.h - the consoles (rft_), part of native/retro_sys.h: pictures out of 8 x 8 tiles, a map
// and palettes. Every console has a ROM that shows the picture (a few dozen bytes of its own code: copy to
// video memory, screen on, stop) and the tiles, map and palette for a program of your own.
//
// rft_make: the palettes (np of nc colors, color 0 shared or not) and which one every cell takes: exactly,
// when the picture already keeps to that; else cells grouped by how they look. rft_tiles: the tiles, each once.
// Written from the consoles' published documents. (c) 2026 grymmjack - MIT License
#pragma once
#include <array>
#include <bitset>
#include <set>

typedef std::array<uint8_t, 64> rft_tile;
struct rft_set { int w, h, aw, ah, np, nc; std::vector<std::vector<uint32_t>> pal; std::vector<uint8_t> cell, v; }; // cell: its palette; v: a pixel's color in it
struct rft_map { std::vector<rft_tile> t; std::vector<int> id, flip; int merged; }; // flip: 1 across, 2 down

static bool rft_exact(const std::vector<std::set<uint32_t>> &cs, int np, int nc, bool shared, std::vector<std::vector<uint32_t>> &pal) { // palettes that hold every cell's colors, if there are any
    std::map<uint32_t, int> n; for (auto &c : cs) for (uint32_t k : c) n[k]++; if ((int)n.size() > np * nc || n.size() > 256) return false;
    std::vector<std::pair<int, uint32_t>> cand; if (shared) { for (auto &q : n) cand.push_back({-q.second, q.first}); std::sort(cand.begin(), cand.end()); } else cand.push_back({0, 0});
    int cap = nc - shared;
    for (auto &q : cand) {
        std::vector<std::set<uint32_t>> u; bool big = false;
        for (auto c : cs) { if (shared) c.erase(q.second); if ((int)c.size() > cap) { big = true; break; } if (std::find(u.begin(), u.end(), c) == u.end()) u.push_back(c); } if (big) continue;
        std::sort(u.begin(), u.end(), [](const std::set<uint32_t> &a, const std::set<uint32_t> &b) { return a.size() > b.size(); });
        std::vector<std::set<uint32_t>> k; for (auto &c : u) { bool in = false; for (auto &e : k) if (std::includes(e.begin(), e.end(), c.begin(), c.end())) in = true; if (!in) k.push_back(c); }
        // the two that share the most become one, until there are few enough
        typedef std::bitset<256> B; std::vector<uint32_t> cs2; for (auto &w : n) cs2.push_back(w.first); std::vector<B> bs; for (auto &c : k) { B b; for (uint32_t x : c) b.set(std::lower_bound(cs2.begin(), cs2.end(), x) - cs2.begin()); bs.push_back(b); }
        while (bs.size() > 1) { int ba = -1, bb = 0, sc = -99999; for (size_t i = 0; i < bs.size(); i++) for (size_t j = i + 1; j < bs.size(); j++) { int un = (int)(bs[i] | bs[j]).count(); if (un > cap) continue; int v = (int)(bs[i] & bs[j]).count() * 16 - un; if (v > sc) sc = v, ba = (int)i, bb = (int)j; } if (ba < 0 || ((int)bs.size() <= np && sc < 0)) break; bs[ba] |= bs[bb]; bs.erase(bs.begin() + bb); for (size_t i = bs.size(); i-- > 0;) if ((int)i != ba && (bs[i] & ~bs[ba]).none()) { bs.erase(bs.begin() + i); if ((int)i < ba) ba--; } }
        if ((int)bs.size() <= np) { pal.clear(); for (auto &b : bs) { std::vector<uint32_t> p; if (shared) p.push_back(q.second); for (size_t i = 0; i < cs2.size(); i++) if (b[i]) p.push_back(cs2[i]); std::sort(p.begin() + shared, p.end(), rfx_darker); pal.push_back(p); } if (pal.empty()) pal.push_back({q.second}); return true; }
        uint32_t seed = 1; for (int tr = 0; tr < 40; tr++) {
            std::vector<std::set<uint32_t>> b; bool ok = true;
            for (auto &c : k) { int at = -1, add = 99; for (size_t i = 0; i < b.size(); i++) { int a = 0; for (uint32_t x : c) a += !b[i].count(x); if ((int)b[i].size() + a <= cap && a < add) add = a, at = (int)i; } if (at < 0 || (add >= (int)c.size() && (int)b.size() < np)) { if ((int)b.size() == np && at < 0) { ok = false; break; } if ((int)b.size() < np) { b.push_back(c); continue; } } b[at].insert(c.begin(), c.end()); }
            if (ok) { pal.clear(); for (auto &c : b) { std::vector<uint32_t> p; if (shared) p.push_back(q.second); p.insert(p.end(), c.begin(), c.end()); std::sort(p.begin() + shared, p.end(), rfx_darker); pal.push_back(p); } if (pal.empty()) pal.push_back({q.second}); return true; }
            for (size_t i = k.size(); i > 1; i--) { seed = seed * 1103515245u + 12345; std::swap(k[i - 1], k[(seed >> 16) % i]); }
        }
    }
    return false;
}
// Few colors (the NES's 54): one entry of a palette after the other becomes whatever color of the machine lowers
// the whole picture's error, until none does. s: a pixel's nearest machine color; the cells follow.
static void rft_refine(rft_set &r, const std::vector<uint32_t> &s, const std::vector<uint32_t> &all, bool shared, int N, const std::function<int(size_t)> &cellAt) {
    std::vector<uint32_t> hw(all); std::sort(hw.begin(), hw.end()); hw.erase(std::unique(hw.begin(), hw.end()), hw.end()); int H = (int)hw.size(), np = r.np; auto no = [&](uint32_t c) { auto i = std::lower_bound(hw.begin(), hw.end(), c); return i == hw.end() || *i != c ? 0 : (int)(i - hw.begin()); };
    rfm_pal P; P.set(hw.data(), H); std::vector<float> d((size_t)H * H); for (int i = 0; i < H * H; i++) d[i] = rfm_d(P.sp[i / H], P.sp[i % H]);
    std::vector<int> h((size_t)N * H, 0); for (size_t i = 0; i < s.size(); i++) h[(size_t)cellAt(i) * H + no(s[i])]++; std::vector<std::vector<std::pair<int, int>>> L(N); for (int c = 0; c < N; c++) for (int k = 0; k < H; k++) if (h[(size_t)c * H + k]) L[c].push_back({k, h[(size_t)c * H + k]});
    std::vector<std::vector<int>> q(np); for (int p = 0; p < np; p++) { for (uint32_t c : r.pal[p]) q[p].push_back(no(c)); while ((int)q[p].size() < r.nc) q[p].push_back(q[p].back()); }
    typedef std::vector<std::vector<float>> E; auto err = [&](const std::vector<int> &w, std::vector<float> &e) { float m[256]; for (int k = 0; k < H; k++) { m[k] = 1e30f; for (int j : w) m[k] = std::min(m[k], d[(size_t)k * H + j]); } e.assign(N, 0); for (int c = 0; c < N; c++) for (auto &t : L[c]) e[c] += m[t.first] * t.second; };
    auto sum = [&](const E &e) { double t = 0; for (int c = 0; c < N; c++) { float b = e[0][c]; for (int p = 1; p < np; p++) b = std::min(b, e[p][c]); t += b; } return t; };
    E e(np); for (int p = 0; p < np; p++) err(q[p], e[p]); double best = sum(e); bool any = true;
    for (int it = 0; it < 12 && any; it++) { any = false;
        for (int p = shared ? -1 : 0; p < np; p++) for (int j = p < 0 ? 0 : shared; j < (p < 0 ? 1 : r.nc); j++) { int was = q[p < 0 ? 0 : p][j], to = was; E keep = e, eb = e; // p = -1: the color all of them share
            for (int k = 0; k < H; k++) if (k != was) { if (p < 0) for (int w = 0; w < np; w++) q[w][0] = k, err(q[w], e[w]); else q[p][j] = k, err(q[p], e[p]); double t = sum(e); if (t < best * .9999) best = t, to = k, eb = e; e = keep; }
            if (p < 0) for (int w = 0; w < np; w++) q[w][0] = to; else q[p][j] = to; e = eb; any |= to != was; } }
    for (int p = 0; p < np; p++) { r.pal[p].clear(); for (int k : q[p]) r.pal[p].push_back(hw[k]); std::sort(r.pal[p].begin() + shared, r.pal[p].end(), rfx_darker); }
    for (int c = 0; c < N; c++) { int b = 0; for (int p = 1; p < np; p++) if (e[p][c] < e[b][c]) b = p; r.cell[c] = (uint8_t)b; }
}
static rft_set rft_make(const rfm_fmt &f, const std::vector<rfm_c3> &src, const rfm_s &o, int aw, int ah, int np, int nc, bool shared, const rfx_snap &snap, const std::vector<uint32_t> *all = 0) {
    rft_set r; r.w = f.w; r.h = f.h; r.aw = aw; r.ah = ah; r.np = np; r.nc = nc; int cw = f.w / aw, chh = (f.h + ah - 1) / ah, N = cw * chh; r.cell.assign(N, 0); auto cellAt = [&](size_t i) { return (int)(i / f.w / ah * cw + i % f.w / aw); };
    std::map<uint32_t, uint32_t> memo; std::vector<uint32_t> s(src.size()); std::vector<std::set<uint32_t>> cs(N); for (size_t i = 0; i < src.size(); i++) { uint32_t c = rfm_int_of(src[i]); auto q = memo.find(c); if (q == memo.end()) q = memo.insert({c, snap(c)}).first; s[i] = q->second; if (cs[cellAt(i)].size() < 65) cs[cellAt(i)].insert(s[i]); }
    if (!rft_exact(cs, np, nc, shared, r.pal)) {
        std::vector<rfm_c3> sp(src.size()), mean(N, rfm_c3{0, 0, 0}); std::vector<int> cnt(N, 0); for (size_t i = 0; i < src.size(); i++) { sp[i] = rfm_space(src[i]); rfm_c3 &m = mean[cellAt(i)]; m.a += sp[i].a; m.b += sp[i].b; m.c += sp[i].c; cnt[cellAt(i)]++; } for (int c = 0; c < N; c++) mean[c].a /= cnt[c], mean[c].b /= cnt[c], mean[c].c /= cnt[c];
        std::vector<rfm_c3> k(1, mean[0]); while ((int)k.size() < np) { int b = 0; float bd = -1; for (int c = 0; c < N; c++) { float d = 1e30f; for (auto &q : k) d = std::min(d, rfm_d(q, mean[c])); if (d > bd) bd = d, b = c; } k.push_back(mean[b]); }
        for (int it = 0; it < 12; it++) { std::vector<rfm_c3> m(np, rfm_c3{0, 0, 0}); std::vector<int> n(np, 0); for (int c = 0; c < N; c++) { float bd = 1e30f; for (int p = 0; p < np; p++) { float d = rfm_d(k[p], mean[c]); if (d < bd) bd = d, r.cell[c] = (uint8_t)p; } int p = r.cell[c]; m[p].a += mean[c].a; m[p].b += mean[c].b; m[p].c += mean[c].c; n[p]++; } for (int p = 0; p < np; p++) if (n[p]) k[p] = {m[p].a / n[p], m[p].b / n[p], m[p].c / n[p]}; }
        uint32_t back = 0; if (shared) { auto g = rfx_choose(src, nc, snap); rfm_pal q; q.set(g.data(), (int)g.size()); std::vector<int> n(g.size(), 0); for (auto &c : src) n[rfm_near(q, c)]++; back = g[std::max_element(n.begin(), n.end()) - n.begin()]; }
        for (int it = 0; it < 5; it++) {
            std::vector<std::vector<rfm_c3>> px(np); for (size_t i = 0; i < src.size(); i++) px[r.cell[cellAt(i)]].push_back(src[i]); std::vector<rfm_pal> P(np); r.pal.assign(np, {});
            for (int p = 0; p < np; p++) { if (px[p].empty()) px[p].push_back(src[(size_t)p * 7919 % src.size()]); if (shared) { std::vector<rfm_c3> q; rfm_c3 b = rfm_space(rfm_rgb(back)); for (auto &c : px[p]) if (rfm_d(rfm_space(c), b) > 60) q.push_back(c); if (q.empty()) q = px[p]; auto g = rfx_choose(q, nc - 1, snap); g.erase(std::remove(g.begin(), g.end(), back), g.end()); g.insert(g.begin(), back); r.pal[p] = g; } else r.pal[p] = rfx_choose(px[p], nc, snap); P[p].set(r.pal[p].data(), (int)r.pal[p].size()); }
            std::vector<float> e((size_t)N * np, 0); for (size_t i = 0; i < src.size(); i++) for (int p = 0; p < np; p++) { float d = 1e30f; for (auto &q : P[p].sp) d = std::min(d, rfm_d(q, sp[i])); e[(size_t)cellAt(i) * np + p] += d; }
            for (int c = 0; c < N; c++) for (int p = 0; p < np; p++) if (e[(size_t)c * np + p] < e[(size_t)c * np + r.cell[c]]) r.cell[c] = (uint8_t)p;
        }
        if (all) rft_refine(r, s, *all, shared, N, [&](size_t i) { return cellAt(i); });
        for (int c = 0; c < N; c++) { auto &p = r.pal[r.cell[c]]; for (uint32_t q : cs[c]) if (std::find(p.begin(), p.end(), q) == p.end()) { rfm_mark(f, c % cw * aw, c / cw * ah, aw, std::min(ah, f.h - c / cw * ah)); break; } }
    } else for (int c = 0; c < N; c++) for (size_t p = r.pal.size(); p-- > 0;) { bool in = true; for (uint32_t q : cs[c]) in &= std::find(r.pal[p].begin(), r.pal[p].end(), q) != r.pal[p].end(); if (in) r.cell[c] = (uint8_t)p; }
    r.pal.resize(np, r.pal[0]); std::vector<rfm_pal> P(np); for (int p = 0; p < np; p++) P[p].set(r.pal[p].data(), (int)r.pal[p].size());
    r.v = rfm_map(src, f.w, f.h, rfm_dither_of(o), [&](int x, int y) -> const rfm_pal & { return P[r.cell[y / ah * cw + x / aw]]; }, [](int, int) { return 0xFFFFFFFFu; });
    return r;
}
static uint32_t rft_color(const rft_set &r, int x, int y) { auto &p = r.pal[r.cell[y / r.ah * (r.w / r.aw) + x / r.aw]]; return p[r.v[(size_t)y * r.w + x]]; }
static void rft_show(const rfm_fmt &f, const rft_set &r) { rfm_show(f, [&](int x, int y) { return rft_color(r, x, y); }); }
static rft_tile rft_turn(const rft_tile &t, int fl) { rft_tile q; for (int i = 0; i < 64; i++) q[i] = t[(fl & 1 ? 7 - i % 8 : i % 8) + (fl & 2 ? 7 - i / 8 : i / 8) * 8]; return q; }
// flips: may a tile be used turned; most: no more than so many (the ones nearest to each other become one)
static rft_map rft_tiles(const rfm_fmt &f, rft_set &r, bool once, bool flips, int most) {
    rft_map m; m.merged = 0; std::map<rft_tile, std::pair<int, int>> seen; int cols = r.w / 8, rows = r.h / 8; std::vector<int> pal;
    for (int c = 0; c < cols * rows; c++) {
        rft_tile t; for (int i = 0; i < 64; i++) t[i] = r.v[(size_t)(c / cols * 8 + i / 8) * r.w + c % cols * 8 + i % 8];
        auto q = seen.find(t); if (once && q != seen.end()) { m.id.push_back(q->second.first); m.flip.push_back(q->second.second); continue; }
        int id = (int)m.t.size(); m.t.push_back(t); m.id.push_back(id); m.flip.push_back(0); pal.push_back(r.cell[c / cols * 8 / r.ah * (r.w / r.aw) + c % cols * 8 / r.aw]); if (once) for (int fl = 0; fl < (flips ? 4 : 1); fl++) seen.insert({rft_turn(t, fl), {id, fl}});
    }
    int n = (int)m.t.size(); if (!most || n <= most) return m;
    std::vector<rfm_c3> s((size_t)n * 64); for (int i = 0; i < n; i++) for (int k = 0; k < 64; k++) s[i * 64 + k] = rfm_space(rfm_rgb(r.pal[pal[i]][m.t[i][k]]));
    struct P { float d; int a, b; }; std::vector<P> ps; ps.reserve((size_t)n * n / 2); for (int a = 0; a < n; a++) for (int b = a + 1; b < n; b++) { float d = 0; for (int k = 0; k < 64; k++) d += rfm_d(s[a * 64 + k], s[b * 64 + k]); ps.push_back({d, a, b}); }
    std::sort(ps.begin(), ps.end(), [](const P &a, const P &b) { return a.d != b.d ? a.d < b.d : a.a != b.a ? a.a < b.a : a.b < b.b; }); std::vector<int> to(n); for (int i = 0; i < n; i++) to[i] = i; int left = n;
    for (auto &q : ps) { if (left <= most) break; if (to[q.a] == q.a && to[q.b] == q.b) to[q.b] = q.a, left--; } auto root = [&](int i) { while (to[i] != i) i = to[i]; return i; };
    std::vector<int> nid(n, -1); std::vector<rft_tile> t2; for (int i = 0; i < n; i++) if (to[i] == i) nid[i] = (int)t2.size(), t2.push_back(m.t[i]);
    for (int c = 0; c < cols * rows; c++) { int a = m.id[c], b = root(a); if (a != b) { m.merged++; m.flip[c] = 0; r.cell[c / cols * 8 / r.ah * (r.w / r.aw) + c % cols * 8 / r.aw] = (uint8_t)pal[b]; for (int i = 0; i < 64; i++) r.v[(size_t)(c / cols * 8 + i / 8) * r.w + c % cols * 8 + i % 8] = m.t[b][i]; rfm_mark(f, c % cols * 8, c / cols * 8, 8, 8); } m.id[c] = nid[b]; }
    m.t = t2; return m;
}
// ---- a tile's bytes: K = how its bits lie ----
enum { RFT_2BPP, RFT_NES, RFT_SNES4, RFT_SNES8, RFT_SMS, RFT_MD };
static int rft_size(int k) { return k < RFT_SNES4 ? 16 : k == RFT_SNES8 ? 64 : 32; }
static int rft_plane(int k, int p, int y) { return k == RFT_NES ? p * 8 + y : k == RFT_SMS ? y * 4 + p : p / 2 * 16 + y * 2 + (p & 1); } // the byte with plane p of line y
static void rft_pack(rfm_s &d, const rft_tile &t, int k) {
    int n = rft_size(k), at = (int)d.size(); d.resize(at + n, 0);
    for (int i = 0; i < 64; i++) { int x = i % 8, y = i / 8; if (k == RFT_MD) { d[at + y * 4 + x / 2] |= (char)(t[i] << (x & 1 ? 0 : 4)); continue; } for (int p = 0; p < n / 8; p++) if (t[i] >> p & 1) d[at + rft_plane(k, p, y)] |= (char)(128 >> x); }
}
static int rft_dot(const uint8_t *t, int k, int x, int y) { if (k == RFT_MD) return t[y * 4 + x / 2] >> (x & 1 ? 0 : 4) & 15; int v = 0; for (int p = 0; p < rft_size(k) / 8; p++) v |= (t[rft_plane(k, p, y)] >> (7 - x) & 1) << p; return v; }
static rfm_s rft_bytes(const std::vector<rft_tile> &t, int k) { rfm_s d; for (auto &q : t) rft_pack(d, q, k); return d; }
static void rft_le(rfm_s &d, int v) { d += (char)v; d += (char)(v >> 8); }
static rfm_s rft_asm(const char *db, const char *pre, const char *label, const rfm_s &d) { rfm_s t = rfm_s(label) + "\n"; char b[16]; for (size_t i = 0; i < d.size(); i += 16) { t += rfm_s("    ") + db + " "; for (size_t j = i; j < i + 16 && j < d.size(); j++) { snprintf(b, sizeof b, "%s%s%02X", j > i ? "," : "", pre, (uint8_t)d[j]); t += b; } t += "\n"; } return t; }

// ==== Game Boy ====
static const uint32_t RFT_PGB[4] = {0x9BBC0F, 0x8BAC0F, 0x306230, 0x0F380F}; // lightest first, as BGP $E4 has them
static const uint8_t RFT_LOGO[48] = {0xCE, 0xED, 0x66, 0x66, 0xCC, 0x0D, 0x00, 0x0B, 0x03, 0x73, 0x00, 0x83, 0x00, 0x0C, 0x00, 0x0D, 0x00, 0x08, 0x11, 0x1F, 0x88, 0x89, 0x00, 0x0E, 0xDC, 0xCC, 0x6E, 0xE6, 0xDD, 0xDD, 0xD9, 0x99, 0xBB, 0xBB, 0x67, 0x63, 0x6E, 0x0E, 0xEC, 0xCC, 0xDD, 0xDC, 0x99, 0x9F, 0xBB, 0xB9, 0x33, 0x3E}; // (the console checks it before it starts a cartridge)
#define RFT_GB_TILES 0x400
#define RFT_GB_MAP 0x1C00
static rfm_s rft_gb_rom(const rfm_s &til) { // 360 tiles, more than a map can name: the lower half's numbers count from another place, switched at line 72
    rfm_s r(32768, 0); auto put = [&](int at, const rfm_s &s) { r.replace(at, s.size(), s); }; put(0x100, rfm_s("\0\xC3\x50\1", 4)); put(0x104, rfm_s((const char *)RFT_LOGO, 48)); put(0x134, "DRAWPIC"); r[0x14A] = 1; r[0x14B] = 0x33; r[0x144] = r[0x145] = '0';
    static const uint8_t C[] = {0xF3, 0x31, 0xFE, 0xFF, 0xF0, 0x44, 0xFE, 0x90, 0x20, 0xFA, 0xAF, 0xE0, 0x40, 0xE0, 0x43, 0xE0, 0x42, 0x3E, 0xE4, 0xE0, 0x47, // DI, SP; wait for line 144, screen off, scroll 0, BGP
        0x21, RFT_GB_TILES & 255, RFT_GB_TILES >> 8, 0x11, 0, 0x80, 0x01, 0x80, 0x16, 0x2A, 0x12, 0x13, 0x0B, 0x78, 0xB1, 0x20, 0xF8, // 5760 bytes of tiles to $8000
        0x21, RFT_GB_MAP & 255, RFT_GB_MAP >> 8, 0x11, 0, 0x98, 0x0E, 18, 0x06, 20, 0x2A, 0x12, 0x13, 0x05, 0x20, 0xFA, 0x7B, 0xC6, 12, 0x5F, 0x30, 1, 0x14, 0x0D, 0x20, 0xEE, // the map: 18 rows of 20 in a map of 32
        0x3E, 0x91, 0xE0, 0x40, 0xF0, 0x44, 0xFE, 71, 0x20, 0xFA, 0xF0, 0x41, 0xE6, 3, 0x20, 0xFA, 0x3E, 0x81, 0xE0, 0x40, 0xF0, 0x44, 0xFE, 0x90, 0x20, 0xFA, 0x18, 0xE4}; // screen on; line 71's end: the other tiles; line 144: again
    put(0x150, rfm_s((const char *)C, sizeof C)); put(RFT_GB_TILES, til); for (int i = 0; i < 360; i++) r[RFT_GB_MAP + i] = (char)(i < 180 ? i : i & 255);
    int x = 0; for (int i = 0x134; i < 0x14D; i++) x = x - (uint8_t)r[i] - 1; r[0x14D] = (char)x; int sum = 0; for (char c : r) sum += (uint8_t)c; r[0x14E] = (char)(sum >> 8); r[0x14F] = (char)sum; return r;
}
// ==== NES ====
static const uint32_t RFT_PNES[64] = {0x7C7C7C, 0x0000FC, 0x0000BC, 0x4428BC, 0x940084, 0xA80020, 0xA81000, 0x881400, 0x503000, 0x007800, 0x006800, 0x005800, 0x004058, 0, 0, 0, 0xBCBCBC, 0x0078F8, 0x0058F8, 0x6844FC, 0xD800CC, 0xE40058, 0xF83800, 0xE45C10, 0xAC7C00, 0x00B800, 0x00A800, 0x00A844, 0x008888, 0, 0, 0,
    0xF8F8F8, 0x3CBCFC, 0x6888FC, 0x9878F8, 0xF878F8, 0xF85898, 0xF87858, 0xFCA044, 0xF8B800, 0xB8F818, 0x58D854, 0x58F898, 0x00E8D8, 0x787878, 0, 0, 0xFCFCFC, 0xA4E4FC, 0xB8B8F8, 0xD8B8F8, 0xF8B8F8, 0xF8A4C0, 0xF0D0B0, 0xFCE0A8, 0xF8D878, 0xD8F878, 0xB8F8B8, 0xB8F8D8, 0x00FCFC, 0xF8D8F8, 0, 0};
static int rft_nes_no(uint32_t c) { if (!c) return 15; for (int i = 0; i < 64; i++) if (RFT_PNES[i] == c) return i; return 15; }
#define RFT_NES_PAL 0x300
#define RFT_NES_MAP 0x400
static rfm_s rft_nes_delay(int t) { // t CPU cycles in A few bytes: X x Y loops, then padding
    int bx = 0, by = 0, br = 99; for (int x = 1; x < 256; x++) for (int y = 1; y < 256; y++) { int r = t - 1 - x * (5 * y + 6); if (r >= 0 && r != 1 && r < br) br = r, bx = x, by = y; }
    rfm_s s; for (int c : {0xA2, bx, 0xA0, by, 0x88, 0xD0, 0xFD, 0xCA, 0xD0, 0xF8}) s += (char)c; if (br & 1) { s += (char)0x24; s += (char)0; br -= 3; } s.append(br / 2, (char)0xEA); return s;
}
static rfm_s rft_nes_rom(const rfm_s &chr, const rfm_s &nam, const rfm_s &pal) { // mapper 3: every 64 lines take 256 tiles of their own, switched by counted time after the screen's end
    rfm_s h("NES\x1A\1\2\x31\0\0\0\0\0\0\0\0\0", 16), p(16384, 0), c = chr; auto put = [&](int at, const rfm_s &s) { p.replace(at, s.size(), s); };
    static const uint8_t C[] = {0x78, 0xD8, 0xA2, 0xFF, 0x9A, 0xA9, 0, 0x8D, 0, 0x20, 0x8D, 1, 0x20, 0x2C, 2, 0x20, 0x2C, 2, 0x20, 0x10, 0xFB, 0x2C, 2, 0x20, 0x10, 0xFB, // two frames for the PPU to wake
        0xA9, 0x3F, 0x8D, 6, 0x20, 0xA9, 0, 0x8D, 6, 0x20, 0xA2, 0, 0xBD, 0, 0xC3, 0x8D, 7, 0x20, 0xE8, 0xE0, 16, 0xD0, 0xF5, // 16 colors to $3F00
        0xA9, 0x20, 0x8D, 6, 0x20, 0xA9, 0, 0x8D, 6, 0x20, 0xA9, 0, 0x85, 0, 0xA9, 0xC4, 0x85, 1, 0xA0, 0, 0xA2, 4, 0xB1, 0, 0x8D, 7, 0x20, 0xC8, 0xD0, 0xF8, 0xE6, 1, 0xCA, 0xD0, 0xF3, // 1024 bytes to $2000
        0x2C, 2, 0x20, 0x10, 0xFB, 0xA9, 0, 0x8D, 5, 0x20, 0x8D, 5, 0x20, 0xA9, 0x80, 0x8D, 0, 0x20, 0xA9, 0x0A, 0x8D, 1, 0x20};
    rfm_s m((const char *)C, sizeof C); int self = 0xC000 + (int)m.size(); m += (char)0x4C; rft_le(m, self); put(0, m); put(0x80, "DRAWPIC"); p[0x90] = 0; p[0x91] = 1; // (a bank's number is written over the same number in the ROM)
    auto b = [](std::initializer_list<int> l) { rfm_s s; for (int v : l) s += (char)v; return s; };
    rfm_s i = b({0xA9, 0, 0x8D, 0x90, 0xC0, 0xA9, 0, 0x8D, 5, 0x20, 0x8D, 5, 0x20, 0xA9, 0x80, 0x8D, 0, 0x20}) + rft_nes_delay(9607) + b({0xA9, 0x90, 0x8D, 0, 0x20}) + rft_nes_delay(7266) + b({0xA9, 1, 0x8D, 0x91, 0xC0, 0xA9, 0x80, 0x8D, 0, 0x20}) + rft_nes_delay(7266) + b({0xA9, 0x90, 0x8D, 0, 0x20, 0x40});
    put(0x100, i); put(RFT_NES_PAL, pal); put(RFT_NES_MAP, nam); put(0x3FFA, b({0, 0xC1, 0, 0xC0, 0x40 + 0, 0xC0})); c.resize(16384, 0); return h + p + c;
}
static rfm_s rft_nes_nam(const rft_set &r, const rft_map &m, int zone) { rfm_s n(1024, 0); for (int i = 0; i < 960; i++) n[i] = (char)(zone ? i & 255 : m.id[i]); for (int c = 0; c < 240; c++) { int x = c % 16, y = c / 16; n[960 + y / 2 * 8 + x / 2] |= (char)(r.cell[c] << ((x & 1) * 2 + (y & 1) * 4)); } return n; }
static rfm_s rft_nes_pal(const rft_set &r) { rfm_s p; for (auto &q : r.pal) for (int i = 0; i < 4; i++) p += (char)rft_nes_no(i < (int)q.size() ? q[i] : q[0]); return p; }
static void rft_nes_show(const rfm_fmt &f, const uint8_t *chr, size_t n, const uint8_t *nam, const uint8_t *pal) { rfm_show(f, [&](int x, int y) { size_t t = nam[y / 8 * 32 + x / 8] + (n > 4096 ? y / 64 * 256 : 0); int k = (t + 1) * 16 > n ? 0 : rft_dot(chr + t * 16, RFT_NES, x & 7, y & 7), a = nam[960 + y / 32 * 8 + x / 32] >> ((x >> 4 & 1) * 2 + (y >> 4 & 1) * 4) & 3; return RFT_PNES[pal[k ? a * 4 + k : 0] & 63]; }); }
// ==== Super NES ====
static int rft_snes_no(uint32_t c) { return rfx_lv(c >> 16 & 255, 5) | rfx_lv(c >> 8 & 255, 5) << 5 | rfx_lv(c & 255, 5) << 10; }
static uint32_t rft_snes_rgb(int v) { return rfx_rgb(rfx_up(v & 31, 5), rfx_up(v >> 5 & 31, 5), rfx_up(v >> 10 & 31, 5)); }
static rfm_s rft_snes_pal(const rft_set &r) { rfm_s p; for (auto &q : r.pal) for (int i = 0; i < r.nc; i++) rft_le(p, i < (int)q.size() ? rft_snes_no(q[i]) : 0); return p; }
static rfm_s rft_snes_rom(const rfm_s &til, const rfm_s &map, const rfm_s &pal) { // LoROM, mode 3: one background of 256 colors
    rfm_s r(131072, 0), c("\x78\x18\xFB\xE2\x20\xC2\x10\xA2\xFF\x1F\x9A\xA9\x8F\x8D\x00\x21\xA2\x01\x00\x9E\x00\x21\xE8\xE0\x34\x00\xD0\xF7", 28); // SEI, native mode, A 8 bits, X 16; screen off; $2101-$2133 = 0
    auto b = [&](std::initializer_list<int> l) { for (int v : l) c += (char)v; }; auto reg = [&](int a, int v) { b({0xA9, v, 0x8D, a & 255, a >> 8}); }; auto reg16 = [&](int a, int v) { b({0xA2, v & 255, v >> 8, 0x8E, a & 255, a >> 8}); };
    auto dma = [&](int mode, int to, int bank, int at, int n) { reg(0x4300, mode); reg(0x4301, to); reg16(0x4302, at); reg(0x4304, bank); reg16(0x4305, n); reg(0x420B, 1); };
    reg(0x2105, 3); reg(0x2107, 0x70); reg(0x212C, 1); reg(0x210E, 0xFF); reg(0x210E, 3); reg(0x2115, 0x80); reg(0x2121, 0); dma(0, 0x22, 0, 0x9000, 512); reg16(0x2116, 0x7000); dma(1, 0x18, 0, 0xA000, 1792); reg16(0x2116, 0); dma(1, 0x18, 1, 0x8000, 32768); dma(1, 0x18, 2, 0x8000, 24576); reg(0x2100, 0x0F); b({0x80, 0xFE});
    r.replace(0, c.size(), c); r.replace(0x1000, pal.size(), pal); r.replace(0x2000, map.size(), map); r.replace(0x8000, til.size(), til);
    rfm_s h = "DRAWPIC"; h.resize(21, ' '); for (int v : {0x20, 0, 7, 0, 1, 0, 0, 0xFF, 0xFF, 0, 0}) h += (char)v; r.replace(0x7FC0, h.size(), h); r[0x7FFD] = (char)0x80; int s = 0; for (char q : r) s += (uint8_t)q; r[0x7FDE] = (char)s; r[0x7FDF] = (char)(s >> 8); r[0x7FDC] = (char)~s; r[0x7FDD] = (char)(~s >> 8); return r;
}
static void rft_snes_show(const rfm_fmt &f, const uint8_t *t, size_t n, const uint8_t *map, const uint8_t *pal, int k) { int z = rft_size(k); rfm_show(f, [&](int x, int y) { const uint8_t *e = map + (y / 8 * 32 + x / 8) * 2; int v = e[0] | e[1] << 8, i = v & 1023; if ((size_t)(i + 1) * z > n) return 0u; int d = rft_dot(t + i * z, k, v & 0x4000 ? 7 - (x & 7) : x & 7, v & 0x8000 ? 7 - (y & 7) : y & 7), c = d && z == 32 ? (v >> 10 & 7) * 16 + d : d; return rft_snes_rgb(pal[c * 2] | pal[c * 2 + 1] << 8); }); }
// ==== Master System ====
static int rft_sms_no(uint32_t c) { return rfx_lv(c >> 16 & 255, 2) | rfx_lv(c >> 8 & 255, 2) << 2 | rfx_lv(c & 255, 2) << 4; }
static uint32_t rft_sms_rgb(int v) { return rfx_rgb((v & 3) * 85, (v >> 2 & 3) * 85, (v >> 4 & 3) * 85); }
#define RFT_SMS_PAL 0x200
#define RFT_SMS_MAP 0x400
#define RFT_SMS_TIL 0x1000
static rfm_s rft_sms_map(const rft_set &r, const rft_map &m) { rfm_s s; for (int i = 0; i < 768; i++) rft_le(s, m.id[i] | m.flip[i] << 9 | r.cell[i] << 11); return s; }
static rfm_s rft_sms_pal(const rft_set &r) { rfm_s s; for (auto &q : r.pal) for (int i = 0; i < 16; i++) s += (char)(i < (int)q.size() ? rft_sms_no(q[i]) : 0); return s; }
static rfm_s rft_sms_rom(const rfm_s &til, const rfm_s &map, const rfm_s &pal) {
    rfm_s r(32768, 0); auto put = [&](int at, const rfm_s &s) { r.replace(at, s.size(), s); }; put(0, rfm_s("\xF3\xED\x56\xC3\x80\0", 6)); put(0x10, "DRAWPIC"); put(0x38, "\xED\x4D"); put(0x66, "\xED\x45"); // DI, IM 1, JP $80; RETI, RETN
    rfm_s c; auto b = [&](std::initializer_list<int> l) { for (int v : l) c += (char)v; }; auto addr = [&](int a, int k) { b({0x3E, a & 255, 0xD3, 0xBF, 0x3E, a >> 8 | k, 0xD3, 0xBF}); }; auto copy = [&](int at, int n) { b({0x21, at & 255, at >> 8, 0x11, n & 255, n >> 8, 0x7E, 0xD3, 0xBE, 0x23, 0x1B, 0x7A, 0xB3, 0x20, 0xF7}); };
    b({0x31, 0xF0, 0xDF, 0x21, 0x40, 0, 0x01, 0xBF, 22, 0xED, 0xB3}); addr(0, 0xC0); copy(RFT_SMS_PAL, 32); addr(0, 0x40); copy(RFT_SMS_TIL, (int)til.size()); addr(0x3800, 0x40); copy(RFT_SMS_MAP, 1536); addr(0x3F00, 0x40); b({0x3E, 0xD0, 0xD3, 0xBE, 0x3E, 0xC0, 0xD3, 0xBF, 0x3E, 0x81, 0xD3, 0xBF, 0x18, 0xFE});
    put(0x80, c); static const uint8_t R[22] = {6, 0x80, 0x80, 0x81, 0xFF, 0x82, 0xFF, 0x83, 0xFF, 0x84, 0xFF, 0x85, 0xFB, 0x86, 0, 0x87, 0, 0x88, 0, 0x89, 0xFF, 0x8A}; put(0x40, rfm_s((const char *)R, 22)); // mode 4, screen off, map at $3800, sprites at $3F00
    put(RFT_SMS_PAL, pal); put(RFT_SMS_MAP, map); put(RFT_SMS_TIL, til); int s = 0; for (int i = 0; i < 0x7FF0; i++) s += (uint8_t)r[i]; put(0x7FF0, rfm_s("TMR SEGA\0\0", 10)); r[0x7FFA] = (char)s; r[0x7FFB] = (char)(s >> 8); r[0x7FFF] = 0x4C; return r;
}
// ==== Genesis / Mega Drive ====
static int rft_md_no(uint32_t c) { return rfx_lv(c >> 16 & 255, 3) << 1 | rfx_lv(c >> 8 & 255, 3) << 5 | rfx_lv(c & 255, 3) << 9; }
static uint32_t rft_md_rgb(int v) { return rfx_rgb(rfx_up(v >> 1 & 7, 3), rfx_up(v >> 5 & 7, 3), rfx_up(v >> 9 & 7, 3)); }
#define RFT_MD_PAL 0x400
#define RFT_MD_TIL 0x480
#define RFT_MD_MAP (RFT_MD_TIL + 35840)
static rfm_s rft_md_pal(const rft_set &r) { rfm_s p; for (auto &q : r.pal) for (int i = 0; i < 16; i++) rfx_w16(p, i < (int)q.size() ? rft_md_no(q[i]) : 0); return p; }
static rfm_s rft_md_rom(const rfm_s &til, const rfm_s &map, const rfm_s &pal) {
    static const uint8_t C[] = {0x46, 0xFC, 0x27, 0, 0x10, 0x39, 0, 0xA1, 0, 1, 2, 0, 0, 0x0F, 0x67, 0x0A, 0x23, 0xFC, 0x53, 0x45, 0x47, 0x41, 0, 0xA1, 0x40, 0, 0x41, 0xF9, 0, 0xC0, 0, 4, 0x43, 0xF9, 0, 0xC0, 0, 0, 0x4A, 0x50, 0x45, 0xFA, 0, 0x7A, 0x30, 0x3C, 0x80, 0, 0x72, 0x12, 0x10, 0x1A, 0x30, 0x80, 6, 0x40, 1, 0, 0x51, 0xC9, 0xFF, 0xF6, // no interrupts, "SEGA" for the lock, 19 registers
        0x20, 0xBC, 0xC0, 0, 0, 0, 0x45, 0xF9, 0, 0, 4, 0, 0x72, 0x3F, 0x32, 0x9A, 0x51, 0xC9, 0xFF, 0xFC, 0x20, 0xBC, 0x40, 0, 0, 0, 0x45, 0xF9, 0, 0, 4, 0x80, 0x32, 0x3C, 0x22, 0xFF, 0x22, 0x9A, 0x51, 0xC9, 0xFF, 0xFC, // 64 colors; 1120 tiles to $0000
        0x20, 0xBC, 0x40, 0, 0, 3, 0x45, 0xF9, 0, 0, 0x90, 0x80, 0x32, 0x3C, 3, 0xFF, 0x22, 0x9A, 0x51, 0xC9, 0xFF, 0xFC, 0x20, 0xBC, 0x78, 0, 0, 3, 0x32, 0x3C, 1, 0xFF, 0x22, 0xBC, 0, 0, 0, 0, 0x51, 0xC9, 0xFF, 0xF8, 0x20, 0xBC, 0x40, 0, 0, 0x10, 0x22, 0xBC, 0, 0, 0, 0, 0x30, 0xBC, 0x81, 0x54, 0x60, 0xFE, // the map to $C000; no sprites, no scroll; screen on
        4, 0x14, 0x30, 0x3C, 6, 0x7C, 0, 0, 0, 0, 0xFF, 0, 0x81, 0x3F, 0, 2, 1, 0, 0, 0};
    rfm_s r(65536, 0); auto put = [&](int at, const rfm_s &s) { r.replace(at, s.size(), s); }; r[1] = 0; r[0] = 0; put(0, rfm_s("\0\xFF\xFE\0\0\0\2\0", 8)); for (int i = 2; i < 64; i++) put(i * 4, rfm_s("\0\0\2\xA0", 4)); put(0x2A0, "\x60\xFE");
    rfm_s h = "SEGA MEGA DRIVE DRAW"; h.resize(32, ' '); rfm_s n = "DRAWPIC"; n.resize(48, ' '); h += n + n + "GM 00000000-00"; put(0x100, h); put(0x190, rfm_s("J               ")); put(0x1A0, rfm_s("\0\0\0\0\0\0\xFF\xFF\0\xFF\0\0\0\xFF\xFF\xFF", 16)); put(0x1B0, rfm_s(64, ' ')); put(0x1F0, "JUE             ");
    put(0x200, rfm_s((const char *)C, sizeof C)); put(RFT_MD_PAL, pal); put(RFT_MD_TIL, til); put(RFT_MD_MAP, map); int s = 0; for (size_t i = 512; i < r.size(); i += 2) s += rfx_r16((const uint8_t *)&r[i]); r[0x18E] = (char)(s >> 8); r[0x18F] = (char)s; return r;
}

// ---- the calls ----
#define RFT_ROM "THE CARTRIDGE STARTS WITH THE PICTURE AND STAYS THERE"
#define RFT_FMTS \
    {"GB-ROM", "GAME BOY", "ROM THAT SHOWS IT", ".gb", 160, 144, 160, 144, "32,768", "", "4 SHADES, 360 TILES. " RFT_ROM}, \
    {"GB-TILES", "GAME BOY", "TILES + MAP", ".2bpp", 160, 144, 160, 144, "UP TO 5,760", "", "2 BITS A DOT, EACH TILE ONCE. THE MAP OF 20 X 18 BESIDE IT, .TILEMAP: 1 BYTE A CELL, 2 WITH MORE THAN 256 TILES"}, \
    {"GB-ASM", "GAME BOY", "TILES FOR AN ASSEMBLER", ".asm", 160, 144, 160, 144, "TEXT", "", "RGBDS: DB LINES, THE TILES, THEN THE MAP"}, \
    {"NES-ROM", "NES", "ROM THAT SHOWS IT", ".nes", 256, 240, 256, 240, "32,784", "", "4 PALETTES OF 3 COLORS + A SHARED ONE, ONE IN 16 X 16. MAPPER 3: EVERY 64 LINES HAVE 256 TILES OF THEIR OWN"}, \
    {"NES-CHR", "NES", "TILES + MAP + PALETTE", ".chr", 256, 240, 256, 240, "UP TO 15,360", "", "BESIDE IT: .NAM (THE MAP AND ITS COLORS, 1,024) AND .PAL (16). MORE THAN 256 TILES: 256 FOR EVERY 64 LINES"}, \
    {"NES-ASM", "NES", "TILES FOR AN ASSEMBLER", ".asm", 256, 240, 256, 240, "TEXT", "", "CA65: .BYTE LINES, THE PALETTE, THE MAP, THE TILES"}, \
    {"SNES-ROM", "SNES", "ROM THAT SHOWS IT", ".sfc", 256, 224, 256, 224, "131,072", "", "MODE 3: 256 COLORS OF 32,768. " RFT_ROM}, \
    {"SNES-4BPP", "SNES", "TILES + MAP + PALETTE", ".4bpp", 256, 224, 256, 224, "UP TO 28,672", "", "MODE 1: 8 PALETTES OF 16, ONE IN 8 X 8. BESIDE IT: .MAP (1,792) AND .PAL (256)"}, \
    {"SNES-ASM", "SNES", "TILES FOR AN ASSEMBLER", ".asm", 256, 224, 256, 224, "TEXT", "", "MODE 1, CA65: .BYTE LINES, THE PALETTE, THE MAP, THE TILES"}, \
    {"SMS-ROM", "SEGA MASTER SYSTEM", "ROM THAT SHOWS IT", ".sms", 256, 192, 256, 192, "32,768", "", "2 PALETTES OF 16 OF 64 COLORS. 448 DIFFERENT TILES AT MOST: THE NEAREST BECOME ONE"}, \
    {"SMS-ASM", "SEGA MASTER SYSTEM", "TILES FOR AN ASSEMBLER", ".asm", 256, 192, 256, 192, "TEXT", "", "WLA-DX: .DB LINES, THE PALETTE, THE MAP, THE TILES"}, \
    {"MD-ROM", "GENESIS", "ROM THAT SHOWS IT", ".gen", 320, 224, 320, 224, "65,536", "", "4 PALETTES OF 15 COLORS + A SHARED ONE, OF 512. ONE IN 8 X 8"}, \
    {"MD-ASM", "GENESIS", "TILES FOR AN ASSEMBLER", ".asm", 320, 224, 320, 224, "TEXT", "", "DC.B LINES, THE PALETTE, THE MAP, THE TILES"},
#define RFT_EXTS ".gb .2bpp .nes .chr .sfc .smc .4bpp .sms .gen"

static bool rft_encode(const rfm_fmt &f, const std::vector<rfm_c3> &src, const rfm_s &o, rfm_s &d) {
    rfm_s id = f.id, k = id.substr(0, id.find('-')); bool rom = id.substr(id.find('-') + 1) == "ROM", as = id.substr(id.find('-') + 1) == "ASM"; char t[80];
    auto said = [&](const rft_map &m, int of) { snprintf(t, sizeof t, m.merged ? "%d TILES, %d MADE THE SAME" : of ? "%d TILES OF %d" : "%d TILES", (int)m.t.size(), m.merged ? m.merged : of); rfm.said = t; };
    if (k == "GB") {
        rfm_pal tint; tint.set(RFT_PGB, 4); std::vector<rfm_c3> ts(src); for (auto &c : ts) c = rfm_tint(tint, c); // by brightness: its screen has one tint
        rfx_pic p = rfx_index(f, ts, o, rfx_list(RFT_PGB, 4)); rft_set r; r.w = 160; r.h = 144; r.aw = r.ah = 8; r.np = 1; r.nc = 4; r.pal = {rfx_list(RFT_PGB, 4)}; r.cell.assign(360, 0); r.v = p.v; rft_map m = rft_tiles(f, r, !rom, false, 0); rfm_s b = rft_bytes(m.t, RFT_2BPP); if (rom) { d = rft_gb_rom(b); return true; }
        rfm_s map; for (int i : m.id) if (m.t.size() > 256) rft_le(map, i); else map += (char)i; said(m, 360); if (as) d = "; 160 x 144, from DRAW: BGP = $E4\n" + rft_asm("db", "$", "Tiles:", b) + rft_asm(m.t.size() > 256 ? "db" : "db", "$", m.t.size() > 256 ? "Map: ; 20 x 18, 2 bytes each" : "Map: ; 20 x 18", map); else { d = b; rfm.more.push_back({".tilemap", map}); } return true;
    }
    if (k == "NES") {
        std::vector<uint32_t> all; for (uint32_t c : RFT_PNES) all.push_back(c); rft_set r = rft_make(f, src, o, 16, 16, 4, 4, true, rfx_of(all.data(), 64), &all); rft_show(f, r); rft_map m = rft_tiles(f, r, !rom, false, 0); bool z = rom || m.t.size() > 256; if (z && !rom) m = rft_tiles(f, r, false, false, 0);
        rfm_s c = rft_bytes(m.t, RFT_NES), n = rft_nes_nam(r, m, z), p = rft_nes_pal(r); if (rom) { d = rft_nes_rom(c, n, p); return true; } if (z) rfm.said = "4 TABLES OF TILES, ONE FOR EVERY 64 LINES"; else said(m, 256);
        if (as) d = "; 256 x 240, from DRAW\n" + rft_asm(".byte", "$", "palette: ; to $3F00", p) + rft_asm(".byte", "$", "map: ; to $2000", n) + rft_asm(".byte", "$", "tiles:", c); else { d = c; rfm.more.push_back({".nam", n}); rfm.more.push_back({".pal", p}); } return true;
    }
    if (k == "SNES") {
        rft_set r; if (rom) { rfx_pic p = rfx_index(f, src, o, rfx_choose(src, 256, rfx_bits(5, 5, 5))); r.w = 256; r.h = 224; r.aw = r.ah = 8; r.np = 1; r.nc = 256; r.pal = {p.pal}; r.cell.assign(896, 0); r.v = p.v; } else { r = rft_make(f, src, o, 8, 8, 8, 16, true, rfx_bits(5, 5, 5)); rft_show(f, r); }
        rft_map m = rft_tiles(f, r, !rom, true, 0); rfm_s c = rft_bytes(m.t, rom ? RFT_SNES8 : RFT_SNES4), n, p = rft_snes_pal(r); for (int i = 0; i < 896; i++) rft_le(n, m.id[i] | r.cell[i] << 10 | m.flip[i] << 14); if (rom) { d = rft_snes_rom(c, n, p); return true; } said(m, 0);
        if (as) d = "; 256 x 224, mode 1, from DRAW\n" + rft_asm(".byte", "$", "palette:", p) + rft_asm(".byte", "$", "map: ; 32 x 28 words", n) + rft_asm(".byte", "$", "tiles: ; 4 bits a dot", c); else { d = c; rfm.more.push_back({".map", n}); rfm.more.push_back({".pal", p}); } return true;
    }
    if (k == "SMS") { rft_set r = rft_make(f, src, o, 8, 8, 2, 16, false, rfx_bits(2, 2, 2)); rft_map m = rft_tiles(f, r, true, true, 448); rft_show(f, r); rfm_s c = rft_bytes(m.t, RFT_SMS), n = rft_sms_map(r, m), p = rft_sms_pal(r); said(m, 448); d = rom ? rft_sms_rom(c, n, p) : "; 256 x 192, from DRAW\n" + rft_asm(".db", "$", "palette:", p) + rft_asm(".db", "$", "map: ; 32 x 24 words, to $3800", n) + rft_asm(".db", "$", "tiles:", c); return true; }
    if (k == "MD") {
        rft_set r = rft_make(f, src, o, 8, 8, 4, 16, true, rfx_bits(3, 3, 3)); rft_show(f, r); rft_map m = rft_tiles(f, r, !rom, true, 0); rfm_s c = rft_bytes(m.t, RFT_MD), n, p = rft_md_pal(r); for (int y = 0; y < (rom ? 32 : 28); y++) for (int x = 0; x < (rom ? 64 : 40); x++) { int i = y * 40 + x; rfx_w16(n, x < 40 && y < 28 ? m.id[i] | m.flip[i] << 11 | r.cell[i] << 13 : 0); }
        if (rom) { d = rft_md_rom(c, n, p); return true; } said(m, 0); d = "; 320 x 224, from DRAW\n" + rft_asm("dc.b", "$", "palette:", p) + rft_asm("dc.b", "$", "map: ; 40 x 28 words", n) + rft_asm("dc.b", "$", "tiles:", c); return true;
    }
    return false;
}
static rfm_s rft_beside(const char *ext) { // the file next to the one being read
    for (auto &q : rfm.more) if (q.first == ext && rfm.side == "*") return q.second; rfm_s s; if (rfm.side.empty() || rfm.side == "*") return s;
    for (int up = 0; up < 2 && s.empty(); up++) { rfm_s n = ext; if (up) for (char &c : n) c = (char)toupper((unsigned char)c); FILE *h = fopen((rfm.side + n).c_str(), "rb"); if (!h) continue; char b[4096]; size_t k; while (s.size() < 200000 && (k = fread(b, 1, sizeof b, h)) > 0) s.append(b, k); fclose(h); } return s;
}
static const char *rft_which(const rfm_s &d, const rfm_s &e) {
    size_t n = d.size(); auto has = [&](size_t at) { return n > at + 7 && !d.compare(at, 7, "DRAWPIC"); };
    if (e == ".gb") return n == 32768 && has(0x134) ? "GB-ROM" : ""; if (e == ".nes") return n == 32784 && has(16 + 0x80) ? "NES-ROM" : ""; if (e == ".sfc" || e == ".smc") return n == 131072 && has(0x7FC0) ? "SNES-ROM" : ""; if (e == ".sms") return n == 32768 && has(0x10) ? "SMS-ROM" : ""; if (e == ".gen") return n == 65536 && has(0x120) ? "MD-ROM" : "";
    if (n % 16 == 0 && n <= 65536) { if (e == ".2bpp") return "GB-TILES"; if (e == ".chr") return "NES-CHR"; if (e == ".4bpp" && n % 32 == 0) return "SNES-4BPP"; } return "";
}
static void rft_sheet(const uint8_t *d, size_t n, int k) { // tiles without a map: 16 in a row, in grays
    int z = rft_size(k), t = (int)(n / z), rows = (t + 15) / 16, top = (1 << z / 8) - 1; rfm.w = 128; rfm.h = rows * 8; rfm.view.assign((size_t)128 * rfm.h, 0xFF000000u); for (int i = 0; i < t; i++) for (int j = 0; j < 64; j++) { int v = rft_dot(d + (size_t)i * z, k, j % 8, j / 8); uint32_t c = k == RFT_2BPP ? RFT_PGB[v] : (uint32_t)(v * 255 / top) * 0x10101u; rfm.view[(size_t)(i / 16 * 8 + j / 8) * 128 + i % 16 * 8 + j % 8] = 0xFF000000u | c; } rfm.said = "THE TILES, 16 IN A ROW (NO MAP BESIDE THEM)";
}
static bool rft_decode(const rfm_fmt &f, const rfm_s &s) {
    rfm_s id = f.id; const uint8_t *d = (const uint8_t *)s.data(); auto u = [](const rfm_s &q) { return (const uint8_t *)q.data(); };
    auto gb = [&](const uint8_t *t, std::function<int(int)> at) { rfm_show(f, [&](int x, int y) { return RFT_PGB[rft_dot(t + at(y / 8 * 20 + x / 8) * 16, RFT_2BPP, x & 7, y & 7)]; }); };
    if (id == "GB-ROM") { gb(d + RFT_GB_TILES, [&](int c) { int i = d[RFT_GB_MAP + c]; return c >= 180 && i < 128 ? i + 256 : i; }); return true; }
    if (id == "GB-TILES") { rfm_s m = rft_beside(".tilemap"); size_t w = m.size() / 360; if (m.size() != 360 && m.size() != 720) { rft_sheet(d, s.size(), RFT_2BPP); return true; } int last = (int)(s.size() / 16) - 1; gb(d, [&](int c) { return std::min(last, w == 2 ? u(m)[c * 2] | u(m)[c * 2 + 1] << 8 : u(m)[c]); }); return true; }
    if (id == "NES-ROM") { rft_nes_show(f, d + 16 + 16384, 16384, d + 16 + RFT_NES_MAP, d + 16 + RFT_NES_PAL); return true; }
    if (id == "NES-CHR") { rfm_s n = rft_beside(".nam"), p = rft_beside(".pal"); if (n.size() < 1024) { rft_sheet(d, s.size(), RFT_NES); return true; } if (p.size() < 16) p = rfm_s("\x0F\x00\x10\x30\x0F\x00\x10\x30\x0F\x00\x10\x30\x0F\x00\x10\x30", 16); rft_nes_show(f, d, s.size(), u(n), u(p)); return true; }
    if (id == "SNES-ROM") { rft_snes_show(f, d + 0x8000, 57344, d + 0x2000, d + 0x1000, RFT_SNES8); return true; }
    if (id == "SNES-4BPP") { rfm_s n = rft_beside(".map"), p = rft_beside(".pal"); if (n.size() < 1792 || p.size() < 256) { rft_sheet(d, s.size(), RFT_SNES4); return true; } rft_snes_show(f, d, s.size(), u(n), u(p), RFT_SNES4); return true; }
    if (id == "SMS-ROM") { rfm_show(f, [&](int x, int y) { const uint8_t *e = d + RFT_SMS_MAP + (y / 8 * 32 + x / 8) * 2; int v = e[0] | e[1] << 8, i = v & 511, k = rft_dot(d + RFT_SMS_TIL + i * 32, RFT_SMS, v & 512 ? 7 - (x & 7) : x & 7, v & 1024 ? 7 - (y & 7) : y & 7); return rft_sms_rgb(d[RFT_SMS_PAL + k + (v & 2048 ? 16 : 0)]); }); return true; }
    if (id == "MD-ROM") { rfm_show(f, [&](int x, int y) { int v = rfx_r16(d + RFT_MD_MAP + (y / 8 * 64 + x / 8) * 2), k = rft_dot(d + RFT_MD_TIL + (v & 2047) * 32, RFT_MD, v & 2048 ? 7 - (x & 7) : x & 7, v & 4096 ? 7 - (y & 7) : y & 7); return rft_md_rgb(rfx_r16(d + RFT_MD_PAL + (k ? (v >> 13 & 3) * 16 + k : 0) * 2)); }); return true; }
    return false;
}
