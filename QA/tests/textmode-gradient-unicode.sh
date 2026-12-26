#!/bin/bash
# =============================================================================
# textmode-gradient-unicode.sh - QA test: the TEXTMODE gradient's RECOLOR and SHADE on a UNICODE layer
#   (TOOLS/TM-GRAD-RUN: TGRX_recolor, TGRX_shade): a character of a page keeps its page - it became the
#   character with that number on page 0 -, a shade still steps up, undo gives all of it back
# Dump: TMUR row |codepoints in hex; TGRX ... mode
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_PANEL=TRUE TEXTMODE_PANEL_TAB=FILL TEXTMODE_GRADIENT=SHAPE=LI
# QA-DISPLAY-SCALE: 2
# QA-LAUNCH: self
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
source "$DRAW_ROOT/QA/textmode-panel-lib.sh"
info "=== TEXTMODE GRADIENT, UNICODE ==="
python3 - "$VX/in.utf8ans" <<'PY'
import sys
L = ['\U0001FB00\U0001FB3B\u2598\u28FF\U0001CD00' * 8, '\u2591' * 40, '\u2500\u253C\u2580\u2588' * 10]
open(sys.argv[1], 'w', encoding='utf-8', newline='\n').write('\n'.join('\x1b[38;2;200;90;20m' + l + '\x1b[0m' for l in L) + '\n')
PY
rowu() { sed -n "s/^TMUR $1 |//p" "$DK_DUMP" | head -1; }
all() { dk_park; dk_settle; grep '^TMUR ' "$DK_DUMP"; }
DRAW_EXTRA_ARGS="$VX/in.utf8ans"; draw_launch 15; DRAW_EXTRA_ARGS=""; wait_for 1.5 "launched"; assert_no_crash
dk_begin; key t; wait_for 0.6 "the Text tool"; dk_park; dk_settle
cell_px 3 0; click "$CX" "$CY"; wait_for 0.6 "editing"; dk_park; dk_settle
A="$(all)"; R0="$(rowu 0)"; [[ "$R0" == "1FB00 1FB3B 2598 28FF 1CD00 "* ]] && pass "its characters: ${R0:0:32}" || fail "row 0: $R0"
txp_click PNONE; txp_click GCOL2; txp_click GMODE1; txp_click GAPPLY; wait_for 0.5 "recolored"
[[ "$(all)" == "$A" ]] && pass "RECOLOR: every character is what it was" || fail "RECOLOR: $(rowu 0 | cut -c1-60)"
screenshot "gradient-unicode-recolor"
key ctrl+z; wait_for 0.6 "undo"
txp_click GMODE2; txp_click GAPPLY; wait_for 0.5 "shaded"; all >/dev/null
[[ "$(rowu 0)" == "$R0" ]] && pass "SHADE: characters that are no shade stay" || fail "SHADE, row 0: $(rowu 0 | cut -c1-60)"
[[ "$(rowu 1)" == "2591 "*" 2592 "* ]] && pass "SHADE: the light shade steps up to the right" || fail "SHADE, row 1: $(rowu 1)"
screenshot "gradient-unicode-shade"
key ctrl+z; wait_for 0.6 "undo"
[[ "$(all)" == "$A" ]] && pass "Ctrl+Z: as it was" || fail "after undo: $(rowu 1 | cut -c1-60)"
assert_no_crash
