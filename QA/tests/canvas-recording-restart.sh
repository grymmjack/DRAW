#!/bin/bash
# =============================================================================
# canvas-recording-restart.sh — QA test: start a canvas recording over (Rick 2026-12-13:
# "draw, while recording, then restart history over once layer bits are assembled").
#   1. three dabs on a grey picture: 4 frames (the start + 3)
#   2. Edit > RESTART CANVAS RECORDING HERE... (asks; Enter = yes): 1 frame - the picture now
#   3. three more dabs: 4 frames; the viewer at frame 3, START HERE (asks): the 2 frames
#      before are dropped - the viewer shows frame 1, the recording has 2 frames
#   4. Ctrl+S, then --export-recording as a PNG sequence: 2 files; the first is not the
#      grey start (the dabs before the restart are in it), the last is the saved picture
# Dumps: CREC (see canvas-recording.sh); DOCK_DUMP + ".crecv" (the viewer: CRECV x y scale
# bw b2w btnY btn2Y frame ...).
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE ANTIALIAS=FALSE CANVAS_RECORDING=TRUE CANVAS_RECORDING_MB=64
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== Canvas recording: restart here, START HERE ==="

RS_DIR="$(mktemp -d /tmp/draw-qa-crecrestart-XXXXXX)"
magick -size 160x120 "xc:#808080" "PNG32:$RS_DIR/pic.png"
cp "$RS_DIR/pic.png" "$RS_DIR/grey.png"

rs_read() { hover 300 250; wait_for 0.3 "render"; hover 306 252; dk_settle
    read -r _ C_ON C_PAU C_N _ <<< "$(grep -m1 '^CREC ' "$DK_DUMP")"; }
pcmd() { dk_park; key question; wait_for 1.0 "command palette"; type_text "$1"; wait_for 0.6 "filtered"; key Return; wait_for 1.0 "$1"; dk_park; dk_settle; }
dab() { click $(( CANVAS_CX + $1 )) "$(( CANVAS_CY + ${2:-0} ))"; wait_for 0.6 "dab $1"; }
v_read() { hover 5 $(( VIEWPORT_H / 2 )); wait_for 0.2 "render"; hover 7 $(( VIEWPORT_H / 2 )); wait_for 0.3 "render"
    read -r _ V_X V_Y _ _ V_B2W _ V_B2Y V_FI _ <<< "$(tr -d '\r' < "$DK_DUMP.crecv" 2>/dev/null)"; }

draw_quit; draw_settle; rm -f "$DK_DUMP.crecv"
DRAW_EXTRA_ARGS="$RS_DIR/pic.png"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "the picture"
assert_no_crash
key b; wait_for 0.3 "brush"
dab -30; dab 0; dab 30; rs_read
if [[ -z "$C_N" ]]; then
    fail "no CREC line in the dump"
else
    (( C_N == 4 )) && pass "three dabs: 4 frames" || fail "after three dabs: $C_N frames"

    pcmd "Canvas Recording: Restart Here"; key Return; wait_for 1.0 "answered"; dk_park; rs_read
    (( C_N == 1 )) && pass "RESTART HERE (asks): 1 frame, the picture now" || fail "after the restart: $C_N frames"

    dab -30 20; dab 0 20; dab 30 20; rs_read
    (( C_N == 4 )) && pass "three more dabs: 4 frames" || fail "after three more dabs: $C_N frames"

    pcmd "View: Canvas Recording"; wait_for 1.0 "the viewer"
    key Home; wait_for 0.3 "frame 1"; key Right; wait_for 0.3 "frame 2"; key Right; wait_for 0.3 "frame 3"; v_read
    [[ "$V_FI" == 3 ]] && pass "the viewer at frame 3" || fail "the viewer is at frame '$V_FI'"
    click $(( V_X + 8 + (V_B2W + 4) * 3 + V_B2W / 2 )) $(( V_Y + V_B2Y + 10 )); wait_for 1.0 "START HERE"
    screenshot "canvas-recording-start-here-asks"
    key Return; wait_for 1.0 "answered"; v_read
    [[ "$V_FI" == 1 ]] && pass "START HERE (asks): the viewer shows frame 1" || fail "after START HERE the viewer is at frame '$V_FI'"
    screenshot "canvas-recording-start-here"
    key Escape; wait_for 0.8 "closed"; rs_read
    (( C_N == 2 )) && pass "the 2 frames before frame 3 are dropped: 2 frames" || fail "after START HERE: $C_N frames"

    key ctrl+s; wait_for 1.5 "saved"
    assert_no_crash
    draw_quit; draw_settle
    mkdir -p "$RS_DIR/home" "$RS_DIR/seq"
    ( cd "$DRAW_ROOT" && HOME="$RS_DIR/home" XDG_CONFIG_HOME="$RS_DIR/home/.config" APPDATA="$RS_DIR/home/.config" XDG_DATA_HOME="$RS_DIR/home/.local/share" DRAW_DATA_DIR="$RS_DIR/home/.local/share/DRAW" \
        XDG_CACHE_HOME="$RS_DIR/home/.cache" LOCALAPPDATA="$RS_DIR/home/.cache" timeout --foreground -k 5 90 "$DRAW_BIN" "$RS_DIR/pic.png" --export-recording "$RS_DIR/seq/f.png" </dev/null >>"$RS_DIR/cli.txt" 2>&1 )
    RS_FILES=( "$RS_DIR"/seq/f_*.png )
    [[ -f "${RS_FILES[0]}" ]] || RS_FILES=()
    if (( ${#RS_FILES[@]} == 2 )); then
        pass "the saved recording exports 2 frames"
        ae=$(magick compare -metric AE "${RS_FILES[0]}" "$RS_DIR/grey.png" null: 2>&1 | awk '{print $1}')
        [[ "$ae" != 0 ]] && pass "frame 1 is not the grey start (the dabs before the restart are in it: $ae px)" || fail "frame 1 is the grey start"
        ae=$(magick compare -metric AE "${RS_FILES[1]}" "$RS_DIR/pic.png" null: 2>&1 | awk '{print $1}')
        [[ "$ae" == 0 ]] && pass "the last frame is the saved picture" || fail "the last frame differs from the saved picture ($ae px)"
    else
        fail "the export has ${#RS_FILES[@]} frames, wanted 2 ($(tail -2 "$RS_DIR/cli.txt" | tr '\n' ' '))"
    fi
fi

draw_quit; draw_settle
rm -rf "$RS_DIR" "$DK_DUMP.crecv"
# (no relaunch: the runner starts every test on a fresh DRAW)
