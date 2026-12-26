"""Simülatör kaydından 20 saniyelik App Store tanıtım videosu üretir (886x1920, 30 fps).

    python3 scripts/make_store_video.py <kayit.mov> <cikti.mp4>
"""
import math
import subprocess
import sys
import tempfile
import wave
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont

SRC, OUT = sys.argv[1], sys.argv[2]
W, H, FPS, BEAT = 886, 1920, 30, 0.5
FONT = str(Path(__file__).parent.parent / "assets/fonts/Manrope.ttf")
# başlangıç (kayıtta), süre, yazı, dokunuş (x, y; ekranın oranı) ya da None
SCENES = [
    (62.95, 3.5, "Randevu için\naramayı bırak.", (0.30, 0.46)),
    (75.73, 2.5, "Gününü seç.", (0.06, 0.40)),
    (79.83, 3.0, "Boş saate dokun.", (0.85, 0.385)),
    (85.73, 3.0, "İsteğin gitti bile.", (0.50, 0.93)),
    (10.9, 3.0, "İşletme tek\ndokunuşla onaylar.", None),
    (41.6, 2.5, "Haberi sana gelir.", None),
    (95.9, 2.5, "Randevun hazır.\nrandeups", None),
]
TOTAL = sum(s[1] for s in SCENES)


def font(size, weight):
    f = ImageFont.truetype(FONT, size)
    f.set_variation_by_axes([weight])
    return f


def ease(x):
    x = min(max(x, 0), 1)
    return 1 - (1 - x) ** 3


SW = 744
SH = round(2868 * SW / 1320)
SX, SY = (W - SW) // 2, 286
col = np.linspace(0, 1, H)[:, None, None]
bg = np.array([20, 113, 94]) * (1 - col) + np.array([10, 63, 53]) * col
BG = Image.fromarray(np.broadcast_to(bg, (H, W, 3)).astype("uint8")).convert("RGBA")
rings = Image.new("RGBA", (W, H))
for r in range(4):
    q = 260 + 170 * r
    ImageDraw.Draw(rings).ellipse((W - q, 300 - q, W + q, 300 + q), outline=(255, 255, 255, 16), width=52)
BG.alpha_composite(rings)
MASK = Image.new("L", (SW * 2, SH * 2), 0)
ImageDraw.Draw(MASK).rounded_rectangle((0, 0, SW * 2, SH * 2), 150, fill=255)
MASK = MASK.resize((SW, SH), Image.LANCZOS)


# Saat sahnesi: dokunuştan önce ekranı okuma payı, sonra kaydırmadan önce dur.
PAUSE = {79.83: (0.9, 1.8)}


def clip(start, dur):
    n = round(dur * FPS)
    lead, length = PAUSE.get(start, (0, dur + .2))
    lead = round(lead * FPS)
    raw = subprocess.run(
        ["ffmpeg", "-v", "error", "-ss", str(start), "-i", SRC, "-t", str(length), "-vf",
         f"fps={FPS},scale={SW}:{SH}:flags=lanczos", "-f", "rawvideo", "-pix_fmt", "rgb24", "-"],
        capture_output=True, check=True).stdout
    f = np.frombuffer(raw, np.uint8).reshape(-1, SH, SW, 3)
    return [f[min(max(i - lead, 0), len(f) - 1)] for i in range(n)]


