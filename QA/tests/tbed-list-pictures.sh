#!/bin/bash
# =============================================================================
# tbed-list-pictures.sh - every command in CUSTOMIZE TOOLBARS' list has a picture:
#   scrolled past more than 96 commands without one, the next still shows its letters
#   (the list had holes: the cache of letter tiles was full); the panel buttons show theirs;
#   every command of the list has a file in the theme, both sizes
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt WORKSPACES_DIR=QA/.tbed-ws TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/tbed-lib.sh"
info "=== CUSTOMIZE TOOLBARS: pictures in the list ==="
top() { read -r _ _ TOP ROWS _ <<< "$(grep '^TBC avtop ' "$DK_DUMP")"; }
# the first row's picture cell has something in it
has() { # words
    local x y w h n
    tb_click search; key ctrl+a; type_text "$1"; wait_for 0.5 "typed"; dk_settle
    read -r _ _ x y w h <<< "$(grep '^TBC av0 ' "$DK_DUMP")"
    # the row of the one match is below its category's heading
    snap_region $(( x + 2 )) $(( y + h )) $(( h - 2 )) $(( h * 3 / 2 )) "pic-${1// /-}"
    n=$(magick "$SNAP_RESULT" -format %k info:)
    (( n > 2 )) && pass "$1: a picture ($n colors)" || fail "$1: no picture ($n colors)"
}
tb_reset_ws; dk_begin
tb_open; tb_click tab4; tb_state; is_n=$TB_AVN; info "$is_n rows"
info "--- through the whole list ---"
tb_row av 5; LAST=-1; top
while (( TOP != LAST )); do LAST=$TOP; for i in 1 2 3 4; do scroll_down $CX $CY; done; dk_settle; top; done
(( TOP > 300 )) && pass "scrolled to row $TOP" || fail "only row $TOP"
screenshot "tbed-list-end"
info "--- commands that come late in the list ---"
tb_click tab5 # (the I/O bar: the PANELS bar has the panel commands on it already)
for w in "textmode help: keys" "3d panel (" "fill and stroke panel (" "live effects panel (" "inspect form"; do has "$w"; done
screenshot "tbed-list-find"
tb_click tab1; tb_click search; key ctrl+a; type_text "seasonal"; wait_for 0.5 "typed"; dk_settle; screenshot "tbed-list-toolbox"
info "--- the files ---"
python3 "$DRAW_ROOT/DEV/tools/command-icons.py" --todo > "$SCREENSHOTS_DIR/todo.txt" 2>&1 && pass "every command has a picture" || fail "without a picture: $(head -5 "$SCREENSHOTS_DIR/todo.txt" | tr '\n' ' ')"
tb_click tab4; tb_click search; key ctrl+a; type_text "show / hide"; wait_for 0.5 "typed"; dk_settle; screenshot "tbed-list-panels"
tb_reset_ws
assert_no_crash
assert_window_exists
