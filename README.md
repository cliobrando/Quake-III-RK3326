# Quake III Arena for RK3326 handhelds

*Quake III Arena* (1999) running natively on handheld consoles with the Rockchip RK3326, **with Vulkan**. The engine is
[Quake3e](https://github.com/ec-/Quake3e), built for the Cortex-A35. Its Vulkan renderer talks to the Mali-G31 directly and
reaches the limit of the screen, where the OpenGL version stayed at about 43.

**You need your own copy of the game.** The files `pak0.pk3` to `pak8.pk3` come from the CD and the last patch, from Steam or from GOG. No game data is included, and please don't ask for it.

| ![Quake III Arena for RK3326 handhelds](media/screenshot.png) | ![Quake III Arena for RK3326 handhelds](media/screenshot2.png) |
|---|---|

*Both pictures were taken on the console itself.*

[![Support me on Ko-fi](https://img.shields.io/badge/Ko--fi-Support%20my%20work-ff5e5b?logo=ko-fi&logoColor=white)](https://ko-fi.com/kisos)

## Benchmarks

Measured on an R36 Ultra (RK3326, 4× Cortex-A35, Mali-G31, 720×720) with the game's own demos at full speed (`timedemo`),
processor and graphics chip at their highest speed, menu closed. The screen shows about 60 pictures per second, so
**60 is the most that can be measured**.

| Renderer | Demo `four`, two runs |
|---|---|
| Earlier build, OpenGL through gl4es | 43.5 / 41.7 fps |
| The same new engine, OpenGL through gl4es | 44.3 / 42.4 fps |
| **This build, Vulkan** | **59.7 / 59.8 fps** |

So the gain comes from Vulkan, not from the newer engine. The pictures of both renderers were compared at two moments of the
demo and look the same.

The gamepad support added later costs nothing: 59.7 fps with it, 59.6 without, one after the other. Two more runs through
the start script gave 55.5 and 59.3 fps.

*Measured in December 2026 with kernel 7.3.*

## Install

1. Download **`quake3-rk3326.zip`** from the [releases](https://github.com/cliobrando/Quake-III-RK3326/releases).
2. Unpack it into the `ports` folder of your games card, then add your game files. It should look like this:

   ```
   ports/
   ├── Quake3e.sh
   └── quake3e/
       ├── quake3e.aarch64
       ├── quake3e_vulkan_aarch64.so
       └── baseq3/
           ├── pak0.pk3      ← yours
           ├── …
           └── pak8.pk3      ← yours
   ```
3. Restart the console or refresh the games list, then start the game from **Ports**.

### What the console needs

- An RK3326 with a 64-bit system based on ArkOS or dArkOS that has PortMaster installed
- SDL2 with KMSDRM **and Vulkan**, a 64-bit Mali driver with Vulkan for the display (`VK_KHR_display`), and glibc 2.34 or newer

Many older systems have a Mali driver without Vulkan. The game can't start there.

**So far it was tested on the R36 Ultra only** (720×720). The scripts ask PortMaster for the size of the screen, so other
consoles should work too. If you try one, please open an issue and say how it went.

## Controls

| Button | In the game |
|---|---|
| Left stick | move |
| Right stick | look |
| R2 | fire |
| L2 or A button | jump |
| L1 / R1, or D-pad left / right | previous / next weapon |
| B button or D-pad down | crouch |
| X button | use the item |
| Y button, or press the right stick | zoom |
| D-pad up | taunt |
| Press the left stick | walk |
| Select | scores |
| Start | menu |

In the menus: D-pad or a stick to choose, A button to confirm, B button or Select to go back.

**The sticks turn too fast or too slowly?** Change **Setup > Controls > Look > Mouse Speed**. A and B follow the console's
own setting for the two buttons.

## It doesn't start

Look into `ports/quake3e/log.txt`. *No game data* means that `pak0.pk3` is not in `baseq3/`. If it ends after
*Initializing Vulkan display*, the system's Mali driver or SDL2 has no Vulkan.

## What was changed

- **Real gamepad support.** Quake3e contains some, but it is switched off and the sticks don't work. It is completed here:
  the sticks move and aim smoothly (a small movement turns slowly, a full one 180° per second), the buttons work in the menus,
  and no helper program is needed that pretends to be a mouse: [`source/gamepad.patch`](source/gamepad.patch)
- **Closing works from outside.** When a menu or a hotkey asked the game to close, it could hang forever inside the graphics
  driver, because it shut the renderer down in the middle of a picture. Now it finishes the picture first and closes in under
  a second: [`source/close-from-outside.patch`](source/close-from-outside.patch)
- Compiled for the Cortex-A35, with the Vulkan renderer only
- Menu and console grow with the screen

## Build it yourself

On a Linux PC with git and Docker:

```
source/build.sh
```

It fetches Quake3e at the exact version used here, applies the two patches and builds it.

## Credits and licences

- **Quake3e** by Eugene (ec-) and contributors, GPL 2; based on ioquake3
- *Quake III Arena* belongs to id Software, which released the engine's source under the GPL. This is an unofficial fan
  project.
- My scripts and patches are under the [GPL 2](LICENSE), like the engine.

If you enjoy it, you can [support my work on Ko-fi](https://ko-fi.com/kisos). It pays for the work on these handhelds, not
for the game: everything here is free.
