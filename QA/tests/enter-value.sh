#!/bin/bash
# =============================================================================
# enter-value.sh - QA test: the box that asks for one value (DRAW_ask$, the library's MB-CHECK.BM):
#   it says what is wrong while you type, OK / Enter wait until it is right, sums are worked out;
#   sums in the number boxes of an effect window; a preset name that is taken is replaced by OK
#   without a second question
# QA-LAUNCH: self
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
source "$DRAW_ROOT/QA/fx-window-lib.sh"
info "=== Enter value ==="
is() { [[ "$1" == $2 ]] && pass "$3: ${1:-none}" || { fail "$3: '$1', wanted '$2'"; screenshot "ask-fail"; }; }
size() { dk_park; dk_settle; grep -m1 '^CANVAS ' "$DK_DUMP" | cut -d' ' -f2,3; }
put() { key ctrl+a; type_text "$1"; wait_for 0.4 "typed $1"; }
fx_own_data
vx_cmd "Resize Canvas"; wait_for 0.8 "the box"; screenshot "ask-size"
S0="$(grep -m1 '^CANVAS ' "$DK_DUMP" | cut -d' ' -f2,3)"
put "300"; screenshot "ask-size-wrong"; key Return; wait_for 0.5 "Enter"
put "160x"; key Return; wait_for 0.5 "Enter"
put "160x2*60"; screenshot "ask-size-right"; key Return Return; wait_for 1.0 "OK"
is "$(size)" "160 120" "the box stayed open for 300 and 160x, then 160x2*60 (it was $S0)"
vx_cmd "Resize Canvas"; wait_for 0.8 "the box"; put "0x0"; key Return; wait_for 0.4 "Enter"; key Escape; wait_for 0.6 "ESC"; is "$(size)" "160 120" "0x0 is refused, ESC leaves it"
vx_cmd "Rename Layer"; wait_for 0.8 "the box"; key ctrl+a; key BackSpace; wait_for 0.3 "empty"; screenshot "ask-name-empty"; key Return; wait_for 0.4 "Enter"
type_text "Sky"; key Return Return; wait_for 0.8 "OK"; dk_park; dk_settle; grep '^LAYERN' "$DK_DUMP" | grep -q 'Sky' && pass "an empty name waits, Sky goes in" || fail "the name: $(grep '^LAYERN' "$DK_DUMP" | head -2)"

info "--- sums in a window's number box ---"
key b; wait_for 0.3 "brush"; drag $(vx_xy 30 30) $(vx_xy 90 60); wait_for 0.5 "something to blur"
fx_open "blur..." BLUR || { fx_own_data_end; return 0 2>/dev/null || exit 0; }
N="$(sed -n 's/^FXWB N_\([A-Z]*\) .*/\1/p' <<< "$FX" | head -1)"
fx_type "$N" "2+3"; is "$(fx_v "$N")" 5 "$N: 2+3"; fx_type "$N" "(9-1)/2"; is "$(fx_v "$N")" 4 "$N: (9-1)/2"; fx_type "$N" "2+"; is "$(fx_v "$N")" 2 "$N: 2+ is 2"
info "--- a name that is taken ---"
sv() { fx_click SAVE; wait_for 0.6 "the name"; put "$1"; [[ -n "${2:-}" ]] && screenshot "$2"; key Return Return; wait_for 0.8 "saved"; fx_read; }
sv "Mine"; f="$(find "$FX_DATA" -name Mine.uxp)"; [[ -n "$f" ]] && pass "saved: $(basename "$f")" || fail "no Mine.uxp"
fx_type "$N" 7; sv "Other"; sv "Mine" "ask-name-taken"; grep -q "$N *= *7" "$f" && pass "saved over at once" || fail "Mine.uxp: $(tr '\n' ' ' < "$f" | cut -c1-200)"
is "$FX_ON" 1 "the window is there, no question"; fx_click CANCEL; assert_no_crash
fx_own_data_end; vx_done
