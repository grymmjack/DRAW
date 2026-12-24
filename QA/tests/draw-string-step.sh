#!/bin/bash
# =============================================================================
# draw-string-step.sh — QA test: the DRAW STRING panel's step-through and VARPTR$ typed
# into a plain string (PLANS/DRAW-STRING.md phase 3; GUI/DRAW-STR-PANEL, TOOLS/DRAW-STR
# DSTR_STEP_*, TOOLS/DRAW-STR-RUN DSTRX_step_paint / DSTRX_turtle).
#   1. CLI: X VARPTR$(T$) R=VARPTR$(N%) - no quotes, no + - draws T$=D3 then N=7
#   2. the panel takes "C4 R10 D10 X VARPTR$(S$) L10 U10" with no mistake: six steps
#      (C4 R10 D10 XS$ L10 U10; S$ is empty)
#   3. |<: stepping, nothing drawn yet (h 0 of 6) - the canvas changed (the square ghosted)
#   4. > > >: h 3, D10 lit in the editor (chars 8-10), the pen moved 10 right, 10 down
#   5. F10 / Shift+F10 in the editor (it keeps the keyboard): h 4 (the X), back to 3
#   6. faster, PLAY from the start: it plays to the end and stops (h 6 of 6)
#   7. < from the end: h 5; >|: h 6
#   8. STOP: not stepping, the canvas as before the step-through; no undo step was made
#   9. LAYER PROPERTIES' S input (its VARPTR$): typing 10 there makes the string wrong - the
#      panel says so (a number given to X); a click in the editor then takes the keyboard
#      from that field: End + BackSpace edit the string, not the field
# Dump: DSP / DSPT / DSPR / DSPX / DSPB (DSP_dump$), HIST.
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE DOCK_DUMP=QA/.dock-dump.txt DRAW_STRING_PANEL=TRUE DRAW_STRING_STEP_SPEED=20 LAYER_PROPS_PANEL=TRUE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== DRAW STRING step-through ==="
D="$DRAW_ROOT/QA/.dock-dump.txt"
TC="$(mktemp -d /tmp/draw-qa-dstep-XXXXXX)"
EGA="$DRAW_ROOT/ASSETS/PALETTES/EGA (16).GPL"

dl() { grep -m1 "^$1 " "$D" | cut -d' ' -f2-; }
st() { { hover 300 250; wait_for 0.15 "render"; hover 305 252; wait_for 0.15 "render"; } >&2; }
ds_cmd() { # never type unless the palette is open: the query would go in as hotkeys
    local try ok=0
    for try in 1 2 3; do
        park_mouse; key question; wait_for 1.0 "Command palette"
        grep -q '^POPUP cmdpalette' "$D" 2>/dev/null && { ok=1; break; }
        st; grep -q '^POPUP cmdpalette' "$D" 2>/dev/null && { ok=1; break; }
    done
    (( ok )) || { info "no palette for '$1'"; return 1; }
    type_text "$1"; wait_for "$(awk -v n=${#1} 'BEGIN{printf "%.1f", 0.6 + n * 0.08}')" "Filtered"
    key Return; wait_for 1.0 "$1"
}
btn() { # press transport button $1 (1 |< 2 < 3 > 4 IN 5 OUT 6 >| 7 PLAY 8 STOP 9 - 10 +)
    local x y w h
    read -r x y w h <<< "$(grep -m1 "^DSPB $1 " "$D" | cut -d' ' -f3-)"
    [[ -n "$h" ]] || { info "no DSPB $1"; return 1; }
    click $(( x + w / 2 )) $(( y + h / 2 )); wait_for 0.4 "transport $1"
}
step() { read -r SON SH SN SPL SSP SMA SMB SPX SPY SANG <<< "$(dl DSPX)"; }

# -- 1. CLI: VARPTR$ typed into a plain string --
( cd "$DRAW_ROOT"; mkdir -p "$TC/home"; HOME="$TC/home" XDG_CONFIG_HOME="$TC/home/.config" APPDATA="$TC/home/.config" XDG_DATA_HOME="$TC/home/.local/share" DRAW_DATA_DIR="$TC/home/.local/share/DRAW" \
    XDG_CACHE_HOME="$TC/home/.cache" LOCALAPPDATA="$TC/home/.cache" timeout --foreground -k 5 120 "$DRAW_BIN" --new vga --new-set WIDTH=64 --new-set HEIGHT=48 \
    --palette "$EGA" --draw-string 'X VARPTR$(T$) R=VARPTR$(N%)' --draw-string-set X=2 --draw-string-set Y=20 \
    --draw-string-set COLOR=2 --draw-string-set V_N=7 --draw-string-set V_T=D3 --export "$TC/bare.png" </dev/null >"$TC/bare.out" 2>&1; echo $? > "$TC/bare.rc" )
