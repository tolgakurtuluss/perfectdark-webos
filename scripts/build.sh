#!/bin/bash
# Builds the Perfect Dark port for 32-bit ARM LG webOS TVs and packs an .ipk.
# Usage: scripts/build.sh            (output: dist/com.tk.perfectdark_<ver>_arm.ipk)
# Needs: git, cmake, make, python3 with the `ziglang` pip package (0.17.1),
#        llvm-strip, ares-package (npm @webos-tools/cli) on PATH or in node_modules.
# No game data is downloaded or packed: players bring their own ROM.
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
WORK=${WORK:-$ROOT/build}
UPSTREAM_URL=https://github.com/fgsfdsfgs/perfect_dark
UPSTREAM_REV=a4b58e6dd14d5842d588e9841efa8bceb8b86fc3
ZLIB_TAG=v1.3.1
# community gamepad list (mdqinc/SDL_GameControllerDB), packed next to the program
GCDB_REV=ad9777100860e892d4970b7061e0efddd08f9f8a
GCDB_SHA256=c1f20cc2d80da42dcd056aaa95b4f1f1faa40eee7bb1bc8584b9633919b913b8
GCDB_LICENSE_SHA256=97f35b302b361680ec1e891e95d2d52097bb95abff361434916d99dc1305f127
PY=${ZIG_PYTHON:-python3}
VER=$(python3 -c 'import json,sys;print(json.load(open(sys.argv[1]))["version"])' "$ROOT/webos/appinfo.json")
J=$(nproc)
mkdir -p "$WORK"

# 1. cross compiler wrappers (Zig: softfp ARMv7 for webOS, glibc symbols <= 2.17)
TC=$WORK/tc; mkdir -p "$TC"
FLAGS="-target arm-linux-gnueabi.2.17 -mcpu=cortex_a9 -mfloat-abi=softfp -mfpu=neon -fno-sanitize=all"
for t in cc c++; do printf '#!/bin/sh\nexec %s -m ziglang %s %s "$@"\n' "$PY" "$t" "$FLAGS" > "$TC/zig-$t"; done
for t in ar ranlib; do printf '#!/bin/sh\nexec %s -m ziglang %s "$@"\n' "$PY" "$t" > "$TC/zig-$t"; done
chmod +x "$TC"/zig-*
SYS=$WORK/sysroot
cat > "$TC/toolchain.cmake" <<EOT
set(CMAKE_SYSTEM_NAME Linux)
set(CMAKE_SYSTEM_PROCESSOR arm)
set(CMAKE_C_COMPILER $TC/zig-cc)
set(CMAKE_CXX_COMPILER $TC/zig-c++)
set(CMAKE_AR $TC/zig-ar)
set(CMAKE_RANLIB $TC/zig-ranlib)
set(CMAKE_FIND_ROOT_PATH $SYS)
set(CMAKE_FIND_ROOT_PATH_MODE_PROGRAM NEVER)
set(CMAKE_FIND_ROOT_PATH_MODE_LIBRARY ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_INCLUDE ONLY)
EOT

# 2. sysroot: static zlib + SDL-webOS 2.30.12 (vendored, zlib license)
mkdir -p "$SYS/lib" "$SYS/include"
if [ ! -f "$SYS/lib/libz.a" ]; then
  [ -d "$WORK/zlib" ] || git clone -q --depth 1 -b "$ZLIB_TAG" https://github.com/madler/zlib "$WORK/zlib"
  cmake -S "$WORK/zlib" -B "$WORK/zlib/b" -DCMAKE_TOOLCHAIN_FILE="$TC/toolchain.cmake" -DCMAKE_BUILD_TYPE=Release >/dev/null
  cmake --build "$WORK/zlib/b" -j"$J" --target zlibstatic >/dev/null
  cp "$WORK/zlib/b/libz.a" "$SYS/lib/"; cp "$WORK/zlib/zlib.h" "$WORK/zlib/b/zconf.h" "$SYS/include/"
fi
cp -r "$ROOT/third_party/sdl2-webos/include/SDL2" "$SYS/include/"
cp "$ROOT/third_party/sdl2-webos/lib/libSDL2-2.0.so.0" "$SYS/lib/"

# 2b. the community gamepad list and its license, at a pinned commit
GCDB=$WORK/gamecontrollerdb; mkdir -p "$GCDB"
for f in gamecontrollerdb.txt:$GCDB_SHA256 LICENSE:$GCDB_LICENSE_SHA256; do
  name=${f%%:*}; sum=${f##*:}
  if ! echo "$sum  $GCDB/$name" | sha256sum -c --status - 2>/dev/null; then
    curl -fsSL -o "$GCDB/$name" "https://raw.githubusercontent.com/mdqinc/SDL_GameControllerDB/$GCDB_REV/$name"
    echo "$sum  $GCDB/$name" | sha256sum -c -
  fi
done

# 3. upstream port at a pinned commit + webOS patch
SRC=$WORK/perfect_dark
if [ ! -d "$SRC/.git" ]; then
  git init -q "$SRC"; git -C "$SRC" remote add origin "$UPSTREAM_URL"
  git -C "$SRC" fetch -q --depth 1 origin "$UPSTREAM_REV"; git -C "$SRC" checkout -q FETCH_HEAD
  git -C "$SRC" apply "$ROOT/patches/perfectdark-webos.patch"
fi

# 4. configure + build
B=$WORK/pd-build
cmake -S "$SRC" -B "$B" -G "Unix Makefiles" -DCMAKE_TOOLCHAIN_FILE="$TC/toolchain.cmake" \
  -DCMAKE_BUILD_TYPE=RelWithDebInfo -DWEBOS=ON -DPD_WEBOS_VERSION="$VER" \
  -DSDL2_INCLUDE_DIR="$SYS/include/SDL2" -DSDL2_LIBRARY="$SYS/lib/libSDL2-2.0.so.0" \
  -DZLIB_LIBRARY="$SYS/lib/libz.a" -DZLIB_INCLUDE_DIR="$SYS/include" \
  -DGL_LIBRARY=dl "-DEXTRA_LIBRARIES=m;dl;pthread" \
  -DCMAKE_EXE_LINKER_FLAGS="-Wl,--allow-shlib-undefined" >/dev/null
cmake --build "$B" -j"$J"

# 5. pack
WORK=$WORK SRC=$SRC B=$B SYS=$SYS "$ROOT/scripts/make-ipk.sh"
