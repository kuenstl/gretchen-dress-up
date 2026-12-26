#!/usr/bin/env python3
"""Synthesises the placeholder sounds in audio/sfx/. Needs numpy. Existing files are kept."""
import wave
from pathlib import Path

import numpy as np

RATE = 44100
OUT = Path(__file__).resolve().parent.parent / "audio" / "sfx"
rng = np.random.default_rng(11)


def t(seconds):
    return np.arange(int(RATE * seconds)) / RATE


def noise(seconds, low, high):
    n = int(RATE * seconds)
    spectrum = np.fft.rfft(rng.standard_normal(n))
    freqs = np.fft.rfftfreq(n, 1 / RATE)
    spectrum[(freqs < low) | (freqs > high)] = 0
    out = np.fft.irfft(spectrum, n)
    return out / np.abs(out).max()


def mix(length, *parts):
    out = np.zeros(int(RATE * length))
    for start, sound in parts:
        i = int(RATE * start)
        n = min(len(sound), len(out) - i)
        out[i:i + n] += sound[:n]
    return out


def bark(pitch, seconds=0.17):
    """A small dog: a rough voice that falls, sent through a mouth that opens and closes."""
    x = t(seconds)
    k = x / seconds
    tone = pitch * (1.0 + 0.55 * np.sin(np.pi * np.minimum(1, k * 1.5)) - 0.35 * k)
    phase = 2 * np.pi * np.cumsum(tone) / RATE
    voice = np.zeros(len(x))
    for h in range(1, 22):
        f = tone * h
        mouth = np.exp(-((f - 950 - 500 * np.sin(np.pi * k)) / 480) ** 2) + 0.55 * np.exp(-((f - 2600) / 700) ** 2) + 0.35 * np.exp(-((f - 420) / 220) ** 2)
        voice += mouth * np.sin(phase * h + 0.35 * np.sin(phase * 0.5)) / h ** 0.35
    voice += 0.5 * noise(seconds, 700, 4200) * np.abs(np.sin(phase * 0.5))
    return voice / np.abs(voice).max() * np.minimum(1, x / 0.012) * np.exp(-5.5 * np.maximum(0, k - 0.35)) * np.minimum(1, (1 - k) / 0.2)


def loop(sound, overlap=0.15):
    """The end blends into the start, so the sound can be repeated without a click."""
    n = int(RATE * overlap)
    ramp = np.sqrt(np.linspace(0, 1, n))
    out = sound[:-n].copy()
    out[:n] = out[:n] * ramp + sound[-n:] * ramp[::-1]
    return out


def save(name, data, peak, fade_out=True):
    target = OUT / f"{name}.wav"
    if target.exists():
        return
    if fade_out:
        fade = int(RATE * 0.01)
        data[-fade:] *= np.linspace(1, 0, fade)
    data = data / np.abs(data).max() * peak
    with wave.open(str(target), "wb") as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(RATE)
        f.writeframes((data * 32767).astype("<i2").tobytes())


OUT.mkdir(parents=True, exist_ok=True)
save("wuff", mix(0.52, (0, bark(400)), (0.27, 0.85 * bark(440))), 0.5)
save("wuff_kurz", mix(0.22, (0, bark(460, 0.15))), 0.4)
x = t(1.35)
save("brause", loop(noise(1.35, 900, 9000) * (0.75 + 0.25 * noise(1.35, 3, 14)) + 0.3 * noise(1.35, 250, 900)), 0.2, False)
x = t(1.35)
hum = sum(np.sin(2 * np.pi * f * x) / (i + 1) for i, f in enumerate((120, 240, 360, 720)))
save("foehn", loop(noise(1.35, 300, 3800) + 0.28 * hum), 0.2, False)
x = t(0.3)
bubbles = [(0.035 * i, 0.4 * np.sin(2 * np.pi * (f * t(0.05) + 3000 * t(0.05) ** 2)) * np.exp(-60 * t(0.05))) for i, f in enumerate([700, 900, 620, 1050, 800, 980])]
save("schaum", mix(0.3, (0, 0.3 * noise(0.3, 1500, 7000) * np.sin(np.pi * x / 0.3) ** 2), *bubbles), 0.26)
x = t(0.24)
save("buerste", noise(0.24, 1400, 6500) * np.sin(np.pi * x / 0.24) ** 1.5 * (0.6 + 0.4 * np.abs(np.sin(2 * np.pi * 45 * x))), 0.24)
x = t(0.26)
save("rubbeln", noise(0.26, 300, 2200) * np.sin(np.pi * x / 0.26) ** 2, 0.3)
x = t(1.1)
flap = np.abs(np.sin(2 * np.pi * 8.5 * x)) ** 3
save("beuteln", (noise(1.1, 250, 2600) * flap + 0.35 * noise(1.1, 2500, 9000) * flap) * np.sin(np.pi * x / 1.1) ** 0.6, 0.45)
click = lambda f, s: noise(s, f, 9000) * np.exp(-90 * t(s))
save("kamera", mix(0.32, (0, click(1500, 0.09)), (0.02, 0.4 * np.sin(2 * np.pi * 320 * t(0.05)) * np.exp(-70 * t(0.05))), (0.13, 0.8 * click(2200, 0.12))), 0.5)
# These come from "Meine kleine Küche": knopf, plumps, schnitt, platsch, schwupp, reissen, fertig, pickerl and
# "mampfen", which is cut from a public domain recording.
