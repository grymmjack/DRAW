#!/bin/bash
# =============================================================================
# vector-svg.sh - QA test: SVG in and out of vector layers (TOOLS/VECTOR-SVG)
#   1. command line: an .svg opened as a document its size, exported again plain / with DRAW's
#      data, two layers kept through that; a document without a vector layer: an error
#   2. COPY AS SVG: a snippet its own size; pasted text: <svg>, a bare <path>, on a pixel layer
#      a new vector layer
#   3. EDIT SVG SOURCE: the file in the editor at the object's line; saved = the layer changes
#      (one Ctrl+Z), a mistake is told and changes nothing, a change in DRAW is in the file
#   4. the SOURCE CODE panel: the layer's SVG, the selected object's row lit, a click selects
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE CODE_VIEW_PANEL=TRUE DRAW_STRING_PANEL=FALSE DOCK_DUMP=QA/.dock-dump.txt
# QA-LAUNCH: self
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
vn_helpers
info "=== vector layers: SVG files, clipboard, source ==="
is() { [[ "$1" == $2 ]] && pass "$3: ${1:-none}" || { fail "$3: '$1', wanted '$2'"; screenshot "vector-svg-fail"; }; }
has() { grep -q -- "$2" "$1" && pass "$3" || fail "$3: no $2 in $(basename "$1")"; }
hasnt() { grep -q -- "$2" "$1" && fail "$3: $2 is in $(basename "$1")" || pass "$3"; }
box() { vx_obj $1 | awk '{print $5, $6, $7, $8}'; }
cat > "$VX/a.svg" <<'E'
<?xml version="1.0"?>
<svg xmlns="http://www.w3.org/2000/svg" width="160" height="100" viewBox="0 0 80 50">
 <defs><linearGradient id="q"><stop offset="0" stop-color="#ff0000"/><stop offset="1" stop-color="#0000ff"/></linearGradient></defs>
 <rect id="bar" x="5" y="5" width="20" height="10" fill="#aa0000"/>
 <g id="two" opacity="0.5"><circle cx="50" cy="25" r="10" fill="url(#q)"/><path d="M5 40H30" stroke="#00aa00" fill="none"/></g>
</svg>
E
# 1
vx_run a "$VX/a.svg" --export "$VX/a1.svg" --export "$VX/a1.png"; is "$(vx_rc a)" 0 "opened and exported"
has "$VX/a1.svg" 'width="160" height="100"' "the document has the SVG's size"
has "$VX/a1.svg" '<rect id="bar" x="10" y="10" width="40" height="20" fill="#aa0000"' "the rect is still a rect"
hasnt "$VX/a1.svg" 'draw:' "a plain SVG"
is "$(vx_px "$VX/a1.png" 20,20 2,2)" "AA0000FF 00000000" "its picture"
cat > "$VX/b.svg" <<'E'
<svg xmlns="http://www.w3.org/2000/svg" width="160" height="100"><rect x="60" y="10" width="20" height="20" fill="#00aa00"/></svg>
E
vx_run b "$VX/a.svg" --vector-svg "$VX/b.svg" --export-set DRAW=1 --export "$VX/b1.svg" --export "$VX/b1.png"
is "$(grep -c 'draw:layer=' "$VX/b1.svg")" 2 "with DRAW's data: both layers"
vx_run c "$VX/b1.svg" --export-set DRAW=1 --export "$VX/c1.svg" --export "$VX/c1.png"
cmp -s "$VX/b1.png" "$VX/c1.png" && pass "opened again: the same picture" || fail "opened again: another picture"
cmp -s "$VX/b1.svg" "$VX/c1.svg" && pass "... and written the same" || { fail "written differently"; diff "$VX/b1.svg" "$VX/c1.svg" | head -5; }
python3 -c "import sys, xml.dom.minidom as m; [m.parse(f) for f in sys.argv[1:]]" "$VX/b1.svg" "$VX/a1.svg" && pass "both are good XML" || fail "bad XML"
vx_run d --new vga --export "$VX/d.svg"; is "$(vx_rc d)" "[1-9]*" "no vector layer: an error"; is "$(vx_said d)" "*no visible vector layer*" "it says so"

# 2 - 4
cat > "$VX/editor.sh" <<E
#!/bin/sh
echo "\$1|\$2" > "$VX/edited.txt"
E
chmod +x "$VX/editor.sh"; ED="$VX/editor.sh"
if [[ "${QA_OS:-}" == Windows ]]; then # (a .sh opens whatever Windows has for it - and that window takes the keys)
    ED="$VX/editor.cmd"; printf '@echo off\r\n> "%s" echo %%~1^|%%~2\r\n' "$(cygpath -w "$VX/edited.txt")" > "$ED"
