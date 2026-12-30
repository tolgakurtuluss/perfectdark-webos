# Changelog

## 0.0.3
- DualSense and other gamepads: the TV's SDL already recognised the DualSense, but it never loaded the community controller list, because the list's lines are marked for Linux and SDL on the TV calls its platform "webOS". The package now carries the community list ([SDL_GameControllerDB](https://github.com/mdqinc/SDL_GameControllerDB)) and the game loads it: Xbox, DualShock, DualSense, Switch Pro, Logitech and hundreds of other USB and Bluetooth pads.
- A pad that isn't in the list gets a common generic layout, so it still plays, and its buttons can be changed in the game's controls menu. A `gamecontrollerdb.txt` of your own in the data folder is loaded too.
- The TV remote and the TV's virtual pads are not taken as gamepads.
- `pd-webos.log` names every pad, how it was recognised (known pad, generic layout or not used) and the first 40 gamepad buttons pressed.
- Not tried on the TV yet with real pads.

## 0.0.2
- The bundled SDL 2.30.12 always loads, also when started from the TV menu (the binary uses DT_RPATH, so the TV's own SDL 2.0.10 can't take its place).
- The "ROM not found" error names the file, the folder, the ROM version and md5 the build needs, and what each file on the USB stick turned out to be.
- The data folder is the first writable one of `<app>/data`, `$HOME/perfectdark`, `/media/developer/temp/perfectdark` and `/tmp/perfectdark`. When started by hand as root, the app keeps its files writable for later starts from the TV menu.
- Tested on an LG 50UN73006LA (webOS 5): opens from the TV menu, 3D levels and menus draw, about half of one CPU core, closes cleanly.

## 0.0.1
- First test build: cross-compiled with Zig for 32-bit ARM webOS, OpenGL ES 3.0, ROM import from USB with md5 check and .v64/.n64 conversion, log file, remote control keys.
