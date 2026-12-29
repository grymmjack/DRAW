#!/bin/bash
# =============================================================================
# code-effects-shipped.sh — QA test: every effect shipped in ASSETS/EFFECTS/<FOLDER>/
# (FILTER, RENDER, SHAPE, TEXTURE - the code-effect replacements of the native WIP
# effects, Rick 2026-12-15) builds, runs and has its factory presets.
#
#  1. each NAME.draw.bas, on a copy of ASSETS/EFFECTS (the kit beside it), compiled
#     (4 at a time) and run the way DRAW runs an effect: DRAW_INPUT a 320 x 200 picture
#     (shapes on a see-through background), DRAW_PREVIEW 0, FG / BG set - exit 0, a
#     PNG of the same size, not the same pixels as the input, in under 3 s
#  2. its form (DEV/code-layers/form-values) names the effect (form id = file name)
#     and a factory presets folder ASSETS/PRESETS/EFFECTS/<ID> exists with presets
#     whose every key is one of the form's
#  3. in DRAW: EFFECTS > TEXTURE > WOOD... and SHAPE > GLASS... (command palette)
#     preview and apply on the picture above opened: one undo step each, WOOD fills
#     the see-through corners (L1PX)
#
# FX_ONLY="WOOD FIRE" limits part 1 to those; FS_SHEET_COPY=PATH keeps a contact sheet of part 1. The compiler: QB64-PE at
# ~/git/qb64pe/qb64pe (else on PATH); skipped without one.
#
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
info "=== Code effects: every shipped effect builds, runs, has presets ==="
FS_DUMPF="$DRAW_ROOT/QA/.dock-dump.txt"
FS_F="$FS_DUMPF.codefx"
FS_DIR="$(mktemp -d /tmp/draw-qa-fxship-XXXXXX)"
mkdir -p "$FS_DIR/data/DRAW" "$FS_DIR/bin" "$FS_DIR/out"
cp -r "$DRAW_ROOT/ASSETS/EFFECTS" "$FS_DIR/fx"
FS_FACTORY="$DRAW_ROOT/ASSETS/PRESETS/EFFECTS"
FS_FV="$DRAW_ROOT/DEV/code-layers/form-values"

QB=""
for c in "${QB64PE:-}" "$HOME/git/qb64pe/qb64pe" "$(command -v qb64pe 2>/dev/null)"; do [[ -x "$c" ]] && { QB=$c; break; }; done
MAGICK=$(command -v magick || command -v convert)
if [[ -z "$QB" || -z "$MAGICK" ]]; then
    skip "no QB64-PE compiler / ImageMagick on this machine"
    rm -rf "$FS_DIR"; return 0 2>/dev/null || exit 0
fi

# the input: a disc, a bar and a star-ish polygon on see-through, 320 x 200
FS_IN="$FS_DIR/in.png"
"$MAGICK" -size 320x200 xc:none -fill '#C03030' -draw 'circle 90,90 90,40' \
    -fill '#30A050' -draw 'roundrectangle 170,50 290,130 12,12' \
    -fill '#E0B020' -draw 'polygon 30,170 160,140 300,175 290,190 40,190' "$FS_IN"

