---
name: analyze-qb64pe-graphics-output
description: "Analyze the visual output of a QB64PE program by saving a screenshot and describing what is rendered."
---

Analyze the visual output of this QB64PE program: {{program_or_description}}
1. Build and look in one step: `mcp__qb64pe__run_and_screenshot` (it starts the program, captures its window and ends it)
2. No window wanted: add `_SAVEIMAGE "/absolute/path/screenshot.png"` before END / SYSTEM, build with `mcp__qb64pe__compile`, run, and read the PNG
3. Say what is drawn and whether it matches the intent

For DRAW itself use `DEV/offdraw.sh ./DRAW.run ...` or a QA test instead.
4. Describe what is rendered and whether it matches the intent