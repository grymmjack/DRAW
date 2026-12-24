#!/bin/bash
# =============================================================================
# inspector-kinds.sh - QA test: the INSPECTOR panel, part 2: RIP (a click on the picture lights the
#   last command there), TELETEXT (the codes in words), 3D (objects, faces, camera), DRAW STRING, a
#   code layer (every file it is made of)
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt VIEWPORT_ZOOM=1 CODE_VIEW_PANEL=TRUE TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE CODE_EDITOR=true
# QA-LAUNCH: self
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
source "$DRAW_ROOT/QA/inspector-lib.sh"
info "=== INSPECTOR, part 2 ==="
is() { [[ "$1" == $2 ]] && pass "$3: ${1:0:90}" || { fail "$3: '$1', wanted '$2'"; screenshot "inspector-fail"; }; }
go() { DRAW_EXTRA_ARGS="$*"; draw_launch 15; DRAW_EXTRA_ARGS=""; wait_for 1.5 "launched"; assert_no_crash; key ctrl+0; wait_for 0.6 "fit"; dk_begin; dk_park; dk_settle; }
again() { draw_quit; draw_settle; rm -f "$VX_DUMP"; go "$@"; }
c() { click $(vx_xy $1 $2); wait_for 0.6 "clicked"; dk_park; dk_settle; }

info "--- RIP ---"
printf '%s\r\n' '!|c04|S0104|B050514141|c0E|L0A0A2S2S' '!|#|#|#' > "$VX/in.rip"
go --rip "$VX/in.rip"; is "$(insp_kind)" RIP* "the kind"; is "$(insp_tabs)" "COMMANDS|HISTORY" "its tabs"; is "$(insp_fact SCREEN)" "640 X 350*" "SCREEN"
is "$(insp_rows | grep '^|L')" "|L0A0A2S2S  ' LINE*" "a command in words"; screenshot "inspector-rip"
key h; key l; c 80 80; is "$(insp_lit)" "|L0A0A2S2S*" "a click on the line lights it"; is "$(insp_fact CLICKED)" "LINE*" "CLICKED"; screenshot "inspector-rip-lit"

info "--- TELETEXT ---"
printf 'PN,10000\r\nSC,0001\r\nOL,1,\x1bAHELLO\r\nOL,3,\x1bD\x1b]\x1bCNEWS\r\n' > "$VX/in.tti"
again --teletext "$VX/in.tti"; is "$(insp_kind)" TELETEXT* "the kind"; is "$(insp_tabs)" "CODES|.TTI FILE|HISTORY" "its tabs"
is "$(insp_rows | grep HELLO)" "*\[RED\]HELLO*" "a color in words"; is "$(insp_rows | grep NEWS)" "*\[BLUE BG\]\[YELLOW\]NEWS*" "a background: two codes, one word"; is "$(insp_fact PAGE)" "100* / *" "PAGE"; screenshot "inspector-teletext"
insp_tab ".TTI FILE"; is "$(insp_rows | grep HELLO)" "OL,1,^AHELLO*" "the file's own line"

info "--- 3D ---"
again --new vga --new-set WIDTH=160 --new-set HEIGHT=120 --model new --3d-set ADD=cube --3d-set VIEW=fit; is "$(insp_kind)" 3D* "the kind"; is "$(insp_tabs)" "SCENE|HISTORY" "its tabs"
is "$(insp_fact OBJECTS) $(insp_fact LIGHTS)" "1 1" "OBJECTS, LIGHTS"; is "$(insp_fact FACES)" "[1-9]*" "FACES"; is "$(insp_fact CAMERA)" "TURN *" "CAMERA"; is "$(insp_rows | grep -c '^node')" 2 "a row a thing"; screenshot "inspector-3d"
insp_row '^node name=SUN'; is "$(insp_fact SELECTED)" SUN "a click on a row selects it"

info "--- DRAW STRING ---"
again --new vga --draw-string C14BM40,40R20D20L20U20; is "$(insp_kind)" "DRAW STRING*" "the kind"; is "$(insp_tabs)" "STRING|HISTORY" "its tabs"; is "$(insp_rows | paste -sd' ')" "*R20*" "its string"; screenshot "inspector-draw-string"

info "--- a code layer ---"
mkdir -p "$VX/prog"; cp "$DRAW_ROOT"/SAMPLES/CODE-LAYERS/{GRID.draw.bas,GRID.html,GRID.css} "$VX/prog/"; cp "$DRAW_ROOT"/SAMPLES/CODE-LAYERS/DRAW-LAYER* "$VX/prog/" 2>/dev/null
again --new vga --code-layer "$VX/prog/GRID.draw.bas"; is "$(insp_kind)" "CODE*" "the kind"; is "$(insp_tabs)" "FILES|HISTORY" "its tabs"
is "$(insp_rows | paste -sd' ')" "*GRID.draw.bas*GRID.html*GRID.css*" "every file"; is "$(insp_btns)" "COPY|EDIT ALL|OPEN FOLDER|COMPILE LOG|SETTINGS" "buttons"; screenshot "inspector-code"
assert_no_crash; vx_done
