#!/bin/bash
# =============================================================================
# file-open-readonly.sh — QA test: reading files DRAW cannot write
#
# Rick 2026-12-10: "QB64 runtime error 52 (Bad file name or number) in
# FILE-ANS.BM:37" while picking an editor program in /opt/Petmate - the file
# dialog previews text art (R4-45), .bin counts as text art, and Electron's
# root-owned snapshot_blob.bin / v8_context_snapshot.bin are there.
#
# QB64-PE's OPEN ... FOR BINARY opens read + write: on a file the user cannot
# write it fails (ERR 64), and the LOF after it ERR 52. Every reader now opens
# FOR BINARY ACCESS READ (a missing file checked first: ACCESS READ does not
# create one). Without the fix a read-only .ans did not open at all, and
# fifteen such errors (a folder of read-only .bin files) end DRAW.
#
# Here: art.ans and junk.bin, both chmod 444, opened from the command line
# (ANS_read_file$, the reader the file dialog's preview uses too). The runner
# fails the test on any runtime error DRAW prints or a crash report.
# QA-OS: !windows   # chmod 444 does not stop the owner writing there
#
# QA-TIMEOUT: 120
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
source "$DRAW_ROOT/QA/dock-lib.sh"

info "=== Open read-only text art ==="
[[ "$(id -u)" != 0 ]] || { skip "file-open-readonly: root writes any file"; return 0; }

RO_DIR="/tmp/draw-qa-readonly-open-$$"
mkdir -p "$RO_DIR"
python3 - "$RO_DIR/art.ans" "$RO_DIR/junk.bin" <<'PY'
import sys, random
rows = [b"\x1b[0;1;33;44mREAD ONLY" + b" " * 11, b"\x1b[0;37m" + b"=" * 20]
open(sys.argv[1], "wb").write(b"\x1b[0m" + b"\r\n".join(rows) + b"\x1b[0m\r\n")
random.seed(7)
open(sys.argv[2], "wb").write(bytes(random.randrange(256) for _ in range(4000)))
PY
chmod 444 "$RO_DIR/art.ans" "$RO_DIR/junk.bin"
trap 'chmod 755 "$RO_DIR/locked" 2>/dev/null; rm -rf -- "${RO_DIR:?}"' EXIT
[[ -w "$RO_DIR/art.ans" ]] && { skip "file-open-readonly: chmod 444 left art.ans writable here"; return 0; }

settle() { wait_for 0.5 "$1"; dk_park; dk_settle; }

# --- a read-only .ans opens as a TEXTMODE document ---
draw_quit; draw_settle; rm -f "$DK_DUMP"
DRAW_EXTRA_ARGS="$RO_DIR/art.ans"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "opened art.ans"; assert_no_crash
settle "opened"
grep -q '^TMG ' "$DK_DUMP" || { key t; settle "the Text tool"; }
read -r _ G_SLOT G_COLS G_ROWS _ <<< "$(grep -m1 '^TMG ' "$DK_DUMP")"
[[ "${G_SLOT:-0}" -gt 0 && "${G_COLS:-0}" -ge 20 ]] && pass "read-only art.ans: a TEXTMODE layer (${G_COLS}x${G_ROWS})" || fail "read-only art.ans did not open as TEXTMODE: [$(grep -m1 '^TMB ' "$DK_DUMP")] [$(grep -m1 '^TMG ' "$DK_DUMP")]"
screenshot "file-open-readonly-ans"
key Escape; settle "editing done"

# --- a read-only .bin of junk: read (not refused), and no runtime error ---
draw_quit; draw_settle; rm -f "$DK_DUMP"
DRAW_EXTRA_ARGS="$RO_DIR/junk.bin"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "opened junk.bin"; assert_no_crash
settle "opened"
[[ -f "$RO_DIR/junk.bin" && ! -w "$RO_DIR/junk.bin" && $(qa_fsize "$RO_DIR/junk.bin") == 4000 ]] && pass "junk.bin untouched (4000 bytes, still read-only)" || fail "junk.bin changed: $(ls -l "$RO_DIR/junk.bin")"
assert_no_crash

# --- a .draw in a folder nothing can be written to (its scratch file went beside it) ---
mkdir -p "$RO_DIR/locked"; cp "$DRAW_ROOT/SAMPLES/ANIMPROJECTS/farm/farm.draw" "$RO_DIR/locked/doc.draw"; chmod 444 "$RO_DIR/locked/doc.draw"; chmod 555 "$RO_DIR/locked"
draw_quit; draw_settle; rm -f "$DK_DUMP"
DRAW_EXTRA_ARGS="$RO_DIR/locked/doc.draw"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "opened doc.draw"; assert_no_crash; settle "opened"
N=$(grep -c '^LNAME ' "$DK_DUMP"); (( N > 1 )) && pass "a .draw in a read-only folder opens ($N layers)" || fail "the .draw did not open: $N layers"
screenshot "file-open-readonly-draw"
chmod 755 "$RO_DIR/locked"
assert_no_crash
