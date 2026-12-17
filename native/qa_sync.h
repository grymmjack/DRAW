#ifndef GJ_QA_SYNC_H
#define GJ_QA_SYNC_H
// -----------------------------------------------------------------------------
// QA frame sync (CORE/QA-SYNC). A QA run passes --option QA_SYNC=<file>; DRAW then
// rewrites one fixed 16-byte record at the start of that file at the end of every
// main-loop pass, and the harness waits on it instead of sleeping a fixed time:
// a wait ends once DRAW has run a few frames and the last ones were settled (no
// input, nothing left to redraw). Off unless the option is given.
//   gj_qa_sync_open(path)  -1 = open, 0 = could not create it
//   gj_qa_sync_write(frame, inputs, streak, flags)
//     four little-endian uint32: frames run, frames that saw input, settled frames
//     in a row up to this one, flags (bit 0 = this frame settled).
//   gj_qa_hash(p, n)  FNV-1a of n bytes at p (a modal dialog's frame: did the picture
//     change? - CORE/QA-SYNC QASYNC_dialog_frame)
// One write() / WriteFile at offset 0 per frame; a reader sees the old or the new
// record (16 bytes never straddle a page).
// -----------------------------------------------------------------------------
#include <cstdint>
#include <cstring>
#if defined(_WIN32)
#include <windows.h>
static HANDLE gj_qs_h = INVALID_HANDLE_VALUE;
extern "C" int32_t gj_qa_sync_open(const char *p) {
    if (gj_qs_h != INVALID_HANDLE_VALUE) return -1;
    gj_qs_h = CreateFileA(p, GENERIC_WRITE, FILE_SHARE_READ | FILE_SHARE_WRITE | FILE_SHARE_DELETE,
                          NULL, CREATE_ALWAYS, FILE_ATTRIBUTE_NORMAL, NULL);
    return gj_qs_h == INVALID_HANDLE_VALUE ? 0 : -1;
}
static void gj_qs_put(const uint32_t *rec) {
    if (gj_qs_h == INVALID_HANDLE_VALUE) return;
    OVERLAPPED ov; memset(&ov, 0, sizeof ov);
    DWORD n = 0;
    WriteFile(gj_qs_h, rec, 16, &n, &ov);
}
#else
#include <fcntl.h>
#include <unistd.h>
static int gj_qs_fd = -1;
extern "C" int32_t gj_qa_sync_open(const char *p) {
    if (gj_qs_fd >= 0) return -1;
    gj_qs_fd = open(p, O_WRONLY | O_CREAT | O_TRUNC | O_CLOEXEC, 0644);
    return gj_qs_fd >= 0 ? -1 : 0;
}
static void gj_qs_put(const uint32_t *rec) {
    if (gj_qs_fd < 0) return;
    ssize_t n = pwrite(gj_qs_fd, rec, 16, 0);
    (void)n;
}
#endif
extern "C" void gj_qa_sync_write(int32_t frame, int32_t inputs, int32_t streak, int32_t flags) {
    uint32_t rec[4];
    uint32_t v[4] = {(uint32_t)frame, (uint32_t)inputs, (uint32_t)streak, (uint32_t)flags};
    for (int i = 0; i < 4; i++) { // little-endian on every host
        unsigned char *b = (unsigned char *)&rec[i];
        b[0] = v[i] & 255; b[1] = (v[i] >> 8) & 255; b[2] = (v[i] >> 16) & 255; b[3] = v[i] >> 24;
    }
    gj_qs_put(rec);
}
extern "C" uint32_t gj_qa_hash(intptr_t p, int32_t n) { // (a QB64-PE _OFFSET arrives as an integer)
    const unsigned char *b = (const unsigned char *)p;
    uint64_t h = 1469598103934665603ULL;
    int32_t i = 0;
    for (; i + 8 <= n; i += 8) { uint64_t w; memcpy(&w, b + i, 8); h = (h ^ w) * 1099511628211ULL; }
    for (; i < n; i++) h = (h ^ b[i]) * 1099511628211ULL;
    return (uint32_t)(h ^ (h >> 32));
}
#endif
