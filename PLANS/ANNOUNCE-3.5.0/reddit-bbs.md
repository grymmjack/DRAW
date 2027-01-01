**Title:** I made a free art editor that draws ANSI, ansimations and RIPscrip screens with clickable buttons, and plays them back at 2400 baud

---

I've been building DRAW, a free and open source art editor for Windows, Linux and macOS. It started with pixel art, but I keep adding the things I missed from the BBS days. Version 3.5.0 just came out, and a lot of it is for people who run a board or draw for one.

**ANSI and ASCII**

* Shades and blocks on the F-keys, half-block painting, iCE colors, 9-pixel letters, 80x25 and 80x50
* Lines, boxes, fills and gradients that come out as real characters
* SAUCE: title, author, group, date and comments, with an editor
* Opens .ans, .asc, .nfo, .diz, .xb, .bin, .tnd, .adf, .idf and PCBoard .pcb. Saves .ans, .asc, .xb, .bin, .nfo and .diz
* 3757 TheDraw fonts included, with search and favorites
* Turn any picture into ANSI or ASCII, then touch it up by hand

**RIPscrip**

* Draw a RIP screen with normal tools. Each stroke is recorded as RIP commands, and you see what a caller would see
* Add buttons and mouse regions: set the label, the hotkey, and what it sends to the board (`^M` is Enter)
* Opens and saves .rip, and can rewrite a long recording into a shorter one that draws the same picture

**Ansimation**

* Draw it frame by frame, or record yourself drawing and export that
* Only the cells that change are written, and it's paced for the baud rate you choose
* Opens animated .ans files as frames you can edit

**Modem preview**

My favorite. It plays your ANSI or RIP screen byte by byte, at 300 baud and up. Pause it, step through the codes one at a time, or save the loading as an animated GIF.

It does PETSCII and teletext as well.

**Links**

* Download, with pictures: https://github.com/grymmjack/DRAW/releases/tag/v3.5.0
* Short films: [your first ANSI screen](https://youtu.be/xQVex1QMkbA), [draw a RIP screen](https://youtu.be/A0Y4k7WSb9Y), [buttons on a RIP screen](https://youtu.be/MqwccWRCkr0), [ANSI that moves](https://youtu.be/LLBpCcxRk10), [over the modem](https://youtu.be/0RdO1-_wXGg) (scripted and filmed by Claude, an AI, using the real program)
* Source: https://github.com/grymmjack/DRAW (MIT, written in QB64-PE, a modern BASIC)

If you run a board: which file types or color codes does your software need that are missing here? And if you have old .rip or .ans files that come out wrong, I'd love to see them.
