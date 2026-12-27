#!/bin/bash
# =============================================================================
# anim-ansimation-export.sh — ANIM > EXPORT > ANSIMATION (TEXTMODE)...: a
# TEXTMODE layer's frames as one stream, only what changes written
# (PLANS/ANSIMATION.md part 2; Rick 2026-12-09: "diff the previous frame
# against the current one and change only what changed ... like GIF
# optimization", "i love the idea of a .bas export ... with .cast support for
# deliberate timings").
#
# TOOLS/ANSIMATE (the encoder, unit-tested in QA/unit/ansimate-unit.bas) +
# TOOLS/ANSIMATE-IO (frames from the document) + GUI/ANSIMATION (the dialog):
#   - art.ans (80 x 6 cells, 8 x 16 px) with eight 20 x 3 frames drawn in it,
#     Create Frames from Grid (a 160 x 48 grid): 8 frames
#   - the dialog: its summary (8 frames of 20 x 3), .CAST greys BAUD, 2400
#     baud makes frames run long (named), EXPORT writes out.ans: SAUCE (ANSi
#     20 x 3) and padding (ESC[s ESC[u); every frame, played by a separate
#     ANSI player here (ANSI.SYS rules: wraps at once), shows that frame
#   - the CLI: Save As anim.draw, then --export-ansim b.cast / b.bas / b0.ans
#     (--option ANSIMATION_BAUD=0): the .cast has 9 timed events, the .bas
#     compiles, the .ans has no padding
#
# Dumps: ANIM (active count current frameW frameH), <dump>.artw (the window:
# QA/art-window-lib.sh), <dump>.ansimx (ANSMX fmt frames cols rows bytes overruns
# lastCell ice, ANSMXE the frame end offsets).
# QA-TIMEOUT: 220
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE GRID_SIZE_X=160 GRID_SIZE_Y=48 ONION_SKIN=0 LIGHTBOX=0 XSHEET=0 ANSIMATION_FORMAT=ANS ANSIMATION_BAUD=14400 ANSIMATION_HIDE_CURSOR=FALSE ANSIMATION_LOOP=TRUE
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/art-window-lib.sh"

info "=== ANSIMATION export: a TEXTMODE layer's frames, only what changes ==="
AX_DIR="/tmp/draw-qa-ansim-$$"
mkdir -p "$AX_DIR/home"
AX_QB="${QB64PE:-$HOME/git/qb64pe/qb64pe}"
# the fixture + the independent player: frame k (1-8) in its 20 x 3 block -
# "FRAME k" in VGA colour k, k*2 blocks yellow on blue, "<" "="*k ">" on red
cat > "$AX_DIR/ax.py" <<'PY'
import sys
V2S = "04261537"
def frame_cells(k):
    g = [[(32, 7, 0) for c in range(20)] for r in range(3)]
    for i, ch in enumerate("FRAME %d" % k): g[0][i] = (ord(ch), k, 0)
    for i in range(k * 2): g[1][i] = (219, 14, 1)
    for i, ch in enumerate("<" + "=" * k + ">"): g[2][i] = (ord(ch), 7, 4)
    return g
def sgr(fg, bg):
    return "\x1b[0;%s3%s;4%sm" % ("1;" if fg >= 8 else "", V2S[fg & 7], V2S[bg & 7])
