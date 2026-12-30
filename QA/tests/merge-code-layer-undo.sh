#!/bin/bash
# =============================================================================
# merge-code-layer-undo.sh - QA test: a merge takes a program-drawn layer (here a vector one: its layer type is the
#   code layers' own) and one Ctrl+Z brings it back with its objects, not as plain pixels. The same for live effects.
#   MERGE LAYER DOWN, MERGE ALL VISIBLE, MERGE SELECTED LAYERS, MERGE GROUP (LFX_merge_prep%, TOOLS/LAYER-FX)
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE DOCK_DUMP=QA/.dock-dump.txt
# QA-LAUNCH: self
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
info "=== merging a vector layer, and undo ==="
layers() { grep -c '^LAYER ' "$VX_DUMP"; }
kind() { [[ -z "$(vx_vec)" ]] && echo pixels || echo "vector $(vx_vec | cut -d' ' -f2)"; }
fx() { grep '^LFXE ' "$VX_DUMP" | cut -d' ' -f7 | paste -sd,; }
row_of() { awk -v s="$1" '$1 == "LAYER" {z[$2] = $3} END {for (i in z) if (z[i] > z[s]) n++; print n + 0}' "$VX_DUMP"; } # SLOT -> its row, 0 = the top one
to_slot() { local r; r=$(row_of "$1"); dk_p layers; click $(( P_X + P_W / 2 )) $(( P_Y + 26 + 20 * r )); wait_for 0.5 "row $(( r + 1 ))"; vx_settle; }
to_vector() { local v; v=$(awk '$1 == "LAYER" && $5 == 7 {print $2; exit}' "$VX_DUMP"); [[ -n "$v" && -z "$(vx_vec)" ]] && to_slot "$v"; }
look() { park_mouse; wait_for 0.4 "settle"; snap_region $(vx_xy 2 2) 60 60 "$1"; }
undo_redo() { # NAME, layers before
    [[ "$(layers)" -lt "$2" && "$(kind)" == pixels ]] && pass "$1: merged into pixels" || fail "$1: layers $2 -> $(layers), $(kind)"
    look "merged"; M="$SNAP_RESULT"; assert_regions_same "$P0" "$M" "$1: the picture looks the same" 20
    park_mouse; key ctrl+z; wait_for 1.0 "undo"; vx_settle; to_vector
    [[ "$(layers)" == "$2" && "$(kind)" == "vector 2" ]] && pass "$1: one Ctrl+Z, a vector layer with its 2 objects" || fail "$1, undo: layers $(layers) of $2, $(kind)"
    look "undone"; assert_regions_same "$P0" "$SNAP_RESULT" "$1: undone, it looks the same" 20
    park_mouse; key ctrl+y; wait_for 1.0 "redo"; vx_settle
    [[ "$(layers)" -lt "$2" && "$(kind)" == pixels ]] && pass "$1: Ctrl+Y merges again" || fail "$1, redo: layers $(layers), $(kind)"
    look "redone"; assert_regions_same "$P0" "$SNAP_RESULT" "$1: redone, it looks the same" 20
    key ctrl+z; wait_for 1.0 "undo"; vx_settle; to_vector
}

merge_selected() { # NAME
    dk_p layers
    click $(( P_X + P_W / 2 )) $(( P_Y + 26 )); wait_for 0.4 "row 1"
    with_mods ctrl click $(( P_X + P_W / 2 )) $(( P_Y + 46 )); wait_for 0.5 "row 2 too"; vx_settle; screenshot "merge-selected"
    local s; s=$(grep '^LAYER ' "$VX_DUMP" | awk '$9 != 0' | wc -l)
    [[ "$s" == 2 ]] && pass "both rows are selected" || { fail "$s rows selected: panel $P_X $P_Y $P_W $P_H"; return; }
    vx_cmd "merge selected layers"; vx_settle; undo_redo "$1" "$N"
}

cat > "$VX/a.svg" <<'X'
<svg xmlns="http://www.w3.org/2000/svg" width="64" height="48" viewBox="0 0 64 48">
  <rect x="4" y="4" width="16" height="10" fill="#ff0000"/><circle cx="40" cy="24" r="10" fill="#00ff00"/>
</svg>
X
vx_run a "${VX_NEW[@]}" --vector-svg "$VX/a.svg" --export "$VX/a.draw"
vx_run e "${VX_NEW[@]}" --vector-svg "$VX/a.svg" --effect INVERT --export "$VX/e.draw"
vx_relaunch "$VX/a.draw"; to_vector
N=$(layers); [[ "$N" == 2 && "$(kind)" == "vector 2" ]] && pass "opened: 2 layers, the vector one has 2 objects" || fail "opened: $N layers, $(kind)"
look "start"; P0="$SNAP_RESULT"

vx_cmd "merge layer down"; vx_settle; undo_redo "MERGE LAYER DOWN" "$N"
vx_cmd "merge all visible"; vx_settle; undo_redo "MERGE ALL VISIBLE" "$N"

merge_selected "MERGE SELECTED LAYERS"

to_vector; vx_cmd "group from selection"; vx_settle; G=$(layers)
[[ "$G" == $(( N + 1 )) ]] && pass "a group around the vector layer" || fail "no group: $G layers"
GS=$(awk '$1 == "LAYER" && $5 == 2 {print $2}' "$VX_DUMP")
[[ "$(grep -m1 "^LAYERN $GS " "$VX_DUMP")" == "LAYERN $GS -1 "* ]] || to_slot "$GS"
vx_cmd "merge group"; vx_settle; undo_redo "MERGE GROUP" "$G"

info "--- with a live effect ---"
vx_relaunch "$VX/e.draw"; to_vector; N=$(layers)
[[ "$(kind) $(fx)" == "vector 2 INVERT" ]] && pass "opened: a vector layer with INVERT" || fail "opened: $(kind) $(fx)"
look "fx"; P0="$SNAP_RESULT"
vx_cmd "merge layer down"; vx_settle; undo_redo "INVERT, MERGE LAYER DOWN" "$N"
[[ "$(fx)" == INVERT ]] && pass "its effect is back too" || fail "effects after undo: [$(fx)]"
merge_selected "INVERT, MERGE SELECTED LAYERS"
[[ "$(fx)" == INVERT ]] && pass "its effect is back too" || fail "effects after undo: [$(fx)]"
assert_no_crash
vx_done
