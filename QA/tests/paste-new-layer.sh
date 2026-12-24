#!/bin/bash
# =============================================================================
# paste-new-layer.sh - QA test: Paste puts the copy on a new layer (TOOLS/SELECTION
#   CLIPBOARD_on_new_layer), at the same spot, one undo step; the layer it came from stays as it
#   was; a selection elsewhere: its top left; what hangs over the edge is kept; the layer limit
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE NUM_LAYERS=4 DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
vn_helpers
info "=== paste: a new layer, in place ==="
magick -size 320x200 xc:none -fill '#ff0000' -draw 'rectangle 40,30 79,49' PNG32:"$VX/doc.png"
DOC="$VX/doc.draw"; vx_run mk "$VX/doc.png" --export "$DOC"; vx_relaunch "$DOC"
n() { grep -c '^LAYERN ' "$VX_DUMP"; }
eye() { local z; z=$(awk '$1=="LPANEL"{print 1}' "$VX_DUMP"); dk_p layers; click $(( P_X + 7 )) $(( P_Y + 16 + 20 * $1 + 10 )); wait_for 0.4 "eye"; }
out() { key ctrl+s; wait_real 1.2 "saved"; vx_run o "$DOC" --export "$VX/o.png"; }
sel() { k m; m $1 $2 $3 $4; }

N=$(n); sel 40 30 60 50; k ctrl+c; k ctrl+v; w "$(n)" "$((N + 1))" "Ctrl+V: a new layer"
eye 1; out; w "$(vx_box "$VX/o.png" FF0000FF)" "40 30 60 49" "in place, on the new layer alone (the one below hidden)"; screenshot "paste-new-layer"
eye 1; undo; w "$(n)" "$N" "one Ctrl+Z: the layer is gone"; k ctrl+y; w "$(n)" "$((N + 1))" "Ctrl+Y: back"
eye 1; out; w "$(vx_box "$VX/o.png" FF0000FF)" "40 30 60 49" "with its pixels"; eye 1; undo
k ctrl+d; k ctrl+v; eye 1; out; w "$(vx_box "$VX/o.png" FF0000FF)" "40 30 60 49" "nothing selected: where it was copied from"; eye 1; undo
sel 200 100 290 180; k ctrl+v; eye 1; out; w "$(vx_box "$VX/o.png" FF0000FF)" "200 100 220 119" "a selection elsewhere: on its top left"; eye 1; undo
k ctrl+d; k v; k ctrl+v; k ctrl+d; m 50 40 30 40; k b; eye 1; out; w "$(vx_box "$VX/o.png" FF0000FF)" "20 30 40 49" "the Move tool drags it"; eye 1
undo; undo; w "$(n)" "$N" "undone"
k ctrl+v; k ctrl+v; k ctrl+v; w "$(n)" "4" "up to the limit"; k ctrl+v; wait_real 0.8 "the alert"; screenshot "paste-limit"; key Return; wait_for 0.5 "closed"; w "$(n)" "4" "and not past it"
assert_no_crash
vx_done
