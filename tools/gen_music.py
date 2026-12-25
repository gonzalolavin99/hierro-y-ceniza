"""Genera la música del juego por síntesis (100 % original, sin licencias).
Ejecutar: python tools/gen_music.py  ->  game/assets/audio/music/varga_duel_1.wav, varga_duel_2.wav,
prologue_hall.wav (el salón del Regente) y prologue_sting.wav (la nota final que no cuadra), bram_duel_1/2.wav…
`python tools/gen_music.py bram` genera solo la música de Bram; `… montana`, la de la Montaña Alta (Ilse y exploración);
`… rio`, la de la Ciudad del Río (Orme y exploración); `… frontera`, la de la Frontera (Aren, finales y créditos).

Mezcla de Europa y Japón (D3): tambores graves tipo taiko, un bordón grave de fondo y una melodía de
cuerda pulsada en modo frigio (re, mi bemol, fa, sol, la, si bemol, do), tensa y oscura.
- Fase 1: 96 pulsos por minuto, tambor cada pulso, melodía espaciada.
- Fase 2: la misma pieza, con el doble de tambores, redobles y la melodía una octava más arriba y más densa.
Las dos duran lo mismo y empiezan en el mismo compás: el juego pasa de una a otra sin cortar el ritmo.
Cada archivo es un bucle exacto (16 compases).
"""
import os
import sys
import numpy as np
from scipy import signal
from scipy.io import wavfile

SR = 22050
BPM = 96.0
BEAT = 60.0 / BPM
BARS = 16
LENGTH = int(SR * BEAT * 4 * BARS)
OUT = os.path.join(os.path.dirname(__file__), "..", "game", "assets", "audio", "music")
rng = np.random.default_rng(11)

# Modo frigio sobre re (D): semitonos desde re.
PHRYGIAN = [0, 1, 3, 5, 7, 8, 10]
D2 = 73.42


def note_freq(degree, octave=0):
    """Grado de la escala (puede ser negativo o > 6) a hercios, desde re2."""
    o, d = divmod(degree, 7)
    return D2 * 2 ** (octave + o + PHRYGIAN[d] / 12.0)


def t_axis(seconds):
    return np.arange(int(SR * seconds)) / SR


def lowpass(x, f):
    return signal.sosfilt(signal.butter(4, f, btype="low", fs=SR, output="sos"), x)


def place(track, sound, at_seconds, gain=1.0):
    start = int(at_seconds * SR) % LENGTH
    end = start + len(sound)
    if end <= LENGTH:
        track[start:end] += sound * gain
    else:  # Da la vuelta al final (bucle exacto).
        first = LENGTH - start
        track[start:] += sound[:first] * gain
        track[:end - LENGTH] += sound[first:] * gain


def taiko(big=True):
    t = t_axis(1.2 if big else 0.5)
    f0, f1 = (95.0, 48.0) if big else (190.0, 110.0)
    freq = f1 + (f0 - f1) * np.exp(-t / 0.05)
    phase = 2 * np.pi * np.cumsum(freq) / SR
    body = np.sin(phase) * np.exp(-t / (0.38 if big else 0.12))
    skin = lowpass(rng.standard_normal(len(t)), 900.0 if big else 2500.0) * np.exp(-t / 0.03) * 0.5
    return (body + skin) * (1.0 if big else 0.45)


def rim():
    t = t_axis(0.12)
    return lowpass(rng.standard_normal(len(t)), 5000.0) * np.exp(-t / 0.015) * 0.25


def pluck(freq, seconds=1.6, brightness=0.996):
    """Cuerda pulsada (Karplus-Strong): suena a laúd / koto."""
    n = int(SR * seconds)
    period = max(int(SR / freq), 2)
    buf = rng.uniform(-1, 1, period)
    out = np.zeros(n)
    for i in range(n):
        out[i] = buf[i % period]
        buf[i % period] = brightness * 0.5 * (buf[i % period] + buf[(i + 1) % period])
    return out * np.exp(-np.arange(n) / (SR * seconds * 0.5)) * 0.5


def drone():
    t = np.arange(LENGTH) / SR
    slow = 0.75 + 0.25 * np.sin(2 * np.pi * t / (BEAT * 16))
    tone = np.zeros(LENGTH)
    for f, a in [(D2 / 2, 0.5), (D2, 0.35), (D2 * 1.5, 0.18), (D2 * 2, 0.08)]:
        tone += a * np.sin(2 * np.pi * f * t + rng.uniform(0, 6))
    return lowpass(tone, 400.0) * slow * 0.35


# Melodía de 8 compases (grado de escala, pulso en el compás, compás); se repite dos veces.
MELODY = [
    (4, 0, 0), (5, 1.5, 0), (4, 2.5, 0), (1, 3, 0),
    (0, 0, 1), (1, 2, 1),
    (4, 0, 2), (6, 1, 2), (7, 1.5, 2), (6, 2.5, 2), (4, 3, 2),
    (5, 0, 3), (4, 2, 3), (1, 3.5, 3),
    (0, 0, 4), (2, 1, 4), (4, 1.5, 4), (5, 2.5, 4),
    (4, 0, 5), (1, 1, 5), (0, 2, 5),
    (-1, 0, 6), (0, 1.5, 6), (1, 2.5, 6), (3, 3, 6),
    (1, 0, 7), (0, 2, 7),
]


