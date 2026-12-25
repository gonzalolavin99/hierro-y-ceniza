"""Genera los sonidos de ambiente del Paso de Hierro por síntesis (100 % originales, sin licencias).
Ejecutar: python tools/gen_ambient.py  ->  game/assets/audio/ambient/*.wav

- wind_loop.wav: viento en bucle (sin corte al repetirse), con ráfagas suaves.
- river_loop.wav: rumor de agua corriendo, en bucle.
- far_*.wav: lo que se oye lejos en cada zona (ráfagas, hojas, piedras, un hacha, un cubo, una puerta, una tos…).
- wind_high_loop.wav: el viento de la montaña, que silba.
- bird_1..6.wav: cantos cortos de pájaros lejanos (solo se oyen; no son animales del juego).
"""
import os
import sys
import numpy as np
from scipy import signal
from scipy.io import wavfile

SR = 44100
OUT = os.path.join(os.path.dirname(__file__), "..", "game", "assets", "audio", "ambient")
rng = np.random.default_rng(11)


def lowpass(x, f, order=4):
    return signal.sosfilt(signal.butter(order, f, btype="low", fs=SR, output="sos"), x)


def band(x, lo, hi, order=4):
    return signal.sosfilt(signal.butter(order, [lo, hi], btype="band", fs=SR, output="sos"), x)


def smooth_noise(seconds, rate_hz):
    """Curva aleatoria lenta entre 0 y 1 (para modular el viento o el agua)."""
    n = int(seconds * rate_hz) + 4
    points = rng.random(n)
    x = np.linspace(0, n - 3, int(SR * seconds))
    return np.interp(x, np.arange(n), points)


def make_loop(x, fade_seconds=2.0):
    """Funde el final con el principio para que al repetirse no se note el corte."""
    n = int(SR * fade_seconds)
    head = x[:n].copy()
    tail = x[-n:].copy()
    ramp = np.linspace(0.0, 1.0, n)
    x = x[:-n].copy()
    x[:n] = tail * (1.0 - ramp) + head * ramp
    return x


def save(name, x, peak_db=-3.0):
    os.makedirs(OUT, exist_ok=True)
    peak = np.max(np.abs(x)) or 1.0
    x = x / peak * (10 ** (peak_db / 20.0))
    wavfile.write(os.path.join(OUT, name), SR, (x * 32767).astype(np.int16))
    print(f"  {name:18s} {len(x) / SR:5.1f} s")


def wind(seconds=24.0):
    noise = rng.standard_normal(int(SR * seconds))
    low = lowpass(noise, 380)
    mid = band(noise, 300, 1400)
    gust = smooth_noise(seconds, 0.25) ** 2  # Ráfagas lentas.
    whistle = smooth_noise(seconds, 0.12)
    x = low * (0.45 + 0.55 * gust) + mid * 0.35 * gust * whistle
    return make_loop(x)


def river(seconds=20.0):
    noise = rng.standard_normal(int(SR * seconds))
    body = band(noise, 250, 2600)
    bubbles = band(noise, 1800, 5000) * (smooth_noise(seconds, 6.0) ** 3)
    x = body * (0.8 + 0.2 * smooth_noise(seconds, 0.5)) + bubbles * 0.5
    return make_loop(lowpass(x, 4500))


def bird(variant):
    """Un canto corto: 2–5 notas que suben o bajan, con un poco de eco de lejos."""
    r = np.random.default_rng(100 + variant)
    notes = r.integers(2, 6)
    parts = []
    base = r.uniform(2400, 4200)
    for i in range(notes):
        length = r.uniform(0.06, 0.16)
        t = np.arange(int(SR * length)) / SR
        f0 = base * r.uniform(0.85, 1.2)
        f1 = f0 * r.uniform(0.7, 1.4)
        freq = np.linspace(f0, f1, len(t)) + 120 * np.sin(2 * np.pi * r.uniform(20, 45) * t)
        phase = 2 * np.pi * np.cumsum(freq) / SR
        env = np.sin(np.pi * np.linspace(0, 1, len(t))) ** 1.5
        tone = (np.sin(phase) + 0.25 * np.sin(2 * phase)) * env
        parts.append(tone)
        parts.append(np.zeros(int(SR * r.uniform(0.04, 0.12))))
    x = np.concatenate(parts + [np.zeros(int(SR * 0.6))])
    # Lejos: menos agudos y un eco corto.
    x = lowpass(x, 5200)
    delay = int(SR * 0.11)
    echo = np.zeros_like(x)
    echo[delay:] = x[:-delay] * 0.25
    return x + echo


