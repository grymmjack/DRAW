#!/bin/bash
# =============================================================================
# new-image-setup-view.sh — QA test: File > New's setup options (NEW IMAGE round 5,
# GUI/NEW-IMAGE-OPTS: the NIO_ registry, PLANS/NEW-IMAGE-DIALOG.md "Round 5") - workspace, reference, CRT, presets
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
# QA-COV-AS: new-image-setup   (split from it: its coverage until the map is rebuilt)
# QA-TIMEOUT: 600   # Linux ~90 s; macOS ~1.4x, Windows ~1.5x
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE TEXTMODE_ANSI_FG=-1 TEXTMODE_ANSI_BG=-1 TEXTMODE_PETSCII_FG=-1 TEXTMODE_PETSCII_BG=-1
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
source "$DRAW_ROOT/QA/new-image-setup-lib.sh"
info "=== NEW IMAGE: setup options - workspace, reference, CRT, presets ==="
ns_begin

# --- VIEW: WORKSPACE (applied first: the preset's own TOOL beats the workspace's [START] TOOL) ---
NS_WS0=$(ns_get WORKSPACE); NS_TL0=$(ns_get TOOL)
ni_open
ni_click OPT:WORKSPACE
[[ "$NI_LIST" == 1 ]] && grep -m1 '^NEWIMGL ' "$NI_F" | grep -q '|default|' && pass "WORKSPACE: the list of workspaces" || fail "ws list: $(grep -m1 '^NEWIMGL ' "$NI_F")"
ni_pick sprite
[[ "$(no_get WORKSPACE)" == sprite ]] && pass "WORKSPACE sprite picked" || fail "ws pick: $(grep '^NEWIMGO' "$NI_F")"
ni_click OPT:TOOL; ni_pick LINE
ni_click OK
[[ "$(ns_get WORKSPACE) $(grep -m1 '^WSA ' "$DK_DUMP" | cut -d' ' -f2) $(ns_get TOOL)" == "sprite sprite LINE" ]] \
    && pass "OK: in the Sprite workspace, on the preset's Line tool (not the workspace's Brush)" || fail "ws applied: $(ns_get WORKSPACE) $(grep -m1 '^WSA ' "$DK_DUMP") $(ns_get TOOL)"
screenshot "new-image-setup-workspace"
ni_open; ni_click OPT:WORKSPACE; ni_pick "${NS_WS0:-default}"; ni_click OPT:TOOL; ni_pick "${NS_TL0:-BRUSH}"; ni_click OK
[[ "$(ns_get WORKSPACE) $(ns_get TOOL)" == "${NS_WS0:-default} ${NS_TL0:-BRUSH}" ]] && pass "and back: workspace $NS_WS0, tool $NS_TL0" || fail "ws restore: $(ns_get WORKSPACE) $(ns_get TOOL)"

