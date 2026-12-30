#!/bin/bash
# =============================================================================
# walkthrough-video.sh - QA test: a walkthrough saved as a video (TOOLS/WALK-VIDEO, GUI/WALK-WINDOW)
#   1. SAVE VIDEO... in the player: STILL TIME makes it shorter, SIZE changes what it becomes
#   2. MP4: a file of that size and length, its picture is the recording's
#   3. WEBM and GIF where there is an ffmpeg, greyed where there is none
#   4. PNG FRAMES: a folder with a file a picture; STOP leaves nothing behind
#      before: ABOUT how large and how long (WLV_try%), near what it becomes; nothing of the try is left
#   5. the choices are remembered, RESET; CLOSE goes back to the player
# Dump <dump>.artw: ARTWX state  ms of the video  parts of the plan  who makes it (1 ffmpeg, 2 the system, 3 DRAW)
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE ANTIALIAS=FALSE CANVAS_RECORDING=FALSE WALK_AREA=0 WALK_FPS=30 WALK_COUNTDOWN=0 WALK_LIVE=0 WALK_ZOOM=OFF|2.5|0.8|1.0|4|NEEDED WALK_SHOW=15 WALK_VIDEO_FORMAT=0 WALK_VIDEO_SIZE=1 WALK_VIDEO_QUALITY=1 WALK_VIDEO_STILL=1
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/art-window-lib.sh"
info "=== A walkthrough becomes a video ==="
WV="$(mktemp -d /tmp/draw-qa-walkv-XXXXXX)"
is() { if [[ "$2" == "$3" ]]; then pass "$1: $2"; else fail "$1: $2, not $3"; fi; }
wv_x() { aw_read; read -r V_ST V_MS V_N V_BY <<< "$(sed -n 's/^ARTWX //p' <<< "$AW")"; V_BY="${V_BY:-0}"; }
wv_done() { local i; for (( i = 0; i < 300; i++ )); do aw_read; [[ "$(aw_v WORKING)" == 2 ]] && return 0; [[ "$(aw_v WORKING)" == 0 && $i -gt 20 ]] && break; sleep 0.1; done; screenshot "video-not-done"; fail "the video did not get done: $(aw_s 1) / $(aw_s 2)"; return 1; }
wv_open() { aw_wait WALKTHROUGH; aw_click VIDEO; aw_wait SAVE_VIDEO; }
wv_has() { command -v "$1" >/dev/null 2>&1; }
# the picture at a time: the share (%) of its pixels that are the recording's, and how many more are black: VIDEO WALK W H MS
wv_like() {
    python3 -I "$DRAW_ROOT/QA/fixtures/walk-look.py" "$2" "$WV/rec.png" "$5" > /dev/null
    ffmpeg -loglevel error -y -ss "$(awk -v m="$5" 'BEGIN{printf "%.3f", m / 1000}')" -i "$1" -frames:v 1 -f rawvideo -pix_fmt rgb24 "$WV/a.raw"; ffmpeg -loglevel error -y -i "$WV/rec.png" -vf "crop=$3:$4:0:0" -frames:v 1 -f rawvideo -pix_fmt rgb24 "$WV/b.raw"
    python3 -I - "$WV/a.raw" "$WV/b.raw" <<'P'
import sys
a, b = (open(f, 'rb').read() for f in sys.argv[1:3]); n = min(len(a), len(b))
print(-1 if len(a) != len(b) or not n else sum(abs(a[i] - b[i]) < 14 for i in range(0, n, 7)) * 100 // len(range(0, n, 7)), sum(max(a[i:i + 3]) < 24 for i in range(0, n, 3)) - sum(max(b[i:i + 3]) < 24 for i in range(0, n, 3)))
P
}

info "--- a recording: a stroke, four seconds of nothing, a stroke"
DX=$CANVAS_CX; DY=$CANVAS_CY
key ctrl+alt+w; aw_wait WALK_RECORD; aw_click OK; wait_for 0.6 "it records"
key b; wait_for 0.3 "B"; drag $(( DX - 40 )) $(( DY - 10 )) $(( DX + 40 )) "$DY"; wait_real 4.2 "nothing happens"
drag $(( DX - 40 )) $(( DY + 10 )) $(( DX + 40 )) $(( DY + 20 )); wait_for 0.4 "a stroke"
key ctrl+alt+w; aw_wait WALKTHROUGH; long=$AW_SPAN

info "--- 1. what it becomes"
wv_open; snap_region 0 0 "$VP_W" "$VP_H" "video-window"
wv_x; short=$V_MS; (( long - short > 2000 )) && pass "SHORTEN: $long ms become $short" || fail "SHORTEN: $long ms, $short"
aw_click STILL_2; wv_x; (( V_MS < short )) && pass "CUT OUT: $V_MS" || fail "CUT OUT: $V_MS, SHORTEN $short"
aw_click STILL_0; wv_x; is "KEEP" "$V_MS" "$long"; aw_click STILL_1
aw_click FADES_2; is "FADES: at cuts too" "$(aw_v FADES)" 2; wv_x; is "it is as long as before" "$V_MS" "$short"; aw_click FADES_0
info "$(aw_s 1) / $(aw_s 2)"
size() { awk '{print $1, $3 + 0}' <<< "$(aw_s 1)"; }
aw_click SIZE_2; full="$(size)"; aw_click SIZE_3; sharp="$(size)"; info "SHARP: $sharp"; read -r w h <<< "$sharp"; read -r fw fh <<< "$full"
(( w % 2 == 0 && w <= fw && h <= fh && (w == fw || w >= fw * 2 / 5) )) && pass "SHARP: $w x $h of $full" || fail "SHARP: $w x $h of $full"
 aw_click SIZE_0; small="$(size)"; read -r w h <<< "$small"
(( w <= 1280 && h <= 720 && w % 2 == 0 && h % 2 == 0 )) && pass "720P: $w x $h (recorded: $full)" || fail "720P: $w x $h"
aw_click SIZE_2; read -r w h <<< "$full"
walk="$(/bin/ls "$XDG_DATA_HOME"/DRAW/WALKTHROUGHS/WALK-*.walk 2>/dev/null | tail -1)"

info "--- 2. MP4"
if [[ "$(aw_s 2)" == *"NOT HERE"* ]]; then
    info "no ffmpeg and no encoder of the system's: MP4 is greyed"; aw_click FORMAT_0; is "MP4 can't be picked" "$(aw_v FORMAT)" 3
else
    for (( i = 0; i < 150; i++ )); do aw_read; [[ "$(aw_v SUM3)" == ABOUT* ]] && break; sleep 0.1; done; about="$(aw_v SUM3)"
    [[ "$about" =~ ^ABOUT\ [0-9.]+\ (B|KB|MB)\.\ ABOUT\ .*SECONDS?\ TO\ MAKE$ ]] && pass "before: $about" || fail "no estimate: $about"
    [[ -z "$(/usr/bin/find "$XDG_CACHE_HOME" -name 'walk-try*' 2>/dev/null)" ]] && pass "nothing of the try is left" || fail "left: $(/usr/bin/find "$XDG_CACHE_HOME" -name 'walk-try*')"
    aw_click OK; wait_for 0.8 "the save dialog"; aw_save_as "$WV/v.mp4"; wv_done && pass "$(aw_s 1), $(aw_s 2)"
    est="$(awk '{print $2 * ($3 ~ /^MB/ ? 1048576 : $3 ~ /^KB/ ? 1024 : 1)}' <<< "$about")"; real="$(wc -c < "$WV/v.mp4" | tr -d " ")"
    awk -v e="$est" -v r="$real" 'BEGIN{exit !(e > r / 2 && e < r * 2)}' && pass "the estimate: $est of $real bytes" || fail "the estimate: $est, it became $real bytes"
    snap_region 0 0 "$VP_W" "$VP_H" "video-saved"
    [[ "$(head -c 8 "$WV/v.mp4" | tail -c 4)" == ftyp ]] && pass "an .mp4" || fail "no .mp4: $(/bin/ls -l "$WV")"
    [[ -e "$WV/v.part.mp4" ]] && fail "v.part.mp4 is left" || pass "nothing unfinished is left"
    if wv_has ffprobe && wv_has ffmpeg; then
        is "its size" "$(ffprobe -v error -select_streams v -show_entries stream=width,height -of csv=p=0 "$WV/v.mp4" | tr ',' ' ')" "$w $h"
        d="$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$WV/v.mp4" | awk '{printf "%d", $1 * 1000}')"
        (( d > short - 80 && d < short + 80 )) && pass "its length: $d ms" || fail "its length: $d ms, not $short"
        read -r p _ <<< "$(wv_like "$WV/v.mp4" "$walk" "$w" "$h" 60)"; (( p >= 93 )) && pass "$p% of its first picture is the recording's" || fail "only $p% of its first picture is the recording's"
        t="$(python3 -I "$DRAW_ROOT/QA/fixtures/walk-look.py" "$walk" | awk '$1 == "IN" && $3 == "B" && $4 == 1 {print $2; exit}')"
        read -r p k <<< "$(wv_like "$WV/v.mp4" "$walk" "$w" "$h" $(( t + 100 )))"; (( k < 4000 )) && pass "the ring round a click is see-through ($p% the recording's, $k more black)" || fail "a black square round the click: $k px"
    fi
    aw_click CANCEL; wv_open; is "it remembers AS RECORDED" "$(aw_v SIZE)" 2
