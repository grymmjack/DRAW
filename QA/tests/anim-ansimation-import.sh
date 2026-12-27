#!/bin/bash
# =============================================================================
# anim-ansimation-import.sh — QA test: ANIM > IMPORT ANSIMATION... (PLANS/ANSIMATION.md,
# AN-14; TOOLS/ANSIMATE ANSM_decode& + ANSM_cuts&, INPUT/ANS-PARSE snapshots,
# TOOLS/ANSIMATE-IO ANSMI_*, GUI/ANSIMATION ANSID_dialog%).
#
# An animated .ans comes in as a new document: one TEXTMODE layer holding a
# sheet of frames, the X-sheet holds from its timing.
#  1. paused.ans: 5 frames written the way DRAW's export writes them (frame 1
#     on a cleared screen, then only the changes, each padded with ESC[s ESC[u
#     pairs to its hold at 28800 baud / 15 fps: holds 1 2 1 3 1; frame 4 changes
#     nothing). The dialog starts on CUT AT ITS PAUSES (the file has some), 4
#     frames (frame 4 = frame 3 held longer): holds 1 2 4 1, 80 x 25.
#  2. Exported again (ANIM > EXPORT > ANSIMATION, .ans at 28800): played by an
#     independent ANSI.SYS model up to each frame's end, frame k shows the
#     source's frame k (1, 2, 3, 5).
#  3. typed.ans: no pauses - the dialog starts on EVERY TICK; at 2400 baud /
#     10 fps (24 bytes a tick) its 50 bytes are 3 frames, each a tick.
#  4. narrow.ans: SAUCE 40 x 3 - 45 A's wrap at column 40 (the stream used to
#     wrap at 80), a pause, B: 2 frames.
#
# The window is on GUI/ART-WINDOW: the frames play, a strip of them under it (a click goes there).
#
# Dumps: <dump>.artw (QA/art-window-lib.sh; ARTWX frames current per-strip), <dump>.ansimi (ANSMI frames cols rows cellH cut, ANSMIH holds),
# <dump>.ansimx (ANSMX fmt frames cols rows bytes ..., ANSMXE frame ends).
#
# QA-TIMEOUT: 200
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE ONION_SKIN=0 LIGHTBOX=0 XSHEET=0 ANSIMATION_FORMAT=ANS ANSIMATION_BAUD=28800 ANSIMATION_HIDE_CURSOR=FALSE ANSIMATION_LOOP=TRUE
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/art-window-lib.sh"

info "=== IMPORT ANSIMATION: an animated .ans as TEXTMODE frames ==="
AI_DIR="/tmp/draw-qa-ansimi-$$"
mkdir -p "$AI_DIR"
cat > "$AI_DIR/ai.py" <<'PY'
import sys
V2S = "04261537"
def screen(k):  # frame k's top 3 rows: "FRAME k" in colour k, k*2 blocks, "<" "="*k ">"
    g = [[(32, 7, 0) for c in range(20)] for r in range(3)]
    for i, ch in enumerate("FRAME %d" % k): g[0][i] = (ord(ch), k, 0)
    for i in range(k * 2): g[1][i] = (219, 14, 1)
    for i, ch in enumerate("<" + "=" * k + ">"): g[2][i] = (ord(ch), 7, 4)
    return g
def sgr(fg, bg):
    return "\x1b[0;%s3%s;4%sm" % ("1;" if fg >= 8 else "", V2S[fg & 7], V2S[bg & 7])
def draw(g):
    out = b"\x1b[1;1H"
    for r in range(3):
        last = None
        for ch, fg, bg in g[r]:
            if (fg, bg) != last: out += sgr(fg, bg).encode(); last = (fg, bg)
            out += bytes([ch])
        out += b"\x1b[0m\r\n"
    return out
