// mac_trackpad.h - [macOS] two fingers, a pinch and a double-tap on a trackpad (or a Magic Mouse), its haptic tick.
//
// GLFW gives a trackpad's scroll as wheel notches with a fraction, and a pinch not at all. This
// takes both from the window's view: its -scrollWheel: is swapped for one that keeps a finger
// gesture (an event with precise deltas and a phase: a mouse wheel has none, high resolution or
// not) for DRAW, and -magnifyWithEvent: and -smartMagnifyWithEvent: are added. A mouse wheel goes on to GLFW as before.
//
// gj_tp_start(_WINDOWHANDLE) -> 1 hooked (again: still 1), 0 not possible (other systems: 0).
// gj_tp_want(1): keep the gestures, 0: give them to GLFW as wheel turns. Asked for again every
// frame: GJ_TP_STALE seconds after the last time (a window with its own loop) it is 0 by itself.
// gj_tp_dx / _dy / _zoom: what came since the last call: 1/100 point, 1/10000 of magnification.
// gj_tp_flags: what kind it was, since the last call: 1 two fingers began anew, 2 a glide (the fingers are
// up, macOS lets the scroll run out), 4 fingers, 8 a pinch ended, 16 a double-tap with two fingers.
// gj_tp_tick(): the trackpad taps the finger that is on it, as macOS does when something lines up (a Force
// Touch trackpad; else nothing, and nothing when System Settings has haptics off). AppKit: on the main thread.
// The events come on GLFW's thread, the calls from BASIC's: atomics.
#ifndef GJ_MAC_TRACKPAD_H
#define GJ_MAC_TRACKPAD_H
#include <stdint.h>

#ifdef __APPLE__
#include <dispatch/dispatch.h>
#include <dlfcn.h>
#include <objc/objc.h>
#include <objc/runtime.h>
#include <time.h>
#define GJ_TP_STALE 0.5

static void *gj_tp_send = 0; // objc_msgSend
static void (*gj_tp_wheel)(id, SEL, id) = 0;
static SEL gj_tp_s_x, gj_tp_s_y, gj_tp_s_precise, gj_tp_s_phase, gj_tp_s_glide, gj_tp_s_mag;
static int32_t gj_tp_ax = 0, gj_tp_ay = 0, gj_tp_az = 0, gj_tp_af = 0;
static int64_t gj_tp_until = 0; // ns: gestures are kept until then

static int64_t gj_tp_now(void) { return (int64_t)clock_gettime_nsec_np(CLOCK_UPTIME_RAW); }
static double gj_tp_num(id ev, SEL s) { return ((double (*)(id, SEL))gj_tp_send)(ev, s); }
static unsigned long gj_tp_bits(id ev, SEL s) { return ((unsigned long (*)(id, SEL))gj_tp_send)(ev, s); }
static int gj_tp_kept(void) { return gj_tp_now() < __atomic_load_n(&gj_tp_until, __ATOMIC_RELAXED); }
static void gj_tp_add(int32_t *to, double v) { __atomic_fetch_add(to, (int32_t)(v < 0 ? v - .5 : v + .5), __ATOMIC_RELAXED); }

static void gj_tp_flag(int32_t f) { __atomic_fetch_or(&gj_tp_af, f, __ATOMIC_RELAXED); }

static void gj_tp_scroll(id self, SEL cmd, id ev) {
    if (ev && gj_tp_kept() && ((BOOL (*)(id, SEL))gj_tp_send)(ev, gj_tp_s_precise) && (gj_tp_bits(ev, gj_tp_s_phase) || gj_tp_bits(ev, gj_tp_s_glide))) {
        unsigned long ph = gj_tp_bits(ev, gj_tp_s_phase); // NSEventPhaseBegan 1, Ended 8, Cancelled 16
        gj_tp_flag(gj_tp_bits(ev, gj_tp_s_glide) ? 2 : (ph & 1) ? 5 : 4);
        gj_tp_add(&gj_tp_ax, gj_tp_num(ev, gj_tp_s_x) * 100);
        gj_tp_add(&gj_tp_ay, gj_tp_num(ev, gj_tp_s_y) * 100);
        return;
    }
    gj_tp_wheel(self, cmd, ev);
}

static void gj_tp_pinch(id self, SEL cmd, id ev) {
    (void)self; (void)cmd;
    if (!ev || !gj_tp_kept()) return;
    gj_tp_add(&gj_tp_az, gj_tp_num(ev, gj_tp_s_mag) * 10000);
    if (gj_tp_bits(ev, gj_tp_s_phase) & 24) gj_tp_flag(8);
}

