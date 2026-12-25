#!/bin/bash
# =============================================================================
# new-image-save-over.sh — SAVE over a SYSTEMS tile in the NEW IMAGE dialog
# (R4-98, Rick 2026-12-09: "open and overwrite/tweak systems and QB ... presets
# with GUI and just save over them (maybe with a warning)").
#
# GUI/NEW-IMAGE NEWIMG_save_over% / NEWIMG_nip_overwrite%: with a SYSTEMS / QB
# tile loaded and its name left as it is, SAVE asks SAVE OVER / SAVE AS MINE /
# CANCEL. SAVE OVER rewrites the tile's .nip in place: NAME / SHORT / NOTE /
# ICON, comments and line order stay; the canvas keys take the dialog's values;
# the setup is the tile's own options plus the ones changed.
#
#   APPLE ][ LORES (03-APPLE-II-LORES.nip - put back when the test ends):
#   - CANCEL: the file untouched
#   - SAVE OVER: WIDTH, CHECKER, PIXEL_GRID changed; everything else as it was
#   - the tile loads the new values
#   - SAVE AS MINE: a USER preset, the shipped file untouched
#   - another name typed: a USER preset with no question
#
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== NEW IMAGE: SAVE over a SYSTEMS preset ==="

SO_F="$DRAW_ROOT/ASSETS/PRESETS/NEW-IMAGE/SYSTEMS/03-APPLE-II-LORES.nip"
SO_DIR="/tmp/draw-qa-saveover-$$"
SO_PRESETS="$SO_DIR/data/DRAW/NEW-IMAGE-PRESETS"
mkdir -p "$SO_PRESETS"
cp -- "$SO_F" "$SO_DIR/orig.nip"
so_restore() { [[ -f "$SO_DIR/orig.nip" ]] && cp -- "$SO_DIR/orig.nip" "$SO_F"; }
trap so_restore EXIT
SO_OLD_XDG_DATA="${XDG_DATA_HOME-__unset__}"
export XDG_DATA_HOME="$SO_DIR/data"
export DRAW_DATA_DIR="$SO_DIR/data/DRAW"
command -v cygpath >/dev/null && DRAW_DATA_DIR=$(cygpath -w "$DRAW_DATA_DIR")
draw_quit; draw_settle
draw_launch 15
wait_for 1.2 "DRAW up with a scratch data folder"
NI_F="$DK_DUMP.newimg"

ni_read() { read -r _ NI_OPEN _ <<< "$(grep -m1 '^NEWIMG ' "$NI_F" 2>/dev/null)"; }
ni_xy() {
    ni_reveal "$1"
    local l; l=$(grep -m1 "^NEWIMGC $1 " "$NI_F" 2>/dev/null)
    read -r _ _ cx cy cw ch <<< "$l"
    NX=$(( ${cx:-0} + ${cw:-0} / 2 )); NY=$(( ${cy:-0} + ${ch:-0} / 2 ))
}
ni_click() { ni_xy "$1"; click "$NX" "$NY"; wait_for 0.35 "click $1"; ni_read; }
ni_open() {
    local t; rm -f "$NI_F"; key ctrl+n; wait_for 1.0 "File > New"
    for t in 1 2 3 4 5 6 7 8 9 10 11 12; do ni_read; [[ "$NI_OPEN" == 1 ]] && break; wait_for 0.5 "dialog dump"; done
    wait_for 0.2 "settle"; ni_read
}
ni_type() { # FIELD TEXT
    ni_xy "$1"; click "$NX" "$NY"; wait_for 0.25 "focus $1"
    key End; key BackSpace BackSpace BackSpace BackSpace BackSpace BackSpace BackSpace BackSpace BackSpace BackSpace BackSpace BackSpace BackSpace BackSpace BackSpace BackSpace
    type_text "$2"; wait_for 0.3 "typed $2"; ni_read
}
no_get() { grep -m1 '^NEWIMGO ' "$NI_F" 2>/dev/null | tr '|' '\n' | grep -m1 "^$1=.*\*\$" | sed "s/^$1=//; s/\*\$//"; }
so_tile() { # load the APPLE ][ LORES tile
    local i
    ni_click TAB1
    i=$(grep -m1 '^NEWIMGT ' "$NI_F" | sed 's/^[^|]*//' | tr '|' '\n' | sed '1d' | grep -n -x -F 'APPLE ][ LORES' | head -1 | cut -d: -f1)
    [[ -n "$i" ]] || { fail "no APPLE ][ LORES tile: $(grep -m1 '^NEWIMGT ' "$NI_F")"; return 1; }
    ni_click "LT$i"
}
so_val() { grep -m1 "^$1=" "$SO_F" | sed "s/^$1=//"; }
so_keep() { # the lines that must not change: everything but WIDTH / CHECKER / PIXEL_GRID
    grep -v -E '^(WIDTH|CHECKER|PIXEL_GRID)=' "$1"
}

