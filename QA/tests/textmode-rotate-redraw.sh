#!/bin/bash
# =============================================================================
# textmode-rotate-redraw.sh — QA test: a TEXTMODE block turned again shows
# turned (R4-33, Rick 2026-12-07: "when rotating text mode, it shows the first
# rotation, but subsequent rotation of the same block selection is not
# showing until click away"). Alt+R four times, and ROTATE from the block's
# right-click menu: after each, what the screen shows of the block matches
# the cells (a fresh render of the same cells = the same pixels).
#
# Dump: TMR row |cells; TMG ...; CANVAS w h; CANVR x y w h.
# QA-TIMEOUT: 240
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE TEXTMODE_ANSI_FG=-1 TEXTMODE_ANSI_BG=-1 PREVIEW_VISIBLE=1 PREVIEW_AA=TRUE PREVIEW_ZOOM=0.25
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"

info "=== TEXTMODE: a block turned again shows turned ==="
tm_ctl() { local l x y w; l=$(grep -m1 "^TMBC $1 " "$DK_DUMP"); CX=""; [[ -n "$l" ]] || return 1; read -r _ _ x y w <<< "$l"; CX=$(( x + w / 2 )); CY=$(( y + 6 )); }
tg_read() { read -r _ G_SLOT G_COLS G_ROWS G_CW G_CH _ <<< "$(grep -m1 '^TMG ' "$DK_DUMP")"; }
cv_read() { read -r _ CV_W CV_H _ <<< "$(grep -m1 '^CANVAS ' "$DK_DUMP")"; read -r _ CR_X CR_Y CR_W CR_H <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"; }
tr_row() { local l n; for n in 1 2 3 4 5; do l=$(grep -m1 "^TMR $1 " "$DK_DUMP" 2>/dev/null) && break; sleep 0.1; done; sed 's/^[^|]*|//' <<< "$l"; }
cell_xy() { cv_read; VX=$(( CR_X + ($1 * G_CW + G_CW / 2) * CR_W / CV_W )); VY=$(( CR_Y + ($2 * G_CH + G_CH / 2) * CR_H / CV_H )); }
tkey() { key "$@"; wait_for 0.35 "key $*"; dk_park; dk_settle; tg_read; }
block_rows() { echo "$(tr_row 2 | cut -c1-4)|$(tr_row 3 | cut -c1-4)|$(tr_row 4 | cut -c1-4)|$(tr_row 5 | cut -c1-4)"; }
# the 4 x 4 cells at (1, 2) as shown
snap_block() { cv_read; snap_region $(( CR_X + G_CW * CR_W / CV_W )) $(( CR_Y + 2 * G_CH * CR_H / CV_H )) $(( 4 * G_CW * CR_W / CV_W )) $(( 4 * G_CH * CR_H / CV_H )) "$1"; }

dk_begin
key t; wait_for 0.6 "text tool"; dk_park; dk_settle
tm_ctl 1 && { click "$CX" "$CY"; wait_for 0.6 "TEXTMODE on"; dk_park; dk_settle; }
cv_read; click $(( CR_X + 2 )) $(( CR_Y + 2 )); wait_for 0.8 "a TEXTMODE layer"; dk_park; dk_settle; tg_read
[[ -n "$G_SLOT" ]] && pass "a TEXTMODE layer (${G_COLS}x$G_ROWS)" || { fail "no TEXTMODE layer"; exit 0; }
# "AB" on row 2 at column 1, "C" under A: a 2 x 2 block, 3 cells set
cell_xy 1 2; click "$VX" "$VY"; wait_for 0.4 "cursor"; type_text "AB"; wait_for 0.4 "AB"
cell_xy 1 3; click "$VX" "$VY"; wait_for 0.4 "cursor"; type_text "C"; wait_for 0.4 "C"
cell_xy 1 2; click "$VX" "$VY"; wait_for 0.4 "cursor"
tkey alt+b; tkey Right; tkey Down; tkey alt+b
info "block: [$(block_rows)]"

# the Preview (Rick has it open, zoomed out - smooth): its picture follows each turn
PV_PREV=""
pv_check() {
    local pv d
    dk_p preview || return 0
    snap_region "$P_X" $(( P_Y + 14 )) "$P_W" $(( P_H - 14 )) "pv-$1"; pv=$SNAP_RESULT
    if [[ -n "$PV_PREV" ]]; then
        d=$(magick compare -metric AE "$PV_PREV" "$pv" null: 2>&1 | cut -d' ' -f1)
        (( ${d%.*} > 0 )) && pass "$1: the Preview shows it too ($d px changed)" || fail "$1: the Preview did not change"
    fi
    PV_PREV=$pv
}
PREV=""; PREV_SNAP=""
for n in 1 2 3 4; do
    tkey alt+r
    ROWS=$(block_rows)
    snap_block "rot$n-now"; NOW=$SNAP_RESULT
    # the same cells drawn fresh: click away (Rick's work-around) is not wanted - nudge the
    # pointer only, so a frame renders without touching the block
    hover $(( CR_X + CR_W - 4 )) $(( CR_Y + CR_H - 4 )); wait_for 0.4 "a frame later"
    snap_block "rot$n-later"; LATER=$SNAP_RESULT
    info "turn $n: cells [$ROWS]"
    [[ "$ROWS" != "$PREV" ]] && pass "Alt+R #$n: the cells turned" || fail "Alt+R #$n: the cells did not change [$ROWS]"
    assert_regions_same "$NOW" "$LATER" "Alt+R #$n: the screen shows it turned at once (no later change)"
    if [[ -n "$PREV_SNAP" ]]; then assert_regions_differ "$PREV_SNAP" "$NOW" "Alt+R #$n: the screen changed from the turn before"; fi
    PREV=$ROWS; PREV_SNAP=$NOW
    pv_check "Alt+R #$n"
done
screenshot "textmode-rotate-4"

# Alt held down the whole time, R pressed again and again
rot_check() { # LABEL: after a turn - the cells changed, the screen shows it now and a frame later
    local rows now later
    rows=$(block_rows)
    snap_block "$1-now"; now=$SNAP_RESULT
    hover $(( CR_X + CR_W - 4 )) $(( CR_Y + CR_H - 4 )); wait_for 0.4 "a frame later"
    snap_block "$1-later"; later=$SNAP_RESULT
    info "$1: cells [$rows]"
    [[ "$rows" != "$PREV" ]] && pass "$1: the cells turned" || fail "$1: the cells did not change [$rows]"
    assert_regions_same "$now" "$later" "$1: shown turned at once"
    assert_regions_differ "$PREV_SNAP" "$now" "$1: the screen changed from the turn before"
    PREV=$rows; PREV_SNAP=$now
    pv_check "$1"
}
with_mods alt key r; wait_for 0.5 "turn"; dk_park; dk_settle; tg_read; rot_check "Alt held, R #1"
for n in 2 3; do
    with_mods alt key r; wait_for 0.5 "turn"; dk_park; dk_settle; tg_read; rot_check "Alt held, R #$n"
done

# Alt held down ACROSS turns (no release between): R, R, R
driver_input_key_hold down alt; sleep 0.2
for n in 1 2 3; do
    driver_input_key r; wait_for 0.6 "turn"; dk_park; dk_settle; tg_read; rot_check "Alt kept down, R #$n"
done
driver_input_key_hold up alt; sleep 0.3

# ROTATE from the block's right-click menu, twice
for n in 1 2 3; do
    cell_xy 1 2; right_click "$VX" "$VY"; wait_for 0.8 "the block menu"; dk_settle
    read -r _ M_OPEN M_PANEL _ M_X M_Y M_W M_N <<< "$(grep -m1 '^DMENU ' "$DK_DUMP")"
    if dk_menu_has 16; then
        dk_pick 16 "ROTATE"; tg_read
        rot_check "menu ROTATE #$n"
    else
        fail "menu #$n: no ROTATE row (DMENU $M_OPEN, rows: $(grep -c '^DMENUR ' "$DK_DUMP"))"; key Escape
    fi
done
screenshot "textmode-rotate-menu"
tkey Return; tkey Escape
assert_no_crash
assert_window_exists
info "=== TEXTMODE rotate redraw done ==="
