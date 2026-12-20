#!/usr/bin/env bash
# qa-stats.sh - the QA run history: qa-harness's bin/qa-stats (a local SQLite ledger of
# every run - this PC's and, after `DEV/farm-check.sh stats`, the farm's). Sibling of qa-dash.sh.
#   ./DEV/qa-stats.sh                 the latest runs (tests, failing, NEW, checks, time)
#   ./DEV/qa-stats.sh new             each machine's latest run: its NEW failures
#   ./DEV/qa-stats.sh run ID | test NAME | flaky [--os OS] | trend [--host H]
#   ./DEV/farm-check.sh stats         copy the farm's results in first
# NEW is judged against the same OS's earlier runs (qa-harness README "Run history").
exec "${QA_HARNESS:-$HOME/git/qa-harness}/bin/qa-stats" "$@"
