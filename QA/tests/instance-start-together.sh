#!/bin/bash
# =============================================================================
# instance-start-together.sh - QA test: DRAWs started at the same moment each get a registry
# slot of their own and none ends on another's files (CORE/INSTANCE INSTANCE_claim_slot%,
# INSTANCE_scratch$, native/dir_make.h). [Windows] 2026-12-24: two exports beside each other,
# one ended with error 53 / 75 before its window was up (a scan list or slot file the other
# had deleted) and wrote nothing.
#   1. rounds of six exports at once: every one exits 0 and writes its picture
#   2. no scratch list is left in the cache folder
# QA-TIMEOUT: 400
# QA-OPTIONS: WORKSPACE=default
# =============================================================================
info "=== DRAWs started together ==="
ST=$(mktemp -d /tmp/draw-qa-together-XXXXXX); P=$ST; command -v cygpath >/dev/null 2>&1 && P=$(cygpath -m "$ST")
magick -size 16x16 xc:'#c04020' "PNG32:$ST/in.png"
mkdir -p "$ST/home"
one() { ( cd "$DRAW_ROOT" && HOME="$ST/home" XDG_CONFIG_HOME="$ST/home/c" APPDATA="$P/home/c" XDG_DATA_HOME="$ST/home/d" DRAW_DATA_DIR="$P/home/d/DRAW" \
    XDG_CACHE_HOME="$ST/home/k" LOCALAPPDATA="$P/home/k" QB64PE_NOPROMPT=y timeout --foreground -k 5 90 "$DRAW_BIN" "$P/in.png" --export "$P/o$1.png" </dev/null >"$ST/o$1.txt" 2>&1; echo $? > "$ST/o$1.rc" ); }
BAD=""; N=0
for round in 1 2 3; do
    PIDS=()
    for i in 1 2 3 4 5 6; do one "$round$i" & PIDS+=($!); done
    wait "${PIDS[@]}"
    for i in 1 2 3 4 5 6; do
        n=$round$i; N=$(( N + 1 ))
        [[ "$(cat "$ST/o$n.rc" 2>/dev/null)" == 0 && -s "$ST/o$n.png" ]] || BAD+=" $n(exit $(cat "$ST/o$n.rc" 2>/dev/null): $(tail -1 "$ST/o$n.txt" | cut -c1-120))"
    done
done
[[ -z "$BAD" ]] && pass "$N exports, six at a time: all written, exit 0" || fail "failed:$BAD"
LEFT=$(find "$ST/home/k" -name '*-p[0-9]*.tmp' 2>/dev/null | wc -l)
(( LEFT == 0 )) && pass "no scratch list left behind" || fail "$LEFT scratch files left: $(find "$ST/home/k" -name '*-p[0-9]*.tmp' | head -3 | tr '\n' ' ')"
rm -rf "$ST"
assert_no_crash
info "=== DRAWs started together: done ==="
