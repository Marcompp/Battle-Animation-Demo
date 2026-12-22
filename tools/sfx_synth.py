"""Synthesize the battle's sound effects from scratch into res://sfx/ (made here, so
free to use). Every sound the game asks for has a recipe below, one function each.
Usage: python -I tools/sfx_synth.py sfx [name ...]   (names: remake only those)

The kit, all numpy: oscillators with pitch sweeps (osc), noise, a resonant
state-variable filter whose cutoff can sweep (svf), envelopes (env, decay),
an SNES-style feedback echo (echo), and a GBA-style lo-fi stage on every
sound at the end (lofi: 13 kHz sample-and-hold, 8-bit), for the grit of a
handheld's battle sounds. Written as 32 kHz mono wavs."""
import os, sys, wave
import numpy as np

SR = 32000
rng = np.random.default_rng(7)


# ---------------------------------------------------------------- building blocks

def t_(dur):
    return np.arange(int(dur * SR)) / SR


def ramp(a, b, dur, curve=1.0):
    """a -> b over dur; curve > 1 moves fast at first (exponential-ish)."""
    x = np.linspace(0, 1, int(dur * SR), endpoint=False)
    return a + (b - a) * (1 - (1 - x) ** curve)


def expo(a, b, dur):
    """a -> b exponentially (pitch sweeps sound even this way)."""
    return a * (b / a) ** np.linspace(0, 1, int(dur * SR), endpoint=False)


def osc(freq, dur, wave="sine", duty=0.5):
    """freq: a number or an array (a sweep) as long as the sound."""
    n = int(dur * SR)
    f = np.broadcast_to(np.asarray(freq, float), (n,))
    ph = np.cumsum(f) / SR
    ph -= np.floor(ph)
    if wave == "sine":
        return np.sin(2 * np.pi * ph)
    if wave == "square":
        return np.where(ph < duty, 1.0, -1.0)
    if wave == "saw":
        return 2 * ph - 1
    if wave == "tri":
        return 4 * np.abs(ph - 0.5) - 1
    raise ValueError(wave)


def noise(dur):
    return rng.uniform(-1, 1, int(dur * SR))


def svf(x, cutoff, q=0.7, mode="lp"):
    """Resonant state-variable filter (the zero-delay kind, stable at any
    cutoff); cutoff (Hz) a number or a sweep array. mode: lp, bp or hp."""
    n = len(x)
    fc = np.broadcast_to(np.asarray(cutoff, float), (n,))
    g = np.tan(np.pi * np.clip(fc, 20, SR * 0.45) / SR)
    k = 1.0 / q
    a1 = 1 / (1 + g * (g + k))
    a2 = g * a1
    a3 = g * a2
    ic1 = ic2 = 0.0
    out = np.empty(n)
    which = {"lp": 2, "bp": 1, "hp": 0}[mode]
    for i in range(n):
        v3 = x[i] - ic2
        v1 = a1[i] * ic1 + a2[i] * v3
        v2 = ic2 + a2[i] * ic1 + a3[i] * v3
        ic1 = 2 * v1 - ic1
        ic2 = 2 * v2 - ic2
        out[i] = v2 if which == 2 else (v1 if which == 1 else x[i] - k * v1 - v2)
    return out


def env(dur, a=0.005, d=None, curve=4.0):
    """Attack a seconds, then die away over the rest (curve: how sharp)."""
    n = int(dur * SR)
    na = max(1, min(n, int(a * SR)))
    e = np.ones(n)
    e[:na] = np.linspace(0, 1, na)
    rest = n - na
    if rest > 0:
        e[na:] = np.linspace(1, 0, rest) ** curve
    return e


def bell(dur, peak=0.4):
    """Swell up to a peak (fraction of dur), then fade: a whoosh's shape."""
    x = np.linspace(0, 1, int(dur * SR))
    return np.where(x < peak, (x / peak) ** 2, ((1 - x) / (1 - peak)) ** 2)


