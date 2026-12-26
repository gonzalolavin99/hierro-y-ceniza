#!/usr/bin/env python3
"""El pelo en mechones de verdad (docs/24, segunda fase): cada mechón es una teja curva que nace en la raya o en la frente, sigue el
bulto del peinado de la lámina, ondula y acaba en punta. Las hebras se pintan con los colores del pelo de la lámina A.
Lleva huesos propios colgados de la cabeza (`chains`), que HairRig mueve con el SpringBoneSimulator3D del motor.

Uso: python3 tools/gen_hair.py lira varga      (antes, gen_face.py y gen_sculpt.py)
Lee  tools/hair/<quien>.json, la lámina A y el volumen del peinado; deja game/assets/hair/<quien>.json, .png y _n.png
"""
import json, os, sys
import cv2
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gen_sculpt as gs

ROOT = gs.ROOT
W, H, LANES = 1024, 1024, 8  # La lámina de pintura: ocho calles de hebras (raíz arriba, punta abajo).
smooth = gs.smooth


def strands(who, c, rng):
    """Las calles de hebras. Devuelve color (con las puntas recortadas) y relieve."""
    im = cv2.imread(f"{ROOT}/docs/estilo/referencias/{who}_a.jpg")
    pix = np.concatenate([im[y:y + h, x:x + w].reshape(-1, 3) for x, y, w, h in c["colour_from"]]).astype(np.float32)
    lum = pix.mean(1); pix = pix[np.argsort(lum)]
    ramp = np.array([pix[int(q * (len(pix) - 1)) - (40 if q > .5 else 0):][:400].mean(0) for q in np.linspace(0.04, 0.95, 32)])
    other = {}  # Calles de otro color (canas): {"6": [recortes]}.
    for lanes, boxes in c.get("ramps", {}).items():
        q = np.concatenate([im[y:y + h, x:x + w].reshape(-1, 3) for x, y, w, h in boxes]).astype(np.float32); q = q[np.argsort(q.mean(1))]
        many = max(len(q) // 30, 1)
        for n in lanes.split(","): other[int(n)] = np.array([q[min(int(v * (len(q) - 1)), len(q) - many):][:many].mean(0) for v in np.linspace(0.04, 0.95, 32)])
    ramp = ramp.mean(1, keepdims=True) + (ramp - ramp.mean(1, keepdims=True)) * c.get("warm", 1.0)
    w = W // LANES
    img, high, alpha = np.zeros((H, W, 3), np.float32), np.zeros((H, W), np.float32), np.ones((H, W), np.float32)
    yy = np.linspace(0, 1, H)[:, None]
    for n in range(LANES):
        xx = np.linspace(-1, 1, w)[None, :]
        # Hebras: ruido muy estirado, en tres gruesos, que se juntan un poco hacia la punta.
        def comb(count, wander):
            keys = rng.normal(0, 1, (6, count))
            along = np.linspace(0, 5, H)
            rows = np.stack([np.interp(along, range(6), keys[:, i]) for i in range(count)], 1)
            drift = np.interp(np.linspace(0, 5, H), range(6), rng.normal(0, wander, 6))[:, None]
            at = ((xx + drift) * 0.5 + 0.5) * (count - 1)
            at = np.clip(at, 0, count - 1.001); i = np.floor(at).astype(int); f = at - i; f = f * f * (3 - 2 * f)
            r = np.arange(H)[:, None]
            return rows[r, i] * (1 - f) + rows[r, np.minimum(i + 1, count - 1)] * f
        wide, mid, fine = comb(7, 0.05), comb(22, 0.04), comb(60, 0.03)
        h = 0.30 * wide + 0.62 * mid + 0.62 * fine
        round_ = np.sqrt(np.clip(1 - (xx * 0.96) ** 2, 0, 1))
        tone = 0.5 + 0.17 * h * c.get("contrast", 1.0) + 0.42 * (round_ - 0.72)
        tone = np.clip(tone + c.get("tone", 0.0), 0.02, 0.98) * 31
        i = np.floor(tone).astype(int); f = (tone - i)[..., None]
        paint = other.get(n, ramp)
        lane = paint[i] * (1 - f) + paint[np.minimum(i + 1, 31)] * f
        if n in c.get("burnt", {}).get("lanes", []):  # Las puntas chamuscadas.
            k = smooth(c["burnt"]["from"], c["burnt"]["from"] + 0.2, yy + 0.06 * fine)[..., None]
            lane = lane * (1 - k) + np.array(c["burnt"]["colour"], np.float32) * (0.75 + 0.35 * np.clip(tone / 31, 0, 1))[..., None] * k
        img[:, n * w:(n + 1) * w] = lane
        high[:, n * w:(n + 1) * w] = h * 0.5 + 1.4 * round_
        # La punta, deshilachada; y los cantos, con alguna hebra suelta.
        end = 1 - smooth(0.80, 1.0, yy) * (0.62 + 0.55 * np.clip(fine * 0.5 + 0.5, 0, 1))
        side = 0.985 - 0.05 * np.clip(comb(5, 0), 0, 2)
        alpha[:, n * w:(n + 1) * w] = np.where((np.abs(xx) < side) & (np.abs(xx) < end * 1.15 + 0.02) | (yy < 0.02), 1, 0)
    g = cv2.GaussianBlur(high, (0, 0), 0.8)
    nx, ny = -cv2.Sobel(g, cv2.CV_32F, 1, 0) * 0.55, cv2.Sobel(g, cv2.CV_32F, 0, 1) * 0.25
    bump = np.stack([nx, ny, np.ones_like(nx)], -1); bump /= np.linalg.norm(bump, axis=-1, keepdims=True)
    return img, alpha, bump


class Hair:
    def __init__(self, who):
        self.who = who
        self.c = json.load(open(f"{ROOT}/tools/hair/{who}.json"))
        self.sc = json.load(open(f"{ROOT}/tools/sculpt/{who}.json"))
        self.rng = np.random.default_rng(self.c.get("seed", 3))
        self.P, self.N, self.Tan, self.U, self.C, self.W, self.T = [], [], [], [], [], [], []
        self.chains, self.names = [], ["Head", "Neck", "Spine2"]

    # --- Huesos --------------------------------------------------------------------------------
    def chain(self, name, joints, end, **how):
        ids = []
        for i in range(len(joints)):
            self.names.append(f"Hair_{name}_{i}"); ids.append(len(self.names) - 1)
        self.chains.append({"name": f"Hair_{name}", "joints": [[round(float(v), 4) for v in p] for p in joints], "end": [round(float(v), 4) for v in end], **how})
        return ids

    @staticmethod
    def along(ids, at, t, soft):
        """Pesos a lo largo de una cadena: `at`, por dónde empieza cada hueso."""
        w = {0: 1.0}
        for i, b in zip(ids, at):
            k = float(smooth(b - soft, b + soft, t))
            if k > 0:
                w = {q: v * (1 - k) for q, v in w.items()}; w[i] = w.get(i, 0) + k
        return w

    @staticmethod
    def blend(a, b, k):
        out = {q: v * (1 - k) for q, v in a.items()}
        for q, v in b.items(): out[q] = out.get(q, 0) + v * k
        return out

    # --- Mechones ------------------------------------------------------------------------------
    def lock(self, path, out, wide, thick, weigh, lane, shade=1.0, cols=5, long=(0.0, 1.0), closed=False, tip=0.12, root=0.55, thin=None):
        """`path`: puntos; `out`: hacia fuera en cada uno; una teja (o un tubo, si `closed`) que se afina en la punta."""
        path, out = np.asarray(path, float), np.asarray(out, float)
        n = len(path)
        s = np.linspace(0, 1, n)
        way = np.gradient(path, axis=0); way /= np.linalg.norm(way, axis=1, keepdims=True) + 1e-9
        out = out - way * (out * way).sum(1, keepdims=True); out /= np.linalg.norm(out, axis=1, keepdims=True) + 1e-9
        side = np.cross(way, out)
        fat = np.interp(s, [0, 0.18, 0.6, 0.86, 1], [root, 1, 0.95, 0.6, tip])
        if thin: fat = np.interp(s, [0, 0.35, 0.7, 1], [root, 1, 0.75, tip])  # Un pelo fino: recto hasta la punta.
        base = len(self.P)
        many = cols + 1
        for r in range(n):
            for j in range(many):
                a = (j / cols * 2 * np.pi) if closed else (j / cols - 0.5) * np.pi * 1.06
                x, z = np.sin(a), np.cos(a)
                half, deep = wide / 2 * fat[r], thick * (0.35 + 0.65 * fat[r])
                self.P.append(path[r] + side[r] * x * half + out[r] * (z if closed else z - 0.35) * deep)
                m = side[r] * x / half + out[r] * z / deep
                self.N.append(m / np.linalg.norm(m)); self.Tan.append(side[r])
                u = abs((j / cols * 2) % 2 - 1) if closed else j / cols
                self.U.append([(lane + 0.03 + 0.94 * u) / LANES, long[0] + (long[1] - long[0]) * s[r] * 0.985 + 0.005])
                edge = 1 - 0.28 * abs(x) ** 3 * (0 if closed else 1)
                self.C.append(float((shade[r] if np.ndim(shade) else shade) * edge)); self.W.append(weigh(s[r], self.P[-1]))
        for r in range(n - 1):
            for j in range(cols):
                a = base + r * many + j
                self.T += [[a, a + 1, a + many + 1], [a, a + many + 1, a + many]]

    def ball(self, at, size, weigh, lane, shade):
        base, rows, cols = len(self.P), 7, 10
        for r in range(rows + 1):
            for j in range(cols + 1):
                v, a = np.pi * r / rows, 2 * np.pi * j / cols
                d = np.array([np.sin(v) * np.sin(a), np.cos(v), np.sin(v) * np.cos(a)])
                self.P.append(at + d * size); self.N.append(d); self.Tan.append([np.cos(a), 0, -np.sin(a)])
                self.U.append([(lane + 0.1 + 0.8 * abs(j / cols * 2 - 1)) / LANES, 0.1 + 0.5 * r / rows]); self.C.append(shade); self.W.append(weigh(0, self.P[-1]))
        for r in range(rows):
            for j in range(cols):
                a = base + r * (cols + 1) + j
                self.T += [[a, a + 1, a + cols + 2], [a, a + cols + 2, a + cols + 1]]

    # --- Salida --------------------------------------------------------------------------------
    def save(self):
        img, alpha, bump = strands(self.who, self.c, self.rng)
        for x0, y0, x1, y1, colour in getattr(self, "plain", []):  # Tela (la cinta de la trenza).
            box = np.s_[y0:y1, x0:x1]
            g = np.random.default_rng(1).normal(0, 1, (y1 - y0, x1 - x0)).astype(np.float32)
            img[box] = np.array(colour, np.float32) * (1 + 0.10 * cv2.GaussianBlur(g, (0, 0), 1.0) * 2 + 0.16 * np.sin(np.linspace(0, 9, x1 - x0))[None, :])[..., None]; alpha[box] = 1; bump[box] = [0, 0, 1]
        folder = f"{ROOT}/game/assets/hair"; os.makedirs(folder, exist_ok=True)
        cv2.imwrite(f"{folder}/{self.who}.png", np.dstack([np.clip(img, 0, 255), alpha * 255]).astype(np.uint8), [cv2.IMWRITE_PNG_COMPRESSION, 9])
        cv2.imwrite(f"{folder}/{self.who}_n.png", ((bump[..., ::-1] * 0.5 + 0.5) * 255).astype(np.uint8), [cv2.IMWRITE_PNG_COMPRESSION, 9])
        P, N, Tan = np.array(self.P), np.array(self.N), np.array(self.Tan, float)
        T = np.array(self.T)
        f = np.cross(P[T[:, 1]] - P[T[:, 0]], P[T[:, 2]] - P[T[:, 0]])
        flip = (f * (N[T[:, 0]] + N[T[:, 1]] + N[T[:, 2]])).sum(1) > 0  # En Godot, la cara de fuera va en el sentido del reloj.
        T[flip] = T[flip][:, [0, 2, 1]]
        Tan -= N * (Tan * N).sum(1, keepdims=True); Tan /= np.linalg.norm(Tan, axis=1, keepdims=True) + 1e-9
        bones, weights = [], []
        for w in self.W:
            best = sorted(((v, q) for q, v in w.items() if v > 0.004), reverse=True)[:4]; total = sum(v for v, _ in best)
            best += [(0, best[0][1])] * (4 - len(best))
            q = [int(round(v / total * 1000)) for v, _ in best]; q[0] += 1000 - sum(q)
            weights += q; bones += [int(b) for _, b in best]
        r = lambda a, k: [int(v) for v in np.round(np.asarray(a).ravel() * k)]
        json.dump({"points": r(P, 10000), "normals": r(N, 1000), "tangents": r(Tan, 1000), "uvs": r(self.U, 10000), "shade": r(np.clip(self.C, 0, 1), 255), "triangles": [int(i) for t in T for i in t],
                   "bones": bones, "weights": weights, "names": self.names, "chains": self.chains, "hits": self.c.get("hits", [])}, open(f"{folder}/{self.who}.json", "w"), separators=(",", ":"))
        print(self.who, len(P), "puntos", len(T), "triángulos", len(self.names) - 3, "huesos de pelo")


def mane(h):
    """Melena con raya: el volumen es la pieza `melena` de tools/sculpt (que ya no se dibuja)."""
    c, rng = h.c, h.rng
    sheet = gs.Sheet(h.who, h.sc)
    part = gs.Part(sheet, "melena", h.sc["parts"]["melena"], h.sc)
    at_t = c["joints_t"]
    ids = []
    def on(deg, t, lift=0.0):
        a, t = np.radians(np.asarray(deg, float)), np.asarray(t, float)
        # Un centro por dentro del peinado: hacia fuera es del centro al punto, menos picudo que la normal.
        p = part.metres(a, np.clip(t, 0, 1)); n = part.normal(a, np.clip(t, 0.02, 0.98))
        p = p + np.array([0, 1.0, 0]) * (0.013 * (1 - smooth(0.0, 0.11, t)))[..., None]  # La coronilla, redonda.
        return p + n * np.asarray(lift)[..., None], n
    for i, deg in enumerate(c["chains_deg"]):
        j = [on(deg, t, -0.02)[0] for t in at_t]
        ids.append(h.chain(f"m{i}", j, on(deg, 1.0, -0.02)[0], **c["spring"]))
    degs = np.array(c["chains_deg"], float)
    def weigh_at(deg, t):
        k = np.interp(deg % 360, degs, np.arange(len(degs))); i = min(int(k), len(degs) - 2)
        return h.blend(h.along(ids[i], at_t, t, 0.09), h.along(ids[i + 1], at_t, t, 0.09), k - i)
    # El relleno: el mismo volumen, más estrecho y oscuro.
    lo, hi = c["under"]["arc"]
    rows, cols = 13, 30
    base = len(h.P)
    arc = np.array(part.d["arc"], float)
    for r in range(rows):
        t = r / (rows - 1) * c["under"]["to"]
        a0 = max(np.interp(t, arc[:, 0], arc[:, 1]) + (lo if t > 0.25 else 0), 0)
        for j in range(cols + 1):
            deg = a0 + (360 - 2 * a0) * j / cols
            p, n = on(deg, t, -c["under"]["in"] * smooth(0.0, 0.2, t) - 0.004)
            h.P.append(p); h.N.append(n); h.Tan.append(np.cross([0, 1.0, 0], n)); h.U.append([((j * 0.4) % 1 * 0.9 + 0.05) / LANES, 0.05 + 0.6 * t]); h.C.append(c["under"]["shade"]); h.W.append(weigh_at(deg, t))
    for r in range(rows - 1):
        for j in range(cols):
            a = base + r * (cols + 1) + j
            h.T += [[a, a + 1, a + cols + 2], [a, a + cols + 2, a + cols + 1]]
    top = len(h.P)  # La coronilla, cerrada.
    ring = np.array(h.P[base:base + cols]); h.P.append(ring.mean(0) + [0, 0.006, 0]); h.N.append(np.array([0, 1.0, 0])); h.Tan.append([1.0, 0, 0]); h.U.append([0.5 / LANES, 0.05]); h.C.append(c["under"]["shade"]); h.W.append({0: 1.0})
    h.T += [[top, base + j, base + j + 1] for j in range(cols)]
    h.crown = np.array(h.P[top])
    for L in c["layers"]:
        for i in range(L["count"]):
            f = (i + 0.5) / L["count"] + rng.uniform(-0.25, 0.25) / L["count"]
            end = L["deg"][0] + (L["deg"][1] - L["deg"][0]) * f
            sides = (1, -1) if L.get("both") else (1,)
            for s in sides:
                if L.get("skip") and s > 0 and c["part_in"][0] < end < c["part_in"][1]: continue  # Sitio para la trenza.
                e = end if s > 0 else 360 - end
                jit = rng.uniform(-3, 3)
                e += jit
                g = abs((e + 180) % 360 - 180)  # 0 delante, 180 detrás.
                sign = 1 if (e % 360) < 180 else -1
                # De dónde sale: los de delante, de la raya; los de atrás, de la coronilla.
                front = 1 - smooth(75, 125, g)
                t0 = L["root"][0] + (L["root"][1] - L["root"][0]) * (1 - smooth(20, 95, g)) + rng.uniform(-0.01, 0.01)
                a0 = sign * (g * (1 - front) + (1.5 + 8 * rng.uniform(0, 1)) * front)
                t1 = min(rng.uniform(*L["length"]), 1.0)
                n = L.get("rows", 15); q = np.linspace(0, 1, n)
                t = t0 + (t1 - t0) * (q * 0.55 + 0.45 * q ** 1.5)
                turn = 1 - (1 - np.clip(q / L.get("turn", 0.42), 0, 1)) ** 2.2
                deg = a0 + (sign * g - a0) * turn
                deg = np.where(np.abs(deg) < np.interp(t, arc[:, 0], arc[:, 1]) - 2, np.sign(deg + 1e-9) * (np.interp(t, arc[:, 0], arc[:, 1]) - 2), deg)
                lift = L["lift"] - (c["part_in"][2] * smooth(0.08, 0.3, t) if c.get("part_in") and c["part_in"][0] < e < c["part_in"][1] else 0) + rng.uniform(-0.003, 0.004) - 0.010 * (1 - smooth(0, 0.14, q)) - c.get("brow_in", 0) * (1 - smooth(40, 80, g)) * (1 - smooth(0.25, 0.6, q)) - L.get("tuck", 0.0) * q
                P, N = on(deg % 360, t, lift)
                if front < 0.5:  # Los de atrás nacen juntos, en lo alto.
                    k = (0.12 + 0.88 * np.clip(q / 0.09, 0, 1))[:, None]; P = (h.crown + [0, 0.004, 0]) * (1 - k) + P * k
                run = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=1))])
                way = np.gradient(P, axis=0); way /= np.linalg.norm(way, axis=1, keepdims=True)
                side = np.cross(way, N)
                ph = rng.uniform(-0.9, 0.9) + e * 0.05; wave = L["wave"][1] * rng.uniform(0.85, 1.2)
                amp = L["wave"][0] * smooth(0.05, 0.4, q) * rng.uniform(0.75, 1.25)
                P = P + side * (np.sin(run / wave * 2 * np.pi + ph) * amp)[:, None] + N * (np.cos(run / wave * 2 * np.pi + ph) * amp * 0.62)[:, None]
                h.lock(P, N, L["wide"] * rng.uniform(0.8, 1.2), L["thick"] * rng.uniform(0.85, 1.15), lambda s_, p_, d=deg, tt=t, qq=q: weigh_at(float(np.interp(s_, qq, d % 360 if abs(d[-1]) > 30 else d)) % 360, float(np.interp(s_, qq, tt))), int(rng.integers(0, 7)), cols=L.get("cols", 4), shade=L["shade"] * rng.uniform(0.82, 1.08) * (0.72 + 0.28 * smooth(0, 0.2, q)))


