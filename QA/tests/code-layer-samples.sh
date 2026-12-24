#!/bin/bash
# =============================================================================
# code-layer-samples.sh — QA test: the code-layer samples with forms of their own
# (SAMPLES/CODE-LAYERS/NAME.draw.bas + NAME.html + NAME.css) work inside DRAW.
#
# For each sample, on a copy of the samples folder:
#   - a batch --export makes a .draw with its code layer (compiles it, trusts it)
#   - opened: the LAYER PROPERTIES panel shows its form (LPP ... form -1), its
#     values (LPPV lines), no note or message under it (LPPN / LPPM)
#   - the wheel over its first slider changes that value and the layer renders
#     again (CLAYJ's render count goes up)
#
# The compiler: QB64-PE at ~/git/qb64pe/qb64pe (else on PATH); skipped when there
# is none. Data goes to a scratch folder (DRAW_DATA_DIR). CS_ONLY="GAMUT RINGS" = those.
#
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt LAYER_PROPS_PANEL=TRUE
# =============================================================================
info "=== Code layers: the samples with forms of their own ==="
CS_DUMPF="$DRAW_ROOT/QA/.dock-dump.txt"
CS_DIR="$(mktemp -d /tmp/draw-qa-samples-XXXXXX)"
mkdir -p "$CS_DIR/data/DRAW"
cp -r "$DRAW_ROOT/SAMPLES/CODE-LAYERS" "$CS_DIR/doc"

QB=""
for c in "${QB64PE:-}" "$HOME/git/qb64pe/qb64pe" "$(command -v qb64pe 2>/dev/null)"; do [[ -x "$c" ]] && { QB=$c; break; }; done
if [[ -z "$QB" ]]; then
    skip "no QB64-PE compiler on this machine"
    rm -rf "$CS_DIR"; return 0 2>/dev/null || exit 0
fi

cs_line() { grep -m1 "^$1 " "$CS_DUMPF" 2>/dev/null; }
cs_settle() { { hover 300 250; wait_for 0.15 "render"; hover 305 252; wait_for 0.15 "render"; } >&2; }
cs_idle() { # SECS - until no job runs; CS_R = the render count
    local t=0
    while (( t < $1 * 2 )); do
        cs_settle
        read -r _ CS_J CS_R _ <<< "$(cs_line CLAYJ)"
        read -r _ _ _ CS_B _ <<< "$(cs_line CLAY)"
        [[ "$CS_J" == 0 && "${CS_B:-0}" == 0 ]] && return 0
        sleep 0.5; t=$(( t + 1 ))
    done
    return 1
}

CS_OLD_XDG_DATA="${XDG_DATA_HOME-__unset__}"
export XDG_DATA_HOME="$CS_DIR/data"
export DRAW_DATA_DIR="$CS_DIR/data/DRAW"