def paused(path, bpt):
    holds = [1, 2, 1, 3, 1]; screens = [1, 2, 3, 3, 5]
    out = b"\x1b[0m\x1b[2J"; t = 0; prev = None
    for k, h in enumerate(holds):
        if screens[k] != prev: out += draw(screen(screens[k]))
        prev = screens[k]; t += h
        pairs = max(1, (t * bpt - len(out)) // 6)
        out += b"\x1b[s\x1b[u" * pairs
    open(path, "wb").write(out)
def narrow(path):  # 40 x 3 by SAUCE: 45 A's wrap onto row 2 at 40, a pause, B
    body = b"\x1b[0m\x1b[2J" + b"A" * 45 + b"\x1b[s\x1b[u" * 4 + b"B" + b"\x1b[s\x1b[u" * 4
    rec = bytearray(b"SAUCE00" + b" " * 121)
    rec[90:94] = len(body).to_bytes(4, "little"); rec[94] = 1; rec[95] = 1  # file size; Character / ANSi
    rec[96:98] = (40).to_bytes(2, "little"); rec[98:100] = (3).to_bytes(2, "little")  # TInfo1 x TInfo2 = 40 x 3
    rec[100:106] = bytes(6)  # TInfo3 / 4, no comments, no flags
    open(path, "wb").write(body + b"\x1a" + bytes(rec))
def typed(path):
    open(path, "wb").write(b"\x1b[2J" + b"HELLO, THIS IS TYPED IN ONE LETTER AT A TIME.")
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
def check(path, ends, want):
    data = open(path, "rb").read()
    if b"\x1a" in data: data = data[:data.index(b"\x1a")]
    ends = [int(e) for e in ends.split()]; want = [int(w) for w in want.split()]
    bad = []
    for k, e in enumerate(ends):
        scr = play(data, e); g = screen(want[k])
        for r in range(3):
            for c in range(20):
                w, s = g[r][c], scr[r][c]
                blank = lambda t: t[0] in (32, 0, 255)
                ok = (s[2] == w[2]) and ((blank(w) and blank(s)) or (s[0] == w[0] and s[1] == w[1]))
                if not ok: bad.append("f%d(%d,%d) want %s got %s" % (k + 1, c, r, w, s))
    print("OK" if not bad else " ".join(bad[:4]) + (" ... %d bad" % len(bad)))
if sys.argv[1] == "paused": paused(sys.argv[2], int(sys.argv[3]))
elif sys.argv[1] == "typed": typed(sys.argv[2])
elif sys.argv[1] == "narrow": narrow(sys.argv[2])
else: check(sys.argv[2], sys.argv[3], sys.argv[4])
PY
mkdir -p "$AI_DIR/p" "$AI_DIR/t" "$AI_DIR/n" # (one file a folder: the open dialog picks it with Home)
python3 "$AI_DIR/ai.py" paused "$AI_DIR/p/paused.ans" 192   # 28800 baud / 10 / 15 fps
python3 "$AI_DIR/ai.py" typed "$AI_DIR/t/typed.ans"
python3 "$AI_DIR/ai.py" narrow "$AI_DIR/n/narrow.ans"

AI_M="$DK_DUMP.ansimi"; AI_X="$DK_DUMP.ansimx"
settle() { wait_for 0.5 "$1"; dk_park; dk_settle; }
pal_cmd() { park_mouse; key question; wait_for 1.0 "palette"; type_text "$1"; wait_for 0.6 "filtered"; key Return; wait_for 1.2 "$1"; }
type_path() { for (( i = 0; i < 40; i++ )); do key BackSpace; done; type_text "$1"; wait_for 0.3 "typed"; key Return Return; wait_for 1.5 "$1"; }
open_ansim() { # DIR (holding the one file)
    pal_cmd "import ansimation"; wait_for 1.0 "the open dialog"
    key ctrl+l; wait_for 0.4 "the path field"; type_text "$1"; key Return; wait_for 0.8 "in $1"
    key Home; wait_for 0.3 "the file"; key Return; wait_for 1.2 "opened"; aw_wait IMPORT_ANSIMATION; settle "the window"; aw_read
}

draw_quit; draw_settle; rm -f "$DK_DUMP" "$AW_DUMPF" "$AI_M" "$AI_X"
draw_launch 15
wait_for 1.5 "launched"; assert_no_crash; settle "ready"

# --- 1: a file with pauses ---
open_ansim "$AI_DIR/p"
[[ "$(aw_v CUT) $(aw_v BAUD) $(aw_v FPS)" == "PAUSE 28800 15" ]] && pass "the window: CUT AT ITS PAUSES (the file has some), 28800 baud, 15 fps" || fail "values: $(aw_v CUT) $(aw_v BAUD) $(aw_v FPS)"
S1=$(aw_s 1)
[[ "$S1" == "4 FRAMES OF 80 X 25 CELLS, PLAYING 0.5 S" ]] && pass "summary: $S1" || fail "summary: [$S1]"
screenshot "anim-ansimation-import-dialog"
aw_box STRIP; click $(( BX + 12 )) $(( BY + BH / 2 )); wait_for 0.4 "the strip's first frame"; aw_read
[[ "$(sed -n 's/^ARTWX //p' <<< "$AW" | cut -d' ' -f1-2)" == "4 1" && "$AW_PLAY" == 0 ]] && pass "a click on the strip: frame 1, it waits there" || fail "strip: [$(grep -m1 '^ARTWX' <<< "$AW")] play $AW_PLAY"
aw_shot "frame 1"; F1=$SNAP_RESULT
aw_box STRIP; ST_PER=$(sed -n 's/^ARTWX //p' <<< "$AW" | cut -d' ' -f3); click $(( BX + 2 * (BW + 1) / (${ST_PER:-6}) + 20 )) $(( BY + BH / 2 )); wait_for 0.4 "its third"; aw_read
[[ "$(sed -n 's/^ARTWX //p' <<< "$AW" | cut -d' ' -f2)" == 3 ]] && pass "its third picture: frame 3" || fail "strip 3: [$(grep -m1 '^ARTWX' <<< "$AW")]"
aw_shot "frame 3"; assert_regions_differ "$F1" "$SNAP_RESULT" "frame 3 shows another picture than frame 1"
aw_type FPS 99; [[ "$(aw_err)" == "FPS: 1 TO 60" ]] && pass "FPS 99: it says 1 TO 60" || fail "FPS 99: [$(aw_err)]"
aw_type FPS 15
aw_click OK; settle "imported"
read -r _ M_N M_C M_R M_H M_CUT _ <<< "$(grep -m1 '^ANSMI ' "$AI_M" | tr -d '\r')"
M_HOLDS=$(grep -m1 '^ANSMIH' "$AI_M" | tr -d '\r' | cut -d' ' -f2-)
[[ "$M_N $M_C $M_R $M_H $M_CUT" == "4 80 25 16 0" && "$M_HOLDS" == "1 2 4 1" ]] && pass "imported: 4 frames of 80 x 25 (8 x 16), holds 1 2 4 1 (frame 4 = frame 3 held)" || fail "ANSMI: [$(grep -m1 '^ANSMI ' "$AI_M")] holds [$M_HOLDS]"
read -r _ A_ON A_N _ A_FW A_FH _ <<< "$(grep -m1 '^ANIM ' "$DK_DUMP")"
[[ "$A_ON $A_N $A_FW $A_FH" == "-1 4 640 400" ]] && pass "the document: 4 frames of 640 x 400 px" || fail "ANIM: [$(grep -m1 '^ANIM ' "$DK_DUMP")]"
assert_no_crash

# --- 2: exported again, played back ---
pal_cmd "export ansimation"; settle "the export dialog"
aw_wait EXPORT_ANSIMATION; aw_click OK; wait_for 1.0 "the save dialog"
type_path "$AI_DIR/out.ans"; settle "exported"
read -r _ X_FMT X_N _ <<< "$(grep -m1 '^ANSMX ' "$AI_X")"
X_ENDS=$(grep -m1 '^ANSMXE' "$AI_X" | cut -d' ' -f2-)
R=$(python3 "$AI_DIR/ai.py" check "$AI_DIR/out.ans" "$X_ENDS" "1 2 3 5")
[[ -s "$AI_DIR/out.ans" && "$X_FMT $X_N" == "ANS 4" && "$R" == OK ]] && pass "exported again: 4 frames, each played back as the source's frame 1 / 2 / 3 / 5" || fail "out.ans: [$(grep -m1 '^ANSMX ' "$AI_X")] played: $R"

# --- 3: no pauses: every tick ---
open_ansim "$AI_DIR/t"
[[ "$(aw_v CUT)" == TICK ]] && pass "typed.ans has no pauses: the dialog starts on EVERY TICK" || fail "CUT: [$(aw_v CUT)]"
aw_click BAUD_2400; aw_type FPS 10
[[ "$(aw_v BAUD) $(aw_v FPS)" == "2400 10" && "$(aw_s 1)" == "3 FRAMES "* ]] && pass "2400 baud, 10 fps: 3 frames (24 bytes a tick)" || fail "ticks: $(aw_v BAUD) $(aw_v FPS) [$(aw_s 1)]"
key Return; settle "imported"
read -r _ M_N _ <<< "$(grep -m1 '^ANSMI ' "$AI_M" | tr -d '\r')"
M_HOLDS=$(grep -m1 '^ANSMIH' "$AI_M" | tr -d '\r' | cut -d' ' -f2-)
[[ "$M_N" == 3 && "$M_HOLDS" == "1 1 1" ]] && pass "Enter imports: 3 frames, a tick each" || fail "ANSMI: [$(grep -m1 '^ANSMI ' "$AI_M")] holds [$M_HOLDS]"
assert_no_crash

# --- 4: SAUCE 40 columns: the stream wraps at 40, as the ANSI importer does (it wrapped at 80) ---
open_ansim "$AI_DIR/n"
key Return; settle "imported"
read -r _ M_N M_C M_R _ <<< "$(grep -m1 '^ANSMI ' "$AI_M" | tr -d '\r')"
[[ "$M_N $M_C $M_R" == "2 40 3" ]] && pass "narrow.ans (SAUCE 40 x 3): 2 frames of 40 x 3" || fail "ANSMI: [$(grep -m1 '^ANSMI ' "$AI_M")]"
key t; settle "the Text tool"
read -r _ CAN_W CAN_H _ <<< "$(grep -m1 '^CANVAS ' "$DK_DUMP")"; read -r _ CV_X CV_Y CV_W CV_H _ <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"
click $(( CV_X + 4 * CV_W / ${CAN_W:-1} )) $(( CV_Y + 40 * CV_H / ${CAN_H:-1} )); settle "editing"
N_ROW=$(grep -m1 '^TMR 1 ' "$DK_DUMP" | tr -d '\r' | sed 's/^[^|]*|//')
[[ "${N_ROW:0:6}" == "AAAAA." && "${N_ROW:40:6}" == "AAAAAB" ]] && pass "45 A's wrap at 40: row 2 starts AAAAA (frame 2: AAAAAB)" || fail "row 2: [${N_ROW:0:8}] [${N_ROW:40:8}]"
key Escape; settle "editing done"
assert_no_crash

rm -rf -- "${AI_DIR:?}"