# -- 1. build + run every effect --
mapfile -t FS_ALL < <(cd "$FS_DIR/fx" && ls */*.draw.bas | sort)
FS_LIST=()
for f in "${FS_ALL[@]}"; do
    n=$(basename "$f" .draw.bas)
    if [[ -n "${FX_ONLY:-}" && " $FX_ONLY " != *" $n "* ]]; then continue; fi
    FS_LIST+=("$f")
done
info "${#FS_LIST[@]} effects to build"
fs_build() { # REL - compile one effect in its folder (the kit is ../FX-KIT.*)
    local d n; d=$(dirname "$1"); n=$(basename "$1" .draw.bas)
    ( cd "$FS_DIR/fx/$d" && timeout -k 5 600 "$QB" -w -x -o "$FS_DIR/bin/$n" "$n.draw.bas" >"$FS_DIR/bin/$n.log" 2>&1 )
}
export -f fs_build; export FS_DIR QB
# [macOS] one at a time, a second apart: QB64-PE gives back the program before when two compiles end and
# start in the same second (#848, DEV/UPSTREAM.md) - TERRAIN was another effect, 2026-12-29
if [[ "$(uname)" == Darwin ]]; then for f in "${FS_LIST[@]}"; do fs_build "$f"; sleep 1.1; done
else printf '%s\n' "${FS_LIST[@]}" | xargs -P 4 -I{} bash -c 'fs_build "$@"' _ {}; fi

for f in "${FS_LIST[@]}"; do
    n=$(basename "$f" .draw.bas)
    if [[ ! -x "$FS_DIR/bin/$n" ]]; then
        fail "$f: does not compile: $(grep -m3 -iE 'error|in line' "$FS_DIR/bin/$n.log" | tr '\n' ' ')"; continue
    fi
    grep -q "warning: Unused" "$FS_DIR/bin/$n.log" && fail "$f: unused variables: $(grep -m2 'Unused' "$FS_DIR/bin/$n.log" | tr '\n' ' ')"
    out="$FS_DIR/out/$n.png"
    t0=$(date +%s.%N)
    env -u DISPLAY DRAW_INPUT="$FS_IN" DRAW_PREVIEW=0 DRAW_DO_CW=320 DRAW_DO_CH=200 \
        DRAW_DO_FG=4294967295 DRAW_DO_BG=4278190080 \
        timeout -k 5 30 "$FS_DIR/bin/$n" "$out" </dev/null >"$FS_DIR/out/$n.txt" 2>&1
    rc=$?
    secs=$(echo "$(date +%s.%N) - $t0" | bc)
    if [[ $rc != 0 || ! -f "$out" ]]; then fail "$f: run exit $rc, no picture: $(head -c 200 "$FS_DIR/out/$n.txt")"; continue; fi
    sz=$("$MAGICK" identify -format '%w %h' "$out" 2>/dev/null)
    diffpx=$("$MAGICK" compare -metric AE "$FS_IN" "$out" null: 2>&1 | cut -d' ' -f1)
    if [[ "$sz" == "320 200" ]] && (( ${diffpx%.*} > 0 )) && (( $(echo "$secs < 3" | bc) )); then
        pass "$f: runs (${secs:0:4} s, $diffpx pixels changed)"
    else fail "$f: size [$sz] changed [$diffpx] time ${secs:0:4} s"; fi
done
# ANTI-ALIAS off (DRAW_ANTIALIAS=0): fewer colors than with it; not said = as with it on
for n in GRID HALFTONE; do
    [[ -x "$FS_DIR/bin/$n" ]] || continue
    for a in on:1 off:0; do
        env -u DISPLAY DRAW_INPUT="$FS_IN" DRAW_DO_FG=4294967295 DRAW_DO_BG=4278190080 DRAW_KIND=HEX DRAW_ANGLE=20 DRAW_ANTIALIAS="${a#*:}" timeout -k 5 30 "$FS_DIR/bin/$n" "$FS_DIR/aa-${a%:*}.png" </dev/null >/dev/null 2>&1
    done
    env -u DISPLAY DRAW_INPUT="$FS_IN" DRAW_DO_FG=4294967295 DRAW_DO_BG=4278190080 DRAW_KIND=HEX DRAW_ANGLE=20 timeout -k 5 30 "$FS_DIR/bin/$n" "$FS_DIR/aa-none.png" </dev/null >/dev/null 2>&1
    on=$("$MAGICK" identify -format '%k' "$FS_DIR/aa-on.png"); off=$("$MAGICK" identify -format '%k' "$FS_DIR/aa-off.png"); same=$("$MAGICK" compare -metric AE "$FS_DIR/aa-on.png" "$FS_DIR/aa-none.png" null: 2>&1 | cut -d' ' -f1)
    (( on > off )) && [[ "$same" == 0 ]] && pass "$n: ANTI-ALIAS on $on colors, off $off; not said = on" || fail "$n: ANTI-ALIAS on $on colors, off $off, not said differs in $same"
done
# ... and three that got the box later (2026-12-29): not said = off, as older pictures were
for n in TERRAIN STONE-WALL DIAMOND-PLATE; do
    [[ -x "$FS_DIR/bin/$n" ]] || continue
    for a in 1 0; do env -u DISPLAY DRAW_INPUT="$FS_IN" DRAW_ANTIALIAS=$a timeout -k 5 30 "$FS_DIR/bin/$n" "$FS_DIR/aa-$a.png" </dev/null >/dev/null 2>&1; done
    env -u DISPLAY DRAW_INPUT="$FS_IN" timeout -k 5 30 "$FS_DIR/bin/$n" "$FS_DIR/aa-none.png" </dev/null >/dev/null 2>&1
    on=$("$MAGICK" compare -metric AE "$FS_DIR/aa-1.png" "$FS_DIR/aa-none.png" null: 2>&1 | cut -d' ' -f1); off=$("$MAGICK" compare -metric AE "$FS_DIR/aa-0.png" "$FS_DIR/aa-none.png" null: 2>&1 | cut -d' ' -f1)
    [[ "$off" == 0 && "$on" != 0 ]] && pass "$n: ANTI-ALIAS changes the edges; not said = off" || fail "$n: ANTI-ALIAS on differs in [$on], off in [$off]"
done
FS_SHEET="$FS_DIR/sheet.png"
( cd "$FS_DIR/out" && ls *.png >/dev/null 2>&1 && "$MAGICK" montage -background '#404040' -label '%t' *.png -geometry +2+2 -tile 6x "$FS_SHEET" 2>/dev/null ) || true; [[ -n "${FS_SHEET_COPY:-}" && -f "$FS_SHEET" ]] && cp "$FS_SHEET" "$FS_SHEET_COPY"

# -- 2. forms + factory presets --
if [[ -x "$FS_FV" ]]; then
    for f in "${FS_ALL[@]}"; do
        n=$(basename "$f" .draw.bas)
        fv=$("$FS_FV" "$DRAW_ROOT/ASSETS/EFFECTS/$f" 2>&1)
        fid=$(sed -n '1s/^# FORM //p' <<< "$fv")
        [[ "$fid" == "$n" ]] || { fail "$f: form id [$fid] (want $n): $(head -c 160 <<< "$fv")"; continue; }
        keys=$(sed -n '2,$s/=.*//p' <<< "$fv" | tr '\n' ' ')
        pd="$FS_FACTORY/$n"
        if [[ "$f" == FILTER/* ]]; then continue; fi # (the first four came before factory presets)
        cnt=$(ls "$pd"/*.uxp 2>/dev/null | wc -l)
        bad=""
        for p in "$pd"/*.uxp; do
            [[ -f "$p" ]] || continue
            for k in $(grep -v '^;' "$p" | sed -n 's/=.*//p'); do [[ " $keys " == *" $k "* ]] || bad="$bad $(basename "$p"):$k"; done
        done
        (( cnt >= 4 )) && [[ -z "$bad" ]] && pass "$f: form $fid, $cnt factory presets" || fail "$f: presets $cnt in $pd, keys not in the form:$bad"
    done
else skip "no DEV/code-layers/form-values (presets.py builds it) - forms not checked"; fi

# -- 3. two of them in DRAW --
fs_line() { grep -m1 "^$1" "$FS_F" 2>/dev/null; }
fs_read() {
    read -r _ FS_OPEN _ FS_NAME _ <<< "$(fs_line 'CFX ')"
    read -r _ FS_JOB _ FS_PV _ <<< "$(fs_line 'CFXJ ')"
    FS_S=$(fs_line 'CFXS ' | sed 's/^CFXS //')
}
fs_open() {
    local t; rm -f "$FS_F"
    key question; wait_for 0.4 "palette"; type_text "$1"; wait_for 0.4 "filter"; key Return
    for t in $(seq 1 20); do wait_for 0.4 "dialog"; fs_read; [[ "$FS_OPEN" == 1 ]] && break; done
}
fs_closed() { local t; for t in $(seq 1 40); do fs_read; [[ "$FS_OPEN" != 1 ]] && return 0; wait_for 0.25 "closing"; done; return 1; }
doc_read() {
    { hover 300 250; wait_for 0.15 "render"; hover 303 251; wait_for 0.25 "render"; } >&2
    read -r _ L1 _ <<< "$(grep -m1 '^L1PX ' "$FS_DUMPF")"
    read -r _ H_CUR H_CNT _ <<< "$(grep -m1 '^HIST ' "$FS_DUMPF")"
}
fs_apply() { # PALETTE-TEXT NAME [corners] - corners: L1PX (layer 1's top corners) must change
    local t
    doc_read; local l0=$L1 h0=$H_CNT
    fs_open "$1"
    [[ "$FS_OPEN" == 1 && "$FS_NAME" == "$2" ]] || { fail "$2: no dialog ($FS_OPEN $FS_NAME)"; key Escape; return; }
    t=0; while (( t < 360 )); do hover 320 300; fs_read; [[ "$FS_JOB" == 0 && "$FS_PV" == -1 && "$FS_S" == PREVIEW* ]] && break; [[ "$FS_S" == FAILED* ]] && break; sleep 0.5; t=$(( t + 1 )); done
    [[ "$FS_S" == PREVIEW* ]] && pass "$2 previews in DRAW ($FS_S)" || fail "$2 preview: [$FS_S]"
    screenshot "code-effects-shipped-$2"
    key Return; wait_for 0.5 "OK"; fs_closed || fail "$2: still open"
    t=0; while (( t < 30 )); do doc_read; (( H_CNT > h0 )) && { [[ -z "${3:-}" || "$L1" != "$l0" ]] && break; }; sleep 0.5; t=$(( t + 1 )); done
    if (( H_CNT == h0 + 1 )) && [[ -z "${3:-}" || "$L1" != "$l0" ]]; then pass "$2 applied: one undo step (layer 1 corners $l0 -> $L1)"
    else fail "$2 apply: layer 1 $l0 -> $L1, history $h0 -> $H_CNT"; fi
}

FS_OLD_XDG_DATA="${XDG_DATA_HOME-__unset__}"
export XDG_DATA_HOME="$FS_DIR/data"
export DRAW_DATA_DIR="$FS_DIR/data/DRAW"
draw_quit; draw_settle; rm -f "$FS_DUMPF" "$FS_F"
DRAW_EXTRA_ARGS="--option CODE_QB64PE=$QB $FS_IN"
draw_launch 15; wait_for 1.5 "DRAW up"
assert_no_crash
fs_apply "effect: texture > wood" WOOD corners
fs_apply "effect: shape > glass" GLASS
assert_no_crash

draw_quit; draw_settle
if [[ "$FS_OLD_XDG_DATA" == __unset__ ]]; then unset XDG_DATA_HOME; else export XDG_DATA_HOME="$FS_OLD_XDG_DATA"; fi
unset DRAW_DATA_DIR
rm -rf "$FS_DIR"
DRAW_EXTRA_ARGS=""
