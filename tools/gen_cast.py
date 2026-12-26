#!/usr/bin/env python3
"""La gente sin lámina propia (soldados, aldeanos…), con la misma calidad que los principales: se hace con lo que ya hay.

La cara es una persona nueva: dos caras del elenco mezcladas en 3D (forma y piel), con otro pelo. El cuerpo es una receta de
tools/sculpt con piezas quitadas y telas teñidas. Encima, un casco, un gorro o una capucha hechos aquí a la medida de esa cabeza.

Uso: python3 tools/gen_cast.py soldier archer      (necesita numpy, scipy y opencv-python; antes, los del elenco)
Lee  tools/cast/<quien>.json; deja game/assets/faces/<quien>.* y game/assets/sculpts/<quien>.*, a mitad de tamaño que los principales.
"""
import json, os, sys
import cv2
import numpy as np
from scipy.interpolate import RBFInterpolator
from scipy.spatial import Delaunay
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gen_sculpt as gs

ROOT, smooth = gs.ROOT, gs.smooth
LIPS = [61, 291, 0, 17, 13, 14, 78, 308]


def dyed(img, d):
    """Tiñe: conserva lo claro y lo oscuro del dibujo y le cambia el color. d: {to: [b,g,r], mix, keep_skin, contrast}."""
    img = img.astype(np.float32)
    grey = img @ np.array([0.114, 0.587, 0.299], np.float32)
    mean = max(float(np.median(grey)), 8.0)
    out = np.array(d["to"], np.float32) * (np.clip(grey / mean, 0.05, 3.0) ** d.get("contrast", 1.0))[..., None]
    k = np.full(grey.shape, d.get("mix", 0.85), np.float32)
    if d.get("keep_skin"):  # Los antebrazos al aire siguen siendo piel.
        b = cv2.GaussianBlur(img, (0, 0), 3); warm = b[..., 2] - b[..., 0]
        k = k * (1 - smooth(34, 50, warm) * smooth(95, 120, b[..., 2]))
    return img * (1 - k[..., None]) + out * k[..., None]


# Cicatrices que son de alguien del elenco, en su pintura de 1024: no se heredan. Contorno de la zona (la mejilla).
MARKS = {"ilse": [[340, 362], [352, 336], [430, 312], [442, 322], [438, 362], [388, 420], [368, 418]]}


def healed(who, img, U):
    """La pintura de esa cara, sin sus cicatrices: en su sitio va la piel de la otra mejilla, en espejo y con el tono de la suya."""
    if who not in MARKS: return img
    size = img.shape[1]; axis = 2 * U[[1, 4, 168, 6], 0].mean() * size
    zone = np.zeros(img.shape[:2], np.uint8); cv2.fillConvexPoly(zone, cv2.convexHull((np.array(MARKS[who]) * size / 1024).astype(np.int32)), 255)
    skin = img[..., :3].astype(np.float32)
    flip = cv2.warpAffine(skin, np.float32([[-1, 0, axis], [0, 1, 0]]), (size, img.shape[0]))
    k = cv2.GaussianBlur(zone.astype(np.float32) / 255, (0, 0), size * 0.005)
    rim = (cv2.dilate(zone, np.ones((9, 9), np.uint8)) > 0) & (zone == 0)  # El tono de alrededor manda: la diferencia del borde se reparte por dentro.
    shift = cv2.inpaint(np.clip(cv2.GaussianBlur(skin - flip, (0, 0), 5) + 128, 0, 255).astype(np.uint8), np.where(rim, 0, zone).astype(np.uint8), 5, cv2.INPAINT_NS).astype(np.float32) - 128
    out = img.copy()
    out[..., :3] = np.clip(skin * (1 - k[..., None]) + (flip + cv2.GaussianBlur(shift, (0, 0), 6)) * k[..., None], 0, 255).astype(np.uint8)
    return out


