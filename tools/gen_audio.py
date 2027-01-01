#!/usr/bin/env python
"""Procedural audio generator for "Second Hand" (Godot 3.5).

Synthesizes every SFX (mono 16-bit WAV) and the looping music track
(stereo OGG Vorbis) from scratch with numpy.  Deterministic, re-runnable.

    python tools/gen_audio.py          everything
    python tools/gen_audio.py extras   only the later effects and the room tones
"""
import os
import subprocess
import sys
import tempfile
import wave

import numpy as np

SR = 44100
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SFX_DIR = os.path.join(ROOT, "assets", "sfx")
MUSIC_DIR = os.path.join(ROOT, "assets", "music")
MUSIC_OGG = os.path.join(MUSIC_DIR, "music_loop.ogg")
rng = np.random.default_rng(1947)
TAU = 2 * np.pi


# ----------------------------------------------------------------- helpers
def tt(d):
    return np.arange(int(round(d * SR))) / SR


def noise(d):
    return rng.uniform(-1, 1, int(round(d * SR)))


def fftfilt(x, lo=0.0, hi=0.0, order=2, circular=False):
    """Zero-phase Butterworth-magnitude high/low-pass via FFT."""
    n = len(x)
    m = n if circular else 1 << int(np.ceil(np.log2(n + 4096)))
    X = np.fft.rfft(x, m)
    f = np.fft.rfftfreq(m, 1 / SR)
    g = np.ones_like(f)
    if hi:
        g /= np.sqrt(1 + (f / hi) ** (2 * order))
    if lo:
        g /= np.sqrt(1 + (lo / np.maximum(f, 1e-6)) ** (2 * order))
    return np.fft.irfft(X * g, m)[:n]


def sweep(f0, f1, d, exp=True):
    """Phase of a pitch sweep f0 -> f1 over d seconds."""
    t = tt(d)
    f = f0 * (f1 / f0) ** (t / d) if exp else f0 + (f1 - f0) * t / d
    return TAU * np.cumsum(f) / SR


def dec(d, tau):
    return np.exp(-tt(d) / tau)


def ping(f, tau, d):
    return np.sin(TAU * f * tt(d)) * dec(d, tau)


def glass(f, tau, d, bright=1.0):
    """Inharmonic glass / music-box partial stack."""
    out = 0
    for r, a, k in ((1, 1, 1), (2.76, .5, .6), (5.4, .25, .35), (8.93, .1, .2)):
        if f * r < 15000:
            out = out + a * (bright if r > 1 else 1) * ping(f * r, tau * k, d)
    return out


def click(d, lo, hi, tau):
    return fftfilt(noise(d), lo, hi) * dec(d, tau)


def thump(f0, f1, tau, d, sweep_t=None):
    st = sweep_t or tau * 1.5
    t = tt(d)
    f = f1 + (f0 - f1) * np.exp(-t / st)
    return np.sin(TAU * np.cumsum(f) / SR) * np.exp(-t / tau)


def mix(d, *layers):
    """layers: (start_seconds, signal, gain)"""
    n = int(round(d * SR))
    out = np.zeros(n)
    for t0, s, g in layers:
        i = int(round(t0 * SR))
        if i >= n:
            continue
        s = s[: n - i]
        out[i:i + len(s)] += g * s
    return out


def conv(x, ir):
    m = 1 << int(np.ceil(np.log2(len(x) + len(ir))))
    return np.fft.irfft(np.fft.rfft(x, m) * np.fft.rfft(ir, m), m)[: len(x) + len(ir)]


def make_ir(tau, lo=300, hi=5000, length=None):
    d = length or tau * 6
    ir = fftfilt(noise(d), lo, hi) * dec(d, tau)
    return ir / np.sqrt(np.sum(ir ** 2))


def rev(x, tau=0.12, wet=0.25, lo=300, hi=5000):
    ir = make_ir(tau, lo, hi)
    y = conv(x, ir) * wet
    y[: len(x)] += x
    return y


def sat(x, drive=1.5):
    return np.tanh(x * drive) / np.tanh(drive)


def db(v):
    return 20 * np.log10(max(v, 1e-12))


PRE = 0.003  # silent pre-roll so the fade-in never eats the transient


def finalize(x, dur, peak_db=-3.0, fade_out=None, hp=30.0):
    n = int(round(dur * SR))
    pre = int(PRE * SR)
    y = np.zeros(n)
    x = x[: n - pre]
    y[pre:pre + len(x)] = x
    y = fftfilt(y, lo=hp)
    w = np.ones(n)
    fi = int(0.0025 * SR)
    fo = int((fade_out if fade_out else min(0.03, dur * 0.25)) * SR)
    w[:fi] = 0.5 - 0.5 * np.cos(np.pi * np.arange(fi) / fi)
    w[n - fo:] = 0.5 + 0.5 * np.cos(np.pi * (np.arange(fo) + 1) / fo)
    y *= w
    y -= w * (y.sum() / w.sum())          # exact zero DC, ends stay at zero
    y *= 10 ** (peak_db / 20) / np.max(np.abs(y))
    assert np.all(np.isfinite(y))
    return y


def write_wav(path, x, channels=1):
    pcm = np.round(np.clip(x, -1, 1) * 32767).astype("<i2")
    with wave.open(path, "wb") as w:
        w.setnchannels(channels)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(pcm.tobytes())


def raw_tick(f_hi=3200, f_lo=1100, d=0.045):
    return (click(d, 2000, 6500, 0.002) * 1.2 + ping(f_hi, 0.004, d) * .8
            + ping(f_lo, 0.006, d) * .5)


def resample(x, rate):
    idx = np.arange(0, len(x) - 1, rate)
    return np.interp(idx, np.arange(len(x)), x)


# --------------------------------------------------------------------- SFX
def sfx_shot_pistol():
    d = 0.12
    pfft = fftfilt(noise(d), 300, 2500) * dec(d, 0.018)
    x = mix(d, (0, pfft, 1.0), (0, thump(190, 70, 0.025, d), 0.9),
            (0, click(0.01, 2000, 6000, 0.0015), 0.35),
            (0.045, ping(1800, 0.003, 0.03) + click(0.03, 1500, 5000, 0.002), 0.22))
    return finalize(fftfilt(sat(x, 1.3), hi=5000), d)


def sfx_shot_shotgun():
    d = 0.25
    a = fftfilt(noise(d), 120, 3500) * dec(d, 0.05)
    b = fftfilt(noise(d), 200, 1800) * dec(d, 0.07)
    x = mix(d, (0, a, 1.0), (0.012, b, 0.6), (0, thump(130, 45, 0.06, d), 1.1),
            (0, click(0.01, 1500, 6000, 0.002), 0.4))
    x = rev(sat(x, 2.0), 0.05, 0.3, 200, 3000)
    return finalize(fftfilt(x, hi=4500), d)


def sfx_shot_drone():
    d = 0.10
    ph = sweep(1900, 480, d)
    tone = np.tanh(2.5 * np.sin(ph + 0.8 * np.sin(ph * 2.01))) * dec(d, 0.028)
    x = mix(d, (0, tone, 1.0), (0, click(0.02, 1500, 6000, 0.003), 0.3),
            (0, np.sin(sweep(950, 240, d)) * dec(d, 0.035), 0.5))
    return finalize(fftfilt(x, 250, 5500), d)


def sfx_shot_sniper():
    d = 0.45
    dry = mix(0.2, (0, click(0.05, 800, 7000, 0.006), 1.2),
              (0, fftfilt(noise(0.2), 200, 2000) * dec(0.2, 0.04), 0.8),
              (0, thump(160, 50, 0.05, 0.2), 0.9))
    dry = sat(dry, 2.0)
    x = rev(dry, 0.13, 0.55, 250, 3000)
    x = mix(d, (0, x, 1.0), (0.09, fftfilt(x, hi=2200), 0.3), (0.18, fftfilt(x, hi=1500), 0.14))
    return finalize(x, d, fade_out=0.08)


