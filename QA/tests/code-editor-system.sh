#!/bin/bash
# =============================================================================
# code-editor-system.sh - QA test: Settings > CODE > OPEN WITH: SYSTEM (no CODE_EDITOR) opens a source
#   in the system's TEXT EDITOR, not in what opens .bas files (the QB64-PE IDE - Rick 2026-12-25)
#   1. gtk-launch gets the text/plain program and the effect's file; xdg-open is not run
#   2. no text/plain program: xdg-open, as before
# Stubs of xdg-mime / gtk-launch / xdg-open stand first on the PATH: no real editor starts.
# QA-OS: linux
# QA-LAUNCH: self
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
info "=== EDIT with no editor set: the system's text editor ==="
F="$DRAW_ROOT/QA/.dock-dump.txt.codefx"; D="$(mktemp -d /tmp/draw-qa-ced-XXXXXX)"; mkdir -p "$D/bin" "$D/data/DRAW"
printf '#!/bin/sh\ncat "%s/plain"\n' "$D" > "$D/bin/xdg-mime"
for n in gtk-launch xdg-open; do printf '#!/bin/sh\nfor a in "$@"; do printf "[%%s]" "$a"; done > "%s/%s.got"\n' "$D" "$n" > "$D/bin/$n"; done
chmod +x "$D"/bin/*
OLD_PATH="$PATH"; OLD_DATA="${XDG_DATA_HOME-__unset__}"
export PATH="$D/bin:$PATH" XDG_DATA_HOME="$D/data" DRAW_DATA_DIR="$D/data/DRAW"
edit() { # start DRAW, CODE EFFECT, EDIT
    local t l bx by bw bh
    draw_quit; draw_settle; rm -f "$F" "$D"/*.got
    DRAW_EXTRA_ARGS="--option CODE_EDITOR="; draw_launch 15; wait_for 1.0 "DRAW up"; assert_no_crash
    key question; wait_for 0.4 "palette"; type_text "code effect"; wait_for 0.3 "filter"; key Return
    for t in $(seq 1 20); do wait_for 0.4 "dialog"; read -r _ OPEN _ NAME _ <<< "$(grep -m1 '^CFX ' "$F" 2>/dev/null)"; [[ "$OPEN" == 1 ]] && break; done
    [[ "$OPEN" == 1 ]] && pass "the dialog opens ($NAME)" || fail "no dialog"
    l=$(grep -m1 "^CFXB EDIT " "$F" 2>/dev/null); read -r _ _ bx by bw bh <<< "$l"; [[ -n "$l" ]] || { fail "no EDIT button"; return; }
    click $(( bx + bw / 2 )) $(( by + bh / 2 ))
    for t in $(seq 1 20); do wait_real 0.2 "the editor"; compgen -G "$D/*.got" >/dev/null && break; done; wait_real 0.4 "it writes"
}
got() { cat "$D/$1.got" 2>/dev/null; }
echo org.example.texteditor.desktop > "$D/plain"; edit
[[ "$(got gtk-launch)" == "[org.example.texteditor.desktop]["*"/EFFECTS/"*"$NAME.draw.bas]" ]] && pass "the text editor got the effect: $(got gtk-launch)" || fail "gtk-launch got '$(got gtk-launch)', xdg-open '$(got xdg-open)'"
P="$(got gtk-launch)"; P="${P#*][}"; [[ -f "${P%]}" ]] && pass "a file that exists" || fail "no such file: $P"
[[ -z "$(got xdg-open)" ]] && pass "xdg-open was not asked" || fail "xdg-open got '$(got xdg-open)'"
: > "$D/plain"; edit
[[ -z "$(got gtk-launch)" && "$(got xdg-open)" == "["*"/EFFECTS/"*"$NAME.draw.bas]" ]] && pass "no text editor known: xdg-open" || fail "gtk-launch '$(got gtk-launch)', xdg-open '$(got xdg-open)'"
key Escape; wait_for 0.5 "Esc"; assert_no_crash
draw_quit; draw_settle
export PATH="$OLD_PATH"; if [[ "$OLD_DATA" == __unset__ ]]; then unset XDG_DATA_HOME; else export XDG_DATA_HOME="$OLD_DATA"; fi
unset DRAW_DATA_DIR; DRAW_EXTRA_ARGS=""; rm -rf "$D"
