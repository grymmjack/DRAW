#!/bin/bash
# =============================================================================
# code-layer.sh — QA test: code layers (TOOLS/CODE-LAYER-RUN, PLANS/CODE-LAYER.md).
#
#   - a .DRAW.BAS on the command line opens as a new picture ('$DRAW:SIZE 40 30)
#     with a code layer that DRAW compiles + runs: its pixels are the program's
#   - the row's code button: its tooltip names the file; a click renders again
#   - a code layer is read-only: a brush stroke on it is refused (status bar),
#     its pixels unchanged
#   - RASTERIZE (command palette) makes it a plain image layer; Ctrl+Z gives the
#     code layer back
#   - a .DRAW.BAS that does not compile, dropped on the canvas: a code layer in
#     the error state, its first error in the status bar and the dump
#   - a trusted source: its hash is in <data>/CODE-LAYERS/TRUSTED.txt
#   - Canvas Recording: a render is a step ("CODE LAYER: name"), though not an undo step
#   - the file dialogs: File > Open (Ctrl+O) and OPEN... (Alt+O) open a .DRAW.BAS
#     as a new picture; Import Image adds it to this one
#
# The compiler: QB64-PE at ~/git/qb64pe/qb64pe (else Settings > CODE finds it);
# skipped when there is none. Each launch has its own cache dir, so the first
# render compiles (allow it up to a minute).
# Dump: CLAYJ / CLAY (TOOLS/CODE-LAYER-RUN CLAY_dump$), CANVAS, LAYER, TIP, FLASH, P, LPGEO.
# The OS drop is the QA stand-in: a path written to <DOCK_DUMP>.drop.
# Data goes to a scratch folder (DRAW_DATA_DIR): the trust list is never the user's.
#
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt CODE_REFRESH=MANUAL CANVAS_RECORDING=TRUE CANVAS_RECORDING_MB=16
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
info "=== Code layers ==="
CD_DUMPF="$DRAW_ROOT/QA/.dock-dump.txt"
CD_DIR="$(mktemp -d /tmp/draw-qa-code-XXXXXX)"
mkdir -p "$CD_DIR/data/DRAW"

QB=""
for c in "${QB64PE:-}" "$HOME/git/qb64pe/qb64pe" "$(command -v qb64pe 2>/dev/null)"; do [[ -x "$c" ]] && { QB=$c; break; }; done
if [[ -z "$QB" ]]; then
    skip "no QB64-PE compiler on this machine"
    rm -rf "$CD_DIR"; return 0 2>/dev/null || exit 0
fi

# -- fixtures: a 40x30 green program, and one that does not compile --
cat > "$CD_DIR/green.draw.bas" <<'EOF'
'$DRAW:LAYER
'$DRAW:SIZE 40 30
'$DRAW:REFRESH MANUAL
$CONSOLE:ONLY
DIM OUTPUT$, DO_CW&, DO_CH&, OUTPUT_IMAGE&
OUTPUT$ = COMMAND$(1): IF OUTPUT$ = "" THEN OUTPUT$ = "OUTPUT.PNG"
DO_CW& = VAL(COMMAND$(2)): IF DO_CW& < 1 THEN DO_CW& = 40
DO_CH& = VAL(COMMAND$(3)): IF DO_CH& < 1 THEN DO_CH& = 30
OUTPUT_IMAGE& = _NEWIMAGE(DO_CW&, DO_CH&, 32)
_DEST OUTPUT_IMAGE&
CLS , _RGBA32(0, 0, 0, 0)
LINE (0, 0)-(DO_CW& - 1, DO_CH& - 1), _RGB32(0, 160, 60), BF
_SAVEIMAGE OUTPUT$, OUTPUT_IMAGE&, "PNG"
SYSTEM 0
EOF
sed -e 's/_RGB32(0, 160, 60), BF/_RGB32(0, 160, 60), BF\nTHIS IS NOT BASIC (/' -e 's/^.\$DRAW:SIZE.*//' \
    "$CD_DIR/green.draw.bas" > "$CD_DIR/broken.draw.bas"
