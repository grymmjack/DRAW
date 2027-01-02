#!/bin/bash
# =============================================================================
# textbar-list-keys.sh - QA test: the Text bar's lists (FONT and its folders, STYLE, the
#   TEXTMODE lists) take the keys as the menus do: arrows, Enter, Esc, Right into a folder,
#   Left back, a letter to the next row that starts with it. None of them types into the text.
# Dump: TBDDK 1 <in a folder> <rows> <lit> <in use> <name>; TEXTBAR; TMBC / TMB.
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE TEXTMODE_ANSI_FG=-1 TEXTMODE_ANSI_BG=-1 TEXTMODE_PETSCII_FG=-1 TEXTMODE_PETSCII_BG=-1
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== Text bar lists: the keys ==="
dk_begin
rd() { dk_settle; ON=0 SUB=0 ROWS=0 LIT=-1 USED=-1 NAME=""; read -r _ ON SUB ROWS LIT USED NAME <<< "$(grep -m1 '^TBDDK ' "$DK_DUMP")"; ON=${ON:-0}; }
k() { key "$1"; wait_for 0.3 "$1"; rd; }
say() { echo "row $LIT of $ROWS '$NAME' (folder $SUB, in use $USED)"; }

key t; wait_for 0.6 "the text tool"; dk_park; dk_settle
read -r _ _ T_X T_Y _ _ _ T_FX T_FW _ T_FY _ _ T_SX T_SY _ <<< "$(grep -m1 '^TEXTBAR ' "$DK_DUMP")"
read -r _ CR_X CR_Y CR_W CR_H <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"
CX=$(( CR_X + CR_W / 2 )); CY=$(( CR_Y + CR_H / 2 ))
fonts() { click $(( T_FX + T_FW / 2 )) $(( T_FY + 6 )); wait_for 0.6 "the font list"; rd; [[ "$ON" == 1 ]] || fail "the font list did not open"; }

click "$CX" "$CY"; wait_for 0.5 "a text layer"; type_text "ABC"; dk_settle
fonts; (( ROWS > 1 )) && pass "the font list is open: $ROWS rows" || fail "rows: $(say)"
U=$USED; k Down
[[ "$LIT" -ge 0 && ( "$U" -lt 0 || "$LIT" == "$U" ) ]] && pass "the first Down lights what is in use: $(say)" || fail "Down: $(say)"
A=$LIT; k Down; [[ "$LIT" != "$A" ]] && pass "Down: the next: $(say)" || fail "Down stays: $(say)"
k Up; [[ "$LIT" == "$A" ]] && pass "Up: back" || fail "Up: $(say)"
# to a folder
for i in $(seq 1 "$ROWS"); do k Right; [[ "$SUB" == 1 ]] && break; k Down; done
[[ "$SUB" == 1 && "$LIT" -ge 0 ]] && pass "Right goes into a folder: $(say)" || fail "no folder: $(say)"
screenshot "text-list-folder"
# a pixel or two is a bumped desk, not a move: the row lit by the key stays
x=$(( T_FX + T_FW / 2 )); y=$(( T_FY + 6 )); N="$NAME"
hover $(( x + 1 )) "$y"; qa_frames 3 0.3; rd; hover "$x" "$y"; qa_frames 3 0.3
[[ "$SUB" == 1 && "$NAME" == "$N" ]] && pass "the pointer moved by a pixel: still $(say)" || fail "a pixel let go of the row: $(say)"
k Down; F="$NAME"; k Left; [[ "$ON" == 1 && "$SUB" == 0 ]] && pass "Left: back on the folder $NAME" || fail "Left: $(say)"
FOLDER="$NAME"; k Right; k Escape; [[ "$ON" == 1 && "$SUB" == 0 && "$NAME" == "$FOLDER" ]] && pass "Esc: out of the folder first" || fail "Esc: on=$ON $(say)"
L="${FOLDER:0:1}"; k "${L,,}"; [[ "${NAME:0:1}" == "$L" || "${NAME:0:1}" == "${L,,}" ]] && pass "the letter $L: $(say)" || fail "letter $L: $(say)"
k Escape; [[ "$ON" == 0 ]] && pass "Esc closes the list" || fail "still open: $(say)"

