#!/bin/bash
# =============================================================================
# vector-animation-xsheet.sh - QA test: vector layers with frames (TOOLS/VECTOR-ANIM), the
# X-sheet, the lightbox and the Animation panel
#   1. the Animation panel's FRAME W + (RESIZE): the objects go to their frames' new cells
#   2. the X-sheet: a vector drawing dragged to another frame moves its objects, Ctrl copies
#   3. KEY ROTATION / OPACITY / SCALE: lanes there, drawn at that turn, size and opacity
#   4. in the lightbox an object nudged out over the frame's edge stays in that frame; on the
#      open sheet it goes to the frame it lands in
# Fixture: a 160x80 sheet of 40x40 frames (4 + 4 cells), 4 frames.
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE DOCK_DUMP=QA/.dock-dump.txt ONION_SKIN=0 LIGHTBOX=0 XSHEET=0 XSHEET_NAME_WIDTH=0 XSHEET_SIZE=50 XSHEET_ROWS=TEXT VECTOR_AA=FALSE
# QA-LAUNCH: self
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
vn_helpers
AP_DUMP="$VX_DUMP"
ap_settle() { { hover 300 250; wait_for 0.2 "render"; hover 305 252; wait_for 0.3 "render"; } >&2; }
ap_line() { grep -m1 "^$1 " "$AP_DUMP" 2>/dev/null; }
ap_anim() { ap_settle; read -r _ A_ON A_COUNT A_CUR A_FW A_FH A_GUT A_MAR _ _ A_FPS A_LOOP _ <<< "$(ap_line ANIM)"; }
ap_panel() { ap_settle; read -r _ P_VIS P_DOCK P_X P_Y P_W P_H P_SC P_HOLD P_MODE P_PEND <<< "$(ap_line ANIMP)"
             read -r _ L_NAV L_R1 L_R2 L_R3 L_R4 L_R5 L_R6 L_LOOP L_RH L_MX L_PX L_CW L_PAD L_PW L_OPS L_MODE _ <<< "$(ap_line ANIMPL)"; }
ap_vx() { echo $(( P_X + $1 * P_SC / 100 )); }   # native -> viewport
ap_vy() { echo $(( P_Y + $1 * P_SC / 100 )); }
ap_row() { local v="L_R$1"; echo "${!v}"; }
ap_step() { # ROW minus|plus [shift|hold] - click a stepper
    ap_panel
    local nx; [[ "$2" == minus ]] && nx=$L_MX || nx=$L_PX
    local x y; x=$(ap_vx $(( nx + L_CW / 2 ))); y=$(ap_vy $(( $(ap_row "$1") + L_RH / 2 )))
    case "${3:-}" in
        shift) driver_input_key_hold down shift; sleep 0.15; click "$x" "$y"; driver_input_key_hold up shift ;;
        hold)  mouse_down "$x" "$y"; sleep 1.2; mouse_up ;;
        *)     click "$x" "$y" ;;
    esac
    wait_for 0.3 "stepper row $1 $2 ${3:-}"
}
ap_mode() { # K - click RE-SLICE (0) / RESIZE (1)
    ap_panel
    local span=$(( L_PW - 2 * L_PAD )); local cw=$(( (span - 2) / 2 ))
    click "$(ap_vx $(( L_PAD + $1 * (cw + 2) + cw / 2 )))" "$(ap_vy $(( L_MODE + L_RH / 2 )))"
    wait_for 0.4 "mode chip $1"
}
info "=== vector layers: frames on the X-sheet, in the lightbox ==="
cat > "$VX/a.svg" <<'S'
<svg xmlns="http://www.w3.org/2000/svg" width="160" height="80">
<rect id="r1" x="10" y="10" width="20" height="10" fill="#ff0000"/>
<rect id="r2" x="50" y="10" width="10" height="10" fill="#00ff00"/>
</svg>
S
frs() { grep '^VANMO ' "$VX_DUMP" | awk '{printf "%s%s", (n++ ? " " : ""), $3}'; }
keys() { grep -m1 "^VANMK [0-9]*:$1 " "$VX_DUMP" | cut -d' ' -f3-; }
now() { grep '^VANMO ' "$VX_DUMP" | sed -n "$1p" | cut -d' ' -f5-; }
go() { local n; vx_cmd "first frame"; for (( n = 1; n < $1; n++ )); do vx_cmd "next frame"; done; vx_settle; }
vline() { grep -m1 "^$1 " "$VX_DUMP"; }
span() { vline ANIMXSF | awk -v f="$1" '{for (i = 2; i + 2 <= NF; i += 3) if ($i == f) print $(i + 1) + 4}'; } # frame -> x in its cell
vrow() { local s; s=$(vx_vec | cut -d' ' -f1); awk -v s="$s" '$1 == "ANIMXSR" && $3 == s {print $4 + 4; exit}' "$VX_DUMP"; }

