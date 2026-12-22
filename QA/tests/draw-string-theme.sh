#!/bin/bash
# =============================================================================
# draw-string-theme.sh — QA test: the DRAW STRING panel's colours come from the
# theme, and Theme Edit can find them (Rick 2026-12-22).
#   STRED_HANDLE    the outlined stroke's end point on the canvas (was white)
#   STRED_SELECT    selected text in the editor (was PANEL_FIELD_SEL_BG)
#   STRED_HOVER     the command under the pointer in the editor (was PANEL_LIST_HOVER_BG)
#   STRED_LABEL_BG / _FG  LABELS on the canvas (were black / white)
# A copy of DEFAULT with those keys set to plain colours is opened in Theme Edit
# (--theme-edit --theme-name, the inspector shown at the end by Ctrl+Alt+`), and
# a pixel of each part is read. The inspector's
# tree (TEN lines) lists CODE EDITOR, REFERENCE CARD, HELP LINE and the canvas
# parts DRAW STRING STROKES / LABELS (GUI/DRAW-STR-PANEL DSP_theme_seen).
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE DOCK_DUMP=QA/.dock-dump.txt DRAW_STRING_PANEL=TRUE
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself, on its own theme)
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== DRAW STRING colours in the theme ==="
D="$DRAW_ROOT/QA/.dock-dump.txt"
TH="QADSTR$$"
TD="$DRAW_ROOT/ASSETS/THEMES/$TH"
TE_STATE="$DRAW_ROOT/QA/DRAW.qa.cfg.theme-edit"
cleanup_theme() { rm -rf "$TD"; rm -f "$TE_STATE"; }
cleanup_theme
cp -r "$DRAW_ROOT/ASSETS/THEMES/DEFAULT" "$TD"
setk() { sed -i "s/^$1 *=.*/$1 = $2/" "$TD/THEME.CFG"; grep -q "^$1 = $2" "$TD/THEME.CFG" || fail "theme key $1 not set"; }
setk STRED_HANDLE   0,255,0,255
setk STRED_SELECT   0,0,255,255
setk STRED_HOVER    255,0,0,255
setk STRED_LABEL_BG 0,128,255,255
setk STRED_LABEL_FG 255,255,0,255

DRAW_EXTRA_ARGS="--theme-edit --theme-name $TH" # (the inspector hidden until the end: shown, it takes the typing)
draw_launch 15
DRAW_EXTRA_ARGS=""

dl() { grep -m1 "^$1 " "$D" | cut -d' ' -f2-; }
st() { { hover 300 250; wait_for 0.15 "render"; hover 305 252; wait_for 0.15 "render"; } >&2; }
ds_cmd() {
    local try ok=0
    for try in 1 2 3; do
        park_mouse; key question; wait_for 1.0 "Command palette"
        grep -q '^POPUP cmdpalette' "$D" 2>/dev/null && { ok=1; break; }
        st; grep -q '^POPUP cmdpalette' "$D" 2>/dev/null && { ok=1; break; }
    done
    (( ok )) || { info "no palette for '$1'"; return 1; }
    type_text "$1"; wait_for "$(awk -v n=${#1} 'BEGIN{printf "%.1f", 0.6 + n * 0.08}')" "Filtered"
    key Return; wait_for 1.0 "$1"
}
cv() { awk -v cx="$1" -v cy="$2" -v X="$CX" -v Y="$CY" -v z="$ZM" 'BEGIN { printf "%d %d", X + (cx + 0.5) * z / 100, Y + (cy + 0.5) * z / 100 }'; }
# the colour of one viewport pixel as R,G,B
pix() {
    snap_region "$1" "$2" 1 1 "px-$3" >&2
    magick "$SNAP_RESULT" -format '%[fx:int(255*p{0,0}.r+.5)],%[fx:int(255*p{0,0}.g+.5)],%[fx:int(255*p{0,0}.b+.5)]' info: 2>/dev/null
}

