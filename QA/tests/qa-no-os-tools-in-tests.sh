#!/bin/bash
# =============================================================================
# qa-no-os-tools-in-tests.sh — source guard: DRAW's QA tests and libraries never
# call an OS input / window tool directly (xdotool today; cliclick, AutoHotkey…
# on other platforms). Everything goes through the harness's driver - raw_move,
# raw_button, raw_key, raw_seq, raw_move_in_window, app_window_title - so the
# same tests can run on macOS and Windows drivers (PLANS/_/QA-HARNESS-CROSS-
# PLATFORM-PLAN.md). Comments may mention the tools. cli-smoke.sh is a
# standalone Linux CLI check outside the harness and is exempt, and so are the
# tests that say `# QA-OS: linux`: they never run anywhere else.
# =============================================================================
info "=== No OS tools in tests ==="
hits=$(grep -nE '\b(xdotool|xwininfo|xprop|wmctrl|cliclick)\b' $(grep -LE '^# QA-OS: linux( +#.*)?$' "$DRAW_ROOT"/QA/tests/*.sh) "$DRAW_ROOT"/QA/*-lib.sh 2>/dev/null \
       | grep -vE '^[^:]+:[0-9]+:\s*#' | grep -v 'qa-no-os-tools-in-tests.sh' | grep -vE '#.*\b(xdotool|xwininfo|xprop|wmctrl|cliclick)\b' )
if [[ -z "$hits" ]]; then
    pass "no test or QA library calls an OS input / window tool directly"
else
    fail "OS tool calls outside the driver: $(head -3 <<< "$hits" | tr '\n' ' ')"
fi
# GNU-only tool flags: `stat -c` is GNU (macOS's stat takes -f, and GNU's -f means
# "file system") - qa_fsize / qa_mtime (harness core) work on every OS
hits=$(grep -nE '\bstat -c' "$DRAW_ROOT"/QA/tests/*.sh "$DRAW_ROOT"/QA/*-lib.sh 2>/dev/null \
       | grep -vE '^[^:]+:[0-9]+:\s*#' | grep -v 'qa-no-os-tools-in-tests.sh')
if [[ -z "$hits" ]]; then
    pass "no test uses GNU-only stat -c (qa_fsize / qa_mtime instead)"
else
    fail "GNU-only stat -c (use qa_fsize / qa_mtime): $(head -3 <<< "$hits" | tr '\n' ' ')"
fi
# A test that gives a DRAW it starts a folder of its own must move the Windows folders
# too: DRAW reads %APPDATA% / %LOCALAPPDATA% there, so XDG_CONFIG_HOME alone read - and
# wrote - the account's real settings (daw, 2026-12-24: its opaque layer background made
# six export tests fail).
hits=$(grep -nE '(^|[^_[:alnum:]])XDG_CONFIG_HOME="' "$DRAW_ROOT"/QA/tests/*.sh "$DRAW_ROOT"/QA/*-lib.sh 2>/dev/null \
       | grep -vE '^[^:]+:[0-9]+:\s*#' | grep -vE 'APPDATA=|qa-no-os-tools-in-tests.sh|export XDG')
if [[ -z "$hits" ]]; then
    pass "every scratch config folder is Windows's too (APPDATA)"
else
    fail "XDG_CONFIG_HOME without APPDATA: $(head -3 <<< "$hits" | cut -c1-200 | tr '\n' ' ')"
fi