def sfx_sniper_charge():
    d = 0.8
    t = tt(d)
    vib = 1 + 0.006 * (t / d) * np.sin(TAU * (8 + 22 * t / d) * t)
    f = 900 * (3200 / 900) ** (t / d) * vib
    ph = TAU * np.cumsum(f) / SR
    tone = np.sin(ph) + 0.35 * np.sin(1.503 * ph) + 0.2 * np.sin(2 * ph + np.sin(ph))
    trem = 1 - 0.3 * (0.5 + 0.5 * np.sin(TAU * np.cumsum(6 + 40 * (t / d) ** 2) / SR))
    env = (0.08 + 0.92 * (t / d) ** 1.6)
    hiss = fftfilt(noise(d), 3000, 8000) * env * 0.08
    x = fftfilt(tone * trem * env + hiss, 500, 7000)
    return finalize(x, d, fade_out=0.02)


def sfx_tag():
    d = 0.12
    x = mix(d, (0, glass(2100, 0.035, d), 1.0), (0, click(0.008, 3000, 9000, 0.001), 0.5),
            (0, ping(1050, 0.012, d), 0.3))
    return finalize(fftfilt(x, 400, 9000), d)


def sfx_return():
    d, ts = 0.5, 0.36
    t = tt(ts)
    env = np.exp((t - ts) / 0.09)
    n = noise(ts)
    k = (t / ts) ** 2
    wh = (fftfilt(n, 300, 1200) * (1 - k) + fftfilt(n, 800, 6000) * k) * env
    tone = (np.sin(sweep(300, 2400, ts)) + 0.4 * np.sin(sweep(455, 3600, ts))) * env
    snap = mix(0.14, (0, click(0.03, 1500, 8000, 0.004), 1.2),
               (0, thump(220, 80, 0.03, 0.14), 0.9), (0, glass(3000, 0.04, 0.14), 0.5))
    x = mix(d, (0, wh, 0.8), (0, tone, 0.35), (ts, rev(snap, 0.04, 0.3), 1.0))
    return finalize(x, d)


def sfx_slow_start():
    d = 0.9
    ts = 0.65
    t = tt(ts)
    f = 60 + 600 * (1 - t / ts) ** 2.2
    ph = TAU * np.cumsum(f) / SR
    tape = (np.sin(ph) + 0.5 * np.sin(2 * ph) + 0.33 * np.sin(3 * ph)) * (1 - t / ts) ** 0.7
    n = noise(ts)
    k = t / ts
    hiss = (fftfilt(n, 500, 5000) * (1 - k) ** 2 + fftfilt(n, 80, 500) * k) * (1 - k)
    bell = sum(a * ping(587.33 * r, 0.3 * q, 0.8) for r, a, q in
               ((1, 1, 1), (2.0, .5, .7), (3.01, .3, .45), (4.2, .15, .3)))
    x = mix(d, (0, tape, 0.5), (0, hiss, 0.4), (0.05, thump(75, 38, 0.25, 0.8, 0.1), 1.0),
            (0.08, bell, 0.3), (0, raw_tick(), 0.4))
    x = rev(sat(x, 1.2), 0.2, 0.25, 300, 4000)
    return finalize(x, d, fade_out=0.15)


def sfx_slow_end():
    d, ts = 0.5, 0.3
    t = tt(ts)
    env = (t / ts) ** 2
    ph = sweep(150, 3000, ts)
    tone = (np.sin(ph) + 0.4 * np.sin(2 * ph)) * env
    n = noise(ts)
    wh = (fftfilt(n, 200, 1000) * (1 - t / ts) + fftfilt(n, 1000, 7000) * t / ts) * env
    snap = mix(0.18, (0, click(0.02, 1500, 8000, 0.003), 1.2), (0, ping(2500, 0.015, 0.1), 0.6),
               (0, thump(200, 90, 0.025, 0.1), 0.7), (0, glass(1760, 0.05, 0.18), 0.3))
    x = mix(d, (0, tone, 0.4), (0, wh, 0.6), (ts, rev(snap, 0.05, 0.3), 1.0))
    return finalize(x, d)


def sfx_tick():
    return finalize(raw_tick(), 0.05, -9.0, fade_out=0.008)


def sfx_combo():
    d = 0.5
    layers = []
    for i, f in enumerate((1174.66, 1760.0, 2349.32)):
        layers.append((i * 0.07, glass(f, 0.16, 0.36, 0.7) + 0.4 * ping(f / 2, 0.1, 0.36), 0.8 + 0.1 * i))
        layers.append((i * 0.07, click(0.006, 3000, 9000, 0.001), 0.25))
    x = rev(mix(d, *layers), 0.15, 0.3, 800, 8000)
    return finalize(fftfilt(x, 300, 10000), d, fade_out=0.1)


def sfx_hit_enemy():
    d = 0.1
    x = mix(d, (0, thump(170, 70, 0.025, d), 1.0),
            (0, fftfilt(noise(d), 100, 800) * dec(d, 0.02), 0.7),
            (0, click(0.008, 2000, 5000, 0.0015), 0.35))
    return finalize(sat(x, 1.5), d)


def sfx_kill_guard():
    d = 0.4
    x = mix(d, (0, thump(130, 45, 0.06, 0.3), 1.0),
            (0, fftfilt(noise(0.3), 80, 600) * dec(0.3, 0.05), 0.8),
            (0, click(0.01, 1500, 4500, 0.002), 0.3),
            (0.09, thump(85, 35, 0.1, 0.3), 0.9),
            (0.09, fftfilt(noise(0.3), 60, 300) * dec(0.3, 0.08), 0.6))
    return finalize(rev(sat(x, 1.8), 0.05, 0.15, 150, 1500), d, fade_out=0.08)


def sfx_kill_drone():
    d = 0.5
    hold = 7
    crush = np.repeat(noise(d)[::hold], hold)[: int(d * SR)] * dec(d, 0.08)
    steps = np.repeat(rng.uniform(0.6, 1.6, 40), int(d * SR / 40) + 1)[: int(d * SR)]
    f = 1200 * (100 / 1200) ** (tt(d) / d) * steps
    zap = np.sign(np.sin(TAU * np.cumsum(f) / SR)) * dec(d, 0.1)
    crackle = (rng.random(int(d * SR)) < 0.012) * rng.uniform(-1, 1, int(d * SR))
    fizz = fftfilt(conv(crackle, dec(0.003, 0.0006))[: int(d * SR)] + 0.15 * noise(d), 2500, 8000)
    fizz *= np.exp(-tt(d) / 0.16)
    x = mix(d, (0, crush, 0.9), (0, zap, 0.35), (0, thump(110, 40, 0.1, 0.4), 1.0), (0.03, fizz, 1.3))
    return finalize(fftfilt(sat(x, 1.6), hi=8000), d, fade_out=0.1)


def sfx_cover_hit():
    d = 0.08
    x = mix(d, (0, click(0.03, 1500, 5000, 0.003), 1.0),
            (0, np.sin(sweep(2600, 1900, 0.07)) * dec(0.07, 0.012), 0.3),
            (0, thump(300, 150, 0.008, 0.04), 0.4))
    return finalize(x, d, -9.0, fade_out=0.015)


def sfx_hurt():
    d = 0.3
    t = tt(d)
    f = 70 + 45 * np.exp(-t / 0.05)
    ph = TAU * np.cumsum(f) / SR
    stab = sum(np.sin(k * ph) / k for k in range(1, 7)) + 0.7 * sum(
        np.sin(k * ph * 1.414) / k for k in range(1, 5))
    stab = np.tanh(4 * stab * np.exp(-t / 0.09))
    x = mix(d, (0, stab, 1.0), (0, click(0.06, 1000, 6000, 0.015), 0.6),
            (0, thump(120, 50, 0.08, d), 0.8))
    return finalize(fftfilt(x, hi=4500), d, fade_out=0.06)


def sfx_death():
    d = 1.4
    ts = 1.15
    t = tt(ts)
    k = t / ts
    f = 40 + 460 * (1 - k) ** 2
    ph = TAU * np.cumsum(f) / SR
    saw = sum(np.sin(h * ph) / h for h in range(1, 9))
    sw = (fftfilt(saw, hi=3000) * (1 - k) + fftfilt(saw, hi=400) * k) * (1 - k) ** 0.6
    layers = [(0, sw, 0.45), (0, thump(65, 30, 0.4, 1.2, 0.2), 1.0),
              (0, fftfilt(noise(0.3), 60, 900) * dec(0.3, 0.06), 0.6)]
    for i, tk in enumerate((0.10, 0.20, 0.32, 0.47, 0.66, 0.90, 1.20)):
        layers.append((tk, resample(raw_tick(), 1 / (1 + 0.13 * i)), 0.55 * 0.85 ** i))
    x = rev(sat(mix(d, *layers), 1.4), 0.25, 0.25, 200, 3500)
    return finalize(x, d, fade_out=0.2)


