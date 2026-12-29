// native/video_out.h - pictures into a video (vdo_): through the user's ffmpeg, or the encoder Windows /
// macOS have themselves (native/video_os.h). DRAW ships none: x264 is GPL. TOOLS/WALK-VIDEO uses it.
//
// vdo_open_ffmpeg starts it with raw BGRA pictures on its standard input; a thread writes them, so
// vdo_frame only copies (0 = 6 are waiting, come again). vdo_finish: no more come; vdo_state tells when
// it ended and how. What ffmpeg says goes to a log file, vdo_said = its last lines.
//
// [Linux / macOS] a pipe nobody reads raises SIGPIPE, which would end DRAW: blocked in the thread that
// writes. The pipe's ends are closed in every other child (O_CLOEXEC), else ffmpeg never sees its end.
// [Windows] CreateProcess without a window (popen would flash a console).
//
// (c) 2026 grymmjack - MIT License
#pragma once
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include <algorithm>
#include <atomic>
#include <chrono>
#include <condition_variable>
#include <deque>
#include <mutex>
#include <string>
#include <thread>
#include <vector>
#ifdef _WIN32
#include <windows.h>
#else
#include <errno.h>
#include <fcntl.h>
#include <signal.h>
#include <spawn.h>
#include <sys/wait.h>
#include <unistd.h>
extern char **environ;
#endif

