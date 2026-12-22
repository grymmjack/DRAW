#!/bin/bash
# =============================================================================
# code-view-settings.sh — QA test: the QB64 SOURCE CODE panel's font (Rick 2026-12-22: "a
# setting in code for source code panel font and a button to open the settings, and scroll
# to that").
#   1. View > QB64 SOURCE CODE: the panel, 6 buttons (SETTINGS last), QB64's 8x8 font, rows 10 high
#   2. the right-click menu's Settings... opens Settings > CODE scrolled to QB64 SOURCE CODE
#      PANEL (its FONT control in view); Esc
#   3. the SETTINGS button opens the same place; FONT: FILE shows FONT FILE + SIZE rows, 8X16
#      hides them; Enter = OK: the panel draws in the 8x16 font, rows 18 high, saved
# (one OK per test: after an OK that applied a change the viewport is resized in QA - SCR
# 958 -> ~742, even for a value set to what it was - so later clicks would miss. The FILE font:
# code-view-font-file.sh.)
# Dump: CODEVF font cellW cellH fromFile proportional row1W row1Len; CODEV ... rowH ...; the .settings dump (SETTINGS tab
# scrollY sectionY section, SETTMB boxes, SETUXV values).
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE DRAW_STRING_PANEL=FALSE
# QA-DISPLAY-SCALE: 2
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/settings-ux-lib.sh"

D="$DK_DUMP"
DP_CODEVIEW=$(awk '$1=="CONST" && $2=="DP_CODEVIEW" {print $4; exit}' "$DRAW_ROOT/GUI/DOCK.BI")
TAB_CODE=$(awk '$1=="CONST" && $2=="SETTINGS_TAB_CODE" {print $4; exit}' "$DRAW_ROOT/GUI/SETTINGS.BI")
FONT="$DRAW_ROOT/ASSETS/FONTS/RETRO/Bescii-Mono.ttf"
su_init CODE "$TAB_CODE"
cv_read() { dk_settle; read -r _ C_VIS C_X C_Y C_W C_H C_RH C_RF C_RA C_SC C_NL C_FS C_LY C_LH C_BY C_HOV <<< "$(grep -m1 '^CODEV ' "$D")"
            read -r _ F_H F_W F_CH F_OWN F_PROP F_PW F_PL <<< "$(grep -m1 '^CODEVF ' "$D")"; }
surf() { read -r _ _ S_ON S_K S_VX S_VY S_VW S_VH S_UW S_UH S_RDY <<< "$(grep "^PSURF $1 " "$D")"; }
vx() { surf "$DP_CODEVIEW"; if [[ "$S_ON" == -1 && "$S_UW" -gt 0 ]]; then echo $(( S_VX + ($1 - S_VX) * S_VW / S_UW )); else echo "$1"; fi; }
vy() { surf "$DP_CODEVIEW"; if [[ "$S_ON" == -1 && "$S_UH" -gt 0 ]]; then echo $(( S_VY + ($1 - S_VY) * S_VH / S_UH )); else echo "$1"; fi; }
# Settings opened by the panel (CLICK = a command that opens it): the CODE tab, the section in view
in_section() {
    rm -f "$SU_DUMPF.settings"
    "$@"; wait_for 1.5 "Settings"
    WANT="^SETTMB " su_read
    local sec sy cy1 cy2
    read -r _ _ SC_Y sy sec <<< "$(grep -m1 '^SETTINGS ' <<< "$S")"
    read -r _ cy1 cy2 <<< "$(grep -m1 '^SETCLIP ' <<< "$S")"
    if [[ "$SU_TAB" == "$TAB_CODE" ]] && su_box CODE_VIEW_FONT; then
        pass "$1: Settings > CODE (tab $SU_TAB), scrolled $SC_Y px to '$sec': its FONT control in view at y $BY"
    else
        fail "$1: tab '$SU_TAB' (want $TAB_CODE), FONT box '$BX' [$(grep -m1 '^SETTINGS ' <<< "$S")] [$(grep '^SETTMB' <<< "$S" | cut -d' ' -f2 | tr '\n' ' ')]"
    fi
}
seg() { # N (0-based of 4): click that button of the FONT control
    su_box CODE_VIEW_FONT || { fail "no FONT control"; return 1; }
    su_click $(( BX + BW * (2 * $1 + 1) / 8 )) $(( BY + BH / 2 ))
}
open_btn() { local bx by bw; read -r _ _ bx by bw <<< "$(grep -m1 '^CODEVB 6 ' "$D")"; click "$(vx $(( bx + bw / 2 )))" "$(vy $(( by + 6 )))"; }
open_menu() {
    cv_read
    # (onto the panel first, as a hand does: the frames after a dialog drop the mouse's
    # first events - MOUSE_handle_suppress_frames% - so a right-click with no move before it is lost)
    hover "$(vx $(( C_X + 30 )))" "$(vy $(( C_LY + 4 )))"; wait_for 0.4 "onto the panel"
    right_click "$(vx $(( C_X + 40 )))" "$(vy $(( C_LY + 4 )))"; wait_for 0.6 "the menu"; dk_settle
    read -r _ M_OPEN M_PANEL _ M_X M_Y M_W M_N <<< "$(grep -m1 '^DMENU ' "$D")"
    if dk_menu_has 9208; then dk_pick 9208 "Settings..."; else info "no Settings... row: [$(grep '^DMENU' "$D" | tr '\n' '|')]"; fi
}

