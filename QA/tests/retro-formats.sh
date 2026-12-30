#!/bin/bash
# =============================================================================
# retro-formats.sh - QA test: the machine formats (TOOLS/RETRO-FMT, native/retro_fmt.h) from the command line:
#   each written by --export at its size, opened again as the picture it shows, for its machine; options, disk
#   images, CLASH=STOP, presets. The core's own test is DEV/retro/unit.cpp
# QA-LAUNCH: self
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
info "=== Machine formats ==="
is() { [[ "$1" == $2 ]] && pass "$3: ${1:-none}" || fail "$3: '$1', wanted '$2'"; }
convert -size 320x200 gradient:navy-orange +antialias -fill '#EDF171' -draw 'rectangle 40,40 120,120' -fill '#2E2C9B' -draw 'circle 220,100 220,40' "$VX/in.png"
rt() { # EXT SIZE CANVAS: out, in again, out again: the same bytes
    vx_run "o$1" "$VX/in.png" --export "$VX/a.$1"; is "$(vx_rc "o$1") $(qa_fsize "$VX/a.$1")" "0 $2" ".$1 written"
    vx_run "i$1" "$VX/a.$1" --export "$VX/$1.png"; is "$(identify -format '%wx%h' "$VX/$1.png" 2>/dev/null)" "$3" ".$1 opens"
    vx_run "p$1" "$VX/a.$1" --export "$VX/b.$1"; cmp -s "$VX/a.$1" "$VX/b.$1" && pass ".$1: the same file again" || { cp "$VX/$1.png" "$VX/x.png"; vx_run "q$1" "$VX/b.$1" --export "$VX/y.png"; is "$(compare -metric AE "$VX/x.png" "$VX/y.png" null: 2>&1 | cut -d' ' -f1)" 0 ".$1: the same picture again"; }
}
rt hgr 8192 280x192; rt koa 10003 320x200; rt art 9009 320x200; rt shr 32768 320x200
printf 'x' > "$VX/n.koa"; vx_run n "$VX/n.koa" --export "$VX/n.png"; [[ "$(vx_rc n)" != 0 || ! -s "$VX/n.png" ]] && pass "a .koa that is none" || fail "a broken .koa opened"
vx_run s "$VX/a.koa" --export "$VX/s.draw"; grep -aq 'SYSTEM=C=64 MULTICOLOR' "$VX/s.draw" && pass "its document is a C=64 MULTICOLOR one" || fail "no system in the document"
vx_run k "$DRAW_ROOT/SAMPLES/SYSTEMS/C64/WATERFALL.koa" --export "$VX/k.draw"; is "$(grep -ao 'BG_PEN=[0-9]*' "$VX/k.draw" | head -1)" "BG_PEN=$(( $(tail -c 1 "$DRAW_ROOT/SAMPLES/SYSTEMS/C64/WATERFALL.koa" | od -An -tu1) & 15 ))" "the background is the file's own (its cells are no clashes)"
vx_run d --export-set FORMAT=C64-MC-PRG "$VX/in.png" --export "$VX/d.d64"; is "$(vx_rc d) $(qa_fsize "$VX/d.d64")" "0 174848" "a disk image"
is "$(dd if="$VX/d.d64" bs=1 skip=91392 count=3 2>/dev/null | od -An -tx1 | tr -d ' \n')" "120141" "its directory track"
vx_run e --export-set CLASH=STOP --export-set DITHER=FS "$VX/in.png" --export "$VX/e.art"; is "$(vx_rc e) $([[ -e "$VX/e.art" ]] && echo file)" "1 " "CLASH=STOP: $(vx_said e)"
vx_run f --export-set DITHER=FS --export-set BORDER=2 "$VX/in.png" --export "$VX/f.ocp"; is "$(vx_rc f) $(cmp -s "$VX/f.ocp" "$VX/a.koa" && echo same)" "0 " "options"
vx_run g "$VX/in.png" --export "$VX/g.d64"; is "$(vx_rc g)" 1 "a disk of what? $(vx_said g)"
printf 'SYSTEM=C=64 HIRES\nFORMAT=C64-ART\nDITHER=BAYER4\n' > "$VX/p.xep"
vx_run h --export-preset "$VX/p.xep" "$VX/in.png" --export "$VX/h.art"; is "$(vx_rc h) $(qa_fsize "$VX/h.art")" "0 9009" "a preset: $(vx_said h)"
vx_done
