// netpbm.h - the Netpbm pictures, in and out: .pbm (black + white), .pgm (gray), .ppm (color), .pam (color
// with transparency), .pnm (any of the first three). TOOLS/NETPBM (NPM_) feeds it; DEV/netpbm/unit.cpp tests it.
//   out  P1 - P3 plain text, a row of the picture on lines of its own, none longer than 70; P4 - P6 bytes; P7
//   in   all seven, comments, any highest value up to 65535, two bytes a sample; a file that ends early gives
//        what it has (the rest see-through), and says so
#ifndef DRAW_NETPBM_H
#define DRAW_NETPBM_H
#include <algorithm>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <string>
#include <vector>

namespace npm {
enum { AUTO = 0, PBM = 1, PGM = 2, PPM = 3, PAM = 4 };
struct Pic { int w = 0, h = 0, kind = 0; bool text = false; std::vector<uint32_t> px; std::string out, said, err; };
inline Pic &pic() { static Pic p; return p; }
inline int gray(uint32_t c) { return (int)(((c >> 16 & 255) * 299 + (c >> 8 & 255) * 587 + (c & 255) * 114 + 500) / 1000); }
inline uint32_t rgb(int r, int g, int b, int a = 255) { return (uint32_t)a << 24 | (uint32_t)r << 16 | (uint32_t)g << 8 | (uint32_t)b; }
inline bool blank(int c) { return c == ' ' || c == '\t' || c == '\n' || c == '\r' || c == '\v' || c == '\f'; }

struct In {
    const unsigned char *b; size_t n, at;
    void skip() { while (at < n) { if (b[at] == '#') { while (at < n && b[at] != '\n' && b[at] != '\r') at++; } else if (blank(b[at])) at++; else break; } }
    int num() { // the next number, -1 = none (what is no digit ends the picture)
        skip(); if (at >= n || b[at] < '0' || b[at] > '9') return -1;
        int64_t v = 0; while (at < n && b[at] >= '0' && b[at] <= '9') { v = std::min<int64_t>(v * 10 + (b[at] - '0'), 1000000000); at++; }
        return (int)v;
    }
    int bit() { skip(); if (at >= n || (b[at] != '0' && b[at] != '1')) return -1; return b[at++] - '0'; }
    std::string line() { std::string s; while (at < n && b[at] != '\n') { if (b[at] != '\r') s += (char)b[at]; at++; } if (at < n) at++; return s; }
};

inline bool fail(const char *t) { pic().err = t; pic().w = pic().h = 0; pic().px.clear(); return false; }

inline bool decode(const unsigned char *b, size_t n) {
    Pic &p = pic(); p = Pic();
    if (n < 3 || b[0] != 'P' || b[1] < '1' || b[1] > '7') return fail("not a Netpbm picture");
    int m = b[1] - '0', w = -1, h = -1, top = 1, d = 1; In in = {b, n, 2};
    if (m == 7) {
        if (!blank(b[2])) return fail("not a Netpbm picture");
        in.line(); d = -1; top = -1; bool end = false;
        while (in.at < n && !end) {
            std::string s = in.line(), k; size_t i = s.find_first_not_of(" \t"); if (i == std::string::npos || s[i] == '#') continue;
            size_t e = s.find_first_of(" \t", i); k = s.substr(i, e == std::string::npos ? e : e - i); int v = e == std::string::npos ? -1 : atoi(s.c_str() + e);
            if (k == "ENDHDR") end = true; else if (k == "WIDTH") w = v; else if (k == "HEIGHT") h = v; else if (k == "DEPTH") d = v; else if (k == "MAXVAL") top = v;
        }
        if (!end || d < 1 || d > 64) return fail("its header is not complete");
    } else {
        if (!blank(b[2]) && b[2] != '#') return fail("not a Netpbm picture");
        w = in.num(); h = in.num(); if (m != 1 && m != 4) top = in.num();
        if (m == 3 || m == 6) d = 3;
    }
    if (w < 1 || h < 1) return fail("its header is not complete");
    if (w > 32767 || h > 32767 || (int64_t)w * h > 100000000) return fail("too big");
    if (top < 1 || top > 65535) return fail("its highest value has to be 1 to 65535");
    p.kind = m == 7 ? PAM : (m - 1) % 3 + 1; p.text = m < 4;
    const int64_t want = (int64_t)w * h; int64_t got = 0; std::vector<uint32_t> px((size_t)want, 0);
    auto sc = [top](int v) { return (int)(((int64_t)std::min(v, top) * 255 + top / 2) / top); };
    if (m >= 4 && m < 7) { // one blank ends the header; a CR LF there when the length says so
        const int64_t need = m == 4 ? (int64_t)(w + 7) / 8 * h : want * d * (top > 255 ? 2 : 1);
        if (in.at + 1 < n && b[in.at] == '\r' && b[in.at + 1] == '\n' && (int64_t)(n - in.at - 2) == need) in.at++;
        if (in.at < n) in.at++;
    }
    if (m == 1) { for (; got < want; got++) { int v = in.bit(); if (v < 0) break; px[(size_t)got] = v ? 0xFF000000u : 0xFFFFFFFFu; } }
    else if (m == 4) {
        size_t row = (size_t)(w + 7) / 8;
        for (int y = 0; y < h; y++) for (int x = 0; x < w; x++) { size_t at = in.at + (size_t)y * row + (size_t)x / 8; if (at >= n) { y = h; break; } px[(size_t)y * w + x] = b[at] >> (7 - x % 8) & 1 ? 0xFF000000u : 0xFFFFFFFFu; got++; }
        in.at = std::min(n, in.at + row * (size_t)h);
    } else {
        for (; got < want; got++) {
            int v[4] = {0, 0, 0, 0}, k = 0;
            for (; k < d; k++) {
                int q;
                if (m < 4) q = in.num();
                else if (top > 255) { q = in.at + 1 < n ? b[in.at] << 8 | b[in.at + 1] : -1; in.at += 2; }
                else { q = in.at < n ? b[in.at] : -1; in.at++; }
                if (q < 0) break;
                if (k < 4) v[k] = sc(q);
            }
            if (k < d) break;
            px[(size_t)got] = d == 1 ? rgb(v[0], v[0], v[0]) : d == 2 ? rgb(v[0], v[0], v[0], v[1]) : rgb(v[0], v[1], v[2], d >= 4 ? v[3] : 255);
        }
        in.at = std::min(in.at, n);
    }
    if (got == 0) return fail("it has no pixels");
    if (got < want) p.said = "the file ends early";
    else { in.skip(); if (in.at + 1 < n && b[in.at] == 'P' && b[in.at + 1] >= '1' && b[in.at + 1] <= '7') p.said = "the first of its pictures"; }
    p.w = w; p.h = h; p.px.swap(px);
    return true;
}

// Black or white: by brightness (dith 0: from level % on white), 1 Floyd-Steinberg, 2 Bayer 4 x 4.
inline void two(std::vector<uint32_t> &px, int w, int h, int dith, int level) {
    static const int B[16] = {0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5};
    const float cut = std::max(1.f, std::min(255.f, (float)level * 2.55f));
    std::vector<float> e((size_t)w + 2, 0), f((size_t)w + 2, 0);
    for (int y = 0; y < h; y++) {
        std::fill(f.begin(), f.end(), 0.f);
        for (int x = 0; x < w; x++) {
            uint32_t &c = px[(size_t)y * w + x]; float g = (float)gray(c); bool on;
            if (dith == 1) { g += e[x + 1]; on = g >= cut; float r = g - (on ? 255.f : 0.f); if (x + 2 < w + 2) e[x + 2] += r * 7 / 16; f[x] += r * 3 / 16; f[x + 1] += r * 5 / 16; f[x + 2 < w + 2 ? x + 2 : x + 1] += r / 16; }
            else if (dith == 2) on = g + cut - 127.5f >= 0 && g > (B[(y & 3) * 4 + (x & 3)] + .5f) * 255 / 16 + cut - 127.5f;
            else on = g >= cut;
            c = on ? 0xFFFFFFFFu : 0xFF000000u;
        }
        e.swap(f);
    }
}

inline size_t encode(const uint32_t *src, int w, int h, int kind, bool text, int dith, int level, uint32_t under) {
    Pic &p = pic(); p = Pic();
    if (!src || w < 1 || h < 1) { fail("nothing to write"); return 0; }
    std::vector<uint32_t> px(src, src + (size_t)w * h);
    if (kind != PAM) for (uint32_t &c : px) { // they have no transparency: over the color under it
        int a = (int)(c >> 24), v[3]; for (int k = 0; k < 3; k++) { int s = 16 - 8 * k; v[k] = (int)(((c >> s & 255) * a + (under >> s & 255) * (255 - a) + 127) / 255); } c = rgb(v[0], v[1], v[2]);
    }
    if (kind == AUTO) { kind = PBM; for (uint32_t c : px) { c &= 0xFFFFFF; if (c == 0 || c == 0xFFFFFF) continue; if ((c >> 16) == (c & 255) && (c >> 8 & 255) == (c & 255)) kind = PGM; else { kind = PPM; break; } } }
    if (kind == PBM) two(px, w, h, dith, level);
    if (kind == PGM) for (uint32_t &c : px) { int g = gray(c); c = rgb(g, g, g); }
    if (kind == PAM) text = false;
    std::string &o = p.out; char t[96];
    if (kind == PAM) snprintf(t, sizeof t, "P7\nWIDTH %d\nHEIGHT %d\nDEPTH 4\nMAXVAL 255\nTUPLTYPE RGB_ALPHA\nENDHDR\n", w, h);
    else snprintf(t, sizeof t, kind == PBM ? "P%d\n%d %d\n" : "P%d\n%d %d\n255\n", kind + (text ? 0 : 3), w, h);
    o = t;
    if (!text) o.reserve(o.size() + (size_t)w * h * 4);
    for (int y = 0; y < h; y++) {
        const uint32_t *r = &px[(size_t)y * w];
        if (text) {
            const int per = kind == PBM ? 70 : kind == PGM ? 17 : 5; // pixels a line
            for (int x = 0; x < w; x++) {
                if (x && x % per == 0) o += '\n'; else if (x && kind != PBM) o += kind == PPM ? "  " : " ";
                if (kind == PBM) o += (r[x] & 255) ? '0' : '1';
                else if (kind == PGM) { snprintf(t, sizeof t, "%3d", (int)(r[x] & 255)); o += t; }
                else { snprintf(t, sizeof t, "%3d %3d %3d", (int)(r[x] >> 16 & 255), (int)(r[x] >> 8 & 255), (int)(r[x] & 255)); o += t; }
            }
            o += '\n';
        } else if (kind == PBM) { for (int x = 0; x < w; x += 8) { int v = 0; for (int k = 0; k < 8; k++) v = v << 1 | (x + k < w && !(r[x + k] & 255) ? 1 : 0); o += (char)v; } }
        else for (int x = 0; x < w; x++) { if (kind != PGM) { o += (char)(r[x] >> 16); o += (char)(r[x] >> 8); } o += (char)r[x]; if (kind == PAM) o += (char)(r[x] >> 24); }
    }
    p.w = w; p.h = h; p.kind = kind; p.text = text; p.px.swap(px);
    return o.size();
}
} // namespace npm

static int32_t npm_decode(const char *b, int32_t n) { return npm::decode((const unsigned char *)b, n < 0 ? 0 : (size_t)n) ? 1 : 0; }
static int32_t npm_encode(intptr_t px, int32_t w, int32_t h, int32_t kind, int32_t text, int32_t dith, int32_t level, uint32_t under) { return (int32_t)npm::encode((const uint32_t *)px, w, h, kind, text != 0, dith, level, under); }
static void npm_data(char *b) { memcpy(b, npm::pic().out.data(), npm::pic().out.size()); }
static void npm_image(intptr_t px) { npm::Pic &p = npm::pic(); if (!p.px.empty()) memcpy((void *)px, p.px.data(), p.px.size() * 4); } // what was read, or what the file written shows
static int32_t npm_w() { return npm::pic().w; }
static int32_t npm_h() { return npm::pic().h; }
static int32_t npm_kind() { return npm::pic().kind; }
static int32_t npm_text() { return npm::pic().text ? 1 : 0; }
static const char *npm_said() { return npm::pic().said.c_str(); }
static const char *npm_error() { return npm::pic().err.c_str(); }
#endif
