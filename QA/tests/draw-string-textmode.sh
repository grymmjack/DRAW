#!/bin/bash
# =============================================================================
# draw-string-textmode.sh — QA test: Layer > DRAW STRING INTO TEXTMODE (action 2960,
# --draw-string-textmode; TOOLS/DRAW-STR-RUN DSTRX_to_textmode%, PLANS/DRAW-STRING.md
# EX2): a DRAW STRING layer's picture laid on the TEXTMODE layer under it and turned
# into half-blocks by the drawing tools' own translation (TM_hb_commit%).
#   1. CLI, an outline rect in C12 on an ANSI page: the top edge bottom halves, the
#      sides full blocks, the bottom edge bottom halves - all FG 12 (the exported .bin)
#   2. CLI, the rect filled (P): the inside full blocks
#   3. CLI, no TEXTMODE layer: exit 1, the console says why
#   4. GUI: the command palette's DRAW String into TEXTMODE - the cells (TMHR) have
#      the rect, the DRAW STRING layer is hidden, the TEXTMODE layer current, one undo
#      step; Ctrl+Z clears the cells, Ctrl+Y brings them back
# Dump: TMHR row |cells (two characters a cell: top, bottom half - 0-F, "." clear);
# LAYER slot z parent type collapsed visible ...; LAYERN slot current name; HIST cur n.
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE DOCK_DUMP=QA/.dock-dump.txt
# QA-TIMEOUT: 300
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== DRAW STRING into TEXTMODE ==="

TC="$(mktemp -d /tmp/draw-qa-dstm-XXXXXX)"
mkdir -p "$TC/home"
D="$DRAW_ROOT/QA/.dock-dump.txt"

run() { local t=$1; shift; ( cd "$DRAW_ROOT"; mkdir -p "$TC/home/$t"; HOME="$TC/home/$t" XDG_CONFIG_HOME="$TC/home/$t/.config" APPDATA="$TC/home/$t/.config" XDG_DATA_HOME="$TC/home/$t/.local/share" DRAW_DATA_DIR="$TC/home/$t/.local/share/DRAW" \
        XDG_CACHE_HOME="$TC/home/$t/.cache" LOCALAPPDATA="$TC/home/$t/.cache" timeout --foreground -k 5 120 "$DRAW_BIN" "$@" </dev/null >"$TC/$t.out" 2>&1; echo $? > "$TC/$t.rc" ); }
