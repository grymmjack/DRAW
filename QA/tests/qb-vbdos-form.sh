#!/bin/bash
# =============================================================================
# qb-vbdos-form.sh — QA test: Visual Basic for MS-DOS forms saved as text (.FRM) open as a
# TEXTMODE layer (TOOLS/QB-FORM QBF_page$, TOOLS/QB-GFX-IO QBGX_parse_form%,
# PLANS/QB-ARCHIVE.md). A form made here is opened and written out again as a BSAVE text
# page (--export .bsv): its cells are checked one by one against where VBDOS puts them -
# positions inside the parent's border (form, frame in a frame), Char() / QBColor()
# values, captions centred, & access keys bright white, Visible = 0 (and what is in it)
# and Timers not drawn.
#   1. the form, CR LF lines: every control kind it draws, cell by cell
#   2. the same form with LF lines only: the same page
#   3. a Visual Basic for Windows .frm ("VERSION 5.00", "Begin VB.Form"): not a VBDOS form -
#      exit 1, no file out
#   4. a file DRAW cannot read at all with --export: exit 1 at once, saying so - it once
#      waited for ever on a Load Error dialog nobody could see
# Each run is its own DRAW (a CLI run exits when done) with its own HOME / XDG folders.
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== VBDOS forms (text .FRM) as text pages ==="

TC="$(mktemp -d /tmp/draw-qa-qbfrm-XXXXXX)"
mkdir -p "$TC/home"

cat > "$TC/vf.py" <<'PY'
import sys
FORM = """Version 1.00
BEGIN Form frmQA
  BackColor    = QBColor(1)
  BorderStyle  = 2
  Caption      = "QA"
  ForeColor    = QBColor(15)
  Height       = Char(15)
  Left         = Char(5)
  Top          = Char(2)
  Width        = Char(40)
  BEGIN Label lblC
    Alignment    = 2
    BackColor    = QBColor(1)
    Caption      = "Mid"
    ForeColor    = QBColor(14)
    Height       = Char(1)
    Left         = Char(0)
    Top          = Char(0)
    Width        = Char(11)
  END
  BEGIN CommandButton cmdBig
    Caption      = "&Go"
    Height       = Char(3)
    Left         = Char(0)
    Top          = Char(10)
    Width        = Char(12)
  END
  BEGIN Frame fraA
    Caption      = "Outer"
    Height       = Char(8)
    Left         = Char(14)
    Top          = Char(1)
    Width        = Char(22)
    BEGIN Frame fraB
      Caption      = "In"
      Height       = Char(4)
      Left         = Char(1)
      Top          = Char(1)
      Width        = Char(12)
      BEGIN CheckBox chk
        Caption      = "&Yes"
        Height       = Char(1)
        Left         = Char(1)
        Top          = Char(1)
        Value        = 1
        Width        = Char(8)
      END
    END
    BEGIN ComboBox cbo
      Height       = Char(1)
      Left         = Char(13)
      Text         = "abc"
      Top          = Char(1)
      Width        = Char(7)
    END
    BEGIN HScrollBar hs
      Height       = Char(1)
      Left         = Char(0)
      Top          = Char(5)
      Width        = Char(10)
    END
  END
  BEGIN PictureBox pic
    Height       = Char(3)
    Left         = Char(0)
    Top          = Char(2)
    Visible      = 0
    Width        = Char(6)
    BEGIN Label lblHide
      Caption      = "ZZ"
      Left         = Char(0)
      Top          = Char(0)
      Width        = Char(2)
    END
  END
  BEGIN Timer tmr
    Left         = Char(30)
    Top          = Char(12)
  END
  BEGIN TextBox txt
    BorderStyle  = 1
    Height       = Char(3)
    Left         = Char(0)
    Text         = "hi"
    Top          = Char(6)
    Width        = Char(10)
  END
END
"""
cmd, d = sys.argv[1], sys.argv[2]
if cmd == "make":
    open(f"{d}/qa.frm", "wb").write(FORM.replace("\n", "\r\n").encode())
    open(f"{d}/lf.frm", "wb").write(FORM.encode())
    open(f"{d}/vb5.frm", "wb").write(b'VERSION 5.00\r\nBegin VB.Form Form1\r\n   Caption = "x"\r\nEnd\r\n')
    open(f"{d}/junk.xyz", "wb").write(b"hello, not a picture\r\n" * 3)
    sys.exit()
