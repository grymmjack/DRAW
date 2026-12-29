#!/bin/bash
# =============================================================================
# code-layer-recover.sh — QA test: a code layer whose source file is gone, and
# its folder too (TOOLS/CODE-LAYER-RUN CLAY_edit_source / CLAY_read_chunk).
#
#   - a .draw saved with a code layer embeds its source (CODE_EMBED=AUTO); the
#     .DRAW.BAS and the folder it was in are then deleted
#   - the .draw opens: the layer renders from the embedded copy
#   - EDIT SOURCE writes that copy beside the .draw - never over another file of
#     that name (a decoy green.draw.bas is there: the copy is green-2.draw.bas) -,
#     notes it in <data>/CODE-LAYERS/RECOVERED.txt and marks the document changed
#   - the copy is edited, DRAW closes without saving, the .draw opens again: the
#     layer reads the edited copy (RECOVERED.txt), not the old embedded text, and
#     EDIT SOURCE opens that copy as it is (no green-3, the edit kept)
#
# The editor is `true` (Settings > CODE > TEXT EDITOR): EDIT SOURCE runs, nothing opens.
# The compiler: QB64-PE at ~/git/qb64pe/qb64pe; skipped when there is none.
# Dump: CLAYJ / CLAY, CANVAS w h <crop> <unsaved changes>, FLASH.
# Data goes to a scratch folder (DRAW_DATA_DIR): the trust + recovery lists are never the user's.
#
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
info "=== Code layers: a source gone with its folder ==="
CR_DUMPF="$DRAW_ROOT/QA/.dock-dump.txt"
CR_DIR="$(mktemp -d /tmp/draw-qa-recover-XXXXXX)"
mkdir -p "$CR_DIR/data/DRAW" "$CR_DIR/gone" "$CR_DIR/doc"

QB=""
for c in "${QB64PE:-}" "$HOME/git/qb64pe/qb64pe" "$(command -v qb64pe 2>/dev/null)"; do [[ -x "$c" ]] && { QB=$c; break; }; done
if [[ -z "$QB" ]]; then
    skip "no QB64-PE compiler on this machine"
    rm -rf "$CR_DIR"; return 0 2>/dev/null || exit 0
fi

