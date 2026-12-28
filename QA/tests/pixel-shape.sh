#!/bin/bash
# =============================================================================
# pixel-shape.sh - QA test: pixels that are not square (CORE/PIXEL-SHAPE)
#   1. the presets carry it (PIXEL_SHAPE=); a 4:3 picture is as wide as it should be on a C=128 with SHAPE=1, and
#      half that without; one of the screen's own size is the same file either way
#   2. a C=128 document has it, keeps it in the .draw, an old .draw gets its system's; a .prg opened too
#   3. NEW IMAGE's PX SHAPE: the machine's, or your own numbers
#   4. EXPORT: CORRECT PIXEL SHAPE is on from the start, off = as before; MAKE ITS PIXELS SQUARE for a PNG
# Dump: PXS w:h | <dump>.newimg NEWIMGA w:h | <dump>.export EXPDV SHAPE= / SQUARE=, EXPDS
# QA-TIMEOUT: 240
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt VIEWPORT_ZOOM=1 TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# QA-LAUNCH: self
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"; source "$DRAW_ROOT/QA/vector-lib.sh"; source "$DRAW_ROOT/QA/new-image-setup-lib.sh"
info "=== pixel shape ==="
is() { [[ "$1" == $2 ]] && pass "$3: ${1:-none}" || { fail "$3: '$1', wanted '$2'"; screenshot "pixel-shape-fail"; }; }
XD="$VX_DUMP.export"; NI_F="$VX_DUMP.newimg"; rm -f "$XD" "$NI_F"
SYS="$DRAW_ROOT/ASSETS/PRESETS/NEW-IMAGE/SYSTEMS"
magick -size 320x240 xc:white "PNG32:$VX/p.png"; magick -size 640x200 xc:white -fill black -draw 'rectangle 0,0 99,199' "PNG32:$VX/own.png"
wide() { vx_run r "$1" --export "$1.png"; magick "$1.png" -format '%w %h ' info:; magick "$1.png" -format '%[fx:round(mean.r*w)]' info:; } # its size, how much of it is white across
info "--- the command line ---"
is "$(grep -h '^PIXEL_SHAPE=' "$SYS/20-C128-VDC.nip" | tr -d '\r')" "PIXEL_SHAPE=15:32" "the C=128 preset"
BAD=""; for f in "$SYS"/*.nip "$SYS"/../QB/*.nip; do v="$(grep '^PIXEL_SHAPE=' "$f" | tr -d '\r')"; [[ -z "$v" || "$v" =~ ^PIXEL_SHAPE=[1-9][0-9]?:[1-9][0-9]?$ ]] || BAD+=" ${f##*/}"; done; is "$BAD" "" "every preset's reads right (wrong ones)"
vx_run a "$VX/p.png" --export-set SHRINK=1 --export-set SHAPE=1 --export "$VX/a.prg" --export-set FORMAT=C128-PRG; is "$(wide "$VX/a.prg")" "640 200 5[67]?" "4:3 for a C=128, SHAPE=1: as wide as it should be"
vx_run b "$VX/p.png" --export-set SHRINK=1 --export "$VX/b.prg" --export-set FORMAT=C128-PRG; is "$(wide "$VX/b.prg")" "640 200 26?" "without it: less than half as wide"
vx_run c "$VX/own.png" --export-set SHRINK=1 --export-set SHAPE=1 --export "$VX/c.prg" --export-set FORMAT=C128-PRG; vx_run d "$VX/own.png" --export "$VX/d.prg" --export-set FORMAT=C128-PRG
cmp -s "$VX/c.prg" "$VX/d.prg" && pass "the screen's own size: the same file" || fail "a 640 x 200 picture was changed"
info "--- the document ---"
shape() { grep -m1 '^PXS ' "$VX_DUMP" | cut -d' ' -f2 | tr -d '\r'; }
vx_run e --new "C=128 80 COLUMNS" --export "$VX/e.draw"; grep -qa 'PIXEL_SHAPE=15:32' "$VX/e.draw" && pass "the .draw keeps it" || fail "no PIXEL_SHAPE in the .draw: $(vx_said e)"
vx_relaunch "$VX/e.draw"; is "$(shape)" "15:32" "the .draw opened"
vx_relaunch "$DRAW_ROOT/SAMPLES/SYSTEMS/AMSTRAD-CPC/WATERFALL-MODE2.scr"; is "$(shape)" "15:32" "a CPC screen of 640 across: half as wide as the others"
vx_relaunch "$VX/p.png"; is "$(shape)" "1:1" "a PNG: square"
info "--- NEW IMAGE ---"
wv() { local i; for i in {1..20}; do [[ "$(grep -m1 "^$1 " "$2" 2>/dev/null | cut -d' ' -f2 | tr -d '\r')" == "$3" ]] && break; sleep 0.1; done; is "$(grep -m1 "^$1 " "$2" | cut -d' ' -f2 | tr -d '\r')" "$3" "$4"; }
ni_open; wv NEWIMGA "$NI_F" "1:1" "square at first"
ni_type PARW 5; ni_type PARH 6; wv NEWIMGA "$NI_F" "5:6" "typed"; screenshot "pixel-shape-new"
ni_click OK; wait_for 1.0 "the new document"; is "$(shape)" "5:6" "the document has it"
info "--- a system turns TRUE PIXEL SHAPE on, for its picture ---"
BAD=""; for f in "$SYS"/*.nip; do grep -q '^PIXEL_SHAPE=' "$f" || continue; grep -q '^TRUE_PIXEL_SHAPE=1' "$f" || BAD+=" ${f##*/}"; done; is "$BAD" "" "every system with a shape has it (without)"
c128() { # NEW IMAGE, SYSTEMS, the C=128's tile
    local i n k; ni_open; ni_click TAB1; n=$(grep -m1 '^NEWIMGT ' "$NI_F" | tr -d '\r' | sed 's/^[^|]*//' | tr '|' '\n' | sed 1d | grep -n -x -F "C=128 80 COLUMNS" | head -1 | cut -d: -f1)
    for i in {1..12}; do grep -q "^NEWIMGC LT$((n + 1)) " "$NI_F" && break; k=$(grep -m1 '^NEWIMGC LT[0-9]* ' "$NI_F" | awk '{print $2}'); ni_xy "$k"; scroll_down "$NX" "$NY"; wait_for 0.3 "wheel"; ni_read; done
    ni_click "LT$n"; }
