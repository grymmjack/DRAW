# macOS: compiling two programs back to back can produce the previous program (make 3.81 + incremental builds)

_Filed 2026-12-18: https://github.com/QB64-Phoenix-Edition/QB64pe/issues/848_

**Version:** main at a0d628515 (v4.8.0 development), since b35490541 (incremental compilation)
**System:** macOS 26.6.2, arm64, Apple's `/usr/bin/make` (GNU Make 3.81)

## What happens

If a compile starts right after another one has finished, the new executable is sometimes the program
compiled *before* it. QB64-PE reports success and exits with 0.

With 30 small programs compiled one after another, 7 and then 10 of the 30 executables printed the
previous program's output. Waiting for the next clock second before each compile gave 0 of 30, twice.

## Reproduce

Run this in the QB64-PE folder on a Mac:

```bash
mkdir -p /tmp/stale
for i in $(seq 1 30); do
    printf '$CONSOLE:ONLY\nPRINT "P%s"\nSYSTEM\n' $i > /tmp/stale/p$i.bas
    ./qb64pe -w -x /tmp/stale/p$i.bas -o /tmp/stale/p$i > /dev/null 2>&1
    out=$(/tmp/stale/p$i)
    [ "$out" = "P$i" ] || echo "p$i printed $out"
done
```

Expected: no output. Actual: several lines such as `p8 printed P7`.

## Cause

Incremental builds keep `internal/temp/qbx.o` and let make decide whether it is out of date. Apple's
make 3.81 compares modification times in whole seconds. When the second program's generated files are
written in the same second as the first program's `qbx.o`, make treats the object as up to date, skips
the compile and links the old object.

This shows make's part on its own. `a.c` is newer than `a.o` by a fraction of a second, and the second
`make` should rebuild it but does not:

```bash
printf 'a.o: a.c\n\tcp a.c a.o\n' > Makefile
echo old > a.c; make; echo new > a.c; make; cat a.o     # "old" when both land in the same second
```

Linux with GNU Make 4.4.1 compares fractions of a second and I have not seen the problem there. I have
not tested Windows, or `SplitObjectFiles=true` on the Mac.

## Possible fix

QB64-PE already knows when a generated file's contents changed, because it skips writing unchanged
files. When it does write one, it could also delete `internal/temp*/qbx.o` (and the split objects that
file belongs to). Make then has to rebuild them, whatever its clock resolution, and unchanged programs
still get the incremental build.

## Workaround

Delete `internal/temp/qbx.o` before compiling (0 of 30 wrong), or wait for the next second (0 of 30, twice).
