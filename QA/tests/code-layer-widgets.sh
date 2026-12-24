#!/bin/bash
# =============================================================================
# code-layer-widgets.sh — QA test: the M3 widgets (QB64_GJ_LIB/UX) in a code layer's
# form inside DRAW's LAYER PROPERTIES panel (the library's own checks: UX-KEYS /
# UX-WIDGETS; here: DRAW's input, keys and host reach them).
#
#   - a LIST (<select size>), a TREE, a TABLE, a KEYBIND, a BROWSER and a popup menu
#     (menu= with a check item): the form shows with their values (LPPV) and boxes (LPPB)
#   - a click on the LIST, then Home: TOOL = BRUSH, the layer renders with it
#   - a click on the TREE, then End: NODE = README
#   - a click on the TABLE, then End: LAYER = HILLS
#   - the KEYBIND: a click, then Ctrl+Shift+J = CTRL+SHIFT+J (DRAW names it - a Ctrl combo
#     reaches the form: _KEYHIT is unreliable for Ctrl on Linux, keys go through DRAW)
#   - the BROWSER: lists pics/ (path relative to the form); a click, then End: PICK = the
#     last picture's path
#   - OPTIONS opens the menu; a click on SNAP: SNAP = -1
#   - the program got each value (it appends them to seen.txt)
#
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt LAYER_PROPS_PANEL=TRUE
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
info "=== Code layers: the M3 widgets in LAYER PROPERTIES ==="
CW_DUMPF="$DRAW_ROOT/QA/.dock-dump.txt"
CW_DIR="$(mktemp -d /tmp/draw-qa-widgets-XXXXXX)"
mkdir -p "$CW_DIR/data/DRAW" "$CW_DIR/doc/pics"

QB=""
for c in "${QB64PE:-}" "$HOME/git/qb64pe/qb64pe" "$(command -v qb64pe 2>/dev/null)"; do [[ -x "$c" ]] && { QB=$c; break; }; done
if [[ -z "$QB" ]]; then
    skip "no QB64-PE compiler on this machine"
    rm -rf "$CW_DIR"; return 0 2>/dev/null || exit 0
fi

cp "$DRAW_ROOT"/SAMPLES/CODE-LAYERS/TILES-IMAGES/ARCS.png "$CW_DIR/doc/pics/a-arcs.png"
cp "$DRAW_ROOT"/SAMPLES/CODE-LAYERS/TILES-IMAGES/MAZE.png "$CW_DIR/doc/pics/b-maze.png"
cp "$DRAW_ROOT"/SAMPLES/CODE-LAYERS/TILES-IMAGES/BARS.png "$CW_DIR/doc/pics/c-bars.png"
echo "not a picture" > "$CW_DIR/doc/pics/notes.txt"

cat > "$CW_DIR/doc/widgets.draw.bas" <<'EOF'
'$DRAW:LAYER
'$DRAW:SIZE 160 30
$CONSOLE:ONLY
DIM OUTPUT$, W&, H&, IMG&, FF&
OUTPUT$ = COMMAND$(1): IF OUTPUT$ = "" THEN OUTPUT$ = "OUTPUT.PNG"
W& = VAL(COMMAND$(2)): IF W& < 1 THEN W& = 160
H& = VAL(COMMAND$(3)): IF H& < 1 THEN H& = 30
IMG& = _NEWIMAGE(W&, H&, 32)
_DEST IMG&
LINE (0, 0)-(W& - 1, H& - 1), _RGB32(40, 90, 160), BF
_SAVEIMAGE OUTPUT$, IMG&, "PNG"
FF& = FREEFILE
OPEN _STARTDIR$ + "/seen.txt" FOR APPEND AS #FF&
PRINT #FF&, "TOOL="; ENVIRON$("DRAW_TOOL"); " NODE="; ENVIRON$("DRAW_NODE"); " LAYER="; ENVIRON$("DRAW_LAYER"); " HOTKEY="; ENVIRON$("DRAW_HOTKEY"); " SNAP="; ENVIRON$("DRAW_SNAP"); " PICK="; ENVIRON$("DRAW_PICK")
CLOSE #FF&
SYSTEM 0
EOF
cat > "$CW_DIR/doc/widgets.html" <<'EOF'
<!DOCTYPE html>
<html><head><meta charset="utf-8"><title>WIDGETS</title>
<style>
  .row { display: flex; gap: 4px; margin: 2px 0; }
  .row > * { flex: 1 1 0; min-width: 0; }
  .ux-tree, tree { height: 62px; }
