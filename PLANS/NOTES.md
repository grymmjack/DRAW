# NOTES 

## FILM GRAIN

Create code effect that actually looks like film grain
and that can be automated through the timeline x-sheet.
Where noise, artifacts, jitter, and offsets, washout, warp, 
etc. can exist.


## VIGNETTE

- Add [COLOR] - default to black


## MOSAIC / TESSALATE
- Add [x] Use custom size:
  - Add Width:  [____]
  - Add Height: [____]




## CANVAS PRESENTATIONS

original idea:
for the later bin - modify canvas recording to include the entire program window and mouse movements so that the process and tooling changes and hot keys are displayed (hotkey display can be simply skinned/themed and positioned in a corner or put somehwere) and mouse buttons and movements. so that the entire process can be captured. also gif export is fine but it's kinda crapppy quality. definitely need ffmpeg like export with mp4 or such, something small and easy to share online... for tools that support pressure and gestures and things would want those too. so like an input dashboard with overlays that were small and semi-transparent of keyboard, mouse, pen/tablet. make sense? if it was not too difficult adding an insert pause / comment tool also would be nice. like speech bubbles, that can type themselves out in a format/font that we configure and point to things on canvas, then be hidden/erased - so basically a paint-walkthrough or how-to could be made just using the program itself. that would be AMAZINGLY helpful for me to make the tutorial videos i've been wanting to make too. we can plan this out and make it more robust but please capture.

What you want:

A recording of the whole DRAW window, including panels, menus and tool changes
Small see-through overlays for keys, mouse and pen (with pressure), themed and placed where you like
Pauses and speech bubbles that type themselves out, point at the canvas, then disappear
A small, good-looking video such as MP4 that's easy to share
What DRAW has now: canvas recording saves one picture per undo step and nothing else. This would be a second recorder beside it, running in real time. We already have a callout tool, and DRAW already reads key names and pen pressure, so some of the pieces exist.

My main idea: save the keys, mouse and pen separately from the picture. Then you could move or restyle the overlays, fix a typo in a bubble, or add a pause afterwards without recording again. That would suit tutorials well.

To work out when we plan it:

Making the MP4: DRAW runs with nothing else installed, so we'd use ffmpeg if you have it, download it when needed, or build in a small encoder.
Sound: your voice, DRAW's own sounds, or silent?
Bubbles: add them while recording, afterwards on a timeline, or both?
Speed: can we capture the whole window at 4K without slowing down your painting? I'd measure that first, because the rest depends on it.
No need to answer these now.