# (and one that compiles but stops on a runtime error it does not trap: SQR(-1))
sed -e 's/^_SAVEIMAGE OUTPUT\$/DIM BAD\&: BAD\& = SQR(-1)\n_SAVEIMAGE OUTPUT$/' -e 's/^.\$DRAW:SIZE.*//' \
    "$CD_DIR/green.draw.bas" > "$CD_DIR/crash.draw.bas"

cd_line() { grep -m1 "^$1 " "$CD_DUMPF" 2>/dev/null; }
cd_settle() { { hover 300 250; wait_for 0.15 "render"; hover 305 252; wait_for 0.15 "render"; } >&2; }
cd_read() { # CLAYJ + the first CLAY line -> J_* / K_*
    cd_settle
    read -r _ J_STATE J_RENDERS J_TRUST J_PEND _ <<< "$(cd_line CLAYJ)"
    read -r _ K_SLOT K_STATE K_BUSY K_EMB K_W K_H _ <<< "$(cd_line CLAY)"
    K_FILE=$(cd_line CLAY | cut -d' ' -f8- | cut -d'|' -f1)
    K_ERR=$(cd_line CLAY | cut -d'|' -f2-)
}
cd_s() { echo "job ${J_STATE:-?} renders ${J_RENDERS:-?} | layer ${K_SLOT:-none} state ${K_STATE:-?} busy ${K_BUSY:-?} ${K_W:-?}x${K_H:-?} [$K_FILE] err [$K_ERR]"; }
cd_wait_idle() { # SECS - until no job runs and nothing is queued
    local t=0
    while (( t < $1 * 2 )); do
        cd_read
        [[ "$J_STATE" == 0 && "${K_BUSY:-0}" == 0 ]] && return 0
        sleep 0.5; t=$(( t + 1 ))
    done
    return 1
}
cd_n_code() { grep -c '^CLAY ' "$CD_DUMPF" 2>/dev/null; }
cd_ltype() { awk -v s="$1" '$1=="LAYER" && $2==s {print $5; exit}' "$CD_DUMPF"; }
cd_flash() { sed -n 's/^FLASH //p' "$CD_DUMPF" | head -1; }
# the code button of layer row ROW (1 = top): the LMARK lines (GUI/LAYER-MARKS)
cd_button() {
    read -r BX BY <<< "$(awk -v r=$(( $1 - 1 )) '$1 == "LMARK" && $8 == r && $3 == 1 {print $4 + int($6 / 2), $5 + int($7 / 2); exit}' "$CD_DUMPF")"
}
cd_cmd() { # never type unless the palette is open: the query would go in as hotkeys
    local try ok=0
    for try in 1 2 3; do
        park_mouse; key question; wait_for 1.0 "Command palette"
        grep -q '^POPUP cmdpalette' "$CD_DUMPF" 2>/dev/null && { ok=1; break; }
        cd_settle; grep -q '^POPUP cmdpalette' "$CD_DUMPF" 2>/dev/null && { ok=1; break; }
    done
    (( ok )) || { info "no palette for '$1'"; return 1; }
    type_text "$1"; wait_for "$(awk -v n=${#1} 'BEGIN{printf "%.1f", 0.6 + n * 0.08}')" "Filtered"
    key Return; wait_for 1.0 "$1"
}

CD_OLD_XDG_DATA="${XDG_DATA_HOME-__unset__}"
export XDG_DATA_HOME="$CD_DIR/data"
export DRAW_DATA_DIR="$CD_DIR/data/DRAW"
draw_quit; draw_settle
DRAW_EXTRA_ARGS="--option CODE_QB64PE=$QB $CD_DIR/green.draw.bas"
draw_launch 15
wait_for 1.0 "DRAW up on green.draw.bas"
assert_no_crash

# -- opened: a 40x30 picture, a code layer, rendered --
cd_wait_idle 90 || fail "the first render did not finish: $(cd_s)"
read -r _ CW CH _ <<< "$(cd_line CANVAS)"
[[ "$CW $CH" == "40 30" ]] && pass "opened on its own: the canvas is '\$DRAW:SIZE 40 30" || fail "canvas ${CW}x$CH"
[[ -n "$K_SLOT" && "$(cd_ltype "$K_SLOT")" == 7 && "$K_FILE" == "green.draw.bas" ]] \
    && pass "a code layer (type 7) for green.draw.bas" || fail "no code layer: $(cd_s)"