def at(dur, *parts):
    """Mix (start seconds, signal) parts into one sound dur long."""
    out = np.zeros(int(dur * SR))
    for start, s in parts:
        i = int(start * SR)
        s = s[: max(0, len(out) - i)]
        out[i: i + len(s)] += s
    return out


def echo(x, delay=0.09, fb=0.35, mix=0.35, tail=0.4):
    """SNES-style echo: a feedback delay, a little duller each repeat."""
    x = np.concatenate([x, np.zeros(int(tail * SR))])
    d = int(delay * SR)
    y = x.copy()
    for i in range(d, len(y)):
        y[i] += fb * (0.6 * y[i - d] + 0.4 * y[i - d - 1]) * mix / 0.35
    return x * (1 - mix) + y * mix


def crush(x, bits=10):
    q = 2 ** (bits - 1)
    return np.round(x * q) / q


def notes(names, step, dur, wave="square", duty=0.5, vol=1.0, curve=3.0, total=None):
    """Quick notes one after another (an arpeggio)."""
    parts = [(i * step, osc(hz(nm), dur, wave, duty) * env(dur, 0.003, curve=curve) * vol) for i, nm in enumerate(names)]
    return at(total or (step * (len(names) - 1) + dur), *parts)


def hz(name):
    """Pitch of a note name: "C5", "F#4", "Bb6"."""
    semis = {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}[name[0]]
    rest = name[1:]
    if rest[0] == "#":
        semis, rest = semis + 1, rest[1:]
    elif rest[0] == "b":
        semis, rest = semis - 1, rest[1:]
    return 440.0 * 2 ** (((int(rest) + 1) * 12 + semis - 69) / 12)


# ---------------------------------------------------------------- recipes

def swoosh(dur, f0, f1, q=1.5, peak=0.35, vol=1.0):
    return svf(noise(dur), expo(f0, f1, dur), q, "bp") * bell(dur, peak) * vol


def r_swing(dur, f0, f1, peak):
    # a blade cutting air: a broad band of noise sweeping up, bright and gritty
    s = swoosh(dur, f0, f1, 1.1, peak) * 1.3
    s += svf(noise(dur), 6000, 0.7, "hp") * bell(dur, peak) * 0.35
    s += svf(noise(dur), 700, 0.8, "lp") * bell(dur, peak + 0.1) * 0.5
    return np.tanh(s * 1.5)


def crunch(d, cut, curve=3.0):
    """Overdriven broadband noise: the meat of a GBA-style hit."""
    return np.tanh(svf(noise(d), cut, 0.5, "bp") * 5) * env(d, 0.0005, curve=curve)


def r_hit(f0, cut, tail_at):
    # a game cut, not a slap: the blade's bright zip, a square "chk" dropping
    # in pitch for the body, a thump and a darker crunch under it, then a
    # smaller second burst as the target takes it
    d = 0.34
    zip_ = osc(expo(2600, 700, 0.035), 0.035, "saw") * env(0.035, 0.0005, curve=1.5) * 0.6
    chk = svf(osc(expo(f0 * 4, f0 * 0.6, 0.09), 0.09, "square"), 2500, 0.7) * env(0.09, 0.0005, curve=2) * 0.8
    thump = osc(expo(f0, 45, 0.2), 0.2) * env(0.2, 0.001, curve=2) * 1.1
    main = svf(crunch(0.16, cut, 2.5), 3500, 0.7) * 0.8
    tail = svf(crunch(0.1, cut * 0.7, 2.0), 2500, 0.7) * 0.45
    hit = 0.008
    return np.tanh(at(d, (0, zip_), (hit, chk), (hit, thump), (hit, main), (tail_at, tail)) * 1.5)


def r_crit(shift):
    # a critical: the crunch stutters in quick pulses, a slam under it and a
    # metallic ring over it
    d = 0.75
    rate = 24 + shift * 4
    gate = (np.sin(2 * np.pi * rate * t_(d)) > -0.2).astype(float)
    gate = svf(gate, 400, 0.7)  # soften the chops a little
    stutter = crunch(d, 1800 + shift * 400, 1.6) * gate * 1.2
    slam = osc(expo(150, 35, 0.4), 0.4) * env(0.4, 0.001, curve=2) * 1.0
    ring = sum(osc(f * (1 + shift * 0.04), d) * env(d, 0.001, curve=2.5) * v
               for f, v in [(1180, 0.3), (1730, 0.22), (2410, 0.18), (3320, 0.1)])
    return np.tanh(at(d, (0, stutter), (0, slam), (0, ring), (0, noise(0.005) * 1.5)) * 1.5)


