#!/bin/bash
# =============================================================================
# tbed-picture-size.sh - CUSTOMIZE TOOLBARS' PICTURES 1X .. 8X: the rows grow with the pictures, the
#   window keeps its size, the marked row stays in view, a click takes the row under it; 1X = as before
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt WORKSPACES_DIR=QA/.tbed-ws TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TOOLBARS_ZOOM=1
# =============================================================================
source "$DRAW_ROOT/QA/tbed-lib.sh"
info "=== CUSTOMIZE TOOLBARS: PICTURES ==="
rowh() { awk '$1 == "TBC" && $2 == "ls0" {print $6}' "$DK_DUMP"; }
rows() { awk '$1 == "TBC" && $2 == "lstop" {print $4}' "$DK_DUMP"; }
win() { grep -m1 '^WIN tbed ' "$DK_DUMP" | cut -d' ' -f5,6; }
tb_reset_ws; dk_begin; key b; tb_open; tb_click tab1
H1=$(rowh); R1=$(rows); W1=$(win); info "1X: $R1 rows of $H1"
tb_row ls 0; dk_park; dk_settle; snap_region $(( CX - 40 )) $(( CY - H1 / 2 )) 80 $H1 "row-1x"; A=$SNAP_RESULT
tb_ls_click 9; tb_state; [[ $TB_SEL == 9 ]] && pass "entry 9 is marked" || fail "marked: $TB_SEL"
tb_click zoom3; H3=$(rowh); (( H3 > 2 * H1 )) && pass "3X: rows of $H3" || fail "3X: rows of $H3"
[[ "$(win)" == "$W1" ]] && pass "the window keeps its size" || fail "window $(win), was $W1"
read -r _ _ TOP N _ <<< "$(grep '^TBC lstop ' "$DK_DUMP")"; (( 9 >= TOP && 9 < TOP + N )) && pass "the marked one is in view (rows $TOP + $N)" || fail "rows $TOP + $N"; screenshot "size-3x"
tb_row ls 1; click $CX $CY; wait_for 0.4 "click"; dk_settle; tb_state; [[ $TB_SEL == $(( TOP + 1 )) ]] && pass "a click takes the row under it" || fail "marked $TB_SEL, want $(( TOP + 1 ))"
tb_click search; type_text "layer prop"; wait_for 0.5 "typed"; dk_settle; screenshot "size-3x-find"
N0=$(tb_count toolbox); key Return; wait_for 1.0 "added"; dk_settle; (( $(tb_count toolbox) == N0 + 1 )) && pass "FIND, Enter adds the first" || fail "$(tb_count toolbox) entries, had $N0"; tb_click undo
tb_click search; key ctrl+a; key BackSpace; wait_for 0.4 "empty"; tb_click zoom8; H8=$(rowh); (( H8 > 2 * H3 && $(rows) >= 1 )) && pass "8X: $(rows) rows of $H8" || fail "8X: $(rows) rows of $H8"; screenshot "size-8x"
tb_click zoom1; [[ "$(rowh) $(rows)" == "$H1 $R1" ]] && pass "1X: as before" || fail "1X: $(rows) rows of $(rowh)"
tb_row ls 0; scroll_up $CX $CY; scroll_up $CX $CY; scroll_up $CX $CY; scroll_up $CX $CY; dk_settle; tb_ls_click 5; dk_park; dk_settle; tb_row ls 0; snap_region $(( CX - 40 )) $(( CY - H1 / 2 )) 80 $H1 "row-again"; assert_regions_same "$A" "$SNAP_RESULT" "the same row, the same picture"
tb_reset_ws
assert_no_crash
assert_window_exists
