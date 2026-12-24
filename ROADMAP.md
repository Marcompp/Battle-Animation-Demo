# Roadmap

Long-term goal: make this a tool for YouTube Shorts that show the battles, in the style of channels like
@medievalspheres. That means a vertical phone layout, class names and round info above the fight, short skill
text under the fighter cards, and a way to record the result straight to video.

The notes this comes from are in `longterm_plans.txt`. This file puts them in build order.

## What the code looks like today

These facts set the order of the phases.

- **One random generator does everything.** `rng` ([base.gd](scripts/battle/base.gd)) is used for the battle rules
  (about 43 calls in `scenes.gd`) and for visuals (about 700 in `animations.gd`, 190 in `crits.gd`, plus effects,
  stages and the screen shake in `battle.gd`). A seed can't replay a fight yet: change one animation, or run at a
  different frame rate, and every later roll changes.
- **Rules and animations are mixed together.** `exchange()` in `scenes.gd` plays the animation and decides the
  outcome in one function. So "skip the fight" can't mean "run the rules without drawing". It has to fast-forward the
  real fight.
- **Nearly every animation waits through `wait()`** (`base.gd`). Only two other `await`s exist. That makes `wait()`
  the one place to speed up for skipping.
- **Changing fighter or stage reloads the whole scene.** State that must survive a reload lives in `static var`s.
  State that must survive a restart has to go to disk.
- **Best of X is the model for any mode with several fights.** See `_run_match()` and the `match_*` statics.

## Order of work

| Phase | What | Needs |
|---|---|---|
| 0 | Separate generators and seeds | nothing |
| 1 | Skip fight, hide header, W-L-D records | 0 for skip |
| 2 | Shorts layout and video capture | nothing, but is nicer with 0 and 1 |
| 3 | Title screen and mode framework | 0 |
| 4 | King of the Hill | 3 |
| 5 | Round robin and bracket tournaments | 3, 0 |
| 6 | Team battles | 3, 4 |

Phases 1 and 2 don't depend on each other and can swap places.

---

## Phase 0: Separate generators and seeds

**Status: done.** `battle_rng` and `battle_seed` are in `base.gd`, and 15 rules and pick rolls (in `scenes.gd`
and `looks.gd`) use them. R replays the same random battle, Shift+R starts a new one, G shows and copies the seed,
and `-- --seed N` and `-- --log` work from the command line. A Best of X match is seeded once, at round 1. Checked:
the same seed gave the same result line in two headless runs for 6 seeds. Not yet checked in a real window.

**Goal:** the same seed always gives the same fight, whatever the animations do.

**Design**
- Add `battle_rng` in `base.gd`, used only for rules rolls: hit, crit, skill procs, Chaos and Omen rolls, and the
  fighter and stage picks in `_pick_enemy()` and `_pick_stage()`. `rng` stays for visuals.
- Go through every `rng.` call in `scenes.gd`, then look in `crits.gd` and `animations.gd` for rules rolls hiding
  there (for example rolls handed in, like `_chaos(..., rolls)`). Anything that changes who wins goes to `battle_rng`.
  Anything only visual stays on `rng`.
- `battle_seed` is a `static var`. A new fight takes a fresh seed unless one is fixed.
- Show the seed on screen on request. A key copies it. `--seed N` sets it from the command line, and the title screen
  (phase 3) lets you type one.
- `sfx()` in `base.gd` uses the global `randi()` and `randf_range()` for sound choice and pitch. That is visual only,
  so leave it.

**Known limit:** a seed only replays under the same rules. Any rules change breaks old seeds. Say so in the docs,
and store a rules version number next to saved seeds (see phase 5).

**Files:** `base.gd`, `scenes.gd`, and a handful of calls in `crits.gd` and `animations.gd`.
`tools/balance/sim.py` is not affected: it has its own copy of the rules.

**Done when:** running the same seed twice gives the same winner, final HP and turn count, even with an animation
edited in between. (Test with a headless run that prints these.)

---

## Phase 1: Quick wins

**Status: built, needs a look in a real window.** What changed from the design below:
- Skipping doesn't make `wait()` return at once. Some loops wait on things that `_process` updates (effects
  running out, for example), so they would never finish. Instead the battle runs at 120x speed (`SKIP_SPEED`),
  hidden behind a SKIPPING screen and silent, and stops on the final blow. Enter skips the battle and
  Shift+Enter skips the rest of a Best of X. `-- --skip` skips every battle.
- T hides the header. Ctrl+Delete twice clears the records.
- Records: a Best of X round counts as one battle, and whole matches are kept in their own table in the file
  (not shown yet). Mirror matches, seed replays and headless runs are left out. No per-foe counts yet.