# --- VIEW: REFERENCE image (loaded after the canvas: fit to it), SHOW, OPACITY; none clears it ---
NS_REF="$NS_DIR/qa-ref.png"; cp "$DRAW_ROOT/ASSETS/THEMES/DEFAULT/IMAGES/NEW-IMAGE/SYSTEMS/Amiga.png" "$NS_REF"
# the path as DRAW reads it: an msys /tmp/... path means \tmp on the current drive to a
# Windows DRAW (2026-12-09)
command -v cygpath >/dev/null && NS_REF=$(cygpath -m "$NS_REF")
printf "WIDTH=48\nHEIGHT=32\nREF_IMAGE=%s\nREF_SHOW=1\nREF_OPACITY=60\n" "$NS_REF" > "$NS_PRESETS/QA Ref.nip"
ni_open
[[ -n "$(ni_ctl OPT:REF_IMAGE)" && -n "$(ni_ctl OPT:REF_SHOW)" && -n "$(ni_ctl OPT:REF_OPACITY)" ]] && pass "VIEW: REFERENCE file, SHOW, OPACITY" || fail "ref controls: $(grep '^NEWIMGC .*REF' "$NI_F")"
ni_click LIST
ROWN=$(grep -m1 '^NEWIMGL ' "$NI_F" | sed 's/^[^|]*//' | tr '|' '\n' | sed '1d' | grep -n '^QA Ref$' | cut -d: -f1)
ni_click "ROW${ROWN:-0}"
[[ "$(no_get REF_IMAGE) $(no_get REF_OPACITY)" == "$NS_REF 60" ]] && pass "a preset file's reference image loads" || fail "ref preset: row [$ROWN] $(grep '^NEWIMGO' "$NI_F")"
screenshot "new-image-setup-ref"
ni_click OK
[[ "$(ns_get REF_IMAGE) $(ns_get REF_SHOW) $(ns_get REF_OPACITY)" == "$NS_REF 1 60" ]] && pass "OK: the reference image shown at 60 %" || fail "ref applied: $(ns_get REF_IMAGE) $(ns_get REF_SHOW) $(ns_get REF_OPACITY)"
screenshot "new-image-setup-ref-on"
ni_open; ni_rclick OPT:REF_IMAGE
grep -m1 '^NEWIMGO ' "$NI_F" | grep -q '|REF_IMAGE=\*|' && pass "right-click REFERENCE: none" || fail "ref none: $(grep '^NEWIMGO' "$NI_F")"
ni_click OK
[[ -z "$(ns_get REF_IMAGE)" && "$(ns_get REF_SHOW)" == 0 ]] && pass "OK: the reference image cleared" || fail "ref clear: [$(ns_get REF_IMAGE)] $(ns_get REF_SHOW)"
rm -f "$NS_PRESETS/QA Ref.nip"

# --- VIEW: CRT on / off + SETTINGS... (the regular CRT dialog; its settings kept in the preset) ---
NS_CRT0=$(ns_get CRT); NS_CRTS0=$(ns_get CRT_SETTINGS)
NS_CF_CRT="$(grep -m1 '^CRT_ENABLED=' "$QA_CFG" 2>/dev/null) $(grep -m1 '^CRT_INTENSITY=' "$QA_CFG" 2>/dev/null)"
ni_open
[[ -n "$(ni_ctl OPT:CRT)" && -n "$(ni_ctl CRT_SET)" ]] && pass "VIEW: CRT ON and SETTINGS... are in the dialog" || fail "crt controls: $(grep '^NEWIMGC .*CRT' "$NI_F")"
screenshot "new-image-setup-view"
ni_click OPT:CRT
[[ "$(no_get CRT)" == "$(( 1 - ${NS_CRT0:-0} ))" ]] && pass "CRT ON flips ($NS_CRT0 -> $(no_get CRT))" || fail "crt: $(grep '^NEWIMGO' "$NI_F")"
ni_click CRT_SET; wait_for 0.6 "the CRT dialog"
screenshot "new-image-setup-crt-dialog"
key Escape; wait_for 0.8 "close the CRT dialog"; ni_read
[[ "$NI_OPEN" == 1 && "$(no_get CRT_SETTINGS)" == "$NS_CRTS0" && "$(no_get CRT)" == "$(( 1 - ${NS_CRT0:-0} ))" ]] \
    && pass "SETTINGS...: the CRT dialog opens over NEW IMAGE, Esc closes only it; the preset keeps its settings ($(no_get CRT_SETTINGS))" || fail "crt settings: open $NI_OPEN $(grep '^NEWIMGO' "$NI_F")"
