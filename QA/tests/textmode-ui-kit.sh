#!/bin/bash
# =============================================================================
# textmode-ui-kit.sh — QA test: the text UI kit (PLANS/QB-HERITAGE.md stage 4).
#   1. a .bin page opens; a second TEXTMODE layer over it; a marked block there
#      becomes a window (FRAME: DOUBLE)
#   2. Alt+W: its drop shadow is shadow cells (dark grey on black, no character)
#   3. Ctrl+S writes the stack: under the shadow the page's own characters, dimmed;
#      beside it untouched
#   4. Alt+D dims a block: its characters kept; Ctrl+Z takes it back
#   5. the UI KIT block set: seeded, a window stamped off it keeps its shadow's
#      characters from the page
# Dump: TMCR row |cells (the current layer: code, FG, BG in hex, ".... " never written).
# QA-TIMEOUT: 200
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE TEXTMODE_PANEL=TRUE TEXTMODE_PANEL_TAB=BLOCK ANTIALIAS=FALSE
# =============================================================================
# QA-LAUNCH: self
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== the text UI kit ==="

UK="/tmp/draw-qa-uikit-$$"; mkdir -p "$UK/data/DRAW"
export XDG_DATA_HOME="$UK/data" DRAW_DATA_DIR="$UK/data/DRAW"
python3 - "$UK/page.bin" <<'PY'
import struct, sys
body = b"".join(bytes([65 + (c + r) % 26, 0x17]) for r in range(25) for c in range(80))
sauce = b"SAUCE00" + b" " * 75 + b"20261221" + struct.pack("<I", len(body)) + bytes([5, 40]) + bytes(8) + bytes([0, 0]) + bytes(22)
open(sys.argv[1], "wb").write(body + b"\x1a" + sauce[:128])
PY
draw_quit; draw_settle
export DRAW_EXTRA_ARGS="$UK/page.bin"
draw_launch 15; wait_for 1.5 "a page opened"

