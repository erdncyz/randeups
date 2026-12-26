"""Uygulama simgesini iOS, Android ve web için üretir: python3 scripts/make_icons.py"""
import json
import pathlib

from PIL import Image, ImageDraw

ROOT = pathlib.Path(__file__).resolve().parent.parent
N = 2048
START, END = (0x17, 0x74, 0x62), (0x08, 0x35, 0x2D)


def gradient(size):
    small = Image.new("RGB", (256, 256))
    small.putdata([
        tuple(round(a + (b - a) * (x + y) / 510) for a, b in zip(START, END))
        for y in range(256) for x in range(256)])
    return small.resize((size, size), Image.BICUBIC)


def bezier(p0, p1, p2, p3, n=200):
    for i in range(n + 1):
        t = i / n
        u = 1 - t
        yield tuple(u**3 * a + 3 * u * u * t * b + 3 * u * t * t * c + t**3 * d
                    for a, b, c, d in zip(p0, p1, p2, p3))


def mark(share):
    """Beyaz işaret; `share` tuvalin ne kadarını kaplayacağı."""
    img = Image.new("L", (N, N), 0)
    draw = ImageDraw.Draw(img)
    s = N * share / 60
    off = (N - 60 * s) / 2

    def stroke(points):
        pts = [(off + x * s, off + y * s) for x, y in points]
        r = 3 * s
        draw.line(pts, fill=255, width=round(2 * r), joint="curve")
        for x, y in pts:
            draw.ellipse((x - r, y - r, x + r, y + r), fill=255)

    stroke([*bezier((30, 5), (16, 5), (5, 16), (5, 30)),
            *bezier((5, 30), (5, 44), (16, 55), (30, 55)),
            *bezier((30, 55), (36, 55), (41, 53), (45, 50))])
    stroke([(38, 13), (55, 13), (55, 30)])
    stroke([(55, 13), (29, 39)])
    white = Image.new("RGBA", (N, N), (255, 255, 255, 0))
    white.putalpha(img)
    return white


def save(img, path, size, alpha=True):
    out = img.resize((size, size), Image.LANCZOS)
    (out if alpha else out.convert("RGB")).save(ROOT / path)


full = gradient(N).convert("RGBA")
full.alpha_composite(mark(0.56))

mask = Image.new("L", (N, N), 0)
ImageDraw.Draw(mask).rounded_rectangle((0, 0, N - 1, N - 1), N * 0.22, fill=255)
rounded = full.copy()
rounded.putalpha(mask)

save(full, "icons/randeups_icon.png", 1024, alpha=False)

ios = "ios/Runner/Assets.xcassets/AppIcon.appiconset"
for i in json.loads((ROOT / ios / "Contents.json").read_text())["images"]:
    px = round(float(i["size"].split("x")[0]) * int(i["scale"][0]))
    save(full, f"{ios}/{i['filename']}", px, alpha=False)

res = "android/app/src/main/res"
fg = mark(0.40)  # uyarlanabilir simgenin güvenli alanı
for name, k in {"mdpi": 1, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3, "xxxhdpi": 4}.items():
    save(rounded, f"{res}/mipmap-{name}/ic_launcher.png", round(48 * k))
    save(fg, f"{res}/drawable-{name}/ic_launcher_foreground.png", round(108 * k))

for size in (192, 512):
    save(rounded, f"web/icons/Icon-{size}.png", size)
    save(full, f"web/icons/Icon-maskable-{size}.png", size, alpha=False)
save(rounded, "web/favicon.png", 48)

# Açılış ekranı işareti: 88 pt, Flutter'daki SplashView ile aynı boy ve renk.
def mint(size):
    low, high = (0x3F, 0xBF, 0x97), (0xA6, 0xF5, 0xD8)
    small = Image.new("RGB", (256, 256))
    small.putdata([
        tuple(round(a + (b - a) * (x + 255 - y) / 510) for a, b in zip(low, high))
        for y in range(256) for x in range(256)])
    out = small.resize((N, N), Image.BICUBIC).convert("RGBA")
    out.putalpha(mark(1).getchannel("A"))
    return out.resize((size, size), Image.LANCZOS)


launch = ROOT / "ios/Runner/Assets.xcassets/LaunchImage.imageset"
for k in (1, 2, 3):
    mint(88 * k).save(launch / f"LaunchMark@{k}x.png")
