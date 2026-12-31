#!/bin/bash
# =============================================================================
# theme-colors.sh - the sums behind the STYLE MAP (CFG/THEME-COLORS), without a window:
# --theme-edit-inspect ALL prints every theme value as DRAW would use it, with
# THEME_COLORS= over it. Nothing set: exactly the theme's. A main color takes its followers
# along, a part's own color only that part, the whole-theme knobs everything but what lies
# over the artwork; text stays readable; text the config can not read changes nothing.
# QA-LAUNCH: self
# =============================================================================
info "=== THEME_COLORS: the sums ==="
TC="$(mktemp -d)"
tc() { ( cd "$DRAW_ROOT" && env -u DISPLAY -u WAYLAND_DISPLAY timeout 60 "$DRAW_BIN" --config "$DRAW_ROOT/QA/DRAW.qa.cfg" --option THEME="$1" --option THEME_COLORS="$2" --theme-edit-inspect "ALL${4:+:$4}" 2>/dev/null ) | tr -d '\r' | grep -E '^[A-Z0-9_]+=' > "$TC/$3"; }
v()  { grep -m1 "^$2=" "$TC/$1" | cut -d= -f2; }
is() { [[ "$1" == "$2" ]] && pass "$3 ($1)" || fail "$3: $1, not $2"; }
changed() { diff "$TC/$1" "$TC/$2" | grep -c '^>'; }
con() { # FILE FG BG: contrast x 10
    awk -v a="$(v "$1" "$2")" -v b="$(v "$1" "$3")" 'function l(s, p) { split(s, p, ","); return .2126 * f(p[1]) + .7152 * f(p[2]) + .0722 * f(p[3]) }
        function f(c) { c /= 255; return c <= .04045 ? c / 12.92 : ((c + .055) / 1.055) ^ 2.4 }
        BEGIN { x = l(a); y = l(b); if (x < y) { t = x; x = y; y = t } printf "%d\n", (x + .05) / (y + .05) * 10 }'; }
reads() { local c; c=$(con "$1" "$2" "$3"); (( c >= $4 )) && pass "$1: $2 reads on $3 (contrast $c / 10)" || fail "$1: $2 on $3: contrast $c / 10, not $4"; }

for t in DEFAULT DARK; do
    tc $t "" $t.0
    is "$(( $(wc -l < "$TC/$t.0") > 600 ))" 1 "$t: every key is listed"
    [[ "$(v $t.0 PANEL_BG)" == "$(tr -d '\r' < "$DRAW_ROOT/ASSETS/THEMES/$t/THEME.CFG" | sed -n 's/^PANEL_BG *= *//p')" ]] && pass "$t: nothing set = the file's color" || fail "$t: PANEL_BG is $(v $t.0 PANEL_BG)"
    tc $t "OTHER:ACCENT=FF0000,HUE=90" $t.other
    is "$(changed $t.0 $t.other)" 0 "$t: another theme's changes are not its own"
    tc $t "$t:ACCENT=GG0000,BUTTON=12,HUE=,NONSENSE=4" $t.bad
    is "$(changed $t.0 $t.bad)" 0 "$t: unreadable values change nothing"
done
tc DARK "DARK:ACCENT=FF8800" acc
is "$(v acc PANEL_SLIDER_FILL)" 255,136,0,255 "ACCENT: the sliders"
is "$(v acc PANEL_BG) $(v acc MENU_BAR_BG)" "$(v DARK.0 PANEL_BG) $(v DARK.0 MENU_BAR_BG)" "ACCENT: the backgrounds stay"
tc DARK "DARK:BACKGROUND=DCDAD4" light
is "$(v light PANEL_BG)" 220,218,212,255 "BACKGROUND: the panels"
reads light PANEL_LABEL_FG PANEL_BG 45; reads light DIALOG_LABEL_FG DIALOG_BG 45; reads light MENU_SUB_FG MENU_SUB_BG 45
is "$(v light LAYER_PANEL_BG | tr ',' '\n' | head -1 | awk '{ print ($1 > 150) }')" 1 "BACKGROUND: the layers panel follows"
tc DARK "DARK:BACKGROUND=DCDAD4,MENU_BAR=802040" part
is "$(v part MENU_BAR_BG)" 128,32,64,255 "MENU BAR has its own color"
is "$(v part PANEL_BG)" "$(v light PANEL_BG)" "... and only it"
tc DARK "DARK:HUE=120,SATURATION=40" hue
is "$(v hue CROSSHAIR_COLOR_FG) $(v hue GRID_COLOR_FG) $(v hue TRANSFORM_FRAME_COLOR)" "$(v DARK.0 CROSSHAIR_COLOR_FG) $(v DARK.0 GRID_COLOR_FG) $(v DARK.0 TRANSFORM_FRAME_COLOR)" "HUE: what lies over the artwork stays"
is "$(( $(changed DARK.0 hue) > 300 ))" 1 "HUE: the rest turns ($(changed DARK.0 hue) keys)"
tc DARK "DARK:INVERT=1" inv
is "$(v inv PANEL_BG)" 247,247,247,255 "INVERT: dark is light"
reads inv PANEL_LABEL_FG PANEL_BG 45; reads inv LAYER_PANEL_ROW_FG LAYER_PANEL_ROW_BG 45
is "$(diff "$TC/DARK.0" "$TC/inv" | grep '^>' | grep -cE 'FONT|SIZE|WIDTH|FILE')" "$(diff "$TC/DARK.0" "$TC/inv" | grep '^>' | grep -E 'FONT|SIZE|WIDTH|FILE' | grep -cE '=[0-9]+,[0-9]+,[0-9]+,[0-9]+$')" "only colors change"
# ----- one part, its group, everything -----
tc DARK "" d.edit EDIT_BAR
is "$(changed DARK.0 d.edit)" 0 "nothing set: a part has the theme's colors"
L="DARK:ACCENT=FF0000,ALL_BARS.ACCENT=00C000,EDIT_BAR.ACCENT=0000FF"
tc DARK "$L" s.all; tc DARK "$L" s.edit EDIT_BAR; tc DARK "$L" s.io IO_BAR; tc DARK "$L" s.layers LAYERS
is "$(v s.edit PANEL_SLIDER_FILL)" 0,0,255,255 "EDIT_BAR.ACCENT: the part's own"
is "$(v s.io PANEL_SLIDER_FILL)" 0,192,0,255 "ALL_BARS.ACCENT: another bar has its group's"
is "$(v s.layers PANEL_SLIDER_FILL) $(v s.all PANEL_SLIDER_FILL)" "255,0,0,255 255,0,0,255" "ACCENT: a panel has EVERYTHING's"
tc DARK "DARK:EDIT_BAR.INVERT=1" i.edit EDIT_BAR; tc DARK "DARK:EDIT_BAR.INVERT=1" i.io IO_BAR
is "$(v i.edit PANEL_BG)" "$(v inv PANEL_BG)" "EDIT_BAR.INVERT: that part"
is "$(changed DARK.0 i.io)" 0 "... and no other"
reads i.edit PANEL_LABEL_FG PANEL_BG 45
tc DARK "DARK:EDIT_BAR.INVERT=1,INVERT=1" ii.edit EDIT_BAR
is "$(v ii.edit PANEL_BG)" "$(v DARK.0 PANEL_BG)" "EVERYTHING's sliders come on top of the part's"
tc C64 "" c64; tc DARK "DARK:ACCENT=FF0000,EDIT_BAR.LOOK=C64" l.edit EDIT_BAR; tc DARK "DARK:EDIT_BAR.LOOK=C64" l.io IO_BAR
is "$(v l.edit PANEL_BG) $(v l.edit PANEL_SLIDER_FILL)" "$(v c64 PANEL_BG) $(v c64 PANEL_SLIDER_FILL)" "LOOK=C64: as in that theme"
is "$(changed DARK.0 l.io)" 0 "... the others stay"
tc DARK "DARK:QUESTIONS.OK_BUTTON=20A060" ok.q QUESTIONS; tc DARK "DARK:QUESTIONS.OK_BUTTON=20A060" ok.f FILES
is "$(v ok.q DIALOG_BUTTON_PRIMARY_BG)" 32,160,96,255 "QUESTIONS.OK_BUTTON"
reads ok.q DIALOG_BUTTON_PRIMARY_FG DIALOG_BUTTON_PRIMARY_BG 45
is "$(changed DARK.0 ok.f)" 0 "... FILES has the theme's"
/bin/rm -rf -- "$TC"
info "=== THEME_COLORS: done ==="