# --- La cara -------------------------------------------------------------------------------------------------------------
def face(who, c):
    load = lambda w: (json.load(open(f"{ROOT}/game/assets/faces/{w}.json")), cv2.imread(f"{ROOT}/game/assets/faces/{w}.png", -1))
    (a, pa), (b, pb) = load(c["base"]), load(c["with"])
    V, B = np.array(a["points"]).reshape(-1, 3), np.array(b["points"]).reshape(-1, 3)
    U, UB = np.array(a["uvs"]).reshape(-1, 2), np.array(b["uvs"]).reshape(-1, 2)
    N = np.array(a["normals"]).reshape(-1, 3)
    pa, pb = healed(c['base'], pa, U), healed(c['with'], pb, UB)
    size, both, theirs = pa.shape[1], np.array(pa.shape[1::-1], float), np.array(pb.shape[1::-1], float)
    marks = np.arange(468)
    move = (B[marks] - V[marks]) * c.get("shape", 0.5)
    mid = V[marks].mean(0)
    for name, (at, how) in {"wide": (None, [1, 0, 0]), "long": (None, [0, 1, 0])}.items():
        move += (V[marks] - mid) * np.array(how) * (c.get(name, 1.0) - 1)
    nose = np.exp(-((V[marks] - V[4]) ** 2 / np.array([0.018, 0.03, 0.03]) ** 2).sum(1))[:, None]
    move += (V[marks] - V[4] - [0, 0, -0.03]) * nose * (np.array(c.get("nose", [1, 1, 1])) - 1)
    for corners in ((33, 133, 159, 145), (263, 362, 386, 374)):  # Ojos más grandes: los más jóvenes.
        m = V[list(corners)].mean(0); near = np.exp(-(((V[marks] - m) / [0.024, 0.017, 0.05]) ** 2).sum(1))[:, None]
        move += (V[marks] - m) * [1, 1, 0] * near * (c.get("eyes", 1.0) - 1)
    jaw = smooth(V[13, 1], V[152, 1], V[marks, 1])[:, None]
    move += V[marks] * [1, 0, 0] * jaw * (c.get("jaw", 1.0) - 1)
    # El resto de la cabeza acompaña a la cara y vuelve poco a poco a su sitio hacia la nuca.
    rim = np.unique(np.concatenate([Delaunay(V[marks, :2]).convex_hull.ravel(), marks[::9]]))
    far = V[468:][np.linspace(0, len(V) - 469, 60).astype(int)]; far = far[far[:, 2] < -0.02]
    follow = RBFInterpolator(np.vstack([V[rim], far]), np.vstack([move[rim], far * 0]), smoothing=1e-7, kernel="thin_plate_spline", degree=1)
    M = np.zeros_like(V); M[marks] = move
    rest = follow(V[468:]); reach = smooth(-0.06, 0.02, V[468:, 2])
    M[468:] = np.clip(rest, -0.02, 0.02) * reach[:, None]
    V = V + M
    # La piel: la otra cara, llevada punto por punto a esta, dentro del óvalo.
    k = c.get("paint", 0.5)
    front = [i for i in marks if U[i, 0] < 0.47 and UB[i, 0] < 0.47]
    to, frm = (U[front] * both).astype(np.float32), (UB[front] * theirs).astype(np.float32)
    tri = Delaunay(to)
    X, Y = np.meshgrid(np.arange(pa.shape[1], dtype=np.float32), np.arange(pa.shape[0], dtype=np.float32))
    box = np.s_[int(to[:, 1].min()):int(to[:, 1].max()) + 1, int(to[:, 0].min()):int(to[:, 0].max()) + 1]
    q = np.stack([X[box].ravel(), Y[box].ravel()], 1); t = tri.find_simplex(q)
    T = tri.transform[t]; w = np.einsum("nij,nj->ni", T[:, :2], q - T[:, 2]); w = np.hstack([w, 1 - w.sum(1, keepdims=True)])
    src = (frm[tri.simplices[t]] * w[..., None]).sum(1).astype(np.float32); inside = t >= 0
    shape = X[box].shape; src[~inside] = -1
    other = cv2.remap(pb[..., :3], src[:, 0].reshape(shape), src[:, 1].reshape(shape), cv2.INTER_CUBIC).astype(np.float32)
    mine = pa[box][..., :3].astype(np.float32)
    inside = inside.reshape(shape).astype(np.uint8)
    hold = cv2.erode(np.pad(inside, 1), np.ones((3, 3), np.uint8), iterations=int(size * 0.02))[1:-1, 1:-1].astype(np.float32)
    hold = cv2.GaussianBlur(hold, (0, 0), size * 0.014)[..., None]
    skin = c.get("skin_at", [50, 280, 101, 330])  # Mejillas: ahí se iguala el tono de las dos pieles.
    px = lambda i: tuple((to[front.index(i)] - [box[1].start, box[0].start]).astype(int))
    tone = lambda im: np.mean([np.median(im[max(y - 12, 0):y + 12, max(x - 12, 0):x + 12].reshape(-1, 3), 0) for x, y in map(px, skin)], 0)
    other = other * np.clip((tone(mine) + 4) / (tone(other) + 4), 0.6, 1.7)
    out = pa.copy(); out[box][..., :3] = np.clip(mine * (1 - hold * k) + other * hold * k, 0, 255).astype(np.uint8)
    img = out[..., :3].astype(np.float32)
    if "hair" in c:  # El pelo: lo claro (canas) o lo oscuro que no es piel, a otro color.
        h = c["hair"]; soft = cv2.GaussianBlur(img, (0, 0), 1.2)
        grey, warm = soft.mean(-1), (soft[..., 2] - soft[..., 0]) / (soft.max(-1) + 8)
        if h.get("from") == "white": mask = 1 - smooth(h.get("cut", 0.24), h.get("cut", 0.24) + 0.12, warm)
        else: mask = 1 - smooth(h.get("cut", 78), h.get("cut", 78) + 30, grey)
        eyes = np.ones(mask.shape, np.float32)
        for ring in ([33, 133, 159, 145], [263, 362, 386, 374], LIPS):  # Ni los ojos ni la boca.
            e = U[ring] * both; m = e.mean(0); r = np.ptp(e, axis=0) * [0.62, 1.0] + size * 0.004
            eyes *= smooth(0.8, 1.25, np.hypot((X - m[0]) / r[0], (Y - m[1]) / r[1])).astype(np.float32)
        if h.get("skin_safe"):  # Las sombras de la piel no son pelo: dentro del óvalo solo se tiñen las cejas.
            oval = np.zeros(mask.shape, np.uint8); cv2.fillConvexPoly(oval, cv2.convexHull((U[front] * both).astype(np.int32)), 255)
            oval = cv2.GaussianBlur(cv2.erode(oval, np.ones((3, 3), np.uint8), iterations=int(size * 0.012)).astype(np.float32) / 255, (0, 0), size * 0.01)
            brows = np.zeros(mask.shape, np.uint8)
            for ring in ([70, 63, 105, 66, 107, 55, 65, 52, 53, 46], [300, 293, 334, 296, 336, 285, 295, 282, 283, 276]): cv2.fillConvexPoly(brows, cv2.convexHull((U[ring] * both).astype(np.int32)), 255)
            dark = 1 - smooth(h.get("brow", 74), h.get("brow", 74) + 26, grey)
            high = 1 - smooth(both[1] * U[1, 1], both[1] * U[13, 1], Y)  # Ni la sombra del mentón ni el cuello.
            mask = np.maximum(mask * (1 - oval) * high, dark * cv2.GaussianBlur(brows.astype(np.float32) / 255, (0, 0), size * 0.004))
        mask = cv2.GaussianBlur((mask * eyes).astype(np.float32), (0, 0), 1.0) * h.get("mix", 0.9)
        tint = np.array(h["to"], np.float32) * (np.clip(grey_of(img) / h.get("mean", 150 if h.get("from") == "white" else 52), 0.1, 2.4) ** h.get("contrast", 1.0))[..., None]
        img = img * (1 - mask[..., None]) + tint * mask[..., None]
    img = img * np.array(c.get("tone", [1, 1, 1]), np.float32)
    out[..., :3] = np.clip(img, 0, 255).astype(np.uint8)
    if c.get("mirror"):  # La misma cara al otro lado del espejo: las cicatrices y las asimetrías cambian de sitio.
        V, N = V * [-1, 1, 1], N * [-1, 1, 1]
        tris = np.array(a["triangles"]).reshape(-1, 3)[:, [0, 2, 1]]; a["triangles"] = tris.ravel().tolist()
        for s in a["shapes"].values(): s["move"] = (np.array(s["move"]).reshape(-1, 3) * [-1, 1, 1]).round(5).ravel().tolist()
    a["points"], a["normals"] = V.round(5).ravel().tolist(), N.round(3).ravel().tolist()
    a.pop("tail", None)
    a["nose"] = round(float(V[:468, 2].max()), 5)
    json.dump(a, open(f"{ROOT}/game/assets/faces/{who}.json", "w"), separators=(",", ":"))
    cv2.imwrite(f"{ROOT}/game/assets/faces/{who}.png", cv2.resize(out, None, fx=0.75, fy=0.75, interpolation=cv2.INTER_AREA), [cv2.IMWRITE_PNG_COMPRESSION, 9])


