#!/bin/bash
# =============================================================================
# textmode-convert-presets.sh — QA test: the CONVERT TO dialog's round 4r (Rick
# 2026-12-08: "the dialog is not tall enough to accommodate the buttons on the
# bottom ... a way to zoom in to see the actual rendered ansi at 50% and 100%
# with the ability to pan that preview ... sliders with ... shift+wheel, wheel,
# and click to edit ... presets should be able to be saved, overwritten, and
# deleted in this dialog").
#
# A 320 x 192 picture (red | blue halves over grey).
#   1 the dialog fits the window: opened on PETSCII (the shortest), then Tab to
#     ANSI (the tallest) - CONVERT / CANCEL stay inside it
#   2 sliders: type into its box, drag the track to its end, double-click
#     the track = its default, middle-click the value = its default
#   3 the preview: 160 columns (1280 x 768 px) at 100% is bigger than the box -
#     scrollbars, drag to pan, Shift+wheel sideways, Ctrl+wheel zooms, SMOOTH off
#   4 presets: the shipped ones are there (ANSI: Rick's kaleidotron ones + DRAW's),
#     loading one sets its options, a change marks it (*), SAVE overwrites (asked),
#     SAVE AS makes one (asked again when the name is taken), DELETE removes it;
#     another kind has its own list
#   5 a shipped preset deleted stays deleted when DRAW starts again
#
# Presets go to a scratch XDG_DATA_HOME (QA sandboxes only the config folder).
# Dumps: <dump>.tconv (TCD | TCK key value | TCV zoom aa panx pany pvw pvh fullw
# fullh | TCP mod |name (true = 1) | TCW x y w h screenw screenh | TCL open x y w rowh top n |
# TCC name x y w h dis).
# QA-TIMEOUT: 240
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
source "$DRAW_ROOT/QA/dock-lib.sh"; source "$DRAW_ROOT/QA/convert-lib.sh"

info "=== CONVERT TO: sliders, preview zoom, presets ==="
TC_DIR="/tmp/draw-qa-tcp-$$"
mkdir -p "$TC_DIR/data"
TC_OLD_XDG="${XDG_DATA_HOME-__unset__}"
export XDG_DATA_HOME="$TC_DIR/data"
# (DRAW_DATA_DIR too: XDG_DATA_HOME moves the data folder on Linux only - Windows read %APPDATA%
# and the presets never reached the scratch folder, thinkpad 2026-12-16)
export DRAW_DATA_DIR="$(native_path "$TC_DIR/data/DRAW")"
PDIR="$XDG_DATA_HOME/DRAW/CONVERT-PRESETS"
magick -size 320x192 xc:'#7F7F7F' \
    -fill '#AA0000' -draw 'rectangle 0,0 159,95' -fill '#0000AA' -draw 'rectangle 160,0 319,95' "PNG32:$TC_DIR/pic.png" || { fail "magick could not make the picture"; exit 0; }

tck() { awk -v k="$1" '$1=="TCK" && $2==k {print $3; exit}' "$TC_F" 2>/dev/null; } # KEY: value x 100
tcv() { grep -m1 '^TCV ' "$TC_F" 2>/dev/null | cut -d' ' -f2-; }                     # zoom aa panx pany pvw pvh fullw fullh
tcp() { grep -m1 '^TCP ' "$TC_F" 2>/dev/null | cut -d' ' -f2-; }                     # mod |name
tcl() { grep -m1 '^TCL ' "$TC_F" 2>/dev/null | cut -d' ' -f2-; }                     # open x y w rowh top n
tc_has() { grep -q "^TCC $1 " "$TC_F" 2>/dev/null; }
tc_rect() { local l; tc_show "$1"; l=$(grep -m1 "^TCC $1 " "$TC_F" 2>/dev/null) || { fail "CONVERT: no control $1"; return 1; }; read -r _ _ R_X R_Y R_W R_H _ <<< "$l"; }
answer_yes() { wait_for 0.8 "the question"; key Return; wait_for 1.0 "answered"; }
nlayers() { grep -c '^LAYERN ' "$DK_DUMP"; }
cmd() { # NAME: the command palette runs it
    local try ok=0
    for try in 1 2 3; do
        dk_park; key question; wait_for 1.0 "command palette"
        grep -q '^POPUP cmdpalette' "$DK_DUMP" 2>/dev/null && { ok=1; break; }
        dk_settle; grep -q '^POPUP cmdpalette' "$DK_DUMP" 2>/dev/null && { ok=1; break; }
    done
    (( ok )) || { fail "no command palette for '$1'"; return 1; }
    type_text "$1"; wait_for "$(awk -v n=${#1} 'BEGIN{printf "%.1f", 0.6 + n * 0.08}')" "filtered"
    key Return; wait_for 1.5 "$1"
}
fits() { # LABEL: CONVERT / CANCEL inside the dialog, the dialog inside the window
    local x y w h sw sh; read -r x y w h sw sh <<< "$(grep -m1 '^TCW ' "$TC_F" | cut -d' ' -f2-)"
    tc_rect CONVERT || return
    if (( R_Y + R_H <= y + h && y + h <= sh && y >= 0 )); then pass "$1: CONVERT inside the dialog (bottom $(( R_Y + R_H )) of $(( y + h ))), the dialog inside the window ($sh)"
    else fail "$1: CONVERT bottom $(( R_Y + R_H )), dialog $x $y $w $h, window $sw x $sh"; fi
}

