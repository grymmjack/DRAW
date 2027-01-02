#!/bin/bash
# =============================================================================
# textmode-convert-atari.sh - QA test: CONVERT TO VT-52 (Atari ST) and ATASCII (Atari 400 / 800)
#   (Rick 2027-01-01: "go with your picks on CONVERT TO"; GUI/TEXTCONV, atx_gray / atx_hue_of)
#   1. VT-52: LOW 40 x 25 to start, MEDIUM / HIGH change columns, colors and font; only characters the ST
#      has; COLORS ONLY = spaces; a character it has not can't be picked; the layer, undo
#   2. ATASCII: 40 x 24, another hue changes no character, dark letters on a light screen do; HUE FROM
#      THE PICTURE, STANDARD COLORS; a preset keeps the three numbers; the layer has its two colors
#   3. a picture imported onto an ATASCII layer is ATASCII too, in the layer's colors
# QA-LAUNCH: self
# QA-TIMEOUT: 240
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"; source "$DRAW_ROOT/QA/vector-lib.sh"; source "$DRAW_ROOT/QA/convert-lib.sh"; source "$DRAW_ROOT/QA/box-lib.sh"
info "=== CONVERT TO VT-52 and ATASCII ==="
is() { [[ "$1" == $2 ]] && pass "$3: ${1:-none}" || { fail "$3: '$1', wanted '$2'"; screenshot "convatari-fail"; }; }
TC_DIR="/tmp/draw-qa-tat-$$"; mkdir -p "$TC_DIR/data"
OLD_XDG="${XDG_DATA_HOME-__unset__}"; export XDG_DATA_HOME="$TC_DIR/data" DRAW_DATA_DIR="$(native_path "$TC_DIR/data/DRAW")"
PDIR="$TC_DIR/data/DRAW/CONVERT-PRESETS/ATASCII"
# a red to black picture with a white disk: light, dark and a hue
magick -size 640x400 gradient:'#E03028'-'#100000' -fill white -draw 'circle 320,200 320,80' "PNG32:$TC_DIR/pic.png" || { fail "magick could not make the picture"; exit 0; }
tck() { awk -v k="$1" '$1=="TCK" && $2==k {print $3; exit}' "$TC_F"; }
tcu() { grep -m1 '^TCU' "$TC_F" | cut -d' ' -f2-; }
size() { tcd | cut -d' ' -f3-7; } # kind cols rows cellW cellH
picked() { grep -m1 '^TCM ' "$TC_F" | cut -d' ' -f3; }
tmg() { grep -m1 '^TMG ' "$DK_DUMP" | cut -d' ' -f3-7; }
pal() { grep -m1 '^TMPAL ' "$DK_DUMP" | cut -d' ' -f2-4; }
layers() { grep -m1 '^LAYERS ' "$DK_DUMP" | cut -d' ' -f2; }
pick() { # CODE: a click on it in the CHARACTERS grid
    local gx gy gw gh; tc_show PK:GRID; read -r _ gx gy gw gh <<< "$(grep -m1 '^TCG ' "$TC_F")"
    click $(( gx + ($1 % 16) * gw + gw / 2 )) $(( gy + ($1 / 16) * gh + gh / 2 )); wait_for 0.4 "character $1"; dk_park; wait_for 0.3 "taken"
}
opened() { local i; for i in $(seq 1 40); do [[ "$(tcd)" == 1* ]] && return; sleep 0.1; done; fail "the window did not open"; }
draw_quit; draw_settle; rm -f "$DK_DUMP" "$TC_F"
DRAW_EXTRA_ARGS="--option LAST_DIR_IMPORT=$TC_DIR $TC_DIR/pic.png"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "picture loaded"; dk_begin

