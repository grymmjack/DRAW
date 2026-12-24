# Layer icons still to draw

2026-12-24. What the Layers panel draws in code, prints as letters, or does not show at all.
See `layer-types-labelled.png` for how each looks today, `row-layout-mockup.png` for where they go.

**Where:** `ASSETS/THEMES/DEFAULT/IMAGES/LAYERS/<file>`, and the same name under `THEMES/DARK`
for a DARK version (the plan: without one, DARK uses DEFAULT's).
**Size:** 8 x 9, like `layer-code-refresh.png`. Up to 9 x 9 fits. Transparent background.
**Must read on:** the dark grey row and the blue selected row.

DRAW does not load these files yet. The row layout is chosen: A (all icons on the right).

## Layer types

| File | Layer | Today |
|---|---|---|
| `layer-type-text.png` | Text | `[T]` in the name |
| `layer-type-textmode.png` | TEXTMODE (all four kinds) | `[T]`, the same as Text |
| `layer-type-draw-string.png` | DRAW STRING | the CODE icon |
| `layer-type-vector.png` | Vector | drawn in code |
| `layer-type-rip.png` | RIP | drawn in code |
| `layer-type-teletext.png` | Teletext | drawn in code |
| `layer-type-3d.png` | 3D | drawn in code |
| `layer-type-shader.png` | Shader | drawn in code |
| `layer-type-ai.png` | AI | `[AI]` in letters |
| `layer-type-clip.png` | Clip (AnimBrush) | `[C]` in the name |
| `layer-type-symbol.png` | Symbol | a tinted row |
| `layer-type-instance.png` | Symbol instance | a darker row |

## Marks

| File | Size | Means | Today |
|---|---|---|---|
| `layer-icon-fx.png` | 10 x 8 | Live effects (DRAW dims it when they are off) | drawn in code |
| `layer-icon-same.png` | 8 x 9 | Same on every frame | `[=]` in the name |
| `layer-icon-reference.png` | 8 x 9 | Reference layer | `[R]` in the name |
| `layer-blend-passthrough.png` | 16 x 14 | A group's Pass Through | `PT` in letters |

## Already drawn

Eye and lock (on, off), no-paint, code (normal, failed, not run yet), and 18 blend modes.
Normal needs none. Image layers need none.
