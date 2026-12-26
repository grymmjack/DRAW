#ifndef GJ_FILE_OPS_H
#define GJ_FILE_OPS_H
// -----------------------------------------------------------------------------
// file_ops.h - what the file window (GUI/FILE-WINDOW) does with files and folders.
//   gj_fo_trash(path)     into the system's trash: 1 done, 0 it could not (no trash on
//                         that drive, no right to): nothing was touched
//   gj_fo_copy(src, dst)  a file or a whole folder; dst must not exist
//   gj_fo_move(src, dst)  the same, moved (renamed; to another drive: copied, then removed)
//   gj_fo_mkdir(path)     one folder
//   gj_fo_remove(path)    gone for good, a folder with what is in it
// 1 = done, 0 = not. Never a dialog, never an error BASIC would trap.
// Paths NUL-terminated (p$ + CHR$(0)). Links are moved / copied as links, never followed.
// Trash: [Linux] freedesktop.org Trash (~/.local/share/Trash, or .Trash-UID at the top of
// another drive), [macOS] NSFileManager trashItemAtURL, [Windows] the recycle bin.
// -----------------------------------------------------------------------------
#include <string>
#include <stdio.h>
#include <string.h>
#include <ctype.h>

#ifdef _WIN32
#include <windows.h>
#include <shellapi.h>

static std::string gj_fo_win(const char *p) {
    std::string s(p ? p : "");
    for (size_t i = 0; i < s.size(); i++) if (s[i] == '/') s[i] = '\\';
    while (s.size() > 3 && s[s.size() - 1] == '\\') s.erase(s.size() - 1);
    return s;
}
static int gj_fo_sh(UINT what, const std::string &a, const std::string &b, FILEOP_FLAGS more) {
    typedef int (WINAPI *fn)(LPSHFILEOPSTRUCTA);
    static fn f = NULL;
    if (!f) { HMODULE m = LoadLibraryA("shell32.dll"); if (m) f = (fn)(void *)GetProcAddress(m, "SHFileOperationA"); }
    if (!f || a.empty()) return 0;
    std::string from = a, to = b;
    from.push_back('\0'); to.push_back('\0'); // (with c_str's own: a double NUL)
    SHFILEOPSTRUCTA op;
    memset(&op, 0, sizeof op);
    op.wFunc = what; op.pFrom = from.c_str(); op.pTo = b.empty() ? NULL : to.c_str();
    op.fFlags = FOF_SILENT | FOF_NOCONFIRMATION | FOF_NOERRORUI | FOF_NOCONFIRMMKDIR | more;
    return f(&op) == 0 && !op.fAnyOperationsAborted;
}
static int gj_fo_there(const std::string &p) { return GetFileAttributesA(p.c_str()) != INVALID_FILE_ATTRIBUTES; }

extern "C" int gj_fo_trash(const char *p) {
    std::string s = gj_fo_win(p);
    if (s.size() < 4 || s[1] != ':' || !gj_fo_there(s)) return 0;
    char root[4] = { s[0], ':', '\\', 0 };
    if (GetDriveTypeA(root) != DRIVE_FIXED) return 0; // (no recycle bin there: it would be gone for good)
    return gj_fo_sh(FO_DELETE, s, "", FOF_ALLOWUNDO | FOF_WANTNUKEWARNING) && !gj_fo_there(s);
}
extern "C" int gj_fo_copy(const char *a, const char *b) {
    std::string s = gj_fo_win(a), d = gj_fo_win(b);
    if (gj_fo_there(d)) return 0;
    if (!(GetFileAttributesA(s.c_str()) & FILE_ATTRIBUTE_DIRECTORY)) return CopyFileA(s.c_str(), d.c_str(), TRUE) != 0;
    return gj_fo_sh(FO_COPY, s, d, 0);
}
extern "C" int gj_fo_move(const char *a, const char *b) {
    std::string s = gj_fo_win(a), d = gj_fo_win(b);
    if (gj_fo_there(d) && lstrcmpiA(s.c_str(), d.c_str()) != 0) return 0;
    if (MoveFileExA(s.c_str(), d.c_str(), MOVEFILE_COPY_ALLOWED)) return 1;
    return gj_fo_sh(FO_MOVE, s, d, 0);
}
extern "C" int gj_fo_mkdir(const char *p) { return CreateDirectoryA(gj_fo_win(p).c_str(), NULL) != 0; }
extern "C" int gj_fo_remove(const char *p) {
    std::string s = gj_fo_win(p);
    if (s.size() < 4) return 0;
    return gj_fo_sh(FO_DELETE, s, "", 0) && !gj_fo_there(s);
}

#else // ----- Linux, macOS -----
#include <dirent.h>
#include <errno.h>
#include <fcntl.h>
#include <stdlib.h>
#include <sys/stat.h>
#include <sys/time.h>
#include <time.h>
#include <unistd.h>

