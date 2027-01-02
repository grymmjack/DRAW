#!/bin/bash
# =============================================================================
# textmode-aa-tools.sh - QA test: the drawing tools on a page of text with ANTI-ALIASING on (Rick 2027-01-02:
# "missing the line??", "it's drawing in pixels", "spray doesn't work it's just pixels")
# A cell has no soft edges: AA is off there by itself and comes back on a picture layer.
#   1. ATASCII: the strip has its two colors and follows HUE; no AA button
#   2. a line, an ellipse's outline: no gap; the spray makes cells
#   3. a polygon's sides are cells as they are placed; Esc takes them back
#   4. the eraser leaves the screen's color, no hole
#   5. GRADIENT ON keeps the tool: a filled rectangle gets the gradient, one undo step; along the drag
#   6. KIND to ANSI: its 16 colors on the strip; a line there
#   7. an empty ATASCII page to VT-52: its colors and page; the fill takes the whole page; a line's preview = its result
#   8. File > NEW ATASCII: two colors; the character grid's lines are even (PX 6:7)
# Dump: TMHG, TMHR row |cells (2 chars a cell: top, bottom), TMCR, TMAS colors mine color0 color1, VIEW (5 = tool)
# QA-TIMEOUT: 240
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_PANEL=TRUE TEXTMODE_CHAR_SNAP=TRUE ANTIALIAS=TRUE TEXTMODE_GRADIENT=SHAPE=LINEAR,REPEAT=CLAMP,REVERSE=FALSE,CURVE=NONE,RULE=NONE,EDGE=0,COLORS=FGBG,MEASURE=FALSE,MODE=FILL
# QA-LAUNCH: self
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/textmode-panel-lib.sh"
info "=== TEXTMODE: the tools with ANTI-ALIASING on ==="
is() { [[ "$1" == $2 ]] && pass "$3: ${1:-none}" || { fail "$3: '$1', wanted '$2'"; screenshot "textmode-aa-fail"; }; }
line_of() { grep -m1 "^$1 " "$DK_DUMP" | tr -d '\r'; }
tool() { line_of VIEW | cut -d' ' -f5; }
strip() { line_of TMAS | cut -d' ' -f2-; }
hist() { line_of HIST | cut -d' ' -f2; }
geo() {
    read -r _ _ HG_COLS HG_ROWS HG_CW HG_CH HG_X0 HG_Y0 _ <<< "$(line_of TMHG)"
    read -r _ CAN_W CAN_H _ <<< "$(line_of CANVAS)"; read -r _ CV_X CV_Y CV_W CV_H _ <<< "$(line_of CANVR)"
}
hxy() { # X Y (a half) -> MX MY on screen
    local cx=$(( HG_X0 + $1 * HG_CW + HG_CW / 2 )) cy=$(( HG_Y0 + $2 * HG_CH / 2 + HG_CH / 4 ))
    MX=$(( CV_X + (cx * CV_W + CV_W / 2) / CAN_W )); MY=$(( CV_Y + (cy * CV_H + CV_H / 2) / CAN_H ))
}
go() { dk_park; dk_settle; }
k() { key "$1"; wait_for 0.5 "key $1"; go; }
dr() { local ax ay; hxy "$1" "$2"; ax=$MX; ay=$MY; hxy "$3" "$4"; drag "$ax" "$ay" "$MX" "$MY"; wait_for 0.6 "drawn"; go; }
cells() { grep '^TMHR ' "$DK_DUMP" | sed 's/.*|//' | tr -d '\r'; }
count() { cells | tr -cd "$1" | wc -c; }
# COLUMN1 COLUMN2 COLOR: the columns without that color in either half
gaps() { cells | awk -v a="$1" -v b="$2" -v k="$3" '{ for (x = a; x <= b; x++) if (index(substr($0, x * 2 + 1, 2), k)) hit[x] = 1 } END { for (x = a; x <= b; x++) if (!hit[x]) n++; print n + 0 }'; }

