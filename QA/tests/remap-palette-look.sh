#!/bin/bash
# =============================================================================
# remap-palette-look.sh — QA test: REMAP TO PALETTE without a dither takes the
# color that LOOKS nearest (Rick, 2026-12-25: the khaki of a DazzleDraw
# butterfly went to gray though the Apple II palette has a yellow; by plain RGB
# distance the gray is nearer). native/pal_near.h gj_pal_look; DEV/pal/unit.cpp.
# =============================================================================
# QA-OPTIONS: DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# QA-LAUNCH: self
info "=== Remap to Palette: the color that looks nearest ==="
RL_DIR="$(mktemp -d /tmp/draw-qa-remap-XXXXXX)"
# khaki | the picture's green | near-white gray: 80 px bands
magick -size 80x200 xc:'#D0DD8D' xc:'#00A360' xc:'#9C9C9C' +append "PNG32:$RL_DIR/bands.png"
. "$DRAW_ROOT/QA/fx-window-lib.sh"
cp "$DRAW_ROOT/ASSETS/PALETTES/APPLE2-LORES (16).GPL" "$RL_DIR/a2.gpl"
DRAW_EXTRA_ARGS="--palette $RL_DIR/a2.gpl $RL_DIR/bands.png"
fx_own_data

has() { # color wanted(1/0) name
    local n; n=$(magick "$SNAP_RESULT" -fill black +opaque "$1" -fill white -opaque "$1" -format '%[fx:int(mean*1000)]' info:)
    if (( $2 )); then (( n > 100 )) && pass "$3 ($n / 1000)" || fail "$3: $1 is $n / 1000"; else (( n == 0 )) && pass "$3" || fail "$3: $1 is $n / 1000"; fi
}
park_mouse
fx_open "Remap to Palette" REMAP-TO-PALETTE; fx_reset; fx_is "$(fx_v DITHER)" -1 "DITHER is OFF"
screenshot "remap-look"
key Return; wait_for 1.0 "remapped"; park_mouse
snap_region $(( CANVAS_CX - 110 )) $(( CANVAS_CY - 30 )) 220 60 "look-after"
has '#CFD50B' 1 "khaki went to the yellow"
has '#BFBFBF' 0 "none of it to the light gray"
has '#09CB01' 1 "the bright green to the bright green"
has '#808080' 1 "gray stays gray"
key ctrl+z; wait_for 0.5 "undo"
snap_region $(( CANVAS_CX - 110 )) $(( CANVAS_CY - 30 )) 220 60 "look-undone"
has '#D0DD8D' 1 "one undo: khaki again"
assert_no_crash
fx_own_data_end; DRAW_EXTRA_ARGS=""
rm -rf "$RL_DIR"
