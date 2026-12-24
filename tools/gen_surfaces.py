"""Texturas de detalle del juego (docs/16 §6): dos imágenes de 512x512 que se repiten sin costura, hechas aquí con
números, sin nada descargado. Cada canal es un tipo de superficie; 0,5 = no cambia nada.
  surface_worn.png:  R tela · G cuero · B pelo · A metal
  surface_world.png: R madera · G piedra · B tierra · A manchas grandes (desgaste, suciedad)
Uso: python3 tools/gen_surfaces.py
"""
from pathlib import Path

import numpy as np
from PIL import Image

N = 512
OUT = Path(__file__).resolve().parent.parent / "game/assets/textures"
rng = np.random.default_rng(11)
X, Y = np.meshgrid(np.arange(N) / N, np.arange(N) / N)


def noise(fx, fy, power=1.0, seed=None):
    """Ruido suave que se repite: `fx`, `fy` = cuántas manchas caben a lo ancho y a lo alto."""
    r = np.random.default_rng(seed) if seed is not None else rng
    spectrum = np.fft.fft2(r.standard_normal((N, N)))
    kx = np.fft.fftfreq(N) * N
    ky = np.fft.fftfreq(N) * N
    k = np.sqrt((kx[None, :] / fx) ** 2 + (ky[:, None] / fy) ** 2)
    out = np.fft.ifft2(spectrum * np.exp(-(k ** 2)) if power == 1.0 else spectrum / (1 + k ** power)).real
    return (out - out.mean()) / out.std()


def cells(count, seed):
    """Distancia a los dos puntos más cercanos (grietas, granos), sin costura."""
    r = np.random.default_rng(seed)
    p = (np.stack(np.meshgrid(np.arange(count), np.arange(count)), -1).reshape(-1, 2) + r.random((count * count, 2)) * 0.9) / count
    grid = p.reshape(count, count, 2)
    ix = (X * count).astype(int)
    iy = (Y * count).astype(int)
    near = []
    for dy in (-1, 0, 1):
        for dx in (-1, 0, 1):
            q = grid[(iy + dy) % count, (ix + dx) % count]
            ddx = np.abs(X - q[..., 0]); ddx = np.minimum(ddx, 1 - ddx)
            ddy = np.abs(Y - q[..., 1]); ddy = np.minimum(ddy, 1 - ddy)
            near.append(np.hypot(ddx, ddy))
    near = np.sort(np.stack(near), 0)
    return near[0] * count, near[1] * count


def pack(a, spread=1.0):
    return np.clip(0.5 + a * 0.16 * spread, 0, 1)


# Tela: hilos cruzados con grosor irregular, y arrugas suaves.
threads = 64
warp = np.sin(X * TAU * threads + noise(6, 6, seed=1) * 0.5) if (TAU := 2 * np.pi) else 0
weft = np.sin(Y * TAU * threads + noise(6, 6, seed=2) * 0.5)
check = np.sign(np.sin(X * TAU * threads / 2) * np.sin(Y * TAU * threads / 2))
cloth = np.where(check > 0, warp, weft) * 0.55 + noise(4, 90, seed=3) * 0.35 + noise(90, 4, seed=4) * 0.35 + noise(5, 7, seed=5) * 0.7
# Cuero: granos pequeños con surcos, y marcas de uso.
d1, d2 = cells(44, 6)
leather = np.clip((d2 - d1) * 2.6, 0, 1) * 1.7 - 1.2 + noise(9, 9, seed=7) * 0.7
scratch = noise(3, 160, seed=8)
leather += np.where(scratch > 1.9, 1.1, 0.0)
# Pelo: mechones a lo largo de Y.
hair = noise(110, 3, seed=9) * 0.8 + noise(34, 2.2, seed=10) * 0.9
# Metal: martillado suave, rayas finas y picaduras.
m1, _ = cells(14, 12)
metal = (m1 - 0.45) * 1.5 + noise(2.5, 140, seed=13) * 0.45 + noise(12, 12, seed=14) * 0.4
pits = noise(70, 70, seed=15)
metal -= np.where(pits > 2.0, 1.6, 0.0)
# Madera: vetas a lo largo de Y, con nudos.
bend = noise(2.2, 1.4, seed=16) * 0.035
grain = np.sin((X + bend) * TAU * 14 + noise(3, 2, seed=17) * 1.6)
wood = grain * 0.7 + noise(120, 3.2, seed=18) * 0.7 + noise(26, 2.4, seed=19) * 0.6
crack = noise(60, 2, seed=20)
wood -= np.where(crack > 1.8, 1.5, 0.0)
# Piedra: caras rotas, grietas y poros.
s1, s2 = cells(7, 21)
t1, t2 = cells(23, 22)
stone = noise(5, 5, 2.4, seed=23) * 0.85 + noise(40, 40, seed=24) * 0.35
stone -= np.clip(0.07 - (s2 - s1), 0, 1) * 16 * (noise(4, 4, seed=25) > 0.0)
stone -= np.clip(0.12 - (t2 - t1), 0, 1) * 2.2
# Tierra: grumos y piedrecitas.
e1, _ = cells(26, 26)
earth = noise(12, 12, 2.2, seed=27) * 0.8 + noise(80, 80, seed=28) * 0.4 + np.clip(0.26 - e1, 0, 1) * 7 * (noise(9, 9, seed=29) > 0.6)
# Manchas grandes.
cloud = noise(3.2, 3.2, 2.6, seed=30)

OUT.mkdir(parents=True, exist_ok=True)
for name, four in (("surface_worn", (cloth, leather, hair, metal)), ("surface_world", (wood, stone, earth, cloud))):
    layers = [pack((c - c.mean()) / c.std()) for c in four]
    Image.fromarray((np.stack(layers, -1) * 255).astype(np.uint8), "RGBA").save(OUT / f"{name}.png", optimize=True)
    print(name, (OUT / f"{name}.png").stat().st_size // 1024, "KB")