# Enter uses a font of a folder; opened again, that one is in use
fonts; for i in $(seq 1 "$ROWS"); do k Right; [[ "$SUB" == 1 ]] && break; k Down; done
k Down; F="$NAME"; k Return
[[ "$ON" == 0 ]] && pass "Enter uses $F and closes" || fail "Enter: $(say)"
key Escape; wait_for 0.4 "a font warning, if there was one"; dk_settle
fonts; k Down; k Right; [[ "$NAME" == "$F" ]] && pass "opened again it starts there: $(say)" || fail "not '$F': $(say)"
k Escape; k Escape

# the machines' own text fonts have a row in the list itself, not only in BITMAP (Rick 2027-01-01)
font_is() { dk_settle; grep -m1 '^TBFONT ' "$DK_DUMP" | cut -d' ' -f5-; }
to_font() { local i; for i in $(seq 1 "$ROWS"); do k "$1"; [[ "$NAME" == "$2" ]] && return; done; fail "no row '$2' in the list: $(say)"; }
fonts; to_font p "PETSCII PET 8x8"; to_font p "PETSCII shifted 8x8"; to_font p "PETSCII unshifted 8x8"; to_font a "ATARI ST 09PT 8x8"; to_font a "ATARI ST 10PT 8x16"; to_font a "ATASCII 8x8"
[[ "$SUB" == 0 ]] && pass "in the list itself: $(say)" || fail "ATASCII: $(say)"; screenshot "text-list-native"
k Return; key Escape; wait_for 0.4 "a font warning, if there was one"; [[ "$(font_is)" == "ATASCII 8x8" ]] && pass "Enter uses it" || fail "font [$(font_is)]"
fonts; k Down; [[ "$SUB" == 0 && "$NAME" == "ATASCII 8x8" ]] && pass "opened again it starts on that row" || fail "starts on $(say)"; k Escape
SEEN=""; for i in 1 2 3 4 5 6; do scroll_up $(( T_FX + T_FW / 2 )) $(( T_FY + 6 )); wait_for 0.3 "wheel"; SEEN+="$(font_is)"$'\n'; done; dk_park
[[ "$(sort -u <<< "${SEEN%$'\n'}" | wc -l)" == 6 ]] && pass "the wheel walks on, six other fonts" || fail "the wheel goes round: $SEEN"

# the text did not get any of it
key Escape; key Escape; dk_settle; click "$CX" $(( CY + 40 )); wait_for 0.5 "a text"; type_text "XY"; wait_for 0.4 "typed"; dk_settle
snap_region "$CR_X" "$CR_Y" "$CR_W" $(( CR_H / 2 + 30 )) "before"; B="$SNAP_RESULT"
fonts; k a; k q; k Down; k Escape; k Escape; dk_settle; dk_park
[[ "$ON" == 0 ]] && pass "closed" || fail "open: $(say)"
snap_region "$CR_X" "$CR_Y" "$CR_W" $(( CR_H / 2 + 30 )) "after"; assert_regions_same "$B" "$SNAP_RESULT" "letters for the list are not typed into the text"

# STYLE
click $(( T_SX + 6 )) $(( T_SY + 6 )); wait_for 0.5 "the style list"; rd
if [[ "$ON" == 1 ]]; then k Down; [[ "$NAME" == DEFAULT || "$LIT" -ge 0 ]] && pass "STYLE: $(say)" || fail "STYLE: $(say)"; k Escape
else fail "the STYLE list did not open"; fi
key Escape; key Escape; dk_settle

# TEXTMODE's KIND
read -r _ _ x y w _ <<< "$(grep -m1 '^TMBC 1 ' "$DK_DUMP")"; click $(( x + w / 2 )) $(( y + 6 )); wait_for 0.6 "TEXTMODE on"; dk_settle
KD="$(grep -m1 '^TMB ' "$DK_DUMP" | cut -d' ' -f3)"
read -r _ _ x y w _ <<< "$(grep -m1 '^TMBC 2 ' "$DK_DUMP")"; click $(( x + w / 2 )) $(( y + 6 )); wait_for 0.5 "KIND"; rd
[[ "$ON" == 1 && "$ROWS" == 6 ]] && pass "KIND: $(say)" || fail "KIND did not open: on=$ON $(say)"
k p; P="$NAME"; [[ "$P" == P* ]] && pass "P: PETSCII" || fail "P: $(say)"
k Return; K2="$(grep -m1 '^TMB ' "$DK_DUMP" | cut -d' ' -f3)"
[[ "$ON" == 0 && "$K2" != "$KD" ]] && pass "Enter: the kind is $P ($KD -> $K2)" || fail "Enter: on=$ON kind $KD -> $K2"
screenshot "text-list-kind"
assert_no_crash
