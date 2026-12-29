# The Retina patch for old QB64-PE (history)

**Do not apply this patch.** It was for QB64-PE before GLFW (`internal/c/libqb.cpp`), where every
program was blurry on a Retina Mac newer than Catalina. DRAW needs a QB64-PE with GLFW, which
does not have that code.

What it was: the runtime drew at twice the size only when `kern.osrelease` began with `19.`
(Catalina), so on later systems macOS stretched the picture. The patch made that `>= 19`.

What holds today about Retina sizes is in [UPSTREAM.md](../UPSTREAM.md).
