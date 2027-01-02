// igs_tune.h - the sound of an IGS file as clips in time, and a tune as notes: what TOOLS/IGS-SHEET and the piano roll
// (GUI/IGS-SHEET) show and change. The file is the one in the model (native/igs_script.h, igs_load).
//   the times    igs_tn_scan runs the file at a modem's speed: when each item begins
//   the clips    a sound effect (b 0 - 19, or the stop, b 21); a tune: the n's with nothing between them that waits;
//                a loop or a buffer that plays (only shown)
//   a tune       notes in 1/200 s: igs_tn_read takes one out of a clip, igs_tn_store writes it. IGS has one line of
//                commands and a note makes it wait, so what is drawn while a tune plays stands between its notes: a
//                tune that was there keeps that at its time, a new one gets the commands after it spread over it
//   a place      a time inside a pause (or a long note) cuts it in two; past the end a pause is put in first
//   PLAY         a QB64-PE PLAY string both ways
// The new file is igs_edit.h's (igs_ed_done, igs_ed_get). DEV/vector/unit.cpp tests it.
#ifndef DRAW_IGS_TUNE_H
#define DRAW_IGS_TUNE_H
#include "igs_edit.h"
#include "igs_sound.h"

namespace igs {

enum { CL_SOUND = 1, CL_TUNE, CL_OTHER };
struct Clip { int kind, a, b, fx; double t, len; };
struct Note { int t, len, voice, note, inst, vol; };
struct Seg { bool text; std::string s; };
struct Tune {
    std::string of; int baud, res;
    std::vector<double> when; std::vector<Clip> clips;
    std::vector<Note> notes; int tail;  // tail: the tune ends with a rest that long after its start
    int sel;                            // the item what was written last begins with
};
inline Tune &tn() { static Tune t; return t; }

inline bool plain(const Item &i) { for (int v : i.a) if (v >> 20) return false; return true; }
// Does item i let a tune go on (it takes no time of its own)?
inline bool passes(const Item &i) {
    if (i.kind == 'T') return i.s.find('\x1b') == std::string::npos;
    if (i.kind != 'C' || strchr("tqN<?", i.cmd)) return false;
    if (i.cmd == 'n') return plain(i);
    if (i.cmd == '&') return i.a.size() > 3 && !(i.a[3] >> 20) && !i.a[3] && i.s.find_first_of("ntqbN<") == std::string::npos;
    if (i.cmd == 'X') return i.a[0] != 8 && i.a[0] != 9 && i.a[0] != 15;
    return true;
}
inline double rings(int fx) { // how long effect fx sounds
    static double d[20]; if (fx < 0 || fx > 19) return .1;
    if (!d[fx]) { Chip c; c.start(fx, 0, -1, -1, 1); int n = 0; while (!c.quiet() && n < 200 * 12) { c.tick(); n++; } d[fx] = std::max(.1, n / 200. + (fx < 5 ? 200 * c.times * .00066 : 0)); }
    return d[fx];
}
inline void scan(int baud) {
    Tune &t = tn(); Run &r = ru(); int res = st().res; if (t.of == r.src && t.baud == baud && t.res == res && t.when.size() == r.items.size() + 1) return;
    t.of = r.src; t.baud = baud; t.res = res; size_t n = r.items.size(); t.when.assign(n + 1, 0); t.clips.clear();
    rewind(res); r.per = baud > 0 ? 10.0 / baud : 0;
    while (!r.over) { bool top = r.stack.size() == 1 && !r.in && r.redo.empty(); size_t i = top ? r.stack[0].i : n; arrive(); if (top && i < n) t.when[i] = r.clock; r.clock += unit(); }
    t.when[n] = r.clock; for (size_t i = n; i-- > 0;) t.when[i] = std::min(t.when[i], t.when[i + 1]);
    for (size_t i = 0; i < n; i++) {
        const Item &c = r.items[i]; if (c.kind != 'C') continue; int k = c.a.empty() ? 0 : c.a[0]; Clip q = {0, (int)i, (int)i + 1, -1, t.when[i], t.when[i + 1] - t.when[i]};
        if (c.cmd == 'b') { if (k >= 0 && k < 20) { q.kind = CL_SOUND; q.fx = k; q.len = rings(k); } else if (k == 21) { q.kind = CL_SOUND; q.fx = 21; q.len = .1; } else if (k >> 20 || (k == 20 && c.a.size() > 1 && c.a[1])) q.kind = CL_OTHER; }
        else if (c.cmd == 'N' && (k == 1 || k == 2 || k > 3)) q.kind = CL_OTHER;
        else if (c.cmd == '&' && c.s.find_first_of("nbN") != std::string::npos) q.kind = CL_OTHER;
        else if (c.cmd == 'n') { if (!plain(c)) q.kind = CL_OTHER; else { q.kind = CL_TUNE; } }
        if (!q.kind) continue;
        if (q.kind == CL_TUNE) {
            size_t last = i; for (size_t j = i + 1; j < n && passes(r.items[j]); j++) if (r.items[j].kind == 'C' && r.items[j].cmd == 'n') last = j;
            q.b = (int)last + 1; q.len = t.when[q.b] - q.t; t.clips.push_back(q);
            for (size_t j = i + 1; j < last; j++) { const Item &d = r.items[j]; if (d.kind == 'C' && d.cmd == 'b' && !d.a.empty() && ((d.a[0] >= 0 && d.a[0] < 20) || d.a[0] == 21)) { Clip e = {CL_SOUND, (int)j, (int)j + 1, d.a[0], t.when[j], d.a[0] < 20 ? rings(d.a[0]) : .1}; t.clips.push_back(e); } }
            i = last; continue;
        }
        t.clips.push_back(q);
    }
}

// ------------------------------------------------------------------ writing

inline std::string write(const std::vector<Seg> &v, bool goes_on, bool next_bare) { // commands in chains, text as it was
    std::string t, run; bool in = goes_on;
    auto flush = [&]() { if (!run.empty()) { t += (in ? "" : "G#") + chained(run); in = true; run.clear(); } };
    for (const Seg &s : v) if (s.text) { flush(); if (in) { t += "\r\n"; in = false; } t += s.s; } else run += s.s;
    flush(); if (in && !next_bare) t += "\r\n"; else if (!in && next_bare) t += "G#";
    return t;
}
// Items a ... b - 1 become v: the new file is there (igs_ed_done finds it ready).
inline void region(int a, int b, const std::vector<Seg> &v) {
    Edit &e = ed(); Run &r = ru(); const std::vector<Item> &m = r.items; size_t n = m.size();
    bool on = a > 0 && m[a - 1].kind != 'T' && m[a - 1].chained, bare = (size_t)b < n && m[b].kind != 'T' && !m[b].head;
    std::string t = write(v, on, bare); size_t from = (size_t)a < n ? m[a].at : r.src.size(), to = (size_t)b < n ? m[b].at : r.src.size();
    e.src = r.src.substr(0, from) + t + r.src.substr(to); e.a = a; e.b = b; e.out = "ready"; e.ready = true; std::vector<Item> w; parse(e.src, w); e.added = (int)w.size() - (int)(n - (b - a));
}
inline Seg seg(int i) { const Item &m = ru().items[i]; Seg s = {m.kind == 'T', m.kind == 'T' ? m.s : bare(ru().src, m)}; return s; }
inline void pause(std::vector<Seg> &v, double d) { // (t: whole seconds, q n: (n + 1) / 60)
    while (d >= 1) { int w = std::min(30, (int)(d + .001)); Seg s = {false, cmd_of('t', {w})}; v.push_back(s); d -= w; }
    int q = (int)floor(d * 60 + .5); if (q > 1) { Seg s = {false, cmd_of('q', {q - 1})}; v.push_back(s); }
}
struct Place { int a, b; std::vector<Seg> before, after; };
inline Place place(double t) {
    Tune &u = tn(); const std::vector<Item> &m = ru().items; int n = (int)m.size(); Place p; t = std::max(0., t);
    if (t >= u.when[n] - 1e-6) { p.a = p.b = n; pause(p.before, t - u.when[n]); return p; }
    int i = (int)(std::upper_bound(u.when.begin(), u.when.end(), t + 1e-6) - u.when.begin()) - 1; i = std::max(0, std::min(n - 1, i));
    double off = t - u.when[i], left = u.when[i + 1] - t; const Item &c = m[i]; p.a = p.b = i;
    if (off <= .02) return p;
    if (left <= .02) { p.a = p.b = i + 1; return p; }
    bool wait = c.kind == 'C' && plain(c) && (c.cmd == 't' || (c.cmd == 'q' && c.a[0] < 9995)), note = c.kind == 'C' && c.cmd == 'n' && plain(c) && c.a[4] > 1;
    if (wait) { p.b = i + 1; double all = c.cmd == 't' ? std::min(30, c.a[0]) : (std::max(1, std::min(180, c.a[0])) + 1) / 60., l = std::min(all, left); pause(p.before, all - l); pause(p.after, l); return p; }
    if (note) { p.b = i + 1; int l = std::max(1, std::min(c.a[4] - 1, (int)(left * 200 + .5))); Seg s = {false, cmd_of('n', {c.a[0], c.a[1], c.a[2], c.a[3], c.a[4] - l, 0})}, z = {false, cmd_of('n', {c.a[0], c.a[1], 0, 0, l, c.a[5]})}; p.before.push_back(s); p.after.push_back(z); return p; }
    if (off > left) p.a = p.b = i + 1;
    return p;
}
inline void reload() { std::string s = ed().src; igs_load(s.data(), (int32_t)s.size(), st().res); scan(tn().baud); }

// ------------------------------------------------------------------ a tune

inline void fit(size_t k) { // a voice has one note at a time: the others make room for note k. They stay in order
    std::vector<Note> &v = tn().notes; Note n = v[k]; std::vector<Note> o;
    for (size_t i = 0; i < v.size(); i++) { Note q = v[i]; if (i != k && q.voice == n.voice && q.t < n.t + n.len && q.t + q.len > n.t) { if (q.t >= n.t) continue; q.len = n.t - q.t; } o.push_back(q); }
    v.swap(o); std::stable_sort(v.begin(), v.end(), [](const Note &a, const Note &b) { return a.t != b.t ? a.t < b.t : a.voice < b.voice; });
}
inline int find(const Note &n) { std::vector<Note> &v = tn().notes; for (size_t i = 0; i < v.size(); i++) if (v[i].t == n.t && v[i].voice == n.voice) return (int)i; return -1; }
struct Cmd { int t; std::string s; };
inline std::vector<Cmd> commands() { // the notes as n's: each waits till the next thing happens
    std::vector<Cmd> o; const std::vector<Note> &v = tn().notes; if (v.empty()) return o;
    std::vector<int> at(1, 0); for (const Note &n : v) { at.push_back(n.t); at.push_back(n.t + n.len); } if (tn().tail > 0) at.push_back(tn().tail);
    std::sort(at.begin(), at.end()); at.erase(std::unique(at.begin(), at.end()), at.end());
    auto begins = [&](int x, int k) { for (const Note &n : v) if (n.t == x && n.voice == k) return true; return false; };
    bool let[3] = {false, false, false}; // its stop is written already
    auto out = [&](int t, int inst, int k, int vol, int note, int time, int stop) { Cmd c = {t, cmd_of('n', {inst, k, vol, note, time, stop})}; o.push_back(c); };
    for (size_t i = 0; i < at.size(); i++) {
        int x = at[i], gap = i + 1 < at.size() ? at[i + 1] - x : 0; bool waited = gap == 0;
        for (const Note &n : v) if (n.t + n.len == x) { if (!let[n.voice] && !begins(x, n.voice)) out(x, n.inst, n.voice, 0, 0, 0, 1); let[n.voice] = false; }
        std::vector<const Note *> on; for (const Note &n : v) if (n.t == x) on.push_back(&n);
        for (size_t k = 0; k + 1 < on.size(); k++) if (on[k]->len == gap) { std::swap(on[k], on.back()); break; }
        for (size_t k = 0; k < on.size(); k++) { const Note &n = *on[k]; bool last = k + 1 == on.size() && gap && gap < 10000, stop = last && n.len == gap && !begins(x + gap, n.voice); out(x, n.inst, n.voice, n.vol, n.note, last ? gap : 0, stop ? 1 : 0); if (last) waited = true; if (stop) let[n.voice] = true; }
        for (int w = gap, y = x; !waited && w > 0;) { int d = std::min(9999, w); out(y, 0, 0, 0, 0, d, 0); w -= d; y += d; }
    }
    return o;
}
// The commands between the notes of a ... b - 1, each with its time since the first.
inline std::vector<std::pair<int, Seg>> between(int a, int b) { std::vector<std::pair<int, Seg>> o; int t = 0; for (int i = a; i < b; i++) { const Item &c = ru().items[i]; if (c.kind == 'C' && c.cmd == 'n') t += std::min(9999, std::max(0, c.a[4])); else o.push_back(std::make_pair(t, seg(i))); } return o; }
inline void put(std::vector<Seg> &v, const std::vector<std::pair<int, Seg>> &d) { // the tune, d at its times
    size_t k = 0; for (const Cmd &c : commands()) { while (k < d.size() && d[k].first <= c.t) v.push_back(d[k++].second); Seg s = {false, c.s}; v.push_back(s); }
    while (k < d.size()) v.push_back(d[k++].second);
}
inline void select(int from, int cmd) { std::vector<Item> v; parse(ed().src, v); tn().sel = -1; for (size_t i = std::max(0, from); i < v.size(); i++) if (v[i].kind == 'C' && v[i].cmd == cmd) { tn().sel = (int)i; break; } }
inline void tune_at(double t) { // as a new one
    Place p = place(t); const std::vector<Item> &m = ru().items; std::vector<std::pair<int, Seg>> d; size_t e = p.b; int all = 0; for (const Note &n : tn().notes) all = std::max(all, n.t + n.len);
    if (p.after.empty()) { size_t k = p.b; while (k < m.size() && passes(m[k]) && m[k].cmd != 'n') k++; e = k; for (size_t i = p.b; i < e; i++) { bool now = m[i].kind == 'C' && m[i].cmd == 'b'; d.push_back(std::make_pair(now ? (d.empty() ? 0 : d.back().first) : (int)((int64_t)all * (i - p.b + 1) / (e - p.b + 1)), seg((int)i))); } }
    std::vector<Seg> v = p.before; put(v, d); v.insert(v.end(), p.after.begin(), p.after.end()); int a = p.a; region(p.a, (int)e, v); select(a + (p.b > p.a && p.before.size() && p.before[0].s[0] == 'n'), 'n');
}
}

