#!/bin/bash
# =============================================================================
# new-image-setup.sh — QA test: File > New's setup options (NEW IMAGE round 5,
# GUI/NEW-IMAGE-OPTS: the NIO_ registry, PLANS/NEW-IMAGE-DIALOG.md "Round 5").
#
#   - each option shows the live value until it is set; click / right-click /
#     middle-click (back to as it was) set it in the dialog (NEWIMGO line)
#   - OK applies the set ones to DRAW (the dock dump's NEWSET line: every
#     option's live value) - for that picture only: DRAW.cfg keeps the user's
#     own values (R4-97; the next picture puts them back: new-image-picture-only.sh)
#   - a USER preset saves every option (.nip KEY=VALUE)
#
# Covered so far: FG / BG paint colours, PALETTE RANDOM, GRID colour / opacity,
# OVERLAYS (ALL, pixel grid, checks + their colours / strength), SNAPPING,
# CHARACTERS, TOOLS, PAINT, FILL, TEXT.
#
# The dialog writes <DOCK_DUMP>.newimg while it is up (NEWIMG / NEWIMGC /
# NEWIMGO); after OK the dock dump's NEWSET line. Presets go to a scratch
# XDG_DATA_HOME (QA sandboxes only the config folder).
#
# QA-TIMEOUT: 1500 (macOS ~1.4x, Windows ~1.5x Linux; every check passing at the 600 s cut, 2026-12-09)
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE TEXTMODE_ANSI_FG=-1 TEXTMODE_ANSI_BG=-1 TEXTMODE_PETSCII_FG=-1 TEXTMODE_PETSCII_BG=-1
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== NEW IMAGE: setup options ==="

NS_DIR="/tmp/draw-qa-newset-$$"
mkdir -p "$NS_DIR/data/DRAW/NEW-IMAGE-PRESETS"
NS_PRESETS="$NS_DIR/data/DRAW/NEW-IMAGE-PRESETS"
NS_OLD_XDG_DATA="${XDG_DATA_HOME-__unset__}"
export XDG_DATA_HOME="$NS_DIR/data"
# DRAW_DATA_DIR moves the data folder on every OS (CORE/PATHS) - XDG_DATA_HOME alone is
# Linux-only: Windows wrote the presets to %APPDATA% and never read the test's (2026-12-09)
export DRAW_DATA_DIR="$NS_DIR/data/DRAW"
command -v cygpath >/dev/null && DRAW_DATA_DIR=$(cygpath -w "$DRAW_DATA_DIR")
draw_quit; draw_settle
draw_launch 15
wait_for 1.2 "DRAW up with a scratch data folder"
NI_F="$DK_DUMP.newimg"

