#!/bin/bash
# =============================================================================
# modem-edit-export.sh - QA test: the modem preview (TOOLS/MODEM): STOP HERE AND EDIT selects what
#   was just drawn (RIP) or puts the text cursor there (text art); EXPORT writes a GIF / PNG frames
#   that last as long as the loading; M goes from a document's frames to the modem and back;
#   teletext, PETSCII, UTF-8 and sixel documents are sent too, a vector picture is not
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt VIEWPORT_ZOOM=1 MODEM_BAUD=300 MODEM_COMPRESSION=FALSE MODEM_LOOP=FALSE MODEM_CODE=FALSE
# QA-LAUNCH: self
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
source "$DRAW_ROOT/QA/modem-lib.sh"
info "=== Modem preview: edit, export, every kind ==="
python3 - "$VX" <<'PY'
import sys
d = sys.argv[1]
open(d + '/a.rip', 'wb').write(b'!|*|1K|S0104|B0000HRAH\r\n!|c0F|L00000A0A|c0E|L0A0A1E0A\r\n!|S010C|B2020505A\r\n!|#|#|#\r\n')
open(d + '/a.ans', 'wb').write(b''.join(b'\x1b[0;3%d;44mROW %02d HERE\r\n' % (1 + r % 7, r + 1) for r in range(8)))
open(d + '/u.utf8ans', 'w', encoding='utf-8', newline='\n').write('\x1b[38;2;250;128;3m\u2580\u2588\u2591\x1b[0m\nTWO\n')
open(d + '/v.svg', 'w').write('<svg xmlns="http://www.w3.org/2000/svg" width="200" height="100"><rect x="10" y="10" width="80" height="40" fill="#ff0000"/></svg>')
open(d + '/p.seq', 'wb').write(b'\x93\x05HELLO\r\x1cRED\r')
open(d + '/t.tti', 'wb').write(b'DE,Test\r\nPN,10000\r\nSC,0000\r\nPS,8000\r\nOL,1,\x1bAHELLO\r\nOL,3,\x1bBGREEN\r\n')
PY
go() { [[ -n "${1:-}" ]] || return; DRAW_EXTRA_ARGS="$*"; draw_launch 15; DRAW_EXTRA_ARGS=""; wait_for 1.5 "launched"; assert_no_crash; park_mouse; key Escape; wait_for 0.4 "not typing"; }
opens() { key KP_Decimal; wait_for 0.8 "Num ."; [[ -n "$(md_l MODEM)" ]] && is "$(md_n 17)" "$1" "$2" || { fail "$2: it did not open"; screenshot "modem-shut"; }; }

info "--- RIP: stop here and edit ---"
go --rip "$VX/a.rip"; opens 5 "RIPscrip"
key Home; for i in 1 2 3 4; do key Right; done; md_settle; is "$(md_n 4)" 4 "four commands"; screenshot "modem-edit-before"
md_press EDIT; dk_park; dk_settle; is "$(md_l MODEM)" "" "it closes"
grep -q '^RIPE ' "$DK_DUMP" && pass "RIP SELECT is on" || fail "no RIP SELECT"
is "$(grep '^RIPEB ' "$DK_DUMP" | awk '$8 == 1' | cut -d' ' -f2)" 0 "the bar, drawn by command 4, is selected"; screenshot "modem-edit-rip"

info "--- export ---"
opens 5 "open again"
exp() { md_press EXPORT; screenshot "modem-export-list"; md_press "LIST$1"; wait_for 1.0 "the save window"; type_text "$2"; wait_for 0.4 "typed"; key Return Return; for _ in $(seq 1 60); do [[ "$(md_l MODEMS)" == *WROTE\ $(basename "$2")* ]] && break; sleep 0.2; done; }
exp 1 "$VX/out.gif"; screenshot "modem-exported"; S="$(md_l MODEMS)"; is "$S" "*WROTE out.gif*" "says so"
B=$(md_n 3); if [[ -s "$VX/out.gif" ]]; then
    is "$(magick identify -format '%w %h %[fx:t]\n' "$VX/out.gif" | head -1)" "640 350 0" "a 640 x 350 GIF"
    T=$(magick identify -format '%T\n' "$VX/out.gif" | awk '{s += $1} END {print s}'); W=$(( B * 100 / 30 + 200 )); (( T > W - 12 && T < W + 12 )) && pass "it lasts $T hundredths: $B bytes at 30 a second + 2 s" || fail "it lasts $T, wanted about $W"
    is "$(magick "$VX/out.gif" -coalesce -delete 0--2 -format '%[hex:p{60,6}]' info: | cut -c1-6)" AA0000 "its last frame has the bar"
    is "$(magick "$VX/out.gif" -coalesce -delete 1--1 -format '%[hex:p{60,6}]' info: | cut -c1-6)" 000000 "its first does not"
