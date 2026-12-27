#!/bin/bash
# =============================================================================
# textbar-dropdown-outside-click.sh — QA test: the Text bar's font list closes
# on a click outside it (Rick 2026-12-07: "font dropdown stays open even when
# click on canvas to give focus, etc.").
#  1 Text tool, no text layer: open the font list, click the canvas -> closed.
#  2 a text layer being edited: open the list, click the canvas -> closed.
#  3 TEXTMODE on (the TEXTMODE layer owns canvas presses): the same.
# Dump: TEXTBAR visible x y w h topbarH fontBtnX fontBtnW; POPUP kind x y w h.
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE TEXTMODE_ANSI_FG=-1 TEXTMODE_ANSI_BG=-1 TEXTMODE_PETSCII_FG=-1 TEXTMODE_PETSCII_BG=-1
# =============================================================================
source "$DRAW_ROOT/QA/popup-lib.sh"
info "=== Text bar dropdowns close on an outside click ==="
dk_begin

key t; wait_for 0.6 "text tool"; dk_park; dk_settle
read -r _ T_ON T_X T_Y T_W T_H T_TOP T_FX T_FW _ <<< "$(grep -m1 '^TEXTBAR ' "$DK_DUMP")"
read -r _ CR_X CR_Y CR_W CR_H <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"
CX=$(( CR_X + CR_W / 2 )); CY=$(( CR_Y + CR_H / 2 ))
info "text bar on=$T_ON font button x $T_FX w $T_FW; canvas click at $CX,$CY"

open_list() { # LABEL - click the font button, the list must open
    click $(( T_FX + T_FW / 2 )) $(( T_Y + 6 )); wait_for 0.8 "font list"; dk_settle
    if popup_rect textbar; then return 0; fi
    fail "$1: the font list did not open ($(grep '^POPUP' "$DK_DUMP" | tr '\n' ' '))"; return 1
}
closed_after_canvas_click() { # LABEL X Y
    click "$2" "$3"; wait_for 0.8 "canvas click"; dk_settle
    if popup_rect textbar; then
        fail "$1: the list is still open after a click at $2,$3"
        screenshot "textbar-dd-$1-stuck"; key Escape; dk_settle
    else
        pass "$1: a click outside closes the list"
    fi
}

if [[ -z "$T_FW" || "$T_FW" == 0 ]]; then
    fail "no font button in TEXTBAR ($(grep -m1 '^TEXTBAR ' "$DK_DUMP"))"
else
    # 1 no text layer yet
    open_list "no layer" && closed_after_canvas_click "no-layer" "$CX" "$CY"
    key Escape; dk_settle
    # 1b a font folder's flyout open, the pointer resting on its invisible half
    # row (the phantom: hover there keeps it open) - then a canvas click
    if open_list "folder"; then
        LX=$PX; LY=$PY; LW=$PW
        click $(( LX + LW / 2 )) $(( LY + 7 )); wait_for 0.6 "first row"; dk_settle
        mapfile -t PL < <(grep '^POPUP textbar' "$DK_DUMP")
        if (( ${#PL[@]} >= 2 )); then
            read -r _ _ FX FY FW FH <<< "${PL[1]}"
            info "folder flyout at $FX,$FY ${FW}x$FH"
            # the samples fill in over a few frames: at rest the list is as wide as when the mouse moves on
            wait_for 1.0 "samples"; dk_settle; read -r _ _ FX FY FW FH <<< "$(grep '^POPUP textbar' "$DK_DUMP" | sed -n 2p)"
            snap_region $(( FX )) $(( FY + 1 )) $(( FW + 60 )) $(( FH - 2 )) "samples-rest"; A="$SNAP_RESULT"
            hover $(( LX + LW / 2 + 3 )) $(( LY + 8 )); wait_for 0.5 "a nudge"; dk_settle; W2=$(grep '^POPUP textbar' "$DK_DUMP" | sed -n 2p | cut -d' ' -f5)
            snap_region $(( FX )) $(( FY + 1 )) $(( FW + 60 )) $(( FH - 2 )) "samples-nudge"
            [[ "$W2" == "$FW" ]] && pass "the font samples' list has its width at rest ($FW)" || fail "at rest $FW wide, $W2 after the mouse moved"
            assert_regions_same "$A" "$SNAP_RESULT" "and all its samples"
            hover $(( FX + FW / 2 )) $(( FY - 3 )); wait_for 0.4 "phantom row"
            closed_after_canvas_click "folder-phantom" "$CX" "$CY"
        else
            info "the first row is not a folder here (${#PL[@]} popup boxes) - folder case skipped"
            key Escape; dk_settle
        fi
    fi
    key Escape; dk_settle
    # 2 a text layer being edited (the first click made it; type into it)
    click "$CX" "$CY"; wait_for 0.6 "text layer"; type_text "ABC"; dk_settle
    open_list "editing" && closed_after_canvas_click "editing" $(( CX + 40 )) $(( CY + 30 ))
    # the canvas click still reached the tool: the list closing does not eat it twice
    key Escape; dk_settle; key Escape; dk_settle
    # 3 TEXTMODE
    l=$(grep -m1 '^TMBC 1 ' "$DK_DUMP")
    if [[ -z "$l" ]]; then fail "textmode: no [TEXTMODE] control in the dump"; else
        read -r _ _ x y w _ <<< "$l"; click $(( x + w / 2 )) $(( y + 6 )); wait_for 0.6 "textmode on"; dk_park; dk_settle
        read -r _ CR_X CR_Y CR_W CR_H <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"
        CX=$(( CR_X + CR_W / 2 )); CY=$(( CR_Y + CR_H / 2 ))
        click $(( CX - 60 )) $(( CY - 40 )); wait_for 0.6 "textmode layer"; dk_settle
        read -r _ TM_ON _ _ _ _ _ _ TM_SLOT _ <<< "$(grep -m1 '^TMB ' "$DK_DUMP")"
        info "textmode: on=$TM_ON editing slot $TM_SLOT"
        open_list "textmode" && closed_after_canvas_click "textmode" $(( CX + 20 )) $(( CY + 20 ))
        key Escape; dk_settle
    fi
fi

assert_window_exists
info "=== Text bar dropdown outside click done ==="
