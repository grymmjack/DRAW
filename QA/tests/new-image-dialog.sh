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
#
# The dialog writes <DOCK_DUMP>.newimg while it is up (NEWIMG / NEWIMGC / NEWIMGP);
# after OK the dock dump's CANVAS / LAYER / ANIM / GRID / GRIDM / L1PX lines.
# Presets go to a scratch XDG_DATA_HOME (QA sandboxes only the config folder).
#
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== NEW IMAGE dialog ==="

NI_DIR="/tmp/draw-qa-newimg-$$"
mkdir -p "$NI_DIR/data/DRAW/NEW-IMAGE-PRESETS"
NI_PRESETS="$NI_DIR/data/DRAW/NEW-IMAGE-PRESETS"
NI_OLD_XDG_DATA="${XDG_DATA_HOME-__unset__}"
export XDG_DATA_HOME="$NI_DIR/data"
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
    local l; l=$(grep -m1 "^NEWIMGC $1 " "$NI_F" 2>/dev/null)
    read -r _ _ cx cy cw ch <<< "$l"
    NX=$(( ${cx:-0} + ${cw:-0} / 2 )); NY=$(( ${cy:-0} + ${ch:-0} / 2 ))
}
ni_click() { ni_xy "$1"; click "$NX" "$NY"; wait_for 0.35 "click $1"; ni_read; }
ni_type() { # FIELD TEXT - replace a field's text (Tab after it moves on and puts it in range)
    ni_xy "$1"; click "$NX" "$NY"; wait_for 0.25 "focus $1"
    key End; key BackSpace BackSpace BackSpace BackSpace BackSpace BackSpace BackSpace
    type_text "$2"; wait_for 0.3 "typed $2"; ni_read
}
ni_open() { key ctrl+n; wait_for 1.4 "File > New"; ni_read; }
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
ni_open; ni_click LIST; ni_click ROW2
ni_xy BG; right_click "$NX" "$NY"; wait_for 0.3 "right-click BG"; ni_read
[[ "$NI_BG" == 00000000 ]] && pass "right-click BG COLOR: transparent" || fail "clear bg: $(ni_s)"
ni_click OK; doc_read
[[ "$L1PX" == 00000000 ]] && pass "layer 1 clear" || fail "cleared doc: $(doc_s)"

# --- double-click a tile makes the image at once; the close X cancels ---
ni_open; ni_xy TILE6; double_click "$NX" "$NY"; wait_for 0.8 "double-click"; ni_read; doc_read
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
assert_no_crash

draw_quit; draw_settle
if [[ "$NI_OLD_XDG_DATA" == __unset__ ]]; then unset XDG_DATA_HOME; else export XDG_DATA_HOME="$NI_OLD_XDG_DATA"; fi
rm -rf "$NI_DIR" "$NI_F"
info "=== NEW IMAGE dialog: done ==="
