# modem-lib.sh - helpers for the modem preview's tests (dump: TOOLS/MODEM.BI)
MD_DUMP="${DK_DUMP:-$DRAW_ROOT/QA/.dock-dump.txt}"
is() { [[ "$1" == $2 ]] && pass "$3: ${1:-none}" || { fail "$3: '$1', wanted '$2'"; screenshot "modem-fail"; }; }
md_l() { grep -m1 "^$1 " "$MD_DUMP" 2>/dev/null; }
# 1 playing 2 byte 3 bytes 4 step 5 steps 6 speed 7 compression 8 loop 9 code on 10 code shown 11 whole 12 zoom% 13 x 14 y 15 w 16 h 17 kind
md_n() { local v; v="$(md_l MODEM | cut -d' ' -f$(( $1 + 1 )))"; echo "${v:-0}"; }
md_settle() { sleep 0.35; }
md_wait() { sleep "$2"; }
md_box() { grep -m1 "^MODEMB $1 " "$MD_DUMP" | cut -d' ' -f3-6; }
md_press() { local x y w h; read -r x y w h <<< "$(md_box $1)"; [[ -n "$h" ]] || { fail "no $1 button"; return; }; click $(( x + w / 2 )) $(( y + h / 2 )); md_settle; }
md_seek() { local x y w h; read -r x y w h <<< "$(md_box SEEK)"; click $(( x + w * $1 / 100 )) $(( y + h / 2 )); md_settle; } # PERCENT
md_px() { # X Y of the picture -> its colour on the screen
    local z x y; z=$(md_n 12); x=$(( $(md_n 13) + ($1 * 2 + 1) * z / 200 )); y=$(( $(md_n 14) + ($2 * 2 + 1) * z / 200 ))
    snap_region "$x" "$y" 1 1 md_px >/dev/null; magick "${SNAP_RESULT:-/nonexistent}" -format '%[hex:p{0,0}]' info: 2>/dev/null | cut -c1-6
}
