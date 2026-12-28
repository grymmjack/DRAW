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
- 2026-12-28: DRAW import / export columns filled for the formats DRAW has (Done = real samples read / the machine showed it; In progress = written, not confirmed; 51 rows). Column E has "Self-made (verified)" = a machine showed DRAW's own sample. Rev 33. The handbook and "DRAW systems export" are plain artifact pages: edit_version, not the Docs tools.
- Tracker was at rev 30 (2026-12-17); re-read the revision before editing. It has a Showcase sheet made from retro-lab `data/showcase.tsv` (191 pictures, 16 systems). In a CSV import a leading `'` stays in the cell as a character when the text would not have been read as a number or date; in `writeCells` text such as "1st, Party 2011" needs none.
- Phase 7 tools (2026-12-17): `retro-loadvideo c64|apple2|iigs|zx|msx|cpc|st|atari8|bbc|amiga <pic> <out.mp4>` (its header comment says what each takes), `retro-sounds` (c64, amiga, bbc, apple2, iigs), `retro-showcase`. Apple videos come from window-less recorders built on AppleWin's and GSplus's cores (`tools/build-a2rec.sh`, `tools/build-gsrec.sh`). The Apple drive sounds are MAME stand-ins: no free Disk II recording was found.
- Rick's Apple II, IIGS and X16 setups live in retro-lab `tools/` as subtrees; the old repos still exist and `~/.local/bin` still links to them.
- `retro apple2` / `retro iigs` start the machine (since 453ec2a, `lib/apple.py`), with exchange volumes `/EXCHANGE` (copied back on exit) and `/IIGS` (live); the catalogs are `retro-browse apple2|iigs`. All launcher faults the handbook listed were fixed in c4531af; only teletext can't be checked headless. `retro x16 FILE` (2026-12-28) runs x16emu itself: .bmx shown by `lib/x16show.py` (= DRAW's `DEV/retro/x16_show.py`, keep the two the same), .prg / .bas run; round trips `x16-bmx` `x16-bmx4` `x16-bmx2` `x16-prg` `x16-prg256`. Cheat sheets for AppleWin and GSplus: source in `tools/{apple2,iigs}/docs/cheatsheet.html`, republish to the same artifact.
- Sources whose robots.txt forbids fetching: CSDb, ZXArt (/api, /file), discmaster, Demozoo, mirrors.apple2.org.za (Asimov). Fine: files.scene.org, archive.org, GitHub, 16colo.rs zips (10 s apart).
- DRAW had Apple palettes but no Apple exporter on 2026-12-17, so there is no Apple round trip yet. When one is added (.hgr / .dhgr / .shr), add it to `retro-roundtrip`.
- Added 2026-12-17: `lib/diskfolder.py` (CPC .dsk / BBC .ssd exchange disks, copied back on exit), `bin/retro-teletext` (edit.tf links, .tti, .ep1), CPC and SAM Coupé readers in `lib/diskfs.py`. The CPC exchange needs `share/patches/caprice32-save-on-exit.patch`; reapply it after a fresh Caprice32 source build. `caprice32-record.patch` goes on top of it (loading videos).
- Window-less recorders for the loading videos, each built on first use or by its script: `tools/atari8/build-a8rec.sh` (Atari800), `tools/bbc/build-bbcrec.sh` (b2), `tools/amiga/build-aurec.sh` (FS-UAE 3.1.66 core, source from Debian, no OpenAL or window needed). Amiberry's own video recorder is only stubs. Open: Amiga interlaced and per-line palettes.
