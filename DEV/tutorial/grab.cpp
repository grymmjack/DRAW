// DEV/tutorial/grab.cpp - records a whole X screen into a .walk (native/walk_rec.h), for the films whose subject
// is DRAW's own recorder (film.py: GRAB = True in the episode). [Linux]
//
//   g++ -std=c++17 -O2 -pthread -o grab DEV/tutorial/grab.cpp -lX11 -lXext -lXfixes -lXtst -lz
//   DISPLAY=:99 ./grab FILE.walk SCALE [W H]   (else the whole screen)
//
// It says "ready" when it records, and stops when its input ends. A line on its input goes into the recording as it
// is ("C 348 36 1692 1311"), but "quiet" and "loud": keys typed in between are not noted, as DRAW does with
// what is typed into a text; "alone" and "back": in between no pointer and no keys are shown over the picture.
#include "../../native/walk_rec.h"
#include <X11/Xlib.h>
#include <X11/Xutil.h>
#include <X11/XKBlib.h>
#include <X11/keysym.h>
#include <X11/extensions/XShm.h>
#include <X11/extensions/Xfixes.h>
#include <X11/extensions/record.h>
#include <X11/Xproto.h>
#include <poll.h>
#include <sys/ipc.h>
#include <sys/shm.h>
#include <unistd.h>
#include <zlib.h>
extern "C" {
int mz_compress2(unsigned char *d, unsigned long *dn, const unsigned char *s, unsigned long sn, int level) { return compress2(d, dn, s, sn, level); }
unsigned long mz_compressBound(unsigned long n) { return compressBound(n); }
int mz_uncompress(unsigned char *d, unsigned long *dn, const unsigned char *s, unsigned long sn) { return uncompress(d, dn, s, sn); }
}
static Display *D;
static int t0, buttons, mods, quiet, cur = -9, alone;
static std::map<int, std::string> down;
static int now() { return wlk_ms() - t0; }
static void note(const std::string &t) { wlk_event(now(), t.c_str()); }

// DRAW's name of a key (WS_key_name$), "" = it has none
static std::string name(KeySym k) {
    static const std::map<KeySym, const char *> N = {{XK_BackSpace, "Backspace"}, {XK_Tab, "Tab"}, {XK_ISO_Left_Tab, "Tab"}, {XK_Return, "Enter"}, {XK_Escape, "Esc"}, {XK_space, "Space"}, {XK_Up, "Up"}, {XK_Down, "Down"},
        {XK_Left, "Left"}, {XK_Right, "Right"}, {XK_Home, "Home"}, {XK_End, "End"}, {XK_Page_Up, "PgUp"}, {XK_Page_Down, "PgDn"}, {XK_Delete, "Delete"}, {XK_Insert, "Insert"}};
    auto i = N.find(k); if (i != N.end()) return i->second;
    if (k >= XK_F1 && k <= XK_F12) return "F" + std::to_string(k - XK_F1 + 1);
    if (k > 32 && k < 127) return std::string(1, (char)toupper((int)k));
    return "";
}
static void event(XPointer, XRecordInterceptData *d) {
    if (d->category == XRecordFromServer && d->data_len) {
        const xEvent *e = (const xEvent *)d->data; int type = e->u.u.type & 127, k = e->u.u.detail;
        static int px = -1, py = -1; int x = e->u.keyButtonPointer.rootX, y = e->u.keyButtonPointer.rootY;
        if (x != px || y != py) { px = x; py = y; note("P " + std::to_string(x) + " " + std::to_string(y)); }
        if (type == ButtonPress || type == ButtonRelease) {
            if (k == 4 || k == 5) { if (type == ButtonPress) note(k == 4 ? "W -1" : "W 1"); }
            else if (k < 4) { int b = k == 1 ? 1 : k == 3 ? 2 : 4; buttons = type == ButtonPress ? buttons | b : buttons & ~b; note("B " + std::to_string(buttons)); }
        } else if (type == KeyPress || type == KeyRelease) {
            KeySym s = XkbKeycodeToKeysym(D, k, 0, 0), u = XkbKeycodeToKeysym(D, k, 0, 1);
            int m = s == XK_Control_L || s == XK_Control_R ? 1 : s == XK_Shift_L || s == XK_Shift_R ? 2 : s == XK_Alt_L || s == XK_Alt_R || s == XK_Meta_L ? 4 : 0;
            if (m) { mods = type == KeyPress ? mods | m : mods & ~m; if (!quiet || m != 2) note("M " + std::to_string(quiet ? mods & ~2 : mods)); }
            else if (type == KeyRelease) { auto i = down.find(k); if (i != down.end()) { note("U " + i->second); down.erase(i); } }
            else if (!quiet && !down.count(k)) {
                bool sym = s > 32 && s < 127 && !(s >= 'a' && s <= 'z'); std::string n = name(sym && (mods & 2) ? u : s); if (n.empty()) goto out;
                note(std::string("K ") + (mods & 1 ? "Ctrl+" : "") + (mods & 4 ? "Alt+" : "") + ((mods & 2) && !sym ? "Shift+" : "") + n); down[k] = n;
            }
        }
    }
out: XRecordFreeData(d);
}

