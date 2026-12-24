#!/bin/bash
# =============================================================================
# cli-unreadable-file.sh - QA test: a file DRAW cannot read ends a command-line run with
# exit code 1 and the reason on the console (2026-12-24: an empty .ans / .psd / .ase
# opened a dialog nobody could click away, and `--export` never ended)
#   1. empty text art, .psd, .aseprite, .obj, .png: exit 1 soon, no picture written, FAILED said
#   2. a good file still goes out
#   3. nothing is dropped from the command palette (CMD_MAX_COMMANDS): DRAW's log says so
# QA-LAUNCH: self
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
info "=== files that cannot be read, from the command line ==="
n=0; for e in ans seq bin psd ase obj png; do : > "$VX/z$e.$e"; vx_run "z$e" "$VX/z$e.$e" --export "$VX/out-$e.png" & (( ++n % 3 )) || wait; done; wait
for e in ans seq bin psd ase obj png; do
    [[ "$(vx_rc "z$e")" == 1 && ! -e "$VX/out-$e.png" && "$(vx_said "z$e")" == *FAILED* ]] && pass "empty .$e: $(vx_said "z$e")" || fail "empty .$e: exit $(vx_rc "z$e"), $(vx_said "z$e")"
done
printf 'HELLO' > "$VX/good.ans"
QB64PE_LOG_LEVEL=2 QB64PE_LOG_HANDLERS=file QB64PE_LOG_FILE_PATH="$VX/draw.log" vx_run good "$VX/good.ans" --export "$VX/good.png"
[[ "$(vx_rc good)" == 0 && -s "$VX/good.png" ]] && pass "a good file: $(vx_said good)" || fail "a good file: exit $(vx_rc good), $(vx_said good)"
[[ -s "$VX/draw.log" ]] || fail "no log to read"
D="$(grep 'palette is full' "$VX/draw.log")"
[[ -z "$D" ]] && pass "every command fits the command palette" || fail "the command palette dropped $(grep -c . <<< "$D"): $(head -1 <<< "$D" | sed 's/.*dropped: //') ..."
vx_done
info "=== files that cannot be read: done ==="
