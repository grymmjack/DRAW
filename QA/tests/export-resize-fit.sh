#!/bin/bash
# =============================================================================
# export-resize-fit.sh - QA test: EXPORT's RESIZE TO FIT SYSTEM (Rick 2026-12-27: "automatically resize
#   while maintaining aspect ratio to fit the resolution if it's BIGGER than what it supports")
#   on as the window opens; a picture twice too big goes out whole; off: its corner; one that fits is not
#   touched; a PC system's BMP gets the screen's size; the command line only with SHRINK=1
# Machine pixels: an .art read back by DRAW as a .png
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt VIEWPORT_ZOOM=1
# QA-LAUNCH: self
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"; source "$DRAW_ROOT/QA/vector-lib.sh"
info "=== EXPORT: RESIZE TO FIT SYSTEM ==="
is() { [[ "$1" == $2 ]] && pass "$3: ${1:-none}" || { fail "$3: '$1', wanted '$2'"; screenshot "exportfit-fail"; }; }
XD="$VX_DUMP.export"; rm -f "$XD"
# 800 x 400 (2:1; a C=64 screen is 320 x 200): white, its right quarter black. Fitted: 320 x 160, a band of 20 above and below
magick -size 800x400 xc:white -fill black -draw 'rectangle 600,0 799,399' "PNG32:$VX/big.png"
magick -size 160x100 xc:white -fill black -draw 'rectangle 120,0 159,99' "PNG32:$VX/small.png"
px() { magick "$1" -format "%[fx:p{$2,$3}.r>0.5]" info: 2>/dev/null; }
corners() { echo "$(px "$1" 160 5) $(px "$1" 100 100) $(px "$1" 300 100) $(px "$1" 160 195)"; } # above, inside, the black quarter, below
pic() { vx_run r "$1" --export "$1.png"; corners "$1.png"; }
info "--- the command line ---"
vx_run a "$VX/big.png" --export-set SHRINK=1 --export "$VX/a.art"; is "$(pic "$VX/a.art")" "0 1 0 0" "SHRINK=1: all of it, bands above and below"
vx_run b "$VX/big.png" --export "$VX/b.art"; is "$(pic "$VX/b.art")" "1 1 1 1" "without it: the corner, as before"
vx_run c "$VX/small.png" --export-set SHRINK=1 --export "$VX/c.art"; vx_run d "$VX/small.png" --export "$VX/d.art"
cmp -s "$VX/c.art" "$VX/d.art" && pass "one that fits: the same file" || fail "a small picture was changed"
info "--- the window ---"
v() { grep -m1 "^EXPDV $1=" "$XD" | cut -d= -f2-; }
fld() { grep -m1 "^EXPD 1 " "$XD" | cut -d'|' -f$1; }
bx() { local l; l="$(grep -m1 -E "^EXPD[BT] $1 " "$XD")"; read -r _ _ x y w h _ <<< "$l"; [[ -n "$w" && "$w" != 0 ]] || { fail "no $1 on the dialog"; return 1; }; click $((x + w / 2)) $((y + h / 2)); wait_real 0.5 "$1"; }
sys() { local id y h t tw th tx f i
    id="$(awk -F'|' -v n="$1" '/^EXPDT/ && $2 == n { split($1, a, " "); print a[2] }' "$XD")"; [[ -n "$id" ]] || { fail "no tile $1"; return; }
    for i in {1..30}; do
        read -r _ _ _ y _ h _ <<< "$(grep -m1 "^EXPDT $id " "$XD")"; read -r _ _ tx t tw th <<< "$(grep -m1 '^EXPDB TAB_COMMON ' "$XD")"; read -r _ _ _ f _ <<< "$(grep -m1 '^EXPDB FMT ' "$XD")"
        (( y + h / 2 > t + th + 8 && y + h / 2 < f - 8 )) && break
        if (( y > t + th )); then scroll_down $((tx + 20)) $((t + th + 40)); else scroll_up $((tx + 20)) $((t + th + 40)); fi; wait_real 0.2 "wheel"
    done; bx "$id"; }
save() { bx OK; wait_real 1.0 "save dialog"; key ctrl+a; type_text "$1"; key Return Return; wait_real 1.5 "written"; }
xopen() { park_mouse; key alt+shift+e; wait_real 1.2 "EXPORT"; }
vx_relaunch "$VX/big.png"
xopen; bx TAB_SYSTEMS; sys "C=64 HIRES"; is "$(fld 3) $(v SHRINK)" "C64-ART -1" "on from the start"; screenshot "export-resize-fit"
save "$VX/w.art"; is "$(pic "$VX/w.art")" "0 1 0 0" "written whole"
xopen; bx SHRINK; is "$(v SHRINK)" 0 "off"; save "$VX/o.art"; is "$(pic "$VX/o.art")" "1 1 1 1" "off: the corner"
xopen; sys "VGA"; read -r _ _ X Y W H _ <<< "$(grep -m1 '^EXPDB FMT ' "$XD")"
for i in 5 4 6 7 3; do click $(( X + 30 )) $(( Y + H * i / 16 )); wait_real 0.5 "a format"; [[ "$(fld 3)" == PC-BMP ]] && break; done; bx SHRINK; screenshot "export-resize-vga"
is "$(fld 3) $(v SHRINK)" "PC-BMP -1" "VGA, BMP, on again"; is "$(grep -m1 '^EXPDS ' "$XD")" "EXPDS 320 X 133*" "its size, the pixels of a VGA screen allowed for"
is "$(v SYSTEM)" VGA "the machine picked stays"
save "$VX/p.bmp"; is "$(magick identify -format '%wx%h' "$VX/p.bmp" 2>/dev/null)" "320x133" "the BMP"
assert_no_crash; vx_done