def sound_swing1(): return r_swing(0.16, 700, 4200, 0.45)
def sound_swing2(): return r_swing(0.12, 900, 5200, 0.5)
def sound_swing3(): return r_swing(0.20, 500, 3500, 0.4)
def sound_swing4(): return r_swing(0.24, 400, 3000, 0.5)
def sound_hit1(): return r_hit(170, 1800, 0.2)
def sound_hit2(): return r_hit(150, 1500, 0.18)
def sound_hit3(): return r_hit(190, 2200, 0.22)
def sound_hit4(): return r_hit(160, 1300, 0.2)
def sound_crit1(): return r_crit(0)
def sound_crit2(): return r_crit(1)


def sound_final():
    # the killing blow: a hit, then a falling square that drains away
    d = 0.7
    h = r_hit(130, 1400, 0.2) * 1.1
    fall = osc(expo(520, 70, 0.55), 0.55, "square", 0.25) * env(0.55, 0.005, curve=1.6) * 0.3
    fall = svf(fall, 2500, 0.7)
    return echo(at(d, (0, h), (0.06, fall)), 0.1, 0.3, 0.3, 0.3)


def r_miss(n, gap, f0):
    # the blade whiffs: quick airy whooshes, each a little higher and fainter
    parts = []
    for i in range(n):
        d = 0.13
        w = svf(noise(d), expo(f0 * 1.2 ** i, f0 * 3 * 1.2 ** i, d), 1.6, "bp") * bell(d, 0.3)
        w += svf(noise(d), 7000, 0.7, "hp") * bell(d, 0.3) * 0.3
        parts.append((i * gap, w * 0.75 ** i))
    return at(gap * (n - 1) + 0.13, *parts)


def sound_miss1(): return r_miss(3, 0.1, 1500)
def sound_miss2(): return r_miss(2, 0.08, 1800)
def sound_miss3(): return r_miss(3, 0.13, 1200)


def r_clang(base, dur, bright=1.0):
    partials = [(1.0, 0.5), (1.48, 0.35), (2.03, 0.3), (2.71, 0.2), (3.6, 0.12 * bright)]
    s = sum(osc(base * m, dur) * env(dur, 0.0005, curve=3 + i) * v for i, (m, v) in enumerate(partials))
    tick = svf(noise(0.02), 5000, 0.8, "hp") * env(0.02, 0.0005, curve=4)
    return at(dur, (0, s), (0, tick * 0.8))


def sound_nodamage():
    # a blow glancing off: a clank with a dull knock under it
    knock = osc(expo(200, 90, 0.08), 0.08) * env(0.08, 0.001, curve=3) * 0.6
    return echo(at(0.4, (0, r_clang(760, 0.4)), (0, knock)), 0.06, 0.25, 0.25, 0.2)


def sound_armor():
    # plate: a heavier, lower clank
    return at(0.3, (0, r_clang(430, 0.3, 0.6)), (0, osc(expo(160, 70, 0.1), 0.1) * env(0.1, 0.001) * 0.6))


def sound_death():
    # a fall eased in, not struck: a soft hollow tone swells up from below,
    # then sinks away with a breath of noise under it
    d = 1.1
    tone = osc(expo(330, 70, d), d, "square", 0.5) * env(d, 0.18, curve=1.6)
    tone = svf(tone, expo(700, 300, d), 0.9)
    vib = 1 + 0.03 * np.sin(2 * np.pi * 6 * t_(d))
    air = svf(noise(d), 700, 0.8) * env(d, 0.25, curve=2) * 0.35
    return echo(tone * vib * 0.8 + air, 0.12, 0.35, 0.35, 0.5)


