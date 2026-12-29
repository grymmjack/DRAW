#ifndef GJ_FILE_REPLACE_H
#define GJ_FILE_REPLACE_H
// -----------------------------------------------------------------------------
// file_replace.h - a finished file takes the place of the old one in one step.
//   gj_replace_file(tmp, dst)  tmp's bytes are on the disk first, then it gets dst's name:
//                              dst is the old file or the whole new one, never half of one.
//                              Both in the same folder. 1 done; 0 not: dst is as it was,
//                              tmp is still there.
// Paths NUL-terminated (p$ + CHR$(0)). Unit: DEV/file-ops/replace-unit.cpp
// -----------------------------------------------------------------------------
#ifdef _WIN32
#include <windows.h>
extern "C" int gj_replace_file(const char *tmp, const char *dst) {
    HANDLE h = CreateFileA(tmp, GENERIC_WRITE, 0, NULL, OPEN_EXISTING, 0, NULL);
    if (h == INVALID_HANDLE_VALUE) return 0;
    BOOL ok = FlushFileBuffers(h);
    CloseHandle(h);
    if (!ok) return 0;
    for (int i = 0; i < 20; i++) { // (a virus scanner or a viewer may hold dst for a moment)
        if (MoveFileExA(tmp, dst, MOVEFILE_REPLACE_EXISTING | MOVEFILE_WRITE_THROUGH)) return 1;
        DWORD e = GetLastError();
        if (e != ERROR_ACCESS_DENIED && e != ERROR_SHARING_VIOLATION) return 0;
        Sleep(50);
    }
    return 0;
}
#else
#include <errno.h>
#include <fcntl.h>
#include <stdio.h>
#include <sys/stat.h>
#include <unistd.h>
extern "C" int gj_replace_file(const char *tmp, const char *dst) {
    int f = open(tmp, O_RDWR);
    if (f < 0) return 0;
    struct stat st;
    if (stat(dst, &st) == 0 && S_ISREG(st.st_mode)) (void)!fchmod(f, st.st_mode & 0777); // (the old file's rights)
    // (EINVAL / ENOTSUP: a file system that has no fsync - not a failed write)
    int bad = fsync(f) != 0 && errno != EINVAL && errno != ENOTSUP;
    if (close(f) != 0) bad = 1;
    return !bad && rename(tmp, dst) == 0;
}
#endif
#endif