def sfx_spawn():
    d = 0.35
    t = tt(0.3)
    wh = fftfilt(noise(0.3), 200, 1200) * np.sin(np.pi * t / 0.3) ** 2
    ph = sweep(600, 1000, 0.13)
    blip = (np.sin(ph) + 0.3 * np.sin(3 * ph) + 0.15 * np.sin(5 * ph))
    blip *= np.minimum(1, tt(0.13) / 0.008) * dec(0.13, 0.06)
    x = mix(d, (0, wh, 0.7), (0.04, blip, 0.6), (0.15, blip[::1] * 0.0 + ping(1000, 0.04, 0.13)
                                                + 0.3 * ping(3000, 0.02, 0.13), 0.5))
    return finalize(rev(x, 0.06, 0.2), d)


def chime(f, tau, d):
    t = tt(d)
    return (np.sin(TAU * f * t + 0.8 * np.exp(-t / 0.05) * np.sin(TAU * f * 2 * t))
            + 0.3 * np.sin(TAU * f * 3.0 * t) * np.exp(-t / (tau * .3))) * np.exp(-t / tau)


def sfx_pickup_spawn():
    d = 0.3
    x = mix(d, (0, chime(880.0, 0.08, 0.3), 0.8), (0.1, chime(1174.66, 0.09, 0.2), 1.0))
    return finalize(rev(x, 0.08, 0.2, 600, 7000), d, fade_out=0.06)


def sfx_pickup():
    d = 0.35
    layers = []
    for i, f in enumerate((698.46, 880.0, 1046.5)):
        layers.append((i * 0.05, chime(f, 0.12, 0.3) + 0.5 * ping(f / 2, 0.1, 0.3), 1.0))
    x = mix(d, *layers)
    return finalize(rev(fftfilt(x, hi=6000), 0.1, 0.2, 400, 5000), d, fade_out=0.08)


def sfx_rewind():
    d = 1.0
    t = tt(d)
    flutter = 1 + 0.03 * np.sin(TAU * 18 * t) + 0.015 * np.sin(TAU * 47 * t)
    f = 300 * (2400 / 300) ** (t / d) * flutter
    ph = TAU * np.cumsum(f) / SR
    squeal = np.sin(ph + 1.2 * np.sin(ph * 0.5)) + 0.4 * np.sin(2.01 * ph)
    chatter = 0.5 + 0.5 * np.sign(np.sin(TAU * np.cumsum(12 * (60 / 12) ** (t / d)) / SR))
    chat = fftfilt(noise(d), 800, 5000) * chatter
    env = 0.25 + 0.75 * (t / d)
    x = (squeal * 0.6 + chat * 0.5) * env
    x = mix(d, (0, fftfilt(x, 250, 7000), 1.0), (0.975, click(0.02, 1500, 7000, 0.003), 1.0))
    return finalize(x, d, fade_out=0.012)


def sfx_ui_move():
    d = 0.05
    x = mix(d, (0, ping(1400, 0.005, d), 1.0), (0, click(0.01, 500, 3000, 0.002), 0.6))
    return finalize(x, d, -9.0, fade_out=0.01)


def sfx_ui_select():
    d = 0.25
    chord = sum(glass(f, 0.08, 0.24, 0.6) for f in (1174.66, 1396.91, 1760.0))
    x = mix(d, (0, click(0.01, 1200, 6000, 0.002), 0.9), (0, thump(260, 120, 0.012, 0.05), 0.6),
            (0.004, chord, 0.4), (0.004, ping(587.33, 0.06, 0.2), 0.3))
    return finalize(rev(x, 0.07, 0.2, 600, 8000), d, fade_out=0.05)


def sfx_upgrade_open():
    d = 0.6
    t = tt(d)
    swell = np.exp(-((t - 0.33) / 0.16) ** 2)
    sh = 0
    for f in (1174.66, 1396.91, 1760.0, 2093.0, 2637.02, 3520.0):
        for det in (0.997, 1.003):
            trem = 0.6 + 0.4 * np.sin(TAU * rng.uniform(9, 17) * t + rng.uniform(0, TAU))
            sh = sh + np.sin(TAU * f * det * t + rng.uniform(0, TAU)) * trem / (f / 1174.66) ** 0.7
    sparkle = fftfilt(noise(d), 5000, 11000) * swell * (0.5 + 0.5 * np.sin(TAU * 23 * t))
    pad = np.sin(TAU * 146.83 * t) * swell
    x = mix(d, (0, sh * swell, 0.2), (0, sparkle, 0.25), (0, pad, 0.35),
            (0.33, glass(2349.32, 0.08, 0.25), 0.35), (0, raw_tick(), 0.3))
    return finalize(rev(x, 0.15, 0.3, 800, 9000), d, fade_out=0.12)


def sfx_hazard():
    d = 0.5

    def pulse():
        pd = 0.16
        t = tt(pd)
        ph = sweep(150, 132, pd)
        s = np.tanh(3 * (np.sin(ph) + 0.6 * np.sin(1.5 * ph) + 0.3 * np.sin(3 * ph)))
        e = np.minimum(1, t / 0.005) * np.minimum(1, (pd - t) / 0.03)
        return fftfilt(s * e, hi=1800)
    x = mix(d, (0, pulse(), 1.0), (0.22, pulse(), 1.0))
    return finalize(rev(x, 0.05, 0.15, 200, 2000), d, fade_out=0.08)


SFX = [
    ("shot_pistol", sfx_shot_pistol), ("shot_shotgun", sfx_shot_shotgun),
    ("shot_drone", sfx_shot_drone), ("shot_sniper", sfx_shot_sniper),
    ("sniper_charge", sfx_sniper_charge), ("tag", sfx_tag), ("return", sfx_return),
    ("slow_start", sfx_slow_start), ("slow_end", sfx_slow_end), ("tick", sfx_tick),
    ("combo", sfx_combo), ("hit_enemy", sfx_hit_enemy), ("kill_guard", sfx_kill_guard),
    ("kill_drone", sfx_kill_drone), ("cover_hit", sfx_cover_hit), ("hurt", sfx_hurt),
    ("death", sfx_death), ("spawn", sfx_spawn), ("pickup_spawn", sfx_pickup_spawn),
    ("pickup", sfx_pickup), ("rewind", sfx_rewind), ("ui_move", sfx_ui_move),
    ("ui_select", sfx_ui_select), ("upgrade_open", sfx_upgrade_open), ("hazard", sfx_hazard),
]

# ------------------------------------------------------------------- MUSIC
BPM = 96
BEAT = 60.0 / BPM
BARS = 16
N_LOOP = int(round(BARS * 4 * BEAT * SR))      # 1 764 000
EXT = 5 * SR
SWING = 0.045                                   # beats of delay on off-8ths


def mtof(m):
    return 440.0 * 2 ** ((m - 69) / 12)


def pos(bar, beat):
    if abs((beat % 1) - 0.5) < 1e-6:
        beat += SWING
    return (bar * 4 + beat) * BEAT


class Bus:
    def __init__(self):
        self.b = np.zeros((2, N_LOOP + EXT))

    def add(self, sig, t, gl=1.0, gr=None):
        gr = gl if gr is None else gr
        i = int(round(t * SR))
        if isinstance(sig, tuple):
            l, r = sig
        else:
            l = r = sig
        self.b[0, i:i + len(l)] += gl * l
        self.b[1, i:i + len(r)] += gr * r

    def fold(self):
        out = self.b[:, :N_LOOP].copy()
        out[:, :EXT] += self.b[:, N_LOOP:]
        return out


def bass_note(m, beats):
    d = beats * BEAT + 0.06
    t = tt(d)
    f0 = mtof(m)
    f = f0 * 2 ** (-0.7 / 12 * np.exp(-t / 0.012))
    ph = TAU * np.cumsum(f) / SR
    s = 0
    for k, a in enumerate((1, .55, .28, .14, .07, .04), 1):
        s = s + a * np.sin(k * ph) * np.exp(-t * k / 0.9)
    env = np.minimum(1, t / 0.004) * np.exp(-t / 0.55) * np.minimum(1, (d - t) / 0.05)
    s = s * env + 0.25 * click(d, 300, 1800, 0.004)[: len(t)] * 1.0
    return np.tanh(1.3 * s)


