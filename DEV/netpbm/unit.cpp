// unit test of native/netpbm.h: g++ -std=c++17 -fsanitize=address,undefined -Wall -Wno-unused-function -o /tmp/npm DEV/netpbm/unit.cpp && /tmp/npm
#include "../../native/netpbm.h"
int bad = 0, n = 0;
void ck(bool b, const char *t) { ++n; if (!b) { ++bad; printf("FAIL %s\n", t); } }
typedef std::string S; typedef std::vector<uint32_t> V;
#define L(t) S(t, sizeof(t) - 1)
bool rd(const S &s) { V keep; std::vector<char> h(s.begin(), s.end()); return npm_decode(h.data(), (int)h.size()) != 0; } // (exact size: ASan sees a read past it)
S wr(const V &p, int w, int h, int kind, bool text, int dith = 0, int level = 50, uint32_t under = 0xFFFFFF) { int k = npm_encode((intptr_t)p.data(), w, h, kind, text, dith, level, under); S o((size_t)k, 0); if (k) npm_data(&o[0]); return o; }
uint32_t at(int i) { return npm::pic().px[(size_t)i]; }
int main() {
    const uint32_t K = 0xFF000000u, W = 0xFFFFFFFFu, R = 0xFFFF0000u, G = 0xFF00FF00u, B = 0xFF0000FFu;
    // what is written, to the byte
    ck(wr({K, W, W, K}, 2, 2, 1, true) == "P1\n2 2\n10\n01\n", "P1"); ck(wr({K, W, W, K}, 2, 2, 1, false) == L("P4\n2 2\n\x80\x40"), "P4");
    ck(wr({K, W}, 2, 1, 2, true) == "P2\n2 1\n255\n  0 255\n", "P2"); ck(wr({K, W}, 2, 1, 2, false) == L("P5\n2 1\n255\n\0\xFF"), "P5");
    ck(wr({R, B}, 2, 1, 3, true) == "P3\n2 1\n255\n255   0   0    0   0 255\n", "P3"); ck(wr({R, B}, 2, 1, 3, false) == L("P6\n2 1\n255\n\xFF\0\0\0\0\xFF"), "P6");
    ck(wr({0x80FF0000u}, 1, 1, 4, true) == L("P7\nWIDTH 1\nHEIGHT 1\nDEPTH 4\nMAXVAL 255\nTUPLTYPE RGB_ALPHA\nENDHDR\n\xFF\0\0\x80"), "P7");
    // .pnm: the smallest that holds it
    ck(wr({K, W}, 2, 1, 0, true).substr(0, 2) == "P1", "auto: black + white"); ck(wr({K, 0xFF808080u}, 2, 1, 0, true).substr(0, 2) == "P2", "auto: gray"); ck(wr({K, R}, 2, 1, 0, false).substr(0, 2) == "P6", "auto: color");
    // see-through
    ck(wr({0, 0x80FFFFFFu}, 2, 1, 3, true, 0, 50, 0xFF00FF).find("255   0 255  255 128 255") != S::npos, "over the color under it");
    // every kind and size back again, and no line over 70
    for (int kind = 1; kind <= 4; kind++) for (int text = 0; text < 2; text++) for (int w : {1, 7, 8, 9, 17, 18, 71, 150}) for (int h : {1, 3}) {
        V p; unsigned s = 7; for (int i = 0; i < w * h; i++) { s = s * 1103515245u + 12345u; uint32_t c = s >> 8 & 0xFFFFFF; if (kind == 1) c = c & 1 ? 0xFFFFFF : 0; if (kind == 2) c = (c & 255) * 0x10101u; p.push_back((kind == 4 ? s << 3 & 0xFF000000u : K) | c); }
        S o = wr(p, w, h, kind, text != 0); size_t run = 0, most = 0; if (text && kind < 4) for (char c : o) { run = c == '\n' ? 0 : run + 1; most = std::max(most, run); }
        ck(most <= 70, "70 a line"); ck(rd(o) && npm_w() == w && npm_h() == h && npm::pic().px == p && !npm_said()[0], "back again");
        ck(npm_kind() == kind && npm_text() == (text && kind < 4), "its kind");
    }
    // what others write
    ck(rd("P1 # c\n#x\n3 # w\n2\n1 0 1\n010") && at(0) == K && at(1) == W && at(4) == K, "P1, comments, with and without blanks");
    ck(rd("P3\n1 2\n15\n15 0 0 0 7 15") && at(0) == R && at(1) == 0xFF0077FFu, "15 is the highest");
    ck(rd(L("P5 2 1 65535\n\xFF\xFF\x80\0")) && at(0) == W && at(1) == 0xFF808080u, "two bytes a sample");
    ck(rd("P2\r\n2 1\r\n255\r\n0 255\r\n") && at(1) == W, "CR LF, text"); ck(rd(L("P5\r\n2 1\r\n255\r\n\0\xFF")) && at(0) == K && at(1) == W, "CR LF, bytes");
    ck(rd(L("P5\n2 1\n255\n\n\xFF")) && at(0) == 0xFF0A0A0Au, "a first pixel of 10 is no line end");
    ck(rd("P2 1 1 9 12") && at(0) == W, "over the highest");
    ck(rd(L("P7\n# c\nDEPTH 2\nWIDTH 1\nHEIGHT 1\nMAXVAL 255\nTUPLTYPE GRAYSCALE_ALPHA\nENDHDR\n\x40\x80")) && at(0) == 0x80404040u, "gray with alpha");
    ck(rd(L("P7\nWIDTH 2\nHEIGHT 1\nDEPTH 1\nMAXVAL 1\nTUPLTYPE BLACKANDWHITE\nENDHDR\n\1\0")) && at(0) == W && at(1) == K, "PAM: 1 is white");
    ck(rd("P3 2 2 255 255 0 0 0 255 0 9") && at(0) == R && at(1) == G && at(2) == 0 && S(npm_said()) == "the file ends early", "ends early");
    ck(rd("P1 1 1 1\nP1 1 1 0") && at(0) == K && S(npm_said()) == "the first of its pictures", "several");
    for (const char *s : {"", "P", "P1", "P8 1 1 1", "Pretty", "P3 0 5 255 1", "P3 2 2", "P3 2 2 0 1", "P3 2 2 70000 1", "P6 99999 2 255 1", "P7\nWIDTH 2\n", "P7 ", "P1 2 2 x", "P1 -4 2 1"}) ck(!rd(s) && npm_error()[0] && npm_w() == 0, s);
    { S o = wr({R, G, B, W}, 2, 2, 3, false); for (size_t k = 0; k <= o.size(); k++) rd(o.substr(0, k)); o = wr({R, G, B, W}, 2, 2, 4, false); for (size_t k = 0; k <= o.size(); k++) rd(o.substr(0, k)); ck(true, "cut anywhere"); }
    // black + white
    V g(64 * 16); for (int i = 0; i < 64 * 16; i++) g[i] = K | (uint32_t)(i % 64 * 4) * 0x10101u;
    auto share = [&](int d, int l) { wr(g, 64, 16, 1, false, d, l); int c = 0; for (uint32_t p : npm::pic().px) c += p == W; return c * 100 / 1024; };
    ck(share(0, 50) == 50, "half"); ck(share(0, 75) == 25, "level 75"); ck(abs(share(1, 50) - 50) < 4, "Floyd-Steinberg"); ck(abs(share(2, 50) - 50) < 4, "Bayer");
    for (int d = 0; d < 3; d++) { wr({K, W, K, W}, 2, 2, 1, true, d, 50); ck(npm::pic().px == V({K, W, K, W}), "black stays black, white white"); }
    for (int d = 0; d < 3; d++) for (int l : {0, 1, 100}) wr(g, 64, 16, 1, true, d, l);
    ck(wr({}, 0, 0, 3, true).empty() && npm_error()[0], "nothing");
    printf("%d checks, %d failed\n", n, bad); return bad != 0;
}