def sound_heal():
    # one tick of the HP bar filling; _heal plays it per point, each a little
    # higher, so it climbs as the bar does
    d = 0.05
    s = osc(1000, d, "square", 0.25) * 0.5 + osc(2000, d, "sine") * 0.3
    return svf(s, 3500, 0.7) * env(d, 0.001, curve=2.5)


def sound_thud():
    d = 0.4
    s = osc(expo(110, 40, d), d) * env(d, 0.001, curve=2.5)
    s += svf(noise(d), expo(1500, 200, d), 0.8) * env(d, 0.001, curve=4) * 0.9
    return np.tanh(s * 1.5)


def sound_gun():
    # a black-powder crack: a sharp bright snap, a bark, then a short boom of smoke
    d = 0.5
    snap = svf(noise(d), expo(7000, 1500, d), 0.9) * env(d, 0.0003, curve=12) * 1.6
    bark = svf(noise(d), expo(2200, 300, d), 1.4, "bp") * env(d, 0.001, curve=5) * 1.3
    boom = osc(expo(120, 40, d), d) * env(d, 0.001, curve=3) * 0.8
    return echo(np.tanh((snap + bark + boom) * 1.8), 0.08, 0.2, 0.2, 0.25)


def sound_boom():
    # an explosion: a punch, then a long dark rumble breaking up
    d = 1.1
    punch = osc(expo(90, 28, d), d) * env(d, 0.002, curve=2.5)
    rumble = svf(noise(d), expo(2500, 120, d), 0.9) * env(d, 0.003, curve=1.8) * 1.4
    crackle = noise(d) * (rng.uniform(0, 1, int(d * SR)) > 0.995) * env(d, 0.0, curve=2) * 1.5
    return np.tanh((punch + rumble + crackle) * 1.6)


def sound_roar():
    # a beast: a low growling saw, its pitch heaving, through a moving mouth
    d = 0.8
    f = 85 * (1 + 0.25 * np.sin(np.pi * np.linspace(0, 1, int(d * SR)))) * (1 + 0.04 * np.sin(2 * np.pi * 23 * t_(d)))
    voice = osc(f, d, "saw") + osc(f * 1.01, d, "saw") * 0.7
    mouth = svf(voice, 400 + 1100 * bell(d, 0.3), 2.5, "bp")
    grit = svf(noise(d), 700, 1.0, "bp") * bell(d, 0.3) * 0.5
    return np.tanh((mouth * 1.6 + grit) * bell(d, 0.15) ** 0.5 * 1.4)


def sound_saw():
    # a two-stroke chainsaw revving: a buzzing pulse whose pitch climbs, the chain's rattle over it
    d = 0.6
    f = expo(70, 115, d)
    eng = osc(f, d, "square", 0.3) * 0.7 + osc(f * 2.01, d, "saw") * 0.4
    eng = svf(eng, 1800, 1.2)
    chain = svf(noise(d), expo(2500, 4200, d), 2.0, "bp") * (0.6 + 0.4 * osc(f * 3, d, "square", 0.5))
    s = (eng + chain * 0.5) * bell(d, 0.35) ** 0.4
    return np.tanh(s * 1.8)


def pluck(f, d, decay=0.995):
    """A plucked string (Karplus-Strong): a burst of noise, looped and smoothed."""
    n, p = int(d * SR), int(SR / f)
    buf = rng.uniform(-1, 1, p)
    out = np.empty(n)
    for i in range(n):
        k = i % p
        out[i] = buf[k]
        buf[k] = decay * 0.5 * (buf[k] + buf[(k + 1) % p])
    return out


def sound_arrow():
    # loosed: the string's snap, a taut twang driven hard, the bow's thunk
    # and the arrow ripping away
    d = 0.45
    snap = svf(noise(0.012), 3000, 0.8, "hp") * env(0.012, 0.0003, curve=2) * 1.2
    twang = np.tanh(pluck(140, 0.35) * env(0.35, 0.001, curve=1.5) * 2.5) * 0.6
    thunk = osc(expo(220, 90, 0.07), 0.07) * env(0.07, 0.0005, curve=2) * 0.8
    rip = svf(noise(0.18), expo(1500, 7000, 0.18), 1.8, "bp") * bell(0.18, 0.25) * 0.9
    return np.tanh(at(d, (0, snap), (0, thunk), (0.002, twang), (0.02, rip)) * 1.3)