def ep_note(m, d, detune):
    t = tt(d)
    f = mtof(m) * detune
    idx = 1.1 * np.exp(-t / 0.25) + 0.25
    s = np.sin(TAU * f * t + idx * np.sin(TAU * f * t))
    s = s + 0.12 * np.sin(TAU * f * 7 * t) * np.exp(-t / 0.03)
    env = np.minimum(1, t / 0.005) * np.exp(-t / 1.3) * np.minimum(1, (d - t) / 0.18)
    return s * env


def ep_chord(notes, beats, t_abs):
    d = beats * BEAT + 0.2
    l = sum(ep_note(m, d, 0.9984) for m in notes)
    r = sum(ep_note(m, d, 1.0016) for m in notes)
    t = tt(d) + t_abs
    pan = 0.25 * np.sin(TAU * 4.5 * t)
    return l * (1 - pan), r * (1 + pan)


def trumpet(m, beats):
    d = beats * BEAT + 0.1
    t = tt(d)
    f0 = mtof(m)
    vib = 1 + 0.005 * np.clip((t - 0.22) / 0.3, 0, 1) * np.sin(TAU * 5.2 * t)
    ph = TAU * np.cumsum(f0 * vib) / SR
    s = 0
    for k in range(1, 12):
        fk = f0 * k
        a = np.exp(-(np.log2(fk / 1500.0) ** 2) / (2 * 0.75 ** 2)) / k ** 0.3 + 0.12 / k
        s = s + a * np.sin(k * ph + 0.3 * k)
    env = np.minimum(1, t / 0.045) * (0.75 + 0.25 * np.exp(-t / 0.3)) * np.minimum(1, (d - t) / 0.09)
    breath = fftfilt(noise(d), 1200, 3500)[: len(t)] * 0.15
    return (s * 0.3 + breath) * env


def kick():
    d = 0.3
    return thump(115, 44, 0.09, d, 0.035) + 0.15 * click(d, 400, 2500, 0.003)


def snare(rim):
    d = 0.3
    t = tt(d)
    brush = fftfilt(noise(d), 700, 5000) * np.minimum(1, t / 0.008) * np.exp(-t / 0.07)
    s = brush + 0.25 * thump(210, 170, 0.04, d)
    if rim:
        s = s + 0.5 * ping(1750, 0.008, d) + 0.4 * ping(420, 0.015, d)
    return s


def build_music():
    dry, send = Bus(), Bus()
    Dm9, Dm9b, Bb, A7 = [53, 57, 60, 64], [57, 60, 64, 65], [50, 53, 57, 60], [49, 55, 58, 64]
    Gm9, Em7b5 = [53, 57, 58, 62], [50, 55, 58, 62]
    prog = [Dm9, Dm9, Bb, A7, Dm9b, Dm9b, Bb, A7, Dm9, Gm9, Bb, A7, Dm9b, Gm9, Em7b5, A7]

    # walking bass: (beat, midi, length-in-beats)
    q = lambda a, b, c, e: [(0, a, 1), (1, b, 1), (2, c, 1), (3, e, 1)]
    pk = lambda a, b, c, e, p: [(0, a, 1), (1, b, 1), (2, c, 1), (3, e, .5), (3.5, p, .5)]
    bass = [
        q(38, 41, 45, 43), q(50, 48, 45, 47), q(46, 45, 41, 38), pk(33, 37, 40, 43, 40),
        q(38, 45, 41, 40), q(38, 41, 45, 35), q(34, 41, 38, 34), pk(33, 40, 43, 36, 37),
        q(50, 48, 45, 41), pk(43, 46, 50, 48, 47), q(46, 50, 53, 46), q(45, 43, 40, 37),
        q(38, 41, 45, 48), [(0, 43, 1), (1, 46, .5), (1.5, 45, .5), (2, 43, 1), (3, 41, 1)],
        q(40, 43, 46, 50), q(45, 43, 40, 37),
    ]
    for bar, line in enumerate(bass):
        for beat, m, ln in line:
            dry.add(bass_note(m, ln * 0.97), pos(bar, beat), 0.50 if ln == 1 else 0.38)

    # drums + clock ticks
    k, tick_s, tock_s = kick(), raw_tick(3400, 1200), raw_tick(2500, 900)
    tick_s, tock_s = fftfilt(tick_s, hi=7000), fftfilt(tock_s, hi=6000)
    for bar in range(BARS):
        for beat in (0, 2):
            dry.add(k, pos(bar, beat), 0.60)
        if bar % 2 == 1:
            dry.add(k, pos(bar, 3.5), 0.38)
        if bar % 4 == 2:
            dry.add(k, pos(bar, 2.5), 0.32)
        for beat in (1, 3):
            s = snare(rim=(beat == 3))
            dry.add(s, pos(bar, beat) + 0.004, 0.20)
            send.add(s, pos(bar, beat) + 0.004, 0.07)
        for e in range(8):
            beat = e * 0.5
            on = e % 2 == 0
            s = tick_s if on else tock_s
            g = (0.13 if on else 0.085) * (1.15 if e in (0, 4) else 1.0)
            dry.add(s, pos(bar, beat), g * (1.1 if on else 0.9), g * (0.9 if on else 1.1))
            send.add(s, pos(bar, beat), g * 0.25)

    # electric piano chords
    for bar, ch in enumerate(prog):
        hits = [(0, 3.2, 1.0)]
        if bar % 2 == 1:
            hits.append((2.5, 1.2, 0.6))
        if bar % 4 == 3:
            hits = [(0, 1.8, 1.0), (2.5, 1.3, 0.7)]
        for beat, ln, vel in hits:
            t0 = pos(bar, beat)
            c = ep_chord(ch, ln, t0)
            dry.add(c, t0, 0.062 * vel)
            send.add(c, t0, 0.035 * vel)

    # muted-trumpet lead, bars 9-16: (bar, beat, midi, beats)
    lead = [(8, 1.5, 69, 1.4), (8, 3, 65, 1.0), (9, 0.5, 67, 0.5), (9, 1, 70, 2.4),
            (10, 1.5, 69, 1.0), (10, 2.5, 65, 0.5), (10, 3, 62, 1.0),
            (11, 1, 64, 1.4), (11, 2.5, 73, 0.5), (11, 3, 70, 1.0), (12, 0, 69, 2.5),
            (13, 1.5, 74, 0.5), (13, 2, 72, 0.5), (13, 2.5, 70, 1.4),
            (14, 1, 67, 1.0), (14, 2, 70, 1.0), (14, 3, 74, 1.0),
            (15, 0, 73, 1.5), (15, 2, 69, 1.6)]
    dl = 0.75 * BEAT
    for bar, beat, m, ln in lead:
        s = fftfilt(trumpet(m, ln), 300, 5000)
        t0 = pos(bar, beat)
        dry.add(s, t0, 0.085, 0.125)
        send.add(s, t0, 0.06)
        dark = fftfilt(s, hi=2200)
        dry.add(dark, t0 + dl, 0.040, 0.012)
        dry.add(dark, t0 + 2 * dl, 0.008, 0.020)

    out = dry.fold()
    snd = send.fold()
    # circular (loop-wrapped) stereo reverb
    for c in range(2):
        ir = np.zeros(N_LOOP)
        h = make_ir(0.38, 350, 4500, 2.6)
        ir[: len(h)] = h
        wet = np.fft.irfft(np.fft.rfft(snd[c]) * np.fft.rfft(ir), N_LOOP)
        out[c] += wet * 0.9
        out[c] = fftfilt(out[c], lo=28, circular=True)
    out = np.tanh(out * 1.15)
    out -= out.mean(axis=1, keepdims=True)
    out *= 10 ** (-2.0 / 20) / np.max(np.abs(out))
    assert np.all(np.isfinite(out))
    return out


