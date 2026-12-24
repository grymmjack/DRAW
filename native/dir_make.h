#ifndef GJ_DIR_MAKE_H
#define GJ_DIR_MAKE_H
// -----------------------------------------------------------------------------
// gj_dir_make(path) - 1 when the folder is there now: made here, or by another
// DRAW between the caller's _DIREXISTS and this call. MKDIR raises error 75 on
// that race: two DRAWs starting together, and one gave up (PATHS_ensure_dir).
// Pass the path NUL-terminated (p$ + CHR$(0)).
// -----------------------------------------------------------------------------
#include <errno.h>
#ifdef _WIN32
#include <direct.h>
extern "C" int32_t gj_dir_make(const char *p) { return p && (_mkdir(p) == 0 || errno == EEXIST) ? 1 : 0; }
#else
#include <sys/stat.h>
extern "C" int32_t gj_dir_make(const char *p) { return p && (mkdir(p, 0777) == 0 || errno == EEXIST) ? 1 : 0; }
#endif
#endif
