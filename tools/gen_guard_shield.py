"""El escudo del soldado con escudo (shield_guard): cinco tablas desiguales con pintura gastada, una cambiada y atada con cuerda,
flejes, canto de hierro y una placa en punta en el centro. Es alto y tosco, para que no se confunda con el de Aren (docs/24).
Uso: python tools/gen_guard_shield.py  ->  game/assets/sculpts/guard_shield.{json,png,_n.png}   (numpy y Pillow)"""
import json, os
import numpy as np
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = f"{ROOT}/game/assets/sculpts/guard_shield"
S = 1024
rng = np.random.default_rng(11)
#        borde izq., ancho, arriba, abajo, cuánto sobresale, pintada
PLANKS = [(-0.300, 0.112, 0.435, -0.440, 0.000, 1), (-0.185, 0.124, 0.480, -0.472, 0.004, 1), (-0.058, 0.118, 0.492, -0.486, -0.002, 1),
          (0.063, 0.110, 0.455, -0.478, 0.006, 0), (0.176, 0.124, 0.446, -0.436, 0.001, 1)]
THICK, WIDE, BEND, GRIP = 0.030, 0.30, 0.040, 0.09
step = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(np.clip((np.asarray(x, float) - a) / (b - a), 0, 1))


# --- El dibujo ----------------------------------------------------------------------------------------------------------
def noise(w, h, nx, ny):
    """Ruido suave de −1 a 1, con nx × ny manchas."""
    a = Image.fromarray(rng.uniform(-1, 1, (max(ny, 2), max(nx, 2))).astype(np.float32), "F")
    return np.asarray(a.resize((w, h), Image.BICUBIC))


def many(w, h, nx, ny, octaves=4):
    return sum(noise(w, h, nx * 2 ** i, ny * 2 ** i) / 1.8 ** i for i in range(octaves)) / 1.9


def blur(a):  # 1-2-1 en los dos sentidos.
    for axis in (0, 1): a = (np.roll(a, 1, axis) + 2 * a + np.roll(a, -1, axis)) / 4
    return a


