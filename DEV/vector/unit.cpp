// Unit test for native/vector_geom.h, rip_script.h, vector_trace.h, vector_bool.h,
// vector_offset.h (random shapes: bool-fuzz.cpp, offset-fuzz.cpp). Build + run:
//   g++ -O1 -Wall -Wextra -o /tmp/vg DEV/vector/unit.cpp && /tmp/vg
#include "../../native/vector_geom.h"
#include "../../native/warp.h"
#include "../../native/rip_script.h"
#include "../../native/vector_offset.h"
#include "../../native/font_outline.h"
#include "../../native/vector_smooth.h"
#include "../../native/vector_pixelart.h"
#include <algorithm>
#include <cstdio>
#include <string>
static int fails = 0, passes = 0;
static void check(const char *nm, const std::string &got, const std::string &want) {
    if (got == want) { passes++; return; }
    fails++; printf("FAIL %s\n got:\n%s\n want:\n%s\n", nm, got.c_str(), want.c_str());
}
static std::vector<uint32_t> pic; static int W, H;
static void begin(int w, int h, int aa) { W = w; H = h; vg_begin(w, h, aa); }
static void end() { pic.assign(W * H, 0); vg_end((uintptr_t)&pic[0]); }
static std::string map() { std::string s; for (int y = 0; y < H; y++) { if (y) s += "/"; for (int x = 0; x < W; x++) s += pic[y * W + x] >> 24 ? '#' : '.'; } return s; }
static std::string hex(int x, int y) { char b[16]; snprintf(b, sizeof b, "%08X", pic[y * W + x]); return b; }
static void path(const char *d) { vg_path(d, strlen(d)); }
static void line(double w, int cap, int join, const char *dash) { vg_stroke(w, cap, join, 4, dash, strlen(dash), 0, 1); }
// native/rip_script.h: the pixels of 8 columns, 5 rows after a script; "." = colour 0
static std::string rip(const char *s) {
    rip_run(s, (int32_t)strlen(s), 640, 350); std::vector<uint32_t> p(640 * 350); rip_image((uintptr_t)&p[0], 0); std::string m;
    for (int y = 0; y < 5; y++) { if (y) m += "/"; for (int x = 0; x < 8; x++) { int k = 0; while (k < 15 && rip_color(k) != p[y * 640 + x]) k++; m += k ? "0123456789ABCDEF"[k] : '.'; } }
    return m;
}
static std::string text(int which) { std::string s(rip_text_len(which, 0), 0); if (s.size()) rip_text(which, &s[0]); return s; }
static std::string traced(const char *m, int w) { // a mask as a path
    int h = (int)strlen(m) / w; std::vector<vtrace::Loop> l; std::string d;
    vtrace::loops(0, 0, w - 1, h - 1, [&](int x, int y) { return m[y * w + x] == '#'; }, l); vtrace::path(l, d); return d;
}
static std::string bl(int op, const std::string &a, const std::string &b, int apart = 0) {
    vb_shape(0, a.data(), (int)a.size(), 0); vb_shape(1, b.data(), (int)b.size(), 0); std::string o(vb_do(op, apart), 0); if (o.size()) vb_text(&o[0]); return o;
}
static std::string st(const char *d, double w, int cap, int join, const char *dash = "") { std::string o(vo_stroke(d, (int)strlen(d), w, cap, join, 4, dash, (int)strlen(dash), 0), 0); if (o.size()) vo_text(&o[0]); return o; }
int main() {
    begin(6, 4, 0); vg_flat(0xFF102030); path("M1 1L5 1L5 3L1 3Z"); vg_fill(0, 1); end();
    check("fill on edges", map(), "....../.####./.####./......"); check("its colour", hex(1, 1), "FF102030");
    begin(6, 5, 0); vg_flat(-1); path("M1.5 1.5L4.5 1.5L4.5 3.5L1.5 3.5Z"); vg_fill(0, 1); end();
    check("fill on centres takes them", map(), "....../.####./.####./.####./......");
    begin(6, 5, 0); vg_flat(-1); path("M1.5 1.5L4.5 1.5L4.5 3.5L1.5 3.5Z"); line(1, 0, 0, ""); end();
    check("1 px box", map(), "....../.####./.#..#./.####./......");
    begin(8, 3, 0); vg_flat(-1); path("M1.5 1.5L6.5 1.5"); line(1, 0, 0, ""); end(); check("1 px line, both ends", map(), "......../.######./........");
    begin(8, 5, 0); vg_flat(-1); path("M1.5 1.5L6.5 1.5"); line(2, 0, 0, ""); end(); check("2 px line, as the brush: the pixel and the one before", map(), ".######./.######./......../......../........");
    begin(8, 5, 0); vg_flat(-1); path("M1.5 2.5L6.5 2.5"); line(3, 0, 0, ""); end(); check("3 px line", map(), "......../.######./.######./.######./........");
    begin(8, 5, 0); vg_flat(-1); path("M2.5 2.5L5.5 2.5"); line(3, 2, 0, ""); end(); check("square ends", map(), "......../.######./.######./.######./........");
    begin(5, 5, 0); vg_flat(-1); path("M.5 .5L4.5 4.5"); line(1, 0, 0, ""); end(); check("diagonal", map(), "#..../.#.../..#../...#./....#");
    begin(12, 1, 0); vg_flat(-1); path("M.5 .5L11.5 .5"); line(1, 0, 0, "3 2"); end(); check("thin dashes", map(), "###..###..##");
    begin(12, 3, 0); vg_flat(-1); path("M0 1.5L12 1.5"); line(3, 0, 0, "4 4"); end(); check("wide dashes", map(), "####....####/####....####/####....####");
    begin(9, 9, 0); vg_flat(-1); path("M8.5 4.5C8.5 6.7091 6.7091 8.5 4.5 8.5C2.2909 8.5 .5 6.7091 .5 4.5C.5 2.2909 2.2909 .5 4.5 .5C6.7091 .5 8.5 2.2909 8.5 4.5Z"); line(1, 0, 0, ""); end();
    { bool l = false; std::string m = map(); for (int y = 0; y < 8; y++) for (int x = 0; x < 8; x++) { int n = 0; for (int k = 0; k < 4; k++) n += m[(y + k / 2) * 10 + x + k % 2] == '#'; if (n > 2) l = true; } check("a circle has no corner pixels", l ? "corner " + m : "ok", "ok"); }
    begin(4, 1, 0); vg_flat(0x80FF0000); path("M0 0L4 0L4 1L0 1Z"); vg_fill(0, 1); end(); check("translucent stays", hex(1, 0), "80FF0000");
    begin(6, 6, 0); vg_flat(-1); path("M0 0L6 0L6 6L0 6ZM2 2L4 2L4 4L2 4Z"); vg_fill(1, 1); end(); check("even-odd hole", map(), "######/######/##..##/##..##/######/######");
    begin(6, 6, 0); vg_flat(-1); path("M0 0L6 0L6 6L0 6ZM2 2L4 2L4 4L2 4Z"); vg_fill(0, 1); end(); check("non-zero has none", map(), "######/######/######/######/######/######");
    begin(4, 2, 1); vg_flat(0xFF000000); path("M.5 0L3 0L3 2L.5 2Z"); vg_fill(0, 1); end(); check("aa half", hex(0, 0) + hex(1, 1) + hex(3, 0), "80000000FF00000000000000");
    begin(8, 8, 1); vg_flat(-1); path("M2 6L2 2L6 2"); line(2, 0, 0, ""); end(); check("mitre corner", hex(1, 1), "FFFFFFFF");
    begin(8, 8, 1); vg_flat(-1); path("M2 6L2 2L6 2"); line(2, 0, 2, ""); end(); check("bevel corner", hex(1, 1).substr(0, 2) < "90" ? "cut" : "full", "cut");
    begin(4, 4, 0); vg_push(); vg_flat(0xFFFF0000); path("M0 0L4 0L4 4L0 4Z"); vg_fill(0, 1); vg_flat(0xFF0000FF); path("M0 0L2 0L2 4L0 4Z"); vg_fill(0, 1); vg_pop(.5); end();
    check("group opacity", hex(0, 0) + hex(3, 0), "800000FF80FF0000");
    uint32_t lut[3] = {0xFF000000u, 0xFF808080u, 0xFFFFFFFFu};
    begin(8, 1, 0); vg_grad(0, 1, 2, 0, 0, 4, 0, 0, 0); vg_grad_m(0, 1, 0, 0, 1, 0, 0); vg_grad_lut(0, (char *)lut, 3); path("M0 0L8 0L8 1L0 1Z"); vg_fill(0, 1); end();
    check("repeat", hex(0, 0) == hex(4, 0) && hex(0, 0) == "FF000000" && hex(3, 0) == "FFFFFFFF" ? "ok" : hex(0, 0) + hex(4, 0) + hex(3, 0), "ok");
    begin(4, 4, 0); vg_grad(0, 3, 0, 2, 2, 4, 2, 0, 0); vg_grad_m(0, 1, 0, 0, 1, 0, 0); vg_grad_lut(0, (char *)lut, 3); path("M0 0L4 0L4 4L0 4Z"); vg_fill(0, 1); end();
    check("conical", hex(3, 2) + hex(0, 1) + hex(3, 1), "FF000000FF808080FFFFFFFF");
    { uint32_t t[4] = {0xFFFF0000u, 0xFF00FF00u, 0xFF0000FFu, 0x00000000u};
      begin(5, 3, 0); vg_tile((char *)t, 2, 2, 255); vg_grad_m(0, 1, 0, 0, 1, 0, 0); path("M0 0L5 0L5 3L0 3Z"); vg_fill(0, 1); end();
      check("tiles", map() + hex(0, 0) + hex(1, 2) + hex(4, 1), "#####/#.#.#/#####FFFF0000FF00FF00FF0000FF");
      begin(5, 3, 0); vg_tile((char *)t, 2, 2, 128); vg_grad_m(0, .5, 0, 0, .5, -.5, 0); path("M0 0L5 0L5 3L0 3Z"); vg_fill(0, 1); end();
      check("tiles: twice as big, moved, half clear", hex(0, 0) + hex(1, 1) + hex(2, 1) + hex(3, 0), "8000FF0080FF000080FF00008000FF00"); }
    begin(8, 8, 0); vg_flat(-1); path("M2 2L6 2L6 6L2 6Z"); vg_side(1, 0); line(1, 0, 0, ""); end(); check("stroke outside", map(), "......../.######./.#....#./.#....#./.#....#./.#....#./.######./........");
    begin(8, 8, 0); vg_flat(-1); path("M2 2L6 2L6 6L2 6Z"); vg_side(2, 0); line(1, 0, 0, ""); end(); check("stroke inside", map(), "......../......../..####../..#..#../..#..#../..####../......../........");
    begin(8, 8, 1); vg_flat(-1); path("M2 2L6 2L6 6L2 6Z"); vg_side(2, 0); line(1, 0, 0, ""); line(1, 0, 0, ""); end(); check("aa: inside, then on it again", hex(2, 2) + hex(1, 3).substr(0, 2) + hex(3, 3), "FFFFFFFF8000000000");
    begin(9, 9, 0); vg_flat(-1); path("M1 1L8 1L8 8L1 8ZM3 3L6 3L6 6L3 6Z"); vg_side(2, 1); line(1, 0, 0, ""); end(); check("inside a ring with a hole", map(), "........./.#######./.#######./.##...##./.##...##./.##...##./.#######./.#######./.........");
    uint32_t fade[2] = {0xFFFFFFFFu, 0x00FFFFFFu};
    begin(4, 1, 0); vg_grad(1, 1, 0, 0, 0, 4, 0, 0, 0); vg_grad_m(1, 1, 0, 0, 1, 0, 0); vg_grad_lut(1, (char *)fade, 2); vg_flat(0xFF00FF00); path("M0 0L4 0L4 1L0 1Z"); vg_fill(0, 1); vg_nomask(); end();
    check("transparency", hex(0, 0) + hex(3, 0), "FF00FF0000000000");
    check("rip: a line", rip("!|c04|L01010601"), "......../.444444./......../......../........");
    check("rip: a bar", rip("!|S0102|B01010302"), "......../.222..../.222..../......../........");
    check("rip: a filled polygon keeps its outline", rip("!|S0102|c0F|p040000040004040004"), "FFFFF.../F222F.../F222F.../F222F.../FFFFF...");
    check("rip: a line goes on after a backslash", rip("!|c04|L01\\\r\n010601\r\n"), "......../.444444./......../......../........");
    check("rip: a pattern", rip("!|s4Q004Q004Q004Q0002|B00000704").find('2') != std::string::npos ? "ok" : "none", "ok");
    check("rip: none in it", rip_run("hello", 5, 640, 350) ? "some" : "none", "none");
    { const char *f = "!|*|c04|L0101\\\r\n0601\r\n!|@0505a\\|b|#|#\r\n"; int n = rip_strip(f, (int32_t)strlen(f)); // the recording of a layer
      check("rip: the commands without their lines", text(5), "|*|c04|L01010601|@0505a\\|b"); check("rip: and how many", std::to_string(n), "4"); }
    { auto live = [](const char *t, int keep) { rip_live(t, (int32_t)strlen(t), 640, 350, keep); }; // the state goes on from what was kept
      live("|c04|S0502", 1); check("rip: the state in force", text(4), "c04 W00 S0502 =00000001 Y00000100");
      live("|c04|S0502|B00000505|c0E", 0); check("rip: on from what was kept", text(4).substr(0, 3) + (rip_used(2) ? " drawn" : " not"), "c0E drawn");
      live("|c04|S0502", 0); check("rip: and back", rip_used(2) ? "drawn" : "not", "not");
      live("|c0F|R05050F0F", 0); check("rip: a flood's border, exact", std::to_string(rip_border(8, 8)), "271"); check("rip: outside it", std::to_string(rip_border(0, 0)), "271");
      live("|a0F04", 0); check("rip: a colour of the 64", std::to_string(rip_ispal(15)), "4"); }
    { auto size = [](const char *font) { rip_live(font, (int32_t)strlen(font), 640, 350, 0); return std::to_string(rip_measure("AB", 2, 0)) + "x" + std::to_string(rip_measure("AB", 2, 1)); };
      check("rip: text measured", size("|c0F") + " " + size("|Y00000300") + " " + size("|Y00010100"), "16x8 48x24 8x16"); }
    check("trace: a pixel", traced("....#....", 3), "M1 1L2 1L2 2L1 2Z");
    { std::string d = traced("#####...##.#.##...#####", 5); check("trace: two parts", std::count(d.begin(), d.end(), 'M') > 1 ? "ok" : d, "ok"); }
    { const uint32_t R = 0xFFAA0000u; rip("!|c04"); uint32_t p[36]; for (int i = 0; i < 36; i++) p[i] = R;
      rip_areas((uintptr_t)p, 6, 6, .5); check("areas: a square through its outermost pixels", text(2), "4 32 4 0 0 5 0 5 5 0 5\n");
      p[14] = p[15] = p[20] = p[21] = 0; rip_areas((uintptr_t)p, 6, 6, .5); check("areas: a hole is joined on by a side there and back", text(2).substr(0, 7), "4 32 11");
      std::fill(p, p + 36, 0x80AA0000u);
      rip_areas((uintptr_t)p, 6, 6, .5); check("areas: half see-through", text(2).substr(0, 4), "4 16");
      std::fill(p, p + 36, 0);
      check("areas: nothing", rip_areas((uintptr_t)p, 6, 6, .5) ? "some" : "none", "none"); }
    const std::string C = "M60 40C60 51.0457 51.0457 60 40 60C28.9543 60 20 51.0457 20 40C20 28.9543 28.9543 20 40 20C51.0457 20 60 28.9543 60 40Z", B = "M0 0L20 0L20 10L0 10Z";
    check("bool: a quarter of a circle", bl(3, C, "M40 10L80 10L80 40L40 40Z"), "M40 20C51.0457 20 60 28.9543 60 40L40 40Z");
    check("bool: boxes side by side are one box", bl(1, B, "M20 0L30 0L30 10L20 10Z"), "M0 0L30 0L30 10L0 10Z");
    check("bool: a shape and itself", bl(1, C, C) == C && bl(2, C, C) == "" && bl(3, C, C) == C && bl(4, C, C) == "" ? "ok" : "no", "ok");
    check("bool: a hole goes the other way", bl(2, "M0 0L9 0L9 9L0 9Z", "M3 3L6 3L6 6L3 6Z"), "M0 0L9 0L9 9L0 9ZM6 3L3 3L3 6L6 6Z");
    check("bool: a corner apart", bl(1, "M0 0L2 0L2 2L0 2Z", "M2 2L4 2L4 4L2 4Z", 1), "M0 0L2 0L2 2L0 2Z\nM2 2L4 2L4 4L2 4Z");
    check("bool: a line cut", bl(5, "M0 5L30 5", B) + "|" + bl(6, "M0 5L30 5", B), "M0 5L20 5|M20 5L30 5");
    check("bool: a closed line keeps its run through the start", bl(6, "M0 0L20 0L20 10L0 10Z", "M15 -5L25 -5L25 15L15 15Z"), "M15 10L0 10L0 0L15 0");
    check("bool: nothing", bl(3, B, "M50 0L60 0L60 10Z") + bl(1, "", ""), "");
    check("stroke: a line", st("M0 5L30 5", 4, 0, 0), "M0 3L30 3L30 7L0 7Z");
    check("stroke: square ends", st("M0 5L30 5", 4, 2, 0), "M32 3L32 7L-2 7L-2 3Z");
    check("stroke: a mitre corner", st("M0 0L20 0L20 20", 4, 0, 0), "M0 -2L22 -2L22 20L18 20L18 2L0 2Z");
    check("stroke: a bevel corner", st("M0 0L20 0L20 20", 4, 0, 2), "M0 -2L20 -2L22 0L22 20L18 20L18 2L0 2Z");
    check("stroke: a box has a hole", st("M0 0L20 0L20 20L0 20Z", 2, 0, 0), "M21 -1L21 21L-1 21L-1 -1ZM19 1L1 1L1 19L19 19Z");
    check("stroke: dashes", st("M0 5L30 5", 4, 0, 0, "10 5"), "M0 3L10 3L10 7L0 7ZM15 3L25 3L25 7L15 7Z");
    check("stroke: a dot", st("M5 5L5 5", 4, 2, 0) + st("M5 5L5 5", 4, 0, 0), "M3 3L7 3L7 7L3 7Z");
    { std::string o = st(C.c_str(), 4, 0, 0), p = st(C.c_str(), 60, 0, 0); check("stroke: a circle is two circles", std::count(o.begin(), o.end(), 'C') == 8 && std::count(o.begin(), o.end(), 'M') == 2 ? "ok" : o, "ok");
      check("stroke: wider than the circle: no hole", std::count(p.begin(), p.end(), 'M') == 1 ? "ok" : p, "ok"); }
    { uint32_t p[6] = {0, 0xFFFF0000u, 0xFFFF0000u, 0x80FFFFFFu, 0, 0xFFFF0000u}; int n = vt_split((uintptr_t)p, 3, 2, 0); std::string o = std::to_string(n);
      for (int i = 0; i < n; i++) { char b[12]; snprintf(b, sizeof b, " %08X ", vt_color(i)); std::string d(vt_color_d(i), 0); vt_text(&d[0]); o += b + d; }
      check("trace: a path a colour", o, "2 FFFF0000 M1 0L3 0L3 2L2 2L2 1L1 1Z 80FFFFFF M0 1L1 1L1 2L0 2Z"); }
    { const char *m = "aab.a" "a.b.a" "aaaba"; uint32_t p[15]; for (int i = 0; i < 15; i++) p[i] = m[i] == 'a' ? 0xFF0000AAu : m[i] == 'b' ? 0xFFBB0000u : 0;
      std::string o; int n = vt_split((uintptr_t)p, 5, 3, 1); for (int i = 0; i < n; i++) { std::string d(vt_color_d(i), 0); vt_text(&d[0]); o += std::to_string(vt_color_no(i)) + ":" + d + " "; }
      check("trace: areas that touch by a side", o, "0:M0 0L2 0L2 1L1 1L1 2L3 2L3 3L0 3Z 1:M2 0L3 0L3 2L2 2Z 0:M4 0L5 0L5 3L4 3Z 1:M3 2L4 2L4 3L3 3Z "); }
    { // cells of 4 x 4: full, full, lower half, right half, a dot on blue twice, blank on blue, clear
      const char *m = "aaaaaaaa...." "..aa" "bbbbbbbbbbbb", *q = "aaaaaaaa...." "..aa" "bccbbccbbbbb", *z = "aaaaaaaaaaaa" "..aa" "bbbbbbbbbbbb";
      std::string all = std::string(m) + q + z + z; uint32_t p[112]; for (int i = 0; i < 112; i++) p[i] = all[i] == 'a' ? 0xFF0000AAu : all[i] == 'b' ? 0xFFBB0000u : all[i] == 'c' ? 0xFFFFFFFFu : 0;
      std::string o; int n = vt_cells((uintptr_t)p, 28, 4, 4, 4);
      for (int i = 0; i < n; i++) { char b[80]; snprintf(b, sizeof b, "%X %d,%d %dx%d ", vt_color(i) >> 16 & 255, vt_cell(i, 1), vt_cell(i, 2), vt_cell(i, 3), vt_cell(i, 4)); o += b; if (!vt_cell(i, 3)) { std::string d(vt_color_d(i), 0); vt_text(&d[0]); o += d + " "; } }
      check("cells: boxes, a run one box", o, "0 0,0 8x4 0 8,2 4x2 0 14,0 2x4 BB 16,0 12x4 FF 17,1 0x0 M17 1L19 1L19 2L17 2ZM21 1L23 1L23 2L21 2Z "); }
    { // pixel art: X = black, . = clear
      auto art = [&](int w, const std::string &m, int sharp) { std::vector<uint32_t> p; for (char c : m) p.push_back(c == 'X' ? 0xFF000000u : c == 'r' ? 0xFFFF0000u : 0); std::string o; int n = vp_trace((uintptr_t)p.data(), w, (int)m.size() / w, sharp); for (int i = 0; i < n; i++) { std::string d(vp_d(i), 0); vp_text(i, &d[0]); o += (i ? " " : "") + d; } return o; };
      std::string box = "......" ".XXX.." ".XXX.." ".XXX.." "......"; check("pixel art: a box", art(6, box, 1), "M1 1L4 1L4 4L1 4Z"); check("pixel art: a box made round", art(6, box, 0).find('C') != std::string::npos ? "ok" : "no", "ok");
      std::string o = art(4, "X..." ".X.." "..X." "...X", 1); check("pixel art: a diagonal is one shape", std::count(o.begin(), o.end(), 'M') == 1 && vp_color_no(0) == 0 && std::fabs(vp_area(0) - 4) < 1.5 ? "ok" : o, "ok");
      art(4, "XXrr" "XXrr" "rrXX" "rrXX", 1); double a = 0; for (size_t i = 0; i < vpixel::items().size(); i++) a += vp_area((int)i); check("pixel art: all of it is covered", std::fabs(a - 16) < 1e-9 ? "ok" : std::to_string(a), "ok"); check("pixel art: nothing", vp_trace(0, 0, 0, 1) ? "some" : "none", "none"); }
    { // smooth traces: 40 x 40, a disc, a box, a speck
      std::vector<uint32_t> p(1600); auto set = [&](auto in, uint32_t c) { for (int y = 0; y < 40; y++) for (int x = 0; x < 40; x++) if (in(x, y)) p[y * 40 + x] = c; };
      auto d = [&](int i) { std::string t(vs_d(i), 0); vs_text(i, &t[0]); return t; }; auto has = [](const std::string &t, char c) { return (int)std::count(t.begin(), t.end(), c); }; char b[90];
      set([](int x, int y) { return x >= 5 && x < 25 && y >= 8 && y < 30; }, 0xFF102030u); vs_options(2, 1, .2, 0);
      int n = vs_mask((uintptr_t)p.data(), 40, 40, 50, 0); snprintf(b, sizeof b, "%d %08X nodes %d curves %d", n, vs_color(0), vs_nodes(0), has(d(0), 'C')); check("smooth: a box keeps its corners", b, "1 FF102030 nodes 4 curves 0");
      p[39] = 0xFF102030u; check("smooth: a speck goes", (vs_mask((uintptr_t)p.data(), 40, 40, 50, 0), vs_nodes(0) == 4) ? "ok" : "stays", "ok");
      vs_options(0, 1, .2, 0); check("smooth: a speck kept", (vs_mask((uintptr_t)p.data(), 40, 40, 50, 0), has(d(0), 'M') == 2) ? "ok" : "gone", "ok");
      std::fill(p.begin(), p.end(), 0); set([](int x, int y) { return (x - 20) * (x - 20) + (y - 20) * (y - 20) < 200; }, 0xFF000000u); vs_options(2, 1, .2, 0);
      vs_mask((uintptr_t)p.data(), 40, 40, 50, 0); snprintf(b, sizeof b, "lines %d curves %s", has(d(0), 'L'), has(d(0), 'C') >= 3 && has(d(0), 'C') <= 16 ? "few" : "many"); check("smooth: a disc is curves", b, "lines 0 curves few");
      std::fill(p.begin(), p.end(), 0xFFFFFFFFu); set([](int x, int y) { return x >= 10 && x < 30 && y >= 10 && y < 30; }, 0xFF0000FFu); set([](int x, int y) { return x >= 15 && x < 20 && y >= 15 && y < 20; }, 0xFF000000u); set([](int x, int y) { return y == 0 && x < 20; }, 0xFFFEFEFEu);
      n = vs_colors((uintptr_t)p.data(), 40, 40, 3, 1); std::string o = std::to_string(n); for (int i = 0; i < n; i++) o += " " + std::to_string(has(d(i), 'M')); check("smooth: layered colours have no holes", o, "3 1 1 1");
      n = vs_colors((uintptr_t)p.data(), 40, 40, 3, 0); o = std::to_string(n); for (int i = 0; i < n; i++) o += " " + std::to_string(has(d(i), 'M')); check("smooth: cut-out colours have", o, "3 2 2 1");
      snprintf(b, sizeof b, "%d", vs_light((uintptr_t)p.data(), 40, 40)); check("smooth: the light that parts it", atoi(b) > 12 && atoi(b) < 99 ? "ok" : b, "ok");
      vs_options(-5, 9, -1, 7); check("smooth: nothing, odd options", std::to_string(vs_mask((uintptr_t)p.data(), 1, 1, 0, 0)) + std::to_string(vs_colors((uintptr_t)p.data(), 0, 0, 0, 1)), "00"); }
    { std::string b; FILE *f = fopen("ASSETS/FONTS/Tiny5-Regular.ttf", "rb"); if (f) { char c[4096]; size_t n; while ((n = fread(c, 1, sizeof c, f))) b.append(c, n); fclose(f); }
      std::string o = "unread"; if (b.size() && fo_font(&b[0], (int)b.size())) { o.assign(fo_glyph('L', 8), 0); fo_text(&o[0]); }
      printf("     L: %s base %d wide %d\n", o.c_str(), fo_base(8), fo_wide('L', 8));
      check("font: a letter's lines", o[0] == 'M' && o.back() == 'Z' && std::count(o.begin(), o.end(), 'M') == 1 && std::count(o.begin(), o.end(), 'C') == 0 ? "ok" : o, "ok");
      check("font: a blank", fo_glyph(' ', 8) ? "some" : "none", "none");
      check("font: not one", fo_font(&o[0], (int)o.size()) || fo_glyph('L', 8) ? "read" : "no", "no");
      if (b.size() > 3000) { int k = fo_font(&b[0], 3000); for (int c = 32; k && c < 256; c++) fo_glyph(c, 20); check("font: cut off", "alive", "alive"); } }
    { std::vector<uint32_t> s(40 * 20, 0), c(s); char b[80]; int n; for (int y = 5; y < 15; y++) for (int x = 5; x < 35; x++) s[y * 40 + x] = 0xFF2040C0u;
      std::string lut; for (int k = 0; k < 256; k++) { uint32_t v = 0xFFFFFFu | (uint32_t)(255 - k) << 24; lut.append((char *)&v, 4); }
      auto grad = [&](double x) { vg_grad(1, 1, 0, x, 0, x + 40, 0, 0, 0); vg_grad_m(1, 1, 0, 0, 1, 0, 0); vg_grad_lut(1, lut.data(), 256); };
      auto S = (uintptr_t)s.data(), C = (uintptr_t)c.data(); grad(0); vg_fade_mul(S, C, 40, 20);
      check("fade: from solid to clear", (c[10 * 40 + 6] >> 24) > 200 && (c[10 * 40 + 34] >> 24) < 50 && !c[0] && (c[10 * 40 + 6] & 0xFFFFFF) == 0x2040C0u ? "ok" : "wrong", "ok");
      check("fade: nothing changed", std::to_string(vg_fade_diff(S, C, 40, 20)), "0");
      auto was = c; c[10 * 40 + 20] = 0xFFFF0000u; c[10 * 40 + 21] = 0; snprintf(b, sizeof b, "%d", vg_fade_diff(S, C, 40, 20)); check("fade: two pixels changed", b, "6");
      vg_fade_take(S, C, 40, 20); snprintf(b, sizeof b, "%08X %08X %08X", s[10 * 40 + 20], s[10 * 40 + 21], s[10 * 40 + 22]); check("fade: they go in", b, "FFFF0000 00000000 FF2040C0");
      s[10 * 40 + 20] = s[10 * 40 + 21] = 0xFF2040C0u; std::fill(c.begin(), c.end(), 0); for (int y = 5; y < 15; y++) for (int x = 5; x < 35; x++) c[(y + 2) * 40 + x - 3] = was[y * 40 + x];
      n = vg_fade_shift(S, C, 40, 20); snprintf(b, sizeof b, "%d %d %d", n, vg_fade_dx(), vg_fade_dy()); check("fade: moved", b, "1 -3 2");
      c[7 * 40 + 9] ^= 1; check("fade: moved and changed", std::to_string(vg_fade_shift(S, C, 40, 20)), "0"); vg_nomask(); }
    { std::vector<uint32_t> s(60 * 40, 0), d(s); char b[160]; for (int y = 10; y < 30; y++) for (int x = 20; x < 40; x++) s[y * 60 + x] = 0xFF000000u | (uint32_t)(x * 5) << 8;
      auto S = (uintptr_t)s.data(), D = (uintptr_t)d.data(); auto box = [&]() { int a = 99, c = 99, e = -1, f = -1; for (int y = 0; y < 40; y++) for (int x = 0; x < 60; x++) if (d[y * 60 + x] >> 24) { a = std::min(a, x); c = std::min(c, y); e = std::max(e, x); f = std::max(f, y); } snprintf(b, sizeof b, "%d %d %d %d", a, c, e, f); return std::string(b); };
      auto odd = [&]() { int n = 0; for (uint32_t v : d) if (v && std::find(s.begin(), s.end(), v) == s.end()) n++; return n; };
      wp_open(S, 60, 40); wp_draw(D, 0); check("warp: nothing done", d == s ? "same" : "other", "same");
      wp_dab(0, 45, 20, 10, 0, 12, 1); wp_draw(D, 1); std::string o = box(); check("warp: a push takes the edge along", d[20 * 60 + 44] >> 24 && !(d[10 * 60 + 41] >> 24) && d[20 * 60 + 10] == 0 ? "ok" : o, "ok"); check("warp: hard keeps the colours", std::to_string(odd()), "0");
      wp_draw(D, 0); check("warp: smooth mixes them", odd() > 0 ? "ok" : "none", "ok");
      for (int k = 0; k < 200; k++) wp_dab(4, 45, 20, 0, 0, 80, .5);
      wp_draw(D, 1); check("warp: restore", d == s ? "same" : "other", "same");
      wp_open(S, 60, 40); wp_box(0, 0, 24, 40); wp_dab(0, 45, 20, 10, 0, 12, 1); wp_draw(D, 1); check("warp: out of the box nothing moves", d == s ? "same" : "other", "same");
      wp_open(S, 60, 40); for (int k = 0; k < 20; k++) wp_dab(2, 30, 20, 0, 0, 30, .05); wp_draw(D, 1); o = box(); check("warp: pinched", d[20 * 60 + 21] == 0 && d[20 * 60 + 30] ? "smaller" : o, "smaller");
      wp_open(S, 60, 40); for (int k = 0; k < 20; k++) wp_dab(3, 30, 20, 0, 0, 30, .05); wp_draw(D, 1); o = box(); check("warp: bloated", d[20 * 60 + 17] ? "bigger" : o, "bigger");
      wp_open(S, 60, 40); wp_mesh(3, 3, 20, 10, 20, 20); wp_mesh_draw(D, 0); check("warp: a flat mesh", d == s ? "same" : "other", "same");
      for (int k = 0; k < 16; k++) wp_mesh_pt(k, 20 + (k % 4) * 20 / 3. + 5, 10 + (k / 4) * 20 / 3. - 4); wp_mesh_draw(D, 0); o = box() + (d[6 * 60 + 25] == s[10 * 60 + 20] ? " same" : " other"); check("warp: the whole mesh moved", o, "25 6 44 25 same");
      wp_mesh(3, 3, 20, 10, 20, 20); wp_mesh_pt(0, 12, 4); wp_mesh_draw(D, 1); o = box(); check("warp: a corner pulled", d[5 * 60 + 13] >> 24 && std::to_string(odd()) == "0" ? "ok" : o, "ok");
      wp_mesh_at(20, 10); snprintf(b, sizeof b, "%.3f %.3f", wp_x(), wp_y()); check("warp: a place on it", b, "12.000 4.000");
      wp_dab_at(0, 45, 20, 55, 20, 10, 0, 12, 1); snprintf(b, sizeof b, "%s", wp_x() > 50 && wp_x() < 55.1 && wp_y() == 20 ? "along" : "off"); check("warp: a place pushed", b, "along");
      wp_dab_at(1, 50, 20, 45, 20, 0, 0, 1e6, M_PI / 2); snprintf(b, sizeof b, "%.2f %.2f", wp_x(), wp_y()); check("warp: a place turned", b, "45.00 25.00");
      wp_open(0, 0, 0); wp_dab(0, 1, 1, 1, 1, 5, 1); wp_draw(D, 1); wp_mesh_draw(D, 1); wp_open(S, 60, 40); wp_dab(0, -50, 900, 1e5, -1e5, 30, 1); wp_mesh(0, 99, 5, 5, 0, 0); wp_mesh_draw(D, 0); wp_close(); check("warp: odd input", "alive", "alive"); }
    printf("%d pass, %d fail\n", passes, fails);
    return fails != 0;
}
