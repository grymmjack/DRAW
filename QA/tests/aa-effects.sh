#!/bin/bash
# =============================================================================
# aa-effects.sh - QA test: ANTI-ALIAS in the windows of the effects that bend or cut
#   (PLANS/AA-EVERYWHERE.md steps 4 + 5, native/fx_soft.h). Each window: the box starts as the AA
#   button is; on = more colors than off (the in-between ones); PALETTE ONLY = none that is not the
#   palette's, nothing half see-through. What the preview shows is what OK makes: TWIRL, and
#   REMOVE BACKGROUND, whose soft edges stay soft without the color that went.
#
# QA-OPTIONS: DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE ANTIALIAS=FALSE AA_PALETTE_ONLY=FALSE SNAP_ALL=FALSE
# QA-LAUNCH: self   (a data folder and a picture of its own)
# =============================================================================
info "=== ANTI-ALIAS in the effect windows ==="
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
source "$DRAW_ROOT/QA/fx-window-lib.sh"
AE_LIST="${AE_LIST:-twirl...|TWIRL|0 wave / ripple...|WAVE|0 pinch / bulge...|PINCH|0 kaleidoscope...|KALEIDOSCOPE|0 outline / stroke...|OUTLINE|0 grow / shrink...|GROW-SHRINK|0}"
DOC="$VX/doc.draw"
magick -size 160x120 xc:none +antialias -fill '#C20000' -draw 'polygon 30,20 90,30 80,90 24,80' -fill '#0000A3' -draw 'circle 100,64 100,40' -fill '#4CFF4D' -draw 'rectangle 50,40 66,60' PNG32:"$VX/p.png"
magick -size 160x120 xc:black -fill '#C20000' -draw 'circle 80,60 80,24' PNG24:"$VX/r.png"
vx_run mp "$VX/p.png" --export "$DOC"; cp "$DOC" "$VX/p.draw"; vx_run mr "$VX/r.png" --export "$VX/r.draw"
DRAW_EXTRA_ARGS="$DOC"; fx_own_data
snap() { key ctrl+s; wait_real 1.2 "saved"; vx_run "$1" "$DOC" --export "$VX/$1.png"; }
cat > "$VX/ae.py" <<'PY'
import sys, re
exec(open(sys.argv[1]).read().split("h8 =")[0])
pal = {tuple(map(int, l.split()[:3])) for l in open(sys.argv[2], encoding="latin-1") if re.match(r"\s*\d+\s+\d+\s+\d+", l)}
c = [v for r in png(sys.argv[3]) for v in r]; s = {v if v[3] else 0 for v in c}
print(len(s), sum(1 for v in s if v and (v[3] < 255 or v[:3] not in pal)), sum(1 for v in c if 0 < v[3] < 255), sum(1 for v in c if v[3] and v[0] < 180))
PY
# NAME.png: colors, not the palette's or half see-through, half see-through pixels, darker than the red
ae() { python3 "$VX/ae.py" "$VX/px.py" "$DRAW_ROOT/ASSETS/PALETTES/ANSI32 (32).GPL" "$VX/$1.png" 2>&1 | tail -1; }
k() { magick "$1" -format '%k' info:; } # colors in a picture of the preview
aa_box() { fx_v ANTIALIAS; }

fx_open "twirl..." TWIRL; fx_is "$(aa_box)" 0 "the AA button off: the box starts off"; key Escape; wait_for 0.3 "closed"
vx_cmd "toggle anti-aliasing"
IFS=$'\n' read -r -d '' -a EFF < <(sed 's/ \([a-z][a-z /-]*\.\.\.|\)/\n\1/g' <<< "$AE_LIST"; printf '\0')
for e in "${EFF[@]}"; do
    IFS='|' read -r WORDS ID SHAPE <<< "$e"
    fx_open "$WORDS" "$ID" || continue
    if [[ "$ID" == MOSAIC ]]; then fx_click MOSHAPE; key Down Down Down Return; wait_for 0.5 "hexagon"; fx_idle; fx_is "$(fx_v MOSHAPE)" 3 "$ID: hexagons"; [[ "$(aa_box)" == 0 ]] && fx_click ANTIALIAS; fi
    [[ "$ID" == KALEIDOSCOPE ]] && fx_type ROTD 20 # (not turned, eight parts are flips: pixel for pixel)
    [[ "$ID" == EXTRUDE ]] && fx_type DEP 40 # (dark blocks hardly rise)
    [[ "$(aa_box)" == -1 || "$(aa_box)" == 1 ]] && pass "$ID: the box starts on, as the button" || fail "$ID: the box is '$(aa_box)'"
    fx_after "ae-$ID-on"; ON="$(k "$SNAP_RESULT")"; screenshot "aa-effects-$ID"
    fx_click ANTIALIAS; fx_is "$(aa_box)" 0 "$ID: a click"; fx_after "ae-$ID-off"; OFF="$(k "$SNAP_RESULT")"
    (( ON > OFF + 3 )) && pass "$ID: $OFF colors without, $ON with it" || fail "$ID: $OFF colors without, $ON with it"
    key Escape; wait_for 0.3 "closed"; fx_closed
done

if [[ "$AE_LIST" == twirl* ]]; then
    info "--- the layer ---"
    fx_open "twirl..." TWIRL; fx_click OK; fx_closed; snap t1; read -r N OFFP HALF _ <<< "$(ae t1)"
    (( HALF > 40 && OFFP > 5 )) && pass "TWIRL on the layer: soft ($HALF pixels)" || fail "TWIRL on the layer: $N colors, $HALF soft"
    key ctrl+z; wait_for 0.5 "undo"; vx_cmd "palette only"
    fx_open "twirl..." TWIRL; fx_click OK; fx_closed; snap t2; read -r N OFFP HALF _ <<< "$(ae t2)"
    fx_is "$OFFP $HALF" "0 0" "PALETTE ONLY: colors not the palette's, soft pixels"
    key ctrl+z; wait_for 0.5 "undo"; vx_cmd "palette only"; vx_cmd "toggle anti-aliasing"
    key ctrl+f; wait_for 0.8 "again"; vx_settle; snap t3; fx_is "$(ae t3)" "$(ae t1)" "Ctrl+F: soft again as it was last used, the button off, any color"
    key ctrl+z; wait_for 0.5 "undo"; key ctrl+s; wait_real 1.0 "saved"

    info "--- remove background ---"
    cp "$VX/r.draw" "$DOC"; DRAW_EXTRA_ARGS="$DOC"; fx_again
    fx_open "remove background..." REMOVE-BACKGROUND; fx_click OK; fx_closed; snap r0; read -r _ _ HALF DARK <<< "$(ae r0)"
    (( DARK > 40 && HALF == 0 )) && pass "off: $DARK dark pixels stay round the disc" || fail "off: $DARK dark, $HALF soft"
    key ctrl+z; wait_for 0.5 "undo"; vx_cmd "toggle anti-aliasing"
    fx_open "remove background..." REMOVE-BACKGROUND; fx_click OK; fx_closed; snap r1; read -r _ _ HALF DARK1 <<< "$(ae r1)"
    (( DARK1 * 5 < DARK && HALF > 40 )) && pass "on: $HALF soft pixels, $DARK1 dark" || fail "on: $HALF soft pixels, $DARK1 dark of $DARK"
fi
assert_no_crash
fx_own_data_end; DRAW_EXTRA_ARGS=""
vx_done
