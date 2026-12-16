#!/bin/bash
# =============================================================================
# dock-fill-colormixer.sh — QA test: the Color Mixer panel docked fills its slot -
# the slot's width beside the layers, spare height alone in a column, and its
# natural size floating again. Steps: QA/dock-fill-lib.sh.
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt LAYER_PANEL_WIDTH=300 COLOR_MIXER_VISIBLE=1
# QA-DISPLAY-SCALE: 2   (sizes as DRAW draws them at DISPLAY_SCALE 2 - a Retina Mac run pins 1 until QB64-PE #789, and skips it)
# =============================================================================
source "$DRAW_ROOT/QA/dock-fill-lib.sh"
df_run colormixer 1
