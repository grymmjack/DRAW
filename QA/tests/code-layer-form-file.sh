#!/bin/bash
# =============================================================================
# code-layer-form-file.sh — QA test: a code layer whose form is a file of its own
# beside the program (NAME.html, like SAMPLES/CODE-LAYERS/RINGS.html) in the
# LAYER PROPERTIES panel (GUI/LAYER-PROPS; PLANS/DRAW GUI SDK.md).
#
#   - duo.draw.bas has no '$UX:INPUT lines: duo.html beside it is its form
#     (LPPV lines: MODE from a segmented group, LEVEL, DEPTH)
#   - show-if: the DEPTH row is hidden while MODE is GREEN (no LPPB DEPTH)
#   - a click on the RED segment: MODE=RED, the program runs again with it
#     (the fixture writes what it got to seen.txt) and DEPTH shows; GREEN again:
#     DEPTH is gone (RmlUi keeps the box a hidden element had: a tab's keyframe
#     diamonds stayed beside the next tab's rows)
#   - the wheel over LEVEL (the value keys work in a form of your own too)
#   - duo.html edited while DRAW runs: the panel makes the form again (a new
#     input shows) and keeps the layer's values
#
# The compiler: QB64-PE at ~/git/qb64pe/qb64pe (else on PATH); skipped when there
# is none. Data goes to a scratch folder (DRAW_DATA_DIR).
#
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt CODE_REFRESH=MANUAL LAYER_PROPS_PANEL=TRUE
# =============================================================================
info "=== Code layers: a form of its own (NAME.html) ==="
CF_DUMPF="$DRAW_ROOT/QA/.dock-dump.txt"
CF_DIR="$(mktemp -d /tmp/draw-qa-form-XXXXXX)"
mkdir -p "$CF_DIR/data/DRAW" "$CF_DIR/doc"

QB=""
for c in "${QB64PE:-}" "$HOME/git/qb64pe/qb64pe" "$(command -v qb64pe 2>/dev/null)"; do [[ -x "$c" ]] && { QB=$c; break; }; done
if [[ -z "$QB" ]]; then
    skip "no QB64-PE compiler on this machine"
    rm -rf "$CF_DIR"; return 0 2>/dev/null || exit 0
fi

# -- the fixture: a 40x30 fill, green or red at LEVEL; it writes what it got beside its source --
cat > "$CF_DIR/doc/duo.draw.bas" <<'EOF'
'$DRAW:LAYER
'$DRAW:SIZE 40 30
'$DRAW:REFRESH MANUAL
$CONSOLE:ONLY
DIM OUTPUT$, W&, H&, IMG&, LV&, MD$, DP&, FF&
OUTPUT$ = COMMAND$(1): IF OUTPUT$ = "" THEN OUTPUT$ = "OUTPUT.PNG"
W& = VAL(COMMAND$(2)): IF W& < 1 THEN W& = 40
H& = VAL(COMMAND$(3)): IF H& < 1 THEN H& = 30
LV& = 60: IF LEN(ENVIRON$("DRAW_LEVEL")) THEN LV& = VAL(ENVIRON$("DRAW_LEVEL"))
MD$ = ENVIRON$("DRAW_MODE"): IF MD$ = "" THEN MD$ = "GREEN"
DP& = VAL(ENVIRON$("DRAW_DEPTH"))
IMG& = _NEWIMAGE(W&, H&, 32)
_DEST IMG&
IF MD$ = "RED" THEN LINE (0, 0)-(W& - 1, H& - 1), _RGB32(LV&, 0, 0), BF ELSE LINE (0, 0)-(W& - 1, H& - 1), _RGB32(0, LV&, 0), BF
_SAVEIMAGE OUTPUT$, IMG&, "PNG"
FF& = FREEFILE
OPEN _STARTDIR$ + "/seen.txt" FOR OUTPUT AS #FF&
PRINT #FF&, "MODE="; MD$; " LEVEL="; _TRIM$(STR$(LV&)); " DEPTH="; _TRIM$(STR$(DP&))
CLOSE #FF&
SYSTEM 0
EOF
cf_html() { # [EXTRA ROW] - duo.html
    cat > "$CF_DIR/doc/duo.html" <<EOF
<!DOCTYPE html>
<html><head><title>DUO</title><style>
.row { display: flex; align-items: center; gap: 4px; margin: 2px 0; }
.row > label { width: 35%; white-space: nowrap; overflow: hidden; }
.row > input.range { flex: 1 1 0; width: 1px; }
.row > .ux-output { display: block; width: 3em; text-align: right; }
.row > .ux-segmented { display: flex; flex: 1 1 auto; }
.ux-segmented > button { flex: 1 1 0; width: 1px; }
</style></head><body>
<form id="DUO">
<div class="row"><div role="segmented" name="MODE"><button value="GREEN">GREEN</button><button value="RED">RED</button></div></div>
<div class="row"><label for="lv">LEVEL</label><input id="lv" type="range" name="LEVEL" min="0" max="255" value="60"><output>{LEVEL}</output></div>
<div class="row" show-if="MODE = 'RED'"><label for="dp">DEPTH</label><input id="dp" type="range" name="DEPTH" min="0" max="9" value="3"></div>
$1
</form>
</body></html>
EOF
}
cf_html ""
SEEN="$CF_DIR/doc/seen.txt"

