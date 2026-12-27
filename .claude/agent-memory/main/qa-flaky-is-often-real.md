---
name: qa-flaky-is-often-real
description: vector-corners failed 1 in 20 because DRAW was wrong (a space typed in the palette took the hand, nodes dropped); log who clears the state before calling a test flaky
metadata:
  type: feedback
---

`vector-corners` was "flaky" for three days (4 of 5 on the Mac, 5 of 17 on Linux). First I blamed the test's typing speed
(wrong). A probe that wrote a line whenever the list of chosen nodes was emptied, and a test repeating the step 60 times,
named the cause in one run: Space inside "Corner Radius..." = the temporary Pan tool.

**Why:** a guess about timing costs a full farm night each; the probe took ten minutes.
**How to apply:** a test that fails on more than one machine with the same wrong value is a bug until a probe says otherwise.
Repeat the step in a loop on 5 workers, print the state between the steps, log the writers. See [[qa-grey-snapshot-compare]].
