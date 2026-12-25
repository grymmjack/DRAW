#!/bin/bash
# =============================================================================
# preview-ground.sh — QA test: B | W | T | M under the effect window's preview (PVG_,
# GUI/TRANSPARENCY): the effect seen on black, white, the transparency checks, the layers under
# the one worked on. A black shadow shows on W; M has the red layer below; the choice stays
# for the next window and after a restart; it changes nothing in the picture.
#
# QA-OPTIONS: DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# QA-LAUNCH: self
# =============================================================================
info "=== What a preview is seen on ==="
. "$DRAW_ROOT/QA/fx-window-lib.sh"
PG_D="$(mktemp -d /tmp/draw-qa-pg-XXXXXX)"
magick -size 320x200 xc:'#C02020' PNG32:"$PG_D/red.png"
DRAW_EXTRA_ARGS="$PG_D/red.png"
fx_own_data
pg_cmd() { park_mouse; key question; wait_for 0.6 "Command palette"; type_text "$1"; wait_for 0.4 "Filtered"; key Return; wait_for 0.6 "$1"; }
pg_at() { # LABEL: the mean color of an empty spot of the preview's AFTER half -> PG_C
    fx_box PREVIEW; snap_region $(( BX + BW / 2 + 12 )) $(( BY + BH / 2 - 34 )) 16 16 "$1"
    PG_C="$(magick "$SNAP_RESULT" -alpha off -scale '1x1!' -depth 8 -format '%[hex:p{0,0}]' info: | cut -c1-6)"
}
pg_on() { sed -n 's/^FXWG //p' <<< "$FX"; }

pg_cmd "New Layer"
canvas_focus b
for n in 1 2 3 4 5 6; do key bracketright; done
click $(( 16 + 5 * 17 + 8 )) $(( VIEWPORT_H - STATUS_H - 6 )); wait_for 0.3 "a color"
drag $(( CANVAS_CX - 40 )) "$CANVAS_CY" $(( CANVAS_CX + 40 )) "$CANVAS_CY"; wait_for 0.3 "a line"
fx_doc; H0=$H_CNT

fx_open "drop shadow..." DROP-SHADOW || true
fx_is "$(pg_on)" T "opens on the checks"
pg_at "pg-t"; T="$PG_C"
[[ "$T" != 000000 && "$T" != FFFFFF && "$T" != C02020 ]] && pass "T: the checks ($T)" || fail "T: $T"
fx_shot PREVIEW "pg-all-t"
fx_click UX_GB; pg_at "pg-b"; fx_is "$PG_C $(pg_on)" "000000 B" "B: black"
fx_shot PREVIEW "pg-all-b"; B="$SNAP_RESULT"
fx_click UX_GW; pg_at "pg-w"; fx_is "$PG_C $(pg_on)" "FFFFFF W" "W: white"
fx_shot PREVIEW "pg-all-w"; W="$SNAP_RESULT"
assert_regions_differ "$B" "$W" "the preview on white is another picture"
fx_click UX_GM; pg_at "pg-m"; fx_is "$PG_C $(pg_on)" "C02020 M" "M: the red layer under it"
fx_shot PREVIEW "pg-all-m"
screenshot "preview-ground"
key Escape; wait_for 0.4 "closed"
fx_doc; fx_is "$H_CNT" "$H0" "no undo step"

fx_open "blur..." BLUR; pg_at "pg-m2"; fx_is "$PG_C $(pg_on)" "C02020 M" "the next window has it too"
fx_click UX_GW; key Escape; wait_for 0.4 "closed"
fx_again
fx_open "levels..." LEVELS; fx_is "$(pg_on)" W "after a restart"
fx_click UX_GT; key Escape; wait_for 0.4 "closed"
assert_no_crash
fx_own_data_end; DRAW_EXTRA_ARGS=""
[[ "$PG_D" == /tmp/draw-qa-pg-* ]] && rm -rf "$PG_D"
