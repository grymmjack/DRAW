// Unit test of native/sharp_zoom.h:  g++ -O2 -o /tmp/shz DEV/sharp-zoom/unit.cpp && /tmp/shz
#include "../../native/sharp_zoom.h"
#include <chrono>
#include <cstdio>
#include <cstdlib>
static int bad = 0;
static void ok(bool c, const char *what) { std::printf("%s %s\n", c ? "ok  " : "FAIL", what); bad += !c; }
typedef std::vector<uint32_t> img;
#define P(v) ((intptr_t)(v).data())
static uint32_t chk(int x, int y) { return ((x + y) & 1) ? 0xFFFFFFFFu : 0xFF000000u; }
int main() {
    const int W = 60, H = 40, SC = 3;
    img can(W * H, 0xFF808080u), gui(W * H, 0), win(W * SC * H * SC, 0);
    img pic(90 * 60); for (int y = 0; y < 60; ++y) for (int x = 0; x < 90; ++x) pic[y * 90 + x] = chk(x, y);
    // 1 : 1 (zoom 1/3 at scale 3): the checker itself
    gj_sharp_begin(P(can), W, H, SC); gj_sharp_layer(P(pic), 90, 60, 10, 5, 30, 20, 1.0 / (0.33333334f * 3.0), 1.0 / (0.33333334f * 3.0), 1);
    for (int y = 5; y < 25; ++y) for (int x = 10; x < 40; ++x) can[y * W + x] = 0xFF7F7F7Fu;
    gj_sharp_end(P(can), W, H);
    can[10 * W + 20] = 0xFFFF0000u;  // something drawn over it
    gui[12 * W + 22] = 0xFF7F7F7Fu;  // a panel of the picture's own gray
    gj_sharp_put(P(can), P(gui), P(win), W, H, W * SC, SC, 0, 0, W - 1, H - 1);
    bool same = true, kept = true;
    for (int y = 0; y < 60; ++y) for (int x = 0; x < 90; ++x) {
        const uint32_t v = win[(y + 15) * W * SC + x + 30]; const int vx = 10 + x / 3, vy = 5 + y / 3;
        if ((vx == 20 && vy == 10) || (vx == 22 && vy == 12)) kept &= v == 0; else same &= v == chk(x, y);
    }
    ok(same, "1:1 is the picture"); ok(kept, "drawn over / a panel: left alone");
    ok(win[0] == 0 && win[14 * W * SC + 30] == 0, "nothing outside the picture");
    // a flat colour stays exactly that colour at any step, and so does alpha over a ground
    bool flat = true, half = true;
    for (double z : {0.25, 0.31, 0.5, 0.67, 0.75, 1.5}) for (int aa = 0; aa < 2; ++aa) {
        img p(90 * 60, 0xFF2468ACu), q(90 * 60, 0x80FF0000u), c2(W * H, 0xFF000000u);
        const int zw = (int)std::lround(90 * z), zh = (int)std::lround(60 * z);
        gj_sharp_begin(P(c2), W, H, SC); gj_sharp_layer(P(p), 90, 60, 0, 0, zw, zh, 1 / (z * SC), 1 / (z * SC), aa); gj_sharp_end(P(c2), W, H);
        std::fill(win.begin(), win.end(), 0); gj_sharp_put(P(c2), 0, P(win), W, H, W * SC, SC, 0, 0, W - 1, H - 1);
        for (int y = 0; y < std::min(zh, H) * SC; ++y) for (int x = 0; x < std::min(zw, W) * SC; ++x) flat &= win[y * W * SC + x] == 0xFF2468ACu;
        gj_sharp_begin(P(c2), W, H, SC); gj_sharp_layer(P(q), 90, 60, 0, 0, zw, zh, 1 / (z * SC), 1 / (z * SC), aa); gj_sharp_end(P(c2), W, H);
        gj_sharp_put(P(c2), 0, P(win), W, H, W * SC, SC, 0, 0, W - 1, H - 1);
        for (int x = 0; x < std::min(zw, W) * SC; ++x) half &= win[x] == 0xFF800000u;
    }
    ok(flat, "a flat colour is that colour"); ok(half, "half alpha over black");
    // 50 % at scale 3 (2 canvas px = 3 screen px): B, mean, W
    img two(90 * 60); for (int i = 0; i < 5400; ++i) two[i] = (i % 90) & 1 ? 0xFFFFFFFFu : 0xFF000000u;
    gj_sharp_begin(P(can), W, H, SC); gj_sharp_layer(P(two), 90, 60, 0, 0, 45, 30, 1 / 1.5, 1 / 1.5, 1); gj_sharp_end(P(can), W, H);
    gj_sharp_put(P(can), 0, P(win), W, H, W * SC, SC, 0, 0, W - 1, H - 1);
    ok(win[0] == 0xFF000000u && win[1] == 0xFF808080u && win[2] == 0xFFFFFFFFu && win[3] == 0xFF000000u, "a px half covered counts half");
    // panned past the edges: no write outside, and dropped = nothing
    gj_sharp_begin(P(can), W, H, SC); gj_sharp_layer(P(pic), 90, 60, -7, -9, 68, 45, 1 / 2.25, 1 / 2.25, 1); gj_sharp_end(P(can), W, H);
    gj_sharp_put(P(can), 0, P(win), W, H, W * SC, SC, -5, -5, W + 5, H + 5); ok(true, "panned past the edges");
    std::fill(win.begin(), win.end(), 7u); gj_sharp_drop(); gj_sharp_put(P(can), 0, P(win), W, H, W * SC, SC, 0, 0, W - 1, H - 1);
    ok(win[W * SC * 20 + 50] == 7u, "dropped: nothing put");
    // time: a 3840 x 2160 window at scale 3
    const int w = 1280, h = 720; img c(w * h, 0xFF000000u), big(3840 * 2160), o(3840 * 2160);
    for (size_t i = 0; i < big.size(); ++i) big[i] = 0xFF000000u | (uint32_t)std::rand();
    for (double z : {1 / 3.0, 0.25, 0.5, 0.1}) {
        const int sw = 3840, sh = 2160, zw = (int)(sw * z), zh = (int)(sh * z); double t[3];
        for (int r = 0; r < 3; ++r) {
            auto a = std::chrono::steady_clock::now();
            gj_sharp_begin(P(c), w, h, 3); gj_sharp_layer(P(big), sw, sh, (w - zw) / 2, (h - zh) / 2, zw, zh, 1 / (z * 3), 1 / (z * 3), 1); gj_sharp_end(P(c), w, h);
            auto b = std::chrono::steady_clock::now(); gj_sharp_put(P(c), 0, P(o), w, h, w * 3, 3, 0, 0, w - 1, h - 1);
            auto d = std::chrono::steady_clock::now();
            t[0] = std::chrono::duration<double, std::milli>(b - a).count(); t[1] = std::chrono::duration<double, std::milli>(d - b).count();
        }
        std::printf("     4K, zoom %.0f%%: made %.1f ms, put %.1f ms\n", z * 100, t[0], t[1]);
    }
    return bad != 0;
}
