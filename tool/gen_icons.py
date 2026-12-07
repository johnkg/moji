#!/usr/bin/env python3
"""Draws the app icons into web/: a white 字 (character) on the app's teal.

Needs Pillow and a CJK font. Run from the project root:  python3 tool/gen_icons.py
The font is only used to draw the glyph; no font file is shipped.
"""
import glob
import sys

from PIL import Image, ImageDraw, ImageFont

TEAL = (0, 105, 92)  # Material teal 800, close to the app's seed colour
WHITE = (255, 255, 255)
GLYPH = "字"

FONTS = [
    "/usr/share/fonts/truetype/wqy/wqy-zenhei.ttc",
    *glob.glob("/usr/share/fonts/**/NotoSansCJK*", recursive=True),
    "/System/Library/Fonts/PingFang.ttc",
]


def font_path():
    for path in FONTS:
        try:
            ImageFont.truetype(path, 20)
            return path
        except OSError:
            continue
    sys.exit("No CJK font found. Edit FONTS in tool/gen_icons.py.")


def draw(size, *, rounded, glyph_fraction):
    scale = 4  # draw big, then shrink for smooth edges
    s = size * scale
    img = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    if rounded:
        d.rounded_rectangle([0, 0, s - 1, s - 1], radius=int(s * 0.22), fill=TEAL)
    else:
        d.rectangle([0, 0, s, s], fill=TEAL)
    font = ImageFont.truetype(font_path(), int(s * glyph_fraction))
    box = d.textbbox((0, 0), GLYPH, font=font)
    w, h = box[2] - box[0], box[3] - box[1]
    d.text(((s - w) / 2 - box[0], (s - h) / 2 - box[1]), GLYPH, font=font, fill=WHITE)
    return img.resize((size, size), Image.LANCZOS)


def main():
    out = "web/"
    for size in (192, 512):
        draw(size, rounded=True, glyph_fraction=0.62).save(f"{out}icons/Icon-{size}.png")
        # Maskable: the platform crops to a circle or squircle, so keep the glyph in the middle 60%.
        draw(size, rounded=False, glyph_fraction=0.46).save(f"{out}icons/Icon-maskable-{size}.png")
    # iOS rounds the corners itself and wants no transparency.
    draw(180, rounded=False, glyph_fraction=0.56).convert("RGB").save(f"{out}icons/apple-touch-icon.png")
    draw(64, rounded=True, glyph_fraction=0.7).save(f"{out}favicon.png")


if __name__ == "__main__":
    main()