- Checked headless: the same result line watched and skipped, for 6 single seeds and a Best of 3.

### Skip fight
- A key sets a `skipping` flag. While it is set, `wait()` returns at once, sound is muted, and effects are cleared
  each tick, until the fight ends. The winner screen then shows as usual.
- With phase 0 done, the result matches what you would have seen watching.
- Check the two other `await`s (one in `base.gd`, one in `crits.gd`) so nothing hangs.
- Optional: a second key that skips the rest of a Best of X.

### Hide header
- A key hides the header strip (caption and title). A `static var`, so it survives reloads.
- Also useful for clean recordings.

### W-L-D records
- Saved to `user://records.json` after each random battle, by class id: wins, losses, draws, and optionally a
  count per foe.
- Shown on the select screen's info panel.
- A reset option, with a confirm.
- **Open question:** how does Best of X count? Suggestion: each round counts as a fight, and a separate match
  count is kept.

**Done when:** skipping a fight and watching it with the same seed give the same winner, and records survive closing
and reopening the game.

---

## Phase 2: Shorts layout and capture

**Status: built, needs a look in a real window.** What was built:
- L (or `-- --shorts`) switches the battle screen to 256x455, the window resized to the biggest whole scale that fits.
  The select screens stay 256x224. The battle node is moved down by `SHORTS_TOP` (80); `ui.gd` draws the second
  arrangement in `_draw_shorts_ui()`.
- Above: stage name, `ROUND Y/X` and `BEST OF X` in a match, the class names (big, VS between them) and the round pips.
- Below: the cards sit at `PANEL_Y` as usual, because every stage is drawn only down to about there. Under each card,
  that fighter's skills, two half lines each: the name in its `SKILL_COLORS` colour (flashing on a proc, gray once
  Sealed or spent), then its `SKILL_INFO` line. The names are also on the card, right-aligned in up to three rows
  beside the tall name and the weapon. `SKILL_INFO` moved from `select.gd` to `ui.gd` so the HUD can use it.
- `tools/record_short.py --seed N [--match 3] [--speed fast]` records with Movie Maker (`-- --once` quits after the battle
  or match), then, if ffmpeg is there, makes a 1080x1920 mp4 (8x nearest neighbour, then area-scaled down). ffmpeg was
  not installed here, so the mp4 step is untested; the recording itself was checked, with frames viewed.
- Open questions, answered for now: the bottom ~70 px (15%) are kept free for YouTube's title and buttons. At normal speed a
  Best of 3 that ended 2-0 took 28.5 s, so single battles and most Best of 3s fit under 60 s; a Best of 5 may need
  `--speed fast`.

**Goal:** a vertical video ready to upload.

### Vertical layout
- A tall 9:16 frame, about 256x455, scaled up when shown. The 256x224 fight sits in the middle.
- Above the fight: match info with class names and the round (for example `ROUND 2/5`).
- Below it: the two fighter cards, then a short skill description for each unit.
- A `static var` layout toggle, plus `--shorts` on the command line.
- The fight keeps its own coordinates and is moved by an offset. Only the header and card drawing in `ui.gd` needs a
  second arrangement.
- Redesign the cards for phones: bigger names and HP, skill colors from `SKILL_COLORS`.
- Reuse `SKILL_INFO` (`select.gd`, at most 31 characters) for the skill lines. Check that each line reads well on
  its own. Text is limited to A-Z, 0-9, space and `- : / ! . '`.

### Capture
- Godot's Movie Maker records frame by frame with no dropped frames, sound included:
  `godot --path . --write-movie out.avi --fixed-fps 60`.
- Add a script that records one fight (or one Best of X) with a given seed, then quits.
- Optional: an ffmpeg step that converts to 1080x1920 mp4, scaling with nearest-neighbor so the pixels stay sharp.
- Note: headless mode draws nothing, so this has to be run with a real window.

**Open questions**
- Exact 9:16, or leave room for YouTube's on-screen buttons?
- Which game speed keeps a fight under 60 seconds?

**Done when:** one command produces an mp4 of a seeded fight in the vertical layout.

---

## Phase 3: Title screen and mode framework

**Status: built, needs a look in a real window.** What was built:
- `title.gd` (new, between `select.gd` and `battle.gd`). Up at a normal launch and on Esc from a battle. Entries: Resume
  (with a save), Free battle, Best of X (3/5/7), King of the Hill, Round robin, Bracket and Teams (grayed, SOON), Fighter
  pool, Character select, Stage select, Records, Demo scenes, then Speed, HP bar, Layout and Seed (digits typed in place).
  Built now rather than with the second new mode, as asked.
