#!/bin/bash
# =============================================================================
# new-image-find.sh - QA test: the NEW IMAGE dialog's FIND, ONLY SET, folding sections, the
# number beside a slider, a double-click on a row's name, the summary (GUI/NEW-IMAGE*.BM).
#
#   - "320 X 200, 0 SET" in the PRESET bar; it counts what is set
#   - FIND leaves the rows with every word (their section stays); Enter in it only leaves the box
#   - ONLY SET leaves the rows a preset sets
#   - a click on a section's name folds it; the next dialog (and DRAW.cfg) has it folded; FIND
#     looks into folded sections; a click opens it
#   - a number typed beside a slider (over its end: the end), a sum in WIDTH
#   - double-click a row's name: its factory default
#   - a click that picks from an open list does not reach the control under the list
#
# Dump: <DOCK_DUMP>.newimg - NEWIMGF onlySet |find|folded|summary, NEWIMGC / NEWIMGH controls
# (shown / scrolled out; a filtered or folded row has neither).
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
# =============================================================================
source "$DRAW_ROOT/QA/new-image-setup-lib.sh"
info "=== NEW IMAGE: FIND, ONLY SET, folding ==="
ns_begin

nf() { grep -m1 '^NEWIMGF ' "$NI_F" | cut -d'|' -f"$1"; }   # 2 find 3 folded 4 summary
has() { grep -qE "^NEWIMG[CH] $1 " "$NI_F"; }               # the control is in the columns (shown or scrolled out)
rows() { grep -cE '^NEWIMG[CH] LBL:' "$NI_F"; }
ni_open
[[ "$(nf 4)" == "320 X 200, 0 SET" ]] && pass "the summary: $(nf 4)" || fail "summary: [$(nf 4)]"
N0=$(rows); (( N0 > 40 )) && pass "$N0 rows" || fail "rows: $N0"

# --- FIND ---
ni_type FIND "font"
has LBL:FONT && ! has LBL:WIDTH && (( $(rows) < 8 )) && pass "FIND font: $(rows) rows, FONT among them, WIDTH not" || fail "find font: $(grep -oE '^NEWIMG[CH] LBL:[^ ]*' "$NI_F" | tr '\n' ' ')"
screenshot "new-image-find"
key Return; wait_for 0.4 "Enter in FIND"; ni_read
[[ "$NI_OPEN" == 1 ]] && pass "Enter in FIND keeps the dialog open" || fail "Enter in FIND made the image"
ni_type FIND "grid opacity"
has LBL:OPACITY && ! has LBL:COLOR && pass "two words: a row that has both" || fail "find two: $(grep -oE '^NEWIMG[CH] LBL:[^ ]*' "$NI_F" | tr '\n' ' ')"
ni_type FIND "zzqq"
(( $(rows) == 0 )) && pass "no row has zzqq" || fail "zzqq: $(rows) rows"
ni_type FIND ""
[[ "$(rows)" == "$N0" ]] && pass "FIND empty: all $N0 rows again" || fail "rows after: $(rows)"

# --- ONLY SET ---
ni_type OPT:REF_OPACITY:N 45; key Tab; wait_for 0.3 "Tab"; ni_read
[[ "$(no_get REF_OPACITY)" == 45 ]] && pass "45 typed beside the REFERENCE slider" || fail "slider number: [$(no_get REF_OPACITY)]"
ni_type OPT:REF_OPACITY:N 900; key Tab; wait_for 0.3 "Tab"; ni_read
[[ "$(no_get REF_OPACITY)" == 100 ]] && pass "900 ends at 100" || fail "slider clamp: [$(no_get REF_OPACITY)]"
ni_type WIDTH "20*8"; key Tab; wait_for 0.3 "Tab"; ni_read
[[ "$NI_W" == 160 && "$(nf 4)" == "160 X 200, 2 SET" ]] && pass "WIDTH 20*8 = 160; $(nf 4)" || fail "sum: $NI_W [$(nf 4)]"
ni_click ONLYSET
[[ "$(rows)" == 2 ]] && has LBL:WIDTH && has LBL:REFERENCE && pass "ONLY SET: WIDTH and REFERENCE" || fail "only set: $(grep -oE '^NEWIMG[CH] LBL:[^ ]*' "$NI_F" | tr '\n' ' ')"
screenshot "new-image-only-set"
ni_xy LBL:WIDTH; double_click "$NX" "$NY"; wait_for 0.5 "double-click WIDTH"; ni_read
[[ "$NI_W" == 320 ]] && pass "double-click WIDTH's name: 320 again" || fail "name double-click: $NI_W"
ni_click ONLYSET

# --- an open list keeps its click ---
ni_click OPT:TOOL; ni_pick TEXT
[[ "$(no_get TOOL)" == TEXT && -z "$(nf 3)" ]] && pass "picking from a list presses nothing under it" || fail "list click: tool [$(no_get TOOL)] folded [$(nf 3)]"

# --- folding ---
ni_click FOLD:VIEW
[[ "$(nf 3)" == VIEW ]] && ! has LBL:REFERENCE && has LBL:WIDTH && pass "a click on VIEW folds it" || fail "fold: [$(nf 3)]"
ni_type FIND "reference"
has LBL:REFERENCE && pass "FIND looks into it" || fail "find in a folded section"
key Escape; wait_for 0.6 "cancel"
ni_open
[[ "$(nf 3)" == VIEW ]] && ! has LBL:REFERENCE && has LBL:WIDTH && pass "the next dialog has VIEW folded, FIND empty" || fail "fold kept: [$(nf 3)] find [$(nf 2)]"
key Escape; wait_for 0.6 "cancel"
draw_quit; draw_settle; draw_launch 15; wait_for 1.2 "DRAW again"
ni_open
[[ "$(nf 3)" == VIEW ]] && pass "and so has the next DRAW" || fail "fold after a restart: [$(nf 3)]"
ni_click FOLD:VIEW
[[ -z "$(nf 3)" ]] && has LBL:REFERENCE && pass "a click opens it" || fail "unfold: [$(nf 3)]"
key Escape; wait_for 0.6 "cancel"
assert_no_crash
ns_end
info "=== NEW IMAGE: FIND, ONLY SET, folding: done ==="
