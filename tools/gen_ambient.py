"""Genera los sonidos de ambiente del Paso de Hierro por síntesis (100 % originales, sin licencias).
Ejecutar: python tools/gen_ambient.py  ->  game/assets/audio/ambient/*.wav

- wind_loop.wav: viento en bucle (sin corte al repetirse), con ráfagas suaves.
- river_loop.wav: rumor de agua corriendo, en bucle.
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


if __name__ == "__main__":
    print("Ambiente del Paso de Hierro:")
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
