#!/bin/bash
# =============================================================================
# anim-sound-ogg.sh - QA test: an OGG on the X-sheet has its waveform and is part of a mix
#   (ANIM_SND_ogg_load&; Rick 2026-12-27, SOUNDTRACK: "No waveform displayed"). QB64-PE's _MEMSOUND
#   gives no samples of an OGG. An OGG of DRAW's own music on track 1, a WAV on track 2, at -60 dB
# Dump: ANIMSND (... len peaks), ANIMSC (n sel track focus mixed skipped)
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt ONION_SKIN=0 LIGHTBOX=0 XSHEET=0 XSHEET_ROWS=SMALL XSHEET_ZOOM=0 XSHEET_NAME_WIDTH=0 XSHEET_SIZE=0 ANIM_SOUND_VOLUME=0
# QA-LAUNCH: self
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== Animation: an OGG has a waveform ==="
T="$(mktemp -d /tmp/draw-qa-ogg-XXXXXX)"
cp "$DRAW_ROOT/ASSETS/MUSIC/SEASONS/CHRISTMAS/2026/Pixel Christmas.ogg" "$T/song.ogg"
magick -size 128x16 xc:none -fill "#c04040" -draw "rectangle 3,4 8,9" "PNG32:$T/plain.png"
make_sheet() { # OUT CLIP... - a sheet of 8 frames with a clip on each track
    local out="$1"; shift
    python3 - "$T/tone.wav" "$@" > "$T/blob" <<'PY'
import math, struct, sys
sr = 44100; d = b''.join(struct.pack('<hh', *([int(30 * math.sin(2 * math.pi * 330 * i / sr))] * 2)) for i in range(sr // 3))
open(sys.argv[1], 'wb').write(b'RIFF' + struct.pack('<I', 36 + len(d)) + b'WAVEfmt ' + struct.pack('<IHHIIHH', 16, 1, 2, sr, sr * 4, 4, 16) + b'data' + struct.pack('<I', len(d)) + d)
c = [a.encode() for a in sys.argv[2:]]
s = struct.pack('<10h', 7, 16, 16, 0, 0, 8, 1, 10, 0, 0) + struct.pack('<4h', 0, 0, 0, 0) + struct.pack('<h', len(c[0])) + c[0] + struct.pack('<i', 0)
s += struct.pack('<h', len(c)) + b''.join(struct.pack('<hiiih', k + 1, 0, 0, 0, len(p)) + p for k, p in enumerate(c))
print(s.hex())
PY
    python3 "$DRAW_ROOT/QA/fixtures/png-chunk.py" put "$T/plain.png" "$out" drAn "$(cat "$T/blob")"; }
go() { draw_quit; draw_settle; DRAW_EXTRA_ARGS="$1"; draw_launch 15; DRAW_EXTRA_ARGS=""; wait_for 2.0 "loaded"; dk_begin; dk_park; dk_settle
    read -r _ _ _ _ _ LEN PK _ <<< "$(grep -m1 '^ANIMSND ' "$DK_DUMP")"; read -r _ N _ _ _ MIX SKIP _ <<< "$(grep -m1 '^ANIMSC ' "$DK_DUMP")"; }
make_sheet "$T/one.png" "$T/song.ogg"; go "$T/one.png"
(( ${PK:-0} > 1000 )) && pass "the OGG alone: $PK peaks, length $LEN" || fail "no waveform: '$PK' peaks"
key KP_8; wait_for 0.6 "the X-sheet"; dk_park; dk_settle; screenshot "anim-sound-ogg"
make_sheet "$T/two.png" "$T/song.ogg" "$T/tone.wav"; go "$T/two.png"
[[ "$N" == 2 && "$MIX" == -1 && "$SKIP" == 0 ]] && pass "with a WAV: one mix, none left out" || fail "clips '$N', mixed '$MIX', left out '$SKIP'"
assert_no_crash; rm -rf "$T"
