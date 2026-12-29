# Changelog

## 0.0.2
- The bundled SDL 2.30.12 always loads, also when started from the TV menu (the binary uses DT_RPATH, so the TV's own SDL 2.0.10 can't take its place).
- The "ROM not found" error names the file, the folder, the ROM version and md5 the build needs, and what each file on the USB stick turned out to be.
- The data folder is the first writable one of `<app>/data`, `$HOME/perfectdark`, `/media/developer/temp/perfectdark` and `/tmp/perfectdark`. When started by hand as root, the app keeps its files writable for later starts from the TV menu.
- Tested on an LG 50UN73006LA (webOS 5): opens from the TV menu, 3D levels and menus draw, about half of one CPU core, closes cleanly.

## 0.0.1
- First test build: cross-compiled with Zig for 32-bit ARM webOS, OpenGL ES 3.0, ROM import from USB with md5 check and .v64/.n64 conversion, log file, remote control keys.