draw_quit; draw_settle
rm -f "$DK_DUMP" "$TC_F"
DRAW_EXTRA_ARGS="$TC_DIR/pic.png"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "picture loaded"
dk_begin
N0=$(nlayers)

# 1 the dialog's height follows the kind
cmd "Convert to PETSCII"
[[ "$(tcd | cut -d' ' -f1,3)" == "1 2" ]] && pass "the dialog: PETSCII" || fail "petscii: TCD [$(tcd)]"
fits "PETSCII"
key Tab; key Tab; key Tab; key Tab; wait_for 0.8 "Tab x 4: UNICODE, VT-52, ATASCII, ANSI"
[[ "$(tcd | cut -d' ' -f3)" == 0 ]] && pass "Tab: ANSI" || fail "tab: TCD [$(tcd)]"
fits "PETSCII then ANSI"
screenshot "convert-presets-ansi"

# 2 sliders
tc_type V:DITHER 0.55
[[ "$(tck DITHER)" == 55 ]] && pass "type 0.55 in the box: DITHER 0.55" || fail "typed dither: $(tck DITHER)"
tc_rect S:DETAIL; drag $(( R_X + R_W / 2 )) $(( R_Y + R_H / 2 )) $(( R_X + R_W + 40 )) $(( R_Y + R_H / 2 )); wait_for 0.8 "dragged"
[[ "$(tck DETAIL)" == 500 ]] && pass "drag the DETAIL track past its end: 5 (its top)" || fail "drag detail: $(tck DETAIL)"
read -r mx my <<< "$(tc_mid S:DETAIL)"; double_click "$mx" "$my"; wait_for 0.8 "double-click"
[[ "$(tck DETAIL)" == 100 ]] && pass "double-click the track: DETAIL back to 1" || fail "dblclick detail: $(tck DETAIL)"
# (two presses 20 ms apart come inside one frame: DIALOG_poll_mouse gives each its own)
if [[ "$(uname -s)" == Linux ]]; then
    FAST=""
    for n in 1 2 3 4; do
        drag $(( R_X + R_W / 4 )) $(( R_Y + R_H / 2 )) $(( R_X + R_W + 40 )) $(( R_Y + R_H / 2 )); wait_real 0.5 "dragged"
        _qa_to_screen_v "$mx" "$my"; read -r ax ay <<< "$_QTS"; driver_input_move "$ax" "$ay"; sleep 0.1
        driver_input_seq down 1 sleep 10 up 1 sleep 10 down 1 sleep 10 up 1; wait_real 0.7 "a very fast double-click"; FAST+="$(tck DETAIL) "
    done
    [[ "$FAST" == "100 100 100 100 " ]] && pass "a double-click faster than a frame counts too (4 of 4)" || fail "fast dblclick: DETAIL $FAST(want 100 each)"
