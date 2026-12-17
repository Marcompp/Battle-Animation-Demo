"""(The FE set; tools/sfx_synth.py makes the current, original set.)
Make res://sfx/ from a folder of FE sound rips ("SFXs FE/FE SFX"): each chosen
sound is trimmed, capped in length and peak-normalized into a 16-bit mono wav.
The rips are not ours to share: never commit what this makes.
Usage: python -I tools/sfx_prep.py "<...>/SFXs FE/FE SFX" sfx"""
import os, sys, wave
import numpy as np

SRC, OUT = sys.argv[1:3]

# out name, source file (under the pack folder), max seconds (None = whole), target peak
SOUNDS = [
    ("swing1", "Combat/Attack 1", None, 0.6),
    ("swing2", "Combat/Attack 2", None, 0.6),
    ("swing3", "Combat/Attack 3", None, 0.6),
    ("swing4", "Combat/Attack 4", None, 0.6),
    ("hit1", "Combat/Attack Hit 1", None, 0.85),
    ("hit2", "Combat/Attack Hit 2", None, 0.85),
    ("hit3", "Combat/Attack Hit 3", None, 0.85),
    ("hit4", "Combat/Attack Hit 4", None, 0.85),
    ("miss1", "Combat/Attack Miss 1", None, 0.7),
    ("miss2", "Combat/Attack Miss 2", None, 0.7),
    ("miss3", "Combat/Attack Miss 3", None, 0.7),
    ("crit1", "Combat/Critical Hit 1", None, 0.9),
    ("crit2", "Combat/Critical Hit 2", None, 0.9),
    ("final", "Combat/Final Hit", None, 0.9),
    ("nodamage", "Combat/No Damage", None, 0.8),
    ("death", "Combat/Death", None, 0.8),
    ("heal", "Combat/Item", 1.2, 0.7),
    ("thud", "Combat/Wall Attack", None, 0.85),
    ("roar", "Combat/Myrrh Transform 2", None, 0.8),
    ("arrow", "Weapons/Bow Shoot", None, 0.7),
    ("handaxe", "Weapons/Hand Axe", None, 0.7),
    ("throw", "Weapons/Spear Throw", None, 0.7),
    ("skill", "Weapons/Legendary Weapon", None, 0.7),
    ("charge", "Magic/Berserk 1", None, 0.7),
    ("ward", "Magic/Aura1", None, 0.7),
    ("miracle", "Magic/Aura2", None, 0.75),
    ("leech", "Magic/Nosferatu2", None, 0.7),
    ("cast", "Magic/Summon 1", 0.8, 0.55),
    ("fire", "Magic/Fire1", None, 0.8),
    ("thunder", "Magic/Thunder", None, 0.8),
    ("wind", "Magic/Gleipnir2", None, 0.75),
    ("dark", "Magic/Flux1", None, 0.75),
    ("fenrir", "Magic/Fenrir", 1.5, 0.75),
    ("eclipse", "Magic/Eclipse2", None, 0.75),
    ("water", "Magic/Nosferatu4", None, 0.75),
    ("shine", "Magic/Ivaldi2", None, 0.75),
    ("purge", "Magic/Purge", None, 0.75),
    ("song", "Magic/Summon 2", None, 0.7),
]


def read(path):
    w = wave.open(path)
    n, sr, ch, sw = w.getnframes(), w.getframerate(), w.getnchannels(), w.getsampwidth()
    raw = w.readframes(n)
    if sw == 2:
        x = np.frombuffer(raw, "<i2").astype(np.float64) / 32768
    elif sw == 3:
        b = np.frombuffer(raw, np.uint8).reshape(-1, 3).astype(np.int32)
        v = b[:, 0] | (b[:, 1] << 8) | (b[:, 2] << 16)
        v = np.where(v >= 1 << 23, v - (1 << 24), v)
        x = v.astype(np.float64) / (1 << 23)
    elif sw == 1:
        x = (np.frombuffer(raw, np.uint8).astype(np.float64) - 128) / 128
    else:
        raise ValueError(f"{path}: {sw * 8}-bit not handled")
    return x.reshape(-1, ch).mean(axis=1), sr


def prep(src, max_s, peak):
    x, sr = read(src)
    x = x - x.mean()
    top = np.abs(x).max()
    on = np.argmax(np.abs(x) > top * 0.02)  # skip the silent lead-in
    x = x[max(0, on - int(sr * 0.003)):]
    if max_s and len(x) > max_s * sr:
        x = x[: int(max_s * sr)]
        f = int(sr * 0.08)
        x[-f:] *= np.linspace(1, 0, f)
    loud = np.nonzero(np.abs(x) > top * 0.004)[0]  # drop the silent tail
    x = x[: loud[-1] + 1] if len(loud) else x
    x = x / np.abs(x).max() * peak
    return (np.clip(x, -1, 1) * 32767).astype("<i2"), sr


os.makedirs(OUT, exist_ok=True)
for name, src, max_s, peak in SOUNDS:
    pcm, sr = prep(os.path.join(SRC, src + ".wav"), max_s, peak)
    with wave.open(os.path.join(OUT, name + ".wav"), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(sr)
        w.writeframes(pcm.tobytes())
    print(f"{name:8s} {len(pcm) / sr:5.2f}s {sr}Hz  <- {src}")
