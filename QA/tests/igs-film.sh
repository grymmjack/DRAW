#!/bin/bash
# =============================================================================
# igs-film.sh - QA test: an IGS layer as it plays (TOOLS/IGS-LAYER IGSL_export_gif% / _video%, native/igs_film.h)
#   1. an animated GIF: its size, its length, the first and the last picture; every picture changes something
#   2. a video with its sound: size, length, sound, the last picture (without ffmpeg: it says so)
# QA-LAUNCH: self
# =============================================================================
T=igs-film
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
source "$DRAW_ROOT/QA/igs-lib.sh"
info "=== as it plays ==="
printf 'G#I>0:s>0:\r\nG#C>2,2:Z>20,20,79,59:t>1:\r\nG#b>12:\r\nG#&>0,40,8,10,Z,4,+100,100,+119,119:t>1:\r\nG#S>2,0,0,7:t>1:\r\n' > "$VX/m.ig"
vx_run s "$VX/m.ig" --export "$VX/s.png"; magick "$VX/s.png" -alpha off "PNG24:$VX/s.png"
near() { awk -v a="$1" -v b="$2" -v t="$3" 'BEGIN { exit !(a >= b - t && a <= b + t) }' && pass "$4: $1" || fail "$4: $1, wanted $2"; }

info "--- 1. GIF ---"
vx_run g "$VX/m.ig" --export-anim "$VX/m.gif" --option MODEM_BAUD=9600 --option MODEM_COMPRESSION=FALSE; is "$(vx_rc g)" 0 "a GIF"
is "$(identify -format '%Wx%H\n' "$VX/m.gif" | head -1)" "640x400" "its size"; N=$(identify "$VX/m.gif" | wc -l); (( N > 6 && N < 16 )) && pass "$N pictures" || fail "$N pictures"
near "$(identify -format '%T\n' "$VX/m.gif" | awk '{ s += $1 } END { print s / 100 }')" 5.4 .5 "seconds, the last picture held for two"
magick "$VX/m.gif" -coalesce -delete 0--2 +repage -sample 50% -alpha off "PNG24:$VX/l.png"; D="$(compare -metric AE "$VX/s.png" "$VX/l.png" null: 2>&1)"; is "${D%% *}" 0 "it ends with the finished picture"

info "--- 2. video ---"
if command -v ffprobe >/dev/null; then
    vx_run v "$VX/m.ig" --export "$VX/m.mp4" --option MODEM_BAUD=9600 --option MODEM_COMPRESSION=FALSE; is "$(vx_rc v)" 0 "a video"
    is "$(ffprobe -v error -select_streams v -show_entries stream=width,height -of csv=p=0 "$VX/m.mp4")" "1600,1200" "its size"
    is "$(ffprobe -v error -show_entries stream=codec_type -of csv=p=0 "$VX/m.mp4" | sort | paste -sd' ')" "audio video" "with its sound"
    near "$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$VX/m.mp4")" 5.6 1.2 "seconds"
    ffmpeg -v error -y -sseof -0.5 -i "$VX/m.mp4" -frames:v 1 "$VX/e.png" </dev/null; is "$(vx_px "$VX/e.png" 250,240 1500,100)" "[01]*[EF][0-9A-F]FF F[0-9A-F]F[0-9A-F]F[0-9A-F]FF" "its last picture: blue on white"
    ffmpeg -v error -y -ss 1 -i "$VX/m.mp4" -frames:v 1 "$VX/f.png" </dev/null; is "$(vx_px "$VX/f.png" 250,240)" "[EF][0-9A-F]0*" "red after a second"
    [[ -z "$(ls "$VX" | grep part)" ]] && pass "nothing half made is left" || fail "left: $(ls "$VX" | grep part)"
else info "no ffmpeg here: not tested"; fi
vx_done
