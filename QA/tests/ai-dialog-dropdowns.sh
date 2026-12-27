#!/bin/bash
# =============================================================================
# ai-dialog-dropdowns.sh — QA test: the File > New from AI dialog's Tool /
# Style / Preset dropdowns open on a click (a list drops below the combo) and
# close again on a second click.
# Rick, 2026-11-06: "the dropdown menus in the NEW FROM AI are not working...
# they don't open."
# (since 2026-12-25 the AI window, AI/AI-DIALOG: the boxes come from its dump)
# QA-OPTIONS: AI_ENABLED=-1 DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== AI dialog dropdowns Test ==="
# The dialog needs a generator in DRAW.ai.cfg, else File > New from AI asks to write a starter
# config instead. Linux + macOS tests get a copy of the user's config folder; Windows QA shares
# the real %APPDATA%\DRAW, which may have none (thinkpad 2026-11-19: the test clicked into that
# prompt). Never write the user's real config from a test: skip instead.
CDIR=$("$DRAW_BIN" --dir-cfg 2>/dev/null | tr -d '\r' | tail -1)
[[ -n "$CDIR" ]] && command -v cygpath >/dev/null && CDIR=$(cygpath -u "$CDIR")
if [[ -n "$CDIR" && ! -f "$CDIR/DRAW.ai.cfg" ]]; then
    skip "no DRAW.ai.cfg in $CDIR - the AI dialog would not open (it offers a starter config)"
    exit 0
fi
dk_begin; AI="$DK_DUMP.ai"; rm -f "$AI"
canvas_focus v
wait_for 0.3 "ready"
click $(( WORK_LEFT + 12 )) 6; wait_for 0.6 "FILE menu"
# NEW FROM AI... is the 7th FILE row (12 px rows): NEW, NEW ANIMATION..., NEW WINDOW,
# NEW FROM TEMPLATE..., NEW FROM CLIPBOARD, CAPTURE SCREEN..., NEW FROM AI... - y 80 was
# CAPTURE SCREEN once NEW ANIMATION... came in, which grabbed the REAL desktop
# (the capture backend is not confined to the test display). 2026-11-17.
click $(( WORK_LEFT + 40 )) 92; wait_for 1.5 "AI dialog open"
screenshot "ai-dlg-open"
for name in TOOL STYLE SAVED; do
    read -r _ _ X Y W H <<< "$(grep -m1 "^AIWB $name " "$AI")"
    [[ -n "$H" ]] || { fail "no $name in the AI window"; continue; }
    CX=$(( X + W / 2 )); CY=$(( Y + H / 2 ))
    snap_region "$X" $(( Y + H + 1 )) "$W" 14 "ai-$name-closed"; CLOSED=$SNAP_RESULT
    click "$CX" "$CY"; park_mouse; wait_for 0.6 "$name clicked"
    snap_region "$X" $(( Y + H + 1 )) "$W" 14 "ai-$name-open"; OPEN=$SNAP_RESULT
    screenshot "ai-dlg-$name-open"
    assert_regions_differ "$CLOSED" "$OPEN" "the $name dropdown opens a list"
    click "$CX" "$CY"; park_mouse; wait_for 0.6 "$name clicked again"
    for n in 1 2 3 4 5; do # (a busy machine may still be drawing it: a list that stays open fails all five)
        snap_region "$X" $(( Y + H + 1 )) "$W" 14 "ai-$name-reclosed"
        d=$(magick compare -metric AE "$CLOSED" "$SNAP_RESULT" null: 2>&1 | awk '{print int($1)}'); (( ${d:-99999} <= 40 )) && break
        info "$name: look $n, $d pixels still differ"; wait_real 0.4 "drawn"
    done
    assert_regions_same "$CLOSED" "$SNAP_RESULT" "a second click closes the $name list" 40
done
assert_no_crash
key Escape; wait_for 0.5 "closed"
info "=== AI dialog dropdowns Test PASSED ==="
