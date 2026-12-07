#!/bin/bash
# =============================================================================
# textmode-editors.sh — QA test: TEXTMODE's [EDITOR...] (Rick 2026-12-07): the
# layer opened in an external editor (Moebius, PabloDraw ...).
#
#   1 one editor: a click exports the layer (a cache file) and starts it on it
#   2 two editors: a click lists them, the picked one starts
#   3 a right-click: the editors + ADD EDITOR...; a right-click on an editor:
#     EDIT EDITOR... / DELETE - DELETE leaves one, a click goes straight to it
#
# The editors are fake: shell scripts that log the file they are given.
# Dump: TMBC id x y w (control 10 = [EDITOR...]); the .modal file:
# MODAL kind x y w h + ROW value x y w h per row (DRAW_modal_menu%).
# QA-TIMEOUT: 240
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE TEXTMODE_ANSI_FG=-1 TEXTMODE_ANSI_BG=-1 TEXTMODE_PETSCII_FG=-1 TEXTMODE_PETSCII_BG=-1
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"

info "=== TEXTMODE [EDITOR...] ==="
ED_DIR="/tmp/draw-qa-tmed-$$"
mkdir -p "$ED_DIR/cache"
for n in one two; do
    printf '#!/bin/sh\necho "$1" >> "%s/%s.log"\n' "$ED_DIR" "$n" > "$ED_DIR/$n.sh"
    chmod +x "$ED_DIR/$n.sh"
done
ED_OLD_XDG_CACHE="${XDG_CACHE_HOME-__unset__}"
export XDG_CACHE_HOME="$ED_DIR/cache"

tm_ctl() { local l x y w; l=$(grep -m1 "^TMBC $1 " "$DK_DUMP"); CX=""; [[ -n "$l" ]] || return 1; read -r _ _ x y w <<< "$l"; CX=$(( x + w / 2 )); CY=$(( y + 6 )); }
modal_row() { # VALUE -> RX RY: the centre of that row of the open modal menu ("" none)
    local l x y w h; RX=""; RY=""
    l=$(grep -m1 "^ROW $1 " "$DK_DUMP.modal" 2>/dev/null | tr -d '\r'); [[ -n "$l" ]] || return 1 # (CRLF lines)
    read -r _ _ x y w h <<< "$l"; RX=$(( x + w / 2 )); RY=$(( y + h / 2 ))
}
modal_kind() { tr -d '\r' < "$DK_DUMP.modal" 2>/dev/null | awk '/^MODAL /{print $2; exit}'; }
ed_start() { # make a TEXTMODE layer, type HI (DRAW launched with $1 as the editors)
    draw_quit; draw_settle
    DRAW_EXTRA_ARGS="--option TEXTMODE_EDITORS=$1"; draw_launch 15; wait_for 1.5 "fresh"; assert_no_crash
    dk_begin
    key t; wait_for 0.6 "text tool"; dk_park; dk_settle
    tm_ctl 1 && { click "$CX" "$CY"; wait_for 0.5 "TEXTMODE on"; dk_park; dk_settle; }
    read -r _ CR_X CR_Y _ <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"
    click $(( CR_X + 20 )) $(( CR_Y + 20 )); wait_for 0.6 "a TEXTMODE layer"
    type_text "HI"; wait_for 0.5 "typed"; dk_park; dk_settle
}

# 1 one editor: straight to it
ed_start "ONE|$ED_DIR/one.sh"
if tm_ctl 10; then pass "[EDITOR...] on the bar"; else fail "no [EDITOR...] (TMBC 10)"; fi
click "$CX" "$CY"; wait_for 1.5 "opened in ONE"
F=$(tail -1 "$ED_DIR/one.log" 2>/dev/null)
[[ "$F" == */DRAW/TEXTMODE-EDIT/*.ans ]] && pass "one editor: started on the exported cache file ($F)" || fail "one editor: log [$F]"
[[ -s "$F" ]] && grep -aq 'HI' "$F" && grep -aq 'SAUCE00' "$F" && pass "... the file holds the layer (HI) and a SAUCE record" || fail "exported file [$F] missing / no HI / no SAUCE"
assert_no_crash

# 2 two editors: the list, the picked one starts
ed_start "ONE|$ED_DIR/one.sh;TWO|$ED_DIR/two.sh"
tm_ctl 10; rm -f "$DK_DUMP.modal"; click "$CX" "$CY"; wait_for 0.8 "the editors list"
[[ "$(modal_kind)" == "tmeditors" ]] && modal_row 1 && modal_row 2 && pass "two editors: a click lists them" || fail "no editors list: $(head -3 "$DK_DUMP.modal" 2>/dev/null | tr '\n' ' ')"
modal_row 1000 && fail "the click's list has ADD EDITOR... (only the right-click's should)"
modal_row 2; [[ -n "$RX" ]] && click "$RX" "$RY"; wait_for 1.5 "opened in TWO"
[[ "$(tail -1 "$ED_DIR/two.log" 2>/dev/null)" == *.ans ]] && pass "... the picked editor (TWO) starts on the file" || fail "TWO not started: [$(cat "$ED_DIR/two.log" 2>/dev/null)]"
screenshot "textmode-editors-opened"

# 3 the right-click menu: + ADD EDITOR...; a right-click on ONE: DELETE
tm_ctl 10; rm -f "$DK_DUMP.modal"; right_click "$CX" "$CY"; wait_for 0.8 "the right-click menu"
modal_row 1000 && pass "right-click: the editors + ADD EDITOR..." || fail "right-click menu: $(head -5 "$DK_DUMP.modal" 2>/dev/null | tr '\n' ' ')"
screenshot "textmode-editors-menu"
modal_row 1; rm -f "$DK_DUMP.modal"; [[ -n "$RX" ]] && right_click "$RX" "$RY"; wait_for 0.8 "ONE's menu"
[[ "$(modal_kind)" == "tmeditor" ]] && modal_row 1 && modal_row 2 && pass "a right-click on ONE: EDIT EDITOR... / DELETE" || fail "editor menu: $(head -5 "$DK_DUMP.modal" 2>/dev/null | tr '\n' ' ')"
modal_row 2; [[ -n "$RX" ]] && click "$RX" "$RY"; wait_for 0.8 "DELETE"
N1=$(wc -l < "$ED_DIR/one.log"); N2=$(wc -l < "$ED_DIR/two.log")
tm_ctl 10; rm -f "$DK_DUMP.modal"; click "$CX" "$CY"; wait_for 1.5 "a click: TWO alone"
[[ ! -s "$DK_DUMP.modal" && $(wc -l < "$ED_DIR/two.log") -gt $N2 && $(wc -l < "$ED_DIR/one.log") -eq $N1 ]] && pass "DELETE: ONE gone, a click goes straight to TWO" || fail "after DELETE: modal [$(modal_kind)] one $N1 -> $(wc -l < "$ED_DIR/one.log") two $N2 -> $(wc -l < "$ED_DIR/two.log")"
assert_no_crash
assert_window_exists

DRAW_EXTRA_ARGS=""
draw_quit; draw_settle
if [[ "$ED_OLD_XDG_CACHE" == __unset__ ]]; then unset XDG_CACHE_HOME; else export XDG_CACHE_HOME="$ED_OLD_XDG_CACHE"; fi
rm -rf "${ED_DIR:?}"
info "=== TEXTMODE [EDITOR...] done ==="