ni_read() { read -r _ NI_OPEN NI_RES NI_W NI_H _ _ _ _ _ _ _ _ _ _ _ NI_FOC NI_LIST _ <<< "$(grep -m1 '^NEWIMG ' "$NI_F" 2>/dev/null)"; }
ni_xy() { # CONTROL -> NX NY, its centre (viewport px)
    local l; l=$(grep -m1 "^NEWIMGC $1 " "$NI_F" 2>/dev/null)
    read -r _ _ cx cy cw ch <<< "$l"
    NX=$(( ${cx:-0} + ${cw:-0} / 2 )); NY=$(( ${cy:-0} + ${ch:-0} / 2 ))
}
ni_click() { ni_xy "$1"; click "$NX" "$NY"; wait_for 0.35 "click $1"; ni_read; }
ni_rclick() { ni_xy "$1"; right_click "$NX" "$NY"; wait_for 0.35 "right-click $1"; ni_read; }
ni_mclick() { ni_xy "$1"; middle_click "$NX" "$NY"; wait_for 0.35 "middle-click $1"; ni_read; }
ni_open() { # Ctrl+N, then wait for the dialog's first dump (a heavy font can make it slow to open)
    local t; rm -f "$NI_F"; key ctrl+n; wait_for 1.0 "File > New"
    for t in 1 2 3 4 5 6 7 8 9 10 11 12; do ni_read; [[ "$NI_OPEN" == 1 ]] && break; wait_for 0.5 "dialog dump"; done
    wait_for 0.2 "settle"; ni_read
}
ni_type() { # FIELD TEXT
    ni_xy "$1"; click "$NX" "$NY"; wait_for 0.25 "focus $1"
    key End; key BackSpace BackSpace BackSpace BackSpace BackSpace BackSpace BackSpace BackSpace BackSpace BackSpace BackSpace BackSpace
    type_text "$2"; wait_for 0.3 "typed $2"; ni_read
}
# the dialog's value of option KEY ("" = not set: it keeps the live value)
no_get() { grep -m1 '^NEWIMGO ' "$NI_F" 2>/dev/null | tr '|' '\n' | grep -m1 "^$1=.*\*\$" | sed "s/^$1=//; s/\*\$//"; }
# DRAW's live value of option KEY (the dock dump's NEWSET line)
ns_get() {
    { hover 300 250; wait_for 0.15 "render"; hover 303 251; wait_for 0.25 "render"; } >&2
    grep -m1 '^NEWSET ' "$DK_DUMP" 2>/dev/null | tr '|' '\n' | grep -m1 "^$1=" | sed "s/^$1=//"
}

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
ni_ctl() { grep -m1 "^NEWIMGC $1 " "$NI_F" 2>/dev/null; }
ni_slide() { # SLIDER FRACTION(0..100): click that far along its track (track = w - 24)
    local l; l=$(ni_ctl "$1"); read -r _ _ cx cy cw ch <<< "$l"
    click $(( cx + (cw - 24) * $2 / 100 )) $(( cy + ch / 2 )); wait_for 0.35 "slide $1"; ni_read
}
nx_show() { read -r _ NX_SHOW _ <<< "$(grep -m1 '^NEWIMGX ' "$NI_F" 2>/dev/null)"; echo "$NX_SHOW"; }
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

