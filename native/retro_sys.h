// native/retro_sys.h - the rest of the old machines (rfx_), the second half of native/retro_fmt.h: Atari,
// Spectrum, MSX and on. Included by it; same rules: written from the published layouts, decode(encode(x)) ==
// what the preview shows. A format is a row of RFX_F, a CASE in rfx_encode and one in rfx_decode.
//
// Two engines carry most of them: rfx_index (so many colors, any pixel any of them: a fixed palette, or the
// ones that stand for the picture best out of what the machine can make) and rfx_cells (two colors in a
// cell of cw x ch, with a rule which two go together).
// (c) 2026 grymmjack - MIT License
#pragma once
#include <functional>
#include <map>

static const uint32_t RFX_PZX[16] = {0x000000, 0x0100CE, 0xCF0100, 0xCF01CE, 0x00CF15, 0x01CFCF, 0xCFCF15, 0xCFCFCF, 0x000000, 0x0200FD, 0xFF0201, 0xFF02FD, 0x00FF1C, 0x02FFFF, 0xFFFF1D, 0xFFFFFF};
static const uint32_t RFX_PMSX[16] = {0x000000, 0x000000, 0x3EB849, 0x74D07D, 0x5955E0, 0x8076F1, 0xB95E51, 0x65DBEF, 0xDB6559, 0xFF897D, 0xCCC35E, 0xDED087, 0x3AA241, 0xB766B5, 0xCCCCCC, 0xFFFFFF};

struct rfx_pic { std::vector<uint32_t> pal; std::vector<uint8_t> v; }; // the colors; which one each machine pixel is
typedef std::function<uint32_t(uint32_t)> rfx_snap;                      // a color -> the nearest one the machine makes

// bits a channel, spread over 0-255
static int rfx_lv(int v, int bits) { int m = (1 << bits) - 1; return (v * m + 127) / 255; }
static int rfx_up(int v, int bits) { int m = (1 << bits) - 1; return (v * 255 + m / 2) / m; }
static uint32_t rfx_rgb(int r, int g, int b) { return (uint32_t)r << 16 | (uint32_t)g << 8 | (uint32_t)b; }
static rfx_snap rfx_bits(int r, int g, int b) { return [=](uint32_t c) { return rfx_rgb(rfx_up(rfx_lv(c >> 16 & 255, r), r), rfx_up(rfx_lv(c >> 8 & 255, g), g), rfx_up(rfx_lv(c & 255, b), b)); }; }
// one of the n colors at p
static rfx_snap rfx_of(const uint32_t *p, int n) { std::shared_ptr<rfm_pal> q(new rfm_pal); q->set(p, n); return [q](uint32_t c) { return q->c[rfm_near(*q, rfm_rgb(c))]; }; }