[[ "$K_STATE" == 1 && "${J_RENDERS:-0}" -ge 1 && -z "$K_ERR" ]] && pass "compiled + rendered" || fail "render: $(cd_s) flash [$(cd_flash)]"
TRUSTF="$CD_DIR/data/DRAW/CODE-LAYERS/TRUSTED.txt"
tr -d '\r' < "$TRUSTF" 2>/dev/null | grep -qiE '^[0-9a-f]{32}$' \
    && pass "its source is trusted (a hash in the scratch TRUSTED.txt)" || fail "no trusted hash: [$(od -c "$TRUSTF" 2>&1 | head -3 | tr '\n' ' ')]"
screenshot "code-layer-opened"
R0=$J_RENDERS; KS=$K_SLOT   # (the code layer's slot: cd_read empties K_SLOT when there is none)

# -- the code button: tooltip, click --
cd_button 1
hover "$BX" "$BY"; wait_for 1.6 "tooltip"; hover "$(( BX + 1 ))" "$BY"; wait_for 0.6 "tooltip"
TIPL=$(cd_line TIP)
[[ "$TIPL" == "TIP -1 18 "* && "$TIPL" == *"green.draw.bas"* ]] && pass "the button's tooltip names the program" \
    || fail "tooltip [$TIPL] at ($BX, $BY)"
screenshot "code-layer-tooltip"
click "$BX" "$BY"; wait_for 0.5 "code button"
cd_wait_idle 60
(( J_RENDERS > R0 )) && pass "a click on the button renders again" || fail "button click: renders $J_RENDERS (was $R0) $(cd_s)"

# -- Canvas Recording: a render is a step (a frame named CODE LAYER: <name>), though
#    not an undo step. A frame needs changed pixels: the program draws red now. --
sed -i 's/_RGB32(0, 160, 60), BF/_RGB32(200, 40, 40), BF/' "$CD_DIR/green.draw.bas"
cd_read; read -r _ _ _ CN0 _ <<< "$(cd_line CREC)"
click "$BX" "$BY"; wait_for 0.5 "code button"
cd_wait_idle 60; wait_for 1.5 "the recording settles"; cd_settle
read -r _ _ _ CN1 _ _ _ _ _ _ _ CLB <<< "$(cd_line CREC)"
(( ${CN1:-0} > ${CN0:-0} )) && [[ "$CLB" == "CODE LAYER: "* ]] \
    && pass "Canvas Recording: the render is a step [$CLB] (frames $CN0 -> $CN1)" || fail "recording: frames $CN0 -> $CN1, last [$CLB] $(cd_s)"

# -- read-only: a brush stroke is refused --
LT0=$(cd_ltype "$K_SLOT")
park_mouse; key b; wait_for 0.4 "brush"
drag 300 250 340 260; wait_for 0.6 "stroke"
cd_read
[[ "$(cd_flash)" == *"IS A CODE LAYER"* ]] && pass "a brush stroke on it: refused, the status bar says why" || fail "no refusal [$(cd_flash)]"
key ctrl+z; wait_for 0.6 "undo nothing"
cd_read
[[ "$(cd_ltype "$K_SLOT")" == "$LT0" && "$K_STATE" == 1 ]] && pass "Ctrl+Z after the refused stroke: still the code layer (opening it is not an undo step)" \
    || fail "after the refused stroke: $(cd_s)"

# -- RASTERIZE, undo --
cd_cmd "code layer rasterize"; cd_read
[[ "$(cd_n_code)" == 0 && "$(cd_ltype "$KS")" == 0 ]] && pass "Rasterize: a plain image layer" \
    || fail "rasterize: $(cd_n_code) code layers, type $(cd_ltype "$KS")"
