---
name: mac-qaio-serve-stall
description: [macOS] why Mac QA ran 3-5x slower than Linux - qa-io serve lost a client's EOF now and then and both sides waited 60 s; fixed with length-prefixed requests (harness f742d7b); how it was found
metadata:
  type: project
---

[macOS] Mac QA runs were 3.5-4.5x slower than Linux (dock-fuzz-long-202 876 s vs 218 s) and
long dock tests hit their 600 s timeout. Cause (found 2026-12-17): the single `qa-io serve`
process that posts all input read each request until EOF; the client wrote its args,
`shutdown(SHUT_WR)`, then waited for a reply byte. Now and then (~1 in 70 calls) the EOF of a
client that shut down before the server's `accept()` never arrived - server in `read()`, client
in `read()`, both until the client's 60 s timeout. dock-textbar: 6 such stalls = 6 of its 7 min.

qa-harness f742d7b: requests are length-prefixed (uint32 + NUL-terminated args), the server
reads exactly that with a 3 s per-request timeout, the client waits 10 s + a `seq`'s sleeps.
Same commit: `activate` skips an app that is already active and that qa-io activated before
(was activation + 80 ms before most inputs), and `driver_capture_rect` (screencapture -R).
dock-textbar on the Mac: 411 s -> 42 s.

**How it was found** (reuse this): `QA_PROFILE=1` + `bin/qa-profile` showed
`driver_input_move` at 2960 ms a call; the raw `profile/<test>.tsv` showed a few calls of
exactly 60.0 s (a timeout, not slowness); a watcher on the mac ran `sample <pid>` on the server
and the stuck client when a qa-io client was > 5 s old, and `lsof -p <server>` showed the
server's fd connected to that very client. A duration that equals a timeout = two parties
waiting on each other.

Related: [[mac-qaio-stale-shift]], [[mac-farm-rectangle-and-alerts]], [[qa-harness-toolkit]].
