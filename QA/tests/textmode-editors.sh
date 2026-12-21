#!/bin/bash
# =============================================================================
# textmode-editors.sh — QA test: TEXTMODE's [EDITOR...] (Rick 2026-12-07): the
# layer opened in an external editor (Moebius, PabloDraw ...).
#
#   1 one editor: a click exports the layer (a cache file) and starts it on it
#   2 two editors: a click lists them, the picked one starts
#   3 a right-click: the editors + ADD EDITOR...; a right-click on an editor:
#     EDIT EDITOR... / DELETE - DELETE leaves one, a click goes straight to it
#   4 ARGS + ENV (R4-70, Rick 2026-12-08: like a KDE menu entry): typed into the
#     editor's second row on Settings > TEXTMODE, OK; the editor gets the args with
#     the file at %f, and the variables (one with a space in it)
#
# The editors are fake: shell scripts that log the file they are given.
# Dump: TMBC id x y w (control 10 = [EDITOR...]); the .modal file:
# MODAL kind x y w h + ROW value x y w h per row (DRAW_modal_menu%).
# QA-TIMEOUT: 330
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE TEXTMODE_ANSI_FG=-1 TEXTMODE_ANSI_BG=-1 TEXTMODE_PETSCII_FG=-1 TEXTMODE_PETSCII_BG=-1
# QA-OS: !windows   # its stub editors are /bin/sh scripts and it moves the cache with XDG_CACHE_HOME: DRAW on Windows starts an editor through cmd.exe and keeps its cache in %LOCALAPPDATA%
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"

info "=== TEXTMODE [EDITOR...] ==="
ED_DIR="/tmp/draw-qa-tmed-$$"
mkdir -p "$ED_DIR/cache"
for n in one two; do
    printf '#!/bin/sh\necho "$1" >> "%s/%s.log"\n' "$ED_DIR" "$n" > "$ED_DIR/$n.sh"
    chmod +x "$ED_DIR/$n.sh"
done
printf '#!/bin/sh\n{ for a in "$@"; do echo "ARG:$a"; done; echo "FOO:$QA_FOO"; echo "BAZ:$QA_BAZ"; } > "%s/args.log"\n' "$ED_DIR" > "$ED_DIR/args.sh"
# ed_wait LOG N - until the log has N lines, 5 s at most: the editor is a program of its
# own, DRAW has settled before it writes (a synced wait ended after 0.1 s on the Mac)
ed_wait() {
    local t
    for ((t = 0; t < 50; t++)); do (( $(cat "$1" 2>/dev/null | wc -l) >= $2 )) && return 0; sleep 0.1; done
    return 0
}
chmod +x "$ED_DIR/args.sh"
ED_OLD_XDG_CACHE="${XDG_CACHE_HOME-__unset__}"
export XDG_CACHE_HOME="$ED_DIR/cache"

