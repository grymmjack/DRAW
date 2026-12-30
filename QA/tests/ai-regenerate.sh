#!/bin/bash
# =============================================================================
# ai-regenerate.sh - QA test: AI > Regenerate Layer, with a stand-in generator that
# makes a full red picture, then small blue ones.
#   1. a box is selected: SIZE and POSITION are its own, the tool gets that size
#   2. nothing selected, REGENERATE: SIZE and POSITION of the first run; the tool gets
#      SIZE (not the canvas); the blue picture stands in the middle of the same box and
#      nothing red is left under it
#   3. another SIZE reaches the tool
#   4. the layer moved: REGENERATE goes along
#   5. Ctrl+Z: the picture from before
# QA-OPTIONS: AI_ENABLED=-1 WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# QA-OS: linux macos
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== AI: regenerate ==="
if [[ -z "$QA_CONFIG_DIR" || ! -d "$QA_CONFIG_DIR" ]]; then fail "no scratch config folder (QA_CONFIG_DIR)"; exit 0; fi
PT="$(mktemp -d /tmp/draw-qa-air-XXXXXX)"; trap 'rm -rf "$PT"' EXIT
CF="$QA_CONFIG_DIR/DRAW.ai.cfg"
cat > "$PT/gen" <<EOF
#!/bin/bash
D="$PT"
EOF
cat >> "$PT/gen" <<'EOF'
while (( $# )); do case "$1" in --out) O=$2; shift ;; --name) N=$2; shift ;; --size) Z=$2; shift ;; esac; shift; done
echo "$Z" >> "$D/sizes"
if (( $(wc -l < "$D/sizes") == 1 )); then magick -size "$Z" xc:red "PNG32:$O/$N.png"; else magick -size "$Z" xc:none -gravity center -fill blue -draw "rectangle $(( ${Z%x*} / 4 )),$(( ${Z#*x} / 4 )) $(( ${Z%x*} * 3 / 4 )),$(( ${Z#*x} * 3 / 4 ))" "PNG32:$O/$N.png"; fi
EOF
chmod +x "$PT/gen"
printf '[TOOL]\nNAME=Stand in\nEXE=%s\nDIR=%s\nARGS="{prompt}" --size {sw}x{sh} --out {outdir} --name {outname}\n' "$PT/gen" "$PT" > "$CF"
is() { [[ "$1" == "$2" ]] && pass "$3 ($1)" || fail "$3: [$1], not [$2]"; }
aw() { read -r _ A_ON A_PG A_SEL A_TOOL A_STY A_CNT A_AT A_USE <<< "$(grep -m1 '^AIW ' "$AI")"; A_ERR="$(sed -n 's/^AIWE //p' "$AI")"; A_P="$(sed -n 's/^AIWP //p' "$AI")"; A_CMD="$(sed -n 's/^AIWC //p' "$AI")"; read -r _ A_W A_H A_X A_Y A_SEED <<< "$(grep -m1 '^AIWV' "$AI")"; A_ARG="$(sed -n 's/^AIWA //p' "$AI")"; }
ab() { read -r _ _ X Y W H <<< "$(grep -m1 "^AIWB $1 " "$AI")"; [[ -n "$H" ]]; }
ac() { ab "$1" || { fail "no $1"; return 1; }; click $(( X + W / 2 )) $(( Y + H / 2 )); wait_for 0.3 "$1"; aw; }
at() { ab "$1" || { fail "no $1"; return 1; }; click $(( X + 12 )) $(( Y + H / 2 )); wait_for 0.2 "$1"; key ctrl+a; key BackSpace; [[ -n "$2" ]] && type_text "$2"; wait_for 0.3 "typed"; aw; }
ao() { rm -f "$AI"; park_mouse; key question; wait_for 0.6 "palette"; type_text "$1"; wait_for 0.4 "filter"; key Return; wait_for 0.9 "$1"; aw; is "$A_ON" 1 "$1: the window is open"; }
# until DRAW has the picture (its line in ai.log): a job runs beside DRAW, which counts as settled meanwhile
wait_runs() { local i; for (( i = 0; i < 40; i++ )); do (( $(grep -c RESULT "$QA_CONFIG_DIR/ai.log" 2>/dev/null) >= $1 )) && { wait_for 0.8 "imported"; dk_park; dk_settle; return 0; }; sleep 0.25; done; fail "the generator did not run ($1)"; return 1; }
size() { tail -n1 "$PT/sizes"; }
# how many red / blue pixels the canvas shows, and the blue ones' box
look() { snap_region "$CR_X" "$CR_Y" "$CR_W" "$CR_H" "$1"; RED=$(magick "$SNAP_RESULT" -fill black +opaque '#ff0000' -format '%[fx:round(mean.r*w*h)]' info:); BLUE=$(magick "$SNAP_RESULT" -fill black +opaque '#0000ff' -format '%[fx:round(mean.b*w*h)]' info:); BOX=$(magick "$SNAP_RESULT" -fill black +opaque '#0000ff' -format '%@' info:); }

draw_quit; draw_settle
draw_launch 15; wait_for 1.5 "DRAW with the stand-in"; assert_no_crash
dk_begin; AI="$DK_DUMP.ai"
read -r _ CR_X CR_Y CR_W CR_H <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"
CX=$(( CR_X + CR_W / 2 )); CY=$(( CR_Y + CR_H / 2 ))

info "--- 1. into a box"
canvas_focus m; wait_for 0.3 "marquee"; drag $(( CX - 10 )) $(( CY - 20 )) $(( CX + 70 )) $(( CY + 40 )); wait_for 0.4 "selected"
ao "new ai layer"; W1=$A_W; H1=$A_H; X1=$A_X; Y1=$A_Y
(( X1 > 0 && Y1 > 0 && W1 > 8 && H1 > 8 )) && pass "the box: $W1 x $H1 at $X1,$Y1" || fail "the box: $W1 x $H1 at $X1,$Y1"
ac PROMPT; type_text "a box"; key ctrl+Return; wait_runs 1
is "$(size)" "${W1}x$H1" "the tool gets the box's size"
key ctrl+d; wait_for 0.3 "deselected"; dk_park; look "red"; (( RED > 0 )) && pass "red is there ($RED)" || fail "no red picture"

info "--- 2. again, nothing selected"
ao "regenerate layer"; is "$A_W $A_H $A_X $A_Y" "$W1 $H1 $X1 $Y1" "size and place as before"; screenshot "ai-regenerate"
key ctrl+Return; wait_runs 2
is "$(size)" "${W1}x$H1" "the tool gets SIZE, not the canvas"
look "blue"; BOX2=$BOX; is "$RED" 0 "nothing of the old picture is left"; (( BLUE > 0 )) && pass "the new one is there ($BLUE, $BOX)" || fail "no blue picture"

info "--- 3. another SIZE"
ao "regenerate layer"; at GW 24; at GH 16; ac SHOWCMD; [[ "$A_CMD" == *"--size 24x16"* ]] && pass "SHOW COMMAND has it" || fail "SHOW COMMAND: [$A_CMD]"
key Escape; wait_for 0.4 "closed"; aw; is "$A_ON" 0 "closed"

info "--- 4. moved"
canvas_focus v; wait_for 0.3 "move"; drag "$CX" "$CY" $(( CX - 30 )) $(( CY - 10 )); wait_for 0.5 "moved"; key Return; wait_for 0.4 "placed"; dk_park; dk_settle
look "moved"; [[ "$BOX" != "$BOX2" ]] && pass "moved: $BOX2 -> $BOX" || fail "not moved: $BOX"; BOX3=$BOX
ao "regenerate layer"; [[ "$A_X" -lt "$X1" && "$A_Y" -lt "$Y1" ]] && pass "the place went along: $A_X,$A_Y" || fail "the place is $A_X,$A_Y, it was $X1,$Y1"
key ctrl+Return; wait_runs 3; look "again"; is "$BOX" "$BOX3" "the new picture is where the moved one was"

info "--- 5. undo"
canvas_focus b; dk_park; key ctrl+z; wait_for 0.6 "undo"; key ctrl+z; wait_for 0.6 "undo"; key ctrl+z; wait_for 0.6 "undo"; dk_park; look "undone"; (( RED > 0 )) && pass "Ctrl+Z three times: the red one is back" || fail "no red after undo (blue $BLUE)"
assert_no_crash; assert_window_exists
info "=== AI regenerate done ==="
