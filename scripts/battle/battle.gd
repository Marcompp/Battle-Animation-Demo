extends "res://scripts/battle/title.gd"
## Entry point attached to main.tscn: setup, input and the frame loop.
## The code is layered, each file extending the one before:
##   base -> looks -> stages -> effects -> animations -> crits -> scenes -> ui -> roster -> select -> title -> battle



var paused := false
var records_reset_at := -100.0  # when (in t) Ctrl+Delete was first pressed; a second press soon after clears the records


func _ready() -> void:
	_load_settings()
	RenderingServer.set_default_clear_color(Color(0.04, 0.04, 0.08))
	Engine.time_scale = SPEEDS[game_speed]
	rng.randomize()
	battle_rng.randomize()  # the demo scenes that roll a "mix" pick; random battles reseed it from battle_seed
	if not select_booted:
		# `-- --seed N` replays that random battle (and turns random battles on)
		var args := OS.get_cmdline_user_args()
		# the title screen opens a normal launch; any command-line option skips it, unless one is `--title`
		title_on = (args.is_empty() and DisplayServer.get_name() != "headless") or "--title" in args
		# `-- --match N`: Best of N (3, 5 or 7) random battles
		var mi := args.find("--match")
		if mi >= 0 and mi + 1 < args.size() and int(args[mi + 1]) in MATCH_LENS:
			match_len = int(args[mi + 1])
			random_override = 1
		# `-- --koth N`: a King of the Hill of N fighters (0 = everyone)
		var ki := args.find("--koth")
		if ki >= 0 and ki + 1 < args.size():
			next_mode = {"kind": "koth", "size": int(args[ki + 1])}
			random_override = 1
		# `-- --robin N` / `-- --bracket N`: a tournament of N fighters; `--tlen 3` makes its fights Best of 3,
		# `--legs 2` meets every pairing twice, `--seeding sim` (or pool) seeds a bracket
		for kind in ["robin", "bracket"]:
			var ti := args.find("--" + kind)
			if ti >= 0 and ti + 1 < args.size():
				next_mode = _tourney_mode(kind, int(args[ti + 1]))
				random_override = 1
				var li := args.find("--tlen")
				if li >= 0 and li + 1 < args.size():
					next_mode["len"] = int(args[li + 1])
				var gi := args.find("--legs")
				if gi >= 0 and gi + 1 < args.size():
					next_mode["legs"] = int(args[gi + 1])
				var si2 := args.find("--seeding")
				if si2 >= 0 and si2 + 1 < args.size():
					next_mode["seeding"] = args[si2 + 1]
		# `-- --replay FILE N`: fight N (from 0) of an archived tournament again
		var ri := args.find("--replay")
		if ri >= 0 and ri + 2 < args.size():
			var got = JSON.parse_string(FileAccess.get_file_as_string(args[ri + 1]))
			if got is Dictionary:
				var fights := _tourney_fights(got)
				if int(args[ri + 2]) < fights.size():
					next_mode = fights[int(args[ri + 2])]
					random_override = 1
		if "--resume" in args:
			# `-- --resume`: pick up the saved mode, as the title's RESUME does
			next_mode = _mode_load()
			if not next_mode.is_empty():
				random_override = 1
				match_len = int(next_mode.get("len", 0))
		if "--shorts" in args:
			shorts = true
		var si := args.find("--speed")
		if si >= 0 and si + 1 < args.size():
			game_speed = maxi(0, SPEED_NAMES.find(args[si + 1].to_upper()))  # `-- --speed slow` or `fast`
			Engine.time_scale = SPEEDS[game_speed]
		for i in args.size():
			if args[i].begins_with("--seed="):
				battle_seed = int(args[i].get_slice("=", 1))
			elif args[i] == "--seed" and i + 1 < args.size():
				battle_seed = int(args[i + 1])
			else:
				continue
			replay_seed = true
			random_override = 1
	# the whole cast exists twice: facing right on the foe side, facing left
	# on the player side, so any class can fight any class (mirrors too)
	foes = _roster(80.0, 1)
	allies = _roster(176.0, -1)
	enemy = foes["sword"]
	player = allies["hero"]
	if OS.is_debug_build():
		_check_lists()
	# the select screen: C opens it from a battle, and so does launching with `-- --select`
	if not select_booted and "--select" in OS.get_cmdline_user_args():
		select_step = 1
	if not select_booted and "--stages" in OS.get_cmdline_user_args():
		stagesel_on = true
	if not select_booted and "--pool" in OS.get_cmdline_user_args():
		select_step = 3  # the fighter pool page
		select_return = "title"
	if not select_booted and "--records" in OS.get_cmdline_user_args():
		title_on = true
		title_page = "records"
	var ai := OS.get_cmdline_user_args().find("--archive")
	if not select_booted and ai >= 0:
		# `-- --archive`: the archive page; `-- --archive FILE`: that tournament on it
		title_on = true
		title_page = "archive"
		if ai + 1 < OS.get_cmdline_user_args().size():
			archive_file = OS.get_cmdline_user_args()[ai + 1]
			title_page = "archive_view"
	var first_boot := not select_booted
	select_booted = true
	_apply_layout(first_boot and shorts)
	add_child(fx_layer)
	add_child(ui_layer)
	fx_layer.draw.connect(_draw_fx)
	if title_on:
		ui_layer.draw.connect(_draw_title)
	else:
		ui_layer.draw.connect(_draw_select if select_step > 0 else (_draw_stagesel if stagesel_on else _draw_ui))
	_build_looks()
	_build_fg()
	if title_on:
		_title_open()
	elif select_step > 0:
		_select_open()
	elif stagesel_on:
		_stagesel_open()
	else:
		_main()