namespace vdo {
typedef std::vector<uint8_t> pic;
enum { WAITING = 6 };
struct sink { virtual ~sink() {} virtual bool put(const uint8_t *px, int w, int h, int64_t n) = 0; virtual bool end() = 0; virtual void stop() {} };

struct out {
    sink *s = 0; int w = 0, h = 0; std::thread th; std::mutex m; std::condition_variable go; std::deque<pic> q; std::vector<pic> spare;
    bool last = false; std::atomic<int> state{1}; std::atomic<bool> quit{false}; int64_t n = 0;
    void work() {
#ifndef _WIN32
        sigset_t g; sigemptyset(&g); sigaddset(&g, SIGPIPE); pthread_sigmask(SIG_BLOCK, &g, 0);
#endif
        bool ok = true;
        for (;;) {
            pic p; { std::unique_lock<std::mutex> l(m); go.wait(l, [&] { return !q.empty() || last || quit; }); if (quit || q.empty()) break; p.swap(q.front()); }
            ok = s->put(p.data(), w, h, n++);
            { std::lock_guard<std::mutex> l(m); q.pop_front(); if (spare.size() < WAITING) spare.push_back(std::move(p)); }
            if (!ok) break;
        }
        if (quit) s->stop(); else if (!s->end()) ok = false;
        state = ok && !quit ? 2 : -1;
    }
};
inline out *O = 0;
inline std::string logName, said;

#ifdef _WIN32
inline std::wstring wide(const std::string &t) { UINT cp = MultiByteToWideChar(CP_UTF8, MB_ERR_INVALID_CHARS, t.c_str(), -1, 0, 0) ? CP_UTF8 : CP_ACP; std::wstring r(MultiByteToWideChar(cp, 0, t.c_str(), -1, 0, 0), 0); MultiByteToWideChar(cp, 0, t.c_str(), -1, &r[0], r.size()); r.resize(wcslen(r.c_str())); return r; }
#endif
inline FILE *file(const std::string &p, const char *how) {
#ifdef _WIN32
    return _wfopen(wide(p).c_str(), wide(how).c_str());
#else
    return fopen(p.c_str(), how);
#endif
}
inline std::vector<std::string> lines(const char *t) { std::vector<std::string> r; std::string c; for (; *t; t++) if (*t == '\n') { r.push_back(c); c.clear(); } else c += *t; if (!c.empty()) r.push_back(c); return r; }

// a program that reads the pictures on its standard input
struct child : sink {
#ifdef _WIN32
    HANDLE in = 0, pr = 0;
    static std::wstring quoted(const std::string &a) { // (as the C runtime takes a command line apart)
        std::wstring s = wide(a), r = L"\""; size_t b = 0;
        for (wchar_t c : s) { if (c == L'\\') { b++; continue; } r.append(c == L'"' ? b * 2 + 1 : b, L'\\'); b = 0; r += c; }
        r.append(b * 2, L'\\'); return r + L"\"";
    }
    bool start(const std::vector<std::string> &a) {
        SECURITY_ATTRIBUTES sa = {sizeof sa, 0, TRUE}; HANDLE rd = 0;
        if (!CreatePipe(&rd, &in, &sa, 1 << 20)) return false;
        SetHandleInformation(in, HANDLE_FLAG_INHERIT, 0);
        HANDLE lg = CreateFileW(wide(logName).c_str(), GENERIC_WRITE, FILE_SHARE_READ, &sa, CREATE_ALWAYS, FILE_ATTRIBUTE_NORMAL, 0);
        std::wstring c; for (auto &x : a) { if (!c.empty()) c += L' '; c += quoted(x); }
        STARTUPINFOW si = {}; si.cb = sizeof si; si.dwFlags = STARTF_USESTDHANDLES; si.hStdInput = rd; si.hStdOutput = lg; si.hStdError = lg; PROCESS_INFORMATION pi = {};
        BOOL ok = CreateProcessW(0, &c[0], 0, 0, TRUE, CREATE_NO_WINDOW, 0, 0, &si, &pi);
        CloseHandle(rd); if (lg != INVALID_HANDLE_VALUE) CloseHandle(lg);
        if (!ok) { CloseHandle(in); in = 0; return false; }
        CloseHandle(pi.hThread); pr = pi.hProcess; return true;
    }
    bool put(const uint8_t *px, int w, int h, int64_t) override { size_t left = (size_t)w * h * 4; while (left) { DWORD k = 0; if (!WriteFile(in, px, (DWORD)std::min<size_t>(left, 1 << 20), &k, 0) || !k) return false; px += k; left -= k; } return true; }
    bool end() override { if (in) CloseHandle(in); in = 0; WaitForSingleObject(pr, INFINITE); DWORD c = 1; GetExitCodeProcess(pr, &c); CloseHandle(pr); pr = 0; return c == 0; }
    void stop() override { TerminateProcess(pr, 1); end(); }
#else
    int in = -1; pid_t pid = 0;
    bool start(const std::vector<std::string> &a) {
        int p[2]; if (pipe(p)) return false;
        fcntl(p[0], F_SETFD, FD_CLOEXEC); fcntl(p[1], F_SETFD, FD_CLOEXEC);
        std::vector<char *> v; for (auto &x : a) v.push_back((char *)x.c_str()); v.push_back(0);
        posix_spawn_file_actions_t f; posix_spawn_file_actions_init(&f); posix_spawn_file_actions_adddup2(&f, p[0], 0);
        posix_spawn_file_actions_addopen(&f, 1, logName.c_str(), O_WRONLY | O_CREAT | O_TRUNC, 0644); posix_spawn_file_actions_adddup2(&f, 1, 2);
        int r = posix_spawnp(&pid, v[0], &f, 0, v.data(), environ);
        posix_spawn_file_actions_destroy(&f); close(p[0]); in = p[1];
        if (r) { close(in); in = -1; return false; }
        return true;
    }
    bool put(const uint8_t *px, int w, int h, int64_t) override { size_t left = (size_t)w * h * 4; while (left) { ssize_t k = write(in, px, left); if (k < 0 && errno == EINTR) continue; if (k <= 0) return false; px += k; left -= k; } return true; }
    bool end() override {
        if (in >= 0) close(in);
        in = -1; int c = 0; pid_t r; while ((r = waitpid(pid, &c, 0)) < 0 && errno == EINTR) {}
        return r < 0 || (WIFEXITED(c) && WEXITSTATUS(c) == 0); // (r < 0: gj_reap_children had it; the file tells then)
    }
    void stop() override { kill(pid, SIGKILL); end(); }
#endif
};

// A 16-bit stereo .wav (vdo_wav's) for the system's encoders, handed out a piece at a time.
struct pcm {
    std::vector<int16_t> d; int rate = 0; size_t at = 0; // frames: d.size() / 2
    bool load(const std::string &p) {
        d.clear(); rate = 0; at = 0; if (p.empty()) return false;
        FILE *f = file(p, "rb"); uint8_t b[44]; if (!f) return false;
        bool ok = fread(b, 1, 44, f) == 44 && !memcmp(b, "RIFF", 4) && !memcmp(b + 36, "data", 4) && b[22] == 2 && b[34] == 16; uint32_t n = 0;
        if (ok) { memcpy(&rate, b + 24, 4); memcpy(&n, b + 40, 4); d.resize(n / 4 * 2); d.resize(fread(d.data(), 4, d.size() / 2, f) * 2); }
        fclose(f); return ok && !d.empty();
    }
    size_t left(double sec) const { size_t to = std::min(d.size() / 2, (size_t)(sec * rate)); return to > at ? to - at : 0; } // (until that moment)
};

inline int32_t begin(sink *s, int w, int h) { O = new out; O->s = s; O->w = w; O->h = h; O->th = std::thread([] { O->work(); }); return 1; }
} // namespace vdo

