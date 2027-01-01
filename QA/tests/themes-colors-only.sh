#!/bin/bash
# =============================================================================
# themes-colors-only.sh - the themes that are colors only (BASE= and COLORS= in
# their THEME.CFG): each loads, its background is the one it names, its texts read
# on their grounds (4.5, gray rows 3), a slider's knob and ticks show, and it has every key of the theme under it.
# QA-LAUNCH: self
# =============================================================================
info "=== Themes made of colors ==="
TC="$(mktemp -d)"
insp() { ( cd "$DRAW_ROOT" && env -u DISPLAY -u WAYLAND_DISPLAY timeout 60 "$DRAW_BIN" --config "$DRAW_ROOT/QA/DRAW.qa.cfg" --option THEME="$1" --option THEME_COLORS= --theme-edit-inspect ALL 2>/dev/null ) | tr -d '\r' | grep -E '^[A-Z0-9_]+=' > "$TC/$1"; }
insp DARK; KEYS=$(wc -l < "$TC/DARK")
PAIRS="PANEL_LABEL_FG:PANEL_BG PANEL_HINT_FG:PANEL_BG PANEL_BUTTON_FG:PANEL_BUTTON_BG DIALOG_LABEL_FG:DIALOG_BG DIALOG_LABEL_FG:PANEL_BG DIALOG_SECTION_FG:PANEL_BG DIALOG_TITLE_FG:DIALOG_TITLE_BG DIALOG_BUTTON_FG:DIALOG_BUTTON_BG DIALOG_BUTTON_PRIMARY_FG:DIALOG_BUTTON_PRIMARY_BG
MENU_SUB_FG:MENU_SUB_BG MENU_SUB_KEY_FG:MENU_SUB_BG MENU_SUB_DISABLED_FG:MENU_SUB_BG:3 MENU_SUB_SEL_FG:MENU_SUB_SEL_BG MENU_BAR_FG:MENU_BAR_BG MENU_BAR_SEL_FG:MENU_BAR_SEL_BG
LAYER_PANEL_ROW_FG:LAYER_PANEL_ROW_BG STATUS_FG_COLOR:STATUS_BG_COLOR TOOLTIP_FG_COLOR:TOOLTIP_BG_COLOR TOOLTIP_BOLD_FG_COLOR:TOOLTIP_BG_COLOR
PANEL_SLIDER_THUMB:PANEL_SLIDER_BG:3 PANEL_SLIDER_DEFAULT_TICK:PANEL_SLIDER_BG:3 PANEL_SLIDER_DEFAULT_TICK:PANEL_SLIDER_BAR:3 PANEL_SLIDER_TICK:PANEL_SLIDER_BG:1.6"
n=0
for d in "$DRAW_ROOT"/ASSETS/THEMES/*/; do
    t=$(basename "$d"); grep -q '^COLORS=' "$d/THEME.CFG" || continue
    n=$(( n + 1 )); insp "$t"
    [[ $(wc -l < "$TC/$t") == "$KEYS" ]] && pass "$t: every key" || fail "$t: $(wc -l < "$TC/$t") keys, not $KEYS"
    want=$(sed -n 's/.*BACKGROUND=\([0-9A-F]\{6\}\).*/\1/p' "$d/THEME.CFG")
    got=$(grep -m1 '^PANEL_BG=' "$TC/$t" | cut -d= -f2)
    [[ $got == "$(( 16#${want:0:2} )),$(( 16#${want:2:2} )),$(( 16#${want:4:2} )),255" ]] && pass "$t: its background" || fail "$t: PANEL_BG $got, not $want"
    low=$(awk -F= -v pairs="$PAIRS" '{ v[$1] = $2 }
        function f(c) { c /= 255; return c <= .04045 ? c / 12.92 : ((c + .055) / 1.055) ^ 2.4 }
        function l(s, p) { split(s, p, ","); return .2126 * f(p[1]) + .7152 * f(p[2]) + .0722 * f(p[3]) }
        END { k = split(pairs, q, /[ \n]+/); for (i = 1; i <= k; i++) { split(q[i], a, ":"); x = l(v[a[1]]); y = l(v[a[2]]); if (x < y) { z = x; x = y; y = z }
              c = (x + .05) / (y + .05); if (c < (a[3] ? a[3] : 4.5) - .06) printf "%s %.1f  ", a[1], c } }' "$TC/$t")
    [[ -z $low ]] && pass "$t: every text can be read" || fail "$t: too faint: $low"
done
(( n >= 10 )) && pass "$n themes of colors" || fail "$n themes of colors, not 10"
/bin/rm -rf -- "$TC"
