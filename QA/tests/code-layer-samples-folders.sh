#!/bin/bash
# =============================================================================
# code-layer-samples-folders.sh — QA test: the code-layer samples in the folders
# of SAMPLES/CODE-LAYERS (LEARN/, DEBUG/, UI/, TUTORIAL/) render inside DRAW, and
# the forms of a few of them load with their factory presets (Rick 2026-12-15:
# presets, "debugging and learning", "UX design" layers, "a from-scratch tutorial").
#
#  1. every NAME.draw.bas in those folders, on a copy: a batch --export to PNG
#     compiles and runs it - no CLAY_job_fail in DRAW's log, a PNG of the size its
#     '$DRAW:SIZE asks, with something drawn on it (not one colour, not all clear)
#  2. one sample per folder opened in DRAW (a .draw from a batch export): its form
#     shows (LPP ... -1, LPPV values), no note under it (LPPN / LPPM), the presets
#     folder is its form id (LPPP) and holds every factory preset, the bar counts them
#
# The top folder's samples are code-layer-samples.sh; factory presets in depth are
# code-layer-factory-presets.sh. CS_ONLY="UI-BUTTON STEP6" limits part 1 to those.
# The compiler: QB64-PE at ~/git/qb64pe/qb64pe (else on PATH); skipped without one.
#
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt LAYER_PROPS_PANEL=TRUE TOOLTIPS_DISABLED=TRUE
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
info "=== Code layers: the samples in LEARN / DEBUG / UI / TUTORIAL ==="
CF_DUMPF="$DRAW_ROOT/QA/.dock-dump.txt"
CF_DIR="$(mktemp -d /tmp/draw-qa-samplesf-XXXXXX)"
mkdir -p "$CF_DIR/data/DRAW" "$CF_DIR/png"
cp -r "$DRAW_ROOT/SAMPLES/CODE-LAYERS" "$CF_DIR/doc"
FACTORY="$DRAW_ROOT/ASSETS/PRESETS/CODE-LAYERS"

QB=""
for c in "${QB64PE:-}" "$HOME/git/qb64pe/qb64pe" "$(command -v qb64pe 2>/dev/null)"; do [[ -x "$c" ]] && { QB=$c; break; }; done
if [[ -z "$QB" ]]; then
    skip "no QB64-PE compiler on this machine"
    rm -rf "$CF_DIR"; return 0 2>/dev/null || exit 0
fi
MAGICK=$(command -v magick || command -v convert)

cf_line() { grep -m1 "^$1 " "$CF_DUMPF" 2>/dev/null; }
cf_settle() { { hover 300 250; wait_for 0.15 "render"; hover 305 252; wait_for 0.15 "render"; } >&2; }
cf_idle() { # SECS - until no job runs
    local t=0 j b
    while (( t < $1 * 2 )); do
        cf_settle
        read -r _ j _ <<< "$(cf_line CLAYJ)"
        read -r _ _ _ b _ <<< "$(cf_line CLAY)"
        [[ "$j" == 0 && "${b:-0}" == 0 ]] && return 0
        sleep 0.5; t=$(( t + 1 ))
    done
    return 1
}
cf_export() { # SRC OUT LOG - a batch export with DRAW's log on the console
    ( cd "$DRAW_ROOT" && QB64PE_LOG_HANDLERS=console QB64PE_LOG_SCOPES=qb64 QB64PE_LOG_LEVEL=0 \
        timeout --foreground -k 5 300 "$DRAW_BIN" --config "$DRAW_ROOT/QA/DRAW.qa.cfg" --option "CODE_QB64PE=$QB" \
        "$1" --export "$2" </dev/null >"$3" 2>&1 )
}

CF_OLD_XDG_DATA="${XDG_DATA_HOME-__unset__}"
export XDG_DATA_HOME="$CF_DIR/data"
export DRAW_DATA_DIR="$CF_DIR/data/DRAW"
draw_quit; draw_settle

