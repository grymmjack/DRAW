#pragma once
// 3D layers (TOOLS/LAYER-3D, PLANS/LAYER-3D.md): the scene, its text, model files, a software renderer
// with a z-buffer, the pixel-art steps after it. No file or picture is opened here: DRAW hands in the
// bytes and the decoded textures. Deterministic: the same scene gives the same pixels on every system.
// World: y up, right-handed; yaw 0 looks along -z from +z. Rotations in degrees, x first, then y, z.
// Pure: DEV/3d/unit.cpp tests it.
#include <math.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <algorithm>
#include <map>
#include <memory>
#include <string>
#include <vector>

namespace r3d {
using std::string; using std::vector;
struct V { double x = 0, y = 0, z = 0; };
inline V operator+(V a, V b) { return {a.x + b.x, a.y + b.y, a.z + b.z}; }
inline V operator-(V a, V b) { return {a.x - b.x, a.y - b.y, a.z - b.z}; }
inline V operator*(V a, double k) { return {a.x * k, a.y * k, a.z * k}; }
inline double dot(V a, V b) { return a.x * b.x + a.y * b.y + a.z * b.z; }
inline V cross(V a, V b) { return {a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x}; }
inline double len(V a) { return sqrt(dot(a, a)); }
inline V unit(V a) { double l = len(a); return l > 1e-12 ? a * (1 / l) : V{0, 1, 0}; }
struct M { double a[12] = {1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0}; };  // 3 rows of 4
inline V mul(const M &m, V p) { const double *a = m.a; return {a[0] * p.x + a[1] * p.y + a[2] * p.z + a[3], a[4] * p.x + a[5] * p.y + a[6] * p.z + a[7], a[8] * p.x + a[9] * p.y + a[10] * p.z + a[11]}; }
inline V dir(const M &m, V p) { const double *a = m.a; return {a[0] * p.x + a[1] * p.y + a[2] * p.z, a[4] * p.x + a[5] * p.y + a[6] * p.z, a[8] * p.x + a[9] * p.y + a[10] * p.z}; }
inline M mul(const M &p, const M &q) {
  M r; for (int i = 0; i < 3; i++) for (int j = 0; j < 4; j++) { double s = j == 3 ? p.a[i * 4 + 3] : 0; for (int k = 0; k < 3; k++) s += p.a[i * 4 + k] * q.a[k * 4 + j]; r.a[i * 4 + j] = s; }
  return r;
}
inline V col(const M &m, int k) { return {m.a[k], m.a[4 + k], m.a[8 + k]}; }
inline M invert(const M &m) {
  V x = col(m, 0), y = col(m, 1), z = col(m, 2), t = col(m, 3); double d = dot(x, cross(y, z)); if (fabs(d) < 1e-15) d = 1e-15;
  V a = cross(y, z) * (1 / d), b = cross(z, x) * (1 / d), c = cross(x, y) * (1 / d); M r;
  double v[12] = {a.x, a.y, a.z, -dot(a, t), b.x, b.y, b.z, -dot(b, t), c.x, c.y, c.z, -dot(c, t)}; memcpy(r.a, v, sizeof v); return r;
}
const double RAD = 3.14159265358979323846 / 180;
// exact at the right angles: sin(180) is 0, so a quarter turn keeps edges on pixels
inline double sn(double d) { d = fmod(d, 360); if (d < 0) d += 360; return d == 0 || d == 180 ? 0 : d == 90 ? 1 : d == 270 ? -1 : d == 30 || d == 150 ? 0.5 : d == 210 || d == 330 ? -0.5 : sin(d * RAD); }
inline double cs(double d) { return sn(d + 90); }
inline M place(const double *v) {  // p 0 - 2, r 3 - 5, s 6 - 8
  double sx = sn(v[3]), cx = cs(v[3]), sy = sn(v[4]), cy = cs(v[4]), sz = sn(v[5]), cz = cs(v[5]); M m;
  double r[9] = {cz * cy, cz * sy * sx - sz * cx, cz * sy * cx + sz * sx, sz * cy, sz * sy * sx + cz * cx, sz * sy * cx - cz * sx, -sy, cy * sx, cy * cx};
  for (int i = 0; i < 3; i++) { for (int j = 0; j < 3; j++) m.a[i * 4 + j] = r[i * 3 + j] * v[6 + j]; m.a[i * 4 + 3] = v[i]; }
  return m;
}
inline void unplace(const M &m, double *v) {  // the nine numbers of a matrix (no shear)
  V x = col(m, 0), y = col(m, 1), z = col(m, 2); double sx = len(x), sy = len(y), sz = len(z); if (dot(x, cross(y, z)) < 0) sx = -sx;
  v[0] = m.a[3]; v[1] = m.a[7]; v[2] = m.a[11]; v[6] = sx; v[7] = sy; v[8] = sz; if (!sx || !sy || !sz) { v[3] = v[4] = v[5] = 0; return; }
  x = x * (1 / sx); y = y * (1 / sy); z = z * (1 / sz); double s = std::max(-1.0, std::min(1.0, -x.z)); v[4] = asin(s) / RAD;
  if (fabs(s) < 0.999999) { v[3] = atan2(y.z, z.z) / RAD; v[5] = atan2(x.y, x.x) / RAD; } else { v[5] = 0; v[3] = atan2(-z.y, y.y) / RAD; }
}

// ---- models ----------------------------------------------------------------
struct tex { int w = 0, h = 0; vector<uint32_t> px; string file; };  // 0xAARRGGBB; file: still to be given (r3d_want)
struct mat { string name; uint32_t rgb = 0xFFFFFF; double alpha = 1, spec = 0, shine = 32; int tex = -1; bool unlit = false; };
struct tri { int v[3], t[3], n[3], m; };
struct mesh { vector<V> v, n; vector<double> uv; vector<tri> f; vector<mat> mats; vector<tex> texs; V lo, hi; bool front_back = false; };
inline void finish(mesh &m) {  // bounds, face normals where the file has none (smooth over shared corners)
  m.lo = {1e30, 1e30, 1e30}; m.hi = {-1e30, -1e30, -1e30}; if (m.mats.empty()) m.mats.push_back({"plain"});
  for (auto &f : m.f) for (int k : f.v) { V p = m.v[k]; m.lo = {std::min(m.lo.x, p.x), std::min(m.lo.y, p.y), std::min(m.lo.z, p.z)}; m.hi = {std::max(m.hi.x, p.x), std::max(m.hi.y, p.y), std::max(m.hi.z, p.z)}; }
  if (m.f.empty()) m.lo = m.hi = {};
  // corners at one place are one corner (a file may write them once a face)
  // and faces that meet there at more than 45 degrees keep their edge
  bool any = false; for (auto &f : m.f) for (int k : f.n) any |= k < 0; if (!any) return;
  std::map<vector<long long>, int> at; vector<int> same(m.v.size()); vector<vector<int>> by(m.v.size()); vector<V> big(m.f.size()), one(m.f.size());
  for (size_t i = 0; i < m.v.size(); i++) same[i] = at.emplace(vector<long long>{llround(m.v[i].x * 1e5), llround(m.v[i].y * 1e5), llround(m.v[i].z * 1e5)}, (int)i).first->second;
  for (size_t i = 0; i < m.f.size(); i++) { auto &f = m.f[i]; big[i] = cross(m.v[f.v[1]] - m.v[f.v[0]], m.v[f.v[2]] - m.v[f.v[0]]); one[i] = unit(big[i]); for (int k : f.v) by[same[k]].push_back((int)i); }
  std::map<vector<long long>, int> have;
  for (size_t i = 0; i < m.f.size(); i++) for (int k = 0; k < 3; k++) if (m.f[i].n[k] < 0) {
    V sum; for (int j : by[same[m.f[i].v[k]]]) if (dot(one[i], one[j]) > 0.7) sum = sum + big[j]; sum = unit(sum);
    auto r = have.emplace(vector<long long>{llround(sum.x * 1e4), llround(sum.y * 1e4), llround(sum.z * 1e4)}, (int)m.n.size()); if (r.second) m.n.push_back(sum); m.f[i].n[k] = r.first->second;
  }
}
inline int addv(mesh &m, V p) { m.v.push_back(p); return (int)m.v.size() - 1; }
inline int addt(mesh &m, double u, double v) { m.uv.push_back(u); m.uv.push_back(v); return (int)m.uv.size() / 2 - 1; }
inline void quad(mesh &m, V a, V b, V c, V d, bool sharp = true, double u0 = 0, double v0 = 0, double u1 = 1, double v1 = 1, int mt = 0) {  // counter-clockwise from outside
  int p[4] = {addv(m, a), addv(m, b), addv(m, c), addv(m, d)}, t[4] = {addt(m, u0, v0), addt(m, u1, v0), addt(m, u1, v1), addt(m, u0, v1)}, n = -1;
  if (sharp) { m.n.push_back(unit(cross(b - a, c - a))); n = (int)m.n.size() - 1; }
  m.f.push_back({{p[0], p[1], p[2]}, {t[0], t[1], t[2]}, {n, n, n}, mt}); m.f.push_back({{p[0], p[2], p[3]}, {t[0], t[2], t[3]}, {n, n, n}, mt});
}
// CUBE SPHERE CYLINDER CONE PLANE TORUS: 1 across, standing on the ground
inline mesh shape(const string &k) {
  mesh m; const int N = 24;
  auto ring = [&](double r, double y, int i) { return V{r * sn(i * 360.0 / N), y, r * cs(i * 360.0 / N)}; };
  if (k == "sphere") {
    for (int j = 0; j < N / 2; j++) for (int i = 0; i < N; i++) {
      double a = j * 360.0 / N, b = (j + 1) * 360.0 / N, r0 = sn(a) / 2, r1 = sn(b) / 2, y0 = 0.5 - cs(a) / 2, y1 = 0.5 - cs(b) / 2;
      quad(m, ring(r0, y0, i), ring(r0, y0, i + 1), ring(r1, y1, i + 1), ring(r1, y1, i), false, i * 1.0 / N, y0, (i + 1.0) / N, y1);
    }
  } else if (k == "torus") {
    auto at = [&](int i, int j) { double r = 0.35 + 0.15 * cs(j * 360.0 / 16); return ring(r, 0.15 + 0.15 * sn(j * 360.0 / 16), i); };
    for (int j = 0; j < 16; j++) for (int i = 0; i < N; i++) quad(m, at(i, j), at(i + 1, j), at(i + 1, j + 1), at(i, j + 1), false, i * 1.0 / N, j / 16.0, (i + 1.0) / N, (j + 1) / 16.0);
  } else if (k == "cylinder" || k == "cone") {
    double top = k == "cone" ? 0 : 0.5;
    for (int i = 0; i < N; i++) {
      size_t f0 = m.f.size(); quad(m, ring(0.5, 0, i), ring(0.5, 0, i + 1), ring(top, 1, i + 1), ring(top, 1, i), true, i * 1.0 / N, 0, (i + 1.0) / N, 1);
      double sl = top > 0 ? 0 : 0.5; for (int e = 0; e < 2; e++) { V n = ring(1, sl, i + e); m.n.push_back(unit(n)); }
      int a = (int)m.n.size() - 2, b = a + 1; m.f[f0].n[0] = a; m.f[f0].n[1] = b; m.f[f0].n[2] = b; m.f[f0 + 1].n[0] = a; m.f[f0 + 1].n[1] = b; m.f[f0 + 1].n[2] = a;
      for (int cap = 0; cap < (top > 0 ? 2 : 1); cap++) {
        double y = cap; int c = addv(m, {0, y, 0}), p = addv(m, ring(0.5, y, cap ? i : i + 1)), q = addv(m, ring(0.5, y, cap ? i + 1 : i)); m.n.push_back({0, cap ? 1.0 : -1.0, 0}); int n = (int)m.n.size() - 1;
        auto uv = [&](int at) { V z = m.v[at]; return addt(m, z.x + 0.5, 0.5 - z.z); }; int u0 = uv(c), u1 = uv(p), u2 = uv(q); m.f.push_back({{c, p, q}, {u0, u1, u2}, {n, n, n}, 0});
      }
    }
  } else if (k == "plane") quad(m, {-0.5, 0, 0}, {0.5, 0, 0}, {0.5, 1, 0}, {-0.5, 1, 0});
  else {
    double h = 0.5; V p[8] = {{-h, 0, h}, {h, 0, h}, {h, 1, h}, {-h, 1, h}, {-h, 0, -h}, {h, 0, -h}, {h, 1, -h}, {-h, 1, -h}};
    int q[6][4] = {{0, 1, 2, 3}, {5, 4, 7, 6}, {1, 5, 6, 2}, {4, 0, 3, 7}, {3, 2, 6, 7}, {4, 5, 1, 0}}; for (auto &s : q) quad(m, p[s[0]], p[s[1]], p[s[2]], p[s[3]]);
  }
  finish(m); return m;
}
// a picture as a board depth thick (0: a sheet): its solid pixels, 1 = the longer side; pixel for pixel
inline mesh board(const tex &t, double depth) {
  mesh m; m.mats.push_back({"board"}); int w = t.w, h = t.h; if (w < 1 || h < 1) { finish(m); return m; }
  double k = 1.0 / std::max(w, h), z = depth / 2; auto X = [&](int x) { return (x - w / 2.0) * k; }; auto Y = [&](int y) { return (h - y) * k; };
  auto on = [&](int x, int y) { return x >= 0 && y >= 0 && x < w && y < h && (t.px[y * w + x] >> 24) >= 128; };
  quad(m, {X(0), Y(h), z}, {X(w), Y(h), z}, {X(w), Y(0), z}, {X(0), Y(0), z});
  if (depth <= 0) { finish(m); return m; }
  quad(m, {X(w), Y(h), -z}, {X(0), Y(h), -z}, {X(0), Y(0), -z}, {X(w), Y(0), -z}, true, 1, 0, 0, 1);
  for (int side = 0; side < 2; side++) for (int y = 0; y <= h; y++) for (int x = 0; x < w; x++) {  // tops and bottoms, runs of one colour
    int py = side ? y - 1 : y; if (!(on(x, py) && !on(x, side ? y : y - 1))) continue;
    int e = x; while (e + 1 < w && on(e + 1, py) && !on(e + 1, side ? y : y - 1) && t.px[py * w + e + 1] == t.px[py * w + x]) e++;
    double u = (x + 0.5) / w, v = 1 - (py + 0.5) / h;
    if (side) quad(m, {X(x), Y(y), -z}, {X(e + 1), Y(y), -z}, {X(e + 1), Y(y), z}, {X(x), Y(y), z}, true, u, v, u, v); else quad(m, {X(x), Y(y), z}, {X(e + 1), Y(y), z}, {X(e + 1), Y(y), -z}, {X(x), Y(y), -z}, true, u, v, u, v);
    x = e;
  }
  for (int side = 0; side < 2; side++) for (int x = 0; x <= w; x++) for (int y = 0; y < h; y++) {
    int px = side ? x - 1 : x; if (!(on(px, y) && !on(side ? x : x - 1, y))) continue;
    int e = y; while (e + 1 < h && on(px, e + 1) && !on(side ? x : x - 1, e + 1) && t.px[(e + 1) * w + px] == t.px[y * w + px]) e++;
    double u = (px + 0.5) / w, v = 1 - (y + 0.5) / h;
    if (side) quad(m, {X(x), Y(e + 1), z}, {X(x), Y(e + 1), -z}, {X(x), Y(y), -z}, {X(x), Y(y), z}, true, u, v, u, v); else quad(m, {X(x), Y(e + 1), -z}, {X(x), Y(e + 1), z}, {X(x), Y(y), z}, {X(x), Y(y), -z}, true, u, v, u, v);
    y = e;
  }
  finish(m); return m;
}

inline vector<string> words(const string &s) { vector<string> o; size_t i = 0; while (i < s.size()) { while (i < s.size() && (unsigned char)s[i] <= 32) i++; size_t e = i; while (e < s.size() && (unsigned char)s[e] > 32) e++; if (e > i) o.push_back(s.substr(i, e - i)); i = e; } return o; }
inline bool line(const string &s, size_t &at, string &out) { if (at >= s.size()) return false; size_t e = s.find('\n', at); if (e == string::npos) e = s.size(); out = s.substr(at, e - at); at = e + 1; while (!out.empty() && (unsigned char)out.back() <= 32) out.pop_back(); return true; }
inline string rest(const string &s, int skip) { size_t i = 0; for (int k = 0; k <= skip; k++) { while (i < s.size() && (unsigned char)s[i] <= 32) i++; if (k == skip) break; while (i < s.size() && (unsigned char)s[i] > 32) i++; } return s.substr(i); }
inline int want_tex(mesh &m, const string &file) { for (size_t i = 0; i < m.texs.size(); i++) if (m.texs[i].file == file) return (int)i; tex t; t.file = file; m.texs.push_back(t); return (int)m.texs.size() - 1; }
inline uint32_t rgb3(const vector<string> &w, int at) { uint32_t c = 0; for (int i = 0; i < 3; i++) { double v = at + i < (int)w.size() ? atof(w[at + i].c_str()) : 0; c = c << 8 | (uint32_t)std::max(0.0, std::min(255.0, floor(v * 255 + 0.5))); } return c; }
inline void read_mtl(mesh &m, const string &s) {
  size_t at = 0; string l; mat *cur = nullptr;
  while (line(s, at, l)) {
    auto w = words(l); if (w.size() < 2) continue; const string &k = w[0];
    if (k == "newmtl") { string n = rest(l, 1); cur = nullptr; for (auto &x : m.mats) if (x.name == n) cur = &x; if (!cur) { mat x; x.name = n; m.mats.push_back(x); cur = &m.mats.back(); } }
    else if (!cur) continue;
    else if (k == "Kd") cur->rgb = rgb3(w, 1);
    else if (k == "Ks") { cur->spec = w.size() > 3 ? (atof(w[1].c_str()) + atof(w[2].c_str()) + atof(w[3].c_str())) / 3 : atof(w[1].c_str()); }
    else if (k == "Ns") cur->shine = std::max(1.0, atof(w[1].c_str()));
    else if (k == "d") cur->alpha = atof(w[1].c_str());
    else if (k == "Tr") cur->alpha = 1 - atof(w[1].c_str());
    else if (k == "illum" && w[1] == "0") cur->unlit = true;
    else if (k == "map_Kd") { size_t i = 1; while (i < w.size() && w[i][0] == '-') { i++; while (i < w.size() && (isdigit((unsigned char)w[i][0]) || ((w[i][0] == '-' || w[i][0] == '.') && isdigit((unsigned char)w[i][1])) || w[i] == "on" || w[i] == "off")) i++; } if (i < w.size()) cur->tex = want_tex(m, rest(l, (int)i)); }
  }
}
// mtl: the text of the files mtllib names, joined
inline bool read_obj(const string &s, const string &mtl, mesh &m) {
  size_t at = 0; string l; int cur = 0; m = mesh(); mat plain; plain.name = ""; m.mats.push_back(plain); read_mtl(m, mtl); m.front_back = s.substr(0, 200).find("bu1ld0r") != string::npos;
  while (line(s, at, l)) {
    if (l.empty() || l[0] == '#') continue; auto w = words(l); if (w.empty()) continue; const string &k = w[0];
    auto N = [&](size_t i) { return i < w.size() ? atof(w[i].c_str()) : 0.0; };
    if (k == "v") m.v.push_back({N(1), N(2), N(3)}); else if (k == "vt") addt(m, N(1), N(2)); else if (k == "vn") m.n.push_back(unit({N(1), N(2), N(3)}));
    else if (k == "usemtl") { string n = rest(l, 1); cur = -1; for (size_t i = 0; i < m.mats.size(); i++) if (m.mats[i].name == n) cur = (int)i; if (cur < 0) { mat x; x.name = n; m.mats.push_back(x); cur = (int)m.mats.size() - 1; } }
    else if (k == "f") {
      vector<tri> c; for (size_t i = 1; i < w.size(); i++) {
        int a[3] = {0, 0, 0}; const char *p = w[i].c_str(); for (int j = 0; j < 3 && *p; j++) { a[j] = atoi(p); while (*p && *p != '/') p++; if (*p) p++; }
        auto fix = [](int v, size_t n) { v = v < 0 ? (int)n + v : v - 1; return v >= 0 && v < (int)n ? v : -1; };
        tri z{}; z.v[0] = fix(a[0], m.v.size()); z.t[0] = fix(a[1], m.uv.size() / 2); z.n[0] = fix(a[2], m.n.size()); if (z.v[0] < 0) { c.clear(); break; } c.push_back(z);
      }
      for (size_t i = 2; i < c.size(); i++) { tri z{}; const tri *q[3] = {&c[0], &c[i - 1], &c[i]}; for (int j = 0; j < 3; j++) { z.v[j] = q[j]->v[0]; z.t[j] = q[j]->t[0]; z.n[j] = q[j]->n[0]; } z.m = cur; m.f.push_back(z); }
    }
  }
  finish(m); return !m.f.empty();
}

// glTF 2.0: .glb, or .gltf with its buffer inside or handed in (bin). The whole scene as one model.
struct js { int t = 0; double n = 0; string s; vector<js> a; vector<std::pair<string, js>> o;  // t: 0 null 1 number 2 string 3 list 4 object
  const js &operator[](const char *k) const { static const js none; for (auto &p : o) if (p.first == k) return p.second; return none; }
  const js &at(int i) const { static const js none; return i >= 0 && i < (int)a.size() ? a[i] : none; } int i(int d = -1) const { return t == 1 ? (int)n : d; } double d(double v) const { return t == 1 ? n : v; } };
inline js json(const string &s, size_t &p, int deep = 0) {
  auto ws = [&] { while (p < s.size() && ((unsigned char)s[p] <= 32 || s[p] == ',' || s[p] == ':')) p++; }; js r; ws(); if (p >= s.size() || deep > 60) { p = s.size(); return r; } char c = s[p];
  if (c == '"') { r.t = 2; p++; while (p < s.size() && s[p] != '"') { if (s[p] == '\\' && p + 1 < s.size()) { p++; char e = s[p]; if (e == 'u') { r.s += (char)strtol(s.substr(p + 1, 4).c_str(), nullptr, 16); p += 4; } else r.s += e == 'n' ? '\n' : e == 't' ? '\t' : e; } else r.s += s[p]; p++; } p++; }
  else if (c == '[') { r.t = 3; p++; ws(); while (p < s.size() && s[p] != ']') { r.a.push_back(json(s, p, deep + 1)); ws(); } p++; }
  else if (c == '{') { r.t = 4; p++; ws(); while (p < s.size() && s[p] != '}') { size_t was = p; js k = json(s, p, deep + 1); ws(); r.o.emplace_back(k.s, json(s, p, deep + 1)); ws(); if (p == was) p++; } p++; }
  else if (isdigit((unsigned char)c) || c == '-') { r.t = 1; char *e; r.n = strtod(s.c_str() + p, &e); size_t q = e - s.c_str(); p = q > p ? q : p + 1; }
  else { if (c == 't') { r.t = 1; r.n = 1; } else if (c == 'f') r.t = 1; while (p < s.size() && isalpha((unsigned char)s[p])) p++; if (p < s.size() && !isalpha((unsigned char)c)) p++; }
  return r;
}
inline string unbase(const string &s, size_t p) { string o; int b = 0, n = 0; for (; p < s.size(); p++) { char c = s[p]; int v = c >= 'A' && c <= 'Z' ? c - 65 : c >= 'a' && c <= 'z' ? c - 71 : c >= '0' && c <= '9' ? c + 4 : c == '+' ? 62 : c == '/' ? 63 : -1; if (v < 0) continue; b = (b << 6 | v) & 0xFFFFFF; n += 6; if (n >= 8) { n -= 8; o += (char)(b >> n & 255); } } return o; }
inline bool read_gltf(const string &file, const string &bin, mesh &m) {
  m = mesh(); string js_text = file, blob = bin; auto u32 = [&](size_t p) { uint32_t v = 0; if (p + 4 <= file.size()) memcpy(&v, &file[p], 4); return v; };
  if (file.compare(0, 4, "glTF") == 0) { js_text.clear(); for (size_t p = 12; p + 8 <= file.size();) { size_t n = u32(p), k = u32(p + 4); if (p + 8 + n > file.size()) break; (k == 0x4E4F534A ? js_text : blob) = file.substr(p + 8, n); p += 8 + n; } }
  size_t p = 0; js g = json(js_text, p); if (g["meshes"].a.empty()) return false; vector<string> bufs; for (auto &b : g["buffers"].a) { const string &u = b["uri"].s; bufs.push_back(u.compare(0, 5, "data:") == 0 ? unbase(u, u.find(',') + 1) : blob); }
  auto view = [&](int i, size_t &at, size_t &stride) -> const string * { const js &v = g["bufferViews"].at(i); int b = v["buffer"].i(); if (b < 0 || b >= (int)bufs.size()) return nullptr; at = (size_t)v["byteOffset"].d(0); stride = (size_t)v["byteStride"].d(0); return &bufs[b]; };
  auto get = [&](int i, int want) { vector<double> o; const js &a = g["accessors"].at(i); size_t at = 0, st = 0; const string *b = view(a["bufferView"].i(), at, st); if (!b) return o; at += (size_t)a["byteOffset"].d(0); int ct = a["componentType"].i(), n = a["count"].i(0); const string &ty = a["type"].s; int c = ty == "SCALAR" ? 1 : ty == "VEC2" ? 2 : ty == "VEC3" ? 3 : 4, sz = ct == 5126 || ct == 5125 ? 4 : ct == 5123 || ct == 5122 ? 2 : 1; if (!st) st = (size_t)c * sz;
    bool nm = a["normalized"].d(0) != 0; for (int k = 0; k < n; k++) for (int j = 0; j < want; j++) { size_t q = at + k * st + j * sz; double v = 0; if (j < c && q + sz <= b->size()) { const char *z = &(*b)[q]; if (ct == 5126) { float f; memcpy(&f, z, 4); v = f; } else if (ct == 5125) { uint32_t f; memcpy(&f, z, 4); v = f; } else if (ct == 5123) { uint16_t f; memcpy(&f, z, 2); v = nm ? f / 65535.0 : f; } else if (ct == 5121) { v = nm ? (uint8_t)*z / 255.0 : (uint8_t)*z; } } else if (q + sz > b->size()) return vector<double>(); o.push_back(v); } return o; };
  mat plain; plain.name = "plain"; m.mats.push_back(plain); vector<int> img;
  for (auto &i : g["images"].a) { const string &u = i["uri"].s; string f = u; if (u.compare(0, 5, "data:") == 0) f = "\x01" + unbase(u, u.find(',') + 1); else if (u.empty()) { size_t at = 0, st = 0; int bv = i["bufferView"].i(); const string *b = view(bv, at, st); size_t n = (size_t)g["bufferViews"].at(bv)["byteLength"].d(0); f = b && at + n <= b->size() ? "\x01" + b->substr(at, n) : ""; } img.push_back(want_tex(m, f)); }
  for (auto &q : g["materials"].a) { mat x; x.name = q["name"].s; const js &r = q["pbrMetallicRoughness"], &c = r["baseColorFactor"]; auto G = [](double v) { return (uint32_t)(255 * (v <= 0.0031308 ? v * 12.92 : 1.055 * pow(v, 1 / 2.4) - 0.055) + 0.5); }; if (c.a.size() >= 3) { x.rgb = G(std::min(1.0, c.at(0).d(1))) << 16 | G(std::min(1.0, c.at(1).d(1))) << 8 | G(std::min(1.0, c.at(2).d(1))); x.alpha = c.at(3).d(1); }
    int t = r["baseColorTexture"]["index"].i(); if (t >= 0) { int k = g["textures"].at(t)["source"].i(); if (k >= 0 && k < (int)img.size()) x.tex = img[k]; } x.unlit = q["extensions"]["KHR_materials_unlit"].t == 4; m.mats.push_back(x); }
  auto place_of = [&](const js &n) { M r; const js &a = n["matrix"]; if (a.a.size() == 16) { for (int y = 0; y < 3; y++) for (int x = 0; x < 4; x++) r.a[y * 4 + x] = a.at(x * 4 + y).d(0); return r; } const js &q = n["rotation"], &t = n["translation"], &s = n["scale"]; double x = q.at(0).d(0), y = q.at(1).d(0), z = q.at(2).d(0), w = q.at(3).d(1);
    double R[9] = {1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w), 2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w), 2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)}; for (int i = 0; i < 3; i++) { for (int j = 0; j < 3; j++) r.a[i * 4 + j] = R[i * 3 + j] * s.at(j).d(1); r.a[i * 4 + 3] = t.at(i).d(0); } return r; };
  auto put = [&](int mi, const M &W) { M I = invert(W); bool flip = dot(col(W, 0), cross(col(W, 1), col(W, 2))) < 0; for (auto &pr : g["meshes"].at(mi)["primitives"].a) { if (pr["mode"].i(4) != 4) continue; auto P = get(pr["attributes"]["POSITION"].i(), 3), N = get(pr["attributes"]["NORMAL"].i(), 3), T = get(pr["attributes"]["TEXCOORD_0"].i(), 2), X = get(pr["indices"].i(), 1); int v0 = (int)m.v.size(), n0 = (int)m.n.size(), t0 = (int)m.uv.size() / 2, n = (int)P.size() / 3; if (X.empty()) for (int i = 0; i < n; i++) X.push_back(i);
      for (int i = 0; i < n; i++) m.v.push_back(mul(W, V{P[i * 3], P[i * 3 + 1], P[i * 3 + 2]})); bool hn = (int)N.size() == n * 3, ht = (int)T.size() == n * 2; if (hn) for (int i = 0; i < n; i++) { V a{N[i * 3], N[i * 3 + 1], N[i * 3 + 2]}; m.n.push_back(unit(V{I.a[0] * a.x + I.a[4] * a.y + I.a[8] * a.z, I.a[1] * a.x + I.a[5] * a.y + I.a[9] * a.z, I.a[2] * a.x + I.a[6] * a.y + I.a[10] * a.z})); } if (ht) for (int i = 0; i < n; i++) addt(m, T[i * 2], 1 - T[i * 2 + 1]);
      int mt = pr["material"].i() + 1; if (mt < 0 || mt >= (int)m.mats.size()) mt = 0; for (size_t i = 0; i + 2 < X.size(); i += 3) { tri f{}; bool good = true; for (int k = 0; k < 3; k++) { int q = (int)X[i + (flip && k ? 3 - k : k)]; if (q < 0 || q >= n) { good = false; break; } f.v[k] = v0 + q; f.n[k] = hn ? n0 + q : -1; f.t[k] = ht ? t0 + q : -1; } f.m = mt; if (good) m.f.push_back(f); } } };
  struct walk { static void go(const js &g, int i, const M &up, int deep, decltype(put) &put, decltype(place_of) &pl) { const js &n = g["nodes"].at(i); if (n.t != 4 || deep > 50) return; M w = mul(up, pl(n)); if (n["mesh"].i() >= 0) put(n["mesh"].i(), w); for (auto &c : n["children"].a) go(g, c.i(), w, deep + 1, put, pl); } };
  const js &roots = g["scenes"].at(g["scene"].i(0))["nodes"]; if (roots.a.empty()) for (size_t i = 0; i < g["meshes"].a.size(); i++) put((int)i, M()); else for (auto &r : roots.a) walk::go(g, r.i(), M(), 0, put, place_of);
  finish(m); return !m.f.empty();
}

