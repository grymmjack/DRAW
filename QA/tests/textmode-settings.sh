#!/bin/bash
# =============================================================================
# textmode-settings.sh — QA test: Settings > TEXTMODE (Rick 2026-12-07) and
# the defaults it holds.
#
#   1 the run's cfg turns the defaults on (char grid, 9PX, SAUCE author /
#     group, ANSI FG 14 on BG 1): [TEXTMODE] on shows the character grid and
#     sets 9PX; a new layer has 9 px cells, FG 14 / BG 1 and the SAUCE
#     author + group
#   2 TEXTMODE: Settings... (the command palette): Settings on its TEXTMODE
#     tab, showing those values (SETTM); a click on a PETSCII FG swatch and
#     on SNAP TO CHARACTER GRID changes them; the editor row's [X] deletes
#     the editor; Escape closes with nothing kept
#
# Dump: SETCLIP top bottom (the tab's rows in view: st_show scrolls a box into them);
# TMB on kind canvas fontSel ice nine ...; TMG slot cols rows cw ch ...;
# TMK fg bg; TMSA |KEY=VALUE|...; CHARGRID w h show; <dump>.settings:
# SETTINGS tab ..., SETTM author|group|charmap pages grid snap nine bgmode altfkeys|
# aFg aBg pFg pBg|editors, SETTMB key x y w h (viewport px).
# QA-TIMEOUT: 180
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_CHAR_GRID=TRUE TEXTMODE_9PX=TRUE TEXTMODE_SAUCE_AUTHOR=RICK TEXTMODE_SAUCE_GROUP=QA TEXTMODE_ANSI_FG=14 TEXTMODE_ANSI_BG=1 TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_PETSCII_FG=-1 TEXTMODE_PETSCII_BG=-1
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
source "$DRAW_ROOT/QA/dock-lib.sh"

info "=== TEXTMODE: Settings tab + defaults ==="

tm_ctl() { local l x y w; l=$(grep -m1 "^TMBC $1 " "$DK_DUMP"); CX=""; [[ -n "$l" ]] || return 1; read -r _ _ x y w <<< "$l"; CX=$(( x + w / 2 )); CY=$(( y + 6 )); }
tm_read() {
    read -r _ TM_ON _ _ _ _ TM_NINE _ TM_SLOT _ <<< "$(grep -m1 '^TMB ' "$DK_DUMP")"
    read -r _ _ _ _ G_CW _ <<< "$(grep -m1 '^TMG ' "$DK_DUMP")"
    read -r _ K_FG K_BG _ <<< "$(grep -m1 '^TMK ' "$DK_DUMP")"
    read -r _ _ _ CG_SHOW _ <<< "$(grep -m1 '^CHARGRID ' "$DK_DUMP")"
}
st_cmd() {
    park_mouse; key question; wait_for 1.0 "Command palette"
    type_text "$1"; wait_for 0.4 "Filtered"; key Return; wait_for 1.5 "$1"
}
st_read() { # the .settings dump: S_TAB, SETTM fields, the boxes
    local i S2
    for i in 1 2 3 4 5 6 7 8 9 10; do # (read until two reads agree: DRAW may be writing the file again mid-read)
        S="$(tr -d '\r' < "$DK_DUMP.settings" 2>/dev/null)"; sleep 0.05
        S2="$(tr -d '\r' < "$DK_DUMP.settings" 2>/dev/null)"
        [[ "$S" == "$S2" ]] && grep -q '^SETTM ' <<< "$S" && break; sleep 0.15
    done
    read -r _ S_TAB _ <<< "$(grep -m1 '^SETTINGS ' <<< "$S")"
    SM="$(grep -m1 '^SETTM ' <<< "$S")"; SM="${SM#SETTM }"
    IFS='|' read -r S_AUTH S_GRP S_BOOLS S_COLS S_EDS <<< "$SM"
}
st_box() { # KEY -> BX BY: the centre of that box of the TEXTMODE tab ("" none)
    local l x y w h; BX=""; BY=""
    l=$(grep -m1 "^SETTMB $1 " <<< "$S") || return 1
    read -r _ _ x y w h <<< "$l"; BX=$(( x + w / 2 )); BY=$(( y + h / 2 ))
}
st_show() { # KEY: scroll the tab until that box is in view (SETCLIP top bottom) -> BX BY
    local i y h top bot
    for i in $(seq 1 40); do
        if ! st_box "$1"; then # (the page dumps only the boxes in view: down until it shows)
            scroll_down "$SX" "$SY"; sleep 0.1; rm -f "$DK_DUMP.settings"; hover $(( SX + 2 )) $(( SY + 2 )); sleep 0.3; st_read; continue
        fi
        read -r _ top bot <<< "$(grep -m1 '^SETCLIP ' <<< "$S")"
        read -r _ _ _ y _ h <<< "$(grep -m1 "^SETTMB $1 " <<< "$S")"
        (( y >= top && y + h <= bot )) && return 0
        if (( y + h > bot )); then scroll_down "$SX" "$SY"; else scroll_up "$SX" "$SY"; fi
        sleep 0.1; rm -f "$DK_DUMP.settings"; hover $(( SX + 2 )) $(( SY + 2 )); sleep 0.3; st_read
    done
    return 1
}