# ------------------------------------------------------------ LATER ADDITIONS
# Everything below runs after the original sounds and music. The generator shares one random stream,
# so adding anything earlier would change every sound that follows it.
def sfx_graze():
    d = 0.16
    t = tt(d)
    env = np.sin(np.pi * np.minimum(1, t / d) ** 0.6) ** 2
    air = fftfilt(noise(d), 2500, 8000) * env
    zip_ = np.sin(sweep(2600, 1300, d)) * env
    x = mix(d, (0, air, 1.0), (0, zip_, 0.25), (0.03, glass(2637, 0.03, 0.12), 0.25))
    return finalize(x, d, -6.0)


def sfx_heartbeat():
    d = 0.42
    x = mix(d, (0, thump(95, 48, 0.055, 0.25), 1.0), (0.17, thump(80, 42, 0.07, 0.25), 0.8),
            (0, fftfilt(noise(0.08), 60, 260) * dec(0.08, 0.02), 0.4))
    # a little drive so it still reads on small speakers
    return finalize(fftfilt(sat(x, 2.2), hi=900), d, fade_out=0.08)


def sfx_block():
    d = 0.26
    clang = sum(a * ping(f, k, d) for f, a, k in
                ((740, 1, .05), (1193, .8, .045), (1871, .6, .035), (2963, .4, .02), (4410, .2, .012)))
    x = mix(d, (0, clang, 0.5), (0, click(0.02, 1500, 7000, 0.003), 0.8), (0, thump(240, 110, 0.02, 0.1), 0.7))
    return finalize(rev(x, 0.05, 0.2, 500, 5000), d, fade_out=0.05)


def sfx_boss_intro():
    d = 1.3
    t = tt(1.1)
    x = [(0, thump(90, 36, 0.3, 1.0, 0.08), 1.0), (0, click(0.05, 400, 3000, 0.01), 0.4)]
    for m, g in ((26, 1.0), (38, 0.8), (39, 0.35), (45, 0.5)):   # low D with a sour E flat on top
        f = mtof(m) * (1 + 0.004 * np.sin(TAU * 5 * t))
        ph = TAU * np.cumsum(f) / SR
        s = sum(np.sin(k * ph) / k ** 0.8 * np.exp(-t * k / 1.6) for k in range(1, 10))
        x.append((0.0, s * np.minimum(1, t / 0.03) * np.exp(-t / 0.5), 0.22 * g))
    return finalize(rev(fftfilt(sat(mix(d, *x), 1.6), hi=2600), 0.22, 0.3, 150, 2500), d, fade_out=0.25)


EXTRA_SFX = [("graze", sfx_graze), ("heartbeat", sfx_heartbeat), ("block", sfx_block),
             ("boss_intro", sfx_boss_intro)]

# Two layers the game fades in over music_loop.ogg: "drive" as kills mount up, "boss" while a boss
# is alive. They follow the same 16 bars and must stay exactly N_LOOP long to keep in step.
ROOTS = [38, 38, 34, 33, 38, 38, 34, 33, 38, 43, 34, 33, 38, 43, 40, 33]
TONES = [(62, 65, 69), (62, 65, 69), (58, 62, 65), (57, 61, 64), (62, 65, 69), (62, 65, 69), (58, 62, 65),
         (57, 61, 64), (62, 65, 69), (58, 62, 67), (58, 62, 65), (57, 61, 64), (62, 65, 69), (58, 62, 67),
         (58, 62, 64), (57, 61, 64)]


def finish_layer(bus, peak):
    out = np.tanh(bus.fold() * 1.1)
    for c in range(2):
        out[c] = fftfilt(out[c], lo=28, circular=True)
    out -= out.mean(axis=1, keepdims=True)
    return out * 10 ** (peak / 20) / np.max(np.abs(out))


def build_drive():
    b = Bus()
    hat = fftfilt(noise(0.05), 5000, 11000) * dec(0.05, 0.012)
    open_hat = fftfilt(noise(0.2), 4500, 10000) * dec(0.2, 0.06)
    clap = snare(True)
    for bar in range(BARS):
        for s in range(16):
            beat = s * 0.25
            g = 0.10 if s % 4 == 2 else (0.065 if s % 2 == 0 else 0.035)
            b.add(hat, pos(bar, beat), g * (1.2 if s % 4 < 2 else 0.8), g * (0.8 if s % 4 < 2 else 1.2))
        b.add(open_hat, pos(bar, 3.5), 0.09)
        for beat in (0, 1, 2, 3):
            b.add(kick(), pos(bar, beat), 0.42 if beat % 2 else 0.5)
        for beat, g in ((1, .15), (3, .17), (2.75, .05), (3.75, .06)):
            b.add(clap, pos(bar, beat), g)
        # plucked chord tones hopping in eighths
        for i in range(8):
            m = TONES[bar][(0, 2, 1, 2, 0, 1, 2, 1)[i]] + (12 if i in (3, 6) else 0)
            d = 0.22
            n = (ping(mtof(m), 0.07, d) + 0.35 * ping(mtof(m) * 2, 0.04, d) + 0.12 * ping(mtof(m) * 3.01, 0.02, d))
            b.add(n * np.minimum(1, tt(d) / 0.002), pos(bar, i * 0.5), 0.085 * (0.7 if i % 2 else 1.1),
                  0.085 * (1.1 if i % 2 else 0.7))
    return finish_layer(b, -6.0)


def build_boss():
    b = Bus()
    for bar in range(BARS):
        r = ROOTS[bar]
        for i in range(8):   # growling bass in straight eighths with a pushed accent
            d = 0.27
            t = tt(d)
            f = mtof(r + (12 if i in (3, 7) else 0))
            s = sum(np.sin(TAU * f * k * t + 0.2 * k) / k * np.exp(-t * k / 0.35) for k in range(1, 10))
            s = np.tanh(1.8 * s) * np.minimum(1, t / 0.004) * np.minimum(1, (d - t) / 0.04)
            b.add(fftfilt(s, hi=1600)[: len(t)], pos(bar, i * 0.5), 0.17 if i in (0, 3, 6) else 0.12)
        for beat in (0, 1.5, 2.5):
            b.add(thump(120, 52, 0.16, 0.5, 0.05) + 0.2 * click(0.5, 150, 900, 0.02), pos(bar, beat), 0.4)
        if bar % 4 == 3:
            for i in range(4):
                b.add(thump(150 - 14 * i, 60, 0.12, 0.4, 0.05), pos(bar, 3 + i * 0.25), 0.22 + 0.05 * i)
        # low brass swell on the root and fifth, answered by a tense high tremolo
        d = 4 * BEAT
        t = tt(d)
        env = np.sin(np.pi * np.minimum(1, t / d)) ** 1.5
        for m, g in ((r + 12, 1.0), (r + 19, 0.7), (r + 24, 0.4)):
            ph = TAU * mtof(m) * t
            s = sum(np.sin(k * ph) / k * (0.4 + 0.6 * env) ** k for k in range(1, 8)) * env
            b.add(fftfilt(s, hi=1500)[: len(t)], pos(bar, 0), 0.045 * g)
        trem = 0.55 + 0.45 * np.sin(TAU * 8 / BEAT / 2 * t)
        for m, pan in ((TONES[bar][2] + 12, 0.7), (TONES[bar][1] + 12, 1.3)):
            s = sum(np.sin(TAU * mtof(m) * k * t) / k ** 1.4 for k in range(1, 5)) * trem * env
            b.add(s, pos(bar, 0), 0.02 * pan, 0.02 * (2 - pan))
    return finish_layer(b, -5.0)


def encode_layer(name, x):
    assert x.shape == (2, N_LOOP)
    tmp = os.path.join(tempfile.gettempdir(), "second_hand_%s_tmp.wav" % name)
    write_wav(tmp, x.T.reshape(-1), channels=2)
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", tmp, "-c:a", "libvorbis", "-q:a", "2",
                    "-ar", str(SR), "-ac", "2", os.path.join(MUSIC_DIR, name + ".ogg")], check=True)
    print(stats_row(name, np.round(x.T * 32767).astype("<i2")))
    os.remove(tmp)


# --------------------------------------------------------- SECOND ADDITIONS
# These run on their own random stream, so `python tools/gen_audio.py extras` can rebuild them alone.
def sfx_blink():
    d = 0.3
    t = tt(d)
    zip_ = np.sin(sweep(420, 2600, d) + 1.2 * np.sin(sweep(60, 240, d))) * np.minimum(1, t / 0.05) * dec(d, 0.09)
    x = mix(d, (0, zip_, 0.6), (0.02, fftfilt(noise(0.2), 1800, 7000) * dec(0.2, 0.05), 0.5),
            (0.09, glass(1760, 0.05, 0.2), 0.4), (0.14, glass(2349, 0.05, 0.16), 0.3))
    return finalize(rev(x, 0.06, 0.25), d, -4.0, fade_out=0.06)