lbn() { local v; v=$(vline ANIMLB | cut -d' ' -f2); echo $(( v != 0 )); }
lb() { [[ "$(lbn)" == "$1" ]] || k KP_0; w "$(lbn)" "$1" "the lightbox (1) / the open sheet (0)"; }
hist() { info "$(grep -m1 "^HIST " "$VX_DUMP") ${1:-}"; }
xdrag() { local x y x2; x=$(span $1); y=$(vrow); x2=$(span $2); mouse_down $x $y; hover $(( (x + x2) / 2 )) $y; sleep 0.15; hover $x2 $y; sleep 0.3
    if [[ -n "${3:-}" ]]; then with_mods "$3" mouse_up; else mouse_up; fi; wait_for 0.6 "drop"; vx_settle; }

vx_run mk --new vga --new-set WIDTH=160 --new-set HEIGHT=80 --vector-svg "$VX/a.svg" --export "$VX/a0.draw"
[[ -s "$VX/a0.draw" ]] || { fail "no fixture: $(vx_said mk)"; vx_done; return 0 2>/dev/null || exit 0; }
python3 "$DRAW_ROOT/QA/fixtures/png-chunk.py" put "$VX/a0.draw" "$VX/a.draw" drAn "$(python3 -c "import struct;print(struct.pack('<10h',1,40,40,0,0,4,1,12,0,0).hex())")"
vx_relaunch "$VX/a.draw"
key v; wait_for 0.5 "the Move tool"; vx_settle
w "$(frs)" "1 2" "two frames with an object"

vx_cmd "animation panel"; ap_step 1 plus; ap_mode 1; ap_anim
w "$A_FW/$(now 2)" "41/51 10 61 20" "FRAME W 41, RESIZE: frame 2's object starts one pixel further"
undo; ap_anim; w "$A_FW/$(now 2)" "40/50 10 60 20" "Ctrl+Z"
vx_cmd "animation panel"; vx_settle

hist before; go 1; c 20 15; hist picked; vx_cmd "key rotation"; vx_settle; hist key
w "$(keys R)" "1=0" "KEY ROTATION"
go 1; P1="$(now 1)"; k KP_8; vx_settle # (the X-sheet)
w "$(now 1)" "$P1" "numpad 8 opens the X-sheet and nudges nothing (with Num Lock off it is Up too)"
LN=($(vline ANIMXSLN)); [[ ${#LN[@]} -ge 8 ]] && pass "the X-sheet has its lane: ${LN[*]:1}" || { fail "no lane row on the X-sheet"; screenshot "vector-animation-xsheet-fail"; }
Y=$(vline ANIMXSLA | cut -d' ' -f3); X=$(( $(vline ANIMXSF | cut -d' ' -f3) - 60 ))
right_click $X $(( Y + 5 )); wait_for 0.5 "the + LANE menu"; vx_settle
IT=($(vline ANIMXLM)); w "$(( (${#IT[@]} - 4) / 2 ))" "6" "+ LANE lists the object's six"; key Escape; wait_for 0.3 "closed"; vx_settle
R1="$(frs)"; hist menu; xdrag 2 4; hist moved; w "$(frs)" "1 4" "frame 2's drawing dragged to frame 4 (was $R1)"
undo; w "$(frs)" "1 2" "Ctrl+Z"
hist undone; xdrag 2 3 ctrl; hist copied; w "$(frs)" "1 2 3" "with Ctrl: a copy"
screenshot "vector-animation-xsheet"
hist; undo; w "$(frs)" "1 2" "Ctrl+Z: no copy"; hist; k KP_8; lb 0
undo; w "$(keys R)" "" "the key undone"; hist

go 1; c 20 15; vx_cmd "key all"; vx_settle; w "$(grep -c '^VANMK ' "$VX_DUMP")" "6" "KEY ALL: six lanes"
undo; w "$(grep -c '^VANMK ' "$VX_DUMP")" "0" "one undo"
c 20 15; lb 1
for (( i = 0; i < 24; i++ )); do key Left; sleep 0.12; done; wait_for 0.5 "nudged"; vx_settle
w "$(frs)/$(now 1)" "1 2/-14 10 6 20" "in the lightbox: nudged out over the edge, still frame 1's"
lb 0; c 55 15; for (( i = 0; i < 24; i++ )); do key Right; sleep 0.12; done; wait_for 0.5 "nudged"; vx_settle
w "$(frs)" "1 2" "nudged inside the cell: frame 2"
for (( i = 0; i < 6; i++ )); do key Right; sleep 0.12; done; wait_for 0.5 "nudged"; vx_settle
w "$(frs)" "1 3" "on the open sheet: over the edge it is frame 3's"
vx_done
info "=== vector layers: frames on the X-sheet: done ==="