# --- TOOLS: START WITH (a list), BRUSH SIZE, SHAPE, EDGES (AA / PIXEL PERFECT exclude each other) ---
ni_pick() { # NAME - click the open list's row of that name (wheeling the list until it shows)
    local names i n
    for n in 1 2 3 4 5 6 7 8 9 10; do
        names=$(grep -m1 '^NEWIMGL ' "$NI_F" | sed 's/^[^|]*//')
        i=$(echo "$names" | tr '|' '\n' | sed '1d' | grep -n -x -F "$1" | head -1 | cut -d: -f1)
        [[ -n "$i" ]] && break
        ni_xy ROW1
        if (( n <= 3 )); then scroll_up "$NX" "$NY"; scroll_up "$NX" "$NY"; scroll_up "$NX" "$NY"; else scroll_down "$NX" "$NY"; scroll_down "$NX" "$NY"; fi
        wait_for 0.3 "wheel the list"
    done
    ni_click "ROW${i:-0}"
}
NS_T0="$(ns_get TOOL) $(ns_get BRUSH_SIZE) $(ns_get BRUSH_SHAPE) $(ns_get ANTIALIAS) $(ns_get PIXEL_PERFECT)"
ni_open
ni_click OPT:TOOL
[[ "$NI_LIST" == 1 ]] && grep -q '^NEWIMGL .*|BRUSH|DOT|' "$NI_F" && pass "START WITH opens the tool list" || fail "tool list: $(grep '^NEWIMGL' "$NI_F")"
ni_pick TEXT
ni_type OPT:BRUSH_SIZE 7; key Tab; wait_for 0.3 "Tab"
ni_click OPT:BRUSH_SHAPE:ROUND
ni_click OPT:PIXEL_PERFECT
ni_click OPT:ANTIALIAS
[[ "$(no_get ANTIALIAS)" == 1 && "$(no_get PIXEL_PERFECT)" == 0 ]] && pass "AA on turns PIXEL PERFECT off" || fail "aa/pp: $(grep '^NEWIMGO' "$NI_F")"
NS_T1="$(no_get TOOL) $(no_get BRUSH_SIZE) $(no_get BRUSH_SHAPE) $(no_get ANTIALIAS) $(no_get PIXEL_PERFECT)"
[[ "$NS_T1" == "TEXT 7 ROUND 1 0" ]] && pass "TEXT, 7 px, ROUND, AA set" || fail "tools: $NS_T1"
ni_click OK
NS_T2="$(ns_get TOOL) $(ns_get BRUSH_SIZE) $(ns_get BRUSH_SHAPE) $(ns_get ANTIALIAS) $(ns_get PIXEL_PERFECT)"
[[ "$NS_T2" == "TEXT 7 ROUND 1 0" ]] && pass "OK: the new image starts with the Text tool, a 7 px round brush, AA" || fail "tools applied: $NS_T2 / $(grep '^NEWDOC' "$DK_DUMP")"
read -r t0 b0 h0 a0 p0 <<< "$NS_T0"
ni_open; ni_click OPT:TOOL; ni_pick "$t0"; ni_type OPT:BRUSH_SIZE "$b0"; key Tab; wait_for 0.3 "Tab"; ni_click "OPT:BRUSH_SHAPE:$h0"
[[ "$a0" == 0 ]] && ni_click OPT:ANTIALIAS
[[ "$p0" == 1 ]] && ni_click OPT:PIXEL_PERFECT
ni_click OK
NS_T3="$(ns_get TOOL) $(ns_get BRUSH_SIZE) $(ns_get BRUSH_SHAPE) $(ns_get ANTIALIAS) $(ns_get PIXEL_PERFECT)"
[[ "$NS_T3" == "$NS_T0" ]] && pass "and back: $NS_T0" || fail "tools restore: $NS_T0 -> $NS_T3"

# --- PAINT: mode, the drawer's bins (a picture beside each number), PATTERN TILE, the MyPaint brush ---
NS_P0="$(ns_get PAINT_MODE) $(ns_get PATTERN_TILE)"
ni_open
ni_click OPT:PAINT_MODE:PATTERN
ni_type OPT:PATTERN_SLOT 3; key Tab; wait_for 0.3 "Tab"
ni_click OPT:PATTERN_TILE
ni_click OPT:MYPAINT_BRUSH
[[ "$NI_LIST" == 1 ]] && pass "MYPAINT opens the brush list" || fail "mypaint list: $(grep '^NEWIMGL' "$NI_F" | cut -c1-120)"
ni_click ROW3
NS_MYP=$(no_get MYPAINT_BRUSH)
NS_P1="$(no_get PAINT_MODE) $(no_get PATTERN_SLOT) $(no_get PATTERN_TILE)"
[[ "$NS_P1" == "PATTERN 3 $(( 1 - ${NS_P0##* } ))" && -n "$NS_MYP" ]] && pass "PATTERN, bin 3, TILE toggled, MyPaint $NS_MYP" || fail "paint: $NS_P1 myp [$NS_MYP]"
screenshot "new-image-setup-paint"
ni_click OK
NS_P2="$(ns_get PAINT_MODE) $(ns_get PATTERN_SLOT) $(ns_get PATTERN_TILE)"
[[ "$NS_P2" == "$NS_P1" && "$(ns_get MYPAINT_BRUSH)" == "$NS_MYP" ]] && pass "OK: pattern mode with bin 3, the tile view, the MyPaint brush" || fail "paint applied: $NS_P2 myp [$(ns_get MYPAINT_BRUSH)]"
ni_open; ni_click OPT:PAINT_MODE:BRUSH; ni_type OPT:BRUSH_SLOT 2; key Tab; wait_for 0.3 "Tab"; ni_click OPT:PATTERN_TILE; ni_click OK
# (DRAW ships the brush bins empty: an empty bin leaves the plain brush)
[[ "$(ns_get PAINT_MODE) $(ns_get BRUSH_SLOT) $(ns_get PATTERN_TILE)" == "BRUSH 0 ${NS_P0##* }" ]] && pass "BRUSH mode; brush bin 2 is empty - the plain brush; TILE back" || fail "brush bin: $(grep '^NEWSET' "$DK_DUMP" | tr '|' '\n' | grep -E 'PAINT|SLOT|TILE' | tr '\n' ' ')"
ni_open; ni_click OK
[[ "$(ns_get PAINT_MODE) $(ns_get PATTERN_TILE)" == "$NS_P0" ]] && pass "and a plain New: $NS_P0" || fail "paint restore: $(ns_get PAINT_MODE) $(ns_get PATTERN_TILE)"

