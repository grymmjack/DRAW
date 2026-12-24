#!/bin/bash
# origin-lib.sh - helpers for the origin point's tests (after dock-lib.sh, vector-lib.sh, vn_helpers)
#   org          the dump's ORG line: overlay own x y shown sx sy pad
#   ow "own x y shown" WHAT    ring X Y: drag the ring there (canvas px)    pad N: its button    bar ID: a button    hd N: handle N -> HX HY
og_helpers() {
org() { grep -m1 '^ORG ' "$VX_DUMP"; }
cell() { org | cut -d' ' -f9; }
ow() { local h; h=$(org | cut -d' ' -f3-6); [[ "$h" == "$1" ]] && pass "$2: $h" || { fail "$2: '$h', wanted '$1' ($(org))"; screenshot "origin-fail"; }; }
ring() { local a b; read -r _ _ _ _ _ _ a b _ <<< "$(org)"; vn_at $1 $2; drag $a $b $AX $AY; wait_for 0.6 "the ring"; vx_settle; }
pad() { local x y; read -r _ _ x y _ <<< "$(grep -m1 '^SELBARC 252 ' "$VX_DUMP")"; [[ -n $x ]] || { fail "no pad on the bar"; return; }
    click $(( x + 9 * ($1 % 3) + 5 )) $(( y + 1 + 4 * ($1 / 3) + 2 )); wait_for 0.6 "the pad"; vx_settle; }
bar() { local x y w; read -r _ _ x y w _ <<< "$(grep -m1 "^SELBARC $1 " "$VX_DUMP")"; [[ -n $x ]] || { fail "no control $1 on the bar"; return; }
    click $(( x + w / 2 )) $(( y + 7 )); wait_for 0.6 "button $1"; vx_settle; }
hd() { read -r _ _ HX HY <<< "$(grep -m1 "^VECH $1 " "$VX_DUMP")"; }
wbox() { local h; h=$(vx_obj $1 | awk '{print $5, $6, $7, $8}'); [[ "$h" == "$2" ]] && pass "$3: $h" || { fail "$3: '$h', wanted '$2'"; screenshot "origin-fail"; }; }
}
