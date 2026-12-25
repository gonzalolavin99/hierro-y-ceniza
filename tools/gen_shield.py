"""El escudo de Aren, sacado de su lámina: tablas combadas, dos flejes, umbo y agarradera (docs/24).
Uso: python tools/gen_shield.py  ->  game/assets/sculpts/aren_shield.{json,png,_n.png}"""
import json, os
import cv2, numpy as np

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
WIDE, TALL, THICK, BEND, ROUND = 0.44, 0.86, 0.034, 0.045, 0.06
QUAD = np.float32([[311, 364], [436, 373], [331, 772], [460, 757]])  # esquinas del escudo en la lámina de frente
W, H = 512, 1024
sheet = cv2.imread(f"{ROOT}/docs/estilo/referencias/aren_b.jpg")
face = cv2.warpPerspective(sheet, cv2.getPerspectiveTransform(QUAD, np.float32([[0, 0], [W, 0], [0, H], [W, H]])), (W, H), flags=cv2.INTER_CUBIC, borderMode=cv2.BORDER_REPLICATE).astype(np.float32)
u, v = np.meshgrid(np.linspace(0, 1, W), np.linspace(0, 1, H))
step = lambda a, b, x: np.clip((x - a) / (b - a), 0, 1)
k = (step(0.83, 0.86, u) * step(0.22, 0.24, v) * (1 - step(0.63, 0.65, v)))[..., None]
face = face * (1 - k) + face[:, ::-1] * k  # Los dedos tapan ese canto: se copia el otro.
bossy = face.copy()  # El umbo va en 3D y centrado: debajo, tablas seguidas.
rows = np.arange(H); mid = (rows > 0.395 * H) & (rows < 0.645 * H)
src = np.where(mid, 0.235 * H + np.abs((rows - 0.395 * H) % (0.3 * H) - 0.15 * H), rows).astype(int)
face = face[src]
plain = face[int(H * 0.63):int(H * 0.785)]  # Tablas sin herrajes, para el revés.
rows = [plain if i % 2 == 0 else plain[::-1] for i in range(7)]
back = np.concatenate(rows)[:H] * 0.62
spot_ = bossy[int(H * 0.405):int(H * 0.635), 184:430]
atlas = np.concatenate([face, back], 1)
atlas[-spot_.shape[0]:, -spot_.shape[1]:] = spot_  # El dibujo del umbo, en una esquina del revés que no se usa.
atlas = np.clip(atlas + 0.6 * (atlas - cv2.GaussianBlur(atlas, (0, 0), 2)), 0, 255)
g = np.log(cv2.cvtColor(atlas.astype(np.uint8), cv2.COLOR_BGR2GRAY).astype(np.float32) / 255 + 0.06)
g = g - cv2.GaussianBlur(g, (0, 0), 9)
n = np.stack([-cv2.Sobel(g, cv2.CV_32F, 1, 0) * 0.7, cv2.Sobel(g, cv2.CV_32F, 0, 1) * 0.7, np.ones_like(g)], -1)
n /= np.linalg.norm(n, axis=-1, keepdims=True)
out = f"{ROOT}/game/assets/sculpts/aren_shield"
cv2.imwrite(out + ".png", atlas.astype(np.uint8)); cv2.imwrite(out + "_n.png", ((n[..., ::-1] * 0.5 + 0.5) * 255).astype(np.uint8))

P, N, U, T = [], [], [], []
def tri(a, b, c):  # Godot: el lado visto es el que gira como el reloj.
    f = np.cross(np.subtract(P[b], P[a]), np.subtract(P[c], P[a]))
    if np.linalg.norm(f) > 1e-10: T.append((a, c, b) if f @ (np.add(N[a], N[b]) + N[c]) > 0 else (a, b, c))
def grid(place, nx, ny):
    base = len(P)
    for j in range(ny + 1):
        for i in range(nx + 1):
            p, n, uv = place(i / nx, j / ny); P.append(p); N.append(np.asarray(n) / np.linalg.norm(n)); U.append(uv)
    for j in range(ny):
        for i in range(nx):
            a = base + j * (nx + 1) + i
            tri(a, a + 1, a + nx + 2); tri(a, a + nx + 2, a + nx + 1)
def half(y):  # medio ancho a cada altura: las esquinas, redondeadas
    d = np.clip((abs(y) - (TALL / 2 - ROUND)) / ROUND, 0, 1)
    return WIDE / 2 - ROUND * (1 - np.sqrt(1 - d * d))
