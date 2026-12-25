#!/usr/bin/env python3
"""Dibuja docs/estilo/acto4_plan.png: el mapa del Acto IV visto desde arriba, su perfil de alturas y la luz de cada tramo.

Es un plano para diseñar (docs/22_ACTO_IV_GUION_Y_DISENO.md), no se usa en el juego.
Uso: python3 tools/gen_act4_plan.py
"""
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont

W, H = 2000, 1240
OUT = Path(__file__).resolve().parent.parent / "docs/estilo/acto4_plan.png"
FONT = "/usr/share/fonts/truetype/dejavu/DejaVuSans%s.ttf"
INK = (52, 44, 38)
PAPER = (232, 222, 200)
EMBER = (206, 104, 38)
RUST = (150, 52, 36)
X0, X1, Z1 = 60, W - 60, 273.0
MAP_Y, MAP_K = 330, 5.2  # centro del mapa y píxeles por metro a lo ancho

# nombre, z inicial, z final, cielo arriba, cielo abajo, hora
PARTS = [
    ("A · Camino de los Carros", 0, 53, (120, 110, 140), (240, 160, 90), "última tarde"),
    ("B · El Primer Alto", 53, 92, (70, 70, 110), (200, 110, 80), "se pone el sol"),
    ("C · El Pinar", 92, 150, (24, 30, 54), (58, 72, 100), "anochece"),
    ("Última fogata", 150, 174, (12, 14, 28), (40, 36, 48), "noche"),
    ("D · La Puerta", 174, 196, (10, 12, 24), (62, 44, 38), "noche cerrada"),
    ("E · El Abrigo", 196, 237, (30, 34, 58), (190, 130, 70), "antes del alba"),
    ("F · Aren", 237, 273, (120, 140, 170), (236, 206, 160), "amanece"),
]
# z, altura en metros
LINE = [(0, 0), (12, 2), (24, 5), (40, 8.5), (53, 9), (92, 9), (108, 6.5), (126, 5), (142, 5.6), (152, 7), (172, 7), (180, 9), (188, 10.5),
        (196, 12), (208, 12), (210, 13), (222, 13), (224, 14), (235, 14), (240, 15), (273, 15)]
WIDE = [(0, 11), (40, 11), (52, 7), (56, 17), (74, 15), (92, 17), (100, 25), (145, 25), (152, 26), (190, 26), (197, 21), (236, 21), (238, 18), (273, 18)]


def font(size, bold=False):
    return ImageFont.truetype(FONT % ("-Bold" if bold else ""), size)


def x_of(z):
    return X0 + (X1 - X0) * z / Z1


def text(d, at, words, size=20, fill=INK, bold=False, anchor="mm", halo=None):
    d.text(at, words, font=font(size, bold), fill=fill, anchor=anchor, stroke_width=3 if halo else 0, stroke_fill=halo)


