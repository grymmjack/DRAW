#!/bin/bash
# =============================================================================
# code-effect-edit.sh — QA test: CODE EFFECT's EDIT opens the effect's own source in
# the text editor (Settings > CODE > TEXT EDITOR, its ARGUMENTS "@S_FQPN@").
#
# Rick 2026-12-15: "clicking edit opened an empty vscode no source" - @S_FQPN@ was the
# CURRENT LAYER's code-layer source (none on a plain layer), not the effect's.
#
#   - CODE_EDITOR = a stub script that writes the arguments it was given to a file
#   - the dialog over a new document (layer 1 is a plain layer), EDIT clicked: the stub
#     got the full path of a copy in the user's folder (<data>/EFFECTS/<NAME>.draw.bas; an
#     effect of DRAW's own is never opened itself) - not ""
#
# QA-OS: !windows   # the stub editor is a shell script
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
info "=== Code effects: EDIT opens the effect's source ==="
CEE_F="$DRAW_ROOT/QA/.dock-dump.txt.codefx"
CEE_DIR="$(mktemp -d /tmp/draw-qa-cfxedit-XXXXXX)"
mkdir -p "$CEE_DIR/data/DRAW"
CEE_GOT="$CEE_DIR/edited.txt"
cat > "$CEE_DIR/editor.sh" <<EOF
#!/bin/sh
for a in "\$@"; do printf '[%s]\n' "\$a"; done > "$CEE_GOT"
EOF
chmod +x "$CEE_DIR/editor.sh"

QB=""
for c in "${QB64PE:-}" "$HOME/git/qb64pe/qb64pe" "$(command -v qb64pe 2>/dev/null)"; do [[ -x "$c" ]] && { QB=$c; break; }; done
if [[ -z "$QB" ]]; then skip "no QB64-PE compiler on this machine"; rm -rf "$CEE_DIR"; return 0 2>/dev/null || exit 0; fi

cee_read() { read -r _ CEE_OPEN CEE_CUR CEE_NAME _ <<< "$(grep -m1 '^CFX ' "$CEE_F" 2>/dev/null)"; }
cee_xy() {
    local l; l=$(grep -m1 "^CFXB $1 " "$CEE_F" 2>/dev/null)
    read -r _ _ bx by bw bh <<< "$l"
    CX=$(( ${bx:-0} + ${bw:-0} / 2 )); CY=$(( ${by:-0} + ${bh:-0} / 2 ))
    [[ -n "$l" ]]
}

CEE_OLD_XDG_DATA="${XDG_DATA_HOME-__unset__}"
export XDG_DATA_HOME="$CEE_DIR/data"
export DRAW_DATA_DIR="$CEE_DIR/data/DRAW"
draw_quit; draw_settle; rm -f "$CEE_F"
DRAW_EXTRA_ARGS="--option CODE_QB64PE=$QB --option CODE_EDITOR=$CEE_DIR/editor.sh"
draw_launch 15; wait_for 1.0 "DRAW up"
assert_no_crash

key question; wait_for 0.4 "palette"; type_text "code effect"; wait_for 0.3 "filter"; key Return
for t in $(seq 1 20); do wait_for 0.4 "dialog"; cee_read; [[ "$CEE_OPEN" == 1 ]] && break; done
[[ "$CEE_OPEN" == 1 ]] && pass "the dialog opens (effect $CEE_NAME)" || fail "no dialog"

if cee_xy EDIT; then
    click "$CX" "$CY"
    for t in $(seq 1 20); do wait_for 0.3 "the editor"; [[ -s "$CEE_GOT" ]] && break; done
    got=$(head -1 "$CEE_GOT" 2>/dev/null)
    info "the editor was given: $got"
    [[ -s "$CEE_GOT" ]] && pass "EDIT ran the text editor" || fail "the editor never ran"
    [[ "$got" == "["*"/EFFECTS/"*"$CEE_NAME.draw.bas]" && -f "${got:1:${#got}-2}" ]] \
        && pass "it was given the effect's own source ($CEE_NAME.draw.bas, a file that exists)" \
        || fail "EDIT's file: $got (want .../EFFECTS/.../$CEE_NAME.draw.bas)"
    [[ "${got:1:${#got}-2}" == "$CEE_DIR/data/DRAW/"* ]] && pass "a copy in the user's folder, not DRAW's own" || fail "it is in $got"
    [[ "$(grep -c "INCLUDE:'\.\./FX-KIT" "${got:1:${#got}-2}")" == 0 ]] && pass "its kit is beside it" || fail "it looks for the kit one folder up"
else fail "no EDIT button in the dump"; fi
key Escape; wait_for 0.5 "Esc"
assert_no_crash

draw_quit; draw_settle
if [[ "$CEE_OLD_XDG_DATA" == __unset__ ]]; then unset XDG_DATA_HOME; else export XDG_DATA_HOME="$CEE_OLD_XDG_DATA"; fi
unset DRAW_DATA_DIR
rm -rf "$CEE_DIR"
DRAW_EXTRA_ARGS=""
