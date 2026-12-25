"""Genera los efectos de sonido del combate por síntesis (100% originales, sin licencias).
Ejecutar: python tools/gen_sounds.py  ->  game/assets/audio/sfx/*.wav

Cada sonido tiene varias variantes para que no suene repetitivo.
"""
import os
import sys
import numpy as np
from scipy import signal
from scipy.io import wavfile

SR = 44100
OUT = os.path.join(os.path.dirname(__file__), "..", "game", "assets", "audio", "sfx")
rng = np.random.default_rng(7)


def t_axis(seconds):
    return np.arange(int(SR * seconds)) / SR


def env_exp(t, decay):
    return np.exp(-t / max(decay, 1e-4))


def band(noise, lo, hi, order=4):
    sos = signal.butter(order, [lo, hi], btype="band", fs=SR, output="sos")
    return signal.sosfilt(sos, noise)


def highpass(x, f, order=4):
    return signal.sosfilt(signal.butter(order, f, btype="high", fs=SR, output="sos"), x)


def lowpass(x, f, order=4):
    return signal.sosfilt(signal.butter(order, f, btype="low", fs=SR, output="sos"), x)


def pad(x, n):
    return np.pad(x, (0, max(0, n - len(x))))[:n]


def ring(t, f0, ratios, amps, decays, detune=1.0035):
    """Parciales inarmónicos (como una barra de metal) con batido para que 'brille'."""
    out = np.zeros_like(t)
    for r, a, d in zip(ratios, amps, decays):
        f = f0 * r
        phase = rng.uniform(0, 2 * np.pi)
        out += a * env_exp(t, d) * (np.sin(2 * np.pi * f * t + phase) + 0.6 * np.sin(2 * np.pi * f * detune * t))
    return out


def thump(t, f_start, f_end, decay, amp):
    f = f_end + (f_start - f_end) * np.exp(-t / 0.03)
    phase = 2 * np.pi * np.cumsum(f) / SR
    return amp * np.sin(phase) * env_exp(t, decay)


def noise_burst(t, lo, hi, decay, amp):
    return amp * band(rng.standard_normal(len(t)), lo, hi) * env_exp(t, decay)


def reverb(x, seconds=0.7, mix=0.18):
    """Reverberación simple: convolución con ruido que decae (sala de piedra)."""
    ti = t_axis(seconds)
    ir = rng.standard_normal(len(ti)) * env_exp(ti, seconds / 5)
    ir = lowpass(ir, 6000)
    ir /= np.max(np.abs(ir))
    wet = pad(signal.fftconvolve(x, ir), len(x) + len(ti))
    dry = np.pad(x, (0, len(ti)))
    wet /= np.max(np.abs(wet)) + 1e-9
    return dry * (1 - mix) + wet * mix * np.max(np.abs(dry))


def fade_out(x, seconds=0.05):
    n = min(len(x), int(SR * seconds))
    x[-n:] *= np.linspace(1, 0, n)
    return x


def save(name, x, peak_db=-1.0):
    x = fade_out(x.astype(np.float64))
    x = x / (np.max(np.abs(x)) + 1e-9) * (10 ** (peak_db / 20))
    os.makedirs(OUT, exist_ok=True)
    wavfile.write(os.path.join(OUT, name + ".wav"), SR, (x * 32767).astype(np.int16))
    print("  ", name)


# ---------------------------------------------------------------------------------

def scrape(t, length, freqs, amp, slide=0.08):
    """Chirrido de filo contra filo: ruido con 'tirones' (fricción) pasado por resonancias metálicas."""
    n = rng.standard_normal(len(t))
    # Fricción a tirones (stick-slip): pulsos irregulares a ~60 Hz
    jitter = np.abs(lowpass(rng.standard_normal(len(t)), 90)) * 6
    envelope = np.clip(t / 0.004, 0, 1) * np.exp(-((t / length) ** 2) * 3)
    x = band(n, 700, 5000) * (0.4 + jitter) * envelope
    out = np.zeros_like(t)
    for i, f in enumerate(freqs):
        # Las resonancias bajan un poco de tono mientras el filo se desliza
        for seg_start in range(0, len(t), 2048):
            seg = slice(seg_start, min(seg_start + 2048, len(t)))
            fc = f * (1 - slide * min(1.0, seg_start / SR / length))
            b, a = signal.iirpeak(fc, 18, fs=SR)
            out[seg] += signal.lfilter(b, a, x[seg]) / (i + 1)
    return amp * out