static std::string gj_fo_clean(const char *p) {
    std::string s(p ? p : "");
    while (s.size() > 1 && s[s.size() - 1] == '/') s.erase(s.size() - 1);
    return s;
}
static int gj_fo_there(const std::string &p) { struct stat st; return lstat(p.c_str(), &st) == 0; }

static int gj_fo_rm(const std::string &p) {
    struct stat st;
    if (lstat(p.c_str(), &st) != 0) return 0;
    if (!S_ISDIR(st.st_mode)) return unlink(p.c_str()) == 0;
    DIR *d = opendir(p.c_str());
    if (!d) return 0;
    int ok = 1;
    while (struct dirent *e = readdir(d)) {
        if (!strcmp(e->d_name, ".") || !strcmp(e->d_name, "..")) continue;
        if (!gj_fo_rm(p + "/" + e->d_name)) ok = 0;
    }
    closedir(d);
    return ok && rmdir(p.c_str()) == 0;
}

static int gj_fo_cp(const std::string &a, const std::string &b, int depth) {
    struct stat st;
    if (depth > 64 || lstat(a.c_str(), &st) != 0) return 0;
    if (S_ISLNK(st.st_mode)) {
        char to[4096];
        ssize_t n = readlink(a.c_str(), to, sizeof to - 1);
        if (n < 0) return 0;
        to[n] = 0;
        return symlink(to, b.c_str()) == 0;
    }
    if (S_ISDIR(st.st_mode)) {
        if (mkdir(b.c_str(), 0700) != 0) return 0;
        DIR *d = opendir(a.c_str());
        if (!d) return 0;
        int ok = 1;
        while (struct dirent *e = readdir(d)) {
            if (!strcmp(e->d_name, ".") || !strcmp(e->d_name, "..")) continue;
            if (!gj_fo_cp(a + "/" + e->d_name, b + "/" + e->d_name, depth + 1)) ok = 0;
        }
        closedir(d);
        chmod(b.c_str(), st.st_mode & 07777);
        return ok;
    }
    if (!S_ISREG(st.st_mode)) return 0; // (a pipe or a device)
    int in = open(a.c_str(), O_RDONLY);
    if (in < 0) return 0;
    int out = open(b.c_str(), O_WRONLY | O_CREAT | O_EXCL, st.st_mode & 0777);
    if (out < 0) { close(in); return 0; }
    static char buf[1 << 16];
    int ok = 1;
    for (;;) {
        ssize_t n = read(in, buf, sizeof buf);
        if (n == 0) break;
        if (n < 0) { ok = 0; break; }
        for (ssize_t at = 0; at < n;) {
            ssize_t w = write(out, buf + at, n - at);
            if (w <= 0) { ok = 0; break; }
            at += w;
        }
        if (!ok) break;
    }
    close(in);
    if (close(out) != 0) ok = 0;
    if (!ok) { unlink(b.c_str()); return 0; }
    struct timeval tv[2];
    tv[0].tv_sec = st.st_atime; tv[0].tv_usec = 0; tv[1].tv_sec = st.st_mtime; tv[1].tv_usec = 0;
    utimes(b.c_str(), tv); // (its date goes with it)
    return 1;
}

extern "C" int gj_fo_copy(const char *a, const char *b) {
    std::string s = gj_fo_clean(a), d = gj_fo_clean(b);
    if (s.empty() || d.empty() || gj_fo_there(d) || d.compare(0, s.size() + 1, s + "/") == 0) return 0;
    if (gj_fo_cp(s, d, 0)) return 1;
    return 0;
}
extern "C" int gj_fo_move(const char *a, const char *b) {
    std::string s = gj_fo_clean(a), d = gj_fo_clean(b);
    if (s.size() < 2 || d.empty() || d.compare(0, s.size() + 1, s + "/") == 0) return 0;
    struct stat x, y;
    if (lstat(s.c_str(), &x) != 0) return 0;
    // (there already: only its own name in other letters, on a disk that takes them as one)
    if (lstat(d.c_str(), &y) == 0 && (x.st_dev != y.st_dev || x.st_ino != y.st_ino)) return 0;
    if (rename(s.c_str(), d.c_str()) == 0) return 1;
    if (errno != EXDEV) return 0;
    if (!gj_fo_cp(s, d, 0)) return 0;
    return gj_fo_rm(s);
}
extern "C" int gj_fo_mkdir(const char *p) { return mkdir(gj_fo_clean(p).c_str(), 0777) == 0; }
extern "C" int gj_fo_remove(const char *p) {
    std::string s = gj_fo_clean(p);
    if (s.size() < 2) return 0;
    return gj_fo_rm(s);
}