def braid(h):
    """La trenza de tres cabos, con su cinta trenzada, el nudo y el mechón que sobra."""
    c = h.c["braid"]; b = gs.Builder.place
    S = gs.Sheet(h.who, h.sc)
    if c.get("on"):  # Sobre otra pieza (la barba): la profundidad la da ella.
        part = gs.Part(S, c["on"], h.sc["parts"][c["on"]], h.sc); a_ = np.radians(np.linspace(-100, 100, 401))
        for p in c["line"]:
            t_ = np.clip((p[1] - part.y0) / (part.y1 - part.y0), 0, 1); x_, _, z_ = part.pixels(a_, np.full(401, t_)); p[2] = float(z_[np.argmin(np.abs(x_ - p[0]))]) + p[2]
    place = lambda p: np.array([(p[0] - h.sc["front_x"]) * S.s, (S.ground - p[1]) * S.s, (p[2] - h.sc["side_z"]) * S.s])
    line = np.array([place(p) for p in c["line"]]); size = np.array([p[3] for p in c["line"]]) * S.s; line = line + np.array(c.get("push", [0, 0, 0])) * np.interp(np.arange(len(line)), [0, len(line) * 0.6], [c.get("push_top", 0.2), 1])[:, None]
    run = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(line, axis=0), axis=1))]); run /= run[-1]
    many = c["rows"]; q = np.linspace(0, 1, many)
    # Curva suave por los puntos.
    f = np.linspace(0, 1, 400); mid = np.stack([gs.softly(np.interp(f, run, line[:, i]), 14) for i in range(3)], 1)
    at = lambda v: np.stack([np.interp(v, f, mid[:, i]) for i in range(3)], -1)
    way = np.gradient(at(q), axis=0); way /= np.linalg.norm(way, axis=1, keepdims=True)
    out = np.array(c["out"], float) / np.linalg.norm(c["out"]); out = out - way * (way @ out)[:, None]; out /= np.linalg.norm(out, axis=1, keepdims=True)
    side = np.cross(way, out); r = np.interp(q, run, size)
    js = c["joints"]
    ids = [0] * len(js) if c.get("firm") else h.chain("braid", [at(np.array(j)) for j in js], at(np.array(1.0)), **c["spring"])
    weigh = lambda s, p: h.along(ids, js, s, 0.07)
    tie = c["tie"]
    turns = c["turns"] * 2 * np.pi
    k = q <= tie + 0.5 / many
    ph = q[k] / tie * turns
    for n in range(3):
        a = ph + n * 2 * np.pi / 3
        p = at(q[k]) + side[k] * (np.sin(a) * r[k] * 0.62)[:, None] + out[k] * (np.sin(2 * a) * r[k] * 0.42)[:, None]
        tube(h, p, side[k], out[k], r[k] * 0.62, r[k] * 0.5, [weigh(s, None) for s in q[k]], n + 1, 0.98)
    blue = c["ribbon"]
    a = ph + 0.35
    p = at(q[k]) + side[k] * (np.sin(a) * r[k] * 0.66)[:, None] + out[k] * ((np.sin(2 * a) * 0.42 + 0.34) * r[k])[:, None]
    if blue.get("weave", True): tube(h, p, side[k], out[k], r[k] * 0.26, r[k] * 0.2, [weigh(s, None) for s in q[k]], 7, 1.0, 5)
    # El nudo y sus dos cabos.
    knot = at(np.array(tie)); kr = float(np.interp(tie, run, size))
    o, sd, wy = [np.array([np.interp(tie, q, v[:, i]) for i in range(3)]) for v in (out, side, way)]
    ring = np.linspace(-1, 1, 5)
    tube(h, knot + wy[None] * ring[:, None] * kr * 0.75, np.repeat(sd[None], 5, 0), np.repeat(o[None], 5, 0), kr * np.array([0.7, 1.0, 1.05, 1.0, 0.7]), kr * np.array([0.6, 0.9, 0.95, 0.9, 0.6]), [weigh(tie, None)] * 5, 7, 1.0, 9)
    for sgn, long in ((-1, blue["long"]), (1, blue["long"] * 0.8)) if blue.get("long") else ():
        s = np.linspace(0, 1, 7); down = np.array([0, -1.0, 0])
        p = knot + o * (kr * 0.95 + 0.010 * np.sin(s * 3))[:, None] + sd * (sgn * (0.004 + 0.018 * s))[:, None] + (wy * 0.4 + down * 0.6) * (s * long)[:, None]
        tube(h, p, np.repeat(sd[None], 7, 0), np.repeat(o[None], 7, 0), blue["wide"] * np.interp(s, [0, .3, .85, 1], [.5, 1, 1.1, .15]), np.full(7, 0.0016), [weigh(min(tie + v * 0.3, 1), None) for v in s], 7, 1.0, 4)
    # Lo que sobra por debajo del nudo: tres mechones rizados.
    e = np.linspace(tie, 1, 9)
    for n in range(4):
        v = np.linspace(0, 1, 9); a = n * 1.6
        p = at(e) + np.array([np.interp(e, q, side[:, i]) for i in range(3)]).T * (np.sin(v * 5.5 + a) * kr * 0.75 * smooth(0, .4, v) + np.cos(a) * kr * 0.5 * smooth(0, .3, v))[:, None] + o * (np.cos(v * 5.5 + a) * kr * 0.5 * smooth(0, .3, v) + np.sin(a) * kr * 0.35)[:, None]
        h.lock(p, np.repeat((o * np.sin(a + 0.8) + sd * np.cos(a) + o * 0.6)[None], 9, 0), kr * 1.7, kr * 0.62, lambda s, pt: weigh(tie + (1 - tie) * s, None), n, shade=0.95)
    x0 = 7 * W // LANES
    h.plain = [(x0, 0, W, H, blue["colour"])]


