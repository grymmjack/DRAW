#!/bin/bash
# =============================================================================
# open-after-turn.sh - QA test: a picture opened after a layer was turned, moved or scaled is a new one
#
# A layer that is turned keeps what is off the canvas in margins round it. A plain PNG opened after
# that took the margins over with a picture that has none (2026-12-29): with frames in the PNG DRAW
# ended ("Memory region out of range"), without them paint landed beside the pointer. All the openers
# clear the layers with LAYERS_clear_all now.
#   1 turned, then a plain PNG: a stroke is where the pointer was, the rest is the picture's
#   2 widened, then a PNG sprite sheet with frames (its .json beside it): DRAW lives
# QA-LAUNCH: self
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE SNAP_ALL=FALSE ANTIALIAS=FALSE DEFAULT_BRUSH_SHAPE=1
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"; source "$DRAW_ROOT/QA/vector-lib.sh"; source "$DRAW_ROOT/QA/box-lib.sh"; source "$DRAW_ROOT/QA/file-window-lib.sh"
info "=== Opened after a turned layer ==="
is() { [[ "$1" == $2 ]] && pass "$3: ${1:-none}" || { fail "$3: '$1', wanted '$2'"; screenshot "open-after-fail"; }; }
OA="$VX/files"; mkdir -p "$OA/one" "$OA/sheet" "$OA/out"
magick -size 64x48 xc:'#0000AA' "PNG32:$OA/start.png"
magick -size 64x48 xc:'#AA0000' "PNG32:$OA/one/one.png"
magick -size 64x32 xc:'#00AA00' "PNG32:$OA/sheet/sheet.png"
python3 - "$OA/sheet/sheet.json" <<'PY'
import json, sys
json.dump({"frames": [{"filename": f"s {i}", "frame": {"x": i * 32, "y": 0, "w": 32, "h": 32}, "duration": 100} for i in range(2)],
           "meta": {"image": "sheet.png", "size": {"w": 64, "h": 32}}}, open(sys.argv[1], "w"))
PY
pick() { # FOLDER FILE: File > Open, what was drawn is not kept
    local i; park_mouse; key ctrl+o
    for i in $(seq 1 20); do fw_read; [[ "$FW_ON" == 1 ]] && break; bx_read; [[ "$BX_ON" == 1 ]] && { key d; bx_gone; break; }; sleep 0.1; done
    fw_open "OPEN"; fw_go "$OA/$1"; fw_file "$2"; key Return; fw_gone; wait_for 1.0 "opened"; vx_settle; }
canvas() { grep -m1 '^CANVAS ' "$VX_DUMP" | cut -d' ' -f2,3; }

info "--- 1: turned, then a plain picture ---"
vx_relaunch "$OA/start.png"
park_mouse; key greater greater; wait_for 0.8 "turned twice"; vx_settle
pick one one.png; is "$(canvas)" "64 48" "the picture is open"
key b; wait_for 0.3 "brush"; click $(vx_xy 3 40); wait_for 0.5 "a dot"; vx_settle
park_mouse; key ctrl+shift+s; fw_open "SAVE AS"; fw_go "$OA/out"; fw_type ".PNG"; fw_click NAME; key ctrl+a; type_text "out.png"; fw_click OK; fw_gone; wait_for 0.5 "asked"
bx_read; [[ "$BX_ON" == 1 ]] && { key Escape; bx_gone; } # (KEEP THIS DOCUMENT'S CANVAS RECORDING?)
wait_for 1.0 "saved"
if [[ -f "$OA/out/out.png" ]]; then
    IFS=' ' read -r A B C <<< "$(vx_px "$OA/out/out.png" 3,40 60,4 32,24)"
    [[ "$A" != AA0000FF && "$A" == *FF ]] && pass "the dot is where the pointer was: $A" || fail "at the pointer: $A"
    is "$B $C" "AA0000FF AA0000FF" "the rest is the picture's"
else fail "no out.png"; screenshot "open-after-none"; fi

info "--- 2: widened, then a sheet with frames ---"
vx_relaunch "$OA/start.png"
park_mouse; key ctrl+Home; wait_for 0.8 "twice as wide"; vx_settle
pick sheet sheet.png; assert_no_crash; is "$(canvas)" "64 32" "the sheet is open"
is "$(grep -m1 '^ANIM ' "$VX_DUMP" | cut -d' ' -f2)" "-1" "with its frames"
CELLS="$(grep -m1 '^ANIMC ' "$VX_DUMP")"; read -r _ C1 C2 _ <<< "$CELLS"
[[ -n "$C1" && "$C1" != 0 && "$C1" == "$C2" ]] && pass "both frames have their pixels: $C1" || fail "the frames: '$CELLS'"
assert_no_crash
vx_done
