#!/bin/bash
# editbar-apron-lib.sh - helpers for editbar-apron-ops*.sh (sourced): the fixtures,
# start FIXTURE (a fresh DRAW on it), move_layer, the red-area count, check.
source "$DRAW_ROOT/QA/dock-lib.sh"
EA_DIR="$(mktemp -d /tmp/draw-qa-edapron-XXXXXX)"
magick -size 320x200 xc:none -fill '#c00000' -draw 'rectangle 140,80 179,119' "PNG32:$EA_DIR/square.png"
magick -size 320x200 xc:none -fill '#c00000' -draw 'rectangle 300,90 319,109' "PNG32:$EA_DIR/edge-small.png"
magick -size 320x200 xc:none -fill '#c00000' -draw 'rectangle 290,70 309,129' "PNG32:$EA_DIR/edge-tall.png"

start() { # FIXTURE
    draw_quit; draw_settle
    DRAW_EXTRA_ARGS="$EA_DIR/$1"
    draw_launch 15; wait_for 1.5 "loaded"
    dk_begin
    read -r _ Z _ _ _ <<< "$(grep -m1 '^VIEW ' "$DK_DUMP")"
    read -r _ OX OY <<< "$(grep -m1 '^CVORG ' "$DK_DUMP")"
    key grave; wait_for 0.1 "pointer"
}
sx() { echo $(( OX + $1 * Z / 100 )); }
sy() { echo $(( OY + $1 * Z / 100 )); }
eb() { awk -v n="$1" '$1=="BTN" && $2=="editbar" && $6==n {print $7+int($9/2)" "$8+int($10/2); exit}' "$DK_DUMP"; }
ebclick() { local X Y; read -r X Y <<< "$(eb "$1")"; click "$X" "$Y"; wait_for 0.6 "$1"; }
move_layer() { # DX (canvas px) - the whole layer (no selection), applied
    key ctrl+d; wait_for 0.2 "deselect"
    key v; wait_for 0.3 "move tool"
    drag "$(sx 150)" "$(sy 30)" "$(sx $(( 150 + $1 )))" "$(sy 30)"; wait_for 0.6 "move"
    key Return; wait_for 0.5 "apply"
}
red_area() { # canvas px of red in canvas (20..319, 20..179)
    dk_park
    snap_region "$(sx 20)" "$(sy 20)" $(( 300 * Z / 100 )) $(( 160 * Z / 100 )) "area"
    magick "$SNAP_RESULT" -colorspace HSL -channel G -separate -threshold 80% -format '%[fx:mean]' info: 2>/dev/null | awk '{printf "%d", $1 * 300 * 160 + 0.5}'
}
check() { # NAME WANT
    local got; got=$(red_area)
    screenshot "editbar-apron-$1"
    if (( got * 100 >= $2 * 95 && got * 100 <= $2 * 105 )); then pass "$1: all the art is back (${got}px of $2)"
    else fail "$1: ${got}px of the art left (want $2): the op cut what was in the apron"; fi
}

