// DEV/walk/unit.cpp - native/walk_rec.h: a made-up window recorded, opened again, every frame the same
//   g++ -std=c++17 -O2 -Wall -pthread -o /tmp/wlk DEV/walk/unit.cpp ~/git/qb64pe/internal/c/parts/data/miniz.o && /tmp/wlk FOLDER
#include "../../native/walk_rec.h"
static int bad = 0, n = 0;
static void ok(bool v, const char *w) { n++; if (!v) { bad++; printf("FAIL %s\n", w); } }
typedef std::vector<uint32_t> pic;
static uint32_t rnd() { static uint32_t s = 7; s ^= s << 13; s ^= s >> 17; s ^= s << 5; return s; }
static bool same(const pic &a, const pic &b) { if (a.size() != b.size()) return false; for (size_t i = 0; i < a.size(); i++) if ((a[i] ^ b[i]) & 0xffffff) return false; return true; }
static void box(pic &p, int w, int h, int x, int y, int bw, int bh, uint32_t c) { for (int r = y; r < std::min(h, y + bh); r++) for (int k = x; k < std::min(w, x + bw); k++) p[r * w + k] = c; }
static double now() { return std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now().time_since_epoch()).count(); }
int main(int c, char **v) {
    std::string d = c > 1 ? v[1] : "/tmp", f = d + "/unit.walk";
    // tiles: 1 color, few, 254 .. 257 colors, all different
    for (int k : {1, 2, 254, 255, 256, 257, 4096}) { pic t(4096), u(4096); for (int i = 0; i < 4096; i++) t[i] = 0xff000000u | (i % k) * 4099; wlk::bytes b; wlk::pack(t.data(), b); ok(wlk::unpack(b.data(), b.data() + b.size(), u.data()) == b.data() + b.size() && same(t, u), "a tile comes back"); ok(!wlk::unpack(b.data(), b.data() + b.size() - 1, u.data()), "a tile cut short is refused"); }
    // a recording: a size that is no multiple of 64, a new size in the middle, noise
    int w = 333, h = 222; std::vector<pic> want; std::vector<int> ms, ws; pic p(w * h, 0xff202020);
    ok(wlk_open(f.c_str(), "APP=unit\n"), "open"); ok(!wlk_open(f.c_str(), ""), "one at a time");
    for (int i = 0; i < 120; i++) {
        if (i == 70) { w = 500; h = 130; p.assign(w * h, 0xff808080); }
        if (i % 9 == 5) for (int k = 0; k < 3000; k++) p[rnd() % p.size()] = rnd(); else if (i) box(p, w, h, rnd() % w, rnd() % h, 40, 30, rnd() | 0xff000000);
        int r = wlk_frame((intptr_t)p.data(), w, 0, 0, w, h, i * 333); ok(r > 0, "a change is a frame"); ok(wlk_frame((intptr_t)p.data(), w, 0, 0, w, h, i * 333) == 0, "no change, no frame");
        want.push_back(p); ms.push_back(i * 333); ws.push_back(w); wlk_event(i * 333, ("P " + std::to_string(i) + " 5").c_str());
    }
    pic a = p; for (auto &q : a) q ^= 0x01000000; ok(wlk_frame((intptr_t)a.data(), w, 0, 0, w, h, 50000) == 0, "alpha alone is no change");
    ok(wlk_frames() == 120, "120 frames"); ok(wlk_close(41000) == 1, "close");
    ok(wlk_play_open(f.c_str()) == 1, "opens"); ok(wlk_info(0) == 41000 && wlk_info(1) == 120 && wlk_info(2) == 333 && wlk_info(3) == 222 && wlk_info(4) == 1, "what it says");
    ok(std::string(wlk_text(0)) == "APP=unit\n", "its head"); std::string in = wlk_text(1); ok(std::count(in.begin(), in.end(), '\n') == 120 && in.substr(0, 8) == "0 P 0 5\n", "its input");
    auto check = [&](int i, const char *t) { ok(wlk_seek(ms[i] + 100) == i, "the frame at a time"); pic q((size_t)wlk_info(5) * wlk_info(6)); wlk_pic((intptr_t)q.data(), wlk_info(5), wlk_info(6)); ok(wlk_info(5) == ws[i] && same(q, want[i]), t); };
    for (int i = 0; i < 120; i++) check(i, "forward: the same picture");
    for (int i = 119; i >= 0; i--) check(i, "back: the same picture");
    for (int k = 0; k < 200; k++) check(rnd() % 120, "anywhere: the same picture");
    ok(wlk_info(8) == 0, "no tile missing");
    // edited, twice; then opened again
    ok(wlk_keep(f.c_str(), "BUBBLE 1") && wlk_keep(f.c_str(), "BUBBLE 2\nx"), "edits kept"); ok(wlk_play_open(f.c_str()) && std::string(wlk_text(2)) == "BUBBLE 2\nx" && wlk_info(1) == 120, "the last edit counts"); check(119, "after an edit");
    // cut off anywhere: opens up to there, or says no; never a wrong picture
    FILE *o = fopen(f.c_str(), "rb"); std::string all; char b[4096]; size_t r; while ((r = fread(b, 1, 4096, o))) all.append(b, r); fclose(o);
    std::string g = d + "/cut.walk"; int opened = 0;
    for (int k = 0; k < 40; k++) {
        size_t cut = all.size() * k / 40 + rnd() % 50; o = fopen(g.c_str(), "wb"); fwrite(all.data(), 1, std::min(cut, all.size()), o); fclose(o);
        if (wlk_play_open(g.c_str())) { opened++; int i = wlk_info(1) - 1; check(i, "cut off: its last frame is right"); ok(wlk_info(8) == 0, "cut off: nothing missing"); if (k == 20) { ok(wlk_keep(g.c_str(), "E") && wlk_play_open(g.c_str()) && std::string(wlk_text(2)) == "E" && wlk_info(1) == i + 1, "an edit after the cut"); } }
    }
    ok(opened > 30, "most cuts open"); for (int k = 0; k < 60; k++) { std::string z = all; for (int j = 0; j < 20; j++) z[8 + rnd() % (z.size() - 8)] = rnd(); o = fopen(g.c_str(), "wb"); fwrite(z.data(), 1, z.size(), o); fclose(o); if (wlk_play_open(g.c_str())) for (int j = 0; j < wlk_info(1); j += 7) wlk_seek(wlk_frame_ms(j)); } // (spoiled: no crash)
    wlk_play_close(); ok(!wlk_play_open((d + "/none.walk").c_str()) && !wlk_open((d + "/no/such/x.walk").c_str(), ""), "no such file");
    // the controls: under them comes back, what was drawn over them since stays
    pic s(100 * 50, 0xff111111), s0 = s; wlk_cover((intptr_t)s.data(), 100, 50, 80, 40, 40, 20, 0); box(s, 100, 50, 80, 40, 20, 10, 0xffff0000); wlk_cover((intptr_t)s.data(), 100, 50, 0, 0, 0, 0, 1); s[40 * 100 + 85] = 5; wlk_uncover((intptr_t)s.data(), 100, 50); s0[40 * 100 + 85] = 5; ok(same(s, s0), "uncovered");
    s = s0; for (int k = 0; k < 2; k++) { wlk_cover((intptr_t)s.data(), 100, 50, k * 50, 40, 30, 10, 2 * k); box(s, 100, 50, k * 50, 40, 30, 10, 0xff222222 + k); wlk_cover((intptr_t)s.data(), 100, 50, 0, 0, 0, 0, 2 * k + 1); }
    wlk_uncover((intptr_t)s.data(), 100, 50); ok(same(s, s0), "both uncovered");
    // drawn anew with the controls' own color where letters stood: they do not come back
    s = s0; box(s, 100, 50, 85, 42, 3, 3, 0xffffffff); wlk_cover((intptr_t)s.data(), 100, 50, 80, 40, 20, 10, 0); box(s, 100, 50, 80, 40, 20, 10, 0xffff0000); box(s, 100, 50, 85, 42, 3, 3, 0xff111111); wlk_cover((intptr_t)s.data(), 100, 50, 0, 0, 0, 0, 1);
    pic s2(100 * 50, 0xff111111), s3 = s2; wlk_uncover((intptr_t)s2.data(), 100, 50); ok(same(s2, s3), "a new picture is left alone");
    // only a part of the window
    { int W = 300, H = 200; pic z(W * H); for (auto &q : z) q = rnd(); wlk_open(f.c_str(), ""); wlk_frame((intptr_t)z.data(), W, 37, 21, 150, 90, 0); wlk_close(5); wlk_play_open(f.c_str()); wlk_seek(0); pic a(150 * 90), b; wlk_pic((intptr_t)a.data(), 150, 90); for (int y = 0; y < 90; y++) for (int x = 0; x < 150; x++) b.push_back(z[(21 + y) * W + 37 + x]); ok(same(a, b), "a part of the window"); }
    // made smaller: 3 px dots become 2 px dots exactly, a field stays its color, a half covered px is the mean
    { pic a(30 * 21), c(20 * 14), e; pic dots(10 * 7); for (auto &q : dots) q = rnd() | 0xff000000u; for (int y = 0; y < 21; y++) for (int x = 0; x < 30; x++) a[y * 30 + x] = dots[y / 3 * 10 + x / 3]; for (int y = 0; y < 14; y++) for (int x = 0; x < 20; x++) e.push_back(dots[y / 2 * 10 + x / 2]);
      wlk_shrink((intptr_t)c.data(), 20, 14, (intptr_t)a.data(), 30, 30, 21); ok(same(c, e), "3 px dots into 2 px dots");
      pic z(301 * 97, 0xff336699u), u(200 * 50); wlk_shrink((intptr_t)u.data(), 200, 50, (intptr_t)z.data(), 301, 299, 97); ok(same(u, pic(200 * 50, 0xff336699u)), "one color stays it");
      pic t{0xff000000u, 0xffffffffu, 0xff000000u}, g(2); wlk_shrink((intptr_t)g.data(), 2, 1, (intptr_t)t.data(), 3, 3, 1); ok(g[0] == g[1] && (g[0] & 255) == 85, "a third of white"); }
    { // a part of a picture, as large as all of it
      pic a(40 * 30); for (int y = 0; y < 30; y++) for (int x = 0; x < 40; x++) a[y * 40 + x] = 0xff000000u | (x * 6) << 8 | y * 8;
      pic c(40 * 30); wlk_view((intptr_t)c.data(), 40, 30, (intptr_t)a.data(), 40, 30, 0, 0, 40, 30); ok(same(c, a), "all of it: as it was");
      wlk_view((intptr_t)c.data(), 40, 30, (intptr_t)a.data(), 40, 30, 10, 15, 20, 15); bool g = true; for (int y = 0; y < 30; y++) for (int x = 0; x < 40; x++) g &= c[y * 40 + x] == a[(15 + y / 2) * 40 + 10 + x / 2]; ok(g, "twice as large: crisp px");
      wlk_view((intptr_t)c.data(), 40, 30, (intptr_t)a.data(), 40, 30, 10.25, 15, 20, 15); ok(c[0] == c[40] && (c[0] >> 8 & 255) == 60 && (c[1] >> 8 & 255) > 60 && (c[1] >> 8 & 255) < 66, "a quarter px along: the edge is between two");
      wlk_view((intptr_t)c.data(), 40, 30, (intptr_t)a.data(), 40, 30, 30, 20, 20, 15); ok((c[39] >> 8 & 255) == 234, "over the edge: the last px goes on"); }
    // how fast, how big: a 4K window with a picture in it, a 200 px brush moving
    w = 3840; h = 2160; p.assign((size_t)w * h, 0xff333333); for (int y = 300; y < 1800; y++) for (int x = 800; x < 2800; x++) p[y * w + x] = 0xff000000u | ((x / 2 * 7 ^ y / 2 * 13) & 255) << 8 | (x / 8 & 255);
    wlk_open(f.c_str(), ""); double worst = 0, sum = 0; for (int i = 0; i < 150; i++) { box(p, w, h, 900 + i * 11, 700 + i * 5, 60, 60, 0xffc825c8); double t = now(); wlk_frame((intptr_t)p.data(), w, 0, 0, w, h, i * 33); t = now() - t; if (i) { sum += t; worst = std::max(worst, t); } }
    { pic d(1920 * 1080); double t = now(); for (int i = 0; i < 10; i++) wlk_shrink((intptr_t)d.data(), 1920, 1080, (intptr_t)p.data(), w, w, h); printf("4K to 1080p: %.1f ms\n", (now() - t) / 10);
      pic q(w * h); t = now(); for (int i = 0; i < 10; i++) wlk_view((intptr_t)q.data(), w, h, (intptr_t)p.data(), w, h, 1000.3 + i, 500.7, w / 2.5, h / 2.5); printf("4K, 2.5 times as near: %.1f ms\n", (now() - t) / 10); }
    double z = now(); wlk_close(5000); printf("4K, 150 frames: %.1f ms a frame (worst %.1f), the rest written in %.0f ms, %.2f MB\n", sum / 149, worst, now() - z, (double)(o = fopen(f.c_str(), "rb"), fseek(o, 0, SEEK_END), ftell(o)) / 1048576);
    printf("%d checks, %d failed\n", n, bad); return bad != 0;
}
