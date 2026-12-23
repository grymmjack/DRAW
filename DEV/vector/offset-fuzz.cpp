// Random strokes through native/vector_offset.h: round ones against the distance to the line, straight
// ones with any ends / corners / dashes against native/vector_geom.h's strokes. Build + run:
//   g++ -O2 -Wall -Wextra -o /tmp/of DEV/vector/offset-fuzz.cpp && /tmp/of 300 [first seed]
#include "../../native/vector_offset.h"
#include "../../native/vector_geom.h"
#include <random>
#include <chrono>
using namespace std;
typedef vector<vector<vbool::P>> Flat;
static Flat flat(const string &d, vector<bool> &shut) {
    vector<voff::Line> l; voff::read(d.data(), d.size(), l); Flat o;
    for (auto &q : l) { if (q.v.empty()) continue; shut.push_back(q.closed); o.push_back({q.v.empty() ? q.dot : q.v[0].a}); for (auto &c : q.v) { int n = c.line ? 1 : 150; for (int i = 1; i <= n; i++) o.back().push_back(vbool::at(c, i / (double)n)); } }
    return o;
}
static int wind(const Flat &v, vbool::P p, double &nr) {
    int w = 0;
    for (auto &c : v) for (size_t i = 0; i + 1 < c.size(); i++) {
        auto a = c[i], b = c[i + 1]; double dx = b.x - a.x, dy = b.y - a.y, l = dx * dx + dy * dy, t = l > 0 ? min(1., max(0., ((p.x - a.x) * dx + (p.y - a.y) * dy) / l)) : 0;
        nr = min(nr, hypot(a.x + t * dx - p.x, a.y + t * dy - p.y));
        if ((a.y <= p.y) != (b.y <= p.y)) { double x = a.x + (p.y - a.y) / (b.y - a.y) * (b.x - a.x); if (x > p.x) w += b.y > a.y ? 1 : -1; }
    }
    return w;
}
int main(int c, char **v) {
    int seeds = atoi(v[1]), from = c > 2 ? atoi(v[2]) : 0, bad = 0; size_t nodes = 0; double tm = 0, most = 0;
    for (int sd = from; sd < from + seeds; sd++) {
        mt19937 r(sd); auto R = [&](int n) { return (int)(r() % n); }; bool wild = sd & 1; int grid = R(3); char b[200];
        auto co = [&] { return grid == 0 ? R(8) * 12. : grid == 1 ? R(90) + .5 : (r() % 90000) / 1000.; };
        snprintf(b, 200, "M%g %g", co(), co()); string d = b; int n = 1 + R(5);
        for (int i = 0; i < n; i++) if (wild && R(3)) { snprintf(b, 200, "C%g %g %g %g %g %g", co(), co(), co(), co(), co(), co()); d += b; } else { snprintf(b, 200, "L%g %g", co(), co()); d += b; }
        if (R(2)) d += "Z";
        double w = R(2) ? 1 + R(20) : .5 + (r() % 30000) / 1000.; int cap = wild ? 1 : R(3), join = wild ? 1 : R(3); string dash = !wild && R(3) == 0 ? "14 9 3" : "";
        auto t0 = chrono::steady_clock::now(); int len = vo_stroke(d.data(), d.size(), w, cap, join, 4, dash.data(), dash.size(), 5); double ms = chrono::duration<double>(chrono::steady_clock::now() - t0).count() * 1000; tm += ms; most = max(most, ms);
        string o(len, 0); if (len) vo_text(&o[0]);
        nodes += count(o.begin(), o.end(), 'C') + count(o.begin(), o.end(), 'L'); vector<bool> s1, s2; Flat line = flat(d, s1), got = flat(o, s2);
        vector<vgeom::Edge> ed;
        if (!wild) { vgeom::Path p; for (size_t i = 0; i < line.size(); i++) { vgeom::Sub q; q.closed = s1[i]; for (size_t k = 0; k < line[i].size() - (s1[i] ? 1 : 0); k++) { vgeom::Pt z = {line[i][k].x, line[i][k].y}; q.p.push_back(z); q.line.push_back(true); } p.push_back(q); }
            vgeom::Style st; st.w = w; st.cap = cap; st.join = join; st.ml = 4; st.dof = 5; if (dash.size()) { st.dash = {14, 9, 3}; vgeom::Path q; vgeom::dashes(p, st, q); p = q; } vgeom::outline(p, st, false, ed); }
        int wrong = 0; mt19937 q(1); vbool::P at = {0, 0};
        for (int k = 0; k < 800; k++) {
            vbool::P p = {q() % 130000 / 1000. - 20 + .0003, q() % 130000 / 1000. - 20 + .0007}; double nr = 1e9, ng = 1e9; int z = wind(got, p, ng); if (ng < .06 || line.empty()) continue; bool want = false;
            if (wild) { wind(line, p, nr); want = nr < w / 2; }
            else if (cap == 1 || join == 1) { bool by = false; for (auto &l : line) for (auto &m : l) if (hypot(m.x - p.x, m.y - p.y) < w / 2) by = true; if (by) continue; } // (whole discs there, sectors here)
            if (!wild) { int x = 0; for (auto &e : ed) { double lo = min(e.y0, e.y1), hi = max(e.y0, e.y1); if (p.y >= lo && p.y < hi && e.x0 + (p.y - e.y0) / (e.y1 - e.y0) * (e.x1 - e.x0) > p.x) x += e.dir; } want = x != 0; }
            if ((z != 0) != want || (z != 0 && z != 1)) { wrong++; at = p; }
        }
        if (wrong) { if (bad++ < 6) printf("seed %d w %g cap %d join %d dash '%s' wrong %d near %g,%g\n %s\n = %s\n", sd, w, cap, join, dash.c_str(), wrong, at.x, at.y, d.c_str(), o.substr(0, 700).c_str()); }
    }
    printf("%d tests, %d bad, %.1f nodes avg, %.2f ms each, at most %.0f\n", seeds, bad, nodes / (double)seeds, tm / seeds, most); return bad != 0;
}