class Face:
    """La cara de tools/gen_face.py, puesta en su sitio: para sembrar pelo en ella."""
    def __init__(self, h):
        face = json.load(open(f"{ROOT}/game/assets/faces/{h.who}.json")); body = json.load(open(f"{ROOT}/game/assets/sculpts/{h.who}.json"))
        self.q = np.array(face["points"], float).reshape(-1, 3); self.T = np.array(face["triangles"]).reshape(-1, 3)
        self.q = self.q[:face.get("head_points") or len(self.q)]; self.T = self.T[(self.T < len(self.q)).all(1)]
        chin = self.q[self.q[:, 2] > 0.05][:, 1].min()
        self.chin = chin
        self.unit = body["head"]["tall"] / (self.q[:, 1].max() - chin)
        self.at = np.array(body["joints"]["Head"]) + [0, -body["head"]["drop"], body["head"].get("front", 0.0)]
        self.A = self.q[self.T[:, 0]]; self.E1 = self.q[self.T[:, 1]] - self.A; self.E2 = self.q[self.T[:, 2]] - self.A
    def world(self, p): return self.at + np.asarray(p) * self.unit
    def hit(self, start, d):
        """Desde fuera hacia dentro: el primer punto de la cara y hacia dónde mira."""
        start, d = np.asarray(start, float), np.asarray(d, float)
        p = np.cross(d, self.E2); det = (self.E1 * p).sum(1); ok = np.abs(det) > 1e-14; inv = np.where(ok, 1 / np.where(ok, det, 1), 0)
        s = start - self.A; u = (s * p).sum(1) * inv; w = np.cross(s, self.E1); v = (w @ d) * inv; t = (self.E2 * w).sum(1) * inv
        good = np.where(ok & (u >= -1e-6) & (v >= -1e-6) & (u + v <= 1 + 1e-6) & (t > 0))[0]
        if not len(good): return None, None
        k = good[np.argmin(t[good])]; n = np.cross(self.E1[k], self.E2[k]); n /= np.linalg.norm(n) + 1e-12
        return start + d * t[k], (n if n @ d < 0 else -n)