def sound_handaxe():
    # a spinning axe: a whirring band of noise pulsing with each turn
    d = 0.3
    spin = 0.5 + 0.5 * np.sin(2 * np.pi * 28 * t_(d)) ** 2
    return svf(noise(d), expo(900, 2200, d), 3.0, "bp") * spin * bell(d, 0.4) * 1.2


def sound_throw():
    # a spear's heavier whoosh
    return swoosh(0.24, 500, 2600, 2.5, 0.35, 1.1) + svf(noise(0.24), 400, 0.8) * bell(0.24, 0.35) * 0.4


def sound_skill():
    # a skill takes hold, without fanfare: a soft airy rise, a faint glint on top
    d = 0.4
    air = svf(noise(d), expo(1200, 5000, d), 2.5, "bp") * bell(d, 0.7) * 0.7
    hum = osc(expo(500, 1000, d), d, "tri") * bell(d, 0.7) * 0.15
    glint = osc(hz("E7"), 0.12, "sine") * env(0.12, 0.002, curve=3) * 0.12
    return echo(at(0.45, (0, air + hum), (0.27, glint)), 0.08, 0.25, 0.25, 0.25)


def sound_charge():
    # gathering power under the action: a low hum rising with a soft shimmer,
    # and a small glint as it peaks
    d = 0.7
    f = expo(150, 600, d)
    hum = (osc(f, d, "tri") + 0.4 * osc(f * 2.005, d, "sine")) * 0.5
    shim = svf(noise(d), expo(2000, 7000, d), 3.0, "bp") * 0.25
    rise = (hum + shim) * ramp(0.1, 1, d, 0.7) * bell(d, 0.85)
    glint = osc(hz("B6"), 0.12, "sine") * env(0.12, 0.002, curve=3) * 0.2
    return at(0.85, (0, rise), (0.62, glint))


def r_pad(names, d, wave="tri", vib=0.006, a=0.15):
    s = sum(osc(hz(nm) * (1 + vib * np.sin(2 * np.pi * (5 + i) * t_(d))), d, wave) for i, nm in enumerate(names))
    return s / len(names) * env(d, a, curve=1.5)


def sound_ward():
    # a magic seal flares: a shimmering chord and a bright edge
    d = 0.6
    s = r_pad(["E5", "B5", "E6", "G#6"], d, "sine", 0.01, 0.01)
    edge = svf(noise(d), 7000, 2.0, "bp") * env(d, 0.002, curve=5) * 0.3
    return echo(s + edge, 0.09, 0.35, 0.35, 0.4)


def sound_miracle():
    # held on their feet by light: a swelling choir chord, sparkles falling through
    d = 1.1
    pad = r_pad(["C5", "G5", "C6", "E6", "G6"], d, "sine", 0.008, 0.35)
    sp = sum(at(d, (st, osc(hz(nm), 0.18, "sine") * env(0.18, 0.002, curve=3) * 0.25))
             for st, nm in [(0.2, "C7"), (0.32, "G7"), (0.46, "E7"), (0.6, "C8"), (0.72, "G7")])
    return echo(pad + sp, 0.13, 0.4, 0.4, 0.5)


def sound_leech():
    # life drawn out, quietly: a soft falling slurp and a small swallow
    d = 0.5
    f = np.concatenate([expo(700, 260, 0.35), expo(260, 420, d - 0.35)])
    tone = osc(f, d, "sine") * env(d, 0.04, curve=1.5) * 0.5
    cut = np.concatenate([expo(2500, 600, 0.35), expo(600, 1200, d - 0.35)])
    slurp = svf(noise(d), cut, 4.0, "bp") * bell(d, 0.4) * 0.35
    return tone + slurp


