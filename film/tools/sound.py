#!/usr/bin/env python3
"""The soundtrack, synthesised with numpy and scipy from the score (out/score.json, written by
tools/score.ts from the same sheets that draw the picture). No samples, no music library.

Three layers, and only the first is data:

1. THE TONES (data). While the registration crosses' pink impression is printed, two tones are
   held: 220 Hz for the ink impression and 220 + 30·eta Hz for the pink, where eta is the crosses'
   offset at that frame. They beat at 30·eta per second (twice and three times that in the upper
   partials, which carry the beating on small speakers) and fall into unison when the crosses
   register. A second impression of words strikes the same pair once (pink beats, green is in
   unison). Nothing else in the mix is a number.
2. THE BACKING (atmosphere, not data). An analogue-style synthesiser: detuned saw pads through a
   slowly moving low-pass filter, a sine sub-bass, long reverb, and portamento between chords.
   Dramaturgy only: the chord is suspended while something is being measured and resolves
   (sus4 -> major) when the exact map P lands and when the checked theorems register; the filter
   opens while forms are being printed (the score's press column) and closes on the statement
   cards. Version "seq" adds a quiet eighth-note sequence locked to the 120 bpm grid that plays
   while figures are built and stops when P lands and when the Lean impression registers.
   While the tones are held, the backing is cut out of the bands around 220 Hz and 440 Hz and
   lowered, so nothing masks or detunes the beating.
3. THE BUILDS (soft, tonal, few). A large form landing is a short filtered pluck in its ink's
   register; words landing are a soft sub bloom; a press coming to rest is a deeper bloom. Strokes,
   key entries and cuts make no sound. No noise bursts; every event fades in and out.

Usage: sound.py score.json out.wav [--backing pad|seq] [--stems DIR]
"""
import argparse
import json
import wave

import numpy as np
from scipy.signal import butter, fftconvolve, sosfilt, sosfilt_zi

ap = argparse.ArgumentParser()
ap.add_argument("score")
ap.add_argument("out")
ap.add_argument("--backing", choices=["pad", "seq"], default="seq")
ap.add_argument("--stems")
args = ap.parse_args()

SR = 48000
F0 = 220.0          # the ink impression's tone (A3)
DETUNE = 30.0       # Hz of detune per unit of eta: eta = 0.0564 beats at 1.69 Hz
rng = np.random.default_rng(1108)

score = json.load(open(args.score))
FPS = score["fps"]
spf = SR / FPS
TOTAL = score["total"]
N = int(TOTAL / FPS * SR) + SR // 2
fr = score["frames"]
shot = np.array([r[0] + 1 for r in fr])            # 1-based shot number per frame
eta = np.array([(-1.0 if r[2] is None else r[2]) for r in fr])
held_f = np.array([r[3] for r in fr], dtype=float)  # the crosses' pink is printed: tones held
press_f = np.array([r[4] for r in fr], dtype=float)
starts = {s["n"]: s["start"] for s in score["shots"]}
tf = np.arange(TOTAL) / FPS
ta = np.arange(N) / SR


def at_audio(x):
    return np.interp(ta, tf, x)


def smooth(x, seconds):
    """One-pole smoothing of a control signal at audio rate (no steps, no clicks)."""
    a = np.exp(-1 / (seconds * SR))
    from scipy.signal import lfilter
    return lfilter([1 - a], [1, -a], x)


def sos(kind, f, order=2):
    return butter(order, f, btype=kind, fs=SR, output="sos")


