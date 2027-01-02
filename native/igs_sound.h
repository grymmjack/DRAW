// igs_sound.h - the sound of IGS: the twenty effects (b), the chip notes (n, N 3 - 6) and what stops them, as samples.
// igs_script.h lists what was started and when (State::sounds); this plays that list on a YM2149 of its own and
// gives the whole track at once. TOOLS/IGS-LAYER plays it.
//   the record   an effect is 56 numbers for an envelope player that runs 200 times a second: what the volume, the
//                tone and the noise do - attack, decay, sustain, release, and a triangle on top of each
//   the chip     three square waves and one noise, 16 levels. A tone is 125000 / period Hz
// How the player treats a record is from the manual of GIST, the program the effects were made with, and from a
// description of what SyncTERM does with one; the code is DRAW's own. MIDI (N 0 - 2) is not played. DEV/vector/unit.cpp tests it.
#ifndef DRAW_IGS_SOUND_H
#define DRAW_IGS_SOUND_H
#include "igs_effects.h"
#include "igs_script.h"

namespace igs {

// A level of the chip as loudness (measured on a Mega ST2 by Gareth Morris, Alive 9, 2004).
static const float LEVELS[16] = {0, .005f, .008f, .012f, .018f, .024f, .036f, .048f, .069f, .095f, .139f, .191f, .287f, .407f, .648f, 1};

struct Voice {
    short r[56]; bool on, held; int pri, left, level, tone, noise, count, out;
    int ph[3]; double e[3], l[3], step[3]; int wait[3]; // volume, tone, noise: the phase, the envelope, the triangle on it
    double fix(int i) const { return r[i] + (unsigned short)r[i + 1] / 65536.0; }
};

struct Chip {
    Voice v[3]; short fx[20][56]; int times, noise; unsigned reg; int ncount, nbit;
    Chip() { memset(v, 0, sizeof v); memcpy(fx, EFFECTS, sizeof fx); times = 5; noise = 1; reg = 1; ncount = 0; nbit = 1; }

    void cut(int k) { v[k].on = false; v[k].pri = 0; v[k].level = 0; }
    void let_go(int k) { // into the release, from wherever it is
        Voice &o = v[k]; if (!o.on) return;
        o.pri = 0; o.held = false; o.left = -1;
        if (!o.ph[0]) { cut(k); return; }
        for (int i = 0; i < 3; i++) if (o.ph[i]) o.ph[i] = 4;
    }
    void start(int n, int k, int vol, int note, int pri) {
        if (n < 0 || n > 19) return;
        if (k < 0 || k > 2) { k = -1; for (int i = 0; i < 3 && k < 0; i++) if (!v[i].on) k = i; if (k < 0) { k = 0; for (int i = 1; i < 3; i++) if (v[i].pri <= v[k].pri) k = i; } }
        Voice &o = v[k]; if (o.on && o.pri > pri) return;
        int out = o.out, count = o.count; memset(&o, 0, sizeof o); o.out = out; o.count = count; memcpy(o.r, fx[n], sizeof o.r);
        if (vol >= 0) o.r[3] = (short)std::min(15, vol);
        if (note > 0) {
            if (note > 108) note = 97 + (note - 109) % 12; if (note < 24) note = 24 + note % 12;
            if (o.r[1] >= 0) o.r[1] = (short)std::min(4095.0, floor(125000 / (440 * pow(2, (note - 69) / 12.0)) + .5));
            o.held = true;
        }
        o.on = true; o.pri = pri; o.left = o.r[0]; if (!o.held && o.left <= 0) { cut(k); return; }
        o.ph[0] = o.r[4]; o.ph[1] = o.r[1] < 0 ? 0 : o.r[18]; o.ph[2] = o.r[2] < 0 ? 0 : o.r[40];
        o.wait[0] = o.r[17]; o.wait[1] = o.r[39]; o.wait[2] = o.r[55];
        o.step[0] = o.fix(15); o.step[1] = o.fix(31); o.step[2] = o.fix(53);
        o.tone = o.r[1]; o.noise = o.r[2]; o.level = o.ph[0] || o.fix(13) ? 0 : o.r[3];
    }