#ifdef __APPLE__
#include <dlfcn.h>
#include <objc/objc.h>
#include <objc/runtime.h>
extern "C" int gj_fo_trash(const char *p) {
    std::string s = gj_fo_clean(p);
    if (s.size() < 2 || !gj_fo_there(s)) return 0;
    void *send = dlsym(RTLD_DEFAULT, "objc_msgSend");
    id (*cls)(const char *) = (id (*)(const char *))dlsym(RTLD_DEFAULT, "objc_getClass");
    SEL (*sel)(const char *) = (SEL (*)(const char *))dlsym(RTLD_DEFAULT, "sel_registerName");
    if (!send || !cls || !sel) return 0;
    id str = ((id (*)(id, SEL, const char *))send)(cls("NSString"), sel("stringWithUTF8String:"), s.c_str());
    if (!str) return 0;
    id url = ((id (*)(id, SEL, id))send)(cls("NSURL"), sel("fileURLWithPath:"), str);
    id fm = ((id (*)(id, SEL))send)(cls("NSFileManager"), sel("defaultManager"));
    if (!url || !fm) return 0;
    return ((BOOL (*)(id, SEL, id, void *, void *))send)(fm, sel("trashItemAtURL:resultingItemURL:error:"), url, NULL, NULL) ? 1 : 0;
}
#else
static int gj_fo_dirs(const std::string &p, mode_t mode) { // (and the folders above it)
    for (size_t i = 1; i < p.size(); i++) if (p[i] == '/') mkdir(p.substr(0, i).c_str(), 0755);
    mkdir(p.c_str(), mode);
    struct stat st;
    return stat(p.c_str(), &st) == 0 && S_ISDIR(st.st_mode);
}
// s (whole path) into the trash folder t; its note says where it was: named from `top` on
static int gj_fo_into(const std::string &s, const std::string &t, const std::string &top) {
    if (!gj_fo_dirs(t, 0700) || !gj_fo_dirs(t + "/files", 0700) || !gj_fo_dirs(t + "/info", 0700)) return 0;
    std::string nm = s.substr(s.rfind('/') + 1), use = nm, info;
    int fd = -1;
    for (int i = 2; i < 10000; i++) {
        info = t + "/info/" + use + ".trashinfo";
        if (!gj_fo_there(t + "/files/" + use)) {
            fd = open(info.c_str(), O_WRONLY | O_CREAT | O_EXCL, 0600);
            if (fd >= 0) break;
            if (errno != EEXIST) return 0;
        }
        size_t dot = nm.rfind('.');
        if (dot == std::string::npos || dot == 0) dot = nm.size();
        use = nm.substr(0, dot) + " " + std::to_string(i) + nm.substr(dot);
    }
    if (fd < 0) return 0;
    std::string where = top.empty() ? s : s.substr(top.size() == 1 ? 1 : top.size() + 1), enc;
    for (size_t i = 0; i < where.size(); i++) {
        unsigned char c = (unsigned char)where[i];
        if (isalnum(c) || strchr("/-_.~", c)) enc.push_back((char)c);
        else { char h[4]; snprintf(h, sizeof h, "%%%02X", c); enc += h; }
    }
    char when[40];
    time_t now = time(NULL);
    struct tm tm;
    localtime_r(&now, &tm);
    strftime(when, sizeof when, "%Y-%m-%dT%H:%M:%S", &tm);
    std::string txt = "[Trash Info]\nPath=" + enc + "\nDeletionDate=" + when + "\n";
    int ok = write(fd, txt.data(), txt.size()) == (ssize_t)txt.size();
    if (close(fd) != 0) ok = 0;
    if (ok && rename(s.c_str(), (t + "/files/" + use).c_str()) == 0) return 1;
    unlink(info.c_str());
    return 0;
}
extern "C" int gj_fo_trash(const char *p) {
    std::string s = gj_fo_clean(p);
    struct stat st, up;
    if (s.size() < 2 || s[0] != '/' || lstat(s.c_str(), &st) != 0) return 0;
    const char *x = getenv("XDG_DATA_HOME"), *h = getenv("HOME");
    std::string home = (x && x[0] == '/') ? std::string(x) : (h && h[0] == '/') ? std::string(h) + "/.local/share" : "";
    if (!home.empty() && gj_fo_dirs(home, 0700) && stat(home.c_str(), &up) == 0 && up.st_dev == st.st_dev)
        return gj_fo_into(s, home + "/Trash", "");
    // another drive: the trash at its top
    std::string top = s.substr(0, s.rfind('/')), above;
    if (top.empty()) top = "/";
    while (top.size() > 1) {
        above = top.substr(0, top.rfind('/'));
        if (above.empty()) above = "/";
        if (lstat(above.c_str(), &up) != 0 || up.st_dev != st.st_dev) break;
        top = above;
    }
    return gj_fo_into(s, (top.size() == 1 ? "" : top) + "/.Trash-" + std::to_string((unsigned long)getuid()), top);
}
#endif
#endif
#endif
