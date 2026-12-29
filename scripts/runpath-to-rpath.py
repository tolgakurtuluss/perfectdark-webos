#!/usr/bin/env python3
"""Turn DT_RUNPATH into DT_RPATH in a 32-bit little-endian ELF, in place.

webOS starts apps from the TV menu with LD_LIBRARY_PATH listing /usr/lib first.
LD_LIBRARY_PATH beats DT_RUNPATH but not DT_RPATH, so with RUNPATH the TV's old
SDL 2.0.10 is loaded instead of the bundled one. Zig's linker always writes
RUNPATH for executables (it ignores --disable-new-dtags), so we change the tag
after linking.
"""
import struct
import sys

DT_NULL, DT_RPATH, DT_RUNPATH, PT_DYNAMIC = 0, 15, 29, 2


def main(path):
    data = bytearray(open(path, 'rb').read())
    if data[:4] != b'\x7fELF' or data[4] != 1 or data[5] != 1:
        raise SystemExit('not a 32-bit little-endian ELF: ' + path)
    e_phoff, = struct.unpack_from('<I', data, 28)
    e_phentsize, e_phnum = struct.unpack_from('<HH', data, 42)
    changed = 0
    for i in range(e_phnum):
        p_type, p_offset, _, _, p_filesz = struct.unpack_from('<IIIII', data, e_phoff + i * e_phentsize)
        if p_type != PT_DYNAMIC:
            continue
        for off in range(p_offset, p_offset + p_filesz, 8):
            tag, = struct.unpack_from('<i', data, off)
            if tag == DT_NULL:
                break
            if tag == DT_RPATH:
                raise SystemExit('already has DT_RPATH')
            if tag == DT_RUNPATH:
                struct.pack_into('<i', data, off, DT_RPATH)
                changed += 1
    if changed != 1:
        raise SystemExit('expected exactly one DT_RUNPATH, found %d' % changed)
    open(path, 'wb').write(data)
    print('DT_RUNPATH -> DT_RPATH in', path)


if __name__ == '__main__':
    main(sys.argv[1])