## CLASSES and STAGE_MODES are the master lists. The inspector dropdowns
## (@export_enum) have to be written out by hand, and the roster and
## STAGE_NAMES list the same ids, so stop here if any of them falls out of step.
func _check_lists() -> void:
	var class_modes := ",".join(CLASS_MODES)
	var stage_modes := ",".join(STAGE_MODES)
	for p in get_property_list():
		if p.name in ["enemy_class", "player_class"]:
			assert(p.hint_string == class_modes, p.name + "'s @export_enum must list CLASS_MODES (CLASSES + \"mix\") in order")
		elif p.name == "stage_choice":
			assert(p.hint_string == stage_modes, "stage_choice's @export_enum must list STAGE_MODES in order")
	var cast := foes.keys()
	var want := CLASSES.duplicate()
	cast.sort()
	want.sort()
	assert(cast == want, "_roster() must build exactly the fighters in CLASSES")
	var titled := CLASS_TITLES.keys()
	titled.sort()
	assert(titled == want, "CLASS_TITLES must name exactly the classes in CLASSES")
	for id: String in CRITS:
		assert(id in CLASSES, "CRITS names an unknown class: " + id)
		for key in ["far", "close", "melee", "ranged", "close_in", "dodge", "silencer"]:
			if CRITS[id].has(key) or key in ["far", "close"]:
				assert(has_method(CRITS[id].get(key, "")), "CRITS names a missing " + key + " animation for " + id)
		assert(CRITS[id].has("far_title") and CRITS[id].has("close_title"), "CRITS needs both titles for " + id)
	var names := STAGE_NAMES.keys()
	var stages := STAGE_MODES.duplicate()
	names.sort()
	stages.sort()
	assert(names == stages, "STAGE_NAMES must name exactly the stages in STAGE_MODES (and \"mix\")")
	for k: String in SKILL_COLORS:
		assert(SKILL_INFO.has(k), "SKILL_INFO (ui.gd) needs a line for the skill " + k)
		assert(SKILL_INFO[k].length() <= 31, "SKILL_INFO line is too long for the select panel: " + k)
	for tag: String in TAGS:
		for id: String in TAGS[tag]:
			assert(id in CLASSES, "TAGS (select.gd) names an unknown class: " + id)
	for tag: String in STAGE_TAGS:
		for id: String in STAGE_TAGS[tag]:
			assert(id in STAGE_MODES, "STAGE_TAGS (select.gd) names an unknown stage: " + id)
	for st: String in STAGE_LOOKS:
		assert(st in STAGE_MODES, "STAGE_LOOKS names an unknown stage: " + st)
		for l: String in STAGE_LOOKS[st]["looks"]:
			assert(LOOKS.has(l), "STAGE_LOOKS gives " + st + " an unknown look: " + l)


