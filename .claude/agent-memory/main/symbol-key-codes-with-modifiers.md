---
name: symbol-key-codes-with-modifiers
description: "Symbol keys change code with Shift (= is 43 +, - is 95 _), but keep the plain one with Ctrl held (Ctrl+Shift+/ is 47) - bindings must use that code"
metadata:
  type: feedback
---

`_KEYDOWN` / the dispatcher see a symbol key as the character it types: Shift+`=` is 43 (`+`), Shift+`-`
95 (`_`), Shift+`'` 34, Shift+`;` 58. With **Ctrl** held no character is typed and the plain code stays:
Ctrl+Shift+`/` is 47, Ctrl+Shift+`[` 91. Measured on [Linux]; [macOS] showed the same missing keys.

**Why:** three shortcuts had never fired since 2026-05-25 (M+Shift+=, M+Shift+-, Ctrl+Shift+/), fixed 2026-12-18.
Their tests hid it: one compared pictures over marching ants (always "different"), the other went through
the command palette with a comment blaming xdotool.

**How to apply:** `INPUT_register_key%(43, MOD_SHIFT, ...)`, not `(61, MOD_SHIFT, ...)`. Check a new key
with `--developer` and `[FIRE]` in inputs.log. A test near a selection reads `MARQ` from the dock dump, not
pixels; "the harness can't send that key" needs proof before it goes in a test.
Related: [[mouse-late-drain-dropped-notches]]
