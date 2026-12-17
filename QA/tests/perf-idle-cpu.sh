#!/bin/bash
# =============================================================================
# perf-idle-cpu.sh — QA probe: DRAW's CPU while nothing happens, in the states
# that tend to keep the loop busy (R4-40, Rick 2026-12-08: "we need an
# optimization pass ... i hear my CPU fan running constantly").
#
# Each state: the pointer parked on the canvas, 6 s of nothing, DRAW's CPU
# (utime + stime from /proc) as % of one core. Offscreen (Xvfb + llvmpipe) a
# frame costs far more than on a GPU, so the numbers are for comparing states
# and builds, not absolute. A state well above plain idle renders every frame.
#
#   1 plain idle (Preview up)
#   2 Text tool, editing a TEXTMODE layer (cursor blinking)
#   3 ... a block marked
#   4 ... a stamp float up
#   5 Brush tool on the TEXTMODE layer, not editing
#
# QA-TIMEOUT: 150
# QA-OS: linux   (CPU ticks from /proc/PID/stat - Linux only)
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE PREVIEW_VISIBLE=1 TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"

info "=== idle CPU ==="
tm_ctl() { local l x y w; l=$(grep -m1 "^TMBC $1 " "$DK_DUMP"); CX=""; [[ -n "$l" ]] || return 1; read -r _ _ x y w <<< "$l"; CX=$(( x + w / 2 )); CY=$(( y + 6 )); }
cv_read() { read -r _ CR_X CR_Y CR_W CR_H <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"; }
ticks() { awk '{ print $14 + $15 }' "/proc/$DRAW_PID/stat" 2>/dev/null; }
HZ=$(getconf CLK_TCK)
thread_ticks() { # tid:name ticks, one a line (the name's spaces as _)
    local f
    for f in /proc/$DRAW_PID/task/*/stat; do
        sed -E 's/^([0-9]+) \((.*)\) (.*)$/\1 \2|\3/' "$f" 2>/dev/null | awk -F'|' '{ split($1, h, " "); nm = substr($1, length(h[1]) + 2); gsub(/ /, "_", nm); split($2, r, " "); print h[1] ":" nm, r[12] + r[13] }'
    done
}
idle_cpu() { # LABEL: park on the canvas, wait, measure 6 s
    cv_read; hover $(( CR_X + CR_W * 3 / 4 )) $(( CR_Y + CR_H * 3 / 4 )); sleep 2
    local t0 t1 pct
    local th0 th1
    th0=$(thread_ticks); t0=$(ticks); sleep 6; t1=$(ticks); th1=$(thread_ticks)
    pct=$(( (t1 - t0) * 100 / (HZ * 6) ))
    info "CPU $1: ${pct}% of a core - by thread: $(join -j1 <(sort <<< "$th0") <(sort <<< "$th1") | awk -v hz="$HZ" '{ d = $3 - $2; if (d > 0) { split($1, a, ":"); k = a[2]; if (k !~ /^llvmpipe/) k = k "#" a[1]; n[k] += d } } END { for (k in n) printf "%s %d%%  ", k, n[k] * 100 / (hz * 6) }')"
    echo "$1 $pct" >> "${PERF_OUT:-/dev/null}"
    LAST_PCT=$pct
}

# PERF_ARGS=--perf: DRAW's own section timings too (DRAW-perf.log in the DRAW root)
if [[ -n "${PERF_ARGS:-}" ]]; then draw_quit; draw_settle; DRAW_EXTRA_ARGS="$PERF_ARGS"; draw_launch 15; wait_for 1.5 "relaunched"; DRAW_EXTRA_ARGS=""; fi
dk_begin; dk_park; dk_settle
[[ -n "$DRAW_PID" && -r "/proc/$DRAW_PID/stat" ]] && pass "DRAW's process ($DRAW_PID)" || { fail "no DRAW pid"; exit 0; }

idle_cpu "plain idle"; BASE=$LAST_PCT

key t; wait_for 0.6 "text tool"; dk_park; dk_settle
tm_ctl 1 && { click "$CX" "$CY"; wait_for 0.6 "TEXTMODE on"; dk_park; dk_settle; }
cv_read; click $(( CR_X + 20 )) $(( CR_Y + 20 )); wait_for 0.8 "a TEXTMODE layer"; dk_settle
type_text "HELLO"; wait_for 0.4 "typed"
idle_cpu "TEXTMODE editing"; TM_E=$LAST_PCT

key shift+Left; key shift+Left; wait_for 0.4 "marked"
idle_cpu "TEXTMODE block marked"; TM_B=$LAST_PCT

key alt+s; wait_for 0.4 "stamp"
idle_cpu "TEXTMODE stamp float"; TM_S=$LAST_PCT
key Escape; key Escape; key Escape; wait_for 0.6 "done editing"

key b; wait_for 0.6 "brush"; dk_settle
idle_cpu "brush on TEXTMODE layer"; BR=$LAST_PCT

info "summary: idle $BASE% · TEXTMODE editing $TM_E% · block $TM_B% · stamp $TM_S% · brush $BR%"
assert_no_crash
assert_window_exists
draw_quit; draw_settle
info "=== idle CPU done ==="
