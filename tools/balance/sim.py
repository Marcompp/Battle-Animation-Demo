import re, random, sys, json, copy, zlib, os, time, pickle, hashlib
from multiprocessing import Pool
from collections import Counter
import rules_key

ORDER = ["petrify", "silencer", "detonate", "astra", "aether", "triforce", "roulette", "bane", "eclipse", "sever", "meteor", "topple", "luna", "ignis", "nox", "reversal", "karma", "grudge", "terra", "sol"]
KNOWN = set(ORDER) | {"ward", "phase", "leech", "wrath", "again", "aegis", "parry", "miracle", "resolve", "cancel",
                      "grace", "deadeye", "lock-in", "counter",
                      "perfection", "all-out", "veteran", "favor", "bravado", "sidestep", "endure", "echo", "regen",
                      "headshot", "pursuit", "bloodthirst", "grit", "desperado",
                      "momentum", "rally", "absorb", "reflect", "vantage", "disarm", "hex",
                      "dread", "impact", "poise", "freeze", "thorn", "sap", "riposte", "spite", "focus",
                      "hype", "equality", "luck",
                      "crush", "finisher", "shock", "assay", "rattle", "awe", "pendulum", "zen",
                      "alert", "predator", "dominate", "revive", "seal", "surge", "deathmatch", "encore", "hurrah", "mimic",
                      "abscond", "chaos", "dull", "omen", "blight", "mirror", "emulate"}

IGNIS = lambda a, d, base: base + a.df
# Momentum: + this much damage per hit it has landed so far this fight (never resets)
MOMENTUM = 2

def load(paths):
    # The roster (roster.gd) and _pick_enemy (scenes.gd) live in separate layers; read them as one text.
    src = "\n".join(open(p, encoding="utf-8").read() for p in paths)
    head = src[:src.index("func _pick_enemy")]
    F = {}
    for m in re.finditer(r'var (\w+) := _make\("([^"]+)", "([^"]+)", (\d+), (\d+), (\d+), (\d+)', head):
        v, name, wpn, hp, dmg, hit, crt = m.groups()
        F[v] = dict(name=name, hp=int(hp), dmg=int(dmg), hit=int(hit), crt=int(crt), skills={}, df=0, eva=0, wt="sword")
    for m in re.finditer(r'\t(\w+)\.skills = \{([^}]*)\}', head):
        if m.group(1) in F: F[m.group(1)]["skills"] = {k: int(x) for k, x in re.findall(r'"([\w-]+)":\s*(\d+)', m.group(2))}
    for m in re.finditer(r'\t(\w+)\.def = (\d+)', head): F[m.group(1)]["df"] = int(m.group(2))
    for m in re.finditer(r'\t(\w+)\.eva = (-?\d+)', head): F[m.group(1)]["eva"] = int(m.group(2))
    for m in re.finditer(r'\t(\w+)\.weapon_type = "(\w+)"', head): F[m.group(1)]["wt"] = m.group(2)
    cls = dict(re.findall(r'"(\w+)": (\w+)', re.search(r'var r := \{(.*?)\}\n', src, re.S).group(1)))
    unk = {s for f in F.values() for s in f["skills"]} - KNOWN
    assert not unk, f"unknown skills: {unk}"
    return {k: F[v] for k, v in cls.items()}

class U:
    def __init__(s, d): s.__dict__.update(d); s.orig = d["skills"]; s.max = d["hp"]; s.hits = 0; s.disarmed = s.hexed = False; s.spited = s.focused = s.hyped = s.dulled = s.frozen = s.surged = s.last = s.numbed = False; s.spin = 0

