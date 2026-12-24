#!/bin/bash
# =============================================================================
# rip-compile.sh - QA test: RIP layers compiled to one .rip (TOOLS/RIP-LAYER RIPL_compile%,
#   native/rip_compile.h): two layers -> a file that draws both, pixel for pixel, its places still
#   clickable; one layer as it is, or compiled (--export-set COMPILE=1), a recording drawn over many
#   times gets shorter; a picture layer; a document that is too large says so
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt
# QA-LAUNCH: self
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
info "=== RIP compiler ==="
is() { [[ "$1" == $2 ]] && pass "$3: ${1:-none}" || fail "$3: '$1', wanted '$2'"; }
flat() { tr -d '\r\n' < "$1"; }
same() { local d; d="$(compare -metric AE "$1" "$2" null: 2>&1)"; [[ "${d%% *}" == 0 ]] && pass "$3" || fail "$3: $d pixels differ"; }
printf '%s\r\n' '!|c04|S0502|B05051414|c0E|L0A0A2S2S|1K|1M000A0A14141000000GO^M' > "$VX/a.rip"
printf '%s\r\n' '!|c0F|S0101|o5A2A1510|c0A|C5A2A1A|@0A4AHELLO CALLER' > "$VX/b.rip"
vx_run two --rip "$VX/a.rip" --rip "$VX/b.rip" --export "$VX/two.rip" --export "$VX/two.png"
is "$(vx_rc two)" 0 "two RIP layers export"
R="$(flat "$VX/two.rip")"
is "$R" '!|\*|1K|w0000000010|*|#|#|#' "one file, one clean screen"
is "$R" '*|1M000A0A14141000000GO^M*' "a place to click"
is "$R" '*HELLO CALLER*' "letters are text"
is "$R" '*S0502*' "a fill pattern is one"
(( $(qa_fsize "$VX/two.rip") < 460 )) && pass "it is short: $(qa_fsize "$VX/two.rip") bytes" || fail "it is long: $(qa_fsize "$VX/two.rip") bytes"
awk 'length($0) > 80 { bad = 1 } END { exit bad }' "$VX/two.rip" && pass "lines of 78" || fail "a line is too long"
vx_run back "$VX/two.rip" --export "$VX/back0.png"; vx_run again --rip "$VX/two.rip" --export "$VX/back.png"
convert "$VX/two.png" -background black -flatten "$VX/two-f.png"; convert "$VX/back.png" -background black -flatten "$VX/back-f.png"
same "$VX/two-f.png" "$VX/back-f.png" "it draws the two layers, pixel for pixel"
info "--- one layer ---"
{ printf '!|c01'; for i in {1..40}; do printf '|S01%02d|B05055050' $((i % 10)); done; printf '|S0104|B05055050\r\n'; } > "$VX/over.rip"
vx_run one --rip "$VX/over.rip" --export "$VX/one.rip"
is "$(flat "$VX/one.rip" | grep -o '|B' | wc -l)" 41 "as it is: all its commands"
vx_run onb --option DEFAULT_LAYER_BG_COLOR=000000FF --rip "$VX/over.rip" --export "$VX/onb.rip" # (a new document's first layer black: a clean RIPscrip screen is, too)
is "$(flat "$VX/onb.rip" | grep -o '|B' | wc -l)" 41 "on a black background: all its commands"
vx_run onr --option DEFAULT_LAYER_BG_COLOR=AA0000FF --rip "$VX/over.rip" --export "$VX/onr.rip"
is "$(flat "$VX/onr.rip" | grep -o '|B' | wc -l)" "[0-9]" "on a red one: compiled"
vx_run comp --export-set COMPILE=1 --rip "$VX/over.rip" --export "$VX/comp.rip"
is "$(flat "$VX/comp.rip")" '!|\*|1K|w0000000010|S0104|B05055050|#|#|#' "COMPILE=1: what is left of it"
info "--- pictures ---"
convert -size 640x350 xc:'#0000AA' +antialias -fill '#FFFF55' -draw 'circle 320,175 320,75' "$VX/p.png"
vx_run pic "$VX/p.png" --export "$VX/pic.rip"; is "$(vx_rc pic)" 0 "a picture layer"
vx_run pic2 --rip "$VX/pic.rip" --export "$VX/pic2.png"; is "$(vx_px "$VX/pic2.png" 320,175 5,5)" "FFFF55FF 0000AAFF" "its colours"
convert -size 800x600 xc:red "$VX/big.png"; vx_run big --export-set COMPILE=1 "$VX/big.png" --export "$VX/big.rip"
[[ "$(vx_rc big)" != 0 && ! -s "$VX/big.rip" ]] && pass "800 x 600: no ($(vx_said big))" || fail "800 x 600 went out"
vx_done
