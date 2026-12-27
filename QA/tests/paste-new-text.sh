#!/bin/bash
# =============================================================================
# paste-new-text.sh - QA test: a paste brings what another program copied last, also when that
#   program's answer comes before QB64-PE waits for it (UX_clip_text$, DEV/UPSTREAM.md
#   clipboard-stale: its clipboard then gives the text it had before). The answer is made early
#   by a small library that lets one xcb_flush sleep while $LATE exists.
#   1. text in a box's field; 2. a <path> on the canvas
# QA-OS: linux
# QA-LAUNCH: self
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
source "$DRAW_ROOT/QA/box-lib.sh"
vn_helpers
info "=== paste: the newest text ==="
is() { [[ "$1" == $2 ]] && pass "$3: ${1:-none}" || { fail "$3: '$1', wanted '$2'"; screenshot "paste-fail"; }; }
command -v cc >/dev/null || { skip "no C compiler here: nothing to test with"; return 0 2>/dev/null || exit 0; }
cat > "$VX/late.c" <<'C'
#define _GNU_SOURCE
#include <dlfcn.h>
#include <stdlib.h>
#include <unistd.h>
int xcb_flush(void *c) {
    static int (*real)(void *); const char *f = getenv("LATE"); int r;
    if (!real) real = (int (*)(void *))dlsym(RTLD_NEXT, "xcb_flush");
    r = real(c);
    if (f && unlink(f) == 0) usleep(150000);
    return r;
}
C
cc -shared -fPIC -o "$VX/late.so" "$VX/late.c" -ldl || { fail "the small library did not compile"; return 1 2>/dev/null || exit 1; }
export LATE="$VX/late.now"; rm -f "$VX_DUMP" "$LATE"
export DRAW_EXTRA_ARGS="--new vga" LD_PRELOAD="$VX/late.so"; draw_launch 15; unset LD_PRELOAD; DRAW_EXTRA_ARGS=""
wait_for 1.5 "launched"; key ctrl+0; wait_for 0.6 "fit"; vx_settle
paste_late() { : > "$LATE"; key ctrl+v; wait_real 1.8; [[ -e "$LATE" ]] && fail "$1: the clipboard was not asked"; rm -f "$LATE"; vx_settle; }
# DRAW has text of its own on the clipboard first: that is what a missed answer gives
vx_cmd "Rename Layer"; bx_wait "*"; key ctrl+a; type_text "Old"; wait_for 0.4 "typed"; key ctrl+a; key ctrl+c; wait_for 0.5 "copied"
is "$(dk_clip_get)" "Old" "DRAW's own copy"
dk_clip_put "Newer"; key ctrl+a; paste_late "the field"; is "$(bx_v BOXV)" "Newer" "pasted in a field"
key Escape; bx_gone
at 160 100; dk_clip_put '<path d="M0 0H30V20Z" fill="#5555ff"/>'; hover $AX $AY; wait_for 0.4 "there"; paste_late "the canvas"
is "$(vx_objs)" 1 "a <path> pasted on the canvas"
assert_no_crash; vx_done
