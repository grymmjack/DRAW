#!/bin/bash
# =============================================================================
# cli-no-window.sh - QA test: a command-line run that only writes a file opens no window (CORE/CLI CLI_no_window%)
#   1. --export, --export-layers: no window on the display while they run, exit 0 (DRAW_WINDOW=1 = with
#      the window, as before: shows that the watcher sees one), the same picture either way
#   2. no display at all: --export works; a shader layer says why it cannot be drawn
#   3. a shader on a display is drawn, the same with and without DRAW_WINDOW=1
#   4. such a run on a new machine writes no DRAW.cfg (the first real start looks at the screen)
# QA-LAUNCH: self
# QA-OS: linux
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
info "=== command-line runs without a window ==="
is() { if [[ "$2" == "$3" ]]; then pass "$1: $2"; else fail "$1: $2, not $3"; fi; }
wins() { xwininfo -root -tree 2>/dev/null | awk '/^ +0x/ && !/1x1\+/ && !/10x10\+/' | sort -u | wc -l; }
B0=$(wins)
watch() { local tag="$1"; shift; : > "$VX/w-$tag"; ( while [[ ! -e "$VX/w-$tag.end" ]]; do wins >> "$VX/w-$tag"; sleep 0.02; done ) & local wp=$!; "$@"; touch "$VX/w-$tag.end"; wait $wp; W=$(sort -n "$VX/w-$tag" | tail -1); L=$(wc -l < "$VX/w-$tag"); }
magick -size 40x30 gradient:red-blue "$VX/a.png"
same() { [[ "$(magick "$1" rgba:- | md5sum)" == "$(magick "$2" rgba:- | md5sum)" ]] && pass "$3" || fail "$3: not the same picture"; }

info "--- 1. nothing on the display"
DRAW_WINDOW=1 watch shown vx_run shown "$VX/a.png" --export "$VX/shown.png"; is "DRAW_WINDOW=1: exit code" "$(vx_rc shown)" 0
(( W > B0 )) && pass "DRAW_WINDOW=1 shows its window (the watcher sees it: $B0 -> $W)" || fail "the watcher saw no window ($B0 -> $W in $L looks)"
watch hid vx_run hid "$VX/a.png" --export "$VX/hid.png"; is "--export: exit code" "$(vx_rc hid)" 0; is "--export: windows on the display in $L looks" "$W" "$B0"
same "$VX/shown.png" "$VX/hid.png" "the same picture either way"
watch lay vx_run lay "$VX/a.png" --export-layers "$VX/lay"; is "--export-layers: exit code" "$(vx_rc lay)" 0; is "--export-layers: windows on the display" "$W" "$B0"
[[ -n "$(/bin/ls "$VX/lay" 2>/dev/null)" ]] && pass "--export-layers wrote $(/bin/ls "$VX/lay" | wc -l) file(s)" || fail "--export-layers wrote nothing"

info "--- 2. no display"
SH="$(/bin/ls "$DRAW_ROOT"/ASSETS/SHADERS/GENERATE/*.frag | head -1)"
( unset DISPLAY WAYLAND_DISPLAY; vx_run nod "$VX/a.png" --export "$VX/nod.png" ); is "no display, --export: exit code" "$(vx_rc nod)" 0; same "$VX/nod.png" "$VX/hid.png" "no display: the same picture"
( unset DISPLAY WAYLAND_DISPLAY; vx_run nos "$VX/a.png" --shader "$SH" --export "$VX/nos.png" ); [[ "$(vx_rc nos)" == 1 && "$(cat "$VX/nos.out")" == *"needs a display"* ]] && pass "no display, a shader: $(grep -a 'needs a display' "$VX/nos.out" | sed 's/\x1b\[[0-9;]*m//g')" || fail "no display, a shader: exit $(vx_rc nos), [$(vx_said nos)]"

info "--- 3. a shader"
vx_run s1 "$VX/a.png" --shader "$SH" --export "$VX/s1.png"; DRAW_WINDOW=1 vx_run s2 "$VX/a.png" --shader "$SH" --export "$VX/s2.png"
is "a shader: exit code" "$(vx_rc s1)" 0; same "$VX/s1.png" "$VX/s2.png" "a shader ($(basename "$SH")) is drawn the same without the window"
[[ "$(magick "$VX/s1.png" rgba:- | md5sum)" != "$(magick "$VX/hid.png" rgba:- | md5sum)" ]] && pass "and it is there" || fail "the shader changed nothing"

info "--- 4. a new machine"
[[ -z "$(find "$VX"/home/{hid,lay,nod,s1} -name 'DRAW*.cfg' 2>/dev/null)" ]] && pass "no config was written" || fail "it wrote $(find "$VX"/home/{hid,lay,nod,s1} -name 'DRAW*.cfg' | head -1)"
vx_done
info "=== command-line runs without a window: done ==="
