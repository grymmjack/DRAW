#!/bin/bash
# =============================================================================
# image-adj-reset.sh — QA test: RESET in the effect windows that ignored it
# (BRIGHTNESS / CONTRAST, HUE / SATURATION, LEVELS, COLOR BALANCE: the button
# was drawn and clicked, no loop read the click - 2026-12-24).
# Each window: every slider moved (and PRESERVE BLACKS turned on where there is
# one) -> it looks different; RESET -> it looks as it did when it opened;
# Enter = OK -> the picture is what it was.
#
# Dump: <dump>.dialog (DLG 1 x y w h titleH noClose, viewport px).
# QA-OPTIONS: DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
info "=== RESET in the adjustment windows ==="
. "$DRAW_ROOT/QA/fx-window-lib.sh" # (BRIGHTNESS / CONTRAST is the effect window now)
AR_DUMP="$DRAW_ROOT/QA/.dock-dump.txt.dialog"

ar_dlg() { # the window's place -> DX DY DW DH ("" = none open)
    local on
    read -r _ on DX DY DW DH _ <<< "$(tr -d '\r' < "$AR_DUMP" 2>/dev/null)"
    [[ "$on" == 1 ]] || DX=""
}
ar_pt() { # X Y in the window's own pixels (it is 256 wide) -> PX PY
    PX=$(( DX + $1 * DW / 256 )); PY=$(( DY + $2 * DW / 256 ))
}
ar_click() { ar_pt "$1" "$2"; click "$PX" "$PY"; wait_for 0.3 "click"; }
ar_shot() { ar_pt 128 6; hover "$PX" "$PY"; wait_for 0.4 "drawn"; snap_region "$DX" "$DY" "$DW" "$DH" "$1"; }

# window <palette words> <name> <sliders> <toggle 0/1>
ar_window() {
    local cmd=$1 nm=$2 n=$3 tog=$4 i opened moved reset
    info "$nm"
    rm -f "$AR_DUMP"
    park_mouse; key question; wait_for 0.6 "Command palette"
    type_text "$cmd"; wait_for 0.4 "Filtered"; key Return; wait_for 1.0 "$nm"
    ar_dlg
    if [[ -z "$DX" ]]; then fail "$nm: the window did not open"; return; fi
    ar_shot "reset-$nm-opened"; opened="$SNAP_RESULT"
    # slider i: its track is at y 36 + 144 (the preview) + i * 38, x 8..248
    for (( i = 0; i < n; i++ )); do ar_click $(( 90 + i * 25 )) $(( 187 + i * 38 )); done
    (( tog )) && ar_click 16 $(( 180 + (n - 1) * 38 + 24 + 8 ))
    ar_shot "reset-$nm-moved"; moved="$SNAP_RESULT"
    screenshot "reset-$nm-moved"
    assert_regions_differ "$opened" "$moved" "$nm: the sliders move"
    ar_click 127 $(( DH * 256 / DW - 19 ))
    ar_shot "reset-$nm-reset"; reset="$SNAP_RESULT"
    screenshot "reset-$nm-reset"
    assert_regions_same "$opened" "$reset" "$nm: RESET puts every value back"
    key Return; wait_for 0.6 "OK"
    ar_dlg
    [[ -z "$DX" ]] && pass "$nm: closed by Enter" || fail "$nm: still open"
    park_mouse
    snap_region $(( CANVAS_CX - 80 )) $(( CANVAS_CY - 60 )) 160 120 "reset-$nm-canvas"
    assert_regions_same "$CANVAS_WAS" "$SNAP_RESULT" "$nm: RESET then OK leaves the picture as it was"
    assert_no_crash
}

canvas_focus b
wait_for 0.3 "Brush"
for n in 1 2 3 4 5 6; do key bracketright; done
click $(( 16 + 5 * 17 + 8 )) $(( VIEWPORT_H - STATUS_H - 6 )); wait_for 0.3 "Cyan"
drag $(( CANVAS_CX - 40 )) "$CANVAS_CY" $(( CANVAS_CX + 40 )) "$CANVAS_CY"
key grave; wait_for 0.3 "Stroke drawn"
park_mouse
snap_region $(( CANVAS_CX - 80 )) $(( CANVAS_CY - 60 )) 160 120 "reset-canvas"
CANVAS_WAS="$SNAP_RESULT"

# the same in the effect window: every value moved, RESET, Enter
fx_open "brightness/contrast" BRIGHTNESS-CONTRAST; fx_reset
W0="$(grep '^FXWV' <<< "$FX")"; fx_shot PREVIEW "reset-brightness-opened"; opened="$SNAP_RESULT"
fx_slide BRIGHTNESS 80; fx_slide CONTRAST 25; fx_click PRESERVEBLACKS
screenshot "reset-brightness-moved"; fx_shot PREVIEW "reset-brightness-moved"
[[ "$(fx_v BRIGHTNESS)" != 0 && "$(fx_v CONTRAST)" != 0 && "$(fx_v PRESERVEBLACKS)" != 0 ]] && pass "brightness: every value moved" || fail "brightness: $(grep '^FXWV' <<< "$FX" | tr '\n' ' ')"
assert_regions_differ "$opened" "$SNAP_RESULT" "brightness: the preview changes"
fx_reset; screenshot "reset-brightness-reset"; fx_shot PREVIEW "reset-brightness-reset"
fx_is "$(grep '^FXWV' <<< "$FX" | tr '\n' ' ')" "$(tr '\n' ' ' <<< "$W0")" "brightness: RESET puts every value back"
assert_regions_same "$opened" "$SNAP_RESULT" "brightness: and the preview"
key Return; wait_for 0.6 "OK"; fx_read; fx_is "$FX_ON" 0 "brightness: closed by Enter"
park_mouse; snap_region $(( CANVAS_CX - 80 )) $(( CANVAS_CY - 60 )) 160 120 "reset-brightness-canvas"
assert_regions_same "$CANVAS_WAS" "$SNAP_RESULT" "brightness: RESET then OK leaves the picture as it was"
ar_window "hue/saturation" "hue" 2 0
ar_window "levels..." "levels" 4 0
ar_window "color balance" "balance" 3 1

assert_window_exists
info "=== RESET test complete ==="
