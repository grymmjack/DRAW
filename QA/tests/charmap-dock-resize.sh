#!/bin/bash
# =============================================================================
# charmap-dock-resize.sh — QA test: the DOCKED character map resizes (R4-29,
# Rick 2026-12-07: "i cannot re arrange/resize the docked character map - ...
# old settings like num cols, etc. that might be clobbering the resize").
#
#   1 docked in its column: its inner edge dragged out -> a wider column, more
#     cells a row (the CHARMAP_CELLS_PER_ROW setting only sets where it starts)
#   2 dragged in -> narrower, fewer cells a row; nothing scrolls sideways (the
#     cells flow into the width)
#   3 moved under the layers: docked there, its cells flow into that column
#
# Dump: P / SLOT / COL lines; CMAPC cols cellW pad panelW inRow; CMAPX scrollX
# maxX ... (units).
# QA-TIMEOUT: 150
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE CHARMAP_VISIBLE=1 CHARMAP_ZOOM_LEVEL=1 CHARMAP_CELLS_PER_ROW=8
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"

info "=== Character map: docked, it resizes ==="
colw() { dk_p "$1"; dk_slot "$P_SLOT"; dk_col "$S_COL"; CX=$C_X; CW=$C_W; CSIDE=$C_SIDE; CY=$C_Y; }
cm() { read -r _ CM_COLS CM_CW CM_PAD CM_PW _ <<< "$(grep -m1 '^CMAPC ' "$DK_DUMP")"; read -r _ X_SX X_MX _ <<< "$(grep -m1 '^CMAPX ' "$DK_DUMP")"; }
inner_x() { if (( $1 == 1 )); then echo $(( $2 + $3 )); else echo "$2"; fi; } # side x w
grow_dx() { if (( $1 == 1 )); then echo "$2"; else echo $(( -$2 )); fi; }

dk_begin
dk_docked charmap && pass "the character map is docked" || fail "not docked: $(grep -m1 '^P charmap ' "$DK_DUMP")"
colw charmap; cm; W0=$CW; C0=$CM_COLS
info "its column: x=$CX w=$CW side $CSIDE; $CM_COLS cells a row (cell $CM_CW + $CM_PAD)"
(( C0 == 8 )) && pass "it starts at CHARMAP_CELLS_PER_ROW (8 cells a row)" || fail "starts at $C0 cells a row (want 8)"

# 1 wider
EX=$(inner_x "$CSIDE" "$CX" "$CW"); EY=$(( CY + 80 ))
dk_drag "$EX" "$EY" $(( EX + $(grow_dx "$CSIDE" 80) )) "$EY"; dk_park; dk_settle
colw charmap; cm; W1=$CW; C1=$CM_COLS
(( W1 > W0 + 20 && C1 > C0 )) && pass "dragged out: wider ($W0 -> $W1), more cells a row ($C0 -> $C1)" || fail "drag out: width $W0 -> $W1, cells $C0 -> $C1"
screenshot "charmap-dock-wide"

# 2 narrower
colw charmap; EX=$(inner_x "$CSIDE" "$CX" "$CW")
dk_drag "$EX" "$EY" $(( EX - $(grow_dx "$CSIDE" 120) )) "$EY"; dk_park; dk_settle
colw charmap; cm; W2=$CW; C2=$CM_COLS
(( W2 < W0 && C2 < C0 && C2 >= 4 )) && pass "dragged in: narrower ($W1 -> $W2), fewer cells a row ($C2)" || fail "drag in: width $W1 -> $W2, cells $C1 -> $C2"
(( X_MX == 0 )) && pass "... nothing scrolls sideways (the cells flow into the width)" || fail "scrolls sideways: max $X_MX"
screenshot "charmap-dock-narrow"

# 3 rearranged: under the layers
dk_move charmap below layers
dk_expect_stacked layers charmap
colw charmap; cm
(( CM_COLS >= 4 && CM_PW > 0 )) && pass "under the layers: $CM_COLS cells a row in their column (${CW}px)" || fail "under the layers: CMAPC [$CM_COLS $CM_CW $CM_PAD $CM_PW]"
screenshot "charmap-dock-under-layers"
assert_no_crash
assert_window_exists
info "=== Character map docked resize done ==="
