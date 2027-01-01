---
name: feedback-12-hour-times
description: Tell Rick times in 12-hour form with am / pm, never 24-hour ("military") time
metadata:
  type: feedback
---

Every time of day written to Rick is 12-hour with am / pm: "7:30 pm", not "19:30". (Rick 2027-01-01: "don't use military time 24 hour time with me please - 12h am and pm")

**Why:** Rick can't read 24-hour times at a glance.
**How to apply:** replies, ETAs, briefings, HANDOFF.md. Convert what logs and tools print (QA ETAs, `date`, GitHub's UTC) before quoting it: `date "+%-I:%M %p"`.
