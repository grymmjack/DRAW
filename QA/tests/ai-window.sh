#!/bin/bash
# =============================================================================
# ai-window.sh - QA test: the AI window (AI/AI-DIALOG, AIW_), with a stand-in generator.
#   GENERATE: waits for a prompt, Enter is a new line and Ctrl+Enter generates, SAVED fills the
#   prompt, KEEP THIS ONE, a sum in SIZE, IMAGE, the position grid and a typed place, SHOW COMMAND
#   = what runs, SURPRISE ME; TOOLS / STYLES / PROMPTS: add, edit, remove, a macro word where one
#   was typing, a nameless one holds OK; CANCEL takes all back, OK keeps it in DRAW.ai.cfg.
# QA-OPTIONS: AI_ENABLED=-1 WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# QA-OS: linux macos
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== AI window ==="
if [[ -z "$QA_CONFIG_DIR" || ! -d "$QA_CONFIG_DIR" ]]; then fail "no scratch config folder (QA_CONFIG_DIR)"; exit 0; fi
PT="$(mktemp -d /tmp/draw-qa-aiw-XXXXXX)"; trap 'rm -rf "$PT"' EXIT
CF="$QA_CONFIG_DIR/DRAW.ai.cfg"
cat > "$PT/gen" <<EOF
#!/bin/bash
D="$PT"
EOF
cat >> "$PT/gen" <<'EOF'
echo run >> "$D/runs"; printf '%s\n' "$@" > "$D/args"
while (( $# )); do case "$1" in --out) O=$2; shift ;; --name) N=$2; shift ;; --size) Z=$2; shift ;; esac; shift; done
magick -size "$Z" xc:red "PNG32:$O/$N.png"
EOF
chmod +x "$PT/gen"
cat > "$CF" <<EOF
[TOOL]
NAME=Stand in
EXE=$PT/gen
DIR=$PT
ARGS=--prompt "{prompt}" --size {iw}x{ih} --seed {seed} --out {outdir} --name {outname}

[STYLE]
NAME=Pixel look
TOOL=Stand in
PREFIX=pixel art of
SUFFIX=
ARGS=--pixel
DESC=Few colors
SEED=0

[PROMPT]
NAME=The castle
TEXT=a castle on a hill
EOF
is() { [[ "$1" == "$2" ]] && pass "$3 ($1)" || fail "$3: [$1], not [$2]"; }
aw() { read -r _ A_ON A_PG A_SEL A_TOOL A_STY A_CNT A_AT A_USE <<< "$(grep -m1 '^AIW ' "$AI")"; A_ERR="$(sed -n 's/^AIWE //p' "$AI")"; A_P="$(sed -n 's/^AIWP //p' "$AI")"; A_CMD="$(sed -n 's/^AIWC //p' "$AI")"; read -r _ A_W A_H A_X A_Y A_SEED <<< "$(grep -m1 '^AIWV' "$AI")"; A_ARG="$(sed -n 's/^AIWA //p' "$AI")"; }
ab() { read -r _ _ X Y W H <<< "$(grep -m1 "^AIWB $1 " "$AI")"; [[ -n "$H" ]]; }
ac() { ab "$1" || { fail "no $1"; return 1; }; click $(( X + W / 2 )) $(( Y + H / 2 )); wait_for 0.3 "$1"; aw; }
at() { ab "$1" || { fail "no $1"; return 1; }; click $(( X + 12 )) $(( Y + H / 2 )); wait_for 0.2 "$1"; key ctrl+a; key BackSpace; [[ -n "$2" ]] && type_text "$2"; wait_for 0.3 "typed"; aw; }
al() { grep -c '^AIWL ' "$AI"; }
apick() { local b; b=$(grep -m1 "^AIWL [0-9]*|$1|" "$AI" | cut -d'|' -f3); read -r X Y W H <<< "$b"; [[ -n "$H" ]] || { fail "no $1 in the list"; return 1; }; click $(( X + 20 )) $(( Y + H / 2 )); wait_for 0.3 "$1"; aw; }
ao() { rm -f "$AI"; park_mouse; key question; wait_for 0.6 "palette"; type_text "$1"; wait_for 0.4 "filter"; key Return; wait_for 0.9 "$1"; aw; is "$A_ON" 1 "$1: the window is open"; }
wait_runs() { local i; for (( i = 0; i < 40; i++ )); do [[ -f "$PT/runs" ]] && (( $(wc -l < "$PT/runs") >= $1 )) && return 0; sleep 0.25; done; return 1; }

draw_quit; draw_settle
draw_launch 15; wait_for 1.5 "DRAW with the stand-in"; assert_no_crash
dk_begin; AI="$DK_DUMP.ai"
info "--- GENERATE ---"
ao "new ai layer"; is "$A_ERR" "TYPE A PROMPT FIRST" "it waits for a prompt"; is "$A_AT" 0 "at the top left"; screenshot "ai-generate"
key ctrl+Return; wait_for 0.4 "Ctrl+Enter"; aw; is "$A_ON" 1 "no prompt: nothing is generated"
type_text "red box"; key Return; type_text "on white"; wait_for 0.4 "typed"; aw; is "$A_P" "red box|on white" "the prompt has the keyboard, Enter is a new line"; is "$A_ERR" "" "nothing is wrong"
at GW "16+4"; at GH "30/2"; ac AT8; aw; is "$A_W $A_H" "20 15" "sums in SIZE"
read -r _ CW CH _ <<< "$(grep -m1 '^CANVAS ' "$DK_DUMP")"; is "$A_X $A_Y" "$(( CW - 20 )) $(( CH - 15 ))" "the bottom right"
at GX 7; ac PROMPT; is "$A_AT $A_X" "9 7" "a typed place"
at SEED 4242; is "$A_USE" 1 "a typed seed is used"
ab STYLE; click $(( X + W / 2 )) $(( Y + H / 2 )); wait_for 0.4 "the list"; key Down; key Return; wait_for 0.3 "picked"; aw; is "$A_STY" 1 "the style"
ac SHOWCMD; [[ "$A_CMD" == *"/gen --prompt \"pixel art of, red box on white\""*"--seed 4242 --out (outdir) --name (outname) --pixel" ]] && pass "SHOW COMMAND: $A_CMD" || fail "SHOW COMMAND: [$A_CMD]"
screenshot "ai-command"
ac KEEP; is "$A_P" "red box|on white" "KEEP THIS ONE leaves the prompt"
ac PG3; is "$A_PG $(al)" "3 2" "PROMPTS has it"; grep -q "|red box on white|" "$AI" && pass "... under its own words" || fail "$(grep AIWL "$AI")"
ac PG0; is "$A_P $A_STY $A_SEED" "red box|on white 1 4242" "back: all as it was"
grep -q "red box" "$CF" && fail "written already" || pass "nothing is written yet"
ac PROMPT; key ctrl+Return; wait_for 0.8 "generate"; aw; is "$A_ON" 0 "Ctrl+Enter generates"
wait_runs 1 && pass "the generator ran" || fail "the generator did not run"
grep -qx "pixel art of, red box on white" "$PT/args" && grep -qx 4242 "$PT/args" && grep -qx -- "--pixel" "$PT/args" && pass "with the prompt, the seed and the style" || fail "args: $(tr '\n' ' ' < "$PT/args")"
grep -q "^TEXT=red box on white" "$CF" && pass "the kept prompt is in DRAW.ai.cfg" || fail "KEEP is not in $CF"
wait_for 1.5 "the picture"; assert_no_crash
info "--- TOOLS, STYLES, PROMPTS ---"
ao "ai tools"; is "$A_PG $(al)" "1 1" "TOOLS, one"; screenshot "ai-tools"; WAS="$A_ARG"
ac ADD; is "$A_SEL $(al)" "2 2" "ADD: a second"; at TNAME ""; [[ "$A_ERR" == *NAME* ]] && pass "it needs a name: $A_ERR" || fail "a nameless tool: [$A_ERR]"
key Return; wait_for 0.3 "Enter"; aw; is "$A_ON" 1 "OK waits"; type_text "Other"; wait_for 0.3 "named"; aw; is "$A_ERR" "" "named"
at TARGS "--w "; ac W5; is "$A_ARG" "--w {iw}" "a word goes where one was typing"
ac MORE; screenshot "ai-words"; ab W20 && pass "MORE: the other words" || fail "MORE shows nothing"
apick "Stand in"; is "$A_ARG" "$WAS" "the first one kept its own"
ac PG2; is "$(al)" 1 "STYLES"; screenshot "ai-styles"; at SDESC "sixteen colors"
ac PG3; apick "The castle"; ac REMOVE; is "$(al)" 1 "a prompt removed"
ac CANCEL; wait_for 0.4 "cancel"; aw; is "$A_ON" 0 "CANCEL"
ao "ai tools"; is "$(al)" 1 "CANCEL took the new tool back"; ac PG3; is "$(al)" 2 "... and brought the prompt back"
ac PG2; at SNAME "Few colors"; ac OK; wait_for 0.5 "OK"; aw; is "$A_ON" 0 "OK closes"
grep -q "^NAME=Few colors" "$CF" && pass "the style's new name is in DRAW.ai.cfg" || fail "OK did not write"
grep -q "^PREFIX=pixel art of" "$CF" && pass "... and its other fields as they were" || fail "PREFIX is gone"
info "--- the lists ---"
ao "new ai layer"; is "$A_USE" 1 "USE THE SEED is remembered"
for n in SAVED TOOL STYLE; do
    ab $n; snap_region "$X" $(( Y + H + 1 )) "$W" 14 "ai-$n-closed"; C=$SNAP_RESULT
    click $(( X + W / 2 )) $(( Y + H / 2 )); wait_for 0.4 "$n"; snap_region "$X" $(( Y + H + 1 )) "$W" 14 "ai-$n-open"; assert_regions_differ "$C" "$SNAP_RESULT" "$n opens a list"
    key Escape; wait_for 0.3 "closed"; aw; is "$A_ON" 1 "Esc closes the list only"
done
ac SURPRISE; [[ -n "$A_P" && "$A_STY" == 1 ]] && pass "SURPRISE ME: [$A_P], style $A_STY" || fail "SURPRISE ME: [$A_P], style $A_STY"
key Escape; wait_for 0.4 "Esc"; aw; is "$A_ON" 0 "Esc closes the window"
assert_no_crash; assert_window_exists
info "=== AI window done ==="
