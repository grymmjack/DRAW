#!/bin/bash
# =============================================================================
# view-menu-layer-panels.sh - QA test: VIEW > PANELS lists the panels of the layer kinds by name: 3D,
#   FILL AND STROKE, RIP, TELETEXT, SHADER, CODE, LIVE EFFECTS, SLICES (LPP_page_do, Rick 2026-12-25:
#   "i cannot find the 3D panel"; "teletext, 3D are both missing")
#   1. every row is there; the check mark is on the page that shows
#   2. 3D turns the panel off, and on again; from another layer it picks the 3D layer
#   3. a kind the document has not: nothing happens (the status line says how to get one)
#   4. SLICES: the Slice tool; 3D after it: the tool goes, the 3D page is back
# Dump: MENUG x y w h <id:checked>...; LPP visible x y w h form page
# QA-LAUNCH: self
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE LAYER_PROPS_PANEL=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
info "=== VIEW > PANELS: the layer kinds' panels ==="
is() { [[ "$1" == $2 ]] && pass "$3: ${1:-none}" || { fail "$3: '$1', wanted '$2'"; screenshot "vmlp-fail"; }; }
panels_open() {
    dk_mb_close; dk_park; dk_settle; local _ x w my id y py
    read -r _ _ x w <<< "$(grep -m1 '^MROOT view ' "$DK_DUMP")"; click $(( x + w / 2 )) 6; wait_for 0.6 "VIEW"; dk_settle
    read -r _ MX MY _ <<< "$(grep -m1 '^MENU ' "$DK_DUMP")"; y=$(( MY + 3 ))
    for id in $(grep -m1 '^MENUI' "$DK_DUMP" | cut -d' ' -f2-); do [[ $id == -1 ]] && break; [[ $id == 0 ]] && y=$(( y + 5 )) || y=$(( y + 12 )); done
    hover $(( MX + 30 )) $(( y + 6 )); sleep 0.2; hover $(( MX + 32 )) $(( y + 6 )); wait_for 0.6 "PANELS"; dk_settle
    read -r _ G_X G_Y G_W G_H _ <<< "$(grep -m1 '^MENUG' "$DK_DUMP")"; GI=" $(grep -m1 '^MENUG' "$DK_DUMP" | cut -d' ' -f6-) "
}
chk() { sed -n "s/.* $1:\([-0-9]*\) .*/\1/p" <<< "$GI"; }
row() { # ID: open the menu, click its row
    panels_open; local y=$(( G_Y + 2 )) e
    for e in $GI; do [[ "${e%%:*}" == "$1" ]] && break; [[ "${e%%:*}" == 0 ]] && y=$(( y + 5 )) || y=$(( y + 12 )); done
    hover $(( G_X + 30 )) $(( y + 6 )); sleep 0.2; click $(( G_X + 30 )) $(( y + 6 )); wait_for 0.8 "row $1"; dk_park; dk_settle
}
lpp() { grep -m1 '^LPP ' "$DK_DUMP" | cut -d' ' -f"$1"; }
shut() { key Escape; wait_for 0.3 "close"; key Escape; wait_for 0.3 "close"; dk_park; dk_settle; }
MODEL="$(ls "$DRAW_ROOT"/SAMPLES/3D/*.obj | head -1)"
DRAW_EXTRA_ARGS="$MODEL"; draw_launch 15; DRAW_EXTRA_ARGS=""; wait_for 1.5 "a 3D layer"; assert_no_crash; dk_begin; dk_park; dk_settle
is "$(lpp 2)" 0 "LAYER PROPERTIES is off"
panels_open; screenshot "vmlp-menu"; M=""
for a in 2946 2970 2971 2972 2973 2974 2975 2976 2977; do [[ "$GI" == *" $a:"* ]] || M="$M $a"; done; is "${M:-all}" all "every row"
is "$(chk 2970)" 0 "3D not checked"; (( G_Y + G_H <= $(grep -m1 '^MENU ' "$DK_DUMP" >/dev/null; echo "${VP_H:-9999}") )) && pass "the flyout fits" || fail "it ends at $(( G_Y + G_H ))"; shut
row 2970; is "$(lpp 2)" "[-1]*" "3D: the panel shows"; P3="$(lpp 8)"; screenshot "vmlp-3d"
panels_open; is "$(chk 2970) $(chk 2973) $(chk 2946)" "-1 0 -1" "checked: 3D, not TELETEXT"; shut
row 2970; is "$(lpp 2)" 0 "again: off"
info "--- from another layer ---"
key ctrl+shift+n; wait_for 0.8 "a new layer"; dk_park; dk_settle
row 2970; is "$(lpp 2) $(lpp 8)" "[-1]* $P3" "3D picks the 3D layer"
row 2973; is "$(lpp 8)" "$P3" "TELETEXT: there is none, 3D stays"; screenshot "vmlp-none"
panels_open; is "$(awk '$1=="MROW" && ($4==2970 || $4==2973) {printf "%s ", $9}' "$DK_DUMP")" "-1 0 " "3D can be picked, TELETEXT is dimmed"; shut
info "--- slices ---"
row 2977; [[ "$(lpp 8)" != "$P3" ]] && pass "SLICES: its page" || fail "still 3D"
panels_open; is "$(chk 2977) $(chk 2970)" "-1 0" "checked: SLICES"; shut; screenshot "vmlp-slices"
row 2970; is "$(lpp 8)" "$P3" "3D: its page again"
assert_no_crash
vx_done