DRAW_EXTRA_ARGS="--textmode atascii"; draw_launch 15; DRAW_EXTRA_ARGS=""; wait_for 1.5 "launched"; assert_no_crash
k Escape; k b; geo
is "$(strip)" "2 1 134EA0 79B4FF" "the palette strip: the page's two colors"
txp_num AHUE 3; is "$(strip | cut -d' ' -f1-2)" "2 1" "HUE 3: still its two"; [[ "$(strip)" != *134EA0* ]] && pass "... the new ones" || fail "the strip kept the old colors: $(strip)"
txp_num AHUE 9; is "$(strip)" "2 1 134EA0 79B4FF" "HUE 9"
txp_click ASCR0; is "$(txp_val ASCR) $(txp_val ALET)" "0 5" "a block of SCREEN clicked: 0"; txp_click ALET7; is "$(txp_val AHUE) $(txp_val ALET)" "9 7" "one of LETTERS: 7"
txp_click AHUE0; is "$(txp_val AHUE)" 0 "one of HUE: gray"; screenshot "textmode-aa-blocks"; txp_click STDPAL; is "$(strip)" "2 1 134EA0 79B4FF" "STANDARD COLORS"
is "$(count .)" 0 "the page has no holes"; screenshot "textmode-aa-bar"

info "--- line, ellipse, spray ---"
k l; dr 2 4 20 11; is "$(gaps 2 20 1)" 0 "a line: columns without a cell"; screenshot "textmode-aa-line"
k ctrl+z; is "$(count 1)" 0 "one undo step"
k c; dr 22 4 36 20; is "$(gaps 22 36 1)" 0 "an ellipse's outline: columns without a cell"; N=$(count 1); (( N >= 36 )) && pass "... $N halves" || fail "only $N halves of the outline"
k ctrl+z
k k; dr 5 20 15 20; N=$(count 1); (( N > 1 )) && pass "the spray: $N halves" || fail "the spray made $N halves"; screenshot "textmode-aa-spray"
k ctrl+z; is "$(count 1)" 0 "one undo step"

info "--- polygon ---"
k p; for p in "4 6" "30 6" "30 24"; do hxy $p; click "$MX" "$MY"; wait_for 0.4 "a point"; done; go; geo
is "$(gaps 4 30 1)" 0 "two sides placed: columns without a cell"; screenshot "textmode-aa-polygon"
k Escape; is "$(count 1)" 0 "Esc takes them back"

info "--- the eraser ---"
k shift+r; dr 6 6 25 25; A=$(count 1); is "$A" 400 "a filled rectangle"
k e; dr 10 15 20 15; B=$(count 1); (( B < A )) && pass "erased: $((A - B)) halves" || fail "nothing erased"
is "$(count .)" 0 "no hole: the screen's color"; screenshot "textmode-aa-erased"
k ctrl+z; is "$(count 1)" "$A" "undone"; k ctrl+z; is "$(count 1)" 0 "a clean page"

info "--- the selection ---"
k m; dr 10 10 15 15; k b; dr 5 12 25 12; is "$(cells | sed -n 7p | cut -c11-54 | tr -d 0 | wc -c)" 7 "a stroke through a marquee of cells 10-15: only its six"
k ctrl+z; k ctrl+d; is "$(count 1)" 0 "clean again"

info "--- GRADIENT ON ---"
k shift+r; T=$(tool); txp_click GRAD; is "$(tool)" "$T" "GRADIENT ON keeps the tool"
H=$(hist); dr 4 8 33 27; screenshot "textmode-aa-gradient"
kinds() { row "$1" | cut -c$(( $2 * 4 + 1 ))-$(( ($3 + 1) * 4 )) | fold -w4 | sort -u | wc -l; }
N=$(kinds 6 4 33); (( N > 3 )) && pass "the rectangle has the gradient: $N steps in a row" || fail "no gradient: $N kinds of cells in row 6: $(row 6)"
is "$(row 5)" "$(row 12)" "every row alike"; is "$(kinds 2 0 39)" 1 "nothing above it"; is "$(kinds 6 0 3)" 1 "nothing left of it"
is "$(( $(hist) - H ))" 1 "one undo step"; k ctrl+z; is "$(kinds 6 0 39)" 1 "undone"
dr 16 2 22 40; is "$(kinds 6 16 22)" 1 "dragged down: a row is one step"; [[ "$(cellv 18 2)" != "$(cellv 18 19)" ]] && pass "... and the steps run down" || fail "no steps down: $(cellv 18 2)"; screenshot "textmode-aa-gradient-down"
k ctrl+z; txp_click GRAD; dr 4 8 33 27; is "$(kinds 6 4 33)" 1 "GRADIENT off: one color again"; k ctrl+z

info "--- ANSI ---"
key t; wait_for 0.5 "text tool"; hxy 1 1; click "$MX" "$MY"; wait_for 0.5 "editing"; go
txp_pick KIND 1; is "$(strip | cut -d' ' -f1)" 16 "KIND ANSI: 16 colors on the strip"; k Escape; txp_click PAL14; k l; geo
dr 2 4 20 11; is "$(gaps 2 20 E)" 0 "a line on it: columns without a cell"
k ctrl+z