def build(phase):
    mix = drone()
    drums = np.zeros(LENGTH)
    for bar in range(BARS):
        for beat in range(4):
            at = (bar * 4 + beat) * BEAT
            if beat in (0, 2) or phase == 2:
                place(drums, taiko(True), at, 1.0 if beat == 0 else 0.7)
            if phase == 1 and beat == 3 and bar % 2 == 1:
                place(drums, taiko(False), at + BEAT * 0.5, 0.8)
            if phase == 2:
                place(drums, taiko(False), at + BEAT * 0.5, 0.7)
                place(drums, rim(), at + BEAT * 0.75, 1.0)
        if phase == 2 and bar % 4 == 3:  # Redoble al final de cada frase.
            for k in range(8):
                place(drums, taiko(False), (bar * 4 + 3) * BEAT + k * BEAT / 8, 0.4 + k * 0.06)
    melody = np.zeros(LENGTH)
    octave = 2 if phase == 1 else 3
    for rep in range(2):
        for degree, beat, bar in MELODY:
            at = ((rep * 8 + bar) * 4 + beat) * BEAT
            place(melody, pluck(note_freq(degree, octave)), at, 0.9)
            if phase == 2:  # Eco a la octava baja, medio pulso después: más denso.
                place(melody, pluck(note_freq(degree, octave - 1), 1.0), at + BEAT * 0.5, 0.45)
    mix = mix + drums * 0.8 + melody * 0.55
    # Un poco de sala (eco corto) para que no suene seco.
    echo = np.zeros(LENGTH)
    delay = int(SR * 0.19)
    echo[delay:] = mix[:-delay] * 0.22
    mix = mix + echo
    return mix / np.max(np.abs(mix)) * 0.85


# --- Prólogo, versión 2: el salón del Regente (cálido, esperanzado) y la nota final que no cuadra ---------
# Re mayor, 70 ppm, 16 compases. Cuerdas suaves de fondo, laúd en arpegios y una flauta sencilla en la
# segunda mitad. Nada de tensión: el jugador tiene que creer al Regente. Bucle exacto.
HALL_BPM = 70.0
HALL_BEAT = 60.0 / HALL_BPM
HALL_BARS = 16
HALL_LENGTH = int(SR * HALL_BEAT * 4 * HALL_BARS)
D3 = 146.83
# Acordes (semitonos desde re3): I vi IV V I iii IV V | vi IV I V IV I V I
HALL_CHORDS = [[0, 4, 7], [-3, 0, 4], [-7, -3, 0], [-5, -1, 2], [0, 4, 7], [-6, -3, 1], [-7, -3, 0], [-5, -1, 2],
               [-3, 0, 4], [-7, -3, 0], [0, 4, 7], [-5, -1, 2], [-7, -3, 0], [0, 4, 7], [-5, -1, 2], [0, 4, 7]]
# Melodía (semitonos desde re4, pulso, compás) para la segunda mitad.
HALL_MELODY = [(4, 0, 8), (2, 2, 8), (0, 0, 9), (-1, 2, 9), (2, 0, 10), (4, 1, 10), (7, 2, 10),
               (5, 0, 11), (4, 2, 11), (2, 0, 12), (0, 2, 12), (4, 0, 13), (2, 2, 13), (-1, 0, 14), (0, 0, 15)]


def semi(base, n):
    return base * 2 ** (n / 12.0)


def place_in(track, sound, at_seconds, length, gain=1.0):
    start = int(at_seconds * SR) % length
    end = start + len(sound)
    if end <= length:
        track[start:end] += sound * gain
    else:
        first = length - start
        track[start:] += sound[:first] * gain
        track[:end - length] += sound[first:] * gain


def soft_pad(freqs, seconds):
    t = t_axis(seconds)
    env = np.minimum(1.0, t / 0.9) * np.minimum(1.0, (seconds - t) / 0.9)
    x = np.zeros(len(t))
    for f in freqs:
        for detune in (0.997, 1.003):
            x += np.sin(2 * np.pi * f * detune * t + rng.uniform(0, 6)) * 0.5
            x += np.sin(2 * np.pi * f * 2 * detune * t) * 0.12
    return lowpass(x * env, 1800.0) / max(len(freqs), 1)


def flute(freq, seconds):
    t = t_axis(seconds)
    vib = 1.0 + 0.006 * np.sin(2 * np.pi * 5.2 * t) * np.minimum(1.0, t / 0.4)
    phase = 2 * np.pi * np.cumsum(freq * vib) / SR
    env = np.minimum(1.0, t / 0.12) * np.exp(-np.maximum(t - seconds * 0.6, 0) / 0.25)
    breath = lowpass(rng.standard_normal(len(t)), 3000.0) * 0.03
    return (np.sin(phase) + 0.18 * np.sin(2 * phase) + breath) * env


def build_hall():
    mix = np.zeros(HALL_LENGTH)
    bar_s = HALL_BEAT * 4
    for bar, chord in enumerate(HALL_CHORDS):
        at = bar * bar_s
        place_in(mix, soft_pad([semi(D3, n) for n in chord] + [semi(D3, chord[0] - 12)], bar_s + 0.9), at, HALL_LENGTH, 0.55)
        # Laúd: arpegio en corcheas (raíz, tercera, quinta, octava…).
        notes = [chord[0], chord[1], chord[2], chord[0] + 12, chord[2], chord[1], chord[2], chord[0] + 12]
        for k, n in enumerate(notes):
            place_in(mix, pluck(semi(D3, n), 1.4, 0.995), at + k * HALL_BEAT * 0.5, HALL_LENGTH, 0.32)
    for n, beat, bar in HALL_MELODY:
        place_in(mix, flute(semi(D3 * 2, n), HALL_BEAT * 1.8), (bar * 4 + beat) * HALL_BEAT, HALL_LENGTH, 0.22)
    echo = np.zeros(HALL_LENGTH)
    d = int(SR * 0.31)
    echo[d:] = mix[:-d] * 0.25
    mix = mix + echo
    return mix / np.max(np.abs(mix)) * 0.7


