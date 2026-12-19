#!/usr/bin/env python3
"""The pointer the X server shows right now: "<w> <h> <hotx> <hoty> <hash> <name>" (XFixes).

QA can see DRAW's own idea of the cursor in the dump (CURSOR <id>); this is what the
user sees, whoever set it last. $DISPLAY picks the server.
"""
import ctypes
import hashlib
import sys


class Image(ctypes.Structure):
    _fields_ = [("x", ctypes.c_short), ("y", ctypes.c_short),
                ("width", ctypes.c_ushort), ("height", ctypes.c_ushort),
                ("xhot", ctypes.c_ushort), ("yhot", ctypes.c_ushort),
                ("serial", ctypes.c_ulong), ("pixels", ctypes.POINTER(ctypes.c_ulong)),
                ("atom", ctypes.c_ulong), ("name", ctypes.c_char_p)]


x11 = ctypes.CDLL("libX11.so.6")
xfixes = ctypes.CDLL("libXfixes.so.3")
x11.XOpenDisplay.restype = ctypes.c_void_p
x11.XOpenDisplay.argtypes = [ctypes.c_char_p]
xfixes.XFixesGetCursorImage.restype = ctypes.POINTER(Image)
xfixes.XFixesGetCursorImage.argtypes = [ctypes.c_void_p]
dpy = x11.XOpenDisplay(None)
if not dpy:
    sys.exit("x-cursor: no display")
im = xfixes.XFixesGetCursorImage(dpy)
if not im:
    sys.exit("x-cursor: no cursor image")
im = im.contents
px = b"".join((im.pixels[i] & 0xFFFFFFFF).to_bytes(4, "little") for i in range(im.width * im.height))
print(im.width, im.height, im.xhot, im.yhot, hashlib.sha1(px).hexdigest()[:12], (im.name or b"").decode() or "-")
