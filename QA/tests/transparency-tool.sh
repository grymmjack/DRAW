#!/bin/bash
# =============================================================================
# transparency-tool.sh - QA test: the Transparency tool (TOOLS/VECTOR-GRAD, TOOLS/FADE)
#   1. a vector layer: Alt+T, a drag over an object fades it solid to clear, one undo step; a
#      stop added, its opacity by the wheel and by asking, removed; radial; a group fades as one
#      and keeps it in the .draw; REMOVE; an SVG for others has a mask
#   2. a picture layer: the pixels fade, the handles stay live (dragged: from the whole picture
#      again), what is painted since fades too, moved along with the layer; saved and opened;
#      a copy has its own; REMOVE brings the picture back, APPLY leaves the pixels; Esc; undo
# QA-TIMEOUT: 300
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE VECTOR_SNAP=TRUE SELECTION_BAR=TRUE DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
vn_helpers
info "=== the Transparency tool ==="
cat > "$VX/a.svg" <<'S'
<svg xmlns="http://www.w3.org/2000/svg" width="320" height="200">
<rect x="40" y="30" width="100" height="60" fill="#ff0000"/>
<g><rect x="180" y="30" width="100" height="60" fill="#0000ff"/><rect x="180" y="110" width="100" height="60" fill="#00ff00"/></g>
</svg>
S
v() { grep -m1 '^VGR ' "$VX_DUMP" | cut -d' ' -f2,4,6; }         # what kind n
hc() { grep -m1 "^VGRH $1 " "$VX_DUMP" | awk '{printf "%d,%d\n", $5 + .5, $6 + .5}'; }
wn() { if awk -v a="$1" -v b="$2" 'BEGIN{n = split(a, p, /[ ,]/); m = split(b, q, /[ ,]/); if (n != m) exit 1; for (i = 1; i <= n; i++) if (p[i] - q[i] > 1.01 || q[i] - p[i] > 1.01) exit 1}'; then pass "$3: $1"; else w "$1" "$2" "$3"; fi; }
hp() { read -r _ _ PX PY _ <<< "$(grep -m1 "^$1 $2 " "$VX_DUMP")"; }
al() { vx_px "$1" $2 | cut -c7-8; }   # the alpha of a pixel
save() { # NAME: the document as it is now -> $VX/NAME.png by a run of its own
    rm -f "$VX/$1.draw"; cp "$DOC" "$VX/$1.draw" 2>/dev/null; vx_run $1 "$VX/$1.draw" --export "$VX/$1.png"; }
gray() { python3 - "$1" <<'P'
import sys; h = sys.argv[1]; print(int(h[6:8], 16) if h else -1)
P
}

# 1
DOC="$VX/doc.draw"; vx_run mk --new vga --vector-svg "$VX/a.svg" --export "$DOC"; w "$(vx_rc mk)" "0" "a document"
vx_relaunch "$DOC"; key alt+t; vx_settle
w "$(v)" "2 0" "Alt+T: the Transparency tool, no gradient yet"
m 50 60 130 60; w "$(v)" "2 1 2" "a drag over the object: linear, two stops"; wn "$(hc 1) $(hc 2)" "50,60 130,60" "along the drag"
undo; w "$(v)" "2 0" "Ctrl+Z"; k ctrl+y; c 60 40; w "$(v)" "2 1 2" "Ctrl+Y"
vn_at 70 60; double_click $AX $AY; wait_for 0.8 "add"; vx_settle; w "$(v)" "2 1 3" "a double-click on the line: a stop"
hp VGRS 1; B=$(grep -m1 '^VGR ' "$VX_DUMP" | cut -d' ' -f7-); scroll_up $PX $PY 1; wait_for 0.5 "wheel"; vx_settle
A=$(grep -m1 '^VGR ' "$VX_DUMP" | cut -d' ' -f7-); [[ "$A" != "$B" ]] && pass "the wheel over it: $A" || fail "the wheel changed nothing ($A)"
hp VGRS 1; right_click $PX $PY; wait_real 0.8 "its box"; key ctrl+a; type_text "100"; key Return; wait_for 0.6 "set"; vx_settle
w "$(grep -m1 '^VGR ' "$VX_DUMP" | cut -d' ' -f7- | tr ';' '\n' | sed -n 2p | cut -d: -f2)" "FFFFFF" "a right-click asks its opacity"
screenshot "transparency-vector"
k Delete; w "$(v) $(vx_objs)" "2 1 2 4" "Del: the stop, not the object"
vx_cmd "Gradient Tool: Radial"; vx_settle; w "$(v)" "2 2 2" "radial"; vx_cmd "Gradient Tool: Linear"; vx_settle
c 230 60; m 200 150 200 40; w "$(v)" "2 1 2" "over the group"
key ctrl+s; wait_real 1.5 "saved"; vx_settle; vx_run a "$DOC" --export "$VX/a.png"
w "$(al "$VX/a.png" 45,60)" "FF" "solid where it began"
X=$(gray "$(vx_px "$VX/a.png" 90,60)"); (( X > 110 && X < 145 )) && pass "half way half clear: $X" || fail "half way: $X"
X=$(gray "$(vx_px "$VX/a.png" 230,168)"); Y=$(gray "$(vx_px "$VX/a.png" 230,32)"); (( X > 240 && Y < 15 )) && pass "the group fades across both ($X, $Y)" || fail "the group: $X, $Y"
vx_run s "$DOC" --export "$VX/o.svg"; w "$(grep -c '<mask ' "$VX/o.svg") $(grep -o 'mask="url' "$VX/o.svg" | wc -l)" "2 2" "an SVG for others: two masks"
if command -v rsvg-convert >/dev/null; then rsvg-convert "$VX/o.svg" -o "$VX/o.png" 2>/dev/null; X=$(gray "$(vx_px "$VX/o.png" 90,60)"); (( X > 110 && X < 145 )) && pass "and another program shows it ($X)" || fail "another program: $X"; fi
vx_cmd "Remove Transparency Gradient"; vx_settle; w "$(v)" "2 0" "REMOVE"

