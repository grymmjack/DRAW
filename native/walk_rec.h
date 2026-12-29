// native/walk_rec.h - walkthrough recordings (wlk_): the whole window as it changes, and what was
// pressed, in one file (.walk). Plan: PLANS/WALKTHROUGH-RECORDING.md; the BASIC side: TOOLS/WALK.
//
// Recording: wlk_open, then wlk_frame with the window's pixels (BGRA, rows top down) and the time. The
// window is cut in 64 x 64 tiles; those that changed are kept, each different tile once in the whole
// file. A thread packs and writes them, so the caller only pays for the compare. wlk_event = a line of
// input ("P 120 40"), kept apart from the picture. A file cut off by a crash opens up to its last
// whole block.
//
// File: "DRAWALK1", then blocks: kind (1 byte), length (4 bytes, little endian), data.
//   H  text: KEY=value lines (DRAW's version, the window's scale ...)
//   T  first tile's number, how many, raw length (3 x 4 bytes), deflated tiles: a byte n, then n = 0: 64 x 64 x 3
//      bytes BGR; else n colors (BGR) and an index byte a pixel (n = 255 stands for 255 or 256: a second byte says)
//   F  time ms, width, height, whole (1 = every tile), n (5 x 4 bytes), then n x (place, tile number)
//   I  lines of input: "ms KIND ..."
//   X  text that replaces the X block before it: what was edited (bubbles, pauses, cuts)
//   E  the length in ms (the recording ended well)
//
// (c) 2026 grymmjack - MIT License
#pragma once
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include <algorithm>
#include <chrono>
#include <condition_variable>
#include <deque>
#include <map>
#include <mutex>
#include <string>
#include <thread>
#include <unordered_map>
#include <vector>
#ifdef _WIN32
#include <windows.h>
#endif

extern "C" {
int mz_compress2(unsigned char *d, unsigned long *dn, const unsigned char *s, unsigned long sn, int level);
unsigned long mz_compressBound(unsigned long n);
int mz_uncompress(unsigned char *d, unsigned long *dn, const unsigned char *s, unsigned long sn);
}