def fade(x, a=0.004, b=0.02):
    """Fade an event in and out so it never starts or ends on a step."""
    n = len(x)
    na, nb = min(int(a * SR), n // 2), min(int(b * SR), n // 2)
    x = x.copy()
    x[:na] *= np.linspace(0, 1, na)
    x[n - nb:] *= np.linspace(1, 0, nb)
    return x


class Bus:
    def __init__(self):
        self.L = np.zeros(N)
        self.R = np.zeros(N)

    def add(self, sig, at, pan=0.5, gain=1.0):
        at = int(at)
        if at >= N or at < 0:
            return
        sig = sig[: N - at] * gain
        self.L[at:at + len(sig)] += sig * np.sqrt(1 - pan)
        self.R[at:at + len(sig)] += sig * np.sqrt(pan)

    def stereo(self):
        return np.stack([self.L, self.R])


def pan_of(x):
    return float(np.clip(0.5 + (x / score["width"] - 0.5) * 0.6, 0.15, 0.85))


held = np.clip(smooth(at_audio(held_f), 0.04), 0, 1)

# ---------- 1. the tones (data) -------------------------------------------------------------------------
def voice(freq_t, phase0=0.0):
    ph = 2 * np.pi * np.cumsum(freq_t) / SR + phase0
    # upper partials stronger than a pure tone: the beating is carried at 440 and 660 Hz on laptops
    return np.sin(ph) + 0.55 * np.sin(2 * ph) + 0.25 * np.sin(3 * ph)


e_a = at_audio(np.maximum(eta, 0))
tones = Bus()
a = voice(np.full(N, F0))
b = voice(F0 + DETUNE * e_a)
pair = (a + b) * held * 0.095
tones.L += pair
tones.R += pair


def struck(freq, decay=2.0):
    n = int(decay * 3 * SR)
    t = np.arange(n) / SR
    x = np.sin(2 * np.pi * freq * t) + 0.45 * np.sin(4 * np.pi * freq * t) * np.exp(-t / (decay * 0.5))
    return fade(x * np.clip(t / 0.006, 0, 1) * np.exp(-t / decay), 0.006, 0.05)


for e in score["events"]:
    if e["kind"] == "second":
        at = e["f"] * spf
        p = pan_of(e["x"])
        tones.add(struck(F0), at, p, 0.09)
        tones.add(struck(F0 + DETUNE * e.get("eta", 0.0)), at, p, 0.09)

# ---------- 2. the backing (atmosphere) -----------------------------------------------------------------
# chords: a sub root and five voices; portamento carries each voice to its place in the next chord
SUS = [55.0, 82.41, 110.0, 164.81, 293.66, 329.63]      # A sus4
MAJ = [55.0, 82.41, 110.0, 164.81, 277.18, 329.63]      # A major (the fourth falls to the third)
FMAJ7 = [43.65, 87.31, 130.81, 164.81, 261.63, 329.63]  # F maj7
DM9 = [36.71, 73.42, 110.0, 174.61, 261.63, 329.63]     # D minor 9
EM9 = [41.20, 82.41, 123.47, 196.0, 293.66, 369.99]     # E minor 9
P_LANDS = starts[3] + 15          # shot 3, beat 1 (src/scenes/opening.ts S3.P)
REGISTERED = starts[11] + 105     # shot 11, beat 7: the crosses come into register (figures.ts S11.REGISTER)
plan = []                         # (frame, chord)
plan.append((0, SUS))
plan.append((P_LANDS, MAJ))
plan.append((starts[5], FMAJ7))
plan.append((starts[8], DM9))
plan.append((starts[9], EM9))
plan.append((starts[10], SUS))
plan.append((REGISTERED, MAJ))
chord_f = np.zeros((TOTAL, 6))
for i, (f0, ch) in enumerate(plan):
    f1 = plan[i + 1][0] if i + 1 < len(plan) else TOTAL
    chord_f[f0:f1] = ch
freqs = np.stack([smooth(at_audio(chord_f[:, k]), 0.18) for k in range(6)])  # portamento ~0.4 s

cards = np.isin(shot, [4, 8, 12, 13]).astype(float)
level_f = 1.0 - 0.65 * cards
level_f[: int(1.5 * FPS)] *= np.linspace(0, 1, int(1.5 * FPS)) ** 2
level = smooth(at_audio(level_f), 0.5)


def saw(freq_t, phase0):
    ph = (np.cumsum(freq_t) / SR + phase0) % 1.0
    return 2 * ph - 1


pad = np.zeros((2, N))
for k in range(1, 6):
    for d, side in ((-0.07, 0), (0.0, None), (0.07, 1)):  # three saws detuned by ±7 cents-ish (×1.004)
        f = freqs[k] * (1 + d * 0.06)
        s = saw(f, rng.random()) * (0.85 if d else 1.0)
        if side is None:
            pad += s * 0.5
        else:
            pad[side] += s
pad /= 15.0

# the moving low-pass: opens while forms are printed (the score's press), closes on the cards,
# breathes slowly (0.04 Hz) otherwise
press = smooth(at_audio(np.convolve(press_f, np.ones(9) / 9, mode="same")), 0.6)
cut = 600 + 1100 * np.clip(press * 2.5, 0, 1) + 160 * np.sin(2 * np.pi * 0.04 * ta) - 180 * smooth(at_audio(cards), 0.8)
cut = np.clip(cut, 220, 1800)
BLOCK = 1024
out = np.zeros_like(pad)
for ch in range(2):
    zi = None
    for i in range(0, N, BLOCK):
        c = float(np.mean(cut[i:i + BLOCK]))
        s_ = sos("low", c, 4)
        if zi is None:
            zi = sosfilt_zi(s_) * 0
        out[ch, i:i + BLOCK], zi = sosfilt(s_, pad[ch, i:i + BLOCK], zi=zi)
# small speakers (critique 2, W7): the pad's fundamentals below about 90 Hz are thinned, and the
# bass line is carried an octave up (73-110 Hz) with two upper partials, so it is heard as pitch on
# a laptop or phone instead of as 42-56 Hz that they cannot play
pad = sosfilt(sos("high", 130, 2), out) * level
ph_sub = 2 * np.pi * np.cumsum(2 * freqs[0]) / SR
sub = (np.sin(ph_sub) + 0.45 * np.sin(2 * ph_sub) + 0.2 * np.sin(3 * ph_sub)) * 0.05 * level
# air: a quiet glassy shimmer, the chord's three upper voices three and four octaves up (about
# 2.2-5.9 kHz), slowly breathing; it follows the pad's level and fades out on the cards
shimmer = np.zeros(N)
for k, (mult, amp) in enumerate([(8, 1.0), (16, 0.6)]):
    for v in (3, 4, 5):
        shimmer += amp * np.sin(2 * np.pi * np.cumsum(freqs[v] * mult) / SR + v) * (0.6 + 0.4 * np.sin(2 * np.pi * (0.07 + 0.013 * v) * ta + k))
shimmer *= 0.011 * level * (1 - 0.8 * smooth(at_audio(cards), 0.8))
backing = pad + sub + np.stack([shimmer, np.roll(shimmer, int(0.011 * SR))])

if args.backing == "seq":
    # eighth notes at 120 bpm (4 a second), on the chord's upper voices, an octave up where they sit
    # low; plays while figures are built; stops when P lands and when the Lean impression registers
    active = np.zeros(TOTAL)
    for n_ in (1, 2, 5, 6, 7, 9, 11):
        a0 = starts[n_]
        a1 = starts[n_ + 1] if n_ + 1 in starts else TOTAL
        active[a0:a1] = 1
    active[P_LANDS:starts[4]] = 0
    active[REGISTERED:starts[12]] = 0
    PATTERN = [3, 5, 4, 5, 2, 5, 4, 3]
    seq = np.zeros((2, N))
    eighth = FPS * 0.25
    n_note = int(0.9 * SR)
    t = np.arange(n_note) / SR
    j = 0
    f = 0.0
    while f < TOTAL:
        fi = int(f)
        if active[fi]:
            v = PATTERN[j % len(PATTERN)]
            hz = chord_f[fi, v] * (2 if chord_f[fi, v] < 200 else 1)
            # a filtered pluck: harmonics that die away faster the higher they are
            x = sum((1 / h) * np.sin(2 * np.pi * hz * h * t) * np.exp(-t / (0.32 / h ** 0.8)) for h in range(1, 7))
            x = fade(x * np.clip(t / 0.005, 0, 1), 0.005, 0.1)
            g = 0.026 * (1.0 if j % 4 == 0 else 0.7)
            p = 0.35 if j % 2 else 0.65
            seq[0, int(fi * spf):int(fi * spf) + n_note] += (x * g * np.sqrt(1 - p))[: N - int(fi * spf)]
            seq[1, int(fi * spf):int(fi * spf) + n_note] += (x * g * np.sqrt(p))[: N - int(fi * spf)]
        j += 1
        f += eighth
    # a dotted-eighth delay, ping-pong, three repeats
    D = int(0.375 * SR)
    dl = np.zeros_like(seq)
    for r in range(1, 4):
        dl[r % 2, D * r:] += 0.5 * (seq[0] + seq[1])[: N - D * r] * (0.42 ** r)
    backing = backing * 0.8 + seq + sosfilt(sos("low", 2500), dl)

# ---------- 3. the builds (soft, tonal, few) ------------------------------------------------------------
builds = Bus()
PITCH = {"cyan": 164.81, "ink": 329.63, "green": 659.26, "yellow": 493.88, "pink": 329.63, "muted": 329.63}


def pluck(hz, decay=0.5, detune=0.0):
    n = int(decay * 4 * SR)
    t = np.arange(n) / SR
    x = sum((1 / h ** 1.3) * np.sin(2 * np.pi * (hz + detune) * h * t) * np.exp(-t / (decay / h)) for h in range(1, 5))
    if detune:
        x = 0.5 * x + 0.5 * sum((1 / h ** 1.3) * np.sin(2 * np.pi * hz * h * t) * np.exp(-t / (decay / h)) for h in range(1, 5))
    return fade(x * np.clip(t / 0.006, 0, 1), 0.006, 0.08)


def bloom(f_hi, f_lo, decay):
    """A soft sine whose pitch settles (a felt mallet on a synthesiser drum, without the click)."""
    n = int(decay * 4 * SR)
    t = np.arange(n) / SR
    f = f_lo + (f_hi - f_lo) * np.exp(-t / 0.05)
    x = np.sin(2 * np.pi * np.cumsum(f) / SR) * np.clip(t / 0.012, 0, 1) * np.exp(-t / decay)
    return fade(x, 0.012, 0.05)


last_pluck = -99
by_frame = {}
for e in score["events"]:
    by_frame.setdefault(e["f"], []).append(e)
for f, evs in sorted(by_frame.items()):
    at = f * spf
    imp = [e for e in evs if e["kind"] == "impress" and e["area"] >= 1500]
    if imp and f - last_pluck >= 7:  # at most one pluck per half beat
        big = max(imp, key=lambda e: e["area"])
        area = sum(e["area"] for e in imp)
        g = 0.035 + 0.035 * float(np.clip(np.log10(1 + area) / 5 - 0.6, 0, 1))
        det = DETUNE * max(eta[min(f, TOTAL - 1)], 0) * 1.5 if big["ink"] == "pink" else 0.0
        builds.add(pluck(PITCH.get(big["ink"], 329.63), 0.45, det), at, pan_of(big["x"]), g)
        last_pluck = f
    if any(e["kind"] == "stamp" for e in evs):
        builds.add(bloom(120, 70, 0.22), at, 0.5, 0.10)
    for e in evs:
        if e["kind"] == "land":
            w = float(np.clip(e["area"] / 6, 0.3, 1.0))
            builds.add(bloom(90, 48, 0.45), at, pan_of(e["x"]), 0.16 * w)

# ---------- reverb (backing and builds; the tones stay dry so their beating stays clean) -----------------
n_ir = int(2.8 * SR)
t_ir = np.arange(n_ir) / SR
ir = np.stack([rng.standard_normal(n_ir), rng.standard_normal(n_ir)]) * np.exp(-t_ir / 0.55)
ir = sosfilt(sos("low", 9000), ir)
ir = sosfilt(sos("high", 120), ir)
ir /= np.sqrt(np.sum(ir ** 2, axis=1, keepdims=True))
ir[:, : int(0.02 * SR)] *= np.linspace(0, 1, int(0.02 * SR))


def verb(x, wet):
    w = np.stack([fftconvolve(x[c], ir[c])[:N] for c in range(2)])
    return x + wet * w


back = verb(backing, 0.5)
bld = verb(builds.stereo(), 0.35)

# ---------- keep the tones clear: cut the backing around 220 and 440 Hz while they are held --------------
notch_src = back + bld
bands = sosfilt(sos("band", [185, 265], 3), notch_src) + sosfilt(sos("band", [400, 495], 3), notch_src) \
    + sosfilt(sos("band", [620, 700], 2), notch_src)
under = (notch_src - held * 0.95 * bands) * (1 - 0.5 * held)

mix = tones.stereo() + under
mix = sosfilt(sos("high", 34, 4), mix)
end = (TOTAL / FPS)
mix *= np.clip((end - ta) / 2.5, 0, 1) * np.clip(ta / 0.3, 0, 1) ** 2
peak = np.max(np.abs(mix))
mix *= 0.7 / peak


def write(path, x):
    y = (np.clip(x.T, -1, 1) * 32767).astype("<i2")
    with wave.open(path, "wb") as w:
        w.setnchannels(2)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(y.tobytes())


write(args.out, mix)
if args.stems:
    k = 0.7 / peak
    write(f"{args.stems}/tones.wav", tones.stereo() * k)
    write(f"{args.stems}/backing.wav", (back - held * 0.95 * (sosfilt(sos("band", [185, 265], 3), back) + sosfilt(sos("band", [400, 495], 3), back) + sosfilt(sos("band", [620, 700], 2), back))) * (1 - 0.5 * held) * k)
    write(f"{args.stems}/builds.wav", bld * k)
print("wrote", args.out, f"{len(ta) / SR:.1f} s, backing {args.backing}")
