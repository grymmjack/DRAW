#!/bin/bash
# =============================================================================
# textmode-convert-ascii.sh — QA test: CONVERT TO ASCII uses the characters picked in the grid
# (Rick 2026-12-25: "the ASCII conversion isn't honoring or including the characters i've chosen
# in my map"; "or the presets as they imported from kaleidotron corrupted something?").
#
# A 640 x 400 picture: black, then a ramp of grays up to white; and a black shape on nothing.
#   1 the grid starts as the printable characters; the switches put sets in and out of it
#   2 NONE + three characters over 127, every switch off: exactly those (and blanks) are used,
#     black stays blank; a saved preset keeps them (MAP=)
#   3 USE ONLY shows in the grid; a click there takes it over
#   4 kaleidotron's presets: ink where the picture is light; a copy nobody changed is replaced by
#     the right one, one that was saved over stays and gets "<name> KALEIDOTRON" beside it
#   5 a black shape on a see-through layer is filled with ink, not left blank
#
# Dumps: <dump>.tconv (convert-lib.sh; TCM view n hex | TCU codes used | TCO |only | TCP mod |name).
# QA-TIMEOUT: 200
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
source "$DRAW_ROOT/QA/dock-lib.sh"; source "$DRAW_ROOT/QA/convert-lib.sh"

info "=== CONVERT TO ASCII: the characters picked ==="
TC_DIR="/tmp/draw-qa-tca-$$"
mkdir -p "$TC_DIR/data/DRAW/CONVERT-PRESETS/ASCII"
TC_OLD_XDG="${XDG_DATA_HOME-__unset__}"; TC_OLD_DD="${DRAW_DATA_DIR-__unset__}"
export XDG_DATA_HOME="$TC_DIR/data"; export DRAW_DATA_DIR="$(native_path "$TC_DIR/data/DRAW")"
PDIR="$TC_DIR/data/DRAW/CONVERT-PRESETS/ASCII"
SHIP="$DRAW_ROOT/ASSETS/PRESETS/CONVERT/ASCII"
magick -size 640x400 xc:black \( -size 400x320 gradient: -rotate 90 -resize '320x400!' \) -geometry +320+0 -composite -alpha off "$TC_DIR/ramp.png" || { fail "magick could not make the picture"; exit 0; }
magick -size 640x400 xc:none -fill black -draw 'polygon 40,200 600,20 600,380' "PNG32:$TC_DIR/shape.png"
# as DRAW gave them before 2026-12-25: Newschool untouched, Huge saved over at 160 x 80
printf '%s\n' KIND=ASCII COLUMNS=80 ROWS=50 FONT8=0 DITHER=0 DETAIL=1 COLOUR=0 INVERTCH=0 UPPER=-1 BLOCKS=0 BOX=0 CONTROL=0 \
    BRIGHTNESS=0.17 CONTRAST=0.73 GAMMA=1.7 SHADOWS=-0.65 HIGHLIGHTS=-0.65 POSTERIZE=0 HUE=0 SATURATION=0 VIBRANCE=0 SHARPEN=0.95 INVERT=1 > "$PDIR/ASCII Newschool.tcp"
sed 's/^COLUMNS=.*/COLUMNS=160/; s/^ROWS=.*/ROWS=80/; s/^INVERT=0/INVERT=1/; s/^DETAIL=0/DETAIL=1/' "$SHIP/ASCII Huge.tcp" > "$PDIR/ASCII Huge.tcp"
awk '{sub(/\r$/, ""); printf "%s\r\n", $0}' "$PDIR/ASCII Newschool.tcp" > "$TC_DIR/crlf"; mv "$TC_DIR/crlf" "$PDIR/ASCII Newschool.tcp" # (a copy with CR LF ends, as on Windows: still untouched)
cp "$PDIR/ASCII Huge.tcp" "$TC_DIR/huge"
command ls "$SHIP" | sed -n 's/\.tcp$//p' > "$PDIR/.examples-copied"

tck() { awk -v k="$1" '$1=="TCK" && $2==k {print $3; exit}' "$TC_F" 2>/dev/null; }
tcm() { grep -m1 '^TCM ' "$TC_F" 2>/dev/null | cut -d' ' -f2-; }
tcu() { grep -m1 '^TCU' "$TC_F" 2>/dev/null | cut -d' ' -f2-; }
tcp() { grep -m1 '^TCP ' "$TC_F" 2>/dev/null | cut -d' ' -f2-; }
grid() { # CODE: click it on the grid
    local x y w h; read -r _ x y w h <<< "$(grep -m1 '^TCG ' "$TC_F")"
    click $(( x + $1 % 16 * w + w / 2 )) $(( y + $1 / 16 * h + h / 2 )); wait_for 0.6 "click code $1 on the grid"
}
cmd() { # NAME: the command palette runs it
    local try ok=0
    for try in 1 2 3; do
        dk_park; key question; wait_for 1.0 "command palette"; dk_settle
        grep -q '^POPUP cmdpalette' "$DK_DUMP" 2>/dev/null && { ok=1; break; }
    done
    (( ok )) || { fail "no command palette for '$1'"; return 1; }
    type_text "$1"; wait_for 1.6 "filtered"; key Return; wait_for 1.5 "$1"
}
launch() { rm -f "$DK_DUMP" "$TC_F"; DRAW_EXTRA_ARGS="$1"; draw_launch 15; DRAW_EXTRA_ARGS=""; wait_for 1.5 "picture loaded"; dk_begin; }
draw_quit; draw_settle; launch "$TC_DIR/ramp.png"

