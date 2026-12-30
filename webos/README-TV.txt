Perfect Dark port - LG webOS TV test build 0.0.3 (unofficial)

Built from the open-source PC port at github.com/fgsfdsfgs/perfect_dark
(commit a4b58e6) for 32-bit ARM webOS TVs. This package holds only the
program. It contains no ROM and no game data: you bring your own ROM.

1. Copy your own Perfect Dark N64 ROM, US "NTSC final" / Rev 1 version
   (md5 e03b088b6ac9e0080440efed07c1e40f), to a USB stick. Put it in the top
   folder or in a folder named "perfectdark". The name doesn't matter; .z64,
   .v64 and .n64 byte orders all work (the file must be exactly 32 MB).
2. Plug the stick into the TV and start the app. On first start it checks
   the ROM's md5 and copies it into the app's data folder as
   pd.ntsc-final.z64. After that the stick can be removed.
   Optional: pd.gbc (the Game Boy Color game) next to the ROM unlocks some
   cheats, like the Transfer Pak did.

Controls: a gamepad is recommended. DualSense, DualShock, Xbox, Switch Pro,
Logitech and hundreds of other USB and Bluetooth pads are recognised from
the community list packed with the app (gamecontrollerdb.txt). A pad that
isn't in the list gets a generic layout; change its buttons in the game's
controls menu. Your own gamecontrollerdb.txt in the data folder is loaded
too. The log names each pad and how it was recognised.
On the remote, the arrows move (and navigate menus), OK accepts, Back
cancels, Red fires, Green aims, Yellow reloads, Blue pauses.

The data folder is <app folder>/data. It holds the ROM copy, pd.ini
(settings), saves and the log files pd-webos.log and pd-webos.previous.log.
The game starts in a 960x540 window that the TV scales to full screen;
change Video.DefaultWidth / DefaultHeight / DefaultFullscreen in pd.ini.
Uninstalling or updating the app can remove the data folder: back up your
save files first.