# every sample with a form file of its own
CS_LIST=""
for h in "$CS_DIR"/doc/*.html; do
    n=$(basename "$h" .html)
    [[ -n "${CS_ONLY:-}" && " $CS_ONLY " != *" $n "* ]] && continue
    [[ -f "$CS_DIR/doc/$n.draw.bas" ]] && CS_LIST="$CS_LIST $n"
done
info "samples with forms:$CS_LIST"

for N in $CS_LIST; do
    draw_quit; draw_settle
    rm -f "$CS_DIR/doc/$N.draw"
    ( cd "$DRAW_ROOT" && timeout --foreground -k 5 240 "$DRAW_BIN" --config "$DRAW_ROOT/QA/DRAW.qa.cfg" --option "CODE_QB64PE=$QB" \
        "$CS_DIR/doc/$N.draw.bas" --export "$CS_DIR/doc/$N.draw" </dev/null >"$CS_DIR/$N-cli.txt" 2>&1 )
    if ! [[ -s "$CS_DIR/doc/$N.draw" ]] || ! grep -qa drCd "$CS_DIR/doc/$N.draw"; then
        fail "$N: no .draw from the export: $(tail -3 "$CS_DIR/$N-cli.txt" | tr '\n' ' ')"
        continue
    fi
    draw_quit; draw_settle; rm -f "$CS_DUMPF"
    DRAW_EXTRA_ARGS="--option CODE_QB64PE=$QB $CS_DIR/doc/$N.draw"
    draw_launch 15; wait_for 1.0 "DRAW up on $N.draw"
    assert_no_crash
    cs_idle 90 || fail "$N: not idle after opening: [$(cs_line CLAYJ)] [$(cs_line CLAY)]"
    V=$(grep '^LPPV ' "$CS_DUMPF" | sed 's/^LPPV //' | tr '\n' ' ')
    L=$(cs_line LPP)
    if [[ "$L" == "LPP -1 "*" -1 "* && -n "$V" ]]; then pass "$N: its form shows: $V"; else fail "$N: no form [$L] [$(cs_line LPPM)]"; fi
    NOTE="$(cs_line LPPN)$(cs_line LPPM)"
    [[ -z "$NOTE" ]] && pass "$N: no note under the form" || fail "$N: $NOTE"
    screenshot "code-layer-samples-$N"
    # the first slider: the wheel moves it, the layer renders again
    # (the first one inside the panel: a long form runs past its bottom, a closed section has no box)
    read -r _ _ PX PY PW PH _ <<< "$(grep -m1 '^LPP ' "$CS_DUMPF")"
    SL=""
    while read -r _ nm ox oy ow oh; do
        read -r _ _ bx by bw bh <<< "$(grep -m1 "^LPPB $nm " "$CS_DUMPF")"
        if (( ow > 0 && bw > 0 && by >= PY && by + bh <= PY + PH && oy + oh <= PY + PH )); then SL=$nm; break; fi
    done < <(grep '^LPPO ' "$CS_DUMPF")
    if [[ -z "$SL" ]]; then
        info "$N: no slider with a value beside it - the wheel check is skipped"
        continue
    fi
    read -r _ _ SX SY SW SH <<< "$(cs_line "LPPB $SL")"
    B0=$(sed -n "s/^LPPV $SL=//p" "$CS_DUMPF" | head -1); R0=$CS_R
    hover $(( SX + SW / 2 )) $(( SY + SH / 2 )); wait_for 0.3 "over $SL"
    scroll_up $(( SX + SW / 2 )) $(( SY + SH / 2 )); wait_for 0.5 "wheel"
    scroll_up $(( SX + SW / 2 )) $(( SY + SH / 2 )); wait_for 0.5 "wheel"
    cs_idle 60
    B1=$(sed -n "s/^LPPV $SL=//p" "$CS_DUMPF" | head -1)
    if [[ "$B1" != "$B0" && "$CS_R" != "$R0" ]]; then pass "$N: the wheel over $SL: $B0 -> $B1, rendered again ($R0 -> $CS_R)"
    elif [[ "$B1" == "$B0" ]]; then
        scroll_down $(( SX + SW / 2 )) $(( SY + SH / 2 )); wait_for 0.5 "wheel"; cs_idle 60
        B1=$(sed -n "s/^LPPV $SL=//p" "$CS_DUMPF" | head -1)
        [[ "$B1" != "$B0" && "$CS_R" != "$R0" ]] && pass "$N: the wheel over $SL (at its top): $B0 -> $B1, rendered again" || fail "$N: the wheel over $SL: $B0 -> $B1, renders $R0 -> $CS_R"
    else fail "$N: $SL $B0 -> $B1 but no new render ($R0 -> $CS_R) [$(cs_line CLAY)]"; fi
done
assert_no_crash

draw_quit; draw_settle
if [[ "$CS_OLD_XDG_DATA" == __unset__ ]]; then unset XDG_DATA_HOME; else export XDG_DATA_HOME="$CS_OLD_XDG_DATA"; fi
unset DRAW_DATA_DIR
rm -rf "$CS_DIR"
DRAW_EXTRA_ARGS=""