fi
read -r mx my <<< "$(tc_mid V:DITHER)"; middle_click "$mx" "$my"; wait_for 0.8 "middle-click"
[[ "$(tck DITHER)" == 30 ]] && pass "middle-click the value: DITHER back to 0.3" || fail "middle dither: $(tck DITHER)"
read -r mx my <<< "$(tc_mid S:GAMMA)"; scroll_down "$mx" "$my"; wait_for 0.6 "wheel down"
[[ "$(tck GAMMA)" == 99 ]] && pass "the wheel down on GAMMA: 0.99" || fail "wheel gamma: $(tck GAMMA)"
tc_click ARESET
[[ "$(tck GAMMA)" == 100 ]] && pass "ADJUST > RESET: GAMMA 1 again" || fail "reset gamma: $(tck GAMMA)"
assert_no_crash

# 3 the preview
tc_type V:COLUMNS 160
[[ "$(tcd | cut -d' ' -f4-5)" == "160 48" && "$(tcv | cut -d' ' -f7-8)" == "1280 768" ]] && pass "COLUMNS 160: 160 x 48 cells, 1280 x 768 px" || fail "cols 160: TCD [$(tcd)] TCV [$(tcv)]"
tc_click Z:100
read -r V_Z V_AA V_PX V_PY V_W V_H _ <<< "$(tcv)"
(( V_Z == 2 && V_W < 1280 )) && pass "100%: bigger than the box (${V_W} x ${V_H})" || fail "zoom 100: TCV [$(tcv)]"
tc_has HBAR && tc_has VBAR && pass "scrollbars both ways" || fail "scrollbars: $(grep -c '^TCC [HV]BAR' "$TC_F")"
PX0=$V_PX; PY0=$V_PY
tc_rect PV; drag $(( R_X + R_W / 4 * 3 )) $(( R_Y + R_H / 2 )) $(( R_X + R_W / 4 * 3 - 60 )) $(( R_Y + R_H / 2 - 30 )); wait_for 0.8 "panned"
read -r _ _ V_PX V_PY _ <<< "$(tcv)"
(( V_PX == PX0 + 60 && V_PY == PY0 + 30 )) && pass "drag the preview: panned 60, 30" || fail "pan: $PX0,$PY0 -> $V_PX,$V_PY"
PX0=$V_PX
read -r mx my <<< "$(tc_mid PV)"; shift_scroll_down "$mx" "$my"; wait_for 0.6 "Shift+wheel"
read -r _ _ V_PX _ <<< "$(tcv)"
(( V_PX > PX0 )) && pass "Shift+wheel on the preview: sideways ($PX0 -> $V_PX)" || fail "shift+wheel pan: $PX0 -> $V_PX"
ctrl_scroll_up "$mx" "$my"; wait_for 0.6 "Ctrl+wheel"
[[ "$(tcv | cut -d' ' -f1)" == 3 ]] && pass "Ctrl+wheel up: 200%" || fail "ctrl+wheel: TCV [$(tcv)]"
screenshot "convert-presets-200"
tc_click Z:50; tc_click AA
[[ "$(tcv | cut -d' ' -f1-2)" == "1 0" ]] && pass "50%, SMOOTH off" || fail "50 aa: TCV [$(tcv)]"
tc_click AA; tc_click Z:FIT; tc_click FIT
[[ "$(tcv | cut -d' ' -f1-2)" == "0 1" && "$(tcd | cut -d' ' -f4)" == 40 ]] && pass "FIT, SMOOTH on, 40 columns again" || fail "back: TCV [$(tcv)] TCD [$(tcd)]"
assert_no_crash

