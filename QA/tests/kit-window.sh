#!/bin/bash
# =============================================================================
# kit-window.sh - QA test: the DRAW KIT window (GUI/KIT-DIALOG, KITW_): what goes in is picked in
#   one tree (kinds, FIND, ALL / NONE), EXPORT waits for a name and a thing; INSTALL lists what is
#   in a kit, a thing that is here already waits for OVERWRITE / SKIP / KEEP BOTH before anything
#   is written; a kit whose paths leave their folder writes nothing outside.
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE FILE_DIALOG_NATIVE=FALSE
# QA-LAUNCH: self
# QA-OS: !windows   # its own XDG data folder
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== DRAW KIT ==="
KT="$(mktemp -d)"; OLD_XDG="${XDG_DATA_HOME-__unset__}"; export XDG_DATA_HOME="$KT/data" DRAW_DATA_DIR="$KT/data/DRAW"; PD="$KT/data/DRAW/PALETTES"; mkdir -p "$PD"
gpl() { printf 'GIMP Palette\nName: %s\nColumns: 2\n#\n0 0 0 Black\n%s Color\n' "$1" "$2" > "$PD/$1.gpl"; }
gpl "QA amber" "255 176 0"; gpl "QA green" "0 255 90"; gpl "QA blue" "0 90 255"
draw_quit; draw_settle; draw_launch 15; wait_for 1.0 "DRAW with its own data folder"; assert_no_crash
dk_begin
KD="$DK_DUMP.kit"
is() { [[ "$1" == "$2" ]] && pass "$3 ($1)" || fail "$3: [$1], not [$2]"; }
kt_open() { rm -f "$KD"; park_mouse; key question; wait_for 0.6 "palette"; type_text "$1"; wait_for 0.4 "filter"; key Return; wait_for 1.0 "$1"; }
kt_w() { read -r _ K_ON K_PAGE <<< "$(grep -m1 '^KITW ' "$KD")"; K_ERR="$(sed -n 's/^KITE //p' "$KD")"; K_SAY="$(sed -n 's/^KITS //p' "$KD")"; }
kt_at() { read -r X Y W H <<< "$1"; [[ -n "$H" ]] || { fail "no box for $2"; return 1; }; click $(( X + ${3:-W / 2} )) $(( Y + H / 2 )); wait_for 0.3 "$2"; kt_w; }
kt_box() { grep -m1 "^KITB $1 " "$KD" | cut -d' ' -f3-; }
kt_click() { kt_at "$(kt_box "$1")" "$1"; }
kt_thing() { grep -m1 "^KITT [0-9]*|$1|$2|" "$KD"; }
kt_on() { kt_thing "$1" "$2" | cut -d'|' -f4; }
kt_type() { kt_at "$(kt_box "$1")" "$1" 20; key ctrl+a; key BackSpace; type_text "$2"; wait_for 0.4 "typed"; kt_w; }
kt_item() { grep -m1 "^KITI [0-9]*|$1|$2|" "$KD" | cut -d'|' -f"$3"; } # KIND NAME field
# the open window: into a folder that holds just that file, then the file
kt_pick() { rm -rf "$KT/in"; mkdir -p "$KT/in"; cp "$1" "$KT/in/"; wait_for 1.0 "the file window"; key ctrl+l; wait_for 0.4 "path"; type_text "$KT/in"; key Return; wait_for 0.8 "the folder"; key Home; wait_for 0.3 "the file"; key Return; wait_for 1.0 "picked"; }
kt_file() { wait_for 1.0 "the file window"; key ctrl+a; type_text "$1"; wait_for 0.4 "path"; key Return Return; wait_for 1.0 "done"; }