draw_quit; draw_settle
DRAW_EXTRA_ARGS="--option TEXTMODE_EDITORS=ONE|/bin/true"; draw_launch 15; wait_for 1.5 "fresh"; assert_no_crash
dk_begin

# 1 the defaults
key t; wait_for 0.6 "text tool"; dk_park; dk_settle
tm_ctl 1 && { click "$CX" "$CY"; wait_for 0.6 "TEXTMODE on"; dk_park; dk_settle; }
tm_read
[[ "$TM_ON" == -1 ]] && pass "TEXTMODE on" || fail "TEXTMODE not on: $(grep -m1 '^TMB ' "$DK_DUMP")"
[[ "$CG_SHOW" == 1 ]] && pass "TEXTMODE_CHAR_GRID: [TEXTMODE] on shows the character grid" || fail "char grid: $(grep -m1 '^CHARGRID ' "$DK_DUMP")"
[[ "$TM_NINE" == -1 ]] && pass "TEXTMODE_9PX: [TEXTMODE] on sets 9PX" || fail "9PX: $(grep -m1 '^TMB ' "$DK_DUMP")"
read -r _ CR_X CR_Y _ <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"
click $(( CR_X + 20 )) $(( CR_Y + 20 )); wait_for 0.6 "a TEXTMODE layer"; dk_park; dk_settle
tm_read
(( TM_SLOT > 0 )) && pass "a TEXTMODE layer (slot $TM_SLOT)" || fail "no TEXTMODE layer: $(grep -m1 '^TMB ' "$DK_DUMP")"
[[ "$G_CW" == 9 ]] && pass "... 9 px cells" || fail "cell width '$G_CW' (want 9): $(grep -m1 '^TMG ' "$DK_DUMP")"
[[ "$K_FG $K_BG" == "14 1" ]] && pass "... FG 14 on BG 1 (TEXTMODE_ANSI_FG / _BG)" || fail "colours: TMK [$K_FG $K_BG] (want 14 1)"
SA=$(grep -m1 '^TMSA ' "$DK_DUMP")
[[ "$SA|" == *"|AUTHOR=RICK|"* && "$SA|" == *"|GROUP=QA|"* ]] && pass "... SAUCE author RICK, group QA" || fail "SAUCE: $SA"
key Escape; wait_for 0.5 "editing ended"