def deflect(variant):
    """Desvío: choque de espada contra espada que 'rechina' y resuena. El sonido 'premio'."""
    t = t_axis(1.2)
    f0 = 880 * (1 + 0.05 * (variant - 2))
    x = noise_burst(t, 1500, 5000, 0.008, 0.9)                               # contacto
    x += scrape(t, 0.16 + 0.03 * variant, [f0 * 1.31, f0 * 2.47, f0 * 3.6], 2.2)  # chirrido metálico
    # Timbre de hoja (proporciones de una barra de acero), sin agudos chillones
    x += 0.5 * ring(t, f0, [1.0, 2.756, 5.404], [1, 0.45, 0.15], [0.55, 0.3, 0.12], 1.004)
    x += 0.35 * ring(t, 340 + 15 * variant, [1.0, 1.52], [1, 0.5], [0.2, 0.12])     # cuerpo
    x += thump(t, 150, 65, 0.07, 1.0)
    x = lowpass(x, 6500)
    return reverb(x, 0.8, 0.2)


def block(variant):
    """Bloqueo: choque más sordo y corto que el desvío (para que el desvío destaque)."""
    t = t_axis(0.6)
    x = noise_burst(t, 600, 3500, 0.03, 1.0)
    x += scrape(t, 0.07, [560 + 30 * variant, 1300], 0.9, 0.04)
    x += 0.4 * ring(t, 520 + 30 * variant, [1.0, 2.756], [1, 0.3], [0.14, 0.07])
    x += thump(t, 140, 60, 0.08, 1.1)
    x = lowpass(x, 5000)
    return reverb(x, 0.5, 0.12)


def hit(variant):
    """Golpe que conecta: impacto grave + corte."""
    t = t_axis(0.5)
    x = thump(t, 120 + 10 * variant, 50, 0.09, 1.2)
    x += noise_burst(t, 250, 1800, 0.07, 0.9)
    x += noise_burst(t, 3500, 9000, 0.025, 0.35)                          # filo
    return reverb(x, 0.4, 0.1)


def swing(variant):
    """Tajo al aire (whoosh): ruido con filtro que barre de grave a agudo y vuelve."""
    dur = 0.32 + 0.03 * variant
    t = t_axis(dur)
    n = rng.standard_normal(len(t))
    # Filtro de un polo con frecuencia de corte variable
    cutoff = 500 + 3200 * np.sin(np.pi * np.clip(t / dur, 0, 1)) ** 2
    a = np.exp(-2 * np.pi * cutoff / SR)
    y = np.zeros_like(n)
    for i in range(1, len(n)):
        y[i] = (1 - a[i]) * n[i] + a[i] * y[i - 1]
    y = highpass(y, 200)
    envelope = np.sin(np.pi * np.clip(t / dur, 0, 1)) ** 3
    return y * envelope


def posture_break(variant):
    """Postura rota: crujido + resonancia grave, como un gong de metal golpeado."""
    t = t_axis(1.6)
    x = noise_burst(t, 1500, 9000, 0.02, 1.2)
    x += 0.6 * ring(t, 190, [1.0, 1.47, 2.09, 2.56, 3.9], [1, 0.8, 0.6, 0.4, 0.25], [1.1, 0.8, 0.6, 0.4, 0.2], 1.006)
    x += thump(t, 110, 40, 0.15, 1.3)
    return reverb(x, 1.0, 0.25)


def deathblow(variant):
    """Golpe mortal: impacto profundo + corte + eco largo."""
    t = t_axis(1.5)
    x = thump(t, 90, 35, 0.22, 1.6)
    x += noise_burst(t, 200, 1500, 0.12, 1.0)
    x += noise_burst(t, 3000, 10000, 0.05, 0.5)
    x += 0.25 * ring(t, 300, [1.0, 1.52, 2.4], [1, 0.6, 0.3], [0.9, 0.5, 0.3])
    return reverb(x, 1.2, 0.28)


def glint(variant):
    """Destello del filo enemigo: 'ting' agudo y breve. Avisa sin tapar el combate."""
    t = t_axis(0.45)
    x = ring(t, 2300 + 120 * variant, [1.0, 1.53], [1, 0.3], [0.1, 0.05])
    attack = np.clip(t / 0.004, 0, 1)
    return reverb(x * attack, 0.4, 0.15)


