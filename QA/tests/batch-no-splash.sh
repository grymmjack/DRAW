#!/bin/bash
# =============================================================================
# batch-no-splash.sh — QA test: a command-line export shows no splash screen (Rick,
# 2026-12-21: "something is showing me the draw splash screen"). DRAW.BAS checked for
# batch work before the arguments were read, so every --export run faded the splash in
# and out; QA missed it, as it sets DRAW_NO_SPLASH for every DRAW a test starts.
#   1. control: a plain launch with that variable unset logs "Splash: shown"
#   2. --export and --export-qb64 runs do not, and still write their file
# QA-OPTIONS: WORKSPACE=default
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== no splash screen for command-line exports ==="
TC="$(mktemp -d /tmp/draw-qa-splash-XXXXXX)"
magick -size 32x32 xc:red "PNG24:$TC/a.png"
# run TAG SECONDS ARGS...: a fresh profile (splash on), DRAW's log in TAG.log
run() { local t=$1 n=$2; shift 2; mkdir -p "$TC/$t"; ( cd "$DRAW_ROOT"; unset DRAW_NO_SPLASH DRAW_HEADLESS; HOME="$TC/$t" XDG_CONFIG_HOME="$TC/$t/c" APPDATA="$TC/$t/c" XDG_DATA_HOME="$TC/$t/d" DRAW_DATA_DIR="$TC/$t/d/DRAW" XDG_CACHE_HOME="$TC/$t/k" LOCALAPPDATA="$TC/$t/k" \
    QB64PE_LOG_HANDLERS=console QB64PE_LOG_SCOPES=qb64 QB64PE_LOG_LEVEL=0 timeout --foreground -k 5 "$n" "$DRAW_BIN" "$@" </dev/null >"$TC/$t.log" 2>&1 ); }
run plain 12 "$TC/a.png" &
run export 90 "$TC/a.png" --export "$TC/o.gif" &
run qb64 90 "$TC/a.png" --export-qb64 "$TC/o.bas" &
run lbm 90 "$TC/a.png" --export "$TC/o.lbm" &
wait
for n in 30 80; do grep -q "Splash: shown" "$TC/plain.log" || run plain $n "$TC/a.png"; done   # (a slow, busy machine: alone, with more time)
grep -q "Splash: shown" "$TC/plain.log" && pass "control: a plain launch shows the splash" || fail "control: no 'Splash: shown' in a plain launch's log ($(wc -l < "$TC/plain.log") lines)"
for t in "export:o.gif" "qb64:o.bas" "lbm:o.lbm"; do
    n=${t%%:*}; f=${t#*:}
    if [[ -s "$TC/$f" ]] && ! grep -q "Splash: shown" "$TC/$n.log"; then pass "$f written with no splash"
    else fail "$f: $([[ -s "$TC/$f" ]] && echo written || echo NOT written), splash lines: $(grep -c 'Splash: shown' "$TC/$n.log")"; fi
done
assert_no_crash
rm -rf "$TC"
