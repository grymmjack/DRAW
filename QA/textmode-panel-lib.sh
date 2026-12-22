#!/bin/bash
# Helpers for the TEXTMODE panel tests (textmode-gradient-bins.sh, textmode-pattern.sh ...):
# source it after dock-lib.sh. Dump lines: TXP / TXPC (the panel), TMCR (cells), TGRX, TGRB*.
DP_TEXTMODE=$(awk '$1=="CONST" && $2=="DP_TEXTMODE" {print $4; exit}' "$DRAW_ROOT/GUI/DOCK.BI")
txp_read() { dk_settle; read -r _ T_VIS T_X T_Y T_W T_H T_SC T_CH T_VY T_VH T_COLS T_HOV T_OPEN <<< "$(grep -m1 '^TXP ' "$DK_DUMP")"; T_OPEN=${T_OPEN#|}; }
surf() { read -r _ _ S_ON S_K S_VX S_VY S_VW S_VH S_UW S_UH S_RDY <<< "$(grep "^PSURF $1 " "$DK_DUMP")"; }
vx() { surf "$DP_TEXTMODE"; if [[ "$S_ON" == -1 && "$S_UW" -gt 0 ]]; then echo $(( S_VX + ($1 - S_VX) * S_VW / S_UW )); else echo "$1"; fi; }
vy() { surf "$DP_TEXTMODE"; if [[ "$S_ON" == -1 && "$S_UH" -gt 0 ]]; then echo $(( S_VY + ($1 - S_VY) * S_VH / S_UH )); else echo "$1"; fi; }
txc() { local l; l=$(awk -v c="$1" '$1=="TXPC" && $11==c {print; exit}' "$DK_DUMP"); [[ -n "$l" ]] || return 1; read -r _ _ C_X C_Y C_W C_H C_VIS C_ON C_DIS _ <<< "$l"; }
txp_click() { # CODE [right]
    txp_read
    if ! txc "$1"; then fail "no control $1 in the panel"; return 1; fi
    local n=0 dir
    while [[ "$C_VIS" != -1 && $n -lt 30 ]]; do
        if (( C_Y > T_VY )); then dir=down; else dir=up; fi
        "scroll_$dir" "$(vx $(( T_X + T_W / 2 )))" "$(vy $(( T_VY + T_VH / 2 )))"; sleep 0.25; txp_read; txc "$1"; n=$(( n + 1 ))
    done
    if [[ "$C_VIS" != -1 ]]; then fail "control $1 is not in view"; return 1; fi
    local x y; x=$(vx $(( C_X + C_W / 2 ))); y=$(vy $(( C_Y + C_H / 2 )))
    if [[ "${2:-}" == right ]]; then right_click "$x" "$y"; else click "$x" "$y"; fi
    wait_for 0.6 "click $1"; dk_park; dk_settle
}
row() { local l; l=$(grep -m1 "^TMCR $1 " "$DK_DUMP"); echo "${l#*|}"; }       # ROW -> all its cells (4 chars each)
cellv() { local r; r=$(row "$2"); echo "${r:$(( $1 * 4 )):4}"; }                 # COL ROW -> its 4 chars
codes() { local r i out=""; r=$(row "$1"); for (( i = $2; i < $2 + $3; i++ )); do out+="${r:$(( i * 4 )):2} "; done; echo "${out% }"; }
rep() { local i out=""; for (( i = 0; i < $2; i++ )); do out+="$1"; done; echo "$out"; }
tgrx() { read -r _ G_ARMED G_DRAG G_LAID G_STEPS G_SHAPE G_REP G_REV G_CURVE G_GAM G_RULE G_EDGE G_COLORS G_MEAS G_MODE G_RAMP <<< "$(grep -m1 '^TGRX ' "$DK_DUMP")"; }
cell_px() { # COL ROW -> CX CY: the middle of that 8 x 16 cell on screen
    read -r _ CV_W CV_H _ <<< "$(grep -m1 '^CANVAS ' "$DK_DUMP")"; read -r _ CR_X CR_Y CR_W CR_H <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"
    CX=$(( CR_X + ($1 * 8 + 4) * CR_W / CV_W )); CY=$(( CR_Y + ($2 * 16 + 8) * CR_H / CV_H ))
}

settle() { wait_for "${1:-0.5}" "${2:-settle}"; dk_park; dk_settle; }
menu_pick() { # VALUE: a row of the open dock menu
    local ry rh
    read -r _ MO _ _ MX _ <<< "$(grep -m1 '^DMENU ' "$DK_DUMP")"
    if [[ "$MO" != -1 ]]; then fail "no menu open"; return 1; fi
    read -r ry rh _ <<< "$(awk -v v="$1" '$1=="DMENUR" && $3==v {print $4" "$5; exit}' "$DK_DUMP")"
    if [[ -z "$ry" ]]; then fail "no menu row $1"; key Escape; return 1; fi
    click $(( MX + 12 )) $(( ry + rh / 2 )); wait_for 0.6 "menu row $1"; dk_park; dk_settle
}
tm_layer() { # an ANSI 80x25 layer being edited, FG red (4), BG blue (1); its COLORS section open
    dk_begin
    key t; settle 0.6 "text tool"
    local l bx by bw; l=$(grep -m1 '^TMBC 1 ' "$DK_DUMP"); read -r _ _ bx by bw <<< "$l"
    [[ -n "$l" ]] || { fail "no TEXTMODE toggle on the Text bar"; return 1; }
    click $(( bx + bw / 2 )) $(( by + 6 )); settle 0.6 "TEXTMODE on"
    read -r _ CR_X CR_Y _ <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"
    click $(( CR_X + 2 )) $(( CR_Y + 2 )); settle 0.8 "a TEXTMODE layer"
    read -r _ _ G_COLS G_ROWS G_CW G_CH G_KIND G_ICE _ <<< "$(grep -m1 '^TMG ' "$DK_DUMP")"
    [[ "$G_COLS $G_ROWS $G_CW $G_CH $G_KIND" == "80 25 8 16 1" ]] && pass "an ANSI 80x25 layer of 8 x 16 cells" || { fail "the layer: TMG '$(grep -m1 '^TMG ' "$DK_DUMP")'"; return 1; }
    txp_click PAL4; txp_click PAL1 right
}
mark() { # COL ROW W H: click there, mark W x H cells
    local i; cell_px "$1" "$2"; click "$CX" "$CY"; settle 0.5 "cursor"
    for (( i = 1; i < $3; i++ )); do key shift+Right; done
    for (( i = 1; i < $4; i++ )); do key shift+Down; done
    settle 0.4 "marked"
}
tm_scratch_launch() { # DRAW with a scratch data folder: TM_DATA (the bins' files)
    TM_DIR="/tmp/draw-qa-tm-$$"; TM_DATA="$TM_DIR/data/DRAW"; mkdir -p "$TM_DATA"
    TM_OLD_XDG="${XDG_DATA_HOME-__unset__}"
    export XDG_DATA_HOME="$TM_DIR/data" DRAW_DATA_DIR="$TM_DATA"
    command -v cygpath >/dev/null && DRAW_DATA_DIR=$(cygpath -w "$DRAW_DATA_DIR")
    draw_quit; draw_settle
    draw_launch 15; wait_for 1.2 "DRAW up with a scratch data folder"
}
tm_scratch_end() {
    draw_quit
    if [[ "$TM_OLD_XDG" == __unset__ ]]; then unset XDG_DATA_HOME; else export XDG_DATA_HOME="$TM_OLD_XDG"; fi
    unset DRAW_DATA_DIR
    rm -rf "$TM_DIR"
}
