#!/bin/bash
# =============================================================================
# code-view-font-file.sh — QA test: the QB64 SOURCE CODE panel's font from a file (Rick 2026-12-22: "a
# setting in code for source code panel font and a button to open the settings, and scroll
# to that").
#   1. View > QB64 SOURCE CODE: QB64's 8x8 font
#   2. its SETTINGS button: FONT FILE, a TTF typed in (ASSETS/FONTS/RETRO/Bescii-Mono.ttf), SIZE
#      20; Enter = OK: the panel draws in that font (monospaced: its cell), rows its height + 2;
#      the config has CODE_VIEW_FONT=FILE + the file + 20
# (Settings opened by the button, one OK: see code-view-settings.sh)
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
FONT="$(dk_native "$DRAW_ROOT/ASSETS/FONTS/RETRO/Bescii-Mono.ttf")"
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
(( F_H == 8 && F_W == 8 && F_CH == 8 && F_OWN == 0 && C_RH == 10 )) && pass "QB64's 8x8 font, rows 10 high" || fail "font '$F_H $F_W $F_CH $F_OWN', rowH $C_RH"

# --- 2. FILE ---------------------------------------------------------------------------------------
in_section open_btn
seg 3
su_type CODE_VIEW_FONT_FILE "$FONT"
[[ "$(su_v CODE_VIEW_FONT_FILE)" == "$FONT" ]] && pass "the font file typed in" || fail "FONT FILE: '$(su_v CODE_VIEW_FONT_FILE)'"
su_type CODE_VIEW_FONT_SIZE 20
[[ "$(su_v CODE_VIEW_FONT_SIZE)" == 20 ]] && pass "SIZE 20" || fail "SIZE: '$(su_v CODE_VIEW_FONT_SIZE)'"
su_blur; park_mouse; key Return; wait_for 1.5 "OK"
[[ "$(su_dlg)" == "DLG 1"* ]] && { fail "Enter did not close Settings"; key Escape; wait_for 1.0 "closed"; }
cv_read
(( F_OWN != 0 && F_CH > 10 && C_RH == F_CH + 2 )) && pass "the panel draws in the file's font: cell ${F_W}x$F_CH, rows $C_RH high" || fail "after OK: font '$F_H $F_W $F_CH $F_OWN', rowH $C_RH"
cfg_has '^CODE_VIEW_FONT=FILE' && cfg_has "^CODE_VIEW_FONT_FILE=$FONT" && cfg_has '^CODE_VIEW_FONT_SIZE=20' && pass "the config: FILE, the file, 20" || fail "the config: '$(cfgv CODE_VIEW_FONT)' '$(cfgv CODE_VIEW_FONT_FILE)' '$(cfgv CODE_VIEW_FONT_SIZE)'"
screenshot "code-view-font-file"
