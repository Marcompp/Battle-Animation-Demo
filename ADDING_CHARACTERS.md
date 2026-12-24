# Adding a character

A new character gets its own drawing file in `scripts/characters/`, and touches three files in
`scripts/battle/`: `base.gd`, `roster.gd` and `crits.gd` (a `bow` or `tome` user, two more). The
example below is **Aldric**, a lancer. Search for the function names, since line numbers
move with every batch.

## Checklist

- [ ] `base.gd`: id in `CLASSES`, in **both** class `@export_enum` lines, and in `CLASS_TITLES`
- [ ] `scripts/characters/<class id>.gd`: the drawing
- [ ] `roster.gd`: the `_make` block, and the entry in `var r`
- [ ] `crits.gd`: the two criticals
- [ ] `base.gd`: the `CRITS` entry that hooks them up (`bow` and `tome` differ, see section 5)
- [ ] `select.gd`: add the id to every `TAGS` group that fits (its race and subrace, kind, role, culture, era;
  `HUMAN` if it is one, `WORLDWARRIOR` if it is human and from a real culture; and one of `MALE`, `FEMALE`, `NOGENDER`). Tags nest through
  `TAG_PARENTS`, so list a ghoul under GHOUL, not under UNDEAD as well. The first class of a new batch also goes in
  `BATCH_STARTS`, or search files the batch under the one before it. A new skill needs a `SKILL_INFO` line in `ui.gd` (31 characters at most); it is also shown in the Shorts layout
