#!/bin/bash
# =============================================================================
# new-image-dialog.sh — QA test: File > New, the NEW IMAGE dialog
# (GUI/NEW-IMAGE.BM, DRW_new_document in TOOLS/DRW.BM; PLANS/NEW-IMAGE-DIALOG.md).
#
#   - opens on the factory values (320 x 200, its tile lit, WIDTH focused, preset DEFAULT)
#   - a tile sets the size; typed sizes (Tab moves on, out of range is clamped);
#     the wheel nudges (Shift: 10); middle-click puts a field back
#   - # FRAMES / # LAYERS / grid type / snap / centre / grid size / offset
#   - SAVE a preset, Esc cancels (the document is untouched), the list loads it,
#     OK makes it: a 4-frame sheet, 3 layers, the grid as set
#   - a preset file with a red BG fills layer 1 red; right-click BG = clear
#   - double-click a tile makes the image at once; the close X cancels
#   - a DEFAULT preset is what the dialog opens with; deleting it (asks) goes
#     back to the factory values
#   - PALETTE (list / wheel / middle-click), PIXEL 1X1 / 2X1 (2X1 sets a 2 x 1
#     snapped grid and hides it; 1X1 shows it as it was), grid SHOW; a preset
#     carries them; OK: the palette, a 2 x 1 FG brush on the Brush tool, the grid shown
#   - New zooms to fit, as Open does (an 8 x 8 image comes up big)
#   - the tabs: SYSTEMS loads a shipped preset (C=64 MULTICOLOR: 320 x 200, 2X1,
#     C=64 palette), double-click makes one (COMMANDER X16); USER lists the saved presets
#     and loads one; QB has the SCREEN modes (SCREEN 13: 320 x 200, VGA); COMMON
#     shows the size tiles again
#
# The dialog writes <DOCK_DUMP>.newimg while it is up (NEWIMG / NEWIMGC / NEWIMGP);
# after OK the dock dump's CANVAS / LAYER / ANIM / GRID / GRIDM / L1PX lines.
# Presets go to a scratch XDG_DATA_HOME (QA sandboxes only the config folder).
#
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== NEW IMAGE dialog ==="

NI_DIR="/tmp/draw-qa-newimg-$$"
mkdir -p "$NI_DIR/data/DRAW/NEW-IMAGE-PRESETS"
NI_PRESETS="$NI_DIR/data/DRAW/NEW-IMAGE-PRESETS"
NI_OLD_XDG_DATA="${XDG_DATA_HOME-__unset__}"
export XDG_DATA_HOME="$NI_DIR/data"
# DRAW_DATA_DIR moves the data folder on every OS (CORE/PATHS) - XDG_DATA_HOME alone is
# Linux-only: Windows wrote the presets to %APPDATA% and never read the test's (2026-12-09)
export DRAW_DATA_DIR="$NI_DIR/data/DRAW"
command -v cygpath >/dev/null && DRAW_DATA_DIR=$(cygpath -w "$DRAW_DATA_DIR")
draw_quit; draw_settle
draw_launch 15
wait_for 1.2 "DRAW up with a scratch data folder"
NI_F="$DK_DUMP.newimg"