# 2 the tab
rm -f "$DK_DUMP.settings"
st_cmd "textmode settings"
st_read
screenshot "textmode-settings-tab"
[[ "$S_TAB" == 11 ]] && pass "TEXTMODE: Settings...: Settings on its TEXTMODE tab" || fail "settings tab: [$(head -3 <<< "$S")]"
[[ "$S_AUTH|$S_GRP|$S_EDS" == "RICK|QA|ONE|/bin/true" ]] && pass "the tab shows the SAUCE + editor values" || fail "SETTM: [$SM]"
read -r B_MAP B_PAGES B_GRID B_SNAP B_NINE B_BGM B_ALTF <<< "$S_BOOLS"
read -r C_AFG C_ABG C_PFG C_PBG <<< "$S_COLS"
[[ "$B_GRID $B_SNAP $B_NINE $B_ALTF $C_AFG $C_ABG" == "-1 0 -1 0 14 1" ]] && pass "... the defaults (grid on, snap off, 9PX on, ALTERNATE FKEYS off, ANSI 14 / 1)" || fail "defaults: [$S_BOOLS] [$S_COLS]"
st_box CHARSNAP && { click "$BX" "$BY"; wait_for 0.5 "snap"; } || fail "no SNAP box"
# the colours are below the fold: scroll the tab (over its AUTHOR row) until the swatch shows
st_box AUTHOR; SY=$BY # (the wheel over the AUTHOR row's label - not over a field it would step)
read -r _ _ SX _ <<< "$(grep -m1 '^SETTMB AUTHOR ' <<< "$S")"; SX=$(( SX - 30 ))
st_show PFG3 && { screenshot "textmode-settings-colors"; click "$BX" "$BY"; wait_for 0.5 "PETSCII FG 3"; } || fail "no PETSCII FG swatch 3 box in view"
st_read
read -r B_MAP B_PAGES B_GRID B_SNAP B_NINE B_BGM B_ALTF <<< "$S_BOOLS"
read -r C_AFG C_ABG C_PFG C_PBG <<< "$S_COLS"
[[ "$C_PFG" == 3 ]] && pass "a click on a PETSCII FG swatch picks it" || fail "PETSCII FG '$C_PFG' (want 3): [$SM]"
[[ "$B_SNAP" == -1 ]] && pass "a click on SNAP TO CHARACTER GRID turns it on" || fail "snap '$B_SNAP': [$SM]"
st_show PFGK && { click "$BX" "$BY"; wait_for 0.5 "KEEP"; rm -f "$DK_DUMP.settings"; hover $(( SX + 2 )) $(( SY + 2 )); wait_for 0.4 "dump"; st_read; read -r _ _ C_PFG _ <<< "$S_COLS"; [[ "$C_PFG" == -1 ]] && pass "KEEP: back to -1 (DRAW's own FG stays)" || fail "KEEP: '$C_PFG'"; }
# PETSCII BG (R4-24): the button group's ECM
st_show BGM2 && { click "$BX" "$BY"; wait_for 0.5 "ECM"; rm -f "$DK_DUMP.settings"; hover $(( SX + 2 )) $(( SY + 2 )); wait_for 0.4 "dump"; st_read; read -r _ _ _ _ _ B_BGM _ <<< "$S_BOOLS"; [[ "$B_BGM" == 2 ]] && pass "PETSCII BG: ECM picked (2)" || fail "PETSCII BG '$B_BGM' (want 2): [$SM]"; } || fail "no PETSCII BG boxes (SETTMB BGM2)"
# the Character Map section (R4-30: moved here from Panels / Text), further down
st_show CMVIS || fail "the Character Map section never came into view"
read -r _ CM_VIS CM_COLS _ <<< "$(grep -m1 '^SETTMCM ' <<< "$S")"
screenshot "textmode-settings-charmap"
# TEXTMODE Keys (R4-68), just above the Character Map: ALTERNATE FKEYS
if st_show ALTFKEYS; then
    click "$BX" "$BY"; wait_for 0.5 "alternate fkeys"
    rm -f "$DK_DUMP.settings"; hover $(( SX + 2 )) $(( SY + 2 )); wait_for 0.4 "dump"; st_read
    read -r _ _ _ _ _ _ B_ALTF <<< "$S_BOOLS"
    [[ "$B_ALTF" == -1 ]] && pass "a click on ALTERNATE FKEYS (CTRL+ALT+SHIFT + FN) turns it on" || fail "alt fkeys '$B_ALTF': [$SM]"
else
    fail "no ALTERNATE FKEYS box (SETTMB ALTFKEYS)"
fi
if st_show CMCOLS && st_box CMVIS; then # (the page dumps the boxes in view: CELLS PER ROW scrolled in)
    pass "TEXTMODE tab: the Character Map section (visible $CM_VIS, $CM_COLS cells a row)"
    st_show CMVIS; click "$BX" "$BY"; wait_for 0.5 "visible"
    rm -f "$DK_DUMP.settings"; hover $(( SX + 2 )) $(( SY + 2 )); wait_for 0.4 "dump"; st_read
    read -r _ CM_VIS2 _ <<< "$(grep -m1 '^SETTMCM ' <<< "$S")"
    [[ "$CM_VIS2" != "$CM_VIS" ]] && pass "... its Visible at Startup box ticks ($CM_VIS -> $CM_VIS2)" || fail "Visible at Startup did not change ($CM_VIS)"
else
    fail "no Character Map section on the TEXTMODE tab: $(grep '^SETTMB CM' <<< "$S" | tr '\n' ' ')"
fi
for _ in 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20; do scroll_up "$SX" "$SY"; sleep 0.05; done
wait_for 0.6 "scrolled back"; rm -f "$DK_DUMP.settings"; hover $(( SX + 2 )) $(( SY + 2 )); wait_for 0.4 "dump"; st_read
st_box ED1DEL && { click "$BX" "$BY"; wait_for 0.5 "delete"; } || fail "no editor [X] box"
st_read
[[ -z "$S_EDS" ]] && pass "the editor row's [X] deletes it" || fail "after [X]: editors [$S_EDS]"
st_box ADD && pass "[ADD] is there" || fail "no [ADD] box"
screenshot "textmode-settings-edited"
key Escape; wait_for 1.0 "closed"
assert_no_crash

# Escape kept nothing: reopened, the editor is still there
rm -f "$DK_DUMP.settings"
st_cmd "textmode settings"
st_read; read -r _ _ _ B_SNAP _ _ B_ALTF <<< "$S_BOOLS"
[[ "$S_EDS" == "ONE|/bin/true" && "$B_SNAP" != -1 && "$B_ALTF" == 0 ]] && pass "Escape: nothing kept (the editor back, snap off)" || fail "after Escape: [$SM]"
key Escape; wait_for 1.0 "closed"
assert_no_crash
assert_window_exists

DRAW_EXTRA_ARGS=""
draw_quit; draw_settle
info "=== TEXTMODE settings done ==="