def murmur(seconds=22.0, voices=4):
    """Gente que habla bajo dentro de las casas: se oye que son voces, no lo que dicen."""
    r = np.random.default_rng(500)
    n = int(SR * seconds)
    mix = np.zeros(n)
    for v in range(voices):
        pitch = [95, 118, 175, 205][v % 4]
        track = np.zeros(n)
        at = r.uniform(0, 2.0)
        while at < seconds - 1.0:
            for _ in range(r.integers(3, 9)):  # Una frase: sílabas seguidas, con el tono cayendo.
                length = r.uniform(0.11, 0.24)
                t = np.arange(int(SR * length)) / SR
                f0 = pitch * r.uniform(0.9, 1.12)
                phase = 2 * np.pi * f0 * t
                source = sum(np.sin(phase * k) / k for k in range(1, 14))
                first, second = r.uniform(320, 700), r.uniform(900, 1700)  # La "vocal".
                x = band(source, first * 0.8, first * 1.25) + 0.45 * band(source, second * 0.88, second * 1.14)
                x = x * np.sin(np.pi * np.linspace(0, 1, len(t))) ** 0.8
                i = int(at * SR)
                end = min(i + len(x), n)
                track[i:end] += x[:end - i] * r.uniform(0.6, 1.0)
                at += length * r.uniform(0.85, 1.15)
                if at >= seconds - 0.5:
                    break
            at += r.uniform(0.6, 2.8)
        mix += track * r.uniform(0.6, 1.0)
    x = lowpass(mix, 900)  # Al otro lado de una pared.
    delay = int(SR * 0.06)
    x[delay:] += x[:-delay] * 0.3
    return make_loop(x)


def fortress(seconds=26.0):
    """La fortaleza de lejos: lona que golpea con el viento, una cadena que se mece, maderas que crujen y, muy
    lejos, alguien que martillea hierro. Todo flojo y espaciado."""
    r = np.random.default_rng(900)
    n = int(SR * seconds)
    x = np.zeros(n)

    def add(at, sound, gain):
        i = int(at * SR)
        end = min(i + len(sound), n)
        x[i:end] += sound[:end - i] * gain

    at = 1.0
    while at < seconds - 3.0:  # Lona: dos o tres golpes sordos seguidos.
        for k in range(r.integers(2, 5)):
            t = np.arange(int(SR * 0.16)) / SR
            flap = band(r.standard_normal(len(t)), 120, 900) * np.exp(-t / 0.035) * np.minimum(t / 0.006, 1.0)
            add(at + k * r.uniform(0.13, 0.24), flap, r.uniform(0.35, 0.7))
        at += r.uniform(3.0, 5.5)
    at = 2.6
    while at < seconds - 3.0:  # Cadena: eslabones, agudos y secos.
        for k in range(r.integers(3, 7)):
            t = np.arange(int(SR * 0.12)) / SR
            f = r.uniform(1700, 3100)
            link = sum(np.sin(2 * np.pi * f * h * t) / (j + 1) for j, h in enumerate((1.0, 1.51, 2.27))) * np.exp(-t / 0.022)
            add(at + k * r.uniform(0.07, 0.16), link, r.uniform(0.04, 0.1))
        at += r.uniform(5.0, 8.0)
    for at in (6.5, 15.8, 21.5):  # Un crujido de madera.
        t = np.arange(int(SR * 0.7)) / SR
        rate = 38 + 30 * np.sin(np.pi * t / 0.7)
        creak = band((np.sin(2 * np.pi * np.cumsum(rate) / SR) > 0.93) * r.standard_normal(len(t)), 250, 1300)
        add(at, creak * np.sin(np.pi * t / 0.7), 0.5)
    hammer = np.zeros(n)
    for start in (9.0, 18.5):  # El martillo, detrás de muchos muros.
        for k in range(4):
            t = np.arange(int(SR * 0.9)) / SR
            ring = sum(np.sin(2 * np.pi * f * t) * g for f, g in ((740, 1.0), (1180, 0.6), (1990, 0.3))) * np.exp(-t / 0.12)
            i = int((start + k * 0.95 + r.uniform(-0.03, 0.03)) * SR)
            hammer[i:i + len(ring)] += ring * r.uniform(0.7, 1.0)
    delay = int(SR * 0.19)
    hammer[delay:] += hammer[:-delay] * 0.4
    return make_loop(x + lowpass(hammer, 1500) * 0.16)


