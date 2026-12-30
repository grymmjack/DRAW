---
name: create-qb64pe-program
description: "Write a new QB64PE program for a given task, validating syntax and compiling iteratively until clean."
---

Write a new QB64PE program to do: {{task}}
1. Look up unfamiliar keywords with `mcp__qb64pe__keyword_lookup` (short) or `mcp__qb64pe__wiki_page` (the whole page) before writing code
2. Check the source with `mcp__qb64pe__lint` before compiling
3. Compile with `mcp__qb64pe__compile` until it builds clean, unused variables included
4. If it draws, look at it with `mcp__qb64pe__run_and_screenshot`
4. If the program uses graphics, add _SAVEIMAGE near END and call analyze_qb64pe_graphics_screenshot