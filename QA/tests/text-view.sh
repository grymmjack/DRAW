#!/bin/bash
# =============================================================================
# text-view.sh - the text window (GUI/TEXT-VIEW: compile logs, the shader documentation):
# its form (path, COPY, FIND, PREV / NEXT, OK), scrolling, FIND lights and goes round,
# COPY, resize by the corner, closing. Dump: <dump>.textview
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/inspector-lib.sh"
info "=== the text window ==="
TVF="$DRAW_ROOT/QA/.dock-dump.txt.textview"; rm -f "$TVF"
tv() { TV="$(tr -d '\r' < "$TVF" 2>/dev/null)"; read -r _ T_ON T_N T_LONG T_TOP T_LFT T_ROWS T_COLS T_W T_H T_HIT T_HITS <<< "$(head -1 <<< "$TV")"; }
tv_box() { tv; BX=""; read -r _ _ BX BY BW BH <<< "$(grep -m1 "^TXVC $1 " <<< "$TV")"; [[ -n "$BX" ]] || fail "no $1 in the window"; }
tv_click() { tv_box "$1"; click $(( BX + BW / 2 )) $(( BY + BH / 2 )); wait_for 0.3 "$1"; tv; }
is() { [[ "$1" == "$2" ]] && pass "$3 ($1)" || fail "$3: $1, want $2"; }
tv_open() { insp_btn DOCUMENTATION; wait_for 0.6 "the text window"; tv; [[ "$T_ON" == 1 ]] && pass "it opens: $T_N lines" || fail "no text window"; }
dk_begin
key question; wait_for 0.8 "palette"; type_text "new shader layer"; wait_for 0.5 "typed"; key Return; wait_for 1.0 "a shader layer"; dk_settle
key question; wait_for 0.8 "palette"; type_text "inspector"; wait_for 0.5 "typed"; key Return; wait_for 1.0 "the inspector"; dk_settle
[[ "$(insp_btns)" == *DOCUMENTATION* ]] || { key question; wait_for 0.8 "palette"; type_text "inspector"; wait_for 0.5 "typed"; key Return; wait_for 1.0 "the inspector"; dk_settle; }
tv_open; is "$T_TOP" 0 "at the top"; screenshot "text-view"
DOC="$DRAW_ROOT/ASSETS/SHADERS/README.md"
key Next; wait_for 0.3 "PgDn"; tv; is "$T_TOP" $(( T_ROWS - 1 )) "PgDn"
key Home; wait_for 0.3 "Home"; tv_box BOX; scroll_down $(( BX + 40 )) $(( BY + 40 )); wait_for 0.3 "wheel"; tv; is "$T_TOP" 3 "the wheel: three lines"; key Home; wait_for 0.3 "Home"

key ctrl+f; wait_for 0.3 "FIND"; type_text "uniform"; wait_for 0.4 "typed"; tv
WANT=$(grep -oi uniform "$DOC" | wc -l); is "$T_HITS" "$WANT" "FIND: as often as the file has it"; is "$T_HIT" 1 "the first one"; screenshot "text-view-find"
key Return; wait_for 0.3 "Enter"; tv; is "$T_HIT" 2 "Enter in the box: the next one"; is "$T_ON" 1 "and it stays open"
tv_click PREV; tv_click PREV; is "$T_HIT" "$WANT" "PREV twice: round to the last"
key F3; wait_for 0.3 "F3"; tv; is "$T_HIT" 1 "F3: round to the first"
tv_click FIND; key ctrl+a; type_text "zzqq"; wait_for 0.4 "typed"; tv; is "$T_HITS" 0 "a word that is not there"

tv_box BOX; W0=$T_W; H0=$T_H; tv_box OK; X=$(( BX + BW + 7 )); Y=$(( BY + BH + 7 ))
drag $X $Y $(( X - 60 )) $(( Y - 40 )); wait_for 0.4 "resized"; tv
(( T_W < W0 && T_H < H0 )) && pass "the corner makes it smaller ($W0 x $H0 -> $T_W x $T_H)" || fail "not resized: $T_W x $T_H"
tv_box OK; (( BX > 0 && BW > 10 )) && pass "the buttons follow"; screenshot "text-view-small"
tv_click COPY; type -t clip_get >/dev/null && { [[ "$(clip_get | head -1)" == "$(head -1 "$DOC")" ]] && pass "COPY" || fail "COPY: $(clip_get | head -1)"; }
tv_click OK; is "$T_ON" 0 "OK closes it"
tv_open; key Escape; wait_for 0.4 "Esc"; tv; is "$T_ON" 0 "Esc closes it"
tv_open; key Return; wait_for 0.4 "Enter"; tv; is "$T_ON" 0 "Enter closes it"
assert_no_crash
assert_window_exists