bend = lambda x: BEND * (x / (WIDE / 2)) ** 2
slope = lambda x: 2 * BEND * x / (WIDE / 2) ** 2
ease = lambda t: 0.5 - 0.5 * np.cos(np.pi * t)
def spot(x, y, lift): return [x, y, bend(x) - THICK / 2 - lift]
def uv(x, y): return [np.clip(1 - (x / WIDE + 0.5), 0.015, 0.985) * 0.5, np.clip(0.5 - y / TALL, 0.008, 0.992)]
def front(a, b):
    y = TALL / 2 - TALL * ease(b); x = (a * 2 - 1) * half(y)
    return spot(x, y, 0), [slope(x), 0, -1], uv(x, y)
def rear(a, b):
    y = TALL / 2 - TALL * ease(b); x = (a * 2 - 1) * half(y)
    return [x, y, bend(x) + THICK / 2], [-slope(x), 0, 1], [0.505 + 0.49 * np.clip(x / WIDE + 0.5, 0, 1), 0.008 + 0.75 * np.clip(0.5 - y / TALL, 0, 1)]
grid(front, 10, 12); grid(rear, 8, 12)
edge = [((-1), b) for b in np.linspace(0, 1, 13)] + [(1, b) for b in np.linspace(1, 0, 13)]
base = len(P)
for s, b in edge + edge[:1]:  # el canto
    y = TALL / 2 - TALL * ease(b); x = s * half(y)
    m = np.array([x / WIDE, (y / TALL) ** 5 * 16, 0]); m /= np.linalg.norm(m)
    for z in (-1, 1): P.append([x, y, bend(x) + z * THICK / 2]); N.append(m); U.append([0.7 + 0.03 * z, 0.01 + 0.74 * np.clip(0.5 - y / TALL, 0, 1)])
for i in range(len(edge)):
    a = base + i * 2; tri(a, a + 1, a + 3); tri(a, a + 3, a + 2)
for top, low in ((0.114, 0.208), (0.798, 0.893)):  # los flejes, en resalte
    ys = [TALL * (0.5 - top), TALL * (0.5 - low)]
    def band(a, b, ys=ys):
        x = (a * 2 - 1) * WIDE * 0.507; j = int(round(b * 3)); y = ys[0] if j < 2 else ys[1]
        return spot(x, y, 0.011 if j in (1, 2) else -0.004), [[0, 1, -0.2], [0, 0.35, -1], [0, -0.35, -1], [0, -1, -0.2]][j], uv(x, y - 0.004 * (1 if j < 2 else -1))
    grid(band, 10, 3)
    for ux in (0.225, 0.52, 0.725, 0.93):  # remaches
        x0, y0 = (0.5 - ux) * WIDE, sum(ys) / 2
        def stud(a, b, x0=x0, y0=y0):
            q, r = a * 2 * np.pi, b * 0.0135; h = np.sqrt(1 - b * b)
            return spot(x0 + r * np.cos(q), y0 + r * np.sin(q), 0.0105 + 0.009 * h), [b * np.cos(q), b * np.sin(q), -h - 0.05], uv(x0 + r * np.cos(q), y0 + r * np.sin(q))
        grid(stud, 8, 2)
CU, CV, RU, RV = 1 + (512 - 246 + 307 - 184) / 512, (H - 236 + 533 - 414) / 1024, 0.215, 0.105  # el dibujo del umbo
def boss(a, b):
    q = a * 2 * np.pi; r = 0.092 * b; rim = b > 0.82
    lift = 0.006 if rim else 0.006 + 0.05 * np.sqrt(max(1 - (b / 0.86) ** 2, 0))
    n = [0, 0, -1] if rim else [b * np.cos(q), b * np.sin(q), -np.sqrt(max(1 - b * b, 0.05))]
    x, y = r * np.cos(q), r * np.sin(q)
    return spot(x, y, -0.002 if b == 1 else lift), n, [(CU - b * RU * np.cos(q)) * 0.5, CV - b * RV * np.sin(q)]
grid(boss, 18, 7)
def grip(a, b):  # la agarradera de cuero, por dentro
    q = a * 2 * np.pi; y = 0.075 - 0.15 * b; out_ = 0.05 * np.sin(np.pi * b) ** 0.5
    return [0.017 * np.cos(q), y, THICK / 2 + out_ + 0.007 * np.sin(q)], [np.cos(q), 0, np.sin(q)], [0.52 + 0.02 * a, 0.3 + 0.1 * b]
grid(grip, 6, 8)
flat = lambda a, d: [round(float(q), d) for q in np.asarray(a).ravel()]
json.dump({"points": flat(P, 4), "normals": flat(N, 3), "uvs": flat(U, 4), "triangles": [int(i) for t in T for i in t]}, open(out + ".json", "w"), separators=(",", ":"))
print("escudo", len(P), "puntos", len(T), "triángulos")