r=$(python3 - "$TC/bare.png" "$EGA" <<'PY'
import sys, zlib, struct
b = open(sys.argv[1], "rb").read(); i = 8; w = h = ct = 0; dat = b""
while i < len(b):
    n, t = struct.unpack(">I4s", b[i:i + 8]); c = b[i + 8:i + 8 + n]; i += 12 + n
    if t == b"IHDR": w, h, _, ct = struct.unpack(">IIBB", c[:10])
    elif t == b"IDAT": dat += c
bpp = 4 if ct == 6 else 3; raw = zlib.decompress(dat); s = w * bpp; img = []; prev = bytearray(s); o = 0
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
    img.append([tuple(cur[x * bpp:x * bpp + 3]) for x in range(w)]); prev = cur
cols = [l.split()[:3] for l in open(sys.argv[2], encoding="latin-1") if l.strip()[:1].isdigit()]
c = tuple(int(v) for v in cols[2])
want = {(2, y) for y in range(20, 24)} | {(x, 23) for x in range(2, 10)}
got = {(x, y) for y, r in enumerate(img) for x, v in enumerate(r) if v == c}
print(len(want ^ got))
PY
)
[[ "$(cat "$TC/bare.rc")" == 0 && "$r" == 0 ]] && pass "X VARPTR\$(T\$) R=VARPTR\$(N%) (no quotes, no +): T\$=D3 then N=7 drawn" \
    || fail "bare: exit $(cat "$TC/bare.rc"), check '$r', console: $(grep -v '^$' "$TC/bare.out" | tail -1)"

# -- 2. the panel takes the string --
ds_cmd "new draw string layer"; st
read -r VIS PX PY PW PH _ <<< "$(dl DSP)"
[[ "$VIS" == 1 ]] || fail "no panel: DSP '$(dl DSP)'"
read -r EX EY EW EH <<< "$(dl DSPE)"
click $(( EX + EW - 20 )) $(( EY + EH - 6 )); wait_for 0.3 "focus"
key ctrl+a; wait_for 0.2 "select all"
SRC='C4 R10 D10 X VARPTR$(S$) L10 U10'
type_text "$SRC"; wait_for 0.8 "typing"; st
[[ "$(dl DSPT)" == "$SRC" && "$(dl DSPR)" == "0 0 -" ]] && pass "the panel took '$SRC' with no mistake" || fail "DSPT '$(dl DSPT)' DSPR '$(dl DSPR)'"
key Escape; wait_for 1.8 "the burst of typing ends (DSP_PAUSE)"
HIST0=$(grep -m1 '^HIST ' "$D")
step
[[ "$SON" == 0 ]] && pass "not stepping yet" || fail "DSPX before: '$(dl DSPX)'"
park_mouse; wait_for 0.3 "render"
dk_scr # (SCR_W .. and the canvas's column: CAN_LX - CAN_RX, DOCK_TOP)
snap_region "$CAN_LX" "$DOCK_TOP" $(( CAN_RX - CAN_LX )) $(( PY - DOCK_TOP )) "whole"; SN_WHOLE=$SNAP_RESULT

# -- 3. |< : nothing drawn yet --
btn 1; st; step
[[ "$SON" == 1 && "$SH" == 0 && "$SN" == 6 ]] && pass "|<: stepping, step 0 of 6" || fail "after |<: DSPX '$(dl DSPX)'"
park_mouse; wait_for 0.3 "render"
snap_region "$CAN_LX" "$DOCK_TOP" $(( CAN_RX - CAN_LX )) $(( PY - DOCK_TOP )) "start"; SN_START=$SNAP_RESULT
assert_regions_differ "$SN_WHOLE" "$SN_START" "the canvas shows the step-through (the square ghosted)"
X0=$SPX; Y0=$SPY

# -- 4. > > > --
btn 3; btn 3; btn 3; st; step
[[ "$SH" == 3 && "$SMA" == 8 && "$SMB" == 10 ]] && pass "> x3: step 3, D10 lit (chars $SMA-$SMB)" || fail "after > x3: DSPX '$(dl DSPX)'"
[[ $(( SPX - X0 )) == 10 && $(( SPY - Y0 )) == 10 ]] && pass "the pen moved 10 right, 10 down ($X0,$Y0 -> $SPX,$SPY)" || fail "pen $X0,$Y0 -> $SPX,$SPY"
park_mouse; wait_for 0.3 "render"
screenshot "draw-string-step-3"

