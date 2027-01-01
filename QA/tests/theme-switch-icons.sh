#!/bin/bash
# =============================================================================
# theme-switch-icons.sh - QA test: a theme switched while DRAW runs (Settings > THEME) shows the same
#   window as a start in that theme. Direct Select, Slice, Transparency and Warp kept the old theme's
#   button pictures until a restart (Rick 2026-12-27, DARK).
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
info "=== a live theme switch = a start in that theme ==="
# (SEASONAL_EMOJI=2: the menu bar's holiday picture is another one each start)
shot() { vx_run "$1" --option WORKSPACE=default --option SEASONAL_EMOJI=2 --option THEME=$2 --theme-switch-shot "$VX/$1" --theme-to $3; } # -> $1-before.png (theme $2), $1-after.png (switched to $3)
shot a DEFAULT DARK; shot b DARK DEFAULT
for f in a-before a-after b-before b-after; do [[ -s "$VX/$f.png" ]] && pass "$f.png" || fail "no $f.png: $(vx_said ${f%%-*})"; done
diffs() { magick "$VX/$1.png" "$VX/$2.png" -compose difference -composite -alpha off -threshold 0 -format '%[fx:round(mean*w*h)]' info: 2>/dev/null | awk '{printf "%.0f", $1}'; } # (big numbers come as 2.6e+06)
D=$(diffs a-before b-before); (( ${D:-0} > 10000 )) && pass "the two themes look different ($D px)" || fail "the two themes look alike (${D:-?} px)"
D=$(diffs a-after b-before); [[ "$D" == 0 ]] && pass "DEFAULT -> DARK: as started in DARK" || fail "DEFAULT -> DARK: ${D:-?} px differ from a start in DARK"
D=$(diffs b-after a-before); [[ "$D" == 0 ]] && pass "DARK -> DEFAULT: as started in DEFAULT" || fail "DARK -> DEFAULT: ${D:-?} px differ from a start in DEFAULT"
# a theme with no pictures of its own (or an older one without a newer button's) has DEFAULT's: toolbox
# buttons without a file were black squares (2027-01-01)
TI="$DRAW_ROOT/ASSETS/THEMES/QATI$$"; mkdir -p "$TI"; cp "$DRAW_ROOT/ASSETS/THEMES/DEFAULT/THEME.CFG" "$TI/"
shot c "QATI$$" DEFAULT
D=$(diffs c-before c-after); [[ "$D" == 0 ]] && pass "a theme without pictures shows DEFAULT's" || fail "a theme without pictures: ${D:-?} px differ from DEFAULT"
/bin/rm -rf -- "$TI"
vx_done