def volumes(h):
    """Melena y barba grandes: cada volumen es una pieza de tools/sculpt que ya no se dibuja, cubierta de mechones en capas."""
    rng = h.rng; sheet = gs.Sheet(h.who, h.sc)
    for V in h.c["volumes"]:
        part = gs.Part(sheet, V["part"], h.sc["parts"][V["part"]], h.sc)
        def on(deg, t, lift=0.0):
            a, t = np.radians(np.asarray(deg, float)), np.asarray(t, float)
            p, n = part.metres(a, np.clip(t, 0, 1)), part.normal(a, np.clip(t, 0.03, 0.97))
            return p + n * np.asarray(lift)[..., None], n
        degs, js = np.array(V["chains_deg"], float), V["joints_t"]
        ids = [h.chain(f"{V['part']}{i}", [on(d, t, V.get("bone_in", -0.03))[0] for t in js], on(d, 1.0, V.get("bone_in", -0.03))[0], **V["spring"]) for i, d in enumerate(degs)]
        def weigh_at(deg, t):
            k = float(np.interp(deg, degs, np.arange(len(degs)))); i = min(int(k), len(degs) - 2)
            return h.blend(h.along(ids[i], js, t, V.get("soft", 0.1)), h.along(ids[i + 1], js, t, V.get("soft", 0.1)), k - i)
        root_at = lambda d: np.interp(d, [r[0] for r in V["root"]], [r[1] for r in V["root"]])
        long_at = lambda d: np.interp(d, [r[0] for r in V["long"]], [r[1] for r in V["long"]]) if "long" in V else 1.0
        # El relleno: el mismo bulto, más estrecho y en sombra.
        U = V["under"]; rows, cols = U.get("rows", 10), U.get("cols", 22); base = len(h.P)
        for r in range(rows):
            for j in range(cols + 1):
                d = degs[0] + (degs[-1] - degs[0]) * j / cols; t0 = root_at(d); t = t0 + (U["to"] * long_at(d) - t0) * r / (rows - 1)
                p, n = on(d, t, -U["in"] * smooth(0, 0.2, r / (rows - 1)) - 0.004 - V.get("root_in", 0.0) * (1 - smooth(0, 0.16, r / (rows - 1))))
                h.P.append(p); h.N.append(n); h.Tan.append(np.cross([0, 1.0, 0], n)); h.U.append([((j * 0.4) % 1 * 0.9 + 0.05) / LANES, 0.05 + 0.6 * t]); h.C.append(U["shade"]); h.W.append(weigh_at(d, t))
        for r in range(rows - 1):
            for j in range(cols):
                a = base + r * (cols + 1) + j; h.T += [[a, a + 1, a + cols + 2], [a, a + cols + 2, a + cols + 1]]
        for L in V["layers"]:
            for i in range(L["count"]):
                d0 = L["deg"][0] + (L["deg"][1] - L["deg"][0]) * (i + 0.5 + rng.uniform(-0.3, 0.3)) / L["count"]
                t0 = root_at(d0) + rng.uniform(*L.get("from", [0, 0.02])); t1 = rng.uniform(*L["length"]) * long_at(d0)
                if t1 < t0 + 0.12: continue
                n = L.get("rows", 14); q = np.linspace(0, 1, n); t = t0 + (t1 - t0) * q
                mid = V.get("mid", 180.0); d = d0 + (d0 - mid) * L.get("flare", 0.0) * q
                lift = L["lift"] * smooth(0, 0.16, q) + rng.uniform(-0.004, 0.006) + L.get("fly", 0.0) * (0.35 + 0.65 * smooth(8, 40, min(d0 - degs[0], degs[-1] - d0))) * rng.uniform(0.3, 1.2) * q ** 2.5 - V.get("root_in", 0.0) * (1 - smooth(0, 0.22, q))
                P, N = on(d, t, lift)
                run = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=1))])
                way = np.gradient(P, axis=0); way /= np.linalg.norm(way, axis=1, keepdims=True); side = np.cross(way, N)
                ph = rng.uniform(-1.2, 1.2) + d0 * 0.04; wave = L["wave"][1] * rng.uniform(0.8, 1.25); amp = L["wave"][0] * smooth(0.05, 0.4, q) * rng.uniform(0.7, 1.3)
                P = P + side * (np.sin(run / wave * 2 * np.pi + ph) * amp)[:, None] + N * (np.cos(run / wave * 2 * np.pi + ph) * amp * 0.6)[:, None]
                lanes = V["grey"]["lanes"] if "grey" in V and any(abs(d0 - g[0]) < g[1] for g in V["grey"]["at"]) and rng.uniform() < V["grey"].get("much", 0.8) else V["lanes"]
                h.lock(P, N, L["wide"] * rng.uniform(0.75, 1.25), L["thick"] * rng.uniform(0.85, 1.15), lambda s_, p_, d=d, t=t, q=q: weigh_at(float(np.interp(s_, q, d)), float(np.interp(s_, q, t))), int(rng.choice(lanes)), cols=L.get("cols", 4), shade=L["shade"] * rng.uniform(0.82, 1.08) * (0.75 + 0.25 * smooth(0, 0.2, q)))