- Mode runner: `_run_mode()` in `scenes.gd`, with per-kind steps `_mode_begin`, `_mode_fight`, `_mode_over` and
  `_mode_finish`. Best of X runs through it. After each fight but the last it saves `user://mode.json` with the
  fighters, stage, look, seed, `battle_rng`'s state and `RULES_VERSION`; a save from other rules is ignored. Headless
  runs use `mode_headless.json`. Checked: closing a Best of 7 after round 1 or 2 and resuming (`-- --resume`) gave the
  same result lines as playing it straight through, for 3 seeds.
- Between fights a standings box shows for 2 seconds: the classes, their wins and a pip per round.
- Fighter pool: page 3 of the character select screen (`select_step` 3), so it reuses the grid and the search box.
  `_pick_enemy()` draws from it. Saved, with the other settings, in `user://settings.json` (not in headless runs).
- Records page: every class's W L D and score, best first. Tab swaps battles and matches.
- Not done: the pool picker only feeds Free battle and Best of X for now. The later modes will pick N from it.

**Goal:** one place to choose a mode and its settings, and one engine that all later modes share.

### Title screen
- A new scene state, like `select_step` and `stagesel_on`.
- Entries: Free battle, Best of X, King of the Hill, Teams, Round robin, Bracket, Character select,
  Stage select, Records, Settings (speed, HP style, layout, seed).
- Build it when the second new mode lands, not before.

### Mode runner
- Generalize `_run_match()` into a runner that takes a list of fights.
- After each fight it saves its state to `user://`, so a mode can be resumed.
- A screen between rounds that shows standings, the bracket or teams, depending on the mode.

### Fighter pool picker
- Start from tags (`TAGS`, which can nest) or a search, add and remove in bulk, and pick N at random.
- Reuses the select screen's search box.
- Used by every mode below.

**Done when:** a mode can be started from the title screen, closed halfway, and resumed.

---

## Phase 4: King of the Hill

**Status: built, needs a look in a real window.** What was built:
- On the title: King of the Hill with 5, 10, 20, 50 or all fighters (from the pool). `-- --koth N` for tests.
- `_koth_start()` and `_koth_fight()` in `scenes.gd`, through the mode runner. The order is drawn once from the hill's
  seed, and every fight carries on the same `battle_rng` stream, so one seed replays the whole hill and a resumed hill
  goes on identically (checked).
- `first_striker` in `base.gd`, read by `_vantage_first()`: the champion opens from either side, unless only one fighter
  has Vantage. The rules comment above `_turn()` has a KING OF THE HILL paragraph. `sim.py` is unchanged.
- Decided here, since the notes don't say: **a draw keeps the champion** and sends the challenger out, and the reign
  neither grows nor ends. The first fight has no champion, so the usual rules pick who opens.
- Shown: KING and its win count beside the champion (above its card, or under its name in Shorts), KING OF THE HILL and
  FIGHT N/M in the header, a standings box between fights (king, reign, longest reign, next challenger, how many are
  left) and at the end. Records: a "koth" table of each class's longest reign, the records page's third table.
- Checked headless: two 10-fighter hills ran 9 fights each with no repeats, and the champion opened every fight except
  where only the challenger had Vantage.

The winner of a battle stays and the loser is replaced. Characters don't repeat.

- Settings: number of fights, or run until the pool is used up.
- The reigning winner attacks first by default, even from the foe side. Vantage still applies. This needs a
  "first striker" option in `_turn()` in `scenes.gd`, and the comment above it is the rules spec, so update it.
  Only change `tools/balance/sim.py` if you want balance numbers for this mode.
- HP resets between fights. That is what sets it apart from team mode 3.
- Show the streak, and keep the longest reign in the records.

**Done when:** a 10-fighter hill runs to the end with no repeats, and the champion always strikes first.

---

## Phase 5: Tournaments

