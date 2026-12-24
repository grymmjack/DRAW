#ifndef GJ_DIR_MAKE_H
#define GJ_DIR_MAKE_H
// -----------------------------------------------------------------------------
// gj_dir_make(path) - 1 when the folder is there now: made here, or by another
// DRAW between the caller's _DIREXISTS and this call. MKDIR raises error 75 on
// that race: two DRAWs starting together, and one gave up (PATHS_ensure_dir).
// gj_file_new(path) - 1 when the file was made here, 0 when it was there already (or
// cannot be made): of several DRAWs asking at once, one gets it (a registry slot).
// gj_file_remove(path) - 1 when the file is gone now, whoever deleted it (KILL raises
// error 53 / 75 when another DRAW was first).
// Pass the path NUL-terminated (p$ + CHR$(0)).
// -----------------------------------------------------------------------------
#include <errno.h>
#include <fcntl.h>
#include <stdio.h>
#ifdef _WIN32
#include <direct.h>
#include <io.h>
#include <sys/stat.h>
extern "C" int32_t gj_dir_make(const char *p) { return p && (_mkdir(p) == 0 || errno == EEXIST) ? 1 : 0; }
extern "C" int32_t gj_file_new(const char *p) {
    int f = p ? _open(p, _O_CREAT | _O_EXCL | _O_WRONLY, _S_IREAD | _S_IWRITE) : -1;
    if (f < 0) return 0;
    _close(f); return 1;
}
#else
#include <sys/stat.h>
#include <unistd.h>
extern "C" int32_t gj_file_new(const char *p) {
    int f = p ? open(p, O_CREAT | O_EXCL | O_WRONLY, 0666) : -1;
    if (f < 0) return 0;
    close(f); return 1;
}
extern "C" int32_t gj_dir_make(const char *p) { return p && (mkdir(p, 0777) == 0 || errno == EEXIST) ? 1 : 0; }
#endif
extern "C" int32_t gj_file_remove(const char *p) { return p && (remove(p) == 0 || errno == ENOENT) ? 1 : 0; }
#endif