def _far(x, cut, delay_s=0.17, mix=0.35):
    """Lejos: sin agudos y con un eco que rebota en las paredes del valle."""
    x = lowpass(np.concatenate([x, np.zeros(int(SR * 0.7))]), cut)
    d = int(SR * delay_s)
    wet = np.zeros_like(x)
    wet[d:] += x[:-d] * mix
    wet[2 * d:] += x[:-2 * d] * mix * 0.5
    return x + wet


def _t(seconds):
    return np.arange(int(SR * seconds)) / SR


def far_gust(r):
    """Una ráfaga que aúlla entre las peñas."""
    s = r.uniform(3.2, 4.6)
    t = _t(s)
    swell = np.sin(np.pi * t / s) ** 2
    f = r.uniform(330, 520) * (1.0 + 0.28 * swell)
    howl = band(r.standard_normal(len(t)), 220, 900) * 0.0
    n = r.standard_normal(len(t))
    for i in range(0, len(t), 2048):
        b, a = signal.iirpeak(f[i], 14, fs=SR)
        howl[i:i + 2048] = signal.lfilter(b, a, n[i:i + 2048])
    return (band(n, 120, 700) * 0.5 + howl * 2.2) * swell


def far_leaves(r):
    """El viento pasa por las copas."""
    s = r.uniform(2.6, 4.0)
    t = _t(s)
    n = band(r.standard_normal(len(t)), 1500, 6500)
    return n * np.sin(np.pi * t / s) ** 1.6 * (0.6 + 0.4 * smooth_noise(s, 9.0)[:len(t)])


def far_branch(r):
    """Una rama que se parte y cae."""
    t = _t(0.9)
    x = band(r.standard_normal(len(t)), 500, 3800) * np.exp(-t / 0.012)
    for _ in range(5):
        i = int(SR * r.uniform(0.12, 0.6))
        x[i:] += 0.3 * band(r.standard_normal(len(t) - i), 700, 3500) * np.exp(-t[:len(t) - i] / 0.03)
    return _far(x, 3200)


def far_pebbles(r):
    """Piedras sueltas que bajan rebotando por la ladera."""
    t = _t(2.4)
    x = np.zeros_like(t)
    at, gap = 0.02, 0.3
    while at < 2.0:
        i = int(at * SR)
        s = t[:len(t) - i]
        f = r.uniform(500, 1500)
        x[i:] += r.uniform(0.3, 1.0) * (1.0 - at / 2.4) * np.sin(2 * np.pi * f * s) * np.exp(-s / 0.014)
        at += gap * r.uniform(0.4, 1.1)
        gap = max(gap * 0.88, 0.05)
    return _far(x, 2600, 0.21)


