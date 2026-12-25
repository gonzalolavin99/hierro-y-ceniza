#!/usr/bin/env python3
"""Dibuja el mapa del reino de la mesa del Regente (prólogo): pergamino, sierras, bosques, ríos y caminos. Todo original.
Los cinco sitios caen sobre el agua (pista del guion). Uso: python3 tools/gen_map.py"""
import math, random
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter

W, H = 1200, 736
OUT = Path(__file__).resolve().parent.parent / "game/assets/textures/map_vaelmar.png"
# Las fichas de PrologueScene.TOKENS (metros sobre un pergamino de 1,5 x 0,92).
SPOTS = [(-0.48, -0.12), (-0.22, 0.2), (0.02, -0.3), (0.3, 0.12), (0.56, -0.22)]
px = lambda p: ((p[0] / 1.5 + 0.5) * W, (p[1] / 0.92 + 0.5) * H)
random.seed(7)

noise = Image.effect_noise((W // 6, H // 6), 60).resize((W, H), Image.BICUBIC).filter(ImageFilter.GaussianBlur(9))
paper = Image.new("RGB", (W, H), (203, 180, 136))
stain = Image.new("RGB", (W, H), (150, 118, 76))
edge = Image.new("L", (W, H), 0)
ImageDraw.Draw(edge).rectangle((46, 46, W - 46, H - 46), fill=255)
edge = edge.filter(ImageFilter.GaussianBlur(38)).point(lambda v: int((255 - v) * 0.8))
paper = Image.composite(stain, paper, noise.point(lambda v: max(0, min(255, int((v - 118) * 3)))))
paper = Image.composite(stain, paper, edge)
d = ImageDraw.Draw(paper)
INK, WATER = (70, 50, 34), (74, 88, 98)


def curve(points, color, width, wobble=5, dash=False):
    path = []
    for i in range(len(points) - 1):
        p0, p1, p2, p3 = points[max(i - 1, 0)], points[i], points[i + 1], points[min(i + 2, len(points) - 1)]
        for k in range(26):
            t = k / 26
            f = lambda a, b, c, e: 0.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - e) * t * t + (3 * b - a - 3 * c + e) * t ** 3)
            path.append((f(p0[0], p1[0], p2[0], p3[0]) + math.sin(i * 9 + k * .5) * wobble, f(p0[1], p1[1], p2[1], p3[1]) + math.cos(i * 7 + k * .4) * wobble))
    for i in range(len(path) - 1):
        if not dash or i % 4 < 2:
            w = width * (0.6 + 0.8 * i / len(path)) if not dash else width
            d.line((*path[i], *path[i + 1]), fill=color, width=max(2, round(w)))
            d.ellipse((path[i][0] - w / 2, path[i][1] - w / 2, path[i][0] + w / 2, path[i][1] + w / 2), fill=color)


a, b, c, e, f = map(px, SPOTS)
curve([(620, 60), c, (690, 260), (800, 380), e, (960, 560), (1010, 690)], WATER, 9)       # el gran río
curve([(120, 190), a, (330, 380), b, (520, 580), (760, 560), (930, 540)], WATER, 7)       # el del Paso
curve([(1130, 60), f, (960, 300), e], WATER, 6)                                            # el de la frontera
sea = [(0, 640), (120, 655), (260, 690), (420, 700), (430, H), (0, H)]
for k in range(5):
    curve([(p[0], p[1] + k * 13) for p in sea[:4]], (112, 108, 96) if k else INK, 2, 3)


def peak(x, y, s):
    d.polygon([(x - s, y), (x - s * .1, y - s * 1.25), (x + s, y)], fill=(188, 163, 119))
    d.line([(x - s, y), (x - s * .1, y - s * 1.25), (x + s, y)], fill=INK, width=3)
    for k in range(4):
        d.line([(x + s * .16 * k, y - s * (1.05 - .24 * k)), (x + s * (.02 + .14 * k), y - s * .1 * (4 - k) * .7)], fill=INK, width=2)


busy = lambda x, y, r: any(math.dist((x, y), px(p)) < r for p in SPOTS)
hills = [(random.gauss(420, 170), random.gauss(140, 48)) for _ in range(34)] + [(random.gauss(860, 120), random.gauss(110, 34)) for _ in range(13)]
for x, y in sorted(hills, key=lambda p: p[1]):
    if not busy(x, y - 20, 56) and 50 < x < W - 50 and y > 70:
        peak(x, y, random.uniform(20, 36))
for cx, cy, n in [(250, 520, 26), (650, 470, 20), (1060, 400, 18), (560, 330, 12)]:
    for _ in range(n):
        x, y = random.gauss(cx, 52), random.gauss(cy, 30)
        if not busy(x, y, 48):
            d.ellipse((x - 8, y - 17, x + 8, y), outline=INK, width=2, fill=(170, 150, 104))
            d.line((x, y, x, y + 7), fill=INK, width=2)
CITY = (770, 640)
for spot in (a, b, c, e, f):
    curve([CITY, ((CITY[0] + spot[0]) / 2 + 30, (CITY[1] + spot[1]) / 2 - 20), spot], INK, 3, 2, True)
for dx, h in [(-26, 24), (-10, 40), (8, 30), (24, 22)]:
    d.rectangle((CITY[0] + dx - 8, CITY[1] - h, CITY[0] + dx + 8, CITY[1]), outline=INK, fill=(190, 160, 112), width=3)
    d.polygon([(CITY[0] + dx - 10, CITY[1] - h), (CITY[0] + dx, CITY[1] - h - 14), (CITY[0] + dx + 10, CITY[1] - h)], fill=INK)
for spot in (a, b, c, e, f):
    d.ellipse((spot[0] - 34, spot[1] - 34, spot[0] + 34, spot[1] + 34), outline=INK, width=3)
d.rectangle((26, 26, W - 26, H - 26), outline=INK, width=4)
d.rectangle((36, 36, W - 36, H - 36), outline=INK, width=2)
rx, ry = 1090, 620  # La rosa.
for k in range(8):
    r = 52 if k % 2 == 0 else 26
    t = k * math.pi / 4
    d.polygon([(rx + math.sin(t) * r, ry - math.cos(t) * r), (rx + math.sin(t + 1.2) * 9, ry - math.cos(t + 1.2) * 9), (rx, ry)], fill=INK)
    d.line((rx, ry, rx + math.sin(t) * r, ry - math.cos(t) * r), fill=INK, width=2)
paper.filter(ImageFilter.GaussianBlur(0.7)).save(OUT, optimize=True)
print(OUT)