</style></head><body>
<form id="QAWIDGETS">
  <div class="row"><button name="OPTB" menu="OPTS">OPTIONS</button><input type="key" name="HOTKEY" value="F5"></div>
  <menu id="OPTS"><li type="checkbox" name="SNAP">SNAP</li><li name="ABOUT">ABOUT</li></menu>
  <div class="row">
    <select name="TOOL" size="3"><option>BRUSH</option><option selected>LINE</option><option>RECT</option><option>FILL</option></select>
    <tree name="NODE"><node label="ASSETS" open><node>ICONS</node><node selected>FONTS</node></node><node>README</node></tree>
  </div>
  <table name="LAYER"><thead><tr><th>LAYER</th><th>OP</th></tr></thead><tbody><tr><td>SKY</td><td>100</td></tr><tr><td>HILLS</td><td>80</td></tr></tbody></table>
  <browser name="PICK" path="pics" accept=".png" path-bar="off" style="width: 100%; height: 56px;"></browser>
</form>
</body></html>
EOF
SEEN="$CW_DIR/doc/seen.txt"

cw_line() { grep -m1 "^$1 " "$CW_DUMPF" 2>/dev/null; }
cw_val() { sed -n "s/^LPPV $1=//p" "$CW_DUMPF" | head -1; }
cw_settle() { { hover 300 250; wait_for 0.15 "render"; hover 305 252; wait_for 0.15 "render"; } >&2; }
cw_idle() { # SECS
    local t=0
    while (( t < $1 * 2 )); do
        cw_settle
        read -r _ CW_J CW_R _ <<< "$(cw_line CLAYJ)"
        read -r _ _ _ CW_B _ <<< "$(cw_line CLAY)"
        [[ "$CW_J" == 0 && "${CW_B:-0}" == 0 ]] && return 0
        sleep 0.5; t=$(( t + 1 ))
    done
    return 1
}
# cw_box NAME -> BX BY BW BH (its LPPB line); FALSE when it has none or it is outside the panel
cw_box() {
    read -r _ _ BX BY BW BH <<< "$(cw_line "LPPB $1")"
    read -r _ _ PX PY PW PH _ <<< "$(grep -m1 '^LPP ' "$CW_DUMPF")"
    [[ -n "$BW" ]] && (( BW > 0 && BY >= PY && BY + BH <= PY + PH )) || return 1
    (( BX + BW > PX + PW )) && BW=$(( PX + PW - BX )) # (wider than the panel: its visible part)
    (( BW > 0 ))
}
# cw_pick NAME KEY WANT: click the control, press KEY, wait until its value is WANT and the layer ran with it
cw_pick() {
    local n=$1 k=$2 want=$3 t=0 got
    if ! cw_box "$n"; then fail "$n: no box in the panel [$(cw_line "LPPB $n")] [$(grep -m1 '^LPP ' "$CW_DUMPF")]"; return 1; fi
    click $(( BX + BW / 2 )) $(( BY + BH / 2 )); wait_for 0.4 "click $n"
    key "$k"; wait_for 0.6 "$k"
    while (( t < 30 )); do
        cw_idle 30; got=$(cw_val "$n")
        [[ "$got" == "$want" ]] && grep -q "$n=$want\b" "$SEEN" 2>/dev/null && break
        sleep 0.5; t=$(( t + 1 ))
    done
    if [[ "$got" == "$want" ]] && grep -q "$n=$want" "$SEEN"; then pass "$n: a click, $k: $want (the layer ran with it)"
    else fail "$n: a click, $k: got '$got', want '$want' [seen: $(tail -1 "$SEEN" 2>/dev/null)]"; fi
}

CW_OLD_XDG_DATA="${XDG_DATA_HOME-__unset__}"
export XDG_DATA_HOME="$CW_DIR/data"
export DRAW_DATA_DIR="$CW_DIR/data/DRAW"

draw_quit; draw_settle
( cd "$DRAW_ROOT" && timeout --foreground -k 5 240 "$DRAW_BIN" --config "$DRAW_ROOT/QA/DRAW.qa.cfg" --option "CODE_QB64PE=$QB" \
    "$CW_DIR/doc/widgets.draw.bas" --export "$CW_DIR/doc/widgets.draw" </dev/null >"$CW_DIR/cli.txt" 2>&1 )
if ! [[ -s "$CW_DIR/doc/widgets.draw" ]] || ! grep -qa drCd "$CW_DIR/doc/widgets.draw"; then
    fail "no widgets.draw from the export: $(tail -3 "$CW_DIR/cli.txt" | tr '\n' ' ')"
    rm -rf "$CW_DIR"; return 0 2>/dev/null || exit 0
