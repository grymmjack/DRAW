#ifndef GJ_DISPLAY_PROBE_H
#define GJ_DISPLAY_PROBE_H
// -----------------------------------------------------------------------------
// gj_x11_display_reachable() - [Linux X11] can we actually connect to $DISPLAY?
//   1 = yes, 0 = no (a DISPLAY that names a dead / missing X server),
//  -1 = can't tell (libX11 not loadable, or not an X11 build) -> treat as OK.
// DRAW's headless guard (OUTPUT/SCREEN.BM SCREEN_init) calls it before the
// window exists: QB64-PE's GUI thread pops a blocking "Failed to initialize
// window" alert and exit()s when GLFW can't open the window, which BASIC
// cannot trap. libX11 is loaded at run time (dlopen), so the build gains no
// link dependency.
// -----------------------------------------------------------------------------
#if defined(__linux__)
#include <dlfcn.h>
extern "C" int gj_x11_display_reachable(void) {
    void *lib = dlopen("libX11.so.6", RTLD_LAZY | RTLD_LOCAL);
    if (!lib) return -1;
    typedef void *(*open_fn)(const char *);
    typedef int (*close_fn)(void *);
    open_fn xopen = (open_fn)dlsym(lib, "XOpenDisplay");
    close_fn xclose = (close_fn)dlsym(lib, "XCloseDisplay");
    int r = -1;
    if (xopen && xclose) {
        void *d = xopen(nullptr);
        if (d) { xclose(d); r = 1; } else r = 0;
    }
    dlclose(lib);
    return r;
}
// gj_x11_xft_dpi() - [Linux X11] the Xft.dpi X resource of $DISPLAY (what
// `xrdb -query` shows), 0 = none / no X. KWin on Wayland sets it to 96 x its
// Xwayland scale when X11 apps "apply scaling themselves" (OUTPUT/SCREEN.BM
// SCREEN_xwayland_scale!). No shell, no link dependency (dlopen, like above).
#include <stdlib.h>
#include <string.h>
extern "C" double gj_x11_xft_dpi(void) {
    void *lib = dlopen("libX11.so.6", RTLD_LAZY | RTLD_LOCAL);
    if (!lib) return 0;
    typedef void *(*open_fn)(const char *);
    typedef int (*close_fn)(void *);
    typedef char *(*rms_fn)(void *);
    open_fn xopen = (open_fn)dlsym(lib, "XOpenDisplay");
    close_fn xclose = (close_fn)dlsym(lib, "XCloseDisplay");
    rms_fn xrms = (rms_fn)dlsym(lib, "XResourceManagerString");
    double dpi = 0;
    if (xopen && xclose && xrms) {
        void *d = xopen(nullptr);
        if (d) {
            const char *rm = xrms(d); // owned by Xlib, freed by XCloseDisplay
            const char *k = rm ? strstr(rm, "Xft.dpi:") : nullptr;
            while (k && k != rm && k[-1] != '\n') k = strstr(k + 1, "Xft.dpi:"); // a line of its own
            if (k) dpi = strtod(k + 8, nullptr);
            xclose(d);
        }
    }
    dlclose(lib);
    return dpi;
}
#else
extern "C" int gj_x11_display_reachable(void) { return -1; }
extern "C" double gj_x11_xft_dpi(void) { return 0; }
#endif
#endif
