**DRAW on a laptop, as it should be.** Two fingers move the canvas and a pinch zooms, on a Mac. The window can be small, and the panels leave room for your picture. Sixel pictures have a preview, and there are **22 new films**.

Everything else is as in 3.5.0, a few hours older: **[see what is new there](https://github.com/grymmjack/DRAW/releases/tag/v3.5.0)**, with pictures and films. If you downloaded 3.5.0 before this page was here, get this one. The downloads are at the end of this page, under **Assets**.

**[▶ Video manual](https://www.youtube.com/playlist?list=PLBg0Wa1dzw5A)** · **[📖 Manual](https://github.com/grymmjack/DRAW/blob/main/docs/MANUAL.md)** · **[⌨ Cheatsheet](https://grymmjack.github.io/DRAW/cheatsheet.html)** · **[All changes](https://github.com/grymmjack/DRAW/blob/main/CHANGELOG.md#351)**

## On a Mac's trackpad

- **Two fingers** move the canvas, and it glides on a little after a flick. Over panels, lists and windows they scroll.
- **Pinch** to zoom at the pointer. It settles on a whole step, so pixels stay even.
- **Double-tap with two fingers** to fit the whole picture. Again, and you are back where you were.
- A Force Touch trackpad **ticks** under your finger when something you drag snaps.
- Three switches in SETTINGS > GENERAL. A mouse wheel works as before. [Manual, Ch. 11](https://github.com/grymmjack/DRAW/blob/main/docs/MANUAL/11-canvas-view.md#on-a-macs-trackpad)

The double-tap and the tick are brand new and not yet tried by hand: [tell us](https://github.com/grymmjack/DRAW/issues/172) how they feel.

## On a small screen

- The window goes down to about two thirds of the screen. Menus that don't fit are behind `>>`.
- Full screen on a screen 900 pixels high: the workspaces that come with DRAW no longer have panels made for a large one.
- A panel with no room no longer shows an outline and a red X over the menu bar.

## Sixel, with a preview

EXPORT SIXEL opens the EXPORT window: pick the colors, DITHER %, the scale, and see the picture and the size of the file before you save. 🎬 [Sixel, pixels in a terminal](https://youtu.be/bTAREOYWdU8)

## New films

- 🎬 [Make your own theme](https://www.youtube.com/playlist?list=PLGpyg563mt7g): ten films, from the first color to a theme you can give away
- 🎬 [UX for your own programs](https://www.youtube.com/playlist?list=PLWoV6m7eQpro): eleven films. Windows, sliders and buttons for your own QB64-PE program

## Fixed in THEME EDIT

- Colors saved in a theme with a `COLORS=` line stay exactly as you picked them.
- An open window takes a changed color at once.
- A theme without a picture for a button shows DEFAULT's, not a black square.

## How to start it

- **Windows:** unzip, run `DRAW.exe`. If Windows warns: *More info*, *Run anyway*.
- **macOS** (Apple Silicon): `tar xzf DRAW-osx-x64.tar.gz`, then once `xattr -dr com.apple.quarantine .` in that folder, then `./DRAW`
- **Linux:** `tar xzf DRAW-lnx-x64.tar.gz`, then `./DRAW`

Thanks to [michael-lazar](https://github.com/michael-lazar), whose report started all the laptop work.