# --- 1. the grid as it starts, the switches ---
cmd "Convert to ASCII"; tc_click W:2; tc_show PK:NONE
[[ "$(tcm | cut -d' ' -f1-2)" == "2 95" ]] && pass "the grid starts as the 95 printable characters" || fail "start: TCM [$(tcm)]"
tc_click A:BLOCKS
[[ "$(tcm | cut -d' ' -f2)|$(tck BLOCKS)" == "104|100" ]] && pass "BLOCKS AND SHADES puts its 9 in the grid" || fail "blocks: TCM [$(tcm)] BLOCKS [$(tck BLOCKS)]"
tc_click A:BLOCKS
[[ "$(tcm | cut -d' ' -f2)" == 95 ]] && pass "and takes them out" || fail "blocks off: TCM [$(tcm)]"

# --- 2. three picked ---
tc_click PK:NONE; grid 171; grid 241; grid 250
[[ "$(tcm | cut -d' ' -f2)" == 3 ]] && pass "NONE, then three picked" || fail "three: TCM [$(tcm)]"
[[ "$(tcu)" == "32 171 241 250" ]] && pass "the result has all three, black is blank, nothing else ($(tcu))" || fail "used: [$(tcu)] (want 32 171 241 250)"
screenshot "convert-ascii-picked"
tc_click P:SAVEAS; wait_for 0.8 "the name box"; key ctrl+a; type_text "QA Three"; key Return Return; wait_for 1.0 "saved as"
M=$(tcm | cut -d' ' -f3)
grep -q "^MAP=$M\$" "$PDIR/QA Three.tcp" && pass "a preset keeps the grid" || fail "preset: $(grep MAP "$PDIR/QA Three.tcp") (want $M)"
tc_click RESET; [[ "$(tcm | cut -d' ' -f2)" == 95 ]] && pass "RESET: the printable ones" || fail "reset: TCM [$(tcm)]"

# --- 3. USE ONLY ---
tc_click ONLY; type_text "#."; wait_for 0.3 "typed"; key Tab; wait_for 0.8 "USE ONLY"
[[ "$(tcm | cut -d' ' -f2)" == 3 ]] && pass "USE ONLY '#.' shows in the grid (with the blank)" || fail "only: TCM [$(tcm)]"
tc_show PK:NONE; grid 171
[[ "$(tcm | cut -d' ' -f2)|$(grep -m1 '^TCO ' "$TC_F")" == "4|TCO |" && " $(tcu) " == *" 171 "* && -z "$(tcu | tr ' ' '\n' | grep -vxE '32|35|46|171')" ]] && pass "a click adds to them, USE ONLY is empty" || fail "only + grid: TCM [$(tcm)] used [$(tcu)] $(grep -m1 '^TCO ' "$TC_F")"

# --- 4. the presets ---
[[ "$(tr -d '\r' < "$PDIR/ASCII Newschool.tcp" | grep -c '^INVERT=0$\|^DETAIL=0$')" == 2 ]] && pass "an untouched kaleidotron preset is replaced by the right one" || fail "Newschool: $(grep 'INVERT=\|DETAIL' "$PDIR/ASCII Newschool.tcp" | tr '\n' ' ')"
cmp -s "$TC_DIR/huge" "$PDIR/ASCII Huge.tcp" && cmp -s <(tr -d '\r' < "$SHIP/ASCII Huge.tcp") <(tr -d '\r' < "$PDIR/ASCII Huge KALEIDOTRON.tcp") && pass "one saved over stays, the right one is beside it" || fail "Huge: $(command ls "$PDIR" | tr '\n' '|')"
grep -q '^MAP=' "$SHIP/ASCII Dots.tcp" && pass "ASCII Dots has its hand-picked characters" || fail "ASCII Dots has no MAP"
key Escape; wait_for 0.6 "closed"
draw_quit; draw_settle; launch "$TC_DIR/shape.png"

# --- 5. a black shape on nothing; DRAW again: not copied twice ---
cmd "Convert to ASCII"
U=$(tcu); [[ -n "$U" && " $U " != *" 32 "* ]] && pass "a black shape: ink all over it ($U)" || fail "shape: used [$U]"
screenshot "convert-ascii-shape"
(( $(command ls "$PDIR" | grep -c KALEIDOTRON) == 1 )) && pass "started again: still one KALEIDOTRON copy" || fail "copies: $(command ls "$PDIR" | grep KALEIDOTRON | tr '\n' '|')"
key Escape; wait_for 0.6 "closed"
assert_no_crash
draw_quit; draw_settle
[[ "$TC_OLD_XDG" == __unset__ ]] && unset XDG_DATA_HOME || export XDG_DATA_HOME="$TC_OLD_XDG"
[[ "$TC_OLD_DD" == __unset__ ]] && unset DRAW_DATA_DIR || export DRAW_DATA_DIR="$TC_OLD_DD"
rm -rf "$TC_DIR"
info "=== CONVERT TO ASCII done ==="