# -- 1. every sample renders --
for SRC in "$CF_DIR"/doc/{LEARN,DEBUG,UI,TUTORIAL}/*.draw.bas; do
    N=$(basename "$SRC" .draw.bas)
    if [[ -n "${CS_ONLY:-}" && " $CS_ONLY " != *" $N "* ]]; then continue; fi
    F=$(basename "$(dirname "$SRC")")/$N
    OUT="$CF_DIR/png/$N.png"; LOG="$CF_DIR/png/$N-cli.txt"
    cf_export "$SRC" "$OUT" "$LOG"
    if grep -q "CLAY_job_fail" "$LOG"; then
        fail "$F: the code layer failed: $(grep -m1 CLAY_job_fail "$LOG" | sed 's/.*CLAY_job_fail: //' | cut -c1-200)"
        continue
    fi
    if [[ ! -s "$OUT" ]]; then fail "$F: no PNG from the export: $(tail -3 "$LOG" | tr '\n' ' ' | cut -c1-200)"; continue; fi
    read -r WANT_W WANT_H <<< "$(sed -n "s/^'\$DRAW:SIZE[[:space:]]\+\([0-9]\+\)[[:space:]]\+\([0-9]\+\).*/\1 \2/p" "$SRC" | head -1)"
    read -r W H COLORS ALPHA <<< "$("$MAGICK" "$OUT" -format "%w %h %k %[fx:maxima.a]\n" info: 2>/dev/null | head -1)"
    if [[ -n "$WANT_W" && ( "$W" != "$WANT_W" || "$H" != "$WANT_H" ) ]]; then
        fail "$F: ${W}x$H, its '\$DRAW:SIZE says ${WANT_W}x$WANT_H"
    elif (( ${COLORS:-0} < 2 )) || [[ "$ALPHA" == 0 ]]; then
        fail "$F: nothing drawn (${COLORS:-?} colours, alpha max ${ALPHA:-?})"
    else
        pass "$F: rendered ${W}x$H, $COLORS colours"
    fi
done

# -- 2. one per folder: the form, its presets --
for F in TUTORIAL/STEP6 UI/UI-DIALOG LEARN/07-TEXT DEBUG/DEBUG-RULER; do
    N=$(basename "$F"); SRC="$CF_DIR/doc/$F.draw.bas"; DOC="$CF_DIR/doc/$F.draw"
    draw_quit; draw_settle
    cf_export "$SRC" "$DOC" "$CF_DIR/$N-draw.txt"
    if [[ ! -s "$DOC" ]] || ! grep -qa drCd "$DOC"; then
        fail "$F: no .draw from the export: $(tail -3 "$CF_DIR/$N-draw.txt" | tr '\n' ' ' | cut -c1-200)"
        continue
    fi
    rm -f "$CF_DUMPF"
    DRAW_EXTRA_ARGS="--option CODE_QB64PE=$QB $DOC"
    draw_launch 15; wait_for 1.0 "DRAW up on $N.draw"
    assert_no_crash
    cf_idle 90 || fail "$F: not idle after opening: [$(cf_line CLAYJ)] [$(cf_line CLAY)]"
    V=$(grep -c '^LPPV ' "$CF_DUMPF")
    L=$(cf_line LPP)
    if [[ "$L" == "LPP -1 "*" -1 "* && "$V" -gt 0 ]]; then pass "$F: its form shows, $V values"; else fail "$F: no form [$L] [$(cf_line LPPM)]"; fi
    NOTE="$(cf_line LPPN)$(cf_line LPPM)"
    [[ -z "$NOTE" ]] && pass "$F: no note under the form" || fail "$F: $NOTE"
    PKEY=$(cf_line LPPP | cut -d' ' -f2)
    NF=$(ls "$FACTORY/$PKEY"/*.uxp 2>/dev/null | wc -l)
    NS=$(ls "$CF_DIR/data/DRAW/CODE-LAYERS/PRESETS/$PKEY"/*.uxp 2>/dev/null | wc -l)
    # LPPC <preset name> <amount> <count> <dropdown>: the count = the second of the first two numbers in a row
    NP=$(cf_line LPPC | awk '{ for (i = 3; i < NF; i++) if ($i ~ /^[0-9]+$/ && $(i+1) ~ /^[0-9]+$/) { print $(i+1); exit } }')
    if [[ -n "$PKEY" ]] && (( NF >= 3 && NS == NF )) && [[ "$NP" == "$NF" ]]; then
        pass "$F: form $PKEY, its $NF factory presets copied in and counted"
    else
        fail "$F: form '$PKEY': factory $NF, copied $NS, the bar counts '$NP' [$(cf_line LPPC)]"
    fi
    screenshot "code-layer-samples-folders-$N"
done
assert_no_crash

draw_quit; draw_settle
if [[ "$CF_OLD_XDG_DATA" == __unset__ ]]; then unset XDG_DATA_HOME; else export XDG_DATA_HOME="$CF_OLD_XDG_DATA"; fi
unset DRAW_DATA_DIR
DRAW_EXTRA_ARGS=""
rm -rf "$CF_DIR"
info "=== Code layers: the samples in the folders done ==="
