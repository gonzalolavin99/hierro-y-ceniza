#!/usr/bin/env python3
"""Hace la cabeza de un personaje a partir de su lámina (docs/23): cara en 3D, pelo, orejas y su textura.

  python tools/gen_face.py kael        (necesita: mediapipe, opencv-python-headless, scipy, pillow, numpy)

Lee docs/estilo/referencias/<quien>_a.jpg (frente, tres cuartos y perfil arriba; espaldas abajo) y
tools/faces/<quien>.json (dónde está cada cosa en el dibujo). Escribe game/assets/faces/<quien>.png y <quien>.json,
que BodyMesh cose al esqueleto (portrait_head.gd). MediaPipe (Apache 2.0) solo se usa aquí: el juego no lo lleva.
"""
import json, os, sys
import cv2, numpy as np
from scipy.interpolate import LinearNDInterpolator, NearestNDInterpolator
from scipy.ndimage import gaussian_filter1d
from scipy.spatial import cKDTree

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
WHO = sys.argv[1]
CFG = json.load(open(f"{ROOT}/tools/faces/{WHO}.json"))
SRC = cv2.imread(f"{ROOT}/docs/estilo/referencias/{CFG['image']}")
if "flip" in CFG:  # Un perfil que mira a la izquierda, dado la vuelta en su sitio: las cuentas son para la derecha.
    x, y, w, h = CFG["flip"]; SRC[y:y + h, x:x + w] = SRC[y:y + h, x:x + w][:, ::-1].copy()
EYE_Y, IPD = 0.1135, CFG.get("ipd", 0.063)
ATLAS = 1024
NECK = CFG.get("neck_mesh")  # El cuello, en la misma malla que la cabeza: su pintura va en una franja más, debajo.
TALL = ATLAS + (256 if NECK else 0)
FACE_R, SIDE_R, HAIR_R = (0, 0, 480, 600), (480, 0, 544, 600), (0, 600, 1024, 424)


def landmarks(box):
    import mediapipe as mp
    x, y, w, h = box
    for size in (3, 1, 2):
        crop = cv2.resize(SRC[y:y + h, x:x + w], None, fx=size, fy=size, interpolation=cv2.INTER_CUBIC)
        net = mp.solutions.face_mesh.FaceMesh(static_image_mode=True, refine_landmarks=True, max_num_faces=1, min_detection_confidence=0.05)
        got = net.process(cv2.cvtColor(crop, cv2.COLOR_BGR2RGB)).multi_face_landmarks
        if got:
            return np.array([(l.x * w + x, l.y * h + y, l.z * w) for l in got[0].landmark])
    sys.exit("No encuentro la cara en %s" % (box,))


def topology():
    from mediapipe.python.solutions import face_mesh_connections as c
    edges = {tuple(sorted(e)) for e in c.FACEMESH_TESSELATION}
    near = {}
    for a, b in edges:
        near.setdefault(a, set()).add(b); near.setdefault(b, set()).add(a)
    tris = {tuple(sorted((a, b, k))) for a, b in edges for k in near[a] & near[b]}
    loop = lambda pairs: _loop([tuple(p) for p in pairs])
    return tris, loop(c.FACEMESH_FACE_OVAL)


def _loop(pairs):
    nxt = {}
    for a, b in pairs:
        nxt.setdefault(a, []).append(b); nxt.setdefault(b, []).append(a)
    out, prev, now = [pairs[0][0]], None, pairs[0][0]
    while True:
        step = [k for k in nxt[now] if k != prev][0]
        if step == out[0]:
            return out
        out.append(step); prev, now = now, step


R_EYE_UP, R_EYE_LOW = [33, 246, 161, 160, 159, 158, 157, 173, 133], [33, 7, 163, 144, 145, 153, 154, 155, 133]
L_EYE_UP, L_EYE_LOW = [263, 466, 388, 387, 386, 385, 384, 398, 362], [263, 249, 390, 373, 374, 380, 381, 382, 362]
IN_UP = [78, 191, 80, 81, 82, 13, 312, 311, 310, 415, 308]
IN_LOW = [78, 95, 88, 178, 87, 14, 317, 402, 318, 324, 308]

front = landmarks(CFG["front"])
side = landmarks(CFG.get("side_look", CFG["side"]))
tris, oval = topology()
for (x, y, w, h), (dx, dy) in CFG.get("clone", []):  # Tapar algo del dibujo (una trenza que solo va a un lado) con otro trozo.
    soft_ = cv2.GaussianBlur(np.pad(np.ones((h - 16, w - 16)), 8), (0, 0), 4)[..., None]
    SRC[y:y + h, x:x + w] = SRC[y:y + h, x:x + w] * (1 - soft_) + SRC[dy:dy + h, dx:dx + w] * soft_
for wide_, line_ in CFG.get("paper", []):  # Un mechón suelto contra el fondo: papel.
    x, y = CFG["bg"][0]; cv2.polylines(SRC, [np.array(line_, np.int32)], False, [int(v) for v in SRC[y, x]], wide_)
if "erase" in CFG:  # Mechones sueltos que cruzan la cara: se borran.
    gone = np.zeros(SRC.shape[:2], np.uint8)
    for wide_, line_ in CFG["erase"]: cv2.polylines(gone, [np.array(line_, np.int32)], False, 1, wide_)
    SRC = cv2.inpaint(SRC, gone, 5, cv2.INPAINT_TELEA)
BARE = np.zeros(SRC.shape[:2], np.uint8)
if "bare" in CFG:  # Piel que tapaban los mechones: dentro de estos contornos no hay pelo; lo oscuro se rellena con la piel de alrededor.
    for poly in CFG["bare"]: cv2.fillPoly(BARE, [np.array(poly, np.int32)], 1)
    near_ = cv2.dilate(BARE, np.ones((41, 41)))
    gone = cv2.dilate(((SRC.max(-1) < 128) & (near_ == 1)).astype(np.uint8), np.ones((7, 7)))
    skin_only = SRC.copy(); from scipy.ndimage import distance_transform_edt as _edt
    ok_ = (gone == 0) & (SRC[..., 2].astype(int) - SRC[..., 0] > 28) & (near_ == 1); at_ = _edt(~ok_, return_distances=False, return_indices=True)
    skin_only = np.where(ok_[..., None], SRC, cv2.GaussianBlur(SRC[at_[0], at_[1]], (0, 0), 5))
    soft_ = cv2.GaussianBlur((BARE & (1 - ok_.astype(np.uint8))).astype(np.float32), (0, 0), 1.2)[..., None]
    SRC = np.clip(SRC * (1 - soft_) + skin_only * soft_, 0, 255).astype(np.uint8)
# Fuera los triángulos de más (tres vecinos que no son una cara).
count = {}
for t in tris:
    for e in ((t[0], t[1]), (t[1], t[2]), (t[0], t[2])):
        count[e] = count.get(e, 0) + 1
tris = [t for t in tris if min(count[(t[0], t[1])], count[(t[1], t[2])], count[(t[0], t[2])]) < 3 or not all(count[e] > 2 for e in ((t[0], t[1]), (t[1], t[2]), (t[0], t[2])))]

k = IPD / abs(front[473, 0] - front[468, 0])
x0 = (front[168, 0] + front[152, 0] + front[1, 0]) / 3
eye_py = (front[468, 1] + front[473, 1]) / 2
Y = lambda py: (eye_py - np.asarray(py, float)) * k + EYE_Y
PY = lambda y: eye_py - (np.asarray(y) - EYE_Y) / k
X = lambda px: (np.asarray(px, float) - x0) * k
PX = lambda x: np.asarray(x) / k + x0
SY = CFG.get("side_dy", 0.0)
print("escala: x =", "(px - %.1f) * %.6f" % (x0, k), "| y = (%.1f - py) * %.6f + %.4f" % (eye_py, k, EYE_Y))

# --- La hondura: la del dibujo de frente se corrige con lo que se mide de perfil.
P = np.stack([X(front[:, 0]), Y(front[:, 1]), -front[:, 2] * k], 1)
ear_px = CFG["ear_px"]  # Dónde cae el oído en el perfil: ahí está z = 0.004.
SZ = lambda px: (np.asarray(px, float) - ear_px) * k + 0.004
PZ = lambda z: (np.asarray(z) - 0.004) / k + ear_px
seen = [i for i in range(468) if front[i, 0] < x0 + 4]
F = lambda p: np.stack([np.ones(len(p)), p[:, 2], np.abs(p[:, 0]) * 10, p[:, 0] ** 2 * 100, p[:, 1], p[:, 2] ** 2 * 10], 1)
A = F(P[seen]); b = SZ(side[seen, 0])
w = np.ones(len(seen))
for _ in range(8):
    c = np.linalg.solve((A * w[:, None]).T @ A + np.eye(A.shape[1]) * 1e-4, (A * w[:, None]).T @ b)
    w = 1 / (1 + ((A @ c - b) / 0.004) ** 2)