namespace wlk {
enum { N = 64, NN = N * N, WHOLE_MS = 10000 };
typedef std::vector<uint8_t> bytes;
typedef std::vector<uint32_t> px_t;

inline FILE *file(const char *p, const char *how) {
#ifdef _WIN32
    wchar_t w[1024], h[8]; if (!MultiByteToWideChar(CP_UTF8, MB_ERR_INVALID_CHARS, p, -1, w, 1024)) MultiByteToWideChar(CP_ACP, 0, p, -1, w, 1024);
    int i = 0; for (; how[i] && i < 7; i++) h[i] = how[i]; h[i] = 0; return _wfopen(w, h);
#else
    return fopen(p, how);
#endif
}
inline int64_t tell(FILE *f) {
#ifdef _WIN32
    return _ftelli64(f);
#else
    return ftello(f);
#endif
}
inline int seek(FILE *f, int64_t p, int from = SEEK_SET) {
#ifdef _WIN32
    return _fseeki64(f, p, from);
#else
    return fseeko(f, p, from);
#endif
}
inline void u32(bytes &b, uint32_t v) { for (int i = 0; i < 4; i++) b.push_back(v >> (8 * i)); }
inline uint32_t g32(const uint8_t *p) { return p[0] | p[1] << 8 | p[2] << 16 | (uint32_t)p[3] << 24; }

// ---------------------------------------------------------------- a tile <-> bytes
inline void pack(const uint32_t *p, bytes &o) {
    uint32_t col[256]; uint8_t ix[NN]; int n = 0; short slot[1024]; memset(slot, -1, sizeof slot);
    uint32_t last = 0; int lasti = -1;
    for (int i = 0; i < NN; i++) {
        uint32_t c = p[i] & 0xffffff;
        if (lasti < 0 || c != last) {
            uint32_t h = (c * 2654435761u) >> 22; int k;
            while ((k = slot[h]) >= 0 && col[k] != c) h = (h + 1) & 1023;
            if (k < 0) { if (n == 256) { n = 257; break; } col[n] = c; slot[h] = k = n++; }
            last = c; lasti = k;
        }
        ix[i] = lasti;
    }
    if (n > 256) { o.push_back(0); for (int i = 0; i < NN; i++) { o.push_back(p[i]); o.push_back(p[i] >> 8); o.push_back(p[i] >> 16); } return; }
    if (n < 255) o.push_back(n); else { o.push_back(255); o.push_back(n - 255); }
    for (int i = 0; i < n; i++) { o.push_back(col[i]); o.push_back(col[i] >> 8); o.push_back(col[i] >> 16); }
    if (n > 1) o.insert(o.end(), ix, ix + NN);
}
// = where the next tile starts, 0 = the bytes are not a tile
inline const uint8_t *unpack(const uint8_t *s, const uint8_t *e, uint32_t *p) {
    if (s >= e) return 0;
    int n = *s++;
    if (!n) { if (e - s < NN * 3) return 0; for (int i = 0; i < NN; i++, s += 3) p[i] = 0xff000000u | s[0] | s[1] << 8 | s[2] << 16; return s; }
    if (n == 255) { if (s >= e) return 0; n += *s++; if (n > 256) return 0; }
    if (e - s < n * 3 + (n > 1 ? NN : 0)) return 0;
    uint32_t col[256]; for (int i = 0; i < n; i++, s += 3) col[i] = 0xff000000u | s[0] | s[1] << 8 | s[2] << 16;
    if (n == 1) { for (int i = 0; i < NN; i++) p[i] = col[0]; return s; }
    for (int i = 0; i < NN; i++) p[i] = col[s[i] < n ? s[i] : 0];
    return s + NN;
}
inline uint64_t hash(const uint32_t *p) {
    uint64_t a = 0x9E3779B97F4A7C15ull, b = 0xC2B2AE3D27D4EB4Full;
    for (int i = 0; i < NN; i += 2) {
        uint64_t v = (p[i] & 0xffffff) | (uint64_t)(p[i + 1] & 0xffffff) << 32;
        a = (a ^ v) * 0x9FB21C651E98DF25ull; a ^= a >> 32; b = (b + v) * 0xD6E8FEB86659FD93ull; b ^= b >> 29;
    }
    return a ^ (b << 1 | b >> 63);
}

// ---------------------------------------------------------------- recording
struct job { char kind; bytes b; px_t px; uint32_t first; };
struct recorder {
    FILE *f = 0; int w = 0, h = 0, whole = 0, bad = 0; uint32_t tiles = 0; px_t was; std::vector<uint32_t> at;
    std::unordered_map<uint64_t, uint32_t> seen; std::string in; int in_ms = 0;
    std::deque<job> q; size_t held = 0; bool end = false; int64_t size = 0; int frames = 0;
    std::mutex m; std::condition_variable go; std::thread th;
    void put(char k, const bytes &b) {
        bytes d; d.push_back(k); u32(d, b.size()); d.insert(d.end(), b.begin(), b.end());
        if (f && !bad && fwrite(d.data(), 1, d.size(), f) != d.size()) bad = 1;
        fflush(f); std::lock_guard<std::mutex> l(m); size += 5 + b.size();
    }
    void work() {
        for (;;) {
            job j; { std::unique_lock<std::mutex> l(m); go.wait(l, [&] { return end || !q.empty(); }); if (q.empty()) return; j = std::move(q.front()); q.pop_front(); }
            if (j.kind == 'T') {
                bytes raw; raw.reserve(j.px.size() + 1024); for (size_t i = 0; i < j.px.size(); i += NN) pack(&j.px[i], raw);
                unsigned long n = mz_compressBound(raw.size()); bytes z(n); mz_compress2(z.data(), &n, raw.data(), raw.size(), 3);
                bytes b; u32(b, j.first); u32(b, j.px.size() / NN); u32(b, raw.size()); b.insert(b.end(), z.begin(), z.begin() + n); put('T', b);
            } else put(j.kind, j.b);
            std::lock_guard<std::mutex> l(m); held -= j.px.size() * 4 + j.b.size();
        }
    }
    void send(job &&j) { { std::lock_guard<std::mutex> l(m); held += j.px.size() * 4 + j.b.size(); q.push_back(std::move(j)); } go.notify_one(); }
    void flush_in() { if (in.empty()) return; job j; j.kind = 'I'; j.b.assign(in.begin(), in.end()); in.clear(); send(std::move(j)); }
};
inline recorder *R = 0;

// ---------------------------------------------------------------- playing
struct frame { int ms, w, h, whole; std::vector<uint32_t> d; }; // d: place, tile, place, tile ...
struct block { int64_t at; uint32_t len, first, n, raw; };
struct player {
    FILE *f = 0; std::string head, in, edit; std::vector<frame> fr; std::vector<block> bl; int ms = 0, ended = 0, broken = 0; int64_t good = 0;
    int cur = -1; std::vector<uint32_t> at, on; int w = 0, h = 0; px_t pic; // the picture as it is now, its tiles
    std::map<int, px_t> kept; std::deque<int> age; size_t held = 0;
    const uint32_t *tile(uint32_t id) {
        size_t a = 0, b = bl.size(); while (b - a > 1) { size_t m = (a + b) / 2; if (bl[m].first <= id) a = m; else b = m; }
        if (bl.empty() || id < bl[a].first || id >= bl[a].first + bl[a].n) return 0;
        auto k = kept.find(a);
        if (k == kept.end()) {
            bytes z(bl[a].len), raw(bl[a].raw + 1); if (seek(f, bl[a].at) || fread(z.data(), 1, z.size(), f) != z.size()) return 0;
            unsigned long n = bl[a].raw; if (mz_uncompress(raw.data(), &n, z.data(), z.size())) return 0;
            px_t p((size_t)bl[a].n * NN); const uint8_t *s = raw.data(), *e = s + n; for (uint32_t i = 0; i < bl[a].n; i++) if (!(s = unpack(s, e, &p[(size_t)i * NN]))) return 0;
            while (!age.empty() && held > (size_t)128 << 20) { held -= kept[age.front()].size() * 4; kept.erase(age.front()); age.pop_front(); }
            held += p.size() * 4; age.push_back(a); k = kept.emplace((int)a, std::move(p)).first;
        }
        return &k->second[(size_t)(id - bl[a].first) * NN];
    }
    int find(int t) { // the frame shown at t
        int a = 0, b = fr.size(); while (b - a > 1) { int m = (a + b) / 2; if (fr[m].ms <= t) a = m; else b = m; } return fr.empty() ? -1 : a; }
    bool show(int i) {
        if (i < 0 || i >= (int)fr.size()) return false;
        if (i == cur) return true;
        int a = i; while (a > 0 && !fr[a].whole) a--;
        if (cur >= a && cur < i) a = cur + 1;
        for (int k = a; k <= i; k++) {
            if (fr[k].whole) at.assign((size_t)((fr[k].w + N - 1) / N) * ((fr[k].h + N - 1) / N), 0xffffffffu);
            for (size_t j = 0; j + 1 < fr[k].d.size(); j += 2) if (fr[k].d[j] < at.size()) at[fr[k].d[j]] = fr[k].d[j + 1];
        }
        if (fr[i].w != w || fr[i].h != h) { w = fr[i].w; h = fr[i].h; pic.assign((size_t)w * h, 0xff000000u); on.assign(at.size(), 0xffffffffu); }
        int tw = (w + N - 1) / N;
        for (size_t p = 0; p < at.size(); p++) if (at[p] != on[p]) {
            const uint32_t *t = tile(at[p]); if (!t) { broken = 1; continue; }
            int x = p % tw * N, y = p / tw * N, cw = std::min<int>(N, w - x), ch = std::min<int>(N, h - y);
            for (int r = 0; r < ch; r++) memcpy(&pic[(size_t)(y + r) * w + x], t + r * N, cw * 4);
            on[p] = at[p];
        }
        cur = i; return true;
    }
};
inline player *P = 0;

// a small part of the window with DRAW's own controls on it, which the recording must not show
struct cover { int x, y, w, h, on; px_t under, drawn; };
inline cover CS[2] = {}; // (0 REC / PAUSE / STOP, 1 the keys shown live)
inline std::string back;
} // namespace wlk