def build_sting(seconds=7.0):
    """La nota que no cuadra: re grave y mi bemol juntos, cuerdas con trémolo, que crecen y se apagan."""
    t = t_axis(seconds)
    env = np.minimum(1.0, t / 2.5) * np.exp(-np.maximum(t - 3.5, 0) / 1.2)
    trem = 0.8 + 0.2 * np.sin(2 * np.pi * 6.0 * t)
    x = np.zeros(len(t))
    for f, a in [(73.42, 1.0), (77.78, 0.8), (36.71, 0.6), (155.56, 0.25)]:
        for h, ha in [(1, 1.0), (2, 0.35), (3, 0.15)]:
            x += a * ha * np.sin(2 * np.pi * f * h * t + rng.uniform(0, 6))
    x = lowpass(x * env * trem, 900.0)
    return x / np.max(np.abs(x)) * 0.6


# --- Exploración del Paso de Hierro (Cimientos): muy suave, y una capa de tensión aparte que entra cuando un
# enemigo te descubre. Mismo tempo y duración: la capa encaja encima en el mismo punto del compás.
EXPLORE_BPM = 72.0
EXPLORE_BEAT = 60.0 / EXPLORE_BPM
EXPLORE_LENGTH = int(SR * EXPLORE_BEAT * 4 * 16)
# Acordes (semitonos sobre re3) de 2 compases cada uno: re menor, si bemol, sol menor, la (frigio, sobrio).
EXPLORE_CHORDS = [[0, 3, 7], [-4, 0, 3], [-7, -4, 0], [-5, -1, 2]]


def build_explore():
    mix = np.zeros(EXPLORE_LENGTH)
    bar_s = EXPLORE_BEAT * 4
    for i in range(8):
        chord = EXPLORE_CHORDS[i % 4]
        at = i * 2 * bar_s
        place_in(mix, soft_pad([semi(D3, n) for n in chord], bar_s * 2 + 0.9), at, EXPLORE_LENGTH, 0.35)
        # Unas pocas notas de laúd, sueltas (mucho silencio entre ellas).
        for k, (n, beat) in enumerate([(chord[0] + 12, 0), (chord[2], 2.5), (chord[1] + 12, 5), (chord[0], 6.5)]):
            if (i + k) % 3 != 2:
                place_in(mix, pluck(semi(D3, n), 2.2, 0.996), at + beat * EXPLORE_BEAT, EXPLORE_LENGTH, 0.22)
    echo = np.zeros(EXPLORE_LENGTH)
    d = int(SR * 0.42)
    echo[d:] = mix[:-d] * 0.3
    mix = lowpass(mix + echo, 2600.0)
    return mix / np.max(np.abs(mix)) * 0.55


def build_tension():
    """Capa de tensión: tambor grave en cada compás, pulso de aro y un zumbido bajo que respira."""
    mix = np.zeros(EXPLORE_LENGTH)
    t = np.arange(EXPLORE_LENGTH) / SR
    hum = sum(a * np.sin(2 * np.pi * f * t + rng.uniform(0, 6)) for f, a in [(D2 / 2, 0.5), (D2, 0.3), (D2 * 1.06, 0.15)])
    mix += lowpass(hum, 300.0) * (0.7 + 0.3 * np.sin(2 * np.pi * t / (EXPLORE_BEAT * 8))) * 0.4
    for bar in range(16):
        at = bar * 4 * EXPLORE_BEAT
        place_in(mix, taiko(True), at, EXPLORE_LENGTH, 0.7)
        place_in(mix, taiko(False), at + 2.5 * EXPLORE_BEAT, EXPLORE_LENGTH, 0.5)
        for beat in (1, 3):
            place_in(mix, rim(), at + beat * EXPLORE_BEAT, EXPLORE_LENGTH, 0.8)
    return mix / np.max(np.abs(mix)) * 0.6


# --- Bram, el Carcelero: lento y pesado -------------------------------------------------------------------
# 72 ppm, 12 compases (40 s). Un golpe enorme por compás, como un paso, eslabones que chocan y una línea muy
# grave que arrastra. Fase 2: mismo compás, el doble de golpes y la melodía de laúd encima. Bucle exacto.
BRAM_BEAT = 60.0 / 72.0
BRAM_BARS = 12
BRAM_LENGTH = int(round(SR * BRAM_BEAT * 4 * BRAM_BARS))
# Línea grave (grado de la escala, compás); cada nota dura un compás.
BRAM_BASS = [0, 0, 1, 0, -1, 0, 3, 1, 0, 0, 4, 1]
# Melodía de la fase 2 (grado, pulso, compás).
BRAM_MELODY = [(4, 0, 0), (3, 1.5, 0), (1, 3, 0), (0, 0, 1), (4, 0, 2), (5, 2, 2), (4, 0, 3), (1, 2, 3),
               (0, 0, 4), (1, 1, 4), (3, 2, 4), (4, 0, 5), (7, 0, 6), (6, 1.5, 6), (5, 3, 6), (4, 0, 7), (1, 2, 7),
               (0, 0, 8), (0, 2, 8), (1, 0, 9), (3, 2, 9), (4, 0, 10), (3, 1, 10), (1, 2, 10), (0, 0, 11)]


