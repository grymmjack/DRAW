#!/bin/bash
# =============================================================================
# ai-prompt-textinput.sh - QA test: the editing keys of the AI window's PROMPT box (a <textarea>
#   of the UX library): Shift+Enter and Enter make a new line and do not generate, Ctrl+Shift+Left
#   stays on its line, Home / End work on the line, Ctrl+Home / Ctrl+End on the whole box,
#   Shift+Down on the last line reaches the text's end. What is typed next shows where the caret is.
# QA-OPTIONS: AI_ENABLED=-1 DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# QA-OS: linux macos
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== AI prompt text box ==="
if [[ -z "$QA_CONFIG_DIR" || ! -d "$QA_CONFIG_DIR" ]]; then fail "no scratch config folder (QA_CONFIG_DIR)"; exit 0; fi
printf '[TOOL]\nNAME=None\nEXE=/bin/false\nDIR=/tmp\nARGS={prompt}\n' > "$QA_CONFIG_DIR/DRAW.ai.cfg" # (never the user's generator)
draw_quit; draw_settle; draw_launch 15; wait_for 1.5 "DRAW"; dk_begin; AI="$DK_DUMP.ai"
p_is() { wait_for 0.3 "typed"; local t; t="$(sed -n 's/^AIWP //p' "$AI")"; [[ "$t" == "$1" ]] && pass "$2: $t" || fail "$2: [$t], not [$1]"; }
rm -f "$AI"; park_mouse; key question; wait_for 0.6 "palette"; type_text "new ai layer"; wait_for 0.4 "filter"; key Return; wait_for 0.9 "the AI window"
type_text "one two"; key shift+Return; type_text "three four"; p_is "one two|three four" "Shift+Enter is a new line"
grep -q "^AIW 1" "$AI" && pass "the window is still open" || fail "Shift+Enter closed it"
key ctrl+shift+Left; type_text "five"; p_is "one two|three five" "Ctrl+Shift+Left takes the last word"
key Home; key ctrl+shift+Left; type_text "x"; key End; type_text "y"
wait_for 0.3 "typed"; T="$(sed -n 's/^AIWP //p' "$AI")"; [[ "$T" == *"three fivey" ]] && pass "Home / End on the line: $T" || fail "Home / End: [$T]"
key ctrl+a; type_text "aa"; key Return; type_text "bb"; key Home; type_text "1"; p_is "aa|1bb" "Home is the line's start"
key ctrl+Home; type_text "2"; p_is "2aa|1bb" "Ctrl+Home is the box's start"
key End; type_text "3"; p_is "2aa3|1bb" "End is the line's end"; key ctrl+End; type_text "4"; p_is "2aa3|1bb4" "Ctrl+End is the box's end"
key ctrl+Home; key shift+Down; key shift+Down; key shift+Down; type_text "z"; p_is "z" "Shift+Down reaches the end of the text"
screenshot "ai-prompt"
key Escape; wait_for 0.4 "Esc"; grep -q "^AIW 0" "$AI" && pass "Esc closes it" || fail "Esc did not close it"
assert_no_crash
info "=== AI prompt text box done ==="
