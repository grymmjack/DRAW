#!/bin/bash
# =============================================================================
# move-lib.sh - the Move Brush tests' helpers (anim-move-3d.sh, aa-move-brush.sh): a 192x32 sheet of
#   6 frames of 32x32 with a red 8x4 bar in frame 1 ($M3_DIR/sheet.png), m3_read (the dump),
#   m3_start / m3_set ROW SLOT TEXT VAR / m3_key / m3_cmd / m3_undo
# =============================================================================
M3_PY="$DRAW_ROOT/QA/fixtures/png-chunk.py"
M3_DUMPF="$DRAW_ROOT/QA/.dock-dump.txt"
M3_DIR="/tmp/draw-qa-animmove3d-$$"
mkdir -p "$M3_DIR"
magick -size 192x32 xc:none -fill '#c04040' -draw 'rectangle 12,14 19,17' "PNG32:$M3_DIR/plain.png"
M3_BLOB=$(python3 -c "import struct;print(struct.pack('<10h',1,32,32,0,0,6,1,12,0,0).hex())")
python3 "$M3_PY" put "$M3_DIR/plain.png" "$M3_DIR/sheet.png" drAn "$M3_BLOB"

m3_settle() { { hover 300 250; wait_for 0.15 "render"; hover 305 252; wait_for 0.15 "render"; } >&2; }
m3_line() { grep -m1 "^$1 " "$M3_DUMPF" 2>/dev/null; }
m3_read() {
    m3_settle
    read -r _ _ A_COUNT A_CUR _ <<< "$(m3_line ANIM)"
    read -r _ M_ON M_DRAG M_PATH M_FROM M_EASE M_EVERY M_X0 M_Y0 M_X1 M_Y1 M_N M_HIST _ <<< "$(m3_line MVB)"
    read -r _ V_PATH V_COUNT V_Z V_TX V_TY V_TZ V_S0 V_S1 V_O0 V_O1 V_T0 V_T1 V_PLAY V_NPTS V_DUR V_PLAIN V_FG _ <<< "$(m3_line MVBV)"
    read -r _ P_VIS P_DOCK P_X P_Y P_W P_H P_SC _ <<< "$(m3_line ANIMP)"
    read -r _ PM_ON PM_Y1 PM_Y2 PM_Y3 PM_Y4 PM_Y5 PM_Y6 PM_Y7 PM_Y8 PM_Y9 PM_Y10 PM_S1 PM_S2 PM_S3 PM_VW _ <<< "$(m3_line ANIMPM)"
    read -r _ _ _ _ _ _ _ _ _ L_RH _ _ _ L_PAD L_PW _ <<< "$(m3_line ANIMPL)"
    M_P=$(m3_line MVBP | cut -d' ' -f2-)
    M_B=$(m3_line MVBB | cut -d' ' -f2-)
    M_A=$(m3_line MVBA | cut -d' ' -f2-)
    local p k; p=($(m3_line ANIMLBP)); PX=""; PY=""; PW=""; PH=""
    for (( k = 3; k + 4 < ${#p[@]}; k += 5 )); do
        if [[ "${p[$k]}" == "$A_CUR" ]]; then PX=${p[$((k + 1))]}; PY=${p[$((k + 2))]}; PW=${p[$((k + 3))]}; PH=${p[$((k + 4))]}; fi
    done
}
m3_s() { echo "MVB on ${M_ON:-?} path ${M_PATH:-?} from ${M_FROM:-?} (${M_X0:-?},${M_Y0:-?})-(${M_X1:-?},${M_Y1:-?}) n ${M_N:-?}; MVBV $V_PATH $V_COUNT z $V_Z turn $V_TX/$V_TY/$V_TZ size $V_S0-$V_S1 op $V_O0-$V_O1 tint $V_T0-$V_T1 play $V_PLAY pts $V_NPTS plain $V_PLAIN"; }
m3_px() { echo $(( PX + (2 * $1 + 1) * PW / 64 )); }   # cell px -> viewport (32 px cells)
m3_py() { echo $(( PY + (2 * $1 + 1) * PH / 64 )); }
m3_key() { park_mouse; key "$1"; wait_for 0.6 "$1"; }
m3_cmd() { # never type unless the palette is open: the query would go in as hotkeys
    local try ok=0
    for try in 1 2 3; do
        park_mouse; key question; wait_for 1.0 "Command palette"
        grep -q '^POPUP cmdpalette' "$M3_DUMPF" 2>/dev/null && { ok=1; break; }
        m3_settle; grep -q '^POPUP cmdpalette' "$M3_DUMPF" 2>/dev/null && { ok=1; break; }
        info "the palette did not open - again"
    done
    (( ok )) || { info "no palette for '$1'"; return 1; }
    type_text "$1"; wait_for "$(awk -v n=${#1} 'BEGIN{printf "%.1f", 0.6 + n * 0.08}')" "Filtered"
    key Return; wait_for 1.0 "$1"
}
m3_hclick() { mouse_down "$1" "$2"; sleep 0.15; mouse_up; wait_for 0.5 "click"; }
# a Move box: ROW SLOT -> viewport middle
m3_box() { # ROW SLOT
    m3_read
    local y="PM_Y$1" s="PM_S$2"
    echo "$(( P_X + (${!s} + PM_VW / 2) * P_SC / 100 )) $(( P_Y + (${!y} + L_RH / 2) * P_SC / 100 ))"
}
m3_chip() { # ROW K N - chip K (0-based) of N across the row
    m3_read
    local y="PM_Y$1" w x
    w=$(( (L_PW - 2 * L_PAD - 2 * ($3 - 1)) / $3 ))
    x=$(( L_PAD + $2 * (w + 2) + w / 2 ))
    echo "$(( P_X + x * P_SC / 100 )) $(( P_Y + (${!y} + L_RH / 2) * P_SC / 100 ))"
}
m3_type() { # ROW SLOT TEXT
    local x y; read -r x y <<< "$(m3_box "$1" "$2")"
    m3_hclick "$x" "$y"; wait_for 0.8 "input box"
    type_text "$3"; wait_for 0.3 "typed"; key Return Return; wait_for 0.8 "typed $3"
}
m3_set() { # ROW SLOT TEXT VAR - type, read back, once more if it did not take
    m3_type "$1" "$2" "$3"; m3_read
    [[ "${!4}" == "$3" ]] || { info "box $1/$2 is '${!4}', not $3 - again"; m3_type "$1" "$2" "$3"; m3_read; }
}
m3_tap() { local x y; read -r x y <<< "$(m3_chip "$@")"; m3_hclick "$x" "$y"; }
m3_undo() { local h0; m3_read; h0=$M_HIST; m3_key ctrl+z; m3_read; [[ "$M_HIST" == "$h0" ]] && { m3_key ctrl+z; m3_read; }; }
m3_start() { # the mode on (and the panel on its Move rows)
    m3_cmd "move brush: start"; m3_read
    [[ "$M_ON" == -1 ]] || { m3_cmd "move brush: start"; m3_read; }
}
m3_field() { # LINE FRAME -> that frame's field ("f:..." -> "...")
    local w; for w in $1; do [[ "${w%%:*}" == "$2" ]] && { echo "${w#*:}"; return; }; done
}
m3_empty="1:- 2:- 3:- 4:- 5:- 6:-"
