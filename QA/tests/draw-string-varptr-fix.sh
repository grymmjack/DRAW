#!/bin/bash
# =============================================================================
# draw-string-varptr-fix.sh — QA test: a VARPTR$ that needs its = (TOOLS/DRAW-STR
# DSTR_FIX / DSTR_vp_fix$, GUI/DRAW-STR-PANEL DSP_fix). QB64-PE's DRAW reads a variable
# only after = and each number needs its own: P=VARPTR$(F%),=VARPTR$(B%) - not
# P=VARPTR$(F%),VARPTR$(B%), and not "P=" + VARPTR$(F%) + "," + VARPTR$(B%) either.
#   2. the panel: typing P=VARPTR$(F%),VARPTR$(B%) - a mistake, the help line says
#      ",=VARPTR$" and F8; DSPF names the place
#   3. F8 in the editor writes the = : no mistake, the layer drew
#   4. Ctrl+Z gives the wrong string back (one step); a click on the help line fixes it too
#   5. C VARPTR$(K%) (no =): F8 writes C =VARPTR$(K%)
#   6. CLI: the form without the second = fails, naming the fix; with it, the box is
#      filled with F (EGA 2) inside a border of B (EGA 4)
# Dump: DSP / DSPT / DSPR / DSPH / DSPF (DSP_dump$), CLAY.
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE DOCK_DUMP=QA/.dock-dump.txt DRAW_STRING_PANEL=TRUE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== DRAW STRING: VARPTR\$ fill + border, the = fix ==="
D="$DRAW_ROOT/QA/.dock-dump.txt"
TC="$(mktemp -d /tmp/draw-qa-dsvp-XXXXXX)"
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
cli() { # name, string: a 32x32 document, the string at 2,2, F=2 B=4, exported to $TC/name.png
    ( cd "$DRAW_ROOT"; mkdir -p "$TC/home"; HOME="$TC/home" XDG_CONFIG_HOME="$TC/home/.config" APPDATA="$TC/home/.config" XDG_DATA_HOME="$TC/home/.local/share" DRAW_DATA_DIR="$TC/home/.local/share/DRAW" \
        XDG_CACHE_HOME="$TC/home/.cache" LOCALAPPDATA="$TC/home/.cache" timeout --foreground -k 5 120 "$DRAW_BIN" --new vga --new-set WIDTH=32 --new-set HEIGHT=32 \
        --palette "$EGA" --draw-string "$2" --draw-string-set X=2 --draw-string-set Y=2 \
        --draw-string-set V_F=2 --draw-string-set V_B=4 --export "$TC/$1.png" </dev/null >"$TC/$1.out" 2>&1; echo $? > "$TC/$1.rc" )
}

BOX='C4 R10 D10 L10 U10 BF2'

