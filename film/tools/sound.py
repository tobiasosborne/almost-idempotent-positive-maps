#!/usr/bin/env python3
"""The soundtrack, synthesised from the score (out/score.json, written by tools/score.ts from the
same sheets and display lists that draw the picture), so every sound has a mark on screen that
causes it. numpy and scipy only; no samples, no music library.

The idea carried by the sound: two impressions are two tones.
- The first impression (near-black, Phi once) sounds a tone at F0. The second impression (pink,
  Phi twice) sounds a tone at F0 + DETUNE * eta, where eta is the offset of the registration crosses
  on screen at that frame. The two beat against each other at DETUNE * eta beats a second (and twice
  that in the second partial): the misregistration heard. When the thing shown is exact (eta = 0, the
  crosses register), the two tones are in unison and the beating stops: twice sounds as once.
- An impression (a flat form or mark arriving) is a platen strike: a low, felted thump whose weight
  follows the printed area, and a short struck tone in the ink's pitch (cyan a fourth below, green
  exactly F0, yellow a fifth above, pink detuned by eta).
- Words arrive as a stamp: a short dry clack of type, no pitch.
- A press (a figure's t moving) is a rising, filtered pressure; it lands with a heavier strike.
- The perforation is the ruler: every row or column of holes that opens under the press is a tick.
- A pass (a form printed from the left by a roller) is a short band of roller noise (unused since the
  second cut: forms now arrive whole).
- The tones are held only while the crosses' two impressions are on the sheet; elsewhere the sound
  rests between impressions.
Usage: sound.py score.json out.wav
"""
import json
import sys
import wave

import numpy as np
from scipy.signal import butter, lfilter, sosfilt

SR = 48000
F0 = 220.0          # the first impression's tone (A3)
DETUNE = 30.0       # Hz of detune per unit of eta: eta = 0.0564 beats at 1.69 Hz
rng = np.random.default_rng(1108)

score = json.load(open(sys.argv[1]))
FPS = score["fps"]
spf = SR / FPS
TOTAL = score["total"]
N = int(TOTAL / FPS * SR) + SR // 2
L = np.zeros(N)
R = np.zeros(N)
fr = score["frames"]
eta = np.array([(-1.0 if r[2] is None else r[2]) for r in fr])
pink = np.array([r[3] for r in fr], dtype=float)
press = np.array([r[4] for r in fr], dtype=float)
passing = np.array([r[5] for r in fr], dtype=float)
shot = np.array([r[0] for r in fr])


def add(sig, at, pan=0.5, gain=1.0):
    at = int(at)
    if at >= N or at < 0:
        return
    sig = sig[: N - at] * gain
    L[at:at + len(sig)] += sig * np.sqrt(1 - pan)
    R[at:at + len(sig)] += sig * np.sqrt(pan)


def env(n, attack, decay):
    t = np.arange(n) / SR
    return np.clip(t / max(attack, 1e-4), 0, 1) * np.exp(-t / decay)


def bp(x, lo, hi, order=2):
    return sosfilt(butter(order, [lo, hi], btype="band", fs=SR, output="sos"), x)


def lp(x, f, order=2):
    return sosfilt(butter(order, f, btype="low", fs=SR, output="sos"), x)


def hp(x, f, order=2):
    return sosfilt(butter(order, f, btype="high", fs=SR, output="sos"), x)


def pan_of(x):
    return float(np.clip(0.5 + (x / score["width"] - 0.5) * 0.7, 0.1, 0.9))


def eta_at(f):
    e = eta[min(max(int(f), 0), len(eta) - 1)]
    return max(e, 0.0)


