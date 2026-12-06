#!/bin/bash
# =============================================================================
# new-image-text-systems.sh — QA test: the NEW IMAGE dialog's text-mode SYSTEMS
# presets make a ready-to-type document (GUI/NEW-IMAGE.BM, GUI/NEW-IMAGE-OPTS.BM;
# ASSETS/PRESETS/NEW-IMAGE/SYSTEMS/*.nip).
#
#   - ANSI 80X25: 640 x 400, EGA, QB64's 8x16 font (_FONT 16), gray on black (BG as set)
#   - ANSI 80X50: 640 x 400, EGA, QB64's 8x8 font (_FONT 8), gray on black (BG as set)
#   - C=64 PETSCII: 320 x 200 on C=64 blue, the C=64 palette, the PETSCII font,
#     light blue
#   - PET PETSCII: 320 x 200 on black, the 2-colour PET palette, the PET PETSCII
#     font, PET green
#   each: the Text tool, Character Mode, the character map and grid on
#
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== NEW IMAGE: text-mode systems ==="

NT_DIR="/tmp/draw-qa-newimg-text-$$"
mkdir -p "$NT_DIR/data/DRAW/NEW-IMAGE-PRESETS"
NT_OLD_XDG_DATA="${XDG_DATA_HOME-__unset__}"
export XDG_DATA_HOME="$NT_DIR/data"
draw_quit; draw_settle
draw_launch 15
wait_for 1.2 "DRAW up with a scratch data folder"
NI_F="$DK_DUMP.newimg"

ni_read() { read -r _ NI_OPEN NI_RES NI_W NI_H NI_BG _ <<< "$(grep -m1 '^NEWIMG ' "$NI_F" 2>/dev/null)"; }
ni_xy() { # CONTROL -> NX NY, its centre (viewport px)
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
nt_show() { # I - wheel the list (over its first tile shown) until tile I is in view
    local k a; for k in 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20; do
        grep -q "^NEWIMGC LT$1 " "$NI_F" && return 0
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

# NAME W H BG(- = as set) PALETTE-FILE FONT FG PAINT-BG - pick the SYSTEMS tile, OK, check what was made
check_system() {
    local nm=$1 w=$2 h=$3 bg=$4 pal=$5 font=$6 fg=$7 pbg=$8 I got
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
    [[ "$got" == "TEXT 1 1 1 $fg $pbg" ]] && pass "$nm: the Text tool, Character Mode, char map + grid, FG $fg" || fail "$nm setup: $got"
    [[ "$(ns_get FONT)" == "$font" ]] && pass "$nm: font $font" || fail "$nm font: [$(ns_get FONT)]"
    screenshot "new-image-$nm-made"
}

check_system "ANSI 80X25"   640 400 -        "EGA (16).GPL" "QB64 8x16"             AAAAAAFF 000000FF
check_system "ANSI 80X50"   640 400 -        "EGA (16).GPL" "QB64 8x8"              AAAAAAFF 000000FF
check_system "C=64 PETSCII" 320 200 2E2C9BFF "C=64 (16).GPL" "PETSCII unshifted 8x8" 706DEBFF 2E2C9BFF
check_system "PET PETSCII"  320 200 000000FF "PET (2).GPL"  "PETSCII PET 8x8"       41FF00FF 000000FF
assert_no_crash

draw_quit; draw_settle
if [[ "$NT_OLD_XDG_DATA" == __unset__ ]]; then unset XDG_DATA_HOME; else export XDG_DATA_HOME="$NT_OLD_XDG_DATA"; fi
rm -rf "${NT_DIR:?}" "${NI_F:?}"
info "=== NEW IMAGE: text-mode systems: done ==="
