---
name: feedback-wait-loops-self-match
description: [Linux] never wait with `while pgrep -f "PATTERN"` - the loop's own shell command line contains PATTERN, so it never ends; Rick saw 12 of them running for up to 2 h (2026-12-12)
metadata:
  type: feedback
---

[Linux] `while pgrep -f "DRAW-x.run DRAW.BAS" ...; do sleep 5; done` waits forever: `pgrep -f` matches the full command line of every process, and the zsh running that loop has the same string in its own command line. Twelve such loops from one afternoon of builds kept polling every 5-10 s for up to two hours until Rick spotted them in the agent map ("this seems very wasteful?"). They also showed up as a list of "running" background tasks, which looked like idling.

**Why:** wasted CPU / wakeups and a confusing task list for Rick, and it hid real state (a "Wait for ..." task that never ends looks like work in progress).

**How to apply:**
- Don't write a wait loop for a background build or QA run at all: run it with `run_in_background` and act on the completion notification.
- If a wait is truly needed, wait on the PID (`while kill -0 $PID 2>/dev/null`) or make the pattern unable to match itself (`pgrep -f "[D]RAW-x.run"`).
- After a session's builds, check `ps -eo pid,etime,args | grep 'while pgrep'` and kill leftovers by PID.
Related: [[one-local-qa-run-per-checkout]].