def caption(text):
    layer = Image.new("RGBA", (W, SY), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    lines = text.split("\n")
    y = 60 if len(lines) == 2 else 104
    for line in lines:
        size = 78
        while d.textlength(line, font=font(size, 800)) > W - 2 * SX:
            size -= 2
        d.text((SX, y), line, font=font(size, 800), fill="#74E6BF" if line == "randeups" else "#FFFFFF")
        y += 92
    return layer


def frames():
    for start, dur, text, tap in SCENES:
        shots, cap = clip(start, dur), caption(text)
        # Dokunuş, ekranın en çok değiştiği andan hemen önce görünür.
        diff = [0.0] + [float(np.abs(a[::12, ::12].astype(int) - b[::12, ::12]).mean())
                        for a, b in zip(shots, shots[1:])]
        hit = next((i for i, v in enumerate(diff) if v > max(max(diff) * .25, .15)), len(shots))
        # Test aracı dokunduğu yere bir iki kare nişan çizer; o kareleri atla.
        if tap and hit < len(shots):
            for i in range(max(hit - 4, 0), hit):
                shots[i] = shots[max(hit - 5, 0)]
            if start in (75.73, 79.83):
                for i in range(hit, min(hit + 4, len(shots) - 1)):
                    shots[i] = shots[min(hit + 4, len(shots) - 1)]
        for i, shot in enumerate(shots):
            img = BG.copy()
            k = ease(i / 9)
            c = cap.copy()
            c.putalpha(c.getchannel("A").point(lambda v, k=k: int(v * k)))
            img.alpha_composite(c, (0, int((1 - k) * 30)))
            screen = Image.fromarray(shot)
            if tap and hit - 9 <= i <= hit + 5:
                p = (i - hit + 9) / 14
                dot = Image.new("RGBA", screen.size, (0, 0, 0, 0))
                rad = 30 + 26 * ease(p)
                x, y = tap[0] * SW, tap[1] * SH
                ImageDraw.Draw(dot).ellipse((x - rad, y - rad, x + rad, y + rad),
                                            fill=(180, 105, 14, int(150 * math.sin(math.pi * min(p + .1, 1)))))
                screen = Image.alpha_composite(screen.convert("RGBA"), dot).convert("RGB")
            img.paste(screen, (SX, SY), MASK)
            yield img.convert("RGB").tobytes()


def music(path):
    sr = 44100
    n = int(TOTAL * sr)
    mix, wet = np.zeros(n + sr * 2), np.zeros(n + sr * 2)

    def add(buf, t, s):
        a = int(t * sr)
        s = s[:max(0, len(buf) - a)]
        buf[a:a + len(s)] += s

    def tone(f, d, dec, harm=(1, .35, .12)):
        t = np.arange(int(d * sr)) / sr
        return sum(h * np.sin(2 * np.pi * f * (j + 1) * t) for j, h in enumerate(harm)) \
            * np.exp(-t * dec) * np.minimum(t / .006, 1)

    hz = lambda m: 440 * 2 ** ((m - 69) / 12)
    chords = [(57, 60, 64, 67), (53, 57, 60, 64), (48, 55, 60, 64), (55, 59, 62, 67)]
    rng = np.random.default_rng(7)
    for b in range(int(TOTAL / BEAT)):
        t, ch = b * BEAT, chords[(b // 4) % 4]
        if b % 4 == 0:
            d = np.arange(int(2.2 * sr)) / sr
            env = np.minimum(d / .25, 1) * np.minimum((2.2 - d) / .5, 1)
            add(wet, t, sum(np.sin(2 * np.pi * hz(m) * d + m) for m in ch) * env * .035)
            add(mix, t, tone(hz(ch[0] - 12), 1.6, 2.2, (1, .2)) * .17)
        if b >= 7:
            d = np.arange(int(.28 * sr)) / sr
            add(mix, t, np.sin(2 * np.pi * (48 * d + 9 * (1 - np.exp(-d * 28)))) * np.exp(-d * 15) * .30)
            h = rng.normal(size=int(.05 * sr))
            add(mix, t + BEAT / 2, np.diff(h, prepend=0) * np.exp(-np.arange(len(h)) / sr * 95) * .022)
        for j in range(2):
            m = ch[(b * 2 + j * 3) % 4] + 12
            add(wet, t + j * BEAT / 2, tone(hz(m), .9, 6) * (.055 if j else .08))
    t = 0
    for s in SCENES[:-1]:
        t += s[1]
        for j, m in enumerate((76, 81)):
            add(wet, t + j * .07, tone(hz(m), 1, 5, (1, .1)) * .06)
    for d, g in ((.11, .32), (.19, .24), (.31, .17), (.47, .1)):
        k = int(d * sr)
        wet[k:] += wet[:-k] * g
    left, right = mix + wet, mix + np.roll(wet, 420)
    st = np.stack([left, right], 1)[:n]
    fade = np.minimum((TOTAL - np.arange(n) / sr) / 1.2, 1)[:, None]
    st = np.tanh(st * fade * 1.5)
    st *= .7 / np.abs(st).max()
    with wave.open(path, "wb") as w:
        w.setnchannels(2), w.setsampwidth(2), w.setframerate(sr)
        w.writeframes((st * 32767).astype("<i2").tobytes())


with tempfile.TemporaryDirectory() as tmp:
    music(f"{tmp}/a.wav")
    p = subprocess.Popen(
        ["ffmpeg", "-v", "error", "-y", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}", "-r", str(FPS),
         "-i", "-", "-i", f"{tmp}/a.wav", "-c:v", "libx264", "-profile:v", "high", "-level", "4.0",
         "-pix_fmt", "yuv420p", "-b:v", "11M", "-maxrate", "12M", "-bufsize", "12M", "-c:a", "aac", "-b:a", "256k",
         "-ar", "44100", "-movflags", "+faststart", "-shortest", OUT], stdin=subprocess.PIPE)
    for f in frames():
        p.stdin.write(f)
    p.stdin.close()
    sys.exit(p.wait())
