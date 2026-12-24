#!/bin/bash
# =============================================================================
# draw-string-layer.sh — QA test: DRAW STRING layers (TOOLS/DRAW-STR + DRAW-STR-RUN,
# PLANS/DRAW-STRING.md phase 1): a code layer holding one QB64 DRAW command string,
# drawn by QB64-PE's own DRAW inside DRAW.
#   1. --draw-string "C4 R10 D10 L10 U10" from X=5 Y=5 in an EGA palette: the 40 pixels
#      of the square's outline, in the palette's colour 4 - and nothing else
#   2. an expression: "R=" + VARPTR$(N%) + "X" + VARPTR$(T$) with V_N=7 V_T=D3 - the
#      number and the sub-string come from the layer's inputs
#   3. COLORS=RGB: C and the start colour are 32-bit values (COLOR=&HFFFF0000 = red)
#   4. a string QB64 would refuse ("R10 Q5"): exit 1, the console names the mistake
#   5. the .draw keeps it a DRAW STRING layer (drCd v4): opened with another palette
#      (--palette C=64), it draws again in that palette's colour 4
#   6. the new layer's star (DSTRX_STAR, read from the source) stands upright: one point
#      at the top, two at the bottom
#   7. the GUI: the command palette's "New DRAW String Layer" adds one (dump: a code
#      layer, kind DRAW, rendered); Ctrl+Z takes it away, Ctrl+Y gives it back
#   8. the Move tool: a drag right + down moves its start (X / Y up), one undo step;
#      the Right arrow moves it a pixel
#   9. LAYER PROPERTIES (on for this test): DRAW is a textarea (several lines tall), every
#      field starts at one left edge (a table: labels, then fields); a middle-click on X
#      and on Y resets each (screenshot: one caret at most - RmlUi patch.py); RANDOM at
#      100 % keeps the start on the canvas (random-min / -max) and a colour that draws;
#      the factory presets are there, the wheel over PRESET applies them - one with a
#      new VARPTR$ variable keeps its value (DSTRX_keep_vars$); its value edited, another
#      preset and back: the preset's value again
# Each CLI run is its own DRAW (it exits when done) with its own HOME / XDG folders.
# Dump: CLAYJ / CLAY (TOOLS/CODE-LAYER-RUN CLAY_dump$), LAYER.
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE DOCK_DUMP=QA/.dock-dump.txt LAYER_PROPS_PANEL=TRUE LAYER_PROPS_RANDOM=100
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== DRAW STRING layers ==="

TC="$(mktemp -d /tmp/draw-qa-dstr-XXXXXX)"
mkdir -p "$TC/home"
EGA="$DRAW_ROOT/ASSETS/PALETTES/EGA (16).GPL"
C64="$DRAW_ROOT/ASSETS/PALETTES/C=64 (16).GPL"
DS_DUMPF="$DRAW_ROOT/QA/.dock-dump.txt"