# --- FILL: ADJUST, GRID CELLS ---
NS_F0="$(ns_get FILL_ADJUST) $(ns_get FILL_CELL)"
ni_open; ni_click OPT:FILL_ADJUST; ni_click OPT:FILL_CELL
NS_F1="$(no_get FILL_ADJUST) $(no_get FILL_CELL)"
read -r f0 c0 <<< "$NS_F0"
[[ "$NS_F1" == "$(( 1 - f0 )) $(( 1 - c0 ))" ]] && pass "FILL ADJUST / GRID CELLS toggled ($NS_F0 -> $NS_F1)" || fail "fill: $NS_F0 -> $NS_F1"
ni_click OK
[[ "$(ns_get FILL_ADJUST) $(ns_get FILL_CELL)" == "$NS_F1" ]] && pass "OK: fill adjust and cell fill as set" || fail "fill applied: $(ns_get FILL_ADJUST) $(ns_get FILL_CELL)"
ni_open; ni_click OPT:FILL_ADJUST; ni_click OPT:FILL_CELL; ni_click OK
[[ "$(ns_get FILL_ADJUST) $(ns_get FILL_CELL)" == "$NS_F0" ]] && pass "and back: $NS_F0" || fail "fill restore: $(ns_get FILL_ADJUST) $(ns_get FILL_CELL)"

