#!/bin/bash
# =============================================================================
# layer-effects-keys.sh - QA test: a live effect's settings with keys (TOOLS/LAYER-FX "Keys"): they change
#   over the frames. MIX@FRAME= / INPUT@FRAME= in a command, kept in the .draw and in a style; LAYER
#   PROPERTIES: a diamond beside MIX and each number, checkbox and list, a slider moved on another frame is
#   a key there; the X-sheet: a lane a setting, + LANE > the effect > a setting; undo and redo
# Dump: LFXE n kind on mix blend name |error|; LPPK NAME state x y (0 one value, 1 animated, 2 a key here);
#   LPPV NAME=value; ANIMXSLN slot lane y lo hi mod rel:value:ease ...
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt LAYER_PROPS_PANEL=TRUE ONION_SKIN=0 LIGHTBOX=0 XSHEET=0 XSHEET_NAME_WIDTH=0 XSHEET_SIZE=50 XSHEET_ROWS=TEXT
# QA-LAUNCH: self
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
info "=== live effects: keys ==="
is() { [[ "$1" == $2 ]] && pass "$3: ${1:-none}" || { fail "$3: '$1', wanted '$2'"; screenshot "fxk-fail"; }; }
ln() { grep -m1 "^$1 " "$VX_DUMP"; }
dia() { read -r _ _ KST KX KY <<< "$(ln "LPPK $1")"; }
st() { dia "$1"; echo "$KST"; }
val() { sed -n "s/^LPPV $1=//p" "$VX_DUMP" | head -1; }
frame() { read -r _ _ _ A_CUR _ <<< "$(ln ANIM)"; echo "$A_CUR"; }
kk() { park_mouse; key "$1"; wait_for 0.6 "$1"; vx_settle; }
lanes() { grep "^ANIMXSLN " "$VX_DUMP" | cut -d' ' -f3,8- | tr '\n' '|'; }
python3 - "$VX/in.png" <<'P'
import sys, zlib, struct
w, h = 160, 30; raw = b"".join(b"\0" + bytes((200, 100, 50, 255)) * w for y in range(h))
c = lambda t, d: struct.pack(">I", len(d)) + t + d + struct.pack(">I", zlib.crc32(t + d))
open(sys.argv[1], "wb").write(b"\x89PNG\r\n\x1a\n" + c(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 6, 0, 0, 0)) + c(b"IDAT", zlib.compress(raw)) + c(b"IEND", b""))
P
vx_run f "$VX/in.png" --export "$VX/flat.draw"
python3 "$DRAW_ROOT/QA/fixtures/png-chunk.py" put "$VX/flat.draw" "$VX/pic.draw" drAn "$(python3 -c "import struct;print(struct.pack('<10h',1,40,30,0,0,4,1,12,0,0).hex())")" && pass "a picture of 4 frames, 40 x 30" || fail "no pic.draw"
AT="20,15 60,15 100,15 140,15"
info "--- in a command ---"
vx_run k "$VX/pic.draw" --effect INVERT --effect-set MIX@1=0 --effect-set MIX@4=100 --export "$VX/k.png" --export "$VX/k.draw" &
vx_run h "$VX/pic.draw" --effect "HUE SATURATION" --effect-set SATURATION@1=100 --effect-set SATURATION@3=0 --export "$VX/h.png" & vx_run n "$VX/in.png" --effect INVERT --effect-set MIX@1=0 --export "$VX/n.png" &
vx_run b "$VX/pic.draw" --effect INVERT --effect-set BLEND=MULTIPLY --effect-set MIX=0 --effect-set MIX@1=0 --effect-set MIX@2=100 --export "$VX/b.png" & wait
P=($(vx_px "$VX/k.png" $AT)); is "${P[0]} ${P[3]}" "C86432FF 379BCDFF" "MIX 0 on frame 1, 100 on frame 4"
[[ "${P[1]}" =~ ^9[789] && "${P[2]}" =~ ^6[678] ]] && pass "frames 2 and 3 are between: ${P[1]} ${P[2]}" || fail "between: ${P[1]} ${P[2]}"
P=($(vx_px "$VX/h.png" $AT)); [[ "${P[0]}" == C86432FF && "${P[0]}" != "${P[1]}" && "${P[1]}" != "${P[2]}" && "${P[2]}" == "${P[3]}" && "${P[2]:0:2}" == "${P[2]:2:2}" ]] && pass "an effect's own setting: ${P[*]}" || fail "SATURATION: ${P[*]} $(vx_said h)"
is "$(vx_px "$VX/n.png" 20,15)" "379BCDFF" "no frames: its one value (keys wait for frames)"
P=($(vx_px "$VX/b.png" $AT)); [[ "${P[0]}" == C86432FF && "${P[1]}" == 2B3C28FF && "${P[3]}" == "${P[1]}" ]] && pass "with a blend mode: ${P[*]}" || fail "MULTIPLY with keys: ${P[*]}"
vx_run o "$VX/k.draw" --export "$VX/o.png"; is "$(vx_px "$VX/o.png" $AT)" "$(vx_px "$VX/k.png" $AT)" "saved and opened again: the same frames"
K="$(grep -a -o -m1 '~KEYS=[A-Za-z0-9+/=]*' "$VX/k.draw" | head -1)"; D="$VX/home/y/.local/share/DRAW/EFFECTS/STYLES"; mkdir -p "$D"; printf '# A DRAW style\n[INVERT]\n@ON=1\n@MIX=100\n@BLEND=NORMAL\n%s\n' "$K" > "$D/KEYED.lfx"
vx_run y "$VX/pic.draw" --effect KEYED --export "$VX/y.png"; [[ -n "$K" ]] && is "$(vx_px "$VX/y.png" $AT)" "$(vx_px "$VX/k.png" $AT)" "a style with keys: the same frames"
info "--- LAYER PROPERTIES ---"
vx_relaunch "$VX/pic.draw --effect INVERT"
is "$(st MIX_1)" 0 "MIX has a diamond: one value"; H0="$(ln HIST | cut -d' ' -f2)"; screenshot "fxk-start"
kk KP_1; dia MIX_1; click "$KX" "$KY"; wait_for 0.6 "the diamond"; vx_settle; is "$(st MIX_1)" 2 "a key on frame 1"
is "$(ln HIST | cut -d' ' -f2)" $((H0 + 1)) "one undo step"
kk KP_9; is "$(frame) $(st MIX_1) $(val MIX_1)" "4 1 100" "frame 4: animated, no key"
read -r _ _ BX BY BW BH <<< "$(ln 'LPPB MIX_1')"; drag $((BX + BW - 3)) $((BY + BH / 2)) $((BX - 20)) $((BY + BH / 2)); wait_for 0.6 "MIX to 0"; vx_settle
is "$(st MIX_1) $(val MIX_1)" "2 0" "the slider on frame 4 is a key there"; is "$(ln HIST | cut -d' ' -f2)" $((H0 + 2)) "one undo step"; screenshot "fxk-frame4"
kk KP_1; is "$(val MIX_1)" 100 "frame 1 has its own"; kk ctrl+z; kk KP_9; is "$(st MIX_1) $(val MIX_1)" "1 100" "undo"; kk ctrl+y; is "$(st MIX_1) $(val MIX_1)" "2 0" "redo"
info "--- the X-sheet ---"
kk KP_8; read -r _ SL _ XX XY _ <<< "$(ln ANIMXSLO)"; XLH="$(ln ANIMXS | cut -d' ' -f18)"
[[ -n "$XX" ]] && { click $((XX + 4)) $((XY + XLH / 2)); wait_for 0.6 "its lanes"; vx_settle; }
is "$(lanes)" "* 0:100:0 3:0:0|" "a lane for MIX with its two keys"; screenshot "fxk-xsheet"
read -r _ _ AY _ <<< "$(ln ANIMXSLA)"; FX=($(ln ANIMXSF)); F2=$((FX[5] + FX[6] / 2)); LY="$(ln ANIMXSLN | cut -d' ' -f4)"
double_click $F2 $((LY + XLH / 2)) 2>/dev/null; wait_for 0.8 "a double-click"; vx_settle
L="$(lanes)"; [[ "$L" == *"0:100:0 1:6"*" 3:0:0|" ]] && pass "a double-click on frame 2: a key, the curve as it was: $L" || fail "key on frame 2: $L"
kk ctrl+z; is "$(lanes)" "* 0:100:0 3:0:0|" "undo"
right_click $F2 $((LY + XLH / 2)); wait_for 0.6 "its menu"; vx_settle; screenshot "fxk-lane-menu"
M=($(ln ANIMXLM)); V=""; for ((i = 4; i + 1 < ${#M[@]}; i += 2)); do [[ "${M[i]}" == 31030 ]] && V="${M[i+1]}"; done
click $((M[1] + M[3] / 2)) $((V + 4)); wait_for 0.6 "REMOVE LANE"; vx_settle; is "$(lanes)" "" "REMOVE LANE"; kk ctrl+z; is "$(lanes)" "* 0:100:0 3:0:0|" "undo"
kk ctrl+s; wait_for 1 "saved"; vx_run r "$VX/pic.draw" --export "$VX/r.png"; P=($(vx_px "$VX/r.png" $AT)); is "${P[0]} ${P[3]}" "379BCDFF C86432FF" "saved: frame 1 with it, frame 4 without"
info "--- + LANE ---"
vx_relaunch "$VX/pic.draw --effect POSTERIZE"; kk KP_8; kk KP_1; read -r _ SL _ XX XY _ <<< "$(ln ANIMXSLO)"
grep -q ^ANIMXSLA "$VX_DUMP" || { click $((XX + 4)) $((XY + XLH / 2)); wait_for 0.6 "its lanes"; vx_settle; }
read -r _ _ AY _ <<< "$(ln ANIMXSLA)"; click $F2 $((AY + XLH / 2)); wait_for 0.6 "+ LANE"; vx_settle; screenshot "fxk-add-menu"
M=($(ln ANIMXLM)); Y=0; for ((i = 4; i + 1 < ${#M[@]}; i += 2)); do (( M[i] > 31100 && M[i] < 31200 && M[i+1] > Y )) && Y=${M[i+1]}; done
hover $((M[1] + M[3] / 2)) $((Y + 21)); wait_for 0.4 "the row under the layer's own lanes: the effect"; key Right; wait_for 0.4 "its settings"; key Down; wait_for 0.3 "LEVELS"; screenshot "fxk-add-sub"; key Return; wait_for 0.6 "picked"; vx_settle
[[ "$(st I_LEVELS)" == 2 && "$(lanes)" == *"|"*" 1:4:0|"* ]] && pass "+ LANE > POSTERIZE > LEVELS: a key on frame 2 at its value: $(lanes)" || { fail "+ LANE: diamond $(st I_LEVELS) lanes $(lanes)"; screenshot "fxk-fail"; }
assert_no_crash
vx_done