def draw_map(img, d, rng):
    zs = np.linspace(0, Z1, 360)
    half = np.interp(zs, [p[0] for p in WIDE], [p[1] for p in WIDE]) + np.convolve(rng.normal(0, 1.6, 360), np.ones(7) / 7, "same")
    bend = 9 * np.sin(zs / 9.0) * np.clip((44 - zs) / 44, 0, 1)
    top = [(x_of(z), MAP_Y - (h - b) * MAP_K) for z, h, b in zip(zs, half, bend)]
    low = [(x_of(z), MAP_Y + (h + b) * MAP_K) for z, h, b in zip(zs, half, bend)]
    glade = [(x_of(z), MAP_Y + 52 * MAP_K * 0.72 if 116 < z < 137 else y) for (z, (_, y)) in zip(zs, low)]
    for k in range(5, 0, -1):  # Las laderas, en capas.
        tone = tuple(int(a + (b - a) * k / 5) for a, b in zip((150, 142, 126), PAPER))
        grow = k * 11
        d.polygon([(x, y - grow) for x, y in top] + [(x, y + grow) for x, y in reversed(glade)], fill=tone)
    d.polygon(top + glade[::-1], fill=(196, 182, 148), outline=INK)
    way = [(x_of(z), MAP_Y + b * MAP_K) for z, b in zip(zs, bend)]
    d.line(way, fill=(150, 118, 82), width=17, joint="curve")
    d.line(way, fill=(214, 190, 146), width=11, joint="curve")
    for _ in range(150):  # Los pinos.
        z, off = rng.uniform(94, 148), rng.uniform(-23, 23)
        if abs(off) < 3.4 or (116 < z < 137 and off > 14):
            continue
        x, y = x_of(z), MAP_Y + off * MAP_K
        d.polygon([(x, y - 11), (x - 6, y + 5), (x + 6, y + 5)], fill=(74, 88, 66), outline=(50, 60, 48))
    d.line([(x_of(125), MAP_Y), (x_of(127), MAP_Y + 130)], fill=(150, 118, 82), width=5)
    for z, half_wide in ((74, 15), (196, 24), (237.5, 20)):  # Las empalizadas, con su puerta.
        for side in (-1, 1):
            for i in range(int((half_wide - 3) * MAP_K / 7)):
                y = MAP_Y + side * (3 * MAP_K + i * 7)
                d.ellipse([x_of(z) - 4, y - 4, x_of(z) + 4, y + 4], fill=(104, 74, 50), outline=INK)
    for i in range(5):
        x, y = x_of(6 + i * 6.4), MAP_Y + (-6.5 + 9 * np.sin((6 + i * 6.4) / 9.0) * (44 - 6 - i * 6.4) / 44) * MAP_K
        d.rectangle([x - 13, y - 7, x + 13, y + 7], fill=(150, 150, 152), outline=INK)
    for z, off in ((203, 13), (214, 13), (225, 13), (217, -14), (227, -14)):  # Las tiendas, encendidas.
        x, y = x_of(z), MAP_Y + off * MAP_K
        d.rectangle([x - 21, y - 17, x + 21, y + 17], fill=(244, 206, 138), outline=INK)
        d.line([(x - 21, y), (x + 21, y)], fill=INK, width=2)
    d.rectangle([x_of(206) - 22, MAP_Y - 36, x_of(206) + 22, MAP_Y - 20], fill=(120, 84, 54), outline=INK)
    d.arc([x_of(158), MAP_Y - 185, x_of(212), MAP_Y - 85], 180, 355, fill=EMBER, width=4)

    for z, off in ((10, 9), (160, 9)):
        x, y = x_of(z), MAP_Y + off * MAP_K
        d.ellipse([x - 13, y - 13, x + 13, y + 13], fill=EMBER, outline=INK, width=2)
    for z, off in ((68, 0), (81, -4), (82, 4), (88, -9), (187, -3), (187, 3), (191, 8), (191, -9)):
        x, y = x_of(z), MAP_Y + off * MAP_K
        d.ellipse([x - 7, y - 7, x + 7, y + 7], fill=(92, 112, 136), outline=INK)
    for z, off in ((108, -2), (126, 4), (128, 20)):
        x, y = x_of(z), MAP_Y + off * MAP_K
        d.ellipse([x - 7, y - 7, x + 7, y + 7], fill=RUST, outline=INK)
    x, y = x_of(256), MAP_Y
    d.ellipse([x - 15, y - 15, x + 15, y + 15], fill=(92, 112, 136), outline=INK, width=3)
    notes = [(26, -92, "Los carros y el Regente"), (127, 168, "El registro de la capital"), (185, -172, "Atajo"), (214, -52, "La mesa de la sopa"), (256, 32, "Aren"), (160, 76, "Fogata 2"), (20, 122, "Fogata 1")]
    for z, off, words in notes:
        text(d, (x_of(z), MAP_Y + off), words, 18, halo=PAPER)


def draw_profile(d):
    base, k = 905, 11.0
    for name, a, b, *_ in PARTS:
        d.line([(x_of(b), 600), (x_of(b), base)], fill=(186, 172, 148), width=2)
        text(d, ((x_of(a) + x_of(b)) / 2, 622), name, 19 if b - a > 30 else 14, bold=True)
    pts = [(x_of(z), base - 30 - h * k) for z, h in LINE]
    d.polygon([(X0, base)] + pts + [(X1, base)], fill=(158, 146, 126))
    d.line(pts, fill=INK, width=5, joint="curve")
    for z, h, side in ((2, 0, 1), (72, 9, 0), (128, 5, 0), (162, 7, 0), (216, 13, 0), (256, 15, 0)):
        text(d, (x_of(z) + 26 * side, base - 52 - h * k), "%+d m" % h if h else "0 m", 20, bold=True)
    text(d, (X0, base + 22), "Alturas (exageradas para que se vean bien)", 16, anchor="lm")


def draw_light(img, d):
    top, low = 960, 1130
    for name, a, b, up, down, hour in PARTS:
        xa, xb = int(x_of(a)), int(x_of(b))
        t = np.linspace(0, 1, low - top)[:, None, None]
        img.paste(Image.fromarray(np.broadcast_to(np.array(up) * (1 - t) + np.array(down) * t, (low - top, xb - xa, 3)).astype(np.uint8)), (xa, top))
        d.rectangle([xa, top, xb, low], outline=INK, width=2)
        text(d, ((xa + xb) / 2, low + 22), hour, 18 if b - a > 25 else 14)
    text(d, (X0, low + 60), "La luz de cada tramo: todo el acto pasa en una noche", 18, anchor="lm")


def legend(d):
    x = 940
    for color, words in ((EMBER, "fogata"), ((92, 112, 136), "hombres de Aren"), (RUST, "saqueadores"), ((150, 150, 152), "carros del Regente"), ((244, 206, 138), "tiendas")):
        d.ellipse([x, 1182, x + 16, 1198], fill=color, outline=INK)
        text(d, (x + 24, 1190), words, 18, anchor="lm")
        x += 60 + int(d.textlength(words, font=font(18)))


def main():
    rng = np.random.default_rng(4)
    img = Image.new("RGB", (W, H), PAPER)
    d = ImageDraw.Draw(img)
    text(d, (W / 2, 44), "ACTO IV · LA FRONTERA", 38, bold=True)
    text(d, (W / 2, 84), "Se llega por la izquierda, desde la presa (norte) · La frontera, a la derecha (sur)", 18)
    draw_map(img, d, rng)
    draw_profile(d)
    draw_light(img, d)
    legend(d)
    img.save(OUT, optimize=True)
    print(OUT)


if __name__ == "__main__":
    main()