// ---- the store: models by the hash of what they hold; a scene names them ----
struct buf { string s; size_t at = 0; void i(int32_t v) { s.append((char *)&v, 4); } void f(float v) { s.append((char *)&v, 4); } void t(const string &x) { i((int)x.size()); s += x; }
  int32_t i() { int32_t v = 0; if (at + 4 <= s.size()) memcpy(&v, &s[at], 4); at += 4; return v; } float f() { float v = 0; if (at + 4 <= s.size()) memcpy(&v, &s[at], 4); at += 4; return v; }
  string t() { int n = i(); if (n < 0 || at + n > s.size()) { at = s.size() + 1; return ""; } string x = s.substr(at, n); at += n; return x; } bool ok() const { return at <= s.size(); } };
inline string pack(const mesh &m) {
  buf b; b.s = "R3M1"; b.i(m.front_back); b.i((int)m.v.size()); for (auto &v : m.v) { b.f((float)v.x); b.f((float)v.y); b.f((float)v.z); }
  b.i((int)m.n.size()); for (auto &v : m.n) { b.f((float)v.x); b.f((float)v.y); b.f((float)v.z); }
  b.i((int)m.uv.size()); for (double v : m.uv) b.f((float)v);
  b.i((int)m.f.size()); for (auto &f : m.f) { for (int k = 0; k < 3; k++) { b.i(f.v[k]); b.i(f.t[k]); b.i(f.n[k]); } b.i(f.m); }
  b.i((int)m.mats.size()); for (auto &x : m.mats) { b.t(x.name); b.i((int)x.rgb); b.f((float)x.alpha); b.f((float)x.spec); b.f((float)x.shine); b.i(x.tex); b.i(x.unlit); }
  b.i((int)m.texs.size()); for (auto &x : m.texs) { b.t(x.file); b.i(x.w); b.i(x.h); b.s.append((const char *)x.px.data(), x.px.size() * 4); }
  return b.s;
}
inline bool unpack(const string &s, mesh &m) {
  if (s.substr(0, 4) != "R3M1") return false; buf b; b.s = s; b.at = 4; m = mesh(); m.front_back = b.i() != 0;
  auto cnt = [&](size_t each) { int n = b.i(); return n < 0 || (size_t)n * each > s.size() ? (b.at = s.size() + 1, 0) : n; };
  for (int i = 0, n = cnt(12); i < n; i++) { V v; v.x = b.f(); v.y = b.f(); v.z = b.f(); m.v.push_back(v); } for (int i = 0, n = cnt(12); i < n; i++) { V v; v.x = b.f(); v.y = b.f(); v.z = b.f(); m.n.push_back(v); }
  for (int i = 0, n = cnt(4); i < n; i++) m.uv.push_back(b.f());
  for (int i = 0, n = cnt(40); i < n; i++) { tri f; for (int k = 0; k < 3; k++) { f.v[k] = b.i(); f.t[k] = b.i(); f.n[k] = b.i(); } f.m = b.i(); m.f.push_back(f); }
  for (int i = 0, n = cnt(28); i < n; i++) { mat x; x.name = b.t(); x.rgb = (uint32_t)b.i(); x.alpha = b.f(); x.spec = b.f(); x.shine = b.f(); x.tex = b.i(); x.unlit = b.i() != 0; m.mats.push_back(x); }
  for (int i = 0, n = cnt(12); i < n && b.ok(); i++) { tex x; x.file = b.t(); x.w = b.i(); x.h = b.i(); size_t z = x.w < 0 || x.h < 0 || x.w > 16384 || x.h > 16384 ? s.size() + 1 : (size_t)x.w * x.h; if (z * 4 > s.size() || b.at + z * 4 > s.size()) return false; x.px.resize(z); if (z) memcpy(x.px.data(), &s[b.at], z * 4); b.at += z * 4; m.texs.push_back(x); }
  if (!b.ok()) return false;
  for (auto &f : m.f) { if (f.m < 0 || f.m >= (int)m.mats.size()) return false; for (int k = 0; k < 3; k++) if (f.v[k] < 0 || f.v[k] >= (int)m.v.size() || f.t[k] >= (int)m.uv.size() / 2 || f.n[k] < 0 || f.n[k] >= (int)m.n.size()) return false; }
  for (auto &x : m.mats) if (x.tex >= (int)m.texs.size()) return false;
  finish(m); return true;
}
inline string hash(const string &s) { uint64_t h = 1469598103934665603ull; for (unsigned char c : s) { h ^= c; h *= 1099511628211ull; } char t[20]; snprintf(t, sizeof t, "%016llx", (unsigned long long)h); return t; }
inline std::map<string, std::shared_ptr<mesh>> &store() { static std::map<string, std::shared_ptr<mesh>> s; return s; }
inline string keep(mesh &m) { string id = hash(pack(m)); store()[id] = std::make_shared<mesh>(m); return id; }
inline std::map<int, tex> &pics() { static std::map<int, tex> p; return p; }  // DRAW layers used as pictures, by id
inline std::map<int, int> &pic_ver() { static std::map<int, int> p; return p; }

