#!/bin/bash
# textmode-art-lib.sh - helpers of the textmode-art*.sh tests (TEXTMODE ART: the Text bar's
# TEXTMODE controls, the cell grid, the dump lines TMB / TMG / TMR / TMC / TMSEL / TMFL ...).
# Sourced after dock-lib.sh. Split out of textmode-art.sh (2026-12-16: one 700 s test -
# 1100 s on Windows, past its timeout - is now four that run side by side under -j).
tm_read() { read -r _ TM_ON TM_KIND TM_CANVAS TM_FONTSEL TM_ICE TM_NINE TM_DD TM_SLOT _ <<< "$(grep -m1 '^TMB ' "$DK_DUMP")"; read -r _ K_FG K_BG _ <<< "$(grep -m1 '^TMK ' "$DK_DUMP")"; tg_read; cv_read; }
tm_ctl() { # ID -> CX CY: the control's centre (viewport px); empty when not shown
    local l; l=$(grep -m1 "^TMBC $1 " "$DK_DUMP"); CX=""; CY=""
    [[ -n "$l" ]] || return 1
    read -r _ _ x y w <<< "$l"; CX=$(( x + w / 2 )); CY=$(( y + 6 ))
}
tm_click() { tm_ctl "$1" || { fail "control $1 not shown"; return 1; }; click "$CX" "$CY"; wait_for 0.4 "click control $1"; dk_park; dk_settle; tm_read; }
tm_pick() { # CONTROL ROW: open its list, click row ROW
    local x y w h; tm_click "$1" || return 1
    read -r _ x y w h <<< "$(grep -m1 '^TMBDD ' "$DK_DUMP")"
    [[ -n "$h" ]] || { fail "control $1: no list"; return 1; }
    click $(( x + w / 2 )) $(( y + 1 + $2 * 12 + 6 )); wait_for 0.4 "pick row $2"; dk_park; dk_settle; tm_read
}
tg_read() { read -r _ G_SLOT G_COLS G_ROWS G_CW G_CH G_KIND G_ICE G_NINE G_CC G_CR _ <<< "$(grep -m1 '^TMG ' "$DK_DUMP")"; }
cv_read() { read -r _ CV_W CV_H _ <<< "$(grep -m1 '^CANVAS ' "$DK_DUMP")"; read -r _ CR_X CR_Y CR_W CR_H <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"; }
cv_click() { # canvas px X Y -> click there on screen
    cv_read; click $(( CR_X + $1 * CR_W / CV_W )) $(( CR_Y + $2 * CR_H / CV_H )); wait_for 0.4 "click canvas $1,$2"; dk_park; dk_settle; tm_read
}
cell_click() { cv_click $(( $1 * G_CW + G_CW / 2 )) $(( $2 * G_CH + G_CH / 2 )); } # COL ROW of the edited grid
tr_row() { # ROW -> its cells as text (retried: DRAW may be rewriting the dump just then)
    local l n
    for n in 1 2 3 4 5; do l=$(grep -m1 "^TMR $1 " "$DK_DUMP" 2>/dev/null) && break; sleep 0.1; done
    sed 's/^[^|]*|//' <<< "$l"
}
tkey() { key "$@"; wait_for 0.25 "key $*"; dk_park; dk_settle; tm_read; }
ttype() { type_text "$1"; wait_for 0.5 "type $1"; dk_park; dk_settle; tm_read; }
tm_shown() { local i s=""; for i in "$@"; do grep -q "^TMBC $i " "$DK_DUMP" && s+="$i "; done; echo "${s% }"; }
tbf_read() { local l; l=$(grep -m1 '^TMBF ' "$DK_DUMP"); read -r _ BF_X BF_Y BF_W BF_FITS _ <<< "${l%%|*}"; BF_NAME=${l#*|}; }
cg_read() { read -r _ CG_W CG_H _ <<< "$(grep -m1 '^CHARGRID ' "$DK_DUMP")"; }
tm_ins() { grep -m1 '^TMINS ' "$DK_DUMP" | awk '{print $2}'; }
tmf() { grep -m1 '^TMF ' "$DK_DUMP" | cut -d' ' -f2-; }
tmc_ch() { grep -m1 '^TMC ' "$DK_DUMP" | cut -d' ' -f4; }
tsel() { grep -m1 '^TMSEL ' "$DK_DUMP" | cut -d' ' -f2-; }
cell_xy() { cv_read; echo "$(( CR_X + ($1 * G_CW + G_CW / 2) * CR_W / CV_W )) $(( CR_Y + ($2 * G_CH + G_CH / 2) * CR_H / CV_H ))"; }
dmenu() { read -r _ DM_OPEN _ _ DM_X DM_Y DM_W DM_N <<< "$(grep -m1 '^DMENU ' "$DK_DUMP")"; }
tfl() { grep -m1 '^TMFL ' "$DK_DUMP" | cut -d' ' -f2-; }
