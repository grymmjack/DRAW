// igs_film.h - an IGS file as it plays, as an animated GIF: the script runs at a modem's speed and every picture that
// is another one becomes a frame, with the ST's 16 colors of that moment as its own palette. (TOOLS/IGS-LAYER
// IGSL_export_film%; a video is made by TOOLS/WALK-VIDEO.) DEV/vector/unit.cpp reads one back.
#ifndef DRAW_IGS_FILM_H
#define DRAW_IGS_FILM_H
#include "igs_script.h"

namespace igs {

struct Bits { // GIF's codes, in blocks of 255
    std::string &o; std::string block; uint32_t v; int n;
    explicit Bits(std::string &out) : o(out), v(0), n(0) {}
    void flush() { if (!block.empty()) { o += (char)block.size(); o += block; block.clear(); } }
    void put(int code, int bits) { v |= (uint32_t)code << n; n += bits; while (n > 7) { block += (char)(v & 255); v >>= 8; n -= 8; if (block.size() == 255) flush(); } }
    void end() { if (n) block += (char)(v & 255); v = 0; n = 0; flush(); o += '\0'; }
};
inline void lzw(std::string &o, const std::vector<unsigned char> &p) { // 16 colors
    const int clear = 16, stop = 17; o += (char)4; Bits b(o); std::vector<short> next(4096 * 16, -1); int bits = 5, top = 18, at = p[0]; b.put(clear, bits);
    for (size_t i = 1; i < p.size(); i++) {
        short &q = next[(size_t)at * 16 + p[i]]; if (q >= 0) { at = q; continue; }
        b.put(at, bits); if (top < 4096) { q = (short)top++; if (top > 1 << bits && bits < 12) bits++; } else { b.put(clear, bits); std::fill(next.begin(), next.end(), (short)-1); bits = 5; top = 18; }
        at = p[i];
    }
    b.put(at, bits); if (top < 4096 && top + 1 > 1 << bits && bits < 12) bits++; b.put(stop, bits); b.end();
}
inline std::string &film() { static std::string s; return s; }
inline int &film_n() { static int n; return n; }

}

// The model's file at res and baud, a picture every cs / 100 s, each pixel sx x sy, the last one held for hold / 100 s: how many bytes, 0 = it is too long.
inline int32_t igs_gif(int32_t res, int32_t baud, int32_t cs, int32_t sx, int32_t sy, int32_t hold) {
    using namespace igs; std::string &o = film(); o.clear(); film_n() = 0; igs_play_begin(res, baud); int w = st().w, h = st().h, W = w * sx, H = h * sy;
    auto le = [&](int v) { o += (char)(v & 255); o += (char)(v >> 8 & 255); };
    o = "GIF89a"; le(W); le(H); o += (char)0x70; o += '\0'; o += '\0'; o += "\x21\xFF\x0BNETSCAPE2.0\x03\x01"; le(0); o += '\0';
    std::vector<uint32_t> was; std::vector<unsigned char> px; int reg[16], x0 = 0, y0 = 0, x1 = -1, y1 = -1; int64_t since = 0, t = 0; bool any = false;
    auto frame = [&](int64_t len) { // what px has, from x0 y0 to x1 y1
        while (len > 0) { int d = (int)std::min<int64_t>(len, 65000); len -= d; o += "\x21\xF9\x04"; o += (char)4; le(d); o += '\0'; o += '\0'; o += ','; le(x0 * sx); le(y0 * sy); le((x1 - x0 + 1) * sx); le((y1 - y0 + 1) * sy); o += (char)0x83;
            for (int i = 0; i < 16; i++) { uint32_t c = rgb(reg[i]); o += (char)(c >> 16); o += (char)(c >> 8); o += (char)c; } lzw(o, px); film_n()++; if (len > 0) { x1 = x0; y1 = y0; px.assign((size_t)sx * sy, px[0]); } }
    };
    for (;; t += cs) {
        if (t > 60000) { o.clear(); return 0; }
        bool over = (igs_play_to(t / 100.0) & 2) != 0; const State &s = st(); std::vector<uint32_t> now(s.px.size()); uint32_t pal[16]; for (int i = 0; i < 16; i++) pal[i] = rgb(s.reg[i]); for (size_t i = 0; i < now.size(); i++) now[i] = pal[s.px[i] & 15];
        int a = w, b = h, c = -1, d = -1; for (int y = 0; y < h; y++) for (int x = 0; x < w; x++) if (was.empty() || was[(size_t)y * w + x] != now[(size_t)y * w + x]) { a = std::min(a, x); c = std::max(c, x); b = std::min(b, y); d = std::max(d, y); }
        if (c >= 0) { if (any) frame(t - since); any = true; since = t; x0 = a; y0 = b; x1 = c; y1 = d; memcpy(reg, s.reg, sizeof reg); px.clear(); for (int y = b; y <= d; y++) for (int k = 0; k < sy; k++) for (int x = a; x <= c; x++) px.insert(px.end(), (size_t)sx, (unsigned char)(s.px[(size_t)y * w + x] & 15)); was.swap(now); }
        if (over) break;
    }
    frame(t - since + hold); o += ';'; return (int32_t)o.size();
}
inline void igs_gif_get(char *d) { memcpy(d, igs::film().data(), igs::film().size()); std::string().swap(igs::film()); }
inline int32_t igs_gif_frames() { return igs::film_n(); }
#endif
