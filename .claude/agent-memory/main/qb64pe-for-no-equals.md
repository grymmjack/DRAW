---
name: qb64pe-for-no-equals
description: QB64-PE refuses a FOR line whose start or end holds an = (an _IIF with a comparison); put it in a variable first
metadata:
  type: reference
---

`FOR i = 1 TO _IIF(a = 7, 7, 9)` stops the build with "Expected FOR name = start TO end" (QB64-PE 4.8.1, any OS): the
parser takes the last `=` for the FOR's own. Work the number out in a variable before the loop. `base` is a
reserved name too (a TYPE field called `base AS LONG` stops the build).
