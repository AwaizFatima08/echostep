"""Launcher and Play icons from the approved homidev icon art (v1.3).

    python3 scripts/make_icons.py

Source: assets/icons/20261126-1500-echostep-image-03_raw.png (Z-Image, approved
by Homi 2026-11-26; see assets/ASSET-REGISTER.md). The registered file is never
edited: the small mark in its bottom-right corner is painted out here.

Writes:
  android/app/src/main/res/drawable-*/ic_launcher_foreground.png  adaptive layer (opaque art)
  android/app/src/main/res/drawable-*/ic_launcher_monochrome.png  themed icon silhouette
  android/app/src/main/res/mipmap-*/ic_launcher.png               legacy rounded icons
  store-assets/icon-512.png                                       Play icon (full square)
"""

from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "assets/icons/20261126-1500-echostep-image-03_raw.png"
RES = ROOT / "android/app/src/main/res"

FG = {"mdpi": 108, "hdpi": 162, "xhdpi": 216, "xxhdpi": 324, "xxxhdpi": 432}
LEGACY = {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}

# Centre of the bear plus its bubbles in the 1024 art, and the share of the
# adaptive canvas the art fills (0.78 keeps the bear inside the 66 dp safe
# zone while the opaque square still covers the 72 dp viewport).
FOCUS = (564, 554)
FG_SCALE = 0.78


def clean(im: Image.Image) -> Image.Image:
    im = im.convert("RGB").copy()
    bg = im.getpixel((940, 1000))
    ImageDraw.Draw(im).rectangle((950, 970, 1023, 1023), fill=bg)
    return im


def foreground(art: Image.Image, n: int) -> Image.Image:
    out = Image.new("RGBA", (n, n), art.getpixel((20, 20)) + (255,))
    return Image.alpha_composite(out, place(art.convert("RGBA"), n)).convert("RGB")


def silhouette(art: Image.Image) -> Image.Image:
    """White silhouette of the bear and bubbles; eyes, nose and mouth stay open."""
    bg = art.getpixel((20, 20))
    mask = Image.new("L", art.size, 0)
    px, mp = art.load(), mask.load()
    for y in range(art.height):
        for x in range(art.width):
            r, g, b = px[x, y]
            far = abs(r - bg[0]) + abs(g - bg[1]) + abs(b - bg[2]) > 90
            light = 0.299 * r + 0.587 * g + 0.114 * b > 70
            if far and light:
                mp[x, y] = 255
    white = Image.new("RGBA", art.size, (255, 255, 255, 0))
    white.putalpha(mask)
    return white


def place(art: Image.Image, n: int) -> Image.Image:
    """[art] scaled to FG_SCALE of an n x n canvas, FOCUS at the centre."""
    side = round(n * FG_SCALE)
    scaled = art.resize((side, side), Image.LANCZOS)
    fx, fy = FOCUS[0] * side / 1024, FOCUS[1] * side / 1024
    out = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    out.alpha_composite(scaled, (round(n / 2 - fx), round(n / 2 - fy)))
    return out


def rounded(art: Image.Image, n: int) -> Image.Image:
    img = art.resize((n, n), Image.LANCZOS).convert("RGBA")
    m = Image.new("L", (n * 4, n * 4), 0)
    ImageDraw.Draw(m).rounded_rectangle((0, 0, n * 4 - 1, n * 4 - 1), radius=n * 4 * 0.22, fill=255)
    img.putalpha(m.resize((n, n), Image.LANCZOS))
    return img


def main() -> None:
    art = clean(Image.open(SRC))
    mono = silhouette(art)
    for dpi, n in FG.items():
        foreground(art, n).save(RES / f"drawable-{dpi}/ic_launcher_foreground.png", optimize=True)
        place(mono, n).save(RES / f"drawable-{dpi}/ic_launcher_monochrome.png", optimize=True)
    for dpi, n in LEGACY.items():
        rounded(art, n).save(RES / f"mipmap-{dpi}/ic_launcher.png", optimize=True)
    art.resize((512, 512), Image.LANCZOS).save(ROOT / "store-assets/icon-512.png", optimize=True)
    print("background colour for colors.xml: #%02X%02X%02X" % art.getpixel((20, 20)))


if __name__ == "__main__":
    main()