def sfx_steal():
    d = 0.34
    x = [(0, fftfilt(noise(0.12), 900, 4500) * np.sin(np.pi * tt(0.12) / 0.12), 0.7)]
    for i, m in enumerate((81, 77, 74)):
        x.append((0.04 + i * 0.07, glass(mtof(m), 0.05, 0.16), 0.6))
    return finalize(fftfilt(mix(d, *x), 250, 7000), d, fade_out=0.06)


def sfx_recall():
    d = 0.62
    t = tt(0.4)
    env = np.exp((t - 0.4) / 0.12)
    x = mix(d, (0, np.sin(sweep(220, 1760, 0.4)) * env, 0.5), (0, fftfilt(noise(0.4), 500, 5000) * env, 0.5),
            (0.4, glass(1760, 0.09, 0.22), 0.7), (0.4, thump(200, 70, 0.05, 0.2), 0.7))
    return finalize(rev(x, 0.08, 0.3), d, fade_out=0.08)


def sfx_unlock():
    d = 0.95
    x = [(i * 0.085, glass(mtof(m), 0.16, 0.6), 0.6) for i, m in enumerate((74, 77, 81, 86))]
    x.append((0.34, glass(mtof(89), 0.22, 0.6), 0.45))
    return finalize(rev(mix(d, *x), 0.14, 0.3, 500, 7000), d, -4.0, fade_out=0.2)


def sfx_laser():
    d = 0.5
    t = tt(d)
    f = 164
    buzz = np.tanh(3 * (np.sin(TAU * f * t) + 0.6 * np.sin(TAU * f * 2.01 * t)))
    x = mix(d, (0, fftfilt(buzz, 200, 3600) * np.minimum(1, t / 0.01) * dec(d, 0.22), 0.7),
            (0, click(0.03, 2000, 8000, 0.004), 0.8), (0, np.sin(sweep(1900, 700, d)) * dec(d, 0.06), 0.4))
    return finalize(x, d, fade_out=0.12)


def sfx_bell():
    d = 1.6
    x = sum(a * ping(196 * r, k, d) for r, a, k in
            ((0.5, .5, .6), (1, 1, .5), (1.19, .6, .4), (1.5, .4, .35), (2, .6, .3), (2.74, .3, .16), (4.1, .2, .08)))
    x = x + 0.5 * mix(d, (0, click(0.03, 800, 5000, 0.005), 1.0))
    return finalize(rev(x, 0.25, 0.25, 200, 3000), d, fade_out=0.4)


def sfx_bounce():
    d = 0.12
    x = mix(d, (0, ping(1240, 0.018, d), 0.8), (0, ping(1866, 0.012, d), 0.5), (0, click(0.01, 1500, 7000, 0.002), 0.6))
    return finalize(x, d, -5.0)


SECOND_SFX = [("blink", sfx_blink), ("steal", sfx_steal), ("recall", sfx_recall), ("unlock", sfx_unlock),
              ("laser", sfx_laser), ("bell", sfx_bell), ("bounce", sfx_bounce)]

# Room tone for each location: a quiet 10 second mono loop. Everything is written into a ring
# buffer, so whatever runs past the end wraps to the start and the seam is silent.
AMB_S = 10
AMB_N = AMB_S * SR


class Ring:
    def __init__(self):
        self.x = np.zeros(AMB_N)

    def add(self, s, t0, g=1.0):
        i = np.arange(int(t0 * SR), int(t0 * SR) + len(s)) % AMB_N
        np.add.at(self.x, i, s * g)

    def bed(self, lo, hi, g, wob=0.0, cycles=1):
        """Steady filtered noise whose level rises and falls `cycles` whole times per loop."""
        n = fftfilt(noise(AMB_S), lo, hi, circular=True)
        n /= np.sqrt(np.mean(n ** 2))
        lfo = 1 - wob * (0.5 + 0.5 * np.sin(TAU * cycles * tt(AMB_S) / AMB_S))
        self.x += n * lfo * g

    def hum(self, f, g, partials=(1, .5, .25)):
        f = round(f * AMB_S) / AMB_S   # whole cycles per loop
        self.x += sum(a * np.sin(TAU * f * (k + 1) * tt(AMB_S)) for k, a in enumerate(partials)) * g


def when(n, jitter=0.6):
    return [(i + rng.uniform(0, jitter)) * AMB_S / n for i in range(n)]


def swell(d, power=2):
    return np.sin(np.pi * tt(d) / d) ** power


def voice(f, d):
    """One mumbled syllable, too blurred to be words."""
    t = tt(d)
    ph = TAU * f * t + 2 * np.sin(TAU * 4 * t)
    s = sum(np.sin(k * ph) / k for k in range(1, 9))
    return fftfilt(s, 250, rng.uniform(500, 1100)) * swell(d, 1)


def amb_office(r):
    r.bed(80, 500, 0.10, 0.2)
    r.hum(120, 0.035)
    for t0 in when(9):
        for k in range(rng.integers(3, 9)):
            r.add(click(0.02, 1200, 4500, 0.003), t0 + k * rng.uniform(0.09, 0.16), rng.uniform(0.15, 0.4))
    for t0 in (3.1, 3.7):
        r.add((ping(1320, 1, 0.3) + ping(1660, 1, 0.3)) * swell(0.3, 1), t0, 0.035)


def amb_rooftop(r):
    r.bed(150, 700, 0.22, 0.75, 2)
    r.bed(500, 1600, 0.06, 0.9, 3)
    r.bed(40, 160, 0.16)
    for t0, f in ((2.2, 392), (6.9, 330)):
        r.add(sum(ping(f * k, 9, 0.5) / k for k in (1, 1.26, 2)) * swell(0.5, .7), t0, 0.022)


def amb_garage(r):
    r.bed(40, 220, 0.24, 0.3)
    r.hum(100, 0.05)
    for t0 in when(4):
        r.add(rev(ping(rng.uniform(900, 1500), 0.02, 0.05), 0.35, 0.8, 400, 3000), t0, 0.3)
    r.add(np.sin(sweep(70, 95, 2.4)) * swell(2.4) + 0.5 * np.sin(sweep(140, 190, 2.4)) * swell(2.4), 5.5, 0.12)


def amb_club(r):
    r.bed(60, 300, 0.10)
    for i in range(20):
        r.add(thump(95, 46, 0.12, 0.35), i * 0.5, 0.35)
    for t0 in when(26, 0.9):
        r.add(voice(rng.uniform(110, 230), rng.uniform(0.15, 0.4)), t0, 0.05)


def amb_subway(r):
    r.bed(40, 260, 0.26, 0.5, 1)
    r.bed(900, 3000, 0.025, 0.8, 2)
    for t0 in when(3):
        r.add(rev(ping(620, 0.03, 0.1) + ping(1480, 0.02, 0.1), 0.4, 0.9), t0, 0.16)
    r.add(fftfilt(noise(3.5), 1800, 4200) * swell(3.5, 3), 4.5, 0.10)


def amb_kitchen(r):
    r.bed(100, 420, 0.12)
    sizzle = fftfilt(noise(AMB_S), 2600, 8000, circular=True)
    crackle = np.abs(fftfilt(noise(AMB_S), 6, 30, circular=True))
    r.x += sizzle * crackle / crackle.max() * 0.35
    for t0 in when(7):
        r.add(sum(ping(f, 0.05, 0.25) for f in (rng.uniform(1500, 2600), rng.uniform(2700, 4200))), t0, 0.07)


def amb_casino(r):
    r.bed(180, 700, 0.08)
    for t0 in when(30, 0.9):
        r.add(voice(rng.uniform(100, 240), rng.uniform(0.12, 0.35)), t0, 0.045)
    for t0 in (0.8, 5.6, 8.1):
        for k in range(rng.integers(6, 12)):
            r.add(glass(mtof(74 + (0, 3, 7, 12)[k % 4]), 0.06, 0.2), t0 + k * 0.08, 0.045)
    for t0 in when(6):
        r.add(ping(3900, 0.03, 0.12) + ping(5200, 0.02, 0.12), t0, 0.05)


