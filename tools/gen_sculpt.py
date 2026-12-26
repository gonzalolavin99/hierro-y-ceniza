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
## Por dónde pasa el mango por la mano (m: hacia los dedos, hacia el pulgar, hacia la palma) y su ángulo con el antebrazo. Lo mismo en SculptedBody.grip.
GRIP = {"at": [0.064, 0.0, 0.0345], "turn": np.radians(38), "radius": 0.0165}


def smooth(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


class Sheet:
    """La lámina: sus tres vistas, la silueta y el paso de píxeles a metros."""

    def __init__(self, who, c):
        self.im = cv2.imread(f"{ROOT}/docs/estilo/referencias/{who}_b.jpg").astype(np.float32)
        if "flip" in c:  # Un perfil dibujado hacia el otro lado: se le da la vuelta.
            x, y, w, h = c["flip"]; self.im[y:y + h, x:x + w] = self.im[y:y + h, x:x + w][:, ::-1].copy()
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
        self.paint = self.whole = flat
        for d in c.get("wipe", []):  # Quita de la tela lo que va encima en otra pieza (delantal, tirantes, brazos): lo claro y cálido.
            zone = np.zeros(self.mask.shape, np.uint8)
            cv2.fillPoly(zone, [np.array(d["in"], np.int32)], 1)
            for q in d.get("keep", []): cv2.fillPoly(zone, [np.array(q, np.int32)], 0)
            tone = cv2.GaussianBlur(self.paint.astype(np.float32), (0, 0), 1.5)
            light, warm = tone.mean(-1), tone[..., 2] - tone[..., 0]
            bad = ((light > d.get("light", 125)) | (warm > d.get("warm", 24))).astype(np.uint8)
            bad = cv2.dilate(cv2.morphologyEx(bad, cv2.MORPH_OPEN, np.ones((5, 5), np.uint8)), np.ones((13, 13), np.uint8))
            bad = np.maximum(bad, 1 - self.mask) * zone if d.get("paper", True) else bad * zone
            good = (1 - cv2.dilate(bad, np.ones((3, 3), np.uint8))) * zone * self.mask
            dx, dy = d["step"]
            moves = sorted(((i * dx, j * dy) for i in range(-14, 15) for j in range(-8, 9) if i or j), key=lambda m: abs(m[0]) + 1.5 * abs(m[1]))
            new, left = self.paint.copy(), bad.astype(bool)
            for mx, my in moves:
                ok = left & (np.roll(good, (my, mx), (0, 1)) == 1)
                new[ok] = np.roll(self.paint, (my, mx), (0, 1))[ok]
                left &= ~ok
                if not left.any(): break
            k = cv2.GaussianBlur((bad.astype(bool) & ~left).astype(np.float32), (0, 0), 1.2)[..., None]
            self.paint = self.paint * (1 - k) + new * k
            print("limpiado", int(bad.sum()), "sin tapar", int(left.sum()))
        for region, move in c.get("erase", []):  # Lo que va en 3D (cadenas, broches) se tapa con la tela de al lado: [polígono, [dx, dy]].
            hole = np.zeros(self.mask.shape, np.float32)
            cv2.fillPoly(hole, [np.array(region, np.int32)], 1.0)
            hole = cv2.GaussianBlur(cv2.dilate(hole, np.ones((3, 3), np.uint8)), (0, 0), 1.5)[..., None]
            moved = np.roll(self.paint, (-move[1], -move[0]), (0, 1))
            self.paint = self.paint * (1 - hole) + moved * hole

    def snap(self, y, x, way):
        """El borde de la silueta más cercano a x (way: hacia dónde queda el fondo), o x si no hay."""
        reach = round(4 * 0.003175 / self.s)
        row = self.mask[int(round(np.clip(y, 0, self.mask.shape[0] - 1)))]
        best = None
        for d in range(-reach, reach + 1):
            p = int(round(x)) + d
            if 1 <= p < len(row) - 1 and row[p] == 1 and row[p + way] == 0 and (best is None or abs(d) < abs(best - x)):
                best = p
        return x if best is None else best + way * 0.5

    def look(self, x, y, whole=False):
        return cv2.remap(self.whole if whole else self.paint, np.float32(x), np.float32(y), cv2.INTER_CUBIC, borderMode=cv2.BORDER_REPLICATE)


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

    def turn(self, u, t):
        """De la columna (0..1) al ángulo. Con `arc` la pieza no da la vuelta entera (un delantal): [t, grados desde, hasta]."""
        if not self.d.get("arc"):
            return u * 2 * np.pi + np.pi
        r = np.array(self.d["arc"], np.float64)
        a0, a1 = np.interp(t, r[:, 0], r[:, 1]), np.interp(t, r[:, 0], r[:, 2])
        return np.radians(a0 + (a1 - a0) * u)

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
    whole = part.d.get("whole", False)
    A, T = np.meshgrid((np.arange(w) + 0.5) / w, (np.arange(h) + 0.5) / h)
    U, A = A, part.turn(A, T)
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
    if part.d.get("clip_front"):  # Hasta dónde llega la pieza en el dibujo, si va sobre otra: [y, x0, x1]
        r = np.array(part.d["clip_front"], np.float64)
        x0, x1 = np.interp(y, r[:, 0], r[:, 1]), np.interp(y, r[:, 0], r[:, 2])
        fx = x0 + (x1 - x0) * U if part.d.get("arc") else np.clip(fx, x0, x1)  # Una pieza abierta se tiende entera, de orilla a orilla.
    if part.d.get("clip_side"):
        r = np.array(part.d["clip_side"], np.float64)
        sz = np.clip(sz, np.interp(y, r[:, 0], r[:, 1]), np.interp(y, r[:, 0], r[:, 2]))
    if part.d.get("twin"):  # Lo que en el dibujo de frente queda tapado se copia del otro lado, en espejo: [desde x, desde y]
        fx = np.where((fx > part.d["twin"][0]) & (y > part.d["twin"][1]), 2 * c["front_x"] - fx, fx)
    sharp = part.d.get("sharp", 5)
    wf = np.maximum(N[..., 2], 0) ** sharp
    wb = np.maximum(-N[..., 2], 0) ** sharp
    ws = np.abs(N[..., 0]) ** sharp
    if part.d.get("arc") and part.d.get("clip_front"):
        wf, wb, ws = np.ones_like(wf), wb * 0, ws * 0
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
    views = [look_y, look_y, look_y]
    if part.d.get("edge"):  # Dónde queda el borde de abajo en cada vista (la cámara lo ve combado): que el ribete caiga en su sitio.
        e = part.d["edge"]
        pull = smooth(e.get("from", 0.7), e.get("to", 0.96), T)
        ends = part.height(A, np.ones_like(T))
        views = [look_y + (np.interp(q, *np.array(e[k], float).T) - ends) * pull if k in e else look_y for k, q in (("front", fx), ("back", bx), ("side", sz))]
    front, back, side = S.look(fx, views[0], whole), S.look(bx, views[1], whole), S.look(sz, views[2], whole)
    soft = part.d.get("feather", 0)
    def cover(img, q, at_y, rules):  # Tapado en esa vista: [y0, y1, x0, x1, usar_x0, usar_x1]
        for r in rules:
            if soft:
                k = np.clip(1 - np.maximum.reduce([r[0] - y, y - r[1], r[2] - q, q - r[3], np.zeros_like(y)]) / soft, 0, 1)
                k = (k * k * (3 - 2 * k))[..., None]
            else:
                k = ((y >= r[0]) & (y < r[1]) & (q >= r[2]) & (q < r[3]))[..., None]
            img = img * (1 - k) + S.look(pingpong(q, r[4], r[5]), pingpong(at_y, r[6], r[7]) if len(r) > 7 else at_y, whole) * k  # Y, si hace falta, de otra altura: r[6] a r[7].
        return img
    side = cover(side, sz, views[2], part.d.get("hidden", []))
    back = cover(back, bx, views[1], part.d.get("hidden_back", []))
    front = cover(front, fx, views[0], part.d.get("hidden_front", []))
    if part.d.get("no_back") == "side":
        wb = wb * 1e-4
    elif part.d.get("no_back"):  # De espaldas lo tapa otra cosa (una capa): se repite el frente, hasta esa altura.
        k = (1 - smooth(part.d["no_back"] - 8, part.d["no_back"] + 8, y))[..., None]
        back = back * (1 - k) + front * k
    for r in part.d.get("no_side", []):  # Aquí el perfil enseña otra cosa: se estira el frente y la espalda
        off = smooth(r[0] - 2, r[0] + 2, y) * (1 - smooth(r[1] - 2, r[1] + 2, y))
        ws = ws * (1 - off)
        wf = np.maximum(wf, off * 1e-3 * (N[..., 2] >= 0)); wb = np.maximum(wb, off * 1e-3 * (N[..., 2] < 0))
    if part.d.get("no_front"):  # De frente enseña otra cosa: el perfil, y donde no lo hay, la espalda.
        off = 1.0 if part.d["no_front"] is True else 1 - smooth(part.d["no_front"] - 10, part.d["no_front"] + 10, y)  # O solo hasta esa altura.
        wf, wb = wf * (1 - off), np.maximum(wb, 1e-6 * off)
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
        img = img * (1 - k) + lay * k * (q[5] if len(q) > 5 else 1.0)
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
    elif kind == "hair":  # Hebras a lo largo.
        m = 0.05 * cv2.GaussianBlur(noise, (0, 0), sigmaX=0.7, sigmaY=6) * 3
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
        self.tails = []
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

    def weigh(self, kind, p, t=0.0, follow=0.62):
        side = "Left" if p[0] > 0 else "Right"
        if kind == "trunk":
            w = self.chain(p, ["Hips", "Spine", "Spine1", "Spine2"], [0.06, 0.07, 0.07])
            out = float(smooth(0.13, 0.215, abs(p[0])) * smooth(1.36, 1.46, p[1])) * 0.6
            return self.mix(w, {side + "Shoulder": 1.0}, out)
        if kind == "vest":  # Donde acaba el chaleco sobre el hombro, acompaña al brazo.
            w = self.weigh("trunk", p)
            return self.mix(w, {side + "Arm": 1.0}, float(smooth(0.145, 0.2, abs(p[0])) * smooth(1.33, 1.45, p[1])) * 0.4)
        if kind == "mantle":  # La esclavina: cuelga del tronco y sube con los hombros y los brazos.
            w = self.mix(self.weigh("trunk", p), {side + "Shoulder": 1.0}, float(smooth(0.1, 0.2, abs(p[0]))) * 0.4)
            return self.mix(w, {side + "Arm": 1.0}, float(smooth(0.14, 0.27, abs(p[0]))) * 0.5)
        if kind.startswith("cap"):  # Hombrera: mitad hombro, mitad brazo.
            s = "Left" if kind.endswith("l") else "Right"
            return {s + "Shoulder": 0.5, s + "Arm": 0.5}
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
            legs = follow * float(smooth(0.05, 0.9, t))
            left = float(smooth(-0.11, 0.11, p[0]))
            return {"Hips": 1 - legs, "LeftUpLeg": legs * left, "RightUpLeg": legs * (1 - left)}
        if kind == "head":
            return {"Head": 1.0}
        if kind == "hair":  # Melena: de la cabeza a los hombros, donde se apoya.
            k = float(smooth(0.45, 1.0, t))
            return {"Head": 1 - 0.85 * k, "Neck": 0.2 * k, "Spine2": 0.65 * k}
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
        def spread(u, t):
            u, t = np.meshgrid(u, t)
            return part.metres(part.turn(u, t), t)
        around = np.linalg.norm(np.diff(spread(amid / (2 * np.pi), tmid), axis=1), axis=-1).sum(1).max()
        tall = np.linalg.norm(np.diff(spread(amid / (2 * np.pi), np.linspace(0, 1, 30)), axis=0), axis=-1).sum(0).max()
        dense = self.c.get("texels", 850) * d.get("detail", 1.0)
        w, h = int(around * dense) // 4 * 4, max(int(tall * dense) // 4 * 4, 8)
        img, alpha = bake(part, w, h)
        x, y, w, h = self.put(img, alpha, d.get("stuff", "cloth"), strength=d.get("relief", 1.6), wrap=not d.get("arc"))
        angles = np.linspace(0, 1, cols + 1)
        if part.bottom and d.get("steps"):  # Una columna en cada quiebro del bajo: si no, la pintura se arrastra.
            breaks = (np.array([r[0] for r in part.bottom[1:-1]]) / 360.0 + 0.5) % 1.0
            angles = np.array([a for a in angles if np.abs(breaks - a).min() > 0.006 or a in (0, 1)] + list(breaks)); angles.sort()
        levels = np.array(rows) if isinstance(rows, list) else np.linspace(0, 1, rows + 1)
        A, T = np.meshgrid(angles * 2 * np.pi + np.pi, levels)
        A = part.turn(A / (2 * np.pi) - 0.5, T)
        P, N = part.metres(A, T), part.normal(A, T)
        Tan = np.roll(P, -1, 1) - P; Tan[:, -1] = Tan[:, 0]
        Tan /= np.linalg.norm(Tan, axis=-1, keepdims=True) + 1e-9
        many = len(angles)
        U = np.stack([(x + angles[None, :] * w) / SIZE + 0 * T, (y + T * h) / SIZE], -1)
        tris = []
        for r in range(len(levels) - 1):
            for i in range(many - 1):
                a, b = r * many + i, r * many + i + 1
                q = d.get("cut")  # Lo que tapa siempre otra pieza no se dibuja: [y0, y1, grados0, grados1] (así no se cruzan al sentarse).
                if q:
                    g = (np.degrees(A[r:r + 2, i:i + 2]) + 180) % 360 - 180
                    if part.ys is not None and g.max() - g.min() < 180 and g.min() > q[2] and g.max() < q[3]:
                        hs = part.height(A[r:r + 2, i:i + 2], T[r:r + 2, i:i + 2])
                        if hs.min() > q[0] and hs.max() < q[1]: continue
                tris += [[a, b, b + many], [a, b + many, a + many]]
        W = [self.weigh(d["weights"], p, float(t), d.get("follow", 0.62)) for p, t in zip(P.reshape(-1, 3), T.ravel())]
        flat = [m.reshape(-1, m.shape[-1]) for m in (P, N, U, Tan)]
        self.add(flat[0], flat[1], flat[2], W, tris, flat[3])
        self.log[part.name] = len(tris)
        kind = str(d["weights"])
        if (d.get("close") or kind.startswith(("arm_", "cap"))) and not d.get("arc"):  # Desde arriba no se ve el hueco: el hombro va cerrado.
            ring = list(range(many)); up = flat[0][ring].mean(0) + [0, 0.004, 0]
            fan = [[j, many, j + 1] for j in range(many - 1)]
            top_n = flat[1][ring] * 0.5 + np.array([0, 0.8, 0]); top_n /= np.linalg.norm(top_n, axis=1, keepdims=True)
            self.add(np.vstack([flat[0][ring], up]), np.vstack([top_n, [0, 1.0, 0]]), np.vstack([flat[2][ring], flat[2][ring].mean(0) + [0, 3 / SIZE]]), [W[j] for j in ring] + [W[0]],
                     self.face_out(np.vstack([flat[0][ring], up]), np.vstack([top_n, [0, 1.0, 0]]), fan), np.vstack([flat[3][ring], flat[3][0]]))
            self.log[part.name] += len(fan)
        if d.get("floor"):  # Entre la garganta y el cuello de la ropa: una tela oscura, hundida, para que no se vea a través.
            dark = np.tile(np.array(d["floor"][0], np.float32), (24, 24, 1)); fx, fy, _, _ = self.put(dark, np.ones((24, 24), np.float32), "cloth", wrap=False, strength=0.0)
            row = int(np.argmin(np.abs(levels - d["floor"][1]))) * many; ring = [row + j for j in range(many)]
            edge = flat[0][ring] - flat[1][ring] * 0.0012; up = edge.mean(0) - [0, d["floor"][2], 0]; pts = np.vstack([edge, up]); nor = np.tile([0, 1.0, 0], (many + 1, 1))
            self.add(pts, nor, np.tile([(fx + 12) / SIZE, (fy + 12) / SIZE], (many + 1, 1)), [W[j] for j in ring] + [W[ring[0]]], self.face_out(pts, nor, [[j, many, j + 1] for j in range(many - 1)]), np.tile([1.0, 0, 0], (many + 1, 1)))
            self.log[part.name + " fondo"] = many - 1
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
        x, y, w, h = self.put(S.look(X, Y, True), np.ones((h, w), np.float32), d.get("stuff", "leather"), wrap=False)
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
        self.add(P, N, U, W, self.face_out(P, N, tris), Tan)
        self.log[name] = len(tris)

    def rod(self, d, name):
        """Un tubo entre dos puntos (aljaba, flechas, rollos): line [[x, y, z, medio ancho]…], pintado con una franja del dibujo: look [[x, y, medio ancho]…]."""
        S = self.S
        line = np.array(d["line"], np.float64)
        at = np.array([self.place(q[:3]) for q in line])
        n, sides = len(line), d.get("sides", 12)
        way = at[-1] - at[0]; way /= np.linalg.norm(way)
        ref = np.array([1.0, 0, 0]) if abs(way[0]) < 0.8 else np.array([0, 0, 1.0])
        e1 = np.cross(way, ref); e1 /= np.linalg.norm(e1); e2 = np.cross(way, e1)
        flat = d.get("flat", 1.0)
        look = np.array(d["look"], np.float64)
        run = np.concatenate([[0], np.cumsum(np.hypot(*np.diff(look[:, :2], axis=0).T))]); run /= run[-1]
        h, w = d.get("texels", [int(np.hypot(*(look[-1, :2] - look[0, :2])) * 2.6), int(look[:, 2].max() * 7)])
        g, k = np.meshgrid(np.linspace(0, 1, w), np.linspace(0, 1, h))
        cx, cy, half = [np.interp(k, run, look[:, i]) for i in range(3)]
        ax = look[-1, :2] - look[0, :2]; ax /= np.linalg.norm(ax)
        swing = np.sin(g * 2 * np.pi) * 0.92 * half
        img = S.look(cx - ax[1] * swing, cy + ax[0] * swing, True) * d.get("light", 1.0)
        x, y, w, h = self.put(img, np.ones((h, w), np.float32), d.get("stuff", "leather"), wrap=False)
        long = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(at, axis=0), axis=1))]); long /= long[-1]
        P, N, U, tris = [], [], [], []
        for i in range(n):
            for j in range(sides + 1):
                a = 2 * np.pi * j / sides
                m = e1 * np.cos(a) * d.get("deep", 1.0) + e2 * np.sin(a) * flat  # `deep`: aplastado de delante atrás (una tira de tela).
                P.append(at[i] + m * line[i, 3] * S.s); N.append(m / np.linalg.norm(m))
                U.append([(x + w * j / sides) / SIZE, (y + h * long[i]) / SIZE])
        for i in range(n - 1):
            for j in range(sides):
                a = i * (sides + 1) + j
                tris += [[a, a + 1, a + sides + 2], [a, a + sides + 2, a + sides + 1]]
        tris = self.face_out(P, N, tris)
        for end, out in ((0, -way), (n - 1, way)):  # Las tapas; la boca de una aljaba, oscura y algo hundida.
            if not d.get("caps", True): continue
            b = len(P); dark = d.get("mouth") and end == 0
            if dark:
                ink = np.full((24, 24, 3), 26, np.float32); mx, my, mw, mh = self.put(ink, np.ones((24, 24), np.float32), "leather", wrap=False, strength=0)
            ring = [at[end] + (P[end * (sides + 1) + j] - at[end]) * (0.86 if dark else 1.0) + (way * 6 * S.s if dark else 0) for j in range(sides)]
            for q in ring + [at[end] + (way * 6 * S.s if dark else 0)]:
                P.append(q); N.append(out)
                U.append([(mx + 12) / SIZE, (my + 12) / SIZE] if dark else [(x + w * 0.5) / SIZE, (y + h * (0.03 if end == 0 else 0.97)) / SIZE])
            tris += self.face_out(P, N, [[b + j, b + (j + 1) % sides, b + sides] for j in range(sides)])
        weights = d["weights"] if isinstance(d["weights"], dict) else None
        self.add(P, N, U, [weights or self.weigh(d["weights"], q) for q in P], tris)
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

    def links(self, part, d, name):
        """Cadena de placas alrededor de una pieza: path [[grados, y]], cada placa con su bisel, y un alambre que las une."""
        S = self.S
        path = np.array(d["path"], np.float64)
        many, half, thick = d["count"], np.array(d["plate"][:2]) / 2 * S.s, d["plate"][2] * S.s
        def spot(deg, yy):
            a, lo, hi = np.radians(deg), 0.0, 1.0
            for _ in range(24):
                m = (lo + hi) / 2
                if part.height(np.array(a), np.array(m)) < yy: lo = m
                else: hi = m
            return part.metres(np.array(a), np.array(lo)), part.normal(np.array(a), np.array(lo))
        fine = np.linspace(path[0, 0], path[-1, 0], 400)
        trail = np.array([spot(g, np.interp(g, path[:, 0], path[:, 1]))[0] for g in fine])
        run = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(trail, axis=0), axis=1))])
        metal = np.tile(np.array(d["metal"], np.float32), (24, 24, 1)) * np.linspace(1.12, 0.72, 24)[:, None, None].astype(np.float32)
        x, y, w, h = self.put(metal, np.ones((24, 24), np.float32), "metal", wrap=False, strength=0.0)
        def box(p, ahead, n, hw, hh, tk, face):
            side = np.cross(n, ahead)
            base = [(-1, -1), (1, -1), (1, 1), (-1, 1)]
            P, N, U = [], [], []
            for k, (grow, lift) in enumerate(((1.0, 0.0), (0.78, 1.0))):
                for u, v in base:
                    P.append(p + ahead * u * hw * grow + side * v * hh * grow + n * tk * lift)
                    m = n * (0.35 + lift) + (ahead * u + side * v) * 0.6
                    N.append(m / np.linalg.norm(m)); U.append([(x + 12) / SIZE, (y + (4 if lift else 18)) / SIZE])
            T = [[4, 5, 6], [4, 6, 7]] + [q for i in range(4) for q in ([i, (i + 1) % 4, 4 + (i + 1) % 4], [i, 4 + (i + 1) % 4, 4 + i])]
            W = [self.weigh(d.get("weights", "trunk"), p)] * 8
            self.add(P, N, U, W, self.face_out(P, N, T))
            self.log[name] = self.log.get(name, 0) + len(T)
        for i in range(many):
            for wire in (False, True):
                r = run[-1] * (i + (0.5 if wire else 0.0)) / (many - (0 if d.get("closed", True) else 1))
                if r > run[-1]: continue
                g = np.interp(r, run, fine)
                if any(abs((g - q[0] + 180) % 360 - 180) < q[1] for q in d.get("skip", [])): continue
                p, n = spot(g, np.interp(g, path[:, 0], path[:, 1])); q, _ = spot(g + 1, np.interp(g + 1, path[:, 0], path[:, 1]))
                ahead = q - p; ahead -= n * ahead.dot(n); ahead /= np.linalg.norm(ahead)
                gap = run[-1] / many / 2
                box(p + n * thick * (0.25 if wire else 0.1), ahead, n, gap if wire else half[0], half[1] * 0.28 if wire else half[1], thick * (0.45 if wire else 1.0), not wire)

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
        """Cabo de tela con su bajo deshilachado: se recorta con la silueta del dibujo de espaldas. z: de dónde sale, en el perfil."""
        S = self.S
        y0, y1, rows = d["y"][0], d["y"][1], d.get("rows", 10)
        x0, x1 = d["x"]
        k = 3
        gx, gy = np.meshgrid(np.linspace(x0, x1, int((x1 - x0) * k)), np.linspace(y0, y1, int((y1 - y0) * k)))
        img = S.look(gx, gy, d.get("whole", False))
        keep = np.zeros(img.shape[:2], np.uint8)
        cv2.fillPoly(keep, [np.int32((np.array(d["outline"], float) - [x0, y0]) * k)], 1)
        soft = cv2.erode(keep, np.ones((5, 5), np.uint8))
        img = cv2.inpaint(np.clip(img, 0, 255).astype(np.uint8), 1 - soft, 4, cv2.INPAINT_TELEA).astype(np.float32)
        x, y, w, h = self.put(img, keep.astype(np.float32), "cloth", wrap=False)
        # Cuelga suelto (RibbonTail): aquí solo queda su dibujo, de dónde sale y cuánto mide.
        x_top = np.mean([q[0] for q in d["outline"] if q[1] < y0 + 14] or [(x0 + x1) / 2])
        self.tails.append({"uv": [round(v / SIZE, 5) for v in (x, y, w, h)], "at": [round(float(v), 4) for v in self.place([self.c["front_x"] - ((x0 + x1) / 2 - self.c["back_x"]), y0 + d.get("drop", 5), d["z"]])],
                           "wide": round((x1 - x0) * S.s, 4), "long": round((y1 - y0) * S.s, 4), "bone": d.get("bone", "Spine2"), "hip": d.get("hip", 0.17), "curve": d.get("curve", 0.015)})

    def boot(self, d, name, way):
        """El pie: cortes del talón a la punta. d: filas [z del perfil, y de arriba, medio ancho en px]; centre: el eje, [z, x]."""
        S = self.S
        rows = np.array(d["rows"], np.float64)
        cols = 14
        line = np.array(d["centre"], np.float64)  # [z, x] del eje del pie, del talón a la punta: el pie no es recto.
        middle = lambda z: np.interp(z, line[:, 0], line[:, 1])
        P, N, U, W, tris = [], [], [], [], []
        k = 3
        unit = 0.003175 / S.s  # Píxeles por cada píxel de la lámina de Kael.
        ball = rows[0, 0] + (rows[-1, 0] - rows[0, 0]) * 0.72
        run = np.concatenate([[0], np.cumsum(np.sqrt(np.diff(rows[:, 0]) ** 2 + np.diff(rows[:, 1]) ** 2 * 0.6 + np.diff(rows[:, 2]) ** 2))])
        zs = np.interp(np.linspace(0, run[-1], int(run[-1] * k)), run, rows[:, 0])
        # Pintura: alrededor del corte (suela, costado, empeine, costado).
        h, w = len(zs), 168
        def point(z, a):
            top, half = np.interp(z, rows[:, 0], rows[:, 1]), np.interp(z, rows[:, 0], rows[:, 2])
            xc = middle(z)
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
        x_mid = middle(Z)
        up_y = np.interp(Z, d["top_view"][0], d["top_view"][1])
        front = S.look(x_mid + (X - x_mid) * 0.8, up_y)
        img = side * (1 - top_w[..., None]) + front * top_w[..., None]
        heel = 1 - smooth(rows[0, 0] + 2 * unit, rows[0, 0] + 18 * unit, Z)  # El talón, con el dibujo de espaldas.
        behind = S.look(self.c["back_x"] + self.c["front_x"] - (x_mid + (X - x_mid) * 0.85), np.clip(Y, d["sole"] - 31 * unit, d["sole"] - 6 * unit))
        img = img * (1 - heel[..., None]) + behind * heel[..., None]
        under = smooth(-0.75, -0.95, np.cos(A))[..., None]
        img = img * (1 - under * 0.55)
        x, y, w, h = self.put(img, np.ones((h, w), np.float32), "leather")
        many = len(rows)
        s = way
        low = d["sole"]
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
                t = float(smooth(ball - 6, ball + 6, rows[r, 0]))
                g = float(smooth(low - 19 * unit, low - 39 * unit, float(qy))) * 0.45
                w0 = {name_foot: 1 - t, toe: t}
                W.append(self.mix(w0, {shin: 1.0}, g))
        for i, p in enumerate(P):  # Hacia fuera, medido desde el centro de su propio corte.
            z, top = rows[i // (cols + 1), :2]
            heart = self.place([float(middle(z)), (top + d["sole"]) / 2, z])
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
                heart = c0
                if self.c.get("fine"):  # Cada gajo, con la pintura de su propio borde: sin un parche en la puntera.
                    heart = len(P); P.append(P[c0]); N.append(N[c0]); W.append(W[c0]); U.append([(U[a][0] + U[a + 1][0]) / 2, U[a][1]])
                tris.append([heart, a + 1, a] if f > 0 else [heart, a, a + 1])
        self.add(P, N, U, W, tris)
        self.log[name] = len(tris)
        self.sole(d, name, rows, middle, unit, ball, name_foot, toe)

    def sole(self, d, name, rows, middle, unit, ball, foot, toe):
        """La suela: sigue el contorno del pie y asoma un poco; el tacón pisa, el puente no, y la punta sube."""
        S, low = self.S, d["sole"]
        thick, out = d.get("thick", 5.5) * unit, d.get("welt", 1.5) * unit
        a, b = rows[0, 0] - out * 0.6, rows[-1, 0] + out
        wide = lambda z: np.interp(z, rows[:, 0], rows[:, 2]) + out
        q = (1 - np.cos(np.linspace(0, np.pi, 13))) / 2
        zs = a + (b - a) * q
        half = np.array([wide(z) for z in zs]) * np.clip(np.sin(np.pi * np.clip(q, 0.02, 0.98)) * 2.6, 0, 1) ** 0.5
        if self.c.get("fine"):  # Un cerco parejo alrededor del pie, también en la puntera y en el talón.
            z0, z1, more = rows[0, 0], rows[-1, 0], out * 1.6
            a, b = z0 - more, z1 + more
            zs = np.concatenate([[a, z0 - more * 0.4], np.linspace(z0 + unit, z1 - unit, 13), [z1 + more * 0.4, b]])
            half = np.array([wide(z) for z in zs]); half[[0, -1]] *= 0.72; half[[1, -2]] *= 0.94
        ring = [(middle(z) - h, z) for z, h in zip(zs, half)] + [(middle(z) + h, z) for z, h in list(zip(zs, half))[::-1]]
        long = np.concatenate([[0], np.cumsum([np.hypot(ring[i + 1][0] - ring[i][0], ring[i + 1][1] - ring[i][1]) for i in range(len(ring) - 1)])])
        w, h = int(long[-1] * 2.4), 20
        zz = np.interp(np.linspace(0, long[-1], w), long, [r[1] for r in ring])
        gx, gy = np.meshgrid(np.clip(zz, a + 5 * unit, b - 9 * unit), np.linspace(*d.get("sole_look", [low - thick * 0.9, low - 1.4 * unit]), h))
        img = S.look(gx, gy) * np.linspace(0.85, 0.5, h)[:, None, None]
        if self.c.get("fine"):  # Suela de cuero de un solo tono, con su canto gastado: el dibujo aquí trae la sombra del suelo.
            tone = np.median(img[4:h // 2, w // 8:-w // 8].reshape(-1, 3), axis=0); g = np.linspace(0, 1, h)[:, None, None]
            wear = cv2.GaussianBlur(np.random.default_rng(9).normal(0, 1, (h, w)).astype(np.float32), (0, 0), 3) * 3
            img = np.tile(tone, (h, w, 1)) * (1.15 - 0.55 * g + 0.22 * np.exp(-((g - 0.12) / 0.09) ** 2)) * (1 + 0.10 * wear)[..., None]
        x, y, w, h = self.put(img.astype(np.float32), np.ones((h, w), np.float32), "leather", wrap=False)
        def under(z):
            t = (z - a) / (b - a)
            arch = float(smooth(0.27, 0.32, t) * (1 - smooth(0.42, 0.62, t))) * 2.0 * unit
            return low - arch - float(smooth(0.86, 1.0, t)) * 1.6 * unit
        P, N, U, W, tris = [], [], [], [], []
        many = len(ring)
        for i, (rx, rz) in enumerate(ring):
            p0, p1 = ring[(i - 1) % many], ring[(i + 1) % many]
            n = np.array([-(p1[1] - p0[1]), 0.0, p1[0] - p0[0]]); n /= np.linalg.norm(n) + 1e-9
            if np.dot(n, [rx - middle(rz), 0, rz - (a + b) / 2]) < 0: n = -n
            t = float(smooth(ball - 6, ball + 6, rz))
            for k, yy in enumerate((low - thick, under(rz))):
                P.append(self.place([rx - n[0] * (0.7 * unit if k == 0 else 0), yy, rz])); N.append((n + [0, 0.35 if k == 0 else -0.1, 0]) / np.linalg.norm(n + [0, 0.35 if k == 0 else -0.1, 0]))
                U.append([(x + long[i] / long[-1] * w) / SIZE, (y + (0.05 + 0.9 * k) * h) / SIZE]); W.append({foot: 1 - t, toe: t})
        for i in range(many):
            a0, b0 = i * 2, ((i + 1) % many) * 2
            tris += [[a0, a0 + 1, b0 + 1], [a0, b0 + 1, b0]]
        c = len(P)
        for i in range(many):
            P.append(P[i * 2 + 1]); N.append(np.array([0, -1.0, 0])); W.append(W[i * 2 + 1])
            U.append([(x + long[i] / long[-1] * w) / SIZE, (y + 0.97 * h) / SIZE])
        if self.c.get("fine"):  # El cerco: cierra la rendija entre la suela y el cuero.
            q0 = len(P); mid_z = (a + b) / 2
            for i, (rx, rz) in enumerate(ring):
                for k in (0, 1):
                    f = 1.0 if k == 0 else 0.72
                    P.append(P[i * 2] if k == 0 else self.place([middle(rz) + (rx - middle(rz)) * f, low - thick - 0.6 * unit, mid_z + (rz - mid_z) * 0.93])); N.append(np.array([0, 1.0, 0])); W.append(W[i * 2])
                    U.append([(x + long[i] / long[-1] * w) / SIZE, (y + (0.05 + 0.1 * k) * h) / SIZE])
            for i in range(many):
                a0, b0 = q0 + i * 2, q0 + ((i + 1) % many) * 2
                tris += [[a0, a0 + 1, b0 + 1], [a0, b0 + 1, b0]]
        for i in range(len(zs) - 1):
            l0, l1, r0, r1 = c + i, c + i + 1, c + many - 1 - i, c + many - 2 - i
            tris += [[l0, l1, r1], [l0, r1, r0]]
        self.add(P, N, U, W, self.face_out(P, N, tris))
        self.log[name + " suela"] = len(tris)

    def hand(self, side, paint):
        """La mano cerrada sobre un mango (GRIP: por dónde pasa y hacia dónde va) y, en `relax`, suelta."""
        s = 1.0 if side == "Left" else -1.0
        c, tip = self.joint[side + "Hand"], self.joint[side + "Tip"]
        big, bony = self.c.get("hand_size", 1.0), self.c.get("hand_thick", 1.0)
        out = (tip - c) / np.linalg.norm(tip - c)
        front = np.array([0, 0, 1.0]); front -= out * front.dot(out); front /= np.linalg.norm(front)
        up = np.cross(front, out) * s  # Hacia el dorso (fuera)
        if up[0] * s < 0: up = -up
        x, y, w, h = paint
        on = {side + "Hand": 1.0}
        many = 0
        at = lambda a, f, u: c + (out * a + front * f + up * u) * big
        along = out * np.cos(GRIP["turn"]) + front * np.sin(GRIP["turn"])  # El mango, del pomo a la guarda.
        ahead = out - along * out.dot(along); ahead /= np.linalg.norm(ahead)
        middle = at(GRIP["at"][0], GRIP["at"][1], -GRIP["at"][2])
        wheel = lambda t, a, r: middle + along * t + ahead * r * np.cos(a) + up * r * np.sin(a)
        def uv(p):
            q = (p - c) / big
            return [(x + np.clip(0.5 + q.dot(front) / 0.13, 0.02, 0.98) * w) / SIZE, (y + np.clip((q.dot(out) + 0.03) / 0.225, 0.01, 0.99) * h) / SIZE]
        def rings(path, wide, thick, ref, sides):
            path = [np.array(p) for p in path]
            P, N = [], []
            for r, p in enumerate(path):
                d = path[min(r + 1, len(path) - 1)] - path[max(r - 1, 0)]
                d /= np.linalg.norm(d)
                b = np.cross(d, ref); b /= np.linalg.norm(b)   # a lo grueso
                f = np.cross(b, d); f /= np.linalg.norm(f)      # a lo ancho
                for i in range(sides):
                    a = 2 * np.pi * (i + 0.5) / sides
                    P.append(p + (f * np.cos(a) * wide[r] + b * np.sin(a) * thick[r]) * big)
                    n = f * np.cos(a) / wide[r] + b * np.sin(a) / thick[r]
                    N.append(n / np.linalg.norm(n))
            d = path[-1] - path[-2]; d /= np.linalg.norm(d)
            P.append(path[-1] + d * thick[-1] * 0.75 * big); N.append(d)
            return P, N
        def tube(path, wide, thick, ref, sides, flat, easy=None, easy_ref=None):
            nonlocal many
            wide, thick = [v * bony for v in wide], [v * bony for v in thick]
            P, N = rings(path, wide, thick, ref, sides)
            Q, M = rings(easy, wide, thick, easy_ref if easy_ref is not None else ref, sides) if easy is not None else (P, N)
            R, _ = rings(flat, wide, thick, front, sides) if flat is not None else (P, N)
            T = []
            for r in range(len(path) - 1):
                for i in range(sides):
                    a, b = r * sides + i, r * sides + (i + 1) % sides
                    T += [[a, b, b + sides], [a, b + sides, a + sides]]
            e, k = len(P) - 1, (len(path) - 1) * sides
            T += [[e, k + i, k + (i + 1) % sides] for i in range(sides)]
            base = self.add(P, N, [uv(q) for q in R], [on] * len(P), self.face_out(P, N, T))
            for i, (p, q) in enumerate(zip(P, Q)):
                if easy is not None:
                    self.relax[base + i] = np.concatenate([q - p, M[i]])
            many += len(T)
            if easy is not None and self.c.get("fine"):  # La uña: una placa curva sobre la última falange, hacia el dorso.
                def plate(way, ref):
                    way = [np.array(q) for q in way]; d = way[-1] - way[-2]; long = np.linalg.norm(d); d /= long
                    b = np.cross(d, ref); b /= np.linalg.norm(b); f = np.cross(b, d); f /= np.linalg.norm(f)
                    if way is not path and b.dot(up) < 0 or way is path and np.dot(b, way[-1] - nail_from) < 0: b = -b
                    f = np.cross(b, d)
                    pts, nor = [], []
                    for v, grow in ((0.34, 0.78), (0.72, 0.86), (1.12, 0.60)):
                        for u in (-0.62, 0.0, 0.62):
                            k = min(max(v, 0), 1); wd, th = wide[-2] * (1 - k) + wide[-1] * k, thick[-2] * (1 - k) + thick[-1] * k
                            pts.append(way[-2] + d * long * v + (f * u * wd * grow * 1.25 + b * (np.sqrt(1 - u * u * 0.72) * th + 0.0007 - max(v - 1, 0) * th * 1.2)) * big)
                            n = b + f * u * 0.7; nor.append(n / np.linalg.norm(n))
                    return pts, nor
                A, An = plate(path, ref); E, En = plate(easy, easy_ref if easy_ref is not None else ref)
                TT = [[3 * a + b, 3 * a + b + 1, 3 * a + b + 4] for a in (0, 1) for b in (0, 1)] + [[3 * a + b, 3 * a + b + 4, 3 * a + b + 3] for a in (0, 1) for b in (0, 1)]
                nx, ny, nw, nh = self.nail
                base = self.add(A, An, [[(nx + nw * (0.15 + 0.35 * (i % 3))) / SIZE, (ny + nh * (0.1 + 0.4 * (i // 3))) / SIZE] for i in range(9)], [on] * 9, self.face_out(A, An, TT))
                for i in range(9): self.relax[base + i] = np.concatenate([np.array(E[i]) - A[i], En[i]])
                many += 8
        nail_from = middle  # Con el puño cerrado, las uñas miran hacia fuera del mango.
        tube([at(-0.014, 0.0, 0.0), at(0.010, 0.001, 0.001), at(0.034, 0.003, 0.0025), at(0.060, 0.002, 0.002), at(0.080, 0.0, -0.001), at(0.090, -0.001, -0.004)],
             [0.0262, 0.0300, 0.0385, 0.0415, 0.0410, 0.0375], [0.0215, 0.0200, 0.0205, 0.0185, 0.0160, 0.0120], front, 10, None)
        for f in range(4):  # Índice, corazón, anular y meñique
            q = 0.0305 - 0.0203 * f
            long, thick = [0.93, 1.0, 0.95, 0.76][f], [0.0097, 0.0101, 0.0097, 0.0085][f]
            bones = [0.043 * long * big, 0.026 * long * big, 0.020 * long * big]
            root = at(0.082 - 0.004 * abs(f - 1), q, -0.003)
            rel = root - middle
            t = rel.dot(along)
            a0, r0 = np.arctan2(rel.dot(up), rel.dot(ahead)), np.hypot(rel.dot(up), rel.dot(ahead))
            r1 = (GRIP["radius"] + thick * bony * 0.92 * big)
            turns, radii = [0.0], [r0]
            for b, cut in zip(bones, (0.5, 0.5, 1.0)):
                for _ in range(2 if cut < 1 else 1):
                    radii.append(r1 + (r0 - r1) * max(0.0, 1 - sum((1,) * len(turns)) / 2.0))
                    turns.append(turns[-1] + b * cut / ((radii[-1] + radii[-2]) / 2))
            path = [wheel(t, a0 - v, r) for v, r in zip(turns, radii)]
            curl = [0.10, 0.16, 0.22, 0.28][f]  # Suelta, cada dedo se dobla un poco más que el anterior.
            easy, p, bend = [root], root, curl * 0.6
            fan = (1.2 - f) * 0.05
            for b, more in zip(bones, (0.0, curl * 1.5, curl * 1.3)):
                bend += more
                d = out * np.cos(bend) - up * np.sin(bend) + front * fan
                for _ in range(2 if more != curl * 1.3 else 1):
                    p = p + d / np.linalg.norm(d) * b * (0.5 if more != curl * 1.3 else 1.0)
                    easy.append(p)
            span = [0.0, 0.5, 1.0, 1.0, 1.0, 1.0]
            flat = [root + out * v for v in np.cumsum([0, bones[0] / 2, bones[0] / 2, bones[1] / 2, bones[1] / 2, bones[2]])]
            tube(path, [thick * v for v in (1.04, .97, 1.06, .94, .99, .72)], [thick * v for v in (1.05, .95, 1.05, .91, .95, .66)], along, 7, flat, easy, front)
        t1 = (at(0.078, 0.0305, -0.003) - middle).dot(along)
        path = [at(0.008, 0.014, -0.004), at(0.030, 0.034, -0.012), wheel(t1 + 0.012 * big, np.radians(158), 0.034 * big), wheel(t1 + 0.013 * big, np.radians(200), 0.031 * big), wheel(t1 + 0.008 * big, np.radians(246), 0.031 * big)]
        easy = [at(0.008, 0.014, -0.004), at(0.032, 0.033, -0.010), at(0.056, 0.043, -0.016), at(0.077, 0.045, -0.024), at(0.094, 0.043, -0.030)]
        flat = [at(0.008, 0.014, 0), at(0.032, 0.033, 0), at(0.056, 0.043, 0), at(0.077, 0.045, 0), at(0.094, 0.043, 0)]
        tube(path, [0.0135, 0.0155, 0.0122, 0.0112, 0.0082], [0.0145, 0.0150, 0.0114, 0.0100, 0.0070], up, 8, flat, easy, up)
        self.log["mano " + side] = many

    def hand_paint(self, v, clear=None):
        """El dorso de la mano, visto en el perfil: v = [muñeca x, y, punta x, y, ancho en px]."""
        a, b = np.array(v[:2], float), np.array(v[2:4], float)
        d = b - a
        n = np.array([-d[1], d[0]]) / np.linalg.norm(d)  # hacia la izquierda del dibujo
        w, h = 150, 260
        gx, gy = np.meshgrid(np.linspace(-0.5, 0.5, w), np.linspace(-30 / 195, 1.0, h))
        X = a[0] + d[0] * gy - n[0] * gx * v[4]; Y = a[1] + d[1] * gy - n[1] * gx * v[4]
        img = self.S.look(X, Y, True)
        # Lo que no es mano ni venda (la falda de detrás) se cambia por lo que hay a su lado, dentro de la mano.
        lum = img.max(2)
        good = (cv2.GaussianBlur(lum, (0, 0), 2) > v[5]).astype(np.uint8)
        good = cv2.erode(good, np.ones((5, 5), np.uint8))
        if clear:  # El anillo, solo en una mano: [x0, y0, x1, y1]
            good[(X > clear[0]) & (X < clear[2]) & (Y > clear[1]) & (Y < clear[3])] = 0
        if self.c.get("fine"):  # Piel limpia: el tono del dibujo, sin las sombras de entre los dedos; el dorso conserva sus venas y nudillos.
            glove = self.c.get("glove")  # Vendas o mitones: [dónde acaban, piel]. Hasta ahí, su dibujo; de ahí a la punta, dedos.
            if glove:
                cloth = cv2.inpaint(np.clip(img, 0, 255).astype(np.uint8), (1 - good).astype(np.uint8), 5, cv2.INPAINT_TELEA).astype(np.float32)
                img = np.tile(np.array(glove[1], np.float32), (h, w, 1)); good = np.ones_like(good)
            tone = np.median(img[(good == 1) & (gy < 0.5)], axis=0)
            ok = good * (np.abs(img - tone).max(-1) < 46)
            broad = cv2.GaussianBlur(img * ok[..., None], (0, 0), 16) / np.maximum(cv2.GaussianBlur(ok.astype(np.float32), (0, 0), 16), 1e-3)[..., None]
            broad = tone + (broad - tone) * 0.6
            keep = cv2.GaussianBlur(cv2.erode(ok.astype(np.uint8), np.ones((9, 9), np.uint8)).astype(np.float32), (0, 0), 4) * (1 - smooth(0.36, 0.5, gy)) * smooth(0.0, 0.08, gy) * (1 - smooth(0.26, 0.4, np.abs(gx)))
            veins = np.clip(img - cv2.GaussianBlur(img, (0, 0), 9), -16, 16)
            pores = cv2.GaussianBlur(np.random.default_rng(3).normal(0, 1, (h, w)).astype(np.float32), (0, 0), 0.9)
            out = (broad + veins * keep[..., None]) * (1 + 0.05 * pores)[..., None]
            rosy = np.maximum(np.exp(-((gy - 0.42) / 0.05) ** 2), smooth(0.8, 1.0, gy)) * 0.4  # Nudillos y yemas, con más sangre.
            crease = sum(np.exp(-((gy - q) / 0.006) ** 2) for q in (0.60, 0.615, 0.785, 0.80)) * 0.10  # Los pliegues de los dedos.
            out = out * (1 - rosy[..., None] * np.array([0.10, 0.09, 0.0])) * (1 - crease - 0.16 * (1 - smooth(-0.12, 0.04, gy)))[..., None]
            ring = self.c.get("ring")
            if ring and not clear:  # El anillo, en su mano, tal cual es en la lámina.
                cx, cy, rx, ry = (ring[0] + ring[2]) / 2, (ring[1] + ring[3]) / 2, (ring[2] - ring[0]) / 2, (ring[3] - ring[1]) / 2
                k = 1 - smooth(0.72, 1.0, np.hypot((X - cx) / rx, (Y - cy) / ry))
                out = out * (1 - k[..., None]) + img * k[..., None]
            if glove:
                side = np.roll(cloth[:, ::-1], 0, 1)
                cloth = np.where((gx > 0.28)[..., None], side, cloth)  # El pulgar no repite el dibujo del dorso.
                hem = glove[0] + 0.012 * np.sin(gx * 21)
                edge = np.exp(-((gy - hem - 0.012) / 0.014) ** 2) * 0.35  # La sombra del borde.
                on = ((1 - smooth(-0.008, 0.008, gy - hem)) * (1 - (gx > 0.325) * smooth(0.392, 0.408, gy)))[..., None]
                out = cloth * on + out * (1 - edge[..., None]) * (1 - on)
            return self.put(out.astype(np.float32), np.ones((h, w), np.float32), "skin", wrap=False, strength=0.8)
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
                "relax": {"at": list(self.relax), "move": r([v[:3] for v in self.relax.values()], 10000), "turn": r([v[3:] for v in self.relax.values()], 1000)}, "tails": self.tails,
                "hand_size": self.c.get("hand_size", 1.0), "head": self.c["head"]}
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
    if c.get("cape"): cape(who, sheet, c["cape"])


def build(who, c, sheet, plan):
    c = dict(c)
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
    for name, d in c.get("links", {}).items():
        b.links(parts[d["on"]], d, name)
    for name, d in c.get("rods", {}).items():
        b.rod(d, name)
    for name, d in c.get("tails", {}).items():
        b.tail(d, name)
    for name, d in c["boots"].items():
        b.boot(d, name, 1 if name.endswith("l") else -1)
    if "eye" in c["head"]:  # Con la melena esculpida, la cara se cuadra por los ojos y la boca.
        face = json.load(open(f"{ROOT}/game/assets/faces/{who}.json")); h = c["head"]
        q = np.array(face["points"]).reshape(-1, 3)[:face.get("head_points")]
        unit = (h["mouth"] - h["eye"]) * sheet.s / (face["eye"] - face["mouth"]); head = b.joint["Head"]
        c["head"] = {"tall": round(unit * (q[:, 1].max() - q[q[:, 2] > 0.05][:, 1].min()), 4), "drop": round(head[1] - ((sheet.ground - h["eye"]) * sheet.s - face["eye"] * unit), 4),
                     "front": round((h["nose"] - c["side_z"]) * sheet.s - face["nose"] * unit - head[2], 4)}
        print("cabeza", c["head"])
    if "top" in c["head"]:  # La cabeza, a la altura y al fondo que tiene en la lámina: coronilla, barbilla y nariz, en píxeles.
        face = json.load(open(f"{ROOT}/game/assets/faces/{who}.json"))
        q = np.array(face["points"]).reshape(-1, 3)[:face.get("head_points")]
        h, chin = c["head"], q[q[:, 2] > 0.05][:, 1].min()
        unit = (h["chin"] - h["top"]) * sheet.s / (q[:, 1].max() - chin)
        head = b.joint["Head"]
        c["head"] = {"tall": round(unit * (q[:, 1].max() - chin), 4), "drop": round(head[1] - ((sheet.ground - h["top"]) * sheet.s - q[:, 1].max() * unit), 4),
                     "front": round((h["nose"] - c["side_z"]) * sheet.s - q[:, 2].max() * unit - head[2], 4)}
        print("cabeza", c["head"])
    paint = b.hand_paint(c["hand"])
    if c.get("fine"):
        tone = np.median(b.atlas[paint[1] + 90:paint[1] + 130, paint[0] + 50:paint[0] + 100].reshape(-1, 3), axis=0)
        if c.get("glove"): tone = np.array(c["glove"][1], float)
        g = np.linspace(0, 1, 24)[:, None, None]
        b.nail = b.put((np.tile(tone, (24, 24, 1)) * (1.10 + 0.10 * smooth(0.62, 0.7, g))).astype(np.float32), np.ones((24, 24), np.float32), "metal", wrap=False, strength=0.0)
    for side in ("Left", "Right"):
        b.hand(side, b.hand_paint(c["hand"], c["ring"]) if side == "Left" and c.get("ring") else paint)
    return b



def cape(who, sheet, d):
    """La tela de la capa que se mueve (RibbonTail): medio paño limpio de la vista de espaldas, y el otro medio en espejo."""
    w, h = 512, 512
    g, k = np.meshgrid(np.linspace(-1, 1, w), np.linspace(0, 1, h))
    x0, x1 = d["x"]; y = d["y"][0] + k * (d["y"][1] - d["y"][0]); clean = d["clean"]
    y = np.where(y < clean, pingpong(y, clean, d["y"][1] - 14), y)
    img = sheet.look(x0 + np.abs(g) * (x1 - x0), y, False)
    cv2.imwrite(f"{ROOT}/game/assets/sculpts/{who}_cape.png", np.dstack([np.clip(img, 0, 255), np.full((h, w), 255.0)]).astype(np.uint8))


if __name__ == "__main__":
    for one in sys.argv[1:]:
        main(one)
