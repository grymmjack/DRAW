#!/bin/bash
# =============================================================================
# workspace-small-screen.sh - QA test: a workspace that comes with DRAW fits the window. Its
# panel sizes are for a 1440 pixel screen: on a laptop's 768 lines the toolbox was eight
# buttons wide and there was no Layers panel and no Edit Bar (2026-12-29).
#   below 900 pixels: automatic sizes; below 1200: toolbox and organizer at most at 4
#   a workspace file of the user's own keeps the sizes it says
# Dump: PSURF <panel> <on> <scale> x y w h ...; BTN toolbox ...
# QA-LAUNCH: self   (three windows, its own workspaces folder)
# QA-OPTIONS: WORKSPACE=default-2 WORKSPACE_HOME=default-2 STOCK_DEFAULT_LAYOUT=0 WORKSPACE_SAVE_PROMPT=0 DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== A shipped workspace on small screens ==="
W="$DRAW_ROOT/QA/.ws-small-$$"; mkdir -p "$W"; WP="$W"; [[ "${QA_OS:-}" == Windows ]] && WP="$(cygpath -m "$W")"
OPTS="$DRAW_TEST_OPTIONS"; OLD_VW=$VIEWPORT_W; OLD_VH=$VIEWPORT_H; OLD_DS=$DISPLAY_SCALE
go() { # width height scale (the harness's model of the window goes with it)
    draw_quit; draw_settle; VIEWPORT_W=$1; VIEWPORT_H=$2; DISPLAY_SCALE=$3
    DRAW_TEST_OPTIONS="$OPTS --option SCREEN_WIDTH=$1 --option SCREEN_HEIGHT=$2 --option DISPLAY_SCALE=$3 --option WORKSPACES_DIR=$WP"; draw_launch 15; dk_begin; }
sc() { awk -v p="$1" '$1 == "PSURF" && $2 == p { print $4; exit }' "$DK_DUMP"; }
# (buttons in the first row, of how many, and how many are in the window)
cols() { awk '$1 == "BTN" && $2 == "toolbox" { if (y == "") y = $8; if ($8 == y) n++ } END { print n + 0 }' "$DK_DUMP"; }
has() { grep -q "^BTN toolbox .* cmd:40$1 " "$DK_DUMP"; }

go 1366 720 1

[[ -z "$(sc 1)" || "$(sc 1)" == 0 || "$(sc 1)" == 1 || "$(sc 1)" == 2 ]] && pass "720 pixels: the toolbox at its automatic size ($(sc 1))" || fail "720 pixels: the toolbox at $(sc 1)"
C=$(cols); [[ "$C" == 4 ]] && pass "four buttons a row" || fail "$C buttons a row"
grep -q '^BTN editbar ' "$DK_DUMP" && pass "the Edit Bar is there" || fail "no Edit Bar"
has 20 && has 27 && pass "the retouch tools are in the toolbox" || fail "no retouch buttons"
screenshot "ws-720"

go 1916 1028 1
[[ "$(sc 1)" == 4 ]] && pass "1028 pixels: the toolbox at 4" || fail "1028 pixels: the toolbox at '$(sc 1)'"
C=$(cols); [[ "$C" == 4 ]] && pass "four buttons a row" || fail "$C buttons a row"
screenshot "ws-1028"

cp "$DRAW_ROOT/ASSETS/WORKSPACES/default-2.workspace" "$W/default-2.workspace"
go 1916 1028 1
[[ "$(sc 1)" == 6 ]] && pass "a file of the user's own keeps its 6" || fail "the user's own: '$(sc 1)', not 6"
assert_no_crash
draw_quit; draw_settle
VIEWPORT_W=$OLD_VW; VIEWPORT_H=$OLD_VH; DISPLAY_SCALE=$OLD_DS; DRAW_TEST_OPTIONS="$OPTS"
case "$W" in "$DRAW_ROOT"/QA/.ws-small-*) rm -rf "$W" ;; esac