// ---- the scene -------------------------------------------------------------
enum { MODEL, LIGHT, EMPTY };
enum { PX, PY, PZ, RX, RY, RZ, SX, SY, SZ, VISIBLE, PARENT, KIND, COLOR, SHADE, SPEC, BULB, POWER, PICTURE, LAYER, DEPTH, NF };  // a node's numbers
enum { YAW, PITCH, DIST, FOV, ORTHO, TX, TY, TZ, AMB, AMBPOW, RES, BANDS, PAL, DITHER, OUTLINE, OUTCOL, CLEAN, EDGES, SNAP, SEL, SMOOTH, SF };  // the scene's
struct key { int frame; double v[9]; int ease; };
struct node { string name, mesh, file; double f[NF]; vector<key> keys; };
struct scene { double f[SF]; vector<node> n; vector<key> cam; };
inline node fresh(int kind, const string &name) {
  node n; n.name = name; double d[NF] = {0, 0, 0, 0, 0, 0, 1, 1, 1, 1, -1, (double)kind, 0xFFFFFF, 2, 0, 0, 1, 1, 0, 0.1}; memcpy(n.f, d, sizeof d); return n;
}
inline scene blank() {
  scene s; double d[SF] = {30, 25, 4, 35, 0, 0, 0.5, 0, 0xFFFFFF, 0.35, 1, 0, 0, 0, 0, 0, 1, 40, 0, -1, 0}; memcpy(s.f, d, sizeof d);
  node l = fresh(LIGHT, "SUN"); l.f[PX] = 2; l.f[PY] = 4; l.f[PZ] = 3; l.f[POWER] = 0.8; s.n.push_back(l); return s;
}
inline const char *NN[NF] = {"px", "py", "pz", "rx", "ry", "rz", "sx", "sy", "sz", "visible", "parent", "kind", "color", "shade", "spec", "point", "power", "picture", "layer", "depth"};
inline const char *SN[SF] = {"yaw", "pitch", "dist", "fov", "ortho", "tx", "ty", "tz", "ambient", "ambpower", "res", "bands", "palette", "dither", "outline", "outcolor", "clean", "edges", "snap", "sel", "aa"};
inline string num(double v) { char t[40]; snprintf(t, sizeof t, "%.6g", fabs(v) < 5e-7 ? 0.0 : v); if (fabs(v) >= 1e5 && v == floor(v)) snprintf(t, sizeof t, "%.0f", v); return t; }
inline string esc(const string &s) { string o; for (unsigned char c : s) if (c <= 32 || c == '%' || c == '=') { char t[4]; snprintf(t, sizeof t, "%%%02X", c); o += t; } else o += (char)c; return o; }
inline string unesc(const string &s) { string o; for (size_t i = 0; i < s.size(); i++) if (s[i] == '%' && i + 2 < s.size() + 0) { o += (char)strtol(s.substr(i + 1, 2).c_str(), nullptr, 16); i += 2; } else o += s[i]; return o; }
inline string keys_text(const vector<key> &ks) { string o; for (auto &k : ks) { o += " key=" + num(k.frame) + "," + num(k.ease); for (double v : k.v) o += "," + num(v); } return o; }
inline string text(const scene &s) {
  scene z = blank(); string o = "DRAW3D 1\nscene"; for (int i = 0; i < SF; i++) if (i != SEL && s.f[i] != z.f[i]) o += string(" ") + SN[i] + "=" + num(s.f[i]);
  o += keys_text(s.cam) + "\n";
  for (auto &n : s.n) { node d = fresh(0, ""); o += "node name=" + esc(n.name); if (!n.mesh.empty()) o += " mesh=" + esc(n.mesh); if (!n.file.empty()) o += " file=" + esc(n.file); for (int i = 0; i < NF; i++) if (n.f[i] != d.f[i]) o += string(" ") + NN[i] + "=" + num(n.f[i]); o += keys_text(n.keys) + "\n"; }
  return o;
}
inline bool parse(const string &t, scene &s) {
  size_t at = 0; string l; if (!line(t, at, l) || l.compare(0, 6, "DRAW3D")) return false; s = blank(); s.n.clear();
  while (line(t, at, l)) {
    auto w = words(l); if (w.empty()) continue; bool sc = w[0] == "scene"; if (!sc && w[0] != "node") continue; if (!sc) s.n.push_back(fresh(0, ""));
    for (size_t i = 1; i < w.size(); i++) {
      size_t e = w[i].find('='); if (e == string::npos) continue; string k = w[i].substr(0, e), v = w[i].substr(e + 1); double d = atof(v.c_str()); if (!(fabs(d) < 1e12)) d = 0;
      if (k == "key") { key q{}; const char *p = v.c_str(); double x[11] = {0}; for (int j = 0; j < 11 && *p; j++) { x[j] = atof(p); while (*p && *p != ',') p++; if (*p) p++; } q.frame = (int)x[0]; q.ease = (int)x[1]; for (int j = 0; j < 9; j++) q.v[j] = x[j + 2]; (sc ? s.cam : s.n.back().keys).push_back(q); }
      else if (sc) { for (int j = 0; j < SF; j++) if (k == SN[j]) s.f[j] = d; }
      else if (k == "name") s.n.back().name = unesc(v); else if (k == "mesh") s.n.back().mesh = unesc(v); else if (k == "file") s.n.back().file = unesc(v);
      else for (int j = 0; j < NF; j++) if (k == NN[j]) s.n.back().f[j] = d;
    }
  }
  int c = (int)s.n.size(); for (int i = 0; i < c; i++) { int p = i, g = 0; while (p >= 0 && p < c && g++ <= c) p = (int)s.n[p].f[PARENT]; if (g > c || (int)s.n[i].f[PARENT] >= c) s.n[i].f[PARENT] = -1; }
  return true;
}
// the nine numbers at frame fr, between keys
inline double eased(double t, int e) { return e == 1 ? t * t : e == 2 ? t * (2 - t) : e == 3 ? t * t * (3 - 2 * t) : e == 4 ? 0 : t; }  // LINEAR IN OUT IN+OUT HOLD
inline void at_frame(const vector<key> &ks, double fr, const double *own, double *v) {
  memcpy(v, own, 9 * sizeof(double)); if (ks.empty()) return; if (fr <= ks[0].frame) { memcpy(v, ks[0].v, 9 * sizeof(double)); return; }
  for (size_t i = 0; i + 1 < ks.size(); i++) if (fr < ks[i + 1].frame) { double t = eased((fr - ks[i].frame) / std::max(1, ks[i + 1].frame - ks[i].frame), ks[i].ease); for (int j = 0; j < 9; j++) v[j] = ks[i].v[j] + (ks[i + 1].v[j] - ks[i].v[j]) * t; return; }
  memcpy(v, ks.back().v, 9 * sizeof(double));
}
inline void set_key(vector<key> &ks, int fr, const double *v, int ease) { for (auto &k : ks) if (k.frame == fr) { memcpy(k.v, v, sizeof k.v); k.ease = ease; return; } key k; k.frame = fr; k.ease = ease; memcpy(k.v, v, sizeof k.v); ks.insert(std::upper_bound(ks.begin(), ks.end(), k, [](const key &a, const key &b) { return a.frame < b.frame; }), k); }
inline M world(const scene &s, int i, double fr) { double v[9]; at_frame(s.n[i].keys, fr, s.n[i].f, v); M m = place(v); int p = (int)s.n[i].f[PARENT]; return p >= 0 ? mul(world(s, p, fr), m) : m; }
inline bool shown(const scene &s, int i) { for (; i >= 0; i = (int)s.n[i].f[PARENT]) if (s.n[i].f[VISIBLE] == 0) return false; return true; }

