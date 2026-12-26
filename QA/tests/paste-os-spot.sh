#!/bin/bash
# =============================================================================
# paste-os-spot.sh - QA test: where Paste from OS Clipboard puts the picture
#   (TOOLS/SELECTION CLIPBOARD_os_spot): its top left on the selection's top left, whatever the
#   sizes; without a selection the middle of the canvas as it is panned, not the document's
# QA-OS: linux
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
vn_helpers
info "=== paste from the OS clipboard: where ==="
[[ -n "${QA_IN_XVFB:-}" ]] && command -v xclip >/dev/null || { info "offscreen with xclip only (never the user's clipboard)"; vx_done; return 0 2>/dev/null || exit 0; }
magick -size 320x200 xc:none PNG32:"$VX/doc.png"; magick -size 40x20 xc:'#ff0000' PNG32:"$VX/clip.png"
DOC="$VX/doc.draw"; vx_run mk "$VX/doc.png" --export "$DOC"; vx_relaunch "$DOC"
clip() { timeout 3 xclip -selection clipboard -t image/png -i "$VX/clip.png" 2>/dev/null; local n; for n in {1..20}; do timeout 2 xclip -selection clipboard -o -t TARGETS 2>/dev/null | grep -q image/png && break; sleep 0.2; done; sleep 0.3; }
where() { { key b; wait_for 0.6 "put down"; key ctrl+s; wait_real 1.5 "saved"; } >&2; vx_run o "$DOC" --export "$VX/o.png"; vx_box "$VX/o.png" FF0000FF; }
back() { undo; k ctrl+d; }
paste() { clip; park_mouse; key ctrl+shift+v; wait_for 1.0 "pasted"; vx_settle; }

paste; w "$(where)" "140 90 179 109" "nothing selected, not panned: the middle"; back
k m; m 200 30 300 150; paste; screenshot "paste-os-selection"; w "$(where)" "200 30 239 49" "a selection: top left on top left, its size does not count"; back
k m; m 250 150 260 158; paste; w "$(where)" "250 150 289 169" "a selection smaller than the picture"; back
W0=$(grep -m1 '^CANVR ' "$VX_DUMP" | cut -d' ' -f2,3)
vn_at 160 100; raw_key down space; sleep 0.2; drag $AX $AY $(( AX - 120 )) $(( AY - 60 )); sleep 0.1; raw_key up space; wait_for 0.6 "panned"; vx_settle
read -r _ x y cw _ <<< "$(grep -m1 '^CANVR ' "$VX_DUMP")"; read -r x0 y0 <<< "$W0"
[[ "$x" != "$x0" ]] && pass "panned from $W0 to $x $y" || fail "did not pan: $W0"
read -r ex ey <<< "$(awk -v a=$x0 -v b=$x -v c=$y0 -v d=$y -v w=$cw 'BEGIN{z = w / 320; printf "%d %d\n", 160 + (a - b) / z - 20, 100 + (c - d) / z - 10}')"
paste; screenshot "paste-os-panned"; R="$(where)"; read -r a b _ <<< "$R"; [[ "$a" =~ ^-?[0-9]+$ && "$b" =~ ^-?[0-9]+$ ]] || { info "nothing pasted: $R"; a=-999; b=-999; }
(( a - ex <= 1 && ex - a <= 1 && b - ey <= 1 && ey - b <= 1 )) && pass "panned: the middle of the view ($a,$b)" || fail "panned: $a,$b, wanted $ex,$ey"
assert_no_crash
vx_done
