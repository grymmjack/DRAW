---
name: tests-must-be-muted
description: Test runs and my own launches of DRAW must make no sound on Rick's speakers; how the muting works
metadata:
  type: feedback
---

Rick heard the tests and asked for them to run muted (2027-01-01).

**Why:** they work at the same machine while tests run.
**How to apply:** [Linux] the harness (`adapters/draw/manifest.sh`), `DEV/offdraw.sh` and any script of mine that starts DRAW set `PULSE_SERVER` and `PIPEWIRE_REMOTE` to a path that does not exist, `ALSA_CONFIG_PATH=/dev/null` and `JACK_NO_START_SERVER=1`. `PULSE_SERVER` alone is not enough: pipewire-alsa still reaches the speakers. `QA_SOUND=1` / `OFFDRAW_SOUND=1` = with sound. Check with `pactl list sink-inputs`. Other machines: untested.