def sound_cast():
    # a spell circle opens: soft rising shimmer
    d = 0.6
    s = osc(expo(400, 1600, d), d, "tri") * 0.35 + osc(expo(600, 2400, d), d, "sine") * 0.25
    s = s * bell(d, 0.6)
    air = svf(noise(d), expo(1500, 6000, d), 2.0, "bp") * bell(d, 0.6) * 0.3
    return echo(s + air, 0.09, 0.3, 0.3, 0.3)


def sound_fire():
    # flames: a whoomp, then a crackling roar
    d = 0.8
    whoomp = svf(noise(d), expo(300, 2500, d), 1.0) * env(d, 0.02, curve=2) * 1.2
    flick = 0.6 + 0.4 * np.abs(svf(noise(d), 30, 0.7))
    crackle = svf(noise(d) * (rng.uniform(0, 1, int(d * SR)) > 0.985), 4000, 0.7, "hp") * env(d, 0.05, curve=1.5) * 2.0
    return np.tanh((whoomp * flick + crackle) * 1.4)


def sound_thunder():
    # a crack that splits the air, then rolling rumble
    d = 1.2
    crack = svf(noise(d), expo(8000, 2000, d), 0.8) * env(d, 0.0005, curve=14) * 2.0
    zap = osc(expo(1800, 200, 0.15), 0.15, "square", 0.5) * env(0.15, 0.001, curve=3) * 0.3
    rumble = svf(noise(d), expo(900, 120, d), 0.9) * env(d, 0.03, curve=1.6) * 1.6
    am = 0.7 + 0.3 * np.sin(2 * np.pi * 6 * t_(d))
    return np.tanh(at(d, (0, crack), (0, zap), (0.02, rumble * am)) * 1.5)


def sound_wind():
    # a gust: howling noise, its pitch swinging
    d = 1.0
    cut = 900 + 700 * np.sin(2 * np.pi * 1.6 * t_(d)) + 400 * np.sin(2 * np.pi * 4.1 * t_(d))
    howl = svf(noise(d), cut, 6.0, "bp") * 1.2
    body = svf(noise(d), 600, 0.8) * 0.3
    return (howl + body) * bell(d, 0.35)


def sound_dark():
    # dark magic: low detuned buzz falling, with a whispering hiss
    d = 1.0
    f = expo(160, 70, d)
    s = osc(f, d, "saw") + osc(f * 1.013, d, "saw") + osc(f * 0.5, d, "square") * 0.6
    s = svf(s, 400 + 1400 * bell(d, 0.25), 3.0) * 0.4
    hiss = svf(noise(d), 3000, 3.0, "bp") * bell(d, 0.2) * 0.3
    return echo((s + hiss) * bell(d, 0.15) ** 0.6, 0.11, 0.35, 0.3, 0.4)


def sound_fenrir():
    # deeper dark: a rumble rising from below and a gulf of a chord
    d = 1.3
    f = expo(55, 90, d)
    s = osc(f, d, "saw") + osc(f * 1.5, d, "saw") * 0.6 + osc(f * 1.02, d, "square") * 0.6
    s = svf(s, 300 + 900 * bell(d, 0.5), 2.5) * 0.5
    rum = svf(noise(d), 200, 0.8) * bell(d, 0.5) * 0.8
    return echo(np.tanh((s + rum) * bell(d, 0.4) ** 0.5 * 1.5), 0.13, 0.35, 0.3, 0.5)


def sound_eclipse():
    # swallowed light: a swell sucked inward, then cut off with a thump
    d = 0.9
    swell = svf(noise(d), expo(6000, 300, d), 2.0, "bp") * np.linspace(0, 1, int(d * SR)) ** 2.5 * 1.3
    tone = osc(expo(800, 100, d), d, "tri") * np.linspace(0, 1, int(d * SR)) ** 2 * 0.5
    thump = osc(expo(120, 40, 0.3), 0.3) * env(0.3, 0.001, curve=3)
    return echo(at(1.2, (0, swell + tone), (d, thump)), 0.12, 0.3, 0.3, 0.4)


