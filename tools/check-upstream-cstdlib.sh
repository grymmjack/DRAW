#!/usr/bin/env bash
# check-upstream-cstdlib.sh
#
# Tells you whether it's safe to REMOVE the temporary "<cstdlib>" CI patch step
# from .github/workflows/{build-release,hw-cursor-crossplatform}.yml.
#
# Background: QB64-PE main's internal/c/parts/audio/extras/qoa_ma_vtable.cpp uses
# raw malloc/free with no <cstdlib>, breaking Windows/MinGW builds. a740g fixed it
# in PR #765 by adding `#include <cstdlib>` to internal/c/parts/audio/framework.h
# (the shared audio header qoa_ma_vtable.cpp includes). Our CI patches the file
# ourselves until that fix reaches main.
#
# This script checks the REAL source of truth: does upstream main's framework.h
# now contain <cstdlib>? It also reports PR #765's state for context.
#
# Exit codes:  0 = fix is on main, safe to drop the CI patch
#              1 = not on main yet, keep the CI patch
#              2 = couldn't determine (network/tool problem)

set -uo pipefail

REPO="QB64-Phoenix-Edition/QB64pe"
PR="765"
HDR="internal/c/parts/audio/framework.h"
RAW="https://raw.githubusercontent.com/${REPO}/main/${HDR}"

echo "== Checking upstream ${REPO} =="

# --- 1. Does main's framework.h have the fix? (authoritative) ---------------
main_body="$(curl -fsSL "$RAW" 2>/dev/null)"
if [ -z "$main_body" ]; then
  echo "!! Could not fetch ${HDR} from main (network?). Try again later."
  exit 2
fi

if grep -q '#include[[:space:]]*<cstdlib>' <<<"$main_body"; then
  fix_on_main=1
else
  fix_on_main=0
fi

# --- 2. PR #765 state (context only) ----------------------------------------
pr_state="unknown"
if command -v gh >/dev/null 2>&1; then
  pr_state="$(gh pr view "$PR" --repo "$REPO" --json state --jq .state 2>/dev/null || echo unknown)"
fi
echo "   PR #${PR} state: ${pr_state}"

# --- 3. Verdict --------------------------------------------------------------
echo
if [ "$fix_on_main" -eq 1 ]; then
  echo "✅ SAFE: main's ${HDR} now includes <cstdlib>."
  echo "   You can remove the '<cstdlib>' patch step from both workflows and"
  echo "   rely on stock upstream main again. (The patch is a harmless no-op"
  echo "   until you do — it self-skips when the include is already present.)"
  exit 0
else
  echo "⏳ NOT YET: main's ${HDR} still lacks <cstdlib>."
  echo "   Keep the CI patch step in place. Re-run this after PR #${PR} merges."
  exit 1
fi
