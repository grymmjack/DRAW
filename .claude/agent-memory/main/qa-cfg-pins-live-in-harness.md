---
name: qa-cfg-pins-live-in-harness
description: QA/DRAW.qa.cfg is generated and gitignored - a new cfg key that tests need pinned goes in qa-harness adapters/draw/manifest.sh _qa_cfg_overrides
metadata:
  type: project
---

`QA/DRAW.qa.cfg` is **gitignored and rebuilt before every DRAW launch** by the qa-harness
DRAW adapter (`~/git/qa-harness/adapters/draw/manifest.sh`: `DRAW.cfg.default` with
`_qa_cfg_overrides` applied). Editing `QA/DRAW.qa.cfg` by hand does nothing lasting, and
`git add` on it fails (ignored) - on 2026-12-13 that failed add left other files staged and
they went into the next commit. A new DRAW cfg key that would change the suite's layout or
behaviour (e.g. `TEXTMODE_PANEL=FALSE`, `WORKSPACE_TEXTMODE_ON_OPEN=0`) is pinned in
`_qa_cfg_overrides` with a comment, and committed in the qa-harness repo; the feature's
own test turns it back on with `# QA-OPTIONS:` / `--option`.

See [[qa-harness-toolkit]].
