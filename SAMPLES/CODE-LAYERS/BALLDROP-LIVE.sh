#!/bin/bash
# BALLDROP-LIVE.sh - build BALLDROP.draw.bas as a program of its own: a window that counts
# down to the real midnight, with sound. [Linux, macOS; Windows: Git Bash]
#   ./BALLDROP-LIVE.sh          the picture alone; needs QB64-PE, nothing else
#   ./BALLDROP-LIVE.sh form     with its form beside it; needs DRAW's source around it
#   QB64PE=/path/to/qb64pe ./BALLDROP-LIVE.sh
# Then: ./BALLDROP-LIVE              live
#       ./BALLDROP-LIVE CLOCK=-20    a rehearsal from 20 seconds before (or press SPACE)
# On any system by hand: open BALLDROP.draw.bas in QB64-PE, change  $LET STANDALONE = 0
# to 1, press F5.
cd "$(dirname "$0")" || exit 1
QB="${QB64PE:-$HOME/git/qb64pe/qb64pe}"
[ -x "$QB" ] || QB=$(command -v qb64pe) || { echo "QB64-PE NOT FOUND: SET QB64PE=/path/to/qb64pe"; exit 1; }
mode=1; out="$PWD/BALLDROP-LIVE"
if [ "$1" = form ]; then
    mode=2; out="$out-FORM"
    ../../includes/QB64_GJ_LIB/UX/native/build.sh || exit 1
fi
tmp="BALLDROP-LIVE-BUILD.bas"
trap 'rm -f "$tmp"' EXIT
sed "s/^\$LET STANDALONE = 0/\$LET STANDALONE = $mode/" BALLDROP.draw.bas > "$tmp"
"$QB" -w -x "$tmp" -o "$out" || exit 1
echo "BUILT: $out"