def bram_drum(seconds=2.0):
    """Golpe más grave y largo que el taiko de Varga: el paso de un gigante."""
    t = t_axis(seconds)
    freq = 36.0 + 44.0 * np.exp(-t / 0.06)
    body = np.sin(2 * np.pi * np.cumsum(freq) / SR) * np.exp(-t / 0.55)
    dust = lowpass(rng.standard_normal(len(t)), 500.0) * np.exp(-t / 0.08) * 0.8
    return body + dust


def links(count=4):
    """Eslabones que chocan (metal corto y seco)."""
    t = t_axis(0.6)
    x = np.zeros(len(t))
    for k in range(count):
        s = np.clip(t - k * 0.055 - rng.uniform(0, 0.02), 0, None)
        f = rng.uniform(1100, 2100)
        for ratio, amp in ((1.0, 0.5), (2.31, 0.25), (3.9, 0.12)):
            x += amp * np.sin(2 * np.pi * f * ratio * s) * np.exp(-s / 0.05) * (s > 0)
    return x * 0.25


def growl(freq, seconds):
    """Cuerda grave frotada, casi un gruñido."""
    t = t_axis(seconds)
    x = np.zeros(len(t))
    for k in range(1, 9):
        x += np.sin(2 * np.pi * freq * k * (1 + 0.002 * np.sin(2 * np.pi * 0.7 * t + k)) * t) / k
    env = np.minimum(1.0, t / 0.35) * np.minimum(1.0, (seconds - t) / 0.4)
    return lowpass(x, 420.0) * env


def build_bram(phase):
    mix = np.zeros(BRAM_LENGTH)
    bar_s = BRAM_BEAT * 4
    for bar in range(BRAM_BARS):
        at = bar * bar_s
        place_in(mix, growl(note_freq(BRAM_BASS[bar], -1), bar_s + 0.3), at, BRAM_LENGTH, 0.42)
        place_in(mix, bram_drum(), at, BRAM_LENGTH, 1.0)
        place_in(mix, bram_drum(1.4), at + BRAM_BEAT * 2.5, BRAM_LENGTH, 0.55)
        place_in(mix, links(), at + BRAM_BEAT * 3.0, BRAM_LENGTH, 0.8)
        if phase == 2:
            for beat in (1.0, 2.0, 3.0):
                place_in(mix, taiko(True), at + BRAM_BEAT * beat, BRAM_LENGTH, 0.5)
            for beat in (0.5, 1.5, 2.25, 3.5):
                place_in(mix, taiko(False), at + BRAM_BEAT * beat, BRAM_LENGTH, 0.6)
            place_in(mix, links(6), at + BRAM_BEAT * 1.0, BRAM_LENGTH, 0.8)
    if phase == 2:
        for degree, beat, bar in BRAM_MELODY:
            at = (bar * 4 + beat) * BRAM_BEAT
            place_in(mix, pluck(note_freq(degree, 2), 1.8), at, BRAM_LENGTH, 0.6)
            place_in(mix, pluck(note_freq(degree, 1), 1.8), at, BRAM_LENGTH, 0.45)
    # Sala de piedra: ecos que también dan la vuelta (el bucle no se nota).
    mix = mix + np.roll(mix, int(SR * 0.23)) * 0.22 + np.roll(mix, int(SR * 0.41)) * 0.1
    return mix / np.max(np.abs(mix)) * 0.85


def write_bram():
    for phase in (1, 2):
        path = os.path.join(OUT, "bram_duel_%d.wav" % phase)
        wavfile.write(path, SR, (build_bram(phase) * 32767).astype(np.int16))
        print("  %s  %.1f s" % (os.path.basename(path), BRAM_LENGTH / SR))


# --- Ilse, la Cazadora: frío y espera ------------------------------------------------------------------------
# 84 ppm, 12 compases. Fase 1: casi vacía: una quinta abierta que respira, una flauta lejana, notas pulsadas sueltas y
# un tambor pequeño, como pasos en la nieve. Fase 2: mismo compás, con pulso corrido de tambores y la cuerda repetida.
ILSE_BEAT = 60.0 / 84.0
ILSE_BARS = 12
ILSE_LENGTH = int(round(SR * ILSE_BEAT * 4 * ILSE_BARS))
# Flauta (grado, pulso, compás, pulsos que dura).
ILSE_FLUTE = [(4, 0, 0, 3), (5, 3, 0, 1), (4, 0, 1, 4), (1, 0, 3, 2), (0, 2, 3, 4), (4, 0, 5, 2), (6, 2, 5, 2), (7, 0, 6, 4),
              (5, 0, 8, 2), (4, 2, 8, 2), (1, 0, 9, 3), (0, 0, 10, 5)]
ILSE_PLUCK = [0, 4, 1, 4, 0, 5, 4, 1, 3, 1, 0, -1]


