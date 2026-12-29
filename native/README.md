# native/: the C++ parts

QB64-PE compiles DRAW's program without C++ optimisation unless its `OptimizeCppProgram` setting
is on (off by default), so a loop over every pixel is slow in BASIC. This folder holds the C++
that BASIC calls through `DECLARE LIBRARY`:

- **Kernels**: blur, blend, scaling, effects, dithers. `COVERAGE.md` lists the ones moved over
  from BASIC and what each gained.
- **Whole parts of DRAW**: retro formats (`retro_*.h`), teletext, sixel, RIP, vectors
  (`vector_*.h`), 3D (`r3d.h`), shaders, walkthroughs, video, text art conversion ...
- **The system**: files, processes, the display, the console.
- `mypaint/`: libmypaint, vendored. Change it only through its patch script
  ([DEV/UPSTREAM.md](../DEV/UPSTREAM.md)).
- `build_info_gen.h` is written by `DEV/build-info.sh` and not in git.

Everything but libmypaint is header-only, and a file's first lines say what it is and which BASIC
module uses it. Most larger parts have a test without DRAW: `DEV/*/unit.cpp`, with its compile
line at the top.

## Writing one

- For `-O3` in an unoptimised program, wrap the code in `#pragma GCC push_options`,
  `#pragma GCC optimize ("O3")`, `#pragma GCC pop_options`, with an `extern "C"` function as the
  entry.
- The BASIC side:
  ```qb64
  DECLARE LIBRARY "../native/blur_kernel"
      SUB gj_box_blur (BYVAL dst AS _OFFSET, BYVAL src AS _OFFSET, BYVAL w AS LONG, BYVAL h AS LONG, BYVAL radius AS LONG)
  END DECLARE
  ```
- **The path is relative to the file with the DECLARE**, not to DRAW.BAS or the folder you
  compile in: `GUI/IMGADJ.BM` needs `../native/...`. `./native/...` there fails with "LIBRARY not
  found".
- **`_OFFSET` arrives as `intptr_t`.** C++ won't turn that into a pointer by itself: take
  `intptr_t` and cast inside, `reinterpret_cast<uint32_t*>(dst_)`.
- **Pixels are ARGB**: `0xFF000000 | (r << 16) | (g << 8) | b` is `_RGB32(r, g, b)`.
- **[macOS]** clang ignores the GCC optimise pragma. The kernel is still right, and still faster
  than BASIC (no `_MEMGET` call a pixel), but not vectorised.

## What it is worth

The box blur (`blur_kernel.h`), 1280 x 720, radius 6, [Linux] g++: 828 ms in BASIC, 45 ms in C++,
18 times as fast and the same to the pixel. The benchmarks are `DEV/bench_*.bas`.