static bool rfx_darker(uint32_t a, uint32_t b) { auto l = [](uint32_t c) { return (c >> 16 & 255) * 3 + (c >> 8 & 255) * 6 + (c & 255) * 2; }; return l(a) != l(b) ? l(a) < l(b) : a < b; }
// n colors of the machine's that stand for the picture best, darkest first; all of them when there are no more
static std::vector<uint32_t> rfx_choose(const std::vector<rfm_c3> &src, int n, const rfx_snap &snap) {
    std::map<uint32_t, int> raw, cnt; for (auto &c : src) raw[rfm_int_of(c)]++; for (auto &q : raw) cnt[snap(q.first)] += q.second;
    typedef std::pair<uint32_t, int> K; std::vector<K> all(cnt.begin(), cnt.end()); std::vector<uint32_t> pal;
    auto ch = [](uint32_t c, int a) { return (int)(c >> (16 - a * 8) & 255); };
    if ((int)all.size() <= n) for (auto &q : all) pal.push_back(q.first);
    else {
        std::vector<std::vector<K>> bx(1, all);
        while ((int)bx.size() < n) { // the box with the most spread x weight, in two
            int best = -1, axis = 0; double bs = 0;
            for (size_t b = 0; b < bx.size(); b++) if (bx[b].size() > 1) { double t = 0; for (auto &q : bx[b]) t += q.second; for (int a = 0; a < 3; a++) { int lo = 255, hi = 0; for (auto &q : bx[b]) { int v = ch(q.first, a); lo = std::min(lo, v); hi = std::max(hi, v); } double s = (double)(hi - lo) * (hi - lo) * sqrt(t) * (a == 1 ? 1.4 : a ? .7 : .9); if (s > bs) bs = s, best = (int)b, axis = a; } }
            if (best < 0) break;
            auto &c = bx[best]; std::sort(c.begin(), c.end(), [&](const K &p, const K &q) { int a = ch(p.first, axis), b = ch(q.first, axis); return a != b ? a < b : p.first < q.first; });
            double t = 0, s = 0; for (auto &q : c) t += q.second; size_t k = 0; while (k + 2 < c.size() && s + c[k].second < t / 2) s += c[k++].second;
            std::vector<K> nb(c.begin() + k + 1, c.end()); c.resize(k + 1); bx.push_back(nb);
        }
        for (auto &b : bx) { double s[3] = {0, 0, 0}, t = 0; for (auto &q : b) { for (int a = 0; a < 3; a++) s[a] += (double)ch(q.first, a) * q.second; t += q.second; } pal.push_back(rfx_rgb((int)(s[0] / t + .5), (int)(s[1] / t + .5), (int)(s[2] / t + .5))); }
        for (int it = 0; it < 4; it++) {
            rfm_pal p; p.set(pal.data(), (int)pal.size()); std::vector<double> s(pal.size() * 4, 0);
            for (auto &q : all) { int b = rfm_near(p, rfm_rgb(q.first)); for (int a = 0; a < 3; a++) s[b * 4 + a] += (double)ch(q.first, a) * q.second; s[b * 4 + 3] += q.second; }
            for (size_t i = 0; i < pal.size(); i++) if (s[i * 4 + 3] > 0) { double t = s[i * 4 + 3]; pal[i] = rfx_rgb((int)(s[i * 4] / t + .5), (int)(s[i * 4 + 1] / t + .5), (int)(s[i * 4 + 2] / t + .5)); }
        }
        for (auto &c : pal) c = snap(c);
    }
    std::sort(pal.begin(), pal.end(), rfx_darker); pal.erase(std::unique(pal.begin(), pal.end()), pal.end()); return pal;
}
static void rfx_show(const rfm_fmt &f, const rfx_pic &p) { rfm_show(f, [&](int x, int y) { size_t i = p.v[(size_t)y * f.w + x]; return i < p.pal.size() ? p.pal[i] & 0xFFFFFF : 0u; }); }
static rfx_pic rfx_index(const rfm_fmt &f, const std::vector<rfm_c3> &src, const rfm_s &o, const std::vector<uint32_t> &pal) {
    rfx_pic r; r.pal = pal; rfm_pal p; p.set(pal.data(), (int)pal.size());
    r.v = rfm_map(src, f.w, f.h, rfm_dither_of(o), [&](int, int) -> const rfm_pal & { return p; }, [](int, int) { return 0xFFFFFFFFu; }); rfx_show(f, r); return r;
}
static std::vector<uint32_t> rfx_list(const uint32_t *p, int n) { return std::vector<uint32_t>(p, p + n); }

