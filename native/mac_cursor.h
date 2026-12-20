// mac_cursor.h - [macOS] keep the program's mouse cursor while the mouse moves.
//
// macOS 26 puts the plain arrow back on every mouse move inside the window: a cursor
// set with _MOUSECURSOR / _MOUSESHOW shows until the next move only (a bare QB64-PE
// program does it too, 4.8.0 and 4.8.1). GLFW sets the cursor when it changes and from
// its view's -cursorUpdate:, which macOS does not send on a move. So: its view's
// -mouseMoved: (drags go through it too) calls -cursorUpdate: afterwards, which sets
// the cursor GLFW holds, hidden / disabled modes included. After a cursor change macOS
// resets it once more when the next move has been handled already, so it is set again
// GJ_MC_LATER seconds after a move, while the pointer is still where that move left it
// (elsewhere = a newer move sees to it, or it is on the window's resize edge).
//
// gj_mac_cursor_keep(_WINDOWHANDLE) -> 1 hooked (again: still 1), 0 not possible.
// Nothing to do on the other systems (0).
#ifndef GJ_MAC_CURSOR_H
#define GJ_MAC_CURSOR_H
#include <stdint.h>

#ifdef __APPLE__
#include <dlfcn.h>
#include <objc/objc.h>
#include <objc/runtime.h>

typedef struct { double x, y; } gj_mc_point; // NSPoint
static void *gj_mc_send = NULL;              // objc_msgSend
static void (*gj_mc_moved)(id, SEL, id) = NULL;
static SEL gj_mc_s_loc, gj_mc_s_hit, gj_mc_s_update, gj_mc_s_later, gj_mc_s_perform, gj_mc_s_window, gj_mc_s_where;
static gj_mc_point gj_mc_at;                 // the last move over the view (main thread only)
static int gj_mc_pending = 0;                // a later set is on its way
static int gj_mc_again = 0;                  // ... and the mouse moved after it was planned
#define GJ_MC_LATER 0.03

static void gj_mc_plan(id view) {
    gj_mc_pending = 1;
    ((void (*)(id, SEL, SEL, id, double))gj_mc_send)(view, gj_mc_s_perform, gj_mc_s_later, (id)0, GJ_MC_LATER);
}

static void gj_mc_later(id self, SEL cmd, id arg) {
    (void)cmd; (void)arg;
    gj_mc_pending = 0;
    if (gj_mc_again) { gj_mc_again = 0; gj_mc_plan(self); return; }
    id win = ((id (*)(id, SEL))gj_mc_send)(self, gj_mc_s_window);
    if (!win) return;
    gj_mc_point p = ((gj_mc_point (*)(id, SEL))gj_mc_send)(win, gj_mc_s_where);
    double dx = p.x - gj_mc_at.x, dy = p.y - gj_mc_at.y;
    if (dx * dx + dy * dy < 1.0) ((void (*)(id, SEL, id))gj_mc_send)(self, gj_mc_s_update, (id)0);
}

static void gj_mc_mouseMoved(id self, SEL cmd, id ev) {
    gj_mc_moved(self, cmd, ev);
    if (!ev) return;
    gj_mc_point p = ((gj_mc_point (*)(id, SEL))gj_mc_send)(ev, gj_mc_s_loc);
    // over the view only: a drag goes on outside it, and the title bar has its arrow
    if (((id (*)(id, SEL, gj_mc_point))gj_mc_send)(self, gj_mc_s_hit, p) != self) return;
    gj_mc_at = p;
    ((void (*)(id, SEL, id))gj_mc_send)(self, gj_mc_s_update, ev);
    if (gj_mc_pending) gj_mc_again = 1; else gj_mc_plan(self);
}

static int32_t gj_mac_cursor_keep(uintptr_t win) {
    if (gj_mc_moved) return 1;
    if (!win) return 0;
    typedef SEL (*fn_sel)(const char *);
    typedef Class (*fn_class)(id);
    typedef Method (*fn_method)(Class, SEL);
    typedef IMP (*fn_getimp)(Method);
    typedef IMP (*fn_setimp)(Method, IMP);
    typedef BOOL (*fn_addmethod)(Class, SEL, IMP, const char *);
    gj_mc_send = dlsym(RTLD_DEFAULT, "objc_msgSend");
    fn_sel sel = (fn_sel)dlsym(RTLD_DEFAULT, "sel_registerName");
    fn_class cls = (fn_class)dlsym(RTLD_DEFAULT, "object_getClass");
    fn_method method = (fn_method)dlsym(RTLD_DEFAULT, "class_getInstanceMethod");
    fn_getimp getimp = (fn_getimp)dlsym(RTLD_DEFAULT, "method_getImplementation");
    fn_setimp setimp = (fn_setimp)dlsym(RTLD_DEFAULT, "method_setImplementation");
    fn_addmethod addmethod = (fn_addmethod)dlsym(RTLD_DEFAULT, "class_addMethod");
    if (!gj_mc_send || !sel || !cls || !method || !getimp || !setimp || !addmethod) return 0;
    id view = ((id (*)(id, SEL))gj_mc_send)((id)win, sel("contentView"));
    if (!view) return 0;
    Method moved = method(cls(view), sel("mouseMoved:"));
    gj_mc_s_loc = sel("locationInWindow");
    gj_mc_s_hit = sel("hitTest:");
    gj_mc_s_update = sel("cursorUpdate:");
    gj_mc_s_later = sel("gjKeepCursor:");
    gj_mc_s_perform = sel("performSelector:withObject:afterDelay:");
    gj_mc_s_window = sel("window");
    gj_mc_s_where = sel("mouseLocationOutsideOfEventStream");
    if (!moved || !method(cls(view), gj_mc_s_update)) return 0;
    if (!addmethod(cls(view), gj_mc_s_later, (IMP)gj_mc_later, "v@:@")) return 0;
    gj_mc_moved = (void (*)(id, SEL, id))getimp(moved); // set before the swap: the main thread may call it at once
    setimp(moved, (IMP)gj_mc_mouseMoved);
    return 1;
}
#else
static int32_t gj_mac_cursor_keep(uintptr_t win) { (void)win; return 0; }
#endif
#endif
