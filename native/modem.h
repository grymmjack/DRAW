// modem.h - what a file looks like while it comes in over a modem (TOOLS/MODEM): the bytes cut into
// steps (one RIPscrip command; codes and the characters after them; one teletext packet), how far the
// picture is after each byte, the code of a step and what it says. Text art is shown by uncovering the
// finished picture up to a cell; a RIPscrip picture is drawn by the interpreter (rip_script.h), which
// is left as it was; an ANSI file as it was opened by ansi_play.h. Also the changed part of a frame with colours of its own, for an animated GIF.
// DEV/vector/unit.cpp tests it.
#ifndef DRAW_MODEM_H
#define DRAW_MODEM_H
#include "rip_words.h"
#include "sixel.h"
#include "ansi_play.h"
#include "atari_text.h"

namespace mdm {
enum { ANSI = 1, UTF8 = 2, PETSCII = 3, TELETEXT = 4, RIP = 5, ASCII = 6, SIXEL = 7, VT52 = 9, ATASCII = 10 }; // (8: IGS, igs_script.h)
struct Step { int32_t to; std::string code, says; char lv; std::string cmd; size_t at; };
struct Show {
    int kind = 0, cols = 80, rows = 25;
    std::string t; std::vector<Step> step; std::vector<int32_t> cell; // cell[n]: the cells that show once n bytes are in
    rips::State rip; int done = 0; // the interpreter, and how many commands it has had
};
inline Show &show() { static Show s; return s; }

inline const char *sgr_name(int c) {
    static const char *n[16] = {"BLACK", "RED", "GREEN", "BROWN", "BLUE", "MAGENTA", "CYAN", "LIGHT GRAY", "DARK GRAY", "LIGHT RED", "LIGHT GREEN", "YELLOW", "LIGHT BLUE", "LIGHT MAGENTA", "LIGHT CYAN", "WHITE"};
    return n[c & 15];
}
inline const char *c64_word(int b) { // a PETSCII control code ("" = none of the known)
    switch (b) {
        case 5: return "WHITE"; case 13: return "RETURN"; case 14: return "LOWERCASE"; case 17: return "DOWN"; case 18: return "RVS ON"; case 19: return "HOME"; case 20: return "DEL";
        case 28: return "RED"; case 29: return "RIGHT"; case 30: return "GREEN"; case 31: return "BLUE"; case 129: return "ORANGE"; case 142: return "UPPERCASE"; case 144: return "BLACK";
        case 145: return "UP"; case 146: return "RVS OFF"; case 147: return "CLR"; case 149: return "BROWN"; case 150: return "LIGHT RED"; case 151: return "DARK GRAY"; case 152: return "GRAY";
        case 153: return "LIGHT GREEN"; case 154: return "LIGHT BLUE"; case 155: return "LIGHT GRAY"; case 156: return "PURPLE"; case 157: return "LEFT"; case 158: return "YELLOW"; case 159: return "CYAN";
    }
    return "";
}
inline std::string count(int n, const char *what) { return std::to_string(n) + " " + what + (n == 1 ? "" : "S"); }

// Text art: a step is codes, the characters after them and the line's end.
struct Text {
    Show &s; int32_t from = 0; int row = 0, col = 0, top = 0, chars = 0, lines = 0, startRow = 0; bool wait; // wait: a full row goes on with the next character
    std::string code, ink; bool codes = false;
    explicit Text(Show &q) : s(q), wait(q.kind == UTF8 || q.kind == ASCII) {}
    void put(int32_t to) { top = std::max(top, std::min(row * s.cols + col, s.rows * s.cols)); while ((int32_t)s.cell.size() <= to) s.cell.push_back(top); } // what is there after byte `to`
    void cut(int32_t to) {
        if (to <= from) return;
        std::string w = ink;
        auto add = [&](const std::string &x) { if (w.size()) w += ", "; w += x; };
        if (chars) add(count(chars, "CHARACTER") + ", ROW " + std::to_string(startRow + 1)); else if (lines) add(lines > 1 ? count(lines, "ROW") + " DOWN" : "NEXT ROW");
        Step k = {to, code, w, 0, "", 0}; s.step.push_back(k);
        from = to; code.clear(); ink.clear(); chars = lines = 0; codes = false;
    }
    void is_code(int32_t at) { if (chars || lines) cut(at); codes = true; }
    void is_char(int32_t at) { if (lines) cut(at); if (wait && col >= s.cols) { col = 0; row++; } if (!chars) startRow = row; chars++; col++; if (!wait && col >= s.cols) { col = 0; row++; } }
    void is_line() { lines++; col = 0; row++; }
};

inline void sgr(const std::string &p, int &fg, int &bg, bool &hi, bool &ice, std::string &say) { // ESC[...m
    std::vector<int> v; int n = 0; for (char c : p + ";") if (c == ';') { v.push_back(n); n = 0; } else if (c >= '0' && c <= '9') n = n * 10 + c - '0';
    std::string f, b; char h[16];
    for (size_t i = 0; i < v.size(); i++) {
        if (v[i] == 0) { fg = 7; bg = 0; hi = ice = false; } else if (v[i] == 1) hi = true; else if (v[i] == 5) ice = true;
        else if (v[i] >= 30 && v[i] < 38) fg = v[i] - 30; else if (v[i] >= 40 && v[i] < 48) bg = v[i] - 40; else if (v[i] >= 90 && v[i] < 98) { fg = v[i] - 90; hi = true; } else if (v[i] >= 100 && v[i] < 108) { bg = v[i] - 100; ice = true; }
        else if (v[i] == 49) b = "NO BACKGROUND";
        else if ((v[i] == 38 || v[i] == 48) && i + 4 < v.size() && v[i + 1] == 2) { snprintf(h, sizeof h, "#%02X%02X%02X", v[i + 2] & 255, v[i + 3] & 255, v[i + 4] & 255); (v[i] == 38 ? f : b) = h; i += 4; }
        else if ((v[i] == 38 || v[i] == 48) && i + 2 < v.size() && v[i + 1] == 5) { snprintf(h, sizeof h, "COLOR %d", v[i + 2] & 255); (v[i] == 38 ? f : b) = h; i += 2; }
    }
    if (f.empty() && b.empty()) { say = p == "0" ? "COLORS BACK TO NORMAL" : std::string(sgr_name(fg + (hi ? 8 : 0))) + " ON " + sgr_name(bg + (ice ? 8 : 0)); return; }
    if (say == "COLORS BACK TO NORMAL") say.clear();
    if (b.size()) say += (say.size() ? " " : "") + (b[0] == 'N' ? b : "ON " + b);
    if (f.size()) say = say.size() ? f + " " + say : f;
}

inline void text(Show &s) {
    Text x(s); const std::string &t = s.t; int32_t n = (int32_t)t.size(), p = 0; int fg = 7, bg = 0, saves = 0, sr = 0, sc = 0; bool hi = false, ice = false; s.cell.assign(1, 0);
    while (p < n) {
        int b = (unsigned char)t[p]; int32_t q = p + 1;
        if (s.kind != PETSCII && b == 26) { x.cut(p); x.code = "^Z"; x.ink = "THE END: WHAT FOLLOWS IS ABOUT THE FILE"; x.codes = true; p = n; x.row = s.rows; x.col = 0; x.put(n); break; }
        if (s.kind != PETSCII && b == 27 && q < n && t[q] == '[') {
            if (!x.codes || x.chars || x.lines) saves = 0; x.is_code(p); q++; int32_t a = q; while (q < n && !(t[q] >= 64 && t[q] < 127)) q++;
            std::string v = t.substr(a, q - a); char c = q < n ? t[q] : 0; if (q < n) q++;
            x.code += "^[[" + v + (c ? std::string(1, c) : ""); int k = std::max(1, atoi(v.c_str()));
            if (c == 'm') sgr(v, fg, bg, hi, ice, x.ink);
            else if (c == 'C') { x.col = std::min(s.cols - 1, x.col + k); x.ink = count(k, "CELL") + " RIGHT"; }
            else if (c == 'B') { x.row += k; x.ink = count(k, "ROW") + " DOWN"; } else if (c == 'A') { x.row = std::max(0, x.row - k); x.ink = count(k, "ROW") + " UP"; }
            else if (c == 'D') { x.col = std::max(0, x.col - k); x.ink = count(k, "CELL") + " LEFT"; }
            else if (c == 'H' || c == 'f') { size_t m = v.find(';'); x.row = k - 1; x.col = m == std::string::npos ? 0 : std::max(1, atoi(v.c_str() + m + 1)) - 1; x.ink = "TO ROW " + std::to_string(x.row + 1) + ", COLUMN " + std::to_string(x.col + 1); }
            else if (c == 'G') { x.col = std::min(s.cols, k) - 1; x.ink = "TO COLUMN " + std::to_string(x.col + 1); } else if (c == 'd') { x.row = k - 1; x.ink = "TO ROW " + std::to_string(k); }
            else if (c == 's') { sr = x.row; sc = x.col; saves++; x.ink = saves > 1 ? "PAUSE: CURSOR SAVED " + count(saves, "TIME") : "SAVE THE CURSOR'S PLACE"; }
            else if (c == 'u') { x.row = sr; x.col = sc; x.ink = saves > 1 ? "PAUSE: CURSOR SAVED " + count(saves, "TIME") : "BACK TO THE SAVED PLACE"; }
            else if (c == 'K') x.ink = v == "2" ? "CLEAR THE LINE" : v == "1" ? "CLEAR THE LINE UP TO HERE" : "CLEAR THE REST OF THE LINE";
            else if (c == 't') x.ink = "A 24-BIT COLOR";
            else if (c == 'J' && v == "2") { x.row = x.col = 0; x.ink = "CLEAR THE SCREEN"; }
        } else if (b == 13 || (b == 10 && s.kind != PETSCII)) {
            if (b == 13 && s.kind != PETSCII && q < n && t[q] == 10) q++;
            x.is_line(); x.code += s.kind == PETSCII ? "[RETURN]" : b == 13 ? "^M^J" : "^J";
        } else if (s.kind == PETSCII && (b < 32 || (b >= 128 && b < 160))) {
            x.is_code(p); const char *w = c64_word(b); x.code += std::string("[") + (*w ? w : std::to_string(b).c_str()) + "]"; if (x.ink.size()) x.ink += ", "; x.ink += *w ? w : "CODE";
            if (b == 17) x.row++; else if (b == 145) x.row = std::max(0, x.row - 1); else if (b == 29) x.col = std::min(s.cols - 1, x.col + 1); else if (b == 157) x.col = std::max(0, x.col - 1); else if (b == 147 || b == 19) x.row = x.col = 0;
        } else {
            char c = (char)b; int more = s.kind == UTF8 ? b >= 240 ? 3 : b >= 224 ? 2 : b >= 192 ? 1 : 0 : 0; q = std::min(n, q + more);
            x.is_char(p); if (s.kind == PETSCII) c = b >= 32 && b < 96 ? (char)b : '.'; else if (more || b < 32) c = '?';
            x.code += c;
        }
        x.put(q); p = q;
    }
    x.cut(n);
}

inline void atari(Show &s) { // VT-52, ATASCII: the codes as atari_text.h reads them
    Text x(s); const std::string &t = s.t; const int32_t n = (int32_t)t.size(); const bool vt = s.kind == VT52; x.wait = vt; s.cell.assign(1, 0); std::string w;
    for (int32_t p = 0; p < n;) {
        int k = atx::word(t, (size_t)p, vt ? 4 : 5, w), b = (unsigned char)t[p]; if (!k) break;
        if (k < 0 || (!vt && b == 27 && k == 2)) { // letters
            for (int32_t q = p, e = p + (k < 0 ? -k : 1); q < e; q++) { x.is_char(q); int c = (unsigned char)t[k < 0 ? q : p + 1] & (vt ? 255 : 127); x.code += c < 32 || c > 126 ? '.' : (char)c; x.put(q + (k < 0 ? 1 : 2)); }
            p += k < 0 ? -k : 2; continue;
        }
        if (vt ? b == 10 || b == 13 : b == 155) { if (b == 13) { x.col = 0; x.code += "^M"; } else { x.is_line(); x.code += vt ? "^J" : "[LINE END]"; } }
        else {
            x.is_code(p); if (x.ink.size()) x.ink += ", "; x.ink += w; int e = vt && p + 1 < n ? t[p + 1] : 0;
            if (vt) { x.code += "^["; x.code += t.substr((size_t)p + 1, (size_t)k - 1); } else x.code += "[" + w + "]";
            if (e == 'Y' && p + 3 < n) { x.row = std::max(0, (unsigned char)t[p + 2] - 32); x.col = std::max(0, (unsigned char)t[p + 3] - 32); }
            else if (e == 'E' || e == 'H' || (!vt && b == 125)) x.row = x.col = 0;
            else if (e == 'C') x.col = std::min(s.cols - 1, x.col + 1); else if (e == 'B') x.row++; else if (!vt && b == 30) x.col = std::max(0, x.col - 1);
            if (e == 'K') { int c = x.col; x.col = s.cols; x.put(p + k); x.col = c; }
        }
        x.put(p + k); p += k;
    }
    x.cut(n);
}

inline int unham(int b) { static const unsigned char h[17] = {0x15, 0x02, 0x49, 0x5E, 0x64, 0x73, 0x38, 0x2F, 0xD0, 0xC7, 0x8C, 0x9B, 0xA1, 0xB6, 0xFD, 0xEA}; for (int k = 0; k < 16; k++) if (h[k] == (b & 255)) return k; return 0; }
inline void packets(Show &s) { // 42 bytes a packet: two say which row it is
    int top = 0; s.cell.assign(1, 0);
    for (size_t p = 0; p < s.t.size(); p += 42) {
        size_t e = std::min(s.t.size(), p + 42); int a = unham(s.t[p]), r = (a >> 3) | unham(p + 1 < e ? s.t[p + 1] : 0) << 1; std::string c;
        for (size_t i = p; i < e; i++) {
            int k = (int)(i - p) - 1; if (r < s.rows) top = std::max(top, r * s.cols + std::max(0, std::min(k, s.cols)));
            s.cell.push_back(top);
            if (k > 0 && r < s.rows && !(r == 0 && k <= 8)) { int v = s.t[i] & 127; if (v < 32) { c += '^'; c += (char)(v + 64); } else c += (char)v; }
        }
        std::string w = r == 0 ? "A NEW PAGE, ITS TOP ROW" : r < s.rows ? "ROW " + std::to_string(r) : r == 27 ? "THE COLORED LINKS" : "LEVEL 2.5 ORDERS";
        Step k = {(int32_t)e, c, w, 0, "", 0}; s.step.push_back(k);
    }
}

inline void commands(Show &s) { // as rips::feed reads them
    const std::string &t = s.t; size_t p = 0, e = t.size(); bool in = false, bol = true;
    while (p < e) {
        if (!in) {
            if (((bol && t[p] == '!') || t[p] == 1 || t[p] == 2) && p + 1 < e && t[p + 1] == '|') { in = true; p++; continue; }
            bol = t[p] == '\n' || t[p] == '\r' || (bol && t[p] == ' '); p++; continue;
        }
        if (t[p] != '|') { if (t[p] == '\n' || t[p] == '\r') { in = false; bol = true; } p++; continue; }
        p++; std::string c, raw = "|"; bool end = false;
        for (; p < e && t[p] != '|'; p++) {
            if (t[p] == '\\' && p + 1 < e) {
                if (t[p + 1] == '\r' || t[p + 1] == '\n') { p++; if (t[p] == '\r' && p + 1 < e && t[p + 1] == '\n') p++; continue; }
                c += t[++p]; raw += '\\'; raw += t[p]; continue;
            }
            if (t[p] == '\n' || t[p] == '\r') { end = true; break; }
            c += t[p]; raw += t[p];
        }
        if (end) { in = false; bol = true; }
        size_t q = 0; char lv = 0; while (q < c.size() && c[q] >= '0' && c[q] <= '9') { if (!lv) lv = c[q]; q++; }
        if (q >= c.size()) continue;
        Step k = {(int32_t)p, raw, "", lv, c, q}; s.step.push_back(k); Step &z = s.step.back();
        rips::Args a = {z.cmd.data() + q + 1, z.cmd.data() + z.cmd.size(), true}; z.says = rips::words(lv, c[q], a);
        for (char &h : z.code) if (h >= 0 && h < 32) h = ' ';
    }
    if (s.step.size()) s.step.back().to = (int32_t)e;
}
inline void sixels(Show &s) { // a colour's sixels in a band of six rows, or what a colour is, a step
    const std::string &t = s.t; size_t p = t.find('q'), from = 0, e = t.size(); int band = 1, reg = 0; if (p == std::string::npos) return;
    auto cut = [&](size_t to, const std::string &says) { if (to <= from) return; Step k = {(int32_t)to, t.substr(from, to - from), says, 0, "", 0}; for (char &h : k.code) if (h >= 0 && h < 32) h = ' '; s.step.push_back(k); from = to; };
    p++; if (p < e && t[p] == '"') { p++; while (p < e && ((t[p] >= '0' && t[p] <= '9') || t[p] == ';')) p++; }
    cut(p, "A SIXEL PICTURE, ITS SIZE");
    while (p < e && t[p] != 27 && (unsigned char)t[p] != 0x9C) {
        if (t[p] == '#') {
            int n = 0, semi = 0; size_t q = p + 1; for (; q < e && ((t[q] >= '0' && t[q] <= '9') || t[q] == ';'); q++) { if (t[q] == ';') semi++; else if (!semi) n = std::min(9999, n * 10 + t[q] - '0'); }
            reg = n; p = q; if (semi) { cut(p, "WHAT COLOR " + std::to_string(reg) + " IS"); continue; }
        }
        while (p < e && t[p] != '#' && t[p] != '-' && t[p] != 27 && (unsigned char)t[p] != 0x9C) p++;
        std::string w = "COLOR " + std::to_string(reg) + ", ROWS " + std::to_string(band * 6 - 5) + " - " + std::to_string(band * 6);
        if (p < e && t[p] == '-') { p++; band++; }
        cut(p, w);
    }
    cut(e, "THE END");
}
inline int through(int32_t byte) { // how many steps are complete
    const std::vector<Step> &v = show().step; int a = 0, b = (int)v.size();
    while (a < b) { int m = (a + b) / 2; if (v[m].to <= byte) a = m + 1; else b = m; }
    return a;
}
// the changed part of a frame, its colours, its pixels as numbers of those
struct Part { int x, y, w, h; std::vector<uint32_t> pal; std::string px; bool more; };
inline Part &part() { static Part p; return p; }
} // namespace mdm