def amb_docks(r):
    r.bed(200, 1000, 0.18, 0.95, 2)
    r.bed(60, 240, 0.14, 0.5, 1)
    r.add((np.sin(TAU * 98 * tt(1.8)) + 0.6 * np.sin(TAU * 147 * tt(1.8))) * swell(1.8, .5), 6.4, 0.055)
    for t0 in (1.7, 2.1, 2.6):
        r.add(np.sin(sweep(1500, 1050, 0.28)) * swell(0.28), t0, 0.04)


def amb_museum(r):
    r.bed(90, 380, 0.09)
    r.hum(60, 0.02)
    for i in range(10):
        r.add(rev(mix(0.08, (0, thump(170, 80, 0.02, 0.08), 1), (0, click(0.02, 900, 3000, 0.003), 0.3)), 0.4, 0.9, 200, 2200),
              i * 1.0 + 0.06 * (i % 2), 0.28 if 2 <= i <= 7 else 0.12)


def amb_tower(r):
    r.bed(60, 340, 0.12, 0.5, 1)
    for i in range(10):
        r.add(rev(mix(0.1, (0, thump(230, 120, 0.03, 0.1), 1), (0, raw_tick(1900, 700), 0.6)), 0.3, 0.6, 200, 2600), i * 1.0, 0.4)
        r.add(rev(mix(0.1, (0, thump(190, 100, 0.03, 0.1), 1), (0, raw_tick(1500, 560), 0.5)), 0.3, 0.6, 200, 2600), i + 0.5, 0.3)
    for i in range(40):
        r.add(click(0.02, 1500, 4000, 0.003), i * 0.25 + 0.12, 0.09)


AMBIENCE = [("office", amb_office), ("rooftop", amb_rooftop), ("garage", amb_garage), ("club", amb_club),
            ("subway", amb_subway), ("kitchen", amb_kitchen), ("casino", amb_casino), ("docks", amb_docks),
            ("museum", amb_museum), ("tower", amb_tower)]


def build_extras():
    build_batch(2024, SECOND_SFX, AMBIENCE)


def build_batch(seed, sounds, rooms):
    global rng
    rng = np.random.default_rng(seed)
    for name, fn in sounds:
        write_wav(os.path.join(SFX_DIR, name + ".wav"), fn())
        print(stats_row(name + ".wav", read_wav(os.path.join(SFX_DIR, name + ".wav"))))
    for name, fn in rooms:
        r = Ring()
        fn(r)
        x = fftfilt(r.x, lo=35, circular=True)
        x = np.tanh(x / np.sqrt(np.mean(x ** 2)) * 0.09)   # all at the same loudness
        tmp = os.path.join(tempfile.gettempdir(), "second_hand_amb_%s_tmp.wav" % name)
        write_wav(tmp, x)
        out = os.path.join(MUSIC_DIR, "amb_" + name + ".ogg")
        subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", tmp, "-c:a", "libvorbis", "-q:a", "2",
                        "-ar", str(SR), "-ac", "1", out], check=True)
        print(stats_row("amb_" + name, np.round(x * 32767).astype("<i2")), " seam %.4f" % abs(x[0] - x[-1]))
        os.remove(tmp)


# ---------------------------------------------------------- THIRD ADDITIONS
# Again on their own random stream: `python tools/gen_audio.py third` rebuilds only these.
def sfx_build():
    d = 0.42
    x = []
    for t0 in (0.0, 0.12, 0.24):
        x.append((t0, ping(1150, 0.03, 0.12) + 0.6 * ping(2730, 0.02, 0.12), 0.5))
        x.append((t0, thump(260, 120, 0.03, 0.1), 0.6))
    return finalize(rev(mix(d, *x), 0.05, 0.15), d, -4.0, fade_out=0.06)


def sfx_deal():
    d = 0.14
    x = mix(d, (0, fftfilt(noise(0.09), 2200, 8000) * np.sin(np.pi * tt(0.09) / 0.09) ** 2, 0.8),
            (0.07, click(0.02, 1500, 6000, 0.003), 0.7))
    return finalize(x, d, -4.0, fade_out=0.03)


def sfx_smash():
    d = 0.7
    x = [(0, thump(150, 50, 0.07, 0.3), 1.0), (0, fftfilt(noise(0.3), 1500, 9000) * dec(0.3, 0.05), 0.7)]
    for _ in range(9):
        x.append((rng.uniform(0.02, 0.32), ping(rng.uniform(2200, 5200), 0.04, 0.2), rng.uniform(0.1, 0.3)))
    return finalize(rev(mix(d, *x), 0.08, 0.2), d, -4.0, fade_out=0.15)


def sfx_contract():
    d = 0.5
    x = [(0, fftfilt(noise(0.1), 1500, 6000) * dec(0.1, 0.03), 0.4), (0.05, thump(190, 90, 0.04, 0.15), 0.8)]
    x += [(0.08 + i * 0.09, glass(mtof(m), 0.08, 0.28), 0.5) for i, m in enumerate((69, 74))]
    return finalize(rev(mix(d, *x), 0.08, 0.2), d, -4.0, fade_out=0.1)


def sfx_paid():
    d = 0.7
    x = [(0, ping(2093, 0.12, 0.5), 0.5), (0.07, ping(2637, 0.16, 0.6), 0.6)]
    x += [(0.16 + k * 0.045, ping(rng.uniform(3400, 5200), 0.03, 0.12), 0.25) for k in range(7)]
    return finalize(rev(mix(d, *x), 0.1, 0.25), d, -4.0, fade_out=0.15)


def sfx_freeze():
    d = 0.8
    x = [(0, np.sin(sweep(2400, 500, 0.5)) * dec(0.5, 0.18), 0.35), (0, fftfilt(noise(0.5), 3000, 9000) * dec(0.5, 0.12), 0.4)]
    x += [(i * 0.05, glass(mtof(m), 0.1, 0.35), 0.35) for i, m in enumerate((93, 90, 86, 81))]
    return finalize(rev(mix(d, *x), 0.14, 0.3), d, -4.0, fade_out=0.2)


THIRD_SFX = [("build", sfx_build), ("deal", sfx_deal), ("smash", sfx_smash), ("contract", sfx_contract),
             ("paid", sfx_paid), ("freeze", sfx_freeze)]


def amb_lab(r):
    r.bed(70, 320, 0.12, 0.3, 2)
    r.hum(90, 0.06)
    r.hum(181, 0.02)
    for t0 in when(26, 0.9):
        r.add(np.sin(sweep(rng.uniform(260, 420), rng.uniform(600, 900), 0.07)) * swell(0.07), t0, 0.09)
    for t0 in (2.0, 2.2, 7.4):
        r.add(ping(1760, 0.05, 0.15), t0, 0.05)


def amb_theatre(r):
    r.bed(120, 600, 0.09, 0.3, 1)
    for t0 in when(18, 0.9):
        r.add(voice(rng.uniform(100, 220), rng.uniform(0.15, 0.4)), t0, 0.03)
    for i, m in enumerate((62, 69, 65, 74, 72, 69, 65, 62)):   # someone warming up at the piano
        r.add(rev(ping(mtof(m), 0.3, 0.9) + 0.3 * ping(mtof(m + 12), 0.15, 0.9), 0.3, 0.5, 200, 2200), 1.5 + i * 0.62, 0.05)
    for t0 in (8.2, 8.6):
        r.add(fftfilt(noise(0.2), 300, 1400) * swell(0.2), t0, 0.08)


THIRD_AMB = [("lab", amb_lab), ("theatre", amb_theatre)]


def build_third():
    build_batch(4096, THIRD_SFX, THIRD_AMB)


# --------------------------------------------------------- FOURTH ADDITIONS
# On their own random stream too: `python tools/gen_audio.py fourth` rebuilds only these.
def sfx_coin():
    d = 0.3
    x = mix(d, (0, ping(1976, 0.05, 0.25), 0.5), (0.055, ping(2637, 0.09, 0.24), 0.6), (0, click(0.02, 2500, 8000, 0.003), 0.4))
    return finalize(x, d, -4.0, fade_out=0.06)