def grey_of(img): return img @ np.array([0.114, 0.587, 0.299], np.float32)


# --- Lo que va en la cabeza ----------------------------------------------------------------------------------------------
SWATCH = {"iron": ("aren", 70, 1480, 190, 1590), "plate": ("varga", 200, 780, 560, 860), "wool": ("ilse", 640, 20, 1180, 280), "linen": ("aren", 1480, 620, 1600, 1000),
          "leather": ("bram", 860, 560, 1200, 800), "fur": ("ilse", 100, 1070, 600, 1160)}


def cloth(kind, w, h, d):
    """Un paño de w×h píxeles de una tela del elenco, repetida en espejo y teñida."""
    who, x0, y0, x1, y1 = SWATCH[kind]
    im = cv2.imread(f"{ROOT}/game/assets/sculpts/{who}.png", -1)[y0:y1, x0:x1, :3].astype(np.float32)
    flat = cv2.GaussianBlur(im, (0, 0), 40); im = im * (flat.mean((0, 1)) / (flat + 1))  # Sin la luz general, para que no se vea la repetición.
    if kind in ("iron", "plate"):  # El hierro, a retazos al azar: sin una marca que se repita.
        rng = np.random.default_rng(5); n = 48; pad = np.zeros((h + 2 * n, w + 2 * n, 3), np.float32); many = np.full((h + 2 * n, w + 2 * n, 1), 1e-4, np.float32)
        win = np.hanning(n + 2)[1:-1]; win = (win[:, None] * win[None]).astype(np.float32)[..., None]
        for y in range(0, h + n, n // 3):
            for x in range(0, w + n, n // 3):
                a, b = rng.integers(0, im.shape[0] - n), rng.integers(0, im.shape[1] - n)
                pad[y:y + n, x:x + n] += im[a:a + n, b:b + n][::rng.choice([1, -1])] * win; many[y:y + n, x:x + n] += win
        full = (pad / many)[n:n + h, n:n + w]; full = full.mean((0, 1)) + (full - full.mean((0, 1))) * 1.35
        return dyed(np.clip(full, 0, 255), {"to": d["to"], "mix": d.get("mix", 0.9), "contrast": d.get("contrast", 1.0)}) if "to" in d else full
    im = np.vstack([np.hstack([im, im[:, ::-1]]), np.hstack([im, im[:, ::-1]])[::-1]])
    im = np.tile(im, (h // im.shape[0] + 1, w // im.shape[1] + 1, 1))[:h, :w]
    return dyed(im, {"to": d["to"], "mix": d.get("mix", 0.9), "contrast": d.get("contrast", 1.0)}) if "to" in d else im


class Cast(gs.Builder):
    """El constructor de siempre, que además tiñe cada pieza y sabe hacer gorros."""
    tint = None
    no_red = None
    folk = False

    def put(self, img, alpha, kind, wrap=True, strength=1.6):
        if self.tint and img.shape[0] > 24: img = dyed(img, self.tint)
        elif self.no_red is not None:  # El rojo de la capitana solo lo lleva quien debe.
            b = cv2.GaussianBlur(img.astype(np.float32), (0, 0), 1.2); red = smooth(24, 50, b[..., 2] - b[..., 1]) * smooth(1.35, 1.8, b[..., 2] / (b[..., 1] + 4)) * (1 - smooth(105, 125, b[..., 1]))
            grey = grey_of(img)[..., None]; red = cv2.dilate(red.astype(np.float32), np.ones((3, 3)))[..., None]
            img = img * (1 - red) + np.array(self.no_red, np.float32) * np.clip(grey / 80, 0.1, 2.2) * red
        return super().put(img, alpha, kind, wrap, strength)

    def on_head(self, who):
        f = json.load(open(f"{ROOT}/game/assets/faces/{who}.json")); q = np.array(f["points"]).reshape(-1, 3)[:f.get("head_points")]
        h = self.c["head"]; unit = h["tall"] / (q[:, 1].max() - q[q[:, 2] > 0.05][:, 1].min())
        return q, unit, self.joint["Head"] + [0, -h["drop"], h.get("front", 0.0)]

    def shell(self, name, rings, d, open_at=None, weigh=None, thick=0.004, cols=32):
        """Anillos [y, medio ancho, z atrás, z delante] de abajo arriba, en medidas de la cara. `open_at(y)`: media abertura delante, en grados."""
        q, unit, at = self.head_at
        R = np.array(rings, float); rows = len(R)
        out, inn = [], []
        g = np.linspace(0, 1, cols + 1)
        for y, half, back, front in R:
            gap = np.radians(open_at(y)) if open_at else 0.0
            a = gap + g * (2 * np.pi - 2 * gap); mid, deep = (back + front) / 2, (front - back) / 2
            fold = 1 + d.get("fold", 0.0) * np.sin(a * d.get("folds", 9) + y * 60) * np.sin(a / 2) ** 2
            out.append(np.stack([np.sin(a) * half * fold, np.full(cols + 1, y), mid + np.cos(a) * deep * fold], 1))
        out = np.array(out); n = np.cross(np.gradient(out, axis=1), np.gradient(out, axis=0))
        n /= np.linalg.norm(n, axis=-1, keepdims=True) + 1e-12
        if (n * (out - [0, 0.1, 0])).sum() < 0: n = -n
        if not open_at: s = n[:, 0] + n[:, -1]; n[:, 0] = n[:, -1] = s / (np.linalg.norm(s, axis=-1, keepdims=True) + 1e-12)
        long = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(out, axis=0), axis=-1).max(1))]); wide = np.linalg.norm(np.diff(out, axis=1), axis=-1).sum(1).max()
        dense = d.get("dense", 900); w, h = int(min(wide * dense, 900)) // 4 * 4, max(int(long[-1] * dense) // 4 * 4, 12)
        img = cloth(d["of"], w, h, d); v = np.linspace(long[-1], 0, h)[:, None]
        shade = 1 - 0.35 * np.exp(-(v / 0.012) ** 2) if d.get("grime", True) else 1.0
        for band in d.get("bands", []):  # Una cinta o un aro: [altura desde abajo (m), medio alto, color].
            k = (np.abs(v - band[0]) < band[1]).astype(np.float32)[..., None]; img = img * (1 - k) + dyed(img, {"to": band[2], "mix": 1.0}) * k
            shade = shade * (1 - 0.45 * np.exp(-((np.abs(v - band[0]) - band[1]) / 0.0025) ** 2))
        for r in d.get("rivets", []):  # [altura, cuántos]
            for i in range(r[1]):
                cx, cy = int((i + 0.5) / r[1] * w), int(np.interp(r[0], [0, long[-1]], [h - 1, 0]))
                cv2.circle(img, (cx, cy + 2), 4, tuple(float(x) for x in img[min(cy, h - 1), cx] * 0.45), -1, cv2.LINE_AA); cv2.circle(img, (cx, cy), 3, tuple(float(x) for x in np.minimum(img[min(cy, h - 1), cx] * 1.7 + 12, 235)), -1, cv2.LINE_AA)
        tint, self.tint = self.tint, None
        x, y, w, h = self.put((img * np.asarray(shade)[..., None] if np.ndim(shade) else img).astype(np.float32), np.ones((h, w), np.float32), d.get("stuff", "cloth"), wrap=not open_at, strength=d.get("relief", 1.2))
        ink = np.tile(np.array(d.get("inside", (np.array(d["to"]) * 0.42).tolist() if "to" in d and d["of"] not in ("iron", "plate") else [24, 25, 28]), np.float32), (24, 24, 1)); ix, iy, _, _ = self.put(ink, np.ones((24, 24), np.float32), "metal", wrap=False, strength=0.0)
        self.tint = tint
        U = np.stack([x + np.tile(g, (rows, 1)) * w, y + h - 1 - (long / long[-1])[:, None] * (h - 1) * np.ones((1, cols + 1))], -1) / gs.SIZE
        P = (at + out * unit).reshape(-1, 3); N = n.reshape(-1, 3); inner = (at + (out - n * thick) * unit).reshape(-1, 3)
        weigh = weigh or (lambda p, y: {"Head": 1.0})
        W = [weigh(p, yy) for p, yy in zip(P, out[..., 1].ravel())]
        quads = [(r * (cols + 1) + i, r * (cols + 1) + i + 1) for r in range(rows - 1) for i in range(cols)]
        tris = [t for a, b in quads for t in ([a, b, b + cols + 1], [a, b + cols + 1, a + cols + 1])]
        self.add(P, N, U.reshape(-1, 2), W, self.face_out(P, N, tris))
        dark = np.tile([(ix + 12) / gs.SIZE, (iy + 12) / gs.SIZE], (len(P), 1))
        self.add(inner, -N, dark, W, self.face_out(inner, -N, tris))
        edges = [[r * (cols + 1) + e for r in range(rows)] for e in (0, cols)] if open_at else []
        for line in edges + [list(range(cols + 1))]:  # El canto, para que se note el grueso.
            E = np.vstack([P[line], inner[line]]); m = len(line); way = E[:m] - P.reshape(rows, cols + 1, 3)[:, cols // 2].mean(0)
            face_n = np.tile([0, -1.0, 0], (m, 1)) if line == list(range(cols + 1)) else np.tile([0, 0, 1.0], (m, 1))
            self.add(E, np.vstack([face_n, face_n]), np.vstack([U.reshape(-1, 2)[line]] * 2), [W[i] for i in line] * 2, self.face_out(E, np.vstack([face_n] * 2), [t for i in range(m - 1) for t in ([i, i + 1, i + m + 1], [i, i + m + 1, i + m])]))
        self.log[name] = len(tris) * 2

    def hat(self, d, who):
        self.head_at = q, unit, at = self.on_head(who)
        up = q[q[:, 1] > d.get("low", 0.15)]
        half, back, front, top = np.abs(up[:, 0]).max() + 0.006, up[:, 2].min() - 0.006, up[:, 2].max() + 0.004, q[:, 1].max() + 0.004
        mid, low = (back + front) / 2, d.get("low", 0.15)
        def dome(y0, y1, n, grow=1.0, sharp=2.0):  # Media bola (sharp 2) o cono (sharp 1).
            out = []
            for v in np.linspace(0, 1, n):
                s = max((1 - v ** sharp), 0) ** (1 / max(sharp, 1.0)) * grow
                out.append([y0 + (y1 - y0) * v, half * max(s, 0.02), mid + (back - mid) * max(s, 0.02), mid + (front - mid) * max(s, 0.02)])
            return out
        ring = lambda y, g: [y, half + g, back - g, front + g]
        kind = d["kind"]
        if kind == "kettle":  # Capacete de ala ancha.
            brim = [ring(low - 0.014, 0.062), ring(low - 0.011, 0.066), ring(low - 0.004, 0.05), ring(low + 0.006, 0.02), ring(low + 0.013, 0.006)]
            self.shell("ala", brim, d, thick=0.003); self.shell("copa", [ring(low - 0.002, 0.003)] + dome(low + 0.012, top + 0.03, 11, 1.04, 2.3), {**d, "bands": [[0.026, 0.007, d.get("band", [40, 50, 66])]], "rivets": [[0.026, 14]]})
        elif kind == "cone":  # Casco cónico con nasal.
            self.shell("copa", [ring(low - 0.004, 0.004), ring(low + 0.014, 0.004)] + dome(low + 0.02, top + 0.075, 12, 1.02, 1.45), {**d, "bands": [[0.009, 0.0085, d.get("band", [70, 72, 76])]], "rivets": [[0.009, 16]]})
            z = q[4][2]; self.bar([[0, low + 0.012, front + 0.006], [0, 0.118, max(q[168][2], q[6][2]) + 0.012], [0, 0.086, z + 0.012]], 0.0105, d)
        elif kind == "sallet":  # Capacete con cubrenuca y carrilleras.
            wrap = lambda y: 62.0 if y < low - 0.004 else 0.0
            self.shell("copa", [ring(low - 0.004, 0.004), ring(low + 0.012, 0.005)] + dome(low + 0.018, top + 0.012, 10, 1.03, 2.2), {**d, "bands": [[0.008, 0.007, d.get("band", [60, 62, 66])]], "rivets": [[0.008, 16]]})
            self.shell("nuca", [[0.02, half + 0.03, back - 0.036, front - 0.02], [0.05, half + 0.024, back - 0.02, front - 0.015], [0.1, half + 0.018, back - 0.006, front - 0.01], [low + 0.004, half + 0.004, back - 0.003, front]], d, open_at=lambda y: 72.0 - 12 * smooth(0.02, 0.1, y), cols=22)
        elif kind == "cap":  # Gorro de paño con vuelta.
            roll = [ring(low - 0.006, 0.002), ring(low - 0.004, 0.01), ring(low + 0.008, 0.0135), ring(low + 0.02, 0.012), ring(low + 0.026, 0.004)]
            self.shell("copa", dome(low + 0.012, top + d.get("tall", 0.022), 9, 1.02, 2.4), {**d, "fold": 0.02}); self.shell("vuelta", roll, {**d, **d.get("roll", {}), "fold": 0.012})
        elif kind == "scarf":  # Un pañuelo ceñido, con sus arrugas.
            self.shell("copa", [ring(low - 0.004, 0.003), ring(low + 0.004, 0.006), ring(low + 0.016, 0.006), ring(low + 0.021, 0.002)] + dome(low + 0.026, top + 0.006, 9, 1.01, 2.5), {**d, "fold": 0.022, "folds": 7}, thick=0.003)
        elif kind == "hood":
            neck = (lambda p, y: {"Head": 1.0}) if self.folk else lambda p, y: gs.Builder.mix(  # La de los aldeanos es de una pieza: partida, se le ven las rendijas.
                {"Head": 1.0}, {"Spine2": 0.75, "Neck": 0.25}, float(1 - smooth(-0.05, 0.05, y)))
            low_y = -0.075; g = d.get("loose", 0.016)
            rings = [[low_y, half + d.get("hem", 0.075), back - 0.03, front + 0.02], [-0.05, half + 0.05, back - 0.026, front + 0.015], [-0.02, half + 0.026, back - 0.024, front + 0.012], [0.02, half + g, back - 0.026, front + 0.012], [0.06, half + g, back - 0.028, front + 0.012],
                     [0.1, half + g, back - 0.028, front + 0.014], [0.14, half + g - 0.002, back - 0.026, front + 0.018], [0.17, half + 0.008, back - 0.024, front + 0.02], [0.195, half - 0.01, back - 0.018, front + 0.018],
                     [top - 0.006, half - 0.036, back + 0.004, front], [top + 0.012, half - 0.066, back + 0.04, front - 0.034], [top + 0.016, 0.004, mid - 0.006, mid + 0.006]]
            gap = lambda y: float(np.interp(y, [-0.05, -0.02, 0.02, 0.07, 0.13, 0.165, 0.19, 0.2], [2, 22, 44, 52, 50, 42, 20, 0]))
            self.shell("capucha", rings, {**d, "fold": d.get("fold", 0.03)}, open_at=gap, weigh=neck, cols=40)

    def roll(self, name, d):
        """Un rollo de manta, un estuche: un cilindro entre dos puntos (m, desde el hueso `on`), con su tela, sus correas y sus tapas."""
        a, b_ = (self.joint[d["on"]] + np.array(p, float) for p in d["line"]); way = b_ - a; long = np.linalg.norm(way); way /= long
        e1 = np.cross(way, [0, 0, 1.0]); e1 = e1 / np.linalg.norm(e1); e2 = np.cross(way, e1); r, n = d["radius"], 20
        w, h = int(2 * np.pi * r * 800) // 4 * 4, int(long * 800) // 4 * 4; img = cloth(d["of"], w, h, d); v = np.linspace(0, long, h)[:, None]
        straps = np.zeros((h, 1), np.float32)
        for at in d.get("straps", []): straps = np.maximum(straps, (np.abs(v - at * long) < 0.011).astype(np.float32))
        img = img * (1 - straps[..., None]) + np.array([34, 44, 58], np.float32) * (0.8 + 0.4 * np.random.default_rng(3).random((h, w, 1), dtype=np.float32)) * straps[..., None]
        x, y, w, h = self.put(img.astype(np.float32), np.ones((h, w), np.float32), d.get("stuff", "cloth"))
        P, N, U, T = [], [], [], []
        near = [at for c in d.get("straps", []) for at in (c - 0.03, c, c + 0.03)]; steps = sorted({0.0, 0.02, 0.06, 0.94, 0.98, 1.0, *near})
        for t in steps:
            grow = (0.9 if t in (0, 1) else 1.0) - (0.07 if t in d.get("straps", []) else 0.0)
            for j in range(n + 1):
                g = 2 * np.pi * j / n; m = e1 * np.cos(g) + e2 * np.sin(g) * d.get("flat", 1.0)
                P.append(a + way * long * t + m * r * grow); N.append(m / np.linalg.norm(m)); U.append([(x + j / n * (w - 1)) / gs.SIZE, (y + t * (h - 1)) / gs.SIZE])
        for i in range(len(steps) - 1):
            for j in range(n): k = i * (n + 1) + j; T += [[k, k + 1, k + n + 2], [k, k + n + 2, k + n + 1]]
        T = self.face_out(np.array(P), np.array(N), T)
        for i, out in ((0, -way), (len(steps) - 1, way)):
            b = len(P); ring = P[i * (n + 1):(i + 1) * (n + 1)]; c = a if i == 0 else b_
            P += ring + [c]; N += [out] * (n + 2); U += [[(x + w / 2 + np.cos(6.283 * j / n) * 18) / gs.SIZE, (y + h / 2 + np.sin(6.283 * j / n) * 18) / gs.SIZE] for j in range(n + 1)] + [[(x + w / 2) / gs.SIZE, (y + h / 2) / gs.SIZE]]
            T += self.face_out(np.array(P), np.array(N), [[b + j, b + j + 1, b + n + 1] for j in range(n)])
        self.add(P, N, U, [{d["on"]: 1.0}] * len(P), T); self.log[name] = len(T)

    def bar(self, line, half, d):
        """Una pletina (el nasal): sigue tres puntos de la cara."""
        q, unit, at = self.head_at
        img = cloth(d["of"], 32, 96, d); tint, self.tint = self.tint, None
        x, y, w, h = self.put(img.astype(np.float32), np.ones((96, 32), np.float32), "metal", wrap=False); self.tint = tint
        s = np.linspace(0, len(line) - 1, 9); L = np.stack([np.interp(s, range(len(line)), [p[i] for p in line]) for i in range(3)], 1)
        P, N, U = [], [], []
        for i, p in enumerate(L):
            wide = half * (1 - 0.25 * i / 8)
            for j, (a, lift) in enumerate([(-1, -0.004), (-0.8, 0.0), (0, 0.003), (0.8, 0.0), (1, -0.004)]):
                P.append(at + (p + [a * wide, 0, lift]) * unit); N.append(np.array([a * 0.5, 0, 1]) / np.hypot(a * 0.5, 1)); U.append([(x + (a / 2 + 0.5) * (w - 1)) / gs.SIZE, (y + i / 8 * (h - 1)) / gs.SIZE])
        T = [t for i in range(8) for j in range(4) for t in ([i * 5 + j, i * 5 + j + 1, i * 5 + j + 6], [i * 5 + j, i * 5 + j + 6, i * 5 + j + 5])]
        self.add(P, N, U, [{"Head": 1.0}] * len(P), self.face_out(np.array(P), np.array(N), T))


def toward(a, b):
    """Giro que lleva la dirección a hasta b."""
    a, b = a / np.linalg.norm(a), b / np.linalg.norm(b); v, k = np.cross(a, b), a @ b
    K = np.array([[0, -v[2], v[1]], [v[2], 0, -v[0]], [-v[1], v[0], 0]])
    return np.eye(3) + K + K @ K / (1 + k)


def bare(who, b, look):
    """La piel del cuerpo: qué puntos son cuello o manos, y por cuánto hay que multiplicarla (en luz) para que sea la de la cara.
    El dibujo no se toca: en el juego la ropa se tiñe y la piel lleva este color."""
    f = json.load(open(f"{ROOT}/game/assets/faces/{who}.json")); im = cv2.imread(f"{ROOT}/game/assets/faces/{who}.png", -1); U = np.array(f["uvs"]).reshape(-1, 2)
    light = lambda x: (np.asarray(x, float) / 255) ** 2.2
    spots = [(U[i] * im.shape[1::-1]).astype(int) for i in look.get("skin_at", [50, 280, 101, 330])]
    want = np.mean([np.median(im[y - 9:y + 9, x - 9:x + 9, :3].reshape(-1, 3), 0) for x, y in spots], 0)
    group = np.zeros(len(b.P), int); size = b.atlas.shape[0]; V, P = np.array(b.U), np.array(b.P); tones = []
    for k, (name, low, high) in enumerate((("neck", 0.5, 1.7), ("Left", 0.7, 1.35), ("Right", 0.7, 1.35)), 1):
        a, z = b.skin.get(name, (0, 0)); tones.append([1.0, 1.0, 1.0])
        if a == z: continue
        group[a:z] = k; at = np.arange(a, z); at = at[P[at, 2] >= np.median(P[at, 2])]  # Lo que se ve de frente.
        q = (V[at] * size).astype(int).clip(0, size - 1); now = np.median(b.atlas[q[:, 1], q[:, 0]][:, :3], 0)
        gain = light(want) / (light(now) + 1e-3); even = gain @ [0.07, 0.72, 0.21]  # Sobre todo, igual de clara u oscura; del color, solo una parte: las mejillas van coloradas.
        tones[-1] = np.clip(even * (gain / even) ** 0.25, low, high)[::-1].round(3).tolist()
    return group, tones


def still(who, b, c, group, tones):
    """Los aldeanos (Villager) no llevan esqueleto: el cuerpo se guarda ya posado, con las manos juntas delante, en cuatro trozos:
    cuerpo, brazo izquierdo, brazo derecho y lo de la cabeza (gorro), que gira con ella."""
    P, N, U, T = np.array(b.P), np.array(b.N), np.array(b.U), np.array(b.T)
    for i, m in b.relax.items(): P[i] += m[:3]
    J, moves, arms = b.joint, {}, {}
    for side, x in (("Left", 1), ("Right", -1)):
        a, e, h = J[side + "Arm"], J[side + "ForeArm"], J[side + "Hand"]
        want = np.array(c.get("hands", [0.088, 1.03, 0.27])) * [x, 1, 1] + ([0, 0.03, 0.012] if x > 0 else 0)
        l1, l2, way = np.linalg.norm(e - a), np.linalg.norm(h - e), want - a; far = min(np.linalg.norm(way), (l1 + l2) * 0.995); way /= np.linalg.norm(way)
        along = (l1 ** 2 - l2 ** 2 + far ** 2) / (2 * far); pole = np.array([x * 0.75, -0.6, -0.55]); pole -= way * (pole @ way); pole /= np.linalg.norm(pole)
        elbow = a + way * along + pole * np.sqrt(max(l1 ** 2 - along ** 2, 0)); hand = a + way * far
        R1, R2 = toward(e - a, elbow - a), toward(h - e, hand - elbow)
        arms[side] = np.round([a, elbow, hand], 4).tolist()  # Hombro, codo y muñeca: los dobla FolkArm.
        flat = toward(R2 @ (J[side + "Tip"] - h), np.array([-x * 0.8, -0.25, 0.35])) @ R2
        moves[side + "Arm"], moves[side + "ForeArm"], moves[side + "Hand"] = (R1, a, a), (R2, e, elbow), (flat, h, hand)
    Q, M = np.zeros_like(P), np.zeros_like(N)
    for i, w in enumerate(b.W):
        total = sum(w.values())
        for bone, v in w.items():
            R, at, to = moves.get(bone, (np.eye(3), np.zeros(3), np.zeros(3)))
            Q[i] += v / total * (R @ (P[i] - at) + to); M[i] += v / total * (R @ N[i])
    M /= np.linalg.norm(M, axis=1, keepdims=True) + 1e-9
    def kind(i):
        w = b.W[i]
        if w.get("Head", 0) > 0.6: return "hat"
        for side in ("Left", "Right"):
            if sum(v for k, v in w.items() if k in (side + "Arm", side + "ForeArm", side + "Hand")) > 0.55: return side
        return "body"
    kinds = [kind(i) for i in range(len(P))]; out = {}
    vote = [max(set(q := [kinds[i] for i in t]), key=q.count) for t in T]
    for name in ("body", "Left", "Right", "hat"):
        tris = T[[v == name for v in vote]]
        if not len(tris): continue
        used, back = np.unique(tris, return_inverse=True); r = lambda a, k: [int(v) for v in np.round(a[used].ravel() * k)]
        out[name] = {"points": r(Q, 10000), "normals": r(M, 1000), "uvs": r(U, 10000), "triangles": back.ravel().tolist(), "skin": [np.flatnonzero(group[used] == k).tolist() for k in (1, 2, 3)]}
    f = json.load(open(f"{ROOT}/game/assets/faces/{who}.json")); h = b.c["head"]
    out["head"] = {"at": (J["Head"] + [0, -h["drop"], h.get("front", 0.0)]).round(4).tolist(), "tall": h["tall"]}
    out["arms"], out["skin"] = arms, tones
    folder = f"{ROOT}/game/assets/folk"; os.makedirs(folder, exist_ok=True)
    json.dump(out, open(f"{folder}/{who}.json", "w"), separators=(",", ":"))
    img = np.dstack([np.clip(b.atlas, 0, 255), b.alpha * 255]).astype(np.uint8); n = ((b.bump[..., ::-1] * 0.5 + 0.5) * 255).astype(np.uint8)
    for end, im in (("", img), ("_n", n)): cv2.imwrite(f"{folder}/{who}{end}.png", cv2.resize(im, None, fx=0.5, fy=0.5, interpolation=cv2.INTER_AREA), [cv2.IMWRITE_PNG_COMPRESSION, 9])
    print(who, {k: len(v["triangles"]) // 3 for k, v in out.items() if "triangles" in v})


def body(who, c, look=None):
    base = json.load(open(f"{ROOT}/tools/sculpt/{c['base']}.json"))
    for group in ("parts", "straps", "buckles", "links", "rods", "tails"):
        for name in list(base.get(group, {})):
            if name in c.get("drop", []): del base[group][name]
    for group in ("straps", "buckles", "links"):
        for name, d in list(base.get(group, {}).items()):
            if d["on"] not in base["parts"]: del base[group][name]
    for name, twin in c.get("twins", {}).items():  # Una pieza de un solo lado, también al otro: {nueva: de cuál}.
        d = json.loads(json.dumps(base["parts"][twin])); x = 2 * base["front_x"]
        d["front"] = [[y, x - b, x - a] for y, a, b in d["front"]]; d["weights"] = d["weights"][:-1] + ("l" if d["weights"].endswith("r") else "r"); d["twin"] = [base["front_x"], 0]
        if "bottom" in d: d["bottom"] = sorted([(360 - a) % 360 if a not in (0, 360) else a, y] for a, y in d["bottom"])
        base["parts"][name] = d
    if c.get("drop"):  # Sin lo que las tapaba, las piezas de debajo van enteras.
        for d in base["parts"].values(): d.pop("cut", None)
    for name, more in c.get("change", {}).items():
        group = next(g for g in ("parts", "straps", "rods") if name in base.get(g, {})); base[group][name].update(more)
    lean = c.get("lean", 0.75)  # Salen varios a la vez: con menos cortes que un jefe.
    for d in base["parts"].values():
        d["cols"] = max(int(d["cols"] * lean + 0.5), 10)
        if isinstance(d["rows"], int): d["rows"] = max(int(d["rows"] * lean + 0.5), 4)
    base.pop("cape", None); base.pop("ring", None)
    base.update(c.get("set", {}))
    sheet = gs.Sheet(c["base"], base)
    dye = c.get("dye", {})
    class Mine(Cast):
        no_red = c.get("no_red"); folk = c.get("folk", False)
        def __init__(self, *a, **k): super().__init__(*a, **k); self.skin = {}
        def loft(self, part):
            at = len(self.P); self.tint = dye.get(part.name, dye.get("*")); super().loft(part); self.tint = None
            if part.name == "neck": self.skin["neck"] = (at, len(self.P))
        def hand(self, side, paint): at = len(self.P); super().hand(side, paint); self.skin[side] = (at, len(self.P))
        def strap(self, trunk, d, name): self.tint = dye.get(name, dye.get("straps")); super().strap(trunk, d, name); self.tint = None
        def boot(self, d, name, side): self.tint = dye.get("boots"); super().boot(d, name, side); self.tint = None
        def rod(self, d, name): self.tint = dye.get(name); super().rod(d, name); self.tint = None
    keep, gs.Builder = gs.Builder, Mine
    try:
        made = []
        for turn in range(2):
            b = gs.build(who, json.loads(json.dumps(base)), sheet, None if turn == 0 else keep.pack(made[0].sizes))
            for h in c.get("hats", []): b.hat(h, who)
            for name, d in c.get("rolls", {}).items(): b.roll(name, d)
            made.append(b)
    finally:
        gs.Builder = keep
    if c.get("folk"): return still(who, made[1], c, *bare(who, made[1], look or {}))
    made[1].save(who)
    for end in ("", "_n"):
        p = f"{ROOT}/game/assets/sculpts/{who}{end}.png"; im = cv2.imread(p, -1)
        cv2.imwrite(p, cv2.resize(im, None, fx=0.5, fy=0.5, interpolation=cv2.INTER_AREA), [cv2.IMWRITE_PNG_COMPRESSION, 9])


if __name__ == "__main__":
    for one in sys.argv[1:]:
        recipe = json.load(open(f"{ROOT}/tools/cast/{one}.json"))
        face(one, recipe["face"])
        body(one, recipe["body"], recipe["face"])
