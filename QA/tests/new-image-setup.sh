#!/bin/bash
# =============================================================================
# new-image-setup.sh — QA test: File > New's setup options (NEW IMAGE round 5,
# GUI/NEW-IMAGE-OPTS: the NIO_ registry, PLANS/NEW-IMAGE-DIALOG.md "Round 5") - colours, palette, overlays, snapping, characters
#
#   - each option shows the live value until it is set; click / right-click /
#     middle-click (back to as it was) set it in the dialog (NEWIMGO line)
#   - OK applies the set ones to DRAW (the dock dump's NEWSET line: every
#     option's live value) - for that picture only: DRAW.cfg keeps the user's
#     own values (R4-97; the next picture puts them back: new-image-picture-only.sh)
#
# Split in three (2026-12-17: one 257 s test): new-image-setup.sh (FG / BG, PALETTE,
# GRID + OVERLAYS, SNAPPING, CHARACTERS), new-image-setup-tools.sh (TOOLS, PAINT, FILL,
# TEXT), new-image-setup-view.sh (WORKSPACE, REFERENCE, CRT, shipped presets, a USER
# preset); helpers in QA/new-image-setup-lib.sh. The dialog writes <DOCK_DUMP>.newimg
# while it is up (NEWIMG / NEWIMGC / NEWIMGO); after OK the dock dump's NEWSET line.
# Presets go to a scratch data folder (QA sandboxes only the config folder).
#
# QA-TIMEOUT: 600   # Linux ~80 s; macOS ~1.4x, Windows ~1.5x
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE TEXTMODE_ANSI_FG=-1 TEXTMODE_ANSI_BG=-1 TEXTMODE_PETSCII_FG=-1 TEXTMODE_PETSCII_BG=-1
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
source "$DRAW_ROOT/QA/new-image-setup-lib.sh"
info "=== NEW IMAGE: setup options - colours, palette, overlays, snapping, characters ==="
ns_begin

# --- FG / BG paint colours ---
ni_open
[[ "$NI_OPEN" == 1 ]] && grep -q '^NEWIMGC OPT:FG ' "$NI_F" && grep -q '^NEWIMGC OPT:PAINT_BG ' "$NI_F" \
    && pass "FG / BG swatches in the CANVAS column" || fail "no FG / BG: $(grep -c '^NEWIMGC' "$NI_F") controls"
[[ -z "$(no_get FG)$(no_get PAINT_BG)" ]] && pass "FG / BG not set: they keep the live colours" || fail "set at open: $(grep '^NEWIMGO' "$NI_F")"
ni_rclick OPT:FG
[[ "$(no_get FG)" == 00000000 ]] && pass "right-click FG: clear" || fail "fg clear: $(grep '^NEWIMGO' "$NI_F")"
ni_mclick OPT:FG
[[ -z "$(no_get FG)" ]] && pass "middle-click FG: as it is now again" || fail "fg middle: $(grep '^NEWIMGO' "$NI_F")"
ni_rclick OPT:FG
ni_xy OPT:PAINT_BG; click "$NX" "$NY"; wait_for 0.6 "the palette's chips"
ni_xy MORE; click "$NX" "$NY"; wait_for 1.5 "MORE...: the picker" # (R4-99: the chips first)
key Return; wait_for 1.0 "picker OK"; ni_read
[[ "$NI_OPEN" == 1 && "$(no_get PAINT_BG)" == FFFFFFFF ]] && pass "click BG: the picker; OK = white" || fail "bg pick: open $NI_OPEN $(grep '^NEWIMGO' "$NI_F")"
ni_click OK
[[ "$(ns_get FG) $(ns_get PAINT_BG)" == "00000000 FFFFFFFF" ]] && pass "OK: the paint FG clear, the paint BG white" || fail "applied: FG $(ns_get FG) BG $(ns_get PAINT_BG)"

# --- PALETTE: RANDOM (the list's second row; a new pick each time an image is made) ---
nx_pal() { grep -m1 '^NEWIMGX ' "$NI_F" 2>/dev/null | sed 's/.*|//'; }
nd_pal() { grep -m1 '^NEWDOC ' "$DK_DUMP" | sed 's/.*|//'; }
NS_PALS=""
for t in 1 2 3; do
    ni_open
    ni_click PALETTE; ni_click ROW2
    [[ "$t" == 1 ]] && { [[ "$(nx_pal)" == '*RANDOM*' ]] && pass "PALETTE list row 2: RANDOM" || fail "random row: [$(nx_pal)]"; }
    ni_click OK; { hover 300 250; wait_for 0.15 "render"; hover 303 251; wait_for 0.25 "render"; } >&2
    NS_PALS="$NS_PALS|$(nd_pal)"