class Fight:
    def __init__(s, p, e, R, procs): s.p, s.e = U(p), U(e); s.cancelled = set(); s.landed = False; s.R = R; s.procs = procs; s.drawn = False; s.emu = False
    # same rolls as R.randint(0, 99), without its slow argument checks
    def ri(s):
        g = s.R.getrandbits; r = g(7)
        while r >= 100: r = g(7)
        return r
    def proc(s, who, k):
        if s.procs is not None: s.procs[(who.name, k)] += 1
    # a %-chance skill roll; Favor (half HP or less) / Bravado (full HP) double it
    def ch(s, f, k):
        if s.emu: return s.ch_emu(f, k)
        if k not in f.skills: return False
        p = f.skills[k]; g = s.R.getrandbits; r = g(7)  # ri(), inlined
        while r >= 100: r = g(7)
        if r < p: return True
        # Favor (half HP or less) / Bravado (full HP) / Finisher (foe at half HP or less) / Awe (foe
        # at full HP) each double the chance, and Surge triples it: all multiplied, up to 100
        o = s.foe(f)
        bs = [b for b, on in (("favor", "favor" in f.skills and f.hp * 2 <= f.max), ("bravado", "bravado" in f.skills and f.hp >= f.max),
                              ("finisher", "finisher" in f.skills and o.hp * 2 <= o.max), ("awe", "awe" in f.skills and o.hp >= o.max)) if on]
        if r < min(100, p * (3 if f.surged else 1) * 2 ** len(bs)):
            for b in bs: s.proc(f, b)
            return True
        return False
    # Emulate (s.emu: one of the two has it): U.own is what a fighter really has left, and U.skills adds the
    # foe's own for an Emulate owner. link() works that out again, after anything grays out or comes back
    def link(s):
        for f in (s.p, s.e):
            f.skills = {**s.foe(f).own, **f.own} if "emulate" in f.own else f.own
            f.order = [k for k in ORDER if k in f.skills]; f.shields = [k for k in ("aegis", "absorb", "reflect") if k in f.skills]
    # Revive / Hurrah used up: f's own copy first, else the foe's
    def spend(s, f, k):
        o = f if k in f.own else s.foe(f)
        o.own = {k2: v for k2, v in o.own.items() if k2 != k}; s.link()
    # ch() for these fights: f's own copy rolls, then the foe's if f has Emulate, each with f's boosts
    def ch_emu(s, f, k):
        o = s.foe(f)
        for own in (f.own, o.own if "emulate" in f.own else {}):
            if k not in own: continue
            p = own[k]; r = s.ri()
            if r < p: return True
            bs = [b for b, on in (("favor", f.hp * 2 <= f.max), ("bravado", f.hp >= f.max), ("finisher", o.hp * 2 <= o.max),
                                  ("awe", o.hp >= o.max)) if on and b in f.skills]
            if r < min(100, p * (3 if f.surged else 1) * 2 ** len(bs)):
                for b in bs: s.proc(f, b)
                return True
        return False
    # Revive: back at a quarter of max HP, once (skills are shared between fights, so replace, never edit)
    def revive(s, f):
        s.proc(f, "revive"); f.hp = max(1, f.max // 4)
        if s.emu: s.spend(f, "revive")
        else: f.skills = {k: v for k, v in f.skills.items() if k != "revive"}
        return True
    # Hurrah: f, at 0 HP, attacks k once more, once a fight. True if the fight is over: f was
    # not saved by Sol or Leech, or k fell (both down: a draw)
    def hurrah(s, f, k):
        if k.hp > 0 and not f.frozen and f not in s.cancelled:
            s.proc(f, "hurrah")
            if s.emu: s.spend(f, "hurrah")
            else: f.skills = {k2: v for k2, v in f.skills.items() if k2 != "hurrah"}
            f.last = True
            landed = s.landed; s.turn(f, k); s.landed = landed
            if f.hp <= 0 and k.hp <= 0: s.drawn = True
        return f.hp <= 0 or k.hp <= 0
    def foe(s, f): return s.e if f is s.p else s.p
    def shown_hit(s, a, d):  # the HIT shown for a against d (Hex / Focus applied)
        ch = max(0, min(100, a.hit - (0 if d.frozen else d.eva)))
        return ch // 2 if a.hexed else min(100, ch * 2) if a.focused else ch
    # Dull's condition: some CRT, or a sure critical or Luck's to take away (not Headshot)
    def can_crit(s, u): return (100 if u.hyped else 0 if u.dulled else u.crt) > 0 or "wrath" in u.skills or "all-out" in u.skills \
        or "bloodthirst" in u.skills or "shock" in u.skills or "luck" in u.skills
    def shown_dmg(s, a, d):  # the DMG shown for a against d (Disarm / Spite applied)
        v = s.hd(a, d)
        return max(1, v // 2) if a.disarmed and v > 0 else v * 2 if a.spited else v
    def hd(s, a, d): return a.dmg if a.wt in ("tome","magic","magitek") else max(1, a.dmg - d.df)
    # Abscond / Detonate: a at half HP or less and below d's shown DMG, d above a's (never at 0 HP)
    def cornered(s, a, d): return 0 < a.hp and a.hp * 2 <= a.max and a.hp < s.shown_dmg(d, a) and d.hp > s.shown_dmg(a, d)
    # Omen / Blight: 1/8 of t's max HP (at least 1, never the last HP); Poise blocks it
    def omen(s, t):
        if "poise" in t.skills: s.proc(t, "poise")
        else: t.hp = max(1, t.hp - max(1, t.max // 8))
    # Mirror: t's sends the Omen / Blight loss to its caster o
    def omen_back(s, o, t):
        s.proc(t, "mirror")
        if "poise" in o.skills: s.proc(o, "poise")
        else: o.hp = max(1, o.hp - max(1, t.max // 8))
    # Mirror: n damage bounces off o's onto u (Poise stops it; Revive, Hurrah answer). True if the fight is over
    def back(s, u, o, n):
        s.proc(o, "mirror")
        if "poise" in u.skills: s.proc(u, "poise"); return False
        u.hp -= min(n, u.hp)
        if "hurrah" in u.skills and u.hp <= 0 and "revive" not in u.skills and s.hurrah(u, o): return True
        return u.hp <= 0 and not ("revive" in u.skills and s.revive(u))
    # Mirror: Equality by u against o's. u takes what o would have lost, then rises to o's HP if they live
    def equal_back(s, u, o):
        if s.back(u, o, o.hp - min((u.hp + o.hp) // 2, u.max, o.max)): return True
        u.hp = max(u.hp, min(o.hp, u.max)); return False
    # Mirror: a's Cancel, Disarm and the rest, after a turn against d's, land on a. True if the fight is over
    def bounce(s, a, d):
        if not s.landed: return False
        if "cancel" in a.skills and a not in s.cancelled and s.ch(a, "cancel"):
            s.proc(a, "cancel"); s.proc(d, "mirror")
            if "poise" in a.skills: s.proc(a, "poise")
            else: s.cancelled.add(a)
        if "disarm" in a.skills and not a.disarmed and s.shown_dmg(a, d) > 1 and s.ch(a, "disarm"):
            s.proc(a, "disarm"); s.proc(d, "mirror")
            if "poise" in a.skills: s.proc(a, "poise")
            else: a.disarmed = not a.spited; a.spited = False
        if "hex" in a.skills and not a.hexed and s.shown_hit(a, d) > 0 and s.ch(a, "hex"):
            s.proc(a, "hex"); s.proc(d, "mirror")
            if "poise" in a.skills: s.proc(a, "poise")
            else: a.hexed = not a.focused; a.focused = False
        if "dull" in a.skills and not a.dulled and s.can_crit(a) and s.ch(a, "dull"):
            s.proc(a, "dull"); s.proc(d, "mirror")
            if "poise" in a.skills: s.proc(a, "poise")
            else: a.dulled = not a.hyped; a.hyped = False; a.numbed = True
        if "freeze" in a.skills and not a.frozen and s.ch(a, "freeze"):
            s.proc(a, "freeze"); s.proc(d, "mirror")
            if "poise" in a.skills: s.proc(a, "poise")
            else:  # the turn ends at once; both frozen is a draw
                a.frozen = True; s.drawn = d.frozen
                return d.frozen
        if "sap" in a.skills and d.hp >= 4 and s.ch(a, "sap"):
            s.proc(a, "sap")
            if s.back(a, d, d.hp // 4): return True
        if "seal" in a.skills and s.ch(a, "seal"):
            s.proc(a, "seal"); s.proc(d, "mirror")
            if "poise" in a.skills: s.proc(a, "poise")
            else:
                a.skills = {}; a.order = []; a.shields = []; a.surged = False
                if s.emu: a.own = {}; s.link()
        return False
    # _attack_roll: Headshot (a sure crit past hit, dodges and Veteran) only on a turn's
    # opening blow or Again's, not on Astra/Triforce follow-ups
    def roll(s, a, hs=True):
        d = s.e if a is s.p else s.p
        if hs and "headshot" in a.skills and s.ch(a, "headshot"): s.proc(a, "headshot"); return "headshot"
        if d.frozen: r, ch = 0, 100  # a frozen foe: the blow connects with no hit roll at all
        else:
            r = s.ri(); ch = max(0, min(100, a.hit - d.eva))
            if a.hexed: ch //= 2  # Hex: the final chance at half
            elif a.focused: ch = min(100, ch * 2)  # Focus: double, at most 100
        if r >= ch:
            # +30 HIT from each of Lock-In, Perfection, Pursuit and Assay that applies
            aims = [k for k, on in (("lock-in", a.hp * 2 <= a.max), ("perfection", a.hp >= a.max),
                                    ("pursuit", d.hp * 2 <= d.max), ("assay", d.hp >= d.max)) if on and k in a.skills]
            if r < ch + 30 * len(aims):
                for k in aims: s.proc(a, k)
            elif s.ch(a, "deadeye"): s.proc(a, "deadeye")
            elif s.ch(a, "luck"): s.proc(a, "luck")
            else: return "miss"
        vet = "veteran" in d.skills
        rc = s.ri(); crt = 100 if a.hyped else 0 if a.dulled else a.crt  # Hype: CRT 100, Dull: 0
        if rc < crt // (2 if vet else 1):
            if s.ch(d, "luck"): s.proc(d, "luck"); return "hit"  # Luck: the crit is a plain hit
            return "crit"
        if vet and rc < crt: s.proc(d, "veteran")
        elif not a.dulled and s.ch(a, "luck"):  # Luck: a plain hit is a crit (Veteran may halve it; never after a Dull)
            s.proc(a, "luck")
            if vet and s.ri() < 50: s.proc(d, "veteran"); return "hit"
            return "crit"
        return "hit"
    # Resolve / Grace / Alert / Predator: double a's chance to miss d (shown hit plus 30 per +30 HIT skill, at most 100), at most 50
    def dodge(s, a, d):
        ch = max(0, min(100, a.hit - d.eva))
        if a.hexed: ch //= 2
        elif a.focused: ch = min(100, ch * 2)
        ch += 30 * (("lock-in" in a.skills and a.hp * 2 <= a.max) + ("perfection" in a.skills and a.hp >= a.max)
                    + ("pursuit" in a.skills and d.hp * 2 <= d.max) + ("assay" in a.skills and d.hp >= d.max))
        return min(50, 2 * (100 - min(100, ch)))
    # returns True if someone died
    def exchange(s, a, d, out, mods):
        hs = out == "headshot"
        if hs: out = "crit"
        full = d.hp >= d.max; ev = ""; was_fz = d.frozen
        if out != "miss" and not hs and not d.frozen:  # frozen: no dodging
            if "resolve" in d.skills and d.hp * 2 <= d.max and s.ri() < s.dodge(a, d): ev = "resolve"
            elif "grace" in d.skills and full and s.ri() < s.dodge(a, d): ev = "grace"
            elif "alert" in d.skills and a.hp >= a.max and s.ri() < s.dodge(a, d): ev = "alert"
            elif "predator" in d.skills and a.hp * 2 <= a.max and s.ri() < s.dodge(a, d): ev = "predator"
            elif "sidestep" in d.skills and s.ch(d, "sidestep"): ev = "sidestep"
            elif s.ch(d, "luck"): ev = "luck"
        if ev:
            if s.ch(a, "deadeye"): s.proc(a, "deadeye")
            else: out = "miss"; mods = mods - {"silencer"}; s.proc(d, ev)
        if out == "miss": return d.hp <= 0  # nothing below happens on a miss
        s.landed = True
        base = a.dmg if "luna" in mods or "detonate" in mods else s.hd(a, d)
        if mods:
            if "eclipse" in mods: base = a.dmg + d.df
            if "ignis" in mods: base = IGNIS(a, d, base)
            if "nox" in mods: base += 100 if a.hyped else 0 if a.dulled else a.crt
            if "topple" in mods: base += abs(d.max - a.max)
            if "reversal" in mods: base += d.dmg
            if "karma" in mods: base += a.max - a.hp
            if "grudge" in mods: base += (a.max - a.hp) // 2
            if "terra" in mods: base += a.hp // 2
        amt = base * 2 if out == "crit" else base
        if "meteor" in mods: amt = amt * 3 // 2
        if "detonate" in mods: amt *= 2
        if "roulette" in mods and a.spin == 2: amt *= 2
        if "desperado" in a.skills and a.hp * 2 <= a.max: amt = amt * 3 // 2; s.proc(a, "desperado")
        if "impact" in a.skills and a.hp >= a.max: amt = amt * 3 // 2; s.proc(a, "impact")
        # Crush (foe at half HP or less) / Rattle (foe at full HP) / Pendulum (every second blow landed): 1.5x too
        if "crush" in a.skills and d.hp * 2 <= d.max: amt = amt * 3 // 2; s.proc(a, "crush")
        if "rattle" in a.skills and full: amt = amt * 3 // 2; s.proc(a, "rattle")
        if "pendulum" in a.skills and a.hits % 2 == 1: amt = amt * 3 // 2; s.proc(a, "pendulum")
        if amt > 0 and a.hits and "momentum" in a.skills: amt += MOMENTUM * a.hits; s.proc(a, "momentum")
        # Disarm: the whole blow at half (at least 1), before Aegis/Parry and the like
        if amt > 0 and a.disarmed: amt = max(1, amt // 2)
        elif a.spited: amt *= 2  # Spite: double
        if "roulette" in mods and a.spin in (1, 7) and amt > 0: amt = 77 if a.spin == 7 else 1
        a.hits += 1
        # Aegis / Absorb (heals what it would have done) / Reflect (throws it back): block outright
        shield = ""
        if amt > 0:
            for k in d.shields:
                if s.ch(d, k): shield = k; s.proc(d, k); break
        blocked, amt = (amt, 0) if shield else (0, amt)
        if "silencer" in mods and amt > 0: amt = d.hp
        if amt > 0 and "silencer" not in mods and "luna" not in mods and "eclipse" not in mods and "detonate" not in mods and "ward" in d.skills and a.wt in ["tome", "magic", "magitek"]: amt = max(1, amt // 2); s.proc(d, "ward")
        # Phase: a third off physical blows, but not criticals or blows from another Phase user
        if amt > 0 and "silencer" not in mods and "luna" not in mods and "eclipse" not in mods and "detonate" not in mods and "phase" in d.skills and out != "crit" and not ("phase" in a.skills) and a.wt not in ["tome", "magic", "magitek"]: amt = max(1, amt * 2 // 3); s.proc(d, "phase")
        if amt > 0 and "silencer" not in mods and "luna" not in mods and "eclipse" not in mods and "detonate" not in mods and "grit" in d.skills and d.hp * 2 <= d.max: amt = max(1, amt // 2); s.proc(d, "grit")
        if amt > 0 and "silencer" not in mods and "luna" not in mods and "eclipse" not in mods and "detonate" not in mods and "dread" in d.skills and full: amt = max(1, amt // 2); s.proc(d, "dread")
        if amt > 0 and "silencer" not in mods and "luna" not in mods and "eclipse" not in mods and "detonate" not in mods and "zen" in d.skills and a.hp >= a.max: amt = max(1, amt // 2); s.proc(d, "zen")
        if amt > 0 and "silencer" not in mods and "luna" not in mods and "eclipse" not in mods and "detonate" not in mods and "dominate" in d.skills and a.hp * 2 <= a.max: amt = max(1, amt // 2); s.proc(d, "dominate")
        rip = 0
        if amt > 0 and "parry" in d.skills and "silencer" not in mods and s.ch(d, "parry"): amt = max(1, amt // 2); s.proc(d, "parry")
        # Riposte: a Parry that sends the half it caught back
        elif amt > 1 and "riposte" in d.skills and "silencer" not in mods and s.ch(d, "riposte"):
            rip = amt - amt // 2; amt //= 2; s.proc(d, "riposte")
        # Roulette 1 / 7: exactly that much, whatever Ward, Parry and the like did above
        if "roulette" in mods and a.spin in (1, 7) and amt > 0: rip = 0; amt = 77 if a.spin == 7 else 1
        if "bane" in mods and amt > 0 and d.hp > 1: amt = max(amt, d.hp - 1)
        if "sever" in mods and amt > 0 and d.hp > 1: amt = max(amt, d.max // 2)
        shown = amt
        if amt >= d.hp and d.hp > 1 and "silencer" not in mods and "endure" in d.skills and full: amt = d.hp - 1; s.proc(d, "endure")
        if amt >= d.hp and d.hp > 1 and "miracle" in d.skills and "silencer" not in mods and s.ch(d, "miracle"): amt = d.hp - 1; s.proc(d, "miracle")
        dealt = min(amt, d.hp); blow = max(dealt, shown); d.hp = max(0, d.hp - amt)
        if "revive" in d.skills and d.hp <= 0 and "silencer" not in mods: s.revive(d)
        if "detonate" in mods: return True  # nothing answers it: turn() fells the attacker
        if shield == "absorb": d.hp = min(d.max, d.hp + blocked)
        elif shield == "reflect" and "mirror" in a.skills and "mirror" not in d.skills:
            if s.back(d, a, blocked): return True
        # Poise: no damage from Reflect, Echo or Counter
        elif shield == "reflect" and "poise" in a.skills: s.proc(a, "poise")
        elif shield == "reflect":
            a.hp -= min(blocked, a.hp)
            if "hurrah" in a.skills and a.hp <= 0 and "revive" not in a.skills and s.hurrah(a, d): return True
            if a.hp <= 0 and not ("revive" in a.skills and s.revive(a)): return True
        if rip and d.hp > 0:
            if "mirror" in a.skills and "mirror" not in d.skills:
                if s.back(d, a, rip): return True
            elif "poise" in a.skills: s.proc(a, "poise")
            else:
                a.hp -= min(rip, a.hp)
                if "hurrah" in a.skills and a.hp <= 0 and "revive" not in a.skills and s.hurrah(a, d): return True
                if a.hp <= 0 and not ("revive" in a.skills and s.revive(a)): return True
        if "sol" in mods and dealt > 0 and a.hp < a.max: a.hp = min(a.max, a.hp + blow)
        # Roulette 8: heals to full. 0: half the blow hits the attacker too
        if "roulette" in mods and a.spin == 8: a.hp = a.max
        if "roulette" in mods and a.spin == 0 and dealt > 0 and d.hp > 0:
            if "poise" in a.skills: s.proc(a, "poise")
            else:
                a.hp -= min(max(1, blow // 2), a.hp)
                if "hurrah" in a.skills and a.hp <= 0 and "revive" not in a.skills and s.hurrah(a, d): return True
                if a.hp <= 0 and not ("revive" in a.skills and s.revive(a)): return True
        if "leech" in a.skills and dealt > 0 and a.hp < a.max: a.hp = min(a.max, a.hp + max(1, blow // 4)); s.proc(a, "leech")
        # Rally: heal 1/4 of a hit you survive
        if "rally" in d.skills and dealt > 0 and d.hp > 0: d.hp = min(d.max, d.hp + max(1, blow // 4)); s.proc(d, "rally")
        # Thorn: a survivor throws a quarter back
        if "thorn" in d.skills and dealt > 0 and d.hp > 0:
            s.proc(d, "thorn")
            if "mirror" in a.skills and "mirror" not in d.skills:
                if s.back(d, a, max(1, blow // 4)): return True
            elif "poise" in a.skills: s.proc(a, "poise")
            else:
                a.hp -= min(max(1, blow // 4), a.hp)
                if "hurrah" in a.skills and a.hp <= 0 and "revive" not in a.skills and s.hurrah(a, d): return True
                if a.hp <= 0 and not ("revive" in a.skills and s.revive(a)): return True
        # Encore: the whole blow again, in place of the Echo
        encored = False
        if "encore" in a.skills and dealt > 0 and d.hp > 0 and s.ch(a, "encore"):
            encored = True; s.proc(a, "encore")
            if "mirror" in d.skills and "mirror" not in a.skills:
                if s.back(a, d, blow): return True
            elif "poise" in d.skills: s.proc(d, "poise")
            else: d.hp -= min(blow, d.hp)
            if "revive" in d.skills and d.hp <= 0: s.revive(d)
        if "echo" in a.skills and dealt > 0 and d.hp > 0 and not encored:
            s.proc(a, "echo")
            if "mirror" in d.skills and "mirror" not in a.skills:
                if s.back(a, d, max(1, blow // 4)): return True
            elif "poise" in d.skills: s.proc(d, "poise")
            else: d.hp -= min(max(1, blow // 4), d.hp)
            if "revive" in d.skills and d.hp <= 0: s.revive(d)
        if dealt > 0 and d.hp > 0 and "counter" in d.skills and s.ch(d, "counter"):
            s.proc(d, "counter")
            if "mirror" in a.skills and "mirror" not in d.skills:
                if s.back(d, a, blow): return True
            elif "poise" in a.skills: s.proc(a, "poise")
            else: a.hp -= min(blow, a.hp)
            if "hurrah" in a.skills and a.hp <= 0 and "revive" not in a.skills and s.hurrah(a, d): return True
            if a.hp <= 0 and not ("revive" in a.skills and s.revive(a)): return True
        if dealt > 0 and d.hp > 0 and d.hp < d.max and "regen" in d.skills and s.ch(d, "regen"): d.hp = d.max; s.proc(d, "regen")
        if dealt > 0 and d.hp > 0:
            # Equality: both to the average, capped at the lower max (Poise: only the survivor moves, up to the attacker)
            if d.hp < a.hp and "equality" in d.skills and s.ch(d, "equality"):
                s.proc(d, "equality")
                if "mirror" in a.skills and "mirror" not in d.skills:
                    if s.equal_back(d, a): return True
                elif "poise" in a.skills: s.proc(a, "poise"); d.hp = min(a.hp, d.max)
                else: d.hp = a.hp = min((d.hp + a.hp) // 2, d.max, a.max)
            # Spite / Focus cancel Disarm / Hex (then neither); Hype: CRT 100
            if not d.spited and "spite" in d.skills and s.ch(d, "spite"): s.proc(d, "spite"); d.spited = not d.disarmed; d.disarmed = False
            if not d.focused and s.shown_hit(d, a) < 100 and "focus" in d.skills and s.ch(d, "focus"): s.proc(d, "focus"); d.focused = not d.hexed; d.hexed = False
            if not d.hyped and (100 if d.hyped else 0 if d.dulled else d.crt) < 100 and "hype" in d.skills and s.ch(d, "hype"):
                s.proc(d, "hype"); d.hyped = not d.dulled
                # Hype and Dull cancel out (numbed: a Dull or Chaos has dulled them at some point, so rules_key drops this otherwise)
                if d.numbed: d.dulled = False
            # Surge: chances x3, if there are any others. Deathmatch: Spite for both
            if "surge" in d.skills and not d.surged and any(v for k, v in d.skills.items() if k != "surge") and s.ch(d, "surge"):
                s.proc(d, "surge"); d.surged = True
                # and every grayed-out skill (Sealed, a spent Revive or Hurrah) comes back
                if s.emu: d.own = d.orig; s.link()
                elif len(d.skills) < len(d.orig):
                    d.skills = d.orig; d.order = [k for k in ORDER if k in d.orig]; d.shields = [k for k in ("aegis", "absorb", "reflect") if k in d.orig]
            if "deathmatch" in d.skills and not (d.spited and a.spited) and s.ch(d, "deathmatch"):
                s.proc(d, "deathmatch")
                for u in (d, a): u.spited = u.spited or not u.disarmed; u.disarmed = False
            # Chaos, last: for each fighter (not one with Poise), each pair rolls buff / debuff / nothing,
            # 2/5, 1/5, 2/5 for the owner (d) and 1/5, 2/5, 2/5 for the foe
            if "chaos" in d.skills and s.ch(d, "chaos"):
                s.proc(d, "chaos"); flip = False
                for u in (d, a):
                    # Mirror: a's results, still at the foe's odds, land on the Chaos owner
                    if u is a and "mirror" in a.skills and "mirror" not in d.skills: s.proc(a, "mirror"); u = d; flip = True
                    if "poise" in u.skills: s.proc(u, "poise"); continue
                    o = s.foe(u); up = 40 if u is d and not flip else 20
                    r = s.ri()
                    if r < up and not u.spited: u.spited = not u.disarmed; u.disarmed = False
                    elif up <= r < 60 and not u.disarmed and s.shown_dmg(u, o) > 1: u.disarmed = not u.spited; u.spited = False
                    r = s.ri()
                    if r < up and not u.focused and s.shown_hit(u, o) < 100: u.focused = not u.hexed; u.hexed = False
                    elif up <= r < 60 and not u.hexed and s.shown_hit(u, o) > 0: u.hexed = not u.focused; u.focused = False
                    r = s.ri(); crt = 100 if u.hyped else 0 if u.dulled else u.crt
                    if r < up and not u.hyped and crt < 100: u.hyped = not u.dulled; u.dulled = False
                    elif up <= r < 60 and not u.dulled and s.can_crit(u): u.dulled = not u.hyped; u.hyped = False; u.numbed = True
                    # Surge / Seal / nothing 4:2:3, then Freeze / nothing 1:9, the same for either fighter
                    r = s.R.randrange(9)
                    if r < 4:
                        if not u.surged and any(v for k, v in u.skills.items() if k != "surge"):
                            u.surged = True
                            if s.emu: u.own = u.orig; s.link()
                            elif len(u.skills) < len(u.orig):  # a Surge gives back every grayed-out skill
                                u.skills = u.orig; u.order = [k for k in ORDER if k in u.orig]; u.shields = [k for k in ("aegis", "absorb", "reflect") if k in u.orig]
                    elif r < 6 and u.skills:  # Seal, which ends a Surge
                        u.skills = {}; u.order = []; u.shields = []; u.surged = False
                        if s.emu: u.own = {}; s.link()
                    # HP: Sap / full heal / Equality / Bane / nothing, 4:4:4:1:8 for the owner, 10:2:1:2:8 for the foe;
                    # one that could not apply does nothing, and none touches a fighter at 0 HP (a Hurrah)
                    w = (4, 4, 4, 1, 8) if u is d and not flip else (10, 2, 1, 2, 8)
                    r = s.R.randrange(sum(w)); hr = 0
                    while r >= w[hr]: r -= w[hr]; hr += 1
                    if u.hp > 0 and o.hp > 0:
                        if hr == 0 and u.hp >= 4: u.hp -= u.hp // 4
                        elif hr == 1: u.hp = u.max
                        elif hr == 2 and u.hp < o.hp and u is d and "mirror" in a.skills and "mirror" not in d.skills:
                            if s.equal_back(u, o): return True
                        elif hr == 2 and u.hp < o.hp:  # Equality, as _equality does it
                            to = min((u.hp + o.hp) // 2, u.max, o.max)
                            if "poise" in o.skills: u.hp = max(u.hp, min(o.hp, u.max))
                            else: o.hp = min(o.hp, to); u.hp = max(u.hp, to)
                        elif hr == 3 and u.hp > 1: u.hp = 1
                    if s.R.randrange(10) == 0 and not u.frozen: u.frozen = True
        # Freeze: every blow that lands may thaw a defender frozen as it began (not one their Chaos just froze)
        if d.frozen and was_fz and d.hp > 0 and s.ri() < 50: d.frozen = False
        if "hurrah" in d.skills and d.hp <= 0 and "silencer" not in mods: return s.hurrah(d, a)
        # both frozen (only Chaos can do it): nobody can act again, a draw
        if a.frozen and d.frozen and a.hp > 0 and d.hp > 0: s.drawn = True; return True
        return d.hp <= 0
    def turn(s, a, d):
        if a.frozen: return False  # Freeze: the turn is lost (a pending Cancel waits)
        if a in s.cancelled: s.cancelled.discard(a); return False
        # Abscond: no attack, the cornered attacker flees; a draw
        if "abscond" in a.skills and s.cornered(a, d) and s.ch(a, "abscond"): s.proc(a, "abscond"); s.drawn = True; return True
        s.landed = False
        out = s.roll(a)
        sure = out == "hit"
        # (never for a Dulled attacker)
        if out == "hit" and not a.dulled and "wrath" in a.skills and a.hp * 2 <= a.max: out = "crit"; s.proc(a, "wrath")
        # All-Out (own full HP) / Bloodthirst (foe at half HP or less) / Shock: the same, like Wrath
        elif out == "hit" and not a.dulled and "all-out" in a.skills and a.hp >= a.max: out = "crit"; s.proc(a, "all-out")
        elif out == "hit" and not a.dulled and "bloodthirst" in a.skills and d.hp * 2 <= d.max: out = "crit"; s.proc(a, "bloodthirst")
        elif out == "hit" and not a.dulled and "shock" in a.skills and d.hp >= d.max: out = "crit"; s.proc(a, "shock")  # foe at full HP
        else: sure = False
        # Veteran halves those sure crits too
        if sure and "veteran" in d.skills and s.ri() < 50: out = "hit"; s.proc(d, "veteran")
        if sure and out == "crit" and s.ch(d, "luck"): out = "hit"; s.proc(d, "luck")
        skill = ""
        if out != "miss" and a.order:
            plain = s.hd(a, d) * (2 if out in ("crit", "headshot") else 1)
            if a.disarmed: plain = max(1, plain // 2)
            elif a.spited: plain *= 2
            for k in a.order:
                if k == "bane" and plain >= d.hp - 1: continue
                if k == "roulette" and plain >= d.hp - 1: continue
                if k == "sever" and plain >= d.max // 2: continue
                if k == "topple" and d.max == a.max: continue
                if k == "nox" and (0 if a.dulled else a.crt) <= 0 and not a.hyped: continue
                if k in ("grudge", "karma", "sol") and a.hp >= a.max: continue
                red = ("ward" in d.skills and a.wt in ["tome","magic","magitek"]) or ("phase" in d.skills and out not in ("crit", "headshot") and not ("phase" in a.skills) and a.wt not in ["tome","magic","magitek"]) or ("grit" in d.skills and d.hp * 2 <= d.max) or ("dread" in d.skills and d.hp >= d.max) or ("zen" in d.skills and a.hp >= a.max) or ("dominate" in d.skills and a.hp * 2 <= a.max)
                if k == "luna" and (d.df <= 0 or a.wt in ["tome","magic","magitek"]) and not red: continue
                if k == "eclipse" and d.df <= 0 and not red: continue
                if k == "ignis" and a.df <= 0: continue
                if k == "detonate" and not s.cornered(a, d): continue
                if a.last and k == "terra" and a.hp <= 0: continue
                if s.ch(a, k): skill = k; break
        if skill: s.proc(a, skill)
        if skill == "roulette":
            a.spin = s.ri() % 10
            if a.spin == 3: skill = "triforce"
            elif a.spin == 4: skill = "sol"
            elif a.spin == 5: skill = "astra"
            elif a.spin == 6: skill = "luna"
            elif a.spin == 9: skill = "bane"
        # Petrify: no blow at all; the foe turns to stone and the fight is won
        # (marked by zeroing their HP, which is what run() reads)
        if skill == "petrify" and "mirror" in d.skills and "mirror" not in a.skills: s.proc(d, "mirror"); a.hp = 0; return True  # Mirror: a is the statue
        if skill == "petrify": d.hp = 0; return True
        # Detonate: never a crit; the blow (dodged or not), then the attacker is gone; both out is a draw
        if skill == "detonate":
            s.exchange(a, d, "hit" if out in ("crit", "headshot") else out, {"detonate"})
            a.hp = 0; s.drawn = d.hp <= 0
            return True
        if skill in ("astra", "triforce"):
            for i in range(5 if skill == "astra" else 3):
                o = out if i == 0 else s.roll(a, False)
                if o == "crit": o = "hit"  # an opening Headshot stays a sure crit
                if s.exchange(a, d, o, set()): return True
                if a.frozen: break  # frozen mid-turn by the foe's Chaos: no more strikes
        elif skill == "aether":
            # _aether: a Sol strike that heals, then a freshly rolled Luna strike
            if s.exchange(a, d, out, {"sol"}): return True
            if not a.frozen and s.exchange(a, d, s.roll(a, False), {"luna"}): return True
        elif s.exchange(a, d, out, {skill} if skill else set()): return True
        if a.frozen: return False  # frozen mid-turn by the foe's Chaos: no Again, Cancel or the rest
        if "again" in a.skills and s.ch(a, "again"):
            s.proc(a, "again")
            if s.exchange(a, d, s.roll(a), set()): return True
        if a.last and a.hp <= 0: return False  # a Hurrah that did not save them
        if a.frozen: return False  # frozen during Again
        if "mirror" in d.skills and "mirror" not in a.skills: return s.bounce(a, d)  # Mirror: all of these land on a instead
        if s.landed and "cancel" in a.skills and d not in s.cancelled and s.ch(a, "cancel"):
            s.proc(a, "cancel")
            if "poise" in d.skills: s.proc(d, "poise")  # Poise: Cancel, Disarm and Hex do not stick
            else: s.cancelled.add(d)
        # Disarm / Hex: after Cancel, on a turn that landed; each sticks once
        if s.landed and "disarm" in a.skills and not d.disarmed and s.shown_dmg(d, a) > 1 and s.ch(a, "disarm"):
            s.proc(a, "disarm")
            if "poise" in d.skills: s.proc(d, "poise")
            else: d.disarmed = not d.spited; d.spited = False  # Disarm and Spite cancel out
        if s.landed and "hex" in a.skills and not d.hexed and s.shown_hit(d, a) > 0 and s.ch(a, "hex"):
            s.proc(a, "hex")
            if "poise" in d.skills: s.proc(d, "poise")
            else: d.hexed = not d.focused; d.focused = False  # Hex and Focus cancel out
        # Dull: no criticals at all but Headshot (cancels Hype); not on a foe who could not crit anyway
        if s.landed and "dull" in a.skills and not d.dulled and s.can_crit(d) and s.ch(a, "dull"):
            s.proc(a, "dull")
            if "poise" in d.skills: s.proc(d, "poise")
            else: d.dulled = not d.hyped; d.hyped = False; d.numbed = True
        if s.landed and "freeze" in a.skills and not d.frozen and s.ch(a, "freeze"):
            s.proc(a, "freeze")
            if "poise" in d.skills: s.proc(d, "poise")
            else: d.frozen = True
        # Sap: a quarter of what the foe has left (not below 4 HP)
        if s.landed and "sap" in a.skills and d.hp >= 4 and s.ch(a, "sap"):
            s.proc(a, "sap")
            if "poise" in d.skills: s.proc(d, "poise")
            else: d.hp -= d.hp // 4
        # Seal: the foe's remaining skills are gone
        if "seal" in a.skills and s.landed and d.skills and s.ch(a, "seal"):
            s.proc(a, "seal")
            if "poise" in d.skills: s.proc(d, "poise")
            else:
                d.skills = {}; d.order = []; d.shields = []; d.surged = False  # a Seal ends a Surge too
                if s.emu: d.own = {}; s.link()
        return False
    def run(s):
        p, e = s.p, s.e
        # Emulate: its owner has the foe's skills too
        if "emulate" in p.skills or "emulate" in e.skills: s.emu = True; p.own = p.skills; e.own = e.skills; s.link()
        # Mimic: its owner takes the foe's DMG, HIT, CRT, DEF, EVA and weapon (not HP or skills), unless both have it
        if "mimic" in p.skills and "mimic" not in e.skills: p.dmg, p.hit, p.crt, p.df, p.eva, p.wt = e.dmg, e.hit, e.crt, e.df, e.eva, e.wt; s.proc(p, "mimic")
        elif "mimic" in e.skills and "mimic" not in p.skills: e.dmg, e.hit, e.crt, e.df, e.eva, e.wt = p.dmg, p.hit, p.crt, p.df, p.eva, p.wt; s.proc(e, "mimic")
        # Omen (1/8 off the foe) / Blight (1/8 off both): every copy, the player's first
        if "omen" in p.skills: s.proc(p, "omen"); s.omen_back(p, e) if "mirror" in e.skills and "mirror" not in p.skills else s.omen(e)
        if "blight" in p.skills: s.proc(p, "blight"); s.omen(p); s.omen_back(p, e) if "mirror" in e.skills and "mirror" not in p.skills else s.omen(e)
        if "omen" in e.skills: s.proc(e, "omen"); s.omen_back(e, p) if "mirror" in p.skills and "mirror" not in e.skills else s.omen(p)
        if "blight" in e.skills: s.proc(e, "blight"); s.omen(e); s.omen_back(e, p) if "mirror" in p.skills and "mirror" not in e.skills else s.omen(p)
        # Vantage: its owner opens, unless both have it
        if "vantage" in e.skills and "vantage" not in p.skills: p, e = e, p; s.proc(p, "vantage")
        elif "vantage" in p.skills and "vantage" not in e.skills: s.proc(p, "vantage")
        for i in range(100):
            a, d = (p, e) if i % 2 == 0 else (e, p)
            if s.turn(a, d):
                if s.drawn: return 2, i + 1  # both down: a draw, like running out of turns
                return (0 if s.e.hp <= 0 else 1), i + 1
        return 2, 100

# a fighter ready to fight: renamed, with its ORDER and blocking skills listed so turns skip the ones it lacks
def tag(f, t):
    f = copy.deepcopy(f); f["name"] = t
    f["order"] = [k for k in ORDER if k in f["skills"]]
    f["shields"] = [k for k in ("aegis", "absorb", "reflect") if k in f["skills"]]
    return f

# job: (x_dict, y_dict, n, seed, count_procs) -> x attacks first n times, then y first n times.
# Returns x's wins going first and second, turns, procs, and draws with x going first and second.
def job(args):
    x, y, n, seed, cp = args
    R = random.Random(seed); procs = Counter() if cp else None
    xa = tag(x, "A"); yb = tag(y, "B")
    wf = ws = df = ds = 0; turns = 0
    for _ in range(n):
        r, t = Fight(xa, yb, R, procs).run(); turns += t; wf += r == 0; df += r == 2
    for _ in range(n):
        r, t = Fight(yb, xa, R, procs).run(); turns += t; ws += r == 1; ds += r == 2
    return wf, ws, turns, (dict(procs) if cp else None), df, ds

# Finished jobs are kept in CACHE, so a run only re-fights pairings where something changed.
# A job's key covers everything its result depends on: both fighters, n, seed, and the code here
# that fighters with their skills can run (rules_key.py). So a new or changed skill only re-fights
# the pairings that have it; changing a rule everyone uses re-fights everything.
CACHE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "sim_cache.pickle")

_rules = None  # one per process, as it remembers what it has already stripped

def rules_digest(skills):
    global _rules
    if _rules is None:
        _rules = rules_key.Rules(open(os.path.abspath(__file__), encoding="utf-8").read(), KNOWN | set(ORDER))
    return _rules.digest(skills) + sys.version.encode()

def job_skills(args): return frozenset(args[0]["skills"]) | frozenset(args[1]["skills"])

# names are left out: job() renames the fighters anyway
def strip_fighter(f): return sorted((k, sorted(v.items()) if k == "skills" else v) for k, v in f.items() if k != "name")

def job_key(rules, args):
    x, y, n, seed, cp = args
    return hashlib.blake2b(repr((rules, strip_fighter(x), strip_fighter(y), n, seed, cp)).encode(), digest_size=16).digest()

# rules_digest() results, kept between runs: a skill set's digest only changes with sim.py, rules_key.py or Python.
# There are hundreds of thousands of skill sets and working them all out again took minutes.
DIGESTS = os.path.join(os.path.dirname(os.path.abspath(__file__)), "sim_digests.pickle")
_digests = None; _digests_used = set()

def digests_version():
    h = hashlib.blake2b(sys.version.encode(), digest_size=16)
    for f in (__file__, rules_key.__file__): h.update(open(os.path.abspath(f), "rb").read())
    return h.digest()

def load_digests():
    global _digests
    if _digests is None:
        try:
            with open(DIGESTS, "rb") as f: ver, d = pickle.load(f)
            _digests = d if ver == digests_version() else {}
        except Exception: _digests = {}
    return _digests

# only the sets this run used, so old ones don't pile up
def save_digests():
    if _digests is None: return
    with open(DIGESTS + ".tmp", "wb") as f:
        pickle.dump((digests_version(), {s: _digests[s] for s in _digests_used if s in _digests}), f, protocol=5)
    os.replace(DIGESTS + ".tmp", DIGESTS)

# The same keys as job_key(), built faster: each fighter and rule digest is turned into text once, not once per job
# (repr of a tuple is its items' reprs joined by ", ").
def job_keys(pool, jobs):
    fs = {}; fr = {}
    def skills(f):
        k = id(f)
        if k not in fs: fs[k] = frozenset(f["skills"])
        return fs[k]
    def text(f):
        k = id(f)
        if k not in fr: fr[k] = repr(strip_fighter(f))
        return fr[k]
    js = [skills(j[0]) | skills(j[1]) for j in jobs]
    memo = load_digests(); sets = set(js); _digests_used.update(sets)
    todo = sorted((s for s in sets if s not in memo), key=sorted)  # sorted: neighbours share the most
    memo.update(zip(todo, pool.map(rules_digest, todo, chunksize=256)))
    rr = {s: repr(memo[s]) for s in sets}
    return [hashlib.blake2b(f"({rr[s]}, {text(x)}, {text(y)}, {n!r}, {seed!r}, {cp!r})".encode(), digest_size=16).digest()
            for s, (x, y, n, seed, cp) in zip(js, jobs)]

# job() over a list, in order, taking what it can from old and adding every result to new
def run_jobs(pool, jobs, old, new, label):
    ks = job_keys(pool, jobs)
    todo = [i for i, k in enumerate(ks) if k not in old]
    print(f"{label}: {len(todo)} of {len(jobs)} pairings to fight", flush=True)
    res = [old.get(k) for k in ks]
    for i, r in zip(todo, pool.imap(job, [jobs[i] for i in todo], chunksize=16)): res[i] = r
    new.update(zip(ks, res))
    return res

def load_cache():
    try:
        with open(CACHE, "rb") as f: return pickle.load(f)
    except FileNotFoundError: return {}
    except Exception as e: print(f"ignoring unreadable cache: {e}"); return {}

# written to one side first, so stopping mid-write can't leave half a cache
def save_cache(c):
    with open(CACHE + ".tmp", "wb") as f: pickle.dump(c, f, protocol=5)
    os.replace(CACHE + ".tmp", CACHE)

if __name__ == "__main__":
    # usage: python sim.py ../../scripts/battle/roster.gd ../../scripts/battle/scenes.gd results.json
    # --fresh ignores the cache and fights everything again
    argv = [x for x in sys.argv[1:] if x != "--fresh"]
    paths, out = argv[:-1], argv[-1]
    t0 = time.perf_counter(); old = {} if "--fresh" in sys.argv else load_cache(); new = {}
    # fights per side: the grid shows single pairings, so it keeps 500 (±1.6 pts a cell);
    # skill/stat tests average over 114 opponents, so 125 is enough (±0.4 pts a value)
    N_MATRIX, N_ABL = 500, 125
    # fixed seeds (hash() of a str changes every run); every variant of a character meets
    # each opponent with the same seed, so differences between variants share their luck
    seed = lambda *k: zlib.crc32("|".join(map(str, k)).encode())
    C = load(paths); keys = sorted(C)
    res = {"chars": {k: C[k] for k in keys}}
    with Pool() as pool:
        # 1. matrix
        pairs = [(x, y) for i, x in enumerate(keys) for y in keys[i + 1:]]
        jobs = [(C[x], C[y], N_MATRIX, seed(x, y, 1), True) for x, y in pairs]
        M = {}; procs = Counter(); turns = 0
        # per pairing: x's wins going first and second, then draws with x going first and second
        for (x, y), (wf, ws, t, pr, df, ds) in zip(pairs, run_jobs(pool, jobs, old, new, "matrix")):
            M[f"{x}|{y}"] = [wf, ws, df, ds]; turns += t
            for (who, k), c in pr.items(): procs[f"{x if who == 'A' else y}|{k}"] += c
        res["matrix"] = M; res["n_matrix"] = N_MATRIX; res["procs"] = dict(procs)
        res["avg_turns"] = turns / (len(pairs) * 2 * N_MATRIX)
        save_cache({**old, **new})  # keep the matrix if the long part below is stopped
        save_digests()
        print(f"matrix done ({time.perf_counter() - t0:.0f} s)", flush=True)
        # 2+3. variants: each is a modified copy of one character vs everyone else (unmodified)
        variants = []
        for k in keys:
            variants.append((k, "base", C[k]))
            for s in C[k]["skills"]:
                v = copy.deepcopy(C[k]); del v["skills"][s]; variants.append((k, "-" + s, v))
            for st, d in [("hp", 1), ("dmg", 1), ("df", 1), ("hit", 5), ("crt", 5), ("eva", 5)]:
                v = copy.deepcopy(C[k]); v[st] += d; variants.append((k, f"+{d}{st}", v))
        vjobs = []; idx = []
        for vi, (k, lab, v) in enumerate(variants):
            for y in keys:
                if y == k: continue
                vjobs.append((v, C[y], N_ABL, seed(k, y, 2), False)); idx.append(vi)
        tot = Counter(); cnt = Counter()
        for vi, (wf, ws, t, _, df, ds) in zip(idx, run_jobs(pool, vjobs, old, new, "variants")):
            tot[vi] += wf + ws + (df + ds) / 2; cnt[vi] += 2 * N_ABL  # a draw is half a win
        res["variants"] = [[k, lab, tot[i] / cnt[i]] for i, (k, lab, v) in enumerate(variants)]
        res["n_abl"] = N_ABL
    json.dump(res, open(out, "w"))
    save_cache(new)  # only what this run used, so old versions don't pile up
    save_digests()
    print(f"done ({time.perf_counter() - t0:.0f} s)")