# ---------- sounds -------------------------------------------------------------------------------------
def thump(weight):
    """The platen meets the sheet: a felted low strike, heavier for a larger printed area."""
    n = int(0.45 * SR)
    t = np.arange(n) / SR
    f = 58 + 70 * np.exp(-t / 0.02)
    body = np.sin(2 * np.pi * np.cumsum(f) / SR) * env(n, 0.003, 0.06 + 0.06 * weight)
    felt = lp(rng.standard_normal(n), 420) * env(n, 0.001, 0.025) * 1.4
    paper = bp(rng.standard_normal(n), 900, 3800) * env(n, 0.0005, 0.008) * 0.35
    return body + felt + paper


def struck(freq, decay=1.4):
    """A short struck tone: the impression's pitch, two partials, plate-like but soft."""
    n = int(decay * 3.2 * SR)
    t = np.arange(n) / SR
    tone = np.sin(2 * np.pi * freq * t) + 0.32 * np.sin(2 * np.pi * 2 * freq * t) * np.exp(-t / (decay * 0.4))
    tone += 0.12 * np.sin(2 * np.pi * 3.01 * freq * t) * np.exp(-t / (decay * 0.2))
    return tone * env(n, 0.004, decay)


def stamp():
    """Type meeting paper: a short dry clack."""
    n = int(0.08 * SR)
    t = np.arange(n) / SR
    click = bp(rng.standard_normal(n), 1600, 7000) * env(n, 0.0003, 0.006)
    knock = np.sin(2 * np.pi * 190 * t) * env(n, 0.001, 0.018) * 0.6
    return click + knock


def tick():
    """A row of holes opening: the ruler."""
    n = int(0.03 * SR)
    t = np.arange(n) / SR
    return np.sin(2 * np.pi * 2350 * t) * env(n, 0.0003, 0.004) + 0.4 * hp(rng.standard_normal(n), 5000) * env(n, 0.0002, 0.002)


def ink_freq(ink, f):
    if ink == "cyan":
        return F0 * 3 / 4
    if ink == "pink":
        return F0 + DETUNE * eta_at(f)
    if ink == "yellow":
        return F0 * 3 / 2
    return F0  # near-black and green: the first impression's pitch; green is the exact one


# ---------- events -------------------------------------------------------------------------------------
by_frame = {}
for e in score["events"]:
    by_frame.setdefault(e["f"], []).append(e)

energy = np.zeros(TOTAL)  # printed area per frame, for the drone's swell
for f, evs in sorted(by_frame.items()):
    at = f * spf
    imp = [e for e in evs if e["kind"] == "impress"]
    small = imp and sum(e["area"] for e in imp) < 1500
    if small:
        # a stroke or a small mark (the plate's strokes counted one by one): a pitched tick, no platen
        x = imp[0]["x"]
        add(tick(), at, pan_of(x), 0.12)
        add(struck(ink_freq(imp[0]["ink"], f + 1), 0.35), at, pan_of(x), 0.035)
        energy[f] += 0.05
    elif imp:
        area = sum(e["area"] for e in imp)
        w = float(np.clip(np.log10(1 + area) / 5, 0.1, 1.0))
        x = sum(e["area"] * e["x"] for e in imp) / max(area, 1)
        add(thump(w), at, pan_of(x), 0.55 * w ** 0.8)
        # one struck tone per ink, weighted by that ink's area
        inks = {}
        for e in imp:
            inks[e["ink"]] = inks.get(e["ink"], 0) + e["area"]
        for ink, a in inks.items():
            if ink == "rule":
                continue
            g = 0.05 + 0.13 * float(np.clip(np.log10(1 + a) / 5, 0, 1))
            add(struck(ink_freq(ink, f + 1)), at, pan_of(x), g)
        energy[f] += w
    stamps = [e for e in evs if e["kind"] == "stamp"]
    if stamps:
        big = max(e["area"] for e in stamps)
        g = 0.18 + 0.22 * float(np.clip(np.log10(1 + big) / 5, 0, 1))
        add(stamp(), at, pan_of(stamps[0]["x"]), g)
        energy[f] += 0.3
    for e in evs:
        if e["kind"] == "tick":
            for k in range(e["n"]):
                add(tick(), at + k * spf / max(e["n"], 1), 0.5 + 0.15 * ((k % 2) * 2 - 1), 0.07)
        elif e["kind"] == "land":
            w = float(np.clip(e["area"] / 6, 0.3, 1.0))
            add(thump(w), at, pan_of(e["x"]), 0.75 * w)
            energy[f] += w
        elif e["kind"] == "second":
            # the second impression of words: struck with the first impression's tone, so a pink
            # second (offset by eta) beats against it and a green one (dead on) sounds in unison
            x = pan_of(e["x"])
            add(thump(0.35), at, x, 0.3)
            add(struck(F0, 2.2), at, x, 0.11)
            add(struck(F0 + DETUNE * e.get("eta", 0.0), 2.2), at, x, 0.11)
            energy[f] += 0.4
        elif e["kind"] == "key":
            add(stamp(), at, 0.3, 0.06)
            add(tick(), at, 0.3, 0.04)

