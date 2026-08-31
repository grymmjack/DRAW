---
name: reference_ssh_build_farm
description: Rick's SSH build farm — reach real Windows/other-OS machines to test cross-platform DRAW behavior from Linux
metadata:
  type: reference
---

Rick runs an **SSH build farm** (visible in his dashboard) of always-on machines
reachable by key auth, letting DRAW's Linux dev box test genuinely cross-platform
behavior directly. Use it whenever a bug or fix is OS-specific and can't be validated
on Linux.

Known node (confirmed 2026-08-31):
- **THINKPAD** — `grymmjack@192.168.1.169`, key `id_rsa` (default SSH key, no `-i` needed).
  Windows 10 (10.0.26200). QB64-PE at `C:\Users\grymmjack.thinkpad\git\qb64pe\qb64pe.exe`,
  DRAW repo at `C:\Users\grymmjack.thinkpad\git\DRAW` (was on `release-2.0.0`).

How to drive it from a Bash tool (network needs the sandbox off):
- `ssh -o BatchMode=yes grymmjack@192.168.1.169 "<cmd>"` with `dangerouslyDisableSandbox: true`.
- Default shell is **cmd.exe** (use `&`/`&&`, `%errorlevel%`, `where`, `if exist`, `rmdir /s /q`).
- `scp -o BatchMode=yes local.bas grymmjack@192.168.1.169:"C:/Users/.../x.bas"` to push files.
- Compile headless: `qb64pe.exe -x foo.bas -o foo.exe` then run `foo.exe` (use `$CONSOLE:ONLY`).

⚠️ **A Windows *dev* box hides `cp`/Unix-tool bugs.** The ThinkPad has Git-for-Windows
`C:\Program Files\Git\usr\bin\cp.exe` on PATH, so `SHELL "cp ..."` *succeeds* there and the
bug does NOT reproduce. To emulate a clean end-user machine, strip Git from PATH first:
`set PATH=C:\Windows\System32;C:\Windows& foo.exe`. This is how [[reference_bug64_windows_cp_verified]]
was proven both directions. Note `copy` is a cmd builtin, not an .exe — `where copy` finds nothing.

Pattern that worked: don't rebuild DRAW's GUI over SSH (can't drive an interactive export
headless). Instead extract the exact suspect code into a tiny `$CONSOLE:ONLY` .bas, scp it,
compile + run on the real OS. See [[feedback_isolated_tests_first]].
