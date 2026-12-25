"""Genera la voz de Frank (el tití) por síntesis: 100 % original, sin voces ni grabaciones ajenas.
Ejecutar desde G:\\Game:  python tools/gen_frank.py   (o --all para rehacerla toda)

Lee tools/voice_lines.json (lo genera game/tests/export_voice_script.gd) y escribe
game/assets/audio/voice/frank/<id>.wav. Cada línea trae `chirp` (el tono) y `chars` (largo del subtítulo): las frases
largas duran más, para que el subtítulo y el sonido vayan juntos.

Frank ya no silba ni chilla (al jugador le resultaba agudo y molesto): murmura. Es una vocecita redonda, de pecho, entre
300 y 750 Hz, hecha de sílabas blandas («uh-uá», «mrru»), cada una con su boca que se abre y se cierra. Tonos:
  call       llamadas largas que suben, para pedir ayuda      chatter    parloteo tranquilo, como si hablara
  happy      parloteo que sube y un ronroneo contento          sad        quejidos suaves que bajan despacio
  indignant  parloteo más marcado, con resoplidos              squeak     una sola sílaba, de sorpresa
  twitter    bajito, hablando solo                             alarm      dos «¡uh!» cortos, sin gritar
  alarm_talk el susto y enseguida parloteo nervioso            whisper    casi todo aire, para no delatarse
"""
import json
import os
import sys

import numpy as np
from scipy import signal
from scipy.io import wavfile

SR = 44100
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
OUT = os.path.join(ROOT, "game", "assets", "audio", "voice", "frank")
LINES = os.path.join(ROOT, "tools", "voice_lines.json")
# Por encima de esto casi no hay nada: lo que cansa el oído son los agudos.
SOFT_CUTOFF = 2300.0


def smooth(points, n):
    """Curva suave que pasa por `points` (repartidos por igual)."""
    x = np.linspace(0, len(points) - 1, n)
    i = np.clip(x.astype(int), 0, len(points) - 2)
    f = x - i
    f = f * f * (3 - 2 * f)
    p = np.asarray(points, dtype=float)
    return p[i] * (1 - f) + p[i + 1] * f


def syllable(pitch, seconds, rng, gain=1.0, air=0.05, mouth=(0.25, 1.0, 0.35), purr=0.0):
    """Una sílaba: `pitch` son las alturas (Hz) por las que pasa; `mouth`, cuánto se abre la boca (0 a 1)."""
    n = max(int(seconds * SR), 64)
    t = np.arange(n) / SR
    f = smooth(pitch, n) * (1 + 0.012 * np.sin(2 * np.pi * 5.5 * t + rng.uniform(0, 6)))
    phase = 2 * np.pi * np.cumsum(f) / SR
    opening = smooth(mouth, n)
    x = np.zeros(n)
    # Con la boca cerrada solo se oye el tono; al abrirla aparecen los armónicos («m» → «a»).
    centre, second = 520 + 520 * opening, 1050 + 650 * opening
    for k in range(1, 7):
        h = f * k
        body = np.exp(-((h - centre) / 420) ** 2) + 0.35 * opening * np.exp(-((h - second) / 380) ** 2)
        x += np.sin(k * phase) * (body + (0.45 if k == 1 else 0.0)) / k ** 0.6
    if air > 0:
        noise = signal.sosfilt(signal.butter(2, [500, 1900], btype="band", fs=SR, output="sos"), rng.standard_normal(n))
        x += noise * air * 3.0
    if purr > 0:
        x *= 1 - purr * (0.5 + 0.5 * np.sin(2 * np.pi * 24 * t))
    # Entra y se va sin golpe.
    a, r = min(0.03, seconds * 0.3), min(0.08, seconds * 0.45)
    env = np.clip(t / a, 0, 1) * np.clip((seconds - t) / r, 0, 1)
    return x * np.sin(env * np.pi / 2) ** 2 * gain


def place(parts):
    """Junta (inicio en s, sonido) en una sola pista."""
    end = max(int(at * SR) + len(s) for at, s in parts)
    out = np.zeros(end + int(0.05 * SR))
    for at, s in parts:
        i = int(at * SR)
        out[i:i + len(s)] += s
    return out


def babble(seconds, rng, base=460.0, lift=1.0, gain=1.0, pace=1.0, air=0.05, lively=1.0):
    """Parloteo con ritmo de frase: grupos de dos a cuatro sílabas, una pausa, y la última que se alarga."""
    parts, at = [], 0.0
    while at < seconds - 0.08:
        count = int(rng.integers(2, 5))
        start = base * rng.uniform(0.92, 1.12)
        for i in range(count):
            last = i == count - 1
            length = rng.uniform(0.1, 0.16) * pace * (1.6 if last else 1.0)
            f = start * lift ** (i / max(count - 1, 1)) * rng.uniform(1 - 0.09 * lively, 1 + 0.12 * lively)
            top = f * (1 + 0.22 * lively * rng.uniform(0.5, 1.0))
            shape = [f, top, f * 0.88] if rng.random() < 0.65 else [f * 0.85, f, top]
            mouth = (0.15, rng.uniform(0.6, 1.0), 0.1 if last else 0.35)
            parts.append((at, syllable(shape, length, rng, gain * rng.uniform(0.75, 1.0), air, mouth)))
            at += length * 0.92
            if at >= seconds:
                break
        at += rng.uniform(0.11, 0.2) * pace
    return place(parts)