def build_ilse(phase):
    mix = np.zeros(ILSE_LENGTH)
    bar_s = ILSE_BEAT * 4
    for bar in range(ILSE_BARS):
        at = bar * bar_s
        root = -4 if bar % 6 == 3 else 0
        place_in(mix, soft_pad([semi(D3 / 2, root), semi(D3, root - 5), semi(D3, root)], bar_s + 0.9), at, ILSE_LENGTH, 0.5)
        place_in(mix, taiko(False), at, ILSE_LENGTH, 0.8)
        place_in(mix, taiko(False), at + ILSE_BEAT * 0.5, ILSE_LENGTH, 0.45)
        place_in(mix, rim(), at + ILSE_BEAT * 2.5, ILSE_LENGTH, 1.2)
        place_in(mix, pluck(note_freq(ILSE_PLUCK[bar], 1), 2.4), at + ILSE_BEAT * 2.0, ILSE_LENGTH, 0.55)
        if phase == 2:
            for beat in (0.0, 1.5, 2.0, 3.5):
                place_in(mix, taiko(True), at + ILSE_BEAT * beat, ILSE_LENGTH, 0.75)
            for k in range(8):  # La cuerda corre: corcheas sobre dos notas.
                degree = ILSE_PLUCK[bar] if k % 2 == 0 else 4
                place_in(mix, pluck(note_freq(degree, 2), 0.7, 0.99), at + ILSE_BEAT * 0.5 * k, ILSE_LENGTH, 0.42 if k % 4 else 0.6)
            place_in(mix, rim(), at + ILSE_BEAT * 0.75, ILSE_LENGTH, 1.2)
    for degree, beat, bar, long in ILSE_FLUTE:
        place_in(mix, flute(note_freq(degree, 2 if phase == 1 else 3), ILSE_BEAT * long + 0.5), (bar * 4 + beat) * ILSE_BEAT, ILSE_LENGTH, 0.3 if phase == 1 else 0.2)
    # Eco largo de montaña, que también da la vuelta.
    mix = mix + np.roll(mix, int(SR * 0.36)) * 0.28 + np.roll(mix, int(SR * 0.74)) * 0.14
    return mix / np.max(np.abs(mix)) * 0.85


# --- Exploración de la Montaña Alta: mismo tempo y duración que la del Paso (así sirve la misma capa de tensión).
# Quintas abiertas, casi nada de laúd y una flauta sola muy de vez en cuando.
MOUNTAIN_FLUTE = [(7, 0, 2, 3), (5, 3, 2, 1), (4, 0, 3, 4), (1, 0, 7, 2), (3, 2, 7, 2), (4, 0, 8, 5), (6, 0, 12, 2), (4, 2, 12, 2), (0, 0, 13, 5)]


def build_mountain():
    mix = np.zeros(EXPLORE_LENGTH)
    bar_s = EXPLORE_BEAT * 4
    for i, root in enumerate([0, 0, -4, -5, 0, -2, -4, 0]):
        at = i * 2 * bar_s
        place_in(mix, soft_pad([semi(D3 / 2, root), semi(D3 / 2, root + 7), semi(D3, root + 2)], bar_s * 2 + 0.9), at, EXPLORE_LENGTH, 0.4)
        place_in(mix, pluck(semi(D3, root), 2.6, 0.997), at + 4.0 * EXPLORE_BEAT, EXPLORE_LENGTH, 0.2)
    for degree, beat, bar, long in MOUNTAIN_FLUTE:
        place_in(mix, flute(note_freq(degree, 2), EXPLORE_BEAT * long + 0.4), (bar * 4 + beat) * EXPLORE_BEAT, EXPLORE_LENGTH, 0.13)
    mix = mix + np.roll(mix, int(SR * 0.5)) * 0.35 + np.roll(mix, int(SR * 1.0)) * 0.15
    mix = lowpass(mix, 2400.0)
    return mix / np.max(np.abs(mix)) * 0.55


def write_mountain():
    for name, data in (("ilse_duel_1", build_ilse(1)), ("ilse_duel_2", build_ilse(2)), ("mountain_explore", build_mountain())):
        wavfile.write(os.path.join(OUT, name + ".wav"), SR, (data * 32767).astype(np.int16))
        print("  %s  %.1f s" % (name, len(data) / SR))


# --- Orme, el Ingeniero: una máquina que no se para ----------------------------------------------------------
# 104 ppm, 16 compases. Fase 1: engranajes. Golpes de madera en patrón fijo (3+3+2), un bajo que da vueltas sobre las
# mismas cuatro notas y un crujido que tira al final de cada compás. Fase 2: la máquina se ha roto: falta el patrón de
# madera, queda el pulso del tambor y una melodía pulsada que repite siempre la misma frase, como quien revisa un pozo.
ORME_BEAT = 60.0 / 104.0
ORME_BARS = 16
ORME_LENGTH = int(round(SR * ORME_BEAT * 4 * ORME_BARS))
ORME_BASS = [0, 4, 3, 1]
ORME_ROOTS = [0, 0, -2, -2, 0, 0, 3, 1, 0, 0, -2, -2, 3, 3, 1, 1]
# (grado, pulso, compás de la frase de 4)
ORME_PHRASE = [(4, 0, 0), (5, 1, 0), (4, 2, 0), (0, 0, 1), (4, 0, 2), (5, 1, 2), (7, 2, 2), (6, 3, 2), (4, 0, 3), (1, 2, 3)]


def wood(freq=320.0):
    """Mazo contra viga: corto, hueco, sin metal."""
    t = t_axis(0.22)
    x = np.sin(2 * np.pi * freq * t) * np.exp(-t / 0.035) + 0.5 * np.sin(2 * np.pi * freq * 2.4 * t) * np.exp(-t / 0.018)
    return (x + lowpass(rng.standard_normal(len(t)), 1800.0) * np.exp(-t / 0.012) * 0.5) * 0.5


def groan(seconds, low=70.0, high=96.0):
    """Viga que cruje al cargar peso."""
    t = t_axis(seconds)
    freq = low + (high - low) * (t / seconds) ** 2
    pulse = signal.sawtooth(2 * np.pi * np.cumsum(freq) / SR)
    grain = 0.6 + 0.4 * np.sign(np.sin(2 * np.pi * np.cumsum(freq * 0.27) / SR))
    return lowpass(pulse * grain, 520.0) * np.sin(np.pi * t / seconds) ** 2 * 0.5