// Two colors in every cell of cw x ch: a <= b of pal for each (a == b: one color). use: the pens there are;
// pair(a, b): do they go together. A cell with more is a clash.
struct rfx_two { rfx_pic p; std::vector<uint8_t> a, b; int cols; };
static rfx_two rfx_cells(const rfm_fmt &f, const std::vector<rfm_c3> &src, const rfm_s &o, const uint32_t *pal, int n, int cw, int ch, uint32_t use, const std::function<bool(int, int)> &pair) {
    rfx_two r; r.p.pal = rfx_list(pal, n); r.cols = f.w / cw; int rows = f.h / ch, N = r.cols * rows; r.a.resize(N); r.b.resize(N); rfm_dither di = rfm_dither_of(o); rfm_pal p; p.set(pal, n); std::vector<float> dd(n * n); for (int i = 0; i < n * n; i++) dd[i] = rfm_d(p.sp[i / n], p.sp[i % n]);
    auto palAt = [&](int, int) -> const rfm_pal & { return p; }; auto all = [&](int, int) { return use; }; auto pens = rfm_map(src, f.w, f.h, di, palAt, all), plain = di.kind ? rfm_map(src, f.w, f.h, {0, 1}, palAt, all) : pens; std::vector<uint32_t> mask(N);
    for (int c = 0; c < N; c++) {
        int h[32] = {0}; uint32_t seen = 0; for (int y = 0; y < ch; y++) for (int x = 0; x < cw; x++) { size_t at = (size_t)(c / r.cols * ch + y) * f.w + c % r.cols * cw + x; h[pens[at]]++; seen |= 1u << plain[at]; }
        float bd = 1e30f; int A = 0, B = 0;
        for (int a = 0; a < n; a++) if (use >> a & 1) for (int b = a; b < n; b++) if (use >> b & 1 && pair(a, b)) { float s = 0; for (int i = 0; i < n && s < bd; i++) if (h[i]) s += h[i] * std::min(dd[i * n + a], dd[i * n + b]); if (s < bd) bd = s, A = a, B = b; }
        int k = 0, q[32]; for (int i = 0; i < n; i++) if (seen >> i & 1) q[k++] = i; if (k > 2 || (k == 2 && !pair(q[0], q[1]))) rfm_mark(f, c % r.cols * cw, c / r.cols * ch, cw, ch);
        int one = -1, m = 0; for (int i = 0; i < n; i++) if (h[i]) one = i, m++; if (m == 1 && use >> one & 1 && bd == 0) A = B = one; // (after the dither: a flat cell may be a mix)
        r.a[c] = (uint8_t)A; r.b[c] = (uint8_t)B; mask[c] = 1u << A | 1u << B;
    }
    r.p.v = rfm_map(src, f.w, f.h, di, palAt, [&](int x, int y) { return mask[y / ch * r.cols + x / cw]; }); rfx_show(f, r.p); return r;
}
static bool rfx_any(int, int) { return true; }
// 8 pixels from (x, y) as a byte, left = 128, set where they are pen k
static int rfx_byte(const rfm_fmt &f, const rfx_pic &p, int x, int y, int k) { int b = 0; for (int i = 0; i < 8; i++) b = b << 1 | (p.v[(size_t)y * f.w + x + i] == k); return b; }
static void rfx_w16(rfm_s &d, int v) { d += (char)(v >> 8); d += (char)v; } // high byte first
static int rfx_r16(const uint8_t *p) { return p[0] << 8 | p[1]; }

