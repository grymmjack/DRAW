# IGS samples

IGS (Instant Graphics and Sound) is what Atari ST bulletin boards drew with: small text files of
drawing commands, with animation and sound. **File > OPEN** makes an IGS layer of one; its panel plays it.

`HELLO.IG` is DRAW's own. The rest of this folder is other people's work, so it is not part of DRAW.
This gets it from the places that offer it for download (64 files, 0.5 MB):

    python3 DEV/samples/fetch-igs.py

| Folder | What | From |
|---|---|---|
| `IGNITE01/` | The IGNITE art pack (2023 - 2025), 18 pictures and animations by Kirkman (KM), LDA, Polyducks (PDX), Heikki Lotvonen (HK), Asher Gomez (DUD), Moth, AC and WM | [mistigris.org](https://mistigris.org/packs/IGNITE01.ZIP), also to see at [16colo.rs](https://16colo.rs/pack/ignite01) |
| `CLASSIC/` | 46 files that came with the IGS tools of 1988 - 1993, by Larry Mears, who made IGS, and its users | [breakintochat.com](https://breakintochat.com/files/graphics/igs/) |

Josh Renaud's board Guardian (`guardian.synchro.net`, text files > IGS GALLERY 1 - 4) has many more. Capture them in
SyncTERM (Alt+C, CAPTURE WITH ANSI, one file a picture), then take the board's menus off them, into `GUARDIAN/`:

    python3 DEV/samples/clean-capture.py FOLDER

More: breakintochat.com has the history of IGS and [JoshDraw](https://breakintochat.com/atari/igs.js/), a
drawing program for it in the browser. The [DiscMaster](https://discmaster.textfiles.com) search finds
many more on old disks and CD-ROMs: search by hand for the file ending `ig`.

To see them as a caller did: `DEV/bbs-test.py SAMPLES/IGS/IGNITE01` (needs SyncTERM).