ni_read() { # the dialog's NEWIMG line -> NI_* (and the preset list)
    read -r _ NI_OPEN NI_RES NI_W NI_H NI_BG NI_FR NI_LY NI_GM NI_GW NI_GH NI_SNAP NI_AL NI_OX NI_OY NI_TILE NI_FOC NI_LIST NI_REST <<< "$(grep -m1 '^NEWIMG ' "$NI_F" 2>/dev/null)"
    NI_NAME=$(grep -m1 '^NEWIMG ' "$NI_F" 2>/dev/null | sed 's/.*|//')
    NI_PL=$(grep -m1 '^NEWIMGP ' "$NI_F" 2>/dev/null)
}
ni_s() { echo "open $NI_OPEN res $NI_RES ${NI_W}x$NI_H bg $NI_BG fr $NI_FR ly $NI_LY grid $NI_GM ${NI_GW}x$NI_GH snap $NI_SNAP al $NI_AL off $NI_OX,$NI_OY tile $NI_TILE foc $NI_FOC list $NI_LIST name [$NI_NAME]"; }
ni_xy() { # CONTROL -> NX NY, its centre (viewport px)
    ni_reveal "$1"
    local l; l=$(grep -m1 "^NEWIMGC $1 " "$NI_F" 2>/dev/null)
    read -r _ _ cx cy cw ch <<< "$l"
    NX=$(( ${cx:-0} + ${cw:-0} / 2 )); NY=$(( ${cy:-0} + ${ch:-0} / 2 ))
}
ni_click() { ni_xy "$1"; click "$NX" "$NY"; wait_for 0.35 "click $1"; ni_read; }
ni_type() { # FIELD TEXT - replace a field's text (Tab after it moves on and puts it in range)
    ni_xy "$1"; click "$NX" "$NY"; wait_for 0.25 "focus $1"
    key End; key BackSpace BackSpace BackSpace BackSpace BackSpace BackSpace BackSpace BackSpace BackSpace BackSpace BackSpace BackSpace
    type_text "$2"; wait_for 0.3 "typed $2"; ni_read
}
ni_open() { # Ctrl+N, then wait for the dialog's first dump (a heavy font can make it slow to open)
    local t; rm -f "$NI_F"; key ctrl+n; wait_for 1.0 "File > New"
    for t in 1 2 3 4 5 6 7 8 9 10 11 12; do ni_read; [[ "$NI_OPEN" == 1 ]] && break; wait_for 0.5 "dialog dump"; done
    wait_for 0.2 "settle"; ni_read
}
ni_closed() { # after an accepting click: wait (up to 6 s) for the closing dump - the
    # dialog makes the document before it writes it, slow under a full run's load
    local t; for t in $(seq 1 24); do ni_read; [[ "$NI_OPEN" != 1 ]] && break; wait_for 0.25 "closing"; done
}
ni_dbl() { # X Y LABEL - double-click (it accepts); under load the two clicks can read
    # as one (a frame longer than a click) and the dialog stays open, every check after
    # it failing behind it - the first click only picked the tile, so once more
    double_click "$1" "$2"; wait_for 0.9 "double-click $3"; ni_closed
    if [[ "$NI_OPEN" == 1 ]]; then
        info "$3: the double-click read as one click - once more"
        double_click "$1" "$2"; wait_for 0.9 "double-click $3 again"; ni_closed
    fi
}
doc_read() {
    { hover 300 250; wait_for 0.15 "render"; hover 303 251; wait_for 0.25 "render"; } >&2
    read -r _ D_W D_H _ <<< "$(grep -m1 '^CANVAS ' "$DK_DUMP")"
    read -r _ A_ON A_COUNT _ A_FW A_FH _ <<< "$(grep -m1 '^ANIM ' "$DK_DUMP")"
    read -r _ G_W G_H G_X G_Y _ <<< "$(grep -m1 '^GRID ' "$DK_DUMP")"
    read -r _ G_MODE G_SNAP G_AL _ <<< "$(grep -m1 '^GRIDM ' "$DK_DUMP")"
    read -r _ L1PX _ <<< "$(grep -m1 '^L1PX ' "$DK_DUMP")"
    D_LAYERS=$(grep -c '^LAYER ' "$DK_DUMP")
}
doc_s() { echo "canvas ${D_W}x$D_H anim $A_ON/$A_COUNT ${A_FW}x$A_FH layers $D_LAYERS grid ${G_W}x$G_H @$G_X,$G_Y mode $G_MODE snap $G_SNAP align $G_AL l1 $L1PX"; }

# --- opens on the factory values ---
ni_open
[[ "$NI_OPEN" == 1 && "$NI_W $NI_H" == "320 200" && "$NI_TILE" == 5 && "$NI_FOC" == 1 && "$NI_NAME" == DEFAULT && "$NI_FR $NI_LY" == "1 1" ]] \
    && pass "opens: 320 x 200 (its tile lit), 1 frame, 1 layer, WIDTH focused, preset DEFAULT" || fail "open: $(ni_s)"
screenshot "new-image-open"

# --- tiles, typing, Tab, clamping ---
ni_click TILE3
[[ "$NI_W $NI_H $NI_TILE" == "64 64 3" ]] && pass "the 64 x 64 tile sets the size" || fail "tile 3: $(ni_s)"
ni_type WIDTH 100; key Tab; wait_for 0.3 "Tab"; ni_read
[[ "$NI_W $NI_H $NI_TILE $NI_FOC" == "100 64 0 2" ]] && pass "typed WIDTH 100, Tab -> HEIGHT; no tile lit" || fail "typed width: $(ni_s)"
ni_type WIDTH 9999; key Tab; wait_for 0.3 "Tab"; ni_read
[[ "$NI_W" == 4096 ]] && pass "WIDTH 9999 is clamped to 4096 on leaving the field" || fail "clamp: $(ni_s)"
ni_xy HEIGHT; scroll_up "$NX" "$NY"; wait_for 0.3 "wheel"; ni_read
[[ "$NI_H" == 65 ]] && pass "wheel up over HEIGHT: +1" || fail "wheel: $(ni_s)"
shift_scroll_up "$NX" "$NY"; wait_for 0.3 "Shift+wheel"; ni_read
[[ "$NI_H" == 75 ]] && pass "Shift+wheel: +10" || fail "shift wheel: $(ni_s)"
ni_xy HEIGHT; middle_click "$NX" "$NY"; wait_for 0.3 "middle-click"; ni_read
[[ "$NI_H" == 200 ]] && pass "middle-click puts HEIGHT back to its starting value" || fail "middle: $(ni_s)"