cf_line() { grep -m1 "^$1 " "$CF_DUMPF" 2>/dev/null; }
cf_settle() { { hover 300 250; wait_for 0.15 "render"; hover 305 252; wait_for 0.15 "render"; } >&2; }
cf_read() { # CLAYJ / CLAY -> J_STATE K_BUSY
    cf_settle
    read -r _ J_STATE _ <<< "$(cf_line CLAYJ)"
    read -r _ _ _ K_BUSY _ <<< "$(cf_line CLAY)"
}
cf_vals() { grep '^LPPV ' "$CF_DUMPF" | sed 's/^LPPV //' | tr '\n' ' '; }
cf_seen() { # REGEX - the program's last run wrote a line matching it (waits for the run)
    local t=0
    while (( t < 120 )); do
        cf_read
        [[ "$J_STATE" == 0 && "${K_BUSY:-0}" == 0 ]] && grep -qE "$1" "$SEEN" 2>/dev/null && return 0
        sleep 0.5; t=$(( t + 1 ))
    done
    return 1
}
cf_s() { echo "job ${J_STATE:-?} busy ${K_BUSY:-?} | form [$(cf_vals)] | seen [$(cat "$SEEN" 2>/dev/null)]"; }

CF_OLD_XDG_DATA="${XDG_DATA_HOME-__unset__}"
export XDG_DATA_HOME="$CF_DIR/data"
export DRAW_DATA_DIR="$CF_DIR/data/DRAW"

# -- the .draw: a batch export renders the layer first (and trusts the source) --
draw_quit; draw_settle
( cd "$DRAW_ROOT" && timeout --foreground -k 5 180 "$DRAW_BIN" --config "$DRAW_ROOT/QA/DRAW.qa.cfg" --option "CODE_QB64PE=$QB" \
    "$CF_DIR/doc/duo.draw.bas" --export "$CF_DIR/doc/pic.draw" </dev/null >"$CF_DIR/cli.txt" 2>&1 )
if [[ -s "$CF_DIR/doc/pic.draw" ]] && grep -qa drCd "$CF_DIR/doc/pic.draw"; then
    pass "pic.draw saved with its code layer"
else
    fail "no pic.draw: $(tail -3 "$CF_DIR/cli.txt" | tr '\n' ' ')"
    rm -rf "$CF_DIR"; return 0 2>/dev/null || exit 0
fi

draw_quit; draw_settle; rm -f "$CF_DUMPF"
DRAW_EXTRA_ARGS="--option CODE_QB64PE=$QB $CF_DIR/doc/pic.draw"
draw_launch 15; wait_for 1.0 "DRAW up on pic.draw"
assert_no_crash
cf_seen '^MODE=GREEN ' || fail "not idle after opening: $(cf_s)"