# -- the string, a stroke picked --
ds_cmd "new draw string layer"; st
read -r EX EY EW EH <<< "$(dl DSPE)"
click $(( EX + EW - 20 )) $(( EY + EH - 6 )); wait_for 0.3 "focus"
key ctrl+a; wait_for 0.2 "select all"
SRC='R40 D30'
type_text "$SRC"; wait_for 0.8 "typing"; key Escape; wait_for 1.8 "the burst ends"; st
[[ "$(dl DSPT)" == "$SRC" ]] && pass "typed '$SRC'" || fail "DSPT '$(dl DSPT)'"
XY=$(grep '^CLAY ' "$D" | grep -o '(DRAW@[-0-9.]*,[-0-9.]*' | head -1 | sed 's/(DRAW@//')
X0=${XY%,*}; Y0=${XY#*,}; X0=${X0%.*}; Y0=${Y0%.*}
read -r CX CY _ _ <<< "$(dl CANVR)"; read -r ZM _ <<< "$(dl VIEW)"
key b; wait_for 0.3 "brush"; st
read -r SX SY <<< "$(cv $(( X0 + 40 )) $(( Y0 + 15 )))"
click "$SX" "$SY"; wait_for 0.4 "pick"; park_mouse; wait_for 0.3 "render"; st
read -r OA OB PK _ <<< "$(dl DSPO)"
[[ "$PK" == 2 ]] && pass "D30's stroke picked (outlined $OA-$OB)" || fail "pick: DSPO '$(dl DSPO)'"

# -- STRED_HANDLE: the end point of D30 --
read -r HX HY <<< "$(cv $(( X0 + 40 )) $(( Y0 + 30 )))"
P=$(pix "$HX" "$HY" handle)
[[ "$P" == "0,255,0" ]] && pass "the stroke's end point is STRED_HANDLE (green)" || fail "end point pixel '$P' at $HX,$HY, not 0,255,0"

# -- STRED_SELECT: D30 is selected in the editor (chars 4-6) --
read -r EX EY EW EH <<< "$(dl DSPE)"
P=$(pix $(( EX + 3 + 4 * 8 )) $(( EY + 2 )) select)
[[ "$P" == "0,0,255" ]] && pass "the selection behind D30 is STRED_SELECT (blue)" || fail "selection pixel '$P', not 0,0,255"

# -- STRED_HOVER: the pointer on R40 --
hover $(( EX + 3 + 8 + 4 )) $(( EY + 3 + 4 )); wait_for 0.4 "hover"
P=$(pix $(( EX + 3 )) $(( EY + 2 )) hover)
[[ "$P" == "255,0,0" ]] && pass "the command under the pointer is STRED_HOVER (red)" || fail "hover pixel '$P', not 255,0,0"
park_mouse; wait_for 0.3 "render"

# -- STRED_LABEL_BG: LABELS on --
ds_cmd "draw string labels"; st
read -r LON LN _T LX LY LW LH <<< "$(dl DSPN)"
if [[ "$LON" == 1 && -n "$LH" ]]; then
    P=$(pix $(( LX + 1 )) $(( LY + LH - 2 )) label)
    [[ "$P" == "0,128,255" ]] && pass "a label's box is STRED_LABEL_BG" || fail "label pixel '$P' at $((LX+1)),$((LY+LH-2)), not 0,128,255"
else
    fail "no labels: DSPN '$(dl DSPN)'"
fi

# -- Theme Edit: the parts are in the tree --
# (LABELS off again and the stroke picked: the outline shows. Ctrl+Alt+` shows the inspector)
ds_cmd "draw string labels"; st
click "$SX" "$SY"; wait_for 0.4 "pick"; park_mouse; wait_for 0.3 "render"; st
raw_seq keydown ctrl keydown alt keydown grave; sleep 0.15; raw_seq keyup grave keyup alt keyup ctrl
wait_for 0.6 "inspector"; park_mouse; wait_for 0.4 "render"
ds_cmd "draw string labels"; st
for N in "CODE EDITOR" "REFERENCE CARD" "HELP LINE" "DRAW STRING STROKES" "DRAW STRING LABELS"; do
    grep -q "^TEN .* $N\$" "$D" && pass "Theme Edit lists $N" || fail "no '$N' among the inspector's nodes ($(grep -c '^TEN' "$D") TEN lines)"
done
for K in STRED_HANDLE STRED_HOVER STRED_SELECT STRED_LABEL_BG STRED_LABEL_FG; do
    grep -q "^$K " "$DRAW_ROOT/ASSETS/THEMES/DEFAULT/THEME.CFG" && grep -q "^$K " "$DRAW_ROOT/ASSETS/THEMES/DARK/THEME.CFG" \
        && pass "$K is in the DEFAULT and DARK themes" || fail "$K missing from a shipped theme"
done

assert_no_crash
cleanup_theme
info "=== DRAW STRING theme colours PASSED ==="
