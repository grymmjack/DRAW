#!/bin/bash
# DEV/code-layers/balldrop-demo.sh - builds SAMPLES/CODE-LAYERS/BALLDROP-DEMO.draw (240
# frames, five keyed values, its soundtrack BALLDROP-DEMO.ogg) and an animated GIF of it:
#   1. a batch DRAW makes a .draw of the size of the sheet with the code layer in it
#   2. balldrop-demo.py puts the frames, the soundtrack, the values and the keys in
#   3. DRAW opens it offscreen, draws every frame, saves (run by the QA harness)
#   BD_KEEP=1 leaves the work folder. Needs QB64-PE, ffmpeg, make's DRAW.run.
set -uo pipefail
FF=; for f in "${FFMPEG:-}" $(which -a ffmpeg) ; do [ -x "$f" ] && "$f" -hide_banner -encoders 2>/dev/null | grep -q libvorbis && { FF=$f; break; }; done
[ -n "$FF" ] || { echo "NO FFMPEG WITH LIBVORBIS (SET FFMPEG=)"; exit 1; }
R=$(cd "$(dirname "$0")/../.." && pwd); D="$R/SAMPLES/CODE-LAYERS"; BIN=${DRAW_BIN:-$R/DRAW.run}
QB=${QB64PE:-$HOME/git/qb64pe/qb64pe}; WORK=$(mktemp -d /tmp/draw-balldrop-XXXXXX); P="$R/DEV/code-layers/balldrop-demo.py"
mkdir "$WORK/sheet"
cp -r "$D"/BALLDROP{.draw.bas,.html,.css} "$D/DRAW-LAYER.BM" "$WORK/"
"$QB" -w -x "$WORK/BALLDROP.draw.bas" -o "$WORK/bd" >"$WORK/qb.txt" || { tail "$WORK/qb.txt"; exit 1; }
mapfile -t ARGS < <(python3 "$P" --args)
"$WORK/bd" --wav "$WORK/s.wav" -5 30 "${ARGS[@]}" && "$FF" -v error -y -i "$WORK/s.wav" -af afade=t=out:st=29.2:d=0.8 -c:a libvorbis -q:a 5 "$WORK/BALLDROP-DEMO.ogg" || exit 1
"$R/DEV/code-layers/form-values" "$D/BALLDROP.draw.bas" >"$WORK/form.txt" || exit 1
sed "s/^'\$DRAW:SIZE 320 200/'\$DRAW:SIZE 3840 4000/" "$D/BALLDROP.draw.bas" >"$WORK/sheet/BALLDROP.draw.bas"
cp "$D/BALLDROP.html" "$D/BALLDROP.css" "$WORK/sheet/"
OFFDRAW_TIMEOUT=110 "$R/DEV/offdraw.sh" "$BIN" --option "CODE_QB64PE=$QB" "$WORK/sheet/BALLDROP.draw.bas" --export "$WORK/sheet.draw" >"$WORK/batch.txt" 2>&1
[ -s "$WORK/sheet.draw" ] || { tail "$WORK/batch.txt"; exit 1; }
python3 "$P" "$WORK/sheet.draw" "$WORK/BALLDROP-DEMO.draw" "$D/BALLDROP.draw.bas" "$WORK/form.txt" || exit 1
cat >"$R/QA/tests/zz-balldrop-demo.sh" <<'T'
#!/bin/bash
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt LAYER_PROPS_PANEL=TRUE ONION_SKIN=0 LIGHTBOX=0 XSHEET=0 XSHEET_NAME_WIDTH=0 XSHEET_SIZE=62 XSHEET_ROWS=TEXT ANIM_SOUND_VOLUME=0
# QA-LAUNCH: self
bd_l() { grep -m1 "^$1 " "$DRAW_ROOT/QA/.dock-dump.txt" 2>/dev/null; }
bd_s() { { hover 300 250; wait_for 0.15 r; hover 305 252; wait_for 0.15 r; } >&2; }
export XDG_DATA_HOME="$BD_WORK/data" DRAW_DATA_DIR="$BD_WORK/data/DRAW"; mkdir -p "$DRAW_DATA_DIR/CODE-LAYERS"
md5sum "$BD_WORK/BALLDROP.draw.bas" | cut -c1-32 >"$DRAW_DATA_DIR/CODE-LAYERS/TRUSTED.txt"
DRAW_EXTRA_ARGS="--option CODE_QB64PE=$BD_QB $BD_WORK/BALLDROP-DEMO.draw"; draw_launch 20; wait_for 2.0 "open"
# it draws every frame as it opens; if not, its row's code button does
wait_real 4 "open"; bd_s; read -r _ J N _ <<< "$(bd_l CLAYJ)"; N0=0
if [[ "$J" == 0 && "${N:-0}" == 0 ]]; then
    read -r BX BY <<< "$(awk '$1 == "LMARK" && $8 == 0 && $3 == 1 { print $4 + int($6 / 2), $5 + int($7 / 2); exit }' "$DRAW_ROOT/QA/.dock-dump.txt")"
    click "$BX" "$BY"; wait_for 1.0 "code button"
fi
t=0; while (( t < 200 )); do bd_s; read -r _ J N _ <<< "$(bd_l CLAYJ)"; [[ "$J" == 0 && "${N:-0}" -ge $(( N0 + 1 )) ]] && break; sleep 1; t=$((t+1)); done
info "renders $N after $t"; bd_l CLAY; bd_l ANIM; bd_l ANIMSND
[[ "${N:-0}" -ge $(( N0 + 1 )) ]] && pass "every frame drawn" || fail "frames drawn: $N"
park_mouse; wake_draw; key ctrl+s; wait_real 6 "save"; bd_s; assert_no_crash
park_mouse; key KP_8; wait_for 1.5 xsheet; click 177 40; wait_for 1.5 lanes; bd_s; screenshot bd-demo
draw_quit; draw_settle
T
GIF_ARGS=(--export-anim "$WORK/BALLDROP-DEMO.gif")
( cd "$R/QA" && BD_WORK="$WORK" BD_QB="$QB" DRAW_BIN="$BIN" timeout 420 ./draw-qa.sh --rerun-passed tests/zz-balldrop-demo.sh ) 2>&1 | sed 's/\x1b\[[0-9;]*m//g' | grep -E "PASS|FAIL|Results|renders|ANIMSND|CLAY|LMARK|button|Screenshot"
rm -f "$R/QA/tests/zz-balldrop-demo.sh"
python3 "$P" --shrink "$WORK/BALLDROP-DEMO.draw" || exit 1
OFFDRAW_TIMEOUT=110 "$R/DEV/offdraw.sh" "$BIN" "$WORK/BALLDROP-DEMO.draw" "${GIF_ARGS[@]}" 2>&1 | grep -E "wrote|FAILED"
cp "$WORK/BALLDROP-DEMO.draw" "$WORK/BALLDROP-DEMO.ogg" "$D/"
[ -n "${BD_KEEP:-}" ] && echo "WORK $WORK" || rm -rf "$WORK"
ls -la "$D"/BALLDROP-DEMO.*