# --- LINK (WIDTH / HEIGHT keep their shape) and FLIP (swap them) ---
ni_link() { grep -m1 '^NEWIMGO ' "$NI_F" 2>/dev/null | grep -q '|LINK=1[*|]' && echo 1 || echo 0; }
ni_click TILE5
ni_click FLIP
[[ "$NI_W $NI_H" == "200 320" ]] && pass "FLIP swaps WIDTH and HEIGHT" || fail "flip: $(ni_s)"
ni_click FLIP
[[ "$(ni_link)" == 0 ]] && pass "LINK starts off" || fail "link at open: $(grep '^NEWIMGO' "$NI_F")"
ni_click LINK
[[ "$(ni_link)" == 1 ]] && pass "LINK turns on" || fail "link on: $(grep '^NEWIMGO' "$NI_F")"
ni_type WIDTH 640; key Tab; wait_for 0.3 "Tab"; ni_read
[[ "$NI_W $NI_H" == "640 400" ]] && pass "linked: WIDTH 640 makes HEIGHT 400 (320 x 200's shape)" || fail "link width: $(ni_s)"
ni_xy HEIGHT; scroll_up "$NX" "$NY"; wait_for 0.3 "wheel"; ni_read
[[ "$NI_W $NI_H" == "642 401" ]] && pass "linked: the wheel on HEIGHT moves WIDTH too" || fail "link wheel: $(ni_s)"
ni_click FLIP
ni_type HEIGHT 320; key Tab; wait_for 0.3 "Tab"; ni_read
[[ "$NI_W $NI_H" == "200 320" ]] && pass "FLIP while linked: the link takes the new shape" || fail "link flip: $(ni_s)"
ni_click LINK
ni_type WIDTH 50; key Tab; wait_for 0.3 "Tab"; ni_read
[[ "$(ni_link) $NI_W $NI_H" == "0 50 320" ]] && pass "LINK off: WIDTH alone" || fail "link off: $(ni_link) $(ni_s)"

# --- the rest of the settings ---
ni_click TILE2
ni_type FRAMES 4
ni_type LAYERS 3
ni_click GTYPE1           # iso
ni_click SNAP
ni_click CENTER
ni_type GRIDW 16
ni_type GRIDH 8
ni_type OFFX -3
ni_type OFFY 2
key Tab; wait_for 0.3 "Tab"; ni_read
[[ "$NI_W $NI_H $NI_FR $NI_LY $NI_GM $NI_GW $NI_GH $NI_SNAP $NI_AL $NI_OX $NI_OY" == "32 32 4 3 2 16 8 -1 1 -3 2" ]] \
    && pass "frames 4, layers 3, iso grid 16 x 8, snap on, centre, offset -3,2" || fail "settings: $(ni_s)"

# --- SAVE a preset under a typed name ---
ni_type NAME "QA One"
ni_click SAVE
[[ -f "$NI_PRESETS/QA One.nip" && "$NI_PL" == *"|QA One"* ]] && pass "SAVE writes NEW-IMAGE-PRESETS/QA One.nip" || fail "save: [$NI_PL] $(ls "$NI_PRESETS")"
screenshot "new-image-set"

# --- Esc cancels: the document is untouched ---
doc_read; B_DOC="$D_W $D_H $D_LAYERS"
key Escape; wait_for 0.8 "cancel"; ni_read; doc_read
[[ "$NI_OPEN $NI_RES" == "0 0" && "$D_W $D_H $D_LAYERS" == "320 200 1" ]] && pass "Esc: cancelled, the document unchanged" || fail "cancel: $(ni_s) / $(doc_s)"

