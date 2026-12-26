#!/bin/bash
# =============================================================================
# new-image-text-systems.sh — QA test: the NEW IMAGE dialog's text-mode SYSTEMS
# presets make a ready-to-type document (GUI/NEW-IMAGE.BM, GUI/NEW-IMAGE-OPTS.BM;
# ASSETS/PRESETS/NEW-IMAGE/SYSTEMS/*.nip).
#
#   - ANSI 80X25: 720 x 400 (9PX on - Rick 2026-12-07), EGA, QB64's 8x16 font
#     (_FONT 16), gray on black
#   - ANSI 80X50: 720 x 400 (9PX on), EGA, QB64's 8x8 font (_FONT 8), gray on black
#   - C=64 PETSCII: 320 x 200 on C=64 blue, the C=64 palette, the PETSCII font,
#     light blue
#   - PET PETSCII: 320 x 200 on black, the 2-colour PET palette, the PET PETSCII
#     font, PET green
#   each: the Text tool, Character Mode, the character map on, the character grid
#   and the grid OFF (Rick 2026-12-07: distracting), and
#   TEXTMODE on (ANSI 80X25 / 80X50, PETSCII 40X25), and the document ready to
#   type: the BG layer and a TEXTMODE layer over it, being edited (Rick
#   2026-12-10 - before, the first click made it)
#   9PX on ANSI 80X25: the first layer is 9 px; with nothing being edited 9PX
#   off re-edits it at 8 px, 640 wide; on again: the canvas grows 640 -> 720 and
#   the new strip is black (never the gray / BG)
#
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt PREVIEW_VISIBLE=0 PREVIEW_FOLLOW=1 PREVIEW_AA=FALSE PREVIEW_FILL=0 TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE TEXTMODE_ANSI_FG=-1 TEXTMODE_ANSI_BG=-1 TEXTMODE_PETSCII_FG=-1 TEXTMODE_PETSCII_BG=-1
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== NEW IMAGE: text-mode systems ==="

NT_DIR="/tmp/draw-qa-newimg-text-$$"
mkdir -p "$NT_DIR/data/DRAW/NEW-IMAGE-PRESETS"
NT_OLD_XDG_DATA="${XDG_DATA_HOME-__unset__}"
export XDG_DATA_HOME="$NT_DIR/data"
# DRAW_DATA_DIR moves the data folder on every OS (CORE/PATHS) - XDG_DATA_HOME alone is
# Linux-only: Windows wrote the presets to %APPDATA% and never read the test's (2026-12-09)
export DRAW_DATA_DIR="$NT_DIR/data/DRAW"
command -v cygpath >/dev/null && DRAW_DATA_DIR=$(cygpath -w "$DRAW_DATA_DIR")
draw_quit; draw_settle
draw_launch 15
wait_for 1.2 "DRAW up with a scratch data folder"
NI_F="$DK_DUMP.newimg"

