#!/bin/bash
# Packs the built port as an .ipk. Nothing from the game goes in: no ROM, no extracted data.
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
: "${SRC:?}" "${B:?}" "${SYS:?}"
APPID=$(python3 -c 'import json,sys;print(json.load(open(sys.argv[1]))["id"])' "$ROOT/webos/appinfo.json")
VER=$(python3 -c 'import json,sys;print(json.load(open(sys.argv[1]))["version"])' "$ROOT/webos/appinfo.json")
STAGE=$(mktemp -d); trap 'rm -rf "$STAGE"' EXIT
A=$STAGE/$APPID; mkdir -p "$A/lib" "$A/licenses"
llvm-strip -o "$A/pd" "$B/pd.armv7"; chmod 755 "$A/pd"
# Zig writes DT_RUNPATH; webOS needs DT_RPATH so the TV's old SDL can't win (see scripts/runpath-to-rpath.py)
python3 -I "$ROOT/scripts/runpath-to-rpath.py" "$A/pd"
readelf -d "$A/pd" | grep -q '(RPATH).*\$ORIGIN/lib' || { echo "ERROR: no RPATH" >&2; exit 1; }
cp "$SYS/lib/libSDL2-2.0.so.0" "$A/lib/"; chmod 755 "$A/lib/libSDL2-2.0.so.0"
cp "${WORK:-$ROOT/build}/gamecontrollerdb/gamecontrollerdb.txt" "$A/gamecontrollerdb.txt"
cp "$ROOT/webos/appinfo.json" "$ROOT/webos/icon.png" "$ROOT/webos/largeIcon.png" "$ROOT/webos/README-TV.txt" "$A/"
L=$A/licenses
cp "$ROOT/LICENSE" "$L/LICENSE-webos-port.txt"
cp "$SRC/LICENSE" "$L/LICENSE-perfect_dark-port.txt"
cp "$SRC/port/fast3d/LICENSE.txt" "$L/LICENSE-fast3d.txt"
cp "$ROOT/third_party/sdl2-webos/LICENSE.txt" "$L/LICENSE-SDL2.txt"
cp "${WORK:-$ROOT/build}/zlib/LICENSE" "$L/LICENSE-zlib.txt"
cp "${WORK:-$ROOT/build}/gamecontrollerdb/LICENSE" "$L/LICENSE-SDL_GameControllerDB.txt"
echo "minimp3 (github.com/lieff/minimp3): CC0 1.0 Universal (public domain dedication)." > "$L/LICENSE-minimp3.txt"
for f in "$L"/*; do [ -s "$f" ] || { echo "empty $f"; exit 1; }; done
if find "$A" -iname '*.z64' -o -iname '*.n64' -o -iname '*.v64' -o -iname '*.gbc' | grep -q .; then
  echo "ERROR: game data in package" >&2; exit 1; fi
ARES=$(command -v ares-package || echo "$ROOT/node_modules/.bin/ares-package")
mkdir -p "$ROOT/dist"; rm -f "$ROOT/dist/${APPID}_${VER}_arm.ipk"
"$ARES" --no-minify -o "$ROOT/dist" "$A"
( cd "$ROOT/dist" && sha256sum "${APPID}_${VER}_arm.ipk" > "${APPID}_${VER}_arm.ipk.sha256" && cat "${APPID}_${VER}_arm.ipk.sha256" )