// ==== Atari ST ====
static int rfx_st_word(uint32_t c, bool ste) { auto q = [&](int v) { int i = rfx_lv(v, ste ? 4 : 3); return ste ? i >> 1 | (i & 1) << 3 : i; }; return q(c >> 16 & 255) << 8 | q(c >> 8 & 255) << 4 | q(c & 255); }
static uint32_t rfx_st_color(int w, bool ste) { auto q = [&](int v) { v &= 15; return ste ? rfx_up((v & 7) << 1 | v >> 3, 4) : rfx_up(v & 7, 3); }; return rfx_rgb(q(w >> 8), q(w >> 4), q(w)); }
static rfm_s rfx_planes(const std::vector<uint8_t> &v, int w, int h, int planes, bool byLine) { // words of the planes in turn, or a line of each
    rfm_s d; for (int y = 0; y < h; y++) { std::vector<int> t((size_t)planes * w / 16, 0); for (int x = 0; x < w; x++) for (int p = 0; p < planes; p++) if (v[(size_t)y * w + x] >> p & 1) t[p * (w / 16) + x / 16] |= 0x8000 >> (x & 15);
        if (byLine) for (int q : t) rfx_w16(d, q); else for (int x = 0; x < w / 16; x++) for (int p = 0; p < planes; p++) rfx_w16(d, t[p * (w / 16) + x]); } return d;
}
static std::vector<uint8_t> rfx_unplanes(const uint8_t *d, int w, int h, int planes, bool byLine) {
    std::vector<uint8_t> v((size_t)w * h, 0); int W = w / 16; for (int y = 0; y < h; y++) for (int x = 0; x < w; x++) for (int p = 0; p < planes; p++) { int at = (y * W * planes + (byLine ? p * W + x / 16 : x / 16 * planes + p)) * 2; if (rfx_r16(d + at) >> (15 - (x & 15)) & 1) v[(size_t)y * w + x] |= 1 << p; } return v;
}
static rfm_s rfx_st(const rfm_fmt &f, const std::vector<rfm_c3> &src, const rfm_s &o) {
    int res = f.h == 400 ? 2 : f.w == 640 ? 1 : 0, planes = 4 >> res; bool ste = res < 2 && rfm_int(o, "STE", 0); rfx_pic p; static const uint32_t BW[2] = {0xFFFFFF, 0};
    if (res == 2) p = rfx_index(f, src, o, rfx_list(BW, 2)); else p = rfx_index(f, src, o, rfx_choose(src, 1 << planes, rfx_bits(ste ? 4 : 3, ste ? 4 : 3, ste ? 4 : 3)));
    rfm_s pal; for (int i = 0; i < 16; i++) rfx_w16(pal, i < (int)p.pal.size() ? rfx_st_word(p.pal[i], ste) : 0); rfm_s head; rfm.said = ste ? "NEEDS AN STE" : "";
    if (!strcmp(f.id, "ST-NEO")) { rfx_w16(head, 0); rfx_w16(head, res); head += pal + "        .   "; for (int v : {0, 0, 0, 0, 0, 320, 200}) rfx_w16(head, v); head.resize(128, 0); return head + rfx_planes(p.v, f.w, f.h, planes, false); }
    if (f.id[4] == 'I') { rfx_w16(head, res); return head + pal + rfx_planes(p.v, f.w, f.h, planes, false); }
    rfx_w16(head, 0x8000 | res); head += pal; rfm_s raw = rfx_planes(p.v, f.w, f.h, planes, true); int bw = f.w / 8; for (size_t i = 0; i < raw.size(); i += bw) head += rfm_packbits((const uint8_t *)raw.data() + i, bw); return head + rfm_s(32, 0);
}
static bool rfx_st_show(const rfm_fmt &f, const rfm_s &s) {
    int res = f.h == 400 ? 2 : f.w == 640 ? 1 : 0, planes = 4 >> res; bool neo = !strcmp(f.id, "ST-NEO"), packed = f.id[4] == 'C'; const uint8_t *d = (const uint8_t *)s.data(); size_t at = neo ? 128 : 34; const uint8_t *q = d + (neo ? 4 : 2); rfx_pic p; rfm_s u;
    if (packed) { size_t i = at; while (i < s.size() && u.size() < 32000) { int c = (int8_t)s[i++]; if (c >= 0) { u += s.substr(i, c + 1); i += c + 1; } else if (c != -128 && i < s.size()) u.append(1 - c, s[i++]); } if (u.size() < 32000) return false; d = (const uint8_t *)u.data(); at = 0; }
    bool ste = false; for (int i = 0; i < 1 << planes; i++) if (rfx_r16(q + i * 2) & 0x888) ste = true;
    if (res == 2) { bool inv = !(rfx_r16(q) & 1) && (rfx_r16(q + 2) & 1); p.pal = inv ? std::vector<uint32_t>{0, 0xFFFFFF} : std::vector<uint32_t>{0xFFFFFF, 0}; } else for (int i = 0; i < 1 << planes; i++) p.pal.push_back(rfx_st_color(rfx_r16(q + i * 2), ste));
    p.v = rfx_unplanes(d + at, f.w, f.h, planes, packed); rfx_show(f, p); return true;
}