ni_read() { read -r _ NI_OPEN NI_RES NI_W NI_H NI_BG _ <<< "$(grep -m1 '^NEWIMG ' "$NI_F" 2>/dev/null)"; }
ni_xy() { # CONTROL -> NX NY, its centre (viewport px)
    ni_reveal "$1"
    local l; l=$(grep -m1 "^NEWIMGC $1 " "$NI_F" 2>/dev/null)
    read -r _ _ cx cy cw ch <<< "$l"
    NX=$(( ${cx:-0} + ${cw:-0} / 2 )); NY=$(( ${cy:-0} + ${ch:-0} / 2 ))
}
ni_click() { ni_xy "$1"; click "$NX" "$NY"; wait_for 0.35 "click $1"; ni_read; }
ni_open() { # Ctrl+N, then wait for the dialog's first dump
    local t; rm -f "$NI_F"; key ctrl+n; wait_for 1.0 "File > New"
    for t in 1 2 3 4 5 6 7 8 9 10 11 12; do ni_read; [[ "$NI_OPEN" == 1 ]] && break; wait_for 0.5 "dialog dump"; done
    wait_for 0.2 "settle"; ni_read
}
nt_read() { NT_NAMES=$(grep -m1 '^NEWIMGT ' "$NI_F" 2>/dev/null | sed 's/^[^|]*//'); }
nt_idx() { echo "$NT_NAMES" | tr '|' '\n' | sed '1d' | grep -n -x -F "$1" | head -1 | cut -d: -f1; }
nt_whole() { # I - tile I is shown whole (the list's peeking rows are cut, so shorter than the rest)
    local h mx; h=$(grep -m1 "^NEWIMGC LT$1 " "$NI_F" | awk '{print $6}'); [[ -n "$h" ]] || return 1
    mx=$(grep '^NEWIMGC LT[0-9]* ' "$NI_F" | awk '{print $6}' | sort -n | tail -1); (( h >= mx ))
}
nt_show() { # I - wheel the list (over its first tile shown) until tile I is in view, whole
    local k a; for k in 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20; do
        nt_whole "$1" && return 0
        a=$(grep -m1 '^NEWIMGC LT[0-9]* ' "$NI_F" | awk '{print $2}')
        ni_xy "$a"
        if (( $1 < ${a#LT} )); then scroll_up "$NX" "$NY"; else scroll_down "$NX" "$NY"; fi
        wait_for 0.3 "wheel the list"; ni_read
    done
}
# DRAW's live value of option KEY (the dock dump's NEWSET line)
ns_get() { grep -m1 '^NEWSET ' "$DK_DUMP" 2>/dev/null | tr '|' '\n' | grep -m1 "^$1=" | sed "s/^$1=//"; }
doc_read() {
    { hover 300 250; wait_for 0.15 "render"; hover 303 251; wait_for 0.25 "render"; } >&2
    read -r _ D_W D_H _ <<< "$(grep -m1 '^CANVAS ' "$DK_DUMP")"
    read -r _ L1PX _ <<< "$(grep -m1 '^L1PX ' "$DK_DUMP")"
    ND_PAL=$(grep -m1 '^NEWDOC ' "$DK_DUMP" | sed 's/.*|//')
}

# TEXTMODE state (GUI/TEXTMODE-BAR dump lines)
tm_read() { read -r _ TM_ON TM_KIND TM_CANVAS TM_FONTSEL TM_ICE TM_NINE TM_DD TM_SLOT _ <<< "$(grep -m1 '^TMB ' "$DK_DUMP")"; tg_read; cv_read; }
tm_ctl() { local l; l=$(grep -m1 "^TMBC $1 " "$DK_DUMP"); CX=""; CY=""; [[ -n "$l" ]] || return 1; read -r _ _ x y w <<< "$l"; CX=$(( x + w / 2 )); CY=$(( y + 6 )); }
tm_click() { tm_ctl "$1" || { fail "control $1 not shown"; return 1; }; click "$CX" "$CY"; wait_for 0.6 "click control $1"; dk_park; dk_settle; tm_read; }
tg_read() { read -r _ G_SLOT G_COLS G_ROWS G_CW G_CH G_KIND G_ICE G_NINE _ <<< "$(grep -m1 '^TMG ' "$DK_DUMP")"; }
cv_read() { read -r _ CV_W CV_H _ <<< "$(grep -m1 '^CANVAS ' "$DK_DUMP")"; read -r _ CR_X CR_Y CR_W CR_H <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"; }
cv_click() { cv_read; click $(( CR_X + $1 * CR_W / CV_W )) $(( CR_Y + $2 * CR_H / CV_H )); wait_for 0.5 "click canvas $1,$2"; dk_park; dk_settle; tm_read; }
tr_row() { local l n; for n in 1 2 3 4 5; do l=$(grep -m1 "^TMR $1 " "$DK_DUMP" 2>/dev/null) && break; sleep 0.1; done; sed 's/^[^|]*|//' <<< "$l"; }

# NAME W H BG(- = as set) PALETTE-FILE FONT FG PAINT-BG TM-KIND TM-CANVAS - pick the SYSTEMS tile, OK, check what was made
check_system() {
    local nm=$1 w=$2 h=$3 bg=$4 pal=$5 font=$6 fg=$7 pbg=$8 tk=$9 tc=${10} nine=${11} cols=${12} rows=${13} I got
    ni_open; ni_click TAB1; nt_read
    I=$(nt_idx "$nm")
    [[ -n "$I" ]] || { fail "$nm: not on the SYSTEMS tab [$NT_NAMES]"; key Escape; wait_for 0.5 "cancel"; return; }
    nt_show "$I"; ni_click "LT$I"
    [[ "$NI_W $NI_H" == "$w $h" && ( "$bg" == - || "$NI_BG" == "$bg" ) ]] && pass "$nm: $w x $h, BG ${bg/-/as set}" || fail "$nm tile: ${NI_W}x$NI_H bg $NI_BG"
    screenshot "new-image-$nm"
    ni_click OK; doc_read
    [[ "$D_W $D_H" == "$w $h" && ( "$bg" == - || "$L1PX" == "$bg" ) && "$ND_PAL" == "$pal" ]] && pass "$nm: made $w x $h, BG ${bg/-/as set}, palette $pal" \
        || fail "$nm doc: ${D_W}x$D_H l1 $L1PX pal [$ND_PAL]"
    got="$(ns_get TOOL) $(ns_get CHAR_MODE) $(ns_get CHARMAP) $(ns_get CHAR_GRID) $(ns_get FG) $(ns_get PAINT_BG)"
    [[ "$got" == "TEXT 1 1 0 $fg $pbg" && "$(awk '/^GRID /{print $6; exit}' "$DK_DUMP")" == 0 ]] && pass "$nm: the Text tool, Character Mode, char map, no char grid / grid (Rick 2026-12-07), FG $fg" || fail "$nm setup: $got grid $(grep -m1 "^GRID " "$DK_DUMP")"
    [[ "$(ns_get FONT)" == "$font" ]] && pass "$nm: font $font" || fail "$nm font: [$(ns_get FONT)]"
    tm_read
    [[ "$TM_ON $TM_KIND $TM_CANVAS $TM_NINE" == "-1 $tk $tc $nine" ]] && pass "$nm: TEXTMODE on (kind $tk, canvas $tc, 9PX $nine)" || fail "$nm TEXTMODE: on $TM_ON kind $TM_KIND canvas $TM_CANVAS 9PX $TM_NINE"
    # ready to type (Rick 2026-12-10: "a text layer by default with a bg layer under it only")
    local nl; nl=$(grep -c '^LAYERN ' "$DK_DUMP")
    [[ "$nl" == 2 && "${TM_SLOT:-0}" -gt 0 && "$G_COLS $G_ROWS" == "$cols $rows" ]] && pass "$nm: ready to type - the BG layer and a $cols x $rows TEXTMODE layer over it, being edited" || fail "$nm layers: $nl layers, editing slot $TM_SLOT, grid $G_COLS x $G_ROWS"
    # the Preview as a view pane (Rick 2026-12-07): shown, SMOOTH, black through transparency, no FOLLOW POINTER
    read -r _ PV_VIS _ _ _ _ _ PV_AA PV_FILL PV_FP _ <<< "$(grep -m1 '^PVW ' "$DK_DUMP")"
    [[ "$PV_VIS" != 0 && "$PV_AA $PV_FILL $PV_FP" == "1 1 0" ]] && pass "$nm: the Preview up, SMOOTH, BLACK, no FP" || fail "$nm Preview: $(grep -m1 '^PVW ' "$DK_DUMP")"
    screenshot "new-image-$nm-made"
}

check_system "ANSI 80X25"   720 400 000000FF "EGA (16).GPL" "QB64 8x16"             AAAAAAFF 000000FF 1 0 -1 80 25

# --- 9PX: the layer there is re-rendered, the canvas grows black (R3-6) ----------------------
NT_S0=$TM_SLOT
cv_click 20 20
(( TM_SLOT > 0 )) && [[ "$TM_SLOT" == "$NT_S0" ]] && pass "ANSI 80X25: a click puts the cursor on the layer already there" || fail "click: slot $TM_SLOT (made with slot $NT_S0): $(grep -m1 '^TMB ' "$DK_DUMP")"
[[ "$G_NINE $G_CW $CV_W" == "-1 9 720" ]] && pass "ANSI 80X25: the layer is 9 px from the start (720 wide)" || fail "ANSI layer: nine $G_NINE cell $G_CW canvas $CV_W"
type_text "AB"; wait_for 0.5 "typed"; key Escape; wait_for 0.5 "editing done"; dk_park; dk_settle; tm_read
(( TM_SLOT == 0 )) && pass "Esc: nothing being edited" || fail "still editing slot $TM_SLOT"
# (the preset's TEXTMODE workspace shows the TEXTMODE panel, and the Text bar then keeps only TEXTMODE + KIND: panel off)
key question; wait_for 1.0 "Command palette"; type_text "TEXTMODE Panel (show"; wait_for 0.8 "filtered"; key Return; wait_for 1.0 "TEXTMODE panel off"; dk_park; dk_settle; tm_read
tm_click 8
[[ "$G_NINE $G_CW $CV_W" == "0 8 640" ]] && pass "9PX off: 8 px cells, 640 wide (no question: the strip was only black)" || fail "9PX off: nine $G_NINE cell $G_CW canvas $CV_W"
screenshot "new-image-ansi-8px"
key Escape; wait_for 0.5 "editing done"; dk_park; dk_settle; tm_read
tm_click 8
read -r _ _ L1TR _ <<< "$(grep -m1 '^L1PX ' "$DK_DUMP")"
[[ "$TM_SLOT" != 0 && "$G_NINE $G_CW" == "-1 9" && "$TM_NINE" == -1 ]] && pass "9PX: the layer there turns 9 px (re-edited, cells 9 wide)" || fail "9PX: slot $TM_SLOT nine $G_NINE cell $G_CW bar $TM_NINE"
[[ "$CV_W $CV_H" == "720 400" ]] && pass "9PX: the canvas is 720 x 400" || fail "9PX canvas: ${CV_W}x$CV_H"
[[ "$L1TR" == 000000FF ]] && pass "9PX: the new strip is black" || fail "9PX strip: [$L1TR] (layer 1's top right)"
[[ "$(tr_row 1 | cut -c3-4)" == "AB" ]] && pass "9PX: the characters stay as they were" || fail "9PX row 1: [$(tr_row 1 | cut -c1-8)]"
screenshot "new-image-ansi-9px"
key Escape; wait_for 0.5 "editing done"; dk_settle
# a fresh DRAW for the rest: this document has unsaved text, and File > New would ask about it
draw_quit; draw_settle; draw_launch 15; wait_for 1.2 "DRAW up again"

check_system "ANSI 80X50"   720 400 000000FF "EGA (16).GPL" "QB64 8x8"              AAAAAAFF 000000FF 1 1 -1 80 50
# (C=64: TEXTMODE PETSCII puts C64 Pro on the Text bar's font list - round 2; the layer draws from the PETSCII bitmap font)
check_system "C=64 PETSCII" 320 200 2E2C9BFF "C=64 (16).GPL" "C64 Pro v1.0 STYLE"    706DEBFF 2E2C9BFF 2 2 0 40 25
# (a fresh DRAW: the C=64 document now holds a TEXTMODE layer, and File > New would ask about it)
draw_quit; draw_settle; draw_launch 15; wait_for 1.2 "DRAW up again"
check_system "PET PETSCII"  320 200 000000FF "PET (2).GPL"  "PETSCII PET 8x8"       41FF00FF 000000FF 2 2 0 40 25
assert_no_crash

draw_quit; draw_settle
if [[ "$NT_OLD_XDG_DATA" == __unset__ ]]; then unset XDG_DATA_HOME; else export XDG_DATA_HOME="$NT_OLD_XDG_DATA"; fi
unset DRAW_DATA_DIR
rm -rf "${NT_DIR:?}" "${NI_F:?}"
info "=== NEW IMAGE: text-mode systems: done ==="
