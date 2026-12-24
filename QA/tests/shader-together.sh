#!/bin/bash
# =============================================================================
# shader-together.sh - QA test: DRAWs with one profile, started at the same moment, each with a
#   shader layer (layer 1 or 2 in all of them): each keeps its own shader and settings. The form
#   LAYER PROPERTIES reads is written to the cache, and it was one file for all of them: a DRAW that
#   read another's form took over its shader (INSTANCE_own$, SHD_form_file$; [Windows] 2026-12-24).
# QA-TIMEOUT: 400
# QA-OPTIONS: WORKSPACE=default
# QA-LAUNCH: self
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
info "=== shader layers, DRAWs started together ==="
frag() { printf 'uniform vec3 TINT; //$INPUT value=%s label="TINT"\nvoid main() { gl_FragColor = vec4(TINT, 1.0); }\n' "$1" > "$VX/$2.frag"; }
frag '#FF0000' red; frag '#00FF00' green
P="$(dk_native "$VX")"; mkdir -p "$VX/one"
one() { ( cd "$DRAW_ROOT"; HOME="$VX/one" XDG_CONFIG_HOME="$VX/one/c" APPDATA="$P/one/c" XDG_DATA_HOME="$VX/one/d" DRAW_DATA_DIR="$P/one/d/DRAW" XDG_CACHE_HOME="$VX/one/k" LOCALAPPDATA="$P/one/k" \
    QB64PE_NOPROMPT=y timeout --foreground -k 5 90 "$DRAW_BIN" "${VX_NEW[@]}" "${@:2}" --export "$P/$1.png" </dev/null >"$VX/$1.out" 2>&1; echo $? > "$VX/$1.rc" ); }
BAD=""; N=0
for r in 1 2 3 4; do
    PIDS=()
    one r$r --shader "$P/red.frag" & PIDS+=($!)
    one p$r --shader plasma & PIDS+=($!)
    one g$r --shader "$P/green.frag" & PIDS+=($!)
    one b$r --shader "$P/red.frag" --shader-set TINT=#0000FF & PIDS+=($!)
    wait "${PIDS[@]}"
    for c in r:FF0000FF g:00FF00FF b:0000FFFF; do
        N=$(( N + 1 )); t=${c%%:*}$r; got="$(vx_rc $t) $(vx_px "$VX/$t.png" 10,10)"
        [[ "$got" == "0 ${c#*:}" ]] || BAD+=" [$t: $got, wanted 0 ${c#*:}]"
    done
    (( $(vx_colors "$VX/p$r.png") >= 8 )) || BAD+=" [p$r: $(vx_said p$r)]"
done
[[ -z "$BAD" ]] && pass "$N shader layers beside PLASMA, four DRAWs at a time: each its own" || fail "taken over:$BAD"
OWN=$(find "$VX/one" -type d -name 'FORMS*' | sed 's|.*/||' | sort -u | tr '\n' ' ')
[[ "$OWN" == *"FORMS-2 "* && "$OWN" == *"FORMS "* ]] && pass "a forms folder each: $OWN" || fail "forms folders: $OWN"
vx_done
