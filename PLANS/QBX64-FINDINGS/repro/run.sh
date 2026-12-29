#!/usr/bin/env bash
# Compile + run every repro with QB64-PE and with qbx64, side by side.
#   ./run.sh [QBC] [QB64PE]
# QBC defaults to `qbc` on PATH, QB64PE to `qb64pe` on PATH. Output goes to ./out/.
set -u
QBC=${1:-qbc}
QB64PE=${2:-qb64pe}
HERE=$(cd "$(dirname "$0")" && pwd)
OUT=$HERE/out
mkdir -p "$OUT"
cd "$HERE"

run_one() { # tool name src... ; prints compile result + program output
    local tool=$1 name=$2; shift 2
    local exe=$OUT/$name.$tool log=$OUT/$name.$tool.log
    rm -f "$exe"
    if [ "$tool" = qbx ]; then
        "$QBC" -m "$@" -o "$exe" >"$log" 2>&1
    else
        "$QB64PE" -w -x -m "$1" -o "$exe" >"$log" 2>&1
    fi
    if [ -x "$exe" ]; then
        echo "  [$tool] compiled; output:"
        timeout -k 2 10 "$exe" </dev/null 2>&1 | sed 's/^/      /'
    else
        echo "  [$tool] compile FAILED:"
        grep -iE 'error|line [0-9]+|^Caused by' "$log" | grep -v '^\s*$' | head -4 | cut -c1-200 | sed 's/^/      /'
    fi
}

cp g1_icon.png g1_font.ttf "$OUT"/ 2>/dev/null  # QB64-PE runs from the exe folder
for src in [abc]*.bas g2*.bas; do
    name=${src%.bas}
    case $name in
        a4_common_as_mod) continue ;;
        c5_many_statements) [ "${C5:-0}" = 1 ] || { echo "== $name (skipped: C5=1 ./run.sh to build it, takes minutes)"; continue; } ;;
    esac
    echo "== $name"
    if [ "$name" = a4_common_as_main ]; then
        run_one qbx "$name" a4_common_as_main.bas a4_common_as_mod.bas
        echo "  [qb64pe] n/a (QB64-PE has no multi-TU)"
    else
        run_one qbx "$name" "$src"
        run_one qb64pe "$name" "$src"
    fi
done
