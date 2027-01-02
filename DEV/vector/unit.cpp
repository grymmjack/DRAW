// Unit test for native/vector_geom.h, rip_script.h, vector_trace.h, vector_bool.h,
// vector_offset.h (random shapes: bool-fuzz.cpp, offset-fuzz.cpp). Build + run:
//   g++ -O1 -Wall -Wextra -o /tmp/vg DEV/vector/unit.cpp && /tmp/vg
#include "../../native/vector_geom.h"
#include "../../native/warp.h"
#include "../../native/rip_script.h"
#include "../../native/rip_words.h"
#include "../../native/rip_edit.h"
#include "../../native/igs_script.h"
#include "../../native/igs_sound.h"
#include "../../native/igs_edit.h"
#include "../../native/igs_compile.h"
#include "../../native/igs_tune.h"
#include "../../native/atari_text.h"
#include "../../native/modem.h"
#include "../../native/sixel.h"
#include "../../native/uni_cell.h"
#include "../../native/teletext.h"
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
// native/igs_script.h: 12 columns, 6 rows after a script, a letter a register ("." = 0); how many items, and whether they are the whole of it
static std::string igsp(const std::string &t, int res = 0, int x0 = 0, int y0 = 0) {
    igs_load(t.data(), (int)t.size(), res); igs_still(); std::string m;
    for (int y = 0; y < 6; y++) { if (y) m += "/"; for (int x = 0; x < 12; x++) { int k = igs::st().px[(size_t)(y0 + y) * igs_w() + x0 + x]; m += k ? "0123456789ABCDEF"[k] : '.'; } }
    return m;
}
static std::string igsi(const std::string &t) { // the items: a letter and its numbers each
    int n = igs_load(t.data(), (int)t.size(), -1); std::string o, back; for (int i = 0; i < n; i++) { back += t.substr(igs_item(i, 0), igs_item(i, 1)); int c = igs_item(i, 2); o += c ? std::string(1, (char)c) : "text"; for (int k = 0; k < igs_item(i, 4); k++) { char b[24]; int v = igs_item(i, 10 + k); if (v >> 20) snprintf(b, sizeof b, " %c%d", "?rRxy+-!]"[v >> 20], v & 0xFFFF); else snprintf(b, sizeof b, " %d", v); o += b; } if (igs_item(i, 3)) o += "!"; o += ";"; }
    return o + (back == t ? "" : " LOST BYTES");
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
    // IGS: the reader
    check("igs chain", igsi("G#C>1,2:L>10,10,90,50:L 90,50,10,90:"), "C 1 2;L 10 10 90 50;L 90 50 10 90;");
    check("igs text between", igsi("Hi\r\nG#s>0:\r\nG#P 1,2:"), "text;s 0;P 1 2;");
    check("igs number over two lines", igsi("G#f>3,1,2,3,_\r\n4,5,6:P>1,2:\r\n"), "f 3 1 2 3 4 5 6;P 1 2;");
    check("igs W and what follows", igsi("G#W>20,50,HE:LLO@L 0,0,9,9:"), "W 20 50;L 0 0 9 9;");
    check("igs a number too many, a letter for a 0", igsi("G#Z>1,2,3,4,5:P>1,2:\r\nG#E>5,20,O:P>3,4:"), "Z 1 2 3 4!;P 1 2;E 5 20 0!;P 3 4;");
    check("igs a number missing", igsi("G#b>S>1,2,3,4:P>1,2:"), "b 0!;S 1 2 3 4;P 1 2;");
    { auto g = [](const char *t) { igs_load(t, (int)strlen(t), -1); return std::to_string(igs::st().res); };
      check("igs guess: text in a loop goes to x 340, or only to 300", g("G#&>60,340,280,0,W@2,x,130,A@B@") + g("G#&>340,60,280,0,W@2,x,130,A@B@") + g("G#&>20,300,280,0,W@2,x,130,A@B@") + g("G#&>0,400,100,0,W@2,10,130,A@B@C@D@E@"), "1100"); }
    check("igs loop", igsi("G#&>0,9,3,0,L,4,x,0,!9,+5:P>1,2:"), "& 0 9 3 0 x0 0 !9 +5;P 1 2;");
    check("igs raw bytes", igsi("G#N>3,6,G#L>1:P>1,2:"), "N 3 6;P 1 2;");
    check("igs blits", igsi("G#G>1,3,0,0,9,9:G>2,3,5,5:G>0,3,0,0,9,9,1,1:"), "G 1 3 0 0 9 9;G 2 3 5 5;G 0 3 0 0 9 9 1 1;");
    // ... the picture
    check("igs box and line", igsp("G#C>2,2:B>1,1,4,3,0:C>1,4:L>6,0,11,5:"), "......4...../.1111..4..../.1111...4.../.1111....4../..........4./...........4");
    check("igs pens are registers", igsp("G#C>2,1:Z>0,0,1,0:C>2,6:Z>2,0,3,0:C>2,15:Z>4,0,5,0:"), "FF33DD....../............/............/............/............/............");
    check("igs xor twice", igsp("G#M>3:Z>0,0,5,2:Z>0,0,2,2:"), "...FFF....../...FFF....../...FFF....../............/............/............");
    check("igs pattern, see-through", igsp("G#M>2:C>2,1:A>2,4,0:Z>0,0,11,1:"), "F.F.F.F.F.F./.F.F.F.F.F.F/............/............/............/............");
    { std::string g6(1536, 0), g8(2048, 0), g16(4096, 0); for (int y = 0; y < 6; y++) g6[65 * 6 + y] = (char)(y % 2 ? 0xA8 : 0x54), g6[188 * 6 + y] = (char)0xFC;
      for (int y = 0; y < 8; y++) g8[65 * 8 + y] = (char)(0x80 >> y); igs_font_st(g6.data(), g8.data(), g16.data());
      igs_load("A", 1, 0); std::string m; for (int y = 0; y < 3; y++) m += std::to_string(igs::tiny(65, y)) + " "; m += std::to_string(igs::tiny(20, 0)) + " " + std::to_string(igs::letter(65, 1, 8)) + " " + std::to_string(igs::letter(14, 1, 8));
      check("igs: the ST's own letters, 20 where 188 is", m, "21 42 21 63 64 0"); std::string a(2048, 0), b(4096, 0); igs_font(a.data(), b.data()); check("igs: and the PC's again", std::to_string(igs::rom()) + std::to_string(igs::letter(14, 15, 16) != 0), "01"); }
    { const char *t = "G#&>400,0,5,0,J,12,0,399,x,y,0,90:639,399,x,y,90,180:"; igs_load(t, (int)strlen(t), -1); int h = igs::st().res; t = "G#&>9,0,1,0,J,6,20,99,x,y,0,360:"; igs_load(t, (int)strlen(t), -1);
      check("igs the screen by a loop's points", std::to_string(h) + std::to_string(igs::st().res), "20"); }
    check("igs loop draws", igsp("G#C>1,1:&>0,9,3,0,P,2,x,1:"), "............/F..F..F..F../............/............/............/............");
    check("igs grab and put", igsp("G#Z>0,0,1,1:G>1,3,0,0,2,2:G>2,3,6,3:"), "FF........../FF........../............/......FF..../......FF..../............");
    check("igs flood stops at a line", igsp("G#L>4,0,4,5:L>0,5,4,5:C>2,2:F>1,1:"), "1111F......./1111F......./1111F......./1111F......./1111F......./FFFFF.......");
    check("igs the picture before the last wipe", igsp("G#Z>0,0,1,0:t>5:s>4:I>0:"), "FF........../............/............/............/............/............");
    { std::string t = "G#Z>0,0,99,99:t>5:C>2,0:Z>0,0,319,199:t>1:Z>5,5,6,6:"; igs_load(t.data(), (int)t.size(), 0); igs_still(); // (ends with an empty screen)
      check("igs a show that ends empty", std::to_string(igs::st().px[50 * 320 + 50]) + " " + std::to_string(igs::st().px[150 * 320 + 250]), "15 0"); }
    { // < waits only when live: a key, a line, a click on a zone that sends a command back
      std::string o; auto go = [&](const char *t, bool live) { igs_load(t, (int)strlen(t), 0); igs_play_begin(0, 0); if (live) igs_live(); o += " "; }; auto add = [&](int v) { o += std::to_string(v) + ","; };
      go("G#C>1,1:<>0,0,0:P>3,4:", true); add(igs_play_to(9)); add(igs_asks()); add(igs_key('x')); add(igs_play_to(9));
      go("G#<>0,1,1:P>3,4:", true); add(igs_play_to(9)); add(igs_asks()); add(igs_key('A')); add(igs_key(8)); add(igs_key(13)); add(igs_play_to(9));
      go("G#C>2,1:X>4,9998:X>4,3,10,10,20,20,11,G#Z>0,0,1,1:<>0,2,0:", true); add(igs_play_to(9)); add(igs_asks()); add(igs_click(5, 5)); add(igs_click(15, 20)); add(igs_play_to(9)); add(igs::st().px[321] != 0);
      go("G#t>5:P>1,1:", true); igs_play_to(1); add((int)igs_pause(1)); add((int)igs_pause(6));
      go("G#<>0,0,0:P>3,4:", false); add(igs_play_to(9));
      check("igs input", o, " 5,0,1,3, 5,1,0,0,1,3, 5,2,0,1,3,1, 5,-1, 3,"); }
    { const char *t = "G#b>0:b>8:b>19:b>22,6:b>21:"; igs_load(t, (int)strlen(t), 0); std::string o; for (int i = 0; i < 5; i++) { std::string w(igs_words(i), ' '); igs_text(&w[0]); o += w + ";"; }
      check("igs sounds have names", o, "SOUND 0 - ALIEN INVASION;SOUND 8 - LONG BELL;SOUND 19 - LANDING;SOUND: RESET - EXPLOSION;SOUND: STOP;"); }
    { // native/igs_edit.h: writing into a file
      auto load = [](const std::string &t) { igs_load(t.data(), (int)t.size(), 0); }; auto got = [](int n) { std::string s(n, ' '); igs_ed_get(&s[0]); std::string o; for (char c : s) o += c == 13 ? std::string() : c == 10 ? std::string("/") : std::string(1, c); return o; };
      load("G#C>2,2:Z>0,0,3,3:\r\n"); igs_ed_begin(-1, -1); igs_ed_pen(2, 4); igs_ed_pen(2, 4); igs_ed_cmd("Z>5,0,6,1:", 10); check("igs edit: at the end", got(igs_ed_done()), "G#C>2,2:Z>0,0,3,3:/G#C>2,4:Z>5,0,6,1:/");
      load("G#C>2,2:Z>0,0,3,3:Z>8,0,9,1:\r\nG#L>0,0,1,1:\r\n"); igs_ed_begin(2, 2); igs_ed_pen(2, 4); igs_ed_cmd("Z>5,0,6,1:", 10); check("igs edit: inside a chain, the color back", got(igs_ed_done()), "G#C>2,2:Z>0,0,3,3:C>2,4:Z>5,0,6,1:C>2,2:Z>8,0,9,1:/G#L>0,0,1,1:/"); check("igs edit: where it goes on", std::to_string(igs_ed_at()), "5");
      load("G#P 1,1:G#P 2,2:"); igs_ed_begin(1, 1); igs_ed_cmd("F>5,5:", 6); check("igs edit: between two that are no chain", got(igs_ed_done()), "G#P 1,1:G#F>5,5:/G#P 2,2:");
      load("G#P>1,1:D>9,9:\r\n"); igs_ed_begin(1, 1); igs_ed_cmd("L>0,0,5,5:", 10); check("igs edit: a D goes on from where it did", got(igs_ed_done()), "G#P>1,1:L>0,0,5,5:X>10,1,1:D>9,9:/");
      load(""); igs_ed_begin(-1, -1); igs_ed_line(2, 1, 0); igs_ed_line(1, 5, 60); igs_ed_mode(2, 1); igs_ed_mode(2, 0); igs_ed_text(5, 18, 1); igs_ed_write(4, 9, "A@B", 3); check("igs edit: settings", got(igs_ed_done()), "G#T>2,2,1:T>2,1,5:T>2,1,60:M>2:E>5,18,1:W>4,9,A B@/");
      load("G#I>0:s>0:\r\n"); igs_ed_begin(-1, -1); igs_ed_cmd("P>1,1:", 6); check("igs edit: an empty picture keeps its start", got(igs_ed_done()), "G#I>0:s>0:/G#P>1,1:/");
      load(""); igs_ed_begin(-1, -1); for (int i = 0; i < 300; i++) igs_ed_pt(i, (i & 1) * 9); igs_ed_poly(0, 0); igs_ed_done(); std::vector<igs::Item> v; igs::parse(igs::ed().src, v); std::string n; for (const igs::Item &i : v) n += std::string(1, (char)i.cmd) + std::to_string(i.a[0]) + (i.odd ? "!" : "") + " "; check("igs edit: 300 points", n, "z128 z128 z46 ");
      igs_ed_begin(-1, -1); for (int i = 0; i < 300; i++) igs_ed_pt(150 + (int)(140 * cos(i * .021)), 100 + (int)(90 * sin(i * .021))); igs_ed_poly(1, 0); igs_ed_done(); igs::parse(igs::ed().src, v); check("igs edit: a filled shape has 128 at most", v.size() == 1 && v[0].cmd == 'f' && v[0].a[0] <= 128 && v[0].a[0] > 30 ? "yes" : std::to_string(v[0].a[0]), "yes");
      igs_ed_begin(-1, -1); igs_ed_pen(2, 1); igs_ed_cmd("Z>0,0,1,0:", 10); igs_ed_show(); std::string a = std::to_string(igs::st().px[0]) + " " + std::to_string(igs::st().px[2]); igs_ed_again(); igs_ed_cmd("Z>2,0,2,0:", 10); igs_ed_show(); check("igs edit: a look at it", a + " " + std::to_string(igs::st().px[0]) + " " + std::to_string(igs::st().px[2]), "15 0 0 15");
      // what is there
      load("G#C>1,2:L>1,1,5,1:D>5,4:C>2,4:Z>8,0,9,1:G>0,3,0,0,1,1,7,7:\r\n"); std::string b; for (int k = 0; k < 6; k++) b += std::to_string(igs_ob(2, k)) + " "; check("igs object: a line and its D's", b, "1 3 1 1 5 4 ");
      igs_ob_move(1, 3, 2, 1); check("igs object moved", got(igs_ed_done()), "G#C>1,2:L>3,2,7,2:D>7,5:C>2,4:Z>8,0,9,1:G>0,3,0,0,1,1,7,7:/"); igs_ob_move(5, 6, 2, 1); check("igs a copy moved: where it goes", got(igs_ed_done()), "G#C>1,2:L>1,1,5,1:D>5,4:C>2,4:Z>8,0,9,1:G>0,3,0,0,1,1,9,8:/");
      igs_ob_pen(4, 5, 6); check("igs object in another color", got(igs_ed_done()), "G#C>1,2:L>1,1,5,1:D>5,4:C>2,4:C>2,6:Z>8,0,9,1:G>0,3,0,0,1,1,7,7:/");
      igs_ob_cut(4, 5, 0); check("igs object gone", got(igs_ed_done()), "G#C>1,2:L>1,1,5,1:D>5,4:C>2,4:G>0,3,0,0,1,1,7,7:/"); igs_ob_cut(5, 6, 0); check("igs the last one gone", got(igs_ed_done()), "G#C>1,2:L>1,1,5,1:D>5,4:C>2,4:Z>8,0,9,1:/");
      load("G#C>2,2:Z>0,0,3,3:C>2,4:Z>2,2,5,5:C>2,6:Z>4,4,7,7:\r\n"); std::string p0 = std::to_string(igs_ob_order(1, 2, 6)); load("G#C>2,2:Z>0,0,3,3:C>2,4:Z>2,2,5,5:C>2,6:Z>4,4,7,7:\r\n"); igs_ob_order(1, 2, 4); std::string q = got((int)igs::ed().src.size()); int at = igs_ed_at();
      load(igs::ed().src); igs_still(); check("igs object later", q + " " + std::to_string(at) + " " + std::to_string(igs::st().px[2 * 320 + 2]) + " " + std::to_string(igs::st().px[5 * 320 + 5]), "G#C>2,2:C>2,4:Z>2,2,5,5:C>2,2:Z>0,0,3,3:C>2,6:Z>4,4,7,7:/ 5 1 3");
      load("G#C>2,2:Z>0,0,3,3:C>2,4:Z>2,2,5,5:C>2,6:Z>4,4,7,7:\r\n"); igs_ob_order(5, 6, 1); q = got((int)igs::ed().src.size()); at = igs_ed_at(); load(igs::ed().src); igs_still(); check("igs object earlier", q + " " + std::to_string(at) + " " + std::to_string(igs::st().px[5 * 320 + 5]), "G#C>2,2:C>2,6:Z>4,4,7,7:C>2,2:Z>0,0,3,3:C>2,4:Z>2,2,5,5:C>2,6:/ 4 4");
      // loops
      load("G#C>2,2:Z>0,0,1,1:\r\n"); std::string l = std::to_string(igs_ob_loop(1, 2, 4, 3, 0, 20)); check("igs loop across", l + " " + got(igs_ed_done()), "1 G#C>2,2:Z>0,0,1,1:/G#&>3,9,3,20,Z,4,+0,0,+1,1:/"); load(igs::ed().src); igs_still(); std::string m; for (int x = 0; x < 12; x++) m += igs::st().px[x] ? '#' : '.'; check("igs loop across, drawn", m, "##.##.##.##.");
      load("G#Z>0,9,1,9:P>5,9:\r\n"); l = std::to_string(igs_ob_loop(0, 2, 3, 2, -2, 0)); check("igs loop of two, up and right", l + " " + got(igs_ed_done()), "1 G#Z>0,9,1,9:P>5,9:/G#&>2,4,2,0,>ZP@,8,0,+0,!9,+1,!9,1,+5,!9:/"); load(igs::ed().src); igs_still(); check("igs loop of two, drawn", std::to_string(igs::st().px[5 * 320 + 4] > 0) + std::to_string(igs::st().px[5 * 320 + 9] > 0) + std::to_string(igs::st().px[7 * 320 + 7] > 0) + std::to_string(igs::st().px[7 * 320 + 5] > 0), "1110");
      for (int k = 0; k < 6; k++) { // a box goes over a striped picture: every step the picture and the box, nothing else
          const int to[6][2] = {{200, 50}, {3, 50}, {100, 120}, {160, 110}, {61, 33}, {140, 50}}; load("G#I>0:s>0:\r\nG#&>0,319,7,0,L,4,x,0,x,199:\r\nG#C>2,0:Z>100,50,139,69:C>2,3:Z>110,55,129,64:\r\n"); igs_still(); std::vector<unsigned char> had = igs::st().px, clean = had; bool stays = k == 5; for (int y = 50; y < 70 && !stays; y++) for (int x = 100; x < 140; x++) clean[y * 320 + x] = 0;
          igs_ed_begin(-1, -1); int n = igs_ed_along(100, 50, 139, 69, to[k][0], to[k][1], 7, 10, stays); igs_ed_done(); load(igs::ed().src); igs::rewind(0); int seen = 0, bx = 100, by = 50;
          auto right = [&](int px, int py) { const std::vector<unsigned char> &v = igs::st().px; for (int y = 0; y < 200; y++) for (int x = 0; x < 320; x++) { bool in = x >= px && y >= py && x < px + 40 && y < py + 20; if (v[y * 320 + x] != (in ? had[(y - py + 50) * 320 + x - px + 100] : clean[y * 320 + x])) return false; } return true; };
          int wrong = 0; while (!igs::ru().over) { double d = igs::unit(); if (d > 0.02) { seen++; bool ok = false; for (int y = std::min(by, to[k][1]) - 1; y <= std::max(by, to[k][1]) + 1 && !ok; y++) for (int x = std::min(bx, to[k][0]) - 1; x <= std::max(bx, to[k][0]) + 1 && !ok; x++) if (x >= 0 && y >= 0 && igs::st().px[(y + 5) * 320 + x + 10] == had[55 * 320 + 110] && right(x, y)) ok = true; wrong += !ok; } }
          check(("igs box along " + std::to_string(k)).c_str(), std::to_string(seen == n) + std::to_string(wrong) + std::to_string(right(to[k][0], to[k][1])), "101"); if (k < 2) check("igs box along: a loop", std::to_string(igs::ed().src.find("&>0,") != std::string::npos), "1"); }
      { load("G#I>0:s>0:\r\nG#&>0,319,7,0,L,4,x,0,x,199:\r\nG#C>2,0:Z>100,50,139,69:C>2,3:Z>110,55,129,64:\r\n"); igs_still(); std::vector<unsigned char> had = igs::st().px, clean = had; for (int y = 50; y < 70; y++) for (int x = 100; x < 140; x++) clean[y * 320 + x] = 0;
          igs_ed_begin(-1, -1); igs_ed_along(100, 50, 139, 69, 200, 50, 8, 0, 0); igs_ed_done(); load(igs::ed().src); igs_ed_begin(-1, -1); igs_ed_along(200, 50, 239, 69, 200, 100, 8, 0, 0); igs_ed_done(); load(igs::ed().src); igs_still(); bool ok = true;
          for (int y = 0; y < 200; y++) for (int x = 0; x < 320; x++) { bool in = x >= 200 && x < 240 && y >= 100 && y < 120; ok &= igs::st().px[y * 320 + x] == (in ? had[(y - 50) * 320 + x - 100] : clean[y * 320 + x]); } check("igs box along, then down: no hole at the corner", ok ? "yes" : "no", "yes"); }
      load("G#Z>1,1,2,2:\r\nG#X>4,0,10,20,30,40,1,A:X>4,1,50,20,70,40,2,B::X>4,0,5,6,7,8,1,C:\r\n"); { int n = igs_zones(-1); std::string o = std::to_string(n); for (int i = 0; i < n; i++) { o += "|" + std::to_string(igs_zone(i, 0)) + " " + std::to_string(igs_zone(i, 1)) + " " + std::to_string(igs_zone(i, 5)); igs_zone(i, 6); o += " " + igs::said(); } o += " " + std::to_string(igs_zone_free()); check("igs zones", o + " " + std::to_string(igs_zones(2)), "2|1 50 2 B:|0 5 3 C 2 1"); }
      { int n = igs_ob_move(2, 3, 5, -4); check("igs zone moved", std::to_string(n) + " " + got(igs_ed_done()), "4 G#Z>1,1,2,2:/G#X>4,0,10,20,30,40,1,A:X>4,1,55,16,75,36,2,B::X>4,0,5,6,7,8,1,C:/"); }
      load("G#P>1,1:\r\n"); l = std::to_string(igs_ob_loop(0, 1, 3, 2, 1, 100)); check("igs two steps that differ: no loop", l + " " + got(igs_ed_done()), "2 G#P>1,1:/G#P>3,2:q>30:P>5,3:q>30:/");
      load("G#C>2,2:Z>0,0,3,3:C>2,4:Z>8,8,9,9:\r\n"); igs_ob_move(1, 2, 2, 1); igs_ed_done(); igs_ed_look(-1); std::string lk = std::to_string(igs::st().px[0]) + " " + std::to_string(igs::st().px[4 * 320 + 5]); check("igs a look at the new file", lk + " " + std::to_string(igs_ob_next(0, 1)) + " " + std::to_string(igs_ob_next(3, -1)) + " " + std::to_string(igs_who_by(9, 9, 3)) + " " + std::to_string(igs_who(9, 9)), "0 1 1 1 -1 3");
      load(""); igs_ed_begin(-1, -1); igs_ed_pt(-4, 2); igs_ed_pt(4, 2); igs_ed_pt(4, -4); igs_ed_pt(8, 0); igs_ed_poly(0, 0); igs_ed_pt(-4, 1); igs_ed_pt(4, 1); igs_ed_pt(4, 5); igs_ed_pt(-4, 5); igs_ed_poly(1, 0); check("igs edit: nothing below 0", got(igs_ed_done()), "G#z>3,0,2,4,2,4,0:L>8,0,8,0:f>4,0,1,4,1,4,5,0,5:/");
      load("G#P>1,1:\r\nG#&>2,4,2,0,P,2,+1,1:\r\n"); igs_ob_move(1, 2, 3, 1); check("igs a loop moved", got(igs_ed_done()), "G#P>1,1:/G#&>2,4,2,0,P,2,+4,2:/"); }
    { const char *t = "G#C>1,4:L>0,0,9,9:n>4,0,12,60,30,1:t>2:P>3,4:"; igs_load(t, (int)strlen(t), 0); std::string o; for (int i = 0; i < 5; i++) { std::string w(igs_words(i), ' '); igs_text(&w[0]); o += w + ";"; }
      check("igs in words", o, "COLOR 4 FOR LINES;LINE 0,0 TO 9,9;NOTE C4 - JACKHAMMER, VOICE 1, 30 / 200 S;WAIT 2 S;POINT 3,4;"); igs_play_begin(0, 0); igs_play_items(2); int a = igs_at(), b = igs::st().px[0]; double c = igs_clock(); igs_play_items(5);
      check("igs step by step", std::to_string(a) + std::to_string(b) + std::to_string(c > 0) + std::to_string(igs_at()) + std::to_string(igs_clock() > 2), "24051"); check("igs has sound, time", std::to_string(igs_has()), "3"); }
    { // IGS: the sound
        auto run = [](const char *t) { igs_load(t, (int)strlen(t), 0); return igs_track(0, 0, 48000); };
        auto crossings = [](size_t from, size_t to) { const std::vector<float> &k = igs::track(); int n = 0; for (size_t i = from + 1; i < to && i < k.size(); i++) n += k[i - 1] < 0 && k[i] >= 0; return n; };
        int n = run("G#n>1,0,15,69,200,2:"); int hz = crossings(4800, 43200);
        check("igs note: A is 440 Hz", hz > 345 && hz < 359 ? "yes" : std::to_string(hz), "yes");
        check("igs note: cut after its second", n > 47000 && n <= 48100 ? "yes" : std::to_string(n), "yes");
        check("igs no sound, no track", std::to_string(run("G#Z>0,0,1,0:t>2:")) + std::to_string(run("G#n>1,0,15,0,200,2:")), "00");
        int all = 0; for (int i = 0; i < 20; i++) { std::string t = "G#b>" + std::to_string(i) + ":"; int len = run(t.c_str()); float top = 0; for (float x : igs::track()) top = std::max(top, fabsf(x)); all += len > 20000 && len < 48000 * 13 && top > .1f && top <= 1; }
        check("igs all twenty effects sound and end", std::to_string(all), "20");
        std::string tuned; for (int note : {36, 48, 60, 69, 76, 84, 96}) { std::string t = "G#n>12,0,15," + std::to_string(note) + ",200,2:"; run(t.c_str()); int c = crossings(4800, 43200); double want = 440 * pow(2, (note - 69) / 12.) * .8; if (fabs(c - want) > want * .02 + 1) tuned += std::to_string(note) + ": " + std::to_string(c) + " not " + std::to_string(want) + " "; } check("igs notes of five octaves in tune", tuned, "");
        { run("G#n>1,0,15,60,0,0:n>1,1,15,64,0,0:n>1,2,15,67,200,3:t>2:"); float top = 0; for (float x : igs::track()) top = std::max(top, fabsf(x)); check("igs three voices fit", top > .6f && top <= 1 ? "yes" : std::to_string(top), "yes"); }
        { double at[3]; int q = 0; run("G#n>1,0,15,60,40,2:q>59:n>1,0,15,72,40,2:q>59:n>1,0,15,67,40,2:"); const std::vector<float> &k = igs::track(); for (size_t i = 0, rest = 9999; i < k.size(); i++) { if (fabsf(k[i]) > .1f) { if (rest > 4000 && q < 3) at[q++] = i / 48000.0; rest = 0; } else rest++; } check("igs notes begin in time", q == 3 && at[0] < .02 && fabs(at[1] - 1.2) < .03 && fabs(at[2] - 2.4) < .05 ? "yes" : std::to_string(q) + " " + std::to_string(at[1]), "yes"); }
        int a = run("G#b>12:t>5:"), b = run("G#b>12:q>6:b>21:t>5:"); check("igs b 21 stops all", a > 48000 && b < 12000 ? "yes" : std::to_string(a) + " " + std::to_string(b), "yes");
    }
    check("igs resolution", std::to_string((igsi("G#L>0,0,600,100:"), igs_res())) + std::to_string((igsi("G#L>0,0,300,100:"), igs_res())) + std::to_string((igsi("G#R>1,2:"), igs_res())), "101");
    { const char *t = "G#Z>0,0,1,0:t>2:Z>3,0,4,0:"; igs_load(t, (int)strlen(t), 0); igs_play_begin(0, 0); int a = igs_play_to(1), b = igs::st().px[3]; int c = igs_play_to(1.5), d = igs_play_to(2.1);
      check("igs the clock", std::to_string(a) + std::to_string(b) + std::to_string(c) + std::to_string(d) + std::to_string(igs::st().px[3]), "100315"); igs_play_begin(0, 1200); igs_play_to(.05); a = igs::st().px[0]; igs_play_to(.11); check("igs comes in at the modem's speed", std::to_string(a) + std::to_string(igs::st().px[0]), "015"); }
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
    begin(6, 6, 0); vg_flat(-1); path("M0 0L6 0L6 6L0 6ZM3 3L3 0M3 3L6 3M3 3L3 6M3 3L0 3"); vg_fill(0, 1); end(); check("spokes do not cut the fill", map(), "######/######/######/######/######/######");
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
    { // a brush along the line: red, green, blue in a row (3 x 1); a red 2 x 2 one; an arrow head
      uint32_t t[3] = {0xFFFF0000u, 0xFF00FF00u, 0xFF0000FFu}, r[4] = {t[0], t[0], t[0], t[0]}; char b[96];
      auto lay = [&](uint32_t *px, int w, int h, const char *d, double turn, double k, double gap, int face, int side = 0) {
          double a = turn * M_PI / 180; vg_tile((char *)px, w, h, 255); path(d); vg_side(side, 0); return (int)vg_along(cos(a) * k, sin(a) * k, -sin(a) * k, cos(a) * k, gap, face, 1); };
      begin(14, 4, 0); int n = lay(r, 2, 2, "M2 2L12 2", 0, 1, 0, 0); end(); check("along: one on each end, side by side", std::to_string(n) + " " + map(), "6 ............../.############./.############./..............");
      begin(14, 4, 0); n = lay(r, 2, 2, "M2 2L12 2", 0, 1, 3, 0); end(); check("along: a gap", std::to_string(n) + " " + map(), "3 ............../.##...##...##./.##...##...##./..............");
      begin(5, 11, 0); n = lay(t, 3, 1, "M2.5 1.5L2.5 7.5", 0, 1, 0, 0); end(); snprintf(b, sizeof b, "%d %s %s %s", n, hex(2, 0).c_str(), hex(2, 1).c_str(), hex(2, 2).c_str()); check("along: turned with the line", b, "3 FFFF0000 FF00FF00 FF0000FF");
      begin(5, 11, 0); n = lay(t, 3, 1, "M2.5 1.5L2.5 7.5", 0, 1, 0, 1); end(); snprintf(b, sizeof b, "%d %s %s %s", n, hex(1, 1).c_str(), hex(2, 1).c_str(), hex(3, 1).c_str()); check("along: upright, as close as it is high", b, "7 FFFF0000 FF00FF00 FF0000FF");
      begin(20, 20, 0); n = lay(r, 2, 2, "M4 4L16 4L16 16L4 16Z", 0, 1, 1, 1); end(); check("along: a box, one on every corner", std::to_string(n) + hex(3, 3) + hex(16, 3) + hex(16, 16) + hex(3, 16), "16FFFF0000FFFF0000FFFF0000FFFF0000");
      begin(20, 20, 0); n = lay(r, 2, 2, "M4 4L16 4L16 16L4 16Z", 0, 1, 0, 1, 1); end(); int in = 0; for (int y = 4; y < 16; y++) for (int x = 4; x < 16; x++) in += pic[y * 20 + x] >> 24 ? 1 : 0; check("along: outside", std::to_string(in) + hex(10, 3), "0FFFF0000");
      begin(20, 20, 0); n = lay(r, 2, 2, "M4 16L16 16L16 4L4 4Z", 0, 1, 0, 1, 2); end(); int o = 0; for (int y = 0; y < 20; y++) for (int x = 0; x < 20; x++) o += (x < 4 || y < 4 || x > 15 || y > 15) && pic[y * 20 + x] >> 24; check("along: inside, the other way round", std::to_string(o) + hex(10, 4), "0FFFF0000");
      const char *ring = "M36 20C36 28.8366 28.8366 36 20 36C11.1634 36 4 28.8366 4 20C4 11.1634 11.1634 4 20 4C28.8366 4 36 11.1634 36 20Z";
      auto odd = [&]() { int q = 0; for (uint32_t v : pic) q += v && v != t[0] && v != t[1] && v != t[2]; return q; };
      begin(40, 40, 0); n = lay(t, 3, 1, ring, 0, 2, 0, 0); end(); check("along: a ring, hard: the brush's own colours", std::to_string(n) + " " + std::to_string(odd()), "17 0");
      begin(40, 40, 1); lay(t, 3, 1, ring, 0, 2, 0, 0); end(); check("along: smooth", odd() > 20 ? "ok" : "hard", "ok");
      begin(14, 4, 1); lay(r, 2, 2, "M2.4 2L12.4 2", 0, 1, 0, 0); end(); check("along: smooth, but level: whole pixels", std::to_string(odd()), "0");
      begin(8, 8, 1); vg_tile((char *)r, 2, 2, 255); lay(r, 2, 2, "M4 4L4 4", 0, 1, 0, 0); lay(r, 2, 2, "", 0, 1, 0, 0); lay(r, 2, 2, "M1 1L7 7", 0, 0, 0, 0); lay(r, 2, 2, "M-9e8 1L9e8 7", 0, 1, -50, 1); end(); check("along: odd input", "alive", "alive");
      uint32_t c[4] = {0xFFFF0000u, 0xFF0000FFu, 0xFF0000FFu, 0xFFFF0000u}; auto mixed = [&]() { int q = 0; for (uint32_t v : pic) q += v && v != c[0] && v != c[1]; return q; };
      for (int aa = 0; aa < 2; aa++) { begin(16, 16, aa); vg_tile((char *)c, 2, 2, 255); vg_grad_m(0, .7071, -.7071, .7071, .7071, 0, 0); vg_soft(); path("M0 0L16 0L16 16L0 16Z"); vg_fill(0, 1); end(); check(aa ? "a turned brush in tiles: smooth" : "a turned brush in tiles: hard", mixed() > 50 ? "mixed" : std::to_string(mixed()), aa ? "mixed" : "0"); }
      begin(16, 16, 1); vg_tile((char *)c, 2, 2, 255); vg_grad_m(0, .5, 0, 0, .5, -.5, 0); vg_soft(); path("M0 0L16 0L16 16L0 16Z"); vg_fill(0, 1); end(); check("a brush in tiles twice as big: its own pixels", std::to_string(mixed()), "0"); }
    begin(8, 8, 0); vg_flat(-1); path("M2 2L6 2L6 6L2 6Z"); vg_side(1, 0); line(1, 0, 0, ""); end(); check("stroke outside", map(), "......../.######./.#....#./.#....#./.#....#./.#....#./.######./........");
    begin(8, 8, 0); vg_flat(-1); path("M2 2L6 2L6 6L2 6Z"); vg_side(2, 0); line(1, 0, 0, ""); end(); check("stroke inside", map(), "......../......../..####../..#..#../..#..#../..####../......../........");
    begin(8, 8, 1); vg_flat(-1); path("M2 2L6 2L6 6L2 6Z"); vg_side(2, 0); line(1, 0, 0, ""); line(1, 0, 0, ""); end(); check("aa: inside, then on it again", hex(2, 2) + hex(1, 3).substr(0, 2) + hex(3, 3), "FFFFFFFF8000000000");
    { // on the pixels' middles (SNAP TO PIXELS): as wide on every side
      auto al = [&](const char *d, int side, double w, int join) { begin(11, 11, 0); vg_flat(-1); path(d); vg_side(side, 0); line(w, 0, join, ""); end(); return map(); };
      const char *R = "M3.5 3.5L7.5 3.5L7.5 7.5L3.5 7.5Z";
      const char *O1 = ".........../.........../..#######../..#.....#../..#.....#../..#.....#../..#.....#../..#.....#../..#######../.........../...........";
      check("snapped: 1 outside", al(R, 1, 1, 0), O1); check("snapped: half a pixel outside", al(R, 1, .5, 0), O1);
      check("snapped: 1 inside", al(R, 2, 1, 0), ".........../.........../.........../...#####.../...#...#.../...#...#.../...#...#.../...#####.../.........../.........../...........");
      check("snapped: 2 outside", al(R, 1, 2, 0), ".........../.#########./.#########./.##.....##./.##.....##./.##.....##./.##.....##./.##.....##./.#########./.#########./...........");
      check("snapped: 2 inside", al(R, 2, 2, 0), ".........../.........../.........../...#####.../...#####.../...##.##.../...#####.../...#####.../.........../.........../...........");
      check("snapped: a diamond, no corner pixels", al("M5.5 2.5L8.5 5.5L5.5 8.5L2.5 5.5Z", 2, 1, 0), ".........../.........../.....#...../....#.#..../...#...#.../..#.....#../...#...#.../....#.#..../.....#...../.........../...........");
      check("snapped: a node in a side", al("M3.5 3.5L5.5 3.5L7.5 3.5L7.5 7.5L3.5 7.5L3.5 5.5Z", 1, 1, 0), O1); }
    begin(9, 9, 0); vg_flat(-1); path("M1 1L8 1L8 8L1 8ZM3 3L6 3L6 6L3 6Z"); vg_side(2, 1); line(1, 0, 0, ""); end(); check("inside a ring with a hole", map(), "........./.#######./.#######./.##...##./.##...##./.##...##./.#######./.#######./.........");
    uint32_t fade[2] = {0xFFFFFFFFu, 0x00FFFFFFu};
    begin(4, 1, 0); vg_grad(1, 1, 0, 0, 0, 4, 0, 0, 0); vg_grad_m(1, 1, 0, 0, 1, 0, 0); vg_grad_lut(1, (char *)fade, 2); vg_flat(0xFF00FF00); path("M0 0L4 0L4 1L0 1Z"); vg_fill(0, 1); vg_nomask(); end();
    check("transparency", hex(0, 0) + hex(3, 0), "FF00FF0000000000");
    { // rip_edit.h: a recording's things, picked and changed where they are
        auto rd = [](const std::string &t) { return (int)rip_ed_read(t.data(), (int32_t)t.size(), 640, 350); };
        auto str = [](int i, int w) { std::string o(rip_ed_str_len(i, w), 0); if (o.size()) rip_ed_str(i, w, &o[0]); return o; };
        auto out = [](int n) { std::string o(std::max(n, 0), 0); if (n > 0) rip_ed_out(&o[0]); return o; };
        auto box = [](int i) { std::string o; for (int k = 1; k < 5; k++) o += (k > 1 ? " " : "") + std::to_string(rip_ed_n(i, k)); return o; };
        auto all = [&](const std::string &t) { std::string o; int n = rd(t); for (int i = 0; i < n; i++) o += (i ? ", " : "") + str(i, 9) + " " + box(i); return o; };
        auto val = [](int i, int w, const char *v) { return rip_ed_set(i, w, v, (int32_t)strlen(v)); };
        auto mv = [](int i, int x, int y) { rip_ed_pick(i, 1, x, y); return rip_ed_do(0); };
        { static char g[2048]; memset(g, 255, sizeof g); rip_font(g); }
        const std::string M = "|1M000A0A14141000000A^M"; std::string t = "|c04|L0A0A2S2S" + M + "|@0505HI\\|";
        check("rip edit: the things", all(t), "LINE 10 10 100 100, REGION 10 10 40 40, TEXT 5 5 28 12"); check("rip edit: what they say", str(1, 0) + " " + str(2, 6) + " " + std::to_string(rip_ed_n(1, 6)), "A^M HI| 1");
        check("rip edit: a region, not the line below", std::to_string(rip_ed_at(20, 20, -1)) + std::to_string(rip_ed_at(20, 20, 1)) + std::to_string(rip_ed_at(20, 20, 0)) + std::to_string(rip_ed_at(90, 91, -1)) + std::to_string(rip_ed_at(300, 9, -1)), "1010-1");
        check("rip edit: sends", out(val(1, 0, "Q|!")), "|c04|L0A0A2S2S|1M000A0A1414" "1000000Q\\|\\!|@0505HI\\|");
        check("rip edit: moved, no byte more", out(mv(1, 5, -3)), "|c04|L0A0A2S2S|1M000F0719111000000A^M|@0505HI\\|");
        rd(t); check("rip edit: not over the edge", out(mv(1, -50, 999)), "|c04|L0A0A2S2S|1M00008V0U9P1000000A^M|@0505HI\\|");
        rd(t); check("rip edit: its box", out(rip_ed_box(1, 30, 31, 90, 95)), "|c04|L0A0A2S2S|1M000U0V2I2N1000000A^M|@0505HI\\|");
        rd(t); rip_ed_pick(1, 1, 0, 0); check("rip edit: deleted", out(rip_ed_do(1)), "|c04|L0A0A2S2S|@0505HI\\|");
        rd(t); check("rip edit: a text", out(val(2, 6, "NO")), "|c04|L0A0A2S2S" + M + "|@0505NO");
        rd(t); rip_ed_pick(0, 1, 8, 8); check("rip edit: a copy at the end, its state with it", out(rip_ed_do(2)), t + "|L0I0I3030"); rd("|c04|L0A0A2S2S|c02|X0101"); rip_ed_pick(0, 1, 1, 0); check("rip edit: a copy's colour", out(rip_ed_do(2)), "|c04|L0A0A2S2S|c02|X0101|c04|L0B0A2T2S");
        check("rip edit: one stroke, one thing", all("|L0A0A1414|L14140A14|S0102|B14141E1E|c0E|R14141E1E|X0101|X0202|c01|X0303"), "LINES 10 10 40 40, BAR 40 40 50 50, DOTS 1 1 2 2, DOT 3 3 3 3");
        check("rip edit: a flood goes with what is around it", all("|c0F|R0A0A1414|S0102|F0F0F0F"), "BOX 10 10 40 40"); check("rip edit: moved, it keeps in", out(mv(0, 5, 5)) + std::to_string(rip_ed_leaks()), "|c0F|R0F0F1919|S0102|F0K0K0F0");
        rd("|c0F|R0A0A1414|R0C0C1G1G|S0102|F0F0F0F"); check("rip edit: a flood that gets out", (mv(0, 200, 0), std::to_string(rip_ed_leaks())), "0"); rd("|c0F|L0A0A0A1414|L000A140A|L000F140F|S0102|F05000F|X5050");
        rd("|c0F|L0A000A9P|S0102|F05050F"); check("rip edit: ... says so", (mv(0, 0, 40), std::to_string(rip_ed_leaks())), "1");
        check("rip edit: a clear leaves nothing before it", all("|L0A0A1414|1M0000001414000000|*|X0101"), "DOT 1 1 1 1"); check("rip edit: |1K, regions", all("|1M0000001414000000A|1K|X0101"), "DOT 1 1 1 1");
        check("rip edit: text at the cursor", all("|m0505|TAB|TC"), "TEXT 5 5 20 12, TEXT 21 5 28 12"); check("rip edit: ... the next one stays", out(mv(0, 1, 1)), "|m0505|@0606AB|@0L05C");
        std::string st = "|1B0000020" "1DU020F000F080100000F01000000", b = st + "|1U0C0C28160000<>GO<>G^M|1U0C1U282G0000<>NO<>N";
        check("rip edit: buttons", all(b), "BUTTON 10 10 82 44, BUTTON 10 64 82 90"); check("rip edit: ... what they are", str(0, 1) + " " + str(0, 0) + " " + std::to_string(rip_ed_n(0, 5)) + std::to_string(rip_ed_n(0, 6)) + std::to_string(rip_ed_n(0, 7)), "GO G^M 010");
        check("rip edit: a label", out(val(0, 1, "MAIL<>")), st + "|1U0C0C28160000<>MAIL<>G^M|1U0C1U282G0000<>NO<>N");
        { std::string o = out(val(0, 3, "4")); std::string a = all(o); check("rip edit: a look of its own, the same place", a + " " + std::to_string(rip_ed_n(0, 5)) + std::to_string(rip_ed_n(1, 5)), "BUTTON 10 10 82 44, BUTTON 10 64 82 90 40");
          check("rip edit: ... and back is what it was", out(val(0, 3, "0")), b); }
        rd(b); { std::string o = out(val(1, 8, "n")); rd(o); check("rip edit: its key", std::to_string(rip_ed_n(1, 8)) + " " + std::to_string(rip_ed_n(0, 8)) + " " + std::to_string(rip_ed_n(1, 5)), "78 0 0"); }
        rd(b); { std::string o = out(rip_ed_box(0, 20, 20, 60, 50)); check("rip edit: a button's box", all(o), "BUTTON 20 20 60 50, BUTTON 10 64 82 90"); }
        rd(b); rip_ed_pick(0, 1, 0, 0); rip_ed_pick(1, 1, 0, 0); check("rip edit: together, as far as both can", std::to_string(rip_ed_fit(-40, 400, 0)) + " " + std::to_string(rip_ed_fit(-40, 400, 1)), "-10 259");
    }
    { // rip_words.h: each command in words, what it drew, which one drew a pixel last
        const char *t = "!|c04|S0104|B050514141|c0E|L0A0A2S2S"; std::string o(rip_tell(t, (int32_t)strlen(t), 640, 350), 0); rip_told(&o[0]);
        check("rip words: a colour", o.substr(0, o.find('\n')), "|c04\t-1 -1 -1 -1\tCOLOR 4 RED");
        check("rip words: a line, its box", o.substr(o.rfind("|L")), "|L0A0A2S2S\t10 10 100 100\tLINE 10, 10 TO 100, 100\n");
        check("rip words: who drew it last", std::to_string(rip_who(20, 20)) + " " + std::to_string(rip_who(30, 10)) + " " + std::to_string(rip_who(300, 300)), "4 2 -1");
    }
    check("rip: a line", rip("!|c04|L01010601"), "......../.444444./......../......../........");
    check("rip: a bar", rip("!|S0102|B01010302"), "......../.222..../.222..../......../........");
    check("rip: a filled polygon keeps its outline", rip("!|S0102|c0F|p040000040004040004"), "FFFFF.../F222F.../F222F.../F222F.../FFFFF...");
    check("rip: a line goes on after a backslash", rip("!|c04|L01\\\r\n010601\r\n"), "......../.444444./......../......../........");
    check("rip: a pattern", rip("!|s4Q004Q004Q004Q0002|B00000704").find('2') != std::string::npos ? "ok" : "none", "ok");
    check("rip: none in it", rip_run("hello", 5, 640, 350) ? "some" : "none", "none");
    { const char *f = "!|*|c04|L0101\\\r\n0601\r\n!|@0505a\\|b|#|#\r\n"; int n = rip_strip(f, (int32_t)strlen(f)); // the recording of a layer
      check("rip: the commands without their lines", text(5), "|*|c04|L01010601|@0505a\\|b"); check("rip: and how many", std::to_string(n), "4"); }
    { rip_run("!|*|S0104|B00000A0A", 19, 640, 350); // a pattern fill's mixed colour, out again (EGA 5 = AA00AA, half of it over black)
      auto near_ = [](uint32_t c, int m) { int v = rip_near(c, m); return std::to_string(v / 64) + " " + std::to_string(v % 64); };
      check("rip: a mixed colour as its pattern", near_(0xFF550055u, 2), "5 16"); check("rip: ... not for a line", near_(0xFF550055u, 0).substr(2), "32");
      check("rip: what is no mix stays plain", near_(0xFF123457u, 2).substr(2), "32");
      check("rip: the EGA colour of a mix", std::to_string(rip_unmix(0xFF550055u, 0)) + " " + std::to_string(rip_unmix(0xFF123457u, 0)), "5 -1"); }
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
    { // the compiler: whatever a script draws comes back pixel for pixel, and shorter than its pixels
      auto comp = [&](const char *name, const std::string &src, size_t most) {
          std::string t = "!" + src; rip_run(t.c_str(), (int32_t)t.size(), 640, 350); std::vector<uint32_t> p(640 * 350); rip_image((uintptr_t)&p[0], 0);
          int n = rip_compile((uintptr_t)&p[0], 640, 350); std::string c = text(6), f = "!|*" + c + "\r\n";
          int bad = rip_compile_wrong(f.c_str(), (int32_t)f.size(), 640, 350); if (getenv("RIPC")) printf("  %s: %d bytes %s\n", name, n, c.substr(0, 300).c_str());
          check(name, bad ? std::to_string(bad) + " wrong" : (size_t)n > most ? "long: " + std::to_string(n) : "ok", "ok"); };
      comp("compile: nothing", "|c04", 0); comp("compile: a bar", "|S0104|B0A0A5050", 16); comp("compile: a line", "|c02|L0A0A8055", 14);
      comp("compile: a ring", "|c03|C5A5A20", 12); comp("compile: a disc", "|S0105|c05|o5A5A2015", 24);
      comp("compile: a pattern", "|S0906|B0A0A5050", 40); comp("compile: a pattern of its own", "|s3C42819981423C0004|B0A0ACACA", 60); { static char g[2048]; memset(g, 0, sizeof g); for (int i = 33 * 8; i < 127 * 8; i++) g[i] = (char)(i * 37 % 251); rip_font(g); }
      comp("compile: text", "|c0E|@1414HELLO \\| BBS", 60); comp("compile: a flood", "|c0F|P050A0A5A1A8A6A3A8A1A5A|S0102|F40300F", 160);
      comp("compile: things over things", "|S0101|BA0A0HH8P|c0E|S0104|p033DDB0505035A|c0A|C9A5A1P|S0203|B50507070|c0F|L00008050|=00000003|LA0203040", 1800); }
    { // Unicode cells
      check("unicode: pages", std::to_string(uc_load("ASSETS/FONTS/UNIFONT/unifont-pages.bin")), "31");
      auto U = [](int c) { char b[12]; snprintf(b, sizeof b, "%X", (unsigned)c); return std::string(b); };
      auto M = [&](int bits, int w, int h) { int c = uc::from(uc::widen(bits, w, h)); return c < 256 ? std::to_string(c) : U(uc_cp(c)); };
      std::string e; int miss = 0; for (int b = 0; b < 256; b++) { if (uc::from(uc::widen(b, 2, 4)) < 0) miss++; if (b < 64 && uc::from(uc::widen(b, 2, 3)) < 0) miss++; }
      check("unicode: every octant and sextant", std::to_string(miss), "0");
      check("unicode: mosaics", M(1, 2, 2) + " " + M(9, 2, 2) + " " + M(1, 2, 3) + " " + M(62, 2, 3) + " " + M(4, 2, 4) + " " + M(9, 2, 4) + " " + M(254, 2, 4) + " " + M(21, 2, 3) + " " + M(3, 2, 4), "2598 259A 1FB00 1FB3B 1CD00 1CD04 1CDE5 221 1FB82");
      check("unicode: a code and back", U(uc_cp(uc_code(0x2603))) + " " + std::to_string(uc_code(0x4E00)) + " " + std::to_string(uc_has(uc_code(0x2603))) + std::to_string(uc_has(uc_code(0x378))), "2603 -1 10");
      { std::vector<uint32_t> px; for (int i = 0; i < 4000; i++) px.push_back(0xFF000000u | (i % 200) << 16 | (i / 20) << 8 | 40); auto was = px; int got = uc_reduce((intptr_t)px.data(), 4000, 240), worst = 0;
        for (int i = 0; i < 4000; i++) for (int k = 0; k < 24; k += 8) worst = std::max(worst, std::abs((int)(px[i] >> k & 255) - (int)(was[i] >> k & 255)));
        std::vector<uint32_t> few{0xFF010203u, 0xFF040506u}; check("unicode: 4000 colours as 240, none far off", std::to_string(got) + (worst <= 16 ? " near " : " far ") + std::to_string(uc_reduce((intptr_t)few.data(), 2, 240)) + (few[0] == 0xFF010203u ? " same" : " other"), "240 near 2 same"); }
      check("unicode: braille", U(uc_cp(uc::braille(1 | 128))) + " " + std::to_string(uc::dots(uc_code(0x28FF))), "2881 255");
      unsigned char c[4] = {32, 7, 0, 2}; int16_t I[8] = {4, 4, 4, 4, 4, 4, 4, 4};
      auto P = [&](int res, int m, int col) { for (auto &i : I) i = col; int r = uc_paint((char *)c, res, m, (char *)I); return std::to_string(r) + ":" + (uc::code(c) < 256 ? std::to_string(uc::code(c)) : U(uc_cp(uc::code(c)))) + "/" + std::to_string(c[1]) + "/" + (c[3] & 1 ? "-" : std::to_string(c[2])); };
      e = P(uc::OCT, 4, 4); e += " " + P(uc::OCT, 4, 4); e += " " + P(uc::OCT, 1, 4); e += " " + P(uc::OCT, 250, 2); e += " " + P(uc::OCT, 1, 200); e += " " + P(uc::OCT, 255, -1);
      check("unicode: painting octants", e, "1:1CD00/4/- 0:1CD00/4/- 1:2598/4/- 1:259F/2/4 1:1CEA8/200/2 1:32/7/0");
      e = P(uc::BRAIL, 1, 9); e += " " + P(uc::BRAIL, 128, 12); e += " " + P(uc::BRAIL, 1, -1); e += " " + P(uc::BRAIL, 255, -1);
      check("unicode: painting dots", e, "1:2801/9/- 1:2881/12/- 1:2880/12/- 1:32/7/0");
      check("unicode: mirrored", U(uc_cp(uc_flip(uc_code(0x259B), 0))) + " " + U(uc_cp(uc_flip(uc_code(0x259B), 1))) + " " + U(uc_cp(uc_flip(uc_code(0x259B), 2))) + " " + U(uc_cp(uc_flip(uc_code(0x1FB00), 0))) + " " + std::to_string(uc_flip(uc_code(0x1FB00), 2)) + " " + U(uc_cp(uc_flip(uc_code(0x2801), 1))), "259C 2599 259C 1FB01 -1 2840");
      check("unicode: nearest CP437", std::to_string(uc_classic(uc_code(0x2501))) + " " + std::to_string(uc_classic(uc_code(0x256D))) + " " + std::to_string(uc_classic(uc_code(0x1FB3B))) + " " + std::to_string(uc_classic(uc_code(0x2603))) + " " + std::to_string(uc_classic(uc_code(0x2580 + 0x19))), "196 218 178 63 178");
      std::vector<char> b(256 * 128); uc_bits(uc_code(0x1FB00) >> 8, 8, 16, b.data()); int n = 0; for (int i = 0; i < 128; i++) n += b[i]; check("unicode: a sextant is 4 x 6", std::to_string(n), "24");
      std::vector<uint32_t> px(16 * 16, 0); px[5 * 16 + 9] = 0xFFFF0000; px[6 * 16 + 9] = 0xFFFF0000;
      n = uc_hits(0, (intptr_t)px.data(), 16, 16, 0, 0, 8, 16, 2, 1, uc::OCT); check("unicode: a stroke's parts", std::to_string(n) + " " + std::to_string(uc_hit(0, 0)) + " " + std::to_string(uc_hit(0, 2)), "1 1 4");
      auto W = [](int cp) { int c = uc_code(cp); return std::to_string(uc_wide(c)) + std::to_string(uc_two(cp)); };
      check("unicode: two cells / two columns", W(0x2702) + " " + W(0x1F7E0) + " " + W(0x2192) + " " + W(0x259B) + " " + W(0x24B6) + " " + std::to_string(uc_wide(65)) + std::to_string(uc_two(0x4E00)) + std::to_string(uc_two(0x2502)), "10 11 00 00 10 010");
      std::vector<char> big(256 * 256); int cd = uc_code(0x24B6); uc_bits_wide(cd >> 8, 16, 16, big.data()); const char *g = big.data() + (cd & 255) * 256;
      n = 0; int lf = 0; for (int i = 0; i < 256; i++) { n += g[i]; lf += i % 16 < 8 && g[i]; }
      std::vector<char> nar(256 * 128); uc_bits(cd >> 8, 8, 16, nar.data()); int nn = 0; for (int i = 0; i < 128; i++) nn += nar[(cd & 255) * 128 + i];
      check("unicode: a circled A whole", n > 40 && lf * 3 > n && lf * 3 < n * 2 && nn < n ? "two halves" : std::to_string(n) + " " + std::to_string(lf) + " " + std::to_string(nn), "two halves");
    }
    { // teletext: codes to picture, picture to codes
      auto S = []() { std::string s(ttx_save(), 0); ttx_text(&s[0]); return s; };
      std::string was; auto solved = [&]() -> std::string & { was = std::to_string(ttx_solve()); return was; };
      auto codes = [&](int r, int from, int to) { std::string o; char b[4]; for (int c = from; c < to; c++) { snprintf(b, sizeof b, "%02X ", (unsigned)ttx_code(c, r)); o += b; } return o; };
      auto line = [](int r, const char *t, int fg, int bg) { for (int c = 0; t[c]; c++) if (t[c] != ' ') ttx_char(c, r, t[c], fg, bg); };
      ttx_load("", 0); check("teletext: empty", (solved(), was + codes(0, 0, 3)), "020 20 20 ");
      line(1, "  HELLO", 3, 0); check("teletext: a code before the text", (solved(), was + codes(1, 0, 8)), "020 03 48 45 4C 4C 4F 20 ");
      line(2, "HELLO", 7, 0); check("teletext: white needs none", (solved(), was + codes(2, 0, 3)), "048 45 4C ");
      line(3, "HELLO", 3, 0); check("teletext: no room for the code is a clash", ttx_solve() ? "clash" : "fits", "clash");
      ttx_accept(-1, 0); check("teletext: taken as it shows", std::to_string(ttx_solve()), "0");
      for (int c = 2; c < 40; c++) ttx_char(c, 4, c == 4 ? 'A' : 0, 7, 4); check("teletext: a background takes two codes, white text a third", (solved(), was + codes(4, 0, 5)), "020 04 1D 07 41 ");
      // red sixels, then green ones right beside them: the held mosaic hides the code
      ttx_load("", 0); std::vector<uint32_t> a(480 * 500), b; ttx_image((uintptr_t)&a[0], 0, 0, 0); b = a;
      for (int y = 0; y < 20; y++) for (int x = 24; x < 240; x++) b[y * 480 + x] = x < 120 ? 0xFFFF0000u : 0xFF00FF00u;
      check("teletext: a stroke as sixels", std::to_string(ttx_stroke((uintptr_t)&a[0], (uintptr_t)&b[0])), "108"); int e = ttx_solve();
      check("teletext: colours side by side, held", std::to_string(e), "0"); ttx_image((uintptr_t)&a[0], 0, 0, 0); check("teletext: and shown so", a == b ? "same" : "not", "same");
      std::string t = S(); ttx_load(t.data(), (int32_t)t.size()); check("teletext: saved and read", S() == t ? "same" : "not", "same");
      for (int c = 5; c < 9; c++) { ttx_char(c, 6, 'A' + c, 6, 0); ttx_attr(c, 6, 4, 1); } e = ttx_solve(); ttx_image((uintptr_t)&a[0], 0, 0, 0); ttx_image((uintptr_t)&b[0], 0, 0, 1);
      check("teletext: double height, two rows a unit", std::to_string(e) + (a == b ? " same" : " not"), "0 same");
      auto ex = [](int k, int sub, int many, int more) { std::string s(ttx_export(k, sub, many, more), 0); ttx_text(&s[0]); return s; };
      { ttx_load("", 0); line(1, "  HELLO <|>", 3, 0); line(24, "ROW 24", 7, 0); ttx_set(4); ttx_key("PN", "1A5", 1); ttx_key("FL", "101,2A0,300,400,8FF,100", 1); ttx_solve(); 
        std::string all = codes(1, 0, 40) + codes(24, 0, 40); auto trip = [&](const char *name, int k) { std::string f = ex(k, 0, 1, 0); ttx_load("", 0); int n = ttx_import(f.data(), (int32_t)f.size(), 0); std::string o = std::to_string(n) + (codes(1, 0, 40) + codes(24, 0, 40) == all ? " same" : " other") + (k < 4 ? " set " + std::to_string(ttx_set(-1)) : ""); if (k == 2 || k == 3) { std::string m(ttx_key("PN", "", 0), 0); ttx_text(&m[0]); o += " " + m; m.assign(ttx_key("FL", "", 0), 0); ttx_text(&m[0]); o += " " + m; } check(name, o, k == 4 ? "1 same" : k == 1 ? "1 same set 4" : "1 same set 4 1A5 101,2A0,300,400,8FF,100"); };
        check("teletext: an edit.tf link's size", std::to_string(ex(1, 0, 1, 0).size()), std::to_string(19 + 1167)); ttx_set(4); ttx_key("PN", "1A5", 1); ttx_key("FL", "101,2A0,300,400,8FF,100", 1); trip("teletext: .tti", 2); trip("teletext: .t42", 3); trip("teletext: edit.tf", 1); trip("teletext: raw", 4);
        std::string f = ex(3, 0, 2, 0); line(1, "TWO", 7, 0); ttx_solve(); f = ex(3, 1, 2, 1); check("teletext: a carousel", std::to_string(ttx_import(f.data(), (int32_t)f.size(), 1)) + " " + (char)ttx_char_at(0, 1), "2 T"); }
      { ttx_load("", 0); for (int c = 0; c < 8; c++) for (int k = 0; k < 6; k++) ttx::sixel(ttx::pg(), c, 2, k, 1 + (c + k) % 3); std::string t0 = S(); for (int how = 1; how < 4; how++) { ttx_load(t0.data(), (int32_t)t0.size()); int n = ttx_solve(), l = ttx_fix(how); check("teletext: clashes put right", n > 4 && l < n && (how == 3 || !l) ? "ok" : std::to_string(n) + " to " + std::to_string(l) + " by " + std::to_string(how), "ok"); } }
      ttx_load("", 0); srand(5); for (int i = 0; i < 1000; i++) { ttx_load("", 0); if (i == 40) break; std::string m = "MODE=M;C="; for (int k = 0; k < 1000; k++) { static const int v[24] = {1, 2, 7, 0x11, 0x13, 0x16, 0x1C, 0x1D, 0x1E, 0x1F, 0x19, 0x1A, 8, 9, 0x18, 65, 32, 32, 0x35, 0x7F, 0x6A, 0x51, 0x66, 0x3C}; char h[4]; snprintf(h, sizeof h, "%02X", (unsigned)(rand() % 3 ? v[15 + rand() % 9] : v[rand() % 24])); m += h; }
          ttx_load(m.data(), (int32_t)m.size()); ttx_image((uintptr_t)&a[0], 0, 1, 0); ttx_manual(0); for (int r = 0; r < 25; r++) ttx::pg().stale[r] = true; e = ttx_solve(); if (e) { check("teletext: what a page shows can be solved", std::to_string(e) + " clashes on page " + std::to_string(i) + [&]() { std::string o; for (int r = 0; r < 25; r++) for (int c = 0; c < 40; c++) if (ttx_clash(c, r)) { o = " at " + std::to_string(c) + "," + std::to_string(r) + " " + std::to_string(ttx_clash(c, r)) + " " + codes(r, 0, 40) + " was " + m.substr(9 + r * 80, 80); } return o; }(), "0"); break; }
          ttx_image((uintptr_t)&b[0], 0, 1, 0); if (i == 39) check("teletext: 40 random pages solved again, no clash", "ok", "ok"); }
      { std::vector<uint32_t> q(37 * 29), z; srand(5); static const uint32_t ink[5] = {0xFF000000, 0xFFFF0000, 0xFF3366CC, 0xFFFFFFFF, 0}; for (uint32_t &c : q) c = ink[rand() % 5];
        auto enc = [&](int n, int d, int cl, int sc) { std::string o((size_t)sxl_encode((uintptr_t)&q[0], 37, 29, n, d, cl, 0, sc), 0); if (o.size()) sxl_text(&o[0]); return o; }; auto dec = [&](const std::string &o) { int r = sxl_decode(o.data(), (int32_t)o.size()); z.assign((size_t)sxl_w() * sxl_h(), 1); if (r) sxl_image((uintptr_t)&z[0]); return std::to_string(sxl_w()) + "x" + std::to_string(sxl_h()); };
        std::string o = enc(256, 0, 1, 1); std::string g = dec("text \x1b[1m" + o + "after"); check("sixel: there and back", g + (z == q ? " same" : " other"), "37x29 same"); check("sixel: twice as big", dec(enc(256, 0, 1, 2)), "74x58");
        for (uint32_t &c : q) c = 0xFF000000u | (uint32_t)(rand() & 0xFFFFFF); o = enc(16, 100, 1, 1); check("sixel: 16 registers", dec(o) + " " + std::to_string(std::count(o.begin(), o.begin() + 400, ';') > 60), "37x29 1");
        g = dec("\x1bPq\"2;1#1;1;120;50;100!3~$-#2;1;240;50;100!3~\x1b\\"); check("sixel: HLS, a run, tall pixels", g + (z.size() == 72 && z[0] == 0xFFFF0000 && z[71] == 0xFF00FF00 ? " red green" : " other"), "3x24 red green"); check("sixel: none", dec("no picture"), "0x0"); }
      { int bad = 0; for (int v = 0; v < 1 << 18; v += 37) { int w = ttx::ham24(v); bad += ttx::unham24(w) != v; bad += ttx::unham24(w ^ 1 << v % 24) != v; bad += ttx::unham24(w ^ 1 << v % 24 ^ 1 << (v + 5) % 24) != -1; } check("teletext 2.5: 18 bits, one wrong put right, two noticed", std::to_string(bad), "0"); }
      { std::string o; for (int i = 0; i < 6; i++) { // rows of clashes: with orders they show as painted, and come back out of the files
            ttx_load("", 0); ttx_level(1); ttx_own(1, 0xF80); ttx_own(0, 0x012); ttx_own(8, 4); ttx_own(9, 16); srand(i); for (int r = 2; r < 25; r += 4) for (int c = 0; c < 30; c++) { int f = rand() % 8, b = rand() % 8, m = rand() % 64; if (rand() % 5 == 0) ttx_char(c, r, 65 + rand() % 26, f, f == b ? f ^ 7 : b); else for (int k = 0; k < 6; k++) ttx::sixel(ttx::pg(), c, r, k, m >> k & 1 ? f : b); }
            int l = ttx_solve(), n = 0; o = std::to_string(ttx_extras()); ttx_image((uintptr_t)&a[0], 0, 0, 0); ttx_image((uintptr_t)&b[0], 0, 0, 1);
            for (int r = 0; r < 25; r++) for (int c = 0; c < 40; c++) if (!ttx_clash(c, r)) for (int y = 0; y < 20; y++) for (int x = 0; x < 12; x++) n += a[(r * 20 + y) * 480 + c * 12 + x] != b[(r * 20 + y) * 480 + c * 12 + x];
            if (ttx_extras() < 150 || ttx_extras() > 208 || n) check("teletext 2.5: orders mend clashes", o + " orders, " + std::to_string(l) + " left, " + std::to_string(n) + " dots wrong", "all right");
            std::string t = S(); ttx_load(t.data(), (int32_t)t.size()); ttx_image((uintptr_t)&b[0], 0, 0, 0); if (a != b) check("teletext 2.5: saved", "other", "same");
            for (int k = 2; k < 4; k++) { ttx_load(t.data(), (int32_t)t.size()); std::string f = ex(k, 0, 1, 0); ttx_load("", 0); ttx_import(f.data(), (int32_t)f.size(), 0); ttx_image((uintptr_t)&b[0], 0, 0, 0); n = 0; for (size_t j = 0; j < a.size(); j++) n += a[j] != b[j]; if (n || ttx_own(8, -1) != 4 || ttx_own(9, -1) != 8) check(k == 2 ? "teletext 2.5: .tti" : "teletext 2.5: .t42", std::to_string(n) + " dots, " + std::to_string(ttx_own(8, -1)) + " " + std::to_string(ttx_own(9, -1)), "0 dots, 4 8"); }
        } check("teletext 2.5: six pages of clashes mended, saved, .tti, .t42", "ok", "ok"); }
    }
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
    // native/atari_text.h
    { auto show = [](int f) { int c = atx_cols(), r = f < 0 ? atx_rows() : atx_frame_rows(f); std::string z((size_t)c * r * 4, 0), o; atx_cells(f, &z[0], (int)z.size()); while (r && z.substr((size_t)(r - 1) * c * 4, c * 4) == z.substr((size_t)(r - 1) * c * 4, 4) + z.substr((size_t)(r - 1) * c * 4, c * 4 - 4) && z[(size_t)(r - 1) * c * 4] == 32) r--;
        for (int y = 0; y < r; y++) { int e = c; while (e && z[(size_t)(y * c + e - 1) * 4] == 32 && z[(size_t)(y * c + e - 1) * 4 + 2] == z[2 + 4 * (size_t)(c - 1)]) e--; for (int x = 0; x < e; x++) { const char *k = &z[(size_t)(y * c + x) * 4]; o += k[0] == 32 ? (char)("0123456789ABCDEF"[k[2] & 15]) : k[0]; } o += '/'; } return o; };
      auto rd = [&](const std::string &t, int kind, int cols) { return atx_read(t.data(), (int)t.size(), kind, cols, 0) ? show(-1) : std::string("none"); };
      check("vt52: colors, address, wrap off", rd("\33E\33c2  \33c0A\33Y\"$B\33C\33CC\33Y! " + std::string(45, 'x') + "y", 4, 40), "22A/" + std::string(39, 'x') + "y/0000B00C/");
      check("vt52: erase and lines", rd("abc\r\ndef\r\nghi\33Y!!\33K\33Y  \33L", 4, 40), "/abc/d/ghi/");
      check("vt52: reverse", rd("\33b1\33c3\33pA \33qB ", 4, 40), "A1B3/"); check("vt52: it is one", std::to_string(atx_is("\33Y  \33b1", 7, 4) > 0) + std::to_string(atx_is("\33[1m\33Y  ", 8, 4)) + std::to_string(atx_is("G#\33Y  ", 6, 4)), "100");
      check("vt52: columns", std::to_string(atx::vt_cols("\33Y H")) + " " + std::to_string(atx::vt_cols("\33Y F")), "80 40");
      uint32_t rnd = 11; auto any = [&](int n) { rnd = rnd * 1103515245u + 12345u; return (int)((rnd >> 16) % n); };
      auto trip = [&](int kind, int cols, int rows, int colors, int fill) { int bad = 0; for (int k = 0; k < 60; k++) { atx::Grid g((size_t)cols * rows); for (auto &c : g) { bool on = any(100) < fill; c = atx::Cell{(unsigned char)(on ? kind == 5 ? any(256) : 33 + any(94) : 32), (unsigned char)any(colors), (unsigned char)(any(6) ? 0 : any(colors)), 0}; if (kind == 5) { c.fg = 1; c.bg = 0; if (c.ch == 155) c.ch = 1; } }
          atx_write((const char *)g.data(), cols, rows, 1, kind, colors); std::string t = atx::made(); atx_read(t.data(), (int)t.size(), kind, cols, colors); const atx::Page &p = atx::rd().page; bool same = true;
          for (size_t i = 0; i < g.size() && same; i++) { atx::Cell w = i < p.g.size() ? p.g[i] : atx::Cell{32, 0, 0, 0}; same = w.ch == g[i].ch && (kind == 5 || (w.bg == g[i].bg && (w.ch == 32 || w.fg == g[i].fg))); } bad += !same; } return std::to_string(bad); };
      check("vt52: written, read again", trip(4, 40, 25, 16, 30) + trip(4, 40, 25, 16, 95) + trip(4, 80, 25, 4, 60) + trip(4, 80, 25, 2, 10) + trip(4, 40, 12, 16, 5) + trip(4, 40, 60, 16, 40), "000000");
      check("atascii: written, read again", trip(5, 40, 24, 2, 30) + trip(5, 40, 24, 2, 100) + trip(5, 80, 25, 2, 90) + trip(5, 40, 70, 2, 100) + trip(5, 40, 10, 2, 50), "00000");
      { const int N = 5; atx::Grid g(1000 * N); for (size_t i = 0; i < g.size(); i++) g[i] = i >= 1000 && any(9) ? g[i - 1000] : atx::Cell{(unsigned char)(any(3) ? 32 : 65 + any(26)), (unsigned char)any(16), (unsigned char)any(16), 0}; atx_write((const char *)g.data(), 40, 25, N, 4, 16); std::string t = atx::made(); atx_read(t.data(), (int)t.size(), 4, 40, 16);
        int bad = 0; for (int f = 0; f < atx_frames() && f < N; f++) for (int i = 0; i < 1000; i++) { const atx::Cell &a = atx::rd().frames[f].g[i], &b = g[f * 1000 + i]; bad += a.ch != b.ch || a.bg != b.bg || (a.ch != 32 && a.fg != b.fg); } check("vt52: frames", std::to_string(atx_frames()) + " " + std::to_string(bad), "5 0"); }
      auto at = [&](const std::string &t) { return rd(t, 5, 40); };
      check("atascii: codes", at("}AB\x9b" "CD\x1e\x1eX\x1c\x1fY\x9b\x9b\x1b}") + at("AB~C\x1e\xff" "D") + at("ABC\x1e\x1e\x1e\xfe"), "ABY/XD/}/ADC/BC/");
      { std::string l; for (int c : {219, 176, 220, 196, 201, 65, 1, 20}) { atx::Cell k = {(unsigned char)c, 4, 2, 0}; int ok = atx_legal((char *)&k, 4, 16); l += std::to_string(k.ch) + ":" + std::to_string(k.bg) + (ok ? " " : "- "); } check("vt52: what the ST can show", l, "32:4 32:2- 32:4- 45:2- 43:2- 65:2 111:2- 20:2 "); }
      { std::string t = "\33Y! \33c2AB\r\n", o; for (int p = 0; p < (int)t.size();) { int n = atx_word(t.data(), (int)t.size(), p, 4); o += (n > 0 ? atx::words() : std::to_string(-n)) + "|"; p += n > 0 ? n : -n; } check("vt52: in words", o, "CURSOR TO COLUMN 1, ROW 2|BACKGROUND 2|2|LINE START|NEXT LINE|"); }
      { std::string l; for (int c : {65, 219, 220, 201, 3, 228, 123}) l += std::to_string(atx_code(c)) + " "; for (int c : {160, 21, 193, 149, 17}) l += std::to_string(atx_cp(c)) + " "; check("atascii: characters of others", l, "65 160 21 17 0 63 40 219 220 321 223 218 "); }
      { bool ok = true; for (int i = 0; i < 128; i++) ok &= atx_rgb(atx_near(atx_rgb(i))) == atx_rgb(i); check("atascii: the 128 colors", std::to_string(ok) + " " + std::to_string(atx_near(0x0000A8)), "1 " + std::to_string(atx_near(0x0000A8))); }
      { uint32_t px[4] = {0xFF404040, 0xFF606060, 0xFF808080, 0x00FFFFFF}, hi[4] = {0xFF606060, 0xFF808080, 0xFFA0A0A0, 0}; atx_gray((intptr_t)hi, 2, 2, (intptr_t)px, 2, 2); atx_gray((intptr_t)px, 2, 2, (intptr_t)px, 2, 2);
        std::string l; for (uint32_t c : px) l += std::to_string(c & 255) + " "; for (uint32_t c : hi) l += std::to_string(c & 255) + " "; check("atascii: a picture's grays", l, "0 127 255 255 127 255 255 0 ");
        l = ""; for (int h : {0, 1, 4, 9, 12, 15}) { uint32_t q[4]; for (int i = 0; i < 4; i++) q[i] = atx_rgb(h * 8 + 2 + i); l += std::to_string(atx_hue_of((intptr_t)q, 2, 2)) + " "; } uint32_t red[4] = {0xFF808080, 0xFFC02020, 0xFF808080, 0x000000FF}; l += std::to_string(atx_near(atx_rgb(atx_hue_of((intptr_t)red, 2, 2) * 8 + 3)) / 8); check("atascii: a picture's hue", l, "0 15 4 9 12 15 3"); } // (1 and 15 are the same gold)
      { uint32_t ega[256] = {0}, st[4] = {0xFFFFFF, 0xFF0000, 0x00FF00, 0}; ega[7] = 0xAAAAAA; ega[14] = 0xFFFF55; ega[1] = 0x0000AA; ega[4] = 0xAA0000;
        auto go = [&](atx::Cell c, int to) { atx_turn((char *)&c, 1, 1, to, (const char *)ega, (const char *)st, to == 4 ? 4 : 2); return std::to_string(c.ch) + "," + std::to_string(c.fg) + "," + std::to_string(c.bg) + " "; };
        check("atari: cells of ANSI", go({65, 7, 0, 0}, 5) + go({65, 0, 7, 0}, 5) + go({65, 4, 0, 0}, 5) + go({65, 1, 0, 0}, 4) + go({65, 14, 0, 0}, 4), "65,1,0 65,0,1 65,1,0 65,0,3 65,0,3 "); }
      for (int k = 0; k < 400; k++) { std::string t; for (int i = 0; i < 300; i++) t += (char)(any(4) ? any(256) : 27); atx_read(t.data(), (int)t.size(), 4 + (k & 1), k & 2 ? 80 : 40, 0); atx_is(t.data(), (int)t.size(), 4); for (int p = 0; p < (int)t.size();) p += std::max(1, abs(atx_word(t.data(), (int)t.size(), p, 4 + (k & 1)))); } check("atari text: junk", "ok", "ok"); }
    // native/modem.h
    auto sent = [](const std::string &t, int kind, int c, int r) { std::string o; int n = mdm_load(t.data(), (int)t.size(), kind, c, r); for (int i = 1; i <= n; i++) { std::string a(mdm_len(i, 0), 0), b(mdm_len(i, 1), 0); if (a.size()) mdm_text(i, 0, &a[0]); if (b.size()) mdm_text(i, 1, &b[0]); o += std::to_string(mdm_end(i)) + " " + std::to_string(mdm_cells(mdm_end(i))) + " " + a + " = " + b + "\n"; } return o; };
    check("modem: ansi steps", sent("\x1b[0m\x1b[0;1;34;41mAB\x1b[0m\r\n\r\nC\x1aSAUCE00", mdm::ANSI, 4, 3),
        "18 2 ^[[0m^[[0;1;34;41mAB = LIGHT BLUE ON RED, 2 CHARACTERS, ROW 1\n26 8 ^[[0m^M^J^M^J = COLORS BACK TO NORMAL, 2 ROWS DOWN\n27 9 C = 1 CHARACTER, ROW 3\n35 12 ^Z = THE END: WHAT FOLLOWS IS ABOUT THE FILE\n");
    check("modem: a full row", sent("ABCD\r\nE", mdm::ANSI, 4, 3) + sent("ABCD\r\nE", mdm::ASCII, 4, 3), "6 8 ABCD^M^J = 4 CHARACTERS, ROW 1\n7 9 E = 1 CHARACTER, ROW 3\n6 4 ABCD^M^J = 4 CHARACTERS, ROW 1\n7 5 E = 1 CHARACTER, ROW 2\n");
    check("modem: utf-8", sent("\x1b[48;2;1;2;3m\x1b[38;2;255;0;16m\xE2\x96\x80x\n", mdm::UTF8, 4, 3), "34 4 ^[[48;2;1;2;3m^[[38;2;255;0;16m?x^J = #FF0010 ON #010203, 2 CHARACTERS, ROW 1\n");
    check("modem: vt-52", sent("\33E\33b1RED\r\n\33Y#%X", mdm::VT52, 8, 5), "10 8 ^[E^[b1RED^M^J = CLEAR THE SCREEN, TEXT COLOR 1, 3 CHARACTERS, ROW 1\n15 30 ^[Y#%X = CURSOR TO COLUMN 6, ROW 4, 1 CHARACTER, ROW 4\n");
    check("modem: atascii", sent("\x7D" "A\xC1\x9B\x1B\x1C" "B", mdm::ATASCII, 8, 5), "4 8 [CLEAR THE SCREEN]AA[LINE END] = CLEAR THE SCREEN, 2 CHARACTERS, ROW 1\n7 10 .B = 2 CHARACTERS, ROW 2\n");
    { uint32_t sd = 7; auto any = [&](int m) { sd = sd * 1103515245 + 12345; return (int)((sd >> 16) % m); }; for (int k = 0; k < 200; k++) { std::string j; for (int i = 0; i < 200; i++) j += (char)(any(4) ? any(256) : 27); sent(j, k & 1 ? mdm::VT52 : mdm::ATASCII, 40, 24); } check("modem: atari junk", "ok", "ok"); }
    check("modem: petscii", sent("\x93\x8e\x1c\x12" "A\xC1\r", mdm::PETSCII, 4, 3), "7 4 [CLR][UPPERCASE][RED][RVS ON]A.[RETURN] = CLR, UPPERCASE, RED, RVS ON, 2 CHARACTERS, ROW 1\n");
    { uint32_t pal[16]; for (int i = 0; i < 16; i++) pal[i] = 0xFF000000u | i; // an ANSI file as a terminal plays it (4 columns)
      auto scr = [&](const std::string &t, int n) { apl_load(t.data(), (int)t.size(), 4, 1, (const char *)pal); apl::run(apl::play(), n < 0 ? t.size() : n); std::string o; apl::Play &q = apl::play(); for (size_t i = 0; i < q.cell.size(); i++) { if (i && i % 4 == 0) o += "/"; o += q.cell[i].ch == 32 ? '.' : (char)q.cell[i].ch; } return o + " " + std::to_string(q.x) + "," + std::to_string(q.y); };
      check("play: save and restore over a line end", scr("AB\x1b[s\r\n\x1b[uCD\x1b[s\r\n\x1b[uE\x1b" "7\r\n\x1b" "8F", -1), "ABCD/EF.. 2,1");
      check("play: a colour after a full row, then its line end", scr("ABCD\x1b[0m\r\nE", -1) + scr("ABCD\r\nE", -1), "ABCD/..../E... 1,2ABCD/E... 1,1");
      check("play: every full row ends with a colour and a line end: no blank rows", scr("ABCD\x1b[0m\r\nEFGH\x1b[0m\r\nIJ", -1) + scr("ABCD\x1b[0m\r\nEFGH\x1b[0m\r\nIJKLMNOP", -1), "ABCD/EFGH/IJ.. 2,2ABCD/..../EFGH/..../IJKL/MNOP 4,5");
      check("play: erase line", scr("ABCD\x1b[A\x1b[2C\x1b[K\r\nEFGH\x1b[A\x1b[2C\x1b[1K\r\n\nIJ\x1b[2K", -1), "AB../...H/..../.... 2,3");
      std::string t = "AAAA\r\nB\x1b[2JC\x1b[1;31;44mD"; check("play: clear in the middle", scr(t, 7) + " " + scr(t, 8) + " " + scr(t, -1), "AAAA/B... 1,1 AAAA/B... 1,1 CD.. 2,0");
      apl::run(apl::play(), 3); check("play: back again, the tallest", std::to_string(apl_n(3, 0)) + std::to_string(apl::play().rowsAll), "32");
      apl::run(apl::play(), t.size()); check("play: colours", std::to_string(apl::play().cell[1].fg & 255) + " " + std::to_string(apl::play().cell[1].bg & 255), "9 4");
      scr("\x1b[1;1;2;3t\x1b[0;4;5;6tA\x1b[38;5;196mB\x1b[7mC", -1); char b[80]; snprintf(b, sizeof b, "%06X %06X %06X %06X", apl::play().cell[0].fg & 0xFFFFFF, apl::play().cell[0].bg & 0xFFFFFF, apl::play().cell[1].fg & 0xFFFFFF, apl::play().cell[2].bg & 0xFFFFFF); check("play: 24-bit, 256, reverse", b, "010203 040506 FF0000 FF0000");
      scr("\x1b[9999999999;99999999999HX\x1b[;;;;;;;mY\x1b[", -1); uint32_t rnd = 7; std::string junk; for (int i = 0; i < 60000; i++) { rnd = rnd * 1103515245u + 12345u; int v = rnd >> 16 & 127; junk += v < 40 ? "\x1b[" : v < 90 ? std::string(1, "0123456789;;ABCDHJKsumGd"[v % 23]) : std::string(1, (char)(rnd >> 8)); if (junk.back() == 26) junk.back() = 'x'; }
      auto mv = [&](const std::string &t) { return std::to_string(apl_moves(t.data(), (int)t.size(), 80)); }; std::string art, wall(1600, 'x'), over; for (int i = 0; i < 40; i++) art += std::string(40, 'a') + "\x1b[s\r\n\x1b[u" + std::string(39, 'b') + "\x1b[A\x1b[B\r\n"; for (int i = 0; i < 60; i++) over += "\x1b[2;3H\x1b[" + std::to_string(31 + i % 6) + "mROW" + std::string(300, ' ');
      check("moves: art, a clear first, a clear in the middle, over itself, pauses", mv(art) + mv("\x1b[2J" + art) + mv(wall + "\x1b[2J" + wall) + mv(wall + "\x1b[H" + std::string(400, 'y')) + mv(over) + mv("A" + over.substr(0, 0) + [] { std::string o; for (int i = 0; i < 60; i++) o += "\x1b[s"; return o; }() + "B"), "001111");
      apl_load(junk.data(), (int)junk.size(), 80, 1, (const char *)pal); std::vector<apl::Cell> w1 = apl::play().cell; for (size_t i = 0; i <= junk.size(); i += 1 + i % 5) apl::run(apl::play(), i); apl::run(apl::play(), junk.size()); bool same = w1.size() == apl::play().cell.size(); for (size_t i = 0; same && i < w1.size(); i++) same = w1[i].ch == apl::play().cell[i].ch && w1[i].fg == apl::play().cell[i].fg; check("play: in small parts = all at once", same ? "same" : "other", "same"); apl_free(); }
    { // native/igs_tune.h: the sounds and tunes of a file, as clips and notes
      auto load = [&](const std::string &t) { igs_load(t.data(), (int)t.size(), 0); return igs_tn_scan(0); }; auto got = [&]() { std::string t(igs_ed_done(), 0); igs_ed_get(&t[0]); return t; };
      auto clips = [&]() { std::string o; for (int i = 0; i < igs_tn_scan(0); i++) { char b[60]; snprintf(b, sizeof b, "%s%c%d-%d@%.2f", i ? " " : "", "?STO"[igs_tn_clip(i, 0)], igs_tn_clip(i, 1), igs_tn_clip(i, 2), igs_tn_time(i, 0)); o += b; } return o; };
      auto notes = [&]() { std::string o; for (int i = 0; i < igs_tn_count(); i++) { o += i ? " " : ""; for (int k = 0; k < 6; k++) o += (k ? "." : "") + std::to_string(igs_tn_note(i, k)); } return o; };
      auto again = [&]() { std::string t = got(); igs_load(t.data(), (int)t.size(), 0); return clips(); };
      load("G#b>3:t>2:\r\nG#n>0,0,15,60,100,1:L>0,0,9,9:n>0,0,15,62,100,1:q>59:b>7:&>0,3,1,0,n,6,0,0,9,60,20,1:\r\n");
      check("igs tune: the clips", clips(), "S0-1@0.00 T2-5@2.00 S6-7@4.00 O7-8@4.00");
      igs_tn_read(1); check("igs tune: its notes", notes(), "0.100.0.60.0.15 100.100.0.62.0.15");
      igs_tn_set(-1, 50, 100, 1, 72, 4, 10); igs_tn_store(2, 5, 0); std::string w = got(); again(); igs_tn_read(1); check("igs tune: written and read again", notes(), "0.100.0.60.0.15 50.100.1.72.4.10 100.100.0.62.0.15");
      check("igs tune: in the file", w.substr(0, 130), std::string("G#b>3:t>2:\r\nG#n>0,0,15,60,50,0:n>4,1,10,72,50,0:L>0,0,9,9:n>0,0,15,62,50,0:n>4,1,0,0,0,1:\r\nG#n>0,0,0,0,50,0:n>0,0,0,0,0,1:q>59:b>7").substr(0, 130));
      load("G#b>3:t>3:L>0,0,9,9:\r\n"); igs_tn_sound(5, 1); check("igs tune: a sound inside a pause", got(), "G#b>3:t>1:b>5:t>2:L>0,0,9,9:\r\n"); check("igs tune: it begins then", again(), "S0-1@0.00 S2-3@1.00");
      igs_tn_move(1, 4.5); check("igs tune: moved past the end", got(), "G#b>3:t>1:t>2:L>0,0,9,9:\r\nG#t>1:q>29:b>5:\r\n"); igs_tn_sound(1, 0); igs_tn_change(0, 9); check("igs tune: another sound", got().substr(0, 14), "G#b>9:t>1:t>2:");
      load("G#I>0:\r\nG#Z>0,0,1,1:Z>2,2,3,3:Z>4,4,5,5:\r\n"); igs_tn_none(); for (int i = 0; i < 4; i++) igs_tn_set(-1, i * 50, 50, 0, 60 + i, 0, 15); igs_tn_store(-1, -1, 0); check("igs tune: a new one, the picture comes while it plays", got(), "G#I>0:\r\nG#Z>0,0,1,1:Z>2,2,3,3:Z>4,4,5,5:\r\nG#n>0,0,15,60,50,0:n>0,0,15,61,50,0:n>0,0,15,62,50,0:n>0,0,15,63,50,1:\r\n");
      igs_tn_play_in("T120 O4 L8 ML C E G, >C4 V50 <B.", 32, 2); check("igs tune: PLAY", notes(), "0.50.0.84.2.15 50.50.0.88.2.15 100.50.0.91.2.15 100.100.1.96.2.15 200.75.0.95.2.8");
      { std::string t(igs_tn_play_out(120), 0); igs_tn_play_get(&t[0]); check("igs tune: as PLAY", t, "T120 ML L8 O4C E G,O5C4 V53O4B."); igs_tn_play_in(t.data(), (int)t.size(), 2); check("igs tune: and back", notes(), "0.50.0.84.2.15 50.50.0.88.2.15 100.50.0.91.2.15 100.100.1.96.2.15 200.75.0.95.2.8"); }
      check("igs tune: a mistake", std::to_string(igs_tn_play_in("C D X", 5, 0)), "-3"); load("G#n>0,0,15,60,100,1:"); igs_tn_read(0); igs_tn_del(0); igs_tn_store(0, 1, 0); check("igs tune: no notes, no tune", got(), "");
      igs_tn_none(); for (int i = 0; i < 9; i++) igs_tn_set(-1, i * 30, 30, 0, 60, 0, 15); check("igs tune: its speed", std::to_string(igs_tn_bpm()), "100"); }
    { std::string z = "!|*|c0C\r\n!|L00000200|1K|c0A|X0001|#|#|#\r\n"; int n = mdm_load(z.data(), (int)z.size(), mdm::RIP, 1, 1); check("modem: rip steps", std::to_string(n) + " " + std::to_string(mdm_end(1)) + " " + std::to_string(mdm_through(mdm_end(3) - 1)) + " " + std::to_string(mdm_end(n)), "9 3 2 " + std::to_string(z.size()));
      rip("!|c0E|B00000505"); auto look = [&](int k) { mdm_draw(k, 640, 350); std::vector<uint32_t> v(640 * 350); mdm_image((uintptr_t)&v[0]); char b[40]; snprintf(b, sizeof b, "%06X %06X", v[0] & 0xFFFFFF, v[640] & 0xFFFFFF); return std::string(b); };
      check("modem: rip, forward and back", look(3) + ", " + look(6) + ", " + look(2), "FF5555 000000, FF5555 55FF55, 000000 000000"); check("modem: the interpreter as it was", std::to_string(rip_index(3, 3)), "15"); }
    { std::string z(84, ' '); z[0] = 0x15 ; z[1] = 0x15; z[42] = 0x15; z[43] = 0x02; z[44] = 'H'; std::string o = sent(z, mdm::TELETEXT, 40, 25); check("modem: teletext", o.substr(0, 6) + std::to_string(mdm_cells(43)) + " " + std::to_string(mdm_cells(47)) + " " + std::to_string(mdm_cells(84)), "42 40 80 83 120"); }
    { std::string z = "\x1bP0;1;0q\"1;1;4;8#0;2;100;0;0#1;2;0;0;100#0NN$#1oo-#1!4B\x1b\\"; int n = mdm_load(z.data(), (int)z.size(), mdm::SIXEL, 1, 1); std::string o = std::to_string(n); for (int i = 1; i <= n; i++) { std::string w(mdm_len(i, 1), 0); mdm_text(i, 1, &w[0]); o += "|" + w; }
      check("modem: sixel steps", o, "7|A SIXEL PICTURE, ITS SIZE|WHAT COLOR 0 IS|WHAT COLOR 1 IS|COLOR 0, ROWS 1 - 6|COLOR 1, ROWS 1 - 6|COLOR 1, ROWS 7 - 12|THE END");
      auto look = [&](int k) { std::vector<uint32_t> v(32); mdm_sixel(mdm_end(k), (uintptr_t)&v[0], 4, 8); char b[40]; snprintf(b, sizeof b, "%06X %06X %06X", v[0] & 0xFFFFFF, v[16] & 0xFFFFFF, v[24] & 0xFFFFFF); return std::string(b); };
      check("modem: sixel, band by band", look(3) + "/" + look(4) + "/" + look(5) + "/" + look(6), "000000 000000 000000/FF0000 000000 000000/FF0000 0000FF 000000/FF0000 0000FF 0000FF"); }
    { uint32_t a[12] = {0}, b[12] = {0}; b[5] = 0xFF010203; b[10] = 0xFF040506; int n = mdm_part((uintptr_t)a, (uintptr_t)b, 4, 3); std::string px(4, 0), pal(9, 0); mdm_part_px(&px[0]); mdm_part_pal(&pal[0]); check("modem: the changed part", std::to_string(n) + " " + std::to_string(mdm_part_n(0)) + std::to_string(mdm_part_n(1)) + std::to_string(mdm_part_n(2)) + std::to_string(mdm_part_n(3)) + " " + std::to_string(px[0]) + std::to_string(px[1]) + std::to_string(px[3]) + " " + std::to_string(pal[8]) + " " + std::to_string(mdm_part((uintptr_t)a, (uintptr_t)a, 4, 3)), "3 1122 012 6 0"); }
    { // a picture as IGS
        auto back = [&](const char *nm, int res, std::vector<uint32_t> &p, int most) {
            int n = igs_compile((uintptr_t)p.data(), res, 0); std::string f(n, 0); igs_compile_get(&f[0]); igs_load(f.data(), n, -1); igs_still(); std::vector<uint32_t> q(p.size()); if (igs_w() * igs_h() == (int)p.size()) igs_image((uintptr_t)q.data());
            check((std::string("igs compile: ") + nm + " comes back").c_str(), q == p ? "yes" : "no", "yes"); check((std::string("igs compile: ") + nm + " is short").c_str(), n > 0 && n < most ? "yes" : "no", "yes"); if (n >= most) printf("     %d bytes\n", n); };
        const uint32_t K = 0xFF000000u, R = 0xFFFF0000u, G = 0xFF00FF00u, W = 0xFFFFFFFFu;
        std::vector<uint32_t> p(320 * 200, K); for (int y = 0; y < 200; y++) for (int x = 0; x < 320; x++) { if ((x - 90) * (x - 90) + (y - 90) * (y - 90) < 2500) p[y * 320 + x] = R; if (x > 150 && x < 290 && y > 20 && y < 20 + x - 150) p[y * 320 + x] = G; }
        back("a disc and a wedge", 0, p, 700);
        std::vector<uint32_t> d(640 * 200, W); for (int y = 0; y < 200; y++) for (int x = 0; x < 640; x++) if (x > 99 && x < 500 && y > 49 && y < 150 && ((x ^ y) & 1)) d[y * 640 + x] = K; back("a dither", 1, d, 400);
        std::vector<uint32_t> e(640 * 400, W); for (int i = 0; i < 400; i++) { e[i * 640 + i] = K; e[i * 640 + 639 - i] = K; e[i * 640] = K; } back("lines", 2, e, 200);
        std::vector<uint32_t> o(320 * 200, K); back("nothing", 0, o, 60);
        unsigned s = 5; for (uint32_t &c : o) { s = s * 1103515245u + 12345u; c = s >> 20 & 1 ? R : G; } back("noise", 0, o, 32200); check("igs compile: noise is screen memory", std::to_string(igs_compile_says(2)), "1");
        { int n = igs_compile((uintptr_t)d.data(), 1, 0); std::string f(n, 0); igs_compile_get(&f[0]); check("igs compile: a dither brings its pattern", std::to_string(igs_compile_says(3)) + (f.find("X>7,1,") != std::string::npos && f.find("A>2,") == std::string::npos && f.find("A>3,") == std::string::npos ? " own" : " the ST's"), "1 own"); }
        for (int k = 0; k < 2; k++) { std::vector<uint32_t> &z = k ? o : p; int n = igs_compile((uintptr_t)z.data(), 0, 1); std::string f(n, 0); igs_compile_get(&f[0]); std::vector<uint32_t> q(z.size()); auto run = [&](const std::string &t) { igs_load(t.data(), (int)t.size(), 0); igs_still(); igs_image((uintptr_t)q.data()); };
            size_t cut = f.rfind("G#"); run(f); bool same = q == z; run(f.substr(0, cut)); bool flat = true; for (uint32_t c : q) flat &= c == q[0]; check(k ? "igs compile: hidden, as memory" : "igs compile: hidden until the end", std::string(same ? "same" : "other") + (flat ? " unseen" : " seen"), "same unseen"); }
    }
    printf("%d pass, %d fail\n", passes, fails);
    return fails != 0;
}