rc() { cat "$TC/$1.rc" 2>/dev/null; }
said() { grep -v '^$' "$TC/$1.out" | sed 's/\x1b\[[0-9;]*m//g' | grep -m1 -i "$2"; }
# an 80-column .bin as rows of ^ _ # . (top / bottom half, full, blank) + its FG colours
cells() { python3 -I - "$TC/$1.bin" <<'E'
import sys
d = open(sys.argv[1], 'rb').read()
for r in range(len(d) // 160):
    row = d[r * 160:(r + 1) * 160]
    s = ''.join('.' if row[i] in (0, 32) else {223: '^', 220: '_', 219: '#'}.get(row[i], '?') for i in range(0, 160, 2)).rstrip('.')
    fg = ''.join(sorted(set('%x' % (row[i + 1] & 15) for i in range(0, 160, 2) if row[i] not in (0, 32))))
    if s: print('%d:%s:%s' % (r, s, fg))
E
}
RECT="BM10,10 R40 D16 L40 U16"

run out --textmode ansi --draw-string "C12 $RECT" --draw-string-textmode --export "$TC/out.bin"
got=$(cells out | tr '\n' ' ')
if [[ "$(rc out)" == 0 && "$got" =~ ^0:\.(_+):c\ 1:\.#(_+)#:c\ $ && ${#BASH_REMATCH[1]} -eq $(( ${#BASH_REMATCH[2]} + 2 )) ]]; then
    pass "the outline as half-blocks in FG 12: $got"
else fail "outline: exit $(rc out), cells [$got]"; fi
said out "drawn into" >/dev/null && pass "the console says it: $(said out 'drawn into')" || fail "no 'drawn into' line: $(cat "$TC/out.out" | tail -3)"

run fill --textmode ansi --draw-string "C14 $RECT BM+5,+5 P14,14" --draw-string-textmode --export "$TC/fill.bin"
got=$(cells fill | tr '\n' ' ')
[[ "$(rc fill)" == 0 && "$got" =~ ^0:\._+:e\ 1:\.#+:e\ $ ]] && pass "filled: the inside full blocks in FG 14: $got" || fail "filled: exit $(rc fill), cells [$got]"

run none --new vga --draw-string "R10" --draw-string-textmode --export "$TC/none.png"
[[ "$(rc none)" == 1 ]] && said none "no TEXTMODE layer" >/dev/null && pass "no TEXTMODE layer: exit 1 - $(said none 'no TEXTMODE layer')" || fail "none: exit $(rc none), $(tail -3 "$TC/none.out")"

# -- the GUI --
st() { { hover 300 250; wait_for 0.15 "render"; hover 305 252; wait_for 0.15 "render"; } >&2; }
ds_cmd() {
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
lit() { grep '^TMHR ' "$D" | sed 's/.*|//' | tr -cd '0-9A-F' | wc -c; }
row() { grep -m1 "^TMHR $1 " "$D" | sed 's/.*|//' | sed 's/\.*$//'; }
hist() { grep -m1 '^HIST ' "$D" | cut -d' ' -f2-3; }
cur() { grep '^LAYERN ' "$D" | awk '$3 == -1 {print $2}'; }
vis() { grep -m1 "^LAYER $1 " "$D" | awk '{print $7}'; }
draw_quit
draw_settle
DRAW_EXTRA_ARGS="--textmode ansi --draw-string C12BM10,10R40D16L40U16"
draw_launch 15
wait_for 1.5 "launched"
assert_no_crash
key Escape; wait_for 0.4 "no editing"
st
DS=$(cur)
H0=$(hist)
info "DRAW STRING layer $DS current, HIST $H0, visible $(vis "$DS")"
[[ -n "$DS" && "$(vis "$DS")" == -1 ]] && pass "the DRAW STRING layer ($DS) is current and shown" || fail "start: current [$DS] visible [$(vis "$DS")]"
ds_cmd "string into textmode"; st; st
TL=$(cur)
r0=$(row 0); r1=$(row 1); n1=$(lit)
info "after: current $TL, rows [$r0] [$r1], lit $n1, HIST $(hist)"
[[ -n "$TL" && "$TL" != "$DS" ]] && pass "the TEXTMODE layer ($TL) is current" || fail "current after: [$TL]"
[[ "$(vis "$DS")" == 0 ]] && pass "the DRAW STRING layer is hidden" || fail "DRAW STRING layer visible [$(vis "$DS")]"
[[ "$r0" =~ ^\.\.(\.C)+$ && "$r1" =~ ^\.\.CC(\.C)+CC$ ]] && pass "the cells have the rect in C (TMHR 0 [$r0], 1 [$r1])" || fail "cells: [$r0] [$r1]"
[[ "$(hist | cut -d' ' -f1)" -eq $(( $(cut -d' ' -f1 <<< "$H0") + 1 )) ]] && pass "one undo step (HIST $H0 -> $(hist))" || fail "HIST $H0 -> $(hist)"
key ctrl+z; wait_for 0.8 "undo"; st
[[ "$(lit)" == 0 ]] && pass "Ctrl+Z: the cells clear again" || fail "after Ctrl+Z: lit $(lit), [$(row 0)] [$(row 1)]"
key ctrl+y; wait_for 0.8 "redo"; st
[[ "$(lit)" == "$n1" && "$(row 1)" == "$r1" ]] && pass "Ctrl+Y: the rect again ($n1 halves)" || fail "after Ctrl+Y: lit $(lit) (want $n1), [$(row 1)]"
ds_cmd "string into textmode"; st
assert_no_crash
pass "run again with a TEXTMODE layer current: no crash"
rm -rf "$TC"
draw_quit
DRAW_EXTRA_ARGS=""
info "=== DRAW STRING into TEXTMODE PASSED ==="