cat > "$CR_DIR/gone/green.draw.bas" <<'EOF'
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
LINE (0, 0)-(DRAW_NUM#("W", 4), 2), _RGB32(255, 255, 0), BF
_SAVEIMAGE OUTPUT$, OUTPUT_IMAGE&, "PNG"
SYSTEM 0
'$INCLUDE:'DRAW-LAYER.BM'
EOF
cp "$DRAW_ROOT/ASSETS/CODE/DRAW-LAYER.BM" "$CR_DIR/gone/" # (goes with the folder: DRAW brings its own)

cr_line() { grep -m1 "^$1 " "$CR_DUMPF" 2>/dev/null; }
cr_settle() { { hover 300 250; wait_for 0.15 "render"; hover 305 252; wait_for 0.15 "render"; } >&2; }
cr_read() {
    cr_settle
    read -r _ J_STATE J_RENDERS _ <<< "$(cr_line CLAYJ)"
    read -r _ K_SLOT K_STATE K_BUSY _ <<< "$(cr_line CLAY)"
    K_FILE=$(cr_line CLAY | cut -d' ' -f8- | cut -d'|' -f1)
    read -r _ _ _ _ C_DIRTY _ <<< "$(cr_line CANVAS)"
}
cr_s() { echo "job ${J_STATE:-?} renders ${J_RENDERS:-?} | layer ${K_SLOT:-none} state ${K_STATE:-?} [$K_FILE] unsaved ${C_DIRTY:-?}"; }
cr_wait_idle() {
    local t=0
    while (( t < $1 * 2 )); do
        cr_read
        [[ "$J_STATE" == 0 && "${K_BUSY:-0}" == 0 ]] && return 0
        sleep 0.5; t=$(( t + 1 ))
    done
    return 1
}
cr_flash() { sed -n 's/^FLASH //p' "$CR_DUMPF" | head -1; }
cr_cmd() { # never type unless the palette is open: the query would go in as hotkeys
    local try ok=0
    for try in 1 2 3; do
        park_mouse; key question; wait_for 1.0 "Command palette"
        grep -q '^POPUP cmdpalette' "$CR_DUMPF" 2>/dev/null && { ok=1; break; }
        cr_settle; grep -q '^POPUP cmdpalette' "$CR_DUMPF" 2>/dev/null && { ok=1; break; }
    done
    (( ok )) || { info "no palette for '$1'"; return 1; }
    type_text "$1"; wait_for "$(awk -v n=${#1} 'BEGIN{printf "%.1f", 0.6 + n * 0.08}')" "Filtered"
    key Return; wait_for 1.0 "$1"
}
cr_open() { # the .draw, in a fresh DRAW
    draw_quit; draw_settle; rm -f "$CR_DUMPF"
    DRAW_EXTRA_ARGS="--option CODE_QB64PE=$QB --option CODE_EDITOR=true $CR_DIR/doc/pic.draw"
    draw_launch 15; wait_for 1.0 "DRAW up on pic.draw"
}

CR_OLD_XDG_DATA="${XDG_DATA_HOME-__unset__}"
export XDG_DATA_HOME="$CR_DIR/data"
export DRAW_DATA_DIR="$CR_DIR/data/DRAW"

# -- the .draw: a batch export renders the layer first (and trusts the source) --
( cd "$DRAW_ROOT" && timeout --foreground -k 5 180 "$DRAW_BIN" --config "$DRAW_ROOT/QA/DRAW.qa.cfg" --option "CODE_QB64PE=$QB" \
    "$CR_DIR/gone/green.draw.bas" --export "$CR_DIR/doc/pic.draw" </dev/null >"$CR_DIR/cli.txt" 2>&1 )
if [[ -s "$CR_DIR/doc/pic.draw" ]] && grep -qa drCd "$CR_DIR/doc/pic.draw"; then
    pass "pic.draw saved with its code layer (a drCd chunk)"
else
    fail "no pic.draw: $(tail -3 "$CR_DIR/cli.txt" | tr '\n' ' ')"
    rm -rf "$CR_DIR"; return 0 2>/dev/null || exit 0
fi
rm -rf "$CR_DIR/gone"
echo "' another program of the same name - never written over" > "$CR_DIR/doc/green.draw.bas"
DECOY=$(md5sum < "$CR_DIR/doc/green.draw.bas")

# -- opened: it renders from the embedded copy --
cr_open
assert_no_crash
cr_wait_idle 90 || fail "the render did not finish: $(cr_s)"
[[ -n "$K_SLOT" && "$K_STATE" == 1 && "$K_FILE" == "green.draw.bas" ]] \
    && pass "its file and folder gone: the layer renders from the embedded source" || fail "on open: $(cr_s) flash [$(cr_flash)]"
[[ "$C_DIRTY" == 0 ]] && pass "opened: no unsaved changes" || info "unsaved $C_DIRTY on open"

[[ "$(cr_line CLAY)" != *"not found"* ]] && pass "DRAW brought the DRAW-LAYER.BM it includes" || fail "its library is missing: $(cr_line CLAY)"

# -- EDIT SOURCE: the copy beside the .draw, a free name, noted, the document changed --
cr_cmd "code layer edit source"; cr_read
COPY="$CR_DIR/doc/green-2.draw.bas"
[[ -f "$COPY" ]] && grep -q "DRAW:LAYER" "$COPY" && pass "EDIT SOURCE wrote the embedded source beside the .draw: green-2.draw.bas" \
    || fail "no copy beside the .draw: $(ls "$CR_DIR/doc" | tr '\n' ' ') flash [$(cr_flash)]"
cmp -s "$CR_DIR/doc/DRAW-LAYER.BM" "$DRAW_ROOT/ASSETS/CODE/DRAW-LAYER.BM" && pass "the library it includes is beside the copy" || fail "no DRAW-LAYER.BM beside the copy"
[[ "$(md5sum < "$CR_DIR/doc/green.draw.bas")" == "$DECOY" ]] && pass "the other green.draw.bas there is untouched" || fail "the decoy was written over"
[[ "$(cr_flash)" == *"WRITTEN TO"*"green-2.draw.bas"* ]] && pass "the status bar names the copy" || info "flash [$(cr_flash)]"
RL=$(tr -d '\r' < "$CR_DIR/data/DRAW/CODE-LAYERS/RECOVERED.txt" 2>/dev/null)
# DRAW writes native paths: on Windows C:/Users/.../Temp/..., not Git Bash's /tmp/...
[[ "$RL" == *"$(native_path "$CR_DIR/gone/green.draw.bas")"$'\t'"$(native_path "$COPY")"* ]] && pass "RECOVERED.txt: the saved path -> the copy" || fail "RECOVERED.txt [$RL]"
[[ "$K_FILE" == "green-2.draw.bas" && "$C_DIRTY" == -1 ]] && pass "the layer's source is the copy now, the document has unsaved changes" \
    || fail "after EDIT SOURCE: $(cr_s)"
screenshot "code-layer-recover-edit"

# -- the copy edited, closed WITHOUT saving, opened again: the layer reads the copy --
sed -i 's/_RGB32(0, 160, 60), BF/_RGB32(200, 40, 40), BF \x27 EDITED/' "$COPY"
grep -q "EDITED" "$COPY" || fail "could not edit the copy"
cr_open
assert_no_crash
cr_wait_idle 90 || fail "the render did not finish: $(cr_s)"
[[ "$K_STATE" == 1 && "$K_FILE" == "green-2.draw.bas" ]] \
    && pass "reopened unsaved: the layer reads the edited copy (green-2.draw.bas), not the old embedded text" || fail "reopened: $(cr_s) flash [$(cr_flash)]"
cr_cmd "code layer edit source"; cr_read
[[ ! -e "$CR_DIR/doc/green-3.draw.bas" ]] && grep -q "EDITED" "$COPY" \
    && pass "EDIT SOURCE again: the same copy, the edit kept (nothing written over it)" \
    || fail "second EDIT SOURCE: $(ls "$CR_DIR/doc" | tr '\n' ' ') EDITED $(grep -c EDITED "$COPY")"
assert_no_crash

draw_quit; draw_settle
if [[ "$CR_OLD_XDG_DATA" == __unset__ ]]; then unset XDG_DATA_HOME; else export XDG_DATA_HOME="$CR_OLD_XDG_DATA"; fi
unset DRAW_DATA_DIR
rm -rf "$CR_DIR"
DRAW_EXTRA_ARGS=""