fi

info "--- 3. WEBM, GIF"
aw_click SIZE_0; aw_click FORMAT_1
if [[ "$(aw_v FORMAT)" == 1 ]]; then
    aw_click OK; wait_for 0.8 "the save dialog"; aw_save_as "$WV/v.webm"; wv_done && pass "$(aw_s 1), $(aw_s 2)"
    [[ -s "$WV/v.webm" ]] && pass "a .webm" || fail "no .webm"
    aw_click OK; wv_open; aw_click FORMAT_2; aw_click OK; wait_for 0.8 "the save dialog"; aw_save_as "$WV/v.gif"; wv_done && pass "$(aw_s 1), $(aw_s 2)"
    is "a .gif" "$(head -c 6 "$WV/v.gif")" GIF89a
    read -r w h <<< "$small"; wv_has ffprobe && is "its size" "$(ffprobe -v error -show_entries stream=width,height -of csv=p=0 "$WV/v.gif" | tr ',' ' ')" "$w $h"
    aw_click OK; wv_open
else
    info "WEBM is greyed: $(aw_s 2)"; aw_click FORMAT_2; [[ "$(aw_v FORMAT)" == 2 ]] && fail "GIF without ffmpeg" || pass "GIF is greyed too"
fi

info "--- 4. PNG frames"
aw_click FORMAT_3; aw_click STILL_2; wv_x; n=$(( V_MS * 30 / 1000 )); mkdir "$WV/p"
pick_folder() { aw_click OK; wait_for 0.8 "the folder dialog"; key ctrl+l; wait_for 0.4 "the path field"; type_text "$1"; key Return; wait_for 0.8 "in it"; key Return; }
is "only the bar, unless asked" "$(aw_v SHOWIT)" 0; aw_click SHOWIT
aw_click STILL_0 # (all of the waiting: the Mac is done with the short one before STOP is pressed)
pick_folder "$WV/p"; wait_for 0.3 "begun"; aw_read; is "it works" "$(aw_v WORKING)" 1; is "SHOW THE PICTURE is on" "$(aw_v SHOWIT)" -1
aw_box PICT; px=$BX; py=$BY; pw=$BW; ph=$BH; (( pw > 100 && ph > 60 )) && pass "the picture has $pw x $ph" || fail "no picture: $px $py $pw $ph"
screenshot "video-picture"; snap_region "$px" "$py" "$pw" "$ph" "video-with-picture"; a="$SNAP_RESULT"; aw_click SHOWIT; wait_for 0.6 "only the bar"; snap_region "$px" "$py" "$pw" "$ph" "video-bar-only"; assert_regions_differ "$a" "$SNAP_RESULT" "the picture goes, the choices are back"; aw_read
(( $(aw_v WORKING) >= 1 )) && pass "it works on: $(aw_v WORKING)" || fail "it stopped by itself"
# (a fast computer with slow screenshots, the DAW, can be done before the click: that one closes the window.
#  Made again then, and stopped as soon as it has begun)
aw_click CANCEL; wait_for 0.4 "stopped"; aw_read
for t in 1 2 3; do
    [[ "$AW_ID" == SAVE_VIDEO ]] && break
    info "done before STOP: again"; mv "$WV/p" "$WV/p-$t"; mkdir "$WV/p"; wv_open; aw_click FORMAT_3; aw_click STILL_0; pick_folder "$WV/p"; aw_click CANCEL; wait_for 0.4 "stopped"; aw_read
