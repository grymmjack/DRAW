#!/bin/bash
# =============================================================================
# smart-shapes-fill.sh - QA test: Smart Shapes, FILLED, on a picture layer: each kind is filled all
#   over - no slice or band left out -, dragged down-right and up-left
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE SELECTION_BAR=TRUE DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
vn_helpers
info "=== smart shapes: filled, on a picture layer ==="
draw_quit; draw_settle; rm -f "$VX_DUMP"
F="$VX/a.draw"; vx_run make --new vga --export "$F"; [[ -f "$F" ]] || fail "no $F: $(vx_said make)"
DRAW_EXTRA_ARGS="$F"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "launched"; key ctrl+0; wait_for 0.6 "fit"; vx_settle
bar() { local id x y cw; read -r _ id x y cw _ <<< "$(grep -m1 "^SELBARC $1 " "$VX_DUMP")"; [[ -n "$id" ]] || { fail "no control $1 in the bar"; return; }
    click $(( x + cw / 2 )) $(( y + 7 )); wait_for 0.5 "bar $1"; vx_settle; }
key ctrl+shift+n; wait_for 0.6 "a layer"; park_mouse; key s; wait_for 0.4 "smart shapes"; vx_settle; bar 77
i=0
for kd in polygon pie rect tab pill pacman dice bevel arrow; do
    bar $(( 66 + i )); x=$(( 40 + (i % 5) * 60 )); y=$(( 30 + (i / 5) * 50 ))
    case $kd in polygon|pie|pacman) m $x $y $((x + 20)) $((y + 20)); m $x $((y + 100)) $((x - 20)) $((y + 80));;
        *) m $((x - 20)) $((y - 20)) $((x + 20)) $((y + 20)); m $((x + 20)) $((y + 120)) $((x - 20)) $((y + 80));; esac
    i=$(( i + 1 ))
done
screenshot "smart-shapes-fill"
key ctrl+s; wait_real 1.0 "saved"; vx_run out "$F" --export "$VX/out.png"
fc() { local a p t; a="$(vx_px "$VX/out.png" "$2")"; for p in "${@:3}"; do t="$(vx_px "$VX/out.png" "$p")"; [[ "$t" == "$a" ]] || { fail "$1: $p is $t, $2 is $a"; return; }; done; [[ "$a" != *00 && "$a" != 000000* ]] && pass "$1: $a" || fail "$1 has no fill: $a"; }
i=0
for kd in polygon pie rect tab pill pacman dice bevel arrow; do
    x=$(( 40 + (i % 5) * 60 )); y=$(( 30 + (i / 5) * 50 )); i=$(( i + 1 ))
    for dy in 0 100; do
        case $kd in dice) ;; # (a wireframe or a solid of three shades: vector-smart.sh)
            pacman) fc "$kd +$dy" $((x - 10)),$((y + dy - 3)) $((x - 8)),$((y + dy + 6)) $((x - 3)),$((y + dy - 12)) $((x - 3)),$((y + dy + 12));;
            arrow) fc "$kd +$dy" $x,$((y + dy)) $((x - 6)),$((y + dy - 6)) $((x + 6)),$((y + dy + 6));;
            *) fc "$kd +$dy" $((x - 11)),$((y + dy - 3)) $((x + 11)),$((y + dy - 3)) $((x - 9)),$((y + dy + 7)) $((x + 9)),$((y + dy + 7)) $((x - 3)),$((y + dy - 11)) $((x + 3)),$((y + dy + 11)) $((x - 6)),$((y + dy - 8));; esac
    done
done
assert_no_crash
vx_done