// ---- the camera ------------------------------------------------------------
struct view { V eye, right, up, fwd; double k, cx, cy; bool ortho; double dist; };  // k: pixels a unit at distance 1 (ortho: a unit)
inline view look(const scene &s, double fr, double w, double h, double turn = 0) {
  double own[9] = {s.f[YAW], s.f[PITCH], s.f[DIST], s.f[FOV], s.f[TX], s.f[TY], s.f[TZ], 0, 0}, v[9]; at_frame(s.cam, fr, own, v); double yaw = v[0] + turn, sy = sn(yaw), cy = cs(yaw), sp = sn(v[1]), cp = cs(v[1]);
  view q; q.dist = std::max(0.01, v[2]); V back{sy * cp, sp, cy * cp}, t{v[4], v[5], v[6]}; q.eye = t + back * q.dist; q.fwd = back * -1; q.right = {cy, 0, -sy}; q.up = cross(q.right, q.fwd) * 1;
  double half = tan(std::max(1.0, std::min(150.0, v[3])) / 2 * RAD); q.ortho = s.f[ORTHO] != 0; q.k = h / 2 / half; if (q.ortho) q.k /= q.dist; q.cx = w / 2; q.cy = h / 2; return q;
}
inline V see(const view &q, V p) { V d = p - q.eye; return {dot(d, q.right), dot(d, q.up), dot(d, q.fwd)}; }  // camera space: z = ahead
inline V onto(const view &q, V c) { double k = q.ortho ? q.k : q.k / std::max(1e-6, c.z); return {q.cx + c.x * k, q.cy - c.y * k, c.z}; }