fi
draw_quit; draw_settle; rm -f "$CW_DUMPF"
DRAW_EXTRA_ARGS="--option CODE_QB64PE=$QB $CW_DIR/doc/widgets.draw"
draw_launch 15; wait_for 1.0 "DRAW up on widgets.draw"
assert_no_crash
cw_idle 90 || fail "not idle after opening: [$(cw_line CLAYJ)] [$(cw_line CLAY)]"
V=$(grep '^LPPV ' "$CW_DUMPF" | sed 's/^LPPV //' | tr '\n' ' ')
L=$(cw_line LPP)
[[ "$L" == "LPP -1 "*" -1 "* ]] && pass "the form shows: $V" || fail "no form [$L] [$(cw_line LPPM)]"
[[ "$(cw_val TOOL)" == LINE && "$(cw_val NODE)" == FONTS && "$(cw_val HOTKEY)" == F5 && "$(cw_val SNAP)" == 0 ]] \
    && pass "values: TOOL LINE, NODE FONTS, HOTKEY F5, SNAP 0" || fail "values: $V"
NOTE="$(cw_line LPPN)$(cw_line LPPM)"
[[ -z "$NOTE" ]] && pass "no note under the form" || fail "$NOTE"
for n in TOOL NODE LAYER HOTKEY PICK; do cw_box "$n" || info "$n: [$(cw_line "LPPB $n")]"; done
screenshot "code-layer-widgets-opened"

cw_pick TOOL Home BRUSH
cw_pick NODE End README
cw_pick LAYER End HILLS

# -- KEYBIND: a Ctrl combo reaches it, DRAW names it
if cw_box HOTKEY; then
    click $(( BX + BW / 2 )) $(( BY + BH / 2 )); wait_for 0.4 "click HOTKEY"
    key ctrl+shift+j; wait_for 0.8 "ctrl+shift+j"
    cw_idle 30
    [[ "$(cw_val HOTKEY)" == "CTRL+SHIFT+J" ]] && pass "KEYBIND: Ctrl+Shift+J = CTRL+SHIFT+J" || fail "KEYBIND: Ctrl+Shift+J -> '$(cw_val HOTKEY)'"
    screenshot "code-layer-widgets-keybind"
else fail "HOTKEY: no box"; fi

# -- BROWSER: pics/ (from the form's folder), the .txt filtered out; End = the last picture
if cw_box PICK; then
    click $(( BX + BW / 2 )) $(( BY + BH / 2 )); wait_for 0.4 "click PICK"
    key End; wait_for 0.6 "End"
    t=0; while (( t < 30 )); do cw_idle 30; [[ "$(cw_val PICK)" == */pics/c-bars.png ]] && break; sleep 0.5; t=$(( t + 1 )); done
    P=$(cw_val PICK)
    [[ "$P" == "$(native_path "$CW_DIR")/doc/pics/c-bars.png" ]] && grep -q "PICK=$P" "$SEEN" && pass "BROWSER: End = $P (the layer ran with it)" || fail "BROWSER: PICK '$P' [seen: $(tail -1 "$SEEN" 2>/dev/null)]"
    screenshot "code-layer-widgets-browser"
else fail "PICK: no box"; fi

# -- the popup menu: OPTIONS (a button: no value, no LPPB line - it is left of HOTKEY, same row) opens it, SNAP flips
if cw_box HOTKEY; then
    click $(( BX - BW / 2 )) $(( BY + BH / 2 )); wait_for 0.6 "OPTIONS"
    cw_settle
    if cw_box SNAP; then
        click $(( BX + BW / 2 )) $(( BY + BH / 2 )); wait_for 0.6 "SNAP"
        cw_idle 30
        [[ "$(cw_val SNAP)" == -1 ]] && pass "the menu: OPTIONS opens it, SNAP flips to -1" || fail "SNAP after a click: '$(cw_val SNAP)'"
    else fail "OPTIONS: the menu's SNAP has no box [$(cw_line 'LPPB SNAP')]"; screenshot "code-layer-widgets-menu"; fi
else fail "HOTKEY: no box (OPTIONS is beside it)"; fi
assert_no_crash

draw_quit; draw_settle
if [[ "$CW_OLD_XDG_DATA" == __unset__ ]]; then unset XDG_DATA_HOME; else export XDG_DATA_HOME="$CW_OLD_XDG_DATA"; fi
unset DRAW_DATA_DIR
rm -rf "$CW_DIR"
DRAW_EXTRA_ARGS=""
