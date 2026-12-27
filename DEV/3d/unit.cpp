// Unit test of the 3D core (native/r3d.h): g++ -O1 -o /tmp/r3 DEV/3d/unit.cpp && /tmp/r3 [OUT.ppm MODEL.obj]
#include "../../native/r3d.h"
#include <fstream>
#include <iostream>
#include <sstream>
using namespace r3d;
static int good = 0, bad = 0;
static void check(const string &what, const string &got, const string &want) { if (got == want) good++; else { bad++; std::cout << "FAIL " << what << ": got [" << got << "] want [" << want << "]\n"; } }
static void near(const string &what, double got, double want, double e = 1e-3) { check(what, fabs(got - want) <= e ? "ok" : num(got), fabs(got - want) <= e ? "ok" : num(want)); }
static string slurp(const string &p) { std::ifstream f(p, std::ios::binary); std::stringstream s; s << f.rdbuf(); return s.str(); }
static vector<uint32_t> shot(int w, int h, double fr = 0) { vector<uint32_t> p((size_t)w * h, 0); r3d_render((uintptr_t)p.data(), w, h, 0, 0, w, h, fr, 0); return p; }
static int solid(const vector<uint32_t> &p) { int n = 0; for (auto c : p) n += c != 0; return n; }
static int add(const char *m) { return r3d_add(MODEL, m, (int)strlen(m), m, (int)strlen(m)); }
static string str(int n) { string s(n, 0); if (n) r3d_take(&s[0]); return s; }
int main(int argc, char **argv) {
  // numbers
  double v[9] = {1, 2, 3, 30, 40, 50, 1, 2, 0.5}, o[9]; unplace(place(v), o); for (int i = 0; i < 9; i++) near("numbers of a matrix " + num(i), o[i], v[i]);
  V p = mul(invert(place(v)), mul(place(v), V{4, 5, 6})); near("inverse x", p.x, 4); near("inverse z", p.z, 6);
  // a cube from the front: a square, ortho, one unit = 20 px
  r3d_new(); int c = add("cube"); r3d_put(-1, YAW, 0); r3d_put(-1, PITCH, 0); r3d_put(-1, ORTHO, 1); r3d_put(-1, DIST, 10); r3d_put(-1, FOV, 2 * atan(0.1) / RAD); r3d_put(c, SHADE, 0);
  auto s = shot(40, 40); check("a cube's front", num(solid(s)), "400"); check("its place", num(s[20 * 40 + 10] != 0) + num(s[20 * 40 + 9] != 0) + num(s[20 * 40 + 29] != 0) + num(s[20 * 40 + 30] != 0), "1010"); check("picked", num(r3d_pick(20, 20)) + " " + num(r3d_pick(2, 2)), "1 -1");
  r3d_put(-1, RES, 2); check("half size, doubled", num(solid(shot(40, 40))), "400"); r3d_put(-1, RES, 1);
  // pixel isometric: 2 across for 1 down along both ground axes
  r3d_put(-1, YAW, 45); r3d_put(-1, PITCH, 30); double ax = r3d_at(1, 0, 0, 0, 100, 100, 0) - r3d_at(0, 0, 0, 0, 100, 100, 0), ay = r3d_at(1, 0, 0, 0, 100, 100, 1) - r3d_at(0, 0, 0, 0, 100, 100, 1); near("isometric 2:1", ax / ay, 2);
  double bx = r3d_at(0, 0, 1, 0, 100, 100, 0) - r3d_at(0, 0, 0, 0, 100, 100, 0); check("x goes right, z left", num(ax > 0) + num(bx < 0), "11");
  // text and back
  r3d_put(c, PX, -1.25); r3d_rename(c, "MY = BOX", 8, 0); r3d_key_set(c, 0, 0); r3d_put(c, PX, 3); r3d_key_set(c, 10, 0); string t = str(r3d_text()); check("the text parses", num(r3d_parse(t.data(), (int)t.size())), "1"); check("the same text", str(r3d_text()), t); check("its name", str(r3d_name(1, 0)), "MY = BOX");
  near("between keys", r3d_world(1, 4, 3), 0.45); r3d_go(10); near("go to a frame", r3d_get(1, PX), 3); check("keys", num(r3d_key(1, 0, 0)) + num(r3d_key(1, 1, 1)), "210"); r3d_key_del(1, 0); check("one less", num(r3d_key(1, 0, 0)), "1");
  check("not a scene", num(r3d_parse("hello", 5)), "0");
  // parents
  r3d_new(); int e = r3d_add(EMPTY, "PIVOT", 5, "", 0); c = add("cube"); r3d_put(e, PX, 2); r3d_put(e, RY, 90); r3d_put(c, PZ, 1); double w0 = r3d_world(c, 0, 3); r3d_reparent(c, e, 0); near("a new parent: it stays", r3d_world(c, 0, 3), w0); near("its numbers", r3d_get(c, PX), -1); r3d_put(e, PARENT, c); check("no circle", num(r3d_get(e, PARENT)), "-1"); r3d_del(e); check("its parent gone", num(r3d_get(1, PARENT)), "-1");
  // moving by a drag
  r3d_new(); c = add("cube"); r3d_put(-1, YAW, 0); r3d_put(-1, PITCH, 0); r3d_put(-1, ORTHO, 1); r3d_put(-1, DIST, 10); r3d_put(-1, FOV, 2 * atan(0.1) / RAD); double keepv[9]; memcpy(keepv, S().n[c].f, sizeof keepv);
  r3d_drag(c, 0, 40, 40, 1, 20, 7, 0, (char *)keepv); near("a drag along x", r3d_get(c, PX), 1); near("only x", r3d_get(c, PY), 0); r3d_drag(c, 0, 40, 40, 3, 20, -20, 0, (char *)keepv); near("on a plane", r3d_get(c, PY), 1); r3d_drag(c, 0, 40, 40, 1, 13, 0, 0.5, (char *)keepv); near("snapped", r3d_get(c, PX), 0.5);
  r3d_put(c, PX, 0); r3d_put(c, PY, 0); memcpy(keepv, S().n[c].f, sizeof keepv); r3d_turn(c, 0, 1, 90, (char *)keepv); near("a turn", r3d_get(c, RY), 90); near("box", r3d_box(c, 0, 3), 0.5);
  // light: bands, light side brighter
  r3d_new(); c = add("sphere"); r3d_put(-1, BANDS, 3); s = shot(64, 64); std::map<uint32_t, int> k; for (auto q : s) if (q) k[q]++; check("three bands", num(k.size()), "3"); check("lit from the right", num((s[27 * 64 + 36] & 255) > (s[38 * 64 + 27] & 255)), "1");
  int plain = solid(s); uint32_t pl[4] = {0x000000, 0xFF0000, 0x00FF00, 0xFFFFFF}; r3d_palette((char *)pl, 4); r3d_put(-1, PAL, 1); s = shot(64, 64); bool in4 = true; for (auto q : s) if (q && (q & 0xFFFFFF) != 0 && (q & 0xFFFFFF) != 0xFF0000 && (q & 0xFFFFFF) != 0x00FF00 && (q & 0xFFFFFF) != 0xFFFFFF) in4 = false; check("palette only", num(in4), "1"); r3d_put(-1, PAL, 0);
  r3d_put(-1, OUTLINE, 1); r3d_put(-1, OUTCOL, 0xFF00FF); s = shot(64, 64); int ol = 0; for (auto q : s) ol += q == 0xFFFF00FF; check("a line around", num(solid(s) == plain + ol && ol > 60), "1"); r3d_put(-1, OUTLINE, 2); s = shot(64, 64); check("a line within", num(solid(s) == plain), "1");
  // files
  string obj = "# made by bu1ld0r\nmtllib a.mtl\nv 0 0 0\nv 1 0 0\nv 1 1 0\nv 0 1 0\nvt 0 0\nvt 1 0\nvt 1 1\nvt 0 1\nusemtl red\nf 1/1 2/2 3/3 4/4\nf -4 -3 -2\n", mtl = "newmtl red\nKd 1 0 0\nmap_Kd -bm 0.2 my pic.png\nillum 2\n";
  check("obj", num(r3d_obj(obj.data(), (int)obj.size(), mtl.data(), (int)mtl.size())), "1"); check("triangles, front", num(r3d_in(6)) + " " + num(r3d_in(7)), "3 1"); check("its picture", num(r3d_wants()) + " " + str(r3d_want(0)), "1 my pic.png"); uint32_t tx[4] = {0xFF0000FF, 0xFF00FF00, 0xFFFFFFFF, 0}; r3d_give(0, (uintptr_t)tx, 2, 2);
  string id = str(r3d_keep()); string pk = str(r3d_pack(id.data(), (int)id.size())); store().erase(id); check("gone", num(r3d_has(id.data(), (int)id.size())), "0"); check("unpacked", num(r3d_unpack(id.data(), (int)id.size(), pk.data(), (int)pk.size())), "1"); check("the same", num(str(r3d_pack(id.data(), (int)id.size())) == pk), "1");
  bool safe = true; for (size_t i = 0; i < pk.size(); i += 7) { string z = pk; z[i] ^= 0x7F; mesh m; unpack(z, m); unpack(z.substr(0, i), m); } check("broken ones are refused", num(safe), "1");
  check("no obj", num(r3d_obj("v 1 2 3\n", 8, "", 0)), "0");
  // glTF: one triangle, twice (a child moved by 2), a red material
  { float P[9] = {0, 0, 0, 1, 0, 0, 0, 1, 0}; string b((char *)P, 36); string j = "{\"asset\":{\"version\":\"2.0\"},\"scene\":0,\"scenes\":[{\"nodes\":[0]}],\"nodes\":[{\"mesh\":0,\"children\":[1]},{\"mesh\":0,\"translation\":[2,0,0]}],\"meshes\":[{\"primitives\":[{\"attributes\":{\"POSITION\":0},\"material\":0}]}],\"materials\":[{\"pbrMetallicRoughness\":{\"baseColorFactor\":[1,0,0,1]}}],\"accessors\":[{\"bufferView\":0,\"componentType\":5126,\"count\":3,\"type\":\"VEC3\"}],\"bufferViews\":[{\"buffer\":0,\"byteLength\":36}],\"buffers\":[{\"byteLength\":36}]}";
    while (j.size() % 4) j += ' '; auto u = [](uint32_t v) { return string((char *)&v, 4); }; string gb = "glTF" + u(2) + u(12 + 16 + j.size() + 36) + u(j.size()) + "JSON" + j + u(36) + string("BIN\0", 4) + b;
    check("glb", num(r3d_glb(gb.data(), (int)gb.size(), "", 0)), "1"); check("its triangles", num(r3d_in(6)) + " " + num(r3d_in(3)), "2 3"); check("its color", num(in().mats[1].rgb), "16711680"); check("gltf + bin", num(r3d_glb(j.data(), (int)j.size(), b.data(), 36)), "1"); check("cut short", num(r3d_glb(gb.data(), 60, "", 0)), "0"); for (size_t i = 0; i < gb.size(); i++) { string z = gb; z[i] ^= 0x15; mesh q; read_gltf(z, "", q); } }
  // a layer as a board: its pixels, one for one
  uint32_t pic[12] = {0, 0xFF111111, 0xFF222222, 0, 0xFF333333, 0xFF444444, 0xFF555555, 0xFF666666, 0, 0xFF777777, 0xFF888888, 0}; r3d_layer(7, (uintptr_t)pic, 4, 3); r3d_new(); c = add("board"); r3d_put(c, LAYER, 7); r3d_put(c, SHADE, 0); r3d_put(-1, YAW, 0); r3d_put(-1, PITCH, 0); r3d_put(-1, ORTHO, 1); r3d_put(-1, DIST, 1); r3d_put(-1, TY, 0.375); r3d_put(-1, FOV, 2 * atan(0.5) / RAD);
  s = shot(4, 4); string row; for (int y = 0; y < 4; y++) for (int x = 0; x < 4; x++) row += num(s[y * 4 + x] & 15); check("a layer as a board", num(solid(s) >= 8), "1"); r3d_put(-1, TY, 0.25); s = shot(4, 4); int same = 0; for (int i = 0; i < 12; i++) same += s[i] == pic[i]; check("pixel for pixel", num(same), "12");
  check("no change", num(r3d_layer(7, (uintptr_t)pic, 4, 3)), "0"); r3d_put(c, DEPTH, 0.25); r3d_put(-1, YAW, 90); s = shot(4, 4); check("from the side: its thickness", num(solid(s)), "3");
  // anti-aliasing: the same scene, edges soft; its text says so only then
  r3d_new(); check("off is not said", num(str(r3d_text()).find(" aa=") == string::npos), "1"); c = add("sphere"); r3d_put(c, SHADE, 0); r3d_put(-1, DIST, 3);
  auto part = [](const vector<uint32_t> &p) { int n = 0; for (auto q : p) n += (q >> 24) > 0 && (q >> 24) < 255; return n; }; auto area = [](const vector<uint32_t> &p) { double n = 0; for (auto q : p) n += (q >> 24) / 255.0; return n; };
  auto h0 = shot(60, 60); r3d_put(-1, SMOOTH, 1); auto h1 = shot(60, 60); check("off: hard, on: soft", num(part(h0)) + " " + num(part(h1) > 60), "0 1"); near("as big as it was", area(h1) / area(h0), 1, 0.02); check("picked as before", num(r3d_pick(30, 30)) + " " + num(r3d_pick(1, 1)), "1 -1");
  check("said in the text", num(str(r3d_text()).find(" aa=1") != string::npos), "1"); r3d_soft(0, 1); check("quick: hard", num(shot(60, 60) == h0), "1"); r3d_soft(0, 0);
  r3d_put(-1, RES, 2); h1 = shot(60, 60); bool two = true; for (int y = 0; y < 60; y += 2) for (int x = 0; x < 60; x += 2) two &= h1[y * 60 + x] == h1[y * 60 + x + 1] && h1[y * 60 + x] == h1[y * 60 + 61 + x]; check("2 x 2: whole pixels, soft", num(two) + num(part(h1) > 20), "11"); r3d_put(-1, RES, 1);
  int32_t grays[3] = {0xFFFFFF, 0x808080, 0x000000}; r3d_palette((const char *)grays, 3); r3d_put(-1, OUTLINE, 1); r3d_put(-1, OUTCOL, 0xFF0000); h0 = shot(60, 60); int reds = 0; for (auto q : h0) reds += (q & 0xFFFFFF) == 0xFF0000 && (q >> 24) == 255; double rd = 0; for (auto q : h0) if (q >> 24) rd += (255 - (q >> 8 & 255)) / 255.0 * (q >> 24) / 255; near("the line is a pixel wide", rd / (3.1416 * 2 * sqrt((area(h0) - rd) / 3.1416)), 1.05, 0.25);
  r3d_put(-1, OUTLINE, 0); r3d_put(-1, PAL, 1); h0 = shot(60, 60); r3d_put(-1, PAL, 0); r3d_soft(1, 0); h1 = shot(60, 60); r3d_soft(0, 0); int off = 0; for (auto &q : {h0, h1}) for (auto p : q) off += p && p != 0xFFFFFFFF && p != 0xFF808080 && p != 0xFF000000; check("PALETTE and PALETTE ONLY: solid, its colors", num(off) + " " + num(part(h0) + part(h1)), "0 0");
  std::cout << good << " pass, " << bad << " fail\n";
  if (argc > 1) {
    r3d_new(); if (argc > 2) { string f = argv[2], ob = slurp(f), mt; size_t q = f.rfind('.'); mt = slurp(f.substr(0, q) + ".mtl"); r3d_obj(ob.data(), (int)ob.size(), mt.data(), (int)mt.size()); string i2 = str(r3d_keep()); c = r3d_add(MODEL, "M", 1, i2.data(), (int)i2.size()); r3d_put(c, RY, 180); r3d_put(-1, TY, (r3d_in(4) + r3d_in(1)) / 2); r3d_put(-1, DIST, 3 * std::max(r3d_in(3) - r3d_in(0), r3d_in(4) - r3d_in(1))); }
    else { const char *k[] = {"cube", "sphere", "cylinder", "cone", "torus"}; for (int i = 0; i < 5; i++) { c = add(k[i]); r3d_put(c, PX, i * 1.3 - 2.6); } r3d_put(-1, DIST, 9); }
    r3d_put(-1, BANDS, 4); r3d_put(-1, OUTLINE, 3); auto z = shot(320, 200); std::ofstream f(argv[1], std::ios::binary); f << "P6 320 200 255\n"; for (auto q : z) { if (!q) q = 0x405060; f.put((char)(q >> 16)).put((char)(q >> 8)).put((char)q); }
  }
  return bad != 0;
}
