"""Recolour GNOME Shell's own stylesheet to gruvbox.

usage: gnome-shell.py <palette.json> <gnome-shell-dark.css> <overrides.css>

Starting from the installed version's stylesheet, rather than a list of
selectors, covers every widget and keeps working when GNOME renames classes.
Hand-written design goes in gnome-shell.css, which is appended to the result.
"""

import json
import re
import sys

palette = json.load(open(sys.argv[1]))
css = open(sys.argv[2]).read()
overrides = open(sys.argv[3]).read()

# GNOME's greys, by brightness (0-255), to the gruvbox ramp
GREYS = [
    (0x24, "bg0_h"),
    (0x3C, "bg0"),
    (0x42, "bg0_s"),
    (0x50, "bg1"),
    (0x62, "bg2"),
    (0x80, "bg3"),
    (0xAC, "fg4"),
    (0xC8, "fg3"),
    (0xE0, "fg2"),
    (0x100, "fg1"),
]


def convert(r, g, b):
    """The gruvbox colour standing in for an Adwaita one."""
    if max(r, g, b) - min(r, g, b) <= 24:
        level = (r + g + b) / 3
        return palette[next(name for limit, name in GREYS if level < limit)]
    if r > 200 and g > 100:  # recording/sharing indicators, warnings
        return palette["orange" if g < 0x98 and b < 0x40 and r > 0xE0 else "yellow"]
    if r > g and r > b:
        return palette["red"]
    return palette["blue"]


def hex_colour(match):
    value = match[1]
    return convert(*(int(value[i : i + 2], 16) for i in (0, 2, 4)))


def rgba_colour(match):
    r, g, b = (int(v) for v in match[1].split(","))
    if r == g == b == 0:  # shades and shadows stay black
        return match[0]
    new = convert(r, g, b).lstrip("#")
    r, g, b = (int(new[i : i + 2], 16) for i in (0, 2, 4))
    return f"rgba({r}, {g}, {b}, {match[2]})"


css = css.replace("-st-accent-fg-color", palette["bg0_h"])
css = css.replace("-st-accent-color", palette["yellow"])
css = re.sub(r"#([0-9a-fA-F]{6})\b", hex_colour, css)
css = re.sub(r"rgba\((\d+, \d+, \d+), ([\d.]+)\)", rgba_colour, css)
css = re.sub(r":\s*(?:white|black);", lambda m: f": {palette['fg1' if 'white' in m[0] else 'bg0_h']};", css)

# Square corners, and no soft shadows: gnome-shell.css draws hard ones
css = re.sub(r"(border-radius:)[^;}]*?( !important)?;", r"\1 0\2;", css)
css = re.sub(r"(box-shadow:)\s*0 \d+px \d[^;}]*;", r"\1 none;", css)


def snap_font(match):
    """Move fractional sizes onto ones the pixel font is drawn for (1em = 16px)."""
    px = float(match[1]) * 16
    return f"font-size: {min((14, 16, 18, 22, 24, 32), key=lambda size: abs(size - px))}px;"


css = re.sub(r"font-size:\s*([\d.]+)em;", snap_font, css)

print(css)
print(overrides)
