---
name: retro-lab
description: Rick's retro emulator lab (side project from 2026-12-17) - private repo grymmjack/retro-lab at ~/git/retro-lab, ~/retro data root, round trip of DRAW exports on real-machine emulators
metadata:
  type: project
---

Started 2026-12-17 from Rick's "Retro emulator lab spec" Claude Doc
(claude.ai/artifact/Y3sBc9tUCv9ZbK1WidDWtk) and the "DRAW retro format tracker" Sheet
(claude.ai/artifact/8F3QTRob1UGBLKpbGoL2jx, workbook node 943c0558-6a73; read with payload
`{"kind":"readCells","sheet":"Formats","range":"K2:L540"}`, write `applyEdits` with base = revision;
Formats col K = source program, L = Program source dropdown To find / Found / Not available, O = notes).

- Repo: ~/git/retro-lab (private, Rick OK'd pushing to it), bash + Python, stand-alone emulators
  (apt / Flatpak --user / local builds), never RetroDECK cores, a NEW DOSBox-X (Rick's DOSBox is custom).
- Data: ~/retro (roms, disks, exchange/<system>, programs/<system>/<program>, work/roundtrip).
- `retro <system>`, retro-browse, retro-samples, retro-variants, retro-shot, retro-roundtrip; PLAN.md
  has phase status and Linux gotchas (Amiberry IPC, Flatpak headless flags).
- Rick's friend's ST TOS dump: not found in local Dropbox (ask; `ST_TOS_DUMP=` adds it).

**Why:** DRAW's retro import/export work needs ground truth from the real machines.
**How to apply:** test emulators only under Xvfb (retro-shot / lib/headless.sh); DRAW runs there
with scratch XDG dirs ([[draw-cli-export-touches-user-cfg]]).

- Tracker edit that works: `update(ref node 943c0558-6a73, container project 8F3QTRob1UGBLKpbGoL2jx, engine "workbook", payload {"kind":"applyEdits","base":<rev>,"edits":[{"kind":"writeCells","sheet":"Formats","topLeft":"L60","rows":[["Found"]]}, ...]})` - L and O are not adjacent, so one writeCells per column block. Rev 22 on 2026-12-17.
- 2026-12-17: Rick OK'd downloading abandonware paint programs; 16 of 17 "Rick to supply" rows fetched into ~/retro/programs (programs.tsv says where / source). Not found: BBC AMX Art, MSX DD-Graph. TOS needed no download (real TOS 1.00-4.04 from the RetroDECK BIOS folder).
