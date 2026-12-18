#!/usr/bin/env python3
"""Erzeugt das App-Icon (iOS: randlos, macOS: abgerundete Form mit Rand) in App/Shared/Assets.xcassets.

Aufruf: python3 scripts/make_icon.py
"""
import json
import pathlib

from PIL import Image, ImageDraw

ROOT = pathlib.Path(__file__).resolve().parent.parent
ICONSET = ROOT / "App" / "Shared" / "Assets.xcassets" / "AppIcon.appiconset"
SCALE = 4  # Supersampling für weiche Kanten
SIZE = 1024


def artwork(size: int) -> Image.Image:
    """Verlauf mit Zeitachse: zwei erreichte Etappen, eine offene, Zielflagge."""
    s = size * SCALE
    img = Image.new("RGB", (s, s))
    top, bottom = (47, 111, 237), (27, 181, 165)
    draw = ImageDraw.Draw(img)
    for y in range(s):
        t = y / (s - 1)
        draw.line([(0, y), (s, y)], fill=tuple(round(a + (b - a) * t) for a, b in zip(top, bottom)))

    white = (255, 255, 255)
    u = s / 1024
    y = 600 * u
    x0, x1 = 170 * u, 760 * u
    draw.rounded_rectangle([x0, y - 14 * u, x1, y + 14 * u], radius=14 * u, fill=white)
    r = 58 * u
    for i, cx in enumerate([230 * u, 460 * u, 690 * u]):
        box = [cx - r, y - r, cx + r, y + r]
        if i < 2:
            draw.ellipse(box, fill=white)
        else:
            draw.ellipse(box, fill=(60, 150, 200), outline=white, width=int(24 * u))
    # Zielflagge
    pole_x = 830 * u
    draw.rounded_rectangle([pole_x - 14 * u, 300 * u, pole_x + 14 * u, 700 * u], radius=14 * u, fill=white)
    draw.polygon([(pole_x + 10 * u, 300 * u), (pole_x + 10 * u, 480 * u), (pole_x - 190 * u, 390 * u)], fill=white)
    return img.resize((size, size), Image.LANCZOS)


def mac_icon(size: int) -> Image.Image:
    s = size * SCALE
    canvas = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    margin = round(100 / 1024 * s)
    inner = s - 2 * margin
    art = artwork(SIZE).resize((inner, inner), Image.LANCZOS).convert("RGBA")
    mask = Image.new("L", (inner, inner), 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, inner - 1, inner - 1], radius=round(inner * 0.225), fill=255)
    canvas.paste(art, (margin, margin), mask)
    return canvas.resize((size, size), Image.LANCZOS)


def main() -> None:
    ICONSET.mkdir(parents=True, exist_ok=True)
    images = []

    artwork(SIZE).save(ICONSET / "icon-ios-1024.png")
    images.append({"filename": "icon-ios-1024.png", "idiom": "universal", "platform": "ios", "size": "1024x1024"})

    mac_master = mac_icon(SIZE)
    for points in (16, 32, 128, 256, 512):
        for scale in (1, 2):
            px = points * scale
            name = f"icon-mac-{points}@{scale}x.png"
            mac_master.resize((px, px), Image.LANCZOS).save(ICONSET / name)
            images.append({"filename": name, "idiom": "mac", "scale": f"{scale}x", "size": f"{points}x{points}"})

    (ICONSET / "Contents.json").write_text(json.dumps({"images": images, "info": {"author": "xcode", "version": 1}}, indent=2) + "\n")
    print(f"{len(images)} Icons geschrieben nach {ICONSET}")


if __name__ == "__main__":
    main()
