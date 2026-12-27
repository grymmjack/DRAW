// DEV/retouch/unit.cpp - native/retouch.h on its own:
//   g++ -O2 -fsanitize=address,undefined -Wall -o /tmp/rtc DEV/retouch/unit.cpp && /tmp/rtc
#include "../../native/retouch.h"
#include <cstdio>
#include <set>
#include <map>
static int bad = 0, n = 0;
#define CHECK(c, ...) do { ++n; if (!(c)) { ++bad; printf("FAIL %d: ", __LINE__); printf(__VA_ARGS__); printf("\n"); } } while (0)
typedef std::vector<uint32_t> Pic;
static const int W = 96, H = 80;
static uint32_t rgb(int r, int g, int b, int a = 255) { return (uint32_t)a << 24 | r << 16 | g << 8 | b; }
static intptr_t P(Pic &p) { return (intptr_t)p.data(); }
static Pic fill(uint32_t c) { return Pic(W * H, c); }
static Pic slope() { Pic p(W * H); for (int y = 0; y < H; ++y) for (int x = 0; x < W; ++x) p[y * W + x] = rgb(60 + x, 90 + y, 120); return p; }
static void opts() { rtc_set(RTC_O_KEEP, 0); rtc_set(RTC_O_PALETTE, 0); rtc_set(RTC_O_RANGE, 0); rtc_set(RTC_O_BOX, 0); rtc_set(RTC_O_SIZE, 4); rtc_set(RTC_O_AMOUNT, 120); rtc_set(RTC_O_BLOCK, 8); rtc_set(RTC_O_REACH, 8); rtc_set(RTC_O_FIND, 60); rtc_set(RTC_O_ALL, 0); rtc_pal_clear(); rtc_read(0, 0, 0); }
static void start(Pic &p, Pic *m = nullptr, int lock = 0) { rtc_begin(P(p), W, H, 0, 0, m ? P(*m) : 0, W, H, lock); }
static int diff(const Pic &a, const Pic &b) { int c = 0; for (size_t i = 0; i < a.size(); ++i) c += a[i] != b[i]; return c; }
static int lum(uint32_t c) { return rtc_r(c) + rtc_g(c) + rtc_b(c); }
int main() {
    // the round tip
    rtc_tip_round(10, 0); CHECK(rtc_tip_w() == 21 && rtc_tip_at(10, 10) == 255 && rtc_tip_at(1, 10) == 255 && rtc_tip_at(0, 10) == 0 && rtc_tip_at(1, 1) == 0, "hard tip");
    rtc_tip_round(10, 100); CHECK(rtc_tip_at(10, 10) == 255 && rtc_tip_at(15, 10) > 100 && rtc_tip_at(15, 10) < 155, "soft tip %d", rtc_tip_at(15, 10));
    rtc_tip_round(1, 50); CHECK(rtc_tip_at(1, 1) == 255 && rtc_tip_at(0, 1) == 0, "one px");
    for (int t = 0; t < 8; ++t) for (int keep = 0; keep < 2; ++keep) { // even color: nothing to see but for dodge / burn; nothing past the brush
        opts(); rtc_set(RTC_O_KEEP, keep); rtc_tip_round(12, 40); Pic p = fill(rgb(100, 120, 140)), q = p; start(p);
        rtc_dab(t, 40, 40, 1, 5, 5); rtc_line(t, 40, 40, 60, 40, 1, 5, 5);
        if (t == RTC_DODGE || t == RTC_BURN) { CHECK((lum(p[40 * W + 50]) > lum(q[0])) == (t == RTC_DODGE), "lighter / darker"); CHECK(diff(p, q) > 400, "dodge"); }
        else CHECK(diff(p, q) == 0, "tool %d keep %d on an even color: %d px", t, keep, diff(p, q));
        for (int y = 0; y < H; ++y) for (int x = 0; x < W; ++x) if (y < 28 || y > 52 || x < 28 || x > 72) if (p[y * W + x] != q[y * W + x]) { CHECK(0, "past the brush %d %d", x, y); y = H; break; }
        int32_t a, b, c, d; rtc_box(&a, &b, &c, &d); if (t != RTC_HEAL) CHECK(a == 28 && c == 72 && b == 28 && d == 52, "box %d %d %d %d", a, b, c, d);
        rtc_end();
    }
    for (int t = 2; t < 7; ++t) { // once a stroke: over it ten times is over it once. keeps going: more
        opts(); rtc_tip_round(8, 0); Pic s = slope(); for (int i = 0; i < W * H; i += 5) s[i] = rgb(200, 30, 60);
        Pic a = s, b = s; start(a); rtc_dab(t, 40, 40, 0.5, 0, 0); rtc_end();
        start(b); for (int i = 0; i < 10; ++i) rtc_dab(t, 40, 40, 0.5, 0, 0); rtc_end(); CHECK(diff(a, b) == 0, "tool %d once: %d", t, diff(a, b)); CHECK(diff(a, s) > 50, "tool %d did something", t);
        rtc_set(RTC_O_KEEP, 1); Pic c = s, d = s; start(c); rtc_dab(t, 40, 40, 0.5, 0, 0); rtc_end(); start(d); for (int i = 0; i < 10; ++i) rtc_dab(t, 40, 40, 0.5, 0, 0); rtc_end();
        CHECK(diff(c, d) > 20, "tool %d keeps going", t);
        Pic o((size_t)rtc_tip_w() * rtc_tip_h()), q = s; rtc_set(RTC_O_KEEP, 0); rtc_preview(P(s), W, H, 0, 0, 0, 0, 0, 0, P(o), t, 40, 40, 0.5, 0, 0); // the preview = the dab
        int e = 0; for (int y = 0; y < rtc_tip_h(); ++y) for (int x = 0; x < rtc_tip_w(); ++x) { const size_t z = (size_t)(32 + y) * W + 32 + x; if ((o[(size_t)y * rtc_tip_w() + x] ? o[(size_t)y * rtc_tip_w() + x] : s[z]) != a[z]) ++e; }
        CHECK(e == 0 && diff(q, s) == 0, "tool %d preview: %d", t, e);
    }
    { // dodge keeps to its range
        opts(); rtc_tip_round(6, 0); Pic p = fill(rgb(20, 20, 20)); for (int i = 0; i < W * H; ++i) if (i % W >= 40) p[i] = rgb(230, 230, 230);
        rtc_set(RTC_O_RANGE, 3); start(p); rtc_dab(RTC_DODGE, 40, 40, 1, 0, 0); rtc_end(); CHECK(rtc_r(p[40 * W + 37]) <= 21 && rtc_r(p[40 * W + 43]) > 236, "highlights %d %d", rtc_r(p[40 * W + 37]), rtc_r(p[40 * W + 43]));
    }
    { // scramble: no color new, none lost - also at the picture's edge and in a selection
        opts(); rtc_tip_round(14, 30); Pic p = slope(), m(W * H, 0); for (int y = 0; y < H; ++y) for (int x = 0; x < 50; ++x) m[y * W + x] = 0xFFFFFFFFu;
        Pic q = p; start(p, &m); rtc_dab(RTC_SCRAMBLE, 45, 5, 1, 0, 0); rtc_line(RTC_SCRAMBLE, 45, 5, 45, 40, 1, 0, 0); rtc_end();
        CHECK(diff(p, q) > 200, "scrambled %d", diff(p, q)); bool in = true; for (int i = 0; i < W * H; ++i) if (i % W >= 50 && p[i] != q[i]) in = false;
        CHECK(in, "inside the selection"); Pic a = p, b = q; std::sort(a.begin(), a.end()); std::sort(b.begin(), b.end()); CHECK(a == b, "the same px in other places");
    }
    { // pixelate: squares on the canvas's grid, whatever the layer's own corner is
        opts(); rtc_tip_round(30, 0); Pic p = slope(); rtc_begin(P(p), W, H, 3, 5, 0, 0, 0, 0); rtc_dab(RTC_PIXELATE, 40, 32, 1, 0, 0); rtc_end();
        std::set<uint32_t> c; for (int y = 0; y < 8; ++y) for (int x = 0; x < 8; ++x) c.insert(p[(size_t)(32 + 5 + y) * W + 40 + 3 + x]); CHECK(c.size() == 1, "one square, one color: %d", (int)c.size());
        CHECK(p[(size_t)37 * W + 43] != p[(size_t)37 * W + 42], "the next square is another");
    }
    { // clone: the px from there, clear ones too; the source past the edge: nothing
        opts(); rtc_tip_round(5, 0); Pic p = slope(); p[(size_t)20 * W + 20] = 0; Pic q = p; start(p); rtc_dab(RTC_CLONE, 60, 60, 1, -40, -40); rtc_dab(RTC_CLONE, 10, 70, 1, -40, 0); rtc_end();
        CHECK(p[(size_t)60 * W + 60] == 0 && p[(size_t)60 * W + 61] == q[(size_t)20 * W + 21] && p[(size_t)70 * W + 10] == q[(size_t)70 * W + 10], "clone");
        Pic f = fill(rgb(1, 2, 3)); rtc_read(P(f), W, H); p = q; start(p); rtc_dab(RTC_CLONE, 60, 60, 1, -40, -40); rtc_end(); CHECK(p[(size_t)60 * W + 60] == rgb(1, 2, 3), "clone from all layers"); rtc_read(0, 0, 0);
    }
    { // a clear px's color never comes in; with the opacity locked the shape stays
        opts(); rtc_tip_round(12, 0); Pic p = fill(rgb(255, 0, 0, 0)); for (int y = 0; y < H; ++y) for (int x = 0; x < 40; ++x) p[y * W + x] = rgb(0, 200, 0);
        Pic q = p; start(p); rtc_dab(RTC_BLUR, 40, 40, 1, 0, 0); rtc_end(); bool red = false; for (uint32_t c : p) if (rtc_a(c) && rtc_r(c) > 0) red = true;
        CHECK(!red, "no red"); CHECK(rtc_a(p[(size_t)40 * W + 40]) > 60 && rtc_a(p[(size_t)40 * W + 40]) < 200, "its edge is soft: %d", rtc_a(p[(size_t)40 * W + 40]));
        p = q; start(p, nullptr, 1); rtc_dab(RTC_BLUR, 40, 40, 1, 0, 0); rtc_end(); bool same = true; for (int i = 0; i < W * H; ++i) if (rtc_a(p[i]) != rtc_a(q[i])) same = false; CHECK(same, "locked");
    }
    { // in the palette
        opts(); rtc_set(RTC_O_PALETTE, 1); const uint32_t c[] = {rgb(0, 0, 0), rgb(90, 90, 90), rgb(170, 170, 170), rgb(255, 255, 255)}; for (uint32_t k : c) rtc_pal_add(k);
        rtc_tip_round(20, 50); Pic p(W * H); for (int i = 0; i < W * H; ++i) p[i] = c[(i / 7 + i / W) % 4]; std::set<uint32_t> in(c, c + 4);
        for (int t = 2; t < 7; ++t) { start(p); rtc_dab(t, 40, 40, 0.8, 0, 0); rtc_end(); int o = 0; for (uint32_t k : p) o += !in.count(k); CHECK(o == 0, "tool %d: %d px out of the palette", t, o); }
    }
    { // heal: a spot on a slope is gone, as is a scratch dragged along; the rest stays
        opts(); Pic p = slope(), q = p; rtc_tip_round(9, 0); for (int y = 38; y < 43; ++y) for (int x = 48; x < 53; ++x) p[y * W + x] = rgb(255, 255, 255);
        Pic o((size_t)(rtc_tip_w() + 2) * (rtc_tip_h() + 2)); const int k = rtc_spot(P(p), W, H, 0, 0, 0, 0, 0, P(o), 0xFFFF0000u, 50, 40); CHECK(k == 49, "what stands out: %d px, wanted 5x5 and 1 round it", k);
        start(p); rtc_mark(50, 40); CHECK(rtc_heal() == 49, "healed"); rtc_end(); int most = 0; for (int i = 0; i < W * H; ++i) most = std::max(most, std::abs(lum(p[i]) - lum(q[i]))); CHECK(most <= 12, "as it was: off by %d", most); CHECK(diff(p, q) <= 49, "only the spot");
        p = q; for (int x = 10; x < 80; ++x) for (int y = 0; y < 2; ++y) p[(size_t)(30 + x / 8 + y) * W + x] = rgb(250, 250, 250);
        rtc_tip_round(8, 0); start(p); rtc_mark(12, 31); rtc_mark_line(12, 31, 78, 39); rtc_heal(); rtc_end(); most = 0; for (int i = 0; i < W * H; ++i) most = std::max(most, std::abs(lum(p[i]) - lum(q[i]))); CHECK(most <= 40, "the scratch: off by %d", most);
        p = q; start(p); rtc_mark(50, 40); CHECK(rtc_heal() == 0 && diff(p, q) == 0, "nothing stands out"); rtc_end();
    }
    { // heal a selection bigger than any piece, near the edge; stripes go on
        opts(); Pic q(W * H), m(W * H, 0); for (int i = 0; i < W * H; ++i) q[i] = (i / W) % 8 < 4 ? rgb(200, 180, 90) : rgb(60, 80, 160); Pic p = q;
        for (int y = 10; y < 40; ++y) for (int x = 0; x < 60; ++x) { p[y * W + x] = rgb(255, 0, 255); m[y * W + x] = 0xFFFFFFFFu; }
        start(p, &m); rtc_mark_sel(); CHECK(rtc_heal() == 30 * 60, "all of it"); rtc_end(); int pink = 0, off = 0; for (int i = 0; i < W * H; ++i) { pink += p[i] == rgb(255, 0, 255); off += std::abs(lum(p[i]) - lum(q[i])) > 60; }
        CHECK(pink == 0, "pink left: %d", pink); CHECK(off < 500, "stripes: %d px of 1800 off", off);
        p = fill(rgb(9, 9, 9)); Pic all(W * H, 0xFFFFFFFFu); start(p, &all); rtc_mark_sel(); rtc_heal(); rtc_end(); // (nothing known anywhere: it must end)
    }
    { // empty layer, tip past every edge
        opts(); rtc_tip_round(20, 50); Pic p = fill(0), q = p; start(p); for (int t = 0; t < 8; ++t) { rtc_dab(t, -5, -5, 1, 3, 3); rtc_dab(t, W + 5, H + 5, 1, 3, 3); rtc_mark(-3, -3); rtc_heal(); } rtc_end(); CHECK(diff(p, q) == 0, "clear stays clear");
    }
    printf("%d checks, %d failed\n", n, bad); return bad != 0;
}