info "--- an empty ATASCII page to VT-52, the fill ---"
draw_quit; draw_settle; DRAW_EXTRA_ARGS="--textmode atascii"; draw_launch 15; DRAW_EXTRA_ARGS=""; wait_for 1.5 "launched"; go
txp_pick KIND 4; geo; is "$(strip | cut -d' ' -f1)" 16 "KIND VT-52: the ST's 16 colors"; is "$HG_COLS $HG_ROWS" "40 25" "its page"; is "$(cells | sort -u | wc -l)" 1 "every row alike"; C="$(cells | head -1 | cut -c1-2)"
k Escape; k f; txp_click PAL2; hxy 20 20; click "$MX" "$MY"; wait_for 0.6 "filled"; go; screenshot "textmode-vt52-fill"
is "$(cells | sort -u | wc -l)" 1 "one click fills the whole page"; [[ "$(cells | head -1 | cut -c1-2)" == 22 ]] && pass "with the color" || fail "not filled: $(cells | head -1 | cut -c1-2), was $C"
k ctrl+z; is "$(cells | head -1 | cut -c1-2)" "$C" "one undo step"
k l; hxy 30 6; mouse_down "$MX" "$MY"; sleep 0.2; for p in "24 14" "18 22" "10 30"; do hxy $p; hover "$MX" "$MY"; sleep 0.15; done; sleep 0.5
hxy 12 4; RX=$MX; RY=$MY; hxy 31 24; RW=$((MX - RX)); RH=$((MY - RY)); snap_region "$RX" "$RY" "$RW" "$RH" "vt-held"; HELD=$SNAP_RESULT
mouse_up; wait_for 0.6 "landed"; go; snap_region "$RX" "$RY" "$RW" "$RH" "vt-landed"; assert_regions_same "$HELD" "$SNAP_RESULT" "a line while dragging is what it lands as (but a pixel of the screen at a row's edge)" 600
k ctrl+z
assert_no_crash; draw_quit; draw_settle

info "--- File > NEW: ATARI ATASCII ---"
DRAW_EXTRA_ARGS="--new ATASCII"; draw_launch 15; DRAW_EXTRA_ARGS=""; wait_for 1.5 "launched"; assert_no_crash; go
is "$(strip)" "2 1 134EA0 79B4FF" "the preset's palette: its two colors, not the machine's 256"
info "--- the character grid's lines: all one thickness, evenly apart (Rick 2027-01-02: \"why is the character grid funky looking\") ---"
[[ "$(line_of CHARGRID | cut -d' ' -f4)" == 1 ]] || txp_click CHARGRID
runs() { # WxH+X+Y SCALE-TO: "length length ..." of the light lines | of the gaps
    timeout 20 magick "$SNAP_RESULT" -alpha off +repage -crop "$1" +repage -depth 8 txt:- | awk 'NR > 1 { c = $3; if (NR == 2) bg = c; if (c == last) n++; else { if (last != "") { k++; if (k > 1) { if (last == bg) gap[n]++; else thick[n]++ } } n = 1; last = c } } END { for (i in thick) t = t " " i; for (i in gap) { if (lo == "" || i + 0 < lo) lo = i + 0; if (i + 0 > hi) hi = i + 0 } print split(t, a, " "), hi - lo, k }'; }
# (the picture is the screen: a viewport pixel is two of it)
geo; for z in "" ctrl+0; do
    [[ -n "$z" ]] && { k "$z"; geo; }
    snap_region "$CV_X" "$CV_Y" "$CV_W" "$CV_H" "grid-lines"; read -r W H <<< "$(identify -format '%w %h' "$SNAP_RESULT")"
    read -r N D K <<< "$(runs "1x$((H - 8))+$((W / HG_COLS * 7 / 2))+4")"; (( N == 1 && D <= 2 && K > 30 )) && pass "level lines: one thickness, gaps within a pixel ($K)" || fail "level lines: $N thicknesses, gaps differ by $D ($K)"
    read -r N D K <<< "$(runs "$((W - 8))x1+4+$((H / HG_ROWS * 7 / 2))")"; (( N == 1 && D <= 2 && K > 50 )) && pass "upright lines: one thickness, gaps within a pixel ($K)" || fail "upright lines: $N thicknesses, gaps differ by $D ($K)"
done; screenshot "textmode-grid-even"
assert_no_crash