cat > "$TC/px.py" <<'PY'
import sys, zlib, struct
def png(p):  # RGBA rows of an 8-bit RGB / RGBA PNG (what DRAW writes)
    b = open(p, "rb").read(); i = 8; w = h = ct = 0; dat = b""
    while i < len(b):
        n, t = struct.unpack(">I4s", b[i:i + 8]); c = b[i + 8:i + 8 + n]; i += 12 + n
        if t == b"IHDR": w, h, _, ct = struct.unpack(">IIBB", c[:10])
        elif t == b"IDAT": dat += c
    bpp = 4 if ct == 6 else 3; raw = zlib.decompress(dat); s = w * bpp; out = []; prev = bytearray(s); o = 0
    for y in range(h):
        f = raw[o]; cur = bytearray(raw[o + 1:o + 1 + s]); o += 1 + s
        for x in range(s):
            a = cur[x - bpp] if x >= bpp else 0; up = prev[x]; ul = prev[x - bpp] if x >= bpp else 0
            if f == 1: cur[x] = (cur[x] + a) & 255
            elif f == 2: cur[x] = (cur[x] + up) & 255
            elif f == 3: cur[x] = (cur[x] + (a + up) // 2) & 255
            elif f == 4:
                pa, pb, pc = abs(up - ul), abs(a - ul), abs(a + up - 2 * ul)
                cur[x] = (cur[x] + (a if pa <= pb and pa <= pc else up if pb <= pc else ul)) & 255
        out.append([tuple(cur[x * bpp:x * bpp + 3]) for x in range(w)]); prev = cur
    return out
def gpl(p, i):
    cols = [l.split()[:3] for l in open(p, encoding="latin-1") if l.strip()[:1].isdigit()]
    return tuple(int(v) for v in cols[i])
def where(img, c): return {(x, y) for y, r in enumerate(img) for x, v in enumerate(r) if v == c}
cmd = sys.argv[1]
if cmd == "pal":   # PNG GPL INDEX X0 Y0 X1 Y1: exactly the rectangle's outline in that colour
    img = png(sys.argv[2]); c = gpl(sys.argv[3], int(sys.argv[4])); x0, y0, x1, y1 = map(int, sys.argv[5:9])
    want = {(x, y) for x in range(x0, x1 + 1) for y in (y0, y1)} | {(x, y) for y in range(y0, y1 + 1) for x in (x0, x1)}
    got = where(img, c); print(len(want ^ got), c, len(got))
elif cmd == "set":  # PNG R G B then x,y ... : exactly those pixels in that colour
    img = png(sys.argv[2]); c = tuple(map(int, sys.argv[3:6]))
    want = {tuple(map(int, a.split(","))) for a in sys.argv[6:]}
    got = where(img, c); print(len(want ^ got), c, sorted(got - want)[:3], sorted(want - got)[:3])
elif cmd == "star":  # PNG: the star's top row has one run of pixels, its bottom row two
    img = png(sys.argv[2]); bg = img[0][0]
    rows = [y for y, r in enumerate(img) if any(v != bg for v in r)]
    def runs(y): r = img[y]; return sum(1 for x in range(len(r)) if r[x] != bg and (x == 0 or r[x - 1] == bg))
    print(runs(rows[0]), runs(rows[-1]))
elif cmd == "gpl": print(*gpl(sys.argv[2], int(sys.argv[3])))
PY
chk() { python3 "$TC/px.py" "$@" 2>&1 | tail -1; }

run() { local t=$1; shift; ( cd "$DRAW_ROOT"; mkdir -p "$TC/home/$t"; HOME="$TC/home/$t" XDG_CONFIG_HOME="$TC/home/$t/.config" APPDATA="$TC/home/$t/.config" XDG_DATA_HOME="$TC/home/$t/.local/share" DRAW_DATA_DIR="$TC/home/$t/.local/share/DRAW" \
        XDG_CACHE_HOME="$TC/home/$t/.cache" LOCALAPPDATA="$TC/home/$t/.cache" timeout --foreground -k 5 120 "$DRAW_BIN" "$@" </dev/null >"$TC/$t.out" 2>&1; echo $? > "$TC/$t.rc" ); }
rc() { cat "$TC/$1.rc" 2>/dev/null; }
said() { grep -v '^$' "$TC/$1.out" | tail -1; }
NEW=(--new vga --new-set WIDTH=64 --new-set HEIGHT=48)

run box "${NEW[@]}" --palette "$EGA" --draw-string "C4 R10 D10 L10 U10" --draw-string-set X=5 --draw-string-set Y=5 \
    --export "$TC/box.png" --export "$TC/box.draw" &
run var "${NEW[@]}" --palette "$EGA" --draw-string '"R=" + VARPTR$(N%) + "X" + VARPTR$(T$)' --draw-string-set X=2 --draw-string-set Y=20 \
    --draw-string-set COLOR=2 --draw-string-set V_N=7 --draw-string-set V_T=D3 --export "$TC/var.png" &
run rgb "${NEW[@]}" --draw-string "R5" --draw-string-set COLORS=RGB --draw-string-set COLOR=4294901760 \
    --draw-string-set X=1 --draw-string-set Y=1 --export "$TC/rgb.png" &
STAR=$(sed -n 's/^CONST DSTRX_STAR = "\([^"]*\)".*/\1/p' "$DRAW_ROOT/TOOLS/DRAW-STR-RUN.BI")
run star "${NEW[@]}" --draw-string "$STAR" --draw-string-set X=20 --draw-string-set Y=44 --export "$TC/star.png" &
run bad "${NEW[@]}" --draw-string "R10 Q5" --export "$TC/bad.png" &
wait
run reopen "$TC/box.draw" --palette "$C64" --export "$TC/reopen.png"

r=$(chk pal "$TC/box.png" "$EGA" 4 5 5 15 15)
[[ "$(rc box)" == 0 && "$r" == "0 "* ]] && pass "C4 R10 D10 L10 U10 from (5, 5): the square's 40 outline pixels in EGA colour 4, nothing else" \
    || fail "box: exit $(rc box), check '$r', console: $(said box)"
r=$(chk set "$TC/var.png" $(python3 "$TC/px.py" gpl "$EGA" 2) \
    $(for x in $(seq 2 9); do echo -n "$x,20 "; done) 9,21 9,22 9,23)
[[ "$(rc var)" == 0 && "$r" == "0 "* ]] && pass "an expression: R= + VARPTR\$(N%) drew N=7 (8 px), X + VARPTR\$(T\$) ran T\$=D3 (3 px)" \
    || fail "var: exit $(rc var), check '$r', console: $(said var)"
r=$(chk set "$TC/rgb.png" 255 0 0 1,1 2,1 3,1 4,1 5,1 6,1)
[[ "$(rc rgb)" == 0 && "$r" == "0 "* ]] && pass "COLORS=RGB: COLOR=&HFFFF0000 drew R5 in red" || fail "rgb: exit $(rc rgb), check '$r', console: $(said rgb)"
[[ "$(rc bad)" == 1 ]] && grep -qi "draw-string" "$TC/bad.out" && pass "R10 Q5: exit 1, the console says why: $(grep -i 'draw-string' "$TC/bad.out" | head -1 | sed 's/\x1b\[[0-9;]*m//g')" \
    || fail "bad: exit $(rc bad), console: $(said bad)"
r=$(chk star "$TC/star.png")
[[ -n "$STAR" && "$(rc star)" == 0 && "$r" == "1 2" ]] && pass "the new layer's star stands upright: one point at the top, two at the bottom" \
    || fail "star [$STAR]: exit $(rc star), top / bottom runs '$r', console: $(said star)"
r=$(chk pal "$TC/reopen.png" "$C64" 4 5 5 15 15)
[[ "$(rc reopen)" == 0 && "$r" == "0 "* ]] && pass "the .draw kept it a DRAW STRING layer: opened with the C=64 palette it drew in that colour 4" \
    || fail "reopen: exit $(rc reopen), check '$r', console: $(said reopen)"

# -- the GUI: the command palette's NEW DRAW STRING LAYER --
ds_line() { grep "^CLAY " "$DS_DUMPF" 2>/dev/null | grep '(DRAW@' | head -1; }
ds_xy() { ds_line | sed -n 's/.*(DRAW@\([-0-9.]*\),\([-0-9.]*\)).*/\1 \2/p'; }
ds_settle() { { hover 300 250; wait_for 0.15 "render"; hover 305 252; wait_for 0.15 "render"; } >&2; }
ds_cmd() { # never type unless the palette is open: the query would go in as hotkeys
    local try ok=0
    for try in 1 2 3; do
        park_mouse; key question; wait_for 1.0 "Command palette"
        grep -q '^POPUP cmdpalette' "$DS_DUMPF" 2>/dev/null && { ok=1; break; }
        ds_settle; grep -q '^POPUP cmdpalette' "$DS_DUMPF" 2>/dev/null && { ok=1; break; }
    done
    (( ok )) || { info "no palette for '$1'"; return 1; }
    type_text "$1"; wait_for "$(awk -v n=${#1} 'BEGIN{printf "%.1f", 0.6 + n * 0.08}')" "Filtered"
    key Return; wait_for 1.0 "$1"
}
ds_cmd "new draw string layer"
ds_settle
L=$(ds_line)
read -r _ SL ST _ <<< "$L"
LT=$(awk -v s="$SL" '$1=="LAYER" && $2==s {print $5; exit}' "$DS_DUMPF")
[[ -n "$L" && "$ST" == 1 && "$LT" == 7 ]] && pass "NEW DRAW STRING LAYER: a code layer (type 7), kind DRAW, drawn ($L)" \
    || fail "no DRAW STRING layer: [$L] type [$LT]; $(grep '^CLAY' "$DS_DUMPF" | head -2 | tr '\n' ' ')"
park_mouse; key ctrl+z; wait_for 1.0 "undo"; ds_settle
[[ -z "$(ds_line)" ]] && pass "Ctrl+Z: the layer is gone" || fail "after Ctrl+Z: $(ds_line)"
key ctrl+y; wait_for 1.0 "redo"; ds_settle
[[ -n "$(ds_line)" ]] && pass "Ctrl+Y: back, still a DRAW STRING layer" || fail "after Ctrl+Y: no DRAW STRING layer; $(grep '^CLAY' "$DS_DUMPF" | head -2 | tr '\n' ' ')"

# -- the Move tool: a drag moves the start; the arrows nudge it --
read -r X0 Y0 <<< "$(ds_xy)"
key v; wait_for 0.3 "move tool"
drag $CANVAS_CX $CANVAS_CY $(( CANVAS_CX + 40 )) $(( CANVAS_CY + 24 )); wait_for 0.5 "move drag"; ds_settle
read -r X1 Y1 <<< "$(ds_xy)"
[[ -n "$X0" && -n "$X1" ]] && (( ${X1%.*} > ${X0%.*} && ${Y1%.*} > ${Y0%.*} )) && pass "the Move tool's drag moved the start: $X0,$Y0 -> $X1,$Y1" \
    || fail "drag: start $X0,$Y0 -> $X1,$Y1 ($(ds_line))"
park_mouse; key ctrl+z; wait_for 1.0 "undo move"; ds_settle
read -r X2 Y2 <<< "$(ds_xy)"
[[ "$X2,$Y2" == "$X0,$Y0" && -n "$X0" ]] && pass "Ctrl+Z: the whole drag is one undo step (back to $X2,$Y2)" || fail "after Ctrl+Z: $X2,$Y2, wanted $X0,$Y0"
key Right; wait_for 0.5 "nudge"; ds_settle
read -r X3 Y3 <<< "$(ds_xy)"
[[ -n "$X0" ]] && (( ${X3%.*} == ${X0%.*} + 1 )) && [[ "$Y3" == "$Y0" ]] && pass "Right arrow (Move tool): X one more ($X3,$Y3)" || fail "Right arrow: $X0,$Y0 -> $X3,$Y3"
# -- its LAYER PROPERTIES form: a table --
lb() { grep -m1 "^LPPB $1 " "$DS_DUMPF" | cut -d' ' -f3-; }
read -r SX SY SW SH <<< "$(lb SRC)"; read -r XX XY XW XH <<< "$(lb X)"
read -r CX_ _ _ _ <<< "$(lb COLOR)"; read -r MX _ _ _ <<< "$(lb COLORS)"; read -r AX _ _ _ <<< "$(lb ANGLE)"
info "LPP $(grep -m1 '^LPP ' "$DS_DUMPF") | SRC $SX $SY $SW $SH | X $XX $XY $XW $XH | COLOR $CX_ COLORS $MX ANGLE $AX"
[[ -n "$SH" && -n "$XH" ]] && (( SH >= 3 * XH )) && pass "DRAW is a textarea: ${SH}px tall, a field ${XH}px" || fail "DRAW: box [$SX $SY $SW $SH], X [$XX $XY $XW $XH]"
[[ -n "$SX" && "$SX" == "$XX" && "$XX" == "$CX_" && "$CX_" == "$MX" && "$MX" == "$AX" ]] && pass "one column of fields: DRAW, X, COLOR, COLORS, ANGLE all start at x=$SX" \
    || fail "fields not in one column: DRAW $SX X $XX COLOR $CX_ COLORS $MX ANGLE $AX"
screenshot "draw-string-props"
if [[ -n "$XH" ]]; then
    read -r YX YY YW YH <<< "$(lb Y)"
    middle_click $(( XX + 6 )) $(( XY + XH / 2 )); wait_for 0.3 "middle X"
    middle_click $(( YX + 6 )) $(( YY + YH / 2 )); wait_for 0.3 "middle Y"
    ds_settle
    grep -q '^LPPV X=0$' "$DS_DUMPF" && grep -q '^LPPV Y=0$' "$DS_DUMPF" && pass "middle-click X, then Y: each back to its first value (0)" \
        || fail "middle-click: $(grep '^LPPV [XY]=' "$DS_DUMPF" | tr '\n' ' ')"
    screenshot "draw-string-middle-click"
fi
# RANDOM (the bar's GO, AMOUNT 100 %), five times: the start stays on the canvas, and it
# draws (a colour in the palette: state 1, no error) - X / Y's typed range is -32768..32767
read -r _ _ GX GY GW GH <<< "$(grep -m1 '^LPPX GO ' "$DS_DUMPF")"
read -r _ CVW CVH _ <<< "$(grep -m1 '^CANVAS ' "$DS_DUMPF")"
bad=""
if [[ -n "$GW" ]]; then
    for i in 1 2 3 4 5; do
        click $(( GX + GW / 2 )) $(( GY + GH / 2 )); wait_for 0.4 "random"; ds_settle
        read -r RX RY <<< "$(ds_xy)"; RC=$(sed -n 's/^LPPV COLOR=//p' "$DS_DUMPF" | head -1); read -r _ _ RST _ <<< "$(ds_line)"
        info "random $i: start $RX,$RY colour $RC ($(ds_line | cut -d'|' -f2))"
        { [[ -z "$RX" ]] || (( ${RX%.*} < 0 || ${RX%.*} >= CVW || ${RY%.*} < 0 || ${RY%.*} >= CVH )) || [[ "$RST" != 1 ]]; } && bad="$bad $RX,$RY(state $RST)"
    done
fi
[[ -n "$GW" && -n "$CVW" && -z "$bad" ]] && pass "RANDOM x5 at 100 %: the start stayed on the ${CVW}x$CVH canvas and it drew each time" || fail "RANDOM: GO [$GX $GY $GW $GH] canvas [$CVW $CVH], off the canvas:$bad"


# -- the factory presets (ASSETS/PRESETS/CODE-LAYERS/DRAWSTRING): the wheel over PRESET --
lppc() { grep -m1 '^LPPC ' "$DS_DUMPF" | awk '{ for (i = 3; i < NF; i++) if ($i ~ /^[0-9]+$/ && $(i+1) ~ /^[0-9]+$/) { n = ""; for (j = 2; j < i; j++) n = n (j > 2 ? "_" : "") $j; print n, $(i+1); exit } }'; }
read -r PCUR PN <<< "$(lppc)"
[[ -n "$PN" ]] && (( PN >= 20 )) && pass "the DRAW STRING factory presets reach LAYER PROPERTIES: $PN" || fail "LPPC: '$(grep -m1 '^LPPC ' "$DS_DUMPF")'"
read -r _ _ PX PY PW PH <<< "$(grep -m1 '^LPPX PRESET ' "$DS_DUMPF")"
if [[ -n "$PW" ]]; then
    scroll_down $(( PX + PW / 2 )) $(( PY + PH / 2 )); wait_for 0.8 "wheel"; ds_settle
    read -r PCUR PN <<< "$(lppc)"; read -r _ _ PST _ <<< "$(ds_line)"
    [[ "$PCUR" == "FILL_-_FLAG_(PALETTE)" && "$PST" == 1 ]] && grep -q '^LPPV SRC=C15 R30' "$DS_DUMPF" \
        && pass "the wheel over PRESET: FILL - FLAG (PALETTE) applied and drawn" || fail "after the wheel: '$PCUR' state $PST $(grep '^LPPV SRC' "$DS_DUMPF" | cut -c1-60)"
    for i in $(seq 1 25); do
        [[ "$PCUR" == VAR_-_SUNBURST* ]] && break
        scroll_down $(( PX + PW / 2 )) $(( PY + PH / 2 )); wait_for 0.4 "wheel"; read -r PCUR PN <<< "$(lppc)"
    done
    ds_settle; ds_settle; read -r _ _ PST _ <<< "$(ds_line)"
    [[ "$PCUR" == VAR_-_SUNBURST* && "$PST" == 1 ]] && grep -q '^LPPV V_RAY=30$' "$DS_DUMPF" \
        && pass "VAR - SUNBURST: its new variable RAY got an input holding the preset's 30, and it drew" \
        || fail "SUNBURST: '$PCUR' state $PST, $(grep '^LPPV V_' "$DS_DUMPF" | tr '\n' ' ') $(ds_line | cut -d'|' -f2)"
    # RAY edited, another preset, SUNBURST again: the preset's 30 (a stale copy of the edited value used to win)
    read -r LV LPX LPY LPW LPH _ <<< "$(grep -m1 '^LPP ' "$DS_DUMPF" | cut -d' ' -f2-)"
    for i in 1 2 3 4 5 6 7 8; do
        read -r _ _ FX FY FW FH <<< "$(grep -m1 '^LPPB V_RAY ' "$DS_DUMPF")"
        [[ -n "$FH" ]] && (( FY >= LPY && FY + FH <= LPY + LPH )) && break
        scroll_down $(( LPX + 8 )) $(( LPY + LPH / 2 )); wait_for 0.3 "scroll the form"; ds_settle
    done
    read -r _ _ FX FY FW FH <<< "$(grep -m1 '^LPPB V_RAY ' "$DS_DUMPF")"
    if [[ -n "$FH" ]] && (( FY >= LPY && FY + FH <= LPY + LPH )); then
        click $(( FX + FW / 2 )) $(( FY + FH / 2 )); wait_for 0.4 "focus RAY"
        key End; key BackSpace; key BackSpace; type_text "7"; wait_for 0.6 "typing"
        click $(( FX + FW / 2 )) $(( LPY + 6 )); wait_for 0.4 "away"; ds_settle
        grep -q '^LPPV V_RAY=7$' "$DS_DUMPF" && pass "RAY edited to 7" || fail "RAY edit: $(grep -i '^LPPV V_RAY' "$DS_DUMPF" | tr '\n' ' ')"
        read -r _ _ PX PY PW PH <<< "$(grep -m1 '^LPPX PRESET ' "$DS_DUMPF")"
        scroll_up $(( PX + PW / 2 )) $(( PY + PH / 2 )); wait_for 0.8 "wheel"; ds_settle
        scroll_down $(( PX + PW / 2 )) $(( PY + PH / 2 )); wait_for 0.8 "wheel"; ds_settle; ds_settle
        read -r PCUR PN <<< "$(lppc)"
        [[ "$PCUR" == VAR_-_SUNBURST* ]] && grep -q '^LPPV V_RAY=30$' "$DS_DUMPF" \
            && pass "another preset, then SUNBURST again: RAY is the preset's 30 again, not the edited 7" \
            || fail "SUNBURST again: '$PCUR', $(grep -i '^LPPV V_' "$DS_DUMPF" | tr '\n' ' ')"
    else
        fail "no RAY input in view: $(grep -m1 '^LPPB V_RAY ' "$DS_DUMPF") (panel $LPX $LPY ${LPW}x$LPH)"
    fi
fi
assert_no_crash
rm -rf "$TC"