// Ends it now, whatever it was doing (what it has written so far stays on the disk).
inline void vdo_cancel() {
    using namespace vdo;
    if (!O) return;
    if (O->state == 1) { { std::lock_guard<std::mutex> l(O->m); O->quit = true; } O->go.notify_one(); }
    O->th.join(); delete O->s; delete O; O = 0;
}
// args: a line each, the program first. The pictures are w x h, BGRA. 1 = it runs.
inline int32_t vdo_open_ffmpeg(const char *args, const char *logfile, int32_t w, int32_t h) {
    using namespace vdo;
    vdo_cancel(); logName = logfile; child *c = new child; std::vector<std::string> a = lines(args);
    if (a.empty() || !c->start(a)) { delete c; return 0; }
    return begin(c, w, h);
}
// 1 = taken, 0 = come again in a moment, -1 = it has ended
inline int32_t vdo_frame(intptr_t px) {
    using namespace vdo;
    if (!O || O->state != 1) return -1;
    pic p; { std::lock_guard<std::mutex> l(O->m); if (O->q.size() >= WAITING) return 0; if (!O->spare.empty()) { p.swap(O->spare.back()); O->spare.pop_back(); } }
    p.resize((size_t)O->w * O->h * 4); memcpy(p.data(), (void *)px, p.size());
    { std::lock_guard<std::mutex> l(O->m); O->q.push_back(std::move(p)); } O->go.notify_one(); return 1;
}
inline void vdo_finish() { using namespace vdo; if (!O) return; { std::lock_guard<std::mutex> l(O->m); O->last = true; } O->go.notify_one(); }
// 0 nothing, 1 at work, 2 done, -1 it went wrong
inline int32_t vdo_state() { return vdo::O ? (int32_t)vdo::O->state : 0; }
// The last lines of the log file (up to 400 characters).
inline const char *vdo_said() {
    using namespace vdo;
    said.clear(); FILE *f = logName.empty() ? 0 : file(logName, "rb"); if (!f) return "";
    char b[401]; fseek(f, 0, SEEK_END); long n = ftell(f); fseek(f, n > 400 ? n - 400 : 0, SEEK_SET); said.assign(b, fread(b, 1, 400, f)); fclose(f);
    while (!said.empty() && (said.back() == '\n' || said.back() == '\r')) said.pop_back();
    return said.c_str();
}

// Sound samples (mem: bytes of them; type = _MEM's 130 int16, 132 int32, 260 float, 1153 uint8; each = bytes of one frame)
// to a 16-bit stereo .wav, ms long at most, its last second faded out when it is cut. 44100 stays, any other rate
// becomes 48000: what AAC takes everywhere. = its length in ms, 0 = not written.
inline int32_t vdo_wav(const char *path, intptr_t mem, int64_t bytes, int32_t type, int32_t each, int32_t rate, int32_t ms) {
    int b = type == 130 ? 2 : type == 1153 ? 1 : type == 132 || type == 260 ? 4 : 0;
    if (!b || !mem || each < b || rate < 1 || bytes < each || ms < 1) return 0;
    const uint8_t *m = (const uint8_t *)mem; int64_t n = bytes / each; int ch = each / b, to = rate == 44100 ? 44100 : 48000;
    auto one = [&](int64_t i, int c) -> double {
        const uint8_t *p = m + std::min(i, n - 1) * each + (c && ch > 1 ? b : 0); double v = 0;
        if (type == 130) { int16_t x; memcpy(&x, p, 2); v = x / 32768.0; } else if (type == 132) { int32_t x; memcpy(&x, p, 4); v = x / 2147483648.0; } else if (type == 1153) v = (*p - 128) / 128.0; else { float x; memcpy(&x, p, 4); v = x; }
        return v == v ? v : 0;
    };
    int64_t all = (int64_t)((double)n * to / rate), want = (int64_t)ms * to / 1000, k = std::min(all, want), fade = all > want ? std::min<int64_t>(to, k) : 0;
    if (k < 1 || k > 0x3fffff00) return 0;
    FILE *f = vdo::file(path, "wb"); if (!f) return 0;
    uint32_t z = (uint32_t)(k * 4), u[] = {z + 36, 16, (uint32_t)to, (uint32_t)to * 4, z}; uint16_t w[] = {1, 2, 4, 16};
    fwrite("RIFF", 1, 4, f); fwrite(u, 4, 1, f); fwrite("WAVEfmt ", 1, 8, f); fwrite(u + 1, 4, 1, f); fwrite(w, 2, 2, f); fwrite(u + 2, 4, 2, f); fwrite(w + 2, 2, 2, f); fwrite("data", 1, 4, f); fwrite(u + 4, 4, 1, f);
    std::vector<int16_t> o; bool ok = true;
    for (int64_t i = 0; i < k && ok;) {
        o.clear();
        for (; i < k && o.size() < 65536; i++) {
            double at = (double)i * rate / to, r = at - (int64_t)at, g = k - i < fade ? (double)(k - i) / fade : 1;
            for (int c = 0; c < 2; c++) { double v = one((int64_t)at, c) * (1 - r) + (r > 0 ? one((int64_t)at + 1, c) * r : 0); v = std::max(-1.0, std::min(1.0, v * g)) * 32767; o.push_back((int16_t)(v < 0 ? v - .5 : v + .5)); }
        }
        ok = fwrite(o.data(), 2, o.size(), f) == o.size();
    }
    if (fclose(f)) ok = false;
    return ok ? (int32_t)(k * 1000 / to) : 0;
}
