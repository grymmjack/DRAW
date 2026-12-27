#!/bin/bash
# =============================================================================
# export-layers.sh — QA test: File > EXPORT LAYERS... (GUI/EXPORT-LAYERS.BM,
# engine OUTPUT/EXPORT-LAYERS.BM; PLANS/EXPORT-LAYERS.md).
#
# The fixture (QA/fixtures/export-layers.aseprite, 32 x 24): bg, a group Hero
# (Body, Head, a nested group FX with Sparks), "Layer 6" (auto-named), a hidden
# layer, an empty one, "Bob's hat?" (a name a file can't hold).
#
#   - the dialog opens from the command palette on the defaults
#   - EXPORT writes one trimmed PNG per layer, named after it, as seen (opacity,
#     blend applied; RENDER BLEND MODES off: raw) (the empty one
#     skipped, "?" made safe); the summary flash; the folder goes on the recent list
#   - VISIBLE + group folders + 200 %: Hero/FX/Sparks-200.png ...
#   - a sprite sheet (PACKED, power of 2) + JSON + CSV + BAS DATA / UDT + source
#   - DRAW type greys SOURCE (non-DATA) and the magnifications
#   - SAVE a preset / pick it from the list / DELETE it (asks)
#   - the last export's choices open next time; the recent destinations list
#   - files already there: EXPORT asks before replacing them; No keeps them
#   - @GROUP@ in the destination: each layer to its group's place, no group folder on top, the
#     layers in no group left out and counted; the data files above it
#   - a file unticked in WHAT IT WILL WRITE is left out, of the data files too, this time only
#   - Esc cancels (nothing written)
#
# The dialog writes <DOCK_DUMP>.expl while it is up: EXPL (open / result /
# focused field / list), EXPLS (the spec, as the .elp keys), EXPLN (summary),
# EXPLF (the field with the keyboard), EXPLC NAME x y w h disabled (every control,
# viewport px), EXPLW n on size|file|box (the list of files), EXPLP (the saved presets).
# Presets / recent go to a scratch XDG_DATA_HOME.
#
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== EXPORT LAYERS ==="

EL_FX="$DRAW_ROOT/QA/fixtures/export-layers.aseprite"
[[ -f "$EL_FX" ]] || { fail "fixture missing ($EL_FX)"; return 0 2>/dev/null || exit 0; }
EL_DIR="/tmp/draw-qa-explayers-$$"
mkdir -p "$EL_DIR/data" "$EL_DIR/out"
EL_N=$(native_path "$EL_DIR")   # the folder as DRAW names it ([Windows] C:/Users/.../Temp/... - what typing /tmp/... gives it too: MSYS rewrites the path)
cp "$EL_FX" "$EL_DIR/hero.aseprite"
EL_PRESETS="$EL_DIR/data/DRAW/EXPORT-LAYERS-PRESETS"
EL_OLD_XDG_DATA="${XDG_DATA_HOME-__unset__}"
export XDG_DATA_HOME="$EL_DIR/data"
draw_quit; draw_settle
DRAW_EXTRA_ARGS="$EL_DIR/hero.aseprite"
draw_launch 15
DRAW_EXTRA_ARGS=""
wait_for 1.5 "DRAW up with the fixture"
EL_F="$DK_DUMP.expl"