def moustache(h):
    """Bigote: mechones que nacen bajo la nariz y caen a los lados, por encima de la cara."""
    f, c, rng = Face(h), h.c["moustache"], h.rng
    for L in c["layers"]:
        for i in range(L["count"]):
            u = (i + 0.5 + rng.uniform(-0.3, 0.3)) / L["count"]
            for s in (1, -1):
                pts, out = [], []
                q = np.linspace(0, 1, 9)
                x0, y0 = np.interp(u, [0, 1], c["root_x"]), np.interp(u, [0, 1], c["root_y"])
                x1, y1 = np.interp(u, [0, 1], c["tip_x"]), np.interp(u, [0, 1], c["tip_y"])
                for v in q:
                    x = x0 + (x1 - x0) * v ** 0.8; y = y0 + (y1 - y0) * v ** 1.5 + c.get("arch", 0.004) * np.sin(v * np.pi)
                    p, n = f.hit([x * s, y, 0.4], [0, 0, -1.0])
                    if p is None: break
                    pts.append(p); out.append(n)
                if len(pts) < 9: continue
                pts, out = np.array(pts), np.array(out)
                pts = np.stack([gs.softly(pts[:, k], 1.0) for k in range(3)], 1); out = np.stack([gs.softly(out[:, k], 1.5) for k in range(3)], 1)
                P = pts + out * ((L["lift"] + c.get("push", 0.0) * np.sin(q * np.pi * 0.9)) * smooth(0, 0.25, q))[:, None]
                P[:, 0] += np.sin(q * 5 + rng.uniform(0, 6)) * L.get("sway", 0.0015) * q
                h.lock(f.world(P), out, L["wide"] * f.unit * rng.uniform(0.8, 1.2), L["thick"] * f.unit, lambda a, b: {0: 1.0}, int(rng.choice(c["lanes"])), shade=L["shade"] * rng.uniform(0.85, 1.08), cols=4, tip=L.get("tip", 0.12), root=L.get("root", 0.6), thin=L.get("thin"))


def beard(h):
    """Barba corta: mechones sembrados en la mandíbula, el mentón y las patillas, que salen de la piel y caen siguiendo la cara.
    Los sitios van en grados alrededor de la cara (0 = la nariz) y en altura, en las medidas de tools/gen_face.py."""
    f, c, rng = Face(h), h.c["beard"], h.rng
    heart = np.array(c.get("heart", [0, 0.07, 0.0]), float)
    jaw = h.names.index("Head")
    for L in c["layers"]:
        for i in range(L["count"]):
            u = (i + 0.5 + rng.uniform(-0.3, 0.3)) / L["count"]
            deg = (L["deg"][0] + (L["deg"][1] - L["deg"][0]) * u + 180) % 360 - 180
            top, low = [np.interp(abs(deg), [r[0] for r in c["zone"]], [r[k] for r in c["zone"]]) for k in (1, 2)]
            y = low + (top - low) * rng.uniform(*L["band"])
            a = np.radians(deg); d = np.array([np.sin(a), 0, np.cos(a)])
            p, n = f.hit([heart[0], y, heart[2]] + d * 0.35, -d)
            if p is None: continue
            long = L["long"] * np.interp(abs(deg), [r[0] for r in c["zone"]], [r[3] for r in c["zone"]]) * rng.uniform(0.75, 1.2)
            rows = L.get("rows", 6); q = np.linspace(0, 1, rows)
            down = np.array([0, -1.0, 0]) + np.array(L.get("lean", [0, 0, 0.0])) + np.array([np.sin(a), 0, 0]) * L.get("spread", -0.1); down = down - n * (down @ n) * 0.8; down /= np.linalg.norm(down)
            P = np.array([p - n * 0.002 + n * (L["lift"] + L["out"] * long * v ** 0.7) * smooth(0, 0.3, v) + down * long * v + np.array([0, -1.0, 0]) * long * 0.25 * v ** 2 for v in q])
            side = np.cross(down, n); ph = rng.uniform(0, 6)
            P = P + side * (np.sin(q * L.get("curl", 3.0) + ph) * L.get("sway", 0.001) * smooth(0, 0.4, q))[:, None]
            grey = any(abs(deg - g[0]) < g[1] for g in c.get("grey", [])) and rng.uniform() < c.get("much", 0.85)
            h.lock(f.world(P), np.repeat((n + d * 0.3)[None], rows, 0), L["wide"] * f.unit * rng.uniform(0.75, 1.25), L["thick"] * f.unit, lambda a_, b_: {jaw: 1.0}, int(rng.choice(c["grey_lanes"] if grey else c["lanes"])), shade=L["shade"] * rng.uniform(0.82, 1.1), cols=L.get("cols", 3), tip=L.get("tip", 0.12), root=L.get("root", 0.7), thin=L.get("thin"))


