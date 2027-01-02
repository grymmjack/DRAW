// Draws an .ig with native/igs_script.h and counts the pixels that are not as in a picture of it (raw RGB, as
// "magick X.png -depth 8 rgb:-" writes it). Local only: other programs' pictures are not in the repository.
//   g++ -O2 -Wall -Wextra -o /tmp/igsc DEV/igs/compare.cpp;  /tmp/igsc FILE.ig RES [PICTURE.rgb [OUT.ppm]] [font8 font16]
// Colours are compared by level (0 - 7), so how a program makes 8 bits of them doesn't matter.
#include "../../native/igs_script.h"
static std::string slurp(const char *n) { std::string s; FILE *f = fopen(n, "rb"); if (!f) return s; char b[65536]; size_t k; while ((k = fread(b, 1, sizeof b, f)) > 0) s.append(b, k); fclose(f); return s; }
int main(int c, char **v) {
    if (c < 3) return 2;
    if (c > 6) { std::string a = slurp(v[5]), b = slurp(v[6]); a.resize(2048); b.resize(4096); igs_font(a.data(), b.data()); }
    std::string t = slurp(v[1]); int n = igs_load(t.data(), (int)t.size(), atoi(v[2])); igs_still(); int w = igs_w(), h = igs_h(), odd = 0;
    std::string back; for (int i = 0; i < n; i++) { back += t.substr(igs_item(i, 0), igs_item(i, 1)); odd += igs_item(i, 3); }
    std::vector<uint32_t> p((size_t)w * h); igs_image((uintptr_t)&p[0]);
    printf("%5d items %3d odd %s %dx%d %6.1f s", n, odd, back == t ? "whole" : "NOT WHOLE", w, h, igs_clock());
    std::string g = c > 3 ? slurp(v[3]) : std::string(), o = "P6\n" + std::to_string(w * 3) + " " + std::to_string(h) + "\n255\n"; int bad = 0, k = g.size() == (size_t)w * h * 6 ? 2 : 1; // (medium is shown with its lines twice)
    bool same = g.size() == (size_t)w * h * 3 * k;
    for (int y = 0; y < h; y++) for (int s = 0; s < 3; s++) for (int x = 0; x < w; x++) {
        size_t i = ((size_t)y * k * w + x) * 3; uint32_t q = p[(size_t)y * w + x]; int m[3] = {(int)(q >> 16 & 255), (int)(q >> 8 & 255), (int)(q & 255)}, e[3] = {0, 0, 0}; bool d = false;
        if (same) for (int j = 0; j < 3; j++) { e[j] = (unsigned char)g[i + j]; if ((m[j] * 7 + 127) / 255 != (e[j] + 17) / 34) d = true; }
        if (s == 2) bad += d;
        for (int j = 0; j < 3; j++) o += (char)(s == 0 ? m[j] : s == 1 ? e[j] : d ? 255 : 0);
    }
    if (same) printf("  %d pixels differ\n", bad); else printf("  no picture of that size (%zu)\n", g.size());
    if (c > 4) { FILE *f = fopen(v[4], "wb"); if (f) { fwrite(o.data(), 1, o.size(), f); fclose(f); } }
}
