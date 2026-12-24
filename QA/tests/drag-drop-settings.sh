#!/bin/bash
# =============================================================================
# drag-drop-settings.sh — QA test: Settings > General > Drag + Drop
# (CFG.DROP_CANVAS / DROP_BINS / DROP_LAYER / DROP_MENUBAR, INPUT/DROP.BM).
#
# Every result of every target, through the QA stand-in drop (a path written to
# <DOCK_DUMP>.drop is queued at the pointer like an OS drop - DROP_qa_poll):
#
#   defaults   canvas  -> FLOATING SELECTION on the current layer (Move tool,
#                         marquee the picture's size at 0,0); Enter commits it
#                         as one undo step
#              canvas  -> a .draw project still opens as the document
#              layers  -> NEW LAYER
#              bins    -> APPEND: dropped on a full bin, the first free bin
#              menu bar-> OPEN IN NEW WINDOW (a second DRAW with the file)
#   --option   canvas  NEW_LAYER, layers FLOAT, bins DROPPED_BIN (replaces the
#                         brush in the bin under the pointer)
#   --option   canvas  CURRENT_WINDOW (the picture becomes the document),
#              menu bar CURRENT_WINDOW
#   --option   canvas  NEW_WINDOW
#
# Dump lines: MOVE, MARQ, HIST, CANVAS, LAYER, DRAWERL / DRAWERR / DRAWERB, MBAR (bar x y w h), CVORG, VIEW, P.
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt DEFAULT_DSET_BRUSHES_FILE=QA/fixtures/drawer-40.dset DRAWER_MINI_PALETTE=0
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== Drag + Drop settings: every result of every target ==="

DD_DIR="/tmp/draw-qa-ddset-$$"
mkdir -p "$DD_DIR/home"
magick -size 5x7 xc:'#ff2020' "PNG32:$DD_DIR/pic.png"
magick -size 6x4 xc:'#20ff20' "PNG32:$DD_DIR/bin.png"
magick -size 40x30 xc:'#2040ff' "PNG32:$DD_DIR/doc.png"
magick -size 24x20 xc:'#ffff20' "PNG32:$DD_DIR/menu.png"
magick -size 32x24 xc:'#ff20ff' "PNG32:$DD_DIR/proj-src.png"
cp "$DD_DIR/pic.png" "$DD_DIR/pic-newwin-menu.png"
cp "$DD_DIR/pic.png" "$DD_DIR/pic-newwin-canvas.png"
# a .draw project (the batch CLI, a throwaway HOME, no window)
( cd "$DRAW_ROOT" && HOME="$DD_DIR/home" XDG_CONFIG_HOME="$DD_DIR/home/.config" APPDATA="$DD_DIR/home/.config" XDG_DATA_HOME="$DD_DIR/home/.local/share" DRAW_DATA_DIR="$DD_DIR/home/.local/share/DRAW" \
  XDG_CACHE_HOME="$DD_DIR/home/.cache" LOCALAPPDATA="$DD_DIR/home/.cache" timeout --foreground -k 5 90 "$DRAW_BIN" "$DD_DIR/proj-src.png" --export "$DD_DIR/proj.draw" \
  </dev/null >>"$DD_DIR/batch.txt" 2>&1 )