// ==== Sinclair ====
static int rfx_zx_at(int x, int y) { return (y & 0xC0) << 5 | (y & 7) << 8 | (y & 0x38) << 2 | x >> 3; }
static int rfx_zx_attr(int a, int b) { int br = (a | b) & 8 ? 64 : 0; return br | (a & 7) << 3 | (b & 7); } // a paper, b ink
static rfm_s rfx_zx(const rfm_fmt &f, const std::vector<rfm_c3> &src, const rfm_s &o) {
    bool tx = f.id[0] == 'T'; rfx_two r = rfx_cells(f, src, o, RFX_PZX, 16, 8, tx ? 1 : 8, 0xFEFF, [](int a, int b) { return !a || !b || a >> 3 == b >> 3; }); rfm_s d(tx ? 12288 : 6912, 0);
    for (int y = 0; y < 192; y++) for (int x = 0; x < 256; x += 8) { int c = (tx ? y : y / 8) * 32 + x / 8, a = r.a[c], b = r.b[c]; d[rfx_zx_at(x, y)] = (char)(a == b ? 0 : rfx_byte(f, r.p, x, y, b)); d[6144 + (tx ? rfx_zx_at(x, y) : c)] = (char)rfx_zx_attr(a, b); }
    if (strcmp(f.id, "ZX-TAP")) return d;
    rfm_s bas("\0\12\5\0\xEF\"\"\xAA\r\0\24\5\0\xF2" "0\x0E\0\0\0\0\0\r", 23), t; bas[11] = 9; rfm_s nm = rfm_disk_name(o).substr(0, 10); nm.resize(10, ' '); // 10 LOAD ""SCREEN$  20 PAUSE 0
    auto blk = [&](int flag, const rfm_s &b) { int n = (int)b.size() + 2, x = flag; t += (char)n; t += (char)(n >> 8); t += (char)flag; t += b; for (char c : b) x ^= (uint8_t)c; t += (char)x; };
    auto head = [&](int type, int len, int p1, int p2) { rfm_s h(1, (char)type); h += nm; for (int v : {len, p1, p2}) { h += (char)v; h += (char)(v >> 8); } blk(0, h); };
    head(0, (int)bas.size(), 10, (int)bas.size()); blk(255, bas); head(3, 6912, 16384, 32768); blk(255, d); return t;
}
static void rfx_zx_show(const rfm_fmt &f, const uint8_t *d, const uint8_t *plus = 0) {
    bool tx = f.id[0] == 'T';
    if (plus) { rfm_show(f, [&](int x, int y) { int at = rfx_zx_at(x, y), t = d[6144 + (tx ? at : y / 8 * 32 + x / 8)], k = d[at] >> (7 - (x & 7)) & 1, c = plus[(t >> 6) * 16 + (k ? t & 7 : 8 + (t >> 3 & 7))], b = c & 3; return rfx_rgb(rfx_up(c >> 2 & 7, 3), rfx_up(c >> 5, 3), rfx_up(b << 1 | (b ? 1 : 0), 3)); }); return; } // ULAplus: 64 colors G3 R3 B2 behind the screen
    rfm_show(f, [&](int x, int y) { int at = rfx_zx_at(x, y), t = d[6144 + (tx ? at : y / 8 * 32 + x / 8)], k = d[at] >> (7 - (x & 7)) & 1; return RFX_PZX[(k ? t & 7 : t >> 3 & 7) | (t & 64 ? 8 : 0)]; });
}
static const int RFX_P81 = 16393, RFX_D81 = 16509; // where a .p file begins; where the program does
static rfm_s rfx_zx81(const rfm_fmt &f, const std::vector<rfm_c3> &src, const rfm_s &o) { // paper is white, blocks are black
    static const uint32_t BW[2] = {0xFFFFFF, 0}; rfx_pic p = rfx_index(f, src, o, rfx_list(BW, 2)); rfm_s prog, dis;
    auto le = [](rfm_s &s, int v) { s += (char)v; s += (char)(v >> 8); };
    prog += (char)0; prog += (char)10; le(prog, 10); prog += (char)0xEC; prog += (char)0x1D; prog += (char)0x1C; prog += (char)0x7E; prog += (char)0x84; prog += (char)0x20; prog += rfm_s(3, 0); prog += (char)0x76; // GOTO "10" + its number, 10 = exponent $84, $20
    dis += (char)0x76; for (int y = 0; y < 24; y++) { for (int x = 0; x < 32; x++) { auto q = [&](int i, int j) { return (int)p.v[(y * 2 + j) * 64 + x * 2 + i]; }; int c = q(0, 0) | q(1, 0) << 1 | q(0, 1) << 2; if (q(1, 1)) c = 128 | (c ^ 7); dis += (char)c; } dis += (char)0x76; }
    int df = RFX_D81 + (int)prog.size(), vars = df + (int)dis.size(), el = vars + 1; rfm_s s(RFX_D81 - RFX_P81, 0); auto w = [&](int a, int v) { s[a - RFX_P81] = (char)v; s[a + 1 - RFX_P81] = (char)(v >> 8); };
    w(16394, 10); w(16396, df); w(16398, df + 1); w(16400, vars); w(16404, el); w(16406, el + 4); w(16410, el + 5); w(16412, el + 5); w(16415, 0x405D); s[16418 - RFX_P81] = 2; w(16421, 0xFFFF); s[16423 - RFX_P81] = (char)255; s[16424 - RFX_P81] = 55; w(16425, RFX_D81); w(16427, 0xFFFE & 0xFFFF); w(16432, 0x0C8D); w(16436, 0xF5A3); s[16440 - RFX_P81] = (char)0xBC; w(16441, 0x1821); s[16443 - RFX_P81] = 0x40; s[16444 + 32 - RFX_P81] = 0x76;
    return s + prog + dis + rfm_s(1, (char)0x80);
}
static bool rfx_zx81_show(const rfm_fmt &f, const rfm_s &d) { // the screen of any .p file
    if (d.size() < 130) return false; int df = ((uint8_t)d[3] | (uint8_t)d[4] << 8) - RFX_P81; if (df < 100 || df >= (int)d.size() || (uint8_t)d[df] != 0x76) return false;
    rfx_pic p; p.pal = {0xFFFFFF, 0}; p.v.assign(64 * 48, 0); size_t i = df + 1; bool other = false, any = false;
    for (int y = 0; y < 24; y++) { for (int x = 0; x < 33 && i < d.size(); x++) { int c = (uint8_t)d[i++]; if (c == 0x76) break; if (x == 32) return false; if ((c & 127) > 7) { other = true; continue; } int k = c & 7; if (c & 128) k = (k ^ 7) | 8; any |= k != 0; for (int j = 0; j < 4; j++) if (k >> j & 1) p.v[(y * 2 + j / 2) * 64 + x * 2 + (j & 1)] = 1; } }
    if (other && !any) return false; if (other) rfm.said = "ITS LETTERS ARE LEFT OUT"; rfx_show(f, p); return true;
}