def sound_water():
    # ooze: wet bubbles rising
    d = 0.8
    parts = []
    for i in range(14):
        st = rng.uniform(0, d - 0.08)
        f0 = rng.uniform(300, 900)
        bd = rng.uniform(0.04, 0.08)
        parts.append((st, osc(expo(f0, f0 * 2.2, bd), bd) * env(bd, 0.003, curve=2) * rng.uniform(0.3, 0.7)))
    slosh = svf(noise(d), 500, 1.5, "bp") * bell(d, 0.3) * 0.4
    return echo(at(d, *parts) + slosh, 0.07, 0.25, 0.25, 0.25)


def sound_shine():
    # starlight: a quick descending glitter over a bright held tone
    d = 0.9
    glit = notes(["E8", "B7", "G#7", "E7", "B6", "G#6", "E6"], 0.05, 0.25, "sine", vol=0.4, curve=3, total=d)
    hold = r_pad(["E6", "B6"], d, "tri", 0.004, 0.02) * 0.5
    return echo(glit + hold, 0.1, 0.4, 0.4, 0.5)


def sound_purge():
    # holy light: a beam's bright chord swelling, edged with sizzle
    d = 0.9
    chord = r_pad(["A5", "C#6", "E6", "A6"], d, "square", 0.003, 0.08) * 0.35
    chord = svf(chord, 3500, 0.7)
    sizzle = svf(noise(d), 9000, 0.7, "hp") * bell(d, 0.3) * 0.25
    return echo(chord + sizzle, 0.1, 0.35, 0.35, 0.4)


def sound_song():
    # a lute's spell: a little four-note phrase, plucked
    s = notes(["G5", "B5", "D6", "G6"], 0.12, 0.4, "tri", vol=0.7, curve=2.5)
    s += notes(["G5", "B5", "D6", "G6"], 0.12, 0.4, "square", 0.125, vol=0.15, curve=4)
    return echo(s, 0.15, 0.4, 0.4, 0.5)


def sound_coin():
    # money: two ringing pings
    return echo(notes(["B6", "E7"], 0.07, 0.3, "square", 0.5, vol=0.35, curve=2.5), 0.06, 0.25, 0.2, 0.2)


def sound_click():
    return osc(1600, 0.04, "square", 0.5) * env(0.04, 0.001, curve=3) * 0.5


SOUNDS = {name[6:]: f for name, f in globals().items() if name.startswith("sound_")}
PEAKS = {"heal": 0.5, "skill": 0.6, "charge": 0.6, "leech": 0.6, "swing": 0.6, "miss": 0.65, "hit": 0.85, "crit": 0.9, "final": 0.9, "click": 0.5, "coin": 0.6}


def lofi(x, rate=13379, bits=8):
    """GBA-style grit: hold each sample at a low rate (no smoothing, so it
    aliases) and round to few bits."""
    idx = (np.floor(np.arange(len(x)) * rate / SR) * SR / rate).astype(int)
    q = 2 ** (bits - 1)
    return np.round(x[np.minimum(idx, len(x) - 1)] * q) / q


def write(path, x, peak):
    x = x - x.mean()
    loud = np.nonzero(np.abs(x) > np.abs(x).max() * 0.003)[0]  # drop the silent tail
    x = x[: loud[-1] + 1] if len(loud) else x
    f = min(len(x), int(SR * 0.01))
    x[len(x) - f:] *= np.linspace(1, 0, f)
    x = lofi(x / np.abs(x).max() * peak)
    pcm = (np.clip(x, -1, 1) * 32767).astype("<i2")
    with wave.open(path, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(pcm.tobytes())
    return len(pcm) / SR


if __name__ == "__main__":
    out = sys.argv[1]
    names = sys.argv[2:] or list(SOUNDS)
    os.makedirs(out, exist_ok=True)
    for name in names:
        peak = next((v for k, v in PEAKS.items() if name.startswith(k)), 0.8)
        secs = write(os.path.join(out, name + ".wav"), SOUNDS[name](), peak)
        print(f"{name:9s} {secs:4.2f}s")