# --- TEXT: font (RANDOM), size, styles, align, outline / shadow, Character Mode ---
NS_X0="$(ns_get TEXT_BOLD) $(ns_get TEXT_ALIGN) $(ns_get TEXT_OUTLINE) $(ns_get TEXT_SHADOW_X)"
ni_open
ni_type OPT:FONT_SIZE 16; key Tab; wait_for 0.3 "Tab"
ni_click OPT:TEXT_BOLD; ni_click OPT:TEXT_ALIGN:CENTER; ni_click OPT:TEXT_OUTLINE
ni_type OPT:TEXT_SHADOW_X 3; key Tab; wait_for 0.3 "Tab"
NS_X1="$(no_get FONT_SIZE) $(no_get TEXT_BOLD) $(no_get TEXT_ALIGN) $(no_get TEXT_OUTLINE) $(no_get TEXT_SHADOW_X)"
read -r b0 _ o0 _ <<< "$NS_X0"
[[ "$NS_X1" == "16 $(( 1 - b0 )) CENTER $(( 1 - o0 )) 3" ]] && pass "TEXT: size 16, bold, centre, outline, shadow X 3 set" || fail "text: $NS_X1"
screenshot "new-image-setup-text"
ni_click OK
NS_X2="$(ns_get FONT_SIZE) $(ns_get TEXT_BOLD) $(ns_get TEXT_ALIGN) $(ns_get TEXT_OUTLINE) $(ns_get TEXT_SHADOW_X)"
[[ "$NS_X2" == "$NS_X1" ]] && pass "OK: the Text tool's bar has them ($(ns_get FONT))" || fail "text applied: $NS_X2 (font $(ns_get FONT))"
NS_FONTS=""
for t in 1 2 3; do
    ni_open; ni_click OPT:FONT
    [[ "$t" == 1 ]] && { [[ "$NI_LIST" == 1 ]] && pass "FONT: the font list" || fail "font list: $(grep '^NEWIMGL' "$NI_F" | cut -c1-100)"; }
    if [[ "$t" == 1 ]]; then # type-ahead, End, Home
        type_text "ti"; wait_for 0.4 "type-ahead"
        grep -m1 '^NEWIMGL ' "$NI_F" | sed 's/^[^|]*|//' | cut -d'|' -f1 | grep -qi '^ti' && pass "typing in the list jumps to the first font starting TI ($(grep -m1 '^NEWIMGL ' "$NI_F" | sed 's/^[^|]*|//' | cut -d'|' -f1))" || fail "type-ahead: $(grep '^NEWIMGL' "$NI_F" | cut -c1-100)"
        key End; wait_for 0.3 "End"; read -r _ _ NL_TOP NL_ROWS _ <<< "$(grep -m1 '^NEWIMGL ' "$NI_F")"
        key Home; wait_for 0.3 "Home"
        grep -q '^NEWIMGL 3 0 .*|\*RANDOM\*|' "$NI_F" && [[ "${NL_TOP:-0}" -gt 100 ]] && pass "End: the last fonts (top $NL_TOP); Home: RANDOM first" || fail "home/end: top $NL_TOP $(grep '^NEWIMGL' "$NI_F" | cut -c1-80)"
    fi
    key Home; wait_for 0.3 "Home"
    ni_click ROW1
    [[ "$t" == 1 ]] && { [[ "$(no_get FONT)" == '*RANDOM*' ]] && pass "FONT RANDOM picked" || fail "font random: [$(no_get FONT)]"; }
    ni_click OK
    NS_FONTS="$NS_FONTS|$(ns_get FONT)"
done
[[ "$NS_FONTS" != *"||"* && "$(echo "$NS_FONTS" | tr '|' '\n' | sed '/^$/d' | sort -u | wc -l)" -ge 2 ]] \
    && pass "RANDOM font: a font each time ($NS_FONTS)" || fail "random fonts: $NS_FONTS"
NS_X3="$(ns_get TEXT_BOLD) $(ns_get TEXT_ALIGN) $(ns_get TEXT_OUTLINE) $(ns_get TEXT_SHADOW_X)"
[[ "$NS_X3" == "$NS_X0" ]] && pass "the next pictures put the text styles back by themselves ($NS_X3 - a setup is for its picture only, R4-97)" || fail "text styles after the next New: $NS_X3, wanted $NS_X0"
ni_open; ni_click OPT:CHAR_MODE; ni_click OK
[[ "$(ns_get CHAR_MODE) $(ns_get CHARMAP) $(ns_get CHAR_GRID) $(ns_get CHAR_SNAP)" == "1 1 1 1" ]] && pass "CHARACTERS (Character Mode): the map, the char grid and snap with it" || fail "char mode: $(ns_get CHAR_MODE) $(ns_get CHARMAP) $(ns_get CHAR_GRID) $(ns_get CHAR_SNAP)"
ni_open; ni_click OPT:CHAR_MODE; ni_click OPT:CHARMAP
ni_click OK
[[ "$(ns_get CHAR_MODE) $(ns_get CHARMAP) $(ns_get CHAR_GRID) $(ns_get TEXT_BOLD) $(ns_get TEXT_ALIGN) $(ns_get TEXT_OUTLINE) $(ns_get TEXT_SHADOW_X)" == "0 0 0 $NS_X0" ]] \
    && pass "and back: Character Mode off (char grid with it), map off, text styles as they were" || fail "text restore: $(ns_get CHAR_MODE) $(ns_get CHARMAP) $(ns_get CHAR_GRID) $(ns_get TEXT_BOLD) $(ns_get TEXT_ALIGN) $(ns_get TEXT_OUTLINE) $(ns_get TEXT_SHADOW_X)"