def make(kind, seconds, rng):
    if kind == "call":
        parts, at = [], 0.0
        while at < seconds:
            f, length = rng.uniform(430, 480), rng.uniform(0.34, 0.46)
            parts.append((at, syllable([f, f * 1.12, f * 1.5, f * 1.42], length, rng, mouth=(0.1, 0.8, 1.0, 0.4))))
            at += length + rng.uniform(0.12, 0.2)
        return place(parts)
    if kind == "chatter":
        return babble(seconds, rng)
    if kind == "happy":
        talk = babble(max(seconds - 0.45, 0.4), rng, base=500.0, lift=1.22, lively=1.2)
        f = rng.uniform(360, 400)
        hum = syllable([f, f * 1.18, f * 1.05], 0.5, rng, gain=0.7, mouth=(0.1, 0.3, 0.05), purr=0.55)
        return place([(0.0, talk), (len(talk) / SR + 0.02, hum)])
    if kind == "sad":
        parts, at = [], 0.0
        while at < seconds:
            f, length = rng.uniform(430, 480), rng.uniform(0.4, 0.6)
            parts.append((at, syllable([f, f * 1.05, f * 0.7], length, rng, gain=0.7, air=0.08, mouth=(0.1, 0.5, 0.05))))
            at += length + rng.uniform(0.18, 0.32)
        return place(parts)
    if kind == "indignant":
        parts, at = [], 0.0
        while at < seconds:
            if rng.random() < 0.35:  # «¡Mpf!»
                parts.append((at, syllable([420, 330, 270], 0.17, rng, gain=0.9, air=0.16, mouth=(0.0, 0.25, 0.0))))
                at += 0.25
            else:
                s = babble(rng.uniform(0.35, 0.55), rng, base=440.0, lift=0.9, pace=0.9, lively=1.35)
                parts.append((at, s))
                at += len(s) / SR
        return place(parts)
    if kind == "squeak":
        f = rng.uniform(430, 500)
        return place([(0.0, syllable([f, f * 1.45, f * 1.3], 0.17, rng, mouth=(0.1, 0.9, 0.3))),
                      (0.2, syllable([f * 1.05, f * 0.9], 0.11, rng, gain=0.4, mouth=(0.3, 0.1)))])
    if kind == "twitter":
        return babble(seconds, rng, base=400.0, gain=0.55, pace=1.1, air=0.07, lively=0.8)
    if kind == "alarm":
        return place([(k * 0.17, syllable([620, 740, 560], 0.13, rng, gain=1.0 - 0.2 * k, air=0.12)) for k in range(2)])
    if kind == "whisper":  # Casi todo aire, para no delatarse.
        return babble(seconds, rng, base=360.0, gain=0.35, pace=1.05, air=0.3, lively=0.7)
    if kind == "alarm_talk":  # Susto y, enseguida, parloteo nervioso.
        start = make("alarm", 0.0, rng)
        return place([(0.0, start), (len(start) / SR + 0.03, babble(max(seconds - 0.45, 0.5), rng, base=500.0, pace=0.85, lively=1.2))])
    raise SystemExit("Tono desconocido: %s" % kind)


# Lo fuerte que suena cada tono (media, no pico): que un susto no salte por encima de una frase.
LOUDNESS = {"whisper": 0.045, "twitter": 0.06, "sad": 0.07}


def length_for(line):
    kind, chars = line["chirp"], line.get("chars", 0)
    if kind in ("squeak", "alarm"):
        return 0.0
    if chars <= 0:
        return {"happy": 0.9, "twitter": 0.9, "chatter": 0.8}.get(kind, 0.8)
    return float(np.clip(0.35 + chars * 0.045, 0.8, 3.2))


def finish(x, kind):
    x = signal.sosfilt(signal.butter(2, 180, btype="high", fs=SR, output="sos"), x)
    x = signal.sosfilt(signal.butter(4, SOFT_CUTOFF, btype="low", fs=SR, output="sos"), x)
    # Un poco de aire alrededor (tres ecos cortos y apagados), para que no suene pegado al oído.
    x = np.pad(x, (0, int(0.12 * SR)))
    wet = np.zeros(len(x))
    for ms, g in ((23, 0.16), (41, 0.1), (67, 0.06)):
        d = int(ms / 1000 * SR)
        wet[d:] += x[:-d] * g
    x = x + signal.sosfilt(signal.butter(2, 1400, btype="low", fs=SR, output="sos"), wet)
    loud = np.abs(x) > 0.1 * np.max(np.abs(x))
    x = x * LOUDNESS.get(kind, 0.09) / max(np.sqrt(np.mean(x[loud] ** 2)), 1e-6)
    return np.tanh(x * 1.4) / 1.4


def main():
    redo = "--all" in sys.argv
    with open(LINES, encoding="utf-8") as f:
        data = json.load(f)
    os.makedirs(OUT, exist_ok=True)
    made = 0
    for i, line in enumerate(data.get("frank", [])):
        path = os.path.join(OUT, line["id"] + ".wav")
        if os.path.exists(path) and not redo:
            continue
        rng = np.random.default_rng(100 + i)
        x = finish(make(line["chirp"], length_for(line), rng), line["chirp"])
        wavfile.write(path, SR, (x * 32767).astype(np.int16))
        made += 1
        print("  %-18s %4.2f s  (%s)" % (line["id"], len(x) / SR, line["chirp"]))
    print("Hechos %d." % made)


if __name__ == "__main__":
    main()