    static bool there(double v, double to, double by) { return by < 0 ? v <= to : v >= to; }
    void envelope(Voice &o, int i, int at) { // tone and noise: to the peak, to the sustain, and home
        double &e = o.e[i], up = o.fix(at), peak = o.fix(at + 2), down = o.fix(at + 4), stay = o.fix(at + 6), go = o.fix(at + 8);
        if (o.ph[i] == 1) { e += up; if (there(e, peak, up)) { e = peak; o.ph[i] = 2; } }
        else if (o.ph[i] == 2) { e += down; if (there(e, stay, down)) { e = stay; o.ph[i] = 3; } }
        else if (o.ph[i] == 4 && e != 0) { double by = e > 0 ? -fabs(go) : fabs(go); if (fabs(e) <= fabs(by)) e = 0; else e += by; }
    }
    static void swing(double &l, double &step, double lim) { l += step; if (l >= lim) { l = lim; step = -fabs(step); } else if (l <= -lim) { l = -lim; step = fabs(step); } }
    void tick() {
        for (int k = 2; k >= 0; k--) {
            Voice &o = v[k]; if (!o.on) continue;
            double lim = o.fix(13);
            if (o.ph[0] == 1) { o.e[0] += o.fix(5); if (o.e[0] >= 15) { o.e[0] = 15; o.ph[0] = 2; } }
            else if (o.ph[0] == 2) { o.e[0] += o.fix(7); if (o.e[0] <= o.fix(9)) { o.e[0] = o.fix(9); o.ph[0] = 3; } }
            else if (o.ph[0] == 4) { o.e[0] += std::min(-.005, o.fix(11)); if (o.e[0] <= 0) { cut(k); continue; } }
            else if (!o.ph[0]) o.e[0] = 15;
            if (lim > 0) { if (o.wait[0] > 0) o.wait[0]--; else swing(o.l[0], o.step[0], lim); }
            if (o.ph[0] || lim > 0) { double e = o.e[0] + o.l[0]; o.level = o.r[3] <= 0 || e < 0 ? 0 : std::min(15, (int)floor(e * (17 * o.r[3] + 1) / 256)); }
            if (o.r[1] >= 0) {
                envelope(o, 1, 19); lim = o.fix(29);
                if (lim != 0) {
                    if (o.wait[1] > 0) o.wait[1]--;
                    else {
                        double &l = o.l[1], &s = o.step[1], was = l, low = o.fix(35); l += s;
                        if (was <= 0 && l > 0 && s > 0) s = o.fix(33); else if (was >= 0 && l < 0 && s < 0) s = o.fix(37);
                        if (l >= lim) { l = lim; s = -fabs(s); } else if (l <= low) { l = low; s = fabs(s); }
                    }
                }
                if (o.ph[1] || lim != 0) o.tone = std::max(0, std::min(4095, o.r[1] + (int)floor(o.r[1] * floor(o.e[1] + o.l[1]) / 4096 + .5)));
            }
            if (o.r[2] >= 0) {
                envelope(o, 2, 41); lim = o.fix(51);
                if (lim > 0) { if (o.wait[2] > 0) o.wait[2]--; else swing(o.l[2], o.step[2], lim); }
                noise = o.noise = std::max(0, std::min(31, o.r[2] + (int)floor(o.e[2] + o.l[2])));
            }
            if (!o.held && o.left > 0 && --o.left == 0) let_go(k);
        }
    }
    // One step of the chip's clock, 250000 a second: what comes out.
    float step(bool even) {
        if (even && ++ncount >= std::max(1, noise)) { ncount = 0; unsigned b = (reg ^ (reg >> 3)) & 1; reg = reg >> 1 | b << 16; nbit = reg & 1; }
        float s = 0;
        for (int k = 0; k < 3; k++) {
            Voice &o = v[k]; if (!o.on || (o.r[1] < 0 && o.r[2] < 0)) continue;
            if (o.r[1] >= 0 && ++o.count >= std::max(1, o.tone)) { o.count = 0; o.out ^= 1; }
            if ((o.r[1] < 0 || o.out) && (o.r[2] < 0 || nbit)) s += LEVELS[o.level & 15];
        }
        return s * 1.35f / (1 + .35f * s); // (the chip's three voices share one output: all of them are twice as loud as one, not three times)
    }
    bool quiet() const { return !v[0].on && !v[1].on && !v[2].on; }
};

struct Do { double t; int what, a, b, c, d; }; // 0 start effect a (voice, volume, note), 1 - 4 the stops of n (voice a)
inline std::vector<float> &track() { static std::vector<float> t; return t; }

// Everything that was started in the run so far, rate samples a second; ends: when the script was over.
inline void play_list(int rate, double ends) {
    std::vector<float> &out = track(); out.clear(); const std::vector<Sound> &list = st().sounds; if (list.empty() || rate < 8000) return;
    Chip c; std::vector<Do> todo; bool any = false;
    auto one = [&](int n, double t) { int times = n < 5 ? std::max(1, 200 * c.times) : 1; for (int i = 0; i < times; i++) { Do d = {t + i * .00066, 0, n, -1, -1, -1}; todo.push_back(d); } any = true; };
    // (the changes of an effect are for what starts after them: the record goes with the start)
    std::vector<std::vector<short> > recs; std::vector<int> cur(20, -1);
    auto rec = [&](int n) { if (cur[n] < 0) { cur[n] = (int)recs.size(); recs.push_back(std::vector<short>(c.fx[n], c.fx[n] + 56)); } return cur[n]; };
    for (const Sound &s : list) {
        size_t from = todo.size(); int n = -1;
        if (s.kind == 'b' && !s.a.empty()) {
            int k = s.a[0];
            if (k >= 0 && k < 20) { n = k; one(k, s.t); }
            else if (k == 20 && s.a.size() > 6 && s.a[2] >= 0 && s.a[2] < 20 && s.a[3] >= 0 && s.a[3] < 56) {
                int x = s.a[5] * 1000 + s.a[6]; n = s.a[2]; c.fx[n][s.a[3]] = (short)std::max(-32768, std::min(32767, s.a[4] ? -x : x)); cur[n] = -1; if (s.a[1]) one(n, s.t);
            } else if (k == 21) { Do d = {s.t, 4, 0, 0, 0, 0}; todo.push_back(d); }
            else if (k == 22 && s.a.size() > 1 && s.a[1] >= 0 && s.a[1] < 20) { memcpy(c.fx[s.a[1]], EFFECTS[s.a[1]], sizeof c.fx[0]); cur[s.a[1]] = -1; }
            else if (k == 23 && s.a.size() > 1) c.times = std::max(0, std::min(16, s.a[1]));
        } else if (s.kind == 'n' && s.a.size() > 5) {
            n = s.a[0]; int vc = std::max(0, std::min(2, s.a[1]));
            if (s.a[3] > 0 && n >= 0 && n < 20) { Do d = {s.t, 0, n, vc, std::max(0, std::min(15, s.a[2])), s.a[3]}; todo.push_back(d); any = true; } else n = -1;
            if (s.a[5] > 0 && s.a[5] < 5) { Do d = {s.t + std::max(0, std::min(9999, s.a[4])) / 200.0, s.a[5], vc, 0, 0, 0}; todo.push_back(d); }
        }
        if (n >= 0) { int r = rec(n); for (size_t i = from; i < todo.size(); i++) if (!todo[i].what) todo[i].a = r; }
    }
    if (!any) return;
    std::stable_sort(todo.begin(), todo.end(), [](const Do &a, const Do &b) { return a.t < b.t; });
    const double longest = 600, tail = 12; double over = std::min(longest, std::max(ends, todo.back().t)); size_t next = 0;
    double low = 0, mean = 0; bool freed = false; int64_t clock = 0, ticks = 0;
    for (int64_t i = 0; ; i++) {
        double t = (double)i / rate; if (t > over + tail) break;
        if (t >= over) { if (!freed) { freed = true; for (int k = 0; k < 3; k++) if (c.v[k].held) c.let_go(k); } if (next >= todo.size() && c.quiet()) break; }
        while (next < todo.size() && todo[next].t <= t) {
            const Do &d = todo[next++];
            switch (d.what) {
                case 0: { short keep[56]; memcpy(keep, c.fx[0], sizeof keep); memcpy(c.fx[0], &recs[d.a][0], sizeof keep); c.start(0, d.b, d.c, d.d, d.d > 0 ? 7 : 1); memcpy(c.fx[0], keep, sizeof keep); break; }
                case 1: c.let_go(d.a); break; case 2: c.cut(d.a); break;
                case 3: for (int k = 0; k < 3; k++) c.let_go(k); break; case 4: for (int k = 0; k < 3; k++) c.cut(k); break;
            }
        }
        while (ticks * rate <= i * 200) { c.tick(); ticks++; }
        float s = 0; int n = 0; while (clock * rate < (i + 1) * 250000) { s += c.step(clock & 1); clock++; n++; }
        double x = n ? s / n : 0; low += (x - low) * .6; mean += (low - mean) * .0012; out.push_back((float)((low - mean) * .5));
    }
    for (size_t i = (size_t)((over + tail - 3) * rate); i < out.size(); i++) out[i] *= std::max(0.f, 1 - (i - (float)((over + tail - 3) * rate)) / (3.f * rate)); // (one that would ring for minutes)
    while (!out.empty() && fabsf(out.back()) < .0005f) out.pop_back();
}

}

// ------------------------------------------------------------------ for BASIC

// The sound of the whole script at that modem speed: how many samples a side. (It runs the script.)
inline int32_t igs_track(int32_t res, int32_t baud, int32_t rate) { igs::rewind(res); igs::ru().per = baud > 0 ? 10.0 / baud : 0; igs_play_to(1e9); igs::play_list(rate, igs::ru().clock); return (int32_t)igs::track().size(); }
inline void igs_track_get(uintptr_t dst, int32_t n) { float *d = (float *)dst; const std::vector<float> &t = igs::track(); for (int32_t i = 0; i < n; i++) d[i * 2] = d[i * 2 + 1] = i < (int32_t)t.size() ? std::max(-1.f, std::min(1.f, t[i])) : 0; }
inline void igs_track_pcm(char *d) { for (float x : igs::track()) { short v = (short)(std::max(-1.f, std::min(1.f, x)) * 32767); memcpy(d, &v, 2); d += 2; } }
inline void igs_track_free() { std::vector<float>().swap(igs::track()); }
#endif
