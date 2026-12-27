#!/bin/bash
# =============================================================================
# retouch-tools.sh - QA test: the eight retouch tools (TOOLS/RETOUCH, native/retouch.h)
#   1. the toolbox: eight buttons under a divider, a click takes the tool and pushes its button
#   2. DODGE lighter, right button darker, only under the brush, one undo step; ONCE A STROKE
#      stays, KEEPS GOING gets stronger; Shift + click a line; a selection holds it in; Esc
#   3. BLUR mixes, right button does not; SCRAMBLE and PIXELATE bring no new colors here
# The rest: retouch-clone-heal.sh
# QA-TIMEOUT: 300
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE SELECTION_BAR=TRUE DOCK_DUMP=QA/.dock-dump.txt RETOUCH_TOOL=CLONE RETOUCH_SHAPE=ROUND RETOUCH_RADIUS=6 RETOUCH_FEATHER=0 RETOUCH_STRENGTHS=100,100,50,50,100,100,100,100 RETOUCH_KEEPS_GOING=FALSE RETOUCH_PALETTE_ONLY=FALSE RETOUCH_PREVIEW=TRUE CLONE_MOVES_ALONG=TRUE RETOUCH_ALL_LAYERS=FALSE HEAL_ALL_UNDER_IT=FALSE RETOUCH_FINDS=60
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
vn_helpers
info "=== the retouch tools ==="
declare -A F
R() { grep -m1 '^RTCH ' "$VX_DUMP" | cut -d' ' -f"$1"; } # 2 tool 3 radius 4 feather 5 strength 6 shape 7 doing 8 source 9 10 x y 13 spots 14 healed 15 strokes 16 palette 17 keeps 18 preview
b() { read -r BX BY BW BH <<< "$(awk -v n="$1" '$1=="BTN" && $2=="toolbox" && $6==n {print $7, $8, $9, $10}' "$VX_DUMP" | head -1)"; }
sbc() { read -r _ _ CX CY CW CT _ <<< "$(grep -m1 "^SELBARC $1 " "$VX_DUMP")"; [[ -n "$CX" ]] && click $(( CX + CW / 2 )) $(( CY + 7 )) || fail "no control $1 on the bar"; CX=""; wait_for 0.4 "bar"; park_mouse; vx_settle; }
snap() { key ctrl+s; wait_real 1.5 "saved"; vx_run "$1" "$DOC" --export "$VX/$1.png"; }
at() { vn_at $1 $2; mouse_down $AX $AY ${3:-1}; sleep 0.15; mouse_up ${3:-1}; wait_for 0.4 "dab"; vx_settle; } # at X Y [button]
over() { sleep 0.15; hover $(( AX + 1 )) $AY; wait_real 0.4 "over it"; } # rests there (vx_settle would leave)
px() { vx_px "$VX/$1.png" "${@:2}"; }
light() { local v; v="$(px "$1" "$2")"; echo $(( 16#${v:0:2} )); }
same() { w "$(magick compare -metric AE "$VX/$1.png" "$VX/$2.png" null: 2>&1 | cut -d' ' -f1)" "0" "$3"; }
tool() { vx_cmd "Retouch: $1"; vx_settle; }

DOC="$VX/doc.draw"
magick -size 160x100 xc:'#808080' \( -size 30x30 pattern:gray50 \) -geometry +10+10 -composite -fill '#4080C0' -draw 'rectangle 100,0 159,99' -fill '#F02020' -draw 'rectangle 129,49 131,51' -type TrueColor "$VX/p.png"
vx_run mp "$VX/p.png" --export "$DOC"; w "$(vx_rc mp)" "0" "a document"
vx_relaunch "$DOC"; snap o

# 1
w "$(grep -c '^BTN toolbox' "$VX_DUMP")" "41" "the toolbox: 40 buttons and a divider"
i=0
for t in CLONE HEAL DODGE BURN SHARPEN BLUR PIXELATE SCRAMBLE; do
    b "cmd:$(( 4020 + i ))"; i=$(( i + 1 ))
    [[ -n "$BX" ]] || { fail "$t: no button"; continue; }
    [[ $t == DODGE ]] && { snap_region $BX $BY $BW $BH tb-off; F[off]="$SNAP_RESULT"; }
    click $(( BX + BW / 2 )) $(( BY + BH / 2 )); wait_for 0.5 "clicked"; park_mouse; vx_settle; w "$(R 2)" "$t" "its button"
    [[ $t == DODGE ]] && { snap_region $BX $BY $BW $BH tb-on; F[on]="$SNAP_RESULT"; assert_regions_differ "${F[off]}" "${F[on]}" "DODGE's button is pushed"; }
done
screenshot "retouch-toolbox"

# 2
tool Dodge; at 70 70; snap a; A=$(light a 70,70)
(( A > 150 )) && pass "DODGE: lighter ($A)" || fail "DODGE: $A"
w "$(px a 70,78 70,62 61,70)" "808080FF 808080FF 808080FF" "nothing outside the brush"
undo; snap a2; same o a2 "one Ctrl+Z: as it was"
at 70 70 3; snap a; B=$(light a 70,70); (( B < 110 )) && pass "right button: darker ($B)" || fail "right button: $B"; undo
m 60 70 80 70; snap a; w "$(light a 70,70)" "$A" "ONCE A STROKE: a drag over it is no stronger"; undo
sbc 352; w "$(R 17)" "-1" "KEEPS GOING"
vn_at 70 70; mouse_down $AX $AY; sleep 0.9; mouse_up; wait_for 0.5 "held"; vx_settle; snap a; C=$(light a 70,70)
(( C > A )) && pass "held: stronger ($C)" || fail "held: $C, once: $A"; undo; sbc 351
at 50 80; vn_at 85 80; raw_key down shift; sleep 0.1; mouse_down $AX $AY; sleep 0.1; mouse_up; raw_key up shift; wait_for 0.5 "line"; vx_settle
snap a; w "$(light a 68,80)" "$A" "Shift + click: a line from the last one"; undo; undo
key m; vx_settle; m 60 60 70 70; tool Dodge; at 70 70; snap a
(( $(light a 67,67) > 150 )) && w "$(px a 73,70)" "808080FF" "a selection holds it in" || fail "in the selection: $(px a 67,67)"
undo; key ctrl+d; vx_settle
vn_at 60 70; mouse_down $AX $AY; sleep 0.1; vn_at 80 70; hover $AX $AY; sleep 0.2; raw_key down Escape; sleep 0.1; raw_key up Escape; sleep 0.2; mouse_up; wait_for 0.5 "Esc"; vx_settle
snap a; same o a "Esc in the stroke: taken back"; w "$(R 2)" "DODGE" "still the tool"

# 3
tool Blur; at 25 25; snap a; V=$(light a 25,25); (( V > 90 && V < 165 )) && pass "BLUR: the checker goes grey ($V)" || fail "BLUR: $V"
undo; tool Scramble; m 18 25 32 25; snap a
w "$(magick compare -metric AE "$VX/o.png" "$VX/a.png" null: 2>&1 | cut -d' ' -f1 | awk '{print ($1>20)}') $(magick "$VX/a.png" -format %k info:)" "1 $(magick "$VX/o.png" -format %k info:)" "SCRAMBLE: moved, the same colors"
undo; tool Pixelate; at 100 50; snap a; w "$(px a 97,48)" "$(px a 98,49)" "PIXELATE: squares"
[[ "$(px a 97,48)" != "$(px o 97,48)" || "$(px a 101,50)" != "$(px o 101,50)" ]] && pass "the edge is in a square" || fail "PIXELATE did nothing"; undo

vx_done
