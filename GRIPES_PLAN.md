# Plan for animation_gripes.txt

Work order for the items in [animation_gripes.txt](animation_gripes.txt). Each phase ends with the
headless check (`godot --headless --path . --quit-after 600`, plus a `--random --seed N --log` run
watched and skipped when rules or rolls are touched) and screenshots of what changed.

## Settled

- **Silencer:** the current `anim_silencer` (the assassin melting away) stays the neutral default.
  Every other class with Silencer as a native skill gets its own custom one.
- **Glitchy crit reaction:** it's the reaction of stages with a snow look, on every such stage.
- **Reactive elements for older stages:** when we get there, evaluate the stages in order.

## Already done

- **Skip a fight:** Enter during a fight skips to the winner; Shift+Enter skips the rest of a Best of X
  match (`_start_skip` in [battle.gd](scripts/battle/battle.gd)).
- **Hide header:** T toggles `header_hidden`.

## Phase 1: dodge rework

Decisions (2026-12-23):

- **Dodge 2's pose** is derived: `set_pose("dodge2")` takes the body's own dodge pose and pushes it
  further (`_deepen_dodge` in `fighter.gd`), so every body has one. Hand-tune any that look wrong.
- **After dodge 2** the fighter holds the dodge 2 pose; the next dodge is dodge 1 again (alternating).
- **Custom dodges** hold their final pose, and each gets its own dodge 2.
- **Distance (revised):** a foe may strike again without running up if the gap is within
  `RUN_SLACK` (now 10, was 8). Dodge 1 steps `DODGE1_STEP` = 6 px (inside the slack, so attack 2
  follows at once); dodge 2 steps `DODGE2_STEP` = 12 px (6 + 12 is past it, so attack 3 runs up). At
  the screen edge a dodge moves whatever room is left.
- **Poses (revised):** the default dodge 1 is a light version of the body's dodge pose (`dodge_lt`,
  about half the lean and crouch); dodge 2 is the dodge pose as authored. Dodgers with a flashy
  first dodge (ninja, kitsune, tanuki, phantom, vampire, kensei, jester, acrobat, clown) keep it as
  dodge 1, long step included, and get the deeper derived `dodge2`. Spirits and flyers follow the
  default rule. `RUN_SLACK` also decides close vs far for criticals.

How it works: `Fighter.dodge_held` (0/1/2) says which dodge's pose is being held. Every `set_pose`
clears it, so the hold ends with the fighter's next action, a hit or anything else that poses them.
Each dodge sets it at the end (`_hold_dodge`), unless something posed the fighter in the meantime.

Done:

- Default dodge: holds the dodge pose; dodge 2 is a little hop back into the deeper pose.
- Custom dodge 2s: ninja back somersault; jester two skips and NYAH!; acrobat back walkover; clown
  EEK! cowering scuttle; kitsune bound shedding foxfire; vampire matrix lean and glide; phantom thief
  fan of cards; kensei/illusionist double afterimage; spirits break into wisps; flyers climb higher;
  tanuki blown back as a leaf; sandworm and sea serpent resurface further back (shared `_sink_dodge`).
- First dodges now hold: ninja crouch, jester crouch, acrobat poise, clown and kitsune and vampire and
  spirits and flyers and tanuki and sandworm and sea serpent the dodge pose, phantom the hat tip,
  kensei the crit-ready stance.

Still to check in the real window: every dodge 2, the derived pose on a range of bodies, and that a
slow spell now lands on a fighter still holding the dodge.

## Phase 2: UI and quick bugs

- **V (look cycling):** show MIX / SORT / RANDOM in the banner so the active mode is clear.
- **Flashing centre text:** horizontal padding so it stops short of the screen edges.
- **Thrown spears:** newer spear characters keep their spear while throwing at range. Hide the held
  spear during the throw. Try to look at spear users that use the new style of animation first. Find the affected characters with the preview tool if that fails.
- **Two-hit basic attacks:** Thagomizer users (and any others found) only have one attack. Give them
  the second.
- **Balrog:** close-crit roar comes from the whip; move it to the mouth.
- **Fusilier:** fire the gun in ranged fights.
- **Magitek gunman:** projectiles pass through targets oddly; stop them at the hit point.
- **Sap:** a distinct animation, a smoke cloud reusing the Plague Doctor crit's effect.

Done (2026-12-23): V header and banner say MIX when the look rolls (`_look_rolls()`); banners wrap
inside `BANNER_PAD` (16 px a side); 11 newer spear users hide the spear on `noweapon` (chariot,
tigerrider, stratioti, triton, terracotta, swissguard, caveelfsentinel, lizdrake, squire,
halberdier, fangtian); stegosaur and ankylosaur tail swipes alternate down / rising sweep, with the
arc on the foe's side; Balrog roar from the mouth; Fusilier fires his musket at range (the musket
branch now comes before the spear branch); trooper (and Low-Elf) bolts stop at the target on a hit;
Sap is a smoke cloud.