- [ ] Run it (see [Testing](#testing))

## Decide first

| What | Aldric | Notes |
|---|---|---|
| Class id | `lancer` | Lowercase. It also names the drawing file. |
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

## 2. Draw them (`scripts/characters/lancer.gd`)

A new character is drawn by its own file, named after the class id. The fighter finds it by that
name, so there is no flag to add and nothing to change in `fighter.gd`. (Characters without a file
there are drawn by `_figure()` in `fighter.gd`, the old way.)

It extends `character.gd`, which works out the skeleton and draws a plain barehanded figure.
Set the build, change the poses, and replace the layers you need:

```gdscript
extends "res://scripts/characters/character.gd"
## A lancer: steel cap, blue tabard, a long pike.


func _init() -> void:
	arm_w = 2.6      # also leg_w, waist, chest, arm_len; hefty = true if too big to throw;
	                 # tall = 12.0 if taller than a man (px; raises _mid(), like a horse's 14)
	                 # bones = true if made of bones: it comes apart when it dies, like a skeleton
	                 # wisps = true if a spirit: it dissipates into wisps when it dies (spirit.gd and ghoulkin.gd set it)


## Changes to the shared poses in fighter.gd, by name. Only list what differs.
func poses() -> Dictionary:
	return {"idle": {"lean": 4, "stance": 7, "arm": 20}}


func face() -> void:
	super()          # the skull and the eye
	poly([h(-3.4, -0.6), h(-2.4, -3.4), h(2.2, -3.4), h(3.6, -0.6)], "blade")


func weapon() -> void:
	var n := Vector2(sw.y, -sw.x)
	var tip := hand + sw * 16.0
	ln(hand - sw * 12.0, tip, "grip", 1.3)
	poly([tip + n * 1.6, tip - n * 1.6, tip + sw * 6.0], "blade")
	dln(tip, tip + sw * 5.0, "blade_hi", 0.6)
	f._tip = f._tp(tip + sw * 6.0)
```

A weapon with one cutting side (an axe, a scythe) must turn it round on an upward slash: multiply `n` by
`(-1.0 if p.get("upflip", false) else 1.0)`, as `goblinberserker.gd` does.

The layers, back to front: `behind()`, the rear `arm()`, the rear and front `leg()`, `torso()`,
`face()`, `weapon()`, the front `arm()`, `front()`. `sumo.gd` (a heavy build), `kungfu.gd` (a long
braid) and `monkeyking.gd` (a staff, a tail) are good ones to copy. Two shared bases have no
class of their own: `spirit.gd` (floats, no legs, a tail of mist: `ghost`, `genie`) and
`ghoulkin.gd` (the ghouls' mask, and `blob()` for a shapeless body that replaces `draw()`). A spirit's or
ghoul's `_init()` must start with `super()`, or it will not get the wisp death. `gunner.gd` (guns and hats)
and `sawyer.gd` (a chainsaw, with pose key `rev`: `serialkiller`, `chainsawelf`) share gear the same way.

Rules for drawing code:

- **Draw with `ln`, `dot` and `poly`**, giving a palette key or a `Color`. The figure is also drawn
  in one flat colour for its outline, hit flash and afterimages; these take care of it.
- **Use `dln`, `ddot` and `dpoly` for small details** inside the shape. They are left out of the
  flat version, so anything that sticks out of the silhouette needs the plain ones.
- **Place things with `b(x, y)` on the trunk** (y goes up; the hip is 0, the shoulders 8) **and
  `h(x, y)` on the head** (y goes down; the skull is about 3 in radius). They follow the lean.
- **Draw facing right.** The left-facing copy is flipped for you.
- **A weapon must set `f._tip`.** The glint appears there.
- **Shade with `dk("key", 0.2)`**, and use `ribbon()` for tails of hair or cloth.
- **Move cloth and hair with `hf`** (how far movement blows it back), and idle parts with `f.t`:
  `sin(f.t * 3.0) * 0.5`. To move the whole body, override `animate()`, as `drunkenfist.gd` does;
  it must return a copy, and read optional keys with `q.get("arm2", 160.0)`.

Pose keys beyond the usual ones: `arm2` aims the rear arm (degrees), `ext` lengthens the front
arm for a punch at full stretch, `kick` (0 to 1) and `kang` (degrees) raise the front leg, and `nod`
tilts the head. You can add your own; read them with a default: `p.get("point", false)`.

Without `arm2` the rear fist guards the chin. For someone who fights with one hand, set `arm2_rest`
in `_init()` to the angle the rear arm hangs at. `blade()` draws a sword blade, straight or curved, and
`skirt()` a long robe over both legs. For a pole held in two hands, call `both_hands()` at the end of
`_skeleton()`: it puts the rear hand on the shaft.

At this size a fist in front of the chin hides the whole face. Aim guards low or reach further
out, and look at every pose.

**Riders and centaurs:** set `mount = "horse"` (seated on `fighter.gd`'s horse, only the near leg
showing, drawn by `seat()`) or `mount = "centaur"` (a horse body for legs) in `_init()`, and
`mounted = true` in the roster (`winged = true` too for a pegasus, `caparison = true` to drape the
horse). Override `mount_body()` to dress the horse: call `super()`, then draw over it, as
`tiefutu.gd` (barding) and `unicorn.gd` (a horn) do. Pose keys `gallop` and `rear` work as for
the older riders. `chariot.gd` draws its horse itself, offset with `f._base`.

A rider can also sit on one of the older beasts: `mount = "tiger"`, `"reindeer"`, `"drake"` or
`"fish"` draws `fighter.gd`'s own, and `saddle` (in `_init()`) says where the hip sits on it.
`tigerrider.gd`, `elkrider.gd` and `lizdrake.gd` show how; `sledrider.gd` draws a sleigh behind the
reindeer, and `tritonrider.gd` replaces `mount_body()` with a piranha of its own. A rider whose beast
does the fighting (`reindeer = true` in the roster, as for the elk) keeps a steady seat by
overriding `animate()`, and a fish floats `hover` px up.

**Riderless beasts** replace `draw()` itself. Four-legged ones extend `beast.gd` (a body on four
legs, the head on the front; `giantrat.gd`, `lion.gd`, `rhino.gd` and the rest of batch 12): set the
build in `_init()`, change `body()`, `head_()`, `tail()` and `paw()`, and list only the pose changes in
`beast_poses()`. Its pose keys are `gallop`, `rise`, `maw`, `dip`, `toss`, `lunge`, `sink`, `hop` and
`down`. `mammoth.gd` draws `fighter.gd`'s elephant and adds to it; `shark.gd`, `jellyfish.gd`,
`giantscorpion.gd` and `kangaroo.gd` draw everything themselves. Set `shadow` in `_init()` for a ground
shadow bigger than a man's, and give their basic blows through `CRITS` (`_b12_strike` picks a bite,
claw, gore, sting or punch by class, from `B12_BLOW`).

**Many-armed fighters** extend `manyarms.gd`, a `character.gd` with extra arms
(`hekatonkheir.gd`, `asura.gd`, `wargod.gd`). Set `rest_near` and `rest_far` (one shoulder angle
per extra arm, in degrees), `xlen`, `xw`, `drop` and `top` in `_init()`, and call
`extra_arms(rear)` from `behind()` or `front()`. Pose keys `fan` (spread them), `fists` (all
punch forward), `flurry` (alternating jabs) and `hold` (all raised overhead) move the extras.
Draw the extra arms behind the body: in front, they cover the face.

An older beast of `fighter.gd`'s can be drawn from a file too, by calling it from `draw()`:
`kyubi.gd` is the kitsune's fox (`_wolf()` with `kitsune = true` and `fox_tails = 9` in the roster),
and `wildborn.gd` turns into the old wolf while its pose has `"wolf": true`. Such a file gives the
poses the beast's drawing reads, under the shared pose names.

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
aldric.long_hair = false
aldric.cape = false
aldric.bulk = 0.4
aldric.reach = 46.0
aldric.skills = {"luna": 15, "wrath": 0}
aldric.def = 4
aldric.eva = 3
```

- Keep the palette keys above, and add your own for new parts. `arm` and `arm2` default to
  the tunic colours. A key that the drawing asks for and the palette lacks is a runtime error.
- `long_hair` and `cape` are **on** by default.
- Optional: `size` (draw scale), `mounted`, `armored`, and `front_pad` (extra room attackers
  keep from a big body).
- Casters need `spells`, for example `["fire", "thunder"]`. The names are in `SPELL_COLORS`.

### Choosing numbers

Where the current 311 characters sit:

| | HP | DMG | HIT | CRT | DEF | EVA |
|---|---|---|---|---|---|---|
| Typical range (middle 80%) | 26-40 | 14-18 | 74-90 | 8-16 | 2-7 | -6 to 12 |
| Median | 32 | 16 | 84 | 12 | 4 | 5 |

Most characters have 2 or 3 skills. The number is the chance to trigger, in percent. Passive
skills use `0`:

- **Passive (`0`):** alert, all-out, shock, assay, awe, blight, bloodthirst, bravado, crush, desperado, dominate, dread, echo,
  emulate, endure, favor, finisher, grace, grit, hurrah, impact, leech, lock-in, mimic, mirror, momentum, omen, pendulum, perfection, phase, poise,
  predator, pursuit, rally, rattle, resolve, revive, thorn, vantage, veteran, ward, wrath, zen
- **Chance, usually 10-25:** absorb, again, aether, astra, cancel, chaos, counter, deadeye,  disarm,
  eclipse, encore, equality, freeze, headshot, hex, ignis, karma, meteor, miracle, nox, parry, aegis, reflect, regen, reversal, riposte, roulette,  seal,
  sever, sidestep, sol, surge, terra, topple, triforce, grudge
- **Chance, kept low:** silencer (3-15), bane (5-20), petrify (3-7), luck (3-8), abscond, detonate
- **Chance, high:** deathmatch, sap, focus, hype, spite, luna, dull

What each one does is written above `_turn()` in `scenes.gd`. Mimic copies everything about
the foe but HP and skills, so a mimic's own DMG, HIT, CRT, DEF and EVA only count against another
mimic and in the scripted scenes. Luna never triggers for a `tome`
user, whose magic already ignores DEF, and Ignis needs DEF above 0.

## 4. Criticals (`crits.gd`)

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

- **Keep it snappy.** The hit should land about 45-120 frames after `_crit_charge()`, and the whole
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

Useful helpers: `_mid(d)` (the foe's middle, whatever their size), `_skid` (knock them back along the
ground), `_crit_end` (like `_crit_done`, but the attacker holds their last pose), `_spring_to` (leap), `_fig_pt` (screen point to figure space), `_whip_tip`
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

A few more keys are optional:

- **`"melee"` and `"ranged"`** name your own basic attacks, `func(a, d, outcome)`, to use in place of
  the weapon type's. `_gourd_toss`, `_staff_reach` and `_eye_beams` in `crits.gd` are examples.
  `_b19_long_lash` is a `whip` user's blow that reaches right across the field to the foe (the
  imposter's tentacle, the giant frog's tongue).
- **`"close_in"`**, `func(a, x)`, replaces the run up to the foe, and **`"dodge"`**, `func(d, away)`, the
  dodge. See `_vanish_in` and `_vanish_dodge` (the kensei). The kitsune's illusory dodge is
  `_fox_dodge` (the kyubi and the nekomata use it as it is); `_b13_leaf_dodge` is the tanuki's.
- **`"close_only": true`** is for someone with nothing to throw, who always closes in.
- **`"rear": true`** is for someone who strikes rump-first with a tail (`stegosaur`): their blow ends with
  their back to the foe, and the next turn does not turn them round while the foe is still in reach, so
  their attacks follow on. Their `"melee"` and criticals must turn only if they are facing the foe.
- **`"block"`**, a dictionary of pose extras over `"ready"`, is how they meet a blow that Aegis, Absorb or
  Reflect stops: a shield brought up in front (see `hylian`).

That is all the wiring a melee character needs. `exchange()` picks `far` or `close` by distance,
and `run_scene()` shows the titles. Don't add to `_cls()`, the chain in `exchange()` or the
`caption` dictionary: those are how older characters are hooked up, and `CRITS` is checked first.

`open_far` makes scene 3 open with the far critical from the starting positions. Set it for
melee weapons, or the far critical may start from too close. Spears, daggers, rapiers, katanas,
sabres and holy staves get this anyway.

- **`"silencer"`**, `func(a, d)`, is a Silencer kill of their own (see `anim_hitman_silencer`).
- **`"detonate"`**, `func(a, d, outcome)`, is a Detonate of their own (the stand-in is `anim_detonate` in
  `scenes.gd`). Call `impact(a, d, true)` once unless `outcome` is `"miss"`. Leave the attacker
  on screen and `_detonated()` fells them after; or blow them apart (`alpha` 0) and it skips the fall.
  `anim_core_breach`, `anim_crash_dive` and `anim_overwound` in `crits.gd` are examples.
- **`"abscond"`**, `func(a, d)`, is an Abscond of their own (the stand-in is `anim_abscond`): end with the
  attacker gone from the field (`alpha` 0).

**Shooters (`bow` or `magitek`) with a `"ranged"` attack** get their criticals through `CRITS`
too: `exchange()` plays `_crit_charge()`, then calls the `"ranged"` function with outcome
`"crit"`, and it hands over with `await _ranged_crit(a, d)`, which picks `far` or `close`. Leave
`_crit_charge()` out of these criticals. The batch 7 shooters (`hitman`, `astronaut` and the
rest) work this way, and `_plain_shot`, `_gunfire`, `_glow_bolt` and `_bolt7` in `crits.gd` are
their shared shots; `scripts/characters/gunner.gd` draws long guns, pistols and hats.

**Casters (`tome`)** can do the same: `exchange()` plays the charge-up and calls the `"ranged"`
function for every cast. The batch 8 casters (`komuso`, `maestro` and the rest) share
`_b8_cast`, which picks each one's own plain spell by class and hands a critical to
`_ranged_crit()`. The batch 9 casters (`philosopher` to `nymph`) do the same with `_b9_cast`,
whose orbs, wind, petals and flame streams are shared helpers in `crits.gd`. The batch 10 casters
(`poltergeist`, `genie`, `ghoullorde`, `lich`) use `_b10_cast` and `_b10_bolt`, and the batch 13 ones
(`kyubi`, `reptilian`, `gnomewitch`) `_b13_cast`, and the batch 18 ones (`painter`, `saint`) `_b18_cast`; the batch 22 `willowisp` has its own `_b22_foxfire`, and the batch 23 ones (`darkmage` to `icelady`, not the `snowman`) share `_b23_cast`; the batch 24 `livingmirror` has `_b24_cast`. Leave `spells` empty then, or the HUD's weapon name turns into a tome's.

Without a `"ranged"` entry, `CRITS` does **not** cover the criticals of these two weapon types.
Both play `_crit_charge()` for you, so leave it out of your animation:

- **`bow`:** in `_shoot()` in `animations.gd`. Copy the `a.skelpirate` block if normal shots are
  custom too, or the `a.skelarcher` one if only the criticals are. A character drawn in its own
  file has no flag: test `a.cls == "lancer"` instead (see `greenelf`).
- **`tome`:** in the `a.weapon_type in ["tome", "magitek"]` part of `exchange()`. Copy the `a.necromancer` block
  (for a character drawn in its own file, test `a.cls == "lancer"`, as `seaelfwitch` does).

For these two, also add the id to the list at the top of `_cls()` and the titles to the `caption`
dictionary in `run_scene()`, and leave them out of `CRITS`.

## 6. New effects, if needed

An effect that only one critical uses goes in `crits.gd` next to it: write a function that draws
it, and spawn it with `_custom()`. The dictionary it returns is live, so the critical can move it,
or make it go away by setting `"fade"`:

```gdscript
var door := _custom(_draw_exit, Vector2(x, GROUND), {"open": 0.0})
```

`_custom_back()` does the same behind the fighters: a wall, a moon, water under their feet.

An effect that others will use too goes in `effects.gd`.

Spawn one with `fx.append({"type": "mything", "p": pos, "life": 1.0, "age": 0.0})`, and draw it
with a new case in the `match` in `_draw_fx()`. `_update_fx()` controls how it moves and fades.
To give it a sound, add the type to `FX_SOUNDS`.

## Testing

Quick check without a window, from the project folder:

```
godot --headless --path . --quit-after 600
```

Read the output: look for `SCRIPT ERROR`. The exit code is 0 even when something fails.

Three scripts in `tools/preview/` test new characters directly. The ids are separated by commas:

```
godot --path . --audio-driver Dummy -s tools/preview/poses.gd -- tools/preview/out/poses.png lancer,sumo
godot --fixed-fps 60 --path . --audio-driver Dummy -s tools/preview/run.gd -- film tools/preview/out lancer
godot --headless --fixed-fps 60 --path . --audio-driver Dummy -s tools/preview/run.gd -- check x lancer
```

- **Poses:** one zoomed picture, a row for each character and a column for each main pose.
- **Film:** a sheet of frames for each critical, against a swordsman. `bow` and `tome` users go
  through `exchange()`, so their charge is filmed too.
- **Check:** every attack from both sides, against a swordsman, a horse, a T-rex and a gnome (or
  only the foes given as a fourth argument, such as `sword,trex`). It
  prints when the hit lands and flags what went wrong: `HANG`, `HPSTUCK`, `LEFTOVER`, `FACING` and
  so on. `FACING` is fine for a critical that ends with the attacker's back turned (`kungfu`).
  Also look for `SCRIPT ERROR`, and for `DONE` at the end.

The first two open a window for a moment. With several characters, run a process for each at the
same time.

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
| `Invalid access to property or key 'dig'` in `set_pose` | A pose name that `fighter.gd`'s `POSES` lacks. A drawing file can only change the shared poses; for a new one, pass its keys as extras over a shared pose: `a.set_pose("crouch_low", {...})` |
| A plain default fighter appears | The file in `scripts/characters/` is not named after the class id |
| The wrong or a generic critical plays | No `CRITS` entry (`bow`/`tome`: a broader branch matched first) |
| The battle freezes after a critical | `impact()` never ran, or `d.reacting` was left on |
| Outline or flash looks patchy | A detail was drawn with `ln`, `dot` or `poly` where `dln`, `ddot` or `dpoly` belongs, or the other way round |

## Balance

`tools/balance/analyze_out.txt` holds the last simulation's win rates. It only covers characters
that existed when it was run, so use it to compare against similar ones. The simulator
(`tools/balance/sim.py`) reads `roster.gd` as text, so keep the start of `_make(...)` up to CRT, and the
`.skills`, on one line each, with plain numbers and a `def` of 0 or more. A brand new skill also
has to be added to the simulator by hand.