# --- reopen: the list loads the preset, OK makes it ---
ni_open
[[ "$NI_W $NI_H $NI_FR" == "320 200 1" ]] && pass "reopened on the factory values (no DEFAULT preset)" || fail "reopen: $(ni_s)"
ni_click LIST
[[ "$NI_LIST" == 1 ]] && pass "the preset list opens" || fail "list: $(ni_s)"
ni_click ROW1
[[ "$NI_LIST $NI_W $NI_H $NI_FR $NI_LY $NI_GM $NI_NAME" == "0 32 32 4 3 2 QA One" ]] && pass "picking QA One loads it" || fail "load: $(ni_s)"
ni_click OK
doc_read
[[ "$NI_OPEN $NI_RES" == "0 1" && "$D_W $D_H" == "128 32" && "$A_ON $A_COUNT $A_FW $A_FH" == "-1 4 32 32" ]] \
    && pass "OK: a 128 x 32 sheet of 4 frames of 32 x 32" || fail "sheet: $(doc_s)"
[[ "$D_LAYERS" == 3 ]] && pass "3 layers" || fail "layers: $(doc_s)"
[[ "$G_W $G_H $G_X $G_Y $G_MODE $G_SNAP $G_AL" == "16 8 -3 2 2 1 1" ]] && pass "the grid: iso 16 x 8 at -3,2, snap, centre" || fail "grid: $(doc_s)"
[[ "$L1PX" == 00000000 ]] && pass "layer 1 clear (BG transparent)" || fail "bg: $(doc_s)"
screenshot "new-image-sheet"

# --- a red BG from a preset file; right-click BG = clear ---
printf "WIDTH=8\nHEIGHT=8\nBG=FF0000FF\n" > "$NI_PRESETS/Red.nip"
ni_open; ni_click LIST; ni_click ROW2
[[ "$NI_NAME $NI_W $NI_H $NI_BG" == "Red 8 8 FF0000FF" ]] && pass "the Red preset: 8 x 8, red BG" || fail "red: $(ni_s)"
ni_click OK; doc_read
[[ "$D_W $D_H $L1PX $D_LAYERS $A_ON" == "8 8 FF0000FF 1 0" ]] && pass "OK: 8 x 8, layer 1 red, one layer, no frames" || fail "red doc: $(doc_s)"
read -r _ V_ZOOM _ <<< "$(grep -m1 '^VIEW ' "$DK_DUMP")"
(( ${V_ZOOM:-0} > 100 )) && pass "New zooms to fit: the 8 x 8 image at ${V_ZOOM}%" || fail "zoom after New: $(grep -m1 '^VIEW ' "$DK_DUMP")"
ni_open; ni_click LIST; ni_click ROW2
ni_xy BG; right_click "$NX" "$NY"; wait_for 0.3 "right-click BG"; ni_read
[[ "$NI_BG" == 00000000 ]] && pass "right-click BG COLOR: transparent" || fail "clear bg: $(ni_s)"
# BG COLOR left-click: DRAW's picker (themed, at the Color Mixer's Scale); a
# right-click on the picker is its Scale menu, after which it opens again at
# the new Scale; Enter there = OK (white: the colour a clear BG starts from)
MD="$DK_DUMP.modal"; rm -f "$MD"
ni_xy BG; click "$NX" "$NY"; wait_for 0.6 "the palette's chips"
# (R4-99: a palette in the dialog - CURRENT here - opens its chips first; MORE... is the picker)
grep -q '^NEWIMGK 1 BG ' "$NI_F" && pass "click BG COLOR: the palette's chips" || fail "no chips: $(grep -m1 '^NEWIMGK ' "$NI_F")"
ni_xy MORE; click "$NX" "$NY"; wait_for 1.5 "MORE...: the picker"
grep -q '^MODAL picker ' "$MD" && pass "click BG COLOR: the picker opens ($(head -1 "$MD"))" || fail "no picker: $(cat "$MD" 2>/dev/null)"
right_click $(( VP_W / 2 )) $(( VP_H / 2 )); wait_for 1.0 "the picker's menu"
grep -q '^MODAL pickmenu ' "$MD" && grep -q '^ROW 101 ' "$MD" && pass "right-click the picker: its Scale menu" || fail "no menu: $(cat "$MD" 2>/dev/null)"
read -r _ _ rx ry rw rh <<< "$(grep -m1 '^ROW 101 ' "$MD")"
click $(( rx + rw / 2 )) $(( ry + rh / 2 )); wait_for 1.5 "Scale 1x"
grep -q '^MODAL picker 1 ' "$MD" && pass "Scale: 1x - the picker opens again at 1x" || fail "rescale: $(cat "$MD" 2>/dev/null)"
key Return; wait_for 1.0 "picker OK"; ni_read
[[ "$NI_OPEN $NI_BG" == "1 FFFFFFFF" ]] && pass "picker OK: BG COLOR white, NEW IMAGE still open" || fail "picked: $(ni_s)"
ni_xy BG; right_click "$NX" "$NY"; wait_for 0.3 "clear BG again"; ni_read
ni_click OK; doc_read
[[ "$L1PX" == 00000000 ]] && pass "layer 1 clear" || fail "cleared doc: $(doc_s)"

