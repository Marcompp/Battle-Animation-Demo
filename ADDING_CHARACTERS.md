# Adding a character

A new character touches `scripts/fighter.gd` and four files in `scripts/battle/`:
`base.gd`, `roster.gd`, `animations.gd` and `scenes.gd` (sometimes `effects.gd` too). The
example below is **Aldric**, a lancer. Search for the function names, since line numbers
move with every batch.

## Checklist

- [ ] `base.gd`: id in `CLASSES`, in **both** class `@export_enum` lines, and in `CLASS_TITLES`
- [ ] `fighter.gd`: a flag, and the drawing
- [ ] `roster.gd`: the `_make` block, and the entry in `var r`
- [ ] `animations.gd`: the two criticals
- [ ] `base.gd`: the `CRITS` entry that hooks them up (`bow` and `tome` differ, see section 5)
- [ ] `effects.gd`: only if a critical needs a new effect type
- [ ] Run it (see [Testing](#testing))

## Decide first

| What | Aldric | Notes |
|---|---|---|
| Class id | `lancer` | Lowercase. Use the same word for the flag in `fighter.gd`. |
| Class title | `LANCER` | Shown in "ALDRIC THE LANCER WINS!" |
| Name and weapon | `ALDRIC`, `LONG PIKE` | Keep them short: skills share those two HUD rows. |
| `weapon_type` | `spear` | Sets the poses and basic attacks (next table). |
| Two criticals | Long Charge, Pin Down | One from far away, one up close. |

On-screen text can only use A-Z, 0-9, space and `- : / ! . '`.

`weapon_type` decides what you get without writing any animation:

| `weapon_type` | Basic attack up close | Basic attack at range |
|---|---|---|
| `sword` (default) and most others | slash | wind blade |
| `axe` | slash | hand axe |
| `spear` | thrust | javelin |
| `dagger` | slash | thrown knives |
| `rapier` | thrust | wind blade |
| `whip`, `flail` | whip: lash; flail: slash | long reach |
| `bow` | always fights at range | `_shoot()` |
| `tome` | always casts, ignores DEF | `_cast()`, cycling through `spells` |
| `magitek` | a magitek gun: always fights at range, ignores DEF | `_trooper_burst()` |
| `magic` | slash, ignores DEF | wind blade |

## 1. Register the id (`base.gd`)

Add `"lancer"` at the end of `CLASSES`, and just before `"mix"` in the `@export_enum` lines
above `enemy_class` and `player_class`. The order must match in all three. Then add the title:

```gdscript
"lancer": "LANCER",      # in CLASS_TITLES
```

## 2. Draw them (`fighter.gd`)

Add a flag next to the others. The comment should say what they look like, and list any pose
keys of their own:

```gdscript
var lancer := false  # a lancer: steel cap, blue tabard; a long pike (the "spear")
```

Everything is drawn in `_figure()`, back to front. Hook in by testing your flag at the layer
you need:

1. Things behind the body (capes, scabbards)
2. Back arm
3. Torso
4. Head: one long `if / elif` chain, first match wins
5. Weapon: another `elif` chain. Put your branch **above** the generic one for that `weapon_type`.
6. Front arm

Recent characters keep their drawing in helpers at the end of the file. The
`_batch18_back`, `_off`, `_torso`, `_head` and `_arm` set is a good one to copy.

```gdscript
# in the weapon chain of _figure(), above the generic weapons
elif weapon_type == "spear" and lancer:
	_lancer_pike(hand, sw_d, perp, col, mono)

# at the end of the file
func _lancer_pike(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool) -> void:
	var head := hand + sw_d * 16.0
	_line(hand - sw_d * 12.0, head, _c("grip", col, mono), 1.3)
	_poly([head + perp * 1.6, head - perp * 1.6, head + sw_d * 6.0], _c("blade", col, mono))
	if not mono:
		_line(head, head + sw_d * 5.0, _c("blade_hi", col, mono), 0.6)
	_tip = _tp(head + sw_d * 6.0)
```

Rules for drawing code:

- **Get colours from `_c("key", col, mono)`.** The figure is also drawn in one flat colour for
  its outline, hit flash and afterimages; that is what `mono` means. Wrap small details and any
  colour that doesn't come from `_c` in `if not mono:`.
- **Draw with `_line`, `_poly`, `_circ`**, or `_poly_safe` for shapes that bend. They follow
  the pose's rotation. Raw `draw_*` calls need their points passed through `_tp()`.
- **Draw facing right.** The left-facing copy is flipped for you.
- **Build on `fwd` and `up`** from `hip`, `sh` and `head`, so parts follow the lean.
- **A weapon must set `_tip`.** The glint appears there.
- **Read optional pose keys with a default:** `p.get("jaw", 0.0)`.
- **Animate idle motion with `t`:** `sin(t * 3.0) * 0.5`.

Special cases:

- **Own eyes or a covered face:** a default one-pixel eye is drawn unless the flag is in the
  long `not mono and not armored and ...` condition near the end of the head code.
- **Beasts:** draw the whole body in its own function and return early at the top of
  `_figure()`, as `_tiger` and `_spider` do. Also set `wolf = true` (or `bear`) in the roster
  to get the beast's moves.
- **Variants of an existing character:** set that flag too, as the spider rider does with
  `goblin`. Then make sure yours is tested first wherever both match.
- **Different stances:** add a pose table and use it in `set_pose()`, as `SPIDERRIDE` does.

## 3. Stats and palette (`roster.gd`)

Add the block near the end of `_roster()`, before `var r`, and then add
`"lancer": aldric` to `var r`:

```gdscript
#                     name      weapon       HP  DMG HIT CRT        afterimage colour
var aldric := _make("ALDRIC", "LONG PIKE", 32, 16, 84, 12, x, fc, Color(0.6, 0.9, 1.0), {
	"hair": Color("#5a3a1a"), "skin": Color("#e0b088"), "tunic": Color("#3a5a8a"), "tunic2": Color("#2a4468"),
	"coat": Color("#2a4468"), "pants": Color("#3a3a4a"), "boots": Color("#2a2a30"), "belt": Color("#b09040"),
	"gold": Color("#c0a040"), "grip": Color("#8a6038"), "blade": Color("#d0d8e0"), "blade_hi": Color("#ffffff"),
	"band": Color("#d04040"), "eye": Color("#100808")})
aldric.weapon_type = "spear"
aldric.lancer = true
aldric.long_hair = false
aldric.cape = false
aldric.bulk = 0.4
aldric.reach = 46.0
aldric.skills = {"luna": 15, "wrath": 0}
aldric.def = 4
aldric.eva = 3
```

- Keep all the palette keys above, and add your own for new parts. `arm` and `arm2` default to
  the tunic colours. A key that `_c()` asks for and the palette lacks is a runtime error.
- `long_hair` and `cape` are **on** by default.
- Optional: `size` (draw scale), `mounted`, `armored`, and `front_pad` (extra room attackers
  keep from a big body).
- Casters need `spells`, for example `["fire", "thunder"]`. The names are in `SPELL_COLORS`.

### Choosing numbers

Where the current 269 characters sit:

| | HP | DMG | HIT | CRT | DEF | EVA |
|---|---|---|---|---|---|---|
| Typical range (middle 80%) | 26-40 | 14-18 | 74-90 | 8-16 | 2-7 | -6 to 12 |
| Median | 32 | 16 | 84 | 12 | 4 | 5 |

Most characters have 2 or 3 skills. The number is the chance to trigger, in percent. Passive
skills use `0`:

- **Passive (`0`):** alert, all-out, shock, assay, awe, bloodthirst, bravado, crush, desperado, dominate, dread, echo,
  endure, favor, finisher, grace, grit, impact, leech, lock-in, momentum, pendulum, perfection, poise,
  predator, pursuit, rally, rattle, resolve, revive, thorn, vantage, veteran, ward, wrath, zen
- **Chance, usually 10-25:** absorb, again, aether, astra, cancel, counter, deadeye, deathmatch, disarm,
  eclipse, equality, focus, freeze, headshot, hex, hype, ignis, karma, luna, meteor, miracle, nox, parry, aegis, reflect, regen, reversal, riposte, sap, seal, spite,
  sever, sidestep, sol, surge, terra, topple, triforce, grudge
- **Chance, kept low:** silencer (3-15), bane (5-15), petrify (3-7), luck (3-8)

What each one does is written above `_turn()` in `scenes.gd`. Luna never triggers for a `tome`
user, whose magic already ignores DEF, and Ignis needs DEF above 0.

## 4. Criticals (`animations.gd`)

Write the two criticals at the end of the file, each with a comment telling what happens:

```gdscript
## Lancer far critical: a shout, then a long run straight onto the pike's point.
func anim_long_charge(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)                       # shared wind-up: flash, pillars, dim
	_callout("HAVE AT YOU!", a.position + Vector2(0, -66), Color(0.6, 0.9, 1.0))
	a.trail = true                              # afterimages
	a.set_pose("charge")
	var stop := d.position.x - dir * _reach(a, d)
	while absf(stop - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, stop, 10.0)
		await wait(1)
	a.trail = false
	a.set_pose("thrust", {"echo": 1})
	_streak_fx(d.position + Vector2(-dir * 8, -22), 40.0)
	impact(a, d, true)                          # the real blow: exactly once
	shake = 8.0
	_dust(d.position)
	await wait(24)
	await _crit_done(a, d)                      # back on guard, light back up
```

Rules for criticals:

- **Call `impact(a, d, true)` exactly once.** It drains the HP bar and handles Aegis, Parry and
  the rest. Without it the battle hangs, waiting for the bar to catch up. The damage is already
  decided, so never change `hp` yourself.
- **Use `_light_hit(a, d)` for the earlier hits of a flurry.** It does no damage.
- **If you set `d.reacting = true`, set it back to `false`.** `_crit_done()` does that for you;
  left on, the battle hangs.
- **Time everything with `await wait(frames)`**, at 60 per second. Slow motion and pause depend on it.
- **Use `a.facing` for direction.** Either side can be the attacker.
- **End near the foe, on the ground.** The next turn starts from where everyone stands. The
  screen is 256 wide and the ground is `GROUND`.
- **Try it on a horse, a beast and someone small.** `_tall(d)` gives a big foe's extra height, and
  `_hefty(d)` says whether they are too big to throw.

### How a critical should feel

A critical is a bigger blow in the same fight, not a break from it.

- **Keep it snappy.** The hit should land about 45-100 frames after `_crit_charge()`, and the whole
  thing should take about 140-190 with the charge-up and recovery.
- **Too long? Cut beats, not frames of motion.** Drop a setup or a pause. Sped-up movement looks
  fast-forwarded.
- **Build it from blows that land**, with light hits on the way to the real one. A joke sketch with
  the hit as its punchline stops the battle.
- **The attacker drives it.** The foe only reacts to being hit: no lines, no double takes, no part
  to play.
- **Have one strong picture** and hold it long enough to read (about 20 frames). A story told in
  several pictures doesn't survive at this speed.
- **Match the idea to the character.** Apparitions suit mythic and magical fighters; a plain soldier
  should win with weapon, shield and footwork. It should make sense to someone who doesn't know the
  history behind it.
- **One short caption at most, and none is fine.** A `_callout()` starts fading at once. To give
  people time to read it, set `"hold"` to `true` on it (it is `fx.back()` right after the call), then
  to `false` when it may fade.
The exception is a critical where the words are the point, like the scribe's
`anim_formal_complaint`. Even then only the attacker speaks, and every line goes with a blow.

Useful helpers: `_spring_to` (leap), `_fig_pt` (screen point to figure space), `_whip_tip`
(where the weapon's tip is), `_embers`, `_sparks`, `_bite_fx`, `_tween_dim`, `sfx("name")`.


- **No return home slides unless there's a very good reason** Animations are meant to chain together, so there should **not** be a beat after the attack where the attacker or target just awkwardly return to the start position without a reason (such as if the attacker isn't on the ground, or is overlapping the target, etc)
- **Hold the stance after animations** If there's no specific reason for it, having characters return to a neutral stance after the animation is unnecessary/slightly discouraged, since not doing so makes the battle more fluid 

## 5. Hook the criticals up (`base.gd`)

Add one entry to `CRITS`, keyed by the class id:

```gdscript
const CRITS := {
	"lancer": {"far": "anim_long_charge", "close": "anim_pin_down",
		"far_title": "3 FAR LANCER CRITICAL - LONG CHARGE",
		"close_title": "4 CLOSE LANCER CRITICAL - PIN DOWN",
		"open_far": true},
}
```

That is all the wiring a melee character needs. `exchange()` picks `far` or `close` by distance,
and `run_scene()` shows the titles. Don't add to `_cls()`, the chain in `exchange()` or the
`caption` dictionary: those are how older characters are hooked up, and `CRITS` is checked first.

`open_far` makes scene 3 open with the far critical from the starting positions. Set it for
melee weapons, or the far critical may start from too close. Spears, daggers, rapiers, katanas,
sabres and holy staves get this anyway.

`CRITS` does **not** cover the criticals of two weapon types. Both of these play `_crit_charge()`
for you, so leave it out of your animation:

- **`bow`:** in `_shoot()` in `animations.gd`. Copy the `a.skelpirate` block if normal shots are
  custom too, or the `a.skelarcher` one if only the criticals are.
- **`tome`:** in the `a.weapon_type in ["tome", "magitek"]` part of `exchange()`. Copy the `a.necromancer` block.

For these two, also add the id to the list at the top of `_cls()` and the titles to the `caption`
dictionary in `run_scene()`, and leave them out of `CRITS`.

## 6. New effects (`effects.gd`), if needed

Spawn one with `fx.append({"type": "mything", "p": pos, "life": 1.0, "age": 0.0})`, and draw it
with a new case in the `match` in `_draw_fx()`. `_update_fx()` controls how it moves and fades.
To give it a sound, add the type to `FX_SOUNDS`.

## Testing

Quick check without a window, from the project folder:

```
godot --headless --path . --quit-after 600
```

Read the output: look for `SCRIPT ERROR`. The exit code is 0 even when something fails.

Then run `main.tscn` and look:

1. Press **Shift+P** to pick the newest character when the player is on "mix" (the default here).
   **P** and **E** step through the player and the foe.
2. **3** is the far critical, **4** the close one, **5** ranged, **1** and **2** the basic moves.
   **0** goes back to random battles.
3. **TAB** cycles normal, slow and fast speed, **Space** pauses, **R** replays.
4. Put them on the foe's side too, and against themselves (a mirror match recolours the foe).
5. Let them lose once, to see the `hurt` and `fallen` poses.

| Symptom | Cause |
|---|---|
| `_roster() must build exactly the fighters in CLASSES` | Missing from `CLASSES` or `var r` |
| `CLASS_TITLES must name exactly the classes in CLASSES` | No title in `CLASS_TITLES` |
| `@export_enum must list CLASS_MODES...` | One of the two enum lines is missing the id, or in a different order |
| `CRITS names ...` or `CRITS needs both titles` | A typo in the `CRITS` entry |
| `Invalid access to property or key 'lancer'` in `run_scene` | No `CRITS` entry (`bow`/`tome`: no `caption` titles) |
| The wrong or a generic critical plays | No `CRITS` entry (`bow`/`tome`: a broader branch matched first) |
| The battle freezes after a critical | `impact()` never ran, or `d.reacting` was left on |
| Outline or flash looks patchy | A colour was drawn without `_c()` or `if not mono:` |

## Balance

`tools/balance/analyze_out.txt` holds the last simulation's win rates. It only covers characters
that existed when it was run, so use it to compare against similar ones. The simulator
(`tools/balance/sim.py`) reads `roster.gd` as text, so keep the start of `_make(...)` up to CRT, and the
`.skills`, on one line each, with plain numbers and a `def` of 0 or more. A brand new skill also
has to be added to the simulator by hand.