el_read() { # EXPL line -> EL_OPEN EL_RES EL_FOC EL_LIST EL_NAME; EL_SPEC = the spec keys
    local l; l=$(grep -m1 '^EXPL ' "$EL_F" 2>/dev/null)
    read -r _ EL_OPEN EL_RES _ EL_LIST _ <<< "$l"
    EL_NAME=${l#*|}
    EL_FOC=$(sed -n 's/^EXPLF //p' "$EL_F" 2>/dev/null)
    EL_SPEC=$(grep -m1 '^EXPLS ' "$EL_F" 2>/dev/null)
    EL_SUM=$(grep -m1 '^EXPLN ' "$EL_F" 2>/dev/null | sed 's/^EXPLN |//')
    EL_PL=$(grep -m1 '^EXPLP ' "$EL_F" 2>/dev/null)
}
el_s() { echo "open $EL_OPEN res $EL_RES foc $EL_FOC list $EL_LIST name [$EL_NAME] sum [$EL_SUM]"; }
el_key() { # KEY -> its value in the spec
    echo "$EL_SPEC" | tr '|' '\n' | awk -F= -v k="$1" '$1==k {sub(/^[^=]*=/,""); print; exit}'
}
el_xy() { # CONTROL -> NX NY (its centre), NDIS (1 = greyed)
    local l; l=$(grep -m1 "^EXPLC $1 " "$EL_F" 2>/dev/null)
    read -r _ _ cx cy cw ch NDIS <<< "$l"
    NX=$(( ${cx:-0} + ${cw:-0} / 2 )); NY=$(( ${cy:-0} + ${ch:-0} / 2 ))
    [[ -n "$l" ]]
}
el_click() { el_xy "$1" || warn "no control $1"; click "$NX" "$NY"; wait_for 0.35 "click $1"; el_read; }
el_type() { # FIELD TEXT - replace a field's text
    el_xy "$1"; click "$NX" "$NY"; wait_for 0.25 "focus $1"
    key ctrl+a; key BackSpace; wait_for 0.1 "cleared"
    type_text "$2"; wait_for 0.3 "typed"; el_read
}
el_pick() { # DROPDOWN N - its Nth choice after the first, by the keys
    local i; el_click "$1"; key Home; wait_for 0.15 "the first"
    for (( i = 0; i < $2; i++ )); do key Down; wait_for 0.15 "down"; done
    key Return; wait_for 0.4 "picked"; el_read
}
el_file() { grep "^EXPLW " "$EL_F" 2>/dev/null | awk -F'|' -v f="$1" '$2==f {print; exit}'; } # FILE -> its row
el_untick() { # FILE - click its row in WHAT IT WILL WRITE
    local x y w h; read -r x y w h <<< "$(el_file "$1" | cut -d'|' -f3)"
    [[ -n "$h" ]] || { fail "no row $1: $(grep '^EXPLW' "$EL_F" | tr '\n' ' ')"; return 1; }
    click $(( x + w / 2 )) $(( y + h / 2 )); wait_for 0.35 "click $1"; el_read
}
el_done() { # DEST - wait for an export into DEST to finish (it goes on the recent list last)
    local t
    for t in $(seq 1 20); do tr -d "\r" < "$EL_PRESETS/.recent" 2>/dev/null | grep -qx "$1" && break; wait_for 0.25 "export"; done
    wait_for 0.3 "settle"; el_read
}
el_open() { # the command palette -> Export Layers..., wait for the first dump
    local t; rm -f "$EL_F"
    dk_park; key question; wait_for 1.0 "command palette"; type_text "Export Layers"; wait_for 0.6 "filtered"; key Return
    for t in 1 2 3 4 5 6 7 8 9 10 11 12; do el_read; [[ "$EL_OPEN" == 1 ]] && break; wait_for 0.5 "dialog dump"; done
    wait_for 0.2 "settle"; el_read
}

# --- opens on the defaults ---
el_open
[[ "$EL_OPEN" == 1 ]] && pass "the command palette opens EXPORT LAYERS" || fail "no dialog: $(el_s)"
[[ "$(el_key WHICH) $(el_key TYPE) $(el_key TRIM) $(el_key SKIP_EMPTY) $(el_key RENDER_BLEND) $(el_key SHEET)" == "ALL PNG 1 1 1 OFF" ]] \
    && pass "defaults: ALL layers, PNG, trim, skip empty, render blend modes, no sheet" || fail "defaults: $EL_SPEC"
screenshot "export-layers-open"
el_click DEST; EL_F1=$EL_FOC; key shift+Tab; wait_for 0.3 "Shift+Tab"; el_read
[[ "$EL_F1" == DEST && "$EL_FOC" != DEST && "$EL_OPEN" == 1 ]] && pass "Shift+Tab leaves the FOLDER field ($EL_F1 -> [$EL_FOC])" || fail "tab: $EL_F1 -> $(el_s)"
el_xy DELETE; [[ "$EL_PL$NDIS" == "EXPLP 0 1" ]] && pass "no presets yet: DELETE is grey" || fail "no presets: [$EL_PL] delete $NDIS"

# --- EXPORT with the defaults: one trimmed PNG per layer, named after it ---
el_type DEST "$EL_N/out"
key Tab; wait_for 0.2 "Tab"; el_read
[[ "$(el_key DEST)" == "$EL_N/out" ]] && pass "DEST typed" || fail "dest: $(el_key DEST)"
[[ "$EL_SUM" == *"7 FILES"* ]] && pass "summary: $EL_SUM" || fail "summary: $EL_SUM"
read -r _ _ F_ON F_SIZE <<< "$(el_file Body.png | cut -d'|' -f1)"
[[ "$F_ON $F_SIZE" == "1 6 X 8" ]] && pass "WHAT IT WILL WRITE: Body.png, 6 X 8" || fail "Body.png's row: [$(el_file Body.png)]"
el_click EXPORT; el_done "$EL_N/out"
EL_LIST_OUT=$(cd "$EL_DIR/out" 2>/dev/null && find . -type f | LC_ALL=C sort | tr '\n' ' ')
[[ "$EL_OPEN $EL_RES" == "0 1" ]] && pass "EXPORT closes the dialog" || fail "export close: $(el_s)"
[[ "$EL_LIST_OUT" == "./Bob's hat_.png ./Body.png ./Head.png ./Hidden thing.png ./Layer 6.png ./Sparks.png ./bg.png " ]] \
    && pass "7 PNGs named after the layers (Empty skipped, ? made safe)" || fail "files: $EL_LIST_OUT"
read -r EW EH <<< "$(magick identify -format '%w %h' "$EL_DIR/out/Body.png" 2>/dev/null)"
[[ "$EW $EH" == "6 8" ]] && pass "Body.png trimmed to its 6 x 8 box" || fail "Body.png ${EW}x$EH"
el_px() { magick "$1" -format '%[pixel:p{1,1}]' info: 2>/dev/null; } # FILE -> its pixel at 1,1
[[ "$(el_px "$EL_DIR/out/Head.png")" == "srgba(255,255,0,0.501961)" ]] && pass "as seen: Head (50 % opacity) is yellow at alpha 128" || fail "Head.png: $(el_px "$EL_DIR/out/Head.png")"
[[ "$(el_px "$EL_DIR/out/Layer 6.png")" == "srgba(0,32,0,1)" ]] && pass "as seen: Layer 6 (Multiply, green over the blue bg) is 0,32,0" || fail "Layer 6.png: $(el_px "$EL_DIR/out/Layer 6.png")"
tr -d "\r" < "$EL_PRESETS/.recent" 2>/dev/null | grep -qx "$EL_N/out" && pass "the folder goes on the recent list" || fail "recent: $(cat "$EL_PRESETS/.recent" 2>/dev/null)"
[[ -f "$EL_PRESETS/.last.elp" ]] && pass ".last.elp written" || fail "no .last.elp: $(ls -a "$EL_PRESETS" 2>/dev/null)"

# --- reopens on the last choices; VISIBLE + group folders + 100 / 200 % ---
el_open
[[ "$(el_key DEST)" == "$EL_N/out" ]] && pass "reopens with the last destination" || fail "reopen dest: $(el_key DEST)"
el_click WHICH_VISIBLE
el_click GROUP_FOLDERS
el_click MAG_200
el_click RENDER_BLEND
el_type DEST "$EL_N/out2"; key Tab; wait_for 0.2 "Tab"; el_read
[[ "$(el_key WHICH) $(el_key GROUP_FOLDERS) $(el_key MAG_100) $(el_key MAG_200) $(el_key RENDER_BLEND)" == "VISIBLE 1 1 1 0" ]] && pass "VISIBLE, group folders, 100 + 200 %, RENDER BLEND MODES off" || fail "set: $EL_SPEC"
screenshot "export-layers-visible"
el_click EXPORT; el_done "$EL_N/out2"
EL_LIST_OUT=$(cd "$EL_DIR/out2" 2>/dev/null && find . -type f | LC_ALL=C sort | tr '\n' ' ')
[[ "$EL_LIST_OUT" == "./Bob's hat_-100.png ./Bob's hat_-200.png ./Hero/Body-100.png ./Hero/Body-200.png ./Hero/FX/Sparks-100.png ./Hero/FX/Sparks-200.png ./Hero/Head-100.png ./Hero/Head-200.png ./Layer 6-100.png ./Layer 6-200.png ./bg-100.png ./bg-200.png " ]] \
    && pass "VISIBLE: no hidden layer; groups as folders (Hero/FX/); -100 / -200 copies" || fail "files: $EL_LIST_OUT"
read -r EW EH <<< "$(magick identify -format '%w %h' "$EL_DIR/out2/Hero/Body-200.png" 2>/dev/null)"
[[ "$EW $EH" == "12 16" ]] && pass "Body-200.png is 12 x 16" || fail "Body-200 ${EW}x$EH"
[[ "$(el_px "$EL_DIR/out2/Hero/Head-100.png") $(el_px "$EL_DIR/out2/Layer 6-100.png")" == "srgba(255,255,0,1) srgba(0,255,0,1)" ]] \
    && pass "RENDER BLEND MODES off: the layers' own pixels (Head opaque, Layer 6 green)" || fail "raw: $(el_px "$EL_DIR/out2/Hero/Head-100.png") $(el_px "$EL_DIR/out2/Layer 6-100.png")"

# --- the recent list: both folders, newest first; a row puts it in DEST ---
el_open
el_pick RECENT 2
[[ "$(el_key DEST) $EL_LIST" == "$EL_N/out 0" ]] && pass "the recent list: out2, then out; a pick sets FOLDER" || fail "recent pick: $(el_key DEST) $(el_s)"
el_pick RECENT 1
[[ "$(el_key DEST)" == "$EL_N/out2" ]] && pass "... and the newest is out2" || fail "recent pick 1: $(el_key DEST)"

# --- DRAW type greys what it can't do ---
el_click SOURCE
el_click TYPE_DRAW
el_xy MAG_200; D1=$NDIS; el_xy SOURCE_MODE_EMBED; D2=$NDIS; el_xy SOURCE_MODE_DATA; D3=$NDIS; el_xy SHEET_PACKED; D4=$NDIS; el_xy RENDER_BLEND; D5=$NDIS
[[ "$D1 $D2 $D3 $D4 $D5" == "1 1 0 0 0" ]] && pass "DRAW: magnifications and EMBEDDED greyed; DATA, the sheet and RENDER BLEND (for the program) stay" || fail "draw greys: mag $D1 embed $D2 data $D3 sheet $D4 render $D5"
el_click SOURCE; el_xy RENDER_BLEND
[[ "$NDIS" == 1 ]] && pass "DRAW, no source: RENDER BLEND greyed (a .draw keeps them as layer settings)" || fail "render dis $NDIS"
el_click SOURCE
screenshot "export-layers-draw-type"
el_click TYPE_PNG
el_xy MAG_200; [[ "$NDIS" == 0 ]] && pass "PNG again: magnifications back" || fail "png mag dis $NDIS"
el_click SOURCE

# --- a sprite sheet + every data file + source (DATA) ---
el_click WHICH_ALL; el_click GROUP_FOLDERS; el_click MAG_200; el_click RENDER_BLEND
el_click SHEET_PACKED; el_click SHEET_POW2
el_click JSON; el_click BAS_DATA; el_click BAS_UDT; el_click CSV
el_click SOURCE; el_click SOURCE_MODE_DATA
el_type DEST "$EL_N/out3"; key Tab; wait_for 0.2 "Tab"; el_read
[[ "$(el_key SHEET) $(el_key SHEET_POW2) $(el_key JSON) $(el_key CSV) $(el_key BAS_DATA) $(el_key BAS_UDT) $(el_key SOURCE) $(el_key SOURCE_MODE) $(el_key MAG_200)" == "PACKED 1 1 1 1 1 1 DATA 0" ]] \
    && pass "PACKED sheet, power of 2, JSON / CSV / BAS DATA / UDT, source DATA" || fail "sheet set: $EL_SPEC"
screenshot "export-layers-sheet"

# --- SAVE that as a preset ---
el_click SAVE; wait_for 0.6 "asks for a name"; key ctrl+a; type_text "QA Sheet"; wait_for 0.3 "typed"; key Return Return; wait_for 0.8 "saved"; el_read
[[ -f "$EL_PRESETS/QA Sheet.elp" && "$EL_PL" == *"|QA Sheet"* ]] && pass "SAVE writes QA Sheet.elp" || fail "save: [$EL_PL] $(ls "$EL_PRESETS")"
el_click EXPORT; el_done "$EL_N/out3"
EL_LIST_OUT=$(cd "$EL_DIR/out3" 2>/dev/null && find . -type f | LC_ALL=C sort | tr '\n' ' ')
[[ "$EL_LIST_OUT" == "./hero-data.bas ./hero-sheet.png ./hero-sprites.bas ./hero.bas ./hero.csv ./hero.json " ]] \
    && pass "a sheet instead of the files, + .json .csv -data.bas -sprites.bas .bas" || fail "files: $EL_LIST_OUT"
read -r EW EH <<< "$(magick identify -format '%w %h' "$EL_DIR/out3/hero-sheet.png" 2>/dev/null)"
(( EW > 0 && (EW & (EW - 1)) == 0 && EH > 0 && (EH & (EH - 1)) == 0 )) && pass "the sheet is ${EW} x $EH (powers of 2)" || fail "sheet ${EW}x$EH"
grep -q '"Bob'"'"'s hat_"' "$EL_DIR/out3/hero.json" 2>/dev/null && pass "the JSON names the frames after the layers" || fail "json: $(head -c 300 "$EL_DIR/out3/hero.json" 2>/dev/null)"
[[ $(wc -l < "$EL_DIR/out3/hero.csv" 2>/dev/null) == 8 ]] && pass "the CSV: a header + 7 lines" || fail "csv: $(cat "$EL_DIR/out3/hero.csv" 2>/dev/null)"

# --- a file unticked is left out, this time only ---
el_open
el_click SHEET_OFF; el_click SOURCE; el_click JSON; el_click BAS_DATA; el_click BAS_UDT; el_click CSV
el_type DEST "$EL_N/some"; key Tab; wait_for 0.2 "Tab"
el_untick Body.png; el_untick "Hidden thing.png"
[[ "$(el_file Body.png)" == "EXPLW "*" 0 "* && "$EL_SUM" == *"5 FILES"* ]] && pass "two files unticked: $EL_SUM" || fail "untick: $EL_SUM [$(el_file Body.png)]"
screenshot "export-layers-untick"
el_untick "Hidden thing.png"; [[ "$EL_SUM" == *"6 FILES"* ]] && pass "one ticked again: $EL_SUM" || fail "tick: $EL_SUM"
el_click JSON; el_click EXPORT; el_done "$EL_N/some"
EL_LIST_OUT=$(cd "$EL_DIR/some" 2>/dev/null && find . -type f | LC_ALL=C sort | tr '\n' ' ')
[[ "$EL_LIST_OUT" == "./Bob's hat_.png ./Head.png ./Hidden thing.png ./Layer 6.png ./Sparks.png ./bg.png ./hero.json " ]] && pass "Body.png is not written" || fail "files: $EL_LIST_OUT"
grep -q Body "$EL_DIR/some/hero.json" 2>/dev/null && fail "the JSON speaks of the file left out" || pass "the JSON does not speak of it"
el_open; [[ "$(el_file Body.png)" == "EXPLW "*" 1 "* ]] && pass "next time it is ticked again" || fail "still out: [$(el_file Body.png)]"
key Escape; wait_for 0.5 "closed"

# --- the preset loads; DELETE asks, then deletes ---
el_open
el_click JSON
el_pick PRESETS 1
[[ "$EL_NAME $(el_key SHEET) $(el_key JSON)" == "QA Sheet PACKED 1" ]] && pass "picking QA Sheet loads it" || fail "load: $(el_s) $EL_SPEC"
el_click DELETE; key Escape; wait_for 0.6 "No"; el_read
[[ -f "$EL_PRESETS/QA Sheet.elp" ]] && pass "DELETE asks; No keeps it" || fail "delete no: $(ls "$EL_PRESETS")"
el_click DELETE; key Return; wait_for 0.6 "Yes"; el_read
[[ ! -f "$EL_PRESETS/QA Sheet.elp" && "$EL_PL" != *"|QA Sheet"* ]] && pass "Yes deletes it" || fail "delete: [$EL_PL] $(ls "$EL_PRESETS")"

# --- files there already: EXPORT asks; No keeps them (and the dialog) ---
el_click SHEET_OFF; el_click JSON; el_click BAS_DATA; el_click BAS_UDT; el_click CSV; el_click SOURCE
el_type DEST "$EL_N/out"; key Tab; wait_for 0.2 "Tab"
touch -d '2001-01-01' "$EL_DIR/out/Body.png"
el_click EXPORT; wait_for 0.8 "asks"; key Escape; wait_for 0.6 "No"; el_read
[[ "$EL_OPEN" == 1 && $(qa_mtime "$EL_DIR/out/Body.png") -lt 1000000000 ]] && pass "files there: asks; No writes nothing, the dialog stays" || fail "no: $(el_s)"
el_click EXPORT; wait_for 0.8 "asks"; key Return; wait_for 1.0 "Yes"; el_done "$EL_N/out"
[[ "$EL_OPEN $EL_RES" == "0 1" && $(qa_mtime "$EL_DIR/out/Body.png") -gt 1000000000 ]] && pass "Yes replaces them" || fail "yes: $(el_s)"

# --- @GROUP@ in the destination (Rick 2026-12-23: THEMES/@GROUP@/IMAGES/TOOLBOX) ---
el_open
el_click GROUP_FOLDERS; el_click JSON
el_type DEST "$EL_N/themes/@GROUP@/IMAGES/TOOLBOX"; key Tab; wait_for 0.3 "Tab"; dk_park; wait_for 0.3 "off the fields"; el_read
[[ "$EL_SUM" == "3 LAYERS - 4 FILES - 4 NOT IN A GROUP, LEFT OUT" ]] && pass "summary: $EL_SUM" || fail "summary: $EL_SUM"
el_xy GROUP_FOLDERS; [[ "$NDIS" == 1 ]] && pass "STORE GROUPS IN FOLDERS greyed: the destination has the group" || fail "group dirs dis $NDIS"
screenshot "export-layers-group-dest"
el_click EXPORT; el_done "$EL_N/themes/@GROUP@/IMAGES/TOOLBOX"
EL_LIST_OUT=$(cd "$EL_DIR/themes" 2>/dev/null && find . -type f | LC_ALL=C sort | tr '\n' ' ')
[[ "$EL_LIST_OUT" == "./FX/IMAGES/TOOLBOX/Sparks.png ./Hero/IMAGES/TOOLBOX/Body.png ./Hero/IMAGES/TOOLBOX/Head.png ./hero.json " ]] \
    && pass "each layer in its group's IMAGES/TOOLBOX, the JSON above them" || fail "files: $EL_LIST_OUT"
grep -q '"Hero/IMAGES/TOOLBOX/Body.png"' "$EL_DIR/themes/hero.json" 2>/dev/null && pass "the JSON says where each file is" || fail "json: $(head -c 400 "$EL_DIR/themes/hero.json" 2>/dev/null)"

# --- Esc cancels: nothing written ---
el_open
el_type DEST "$EL_N/out4"; key Tab; wait_for 0.2 "Tab"
key Escape; wait_for 0.6 "cancel"; el_read
[[ "$EL_OPEN $EL_RES" == "0 0" && ! -e "$EL_DIR/out4" ]] && pass "Esc cancels, nothing written" || fail "esc: $(el_s)"

assert_no_crash
draw_quit
if [[ "$EL_OLD_XDG_DATA" == __unset__ ]]; then unset XDG_DATA_HOME; else export XDG_DATA_HOME="$EL_OLD_XDG_DATA"; fi
rm -rf "${EL_DIR:?}"