P[:, 2] = F(P) @ c
print("hondura: punta de la nariz", P[1, 2].round(4), "barbilla", P[152, 2].round(4), "frente", P[10, 2].round(4), "oído", P[234, 2].round(4), "| alto", P[152, 1].round(4), P[10, 1].round(4))

# --- Recortar: fondo, piel, pelo y tela, por color.
# El fondo es lo liso que toca los bordes; el pelo, lo que no es piel dentro del contorno a mano alzada de `hair_zone`.
flood = np.zeros((SRC.shape[0] + 2, SRC.shape[1] + 2), np.uint8)
soft = cv2.GaussianBlur(SRC, (0, 0), 0.7)
for seed in CFG["bg"]:
    cv2.floodFill(soft.copy(), flood, tuple(seed), 0, (2, 2, 2), (2, 2, 2), 4 | cv2.FLOODFILL_MASK_ONLY | (1 << 8))
backdrop = flood[1:-1, 1:-1]
lab = cv2.cvtColor(SRC, cv2.COLOR_BGR2LAB).astype(float)
def far_from(name):
    pts = np.array([lab[y, x] for x, y in CFG["seeds"][name]])
    return np.min([np.linalg.norm((lab - p) * [CFG.get("light", 0.6), 1.6, 1.6], axis=2) for p in pts], axis=0)
is_hair = (far_from("hair") < far_from("skin")) & (backdrop == 0)
kind = np.where(backdrop == 1, 0, np.where(is_hair, 2, 1))
def clean(m, n=3):
    m = cv2.morphologyEx(m.astype(np.uint8), cv2.MORPH_OPEN, np.ones((2, 2)))
    return cv2.morphologyEx(m, cv2.MORPH_CLOSE, np.ones((n, n)))
drawn = np.zeros(SRC.shape[:2], np.uint8)
for poly in CFG["hair_zone"]: cv2.fillPoly(drawn, [np.array(poly, np.int32)], 1)
for poly in CFG.get("face_hole", []): cv2.fillPoly(drawn, [np.array(poly, np.int32)], 0)
if "hair_solid" in CFG:  # Pelo del color de la piel: manda el contorno a mano, no el color.
    is_hair = (backdrop == 0) & (drawn == 1); kind = np.where(is_hair, 2, np.where(kind == 2, 1, kind))
hair = clean(is_hair & (drawn == 1)) & (1 - BARE)
# `mane`: melena y barba le rodean la cara. Todo lo que hay en `hair_zone` (calva incluida) va en la cáscara, salvo `face_zone`.
MANE = "mane" in CFG
if MANE:
    whole = clean((backdrop == 0) & (drawn == 1))
    bare_face = np.zeros_like(drawn)
    for poly in CFG["mane"]["face_zone"]: cv2.fillPoly(bare_face, [np.array(poly, np.int32)], 1)
    hair = whole * (1 - bare_face)
BROWS = ([70, 63, 105, 66, 107, 55, 65, 52, 53, 46], [300, 293, 334, 296, 336, 285, 295, 282, 283, 276])
keep = np.zeros_like(hair)  # Cejas, ojos y lo de dentro de la cara no son pelo, por oscuros que sean.
def zone(lm, ids, grow):
    m = np.zeros_like(hair); cv2.fillPoly(m, [cv2.convexHull(lm[ids, :2].astype(np.int32))], 1)
    return cv2.dilate(m, np.ones((grow, grow)))
for lm, sides in ((front, (0, 1)), (side, (0,))):
    for n in sides:
        keep |= zone(lm, BROWS[n], CFG.get("brow_grow", 5)) | zone(lm, (R_EYE_UP + R_EYE_LOW, L_EYE_UP + L_EYE_LOW)[n], 9)
    keep |= zone(lm, [50, 280, 61, 291, 172, 397, 152, 148, 377, 58, 288] if lm is front else [50, 61, 172, 152, 148, 0], 5)
if not MANE: hair &= 1 - keep
for name in ("front", "side", "back"):  # Solo la mancha grande: ni cejas, ni ojos, ni barba.
    x, y, w_, h_ = CFG[name]
    n, lb, st, _ = cv2.connectedComponentsWithStats(hair[y:y + h_, x:x + w_])
    big = 1 + np.argmax(st[1:, 4])
    hair[y:y + h_, x:x + w_] = (lb == big)
for box in CFG.get("not_hair", []):
    x, y, w_, h_ = box; hair[y:y + h_, x:x + w_] = 0
tail_mask = np.zeros_like(hair)
if "tail" in CFG:
    cv2.fillPoly(tail_mask, [np.array(CFG["tail"]["cut"], np.int32)], 1)
back_tail = np.zeros_like(hair)
if "tail_back" in CFG:
    cv2.fillPoly(back_tail, [np.array(CFG["tail_back"], np.int32)], 1)

# El perfil de verdad (frente, nariz, labios, barbilla) es el borde del dibujo de lado.
face_now = LinearNDInterpolator(P[:468, :2], P[:468, 2])
py_ = np.arange(CFG["side"][1] + 2, CFG["side"][1] + CFG["side"][3] - 2)
line_y, line_z = [], []
for q in py_:
    y = float(Y(q - SY))
    if not P[152, 1] + 0.004 < y < P[10, 1] - 0.002: continue
    row = np.nonzero(1 - backdrop[q, CFG["side"][0]:CFG["side"][0] + CFG["side"][2]])[0]
    if not len(row): continue
    px = row[-1] + CFG["side"][0]; now_z = float(face_now(0, y))
    if hair[q, max(px - 3, 0)] or np.isnan(now_z): continue
    line_y.append(y); line_z.append(np.clip(SZ(px) - now_z, -0.022, 0.022))
line_y, line_z = np.array(line_y[::-1]), gaussian_filter1d(np.array(line_z[::-1]), 3)
dz = np.interp(P[:, 1], line_y, line_z)
nose_row = np.exp(-((P[:, 1] - (P[1, 1] + 0.006)) / 0.02) ** 2)
P[:, 2] += dz * np.exp(-(P[:, 0] / (0.052 - 0.036 * nose_row)) ** 2)
print("perfil: corrige entre", line_z.min().round(4), "y", line_z.max().round(4))

verts, uvs, faces, shapes = [], [], [], {n: {} for n in ("blink", "brows_up", "brows_down", "brows_sad", "open", "smile")}
def add(p, uv):
    verts.append(np.asarray(p, float)); uvs.append(uv); return len(verts) - 1
def tri(a, b, c, away):
    """Da la vuelta al triángulo si hace falta, para que mire lejos de `away`."""
    pa, pb, pc = verts[a], verts[b], verts[c]
    n = np.cross(pb - pa, pc - pa)
    if np.linalg.norm(n) < 1e-10: return
    faces.append((a, b, c) if n @ ((pa + pb + pc) / 3 - away) > 0 else (a, c, b))
def quad(a, b, c, d, away): tri(a, b, c, away); tri(a, c, d, away)

atlas = np.zeros((TALL, ATLAS, 4), np.uint8)
def paste(rect, box, img):
    """Pega el trozo `box` del dibujo en `rect` de la textura; devuelve cómo pasar de punto del dibujo a UV."""
    x, y, w_, h_ = box; rx, ry, rw, rh = rect
    M = np.array([[rw / w_, 0, rx - x * rw / w_], [0, rh / h_, ry - y * rh / h_]])
    part = cv2.warpAffine(img, M, (ATLAS, TALL), flags=cv2.INTER_LANCZOS4, borderMode=cv2.BORDER_REPLICATE)
    atlas[ry:ry + rh, rx:rx + rw, :3] = part[ry:ry + rh, rx:rx + rw]; atlas[ry:ry + rh, rx:rx + rw, 3] = 255
    return lambda px, py: ((px * M[0, 0] + M[0, 2]) / ATLAS, (py * M[1, 1] + M[1, 2]) / TALL)

# --- La cara. Los mechones que la tapan se borran de la piel: van aparte, delante.
skin_img = SRC.copy()
hide = cv2.dilate(hair, np.ones((5, 5)))
brow = np.zeros_like(hair)
for ids in BROWS:
    cv2.fillPoly(brow, [front[ids, :2].astype(np.int32)], 1)