// ==== MSX, ColecoVision: the same video chip ====
static rfm_s rfu_vdp_rom(bool msx, const rfm_s &pat, const rfm_s &col);
static rfm_s rfx_vdp(const rfm_fmt &f, const std::vector<rfm_c3> &src, const rfm_s &o) {
    rfx_two r = rfx_cells(f, src, o, RFX_PMSX, 16, 8, 1, 0xFFFE, rfx_any); rfm_s pat(6144, 0), col(6144, 0); // pen 0 is see-through
    for (int y = 0; y < 192; y++) for (int x = 0; x < 256; x += 8) { int c = y * 32 + x / 8, at = y / 8 * 256 + x + (y & 7), a = r.a[c], b = r.b[c]; pat[at] = (char)(a == b ? 0 : rfx_byte(f, r.p, x, y, b)); col[at] = (char)(b << 4 | a); }
    if (strstr(f.id, "-ROM")) return rfu_vdp_rom(f.id[0] == 'M', pat, col);
    if (f.id[0] == 'C' && f.id[4] == 'R') return pat + col;
    if (f.id[0] == 'C') { rfm_s t = "; 256 x 192, graphics II, from DRAW\n"; char b[16]; for (int k = 0; k < 2; k++) { t += k ? "\ncolors:   ; to VRAM $2000\n" : "\npatterns: ; to VRAM $0000\n"; const rfm_s &s = k ? col : pat; for (int i = 0; i < 6144; i += 8) { t += "    db "; for (int j = 0; j < 8; j++) { snprintf(b, sizeof b, "%s$%02X", j ? "," : "", (uint8_t)s[i + j]); t += b; } t += "\n"; } } return t; }
    rfm_s v(0x3800, 0); v.replace(0, 6144, pat); for (int i = 0; i < 768; i++) v[0x1800 + i] = (char)i; for (int i = 0; i < 32; i++) v[0x1B00 + i * 4] = (char)209; v.replace(0x2000, 6144, col); // (sprites off the screen)
    static const uint8_t P[32] = {0, 0, 0, 0, 0x11, 6, 0x33, 7, 0x17, 1, 0x27, 3, 0x51, 1, 0x27, 6, 0x71, 1, 0x73, 3, 0x61, 6, 0x64, 6, 0x11, 4, 0x65, 2, 0x55, 5, 0x77, 7}; memcpy(&v[0x1B80], P, 32);
    rfm_s h; h += (char)0xFE; for (int b : {0, 0, 0xFF, 0x37, 0, 0}) h += (char)b; return h + v;
}
static void rfx_vdp_show(const rfm_fmt &f, const uint8_t *pat, const uint8_t *nam, const uint8_t *col) {
    rfm_show(f, [&](int x, int y) { int c = y / 8 * 32 + x / 8, at = (y / 64 * 256 + (nam ? nam[c] : c & 255)) * 8 + (y & 7), k = pat[at] >> (7 - (x & 7)) & 1; return RFX_PMSX[k ? col[at] >> 4 : col[at] & 15]; });
}

