#!/bin/bash
# =============================================================================
# new-image-layer-kinds.sh - QA test: a new document starts with the layer its template is for (Rick
#   2026-12-24): --new teletext / ripscrip / "unicode 80x25"; the dialog's UNICODE and TELETEXT
#   buttons beside ASCII / ANSI / PETSCII (TELETEXT sets the page's 480 x 500)
# QA-TIMEOUT: 150
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt CODE_VIEW_PANEL=TRUE TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=TRUE
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself)
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/inspector-lib.sh"
info "=== NEW IMAGE: the layer it starts with ==="
NK_DIR="/tmp/draw-qa-newkinds-$$"; mkdir -p "$NK_DIR/data"; export DRAW_DATA_DIR="$NK_DIR/data"
command -v cygpath >/dev/null && DRAW_DATA_DIR=$(cygpath -w "$DRAW_DATA_DIR")
NI_F="$DK_DUMP.newimg"
is() { [[ "$1" == "$2" ]] && pass "$3: $1" || { fail "$3: '$1', wanted '$2'"; screenshot "new-image-kinds-fail"; }; }
doc() { dk_park; dk_settle; echo "$(insp_kind) $(grep -m1 '^CANVAS ' "$DK_DUMP" | cut -d' ' -f2,3) $(grep -c '^LAYERN ' "$DK_DUMP")"; }
start() { draw_quit; draw_settle; DRAW_EXTRA_ARGS="$1"; draw_launch 15; DRAW_EXTRA_ARGS=""; wait_for 1.5 "DRAW $1"; }
ni() { ni_reveal "$1"; local l cx cy cw ch; l=$(grep -m1 "^NEWIMGC $1 " "$NI_F" 2>/dev/null); [[ -n "$l" ]] || { fail "no control $1"; return; }; read -r _ _ cx cy cw ch <<< "$l"; click $(( cx + cw / 2 )) $(( cy + ch / 2 )); wait_for 0.5 "$1"; }
size() { grep -m1 '^NEWIMG ' "$NI_F" | cut -d' ' -f4,5; }
open_() { rm -f "$NI_F"; key ctrl+n; wait_for 1.5 "File > New"; }

start "--new teletext";  is "$(doc)" "TELETEXT 480 500 2" "TELETEXT"; screenshot "new-image-teletext"
start "--new ripscrip";  is "$(doc)" "RIP 640 350 2" "RIPSCRIP"
start "--textmode unicode"; is "$(doc)" "TEXTMODE 640 400 2" "UNICODE"; is "$(insp_fact KIND)" UNICODE "its layer"; screenshot "new-image-unicode"
start ""; dk_begin
open_; screenshot "new-image-kinds"; ni OPT:TEXTMODE_KIND:UNICODE; ni OK; is "$(doc | cut -d' ' -f1)" TEXTMODE "the UNICODE button"; is "$(insp_fact KIND)" UNICODE "... its layer"
start ""; dk_begin
open_; ni OPT:TEXTMODE_KIND:TELETEXT; is "$(size)" "480 500" "the TELETEXT button sets the size"; screenshot "new-image-kinds-teletext"
ni OK; is "$(doc)" "TELETEXT 480 500 2" "... and makes the layer"
assert_no_crash
draw_quit; draw_settle; unset DRAW_DATA_DIR; rm -rf "${NK_DIR:?}"
