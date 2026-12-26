// DEV/file-ops/unit.cpp - native/file_ops.h checked in a scratch folder [Linux, macOS]
//   g++ -std=gnu++20 -Wall -o /tmp/fo-unit DEV/file-ops/unit.cpp && /tmp/fo-unit
// The trash used is the scratch folder's own (XDG_DATA_HOME), never the user's.
#include "../../native/file_ops.h"
static int bad = 0;
static void ok(int v, const char *what) { printf("%s %s\n", v ? "ok  " : "FAIL", what); if (!v) bad++; }
static void put(const std::string &p, const char *t) { FILE *f = fopen(p.c_str(), "wb"); fputs(t, f); fclose(f); }
static std::string get(const std::string &p) { char b[999]; FILE *f = fopen(p.c_str(), "rb"); if (!f) return "-"; size_t n = fread(b, 1, sizeof b, f); fclose(f); return std::string(b, n); }
int main() {
    char t[] = "/tmp/fo-unit-XXXXXX";
    std::string d = mkdtemp(t);
    setenv("XDG_DATA_HOME", (d + "/data").c_str(), 1);
    ok(gj_fo_mkdir((d + "/a").c_str()), "mkdir"); ok(!gj_fo_mkdir((d + "/a").c_str()), "mkdir: there already");
    gj_fo_mkdir((d + "/a/in side").c_str()); put(d + "/a/one.txt", "1"); put(d + "/a/in side/two.txt", "22");
    ok(symlink("one.txt", (d + "/a/link").c_str()) == 0, "a link");
    ok(gj_fo_copy((d + "/a").c_str(), (d + "/b").c_str()) && get(d + "/b/in side/two.txt") == "22", "copy a folder");
    struct stat st; ok(lstat((d + "/b/link").c_str(), &st) == 0 && S_ISLNK(st.st_mode), "a link stays a link");
    ok(!gj_fo_copy((d + "/a").c_str(), (d + "/b").c_str()), "copy: never over something");
    ok(!gj_fo_copy((d + "/a").c_str(), (d + "/a/c").c_str()) && !gj_fo_there(d + "/a/c"), "copy: never into itself");
    ok(!gj_fo_move((d + "/a").c_str(), (d + "/a/c").c_str()), "move: never into itself");
    ok(!gj_fo_move((d + "/a/one.txt").c_str(), (d + "/b/one.txt").c_str()) && get(d + "/a/one.txt") == "1", "move: never over something");
    ok(gj_fo_move((d + "/a/one.txt").c_str(), (d + "/a/uno.txt").c_str()) && get(d + "/a/uno.txt") == "1" && !gj_fo_there(d + "/a/one.txt"), "rename");
#ifndef __APPLE__
    ok(gj_fo_trash((d + "/a/uno.txt").c_str()) && !gj_fo_there(d + "/a/uno.txt") && get(d + "/data/Trash/files/uno.txt") == "1", "trash a file");
    std::string i = get(d + "/data/Trash/info/uno.txt.trashinfo");
    ok(i.find("[Trash Info]\nPath=" + d + "/a/uno.txt\nDeletionDate=20") == 0, "its note");
    put(d + "/a/uno.txt", "again");
    ok(gj_fo_trash((d + "/a/uno.txt").c_str()) && get(d + "/data/Trash/files/uno 2.txt") == "again", "the same name again");
    ok(gj_fo_trash((d + "/a/in side").c_str()) && get(d + "/data/Trash/files/in side/two.txt") == "22" && get(d + "/data/Trash/info/in side.trashinfo").find("in%20side") != std::string::npos, "trash a folder");
#endif
    ok(!gj_fo_trash((d + "/nothing").c_str()) && !gj_fo_trash("/") && !gj_fo_trash(""), "trash: nothing there, /, empty");
    ok(gj_fo_remove(d.c_str()) && !gj_fo_there(d), "remove a folder");
    printf("%s\n", bad ? "FAILED" : "all right");
    return bad;
}
