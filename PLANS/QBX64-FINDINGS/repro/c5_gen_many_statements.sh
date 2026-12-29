#!/usr/bin/env bash
# Writes c5_many_statements.bas: N trivial statements (default 190000, about DRAW's count).
# Every statement gets a QBC_ERROR_CHECK(...) expansion; clang runs out of source locations.
N=${1:-190000}
{
  echo '$CONSOLE:ONLY'
  echo 'DIM x AS LONG'
  for ((i = 0; i < N; i++)); do echo 'x = x + 1'; done
  echo '_ECHO STR$(x)'
  echo 'SYSTEM'
} > "$(dirname "$0")/c5_many_statements.bas"