// ------------------------------------------------------------------ for BASIC

// The model's file at that speed: how many clips it has. (It runs the script when it is another one.)
inline int32_t igs_tn_scan(int32_t baud) { igs::scan(baud); return (int32_t)igs::tn().clips.size(); }
inline int32_t igs_tn_clip(int32_t i, int32_t what) { const std::vector<igs::Clip> &c = igs::tn().clips; if (i < 0 || i >= (int32_t)c.size()) return -1; switch (what) { case 0: return c[i].kind; case 1: return c[i].a; case 2: return c[i].b; } return c[i].fx; }
inline double igs_tn_time(int32_t i, int32_t what) { const std::vector<igs::Clip> &c = igs::tn().clips; return i < 0 || i >= (int32_t)c.size() ? 0 : what ? c[i].len : c[i].t; } // when clip i begins, how long it is
inline double igs_tn_when(int32_t item) { const std::vector<double> &w = igs::tn().when; return w.empty() ? 0 : w[std::max(0, std::min((int32_t)w.size() - 1, item))]; }
inline double igs_tn_ends() { return igs_tn_when(1 << 30); }
inline int32_t igs_tn_item(double t) { const std::vector<double> &w = igs::tn().when; return (int32_t)(std::upper_bound(w.begin(), w.end(), t + 1e-6) - w.begin()); } // how many items have begun by then
inline int32_t igs_tn_mark(double t0, double t1) { // what happens from t0 to t1: 1 something is drawn, 2 a pause
    const std::vector<double> &w = igs::tn().when; const std::vector<igs::Item> &m = igs::ru().items; int32_t r = 0; if (w.size() != m.size() + 1) return 0;
    size_t i = std::lower_bound(w.begin(), w.end(), t0) - w.begin(); if (i > 0 && i <= m.size() && m[i - 1].kind == 'C' && strchr("tq", m[i - 1].cmd) && w[i] > t0) r |= 2;
    for (; i < m.size() && w[i] < t1 && r != 3; i++) { if (igs::pictures(m[i])) r |= 1; else if (m[i].kind == 'C' && strchr("tq", m[i].cmd)) r |= 2; }
    return r;
}
// --- notes: 0 when, 1 how long (1/200 s), 2 voice, 3 pitch (60 = middle C), 4 instrument, 5 volume ---
inline int32_t igs_tn_count() { return (int32_t)igs::tn().notes.size(); }
inline int32_t igs_tn_note(int32_t k, int32_t what) { const std::vector<igs::Note> &v = igs::tn().notes; if (k < 0 || k >= (int32_t)v.size()) return -1; const igs::Note &n = v[k]; const int r[6] = {n.t, n.len, n.voice, n.note, n.inst, n.vol}; return r[std::max(0, std::min(5, what))]; }
inline void igs_tn_none() { igs::tn().notes.clear(); igs::tn().tail = 0; }
inline int32_t igs_tn_read(int32_t clip) { // clip's notes
    igs::Tune &u = igs::tn(); igs_tn_none(); if (igs_tn_clip(clip, 0) != igs::CL_TUNE) return 0;
    int t = 0, open[3] = {-1, -1, -1}, last = 0; const igs::Clip c = u.clips[clip]; std::vector<igs::Note> &v = u.notes;
    auto shut = [&](int k) { if (open[k] >= 0) { v[open[k]].len = t - v[open[k]].t; open[k] = -1; } };
    for (int i = c.a; i < c.b; i++) {
        const igs::Item &m = igs::ru().items[i]; if (m.kind != 'C' || m.cmd != 'n') continue; int k = std::max(0, std::min(2, m.a[1]));
        if (m.a[3] > 0 && m.a[0] >= 0 && m.a[0] < 20) { shut(k); igs::Note n = {t, 0, k, std::max(1, std::min(127, m.a[3])), m.a[0], std::max(0, std::min(15, m.a[2]))}; open[k] = (int)v.size(); v.push_back(n); }
        t += std::max(0, std::min(9999, m.a[4])); int s = m.a[5]; if (s == 1 || s == 2) shut(k); else if (s == 3 || s == 4) for (int q = 0; q < 3; q++) shut(q);
    }
    for (int k = 0; k < 3; k++) { int o = open[k]; shut(k); if (o >= 0 && v[o].len < 1) v[o].len = 50; }
    for (size_t i = v.size(); i-- > 0;) if (v[i].len < 1) v.erase(v.begin() + i);
    for (const igs::Note &n : v) last = std::max(last, n.t + n.len); u.tail = t > last ? t : 0; return (int32_t)v.size();
}
// Note k (-1: a new one) is now this; the others on its voice make room. Its number then.
inline int32_t igs_tn_set(int32_t k, int32_t t, int32_t len, int32_t voice, int32_t note, int32_t inst, int32_t vol) {
    std::vector<igs::Note> &v = igs::tn().notes; auto in = [](int x, int a, int b) { return std::max(a, std::min(b, x)); }; igs::Note n = {std::max(0, t), std::max(1, len), in(voice, 0, 2), in(note, 24, 108), in(inst, 0, 19), in(vol, 0, 15)};
    if (k < 0 || k >= (int32_t)v.size()) { k = (int32_t)v.size(); v.push_back(n); } else v[k] = n;
    igs::fit(k); return igs::find(n);
}
inline void igs_tn_del(int32_t k) { std::vector<igs::Note> &v = igs::tn().notes; if (k >= 0 && k < (int32_t)v.size()) v.erase(v.begin() + k); }
inline int32_t igs_tn_hit(int32_t t, int32_t note, int32_t voice) { const std::vector<igs::Note> &v = igs::tn().notes; int32_t r = -1; for (size_t i = 0; i < v.size(); i++) if (v[i].note == note && t >= v[i].t && t < v[i].t + v[i].len && (r < 0 || v[i].voice == voice)) r = (int32_t)i; return r; } // (the chosen voice first)
inline int32_t igs_tn_long() { int32_t e = 0; for (const igs::Note &n : igs::tn().notes) e = std::max(e, n.t + n.len); return e; }
inline int32_t igs_tn_bpm() { // the speed its notes go at: most of them begin on sixteenths of it. 0 = no telling
    const std::vector<igs::Note> &v = igs::tn().notes; int best = 0; double top = 0; if (v.size() < 3) return 0;
    for (int b = 240; b >= 60; b--) { double s = 3000. / b, hit = 0, n = 0; for (const igs::Note &q : v) { double d = q.t / s; n++; hit += fabs(d - floor(d + .5)) * s < 1.01; } double g = hit / n + (b >= 90 && b < 180 ? .03 : 0) + (b == 120 ? .02 : 0) + (48000 % b == 0 ? .01 : 0); if (g > top + 1e-9) { top = g; best = b; } }
    return top > .8 ? best : 0;
}
// --- the file (then igs_ed_done) ---
inline int32_t igs_tn_sel() { return igs::tn().sel; } // the item what was written begins with
// The notes in place of items a ... b - 1 (a clip's); a < 0: as a new tune at t seconds. No notes: only what was drawn between them stays.
inline void igs_tn_store(int32_t a, int32_t b, double t) {
    if (a < 0) { igs::tune_at(t); return; }
    std::vector<igs::Seg> v; igs::put(v, igs::between(a, b)); igs::region(a, b, v); igs::select(a, 'n');
}
inline void igs_tn_sound(int32_t fx, double t) { igs::Place p = igs::place(t); std::vector<igs::Seg> v = p.before; igs::Seg s = {false, igs::cmd_of('b', {fx})}; v.push_back(s); v.insert(v.end(), p.after.begin(), p.after.end()); int a = p.a; igs::region(p.a, p.b, v); igs::select(a, 'b'); }
inline void igs_tn_change(int32_t a, int32_t fx) { igs::Seg s = {false, igs::cmd_of('b', {fx})}; igs::region(a, a + 1, std::vector<igs::Seg>(1, s)); igs::tn().sel = a; }
inline void igs_tn_cut(int32_t a, int32_t b) { std::vector<igs::Seg> v; for (auto &d : igs::between(a, b)) if (b - a > 1) v.push_back(d.second); igs::region(a, b, v); igs::tn().sel = -1; } // the clip goes
inline void igs_tn_move(int32_t clip, double t) { // the clip begins at t
    igs::Clip c = igs::tn().clips[clip]; if (c.kind == igs::CL_TUNE) igs_tn_read(clip);
    igs_tn_cut(c.a, c.b); igs::reload(); if (c.kind == igs::CL_TUNE) igs::tune_at(t); else igs_tn_sound(c.fx, t);
}
inline int32_t igs_tn_text(char *d, int32_t from) { // the tune from a time on alone, to hear it: how long the text is (d = 0: only that)
    static std::string s; if (!d) { std::vector<igs::Note> keep = igs::tn().notes, v; int tail = igs::tn().tail; for (igs::Note n : keep) { if (n.t + n.len <= from) continue; if (n.t < from) { n.len -= from - n.t; n.t = from; } n.t -= from; v.push_back(n); } igs::tn().notes = v; igs::tn().tail = 0; s = ""; for (const igs::Cmd &c : igs::commands()) s += c.s; igs::tn().notes = keep; igs::tn().tail = tail; if (!s.empty()) s = "G#" + igs::chained(s); return (int32_t)s.size(); }
    memcpy(d, s.data(), s.size()); return (int32_t)s.size();
}
inline int32_t igs_tn_alone(int32_t from) { return igs_tn_text(0, from); }
inline void igs_tn_get(char *d) { igs_tn_text(d, 0); }