def build_orme(phase):
    mix = np.zeros(ORME_LENGTH)
    bar_s = ORME_BEAT * 4
    for bar in range(ORME_BARS):
        at = bar * bar_s
        root = ORME_ROOTS[bar]
        place_in(mix, soft_pad([note_freq(root, 0), note_freq(root + 4, 0)], bar_s + 0.9), at, ORME_LENGTH, 0.42 if phase == 1 else 0.55)
        place_in(mix, taiko(True), at, ORME_LENGTH, 0.95)
        place_in(mix, taiko(True), at + ORME_BEAT * 2.5, ORME_LENGTH, 0.6)
        if phase == 1:
            for step in (0, 3, 6, 8, 11, 14):  # Semicorcheas: 3+3+2, dos veces.
                place_in(mix, wood(300.0 if step % 8 == 0 else 410.0), at + ORME_BEAT * step * 0.25, ORME_LENGTH, 1.0 if step % 8 == 0 else 0.65)
            for k in range(8):
                place_in(mix, pluck(note_freq(root + ORME_BASS[k % 4], 0), 0.8, 0.99), at + ORME_BEAT * 0.5 * k, ORME_LENGTH, 0.75)
            place_in(mix, groan(ORME_BEAT * 1.2), at + ORME_BEAT * 2.8, ORME_LENGTH, 0.5 if bar % 2 else 0.25)
        else:
            for beat in (1.0, 2.0, 3.0):
                place_in(mix, taiko(False), at + ORME_BEAT * beat, ORME_LENGTH, 0.7)
            place_in(mix, taiko(False), at + ORME_BEAT * 3.5, ORME_LENGTH, 0.5)
            for k in range(4):
                place_in(mix, pluck(note_freq(root + ORME_BASS[k], 0), 1.2, 0.994), at + ORME_BEAT * k, ORME_LENGTH, 0.7)
    for rep in range(4):
        if phase == 1 and rep % 2 == 0:
            continue
        for degree, beat, bar in ORME_PHRASE:
            at = ((rep * 4 + bar) * 4 + beat) * ORME_BEAT
            place_in(mix, pluck(note_freq(degree, 2), 1.8), at, ORME_LENGTH, 0.6)
            if phase == 2:
                place_in(mix, pluck(note_freq(degree, 1), 1.8), at + ORME_BEAT * 0.5, ORME_LENGTH, 0.4)
    mix = mix + np.roll(mix, int(SR * 0.21)) * 0.2
    return mix / np.max(np.abs(mix)) * 0.85


# --- Exploración de la Ciudad del Río: mismo tempo y duración que las otras (para la misma capa de tensión).
# Todo funciona: un laúd que da vueltas despacio, como una noria, y un golpe de madera de vez en cuando.
RIVER_ROOTS = [0, 3, -2, 0, 0, 3, 1, 0]
RIVER_TURN = [0, 4, 7, 4, 2, 4]


def build_river():
    mix = np.zeros(EXPLORE_LENGTH)
    bar_s = EXPLORE_BEAT * 4
    for i, root in enumerate(RIVER_ROOTS):
        at = i * 2 * bar_s
        place_in(mix, soft_pad([note_freq(root, 1), note_freq(root + 4, 1)], bar_s * 2 + 0.9), at, EXPLORE_LENGTH, 0.34)
        if i % 4 == 3:  # La noria calla un momento.
            continue
        for k, degree in enumerate(RIVER_TURN):
            place_in(mix, pluck(note_freq(root + degree, 1), 2.4, 0.996), at + k * EXPLORE_BEAT, EXPLORE_LENGTH, 0.24 if k == 0 else 0.15)
        place_in(mix, wood(250.0), at + 6.5 * EXPLORE_BEAT, EXPLORE_LENGTH, 0.06)
    mix = mix + np.roll(mix, int(SR * 0.4)) * 0.3
    mix = lowpass(mix, 2600.0)
    return mix / np.max(np.abs(mix)) * 0.55


def write_river():
    for name, data in (("orme_duel_1", build_orme(1)), ("orme_duel_2", build_orme(2)), ("river_explore", build_river())):
        wavfile.write(os.path.join(OUT, name + ".wav"), SR, (data * 32767).astype(np.int16))
        print("  %s  %.1f s" % (name, len(data) / SR))


# --- Aren y la Frontera ------------------------------------------------------------------------------------
# 84 ppm, 12 compases. La melodía es la del salón del Regente (HALL_MELODY) en menor: la misma promesa, vista desde el
# otro lado. Fase 1: medida, casi una marcha lenta. Fase 2: los tambores de los otros cuatro encima. Fase 3: se queda casi
# solo: un tambor, el bordón y la flauta. Las tres duran lo mismo: se cambia de una a otra sin cortar el compás.
AREN_BEAT = 60.0 / 84.0
AREN_BARS = 12
AREN_LENGTH = int(round(SR * AREN_BEAT * 4 * AREN_BARS))
AREN_ROOTS = [0, 0, -4, -2, 0, 0, -4, -5, -4, -2, 0, 0]
MINOR = {4: 3, -1: -2}  # Los grados mayores de la melodía, bajados.


def minor_hall(first_bar):
    """La melodía del salón en menor: (semitono, pulso, compás desde 0)."""
    return [(MINOR.get(n, n), beat, bar - first_bar) for n, beat, bar in HALL_MELODY]


