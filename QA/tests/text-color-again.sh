#!/bin/bash
# =============================================================================
# text-color-again.sh - QA test: letters just selected take a color of the strip also when it
# is the current color already. A click on it did nothing: two letters in a row could not be
# made yellow (2026-12-29, found while filming).
# Dump: PSTRIPG x y w h ... (the strip's first chip), STCHIP x y transparent <color>
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE FONT_DEFAULT_FONT="Tiny5"
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== The same color for the next letter ==="
dk_begin
chip() { read -r _ x y w h _ <<< "$(grep -m1 '^PSTRIPG ' "$DK_DUMP")"; ${2:-click} $(( x + $1 * w + w / 2 )) $(( y + h / 2 )); wait_for 0.3 "color $1"; dk_park; dk_settle; }
look() { snap_region "$CX" "$CY" "$CW" "$CH" "$1"; }
read -r _ CX CY CW CH <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"
key b; key t; wait_for 0.5 "the text tool"; dk_settle
click $(( CX + CW / 3 )) $(( CY + CH / 2 )); wait_for 0.4 "a text"; type_text "HH"; wait_for 0.4 "typed"
key Home; key shift+Right; chip 6; look "first"; A="$SNAP_RESULT"
key End; key shift+Left; wait_for 0.2 "the second letter"; dk_park; dk_settle; look "second"; B="$SNAP_RESULT"
chip 6; look "second-colored"; assert_regions_differ "$B" "$SNAP_RESULT" "the second letter takes the color that is current already" 4
B="$SNAP_RESULT"; chip 6 right_click; look "ground"; assert_regions_differ "$B" "$SNAP_RESULT" "a right-click: the ground behind it" 4
B="$SNAP_RESULT"; key Home; key shift+Right; wait_for 0.2 "the first letter"; dk_park; dk_settle; look "first-again"; A="$SNAP_RESULT"
chip 6 right_click; look "ground-again"; assert_regions_differ "$A" "$SNAP_RESULT" "the same ground for the first one" 4
screenshot "text-color-again"
key Escape; assert_no_crash
