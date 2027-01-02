"""Tint a black-and-white Xcursor theme to gruvbox, in place.

usage: cursor.py <palette.json> <cursors directory>
"""

import json
import os
import struct
import sys

palette = json.load(open(sys.argv[1]))
rgb = {name: [int(c[i : i + 2], 16) for i in (1, 3, 5)] for name, c in palette.items()}
IMAGE = 0xFFFD0002


def tint(pixel):
    b, g, r, a = pixel  # premultiplied by alpha
    if a == 0:
        return pixel
    b, g, r = (min(255, c * 255 // a) for c in (b, g, r))
    spread = max(r, g, b) - min(r, g, b)
    if spread > 80:  # coloured parts: red "no" sign, cyan hourglass sand
        target = rgb["red" if r > b else "aqua"]
    else:  # black outline to white fill
        t = (r + g + b) / 765
        target = [d + (l - d) * t for d, l in zip(rgb["bg0_h"], rgb["fg0"])]
    r, g, b = (round(c * a / 255) for c in target)
    return bytes((b, g, r, a))


for entry in os.scandir(sys.argv[2]):
    if entry.is_symlink() or not entry.is_file():
        continue
    data = bytearray(open(entry.path, "rb").read())
    if data[:4] != b"Xcur":
        continue
    header, _, count = struct.unpack_from("<III", data, 4)
    for i in range(count):
        kind, _, start = struct.unpack_from("<III", data, header + i * 12)
        if kind != IMAGE:
            continue
        width, height = struct.unpack_from("<II", data, start + 16)
        for at in range(start + 36, start + 36 + width * height * 4, 4):
            data[at : at + 4] = tint(bytes(data[at : at + 4]))
    os.chmod(entry.path, 0o644)
    open(entry.path, "wb").write(data)
