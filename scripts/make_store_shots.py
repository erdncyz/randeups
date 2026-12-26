"""Ham ekran görüntülerinden App Store ve Google Play görsellerini üretir.

    python3 scripts/make_store_shots.py <ham_klasör> <çıktı_klasörü> [iphone|ipad|android|android-tablet]

android ayrıca Play tanıtım görselini (1024x500) ve 512 px simgeyi yazar.
"""
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

RAW, OUT = Path(sys.argv[1]), Path(sys.argv[2])
KIND = sys.argv[3] if len(sys.argv) > 3 else "iphone"
W, H = {"iphone": (1320, 2868), "ipad": (2064, 2752), "android": (1440, 2560), "android-tablet": (1440, 2560)}[KIND]
PHONE = KIND in ("iphone", "android")
FONT = str(Path(__file__).parent.parent / "assets/fonts/Manrope.ttf")

PINE = dict(top="#14715E", bottom="#0A3F35", ink="#FFFFFF", sub="#B9EBD9", ring=(255, 255, 255, 16))
MINT = dict(top="#E9F6F0", bottom="#C6E9DB", ink="#0F3D33", sub="#2F6D5D", ring=(15, 92, 77, 16))
SAND = dict(top="#FFF1DC", bottom="#FFD9A6", ink="#4A2B05", sub="#85500F", ring=(180, 105, 14, 20))
NIGHT = dict(top="#13231E", bottom="#060B0A", ink="#FFFFFF", sub="#74E6BF", ring=(116, 230, 191, 14))

SCENES = [
    ("randevu_al", "Boş saati gör,\nrandevunu al.", "Telefon trafiği yok.", NIGHT),
    ("kesfet", "Arkadaşın da burada,\nkuaförün de.", "Kişiden ya da işletmeden randevu al.", MINT),
    ("kisi_randevu", "Kahve için bile\nsaat ayarla.", "Konuyu yaz, süreyi seç, gönder.", PINE),
    ("ana_sayfa", "Sıradaki randevun\nhep önünde.", "Nerede, ne zaman, kiminle.", SAND),
    ("sohbet", "Sorunu yaz,\nyanıtını al.", "Numara paylaşmana gerek yok.", MINT),
    ("isletme_bugun", "İşletmenin günü\ntek ekranda.", "Bekleyen talebi tek dokunuşla onayla.", NIGHT),
    ("isletme_takvim", "Haftan dolu mu,\nbir bakışta gör.", "Dolu saatler müşteriye kapalı görünür.", PINE),
    ("randevu_detay", "Onaylandı.\nGerisi hazır.", "Saat, adres ve ücret tek kartta.", SAND),
]

if not PHONE:  # bu iki ekran geniş ekranda boş kalıyor
    SCENES = [x for x in SCENES if x[0] not in ("sohbet", "randevu_detay")]


def rgb(h):
    return tuple(int(h[i:i + 2], 16) for i in (1, 3, 5))


def font(size, weight):
    f = ImageFont.truetype(FONT, size)
    f.set_variation_by_axes([weight])
    return f


def rounded(size, r):
    m = Image.new("L", (size[0] * 2, size[1] * 2), 0)
    ImageDraw.Draw(m).rounded_rectangle((0, 0, size[0] * 2 - 1, size[1] * 2 - 1), r * 2, fill=255)
    return m.resize(size, Image.LANCZOS)


