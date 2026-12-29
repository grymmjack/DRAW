// DEV/file-ops/replace-unit.cpp - native/file_replace.h in a scratch folder [Linux, macOS]
//   g++ -std=gnu++20 -Wall -o /tmp/fr-unit DEV/file-ops/replace-unit.cpp && /tmp/fr-unit
#include "../../native/file_replace.h"
#include <stdlib.h>
#include <string>
static int bad = 0;
static void ok(int v, const char *what) { printf("%s %s\n", v ? "ok  " : "FAIL", what); if (!v) bad++; }
static void put(const std::string &p, const char *t) { FILE *f = fopen(p.c_str(), "wb"); fputs(t, f); fclose(f); }
static std::string get(const std::string &p) { char b[99]; FILE *f = fopen(p.c_str(), "rb"); if (!f) return "-"; size_t n = fread(b, 1, sizeof b, f); fclose(f); return std::string(b, n); }
int main() {
    char t[] = "/tmp/fr-unit-XXXXXX";
    std::string d = mkdtemp(t), a = d + "/new.tmp", b = d + "/doc.draw";
    put(a, "one");
    ok(gj_replace_file(a.c_str(), b.c_str()) && get(b) == "one" && get(a) == "-", "a new file");
    chmod(b.c_str(), 0600); put(a, "two");
    struct stat st;
    ok(gj_replace_file(a.c_str(), b.c_str()) && get(b) == "two" && get(a) == "-", "over the old one");
    ok(stat(b.c_str(), &st) == 0 && (st.st_mode & 0777) == 0600, "the old one's rights");
    ok(!gj_replace_file(a.c_str(), b.c_str()) && get(b) == "two", "nothing to put there: the old one stays");
    mkdir((d + "/dir").c_str(), 0777); put(a, "three");
    ok(!gj_replace_file(a.c_str(), (d + "/dir").c_str()) && get(a) == "three", "a folder is in the way: both stay");
    unlink(a.c_str()); unlink(b.c_str()); rmdir((d + "/dir").c_str()); rmdir(d.c_str());
    printf("%s\n", bad ? "FAILED" : "all right");
    return bad;
}