def gather(h):
    """El pelo de atrás, recogido: mechones que bajan por el cráneo y se juntan donde nace la trenza."""
    f, c, rng = Face(h), h.c["gather"], h.rng
    from scipy.ndimage import gaussian_filter1d as calm
    to = np.array(c["to"], float); q = np.linspace(0, 1, c.get("rows", 16)); fine = np.linspace(0, 1, 100)
    end_deg = np.degrees(np.arctan2(to[0], to[2]))  # 180 = la nuca.
    end_deg = end_deg % 360
    for L in c["layers"]:
        for i in range(L["count"]):
            u = (i + 0.5 + rng.uniform(-0.25, 0.25)) / L["count"]; deg = L["deg"][0] + (L["deg"][1] - L["deg"][0]) * u
            y0 = np.interp(deg, [r[0] for r in c["from"]], [r[1] for r in c["from"]]) + rng.uniform(-1, 1) * c.get("ragged", 0.004) + L.get("up", 0.0)
            pts, out = [], []
            for v in fine:
                a = np.radians(deg + (end_deg - deg) * v ** 1.6); y = y0 + (to[1] - y0) * v ** 0.9; d = np.array([np.sin(a), 0, np.cos(a)])
                p, n = f.hit(np.array([0, y, c["heart"]]) + d * 0.35, -d)
                pts.append(p if p is not None else pts[-1]); out.append(d)
            pts, out = calm(np.array(pts), 9, axis=0, mode="nearest"), np.array(out)
            pts = pts + out * (L["lift"] * smooth(0, 0.18, fine) - 0.003 * (1 - smooth(0, 0.2, fine)))[:, None]
            aim = to + np.array([rng.uniform(-1, 1), rng.uniform(-0.6, 0.6), rng.uniform(-0.6, 0.6)]) * c["knot"]
            k = smooth(0.55, 1.0, fine)[:, None]; pts = pts * (1 - k) + (aim + (pts - pts[-1]) * (1 - k)) * k
            at = lambda A: np.stack([np.interp(q, fine, A[:, j]) for j in range(3)], 1)
            h.lock(f.world(at(pts)), at(out), L["wide"] * f.unit * rng.uniform(0.85, 1.2), L["thick"] * f.unit, lambda a_, b_: {0: 1.0}, int(rng.choice(c["lanes"])), shade=L["shade"] * rng.uniform(0.82, 1.08), cols=4, tip=0.45, root=0.35)


def forelocks(h):
    """Los mechones que caen por delante de la cara: cada uno, un haz por una línea [x, y, separación de la piel] (medidas de gen_face)."""
    f, c, rng = Face(h), h.c["forelocks"], h.rng
    for L in c["locks"]:
        line = np.array(L["line"], float); run = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(line[:, :2], axis=0), axis=1))]); run /= run[-1]
        q = np.linspace(0, 1, c.get("rows", 14)); fine = np.linspace(0, 1, 120)
        way = np.stack([gs.softly(np.interp(fine, run, line[:, i]), 5) for i in range(3)], 1)
        pts, out = [], []
        for x, y, off in way:
            lo, hi = 0.0, 1.45  # El ángulo desde el que se cae justo en esa x.
            for _ in range(14):
                a = (lo + hi) / 2 * (1 if x >= 0 else -1); d = np.array([np.sin(a), 0, np.cos(a)]); p, n = f.hit(np.array([0, y, 0.0]) + d * 0.35, -d)
                if p is not None and abs(p[0]) < abs(x): lo = abs(a)
                else: hi = abs(a)
            pts.append(p if p is not None else pts[-1]); out.append(d)
        pts, out = np.array(pts), np.array(out)
        from scipy.ndimage import gaussian_filter1d as calm
        pts, out = calm(pts, L.get("calm", 7), axis=0, mode="nearest"), calm(out, 9, axis=0, mode="nearest")
        pts = pts + out * way[:, 2:]
        at = lambda A, v: np.stack([np.interp(v, fine, A[:, i]) for i in range(3)], -1)
        js = c["joints"]; ids = h.chain(L["name"], [f.world(at(pts, np.array(j))) for j in js], f.world(at(pts, np.array(1.0))), **c["spring"])
        for n in range(L["count"]):
            end = 1.0 if n == 0 else rng.uniform(0.74, 0.98); g = q * end; o = at(out, g); w = np.gradient(at(pts, g), axis=0); side = np.cross(w, o); side /= np.linalg.norm(side, axis=1, keepdims=True) + 1e-9
            b = 2 * np.pi * n / max(L["count"] - 1, 1); r = 0.0 if n == 0 else L["fat"]
            full = np.interp(g, [0, 0.2, 0.55, 1], [0.7, 1, 0.9, 0.15])
            C = at(pts, g) + (side * np.sin(b) * r + o * (np.cos(b) * 0.45 + 0.3) * r) * full[:, None] + side * (np.sin(g * 5 + rng.uniform(0, 6)) * 0.0012 * smooth(0, .4, g))[:, None]
            h.lock(f.world(C), o + side * np.sin(b) * 0.5, L["wide"] * f.unit * rng.uniform(0.8, 1.15), L["thick"] * f.unit, lambda s_, p_, e=end: h.along(ids, js, s_ * e, 0.1), int(rng.choice(c["lanes"])), shade=c.get("shade", 1.0) * rng.uniform(0.82, 1.08), cols=6, closed=True, tip=0.08, root=0.5)


def ponytail(h):
    """La coleta: mechones que salen de la goma, se abren y se juntan en la punta, por la línea que da tools/gen_face.py."""
    f, c, rng = Face(h), h.c["ponytail"], h.rng
    raw = np.array(json.load(open(f"{ROOT}/game/assets/faces/{h.who}.json"))["tail"], float)
    raw[:, :3] += np.array(c.get("push", [0, 0, 0]))
    run = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(raw[:, :3], axis=0), axis=1))]); run /= run[-1]
    q = np.linspace(0, 1, c.get("rows", 10)); fine = np.linspace(0, 1, 200)
    curve = np.stack([gs.softly(np.interp(fine, run, raw[:, i]), 10) for i in range(4)], 1)
    at = lambda v: np.stack([np.interp(v, fine, curve[:, i]) for i in range(3)], -1)
    size = lambda v: np.interp(v, fine, curve[:, 3])
    js = c["joints"]; ids = h.chain("tail", [f.world(at(np.array(j))) for j in js], f.world(at(np.array(1.0))), **c["spring"])
    way = np.gradient(at(q), axis=0); way /= np.linalg.norm(way, axis=1, keepdims=True)
    side = np.array([1.0, 0, 0]); side = side - way * (way @ side)[:, None]; side /= np.linalg.norm(side, axis=1, keepdims=True); up = np.cross(way, side)
    weigh = lambda s_, p_: h.along(ids, js, s_, 0.12)
    for L in c["layers"]:
        for n in range(L["count"]):
            a = 2 * np.pi * (n + rng.uniform(-0.3, 0.3)) / L["count"] + L.get("turn", 0.0); end = rng.uniform(*L["length"]); g = q * end
            open_ = np.interp(g, [0, 0.12, 0.45, 0.8, 1.0], [c["knot"], 0.75, 1.0, 0.8, 0.45]) * L["out"]
            r = np.interp(g, fine, np.maximum(curve[:, 3], curve[:, 3].max() * 0.25))
            S_ = np.stack([np.interp(g, q, side[:, i]) for i in range(3)], 1); U_ = np.stack([np.interp(g, q, up[:, i]) for i in range(3)], 1)
            b = a + np.sin(g * 4 + rng.uniform(0, 6)) * L.get("sway", 0.25) * g
            D = S_ * np.sin(b)[:, None] * c.get("flat", 0.8) + U_ * np.cos(b)[:, None]
            h.lock(f.world(at(g) + D * (r * open_)[:, None]), D, L["wide"] * f.unit * rng.uniform(0.8, 1.2), L["thick"] * f.unit, lambda s_, p_, e=end: weigh(s_ * e, None), int(rng.choice(c["lanes"])), shade=L["shade"] * rng.uniform(0.82, 1.08), cols=L.get("cols", 3), tip=0.1, root=0.45)
    # La goma: un cordón que da dos vueltas.
    w0 = way[0]; k = c["band"]
    for n in range(k["turns"]):
        a = np.linspace(0, 2 * np.pi, 11); R = float(size(0.03)) * c["knot"] * k["size"]
        P = at(np.array(0.03)) + w0 * (n - (k["turns"] - 1) / 2) * k["wide"] * 0.9 + side[0] * (np.sin(a) * R)[:, None] + up[0] * (np.cos(a) * R)[:, None]
        D = side[0] * np.sin(a)[:, None] + up[0] * np.cos(a)[:, None]
        tube(h, f.world(P), np.repeat(w0[None], 11, 0), D, k["wide"] * f.unit * 0.5, k["wide"] * f.unit * 0.5, [{0: 1.0}] * 11, 7, 0.95, 5)
    x0 = 7 * W // LANES; h.plain = [(x0, 0, W, H, k["colour"])]