oval_px = np.zeros_like(hair); cv2.fillPoly(oval_px, [front[oval, :2].astype(np.int32)], 1)
for up_ in range(6, 60, 6): oval_px |= np.roll(cv2.erode(oval_px, np.ones((3, 3))), -6, 0)
STRANDS = CFG.get("strands", False)  # ¿Le caen mechones por delante de la cara? Si no, el pelo de los lados lo dice el perfil.
hole = hide & (1 - cv2.dilate(brow, np.ones((3, 3)))) & cv2.dilate(oval_px, np.ones((25, 25)))
skin_img = cv2.inpaint(skin_img, hole, 6, cv2.INPAINT_TELEA)
side_img = cv2.inpaint(SRC, int(STRANDS) * cv2.dilate(hair, np.ones((5, 5))) & zone(side, [i for i in oval if front[i, 0] < x0 + 4], 15), 6, cv2.INPAINT_TELEA)
# Hacia las sienes y la mandíbula, el dibujo de frente se estira: ahí manda el de perfil (a la izquierda, en espejo).
right = [i for i in range(468) if front[i, 0] < x0 + 2]
gx, gy_ = np.meshgrid(np.arange(SRC.shape[1], dtype=float), np.arange(SRC.shape[0], dtype=float))
bx, by_, bw, bh = [int(v) for v in (*(front[oval, :2].min(0) - 8), *(np.ptp(front[oval, :2], axis=0) + 16))]
cut = (slice(by_, by_ + bh), slice(bx, bx + bw))
fx, fy = gx[cut], gy_[cut]
away = np.abs(fx - x0)
# El sitio del perfil sale de la hondura, igual que en las sienes y la cáscara: así la cara y lo que sigue casan sin corte.
def depth_of(ids):
    at_ = np.abs(P[ids, :2] * [1, 0]) + P[ids, :2] * [0, 1]
    z_ = LinearNDInterpolator(at_, P[ids, 2])(away * k, Y(fy))
    return np.where(np.isnan(z_), NearestNDInterpolator(at_, P[ids, 2])(away * k, Y(fy)), z_)
_z = depth_of(right)
if CFG.get("own_sides"):  # Una cara que no es simétrica: cada lado, con su hondura (si no, la piel se estira a rayas junto a la oreja).
    _z = np.where(fx > x0, depth_of([i for i in range(468) if front[i, 0] > x0 - 2]), _z)
    _z = cv2.GaussianBlur(_z, (0, 0), 2)
q = np.stack([PZ(_z), fy + SY], -1).astype(np.float32)
seen_side = cv2.remap(side_img, q[..., 0], q[..., 1], cv2.INTER_LANCZOS4).astype(float)
half_w = np.abs(front[oval, 0] - x0).max()
_edge = sorted((front[i, 1], abs(front[i, 0] - x0)) for i in oval if front[i, 0] < x0)  # Lo ancha que es la cara en cada fila.
row_w = np.maximum(np.interp(fy, [q_[0] for q_ in _edge], [q_[1] for q_ in _edge]), half_w * 0.75)
mix = np.clip((away / row_w - 0.66) / 0.24, 0, 1); mix = (mix * mix * (3 - 2 * mix))[..., None]
near_mean = (skin_img[cut][(mix[..., 0] > 0.3) & (mix[..., 0] < 0.7)].mean(0) / np.maximum(seen_side[(mix[..., 0] > 0.3) & (mix[..., 0] < 0.7)].mean(0), 1))
skin_img[cut] = np.clip(skin_img[cut] * (1 - mix) + seen_side * mix * (near_mean * (1 - mix) + mix), 0, 255)
lo, hi = front[oval, :2].min(0) - [6, 60], front[oval, :2].max(0) + 6
fuv = paste(FACE_R, (lo[0], lo[1], hi[0] - lo[0], hi[1] - lo[1]), skin_img)
base = [add(P[i], fuv(front[i, 0], front[i, 1])) for i in range(468)]
mid = np.array([0, 0.09, 0.0])
for a, b_, c in tris:  # De cara: el giro se mira en el dibujo, no en el bulto (la nariz lo engañaría).
    turn = np.cross(P[b_, :2] - P[a, :2], P[c, :2] - P[a, :2])
    faces.append((base[a], base[b_], base[c]) if turn > 0 else (base[a], base[c], base[b_]))
face_z = LinearNDInterpolator(P[:468, :2], P[:468, 2])

# Los ojos: el dibujado, un poco hundido; al parpadear baja el párpado de arriba.
for up, low, iris in ((R_EYE_UP, R_EYE_LOW, 468), (L_EYE_UP, L_EYE_LOW, 473)):
    c0 = P[up + low].mean(0)
    ring = up + low[1:-1][::-1]
    deep = [add(P[i], fuv(front[i, 0], front[i, 1])) for i in ring]
    ball = [add((P[i] + (c0 - P[i]) * 0.45) + [0, 0, 0.0004], fuv(*(front[i, :2] + (front[up + low, :2].mean(0) - front[i, :2]) * 0.45))) for i in ring]
    core = add(np.array([c0[0], c0[1], c0[2] + 0.0012]), fuv(*front[up + low, :2].mean(0)))
    for n in range(len(ring)):
        m = (n + 1) % len(ring)
        quad(deep[n], deep[m], ball[m], ball[n], c0 - [0, 0, 0.05]); tri(ball[n], ball[m], core, c0 - [0, 0, 0.05])
    for a, b_ in zip(up[1:-1], low[1:-1]):
        shapes["blink"][base[a]] = (P[b_] - P[a]) * 0.94 + [0, 0, 0.0035]
    wide = abs(P[up[0], 0] - P[up[-1], 0])
    for i in range(468):  # La piel de encima acompaña.
        if i in up or i in low or P[i, 1] < c0[1]: continue
        d = np.hypot((P[i, 0] - c0[0]) / (wide * 0.6), (P[i, 1] - c0[1]) / 0.012)
        if d < 1.6: shapes["blink"][base[i]] = np.array([0, -0.0045, 0.002]) * np.exp(-d * d)
