#!/bin/bash
# =============================================================================
# marquee-ants-look.sh - QA test: a selection's outline in your own two colors, 1 to 3 px wide
#   (Rick 2026-12-27: "for marching ants - can we have custom colors ? ... and maybe a px width option")
#   cfg ANTS_COLOR_1 / _2 / ANTS_WIDTH, Settings > GRID > SELECTION OUTLINE, always outside the selected px
# QA-DISPLAY-SCALE: 2
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE DISPLAY_SCALE=2 GRID_SHOW=FALSE ANTS_COLOR_1=FF00FF ANTS_COLOR_2=00FFFF ANTS_WIDTH=3
# QA-LAUNCH: self
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"; source "$DRAW_ROOT/QA/settings-ux-lib.sh"
info "=== the outline's colors and width ==="
su_init GRID 1
PIC="$DRAW_ROOT/QA/.ants-look.png"; magick -size 48x40 xc:'#20a040' "PNG24:$PIC"
at() { read -r _ CX CY CW CH <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"; Z=$(( CW / 48 )); }
px() { echo $(( CX + $1 * Z + Z / 2 )); }; py() { echo $(( CY + $1 * Z + Z / 2 )); }
# how the px of viewport rect x y w h are shared out: "<the picture's> <black> <white> <other>"
share() { snap_region "$1" "$2" "$3" "$4" "$5"; magick "$SNAP_RESULT" -depth 8 txt:- | awk -v want="$6" '/^[0-9]/ {c = toupper($3)
    if (c ~ "^#" want) a++; else if (c ~ /^#00FFFF/) b++; else if (c ~ /^#FF00FF/) w++; else o++} END {print a + 0, b + 0, w + 0, o + 0}'; }
# a strip across an edge: inside all picture; the outline a window px (L = its length in window px)
edge() { local got; read -r a b w o <<< "$(share "$1" "$2" "$3" "$4" "$5" "${7:-20A040}")"
    (( b > 0 && w > 0 && b + w == $6 && o == 0 )) && pass "$5: $6 px of outline, $b in color 2 and $w in color 1, the rest is the picture" || { fail "$5: picture $a, color 2 $b, color 1 $w, other $o; wanted $6 of outline"; screenshot "ta-fail"; }; }
DRAW_EXTRA_ARGS="$PIC"; draw_launch 15; DRAW_EXTRA_ARGS=""; wait_for 1.5 "opened"; dk_begin; dk_park; dk_settle
key ctrl+0; for i in 1 2 3 4 5 6 7 8; do at; (( Z >= 8 )) && break; key ctrl+equal; wait_for 0.6 "in"; dk_settle; done
at; (( Z >= 6 )) || fail "no zoom: $Z"
key shift+apostrophe; wait_for 0.5 "no pixel grid"
sides() { # WIDTH TEXT
    dk_park; dk_settle; at; screenshot "ants-$1"
    edge $(( CX + 2 * Z )) $(( CY + 7 * Z )) $(( 4 * Z )) $(( 3 * Z )) "$2, left side" $(( 6 * Z * $1 ))
    edge $(( CX + 7 * Z )) $(( CY + 18 * Z )) $(( 3 * Z )) $(( 4 * Z )) "$2, bottom" $(( 6 * Z * $1 ))
    read -r a b w o <<< "$(share $(( CX + 4 * Z )) $(( CY + 7 * Z )) $Z $(( 3 * Z )) "in" 20A040)"; (( b + w + o == 0 )) && pass "$2: the first column selected is whole" || fail "$2: $b + $w + $o px of it covered"; }
key m; wait_for 0.4 "marquee"; drag "$(px 4)" "$(py 4)" "$(px 23)" "$(py 19)"; wait_for 0.6 "selected"
sides 3 "3 px"
info "--- Settings ---"
su_open; screenshot "ants-settings"
if su_show ANTS_WIDTH; then
    w0="$(su_v ANTS_COLOR_1) $(su_v ANTS_COLOR_2) $(su_v ANTS_WIDTH)"; screenshot "ants-settings-rows"
    [[ "${w0^^}" == "#FF00FF #00FFFF 3" ]] && pass "the page shows them: $w0" || fail "the page: $w0"
    su_click $(( BX + 6 )) $(( BY + BH / 2 )); [[ "$(su_v ANTS_WIDTH)" == 1 ]] && pass "1 PX" || fail "width '$(su_v ANTS_WIDTH)'"
else fail "no ANTS_WIDTH box"; fi
park_mouse; key Return; wait_for 1.5 "OK"
cfg_has '^ANTS_WIDTH=1' && pass "saved: ANTS_WIDTH=1" || fail "saved: $(cfgv ANTS_WIDTH)"
info "saved colors: $(cfgv ANTS_COLOR_1) $(cfgv ANTS_COLOR_2)" # (1 px as drawn: marquee-thin-outline.sh; OK drops this test's DISPLAY_SCALE)
rm -f "$PIC"; assert_no_crash
