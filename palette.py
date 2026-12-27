#!/usr/bin/env python3
"""palette.py <image>: derive a desktop palette from a wallpaper."""
import colorsys
import json
import os
import sys
import tempfile
from pathlib import Path

from PIL import Image, ImageFilter

CACHE = Path.home() / ".cache" / "myshell"
BLUR_RADIUS = 14
MAX_WIDTH = 1920


def clamp(x):
    return max(0.0, min(1.0, x))


def to_hex(h, l, s):
    r, g, b = colorsys.hls_to_rgb(h % 1.0, clamp(l), clamp(s))
    return "#{:02x}{:02x}{:02x}".format(round(r * 255), round(g * 255), round(b * 255))


def from_rgb(rgb):
    r, g, b = (c / 255 for c in rgb)
    return colorsys.rgb_to_hls(r, g, b)  # (hue, lightness, saturation)


def luminance(hex_color):
    def lin(c):
        c /= 255
        return c / 12.92 if c <= 0.03928 else ((c + 0.055) / 1.055) ** 2.4

    r, g, b = (int(hex_color[i:i + 2], 16) for i in (1, 3, 5))
    return 0.2126 * lin(r) + 0.7152 * lin(g) + 0.0722 * lin(b)


def contrast(a, b):
    la, lb = luminance(a), luminance(b)
    return (max(la, lb) + 0.05) / (min(la, lb) + 0.05)


def readable(h, l, s, bg, minimum):
    """Lighten a color until it has enough contrast against the background."""
    while contrast(to_hex(h, l, s), bg) < minimum and l < 0.98:
        l += 0.02
    return to_hex(h, l, s)


def dominant_colors(img, n=8):
    small = img.convert("RGB")
    small.thumbnail((100, 100))
    q = small.quantize(colors=n)
    pal = q.getpalette()
    total = small.width * small.height
    return [
        (count / total, from_rgb(tuple(pal[idx * 3: idx * 3 + 3])))
        for count, idx in q.getcolors()
    ]  # [(share, (h, l, s)), ...]


def build_palette(colors):
    # base hue: the biggest area of the image that has real colour
    colored = [c for c in colors if c[1][2] > 0.12 and 0.1 < c[1][1] < 0.9]
    if colored:
        _, (base_h, _, base_s) = max(colored, key=lambda c: c[0])
    else:
        base_h, base_s = 0.6, 0.05  # grey wallpaper: neutral cool tone

    # accent: the most vivid mid-tone colour
    def vividness(c):
        share, (h, l, s) = c
        return s * (1 - abs(l - 0.55)) * (0.5 + min(share * 10, 0.5))

    _, (ah, al, as_) = max(colors, key=vividness)
    if as_ < 0.12:  # nothing vivid: borrow the base hue
        ah, as_ = base_h, 0.5
    al = min(max(al, 0.5), 0.72)
    as_ = max(as_, 0.45)

    bg_s = min(0.30, base_s * 0.5)
    bg = to_hex(base_h, 0.09, bg_s)
    return {
        "background": bg,
        "surface": to_hex(base_h, 0.16, bg_s),
        "foreground": readable(base_h, 0.88, 0.25, bg, 7.0),
        "muted": readable(base_h, 0.60, 0.15, bg, 4.5),
        "accent": readable(ah, al, as_, bg, 4.5),
        "warning": readable(0.12, 0.70, 0.80, bg, 4.5),
        "error": readable(0.99, 0.68, 0.75, bg, 4.5),
    }


def write_atomic(path, text):
    path.parent.mkdir(parents=True, exist_ok=True)
    fd, tmp = tempfile.mkstemp(dir=path.parent)
    with os.fdopen(fd, "w") as f:
        f.write(text)
    os.replace(tmp, path)


def bare(c):
    return c.lstrip("#")


def write_outputs(p):
    # Quickshell reads this one (Theme.qml watches it)
    write_atomic(CACHE / "palette.json", json.dumps(p, indent=2) + "\n")

    write_atomic(CACHE / "hypr-colors.lua",
                 "return {\n"
                 f'  accent = "rgba({bare(p["accent"])}ff)",\n'
                 f'  surface = "rgba({bare(p["surface"])}ff)",\n'
                 f'  background = "rgba({bare(p["background"])}ff)",\n'
                 "}\n")

    write_atomic(CACHE / "kitty-colors.conf",
                 f"foreground {p['foreground']}\n"
                 f"background {p['background']}\n"
                 f"cursor {p['accent']}\n"
                 f"selection_foreground {p['background']}\n"
                 f"selection_background {p['accent']}\n"
                 f"url_color {p['accent']}\n"
                 f"color1 {p['error']}\n"
                 f"color3 {p['warning']}\n"
                 f"color4 {p['accent']}\n"
                 f"color8 {p['muted']}\n")

    write_atomic(CACHE / "hyprlock-colors.conf",
                 f"$lock_bg = rgba({bare(p['background'])}ff)\n"
                 f"$lock_surface = rgba({bare(p['surface'])}cc)\n"
                 f"$lock_fg = rgba({bare(p['foreground'])}ff)\n"
                 f"$lock_accent = rgba({bare(p['accent'])}ff)\n"
                 f"$lock_error = rgba({bare(p['error'])}ff)\n")


def write_blurred(img):
    img = img.convert("RGB")
    if img.width > MAX_WIDTH:
        img = img.resize((MAX_WIDTH, round(img.height * MAX_WIDTH / img.width)),
                         Image.Resampling.LANCZOS)
    img = img.filter(ImageFilter.GaussianBlur(BLUR_RADIUS))
    CACHE.mkdir(parents=True, exist_ok=True)
    tmp = CACHE / "blurred.tmp.jpg"
    img.save(tmp, quality=90)
    os.replace(tmp, CACHE / "blurred.jpg")


def main():
    if len(sys.argv) != 2:
        sys.exit("usage: palette.py <image>")
    img = Image.open(sys.argv[1])
    palette = build_palette(dominant_colors(img))
    write_outputs(palette)
    write_blurred(img)
    print(json.dumps(palette, indent=2))


if __name__ == "__main__":
    main()