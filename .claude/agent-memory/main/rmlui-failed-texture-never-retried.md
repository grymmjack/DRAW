---
name: rmlui-failed-texture-never-retried
description: RmlUi keeps a texture that failed to load as failed for good; a host-answered picture needs a placeholder handle first (UX library, <img src="theme:...">)
metadata:
  type: reference
---

[Linux; the library is OS-agnostic] RmlUi 6.3's `FileTextureDatabase` marks a texture whose `LoadTexture`
returned 0 as `load_texture_failed`, and `ReleaseTextures()` only resets entries that have a handle - so a
picture the host answers *after* the first layout never shows. `Render::LoadTexture` in
`UX/native/ux_rml.cpp` returns a 1x1 see-through texture for `scheme:NAME` until `uxr_image_add`, then
`host_imgs_again` sets each `<img>`'s `src` again so it takes its own size. Test `UX/TEST/UX-PICTURE.BAS`.

A form that is loaded again starts scrolled to the top: `UX_scroll&` before, `UX_scroll&` / `UX_reveal%` after.