else fail "no GIF"; fi
exp 2 "$VX/fr.png"; N=$(find "$VX" -name 'fr_*.png' | wc -l); W=$(( (B * 15 + 29) / 30 + 1 )); is "$N" "$W" "a PNG a frame"
L="$(find "$VX" -name 'fr_*.png' | sort | tail -1)"; [[ -n "$L" ]] && is "$(magick "$L" -format '%w %h %[hex:p{60,6}]' info: | cut -c1-14)" "640 350 AA0000" "the last one is the picture"
key Escape; md_settle; is "$(md_l MODEM)" "" "ESC closes it"; assert_no_crash; draw_quit; draw_settle

info "--- ANSI: the cursor ---"
go "$VX/a.ans"; opens 1 "ANSI"; key Home; for i in 1 2 3 4 5; do key Right; done; md_settle; md_press EDIT; dk_park; dk_settle
is "$(md_l MODEM)" "" "it closes"; is "$(grep -m1 '^TMC ' "$DK_DUMP" | cut -d' ' -f3)" 5 "five rows are in: the text cursor is in the sixth"; screenshot "modem-edit-ansi"
assert_no_crash; draw_quit; draw_settle

info "--- frames and the modem ---"
python3 -c "import struct;print(struct.pack('<10h',1,160,350,0,0,4,2,4,0,0).hex())" > "$VX/blob"
magick -size 640x350 xc:navy -fill red -draw 'rectangle 20,4 25,9' "PNG32:$VX/plain.png"; python3 "$DRAW_ROOT/QA/fixtures/png-chunk.py" put "$VX/plain.png" "$VX/sheet.png" drAn "$(cat "$VX/blob")"
go "$VX/sheet.png" --rip "$VX/a.rip"; key KP_Decimal; wait_for 0.8 "Num ."; [[ -n "$(md_l ANIMFS)" && -z "$(md_l MODEM)" ]] && pass "frames: Num . plays the frames" || fail "ANIMFS '$(md_l ANIMFS)' MODEM '$(md_l MODEM)'"
key m; wait_for 0.8 "M"; is "$(md_n 17)" 5 "M: the modem"; [[ -n "$(md_box FRAMES)" ]] && pass "a FRAMES button" || fail "no FRAMES button"; screenshot "modem-frames"
md_press FRAMES; wait_for 0.6 "FRAMES"; [[ -n "$(md_l ANIMFS)" && -z "$(md_l MODEM)" ]] && pass "FRAMES: back to them" || fail "ANIMFS '$(md_l ANIMFS)' MODEM '$(md_l MODEM)'"
key Escape; md_settle; is "$(md_l ANIMFS)$(md_l MODEM)" "" "ESC closes"; assert_no_crash; draw_quit; draw_settle

info "--- the other kinds ---"
each() { local k="$1" n="$2"; shift 2; go "$@"; opens "$k" "$n"; key End; md_settle; is "$(md_n 2)" "$(md_n 3)" "$n: all of it"; (( $(md_n 3) > 8 )) && pass "$n: $(md_n 3) bytes" || fail "$n: $(md_n 3) bytes"; screenshot "modem-kind-$k-$n"; key Escape; md_settle; assert_no_crash; draw_quit; draw_settle; }
each 4 TELETEXT --teletext "$VX/t.tti"
each 3 PETSCII "$VX/p.seq"
each 2 UTF-8 "$VX/u.utf8ans"
menu_on() { local x w; read -r _ _ x w <<< "$(grep -m1 '^MROOT view ' "$MD_DUMP")"; [[ -n "$w" ]] || { echo "no VIEW menu"; return; }; click $(( x + w / 2 )) 6 >&2; wait_for 0.6 "VIEW menu" >&2; screenshot "modem-menu" >&2; key Escape >&2; wait_for 0.4 "shut" >&2; grep -m1 '^ANIMMENUX' "$MD_DUMP" | grep -o ' 4010:[^ ]*'; }
vx_run six "$VX/v.svg" --export "$VX/v.six"
each 7 SIXEL "$VX/v.six"
go "$VX/v.six"; opens 7 "a sixel picture"; key Home; md_settle; is "$(md_px 20 20)" 000000 "nothing there at first"; key End; md_settle; is "$(md_px 20 20)" FF0000 "its red box at the end"; key Escape; wait_for 0.4 "shut"
is "$(menu_on)" " 4010:0:-1" "a sixel picture: the menu row is on"; draw_quit; draw_settle
go "$VX/v.svg"; key KP_Decimal; wait_for 0.8 "Num ."; is "$(md_l MODEM)" "" "a vector picture: the modem stays shut"
is "$(menu_on)" " 4010:0:0" "its menu row is grey"
vx_cmd "modem preview"; is "$(md_l MODEM)" "" "from the palette too"; draw_quit; draw_settle
go "$VX/a.rip"; [[ -n "$(md_l RIPL)" ]] && pass "an opened .rip is a RIP layer" || fail "no RIPL line"; opens 5 "an opened .rip"; key Escape; wait_for 0.4 "shut"; draw_quit; draw_settle
vx_done