def danger(variant):
    """Aviso de ataque peligroso: golpe grave + tono bajo que vibra. Muy distinto del 'ting' blanco."""
    t = t_axis(1.0)
    f = 82.0
    tone = sum(a * np.sin(2 * np.pi * f * k * t + 0.3 * k) for k, a in [(1, 1.0), (2, 0.55), (3, 0.35), (5, 0.15)])
    tremolo = 0.75 + 0.25 * np.sin(2 * np.pi * 11.0 * t)
    swell = np.clip(t / 0.03, 0, 1) * env_exp(t, 0.35)
    x = 0.7 * tone * tremolo * swell
    x += thump(t, 120, 45, 0.12, 1.4)
    x += 0.3 * ring(t, 620, [1.0, 1.41, 2.3], [1, 0.5, 0.25], [0.25, 0.15, 0.08], 1.008)
    return reverb(x, 0.8, 0.22)


def counter(variant):
    """Pisar la hoja: pisotón seco sobre metal (hoja contra el suelo) + choque corto."""
    t = t_axis(0.9)
    x = thump(t, 140, 50, 0.08, 1.6)
    x += noise_burst(t, 300, 2500, 0.04, 0.9)
    x += 0.5 * ring(t, 880 + 40 * variant, [1.0, 1.37, 2.11, 2.9], [1, 0.7, 0.4, 0.2], [0.35, 0.25, 0.15, 0.08], 1.004)
    return reverb(x, 0.7, 0.2)


def crossbow(variant):
    """Ballesta de muñeca: chasquido del gatillo + cuerda que vibra (grave y corta)."""
    t = t_axis(0.5)
    x = noise_burst(t, 2000, 8000, 0.008, 0.8)
    x += 0.6 * ring(t, 180 + 15 * variant, [1.0, 2.01, 3.03], [1, 0.5, 0.25], [0.09, 0.06, 0.04], 1.01)
    x += thump(t, 220, 120, 0.03, 0.6)
    return reverb(x, 0.4, 0.1)


def bolt_hit(variant):
    """Virote que se clava: golpe seco de madera."""
    t = t_axis(0.4)
    x = thump(t, 260 + 30 * variant, 140, 0.03, 1.2)
    x += noise_burst(t, 800, 4000, 0.02, 0.6)
    return reverb(x, 0.4, 0.12)


def smoke(variant):
    """Bomba de humo: estallido sordo de barro cocido + siseo largo del humo saliendo."""
    t = t_axis(2.2)
    x = thump(t, 150, 60, 0.06, 1.0)
    x += noise_burst(t, 300, 2500, 0.03, 0.7)
    hiss = band(rng.standard_normal(len(t)), 2500, 9000) * np.clip(t / 0.1, 0, 1) * env_exp(t, 0.8)
    x += 0.35 * hiss
    return reverb(x, 0.8, 0.2)


def explosion(variant):
    """Bomba de pólvora: estampido grave, crujido y eco largo."""
    t = t_axis(2.4)
    x = thump(t, 70, 25, 0.35, 2.0)
    x += noise_burst(t, 60, 900, 0.25, 1.4)
    x += noise_burst(t, 1500, 9000, 0.06, 0.6)
    crackle = band(rng.standard_normal(len(t)), 2000, 7000) * (rng.random(len(t)) > 0.995) * env_exp(t, 0.5) * 6.0
    x += crackle
    return reverb(x, 1.6, 0.3)


def bandage(variant):
    """Vendaje: dos tirones de tela (roce filtrado) y un apretón final."""
    t = t_axis(1.0)
    x = np.zeros_like(t)
    for start, length, lo, hi in ((0.05, 0.22, 900, 5000), (0.38, 0.18, 1200, 6000), (0.72, 0.1, 600, 3000)):
        seg = (t >= start) & (t < start + length)
        env = np.zeros_like(t)
        local = (t[seg] - start) / length
        env[seg] = np.sin(np.pi * local) ** 2
        x += band(rng.standard_normal(len(t)), lo, hi) * env * 0.6
    x += thump(np.clip(t - 0.8, 0, None), 180, 120, 0.02, 0.25) * (t >= 0.8)
    return reverb(x, 0.3, 0.08)


def fire(variant):
    """Fogata (se repite en bucle): rumor grave de llama y chasquidos de leña al azar."""
    seconds = 4.0
    t = t_axis(seconds)
    x = band(rng.standard_normal(len(t)), 80, 600) * 0.35
    x *= 0.8 + 0.2 * np.sin(2 * np.pi * 0.7 * t)
    for _ in range(38):
        at = rng.uniform(0.02, seconds - 0.08)
        size = rng.uniform(0.2, 1.0)
        n = int(SR * rng.uniform(0.004, 0.02))
        i = int(at * SR)
        pop = band(rng.standard_normal(n), 1500, 9000) * np.exp(-np.linspace(0, 6, n)) * size
        x[i:i + n] += pop[: len(x) - i]
    # Bordes suaves para que el bucle no haga clic.
    edge = int(SR * 0.05)
    ramp = np.linspace(0, 1, edge)
    x[:edge] *= ramp
    x[-edge:] *= ramp[::-1]
    return x


