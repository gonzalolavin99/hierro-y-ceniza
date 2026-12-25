#!/usr/bin/env python3
"""Esculpe el cuerpo de un personaje a partir de su lámina B (frente, perfil y espalda) y lo pinta con las tres vistas.

Cada pieza (chaleco, faldón, bufanda, brazos, piernas, botas…) es una pila de cortes horizontales: el ancho sale de la
silueta de frente y el fondo, de la de perfil. Cada punto se pinta con la vista que lo ve de cara; lo que en la lámina
queda tapado se rellena con la tela de al lado, en espejo. Se guarda en la postura del dibujo, con las articulaciones
marcadas: SculptedBody lo ata al esqueleto (huesos, animaciones y anclajes no cambian).

Uso: python3 tools/gen_sculpt.py kael      (necesita numpy y opencv-python)
Lee  tools/sculpt/<quien>.json y docs/estilo/referencias/<quien>_b.jpg
Deja game/assets/sculpts/<quien>.json, .png (color, con recortes) y _n.png (relieve)
"""
import json, os, sys
import cv2
import numpy as np

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SIZE = 2048
PAD = 6


def smooth(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


class Sheet:
    """La lámina: sus tres vistas, la silueta y el paso de píxeles a metros."""

    def __init__(self, who, c):
        self.im = cv2.imread(f"{ROOT}/docs/estilo/referencias/{who}_b.jpg").astype(np.float32)
        self.c, self.s, self.ground = c, c["metres_per_px"], c["ground"]
        blur = cv2.GaussianBlur(self.im, (0, 0), 0.8)
        back = np.array(c["paper"], np.float32)
        self.mask = (np.abs(blur - back).max(2) > c.get("ink", 26)).astype(np.uint8)
        # El borde del dibujo ya trae fondo: se sustituye por la tela de dentro.
        solid = cv2.erode(self.mask, np.ones((3, 3), np.uint8), iterations=1)
        flat = self.im.copy()
        known = solid.copy()
        for _ in range(45):
            grown = cv2.dilate(known, np.ones((3, 3), np.uint8))
            total = cv2.blur(flat * known[..., None], (3, 3))
            many = cv2.blur(known.astype(np.float32), (3, 3))
            fresh = (grown == 1) & (known == 0)
            flat[fresh] = (total / np.maximum(many, 1e-6)[..., None])[fresh]
            known = grown
        self.paint = flat

    def snap(self, y, x, way, reach=4):
        """El borde de la silueta más cercano a x (way: hacia dónde queda el fondo), o x si no hay."""
        row = self.mask[int(round(np.clip(y, 0, self.mask.shape[0] - 1)))]
        best = None
        for d in range(-reach, reach + 1):
            p = int(round(x)) + d
            if 1 <= p < len(row) - 1 and row[p] == 1 and row[p + way] == 0 and (best is None or abs(d) < abs(best - x)):
                best = p
        return x if best is None else best + way * 0.5

    def look(self, x, y):
        return cv2.remap(self.paint, np.float32(x), np.float32(y), cv2.INTER_CUBIC, borderMode=cv2.BORDER_REPLICATE)


def table(rows, y, col):
    a = np.array(rows, np.float64)
    return np.interp(y, a[:, 0], a[:, col])


def softly(v, k):
    if k <= 0:
        return v
    n = int(k * 3) * 2 + 1
    w = np.exp(-0.5 * (np.arange(n) - n // 2) ** 2 / k ** 2)
    return np.convolve(np.pad(v, n // 2, mode="edge"), w / w.sum(), "valid")


class Part:
    """Pieza de cortes horizontales. Ángulo 0 = delante, 90° = a la izquierda del personaje."""

    def __init__(self, sheet, name, d, c):
        self.sheet, self.name, self.d, self.c = sheet, name, d, c
        front, side = d["front"], d["side"]
        self.y0, self.y1 = d.get("span", [front[0][0], front[-1][0]])
        self.ys = np.arange(self.y0 - 1, max(self.y1, max(r[1] for r in d.get("bottom", [[0, self.y1]]))) + 2, 0.5)
        left = table(front, self.ys, 1); right = table(front, self.ys, 2)
        near = table(side, self.ys, 2); far = table(side, self.ys, 1)
        if d.get("snap", True):
            until = d.get("snap_to", 9999)
            left = np.array([sheet.snap(y, x, -1) if y < until else x for y, x in zip(self.ys, left)])
            right = np.array([sheet.snap(y, x, 1) if y < until else x for y, x in zip(self.ys, right)])
        if d.get("snap_side", True):
            far = np.array([sheet.snap(y, x, -1) for y, x in zip(self.ys, far)])
            near = np.array([sheet.snap(y, x, 1) for y, x in zip(self.ys, near)])
        k = d.get("soft", 2.5)
        self.L, self.R, self.F, self.N = [softly(v, k) for v in (left, right, far, near)]
        self.n = d.get("round", 2.3)
        self.top = d.get("top"); self.bottom = d.get("bottom")

    def height(self, a, t):
        deg = np.degrees(a) % 360
        def line(rows, flat):
            if not rows:
                return np.full_like(deg, flat, dtype=np.float64)
            r = np.array(rows, np.float64)
            return np.interp(deg, r[:, 0], r[:, 1])
        return line(self.top, self.y0) * (1 - t) + line(self.bottom, self.y1) * t

    def pixels(self, a, t):
        """Punto en píxeles del dibujo: x (frente), y, z (perfil)."""
        a, t = np.broadcast_arrays(np.asarray(a, np.float64), np.asarray(t, np.float64))
        y = self.height(a, t)
        at = y
        if self.d.get("by_t"):  # Una vuelta inclinada (la bufanda): el grosor depende de la vuelta, no de la altura.
            at = self.y0 + (self.y1 - self.y0) * t
        L, R, F, N = [np.interp(at, self.ys, v) for v in (self.L, self.R, self.F, self.N)]
        s, c = np.sin(a), np.cos(a)
        e = 2.0 / self.n
        px = (L + R) / 2 + (R - L) / 2 * np.sign(s) * np.abs(s) ** e
        pz = (F + N) / 2 + (N - F) / 2 * np.sign(c) * np.abs(c) ** e
        grow = 0.0
        for f in self.d.get("folds", []):  # Pliegues: [vueltas en alto, giro, grosor en píxeles]
            grow = grow + f[2] * (np.abs(np.sin(np.pi * (f[0] * t + f[1] * np.sin(a + f[3])))) - 0.5)
        for f in self.d.get("pleats", []):  # Tablas de la falda: [cuántas, grosor abajo]
            grow = grow + f[1] * t * np.sin(f[0] * a + 1.1)
        if np.ndim(grow):
            nx, nz = s * (N - F), c * (R - L)
            m = np.hypot(nx, nz) + 1e-6
            px, pz = px + grow * nx / m, pz + grow * nz / m
        return px, y, pz

    def metres(self, a, t):
        px, y, pz = self.pixels(a, t)
        S = self.sheet
        return np.stack([(px - S.c["front_x"]) * S.s, (S.ground - y) * S.s, (pz - S.c["side_z"]) * S.s], -1)

    def normal(self, a, t):
        e = 0.02
        u = self.metres(a + e, t) - self.metres(a - e, t)
        v = self.metres(a, np.clip(t + e, 0, 1)) - self.metres(a, np.clip(t - e, 0, 1))
        n = np.cross(v, u)
        n /= np.linalg.norm(n, axis=-1, keepdims=True) + 1e-9
        px, _, pz = self.pixels(a, t)
        return n


def pingpong(x, a, b):
    w = max(b - a, 1.0)
    m = np.mod(x - a, 2 * w)
    return a + np.where(m > w, 2 * w - m, m)


def bake(part, w, h):
    """El color de la pieza: cada punto, con la vista que lo ve de cara."""
    S, c = part.sheet, part.sheet.c
    a = (np.arange(w) + 0.5) / w * 2 * np.pi + np.pi
    t = (np.arange(h) + 0.5) / h
    A, T = np.meshgrid(a, t)
    px, y, pz = part.pixels(A, T)
    N = part.normal(A, T)
    at = part.y0 + (part.y1 - part.y0) * T if part.d.get("by_t") else y
    L, R = np.interp(at, part.ys, part.L), np.interp(at, part.ys, part.R)
    F, Q = np.interp(at, part.ys, part.F), np.interp(at, part.ys, part.N)
    inset = part.d.get("inset", 2.0)
    fx = np.clip(px, L + inset, R - inset)
    mirror = c["back_x"] + c["front_x"]
    bx = mirror - fx
    sz = np.clip(pz, F + inset, Q - inset)
    sharp = part.d.get("sharp", 5)
    wf = np.maximum(N[..., 2], 0) ** sharp
    wb = np.maximum(-N[..., 2], 0) ** sharp
    ws = np.abs(N[..., 0]) ** sharp
    for r in part.d.get("hidden", []):  # Tapado en el perfil: [y0, y1, z0, z1, usar_z0, usar_z1]
        inside = (y >= r[0]) & (y < r[1]) & (sz >= r[2]) & (sz < r[3])
        sz = np.where(inside, pingpong(sz, r[4], r[5]), sz)
    out_y = y
    if part.d.get("take"):  # Un trozo liso para toda la pieza: [vista, x0, x1, y0, y1]
        v = part.d["take"]
        img = S.look(pingpong(v[0] + (A - np.pi) / (2 * np.pi) * part.d.get("wrap", 160), v[0], v[1]), pingpong(y, v[2], v[3]))
        if part.d.get("colour"):  # Color liso, más oscuro hacia arriba (la sombra de la barbilla).
            return (np.array(part.d["colour"], np.float32) * (0.62 + 0.38 * smooth(0.25, 0.75, T))[..., None]).astype(np.float32), np.ones((h, w), np.float32)
        flat = np.tile(img.reshape(-1, 3).mean(0) * v[4], (h, w, 1)) if len(v) > 4 else img  # [.., .., .., .., luz]: color liso
        return flat.astype(np.float32), np.ones((h, w), np.float32)
    look_y = y
    if part.d.get("rim"):  # El borde de arriba, un poco más abajo en el dibujo: que no coja lo de detrás.
        look_y = y + part.d["rim"] * (1 - smooth(0.0, 0.3, T))
    front, back, side = S.look(fx, look_y), S.look(bx, look_y), S.look(sz, look_y)
    for r in part.d.get("hidden_back", []):  # Lo mismo en la espalda, en píxeles de esa vista
        inside = (y >= r[0]) & (y < r[1]) & (bx >= r[2]) & (bx < r[3])
        back = np.where(inside[..., None], S.look(pingpong(bx, r[4], r[5]), y), back)
    for r in part.d.get("no_side", []):  # Aquí el perfil enseña otra cosa: se estira el frente y la espalda
        off = smooth(r[0] - 2, r[0] + 2, y) * (1 - smooth(r[1] - 2, r[1] + 2, y))
        ws = ws * (1 - off)
        wf = np.maximum(wf, off * 1e-3 * (N[..., 2] >= 0)); wb = np.maximum(wb, off * 1e-3 * (N[..., 2] < 0))
    # Las tres vistas, a la misma luz.
    def level(img, ref, w1, w2):
        both = (w1 * w2) > 0.002
        if both.sum() < 50:
            return img
        g = np.clip((ref[both].mean(0) + 4) / (img[both].mean(0) + 4), 0.75, 1.3)
        return img * g
    if part.d.get("level", True):
        side = level(side, front, ws, wf); back = level(back, front, wb + ws * .2, wf + ws * .2) if part.d.get("level_back") else back
    total = wf + wb + ws + 1e-9
    img = (front * wf[..., None] + back * wb[..., None] + side * ws[..., None]) / total[..., None]
    if part.d.get("patch"):  # Lo que mira al cielo o al brazo, y no se ve en ninguna vista: un trozo de la misma tela.
        q = part.d["patch"]
        lay = S.look(pingpong(q[0] + pz - 700, q[0], q[1]), pingpong(q[2] + (y - part.y0) + np.abs(px - c["front_x"]) * smooth(0.3, 0.8, N[..., 1]), q[2], q[3]))
        k = np.maximum(smooth(0.3, 0.65, N[..., 1]), smooth(0.6, 0.85, np.abs(N[..., 0])) * (1 - smooth(q[4] - 8, q[4], y)))[..., None]
        img = img * (1 - k) + lay * k
    return img, np.ones((h, w), np.float32)


def relief(img, strength):
    """Mapa de normales a partir de lo claro y lo oscuro del dibujo (sin la luz general)."""
    g = cv2.cvtColor(np.clip(img, 0, 255).astype(np.uint8), cv2.COLOR_BGR2GRAY).astype(np.float32) / 255
    g = np.log(g + 0.06)
    h = 0.7 * (cv2.GaussianBlur(g, (0, 0), 1.6) - cv2.GaussianBlur(g, (0, 0), 14)) + 0.5 * (g - cv2.GaussianBlur(g, (0, 0), 3))
    dx = cv2.Sobel(h, cv2.CV_32F, 1, 0) * strength
    dy = cv2.Sobel(h, cv2.CV_32F, 0, 1) * strength
    n = np.stack([-dx, dy, np.ones_like(h)], -1)
    n /= np.linalg.norm(n, axis=-1, keepdims=True)
    return n


def grain(img, kind, seed):
    """Lo que la lámina no llega a enseñar de cerca: el tejido de la tela y el poro del cuero."""
    h, w = img.shape[:2]
    rng = np.random.default_rng(seed)
    noise = rng.normal(0, 1, (h, w)).astype(np.float32)
    if kind == "cloth":
        yy, xx = np.mgrid[0:h, 0:w]
        weave = np.sin(xx * np.pi / 2.0) * np.sin(yy * np.pi / 2.0 + (xx // 4) * np.pi)
        m = 0.035 * weave + 0.035 * cv2.GaussianBlur(noise, (0, 0), 0.8) * 1.6
    elif kind == "leather":
        big = cv2.GaussianBlur(noise, (0, 0), 1.7) * 5
        m = 0.03 * big + 0.02 * noise
    else:
        m = 0.012 * cv2.GaussianBlur(noise, (0, 0), 1.0) * 2
    soft = cv2.GaussianBlur(img, (0, 0), 1.7)
    return np.clip((img + 0.8 * (img - soft)) * (1 + m[..., None]), 0, 255)


class Builder:
    def __init__(self, sheet, c, plan=None):
        self.S, self.c, self.plan, self.sizes = sheet, c, plan, []
        self.P, self.N, self.U, self.T, self.W, self.Tan = [], [], [], [], [], []
        self.relax = {}
        self.atlas = np.zeros((SIZE, SIZE, 3), np.float32)
        self.alpha = np.ones((SIZE, SIZE), np.float32)
        self.bump = np.zeros((SIZE, SIZE, 3), np.float32); self.bump[..., 2] = 1
        self.joint = {k: self.place(v) for k, v in c["joints"].items()}
        self.log = {}

    def place(self, p):
        return np.array([(p[0] - self.c["front_x"]) * self.S.s, (self.S.ground - p[1]) * self.S.s, (p[2] - self.c["side_z"]) * self.S.s])

    def room(self, w, h):
        """Sitio en la lámina de pintura. La primera pasada solo mide; la segunda coloca de mayor a menor."""
        self.sizes.append((w + 2 * PAD, h + 2 * PAD))
        if self.plan is None:
            return PAD, PAD
        x, y = self.plan[len(self.sizes) - 1]
        return x + PAD, y + PAD

    @staticmethod
    def pack(sizes):
        """Cada trozo, en el hueco más alto donde quepa."""
        sky, plan = np.zeros(SIZE, int), {}
        for i in sorted(range(len(sizes)), key=lambda k: (-sizes[k][1], -sizes[k][0])):
            w, h = sizes[i]
            tops = [(sky[x:x + w].max(), x) for x in range(0, SIZE - w + 1, 4)]
            y, x = min(tops)
            assert y + h <= SIZE, f"no cabe en la lámina de pintura ({y + h})"
            plan[i] = (x, y)
            sky[x:x + w] = y + h
        print("pintura hasta", sky.max(), "de", SIZE)
        return plan

    def put(self, img, alpha, kind, wrap=True, strength=1.6):
        h, w = img.shape[:2]
        x, y = self.room(w, h)
        img = grain(img, kind, len(self.P) + 7)
        n = relief(img, strength)
        side = cv2.BORDER_WRAP if wrap else cv2.BORDER_REPLICATE
        def pad(m):
            m = cv2.copyMakeBorder(m, 0, 0, PAD, PAD, side)
            return cv2.copyMakeBorder(m, PAD, PAD, 0, 0, cv2.BORDER_REPLICATE)
        box = np.s_[y - PAD:y + h + PAD, x - PAD:x + w + PAD]
        self.atlas[box], self.alpha[box], self.bump[box] = pad(img), pad(alpha), pad(n)
        return x, y, w, h

    def add(self, P, N, U, W, T, Tan=None):
        base = len(self.P)
        self.P += list(P); self.N += list(N); self.U += list(U); self.W += list(W)
        self.Tan += list(Tan if Tan is not None else np.tile([1.0, 0, 0], (len(P), 1)))
        self.T += [[base + int(i) for i in t] for t in T]
        return base

    # --- Pesos ---------------------------------------------------------------------------------
    def chain(self, p, names, half):
        """Peso de cada hueso de una cadena según por dónde cae el punto a lo largo de ella."""
        w = {names[0]: 1.0}
        for k in range(1, len(names)):
            j = self.joint[names[k]]
            after = self.joint[names[k + 1]] if k + 1 < len(names) else j + (j - self.joint[names[k - 1]])
            before = self.joint[names[k - 1]]
            way = (after - j) / np.linalg.norm(after - j) + (j - before) / (np.linalg.norm(j - before) + 1e-9)
            way /= np.linalg.norm(way)
            r = half[k - 1]
            t = float(smooth(-r, r, np.dot(p - j, way)))
            if t > 0:
                w = {n: v * (1 - t) for n, v in w.items()}
                w[names[k]] = w.get(names[k], 0) + t
        return w

    def weigh(self, kind, p, t=0.0):
        side = "Left" if p[0] > 0 else "Right"
        if kind == "trunk":
            w = self.chain(p, ["Hips", "Spine", "Spine1", "Spine2"], [0.06, 0.07, 0.07])
            out = float(smooth(0.13, 0.215, abs(p[0])) * smooth(1.36, 1.46, p[1])) * 0.6
            return self.mix(w, {side + "Shoulder": 1.0}, out)
        if kind == "vest":  # Donde acaba el chaleco sobre el hombro, acompaña al brazo.
            w = self.weigh("trunk", p)
            return self.mix(w, {side + "Arm": 1.0}, float(smooth(0.145, 0.2, abs(p[0])) * smooth(1.33, 1.45, p[1])) * 0.4)
        if kind == "neck":
            return self.chain(p, ["Spine2", "Neck", "Head"], [0.03, 0.04])
        if kind == "scarf":
            return self.mix({"Spine2": 0.8, "Neck": 0.2}, {"Neck": 0.75, "Head": 0.25}, float(1 - smooth(0.0, 0.7, t)) * 0.7)
        if kind.startswith("arm"):
            s = "Left" if kind.endswith("l") else "Right"
            w = self.chain(p, [s + "Shoulder", s + "Arm", s + "ForeArm", s + "Hand"], [0.075, 0.05, 0.03])
            return self.mix(w, {"Spine2": 1.0}, float(1 - smooth(-0.08, 0.03, self.joint[s + "Arm"][1] + 0.06 - p[1])) * 0.35)
        if kind.startswith("leg"):
            s = "Left" if kind.endswith("l") else "Right"
            return self.chain(p, ["Hips", s + "UpLeg", s + "Leg", s + "Foot"], [0.09, 0.06, 0.035])
        if kind == "skirt":
            legs = 0.62 * float(smooth(0.05, 0.9, t))
            left = float(smooth(-0.11, 0.11, p[0]))
            return {"Hips": 1 - legs, "LeftUpLeg": legs * left, "RightUpLeg": legs * (1 - left)}
        if kind == "hips":
            return {"Hips": 1.0}
        if kind == "tail":
            return self.chain(p, ["Hips", "Spine", "Spine1", "Spine2"], [0.08, 0.08, 0.08])
        raise KeyError(kind)

    @staticmethod
    def mix(a, b, t):
        out = {k: v * (1 - t) for k, v in a.items()}
        for k, v in b.items():
            out[k] = out.get(k, 0) + v * t
        return out

    # --- Piezas ---------------------------------------------------------------------------------
    def loft(self, part):
        d = part.d
        cols, rows = d["cols"], d["rows"]
        tmid = np.linspace(0, 1, 9)
        amid = np.linspace(0, 2 * np.pi, 65)
        around = np.linalg.norm(np.diff(part.metres(*np.meshgrid(amid, tmid)), axis=1), axis=-1).sum(1).max()
        tall = np.linalg.norm(np.diff(part.metres(*np.meshgrid(amid, np.linspace(0, 1, 30))), axis=0), axis=-1).sum(0).max()
        dense = self.c.get("texels", 850) * d.get("detail", 1.0)
        w, h = int(around * dense) // 4 * 4, max(int(tall * dense) // 4 * 4, 8)
        img, alpha = bake(part, w, h)
        x, y, w, h = self.put(img, alpha, d.get("stuff", "cloth"), strength=d.get("relief", 1.6))
        angles = np.linspace(0, 1, cols + 1)
        if part.bottom and d.get("steps"):  # Una columna en cada quiebro del bajo: si no, la pintura se arrastra.
            breaks = (np.array([r[0] for r in part.bottom[1:-1]]) / 360.0 + 0.5) % 1.0
            angles = np.array([a for a in angles if np.abs(breaks - a).min() > 0.006 or a in (0, 1)] + list(breaks)); angles.sort()
        levels = np.array(rows) if isinstance(rows, list) else np.linspace(0, 1, rows + 1)
        A, T = np.meshgrid(angles * 2 * np.pi + np.pi, levels)
        P, N = part.metres(A, T), part.normal(A, T)
        Tan = np.roll(P, -1, 1) - P; Tan[:, -1] = Tan[:, 0]
        Tan /= np.linalg.norm(Tan, axis=-1, keepdims=True) + 1e-9
        many = len(angles)
        U = np.stack([(x + angles[None, :] * w) / SIZE + 0 * T, (y + T * h) / SIZE], -1)
        tris = []
        for r in range(len(levels) - 1):
            for i in range(many - 1):
                a, b = r * many + i, r * many + i + 1
                tris += [[a, b, b + many], [a, b + many, a + many]]
        W = [self.weigh(d["weights"], p, float(t)) for p, t in zip(P.reshape(-1, 3), T.ravel())]
        flat = [m.reshape(-1, m.shape[-1]) for m in (P, N, U, Tan)]
        self.add(flat[0], flat[1], flat[2], W, tris, flat[3])
        self.log[part.name] = len(tris)
        if d.get("lining"):  # El forro: la misma pieza por dentro, oscura. [color, hasta qué parte]
            dark = np.tile(np.array(d["lining"][0], np.float32), (24, 24, 1))
            x, y, w, h = self.put(dark, np.ones((24, 24), np.float32), "metal", wrap=False, strength=0.0)
            rows_in = [r for r in range(len(levels)) if d["lining"][1] <= levels[r] <= d["lining"][2]]
            keep = [r * many + i for r in rows_in for i in range(many)]
            back = []
            for r in range(len(rows_in) - 1):
                for i in range(many - 1):
                    a, b = r * many + i, r * many + i + 1
                    back += [[a, b + many, b], [a, a + many, b + many]]
            self.add(flat[0][keep] - flat[1][keep] * 0.003, -flat[1][keep], np.tile([(x + 12) / SIZE, (y + 12) / SIZE], (len(keep), 1)), [W[i] for i in keep], back, flat[3][keep])
            self.log[part.name + " forro"] = len(back)

    def strap(self, trunk, d, name):
        """Correa cosida sobre el chaleco: sigue una línea del dibujo, levantada del cuerpo."""
        S = self.S
        line = np.array(d["line"], np.float64)
        steps = d.get("steps", 14)
        s = np.linspace(0, len(line) - 1, steps + 1)
        cx, cy = np.interp(s, range(len(line)), line[:, 0]), np.interp(s, range(len(line)), line[:, 1])
        way = np.stack([np.gradient(cx), np.gradient(cy)], -1)
        way /= np.linalg.norm(way, axis=1, keepdims=True)
        across = np.stack([-way[:, 1], way[:, 0]], -1)
        half, up = d["width"] / 2, d.get("up", 2.6)
        behind = d.get("view") == "back"
        cross = [(-half, 0.2), (-half * 0.94, up), (half * 0.94, up), (half, 0.2)]
        long = np.hypot(np.gradient(cx), np.gradient(cy)).sum()
        w, h = int(long * 3), int(d["width"] * 3)
        g, k = np.meshgrid(np.linspace(0, steps, w), np.linspace(-half, half, h))
        def lerp(v, q):
            return np.interp(q, range(steps + 1), v)
        X = lerp(cx, g) + lerp(across[:, 0], g) * k; Y = lerp(cy, g) + lerp(across[:, 1], g) * k
        x, y, w, h = self.put(S.look(X, Y), np.ones((h, w), np.float32), d.get("stuff", "leather"), wrap=False)
        P, N, U, W, Tan = [], [], [], [], []
        for i in range(steps + 1):
            for j, (off, lift) in enumerate(cross):
                qx, qy = cx[i] + across[i, 0] * off, cy[i] + across[i, 1] * off
                p, n = self.on(trunk, qx, qy, behind)
                P.append(p + n * lift * S.s)
                N.append(n if j in (1, 2) else n)
                U.append([(x + i / steps * w) / SIZE, (y + (off / half * 0.5 + 0.5) * h) / SIZE])
                W.append(self.weigh(d.get("weights", "trunk"), p, float(np.clip((qy - trunk.y0) / (trunk.y1 - trunk.y0), 0, 1))))
                Tan.append([1.0, 0, 0])
        tris = []
        for i in range(steps):
            for j in range(3):
                a = i * 4 + j
                tris += [[a, a + 4, a + 5], [a, a + 5, a + 1]] if not behind else [[a, a + 5, a + 4], [a, a + 1, a + 5]]
        self.add(P, N, U, W, tris, Tan)
        self.log[name] = len(tris)

    def on(self, part, x, y, behind):
        """El punto de la pieza que en el dibujo se ve en (x, y)."""
        if behind:
            x = self.c["back_x"] + self.c["front_x"] - x
        L, R = np.interp(y, part.ys, part.L), np.interp(y, part.ys, part.R)
        q = np.clip((x - (L + R) / 2) / ((R - L) / 2), -0.995, 0.995)
        a = np.arcsin(np.sign(q) * np.abs(q) ** (part.n / 2))
        if behind:
            a = np.pi - a
        lo, hi = 0.0, 1.0
        for _ in range(24):
            m = (lo + hi) / 2
            if part.height(np.array(a), np.array(m)) < y: lo = m
            else: hi = m
        a, t = np.array(a), np.array(lo)
        return part.metres(a, t), part.normal(a, t)

    def buckle(self, part, d, name):
        """Hebilla: un aro de alambre, con el metal del dibujo."""
        S = self.S
        cx, cy = d["at"]
        ring, tube = d.get("sides", 12), 5
        e = 2.0 / d.get("round", 2)
        P, N, U, W, tris = [], [], [], [], []
        colour = np.tile(np.array(d.get("metal", [120, 134, 146]), np.float32), (24, 24, 1)).reshape(24, 24, 3)
        x, y, w, h = self.put(colour, np.ones((24, 24), np.float32), "metal", wrap=False, strength=0.0)
        mid, n0 = self.on(part, cx, cy, False)
        for i in range(ring):
            a = 2 * np.pi * i / ring + d.get("turn", 0)
            ux, uy = np.sign(np.cos(a)) * abs(np.cos(a)) ** e, np.sign(np.sin(a)) * abs(np.sin(a)) ** e
            p, n = self.on(part, cx + ux * d["half"][0], cy + uy * d["half"][1], False)
            out = np.array([ux, -uy, 0.0]); out /= np.linalg.norm(out)
            for j in range(tube):
                b = 2 * np.pi * j / tube
                m = out * np.cos(b) + n * np.sin(b)
                P.append(p + n * d.get("up", 4.0) * S.s + m * d.get("wire", 1.3) * S.s); N.append(m)
                U.append([(x + w * (0.2 + 0.6 * j / tube)) / SIZE, (y + h * (0.2 + 0.6 * i / ring)) / SIZE])
                W.append(self.weigh(d.get("weights", "trunk"), p))
        for i in range(ring):
            for j in range(tube):
                a, b = i * tube + j, i * tube + (j + 1) % tube
                c, e2 = ((i + 1) % ring) * tube + j, ((i + 1) % ring) * tube + (j + 1) % tube
                tris += [[a, b, e2], [a, e2, c]]
        self.add(P, N, U, W, self.face_out(P, N, tris))
        self.log[name] = len(tris)

    @staticmethod
    def face_out(P, N, tris):
        """Ordena cada triángulo para que mire hacia donde dicen sus normales (en Godot, en el sentido del reloj)."""
        P, N = np.array(P), np.array(N)
        out = []
        for a, b, c in tris:
            f = np.cross(P[b] - P[a], P[c] - P[a])
            out.append([a, c, b] if np.dot(f, N[a] + N[b] + N[c]) > 0 else [a, b, c])
        return out

    def tail(self, d, name):
        """Cabo de tela con su bajo deshilachado: se recorta con la silueta del dibujo de espaldas."""
        S = self.S
        y0, y1, rows = d["y"][0], d["y"][1], d.get("rows", 10)
        x0, x1 = d["x"]
        k = 3
        gx, gy = np.meshgrid(np.linspace(x0, x1, int((x1 - x0) * k)), np.linspace(y0, y1, int((y1 - y0) * k)))
        img = S.look(gx, gy)
        keep = np.zeros(img.shape[:2], np.uint8)
        cv2.fillPoly(keep, [np.int32((np.array(d["outline"], float) - [x0, y0]) * k)], 1)
        soft = cv2.erode(keep, np.ones((5, 5), np.uint8))
        img = cv2.inpaint(np.clip(img, 0, 255).astype(np.uint8), 1 - soft, 4, cv2.INPAINT_TELEA).astype(np.float32)
        x, y, w, h = self.put(img, keep.astype(np.float32), "cloth", wrap=False)
        depth = np.array(d["depth"], np.float64)
        P, N, U, W, tris = [], [], [], [], []
        for r in range(rows + 1):
            yy = y0 + (y1 - y0) * r / rows
            z = np.interp(yy, depth[:, 0], depth[:, 1])
            for i in range(4):
                q = i / 3
                xx = x0 + (x1 - x0) * q
                X = -(xx - self.c["back_x"]) * S.s
                bulge = 2.4 * np.sin(np.pi * q) + 1.3 * np.sin(yy / 15 + q * 4) * min(1, r / 3)
                P.append([X, (S.ground - yy) * S.s, (z - bulge - self.c["side_z"]) * S.s])
                n = np.array([-(q - 0.5) * 0.7, 0.05, -1.0]); N.append(n / np.linalg.norm(n))
                U.append([(x + q * w) / SIZE, (y + r / rows * h) / SIZE])
                W.append(self.weigh("tail", np.array([X, (S.ground - yy) * S.s, 0])))
        for r in range(rows):
            for i in range(3):
                a = r * 4 + i
                tris += [[a, a + 1, a + 5], [a, a + 5, a + 4]]
        self.add(P, N, U, W, self.face_out(P, N, tris), np.tile([-1.0, 0, 0], (len(P), 1)))
        P2, N2 = [np.array(p) - np.array(n) * 0.0015 for p, n in zip(P, N)], [-n for n in N]
        self.add(P2, N2, U, W, self.face_out(P2, N2, tris), np.tile([-1.0, 0, 0], (len(P), 1)))
        self.log[name] = len(tris)

    def boot(self, d, name, way):
        """El pie: cortes del talón a la punta. d: filas [z del perfil, y de arriba, medio ancho en px]; centro x en talón y punta."""
        S = self.S
        rows = np.array(d["rows"], np.float64)
        cols = 14
        P, N, U, W, tris = [], [], [], [], []
        k = 3
        run = np.concatenate([[0], np.cumsum(np.sqrt(np.diff(rows[:, 0]) ** 2 + np.diff(rows[:, 1]) ** 2 * 0.6 + np.diff(rows[:, 2]) ** 2))])
        zs = np.interp(np.linspace(0, run[-1], int(run[-1] * k)), run, rows[:, 0])
        # Pintura: alrededor del corte (suela, costado, empeine, costado).
        h, w = len(zs), 168
        def point(z, a):
            top, half = np.interp(z, rows[:, 0], rows[:, 1]), np.interp(z, rows[:, 0], rows[:, 2])
            xc = np.interp(z, [rows[0, 0], rows[-1, 0]], d["centre"])
            low = d["sole"]
            mid, tall = (top + low) / 2, (low - top) / 2
            s, c = np.sin(a), np.cos(a)
            n = np.where(c < 0, 0.45, 0.8)  # Abajo, casi cuadrado: la suela; arriba, redondo.
            x = xc + half * np.sign(s) * np.abs(s) ** np.where(c < 0, 0.42, 0.85)
            y = mid - tall * np.sign(c) * np.abs(c) ** n
            return x, y
        A, Z = np.meshgrid(np.linspace(0, 2 * np.pi, w, endpoint=False) + np.pi, zs)
        X, Y = point(Z, A)
        deep = np.clip(Z, rows[0, 0] + 4, rows[-1, 0] - 9)
        side = S.look(deep, np.clip(Y, np.interp(deep, rows[:, 0], rows[:, 1]) + 3, d["sole"] - 3))
        top_w = smooth(0.55, 0.95, np.cos(A))
        x_mid = np.interp(Z, [rows[0, 0], rows[-1, 0]], d["centre"])
        up_y = np.interp(Z, d["top_view"][0], d["top_view"][1])
        front = S.look(x_mid + (X - x_mid) * 0.8, up_y)
        img = side * (1 - top_w[..., None]) + front * top_w[..., None]
        heel = 1 - smooth(715, 731, Z)  # El talón, con el dibujo de espaldas.
        behind = S.look(self.c["back_x"] + self.c["front_x"] - (x_mid + (X - x_mid) * 0.85), np.clip(Y, 540, d["sole"] - 6))
        img = img * (1 - heel[..., None]) + behind * heel[..., None]
        under = smooth(-0.75, -0.95, np.cos(A))[..., None]
        img = img * (1 - under * 0.55)
        x, y, w, h = self.put(img, np.ones((h, w), np.float32), "leather")
        many = len(rows)
        s = way
        name_foot = ("Left" if s > 0 else "Right") + "Foot"
        toe = ("Left" if s > 0 else "Right") + "ToeBase"
        shin = ("Left" if s > 0 else "Right") + "Leg"
        for r in range(many):
            for i in range(cols + 1):
                a = 2 * np.pi * i / cols + np.pi
                qx, qy = point(rows[r, 0], np.array(a))
                p = self.place([float(qx), float(qy), rows[r, 0]])
                e = 0.05
                x2, y2 = point(rows[r, 0], np.array(a + e)); x1, y1 = point(rows[r, 0], np.array(a - e))
                z2, z1 = rows[min(r + 1, many - 1), 0], rows[max(r - 1, 0), 0]
                xa, ya = point(z2, np.array(a)); xb, yb = point(z1, np.array(a))
                n = np.cross([float(xa - xb), -float(ya - yb), z2 - z1], [float(x2 - x1), -float(y2 - y1), 0.0])
                n /= np.linalg.norm(n) + 1e-9
                P.append(p); N.append(n)
                U.append([(x + i / cols * w) / SIZE, (y + run[r] / run[-1] * h) / SIZE])
                t = float(smooth(782, 794, rows[r, 0]))
                g = float(smooth(552, 532, float(qy))) * 0.45
                w0 = {name_foot: 1 - t, toe: t}
                W.append(self.mix(w0, {shin: 1.0}, g))
        for i, p in enumerate(P):  # Hacia fuera, medido desde el centro de su propio corte.
            z, top = rows[i // (cols + 1), :2]
            heart = self.place([np.interp(z, [rows[0, 0], rows[-1, 0]], d["centre"]), (top + d["sole"]) / 2, z])
            if np.dot(N[i], p - heart) < 0:
                N[i] = -N[i]
        for r in range(many - 1):
            for i in range(cols):
                a = r * (cols + 1) + i
                tris += [[a, a + 1, a + cols + 2], [a, a + cols + 2, a + cols + 1]]
        good = sum(a == b for a, b in zip(self.face_out(P, N, tris), tris))
        if good * 2 < len(tris):  # Todas en el mismo sentido: lo decide la mayoría.
            tris = [[a, c, b] for a, b, c in tris]
        for i in range(cols + 1):  # La punta y el talón, redondos también a la luz.
            for r, z_ in ((0, -1.0), (many - 1, 1.0)):
                n = N[r * (cols + 1) + i] * 0.35 + np.array([0, 0, z_]); N[r * (cols + 1) + i] = n / np.linalg.norm(n)
        for r, zz in ((0, -1.0), (many - 1, 1.0)):  # Tapas del talón y la punta
            c0 = len(P)
            ring = [P[r * (cols + 1) + i] for i in range(cols)]
            P.append(np.mean(ring, 0) + np.array([0, 0, zz * 0.002])); N.append(np.array([0, 0, zz])); W.append(W[r * (cols + 1)])
            U.append([U[r * (cols + 1)][0] + 0.5 * w / SIZE, U[r * (cols + 1)][1]])
            for i in range(cols):
                a = r * (cols + 1) + i
                f = np.cross(P[a] - P[c0], P[a + 1] - P[c0])[2] * zz
                tris.append([c0, a + 1, a] if f > 0 else [c0, a, a + 1])
        self.add(P, N, U, W, tris)
        self.log[name] = len(tris)

    def hand(self, side, paint):
        """La mano, medio cerrada: palma de cinco cortes, cuatro dedos de tres falanges y el pulgar. `relax` la abre."""
        s = 1.0 if side == "Left" else -1.0
        c, tip = self.joint[side + "Hand"], self.joint[side + "Tip"]
        out = (tip - c) / np.linalg.norm(tip - c)
        front = np.array([0, 0, 1.0]); front -= out * front.dot(out); front /= np.linalg.norm(front)
        up = np.cross(front, out) * s  # Hacia el dorso (fuera)
        if up[0] * s < 0: up = -up
        x, y, w, h = paint
        on = {side + "Hand": 1.0}
        many0 = len(self.P)
        tris_total = 0
        def uv(p):
            q = p - c
            along, across = q.dot(out), q.dot(front)
            return [(x + np.clip(0.5 + across / 0.13, 0.02, 0.98) * w) / SIZE, (y + np.clip((along + 0.03) / 0.225, 0.01, 0.99) * h) / SIZE]
        def tube(path, wide, thick, ref, sides, long_uv=None, cap=True):
            nonlocal tris_total
            P, N, U, W, T = [], [], [], [], []
            path = [np.array(p) for p in path]
            for r, p in enumerate(path):
                d = path[min(r + 1, len(path) - 1)] - path[max(r - 1, 0)]
                d /= np.linalg.norm(d)
                b = np.cross(d, ref); b /= np.linalg.norm(b)   # a lo grueso
                f = np.cross(b, d); f /= np.linalg.norm(f)      # a lo ancho
                for i in range(sides):
                    a = 2 * np.pi * (i + 0.5) / sides
                    m = f * np.cos(a) * wide[r] + b * np.sin(a) * thick[r]
                    q = p + m
                    n = f * np.cos(a) / max(wide[r], 1e-4) + b * np.sin(a) / max(thick[r], 1e-4)
                    n /= np.linalg.norm(n)
                    P.append(q); N.append(n)
                    U.append(uv(q if long_uv is None else long_uv(r, q)))
                    W.append(on)
            for r in range(len(path) - 1):
                for i in range(sides):
                    a, b2 = r * sides + i, r * sides + (i + 1) % sides
                    T += [[a, b2, b2 + sides], [a, b2 + sides, a + sides]]
            if cap:
                e = len(P); d = path[-1] - path[-2]; d /= np.linalg.norm(d)
                P.append(path[-1] + d * thick[-1] * 0.7); N.append(d); W.append(on)
                U.append(uv(P[-1] if long_uv is None else long_uv(len(path) - 1, P[-1])))
                k = (len(path) - 1) * sides
                T += [[e, k + i, k + (i + 1) % sides] for i in range(sides)]
            base = self.add(P, N, U, W, self.face_out(P, N, T))
            tris_total += len(T)
            return base, len(P)
        at = lambda a, f, u: c + out * a + front * f + up * u
        tube([at(-0.012, 0.0, 0.0), at(0.012, 0.001, 0.001), at(0.04, 0.003, 0.002), at(0.066, 0.001, 0.0), at(0.09, -0.001, -0.003)],
             [0.0265, 0.031, 0.040, 0.042, 0.039], [0.0215, 0.0205, 0.0205, 0.018, 0.0135], front, 10)
        for f in range(4):
            q = 0.0305 - 0.0203 * f
            long, thick = [0.93, 1.0, 0.95, 0.78][f], [0.0098, 0.0102, 0.0098, 0.0086][f]
            root = at(0.082 - 0.004 * abs(f - 1), q, -0.003)
            b1 = root + (out * 0.042 - up * 0.012) * long
            b2 = b1 + (out * 0.012 - up * 0.024) * long
            b3 = b2 + (-out * 0.004 - up * 0.017) * long
            flat = [root, root + out * 0.043 * long, root + out * 0.069 * long, root + out * 0.088 * long]
            mid = root + (b1 - root) * 0.5
            path = [root, mid, b1, (b1 + b2) / 2, b2, b3]
            straight = [flat[0], (flat[0] + flat[1]) / 2, flat[1], (flat[1] + flat[2]) / 2, flat[2], flat[3]]
            base, n = tube(path, [thick * v for v in (1.02, .98, 1.04, .95, .98, .72)], [thick * v for v in (1.02, .95, 1.03, .92, .95, .66)], front, 6,
                           long_uv=lambda r, p, S=straight, H=path: p + (S[r] - H[r]))
            easy = [root, root + (out * 0.0215 - up * 0.002) * long, root + (out * 0.043 - up * 0.005) * long,
                    root + (out * 0.056 - up * 0.010) * long, root + (out * 0.068 - up * 0.016) * long, root + (out * 0.084 - up * 0.027) * long]
            for i in range(n):
                r = min(i // 6, 5)
                move = easy[r] - path[r]
                if np.linalg.norm(move) > 1e-4:
                    self.relax[base + i] = move
        path = [at(0.012, 0.016, -0.004), at(0.034, 0.036, -0.011), at(0.057, 0.047, -0.02), at(0.078, 0.049, -0.032), at(0.092, 0.047, -0.042)]
        tube(path, [0.013, 0.0145, 0.0118, 0.0108, 0.0078], [0.014, 0.014, 0.0112, 0.0098, 0.0068], up, 7,
             long_uv=lambda r, p: at((p - c).dot(out), min((p - c).dot(front), 0.052), 0))
        self.log["mano " + side] = tris_total

    def hand_paint(self, v):
        """El dorso de la mano, visto en el perfil: v = [muñeca x, y, punta x, y, ancho en px]."""
        a, b = np.array(v[:2], float), np.array(v[2:4], float)
        d = b - a
        n = np.array([-d[1], d[0]]) / np.linalg.norm(d)  # hacia la izquierda del dibujo
        w, h = 150, 260
        gx, gy = np.meshgrid(np.linspace(-0.5, 0.5, w), np.linspace(-30 / 195, 1.0, h))
        X = a[0] + d[0] * gy - n[0] * gx * v[4]; Y = a[1] + d[1] * gy - n[1] * gx * v[4]
        img = self.S.look(X, Y)
        # Lo que no es mano ni venda (la falda de detrás) se cambia por lo que hay a su lado, dentro de la mano.
        lum = img.max(2)
        good = (cv2.GaussianBlur(lum, (0, 0), 2) > v[5]).astype(np.uint8)
        good = cv2.erode(good, np.ones((5, 5), np.uint8))
        bad = (1 - good).astype(np.uint8)
        fixed = cv2.inpaint(np.clip(img, 0, 255).astype(np.uint8), bad, 5, cv2.INPAINT_TELEA).astype(np.float32)
        return self.put(fixed, np.ones((h, w), np.float32), "skin", wrap=False)

    # --- Salida ---------------------------------------------------------------------------------
    def save(self, who):
        folder = f"{ROOT}/game/assets/sculpts"
        os.makedirs(folder, exist_ok=True)
        P, N, Tan, U = map(np.array, (self.P, self.N, self.Tan, self.U))
        Tan = Tan - N * (Tan * N).sum(1, keepdims=True)
        Tan /= np.linalg.norm(Tan, axis=1, keepdims=True) + 1e-9
        names = sorted({b for w in self.W for b in w})
        bones, weights = [], []
        for w in self.W:
            best = sorted(((v, k) for k, v in w.items() if v > 0.004), reverse=True)[:4]
            total = sum(v for v, _ in best)
            best += [(0, best[0][1])] * (4 - len(best))
            q = [int(round(v / total * 1000)) for v, _ in best]
            q[0] += 1000 - sum(q)
            weights += q
            bones += [names.index(k) for _, k in best]
        r = lambda a, k: [int(v) for v in np.round(np.asarray(a).ravel() * k)]
        data = {"points": r(P, 10000), "normals": r(N, 1000), "tangents": r(Tan, 1000), "uvs": r(U, 10000), "triangles": [i for t in self.T for i in t],
                "names": names, "bones": bones, "weights": weights, "joints": {k: [round(float(q), 4) for q in v] for k, v in self.joint.items()},
                "relax": {"at": list(self.relax), "move": r(list(self.relax.values()), 10000)}, "head": self.c["head"]}
        json.dump(data, open(f"{folder}/{who}.json", "w"), separators=(",", ":"))
        img = np.dstack([np.clip(self.atlas, 0, 255), self.alpha * 255]).astype(np.uint8)
        cv2.imwrite(f"{folder}/{who}.png", img, [cv2.IMWRITE_PNG_COMPRESSION, 9])
        n = (self.bump[..., ::-1] * 0.5 + 0.5) * 255
        cv2.imwrite(f"{folder}/{who}_n.png", n.astype(np.uint8), [cv2.IMWRITE_PNG_COMPRESSION, 9])
        print(who, len(self.P), "puntos,", len(self.T), "triángulos", self.log)


def main(who):
    c = json.load(open(f"{ROOT}/tools/sculpt/{who}.json"))
    sheet = Sheet(who, c)
    first = build(who, c, sheet, None)
    build(who, c, sheet, Builder.pack(first.sizes)).save(who)


def build(who, c, sheet, plan):
    b = Builder(sheet, c, plan)
    parts = {}
    for name, d in c["parts"].items():
        if name.startswith("_"):
            continue
        parts[name] = Part(sheet, name, d, c)
        if not d.get("ghost"):
            b.loft(parts[name])
    for name, d in c.get("straps", {}).items():
        b.strap(parts[d["on"]], d, name)
    for name, d in c.get("buckles", {}).items():
        b.buckle(parts[d["on"]], d, name)
    for name, d in c.get("tails", {}).items():
        b.tail(d, name)
    for name, d in c["boots"].items():
        b.boot(d, name, 1 if name.endswith("l") else -1)
    paint = b.hand_paint(c["hand"])
    for side in ("Left", "Right"):
        b.hand(side, paint)
    return b


if __name__ == "__main__":
    for one in sys.argv[1:]:
        main(one)