park_mouse; key ctrl+z; wait_for 0.8 "undo rasterize"; cd_read
[[ "$(cd_n_code)" == 1 && "$(cd_ltype "$KS")" == 7 ]] && pass "Ctrl+Z: the code layer again" \
    || fail "undo rasterize: $(cd_n_code) code layers, type $(cd_ltype "$KS")"

# -- a source that does not compile, dropped: a code layer in the error state --
hover 300 250; wait_for 0.3 "pointer on the canvas"
native_path "$CD_DIR/broken.draw.bas" > "$CD_DUMPF.drop"
wait_for 1.5 "drop broken.draw.bas"
cd_wait_idle 90
BL=$(grep '^CLAY ' "$CD_DUMPF" | grep ' broken.draw.bas|')
[[ "$(cd_n_code)" == 2 && -n "$BL" ]] && pass "dropped: a second code layer" || fail "drop: $(cd_n_code) code layers [$BL]"
read -r _ _ BST _ <<< "$BL"
[[ "$BST" == 2 && "${BL#*|}" != "" ]] && pass "it failed to compile: error state, its first error [${BL#*|}]" || fail "broken layer [$BL]"
[[ "$(cd_flash)" == *"CODE LAYER FAILED"* ]] && pass "the status bar: CODE LAYER FAILED" || info "flash gone already [$(cd_flash)]"
screenshot "code-layer-error"
rm -f "$CD_DUMPF.drop"
assert_no_crash

# -- a runtime error the program does not trap: no QB64 "Continue?" dialog (DRAW runs
#    the job with QB64PE_NOPROMPT=Y), the layer fails with the error from its log --
hover 300 250; wait_for 0.3 "pointer on the canvas"
native_path "$CD_DIR/crash.draw.bas" > "$CD_DUMPF.drop"
wait_for 1.5 "drop crash.draw.bas"
cd_wait_idle 90 || fail "crash.draw.bas never finished (a dialog waiting?): $(cd_s)"
CL=$(grep '^CLAY ' "$CD_DUMPF" | grep ' crash.draw.bas|')
read -r _ _ CST _ <<< "$CL"
[[ "$CST" == 2 && "${CL#*|}" == *"Illegal function call"* ]] && pass "an untrapped runtime error: error state, [${CL#*|}], no dialog" || fail "crash layer [$CL]"
cd_running() { # a layer program of this DRAW (other tests run theirs beside it: told apart by the checkout in their environment)
    local p
    for p in $(pgrep -f "CODE/.*/layer\.ru[n]"); do
        [[ -r /proc/$p/environ ]] || { [[ -d /proc ]] || return 0; continue; }
        grep -qzF "$DRAW_ROOT" "/proc/$p/environ" 2>/dev/null && return 0
    done
    return 1
}
cd_running && fail "the program is still running (waiting on a dialog?)" || pass "the program ended"
rm -f "$CD_DUMPF.drop"
assert_no_crash

# -- its COMPILE LOG: the text viewer (GUI/TEXT-VIEW: <dump>.textview
#    TXV 1 lines longest top left rows cols w h), scrolled across, closed --
rm -f "$CD_DUMPF.textview"
cd_tv() { tr -d '\r' < "$CD_DUMPF.textview" 2>/dev/null; } # (PRINT # ends a line with CR LF)
cd_cmd "code layer show compile log"; wait_for 0.8 "the compile log"
read -r _ TO TN TL TT TLF TR TC TW TH _ <<< "$(cd_tv)"
[[ "$TO" == 1 && "${TN:-0}" -ge 3 ]] && pass "SHOW COMPILE LOG: the viewer, $TN lines (longest $TL)" || fail "no viewer [$(cd_tv)]"
screenshot "code-layer-compile-log"
if (( ${TL:-0} > ${TC:-0} )); then
    key Right; wait_for 0.4 "across"
    read -r _ _ _ _ _ TLF2 _ <<< "$(cd_tv)"
    (( ${TLF2:-0} > 0 )) && pass "Right: it scrolls across (column $(( TLF2 + 1 )))" || fail "Right did not scroll [$(cd_tv)]"