b = open(sys.argv[3], "rb").read()
if len(b) != 7 + 4000 or b[0] != 0xFD or b[1:5] != b"\x00\xB8\x00\x00": print("not an 80 x 25 text page:", len(b)); sys.exit()
cell = lambda x, y: (b[7 + (y * 80 + x) * 2], b[8 + (y * 80 + x) * 2])
F, W = 0x1F, 0x70   # the form: white on blue; controls' default: black on grey
WANT = [  # x, y, character, attribute, what
    (0, 0, " ", 7, "round the form: spaces on 7"), (45, 10, " ", 7, "right of the form"),
    (5, 2, 218, F, "the form's top left (BorderStyle 2: single)"), (44, 16, 217, F, "its bottom right: Height 15"),
    (23, 2, " ", F, "the caption, centred"), (24, 2, "Q", F, "..."), (25, 2, "A", F, "..."), (26, 2, " ", F, "..."), (27, 2, 196, F, "... the border after it"),
    (10, 3, "M", 0x1E, "a label inside the border, Alignment 2 (centred), its own colours"),
    (6, 13, 218, W, "a button 3 high: a box"), (17, 15, 217, W, "..."), (11, 14, "G", 0x7F, "its caption centred, the access key bright white"), (12, 14, "o", W, "..."),
    (20, 4, 218, W, "a frame"), (22, 4, "O", W, "its caption in its top line"), (41, 11, 217, W, "its bottom right"),
    (22, 6, 218, W, "a frame in the frame: Left / Top inside the outer one's border"), (33, 9, 217, W, "..."),
    (24, 8, "[", W, "a check box in it, in turn inside its border"), (25, 8, "X", W, "Value 1: checked"), (28, 8, "Y", 0x7F, "its access key"),
    (34, 6, "a", W, "a combo box: its text"), (40, 6, 25, W, "... and its arrow"),
    (21, 10, 27, W, "a scroll bar: arrow"), (22, 10, 219, W, "thumb"), (23, 10, 176, W, "track"), (30, 10, 26, W, "arrow"),
    (6, 5, " ", F, "Visible = 0: not drawn"), (7, 6, " ", F, "... nor what is in it"), (36, 15, " ", F, "a timer: not drawn"),
    (6, 9, 218, W, "a text box 3 high: a box"), (7, 10, "h", W, "its text"),
]
bad = []
for x, y, c, a, what in WANT:
    c = ord(c) if isinstance(c, str) else c
    if cell(x, y) != (c, a): bad.append(f"{what} at {x},{y}: {cell(x, y)} not {(c, a)}")
print(len(bad), "; ".join(bad[:3]) if bad else "True")
PY
python3 "$TC/vf.py" make "$TC"

run() { local t=$1; shift; ( cd "$DRAW_ROOT"; mkdir -p "$TC/home/$t"; HOME="$TC/home/$t" XDG_CONFIG_HOME="$TC/home/$t/.config" APPDATA="$TC/home/$t/.config" XDG_DATA_HOME="$TC/home/$t/.local/share" DRAW_DATA_DIR="$TC/home/$t/.local/share/DRAW" \
        XDG_CACHE_HOME="$TC/home/$t/.cache" LOCALAPPDATA="$TC/home/$t/.cache" timeout --foreground -k 5 120 "$DRAW_BIN" "$@" </dev/null >"$TC/$t.out" 2>&1; echo $? > "$TC/$t.rc" ); }
rc() { cat "$TC/$1.rc" 2>/dev/null; }
want() { local t=$1 r; shift; r=$(python3 "$TC/vf.py" "$@" 2>&1 | tail -1); [[ "$(rc "$t")" == 0 && "$r" == "0 True" ]] && pass "$MSG" || fail "$MSG: exit $(rc "$t"), check '$r', console: $(grep -v '^$' "$TC/$t.out" | tail -1)"; }

run qa "$TC/qa.frm" --export "$TC/qa.bsv" &
run lf "$TC/lf.frm" --export "$TC/lf.bsv" &
run vb5 "$TC/vb5.frm" --export "$TC/vb5.bsv" &
S=$SECONDS; run junk "$TC/junk.xyz" --export "$TC/junk.png"; JT=$((SECONDS - S))
wait

MSG="a VBDOS form: every control where VBDOS puts it, cell by cell"; want qa check "$TC" "$TC/qa.bsv"
MSG="... its lines ending in LF only: the same"; want lf check "$TC" "$TC/lf.bsv"
[[ "$(rc vb5)" == 1 && ! -e "$TC/vb5.bsv" ]] && pass "a Visual Basic for Windows .frm: not a VBDOS form, not opened" || fail "vb5.frm: exit $(rc vb5), $(grep -v '^$' "$TC/vb5.out" | tail -1)"
[[ "$(rc junk)" == 1 && ! -e "$TC/junk.png" && $JT -lt 60 ]] && grep -qi "open" "$TC/junk.out" && pass "--export of a file DRAW cannot read: exit 1 in ${JT}s, saying so (no Load Error dialog)" || fail "junk.xyz: exit $(rc junk) after ${JT}s, $(grep -v '^$' "$TC/junk.out" | tail -1)"
assert_no_crash
rm -rf "$TC"
