#!/bin/bash
# =============================================================================
# textmode-panel-tips.sh — QA test: the TEXTMODE panel's tooltips name each
# control's key (TXP-TIP, Rick 2026-12-12: "for every button or function that has a
# supporting hotkey shortcut, that should show up as tooltips").
# GUI/TEXTMODE-PANEL TXP_k$ (a TEXTMODE key slot, live) / TXP_act_key$ (a DRAW
# action's key, added on hover when the tip names none). Before: START / END BLOCK and
# FG / BG had a fixed "ALT+B" / "ALT+X", SWAP / the palette / the F-keys / EXPORT
# SELECTION / CHAR MAP named no key.
# Also found: TXP_TIP_BASE 39200 / TMB_TIP_BASE 39000 + the control = past 32767, a negative
# INTEGER, so TOOLTIP_update took it for "no tip" - neither tipped at all (now 7000 / 6000).
# Dump: TIP active source idx |text (lines joined by " / "); TXP / TXPC as textmode-panel.sh.
# QA-TIMEOUT: 200
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=FALSE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_PANEL=TRUE TEXTMODE_PANEL_OPEN=GRID,COLORS,KEYS,BLOCK ANTIALIAS=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"

DP_TEXTMODE=$(awk '$1=="CONST" && $2=="DP_TEXTMODE" {print $4; exit}' "$DRAW_ROOT/GUI/DOCK.BI")
txp_read() { dk_settle; read -r _ T_VIS T_X T_Y T_W T_H T_SC T_CH T_VY T_VH T_COLS T_HOV T_OPEN <<< "$(grep -m1 '^TXP ' "$DK_DUMP")"; T_OPEN=${T_OPEN#|}; }
surf() { read -r _ _ S_ON S_K S_VX S_VY S_VW S_VH S_UW S_UH S_RDY <<< "$(grep "^PSURF $1 " "$DK_DUMP")"; }
vx() { surf "$DP_TEXTMODE"; if [[ "$S_ON" == -1 && "$S_UW" -gt 0 ]]; then echo $(( S_VX + ($1 - S_VX) * S_VW / S_UW )); else echo "$1"; fi; }
vy() { surf "$DP_TEXTMODE"; if [[ "$S_ON" == -1 && "$S_UH" -gt 0 ]]; then echo $(( S_VY + ($1 - S_VY) * S_VH / S_UH )); else echo "$1"; fi; }
txc() { # CODE: C_X C_Y C_W C_H C_VIS (units)
    local l; l=$(awk -v c="$1" '$1=="TXPC" && $11==c {print; exit}' "$DK_DUMP")
    [[ -n "$l" ]] || return 1
    read -r _ _ C_X C_Y C_W C_H C_VIS _ <<< "$l"
}
txp_in_view() { # CODE: scroll the control into view -> PX PY (viewport)
    txp_read
    txc "$1" || return 1
    local n=0 dir
    while [[ "$C_VIS" != -1 && $n -lt 30 ]]; do
        if (( C_Y > T_VY )); then dir=down; else dir=up; fi
        "scroll_$dir" "$(vx $(( T_X + T_W / 2 )))" "$(vy $(( T_VY + T_VH / 2 )))"; sleep 0.25; txp_read; txc "$1"; n=$(( n + 1 ))
    done
    [[ "$C_VIS" == -1 ]] || return 1
    PX=$(vx $(( C_X + C_W / 2 ))); PY=$(vy $(( C_Y + C_H / 2 )))
}
tip_of() { # CODE -> TIP_TXT (the tooltip resting on it)
    TIP_TXT=""
    if ! txp_in_view "$1"; then fail "control $1 not in the panel / not in view"; return 1; fi
    dk_park; wait_for 0.3 "off"
    hover "$PX" "$PY"; wait_for 0.3 "rest"; hover $(( PX + 1 )) "$PY"; wait_for 2.0 "tooltip delay"; dk_settle
    TIP_RAW="$(grep -m1 "^TIP " "$DK_DUMP")"; TIP_TXT=$(sed -n 's/^[^|]*|//p' <<< "$TIP_RAW")
}
tip_has() { # CODE NEEDLE WHAT
    tip_of "$1" || return
    [[ "$TIP_TXT" == *"$2"* ]] && pass "$3: \"$TIP_TXT\"" || fail "$3: no '$2' in \"$TIP_TXT\" [$TIP_RAW] at $PX,$PY (TXP hover $(awk '$1=="TXP" {print $12}' "$DK_DUMP"))"
}

info "=== TEXTMODE panel tooltips name the keys ==="
dk_begin
key t; wait_for 0.6 "text tool"; dk_park; dk_settle
l=$(grep -m1 '^TMBC 1 ' "$DK_DUMP"); read -r _ _ bx by bw <<< "$l"
# the Text bar's TEXTMODE controls tip too (their ids were 39000+ - past an INTEGER, so
# negative, and the tooltip took them for none; the panel's were 39200+)
if [[ -n "$l" ]]; then
    dk_park; wait_for 0.3 "off"; hover $(( bx + bw / 2 )) $(( by + 6 )); wait_for 0.3 "rest"; hover $(( bx + bw / 2 + 1 )) $(( by + 6 )); wait_for 2.0 "tooltip delay"; dk_settle
    TIP_RAW=$(grep -m1 '^TIP ' "$DK_DUMP"); TIP_TXT=$(sed -n 's/^[^|]*|//p' <<< "$TIP_RAW")
    [[ "$TIP_TXT" == "TEXTMODE /"* ]] && pass "the Text bar's TEXTMODE button tips: \"$TIP_TXT\"" || fail "the Text bar's TEXTMODE button: [$TIP_RAW]"
fi
[[ -n "$l" ]] && { click $(( bx + bw / 2 )) $(( by + 6 )); wait_for 0.6 "TEXTMODE on"; dk_park; dk_settle; } || fail "no TEXTMODE toggle on the Text bar"
read -r _ CR_X CR_Y _ <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"
click $(( CR_X + 2 )) $(( CR_Y + 2 )); wait_for 0.8 "a TEXTMODE layer"; dk_park; dk_settle
grep -q '^TMG ' "$DK_DUMP" && pass "a TEXTMODE layer is being edited" || { fail "no TEXTMODE layer"; exit 0; }
txp_read
(( T_VIS != 0 )) || { fail "no TEXTMODE panel"; exit 0; }

# slot keys (TXP_k$)
tip_has BLOCK "(ALT+B)" "START BLOCK names its key"
tip_has COPY "(CTRL+C)" "COPY names its key"
tip_has FGBG "(ALT+X)" "FG / BG names its key"
tip_has SWAP "(ALT+X)" "SWAP names its key"
tip_has PAL3 "(CTRL+3)" "palette 3: Ctrl+3 for FG"
tip_has PAL3 "(ALT+3)" "palette 3: Alt+3 for BG"
tip_has PAL11 "(CTRL+3 TWICE)" "palette 11: Ctrl+3 twice"
tip_has FKEY3 "(F3)" "F3 names its key"
tip_has ROWINS "(ALT+UP)" "+ ROW names its key"
# a DRAW action's key, added on hover (TXP_act_key$): Ctrl+M is off while text is edited
tip_of CHARMAP
[[ -n "$TIP_TXT" && "$TIP_TXT" != *"CTRL+M"* ]] && pass "CHAR MAP while editing: no Ctrl+M (it does not work there): \"$TIP_TXT\"" || fail "CHAR MAP while editing: \"$TIP_TXT\""
screenshot "textmode-panel-tip"
assert_no_crash
