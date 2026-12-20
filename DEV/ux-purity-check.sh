#!/usr/bin/env bash
# ux-purity-check.sh - the UX library (includes/QB64_GJ_LIB/UX) knows nothing of DRAW
# (DRAW GUI SDK decision 21): no DRAW name, directive, theme / config field, command or
# draw-* attribute in its code, comments included. DRAW reaches it only through the host
# functions (GUI/UX-DRAW). Exit 1 and the lines when something is there. make runs this.
set -uo pipefail
cd "$(dirname "$0")/.." || exit 2
ux=includes/QB64_GJ_LIB/UX
[[ -d "$ux" ]] || exit 0
hits=$(grep -rnE '\bDRAW\b|\bDRAW_[A-Z]|\bCMD_[a-z]|\bTHEME\.|\bCFG\.|\bSCRN\.|\$DRAW:|\bdraw-[a-z]|\bCODEL_|\bCLAY_' \
    --include='*.BI' --include='*.BM' --include='*.BAS' --include='*.bas' --include='*.cpp' --include='*.h' \
    --include='*.sh' --include='*.css' --include='*.js' --include='*.html' \
    "$ux" | grep -v "^$ux/native/rmlui/")
if [[ -n "$hits" ]]; then
    echo "ux-purity-check: the UX library must not know DRAW (decision 21) - move this to GUI/UX-DRAW:"
    echo "$hits"
    exit 1
fi
