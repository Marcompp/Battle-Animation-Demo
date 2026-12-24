# Battle Anim Demo

16-bit tactics-RPG style battle animations, drawn procedurally in Godot 4.4.
Open the project and run `main.tscn`.

**Title screen:** a normal launch opens it (any command-line option skips it; `-- --title` forces it). It starts Free battle
(random battles from the fighter pool), Best of X, and the demo scenes, opens the fighter pool, the select screens and
the records page, and sets speed, HP bar, layout and a seed to replay. Esc in a battle goes back to it. A Best of X left
halfway (Esc, or closing the game) is saved after each round to `user://mode.json`, and RESUME picks it up exactly where
it was (`-- --resume` does the same). Settings and the pool are kept in `user://settings.json`. `-- --records` and
`-- --pool` open those pages.

**King of the Hill (title screen):** 5, 10, 20, 50 or all of the pool's fighters, in an order drawn from the hill's seed.
The winner stays, the next in line replaces the loser, and nobody fights twice. The champion strikes first from either
side (unless only the challenger has Vantage), and HP resets every fight. A draw keeps the champion and sends the
challenger out. KING and the reign show beside the champion, standings between fights, and each class's longest reign
goes in the records (the third table on the records page). It is saved after every fight, like Best of X, and the seed
replays the whole hill. `-- --koth 10` starts one from the command line.

