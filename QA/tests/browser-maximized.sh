#!/usr/bin/env bash
# =============================================================================
# browser-maximized.sh - the BROWSER panel maximized (a double-click on its title) with every file in
# sight: the lines between its panes are dragged from all of the empty strip there, not from 4 px
# of it, and light up (Rick 2026-12-27: "when the browser is maximized i cannot resize the preview
# pane, when it's not i can"). A folder kept as DRAW//SAMPLES shows its path once.
#
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE BROWSER_VISIBLE=1 BROWSER_DEFAULT_VIEW_MODE=2 BROWSER_DEFAULT_PREVIEW_OPEN=-1
# =============================================================================
# QA-LAUNCH: self
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/file-window-lib.sh"
FW_DUMPF="$DRAW_ROOT/QA/.dock-dump.txt.brf"
info "=== BROWSER maximized: its panes ==="
DIR="$(mktemp -d /tmp/draw-qa-bm-XXXXXX)"; mkdir "$DIR/few"
for i in 1 2 3; do magick -size 40x30 xc:red "PNG32:$DIR/few/p$i.png"; done
DRAW_TEST_OPTIONS+=" --option BROWSER_DEFAULT_FOLDER=$DIR//few"
draw_launch 15; wait_for 1.0 "DRAW up"; assert_no_crash
dk_begin; dk_park; dk_settle
fw_is FLWP "$DIR/few" "a folder kept with // in it: its path once"
box() { fw_read; read -r _ _ PX PY PW PH <<< "$(grep -m1 "^FLWC $1 " <<< "$FWT")"; }
bw() { read -r _ _ BX BY BW BH _ <<< "$(grep '^WIN browser ' "$DK_DUMP")"; }
maxd() { awk '$1=="BRM" {print $2; exit}' "$DK_DUMP"; }
pull() { # PANE DX WAY(1 wider, -1 narrower) WHAT [OFFSET]: its line dragged DX px, taken OFFSET px from it
    local x0 w0 y; box "$1"; w0=$PW; y=$(( PY + PH / 2 ))
    if [[ $1 == PV ]]; then x0=$(( PX - 2 + ${5:-0} )); else x0=$(( PX + PW + 2 + ${5:-0} )); fi
    drag "$x0" "$y" $(( x0 + $2 )) "$y"; wait_for 0.4 "dragged"; dk_park; dk_settle; box "$1"
    (( (PW - w0) * $3 > 8 )) && pass "$4 ($w0 -> $PW)" || { fail "$4 ($w0 -> $PW)"; screenshot "bm-$1"; }
}
for try in 1 2 3; do # (a double-click is two presses inside 0.3 s)
    bw; double_click $(( BX + BW / 3 )) $(( BY + 4 )); wait_for 0.8 "maximize"; dk_park; dk_settle
    (( $(maxd) != 0 )) && break
done
(( $(maxd) != 0 )) && pass "maximized" || fail "not maximized: $(grep ^BRM "$DK_DUMP")"
screenshot "bm-max"
pull PV -40 1 "the line itself: a wider preview"
pull PV -40 1 "the empty strip left of it" -7
pull PV -40 1 "the preview's border, right of it" 4
pull PV 60 -1 "and narrower"
pull PL 30 1 "the places get wider"
box PV; hover $(( PX - 8 )) $(( PY + PH / 2 )); wait_for 0.4 "on the strip"
fw_is FLWB 4 "the line lights up under the pointer"; screenshot "bm-line"
dk_park; dk_settle; fw_is FLWB 0 "and goes out again"
fw_click VIEW_1; pull PV -40 1 "DETAILS: the same"
assert_no_crash
rm -rf "$DIR"
