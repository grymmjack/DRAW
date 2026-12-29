#!/bin/bash
# =============================================================================
# walkthrough-video-sound.sh - QA test: a sound file under a walkthrough's video (WLV_sound&, vdo_wav)
#   1. SOUND FILE... opens a file dialog; its name and length show; NONE takes it away; greyed for GIF
#   2. a sound longer than the video: cut to it and faded out; an .mp4 with one AAC track, as loud as the file
#   3. a file that is no sound is refused
#   4. a sound shorter than the video: the video keeps its length
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE ANTIALIAS=FALSE CANVAS_RECORDING=FALSE WALK_AREA=0 WALK_FPS=30 WALK_COUNTDOWN=0 WALK_LIVE=0 WALK_ZOOM=OFF|2.5|0.8|1.0|4|NEEDED WALK_SHOW=15 WALK_VIDEO_FORMAT=0 WALK_VIDEO_SIZE=0 WALK_VIDEO_QUALITY=0 WALK_VIDEO_STILL=0
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/art-window-lib.sh"
source "$DRAW_ROOT/QA/box-lib.sh"
info "=== A video with sound ==="
WS="$(mktemp -d /tmp/draw-qa-walks-XXXXXX)"
is() { if [[ "$2" == "$3" ]]; then pass "$1: $2"; else fail "$1: $2, not $3"; fi; }
near() { if awk -v a="$2" -v b="$3" -v t="$4" 'BEGIN{exit !(a >= b - t && a <= b + t)}'; then pass "$1: $2"; else fail "$1: $2, not $3 (+-$4)"; fi; }
ws_done() { local i; for (( i = 0; i < 300; i++ )); do aw_read; [[ "$(aw_v WORKING)" == 2 ]] && return 0; [[ "$(aw_v WORKING)" == 0 && $i -gt 20 ]] && break; sleep 0.1; done; screenshot "not-done"; fail "the video did not get done: $(aw_s 1) / $(aw_s 2)"; return 1; }
ws_probe() { ffprobe -v error -show_entries "$1" -of csv=p=0 "${@:3}" "$2" | tr '\n' ' ' | sed 's/ *$//'; }
# a tone of SECONDS, into its own folder: the file dialog takes the one that is there
tone() { mkdir "$WS/$1"; python3 -I - "$WS/$1/$1.wav" "$2" <<'P'
import sys, math, struct, wave
w = wave.open(sys.argv[1], 'wb'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(22050)
w.writeframes(b''.join(struct.pack('<h', int(16000 * math.sin(i * 2 * math.pi * 440 / 22050))) for i in range(int(22050 * float(sys.argv[2])))))
P
}
tone long 20; tone short 1.5; mkdir "$WS/bad"; echo "not a sound" > "$WS/bad/bad.wav"

DX=$CANVAS_CX; DY=$CANVAS_CY
key ctrl+alt+w; aw_wait WALK_RECORD; aw_click OK; wait_for 0.6 "it records"
key b; wait_for 0.3 "B"; drag $(( DX - 40 )) $(( DY - 10 )) $(( DX + 40 )) "$DY"; wait_real 2 "a while"; click "$DX" $(( DY + 20 )); wait_real 0.6 "a dab"
key ctrl+alt+w; aw_wait WALKTHROUGH; aw_click VIDEO; aw_wait SAVE_VIDEO; ms="$(sed -n 's/^ARTWX [-0-9]* \([0-9]*\).*/\1/p' <<< "$AW")"; info "the video is $ms ms long"
if [[ "$(aw_s 2)" == *"NOT HERE"* ]]; then info "no ffmpeg and no encoder of the system's: nothing to put sound under"; aw_click CANCEL; aw_wait WALKTHROUGH; aw_click OK; return 0 2>/dev/null || exit 0; fi

info "--- 1. picking it"
is "none at first" "$(aw_v SOUND) [$(aw_v SNDTEXT)]" "0 []"
aw_click SOUND_1; wait_for 0.8 "the file dialog"; key Escape; wait_for 0.6 "closed"; aw_read; is "Esc: still none" "$(aw_v SOUND) [$(aw_v SNDTEXT)]" "0 []"
pick() { aw_click SOUND_1; wait_for 0.8 "the file dialog"; aw_open_file "$1"; aw_read; }
pick "$WS/long"; is "its name and length" "$(aw_v SOUND) [$(aw_v SNDTEXT)]" "1 [long.wav, 0:00:20.0]"
snap_region 0 0 "$VP_W" "$VP_H" "video-sound"
aw_click SOUND_0; is "NONE" "$(aw_v SOUND) [$(aw_v SNDTEXT)]" "0 []"
if [[ "$(aw_s 2)" != *"NEED FFMPEG"* ]]; then aw_click FORMAT_2; aw_click SOUND_1; is "a GIF has none" "$(aw_v SOUND) $AW_ID" "0 SAVE_VIDEO"; aw_click FORMAT_0; fi

info "--- 2. longer than the video"
pick "$WS/long"; aw_click OK; wait_for 0.8 "the save dialog"; aw_save_as "$WS/v.mp4"; ws_done && pass "$(aw_s 1), $(aw_s 2)"
if command -v ffprobe >/dev/null && command -v ffmpeg >/dev/null; then
    is "a picture and a sound track" "$(ws_probe stream=codec_name "$WS/v.mp4" -select_streams a)" aac
    v="$(ws_probe stream=duration "$WS/v.mp4" -select_streams v)"; a="$(ws_probe stream=duration "$WS/v.mp4" -select_streams a)"
    near "the video's length" "$v" "$(awk -v m="$ms" 'BEGIN{print m / 1000}')" 0.1; near "the sound is cut to it" "$a" "$v" 0.15
    loud() { ffmpeg -hide_banner -ss "$1" -t "$2" -i "$WS/v.mp4" -vn -af volumedetect -f null - 2>&1 | sed -n 's/.*max_volume: \(.*\) dB/\1/p'; }
    near "as loud as the file (dB)" "$(loud 0.5 1)" -6.2 1; e="$(loud "$(awk -v v="$v" 'BEGIN{print v - 0.12}')" 0.1)"
    awk -v e="$e" 'BEGIN{exit !(e < -15)}' && pass "faded out at the end: $e dB" || fail "not faded: $e dB"
fi

info "--- 3. no sound"
aw_click CANCEL; aw_wait WALKTHROUGH; aw_click VIDEO; aw_wait SAVE_VIDEO; is "it is still chosen" "$(aw_v SNDTEXT)" "long.wav, 0:00:20.0"
pick "$WS/bad"; bx_wait "*"; key Return; bx_gone; aw_read; is "refused: the one before stays" "$(aw_v SNDTEXT)" "long.wav, 0:00:20.0"

info "--- 4. shorter than the video"
pick "$WS/short"; aw_click OK; wait_for 0.8 "the save dialog"; aw_save_as "$WS/s.mp4"; ws_done && pass "$(aw_s 1), $(aw_s 2)"
if command -v ffprobe >/dev/null; then
    near "the video keeps its length" "$(ws_probe stream=duration "$WS/s.mp4" -select_streams v)" "$(awk -v m="$ms" 'BEGIN{print m / 1000}')" 0.1
    near "the sound has its own" "$(ws_probe stream=duration "$WS/s.mp4" -select_streams a)" 1.5 0.15
fi
aw_click CANCEL; aw_wait WALKTHROUGH; aw_click OK
assert_no_crash
