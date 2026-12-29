---
name: port-qbasic-to-qb64pe
description: "Port QBasic code to QB64PE by analyzing compatibility, automating conversion, validating syntax, and compiling until clean."
---

Port this QBasic code to QB64PE: {{code_or_file}}
1. Run `mcp__qb64pe__lint` on it as it is: most QBasic code compiles in QB64-PE, so start from what it reports
2. Change only what is reported or behaves differently: DEF SEG / PEEK / POKE / INTERRUPT tricks, timing loops, `DEF FN`, names that are QB64-PE keywords. Check doubtful keywords with `mcp__qb64pe__wiki_page`
3. Compile with `mcp__qb64pe__compile` and fix the rest
4. Run it with `mcp__qb64pe__run_and_screenshot` and compare with what the original should show
4. Compile with compile_and_verify_qb64pe and fix remaining issues