**Status: built, needs a look in a real window.** What was built:
- Both tournaments on the title, through the mode runner (`_robin_start`/`_robin_fight`, `_bracket_start`/
  `_bracket_fight` in `scenes.gd`). Each fight is one `_play_pairing()`: a single battle or a Best of X, from **its own
  seed** (`_fight_seed`, from the tournament seed and the fight's place), on a stage rolled from the mode's stage list.
  So a resumed tournament goes on identically, and any fight replays alone.
- Round robin: 4 to 16 fighters, once or twice (sides swapped), circle-method order. 3 points a win, 1 a draw.
  Tiebreak as guessed below: head-to-head points, then wins; a tie for first that is still left plays sudden-death
  fights (decisive single battles, re-fought on a draw). Table and matchups grid after every fight.
- Bracket: 4 to 256 or the whole pool, standard seeded slots, byes to the top seeds. Seeding random, sim (from
  `data/sim_winrates.json`, which `tools/balance/export_winrates.py` makes from `analyze_out.txt`; the sim is not
  re-run) or the pool's order (seeding by hand: add fighters to the pool in seed order). A draw is fought again (up to 9
  times; then the better seed goes through). A short box after each fight, the bracket after each round: arrows pan
  and zoom it and hold it up until Enter. The better seed fights on the player side.
- Settings: TOURNEY FIGHTS (one battle or Best of 3/5/7), ROBIN MEETINGS, BRACKET SEEDS, MODE STAGES (as chosen, any,
  or a stage tag; also used by King of the Hill). Bulk include/exclude by tag was already there: search a tag on the
  pool page, then Shift+Enter or Ctrl+Enter. **Teams are left for phase 6.**
- Save, export, history: the tournament JSON holds its settings, fighters, and every fight's seed and result, plus
  `RULES_VERSION`. Resume from the title. X copies it (clipboard and `user://exports`), IMPORT reads it from the
  clipboard. Finished ones go to `user://archive`; the ARCHIVE page shows the table or bracket and replays any fight.
- Checked headless: a 16-fighter bracket closed in round 2 (`--stop-after 10`), resumed, finished, gave the same
  result lines as one played straight through, and replays (`--replay`) of 5 of its fights, the final included, gave
  the same winner. Also a 6-fighter bracket with byes, sim seeding and Best of 3, a 3-fighter double round robin, and a
  32-fighter bracket.

### Round robin
- The chosen fighters meet in every pairing, once or N times.
- Points for a win and a draw. A score table and a matchup table between rounds.
- **Tiebreak (the notes stop mid-sentence here, so this is a guess):** head-to-head, then most wins, then a
  sudden-death fight.

### Elimination bracket
- Single elimination for 4, 8, 16 up to 256, or the whole roster. Sizes that aren't a power of two get byes.
- Seeding: none (random), automatic from the sim results, or set by hand.
  - For automatic seeding, export win rates from `tools/balance/analyze_out.txt` to a data file the game can read.
  - Don't re-run `sim.py` for this. Use the existing results.
- A bracket screen between rounds. Big brackets need panning or zooming.

### Settings (both)
- Rounds per fight (Best of X), single fighters or teams, the pool, and the stage rule
  (fixed, random, or by tag).
- Bulk include and exclude by tag in the pool picker.

### Save, export, history
- A tournament is plain JSON: its settings, its fighters, and the seed and result of each fight.
- Resume from the title screen. Export and import the file.
- Keep an archive of finished tournaments, with the bracket, the stats, and a replay of any fight from its seed.
- Store a rules version with each one, since a seed only replays under the same rules.

**Done when:** a 16-fighter bracket can be closed at round 2, resumed, finished, and any fight from it replayed
with the same winner.

---

## Phase 6: Team battles

Teams of 2, 3, 4 or 5, built by hand, at random, or by tag. A team view before and between rounds.

| Mode | Rule |
|---|---|
| 1 | Slot 1 fights slot 1, then slot 2 and so on. Most wins takes it. Team 1 goes first, or the team that lost the last round. |
| 2 | Winner stays and fights the other team's next fighter, who attacks first. Ends when a team runs out. Built on phase 4. |
| 3 | As mode 2, but the winner isn't healed between fights. |

- Mode 3 needs a fighter's HP, and maybe lasting effects like poison, carried across the scene reload in
  `static var`s. Decide which effects carry over.
- **Debris** (modes 2 and 3): things from earlier fights stay on the stage, such as skeleton bones or petrified
  fighters. A static list of kind, position and look that the stage draws, with each death or petrify animation adding
  an entry. Do this last, as polish.

**Done when:** a 3v3 plays through in all three modes and the team view is correct between fights.

---

## Rules for every phase

- Anything that must survive a scene reload goes in a `static var`. Anything that must survive closing the game goes
  in `user://` as JSON.
- On-screen text only uses A-Z, 0-9, space and `- : / ! . '`.
- Names must be unique across the whole inheritance chain. New functions get a `##` comment.
- A rule change in `scenes.gd` also goes in the comment above `_turn()`, and in `sim.py` if balance matters.
- After changing any `.gd` file, run `godot --headless --path . --quit-after 600` and look for `SCRIPT ERROR`.
  Headless draws nothing, so also check in a real window.
