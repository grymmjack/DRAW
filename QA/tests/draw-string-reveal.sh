#!/bin/bash
# =============================================================================
# draw-string-reveal.sh — QA test: a DRAW STRING layer's REVEAL (LAYER PROPERTIES > REVEAL,
# --draw-string-set REVEAL=...; TOOLS/DRAW-STR-RUN DSTRX_reveal% / DSTRX_reveal_paint /
# DSTRX_sheet_watch; PLANS/DRAW-STRING.md phase 7): on a document with frames each frame
# draws more of the string, in its cell.
#   1. EVEN over 4 frames, a 10 x 10 square (4 lines): 11 / 21 / 31 / 40 pixels
#   2. PER FRAME, REVEAL_N=1 over 6 frames: one line more a frame, then the square held
#   3. only drawing commands count (C and BM do not): EVEN over 2 frames of
#      C R10 BM C D10 - 11 then 22
#   4. REVEAL OFF on the same frames: drawn once, on the whole sheet, as before
#   5. the GUI: a frame inserted - the layer is drawn again for 5 frames (DSRV: the lit
#      pixels per cell), EVEN spread over them; Ctrl+Z back to 4
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE DOCK_DUMP=QA/.dock-dump.txt
# QA-TIMEOUT: 300
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== DRAW STRING reveal over the frames ==="

TC="$(mktemp -d /tmp/draw-qa-dsrv-XXXXXX)"
mkdir -p "$TC/home"
D="$DRAW_ROOT/QA/.dock-dump.txt"

run() { local t=$1; shift; ( cd "$DRAW_ROOT"; mkdir -p "$TC/home/$t"; HOME="$TC/home/$t" XDG_CONFIG_HOME="$TC/home/$t/.config" APPDATA="$TC/home/$t/.config" XDG_DATA_HOME="$TC/home/$t/.local/share" DRAW_DATA_DIR="$TC/home/$t/.local/share/DRAW" \
        XDG_CACHE_HOME="$TC/home/$t/.cache" LOCALAPPDATA="$TC/home/$t/.cache" timeout --foreground -k 5 120 "$DRAW_BIN" "$@" </dev/null >"$TC/$t.out" 2>&1; echo $? > "$TC/$t.rc" ); }
rc() { cat "$TC/$1.rc" 2>/dev/null; }
said() { grep -v '^$' "$TC/$1.out" | sed 's/\x1b\[[0-9;]*m//g' | tail -1; }
frames() { local f o=""; for f in "$TC/$1"_*.png; do o="$o $(magick "$f" -alpha extract -threshold 50% -format '%[fx:round(mean*w*h)]' info:)"; done; echo "${o# }"; }
NEW() { echo --new vga --new-set WIDTH=32 --new-set HEIGHT=32 --new-set FRAMES=$1; }
SQ=(--draw-string "R10 D10 L10 U10" --draw-string-set X=5 --draw-string-set Y=5)

run even $(NEW 4) "${SQ[@]}" --draw-string-set REVEAL=EVEN --export-anim "$TC/even.png"
[[ "$(rc even)" == 0 && "$(frames even)" == "11 21 31 40" ]] && pass "EVEN over 4 frames: one line more each frame (11 21 31 40)" || fail "even: exit $(rc even), [$(frames even)], $(said even)"
run per $(NEW 6) "${SQ[@]}" --draw-string-set REVEAL=PER\ FRAME --draw-string-set REVEAL_N=1 --export-anim "$TC/per.png"
[[ "$(rc per)" == 0 && "$(frames per)" == "11 21 31 40 40 40" ]] && pass "PER FRAME (1 a frame) over 6: then the square held (11 21 31 40 40 40)" || fail "per: exit $(rc per), [$(frames per)], $(said per)"
run cmd $(NEW 2) --draw-string "C4 R10 BM+5,+0 C2 D10" --draw-string-set X=5 --draw-string-set Y=5 --draw-string-set REVEAL=EVEN --export-anim "$TC/cmd.png"
[[ "$(rc cmd)" == 0 && "$(frames cmd)" == "11 22" ]] && pass "only drawing commands count (C, BM do not): 11 then 22" || fail "cmd: exit $(rc cmd), [$(frames cmd)], $(said cmd)"
run off $(NEW 4) "${SQ[@]}" --export-anim "$TC/off.png"
[[ "$(rc off)" == 0 && "$(frames off)" == "40 0 0 0" ]] && pass "REVEAL OFF: drawn once on the sheet, as before (40 0 0 0)" || fail "off: exit $(rc off), [$(frames off)], $(said off)"

# -- the GUI: a frame inserted --
dsrv() { grep -m1 '^DSRV ' "$D" | cut -d' ' -f3-; }
st() { { hover 300 250; wait_for 0.15 "render"; hover 305 252; wait_for 0.15 "render"; } >&2; }
ds_cmd() {
    local try ok=0
    for try in 1 2 3; do
        park_mouse; key question; wait_for 1.0 "Command palette"
        grep -q '^POPUP cmdpalette' "$D" 2>/dev/null && { ok=1; break; }
        st; grep -q '^POPUP cmdpalette' "$D" 2>/dev/null && { ok=1; break; }
    done
    (( ok )) || { info "no palette for '$1'"; return 1; }
    type_text "$1"; wait_for "$(awk -v n=${#1} 'BEGIN{printf "%.1f", 0.6 + n * 0.08}')" "Filtered"
    key Return; wait_for 1.0 "$1"
}
draw_quit
draw_settle
DRAW_EXTRA_ARGS="$(NEW 4) --draw-string R10D10L10U10 --draw-string-set X=5 --draw-string-set Y=5 --draw-string-set REVEAL=EVEN"
draw_launch 15
wait_for 1.5 "launched"
assert_no_crash
st
[[ "$(dsrv)" == "11 21 31 40" ]] && pass "opened: DSRV 11 21 31 40" || fail "opened: DSRV [$(dsrv)]"
ds_cmd "insert frame after"; st; st
[[ "$(dsrv)" == "11 21 21 31 40" ]] && pass "a frame inserted: drawn again over 5 frames (11 21 21 31 40)" || fail "after insert: DSRV [$(dsrv)]"
key ctrl+z; wait_for 0.8 "undo"; st; st
[[ "$(dsrv)" == "11 21 31 40" ]] && pass "Ctrl+Z: 4 frames again (11 21 31 40)" || fail "after Ctrl+Z: DSRV [$(dsrv)]"
assert_no_crash
rm -rf "$TC"
draw_quit
DRAW_EXTRA_ARGS=""
info "=== DRAW STRING reveal PASSED ==="
