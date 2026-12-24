// rip_words.h - a RIP layer's commands ("|c0F|L...") one by one for the INSPECTOR (GUI/INSPECT-VIEWS):
// each in words, the box it drew on, and which command drew a pixel last. Runs them as rip_live does
// and leaves the interpreter as it was. DEV/vector/unit.cpp tests it.
#ifndef DRAW_RIP_WORDS_H
#define DRAW_RIP_WORDS_H
#include "rip_script.h"

namespace rips {
struct Told { std::string text; std::vector<int> who; int w, h; };
inline Told &told() { static Told t; return t; }

inline std::string colour(int c) {
    static const char *n[16] = {"BLACK", "BLUE", "GREEN", "CYAN", "RED", "MAGENTA", "BROWN", "LIGHT GRAY", "DARK GRAY", "LIGHT BLUE", "LIGHT GREEN", "LIGHT CYAN", "LIGHT RED", "LIGHT MAGENTA", "YELLOW", "WHITE"};
    return f("%g ", c & 15) + n[c & 15];
}
inline std::string shown(const std::string &s) { std::string o; for (char c : s) o += c < 32 && c >= 0 ? ' ' : c; return "\"" + o + "\""; }

// What command c of level lv says.
inline std::string words(char lv, char c, Args a) {
    static const char *fills[12] = {"EMPTY", "SOLID", "LINES", "LIGHT SLASHES", "SLASHES", "BACKSLASHES", "LIGHT BACKSLASHES", "HATCH", "CROSS HATCH", "INTERLEAVED", "WIDE DOTS", "CLOSE DOTS"};
    static const char *fonts[11] = {"8X8", "TRIPLEX", "SMALL", "SANS SERIF", "GOTHIC", "SCRIPT", "SIMPLEX", "TRIPLEX SCRIPT", "COMPLEX", "EUROPEAN", "BOLD"};
    static const char *lines[5] = {"SOLID", "DOTTED", "CENTER", "DASHED", "OWN PATTERN"};
    auto xy = [&]() { int x = a.n(), y = a.n(); return f("%g, %g", x, y); };
    auto rest = [&]() { return shown(std::string(a.p, a.e)); };
    if (lv == '1') switch (c) {
        case 'K': return "NO MOUSE REGIONS FROM HERE";
        case 'M': { a.n(); std::string s = "MOUSE REGION " + xy(); s += " TO " + xy(); a.n(7); return s + " SENDS " + rest(); }
        case 'B': return "BUTTON STYLE";
        case 'U': { std::string s = "BUTTON " + xy(); s += " TO " + xy(); a.n(4); return s + " " + rest(); }
        case 'C': { std::string s = "COPY " + xy(); return s + " TO " + xy(); }
        case 'P': return "PASTE AT " + xy();
        case 'W': return "SAVE THE COPIED PART AS A FILE";
        case 'I': return "ICON FILE (NOT DRAWN)";
        case 'T': return "TEXT BLOCK BEGINS"; case 't': return "TEXT BLOCK LINE"; case 'E': return "TEXT BLOCK ENDS";
        case 'D': return "ASKS THE CALLER"; case 'R': return "ANOTHER RIP FILE"; case 'F': return "ASKS FOR A FILE";
        default: return "LEVEL 1 COMMAND";
    }
    if (lv) return std::string("LEVEL ") + lv + " COMMAND";
    switch (c) {
    case '*': return "RESET: A CLEAN SCREEN, THE 16 COLORS";
    case 'w': return "TEXT WINDOW"; case 'e': return "CLEAR THE TEXT WINDOW"; case 'g': return "TEXT CURSOR"; case 'H': return "TEXT CURSOR HOME"; case '>': return "CLEAR TO THE LINE'S END";
    case 'v': { std::string s = "DRAW ONLY INSIDE " + xy(); return s + " TO " + xy(); }
    case 'E': return "CLEAR THE PICTURE";
    case 'c': return "COLOR " + colour(a.n());
    case 'Q': return "ALL 16 COLORS";
    case 'a': { int i = a.n(), v = a.n(); return "COLOR " + f("%g IS EGA %g", i, v); }
    case 'W': return a.n() ? "XOR FROM HERE" : "COPY FROM HERE (NO XOR)";
    case 'm': return "MOVE TO " + xy();
    case 'T': return "TEXT " + rest();
    case '@': { std::string s = "TEXT AT " + xy(); return s + " " + rest(); }
    case 'Y': { int n = a.n(), d = a.n(), z = a.n(); return std::string("FONT ") + (n < 11 ? fonts[n] : "?") + f(" SIZE %g", z) + (d ? " UPRIGHT" : ""); }
    case 'X': return "PIXEL " + xy();
    case 'L': { std::string s = "LINE " + xy(); return s + " TO " + xy(); }
    case 'R': { std::string s = "BOX " + xy(); return s + " TO " + xy(); }
    case 'B': { std::string s = "FILLED BOX " + xy(); return s + " TO " + xy(); }
    case 'C': { std::string s = "CIRCLE " + xy(); return s + f(" RADIUS %g", a.n()); }
    case 'O': case 'V': { std::string s = "OVAL ARC " + xy(); int p = a.n(), q = a.n(); return s + f(" FROM %g TO %g DEGREES", p, q) + ", RADIUS " + xy(); }
    case 'o': { std::string s = "FILLED OVAL " + xy(); return s + " RADIUS " + xy(); }
    case 'A': case 'I': { std::string s = (c == 'A' ? "ARC " : "PIE SLICE ") + xy(); int p = a.n(), q = a.n(), r = a.n(); return s + f(" FROM %g TO %g DEGREES, RADIUS %g", p, q, r); }
    case 'i': { std::string s = "OVAL PIE SLICE " + xy(); int p = a.n(), q = a.n(); return s + f(" FROM %g TO %g DEGREES", p, q) + ", RADIUS " + xy(); }
    case 'Z': { std::string s = "CURVE " + xy(); xy(); xy(); return s + " TO " + xy(); }
    case 'P': return "POLYGON, " + f("%g POINTS", a.n());
    case 'p': return "FILLED POLYGON, " + f("%g POINTS", a.n());
    case 'l': return "POLYLINE, " + f("%g POINTS", a.n());
    case 'F': { std::string s = "FLOOD FILL FROM " + xy(); return s + " UP TO " + colour(a.n()); }
    case '=': { int s = a.n(); a.n(4); int t = a.n(); return std::string("LINES ") + lines[s < 5 ? s : 4] + (t > 1 ? ", 3 WIDE" : ", 1 WIDE"); }
    case 'S': { int p = a.n(), k = a.n(); return std::string("FILL ") + (p < 12 ? fills[p] : "?") + ", " + colour(k); }
    case 's': return "FILL WITH A PATTERN OF ITS OWN";
    case '$': return "RUNS A TEXT VARIABLE";
    case '#': return "NO MORE COMMANDS";
    default: return "COMMAND NOT KNOWN";
    }
}

// A line a command: its text, tab, x0 y0 x1 y1 of what it drew (-1 -1 -1 -1 nothing), tab, its words.
inline void tell(const char *p, const char *e, int w, int h) {
    State keep = st(); Told &t = told(); t.text.clear(); t.w = w; t.h = h; t.who.assign((size_t)w * h, -1);
    fresh(w, h, true); State &s = st(); int n = 0; char b[96];
    while (p < e) {
        if (*p != '|') { p++; continue; }
        std::string c, raw = "|"; p++;
        for (; p < e && *p != '|'; p++) {
            if (*p == '\\' && p + 1 < e) { raw += *p++; raw += *p; c += *p; continue; }
            c += *p; raw += *p;
        }
        size_t q = 0; char lv = 0; while (q < c.size() && c[q] >= '0' && c[q] <= '9') { if (!lv) lv = c[q]; q++; }
        if (q >= c.size()) continue;
        Args a = {c.data() + q + 1, c.data() + c.size(), true};
        begin(); one(lv, c[q], a);
        int x0 = w, y0 = h, x1 = -1, y1 = -1;
        if (!lv && (c[q] == '*' || c[q] == 'E')) std::fill(t.who.begin(), t.who.end(), -1);
        else for (int i : s.list) { int x = i % w, y = i / w; t.who[i] = n; x0 = std::min(x0, x); x1 = std::max(x1, x); y0 = std::min(y0, y); y1 = std::max(y1, y); }
        if (x1 < 0) x0 = y0 = -1, y1 = -1;
        if (lv == '1' && (c[q] == 'M' || c[q] == 'U') && x1 < 0) { Args g = a; if (c[q] == 'M') g.n(); int v[4]; for (int &k : v) k = g.n(); if (g.ok) { x0 = v[0]; y0 = v[1]; x1 = v[2]; y1 = v[3]; } }
        for (char &k : raw) if (k == '\n' || k == '\r' || k == '\t') k = ' ';
        snprintf(b, sizeof b, "\t%d %d %d %d\t", x0, y0, x1, y1);
        t.text += raw; t.text += b; t.text += words(lv, c[q], a); t.text += '\n'; n++;
    }
    st() = keep;
}
} // namespace rips

inline int32_t rip_tell(const char *t, int32_t len, int32_t w, int32_t h) { rips::tell(t, t + len, w, h); return (int32_t)rips::told().text.size(); }
inline void rip_told(char *dst) { const std::string &t = rips::told().text; memcpy(dst, t.data(), t.size()); }
// Which command (0 = the first) drew the pixel last. -1: none.
inline int32_t rip_who(int32_t x, int32_t y) { rips::Told &t = rips::told(); return x < 0 || y < 0 || x >= t.w || y >= t.h || t.who.empty() ? -1 : t.who[(size_t)y * t.w + x]; }
#endif