tm_ctl() { local l x y w; l=$(grep -m1 "^TMBC $1 " "$DK_DUMP"); CX=""; [[ -n "$l" ]] || return 1; read -r _ _ x y w <<< "$l"; CX=$(( x + w / 2 )); CY=$(( y + 6 )); }
modal_row() { # VALUE -> RX RY: the centre of that row of the open modal menu ("" none)
    local l x y w h; RX=""; RY=""
    l=$(grep -m1 "^ROW $1 " "$DK_DUMP.modal" 2>/dev/null | tr -d '\r'); [[ -n "$l" ]] || return 1 # (CRLF lines)
    read -r _ _ x y w h <<< "$l"; RX=$(( x + w / 2 )); RY=$(( y + h / 2 ))
}
modal_kind() { tr -d '\r' < "$DK_DUMP.modal" 2>/dev/null | awk '/^MODAL /{print $2; exit}'; }
st_cmd() {
    park_mouse; key question; wait_for 1.0 "Command palette"
    type_text "$1"; wait_for 0.4 "Filtered"; key Return; wait_for 1.5 "$1"
}
st_read() { # the .settings dump: SETTM's last field = the editors list
    local i S2
    for i in 1 2 3 4 5 6 7 8 9 10; do # (read until two reads agree: DRAW may be writing the file again mid-read)
        S="$(tr -d '\r' < "$DK_DUMP.settings" 2>/dev/null)"; sleep 0.05
        S2="$(tr -d '\r' < "$DK_DUMP.settings" 2>/dev/null)"
        [[ "$S" == "$S2" ]] && grep -q '^SETTM ' <<< "$S" && break; sleep 0.15
    done
    ST="$S"; SM="$(grep -m1 '^SETTM ' <<< "$S")"; SM="${SM#SETTM }"
    IFS='|' read -r _ _ _ _ S_EDS <<< "$SM"
}
st_box() { # KEY -> BX BY: the centre of that box of the TEXTMODE tab ("" none)
    local l x y w h; BX=""; BY=""
    l=$(grep -m1 "^SETTMB $1 " <<< "$ST") || return 1
    read -r _ _ x y w h <<< "$l"; BX=$(( x + w / 2 )); BY=$(( y + h / 2 ))
}
st_type() { # KEY TEXT: click that field, type TEXT, Tab out of it; then the dump again
    st_box "$1" || { fail "no $1 box on Settings > TEXTMODE"; return 1; }
    click "$BX" "$BY"; wait_for 0.8 "$1 field"
    key ctrl+a; key BackSpace; type_text "$2"; wait_for 0.3 "typed"; key Tab; wait_for 0.8 "Tab out"
    local i
    for i in 1 2 3 4 5 6; do # (until the typing has all landed: the dump can be read mid-way)
        rm -f "$DK_DUMP.settings"; hover $(( BX + 2 + i )) $(( BY + 2 )); wait_for 0.5 "dump"; st_read
        [[ "$S_EDS" == *"$2" ]] && break
    done
}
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
click "$CX" "$CY"; wait_for 1.5 "opened in ONE"; ed_wait "$ED_DIR/one.log" 1
F=$(tail -1 "$ED_DIR/one.log" 2>/dev/null)
[[ "$F" == */DRAW/TEXTMODE-EDIT/*.ans ]] && pass "one editor: started on the exported cache file ($F)" || fail "one editor: log [$F]"
[[ -s "$F" ]] && grep -aq 'HI' "$F" && grep -aq 'SAUCE00' "$F" && pass "... the file holds the layer (HI) and a SAUCE record" || fail "exported file [$F] missing / no HI / no SAUCE"
assert_no_crash

# 2 two editors: the list, the picked one starts
ed_start "ONE|$ED_DIR/one.sh;TWO|$ED_DIR/two.sh"
tm_ctl 10; rm -f "$DK_DUMP.modal"; click "$CX" "$CY"; wait_for 0.8 "the editors list"
[[ "$(modal_kind)" == "tmeditors" ]] && modal_row 1 && modal_row 2 && pass "two editors: a click lists them" || fail "no editors list: $(head -3 "$DK_DUMP.modal" 2>/dev/null | tr '\n' ' ')"
modal_row 1000 && fail "the click's list has ADD EDITOR... (only the right-click's should)"
modal_row 2; [[ -n "$RX" ]] && click "$RX" "$RY"; wait_for 1.5 "opened in TWO"; ed_wait "$ED_DIR/two.log" 1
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
tm_ctl 10; rm -f "$DK_DUMP.modal"; click "$CX" "$CY"; wait_for 1.5 "a click: TWO alone"; ed_wait "$ED_DIR/two.log" $((N2 + 1))
[[ ! -s "$DK_DUMP.modal" && $(wc -l < "$ED_DIR/two.log") -gt $N2 && $(wc -l < "$ED_DIR/one.log") -eq $N1 ]] && pass "DELETE: ONE gone, a click goes straight to TWO" || fail "after DELETE: modal [$(modal_kind)] one $N1 -> $(wc -l < "$ED_DIR/one.log") two $N2 -> $(wc -l < "$ED_DIR/two.log")"
assert_no_crash
assert_window_exists

# 4 ARGS + ENV: set on Settings > TEXTMODE, the editor gets them
ed_start "ARGS|$ED_DIR/args.sh"
key Escape; wait_for 0.5 "editing ended (the layer stays the selected one)"
rm -f "$DK_DUMP.settings"; st_cmd "textmode settings"; st_read
[[ "$S_EDS" == "ARGS|$ED_DIR/args.sh" ]] && pass "Settings > TEXTMODE: the editor, no args / env yet" || fail "editors [$S_EDS]"
st_box ED1ARGS && st_box ED1ENV && pass "... its second row: ARGS + ENV boxes" || fail "no ED1ARGS / ED1ENV boxes: $(grep '^SETTMB ED1' <<< "$ST" | tr '\n' ' ')"
st_type ED1ARGS "--first %f --last"
[[ "$S_EDS" == "ARGS|$ED_DIR/args.sh|--first %f --last" ]] && pass "ARGS typed: NAME|PATH|ARGS" || fail "after ARGS: [$S_EDS]"
st_type ED1ENV 'QA_FOO=bar QA_BAZ="two words"'
[[ "$S_EDS" == "ARGS|$ED_DIR/args.sh|--first %f --last|QA_FOO=bar QA_BAZ=\"two words\"" ]] && pass "ENV typed: NAME|PATH|ARGS|ENV" || fail "after ENV: [$S_EDS]"
screenshot "textmode-editors-args-env"
key Return; wait_for 1.2 "Settings OK"
screenshot "textmode-editors-settings-ok"
assert_no_crash
rm -f "$ED_DIR/args.log"
# (Settings' OK drops the run's pinned DISPLAY_SCALE - the window redraws bigger and the
# dump's button boxes no longer map; the command palette runs [EDITOR...]'s action instead)
st_cmd "open in external editor"; wait_for 1.0 "opened in ARGS"; ed_wait "$ED_DIR/args.log" 3
screenshot "textmode-editors-args-launched"
AL="$(cat "$ED_DIR/args.log" 2>/dev/null)"
A1=$(sed -n 1p <<< "$AL"); A2=$(sed -n 2p <<< "$AL"); A3=$(sed -n 3p <<< "$AL")
[[ "$A1" == "ARG:--first" && "$A2" == ARG:*/DRAW/TEXTMODE-EDIT/*.ans && "$A3" == "ARG:--last" ]] && pass "the editor got --first <the file> --last (the file at %f)" || fail "args: [$(tr '\n' ' ' <<< "$AL")]"
grep -qx "FOO:bar" <<< "$AL" && grep -qx "BAZ:two words" <<< "$AL" && pass "... and QA_FOO=bar, QA_BAZ=\"two words\" (for the editor only)" || fail "env: [$(tr '\n' ' ' <<< "$AL")]"
assert_no_crash
assert_window_exists

DRAW_EXTRA_ARGS=""
draw_quit; draw_settle
if [[ "$ED_OLD_XDG_CACHE" == __unset__ ]]; then unset XDG_CACHE_HOME; else export XDG_CACHE_HOME="$ED_OLD_XDG_CACHE"; fi
rm -rf "${ED_DIR:?}"
info "=== TEXTMODE [EDITOR...] done ==="
