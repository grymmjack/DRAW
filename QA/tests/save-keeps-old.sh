#!/bin/bash
# =============================================================================
# save-keeps-old.sh - QA test: a save that does not finish leaves the file that was there
#   (2026-12-29: DRW_save deleted the old .draw first; DRAW closed in the seconds a big
#   sheet takes = the drawing was gone)
#   1. DRAW killed half-way through a save: the old file, byte for byte
#   2. [Linux] a full disk: the same, exit 1 and FAILED on the console, no leftovers
#   3. a folder that takes no new file: SAVE FAILED, the picture stays unsaved; then it saves
#   4. a save that works leaves no temporary file and keeps the file's rights
#   (DRW_save, DRW_embed_to%, native/file_replace.h; unit DEV/file-ops/replace-unit.cpp)
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt
# QA-LAUNCH: self
# QA-OS: !windows   # chmod 555 does not make a folder read-only there
# QA-TIMEOUT: 200
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"; source "$DRAW_ROOT/QA/vector-lib.sh"; source "$DRAW_ROOT/QA/box-lib.sh"
info "=== A save keeps the old file until the new one is whole ==="
SK="$(mktemp -d /tmp/draw-qa-keep-XXXXXX)"; mkdir -p "$SK/kill" "$SK/ro" "$SK/home"
BIG="$DRAW_ROOT/SAMPLES/CODE-LAYERS/BALLDROP-DEMO.draw"
sum() { cksum < "$1"; }

info "--- killed half-way ---"
cp "$BIG" "$SK/kill/doc.draw"; A="$(sum "$SK/kill/doc.draw")"
( cd "$DRAW_ROOT" && XDG_CONFIG_HOME="$SK/home/c" APPDATA="$SK/home/c" XDG_DATA_HOME="$SK/home/d" XDG_CACHE_HOME="$SK/home/h" LOCALAPPDATA="$SK/home/h" exec "$DRAW_BIN" --config "$DRAW_ROOT/QA/DRAW.qa.cfg" "$BIG" --export "$SK/kill/doc.draw" ) </dev/null >"$SK/kill.txt" 2>&1 &
P=$!; HIT=0
for i in $(seq 1 1500); do [[ -e "$SK/kill/doc.draw.tmp.png" ]] && { HIT=1; break; }; sleep 0.02; done
sleep 0.1; kill -9 $P 2>/dev/null; wait $P 2>/dev/null
[[ $HIT == 1 && -e "$SK/kill/doc.draw.tmp.png" ]] && pass "it was killed while it wrote" || fail "never seen writing: $(tail -2 "$SK/kill.txt")"
[[ "$(sum "$SK/kill/doc.draw")" == "$A" ]] && pass "the old file is as it was" || fail "the old file is not the same"

if [[ "$(uname)" == Linux ]] && unshare -rm true 2>/dev/null; then
    info "--- a full disk ---"
    mkdir "$SK/full"
    R="$(cd "$DRAW_ROOT" && XDG_CONFIG_HOME="$SK/home/c2" APPDATA="$SK/home/c2" XDG_DATA_HOME="$SK/home/d2" XDG_CACHE_HOME="$SK/home/h2" LOCALAPPDATA="$SK/home/h2" timeout 60 unshare -rm bash -c '
        mount -t tmpfs -o size=40m x "$1"; cp "$2" "$1/doc.draw"
        "$3" --config "$4" "$2" --export "$1/doc.draw" </dev/null 2>&1 | grep -a FAILED; echo "RC ${PIPESTATUS[0]}"
        cmp -s "$2" "$1/doc.draw" && echo SAME; ls -A "$1" | wc -l' _ "$SK/full" "$BIG" "$DRAW_BIN" "$DRAW_ROOT/QA/DRAW.qa.cfg" | tr '\n' ' ')"
    [[ "$R" == *FAILED*"RC 1 SAME 1 " ]] && pass "full disk: said, the old file kept, nothing left over" || fail "full disk: $R"
fi

info "--- a folder that takes no new file ---"
vx_run plain "${VX_NEW[@]}" --export "$SK/ro/doc.draw"; chmod 640 "$SK/ro/doc.draw"; A="$(sum "$SK/ro/doc.draw")"
DRAW_EXTRA_ARGS="$SK/ro/doc.draw"
draw_launch 15; wait_for 1.0 "launched"; assert_no_crash; dk_begin
dirty() { dk_settle; grep -m1 '^CANVAS ' "$DK_DUMP" | cut -d' ' -f5; }
canvas_focus b; drag $(( CANVAS_CX - 20 )) $CANVAS_CY $(( CANVAS_CX + 20 )) $CANVAS_CY; wait_for 0.4 "a stroke"
[[ "$(dirty)" == -1 ]] && pass "unsaved" || fail "the stroke did not count: $(grep -m1 '^CANVAS ' "$DK_DUMP")"
chmod 555 "$SK/ro"
key ctrl+s; bx_wait "*[Ff][Aa][Ii][Ll]*"; screenshot save-keeps-old-failed
[[ "$(bx_v BOXT)" == *"still there"* ]] && pass "it says the file before is still there" || fail "the box: $(bx_v BOXT)"
key Escape; bx_gone
[[ "$(dirty)" == -1 ]] && pass "still unsaved" || fail "marked as saved"
[[ "$(sum "$SK/ro/doc.draw")" == "$A" ]] && pass "the old file is as it was" || fail "the old file is not the same"
chmod 755 "$SK/ro"
key ctrl+s; for i in $(seq 1 60); do sleep 0.25; [[ "$(dirty)" == 0 ]] && break; done
[[ "$(dirty)" == 0 && "$(sum "$SK/ro/doc.draw")" != "$A" ]] && pass "then it saves" || fail "it did not save"
[[ "$(ls -A "$SK/ro")" == doc.draw ]] && pass "no temporary file left" || fail "left over: $(ls -A "$SK/ro" | tr '\n' ' ')"
[[ "$(ls -l "$SK/ro/doc.draw" | cut -c1-10)" == "-rw-r-----" ]] && pass "the file's rights are kept" || fail "rights: $(ls -l "$SK/ro/doc.draw" | cut -c1-10)"
assert_no_crash
draw_quit; draw_settle; DRAW_EXTRA_ARGS=""
rm -rf "$SK"; vx_done