# ---------- the press: pressure while a figure's t moves; the pass: the roller -------------------------
tf = np.arange(TOTAL) / FPS
ta = np.arange(N) / SR
pr = np.interp(ta, tf, np.convolve(press, np.ones(3) / 3, mode="same"))
noise = rng.standard_normal(N)
pressure = lp(noise, 160, 4) * np.clip(pr * 30, 0, 1.0) * 0.9
L += pressure * 0.7
R += pressure * 0.7
pa = np.interp(ta, tf, (passing > 0).astype(float))
roller = bp(noise[::-1].copy(), 250, 1400) * (0.6 + 0.4 * np.sin(2 * np.pi * 37 * ta)) * pa * 0.12
L += roller * 0.8
R += roller * 0.6

# ---------- the two tones -------------------------------------------------------------------------------
# swell: rises with what is printed and decays over about two and a half seconds to silence; while the
# crosses' two impressions are on the sheet (a measured offset, or registered) the pair is held, so the
# beating lasts exactly as long as the misregistration is shown, and the shots with nothing to measure rest
sw = lfilter([1.0], [1, -np.exp(-1 / (FPS * 1.2))], energy)
sw = 0.7 * np.tanh(sw / 2.0) + 0.5 * pink
swell = np.interp(ta, tf, sw)
swell = lfilter([0.0015], [1, -0.9985], swell) / 1.0  # 14 ms smoothing
e_a = np.interp(ta, tf, np.maximum(eta, 0))
on_b = lfilter([0.0005], [1, -0.9995], np.interp(ta, tf, pink))  # the pink tone enters over ~40 ms


def voice(freq_t, phase0=0.0):
    ph = 2 * np.pi * np.cumsum(freq_t) / SR + phase0
    return np.sin(ph) + 0.35 * np.sin(2 * ph) + 0.12 * np.sin(3 * ph)


a = voice(np.full(N, F0))
b = voice(F0 + DETUNE * e_a, 0.0)
drone = lp(a + on_b * b, 1800) * swell * 0.055
L += drone * 0.95
R += drone * 1.0

# ---------- master --------------------------------------------------------------------------------------
mix = np.stack([L, R], axis=1)
mix = hp(mix.T, 30).T
fade_out = (TOTAL / FPS) - 2.5
fade = np.clip((fade_out + 2.5 - ta) / 2.5, 0, 1)[:, None]
fade *= np.clip(ta / 0.05, 0, 1)[:, None]
mix *= fade
mix *= 0.7 / np.max(np.abs(mix))
out = (np.clip(mix, -1, 1) * 32767).astype("<i2")
with wave.open(sys.argv[2], "wb") as w:
    w.setnchannels(2)
    w.setsampwidth(2)
    w.setframerate(SR)
    w.writeframes(out.tobytes())
print("wrote", sys.argv[2], f"{len(mix) / SR:.1f} s", file=sys.stderr)