done
[[ "$NS_PALS" != *"||"* && "$(echo "$NS_PALS" | tr '|' '\n' | sed '/^$/d' | sort -u | wc -l)" -ge 2 ]] \
    && pass "RANDOM: a palette each time, not always the same ($NS_PALS)" || fail "random picks: $NS_PALS"

# --- GRID colour / opacity, OVERLAYS: ALL, pixel grid, checks ---
NS_CF_TS=$(grep -m1 '^TRANSPARENCY_SHOW=' "$QA_CFG" 2>/dev/null)
ni_open
NS_MISS=""
for c in OPT:GRID_COLOR OPT:GRID_OPACITY ALL OPT:PIXEL_GRID OPT:PIXEL_GRID_OPACITY OPT:CHECKER OPT:CHECKER_OPACITY OPT:CHECKER_COLOR1 OPT:CHECKER_COLOR2; do
    [[ -n "$(ni_ctl "$c")" ]] || NS_MISS="$NS_MISS $c"
done
[[ -z "$NS_MISS" ]] && pass "GRID COLOR / OPACITY and the OVERLAYS rows are laid out" || fail "missing:$NS_MISS"
screenshot "new-image-setup-dialog"
ni_click ALL
[[ "$(nx_show) $(no_get PIXEL_GRID) $(no_get CHECKER)" == "1 1 1" ]] && pass "ALL: the grid, pixel grid and checks all on" || fail "all on: show $(nx_show) $(grep '^NEWIMGO' "$NI_F")"
ni_click ALL
[[ "$(nx_show) $(no_get PIXEL_GRID) $(no_get CHECKER)" == "0 0 0" ]] && pass "ALL again: all off" || fail "all off: show $(nx_show) $(grep '^NEWIMGO' "$NI_F")"
ni_slide OPT:CHECKER_OPACITY 0
NS_OP=$(no_get CHECKER_OPACITY)
[[ -n "$NS_OP" && "$NS_OP" -le 8 ]] && pass "a click at the start of CHECKS' slider: $NS_OP" || fail "slider: [$NS_OP] $(grep '^NEWIMGO' "$NI_F")"
ni_slide OPT:GRID_OPACITY 50
NS_GOP=$(no_get GRID_OPACITY)
[[ -n "$NS_GOP" && "$NS_GOP" -ge 110 && "$NS_GOP" -le 145 ]] && pass "GRID OPACITY halfway: $NS_GOP" || fail "grid opacity: [$NS_GOP]"
ni_xy OPT:CHECKER_COLOR1; right_click "$NX" "$NY"; wait_for 0.35 "right-click"
ni_rclick OPT:GRID_COLOR
[[ "$(no_get CHECKER_COLOR1)" == 707070FF ]] && grep -q '|GRID_COLOR=\*' "$NI_F" && pass "right-click: light checks DRAW's grey, grid colour the theme's" || fail "rclick colours: $(grep '^NEWIMGO' "$NI_F")"
ni_click OK
[[ "$(ns_get CHECKER) $(ns_get PIXEL_GRID) $(ns_get CHECKER_OPACITY) $(ns_get GRID_OPACITY) $(ns_get CHECKER_COLOR1) $(ns_get GRID_COLOR)" == "0 0 $NS_OP $NS_GOP 707070FF " ]] \
    && pass "OK: checks off, pixel grid off, opacities and colours applied" || fail "applied: $(grep '^NEWSET' "$DK_DUMP")"
[[ "$(grep -m1 '^TRANSPARENCY_SHOW=' "$QA_CFG" 2>/dev/null)" == "$NS_CF_TS" ]] && pass "... for this picture only: DRAW.cfg keeps $NS_CF_TS (R4-97)" || fail "cfg: $(grep '^TRANSPARENCY_SHOW\|^TRANSPARENCY_OPACITY' "$QA_CFG" 2>/dev/null), wanted $NS_CF_TS [$QA_CFG]"
screenshot "new-image-setup-checks-off"
# back as it was
ni_open; ni_click ALL; ni_slide OPT:CHECKER_OPACITY 100; ni_slide OPT:GRID_OPACITY 0; ni_click OK
[[ "$(ns_get CHECKER) $(ns_get PIXEL_GRID) $(ns_get CHECKER_OPACITY) $(ns_get GRID_OPACITY)" == "1 1 255 0" ]] && pass "and back: checks + pixel grid on, full strength, the theme's grid opacity" || fail "restore: $(grep '^NEWSET' "$DK_DUMP")"