def render(index, name, title, sub, look):
    a, b = rgb(look["top"]), rgb(look["bottom"])
    column = Image.new("RGB", (1, H))
    for y in range(H):
        k = y / (H - 1)
        column.putpixel((0, y), tuple(round(p + (q - p) * k) for p, q in zip(a, b)))
    img = column.resize((W, H)).convert("RGBA")

    # Halkalar komşu görselde devam eder; mağazada yan yana bir bütün görünür.
    rings = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(rings)
    cx = W if index % 2 == 0 else 0
    for r in range(4):
        rad = int(W * (0.32 + 0.2 * r))
        d.ellipse((cx - rad, H * 0.2 - rad, cx + rad, H * 0.2 + rad), outline=look["ring"], width=int(W * 0.06))
    img.alpha_composite(rings)

    d = ImageDraw.Draw(img)
    pad = int(W * 0.075)
    size = int(W * (0.098 if PHONE else 0.072))
    while max(d.textlength(t, font=font(size, 800)) for t in title.split("\n")) > W - 2 * pad:
        size -= 2
    y = int(H * (0.062 if PHONE else 0.05))
    for line in title.split("\n"):
        d.text((pad, y), line, font=font(size, 800), fill=look["ink"])
        y += int(size * 1.16)
    sub_size = int(size * 0.44)
    d.text((pad, y + int(size * 0.34)), sub, font=font(sub_size, 600), fill=look["sub"])
    y += int(size * 0.34) + sub_size

    shot = Image.open(RAW / f"{name}.png").convert("RGB")
    sw = int(W * (0.86 if PHONE else 0.84))
    sh = round(shot.height * sw / shot.width)
    shot = shot.resize((sw, sh), Image.LANCZOS)
    r = int(sw * {"iphone": 0.125, "ipad": 0.03, "android": 0.075, "android-tablet": 0.03}[KIND])
    bez = int(W * 0.013)
    x, top = (W - sw) // 2, y + int(H * 0.042)

    shadow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ImageDraw.Draw(shadow).rounded_rectangle(
        (x - bez, top + int(H * .012), x + sw + bez, top + sh + bez), r + bez, fill=(4, 24, 19, 120))
    img.alpha_composite(shadow.filter(ImageFilter.GaussianBlur(W * 0.03)))
    body = (sw + 2 * bez, sh + 2 * bez)
    img.paste(Image.new("RGB", body, "#0B1412"), (x - bez, top - bez), rounded(body, r + bez))
    img.paste(shot, (x, top), rounded((sw, sh), r))
    OUT.mkdir(parents=True, exist_ok=True)
    img.convert("RGB").save(OUT / f"{index + 1:02d}_{name}.png")


def feature():
    """Play tanıtım görseli: şeffaflıksız, 1024x500."""
    k = 2
    w, h = 1024 * k, 500 * k
    a, b = rgb(PINE["top"]), rgb(PINE["bottom"])
    img = Image.new("RGB", (w, h))
    d = ImageDraw.Draw(img)
    for x in range(w):
        t = x / (w - 1)
        d.line((x, 0, x, h), fill=tuple(round(p + (q - p) * t) for p, q in zip(a, b)))
    img = img.convert("RGBA")
    rings = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(rings)
    for i in range(4):
        rad = int(h * (0.42 + 0.3 * i))
        d.ellipse((w * 0.78 - rad, h * 0.5 - rad, w * 0.78 + rad, h * 0.5 + rad), outline=PINE["ring"], width=int(h * 0.09))
    img.alpha_composite(rings)

    shot = Image.open(RAW / "randevu_al.png").convert("RGB")
    sw = int(w * 0.29)
    shot = shot.resize((sw, round(shot.height * sw / shot.width)), Image.LANCZOS)
    x, y, r, bez = int(w * 0.635), int(h * 0.13), int(sw * 0.075), 5 * k
    shadow = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    ImageDraw.Draw(shadow).rounded_rectangle((x - bez, y + 8 * k, x + sw + bez, h * 2), r, fill=(4, 24, 19, 130))
    img.alpha_composite(shadow.filter(ImageFilter.GaussianBlur(20 * k)))
    body = (sw + 2 * bez, shot.height + 2 * bez)
    img.paste(Image.new("RGB", body, "#0B1412"), (x - bez, y - bez), rounded(body, r + bez))
    img.paste(shot, (x, y), rounded(shot.size, r))

    d = ImageDraw.Draw(img)
    pad = int(w * 0.075)
    d.text((pad, h * 0.24), "randeups", font=font(26 * k, 700), fill=PINE["sub"])
    for i, line in enumerate(("Saatini seç,", "gerisi tamam.")):
        d.text((pad, h * 0.34 + i * 70 * k), line, font=font(62 * k, 800), fill=PINE["ink"])
    d.text((pad, h * 0.68), "Arkadaşından da kuaföründen de randevu al.", font=font(21 * k, 600), fill=PINE["sub"])
    img.convert("RGB").resize((1024, 500), Image.LANCZOS).save(OUT / "tanitim_1024x500.png")


for i, scene in enumerate(SCENES):
    render(i, *scene)
if KIND == "android":
    feature()
    icon = Path(__file__).parent.parent / "ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-1024x1024@1x.png"
    Image.open(icon).convert("RGB").resize((512, 512), Image.LANCZOS).save(OUT / "simge_512.png")
print(len(SCENES), "görsel")