def wood(w, h, tone, paint):
    """Una tabla: (color, relieve). Veta larga que rodea los nudos, grietas, pintura saltada y mugre en los cantos."""
    X, Y = np.meshgrid(np.linspace(0, 1, w), np.linspace(0, 1, h))
    flow = X + 0.05 * noise(w, h, 2, 4)
    knots = np.zeros((h, w))
    for _ in range(rng.integers(1, 3)):
        kx, ky, r = rng.uniform(0.25, 0.75), rng.uniform(0.1, 0.9), rng.uniform(0.09, 0.14)
        d = np.hypot((X - kx) / r, (Y - ky) * h / w / r / 1.7)
        flow = flow + (X - kx) * 0.9 * np.exp(-d ** 2 * 0.5); knots = np.maximum(knots, np.exp(-d ** 2 * 1.6))
    lines = noise(4096, 1, 60, 2)[0]; fine = noise(4096, 1, 420, 2)[0]
    at = (np.clip(flow, -0.3, 1.3) + 0.3) / 1.6 * 4095
    grain = np.interp(at, np.arange(4096), lines) * 0.6 + np.interp(at, np.arange(4096), fine) * 0.4
    grain = grain * (0.75 + 0.4 * noise(w, h, 3, 12)) + 0.22 * noise(w, h, w // 2, 26)
    crack = step(0.80, 0.97, np.interp(at, np.arange(4096), noise(4096, 1, 34, 2)[0])) * step(-0.1, 0.5, noise(w, h, 2, 6))
    light = 1 + 0.26 * grain + 0.16 * many(w, h, 1, 6) - 0.55 * crack - 0.45 * knots
    color = np.array(tone, float) * light[..., None]
    height = 0.55 * grain - 1.8 * crack - 0.4 * knots
    if paint:  # Pizarra lavada: queda en lo hondo de la veta y se ha ido de los cantos y de donde caen los golpes.
        worn = 0.62 * many(w, h, 2, 9, 5) + 0.30 * grain - 0.62 * np.exp(-np.minimum(X, 1 - X) / 0.055) - 0.5 * np.exp(-np.minimum(Y, 1 - Y) / 0.035) + 0.34 - 0.42 * np.exp(-((Y - 0.42) / 0.10) ** 2)
        k = step(0.0, 0.10, worn)
        coat = np.array([66, 75, 83], float) * (1 + 0.10 * grain + 0.16 * many(w, h, 2, 5))[..., None]
        color = color * (1 - 0.90 * k[..., None]) + coat * 0.90 * k[..., None]; height = height * (1 - 0.35 * k) + 0.7 * k
    edge = 1 - 0.42 * np.exp(-np.minimum(X, 1 - X) / 0.035) - 0.38 * np.exp(-(1 - Y) / 0.10) - 0.14 * np.exp(-Y / 0.04)
    for _ in range(5 if paint else 2):  # Tajos de espada, cortos y claros.
        cx, cy, a, long = rng.uniform(0.2, 0.8), rng.uniform(0.08, 0.8), rng.uniform(-0.7, 0.7), rng.uniform(20, 46)
        px, py = (X - cx) * w, (Y - cy) * h; s, t = px * np.cos(a) + py * np.sin(a), -px * np.sin(a) + py * np.cos(a)
        cut = np.exp(-(t / 1.7) ** 2) * step(long, long * 0.6, np.abs(s))
        color = color * (1 - 0.7 * cut[..., None]) + np.array([122, 98, 72.]) * 0.7 * cut[..., None]; height = height - 2.6 * cut
    return color * edge[..., None], height


def iron(w, h):
    a = many(w, h, w // 40 + 2, h // 40 + 2, 5); pits = step(0.35, 0.75, many(w, h, w // 12 + 2, h // 12 + 2, 3))
    rust = step(0.15, 0.6, many(w, h, w // 60 + 2, h // 30 + 2, 4)) * 0.45
    color = np.array([66, 68, 70.]) * (1 + 0.28 * a - 0.35 * pits)[..., None]
    return color * (1 - rust[..., None]) + np.array([88, 66, 50.]) * (1 + 0.3 * a)[..., None] * rust[..., None], 0.7 * a - 1.2 * pits


def rope(w, h):
    X, Y = np.meshgrid(np.arange(w), np.arange(h)); t = ((X + Y * 0.9) / 11.0) % 1
    lift = np.sin(np.pi * t) ** 0.7
    return np.array([122, 106, 82.]) * (0.42 + 0.66 * lift + 0.10 * noise(w, h, w // 2, h // 2))[..., None], 3 * lift


atlas, relief, boxes = np.zeros((S, S, 3)), np.zeros((S, S)), {}
def put(name, x, y, w, h, made):
    atlas[y:y + h, x:x + w], relief[y:y + h, x:x + w] = made; boxes[name] = (x, y, w, h)
for i, p in enumerate(PLANKS):
    put(f"front{i}", i * 124, 0, 124, 860, wood(124, 860, (98, 76, 54) if p[5] else (126, 104, 78), p[5]))
    put(f"rear{i}", 620 + i * 60, 0, 60, 860, wood(60, 860, (80, 62, 45) if p[5] else (112, 92, 68), 0))
put("iron", 0, 860, 720, 164, iron(720, 164)); put("rope", 720, 860, 200, 80, rope(200, 80)); put("strap", 720, 940, 200, 84, tuple(a * (0.62 if a.ndim == 3 else 0.5) for a in wood(200, 84, (104, 72, 48), 0)))
at = lambda name, u, v: [(boxes[name][0] + 1.5 + np.clip(u, 0, 1) * (boxes[name][2] - 3)) / S, (boxes[name][1] + 1.5 + np.clip(v, 0, 1) * (boxes[name][3] - 3)) / S]

# --- La forma (el frente mira a −Z, como todo lo que lleva el cuerpo) --------------------------------------------------------
P, N, U, T = [], [], [], []
def grid(place, nx, ny):
    base = len(P)
    for j in range(ny + 1):
        for i in range(nx + 1):
            p, n, uv = place(i / nx, j / ny); P.append(np.array(p, float)); N.append(np.array(n, float) / np.linalg.norm(n)); U.append(uv)
    for j in range(ny):
        for i in range(nx):
            a = base + j * (nx + 1) + i
            for t in ((a, a + 1, a + nx + 2), (a, a + nx + 2, a + nx + 1)):
                f = np.cross(P[t[1]] - P[t[0]], P[t[2]] - P[t[0]])
                if np.linalg.norm(f) > 1e-11: T.append((t[0], t[2], t[1]) if f @ (N[t[0]] + N[t[1]] + N[t[2]]) > 0 else t)
bend = lambda x: BEND * (x / WIDE) ** 2
slope = lambda x: 2 * BEND * x / WIDE ** 2
face = lambda x: bend(x) - THICK / 2
for i, (left, w, top, low, out, _) in enumerate(PLANKS):
    # Corte de la tabla, con los cantos matados: [a lo ancho, hondo, normal x, normal z]
    ring = [(0, 0.5, -1, 0), (0, 0.006, -1, -0.4), (0.05, 0, -0.35, -1), (0.35, 0, 0, -1), (0.65, 0, 0, -1), (0.95, 0, 0.35, -1), (1, 0.006, 1, -0.4), (1, 0.5, 1, 0)]
    tilt = 0.012 * (-1) ** i  # El corte de arriba, ni recto ni igual en todas.
    def front(a, b, i=i, left=left, w=w, top=top, low=low, out=out, ring=ring, tilt=tilt):
        u, z, nx, nz = ring[int(round(a * 7))]; z = z * THICK if z == 0.5 else z; x = left + u * w
        rows = [0, 0.006, 0.03, 0.2, 0.4, 0.6, 0.8, 0.97, 0.994, 1]; k = rows[int(round(b * 9))]
        y = (top + tilt * (u - 0.5) * 2) * (1 - k) + low * k; end = 0.005 if k in (0, 1) else 0
        return [x, y, face(x) - out + z + end], [nx + slope(x), 0.8 if k == 0 else -0.8 if k == 1 else 0, nz], at(f"front{i}", 1 - u, k)
    def rear(a, b, i=i, left=left, w=w, top=top, low=low, out=out, tilt=tilt):
        x = left + a * w
        return [x, (top + tilt * (a - 0.5) * 2) * (1 - b) + low * b, face(x) - out + THICK], [-slope(x), 0, 1], at(f"rear{i}", a, b)
    grid(front, 7, 9); grid(rear, 2, 4)
    for y_, up, v in ((top, 1, 0.01), (low, -1, 0.99)):  # Las testas.
        grid(lambda a, b, y_=y_, up=up, v=v: ([left + a * w, y_ + (tilt * (a - 0.5) * 2 if up > 0 else 0), face(left + a * w) - out + 0.005 + b * (THICK - 0.005)], [0, up, 0], at(f"rear{i}", a, v)), 1, 1)

LIFT = 0.008
def band(y0, y1, x0, x1, lift, v0, v1, back=False):
    def place(a, b):
        x = x0 + (x1 - x0) * a; j = int(round(b * 3)); y = y0 if j < 2 else y1; high = lift if j in (1, 2) else -0.012
        z = face(x) - high if not back else face(x) + THICK + high
        s = 1 if back else -1
        return [x, y, z], [[0, 1, s * 0.2], [0, 0.4, s], [0, -0.4, s], [0, -1, s * 0.2]][j], at("iron", a, [v0, v0 + 0.03, v1 - 0.03, v1][j])
    grid(place, 10, 3)
def stud(x0, y0, r, lift, high):
    def place(a, b):
        q = a * 2 * np.pi; h = np.sqrt(max(1 - b * b, 0)); x, y = x0 + r * b * np.cos(q), y0 + r * b * np.sin(q)
        return [x, y, face(x) - lift - high * h], [b * np.cos(q), b * np.sin(q), -h - 0.08], at("iron", 0.86 + 0.05 * b * np.cos(q), 0.5 + 0.2 * b * np.sin(q))
    grid(place, 8, 2)
for y, v in ((0.325, 0.02), (-0.330, 0.24)):
    band(y + 0.030, y - 0.030, -WIDE - 0.006, WIDE + 0.006, LIFT + 0.006, v, v + 0.2); band(y + 0.020, y - 0.020, -WIDE, WIDE, 0.004, v, v + 0.12, True)
    for i, p in enumerate(PLANKS): stud(p[0] + p[1] / 2, y + 0.004 * (-1) ** i, 0.0125, LIFT + 0.006, 0.010)
for side in (-1, 1):  # Los dos cantos, forrados de hierro.
    top, low = (PLANKS[0] if side < 0 else PLANKS[-1])[2:4]
    def rim(a, b, side=side, top=top, low=low):
        j = int(round(a * 3)); x = side * (WIDE - 0.020 if j in (0, 3) else WIDE + 0.006); z = face(side * WIDE) + (-0.0065 if j < 2 else THICK + 0.004)
        if j in (0, 3): z -= slope(WIDE) * 0.022
        return [x, top - 0.012 - (top - low - 0.024) * b, z], [[0, 0, -1], [side, 0, -1], [side, 0, 1], [0, 0, 1]][j], at("iron", b, 0.5 + 0.12 * j)
    grid(rim, 3, 8)
def plate(a, b):  # La placa del centro: un rombo aplastado con punta, no la media bola de Aren.
    q = a * 2 * np.pi; s = 1 / (abs(np.cos(q)) ** 1.25 + abs(np.sin(q)) ** 1.25) ** (1 / 1.25); x, y = 0.108 * b * s * np.cos(q), 0.135 * b * s * np.sin(q)
    high = 0.010 if b > 0.76 else 0.010 + 0.052 * (1 - b / 0.76) ** 0.85
    n = [0, 0, -1] if b > 0.8 else [np.cos(q) * 0.9, np.sin(q) * 0.7, -1]
    return [x, y, face(x) - (-0.004 if b == 1 else high)], n, at("iron", 0.35 + 0.16 * b * s * np.cos(q), 0.5 - 0.46 * b * s * np.sin(q))
grid(plate, 24, 8)
for x, y in ((0.083, 0), (-0.083, 0), (0, 0.104), (0, -0.104)): stud(x, y, 0.008, 0.009, 0.007)
left, w, top, low, out, _ = PLANKS[3]
for y in (0.205, 0.183, 0.161, -0.196, -0.218):  # La tabla cambiada va atada a sus vecinas con tres y dos vueltas de cuerda.
    def cord(a, b, y=y):
        t = a * 2 * np.pi; q = b * 2 * np.pi; x = left + w / 2 + (w / 2 + 0.016) * np.cos(t); s = np.sin(t)
        z = face(x) + THICK / 2 - np.sign(s) * abs(s) ** 0.35 * (THICK / 2 + 0.010); out_ = np.array([np.cos(t) * 0.6, 0, -s]); out_ /= np.linalg.norm(out_)
        n = out_ * np.cos(q) + np.array([0, 1, 0]) * np.sin(q)
        return np.array([x, y + 0.010 * s * (1 if y > 0 else -1), z]) + n * 0.0085, n, at("rope", (a * 3) % 1.0 if a < 1 else 1, b)
    grid(cord, 18, 5)
def grip(a, b):  # La agarradera de cuero, por dentro.
    q = a * 2 * np.pi; y = 0.09 - 0.18 * b; arch = 0.046 * max(np.sin(np.pi * b), 0) ** 0.5
    return [GRIP + 0.018 * np.cos(q), y, bend(GRIP) + THICK / 2 + arch + 0.007 * np.sin(q)], [np.cos(q), 0, np.sin(q) + 1e-6], at("strap", b, a)
grid(grip, 8, 8)

# --- Guardar --------------------------------------------------------------------------------------------------------------
relief = blur(relief) * 1.6
n = np.stack([-np.gradient(relief, axis=1), np.gradient(relief, axis=0), np.ones_like(relief)], -1); n /= np.linalg.norm(n, axis=-1, keepdims=True)
Image.fromarray(np.clip(atlas, 0, 255).astype(np.uint8)).save(OUT + ".png", optimize=True)
Image.fromarray(((n * 0.5 + 0.5) * 255).astype(np.uint8)).save(OUT + "_n.png", optimize=True)
flat = lambda a, d: [round(float(q), d) for q in np.asarray(a).ravel()]
json.dump({"points": flat(P, 4), "normals": flat(N, 3), "uvs": flat(U, 4), "triangles": [int(i) for t in T for i in t]}, open(OUT + ".json", "w"), separators=(",", ":"))
print("escudo", len(P), "puntos", len(T), "triángulos")