ni_open
so_tile || { key Escape; draw_quit; exit 0; }
ni_click OPT:CHECKER; ni_click OPT:PIXEL_GRID
SO_C=$(no_get CHECKER); SO_P=$(no_get PIXEL_GRID)
ni_type WIDTH 96; key Tab; wait_for 0.3 "Tab"
[[ -n "$SO_C" && -n "$SO_P" ]] && pass "APPLE ][ LORES loaded; CHECKS $SO_C, PIXEL GRID $SO_P, WIDTH 96 set in the dialog" || fail "dialog: $(grep '^NEWIMGO' "$NI_F")"

# --- CANCEL ---
ni_click SAVE; wait_for 0.8 "the question"
screenshot "new-image-save-over-question"
key Escape; wait_for 0.6 "cancel"; ni_read
cmp -s "$SO_F" "$SO_DIR/orig.nip" && [[ "$NI_OPEN" == 1 ]] && pass "CANCEL: the shipped file untouched, the dialog still up" || fail "cancel: open $NI_OPEN / $(diff "$SO_DIR/orig.nip" "$SO_F" | head -5)"

# --- SAVE OVER ---
ni_click SAVE; wait_for 0.8 "the question"
key Return; wait_for 0.8 "saved over"; ni_read
if [[ "$(so_val WIDTH) $(so_val CHECKER) $(so_val PIXEL_GRID)" == "96 $SO_C $SO_P" ]]; then
    pass "SAVE OVER: WIDTH=96 CHECKER=$SO_C PIXEL_GRID=$SO_P written into the shipped file"
else
    fail "save over: WIDTH=$(so_val WIDTH) CHECKER=$(so_val CHECKER) PIXEL_GRID=$(so_val PIXEL_GRID) / $(tr '\n' ' ' < "$SO_F")"
fi
if diff <(so_keep "$SO_DIR/orig.nip") <(so_keep "$SO_F") >/dev/null; then
    pass "... every other line as it was (NAME / SHORT / NOTE / ICON, comments, the tile's own options, order)"
else
    fail "other lines changed: $(diff <(so_keep "$SO_DIR/orig.nip") <(so_keep "$SO_F") | head -8 | tr '\n' ' ')"
fi
SO_ADD=$(( 2 - $(grep -cE '^(CHECKER|PIXEL_GRID)=' "$SO_DIR/orig.nip" || true) )) # (the shipped tile may have them)
[[ $(wc -l < "$SO_F") -eq $(( $(wc -l < "$SO_DIR/orig.nip") + SO_ADD )) ]] && pass "... CHECKER and PIXEL_GRID once each, nothing else added" || fail "lines: $(wc -l < "$SO_DIR/orig.nip") -> $(wc -l < "$SO_F")"

# --- the tile loads the new values ---
ni_click TAB0; so_tile
[[ "$(no_get CHECKER) $(no_get PIXEL_GRID)" == "$SO_C $SO_P" ]] && pass "the tile now loads CHECKS $SO_C / PIXEL GRID $SO_P" || fail "reload: $(grep '^NEWIMGO' "$NI_F")"

# --- SAVE AS MINE ---
cp -- "$SO_F" "$SO_DIR/saved.nip"
ni_click SAVE; wait_for 0.8 "the question"
key Tab; wait_for 0.2 "SAVE AS MINE"; key Return; wait_for 0.8 "saved as mine"
SO_MINE=$(find "$SO_PRESETS" -name '*.nip' | head -1)
[[ -n "$SO_MINE" ]] && cmp -s "$SO_F" "$SO_DIR/saved.nip" && pass "SAVE AS MINE: a USER preset ($(basename "$SO_MINE")), the shipped file untouched" || fail "save as mine: [$SO_MINE] $(command ls "$SO_PRESETS")"
grep -q "^CHECKER=$SO_C\$" "$SO_MINE" 2>/dev/null && pass "... with the setup" || fail "mine: $(tr '\n' ' ' < "$SO_MINE" 2>/dev/null)"

# --- another name: a USER preset, no question ---
ni_type NAME "QA APPLE MINE"; wait_for 0.2 "named"
ni_click SAVE; wait_for 0.8 "saved"; ni_read
[[ -f "$SO_PRESETS/QA APPLE MINE.nip" && "$NI_OPEN" == 1 ]] && cmp -s "$SO_F" "$SO_DIR/saved.nip" && pass "a new name: saved as a USER preset, no question, the shipped file untouched" || fail "renamed save: open $NI_OPEN / $(command ls "$SO_PRESETS")"
key Escape; wait_for 0.6 "close the dialog"
assert_no_crash

draw_quit; draw_settle
so_restore
cmp -s "$SO_F" "$SO_DIR/orig.nip" && pass "the shipped preset put back" || fail "the shipped preset was not put back: $SO_F"
trap - EXIT
if [[ "$SO_OLD_XDG_DATA" == __unset__ ]]; then unset XDG_DATA_HOME; else export XDG_DATA_HOME="$SO_OLD_XDG_DATA"; fi
unset DRAW_DATA_DIR
rm -rf -- "${SO_DIR:?}" "$NI_F"
# (no relaunch: the runner starts every test on a fresh DRAW)
info "=== NEW IMAGE: save over: done ==="