def far_ice(r):
    """El hielo o la nieve de las cumbres, que se asienta: un trueno sordo y largo."""
    t = _t(3.4)
    n = r.standard_normal(len(t))
    return _far(lowpass(n, 130) * np.clip(t / 0.25, 0, 1) * np.exp(-t / 0.9) * 3.0 + band(n, 200, 900) * np.exp(-t / 0.05) * 0.25, 900, 0.33, 0.5)


def far_hammer(r):
    """Alguien trabaja el hierro, calles más allá: cuatro o cinco golpes con su compás."""
    t = _t(3.6)
    x = np.zeros_like(t)
    beat = r.uniform(0.52, 0.66)
    for k in range(r.integers(4, 6)):
        i = int((0.05 + k * beat + r.uniform(-0.02, 0.02)) * SR)
        s = t[:len(t) - i]
        x[i:] += r.uniform(0.6, 1.0) * sum(g * np.sin(2 * np.pi * f * s) * np.exp(-s / d) for f, g, d in ((880, 1.0, 0.13), (1390, 0.6, 0.09), (2240, 0.35, 0.05)))
    return _far(x, 2400)


def far_axe(r):
    """Un hacha que parte leña."""
    t = _t(3.4)
    x = np.zeros_like(t)
    for k in range(r.integers(2, 4)):
        i = int((0.05 + k * r.uniform(0.95, 1.1)) * SR)
        s = t[:len(t) - i]
        x[i:] += np.sin(2 * np.pi * 210 * s) * np.exp(-s / 0.05) + 0.7 * band(r.standard_normal(len(s)), 400, 2600) * np.exp(-s / 0.02)
    return _far(x, 2200)


def far_bucket(r):
    """El cubo del pozo: baja la polea, golpea y chapotea."""
    t = _t(2.5)
    x = np.zeros_like(t)
    for k in range(9):
        i = int((0.05 + k * 0.12) * SR)
        s = t[:len(t) - i]
        x[i:] += 0.25 * np.sin(2 * np.pi * r.uniform(1150, 1500) * s) * np.exp(-s / 0.018)
    i = int(1.25 * SR)
    s = t[:len(t) - i]
    x[i:] += np.sin(2 * np.pi * 155 * s) * np.exp(-s / 0.07) + 0.8 * band(r.standard_normal(len(s)), 350, 2300) * np.exp(-s / 0.16)
    return _far(x, 2600, 0.12)


def far_door(r):
    """Una puerta que se cierra calle abajo."""
    t = _t(0.9)
    x = np.sin(2 * np.pi * r.uniform(88, 120) * t) * np.exp(-t / 0.09) + 0.6 * band(r.standard_normal(len(t)), 200, 1400) * np.exp(-t / 0.035)
    return _far(x, 1500)


def far_flap(r):
    """Una lona que da en el viento."""
    t = _t(1.5)
    x = np.zeros_like(t)
    at = 0.02
    for _ in range(r.integers(3, 6)):
        i = int(at * SR)
        s = t[:len(t) - i]
        x[i:] += r.uniform(0.4, 1.0) * band(r.standard_normal(len(s)), 110, 950) * np.exp(-s / 0.045) * np.minimum(s / 0.008, 1.0)
        at += r.uniform(0.13, 0.27)
    return _far(x, 1900, 0.1, 0.2)


def far_spoon(r):
    """Una cuchara en un cuenco de barro: alguien come."""
    t = _t(1.9)
    x = np.zeros_like(t)
    at = 0.03
    f = r.uniform(1150, 1500)
    while at < 1.4:
        i = int(at * SR)
        s = t[:len(t) - i]
        x[i:] += r.uniform(0.3, 0.9) * (np.sin(2 * np.pi * f * s) + 0.4 * np.sin(2 * np.pi * f * 2.6 * s)) * np.exp(-s / 0.028)
        at += r.uniform(0.16, 0.5)
    return _far(x, 3400, 0.05, 0.2)


