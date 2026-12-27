#!/bin/bash
# =============================================================================
# ai-paint-selection.sh — QA test: AI > Paint Out Selection / Paint In Selection
# (AI/AI-PAINT.BM), with a stand-in tool that keeps what DRAW handed it and
# paints the mask's white area red.
#   1. nothing selected: a message, the tool is not run
#   2. paint out: --paint-out with the layer's picture and a mask, both as big as
#      the canvas, the mask white exactly in the selected box; the red patch lands
#      on a new layer; undo takes it away again
#   3. the tool fails: the empty layer goes away
#   4. Ctrl+Alt+K while it runs: stopped, the empty layer goes away
#   5. paint in: the words reach the tool as typed (quotes, $), with the whole picture
#   6. a layer in a slot past the layer count, solid under the selection: its own
#      picture goes along, and the patch comes in
#   7. AI off: the command palette has neither command
# QA-OPTIONS: AI_ENABLED=-1 WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# QA-OS: linux macos
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== AI: paint out / paint in ==="
if [[ -z "$QA_CONFIG_DIR" || ! -d "$QA_CONFIG_DIR" ]]; then fail "no scratch config folder (QA_CONFIG_DIR) for a DRAW.ai.cfg"; exit 0; fi

PT="$(mktemp -d /tmp/draw-qa-paint-XXXXXX)"
trap 'rm -rf "$PT"' EXIT
# (named pixelmon...: DRAW knows that one's arguments without PAINT_OUT= / PAINT_IN= lines)
cat > "$PT/pixelmon-fake" <<EOF
#!/bin/bash
D="$PT"
EOF
cat >> "$PT/pixelmon-fake" <<'EOF'
echo run >> "$D/runs"
printf '%s\n' "$@" > "$D/args"
while (( $# )); do case "$1" in
    --mask) M=$2; shift ;; --paint-out|--paint-in) P=$2; shift ;; --output-to) O=$2; shift ;; --name) N=$2; shift ;;
esac; shift; done
cp "$M" "$D/mask.png"; cp "$P" "$D/pic.png"
[[ -f "$D/slow" ]] && sleep 20
[[ -f "$D/broken" ]] && { echo "broken on purpose"; exit 3; }
magick "$M" -alpha off -colorspace gray "$D/m.png"
magick -size "$(magick identify -format '%wx%h' "$M")" xc:red "$D/m.png" -alpha off -compose CopyOpacity -composite "PNG32:$O/$N.png"
EOF
chmod +x "$PT/pixelmon-fake"
printf '[TOOL]\nNAME=fake\nEXE=%s\nDIR=%s\nARGS="{prompt}" --output-to {outdir} --name {outname}\n' "$PT/pixelmon-fake" "$PT" > "$QA_CONFIG_DIR/DRAW.ai.cfg"