info "--- EXPORT KIT ---"
kt_open "export kit"; kt_w; is "$K_ON $K_PAGE" "1 0" "the window, its EXPORT KIT tab"; is "$K_ERR" "PICK SOMETHING TO PUT IN" "EXPORT waits"
screenshot "kit-export-empty"
kt_click T4; [[ -n "$(kt_thing palette 'QA amber.gpl')" ]] && pass "PALETTES opens in the tree" || fail "no palettes in the tree"
kt_at "$(kt_thing palette 'QA amber.gpl' | cut -d'|' -f5)" "QA amber"; is "$(kt_on palette 'QA amber.gpl')" 1 "one palette is in"; is "$K_ERR" "THE KIT NEEDS A NAME" "... and it waits for a name"
kt_click B4; is "$K_SAY" "3 THINGS IN THE KIT" "the box of the kind takes all of them"; kt_click B4; is "$K_ERR" "PICK SOMETHING TO PUT IN" "... and none"
kt_type FIND "qa g"; [[ -n "$(kt_thing palette 'QA green.gpl')" && -z "$(kt_thing palette 'QA blue.gpl')" ]] && pass "FIND" || fail "FIND 'qa g' lists the wrong things"
kt_click ALL; kt_type FIND "qa"; kt_at "$(kt_thing palette 'QA amber.gpl' | cut -d'|' -f5)" "QA amber"; is "$K_SAY" "2 THINGS IN THE KIT" "ALL takes only what is listed"
kt_type KNAME "Retro pack"; is "$K_ERR" "" "nothing is missing"; kt_type KAUTHOR "Someone"; kt_type KABOUT "Two palettes"
kt_click PICCANVAS; screenshot "kit-export-ready"
kt_click OK; wait_for 1.0 "the file window"; screenshot "kit-export-file"; kt_file "$KT/retro.zip"; kt_w
[[ -s "$KT/retro.zip" ]] && pass "the kit is written" || fail "no $KT/retro.zip"
L="$(unzip -Z1 "$KT/retro.zip" 2>/dev/null | tr '\n' ' ')"
[[ "$L" == *"palettes/QA amber.gpl"* && "$L" == *"palettes/QA green.gpl"* && "$L" != *"QA blue"* && "$L" == *preview.png* ]] && pass "it holds $L" || fail "it holds $L"
unzip -p "$KT/retro.zip" kit.ini | grep -q '^name=Retro pack' && pass "its name kept its capitals" || fail "kit.ini: $(unzip -p "$KT/retro.zip" kit.ini)"
is "$K_ON" 0 "the window closed"

info "--- INSTALL KIT ---"
rm -f "$PD/QA green.gpl"; gpl "QA amber" "1 2 3"; MINE="$(md5sum < "$PD/QA amber.gpl")"
( cd "$KT" && mkdir -p evil/palettes && printf 'x' > evil/out.gpl && cp retro.zip evil.zip && python3 - <<'P'
import zipfile
z=zipfile.ZipFile('evil.zip','a'); z.writestr('palettes/../../../OUT.gpl','GIMP Palette\n'); z.close()
P
)
kt_open "install kit"; kt_pick "$KT/evil.zip"; kt_w; is "$K_ON $K_PAGE" "1 1" "the window, its INSTALL KIT tab"
is "$(grep -c '^KITI ' "$KD")" 2 "the two palettes are listed, the one that leaves its folder is not"
is "$(kt_item palette 'QA amber.gpl' 5) $(kt_item palette 'QA green.gpl' 5)" "1 0" "amber is here already, green is new"
is "$K_ERR" "1 STILL TO DECIDE" "INSTALL waits"; screenshot "kit-install-clash"
key Return; wait_for 0.3 "Enter"; kt_w; is "$K_ON" 1 "Enter does not install yet"; [[ -f "$PD/QA green.gpl" ]] && fail "written before all was decided" || pass "nothing is written yet"
kt_at "$(kt_item palette 'QA amber.gpl' 9)" "SKIP"; is "$K_SAY" "1 TO INSTALL" "SKIP: one is left"
kt_click A2; is "$K_SAY" "2 TO INSTALL" "KEEP BOTH for all of them"; kt_click OK; wait_for 0.8 "installed"; kt_w; is "$K_ON" 0 "installed"
[[ -s "$PD/QA green.gpl" ]] && pass "green is here" || fail "green was not installed"
[[ -s "$PD/QA amber (2).gpl" && "$(md5sum < "$PD/QA amber.gpl")" == "$MINE" ]] && pass "both ambers are here, mine as it was" || fail "KEEP BOTH: $(command ls "$PD" | tr '\n' ' ')"
find "$KT" -name OUT.gpl | grep -q . && fail "a kit wrote outside of its folder" || pass "nothing outside of the folders"
kt_open "install kit"; kt_pick "$KT/retro.zip"; kt_at "$(kt_item palette 'QA green.gpl' 7)" "green off"; is "$K_ERR" "1 STILL TO DECIDE" "green is off: only amber counts"
kt_at "$(kt_item palette 'QA amber.gpl' 8)" "OVERWRITE"; kt_click OK; wait_for 0.8 "installed"
grep -q "255 176 0" "$PD/QA amber.gpl" && pass "OVERWRITE: the kit's amber" || fail "OVERWRITE did not replace it"
kt_open "install kit"; kt_pick "$KT/retro.zip"; kt_click A0; kt_click CANCEL; wait_for 0.4 "cancel"; kt_w; is "$K_ON" 0 "CANCEL"
assert_no_crash; assert_window_exists
draw_quit; if [[ "$OLD_XDG" == __unset__ ]]; then unset XDG_DATA_HOME; else export XDG_DATA_HOME="$OLD_XDG"; fi; unset DRAW_DATA_DIR
rm -rf "$KT"
info "=== DRAW KIT done ==="