def fixture(path):
    rows = [[(32, 7, 0)] * 80 for r in range(6)]
    for k in range(1, 9):
        g = frame_cells(k); c0 = ((k - 1) % 4) * 20; r0 = ((k - 1) // 4) * 3
        for r in range(3):
            for c in range(20): rows[r0 + r][c0 + c] = g[r][c]
    out = b""
    for row in rows:
        s = b""
        for ch, fg, bg in row: s += sgr(fg, bg).encode() + bytes([ch])
        out += s + b"\x1b[0m\r\n"
    open(path, "wb").write(out)
def play(data, cut):  # an ANSI.SYS screen: wraps at once, 2J clears + homes
    W, H = 80, 25
    scr = [[(32, 7, 0)] * W for r in range(H)]
    x = y = 0; fg, bg, bold, blink = 7, 0, 0, 0; i = 0; d = data[:cut]
    while i < len(d):
        b = d[i]
        if b == 27 and i + 1 < len(d) and d[i + 1] == 91:
            j = i + 2
            while j < len(d) and not (64 <= d[j] <= 126): j += 1
            if j >= len(d): break
            p = d[i + 2:j].decode("latin-1"); f = chr(d[j]); i = j + 1
            ps = [int(t) if t.isdigit() else 0 for t in p.replace("?", "").split(";")] if p else []
            n = (ps[0] if ps and ps[0] > 0 else 1)
            if f in "Hf":
                y = (ps[0] if len(ps) > 0 and ps[0] > 0 else 1) - 1; x = (ps[1] if len(ps) > 1 and ps[1] > 0 else 1) - 1
            elif f == "A": y = max(0, y - n)
            elif f == "B": y = min(H - 1, y + n)
            elif f == "C": x = min(W - 1, x + n)
            elif f == "D": x = max(0, x - n)
            elif f == "J" and ps and ps[0] == 2: scr = [[(32, 7, 0)] * W for r in range(H)]; x = y = 0
            elif f == "m":
                for v in (ps or [0]):
                    if v == 0: fg, bg, bold, blink = 7, 0, 0, 0
                    elif v == 1: bold = 1
                    elif v == 5: blink = 1
                    elif 30 <= v <= 37: fg = V2S.index(str(v - 30))
                    elif 40 <= v <= 47: bg = V2S.index(str(v - 40))
            continue
        i += 1
        if b == 13: x = 0; continue
        if b == 10: y = min(H - 1, y + 1); continue
        scr[y][x] = (b, fg | (8 if bold else 0), bg | (8 if blink else 0))
        x += 1
        if x >= W: x = 0; y = min(H - 1, y + 1)
    return scr
def check(path, ends):
    data = open(path, "rb").read()
    if b"\x1a" in data: data = data[:data.index(b"\x1a")]
    ends = [int(e) for e in ends.split()]
    bad = []
    for k, e in enumerate(ends, 1):
        scr = play(data, e); g = frame_cells(k + base)
        for r in range(3):
            for c in range(20):
                w, s = g[r][c], scr[r][c]
                blank = lambda t: t[0] in (32, 255)
                ok = (s[2] == w[2]) and ((blank(w) and blank(s)) or (s[0] == w[0] and s[1] == w[1]))
                if not ok: bad.append("f%d(%d,%d) want %s got %s" % (k, c, r, w, s))
    print("OK" if not bad else " ".join(bad[:4]) + (" ... %d bad" % len(bad)))
if sys.argv[1] == "fixture": fixture(sys.argv[2])
else: base = int(sys.argv[4]) if len(sys.argv) > 4 else 0; check(sys.argv[2], sys.argv[3])
PY
python3 "$AX_DIR/ax.py" fixture "$AX_DIR/art.ans"

AX_X="$DK_DUMP.ansimx"
settle() { wait_for 0.5 "$1"; dk_park; dk_settle; }
pal_cmd() { park_mouse; key question; wait_for 1.0 "palette"; type_text "$1"; wait_for 0.6 "filtered"; key Return; wait_for 1.2 "$1"; }
vals() { echo "$(aw_v FMT) $(aw_v BAUD) $(aw_v HIDEC) $(aw_v LOOPS)"; }

draw_quit; draw_settle; rm -f "$DK_DUMP" "$AW_DUMPF" "$AX_X"
DRAW_EXTRA_ARGS="$AX_DIR/art.ans"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "opened art.ans"; assert_no_crash
settle "opened"
grep -q '^TMHG ' "$DK_DUMP" || { key t; settle "the Text tool"; }
read -r _ HG_S HG_COLS HG_ROWS HG_CW HG_CH _ <<< "$(grep -m1 '^TMHG ' "$DK_DUMP")"
[[ "$HG_COLS $HG_ROWS $HG_CW $HG_CH" == "80 6 8 16" ]] && pass "art.ans: a TEXTMODE layer, 80 x 6 cells of 8 x 16" || fail "TMHG: [$(grep -m1 '^TMHG ' "$DK_DUMP")]"
key Escape; settle "editing done"

pal_cmd "create frames from grid"; settle "frames"
read -r _ A_ON A_N _ A_FW A_FH _ <<< "$(grep -m1 '^ANIM ' "$DK_DUMP")"
[[ "$A_ON $A_N $A_FW $A_FH" == "-1 8 160 48" ]] && pass "Create Frames from Grid: 8 frames of 160 x 48 px (20 x 3 characters)" || fail "ANIM: [$(grep -m1 '^ANIM ' "$DK_DUMP")]"

# --- the dialog ---
pal_cmd "export ansimation"; aw_wait EXPORT_ANSIMATION; settle "the window"; aw_read
[[ "$(vals)" == "ANS 14400 0 -1" ]] && pass "ANIM > EXPORT > ANSIMATION: the dialog (ANS, 14400 baud, from Settings)" || fail "values: [$(vals)]"
S1=$(aw_s 1); S2=$(aw_s 2)
[[ "$S1" == "8 FRAMES OF 20 X 3 CHARACTERS AT "* ]] && pass "summary: $S1" || fail "summary 1: [$S1]"
[[ "$S2" == *" BYTES; PLAYS "*" S AT 14400 BAUD" ]] && pass "summary: $S2" || fail "summary 2: [$S2]"
AX_FPS=$(sed -n 's/.* AT \([0-9]*\) FPS.*/\1/p' <<< "$S1")
screenshot "anim-ansimation-dialog"
aw_shot "playing"; P1=$SNAP_RESULT
# (it loops every 0.53 s: a second look can meet the same frame, so look at different places in the loop)
for i in 1 2 3 4 5 6 7 8; do wait_real 0.$(( i % 4 + 2 ))3 "it plays"; aw_shot "later"; [[ "$(magick compare -metric AE "$P1" "$SNAP_RESULT" null: 2>&1)" != 0* ]] && break; done
assert_regions_differ "$P1" "$SNAP_RESULT" "the preview plays"
aw_click PLAY; aw_shot "paused"; P1=$SNAP_RESULT; wait_real 0.9 "it waits"; aw_shot "still"; assert_regions_same "$P1" "$SNAP_RESULT" "PAUSE: it waits"
aw_click FMT_CAST
[[ "$(aw_v FMT)" == CAST && "$(aw_s 2)" == *"EXACT TIMES"* ]] && pass ".CAST: picked, the summary says exact times" || fail ".CAST: [$(vals)] [$(aw_s 2)]"
aw_click BAUD_2400 "a greyed baud"
[[ "$(aw_v BAUD)" == 14400 ]] && pass "... BAUD is greyed for .CAST (a click does nothing)" || fail "baud changed under .CAST: [$(vals)]"
aw_click FMT_ANS; aw_click BAUD_2400
S3=$(aw_s 3)
[[ "$(aw_v BAUD)" == 2400 && "$S3" == *"RUN LONG AT THIS BAUD: FRAME 1:"* ]] && pass "2400 baud: frames run long, named: ${S3:0:90}" || fail "2400: [$(vals)] [$S3]"
aw_click BAUD_14400
[[ -z "$(aw_s 3)" ]] && pass "14400 baud: none run long" || fail "14400: [$(aw_s 3)]"
aw_click OK; wait_for 1.0 "the save dialog"
for (( i = 0; i < 40; i++ )); do key BackSpace; done
type_text "$AX_DIR/out.ans"; wait_for 0.3 "typed"; key Return Return; wait_for 1.5 "exported"; settle "exported"
aw_read; [[ "$AW_ON $AW_OK" == "0 1" ]] && pass "EXPORT: the dialog closed, exported" || fail "after EXPORT: $AW_ON $AW_OK"
read -r _ X_FMT X_N X_C X_R X_B X_OV _ <<< "$(grep -m1 '^ANSMX ' "$AX_X")"
X_ENDS=$(grep -m1 '^ANSMXE' "$AX_X" | cut -d' ' -f2-)
[[ -s "$AX_DIR/out.ans" && "$X_FMT $X_N $X_C $X_R $X_OV" == "ANS 8 20 3 0" && "$(qa_fsize "$AX_DIR/out.ans")" == "$X_B" ]] && pass "out.ans written: 8 frames of 20 x 3, $X_B bytes, no overruns" || fail "out.ans: [$(grep -m1 '^ANSMX ' "$AX_X")] file $(qa_fsize "$AX_DIR/out.ans" 2>/dev/null)"
python3 - "$AX_DIR/out.ans" "$X_ENDS" "${AX_FPS:-0}" > "$AX_DIR/sauce.txt" <<'PY'
import sys
b = open(sys.argv[1], "rb").read(); e = [int(x) for x in sys.argv[2].split()]; fps = int(sys.argv[3])
s = b[-128:]
print(s[:7].decode("latin-1"), s[94], s[95], int.from_bytes(s[96:98], "little"), int.from_bytes(s[98:100], "little"),
      b.count(b"\x1b[s\x1b[u") > 0, all(abs((e[k] - (e[k - 1] if k else 0)) - 1440 / fps) <= 6 for k in range(1, len(e))) if fps else "nofps")
PY
read -r SA_ID SA_DT SA_FT SA_W SA_H SA_PAD SA_EVEN < "$AX_DIR/sauce.txt"
[[ "$SA_ID $SA_DT $SA_FT $SA_W $SA_H $SA_PAD" == "SAUCE00 1 1 20 3 True" ]] && pass "SAUCE: ANSi, 20 x 3; padded with ESC[s ESC[u" || fail "SAUCE / padding: [$(cat "$AX_DIR/sauce.txt")]"
[[ "$SA_EVEN" == True ]] && pass "each frame after the first is its hold at 14400 baud (1440 / $AX_FPS bytes, within one pad)" || fail "frame lengths at ${AX_FPS} fps: ends [$X_ENDS]"
R=$(python3 "$AX_DIR/ax.py" check "$AX_DIR/out.ans" "$X_ENDS")
[[ "$R" == OK ]] && pass "every frame, played by an ANSI.SYS player up to its end, shows that frame" || fail "played: $R"
assert_no_crash

# --- FRAMES: just a tag's (AN-13) ---
xs_line() { grep -m1 "^$1 " "$DK_DUMP" 2>/dev/null; }
xs_read() { # XS_ON XY1 XRH XTW XF[], TG_N TG_SEL TG_LIST
    { hover 300 250; wait_for 0.15 "render"; hover 305 252; wait_for 0.25 "render"; } >&2
    read -r _ _ XS_ON _ XY1 _ _ _ XRH XTW _ <<< "$(xs_line ANIMXS)"
    XF=($(xs_line ANIMXSF))
    TG_N=""; TG_SEL=""; TG_LIST=""
    read -r _ TG_N TG_SEL TG_LIST <<< "$(xs_line ANIMTG)"; TG_LIST="${TG_LIST% _}"
}
xs_hx() { echo $(( ${XF[$(( 3 * $1 - 1 ))]:-0} + ${XTW:-0} / 2 )); }
xs_hy() { echo $(( ${XY1:-0} + 1 + ${XRH:-0} / 2 )); }
wake_draw; xs_read
[[ "$XS_ON" == -1 ]] || { park_mouse; key KP_8; wait_for 0.6 "the X-sheet"; xs_read; }
click "$(xs_hx 2)" "$(xs_hy)"; wait_for 0.4 "frame 2"
with_mods shift click "$(xs_hx 4)" "$(xs_hy)"; wait_for 0.4 "shift+click frame 4"
pal_cmd "tag frames"; type_text walk; wait_for 0.3 "typed"; key Return Return; wait_for 0.8 "tagged"; xs_read
[[ "$TG_N $TG_SEL $TG_LIST" == "1 1 walk 2 4" ]] && pass "X-sheet: frames 2-4 tagged 'walk', selected" || fail "tag: [$TG_N $TG_SEL $TG_LIST] x-sheet on $XS_ON"
pal_cmd "export ansimation"; aw_wait EXPORT_ANSIMATION; settle "the window"; aw_read
[[ "$(aw_v RNG)" == TAG && "$(aw_s 1)" == "3 FRAMES OF 20 X 3 "* ]] && pass "FRAMES: the selected tag by default (3 frames)" || fail "FRAMES: [$(aw_v RNG)] [$(aw_s 1)]"
aw_click RNG_ALL
[[ "$(aw_v RNG)" == ALL && "$(aw_s 1)" == "8 FRAMES OF "* ]] && pass "FRAMES > ALL: 8 frames, measured again" || fail "ALL: [$(aw_v RNG)] [$(aw_s 1)]"
aw_click RNG_TAG
[[ "$(aw_v RNG)" == TAG && "$(aw_s 1)" == "3 FRAMES OF "* ]] && pass "FRAMES > TAG: back to 3" || fail "TAG: [$(aw_v RNG)] [$(aw_s 1)]"
screenshot "anim-ansimation-tag"
aw_click OK; wait_for 1.0 "the save dialog"
for (( i = 0; i < 40; i++ )); do key BackSpace; done
type_text "$AX_DIR/tag.ans"; wait_for 0.3 "typed"; key Return Return; wait_for 1.5 "exported"; settle "exported"
read -r _ X_FMT X_N _ <<< "$(grep -m1 '^ANSMX ' "$AX_X")"
X_ENDS=$(grep -m1 '^ANSMXE' "$AX_X" | cut -d' ' -f2-)
R=$(python3 "$AX_DIR/ax.py" check "$AX_DIR/tag.ans" "$X_ENDS" 1)
[[ -s "$AX_DIR/tag.ans" && "$X_FMT $X_N" == "ANS 3" && "$R" == OK ]] && pass "tag.ans: frames 2-4 only, each played back as that frame" || fail "tag.ans: [$(grep -m1 '^ANSMX ' "$AX_X")] played: $R"
assert_no_crash

# --- the CLI: Save As .draw, --export-ansim ---
wake_draw; key ctrl+shift+s; wait_for 1.2 "Save As"
for (( i = 0; i < 40; i++ )); do key BackSpace; done
type_text "$AX_DIR/anim.draw"; wait_for 0.3 "typed"; key Return Return; wait_for 1.8 "saved"
key Return; wait_for 0.3 "any dialog"; key Escape; wait_for 0.3 "escape"
[[ -s "$AX_DIR/anim.draw" ]] && pass "Save As anim.draw (the TEXTMODE layer + the frames)" || fail "anim.draw not written"
draw_quit; draw_settle
( cd "$DRAW_ROOT" && HOME="$AX_DIR/home" XDG_CONFIG_HOME="$AX_DIR/home/.config" APPDATA="$AX_DIR/home/.config" XDG_DATA_HOME="$AX_DIR/home/.local/share" DRAW_DATA_DIR="$AX_DIR/home/.local/share/DRAW" XDG_CACHE_HOME="$AX_DIR/home/.cache" LOCALAPPDATA="$AX_DIR/home/.cache" \
  timeout --foreground -k 5 60 "$DRAW_BIN" "$AX_DIR/anim.draw" --export-ansim "$AX_DIR/b.cast" --export-ansim "$AX_DIR/b.bas" --export-ansim "$AX_DIR/b0.ans" \
  --option ANSIMATION_BAUD=0 --option ANSIMATION_LOOP=FALSE </dev/null > "$AX_DIR/cli.txt" 2>&1 ); AX_RC=$?
[[ $AX_RC == 0 && -s "$AX_DIR/b.cast" && -s "$AX_DIR/b.bas" && -s "$AX_DIR/b0.ans" ]] && pass "--export-ansim .cast / .bas / .ans: written (exit 0)" || fail "CLI exit $AX_RC: $(tr '\n' ' ' < "$AX_DIR/cli.txt" | tail -c 300)"
CAST=$(python3 - "$AX_DIR/b.cast" "${AX_FPS:-1}" <<'PY'
import json, sys
L = open(sys.argv[1], encoding="utf-8").read().splitlines(); fps = int(sys.argv[2])
h = json.loads(L[0]); ev = [json.loads(l) for l in L[1:]]
t = [round(e[0], 4) for e in ev]
print(h["version"], h["width"], h["height"], len(ev), all(e[1] == "o" for e in ev), t == [round(k / fps, 4) for k in range(len(ev))], "█" in "".join(e[2] for e in ev))
PY
)
( cd "$DRAW_ROOT" && HOME="$AX_DIR/home" XDG_CONFIG_HOME="$AX_DIR/home/.config" APPDATA="$AX_DIR/home/.config" XDG_DATA_HOME="$AX_DIR/home/.local/share" DRAW_DATA_DIR="$AX_DIR/home/.local/share/DRAW" XDG_CACHE_HOME="$AX_DIR/home/.cache" LOCALAPPDATA="$AX_DIR/home/.cache" \
  timeout --foreground -k 5 60 "$DRAW_BIN" "$AX_DIR/anim.draw" --tag walk --export-ansim "$AX_DIR/t.cast" </dev/null > "$AX_DIR/cli2.txt" 2>&1 ); AX_RC=$?
[[ $AX_RC == 0 && "$(( $(wc -l < "$AX_DIR/t.cast") - 1 ))" == 4 ]] && grep -q 'tag walk' "$AX_DIR/cli2.txt" && pass "--tag walk --export-ansim: 3 frames (+ the end event), the report names the tag" || fail "--tag: exit $AX_RC, $(wc -l < "$AX_DIR/t.cast" 2>/dev/null) lines: $(tr '\n' ' ' < "$AX_DIR/cli2.txt" | tail -c 200)"
[[ "$CAST" == "2 80 25 9 True True True" ]] && pass ".cast: asciinema v2, 80 x 25, 9 events (8 frames + the end) a hold apart, blocks as UTF-8" || fail ".cast: [$CAST]"
grep -q $'\e\\[s\e\\[u' "$AX_DIR/b0.ans" && fail "b0.ans (BAUD 0) is padded" || pass "--option ANSIMATION_BAUD=0: the .ans has no padding"
grep -q "CONST FPS = ${AX_FPS:-x}, LOOPS = 1" "$AX_DIR/b.bas" && grep -q '^DATA 2, 3, 14, 1, 1, "DBDB"' "$AX_DIR/b.bas" \
    && pass ".bas: LOOPS = 1 (--option ANSIMATION_LOOP=FALSE), the frames as DATA runs (frame 2's blocks)" || fail ".bas: $(grep -m3 'CONST\|^DATA 2, ' "$AX_DIR/b.bas" | tr '\n' '|')"
if [[ -x "$AX_QB" ]]; then
    ( cd "$AX_DIR" && "$AX_QB" -x -w b.bas -o b.run > qb.log 2>&1 ) && [[ -x "$AX_DIR/b.run" ]] && pass "the .bas player compiles" || fail "b.bas does not compile: $(tail -3 "$AX_DIR/qb.log" | tr '\n' ' ')"
    # ... and plays: the same program on the console (each run printed, no window, no waits) - every frame's runs READ
    sed -e 's/^SCREEN 0: WIDTH .*/$CONSOLE:ONLY\nON ERROR GOTO oops/' -e '/^_TITLE /d' -e '/^LOCATE , , 0/d' -e 's/COLOR 7, 0: CLS/PRINT "PLAY"/' \
        -e '/^ *COLOR fg, bg$/d' -e 's/_PRINTSTRING (c, r), txt/PRINT "RUN"; r; c; fg; bg; txt/' -e '/_LIMIT FPS/d' -e '/_KEYHIT = 27/d' \
        -e 's/^SLEEP .*/PRINT "END": SYSTEM\noops: PRINT "ERR"; ERR; _ERRORLINE: RESUME NEXT/' <(tr -d '\r' < "$AX_DIR/b.bas") > "$AX_DIR/bc.bas"
    # ([macOS] make 3.81 compares whole seconds: a compile right after another one gave b.run
    # again, which waits in its SLEEP - 0 runs, every Mac run up to 2026-12-18)
    [[ "$(uname)" == Darwin ]] && sleep 1.1
    ( cd "$AX_DIR" && "$AX_QB" -x -w bc.bas -o bc.run > qbc.log 2>&1 && timeout --foreground -k 5 "$([[ "$(uname)" == Linux || "$(uname)" == Darwin ]] && echo 20 || echo 60)" ./bc.run </dev/null > bc.txt 2>&1 ); BC_RC=$?
    BC_ERR=$(grep -c '^ERR' "$AX_DIR/bc.txt" 2>/dev/null); BC_RUNS=$(grep -c '^RUN' "$AX_DIR/bc.txt" 2>/dev/null)
    BC_DATA=$(python3 - "$AX_DIR/b.bas" <<'PY'
import sys
L = [l for l in open(sys.argv[1]) if l.startswith("DATA ")]
n = int(L[0].split()[1]); i, runs = 1, 0
for f in range(n):
    h, r = (int(x) for x in L[i][5:].split(",")[:2]); runs += r; i += 1 + r
print(runs)
PY
)
    [[ "${BC_ERR:-1} ${BC_RUNS:-0}" == "0 $BC_DATA" ]] && grep -q '^END' "$AX_DIR/bc.txt" && grep -aq '^RUN 2  3  14  1 ' "$AX_DIR/bc.txt" \
        && pass "the .bas player plays: every frame's $BC_DATA runs READ and drawn, no error (a ' after a DATA line was data: ERR 2 on every frame)" \
        || fail "the .bas played (exit $BC_RC, $(wc -c < "$AX_DIR/bc.txt" 2>/dev/null) bytes out): ${BC_ERR:-?} errors, ${BC_RUNS:-?} of $BC_DATA runs: $(grep -m3 '^ERR\|^RUN 2 ' "$AX_DIR/bc.txt" | tr '\n' '|') $(tail -2 "$AX_DIR/qbc.log" | tr '\n' ' ')"
else
    info "qb64pe not found at $AX_QB: the .bas is not compiled"
fi

rm -rf -- "${AX_DIR:?}"
# (no relaunch: the runner starts every test on a fresh DRAW)
info "=== ANSIMATION export: done ==="