fi
key Escape
for _ in 1 2 3 4 5 6; do wait_for 0.5 "closed"; [[ "$(cd_tv)" == "TXV 0" ]] && break; done
[[ "$(cd_tv)" == "TXV 0" ]] && pass "Esc closes it" || fail "still open [$(cd_tv)]"

# -- Settings opens with a code layer current (its filter once took 2100 for an effect) --
rm -f "$CD_DUMPF.dialog"
cd_cmd "settings"; wait_for 1.0 "Settings"
[[ "$(cat "$CD_DUMPF.dialog" 2>/dev/null)" == "DLG 1 "* ]] && pass "Settings opens over a code layer" || fail "no Settings [$(cat "$CD_DUMPF.dialog" 2>/dev/null)] flash [$(cd_flash)]"
key Escape; wait_for 0.8 "Settings closed"
assert_no_crash

# -- the file dialogs: File > Open (Ctrl+O), Import Image, OPEN... (Alt+O) --
# (a folder with one program, '$DRAW:SIZE 48 32: Home picks it)
mkdir -p "$CD_DIR/dlg"
sed -e 's/^.\$DRAW:SIZE.*/'"'"'$DRAW:SIZE 48 32/' "$CD_DIR/green.draw.bas" > "$CD_DIR/dlg/wide.draw.bas"
cd_pick() { # the dialog is up: its folder, the one file, open it
    key ctrl+l; wait_for 0.4 "the path field"; type_text "$CD_DIR/dlg"; key Return; wait_for 0.8 "in dlg"
    key Home; wait_for 0.4 "wide.draw.bas selected"
    screenshot "code-layer-$1"; key Return; wait_for 1.5 "chosen"
}
cd_fresh() { draw_quit; draw_settle; rm -f "$CD_DUMPF"; DRAW_EXTRA_ARGS="--option CODE_QB64PE=$QB"; draw_launch 15; wait_for 1.0 "a fresh DRAW"; }

cd_fresh
park_mouse; key ctrl+o; wait_for 1.5 "the Open dialog"
cd_pick open-dialog
cd_wait_idle 90
read -r _ CW CH _ <<< "$(cd_line CANVAS)"
[[ "$CW $CH" == "48 32" && "$(cd_n_code)" == 1 && "$K_FILE" == "wide.draw.bas" && "$K_STATE" == 1 ]] \
    && pass "File > Open (Ctrl+O) wide.draw.bas: a new 48x32 picture, its code layer rendered" || fail "Ctrl+O: canvas ${CW}x$CH, $(cd_n_code) code layers, $(cd_s)"
cd_cmd "import image"; wait_for 0.5 "the Import dialog"
cd_pick import-dialog
cd_wait_idle 90
read -r _ CW CH _ <<< "$(cd_line CANVAS)"
[[ "$CW $CH" == "48 32" && "$(cd_n_code)" == 2 ]] && pass "Import Image wide.draw.bas: a second code layer in this picture" \
    || fail "import: canvas ${CW}x$CH, $(cd_n_code) code layers"
assert_no_crash

cd_fresh
park_mouse; key alt+o; wait_for 1.5 "the OPEN DRAW PROJECT dialog"
cd_pick open-project-dialog
cd_wait_idle 90
read -r _ CW CH _ <<< "$(cd_line CANVAS)"
[[ "$CW $CH" == "48 32" && "$(cd_n_code)" == 1 && "$K_STATE" == 1 ]] \
    && pass "File > OPEN... (Alt+O) wide.draw.bas: a new picture with its code layer" || fail "Alt+O: canvas ${CW}x$CH, $(cd_n_code) code layers, $(cd_s)"
assert_no_crash

draw_quit; draw_settle
if [[ "$CD_OLD_XDG_DATA" == __unset__ ]]; then unset XDG_DATA_HOME; else export XDG_DATA_HOME="$CD_OLD_XDG_DATA"; fi
unset DRAW_DATA_DIR
rm -rf "$CD_DIR"
DRAW_EXTRA_ARGS=""
# (no relaunch: the runner starts every test on a fresh DRAW)
info "=== Code layers: done ==="