# 2
magick -size 64x48 xc:none -fill '#2040C0' -draw 'rectangle 10,8 49,39' "$VX/p.png" 2>/dev/null
vx_run mp "$VX/p.png" --export "$DOC"; vx_relaunch "$DOC"
f() { grep -m1 '^FADE ' "$VX_DUMP" | cut -d' ' -f2; }
snap() { key ctrl+s; wait_real 1.5 "saved"; vx_run "$1" "$DOC" --export "$VX/$1.png"; }
key alt+t; vx_settle; w "$(f)" "0" "a picture layer: no fade yet"
m 10 24 50 24; w "$(v) $(f)" "2 1 2 1" "a drag fades it"; screenshot "transparency-pixels"
snap b; X=$(gray "$(vx_px "$VX/b.png" 30,24)"); (( X > 105 && X < 150 )) && pass "half clear in the middle: $X" || fail "in the middle: $X"
w "$(vx_px "$VX/b.png" 11,24 | cut -c1-6) $(al "$VX/b.png" 5,5)" "2040C0 00" "its colour stays, nothing outside"
m 50 24 50 8; m 10 24 10 39; w "$(f)" "1" "both handles dragged"
snap c; X=$(gray "$(vx_px "$VX/c.png" 48,37)"); Y=$(gray "$(vx_px "$VX/c.png" 12,37)"); (( X > 80 && X < 115 && Y > 230 )) && pass "live: worked out from the whole picture again ($X, $Y)" || fail "live: $X, $Y"
undo; undo; undo; snap d; w "$(vx_px "$VX/d.png" 48,24) $(f)" "2040C0FF 0" "undone: the picture as it was"
k ctrl+y; w "$(f)" "1" "redone"
k d; key alt+t; vx_settle; vx_relaunch "$DOC"; key alt+t; vx_settle; m 10 24 50 24; key ctrl+s; wait_real 1.5 "saved"; vx_relaunch "$DOC"; key alt+t; vx_settle
w "$(v) $(f)" "2 1 2 1" "saved and opened: the handles are there"; wn "$(hc 1) $(hc 2)" "10,24 50,24" "in their places"
snap h; k v; k Right; k Right; k Down; key alt+t; vx_settle; w "$(f)" "1" "the layer moved: still there"; snap i; w "$(vx_px "$VX/i.png" 32,25)" "$(vx_px "$VX/h.png" 30,24)" "its soft pixels as they were (Alt let go of it)"
[[ "$(hc 1)" != "10,24" ]] && pass "and the handles went along: $(hc 1)" || fail "the handles stayed at $(hc 1)"
undo; undo; undo; wn "$(hc 1)" "10,24" "back with undo"
vn_at 50 24; hp VGRH 2; mouse_down $PX $PY; sleep 0.1; vn_at 20 40; hover $AX $AY; sleep 0.2; key Escape; sleep 0.2; mouse_up; wait_for 0.6 "Esc"; vx_settle; wn "$(hc 2)" "50,24" "Esc in a drag: as it was"
vx_cmd "Remove Transparency Gradient"; vx_settle; snap e; w "$(vx_px "$VX/e.png" 48,24) $(f)" "2040C0FF 0" "REMOVE: the picture again"
undo; w "$(f)" "1" "Ctrl+Z"; vx_cmd "Apply Transparency Gradient"; vx_settle; snap g; X=$(gray "$(vx_px "$VX/g.png" 30,24)"); (( X > 105 && X < 150 )) && [[ "$(f)" == 0 ]] && pass "APPLY: the pixels stay, the handles go ($X)" || fail "APPLY: $X, $(f)"
undo; vx_cmd "Duplicate Layer"; vx_settle; key alt+t; vx_settle; w "$(f)" "1" "a copy has the fade too"
assert_no_crash
vx_done