# --- double-click a tile makes the image at once; the close X cancels ---
# (the document behind is the 8 x 8 one at 3200% - New zooms to fit: settle on
# the tile first, a slow first dialog frame can drop one of the 60 ms presses)
ni_open; ni_xy TILE6; hover "$NX" "$NY"; wait_for 0.5 "settle"; ni_dbl "$NX" "$NY" TILE6; doc_read
[[ "$NI_OPEN $NI_RES $D_W $D_H" == "0 1 320 240" ]] && pass "double-click 320 x 240: made at once" || fail "dbl: $(ni_s) / $(doc_s)"
ni_open; ni_click TILE1; ni_click CLOSE; doc_read
[[ "$NI_OPEN $NI_RES $D_W $D_H" == "0 0 320 240" ]] && pass "the close X cancels" || fail "close: $(ni_s) / $(doc_s)"

# --- DEFAULT: saved, it is what opens; deleted (asks), the factory values again ---
ni_open; ni_click TILE4; ni_type NAME DEFAULT; ni_click SAVE
[[ -f "$NI_PRESETS/DEFAULT.nip" ]] && pass "SAVE as DEFAULT" || fail "default save: $(ls "$NI_PRESETS")"
key Escape; wait_for 0.6 "cancel"
ni_open
[[ "$NI_W $NI_H $NI_NAME" == "128 128 DEFAULT" ]] && pass "the dialog opens with the DEFAULT preset" || fail "default open: $(ni_s)"
ni_click DELETE; key Return; wait_for 0.8 "Yes"; ni_read
[[ ! -f "$NI_PRESETS/DEFAULT.nip" && "$NI_PL" != *"|DEFAULT"* ]] && pass "X asks, then deletes DEFAULT" || fail "delete: [$NI_PL] $(ls "$NI_PRESETS")"
key Escape; wait_for 0.6 "cancel"
ni_open
[[ "$NI_W $NI_H" == "320 200" ]] && pass "without DEFAULT: the factory values" || fail "factory: $(ni_s)"
key Escape; wait_for 0.6 "cancel"

# --- PALETTE, PIXEL 1x1 / 2x1, grid SHOW (NEWIMGX / NEWIMGL; after OK the dock dump's NEWDOC) ---
nx_read() {
    read -r _ NX_SHOW NX_PX _ <<< "$(grep -m1 '^NEWIMGX ' "$NI_F" 2>/dev/null)"
    NX_PAL=$(grep -m1 '^NEWIMGX ' "$NI_F" 2>/dev/null | sed 's/.*|//')
}
nd_read() { # (after doc_read) NEWDOC brush-on w h recolor tool palette-count |palette
    read -r _ ND_BR ND_BW ND_BH ND_RC ND_TOOL ND_PN _ <<< "$(grep -m1 '^NEWDOC ' "$DK_DUMP")"
    ND_PAL=$(grep -m1 '^NEWDOC ' "$DK_DUMP" | sed 's/.*|//')
}
ni_open; nx_read; B0_SHOW=$NX_SHOW
[[ "$NX_PX" == 1 && -z "$NX_PAL" ]] && pass "opens with 1x1 pixels and the palette CURRENT" || fail "pixel/palette open: px $NX_PX pal [$NX_PAL]"
ni_click PALETTE
[[ "$NI_LIST" == 1 ]] && grep -q '^NEWIMGL 2 ' "$NI_F" && pass "PALETTE opens the palette list" || fail "palette list: $(grep '^NEWIMGL' "$NI_F")"
ni_click ROW3; nx_read; PAL2="$NX_PAL"
[[ -n "$PAL2" && "$NI_LIST" == 0 ]] && pass "a palette picked from the list: $PAL2" || fail "palette pick: [$NX_PAL] list $NI_LIST"
ni_xy PALETTE; scroll_down "$NX" "$NY"; wait_for 0.3 "wheel"; nx_read; PAL3="$NX_PAL"
scroll_up "$NX" "$NY"; wait_for 0.3 "wheel"; nx_read
[[ -n "$PAL3" && "$PAL3" != "$PAL2" && "$NX_PAL" == "$PAL2" ]] && pass "the wheel over PALETTE steps through the palettes" || fail "palette wheel: [$PAL2] -> [$PAL3] -> [$NX_PAL]"
ni_xy PALETTE; middle_click "$NX" "$NY"; wait_for 0.3 "middle"; nx_read
[[ -z "$NX_PAL" ]] && pass "middle-click PALETTE: back to CURRENT" || fail "palette reset: [$NX_PAL]"
ni_click PX2; nx_read
[[ "$NX_PX $NI_GM $NI_GW $NI_GH $NI_SNAP $NI_AL $NI_OX $NI_OY" == "2 0 2 1 -1 1 0 0" ]] \
    && pass "PIXEL 2X1: a 2 x 1 square grid, snapped to centres, at 0,0" || fail "2x1: px $NX_PX $(ni_s)"
