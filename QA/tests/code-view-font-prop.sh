#!/bin/bash
# =============================================================================
# code-view-font-prop.sh — QA test: the QB64 SOURCE CODE panel's font file with its own spacing
# (Rick 2026-12-22: "for the font, it's not MONOSPACE or something - can we make that an option?
# it has strange spaces between the characters" - a proportional font loaded MONOSPACE gets
# every character the widest one's cell).
#   1. a line drawn: its row in the panel (QB64's 8x8: the row as wide as its characters x 8)
#   2. Settings (the panel's SETTINGS button): FILE, Minecraftia (a proportional TTF), SIZE 16,
#      MONOSPACED unticked; Enter = OK: the font is proportional (_FONTWIDTH 0), the first row
#      measures narrower than its characters x the widest one's width, the config has
#      CODE_VIEW_FONT_MONO=FALSE
# Dump: CODEVF font cellW cellH fromFile proportional row1W row1Len; the .settings dump.
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE DRAW_STRING_PANEL=FALSE ANTIALIAS=FALSE
# QA-DISPLAY-SCALE: 2
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/settings-ux-lib.sh"

D="$DK_DUMP"
DP_CODEVIEW=$(awk '$1=="CONST" && $2=="DP_CODEVIEW" {print $4; exit}' "$DRAW_ROOT/GUI/DOCK.BI")
TAB_CODE=$(awk '$1=="CONST" && $2=="SETTINGS_TAB_CODE" {print $4; exit}' "$DRAW_ROOT/GUI/SETTINGS.BI")
FONT="$(dk_native "$DRAW_ROOT/ASSETS/FONTS/ARCADE + GAMES/Minecraftia.ttf")"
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
pcmd() { dk_park; key question; wait_for 1.0 "command palette"; type_text "$1"; wait_for 0.8 "filtered"; key Return; wait_for 1.0 "$1"; dk_park; dk_settle; }

info "=== CODE MODE: the panel's font with its own spacing ==="
dk_begin
pcmd "qb64 source code panel"
[[ -s "$FONT" ]] || fail "no test font at $FONT"

# --- 1. a row ---------------------------------------------------------------------------------
canvas_focus l; wait_for 0.3 "line tool"
drag $(( CANVAS_CX - 40 )) "$CANVAS_CY" $(( CANVAS_CX + 40 )) $(( CANVAS_CY + 10 )); wait_for 0.5 "a line"; dk_park
cv_read
(( F_PROP == 0 && F_PL > 10 && F_PW == F_PL * 8 )) && pass "QB64's 8x8: the first row ($F_PL characters) is $F_PW px - 8 each" || fail "8x8: '$F_H $F_W $F_CH $F_OWN $F_PROP $F_PW $F_PL'"

# --- 2. a font file with its own spacing --------------------------------------------------------
in_section open_btn
seg 3
su_type CODE_VIEW_FONT_FILE "$FONT"
for _ in $(seq 1 15); do [[ "$(su_v CODE_VIEW_FONT_FILE)" == "$FONT" ]] && break; wait_real 0.2 "the long path typed"; done
[[ "$(su_v CODE_VIEW_FONT_FILE)" == "$FONT" ]] && pass "the font file typed in" || fail "FONT FILE: '$(su_v CODE_VIEW_FONT_FILE)'"
su_type CODE_VIEW_FONT_SIZE 16
if su_show CODE_VIEW_FONT_MONO; then
    [[ "$(su_v CODE_VIEW_FONT_MONO)" =~ ^(TRUE|1|-1)$ ]] && pass "MONOSPACED: ticked at first" || fail "MONOSPACED at first: '$(su_v CODE_VIEW_FONT_MONO)'"
    su_click $(( BX + BH / 2 )) $(( BY + BH / 2 ))
    [[ "$(su_v CODE_VIEW_FONT_MONO)" =~ ^(FALSE|0)$ ]] && pass "MONOSPACED: unticked" || fail "MONOSPACED after a click: '$(su_v CODE_VIEW_FONT_MONO)'"
else
    fail "no MONOSPACED box [$(grep '^SETTMB' <<< "$S" | cut -d' ' -f2 | tr '\n' ' ')]"
fi
screenshot "code-view-font-prop-settings"
su_blur; park_mouse; key Return; wait_for 1.5 "OK"
[[ "$(su_dlg)" == "DLG 1"* ]] && { fail "Enter did not close Settings"; key Escape; wait_for 1.0 "closed"; }
cv_read
info "after OK: CODEVF $F_H $F_W $F_CH $F_OWN $F_PROP $F_PW $F_PL, rowH $C_RH"
(( F_OWN != 0 && F_PROP != 0 )) && pass "the panel's font is the file, with its own spacing (no one character width)" || fail "font '$F_H $F_W $F_CH $F_OWN' proportional '$F_PROP'"
(( F_PL > 10 && F_PW > 0 && F_PW < F_PL * F_W )) && pass "the first row measures $F_PW px for $F_PL characters - under $F_PL x $F_W (the widest one): no gaps" || fail "the first row: $F_PW px, $F_PL characters, widest $F_W"
cfg_has '^CODE_VIEW_FONT_MONO=FALSE' && pass "the config: CODE_VIEW_FONT_MONO=FALSE" || fail "the config: CODE_VIEW_FONT_MONO='$(cfgv CODE_VIEW_FONT_MONO)'"
screenshot "code-view-font-prop"
assert_no_crash
info "=== the panel's font with its own spacing: done ==="