key Escape; wait_for 0.6 "cancel"
[[ "$(ns_get CRT) $(ns_get CRT_SETTINGS)" == "$NS_CRT0 $NS_CRTS0" ]] && pass "Cancel: DRAW's own CRT untouched" || fail "crt after cancel: $(ns_get CRT) $(ns_get CRT_SETTINGS)"
NS_CRTS1="60,1,0,1,2,50,FF8000,000000,40,000000,2,3,0"
printf "WIDTH=64\nHEIGHT=64\nCRT=1\nCRT_SETTINGS=%s\n" "$NS_CRTS1" > "$NS_PRESETS/QA CRT.nip"
ni_open; ni_click LIST
ROWN=$(grep -m1 '^NEWIMGL ' "$NI_F" | sed 's/^[^|]*//' | tr '|' '\n' | sed '1d' | grep -n '^QA CRT$' | cut -d: -f1)
ni_click "ROW${ROWN:-0}"
[[ "$(no_get CRT) $(no_get CRT_SETTINGS)" == "1 $NS_CRTS1" ]] && pass "a preset file's CRT + CRT_SETTINGS load" || fail "crt preset: row [$ROWN] $(grep '^NEWIMGO' "$NI_F")"
ni_click OK
[[ "$(ns_get CRT) $(ns_get CRT_SETTINGS)" == "1 $NS_CRTS1" ]] && pass "OK: the CRT on, with the preset's settings" || fail "crt applied: $(ns_get CRT) $(ns_get CRT_SETTINGS)"
[[ "$(grep -m1 '^CRT_ENABLED=' "$QA_CFG" 2>/dev/null) $(grep -m1 '^CRT_INTENSITY=' "$QA_CFG" 2>/dev/null)" == "$NS_CF_CRT" ]] && pass "... for this picture only: DRAW.cfg keeps $NS_CF_CRT" || fail "crt cfg: $(grep '^CRT_ENABLED\|^CRT_INTENSITY' "$QA_CFG" 2>/dev/null), wanted $NS_CF_CRT"
screenshot "new-image-setup-crt-on"
printf "WIDTH=64\nHEIGHT=64\nCRT=%s\nCRT_SETTINGS=%s\n" "${NS_CRT0:-0}" "$NS_CRTS0" > "$NS_PRESETS/QA CRT.nip"
ni_open; ni_click LIST; ni_click "ROW${ROWN:-0}"; ni_click OK
[[ "$(ns_get CRT) $(ns_get CRT_SETTINGS)" == "$NS_CRT0 $NS_CRTS0" ]] && pass "and back: the CRT as it was" || fail "crt restore: $(ns_get CRT) $(ns_get CRT_SETTINGS)"
rm -f "$NS_PRESETS/QA CRT.nip"