def pickup(variant):
    """Recoger el morral: golpe sordo de cuero y un tintineo de hebilla."""
    t = t_axis(0.6)
    x = thump(t, 140, 90, 0.05, 0.6)
    x += noise_burst(t, 400, 2500, 0.04, 0.25)
    clink = np.clip(t - 0.08, 0, None)
    x += ring(clink, 2300, [1.0, 2.7, 4.1], [0.25, 0.12, 0.06], [0.08, 0.05, 0.03]) * (t >= 0.08)
    return reverb(x, 0.3, 0.1)


def slam(variant):
    """Puños de gigante contra el suelo: golpe muy grave, tierra y piedrecillas que caen."""
    t = t_axis(1.1)
    x = thump(t, 88 - variant * 6, 30, 0.22, 1.0)
    x += thump(t, 170, 70, 0.05, 0.5)
    x += noise_burst(t, 90, 900, 0.09, 0.6)
    for _ in range(9):  # Piedrecillas.
        at = rng.uniform(0.12, 0.6)
        x += noise_burst(np.clip(t - at, 0, None), 1500, 5000, 0.012, rng.uniform(0.03, 0.1)) * (t >= at)
    return reverb(fade_out(x, 0.1), 0.5, 0.15)


def heavy_step(variant):
    """Pisada de gigante: grave y blanda (se oye antes de verlo)."""
    t = t_axis(0.55)
    x = thump(t, 70 + variant * 5, 34, 0.12, 1.0)
    x += noise_burst(t, 120, 700, 0.05, 0.25)
    return reverb(fade_out(x, 0.08), 0.35, 0.12)


def chain(variant):
    """Cadena que corre y se tensa: muchos eslabones que chocan, cada vez más juntos."""
    t = t_axis(0.75)
    x = np.zeros(len(t))
    for i in range(16):
        at = 0.6 * (i / 16.0) ** 0.7 + rng.uniform(0, 0.02)
        s = np.clip(t - at, 0, None)
        f = rng.uniform(1500, 2700)
        x += ring(s, f, [1.0, 1.83, 3.1], [0.16, 0.1, 0.05], [0.035, 0.025, 0.015]) * (t >= at)
        x += noise_burst(s, 2500, 7000, 0.01, 0.08) * (t >= at)
    return reverb(fade_out(x, 0.08), 0.3, 0.1)


def whistle(variant):
    """Silbido de alarma con los dedos: corto, sube y corta de golpe (avisa a los compañeros)."""
    t = t_axis(0.42)
    n = len(t) / SR
    f = 1750 + 90 * variant + 950 * np.clip(t / 0.16, 0, 1) ** 1.6 - 500 * np.clip((t - 0.27) / 0.12, 0, 1)
    f = f + 25 * np.sin(2 * np.pi * 31 * t)
    phase = 2 * np.pi * np.cumsum(f) / SR
    env = np.clip(t / 0.02, 0, 1) * np.clip((n - 0.02 - t) / 0.05, 0, 1)
    breath = band(rng.standard_normal(len(t)), 1500, 4500) * 0.12
    x = (np.sin(phase) + 0.12 * np.sin(2 * phase) + breath) * env
    return reverb(np.concatenate([x, np.zeros(int(SR * 0.3))]), 0.6, 0.25)


def step_earth(variant):
    """Pisada en tierra: talón blando y arena que cruje bajo la suela."""
    r = np.random.default_rng(600 + variant)
    t = t_axis(0.22)
    x = thump(t, 105 + variant * 6, 52, 0.035, 0.9)
    grit = band(r.standard_normal(len(t)), 700, 3600) * (r.random(len(t)) ** 3)
    x += grit * np.exp(-((t - 0.045 - 0.006 * variant) / 0.032) ** 2) * 1.6
    return fade_out(x, 0.05)


def step_stone(variant):
    """Pisada en piedra: golpe seco de suela y un poco de eco."""
    r = np.random.default_rng(620 + variant)
    t = t_axis(0.2)
    x = thump(t, 190 + variant * 12, 95, 0.018, 0.8)
    x += band(r.standard_normal(len(t)), 1300, 5200) * env_exp(t, 0.009) * 0.9
    toe = np.clip(t - 0.07, 0, None)
    x += band(r.standard_normal(len(t)), 1800, 6000) * env_exp(toe, 0.008) * (t >= 0.07) * 0.35
    return reverb(fade_out(x, 0.04), 0.3, 0.12)