// Takes a file of one of the kinds; cols x rows is the text page. How many steps it has.
inline int32_t mdm_load(const char *t, int32_t len, int32_t kind, int32_t cols, int32_t rows) {
    using namespace mdm; Show &s = show(); s.kind = kind; s.cols = std::max(1, cols); s.rows = std::max(1, rows); s.t.assign(t, len); s.step.clear(); s.cell.clear(); s.done = -1;
    if (kind == RIP) commands(s); else if (kind == TELETEXT) packets(s); else if (kind == SIXEL) sixels(s); else if (kind == VT52 || kind == ATASCII) atari(s); else text(s);
    return (int32_t)s.step.size();
}
inline void mdm_free() { apl_free(); mdm::show() = mdm::Show(); mdm::part() = mdm::Part(); }
inline int32_t mdm_end(int32_t i) { const std::vector<mdm::Step> &v = mdm::show().step; return i < 1 || v.empty() ? 0 : v[std::min((size_t)i, v.size()) - 1].to; } // the bytes up to the end of step i (from 1)
inline int32_t mdm_through(int32_t byte) { return mdm::through(byte); }
inline int32_t mdm_cells(int32_t byte) { const std::vector<int32_t> &c = mdm::show().cell; return c.empty() ? 0 : c[std::max(0, std::min(byte, (int32_t)c.size() - 1))]; }
// Step i's text: 0 its code, 1 what it says.
inline int32_t mdm_len(int32_t i, int32_t which) { const std::vector<mdm::Step> &v = mdm::show().step; return i < 1 || i > (int32_t)v.size() ? 0 : (int32_t)(which ? v[i - 1].says : v[i - 1].code).size(); }
inline void mdm_text(int32_t i, int32_t which, char *d) { const mdm::Step &k = mdm::show().step[i - 1]; const std::string &t = which ? k.says : k.code; memcpy(d, t.data(), t.size()); }
// The RIPscrip picture with its first n commands. 1 = it is not the one there was.
inline int32_t mdm_draw(int32_t n, int32_t w, int32_t h) {
    using namespace mdm; Show &s = show(); n = std::max(0, std::min(n, (int32_t)s.step.size())); if (s.done == n) return 0;
    std::swap(rips::st(), s.rip);
    if (s.done < 0 || n < s.done) { rips::fresh(w, h, true); s.done = 0; }
    for (; s.done < n; s.done++) { const Step &k = s.step[s.done]; rips::Args a = {k.cmd.data() + k.at + 1, k.cmd.data() + k.cmd.size(), true}; rips::one(k.lv, k.cmd[k.at], a); }
    rips::flush(); std::swap(rips::st(), s.rip); return 1;
}
inline void mdm_image(uintptr_t dst) { std::swap(rips::st(), mdm::show().rip); rip_image(dst, 0); std::swap(rips::st(), mdm::show().rip); }
// The sixel picture after so many bytes, w x h: what is not there yet or see-through is black.
inline void mdm_sixel(int32_t byte, uintptr_t dst, int32_t w, int32_t h) {
    uint32_t *d = (uint32_t *)dst; const std::string &t = mdm::show().t; std::fill(d, d + (size_t)w * h, 0xFF000000u);
    if (byte < 1 || !sxl_decode(t.data(), std::min(byte, (int32_t)t.size()))) return;
    const sxl::Pic &p = sxl::pic(); for (int y = 0; y < std::min(h, (int32_t)p.h); y++) for (int x = 0; x < std::min(w, (int32_t)p.w); x++) { uint32_t c = p.px[(size_t)y * p.w + x]; if (c >> 24) d[(size_t)y * w + x] = c; }
}
// What of the w x h picture b is not as in a (a 0: all of it), with colours of its own. 0 = nothing changed,
// else how many colours (over 256: the nearest of the first 256 are taken).
inline int32_t mdm_part(uintptr_t a, uintptr_t b, int32_t w, int32_t h) {
    using namespace mdm; const uint32_t *p = (const uint32_t *)a, *q = (const uint32_t *)b; Part &r = part(); int x0 = w, y0 = h, x1 = -1, y1 = -1;
    if (!p) { x0 = y0 = 0; x1 = w - 1; y1 = h - 1; }
    else for (int y = 0; y < h; y++) { if (!memcmp(p + (size_t)y * w, q + (size_t)y * w, (size_t)w * 4)) continue; y0 = std::min(y0, y); y1 = y; for (int x = 0; x < w; x++) if (p[(size_t)y * w + x] != q[(size_t)y * w + x]) { x0 = std::min(x0, x); x1 = std::max(x1, x); } }
    if (x1 < 0) return 0;
    r.x = x0; r.y = y0; r.w = x1 - x0 + 1; r.h = y1 - y0 + 1; r.pal.clear(); r.px.resize((size_t)r.w * r.h); r.more = false; std::map<uint32_t, int> at; size_t o = 0; uint32_t was = 0; int wasAt = -1;
    for (int y = y0; y <= y1; y++) for (int x = x0; x <= x1; x++) {
        uint32_t c = q[(size_t)y * w + x] & 0xFFFFFF;
        if (wasAt < 0 || c != was) {
            std::map<uint32_t, int>::iterator f = at.find(c);
            if (f != at.end()) wasAt = f->second;
            else if (r.pal.size() < 256) { wasAt = (int)r.pal.size(); r.pal.push_back(c); at[c] = wasAt; }
            else { r.more = true; long best = 1L << 30; for (int i = 0; i < 256; i++) { long d = 0; for (int k = 0; k < 24; k += 8) { long v = (long)(c >> k & 255) - (long)(r.pal[i] >> k & 255); d += v * v; } if (d < best) { best = d; wasAt = i; } } at[c] = wasAt; }
            was = c;
        }
        r.px[o++] = (char)wasAt;
    }
    return (int32_t)r.pal.size() + (r.more ? 1 : 0);
}
inline int32_t mdm_part_n(int32_t what) { const mdm::Part &r = mdm::part(); return what == 0 ? r.x : what == 1 ? r.y : what == 2 ? r.w : r.h; }
inline void mdm_part_px(char *d) { memcpy(d, mdm::part().px.data(), mdm::part().px.size()); }
inline void mdm_part_pal(char *d) { for (uint32_t c : mdm::part().pal) { *d++ = (char)(c >> 16); *d++ = (char)(c >> 8); *d++ = (char)c; } } // 3 bytes a colour
#endif
