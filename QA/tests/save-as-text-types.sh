#!/bin/bash
# =============================================================================
# save-as-text-types.sh - QA test: Save As keeps the name you type for every kind of text art it can
#   write (.petmate, .utf8ans and .xbin became title.petmate.ans)
# QA-LAUNCH: self
# =============================================================================
info "=== Save As: the text art types ==="
D="$HOME/draw-qa-types-$$"; mkdir -p "$D"
try() { # PRESET NAME: a new page of that system saved under that name
    DRAW_EXTRA_ARGS="--new $1 --option LAST_DIR_SAVE=$D"; draw_launch 15; DRAW_EXTRA_ARGS=""; wait_for 1.5 "$1"
    wake_draw; key ctrl+shift+s; wait_for 1.2 "Save As is open"; type_text "$2"; wait_for 0.3 "typed"; key Return Return
    local i; for i in $(seq 40); do [[ -s "$D/$2" ]] && break; sleep 0.25; done
    [[ -s "$D/$2" && ! -e "$D/$2.ans" ]] && pass "$2" || { fail "$2: there is $(ls "$D" | tr '\n' ' ')"; screenshot "save-as-$2"; }
    assert_no_crash; draw_quit; draw_settle
}
try c64-petscii title.petmate
try c64-petscii title.seq
try unicode-80x25 sunset.utf8ans
try ansi-80x25 screen.xbin
rm -f "$D"/title.* "$D"/sunset.* "$D"/screen.*; rmdir "$D" || ls "$D"
info "=== done ==="
