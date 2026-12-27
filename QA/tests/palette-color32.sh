#!/bin/bash
# =============================================================================
# palette-color32.sh - QA test: the $COLOR:32 palette (QB64-PE's color names, Rick
# 2026-12-26; DEV/palettes/color32.py). The file has 256 colors, each named with a name
# that can stand in a program; DRAW takes it from its list and keeps its colors,
# their order and names (read from what EXPORT PALETTE writes).
# QA-TIMEOUT: 120
# QA-OPTIONS: WORKSPACE=default SWATCHES_VISIBLE=1 SWATCHES_SET= SWATCHES_VIEW=1 SWATCHES_SCALE=0 DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/menu-lib.sh"
info "=== the \$COLOR:32 palette ==="
C3_F="$DRAW_ROOT/ASSETS/PALETTES/\$COLOR-32 (256).GPL"; C3_D="/tmp/draw-qa-c32-$$"; mkdir -p "$C3_D"
R=$(python3 - "$C3_F" <<'PY'
import re, sys
rows = [l.rstrip("\n") for l in open(sys.argv[1]) if re.match(r"\s*\d", l)]
names = [r.split("\t")[1] for r in rows]
rgb = {r.split("\t")[1]: tuple(map(int, r.split("\t")[0].split())) for r in rows}
bad = [n for n in names if not re.fullmatch(r"[A-Za-z][A-Za-z0-9]*", n)]
print(len(rows), len(set(names)), len(bad), rgb.get("CornflowerBlue"), rgb.get("Red"), names[0], names[-1])
PY
)
[[ "$R" == "256 256 0 (100, 149, 237) (255, 0, 0) Black "* ]] && pass "the file: 256 colors, 256 names a program can use" || fail "the file: $R"

# --- the list: "$" goes to its row, Enter takes it ---
dk_begin
pm() { PL_X=""; read -r _ PL_X PL_Y PL_W PL_H PL_TOP PL_LIT PL_N PL_FIT PL_CUR <<< "$(grep -m1 '^PALMENU ' "$DK_DUMP")"; }
click $PAL_NAME_X $PAL_NAME_Y; wait_for 0.6 "the palette list"; dk_settle; pm; C3_W=$PL_CUR
key dollar; dk_settle; pm; C3_L=$PL_LIT; screenshot "palette-color32-list"
[[ -n "$C3_L" && "$C3_L" != "$C3_W" ]] && pass "\$ in the list: its row ($C3_L)" || fail "\$ in the list: row $C3_L (in use $C3_W)"
key Return; wait_for 0.6 "taken"; dk_settle; screenshot "palette-color32"

# --- DRAW has its colors and names: written out again they are the file's ---
mn_open palette; mn_click 0 1511; wait_for 1.0 "the save window"; key ctrl+a; type_text "$C3_D/out.gpl"; key Return Return; wait_for 1.0 "written"
R=$(python3 - "$C3_F" "$C3_D/out.gpl" <<'PY'
import re, sys
def rows(p): return [tuple(l.split()) for l in open(p) if re.match(r"\s*\d", l)]
a, b = rows(sys.argv[1]), rows(sys.argv[2])
nm = [l.strip() for l in open(sys.argv[2]) if l.startswith("Name:")]
print("OK" if a == b and nm == ["Name: $COLOR:32"] else "%d / %d rows, %s, first other: %s" % (len(a), len(b), nm, [x for x in zip(a, b) if x[0] != x[1]][:1]))
PY
)
[[ "$R" == OK ]] && pass "DRAW keeps the 256 colors, their order and names; it is called \$COLOR:32" || fail "written out again: $R"

# --- the Swatches panel's list says the names (Rick 2026-12-26: "or they aren't displayable in the swatches list mode") ---
source "$DRAW_ROOT/QA/swatches-lib.sh"
sw_name() { sw_cell "$1"; hover $(( C_X + C_W / 2 )) $(( C_Y + C_H / 2 )); dk_settle; C3_N=$(sed -n 's/^SWATH //p' "$DK_DUMP"); }
sw_name 1; sw_expect "entry 1 is called" "$C3_N" "1 Black"
sw_name 8; C3_8=$(sed -n '/^ *[0-9]/p' "$C3_F" | sed -n 8p | cut -f2); sw_expect "entry 8 is called" "$C3_N" "8 $C3_8"
screenshot "palette-color32-names"
# a .draw keeps the colors: opened again they have their names
key ctrl+shift+s; wait_for 1.2 "Save As"; key ctrl+a; type_text "$C3_D/names.draw"; wait_for 0.3 "typed"; key Return Return; wait_for 1.2 "saved"; [[ -s "$C3_D/names.draw" ]] || fail "no names.draw"
DRAW_EXTRA_ARGS="$C3_D/names.draw"; sw_quit_wait; draw_launch 15; DRAW_EXTRA_ARGS=""; wait_for 1.0 "opened again"
sw_name 8; sw_expect "opened again, entry 8 is called" "$C3_N" "8 $C3_8"
assert_no_crash
rm -rf -- "${C3_D:?}"
