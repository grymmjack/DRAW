# qbx64 findings from building DRAW

DRAW (https://github.com/grymmjack/DRAW) is a QB64-PE pixel-art editor: one `$INCLUDE` chain of ~180k
statements, heavy on `_MEM`, images, fonts and `DECLARE LIBRARY`. These are the problems found while
building it with qbx64 at **52483809** (`qbc -v`: 4.7.0), each cut down to a small program and checked
against **QB64-PE v4.7.0** on Linux x86-64 (Debian 13, clang 19.1.7).

## Run the repros

```bash
cd repro
./run.sh /path/to/qbc /path/to/qb64pe     # compiles + runs each with both, side by side
C5=1 ./run.sh ...                          # also builds the 190k-statement file (minutes)
```

`results-stock.txt` is the output against stock qbx64 52483809 and QB64-PE v4.7.0.
`g1_graphics_smoke.bas` opens a window (screenshots below); everything else is console-only.

## Findings

| # | Repro | Kind |
|---|---|---|
| a1 | `a1_sub_colon_is_call.bas` | silent: `SubName: stmt` is a label, QB64-PE calls the SUB |
| a2 | `a2_hex_literal_integer.bas` | silent: `&H8008` is 32776, QB64-PE/QB4.5 -32760 |
| a3 | `a3_undeclared_sub_call.bas` | silent: call to a SUB that does not exist compiles to a no-op |
| a4 | `a4_common_as_main.bas` + `a4_common_as_mod.bas` | silent: `COMMON SHARED G AS LONG` not seen by procedures in a secondary TU |
| g2 | `g2_cls_putimage_blend.bas` (+ `g1`) | runtime: `CLS , colour` ignores the colour; blended drawing onto a transparent pixel comes out opaque |
| c5 | `c5_gen_many_statements.sh` | build: "translation unit is too large for Clang" (QBC_ERROR_CHECK per statement) |
| c4 | `c4_mem_on_large_udt.bas` | build: `_MEM(udt)` on a 300-field UDT nests 300 parens ("bracket nesting level exceeded") |
| c1 | `c1_for_suffix_after_dim.bas` | build: `DIM i AS INTEGER` then `FOR i% =` emits `VAR_INT16_I` twice |
| b1 | `b1_true_false_guard.bas` | rejects: the common `$LET TRUE = TRUE` guard |
| b2 | `b2_keyword_type_members.bas` | rejects: keywords as TYPE member names (`name`, `width`, `color`, `pos`) |
| b3-b5 | `b3_…`, `b4_…`, `b5_…` | rejects: type suffix on a member / fixed-length string / array declared with `AS` |
| b6 | `b6_spaced_relational_ops.bas` | rejects: `< =` |
| b7 | `b7_iif_to_byref.bas` | rejects: `_IIF(...)` passed to a BYREF parameter |
| b8 | `b8_mouseshow_style.bas` | rejects: `_MOUSESHOW "DEFAULT"` |
| b9 | `b9_mem_offset_size.bas` | rejects: `_MEM(offset, size)` |
| b10 | `b10_includeonce_in_prose_comment.bas` | rejects (new in 52483809): a prose comment starting `' $INCLUDEONCE ...` |
| b11 | `b11_keyword_named_locals.bas` | rejects: `fn`, `oct`, `free`, `mid`, `val$`, `key$` as variable names (documented as deliberate) |

## Screenshots

`screenshots/g1-side-by-side.png` - the graphics smoke test, QB64-PE vs stock qbx64.
`screenshots/draw-qb64pe.png` / `draw-qbx64-patched.png` - DRAW itself, built by QB64-PE and by qbx64
with the compatibility patches on branch `draw-compat`. Layout geometry matches, but icons, text,
menus and the canvas are missing - probably mostly the `CLS` / alpha bugs (g2), not yet confirmed.

All captured under a headless Weston + Xwayland session.