def step_wood(variant):
    """Pisada en tablas: hueca, con el tono de la madera."""
    r = np.random.default_rng(640 + variant)
    t = t_axis(0.24)
    f = 165 + variant * 14
    x = thump(t, f, f * 0.7, 0.04, 0.9)
    x += 0.35 * np.sin(2 * np.pi * f * 2.3 * t) * env_exp(t, 0.03)
    x += band(r.standard_normal(len(t)), 600, 2600) * env_exp(t, 0.012) * 0.5
    return fade_out(x, 0.05)


def step_grass(variant):
    """Pisada en el bosque: suelo blando y hojas que se aplastan (roce, sin golpe seco)."""
    r = np.random.default_rng(680 + variant)
    t = t_axis(0.26)
    x = thump(t, 85 + variant * 4, 48, 0.03, 0.5)
    rustle = band(r.standard_normal(len(t)), 1500, 6500) * (0.4 + 0.6 * r.random(len(t)) ** 2)
    x += rustle * (np.exp(-((t - 0.04) / 0.025) ** 2) + 0.55 * np.exp(-((t - 0.11 - 0.008 * variant) / 0.03) ** 2)) * 0.8
    return fade_out(x, 0.05)


def step_snow(variant):
    """Pisada en nieve: se hunde y cruje (granos que se aprietan), sin golpe seco."""
    r = np.random.default_rng(700 + variant)
    t = t_axis(0.3)
    x = thump(t, 70 + variant * 3, 45, 0.035, 0.45)
    grains = band(r.standard_normal(len(t)), 900, 4200) * (r.random(len(t)) ** 4)
    squeak = band(r.standard_normal(len(t)), 2100, 2900) * 0.25
    x += (grains * 2.4 + squeak) * np.exp(-((t - 0.075 - 0.006 * variant) / 0.05) ** 2)
    return fade_out(x, 0.06)


def snare_snap(variant):
    """Cepo que salta: el muelle suelta, dos mandíbulas de hierro chocan y la cadena tiembla."""
    r = np.random.default_rng(720 + variant)
    t = t_axis(0.7)
    jaws = np.clip(t - 0.035, 0, None)
    x = band(r.standard_normal(len(t)), 1500, 6000) * env_exp(t, 0.012) * 0.5  # El muelle.
    x += (thump(jaws, 210 + 15 * variant, 80, 0.05, 1.5) + ring(jaws, 640 + 45 * variant, [1.0, 1.51, 2.7], [0.9, 0.5, 0.3], [0.11, 0.07, 0.04])) * (t >= 0.035)
    x += band(r.standard_normal(len(t)), 900, 5500) * env_exp(jaws, 0.02) * (t >= 0.035) * 1.1
    for k in range(4):
        s = np.clip(t - 0.16 - 0.07 * k, 0, None)
        x += ring(s, r.uniform(1500, 2300), [1.0, 1.9], [0.12, 0.06], [0.03, 0.02]) * (t >= 0.16 + 0.07 * k)
    return reverb(fade_out(x, 0.1), 0.4, 0.12)


def snare_set(variant):
    """Montar un cepo: tres dientes de trinquete y el pestillo."""
    r = np.random.default_rng(740 + variant)
    t = t_axis(0.55)
    x = np.zeros(len(t))
    for k, at in enumerate([0.02, 0.11, 0.2, 0.36]):
        s = np.clip(t - at, 0, None)
        loud = 1.0 if k == 3 else 0.5
        x += (ring(s, 900 + 130 * k + 40 * variant, [1.0, 2.3], [0.5, 0.2], [0.03, 0.015]) + band(r.standard_normal(len(t)), 1500, 6000) * env_exp(s, 0.006)) * (t >= at) * loud
    return reverb(fade_out(x, 0.08), 0.3, 0.08)


def bow(variant):
    """Arco: la cuerda se suelta (nota corta y grave que vibra) y la flecha silba al salir."""
    r = np.random.default_rng(760 + variant)
    t = t_axis(0.45)
    f = 128 + 9 * variant
    x = sum(a * np.sin(2 * np.pi * f * k * t) * env_exp(t, 0.07 / k) for k, a in [(1, 1.0), (2, 0.6), (3, 0.4), (5, 0.2)])
    x += band(r.standard_normal(len(t)), 1000, 5000) * env_exp(t, 0.01) * 0.8
    x += band(r.standard_normal(len(t)), 2500, 7000) * np.exp(-((t - 0.07) / 0.05) ** 2) * 0.25
    return reverb(fade_out(x, 0.08), 0.3, 0.1)