# --- shipped presets set up their own keys - and only those (a preset's options never ride into the next) ---
nt_read() {
    read -r _ NT_TAB NT_SCROLL NT_MAX NT_LIT NT_N NT_ICONS _ <<< "$(grep -m1 '^NEWIMGT ' "$NI_F" 2>/dev/null)"
    NT_NAMES=$(grep -m1 '^NEWIMGT ' "$NI_F" 2>/dev/null | sed 's/^[^|]*//')
}
nt_idx() { echo "$NT_NAMES" | tr '|' '\n' | sed '1d' | grep -n -x -F "$1" | head -1 | cut -d: -f1; }
NS_TX0="$(ns_get TOOL)|$(ns_get FONT)|$(ns_get FG)|$(ns_get PAINT_BG)"
ni_open; ni_click TAB1; nt_read
I=$(nt_idx "ANSI 80X25"); ni_click "LT${I:-0}"
NS_A="$(no_get TOOL)|$(no_get FONT)|$(no_get CHAR_MODE)|$(no_get CHARMAP)|$(no_get CHAR_GRID)|$(no_get CHAR_SNAP)|$(no_get FG)"
[[ "$NS_A" == "TEXT|QB64 8x16|1|1|0|0|AAAAAAFF" ]] && pass "ANSI 80X25: the Text tool, QB64 8x16, Character Mode, char map, no char grid (Rick 2026-12-07) or snap (his preset, 2026-12-14), light grey" || fail "ansi: $NS_A $(grep '^NEWIMGO' "$NI_F")"
screenshot "new-image-setup-ansi"
I=$(nt_idx "C=64 MULTICOLOR"); ni_click "LT${I:-0}"
# C=64's own keys are only its text-mode offs (CHAR_MODE / CHAR_GRID / CHAR_SNAP / TEXTMODE = 0,
# Rick 2026-12-07) and its pixel shape shown (2026-12-28); anything else set is ANSI's riding along
NS_KEPT=$(grep -m1 '^NEWIMGO ' "$NI_F" | tr '|' '\n' | grep '\*$' | grep -vxE '(CHAR_MODE|CHAR_GRID|CHAR_SNAP|TEXTMODE)=0\*|TRUE_PIXEL_SHAPE=1\*' | tr '\n' ' ')
[[ -z "$NS_KEPT" ]] && pass "C=64 after ANSI: none of ANSI's options ride along (only C=64's own text-mode offs)" || fail "C=64 after ANSI kept options: $NS_KEPT"
I=$(nt_idx "ANSI 80X25"); ni_click "LT${I:-0}"; ni_click OK
NS_A2="$(ns_get TOOL)|$(ns_get FONT)|$(ns_get CHAR_MODE)|$(ns_get CHARMAP)|$(ns_get CHAR_GRID)|$(ns_get CHAR_SNAP)"
[[ "$NS_A2" == "TEXT|QB64 8x16|1|1|0|0" ]] && pass "OK: an ANSI canvas - type in cells straight away" || fail "ansi applied: $NS_A2"
screenshot "new-image-setup-ansi-made"
ni_open; ni_click TAB2; nt_read
I=$(nt_idx "SCREEN 9"); ni_click "LT${I:-0}"
[[ "$(no_get FONT)" == "QB64 8x14" ]] && pass "QB SCREEN 9: its 8 x 14 font" || fail "screen 9 font: $(grep '^NEWIMGO' "$NI_F")"
I=$(nt_idx "SCREEN 13"); ni_click "LT${I:-0}"
[[ "$(no_get FONT)" == "QB64 8x8" ]] && pass "QB SCREEN 13: its 8 x 8 font" || fail "screen 13 font: $(grep '^NEWIMGO' "$NI_F")"
ni_click TAB0
read -r t0 f0 g0 b0 <<< "${NS_TX0//|/ }"
# (SCREEN 13 turns Character Mode off itself now; toggle only what is still on)
[[ "$(no_val CHAR_MODE)" == 1 ]] && ni_click OPT:CHAR_MODE
[[ "$(no_val CHARMAP)" == 1 ]] && ni_click OPT:CHARMAP
ni_click OPT:TOOL; ni_pick "${t0:-BRUSH}"
ni_click OK
[[ "$(ns_get CHAR_MODE) $(ns_get CHARMAP) $(ns_get TOOL)" == "0 0 ${t0:-BRUSH}" ]] && pass "and back: Character Mode and the map off, tool ${t0:-BRUSH}" || fail "ansi restore: $(ns_get CHAR_MODE) $(ns_get CHARMAP) $(ns_get TOOL)"

# --- a USER preset records every option ---
ni_open
ni_type NAME "QA Setup"
ni_click SAVE
NS_NIP="$NS_PRESETS/QA Setup.nip"
if [[ -f "$NS_NIP" ]] && grep -qE '^FG=[0-9A-F]{8}$' "$NS_NIP" && grep -qE '^PAINT_BG=[0-9A-F]{8}$' "$NS_NIP" && grep -q '^LINK=0$' "$NS_NIP"; then
    pass "SAVE writes every option (the live ones too): FG / PAINT_BG / LINK"
else
    fail "preset: $(tr '\n' ' ' < "$NS_NIP" 2>/dev/null)"
fi
NS_MISS=""
for k in TOOL BRUSH_SIZE PAINT_MODE FONT CHAR_MODE CHARMAP WORKSPACE REF_IMAGE REF_OPACITY CRT CRT_SETTINGS GRID_OPACITY CHECKER ANGLE_SNAP; do
    grep -q "^$k=" "$NS_NIP" 2>/dev/null || NS_MISS="$NS_MISS $k"
done
[[ -z "$NS_MISS" ]] && pass "... the whole setup: tools, text, workspace, reference, CRT, overlays, snapping" || fail "preset lacks:$NS_MISS"
key Escape; wait_for 0.6 "cancel"
assert_no_crash
ns_end
info "=== NEW IMAGE: setup options (3/3): done ==="
