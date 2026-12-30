# Perfect Dark for LG webOS TVs

An unofficial build of the open-source [Perfect Dark PC port](https://github.com/fgsfdsfgs/perfect_dark) for 32-bit ARM LG webOS TVs. It runs natively on the TV with OpenGL ES 3.0. You don't need a PC to play.

**No game data is included.** You need your own Perfect Dark N64 ROM.

<p>
  <img src="docs/screenshots/title.png" width="32%" alt="Title screen on an LG TV">
  <img src="docs/screenshots/menu.png" width="32%" alt="Menu on an LG TV">
  <img src="docs/screenshots/gameplay.png" width="32%" alt="Gameplay on an LG TV">
</p>

*Screenshots from an LG 50UN73006LA (webOS 5).*

## Status

Test build. On an LG 50UN73006LA (webOS 5.x) it opens from the TV menu, draws 3D levels and menus, uses about half of one CPU core and closes cleanly. No other TV models or webOS versions have been tested yet. Reports are welcome in the issues.

## What you need

- A rooted LG webOS TV, or one in Developer Mode, that can install `.ipk` files (for example through Homebrew Channel).
- Your own **US NTSC final (Rev 1 / v1.1)** Perfect Dark ROM, exactly 32 MB, with md5 `e03b088b6ac9e0080440efed07c1e40f`. Other versions (NTSC 1.0, PAL, Japanese) don't work with this build.
- A gamepad is recommended.

## Install

1. Download `com.tk.perfectdark_<version>_arm.ipk` from [Releases](../../releases) and install it on the TV.
2. Copy your ROM to a USB stick, either in the top folder or in a folder named `perfectdark`. The file name doesn't matter. `.z64`, `.v64` and `.n64` byte orders all work.
3. Plug in the stick and start **Perfect Dark (port)**. On first start the app checks the ROM's md5 and copies it to its data folder as `pd.ntsc-final.z64`. You can remove the stick afterwards.

Optional: put `pd.gbc` (the Game Boy Color game) next to the ROM to unlock some cheats, like the Transfer Pak did.

## Controls

A gamepad works like an Xbox pad on the PC port. The package carries the community gamepad list ([SDL_GameControllerDB](https://github.com/mdqinc/SDL_GameControllerDB)), so DualSense, DualShock, Xbox, Switch Pro, Logitech and hundreds of other USB and Bluetooth pads are recognised. A pad that isn't in the list gets a common generic layout, and you can change its buttons in the game's controls menu. To add your own mappings, put a `gamecontrollerdb.txt` in the data folder. The log names every pad, how it was recognised and the first 40 buttons pressed. The TV remote is not taken as a gamepad.

On the TV remote:

| Remote | Action |
|---|---|
| Arrows | Move, menu navigation |
| OK | Accept |
| Back | Cancel |
| Red | Fire |
| Green | Aim |
| Yellow | Reload |
| Blue | Pause |

## Files on the TV

The app uses the first folder it can write to: `<app folder>/data`, then `$HOME/perfectdark`, then `/media/developer/temp/perfectdark`, then `/tmp/perfectdark` (this last one is cleared on reboot). That folder holds the ROM copy, `pd.ini` (settings), save files and the logs `pd-webos.log` and `pd-webos.previous.log`. The log says which folder was chosen and why.

If you ever start the app by hand as root over SSH, it keeps its files writable so later starts from the TV menu still work.

The game opens in a 960x540 window that the TV scales to full screen. You can change `Video.DefaultWidth`, `Video.DefaultHeight` and `Video.DefaultFullscreen` in `pd.ini`.

Back up your save files before uninstalling or updating the app.

## Building

The build runs on Linux. GitHub Actions builds every push, and a version bump in `webos/appinfo.json` on `main` publishes a release.

```sh
python3 -m pip install ziglang==0.17.1
npm install --no-save @webos-tools/cli@3
sudo apt-get install -y cmake llvm
scripts/build.sh
```

`scripts/build.sh` fetches the upstream port at a pinned commit, applies `patches/perfectdark-webos.patch`, builds zlib, cross-compiles with Zig for `arm-linux-gnueabi` (softfp, ARMv7, glibc 2.17 symbols) and packs `dist/com.tk.perfectdark_<version>_arm.ipk` with its `.sha256`.

What the patch changes:
- webOS glue in `port/src/webos.c`: data folder choice, log file, ROM import from USB with md5 check and byte-order conversion, remote keys, input and memory logging.
- Gamepads in `port/src/webos_pads.c`: loads the community list's Linux lines (SDL-webOS calls its platform "webOS", so SDL would skip them), gives unknown pads a generic layout, skips the TV's remotes and virtual pads, and logs each pad.
- An OpenGL ES 3.0 context is requested first, with a 960x540 windowed default.
- The NEON paths in the audio mixer and minimp3 are turned off on 32-bit ARM (AArch64-only intrinsics and a clang backend crash).
- A `WEBOS` CMake option with an `$ORIGIN/lib` rpath. `scripts/runpath-to-rpath.py` turns Zig's DT_RUNPATH into DT_RPATH, because webOS lists `/usr/lib` first in `LD_LIBRARY_PATH`.

## Credits and license

- The [Perfect Dark PC port](https://github.com/fgsfdsfgs/perfect_dark) by fgsfds and contributors, built on the n64decomp Perfect Dark decompilation (MIT).
- [SDL-webOS](https://github.com/webosbrew/SDL-webOS) by webosbrew (zlib).
- This repository's own files are under the MIT license. See [THIRD_PARTY.md](THIRD_PARTY.md).

Perfect Dark is a trademark of its owners. This project is not affiliated with or endorsed by them, and it contains no game data.
