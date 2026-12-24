#!/bin/bash
# =============================================================================
# code-effect-menu.sh — QA test: code effects in folders, one effect in a dialog of
# its own (Rick 2026-12-15: "folder level hierarchical organization or the ability
# to have a separate dialog per effect").
#
#   - ASSETS/EFFECTS/<FOLDER>/ is a group: EFFECTS > <FOLDER> > <NAME>... and the
#     command palette's "Effect: <FOLDER> > <NAME>..." open that effect ALONE - no
#     effects list (CFXG -1 FILTER), a preview runs, Esc closes it
#   - your effects (<data>/EFFECTS) are the group MY EFFECTS, with rows of their own
#   - the dialog opened for every effect still lists them all (CFXG 0, the list box)
#   - FX-KIT.BI / .BM (the effects kit) are copied into <data>/EFFECTS for your effects
#   - RENDER > CLOUDS (an effect on the kit: '$INCLUDE:'../FX-KIT.BI') previews and
#     applies: layer 1 changes, one undo step; its factory presets (ASSETS/PRESETS/EFFECTS/
#     CLOUDS) are copied into <data>/EFFECTS/PRESETS/CLOUDS and listed (CFXP ... count)
#
# The dialog writes <DOCK_DUMP>.codefx while it is up (CFX / CFXG alone group / CFXJ /
# CFXS / CFXB ID x y w h); after it, the dock dump's L1PX / HIST lines.
#
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
info "=== Code effects: folders + one effect in its own dialog ==="
CM_DUMPF="$DRAW_ROOT/QA/.dock-dump.txt"
CM_F="$CM_DUMPF.codefx"
CM_DIR="$(mktemp -d /tmp/draw-qa-codefxm-XXXXXX)"
mkdir -p "$CM_DIR/data/DRAW/EFFECTS"

QB=""
for c in "${QB64PE:-}" "$HOME/git/qb64pe/qb64pe" "$(command -v qb64pe 2>/dev/null)"; do [[ -x "$c" ]] && { QB=$c; break; }; done
if [[ -z "$QB" ]]; then
    skip "no QB64-PE compiler on this machine"
    rm -rf "$CM_DIR"; return 0 2>/dev/null || exit 0
fi

# QAMINE: an effect of the user's (fills the picture with one colour)
cat > "$CM_DIR/data/DRAW/EFFECTS/QAMINE.draw.bas" <<'EOF'
'$DRAW:EFFECT
'$UX:INPUT SHADE RANGE 0 255 64 1 "SHADE"
$CONSOLE:ONLY
DIM OUTPUT$, IMG&, S&
OUTPUT$ = COMMAND$(1): IF OUTPUT$ = "" THEN OUTPUT$ = "OUTPUT.PNG"
IF LEN(ENVIRON$("DRAW_INPUT")) THEN IMG& = _LOADIMAGE(ENVIRON$("DRAW_INPUT"), 32)
IF IMG& >= -1 THEN IMG& = _NEWIMAGE(32, 32, 32)
S& = VAL(ENVIRON$("DRAW_SHADE"))
_DEST IMG&
LINE (0, 0)-(_WIDTH(IMG&) - 1, _HEIGHT(IMG&) - 1), _RGBA32(S&, S&, 0, 255), BF
_SAVEIMAGE OUTPUT$, IMG&, "PNG"
SYSTEM 0
EOF

cm_line() { grep -m1 "^$1" "$CM_F" 2>/dev/null; }
cm_read() {
    read -r _ CM_OPEN CM_CUR CM_NAME CM_N _ <<< "$(cm_line 'CFX ')"
    CM_G=$(cm_line 'CFXG '); CM_ALONE=$(awk '{print $2}' <<< "$CM_G"); CM_GRP=$(cut -d' ' -f3- <<< "$CM_G")
    read -r _ CM_JOB _ CM_PV _ <<< "$(cm_line 'CFXJ ')"
    CM_S=$(cm_line 'CFXS ' | sed 's/^CFXS //')
}
cm_s() { echo "open $CM_OPEN cur $CM_CUR $CM_NAME n $CM_N alone $CM_ALONE group [$CM_GRP] job $CM_JOB pv $CM_PV status [$CM_S]"; }
cm_open() { # the command palette: type, Enter, then the dialog's first dump
    local t; rm -f "$CM_F"
    key question; wait_for 0.4 "palette"; type_text "$1"; wait_for 0.4 "filter"; key Return
    for t in $(seq 1 20); do wait_for 0.4 "dialog"; cm_read; [[ "$CM_OPEN" == 1 ]] && break; done
}
cm_wait_preview() {
    local t=0
    while (( t < $1 * 2 )); do
        hover 320 300; cm_read
        [[ "$CM_JOB" == 0 && "$CM_PV" == -1 && "$CM_S" == PREVIEW* ]] && return 0
        [[ "$CM_S" == FAILED* ]] && return 1
        sleep 0.5; t=$(( t + 1 ))
    done
    return 1
}
cm_closed() { local t; for t in $(seq 1 40); do cm_read; [[ "$CM_OPEN" != 1 ]] && return 0; wait_for 0.25 "closing"; done; return 1; }
doc_read() {
    { hover 300 250; wait_for 0.15 "render"; hover 303 251; wait_for 0.25 "render"; } >&2
    read -r _ L1 _ <<< "$(grep -m1 '^L1PX ' "$CM_DUMPF")"
    read -r _ H_CUR H_CNT _ <<< "$(grep -m1 '^HIST ' "$CM_DUMPF")"
}