def cloth(variant):
    """Roce de la ropa al rodar o lanzar un tajo: un tirón de tela blando, sin tono."""
    r = np.random.default_rng(660 + variant)
    t = t_axis(0.3)
    center = 0.09 + 0.012 * variant
    env = np.exp(-((t - center) / 0.045) ** 2) + 0.4 * np.exp(-((t - center - 0.09) / 0.03) ** 2)
    flutter = 0.7 + 0.3 * np.sin(2 * np.pi * (26 + 4 * variant) * t)
    return fade_out(band(r.standard_normal(len(t)), 450, 3200) * env * flutter, 0.05)


def creak(variant):
    """La máquina de Orme al rodar: madera que cruje bajo mucho peso y una rueda que da en una junta."""
    r = np.random.default_rng(910 + variant)
    t = t_axis(0.55)
    f = 92 + 9 * variant + 26 * np.sin(2 * np.pi * (1.1 + 0.2 * variant) * t)
    ticks = np.clip(np.sin(2 * np.pi * np.cumsum(f) / SR), 0, 1) ** 8
    x = band(ticks * (0.7 + 0.3 * r.standard_normal(len(t))), 180, 1500) * np.sin(np.pi * np.clip(t / 0.5, 0, 1)) ** 2
    x += thump(t, 85, 42, 0.07, 0.5)
    return reverb(fade_out(x, 0.08), 0.3, 0.1)


def bell(variant):
    """La campana del agua: de barrio, pequeña y un poco cascada."""
    t = t_axis(3.2)
    x = ring(t, 523.0, [0.5, 1.0, 1.19, 1.56, 2.0, 2.74], [0.25, 0.5, 0.22, 0.16, 0.2, 0.08], [1.5, 1.1, 0.7, 0.5, 0.45, 0.25])
    x += noise_burst(t, 1500, 5000, 0.01, 0.1)
    return reverb(fade_out(x, 0.3), 0.9, 0.2)


def horn(variant):
    """El cuerno de los hombres de Aren: dos notas largas, roncas, que tardan en llenarse de aire."""
    t = t_axis(2.6)
    f = 146.8 * (1.0 + 0.335 * (1.0 / (1.0 + np.exp(-(t - 0.85) * 40.0)))) * (1.0 + 0.012 * np.sin(2 * np.pi * 5.1 * t) * np.clip(t - 0.4, 0, 1))
    f *= 0.985 if variant == 2 else 1.0
    phase = 2 * np.pi * np.cumsum(f) / SR
    swell = np.clip(t / 0.18, 0, 1) * np.clip((2.3 - t) / 0.5, 0, 1)
    x = sum((0.62 ** k) * np.sin((k + 1) * phase + 0.4 * k) * (0.55 + 0.45 * swell) for k in range(9)) * swell
    x += 0.05 * band(rng.standard_normal(len(t)), 300, 1800) * swell
    return reverb(fade_out(lowpass(x, 2600), 0.3), 1.2, 0.28)


def armor(variant):
    """Hierro que se mueve con el paso: hebillas y anillas, flojas y desordenadas (quien lleva armadura se oye venir)."""
    t = t_axis(0.32)
    x = np.zeros_like(t)
    for _ in range(int(rng.integers(5, 9))):
        s = np.clip(t - rng.uniform(0.0, 0.13), 0, None)
        f = rng.uniform(1900, 4300)
        x += rng.uniform(0.25, 1.0) * (s > 0) * ring(s, f, [1.0, 1.48, 2.13], [1.0, 0.5, 0.3], [0.022, 0.015, 0.01])
    return x + 0.5 * noise_burst(t, 500, 2600, 0.05, 1.0)


def body_fall(variant):
    """Alguien cae: rodillas, cuerpo y, al final, lo que llevaba encima."""
    t = t_axis(1.0)
    x = np.zeros_like(t)
    for at, amp in ((0.0, 0.55), (0.17 + 0.03 * variant, 1.0)):
        s = np.clip(t - at, 0, None)
        on = s > 0
        x += on * amp * (thump(s, 120, 48, 0.09, 1.0) + noise_burst(s, 150, 1600, 0.06, 0.7))
    for k in range(4):
        s = np.clip(t - 0.3 - rng.uniform(0.0, 0.22), 0, None)
        x += 0.07 * (s > 0) * ring(s, rng.uniform(1300, 2900), [1.0, 1.53], [1.0, 0.5], [0.05, 0.03])
    return lowpass(x, 5200)