[[ "$NX_SHOW" == 0 ]] && pass "PIXEL 2X1 turns SHOW off" || fail "2x1 show: $NX_SHOW"
ni_click SHOW; nx_read
[[ "$NX_SHOW" == 1 ]] && pass "... and SHOW turns it back on" || fail "2x1 show on: $NX_SHOW"
ni_click PX1; nx_read
[[ "$NX_PX" == 1 && "$NI_GW $NI_GH" != "2 1" && "$NX_SHOW" == "$B0_SHOW" ]] && pass "PIXEL 1X1 puts the grid (and SHOW) back" || fail "1x1: px $NX_PX show $NX_SHOW (was $B0_SHOW) $(ni_s)"
B_SHOW=$NX_SHOW; ni_click SHOW; nx_read
[[ "$NX_SHOW" != "$B_SHOW" ]] && pass "SHOW toggles the grid" || fail "show: $B_SHOW -> $NX_SHOW"
key Escape; wait_for 0.6 "cancel"

printf "WIDTH=160\nHEIGHT=100\nBG=000000FF\nPIXEL=2X1\nGRID_MODE=0\nGRID_OFFSET_X=0\nGRID_OFFSET_Y=0\nGRID_W=2\nGRID_H=1\nGRID_SNAP=1\nGRID_ALIGN=CENTER\nGRID_SHOW=1\nPALETTE=EGA (16)\n" > "$NI_PRESETS/Wide EGA.nip"
ni_open; ni_click LIST
ROWN=$(grep -m1 '^NEWIMGL ' "$NI_F" | sed 's/^[^|]*//' | tr '|' '\n' | sed '1d' | grep -n '^Wide EGA$' | cut -d: -f1)
ni_click "ROW${ROWN:-0}"; nx_read
[[ "$NI_NAME $NX_PX $NX_SHOW" == "Wide EGA 2 1" && "$NX_PAL" == "EGA (16)" ]] && pass "a preset carries PIXEL, GRID_SHOW and PALETTE" || fail "wide preset: px $NX_PX show $NX_SHOW pal [$NX_PAL] $(ni_s)"
ni_type NAME "Wide Copy"; ni_click SAVE
grep -q '^PIXEL=2X1' "$NI_PRESETS/Wide Copy.nip" && grep -q '^GRID_SHOW=1' "$NI_PRESETS/Wide Copy.nip" && grep -q '^PALETTE=EGA (16)' "$NI_PRESETS/Wide Copy.nip" \
    && pass "SAVE writes PIXEL / GRID_SHOW / PALETTE" || fail "saved keys: [$(ls "$NI_PRESETS" | tr "\n" ",")] $(ni_s)"
ni_click OK; doc_read; nd_read
[[ "$D_W $D_H $L1PX" == "160 100 000000FF" ]] && pass "OK: 160 x 100, black BG" || fail "wide doc: $(doc_s)"
[[ "$G_W $G_H $G_MODE $G_SNAP $G_AL" == "2 1 0 1 1" ]] && grep -q '^GRID 2 1 0 0 1 ' "$DK_DUMP" \
    && pass "the grid: 2 x 1, shown, snapped to centres" || fail "wide grid: $(grep -m1 '^GRID ' "$DK_DUMP") / $(doc_s)"
[[ "$ND_BR $ND_BW $ND_BH $ND_RC $ND_TOOL" == "1 2 1 1 1" ]] && pass "a 2 x 1 FG brush, the Brush tool" || fail "brush: $(grep -m1 '^NEWDOC' "$DK_DUMP")"
[[ "$ND_PAL $ND_PN" == "EGA (16).GPL 16" ]] && pass "the palette: EGA (16)" || fail "palette: $(grep -m1 '^NEWDOC' "$DK_DUMP")"
screenshot "new-image-wide"