**Tournaments (title screen):** a round robin (4 to 16 fighters; every pairing once or twice; 3 points a win, 1 a
draw; ties go to head-to-head, then wins, then sudden-death playoff fights) or a single-elimination bracket (4 to 256
fighters, or the whole pool; byes go to the top seeds; a draw is fought again). TOURNEY FIGHTS makes each fight one
battle or a Best of X, BRACKET SEEDS orders a bracket at random, by the sim's win rates (`data/sim_winrates.json`, made
from `tools/balance/analyze_out.txt` by `python -I tools/balance/export_winrates.py`) or by the pool's order (the
order you added them: seeding by hand), and MODE STAGES limits the stages of tournaments and King of the Hill to all
stages or one tag. Between fights the table (with a matchups grid) or the bracket shows; on the bracket the arrows pan
(Up/Down) and zoom (Left/Right) and hold it up until Enter. Every fight has its own seed, so the ARCHIVE page keeps
each finished tournament with its table or bracket and replays any fight (Tab for the list, Enter). X there (or on the
title's RESUME line) copies a tournament to the clipboard and `user://exports`; IMPORT reads one back from the
clipboard. A tournament from other rules (`RULES_VERSION`) is refused, since its seeds would not replay.
Command line: `-- --robin 8`, `-- --bracket 16` (with `--tlen 3`, `--legs 2`, `--seeding sim`), `-- --archive [FILE]`,
`-- --replay FILE N` (fight N of an archived tournament), and `--stop-after N` (quit after N saved fights, for tests).

**Fighter pool:** the character select grid in green. Enter adds or drops a fighter, Shift+Enter adds every fighter the
search shows and Ctrl+Enter drops them, Ctrl+Delete empties the pool. On RND, Enter makes the pool N of the shown fighters
at random (Ctrl+Up/Down sets N). Random picks of fighter come from the pool, or anyone when it is empty. A seed replays
the same fight only with the same pool.

**Keys:** 1-9 pick a scene, 0 random-only mode, E/P cycle the foe/player,
B the stage, V its look (dusk, night, rain, snow, fog), H the HP bar style (Shift goes backward), R replays
(in a random battle the same fight, seed and all; Shift+R starts a new one), G shows the battle's seed and copies it,
TAB normal/slow/fast speed, C the character select screen, S the stage select screen,
M Best of X (off, 3, 5, 7; turns random battles on), Enter skips to the end of the battle (Shift+Enter: of the
whole Best of X match), T hides the header strip, L the tall Shorts layout, Esc the title screen, Ctrl+Delete twice clears all records.

**Seeds:** every random battle (or Best of X match) has a seed, and the same seed gives the same fighters, stage, look
and outcome. `godot --path . -- --seed 12345` replays one, and `-- --log` prints a `SEED ...` result line per battle
(handy headless). A seed only replays under the same rules: any change to the battle rules breaks old seeds, and adding
a class or stage changes which matchup a seed picks (the fight itself is seeded apart from the picks).
`-- --match 3` starts a Best of 3, and `-- --skip` skips every battle.

**Shorts layout (L, or `-- --shorts`):** a 256x455 (9:16) frame for YouTube Shorts. The stage, the round (Best of X)
and the two class names go above the fight; below it, the two cards with big names and HP, and under each card that fighter's skills: the
name, then its one-line description (`SKILL_INFO`). The bottom ~70 px are left empty for YouTube's title and buttons.
The select screens stay 256x224. `python tools/record_short.py --seed 12345` records that battle in this layout with
Godot's Movie Maker and quits (`--match 3` for a Best of 3, `--speed fast`). With ffmpeg on PATH it writes a sharp
1080x1920 mp4 to `shorts/`, else an .avi. It needs a real window. `-- --once` (quit after one battle or match) and
`-- --speed slow|fast` also work on their own.

**Skipping (Enter):** the rest of the battle runs hidden, silent and at 120x speed, then stops on the final blow and shows
the winner. The rolls are the same either way, so a skipped battle ends exactly as watching it would have.

**Records:** each class's wins, losses and draws in random battles are kept in `user://records.json` and shown on the
character select panel (W L D, right of the class name). A Best of X round counts as one battle, and whole matches are
kept apart in the file. Mirror matches, replays of a seed (R, `--seed`) and headless runs are not counted.

**Best of X (M):** the same two fighters and stage fight round after round. Each round opens with
ROUND Y/X and FIGHT!, and pips above the cards count each side's round wins (gold) and the drawn rounds (gray). The player
opens round 1, the foe round 2, and so on (a lone Vantage opens every round). The match ends once one side leads by more than
the rounds left. If the X rounds end tied, Sudden Death rounds follow until one has an outright winner.

**Character select (C):** a grid of the whole cast. Arrows and PageUp/PageDown move, typing searches
(name, class, weapon, skill or a tag such as UNDEAD, ELF, RANGED, MOUNTED; several words must all match;
NEWSYSTEM, OLDSYSTEM and MIXEDSYSTEM tell which animation system a class uses; BATCH7, ORIGINAL etc. tell which batch it came in, from `BATCH_STARTS` in select.gd),
Tab sorts (roster, name, HP, DMG, HIT, CRT, DEF, EVA), Enter picks YOU and then the FOE, which starts
random battles between the two, Esc goes back. `godot --path . -- --select` opens on it.

**Stage select (S):** the live stage fills the screen with a searchable list below it. Up/Down move,
typing searches (a stage's name, a look such as NIGHT or RAIN, or a tag such as INDOOR, WATER, SPOOKY or ASIAN), Left/Right change the look,
Enter picks the stage (like B and V would), Esc goes back. `-- --stages` opens on it.

**Plans:** [ROADMAP.md](ROADMAP.md) has the long-term plan (Shorts layout and capture, seeds, game modes).

## Layout

```
main.tscn                  the Battle node (scripts/battle/battle.gd)
scripts/
  fighter.gd               one procedurally drawn fighter: poses, gear, mounts
  characters/              the newer characters' drawings, one file per class id
  battle/                  the battle director, split into layers;
                           each file extends the one above it
    base.gd                constants, exported options, shared state, wait(), pixel font
    looks.gd               other times of day and weather for the stages
    stages.gd              backdrops: _draw() and one _bg_* painter per stage
    effects.gd             particles, pops and slashes on fx_layer
    animations.gd          shared melee/ranged/crit moves and the older specials
    crits.gd               the newer characters' criticals and basic attacks
    scenes.gd              scene scripts and battle rules (turns, rolls, skills)
    ui.gd                  HUD windows, HP bars, skill rows and SKILL_INFO on ui_layer; the Shorts layout
    roster.gd              the cast: stats, palettes and gear (_roster / _make)
    select.gd              the character and stage select screens: grid, search, panel and TAGS
    title.gd               the title screen, the records and archive pages
    battle.gd              entry point: _ready, input, _process
data/sim_winrates.json     each class's sim win %, for bracket seeding (tools/balance/export_winrates.py)
sfx/                       sound effects, made by tools/sfx_synth.py
tools/preview/             pictures and checks of new characters' poses and criticals
tools/balance/stats_page.py
                           opens a page of the cast's stats: spread, tiers, rankings
tools/balance/report_page.py
                           opens the last simulation as a page: matchups, skills, skill
                           matchups, stat value, Elo
```

Sounds play from a few shared places, so most specials need no sound code:
`impact()` (its own sounds for criticals and killing blows, a clank on plate),
`_light_hit`, `_dodge`, `die`, `_crit_charge`, `_proc_label`, `_cast`, the
gun helpers, and any fx whose type is in `FX_SOUNDS` (`effects.gd`): arcs
swing, arrows and thrown weapons whoosh, the moment they appear. For a one-off,
call `sfx("name")` with a file name from `sfx/`; `SFX_TUNING` in `base.gd`
sets a sound's volume, pitch, variants and how often it may repeat.

Where to add things:

- **A new stage:** add it to every `STAGE_TAGS` group that fits it (`select.gd`; tags nest through `STAGE_TAG_PARENTS`, so list a stage under HAUNTED, not under SPOOKY as well), and a `_bg_*` painter (and its `match` case in `_draw`)
  in `stages.gd`, its name in `STAGE_NAMES`, and the id in `STAGE_MODES`
  and the `stage_choice` `@export_enum` in `base.gd`. To see it (the headless
  run draws nothing), make a contact sheet of five moments, a critical landing
  after the third; `looks` adds a row per look and the number is the zoom:
  `godot --fixed-fps 60 --path . --audio-driver Dummy -s tools/preview/stage_run.gd -- tools/preview/out onsen,dohyo looks 2`
- **A new look for a stage:** list it in `STAGE_LOOKS` in `looks.gd`; the
  notes at the top of that file say what the painter then has to do.
- **A new class:** add the fighter in `roster.gd`, its drawing in
  `characters/<id>.gd`, its criticals in `crits.gd`, its `CRITS` entry
  (with the scene titles) in `base.gd`, and the id in `CLASSES` and both class `@export_enum` lines
  in `base.gd` (before `"mix"`).

Godot needs the `@export_enum` dropdowns written out by hand. In debug runs,
`_check_lists()` in `battle.gd` stops the game if they, the roster or
`STAGE_NAMES` don't match `CLASSES` / `STAGE_MODES`.

A layer can only call code from itself or the layers above it, so put a
shared helper in the highest layer that needs it.