Stand user: second move added (the stand's double-fist hammer). Giant ghoul, triton rider and
kasa-obake keep their single move (user's call).

## Phase 3: aiming spears and bows

One shared fix for both.

- A helper (in the earliest file that needs it) gives the height difference between the attacker's
  strike or release point and the foe's torso, and turns it into an aim angle.
- Spear thrusts from flying, riding and tall characters (centaurs etc.) tilt down at average and
  short foes.
- Bows tilt the same way; projectiles start at the bow and fly along the aim line to the target.
- First step: check how far `fighter.gd` and the `characters/*.gd` files can rotate an arm and weapon,
  versus needing new angled poses. This decides the size of the phase.
- **Axe/scythe upswing:** flip the weapon on the upward slash so the blade leads. Done here because it
  touches the same pose code.

Done (2026-12-24): no new poses needed; the existing "arm" and "sword" angles tilt the weapon.
`_aim_point(d)` (the foe's middle, higher for a mount or big beast via `_tall`) and `_aim_deg(from, d)`
in `animations.gd`. The generic bow shot tilts its bow and sends the arrow from the bow along the aim
line (arrows and javelins now die below the ground). `_thrust` tilts spears and rapiers from the
wound-up point and angles the streak. `_javelin` throws along the aim line. Fighters with their own
custom shots or thrusts (crits, musket, crossbow, trooper and so on) are not aimed yet. Axe and scythe users get pose
key "upflip" on "lowwind" and "slash_up", which turns the edge round in `fighter.gd` (axe, hatchet,
headsman's axe, scythe, psychic axe) and in the one-edged look characters (goblinberserker,
centaurknight, demonrider, pigman, gnoll, scarecrow). Clubs, hammers, double heads and chainsaws are
left alone; the lumberjack keeps its own "flip".

## Phase 4: Silencer

- The generic `anim_silencer` stays as it is: the Assassin's, and the default for everyone else.
- List every class with Silencer as a native skill (in the roster) that has no `"silencer"` entry in
  `CRITS` and no custom `anim_*_silencer`.
- Write a custom Silencer for each, in `crits.gd`, hooked up through `CRITS`. Same pacing rules as the
  other crits.

Done (2026-12-24): of the 8 native Silencer users, the Assassin keeps the default and the
Hashashin, Reaper, Death Knight, Necromancer, Hitman and Mandrake already had their own. The
Praetorian was the only one missing: `anim_praetorian_silencer` in `crits.gd` (redone at the user's
request: he walks up, sets a golden crown on the foe's head, bows low, rises into one stab; the
crown topples off and the bar empties). The
Praetorian's crits moved from the old `scenes.gd` branch and caption into a `CRITS` entry.

Abscond (2026-12-24, asked for after Phase 4): of the 6 native users, the ghost mage, enigma and
thief had their own. New: Phantom Thief `anim_curtain_call` (a bow, a leap up out of the picture,
one calling card flutters down), Sasquatch `anim_only_footprints` (ambles off, leaving footprints),
Sea Serpent `anim_under_the_waves` (sinks, its wake runs off). Phantom Thief and Sasquatch crits
moved into `CRITS` entries.

## Phase 5: crit audit (in batches)

- **Returning home:** search crits for walk-home calls and remove the unneeded ones.
- **Holding the attack stance:** the attacker should end in their attack stance.
- **Pacing and wording:** hit within about 45-100 frames, one caption at most.
- **Range:** close crits with short weapons (swords, daggers, fists, horns, claws) get a small extra
  range constant on the approach. Watch the screen edges and large fighters.
- **Random variants:** e.g. 3-4 versions of Ninsun's tirade in Formal Complaint, and the Luchador
  sometimes bouncing more than once. Visual-only variants roll on `rng`; 
- Check each batch in the preview tool.

## Phase 6: stage audit

Render first, then fix.

- Ship mast, Clock Tower pendulum: check for layering errors.
- Pyramids: check for a missing strip of sand at the horizon.
- Foreground elements that should be in front of the fighters but aren't: list the stages, then fix.
- Pirate Cove: rework how the rock arch joins the large rock on the right.
- The crit reaction on snow looks is glitchy on every stage that has one. Probably one shared snow
  reaction to fix, not per stage.
- Reactive elements for older stages: evaluate the stages in order and decide stage by stage.

## Phase 7: redesigns

Subjective; each one gets before/after screenshots for approval.

- **Agonos:** try a hagoromo of clouds and one of blue/green fire (like the Asura's) side by side.
  Then redo his crits: summoned weapons that match the new hagoromo and cut across the foe flashily.
- **Hekatonkheire:** cut down to three pairs of arms.
- **Kurobo the Akuso:** fewer back weapons, and make them read apart.
- **Centurion:** consistent shield outline.
- **Kraken:** tentacle attacks animated like whips.
- **Hospital:** redraw walls, door and floor to one shared perspective.

Later changes (2026-12-23): the sandworm and sea serpent dodges are back to how they were before the
rework (down and up again where they were, ending in the ready stance, no dodge 2). Against a shot or
a spell (`dodge_far`), the default, spirit and flyer dodges step farther (`DODGE1_FAR_STEP` 12,
`DODGE2_FAR_STEP` 20), the clown and phantom thief play dodge 1 again, and the Banshee uses the spirit
dodge.