def sfx_shop():
    d = 0.9
    x = []
    for t0, m in ((0.0, 84), (0.13, 79), (0.3, 84)):   # a shop door bell, swinging
        x.append((t0, glass(mtof(m), 0.16, 0.55), 0.5))
        x.append((t0, ping(mtof(m) * 2.76, 0.06, 0.3), 0.25))
    x.append((0, thump(150, 80, 0.05, 0.15), 0.4))
    return finalize(rev(mix(d, *x), 0.1, 0.25), d, -4.0, fade_out=0.2)


def sfx_note():
    d = 0.4
    f = mtof(69)
    t = tt(0.36)
    bow = sum(np.sin(TAU * f * k * t + 0.15 * np.sin(TAU * 5.5 * t)) / k ** 1.2 for k in range(1, 9))
    env = np.minimum(1, t / 0.02) * np.exp(-t / 0.14)
    x = mix(d, (0, fftfilt(bow, 200, 4200) * env, 0.6), (0, click(0.03, 900, 4000, 0.008), 0.3))
    return finalize(rev(x, 0.12, 0.25), d, -4.0, fade_out=0.08)


def sfx_cuckoo():
    d = 0.85
    x = []
    for t0, m, n in ((0.0, 79, 0.2), (0.3, 75, 0.34)):
        t = tt(n)
        pipe = np.sin(TAU * mtof(m) * t) + 0.22 * np.sin(TAU * 2 * mtof(m) * t) + 0.1 * fftfilt(noise(n), 900, 3500)
        x.append((t0, pipe * swell(n, 0.5), 0.6))
    x.append((0, click(0.03, 700, 3000, 0.006), 0.4))
    return finalize(rev(mix(d, *x), 0.14, 0.25), d, -4.0, fade_out=0.15)


def sfx_whirl():
    d = 0.4
    t = tt(0.36)
    beat = 0.5 + 0.5 * np.sin(TAU * 15 * t)
    x = fftfilt(noise(0.36), 500, 3200) * beat * swell(0.36)
    return finalize(x, d, -4.0, fade_out=0.05)


def sfx_pop():
    d = 0.24
    x = mix(d, (0, np.sin(sweep(240, 900, 0.07)) * dec(0.07, 0.03), 0.8), (0.03, thump(420, 180, 0.03, 0.12), 0.5),
            (0, click(0.02, 1200, 5000, 0.004), 0.5))
    return finalize(x, d, -4.0, fade_out=0.05)


FOURTH_SFX = [("coin", sfx_coin), ("shop", sfx_shop), ("note", sfx_note), ("cuckoo", sfx_cuckoo), ("whirl", sfx_whirl), ("pop", sfx_pop)]


def amb_carnival(r):
    r.bed(150, 900, 0.09, 0.3, 2)
    for t0 in when(30, 0.9):
        r.add(voice(rng.uniform(140, 330), rng.uniform(0.12, 0.35)), t0, 0.035)
    # a fairground organ two fields away, in three
    tune = (72, 76, 79, 76, 72, 79, 74, 77, 81, 77, 74, 81, 76, 79, 84, 79, 76, 72, 74, 71, 67, 71, 74, 72)
    step = AMB_S / len(tune)
    for i, m in enumerate(tune):
        t = tt(step * 0.9)
        pipe = (np.sin(TAU * mtof(m) * t) + 0.4 * np.sin(TAU * 2 * mtof(m) * t)) * swell(step * 0.9, 0.4)
        r.add(fftfilt(pipe, 200, 1500), i * step, 0.035)
        if i % 3 == 0:
            r.add(fftfilt(np.sin(TAU * mtof((48, 53, 48, 55)[i // 3 % 4]) * t) * swell(step * 0.9, 0.4), 80, 600), i * step, 0.05)


def amb_rink(r):
    r.bed(70, 420, 0.1, 0.3, 1)
    r.hum(62, 0.05)
    for t0 in when(15, 0.9):   # blades cutting across
        n = rng.uniform(0.25, 0.5)
        r.add(fftfilt(noise(n), 1800, 6000) * swell(n), t0, 0.045)
    for t0 in (3.1, 9.3):
        r.add(rev(thump(300, 120, 0.04, 0.2), 0.35, 0.5, 200, 2500), t0, 0.22)
    for t0 in when(12, 0.9):
        r.add(voice(rng.uniform(130, 280), rng.uniform(0.15, 0.35)), t0, 0.025)


FOURTH_AMB = [("carnival", amb_carnival), ("rink", amb_rink)]


def build_fourth():
    build_batch(8192, FOURTH_SFX, FOURTH_AMB)


# ----------------------------------------------------------------- driver
def stats_row(name, x):
    x = x.astype(np.float64) / 32768.0
    mono = x if x.ndim == 1 else x.reshape(-1)
    n = len(x)
    return "%-20s %7.3f %8.2f %8.2f %+9.5f %6d %6d" % (
        name, n / SR, db(np.max(np.abs(mono))), db(np.sqrt(np.mean(mono ** 2))),
        mono.mean(), int(round(mono[0] * 32768)), int(round(mono[-1] * 32768)))


def read_wav(path):
    with wave.open(path, "rb") as w:
        assert w.getframerate() == SR and w.getsampwidth() == 2
        ch = w.getnchannels()
        a = np.frombuffer(w.readframes(w.getnframes()), dtype="<i2")
    return a.reshape(-1, ch) if ch > 1 else a


def main():
    os.makedirs(SFX_DIR, exist_ok=True)
    os.makedirs(MUSIC_DIR, exist_ok=True)
    for name, fn in SFX:
        write_wav(os.path.join(SFX_DIR, name + ".wav"), fn())

    music = build_music()
    assert music.shape == (2, 40 * SR), music.shape
    tmp = os.path.join(tempfile.gettempdir(), "second_hand_music_loop_tmp.wav")
    write_wav(tmp, music.T.reshape(-1), channels=2)
    mw = read_wav(tmp)
    assert mw.shape == (40 * SR, 2), mw.shape
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", tmp, "-c:a", "libvorbis",
                    "-q:a", "5", "-ar", str(SR), "-ac", "2", MUSIC_OGG], check=True)

    for name, fn in EXTRA_SFX:
        write_wav(os.path.join(SFX_DIR, name + ".wav"), fn())

    print("%-20s %7s %8s %8s %9s %6s %6s" % ("file", "dur_s", "peak_dB", "rms_dB", "dc", "first", "last"))
    encode_layer("music_drive", build_drive())
    encode_layer("music_boss", build_boss())
    ok = True
    for name, _ in SFX + EXTRA_SFX:
        a = read_wav(os.path.join(SFX_DIR, name + ".wav"))
        print(stats_row(name + ".wav", a))
        pk = db(np.max(np.abs(a)) / 32768.0)
        if a.ndim != 1 or a[0] != 0 or a[-1] != 0 or pk > -2.5 or pk < -9.5 or abs(a.mean()) > 3:
            ok = False
            print("   ^^^ OUT OF SPEC")
    print(stats_row("music (pre-encode)", mw))
    seam = np.abs(mw[0].astype(int) - mw[-1].astype(int)).max()
    typ = np.abs(np.diff(mw.astype(int), axis=0)).mean()
    print("music loop seam step: %d (mean sample-to-sample step %.1f)" % (seam, typ))
    os.remove(tmp)

    pr = subprocess.run(["ffprobe", "-v", "error", "-show_entries",
                         "stream=codec_name,channels,sample_rate,duration", "-of",
                         "default=nw=1", MUSIC_OGG], capture_output=True, text=True)
    print("ffprobe music_loop.ogg:", " ".join(pr.stdout.split()))
    dec_ = subprocess.run(["ffmpeg", "-loglevel", "error", "-i", MUSIC_OGG, "-f", "s16le",
                           "-acodec", "pcm_s16le", "-"], capture_output=True).stdout
    og = np.frombuffer(dec_, dtype="<i2").reshape(-1, 2)
    print(stats_row("music_loop.ogg (dec)", og), " frames=%d" % len(og))
    if len(og) != 40 * SR:
        ok = False
        print("   ^^^ OGG LENGTH MISMATCH")
    print("ALL OK" if ok else "PROBLEMS FOUND")
    build_extras()
    build_third()
    build_fourth()


if __name__ == "__main__":
    if "fourth" in sys.argv:
        build_fourth()
    elif "third" in sys.argv:
        build_third()
    elif "extras" in sys.argv:
        build_extras()
    else:
        main()