done
is "STOP: back to the choices" "$(aw_v WORKING) $AW_ID" "0 SAVE_VIDEO"; is "and nothing is left" "$(/bin/ls "$WV/p" | wc -l | tr -d ' ')" 0
aw_click STILL_2; pick_folder "$WV/p"; wv_done; got="$(/bin/ls "$WV/p"/*/*.png 2>/dev/null | wc -l | tr -d ' ')"
(( got >= n - 1 && got <= n + 1 )) && pass "$got files" || fail "$got files, not $n"
[[ "$(/bin/ls "$WV/p"/*/ | head -1)" == 00001.png ]] && pass "the first is 00001.png" || fail "the first is not 00001.png"

info "--- 5. back"
aw_click OK; wv_open; is "remembered" "$(aw_v FORMAT)$(aw_v STILL)" 32; aw_click RESET; is "RESET: SIZE QUALITY STILL" "$(aw_v SIZE)$(aw_v QUALITY)$(aw_v STILL)" 311
key Escape; aw_wait WALKTHROUGH && pass "Esc: the player again"; aw_click OK; aw_read; is "closed" "$AW_ON" 0

info "--- 6. SHARP on a recording whose dots are 4 px: half as large, not a sixteenth"
WF="$(/bin/ls "$XDG_DATA_HOME"/DRAW/WALKTHROUGHS/WALK-*.walk | tail -1)"
LC_ALL=C sed 's/^SCALE=[0-9]*/SCALE=4/' "$WF" > "$WF.n"; if (( $(wc -c < "$WF.n") == $(wc -c < "$WF") )); then mv "$WF.n" "$WF"; else mv "$WF.n" "$WV/"; fail "the head has another length"; fi
aw_cmd "Walkthrough: Open"; wait_for 0.8 "the file dialog"; hover 300 240; aw_open_file "$(aw_one "$WF")"; wv_open; aw_click SIZE_2; full="$(size)"; aw_click SIZE_3; read -r w h <<< "$(size)"; read -r fw fh <<< "$full"
is "SHARP of $full" "$w $h" "$(( fw / 4 * 2 )) $(( fh / 4 * 2 / 2 * 2 ))"
aw_click FORMAT_3; aw_click STILL_2; mkdir "$WV/q"; pick_folder "$WV/q"; wv_done
python3 -I - "$WV/q"/*/00001.png <<'E2' && pass "the whole window is in it" || fail "only a part of the window is in it"
import sys, zlib, struct
b = open(sys.argv[1], 'rb').read(); w, h = struct.unpack('>II', b[16:24]); n = 3 if b[25] == 2 else 4; i = 8; z = b''
while i < len(b):
    l = struct.unpack('>I', b[i:i+4])[0]
    if b[i+4:i+8] == b'IDAT': z += b[i+8:i+8+l]
    i += 12 + l
d = zlib.decompress(z); s = w * n + 1; p = bytearray(s); rows = []
for y in range(h):
    r = bytearray(d[y*s:y*s+s]); f = r[0]
    for x in range(1, s):
        a = r[x-n] if x > n else 0; u = p[x]; c = p[x-n] if x > n else 0
        if f == 1: q = a
        elif f == 2: q = u
        elif f == 3: q = (a + u) // 2
        elif f == 4: t = a + u - c; q = min((abs(t-a), 0, a), (abs(t-u), 1, u), (abs(t-c), 2, c))[2]
        else: q = 0
        r[x] = (r[x] + q) & 255
    rows.append(bytes(r[1:])); p = r
# the canvas stands in the middle (its checkers), the menu bar at the top is one light row
top = rows[h // 90]; print(w, h, top[:3], rows[h // 2][w // 2 * n:w // 2 * n + 3])
light = sum(1 for x in range(0, w) if top[x * n] > 90) / w
sys.exit(0 if light > .5 else 1)
E2
aw_click OK; aw_wait WALKTHROUGH; aw_click OK
assert_no_crash