inline int32_t wlk_ms() { static auto t0 = std::chrono::steady_clock::now(); return std::chrono::duration_cast<std::chrono::milliseconds>(std::chrono::steady_clock::now() - t0).count(); }

// ================================================================ recording
inline int32_t wlk_open(const char *path, const char *head) {
    using namespace wlk;
    if (R) return 0;
    FILE *f = file(path, "wb"); if (!f) return 0;
    R = new recorder; R->f = f; fwrite("DRAWALK1", 1, 8, f); R->size = 8; R->put('H', bytes(head, head + strlen(head)));
    if (R->bad) { fclose(f); delete R; R = 0; return 0; }
    R->th = std::thread([] { R->work(); }); return 1;
}
// = tiles that changed; -1 = the writer is behind (ask again in a moment), -2 = it cannot be written
// (px: the window, st pixels a row; the part at x0, y0, w x h, is taken)
inline int32_t wlk_frame(intptr_t px, int32_t st, int32_t x0, int32_t y0, int32_t w, int32_t h, int32_t ms) {
    using namespace wlk;
    if (!R || R->bad) return -2;
    { std::lock_guard<std::mutex> l(R->m); if (R->held > (size_t)384 << 20) return -1; }
    const uint32_t *s = (const uint32_t *)px + (size_t)y0 * st + x0; int tw = (w + N - 1) / N, th = (h + N - 1) / N; bool nu = w != R->w || h != R->h;
    if (nu) { R->w = w; R->h = h; R->was.assign((size_t)w * h, 0); R->at.assign((size_t)tw * th, 0); }
    bool whole = nu || ms - R->whole >= WHOLE_MS; std::vector<uint32_t> d; job t; t.kind = 'T'; t.first = R->tiles; uint32_t b[NN];
    for (int y = 0, p = 0; y < th; y++) for (int x = 0; x < tw; x++, p++) {
        int X = x * N, Y = y * N, cw = std::min<int>(N, w - X), ch = std::min<int>(N, h - Y), r = 0;
        if (!nu) { for (; r < ch; r++) if (memcmp(s + (size_t)(Y + r) * st + X, &R->was[(size_t)(Y + r) * w + X], cw * 4)) break; if (r == ch) continue; }
        if (cw < N || ch < N) memset(b, 0, sizeof b);
        for (r = 0; r < ch; r++) { const uint32_t *q = s + (size_t)(Y + r) * st + X; memcpy(b + r * N, q, cw * 4); memcpy(&R->was[(size_t)(Y + r) * w + X], q, cw * 4); }
        auto k = R->seen.emplace(hash(b), R->tiles); if (k.second) { R->tiles++; t.px.insert(t.px.end(), b, b + NN); }
        if (!nu && R->at[p] == k.first->second) continue; // (only its alpha changed)
        R->at[p] = k.first->second; d.push_back(p); d.push_back(R->at[p]);
    }
    int n = d.size() / 2; if (!n) return 0;
    if (whole) { R->whole = ms; d.clear(); for (size_t p = 0; p < R->at.size(); p++) { d.push_back(p); d.push_back(R->at[p]); } }
    if (!t.px.empty()) R->send(std::move(t));
    job f; f.kind = 'F'; u32(f.b, ms); u32(f.b, w); u32(f.b, h); u32(f.b, whole); u32(f.b, d.size() / 2); for (uint32_t v : d) u32(f.b, v);
    R->send(std::move(f)); R->frames++; return n;
}
inline void wlk_event(int32_t ms, const char *t) {
    using namespace wlk;
    if (!R) return;
    if (R->in.empty()) R->in_ms = ms;
    R->in += std::to_string(ms) + " " + t + "\n"; if (R->in.size() > 32768 || ms - R->in_ms > 1000) R->flush_in();
}
inline int32_t wlk_frames() { return wlk::R ? wlk::R->frames : 0; }
inline double wlk_size() { if (!wlk::R) return 0; std::lock_guard<std::mutex> l(wlk::R->m); return wlk::R->size; }
// ends it: 1 = all of it is on the disk
inline int32_t wlk_close(int32_t ms) {
    using namespace wlk;
    if (!R) return 0;
    R->flush_in(); job j; j.kind = 'E'; u32(j.b, ms); R->send(std::move(j));
    { std::lock_guard<std::mutex> l(R->m); R->end = true; } R->go.notify_one(); R->th.join();
    int ok = !R->bad; if (fclose(R->f)) ok = 0; delete R; R = 0; return ok;
}

