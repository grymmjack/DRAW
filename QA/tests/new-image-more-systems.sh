#!/bin/bash
# =============================================================================
# new-image-more-systems.sh - QA test: the machines, engines and terminals added 2026-12-25
#   1. every SYSTEMS preset has its picture (up to 32 x 32) and a palette DRAW knows
#   2. each new one makes its document (--new NAME), and SIXEL / UTF-8 ANSI write their file
#   3. EXPORT opens on SIXEL with its format; a machine whose files are not written yet has none
# QA-TIMEOUT: 240
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt VIEWPORT_ZOOM=1
# QA-LAUNCH: self
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
info "=== NEW IMAGE: more systems ==="
is() { [[ "$1" == $2 ]] && pass "$3: ${1:-none}" || { fail "$3: '$1', wanted '$2'"; screenshot "more-systems-fail"; }; }
SYS="$DRAW_ROOT/ASSETS/PRESETS/NEW-IMAGE/SYSTEMS"; PICS="$DRAW_ROOT/ASSETS/THEMES/DEFAULT/IMAGES/NEW-IMAGE/SYSTEMS"

BAD=""; N=0
for f in "$SYS"/*.nip; do
    N=$((N + 1)); ic="$(grep -m1 '^ICON=' "$f" | cut -d= -f2- | tr -d '\r')"; pl="$(grep -m1 '^PALETTE=' "$f" | cut -d= -f2- | tr -d '\r')"
    if [[ -z "$ic" || ! -f "$PICS/$ic.png" ]]; then BAD+=" [${f##*/}: no picture '$ic']"
    else read -r w h <<< "$(magick identify -format '%w %h' "$PICS/$ic.png")"; (( w <= 32 && h <= 32 )) || BAD+=" [$ic: $w x $h]"; fi
    [[ -z "$pl" ]] || { [[ -f "$DRAW_ROOT/ASSETS/PALETTES/$pl.GPL" ]] && grep -qF "\"$pl\"" "$DRAW_ROOT/GUI/PALETTE-LOADER.BM"; } || BAD+=" [${f##*/}: palette '$pl']"
done
is "$BAD" "" "all $N presets: a picture and a palette (what is missing)"

make() { # NAME W H
    vx_run m --new "$1" --export "$VX/m.png"; is "$(magick identify -format '%w %h' "$VX/m.png" 2>/dev/null)" "$2 $3" "$1"; rm -f "$VX/m.png"; }
make "SIXEL" 640 480; make "UTF-8 ANSI" 640 400
make "ATARI TT" 320 480; make "ATARI FALCON" 640 480; make "ACORN ARCHIMEDES" 320 256; make "C=128 80 COLUMNS" 640 200
make "TRS-80 MODEL I" 128 48; make "MINITEL" 320 250; make "TIMEX 2048" 256 192; make "SAM COUPE" 256 192; make "ZX81" 64 48
make "AMSTRAD PLUS" 320 200; make "ORIC ATMOS" 240 200; make "THOMSON MO5" 320 200; make "PC-98" 640 400; make "SHARP X68000" 512 512
make "SEGA MASTER SYSTEM" 256 192; make "COLECOVISION" 256 192; make "SIERRA AGI" 320 168; make "SIERRA SCI" 320 190; make "LUCASARTS SCUMM" 320 200
vx_run s --new "SIXEL" --export "$VX/s.six"; [[ "$(head -c 2 "$VX/s.six" | od -An -tx1 | tr -d ' ')" == 1b50 ]] && pass "a .six file" || fail "no sixel: $(vx_said s)"
vx_run u --new "UTF-8 ANSI" --export "$VX/u.utf8ans"; [[ -s "$VX/u.utf8ans" ]] && pass "a .utf8ans file" || fail "no UTF-8 ANSI: $(vx_said u)"

info "--- EXPORT ---"
XD="$VX_DUMP.export"; rm -f "$XD"
fld() { grep -m1 "^EXPD 1 " "$XD" | cut -d'|' -f$1; }
exp() { # FILE: a document of that preset, EXPORT open
    draw_quit; draw_settle; rm -f "$VX_DUMP" "$XD"
    ln -sf "$1" "$VX/sys.nip"; DRAW_EXTRA_ARGS="--new $VX/sys.nip"; draw_launch 15; DRAW_EXTRA_ARGS=""; wait_for 1.2 "launched"
    park_mouse; key Escape; wait_for 0.5 "no typing"; key alt+shift+e; wait_real 1.4 "EXPORT"; }
exp "$SYS/02D-SIXEL.nip"; is "$(fld 2) $(fld 3)" "SIXEL SIXEL" "a SIXEL document: EXPORT is on its format"; screenshot "export-sixel"; key Escape; wait_for 0.6 "cancel"
exp "$SYS/02C-UTF8-ANSI.nip"; is "$(fld 2) $(fld 3)" "UTF-8 ANSI UTF8ANS" "a UTF-8 ANSI document"; key Escape; wait_for 0.6 "cancel"
exp "$SYS/31C-X68000.nip"; is "$(fld 2) $(fld 3)" "SHARP X68000 X68-MAG" "X68000: EXPORT is on its own format"
read -r _ _ x y w h _ <<< "$(grep -m1 '^EXPDB TAB_SYSTEMS ' "$XD")"; click $((x + w / 2)) $((y + h / 2)); wait_real 0.6 "SYSTEMS"; is "$(grep '^EXPDT' "$XD" | grep -c '|SHARP X68000$')" 1 "X68000: a tile"; screenshot "export-x68000"; key Escape; wait_for 0.6 "cancel"
assert_no_crash
vx_done