#include "retro_tiles.h"
#include "retro_micros.h"

// ==== the formats ====
#define RFX_STE "STE=CHECK:0:STE COLORS (4096, NOT 512);"
static const rfm_fmt RFX_F[] = {
    {"ST-PI1", "ATARI ST LOW", "DEGAS", ".pi1", 320, 200, 320, 200, "32,034", RFX_STE, "16 COLORS OF 512, 4 BITPLANES"},
    {"ST-PC1", "ATARI ST LOW", "DEGAS ELITE, PACKED", ".pc1", 320, 200, 320, 200, "UP TO 32,066", RFX_STE, "THE SAME, RUNS OF THE SAME BYTE PACKED"},
    {"ST-NEO", "ATARI ST LOW", "NEOCHROME", ".neo", 320, 200, 320, 200, "32,128", RFX_STE, "16 COLORS OF 512"},
    {"ST-PI2", "ATARI ST MEDIUM", "DEGAS", ".pi2", 640, 200, 640, 200, "32,034", RFX_STE, "4 COLORS OF 512. ITS PIXELS ARE TWICE AS TALL AS WIDE"},
    {"ST-PC2", "ATARI ST MEDIUM", "DEGAS ELITE, PACKED", ".pc2", 640, 200, 640, 200, "UP TO 32,066", RFX_STE, "THE SAME, RUNS OF THE SAME BYTE PACKED"},
    {"ST-PI3", "ATARI ST HIGH", "DEGAS", ".pi3", 640, 400, 640, 400, "32,034", "", "BLACK AND WHITE"},
    {"ST-PC3", "ATARI ST HIGH", "DEGAS ELITE, PACKED", ".pc3", 640, 400, 640, 400, "UP TO 32,066", "", "THE SAME, RUNS OF THE SAME BYTE PACKED"},
    {"ZX-SCR", "ZX SPECTRUM", "SCREEN$", ".scr", 256, 192, 256, 192, "6,912", "", "LOAD \"\" SCREEN$, AT 16384. TWO COLORS IN 8 X 8, BOTH BRIGHT OR BOTH NOT"},
    {"ZX-TAP", "ZX SPECTRUM", "TAPE THAT SHOWS IT", ".tap", 256, 192, 256, 192, "6,985", "", "LOAD \"\": A BASIC LOADER, THEN THE SCREEN$"},
    {"TX-SCR", "TIMEX 2048", "HI-COLOR SCREEN", ".scr", 256, 192, 256, 192, "12,288", "", "TWO COLORS IN EVERY 8 X 1: THE DOTS, THEN THE COLORS"},
    {"ZX81-P", "ZX81", "PROGRAM THAT SHOWS IT", ".p", 64, 48, 64, 48, "924", "", "LOAD \"\": THE PICTURE IS THE SCREEN IT COMES WITH. NEEDS 16K"},
    {"MSX-SC2", "MSX", "SCREEN 2", ".sc2", 256, 192, 256, 192, "14,343", "", "BLOAD \"NAME.SC2\",S. TWO COLORS IN EVERY 8 X 1"},
    {"COL-RAW", "COLECOVISION", "PATTERNS + COLORS", ".pc", 256, 192, 256, 192, "12,288", "", "GRAPHICS II: 6,144 BYTES OF PATTERNS (VRAM $0000), 6,144 OF COLORS ($2000)"},
    {"COL-ASM", "COLECOVISION", "TABLES FOR AN ASSEMBLER", ".asm", 256, 192, 256, 192, "TEXT", "", "DB LINES: THE PATTERNS, THEN THE COLORS"},
    RFU_FMTS
    RFT_FMTS
};
static const int RFX_N = sizeof RFX_F / sizeof *RFX_F;