// ================================================================ DRAW's controls over the window
// Before a frame is taken: the pixels under the controls come back where the controls still show.
inline void wlk_uncover(intptr_t px, int32_t w, int32_t h) {
    using namespace wlk;
    for (int k = 1; k >= 0; k--) {
    cover &C = CS[k]; if (!C.on) continue;
    C.on = 0; if (C.x + C.w > w || C.y + C.h > h) continue;
    uint32_t *s = (uint32_t *)px + (size_t)C.y * w + C.x; size_t still = 0, gone = 0;
    // (drawn anew since, or are they still there, maybe with something over a part? A new picture shares the bar's
    // color with the controls: taken for them, it would get letters back that stood there before)
    for (int y = 0, i = 0; y < C.h; y++) for (int x = 0; x < C.w; x++, i++) if (C.drawn[i] != C.under[i]) { uint32_t p = s[(size_t)y * w + x]; still += p == C.drawn[i]; gone += p == C.under[i]; }
    if (gone > still) continue;
    for (int y = 0, i = 0; y < C.h; y++) for (int x = 0; x < C.w; x++, i++) { uint32_t &p = s[(size_t)y * w + x]; if (p == C.drawn[i]) p = C.under[i]; }
    }
}
// Before control k is drawn (what = 2 k) and after (2 k + 1).
inline void wlk_cover(intptr_t px, int32_t w, int32_t h, int32_t x, int32_t y, int32_t cw, int32_t ch, int32_t what) {
    using namespace wlk;
    cover &C = CS[what >> 1 & 1]; int after = what & 1;
    if (!after) { x = std::max(0, x); y = std::max(0, y); C.x = x; C.y = y; C.w = std::max(0, std::min(cw, w - x)); C.h = std::max(0, std::min(ch, h - y)); }
    px_t &k = after ? C.drawn : C.under; k.resize((size_t)C.w * C.h); const uint32_t *s = (const uint32_t *)px;
    for (int r = 0; r < C.h; r++) memcpy(&k[(size_t)r * C.w], s + (size_t)(C.y + r) * w + C.x, C.w * 4);
    if (after) C.on = 1;
}

