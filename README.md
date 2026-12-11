# Battle Anim Demo

16-bit tactics-RPG style battle animations, drawn procedurally in Godot 4.4.
Open the project and run `main.tscn`.

**Keys:** 1-9 pick a scene, 0 random-only mode, E/P cycle the foe/player,
B the stage, H the HP bar style (Shift goes backward), R replays,
TAB slow motion.

## Layout

```
main.tscn                  the Battle node (scripts/battle/battle.gd)
scripts/
  fighter.gd               one procedurally drawn fighter: poses, gear, mounts
  battle/                  the battle director, split into layers;
                           each file extends the one above it
    base.gd                constants, exported options, shared state, wait(), pixel font
    stages.gd              backdrops: _draw() and one _bg_* painter per stage
    effects.gd             particles, pops and slashes on fx_layer
    animations.gd          shared melee/ranged/crit moves and every class special
    scenes.gd              scene scripts and battle rules (turns, rolls, skills)
    ui.gd                  HUD windows, HP bars and skill rows on ui_layer
    roster.gd              the cast: stats, palettes and gear (_roster / _make)
    battle.gd              entry point: _ready, input, _process
```

Where to add things:

- **A new stage:** add a `_bg_*` painter (and its `match` case in `_draw`)
  in `stages.gd`, its name in `STAGE_NAMES`, and the id in `STAGE_MODES`
  and the `stage_choice` `@export_enum` in `base.gd`.
- **A new class:** add the fighter in `roster.gd`, its drawing in
  `fighter.gd`, its special in `animations.gd`, its scene titles in
  `scenes.gd`, and the id in `CLASSES` and both class `@export_enum` lines
  in `base.gd` (before `"mix"`).

Godot needs the `@export_enum` dropdowns written out by hand. In debug runs,
`_check_lists()` in `battle.gd` stops the game if they, the roster or
`STAGE_NAMES` don't match `CLASSES` / `STAGE_MODES`.

A layer can only call code from itself or the layers above it, so put a
shared helper in the highest layer that needs it.