tps() { grep -m1 '^PXV ' "$VX_DUMP" | cut -d' ' -f2-4 | tr -d '\r'; }
is "$(tps)" "0 1000 1000" "5:6 typed by hand: as it was, off"
c128; wv NEWIMGA "$NI_F" "15:32" "the C=128 tile"; is "$(no_get TRUE_PIXEL_SHAPE)" "1" "SHOW is ticked"; screenshot "pixel-shape-new-system"
ni_click OK; wait_for 1.0 "the new document"; vx_settle; is "$(tps)" "-1 1000 2133" "the new C=128 picture shows its shape"; screenshot "pixel-shape-new-shown"
c128; ni_click OPT:TRUE_PIXEL_SHAPE; is "$(no_get TRUE_PIXEL_SHAPE)" "0" "SHOW unticked"
ni_click OK; wait_for 1.0 "the new document"; vx_settle; is "$(tps)" "0 1000 1000" "square then"
info "--- EXPORT ---"
v() { grep -m1 "^EXPDV $1=" "$XD" | cut -d= -f2- | tr -d '\r'; }
bx() { local x y w h; read -r _ _ x y w h _ <<< "$(grep -m1 -E "^EXPD[BT] $1 " "$XD")"; [[ -n "$w" && "$w" != 0 ]] || { fail "no $1 on the dialog"; return 1; }; click $((x + w / 2)) $((y + h / 2)); wait_real 0.6 "$1"; }
save() { bx OK; wait_real 1.0 "save dialog"; key ctrl+a; type_text "$1"; key Return Return; wait_real 1.5 "written"; }
vx_relaunch "$VX/e.draw"; park_mouse; key alt+shift+e; wait_real 1.3 "EXPORT"
is "$(v SHAPE)" "-1" "CORRECT PIXEL SHAPE is on from the start"; screenshot "pixel-shape-export"
bx TAB_COMMON; is "$(v SQUARE)" "0" "a plain PNG: as it is"; bx SQUARE; is "$(v SQUARE)" "-1" "MAKE ITS PIXELS SQUARE"; screenshot "pixel-shape-square"
save "$VX/sq.png"; is "$(magick identify -format '%wx%h' "$VX/sq.png" 2>/dev/null)" "640x427" "the PNG has the shape of the screen"
assert_no_crash; vx_done
