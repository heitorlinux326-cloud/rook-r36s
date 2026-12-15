# Rook for R36S (PortMaster port)

A PortMaster port of [Rook](https://github.com/AsyncFinn/rook), the open-source
offline Roblox engine reimplementation, for the R36S handheld running
dArkOSRE / ArkOS-family firmware (KMSDRM, no Wayland/X11).

**Download:** get `rook.zip` from the [latest release](../../releases/latest)
and copy it **without extracting** to `roms/tools/PortMaster/autoinstall/`
on the SD card. Open PortMaster to install, then launch **Rook** from the
Ports menu. An example place is included so you can test video output right
away. To play your own game, put your `.rbxl` file in `ports/rook/places/`
(the first file in that folder is the one that opens).

> ⚠️ Compiled and tested headless (engine/Luau/physics under ARM emulation),
> but **not yet tested on a physical R36S**. If you get a black screen or it
> drops back to the menu, check `ports/rook/log.txt` on the card.

## What's different from upstream Rook

- **SDL2 frontend** (`crates/rook-client/src/sdl.rs`, behind the `sdl`
  feature): upstream uses winit, which has no KMSDRM backend, so it cannot
  open a window on ArkOS-family firmware. The SDL2 frontend renders
  offscreen with wgpu/GLES and presents each 640×480 frame through an SDL2
  streaming texture on the `kmsdrm` video driver — the same video path
  PortMaster ports use. It activates automatically when there is no
  `WAYLAND_DISPLAY`/`DISPLAY` (or with `ROOK_SDL=1`); desktop behavior is
  unchanged.
- **wgpu GLES backend enabled** (upstream is Vulkan-only; the Mali-G31 has
  no usable Vulkan via Panfrost) and device limits clamped to what the
  adapter reports.
- Default window 640×480, quality 1, 30 FPS cap in the launcher.
- Gamepad input via SDL game controller + gptokeyb mapping (`rook.gptk`).

The full change set is in [`r36s.patch`](r36s.patch) (applies to the Rook
source tree). The PortMaster launcher and metadata are in [`port/`](port/).

## Notes

- Rook runs places **offline** from `.rbxl`/`.rbxlx` files you own (e.g.
  saved from Roblox Studio via File → Save to File). It does not connect to
  Roblox servers and ships with no Roblox content.
- 1 GB of RAM limits place size; simple places (obbies, tycoons, small
  maps) work best. Rook's GUI support is still a work in progress upstream.
- Exit with Select+Start.

## License

Rook is Apache-2.0 (see the licenses folder inside the release zip). This
port's patch and packaging follow the same license.
