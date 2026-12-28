#!/bin/bash
# =============================================================================
# retro-systems.sh - QA test: the formats of native/retro_sys.h / retro_micros.h / retro_tiles.h from the command
#   line: a file of each kind of machine at its size, opened as its machine's picture, exported again: the same
#   picture; what belongs beside a file (.pal, .nam) is written, read, and never lands on somebody else's; disks.
#   Every format's own test is DEV/retro/unit.cpp
# QA-LAUNCH: self
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
info "=== Old machines ==="
is() { [[ "$1" == $2 ]] && pass "$3: ${1:-none}" || fail "$3: '$1', wanted '$2'"; }
convert -size 320x200 gradient:navy-orange +antialias -fill '#EDF171' -draw 'rectangle 40,40 120,120' -fill '#2E2C9B' -draw 'circle 220,100 220,40' "$VX/in.png"
# each in a name of its own: a .pal of another one would be in the way
rt() { # EXT SIZE CANVAS [FORMAT]: out, in, out, in: the same picture
    local f=(--export-set "FORMAT=${4:-}"); [[ -n "${4:-}" ]] || f=(--export-set SIZE=CROP)
    vx_run "o$1" "${f[@]}" "$VX/in.png" --export "$VX/$1.$1"; is "$(vx_rc "o$1") $(qa_fsize "$VX/$1.$1")" "0 $2" ".$1 written ${4:-}"
    vx_run "i$1" "$VX/$1.$1" --export "$VX/a-$1.png"; is "$(identify -format '%wx%h' "$VX/a-$1.png" 2>/dev/null)" "$3" ".$1 opens"
    vx_run "p$1" "${f[@]}" "$VX/a-$1.png" --export "$VX/$1-2.$1"; vx_run "q$1" "$VX/$1-2.$1" --export "$VX/b-$1.png"
    is "$(compare -metric AE "$VX/a-$1.png" "$VX/b-$1.png" null: 2>&1 | cut -d' ' -f1)" 0 ".$1: the same picture again"
}
rt pi1 32034 320x200; rt scr 6912 256x192; rt ss4 24617 256x192; rt bb1 20480 320x256; rt hir 8000 240x200; rt vdt '*' 320x250
rt bmx 77344 320x240 X16-BMX; rt prg 38564 320x240 X16-PRG; rt mag '*' 640x400 PC98-MAG; rt tic '*' 240x136; rt nes 32784 256x240; rt chr '*' 256x240
[[ -s "$VX/chr.nam" && -s "$VX/chr.pal" ]] && pass "a .chr has its .nam and .pal beside it" || fail "nothing beside chr.chr"
vx_run k "$VX/nes.nes" --export "$VX/k.draw"; grep -aq 'SYSTEM=NES' "$VX/k.draw" && pass "its document is a NES one" || fail "no system in the document"
# the X16's program and the .bmx it shows
vx_run x --export-set FORMAT=X16-PRG256 "$VX/in.png" --export "$VX/my_pic.prg"; is "$(vx_rc x) $(qa_fsize "$VX/my_pic.prg") $(qa_fsize "$VX/my_pic.bmx")" "0 591 77344" "an X16 program with its .bmx beside it"
grep -aq 'MY_PIC.BMX' "$VX/my_pic.prg" && pass "it asks for the .bmx by its name" || fail "no name in my_pic.prg"
vx_run y "$VX/my_pic.prg" --export "$VX/y.png"; is "$(identify -format '%wx%h' "$VX/y.png" 2>/dev/null)" 320x240 "the program opens as its picture"
# a palette that is somebody else's stays
printf 'mine' > "$VX/z.pal"; vx_run z "$VX/in.png" --export "$VX/z.chr"; is "$(vx_rc z) $(cat "$VX/z.pal")" "1 mine" "a .pal that was there: $(vx_said z)"
vx_run d --export-set FORMAT=CPC1 "$VX/in.png" --export "$VX/d.dsk"; is "$(vx_rc d) $(qa_fsize "$VX/d.dsk")" "0 194816" "an Amstrad disk"
vx_run e --export-set FORMAT=BBC-M2 "$VX/in.png" --export "$VX/e.ssd"; is "$(vx_rc e) $(qa_fsize "$VX/e.ssd")" "0 204800" "a BBC disk"
printf 'x%.0s' {1..300} > "$VX/n.sms"; vx_run n "$VX/n.sms" --export "$VX/n.png"; [[ "$(vx_rc n)" != 0 || ! -s "$VX/n.png" ]] && pass "a .sms that is none of DRAW's" || fail "a broken .sms opened"
# a format whose files end like text art
vx_run t --export-set FORMAT=C64-SPR-BAS "$VX/in.png" --export "$VX/t.txt"; is "$(vx_rc t) $(grep -ci data "$VX/t.txt")" "0 [1-9]*" "sprites as a BASIC listing in a .txt"
vx_run u --export-set FORMAT=C64-SPR-BAS "$VX/in.png" --export "$VX/u.png"; is "$(identify -format %m "$VX/u.png")" PNG "... and a .png stays a .png"
head -c 9000 /dev/urandom > "$VX/w.pnt"; vx_run w "$VX/w.pnt" --export "$VX/w.png"; [[ "$(vx_rc w)" != 0 || ! -s "$VX/w.png" ]] && pass "a .pnt that is no MacPaint picture" || fail "noise opened as MacPaint"
vx_done
