#!/bin/bash
# =============================================================================
# remap-palette-error-diffusion.sh — QA test: Palette > Remap to Palette with
# an error-diffusion dither (Rick, 2026-11-15).
#
# The dialog offered Floyd-Steinberg ... Shiau-Fan but treated them as no
# dither at all (the per-pixel threshold gave 0.5 for them), so picking one
# gave the same flat bands as OFF. Now each pixel's miss is carried on to the
# pixels after it by the algorithm's own kernel (PALETTE_LOADER_remap_image%).
#
# A smooth gray ramp is remapped to the palette three times - OFF, FLOYD-
# STEINBERG, FAN - and each result is compared.
# =============================================================================
# The window is the effect window (GUI/FX-WINDOW) since 2026-12-25: its preview, its values kept.
# QA-OPTIONS: DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
info "=== Remap to Palette: error-diffusion dithers ==="
RM_DIR="$(mktemp -d /tmp/draw-qa-remap-XXXXXX)"
magick -size 200x320 gradient:'#202020-#e8e8e8' -rotate -90 "PNG32:$RM_DIR/ramp.png"
. "$DRAW_ROOT/QA/fx-window-lib.sh"
DRAW_EXTRA_ARGS="$RM_DIR/ramp.png"
fx_own_data

mid_after() { # the same canvas pixels right of the middle, however big the window's preview is
    fx_box PREVIEW; snap_region $(( BX + BW / 2 + 8 )) $(( BY + BH / 2 - 60 )) 120 120 "$1"
}
remap() { # DITHER's value (-1 = OFF, 4 = FLOYD-STEINBERG, 12 = FAN)
    local i
    fx_open "Remap to Palette" REMAP-TO-PALETTE || return
    fx_reset; fx_box DITHER
    for (( i = -1; i < $1; i++ )); do scroll_down $(( BX + BW / 2 )) $(( BY + BH / 2 )); wait_real 0.12 "next"; done
    fx_idle; fx_is "$(fx_v DITHER)" "$1" "$2: DITHER"
    if (( $1 >= 0 )); then fx_box STRENGTH && pass "$2: STRENGTH shows" || fail "$2: no STRENGTH"; else fx_box STRENGTH && fail "OFF: STRENGTH shows" || pass "OFF: no STRENGTH"; fi
    fx_box MIXFOLD && fail "MIX shows: it is for one layer" || pass "$2: no MIX (every visible layer)"
    mid_after "remap-shown-$2"; SHOWN="$SNAP_RESULT"
    screenshot "remap-dialog-$2"
    key Return; wait_for 1.0 "remapped"
    park_mouse
    snap_region $(( CANVAS_CX - 120 )) $(( CANVAS_CY - 40 )) 240 80 "remap-$2"
    NC=$(magick "$SNAP_RESULT" -format '%k' info: 2>/dev/null)
}
same_as_shown() { # the layer now, seen in LEVELS (its defaults change nothing) = the preview before OK
    fx_open "levels..." LEVELS; mid_after "remap-layer-$1"; assert_regions_same "$SHOWN" "$SNAP_RESULT" "$1: the layer is what the preview showed"
    key Escape; wait_for 0.3 "closed"
}

park_mouse
snap_region $(( CANVAS_CX - 120 )) $(( CANVAS_CY - 40 )) 240 80 "ramp"; RAMP="$SNAP_RESULT"
remap -1 off; OFF="$SNAP_RESULT"; OFF_NC=$NC
info "OFF: $OFF_NC colors"
cmp -s "$RAMP" "$OFF" && fail "Remap to Palette (OFF) left the ramp as it was" || pass "Remap to Palette (OFF) remapped the ramp ($OFF_NC colors)"
key ctrl+z; wait_for 0.5 "undo"
snap_region $(( CANVAS_CX - 120 )) $(( CANVAS_CY - 40 )) 240 80 "ramp-undone"; assert_regions_same "$RAMP" "$SNAP_RESULT" "one undo: the ramp again"

remap 4 fs; FS="$SNAP_RESULT"; FS_NC=$NC
info "FLOYD-STEINBERG: $FS_NC colors"
cmp -s "$OFF" "$FS" && fail "FLOYD-STEINBERG gave the same flat bands as OFF" || pass "FLOYD-STEINBERG dithers (not the same as OFF)"
(( FS_NC <= OFF_NC + 4 )) && pass "FLOYD-STEINBERG uses palette colors only ($FS_NC colors, OFF $OFF_NC)" || fail "FLOYD-STEINBERG left $FS_NC colors (OFF $OFF_NC) - not palette colors?"
same_as_shown fs
key ctrl+z; wait_for 0.5 "undo"

remap 12 fan; FAN="$SNAP_RESULT"
cmp -s "$FS" "$FAN" && fail "FAN looks the same as FLOYD-STEINBERG" || pass "FAN dithers its own way (not FLOYD-STEINBERG)"
cmp -s "$OFF" "$FAN" && fail "FAN gave the same flat bands as OFF"
screenshot "remap-fan"
fx_open "Remap to Palette" REMAP-TO-PALETTE; fx_is "$(fx_v DITHER)" 12 "opens with the values used last"
key Escape; wait_for 0.3 "closed"
assert_no_crash
fx_own_data_end; DRAW_EXTRA_ARGS=""
rm -rf "$RM_DIR"
