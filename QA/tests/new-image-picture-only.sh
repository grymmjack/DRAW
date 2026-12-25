#!/bin/bash
# =============================================================================
# new-image-picture-only.sh — a NEW IMAGE preset's setup lasts for its picture
# only (R4-97, Rick 2026-12-09: "make the preset settings apply only to that
# picture - that was always my intention anyway").
#
# GUI/NEW-IMAGE-OPTS NIO_ovl_*: NIO_apply's options hold while that picture is
# open; DRAW.cfg keeps the user's own values (NIO_ovl_cfg_fix in CONFIG_save);
# the next document made puts each option back.
#
#   preset "QA Pic" sets the opposite of the live CHECKER / PIXEL_GRID / CRT and
#   ANGLE_SNAP=PX (or 45 when PX is live):
#   - OK: all four applied (the dock dump's NEWSET line)
#   - DRAW.cfg keeps TRANSPARENCY_SHOW / CRT_ENABLED / ANGLE_SNAP_PIXEL_ART as they were
#   - the next New (a COMMON tile, no setup): all four back as they were
#   - the preset again, then quit and start DRAW: DRAW.cfg and the live values as they were
#
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== NEW IMAGE: a preset's setup is for its picture only ==="

NP_DIR="/tmp/draw-qa-newpic-$$"
NP_PRESETS="$NP_DIR/data/DRAW/NEW-IMAGE-PRESETS"
mkdir -p "$NP_PRESETS"
NP_OLD_XDG_DATA="${XDG_DATA_HOME-__unset__}"
export XDG_DATA_HOME="$NP_DIR/data"
export DRAW_DATA_DIR="$NP_DIR/data/DRAW" # (every OS: XDG_DATA_HOME is Linux-only)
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
ni_preset() { # NAME: pick it from the PRESET list
    local r; ni_click LIST
    r=$(grep -m1 '^NEWIMGL ' "$NI_F" | sed 's/^[^|]*//' | tr '|' '\n' | sed '1d' | grep -n -x -F "$1" | cut -d: -f1)
    ni_click "ROW${r:-0}"
}
ns_get() {
    { hover 300 250; wait_for 0.15 "render"; hover 303 251; wait_for 0.25 "render"; } >&2
    grep -m1 '^NEWSET ' "$DK_DUMP" 2>/dev/null | tr '|' '\n' | grep -m1 "^$1=" | sed "s/^$1=//"
}
np_live() { echo "$(ns_get CHECKER) $(ns_get PIXEL_GRID) $(ns_get CRT) $(ns_get ANGLE_SNAP)"; }
np_cfg() { echo "$(grep -m1 '^TRANSPARENCY_SHOW=' "$QA_CFG" 2>/dev/null) $(grep -m1 '^CRT_ENABLED=' "$QA_CFG" 2>/dev/null) $(grep -m1 '^ANGLE_SNAP_PIXEL_ART=' "$QA_CFG" 2>/dev/null)"; }

NP_L0=$(np_live); NP_C0=$(np_cfg)
read -r c0 p0 r0 a0 <<< "$NP_L0"
a1=PX; [[ "$a0" == PX ]] && a1=45
NP_L1="$(( 1 - ${c0:-1} )) $(( 1 - ${p0:-1} )) $(( 1 - ${r0:-0} )) $a1"
info "live: $NP_L0 / DRAW.cfg: $NP_C0 / the preset: $NP_L1"
printf "WIDTH=40\nHEIGHT=30\nCHECKER=%s\nPIXEL_GRID=%s\nCRT=%s\nANGLE_SNAP=%s\n" $NP_L1 > "$NP_PRESETS/QA Pic.nip"

# --- the preset: applied, DRAW.cfg untouched ---
ni_open; ni_preset "QA Pic"; ni_click OK
[[ "$(np_live)" == "$NP_L1" ]] && pass "the preset's setup applied ($NP_L1)" || fail "applied: $(np_live), wanted $NP_L1"
[[ "$(np_cfg)" == "$NP_C0" ]] && pass "DRAW.cfg keeps the user's own values ($NP_C0)" || fail "DRAW.cfg: $(np_cfg), wanted $NP_C0"
screenshot "new-image-picture-only-preset"

# --- the next picture (a COMMON tile: no setup of its own): all back ---
ni_open; ni_click TAB0; ni_click TILE6; ni_click OK # (320 x 240: the sprite tiles 1-4 set up their own overlays)
[[ "$(np_live)" == "$NP_L0" ]] && pass "the next New puts the setup back ($NP_L0)" || fail "after the next New: $(np_live), wanted $NP_L0"
[[ "$(np_cfg)" == "$NP_C0" ]] && pass "... DRAW.cfg still $NP_C0" || fail "DRAW.cfg after: $(np_cfg)"
assert_no_crash

# --- the preset again, then quit with it open: DRAW starts as the user left it ---
ni_open; ni_preset "QA Pic"; ni_click OK
[[ "$(np_live)" == "$NP_L1" ]] && pass "the preset again" || fail "again: $(np_live)"
draw_quit; draw_settle
[[ "$(np_cfg)" == "$NP_C0" ]] && pass "quit with that picture open: DRAW.cfg $NP_C0" || fail "DRAW.cfg after quit: $(np_cfg), wanted $NP_C0"
draw_launch 15
wait_for 1.2 "DRAW again"
[[ "$(np_live)" == "$NP_L0" ]] && pass "DRAW starts with the user's own setup ($NP_L0)" || fail "after restart: $(np_live), wanted $NP_L0"
assert_no_crash

draw_quit; draw_settle
if [[ "$NP_OLD_XDG_DATA" == __unset__ ]]; then unset XDG_DATA_HOME; else export XDG_DATA_HOME="$NP_OLD_XDG_DATA"; fi
unset DRAW_DATA_DIR
rm -rf -- "${NP_DIR:?}" "$NI_F"
# (no relaunch: the runner starts every test on a fresh DRAW)
info "=== NEW IMAGE: picture only: done ==="
