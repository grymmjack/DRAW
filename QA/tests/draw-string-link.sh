#!/bin/bash
# =============================================================================
# draw-string-link.sh — QA test: a DRAW STRING layer linked to a file (LAYER PROPERTIES >
# SOURCE: FILE = LINK, WHICH = LINK_DRAW; Layer > LINK DRAW STRING TO A FILE..., action
# 2961; TOOLS/DRAW-STR DSTR_link_pick%, TOOLS/DRAW-STR-RUN DSTRX_link_load% /
# DSTRX_link_tick; PLANS/DRAW-STRING.md EX3): its string read from a .txt or a .bas,
# again whenever the file changes.
#   1. CLI, a .txt (a ' note, two lines): the square drawn (40 px), not the inline R1
#   2. CLI, a .bas: WHICH=2 = its second DRAW (DRAW house$), WHICH=roof = a CONST never
#      drawn, WHICH=3 = U=VARPTR$(n%) with the program's n% = 6
#   3. CLI, a file that is not there / WHICH past the end: exit 1, the console says why
#   4. a .draw saved linked, the file changed, the .draw opened: the file's new string
#   5. GUI: the string (DSLK) and the form (LPPV LINK=) follow the file - rewritten,
#      removed (the string kept), written again; the same string again: no redraw
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE DOCK_DUMP=QA/.dock-dump.txt LAYER_PROPS_PANEL=TRUE
# QA-TIMEOUT: 300
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== DRAW STRING linked to a file ==="

TC="$(mktemp -d /tmp/draw-qa-dslk-XXXXXX)"
mkdir -p "$TC/home"
D="$DRAW_ROOT/QA/.dock-dump.txt"

run() { local t=$1; shift; ( cd "$DRAW_ROOT"; mkdir -p "$TC/home/$t"; HOME="$TC/home/$t" XDG_CONFIG_HOME="$TC/home/$t/.config" APPDATA="$TC/home/$t/.config" XDG_DATA_HOME="$TC/home/$t/.local/share" DRAW_DATA_DIR="$TC/home/$t/.local/share/DRAW" \
        XDG_CACHE_HOME="$TC/home/$t/.cache" LOCALAPPDATA="$TC/home/$t/.cache" timeout --foreground -k 5 120 "$DRAW_BIN" "$@" </dev/null >"$TC/$t.out" 2>&1; echo $? > "$TC/$t.rc" ); }
rc() { cat "$TC/$1.rc" 2>/dev/null; }
said() { grep -v '^$' "$TC/$1.out" | sed 's/\x1b\[[0-9;]*m//g' | grep -m1 -i "$2"; }
lit() { magick "$TC/$1.png" -alpha extract -threshold 50% -format '%[fx:round(mean*w*h)]' info: 2>/dev/null; }
NEW=(--new vga --new-set WIDTH=32 --new-set HEIGHT=32)
at() { echo --draw-string R1 --draw-string-set X=$1 --draw-string-set Y=$2 --draw-string-set LINK=$3; }

printf "' a square\nR10 D10\nL10 U10\n" > "$TC/sq.txt"
printf 'SCREEN 12\nCONST ROOF$ = "E5 F5"\nhouse$ = "R20 D20 L20 U20"\nDRAW "R3"\nn%% = 6: DRAW house$\nDRAW "U=" + VARPTR$(n%%)\n' > "$TC/p.bas"

run txt "${NEW[@]}" $(at 5 5 "$TC/sq.txt") --export "$TC/txt.png"
[[ "$(rc txt)" == 0 && "$(lit txt)" == 40 ]] && pass "a .txt: its square drawn (40 px), the ' note left out" || fail "txt: exit $(rc txt), $(lit txt) px, $(tail -2 "$TC/txt.out")"
run b2 "${NEW[@]}" $(at 5 5 "$TC/p.bas") --draw-string-set LINK_DRAW=2 --export "$TC/b2.png"
[[ "$(rc b2)" == 0 && "$(lit b2)" == 80 ]] && pass "a .bas, WHICH=2: DRAW house\$ (80 px)" || fail "b2: exit $(rc b2), $(lit b2) px"
run bn "${NEW[@]}" $(at 5 15 "$TC/p.bas") --draw-string-set LINK_DRAW=roof --export "$TC/bn.png"
[[ "$(rc bn)" == 0 && "$(lit bn)" == 11 ]] && pass "WHICH=roof: the CONST ROOF\$ (E5 F5, 11 px)" || fail "bn: exit $(rc bn), $(lit bn) px"
run b3 "${NEW[@]}" $(at 5 25 "$TC/p.bas") --draw-string-set LINK_DRAW=3 --export "$TC/b3.png"
[[ "$(rc b3)" == 0 && "$(lit b3)" == 7 ]] && pass "WHICH=3: U=VARPTR\$(n%) with the program's n% = 6 (7 px)" || fail "b3: exit $(rc b3), $(lit b3) px"
run miss "${NEW[@]}" $(at 5 5 "$TC/nope.txt") --export "$TC/miss.png"
[[ "$(rc miss)" == 1 ]] && said miss "not there" >/dev/null && pass "no such file: exit 1 - $(said miss 'not there' | cut -c1-70)" || fail "miss: exit $(rc miss), $(tail -2 "$TC/miss.out")"
run past "${NEW[@]}" $(at 5 5 "$TC/p.bas") --draw-string-set LINK_DRAW=9 --export "$TC/past.png"
[[ "$(rc past)" == 1 ]] && said past "has 3 DRAW" >/dev/null && pass "WHICH=9: exit 1 - $(said past 'has 3 DRAW' | cut -c1-70)" || fail "past: exit $(rc past), $(tail -2 "$TC/past.out")"