pcmd() { dk_park; key question; wait_for 1.0 "command palette"; type_text "$1"; wait_for 0.8 "filtered"; key Return; wait_for 1.0 "$1"; dk_park; dk_settle; }

info "=== CODE MODE: the panel's font setting ==="
dk_begin
# (turned on as a hand does - View > QB64 SOURCE CODE -, not by --option: Settings' OK puts the
# workspace back, and a panel only an --option showed is not in it)
pcmd "qb64 source code panel"
[[ -s "$FONT" ]] || fail "no test font at $FONT"

# --- 1. the panel ---------------------------------------------------------------------------
cv_read
(( $(grep -c '^CODEVB ' "$D") == 6 )) && pass "6 buttons (SETTINGS last)" || fail "$(grep -c '^CODEVB ' "$D") buttons"
(( F_H == 8 && F_W == 8 && F_CH == 8 && F_OWN == 0 && C_RH == 10 )) && pass "QB64's 8x8 font, rows 10 high" || fail "font '$F_H $F_W $F_CH $F_OWN', rowH $C_RH"

# --- 2. the right-click menu ---------------------------------------------------------------------
in_section open_menu
screenshot "code-view-settings-menu"
key Escape; wait_for 1.0 "Settings closed (nothing changed)"

# --- 3. the SETTINGS button, 8X16 ---------------------------------------------------------------
in_section open_btn
seg 3
[[ "$(su_v CODE_VIEW_FONT)" == 0 ]] && su_box CODE_VIEW_FONT_FILE && su_box CODE_VIEW_FONT_SIZE && pass "FILE: the FONT FILE and SIZE rows show" || fail "FILE: '$(su_v CODE_VIEW_FONT)' [$(grep '^SETTMB' <<< "$S" | cut -d' ' -f2 | tr '\n' ' ')]"
seg 2
[[ "$(su_v CODE_VIEW_FONT)" == 16 ]] && pass "FONT 8X16" || fail "FONT after 8X16: '$(su_v CODE_VIEW_FONT)'"
su_box CODE_VIEW_FONT_FILE && fail "a FONT FILE row with 8X16" || pass "no FONT FILE row with 8X16"
screenshot "code-view-settings"
su_blur; park_mouse; key Return; wait_for 1.5 "OK"
[[ "$(su_dlg)" == "DLG 1"* ]] && { fail "Enter did not close Settings"; key Escape; wait_for 1.0 "closed"; }
cv_read
(( F_H == 16 && F_W == 8 && F_CH == 16 && F_OWN == 0 && C_RH == 18 )) && pass "the panel draws in QB64's 8x16: rows 18 high" || fail "after 8X16: font '$F_H $F_W $F_CH $F_OWN', rowH $C_RH"
cfg_has '^CODE_VIEW_FONT=16' && pass "the config: CODE_VIEW_FONT=16" || fail "the config has '$(cfgv CODE_VIEW_FONT)'"