// ---- rendering -------------------------------------------------------------
struct frame { int w = 0, h = 0; vector<uint32_t> px; vector<float> z; vector<int> id; vector<int8_t> nx, ny, nz; };
inline std::shared_ptr<mesh> mesh_of(const node &n) {
  if (n.mesh == "board") {
    static std::map<string, std::shared_ptr<mesh>> made; int l = (int)n.f[LAYER]; auto p = pics().find(l); if (p == pics().end()) return nullptr;
    string k = num(l) + " " + num(pic_ver()[l]) + " " + num(n.f[DEPTH]); auto f = made.find(k); if (f != made.end()) return f->second; if (made.size() > 32) made.clear(); return made[k] = std::make_shared<mesh>(board(p->second, n.f[DEPTH]));
  }
  auto f = store().find(n.mesh); if (f != store().end()) return f->second;
  for (const char *k : {"cube", "sphere", "cylinder", "cone", "plane", "torus"}) if (n.mesh == k) { auto m = std::make_shared<mesh>(shape(k)); store()[k] = m; return m; }
  return nullptr;
}
struct lamp { bool point; V p; double r, g, b; };
struct corner { V c, w, n; double u, v; };  // camera, world, normal, picture
inline uint32_t sample(const tex &t, double u, double v) { u -= floor(u); v -= floor(v); int x = std::min(t.w - 1, (int)(u * t.w)), y = std::min(t.h - 1, (int)((1 - v) * t.h)); if (y < 0) y = 0; return t.px[(size_t)y * t.w + x]; }
// the scene at frame fr, w x h pixels, the camera turned turn degrees round (sprite sheets)
inline void draw(const scene &s, double fr, int w, int h, double turn, frame &o) {
  o.w = w; o.h = h; size_t N = (size_t)w * h; o.px.assign(N, 0); o.z.assign(N, 1e30f); o.id.assign(N, -1); o.nx.assign(N, 0); o.ny.assign(N, 0); o.nz.assign(N, 0);
  view q = look(s, fr, w, h, turn); vector<lamp> L; int bands = (int)s.f[BANDS]; uint32_t ac = (uint32_t)s.f[AMB]; double ap = s.f[AMBPOW] / 255, amb[3] = {(ac >> 16 & 255) * ap, (ac >> 8 & 255) * ap, (ac & 255) * ap};
  for (size_t i = 0; i < s.n.size(); i++) if (s.n[i].f[KIND] == LIGHT && shown(s, (int)i)) { uint32_t c = (uint32_t)s.n[i].f[COLOR]; double k = s.n[i].f[POWER] / 255; V p = col(world(s, (int)i, fr), 3); L.push_back({s.n[i].f[BULB] != 0, s.n[i].f[BULB] != 0 ? p : unit(p), (c >> 16 & 255) * k, (c >> 8 & 255) * k, (c & 255) * k}); }
  for (size_t i = 0; i < s.n.size(); i++) {
    const node &n = s.n[i]; if (n.f[KIND] != MODEL || !shown(s, (int)i)) continue; auto mp = mesh_of(n); if (!mp) continue; const mesh &m = *mp;
    M W = world(s, (int)i, fr), I = invert(W); bool flip = dot(col(W, 0), cross(col(W, 1), col(W, 2))) < 0; int shade = (int)n.f[SHADE]; uint32_t nc = (uint32_t)n.f[COLOR]; const tex *lt = nullptr;
    if (n.f[PICTURE] == 2 || n.mesh == "board") { auto p = pics().find((int)n.f[LAYER]); if (p != pics().end() && p->second.w > 0) lt = &p->second; }
    auto turnn = [&](V a) { return unit(V{I.a[0] * a.x + I.a[4] * a.y + I.a[8] * a.z, I.a[1] * a.x + I.a[5] * a.y + I.a[9] * a.z, I.a[2] * a.x + I.a[6] * a.y + I.a[10] * a.z}); };
    vector<V> wv(m.v.size()), cv(m.v.size()), wn(m.n.size()); for (size_t k = 0; k < m.v.size(); k++) { wv[k] = mul(W, m.v[k]); cv[k] = see(q, wv[k]); } if (shade == 2) for (size_t k = 0; k < m.n.size(); k++) wn[k] = turnn(m.n[k]);
    for (auto &f : m.f) {
      V fn = unit(cross(wv[f.v[1]] - wv[f.v[0]], wv[f.v[2]] - wv[f.v[0]])); if (flip) fn = fn * -1; const mat &mt = m.mats[f.m]; const tex *t = lt ? lt : n.f[PICTURE] == 1 && mt.tex >= 0 && m.texs[mt.tex].w > 0 ? &m.texs[mt.tex] : nullptr;
      if (mt.alpha < 0.5) continue; corner c[4]; int cn = 0, in = 0; const double nearz = q.ortho ? -1e9 : 0.02; corner a[3];
      for (int k = 0; k < 3; k++) { a[k].c = cv[f.v[k]]; a[k].w = wv[f.v[k]]; a[k].n = shade == 2 ? wn[f.n[k]] : fn; a[k].u = f.t[k] >= 0 ? m.uv[f.t[k] * 2] : 0; a[k].v = f.t[k] >= 0 ? m.uv[f.t[k] * 2 + 1] : 0; in += a[k].c.z >= nearz; }
      if (!in) continue;
      for (int k = 0; k < 3; k++) { const corner &A = a[k], &B = a[(k + 1) % 3]; bool ia = A.c.z >= nearz, ib = B.c.z >= nearz; if (ia) c[cn++] = A; if (ia != ib) { double r = (nearz - A.c.z) / (B.c.z - A.c.z); corner &z = c[cn++]; z.c = A.c + (B.c - A.c) * r; z.w = A.w + (B.w - A.w) * r; z.n = A.n + (B.n - A.n) * r; z.u = A.u + (B.u - A.u) * r; z.v = A.v + (B.v - A.v) * r; } }
      bool back = dot(fn, q.ortho ? q.fwd : a[0].w - q.eye) > 0; double br = (mt.rgb >> 16 & 255) * (nc >> 16 & 255) / 255.0, bg = (mt.rgb >> 8 & 255) * (nc >> 8 & 255) / 255.0, bb = (mt.rgb & 255) * (nc & 255) / 255.0, sp = std::max(mt.spec, n.f[SPEC]);
      for (int e = 2; e < cn; e++) {
        const corner *p[3] = {&c[0], &c[e - 1], &c[e]}; V x[3]; for (int k = 0; k < 3; k++) x[k] = onto(q, p[k]->c);
        double area = (x[1].x - x[0].x) * (x[2].y - x[0].y) - (x[1].y - x[0].y) * (x[2].x - x[0].x); if (fabs(area) < 1e-9) continue; if (area < 0) { std::swap(p[1], p[2]); std::swap(x[1], x[2]); area = -area; }
        double fx0 = std::min({x[0].x, x[1].x, x[2].x}), fx1 = std::max({x[0].x, x[1].x, x[2].x}), fy0 = std::min({x[0].y, x[1].y, x[2].y}), fy1 = std::max({x[0].y, x[1].y, x[2].y});
        int x0 = (int)std::max(0.0, floor(fx0)), x1 = (int)std::min(w - 1.0, ceil(fx1)), y0 = (int)std::max(0.0, floor(fy0)), y1 = (int)std::min(h - 1.0, ceil(fy1));
        double iz[3]; for (int k = 0; k < 3; k++) iz[k] = q.ortho ? 1 : 1 / p[k]->c.z; auto edge = [&](int A, int B, double X, double Y) { return (x[B].x - x[A].x) * (Y - x[A].y) - (x[B].y - x[A].y) * (X - x[A].x); };
        auto tl = [&](int A, int B) { double dy = x[B].y - x[A].y, dx = x[B].x - x[A].x; return dy < 0 || (dy == 0 && dx > 0); }; bool T0 = tl(1, 2), T1 = tl(2, 0), T2 = tl(0, 1);
        for (int Y = y0; Y <= y1; Y++) for (int X = x0; X <= x1; X++) {
          double e0 = edge(1, 2, X + 0.5, Y + 0.5), e1 = edge(2, 0, X + 0.5, Y + 0.5), e2 = edge(0, 1, X + 0.5, Y + 0.5); if (e0 < 0 || e1 < 0 || e2 < 0 || (e0 == 0 && !T0) || (e1 == 0 && !T1) || (e2 == 0 && !T2)) continue;
          double b0 = e0 / area * iz[0], b1 = e1 / area * iz[1], b2 = e2 / area * iz[2], sum = b0 + b1 + b2; b0 /= sum; b1 /= sum; b2 /= sum; double z = b0 * p[0]->c.z + b1 * p[1]->c.z + b2 * p[2]->c.z; size_t at = (size_t)Y * w + X; if (z >= o.z[at] - 1e-6) continue;
          double r = br, g = bg, b = bb; if (t) { uint32_t tc = sample(*t, b0 * p[0]->u + b1 * p[1]->u + b2 * p[2]->u, b0 * p[0]->v + b1 * p[1]->v + b2 * p[2]->v); if ((tc >> 24) < 128) continue; r = r * (tc >> 16 & 255) / 255; g = g * (tc >> 8 & 255) / 255; b = b * (tc & 255) / 255; }
          V nn = shade == 2 ? unit(p[0]->n * b0 + p[1]->n * b1 + p[2]->n * b2) : fn; if (back) nn = nn * -1; if (shade == 2 && back && dot(nn, fn) > 0) nn = nn * -1;
          if (shade && !mt.unlit) {
            V wp = p[0]->w * b0 + p[1]->w * b1 + p[2]->w * b2; double lr = 0, lg = 0, lb = 0, hi = 0;
            for (auto &q2 : L) { V d = q2.point ? q2.p - wp : q2.p; double fall = 1; if (q2.point) { double dl = len(d); d = d * (1 / std::max(1e-6, dl)); fall = 1 / (1 + dl * dl / 9); } double k = dot(nn, d); if (k <= 0) continue; lr += q2.r * k * fall; lg += q2.g * k * fall; lb += q2.b * k * fall;
              if (sp > 0) { V hv = unit(d + (q.ortho ? q.fwd * -1 : unit(q.eye - wp))); double sv = pow(std::max(0.0, dot(nn, hv)), mt.shine) * sp * fall; hi = std::max(hi, sv); } }
            if (bands > 1) { double top = std::max({lr, lg, lb}); if (top > 1e-9) { double lv = std::min(1.0, top), st = std::min(bands - 1.0, floor(lv * bands)) / (bands - 1) / top; lr *= st; lg *= st; lb *= st; } hi = hi > 0.5 ? 0.6 : 0; }
            r = r * (amb[0] + lr) + 255 * hi; g = g * (amb[1] + lg) + 255 * hi; b = b * (amb[2] + lb) + 255 * hi;
          }
          auto C = [](double v) { return (uint32_t)(v <= 0 ? 0 : v >= 255 ? 255 : v + 0.5); }; o.px[at] = 0xFF000000u | C(r) << 16 | C(g) << 8 | C(b); o.z[at] = (float)z; o.id[at] = (int)i; o.nx[at] = (int8_t)(nn.x * 127); o.ny[at] = (int8_t)(nn.y * 127); o.nz[at] = (int8_t)(nn.z * 127);
        }
      }
    }
  }
}
// what makes it pixel art: palette + dither, then the outline (1 around it, 2 its own edge, 3 its edge and the edges within)
inline void lab(uint32_t c, double *o) { auto L = [](double v) { v /= 255; return v <= 0.04045 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4); }; double r = L(c >> 16 & 255), g = L(c >> 8 & 255), b = L(c & 255), l = cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b), m = cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b), s = cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b); o[0] = 0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s; o[1] = 1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s; o[2] = 0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s; }
// k: how many pixels of o make one of the picture (anti-aliasing): the pattern and the line are that big
inline void post(const scene &s, frame &o, const vector<uint32_t> &pal, int kk = 1) {
  int w = o.w, h = o.h; double dith = s.f[DITHER] / 100;
  if (s.f[PAL] != 0 && !pal.empty()) {
    static const int B[16] = {0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5}; vector<double> pl(pal.size() * 3); for (size_t i = 0; i < pal.size(); i++) lab(pal[i], &pl[i * 3]); std::map<uint32_t, uint32_t> memo; double amp = dith * 256 / std::max(2.0, cbrt((double)pal.size()));
    for (size_t i = 0; i < o.px.size(); i++) { uint32_t c = o.px[i]; if (!c) continue; int x = (int)(i % w) / kk, y = (int)(i / w) / kk; if (dith > 0) { double d = (B[(y & 3) * 4 + (x & 3)] / 16.0 - 0.46875) * amp; auto C = [&](int sh) { double v = (c >> sh & 255) + d; return (uint32_t)(v < 0 ? 0 : v > 255 ? 255 : v) << sh; }; c = 0xFF000000u | C(16) | C(8) | C(0); }
      auto f = memo.find(c); if (f == memo.end()) { double q[3], bd = 1e9; lab(c, q); uint32_t best = 0; for (size_t k = 0; k < pal.size(); k++) { double d = 0; for (int j = 0; j < 3; j++) d += (q[j] - pl[k * 3 + j]) * (q[j] - pl[k * 3 + j]); if (d < bd) { bd = d; best = pal[k]; } } f = memo.emplace(c, 0xFF000000u | best).first; } o.px[i] = f->second; }
  }
  int mode = (int)s.f[OUTLINE]; if (mode < 1) return; vector<char> e(o.px.size(), 0); double lim = cs(std::max(1.0, s.f[EDGES]));
  auto id = [&](int x, int y) { return x < 0 || y < 0 || x >= w || y >= h ? -1 : o.id[(size_t)y * w + x]; };
  for (int y = 0; y < h; y++) for (int x = 0; x < w; x++) {
    size_t i = (size_t)y * w + x; bool in = o.id[i] >= 0; const int D[4][2] = {{1, 0}, {0, 1}, {-1, 0}, {0, -1}};
    for (auto &d : D) { int n = id(x + d[0], y + d[1]); if (mode == 1) { if (!in && n >= 0) e[i] = 1; continue; } if (!in) break; if (n < 0) { e[i] = 1; continue; } if (mode != 3) continue; size_t j = i + d[1] * w + d[0];
      // between two things the one in front has the line; on one thing, where the surface turns
      if (n != o.id[i]) { if (o.z[i] < o.z[j]) e[i] = 1; } else if (d[0] + d[1] > 0) { double k = (o.nx[i] * o.nx[j] + o.ny[i] * o.ny[j] + o.nz[i] * o.nz[j]) / 16129.0; if (k < lim) e[i] = 1; } }
  }
  for (int g = 1; g < kk; g++) {  // the line as wide as one pixel of the picture
    vector<char> was = e; for (int y = 0; y < h; y++) for (int x = 0; x < w; x++) { size_t i = (size_t)y * w + x; if (was[i] || (mode == 1) == (o.id[i] >= 0)) continue; const int D[4][2] = {{1, 0}, {0, 1}, {-1, 0}, {0, -1}}; for (auto &d : D) { int X = x + d[0], Y = y + d[1]; if (X < 0 || Y < 0 || X >= w || Y >= h) continue; size_t j = (size_t)Y * w + X; if (was[j] && o.id[j] == o.id[i]) { e[i] = 1; break; } } }
  }
  if (kk == 1 && s.f[CLEAN] != 0) for (int y = 1; y < h - 1; y++) for (int x = 1; x < w - 1; x++) {  // a line one pixel thin: the elbow of an L goes
    size_t i = (size_t)y * w + x; if (!e[i]) continue; int l = e[i - 1], r = e[i + 1], u = e[i - w], d = e[i + w]; if (l + r != 1 || u + d != 1) continue; int dx = l ? -1 : 1, dy = u ? -1 : 1; if (!e[i + dy * w + dx] && !e[i - dx + dy * w] && !e[i + dx - dy * w]) e[i] = 0;
  }
  uint32_t c = 0xFF000000u | (uint32_t)s.f[OUTCOL]; for (size_t i = 0; i < e.size(); i++) if (e[i]) o.px[i] = c;
}