func _unhandled_input(e: InputEvent) -> void:
	if title_on:
		_title_input(e)
		return
	if select_step > 0:
		_select_input(e)
		return
	if stagesel_on:
		_stagesel_input(e)
		return
	if e is InputEventKey and e.pressed and not standings.is_empty():
		# over a mode's standings: Enter goes on, and the arrows pan a bracket (and hold it up until Enter)
		if e.keycode in [KEY_ENTER, KEY_KP_ENTER]:
			standings_go = true
			return
		if standings["kind"] == "bracket" and _bracket_pan(standings, e.keycode):
			standings_hold = true
			return
	if e is InputEventKey and e.pressed and not e.echo:
		var k: int = e.keycode
		# Shift + a cycling key steps backward
		var dir := -1 if e.shift_pressed else 1
		if k >= KEY_1 and k <= KEY_9:
			random_override = 0
			start_with = SCENES[k - KEY_1]
			if k == KEY_9 and not random_only:
				# 9 again steps through the skill demos (SCENES from "skills" on)
				var skill_scenes: Array = SCENES.slice(SCENES.find("skills"))
				start_with = _cycle(skill_scenes, current, dir)
			get_tree().reload_current_scene()
		elif k == KEY_0:
			random_override = 0 if random_only else 1
			get_tree().reload_current_scene()
		elif k == KEY_E:
			var cur: String = enemy_override if enemy_override != "" else enemy_class
			enemy_override = _cycle(CLASS_MODES, cur, dir)
			start_with = current
			get_tree().reload_current_scene()
		elif k == KEY_P:
			var cur: String = player_override if player_override != "" else player_class
			player_override = _cycle(CLASS_MODES, cur, dir)
			start_with = current
			get_tree().reload_current_scene()
		elif k == KEY_B:
			var cur: String = _stage_mode()
			stage_override = _cycle(STAGE_MODES, cur, dir)
			start_with = current
			get_tree().reload_current_scene()
		elif k == KEY_M:
			# Best of X: off / 3 / 5 / 7 rounds (random battles only, so this turns them on)
			match_len = MATCH_LENS[posmod(MATCH_LENS.find(match_len) + dir, MATCH_LENS.size())]
			random_override = 1
			get_tree().reload_current_scene()
		elif k == KEY_V:
			_cycle_look(dir)
		elif k == KEY_S:
			# the stage select screen (select.gd)
			select_return = current
			stagesel_on = true
			get_tree().reload_current_scene()
		elif k == KEY_C:
			# the character select screen (select.gd): a scene reload brings it up
			select_return = current
			select_step = 1
			get_tree().reload_current_scene()
		elif k == KEY_R:
			# R replays this exact battle (same seed); Shift+R starts a fresh one
			replay_seed = current == "random" and not e.shift_pressed
			start_with = current
			get_tree().reload_current_scene()
		elif k == KEY_G:
			# the seed of this random battle: shown, and copied to the clipboard
			sfx("click")
			DisplayServer.clipboard_set(str(battle_seed))
			if not paused:
				banner = "SEED %d" % battle_seed
				banner_t = 1.5
		elif k == KEY_H:
			hp_style = posmod(hp_style + dir, HP_STYLES.size())
			_save_settings()
			sfx("click")
			banner = "HP BAR %d HP / %dPX" % HP_STYLES[hp_style]
			banner_t = 1.2
		elif (k == KEY_ENTER or k == KEY_KP_ENTER) and in_fight:
			# skip to the end of this battle (Shift: of the whole Best of X match)
			var kind := 2 if e.shift_pressed and match_on else 1
			if skipping < kind:
				_start_skip(kind)
		elif k == KEY_ESCAPE:
			# back to the title (a mode left halfway stays saved, for RESUME)
			skipping = 0
			title_on = true
			title_page = ""
			get_tree().reload_current_scene()
		elif k == KEY_L:
			# the tall phone layout for Shorts, and back
			shorts = not shorts
			_apply_layout(true)
			_save_settings()
			sfx("click")
		elif k == KEY_T:
			header_hidden = not header_hidden
			sfx("click")
		elif k == KEY_DELETE and e.ctrl_pressed:
			# twice within 2 seconds: forget every random-battle record
			if t - records_reset_at < 2.0:
				_clear_records()
				records_reset_at = -100.0
				banner = "RECORDS CLEARED"
			else:
				records_reset_at = t
				banner = "CTRL DEL AGAIN\nCLEARS ALL RECORDS"
			sfx("click")
			banner_t = 1.8
		elif k == KEY_TAB:
			game_speed = posmod(game_speed + dir, SPEEDS.size())
			_save_settings()
			if not paused:
				Engine.time_scale = _time_scale()
		elif k == KEY_SPACE:
			# pausing freezes time itself (delta becomes 0), so every timer,
			# tween and animation stops while input keeps working
			paused = not paused
			if paused:
				Engine.time_scale = 0.0
				banner = "PAUSED"
				banner_t = 1.0e9
			else:
				Engine.time_scale = _time_scale()
				banner_t = 0.0