# -- 5. F10 / Shift+F10 while the editor has the keyboard --
click $(( EX + EW - 20 )) $(( EY + EH - 6 )); wait_for 0.3 "focus"
key F10; wait_for 0.3 "F10"; st; step
[[ "$SH" == 4 ]] && pass "F10: step 4 (the X; S\$ is empty)" || fail "after F10: DSPX '$(dl DSPX)'"
key shift+F10; wait_for 0.3 "Shift+F10"; st; step
[[ "$SH" == 3 ]] && pass "Shift+F10: back to step 3" || fail "after Shift+F10: DSPX '$(dl DSPX)'"
key Escape; wait_for 0.3 "esc"

# -- 6. PLAY to the end --
btn 10; btn 10; st; step
SPD=$SSP
btn 1; btn 7; wait_for 2.0 "play the steps"; st; step
[[ "$SON" == 1 && "$SH" == 6 && "$SPL" == 0 ]] && pass "PLAY at $SPD steps a second: played to step 6 of 6 and stopped" || fail "after PLAY: DSPX '$(dl DSPX)'"

# -- 7. < from the end, >| --
btn 2; st; step
[[ "$SH" == 5 ]] && pass "<: step 5" || fail "after <: DSPX '$(dl DSPX)'"
btn 6; st; step
[[ "$SH" == 6 ]] && pass ">|: step 6" || fail "after >|: DSPX '$(dl DSPX)'"

# -- 8. STOP: the layer whole again, no undo step --
btn 8; st; step
[[ "$SON" == 0 ]] && pass "STOP: not stepping" || fail "after STOP: DSPX '$(dl DSPX)'"
park_mouse; wait_for 0.3 "render"
snap_region "$CAN_LX" "$DOCK_TOP" $(( CAN_RX - CAN_LX )) $(( PY - DOCK_TOP )) "after"; SN_AFTER=$SNAP_RESULT
assert_regions_same "$SN_WHOLE" "$SN_AFTER" "the canvas is as before the step-through"
[[ "$(grep -m1 '^HIST ' "$D")" == "$HIST0" ]] && pass "stepping made no undo step" || fail "HIST '$HIST0' -> '$(grep -m1 '^HIST ' "$D")'"

# -- 9. a variable's field, then back to the editor --
read -r LV LPX LPY LPW LPH _ <<< "$(dl LPP)"
for i in 1 2 3 4 5 6 7 8; do # (the form is longer than the panel: scroll the S field into view)
    LX=$(grep -m1 "^LPPB V_S " "$D"); read -r _ _ FX FY FW FH <<< "$LX"
    [[ -n "$FH" ]] && (( FY >= LPY && FY + FH <= LPY + LPH )) && break
    scroll_down $(( LPX + 8 )) $(( LPY + LPH / 2 )); wait_for 0.3 "scroll the form"; st
done
LX=$(grep -m1 "^LPPB V_S " "$D")
read -r _ _ FX FY FW FH <<< "$LX"
if [[ -z "$FH" ]]; then fail "no LPPB V_S field: $(grep "^LPPB" "$D" | tr '\n' ' ')"; else
    click $(( FX + FW / 2 )) $(( FY + FH / 2 )); wait_for 0.4 "focus the S field"
    type_text "10"; wait_for 0.8 "typing"; st
    grep -q '^LPPV V_S=10$' "$D" && pass "S\$ = 10 typed in LAYER PROPERTIES" || fail "LPPV: $(grep '^LPPV V_S' "$D")"
    [[ "$(dl DSPR)" == *"a number: X runs a string of DRAW commands"* ]] && pass "the panel says why: $(dl DSPR)" || fail "DSPR '$(dl DSPR)'"
    click $(( EX + EW - 20 )) $(( EY + EH - 6 )); wait_for 0.4 "focus the editor"
    key End; key BackSpace; wait_for 0.6 "erase"; st
    [[ "$(dl DSPT)" == "${SRC%?}" ]] && pass "a click in the editor took the keyboard: BackSpace erased in the string" || fail "DSPT '$(dl DSPT)' (wanted '${SRC%?}')"
    grep -q '^LPPV V_S=10$' "$D" && pass "... not in the S field (still 10)" || fail "LPPV after: $(grep '^LPPV V_S' "$D")"
fi
rm -rf "$TC"
assert_no_crash