// ---- what DRAW works on ----------------------------------------------------
inline scene &S() { static scene s = blank(); return s; }
inline frame &F() { static frame f; return f; }
inline mesh &in() { static mesh m; return m; }
inline string &ans() { static string s; return s; }
inline vector<uint32_t> &pal() { static vector<uint32_t> p; return p; }
inline bool &only() { static bool b; return b; }   // PALETTE ONLY: a mixed pixel is a color of the palette
inline bool &quick() { static bool b; return b; }  // no anti-aliasing for now
inline uint32_t closest(uint32_t c) { double q[3], p[3], bd = 1e9; lab(c, q); uint32_t best = c; for (uint32_t k : pal()) { lab(k, p); double d = 0; for (int j = 0; j < 3; j++) d += (q[j] - p[j]) * (q[j] - p[j]); if (d < bd) { bd = d; best = 0xFF000000u | k; } } return best; }
// H (n times as big) averaged into f (toPal: mixed pixels in palette colors, solid or clear; any: also those of one thing); f's things are those in the middle of each pixel
inline void shrink(const frame &H, int n, bool toPal, bool any, frame &f) {
  int w = H.w / n, h = H.h / n; f.w = w; f.h = h; f.px.assign((size_t)w * h, 0); f.id.assign((size_t)w * h, -1); std::map<uint32_t, uint32_t> memo;
  for (int y = 0; y < h; y++) for (int x = 0; x < w; x++) {
    int r = 0, g = 0, b = 0, c = 0; uint32_t first = H.px[(size_t)y * n * H.w + x * n]; bool same = true; f.id[(size_t)y * w + x] = H.id[(size_t)(y * n + n / 2) * H.w + x * n + n / 2]; int id0 = H.id[(size_t)y * n * H.w + x * n];
    for (int j = 0; j < n; j++) for (int i = 0; i < n; i++) { size_t at = (size_t)(y * n + j) * H.w + x * n + i; uint32_t p = H.px[at]; if (p != first && (any || !p || !first || H.id[at] != id0)) same = false; if (!p) continue; c++; r += p >> 16 & 255; g += p >> 8 & 255; b += p & 255; }
    if (!c) continue; auto D = [&](int v) { return (uint32_t)((v + c / 2) / c); }; uint32_t p = D(r) << 16 | D(g) << 8 | D(b), a = (uint32_t)((c * 255 + n * n / 2) / (n * n)); if (toPal) { if (c * 2 < n * n) continue; a = 255; }
    if (toPal && !same && !pal().empty()) { auto m = memo.find(p); if (m == memo.end()) m = memo.emplace(p, closest(p)).first; p = m->second & 0xFFFFFF; }
    f.px[(size_t)y * w + x] = a << 24 | p;
  }
}
inline bool ok(int i) { return i >= 0 && i < (int)S().n.size(); }
}