## Size the screen for the layout: 256x455 in Shorts mode (battles only; the select screens keep
## 256x224), else 256x224. With resize_window the window also takes the biggest whole-number
## scale that fits the monitor (as it does whenever the size changes).
func _apply_layout(resize_window: bool) -> void:
	var tall := _is_tall()
	var size := Vector2i(W, SHORTS_H if tall else H)
	var win := get_window()
	resize_window = resize_window or win.content_scale_size != size  # (also coming back from a select screen)
	win.content_scale_size = size
	if resize_window and DisplayServer.get_name() != "headless":
		var room := DisplayServer.screen_get_usable_rect(win.current_screen).size - Vector2i(16, 64)
		var sc := maxi(1, mini(mini(room.x / size.x, room.y / size.y), 4))
		win.size = size * sc
		win.move_to_center()


## The tall Shorts frame is up: Shorts layout, in a battle (not the title or a select screen).
func _is_tall() -> bool:
	return shorts and select_step == 0 and not stagesel_on and not title_on


## V: step through the looks this stage has, live. With a "mix" stage the list
## ends in "auto", which goes back to rolling a look for each battle.
func _cycle_look(dir: int) -> void:
	sfx("click")
	var all := _looks_of(stage)
	var said: String = STAGE_NAMES[stage]
	if all.size() == 1:
		said += "\nHAS ONE LOOK"
	else:
		var cur := look
		if _stage_mode() == "mix":
			all.append("auto")
			if look_override == "auto":
				cur = "auto"
		look_override = _cycle(all, cur, dir)
		if look_override != "auto":
			_set_look(look_override)
		# "auto" on a random stage rolls the look each battle: say so, and what it is this time
		said += "\n" + ("MIX - " + look.to_upper() if _look_rolls() else look_override.to_upper())
	if not paused:
		banner = said
		banner_t = 1.2


## Step through a list by dir (+1 forward, -1 back), wrapping at both ends.
## An unknown cur starts at the first entry forward, or the last backward.
func _cycle(list: Array, cur: String, dir: int) -> String:
	var i := list.find(cur)
	if i < 0:
		i = -1 if dir > 0 else 0
	return list[posmod(i + dir, list.size())]


func _process(delta: float) -> void:
	t += delta
	flash = maxf(0.0, flash - delta * 3.5)
	shake = maxf(0.0, shake - delta * 20.0)
	position = Vector2(rng.randf_range(-shake, shake), rng.randf_range(-shake, shake)).round() if shake > 0.3 else Vector2.ZERO
	if _is_tall():
		position.y += SHORTS_TOP  # the fight keeps its own coordinates, moved down into the tall frame
	banner_t = maxf(0.0, banner_t - delta)
	_update_fx(delta)
	# a skipped battle's huge steps could fling stage scenery about, and it is hidden anyway
	_update_stage(minf(delta, 0.05) if skipping > 0 else delta)
	_update_look()
	queue_redraw()
	fx_layer.queue_redraw()
	ui_layer.queue_redraw()
	# Many animations step once per tick (await wait(1)), which a higher
	# time_scale alone would not hurry, so tick more than once a frame when fast
	var steps := maxi(1, ceili(Engine.time_scale))
	tick_dt = delta / steps
	for i in steps:
		tick.emit()