runs() { if [[ -f "$PT/runs" ]]; then wc -l < "$PT/runs"; else echo 0; fi; }
cv() { read -r _ CV_W CV_H _ <<< "$(grep -m1 '^CANVAS ' "$DK_DUMP")"; read -r _ CR_X CR_Y CR_W CR_H <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"; }
layers() { grep -c '^LAYERN ' "$DK_DUMP"; } # (a line per layer)
sel() { # select the box in the middle (Escape on a message can clear a selection too)
    canvas_focus m; wait_for 0.3 "marquee"
    drag $(( CX - 20 )) $(( CY - 20 )) $(( CX + 20 )) $(( CY + 20 )); wait_for 0.4 "selected"; dk_park; dk_settle
}
cmd() { key question; wait_for 0.6 "command palette"; type_text "$1"; wait_for 0.5 "filtered"; key Return; wait_for 0.8 "$1"; }
wait_runs() { local i; for (( i = 0; i < 40; i++ )); do (( $(runs) >= $1 )) && return 0; sleep 0.25; done; return 1; }
wait_layers() { local i; for (( i = 0; i < 40; i++ )); do dk_settle; [[ "$(layers)" == "$1" ]] && return 0; sleep 0.25; done; return 1; }
shot() { snap_region $(( CR_X + CR_W / 4 )) $(( CR_Y + CR_H / 4 )) $(( CR_W / 2 )) $(( CR_H / 2 )) "$1"; }

draw_quit; draw_settle
draw_launch 15; wait_for 1.5 "DRAW with the stand-in tool"; assert_no_crash
dk_begin; cv
L0=$(layers)
[[ -n "$L0" && -n "$CR_W" ]] || { fail "no LAYERN / CANVR in the dump"; exit 0; }
CX=$(( CR_X + CR_W / 2 )); CY=$(( CR_Y + CR_H / 2 ))
canvas_focus b; wait_for 0.3 "brush"
drag $(( CX - 30 )) "$CY" $(( CX + 30 )) "$CY"; wait_for 0.4 "a stroke"

# --- 1. nothing selected
cmd "paint out selection"; screenshot "ai-paint-nothing-selected"
key Return; wait_for 0.5 "message closed"; dk_settle
[[ "$(runs)" == 0 && "$(layers)" == "$L0" ]] && pass "nothing selected: no run, no layer" || fail "nothing selected: $(runs) runs, $(layers) layers"

# --- 2. paint out
sel
shot "before"; BEFORE=$SNAP_RESULT
cmd "paint out selection"
wait_runs 1 && pass "the tool ran" || { fail "the tool was not run: $(tail -5 "$QA_CONFIG_DIR/ai.log" 2>/dev/null)"; exit 0; }
wait_layers $(( L0 + 1 )) && pass "a new layer" || fail "$(layers) layers, want $(( L0 + 1 ))"
wait_for 1.5 "imported"; dk_park; dk_settle; screenshot "ai-paint-out-done"
grep -qx -- "--paint-out" "$PT/args" && grep -qx -- "--patch-only" "$PT/args" && pass "--paint-out ... --patch-only" || fail "arguments: $(tr '\n' ' ' < "$PT/args")"
SZ=$(magick identify -format '%wx%h' "$PT/mask.png"); SP=$(magick identify -format '%wx%h' "$PT/pic.png")
[[ "$SZ" == "${CV_W}x$CV_H" && "$SP" == "$SZ" ]] && pass "picture and mask as big as the canvas ($SZ)" || fail "mask $SZ, picture $SP, canvas ${CV_W}x$CV_H"
BOX=$(magick "$PT/mask.png" -alpha off -format '%@' info:); WHITE=$(magick "$PT/mask.png" -alpha off -format '%[fx:round(mean*w*h)]' info:)
IFS='x+' read -r BW BH _ _ <<< "$BOX"
(( BW > 2 && BH > 2 && BW < CV_W && WHITE == BW * BH )) && pass "the mask is white in the selected box ($BOX)" || fail "mask box $BOX, $WHITE white pixels"
[[ "$(magick "$PT/pic.png" -format '%[fx:maxima.a>0]' info:)" == 1 ]] && pass "the picture has the stroke on it" || fail "the exported picture is empty"
grep -q "_document.png" "$PT/args" && pass "see-through there: the visible picture goes along" || fail "arguments: $(tr '\n' ' ' < "$PT/args")"
shot "after"; AFTER=$SNAP_RESULT
assert_regions_differ "$BEFORE" "$AFTER" "the patch shows on the canvas"
key ctrl+z; wait_for 0.5 "undo"; key ctrl+z; wait_for 0.5 "undo"
wait_layers "$L0" && pass "undo takes the patch and its layer away" || fail "after undo: $(layers) layers, want $L0"

# --- 3. the tool fails
touch "$PT/broken"
sel; cmd "paint out selection"; wait_runs 2 || fail "the tool was not run a second time"
wait_real 1.5 "failed"; screenshot "ai-paint-failed"
key Escape; wait_for 0.6 "message closed"
wait_layers "$L0" && pass "the tool failed: its empty layer is gone" || fail "after a failure: $(layers) layers, want $L0"
rm -f "$PT/broken"

# --- 4. cancel
touch "$PT/slow"
sel; cmd "paint out selection"; wait_runs 3 || fail "the tool was not run a third time"
wait_layers $(( L0 + 1 )) || fail "no layer while it runs"
key ctrl+alt+k; wait_for 0.8 "cancelled"
wait_layers "$L0" && pass "Ctrl+Alt+K: stopped, its empty layer is gone" || fail "after a cancel: $(layers) layers, want $L0"
rm -f "$PT/slow"

# --- 5. paint in
WORDS="a wizard's \"big\" hat for \$5"
sel; cmd "paint in selection"; screenshot "ai-paint-in-words"
type_text "$WORDS"; wait_for 0.4 "typed"; key Return Return
wait_runs 4 || fail "the tool was not run for paint in"
wait_layers $(( L0 + 1 )) || fail "$(layers) layers after paint in"; wait_real 1 "imported"; screenshot "ai-paint-in-done"
[[ "$(head -1 "$PT/args")" == "$WORDS" ]] && pass "the words reach the tool as typed" || fail "the tool got [$(head -1 "$PT/args")]"
grep -qx -- "--paint-in" "$PT/args" && pass "--paint-in" || fail "arguments: $(tr '\n' ' ' < "$PT/args")"
assert_no_crash

# --- 6. a layer whose slot is past the layer count (slots 1 and 4 used): its own picture goes out
key ctrl+z; wait_for 0.5 "undo"; key ctrl+z; wait_for 0.5 "undo"; wait_layers "$L0"
for i in 1 2 3; do key ctrl+shift+n; wait_for 0.5 "new layer"; done; dk_settle
read -r _ G_TOP G_ROW _ <<< "$(grep -m1 '^LPGEO ' "$DK_DUMP")"; dk_p layers
for i in 1 2; do # (the row under the top one, twice: slots 3 and 2)
    click $(( P_X + 45 )) $(( P_Y + G_TOP + G_ROW + G_ROW / 2 )); wait_for 0.4 "row 2"; dk_settle
    key ctrl+shift+Delete; wait_for 0.6 "deleted"; dk_settle
done
click $(( P_X + 45 )) $(( P_Y + G_TOP + G_ROW / 2 )); wait_for 0.4 "the top row"; dk_settle
SLOT=$(awk '$1=="LAYERN" && $3==-1 {print $2}' "$DK_DUMP")
if [[ "$SLOT" == 4 && "$(layers)" == 2 ]]; then
    canvas_focus m; key ctrl+d; wait_for 0.3 "nothing selected"; key shift+r; wait_for 0.3 "filled rectangle"
    drag $(( CX - 40 )) $(( CY - 40 )) $(( CX + 40 )) $(( CY + 40 )); wait_for 0.5 "a filled box"
    sel; cmd "paint out selection"; wait_runs 5 || fail "the tool was not run on slot 4"
    grep -q "_layer.png" "$PT/args" && pass "solid there: the layer itself goes along" || fail "arguments: $(tr '\n' ' ' < "$PT/args")"
    SOLID=$(magick "$PT/pic.png" -alpha extract -format '%[fx:round(mean*w*h)]' info:)
    (( SOLID > 41 * 41 )) && pass "slot 4's own picture, not layer 1's ($SOLID solid pixels)" || fail "not slot 4's picture: $SOLID solid pixels"
    wait_layers 3 && pass "slot 4 of 2 layers: the patch came in" || fail "slot 4: $(layers) layers, want 3"
    wait_real 1 "imported"; screenshot "ai-paint-slot4"
    grep -q "RESULT   : OK" <(tail -15 "$QA_CONFIG_DIR/ai.log") && pass "slot 4: the run ended well" || fail "slot 4: $(tail -3 "$QA_CONFIG_DIR/ai.log")"
else
    fail "setup: want slot 4 current of 2 layers: $(grep '^LAYERN ' "$DK_DUMP" | tr '\n' ';')"
fi
assert_no_crash

# --- 7. AI off
draw_quit; draw_settle
DRAW_TEST_OPTIONS=${DRAW_TEST_OPTIONS/AI_ENABLED=-1/AI_ENABLED=0}
draw_launch 15; wait_for 1.5 "DRAW with AI off"; dk_begin
sel; key question; wait_for 0.6 "command palette"; type_text "paint out selection"; wait_for 0.5 "filtered"
screenshot "ai-paint-ai-off"
key Return; wait_for 1.5 "nothing"; key Escape; wait_for 0.3 "closed"
[[ "$(runs)" == 5 ]] && pass "AI off: the command is not there" || fail "AI off, and the tool still ran"
assert_no_crash
