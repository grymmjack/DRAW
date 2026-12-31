# DRAW on macOS

<!-- films: 02 -->
<a href="https://youtu.be/AfhSJIxxXZ0" title="Get DRAW and start it"><img src="../docs/MANUAL/images/youtube.png" alt="Video" height="14"></a>&nbsp;[Get DRAW and start it](https://youtu.be/AfhSJIxxXZ0)
<!-- /films -->

## Which Macs

The release is built for Apple Silicon (M1 and later), although its archive is called `DRAW-osx-x64.tar.gz`. On an
Intel Mac, build DRAW from source: see *Build it* in the
[README](https://github.com/grymmjack/DRAW#build-it).

## First launch

macOS blocks programs that are not signed by a registered developer: it calls them "damaged" or from an
"unidentified developer". In Terminal, go to the folder you unpacked DRAW into and run this once:

```sh
xattr -dr com.apple.quarantine .
./DRAW
```

If macOS still refuses, sign it yourself, then start it again:

```sh
codesign --force --deep --sign - ./DRAW
```

Keep the folder together: DRAW needs the `ASSETS` folder beside it.

`install-mac.command` is another way: it downloads the last release into `~/Applications/DRAW/`. Run it again to
update (it replaces that folder), or with `--uninstall` to remove it.

## Keys

- DRAW uses **Ctrl**, not Cmd, on the Mac too: `Ctrl+S` saves, `Ctrl+Z` undoes.
- **Option** is what the manual calls `Alt`. Option+click picks the foreground color, with the drawing tools.
- Window managers such as Rectangle take `Ctrl+Option` keys for themselves, so those never reach DRAW. Change them in
  that program, or in DRAW under **EDIT > CUSTOMIZE CONTROLS**.
- On a trackpad, click with two fingers for the right button.

## Files

Settings are in `~/Library/Application Support/DRAW/`. `./DRAW --dirs` lists every folder DRAW uses.