// The pointer's picture, when it is another one
static void cursor() {
    static unsigned long was = 0; static std::map<std::string, int> have; static int id = -1;
    XFixesCursorImage *c = XFixesGetCursorImage(D); if (!c) return;
    if (c->cursor_serial != was) {
        was = c->cursor_serial; bool any = false; char b[64]; std::string r; int n = 0, x1 = c->width, y1 = c->height, x2 = -1, y2 = -1; uint32_t last = 0;
        for (int i = 0; i < c->width * c->height; i++) if (c->pixels[i] >> 24 & 255) { any = true; x1 = std::min(x1, i % c->width); x2 = std::max(x2, i % c->width); y1 = std::min(y1, i / c->width); y2 = std::max(y2, i / c->width); }
        id = -1;
        if (any && c->name && c->name[0]) id = !strcmp(c->name, "xterm") || !strcmp(c->name, "text") ? -2 : !strcmp(c->name, "crosshair") || !strcmp(c->name, "cross") ? -3 : 0; // (the system's: DRAW's player has its own arrow)
        else if (any && x2 - x1 < 256 && y2 - y1 < 256) {
            auto run = [&] { snprintf(b, sizeof b, "%02X%02X%02X%02X%02X", n, last >> 16 & 255, last >> 8 & 255, last & 255, last >> 24); r += b; };
            for (int y = y1; y <= y2; y++) for (int x = x1; x <= x2; x++) {
                uint32_t p = c->pixels[y * c->width + x]; int a = p >> 24 & 255; if (!a) p = 0; else if (a < 255) p = a << 24 | std::min(255u, (p >> 16 & 255) * 255 / a) << 16 | std::min(255u, (p >> 8 & 255) * 255 / a) << 8 | std::min(255u, (p & 255) * 255 / a);
                if (n && (p != last || n == 255)) { run(); n = 0; }
                last = p; n++;
            }
            run(); snprintf(b, sizeof b, " %d %d %d %d 1 ", x2 - x1 + 1, y2 - y1 + 1, c->xhot - x1, c->yhot - y1); r = b + r;
            auto i = have.find(r);
            if (i != have.end()) id = i->second; else if (have.size() < 80) { id = have.size() + 1; have[r] = id; note("I " + std::to_string(id) + r); } else id = 0;
        }
        if (getenv("GRAB_TALK")) fprintf(stderr, "cursor %d x %d at %d %d '%s' -> %d\n", c->width, c->height, c->xhot, c->yhot, c->name ? c->name : "", id);
    }
    if (!alone && id != cur) { cur = id; note("J " + std::to_string(id)); }
    XFree(c);
}

int main(int n, char **v) {
    if (n < 3) { fprintf(stderr, "grab FILE.walk SCALE [W H]\n"); return 2; }
    D = XOpenDisplay(0); Display *data = XOpenDisplay(0); int a, b; if (!D || !data || !XFixesQueryExtension(D, &a, &b) || !XRecordQueryVersion(D, &a, &b)) { fprintf(stderr, "grab: no display, XFixes or XRecord\n"); return 1; }
    int w = DisplayWidth(D, 0), h = DisplayHeight(D, 0); Window root = DefaultRootWindow(D); if (n > 4) { w = std::min(w, atoi(v[3])); h = std::min(h, atoi(v[4])); }
    XShmSegmentInfo s; XImage *im = XShmCreateImage(D, DefaultVisual(D, 0), DefaultDepth(D, 0), ZPixmap, 0, &s, w, h);
    if (!im || im->bits_per_pixel != 32) { fprintf(stderr, "grab: not a 32 bit screen\n"); return 1; }
    s.shmid = shmget(IPC_PRIVATE, (size_t)im->bytes_per_line * h, IPC_CREAT | 0600); s.shmaddr = im->data = (char *)shmat(s.shmid, 0, 0); s.readOnly = False; XShmAttach(D, &s); XSync(D, False); shmctl(s.shmid, IPC_RMID, 0);
    std::string head = std::string("APP=DRAW film\nFPS=30\nSCALE=") + v[2] + "\nAREA=0\nZOOM=1\n"; if (!wlk_open(v[1], head.c_str())) { fprintf(stderr, "grab: %s cannot be written\n", v[1]); return 1; }
    XRecordRange *r = XRecordAllocRange(); r->device_events.first = KeyPress; r->device_events.last = MotionNotify; XRecordClientSpec all = XRecordAllClients;
    XRecordContext c = XRecordCreateContext(D, 0, &all, 1, &r, 1); XSync(D, False); if (!c || !XRecordEnableContextAsync(data, c, event, 0)) { fprintf(stderr, "grab: XRecord does not work\n"); return 1; }
    t0 = wlk_ms(); note("Z 0 0 " + std::to_string(w) + " " + std::to_string(h)); printf("ready\n"); fflush(stdout);
    std::string line; int next = 0; pollfd p[2] = {{0, POLLIN, 0}, {ConnectionNumber(data), POLLIN, 0}};
    for (bool on = true; on;) {
        XRecordProcessReplies(data); cursor();
        if (now() >= next) { next = std::max(next + 33, now() + 5); if (XShmGetImage(D, root, im, 0, 0, AllPlanes) && wlk_frame((intptr_t)im->data, w, 0, 0, w, h, now()) == -2) { fprintf(stderr, "grab: the disk is full\n"); return 1; } }
        if (poll(p, 2, std::max(1, std::min(12, next - now()))) > 0 && p[0].revents) {
            char t[256]; int k = read(0, t, sizeof t); if (k <= 0) on = false; else line.append(t, k);
            for (size_t e; (e = line.find('\n')) != std::string::npos; line.erase(0, e + 1)) { std::string l = line.substr(0, e); if (l == "quiet") quiet = 1; else if (l == "loud") quiet = 0; else if (l == "alone") { alone = 1; cur = -4; note("J -4"); } else if (l == "back") alone = 0; else if (!l.empty()) note(l); }
        }
    }
    int ok = wlk_close(now()); printf("%d frames\n", wlk_frames()); return ok ? 0 : 1;
}
