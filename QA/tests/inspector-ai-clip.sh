#!/bin/bash
# =============================================================================
# inspector-ai-clip.sh - QA test: the INSPECTOR panel, part 3: an AI layer's prompt, command and date
#   (a stand-in tool; the home folder as ~), kept in the .draw (its drAI chunk); a clip layer's cels
# QA-OPTIONS: AI_ENABLED=-1 WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt CODE_VIEW_PANEL=TRUE TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE ONION_SKIN=0 LIGHTBOX=0 XSHEET=0 LIGHTBOX_PANES=3 LIGHTBOX_STRIP_FLOW=ROW
# QA-LAUNCH: self
# QA-OS: linux macos
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/clip-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
source "$DRAW_ROOT/QA/inspector-lib.sh"
info "=== INSPECTOR, part 3 ==="
is() { [[ "$1" == $2 ]] && pass "$3: ${1:0:90}" || { fail "$3: '$1', wanted '$2'"; screenshot "inspector-fail"; }; }
if [[ -z "$QA_CONFIG_DIR" || ! -d "$QA_CONFIG_DIR" ]]; then fail "no scratch config folder (QA_CONFIG_DIR) for a DRAW.ai.cfg"; exit 0; fi

info "--- a clip layer ---"
cl_setup
if (( CL_OK )); then
    dk_park; dk_settle; is "$(insp_kind)" CLIP "the kind"; is "$(insp_tabs)" "CELS|HISTORY" "its tabs"; is "$(insp_fact CELS)" 4 "CELS"; is "$(insp_fact "CEL SIZE")" "4 X 4" "CEL SIZE"
    is "$(insp_fact COLORS)" "[1-9]*" "COLORS"; is "$(insp_lit)" "FRAME 2 SHOWS CEL 1" "the current frame"; screenshot "inspector-clip"
    insp_row '^FRAME 3'; is "$(insp_lit)" "FRAME 3 SHOWS CEL 2" "a click on a row goes to that frame"
fi
draw_quit; draw_settle

info "--- an AI layer ---"
cat > "$VX/fake-tool" <<EOF
#!/bin/bash
while (( \$# )); do case "\$1" in --output-to) O=\$2; shift ;; --name) N=\$2; shift ;; esac; shift; done
magick -size 32x32 xc:'#3060C0' "PNG32:\$O/\$N.png"
EOF
chmod +x "$VX/fake-tool"
printf '[TOOL]\nNAME=fake\nEXE=%s\nDIR=%s\nARGS="{prompt}" --output-to {outdir} --name {outname} --home %s\n' "$VX/fake-tool" "$VX" "$HOME/models" > "$QA_CONFIG_DIR/DRAW.ai.cfg"
draw_launch 15; wait_for 1.5 "launched"; assert_no_crash; dk_begin
vx_cmd "new ai layer"; wait_for 1.0 "the dialog"; type_text "a blue square"; wait_for 0.6 "typed"; screenshot "inspector-ai-dialog"; key ctrl+Return
for (( n = 0; n < 40; n++ )); do dk_settle; [[ "$(insp_fact MADE)" == 20* ]] && break; sleep 0.25; done
dk_park; dk_settle; is "$(insp_kind)" AI "the kind"; is "$(insp_tabs)" "PROMPT|COMMAND|HISTORY" "its tabs"; is "$(insp_rows | paste -sd' ')" "*a blue square*" "its prompt"
D="$(insp_fact MADE)"; is "$D" "20[0-9][0-9]-[01][0-9]-[0-3][0-9] [0-2][0-9]:[0-5][0-9]" "MADE"; is "$(insp_fact TOOL)" fake "TOOL"; screenshot "inspector-ai"
insp_tab COMMAND; C="$(insp_rows | tr -d '\n')"; is "$C" "*fake-tool*" "the command"; is "$C" "*--home*~/models*" "the home folder is ~"; [[ "$C" == *"$HOME"* ]] && fail "the home folder's name is in it" || pass "and its name is not in it"
screenshot "inspector-ai-command"
info "--- in the .draw ---"
type_path() { local i; for (( i = 0; i < 40; i++ )); do key BackSpace; done; type_text "$1"; wait_for 0.3 "typed"; }
park_mouse; key ctrl+shift+s; wait_for 1.2 "Save As"; type_path "$VX/ai.draw"; screenshot "inspector-ai-save"; key Return Return; wait_real 1.5 "saved"; key Return; wait_for 0.3 "any dialog"; screenshot "inspector-ai-saved"; key Escape; wait_for 0.3 "escape"
grep -qa drAI "$VX/ai.draw" && pass "the .draw has it" || fail "no drAI chunk in the .draw"
draw_quit; draw_settle; rm -f "$VX_DUMP"; DRAW_EXTRA_ARGS="$VX/ai.draw"; draw_launch 15; DRAW_EXTRA_ARGS=""; wait_for 1.5 "opened"; dk_begin; dk_park; dk_settle
is "$(insp_fact MADE)" "$D" "opened again: the same date"; insp_tab COMMAND; is "$(insp_rows | tr -d '\n')" "$(sed 's/[][*\\]/\\&/g' <<< "$C")" "and the command"
assert_no_crash; draw_quit; vx_done