# --- the rest of the Text tool + a gradient bin, from a preset file (every option is applied somewhere) ---
NS_TK="TEXT_AA TEXT_ITALIC TEXT_UNDERLINE TEXT_STRIKE TEXT_MONO TEXT_OUTLINE_COLOR TEXT_OUTLINE_SIZE TEXT_SHADOW_COLOR TEXT_SHADOW_Y PAINT_MODE GRADIENT_SLOT"
NS_TV="1 1 1 1 1 FF0000FF 3 00FF00FF -4 GRADIENT 2"
NS_T0=""; for k in $NS_TK; do NS_T0="$NS_T0 $(ns_get $k)"; done
nt_write() { # NAME VALUES... - a preset file setting NS_TK to the values
    local f="$NS_PRESETS/$1.nip" i=0 k; shift
    local vals=("$@")
    printf "WIDTH=32\nHEIGHT=32\n" > "$f"
    for k in $NS_TK; do printf "%s=%s\n" "$k" "${vals[$i]}" >> "$f"; i=$((i + 1)); done
}
nt_load() { # NAME - pick it from the preset list, OK
    ni_open; ni_click LIST
    local r t
    for t in 1 2 3 4; do # the dump can lag the click a frame
        r=$(grep -m1 '^NEWIMGL ' "$NI_F" | sed 's/^[^|]*//' | tr '|' '\n' | sed '1d' | grep -n -x -F "$1" | cut -d: -f1)
        [[ -n "$r" ]] && break
        wait_for 0.3 "list dump"; ni_read
    done
    [[ -n "$r" ]] || info "nt_load $1: not in [$(grep -m1 '^NEWIMGL ' "$NI_F")] ($(ls "$NS_PRESETS" | tr '\n' ','))"
    ni_click "ROW${r:-0}"; ni_click OK
}
nt_write "QA Text" $NS_TV
nt_load "QA Text"
NS_T1=""; for k in $NS_TK; do NS_T1="$NS_T1 $(ns_get $k)"; done
[[ "$NS_T1" == " $NS_TV" ]] && pass "TEXT AA / ITALIC / UNDERLINE / STRIKE / MONO, outline colour + size, shadow colour + Y, a gradient bin: applied ($NS_T1)" || fail "text rest: [$NS_T1] want [ $NS_TV]"
nt_write "QA Text Back" $NS_T0
nt_load "QA Text Back"
NS_T2=""; for k in $NS_TK; do NS_T2="$NS_T2 $(ns_get $k)"; done
[[ "$NS_T2" == "$NS_T0" ]] && pass "and back ($NS_T0)" || fail "text rest restore: [$NS_T2] want [$NS_T0]"
rm -f "$NS_PRESETS/QA Text.nip" "$NS_PRESETS/QA Text Back.nip"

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
# Rick 2026-12-07); anything else set is ANSI's riding along
NS_KEPT=$(grep -m1 '^NEWIMGO ' "$NI_F" | tr '|' '\n' | grep '\*$' | grep -vxE '(CHAR_MODE|CHAR_GRID|CHAR_SNAP|TEXTMODE)=0\*' | tr '\n' ' ')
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
no_val() { grep -m1 '^NEWIMGO ' "$NI_F" 2>/dev/null | tr '|' '\n' | grep -m1 "^$1=" | sed "s/^$1=//; s/\*\$//"; } # KEY: the value shown, set or live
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

draw_quit; draw_settle
if [[ "$NS_OLD_XDG_DATA" == __unset__ ]]; then unset XDG_DATA_HOME; else export XDG_DATA_HOME="$NS_OLD_XDG_DATA"; fi
unset DRAW_DATA_DIR
rm -rf "$NS_DIR" "$NI_F"
info "=== NEW IMAGE: setup options: done ==="