def far_cough(r):
    """Una tos cansada, detrás de una pared. Dos o tres golpes de aire, sin dramatismo."""
    t = _t(1.7)
    x = np.zeros_like(t)
    pitch = r.uniform(120, 200)
    for k in range(r.integers(2, 4)):
        i = int((0.05 + k * r.uniform(0.36, 0.44)) * SR)
        s = t[:len(t) - i]
        env = np.minimum(s / 0.012, 1.0) * np.exp(-s / 0.085)
        breath = band(r.standard_normal(len(s)), 450, 1500) + 0.5 * band(r.standard_normal(len(s)), 1500, 2600)
        voice = band(np.sign(np.sin(2 * np.pi * pitch * s * (1.0 - 0.3 * s))), 350, 1100)
        x[i:] += (breath + 0.35 * voice) * env * (1.0 - 0.2 * k)
    return _far(x, 1100, 0.06, 0.3)


def far_creak(r):
    """Una viga o una rueda de madera que se queja: chasquidos muy seguidos cuyo ritmo sube y baja."""
    n = int(SR * r.uniform(0.9, 1.6))
    t = np.arange(n) / SR
    rate = r.uniform(26, 46) * (1.0 + 0.5 * np.sin(np.pi * t / t[-1]))
    ticks = (np.diff(np.floor(np.cumsum(rate) / SR), prepend=0) > 0).astype(float) * r.uniform(0.6, 1.0, n)
    x = band(ticks, 280, 900, 2) + 0.5 * band(ticks, 1100, 1900, 2)
    return lowpass(np.concatenate([x * np.sin(np.pi * t / t[-1]) ** 0.7, np.zeros(SR // 3)]), 2400)


def far_trunk(r):
    """Dos troncos que se rozan con el viento: un gemido grave."""
    n = int(SR * r.uniform(1.4, 2.4))
    t = np.arange(n) / SR
    f = r.uniform(120, 190) * (1.0 + 0.12 * np.sin(2 * np.pi * r.uniform(0.4, 0.9) * t + r.uniform(0, 6)))
    saw = signal.sawtooth(2 * np.pi * np.cumsum(f) / SR)
    x = band(saw, 180, 760, 2) * (0.35 + 0.65 * smooth_noise(n / SR, 7.0)[:n]) + 0.05 * band(r.standard_normal(n), 300, 1500)
    return np.concatenate([x * np.sin(np.pi * t / t[-1]) ** 1.4, np.zeros(SR // 4)])


def far_cowbell(r):
    """Un cencerro a lo lejos: dos o tres golpes flojos y desiguales. Donde nadie está enfermo, alguien saca a las cabras."""
    x = np.zeros(int(SR * 2.4))
    base = r.uniform(520, 760)
    at = 0.0
    for _ in range(int(r.integers(2, 6))):
        t = np.arange(int(SR * 0.6)) / SR
        hit = sum(a * np.sin(2 * np.pi * base * k * t) * np.exp(-t / d) for k, a, d in ((1.0, 1.0, 0.13), (1.52, 0.6, 0.09), (2.31, 0.35, 0.05), (3.4, 0.2, 0.03)))
        i = int(SR * at)
        x[i:i + len(hit)] += (hit * r.uniform(0.3, 1.0))[:len(x) - i]
        at += r.uniform(0.16, 0.5)
        if at > 1.8:
            break
    return lowpass(x, 3000)


def far_snowfall(r):
    """La nieve que resbala de una rama y cae: roce y un golpe sordo."""
    n = int(SR * 1.5)
    t = np.arange(n) / SR
    noise = r.standard_normal(n)
    slide = band(noise, 700, 3400) * np.clip(t / 0.5, 0, 1) ** 2 * (t < 0.62)
    s = np.clip(t - 0.62, 0, None)
    thud = (s > 0) * (np.sin(2 * np.pi * 62 * s) * np.exp(-s / 0.09) * 1.6 + lowpass(noise, 520) * np.exp(-s / 0.14) * 1.4)
    return lowpass(slide * 0.5 + thud, 3600)


def far_drip(r):
    """Gotas que caen en agua quieta, bajo piedra."""
    x = np.zeros(int(SR * 2.2))
    at = 0.02
    while at < 1.5:
        t = np.arange(int(SR * 0.2)) / SR
        f = r.uniform(700, 1300) * (1.0 + 1.6 * t / 0.2)
        drop = np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t / 0.028) * r.uniform(0.3, 1.0)
        i = int(SR * at)
        x[i:i + len(drop)] += drop
        at += r.uniform(0.25, 0.9)
    d = int(SR * 0.09)
    for k in range(1, 4):
        x[d * k:] += x[:-d * k] * 0.22 / k
    return x


def falls(seconds=20.0):
    """Una cascada: mucho cuerpo grave, el golpe del agua en la poza y salpicaduras por encima."""
    r = np.random.default_rng(1300)
    n = r.standard_normal(int(SR * seconds))
    x = band(n, 60, 420, 2) * (0.85 + 0.15 * smooth_noise(seconds, 1.4)) * 1.5
    x += band(n, 420, 2400, 2) * (0.7 + 0.3 * smooth_noise(seconds, 3.0)) * 0.8
    x += band(n, 2400, 7000, 2) * smooth_noise(seconds, 9.0) ** 2 * 0.4
    return make_loop(x)


FAR = {"gust": (far_gust, 4), "leaves": (far_leaves, 4), "branch": (far_branch, 3), "pebbles": (far_pebbles, 3), "ice": (far_ice, 3), "hammer": (far_hammer, 3),
       "axe": (far_axe, 3), "bucket": (far_bucket, 3), "door": (far_door, 3), "flap": (far_flap, 3), "spoon": (far_spoon, 4), "cough": (far_cough, 4),
       "creak": (far_creak, 4), "trunk": (far_trunk, 3), "cowbell": (far_cowbell, 4), "snowfall": (far_snowfall, 3), "drip": (far_drip, 4)}


def wind_high(seconds=24.0):
    """El viento de la montaña: más hueco que el de abajo y con un silbido que sube y baja."""
    r = np.random.default_rng(1200)
    n = r.standard_normal(int(SR * seconds))
    gust = smooth_noise(seconds, 0.3)
    out = lowpass(n, 320) * (0.5 + 0.5 * gust)
    for base, amount in ((410, 1.1), (640, 0.6)):
        drift = smooth_noise(seconds, 0.35)
        tone = np.zeros_like(n)
        zi = None
        for i in range(0, len(n), 1024):
            b, a = signal.iirpeak(base * (0.85 + 0.35 * drift[i]), 11, fs=SR)
            if zi is None:
                zi = np.zeros(2)
            tone[i:i + 1024], zi = signal.lfilter(b, a, n[i:i + 1024], zi=zi)
        out += tone * amount * drift ** 2
    return make_loop(out)


def far_all():
    for i, (name, (fn, count)) in enumerate(FAR.items()):
        for v in range(1, count + 1):
            save(f"far_{name}_{v}.wav", fn(np.random.default_rng(2000 + i * 20 + v)), peak_db=-5.0)
    save("wind_high_loop.wav", wind_high())
    save("falls_loop.wav", falls())


if __name__ == "__main__":
    print("Ambiente del Paso de Hierro:")
    if "far" in sys.argv[1:]:  # Solo lo que se oye lejos y el viento de la montaña.
        far_all()
        sys.exit()
    if "fortress" in sys.argv[1:]:  # Solo la fortaleza.
        save("fortress_loop.wav", fortress(), peak_db=-6.0)
        sys.exit()
    if "murmur" in sys.argv[1:]:  # Solo el murmullo.
        save("murmur_loop.wav", murmur(), peak_db=-6.0)
        sys.exit()
    save("murmur_loop.wav", murmur(), peak_db=-6.0)
    save("fortress_loop.wav", fortress(), peak_db=-6.0)
    save("wind_loop.wav", wind())
    save("river_loop.wav", river())
    for v in range(1, 7):
        save(f"bird_{v}.wav", bird(v), peak_db=-6.0)
    far_all()