def curls(h):
    """Rizos: el bulto de la pieza (que ya no se dibuja) cubierto de tirabuzones cortos."""
    c, rng = h.c["curls"], h.rng
    part = gs.Part(gs.Sheet(h.who, h.sc), c["part"], h.sc["parts"][c["part"]], h.sc)
    def on(deg, t, lift):
        a = np.radians(np.asarray(deg, float)); p, n = part.metres(a, np.clip(t, 0, 1)), part.normal(a, np.clip(t, 0.03, 0.97)); return p + n * np.asarray(lift)[..., None], n
    firm = lambda s_, p_: {0: 1.0}
    rows, cols, base = 9, 26, len(h.P)
    for r in range(rows):
        for j in range(cols + 1):
            t = r / (rows - 1) * c["under"]["to"]; d = 360 * j / cols; p, n = on(d, t, -c["under"]["in"] * smooth(0, .3, t))
            h.P.append(p); h.N.append(n); h.Tan.append(np.cross([0, 1.0, 0], n) + [1e-6, 0, 0]); h.U.append([((j * 0.4) % 1 * 0.9 + 0.05) / LANES, 0.05 + 0.6 * t]); h.C.append(c["under"]["shade"]); h.W.append({0: 1.0})
    for r in range(rows - 1):
        for j in range(cols):
            a = base + r * (cols + 1) + j; h.T += [[a, a + 1, a + cols + 2], [a, a + cols + 2, a + cols + 1]]
    top = len(h.P); ring = np.array(h.P[base:base + cols]); h.P.append(ring.mean(0) + [0, 0.003, 0]); h.N.append(np.array([0, 1.0, 0])); h.Tan.append([1.0, 0, 0]); h.U.append([0.5 / LANES, 0.05]); h.C.append(c["under"]["shade"]); h.W.append({0: 1.0}); h.T += [[top, base + j, base + j + 1] for j in range(cols)]
    S = part.sheet.s; crown = np.array(h.P[top]); wide_ = np.linalg.norm(ring - ring.mean(0), axis=1).mean()
    K = c.get("crown")
    for i in range(K["count"] if K else 0):  # La coronilla, en remolino.
        v = np.sqrt((i + 0.5) / K["count"]); a = i * 2.39996; d = np.array([np.sin(a), 0, np.cos(a)]); m = 8; q = np.linspace(0, 1, m); w = rng.uniform(0, 6) + q * 6.0; sd = np.cross(d, [0, 1.0, 0])
        P = crown + d * (wide_ * v * 1.05 + q * K["long"])[:, None] + sd * (np.sin(w) * K["radius"] * smooth(0, .3, q))[:, None] + np.array([0, 1.0, 0]) * (K["lift"] + (np.cos(w) * 0.5 + 0.5) * K["radius"] * smooth(0, .3, q) - q ** 2 * 0.012 - v ** 2 * 0.004)[:, None]
        h.lock(P, np.repeat(np.array([[0, 1.0, 0]]) + d * 0.3 * v, m, 0), K["wide"], K["thick"], firm, int(rng.choice(c["lanes"])), shade=rng.uniform(0.8, 1.08), cols=3, tip=0.2, root=0.6)
    for L in c["layers"]:
        for i in range(L["count"]):  # Repartidos por igual en la superficie (espiral de oro).
            v = (i + 0.5) / L["count"]; t = L["t"][0] + (L["t"][1] - L["t"][0]) * v ** 0.75; d = (i * 137.508 + rng.uniform(-8, 8)) % 360
            p, n = on(d, t, L["lift"] - 0.004)
            down = np.array([0, -1.0, 0]) + rng.normal(0, 0.45, 3) + n * 0.1; down -= n * (down @ n); down /= np.linalg.norm(down) + 1e-9; side = np.cross(down, n)
            m = L.get("rows", 9); q = np.linspace(0, 1, m); R = L["radius"] * rng.uniform(0.75, 1.25); s = 1 if rng.uniform() < 0.5 else -1
            w = rng.uniform(0, 6) + q * L["turns"] * 2 * np.pi * rng.uniform(0.8, 1.15); grow = smooth(0, 0.3, q) * (1 - 0.45 * q)
            P = p + down * (q * L["long"] * rng.uniform(0.8, 1.2))[:, None] + side * (s * np.sin(w) * R * grow)[:, None] + n * ((np.cos(w) * 0.55 + 0.55) * R * grow + L["lift"] * np.sin(q * np.pi) * 0.5)[:, None]
            g = min(d, 360 - d); grey = any(a0 < g < a1 and t > t0 for a0, a1, t0 in c.get("grey", []))
            h.lock(P, np.repeat(n[None], m, 0) + side * (s * np.sin(w) * 0.35)[:, None], L["wide"] * rng.uniform(0.8, 1.2), L["thick"], firm, int(rng.choice(c["grey_lanes"] if grey else c["lanes"])), shade=L["shade"] * rng.uniform(0.78, 1.1) * (0.6 + 0.4 * smooth(0, .3, q)), cols=L.get("cols", 3), tip=0.2, root=0.6)


def tube(h, path, side, out, wide, thick, weights, lane, shade, cols=7):
    base, n = len(h.P), len(path)
    for r in range(n):
        for j in range(cols + 1):
            a = 2 * np.pi * j / cols
            h.P.append(path[r] + side[r] * np.sin(a) * np.broadcast_to(wide, n)[r] + out[r] * np.cos(a) * np.broadcast_to(thick, n)[r])
            m = side[r] * np.sin(a) / np.broadcast_to(wide, n)[r] + out[r] * np.cos(a) / np.broadcast_to(thick, n)[r]
            h.N.append(m / np.linalg.norm(m)); h.Tan.append(side[r])
            h.U.append([(lane + 0.06 + 0.88 * abs(j / cols * 2 - 1)) / LANES, 0.04 + 0.7 * r / (n - 1)]); h.C.append(shade * (0.72 + 0.28 * max(np.cos(a), 0) ** 0.5)); h.W.append(weights[r])
    for r in range(n - 1):
        for j in range(cols):
            a = base + r * (cols + 1) + j
            h.T += [[a, a + 1, a + cols + 2], [a, a + cols + 2, a + cols + 1]]