dd_line() { grep -m1 "^$1 " "$DK_DUMP" 2>/dev/null; }
dd_read() {
    { hover 300 250; wait_for 0.15 "render"; hover 303 251; wait_for 0.2 "render"; } >&2
    read -r _ MV_ON _ _ MV_LAYER MV_OX MV_OY _ <<< "$(dd_line MOVE)"
    read -r _ MQ_ON _ MQ_X MQ_Y MQ_W MQ_H _ <<< "$(dd_line MARQ)"
    read -r _ H_CUR H_N _ <<< "$(dd_line HIST)"
    read -r _ CV_W CV_H _ <<< "$(dd_line CANVAS)"
    read -r _ CV_X CV_Y _ <<< "$(dd_line CVORG)"
    read -r _ VW_ZOOM _ <<< "$(dd_line VIEW)"
    N_LAYERS=$(grep -c '^LAYER ' "$DK_DUMP" 2>/dev/null)
    BINS=" $(dd_line DRAWERB | cut -d' ' -f2-) "   # " 1:7x5 2:6x4 ... " (bins holding a brush)
    read -r _ _ _ _ MB_X MB_Y MB_W MB_H _ <<< "$(dd_line MBAR)"
}
dd_s() { echo "move ${MV_ON:-?} layer ${MV_LAYER:-?} marq ${MQ_ON:-?} ${MQ_X:-?},${MQ_Y:-?} ${MQ_W:-?}x${MQ_H:-?} hist ${H_CUR:-?}/${H_N:-?} canvas ${CV_W:-?}x${CV_H:-?} layers ${N_LAYERS:-?} bins [${BINS:0:60}]"; }
dd_bin() { local b=${BINS#* $1:}; [[ "$b" == "$BINS" ]] && echo "" || echo "${b%% *}"; }  # BIN -> WxH, "" = empty
dd_menu_xy() { DX=$(( ${MB_X:-0} + ${MB_W:-400} - 20 )); DY=$(( ${MB_Y:-0} + ${MB_H:-12} / 2 )); }  # the bar's empty right end
dd_drop_at() { # FILE X Y - the pointer there, then the stand-in drop
    hover "$2" "$3"; sleep 0.3; hover $(( $2 + 1 )) "$3"; sleep 0.3
    native_path "$1" > "$DK_DUMP.drop"
    wait_for 1.8 "drop $(basename "$1")"
    dd_read
}
dd_canvas_xy() { # the middle of the canvas, in viewport px
    dd_read
    DX=$(( CV_X + CV_W * ${VW_ZOOM:-100} / 200 )); DY=$(( CV_Y + CV_H * ${VW_ZOOM:-100} / 200 ))
}
dd_layers_xy() { # low in the layer panel (below its rows)
    dk_p layers || return 1
    DX=$(( P_X + P_W / 2 )); DY=$(( P_Y + P_H - 12 ))
}
dd_bin_xy() { # BIN -> the middle of that Drawer bin
    local DL_COLS DL_VIS DL_CX DL_CY DL_BW DL_BH DL_GX DL_GY DL_ROW0 i r c
    read -r _ DL_COLS _ DL_VIS _ _ _ DL_CX DL_CY DL_BW DL_BH DL_GX DL_GY _ <<< "$(dd_line DRAWERL)"
    read -r _ DL_ROW0 _ <<< "$(dd_line DRAWERR)"
    [[ -n "$DL_COLS" ]] || return 1
    i=$(( $1 - 1 )); r=$(( i / DL_COLS - DL_ROW0 )); c=$(( i % DL_COLS ))
    (( r >= 0 && r < DL_VIS )) || return 1
    DX=$(( DL_CX + c * (DL_BW + DL_GX) + DL_BW / 2 )); DY=$(( DL_CY + r * (DL_BH + DL_GY) + DL_BH / 2 ))
}
dd_relaunch() { # EXTRA ARGS...
    draw_quit; draw_settle
    DRAW_EXTRA_ARGS="$*"
    draw_launch 15
    wait_for 1.5 "launched"
    assert_no_crash
    rm -f "$DK_DUMP.drop"
    dk_begin
    dd_read
}
# a DRAW started with that file ([Windows] Git Bash's pgrep cannot see a native DRAW.exe:
# the harness's qa_pids_with_arg asks the OS)
dd_child() { [[ -n "$(qa_pids_with_arg "$1")" ]]; }
dd_child_kill() { local p; p=$(qa_pids_with_arg "$1"); [[ -n "$p" ]] && qa_kill_pids $p; sleep 0.5; }

if [[ ! -s "$DD_DIR/proj.draw" ]]; then
    fail "fixture: no proj.draw ($(tail -3 "$DD_DIR/batch.txt" 2>/dev/null))"
fi

# --- 1. the defaults ---------------------------------------------------------
dd_relaunch ""
# (first, while the document is clean: opening a project asks to save unsaved changes)
dd_canvas_xy; dd_drop_at "$DD_DIR/proj.draw" "$DX" "$DY"
[[ "$CV_W" == 32 && "$CV_H" == 24 && "$MV_ON" == 0 ]] && pass "canvas (FLOAT): a .draw project opens as the document (32x24)" || fail ".draw on the canvas: $(dd_s)"

L0=$N_LAYERS; H0=$H_N
dd_canvas_xy; dd_drop_at "$DD_DIR/pic.png" "$DX" "$DY"
[[ "$MV_ON" == -1 && "$MQ_W" == 5 && "$MQ_H" == 7 && "$MQ_X" == 0 && "$MQ_Y" == 0 && "$N_LAYERS" == "$L0" ]] \
    && pass "canvas (default FLOAT): a 5x7 floating selection at 0,0 on the current layer, no new layer" || fail "canvas float: $(dd_s)"
screenshot "drag-drop-canvas-float"
park_mouse; key Return; wait_for 0.8 "commit"; dd_read
[[ "$MV_ON" == 0 && "$H_N" == $(( H0 + 1 )) ]] && pass "Enter commits the float as one undo step" || fail "float commit: $(dd_s) (history was $H0)"

L0=$N_LAYERS
dd_layers_xy && dd_drop_at "$DD_DIR/pic.png" "$DX" "$DY"
[[ "$N_LAYERS" == $(( L0 + 1 )) && "$MV_ON" == 0 ]] && pass "layer panel (default NEW LAYER): one more layer" || fail "layer panel new layer: $(dd_s) (layers were $L0)"

if dd_bin_xy 1; then
    # (opening the project above emptied the bins) - an empty bin under the pointer takes it,
    # then a drop on that now-full bin goes to the first free one
    dd_drop_at "$DD_DIR/bin.png" "$DX" "$DY"
    B1=$(dd_bin 1); FREE=""
    for (( b = 2; b <= 40; b++ )); do [[ -z "$(dd_bin $b)" ]] && { FREE=$b; break; }; done
    [[ -n "$B1" ]] && pass "bins (default APPEND): bin 1 holds a brush ($B1)" || fail "bins append (1): $(dd_s)"
    dd_drop_at "$DD_DIR/pic.png" "$DX" "$DY"
    [[ -n "$FREE" && "$(dd_bin 1)" == "$B1" && "$(dd_bin "$FREE")" == 5x7 ]] \
        && pass "bins (default APPEND): dropped on the full bin 1, the first free bin ($FREE) takes the 5x7 brush" || fail "bins append: bin 1 [$B1] free [$FREE] $(dd_s)"
else
    fail "bin 1 not showing ($(dd_line DRAWERL))"
fi

dd_menu_xy; dd_drop_at "$DD_DIR/pic-newwin-menu.png" "$DX" "$DY"
if dd_child "pic-newwin-menu.png"; then pass "menu bar (default NEW WINDOW): a second DRAW opens the file"; else fail "menu bar: no new DRAW with the file"; fi
dd_child_kill "pic-newwin-menu.png"

# --- 2. canvas NEW_LAYER, layers FLOAT, bins DROPPED_BIN -----------------------
dd_relaunch --option DROP_CANVAS=NEW_LAYER --option DROP_LAYER=FLOAT --option DROP_BINS=DROPPED_BIN
L0=$N_LAYERS
dd_canvas_xy; dd_drop_at "$DD_DIR/pic.png" "$DX" "$DY"
[[ "$N_LAYERS" == $(( L0 + 1 )) && "$MV_ON" == 0 ]] && pass "canvas NEW_LAYER: one more layer, nothing floating" || fail "canvas new layer: $(dd_s) (layers were $L0)"

L0=$N_LAYERS
dd_layers_xy && dd_drop_at "$DD_DIR/pic.png" "$DX" "$DY"
[[ "$MV_ON" == -1 && "$MQ_W" == 5 && "$MQ_H" == 7 && "$N_LAYERS" == "$L0" ]] && pass "layer panel FLOAT: a floating selection, no new layer" || fail "layer panel float: $(dd_s)"
park_mouse; key Return; wait_for 0.8 "commit"

if dd_bin_xy 1; then
    B1=$(dd_bin 1)
    dd_drop_at "$DD_DIR/bin.png" "$DX" "$DY"
    [[ -n "$B1" && "$B1" != 6x4 && "$(dd_bin 1)" == 6x4 ]] && pass "bins DROPPED_BIN: the 6x4 brush replaces bin 1's ($B1)" || fail "bins dropped-bin: bin 1 was [$B1] $(dd_s)"
else
    fail "bin 1 not showing ($(dd_line DRAWERL))"
fi

# --- 3. canvas + menu bar CURRENT_WINDOW --------------------------------------
dd_relaunch --option DROP_CANVAS=CURRENT_WINDOW --option DROP_MENUBAR=CURRENT_WINDOW
dd_canvas_xy; dd_drop_at "$DD_DIR/doc.png" "$DX" "$DY"
[[ "$CV_W" == 40 && "$CV_H" == 30 && "$MV_ON" == 0 ]] && pass "canvas CURRENT_WINDOW: the picture is the document now (40x30)" || fail "canvas open here: $(dd_s)"
dd_menu_xy; dd_drop_at "$DD_DIR/menu.png" "$DX" "$DY"
[[ "$CV_W" == 24 && "$CV_H" == 20 ]] && pass "menu bar CURRENT_WINDOW: the picture is the document now (24x20)" || fail "menu bar open here: $(dd_s)"
if dd_child "menu.png"; then fail "menu bar CURRENT_WINDOW also started a new DRAW"; dd_child_kill "menu.png"; fi

# --- 4. canvas NEW_WINDOW -------------------------------------------------------
dd_relaunch --option DROP_CANVAS=NEW_WINDOW
W0=$CV_W
dd_canvas_xy; dd_drop_at "$DD_DIR/pic-newwin-canvas.png" "$DX" "$DY"
if dd_child "pic-newwin-canvas.png"; then pass "canvas NEW_WINDOW: a second DRAW opens the file"; else fail "canvas new window: no new DRAW with the file"; fi
[[ "$CV_W" == "$W0" && "$MV_ON" == 0 ]] && pass "canvas NEW_WINDOW: this document untouched" || fail "canvas new window changed this one: $(dd_s)"
dd_child_kill "pic-newwin-canvas.png"

rm -f "$DK_DUMP.drop"
rm -rf "$DD_DIR"
draw_quit
DRAW_EXTRA_ARGS=""
# (no relaunch: the runner starts every test on a fresh DRAW)
info "=== Drag + Drop settings: done ==="
