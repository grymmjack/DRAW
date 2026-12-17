#!/bin/bash
# =============================================================================
# new-image-setup-tools.sh — QA test: File > New's setup options (NEW IMAGE round 5,
# GUI/NEW-IMAGE-OPTS: the NIO_ registry, PLANS/NEW-IMAGE-DIALOG.md "Round 5") - tools, paint, fill, text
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
# QA-TIMEOUT: 600   # Linux ~100 s; macOS ~1.4x, Windows ~1.5x
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE TEXTMODE_ANSI_FG=-1 TEXTMODE_ANSI_BG=-1 TEXTMODE_PETSCII_FG=-1 TEXTMODE_PETSCII_BG=-1
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
source "$DRAW_ROOT/QA/new-image-setup-lib.sh"
info "=== NEW IMAGE: setup options - tools, paint, fill, text ==="
ns_begin

# --- TOOLS: START WITH (a list), BRUSH SIZE, SHAPE, EDGES (AA / PIXEL PERFECT exclude each other) ---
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

assert_no_crash
ns_end
info "=== NEW IMAGE: setup options (2/3): done ==="
