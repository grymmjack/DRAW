#!/bin/bash
# =============================================================================
# inspector.sh - QA test: the INSPECTOR panel (GUI/INSPECTOR, GUI/INSPECT-VIEWS), part 1: it follows
#   the current layer; pixels, TEXTMODE (CELLS, ANSI CODES, a cell pressed), VECTOR (SVG, CSS STYLE,
#   ONLY SELECTED), a shader layer (GLSL, DOCUMENTATION), live effects (their source, folding)
# Dump: INSPL row a b = the lit characters of a row
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt VIEWPORT_ZOOM=1 CODE_VIEW_PANEL=TRUE TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# QA-LAUNCH: self
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
source "$DRAW_ROOT/QA/inspector-lib.sh"
info "=== INSPECTOR, part 1 ==="
is() { [[ "$1" == $2 ]] && pass "$3: ${1:0:90}" || { fail "$3: '$1', wanted '$2'"; screenshot "inspector-fail"; }; }
go() { DRAW_EXTRA_ARGS="$*"; draw_launch 15; DRAW_EXTRA_ARGS=""; wait_for 1.5 "launched"; assert_no_crash; key ctrl+0; wait_for 0.6 "fit"; dk_begin; dk_park; dk_settle; }
again() { draw_quit; draw_settle; rm -f "$VX_DUMP"; go "$@"; }
c() { click $(vx_xy $1 $2); wait_for 0.6 "clicked"; dk_park; dk_settle; }

info "--- pixels, an effect on them ---"
magick -size 64x48 xc:none -fill '#C86432' -draw 'rectangle 20,10 39,29' "$VX/in.png"
go "$VX/in.png" --effect INVERT --effect STROKE; screenshot "inspector-effects"
is "$(insp_kind)" PIXELS "the kind"; is "$(insp_tabs)" "LIVE EFFECTS|HISTORY" "its tabs"; is "$(insp_on)" "LIVE EFFECTS" "the first one shows"
is "$(insp_fact EFFECT)" STROKE "the picked effect"; is "$(insp_fact MIX)" "100%" "its MIX"; is "$(insp_btns)" "COPY|OPEN EFFECT|EDIT|DOCUMENTATION|SETTINGS" "buttons"
is "$(insp_rows | head -1)" "// 1 INVERT - ON, MIX 100%, NORMAL*" "the first effect's row"
insp_row '^// 1 INVERT'; is "$(insp_fact EFFECT)" INVERT "a click on its row picks it"
dk_clip_put x; insp_btn COPY; T="$(dk_clip_get)"; is "$T" '*void main()*gl_FragColor*' "COPY has the GLSL, folded functions too"
insp_btn DOCUMENTATION; screenshot "inspector-documentation"; key Escape; wait_for 0.5 "closed"; dk_settle
insp_tab HISTORY; is "$(insp_btns)" "COPY|CLEAR|SHOW ALL|EXACT: O*|SAVE .BAS|SETTINGS" "HISTORY: the panel as it was"
is "$(insp_fact SIZE)" "64 X 48" "SIZE"; is "$(insp_fact COLORS)" "[0-9]*" "COLORS"; screenshot "inspector-history"
vx_cmd "New Layer"; dk_settle; is "$(insp_tabs)" HISTORY "a new layer: only its history"

info "--- TEXTMODE ---"
printf '\x1b[1;33mAB\x1b[0;44mC\x1b[0m\r\n\r\n\x1b[31mxyz\x1b[0m' > "$VX/in.ans"
again "$VX/in.ans"; is "$(insp_kind)" TEXTMODE* "the kind"; is "$(insp_tabs)" "CELLS|ANSI CODES|HISTORY" "its tabs"
is "$(insp_rows | head -1)" "*0*AE0*BE0*C71*" "a cell: character, color, background"; is "$(insp_btns)" "COPY|EXPORT|SETTINGS" "buttons"; is "$(insp_fact KIND)" ANSI "KIND"; is "$(insp_fact USED)" "6 OF *" "USED"; screenshot "inspector-cells"
read -r _ _ _ _ CW CH X0 Y0 _ <<< "$(grep -m1 '^TMHG ' "$DK_DUMP")"; [[ -n "$CH" ]] || { CW=8 CH=16 X0=0 Y0=0; }
key t; wait_for 0.5 "text tool"; c $(( X0 + CW + CW / 2 )) $(( Y0 + CH / 2 )); is "$(insp_fact CELL)" "1, 0" "a press on a cell"; is "$(insp_fact CHARACTER)" "66*" "its character"
insp_tab "ANSI CODES"; is "$(insp_rows | head -1)" "^[*mAB^[*mC*" "the file's codes"; screenshot "inspector-codes"

lit_at() { awk '$1 == "INSPL" { print $3, $4; exit }' "$DK_DUMP"; }
R="$(lit_at)"; key alt+b; wait_for 0.3 "a block starts"; key shift+Right; wait_for 0.4 "B and C"; dk_park; dk_settle; is "$(insp_fact BLOCK)" "2 X 1 AT 1, 0" "a block of two cells"
L="$(lit_at)"; [[ -n "$L" && "$L" != "$R" ]] && pass "its codes are lit: characters $L (one cell: $R)" || fail "lit: '$L', one cell '$R'"; screenshot "inspector-block"; key Escape; wait_for 0.3 "deselect"

info "--- VECTOR ---"
cat > "$VX/in.svg" <<'SVG'
<svg xmlns="http://www.w3.org/2000/svg" width="120" height="80" viewBox="0 0 120 80">
<rect id="bar" x="10" y="10" width="40" height="20" fill="#aa0000"/>
<ellipse id="egg" cx="80" cy="50" rx="20" ry="15" fill="#00aa00" stroke="#0000aa" stroke-width="2"/>
</svg>
SVG
again "$VX/in.svg"; is "$(insp_kind)" VECTOR* "the kind"; is "$(insp_tabs)" "SVG|CSS STYLE|HISTORY" "its tabs"; is "$(insp_rows | head -1)" "<svg *" "the SVG"
is "$(insp_fact OBJECTS)" 2 "OBJECTS"; insp_row 'bar'; is "$(insp_fact NAME)" bar "a click on a row selects"; is "$(insp_fact FILL)" "#AA0000" "FILL"; is "$(insp_fact SIZE)" "40 X 20" "SIZE"
insp_btn "ONLY SELECTED: OFF"; is "$(insp_rows | wc -l)" 1 "ONLY SELECTED: one row"; screenshot "inspector-svg-selected"; insp_btn "ONLY SELECTED: ON"
insp_tab "CSS STYLE"; is "$(insp_rows | grep egg)" "#o[0-9]* { fill: #00aa00; *stroke: #0000aa;*}  /\* egg \*/" "a CSS rule"; screenshot "inspector-css"

info "--- a shader layer ---"
again --new vga --shader PLASMA; is "$(insp_kind)" SHADER* "the kind"; is "$(insp_tabs)" "GLSL|HISTORY" "its tabs"; is "$(insp_fact SHADER)" PLASMA "SHADER"
is "$(insp_rows)" "*void main()*" "its source"; is "$(insp_btns)" "COPY|EDIT|DOCUMENTATION|SETTINGS" "buttons"; screenshot "inspector-shader"
assert_no_crash; vx_done
