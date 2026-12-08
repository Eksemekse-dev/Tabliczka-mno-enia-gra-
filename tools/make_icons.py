#!/usr/bin/env python3
"""Rysuje ikony aplikacji. Użycie: python3 tools/make_icons.py"""
import json
import os
import random
from PIL import Image, ImageDraw, ImageFilter

S = 1024
OUT = os.path.join(os.path.dirname(__file__), "..", "Resources", "Assets.xcassets")


def gradient(top, bottom):
    column = Image.new("RGB", (1, S))
    for y in range(S):
        t = y / (S - 1)
        column.putpixel((0, y), tuple(round(a + (b - a) * t) for a, b in zip(top, bottom)))
    return column.resize((S, S)).convert("RGBA")


def layer():
    return Image.new("RGBA", (S, S), (0, 0, 0, 0))


def times(img, color, size=300, width=110):
    """Znak × rysowany kształtami, bez zależności od czcionek."""
    length = int(size * 2.83) + width
    for angle in (45, -45):
        bar = layer()
        box = [(S - length) // 2, (S - width) // 2, (S + length) // 2, (S + width) // 2]
        ImageDraw.Draw(bar).rounded_rectangle(box, radius=width // 2, fill=color)
        img.alpha_composite(bar.rotate(angle, resample=Image.BICUBIC))


def ruby():
    img = gradient((90, 0, 18), (14, 0, 4))
    glow = layer()
    ImageDraw.Draw(glow).ellipse([130, 150, 894, 914], fill=(255, 20, 60, 150))
    img.alpha_composite(glow.filter(ImageFilter.GaussianBlur(110)))

    # Szlif kamienia: korona (góra) i pawilon (dół)
    tl, tr = (330, 215), (694, 215)
    l, r = (150, 420), (874, 420)
    m1, m2, m3 = (345, 420), (512, 320), (679, 420)
    tip = (512, 860)
    facets = [
        ([l, tl, m1], (214, 18, 52)),
        ([tl, m2, m1], (255, 92, 118)),
        ([tl, tr, m2], (255, 150, 165)),
        ([tr, m3, m2], (240, 55, 88)),
        ([tr, r, m3], (172, 6, 40)),
        ([m1, m2, m3], (232, 30, 66)),
        ([l, m1, tip], (150, 0, 32)),
        ([m1, (512, 420), tip], (226, 20, 58)),
        ([(512, 420), m3, tip], (188, 8, 44)),
        ([m3, r, tip], (112, 0, 26)),
    ]
    gem = layer()
    d = ImageDraw.Draw(gem)
    for points, color in facets:
        d.polygon(points, fill=color + (238,))
        d.line(points + [points[0]], fill=(255, 190, 200, 150), width=4)
    d.line([tl, tr, r, tip, l, tl], fill=(255, 225, 230, 235), width=10, joint="curve")
    img.alpha_composite(gem)

    # Szklane odblaski
    shine = layer()
    d = ImageDraw.Draw(shine)
    d.polygon([(335, 232), (500, 232), (300, 408), (185, 408)], fill=(255, 255, 255, 105))
    d.ellipse([610, 250, 668, 308], fill=(255, 255, 255, 220))
    img.alpha_composite(shine.filter(ImageFilter.GaussianBlur(7)))

    pane = layer()
    ImageDraw.Draw(pane).ellipse([-260, -640, S + 260, 330], fill=(255, 255, 255, 38))
    img.alpha_composite(pane.filter(ImageFilter.GaussianBlur(3)))
    return img


def build():
    default = gradient((235, 40, 50), (120, 0, 15))
    times(default, (255, 255, 255, 255))
    fire = gradient((255, 170, 20), (200, 20, 0))
    times(fire, (90, 0, 0, 255), width=170)
    times(fire, (255, 235, 150, 255), width=90)
    night = gradient((12, 10, 50), (70, 8, 50))
    d = ImageDraw.Draw(night)
    stars = random.Random(7)
    for _ in range(60):
        x, y, rad = stars.randrange(S), stars.randrange(S), stars.randrange(3, 8)
        d.ellipse([x - rad, y - rad, x + rad, y + rad], fill=(255, 255, 255, 190))
    times(night, (255, 70, 90, 255))
    return {"AppIcon": default, "IconOgien": fire, "IconNoc": night, "IconRubin": ruby()}


def write(folder, image, contents):
    os.makedirs(folder, exist_ok=True)
    image.convert("RGB").save(os.path.join(folder, "icon.png"))
    with open(os.path.join(folder, "Contents.json"), "w") as f:
        json.dump(contents, f, indent=2)


info = {"author": "xcode", "version": 1}
os.makedirs(OUT, exist_ok=True)
with open(os.path.join(OUT, "Contents.json"), "w") as f:
    json.dump({"info": info}, f, indent=2)
for name, image in build().items():
    write(os.path.join(OUT, name + ".appiconset"), image, {
        "images": [{"filename": "icon.png", "idiom": "universal", "platform": "ios", "size": "1024x1024"}],
        "info": info,
    })
    write(os.path.join(OUT, "Preview" + name + ".imageset"), image.resize((240, 240), Image.LANCZOS), {
        "images": [{"filename": "icon.png", "idiom": "universal"}],
        "info": info,
    })