# --- SNAPPING: ANGLE (15 / 30 / 45 / 90 / PX), smart guides SHOW / SNAP ---
NS_SG0="$(ns_get SMART_GUIDES) $(ns_get SMART_GUIDES_SNAP) $(ns_get ANGLE_SNAP)"
NS_CF_AS=$(grep -m1 '^ANGLE_SNAP_PIXEL_ART=' "$QA_CFG" 2>/dev/null)
ni_open
ni_click OPT:ANGLE_SNAP:PX; ni_click OPT:SMART_GUIDES; ni_click OPT:SMART_GUIDES_SNAP
NS_SG1="$(no_get SMART_GUIDES) $(no_get SMART_GUIDES_SNAP) $(no_get ANGLE_SNAP)"
read -r g0 n0 _ <<< "$NS_SG0"
[[ "$NS_SG1" == "$(( 1 - g0 )) $(( 1 - n0 )) PX" ]] && pass "ANGLE PX, smart guides SHOW / SNAP toggled ($NS_SG0 -> $NS_SG1)" || fail "snapping: $NS_SG0 -> $NS_SG1"
ni_click OK
[[ "$(ns_get SMART_GUIDES) $(ns_get SMART_GUIDES_SNAP) $(ns_get ANGLE_SNAP)" == "$NS_SG1" && "$(grep -m1 '^ANGLE_SNAP_PIXEL_ART=' "$QA_CFG")" == "$NS_CF_AS" ]] \
    && pass "OK: applied, for this picture only (DRAW.cfg keeps $NS_CF_AS)" || fail "snap applied: $(grep '^NEWSET' "$DK_DUMP") / $(grep '^ANGLE_SNAP' "$QA_CFG")"
ni_open; ni_click OPT:ANGLE_SNAP:${NS_SG0##* }; ni_click OPT:SMART_GUIDES; ni_click OPT:SMART_GUIDES_SNAP; ni_click OK
[[ "$(ns_get SMART_GUIDES) $(ns_get SMART_GUIDES_SNAP) $(ns_get ANGLE_SNAP)" == "$NS_SG0" ]] && pass "and back: $NS_SG0" || fail "snap restore: $(grep '^NEWSET' "$DK_DUMP")"

# --- CHARACTERS: char grid SHOW / SNAP, the Character Map ---
NS_CH0="$(ns_get CHAR_GRID) $(ns_get CHAR_SNAP) $(ns_get CHARMAP)"
ni_open
ni_click OPT:CHAR_GRID; ni_click OPT:CHAR_SNAP; ni_click OPT:CHARMAP
NS_CH1="$(no_get CHAR_GRID) $(no_get CHAR_SNAP) $(no_get CHARMAP)"
read -r c0 s0 m0 <<< "$NS_CH0"
[[ "$NS_CH1" == "$(( 1 - c0 )) $(( 1 - s0 )) $(( 1 - m0 ))" ]] && pass "CHAR GRID SHOW / SNAP, CHAR MAP toggled ($NS_CH0 -> $NS_CH1)" || fail "chars: $NS_CH0 -> $NS_CH1"
ni_click OK
[[ "$(ns_get CHAR_GRID) $(ns_get CHAR_SNAP) $(ns_get CHARMAP)" == "$NS_CH1" ]] && pass "OK: the char grid and the Character Map as set" || fail "chars applied: $(grep '^NEWSET' "$DK_DUMP")"
screenshot "new-image-setup-chars"
ni_open; ni_click OPT:CHAR_GRID; ni_click OPT:CHAR_SNAP; ni_click OPT:CHARMAP; ni_click OK
[[ "$(ns_get CHAR_GRID) $(ns_get CHAR_SNAP) $(ns_get CHARMAP)" == "$NS_CH0" ]] && pass "and back: $NS_CH0" || fail "chars restore: $(grep '^NEWSET' "$DK_DUMP")"

assert_no_crash
ns_end
info "=== NEW IMAGE: setup options (1/3): done ==="
