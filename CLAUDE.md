# Battle Anim Demo

16-bit tactics-RPG battle animations in Godot 4.4 (GDScript). Fighters, stages, effects and the
pixel font are all drawn in code; there are no sprites. The screen is 256x224.

- [README.md](README.md): keys, file layout, sounds, where to add things
- [ADDING_CHARACTERS.md](ADDING_CHARACTERS.md): read this before adding or changing a character.
  It covers drawing rules, stats, criticals and common errors.

## Check your work

There are no unit tests. After changing any `.gd` file, run this from the project folder (about 10 s):

```
godot --headless --path . --quit-after 600
```

- Look for `SCRIPT ERROR` in the output; the exit code is 0 even on failure. The "ObjectDB
  instances leaked" and "resources still in use" messages at exit are normal.
- Godot may not be on PATH. The editor's path is `executable_path` in
  `.godot/editor/project_metadata.cfg`; on Windows, use the `_console.exe` next to it if there is one.
- After a rules change, `-- --random --seed N --log` prints a `SEED ...` result line per battle (add `--skip` to run
  fights fast, `--match 3` for a Best of 3). The same seed must give the same line, watched or skipped.
- It only gets through a battle or two with random fighters and draws nothing, so it can miss errors in a given
  critical, stage or drawing. Say what still needs a look in the real window.

## Architecture

`main.tscn` is one node running `battle.gd`, the end of a single inheritance chain:

`base -> looks -> stages -> effects -> animations -> crits -> scenes -> ui -> roster -> select -> title -> battle`

- A file can only call functions from itself and the files before it in the chain. Put a shared
  helper in the earliest file that needs it.
- All of these files share one set of members, so names must be unique across the chain.
- `scripts/fighter.gd` is separate: one fighter's poses and drawing. Newer characters are drawn by
  `scripts/characters/<class id>.gd` instead, found by name; draw new ones there.
- Changing scene, fighter or stage reloads the whole scene. Choices that must survive that are
  `static var`s in `base.gd`.
- Modes with several fights (Best of X, King of the Hill, round robin, bracket) go through the mode runner, `_run_mode()` in `scenes.gd`, which saves
  after each fight so the title screen can resume them. A new mode adds its kind to the four `_mode_*` steps there.
- The battle rules (hit, crit, skill order) are in `scenes.gd`. The comment above `_turn()` is
  their spec: keep it up to date when a rule changes.

## Conventions

- `CLASSES` and `STAGE_MODES` in `base.gd` are the master lists. The `@export_enum` lines,
  `CLASS_TITLES`, `STAGE_NAMES` and the roster must match them; `_check_lists()` stops debug runs if not.
- Write a new character's criticals in `crits.gd`, not `animations.gd`, and hook them up with a `CRITS` entry in `base.gd`, not new branches in
  `_cls()`, `exchange()` or `run_scene()`.
- Battle rules ask `_has(f, "x")`, not `f.skills.has("x")`, so Emulate can borrow the foe's skill.
- Rolls that can change a fight's outcome (and random picks of fighter, stage, look) use `battle_rng`, which is
  seeded per battle; sparks, shake and other visuals use `rng`. Never let a visual roll decide anything.
- Time animations with `await wait(frames)` (60 per second), so slow motion and pause work.
- Either side can attack: use `a.facing` for direction, never a fixed left or right.
- On-screen text can only use A-Z, 0-9, space and `- : / ! . '`.
- Indent GDScript with tabs. Give new functions a `##` comment saying what they show or do.

## Working in these files

`animations.gd`, `stages.gd` and `fighter.gd` are each over 10,000 lines, and some lists in
`base.gd`, `scenes.gd` and `roster.gd` are single lines of thousands of characters. Search for
function names and read only the part you need.

## Tools

- **Preview** (`tools/preview/`): pictures of poses and criticals, and a check of a character's
  attacks against different foes. Commands are under Testing in `ADDING_CHARACTERS.md`.
- **Balance** (`tools/balance/`): `analyze_out.txt` holds the last simulation's results. Use it
  as it is, and only re-run `sim.py` when asked: it is slow. `sim.py` reads stats from
  `roster.gd` as text but has its own copy of the battle rules, so a rule or skill changed in
  `scenes.gd` must be changed there too.
  `export_winrates.py` turns `analyze_out.txt` into `data/sim_winrates.json` for bracket seeding: re-run it after a new
  simulation.
  It caches finished pairings in `sim_cache.pickle` and only re-fights changed ones: a new or
  changed skill re-fights just the pairings that have it (`rules_key.py` works that out), a rule
  everyone uses re-fights everything, and `--fresh` ignores the cache. `sim_digests.pickle` keeps
  `rules_key.py`'s work between runs; any edit to `sim.py` or `rules_key.py` makes the next run redo it (about 4 min). In `sim.py`, check skills
  as `"x" in f.skills`, `s.ch(f, "x")`, `"x" in mods` or `== "x"`; if one skill hands another's
  effect to a strike, name it in a set literal such as `{"sol"}`, or results can go stale.
- **Sounds**: `sfx/` is made by `python -I tools/sfx_synth.py sfx [name ...]` (needs numpy); names
  remake only those. Never commit anything made by `tools/sfx_prep.py`: its source sounds are not
  ours to share.