# -- 2. the panel: the mistake, the help line, the place --
ds_cmd "new draw string layer"; st
read -r VIS PX PY PW PH _ <<< "$(dl DSP)"
[[ "$VIS" == 1 ]] || fail "no panel: DSP '$(dl DSP)'"
read -r EX EY EW EH <<< "$(dl DSPE)"
click $(( EX + EW - 20 )) $(( EY + EH - 6 )); wait_for 0.3 "focus"
key ctrl+a; wait_for 0.2 "select all"
BAD="$BOX P=VARPTR\$(F%),VARPTR\$(B%)"
type_text "$BAD"; wait_for 1.0 "typing"; st
read -r FIX FX FY FW FH <<< "$(dl DSPF)"
WANT=$(( ${#BOX} + 1 + 14 + 1 )) # (the second VARPTR$, 1-based)
[[ "$(dl DSPT)" == "$BAD" && "$(dl DSPR)" != *" -" ]] && pass "the panel took '$BAD' - a mistake" || fail "DSPT '$(dl DSPT)' DSPR '$(dl DSPR)'"
[[ "$FIX" == "$WANT" ]] && pass "DSPF: the fix is at the second VARPTR\$ (char $FIX)" || fail "DSPF '$(dl DSPF)', wanted $WANT"
park_mouse; wait_for 0.3 "render"
H=$(dl DSPH)
[[ "$H" == *",=VARPTR\$"* && "$H" == *"F8"* ]] && pass "the help line: '$H'" || fail "DSPH '$H'"

# -- 3. F8 --
key Escape; wait_for 1.8 "the burst of typing ends (DSP_PAUSE)"
HIST0=$(grep -m1 '^HIST ' "$D")
click $(( EX + EW - 20 )) $(( EY + EH - 6 )); wait_for 0.3 "focus"
key F8; wait_for 0.6 "F8"; st
GOOD="$BOX P=VARPTR\$(F%),=VARPTR\$(B%)"
[[ "$(dl DSPT)" == "$GOOD" ]] && pass "F8 wrote the =: '$(dl DSPT)'" || fail "after F8: DSPT '$(dl DSPT)'"
[[ "$(dl DSPR)" == "0 0 -" && "$(dl DSPF)" == 0* ]] && pass "no mistake, nothing to fix" || fail "after F8: DSPR '$(dl DSPR)' DSPF '$(dl DSPF)'"
CL=$(grep '^CLAY ' "$D" | grep '(DRAW@' | head -1)
read -r _ _ CST _ <<< "$CL"
[[ "$CST" == 1 && "$CL" == *"|" ]] && pass "the layer drew it, no error" || fail "CLAY '$CL'"

# -- 4. Ctrl+Z: the wrong string back; a click on the help line fixes it --
key Escape; wait_for 1.8 "the burst ends"
key ctrl+z; wait_for 0.8 "undo"; st
[[ "$(dl DSPT)" == "$BAD" ]] && pass "Ctrl+Z gave the wrong string back" || fail "after Ctrl+Z: DSPT '$(dl DSPT)' ($HIST0 -> $(grep -m1 '^HIST ' "$D"))"
read -r FIX FX FY FW FH <<< "$(dl DSPF)"
if [[ "$FIX" == "$WANT" && -n "$FH" ]]; then
    click $(( FX + 30 )) $(( FY + FH / 2 )); wait_for 0.6 "click the help line"; st
    [[ "$(dl DSPT)" == "$GOOD" ]] && pass "a click on the help line wrote the =" || fail "after the click ($FX $FY $FW $FH): DSPT '$(dl DSPT)'"
else
    fail "after Ctrl+Z: DSPF '$(dl DSPF)'"
fi

# -- 5. C VARPTR$(K%): F8 puts C =VARPTR$(K%) --
click $(( EX + EW - 20 )) $(( EY + EH - 6 )); wait_for 0.3 "focus"
key ctrl+a; wait_for 0.2 "select all"
type_text 'C VARPTR$(K%) R10'; wait_for 0.8 "typing"; st
[[ "$(dl DSPF)" == "3 "* ]] && pass "C VARPTR\$(K%): the fix is at char 3" || fail "DSPF '$(dl DSPF)' (DSPR '$(dl DSPR)')"
key F8; wait_for 0.6 "F8"; st
[[ "$(dl DSPT)" == 'C =VARPTR$(K%) R10' && "$(dl DSPR)" == "0 0 -" ]] && pass "F8: 'C =VARPTR\$(K%) R10', no mistake" || fail "after F8: DSPT '$(dl DSPT)' DSPR '$(dl DSPR)'"
screenshot "draw-string-varptr-fix"

# -- 6. CLI (last: the CLI runs take the X focus from the DRAW under test) --
cli bad "$BOX P=VARPTR\$(F%),VARPTR\$(B%)"
grep -q ',=VARPTR' "$TC/bad.out" && [[ "$(cat "$TC/bad.rc")" != 0 ]] \
    && pass "P=VARPTR\$(F%),VARPTR\$(B%) fails, naming ,=VARPTR\$: $(grep -m1 ',=VARPTR' "$TC/bad.out" | sed 's/\x1b\[[0-9;]*m//g')" \
    || fail "the wrong form: exit $(cat "$TC/bad.rc"), console: $(grep -v '^$' "$TC/bad.out" | tail -2)"
cli good "$BOX P=VARPTR\$(F%),=VARPTR\$(B%)"
r=$(python3 - "$TC/good.png" "$EGA" <<'PY'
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
cols = [tuple(int(v) for v in l.split()[:3]) for l in open(sys.argv[2], encoding="latin-1") if l.strip()[:1].isdigit()]
fill, bord = cols[2], cols[4]
inside = sum(1 for y in range(3, 12) for x in range(3, 12) if img[y][x] == fill)
edge = sum(1 for x in range(2, 13) if img[2][x] == bord and img[12][x] == bord)
print(inside, edge)
PY
)
[[ "$(cat "$TC/good.rc")" == 0 && "$r" == "81 11" ]] && pass "P=VARPTR\$(F%),=VARPTR\$(B%): the inside is F (81 px of EGA 2), the border B (EGA 4)" \
    || fail "the right form: exit $(cat "$TC/good.rc"), inside / edge '$r', console: $(grep -v '^$' "$TC/good.out" | tail -1)"

rm -rf "$TC"
