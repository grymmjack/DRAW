// native/retro_fmt.h's tests: g++ -std=c++17 -O2 -w -o /tmp/r DEV/retro/unit.cpp && /tmp/r [OUT_DIR]
// OUT_DIR: also writes a file of each format and what it should look like (ID.ppm), for other programs to read.
#include "../../native/retro_fmt.h"
static int bad = 0, good = 0;
static void ok(bool b, const rfm_s &t) { if (b) good++; else { bad++; printf("FAIL %s\n", t.c_str()); } }
static rfm_px photo(int w, int h) { rfm_px p(w * h); for (int y = 0; y < h; y++) for (int x = 0; x < w; x++) { int r = 128 + 127 * sin(x * .05 + y * .02), g = y * 255 / h, b = 128 + 127 * cos(x * .03 - y * .06); p[y * w + x] = 0xFF000000u | r << 16 | g << 8 | b; } for (int y = h / 4; y < h / 2; y++) for (int x = w / 3; x < w / 2; x++) p[y * w + x] = 0xFFEDF171; return p; }
static void dump(const rfm_s &f, const void *p, size_t n) { FILE *o = fopen(f.c_str(), "wb"); if (o) { fwrite(p, 1, n, o); fclose(o); } }
int main(int c, char **v) {
    for (int i = 0; i < rfm_count(); i++) for (const char *o : {"", "DITHER=FS\n", "DITHER=BAYER4\nMATCH=RGB\nDITHER_STRENGTH=70\n", "DITHER=ATKINSON\nSIZE=FIT\n"}) {
        const rfm_fmt &f = RFM_F[i]; rfm_s t = rfm_s(f.id) + " " + o; int w = f.dw ? f.dw : 72, h = f.dh ? f.dh : 42; if (*o == 'D' && o[7] == 'A') w = w * 3 / 2, h = h / 2;
        rfm_px p = photo(w, h); int r = rfm_convert((uintptr_t)p.data(), w, h, f.id, o); ok(r && rfm_size() > 0, t + "written"); if (!f.w) continue;
        rfm_px a = rfm.view; rfm_s d = rfm.data; int cl = rfm_clashes(); ok((int)a.size() == f.dw * f.dh, t + "preview's size"); ok(cl > 0 || (!strcmp(f.sys, "MAC CLASSIC") || strstr(f.id, "DHGR") || strstr(f.id, "LGR")), t + "a photo breaks its rules");
        rfm_s sz; for (const char *q = f.size; *q; q++) if (isdigit(*q)) sz += *q; if (isdigit(f.size[0])) ok((int)d.size() == atoi(sz.c_str()), t + "size " + std::to_string(d.size()));
        if (strcmp(f.id, "A2-DHGR-MONO") && strcmp(f.id, "C64-HBM")) { ok(rfm_decode(d.data(), d.size(), f.ext) && rfm_s(rfm_decoded()) == f.id, t + "read again as " + rfm_decoded()); ok(rfm.view == a, t + "the same picture"); }
        ok(rfm_convert((uintptr_t)a.data(), f.dw, f.dh, f.id, o) && (*o == 'D' || rfm.view == a), t + "what it shows stays as it is"); if (!*o) ok(rfm_clashes() == 0 && rfm_lost() == 0, t + "... and breaks no rule: " + std::to_string(rfm_clashes()) + " " + std::to_string(rfm_lost()));
        if (c > 1 && o[0] && o[7] == 'F') { rfm_s b = rfm_s(v[1]) + "/" + f.id; dump(b + f.ext, d.data(), d.size()); rfm_s q = "P6\n" + std::to_string(f.dw) + " " + std::to_string(f.dh) + "\n255\n"; for (uint32_t x : a) { q += (char)(x >> 16); q += (char)(x >> 8); q += (char)x; } dump(b + ".ppm", q.data(), q.size());
            if (*rfm_info(i, "DISK")) { rfm_convert((uintptr_t)p.data(), w, h, f.id, "DITHER=FS\nINTO=DISK\nLOADER=1\nNAME=TEST PIC\n"); dump(b + rfm_info(i, "DISK"), rfm.data.data(), rfm.data.size()); ok(rfm.data.size() == (f.id[0] == 'C' ? 174848u : 143360u), t + "a disk"); } }
    }
    // exact places, by the machines' own documents
    rfm_px p(280 * 192, 0xFF000000u); p[0] = 0xFFB63DFF; rfm_convert((uintptr_t)p.data(), 280, 192, "A2-HGR", ""); ok((uint8_t)rfm.data[0] == 1, "HGR: dot 0 is bit 0 of $2000");
    for (int x = 0; x < 280; x++) p[x] = 0xFFEA5D15; rfm_convert((uintptr_t)p.data(), 280, 192, "A2-HGR", ""); ok((uint8_t)rfm.data[0] == 0xAA && (uint8_t)rfm.data[1] == 0xD5, "HGR: orange is $AA $D5, not " + std::to_string((uint8_t)rfm.data[0]) + " " + std::to_string((uint8_t)rfm.data[1]));
    p.assign(280 * 192, 0xFF9A005F); rfm_convert((uintptr_t)p.data(), 280, 192, "A2-DHGR", ""); ok((uint8_t)rfm.data[0] == 0x08 && (uint8_t)rfm.data[8192] == 0x11 && (uint8_t)rfm.data[1] == 0x22 && (uint8_t)rfm.data[8193] == 0x44, "DHGR: magenta is 08 11 22 44");
    p.assign(80 * 48, 0xFF000000u); p[0] = p[1] = 0xFF4000E2; p[80] = p[81] = 0xFFF15C00; rfm_convert((uintptr_t)p.data(), 80, 48, "A2-LGR", ""); ok((uint8_t)rfm.data[0] == 0x92, "LGR: top block in the low half");
    p.assign(576 * 720, 0xFFFFFFFFu); rfm_convert((uintptr_t)p.data(), 576, 720, "MAC-PAINT", "MACBINARY=0\n"); ok(rfm.data.size() == 512 + 720 * 2 && (uint8_t)rfm.data[512] == 0xB9 && rfm.data[513] == 0, "MacPaint: a white line is B9 00");
    p.assign(48 * 21, 0); p[0] = 0xFFFFFFFF; p[24 + 23] = 0xFFFFFFFF; rfm_convert((uintptr_t)p.data(), 48, 21, "C64-SPR", ""); ok(rfm.data.size() == 128 && (uint8_t)rfm.data[0] == 0x80 && rfm.data[64 + 2] == 1 && rfm.data[63] == 1, "sprites: hires, two of them");
    printf("%d passed, %d failed\n", good, bad); return bad > 0;
}
