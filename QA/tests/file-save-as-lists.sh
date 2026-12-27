#!/bin/bash
# =============================================================================
# file-save-as-lists.sh - QA test: a .draw document's Save As lists .draw files too (Rick 2026-12-24:
#   pictures only) and a name typed without a type stays a
#   project
# QA-LAUNCH: self
# =============================================================================
info "=== Save As lists .draw files ==="
D="$HOME/draw-qa-list-$$"; mkdir -p "$D"
is_file() { local i; for i in $(seq 40); do [[ -s "$1" ]] && { pass "$2: $(basename "$1")"; return; }; sleep 0.25; done; fail "$2: no $(basename "$1"), there is $(ls "$D" | tr '\n' ' ')"; screenshot "saveas-lists-fail"; }
saveas() { wake_draw; key ctrl+shift+s; wait_for 1.2 "Save As is open"; }
DRAW_EXTRA_ARGS="--option LAST_DIR_SAVE=$D"; draw_launch 15; DRAW_EXTRA_ARGS=""; wait_for 1.0 "launched"
saveas; type_text "one.draw"; wait_for 0.3 "typed"; key Return Return; is_file "$D/one.draw" "a project"; wait_for 0.6 "saved"
saveas; screenshot "saveas-lists-draw"; snap_region 160 60 700 380 "lists"; L="$SNAP_RESULT"
type_text "two"; wait_for 0.3 "typed"; key Return Return; is_file "$D/two.draw" "a name without a type, in a .draw document"
[[ ! -e "$D/two.png" ]] && pass "no two.png" || fail "it wrote two.png"
wait_for 0.6 "saved"; rm -f "$D/two.draw"; mv "$D/one.draw" "$D/one.hidden"
saveas; snap_region 160 60 700 380 "empty"; assert_regions_differ "$L" "$SNAP_RESULT" "Save As shows the folder's .draw file"
key Escape; wait_for 0.4 "closed"
assert_no_crash
rm -f "$D/one.hidden"; rmdir "$D" || ls "$D"
info "=== done ==="
