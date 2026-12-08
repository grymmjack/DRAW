#!/bin/bash
# =============================================================================
# perf-hover.sh — QA probe: what a pointer move over the chrome and the canvas
# costs (R4-42, Rick 2026-12-08: "simply moving the mouse over the menu bar is
# lagged ... everything is lagged").
#
# DRAW runs with --perf (DRAW-perf.log in the DRAW root: a section report every
# 120 frames). Each sweep: the pointer back and forth for ~6 s, then the
# reports written during it are summed: frames, render paths, ms per section,
# and DRAW's CPU. The timed DRAW runs without QA's dock dump (see below). Offscreen (llvmpipe) the GPU part costs far more than on a
# real card; the CPU-side sections (GUI rebuild, scale) compare across builds.
#
#   1 menu bar sweep
#   2 canvas sweep
#   3 layer panel / right column sweep
#
# PERF_ARGS="--option FPS_CURSOR=60 ...": extra DRAW args for the timed run.
#
# QA-TIMEOUT: 150
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"

info "=== pointer sweep cost ==="
PLOG="$DRAW_ROOT/DRAW-perf.log"
ticks() { awk '{ print $14 + $15 }' "/proc/$DRAW_PID/stat" 2>/dev/null; }
HZ=$(getconf CLK_TCK)
thread_ticks() { local f; for f in /proc/$DRAW_PID/task/*/stat; do sed -E 's/^([0-9]+) \((.*)\) (.*)$/\1 \2|\3/' "$f" 2>/dev/null | awk -F'|' '{ split($1, h, " "); nm = substr($1, length(h[1]) + 2); gsub(/ /, "_", nm); split($2, r, " "); print h[1] ":" nm, r[12] + r[13] }'; done; }
# main = DRAW's own thread (tid = pid), display = QB64-PE's other busy thread, gl = llvmpipe
split_cpu() { join -j1 <(sort <<< "$1") <(sort <<< "$2") | awk -v hz="$HZ" -v pid="$DRAW_PID" -v secs="$3" '{ d = $3 - $2; split($1, a, ":"); if (a[1] == pid) m += d; else if (a[2] ~ /^llvmpipe/) g += d; else o += d } END { printf "main %d%% display %d%% gl %d%%", m * 100 / (hz * secs), o * 100 / (hz * secs), g * 100 / (hz * secs) }'; }
cv_read() { read -r _ CR_X CR_Y CR_W CR_H <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"; }

# LABEL X1 X2 Y: sweep, then sum the reports written meanwhile
sweep() {
    local label=$1 x1=$2 x2=$3 y=$4 n0 n1 t0 t1 i x step=6 pass=0
    n0=$(wc -l < "$PLOG" 2>/dev/null || echo 0)
    local th0 th1
    th0=$(thread_ticks); t0=$(ticks)
    local end=$(( SECONDS + 6 ))
    while (( SECONDS < end )); do
        for (( x = x1; x <= x2; x += step )); do xdotool mousemove $(_abs "$x" "$y") 2>/dev/null; done
        for (( x = x2; x >= x1; x -= step )); do xdotool mousemove $(_abs "$x" "$y") 2>/dev/null; done
        pass=$(( pass + 1 ))
    done
    t1=$(ticks); th1=$(thread_ticks)
    sleep 2.5 # (the last report)
    n1=$(wc -l < "$PLOG")
    info "SWEEP $label: CPU $(( (t1 - t0) * 100 / (HZ * 6) ))% of a core ($(split_cpu "$th0" "$th1" 6)), $pass passes"
    tail -n +"$(( n0 + 1 ))" "$PLOG" | head -n "$(( n1 - n0 ))" | awk -v L="$label" '
        /Path distribution/ { for (i = 1; i <= NF; i++) { split($i, a, "="); if (a[1] == "GUI-only") g += a[2]; if (a[1] == "DirtyRect") d += a[2]; if (a[1] == "Full") f += a[2]; if (a[1] == "Idle(skipped)") s += a[2] } }
        /avg=/ { nm = $0; sub(/:.*/, "", nm); gsub(/^ +/, "", nm); for (i = 1; i <= NF; i++) { if ($i ~ /^total=/) { v = $i; sub(/total=/, "", v); sub(/ms/, "", v); sub(/</, "", v); tot[nm] += v } if ($i ~ /^hits=/) { h = $i; sub(/hits=/, "", h); hits[nm] += h } } }
        END {
            printf "  %s paths: gui-only %d dirty-rect %d full %d idle %d\n", L, g, d, f, s
            for (k in tot) if (tot[k] > 0 && k != "_LIMIT wait" && k != "MAIN LOOP TOTAL") printf "  %s %-22s %8.1f ms over %d hits = %.2f ms each\n", L, k, tot[k], hits[k], (hits[k] ? tot[k] / hits[k] : 0)
        }' | sort -t= -k2 -rn | head -14 | while read -r line; do info "$line"; done
}

# the geometry from the harness's own launch (with the dock dump), then DRAW again
# with --perf and WITHOUT the dump: QA's dump is written on every layout, which
# Rick's DRAW never does, and it would count in the timings
dk_begin; dk_park; dk_settle; cv_read
draw_quit; draw_settle
SAVED_OPTS=$DRAW_TEST_OPTIONS
DRAW_TEST_OPTIONS=$(sed -E 's/--option DOCK_DUMP=[^ ]*//' <<< "$DRAW_TEST_OPTIONS")
DRAW_EXTRA_ARGS="--perf ${PERF_ARGS:-}"; draw_launch 15; wait_for 2 "relaunched"; DRAW_EXTRA_ARGS=""
DRAW_TEST_OPTIONS=$SAVED_OPTS
hover $(( CR_X + CR_W / 2 )) $(( CR_Y + CR_H / 2 )); sleep 1
[[ -n "$DRAW_PID" && -r "$PLOG" ]] && pass "DRAW with --perf, no dock dump ($DRAW_PID)" || { fail "no perf log $PLOG"; exit 0; }
info "pointer mapping: viewport 100,5 -> screen $(_abs 100 5); canvas $CR_X,$CR_Y ${CR_W}x$CR_H"

sweep "menu-bar" 40 400 5
sweep "canvas" $(( CR_X + 10 )) $(( CR_X + CR_W - 10 )) $(( CR_Y + CR_H / 2 ))
sweep "right-column" 700 940 200

assert_no_crash
assert_window_exists
draw_quit; draw_settle
info "=== pointer sweep done ==="