def swept(h):
    """Pelo hacia atrás, recogido en un moño: los mechones van por la cáscara de la cabeza, de la frente a la goma."""
    c, rng = h.c, h.rng
    face = json.load(open(f"{ROOT}/game/assets/faces/{h.who}.json")); body = json.load(open(f"{ROOT}/game/assets/sculpts/{h.who}.json"))
    q = np.array(face["points"]).reshape(-1, 3)
    head = q[:face.get("head_points")]; chin = head[head[:, 2] > 0.05][:, 1].min()
    unit = body["head"]["tall"] / (head[:, 1].max() - chin)
    at = np.array(body["joints"]["Head"]) + [0, -body["head"]["drop"], body["head"].get("front", 0.0)]
    first, rows, cols = face["shell"]
    grid = q[first:first + rows * cols]; cap = grid[:cols].mean(0) + [0, 0.002, 0]
    V = np.vstack([grid, cap])
    T = [[r * cols + j, r * cols + j + 1, (r + 1) * cols + j + 1] for r in range(rows - 1) for j in range(cols - 1)] + [[r * cols + j, (r + 1) * cols + j + 1, (r + 1) * cols + j] for r in range(rows - 1) for j in range(cols - 1)] + [[len(V) - 1, j, j + 1] for j in range(cols - 1)]
    T = np.array(T); A, E1, E2 = V[T[:, 0]], V[T[:, 1]] - V[T[:, 0]], V[T[:, 2]] - V[T[:, 0]]
    heart = np.array(c["heart"], float)
    def hit(d):
        """Hasta dónde llega la cabeza en esa dirección."""
        p = np.cross(d, E2); det = (E1 * p).sum(1); ok = np.abs(det) > 1e-12; inv = np.where(ok, 1 / np.where(ok, det, 1), 0)
        s = heart - A; u = (s * p).sum(1) * inv; w = np.cross(s, E1); v = (w @ d) * inv; t = (E2 * w).sum(1) * inv
        good = ok & (u >= -1e-6) & (v >= -1e-6) & (u + v <= 1 + 1e-6) & (t > 0)
        return t[good].max() if good.any() else 0.09
    knot = np.array(c["knot"], float)
    world = lambda p: at + np.asarray(p) * unit
    B = c["bun"]
    mid = np.array(B["at"], float)
    ids = h.chain("bun", [world(knot), world(mid)], world(mid + (mid - knot) * 1.0), **B["spring"])
    firm = lambda s, p: {0: 1.0}
    d1 = (knot - heart) / np.linalg.norm(knot - heart)
    for L in c["layers"]:
        for i in range(L["count"]):
            f = (i + 0.5) / L["count"] + rng.uniform(-0.2, 0.2) / L["count"]
            x, y, z = [np.interp(f, L["f"], np.array(L["hairline"], float)[:, n]) for n in range(3)]
            for s in ((1, -1) if L.get("both") else (1,)):
                d0 = np.array([x * s, y, z]) - heart; d0 /= np.linalg.norm(d0)
                n = L.get("rows", 11); g = np.linspace(0, 1, n); w = np.arccos(np.clip(d0 @ d1, -1, 1))
                D = (np.sin((1 - g) * w)[:, None] * d0 + np.sin(g * w)[:, None] * d1) / np.sin(w)
                D[:, 1] += L.get("up", 0.0) * np.sin(g * np.pi); D /= np.linalg.norm(D, axis=1, keepdims=True)
                R = np.array([hit(v) for v in D]); R = gs.softly(R, 0.8)
                lift = (L["lift"] + rng.uniform(-0.0008, 0.0012)) * smooth(0, 0.18, g) * (1 - 0.35 * smooth(0.8, 1, g)) - L.get("sink", 0.002) * (1 - smooth(0, 0.12, g))
                P = heart + D * (R + lift)[:, None]
                side = np.cross(np.gradient(P, axis=0), D); side /= np.linalg.norm(side, axis=1, keepdims=True)
                P = P + side * (np.sin(g * np.pi * rng.uniform(1.2, 2.2) + rng.uniform(0, 6)) * L.get("sway", 0.003) * np.sin(g * np.pi))[:, None]
                wide = L["wide"] * rng.uniform(0.85, 1.2)
                h.lock(world(P), D, wide * unit, L["thick"] * unit * rng.uniform(0.85, 1.2), firm, int(rng.integers(0, 5)), shade=L["shade"] * rng.uniform(0.85, 1.08), long=(0.06, 0.74), cols=4, tip=0.30, root=0.35)
    # El moño: núcleo, vueltas de pelo alrededor y las puntas que salen.
    size, axis = B["size"], mid - knot; axis /= np.linalg.norm(axis)
    e1 = np.cross(axis, [1.0, 0, 0]); e1 /= np.linalg.norm(e1); e2 = np.cross(axis, e1)
    on = lambda s, p: h.along(ids, [-1, 0.0], float((((np.asarray(p) - at) / unit - knot) @ axis) / np.linalg.norm(mid - knot) - 0.6), 0.5)
    h.ball(world(mid), size * 0.80 * unit, on, 0, 0.6)
    g = np.linspace(0, 1, 6)  # El cuello del moño: del cráneo al nudo, apretado.
    for n in range(7):
        a = 2 * np.pi * n / 7; d = e1 * np.cos(a) + e2 * np.sin(a)
        P = knot - axis * 0.010 + axis * (g * (np.linalg.norm(mid - knot) * 0.9 + 0.010))[:, None] + d * np.interp(g, [0, .45, 1], [0.021, 0.0105, size * 0.8])[:, None]
        h.lock(world(P), np.repeat(d[None], 6, 0), 0.0165 * unit, 0.0045 * unit, on, n % 5, shade=0.85, long=(0.1, 0.6), cols=4, tip=0.9, root=1.0)
    for n in range(B["turns"]):  # Vueltas: aros inclinados, cada uno por encima del anterior.
        tilt = np.radians(-38 + 76 * n / (B["turns"] - 1)); ph = rng.uniform(0, 6)
        a = ph + np.linspace(0, 1.25 * np.pi, 11); roll = n * 2.1
        u = e1 * np.cos(roll) + e2 * np.sin(roll); v = np.cross(axis, u)
        lat = axis * np.sin(tilt) * 0.55
        D = np.array([(u * np.cos(k) + (v * np.cos(tilt) + axis * np.sin(tilt)) * np.sin(k)) + lat * 0.5 for k in a]); D /= np.linalg.norm(D, axis=1, keepdims=True)
        h.lock(world(mid + D * size * (0.86 + 0.02 * n)), D, B["wide"] * unit, 0.0052 * unit, on, n % 5, shade=0.95 * rng.uniform(0.85, 1.08), long=(0.08, 0.66), cols=4, tip=0.35, root=0.35)
    for n in range(5):  # Y por encima del remate, para que no se vea el núcleo.
        roll = n * np.pi / 5 + 0.3; u = e1 * np.cos(roll) + e2 * np.sin(roll); v = np.cross(axis, u); off = (n - 2) * 0.16
        D = np.array([axis * np.cos(k) + u * np.sin(k) + v * off * (1 - abs(k) / 2.2) for k in np.linspace(-1.35, 1.35, 9)]); D /= np.linalg.norm(D, axis=1, keepdims=True)
        h.lock(world(mid + D * size * (0.88 + 0.025 * n)), D, B["wide"] * 0.95 * unit, 0.0046 * unit, on, n % 5, shade=0.95 * rng.uniform(0.85, 1.08), long=(0.08, 0.66), cols=4, tip=0.4, root=0.4)
    for n in range(B["tips"]):  # Las puntas chamuscadas: hacia atrás y hacia abajo.
        a = np.radians(-70 + 140 * (n + 0.5) / B["tips"] + rng.uniform(-8, 8))
        d = axis * rng.uniform(0.55, 0.95) + np.array([np.sin(a) * 0.95, -0.55 * np.cos(a) + rng.uniform(-.25, .35), 0]); d /= np.linalg.norm(d)
        s = np.linspace(0, 1, 5); long = B["tip_long"] * rng.uniform(0.7, 1.2)
        P = mid + d * size * 0.62 + d * (s * long)[:, None] + np.array([0, -1.0, 0]) * (s ** 2 * long * 0.35)[:, None]
        o = np.cross(d, np.cross([0, 0, -1.0], d)); o = o if np.linalg.norm(o) > 0.1 else np.array([0, 1.0, 0])
        h.lock(world(P), np.repeat(o[None], 5, 0), 0.0085 * unit, 0.0028 * unit, on, int(5 + n % 3), shade=1.0, long=(0.35, 1.0), cols=5, closed=True, tip=0.1, root=1.0)


if __name__ == "__main__":
    for who in sys.argv[1:]:
        h = Hair(who)
        {"mane": mane, "swept": swept, "volumes": volumes, "none": lambda h: None}[h.c["kind"]](h)
        if "moustache" in h.c: moustache(h)
        if "beard" in h.c: beard(h)
        if "gather" in h.c: gather(h)
        if "forelocks" in h.c: forelocks(h)
        if "ponytail" in h.c: ponytail(h)
        if "curls" in h.c: curls(h)
        if "braid" in h.c: braid(h)
        h.save()