# 4 presets
tc_type V:CONTRAST 0.5; tc_click W:2; tc_click PK:NONE; tc_click RESET
[[ "$(tck CONTRAST)|$(grep -m1 '^TCM ' "$TC_F" | cut -d' ' -f3)" == "0|256" ]] && pass "RESET: CONTRAST 0, every character again" || fail "reset: CONTRAST $(tck CONTRAST) $(grep -m1 '^TCM ' "$TC_F")"
tc_click W:0; tc_type V:HUE 0.25
tc_rect L:HUE; double_click $(( R_X + 10 )) $(( R_Y + R_H / 2 )); wait_for 0.6 "double-click"
[[ "$(tck HUE)" == 0 ]] && pass "double-click the name HUE: its default" || fail "name dblclick: HUE $(tck HUE)"
[[ "$(tcp)" == "0 |" ]] && pass "no preset yet" || fail "start preset: [$(tcp)]"
tc_click P:LIST
read -r L_OPEN L_X L_Y L_W L_RH L_TOP L_N <<< "$(tcl)"
NSHIP=$(command ls "$DRAW_ROOT/ASSETS/PRESETS/CONVERT/ANSI/" | grep -c '\.tcp$')
(( L_OPEN == 1 && L_N == NSHIP )) && pass "the ANSI list: the $NSHIP shipped presets (copied to the data folder)" || fail "list: TCL [$(tcl)] (want $NSHIP)"
[[ -f "$PDIR/ANSI/80x25 RAD.tcp" && -f "$PDIR/ANSI/.examples-copied" ]] && pass "Rick's kaleidotron presets are among them (80x25 RAD)" || fail "seeded: $(command ls "$PDIR/ANSI" 2>&1 | head -3)"
screenshot "convert-presets-list"
click $(( L_X + L_W / 2 )) $(( L_Y + L_RH / 2 )); wait_for 1.0 "the first preset"
[[ "$(tcp)" == "0 |80 Columns" && "$(tcd | cut -d' ' -f4)" == 80 ]] && pass "the first (A-Z): 80 Columns - 80 columns" || fail "load: TCP [$(tcp)] TCD [$(tcd)]"
read -r mx my <<< "$(tc_mid S:SMOOTH)"; scroll_up "$mx" "$my"; wait_for 0.6 "changed"
[[ "$(tcp)" == "1 |80 Columns" ]] && pass "a change marks the preset (*)" || fail "mod: TCP [$(tcp)]"
tc_click P:SAVE; answer_yes
[[ "$(tcp)" == "0 |80 Columns" ]] && grep -q '^SMOOTH=0.55$' "$PDIR/ANSI/80 Columns.tcp" && pass "SAVE (yes to overwrite): SMOOTH=0.55 in the file" || fail "save: TCP [$(tcp)] $(grep SMOOTH "$PDIR/ANSI/80 Columns.tcp")"
tc_click P:SAVEAS; wait_for 0.8 "the name box"; key ctrl+a; type_text "QA Test"; key Return Return; wait_for 1.0 "saved as"
[[ "$(tcp)" == "0 |QA Test" && -f "$PDIR/ANSI/QA Test.tcp" ]] && pass "SAVE AS...: QA Test.tcp" || fail "save as: TCP [$(tcp)] $(command ls "$PDIR/ANSI" | grep -c QA)"
grep -q '^KIND=ANSI$' "$PDIR/ANSI/QA Test.tcp" && grep -q '^COLUMNS=80$' "$PDIR/ANSI/QA Test.tcp" && pass "...holding KIND=ANSI, COLUMNS=80" || fail "qa test file: $(head -3 "$PDIR/ANSI/QA Test.tcp")"
read -r mx my <<< "$(tc_mid S:BRIGHTNESS)"; scroll_up "$mx" "$my"; wait_for 0.6 "changed"
tc_click P:SAVEAS; wait_for 0.8 "the name box"; key ctrl+a; type_text "QA Test"; key Return; wait_real 0.5 "a name taken: it waits"; key Return; wait_for 1.0 "replaced"
grep -q '^BRIGHTNESS=0.01$' "$PDIR/ANSI/QA Test.tcp" && pass "SAVE AS... a name taken: Enter waits once, the next replaces it" || fail "overwrite: $(grep BRIGHT "$PDIR/ANSI/QA Test.tcp")"
tc_click P:DELETE; answer_yes
[[ "$(tcp)" == "0 |" && ! -f "$PDIR/ANSI/QA Test.tcp" ]] && pass "DELETE (yes): the file is gone, no preset shown" || fail "delete: TCP [$(tcp)] $(command ls "$PDIR/ANSI" | grep -c QA)"
tc_rect P:DELETE; [[ "$(grep -m1 '^TCC P:DELETE ' "$TC_F" | awk '{print $7}')" == 1 ]] && pass "DELETE greyed with no preset" || fail "delete enabled: $(grep -m1 '^TCC P:DELETE ' "$TC_F")"
key Tab; wait_for 0.8 "ASCII"
tc_click P:LIST
read -r L_OPEN _ _ _ _ _ L_N <<< "$(tcl)"
NSHIP=$(command ls "$DRAW_ROOT/ASSETS/PRESETS/CONVERT/ASCII/" | grep -c '\.tcp$')
(( L_OPEN == 1 && L_N == NSHIP )) && pass "ASCII has its own list ($NSHIP)" || fail "ascii list: TCL [$(tcl)] (want $NSHIP)"
key Escape; wait_for 0.6 "list closed"
[[ "$(tcl | cut -d' ' -f1)" == 0 && "$(tcd | cut -d' ' -f1)" == 1 ]] && pass "Esc closes the list, not the dialog" || fail "esc list: TCL [$(tcl)] TCD [$(tcd)]"
key Escape; wait_for 0.8 "cancelled"; dk_park; dk_settle
[[ "$(tcd | cut -d' ' -f1-2)" == "0 0" && $(nlayers) == "$N0" ]] && pass "Esc: no new layer" || fail "esc: TCD [$(tcd)] layers $(nlayers) (want $N0)"
assert_no_crash
assert_window_exists