# La boca: detrás, oscuro.
lips = np.zeros(3) + P[IN_UP + IN_LOW].mean(0)
mx, my = [int(v) for v in front[13, :2]]
near_lips = SRC[my - 12:my + 13, mx - 12:mx + 13].astype(int).sum(2)
dark = fuv(mx - 12 + near_lips.argmin() % 25, my - 12 + near_lips.argmin() // 25)
ring = IN_UP + IN_LOW[1:-1][::-1]
gap = [add(P[i] + [0, 0, -0.004], dark) for i in ring]
core = add(lips - [0, 0, 0.012], dark)
for n in range(len(ring)): tri(gap[n], gap[(n + 1) % len(ring)], core, lips - [0, 0, 0.05])
chin_y, mouth_y = P[152, 1], P[14, 1]
half = abs(P[61, 0] - P[291, 0]) / 2
low_side = set(IN_LOW[1:-1]) | {17, 14, 15, 16, 84, 181, 91, 146, 314, 405, 321, 375, 87, 86, 85, 180, 90, 77, 316, 315, 404, 320, 307, 317, 402, 318, 324, 88, 178, 95, 179, 89, 96, 403, 319, 325, 18, 83, 182, 106, 43, 313, 406, 335, 273}
def opened(p):
    f = np.clip((mouth_y + 0.002 - p[1]) / 0.012, 0, 1) * np.exp(-(p[0] / 0.05) ** 2)
    return np.array([0, -0.0105, -0.002]) * f
for i in range(468):
    x_ = abs(P[i, 0]) / half
    if i in low_side: shapes["open"][base[i]] = np.array([0, -0.0115, -0.002]) * max(1 - x_ ** 2, 0) ** 0.7
    elif P[i, 1] < mouth_y - 0.002: shapes["open"][base[i]] = opened(P[i])
    corner = np.exp(-((abs(P[i, 0]) - half) / 0.016) ** 2 - ((P[i, 1] - lips[1]) / 0.016) ** 2)
    if corner > 0.05: shapes["smile"][base[i]] = np.array([np.sign(P[i, 0]) * 0.0032, 0.0052, -0.001]) * corner
    by = P[[105, 334], 1].mean()
    near_b = np.exp(-((P[i, 1] - by) / 0.014) ** 2) * (abs(P[i, 0]) < 0.066)
    if near_b > 0.05:
        inner = np.exp(-((abs(P[i, 0]) - 0.012) / 0.018) ** 2); s = np.sign(P[i, 0])
        shapes["brows_up"][base[i]] = np.array([0, 0.0055, 0]) * near_b
        shapes["brows_down"][base[i]] = np.array([-s * 0.002, -0.0055 * inner + 0.0008, 0.0008]) * near_b
        shapes["brows_sad"][base[i]] = np.array([0, 0.0065 * inner - 0.0025 * (1 - inner), 0]) * near_b
for n, i in enumerate(ring):
    if i in low_side: shapes["open"][gap[n]] = shapes["open"][base[i]]
shapes["open"][core] = np.array([0, -0.005, 0])

# --- Lo demás de la cabeza: del óvalo de la cara a las orejas, el cuello y la nuca, con la piel del perfil.
box = CFG["side_skin"]
from scipy.ndimage import distance_transform_edt
def fill(img, good):
    at = distance_transform_edt(1 - good.astype(np.uint8), return_distances=False, return_indices=True)
    return img[at[0], at[1]]
solid_in = np.where(tail_mask == 1, cv2.erode(hair, np.ones((3, 3))), cv2.erode(1 - backdrop, np.ones((5, 5))))
side_paint = fill(SRC, solid_in)
if CFG.get("tidy"):  # La coleta, sin el fondo que asoma entre los mechones.
    own = cv2.dilate(tail_mask, np.ones((9, 9))) == 1
    side_paint = side_paint.copy(); side_paint[own] = fill(SRC, cv2.erode(hair, np.ones((3, 3))) & cv2.erode((SRC.max(-1) < 112).astype(np.uint8), np.ones((3, 3))))[own]
suv = paste(SIDE_R, box, side_paint)
skin_mid = np.median(SRC[(kind == 1) & (oval_px == 1)], axis=0)
print("piel", "%02x%02x%02x" % tuple(int(v) for v in skin_mid[::-1]), "ancho", wear if "wear" in globals() else "")
side_uv = lambda p: suv(np.clip(PZ(p[2]), box[0] + 2, box[0] + box[2] - 2), np.clip(PY(p[1]) + SY, box[1] + 2, box[1] + box[3] - 2))
wear, neck = abs(P[oval, 0]).max() + CFG.get("ear_out", 0.002), CFG.get("neck", 0.045 if NECK else 0.055)  # Con el cuello cosido, la mandíbula se mete dentro de él.
ears = {1: wear, -1: wear, 0: wear}
if CFG.get("own_sides"):
    for s_ in (1, -1): ears[s_] = max(s_ * P[oval, 0]) + CFG.get("ear_out", 0.002)
R0 = [add(P[i], side_uv(P[i])) for i in oval]
prev = R0
top, bot = P[10, 1], P[152, 1]
targets = [[], [], []]
for i in oval:
    x, y, z = P[i]
    s = np.sign(x) if abs(x) > 1e-4 else 0.0
    jaw_y = P[61, 1] + CFG.get("jaw_up", 0.004); under = np.clip((jaw_y - y) / (jaw_y - bot), 0, 1)
    over = np.clip((y - 0.125) / (top - 0.125), 0, 1)
    a = np.array([s * ears[int(s)] * (1 - 0.1 * over), y + 0.004, min(0.012, z - 0.01)]) * (1 - under) + np.array([x * 1.02, y + 0.012, z - 0.05]) * under
    a = a * (1 - over) + np.array([x * 1.04, y + 0.03 * over, 0.03]) * over
    b_ = np.array([s * ears[int(s)] * 0.92 if y > 0.05 else s * neck, max(y, 0.005) - (0.02 if y < 0.05 else 0), -0.05]) * (1 - under) + np.array([np.clip(x * 1.0, -neck, neck), y + 0.03, 0.0]) * under
    targets[0].append(P[i] * 0.45 + a * 0.55 + [s * 0.004 * (1 - under) * (1 - over), 0, -0.006 * over]); targets[1].append(a); targets[2].append(b_)
for ring_ in targets:
    now = [add(p, side_uv(p)) for i, p in zip(oval, ring_)]
    for n in range(len(oval)):
        m = (n + 1) % len(oval)
        if min(P[oval[n], 1], P[oval[m], 1]) < EYE_Y + 0.034: quad(prev[n], prev[m], now[m], now[n], mid)  # Más arriba ya cubre la cáscara.
    prev = now
if CFG.get("forehead"):  # Sin cáscara, la frente acababa en un canto: sigue, redonda, por debajo del pelo.
    line_ = [i for i in oval if P[i, 1] > top - 0.03]
    at_ = [oval.index(i) for i in line_]
    if max(at_) - min(at_) > len(line_): line_ = [oval[(n - len(oval) // 2) % len(oval)] for n in sorted((n + len(oval) // 2) % len(oval) for n in at_)]
    prev = [base[i] for i in line_]
    for up, deep_ in ((0.007, 0.003), (0.0135, 0.0095), (0.018, 0.019), (0.0195, 0.034), (0.019, 0.052)):
        now = [add(P[i] * [1 - deep_ * 1.2, 1, 1] + [0, up, -deep_], fuv(front[i, 0], front[i, 1] + up / k * 0.8 + 1)) for i in line_]
        for n in range(len(line_) - 1): quad(prev[n], prev[n + 1], now[n + 1], now[n], np.array([0, 0.06, -0.03]))
        prev = now
SKULL = range(R0[0], len(verts))
for idx in range(len(verts)):  # Al hablar, la barbilla baja también por debajo.
    if idx >= R0[0] and verts[idx][1] < mouth_y - 0.004 and verts[idx][2] > 0.03:
        shapes["open"][idx] = opened(verts[idx])

# --- Las orejas: la del perfil, con bulto.
e = np.array(CFG["ear"], float)
ec = e.mean(0)
for s in (1, -1):
    grid = []
    for f, lift in ((1.0, -0.006), (0.93, 0.0065), (0.72, 0.0065), (0.4, 0.002), (0.0, 0.001)):
        row = []
        for px, py in e:
            q = ec + (np.array([px, py]) - ec) * f
            back = (e[:, 0].max() - q[0]) / np.ptp(e[:, 0])  # 0 donde se une a la cara, 1 en el borde de atrás.
            p = np.array([s * (ears[s] - 0.002 + (lift + 0.002) * min(back * 2.2, 1) + back * np.ptp(e[:, 0]) * k * 0.42), float(Y(q[1] - SY)), float(SZ(q[0]))])
            row.append(add(p, suv(*q)))
        grid.append(row)
    for a, b_ in zip(grid, grid[1:]):
        for n in range(len(e)):
            m = (n + 1) % len(e)
            quad(a[n], a[m], b_[m], b_[n], np.array([0, 0.09, 0.0]))

# --- El pelo: una cáscara con la silueta del dibujo, pintada desde los cuatro lados; donde no hay pelo, es transparente.
def span(mask, box, y_px):
    x, y, w_, h_ = box
    row = np.nonzero(mask[int(np.clip(round(y_px), y, y + h_ - 1)), x:x + w_])[0]
    return (row[0] + x, row[-1] + x) if len(row) else None
fb, sb, bb = CFG["front"], CFG["side"], CFG["back"]
y_top = max(Y(np.nonzero(hair[fb[1]:fb[1] + fb[3], fb[0]:fb[0] + fb[2]].any(1))[0][0] + fb[1]), 0.18)
y_bot = Y(CFG["hair_bottom"])
ROWS, COLS = 37, 56
ys = y_top - (y_top - y_bot) * (np.linspace(0, 1, ROWS) ** 1.35)
wl, wr, zf, zb = [], [], [], []
for y in ys:
    f = span(clean(kind != 0), fb, PY(y)); g = span(clean(kind != 0) * (1 - tail_mask), sb, PY(y) + SY)
    if MANE:
        f, g, h = span(whole, fb, PY(y)), span(whole, sb, PY(y) + SY), span(whole, bb, PY(y) + CFG["back_dy"])
        both = [(x0 - q[0], q[1] - x0) for q in (f,) if q] + [(q[1] - CFG["back_x0"], CFG["back_x0"] - q[0]) for q in (h,) if q]
        if both: f = (x0 - max(q[0] for q in both), x0 + max(q[1] for q in both))
    wl.append(-X(f[0]) if f else np.nan); wr.append(X(f[1]) if f else np.nan)
    zf.append(SZ(g[1]) if g else np.nan); zb.append(SZ(g[0]) if g else np.nan)
def smooth(v, s=0.8):
    v = np.array(v, float); ok = ~np.isnan(v)
    v = np.interp(np.arange(len(v)), np.nonzero(ok)[0], v[ok])
    return gaussian_filter1d(v, s, mode="nearest")
wl, wr, zf, zb = map(smooth, (wl, wr, zf, zb))
if "puff" in CFG:  # Rizos con cuerpo: lo que abulta el dibujo a cada altura, igual a los dos lados, y un poco más.
    wl = wr = np.maximum(wl, wr) * CFG["puff"]; zb = zb * CFG["puff"]
dome = np.sqrt(1 - (1 - np.clip((y_top - ys) / 0.022, 0, 1)) ** 2)  # La coronilla se cierra redonda.
mz = (zf + zb) / 2; zf, zb = mz + (zf - mz) * dome, mz + (zb - mz) * dome
low = CFG.get("hair_low", {})
zc = CFG.get("hair_center", -0.01)
back_x0 = CFG["back_x0"]; back_dy = CFG.get("back_dy", 0.0)

OY = np.linspace(P[oval, 1].min() + 0.002, P[oval, 1].max() - 0.004, 40)  # Lo ancha que es la cara a cada altura.
OX = np.array([np.abs(np.interp(q, *zip(*sorted((P[i, 1], abs(P[i, 0])) for i in oval if P[i, 0] > 0)))) for q in OY])

_up = sorted((P[i, 0], P[i, 1]) for i in oval if P[i, 1] > EYE_Y - 0.01)
roof = lambda x: np.interp(x, [q[0] for q in _up], [q[1] for q in _up])  # Hasta dónde sube la cara en cada x.

EAR_Z = float(SZ(max(q[0] for q in CFG["ear"])))  # Donde empieza la oreja.

def shell(y, a, sink=False):
    """Un punto de la cáscara. `a` = 0 delante, ±π la nuca."""
    g = lambda v: np.interp(-y, -ys, v)
    x = np.sin(a) * (g(wr) if np.sin(a) > 0 else g(wl))
    c = np.cos(a)
    f, b_ = g(zf), g(zb)
    mid_z = min(max(zc, b_ + 0.01), f - 0.01) if f - b_ > 0.03 else (f + b_) / 2
    z = mid_z + c * ((f - mid_z) if c > 0 else (mid_z - b_))
    if c > 0 and y < top + 0.03:  # Delante de la cara, pegado a ella; hacia las sienes y la coronilla, a su aire.
        edge = np.interp(y, OY, OX) if y < top else OX[-3]
        fz = float(face_z(np.clip(x, -edge * 0.97, edge * 0.97), np.clip(y, bot + 0.004, top - 0.002)))
        if not np.isnan(fz):
            free = max(np.clip((abs(x) / edge - (0.7 if STRANDS else 0.93)) / (0.35 if STRANDS else 0.2), 0, 1), np.clip((y - top + 0.012) / 0.03, 0, 1))
            if MANE: free = max(free, np.clip((CFG["mane"]["beard_y"] - y) / 0.03, 0, 1))  # La barba, a su aire.
            free = free * free * (3 - 2 * free)
            fz -= max(y - top, 0) * 1.1  # Por encima de la cara, la frente se va hacia atrás.
            off = 0.0026 + 0.003 * np.clip((roof(x) - y) / 0.02, 0, 1)
            if not STRANDS and not MANE and y > EYE_Y:  # El borde de abajo se mete en la frente: sin escalón.
                off -= 0.0056 * np.clip((roof(x) - y + 0.002) / 0.013, 0, 1) * np.clip((0.86 - abs(x) / edge) / 0.1, 0, 1)
            if not STRANDS and not MANE:  # Y en la sien nace de la cara misma, a ras.
                rim = np.clip((top - 0.01 - y) / 0.02, 0, 1) * np.clip((1.12 - abs(x) / edge) / 0.15, 0, 1)
                off = min(off, off * (1 - rim) - 0.001 * rim)
            close = max(min(z, fz + off + (0.006 if STRANDS else 0)), fz + off)
            loose = max(z, fz + off) if abs(x) < edge else z
            z = close * (1 - free) + loose * free
            if not STRANDS:  # En la sien, la cáscara sale de donde acaba la cara, no por delante (saldría la ceja dos veces).
                # Y de ahí a la oreja, en curva: una cabeza es redonda, no una caja.
                span_x = max((g(wr) if np.sin(a) > 0 else g(wl)) - edge * 0.93, 1e-4)
                bend = np.sqrt(max(1 - np.clip((abs(x) - edge * 0.93) / span_x, 0, 1) ** 2, 0))
                cap = 0.008 + (fz + off - 0.008) * bend
                z = min(z, cap + 0.05 * np.clip((y - top + 0.025) / 0.025, 0, 1))
            if MANE and abs(x) > edge * 0.93:  # De la cara a la oreja, en diagonal: se ve igual de frente que de lado.
                lean = fz + off - (abs(x) - edge * 0.93) * 0.9
                z = min(z, lean + 0.16 * np.clip((CFG["mane"]["beard_y"] + 0.03 - y) / 0.11, 0, 1) ** 1.5 + 0.2 * np.clip((y - top + 0.01) / 0.03, 0, 1))
    if sink and not STRANDS and not MANE and c > 0:  # Entre la cara y la oreja, por abajo, se mete en la piel: sin raya.
        f = np.clip((EYE_Y + 0.02 - y) / 0.026, 0, 1) * np.clip((z - EAR_Z + 0.002) / 0.012, 0, 1)
        x, z = x * (1 - 0.13 * f), z - 0.006 * f
    return np.array([x, y, z])

around = np.linspace(-np.pi, np.pi, 90)
for i in SKULL[len(oval):]:  # La calavera, siempre por dentro del pelo.
    p = verts[i]
    if p[1] < EYE_Y - 0.03: continue
    ring_ = np.array([shell(p[1], a) for a in around])[:, [0, 2]]
    me = p[[0, 2]]; r_ = np.hypot(*me)
    if r_ < 1e-3: continue
    hit = ring_[np.argmax((ring_ @ me) / (np.linalg.norm(ring_, axis=1) * r_))]
    limit = np.hypot(*hit) - 0.005
    if r_ > limit: verts[i] = np.array([me[0] * limit / r_, p[1], me[1] * limit / r_])

inner = cv2.erode(hair, np.ones((3, 3)))
hair_rgb = fill(SRC, inner).astype(float)
means = {}
for name in ("front", "side", "back"):  # Los tres dibujos, con la misma luz.
    x, y, w_, h_ = CFG[name]; means[name] = SRC[y:y + h_, x:x + w_][inner[y:y + h_, x:x + w_] == 1].mean(0)
for name in means:
    if CFG.get("no_level"): break  # Con calva, cada dibujo tiene más o menos piel: la media no dice nada.
    x, y, w_, h_ = CFG[name]; hair_rgb[y:y + h_, x:x + w_] *= np.mean(list(means.values()), axis=0) / means[name]
hair_rgb = np.clip(hair_rgb, 0, 255).astype(np.uint8)
print("pelo", "%02x%02x%02x" % tuple(int(v) for v in np.mean(list(means.values()), axis=0)[::-1]))
rx, ry, rw, rh = HAIR_R
gy = np.linspace(0, 1, 60); ga = np.linspace(-np.pi, np.pi, 140)
grid = np.array([[shell(np.interp(v, np.linspace(0, 1, ROWS), ys), a, True) for a in ga] for v in gy])
big = np.stack([cv2.resize(grid[..., n], (rw, rh), interpolation=cv2.INTER_LINEAR) for n in range(3)], -1)
an = np.linspace(-np.pi, np.pi, rw)[None, :].repeat(rh, 0)
def pull(px, py, extra=None):
    m = cv2.GaussianBlur((hair if extra is None else hair * (1 - extra)).astype(np.float32), (0, 0), 0.9)
    px, py = px.astype(np.float32), py.astype(np.float32)
    return cv2.remap(hair_rgb, px, py, cv2.INTER_LANCZOS4).astype(float), cv2.remap(m, px, py, cv2.INTER_LINEAR)
side_px, side_py = PZ(big[..., 2]), PY(big[..., 1]) + SY
wide = np.interp(big[..., 1], OY, OX)
views = [(pull(PX(big[..., 0]), PY(big[..., 1])), np.clip(np.cos(an), 0, 1)),
         (pull(side_px, side_py, tail_mask), np.abs(np.sin(an)) * CFG.get("side_weight", 1.05)),
         (pull(back_x0 - big[..., 0] / k, PY(big[..., 1]) + back_dy, back_tail), np.clip(-np.cos(an), 0, 1))]
inside = np.clip((np.abs(big[..., 0]) / abs(P[oval, 0]).max() - 0.72) / 0.26, 0, 1)
inside = np.where((np.cos(an) > 0) & (big[..., 1] < top + 0.012), inside * inside * (3 - 2 * inside), 1)  # Delante de la cara, solo el dibujo de frente.
if MANE:  # La oreja, una sola vez: la del perfil.
    past = np.clip((np.abs(big[..., 0]) - CFG["mane"]["side_from"]) / 0.006 + 0.5, 0, 1)
    past = np.where((np.cos(an) > 0) & (big[..., 1] > CFG["mane"]["beard_y"] - 0.02) & (big[..., 1] < top - 0.01), past, -1)
    views[0] = (views[0][0], np.where(past >= 0, np.maximum(1 - past, 0.001), views[0][1]))
    views[1] = (views[1][0], np.where(past >= 0, np.maximum(past, 0.001), views[1][1]))
elif STRANDS: views[1] = (views[1][0], views[1][1] * inside ** 0.5)
else:
    low_front = (np.cos(an) > 0) & (big[..., 1] < roof(big[..., 0]) - 0.013)
    low_front |= (np.cos(an) > 0) & (np.abs(big[..., 0]) > wide * 0.93) & (big[..., 1] < top - 0.03)
    # Por encima, el centro es del dibujo de frente y las sienes, del perfil: pelo y piel, los dos del mismo sitio.
    temple = np.clip((np.abs(big[..., 0]) / OX.max() - 0.45) / 0.3, 0, 1)
    band = (np.cos(an) > 0) & ~low_front & (big[..., 1] < top + 0.03)
    # Lo que mira de frente se pinta con el dibujo de frente, también en la sien; lo que mira de lado, con el perfil.
    ahead = np.abs(np.gradient(big[..., 0], axis=1)); aside = np.abs(np.gradient(big[..., 2], axis=1))
    ahead = cv2.GaussianBlur(np.clip((ahead / (ahead + aside + 1e-9) - 0.45) / 0.3, 0, 1), (0, 0), 3)
    views[0] = ((views[0][0][0], np.where(low_front, 0, views[0][0][1])), np.where(low_front, np.maximum(ahead, 0.001), np.where(band, np.maximum(1 - temple, 0.001), views[0][1])))
    views[1] = (views[1][0], np.where(low_front, np.maximum(1 - ahead, 0.001), np.where(band, np.maximum(temple, 0.001), views[1][1])))
W = np.stack([v[1] ** 8 for v in views]); W /= W.sum(0)
alpha = sum(w_ * v[0][1] for w_, v in zip(W, views))
wm = np.stack([w_ * (0.02 + v[0][1]) for w_, v in zip(W, views)]); wm /= wm.sum(0)
rgb = sum(w_[..., None] * v[0][0] for w_, v in zip(wm, views))
if "tail" in CFG:  # Debajo de la coleta también hay pelo.
    under = (np.abs(an) > 2.2) & (big[..., 1] > float(Y(CFG["tail"]["under"])))
    miss = under & (alpha < 0.6)
    if "nape" in CFG:  # [izquierda, derecha, abajo] del pelo de verdad en el dibujo de espaldas: más allá, se repite.
        l_, r_, d_ = CFG["nape"]
        rgb_back, _ = pull(np.clip(back_x0 - big[..., 0] / k, l_, r_), np.minimum(PY(big[..., 1]) + back_dy, 2 * d_ - PY(big[..., 1]) - back_dy))
        miss = (np.abs(an) > 1.9) & (big[..., 1] > float(Y(CFG["tail"]["under"]))) & (alpha < 0.95) | miss
    elif CFG.get("tidy") or CFG.get("under_mirror"):  # Debajo de la coleta, el pelo de al lado en espejo (no una placa lisa).
        cx, hw, low, tie, stop = CFG.get("under_mirror") or CFG["tidy"] + [690, 9999]
        bx_ = back_x0 - big[..., 0] / k; d_ = bx_ - cx
        by_ = PY(big[..., 1]) + back_dy
        bx_ = np.where((np.abs(d_) < hw) & (by_ < stop), cx + np.where(d_ < 0, -1, 1) * (2 * hw - np.abs(d_)), bx_)
        rgb_back, _ = pull(bx_, np.where(by_ > low, 2 * low - by_, by_))
        miss = under & (alpha < 0.95) | (np.abs(an) > 2.2) & (np.abs(d_) < hw) & (by_ > tie) & (by_ < stop)
    else: rgb_back = np.repeat(np.repeat(np.median(rgb[alpha > 0.9], axis=0)[None, None], rh, 0), rw, 1)
    rgb[miss] = rgb_back[miss]; alpha[miss] = 1
for w_, v in zip(W, views):  # Donde dos dibujos se cruzan, basta con que uno diga que hay pelo.
    alpha = np.maximum(alpha, v[0][1] * np.clip((w_ - 0.08) / 0.2, 0, 1))
alpha[big[..., 1] > y_top - 0.014] = 1
# De la cara al nacimiento del pelo sigue la frente: la cáscara también la lleva pintada.
flat_x = big[..., 0]
brow_skin = cv2.remap(skin_img, PX(flat_x).astype(np.float32), PY(big[..., 1]).astype(np.float32), cv2.INTER_LANCZOS4, borderMode=cv2.BORDER_REPLICATE).astype(float)
if not STRANDS:
    side_skin = cv2.remap(fill(SRC, cv2.erode(1 - backdrop, np.ones((9, 9)))), side_px.astype(np.float32), side_py.astype(np.float32), cv2.INTER_LANCZOS4).astype(float)
    brow_skin[low_front] = side_skin[low_front]
    temple = np.where(low_front, 0, temple)
    brow_skin = brow_skin * (1 - temple[..., None]) + side_skin * temple[..., None]
bare = (big[..., 1] > roof(big[..., 0]) - 0.013) & (big[..., 1] > EYE_Y + 0.02) & (np.cos(an) > 0) & (alpha < 1)
if not STRANDS:  # Las sienes, hasta la oreja: un solo dibujo (el de perfil), sin línea de corte.
    bare |= (np.cos(an) > 0.02) & (big[..., 1] > EYE_Y - 0.012) & (np.abs(big[..., 0]) > wide * 0.93) & (alpha < 1)
if MANE: bare[:] = False
if CFG.get("tidy"):  # En la sien se ve la piel de debajo, hasta el pelo: sin escalón a la altura de los ojos.
    bare &= np.abs(big[..., 0]) < OX.max() * 0.8
fringe = ~bare & (np.cos(an) > 0) & (big[..., 1] > roof(big[..., 0]) - 0.03) & (alpha < 0.3)
if not MANE: rgb[fringe & (np.abs(big[..., 0]) < OX.max())] = brow_skin[fringe & (np.abs(big[..., 0]) < OX.max())]  # El borde, del mismo color: sin ribete claro.
blend = np.clip(alpha, 0, 1)[..., None]
rgb = np.where(bare[..., None], rgb * blend + brow_skin * (1 - blend), rgb); alpha[bare] = 1
if CFG.get("tidy"):  # Motas de fondo en la coronilla.
    spot = ((rgb.min(-1) > 88) & (rgb.max(-1) - rgb.min(-1) < 34) & ~bare).astype(np.uint8)
    rgb = cv2.inpaint(np.clip(rgb, 0, 255).astype(np.uint8), cv2.dilate(spot, np.ones((7, 7))), 5, cv2.INPAINT_TELEA).astype(float)
if CFG.get("locks"):  # Las puntas del moño, pintadas en la nuca: ahora son de bulto.
    odd = ((rgb[..., 2] - rgb[..., 0] > 26) & (np.abs(an) > 1.9)).astype(np.uint8)
    rgb = cv2.inpaint(np.clip(rgb, 0, 255).astype(np.uint8), cv2.dilate(odd, np.ones((11, 11))), 6, cv2.INPAINT_TELEA).astype(float)
if CFG.get("crown"):  # Papel que asoma en la coronilla: ahí se repite, en espejo, el pelo de más abajo; y las motas sueltas se tapan.
    crown_skin = fringe & (big[..., 1] > top + 0.012)
    pale = crown_skin | (rgb.min(-1) > CFG["crown"]) & (rgb.max(-1) - rgb.min(-1) < 30) & (big[..., 1] > EYE_Y + 0.045)
    high = pale & (big[..., 1] > y_top - 0.04)
    deep = np.array([np.nonzero(high[:, q])[0].max(initial=0) for q in range(rw)])
    deep = cv2.blur(cv2.dilate(deep[None].astype(np.float32), np.ones((1, 61))), (41, 1))[0].astype(int) + 6
    g_, h_ = np.meshgrid(np.arange(rw), np.arange(rh))
    from_ = np.where(h_ < deep[None], np.clip(2 * deep[None] - h_, 0, rh - 1), h_)
    rgb = rgb[from_, g_]; pale = pale[from_, g_]
    rgb = cv2.inpaint(np.clip(rgb, 0, 255).astype(np.uint8), cv2.dilate(pale.astype(np.uint8), np.ones((9, 9))), 7, cv2.INPAINT_TELEA).astype(float)
atlas[ry:ry + rh, rx:rx + rw, :3] = np.clip(rgb, 0, 255); atlas[ry:ry + rh, rx:rx + rw, 3] = np.clip(alpha * 255, 0, 255)
rows = []
# Los agujeros sueltos y las motas del pelo, fuera.
a8 = (atlas[ry:ry + rh, rx:rx + rw, 3] > 115).astype(np.uint8)
for want in (1, 0):
    n, lb, st, _ = cv2.connectedComponentsWithStats((a8 == want).astype(np.uint8), connectivity=4)
    for q in range(1, n):
        if st[q, 4] < 900: atlas[ry:ry + rh, rx:rx + rw, 3][lb == q] = 0 if want else 255
for r in range(ROWS):
    rows.append([add(shell(ys[r], a, True), ((rx + 0.5 + (rw - 1) * n / COLS) / ATLAS, (ry + 0.5 + (rh - 1) * r / (ROWS - 1)) / TALL)) for n, a in enumerate(np.linspace(-np.pi, np.pi, COLS + 1))])
shell_from = rows[0][0]
cap = add(np.mean([verts[i] for i in rows[0]], 0) + [0, 0.002, 0], ((rx + rw / 2) / ATLAS, (ry + 2) / TALL))
al = atlas[ry:ry + rh, rx:rx + rw, 3]
for n in range(0 if CFG.get("no_shell") else COLS):  # Sin cáscara: el pelo lo pone tools/gen_sculpt.py (melena y barba).
    tri(cap, rows[0][n], rows[0][n + 1], mid)
    for r in range(ROWS - 1):
        cell = al[int(rh * r / (ROWS - 1)):int(rh * (r + 1) / (ROWS - 1)) + 1, int(rw * n / COLS):int(rw * (n + 1) / COLS) + 1]
        if cell.max() > 110: faces += [(rows[r][n], rows[r + 1][n + 1], rows[r][n + 1]), (rows[r][n], rows[r + 1][n], rows[r + 1][n + 1])]

# --- La coleta: un huso con el dibujo del perfil (salvo que el pelo vaya en mechones, tools/gen_hair.py).
if "tail" in CFG and not CFG.get("locks") and not CFG.get("tail_3d"):
    line = CFG["tail"]["line"]  # [x, y, medio ancho] en el dibujo, de la goma a la punta.
    prev = None
    side_hair = paste  # (la textura del perfil ya está pegada)
    for n, (px, py, r, *aside_) in enumerate(line):  # El cuarto número: cuánto se va hacia un lado (una trenza sobre el hombro).
        a, b_ = np.array(line[max(n - 1, 0)][:2], float), np.array(line[min(n + 1, len(line) - 1)][:2], float)
        way = (b_ - a) / np.linalg.norm(b_ - a); across = np.array([-way[1], way[0]])
        now = []
        for j in range(9):
            t = 2 * np.pi * j / 8
            q = np.array([px, py]) + across * r * np.cos(t)
            now.append(add([np.sin(t) * r * k * 0.8 + (aside_[0] if aside_ else 0), float(Y(q[1] - SY)), float(SZ(q[0]))], suv(*q)))
        if prev:
            c0 = (np.mean([verts[i] for i in prev], 0) + np.mean([verts[i] for i in now], 0)) / 2
            for j in range(8): quad(prev[j], prev[j + 1], now[j + 1], now[j], c0)
        prev = now
    end = np.array(line[-1][:2], float); end += (end - np.array(line[-2][:2], float)) * 0.35  # La punta, cerrada y redonda.
    tip = add([line[-1][3] if len(line[-1]) > 3 else 0, float(Y(end[1] - SY)), float(SZ(end[0]))], suv(*line[len(line) // 2][:2]))
    c0 = np.mean([verts[i] for i in prev], 0) * 2 - np.array(verts[tip])
    for j in range(8): tri(prev[j], prev[j + 1], tip, c0)

# --- El cuello: sigue a la cabeza por debajo de la mandíbula y de la nuca, con la silueta y la pintura de la lámina.
neck_from = len(verts)
if NECK:
    tf, ts = np.array(NECK["front"], float), np.array(NECK["side"], float)  # [y, izquierda, derecha] y [y, nuca, garganta], en el dibujo.
    y_low = float(Y(tf[-1, 0]))
    def at_neck(a, v):
        """a = 0 delante, π/2 su izquierda; v = 0 arriba (metido en la cabeza), 1 abajo (metido en la ropa)."""
        c, s_ = np.cos(a), np.sin(a)
        y_up = np.interp(np.degrees(np.abs(np.arctan2(s_, c))), *np.array(NECK["top"], float).T)
        y = y_up + (y_low - y_up) * v
        l_, r_ = [X(np.interp(PY(y), tf[:, 0], tf[:, n])) for n in (1, 2)]
        b_, f_ = [SZ(np.interp(PY(y) + SY, ts[:, 0], ts[:, n])) for n in (1, 2)]
        e = 2 / 2.15
        x = (l_ + r_) / 2 + (r_ - l_) / 2 * np.sign(s_) * np.abs(s_) ** e
        z = (f_ + b_) / 2 + (f_ - b_) / 2 * np.sign(c) * np.abs(c) ** e
        # Los dos músculos que bajan de detrás de la oreja al centro de la clavícula, y el hoyo entre ellos.
        g = np.degrees(np.arctan2(s_, c))
        for m in (-1, 1):
            d = (g - m * np.interp(v, [0.15, 1.0], [82, 17]) + 180) % 360 - 180
            up_ = np.exp(-(d / 13) ** 2) * np.interp(v, [0.0, 0.25, 0.8, 1.0], [0, 1, 1, 0.8]) * NECK.get("cords", 0.0028)
            x, z = x + s_ * up_, z + c * up_
        z = z - np.exp(-(g / 11) ** 2) * np.interp(v, [0.6, 1.0], [0, 0.005])
        return np.stack(np.broadcast_arrays(x, y, z), -1)
    NR, NC, nw, nh = 13, 40, ATLAS, 256
    a_, v_ = np.meshgrid(np.linspace(-np.pi, np.pi, nw), np.linspace(0, 1, nh))
    B = at_neck(a_, v_)
    n_ = NECK["see"]  # Dónde se ve cuello limpio en cada dibujo: [y0, y1, x0, x1]. Fuera de ahí, piel lisa con su poro y el mismo tono.
    def see(px, py, box):
        y0_, y1_, x0_, x1_ = box; m_ = NECK.get("soft", 9)
        ok = np.clip(np.minimum.reduce([px - x0_, x1_ - px, py - y0_, y1_ - py]) / m_, 0, 1); ok = ok * ok * (3 - 2 * ok)
        return cv2.remap(SRC, px.astype(np.float32), py.astype(np.float32), cv2.INTER_LANCZOS4, borderMode=cv2.BORDER_REPLICATE).astype(float), ok
    y_, z_ = B[..., 1], B[..., 2]
    side_y = PY(y_) + SY
    if NECK.get("fold"): side_y = np.where(side_y > n_["side"][1] - 8, 2 * (n_["side"][1] - 8) - side_y, side_y)  # Lo que tapa el cuello de la ropa, en espejo.
    looks = {"front": (PX(B[..., 0]), PY(y_), np.clip(np.cos(a_), 0, 1) ** 2), "side": (PZ(z_), side_y, np.abs(np.sin(a_)) ** 2 * np.where(a_ < 0, 0.0 if NECK.get("left_only") else 1.0, 1.0)),
             "back": (back_x0 - B[..., 0] / k, PY(y_) + back_dy, np.clip(-np.cos(a_), 0, 1) ** 2)}
    fy0, fy1, fx0, fx1 = NECK["tone"] if "tone" in NECK else n_["front"]
    tone_ = np.median(SRC[int(fy0):int(fy1), int(fx0):int(fx1)].reshape(-1, 3).astype(float), axis=0) * NECK.get("light", 1.0)
    rng_ = np.random.default_rng(5); noise_ = rng_.normal(0, 1, (nh, nw)).astype(np.float32)
    pore = 0.05 * cv2.GaussianBlur(noise_, (0, 0), 1.1) * 3 + 0.03 * cv2.GaussianBlur(noise_, (0, 0), 9) * 25
    pore = np.minimum(1, np.maximum(-1, pore)) * 0.55
    paint, total_ = np.zeros((nh, nw, 3)), np.zeros((nh, nw))
    for name_, (px_, py_2, w_) in looks.items():
        if name_ not in n_: continue
        img_, ok_ = see(px_, py_2, n_[name_]); w_ = w_ * ok_
        if name_ != "front" and w_.max() > 0.3:  # A la misma luz que el de frente.
            img_ = img_ * np.clip(tone_ / np.maximum(np.median(img_[w_ > 0.3], axis=0), 1), 0.85, 1.2)
        paint += img_ * w_[..., None]; total_ += w_
    cover_ = np.clip(total_ * 1.6, 0, 1)[..., None]
    paint = paint / np.maximum(total_, 1e-6)[..., None] * cover_ + tone_ * (1 + pore[..., None]) * (1 - cover_)
    shade = 1 - 0.3 * np.exp(-(v_ / 0.4) ** 2) * np.clip(np.cos(a_) * 1.5, 0, 1) - 0.35 * np.clip((v_ - 0.75) / 0.25, 0, 1)
    atlas[ATLAS:, :, :3] = np.clip(paint * shade[..., None], 0, 255); atlas[ATLAS:, :, 3] = 255
    prev = None
    for r in range(NR):
        v = r / (NR - 1)
        now = [add(at_neck(np.array(a), v), ((0.5 + (nw - 1) * n / NC) / ATLAS, (ATLAS + 1 + (nh - 3) * v) / TALL)) for n, a in enumerate(np.linspace(-np.pi, np.pi, NC + 1))]
        if prev:
            c0 = np.mean([verts[i] for i in prev + now], 0)
            for n in range(NC): quad(prev[n], prev[n + 1], now[n + 1], now[n], c0)
        prev = now

V = np.array(verts)
N = np.zeros_like(V)
weld = cKDTree(V).query_ball_point(V, 1e-6)
def same_way(faces):
    """Todos los triángulos de cada trozo cosido miran al mismo lado (el de la mayoría): alguno del carrillo salía del revés."""
    one = [min(g) for g in weld]
    edges = {}
    for i, f in enumerate(faces):
        q = [one[v] for v in f]
        for a, b_ in ((q[0], q[1]), (q[1], q[2]), (q[2], q[0])): edges.setdefault((min(a, b_), max(a, b_)), []).append((i, a < b_))
    near = [[] for _ in faces]
    for l in edges.values():
        if len(l) == 2 and l[0][0] != l[1][0]:
            near[l[0][0]].append((l[1][0], l[0][1] == l[1][1])); near[l[1][0]].append((l[0][0], l[0][1] == l[1][1]))
    turn, changed, out = [None] * len(faces), 0, list(faces)
    size = [np.linalg.norm(np.cross(V[b_] - V[a], V[c] - V[a])) for a, b_, c in faces]
    for i in range(len(faces)):
        if turn[i] is not None: continue
        turn[i] = False; group = [i]
        for j in group:
            for m, differ in near[j]:
                if turn[m] is None: turn[m] = turn[j] ^ differ; group.append(m)
        most = sum(size[j] for j in group if turn[j]) > sum(size[j] for j in group if not turn[j])
        for j in group:
            if turn[j] ^ most: a, b_, c = faces[j]; out[j] = (a, c, b_); changed += 1
    print("triángulos del revés, corregidos:", changed)
    return out
faces = same_way(faces)
for a, b_, c in faces:
    n = np.cross(V[b_] - V[a], V[c] - V[a])
    for i in (a, b_, c): N[i] += n
N = np.array([N[g].sum(0) for g in weld]); N /= np.maximum(np.linalg.norm(N, axis=1), 1e-12)[:, None]
for n in range(ROWS):  # La costura de la nuca.
    s = N[rows[n][0]] + N[rows[n][-1]]; N[rows[n][0]] = N[rows[n][-1]] = s / max(np.linalg.norm(s), 1e-9)
# La luz, sin cantos: hacia los lados y en el pelo, la de una cabeza redonda.
ball = V * [1, 1, 1] - [0, 0.1, 0.0]
ball = ball / np.array([0.078, 0.125, 0.1]) ** 2; ball /= np.linalg.norm(ball, axis=1)[:, None]
soft_w = np.where(np.arange(len(V)) < 468, 0.75 * np.clip(np.abs(V[:, 0]) / 0.066, 0, 1) ** 2, 0.7)
soft_w = np.where((ball * N).sum(1) < -0.1, 0, soft_w)[:, None]; soft_w[neck_from:] = 0
N = N * (1 - soft_w) + ball * soft_w; N /= np.maximum(np.linalg.norm(N, axis=1), 1e-9)[:, None]
os.makedirs(f"{ROOT}/game/assets/faces", exist_ok=True)
bleed = atlas.copy()
for x0, y0, x1, y1, fx, fy in CFG.get("mend", []):  # Retazos: ese trozo de la pintura se tapa con otro (del fondo del dibujo, o pelo donde hay piel).
    m = np.zeros(bleed.shape[:2], np.float32); m[y0 + 4:y1 - 4, x0 + 4:x1 - 4] = 1; m = cv2.GaussianBlur(m, (0, 0), 4)[..., None]
    lay = bleed.astype(np.float32).copy(); lay[y0 - 12:y1 + 12, x0 - 12:x1 + 12] = bleed[fy - 12:fy + y1 - y0 + 12, fx - 12:fx + x1 - x0 + 12]
    bleed = (bleed * (1 - m) + lay * m).astype(np.uint8)
cv2.imwrite(f"{ROOT}/game/assets/faces/{WHO}.png", bleed)
flat = lambda a, d=5: [round(float(v), d) for v in np.asarray(a).ravel()]
bend = {}
if NECK:  # Cuánto sigue cada punto a la cabeza, al cuello y al pecho: la misma cuenta para la nuca y para el cuello, y así nunca se separan.
    (y_a, z_a), (y_b, z_b) = NECK["plane"]  # De debajo de la barbilla a la nuca: por encima, todo es cabeza.
    d = y_a + (y_b - y_a) * (V[:, 2] - z_a) / (z_b - z_a) - V[:, 1]
    d[:468] = 0; long_ = NECK.get("long", 0.085)
    step_ = lambda a, b_, x: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b_ - a), 0, 1))
    one, two = step_(0, long_ * 0.62, d), step_(long_ * 0.45, long_, d)
    at_ = np.nonzero(d > 1e-4)[0]
    bend = {"bend": {"at": [int(i) for i in at_], "w": flat(np.stack([1 - one[at_], one[at_] * (1 - two[at_]), one[at_] * two[at_]], 1), 3)}, "head_points": neck_from}
if CFG.get("tail_3d"): bend["tail"] = [[(l[3] if len(l) > 3 else 0), round(float(Y(l[1] - SY)), 5), round(float(SZ(l[0])), 5), round(float(l[2] * k), 5)] for l in CFG["tail"]["line"]]  # Por dónde va la coleta de mechones (tools/gen_hair.py).
if CFG.get("locks"): bend["shell"] = [shell_from, ROWS, COLS + 1]  # Por dónde van los mechones (tools/gen_hair.py).
json.dump({**bend, "eye": round(float(EYE_Y), 5), "mouth": round(float(mouth_y), 5), "nose": round(float(P[:468, 2].max()), 5), "points": flat(V), "normals": flat(N, 3), "uvs": flat(uvs), "triangles": [int(i) for t in faces for i in t],
           "shapes": {n: {"at": [int(i) for i in s], "move": flat(list(s.values()))} for n, s in shapes.items()}},
          open(f"{ROOT}/game/assets/faces/{WHO}.json", "w"), separators=(",", ":"))
print(len(V), "puntos", len(faces), "triángulos")
if len(sys.argv) > 2:
    show = SRC.copy(); show[hair == 1] = show[hair == 1] // 2 + np.array([0, 0, 127], np.uint8); show[hole == 1] = (0, 255, 0)
    cv2.imwrite(sys.argv[2] + "_mask.png", show); cv2.imwrite(sys.argv[2] + "_atlas.png", atlas)