static void gj_tp_twice(id self, SEL cmd, id ev) { (void)self; (void)cmd; if (ev && gj_tp_kept()) gj_tp_flag(16); }

static void gj_tp_tick_now(void *none) {
    (void)none;
    id (*cls)(const char *) = (id (*)(const char *))dlsym(RTLD_DEFAULT, "objc_getClass");
    SEL (*sel)(const char *) = (SEL (*)(const char *))dlsym(RTLD_DEFAULT, "sel_registerName");
    if (!gj_tp_send || !cls || !sel) return;
    id man = cls("NSHapticFeedbackManager"), by = man ? ((id (*)(id, SEL))gj_tp_send)(man, sel("defaultPerformer")) : 0;
    if (by) ((void (*)(id, SEL, long, unsigned long))gj_tp_send)(by, sel("performFeedbackPattern:performanceTime:"), 1, 1); // alignment, now
}
static void gj_tp_tick(void) { if (gj_tp_wheel) dispatch_async_f(dispatch_get_main_queue(), 0, gj_tp_tick_now); }

static int32_t gj_tp_start(uintptr_t win) {
    if (gj_tp_wheel) return 1;
    if (!win) return 0;
    gj_tp_send = dlsym(RTLD_DEFAULT, "objc_msgSend");
    SEL (*sel)(const char *) = (SEL (*)(const char *))dlsym(RTLD_DEFAULT, "sel_registerName");
    Class (*cls)(id) = (Class (*)(id))dlsym(RTLD_DEFAULT, "object_getClass");
    Method (*method)(Class, SEL) = (Method (*)(Class, SEL))dlsym(RTLD_DEFAULT, "class_getInstanceMethod");
    IMP (*getimp)(Method) = (IMP (*)(Method))dlsym(RTLD_DEFAULT, "method_getImplementation");
    IMP (*setimp)(Method, IMP) = (IMP (*)(Method, IMP))dlsym(RTLD_DEFAULT, "method_setImplementation");
    BOOL (*addmethod)(Class, SEL, IMP, const char *) = (BOOL (*)(Class, SEL, IMP, const char *))dlsym(RTLD_DEFAULT, "class_addMethod");
    if (!gj_tp_send || !sel || !cls || !method || !getimp || !setimp || !addmethod) return 0;
    id view = ((id (*)(id, SEL))gj_tp_send)((id)win, sel("contentView"));
    if (!view) return 0;
    gj_tp_s_x = sel("scrollingDeltaX"); gj_tp_s_y = sel("scrollingDeltaY");
    gj_tp_s_precise = sel("hasPreciseScrollingDeltas");
    gj_tp_s_phase = sel("phase"); gj_tp_s_glide = sel("momentumPhase"); gj_tp_s_mag = sel("magnification");
    Method wheel = method(cls(view), sel("scrollWheel:"));
    if (!wheel) return 0;
    addmethod(cls(view), sel("magnifyWithEvent:"), (IMP)gj_tp_pinch, "v@:@"); // (refused when a later GLFW has one: no pinch then)
    addmethod(cls(view), sel("smartMagnifyWithEvent:"), (IMP)gj_tp_twice, "v@:@");
    gj_tp_wheel = (void (*)(id, SEL, id))getimp(wheel); // set before the swap: the main thread may call it at once
    setimp(wheel, (IMP)gj_tp_scroll);
    return 1;
}
static void gj_tp_want(int32_t on) { __atomic_store_n(&gj_tp_until, on ? gj_tp_now() + (int64_t)(GJ_TP_STALE * 1e9) : 0, __ATOMIC_RELAXED); }
static int32_t gj_tp_dx(void) { return __atomic_exchange_n(&gj_tp_ax, 0, __ATOMIC_RELAXED); }
static int32_t gj_tp_dy(void) { return __atomic_exchange_n(&gj_tp_ay, 0, __ATOMIC_RELAXED); }
static int32_t gj_tp_zoom(void) { return __atomic_exchange_n(&gj_tp_az, 0, __ATOMIC_RELAXED); }
static int32_t gj_tp_flags(void) { return __atomic_exchange_n(&gj_tp_af, 0, __ATOMIC_RELAXED); }
#else
static int32_t gj_tp_start(uintptr_t win) { (void)win; return 0; }
static void gj_tp_want(int32_t on) { (void)on; }
static int32_t gj_tp_dx(void) { return 0; }
static int32_t gj_tp_dy(void) { return 0; }
static int32_t gj_tp_zoom(void) { return 0; }
static int32_t gj_tp_flags(void) { return 0; }
static void gj_tp_tick(void) { }
#endif
#endif
