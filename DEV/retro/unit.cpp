// native/retro_fmt.h's tests: g++ -std=c++17 -O2 -w -o /tmp/r DEV/retro/unit.cpp && /tmp/r [OUT_DIR]
// OUT_DIR: also writes a file of each format and what it should look like (ID.ppm), for other programs to read.
#include "../../native/retro_fmt.h"
static int bad = 0, good = 0;
static void ok(bool b, const rfm_s &t) { if (b) good++; else { bad++; printf("FAIL %s\n", t.c_str()); } }
static rfm_px photo(int w, int h) { rfm_px p(w * h); for (int y = 0; y < h; y++) for (int x = 0; x < w; x++) { int r = 128 + 127 * sin(x * .05 + y * .02), g = y * 255 / h, b = 128 + 127 * cos(x * .03 - y * .06); p[y * w + x] = 0xFF000000u | r << 16 | g << 8 | b; } for (int y = h / 4; y < h / 2; y++) for (int x = w / 3; x < w / 2; x++) p[y * w + x] = 0xFFEDF171; return p; }
static void dump(const rfm_s &f, const void *p, size_t n) { FILE *o = fopen(f.c_str(), "wb"); if (o) { fwrite(p, 1, n, o); fclose(o); } }
int main(int c, char **v) {
    for (int i = 0; i < rfm_count(); i++) for (const char *o : {"", "DITHER=FS\n", "DITHER=BAYER4\nMATCH=RGB\nDITHER_STRENGTH=70\n", "DITHER=ATKINSON\nSIZE=FIT\n"}) {
        const rfm_fmt &f = rfm_at(i); rfm_s t = rfm_s(f.id) + " " + o; int w = f.dw ? f.dw : 72, h = f.dh ? f.dh : 42; if (*o == 'D' && o[7] == 'A') w = w * 3 / 2, h = h / 2;
        rfm_px p = photo(w, h); int r = rfm_convert((uintptr_t)p.data(), w, h, f.id, o); ok(r && rfm_size() > 0, t + "written"); if (!f.w) continue;
        rfm_px a = rfm.view; rfm_s d = rfm.data; int cl = rfm_clashes(); ok((int)a.size() == f.dw * f.dh, t + "preview's size"); ok(cl > 0 || rfm_lost() > 0 || (!strcmp(f.sys, "MAC CLASSIC") || strstr(f.id, "DHGR") || strstr(f.id, "LGR")), t + "a photo breaks its rules");
        rfm_s sz; for (const char *q = f.size; *q; q++) if (isdigit(*q)) sz += *q; if (isdigit(f.size[0])) ok((int)d.size() == atoi(sz.c_str()), t + "size " + std::to_string(d.size()));
        if (isdigit(f.size[0]) + !strncmp(f.size, "UP", 2) && strcmp(f.id, "A2-DHGR-MONO") && strcmp(f.id, "C64-HBM")) { rfm.side = "*"; ok(rfm_decode(d.data(), d.size(), f.ext) && rfm_s(rfm_decoded()) == f.id, t + "read again as " + rfm_decoded()); ok(rfm.view == a, t + "the same picture"); rfm.side = ""; }
        ok(rfm_convert((uintptr_t)a.data(), f.dw, f.dh, f.id, o) && (*o == 'D' || rfm.view == a), t + "what it shows stays as it is"); if (!*o) ok(rfm_clashes() == 0 && rfm_lost() == 0, t + "... and breaks no rule: " + std::to_string(rfm_clashes()) + " " + std::to_string(rfm_lost()));
        if (c > 1 && o[0] && o[7] == 'F') { rfm_s b = rfm_s(v[1]) + "/" + f.id; dump(b + f.ext, d.data(), d.size()); rfm_s q = "P6\n" + std::to_string(f.dw) + " " + std::to_string(f.dh) + "\n255\n"; for (uint32_t x : a) { q += (char)(x >> 16); q += (char)(x >> 8); q += (char)x; } dump(b + ".ppm", q.data(), q.size());
            if (*rfm_info(i, "DISK")) { rfm_convert((uintptr_t)p.data(), w, h, f.id, "DITHER=FS\nINTO=DISK\nLOADER=1\nNAME=TEST PIC\n"); dump(b + rfm_info(i, "DISK"), rfm.data.data(), rfm.data.size()); ok(rfm.data.size() == (f.id[0] == 'A' ? 143360u : f.id[0] == 'B' ? 204800u : f.id[1] == 'P' ? 194816u : 174848u), t + "a disk"); } }
    }
    // exact places, by the machines' own documents
    rfm_px p(280 * 192, 0xFF000000u); p[0] = 0xFFB63DFF; rfm_convert((uintptr_t)p.data(), 280, 192, "A2-HGR", ""); ok((uint8_t)rfm.data[0] == 1, "HGR: dot 0 is bit 0 of $2000");
    for (int x = 0; x < 280; x++) p[x] = 0xFFEA5D15; rfm_convert((uintptr_t)p.data(), 280, 192, "A2-HGR", ""); ok((uint8_t)rfm.data[0] == 0xAA && (uint8_t)rfm.data[1] == 0xD5, "HGR: orange is $AA $D5, not " + std::to_string((uint8_t)rfm.data[0]) + " " + std::to_string((uint8_t)rfm.data[1]));
    p.assign(280 * 192, 0xFF9A005F); rfm_convert((uintptr_t)p.data(), 280, 192, "A2-DHGR", ""); ok((uint8_t)rfm.data[0] == 0x08 && (uint8_t)rfm.data[8192] == 0x11 && (uint8_t)rfm.data[1] == 0x22 && (uint8_t)rfm.data[8193] == 0x44, "DHGR: magenta is 08 11 22 44");
    p.assign(80 * 48, 0xFF000000u); p[0] = p[1] = 0xFF4000E2; p[80] = p[81] = 0xFFF15C00; rfm_convert((uintptr_t)p.data(), 80, 48, "A2-LGR", ""); ok((uint8_t)rfm.data[0] == 0x92, "LGR: top block in the low half");
    p.assign(576 * 720, 0xFFFFFFFFu); rfm_convert((uintptr_t)p.data(), 576, 720, "MAC-PAINT", "MACBINARY=0\n"); ok(rfm.data.size() == 512 + 720 * 2 && (uint8_t)rfm.data[512] == 0xB9 && rfm.data[513] == 0, "MacPaint: a white line is B9 00");
    p.assign(48 * 21, 0); p[0] = 0xFFFFFFFF; p[24 + 23] = 0xFFFFFFFF; rfm_convert((uintptr_t)p.data(), 48, 21, "C64-SPR", ""); ok(rfm.data.size() == 128 && (uint8_t)rfm.data[0] == 0x80 && rfm.data[64 + 2] == 1 && rfm.data[63] == 1, "sprites: hires, two of them");
    // the second half (native/retro_sys.h)
    p.assign(320 * 200, 0xFF000000u); p[17] = 0xFFFFFFFF; rfm_convert((uintptr_t)p.data(), 320, 200, "ST-PI1", ""); ok(rfm.data.substr(0, 6) == rfm_s("\0\0\0\0\7\x77", 6) && (uint8_t)rfm.data[34 + 8] == 0x40 && rfm.data[34 + 10] == 0, "Degas: pixel 17 is bit 14 of plane 0's second word, white is $777");
    p.assign(256 * 192, 0xFF000000u); for (int i = 0; i < 8; i++) p[256 * 9 + i] = 0xFFFF0201; rfm_convert((uintptr_t)p.data(), 256, 192, "ZX-SCR", ""); ok((uint8_t)rfm.data[0x120] == 0xFF && rfm.data[6144 + 32] == 0x42, "SCREEN$: line 9 is at $120, bright red ink on black is $42");
    p.assign(64 * 48, 0xFFFFFFFFu); p[0] = p[65] = 0xFF000000u; rfm_convert((uintptr_t)p.data(), 64, 48, "ZX81-P", ""); ok((uint8_t)rfm.data[116 + 14 + 1] == 0x86, "ZX81: top left + bottom right is $86");
    p.assign(256 * 192, 0xFF000000u); for (int i = 0; i < 4; i++) p[256 * 65 + 8 + i] = 0xFFFFFFFF; rfm_convert((uintptr_t)p.data(), 256, 192, "MSX-SC2", ""); ok((uint8_t)rfm.data[7 + 2048 + 9] == 0xF0 && (uint8_t)rfm.data[7 + 0x2000 + 2048 + 9] == 0xF1, "SCREEN 2: the second third's pattern 1");
    // only grays: a strong blue still gives a mix of two, in either match
    for (const char *id : {"MAC-PAINT", "MIN-VDT", "GB-ROM", "ST-PI3"}) for (const char *o : {"DITHER=BAYER4\nMATCH=OKLAB\n", "DITHER=FS\nMATCH=OKLAB\n", "DITHER=BAYER4\nMATCH=RGB\n", "DITHER=FS\nMATCH=RGB\n"}) { int k = 0; while (strcmp(rfm_at(k).id, id)) k++; int w = rfm_at(k).dw, h = rfm_at(k).dh; p.assign((size_t)w * h, 0xFF2233AAu); rfm_convert((uintptr_t)p.data(), w, h, id, o); std::vector<uint32_t> u(rfm.view); std::sort(u.begin(), u.end()); u.erase(std::unique(u.begin(), u.end()), u.end()); ok(u.size() > 1 && u.size() < 4, rfm_s(id) + " " + o + "one blue is " + std::to_string(u.size()) + " grays"); }
    printf("%d passed, %d failed\n", good, bad); return bad > 0;
}