def build_aren(phase):
    mix = np.zeros(AREN_LENGTH)
    bar_s = AREN_BEAT * 4
    put = lambda sound, at, gain: place_in(mix, sound, at, AREN_LENGTH, gain)
    for bar, root in enumerate(AREN_ROOTS):
        at = bar * bar_s
        put(soft_pad([semi(D3 / 2, root), semi(D3 / 2, root + 7), semi(D3, root + 3)], bar_s + 0.9), at, {1: 0.45, 2: 0.4, 3: 0.55}[phase])
        put(taiko(True), at, 1.0 if phase < 3 else 0.7)
        if phase == 1:
            put(taiko(True), at + AREN_BEAT * 2.0, 0.55)
            put(taiko(False), at + AREN_BEAT * 3.5, 0.4)
            for k, n in enumerate([root, root + 7, root + 12, root + 7]):
                put(pluck(semi(D3 / 2, n), 1.6), at + AREN_BEAT * k, 0.5)
        elif phase == 2:
            for beat in (1.0, 1.5, 2.0, 3.0):
                put(taiko(True), at + AREN_BEAT * beat, 0.6)
            for beat in (0.5, 2.5, 3.25, 3.5, 3.75):
                put(taiko(False), at + AREN_BEAT * beat, 0.55)
            put(rim(), at + AREN_BEAT * 1.75, 1.2)
            for k in range(8):
                put(pluck(semi(D3, [root, root + 7, root + 3, root + 7][k % 4]), 0.8, 0.99), at + AREN_BEAT * 0.5 * k, 0.4)
        elif bar % 2 == 1:
            put(taiko(True), at + AREN_BEAT * 3.0, 0.35)
    if phase == 2:  # Un trozo del tema de cada uno de los que él enseñó: Varga (compases 0-1), Bram (4-5) e Ilse (6-7 y 10-11).
        for degree, beat, bar in MELODY:
            if bar < 2:
                put(pluck(note_freq(degree, 3), 1.6), (bar * 4 + beat) * AREN_BEAT, 0.62)
        for degree, beat, bar in BRAM_MELODY:
            if bar < 2:
                put(pluck(note_freq(degree, 1), 1.9), ((4 + bar) * 4 + beat) * AREN_BEAT, 0.75)
        for bar in (4, 5):
            put(links(), bar * bar_s + AREN_BEAT * 3.0, 0.8)
        for first in (6, 10):
            for degree, beat, bar, long in ILSE_FLUTE:
                if bar < 2:
                    put(flute(note_freq(degree, 2), AREN_BEAT * min(long, 3) + 0.3), ((first + bar) * 4 + beat) * AREN_BEAT, 0.3)
    for start in ((4,) if phase == 1 else (2, 8) if phase == 2 else (2,)):
        for n, beat, bar in minor_hall(8):
            if phase == 2 and bar >= 2:  # Entre uno y otro, solo el principio de la suya.
                continue
            at = ((start + bar) % AREN_BARS * 4 + beat) * AREN_BEAT
            if phase == 3:
                put(flute(semi(D3 * 2, n), AREN_BEAT * 1.9), at, 0.34)
            else:
                put(pluck(semi(D3 * 2, n), 1.8), at, 0.6)
                if phase == 2:
                    put(pluck(semi(D3, n), 1.4), at + AREN_BEAT * 0.5, 0.35)
    mix = mix + np.roll(mix, int(SR * 0.29)) * 0.24
    return mix / np.max(np.abs(mix)) * (0.85 if phase < 3 else 0.75)


# Exploración de la Frontera: mismo tempo y duración que las otras. Acordes abiertos que por fin descansan en mayor, y la
# flauta que pregunta y no se contesta.
FRONTIER_FLUTE = [(7, 0, 2, 2), (5, 2, 2, 1), (4, 3, 2, 3), (0, 0, 6, 3), (2, 3, 6, 2), (4, 0, 10, 2), (7, 2, 10, 3), (5, 0, 14, 1), (4, 1, 14, 4)]


def build_frontier():
    mix = np.zeros(EXPLORE_LENGTH)
    bar_s = EXPLORE_BEAT * 4
    for i, chord in enumerate([[0, 7, 12], [-4, 3, 8], [-2, 5, 10], [0, 7, 16], [0, 7, 12], [-4, 3, 8], [-7, 0, 5], [0, 7, 16]]):
        at = i * 2 * bar_s
        place_in(mix, soft_pad([semi(D3 / 2, chord[0]), semi(D3, chord[1] - 12), semi(D3, chord[2] - 12), semi(D3, chord[1])], bar_s * 2 + 0.9), at, EXPLORE_LENGTH, 0.42)
        for k, n in enumerate(chord):
            place_in(mix, pluck(semi(D3, n), 2.6, 0.997), at + (3.0 + k) * EXPLORE_BEAT, EXPLORE_LENGTH, 0.17)
    for n, beat, bar, long in FRONTIER_FLUTE:
        place_in(mix, flute(semi(D3 * 2, n), EXPLORE_BEAT * long + 0.4), (bar * 4 + beat) * EXPLORE_BEAT, EXPLORE_LENGTH, 0.12)
    mix = mix + np.roll(mix, int(SR * 0.46)) * 0.32
    mix = lowpass(mix, 2400.0)
    return mix / np.max(np.abs(mix)) * 0.55


