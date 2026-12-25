#!/bin/bash
# =============================================================================
# textmode-ansi-color.sh - QA test: ANSI layers with any color (TM_color%, TM_sgr_color$;
# Rick 2026-12-25: "if the user picks from the color picker at bottom, automatically goes to
# 256 or 24bit mode").
#   1. a color of the palette strip that is not one of the 16: typed as it is, not the nearest
#   2. an .ans with 38;5 / 48;2 colors: out again with the same ones; the same picture
#   3. saved as .draw and opened: the same; a file of only the 16 stays plain (no 38;)
#   4. .bin / .xb hold 16: written, the nearest, said on the console / in the log
# Dump: TMPAL n colors; TMK fg bg (the layer's color numbers).
# QA-TIMEOUT: 200
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE TEXTMODE_PANEL=TRUE ANTIALIAS=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/textmode-panel-lib.sh"
info "=== ANSI layers with any color ==="
tm_layer || exit 0
tmk() { dk_settle; grep -m1 '^TMK ' "$DK_DUMP" | cut -d' ' -f$1; }
pal() { grep -m1 '^TMPAL ' "$DK_DUMP"; }
[[ "$(tmk 2) $(tmk 3)" == "4 1" && "$(pal | cut -d' ' -f2)" == 16 ]] && pass "16 colors at first" || fail "at first: TMK $(tmk 2) $(tmk 3), $(pal | cut -c1-12)"
click 346 497; wait_for 0.5 "an orange of the palette strip"; dk_park
F="$(tmk 2)"; (( F >= 16 )) && pass "FG is a color of its own, number $F: $(pal | cut -d' ' -f$(( F + 3 )))" || fail "FG is one of the 16: $F"
screenshot "ansi-color-picked"
click $(( CR_X + 2 )) $(( CR_Y + 2 )); wait_for 0.4 "the first cell"; type_text "HI"; wait_for 0.5 "typed"; dk_settle; screenshot "ansi-color-typed"
txp_click PAL2; [[ "$(tmk 2)" == 2 ]] && pass "back to one of the 16: green" || fail "FG $(tmk 2)"

TC="$(mktemp -d /tmp/draw-qa-tmcol-XXXXXX)"; mkdir -p "$TC/home"
python3 - "$TC" <<'P'
import sys
d = sys.argv[1]
e = b"\x1b["
open(d + "/t.ans", "wb").write(e + b"0;38;5;208;44mAB" + e + b"0;33;48;2;1;60;3mCD" + e + b"0;1;35;48;5;22mEF" + e + b"0m\r\n" + e + b"0;32mGH\r\n")
open(d + "/p.ans", "wb").write(e + b"0;1;31;44mPLAIN\r\n")
P
run() { ( cd "$DRAW_ROOT" && HOME="$TC/home" XDG_CONFIG_HOME="$TC/home/.config" APPDATA="$TC/home/.config" XDG_DATA_HOME="$TC/home/.local/share" DRAW_DATA_DIR="$TC/home/.local/share/DRAW" \
        XDG_CACHE_HOME="$TC/home/.cache" LOCALAPPDATA="$TC/home/.cache" timeout --foreground -k 5 120 "$DRAW_BIN" "$@" </dev/null >"$TC/out.txt" 2>&1 ); RC=$?; }
has() { LC_ALL=C grep -aqF -- "$2" "$1"; }
run "$TC/t.ans" --export "$TC/a.ans" --export "$TC/a.png" --export "$TC/a.draw" --export "$TC/a.bin" --export "$TC/a.xb"
(( RC == 0 )) && has "$TC/a.ans" "38;5;208" && has "$TC/a.ans" "48;2;1;60;3" && has "$TC/a.ans" "48;5;22" && has "$TC/a.ans" "[0;32;40m" \
    && pass "the .ans has its 256 and 24-bit colors, the 16 as they always were" || fail "exit $RC: $(tr '\033' '^' < "$TC/a.ans" | head -c 200)"
at() { magick "$1" -format "%[pixel:p{$2,$3}]" info: 2>/dev/null | tr -d ' ' | sed 's/^srgba*(\([0-9]*,[0-9]*,[0-9]*\).*/\1/'; }
[[ "$(at "$TC/a.png" 16 0)" == "1,60,3" && "$(at "$TC/a.png" 32 0)" == "0,95,0" ]] && pass "the picture shows them" || fail "BG of C $(at "$TC/a.png" 16 0), of E $(at "$TC/a.png" 32 0)"
[[ -s "$TC/a.bin" && -s "$TC/a.xb" ]] && pass ".bin and .xb written (the nearest of the 16)" || fail "no .bin / .xb: $(tail -3 "$TC/out.txt")"
if [[ -s "$TC/a.draw" ]]; then
    run "$TC/a.draw" --export "$TC/b.ans" --export "$TC/b.png"
    cmp -s "$TC/a.ans" "$TC/b.ans" && [[ "$(magick compare -metric AE "$TC/a.png" "$TC/b.png" null: 2>&1 | cut -d' ' -f1)" == 0 ]] && pass "saved as .draw and opened: the same" || fail "from the .draw: $(tr '\033' '^' < "$TC/b.ans" | head -c 200)"
else fail "no a.draw: $(tail -3 "$TC/out.txt")"; fi
run "$TC/p.ans" --export "$TC/q.ans"
[[ -s "$TC/q.ans" ]] && ! has "$TC/q.ans" "38;" && ! has "$TC/q.ans" "48;" && pass "a file of the 16 stays plain" || fail "p.ans: $(tr '\033' '^' < "$TC/q.ans" | head -c 100)"
assert_no_crash
rm -rf "$TC"
