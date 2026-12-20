#ifndef GJ_CRASH_EXIT_H
#define GJ_CRASH_EXIT_H
// -----------------------------------------------------------------------------
// Crash exit for QA / headless runs (CORE/QA-SYNC.BI, DRAW.BAS). QB64-PE's own
// SIGSEGV handler logs and re-raises, so the OS crash reporter runs: on the Mac a
// "DRAW.run quit unexpectedly" box stayed over the canvas for the whole next QA
// run (2026-12-17), on Windows a WER box. With gj_crash_exit_install() a fatal
// signal writes "DRAW: fatal signal N" + a backtrace to stderr (the harness keeps
// DRAW's console log) and ends the process with 128 + N - no crash report, no box.
// Installed only for QA (--option QA_SYNC, DRAW_CRASH_EXIT=1) and DRAW_HEADLESS:
// a user's DRAW keeps the OS crash reporter. SIGFPE stays QB64-PE's (error 11).
// -----------------------------------------------------------------------------
#include <csignal>
#include <cstring>
#if defined(_WIN32)
#include <windows.h>
static LONG WINAPI gj_ce_filter(EXCEPTION_POINTERS *e) {
    char m[112];
    unsigned long code = (e && e->ExceptionRecord) ? (unsigned long)e->ExceptionRecord->ExceptionCode : 0UL;
    int n = wsprintfA(m, "DRAW: fatal exception 0x%08lX - exiting without the crash report (DRAW_CRASH_EXIT)\r\n", code);
    DWORD w = 0;
    WriteFile(GetStdHandle(STD_ERROR_HANDLE), m, (DWORD)n, &w, NULL);
    ExitProcess(139);
    return EXCEPTION_EXECUTE_HANDLER;
}
extern "C" void gj_crash_exit_install(void) {
    SetErrorMode(SetErrorMode(0) | SEM_FAILCRITICALERRORS | SEM_NOGPFAULTERRORBOX);
    SetUnhandledExceptionFilter(gj_ce_filter);
}
#else
#include <execinfo.h>
#include <unistd.h>
static void gj_ce_put(const char *s) { (void)!write(2, s, strlen(s)); }
static void gj_ce_handler(int sig) {
    char num[8];
    int k = 0, s = sig;
    char tmp[8];
    do { tmp[k++] = (char)('0' + s % 10); s /= 10; } while (s && k < 7);
    for (int i = 0; i < k; i++) num[i] = tmp[k - 1 - i];
    num[k] = 0;
    gj_ce_put("DRAW: fatal signal ");
    gj_ce_put(num);
    gj_ce_put(" - exiting without the OS crash report (DRAW_CRASH_EXIT); backtrace:\n");
    void *bt[64];
    int n = backtrace(bt, 64);
    backtrace_symbols_fd(bt, n, 2);
    _exit(128 + sig);
}
extern "C" void gj_crash_exit_install(void) {
    struct sigaction sa;
    memset(&sa, 0, sizeof sa);
    sa.sa_handler = gj_ce_handler;
    sigemptyset(&sa.sa_mask);
    sa.sa_flags = SA_RESETHAND | SA_NODEFER; // a fault inside the handler ends the process the old way
    sigaction(SIGSEGV, &sa, NULL);
    sigaction(SIGBUS, &sa, NULL);
    sigaction(SIGILL, &sa, NULL);
    sigaction(SIGABRT, &sa, NULL);
}
#endif
#endif