// the scene as text and back; one at a time is in memory
inline int32_t r3d_parse(const char *t, int32_t n) { return r3d::parse(std::string(t, n), r3d::S()); }
inline void r3d_new() { r3d::S() = r3d::blank(); }
inline int32_t r3d_text() { r3d::ans() = r3d::text(r3d::S()); return (int32_t)r3d::ans().size(); }  // then r3d_take
inline void r3d_take(char *o) { memcpy(o, r3d::ans().data(), r3d::ans().size()); }
inline int32_t r3d_count() { return (int32_t)r3d::S().n.size(); }
inline double r3d_get(int32_t i, int32_t f) { using namespace r3d; return i < 0 ? (f >= 0 && f < SF ? S().f[f] : 0) : ok(i) && f >= 0 && f < NF ? S().n[i].f[f] : 0; }
inline void r3d_put(int32_t i, int32_t f, double v) { using namespace r3d; if (i < 0) { if (f >= 0 && f < SF) S().f[f] = v; } else if (ok(i) && f >= 0 && f < NF) { if (f == PARENT) { int p = (int)v; for (int k = p, g = 0; k >= 0 && g < 999; g++) { if (k == i || !ok(k)) return; k = (int)S().n[k].f[PARENT]; } } S().n[i].f[f] = v; } }
inline int32_t r3d_name(int32_t i, int32_t what) { using namespace r3d; ans() = !ok(i) ? "" : what == 2 ? S().n[i].file : what ? S().n[i].mesh : S().n[i].name; return (int32_t)ans().size(); }
inline void r3d_rename(int32_t i, const char *t, int32_t n, int32_t what) { using namespace r3d; if (ok(i)) (what == 2 ? S().n[i].file : what ? S().n[i].mesh : S().n[i].name) = string(t, n); }
inline int32_t r3d_add(int32_t kind, const char *nm, int32_t nn, const char *ms, int32_t mn) { using namespace r3d; node n = fresh(kind, string(nm, nn)); n.mesh = string(ms, mn); S().n.push_back(n); return (int32_t)S().n.size() - 1; }
inline int32_t r3d_copy(int32_t i) { using namespace r3d; if (!ok(i)) return -1; node n = S().n[i]; S().n.push_back(n); return (int32_t)S().n.size() - 1; }
inline void r3d_del(int32_t i) { using namespace r3d; if (!ok(i)) return; int up = (int)S().n[i].f[PARENT]; S().n.erase(S().n.begin() + i); if (up > i) up--; for (auto &n : S().n) { int p = (int)n.f[PARENT]; if (p == i) p = up; else if (p > i) p--; n.f[PARENT] = p; } }
// a file: OBJ (mtl = the material files' text). r3d_wants pictures, r3d_give each, r3d_keep -> its id
inline int32_t r3d_obj(const char *t, int32_t n, const char *m, int32_t mn) { return r3d::read_obj(std::string(t, n), std::string(m, mn), r3d::in()); }
inline int32_t r3d_glb(const char *t, int32_t n, const char *b, int32_t bn) { return r3d::read_gltf(std::string(t, n), std::string(b, bn), r3d::in()); }  // (a wanted picture that starts with a byte 1: the picture's own bytes)
inline int32_t r3d_wants() { return (int32_t)r3d::in().texs.size(); }
inline int32_t r3d_want(int32_t i) { using namespace r3d; ans() = i >= 0 && i < (int)in().texs.size() ? in().texs[i].file : ""; return (int32_t)ans().size(); }
inline void r3d_give(int32_t i, uintptr_t p, int32_t w, int32_t h) { using namespace r3d; if (i < 0 || i >= (int)in().texs.size() || w < 1 || h < 1) return; tex &t = in().texs[i]; t.w = w; t.h = h; t.px.assign((uint32_t *)p, (uint32_t *)p + (size_t)w * h); }
inline int32_t r3d_keep() { r3d::ans() = r3d::keep(r3d::in()); return (int32_t)r3d::ans().size(); }
inline double r3d_in(int32_t what) { using namespace r3d; mesh &m = in(); double v[] = {m.lo.x, m.lo.y, m.lo.z, m.hi.x, m.hi.y, m.hi.z, (double)m.f.size(), m.front_back ? 1.0 : 0.0}; return what >= 0 && what < 8 ? v[what] : 0; }
inline int32_t r3d_faces(int32_t i) { using namespace r3d; if (!ok(i) || S().n[i].f[KIND] != MODEL) return 0; auto m = mesh_of(S().n[i]); return m ? (int32_t)m->f.size() : 0; }  // the triangles of thing i
inline int32_t r3d_has(const char *id, int32_t n) { r3d::node k; k.mesh = std::string(id, n); return r3d::mesh_of(k) != nullptr; }
inline int32_t r3d_pack(const char *id, int32_t n) { using namespace r3d; auto f = store().find(string(id, n)); ans() = f == store().end() ? "" : pack(*f->second); return (int32_t)ans().size(); }
inline int32_t r3d_unpack(const char *id, int32_t idn, const char *d, int32_t n) { using namespace r3d; mesh m; if (!unpack(string(d, n), m)) return 0; store()[string(id, idn)] = std::make_shared<mesh>(m); return 1; }
// a DRAW layer's picture for the scenes that use it; px 0 = gone. 1 = it changed
inline int32_t r3d_layer(int32_t id, uintptr_t px, int32_t w, int32_t h) {  // (what is on it: its solid pixels' box)
  using namespace r3d; if (!px) return (int32_t)pics().erase(id); const uint32_t *p = (const uint32_t *)px; int x0 = w, y0 = h, x1 = -1, y1 = -1;
  for (int y = 0; y < h; y++) for (int x = 0; x < w; x++) if ((p[(size_t)y * w + x] >> 24) >= 128) { x0 = std::min(x0, x); x1 = std::max(x1, x); y0 = std::min(y0, y); y1 = y; }
  tex n; if (x1 >= 0) { n.w = x1 - x0 + 1; n.h = y1 - y0 + 1; n.px.reserve((size_t)n.w * n.h); for (int y = y0; y <= y1; y++) n.px.insert(n.px.end(), p + (size_t)y * w + x0, p + (size_t)y * w + x1 + 1); }
  tex &t = pics()[id]; if (t.w == n.w && t.h == n.h && t.px == n.px) return 0; t = n; pic_ver()[id]++; return 1;
}
inline void r3d_palette(const char *p, int32_t n) { r3d::pal().resize(n); memcpy(r3d::pal().data(), p, (size_t)n * 4); for (auto &c : r3d::pal()) c &= 0xFFFFFF; }
// frame fr into (x, y) w x h of a 32-bit picture iw x ih
inline void r3d_render(uintptr_t img, int32_t iw, int32_t ih, int32_t x, int32_t y, int32_t w, int32_t h, double fr, double turn) {
  using namespace r3d; int k = std::max(1, (int)S().f[RES]), rw = std::max(1, (w + k - 1) / k), rh = std::max(1, (h + k - 1) / k); bool limit = S().f[PAL] != 0;
  if (S().f[SMOOTH] != 0 && !quick()) { static frame H; int n = (double)rw * rh > 1.5e6 ? 2 : 3; draw(S(), fr, rw * n, rh * n, turn, H); post(S(), H, pal(), n); shrink(H, n, limit || only(), limit, F()); }
  else { draw(S(), fr, rw, rh, turn, F()); post(S(), F(), pal()); }
  uint32_t *o = (uint32_t *)img;
  for (int j = 0; j < h; j++) for (int i = 0; i < w; i++) if (x + i >= 0 && y + j >= 0 && x + i < iw && y + j < ih) o[(size_t)(y + j) * iw + x + i] = F().px[(size_t)(j / k) * rw + i / k];
}
// the next pictures: mixed pixels in palette colors only; no anti-aliasing (while something is dragged)
inline void r3d_soft(int32_t only, int32_t quick) { r3d::only() = only != 0; r3d::quick() = quick != 0; }
inline int32_t r3d_pick(int32_t x, int32_t y) { using namespace r3d; int k = std::max(1, (int)S().f[RES]); x /= k; y /= k; return x < 0 || y < 0 || x >= F().w || y >= F().h || F().id.empty() ? -1 : F().id[(size_t)y * F().w + x]; }
// a place in the world on a w x h view: what 0 x, 1 y, 2 how far ahead
inline double r3d_at(double X, double Y, double Z, double fr, int32_t w, int32_t h, int32_t what) { using namespace r3d; view q = look(S(), fr, w, h); V p = onto(q, see(q, V{X, Y, Z})); return what == 0 ? p.x : what == 1 ? p.y : p.z; }
inline double r3d_world(int32_t i, double fr, int32_t what) { using namespace r3d; if (!ok(i)) return 0; M m = world(S(), i, fr); return what >= 0 && what < 12 ? m.a[what] : 0; }
// the box of node i and its children in the world: 0 - 2 low, 3 - 5 high
inline double r3d_box(int32_t i, double fr, int32_t what) {
  using namespace r3d; V lo{1e30, 1e30, 1e30}, hi{-1e30, -1e30, -1e30}; for (int k = 0; k < (int)S().n.size(); k++) { int p = k; if (i >= 0) while (p >= 0 && p != i) p = (int)S().n[p].f[PARENT]; if (i >= 0 && p != i) continue; if (S().n[k].f[KIND] != MODEL) continue; auto m = mesh_of(S().n[k]); if (!m) continue; M w = world(S(), k, fr);
    for (int c = 0; c < 8; c++) { V q = mul(w, V{c & 1 ? m->hi.x : m->lo.x, c & 2 ? m->hi.y : m->lo.y, c & 4 ? m->hi.z : m->lo.z}); lo = {std::min(lo.x, q.x), std::min(lo.y, q.y), std::min(lo.z, q.z)}; hi = {std::max(hi.x, q.x), std::max(hi.y, q.y), std::max(hi.z, q.z)}; } }
  if (lo.x > hi.x) { lo = hi = ok(i) ? col(world(S(), i, fr), 3) : V{}; } double v[] = {lo.x, lo.y, lo.z, hi.x, hi.y, hi.z}; return what >= 0 && what < 6 ? v[what] : 0;
}
// node i moved by a drag of (dx, dy) px on a w x h view: axes 1 x, 2 y, 4 z (one: along it as seen; two: on that plane; 7 or 0: with the screen); snap: world units, 0 none. v = its numbers when the drag began
inline void r3d_drag(int32_t i, double fr, int32_t w, int32_t h, int32_t axes, double dx, double dy, double snap, const char *v0) {
  using namespace r3d; if (!ok(i)) return; double v[9]; memcpy(v, v0, sizeof v); int up = (int)S().n[i].f[PARENT]; M P; if (up >= 0) P = world(S(), up, fr); view q = look(S(), fr, w, h); V at = mul(P, V{v[0], v[1], v[2]}), c = see(q, at); double k = q.ortho ? q.k : q.k / std::max(0.05, c.z); V d{};
  V A[3] = {{1, 0, 0}, {0, 1, 0}, {0, 0, 1}}; int one = axes == 1 ? 0 : axes == 2 ? 1 : axes == 4 ? 2 : -1;
  auto seen = [&](V a) { V s = onto(q, see(q, at + a * 0.01)), o = onto(q, c); return V{(s.x - o.x) * 100, (s.y - o.y) * 100, 0}; };
  if (one >= 0) { V s = seen(A[one]); double l = s.x * s.x + s.y * s.y; double t = l > 1e-6 ? (dx * s.x + dy * s.y) / l : 0; if (l < k * k * 0.01) t = -dy / k; d = A[one] * t; }
  else if (axes == 3 || axes == 5 || axes == 6) { V a = A[axes & 1 ? 0 : 1], b = A[axes & 4 ? 2 : 1], sa = seen(a), sb = seen(b); double det = sa.x * sb.y - sa.y * sb.x; if (fabs(det) > 1e-6) d = a * ((dx * sb.y - dy * sb.x) / det) + b * ((sa.x * dy - sa.y * dx) / det); }
  else d = q.right * (dx / k) + q.up * (-dy / k);
  if (snap > 0) { auto R = [&](double p, double m) { return fabs(m) < 1e-9 ? 0 : floor((p + m) / snap + 0.5) * snap - p; }; d = {R(at.x, d.x), R(at.y, d.y), R(at.z, d.z)}; }
  V n = mul(invert(P), at + d); S().n[i].f[PX] = n.x; S().n[i].f[PY] = n.y; S().n[i].f[PZ] = n.z;
}
// keep what stands in the world where it is when its parent changes
inline void r3d_reparent(int32_t i, int32_t p, double fr) { using namespace r3d; if (!ok(i)) return; M w = world(S(), i, fr); r3d_put(i, PARENT, p); int now = (int)S().n[i].f[PARENT]; if (now >= 0) w = mul(invert(world(S(), now, fr)), w); unplace(w, S().n[i].f); for (int k = 3; k < 9; k++) S().n[i].f[k] = round(S().n[i].f[k] * 1e4) / 1e4; }
// turned by deg round a world axis (0 x, 1 y, 2 z, 3 = into the screen), from the numbers v0
inline void r3d_turn(int32_t i, double fr, int32_t axis, double deg, const char *v0) {
  using namespace r3d; if (!ok(i)) return; double v[9]; memcpy(v, v0, sizeof v); int up = (int)S().n[i].f[PARENT]; M P; if (up >= 0) P = world(S(), up, fr); M w = mul(P, place(v)); V o = col(w, 3), a = axis == 0 ? V{1, 0, 0} : axis == 1 ? V{0, 1, 0} : axis == 2 ? V{0, 0, 1} : look(S(), fr, 100, 100).fwd * -1; double c = cs(deg), s = sn(deg); M r;
  double R[9] = {c + a.x * a.x * (1 - c), a.x * a.y * (1 - c) - a.z * s, a.x * a.z * (1 - c) + a.y * s, a.y * a.x * (1 - c) + a.z * s, c + a.y * a.y * (1 - c), a.y * a.z * (1 - c) - a.x * s, a.z * a.x * (1 - c) - a.y * s, a.z * a.y * (1 - c) + a.x * s, c + a.z * a.z * (1 - c)};
  for (int y = 0; y < 3; y++) for (int x = 0; x < 3; x++) r.a[y * 4 + x] = R[y * 3 + x]; V t = o - dir(r, o); r.a[3] = t.x; r.a[7] = t.y; r.a[11] = t.z; w = mul(invert(P), mul(r, w)); double n[9]; unplace(w, n); for (int k = 3; k < 6; k++) S().n[i].f[k] = round(n[k] * 1e4) / 1e4;
}
// keys: i = -1 the camera. r3d_key what 0 count, 1 the k-th's frame, 2 its ease
inline int32_t r3d_key(int32_t i, int32_t k, int32_t what) { using namespace r3d; auto &v = ok(i) ? S().n[i].keys : S().cam; return what == 0 ? (int)v.size() : k < 0 || k >= (int)v.size() ? -1 : what == 1 ? v[k].frame : v[k].ease; }
inline void r3d_key_cam(double *v) { using namespace r3d; const int K[] = {YAW, PITCH, DIST, FOV, TX, TY, TZ}; for (int j = 0; j < 7; j++) v[j] = S().f[K[j]]; v[7] = v[8] = 0; }
inline void r3d_key_set(int32_t i, int32_t fr, int32_t ease) { using namespace r3d; if (ok(i)) set_key(S().n[i].keys, fr, S().n[i].f, ease); else { double v[9]; r3d_key_cam(v); set_key(S().cam, fr, v, ease); } }
inline void r3d_key_del(int32_t i, int32_t fr) { using namespace r3d; auto &v = ok(i) ? S().n[i].keys : S().cam; for (size_t k = 0; k < v.size(); k++) if (v[k].frame == fr) { v.erase(v.begin() + k); return; } }
// the numbers of frame fr become the ones that are edited (what a move starts from); a node with keys only
inline void r3d_go(double fr) { using namespace r3d; for (auto &n : S().n) if (!n.keys.empty()) { double v[9]; at_frame(n.keys, fr, n.f, v); memcpy(n.f, v, sizeof v); } if (!S().cam.empty()) { double own[9], v[9]; r3d_key_cam(own); at_frame(S().cam, fr, own, v); const int K[] = {YAW, PITCH, DIST, FOV, TX, TY, TZ}; for (int j = 0; j < 7; j++) S().f[K[j]] = v[j]; } }