# -- the form is duo.html's --
V=$(cf_vals)
[[ "$V" == *"MODE=GREEN"* && "$V" == *"LEVEL=60"* && "$V" == *"DEPTH=3"* ]] && pass "duo.html is the form: $V" || fail "form values: [$V] [$(cf_line LPP)] [$(cf_line LPPN)]"
[[ -n "$(cf_line 'LPPB LEVEL')" && -z "$(cf_line 'LPPB DEPTH')" ]] && pass "show-if: DEPTH hidden while MODE is GREEN" || fail "DEPTH box [$(cf_line 'LPPB DEPTH')] LEVEL box [$(cf_line 'LPPB LEVEL')]"
screenshot "code-layer-form-file-opened"

# -- the RED segment (the row above LEVEL, its right half) --
read -r _ _ PX _ PW _ <<< "$(cf_line LPP)"
read -r _ _ SX SY SW SH <<< "$(cf_line 'LPPB LEVEL')"
rm -f "$SEEN"
click $(( PX + PW * 3 / 4 )) $(( SY - SH / 2 - 4 )); wait_for 0.8 "RED clicked"
cf_seen '^MODE=RED LEVEL=60 DEPTH=3' && pass "the RED segment: the program ran again with MODE=RED" || fail "after RED: $(cf_s)"
[[ -n "$(cf_line 'LPPB DEPTH')" ]] && pass "show-if: DEPTH shows with MODE=RED" || fail "DEPTH still hidden: [$(cf_line 'LPPB DEPTH')]"
screenshot "code-layer-form-file-red"
click $(( PX + PW / 4 )) $(( SY - SH / 2 - 4 )); wait_for 0.8 "GREEN clicked"
cf_seen '^MODE=GREEN ' || fail "after GREEN: $(cf_s)"
[[ -z "$(cf_line 'LPPB DEPTH')" ]] && pass "back to GREEN: the row that was shown has no place in the panel any more" || fail "DEPTH was shown once and keeps its place: [$(cf_line 'LPPB DEPTH')]"
click $(( PX + PW * 3 / 4 )) $(( SY - SH / 2 - 4 )); wait_for 0.8 "RED again"
cf_seen '^MODE=RED ' || fail "RED again: $(cf_s)"

# -- the value keys in a form of its own --
read -r _ _ SX SY SW SH <<< "$(cf_line 'LPPB LEVEL')"
hover $(( SX + SW / 2 )) $(( SY + SH / 2 )); wait_for 0.3 "over LEVEL"
scroll_up $(( SX + SW / 2 )) $(( SY + SH / 2 )); wait_for 0.5 "wheel up"
cf_seen 'LEVEL=61 ' && pass "wheel up over LEVEL: 61, rendered" || fail "after the wheel: $(cf_s)"

# -- duo.html edited while DRAW runs: the form is made again, the values stay --
sleep 1.1 # (a new file stamp)
cf_html '<div class="row"><label><input type="checkbox" name="EXTRA" checked> EXTRA</label></div>'
wait_for 2.0 "duo.html edited"
cf_settle
V=$(cf_vals)
[[ "$V" == *"EXTRA=-1"* ]] && pass "an edit to duo.html: the panel shows the new form (EXTRA)" || fail "after the edit: [$V]"
[[ "$V" == *"MODE=RED"* && "$V" == *"LEVEL=61"* ]] && pass "the layer's values stay: MODE=RED LEVEL=61" || fail "values after the edit: [$V]"
assert_no_crash

draw_quit; draw_settle
if [[ "$CF_OLD_XDG_DATA" == __unset__ ]]; then unset XDG_DATA_HOME; else export XDG_DATA_HOME="$CF_OLD_XDG_DATA"; fi
unset DRAW_DATA_DIR
rm -rf "$CF_DIR"
DRAW_EXTRA_ARGS=""