def _blade(t, up, amp):
    """La hoja contra el cuero de la vaina: un roce largo cuyo brillo sube (sale) o baja (entra)."""
    n = rng.standard_normal(len(t))
    out = np.zeros_like(t)
    length = t[-1]
    for i in range(0, len(t), 1024):
        k = min(1.0, t[i] / (length * 0.7))
        f = 2300 + 3900 * (k if up else 1.0 - k)
        b, a = signal.iirpeak(f, 5, fs=SR)
        out[i:i + 1024] = signal.lfilter(b, a, n[i:i + 1024])
    return amp * out


def draw(variant):
    """Desenvainar: roce que sube y la hoja que queda cantando."""
    t = t_axis(0.95)
    x = _blade(t, True, 0.6) * np.clip(t / 0.05, 0, 1) * np.exp(-((t / 0.27) ** 4))
    s = np.clip(t - 0.24, 0, None)
    return x + (s > 0) * 0.16 * ring(s, 2350 + 130 * variant, [1.0, 1.59, 2.41], [1.0, 0.6, 0.3], [0.22, 0.14, 0.08])


def sheathe(variant):
    """Envainar: roce que baja y el tope de la guarda contra la boca de la vaina."""
    t = t_axis(0.6)
    x = _blade(t, False, 0.5) * np.clip(t / 0.05, 0, 1) * np.exp(-((t / 0.3) ** 4))
    s = np.clip(t - 0.33, 0, None)
    return x + (s > 0) * (noise_burst(s, 300, 2400, 0.018, 0.9) + thump(s, 260, 130, 0.03, 0.6))


def door(variant):
    """Una puerta vieja: el gozne se queja y la hoja da contra el marco."""
    t = t_axis(1.25)
    length = 0.55 + 0.08 * variant
    rate = 30 + 26 * np.sin(np.pi * np.clip(t / length, 0, 1)) + 3 * variant
    creak_ = band((np.sin(2 * np.pi * np.cumsum(rate) / SR) > 0.92) * rng.standard_normal(len(t)), 350, 1900)
    x = 1.3 * creak_ * np.sin(np.pi * np.clip(t / length, 0, 1))
    s = np.clip(t - length - 0.04, 0, None)
    x += (s > 0) * (thump(s, 170, 82, 0.09, 1.0) + noise_burst(s, 200, 1800, 0.045, 0.8))
    return reverb(x, 0.5, 0.12)


def page(variant):
    """Papel grueso que se desdobla."""
    t = t_axis(0.75)
    n = highpass(rng.standard_normal(len(t)), 1700)
    crackle = (rng.random(len(t)) > 0.9965) * rng.uniform(0.4, 1.0, len(t))
    crackle = band(np.convolve(crackle, np.exp(-np.arange(200) / 30.0), "same") * rng.standard_normal(len(t)), 1500, 8000)
    swell = np.exp(-((t - 0.16) / 0.09) ** 2) + 0.8 * np.exp(-((t - 0.44 - 0.03 * variant) / 0.08) ** 2)
    return (0.16 * n + 1.4 * crackle) * swell


def ignite(variant):
    """La fogata que se aviva: aire que prende y brasas que saltan."""
    t = t_axis(1.7)
    x = band(rng.standard_normal(len(t)), 70, 850) * np.clip(t / 0.16, 0, 1) * np.exp(-t / 0.42)
    for _ in range(16):
        s = np.clip(t - 0.15 - rng.exponential(0.4), 0, None)
        x += (s > 0) * noise_burst(s, 1200, 6000, 0.006, rng.uniform(0.2, 0.9))
    return x


def heartbeat(variant):
    """El corazón de Kael, muy dentro: dos golpes graves."""
    t = t_axis(0.62)
    s = np.clip(t - 0.19, 0, None)
    return lowpass(thump(t, 78, 44, 0.075, 1.0) + (s > 0) * thump(s, 66, 40, 0.06, 0.7), 190)


def step_water(variant):
    """Pisada en agua baja: la bota entra, el agua se abre y gotea."""
    t = t_axis(0.55)
    x = noise_burst(t, 350, 3200, 0.075, 1.0) * np.clip(t / 0.008, 0, 1)
    for _ in range(int(rng.integers(4, 8))):
        s = np.clip(t - rng.uniform(0.07, 0.34), 0, None)
        f = rng.uniform(600, 1700)
        x += (s > 0) * 0.22 * np.sin(2 * np.pi * f * (s + 5 * s ** 2)) * env_exp(s, 0.022)
    return lowpass(x, 5200)


