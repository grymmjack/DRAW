#!/bin/bash
# =============================================================================
# retro-roundtrip.sh — QA test: DRAW's retro exports, shown by the real machines.
#
# Runs retro-lab's round trip (github.com/grymmjack/retro-lab, bin/retro-roundtrip)
# with this build: DRAW exports a test picture, the machine's own software shows it in
# an emulator on a private Xvfb, and the emulator's frame must match DRAW's picture
# pixel for pixel (palette-mapped):
#   amiga-lbm  .lbm 16 colours -> A1200, Workbench 3.1 MultiView (Amiberry)
#   dos-lbm    .lbm 256 colours -> VPIC 6.1 in DOSBox-X
#   dos-pbm    .bbm (PBM) -> VPIC 6.1
#   dos-gif    .gif -> VPIC 6.1
#   c64-seq    PETSCII .seq (DRAW opens + exports it) -> printed by a C64 BASIC program (VICE)
# Each target is skipped, not failed, when its emulator / ROMs / program are not on this
# machine; the whole test is skipped without retro-lab (RETRO_LAB, default ~/git/retro-lab)
# or its data folder (RETRO_ROOT, default ~/retro). retro-lab runs DRAW with its own XDG
# folders: no DRAW.cfg is touched.
#
# QA-OS: linux   # the lab's emulators are Linux installs (apt / Flatpak / local builds)
# QA-TIMEOUT: 600
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== retro round trip: DRAW exports on the real machines ==="

RL="${RETRO_LAB:-$HOME/git/retro-lab}"
RR="${RETRO_ROOT:-$HOME/retro}"
if [[ ! -x "$RL/bin/retro-roundtrip" || ! -d "$RR" ]]; then
    skip "retro-roundtrip: no retro-lab at $RL or no $RR on this machine"
    return 0
fi
command -v uv >/dev/null || { skip "retro-roundtrip: no uv (it runs the lab's Python)"; return 0; }

RT_OUT="$(mktemp -d /tmp/draw-qa-retro-XXXXXX)"
RT_BAD=0
# needs: what a target uses, so a machine without it skips that target
needs() {
    case $1 in
        amiga-lbm) flatpak info --user com.blitterstudio.amiberry >/dev/null 2>&1 && [[ -f "$RR/disks/amiga/workbench/amiga-os-310-workbench.adf" ]] && command -v xdftool >/dev/null ;;
        dos-*) flatpak info --user com.dosbox_x.DOSBox-X >/dev/null 2>&1 && [[ -f "$RR/programs/dos/vpic61/vpic.exe" ]] ;;
        c64-seq) command -v x64sc >/dev/null && command -v petcat >/dev/null && [[ -f "$RR/roms/cbm/c-64-kernal.rom" ]] ;;
        *) return 1 ;;
    esac
}
for t in $("$RL/bin/retro-roundtrip" --list | awk '{print $1}'); do
    if ! needs "$t"; then skip "$t: its emulator / ROMs / program are not on this machine"; continue; fi
    RETRO_ROOT="$RR" DRAW_BIN="$DRAW_BIN" timeout --foreground -k 10 240 "$RL/bin/retro-roundtrip" "$t" --out "$RT_OUT/$t" \
        </dev/null >"$RT_OUT/$t.log" 2>&1
    RC=$?
    R=$(grep -m1 -E 'pixels differ|FAIL|never showed|export failed|did not export' "$RT_OUT/$t/result.txt" 2>/dev/null | tail -1)
    case $RC in
        0) pass "$t: $R" ;;
        1) fail "$t: $R (see $RT_OUT/$t/diff.png)"; RT_BAD=$(( RT_BAD + 1 )) ;;
        *) fail "$t could not run (exit $RC): $(tail -2 "$RT_OUT/$t.log" | tr '\n' '|')"; RT_BAD=$(( RT_BAD + 1 )) ;;
    esac
done
assert_no_crash
# results kept on a failure (diff.png marks wrong pixels red); gone when all passed
if (( RT_BAD > 0 )); then info "round-trip results kept: $RT_OUT"; else rm -rf "$RT_OUT"; fi
# (no relaunch: the runner starts every test on a fresh DRAW)
