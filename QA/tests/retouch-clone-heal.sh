#!/bin/bash
# =============================================================================
# retouch-clone-heal.sh - QA test: the retouch tools' CLONE and HEAL, colors, preview (TOOLS/RETOUCH)
#   1. CLONE: nothing without a source; Alt + click, then a copy; undo
#   2. HEAL: the spot is found on hover, a click takes it out; HEAL THE SELECTION
#   3. PALETTE ONLY; the preview in the brush on and off; [ and ]
# QA-TIMEOUT: 300
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE SELECTION_BAR=TRUE DOCK_DUMP=QA/.dock-dump.txt RETOUCH_TOOL=CLONE RETOUCH_SHAPE=ROUND RETOUCH_RADIUS=6 RETOUCH_FEATHER=0 RETOUCH_STRENGTHS=100,100,50,50,100,100,100,100 RETOUCH_KEEPS_GOING=FALSE RETOUCH_PALETTE_ONLY=FALSE RETOUCH_PREVIEW=TRUE CLONE_MOVES_ALONG=TRUE RETOUCH_ALL_LAYERS=FALSE HEAL_ALL_UNDER_IT=FALSE RETOUCH_FINDS=60
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
vn_helpers
info "=== retouch: CLONE, HEAL ==="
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
tool Clone; at 60 80; snap a; same o a "CLONE without a source: nothing"
vn_at 130 50; hover $(( AX - 1 )) $AY; sleep 0.2; raw_key down alt; sleep 0.3; hover $AX $AY; sleep 0.2; mouse_down $AX $AY; sleep 0.2; mouse_up; sleep 0.2; raw_key up alt; wait_for 0.5 "source"; vx_settle
w "$(R 8,9,10)" "-1 130 50" "Alt + click: the source"; w "$(R 2)" "CLONE" "still CLONE (no eyedropper)"
vn_at 60 80; hover $AX $AY; over; screenshot "retouch-clone"
at 60 80; snap a; w "$(px a 60,80 63,80 60,87)" "F02020FF 4080C0FF 808080FF" "a copy of it, brush-sized"
at 64 80; snap a; w "$(px a 60,80)" "F02020FF" "MOVES ALONG: the next stroke goes on from there"; undo; undo; snap a; same o a "two undos"

# 2
tool Heal; vn_at 130 50; hover $AX $AY; over; screenshot "retouch-heal"
N=$(R 13); (( N >= 9 && N < 40 )) && pass "HEAL: the spot is seen ($N px)" || fail "HEAL sees $N px"
vn_at 145 80; hover $AX $AY; over; w "$(R 13)" "0" "nothing on plain ground"
at 130 50; snap a; w "$(px a 130,50 129,49 131,51)" "4080C0FF 4080C0FF 4080C0FF" "a click: gone"; undo
key m; vx_settle; m 120 40 140 60; tool Heal; sbc 357; snap a; w "$(px a 130,50)" "4080C0FF" "HEAL THE SELECTION"; undo; key ctrl+d; vx_settle

# 3
tool Dodge; sbc 355; w "$(R 16)" "-1" "PALETTE ONLY"; at 145 80; snap a; undo; sbc 354; w "$(R 16)" "0" "ANY again"; at 145 80; snap c
[[ "$(px a 145,80)" != "$(px c 145,80)" ]] && pass "another color: one of the palette ($(px a 145,80), not $(px c 145,80))" || fail "PALETTE ONLY did not matter"; undo
vn_at 70 70; hover $AX $AY; over; snap_region $(( AX - 2 )) $(( AY + 3 )) 4 2 pv-on; F[pon]="$SNAP_RESULT"
vx_cmd "Retouch: Preview in the brush on / off"; w "$(R 18)" "0" "PREVIEW off"
vn_at 70 70; hover $AX $AY; over; snap_region $(( AX - 2 )) $(( AY + 3 )) 4 2 pv-off; F[poff]="$SNAP_RESULT"
assert_regions_differ "${F[pon]}" "${F[poff]}" "the preview shows in the brush, before a click"
k bracketright; w "$(R 3)" "7" "]: bigger"; k bracketleft; w "$(R 3)" "6" "[: smaller"
snap a; same o a "looking changed nothing"
vx_done
