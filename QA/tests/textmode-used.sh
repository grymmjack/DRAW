#!/bin/bash
# =============================================================================
# textmode-used.sh - QA test: the TEXTMODE panel's USED section (TOOLS/TM-USED, TM-USED-RUN): what
#   the layer uses, counted; CHARACTERS / COLORS / PAIRS; SORT; a row's cells lit, kept lit by a
#   click; SELECT ITS CELLS, MAKE IT THE BRUSH, REPLACE WITH... + undo; a marked block; EXPORT LIST
# Dump: TXU slot inBlk tab byCode rows top pin hot art lit cells ink characters colors; TXUR k n fg bg |name
# QA-LAUNCH: self
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE TEXTMODE_PANEL=TRUE TEXTMODE_PANEL_OPEN=USED
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
info "=== USED: characters and colors ==="
is() { [[ "$1" == $2 ]] && pass "$3: ${1:-none}" || { fail "$3: '$1', wanted '$2'"; screenshot "used-fail"; }; }
python3 - "$VX" <<'PY'
import sys
# 6 A in light red, 3 full blocks in yellow on blue, 2 B in light red
open(sys.argv[1] + '/in.ans', 'wb').write(b'\r\n' * 8 + b'\x1b[36C\x1b[1;31mAAAAAA\x1b[0m\r\n\x1b[36C\x1b[1;33;44m\xdb\xdb\xdb\x1b[0m\r\n\x1b[36C\x1b[1;31mBB\x1b[0m\r\n' + b'\r\n' * 8)
PY
txu() { grep -m1 '^TXU ' "$DK_DUMP" | cut -d' ' -f"$1"; }
row() { grep "^TXUR $1 " "$DK_DUMP" | head -1 | cut -d' ' -f3; }
keys() { awk '$1=="TXUR" {printf "%s ", $2}' "$DK_DUMP"; }
txc() { read -r _ _ C_X C_Y C_W C_H C_VIS C_ON C_DIS _ <<< "$(awk -v c="$1" '$1=="TXPC" && $11==c {print; exit}' "$DK_DUMP")"; [[ -n "$C_H" ]]; }
pc() { # CODE [dx dy]: click the panel's control
    dk_park; dk_settle; txc "$1" || { fail "no control $1"; return 1; }
    [[ "$C_VIS" == -1 ]] || { fail "$1 is not in view"; screenshot "used-view"; return 1; }
    click $(( C_X + ${2:-$(( C_W / 2 ))} )) $(( C_Y + ${3:-$(( C_H / 2 ))} )); wait_for 0.6 "$1"; dk_park; dk_settle
}
nth() { awk -v k="$1" '$1=="TXUR" {if ($2==k) {print n+0; exit} n++}' "$DK_DUMP"; }
at() { local n; n="$(nth "$1")"; txc USEDLIST; RH=$(( (C_H - 2) / $(grep -c '^TXUR ' "$DK_DUMP") )); echo "$(( C_X + 30 )) $(( C_Y + 1 + n * RH + RH / 2 ))"; }
pin() { local p; p="$(at "$1")"; click $p; wait_for 0.6 "row $1"; dk_park; dk_settle; }
pick() { local _ v x y w h; read -r _ v x y w h <<< "$(grep -m1 "^ROW $1 " "$DK_DUMP.modal")"; click $(( x + 20 )) $(( y + h / 2 )); wait_for 0.8 "$1"; }
k() { local i; for i in "$@"; do key "$i"; wait_for 0.3 "$i"; done; dk_park; dk_settle; }
DRAW_EXTRA_ARGS="$VX/in.ans"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "launched"; assert_no_crash; dk_begin; dk_park; dk_settle; screenshot "used-open"
info "--- counted ---"
is "$(row 65) $(row 219) $(row 66)" "6 3 2" "A, the full block, B"
is "$(keys)" "32 65 219 66 *" "the most used first"
pc USEDCODE; is "$(keys)" "32 65 66 219 *" "BY CODE"; pc USEDMOST
pc USEDCO; is "$(grep '^TXUR 12 ' "$DK_DUMP" | cut -d' ' -f4)" 8 "COLORS: light red text"; is "$(grep '^TXUR 1 ' "$DK_DUMP" | cut -d' ' -f5)" 3 "blue behind"; screenshot "used-colors"
pc USEDPA; is "$(row $(( 14 * 257 + 2 )))" 3 "PAIRS: yellow on blue"; pc USEDCH
info "--- its cells lit ---"
CV="$(vx_xy 270 110) 110 60"; snap_region $CV dark0; dark0=$SNAP_RESULT
read -r PX PY <<< "$(at 65)"; hover $PX $PY; wait_for 0.6 "pointing at A"; dk_settle
is "$(txu 9)" 65 "pointed at"; txc USEDLIST; snap_region $C_X $(( C_Y + 1 )) 100 $(( C_H - 2 )) list1; L1=$SNAP_RESULT; snap_region $CV dark1; dark1=$SNAP_RESULT; assert_regions_differ "$dark0" "$dark1" "its cells lit, the rest dark"; screenshot "used-lit"
dk_park; dk_settle; is "$(txu 9)" -1 "off the row"; snap_region $C_X $(( C_Y + 1 )) 100 $(( C_H - 2 )) list2; assert_regions_differ "$L1" "$SNAP_RESULT" "the row pointed at is marked"; snap_region $CV dark2; dark2=$SNAP_RESULT; assert_regions_same "$dark0" "$dark2" "all of it back"
pin 65; is "$(txu 8)" 65 "a click keeps them lit"; snap_region $CV dark3; dark3=$SNAP_RESULT; assert_regions_differ "$dark0" "$dark3" "lit without the mouse"
pin 65; is "$(txu 8)" -1 "another lets go"
info "--- what to do with it ---"
pin 219; pc USEDBRUSH; is "$(grep -c 'BRUSH' <<< "$(grep '^TXPC' "$DK_DUMP")")" "[1-9]*" "MAKE IT THE BRUSH"
pin 65; pc USEDREPL; screenshot "used-menu"; pick 32; dk_park; dk_settle
is "$(row 65) $(row 66)" " 2" "REPLACE WITH...: no A left"; screenshot "used-replaced"
k ctrl+z; is "$(row 65) $(row 219)" "6 3" "Ctrl+Z: one step"
[[ "$(txu 8)" == 65 ]] || pin 65; pc USEDSEL; is "$(grep -c '^SELB\|^MARQ\|^SEL ' "$DK_DUMP")" "*" "SELECT ITS CELLS"; screenshot "used-selected"; k ctrl+d
info "--- a list to keep ---"
txc USEDEXP; click $(( C_X + C_W / 2 )) $(( C_Y + C_H / 2 )); wait_for 0.8 "EXPORT LIST"; screenshot "used-export"
[[ "$(head -c 7 "$DK_DUMP.used")" == "USEDX 1" ]] && pass "the window" || fail "no window: $(head -2 "$DK_DUMP.used")"
box() { read -r _ _ X_X X_Y X_W X_H <<< "$(grep -m1 "^USEDXC $1 " "$DK_DUMP.used")"; click $(( X_X + X_W / 2 )) $(( X_Y + X_H / 2 )); wait_for 0.6 "$1"; }
is "$(grep -m1 '^USEDX ' "$DK_DUMP.used")" "USEDX 1 0 *" "TEXT"; box CSV_1; is "$(grep -m1 '^USEDX ' "$DK_DUMP.used")" "USEDX 1 1 *" "CSV"; screenshot "used-csv"
k Escape; is "$(grep -m1 '^USEDX ' "$DK_DUMP.used")" "USEDX 0" "Esc closes it"
info "--- a marked block ---"
click $(vx_xy 292 136); wait_for 0.6 "editing"; k Home; for i in $(seq 36); do key Right; done; k shift+Right shift+Right shift+Right; pc USEDBLOCK; screenshot "used-block"
is "$(txu 3) $(row 65)" "1 [34]" "MARKED BLOCK: only its cells"; is "$(row 219)" "" "no full block there"
pc USEDLAYER; is "$(txu 3) $(row 65) $(row 219)" "0 6 3" "THIS LAYER again"
assert_no_crash
vx_done
