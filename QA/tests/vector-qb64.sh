#!/bin/bash
# =============================================================================
# vector-qb64.sh - QA test: vector layers in Export QB64 Project (VSV_qb64_emit)
#   1. anti-aliased: the layer's SVG in strings for _LOADIMAGE "memory"; Pixel-Perfect: LINE /
#      PSET statements, object by object; what QB64 has no words for: a PNG
#   2. each program compiled with QB64-PE and run draws what DRAW exports as PNG
# QA-LAUNCH: self
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
info "=== vector layers: Export QB64 Project ==="
QB64PE_BIN="${QB64PE:-$HOME/git/qb64pe/qb64pe}"
is() { [[ "$1" == $2 ]] && pass "$3: ${1:-none}" || fail "$3: '$1', wanted '$2'"; }
cat > "$VX/a.svg" <<'E'
<svg xmlns="http://www.w3.org/2000/svg" width="120" height="80">
<rect id="back" x="0" y="0" width="120" height="80" fill="#203040"/>
<rect id="Rick's &quot;box&quot;" x="8" y="8" width="30" height="20" fill="#aa0000" stroke="#ffffff" stroke-width="2"/>
<circle cx="70" cy="30" r="20" fill="#00aa00"/>
<path d="M10 70C20 40 40 40 50 70S80 100 110 50" fill="none" stroke="#ffaa00" stroke-width="4" stroke-linecap="round" stroke-dasharray="10 6"/>
<path d="M90 10L110 10L94 26L100 4L106 26Z" fill="#a0f" fill-rule="evenodd"/>
</svg>
E
cat > "$VX/half.svg" <<'E'
<svg xmlns="http://www.w3.org/2000/svg" width="120" height="80"><g><rect x="20" y="20" width="60" height="40" fill="#0000ff" fill-opacity="0.5"/><rect x="50" y="10" width="20" height="60" fill="#ffff00"/></g></svg>
E
cat > "$VX/con.svg" <<'E'
<svg xmlns="http://www.w3.org/2000/svg" xmlns:draw="https://github.com/grymmjack/DRAW" width="120" height="80"><defs><linearGradient id="k" draw:kind="conical" gradientUnits="userSpaceOnUse" x1="60" y1="40" x2="100" y2="40"><stop offset="0" stop-color="#f00"/><stop offset="1" stop-color="#00f"/></linearGradient></defs>
<rect width="120" height="80" fill="url(#k)"/></svg>
E
AA="--option VECTOR_ANTIALIAS=TRUE"; PP="--option VECTOR_ANTIALIAS=FALSE"
# --export-qb64 ends DRAW after the program, so the picture is a run of its own
two() { local t=$1; shift; vx_run "$t" "$@" --export "$VX/$t.png"; vx_run "$t" "$@" --export-qb64 "$VX/$t.bas"; is "$(vx_rc $t)" 0 "$t exported"; }
two aa "$VX/a.svg" --vector-svg "$VX/half.svg" $AA
two pp "$VX/a.svg" --vector-svg "$VX/half.svg" $PP
two con "$VX/con.svg" $AA
# 1
n() { grep -cE "$2" "$VX/$1.bas"; }
is "$(n aa 'img = _LOADIMAGE\(svg, 32, "memory"\)')" 2 "anti-aliased: an SVG a layer"
is "$(n aa '^ *svg = svg \+ "<ellipse cx=')" 1 "its circle is in the text"
is "$(awk 'length > 160' "$VX/aa.bas" | grep -c svg)" 0 "no overlong lines"
is "$(n pp 'a_svg.png|half_svg.png|memory')" 0 "Pixel-Perfect: no picture loaded"
is "$(n pp '^ *LINE \(0, 0\)-\(119, 79\), _RGB32\(32, 48, 64\), BF')" 1 "a rect is one box"
is "$(n pp "^ *' ellipse")" 1 "an object has its name"
is "$(n pp '_RGBA32\(0, 0, 255, 12[78]\), BF')" "[1-9]*" "a see-through layer keeps its alpha"
is "$(n con '_LOADIMAGE\("con_ASSETS/con_svg\.png", 32\)')" 1 "a conical gradient: a PNG"
[[ -s "$(command ls "$VX"/con_ASSETS/*.png 2>/dev/null | head -1)" ]] && pass "the PNG is there" || fail "no PNG in con_ASSETS"
# 2
cat > "$VX/far.py" <<'P'
# far.py A.png B.png: how many pixels differ by more than 2 in a channel, and the worst
import sys, io, contextlib
a, sys.argv = sys.argv, ["", "colors", sys.argv[1]]
with contextlib.redirect_stdout(io.StringIO()): exec(open(a[0].rsplit("/", 1)[0] + "/px.py").read())
p, q = png(a[1]), png(a[2]); d = [max(abs(i - j) for i, j in zip(v[:3], w[:3])) for r, s in zip(p, q) for v, w in zip(r, s)]
print(len(d), sum(1 for i in d if i > 2), max(d))
P
if [[ -x "$QB64PE_BIN" ]]; then
    for t in aa pp con; do
        python3 - "$VX/$t.bas" "$VX/$t.out.png" <<'P'
import sys
t = open(sys.argv[1], encoding="latin-1").read(); assert "\nDO\n_DISPLAY\n" in t
open(sys.argv[1], "w", encoding="latin-1").write(t.replace("\nDO\n_DISPLAY\n", f'\n_SAVEIMAGE "{sys.argv[2]}": SYSTEM\nDO\n_DISPLAY\n', 1))
P
        ( cd "$(dirname "$QB64PE_BIN")"; timeout 110 "$QB64PE_BIN" -w -x -o "$VX/$t.run" "$VX/$t.bas" >"$VX/$t.cc" 2>&1 )
        if [[ -x "$VX/$t.run" ]]; then pass "$t compiles"; else fail "$t does not compile: $(grep -A3 -i error "$VX/$t.cc" | head -4 | tr '\n' ' ')"; continue; fi
        ( cd "$VX"; timeout 20 "./$t.run" >/dev/null 2>&1 )
        is "$(python3 "$VX/far.py" "$VX/$t.png" "$VX/$t.out.png" 2>&1 | tail -1)" "9600 0 [012]" "$t draws DRAW's picture (pixels, off, worst)"
    done
else info "no QB64-PE at $QB64PE_BIN: not compiled"; fi
vx_done