// ================================================================ playing
inline void wlk_play_close() { if (wlk::P) { if (wlk::P->f) fclose(wlk::P->f); delete wlk::P; wlk::P = 0; } }
// = 1 opened, 0 = not a walkthrough (or nothing in it)
inline int32_t wlk_play_open(const char *path) {
    using namespace wlk;
    wlk_play_close(); FILE *f = file(path, "rb"); if (!f) return 0;
    char m[8]; if (fread(m, 1, 8, f) != 8 || memcmp(m, "DRAWALK1", 8)) { fclose(f); return 0; }
    P = new player; P->f = f; P->good = 8; seek(f, 0, SEEK_END); int64_t size = tell(f); seek(f, 8); uint8_t b[20];
    while (fread(b, 1, 5, f) == 5) {
        char k = b[0]; uint32_t n = g32(b + 1); int64_t at = tell(f); if (at + (int64_t)n > size) break;
        if (k == 'T') { if (n < 12 || fread(b, 1, 12, f) != 12) break; block t = {at + 12, n - 12, g32(b), g32(b + 4), g32(b + 8)}; if (t.n > 1u << 16 || t.raw > (1u << 30)) break; P->bl.push_back(t); }
        else {
            bytes d(n); if (n && fread(d.data(), 1, n, f) != n) break;
            if (k == 'H') P->head.assign(d.begin(), d.end()); else if (k == 'I') P->in.append(d.begin(), d.end()); else if (k == 'X') P->edit.assign(d.begin(), d.end());
            else if (k == 'E') { if (n >= 4) { P->ms = g32(d.data()); P->ended = 1; } }
            else if (k == 'F') {
                if (n < 20) break;
                frame r = {(int)g32(&d[0]), (int)g32(&d[4]), (int)g32(&d[8]), (int)g32(&d[12]), {}}; uint32_t c = g32(&d[16]);
                if ((uint64_t)c * 8 + 20 > n || r.w < 1 || r.h < 1 || r.w > 16384 || r.h > 16384) break;
                r.d.resize((size_t)c * 2); for (size_t i = 0; i < r.d.size(); i++) r.d[i] = g32(&d[20 + i * 4]); P->fr.push_back(std::move(r));
            }
        }
        if (seek(f, at + n)) break;
        P->good = at + n;
    }
    if (P->fr.empty() || P->fr[0].whole == 0) { wlk_play_close(); return 0; }
    P->ms = std::max(P->ms, P->fr.back().ms); return 1;
}
// what: 0 length ms, 1 frames, 2 / 3 the first picture's size, 4 ended well, 5 / 6 the size now, 7 the time of the frame shown, 8 = a tile was missing
inline int32_t wlk_info(int32_t what) {
    using namespace wlk;
    if (!P) return 0;
    switch (what) { case 0: return P->ms; case 1: return P->fr.size(); case 2: return P->fr[0].w; case 3: return P->fr[0].h; case 4: return P->ended; case 5: return P->w; case 6: return P->h; case 7: return P->cur < 0 ? -1 : P->fr[P->cur].ms; case 8: return P->broken; }
    return 0;
}
inline int32_t wlk_frame_ms(int32_t i) { return wlk::P && i >= 0 && i < (int)wlk::P->fr.size() ? wlk::P->fr[i].ms : -1; }
// The picture at a time: = its number, -1 none. Then wlk_pic copies it (an image of info 5 x 6).
inline int32_t wlk_seek(int32_t ms) { return wlk::P && wlk::P->show(wlk::P->find(ms)) ? wlk::P->cur : -1; }
inline void wlk_pic(intptr_t px, int32_t w, int32_t h) { using namespace wlk; if (P && w == P->w && h == P->h) memcpy((void *)px, P->pic.data(), P->pic.size() * 4); }
// A part of a picture (x y w h, fractions too) as dw x dh px: each new px = the mean of what it covers. Smaller: nothing is
// lost between px; larger: the px stay crisp and glide without jumping. from is sw x sh px.
inline void wlk_view(intptr_t to, int32_t dw, int32_t dh, intptr_t from, int32_t sw, int32_t sh, double x0, double y0, double w, double h) {
    if (dw < 1 || dh < 1 || sw < 1 || sh < 1 || !(w > 0) || !(h > 0)) return;
    struct part { int32_t a, n; std::vector<float> w; };
    auto parts = [](int32_t d, int32_t s, double at, double len) { std::vector<part> v(d); double f = len / d;
        for (int32_t i = 0; i < d; i++) { double p = std::max(0., std::min(s - 1e-3, at + i * f)), q = std::max(p + 1e-4, std::min((double)s, at + (i + 1) * f)); part &t = v[i]; t.a = (int32_t)p; t.n = 0;
            for (int32_t j = t.a; j < s && (j < q - 1e-6 || !t.n); j++) { t.w.push_back((float)((std::min(q, j + 1.0) - std::max(p, (double)j)) / (q - p))); t.n++; } }
        return v; };
    const std::vector<part> X = parts(dw, sw, x0, w), Y = parts(dh, sh, y0, h);
    const int32_t x1 = X[0].a, cw = X[dw - 1].a + X[dw - 1].n - x1; // (the columns that are looked at)
    const uint32_t *s = (const uint32_t *)from; uint32_t *d = (uint32_t *)to;
    auto some = [&](int32_t r0, int32_t r1) {
        std::vector<float> r((size_t)cw * 3);
        for (int32_t y = r0; y < r1; y++) {
            uint32_t *o = d + (int64_t)y * dw;
            if (y > r0 && Y[y].n == 1 && Y[y - 1].n == 1 && Y[y].a == Y[y - 1].a) { memcpy(o, o - dw, (size_t)dw * 4); continue; } // (larger: the same row again)
            std::fill(r.begin(), r.end(), .0f);
            for (int32_t j = 0; j < Y[y].n; j++) { const uint8_t *p = (const uint8_t *)(s + (int64_t)(Y[y].a + j) * sw + x1); const float k = Y[y].w[j]; float *q = r.data();
                for (int32_t x = 0; x < cw; x++, p += 4, q += 3) { q[0] += p[0] * k; q[1] += p[1] * k; q[2] += p[2] * k; } }
            for (int32_t x = 0; x < dw; x++) { float c[3] = {.5f, .5f, .5f}; const float *q = r.data() + (size_t)(X[x].a - x1) * 3;
                for (int32_t i = 0; i < X[x].n; i++, q += 3) { const float k = X[x].w[i]; c[0] += q[0] * k; c[1] += q[1] * k; c[2] += q[2] * k; }
                o[x] = 0xff000000u | (uint32_t)std::min(255.f, c[2]) << 16 | (uint32_t)std::min(255.f, c[1]) << 8 | (uint32_t)std::min(255.f, c[0]); }
        }
    };
    const int32_t n = std::max(1, std::min(8, (int32_t)std::thread::hardware_concurrency() / 2)); std::vector<std::thread> t;
    for (int32_t i = 1; i < n; i++) t.emplace_back(some, (int32_t)((int64_t)dh * i / n), (int32_t)((int64_t)dh * (i + 1) / n));
    some(0, dh / n); for (auto &q : t) q.join();
}
// A picture made smaller (dw <= cw, dh <= ch; cw x ch = the part of the source, sw px wide, that is used). Where a
// dot of DRAW's becomes whole px its edges stay exact.
inline void wlk_shrink(intptr_t to, int32_t dw, int32_t dh, intptr_t from, int32_t sw, int32_t cw, int32_t ch) {
    if (cw >= dw && ch >= dh && cw <= sw) wlk_view(to, dw, dh, from, sw, ch, 0, 0, cw, ch);
}
inline const char *wlk_text(int32_t what) { using namespace wlk; back = !P ? "" : what == 0 ? P->head : what == 1 ? P->in : P->edit; return back.c_str(); }
// Keeps what was edited in the open file (a new X block at its end). 1 = done.
inline int32_t wlk_keep(const char *path, const char *t) {
    using namespace wlk;
    if (!P) return 0;
    FILE *f = file(path, "r+b"); if (!f) return 0;
    size_t n = strlen(t); bytes d; d.push_back('X'); u32(d, n); d.insert(d.end(), t, t + n);
    int ok = !seek(f, P->good) && fwrite(d.data(), 1, d.size(), f) == d.size(); if (fclose(f)) ok = 0;
    if (ok) { P->good += d.size(); P->edit = t; } return ok;
}