printf "R10 D10 L10 U10\n" > "$TC/a.txt"
run save "${NEW[@]}" $(at 5 5 "$TC/a.txt") --export "$TC/l.draw"
printf "R20\n" > "$TC/a.txt"
run open "$TC/l.draw" --export "$TC/open.png"
[[ "$(rc save)" == 0 && "$(rc open)" == 0 && "$(lit open)" == 21 ]] && pass "a .draw saved linked, the file changed, opened: the new string (R20, 21 px)" || fail "round trip: exit $(rc save) $(rc open), $(lit open) px"

# -- the GUI: the file changes under a running DRAW --
st() { { hover 300 250; wait_for 0.15 "render"; hover 305 252; wait_for 0.15 "render"; } >&2; }
dslk() { grep -m1 '^DSLK ' "$D" | cut -d' ' -f3-; }
renders() { grep -m1 '^CLAYJ ' "$D" | awk '{print $3}'; }
look() { wait_real 1.2 "the link watch (every 0.5 s)"; st; st; }
printf "R10 D10 L10 U10\n" > "$TC/g.txt"
draw_quit
draw_settle
DRAW_EXTRA_ARGS="${NEW[*]} $(at 5 5 "$TC/g.txt")"
draw_launch 15
wait_for 1.5 "launched"
assert_no_crash
st
[[ "$(dslk)" == "R10 D10 L10 U10" ]] && pass "opened: the string is the file's (DSLK [$(dslk)])" || fail "opened: DSLK [$(dslk)]"
grep -q "^LPPV LINK=$(native_path "$TC/g.txt")\$" "$D" && pass "LAYER PROPERTIES > SOURCE > FILE shows the file" || fail "the form: $(grep '^LPPV LINK' "$D")"
R0=$(renders)
printf "R20 D5\n" > "$TC/g.txt"; look
[[ "$(dslk)" == "R20 D5" ]] && pass "the file rewritten: read again ([$(dslk)])" || fail "after a rewrite: DSLK [$(dslk)]"
[[ "$(renders)" -gt "$R0" ]] && pass "... and drawn again (renders $R0 -> $(renders))" || fail "not drawn again: renders $R0 -> $(renders)"
rm -f "$TC/g.txt"; look
[[ "$(dslk)" == "R20 D5" ]] && pass "the file removed: the string kept" || fail "after rm: DSLK [$(dslk)]"
assert_no_crash
printf "' back\nU7\n" > "$TC/g.txt"; look
[[ "$(dslk)" == "U7" ]] && pass "the file written again: read ([$(dslk)])" || fail "after writing again: DSLK [$(dslk)]"
printf "U7\n" > "$TC/g.txt"; R1=$(renders); look
[[ "$(dslk)" == "U7" && "$(renders)" == "$R1" ]] && pass "rewritten with the same string: not drawn again" || fail "same string: DSLK [$(dslk)] renders $R1 -> $(renders)"
assert_no_crash

# -- the GUI: Layer > LINK DRAW STRING TO A FILE... on a layer kept in the document; undo / redo --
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
printf "L9\n" > "$TC/h.txt"
draw_quit; draw_settle
DRAW_EXTRA_ARGS="${NEW[*]} --draw-string R4 --draw-string-set X=5 --draw-string-set Y=5 --option LAST_DIR_OPEN=$TC"
draw_launch 15; wait_for 1.5 "launched"; assert_no_crash
st
[[ -z "$(dslk)" ]] && pass "a layer kept in the document: no link (no DSLK)" || fail "before linking: DSLK [$(dslk)]"
ds_cmd "link draw string to a file"; wait_for 1.0 "the open dialog"
type_text "h.txt"; wait_for 0.4 "typed"; key Return Return; wait_for 1.0 "linked"; st
F=$(grep -m1 '^FLASH ' "$D" | cut -d' ' -f2-)
[[ "$(dslk)" == "L9" ]] && pass "LINK DRAW STRING TO A FILE: the string is the file's (status: $F)" || fail "after linking: DSLK [$(dslk)], status [$F]"
key ctrl+z; wait_for 0.8 "undo"; st
[[ -z "$(dslk)" ]] && grep -q '^LPPV SRC=R4$' "$D" && pass "Ctrl+Z: no link, the string R4 again" || fail "after Ctrl+Z: DSLK [$(dslk)] $(grep '^LPPV SRC' "$D")"
key ctrl+y; wait_for 0.8 "redo"; st
[[ "$(dslk)" == "L9" ]] && pass "Ctrl+Y: linked again (L9)" || fail "after Ctrl+Y: DSLK [$(dslk)]"
assert_no_crash
rm -rf "$TC"
draw_quit
DRAW_EXTRA_ARGS=""
info "=== DRAW STRING linked to a file PASSED ==="