# --- the tabs: COMMON / SYSTEMS / USER (NEWIMGT <tab> <scroll> <max> <lit> <n> |names) ---
nt_read() {
    read -r _ NT_TAB NT_SCROLL NT_MAX NT_LIT NT_N NT_ICONS _ <<< "$(grep -m1 '^NEWIMGT ' "$NI_F" 2>/dev/null)"
    NT_NAMES=$(grep -m1 '^NEWIMGT ' "$NI_F" 2>/dev/null | sed 's/^[^|]*//')
}
nt_idx() { echo "$NT_NAMES" | tr '|' '\n' | sed '1d' | grep -n -x -F "$1" | head -1 | cut -d: -f1; }
nt_whole() { # I - tile I is shown whole (the list's peeking rows are cut, so shorter than the rest)
    local h mx; h=$(grep -m1 "^NEWIMGC LT$1 " "$NI_F" | awk '{print $6}'); [[ -n "$h" ]] || return 1
    mx=$(grep '^NEWIMGC LT[0-9]* ' "$NI_F" | awk '{print $6}' | sort -n | tail -1); (( h >= mx ))
}
nt_show() { # I - wheel the list (over its first tile shown) until tile I is in view, whole
    local k a; for k in 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20; do
        nt_whole "$1" && return 0
        a=$(grep -m1 '^NEWIMGC LT[0-9]* ' "$NI_F" | awk '{print $2}')
        ni_xy "$a"; nt_read
        if (( $1 < ${a#LT} )); then scroll_up "$NX" "$NY"; else scroll_down "$NX" "$NY"; fi
        wait_for 0.3 "wheel the list"; ni_read
    done
}
ni_open; nt_read
[[ "$NT_TAB" == 0 ]] && grep -q '^NEWIMGC TILE1 ' "$NI_F" && pass "opens on the COMMON tab (the size tiles)" || fail "common: tab $NT_TAB"
ni_click TAB1; nt_read
[[ "$NT_TAB" == 1 && "${NT_N:-0}" -ge 30 && "$NT_NAMES" == *"|C=64 MULTICOLOR"* && "$NT_NAMES" == *"|ATARI ST LOW"* && "$NT_NAMES" == *"|AMIGA LORES PAL"* ]] \
    && pass "SYSTEMS: $NT_N shipped presets (C=64, Atari ST, Amiga...)" || fail "systems: tab $NT_TAB n $NT_N [$NT_NAMES]"
! grep -q '^NEWIMGC TILE1 ' "$NI_F" && pass "SYSTEMS hides the size tiles" || fail "tiles still listed on SYSTEMS"
# every preset whose ICON= picture ships shows it (one Rick has still to draw shows its name instead)
NT_WANT=0; for f in "$DRAW_ROOT"/ASSETS/PRESETS/NEW-IMAGE/SYSTEMS/*.nip; do
    ic=$(grep -m1 '^ICON=' "$f" | cut -d= -f2- | tr -d '\r'); [[ -n "$ic" && -f "$DRAW_ROOT/ASSETS/THEMES/DEFAULT/IMAGES/NEW-IMAGE/SYSTEMS/$ic.png" ]] && NT_WANT=$((NT_WANT + 1))
done
[[ "$NT_ICONS" == "$NT_WANT" && "${NT_MAX:-0}" -gt 0 ]] && pass "SYSTEMS: every shipped picture shows ($NT_ICONS of $NT_N tiles), the taller tiles scroll (max $NT_MAX)" || fail "icons $NT_ICONS, want $NT_WANT of $NT_N, max scroll $NT_MAX"
screenshot "new-image-systems"
I=$(nt_idx "C=64 MULTICOLOR"); ni_click "LT${I:-0}"; nx_read; nt_read
[[ "$NI_W $NI_H $NX_PX $NX_SHOW $NI_GW $NI_GH $NI_SNAP $NT_LIT" == "320 200 2 0 2 1 -1 $I" && "$NX_PAL" == "C=64 (16)" && "$NI_NAME" == "C=64 MULTICOLOR" ]] \
    && pass "C=64 MULTICOLOR: 320 x 200, 2X1 on a hidden 2 x 1 snap grid, the C=64 palette, its tile lit" || fail "c64: px $NX_PX show $NX_SHOW pal [$NX_PAL] lit $NT_LIT/$I $(ni_s)"
I=$(nt_idx "ZX SPECTRUM"); nt_show "${I:-0}"; ni_click "LT${I:-0}"; nx_read
[[ "$NI_W $NI_H $NX_PX $NX_SHOW $NI_GW $NI_GH" == "256 192 1 1 8 8" && "$NX_PAL" == "ZXSPECTRUM (16)" ]] \
    && pass "ZX SPECTRUM: 256 x 192, 1X1, an 8 x 8 grid shown" || fail "zx: px $NX_PX show $NX_SHOW pal [$NX_PAL] $(ni_s)"
I=$(nt_idx "COMMANDER X16"); nt_show "${I:-0}"; nt_read; nt_whole "${I:-0}" && (( NT_SCROLL > 0 )) && pass "the wheel scrolls to its row ($NT_SCROLL of $NT_MAX)" || fail "scroll $NT_SCROLL / $NT_MAX"
screenshot "new-image-systems-end"
ni_xy "LT${I:-0}"; ni_dbl "$NX" "$NY" "COMMANDER X16"
for t in 1 2 3 4 5 6; do [[ "$NI_OPEN" == 0 ]] && break; wait_for 0.5 "dialog closing"; ni_read; done
doc_read; nd_read
[[ "$NI_OPEN $NI_RES $D_W $D_H" == "0 1 320 240" && "$ND_PAL" == "COMMANDER-X16 (256).GPL" ]] \
    && pass "double-click COMMANDER X16: made at once, 320 x 240, its 256-colour palette" || fail "x16: $(ni_s) / $(doc_s) / pal [$ND_PAL]"
ni_open; nt_read
[[ "$NT_TAB" == 1 ]] && pass "the dialog opens on the tab last shown" || fail "tab kept: $NT_TAB"
ni_click TAB2; nt_read
[[ "$NT_TAB" == 2 && "$NT_N" == 12 && "$NT_NAMES" == *"|SCREEN 0 (80X25)"* && "$NT_NAMES" == *"|SCREEN 13"* && "$NT_ICONS" == 0 ]] && pass "QB: the 12 SCREEN modes QB64 has (no icons: the short tiles)" || fail "qb: tab $NT_TAB n $NT_N icons $NT_ICONS [$NT_NAMES]"
screenshot "new-image-qb"
I=$(nt_idx "SCREEN 13"); ni_click "LT${I:-0}"; nx_read; nt_read
[[ "$NI_W $NI_H $NX_PX $NI_GW $NI_GH $NT_LIT" == "320 200 1 8 8 $I" && "$NX_PAL" == "VGA REAL (256)" && "$NI_NAME" == "SCREEN 13" ]] \
    && pass "SCREEN 13: 320 x 200, the VGA palette, 8 x 8 character cells" || fail "screen 13: pal [$NX_PAL] lit $NT_LIT/$I $(ni_s)"
I=$(nt_idx "SCREEN 9"); ni_click "LT${I:-0}"; nx_read
[[ "$NI_W $NI_H $NI_GW $NI_GH" == "640 350 8 14" && "$NX_PAL" == "EGA (16)" ]] && pass "SCREEN 9: 640 x 350, EGA, 8 x 14 cells" || fail "screen 9: pal [$NX_PAL] $(ni_s)"
ni_click TAB3; nt_read
[[ "$NT_TAB" == 3 && "$NT_NAMES" == *"|QA One"* && "$NT_NAMES" == *"|Wide EGA"* ]] && pass "USER: the saved presets ($NT_N)" || fail "user: tab $NT_TAB [$NT_NAMES]"
screenshot "new-image-user"
I=$(nt_idx "Red"); ni_click "LT${I:-0}"
[[ "$NI_NAME $NI_W $NI_H $NI_BG" == "Red 8 8 FF0000FF" ]] && pass "USER: clicking Red loads it" || fail "user load: $(ni_s)"
ni_click TAB0; nt_read
[[ "$NT_TAB" == 0 ]] && grep -q '^NEWIMGC TILE1 ' "$NI_F" && pass "COMMON: the size tiles again" || fail "back to common: tab $NT_TAB"
key Escape; wait_for 0.6 "cancel"
assert_no_crash

draw_quit; draw_settle
if [[ "$NI_OLD_XDG_DATA" == __unset__ ]]; then unset XDG_DATA_HOME; else export XDG_DATA_HOME="$NI_OLD_XDG_DATA"; fi
unset DRAW_DATA_DIR
rm -rf "$NI_DIR" "$NI_F"
info "=== NEW IMAGE dialog: done ==="
