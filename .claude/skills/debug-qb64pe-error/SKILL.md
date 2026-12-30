---
name: debug-qb64pe-error
description: "Debug a QB64PE compilation or runtime problem using debugging helpers, compatibility checks, and enhanced logging."
---

Debug this QB64PE compilation or runtime problem: {{error_or_description}}
1. Run `mcp__qb64pe__lint` on the source: it knows the common QB64-PE traps
2. Look up what the error or keyword means with `mcp__qb64pe__keyword_lookup`, `wiki_page` or `wiki_search`
3. A run-time problem: `mcp__qb64pe__inject_logging`, then compile, run and read the log
4. Fix it, compile again, and say what was wrong
4. Use log_session_problem to record what was found and fixed