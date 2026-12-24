#!/bin/bash
# =============================================================================
# vector-text.sh - QA test: TEXT TO OUTLINES (TOOLS/VECTOR-TEXT, native/font_outline.h)
#   1. a pixel font as TrueType: the same pixels as the text, a group a line, a path a glyph;
#      undo brings the text back, redo; on a vector layer the command is refused
#   2. background, underline, made bold and italic: the same pixels (built-in and bitmap fonts)
#   3. outline and shadow: a path each; a see-through glyph is a hole
#   4. a curved font; a color bitmap font: a path a color, the same pixels
# The fonts come from text styles in a scratch data folder.
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE VECTOR_ANTIALIAS=FALSE PALETTE_DEFAULT_BG_TRANSPARENT=FALSE DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
vn_helpers
info "=== vector layers: text to outlines ==="
OLD_XDG="${XDG_DATA_HOME-__unset__}"
mkdir -p "$VX/data/DRAW"; export XDG_DATA_HOME="$VX/data" DRAW_DATA_DIR="$VX/data/DRAW"
st() { local n=$1 f=$2 s=$3 x; shift 3; { echo "NAME=$n"; echo "FONT=$f"; echo "SIZE=$s"; for x in "$@"; do echo "$x"; done; echo; } >> "$VX/data/DRAW/DRAW_TEXT_STYLES.dstyle"; }
st A "Tiny5" 16 FG_COLOR=255,0,0,255
st B "QB64 8x16" 16 FG_COLOR=255,255,0,255 BG_COLOR=0,0,255,255 UNDERLINE=-1 STRIKE=-1 BOLD=-1 ITALIC=-1
st C "IDC Topaz2.0.8X8" 8 FG_COLOR=0,255,0,255 BG_COLOR=255,0,0,255 ITALIC=-1 OUTLINE=-1 OUTLINE_COLOR=255,255,255,255 OUTLINE_SIZE=1 SHADOW=-1 SHADOW_COLOR=0,0,255,255 SHADOW_X=3 SHADOW_Y=3
st D "Tiny5" 16 FG_COLOR=0,0,0,0 BG_COLOR=0,255,255,255 OUTLINE=-1 OUTLINE_COLOR=255,0,255,255 OUTLINE_SIZE=1
st E "Hyperspace Bold" 40 FG_COLOR=255,128,0,255 AA=-1 OUTLINE=-1 OUTLINE_COLOR=0,0,255,128 OUTLINE_SIZE=2
st F "DP CHISELSCRIPT 86" 86 FG_COLOR=255,128,0,255
said() { local f; f="$(grep -m1 '^FLASH ' "$VX_DUMP" | cut -d' ' -f2-)"; [[ "$f" == *"$1"* ]] && pass "said: $f" || fail "said '$f', wanted '$1'"; }
kinds() { grep '^VECO ' "$VX_DUMP" | awk '{printf "%s%s", (n++ ? " " : ""), $4}'; }
fills() { grep '^VECO ' "$VX_DUMP" | awk '$4 != "group" {print $11}' | sort -u | tr '\n' ' '; }
style() { # N: the Nth text style
    local l bx by i
    for i in 1 2 3; do # (a first key right after a cold start can be lost)
        key t; wait_for 0.6 "Text tool"; vx_settle; [[ "$(grep -m1 '^VIEW ' "$VX_DUMP" | awk '{print $5}')" == 35 ]] && break
    done
    l="$(grep -m1 '^TEXTBAR ' "$VX_DUMP")"; bx=$(awk '{print $14}' <<< "$l"); by=$(awk '{print $15}' <<< "$l")
    click $(( bx + 8 )) $(( by + 5 )); wait_for 0.6 "style list"; vx_settle; screenshot "vector-text-list"
    click $(( bx + 20 )) $(( by + 12 + 1 + 12 * ($1 + 1) + 6 )); wait_for 0.6 "style $1"
}
shot() { local x1 y1; at 4 4; x1=$AX; y1=$AY; at 200 120; hover $(( AX + 60 )) $(( AY + 30 )); wait_for 0.3 "still"; snap_region $x1 $y1 $(( AX - x1 )) $(( AY - y1 )) "$1"; SHOT="$SNAP_RESULT"; }
text() { # STYLE TEXT NAME: typed at 20,20, then its picture -> T0
    vx_relaunch --new vga; style $1; at 20 20; click $AX $AY; wait_for 0.6 "text layer"; type_text "$2"; wait_for 0.6 "typed"
    key Escape; wait_for 0.5 "committed"; key v; wait_for 0.4 "Move"; vx_settle; shot "$3-text"; T0="$SHOT"; }
outlines() { vx_cmd "Text to Outlines"; vx_settle; shot "$1-paths"; T1="$SHOT"; screenshot "vector-text-$1"; }

info "--- 1. a pixel font ---"
text 1 "Hi, you" t1; outlines t1
said "TEXT TO OUTLINES: 6 PATHS"; w "$(kinds)" "group path path path path path path" "a group, a path a glyph (none for the blank)"; w "$(fills)" "FFFF0000 " "the text's colour"
assert_regions_same "$T0" "$T1" "the same pixels"
vx_cmd "Text to Outlines"; vx_settle; said "PICK A TEXT LAYER"
undo; w "$(vx_objs)" 0 "undone: no vector layer"; shot t1-undo; assert_regions_same "$T0" "$SHOT" "undone: the text"
screenshot "vector-text-undone"
k ctrl+y; click 40 26; wait_for 0.6 "the top layer"; vx_settle; w "$(vx_objs)" 7 "redone"; shot t1-redo; assert_regions_same "$T0" "$SHOT" "redone: the same pixels"

info "--- 2. made bold, made italic, lines, a background ---"
text 2 "QB64" t2; outlines t2
w "$(kinds)" "group path path path path path path path" "the background, four glyphs, two bars"; w "$(fills)" "FF0000FF FFFFFF00 " "two colours"
assert_regions_same "$T0" "$T1" "the same pixels"

info "--- 3. outline, shadow, holes ---"
text 3 "Ab" t3; outlines t3
w "$(kinds)" "group path path path path path path path" "the background; a shadow, an outline and a glyph, twice"; w "$(fills)" "FF0000FF FF00FF00 FFFF0000 FFFFFFFF " "their colours"
assert_regions_same "$T0" "$T1" "the same pixels"
text 4 "HO" t4; outlines t4
w "$(kinds)" "group path path path" "the background with holes, two outlines"; w "$(fills)" "FF00FFFF FFFF00FF " "no glyphs"

info "--- 4. curves, a color font ---"
text 5 "Sg" t5; outlines t5
w "$(kinds)" "group path path path path" "an outline under each glyph"; info "$(grep '^VECO ' "$VX_DUMP" | cut -d' ' -f4-13 | tr '\n' '|')"
text 6 "A" t6; outlines t6
N=$(kinds | tr ' ' '\n' | grep -c path); (( N > 2 )) && pass "a path a color: $N" || fail "color font: $(kinds)"
assert_regions_same "$T0" "$T1" "the same pixels"
assert_no_crash
[[ "$OLD_XDG" == __unset__ ]] && unset XDG_DATA_HOME || export XDG_DATA_HOME="$OLD_XDG"; unset DRAW_DATA_DIR
vx_done
