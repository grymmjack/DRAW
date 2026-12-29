#!/bin/bash
# =============================================================================
# teletext-layer.sh - QA test: a teletext layer (TOOLS/TELETEXT-LAYER): the drawing tools paint sixels,
#   the pencil one at a time, text goes on the character grid, each one undo step; codes by hand;
#   other sizes of document do not get one
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt VIEWPORT_ZOOM=1 LAYER_PROPS_PANEL=TRUE
# QA-LAUNCH: self
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
info "=== Teletext layers ==="
is() { [[ "$1" == $2 ]] && pass "$3: ${1:-none}" || { fail "$3: '$1', wanted '$2'"; screenshot "teletext-fail"; }; }
art() { sed -n "s/^TTXA $1 //p" "$VX_DUMP" | head -1; }     # row N's picture
codes() { sed -n "s/^TTXC $1 //p" "$VX_DUMP" | head -1; }
st() { grep -m1 '^TTX ' "$VX_DUMP" | cut -d' ' -f$1; }      # 3 clashes 4 by hand 6 flashes 7 typing
v() { sed -n "s/^LPPV $1=//p" "$VX_DUMP" | head -1; }
d() { local a b; read -r a b <<< "$(vx_xy $1 $2)"; drag $a $b $(vx_xy $3 $4); wait_for 0.6 "dragged"; vx_settle; }
cl() { click $(vx_xy $1 $2); wait_for 0.6 "clicked"; vx_settle; }
press() { local x y w h; read -r _ _ x y w h <<< "$(grep -m1 "^LPPB $1 " "$VX_DUMP")"; [[ -n "$h" ]] || { fail "no box for $1"; return; }; click $(( x + w / 2 )) $(( y + h / 2 )); wait_for 0.5 "$1"; vx_settle; }
k() { park_mouse; key "$1"; wait_for 0.6 "$1"; vx_settle; }
dots='........................................'
DRAW_EXTRA_ARGS="--teletext new"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "launched"; assert_no_crash; key ctrl+0; wait_for 0.6 "fit"; vx_settle
is "$(st 3)" 0 "a page, nothing clashes"; is "$(art 0)" "$dots" "empty"; is "$(v MODE)" PICTURE "its panel"
screenshot "teletext-empty"
info "--- painting ---"
k f; k b
park_mouse; vx_cmd "Rectangle Filled"; vx_settle
d 30 25 130 90; is "$(art 1)" '..#########*' "a bar is sixels"; is "$(art 6)" "$dots" "and ends where it ended"
screenshot "teletext-bar"; k ctrl+z; is "$(art 1)" "$dots" "Ctrl+Z: gone"; k ctrl+y; is "$(art 1)" '..#########*' "Ctrl+Y: there"
vx_cmd "Sixel Pencil"; vx_settle; d 243 203 297 203; is "$(art 10)" '....................#####...............' "the pencil: a row of sixels"
is "$(codes 10)" '*17????????*' "a white-sixels code went in before them"; screenshot "teletext-pencil"
k ctrl+z; is "$(art 10)" "$dots" "one step"
info "--- text ---"
k t; cl 126 306; is "$(st 7)" 1 "a click with the Text tool: typing"
type_text "Hello"; wait_for 0.5 "typed"; vx_settle; is "$(art 15)" '..........Hello.........................' "text in cells"; screenshot "teletext-text"
key Escape; wait_for 0.5 "Escape"; vx_settle; is "$(st 7)" 0 "Escape ends it"; is "$(codes 15)" '*48656C6C6F*' "its letters in the codes"
k ctrl+z; is "$(art 15)" "$dots" "one step for the word"
info "--- big letters ---"
press BIG; is "$(v BIG)" 1 "BIG LETTERS"; k t; cl 126 306; type_text "ab"; wait_for 0.5 "typed"; vx_settle
is "$(art 15)" '..........#######*' "two letters of sixels"; is "$(art 17)" '..........#######*' "three rows high"; is "$(art 18)" "$dots" "and no more"; screenshot "teletext-big"
key BackSpace; wait_for 0.4 "Backspace"; vx_settle; is "$(art 16)" '..........####..........................' "Backspace: the b is gone"
key Escape; wait_for 0.5 "Escape"; vx_settle; k ctrl+z; is "$(art 16)" "$dots" "one step"; press BIG; is "$(v BIG)" 0 "off again"
info "--- by hand ---"
press MODE; read -r _ _ X Y W H <<< "$(grep -m1 '^LPPB MODE ' "$VX_DUMP")"; click $((X + W / 2)) $((Y + H + 6 + H / 2 + H / 2)); wait_for 0.6 "CODES"; vx_settle
is "$(v MODE)" CODES "EDIT: CODES"; is "$(st 4)" 1 "the codes are by hand"
vx_cmd "Place Code Tool"; vx_settle; cl 6 410; is "$(codes 20)" '11*' "red sixels in a cell"; cl 6 410; is "$(codes 20)" '20*' "again: gone"
vx_cmd "Teletext: Show Codes"; cl 6 410; is "$(v SHOW)" -1 "SHOW CODES"; screenshot "teletext-codes"
assert_no_crash
info "--- another size ---"
vx_run small "${VX_NEW[@]}" --teletext new --export "$VX/s.png"
[[ "$(vx_rc small)" != 0 ]] && pass "64 x 48: $(vx_said small)" || fail "a teletext layer in a 64 x 48 document"
vx_done
