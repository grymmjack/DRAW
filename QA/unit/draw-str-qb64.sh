#!/bin/bash
# QA/unit/draw-str-qb64.sh - Copy as QB64 (TOOLS/DRAW-STR DSTR_qb64$) for real: builds
# draw-str-unit.bas, which writes every "copy:" case's code into one program (each case's
# pixel checksum the layer's own), compiles that with qb64pe and runs it - every case must
# compile and draw the same pixels. Headless (no window). Exit 0 = all the same.
#   QA/unit/draw-str-qb64.sh [QB64PE]      (default ~/git/qb64pe/qb64pe)
set -euo pipefail
QB=${1:-$HOME/git/qb64pe/qb64pe}
HERE=$(cd "$(dirname "$0")" && pwd)
T=$(mktemp -d "${TMPDIR:-/tmp}/draw-str-qb64.XXXXXX"); trap 'rm -rf "$T"' EXIT
"$QB" -w -x -o "$T/unit.run" "$HERE/draw-str-unit.bas" >"$T/unit.log" 2>&1 || { tail -5 "$T/unit.log"; exit 2; }
DSTR_QB64_OUT="$T/copy.bas" env -u DISPLAY -u WAYLAND_DISPLAY "$T/unit.run" | tail -1
[[ -s "$T/copy.bas" ]] || { echo "no program written"; exit 2; }
"$QB" -w -x -o "$T/copy.run" "$T/copy.bas" >"$T/copy.log" 2>&1 || { echo "the copied code did not compile:"; tail -8 "$T/copy.log"; exit 1; }
env -u DISPLAY -u WAYLAND_DISPLAY "$T/copy.run"