CM_OLD_XDG_DATA="${XDG_DATA_HOME-__unset__}"
export XDG_DATA_HOME="$CM_DIR/data"
export DRAW_DATA_DIR="$CM_DIR/data/DRAW"
draw_quit; draw_settle; rm -f "$CM_DUMPF" "$CM_F"
DRAW_EXTRA_ARGS="--option CODE_QB64PE=$QB"
draw_launch 15; wait_for 1.0 "DRAW up"
assert_no_crash
doc_read; L1_0=$L1; H0=$H_CNT
info "layer 1 at the start: $L1_0, history $H_CUR/$H_CNT"

# -- one effect alone: FILTER > POSTERIZE --
cm_open "effect: filter > posterize"
if [[ "$CM_OPEN" == 1 && "$CM_NAME" == POSTERIZE && "$CM_ALONE" == -1 && "$CM_GRP" == FILTER ]]; then
    pass "Effect: FILTER > POSTERIZE... opens POSTERIZE alone ($(cm_s))"
else fail "POSTERIZE alone: $(cm_s)"; fi
grep -q '^CFXB EFFECT ' "$CM_F" && fail "the one-effect dialog has the effects list" || pass "no effects list in it"
cm_wait_preview 120 && pass "it previews ($CM_S)" || fail "no preview: $(cm_s)"
screenshot "code-effect-menu-alone"
key Escape; wait_for 0.5 "Esc"; cm_closed && pass "Esc closes it" || fail "Esc: still open $(cm_s)"
[[ -f "$CM_DIR/data/DRAW/EFFECTS/FX-KIT.BI" && -f "$CM_DIR/data/DRAW/EFFECTS/FX-KIT.BM" ]] \
    && cmp -s "$CM_DIR/data/DRAW/EFFECTS/FX-KIT.BM" "$DRAW_ROOT/ASSETS/EFFECTS/FX-KIT.BM" \
    && pass "FX-KIT.BI / .BM copied into <data>/EFFECTS" || fail "no FX-KIT in <data>/EFFECTS: $(ls "$CM_DIR/data/DRAW/EFFECTS" | tr '\n' ' ')"

# -- your effects: MY EFFECTS > QAMINE --
cm_open "effect: my effects > qamine"
[[ "$CM_OPEN" == 1 && "$CM_NAME" == QAMINE && "$CM_ALONE" == -1 && "$CM_GRP" == "MY EFFECTS" ]] \
    && pass "Effect: MY EFFECTS > QAMINE... opens QAMINE alone" || fail "QAMINE alone: $(cm_s)"
key Escape; wait_for 0.5 "Esc"; cm_closed || fail "Esc (QAMINE): still open $(cm_s)"

# -- the dialog for every effect still lists them all --
cm_open "code effect"
if [[ "$CM_OPEN" == 1 && "$CM_ALONE" == 0 ]] && grep -q '^CFXB EFFECT ' "$CM_F" && (( ${CM_N:-0} >= 7 )); then
    pass "CODE EFFECT...: every effect, with the list ($CM_N)"
else fail "CODE EFFECT...: $(cm_s) list $(cm_line 'CFXB EFFECT ')"; fi
screenshot "code-effect-menu-all"
key Escape; wait_for 0.5 "Esc"; cm_closed || fail "Esc (all): still open $(cm_s)"

# -- RENDER > CLOUDS (the kit): previews, OK applies it --
cm_open "effect: render > clouds"
[[ "$CM_NAME" == CLOUDS && "$CM_GRP" == RENDER ]] && pass "Effect: RENDER > CLOUDS... opens CLOUDS" || fail "CLOUDS: $(cm_s)"
if cm_wait_preview 180; then pass "CLOUDS previews ($CM_S)"; else fail "CLOUDS preview: $(cm_s)"; fi
CM_PN=$(cm_line 'CFXP ' | awk '{print $NF}')
CM_FD="$DRAW_ROOT/ASSETS/PRESETS/EFFECTS/CLOUDS"; CM_UD="$CM_DIR/data/DRAW/EFFECTS/PRESETS/CLOUDS"
CM_WANT=$(ls "$CM_FD"/*.uxp 2>/dev/null | wc -l)
if (( CM_WANT > 0 )) && [[ "$CM_PN" == "$CM_WANT" && -f "$CM_UD/.factory-copied" && -f "$CM_UD/DIFFERENCE CLOUDS.uxp" ]]; then
    pass "CLOUDS' $CM_WANT factory presets copied in and listed"
else fail "factory presets: listed [$CM_PN] want $CM_WANT; $(ls -A "$CM_UD" 2>&1 | tr '\n' ' ')"; fi
screenshot "code-effect-menu-clouds"
key Return; wait_for 0.5 "Enter = OK"; cm_closed || fail "Enter: still open $(cm_s)"
t=0; while (( t < 30 )); do doc_read; [[ "$L1" != "$L1_0" ]] && break; sleep 0.5; t=$(( t + 1 )); done
[[ "$L1" != "$L1_0" ]] && pass "CLOUDS applied: layer 1 $L1_0 -> $L1" || fail "CLOUDS: layer 1 still $L1"
(( H_CNT == H0 + 1 )) && pass "one undo step ($H0 -> $H_CNT)" || fail "history $H0 -> $H_CNT"
assert_no_crash

draw_quit; draw_settle
if [[ "$CM_OLD_XDG_DATA" == __unset__ ]]; then unset XDG_DATA_HOME; else export XDG_DATA_HOME="$CM_OLD_XDG_DATA"; fi
unset DRAW_DATA_DIR
rm -rf "$CM_DIR"
DRAW_EXTRA_ARGS=""