# 5 a shipped preset deleted stays deleted, after DRAW starts again (R4-58)
cmd "Convert to ASCII"
tc_click P:LIST
read -r L_OPEN L_X L_Y L_W L_RH _ _ <<< "$(tcl)"
click $(( L_X + L_W / 2 )) $(( L_Y + L_RH / 2 )); wait_for 1.0 "the first ASCII preset"
tc_click P:DELETE; answer_yes
[[ ! -f "$PDIR/ASCII/80 Columns.tcp" ]] && pass "ASCII: the shipped 80 Columns deleted" || fail "ascii delete: TCP [$(tcp)]"
key Escape; wait_for 0.8 "cancelled"; dk_park
draw_quit; draw_settle
rm -f "$TC_F"
DRAW_EXTRA_ARGS="$TC_DIR/pic.png"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "picture loaded"
dk_begin
cmd "Convert to ASCII"
tc_click P:LIST
read -r L_OPEN _ _ _ _ _ L_N <<< "$(tcl)"
(( L_OPEN == 1 && L_N == NSHIP - 1 )) && [[ ! -f "$PDIR/ASCII/80 Columns.tcp" ]] && pass "DRAW again: still deleted ($L_N of $NSHIP; the shipped one is not copied back)" || fail "after restart: TCL [$(tcl)] $(command ls "$PDIR/ASCII" | grep -c '80 Columns')"
key Escape; wait_for 0.5 "list closed"
# 6 LAST USED: the settings of the last CONVERT, whatever was tried since
tc_type V:CONTRAST 0.5; tc_click CONVERT; wait_for 1.0 "converted"
[[ -f "$PDIR/ASCII/.last.tcp" ]] && pass "CONVERT keeps its settings" || fail "no .last.tcp: $(command ls -a "$PDIR/ASCII" | head -4 | tr '\n' ' ')"
key Escape; wait_for 0.5 "done typing"; key ctrl+z; wait_for 0.8 "the layer away"; dk_park; dk_settle
cmd "Convert to ASCII"; tc_click RESET
[[ "$(tck CONTRAST)" == 0 ]] && pass "RESET: CONTRAST 0" || fail "reset contrast: [$(tck CONTRAST)]"
tc_click P:LIST
read -r L_OPEN L_X L_Y L_W L_RH _ _ <<< "$(tcl)"
click $(( L_X + L_W / 2 )) $(( L_Y - L_RH / 2 )); wait_for 1.0 "LAST USED (over the first saved one)"
[[ "$(tck CONTRAST)" == 50 ]] && pass "LAST USED: CONTRAST 0.5 again" || fail "last used: CONTRAST [$(tck CONTRAST)] TCP [$(tcp)]"
key Escape; wait_for 0.8 "cancelled"; dk_park
assert_no_crash

draw_quit; draw_settle
if [[ "$TC_OLD_XDG" == __unset__ ]]; then unset XDG_DATA_HOME; else export XDG_DATA_HOME="$TC_OLD_XDG"; fi
unset DRAW_DATA_DIR
rm -rf "${TC_DIR:?}"
info "=== CONVERT TO presets done ==="
