#!/bin/bash
# =============================================================================
# image-adj-reset.sh — QA test: RESET in the effect windows that ignored it
# (BRIGHTNESS / CONTRAST, HUE / SATURATION, LEVELS, COLOR BALANCE: the button
# was drawn and clicked, no loop read the click - 2026-12-24).
# Each window: every slider moved (and PRESERVE BLACKS turned on where there is
# one) -> it looks different; RESET -> it looks as it did when it opened;
# Enter = OK -> the picture is what it was.
#
# QA-OPTIONS: DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
info "=== RESET in the adjustment windows ==="
. "$DRAW_ROOT/QA/fx-window-lib.sh"

canvas_focus b
wait_for 0.3 "Brush"
for n in 1 2 3 4 5 6; do key bracketright; done
click $(( 16 + 5 * 17 + 8 )) $(( VIEWPORT_H - STATUS_H - 6 )); wait_for 0.3 "Cyan"
drag $(( CANVAS_CX - 40 )) "$CANVAS_CY" $(( CANVAS_CX + 40 )) "$CANVAS_CY"
key grave; wait_for 0.3 "Stroke drawn"
park_mouse
snap_region $(( CANVAS_CX - 80 )) $(( CANVAS_CY - 60 )) 160 120 "reset-canvas"
CANVAS_WAS="$SNAP_RESULT"

# WORDS ID NAME CHECKBOX("" = none) SLIDER...: every value moved, RESET, Enter
ar_window() {
    local cmd=$1 id=$2 nm=$3 chk=$4 v was opened i=0 stuck=""; shift 4
    info "$nm"
    fx_open "$cmd" "$id" || return
    fx_reset; was="$(grep '^FXWV' <<< "$FX" | tr '\n' ' ')"; fx_shot PREVIEW "reset-$nm-opened"; opened="$SNAP_RESULT"
    for v in "$@"; do fx_slide "$v" $(( 80 - i * 17 )); i=$(( i + 1 )); done
    [[ -n "$chk" ]] && fx_click "$chk"
    for v in "$@" $chk; do [[ "$was" == *"FXWV $v=$(fx_v "$v") "* ]] && stuck="$stuck $v"; done
    screenshot "reset-$nm-moved"; fx_shot PREVIEW "reset-$nm-moved"
    [[ -z "$stuck" ]] && pass "$nm: every value moved" || fail "$nm: not moved:$stuck"
    assert_regions_differ "$opened" "$SNAP_RESULT" "$nm: the preview changes"
    fx_reset; screenshot "reset-$nm-reset"; fx_shot PREVIEW "reset-$nm-reset"
    fx_is "$(grep '^FXWV' <<< "$FX" | tr '\n' ' ')" "$was" "$nm: RESET puts every value back"
    assert_regions_same "$opened" "$SNAP_RESULT" "$nm: and the preview"
    key Return; wait_for 0.6 "OK"; fx_read; fx_is "$FX_ON" 0 "$nm: closed by Enter"
    park_mouse; snap_region $(( CANVAS_CX - 80 )) $(( CANVAS_CY - 60 )) 160 120 "reset-$nm-canvas"
    assert_regions_same "$CANVAS_WAS" "$SNAP_RESULT" "$nm: RESET then OK leaves the picture as it was"
    assert_no_crash
}
ar_window "brightness/contrast" BRIGHTNESS-CONTRAST brightness PRESERVEBLACKS BRIGHTNESS CONTRAST
ar_window "hue/saturation" HUE-SATURATION hue "" HUESHIFT SATSHIFT
ar_window "levels..." LEVELS levels "" OUTMAX INMAX OUTMIN INMIN
ar_window "color balance" COLOR-BALANCE balance CBPRESERVEBLACKS REDSHIFT GREENSHIFT BLUESHIFT

assert_window_exists
info "=== RESET test complete ==="