fi
rm -f "$VX_DUMP"
DRAW_EXTRA_ARGS="--new vga --vector-svg $VX/a.svg --option CODE_EDITOR=$ED"
export DRAW_EXTRA_ARGS; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "launched"; key ctrl+0; wait_for 0.6 "fit"; vx_settle; key v; wait_for 0.4 "Move"
clip_get() { dk_clip_get; }
clip_put() { dk_clip_put "$1"; }
c 30 20; is "$(box 1)" "10 10 50 30" "the bar picked"
vx_cmd "Copy as SVG"; T="$(clip_get)"
is "$T" '<svg xmlns=*width="40" height="20" viewBox="10 10 40 20"*<rect id="bar"*fill="#aa0000"*' "COPY AS SVG: its own size"
is "$(grep -c 'circle\|ellipse\|draw:' <<< "$T")" 0 "only that object, plain"
N=$(vx_objs); clip_put '<path d="M0 0H30V20Z" fill="#5555ff"/>'; at 200 150; hover $AX $AY; wait_for 0.4 "there"; key ctrl+v; wait_for 0.8 "paste"; vx_settle
is "$(vx_objs)" $((N + 1)) "a bare <path> pasted"; is "$(box $((N + 1)))" "185 140 215 160" "with its middle at the pointer"
clip_put "$T"; hover $AX $AY; key ctrl+v; wait_for 0.8 "paste"; vx_settle; is "$(box $((N + 2)))" "180 140 220 160" "the snippet pasted"; undo; undo; is "$(vx_objs)" $N "undone"
# source panel
k ctrl+d; row() { grep '^CODEVR ' "$VX_DUMP" | grep -m1 -- "$1" | cut -d' ' -f2-4; }
is "$(row '<svg ')" "1 0 0" "the panel lists the layer's SVG"; read -r R I F <<< "$(row 'draw:name=\"bar\"')"; is "$F" 0 "the bar's row is not lit"
c 30 20; read -r R I F <<< "$(row 'draw:name=\"bar\"')"; is "$F" 2 "selected: its row lit"; k ctrl+d
# click on the ellipse's row, scrolled into view or not: use the row that is in view
read -r _ _ X Y W H RH RF RA SC _ _ LY _ _ _ <<< "$(grep -m1 '^CODEV ' "$VX_DUMP")"
DP=$(awk '$1=="CONST" && $2=="DP_CODEVIEW" {print $4; exit}' "$DRAW_ROOT/GUI/DOCK.BI")
read -r _ _ ON _ VX0 VY0 VW VH UW UH _ <<< "$(grep "^PSURF $DP " "$VX_DUMP")"
px() { if [[ "$ON" == -1 && "$UW" -gt 0 ]]; then echo "$(( VX0 + ($1 - VX0) * VW / UW )) $(( VY0 + ($2 - VY0) * VH / UH ))"; else echo "$1 $2"; fi; }
for (( n = 0; n < 12 && SC > 0; n++ )); do scroll_up $(px $(( X + 60 )) $(( LY + RH ))) 1; wait_for 0.2 "scroll"; vx_settle; read -r _ _ X Y W H RH RF RA SC _ _ LY _ _ _ <<< "$(grep -m1 '^CODEV ' "$VX_DUMP")"; done
click $(px $(( X + 80 )) $(( LY + 1 + (R - 1 - SC) * RH + RH / 2 ))); wait_for 0.6 "row"; vx_settle; screenshot "vector-svg-panel"
is "$(vx_obj 1 | awk '{print $4}')" "[1-]*" "a click on the bar's row selects it"
# source editing
vx_cmd "Edit SVG Source"; wait_for 0.8 "editor"; F="$(cut -d'|' -f1 "$VX/edited.txt" 2>/dev/null | tr '\\' /)"
[[ -f "$F" ]] && pass "the editor got $(basename "$F")" || fail "no source file: $(cat "$VX/edited.txt" 2>&1)"
has "$F" 'draw:name="bar"' "it holds the layer's SVG"
sed -i 's/#aa0000/#ffff55/; s/ width="40"/ width="60"/' "$F"; wait_real 1.6 "the file is seen"; vx_settle
is "$(box 1)" "10 10 70 30" "saved: the bar is wider"; is "$(vx_obj 1)" "*FFFF55*" "and yellow"
undo; is "$(box 1)" "10 10 50 30" "one Ctrl+Z"; wait_real 1.6 "written back"; has "$F" '#aa0000' "Ctrl+Z is in the file"
sed -i 's/<\/g>//' "$F"; wait_real 1.6 "the file is seen"; screenshot "vector-svg-mistake"; vx_settle; is "$(vx_objs) $(box 1)" "$N 10 10 50 30" "a mistake in it: nothing changed"
key Right; wait_for 0.5 "nudge"; wait_real 1.6 "written"; has "$F" '</g>' "changed in DRAW: the file is written again"
undo
# on a pixel layer
vx_cmd "New Layer"; vx_settle; clip_put "$T"; [[ -z "$(vx_vec)" ]] && pass "a pixel layer" || fail "still a vector layer"
key ctrl+v; wait_for 0.8 "paste"; vx_settle; is "$(vx_objs)" 1 "SVG pasted there: a vector layer of its own"; undo; [[ -z "$(vx_vec)" ]] && pass "one Ctrl+Z" || fail "still there"
assert_no_crash
P=$DRAW_PID; key ctrl+q; wait_real 0.8 "asks"; key Return; for (( n = 0; n < 40; n++ )); do kill -0 $P 2>/dev/null || break; sleep 0.1; done
kill -0 $P 2>/dev/null && { fail "DRAW did not end"; screenshot "vector-svg-quit"; } || { [[ -f "$F" ]] && fail "the source file is left behind" || pass "the source file went with DRAW"; }
vx_done