info "--- 1. VT-52 ---"
vx_cmd "Convert to VT-52"; opened
is "$(size)" "4 40 25 8 8" "LOW: 40 x 25 of 8 x 8"
is "$(tcu | tr ' ' '\n' | awk '$1 < 32 || $1 > 126' | wc -l) $(( $(tcu | wc -w) > 5 ))" "0 1" "plain characters, more than five of them"
screenshot "convatari-vt-low"
tc_click VS:1; is "$(size)" "4 80 25 8 8" "MEDIUM"
tc_click VS:2; is "$(size)" "4 80 25 8 16" "HIGH: letters twice as high"; screenshot "convatari-vt-high"
tc_click VS:0; is "$(size)" "4 40 25 8 8" "LOW again"
tc_click SH:0; is "$(tcu)" "32" "COLORS ONLY: spaces"; screenshot "convatari-vt-colors"; tc_click SH:1
tc_click W:2; is "$(picked)" 95 "95 characters to start"
tc_click PK:NONE; pick 219; is "$(picked)" 0 "the ST has no full block"; pick 65; pick 46
is "$(picked) $(tcu)" "2 32 46 65" "A and . picked: those and the space"
tc_click RESET; is "$(size) $(picked)" "4 40 25 8 8 95" "RESET"
key Return; wait_for 1.5 "converted"; dk_park; dk_settle
is "$(tmg) $(pal)" "40 25 8 8 4 16 FFFFFF FF0000" "a VT-52 layer in the ST's colors"; screenshot "convatari-vt-layer"
key Escape; wait_for 0.5 "editing ends"; dk_park; key ctrl+z; wait_for 1.0 "undo"; dk_park; dk_settle
is "$(tmg)" "" "one undo takes it away"

info "--- 2. ATASCII ---"
rm -f "$TC_F"; vx_cmd "Convert to ATASCII"; opened
is "$(size)" "5 40 24 8 8" "40 x 24 of 8 x 8"; is "$(tck ATHUE) $(tck ATSCREEN) $(tck ATLETTERS)" "900 200 500" "hue 9, screen 2, letters 5"
U=$(tcu); is $(( $(wc -w <<< "$U") > 8 )) 1 "more than eight characters"; screenshot "convatari-at"
tc_type V:ATHUE 4; is "$(tck ATHUE) $(tcu)" "400 $U" "another hue: the same characters"
tc_type V:ATSCREEN 7; tc_type V:ATLETTERS 1; [[ "$(tcu)" != "$U" ]] && pass "dark letters on a light screen: matched the other way round" || fail "the same characters on a light screen"
screenshot "convatari-at-light"
tc_click ATSTD; is "$(tck ATHUE) $(tck ATSCREEN) $(tck ATLETTERS) $(tcu)" "900 200 500 $U" "STANDARD COLORS"
tc_click ATPIC; is "$(tck ATHUE)" "300" "HUE FROM THE PICTURE: red"
tc_click P:SAVEAS; bx_wait "SAVE ATASCII PRESET"; key ctrl+a; type_text "Red"; key Return Return; bx_gone; wait_for 0.8 "saved"
is "$(grep -c '^ATHUE=3\|^ATSCREEN=2\|^ATLETTERS=5\|^COLUMNS=40' "$PDIR/Red.tcp" 2>/dev/null | tr -d '\r')" 4 "the preset has them"
tc_click RESET; is "$(tck ATHUE)" 900 "RESET"; tc_click P:NEXT; [[ "$(tck ATHUE)" == 300 ]] || tc_click P:NEXT; is "$(tck ATHUE) $(size)" "300 5 40 24 8 8" "the preset again"
key Return; wait_for 1.5 "converted"; dk_park; dk_settle
is "$(tmg) $(pal)" "40 24 8 8 5 2 822A0D E89073" "an ATASCII layer in two reds"; screenshot "convatari-at-layer"

info "--- 3. a picture onto that layer ---"
rm -f "$TC_F"; key Escape; wait_for 0.5 "editing ends"; dk_park
vx_cmd "Import Image"; type_text "pic.png"; wait_for 0.4 "typed"; key Return Return; opened
is "$(tcd | cut -d' ' -f3)" 5 "the window is ATASCII, as the layer"; screenshot "convatari-at-stamp"
is "$(tck ATHUE) $(tck ATSCREEN) $(tck ATLETTERS)" "300 200 500" "in the layer's colors"
key Return; wait_for 1.5 "the stamp"; dk_park; dk_settle
is "$(grep -m1 '^TMSEL ' "$DK_DUMP" | cut -d' ' -f7)" "-1" "the picture's cells are up as a stamp"
key space; wait_for 0.4 "stamped"; key Escape; wait_for 0.4 "the stamp ends"; dk_park; dk_settle
is "$(tmg) $(pal)" "40 24 8 8 5 2 822A0D E89073" "the layer keeps its two colors"; screenshot "convatari-at-stamped"
assert_no_crash

draw_quit; draw_settle; unset DRAW_DATA_DIR
if [[ "$OLD_XDG" == __unset__ ]]; then unset XDG_DATA_HOME; else export XDG_DATA_HOME="$OLD_XDG"; fi
rm -rf "${TC_DIR:?}"
info "=== CONVERT TO VT-52 and ATASCII done ==="
