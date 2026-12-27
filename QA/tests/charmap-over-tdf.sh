#!/bin/bash
# =============================================================================
# charmap-over-tdf.sh - QA test: CHAR MAP with a TheDraw font picked opens the map and lets go of the
#   font (Rick 2026-12-24: "toggled it off, now it's gone and i can't rescue it"); picking one closes it
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== CHAR MAP over a TheDraw font ==="
face() { grep -m1 '^TMTDF ' "$DK_DUMP" | cut -d' ' -f2; }
pal() { dk_park; dk_settle; park_mouse; canvas_focus b; key question; wait_for 1.0 "palette"; type_text "$1"; wait_for 0.6 "filtered"; key Return; wait_for 2.0 "$1"; }
shut() { if dk_visible charmap; then fail "$1: the map shows"; screenshot "charmap-over-tdf-fail"; else pass "$1: no map"; fi; }
open_() { if dk_visible charmap; then pass "$1: the map shows"; else fail "$1: no map"; screenshot "charmap-over-tdf-fail"; fi; }
dk_begin
pal "Browse TheDraw"; key Return Return; wait_for 1.0 "a TDF face"; dk_park; dk_settle
F=$(face); [[ "$F" == -1 || -z "$F" ]] && fail "no TheDraw face: '$F'" || pass "a TheDraw face is picked ($F)"
shut "with the face"
pal "Toggle Character Map"; dk_park; dk_settle; open_ "toggled on"
is_off=$(face); [[ "$is_off" == -1 ]] && pass "the face is let go" || fail "still the face $is_off"
screenshot "charmap-over-tdf"
pal "Toggle Character Map"; dk_park; dk_settle; shut "toggled off"
pal "Browse TheDraw"; key Return Return; wait_for 1.0 "a TDF face"; dk_park; dk_settle; shut "the face again"
read -r X Y W H <<< "$(awk '$1 == "BTN" && $2 != "toolbox" && $5 == 2050 {print $(NF-3), $(NF-2), $(NF-1), $NF; exit}' "$DK_DUMP")"
[[ -n "$H" ]] && click $(( X + W / 2 )) $(( Y + H / 2 )) || fail "no toolbar button"
wait_for 1.0 "the toolbar button"; dk_park; dk_settle; open_ "the toolbar button"
# PETSCII takes no TheDraw face
pal "Browse TheDraw"; key Return Return; wait_for 1.0 "a TDF face"
key t; wait_for 0.6 "text tool"; dk_park; dk_settle
ctl() { read -r _ _ x y w <<< "$(grep -m1 "^TMBC $1 " "$DK_DUMP")"; click $(( x + w / 2 )) $(( y + 6 )); wait_for 0.8 "control $1"; dk_park; dk_settle; }
ctl 1; F=$(face); (( F >= 0 )) && pass "ANSI keeps the face ($F)" || fail "ANSI lost the face"
ctl 2; read -r _ x y w h <<< "$(grep -m1 '^TMBDD ' "$DK_DUMP")"; click $(( x + w / 2 )) $(( y + 1 + 2 * 12 + 6 )); wait_for 0.8 "PETSCII"; dk_park; dk_settle
[[ "$(face)" == -1 ]] && pass "PETSCII lets go of it" || fail "PETSCII kept the face $(face)"
pal "Browse TheDraw"; dk_park; dk_settle; key Return; wait_for 0.6 "Enter"; [[ "$(face)" == -1 ]] && pass "and opens no TheDraw list" || fail "a face on PETSCII"
screenshot "charmap-tdf-petscii"
assert_no_crash