def build_ending(kind):
    """La melodía del salón, otra vez. legend: solo los acordes y un laúd al que le faltan notas. trial: el laúd solo,
    despacio. credits: laúd, y luego la flauta con la melodía entera, en mayor."""
    beat_s = 60.0 / {"legend": 58.0, "trial": 60.0, "credits": 64.0}[kind]
    bars = 16
    length = int(SR * beat_s * 4 * bars)
    mix = np.zeros(length)
    for bar in range(bars):
        at = bar * 4 * beat_s
        chord = HALL_CHORDS[bar]
        if kind != "trial":
            place_in(mix, soft_pad([semi(D3, n) for n in chord] + [semi(D3, chord[0] - 12)], 4 * beat_s + 0.9), at, length, 0.5 if kind == "legend" else 0.34)
        steps = {"legend": (0,), "trial": (0, 2), "credits": (0, 1, 2, 3)}[kind]
        for k in steps:
            if kind == "legend" and bar % 4 == 3:
                continue
            place_in(mix, pluck(semi(D3, chord[k % 3] - (12 if k == 0 else 0)), 2.8, 0.997), at + k * beat_s, length, 0.3)
    for rep in ((0, 8) if kind != "legend" else (8,)):
        for i, (n, beat, bar) in enumerate(HALL_MELODY):
            at = ((rep + bar - 8) * 4 + beat) * beat_s
            if kind == "legend":
                if i % 3 != 2:
                    place_in(mix, pluck(semi(D3 * 2, n), 2.4, 0.996), at, length, 0.22)
            elif kind == "trial" or rep == 0:
                place_in(mix, pluck(semi(D3 * 2, n), 2.8, 0.997), at, length, 0.36)
            else:
                place_in(mix, flute(semi(D3 * 2, n), beat_s * 1.8), at, length, 0.2)
    mix = lowpass(mix + np.roll(mix, int(SR * 0.4)) * 0.3, 2600.0)
    if kind == "credits":  # No es un bucle: se apaga.
        fade = int(SR * 6.0)
        mix[-fade:] *= np.linspace(1.0, 0.0, fade)
    return mix / np.max(np.abs(mix)) * 0.6


def hum(freq, seconds):
    """Una voz sola, con la boca cerrada: armónicos suaves por dos resonancias, y algo de aire."""
    t = t_axis(seconds)
    vib = 1.0 + 0.009 * np.sin(2 * np.pi * 4.7 * t + rng.uniform(0, 6)) * np.clip((t - 0.25) / 0.6, 0.0, 1.0)
    slide = 1.0 - 0.035 * np.exp(-t / 0.07)  # Cada nota entra desde un poco más abajo, como quien canta sin pensarlo.
    phase = 2 * np.pi * np.cumsum(freq * vib * slide) / SR
    x = np.zeros(len(t))
    for k in range(1, 12):
        f = freq * k
        gain = np.exp(-((f - 280.0) / 190.0) ** 2) + 0.16 * np.exp(-((f - 1050.0) / 260.0) ** 2) + 0.05 * np.exp(-((f - 2300.0) / 400.0) ** 2)
        x += gain * np.sin(k * phase + rng.uniform(0, 6))
    env = np.minimum(1.0, t / 0.16) * np.minimum(1.0, (seconds - t) / 0.28)
    return (x + lowpass(rng.standard_normal(len(t)), 1500.0) * 0.012) * np.clip(env, 0.0, 1.0)


def build_lullaby():
    """La melodía del salón, tarareada y muy despacio: era la nana de Lira."""
    beat = 60.0 / 52.0
    notes = HALL_MELODY
    starts = [(bar - 8) * 4 + b for _, b, bar in notes]
    mix = np.zeros(int(SR * (34 * beat + 4.0)))
    for i, (n, _, _) in enumerate(notes):
        gap = (starts[i + 1] - starts[i]) if i + 1 < len(notes) else 4
        long = min(gap, 3) * beat * (0.97 if gap < 3 else 0.9)
        at = int(SR * (0.4 + starts[i] * beat + rng.uniform(-0.03, 0.05)))
        sound = hum(semi(D3 * 2, n) * rng.uniform(0.997, 1.003), long) * rng.uniform(0.85, 1.0)
        mix[at:at + len(sound)] += sound
    for d, g in ((0.31, 0.25), (0.63, 0.14), (1.1, 0.07)):
        k = int(SR * d)
        mix[k:] += mix[:-k] * g
    return mix / np.max(np.abs(mix)) * 0.55


def write_frontier():
    tracks = [("aren_duel_%d" % p, build_aren(p)) for p in (2, 3)] + [("lullaby", build_lullaby())]  # La fase 1 no lleva música.
    tracks += [("frontier_explore", build_frontier())] + [(k, build_ending(k)) for k in ("legend", "trial", "credits")]
    for name, data in tracks:
        wavfile.write(os.path.join(OUT, name + ".wav"), SR, (data * 32767).astype(np.int16))
        print("  %s  %.1f s" % (name, len(data) / SR))


def main():
    os.makedirs(OUT, exist_ok=True)
    if "frontera" in sys.argv[1:]:
        write_frontier()
        return
    if "rio" in sys.argv[1:]:
        write_river()
        return
    if "montana" in sys.argv[1:]:
        write_mountain()
        return
    if "bram" in sys.argv[1:]:
        write_bram()
        return
    for phase in (1, 2):
        data = build(phase)
        path = os.path.join(OUT, "varga_duel_%d.wav" % phase)
        wavfile.write(path, SR, (data * 32767).astype(np.int16))
        print("  %s  %.1f s" % (os.path.basename(path), LENGTH / SR))
    for name, data in (("prologue_hall", build_hall()), ("prologue_sting", build_sting()),
                       ("pass_explore", build_explore()), ("pass_tension", build_tension())):
        path = os.path.join(OUT, name + ".wav")
        wavfile.write(path, SR, (data * 32767).astype(np.int16))
        print("  %s  %.1f s" % (os.path.basename(path), len(data) / SR))

    write_bram()
    write_mountain()
    write_river()
    write_frontier()


if __name__ == "__main__":
    main()
