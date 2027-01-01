# One picture on every machine

<!-- films: 10.07 10.08 -->
<a href="https://youtu.be/mGkUku4Swwk" title="Art for old computers"><img src="../../docs/MANUAL/images/youtube.png" alt="Video" height="14"></a>&nbsp;[Art for old computers](https://youtu.be/mGkUku4Swwk) · <a href="https://youtu.be/x55BO_AxzYg" title="Paint by the rules of a machine"><img src="../../docs/MANUAL/images/youtube.png" alt="Video" height="14"></a>&nbsp;[Paint by the rules of a machine](https://youtu.be/x55BO_AxzYg)
<!-- /films -->

The same waterfall (and a ship, for sprites) in every machine format of **File > EXPORT...**. `DEV/retro/samples.sh`
makes them all again with DRAW's own command line; `DEV/retro/samples.sh 'C64.*'` only some.

Three ways to look at one:

1. **In DRAW:** open it (or drop it on the window). It opens as a picture of its machine, with that machine's rules
   on. A `.prg`, `.rom`, `.a26` or cartridge of DRAW's own opens too. Not `.dsk` `.ssd` `.d64`, nor the listings
   (`.asm`; `SHIP-BASIC.txt` opens as text), nor the sprites (`.spr`, `.spd`).
2. **On the machine**, in [retro-lab](https://github.com/grymmjack/retro-lab): the commands below, from this folder.
3. **A raw file loading from disk or tape**, as a film: `retro-loadvideo SYSTEM FILE OUT.mp4`.

`$R` below is retro-lab's `bin` folder: `R=~/git/retro-lab/bin; cd ~/git/DRAW/SAMPLES/SYSTEMS`

## Starts by itself

Every row was looked at in that emulator unless it says otherwise.

| Machine | Command | Note |
|---|---|---|
| C64, multicolor | `$R/retro c64 C64/WATERFALL-MULTI.prg` | |
| C64, hires | `$R/retro c64 C64/WATERFALL-HIRES.prg` | |
| C64, disk | `$R/retro c64 C64/WATERFALL.d64` | |
| C128, 80 columns | `$R/retro c128 C128/WATERFALL.prg` | two windows: the picture is in the 80-column one |
| Commander X16 | `$R/retro x16 COMMANDER-X16/WATERFALL.prg` | 16 colors, all in one file. `WATERFALL-SHOW256.prg`: 256 colors, it loads the `.bmx` beside it |
| Commander X16, any `.bmx` | `$R/retro x16 COMMANDER-X16/WATERFALL-256.bmx` | also `WATERFALL-16.bmx` (640 x 400) |
| VIC-20 | `RETRO_ARGS="-memory 8k" $R/retro vic20 VIC-20/WATERFALL.prg` | needs the 8K expansion |
| Apple IIGS | `$R/retro iigs APPLE-IIGS/WATERFALL.shr` | |
| Apple II, hi-res | `$R/retro apple2 APPLE-II/WATERFALL.hgr` | |
| Apple IIe, double hi-res | `$R/retro apple2 APPLE-II/WATERFALL.dhgr` | also `WATERFALL-MONO.dhgr` (black and white dots; the same kind of file, so DRAW opens it as the color one) |
| ZX Spectrum | `$R/retro zx ZX-SPECTRUM/WATERFALL.tap` | |
| Atari 8-bit | `$R/retro atari8 ATARI-8BIT/WATERFALL-COLOR.xex` | also `WATERFALL-GR8.xex` |
| Atari 2600 | `$R/retro atari2600 ATARI-2600/WATERFALL.a26` | |
| MSX | `$R/retro msx2 MSX/WATERFALL.rom` | |
| Amstrad CPC | `CPC_RUN=WATERFAL.BIN $R/retro cpc AMSTRAD-CPC/WATERFALL-MODE0.dsk` | also `MODE1`, `MODE2` |
| Amstrad Plus | `CPC_PLUS=1 CPC_RUN=WATERFAL.BIN $R/retro cpc AMSTRAD-PLUS/WATERFALL-MODE0.dsk` | also `MODE1` |
| BBC Micro | `$R/retro bbc BBC-MICRO/WATERFALL-MODE1.ssd` | also `MODE0`, `MODE2` |
| Game Boy | `$R/retro gameboy GAME-BOY/WATERFALL.gb` | |
| PICO-8 | `$R/retro pico8 PICO-8/WATERFALL.p8` | |
| TIC-80 | `$R/retro tic80 TIC-80/WATERFALL.tic` | |
| NES | `$R/retro nes NES/WATERFALL.nes` | seen in RetroDECK's core, not in Mesen |
| SNES | `$R/retro nes SNES/WATERFALL.sfc` | the same: Mesen is the `nes` system |
| Genesis | `$R/retro genesis GENESIS/WATERFALL.gen` | seen in RetroDECK's core, not in BlastEm |
| Master System | `$R/retro genesis MASTER-SYSTEM/WATERFALL.sms` | the same |

The Apple II disks (`APPLE-II/WATERFALL-HGR.dsk`, `-LGR.dsk`) hold the picture and a `HELLO` program but no DOS, so
they do not boot. Boot DOS 3.3 first, put the disk in and type `RUN HELLO`.

## Raw files, loaded by the machine

`$R/retro-loadvideo SYSTEM FILE OUT.mp4` starts the machine, loads the file and compares what is on the screen at
the end with the file. These passed:

| SYSTEM | Files |
|---|---|
| `c64` | `C64/WATERFALL.koa` `.ocp` `.art` `.dd` `.hbm` |
| `apple2` | `APPLE-II/WATERFALL.hgr` `WATERFALL.dhgr` `WATERFALL-MONO.dhgr` |
| `iigs` | `APPLE-IIGS/WATERFALL.shr` |
| `zx` | `ZX-SPECTRUM/WATERFALL.scr` |
| `msx` | `MSX/WATERFALL.sc2` |
| `cpc` | `AMSTRAD-CPC/WATERFALL-MODE0.scr` `-MODE1.scr` `-MODE2.scr` (each with its `.pal` beside it) |
| `st` | `ATARI-ST/WATERFALL.pi1` `.pc1` `.neo` |
| `atari8` | `ATARI-8BIT/WATERFALL.gr8` `.mic` |
| `bbc` | `BBC-MICRO/WATERFALL-MODE0.bb0` `-MODE1.bb1` `-MODE2.bb2` |

## Only DRAW has read these so far

No emulator of retro-lab showed them yet. DRAW's readers of the ones marked * were checked with files other programs
made.

`C64`: `.ami`* `.gg`* · `ATARI-ST`: `.pi2`* `.pi3`* `.pc2`* `.pc3`* · `ATARI-TT` `.pi4`* · `ATARI-FALCON` `.pi7`* ·
`ATARI-8BIT` `.pic`* · `APPLE-II` `.lgr` `.dlgr` · `APPLE-IIGS` `.3200`* · `MAC` `.mac`* · `TIMEX` `.scr`* · `SAM-COUPE` `.ss4`* ·
`ORIC`* · `PC-98` and `X68000` `.mag`* · `ARCHIMEDES` · `THOMSON` · `TRS-80` · `MINITEL` · `SIERRA` ·
the tile files (`.chr` `.2bpp` `.4bpp`)

`ZX81/WATERFALL.p` and `COLECOVISION/WATERFALL.col` were seen in RetroDECK's cores: `DEV/retro/emu-shot.sh`.
