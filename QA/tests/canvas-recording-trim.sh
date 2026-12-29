#!/bin/bash
# =============================================================================
# canvas-recording-trim.sh - QA test: the Canvas Recording viewer's trim markers |\ ... /| and EXPORT VIDEO
# (Rick 2026-12-29: "a trim in/out marker that we can drag ... for all export options", "export to video").
#   1. it starts untrimmed; the left marker dragged to frame 3, the right one to 5: 3 frames
#   2. they do not cross: the left one pulled past the right one stops there; I and O set them where it stands
#   3. PLAY keeps to the part, Home / End go to its ends
#   4. EXPORT PNGS / APNG / GIF: 3 frames, the first is frame 3 as the whole recording has it
#   5. EXPORT VIDEO: an .mp4 of those frames, the last held 2 s, its first picture is frame 3
#   6. a middle click on the strip = all of it again
#   7. the command line: --recording-range, .mp4; a range that is none is refused
# Dump: DOCK_DUMP + ".crecv", its last fields: trimY inX outX in out videoState x-of-1 x-of-last
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE ANTIALIAS=FALSE CANVAS_RECORDING=TRUE CANVAS_RECORDING_MB=64
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== Canvas Recording viewer: trim, video ==="
TR_DIR="$(mktemp -d /tmp/draw-qa-crectrim-XXXXXX)"
magick -size 160x120 "xc:#808080" "PNG32:$TR_DIR/pic.png"
TR_TAG="draw-qa-crectrim-$$"
tr_clean() { rm -f "$HOME/$TR_TAG"-* "$DK_DUMP.crecv"; }
tr_clean
is() { if [[ "$2" == "$3" ]]; then pass "$1: $2"; else fail "$1: $2, not $3"; fi; }
tr_read() { local l n; hover 5 $(( VIEWPORT_H / 2 )); wait_for 0.2 "render"; hover 7 $(( VIEWPORT_H / 2 )); wait_for 0.3 "render"
    read -r -a l <<< "$(tr -d '\r' < "$DK_DUMP.crecv" 2>/dev/null)"; n=${#l[@]}
    V_X=${l[1]}; V_Y=${l[2]}; V_BW=${l[4]}; V_B2W=${l[5]}; V_BY=${l[6]}; V_B2Y=${l[7]}; V_FI=${l[8]}; V_PLAYING=${l[27]}
    T_Y=${l[n-8]}; T_IX=${l[n-7]}; T_OX=${l[n-6]}; T_IN=${l[n-5]}; T_OUT=${l[n-4]}; T_VID=${l[n-3]}; T_X1=${l[n-2]}; T_X9=${l[n-1]}; }
tr_to() { drag $(( V_X + $1 )) $(( V_Y + T_Y + 3 )) $(( V_X + T_X1 + (T_X9 - T_X1) * ($2 - 1) / (N - 1) )) $(( V_Y + T_Y + 3 )); wait_for 0.4 "dragged"; tr_read; }
tr_export() { local i; click $(( V_X + 8 + (V_B2W + 4) * $1 + V_B2W / 2 )) $(( V_Y + V_B2Y + 10 )); wait_for 1.0 "viewer button $1"
    for i in $(seq 1 48); do key BackSpace; done; wait_for 0.3 "cleared"; type_text "$2"; wait_for 0.3 "typed"; key Return Return; wait_for 1.5 "exported"; }
same() { magick compare -metric AE "$1" "$2" null: 2>&1 | cut -d' ' -f1; }
frames() { python3 -c '
import struct, sys
d = open(sys.argv[1], "rb").read(); i = d.find(b"acTL")
if i > 0: print(struct.unpack(">I", d[i+4:i+8])[0])
else: print(d.count(b"\x21\xF9\x04"))' "$1" 2>/dev/null || echo missing; }
tr_cli() { ( cd "$DRAW_ROOT" && HOME="$TR_DIR/home" XDG_CONFIG_HOME="$TR_DIR/home/.config" APPDATA="$TR_DIR/home/.config" XDG_DATA_HOME="$TR_DIR/home/.local/share" DRAW_DATA_DIR="$TR_DIR/home/.local/share/DRAW" \
    XDG_CACHE_HOME="$TR_DIR/home/.cache" LOCALAPPDATA="$TR_DIR/home/.cache" timeout --foreground -k 5 90 "$DRAW_BIN" "$TR_DIR/pic.png" "$@" </dev/null >"$TR_DIR/cli.txt" 2>&1 ); }

draw_quit; draw_settle
DRAW_EXTRA_ARGS="$TR_DIR/pic.png"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "the picture"; assert_no_crash
key b; wait_for 0.3 "brush"
for i in 0 1 2 3 4 5; do click $(( CANVAS_CX - 40 + i * 16 )) "$CANVAS_CY"; wait_for 0.6 "a dab"; done

dk_park; key question; wait_for 1.0 "command palette"; type_text "View: Canvas Recording"; wait_for 0.6 "filtered"; key Return; wait_for 1.0 "the viewer"
tr_read; N="$T_OUT"; is "it starts with all of it" "$T_IN $T_OUT" "1 7"
if [[ "$N" == 7 ]]; then
info "--- 1. dragged"
tr_to $(( T_IX + 2 )) 3; is "the left marker at 3" "$T_IN $T_OUT $V_FI" "3 7 3"
tr_to $(( T_OX - 2 )) 5; is "the right marker at 5" "$T_IN $T_OUT $V_FI" "3 5 5"
screenshot "canvas-recording-trim"
info "--- 2. they do not cross"
tr_to $(( T_IX + 2 )) 7; is "the left one stops at the right one" "$T_IN $T_OUT" "5 5"
tr_to $(( T_IX + 2 )) 2; is "the two at one place: the left one comes away" "$T_IN $T_OUT" "2 5"
key Right; wait_for 0.3 "3"; key i; wait_for 0.3 "I"; tr_read; is "I: it begins here" "$T_IN $T_OUT" "3 5"
key End; wait_for 0.3 "the end"; key Left; wait_for 0.3 "4"; key o; wait_for 0.3 "O"; tr_read; is "O: it ends here" "$T_IN $T_OUT" "3 4"
key Right; wait_for 0.3 "5"; key o; wait_for 0.3 "O"; tr_read
info "--- 3. PLAY, Home, End"
key Home; wait_for 0.3 "Home"; tr_read; is "Home" "$V_FI" 3; key End; wait_for 0.3 "End"; tr_read; is "End" "$V_FI" 5
key space; wait_real 1.2 "it plays"; tr_read; is "PLAY stops at the marker" "$V_FI $V_PLAYING" "5 0"
info "--- 4. the files"
tr_export 2 "$TR_TAG-s.png"; tr_export 0 "$TR_TAG-a.apng"; tr_export 1 "$TR_TAG-g.gif"
is "EXPORT PNGS" "$(/bin/ls "$HOME/$TR_TAG"-s_*.png 2>/dev/null | wc -l | tr -d ' ')" 3
is "EXPORT APNG" "$(frames "$HOME/$TR_TAG-a.apng")" 3; is "EXPORT GIF" "$(frames "$HOME/$TR_TAG-g.gif")" 3
info "--- 5. the video"
if command -v ffmpeg >/dev/null 2>&1; then
    tr_export 3 "$TR_TAG-v.mp4"
    for (( i = 0; i < 100; i++ )); do [[ -f "$HOME/$TR_TAG-v.mp4" ]] && break; sleep 0.1; done; wait_for 0.5 "done"; tr_read; is "it is through" "$T_VID" 0
    is "the video: size, frames (3, the last 2 s long)" "$(ffprobe -v error -count_frames -select_streams v -show_entries stream=width,height,nb_read_frames -of csv=p=0 "$HOME/$TR_TAG-v.mp4" 2>/dev/null | tr -d '\r')" "160,120,22"
    ffmpeg -loglevel error -y -i "$HOME/$TR_TAG-v.mp4" -frames:v 1 "$TR_DIR/v1.png"
    off="$(magick compare -metric RMSE "$TR_DIR/v1.png" "$HOME/$TR_TAG-s_0001.png" null: 2>&1 | sed 's/.*(\(.*\)).*/\1/')"
    awk -v o="$off" 'BEGIN{exit !(o != "" && o < 0.04)}' && pass "its first picture is frame 3 (off by $off)" || fail "its first picture is off by '$off'"
    is "nothing unfinished is left" "$(/bin/ls "$HOME/$TR_TAG"-*.part.* 2>/dev/null | wc -l | tr -d ' ')" 0
else info "no ffmpeg here: the video is not looked at"; fi
info "--- 6. all of it again"
middle_click $(( V_X + (T_X1 + T_X9) / 2 )) $(( V_Y + T_Y + 3 )); wait_for 0.4 "all"; tr_read; is "a middle click" "$T_IN $T_OUT" "1 7"
fi
key Escape; wait_for 0.8 "closed"; key ctrl+s; wait_for 1.5 "saved"; assert_no_crash; draw_quit; draw_settle

info "--- 7. the command line"
mkdir -p "$TR_DIR/home" "$TR_DIR/all" "$TR_DIR/part"
tr_cli --export-recording "$TR_DIR/all/f.png"; tr_cli --export-recording "$TR_DIR/part/f.png" --recording-range 3-5
is "--recording-range 3-5" "$(/bin/ls "$TR_DIR/part" | wc -l | tr -d ' ') of $(/bin/ls "$TR_DIR/all" | wc -l | tr -d ' ')" "3 of 7"
for i in 1 2 3; do is "part $i is frame $(( i + 2 ))" "$(same "$TR_DIR/part/f_000$i.png" "$TR_DIR/all/f_000$(( i + 2 )).png") $(same "$HOME/$TR_TAG-s_000$i.png" "$TR_DIR/all/f_000$(( i + 2 )).png")" "0 0"; done
magick "$HOME/$TR_TAG-a.apng[0]" "$TR_DIR/a1.png" 2>/dev/null; magick "$HOME/$TR_TAG-g.gif[0]" "$TR_DIR/g1.png"
is "the GIF's first picture is frame 3" "$(same "$TR_DIR/g1.png" "$TR_DIR/all/f_0003.png")" 0
is "the APNG's first picture is frame 3" "$(same "$TR_DIR/a1.png" "$TR_DIR/all/f_0003.png")" 0
if command -v ffmpeg >/dev/null 2>&1; then
    tr_cli --export-recording "$TR_DIR/c.mp4" --recording-range 6- --recording-scale 2 --recording-fps 4
    is ".mp4, frames 6 and 7, 2 x, 4 a second (each shown 3 times)" "$(ffprobe -v error -count_frames -select_streams v -show_entries stream=width,height,r_frame_rate,nb_read_frames -of csv=p=0 "$TR_DIR/c.mp4" 2>/dev/null | tr -d '\r')" "320,240,12/1,27"
fi
tr_cli --export-recording "$TR_DIR/no.gif" --recording-range 9-12; [[ ! -f "$TR_DIR/no.gif" ]] && grep -q "frames 1 - 7" "$TR_DIR/cli.txt" && pass "a range that is none: $(tail -1 "$TR_DIR/cli.txt" | cut -c1-120)" || fail "9-12: $(tail -1 "$TR_DIR/cli.txt")"
tr_clean; rm -rf "$TR_DIR"
