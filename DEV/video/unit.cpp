// DEV/video/unit.cpp - native/video_out.h (a video through ffmpeg) and native/video_os.h (the system's own encoder)
//   g++ -std=c++17 -O2 -Wall -pthread -o /tmp/vdo DEV/video/unit.cpp && /tmp/vdo FOLDER [ffmpeg | -]   (- = none here: only the system's own)
// Windows: + -lole32; macOS: clang++, nothing more.
#include "../../native/video_os.h"
#include <chrono>
#include <math.h>
#include <stdlib.h>
static int good = 0, bad = 0;
static void ok(bool b, const char *t) { b ? good++ : bad++; if (!b) printf("FAILED: %s\n", t); }
static void nap(int ms) { std::this_thread::sleep_for(std::chrono::milliseconds(ms)); }
static int64_t size_of(const std::string &p) { FILE *f = fopen(p.c_str(), "rb"); if (!f) return -1; fseek(f, 0, SEEK_END); int64_t n = ftell(f); fclose(f); return n; }
static int feed(int w, int h, int n) { // = the state it ended with
    std::vector<uint32_t> p(w * h);
    for (int i = 0; i < n; i++) {
        for (int y = 0; y < h; y++) for (int x = 0; x < w; x++) p[y * w + x] = 0xff000000u | ((x / 16 + y / 16 + i / 5) & 1 ? 0x3050c0 : 0xf0c040);
        int r; while ((r = vdo_frame((intptr_t)p.data())) == 0) nap(1);
        if (r < 0) break;
    }
    vdo_finish(); for (int i = 0; i < 6000 && vdo_state() == 1; i++) nap(5);
    int s = vdo_state(); return s;
}
int main(int c, char **v) {
    std::string d = std::string(c > 1 ? v[1] : ".") + "/", ff = c > 2 ? v[2] : "ffmpeg", lg = d + "log.txt", o = d + "a b.mp4";
    std::string a = ff + "\n-y\n-loglevel\nerror\n-f\nrawvideo\n-pix_fmt\nbgra\n-s\n320x200\n-r\n30\n-i\n-\n";
    if (ff != "-") {
    ok(vdo_open_ffmpeg((a + "-pix_fmt\nyuv420p\n" + o).c_str(), lg.c_str(), 320, 200) == 1, "ffmpeg starts"); ok(feed(320, 200, 60) == 2, "a video is made"); ok(size_of(o) > 1000, "the file is there (its name has a space)"); vdo_cancel(); ok(vdo_state() == 0, "nothing runs");
    ok(vdo_open_ffmpeg((a + d + "no such folder/x.mp4").c_str(), lg.c_str(), 320, 200) == 1, "starts"); ok(feed(320, 200, 60) == -1, "a file it can't write: it says so"); ok(strlen(vdo_said()) > 5, "and why"); printf("it said: %s\n", vdo_said()); vdo_cancel();
    ok(vdo_open_ffmpeg("no-such-program-here\nx", lg.c_str(), 8, 8) == 0 || feed(8, 8, 3) == -1, "no such program"); vdo_cancel();
    ok(vdo_open_ffmpeg((a + d + "c.mp4").c_str(), lg.c_str(), 320, 200) == 1, "starts"); std::vector<uint32_t> p(320 * 200); for (int i = 0; i < 4; i++) vdo_frame((intptr_t)p.data()); vdo_cancel(); ok(vdo_state() == 0, "cancelled in the middle"); }
    // the sound: two seconds of a 440 Hz tone, float, 32000 a second -> 48000, cut to 1.5 s and faded
    std::vector<float> t(64000 * 2); for (int i = 0; i < 64000; i++) { t[i * 2] = .5f * sinf(i * 6.2831853f * 440 / 32000); t[i * 2 + 1] = -t[i * 2]; }
    std::string w = d + "a b.wav"; vdo::pcm q; ok(vdo_wav(w.c_str(), (intptr_t)t.data(), t.size() * 4, 260, 8, 32000, 1500) == 1500, "1.5 s of sound"); ok(q.load(w) && q.rate == 48000 && q.d.size() == 72000 * 2, "read again: 48000 a second");
    int hi = 0, end = 0, cross = 0; bool other = true; for (int i = 0; i < 72000; i++) { int v = q.d[i * 2]; if (i < 24000) hi = std::max(hi, abs(v)); if (i > 71000) end = std::max(end, abs(v)); if (i && i < 24000 && (v >= 0) != (q.d[i * 2 - 2] >= 0)) cross++; if (abs(v + q.d[i * 2 + 1]) > 1) other = false; }
    ok(abs(hi - 16383) < 60, "as loud"); ok(abs(cross - 440) < 3, "the same note"); ok(end < 400, "faded out"); ok(other, "left and right stay apart"); ok(q.left(1) == 48000 && q.left(9) == 72000, "a piece at a time");
    std::vector<int16_t> t2(44100, 8192); std::string w2 = d + "m.wav"; ok(vdo_wav(w2.c_str(), (intptr_t)t2.data(), t2.size() * 2, 130, 2, 44100, 60000) == 1000 && q.load(w2) && q.rate == 44100 && q.d.size() == 88200 && q.d[88199] == 8192, "one channel, 44100, short: as it is, no fade"); ok(vdo_wav(w2.c_str(), (intptr_t)t2.data(), 100, 7, 2, 44100, 1000) == 0, "samples of no kind it knows");
    if (vdo_has_os()) {
    std::string m = d + "os.mp4"; int r = vdo_open_os(m.c_str(), lg.c_str(), 640, 400, 30, 2000000, ""); ok(r == 1, "the system's encoder starts");
    if (r == 1) { ok(feed(640, 400, 90) == 2, "it makes a video"); printf("the system's: %lld bytes; %s\n", (long long)size_of(m), vdo_said()); ok(size_of(m) > 1000, "the file is there"); } else printf("it said: %s\n", vdo_said());
    m = d + "os-sound.mp4"; ok(vdo_open_os(m.c_str(), lg.c_str(), 640, 400, 30, 2000000, w.c_str()) == 1 && feed(640, 400, 90) == 2, "with sound"); printf("with sound: %lld bytes; %s\n", (long long)size_of(m), vdo_said());
    vdo_cancel(); }
    printf("%d checks, %d failed\n", good + bad, bad); return bad != 0;
}