source "$DRAW_ROOT/QA/textmode-panel-lib.sh"
cell_px() { # COL ROW -> CX CY the middle of that 8 x 16 cell on screen
    read -r _ CV_W CV_H _ <<< "$(grep -m1 '^CANVAS ' "$DK_DUMP")"; read -r _ CR_X CR_Y CR_W CR_H <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"
    CX=$(( CR_X + ($1 * 8 + 4) * CR_W / CV_W )); CY=$(( CR_Y + ($2 * 16 + 8) * CR_H / CV_H ))
}
mark() { local x y; cell_px "$1" "$2"; x=$CX; y=$CY; cell_px "$3" "$4"; drag "$x" "$y" "$CX" "$CY"; wait_for 0.4 "a block marked"; dk_settle; }
cells() { local l; dk_settle; l=$(grep -m1 "^TMCR $1 " "$DK_DUMP"); l=${l#*|}; echo "${l:$(( $2 * 4 )):$(( $3 * 4 ))}"; }
saved() { python3 -c "
b=open('$(dk_native "$UK")/page.bin','rb').read(); c,r,n=$2,$1,$3
print(' '.join('%02X%02X'%(b[(r*80+c+i)*2],b[(r*80+c+i)*2+1]) for i in range(n)))"; }

dk_begin
key t; wait_for 0.5 "text tool"; dk_park; dk_settle
read -r _ CR_X CR_Y CR_W CR_H <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"
cell_px 14 2; click "$CX" "$CY"; wait_for 0.6 "the page is edited"; dk_park; dk_settle
[[ "$(cells 0 0 2)" == 41714271 || "$(cells 0 0 2)" == 41714271 ]] && pass "the .bin page is the layer edited" || fail "row 0: $(cells 0 0 2)"
txp_click NEWLAYER
[[ "$(cells 0 0 2)" == "........" ]] && pass "a new layer over it, empty" || fail "row 0 of the new layer: $(cells 0 0 2)"

# --- 1. a window ------------------------------------------------------------------------
mark 14 3 23 6 # (columns under 9 lie under the LAYERS panel)
txp_click FRAME2; txp_click FRAMEIT
[[ "$(cells 3 14 10)" == C9??CD??CD??CD??CD??CD??CD??CD??CD??BB?? && "$(cells 6 23 1)" == BC?? ]] && pass "FRAME: DOUBLE round the marked block" || fail "frame rows: $(cells 3 14 10) / $(cells 6 14 10)"
[[ "$(cells 4 15 1)" == "...." ]] && pass "no BG picked: its inside is see-through" || fail "inside: $(cells 4 15 1)"

# --- 2. its shadow -----------------------------------------------------------------------
key alt+w; wait_for 0.4 "shadow"
[[ "$(cells 3 24 2)" == "........" && "$(cells 4 24 3)" == "20802080...." && "$(cells 7 14 3)" == "........2080" && "$(cells 7 25 2)" == "2080...." ]] && pass "Alt+W: a shadow 2 cells right and a row below" || fail "shadow: $(cells 3 24 2) / $(cells 4 24 3) / $(cells 7 14 3) / $(cells 7 25 2)"

# --- 3. what is seen is what is saved -----------------------------------------------------
key ctrl+s; wait_for 1.0 "saved"
S4=$(saved 4 24 3); S7=$(saved 7 15 2)
[[ "$S4" == "4308 4408 4517" ]] && pass "saved: the page's letters dimmed under the shadow, the next cell its own ($S4)" || fail "row 4 from column 24: $S4 (want 4308 4408 4517)"
[[ "$S7" == "5717 5808" ]] && pass "the row below starts two cells in ($S7)" || fail "row 7 from column 15: $S7"
[[ "$(saved 3 14 1)" == C9* ]] && pass "the frame is saved" || fail "row 3 column 14: $(saved 3 14 1)"

# --- 4. dim -------------------------------------------------------------------------------
W0=$(cells 3 14 4)
key Escape; wait_for 0.4 "the block let go" # (a drag that starts in it would move it)
mark 14 3 17 3
key alt+d; wait_for 0.4 "dim"
[[ "$(cells 3 14 4)" == C980CD80CD80CD80 ]] && pass "Alt+D: the block's characters in the shadow colours" || fail "dimmed: $(cells 3 14 4)"
key ctrl+z; wait_for 0.4 "undo"
[[ "$(cells 3 14 4)" == "$W0" ]] && pass "Ctrl+Z takes it back" || fail "after undo: $(cells 3 14 4) (want $W0)"
key Escape; wait_for 0.4 "nothing marked"

# --- 5. the UI KIT blocks -------------------------------------------------------------------
if ! grep -q '^TMG ' "$DK_DUMP"; then cell_px 14 2; click "$CX" "$CY"; wait_for 0.5 "edited again"; dk_settle; fi
for n in 0 1 2; do
    BK_SET=$(grep -m1 '^TMBK ' "$DK_DUMP" | sed 's/.*|//'); [[ "$BK_SET" == "UI KIT" ]] && break
    txp_pick BSET $n; BK_SET=$(grep -m1 '^TMBK ' "$DK_DUMP" | sed 's/.*|//')
done
[[ "$BK_SET" == "UI KIT" ]] && pass "the UI KIT set" || fail "no UI KIT set (at '$BK_SET')"
screenshot "textmode-ui-kit-bins"
txp_click BIN2
cell_px 50 15; hover "$CX" "$CY"; wait_for 0.3 "over the page"; click "$CX" "$CY"; wait_for 0.4 "stamped"; key Return; wait_for 0.4 "done"; dk_settle
screenshot "textmode-ui-kit-stamped"
key ctrl+s; wait_for 1.0 "saved"
R=$(python3 - "$UK/page.bin" <<'PY'
import sys
b = open(sys.argv[1], "rb").read()
at = [i // 2 for i in range(0, 4000, 2) if b[i] == 201 and i // 2 // 80 > 7]
if len(at) != 1: sys.exit(print("windows:", len(at)))
r, c = divmod(at[0], 80)
sh = [(r + 1, c + 28), (r + 7, c + 29), (r + 8, c + 2), (r + 8, c + 29)]
bad = [(y, x) for y, x in sh if b[(y * 80 + x) * 2] != 65 + (x + y) % 26 or b[(y * 80 + x) * 2 + 1] != 8]
empty = [(y, x) for y, x in [(r, c + 28), (r + 8, c)] if b[(y * 80 + x) * 2] != 65 + (x + y) % 26 or b[(y * 80 + x) * 2 + 1] != 0x17]
if empty: sys.exit(print("the block's empty corners erased the page", empty))
print("ok" if not bad and b[(r * 80 + c) * 2 + 1] == 0x1F else f"bad {bad}")
PY
)
[[ "$R" == ok ]] && pass "a window stamped off the kit: white on blue, the page dimmed under its shadow" || fail "stamped window: $R"
assert_no_crash
draw_quit
rm -rf "$UK"