// ==== the calls ====
static bool rfx_encode(const rfm_fmt &f, const std::vector<rfm_c3> &src, const rfm_s &o, rfm_s &d) {
    rfm_s id = f.id, k = id.substr(0, id.find('-'));
    if (k == "ST") d = rfx_st(f, src, o);
    else if (k == "ZX" || k == "TX") d = rfx_zx(f, src, o);
    else if (k == "ZX81") d = rfx_zx81(f, src, o);
    else if (k == "MSX" || k == "COL") d = rfx_vdp(f, src, o);
    else return rfu_encode(f, src, o, d) || rft_encode(f, src, o, d);
    return true;
}
// extensions of files these write or read
#define RFX_EXTS ".pi1 .pc1 .neo .pi2 .pc2 .pi3 .pc3 .scr .tap .p .sc2 .pc " RFT_EXTS " " RFU_EXTS
static size_t rfx_tap(const rfm_s &d) { // where a tape's first screen's bytes are, 0 = there is none
    for (size_t i = 0; i + 4 < d.size();) { size_t n = (uint8_t)d[i] | (uint8_t)d[i + 1] << 8; if (n == 6914 && (uint8_t)d[i + 2] == 255 && i + 2 + n <= d.size()) return i + 3; i += n + 2; if (n < 2) break; } return 0; }
static const char *rfx_which(const rfm_s &d, const rfm_s &e) { // the format of these bytes ("": none)
    size_t n = d.size(); const uint8_t *p = (const uint8_t *)d.data(); if (n < 40) return "";
    if (e.size() == 4 && e[1] == 'p' && (e[2] == 'i' || e[2] == 'c') && e[3] >= '1' && e[3] <= '3') { // (what is in it counts, not the number in its name)
        int h = rfx_r16(p); static const char *I[3] = {"ST-PI1", "ST-PI2", "ST-PI3"}, *C[3] = {"ST-PC1", "ST-PC2", "ST-PC3"}; if ((h & 0x7FFF) > 2) return ""; if (h & 0x8000) return n < 40000 ? C[h & 3] : ""; return n == 32034 || n == 32066 || n == 32128 ? I[h] : ""; }
    if (e == ".neo") return n == 32128 && rfx_r16(p) == 0 && rfx_r16(p + 2) == 0 ? "ST-NEO" : "";
    if (e == ".scr") return n == 6912 || n == 6976 ? "ZX-SCR" : n == 12288 || n == 12289 || n == 12352 ? "TX-SCR" : rfu_which(d, e);
    if (e == ".tap") return rfx_tap(d) ? "ZX-TAP" : rfu_which(d, e);
    if (e == ".p") return n < 16384 ? "ZX81-P" : "";
    if (e == ".sc2") return p[0] == 0xFE && n >= 7 + 0x3800 ? "MSX-SC2" : "";
    if (e == ".pc") return n == 12288 ? "COL-RAW" : "";
    const char *u = rfu_which(d, e); return *u ? u : rft_which(d, e);
}
static bool rfx_decode(const rfm_fmt &f, const rfm_s &d) {
    rfm_s id = f.id, k = id.substr(0, id.find('-')); const uint8_t *p = (const uint8_t *)d.data();
    if (k == "ST") return rfx_st_show(f, d);
    if (id == "ZX-TAP") { rfx_zx_show(f, p + rfx_tap(d)); return true; }
    if (k == "ZX" || k == "TX") { rfx_zx_show(f, p, d.size() == 6976 ? p + 6912 : d.size() == 12352 ? p + 12288 : 0); return true; }
    if (k == "ZX81") return rfx_zx81_show(f, d);
    if (id == "MSX-SC2") { rfx_vdp_show(f, p + 7, p + 7 + 0x1800, p + 7 + 0x2000); return true; }
    if (id == "COL-RAW") { rfx_vdp_show(f, p, 0, p + 6144); return true; }
    return rfu_decode(f, d) || rft_decode(f, d);
}
