#!/bin/bash
# =============================================================================
# menu-layer-icons.sh - QA test: the rows that make a kind of layer show its picture (MENU_row_icon,
#   LMK_of_action%; Rick 2026-12-27: "add the layer type icons into the menu for the layer kinds")
#   LAYER > NEW LAYER OF KIND: one at the left of each kind's row, none where no kind is made; the
#   layer's right-click > TURN IT INTO: the same pictures; a dimmed row's is fainter
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"; source "$DRAW_ROOT/QA/menu-lib.sh"
info "=== Menu rows show the kind of layer they make ==="
# gutter X Y NAME - how far the picture's place is from one flat color (0 = nothing there)
gutter() { snap_region $(( $1 + 4 )) $(( $2 + 1 )) 9 8 "$3" >&2; magick "$SNAP_RESULT" -colorspace Gray -format '%[fx:int(standard_deviation*1000)]' info:; }
dk_begin; dk_settle
mn_open layer; mn_hover 0 "NEW LAYER OF KIND"; key Right; dk_settle
screenshot "menu-layer-icons"
N=0; BAD=""
while read -r act x y use label; do
    g=$(gutter "$x" "$y" "row-$act"); N=$((N + 1)); (( g > 10 )) || BAD+="$label ($g); "
done < <(awk '$1=="MROW" && $2==1 && $8==0 && $4>0 {s=$0; for (i=0;i<13;i++) sub(/^[^ ]+ /,"",s); print $4,$5,$6,$9,s}' "$DK_DUMP")
(( N >= 8 )) && [[ -z "$BAD" ]] && pass "NEW LAYER OF KIND: $N rows, a picture on each" || { fail "$N rows, without a picture: $BAD"; }
key Escape Escape Escape; wait_for 0.3 "closed"; dk_settle

dk_p layers; right_click $(( P_X + P_W / 2 )) $(( P_Y + 26 )); wait_for 0.5 "the layer's menu"; dk_settle
key T; dk_settle; key Right; dk_settle; screenshot "menu-turn-into-icons"
for a in 2830 2832 3614 730 713; do
    read -r x y <<< "$(awk -v a=$a '$1=="LPMENUR" && $10==1 && $3==a {print $7, $4}' "$DK_DUMP")"
    [[ -n "$x" ]] || { fail "TURN IT INTO: no row $a"; continue; }
    g=$(gutter "$x" "$y" "turn-$a")
    if [[ $a == 713 ]]; then (( g < 5 )) && pass "PIXELS: no picture" || fail "PIXELS has a picture ($g)"
    else (( g > 10 )) && pass "TURN IT INTO $a: a picture ($g)" || fail "TURN IT INTO $a: none ($g)"; fi
done
key Escape Escape; assert_no_crash