def block_wood(variant):
    """Hierro contra un escudo de tablas: seco, hueco, con el borde de metal temblando."""
    t = t_axis(0.55)
    f = 172 + 16 * variant
    x = thump(t, f * 1.7, f, 0.07, 1.0) + 0.6 * np.sin(2 * np.pi * f * 2.76 * t) * env_exp(t, 0.035)
    x += noise_burst(t, 500, 4200, 0.022, 0.9)
    return x + 0.06 * ring(t, 1450 + 90 * variant, [1.0, 1.5], [1.0, 0.5], [0.12, 0.08])


def hit_armor(variant):
    """El filo que resbala en una placa antes de entrar: chasquido de hierro corto, encima del golpe."""
    t = t_axis(0.4)
    f = [980, 1160, 860][(variant - 1) % 3]
    x = ring(t, f, [1.0, 1.62, 2.41, 3.3], [1.0, 0.7, 0.45, 0.3], [0.06, 0.045, 0.03, 0.02])
    return x + noise_burst(t, 1500, 7000, 0.02, 1.1) + 0.8 * thump(t, 210, 110, 0.05, 1.0)


def gear(variant):
    """Lo que cuelga del cinto: cuero que cruje, la calabaza que chapotea y una hebilla."""
    t = t_axis(0.34)
    x = np.zeros_like(t)
    for _ in range(int(rng.integers(3, 6))):
        s = np.clip(t - rng.uniform(0.0, 0.14), 0, None)
        x += (s > 0) * np.exp(-s / 0.02) * band(rng.standard_normal(len(t)), 320, 1500) * rng.uniform(0.5, 1.2)
    s = np.clip(t - 0.08, 0, None)
    x += 0.35 * (s > 0) * np.sin(2 * np.pi * (360 + 900 * s) * s) * np.exp(-s / 0.045)
    s = np.clip(t - rng.uniform(0.02, 0.1), 0, None)
    return x + 0.12 * (s > 0) * ring(s, 2300 + 180 * variant, [1.0, 1.5], [1.0, 0.4], [0.02, 0.012])


# Las variantes 4 y 5 de los choques quedan entre las tres primeras (que ya gustaron), no más agudas.
BETWEEN = {4: 1.5, 5: 2.5}

SOUNDS = {
    "deflect": (deflect, 5),
    "block": (block, 5),
    "hit": (hit, 5),
    "swing": (swing, 4),
    "posture_break": (posture_break, 1),
    "deathblow": (deathblow, 2),
    "glint": (glint, 2),
    # Nuevos al final: así los anteriores salen idénticos (mismo orden del generador aleatorio).
    "danger": (danger, 1),
    "counter": (counter, 2),
    "crossbow": (crossbow, 2),
    "bolt_hit": (bolt_hit, 2),
    "smoke": (smoke, 1),
    "explosion": (explosion, 2),
    "bandage": (bandage, 1),
    "fire": (fire, 1),
    "pickup": (pickup, 1),
    "slam": (slam, 2),
    "heavy_step": (heavy_step, 3),
    "chain": (chain, 3),
    "whistle": (whistle, 3),
    "step_earth": (step_earth, 5),
    "step_stone": (step_stone, 5),
    "step_wood": (step_wood, 5),
    "cloth": (cloth, 4),
    "step_grass": (step_grass, 5),
    "step_snow": (step_snow, 5),
    "snare_snap": (snare_snap, 3),
    "snare_set": (snare_set, 2),
    "bow": (bow, 3),
    "creak": (creak, 4),
    "bell": (bell, 1),
    "horn": (horn, 2),
    # Cuerpo, ropa y cosas (docs/21 §C).
    "armor": (armor, 5),
    "body_fall": (body_fall, 3),
    "draw": (draw, 2),
    "sheathe": (sheathe, 2),
    "door": (door, 3),
    "page": (page, 2),
    "ignite": (ignite, 1),
    "heartbeat": (heartbeat, 1),
    "step_water": (step_water, 5),
    "block_wood": (block_wood, 4),
    "hit_armor": (hit_armor, 3),
    "gear": (gear, 5),
}

if __name__ == "__main__":
    only = sys.argv[1:]  # Con nombres detrás, solo esos sonidos.
    print("Generando sonidos en", os.path.abspath(OUT))
    for name, (fn, count) in SOUNDS.items():
        if only and name not in only:
            continue
        for v in range(1, count + 1):
            save(f"{name}_{v}", fn(BETWEEN.get(v, v) if name in ("deflect", "block", "hit") else v), -1.0 if name != "glint" else -6.0)