// --- PLAY ---

// A QB64-PE PLAY string's notes after the tune's (add) or in place of it: how many; -1 - the place of what it does not know.
// Notes with commas between them start together, a voice each.
inline int32_t igs_tn_play_in(const char *p, int32_t n, int32_t inst) {
    std::vector<igs::Note> v; double T = 120, L = 4, at = 0, cut = 1 / 8.; int oct = 4, vol = 15, voice = 0, i = 0; double group = 0; bool open = false; std::string s;
    for (int k = 0; k < n; k++) if (!strchr(" \t\r\n\"", p[k])) s += (char)toupper((unsigned char)p[k]); n = (int)s.size();
    auto num = [&](int &o) { int q = i; o = 0; while (i < n && s[i] >= '0' && s[i] <= '9' && i - q < 5) o = o * 10 + s[i++] - '0'; return i > q; };
    auto dots = [&](double d) { double a = d / 2; while (i < n && s[i] == '.') { d += a; a /= 2; i++; } return d; };
    while (i < n && v.size() < 8000) {
        int from = i, k = 0; char c = s[i++];
        if (c == ',') { open = true; continue; }
        if (strchr("CDEFGAB", c) || c == 'N' || c == 'R' || c == 'P') {
            if (!open) { at += group; group = 0; voice = 0; } else voice++; open = false;
            int note = -1; double d = 1 / L;
            if (c == 'N') { if (!num(k)) return -1 - from; note = k ? 24 + k : -1; d = dots(d); }
            else { if (c != 'R' && c != 'P') { static const int semi[7] = {9, 11, 0, 2, 4, 5, 7}; note = 36 + 12 * oct + semi[c - 'A']; while (i < n && (s[i] == '#' || s[i] == '+' || s[i] == '-')) note += s[i++] == '-' ? -1 : 1; } if (num(k)) { if (!k) return -1 - from; d = 1. / k; } d = dots(d); }
            d *= 48000 / T; group = std::max(group, d);
            if (note >= 0 && voice < 3) { int a = (int)floor(at + .5), e = (int)floor(at + d * (1 - cut) + .5); igs::Note q = {a, std::max(1, e - a), voice, std::max(24, std::min(108, note)), inst, vol}; v.push_back(q); }
            continue;
        }
        switch (c) {
            case 'O': if (!num(k)) return -1 - from; oct = std::min(7, k); break; case '<': oct = std::max(0, oct - 1); break; case '>': oct = std::min(7, oct + 1); break;
            case 'L': if (!num(k) || !k) return -1 - from; L = k; break; case 'T': if (!num(k) || k < 20) return -1 - from; T = k; break; case 'V': if (!num(k)) return -1 - from; vol = std::min(15, (k * 15 + 50) / 100); break;
            case 'M': if (i >= n) return -1 - from; c = s[i++]; if (c == 'L') cut = 0; else if (c == 'N') cut = 1 / 8.; else if (c == 'S') cut = 1 / 4.; else if (c != 'B' && c != 'F') return -1 - from; break;
            case 'Q': case 'W': case '@': case 'Y': num(k); break; // (the PC speaker's sound is not the ST's)
            default: return -1 - from;
        }
    }
    if (v.empty()) return 0; std::stable_sort(v.begin(), v.end(), [](const igs::Note &a, const igs::Note &b) { return a.t < b.t; }); igs::tn().notes = v; igs::tn().tail = 0; return (int32_t)v.size();
}
inline int32_t igs_tn_play_bpm(const char *p, int32_t n) { for (int i = 0; i + 1 < n; i++) if ((p[i] | 32) == 't') { int k = atoi(std::string(p + i + 1, std::min(4, n - i - 1)).c_str()); if (k > 19) return std::min(255, k); } return 120; }
// The tune as one, at that speed (a note that is held over the next one's start ends there): how long it is; then igs_tn_play_get.
inline std::string &igs_play_text() { static std::string s; return s; }
inline int32_t igs_tn_play_out(int32_t bpm) {
    const std::vector<igs::Note> &v = igs::tn().notes; std::string &s = igs_play_text(); s = "T" + std::to_string(bpm) + " ML L8"; int oct = -1, vol = 15, at = 0; double whole = 48000. / bpm; static const char *const nm[12] = {"C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"};
    auto len = [&](double d) { double best = 1e9; std::string r; for (int k = 1; k < 65; k++) for (int q = 0; q < 2; q++) { double e = fabs(whole / k * (q ? 1.5 : 1) - d) + q * .01 + (k & (k - 1) ? .02 : 0); if (e < best - 1e-9) { best = e; r = (k == 8 ? "" : std::to_string(k)) + (q ? "." : ""); } } return r; };
    auto rest = [&](double d) { while (d > whole * 1.5) { s += " P1"; d -= whole; } if (d >= whole / 64) { std::string q = len(d); s += " P" + (q.empty() || q == "." ? "8" + q : q); } }; size_t i = 0;
    while (i < v.size()) {
        size_t e = i; while (e < v.size() && v[e].t == v[i].t) e++; int next = e < v.size() ? v[e].t : 1 << 28, most = 0; rest(v[i].t - at); at = v[i].t;
        for (size_t k = i; k < e; k++) {
            int l = std::min(v[k].len, next - v[k].t), o = std::max(0, std::min(7, v[k].note / 12 - 3)); most = std::max(most, l); s += k > i ? "," : " ";
            if (v[k].vol != vol) { vol = v[k].vol; s += "V" + std::to_string((vol * 100 + 7) / 15); } if (o != oct) { oct = o; s += "O" + std::to_string(o); }
            s += nm[v[k].note % 12] + len(l);
        }
        at += most; i = e;
    }
    return (int32_t)s.size();
}
inline void igs_tn_play_get(char *d) { memcpy(d, igs_play_text().data(), igs_play_text().size()); }
#endif
