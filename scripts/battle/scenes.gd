extends "res://scripts/battle/crits.gd"
## Scene scripts and the battle rules: turns, hit/crit rolls, skill procs.



func _main() -> void:
	if random_override != -1:
		random_only = random_override == 1
	elif "--random" in OS.get_cmdline_user_args():
		random_only = true
	if random_only:
		if not next_mode.is_empty():
			var m := next_mode
			next_mode = {}
			await _run_mode(m)
			if "--once" in OS.get_cmdline_user_args():
				get_tree().quit()
				return
			if m["kind"] != "bestof":
				title_on = true  # a mode that is not a match goes back to the title when it ends
				if m["kind"] == "replay" and m.get("back", "") != "":
					title_page = "archive_view"  # a replay goes back to its tournament
				get_tree().reload_current_scene()
				return
		while true:
			if match_len > 0:
				await _run_match()
			else:
				await run_scene("random")
			if "--once" in OS.get_cmdline_user_args():
				get_tree().quit()  # `-- --once`: one battle (or Best of X match), then quit (tools/record_short.py)
				return
	var idx := 0
	if start_with != "":
		idx = SCENES.find(start_with)
		start_with = ""
	while true:
		await run_scene(SCENES[idx])
		idx = (idx + 1) % SCENES.size()


func _enemy_mode() -> String:
	return enemy_override if enemy_override != "" else enemy_class


func _player_mode() -> String:
	return player_override if player_override != "" else player_class


func _stage_mode() -> String:
	return stage_override if stage_override != "" else stage_choice


## True when the look is rolled each battle: "auto" on a random ("mix") stage.
func _look_rolls() -> bool:
	return _look_mode() == "auto" and _stage_mode() == "mix"


func _pick_stage() -> void:
	if match_keep:
		return  # a match's later rounds stay on its stage and look
	_roll_stage()


## The stage and look for a battle: the chosen ones, or rolled (battle_rng) where they are "mix".
## stages, if not empty, is the list to roll from instead (a mode's stage rule, see stage_rule).
func _roll_stage(stages: Array = []) -> void:
	if not stages.is_empty():
		stage = stages[battle_rng.randi_range(0, stages.size() - 1)]
		_pick_look(true)
		return
	stage = _stage_mode()
	if stage == "mix":
		stage = STAGE_MODES[battle_rng.randi_range(0, STAGE_MODES.size() - 2)]
	_pick_look(_stage_mode() == "mix")


func _pick_enemy() -> void:
	# anyone who Mimicked someone last battle goes back to their own shape first
	for f: Fighter in foes.values() + allies.values():
		f.unmimic()
	if not match_keep:  # a match's later rounds keep its two fighters
		var mode := _enemy_mode()
		var cast := _pool_ids()
		if mode == "mix":
			mode = cast[battle_rng.randi_range(0, cast.size() - 1)]
		enemy = foes[mode]
		for f in foes.values():
			f.visible = f == enemy
		mode = _player_mode()
		if mode == "mix":
			mode = cast[battle_rng.randi_range(0, cast.size() - 1)]
		player = allies[mode]
		for f in allies.values():
			f.visible = f == player
	# mirror match: the foe's copy wears alternate colors so the two read apart
	if not enemy.has_meta("base_pal"):
		enemy.set_meta("base_pal", enemy.pal.duplicate())
	enemy.pal = enemy.get_meta("base_pal").duplicate()
	if enemy.display_name == player.display_name:
		enemy.pal = _alt_colors(enemy.pal)


## Who a random pick of fighter can land on: the fighter pool, in roster order, or the whole cast if it is empty.
func _pool_ids() -> Array:
	var out: Array = []
	for id: String in CLASSES:
		if id in fighter_pool:
			out.append(id)
	return out if not out.is_empty() else CLASSES


func reset() -> void:
	for f in [player, enemy]:
		f.hp = f.max_hp
		f.shown_hp = f.max_hp
		f.alpha = 1.0
		f.position = Vector2(f.home_x, GROUND)
		f.facing = f.home_facing
		f.trail = false
		f.ghosts.clear()
		f.clones.clear()
		f.parrot_away = false
		f.musket_away = false
		f.modulate = Color.WHITE
		f.spy_cloak = true
		if f.musketeer:
			f.cape = true
		f.stance = "neutral"
		f.reacting = false
		f.shielded = false
		f.shield_skill = ""
		f.parried = false
		f.warded = false
		f.phased = false
		f.gritted = false
		f.dreaded = false
		f.zenned = false
		f.dominating = false
		f.miracled = false
		f.endured = false
		f.hits_landed = 0
		f.disarmed = false
		f.hexed = false
		f.spited = false
		f.focused = false
		f.hyped = false
		f.dulled = false
		f.surged = false
		f.skill_row = []
		f.grayed = {}
		f.frozen = false
		f.disarm_t = 0.0
		f.hex_t = 0.0
		f.hype_t = 0.0
		f.ice = 0.0
		f.riposted = false
		f.lance_broken = false
		f.stone = 0.0
		f.skills = f.base_skills.duplicate()
		f.set_pose("idle")
		if not f.spells.is_empty():
			f.spell_i = 0
			if not (f.banshee or f.slimegirl or f.necromancer or f.siren):
				f.weapon = _spell_label(f, String(f.spells[0]))
	dim = 0.0
	active = null
	cancelled.clear()
	fx.clear()


## A scene is ONE continuous battle: attack -> counter -> follow-up, each
## blow chaining from wherever the units ended up. Nobody walks home.
func run_scene(sc: String) -> void:
	current = sc
	battle_result = ""
	in_fight = true
	if skipping == 0 and "--skip" in OS.get_cmdline_user_args():
		_start_skip(1)  # `-- --skip`: every battle runs skipped (headless tests)
	var seeded: bool = sc == "random" and not match_keep  # a Best of X match is seeded once, at round 1
	if seeded:
		_seed_battle()
	_pick_enemy()
	if sc == "skills7" and not enemy.weapon_type in ["tome", "magitek"]:
		# Ward only answers magic: the mage steps in for this demo
		enemy.visible = false
		enemy = foes["mage"]
		enemy.visible = true
	_pick_stage()
	if seeded:
		# the fight's own stream, the same whether the picks above rolled (mix) or not
		battle_rng.seed = hash("fight %d" % battle_seed)
	reset()
	if sc == "ranged" or enemy.weapon_type in ["bow", "magitek"] or player.weapon_type in ["bow", "magitek"]:
		# bows and magitek guns only fight at range, so these battles start far apart
		enemy.position.x = 56.0
		player.position.x = 200.0
	caption = "0 RANDOM BATTLES ONLY" if random_only else TITLES[sc]
	if run_mode.get("kind", "") == "koth":
		caption = "KING OF THE HILL - FIGHT %d/%d" % [int(run_mode["done"]) + 1, int(run_mode["fights"])]
	elif run_mode.get("kind", "") in ["robin", "bracket"]:
		caption = _tourney_caption(run_mode)
	if match_on:
		caption = "BEST OF %d - %s" % [match_len, "SUDDEN DEATH" if match_round > match_len else "ROUND %d" % match_round]
	await _tween_fade(0.0, 20)
	await wait(30)
	if match_on:
		await _round_intro()
	var plan: Array = []
	match sc:
		"chain":
			plan = [[player, enemy, "melee", "hit"], [enemy, player, "melee", "hit"], [player, enemy, "melee", "hit"]]
		"dodge":
			plan = [[player, enemy, "melee", "miss"], [enemy, player, "melee", "hit"], [player, enemy, "melee", "hit"]]
		"crit":
			plan = [[player, enemy, "melee", "hit"], [enemy, player, "melee", "miss"], [player, enemy, "melee", "crit"]]
		"counter":
			plan = [[enemy, player, "melee", "hit"], [player, enemy, "melee", "crit"], [enemy, player, "melee", "hit"]]
		"ranged":
			if enemy.weapon_type in ["axe", "spear", "bow", "tome", "dagger", "whip", "flail", "magitek"]:
				# these can answer at range (hand axe / javelin / bow / knives /
				# a whip or flail chain stretched out across the field);
				# swords (no wind blade) and staves cannot counter
				plan = [[player, enemy, "ranged", "hit"], [enemy, player, "ranged", "hit"], [player, enemy, "ranged", "miss"]]
			else:
				plan = [[player, enemy, "ranged", "hit"], [player, enemy, "ranged", "miss"]]
		"aftercut":
			# after the cross cut Corin stands behind Vorn facing away: Vorn
			# turns to hit back, then Corin turns when his turn comes around
			plan = [[enemy, player, "melee", "hit"], [player, enemy, "melee", "crit"],
				[enemy, player, "melee", "hit"], [player, enemy, "melee", "miss"],
				[enemy, player, "melee", "hit"], [player, enemy, "melee", "hit"]]
		"again":
			# the foe dodges both of the player's strikes in a row (dodge 1, then dodge 2)
			plan = [[player, enemy, "melee", "miss", {"again": "miss"}],
				[enemy, player, "melee", "hit", {"again": "hit"}],
				[player, enemy, "melee", "hit"]]
		"skills":
			plan = [[enemy, player, "melee", "hit", {"skill": "luna"}],
				[player, enemy, "melee", "hit", {"skill": "sol"}],
				[enemy, player, "melee", "hit"],
				[player, enemy, "melee", "hit", {"skill": "astra", "astra": ["hit", "miss", "hit", "hit", "hit"]}]]
		"skills2":
			# Corin starts wounded and carries Wrath + Grudge for this demo;
			# the foe carries Aegis (only, so the panel stays readable)
			player.skills = {"wrath": 0, "grudge": 20}
			if not enemy.skills.has("aegis"):
				enemy.skills = {"aegis": 20}
			player.hp = 15
			player.shown_hp = 15
			plan = [[player, enemy, "melee", "hit", {"aegis": true}],
				[enemy, player, "melee", "hit"],
				[player, enemy, "melee", "hit", {"skill": "grudge"}],
				[enemy, player, "melee", "miss"],
				[player, enemy, "melee", "hit", {"skill": "wrath"}]]
		"skills3":
			# Corin carries Parry + Miracle and starts low enough that a
			# critical would kill: Parry halves a hit, then Miracle holds on
			player.skills = {"parry": 20, "miracle": 30}
			player.hp = mini(player.max_hp, maxi(4, _hit_dmg(enemy, player) * 2))
			player.shown_hp = player.hp
			plan = [[enemy, player, "melee", "hit", {"parry": true}],
				[player, enemy, "melee", "hit"],
				[enemy, player, "melee", "crit", {"miracle": true}],
				[player, enemy, "melee", "hit"]]
		"skills4":
			# Silencer: the player trades two blows, then the third one is
			# simply fatal (the assassin, Shae, carries it as a signature)
			if not player.skills.has("silencer"):
				player.skills = {"silencer": 15}
			plan = [[player, enemy, "melee", "hit"],
				[enemy, player, "melee", "hit"],
				[player, enemy, "melee", "hit", {"skill": "silencer"}]]
		"skills5":
			# Corin carries Ignis + Triforce, the foe Leech + Bane: Ignis opens,
			# Leech drinks some back, Bane drops Corin to 1 HP, and Triforce answers
			player.skills = {"ignis": 15, "triforce": 12}
			enemy.skills = {"leech": 0, "bane": 8}
			plan = [[player, enemy, "melee", "hit", {"skill": "ignis"}],
				[enemy, player, "melee", "hit", {"skill": "leech"}],
				[player, enemy, "melee", "hit"],
				[enemy, player, "melee", "hit", {"skill": "bane"}],
				[player, enemy, "melee", "hit", {"skill": "triforce", "triforce": ["hit", "hit", "hit"]}]]
		"skills7":
			# Ward (the inquisitor's signature): magic does half damage. The
			# mage's spells, even a critical, are halved; a blade is not
			if not player.skills.has("ward"):
				player.skills = {"ward": 0}
			plan = [[enemy, player, "melee", "hit"],
				[player, enemy, "melee", "hit"],
				[enemy, player, "melee", "crit"],
				[player, enemy, "melee", "hit"]]
		"skills6":
			# Corin starts at half HP with Resolve + Cancel: Resolve slips the
			# first blow, a Cancel hit then seals the foe's next attack, and
			# the last blow shows Resolve is a chance, not a wall
			player.skills = {"resolve": 0, "cancel": 20}
			player.hp = player.max_hp / 2
			player.shown_hp = player.hp
			plan = [[enemy, player, "melee", "hit", {"resolve": true}],
				[player, enemy, "melee", "hit", {"cancel": true}],
				[enemy, player, "melee", "hit"],
				[player, enemy, "melee", "hit"],
				[enemy, player, "melee", "hit"]]
		"skills8":
			# Corin carries Sever + Meteor, the foe Grace + Deadeye: Grace slips
			# Corin's opener at full HP, Deadeye turns a miss into a hit, Sever
			# halves the foe's HP, and a Meteor critical finishes
			player.skills = {"sever": 15, "meteor": 10}
			enemy.skills = {"grace": 0, "deadeye": 15}
			plan = [[player, enemy, "melee", "hit", {"grace": true}],
				[enemy, player, "melee", "miss", {"deadeye": true}],
				[player, enemy, "melee", "hit", {"skill": "sever"}],
				[enemy, player, "melee", "hit"],
				[player, enemy, "melee", "crit", {"skill": "meteor"}]]
		"skills9":
			# Corin starts at half HP with Lock-In + Eclipse, the foe has
			# Counter: Lock-In turns a miss into a hit, Counter throws that
			# damage back, then Eclipse lands
			player.skills = {"lock-in": 0, "eclipse": 6}
			enemy.skills = {"counter": 15}
			player.hp = player.max_hp / 2
			player.shown_hp = player.hp
			plan = [[player, enemy, "melee", "miss", {"lock-in": true, "counter": true}],
				[enemy, player, "melee", "miss"],
				[player, enemy, "melee", "hit", {"skill": "eclipse"}]]
		"skills10":
			# Corin carries Endure + Sidestep, the foe Veteran + Eclipse: an
			# Eclipse critical that would kill Corin from full HP is Endured,
			# Veteran turns Corin's critical into a plain hit, and Sidestep
			# slips the follow-up at 1 HP
			player.skills = {"endure": 0, "sidestep": 12}
			enemy.skills = {"veteran": 0, "eclipse": 6}
			plan = [[enemy, player, "melee", "crit", {"skill": "eclipse"}],
				[player, enemy, "melee", "crit", {"veteran": true}],
				[enemy, player, "melee", "hit", {"sidestep": true}],
				[player, enemy, "melee", "hit"]]
		"skills11":
			# Corin carries All-Out + Perfection (both need full HP), the foe
			# Favor + Luna: All-Out makes a critical, Perfection saves a miss,
			# and the foe, below half HP, gets Luna through Favor
			player.skills = {"all-out": 0, "perfection": 0}
			enemy.skills = {"favor": 0, "luna": 12}
			plan = [[player, enemy, "melee", "hit", {"all-out": true}],
				[enemy, player, "melee", "miss"],
				[player, enemy, "melee", "miss", {"perfection": true}],
				[enemy, player, "melee", "hit", {"skill": "luna", "favor": true}]]
		"skills12":
			# Corin carries Bravado + Topple + Echo: at full HP Bravado gets
			# Topple through (the max-HP gap, against a bigger foe),
			# then Echo's aftershocks follow his hits
			player.skills = {"bravado": 0, "topple": 15, "echo": 0}
			plan = [[player, enemy, "melee", "hit", {"skill": "topple", "bravado": true}],
				[enemy, player, "melee", "hit"],
				[player, enemy, "melee", "hit", {"echo": true}],
				[enemy, player, "melee", "miss"],
				[player, enemy, "melee", "hit", {"echo": true}]]
		"skills13":
			# Corin carries Headshot + Pursuit + Bloodthirst: a Headshot
			# critical opens, then with the foe at half HP or less Pursuit
			# saves a miss and Bloodthirst turns a hit into a critical
			player.skills = {"headshot": 6, "pursuit": 0, "bloodthirst": 0}
			plan = [[player, enemy, "melee", "hit", {"headshot": true}],
				[enemy, player, "melee", "hit"],
				[player, enemy, "melee", "miss", {"pursuit": true}],
				[enemy, player, "melee", "miss"],
				[player, enemy, "melee", "hit", {"bloodthirst": true}]]
		"skills14":
			# Corin starts at half HP with Grit + Desperado + Aether: Grit
			# halves the foe's blow, Desperado adds half to Corin's, and Aether
			# lands a Sol strike and then a Luna strike
			player.skills = {"grit": 0, "desperado": 0, "aether": 10}
			player.hp = player.max_hp / 2
			player.shown_hp = player.hp
			plan = [[enemy, player, "melee", "hit"],
				[player, enemy, "melee", "hit"],
				[enemy, player, "melee", "miss"],
				[player, enemy, "melee", "hit", {"skill": "aether", "aether": ["hit", "hit"]}]]
		"skills15":
			# Corin carries Momentum, the foe Rally: each hit Corin lands adds
			# +2 to the next, and the foe heals a quarter of every hit it survives
			player.skills = {"momentum": 0}
			enemy.skills = {"rally": 0}
			plan = [[player, enemy, "melee", "hit", {"momentum": true, "rally": true}],
				[enemy, player, "melee", "hit"],
				[player, enemy, "melee", "hit", {"momentum": true, "rally": true}],
				[enemy, player, "melee", "miss"],
				[player, enemy, "melee", "hit", {"momentum": true, "rally": true}]]
		"skills16":
			# Petrify (the gorgon's signature): two blows traded, then the
			# third turns the foe to stone where they stand
			if not player.skills.has("petrify"):
				player.skills = {"petrify": 10}
			plan = [[player, enemy, "melee", "hit"],
				[enemy, player, "melee", "hit"],
				[player, enemy, "melee", "hit", {"skill": "petrify"}]]
		"skills17":
			# Corin carries Terra + Reversal, the foe Absorb + Reflect: Terra
			# opens at full HP, Absorb drinks a blow, Reflect throws one back,
			# then Reversal turns the foe's strength on them
			player.skills = {"terra": 15, "reversal": 15}
			enemy.skills = {"absorb": 12, "reflect": 12}
			plan = [[player, enemy, "melee", "hit", {"skill": "terra"}],
				[enemy, player, "melee", "hit"],
				[player, enemy, "melee", "hit", {"absorb": true}],
				[enemy, player, "melee", "miss"],
				[player, enemy, "melee", "hit", {"reflect": true}],
				[enemy, player, "melee", "miss"],
				[player, enemy, "melee", "hit", {"skill": "reversal"}]]
		"skills18":
			# the foe has Vantage and opens; Corin answers with Disarm (the
			# foe's next blow lands at half) and then Hex (the next one misses)
			player.skills = {"disarm": 15, "hex": 15}
			enemy.skills = {"vantage": 0}
			await _skill_proc(enemy, "vantage")
			plan = [[enemy, player, "melee", "hit"],
				[player, enemy, "melee", "hit", {"disarm": true}],
				[enemy, player, "melee", "hit"],
				[player, enemy, "melee", "hit", {"hex": true}],
				[enemy, player, "melee", "miss"],
				[player, enemy, "melee", "hit"]]
		"skills19":
			# Corin carries Impact + Dread (both need full HP): Impact adds half
			# to his opener and Dread halves the foe's answer. Then both are
			# spent, and the same two blows land plain
			player.skills = {"impact": 0, "dread": 0}
			plan = [[player, enemy, "melee", "hit"],
				[enemy, player, "melee", "hit"],
				[player, enemy, "melee", "hit"],
				[enemy, player, "melee", "hit"]]
		"skills20":
			# Corin starts at half HP with Equality + Karma: the foe's blow
			# leaves him low, Equality evens out the two HPs, then Karma adds
			# all the HP he is missing
			player.skills = {"equality": 15, "karma": 15}
			player.hp = player.max_hp / 2
			player.shown_hp = player.hp
			plan = [[enemy, player, "melee", "hit", {"equality": true}],
				[player, enemy, "melee", "hit", {"skill": "karma"}]]
		"skills21":
			# Corin carries Poise + Nox, the foe Echo, Hex and Counter: Poise
			# shrugs off all three, then Nox adds Corin's CRT to the blow
			player.skills = {"poise": 0, "nox": 15}
			enemy.skills = {"echo": 0, "hex": 15, "counter": 15}
			plan = [[enemy, player, "melee", "hit", {"echo": true, "hex": true}],
				[player, enemy, "melee", "hit", {"counter": true}],
				[enemy, player, "melee", "miss"],
				[player, enemy, "melee", "hit", {"skill": "nox"}]]
		"skills22":
			# Corin carries Freeze: his first blow freezes the foe, who loses
			# a turn; his next blow thaws them, and they strike back
			player.skills = {"freeze": 15}
			plan = [[player, enemy, "melee", "hit", {"freeze": true}],
				[enemy, player, "melee", "hit"],
				[player, enemy, "melee", "hit", {"thaw": true}],
				[enemy, player, "melee", "hit"]]
		"skills23":
			# Corin carries Sap + Riposte, the foe Thorn: Thorn pricks Corin
			# for a quarter of his blow, Sap drains a quarter of what the foe
			# has left, then Riposte parries the answer and sends half back
			player.skills = {"sap": 15, "riposte": 15}
			enemy.skills = {"thorn": 0}
			plan = [[player, enemy, "melee", "hit", {"thorn": true, "sap": true}],
				[enemy, player, "melee", "hit", {"riposte": true}],
				[player, enemy, "melee", "hit", {"thorn": true}]]
		"skills24":
			# Corin carries Spite + Focus + Hype, the foe Disarm: Corin is
			# Disarmed, then the next blow he survives sets off all three:
			# Spite cancels the Disarm, Focus doubles his HIT, Hype makes his
			# CRT 100, and he answers with a critical
			player.skills = {"spite": 15, "focus": 15, "hype": 15}
			enemy.skills = {"disarm": 15}
			plan = [[enemy, player, "melee", "hit", {"disarm": true}],
				[player, enemy, "melee", "hit"],
				[enemy, player, "melee", "hit", {"spite": true, "focus": true, "hype": true}],
				[player, enemy, "melee", "crit"]]
		"skills25":
			# Corin carries Shock + Assay + Rattle + Awe, all for a foe at full
			# HP, and Aegis keeps the foe there for two blows: Shock turns a hit
			# into a critical, Assay saves a miss, then Awe gets Luna through.
			# Rattle adds half to all three, and nothing to the last blow
			player.skills = {"shock": 0, "assay": 0, "rattle": 0, "awe": 0, "luna": 15}
			enemy.skills = {"aegis": 15}
			plan = [[player, enemy, "melee", "hit", {"shock": true, "aegis": true}],
				[enemy, player, "melee", "miss"],
				[player, enemy, "melee", "miss", {"assay": true, "aegis": true}],
				[enemy, player, "melee", "hit"],
				[player, enemy, "melee", "hit", {"skill": "luna", "awe": true}],
				[enemy, player, "melee", "miss"],
				[player, enemy, "melee", "hit"]]
		"skills26":
			# Corin carries Pendulum + Crush + Finisher: his second hit swings
			# for half more, then with the foe at half HP or less Finisher gets
			# Luna through and Crush adds half to it
			player.skills = {"pendulum": 0, "crush": 0, "finisher": 0, "luna": 15}
			plan = [[player, enemy, "melee", "hit"],
				[enemy, player, "melee", "hit"],
				[player, enemy, "melee", "hit"],
				[enemy, player, "melee", "miss"],
				[player, enemy, "melee", "hit", {"skill": "luna", "finisher": true}]]
		"skills27":
			# Corin carries Zen: it halves the foe's blows while the foe is at
			# full HP, so once he has hurt them their next blow lands in full
			player.skills = {"zen": 0}
			enemy.skills = {}
			plan = [[enemy, player, "melee", "hit"],
				[player, enemy, "melee", "hit"],
				[enemy, player, "melee", "hit"]]
		"skills28":
			# Corin carries Alert: he dodges the foe's opener while they are at
			# full HP, but once he has hurt them their next blow lands
			player.skills = {"alert": 0}
			enemy.skills = {}
			plan = [[enemy, player, "melee", "hit", {"alert": true}],
				[player, enemy, "melee", "hit"],
				[enemy, player, "melee", "hit", {"alert": true}]]
		"skills29":
			# The foe starts at half HP and Corin carries Predator + Dominate:
			# he dodges their first blow, and the second does half damage
			player.skills = {"predator": 0, "dominate": 0}
			enemy.skills = {}
			enemy.hp = enemy.max_hp / 2
			enemy.shown_hp = enemy.hp
			plan = [[enemy, player, "melee", "hit", {"predator": true}],
				[enemy, player, "melee", "hit"],
				[player, enemy, "melee", "hit"]]
		"skills30":
			# Corin starts at 5 HP with Revive + Seal: the foe's blow fells
			# him, he comes back at a quarter of his HP (Revive grays out),
			# and his next hit grays out all of the foe's skills
			player.skills = {"revive": 0, "seal": 20}
			player.hp = mini(5, player.max_hp)
			player.shown_hp = player.hp
			plan = [[enemy, player, "melee", "hit"],
				[player, enemy, "melee", "hit", {"seal": true}],
				[enemy, player, "melee", "miss"],
				[player, enemy, "melee", "hit"]]
		"skills31":
			# Corin carries Surge + Deathmatch: he survives a blow and both
			# proc, so his Luna lights up and both fighters' DMG doubles
			player.skills = {"surge": 30, "deathmatch": 30, "luna": 15}
			enemy.skills = {}
			plan = [[enemy, player, "melee", "hit", {"surge": true, "deathmatch": true}],
				[player, enemy, "melee", "hit", {"skill": "luna"}]]
		"skills32":
			# Corin starts at 5 HP with Encore + Hurrah + Wrath: his hit lands
			# twice, the foe fells him, and his Hurrah takes them down too: a draw
			player.skills = {"encore": 15, "hurrah": 0, "wrath": 0}
			enemy.skills = {}
			player.hp = mini(5, player.max_hp)
			player.shown_hp = player.hp
			enemy.hp = mini(2 * _hit_dmg(player, enemy) + 5, enemy.max_hp)
			enemy.shown_hp = enemy.hp
			plan = [[player, enemy, "melee", "hit", {"encore": true}],
				[enemy, player, "melee", "hit"]]
		"skills33":
			# Corin starts at 5 HP with Hurrah + Leech: the foe fells him, but his
			# last attack drinks enough HP to stay up, and the battle goes on
			player.skills = {"hurrah": 0, "leech": 0}
			enemy.skills = {}
			player.hp = mini(5, player.max_hp)
			player.shown_hp = player.hp
			plan = [[enemy, player, "melee", "hit"],
				[enemy, player, "melee", "miss"],
				[player, enemy, "melee", "hit"]]
		"skills34":
			# Corin carries Roulette: it backfires on him, then heals him to
			# full, and at last comes up 7
			player.skills = {"roulette": 30}
			enemy.skills = {}
			plan = [[player, enemy, "melee", "hit", {"skill": "roulette", "roulette": 0}],
				[enemy, player, "melee", "hit"],
				[player, enemy, "melee", "hit", {"skill": "roulette", "roulette": 8}],
				[enemy, player, "melee", "miss"],
				[player, enemy, "melee", "hit", {"skill": "roulette", "roulette": 7}]]
		"skills35":
			# Corin carries Mimic (the foe loses theirs, or nothing would happen): he takes
			# the foe's shape and numbers, keeps his own HP, and fights with their moves
			player.skills = {"mimic": 0}
			enemy.skills = {}
			await _mimic_start()
			plan = [[player, enemy, "melee", "hit"],
				[enemy, player, "melee", "hit"],
				[player, enemy, "melee", "crit"]]
		"skills36":
			# Detonate (MK-IX, UNIT-7 and Tobin have their own): cornered, below the foe's
			# DMG, the player goes up in a blast that takes the foe too: a draw
			if not player.skills.has("detonate"):
				player.skills = {"detonate": 15}
			enemy.skills = {}
			_corner(player, enemy)
			enemy.hp = clampi(player.dmg * 2, _status_dmg(player, _hit_dmg(player, enemy)) + 1, enemy.max_hp)
			enemy.shown_hp = enemy.hp
			plan = [[enemy, player, "melee", "miss"],
				[player, enemy, "melee", "hit", {"skill": "detonate"}]]
		"skills37":
			# Abscond: cornered, the player gives the fight up and leaves: a draw
			player.skills = {"abscond": 10}
			enemy.skills = {}
			_corner(player, enemy)
			plan = [[enemy, player, "melee", "miss"],
				[player, enemy, "melee", "hit", {"skill": "abscond"}]]
		"skills38":
			# Corin carries Dull + Chaos, the foe Hype: the foe Hypes up, Corin's Dull
			# cancels it, then Corin survives a blow and Chaos raises his DMG and CRT
			# and lowers the foe's DMG and HIT
			player.skills = {"dull": 20, "chaos": 20}
			enemy.skills = {"hype": 30}
			plan = [[player, enemy, "melee", "hit", {"hype": true}],
				[enemy, player, "melee", "miss"],
				[player, enemy, "melee", "hit", {"dull": true}],
				[enemy, player, "melee", "hit", {"chaos": true, "chaos_rolls": [0, 2, 0, 1, 1, 2]}]]
		"skills39":
			# Corin carries Omen, the foe Blight and Endure: Omen and Blight strike before
			# a blow is struck, and the foe is no longer at full HP for Endure to work
			player.skills = {"omen": 0}
			enemy.skills = {"blight": 0, "endure": 0}
			await _omen_start()
			plan = [[player, enemy, "melee", "hit"],
				[enemy, player, "melee", "hit"],
				[player, enemy, "melee", "crit"]]
		"skills40":
			# Corin carries Mirror: the foe's Omen, Echo and Hex, then Thorn, all come back at
			# them, and at last their Petrify does too
			player.skills = {"mirror": 0}
			enemy.skills = {"omen": 0, "echo": 0, "hex": 20, "thorn": 0, "petrify": 5}
			await _omen_start()
			plan = [[enemy, player, "melee", "hit", {"echo": true, "hex": true}],
				[player, enemy, "melee", "hit", {"thorn": true}],
				[enemy, player, "melee", "hit", {"skill": "petrify"}]]
		"skills41":
			# Corin carries Emulate: he uses the foe's Triforce, comes back with their Revive
			# (which grays out for them), then strikes twice with their Again
			player.skills = {"emulate": 0}
			enemy.skills = {"triforce": 15, "again": 15, "revive": 0}
			player.hp = mini(player.hp, 5)
			player.shown_hp = player.hp
			enemy.hp = enemy.max_hp
			plan = [[player, enemy, "melee", "hit", {"skill": "triforce", "triforce": ["hit", "miss", "miss"]}],
				[enemy, player, "melee", "hit"],
				[player, enemy, "melee", "hit", {"again": "hit"}]]
		"skills42":
			# Corin carries Freeze, the foe Chaos: Corin's blow sets off a Chaos full heal and
			# then freezes the foe, who loses a turn; Corin's next blow sets off Chaos again,
			# which freezes him too while the foe stays frozen: nobody can move, a draw
			player.skills = {"freeze": 15}
			enemy.skills = {"chaos": 20}
			plan = [[player, enemy, "melee", "hit", {"freeze": true, "chaos": true, "chaos_rolls": [2, 2, 2, 2, 2, 2, 2, 1, 2, 1, 1]}],
				[enemy, player, "melee", "hit"],
				[player, enemy, "melee", "hit", {"chaos": true, "chaos_rolls": [2, 2, 2, 2, 2, 2, 2, 1, 2, 0]}]]
		"skills43":
			# The same, but Corin's second turn is an Astra: its first strike sets off Chaos,
			# which freezes Corin and ends the Astra there, and the foe thaws from that strike,
			# so they strike back at the frozen Corin, who loses his next turn
			player.skills = {"freeze": 15, "astra": 10}
			enemy.skills = {"chaos": 20}
			plan = [[player, enemy, "melee", "hit", {"freeze": true, "chaos": true, "chaos_rolls": [2, 2, 2, 2, 2, 2, 2, 1, 2, 1, 1]}],
				[enemy, player, "melee", "hit"],
				[player, enemy, "melee", "hit", {"skill": "astra", "strike_mods": [{"chaos": true, "thaw": true,
					"chaos_rolls": [2, 2, 2, 2, 2, 2, 2, 1, 2, 0]}]}],
				[enemy, player, "melee", "hit"],
				[player, enemy, "melee", "hit"]]
		"random":
			# trade blows until someone falls (the loop below stops on a death)
			await _mimic_start()
			await _omen_start()
			var first := _vantage_first()
			var second: Fighter = enemy if first == player else player
			if _has(first, "vantage") and not _has(second, "vantage"):
				await _skill_proc(first, "vantage")
			for i in 100:
				var a: Fighter = first if i % 2 == 0 else second
				var d: Fighter = second if a == first else first
				plan.append([a, d, "melee", "roll"])  # rolled when the turn starts
	# crit scenes show the more interesting crit set: the player's own class,
	# or, when the player is a plain sword user, the foe's
	var doer: Fighter = player
	if _cls(player) == "sword" and _cls(enemy) != "sword":
		doer = enemy
	if sc in ["crit", "counter"] and _cls(doer) != "sword":
		if not random_only:
			if CRITS.has(doer.cls):
				caption = CRITS[doer.cls]["far_title" if sc == "crit" else "close_title"]
			else:
				caption = {
					"axe": {"crit": "3 FAR AXE CRITICAL - LEAP SLAM", "counter": "4 CLOSE AXE CRITICAL - WHIRLWIND"},
					"axeman": {"crit": "3 FAR AXE CRITICAL - LEAP SLAM", "counter": "4 CLOSE AXE CRITICAL - WHIRLWIND"},
					"spear": {"crit": "3 FAR SPEAR CRITICAL - CHARGE", "counter": "4 CLOSE SPEAR CRITICAL - FLURRY"},
					"footman": {"crit": "3 FAR SPEAR CRITICAL - CHARGE", "counter": "4 CLOSE SPEAR CRITICAL - FLURRY"},
					"bow": {"crit": "3 ARCHER CRITICAL - CHARGED SHOT", "counter": "4 ARCHER CRITICAL - CHARGED SHOT"},
					"bowman": {"crit": "3 ARCHER CRITICAL - CHARGED SHOT", "counter": "4 ARCHER CRITICAL - CHARGED SHOT"},
					"staff": {"crit": "3 FAR STAFF CRITICAL - POLE VAULT", "counter": "4 CLOSE STAFF CRITICAL - SPIN FLURRY"},
					"bostaff": {"crit": "3 FAR STAFF CRITICAL - POLE VAULT", "counter": "4 CLOSE STAFF CRITICAL - SPIN FLURRY"},
					"tome": {"crit": "3 MAGE CRITICAL - EMPOWERED SPELL", "counter": "4 MAGE CRITICAL - EMPOWERED SPELL"},
					"holystaff": {"crit": "3 FAR PRIEST CRITICAL - BLESSED RUSH", "counter": "4 CLOSE PRIEST CRITICAL - PENANCE"},
					"dancer": {"crit": "3 FAR DANCER CRITICAL - SWORD DANCE", "counter": "4 CLOSE DANCER CRITICAL - BLADE WALTZ"},
					"witch": {"crit": "3 WITCH CRITICAL - EMPOWERED SPELL", "counter": "4 WITCH CRITICAL - EMPOWERED SPELL"},
					"horse": {"crit": "3 FAR CAVALRY CRITICAL - CHARGE", "counter": "4 CLOSE CAVALRY CRITICAL - REARING STOMP"},
					"horsesword": {"crit": "3 FAR CAVALIER CRITICAL - RIDING CROSS CUT", "counter": "4 CLOSE CAVALIER CRITICAL - SADDLE SLASH"},
					"horseaxe": {"crit": "3 FAR AXE RIDER CRITICAL - TRAMPLING CLEAVE", "counter": "4 CLOSE AXE RIDER CRITICAL - REARING CLEAVE"},
					"horsebow": {"crit": "3 HORSE ARCHER CRITICAL - RIDING VOLLEY", "counter": "4 HORSE ARCHER CRITICAL - RIDING VOLLEY"},
					"drake": {"crit": "3 FAR DRAKE CRITICAL - POUNCING CLEAVE", "counter": "4 CLOSE DRAKE CRITICAL - SCORCHING MAW"},
					"camel": {"crit": "3 FAR CAMEL CRITICAL - SANDSTORM CHARGE", "counter": "4 CLOSE CAMEL CRITICAL - DUNE CYCLONE"},
					"horsestaff": {"crit": "3 FAR STAFF RIDER CRITICAL - GALLOP SWEEP", "counter": "4 CLOSE STAFF RIDER CRITICAL - HOOF AND STAFF"},
					"pegasus": {"crit": "3 FAR PEGASUS CRITICAL - SKY DIVE", "counter": "4 CLOSE PEGASUS CRITICAL - TRIPLE STRIKE"},
					"elephant": {"crit": "3 FAR ELEPHANT CRITICAL - STAMPEDE", "counter": "4 CLOSE ELEPHANT CRITICAL - EARTHQUAKE STOMP"},
					"assassin": {"crit": "3 FAR ASSASSIN CRITICAL - THOUSAND CUTS", "counter": "4 CLOSE ASSASSIN CRITICAL - DEATH MARK"},
					"gryphon": {"crit": "3 FAR GRYPHON CRITICAL - TALON STOOP", "counter": "4 CLOSE GRYPHON CRITICAL - TEMPEST WINGS"},
					"brigand": {"crit": "3 FAR BRIGAND CRITICAL - HURL AND HACK", "counter": "4 CLOSE BRIGAND CRITICAL - PILLAGE"},
					"corsair": {"crit": "3 FAR CORSAIR CRITICAL - BROADSIDE", "counter": "4 CLOSE CORSAIR CRITICAL - CUTLASS FLOURISH"},
					"viking": {"crit": "3 FAR VIKING CRITICAL - SHIELD RUSH", "counter": "4 CLOSE VIKING CRITICAL - BERSERKER FURY"},
					"werewolf": {"crit": "3 FAR WEREWOLF CRITICAL - MOONLIT POUNCE", "counter": "4 CLOSE WEREWOLF CRITICAL - RENDING FRENZY"},
					"horsemage": {"crit": "3 FAR MAGE KNIGHT CRITICAL - ARCANE CAVALCADE", "counter": "4 CLOSE MAGE KNIGHT CRITICAL - STARFALL RING"},
					"wolfrider": {"crit": "3 FAR WOLF RIDER CRITICAL - HOWLING HUNT", "counter": "4 CLOSE WOLF RIDER CRITICAL - FANG AND ARROW"},
					"merchant": {"crit": "3 FAR MERCHANT CRITICAL - GOLD RUSH", "counter": "4 CLOSE MERCHANT CRITICAL - HARD BARGAIN"},
					"miko": {"crit": "3 MIKO CRITICAL - SACRED ARROW", "counter": "4 MIKO CRITICAL - PURIFICATION"},
					"elder": {"crit": "3 FAR ELDER CRITICAL - SPRY AFTER ALL", "counter": "4 CLOSE ELDER CRITICAL - ONE TAP"},
					"gnome": {"crit": "3 FAR GNOME CRITICAL - TOADSTOOL BOUNCE", "counter": "4 CLOSE GNOME CRITICAL - LAWN ORNAMENT"},
					"birdarcher": {"crit": "3 BIRD ARCHER CRITICAL - SKYFALL VOLLEY", "counter": "4 BIRD ARCHER CRITICAL - FEATHER VEIL"},
					"plaguedoc": {"crit": "3 FAR PLAGUE DOCTOR CRITICAL - MIASMA", "counter": "4 CLOSE PLAGUE DOCTOR CRITICAL - HOUSE CALL"},
					"witchhunter": {"crit": "3 WITCH HUNTER CRITICAL - SILVER BOLT", "counter": "4 WITCH HUNTER CRITICAL - HOLY WATER"},
					"ringmaster": {"crit": "3 FAR RINGMASTER CRITICAL - MAIN EVENT", "counter": "4 CLOSE RINGMASTER CRITICAL - SHOWSTOPPER"},
					"yeti": {"crit": "3 FAR YETI CRITICAL - AVALANCHE", "counter": "4 CLOSE YETI CRITICAL - ABOMINABLE SLAM"},
					"occultist": {"crit": "3 FAR OCCULTIST CRITICAL - THE SUMMONING", "counter": "4 CLOSE OCCULTIST CRITICAL - FORBIDDEN PAGE"},
					"monk": {"crit": "3 FAR MONK CRITICAL - HOLY SPIRITS", "counter": "4 CLOSE MONK CRITICAL - SEVEN PENANCES"},
					"gazer": {"crit": "3 FAR GAZER CRITICAL - WITHERING GAZE", "counter": "4 CLOSE GAZER CRITICAL - STARE DOWN"},
					"landsknecht": {"crit": "3 FAR LANDSKNECHT CRITICAL - DOUBLE PAY", "counter": "4 CLOSE LANDSKNECHT CRITICAL - MORDHAU"},
					"cowboy": {"crit": "3 COWBOY CRITICAL - ROPE AND RIDE", "counter": "4 COWBOY CRITICAL - RICOCHET"},
					"adventurer": {"crit": "3 FAR ADVENTURER CRITICAL - SWING ACROSS", "counter": "4 CLOSE ADVENTURER CRITICAL - SPIN THE TOP"},
					"kobold": {"crit": "3 FAR KOBOLD CRITICAL - KOBOLD SWARM", "counter": "4 CLOSE KOBOLD CRITICAL - DIRTY TRICK"},
					"lord": {"crit": "3 FAR LORD CRITICAL - SOVEREIGN LANCE", "counter": "4 CLOSE LORD CRITICAL - ROYAL DECREE"},
					"pharaoh": {"crit": "3 FAR PHARAOH CRITICAL - PLAGUE OF LOCUSTS", "counter": "4 CLOSE PHARAOH CRITICAL - ETERNAL REST"},
					"exorcist": {"crit": "3 FAR EXORCIST CRITICAL - RITE OF BANISHMENT", "counter": "4 CLOSE EXORCIST CRITICAL - HOLY WATER"},
					"horsesamurai": {"crit": "3 FAR MOUNTED SAMURAI CRITICAL - RIDING DRAW", "counter": "4 CLOSE MOUNTED SAMURAI CRITICAL - HOOF AND BLADE"},
					"druid": {"crit": "3 FAR DRUID CRITICAL - GRASPING ROOTS", "counter": "4 CLOSE DRUID CRITICAL - BEAR FORM"},
					"immortal": {"crit": "3 FAR IMMORTAL CRITICAL - TEN THOUSAND", "counter": "4 CLOSE IMMORTAL CRITICAL - COUNTERWEIGHT"},
					"deathknight": {"crit": "3 FAR DEATH KNIGHT CRITICAL - GRASP OF THE GRAVE", "counter": "4 CLOSE DEATH KNIGHT CRITICAL - THE HARVEST"},
					"blacksmith": {"crit": "3 FAR BLACKSMITH CRITICAL - STRIKE WHILE HOT", "counter": "4 CLOSE BLACKSMITH CRITICAL - THE TEMPERING"},
					"farmer": {"crit": "3 FAR FARMER CRITICAL - MAKE HAY", "counter": "4 CLOSE FARMER CRITICAL - PITCH OVER"},
					"tiger": {"crit": "3 FAR TIGER CRITICAL - STALK AND POUNCE", "counter": "4 CLOSE TIGER CRITICAL - RAKING CLAWS"},
					"wtiger": {"crit": "3 FAR TIGER CRITICAL - STALK AND POUNCE", "counter": "4 CLOSE TIGER CRITICAL - RAKING CLAWS"},
					"judge": {"crit": "3 FAR JUDGE CRITICAL - ORDER IN THE COURT", "counter": "4 CLOSE JUDGE CRITICAL - THE VERDICT"},
					"slime": {"crit": "3 FAR SLIME CRITICAL - BIG BOUNCE", "counter": "4 CLOSE SLIME CRITICAL - ENGULF"},
					"demon": {"crit": "3 FAR DEMON CRITICAL - INFERNAL DIVE", "counter": "4 CLOSE DEMON CRITICAL - HELLFIRE EDGE"},
					"imp": {"crit": "3 FAR IMP CRITICAL - NOW YOU SEE ME", "counter": "4 CLOSE IMP CRITICAL - PESTER"},
					"succubus": {"crit": "3 FAR SUCCUBUS CRITICAL - FATAL ATTRACTION", "counter": "4 CLOSE SUCCUBUS CRITICAL - HELL HATH NO FURY"},
					"banshee": {"crit": "3 FAR BANSHEE CRITICAL - THE KEENING", "counter": "4 CLOSE BANSHEE CRITICAL - GRAVE CHILL"},
					"acrobat": {"crit": "3 FAR ACROBAT CRITICAL - POLE VAULT", "counter": "4 CLOSE ACROBAT CRITICAL - CARTWHEEL CRASH"},
					"clown": {"crit": "3 FAR CLOWN CRITICAL - BANG!", "counter": "4 CLOSE CLOWN CRITICAL - PIE IN THE FACE"},
					"slimegirl": {"crit": "3 FAR SLIME GIRL CRITICAL - OOZE RAIN", "counter": "4 CLOSE SLIME GIRL CRITICAL - BUBBLE TRAP"},
					"harpy": {"crit": "3 FAR HARPY CRITICAL - FEATHERSTORM", "counter": "4 CLOSE HARPY CRITICAL - TALON SNATCH"},
					"angel": {"crit": "3 FAR ANGEL CRITICAL - JUDGMENT FROM ON HIGH", "counter": "4 CLOSE ANGEL CRITICAL - WINGS OF GRACE"},
					"fury": {"crit": "3 FAR FURY CRITICAL - THE HUNT", "counter": "4 CLOSE FURY CRITICAL - SCOURGE"},
					"valkyrie": {"crit": "3 FAR VALKYRIE CRITICAL - SKYBREAKER", "counter": "4 CLOSE VALKYRIE CRITICAL - CHOOSER OF THE SLAIN"},
					"necromancer": {"crit": "3 FAR NECROMANCER CRITICAL - RAISE THE DEAD", "counter": "4 CLOSE NECROMANCER CRITICAL - SOUL REND"},
					"merman": {"crit": "3 FAR MERMAN CRITICAL - TIDAL CHARGE", "counter": "4 CLOSE MERMAN CRITICAL - WHIRLPOOL"},
					"lamia": {"crit": "3 FAR LAMIA CRITICAL - STRIKING COBRA", "counter": "4 CLOSE LAMIA CRITICAL - CONSTRICT"},
					"balrog": {"crit": "3 FAR BALROG CRITICAL - WHIP OF FLAME", "counter": "4 CLOSE BALROG CRITICAL - INFERNO"},
					"centaur": {"crit": "3 FAR CENTAUR CRITICAL - STAMPEDE", "counter": "4 CLOSE CENTAUR CRITICAL - HOOF AND HEW"},
					"caveman": {"crit": "3 FAR CAVEMAN CRITICAL - BIG ROCK", "counter": "4 CLOSE CAVEMAN CRITICAL - BONK BONK BONK"},
					"oni": {"crit": "3 FAR ONI CRITICAL - THUNDER DROP", "counter": "4 CLOSE ONI CRITICAL - MOUNTAIN BREAKER"},
					"dullahan": {"crit": "3 FAR DULLAHAN CRITICAL - PHANTOM STRIDE", "counter": "4 CLOSE DULLAHAN CRITICAL - SOULFIRE BLADE"},
					"basilisk": {"crit": "3 FAR BASILISK CRITICAL - BURROWING STRIKE", "counter": "4 CLOSE BASILISK CRITICAL - VENOM FANGS"},
					"cockatrice": {"crit": "3 FAR COCKATRICE CRITICAL - CROWING DIVE", "counter": "4 CLOSE COCKATRICE CRITICAL - PECKING FRENZY"},
					"kitsune": {"crit": "3 FAR KITSUNE CRITICAL - FOXFIRE VOLLEY", "counter": "4 CLOSE KITSUNE CRITICAL - FOX ILLUSIONS"},
					"gorgon": {"crit": "3 FAR GORGON CRITICAL - GORGON'S GLARE", "counter": "4 CLOSE GORGON CRITICAL - SNAKE NEST"},
					"siren": {"crit": "3 FAR SIREN CRITICAL - SIREN'S LURE", "counter": "4 CLOSE SIREN CRITICAL - TIDAL SHRIEK"},
					"mermaid": {"crit": "3 FAR MERMAID CRITICAL - RIPTIDE", "counter": "4 CLOSE MERMAID CRITICAL - TIDAL CROSS"},
					"snailknight": {"crit": "3 FAR SNAIL KNIGHT CRITICAL - SLOW AND STEADY", "counter": "4 CLOSE SNAIL KNIGHT CRITICAL - SLIME AND STEEL"},
					"lizwitch": {"crit": "3 FAR LIZARDMAN WITCH CRITICAL - SWAMP CURSE", "counter": "4 CLOSE LIZARDMAN WITCH CRITICAL - VENOM DRAIN"},
					"lizbandit": {"crit": "3 FAR LIZARDMAN BANDIT CRITICAL - AXE STORM", "counter": "4 CLOSE LIZARDMAN BANDIT CRITICAL - HIGHWAY ROBBERY"},
					"golem": {"crit": "3 FAR GOLEM CRITICAL - LANDSLIDE", "counter": "4 CLOSE GOLEM CRITICAL - MONOLITH"},
					"skeleton": {"crit": "3 FAR SKELETON CRITICAL - RATTLE AND REFORM", "counter": "4 CLOSE SKELETON CRITICAL - DANSE MACABRE"},
					"skelarcher": {"crit": "3 SKELETON ARCHER CRITICAL - MARROW ARROW", "counter": "4 SKELETON ARCHER CRITICAL - HANDS FROM BELOW"},
					"skelrider": {"crit": "3 FAR SKELETON RIDER CRITICAL - PALE CHARGE", "counter": "4 CLOSE SKELETON RIDER CRITICAL - TRAMPLE AND REAP"},
					"matador": {"crit": "3 FAR MATADOR CRITICAL - OLE", "counter": "4 CLOSE MATADOR CRITICAL - MOMENT OF TRUTH"},
					"poledancer": {"crit": "3 FAR POLE DANCER CRITICAL - CENTER STAGE", "counter": "4 CLOSE POLE DANCER CRITICAL - HEEL DROP"},
					"prisoner": {"crit": "3 FAR PRISONER CRITICAL - HAMMER THROW", "counter": "4 CLOSE PRISONER CRITICAL - HARD TIME"},
					"blowdart": {"crit": "3 BLOWDART HUNTER CRITICAL - SILENT DEATH", "counter": "4 BLOWDART HUNTER CRITICAL - THORN VOLLEY"},
					"mamluk": {"crit": "3 FAR MAMLUK CRITICAL - FURUSIYYA", "counter": "4 CLOSE MAMLUK CRITICAL - STEEL WHIRLWIND"},
					"muaythai": {"crit": "3 FAR MUAY THAI CRITICAL - FLYING KNEE", "counter": "4 CLOSE MUAY THAI CRITICAL - THE CLINCH"},
					"rajput": {"crit": "3 FAR RAJPUT CRITICAL - SAFFRON CHARGE", "counter": "4 CLOSE RAJPUT CRITICAL - KHANDA AND DHAL"},
					"hashashin": {"crit": "3 FAR HASHASHIN CRITICAL - VEIL OF SMOKE", "counter": "4 CLOSE HASHASHIN CRITICAL - WHISPERED DEATH"},
					"vamphunter": {"crit": "3 FAR VAMPIRE HUNTER CRITICAL - SILVER LASH", "counter": "4 CLOSE VAMPIRE HUNTER CRITICAL - DAYBREAK"},
					"lionman": {"crit": "3 FAR LIONMAN CRITICAL - KING OF BEASTS", "counter": "4 CLOSE LIONMAN CRITICAL - SAVAGE MAUL"},
					"treant": {"crit": "3 FAR TREANT CRITICAL - ROOT SNARE", "counter": "4 CLOSE TREANT CRITICAL - TIMBER"},
					"hydra": {"crit": "3 FAR HYDRA CRITICAL - MANY-HEADED STRIKE", "counter": "4 CLOSE HYDRA CRITICAL - VENOM TORRENT"},
					"zombie": {"crit": "3 FAR ZOMBIE CRITICAL - THE HUNGRY DEAD", "counter": "4 CLOSE ZOMBIE CRITICAL - BRAINS"},
					"wyvern": {"crit": "3 FAR WYVERN CRITICAL - STINGER DIVE", "counter": "4 CLOSE WYVERN CRITICAL - VENOM LASH"},
					"gobtower": {"crit": "3 FAR GOBLIN TOWER CRITICAL - TOWER TOPPLE", "counter": "4 CLOSE GOBLIN TOWER CRITICAL - DOUBLE TROUBLE"},
					"urumi": {"crit": "3 FAR URUMI WARRIOR CRITICAL - STEEL RIBBONS", "counter": "4 CLOSE URUMI WARRIOR CRITICAL - SERPENT COIL"},
					"mummy": {"crit": "3 FAR MUMMY CRITICAL - CURSE OF THE TOMB", "counter": "4 CLOSE MUMMY CRITICAL - SEALED IN LINEN"},
					"onmyoji": {"crit": "3 FAR ONMYOJI CRITICAL - FIVE POINT SEAL", "counter": "4 CLOSE ONMYOJI CRITICAL - SHIKIGAMI"},
					"koboldshaman": {"crit": "3 FAR KOBOLD SHAMAN CRITICAL - CAVE IN", "counter": "4 CLOSE KOBOLD SHAMAN CRITICAL - CANDLE FLARE"},
					"faceless": {"crit": "3 FAR FACELESS CRITICAL - STATIC", "counter": "4 CLOSE FACELESS CRITICAL - NO FACE"},
					"vandal": {"crit": "3 VANDAL CRITICAL - MARBLE BUST", "counter": "4 VANDAL CRITICAL - THE WHOLE SACK"},
					"telekinetic": {"crit": "3 FAR TELEKINETIC CRITICAL - UPHEAVAL", "counter": "4 CLOSE TELEKINETIC CRITICAL - RAGDOLL"},
					"mimic": {"crit": "3 FAR MIMIC CRITICAL - FOOL'S GOLD", "counter": "4 CLOSE MIMIC CRITICAL - DEVOUR"},
					"slimey": {"crit": "3 FAR SLIMEY CRITICAL - BOING BOING", "counter": "4 CLOSE SLIMEY CRITICAL - SUPER SIZE"},
					"outlaw": {"crit": "3 OUTLAW CRITICAL - TRICK SHOT", "counter": "4 OUTLAW CRITICAL - STAND AND DELIVER"},
					"spy": {"crit": "3 FAR SPY CRITICAL - BEHIND YOU", "counter": "4 CLOSE SPY CRITICAL - CLOAK AND DAGGER"},
					"gobslinger": {"crit": "3 GOBLIN SLINGER CRITICAL - BIG ROCK", "counter": "4 GOBLIN SLINGER CRITICAL - POCKET SAND"},
					"highlander": {"crit": "3 FAR HIGHLANDER CRITICAL - CABER TOSS", "counter": "4 CLOSE HIGHLANDER CRITICAL - HIGHLAND FLING"},
					"berserker": {"crit": "3 FAR BERSERKER CRITICAL - BEAR SHIRT", "counter": "4 CLOSE BERSERKER CRITICAL - RED MIST"},
					"magitek": {"crit": "3 FAR MAGITEK ENGINEER CRITICAL - OVERCHARGE", "counter": "4 CLOSE MAGITEK ENGINEER CRITICAL - SHORT CIRCUIT"},
					"mgolem": {"crit": "3 FAR MAGITEK GOLEM CRITICAL - ROCKET FIST", "counter": "4 CLOSE MAGITEK GOLEM CRITICAL - PISTON BARRAGE"},
					"khan": {"crit": "3 KHAN CRITICAL - FEIGNED RETREAT", "counter": "4 KHAN CRITICAL - WHISTLING ARROW"},
					"centurion": {"crit": "3 FAR CENTURION CRITICAL - PILUM CHARGE", "counter": "4 CLOSE CENTURION CRITICAL - SHIELD AND GLADIUS"},
					"jitte": {"crit": "3 FAR JITTE OFFICER CRITICAL - TORINAWA", "counter": "4 CLOSE JITTE OFFICER CRITICAL - BLADE CATCH"},
					"dryad": {"crit": "3 FAR DRYAD CRITICAL - BRIAR SNARE", "counter": "4 CLOSE DRYAD CRITICAL - THORN WALTZ"},
					"cossack": {"crit": "3 FAR COSSACK CRITICAL - HOPAK", "counter": "4 CLOSE COSSACK CRITICAL - FLANKIROVKA"},
					"magister": {"crit": "3 FAR HIGH ELF MAGISTER CRITICAL - CELESTIAL ARCHIVE", "counter": "4 CLOSE HIGH ELF MAGISTER CRITICAL - BINDING SIGIL"},
					"spider": {"crit": "3 FAR GIANT SPIDER CRITICAL - WEB SNARE", "counter": "4 CLOSE GIANT SPIDER CRITICAL - COCOON"},
					"ox": {"crit": "3 FAR OX CRITICAL - PLOUGH THE FIELD", "counter": "4 CLOSE OX CRITICAL - STUBBORN AS AN OX"},
					"gnomeng": {"crit": "3 FAR GNOME ENGINEER CRITICAL - SENTRY GUN", "counter": "4 CLOSE GNOME ENGINEER CRITICAL - MAINTENANCE"},
					"xiaolin": {"crit": "3 FAR XIAOLIN CRITICAL - GOLDEN PALM", "counter": "4 CLOSE XIAOLIN CRITICAL - FIVE ANIMALS"},
					"drider": {"crit": "3 FAR DRIDER CRITICAL - MARIONETTE", "counter": "4 CLOSE DRIDER CRITICAL - EIGHT STILETTOS"},
					"spiderrider": {"crit": "3 FAR SPIDER RIDER CRITICAL - WEB SWING", "counter": "4 CLOSE SPIDER RIDER CRITICAL - HOP AND STAB"},
					"skelpirate": {"crit": "3 SKELETON PIRATE CRITICAL - GHOST BROADSIDE", "counter": "4 SKELETON PIRATE CRITICAL - USE YOUR HEAD"},
					"chirurgion": {"crit": "3 FAR CHIRURGION CRITICAL - SUTURES", "counter": "4 CLOSE CHIRURGION CRITICAL - OPEN SURGERY"},
					"sphinx": {"crit": "3 FAR SPHINX CRITICAL - WRONG ANSWER", "counter": "4 CLOSE SPHINX CRITICAL - THE THREE AGES"},
					"woodelf": {"crit": "3 WOOD ELF CRITICAL - FROM THE CANOPY", "counter": "4 WOOD ELF CRITICAL - HART'S LEAP"},
					"seaelf": {"crit": "3 FAR SEA ELF CRITICAL - SERPENT OF THE DEEP", "counter": "4 CLOSE SEA ELF CRITICAL - EBB AND FLOW"},
					"lowelf": {"crit": "3 FAR LOW-ELF CRITICAL - PRISM CAGE", "counter": "4 CLOSE LOW-ELF CRITICAL - CONTACT SHOT"},
					"darkelf": {"crit": "3 FAR DARK ELF CRITICAL - YOUR OWN SHADOW", "counter": "4 CLOSE DARK ELF CRITICAL - BLACK MOON"},
					"zebrarider": {"crit": "3 FAR ZEBRA RIDER CRITICAL - A DAZZLE OF ZEBRAS", "counter": "4 CLOSE ZEBRA RIDER CRITICAL - HINDSIGHT"},
					"fairyknight": {"crit": "3 FAR FAIRY KNIGHT CRITICAL - FAIRY RING", "counter": "4 CLOSE FAIRY KNIGHT CRITICAL - LOCKING HORNS"},
					"abomination": {"crit": "3 FAR ABOMINATION CRITICAL - PIECE BY PIECE", "counter": "4 CLOSE ABOMINATION CRITICAL - ARMED AND DANGEROUS"},
					"henshin": {"crit": "3 FAR HENSHIN HERO CRITICAL - FINAL FORM", "counter": "4 CLOSE HENSHIN HERO CRITICAL - FULL CHARGE"},
					"henshinpink": {"crit": "3 FAR HENSHIN HERO CRITICAL - FINAL FORM", "counter": "4 CLOSE HENSHIN HERO CRITICAL - FULL CHARGE"},
					"mime": {"crit": "3 FAR MIME CRITICAL - GRAND FINALE", "counter": "4 CLOSE MIME CRITICAL - THINK INSIDE THE BOX"},
					"frankenstein": {"crit": "3 FAR FRANKENSTEIN CRITICAL - IT'S ALIVE", "counter": "4 CLOSE FRANKENSTEIN CRITICAL - MONSTER MASH"},
					"knuckleduster": {"crit": "3 FAR KNUCKLEDUSTER CRITICAL - BEFORE THE PENNY DROPS", "counter": "4 CLOSE KNUCKLEDUSTER CRITICAL - LASTING IMPRESSION"},
					"hussite": {"crit": "3 FAR HUSSITE CRITICAL - WAR WAGON", "counter": "4 CLOSE HUSSITE CRITICAL - THRESHING TIME"},
					"cataphract": {"crit": "3 FAR CATAPHRACT CRITICAL - CARRIED AWAY", "counter": "4 CLOSE CATAPHRACT CRITICAL - STAND IN THE STIRRUPS"},
					"inuit": {"crit": "3 FAR INUIT CRITICAL - DOG TEAM", "counter": "4 CLOSE INUIT CRITICAL - BREATHING HOLE"},
					"lumberjack": {"crit": "3 FAR LUMBERJACK CRITICAL - LOG DRIVE", "counter": "4 CLOSE LUMBERJACK CRITICAL - THE FELLING CUT"},
					"sheriff": {"crit": "3 SHERIFF CRITICAL - UNDER ARREST", "counter": "4 SHERIFF CRITICAL - FRONTIER JUSTICE"},
					"orcarcher": {"crit": "3 ORC ARCHER CRITICAL - BOTH FEET", "counter": "4 ORC ARCHER CRITICAL - WASTE NOT"},
					"wyrm": {"crit": "3 FAR WYRM CRITICAL - CHASING THE PEARL", "counter": "4 CLOSE WYRM CRITICAL - HEAVENLY COILS"},
					"crab": {"crit": "3 FAR GIANT ENEMY CRAB CRITICAL - HIGH TIDE", "counter": "4 CLOSE GIANT ENEMY CRAB CRITICAL - CRAB CLAMP"},
					"triceratops": {"crit": "3 FAR TRICERATOPS CRITICAL - RED FRILL", "counter": "4 CLOSE TRICERATOPS CRITICAL - HORN OVER"},
					"cerberus": {"crit": "3 FAR CERBERUS CRITICAL - HOWL OF HADES", "counter": "4 CLOSE CERBERUS CRITICAL - NO WAY OUT"},
					"frosttroll": {"crit": "3 FAR FROST TROLL CRITICAL - BLACK ICE", "counter": "4 CLOSE FROST TROLL CRITICAL - FROZEN SOLID"},
					"troll": {"crit": "3 FAR TROLL CRITICAL - TUSK AND FURROW", "counter": "4 CLOSE TROLL CRITICAL - CAUGHT BY THE SUN"},
					"caveelf": {"crit": "3 FAR CAVE ELF CRITICAL - PITCH BLACK", "counter": "4 CLOSE CAVE ELF CRITICAL - STALACTITE"},
					"holidayelf": {"crit": "3 HOLIDAY ELF CRITICAL - LUMP OF COAL", "counter": "4 HOLIDAY ELF CRITICAL - SNOWED UNDER"},
					"fairylady": {"crit": "3 FAR FAIRY LADY CRITICAL - BUTTERFLY EFFECT", "counter": "4 CLOSE FAIRY LADY CRITICAL - ALL EYES ON YOU"},
					"orc": {"crit": "3 FAR ORC CRITICAL - BURY THE HATCHET", "counter": "4 CLOSE ORC CRITICAL - DRIVE IT HOME"},
					"jiangshi": {"crit": "3 FAR JIANGSHI CRITICAL - THE SEAL IS BROKEN", "counter": "4 CLOSE JIANGSHI CRITICAL - LAST BREATH"},
					"gnomemech": {"crit": "3 FAR GNOME MECHANIST CRITICAL - TUNNEL VISION", "counter": "4 CLOSE GNOME MECHANIST CRITICAL - HIGH RISE"},
					"fairy": {"crit": "3 FAR FAIRY CRITICAL - TIED WITH A BOW", "counter": "4 CLOSE FAIRY CRITICAL - MAKE A WISH"},
					"cyclops": {"crit": "3 FAR CYCLOPS CRITICAL - BATTER UP", "counter": "4 CLOSE CYCLOPS CRITICAL - PILLAR AND POUND"},
					"ogre": {"crit": "3 FAR OGRE CRITICAL - FEE FI FO FUM", "counter": "4 CLOSE OGRE CRITICAL - THE TENDERIZER"},
					"hobgoblin": {"crit": "3 FAR HOBGOBLIN CRITICAL - IRON JAWS", "counter": "4 CLOSE HOBGOBLIN CRITICAL - BARRACKS BRAWL"},
					"capoeirista": {"crit": "3 FAR CAPOEIRISTA CRITICAL - RODA", "counter": "4 CLOSE CAPOEIRISTA CRITICAL - RASTEIRA"},
					"scribe": {"crit": "3 FAR SCRIBE CRITICAL - BULL OF HEAVEN", "counter": "4 CLOSE SCRIBE CRITICAL - FORMAL COMPLAINT"},
					"varangian": {"crit": "3 FAR VARANGIAN CRITICAL - GREEK FIRE", "counter": "4 CLOSE VARANGIAN CRITICAL - HALFDAN WAS HERE"},
					"tlingit": {"crit": "3 FAR TLINGIT CRITICAL - BOX OF DAYLIGHT", "counter": "4 CLOSE TLINGIT CRITICAL - THE OTHER END"},
					"luchador": {"crit": "3 FAR LUCHADOR CRITICAL - FROM THE TOP ROPE", "counter": "4 CLOSE LUCHADOR CRITICAL - COMET SUPLEX"},
					"sharktooth": {"crit": "3 FAR SHARK-TOOTH CRITICAL - IN THE WATER", "counter": "4 CLOSE SHARK-TOOTH CRITICAL - DO NOT TOUCH"},
					"falxman": {"crit": "3 FAR FALXMAN CRITICAL - HOWL OF THE DRACO", "counter": "4 CLOSE FALXMAN CRITICAL - CARVED IN STONE"},
					"hwarang": {"crit": "3 FAR HWARANG CRITICAL - SPLIT ROCK MOUNTAIN", "counter": "4 CLOSE HWARANG CRITICAL - THE MASK DANCE"},
					"nihang": {"crit": "3 FAR NIHANG CRITICAL - RING OF STEEL", "counter": "4 CLOSE NIHANG CRITICAL - GATKA"},
					"agojie": {"crit": "3 FAR AGOJIE CRITICAL - WALL OF THORNS", "counter": "4 CLOSE AGOJIE CRITICAL - THE GREAT RAZOR"},
					"shotelai": {"crit": "3 FAR SHOTELAI CRITICAL - HOOK AND HAUL", "counter": "4 CLOSE SHOTELAI CRITICAL - AROUND THE GUARD"},
					"chasqui": {"crit": "3 FAR CHASQUI CRITICAL - THE ROYAL ROAD", "counter": "4 CLOSE CHASQUI CRITICAL - SPECIAL DELIVERY"},
					"maasai": {"crit": "3 FAR MAASAI WARRIOR CRITICAL - ADUMU", "counter": "4 CLOSE MAASAI WARRIOR CRITICAL - LION HUNT"},
					"taseti": {"crit": "3 TA-SETI CRITICAL - LAND OF THE BOW", "counter": "4 TA-SETI CRITICAL - PUPIL SMITER"},
					"diver": {"crit": "3 FAR DIVER CRITICAL - FULL FATHOM FIVE", "counter": "4 CLOSE DIVER CRITICAL - OPEN PORTHOLE"},
					"katar": {"crit": "3 FAR KATAR CRITICAL - TALL GRASS", "counter": "4 CLOSE KATAR CRITICAL - THREE BLADES"},
					"opera": {"crit": "3 FAR OPERA SINGER CRITICAL - HIGH C", "counter": "4 CLOSE OPERA SINGER CRITICAL - FINAL CURTAIN"},
					"flower": {"crit": "3 FAR FLOWER MONSTER CRITICAL - STOP AND SMELL", "counter": "4 CLOSE FLOWER MONSTER CRITICAL - LOVES ME NOT"},
					"paladin": {"crit": "3 FAR PALADIN CRITICAL - FIRST LIGHT", "counter": "4 CLOSE PALADIN CRITICAL - LAYING ON OF HANDS"},
					"trooper": {"crit": "3 FAR MAGITEK TROOPER CRITICAL - SEEKER SWARM", "counter": "4 CLOSE MAGITEK TROOPER CRITICAL - JUMP JETS"},
					"draugr": {"crit": "3 FAR DRAUGR CRITICAL - DEAD MAN'S STARE", "counter": "4 CLOSE DRAUGR CRITICAL - GRAVE PULL"},
					"trex": {"crit": "3 FAR T-REX CRITICAL - TREMORS", "counter": "4 CLOSE T-REX CRITICAL - SHORT ARMS"},
					"wuxia": {"crit": "3 FAR WUXIA CRITICAL - TEN THOUSAND SWORDS", "counter": "4 CLOSE WUXIA CRITICAL - BAMBOO DANCE"},
					"meteorhammer": {"crit": "3 FAR METEOR HAMMER CRITICAL - FALLING STAR", "counter": "4 CLOSE METEOR HAMMER CRITICAL - COILING DRAGON"},
					"nun": {"crit": "3 FAR NUN CRITICAL - ROSE WINDOW", "counter": "4 CLOSE NUN CRITICAL - VESPERS"},
					"plainsrider": {"crit": "3 FAR PLAINS RIDER CRITICAL - OVER THE FLANK", "counter": "4 CLOSE PLAINS RIDER CRITICAL - RIDE THE CIRCLE"},
					"elfmage": {"crit": "3 FAR HIGH ELF CRITICAL - LIGHT LANCE", "counter": "4 CLOSE HIGH ELF CRITICAL - PHASE CUT"},
					"yamabushi": {"crit": "3 FAR YAMABUSHI CRITICAL - KUJI-KIRI", "counter": "4 CLOSE YAMABUSHI CRITICAL - CONCH BLAST"},
					"jaguar": {"crit": "3 FAR JAGUAR WARRIOR CRITICAL - POUNCE", "counter": "4 CLOSE JAGUAR WARRIOR CRITICAL - OBSIDIAN FANGS"},
					"dogsoldier": {"crit": "3 FAR DOG SOLDIER CRITICAL - COUNTING COUP", "counter": "4 CLOSE DOG SOLDIER CRITICAL - DOG ROPE"},
					"abyssal": {"crit": "3 FAR ABYSSAL CRITICAL - THE DROWNING DEEP", "counter": "4 CLOSE ABYSSAL CRITICAL - INK CLOUD"},
					"kraken": {"crit": "3 FAR KRAKEN CRITICAL - FROM THE DEPTHS", "counter": "4 CLOSE KRAKEN CRITICAL - CRUSHING GRIP"},
					"maid": {"crit": "3 FAR MAID CRITICAL - SILVER SERVICE", "counter": "4 CLOSE MAID CRITICAL - TIDY UP"},
					"archmage": {"crit": "3 FAR ARCHMAGE CRITICAL - METEOR STORM", "counter": "4 CLOSE ARCHMAGE CRITICAL - ARCANE NOVA"},
					"buccaneer": {"crit": "3 BUCCANEER CRITICAL - BRACE OF PISTOLS", "counter": "4 BUCCANEER CRITICAL - SAY GOODNIGHT"},
					"skald": {"crit": "3 FAR SKALD CRITICAL - THUNDER SAGA", "counter": "4 CLOSE SKALD CRITICAL - WAR CHANT"},
					"minoknight": {"crit": "3 FAR MINOTAUR KNIGHT CRITICAL - BULL RUSH", "counter": "4 CLOSE MINOTAUR KNIGHT CRITICAL - HAMMERFALL"},
					"horseknight": {"crit": "3 FAR HORSE KNIGHT CRITICAL - WILD GALLOP", "counter": "4 CLOSE HORSE KNIGHT CRITICAL - IRON BRONCO"},
					"demonlord": {"crit": "3 FAR DEMON LORD CRITICAL - HELLGATE", "counter": "4 CLOSE DEMON LORD CRITICAL - DOOM CLEAVE"},
					"saboteur": {"crit": "3 FAR SABOTEUR CRITICAL - DEMOLITION", "counter": "4 CLOSE SABOTEUR CRITICAL - PARTING GIFT"},
					"maori": {"crit": "3 FAR MAORI WARRIOR CRITICAL - THE CHALLENGE", "counter": "4 CLOSE MAORI WARRIOR CRITICAL - TAIAHA WHIRL"},
					"miner": {"crit": "3 FAR MINER CRITICAL - CAVE-IN", "counter": "4 CLOSE MINER CRITICAL - MOTHER LODE"},
					"fallen": {"crit": "3 FAR FALLEN ANGEL CRITICAL - FALL FROM GRACE", "counter": "4 CLOSE FALLEN ANGEL CRITICAL - DARK EMBRACE"},
					"eaglewarrior": {"crit": "3 FAR EAGLE WARRIOR CRITICAL - SKY HUNTER", "counter": "4 CLOSE EAGLE WARRIOR CRITICAL - OBSIDIAN EDGE"},
					"vampire": {"crit": "3 FAR VAMPIRE CRITICAL - NIGHT FLIGHT", "counter": "4 CLOSE VAMPIRE CRITICAL - CRIMSON WALTZ"},
					"tengu": {"crit": "3 FAR TENGU CRITICAL - TENGU GALE", "counter": "4 CLOSE TENGU CRITICAL - FEATHER STORM"},
					"alchemist": {"crit": "3 FAR ALCHEMIST CRITICAL - VOLATILE FLASK", "counter": "4 CLOSE ALCHEMIST CRITICAL - TRANSMUTATION"},
					"gravedigger": {"crit": "3 FAR GRAVEDIGGER CRITICAL - SIX FEET UNDER", "counter": "4 CLOSE GRAVEDIGGER CRITICAL - LAST RITES"},
					"horseman": {"crit": "3 FAR HEADLESS HORSEMAN CRITICAL - JACK-O'-LANTERN", "counter": "4 CLOSE HEADLESS HORSEMAN CRITICAL - REAPING WHEEL"},
					"executioner": {"crit": "3 FAR EXECUTIONER CRITICAL - THE LONG WALK", "counter": "4 CLOSE EXECUTIONER CRITICAL - THE SENTENCE"},
					"slinger": {"crit": "3 SLINGER CRITICAL - WHIRLWIND SLING", "counter": "4 SLINGER CRITICAL - STONE RAIN"},
					"amazon": {"crit": "3 FAR AMAZON CRITICAL - JAVELIN GALLOP", "counter": "4 CLOSE AMAZON CRITICAL - HIGH LEAP"},
					"centauress": {"crit": "3 FAR CENTAURESS CRITICAL - BUCKLER RUSH", "counter": "4 CLOSE CENTAURESS CRITICAL - DANCE OF HOOVES"},
					"hussar": {"crit": "3 FAR HUSSAR CRITICAL - WINGED CHARGE", "counter": "4 CLOSE HUSSAR CRITICAL - PENNANT WHIRL"},
					"hoplite": {"crit": "3 FAR HOPLITE CRITICAL - PHALANX", "counter": "4 CLOSE HOPLITE CRITICAL - SHIELD AND SPEAR"},
					"deepcaller": {"crit": "3 FAR DEEP CALLER CRITICAL - CALL OF THE DEEP", "counter": "4 CLOSE DEEP CALLER CRITICAL - THE LURE"},
					"kunoichi": {"crit": "3 FAR KUNOICHI CRITICAL - WHIRLWIND SNARE", "counter": "4 CLOSE KUNOICHI CRITICAL - SHADOW SICKLE"},
					"sohei": {"crit": "3 FAR SOHEI CRITICAL - BELL OF THE MOUNTAIN", "counter": "4 CLOSE SOHEI CRITICAL - WATERWHEEL"},
					"mistress": {"crit": "3 FAR MISTRESS CRITICAL - MAKE THEM DANCE", "counter": "4 CLOSE MISTRESS CRITICAL - KNEEL"},
					"zulu": {"crit": "3 FAR ZULU CRITICAL - HORNS OF THE BUFFALO", "counter": "4 CLOSE ZULU CRITICAL - SHIELD HOOK"},
					"artificer": {"crit": "3 ARTIFICER CRITICAL - CLOCKWORK BARRAGE", "counter": "4 ARTIFICER CRITICAL - LIGHTNING TETHER"},
					"inquisitor": {"crit": "3 FAR INQUISITOR CRITICAL - BRAND OF JUDGEMENT", "counter": "4 CLOSE INQUISITOR CRITICAL - VERDICT"},
					"bard": {"crit": "3 FAR BARD CRITICAL - CRESCENDO", "counter": "4 CLOSE BARD CRITICAL - DISCORD"},
					"magigirl": {"crit": "3 FAR MAGICAL GIRL CRITICAL - STARFALL TRANSFORMATION", "counter": "4 CLOSE MAGICAL GIRL CRITICAL - HEART BURST"},
					"dmagigirl": {"crit": "3 FAR MAGICAL GIRL CRITICAL - STARFALL TRANSFORMATION", "counter": "4 CLOSE MAGICAL GIRL CRITICAL - HEART BREAK"},
					"birdrider": {"crit": "3 FAR BIRD RIDER CRITICAL - GALE STRIDE", "counter": "4 CLOSE BIRD RIDER CRITICAL - BEAK AND BLADE"},
					"gunslinger": {"crit": "3 GUNSLINGER CRITICAL - FAN THE HAMMER", "counter": "4 GUNSLINGER CRITICAL - HIGH NOON"},
					"martial": {"crit": "3 FAR MARTIAL ARTIST CRITICAL - SOARING KICK", "counter": "4 CLOSE MARTIAL ARTIST CRITICAL - RISING STORM"},
					"crossbow": {"crit": "3 CROSSBOW CRITICAL - AEGIS SHOT", "counter": "4 CROSSBOW CRITICAL - FIRE QUARREL"},
					"bayonet": {"crit": "3 FAR FUSILIER CRITICAL - FIRE AND CHARGE", "counter": "4 CLOSE FUSILIER CRITICAL - BUTT AND BAYONET"},
					"lizard": {"crit": "3 FAR LIZARDFOLK CRITICAL - SWAMP RUSH", "counter": "4 CLOSE LIZARDFOLK CRITICAL - VENOM FANG"},
					"goblin": {"crit": "3 FAR GOBLIN CRITICAL - BOMB AND BASH", "counter": "4 CLOSE GOBLIN CRITICAL - HEAD HACKER"},
					"bearrider": {"crit": "3 FAR BEAR RIDER CRITICAL - URSINE CHARGE", "counter": "4 CLOSE BEAR RIDER CRITICAL - MAUL AND SPEAR"},
					"nightlady": {"crit": "3 FAR NIGHT LADY CRITICAL - MOONLIT LASH", "counter": "4 CLOSE NIGHT LADY CRITICAL - MIDNIGHT WALTZ"},
					"musketeer": {"crit": "3 FAR MUSKETEER CRITICAL - VOLLEY AND ADVANCE", "counter": "4 CLOSE MUSKETEER CRITICAL - CAPE AND RIPOSTE"},
					"janissary": {"crit": "3 FAR JANISSARY CRITICAL - THUNDER VOLLEY", "counter": "4 CLOSE JANISSARY CRITICAL - POINT BLANK"},
					"einherjar": {"crit": "3 FAR EINHERJAR CRITICAL - STORMWING DIVE", "counter": "4 CLOSE EINHERJAR CRITICAL - WINGED JUDGMENT"},
					"camelsword": {"crit": "3 FAR CAMEL WARRIOR CRITICAL - DESERT MIRAGE", "counter": "4 CLOSE CAMEL WARRIOR CRITICAL - CRESCENT MOON"},
					"dragoon": {"crit": "3 FAR DRAGOON CRITICAL - SKYFALL LANCE", "counter": "4 CLOSE DRAGOON CRITICAL - WYRMFIRE LANCE"},
					"pirate": {"crit": "3 FAR PIRATE CRITICAL - BOARDING SWING", "counter": "4 CLOSE PIRATE CRITICAL - PARROT AMBUSH"},
					"jester": {"crit": "3 FAR JESTER CRITICAL - KNIFE CASCADE", "counter": "4 CLOSE JESTER CRITICAL - GRAND FINALE"},
					"harlequin": {"crit": "3 FAR JESTER CRITICAL - KNIFE CASCADE", "counter": "4 CLOSE JESTER CRITICAL - GRAND FINALE"},
					"minotaur": {"crit": "3 FAR MINOTAUR CRITICAL - LABYRINTH CHARGE", "counter": "4 CLOSE MINOTAUR CRITICAL - HORN TOSS"},
					"ninja": {"crit": "3 FAR NINJA CRITICAL - SHADOW STRIKE", "counter": "4 CLOSE NINJA CRITICAL - SHADOW CLONES"},
					"fishrider": {"crit": "3 FAR FISH RIDER CRITICAL - TIDAL HARPOON", "counter": "4 CLOSE FISH RIDER CRITICAL - MAELSTROM"},
					"flail": {"crit": "3 FAR FLAIL KNIGHT CRITICAL - IRON COMET", "counter": "4 CLOSE FLAIL KNIGHT CRITICAL - CHAIN STORM"},
					"reindeer": {"crit": "3 FAR REINDEER CRITICAL - AURORA CHARGE", "counter": "4 CLOSE REINDEER CRITICAL - ANTLER FURY"},
					"gladiator": {"crit": "3 FAR GLADIATOR CRITICAL - LION'S LEAP", "counter": "4 CLOSE GLADIATOR CRITICAL - CROWD PLEASER"},
					"psychic": {"crit": "3 FAR PSYCHIC CRITICAL - MIND HURL", "counter": "4 CLOSE PSYCHIC CRITICAL - PSYCHIC CRUSH"},
					"reaper": {"crit": "3 FAR REAPER CRITICAL - REAPING CRESCENT", "counter": "4 CLOSE REAPER CRITICAL - GRIM HARVEST"},
					"dragon": {"crit": "3 FAR DRAGON CRITICAL - SKYFALL FANGS", "counter": "4 CLOSE DRAGON CRITICAL - INFERNO MAW"},
					"wolf": {"crit": "3 FAR WOLF CRITICAL - HUNTING LEAP", "counter": "4 CLOSE WOLF CRITICAL - PACK FRENZY"},
					"direwolf": {"crit": "3 FAR WOLF CRITICAL - HUNTING LEAP", "counter": "4 CLOSE WOLF CRITICAL - PACK FRENZY"},
					"bear": {"crit": "3 FAR BEAR CRITICAL - MAULING CHARGE", "counter": "4 CLOSE BEAR CRITICAL - SAVAGE MAUL"},
					"polarbear": {"crit": "3 FAR BEAR CRITICAL - MAULING CHARGE", "counter": "4 CLOSE BEAR CRITICAL - SAVAGE MAUL"},
					"armormage": {"crit": "3 ARMOR MAGE CRITICAL - RAMPART PILLARS", "counter": "4 ARMOR MAGE CRITICAL - RAMPART PILLARS"},
					"armorstaff": {"crit": "3 FAR ARMOR STAFF CRITICAL - IRON TEMPEST", "counter": "4 CLOSE ARMOR STAFF CRITICAL - POLE QUAKE"},
					"armorsword": {"crit": "3 FAR ARMOR SWORD CRITICAL - IRONCLAD RUSH", "counter": "4 CLOSE ARMOR SWORD CRITICAL - BASTION STRIKE"},
					"armorbow": {"crit": "3 ARMOR ARCHER CRITICAL - SIEGE SHOT", "counter": "4 ARMOR ARCHER CRITICAL - SIEGE SHOT"},
					"armoraxe": {"crit": "3 FAR ARMOR AXE CRITICAL - FORTRESS CLEAVE", "counter": "4 CLOSE ARMOR AXE CRITICAL - EARTHSPLITTER"},
					"armor": {"crit": "3 FAR ARMOR CRITICAL - FORTRESS CHARGE", "counter": "4 CLOSE ARMOR CRITICAL - IRON CRUSH"},
					"seaelfwitch": {"crit": "3 FAR SEA ELF WITCH CRITICAL - WATERSPOUT", "counter": "4 CLOSE SEA ELF WITCH CRITICAL - MORAY"},
					"snowelf": {"crit": "3 FAR SNOW ELF MAIDEN CRITICAL - FIRST SNOW", "counter": "4 CLOSE SNOW ELF MAIDEN CRITICAL - WINTER ROSE"},
					"starelf": {"crit": "3 FAR STAR ELF SHAMAN CRITICAL - THE GREAT BEAR", "counter": "4 CLOSE STAR ELF SHAMAN CRITICAL - LITTLE STAR"},
					"greenelf": {"crit": "3 GREEN ELF CRITICAL - HORNETS NEST", "counter": "4 GREEN ELF CRITICAL - FLYTRAP"},
					"slinghorse": {"crit": "3 SLING RIDER CRITICAL - RUNNING SHOT", "counter": "4 SLING RIDER CRITICAL - PARTING SHOT"},
					"harrier": {"crit": "3 HARRIER CRITICAL - STOOP VOLLEY", "counter": "4 HARRIER CRITICAL - WINGBEAT"},
					"unicorn": {"crit": "3 FAR UNICORN MAIDEN CRITICAL - MOONLIT LANCE", "counter": "4 CLOSE UNICORN MAIDEN CRITICAL - HORN TOSS"},
					"pegasusmage": {"crit": "3 FAR PEGASUS SAGE CRITICAL - EYE OF THE STORM", "counter": "4 CLOSE PEGASUS SAGE CRITICAL - GALE WINGS"},
					"yukionna": {"crit": "3 FAR YUKI-ONNA CRITICAL - WHITEOUT", "counter": "4 CLOSE YUKI-ONNA CRITICAL - COLD KISS"},
					"dagger": {"crit": "3 FAR ROGUE CRITICAL - VANISH STEP", "counter": "4 CLOSE ROGUE CRITICAL - DAGGER FLURRY"},
					"rapier": {"crit": "3 FAR FENCER CRITICAL - FLECHE", "counter": "4 CLOSE FENCER CRITICAL - FLOURISH PIERCE"},
					"katana": {"crit": "3 FAR SAMURAI CRITICAL - QUICKDRAW", "counter": "4 CLOSE SAMURAI CRITICAL - SWALLOW RETURN"},
				}[_cls(doer)][sc]
		if sc == "crit" and (CRITS.get(doer.cls, {}).get("open_far", false) or doer.weapon_type in ["spear", "dagger", "rapier", "katana", "sabre", "holystaff"] or doer.henshin or doer.mime or doer.frankenstein or doer.knuckleduster or doer.hussite or doer.lumberjack or doer.abomination or doer.troll or doer.fairylady or doer.orc or doer.jiangshi or doer.fairy or doer.cyclops or doer.ogre or doer.hobgoblin or doer.seaelf or doer.lowelf or doer.capoeirista or doer.varangian or doer.luchador or doer.sharktooth or doer.falxman or doer.hwarang or doer.nihang or doer.agojie or doer.shotelai or doer.chasqui or doer.opera or doer.trooper or doer.paladin or doer.bear or doer.wolf or doer.dragon or doer.werewolf or doer.pirate or doer.janissary or doer.nightlady or doer.lizard or doer.goblin or doer.martial or doer.magigirl or doer.bard or doer.inquisitor or doer.merchant or doer.elder or doer.gnome or doer.zulu or doer.mistress or doer.kunoichi or doer.plaguedoc or doer.ringmaster or doer.yeti or doer.monk or doer.landsknecht or doer.adventurer or doer.pharaoh or doer.druid or doer.deathknight or doer.blacksmith or doer.judge or doer.demon or doer.succubus or doer.acrobat or doer.necromancer or doer.merman or doer.lamia or doer.balrog or doer.hoplite or doer.executioner or doer.oni or doer.caveman or doer.angel or doer.fury or (doer.harpy and doer.valkyrie) or doer.banshee or doer.slimegirl or doer.gorgon or doer.siren or doer.alchemist or doer.gravedigger or doer.miner or doer.minoknight or doer.horseknight or doer.demonlord or doer.saboteur or doer.maori or doer.archmage or doer.skald or doer.abyssal or doer.kooka or doer.onmyoji or doer.koboldshaman or doer.faceless or doer.lizbandit or doer.golem or (doer.skeleton and not doer.skelarcher and not doer.skelpirate) or doer.wuxia or doer.matador or doer.poledancer or doer.prisoner or doer.muaythai or doer.rajput or doer.vamphunter or doer.lionman or doer.zombie or doer.mummy or doer.urumi or doer.snailknight or doer.eaglewarrior or doer.fallen or doer.dryad or doer.cossack or doer.gnomeng or doer.sasquatch or doer.xiaolin or doer.drider or doer.meteorhammer or doer.draugr or doer.katar or ((doer.armored or doer.mounted) and not doer.weapon_type in ["bow", "magitek"])):
			# after a dodge the units are still (nearly) "close" for these, so
			# the far crit would barely travel: open with it straight
			# from the starting positions instead
			plan = [[player, enemy, "melee", "crit"], [enemy, player, "melee", "hit"], [player, enemy, "melee", "hit"]]
		if doer == enemy:
			for s in plan:
				var tmp = s[0]
				s[0] = s[1]
				s[1] = tmp
	var turns := 0
	for s in plan:
		turns += 1
		if await _turn(s):
			break
	active = null
	in_fight = false
	if skipping == 1 or (skipping == 2 and not match_on):
		_end_skip()  # stop on the final blow, so the winner is seen
	if match_on:
		await _round_end()
	if sc == "random":
		if battle_result == "":
			battle_result = "d"  # the turns ran out with both still standing
		_record_battle("fights", player, enemy, battle_result)
		if "--log" in OS.get_cmdline_user_args():
			print("SEED %d ROUND %d %s %d VS %s %d STAGE %s %s TURNS %d RESULT %s" % [battle_seed, maxi(match_round, 1),
				player.display_name, player.hp, enemy.display_name, enemy.hp, stage, look, turns, battle_result])
	if skipping == 2 and match_done:
		_end_skip()  # the skipped match is over: its last round and result stay up
	await wait(70)
	await _tween_fade(1.0, 24)
	await wait(10)


## Best of X: one match of match_len rounds (then Sudden Death rounds while it is tied),
## the same two fighters on the same stage throughout. Each round is a "random" battle
## (run_scene), which scores itself through _round_result() when it ends. The match is
## over once match_done is set. It runs through the mode runner, so it can be resumed.
func _run_match() -> void:
	await _run_mode({"kind": "bestof", "len": match_len})


## The mode runner, which every mode with several fights goes through. mode is a Dictionary:
## "kind", the mode's settings, and once a fight is done its progress. After every fight but the
## last it is saved to MODE_FILE (with RULES_VERSION), so the title screen can resume it; a
## finished mode deletes the file. Between fights the standings show (_mode_standings).
## Each kind supplies four steps, matched on "kind": _mode_begin (start or restore), _mode_fight
## (one fight, then write its progress into mode), _mode_over, _mode_finish.
## Kinds: "bestof" (settings: "len"), "koth" (King of the Hill; "size", the number of fighters, 0 =
## the whole pool), "robin" and "bracket" (tournaments, see _robin_start and _bracket_start), and
## "replay" (one archived tournament fight again). The mode modes also take "stages" (stage_rule).
func _run_mode(mode: Dictionary) -> void:
	run_mode = mode
	_mode_begin(mode)
	var args := OS.get_cmdline_user_args()
	var stop_i := args.find("--stop-after")  # `-- --stop-after N`: quit once N fights are saved, as if closed (tests)
	var fought := 0
	if mode["kind"] in ["robin", "bracket"] and not bool(mode.get("over", false)):
		# a tournament opens (or resumes) on its bracket or table, so the field is seen before the first fight
		if mode["kind"] == "bracket":
			mode["round_done"] = true  # (the full bracket view, not the box after a single fight)
		await _mode_standings(mode)
	while true:
		await _mode_fight(mode)
		if _mode_over(mode):
			break
		_mode_save(mode)
		fought += 1
		if stop_i >= 0 and stop_i + 1 < args.size() and fought >= int(args[stop_i + 1]):
			get_tree().quit()
			return
		await _mode_standings(mode)
	_mode_clear_save()
	await _mode_finish(mode)
	run_mode = {}


## Start a mode, or put back the state of a saved one (its "done" is above 0).
func _mode_begin(mode: Dictionary) -> void:
	match mode["kind"]:
		"bestof":
			match_len = int(mode["len"])
			match_on = true
			match_keep = false
			match_round = 0
			match_p_wins = 0
			match_e_wins = 0
			match_draws = 0
			match_log.clear()
			match_done = false
			if int(mode.get("done", 0)) > 0:
				match_round = int(mode["done"])
				match_p_wins = int(mode["p_wins"])
				match_e_wins = int(mode["e_wins"])
				match_draws = int(mode["draws"])
				match_log = (mode["log"] as Array).duplicate()
				_mode_restore_battle(mode)
		"robin":
			if not mode.has("fights"):
				_robin_start(mode)
		"bracket":
			if not mode.has("rounds"):
				_bracket_start(mode)
		"koth":
			if int(mode.get("done", 0)) == 0:
				_koth_start(mode)
			else:
				battle_seed = int(mode["seed"])
				battle_rng.state = int(String(mode["rng"]))
				replayed = bool(mode.get("replayed", false))


## One fight of the mode, then its progress written into mode.
func _mode_fight(mode: Dictionary) -> void:
	match mode["kind"]:
		"bestof":
			match_round += 1
			round_over = false
			round_winner = null
			await run_scene("random")
			match_keep = true  # every round after the first
			mode["done"] = match_round
			mode["p_wins"] = match_p_wins
			mode["e_wins"] = match_e_wins
			mode["draws"] = match_draws
			mode["log"] = match_log.duplicate()
			_mode_keep_battle(mode)
		"koth":
			await _koth_fight(mode)
		"robin":
			await _robin_fight(mode)
		"bracket":
			await _bracket_fight(mode)
		"replay":
			replayed = true  # a replay is not added to the records
			var r := await _play_pairing(mode["p"], mode["e"], int(mode["len"]), int(mode["seed"]), mode.get("stages", []), bool(mode.get("decisive", false)))
			banner = "SAME RESULT" if r == mode.get("r", "") else "A DIFFERENT RESULT"
			if "--log" in OS.get_cmdline_user_args():
				print("REPLAY ", "SAME" if r == mode.get("r", "") else "DIFFERENT", " ", r)
			banner_t = 2.0
			await wait(90)
			mode["over"] = true


func _mode_over(mode: Dictionary) -> bool:
	match mode["kind"]:
		"bestof":
			return match_done
		"koth", "robin", "bracket", "replay":
			return bool(mode["over"])
	return true


func _mode_finish(mode: Dictionary) -> void:
	match mode["kind"]:
		"bestof":
			var won := "d" if match_p_wins == match_e_wins else ("p" if match_p_wins > match_e_wins else "e")
			_record_battle("matches", player, enemy, won)
			match_on = false
			match_keep = false
		"robin", "bracket":
			banner = "%s\nWINS" % (foes[mode["champ"]] as Fighter).class_title
			banner_t = 2.5
			_archive_mode(mode)
			standings = mode
			await wait(300)
			standings = {}
		"koth":
			banner = "%s\nIS KING" % (foes[mode["champ"]] as Fighter).class_title
			banner_t = 2.5
			standings = mode
			await wait(240)
			standings = {}


## Into mode: what the next fight needs to go on exactly as if the game had stayed open: the two
## fighters, the stage and look, the seed, and battle_rng's state.
func _mode_keep_battle(mode: Dictionary) -> void:
	mode["p"] = player.cls
	mode["e"] = enemy.cls
	mode["stage"] = stage
	mode["look"] = look
	mode["seed"] = battle_seed
	mode["rng"] = str(battle_rng.state)  # (as text: JSON would round a 64-bit number)
	mode["replayed"] = replayed


## The other way: put the fighters, stage, look, seed and battle_rng back from mode.
func _mode_restore_battle(mode: Dictionary) -> void:
	enemy = foes[mode["e"]]
	player = allies[mode["p"]]
	for f in foes.values():
		f.visible = f == enemy
	for f in allies.values():
		f.visible = f == player
	stage = mode["stage"]
	_set_look(mode["look"])
	battle_seed = int(mode["seed"])
	battle_rng.state = int(String(mode["rng"]))
	replayed = bool(mode.get("replayed", false))
	match_keep = true


## The file a mode saves to (headless test runs use their own, so they never touch a real save).
func _mode_file() -> String:
	return MODE_FILE.replace(".json", "_headless.json") if DisplayServer.get_name() == "headless" else MODE_FILE


func _mode_save(mode: Dictionary) -> void:
	mode["rules"] = RULES_VERSION
	var f := FileAccess.open(_mode_file(), FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(mode))


func _mode_clear_save() -> void:
	if FileAccess.file_exists(_mode_file()):
		DirAccess.remove_absolute(_mode_file())


## The saved mode, or {} if there is none, it is unreadable, or it was saved under other rules.
func _mode_load() -> Dictionary:
	if not FileAccess.file_exists(_mode_file()):
		return {}
	var got = JSON.parse_string(FileAccess.get_file_as_string(_mode_file()))
	if not got is Dictionary or int(got.get("rules", 0)) != RULES_VERSION or not got.has("kind"):
		return {}
	for id in [got.get("p", ""), got.get("e", "")] + got.get("order", []) + got.get("fighters", []):
		if id != "" and not id in CLASSES:
			return {}  # a class that is gone
	if got["kind"] == "bestof" and not got.get("stage", "") in STAGE_MODES:
		return {}
	return got


## A saved mode in a few words, for the title's RESUME line.
func _mode_label(mode: Dictionary) -> String:
	match mode["kind"]:
		"bestof":
			return "BEST OF %d  %d-%d AFTER %d" % [int(mode["len"]), int(mode["e_wins"]), int(mode["p_wins"]), int(mode["done"])]
		"koth":
			return "KING OF THE HILL  FIGHT %d/%d" % [int(mode["done"]) + 1, int(mode["fights"])]
		"robin":
			return "ROUND ROBIN %d  FIGHT %d/%d" % [(mode["fighters"] as Array).size(), int(mode["next"]) + 1, (mode["fights"] as Array).size()]
		"bracket":
			return "BRACKET %d  %s" % [(mode["fighters"] as Array).size(), _bracket_round_name(mode, (mode["rounds"] as Array).size() - 1)]
	return String(mode["kind"]).to_upper()


## King of the Hill, at the start: seed the hill (a typed or replayed seed, else a fresh one) and
## draw its fighters' order from the pool with battle_rng. The first two open; after that the winner
## stays and the next in line replaces the loser, so nobody comes back. Every fight then carries on
## the same battle_rng stream, so the seed replays the whole hill.
func _koth_start(mode: Dictionary) -> void:
	_seed_battle()
	var cast: Array = _pool_ids().duplicate()
	for i in range(cast.size() - 1, 0, -1):
		var j := battle_rng.randi_range(0, i)
		var tmp = cast[i]
		cast[i] = cast[j]
		cast[j] = tmp
	var n := int(mode.get("size", 0))
	if n < 2 or n > cast.size():
		n = cast.size()
	mode["order"] = cast.slice(0, n)
	mode["fights"] = n - 1
	mode["p"] = cast[0]
	mode["e"] = cast[1]
	mode["next"] = 2
	mode["champ"] = ""
	mode["streak"] = 0
	mode["best"] = ["", 0]  # the longest reign so far: class id, wins
	mode["done"] = 0
	mode["log"] = []
	mode["over"] = n < 2


## One King of the Hill fight: the champion (if any) opens, then the winner stays and the loser
## makes way for the next in line. A draw keeps the champion (or, in the first fight, the player
## side) and sends the challenger out; it does not add to the reign.
func _koth_fight(mode: Dictionary) -> void:
	var p: String = mode["p"]
	var e: String = mode["e"]
	player = allies[p]
	enemy = foes[e]
	for f in foes.values():
		f.visible = f == enemy
	for f in allies.values():
		f.visible = f == player
	var champ: String = mode["champ"]
	first_striker = null if champ == "" else (player if champ == p else enemy)
	match_keep = true  # run_scene keeps these two and does not reseed
	_roll_stage(mode.get("stages", []))
	await run_scene("random")
	match_keep = false
	first_striker = null
	var r := battle_result
	var winner := p if r == "p" else (e if r == "e" else (champ if champ != "" else p))
	var loser := e if winner == p else p
	if r == "d":
		mode["streak"] = int(mode["streak"])  # a draw: the reign neither grows nor ends
	elif winner == champ:
		mode["streak"] = int(mode["streak"]) + 1
	else:
		mode["streak"] = 1
	mode["champ"] = winner
	if int(mode["streak"]) > int(mode["best"][1]):
		mode["best"] = [winner, int(mode["streak"])]
	_record_reign(winner, int(mode["streak"]))
	mode["done"] = int(mode["done"]) + 1
	mode["log"].append([p, e, r])
	var order: Array = mode["order"]
	if int(mode["next"]) < order.size():
		mode["p" if loser == p else "e"] = order[int(mode["next"])]
		mode["next"] = int(mode["next"]) + 1
	else:
		mode["over"] = true
	mode["seed"] = battle_seed
	mode["rng"] = str(battle_rng.state)
	mode["replayed"] = replayed


## A tournament fight's own seed, from the tournament's seed and the fight's place in it, so any
## fight can be replayed alone (the archive) and nothing depends on the order fights were played in.
func _fight_seed(mode: Dictionary, where: String) -> int:
	return _mix_seed("%d %s %s" % [int(mode["seed"]), mode["kind"], where])


## A well-spread 31-bit seed from any text (Godot's own string hash gives near neighbours for texts
## that differ only at the end, like "fight 1" and "fight 2").
func _mix_seed(text: String) -> int:
	return text.sha256_text().left(8).hex_to_int() & 0x7fffffff


## The fighters a tournament draws: the pool (or everyone), shuffled with battle_rng, then the first n
## (n < 2 or past the pool means all of them).
func _draw_fighters(n: int) -> Array:
	var cast: Array = _pool_ids().duplicate()
	for i in range(cast.size() - 1, 0, -1):
		var j := battle_rng.randi_range(0, i)
		var tmp = cast[i]
		cast[i] = cast[j]
		cast[j] = tmp
	if n < 2 or n > cast.size():
		n = cast.size()
	return cast.slice(0, n)


## One tournament pairing (or a replay of one): p on the player side, e on the foe side, from its
## own seed, on a stage rolled from stages: a single battle (len 0) or a Best of len match. With
## decisive, a drawn single battle is fought again until someone wins, up to 9 times (then it stays a
## draw): each time from a new seed made from this one, and opened by whoever did not open the last
## (Vantage, if only one has it, still opens). Returns "p", "e" or "d".
func _play_pairing(p: String, e: String, len: int, seed: int, stages: Array, decisive: bool) -> String:
	for f: Fighter in foes.values() + allies.values():
		f.unmimic()
	player = allies[p]
	enemy = foes[e]
	for f in foes.values():
		f.visible = f == enemy
	for f in allies.values():
		f.visible = f == player
	var keep_len := match_len
	var r := "d"
	for tries in 10 if decisive and len <= 0 else 1:
		battle_seed = seed if tries == 0 else _mix_seed("%d again %d" % [seed, tries])
		battle_rng.seed = battle_seed
		if tries > 0:
			first_striker = player if tries % 2 == 0 else enemy  # the first fight's opener was the player
		_roll_stage(stages)
		match_keep = true  # run_scene keeps these two and does not reseed
		if len <= 0:
			await run_scene("random")
			r = battle_result
		else:
			match_len = len
			match_on = true
			match_round = 0
			match_p_wins = 0
			match_e_wins = 0
			match_draws = 0
			match_log.clear()
			match_done = false
			while not match_done:
				match_round += 1
				round_over = false
				round_winner = null
				await run_scene("random")
			r = "d" if match_p_wins == match_e_wins else ("p" if match_p_wins > match_e_wins else "e")
			_record_battle("matches", player, enemy, r)
			match_on = false
		match_keep = false
		if r != "d":
			break
	first_striker = null
	match_len = keep_len
	return r


## Round robin, at the start (settings: "size", "legs", "len", "stages"): draw the fighters, then
## every pairing "legs" times, in rounds made with the circle method so nobody waits long (the
## second leg swaps sides). Each fight is {"p", "e", "seed", "r"}; "r" is "" until it is fought.
func _robin_start(mode: Dictionary) -> void:
	_seed_battle()
	mode["seed"] = battle_seed
	mode["replayed"] = replayed
	var ids := _draw_fighters(int(mode.get("size", 8)))
	mode["fighters"] = ids
	var ring: Array = ids.duplicate()
	if ring.size() % 2 == 1:
		ring.append("")  # a bye: whoever meets it sits that round out
	var fights: Array = []
	for leg in maxi(1, int(mode.get("legs", 1))):
		var arr: Array = ring.duplicate()
		for rnd in arr.size() - 1:
			for i in arr.size() / 2:
				var a: String = arr[i]
				var b: String = arr[arr.size() - 1 - i]
				if a == "" or b == "":
					continue
				if (rnd + i + leg) % 2 == 1:
					var tmp := a
					a = b
					b = tmp
				fights.append({"p": a, "e": b, "r": ""})
			arr.insert(1, arr.pop_back())  # the circle turns; the first stays put
	for i in fights.size():
		fights[i]["seed"] = _fight_seed(mode, "fight %d" % i)
	mode["fights"] = fights
	mode["next"] = 0
	mode["over"] = ids.size() < 2
	mode["champ"] = ""


## One round robin fight. After the last, the table decides: if first place is still tied after
## head-to-head and wins, sudden-death fights (decisive single battles) settle it: the first two
## tied, then the winner against the next tied, and so on.
func _robin_fight(mode: Dictionary) -> void:
	var fights: Array = mode["fights"]
	var f: Dictionary = fights[int(mode["next"])]
	replayed = bool(mode.get("replayed", false))
	var playoff := bool(f.get("playoff", false))
	f["r"] = await _play_pairing(f["p"], f["e"], 0 if playoff else int(mode.get("len", 0)), int(f["seed"]), mode.get("stages", []), playoff)
	mode["next"] = int(mode["next"]) + 1
	if int(mode["next"]) < fights.size():
		return
	if playoff:
		var w: String = f["p"] if f["r"] != "e" else f["e"]  # (a draw even after re-fights: the player side goes on)
		var left: Array = mode.get("playoff_left", [])
		if left.is_empty():
			mode["champ"] = w
			mode["over"] = true
		else:
			_robin_add_playoff(mode, w, left.pop_front())
			mode["playoff_left"] = left
		return
	var tied := _robin_tied_first(mode)
	if tied.size() < 2:
		mode["champ"] = _robin_table(mode)[0][0]
		mode["over"] = true
	else:
		mode["playoff_left"] = tied.slice(2)
		_robin_add_playoff(mode, tied[0], tied[1])


func _robin_add_playoff(mode: Dictionary, a: String, b: String) -> void:
	var fights: Array = mode["fights"]
	fights.append({"p": a, "e": b, "r": "", "playoff": true, "seed": _fight_seed(mode, "playoff %d" % fights.size())})


## The round robin table, best first: rows [class id, played, wins, draws, losses, points]. 3 points
## for a win, 1 for a draw. Ties: points between the tied fighters only (head-to-head), then wins,
## then the draw order. Playoff fights do not count here.
func _robin_table(mode: Dictionary) -> Array:
	var rows := {}
	for id: String in mode["fighters"]:
		rows[id] = [id, 0, 0, 0, 0, 0]
	for f: Dictionary in mode["fights"]:
		if f["r"] == "" or f.get("playoff", false):
			continue
		for side in [["p", f["p"]], ["e", f["e"]]]:
			var row: Array = rows[side[1]]
			row[1] += 1
			if f["r"] == "d":
				row[3] += 1
				row[5] += 1
			elif f["r"] == side[0]:
				row[2] += 1
				row[5] += 3
			else:
				row[4] += 1
	var order: Array = mode["fighters"]
	var out: Array = rows.values()
	out.sort_custom(func(a: Array, b: Array) -> bool:
		if a[5] != b[5]:
			return a[5] > b[5]
		var ha := _robin_h2h(mode, a[0], a[5])
		var hb := _robin_h2h(mode, b[0], b[5])
		if ha != hb:
			return ha > hb
		if a[2] != b[2]:
			return a[2] > b[2]
		return order.find(a[0]) < order.find(b[0]))
	return out


## Head-to-head: the points id took from fights against the others on the same points (pts).
func _robin_h2h(mode: Dictionary, id: String, pts: int) -> int:
	var same := {}
	var table := {}
	for f: Dictionary in mode["fights"]:
		if f["r"] == "" or f.get("playoff", false):
			continue
		for side in [["p", f["p"]], ["e", f["e"]]]:
			table[side[1]] = int(table.get(side[1], 0)) + (1 if f["r"] == "d" else (3 if f["r"] == side[0] else 0))
	for k in table:
		if table[k] == pts:
			same[k] = true
	var got := 0
	for f: Dictionary in mode["fights"]:
		if f["r"] == "" or f.get("playoff", false):
			continue
		var other := ""
		var mine := ""
		if f["p"] == id:
			other = f["e"]
			mine = "p"
		elif f["e"] == id:
			other = f["p"]
			mine = "e"
		if other == "" or not same.has(other):
			continue
		got += 1 if f["r"] == "d" else (3 if f["r"] == mine else 0)
	return got


## Everyone level with the leader on points, head-to-head and wins (a tie the table cannot break).
func _robin_tied_first(mode: Dictionary) -> Array:
	var table := _robin_table(mode)
	var top: Array = table[0]
	var key := [top[5], _robin_h2h(mode, top[0], top[5]), top[2]]
	var out: Array = []
	for row: Array in table:
		if [row[5], _robin_h2h(mode, row[0], row[5]), row[2]] == key:
			out.append(row[0])
	return out


## Bracket, at the start (settings: "size", "len", "seeding", "stages"): order the fighters by the
## seeding ("random": shuffled; "sim": by tools/balance win rate; "pool": the pool's own order), place
## them in the usual seeded slots (1 meets the last, and 1 and 2 can only meet in the final), and fill
## the rest with byes, which go to the top seeds. "rounds" holds each round's matches,
## {"a", "b", "w", "r", "seed"}: a is the better seed and fights on the player side.
func _bracket_start(mode: Dictionary) -> void:
	_seed_battle()
	mode["seed"] = battle_seed
	mode["replayed"] = replayed
	var ids := _draw_fighters(int(mode.get("size", 16)))
	match String(mode.get("seeding", "random")):
		"sim":
			var rates := _sim_rates()
			var cast := _pool_ids()
			ids.sort_custom(func(a: String, b: String) -> bool:
				var x := float(rates.get(a, 50.0))
				var y := float(rates.get(b, 50.0))
				return x > y or (x == y and cast.find(a) < cast.find(b)))
		"pool":
			var cast := _pool_ids()
			var by_pool: Array = fighter_pool.filter(func(id: String) -> bool: return id in ids)
			for id: String in cast:
				if id in ids and not id in by_pool:
					by_pool.append(id)
			ids = by_pool
	mode["fighters"] = ids
	var slots := 2
	while slots < ids.size():
		slots *= 2
	mode["slots"] = slots
	var order := _bracket_order(slots)
	var first: Array = []
	for k in slots / 2:
		var sa: int = order[2 * k]
		var sb: int = order[2 * k + 1]
		var a: String = ids[sa - 1] if sa <= ids.size() else ""
		var b: String = ids[sb - 1] if sb <= ids.size() else ""
		if sb < sa:
			var tmp := a
			a = b
			b = tmp
		var m := {"a": a, "b": b, "w": "", "r": "", "seed": _fight_seed(mode, "r0 m%d" % k)}
		if a == "" or b == "":
			m["w"] = a if b == "" else b  # a bye
		first.append(m)
	mode["rounds"] = [first]
	mode["over"] = ids.size() < 2
	mode["champ"] = ids[0] if ids.size() == 1 else ""
	mode["round_done"] = false
	_bracket_advance(mode)


## The seed in each slot of a bracket of n (a power of two), top to bottom: 1, n, n/2+1, n/2...
func _bracket_order(n: int) -> Array:
	var order := [1, 2]
	while order.size() < n:
		var next: Array = []
		var m: int = order.size() * 2 + 1
		for s: int in order:
			next.append(s)
			next.append(m - s)
		order = next
	return order


## Once every match of the last round has a winner, the next round is drawn from them (or the
## champion is crowned). Byes pass straight through.
func _bracket_advance(mode: Dictionary) -> void:
	var rounds: Array = mode["rounds"]
	while true:
		var last: Array = rounds[rounds.size() - 1]
		for m: Dictionary in last:
			if m["w"] == "":
				return
		if last.size() == 1:
			mode["champ"] = last[0]["w"]
			mode["over"] = true
			return
		var next: Array = []
		for k in last.size() / 2:
			var m := {"a": last[2 * k]["w"], "b": last[2 * k + 1]["w"], "w": "", "r": "",
				"seed": _fight_seed(mode, "r%d m%d" % [rounds.size(), k])}
			if m["a"] == "" or m["b"] == "":
				m["w"] = m["a"] if m["b"] == "" else m["b"]
			next.append(m)
		rounds.append(next)


## One bracket match: the first unplayed match of the current round. Decisive: a drawn single battle
## is fought again, and a draw that still stands sends the better seed (a) through.
func _bracket_fight(mode: Dictionary) -> void:
	var rounds: Array = mode["rounds"]
	var cur: Array = rounds[rounds.size() - 1]
	replayed = bool(mode.get("replayed", false))
	for m: Dictionary in cur:
		if m["w"] != "":
			continue
		m["r"] = await _play_pairing(m["a"], m["b"], int(mode.get("len", 0)), int(m["seed"]), mode.get("stages", []), true)
		m["w"] = m["b"] if m["r"] == "e" else m["a"]  # a is on the player side; a draw that stands sends a through
		mode["last"] = m.duplicate()
		break
	var before := rounds.size()
	_bracket_advance(mode)
	mode["round_done"] = rounds.size() != before or bool(mode["over"])


## A round's name: FINAL, SEMIFINALS, QUARTERFINALS, else ROUND N.
func _bracket_round_name(mode: Dictionary, r: int) -> String:
	var left: int = int(mode["slots"]) >> r  # fighters at the start of round r
	match left:
		2: return "FINAL"
		4: return "SEMIFINALS"
		8: return "QUARTERFINALS"
	return "ROUND %d" % (r + 1)


## Point the bracket view at the next match: from the round before it, scrolled to it.
func _bracket_focus(mode: Dictionary) -> void:
	var rounds: Array = mode["rounds"]
	var cols := 0
	var n: int = mode["slots"]
	while n > 1:
		n /= 2
		cols += 1
	cols += 1  # (the champion's column)
	# the round before the current one comes first, so it shows how this round's fighters got here
	# (or further left, if the last five rounds fit from there)
	bracket_col = maxi(0, mini(rounds.size() - 2, cols - 5))
	bracket_top = 0
	var cur: Array = rounds[rounds.size() - 1]
	for k in cur.size():
		if cur[k]["w"] == "":
			# entries of the shown round that lead to this match
			var span := 1 << (rounds.size() - 1 - bracket_col)
			bracket_top = maxi(0, k * 2 * span - 6)
			break
	var entries: int = int(mode["slots"]) >> bracket_col
	bracket_top = clampi(bracket_top, 0, maxi(0, entries - 16))


## Every fight a tournament has played, in order, each ready to replay as a "replay" mode:
## {"kind", "p", "e", "len", "seed", "stages", "decisive", "r", "label"}.
func _tourney_fights(mode: Dictionary) -> Array:
	var out: Array = []
	var base := {"kind": "replay", "stages": mode.get("stages", []), "len": int(mode.get("len", 0))}
	if mode["kind"] == "robin":
		var fights: Array = mode["fights"]
		for i in fights.size():
			var f: Dictionary = fights[i]
			if f["r"] == "":
				continue
			var po := bool(f.get("playoff", false))
			var one := base.duplicate()
			one.merge({"p": f["p"], "e": f["e"], "seed": int(f["seed"]), "decisive": po, "r": f["r"],
				"label": ("PLAYOFF" if po else "FIGHT %d" % (i + 1))})
			if po:
				one["len"] = 0
			out.append(one)
	elif mode["kind"] == "bracket":
		var rounds: Array = mode["rounds"]
		for r in rounds.size():
			for m: Dictionary in rounds[r]:
				if m["r"] == "":
					continue  # unplayed, or a bye
				var one := base.duplicate()
				one.merge({"p": m["a"], "e": m["b"], "seed": int(m["seed"]), "decisive": true, "r": m["r"],
					"label": _bracket_round_name(mode, r)})
				out.append(one)
	return out


## A tournament's header line: ROUND ROBIN - FIGHT 5/28 (or PLAYOFF), BRACKET - QUARTERFINALS.
func _tourney_caption(mode: Dictionary) -> String:
	if mode["kind"] == "robin":
		var fights: Array = mode["fights"]
		var i := mini(int(mode["next"]), fights.size() - 1)
		if fights[i].get("playoff", false):
			return "ROUND ROBIN - PLAYOFF"
		return "ROUND ROBIN - FIGHT %d/%d" % [i + 1, fights.size()]
	return "BRACKET - " + _bracket_round_name(mode, (mode["rounds"] as Array).size() - 1)


## The sim's win % for each class (SIM_RATES_FILE), for "sim" seeding; {} if the file is missing.
func _sim_rates() -> Dictionary:
	if not FileAccess.file_exists(SIM_RATES_FILE):
		return {}
	var got = JSON.parse_string(FileAccess.get_file_as_string(SIM_RATES_FILE))
	return got if got is Dictionary else {}


## Keep a finished tournament in ARCHIVE_DIR (headless runs: ARCHIVE_DIR + "_headless"), named by
## when it ended, so the title's archive page can show it and replay its fights.
func _archive_mode(mode: Dictionary) -> void:
	var dir := ARCHIVE_DIR + ("_headless" if DisplayServer.get_name() == "headless" else "")
	DirAccess.make_dir_recursive_absolute(dir)
	mode["rules"] = RULES_VERSION
	mode["ended"] = Time.get_datetime_string_from_system()
	var path := "%s/%d_%s.json" % [dir, int(Time.get_unix_time_from_system()), mode["kind"]]
	var n := 1
	while FileAccess.file_exists(path):
		path = "%s/%d_%s_%d.json" % [dir, int(Time.get_unix_time_from_system()), mode["kind"], n]
		n += 1
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(mode))
	if "--log" in OS.get_cmdline_user_args():
		print("ARCHIVED ", path)


## Between a mode's fights: the standings on the black screen, for about 2 seconds (none while skipping).
## Tournaments stay up longer (a bracket round's end longest), and there the arrow keys pan the
## view and hold it up until Enter (see battle.gd). `-- --skip` runs show none.
func _mode_standings(mode: Dictionary) -> void:
	if skipping > 0 or "--skip" in OS.get_cmdline_user_args():
		return
	var frames := 120
	if mode["kind"] == "robin":
		frames = 210
	elif mode["kind"] == "bracket":
		frames = 300 if mode.get("round_done", false) else 120
		_bracket_focus(mode)
	standings = mode
	standings_hold = false
	standings_go = false
	var el := 0
	while not standings_go and (standings_hold or el < frames):
		await wait(1)
		el += 1
	standings = {}


## Enter: run the battle (kind 1) or the rest of the Best of X match (kind 2) hidden, silent and
## at SKIP_SPEED. The rolls come from battle_rng, so the outcome is the one watching would show.
func _start_skip(kind: int) -> void:
	skipping = kind
	banner_t = 0.0
	if Engine.time_scale > 0.0:  # (paused stays paused; unpausing picks up the skip speed)
		Engine.time_scale = _time_scale()


## Back to watching: normal speed, and the result banner put back up (it flashed by while skipped).
func _end_skip() -> void:
	skipping = 0
	if Engine.time_scale > 0.0:
		Engine.time_scale = _time_scale()
	if battle_result != "" and banner != "":
		banner_t = 2.2


## Random-battle records, loaded from RECORDS_FILE the first time they are needed:
## {"fights": {class id: [wins, losses, draws]}, "matches": {...}} (a Best of X round counts in
## fights, the whole match in matches).
func _load_records() -> void:
	if records_loaded:
		return
	records_loaded = true
	records = {"fights": {}, "matches": {}, "koth": {}}
	if FileAccess.file_exists(RECORDS_FILE):
		var got = JSON.parse_string(FileAccess.get_file_as_string(RECORDS_FILE))
		if got is Dictionary:
			for k in ["fights", "matches", "koth"]:
				if got.get(k) is Dictionary:
					records[k] = got[k]


## Add one result (r: "p", "e" or "d") to both classes' records in the "fights" or "matches"
## table, and save. Left out: mirror matches (a class can only score against itself), replays of a
## seed (the same fight again), and headless runs (tests).
func _record_battle(table: String, p: Fighter, e: Fighter, r: String) -> void:
	if p.cls == e.cls or replayed or DisplayServer.get_name() == "headless":
		return
	_load_records()
	var tab: Dictionary = records[table]
	for side in [[p, "p"], [e, "e"]]:
		var id: String = side[0].cls
		var row: Array = (tab.get(id, [0, 0, 0]) as Array).map(func(x): return int(x))  # (JSON reads numbers back as floats)
		row[0 if r == side[1] else (2 if r == "d" else 1)] += 1
		tab[id] = row
	var f := FileAccess.open(RECORDS_FILE, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(records))


## King of the Hill: keep a class's longest reign (wins in a row as champion) in the records'
## "koth" table. Left out, like _record_battle: replays of a seed and headless runs.
func _record_reign(id: String, wins: int) -> void:
	if replayed or DisplayServer.get_name() == "headless" or wins <= 0:
		return
	_load_records()
	var tab: Dictionary = records.get("koth", {})
	if wins > int(tab.get(id, 0)):
		tab[id] = wins
		records["koth"] = tab
		var f := FileAccess.open(RECORDS_FILE, FileAccess.WRITE)
		if f:
			f.store_string(JSON.stringify(records))


## Forget every record (Ctrl+Delete twice in a battle) and save the empty tables.
func _clear_records() -> void:
	records = {"fights": {}, "matches": {}, "koth": {}}
	records_loaded = true
	var f := FileAccess.open(RECORDS_FILE, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(records))


## The settings kept between runs (SETTINGS_FILE): speed, HP bar style, layout, the title's
## Best of X length, the fighter pool and RANDOM N. Headless runs neither load nor save them, so
## tests always see the defaults.
func _load_settings() -> void:
	if settings_loaded:
		return
	settings_loaded = true
	if DisplayServer.get_name() == "headless" or not FileAccess.file_exists(SETTINGS_FILE):
		return
	var got = JSON.parse_string(FileAccess.get_file_as_string(SETTINGS_FILE))
	if not got is Dictionary:
		return
	game_speed = clampi(int(got.get("speed", game_speed)), 0, SPEEDS.size() - 1)
	hp_style = clampi(int(got.get("hp", hp_style)), 0, HP_STYLES.size() - 1)
	shorts = bool(got.get("shorts", shorts))
	title_koth = maxi(0, int(got.get("koth", title_koth)))
	title_robin = clampi(int(got.get("robin", title_robin)), 2, 64)
	title_bracket = maxi(0, int(got.get("bracket", title_bracket)))
	tourney_len = int(got.get("tlen", tourney_len)) if int(got.get("tlen", tourney_len)) in [0, 3, 5, 7] else 0
	robin_legs = clampi(int(got.get("legs", robin_legs)), 1, 2)
	bracket_seeding = String(got.get("seeding", bracket_seeding)) if got.get("seeding", "") in ["random", "sim", "pool"] else bracket_seeding
	stage_rule = String(got.get("stagerule", stage_rule))
	if int(got.get("bo", title_bo)) in [3, 5, 7]:
		title_bo = int(got.get("bo", title_bo))
	pool_n = clampi(int(got.get("pool_n", pool_n)), 2, CLASSES.size())
	fighter_pool.clear()
	for id in got.get("pool", []):
		if id in CLASSES:
			fighter_pool.append(id)


func _save_settings() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var f := FileAccess.open(SETTINGS_FILE, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({"speed": game_speed, "hp": hp_style, "shorts": shorts, "bo": title_bo, "koth": title_koth, "robin": title_robin,
			"bracket": title_bracket, "tlen": tourney_len, "legs": robin_legs, "seeding": bracket_seeding, "stagerule": stage_rule,
			"pool": fighter_pool, "pool_n": pool_n}))


## A class's record as "W12 L4 D1", or "" if it has no random battles yet.
func _record_line(id: String) -> String:
	_load_records()
	var row: Array = records["fights"].get(id, [])
	if row.is_empty():
		return ""
	return "W%d L%d D%d" % [int(row[0]), int(row[1]), int(row[2])]


## The ROUND Y/X and FIGHT! flashes that open a round (SUDDEN DEATH once the rounds run out).
func _round_intro() -> void:
	sfx("click", 0.8)
	banner = "SUDDEN DEATH" if match_round > match_len else "ROUND %d/%d" % [match_round, match_len]
	banner_t = 1.0
	await wait(60)
	sfx("click", 1.3)
	banner = "FIGHT!"
	banner_t = 0.7
	await wait(40)


## After a round's last blow: a round that never reported (the turn limit ran out) is a
## draw, and a match that this round decided is named.
func _round_end() -> void:
	if not round_over:
		banner = _round_result(null)
		banner_t = 2.2
	await wait(60)
	if match_done and match_round <= match_len:
		banner = _match_banner(round_winner)
		banner_t = 2.2
		await wait(60)


## One attack turn.
## Every roll that can change the outcome (and the random picks of fighter, stage and look) uses
## battle_rng, seeded from battle_seed once per random battle or Best of X match, so a seed replays
## the same fight. Visual rolls use rng and never decide anything.
## A frozen or Cancelled unit loses it (see FREEZE and CANCEL). Then, before anything
## else, ABSCOND may roll: no attack at all, the attacker flees and the battle ends in
## a draw. It only rolls while the attacker is CORNERED: at half HP or less, with less
## HP than the foe's shown DMG, while the foe has more HP than the attacker's shown DMG
## (never at 0 HP, so never on a Hurrah).
## 0. In random battles the to-hit roll happens as the turn starts. A miss
##    can still become a hit: LOCK-IN (passive) adds +30 HIT at half HP or
##    less, PERFECTION the same at full HP, then DEADEYE may roll to make it
##    connect anyway. A hit then rolls CRT: the defender's VETERAN halves it.
##    WRATH: at half HP or less, a hit that did not crit becomes a critical.
##    ALL-OUT: the same, at full HP. BLOODTHIRST: the same, against a foe at
##    half HP or less. SHOCK: the same, against a foe at full HP.
##    Only the turn's first blow; not Again or follow-ups. Never for a Dulled
##    attacker (see DULL).
##    VETERAN halves these sure criticals too: half the time, a plain hit.
##    HYPE's CRT 100 (see below) is halved by Veteran the same way.
##    FAVOR: at half HP or less, every %-chance skill rolls at double chance.
##    BRAVADO: the same, at full HP. FINISHER: the same, while the foe is at
##    half HP or less. AWE: the same, while the foe is at full HP. These four
##    stack: each one that applies doubles the chance again, and SURGE (below)
##    triples it on top, up to 100.
##    PURSUIT adds +30 HIT against a foe at half HP or less, ASSAY against a
##    foe at full HP. HIT bonuses stack: Lock-In + Pursuit is +60 HIT.
##    HEADSHOT rolls before all that, on any attack: the blow is a sure
##    critical that no dodge skill can avoid and Veteran cannot soften
##    (Aegis, Parry and Endure still apply). Not inside Astra/Triforce/Aether.
## 1. Activation skills (Petrify > Silencer > Detonate > Astra > Aether > Triforce > Roulette >
##    Bane > Eclipse > Sever > Meteor > Topple > Luna > Ignis > Nox > Reversal >
##    Karma > Grudge > Terra > Sol, at most one) are
##    checked when an attack that will connect begins. A skill that would do
##    nothing here does not roll at all, so the next one in line gets the
##    chance (see _wasted).
##      ASTRA: five strikes in a row, each rolled to hit and chaining stances.
##      TRIFORCE: like Astra, but three strikes.
##      AETHER: two strikes, the first with Sol, the second with Luna.
##      ROULETTE: a number from 0 to 9 decides the blow, each equally likely.
##             Like Bane, it never procs when a normal blow would leave the
##             defender on 1 HP or less.
##             0: a normal blow, and if the defender survives it, half of it
##                (at least 1) hits the attacker too. It can kill; Poise stops it.
##             1: exactly 1 damage.   2: double damage.   3: Triforce.
##             4: Sol.   5: Astra.   6: Luna.
##             7: exactly 77 damage. Only Aegis, Absorb and Reflect block it;
##                Endure and Miracle still save.
##             8: a normal blow, and if it is not dodged the attacker heals to
##                full HP, even if it is blocked.   9: Bane.
##             4, 6 and 8 may do nothing extra (Sol at full HP, Luna with magic).
##      BANE:  the blow leaves the defender on 1 HP. It never procs when a
##             normal blow would do as much, or would kill.
##      ECLIPSE: like Luna, and adds the defender's DEF on top.
##      Luna and Eclipse also cancel the defender's passive damage reduction
##      (Ward, Phase, Grit, Dread, Zen, Dominate, not Aegis or Parry); Aether's Luna strike too.
##      SEVER: the blow takes half the defender's max HP, so it finishes a
##             foe at half HP or less. It never procs when a normal blow
##             would do as much.
##      METEOR: 1.5x damage (a Meteor critical is 3x).
##      TOPPLE: adds the gap between the two max HPs, whichever side is
##              bigger (nothing between equals).
##      LUNA:  ignores the defender's DEF.
##      IGNIS: adds the attacker's own DEF to the damage.
##      NOX:   adds the attacker's CRT to the damage.
##      REVERSAL: adds the defender's own attack (DMG) to the damage.
##      KARMA: adds all of the attacker's missing HP to the damage.
##      GRUDGE: the same, but only half the missing HP.
##      TERRA: the opposite of Grudge: adds half the attacker's current HP.
##      Ignis, Nox, Topple, Reversal, Karma, Grudge and Terra add to the blow
##      before a critical doubles it and Meteor and the 1.5x bonuses multiply it.
##      SOL:   heals the attacker by the damage dealt.
##      SILENCER: the blow is simply fatal. Only a dodge, Aegis, Absorb or Reflect
##             stops it. Absorb heals, and Reflect throws back, what the blow would
##             have done without Silencer, not the kill.
##      DETONATE: only while the attacker is cornered (see ABSCOND above).
##             The blow is an explosion: 2x damage, never a critical (a Wrath,
##             Headshot or other critical becomes a plain hit), ignoring DEF and
##             the passive reductions as Luna does. The 1.5x bonuses, Momentum,
##             Spite and Disarm still apply. It can be dodged, and Aegis, Absorb,
##             Reflect, Parry and Riposte meet it as they meet any blow; the
##             defender's Endure, Miracle and Revive still save them. Whatever
##             happens, the attacker then drops to 0 HP, and their Revive,
##             Hurrah, Miracle and Endure do nothing. Nothing answers the blow
##             (no Reflect or Riposte damage, Counter, Rally, Echo, Leech...),
##             and the defender's Hurrah does not come: the attacker is gone.
##             Both out: a draw.
##      PETRIFY: no blow at all: the foe turns to stone where they stand and
##               the battle ends, won, with them still alive. No dodge,
##               Aegis or Miracle stops it, and it overrides Freeze. Mirror turns it back.
##    LEECH is passive: every blow that deals damage heals the
##    attacker by a quarter of it (at least 1), Astra and Again strikes too.
##    ECHO is passive too: every blow that deals damage is followed by an
##    aftershock of a quarter of it (at least 1). Aegis, Parry and Miracle
##    do not stop it, and it can kill.
##    ENCORE is Echo as a roll, and at full strength: after a blow that deals
##    damage and leaves the defender standing, it may land a second time for the
##    same damage. As with Echo, Aegis, Parry and Miracle do not stop it, Poise
##    does, and it can kill. A blow with an Encore has no Echo.
##    WRATH is not a roll: at half HP or less every hit becomes a critical.
##    DESPERADO, not a roll either: at half HP or less every blow does 1.5x.
##    IMPACT: the same, at full HP. CRUSH: the same, against a foe at half HP
##    or less. RATTLE: the same, against a foe at full HP as the blow begins.
##    PENDULUM, passive: every second blow the attacker lands this battle (the
##    2nd, 4th, 6th...) does 1.5x. Dodged blows do not count, blocked ones do.
##    All these 1.5x bonuses multiply together, and with Meteor.
##    MOMENTUM, passive: every blow does +2 for each blow the attacker has
##    already landed this battle (never resets; dodged blows do not count).
##    RALLY, the defender's, passive: after a blow that hurts them (and they
##    survive), they heal a quarter of it (at least 1), before Echo.
##    WARD, the defender's, no roll: magic does half damage (after Aegis;
##    Silencer, Luna and Eclipse ignore it).
##    PHASE: physical blows (anything that is not magic) do a third less. The same
##    skills ignore it, and so do criticals and attackers who have Phase too.
##    GRIT, the defender's, no roll: at half HP or less blows do half damage
##    (after Aegis, Ward and Phase, before Parry; Silencer, Luna and Eclipse ignore it).
##    DREAD: the same, while the defender is at full HP as the blow begins.
##    ZEN: the same, while the attacker is at full HP as the blow begins.
##    DOMINATE: the same, while the attacker is at half HP or less.
##    POISE, passive: its owner is hurt by nothing but attacks. Echo, Counter,
##    Thorn, Reflect and Riposte do no damage to them (a Reflected blow is still
##    stopped, a Riposted one still halved), Sap does nothing, Equality does
##    not lower them, and Cancel, Disarm, Hex, Freeze and Seal do not stick.
##    Petrify still works. (Mirror, below, does stop it.)
##    MIRROR, passive: the foe's skill effects bounce back at them, for what the owner
##    would have lost. Two Mirrors cancel out: everything works as if neither had it.
##      Echo, Encore, Counter, Thorn, Reflect and Riposte hurt the foe instead (their Reflect
##      still blocks the blow, their Riposte still halves it). Any of them can kill, and the
##      foe's Revive and Hurrah answer as usual.
##      Cancel, Disarm, Hex, Dull, Freeze and Seal land on the foe, and do not roll if they
##      would do nothing there. A Freeze off a Mirror ends the foe's turn at once (a draw if
##      both are now frozen). Sap costs the foe a quarter of the owner's HP, so it can kill.
##      Equality: the foe takes the damage the owner would have. If they survive, they then
##      rise to the owner's HP, as against Poise.
##      Chaos (the foe's): the owner's results, still rolled at the odds for a Chaos owner's
##      foe, land on the Chaos owner after their own. They go by that fighter's own HP; an
##      Equality among them meets the Mirror as above.
##      Petrify: the Petrify user turns to stone, and loses.
##      Omen and Blight: the foe loses 1/8 of the owner's max HP (never the last HP).
##    The foe's Poise stops all of that but Petrify. The owner's own skills are never turned:
##    not their Chaos, Blight or a Roulette 0. Deathmatch works as usual too. With
##    Poise as well, Mirror comes first.
##    EMULATE, passive: its owner can use every skill the foe has, as well as their own, for as
##    long as the foe has it: one that is grayed out is out of reach until a Surge gives it back,
##    and all of them are if Emulate itself is Sealed. "Has a skill" anywhere in these rules
##    includes borrowing it, so where both having one cancels it out (Mimic, Vantage, Phase,
##    Mirror), Emulate cancels it.
##      An EMULATE label pops above a borrowed skill's own whenever one comes into play.
##      A %-chance skill rolls at the foe's chance, with the owner's own boosts (borrowed ones too).
##      One both have rolls twice, the owner's chance then the foe's, and procs once at most.
##      Passive and conditional skills do not stack with the owner's own copy.
##      Revive and Hurrah: the owner's own copy goes first. Using the foe's grays it out for the
##      foe, so whoever drops first gets it. With one of each, both can be used.
##      Seal grays out the foe's skills, the borrowed ones with them. Surge gives back only the
##      owner's own. Two Emulates each borrow just what the other really has.
##    AEGIS belongs to the defender: it can nullify any connecting blow
##    (rolled per strike, so also inside Astra and Again).
##    ABSORB, the defender's: like Aegis (rolled after it), and they heal
##    the damage the blow would have done.
##    REFLECT, the defender's: like Aegis (rolled after Absorb), and the
##    damage the blow would have done goes back to the attacker (it can kill).
##    PARRY, also the defender's: the weapon catches the blow, half damage.
##    RIPOSTE, the defender's, rolled after Parry: the same, and the half it
##    caught goes back to the attacker if the defender survives (it can kill).
##    MIRACLE, the defender's last resort: a blow that would kill leaves
##    them on 1 HP instead (only if they have more than 1 HP left).
##    REVIVE, passive, once a battle: a fighter who drops to 0 HP comes back at a
##    quarter of their max HP (at least 1), and the skill grays out. It comes after
##    Endure and Miracle, so it is not wasted, and works on any death: also Echo,
##    Counter, Thorn, Reflect and Riposte, but not Silencer or Petrify. The turn
##    goes on, and a revived defender counts as having survived the blow.
##    Grayed-out skills (see SEAL too) do nothing for the rest of the battle,
##    unless a SURGE gives them back.
##    HURRAH, passive, once a battle: a fighter who drops to 0 HP gets one last
##    attack before they fall, and the skill grays out. It is a turn of its own,
##    with all its rolls, Wrath, activation skills and Again (but not Cancel
##    and the rest of step 3, unless they have healed). It works on any death
##    but Silencer and Petrify, after Revive, unless they are frozen, have a
##    Cancel pending or face a foe who is at 0 HP too. If Sol, Leech or Roulette lifts
##    them above 0 HP, they stay up and the turn goes on. If not, they fall after it;
##    a Counter, Thorn, Reflect or Riposte that hurts them ends it at once,
##    and so does a Roulette 0.
##    DRAW: a battle that ends with both fighters out (at 0 HP or petrified) has
##    no winner. A Hurrah or a Detonate can do that; an Abscond is a draw too, and
##    so is both fighters frozen (see FROZEN).
##    RESOLVE, the defender's too: at half HP or less, some of the blows that
##    would connect are dodged instead (rolled per strike). The chance is double
##    the attacker's chance to miss, at most 50%: their shown hit plus 30 for each
##    Lock-In, Perfection, Pursuit or Assay that applies (at most 100), so a sure
##    hit is never dodged this way. Boosters do not raise it.
##    GRACE: the same, but only while the defender is at full HP.
##    ALERT: the same, but only while the attacker is at full HP.
##    PREDATOR: the same, but only while the attacker is at half HP or less.
##    A unit with several of these rolls each one that applies.
##    SIDESTEP: a %-chance dodge at any HP.
##    LUCK: four small rolls at its own %-chance (Favor and the like double each).
##    Attacking: a missed blow connects (after Deadeye), and a plain hit
##    becomes a critical (Veteran may halve that). Defending: a blow that
##    would connect is dodged (after Sidestep; Deadeye cancels it), and a
##    critical that would land, sure ones included, is a plain hit. Not
##    against Headshot, which is sure.
##    DEADEYE also rolls against a Resolve/Grace/Alert/Predator/Sidestep dodge and cancels it.
##    Sol, Leech, Rally, Thorn, Echo and Counter go by the whole blow, not the HP
##    actually lost: a kill or an Endure/Miracle save does not shrink them (the
##    damage pop-up shows it too).
##    ENDURE: not a roll. A blow that would kill a defender who was at full
##    HP leaves them on 1 HP instead (Silencer ignores it, as it does Miracle).
##    THORN, the defender's, passive: after a blow that hurts them (and they
##    survive), a quarter of it (at least 1) goes back to the attacker, after
##    Rally and before Echo. It can kill.
##    COUNTER, the defender's: after a blow that hurts them (and they
##    survive), the same damage goes straight back to the attacker.
##    REGEN, the defender's: after a blow that hurts them (and they
##    survive, after any Counter), they may heal back to full HP.
##    Then, still after a blow that hurts them and that they survive:
##    EQUALITY, if they have less HP than the attacker: both go to the
##    average of the two HPs, capped at the lower max HP (Poise: the attacker
##    keeps their HP, and the defender rises to it, capped at their own max).
##    SPITE: their blows do double for the rest of the battle (applied like
##    Disarm). FOCUS: their hit chance doubles (applied like Hex, at most 100).
##    HYPE: their CRT is 100 for the rest of the battle. Spite and Disarm
##    cancel out, whichever comes second, as do Focus and Hex, and Hype and
##    Dull: then the unit has neither. Each rolls only while its owner lacks it. Focus does not proc
##    at a shown HIT of 100, Hype at a shown CRT of 100, Hex at a shown HIT of 0,
##    Disarm at a shown DMG of 1 or less.
##    SURGE: their %-chance skills roll at triple chance for the rest of the
##    battle, on top of Favor and the like's doubles. It does not roll if they
##    have no other %-chance skill, or have already Surged. Becoming Surged also
##    gives back every grayed-out skill (Sealed ones, a spent Revive or Hurrah),
##    each at its own chance, and so lifts a Seal.
##    DEATHMATCH: gives Spite to both fighters (one who is Disarmed just loses the
##    Disarm; one with Spite already gains nothing). It does not roll if both
##    have Spite. The foe's Poise does not stop it.
##    CHAOS, last: for each fighter, Spite/Disarm, Focus/Hex and Hype/Dull each
##    roll one of three results: the buff, the debuff, or nothing. For the Chaos
##    owner these are 2/5, 1/5 and 2/5; for the foe, 1/5, 2/5 and 2/5. A result
##    goes on as the skill would put it on: the opposite one cancels it out, one
##    already there stays, and one that could not proc (Hype at a shown CRT of
##    100 and the like) does nothing. Then, for each fighter alike, Surge/Seal/
##    nothing rolls 4/9, 2/9, 3/9 (a Surge gives back their grayed-out skills, a
##    Seal ends a Surge; one that could not proc does nothing), then an HP roll:
##    Sap (a quarter of their HP, at 4 HP or more) / full heal / Equality (only
##    for the one with less HP) / Bane (down to 1 HP) / nothing, 4:4:4:1:8 for
##    the owner and 10:2:1:2:8 for the foe (one that could not apply does
##    nothing; none of them touches a fighter at 0 HP), and Freeze/nothing
##    1/10, 9/10 (not on one already frozen). A fighter with Poise rolls nothing. It
##    can proc any number of times in a battle. A Chaos Freeze on the attacker ends
##    their turn at once: no more strikes, no Again, no Cancel and the rest.
##    FROZEN units (see Freeze) skip their turns and cannot dodge: every attack on
##    them hits, with no hit roll at all (so Lock-In, Deadeye and the like never
##    pop), and no Resolve, Grace, Alert, Predator, Sidestep or Luck. Every blow that
##    lands on a unit already frozen as it began (not a miss), after all the procs
##    above, thaws them half the time. A unit that dies frozen shatters first. If
##    both fighters are frozen after that thaw roll, nobody can act again: a draw.
## 2. Afterwards AGAIN may grant one immediate extra attack (no re-proc).
## 3. Finally, if any blow of the turn connected, CANCEL may seal the
##    defender's next attack: that turn is skipped. One pending Cancel at most.
##    Then DISARM may halve the defender's damage for the rest of the battle
##    (the whole blow, at least 1, before Aegis/Parry and the like), and
##    HEX may halve their hit chance (after evasion; Lock-In and the like
##    still add their +30 on top), and DULL may stop them landing criticals at all:
##    their CRT is 0, and Wrath, All-Out, Bloodthirst, Shock and their own Luck
##    make no criticals (Headshot still does). It does not proc on a foe with
##    no CRT and none of those skills. Each sticks once and never rolls again.
##    Then FREEZE may freeze the defender (not one already frozen), and SAP
##    may take a quarter of the HP they have left (never below 4 HP, so it
##    never kills). Last, SEAL may gray out every skill the defender has left;
##    it does not roll if there are none. It also ends a Surge. What those skills
##    already did (Spite, Focus, Hype, a pending Cancel, Disarm...) stays.
## OMEN (passive) and BLIGHT (passive) are not part of a turn: as a random
## battle starts, after Mimic and before Vantage, Omen takes 1/8 of the foe's max HP and
## Blight 1/8 of both fighters' (at least 1 each, never the last HP). Every copy
## triggers, the player's first, so two Blights take 2/8 from each. Poise blocks both.
## VANTAGE (passive) is not part of a turn: in a random battle its owner
## opens, unless the foe has Vantage too (then the player does, as usual).
## BEST OF X (the M key: 3, 5 or 7, random battles only): the same two fighters and stage
## fight round after round, each round a full random battle from full HP. ROUND Y/X and
## FIGHT! open each one. The player opens round 1, the foe round 2, and so on (Vantage, if
## only one has it, opens every round). A draw (both out, Abscond, stone) scores nobody.
## The match ends once one side leads by more than the rounds left. If the X rounds end
## tied, Sudden Death rounds follow and the first outright round win takes the match.
## TOURNAMENTS (title screen): a drawn single-battle bracket fight, or a round robin playoff, is
## fought again from full HP, opened by whoever did not open the drawn one (Vantage still applies).
## KING OF THE HILL (title screen): the fighters' order is drawn from the pool once; the winner
## stays and the next in line replaces the loser, so no one fights twice, each fight from full HP
## on a stage rolled as usual. The champion opens every fight, whichever side it is on (Vantage,
## if only one has it, still opens). A draw keeps the champion and sends the challenger out.
## MIMIC (passive) is not part of a turn either: as a random battle starts,
## before Vantage, its owner takes the foe's shape: their look, poses, weapon,
## basic attacks and criticals, and their DMG, HIT, CRT, DEF and EVA. HP, max
## HP, skills and name stay the owner's own. Nothing happens if the foe has
## Mimic too. The owner is back in their own shape for the next battle.
## Random battles roll procs for real; scripted scenes only proc when the plan
## entry forces it through its options dictionary (5th element):
##   {"skill": "luna"}, {"skill": "astra", "astra": [outcomes...]},
##   {"skill": "triforce", "triforce": [outcomes...]} (with either, "strike_mods": [mods, ...]
##   forces procs strike by strike, e.g. [{"chaos": true, "thaw": true}] on the first), {"again": "hit"},
##   {"skill": "wrath"} (still needs the HP condition), {"aegis": true},
##   {"parry": true}, {"miracle": true} (still needs a lethal blow),
##   {"resolve": true} / {"grace": true} / {"alert": true} /
##   {"predator": true} / {"lock-in": true} (still need the HP
##   condition), {"deadeye": true} (on a "miss"), {"counter": true}, {"cancel": true},
##   {"perfection": true} (on a "miss"), {"all-out": true} (on a "hit"),
##   {"veteran": true} (on a "crit"), {"sidestep": true}, {"favor": true}
##   (pops Favor with the forced skill, still needs the HP condition),
##   {"bravado": true} (likewise), {"echo": true}, {"regen": true},
##   {"pursuit": true} (on a "miss"), {"bloodthirst": true} (on a "hit"),
##   {"assay": true} (on a "miss"), {"shock": true} (on a "hit"),
##   {"finisher": true} / {"awe": true} (like favor),
##   {"headshot": true}, {"skill": "aether", "aether": [outcomes...]},
##   {"momentum": true}, {"rally": true}, {"absorb": true}, {"reflect": true},
##   {"disarm": true}, {"hex": true}, {"thorn": true}, {"riposte": true},
##   {"equality": true}, {"spite": true}, {"focus": true}, {"hype": true},
##   {"surge": true}, {"deathmatch": true}, {"seal": true},
##   {"freeze": true}, {"sap": true}, {"thaw": true} (a frozen defender thaws),
##   {"encore": true}, {"leech": true}, {"skill": "roulette", "roulette": number},
##   {"skill": "abscond"} / {"skill": "detonate"} (still need the attacker cornered),
##   {"dull": true}, {"chaos": true} (its results are rolled, unless "chaos_rolls" gives six:
##   0 buff, 1 debuff, 2 nothing, the owner's Spite/Focus/Hype pairs then the foe's; then up to four
##   more, the owner's Surge/Seal (0 Surge, 1 Seal, 2 nothing) and Freeze (0 Freeze, 1 nothing), then
##   the foe's, then the owner's HP roll and the foe's (0 Sap, 1 full heal, 2 Equality, 3 Bane,
##   4 nothing); left out, those do nothing; put it on
##   the foe's turn, as Chaos procs when its owner survives a blow). A scripted Hurrah needs no forcing, and is a plain hit (Wrath applies).
func _turn(s: Array) -> bool:
	var a: Fighter = s[0]
	var d: Fighter = s[1]
	var kind: String = s[2]
	var outcome: String = s[3]
	var opts: Dictionary = s[4] if s.size() > 4 else {}
	var rolling := current == "random"
	if a.frozen:
		# Freeze: the turn is lost (a pending Cancel waits for a turn they could take)
		await _frozen_turn(a)
		return false
	if cancelled.has(a):
		cancelled.erase(a)
		await _cancelled(a, d)
		return false
	# Abscond: no attack at all: the cornered attacker flees, and the battle is a draw
	var forced: String = opts.get("skill", "")
	if _has(a, "abscond") and _cornered(a, d) and (forced == "abscond" or (forced == "" and _proc(a, "abscond"))):
		active = a
		await _skill_proc(a, "abscond")
		await _abscond(a, d)
		return true
	landed = false
	var sure := false  # Wrath, All-Out, Bloodthirst or Shock made this blow a critical (Veteran may soften it)
	if outcome == "roll":
		outcome = await _attack_roll(a, d)
	elif outcome == "miss" and opts.get("lock-in", false) and _locked_in(a):
		await _skill_proc(a, "lock-in")
		outcome = "hit"
	elif outcome == "miss" and opts.get("perfection", false) and _perfect(a):
		await _skill_proc(a, "perfection")
		outcome = "hit"
	elif outcome == "hit" and opts.get("all-out", false) and _all_out(a):
		await _skill_proc(a, "all-out")
		outcome = "crit"
		sure = true
	elif outcome == "crit" and opts.get("veteran", false) and _has(d, "veteran"):
		await _veteran(d)
		outcome = "hit"
	elif outcome == "miss" and opts.get("deadeye", false) and _has(a, "deadeye"):
		await _skill_proc(a, "deadeye")
		outcome = "hit"
	elif outcome == "miss" and opts.get("pursuit", false) and _pursuing(a, d):
		await _skill_proc(a, "pursuit")
		outcome = "hit"
	elif outcome == "hit" and opts.get("bloodthirst", false) and _bloodthirsty(a, d):
		await _skill_proc(a, "bloodthirst")
		outcome = "crit"
		sure = true
	elif outcome == "miss" and opts.get("assay", false) and _assaying(a, d):
		await _skill_proc(a, "assay")
		outcome = "hit"
	elif outcome == "hit" and opts.get("shock", false) and _shocking(a, d):
		await _skill_proc(a, "shock")
		outcome = "crit"
		sure = true
	if opts.get("headshot", false) and _has(a, "headshot"):
		await _skill_proc(a, "headshot")
		outcome = "headshot"
	var skill: String = opts.get("skill", "")
	# Wrath: at half HP or less, every hit becomes a critical
	# (a Dulled attacker gets none of these sure criticals)
	if outcome == "hit" and not a.dulled and _has(a, "wrath") and a.hp * 2 <= a.max_hp and (rolling or skill == "wrath"):
		await _skill_proc(a, "wrath")
		outcome = "crit"
		sure = true
	# All-Out (at full HP), Bloodthirst (foe at half HP or less) and Shock (foe
	# at full HP) do the same
	# (scripted scenes force them with their opts above)
	elif outcome == "hit" and rolling and not a.dulled and _all_out(a):
		await _skill_proc(a, "all-out")
		outcome = "crit"
		sure = true
	elif outcome == "hit" and rolling and not a.dulled and _bloodthirsty(a, d):
		await _skill_proc(a, "bloodthirst")
		outcome = "crit"
		sure = true
	elif outcome == "hit" and rolling and not a.dulled and _shocking(a, d):
		await _skill_proc(a, "shock")
		outcome = "crit"
		sure = true
	# Veteran halves a sure critical too: half the time it is a plain hit
	if sure and _has(d, "veteran") and ((rolling and battle_rng.randi_range(0, 99) < 50)
			or (not rolling and opts.get("veteran", false))):
		await _veteran(d)
		outcome = "hit"
	# Luck, the defender's, also softens a sure critical (a Headshot stays sure)
	if sure and outcome == "crit" and rolling and _proc(d, "luck"):
		await _skill_proc(d, "luck")
		outcome = "hit"
	if skill in ["wrath", "abscond"] or (skill == "detonate" and not _cornered(a, d)):
		skill = ""  # (an Abscond or Detonate forced while not cornered is just an attack)
	if skill == "" and rolling and outcome != "miss":
		# what this blow would do with no skill, to keep Bane / Sever from
		# procing when they would do less, or turn a kill into a non-kill
		var plain := _status_dmg(a, _hit_dmg(a, d) * (2 if outcome in ["crit", "headshot"] else 1))
		for k in ["petrify", "silencer", "detonate", "astra", "aether", "triforce", "roulette", "bane", "eclipse", "sever", "meteor", "topple", "luna", "ignis", "nox", "reversal", "karma", "grudge", "terra", "sol"]:
			if _has(a, k) and not _wasted(a, d, k, plain, outcome in ["crit", "headshot"]) and _proc(a, k):
				skill = k
				break
	if skill != "" and opts.get("favor", false) and _favored(a):
		_boost_pop(a, "favor")
	if skill != "" and opts.get("bravado", false) and _bravado(a):
		_boost_pop(a, "bravado")
	if skill != "" and opts.get("finisher", false) and _finishing(a):
		_boost_pop(a, "finisher")
	if skill != "" and opts.get("awe", false) and _awing(a):
		_boost_pop(a, "awe")
	if skill != "":
		await _skill_proc(a, skill)
	var spin := -1  # the number Roulette stopped on
	if skill == "roulette":
		spin = opts.get("roulette", battle_rng.randi_range(0, 9))
		await _spin(a, spin)
		# some numbers are simply another skill's blow
		skill = {3: "triforce", 4: "sol", 5: "astra", 6: "luna", 9: "bane"}.get(spin, "roulette")
	if skill == "detonate" and outcome in ["crit", "headshot"]:
		outcome = "hit"  # the explosion is never a critical (Wrath and the rest included)
	var died := false
	if skill == "petrify":
		# not a blow: the foe turns to stone where they stand (no dodge, no
		# Aegis or Miracle), and the battle is over with them still alive
		active = a
		if _mirrored(d, a):
			await anim_petrify(a, d, true)
			return true
		d.frozen = false  # stone overrides ice
		d.ice = 0.0
		await anim_petrify(a, d)
		return true
	if skill == "astra":
		died = await _astra(a, d, kind, outcome, opts.get("astra", []), 5, opts.get("strike_mods", []))
	elif skill == "triforce":
		died = await _astra(a, d, kind, outcome, opts.get("triforce", []), 3, opts.get("strike_mods", []))
	elif skill == "aether":
		died = await _aether(a, d, kind, outcome, opts.get("aether", []))
	else:
		var mods := {skill: true} if skill != "" else {}
		if skill == "roulette":
			mods["roulette"] = spin
		for k in ["aegis", "absorb", "reflect", "parry", "miracle", "resolve", "grace", "alert", "predator", "sidestep", "deadeye", "counter", "echo", "encore", "leech", "regen", "momentum", "rally", "thorn", "riposte", "equality", "spite", "focus", "hype", "surge", "deathmatch", "chaos", "thaw"]:
			if opts.get(k, false):
				mods[k] = true
		if opts.has("chaos_rolls"):
			mods["chaos_rolls"] = opts["chaos_rolls"]
		died = await exchange(a, d, kind, outcome, mods)
	if died:
		return true
	if a.frozen:
		return false  # frozen mid-turn (the foe's Chaos): the turn ends here, no Again or Cancel and the rest
	var again: bool = opts.has("again") or _proc(a, "again")
	if again:
		await _skill_proc(a, "again")
		var out: String
		if opts.has("again"):
			out = opts["again"]
		else:
			out = await _attack_roll(a, d)
		if await exchange(a, d, kind, out):
			return true
	if a.hp <= 0:
		return false  # a Hurrah that did not save them: they are about to fall
	if a.frozen:
		return false  # frozen by the foe's Chaos during Again: no Cancel and the rest
	# A foe with Mirror turns all of these back on the attacker: t is whoever they land on, o the other
	var t: Fighter = a if _mirrored(d, a) else d
	var o: Fighter = d if t == a else a
	var straight := t == d  # (a bounced skill has already shown its label)
	if landed and _has(a, "cancel") and not cancelled.has(t) and (opts.get("cancel", false)
			or _proc(a, "cancel")):
		if not await _repelled(a, d, t, "cancel"):
			await _cancel_seal(a, t, straight)
			cancelled[t] = true
	if landed and _has(a, "disarm") and not t.disarmed and _status_dmg(t, _hit_dmg(t, o)) > 1 and (opts.get("disarm", false)
			or _proc(a, "disarm")):
		if not await _repelled(a, d, t, "disarm"):
			t.disarmed = not t.spited  # Disarm and Spite cancel out
			t.spited = false
			await _debuff(a, t, "disarm", straight)
	if landed and _has(a, "hex") and not t.hexed and _hit_chance(t, o) > 0 and (opts.get("hex", false)
			or _proc(a, "hex")):
		if not await _repelled(a, d, t, "hex"):
			t.hexed = not t.focused  # Hex and Focus cancel out
			t.focused = false
			await _debuff(a, t, "hex", straight)
	if landed and _has(a, "dull") and not t.dulled and _can_crit(t) and (opts.get("dull", false)
			or _proc(a, "dull")):
		if not await _repelled(a, d, t, "dull"):
			t.dulled = not t.hyped  # Dull and Hype cancel out
			t.hyped = false
			await _debuff(a, t, "dull", straight)
	if landed and _has(a, "freeze") and not t.frozen and (opts.get("freeze", false)
			or _proc(a, "freeze")):
		if not await _repelled(a, d, t, "freeze"):
			await _freeze(a, t, straight)
			if t == a:  # frozen by their own Freeze: the turn ends here
				if d.frozen:
					await _ice_draw()
					return true
				return false
	# Sap: a quarter of what the foe has left (never on a foe below 4 HP, where it would do nothing).
	# Off a Mirror the attacker loses that same amount, and it can kill
	if landed and _has(a, "sap") and d.hp >= 4 and (opts.get("sap", false)
			or _proc(a, "sap")):
		if not await _repelled(a, d, t, "sap"):
			await _sap(a, t, d.hp / 4, straight)
			if a.hp <= 0 and not await _revive(a) and await _fall(a, d):
				return true
	# Seal: grays out all the skills the foe still has
	if landed and _has(a, "seal") and not t.skills.is_empty() and (opts.get("seal", false)
			or _proc(a, "seal")):
		if not await _repelled(a, d, t, "seal"):
			await _seal(a, t, straight)
	return false


## Poise: a calm ring around a fighter that a non-attack effect fails to touch.
func _poise(f: Fighter) -> void:
	_proc_label(f, "poise")
	f.glint = 1.0
	fx.append({"type": "circle", "p": f.position, "col": SKILL_COLORS["poise"], "life": 1.0, "age": 0.0})
	await wait(22)


## True while f's Mirror turns o's skill effects back on them (two Mirrors cancel out).
func _mirrored(f: Fighter, o: Fighter) -> bool:
	return _has(f, "mirror") and not _has(o, "mirror")


## Shows what meets the Cancel / Disarm / Hex / Dull / Freeze / Sap / Seal that `a` just procced on d:
## the attacker's label pops, then d's Mirror (if t, whoever it lands on, is `a` themselves), then
## t's Poise. True if that Poise stops it; if neither has a say, nothing is shown.
func _repelled(a: Fighter, d: Fighter, t: Fighter, k: String) -> bool:
	if t == d and not _has(d, "poise"):
		return false
	_proc_label(a, k)
	a.glint = 1.0
	await wait(10)
	if t == a:
		await _mirror(d, a)
		if not _has(a, "poise"):
			return false
	await _poise(t)
	return true


## Disarm / Hex / Dull procs: a ring closes on the defender and their HUD number
## (DMG / HIT / CRT) flashes as it drops to half, then stays red (unless the
## debuff only cancelled a Spite, Focus or Hype: then the number is plain again).
func _debuff(a: Fighter, d: Fighter, k: String, named := true) -> void:
	if named:  # (one bounced off a Mirror has shown its label already)
		_proc_label(a, k)
		a.glint = 1.0
	fx.append({"type": "circle", "p": d.position, "col": SKILL_COLORS[k], "life": 1.0, "age": 0.0})
	var label: String = {"disarm": "DMG DOWN", "hex": "HIT DOWN", "dull": "NO CRITS"}[k]
	_text_pop(label, d.position + Vector2(-15, -58), Color(1.0, 0.35, 0.3))
	d.flash = 0.6
	match k:
		"disarm":
			d.disarm_t = 1.0
		"hex":
			d.hex_t = 1.0
		"dull":
			d.hype_t = 1.0
	await wait(30)


## Spite / Focus / Hype / Surge procs: a ring rises off the survivor and their HUD
## number (DMG / HIT / CRT) flashes as it goes up, then stays green (unless the
## buff only cancelled a Disarm or Hex: then the number is plain again).
## Surge has no number: the names of the skills it boosts turn green.
func _buff(f: Fighter, k: String) -> void:
	_proc_label(f, k, 0, 2)  # (the second row is DMG UP and the like)
	f.glint = 1.0
	f.flash = 0.5
	var col: Color = SKILL_COLORS[k]
	fx.append({"type": "circle", "p": f.position, "col": col, "life": 1.0, "age": 0.0})
	for i in 14:
		fx.append({"type": "spark", "p": f.position + Vector2(rng.randf_range(-9, 9), rng.randf_range(-4, 0)),
			"v": Vector2(rng.randf_range(-10, 10), -rng.randf_range(50, 100)), "col": col, "life": 1.0, "age": 0.0})
	var label: String = {"spite": "DMG UP", "focus": "HIT UP", "hype": "CRT UP", "surge": "SKILLS UP"}[k]
	_text_pop(label, f.position + Vector2(-label.length() * 2, -68), Color(0.45, 1.0, 0.5))
	match k:
		"spite":
			f.disarm_t = 1.0
		"focus":
			f.hex_t = 1.0
		"hype":
			f.hype_t = 1.0
	await wait(30)


## Equality: the survivor with less HP than their attacker pulls both to the
## average of the two, capped at the lower max HP. Against Poise the attacker
## loses nothing, and the survivor rises to the attacker's HP instead (capped
## at their own max HP). Against Mirror (unless `own`: f's own Chaos did it) the
## survivor takes the damage the attacker would have; if they live, they rise as
## against Poise. Returns true if that ended the battle.
func _equality(o: Fighter, f: Fighter, label := true, own := false) -> bool:
	if label:  # (Chaos evens HP without the Equality skill's label)
		_proc_label(o, "equality")
		o.glint = 1.0
	var col: Color = SKILL_COLORS["equality"]
	for x in [o, f]:
		fx.append({"type": "circle", "p": x.position, "col": col, "life": 1.0, "age": 0.0})
	await wait(16)
	var to := mini((o.hp + f.hp) / 2, mini(o.max_hp, f.max_hp))
	if not own and _mirrored(f, o):
		await _mirror(f, o)
		if await _take_back(o, f, f.hp - to):
			return true
		to = mini(f.hp, o.max_hp)
	elif _has(f, "poise"):
		await _poise(f)
		to = mini(f.hp, o.max_hp)
	elif f.hp > to:
		# motes cross from the attacker to the survivor as the HP evens out
		var from := f.position + Vector2(0, -16)
		var dest := o.position + Vector2(0, -16)
		for i in 12:
			var p := from + Vector2(rng.randf_range(-5, 5), rng.randf_range(-8, 8))
			fx.append({"type": "spark", "p": p, "v": (dest - p) * 6.0 + Vector2(0, rng.randf_range(-30, 30)),
				"col": col, "life": 1.0, "age": 0.0})
		f.pending_dmg = f.hp - to
		f.pending_crit = false
		f.hp = to
		f.flash = 0.7
		await _drain(f)
	if to > o.hp:
		await _heal(o, to - o.hp, col)
	await wait(8)
	return false


## Freeze procs: a cold ring closes on the defender, and ice creeps up over
## them until they stand still, pale blue.
func _freeze(a: Fighter, d: Fighter, label := true) -> void:
	if label:  # (Chaos freezes without the Freeze skill's label)
		_proc_label(a, "freeze")
		a.glint = 1.0
	var col: Color = SKILL_COLORS["freeze"]
	fx.append({"type": "circle", "p": d.position, "col": col, "life": 1.0, "age": 0.0})
	sfx("armor", 1.4, -4.0)
	d.set_pose("ready")
	var top := -40.0 if d.mounted else -30.0
	for i in 20:
		d.ice = float(i + 1) / 20.0
		if i % 2 == 0:
			fx.append({"type": "spark", "p": d.position + Vector2(rng.randf_range(-9, 9), lerpf(-2.0, top, d.ice)),
				"v": Vector2(rng.randf_range(-20, 20), -rng.randf_range(10, 30)), "col": col.lightened(0.3),
				"life": 1.0, "age": 0.0})
		await wait(1)
	d.frozen = true
	d.flash = 0.4
	_text_pop("FROZEN", d.position + Vector2(-11, -68), col)
	await wait(22)


## A frozen unit's lost turn: frost glitters on the ice, and nothing moves.
func _frozen_turn(a: Fighter) -> void:
	active = a
	var col: Color = SKILL_COLORS["freeze"]
	_text_pop("FROZEN", a.position + Vector2(-11, -58), col)
	a.flash = 0.3
	for i in 8:
		fx.append({"type": "spark", "p": a.position + Vector2(rng.randf_range(-9, 9), rng.randf_range(-30, -4)),
			"v": Vector2(0, -rng.randf_range(5, 20)), "col": col.lightened(0.4), "life": 1.0, "age": 0.0})
	await wait(40)


## Freeze ends on a blow: the ice breaks and the fighter shakes it off.
func _thaw(d: Fighter) -> void:
	_text_pop("THAW", d.position + Vector2(-7, -68), SKILL_COLORS["freeze"])
	await _shatter(d)
	d.set_pose("ready")
	await wait(12)


## Sap procs: a cloud of sickly smoke (the plague doctor's miasma, in Sap's colour) billows
## up round the foe and drains a quarter of the HP they have left (so it never kills).
func _sap(a: Fighter, d: Fighter, amount: int, label := true) -> void:
	if label:  # (Chaos saps without the Sap skill's label)
		_proc_label(a, "sap")
		a.glint = 1.0
	var col: Color = SKILL_COLORS["sap"]
	var smoke := col.darkened(0.35)
	var top := 30.0 + _tall(d)
	sfx("leech", 0.7)
	for i in 16:
		if i % 2 == 0:
			# a puff each side, rising and drifting in over the foe
			for sd in [-1.0, 1.0]:
				fx.append({"type": "puff", "p": d.position + Vector2(sd * rng.randf_range(3, 13), -rng.randf_range(2, top)),
					"v": Vector2(-sd * rng.randf_range(3, 12), -rng.randf_range(3, 12)), "r": rng.randf_range(3.5, 6.0),
					"col": smoke if i % 4 == 0 else col.darkened(0.15), "life": 1.0, "age": 0.0})
		await wait(1)
	d.hp = maxi(0, d.hp - amount)  # (only one off a Mirror can go that low)
	d.pending_dmg = amount
	d.pending_crit = false
	d.flash = 0.6
	shake = 1.0
	await _drain(d)
	await wait(8)


## Grays a fighter's skills out for the rest of the battle: they stop working and
## the HUD dims them, each in its old place.
func _gray_out(f: Fighter, ks: Array) -> void:
	if f.skill_row.is_empty():
		f.skill_row = f.skills.keys()
	for k in ks:
		if f.skills.has(k):
			f.grayed[k] = f.skills[k]
		f.skills.erase(k)


## A once-a-battle skill (Revive, Hurrah) is used up: f's own copy grays out, or, if they
## were borrowing it with Emulate, the foe's.
func _spend(f: Fighter, k: String) -> void:
	_gray_out(f if f.skills.has(k) else _foe(f), [k])


## Surge's other half: every grayed-out skill (Sealed, or a spent Revive or Hurrah) comes
## back with its own chance, and lights up on the HUD again.
func _restore_skills(f: Fighter) -> void:
	if f.grayed.is_empty():
		return
	for k in f.grayed:
		f.skills[k] = f.grayed[k]
	f.grayed.clear()
	_text_pop("SKILLS BACK", f.position + Vector2(-22, -58), SKILL_COLORS["surge"])
	await wait(24)


## Seal: two rings close on the defender and every skill they have left grays out.
func _seal(a: Fighter, d: Fighter, named := true) -> void:
	if named:
		_proc_label(a, "seal")
		a.glint = 1.0
	var col: Color = SKILL_COLORS["seal"]
	fx.append({"type": "circle", "p": d.position, "col": col, "life": 1.0, "age": 0.0})
	await wait(10)
	sfx("ward", 0.7)
	fx.append({"type": "circle", "p": d.position, "col": col, "life": 1.0, "age": 0.0})
	_text_pop("SKILLS SEALED", d.position + Vector2(-26, -58), Color(1.0, 0.35, 0.3))
	d.flash = 0.6
	_gray_out(d, d.skills.keys())
	d.surged = false  # a Seal ends a Surge too
	await wait(30)


## Chaos (a is its owner, who just survived a blow from d): a swirl of colour rings both
## fighters, and for each one (not one with Poise) Spite/Disarm, Focus/Hex and Hype/Dull
## each roll the buff, the debuff or nothing: 2/5, 1/5, 2/5 for the owner, 1/5, 2/5, 2/5
## for the foe. A result goes on as its skill would put it on: the opposite one cancels it
## out, one already there stays, one that could not proc does nothing. Only what changed
## pops up, green for up and red for down. A scripted scene can fix the rolls: six of
## 0 (buff), 1 (debuff) or 2 (nothing), the owner's three pairs then the foe's.
## If the foe has Mirror, their results (still at the foe's odds) land on the owner too, on top
## of the owner's own. Returns true if an Equality off that Mirror ended the battle.
func _chaos(a: Fighter, d: Fighter, rolls: Array = []) -> bool:
	_proc_label(a, "chaos")
	a.glint = 1.0
	var col: Color = SKILL_COLORS["chaos"]
	sfx("skill", 0.6)
	for x: Fighter in [a, d]:
		fx.append({"type": "circle", "p": x.position, "col": col, "life": 1.0, "age": 0.0})
		for i in 12:
			var ang := TAU * i / 12.0
			fx.append({"type": "spark", "p": x.position + Vector2(cos(ang) * 12.0, -16.0 + sin(ang) * 8.0),
				"v": Vector2(-sin(ang), cos(ang)) * 60.0, "col": [col, Color(0.45, 1.0, 0.5), Color(1.0, 0.35, 0.3)][i % 3], "life": 1.0, "age": 0.0})
	await wait(16)
	for side in 2:
		var owns := side == 0  # the owner's set of rolls, then the foe's
		var x: Fighter = a if owns else d
		if not owns and _mirrored(d, a):
			await _mirror(d, a)
			x = a
		if _has(x, "poise"):
			await _poise(x)
			continue
		var o: Fighter = d if x == a else a
		var pops: Array = []  # [label, raised]
		var base := 0 if owns else 3
		var roll := func(i: int) -> int: return int(rolls[base + i]) if base + i < rolls.size() else _chaos_odds(owns)
		match roll.call(0):
			0:
				if not x.spited:
					x.spited = not x.disarmed
					x.disarmed = false
					x.disarm_t = 1.0
					pops.append(["DMG UP", true])
			1:
				if not x.disarmed and _status_dmg(x, _hit_dmg(x, o)) > 1:
					x.disarmed = not x.spited
					x.spited = false
					x.disarm_t = 1.0
					pops.append(["DMG DOWN", false])
		match roll.call(1):
			0:
				if not x.focused and _hit_chance(x, o) < 100:
					x.focused = not x.hexed
					x.hexed = false
					x.hex_t = 1.0
					pops.append(["HIT UP", true])
			1:
				if not x.hexed and _hit_chance(x, o) > 0:
					x.hexed = not x.focused
					x.focused = false
					x.hex_t = 1.0
					pops.append(["HIT DOWN", false])
		match roll.call(2):
			0:
				if not x.hyped and _crt(x) < 100:
					x.hyped = not x.dulled
					x.dulled = false
					x.hype_t = 1.0
					pops.append(["CRT UP", true])
			1:
				if not x.dulled and _can_crit(x):
					x.dulled = not x.hyped
					x.hyped = false
					x.hype_t = 1.0
					pops.append(["NO CRITS" if x.dulled else "CRT DOWN", false])
		# Surge / Seal / nothing, 4:2:3 for either fighter (scripted: rolls 6 and 8, 0 Surge, 1 Seal, 2 nothing)
		var extra := 6 if owns else 8
		var ss: int = int(rolls[extra]) if extra < rolls.size() else (2 if not rolls.is_empty() else _chaos_pick([4, 2, 3]))
		if ss == 0 and not x.surged and _has_chances(x):
			x.surged = true
			pops.append(["SURGE", true])
			if not x.grayed.is_empty():  # a Surge gives back every grayed-out skill
				for k in x.grayed:
					x.skills[k] = x.grayed[k]
				x.grayed.clear()
				pops.append(["SKILLS BACK", true])
		elif ss == 1 and not x.skills.is_empty():
			_gray_out(x, x.skills.keys())
			x.surged = false  # a Seal ends a Surge too
			pops.append(["SEALED", false])
		# HP: Sap / full heal / Equality / Bane / nothing, 4:4:4:1:8 for the owner and 10:2:1:2:8 for
		# the foe (scripted: rolls 10 and 11, 0 to 4 in that order)
		var hi := 10 if owns else 11
		var hr: int = int(rolls[hi]) if hi < rolls.size() else (4 if not rolls.is_empty() else _chaos_pick([4, 4, 4, 1, 8] if owns else [10, 2, 1, 2, 8]))
		# Freeze / nothing, 1:9 for either fighter (scripted: rolls 7 and 9, 0 Freeze, 1 nothing)
		var fz: int = int(rolls[extra + 1]) if extra + 1 < rolls.size() else (1 if not rolls.is_empty() else _chaos_pick([1, 9]))
		if not pops.is_empty():
			for i in pops.size():
				var label: String = pops[i][0]
				_text_pop(label, x.position + Vector2(-label.length() * 2, -58 - i * 10), Color(0.45, 1.0, 0.5) if pops[i][1] else Color(1.0, 0.35, 0.3))
			x.flash = 0.5
			await wait(24)
		if await _chaos_hp(a, x, o, hr):
			return true
		if fz == 0 and not x.frozen:
			await _freeze(a, x, false)
	await wait(6)
	return false


## One Chaos roll: 0 (buff), 1 (debuff) or 2 (nothing), weighted 2/5, 1/5, 2/5 for the
## Chaos owner and 1/5, 2/5, 2/5 for their foe.
func _chaos_odds(owner: bool) -> int:
	var r := battle_rng.randi_range(0, 4)
	if r < (2 if owner else 1):
		return 0
	return 1 if r < 3 else 2


## Chaos's HP result `r` for fighter x (o is the other one; a owns the Chaos): 0 Sap (a quarter of
## their HP, at 4 HP or more), 1 full heal, 2 Equality (only if x has less HP than o), 3 Bane (down
## to 1 HP), 4 nothing. One that could not apply does nothing, and none of them touches a fighter
## at 0 HP (a Hurrah). Returns true if an Equality off o's Mirror ended the battle.
func _chaos_hp(a: Fighter, x: Fighter, o: Fighter, r: int) -> bool:
	if x.hp <= 0 or o.hp <= 0:
		return false
	var at := x.position + Vector2(0, -58)
	match r:
		0:
			if x.hp >= 4:
				_text_pop("SAPPED", at + Vector2(-12, 0), Color(1.0, 0.35, 0.3))
				await _sap(a, x, x.hp / 4, false)
		1:
			if x.hp < x.max_hp:
				_text_pop("FULL HP", at + Vector2(-14, 0), Color(0.45, 1.0, 0.5))
				await _heal(x, x.max_hp - x.hp, SKILL_COLORS["chaos"])
		2:
			if x.hp < o.hp:
				_text_pop("EQUAL HP", at + Vector2(-16, 0), Color(0.45, 1.0, 0.5))
				return await _equality(x, o, false, o == a)
		3:
			if x.hp > 1:
				_text_pop("1 HP", at + Vector2(-8, 0), Color(1.0, 0.35, 0.3))
				x.pending_dmg = x.hp - 1
				x.pending_crit = false
				x.hp = 1
				x.flash = 0.7
				shake = 1.5
				await _drain(x)
				await wait(8)
	return false


## A weighted Chaos roll: the index of the result picked, each as likely as its weight.
func _chaos_pick(weights: Array) -> int:
	var total := 0
	for w in weights:
		total += int(w)
	var r := battle_rng.randi_range(0, total - 1)
	for i in weights.size():
		r -= int(weights[i])
		if r < 0:
			return i
	return weights.size() - 1


## Demo setup for Abscond and Detonate: f at half HP or less and below the foe's shown DMG
## (at least 1 HP), so they are cornered.
func _corner(f: Fighter, foe: Fighter) -> void:
	f.hp = clampi(_status_dmg(foe, _hit_dmg(foe, f)) - 1, 1, f.max_hp / 2)
	f.shown_hp = f.hp


## OMEN and BLIGHT as a random battle starts, after Mimic and before Vantage: every copy
## goes off, the player's first. Omen takes 1/8 of the foe's max HP, Blight 1/8 of both
## fighters' (at least 1 each, never the last HP). Poise turns it aside, and Mirror sends
## what its owner would have lost to the foe.
func _omen_start() -> void:
	for o: Fighter in [player, enemy]:
		for k in ["omen", "blight"]:
			if _has(o, k):
				await _omen(o, k)


## One Omen or Blight: dark motes rain down on whoever it strikes, and their HP drops.
func _omen(o: Fighter, k: String) -> void:
	_proc_label(o, k)
	o.glint = 1.0
	var col: Color = SKILL_COLORS[k]
	var hit: Array = [_foe(o)] if k == "omen" else [o, _foe(o)]
	sfx("dark", 0.8)
	for x: Fighter in hit:
		fx.append({"type": "circle", "p": x.position, "col": col, "life": 1.0, "age": 0.0})
		for i in 14:
			fx.append({"type": "spark", "p": x.position + Vector2(rng.randf_range(-10, 10), rng.randf_range(-50, -36)),
				"v": Vector2(rng.randf_range(-6, 6), rng.randf_range(40, 80)), "col": col, "life": 1.0, "age": 0.0})
	await wait(18)
	var loss := {}  # fighter: HP to lose
	for x: Fighter in hit:
		var t := x
		if x != o and _mirrored(x, o):
			await _mirror(x, o)
			t = o
		loss[t] = loss.get(t, 0) + maxi(1, x.max_hp / 8)
	for x: Fighter in loss:
		if _has(x, "poise"):
			await _poise(x)
			continue
		var amount: int = loss[x]
		x.pending_dmg = amount
		x.pending_crit = false
		x.hp = maxi(1, x.hp - amount)
		x.flash = 0.6
		_drain(x)  # both at once for a Blight
	shake = 1.5
	for x: Fighter in hit:
		while x.shown_hp > x.hp:
			await wait(1)
	await wait(12)


## Abscond: the cornered attacker gives up the fight and leaves the field, and the
## battle is a draw. A class can have its own with a CRITS "abscond" entry, func(a, d).
func _abscond(a: Fighter, d: Fighter) -> void:
	if CRITS.get(a.cls, {}).has("abscond"):
		await Callable(self, CRITS[a.cls]["abscond"]).call(a, d)
	else:
		await anim_abscond(a, d)
	banner = _round_result(null)
	banner_t = 2.2
	await wait(40)


## Abscond, for anyone without their own: a flinch, then they turn tail and run off the
## edge of the screen behind them.
func anim_abscond(a: Fighter, d: Fighter) -> void:
	var dir := _away(d, a)  # away from the foe
	a.set_pose("hurt")
	await wait(12)
	a.facing = dir
	a.set_pose("ready")
	await wait(6)
	sfx("miss", 0.8)
	a.trail = true
	await _run_to(a, -30.0 if dir < 0 else W + 30.0, 7.0)
	a.trail = false
	a.alpha = 0.0
	await wait(16)


## Detonate, for anyone without their own: the attacker closes in, burns hotter and
## hotter, and goes up in one big blast that swallows the foe, or that the foe has
## already leapt clear of. A class can have its own with a CRITS "detonate" entry,
## func(a, d, outcome); like a critical it calls impact(a, d, true) once on a blow that
## connects, and it leaves the attacker standing for _detonated() to fell.
func anim_detonate(a: Fighter, d: Fighter, outcome: String) -> void:
	await _close_in(a, d)
	await _face(a, d)
	await _tween_dim(0.5, 10)
	a.set_pose("crit_ready", {"open": true})
	sfx("charge")
	var col: Color = SKILL_COLORS["detonate"]
	for i in 36:
		a.flash = 1.0 if (i / (6 - i / 9)) % 2 == 0 else 0.2  # the flicker quickens
		a.glint = 1.0
		if i % 3 == 0:
			fx.append({"type": "spark", "p": a.position + Vector2(rng.randf_range(-9, 9), rng.randf_range(-28, -2)),
				"v": Vector2(rng.randf_range(-30, 30), -rng.randf_range(20, 70)), "col": col, "life": 1.0, "age": 0.0})
		shake = maxf(shake, i / 18.0)
		await wait(1)
	if outcome == "miss":
		_dodge(d, _away(a, d))
		await wait(4)
	var mid := (a.position + d.position) * 0.5 + Vector2(0, -14)
	_sab_blast(a.position + Vector2(0, -14), true)
	_burst(mid, 30, Color(1.0, 0.95, 0.6), col, 200.0)
	fx.append({"type": "circle", "p": a.position, "col": col, "life": 1.0, "age": 0.0})
	flash = 1.0
	a.set_pose("hurt")
	if outcome != "miss":
		impact(a, d, true)
	await wait(30)
	await _tween_dim(0.0, 12)


## Detonate's end: the attacker is spent (their Revive, Miracle, Endure and Hurrah do
## nothing) and falls, after the defender if the blast took them too: both out is a draw.
## An animation that already blew the attacker apart (alpha 0) skips the fall.
func _detonated(a: Fighter, d: Fighter) -> bool:
	if a.hp > 0:
		a.pending_dmg = a.hp
		a.pending_crit = false
		a.hp = 0
		await _drain(a)
	if d.hp <= 0 and d.alpha > 0.0:
		await die(d)
	if a.alpha > 0.0:
		await die(a)
	else:
		await _end_banner(d)
	return true


## Revive: a fighter who has just dropped to 0 HP falls, then rises in a column of
## embers at a quarter of their max HP, and Revive grays out. Does nothing (false)
## if they are not dead or have no Revive left.
func _revive(f: Fighter) -> bool:
	if f.hp > 0 or not _has(f, "revive"):
		return false
	if not f.frozen:
		f.set_pose("fallen")
	await wait(22)
	_proc_label(f, "revive")
	_spend(f, "revive")
	sfx("miracle")
	flash = 0.5
	var col: Color = SKILL_COLORS["revive"]
	fx.append({"type": "circle", "p": f.position, "col": col, "life": 1.0, "age": 0.0})
	for i in 36:
		fx.append({"type": "spark", "p": f.position + Vector2(rng.randf_range(-11, 11), rng.randf_range(-20, 0)),
			"v": Vector2(rng.randf_range(-12, 12), -rng.randf_range(50, 130)), "col": col if i % 3 else Color(1, 0.95, 0.6),
			"life": 1.0, "age": 0.0})
	f.set_pose("idle")
	await _heal(f, maxi(1, f.max_hp / 4), col)
	f.set_pose("ready")
	await wait(10)
	return true


## A fighter at 0 HP goes down, unless a Hurrah comes first: one last attack on the
## foe who felled them. Returns true if the battle is over, and false if the Hurrah
## saved them (both are still up).
func _fall(f: Fighter, by: Fighter) -> bool:
	if _has(f, "hurrah") and by.hp > 0 and not f.frozen and not cancelled.has(f):
		await _hurrah(f)
		# it plays inside the foe's own turn, which may go on afterwards
		var was_landed := landed
		var was_trail := by.trail
		by.trail = false
		if current == "random":
			await _turn([f, by, "melee", "roll"])
		else:
			await _turn([f, by, "melee", "hit", {"skill": "wrath", "leech": true}])
		landed = was_landed
		by.trail = was_trail
		active = by
		if f.hp > 0 and by.hp > 0 and by.stone <= 0.0:
			return false
	if f.hp <= 0 and f.alpha > 0.0 and f.stone <= 0.0:  # (a Hurrah's Petrify off a Mirror left them stone)
		await die(f)
	return true


## Hurrah procs: the beaten fighter sags, then steadies in a burst of embers, and
## the skill grays out. Their attack follows.
func _hurrah(f: Fighter) -> void:
	f.set_pose("hurt")
	await wait(16)
	_proc_label(f, "hurrah")
	_spend(f, "hurrah")
	var col: Color = SKILL_COLORS["hurrah"]
	f.glint = 1.0
	f.flash = 0.8
	flash = 0.3
	shake = 2.0
	fx.append({"type": "circle", "p": f.position, "col": col, "life": 1.0, "age": 0.0})
	for i in 24:
		fx.append({"type": "spark", "p": f.position + Vector2(rng.randf_range(-10, 10), rng.randf_range(-24, 0)),
			"v": Vector2(rng.randf_range(-20, 20), -rng.randf_range(50, 120)), "col": col, "life": 1.0, "age": 0.0})
	f.set_pose("ready")
	await wait(26)


## Roulette: a number whirls over the attacker's head, slows down and stops, and
## its result pops up.
func _spin(a: Fighter, n: int) -> void:
	var col: Color = SKILL_COLORS["roulette"]
	var reel := {"type": "text", "s": "", "p": a.position + Vector2(-3, -72.0 if a.mounted else -48.0),
		"col": Color.WHITE, "hold": true, "life": 1.0, "age": 0.0}
	fx.append(reel)
	for i in range(11, -1, -1):  # counts up to n
		reel["s"] = str(posmod(n - i, 10))
		sfx("click", 1.0 + (11 - i) * 0.04)
		await wait(2 if i > 5 else (3 if i > 2 else 5))
	var bad := n in [0, 1]
	reel["col"] = Color(1.0, 0.35, 0.3) if bad else col
	a.glint = 1.0
	a.flash = 0.5
	if n == 7:
		sfx("coin")
		flash = 0.4
		_coin_burst(a.position + Vector2(0, -44), 14)
	else:
		sfx("skill", 0.7 if bad else 1.2)
	_callout(["BACKFIRE", "1 DAMAGE", "DOUBLE", "TRIFORCE", "SOL", "ASTRA", "LUNA", "JACKPOT!", "FULL HEAL", "BANE"][n],
		reel["p"] + Vector2(3, -14), reel["col"])
	await wait(26)
	reel["hold"] = false


## Vantage: who opens a random battle. The player does, unless only the
## enemy has Vantage (both or neither: the usual order).
## MIMIC at the start of a battle: the one fighter of the two who has it takes the other's
## shape (_b15_shift). Two mimics stay as they are.
func _mimic_start() -> void:
	var pm := _has(player, "mimic")
	var em := _has(enemy, "mimic")
	if pm == em:
		return
	if pm:
		await _b15_shift(player, enemy)
	else:
		await _b15_shift(enemy, player)


## Who opens a random battle: the one with Vantage if only one has it, else first_striker if it is set
## (King of the Hill's champion), else the player, except that in a Best of X match the rounds
## alternate (the foe opens the even ones).
func _vantage_first() -> Fighter:
	var ev: bool = _has(enemy, "vantage")
	var pv: bool = _has(player, "vantage")
	if ev != pv:
		return enemy if ev else player
	if first_striker != null:
		return first_striker
	if match_on and match_round % 2 == 0:
		return enemy
	return player


## Cancel procs: a seal closes around the defender.
func _cancel_seal(a: Fighter, d: Fighter, named := true) -> void:
	if named:
		_proc_label(a, "cancel")
		a.glint = 1.0
	fx.append({"type": "circle", "p": d.position, "col": SKILL_COLORS["cancel"], "life": 1.0, "age": 0.0})
	d.flash = 0.6
	await wait(30)


## A cancelled turn: the unit starts to attack, the seal snaps, they reel back.
func _cancelled(a: Fighter, d: Fighter) -> void:
	active = a
	await _face(a, d)
	var dir := 1.0 if d.position.x > a.position.x else -1.0
	a.set_pose("ready")
	for i in 4:
		a.position.x += dir * 2
		await wait(2)
	a.set_pose("windup")
	await wait(8)
	fx.append({"type": "circle", "p": a.position, "col": SKILL_COLORS["cancel"], "life": 1.0, "age": 0.0})
	_text_pop("CANCEL", a.position + Vector2(-11, -58), SKILL_COLORS["cancel"])
	d.proc_t = 1.2
	d.proc_name = "cancel"  # light the skill on its owner's panel
	a.flash = 0.8
	flash = 0.3
	shake = 1.5
	a.set_pose("hurt")
	for i in 4:
		a.position.x -= dir * 2
		await wait(2)
	await wait(18)
	a.set_pose("ready")
	await wait(12)


## Astra: five consecutive strikes (Triforce: three). Crits are folded into
## plain hits so the flurry keeps flowing; each strike still chains from the
## current stance. `mods_plan` (scripted scenes) forces procs strike by strike.
func _astra(a: Fighter, d: Fighter, kind: String, first: String, plan: Array, count: int = 5, mods_plan: Array = []) -> bool:
	a.trail = true
	var col := Color(0.7, 0.9, 1.0) if count == 5 else SKILL_COLORS["triforce"]
	for i in count:
		var out := first
		if i > 0 and i < plan.size():
			out = String(plan[i])
		elif i > 0 and current != "random":
			out = "hit"
		elif i > 0:
			out = await _attack_roll(a, d, false)
		if out == "crit":
			out = "hit"  # (a Headshot that opened the turn stays a sure critical)
		_text_pop(str(i + 1), a.position + Vector2(-3, -48), col)
		if await exchange(a, d, kind, out, mods_plan[i] if i < mods_plan.size() else {}):
			a.trail = false
			return true
		if a.frozen:
			break  # frozen mid-turn (the foe's Chaos): no more strikes
	a.trail = false
	return false


## Aether: two strikes, a Sol strike that heals, then a Luna strike.
func _aether(a: Fighter, d: Fighter, kind: String, first: String, plan: Array) -> bool:
	a.trail = true
	_text_pop("1", a.position + Vector2(-3, -48), SKILL_COLORS["sol"])
	if await exchange(a, d, kind, first, {"sol": true}):
		a.trail = false
		return true
	if a.frozen:
		a.trail = false
		return false  # frozen mid-turn (the foe's Chaos): no Luna strike
	var out := "hit"
	if plan.size() > 1:
		out = String(plan[1])
	elif current == "random":
		out = await _attack_roll(a, d, false)
	_text_pop("2", a.position + Vector2(-3, -48), SKILL_COLORS["luna"])
	var died := await exchange(a, d, kind, out, {"luna": true})
	a.trail = false
	return died


func _skill_proc(a: Fighter, skill: String) -> void:
	_proc_label(a, skill)
	a.glint = 1.0
	a.flash = 0.7
	if skill in ["wrath", "grudge", "ignis", "meteor", "terra", "reversal", "karma", "nox"]:
		# a burst of embers in the skill's color rising off the attacker
		for i in 18:
			fx.append({"type": "spark", "p": a.position + Vector2(rng.randf_range(-9, 9), rng.randf_range(-26, 0)),
				"v": Vector2(rng.randf_range(-15, 15), -rng.randf_range(40, 90)), "col": SKILL_COLORS[skill],
				"life": 1.0, "age": 0.0})
	await wait(26)


func _heal(a: Fighter, amount: int, col: Color = Color(1, 0.9, 0.4)) -> void:
	var gained := mini(a.max_hp, a.hp + amount) - a.hp
	a.hp += gained
	if gained > 0:
		_number_pop(a, str(gained), Color(0.45, 1.0, 0.5))
	a.glint = 0.8
	for i in 12:
		fx.append({"type": "spark", "p": a.position + Vector2(rng.randf_range(-8, 8), rng.randf_range(-24, 0)),
			"v": Vector2(0, -rng.randf_range(30, 70)), "col": col, "life": 1.0, "age": 0.0})
	var ticks := 0
	while a.shown_hp < a.hp:
		a.shown_hp += 1
		# the bar ticks up audibly, each tick a little higher
		sfx("heal", 1.0 + minf(ticks * 0.025, 0.6))
		ticks += 1
		a.flash = 0.35
		await wait(2)


## Leech: red motes drift from the victim to the attacker, then a small heal.
func _leech(a: Fighter, d: Fighter, amount: int) -> void:
	var from := d.position + Vector2(0, -16)
	var to := a.position + Vector2(0, -16)
	sfx("leech")
	for i in 14:
		var p := from + Vector2(rng.randf_range(-6, 6), rng.randf_range(-8, 8))
		# sparks keep 90% of their speed per frame, so total travel ~= v / 6
		fx.append({"type": "spark", "p": p, "v": (to - p) * 6.0 + Vector2(0, rng.randf_range(-40, 40)),
			"col": SKILL_COLORS["leech"], "life": 1.0, "age": 0.0})
	await wait(20)
	await _heal(a, amount, SKILL_COLORS["leech"])


## The to-hit roll of a random-battle blow, made as it starts: HIT less the
## defender's evasion, and only a blow that hits can roll its CRT into a
## critical. A miss can still connect through Lock-In (+30 HIT at half HP
## or less) or Deadeye, and the skill that saved it pops up.
## Returns "headshot" for a Headshot (a sure critical that ignores dodges).
func _attack_roll(a: Fighter, d: Fighter, allow_headshot := true) -> String:
	if allow_headshot and _proc(a, "headshot"):
		await _skill_proc(a, "headshot")
		return "headshot"
	# a frozen foe cannot get out of the way: the blow connects with no hit roll at all
	var r := 0 if d.frozen else battle_rng.randi_range(0, 99)
	var chance := 100 if d.frozen else _hit_chance(a, d)
	if r >= chance:
		# +30 HIT from each of Lock-In, Perfection, Pursuit and Assay that applies
		var aims := _aims(a, d)
		if r < chance + 30 * aims.size():
			await _multi_proc(a, aims)
		elif _proc(a, "deadeye"):
			await _skill_proc(a, "deadeye")
		elif _proc(a, "luck"):
			await _skill_proc(a, "luck")
		else:
			return "miss"
	# CRT: the defender's Veteran halves it, Hype's 100 too (All-Out,
	# Bloodthirst and Shock turn the hit into a critical afterwards, in the turn itself,
	# like Wrath, and Veteran halves those there)
	var vet := _has(d, "veteran")
	var rc := battle_rng.randi_range(0, 99)
	if rc < _crt(a) / (2 if vet else 1):
		# Luck, the defender's: a critical that would have landed is a plain hit
		if _proc(d, "luck"):
			await _skill_proc(d, "luck")
			return "hit"
		return "crit"
	if vet and rc < _crt(a):
		await _veteran(d)
	elif not a.dulled and _proc(a, "luck"):
		# Luck, the attacker's: a plain hit is a critical (Veteran may still halve it; never after a Dull)
		await _skill_proc(a, "luck")
		if vet and battle_rng.randi_range(0, 99) < 50:
			await _veteran(d)
			return "hit"
		return "crit"
	return "hit"


## Several skills popping at once: their labels stack upward.
func _multi_proc(a: Fighter, names: Array) -> void:
	for i in names.size():
		var label: String = String(names[i]).to_upper()
		_text_pop(label, a.position + Vector2(-label.length() * 4 + 1, -58 - i * 10), SKILL_COLORS[names[i]])
	if a.skills.has("emulate") and names.any(func(k: String) -> bool: return not a.skills.has(k)):
		_emulate_pop(a, names.size() * 10)
	a.proc_t = 1.2
	a.proc_name = names[0]
	a.glint = 1.0
	a.flash = 0.7
	await wait(26)


## The foe is at half HP or less (Pursuit, Bloodthirst).
func _pursuing(a: Fighter, d: Fighter) -> bool:
	return _has(a, "pursuit") and d.hp * 2 <= d.max_hp


func _bloodthirsty(a: Fighter, d: Fighter) -> bool:
	return _has(a, "bloodthirst") and d.hp * 2 <= d.max_hp


## The +30 HIT skills that apply to this blow: Lock-In, Perfection, Pursuit, Assay.
func _aims(a: Fighter, d: Fighter) -> Array:
	var aims: Array = []
	if _locked_in(a):
		aims.append("lock-in")
	if _perfect(a):
		aims.append("perfection")
	if _pursuing(a, d):
		aims.append("pursuit")
	if _assaying(a, d):
		aims.append("assay")
	return aims


## Resolve, Grace, Alert and Predator's dodge chance: double the attacker's chance to
## miss (the shown hit plus 30 per +30 HIT skill, at most 100), at most 50.
func _dodge_chance(a: Fighter, d: Fighter) -> int:
	var hit := mini(100, _hit_chance(a, d) + 30 * _aims(a, d).size())
	return mini(50, 2 * (100 - hit))


## The foe is at full HP (Assay, Shock).
func _assaying(a: Fighter, d: Fighter) -> bool:
	return _has(a, "assay") and d.hp >= d.max_hp


func _shocking(a: Fighter, d: Fighter) -> bool:
	return _has(a, "shock") and d.hp >= d.max_hp


func _locked_in(a: Fighter) -> bool:
	return _has(a, "lock-in") and a.hp * 2 <= a.max_hp


func _perfect(a: Fighter) -> bool:
	return _has(a, "perfection") and a.hp >= a.max_hp


func _all_out(a: Fighter) -> bool:
	return _has(a, "all-out") and a.hp >= a.max_hp


func _favored(f: Fighter) -> bool:
	return _has(f, "favor") and f.hp * 2 <= f.max_hp


func _bravado(f: Fighter) -> bool:
	return _has(f, "bravado") and f.hp >= f.max_hp


## The other fighter in the battle.
func _foe(f: Fighter) -> Fighter:
	return enemy if f == player else player


func _finishing(f: Fighter) -> bool:
	return _has(f, "finisher") and _foe(f).hp * 2 <= _foe(f).max_hp


func _awing(f: Fighter) -> bool:
	return _has(f, "awe") and _foe(f).hp >= _foe(f).max_hp


## Rolls one of a fighter's %-chance skills (random battles only; scripted
## scenes force their procs). Favor (half HP or less), Bravado (full HP),
## Finisher (foe at half HP or less) and Awe (foe at full HP) each double the
## chance, and a Surge triples it: they all multiply together, up to 100. When
## only the boost made it trigger, every boost that applied pops up.
## With Emulate the foe's copy rolls too, at the foe's chance, if f's own (if any) fails.
func _proc(f: Fighter, k: String) -> bool:
	if current != "random":
		return false
	if f.skills.has(k) and _proc_roll(f, k, int(f.skills[k])):
		return true
	return f.skills.has("emulate") and _foe(f).skills.has(k) and _proc_roll(f, k, int(_foe(f).skills[k]), true)


## True if f has a skill, or borrows it with Emulate: the foe has it, not grayed out. Every
## battle rule asks this, never `f.skills` itself.
func _has(f: Fighter, k: String) -> bool:
	return f.skills.has(k) or (f.skills.has("emulate") and _foe(f).skills.has(k))


## One roll of f's skill k at p %, with whatever boosts f has. `lent`: it is the foe's copy, by Emulate.
func _proc_roll(f: Fighter, k: String, p: int, lent := false) -> bool:
	var r := battle_rng.randi_range(0, 99)
	var key := "%d %s" % [f.get_instance_id(), k]
	if r < p:
		proc_rolls[key] = [0, lent]
		return true
	var boosts: Array = []
	if f.surged:
		boosts.append("surge")
	if _favored(f):
		boosts.append("favor")
	if _bravado(f):
		boosts.append("bravado")
	if _finishing(f):
		boosts.append("finisher")
	if _awing(f):
		boosts.append("awe")
	var mult := 1
	for b in boosts:
		mult *= 3 if b == "surge" else 2
	if boosts.is_empty() or r >= mini(100, p * mult):
		return false
	for i in boosts.size():
		_boost_pop(f, boosts[i], i)
		if boosts[i] != "surge" and not f.skills.has(boosts[i]):
			lent = true  # a borrowed boost made it trigger
	proc_rolls[key] = [boosts.size(), lent]
	return true


## A chance boost's label over `f`; `i` stacks several upward.
func _boost_pop(f: Fighter, k: String, i := 0) -> void:
	var label := k.to_upper()
	_text_pop(label, f.position + Vector2(-label.length() * 2 + 1, -66 - 8 * i), SKILL_COLORS[k])


## True when an activation skill would do nothing for this blow, so it does
## not roll and the next skill in line gets the chance. `plain` is what the
## blow does with no skill. (A damage skill still rolls on a blow that would
## kill anyway: Parry and the like can still stand in the way.)
## `crit` says whether it is a critical, which Phase does not reduce.
func _wasted(a: Fighter, d: Fighter, k: String, plain: int, crit: bool) -> bool:
	match k:
		"bane", "roulette":
			return plain >= d.hp - 1  # would do no more, or turn a kill into 1 HP
		"sever":
			return plain >= d.max_hp / 2
		"grudge", "karma", "sol":
			return a.hp >= a.max_hp  # nothing missing to add / to heal
		"topple":
			return _topple_bonus(a, d) <= 0
		"luna":
			# magic already ignores DEF, but Luna still lifts Ward, Phase, Grit, Dread, Zen and Dominate
			return (d.def <= 0 or a.weapon_type in ["tome", "magic", "magitek"]) and not _has_reduction(a, d, crit)
		"eclipse":
			return d.def <= 0 and not _has_reduction(a, d, crit)
		"ignis":
			return a.def <= 0
		"nox":
			return _crt(a) <= 0
		"terra":
			return a.hp <= 0  # a Hurrah: no HP to add
		"detonate":
			return not _cornered(a, d)
	return false


## Abscond and Detonate's condition: `a` is at half HP or less and has less HP than `d`'s
## shown DMG (the next blow would kill them), and `d` has more HP than `a`'s shown DMG
## (a plain blow would not finish them). Never on a Hurrah, at 0 HP.
func _cornered(a: Fighter, d: Fighter) -> bool:
	return a.hp > 0 and a.hp * 2 <= a.max_hp and a.hp < _status_dmg(d, _hit_dmg(d, a)) \
			and d.hp > _status_dmg(a, _hit_dmg(a, d))


## True when the defender's passive damage reduction (Ward, Phase, Grit, Dread, Zen or
## Dominate) would apply to a blow from `a` as it begins: what Luna and Eclipse cancel.
func _has_reduction(a: Fighter, d: Fighter, crit: bool) -> bool:
	return (_has(d, "ward") and a.weapon_type in ["tome", "magic", "magitek"]) \
			or _phases(a, d, crit) \
			or (_has(d, "grit") and d.hp * 2 <= d.max_hp) \
			or (_has(d, "dread") and d.hp >= d.max_hp) \
			or (_has(d, "zen") and a.hp >= a.max_hp) \
			or (_has(d, "dominate") and a.hp * 2 <= a.max_hp)


## True when the defender's Phase would weaken a blow from `a`: a physical one that is
## not a critical, from someone without Phase.
func _phases(a: Fighter, d: Fighter, crit: bool) -> bool:
	return _has(d, "phase") and not crit and not _has(a, "phase") \
			and not a.weapon_type in ["tome", "magic", "magitek"]


## Topple: the gap between the two max HPs, whichever side is bigger.
func _topple_bonus(a: Fighter, d: Fighter) -> int:
	return absi(d.max_hp - a.max_hp)


## Veteran: the defender reads the blow, and a critical becomes a plain hit.
func _veteran(d: Fighter) -> void:
	_proc_label(d, "veteran")
	d.glint = 1.0
	await wait(20)


## Chance to hit after the defender's evasion (none while frozen): halved for a
## Hexed attacker, doubled for a Focused one (at most 100).
func _hit_chance(a: Fighter, d: Fighter) -> int:
	var c := clampi(a.hit - (0 if d.frozen else d.eva), 0, 100)
	if a.hexed:
		return c / 2
	if a.focused:
		return mini(100, c * 2)
	return c


## Disarm: a Disarmed attacker's blow does half (at least 1). Spite: double.
func _status_dmg(a: Fighter, amount: int) -> int:
	if a.disarmed and amount > 0:
		return maxi(1, amount / 2)
	if a.spited:
		return amount * 2
	return amount


## CRT as it stands: 100 once Hype has procced, 0 after a Dull.
func _crt(f: Fighter) -> int:
	if f.hyped:
		return 100
	return 0 if f.dulled else f.crt


## True if `f` could still land a critical that Dull would take away: some CRT, or a sure
## critical (Wrath, All-Out, Bloodthirst, Shock) or Luck's (Headshot is not Dull's to stop).
func _can_crit(f: Fighter) -> bool:
	return _crt(f) > 0 or _has(f, "wrath") or _has(f, "all-out") or _has(f, "bloodthirst") \
			or _has(f, "shock") or _has(f, "luck")


## Damage of a plain connecting hit after the defender's DEF (at least 1).
## Magic (tome and wand casters) ignores DEF.
func _hit_dmg(a: Fighter, d: Fighter) -> int:
	if a.weapon_type in ["tome", "magic", "magitek"]:
		return a.dmg
	return maxi(1, a.dmg - d.def)


## One blow. Returns true if someone died (the defender, or the attacker to
## a Counter). The next blow starts as soon
## as the HP has finished scrolling and the defender has finished reacting.
func exchange(a: Fighter, d: Fighter, kind: String, outcome: String, mods: Dictionary = {}) -> bool:
	active = a
	dodge_far = false
	var was_frozen := d.frozen  # only ice that was there as the blow began can thaw from it
	a.lance_broken = false  # a hussar who broke his lance last strike has a fresh one
	if outcome == "headshot":
		# a sure critical that no dodge skill avoids
		outcome = "crit"
		mods = mods.duplicate()
		mods["headshot"] = true
	# Resolve (half HP or less) / Grace (full HP) / Alert (foe at full HP) /
	# Predator (foe at half HP or less): the defender dodges some of the blows that land (see _dodge_chance),
	# unless the attacker's Deadeye answers it (Sidestep: a %-chance dodge at any HP)
	var full := d.hp >= d.max_hp  # for Grace and Endure: full HP as the blow begins
	var evade := ""
	if outcome != "miss":
		var dc := _dodge_chance(a, d)
		if _has(d, "resolve") and d.hp * 2 <= d.max_hp and (mods.has("resolve")
				or (current == "random" and battle_rng.randi_range(0, 99) < dc)):
			evade = "resolve"
		elif _has(d, "grace") and full and (mods.has("grace")
				or (current == "random" and battle_rng.randi_range(0, 99) < dc)):
			evade = "grace"
		elif _has(d, "alert") and a.hp >= a.max_hp and (mods.has("alert")
				or (current == "random" and battle_rng.randi_range(0, 99) < dc)):
			evade = "alert"
		elif _has(d, "predator") and a.hp * 2 <= a.max_hp and (mods.has("predator")
				or (current == "random" and battle_rng.randi_range(0, 99) < dc)):
			evade = "predator"
		elif _has(d, "sidestep") and (mods.has("sidestep") or _proc(d, "sidestep")):
			evade = "sidestep"
		elif _proc(d, "luck"):
			evade = "luck"
	if mods.has("headshot") or d.frozen:
		evade = ""  # a frozen defender cannot dodge either
	if evade != "":
		if _has(a, "deadeye") and (mods.has("deadeye") or _proc(a, "deadeye")):
			_proc_label(a, "deadeye")
			a.glint = 1.0
			await wait(16)
		else:
			_proc_label(d, evade)
			d.glint = 1.0
			await wait(16)
			outcome = "miss"
			mods = mods.duplicate()
			mods.erase("silencer")  # a dodged Silencer is just a dodge, not the kill animation
	if outcome != "miss":
		landed = true
	var amount := 0
	var wheel: int = mods.get("roulette", -1)  # the number Roulette stopped on
	var boosts: Array = []  # passives that raise this blow: their labels stack upward
	if outcome != "miss":
		# DEF soaks the blow before a crit doubles it; Luna pierces it entirely
		var base := a.dmg if mods.has("luna") or mods.has("detonate") else _hit_dmg(a, d)
		if mods.has("eclipse"):
			base = a.dmg + d.def  # pierces DEF, then turns it against them
		if mods.has("ignis"):
			base += a.def
		if mods.has("nox"):
			base += _crt(a)
		if mods.has("topple"):
			base += _topple_bonus(a, d)
		if mods.has("reversal"):
			base += d.dmg  # the foe's own strength turned against them
		if mods.has("karma"):
			base += a.max_hp - a.hp
		if mods.has("grudge"):
			base += (a.max_hp - a.hp) / 2
		if mods.has("terra"):
			base += a.hp / 2
		amount = base * 2 if outcome == "crit" else base
		if mods.has("meteor"):
			amount = amount * 3 / 2
		if mods.has("detonate"):
			amount *= 2
		if wheel == 2:
			amount *= 2
		if _has(a, "desperado") and a.hp * 2 <= a.max_hp:
			amount = amount * 3 / 2
			boosts.append("desperado")
		if _has(a, "impact") and a.hp >= a.max_hp:
			amount = amount * 3 / 2
			boosts.append("impact")
		if _has(a, "crush") and d.hp * 2 <= d.max_hp:
			amount = amount * 3 / 2
			boosts.append("crush")
		if _has(a, "rattle") and full:
			amount = amount * 3 / 2
			boosts.append("rattle")
		if _has(a, "pendulum") and a.hits_landed % 2 == 1:
			amount = amount * 3 / 2  # every second blow landed
			boosts.append("pendulum")
	var wheel_set := wheel in [1, 7] and amount > 0  # Roulette: the damage is the number itself
	# Momentum: +2 for every blow already landed this battle
	# (scripted scenes only show it when the plan forces it)
	if amount > 0 and a.hits_landed > 0 and _has(a, "momentum") and (current == "random" or mods.has("momentum")):
		amount += 2 * a.hits_landed
		boosts.append("momentum")
	if wheel_set:
		boosts.clear()  # they change nothing
	for i in boosts.size():
		_proc_label(a, boosts[i], i, boosts.size())
	# Disarm (half) / Spite (double): the whole blow, before the defender's
	# Aegis, Parry etc. (so Absorb heals, and Reflect throws back, that blow)
	amount = _status_dmg(a, amount)
	if wheel_set:
		amount = 77 if wheel == 7 else 1
	if outcome != "miss":
		a.hits_landed += 1
	# Aegis, Absorb and Reflect all stop the blow outright; Absorb then heals
	# what it would have done, Reflect throws it back (after the animation)
	var blocked := 0
	var riposte := 0
	if amount > 0 and _has(d, "aegis") and (mods.has("aegis") or _proc(d, "aegis")):
		d.shield_skill = "aegis"
	elif amount > 0 and _has(d, "absorb") and (mods.has("absorb") or _proc(d, "absorb")):
		d.shield_skill = "absorb"
	elif amount > 0 and _has(d, "reflect") and (mods.has("reflect") or _proc(d, "reflect")):
		d.shield_skill = "reflect"
	if d.shield_skill != "":
		blocked = amount
		amount = 0
		d.shielded = true
	if mods.has("silencer") and amount > 0:
		amount = d.hp  # no Parry, no Miracle: the blow is fatal
	# Luna and Eclipse cancel the passive reductions (Ward, Phase, Grit, Dread, Zen, Dominate), not Aegis or Parry
	var lifts := mods.has("silencer") or mods.has("luna") or mods.has("eclipse") or mods.has("detonate") or wheel_set
	if amount > 0 and not lifts and _has(d, "ward") and a.weapon_type in ["tome", "magic", "magitek"]:
		amount = maxi(1, amount / 2)  # Ward: magic only ever does half
		d.warded = true
	if amount > 0 and not lifts and _phases(a, d, outcome == "crit"):
		amount = maxi(1, amount * 2 / 3)  # Phase: a physical blow does a third less, unless it is a critical
		d.phased = true
	if amount > 0 and not lifts and _has(d, "grit") and d.hp * 2 <= d.max_hp:
		amount = maxi(1, amount / 2)  # Grit: half damage at half HP or less
		d.gritted = true
	if amount > 0 and not lifts and _has(d, "dread") and full:
		amount = maxi(1, amount / 2)  # Dread: half damage at full HP
		d.dreaded = true
	if amount > 0 and not lifts and _has(d, "zen") and a.hp >= a.max_hp:
		amount = maxi(1, amount / 2)  # Zen: half damage while the foe is at full HP
		d.zenned = true
	if amount > 0 and not lifts and _has(d, "dominate") and a.hp * 2 <= a.max_hp:
		amount = maxi(1, amount / 2)  # Dominate: half damage while the foe is at half HP or less
		d.dominating = true
	if amount > 0 and not mods.has("silencer") and not wheel_set and _has(d, "parry") and (mods.has("parry") or _proc(d, "parry")):
		amount = maxi(1, amount / 2)
		d.parried = true
	elif amount > 1 and not mods.has("silencer") and not wheel_set and _has(d, "riposte") and (mods.has("riposte") or _proc(d, "riposte")):
		# Riposte: a Parry that sends the half it caught back at the attacker
		riposte = amount - amount / 2
		amount = amount / 2
		d.parried = true
		d.riposted = true
	if mods.has("bane") and amount > 0 and d.hp > 1:
		amount = maxi(amount, d.hp - 1)  # after Parry: a parried Bane still bites to 1 HP
	if mods.has("sever") and amount > 0 and d.hp > 1:
		amount = maxi(amount, d.max_hp / 2)  # half their max HP: fatal at half HP or less
	var shown := amount  # the pop-up shows the full blow, even if the kill is clamped or survived
	# Endure (no roll) is checked first, so it does not waste a Miracle
	if amount >= d.hp and d.hp > 1 and not mods.has("silencer") and _has(d, "endure") and full:
		amount = d.hp - 1
		d.miracled = true
		d.endured = true
	if amount >= d.hp and d.hp > 1 and not mods.has("silencer") and _has(d, "miracle") and (mods.has("miracle")
			or _proc(d, "miracle")):
		amount = d.hp - 1
		d.miracled = true
	var dealt := mini(amount, d.hp)
	var blow := maxi(dealt, shown)  # the blow before the HP clamp, Endure and Miracle: what lifesteal and returns go by
	d.hp = maxi(0, d.hp - amount)
	d.pending_dmg = maxi(dealt, shown)
	d.pending_crit = outcome == "crit" or mods.has("silencer")
	await _face(a, d)
	var dims := mods.has("luna") or mods.has("bane") or mods.has("eclipse") or mods.has("sever") or mods.has("nox")
	if dims:
		await _tween_dim(0.5, 8)
	if a.weapon_type in ["bow", "magitek"] or d.weapon_type in ["bow", "magitek"]:
		kind = "ranged"  # nobody closes in on (or with) an archer or a gunner
	if a.bear or a.wolf or a.dragon or a.werewolf or a.elephant or a.reindeer or a.minotaur or a.troll or a.lizard or a.monk or a.muaythai or a.luchador or a.capoeirista or a.lionman or a.zombie or a.mummy or a.faceless or a.jiangshi or a.abomination or a.frankenstein:
		kind = "melee"  # a bear has nothing to throw: it always closes in
	if CRITS.get(a.cls, {}).get("close_only", false):
		kind = "melee"
	dodge_far = kind == "ranged" or a.weapon_type in ["tome", "magitek"]  # a shot or a spell, not a blow
	if mods.has("detonate") and CRITS.get(a.cls, {}).has("detonate"):
		await Callable(self, CRITS[a.cls]["detonate"]).call(a, d, outcome)
	elif mods.has("detonate") and a.mgolem:
		await anim_core_breach(a, d, outcome)
	elif mods.has("detonate"):
		await anim_detonate(a, d, outcome)
	elif mods.has("silencer") and a.hashashin:
		await anim_hashashin_silencer(a, d)
	elif mods.has("silencer") and a.reaper:
		await anim_reaper_silencer(a, d)
	elif mods.has("silencer") and a.deathknight:
		await anim_deathknight_silencer(a, d)
	elif mods.has("silencer") and a.necromancer:
		await anim_necromancer_silencer(a, d)
	elif mods.has("silencer") and CRITS.get(a.cls, {}).has("silencer"):
		await Callable(self, CRITS[a.cls]["silencer"]).call(a, d)
	elif mods.has("silencer"):
		await anim_silencer(a, d)
	elif a.weapon_type in ["tome", "magitek"]:
		# magic works at any range: cast from where you stand
		if outcome == "crit" and not (a.magigirl or a.bard or a.deepcaller or a.occultist or a.gazer or a.exorcist):
			await _crit_charge(a)
		if CRITS.get(a.cls, {}).has("ranged"):
			await Callable(self, CRITS[a.cls]["ranged"]).call(a, d, outcome)  # its criticals too
		elif outcome == "crit" and a.scribe:
			if absf(d.position.x - a.position.x) <= maxf(_reach(a, d), REACH) + RUN_SLACK:
				await anim_formal_complaint(a, d)
			else:
				await anim_bull_of_heaven(a, d)
		elif outcome == "crit" and a.cls == "seaelfwitch":
			if absf(d.position.x - a.position.x) <= maxf(_reach(a, d), REACH) + RUN_SLACK:
				await anim_moray(a, d)
			else:
				await anim_waterspout(a, d)
		elif outcome == "crit" and a.cls == "snowelf":
			if absf(d.position.x - a.position.x) <= maxf(_reach(a, d), REACH) + RUN_SLACK:
				await anim_winter_rose(a, d)
			else:
				await anim_first_snow(a, d)
		elif outcome == "crit" and a.cls == "unicorn":
			if absf(d.position.x - a.position.x) <= maxf(_reach(a, d), REACH) + RUN_SLACK:
				await anim_unicorn_toss(a, d)
			else:
				await anim_moonlit_lance(a, d)
		elif outcome == "crit" and a.cls == "pegasusmage":
			if absf(d.position.x - a.position.x) <= maxf(_reach(a, d), REACH) + RUN_SLACK:
				await anim_gale_wings(a, d)
			else:
				await anim_eye_of_the_storm(a, d)
		elif outcome == "crit" and a.cls == "starelf":
			if absf(d.position.x - a.position.x) <= maxf(_reach(a, d), REACH) + RUN_SLACK:
				await anim_little_star(a, d)
			else:
				await anim_the_great_bear(a, d)
		elif outcome == "crit" and a.cls == "yukionna":
			if absf(d.position.x - a.position.x) <= maxf(_reach(a, d), REACH) + RUN_SLACK:
				await anim_cold_kiss(a, d)
			else:
				await anim_whiteout(a, d)
		elif outcome == "crit" and a.opera:
			if absf(d.position.x - a.position.x) <= maxf(_reach(a, d), REACH) + RUN_SLACK:
				await anim_final_curtain(a, d)
			else:
				await anim_high_c(a, d)
		elif outcome == "crit" and a.fairylady:
			if absf(d.position.x - a.position.x) <= maxf(_reach(a, d), REACH) + RUN_SLACK:
				await anim_all_eyes_on_you(a, d)
			else:
				await anim_butterfly_effect(a, d)
		elif outcome == "crit" and a.fairy:
			if absf(d.position.x - a.position.x) <= maxf(_reach(a, d), REACH) + RUN_SLACK:
				await anim_make_a_wish(a, d)
			else:
				await anim_tied_with_a_bow(a, d)
		elif outcome == "crit" and a.lowelf:
			if absf(d.position.x - a.position.x) <= maxf(_reach(a, d), REACH) + RUN_SLACK:
				await anim_contact_shot(a, d)
			else:
				await anim_prism_cage(a, d)
		elif outcome == "crit" and a.trooper:
			if absf(d.position.x - a.position.x) <= maxf(_reach(a, d), REACH) + RUN_SLACK:
				await anim_jump_jets(a, d)
			else:
				await anim_seeker_swarm(a, d)
		elif a.trooper or a.lowelf:
			await _trooper_burst(a, d, outcome)  # their magic comes out of a gun
		elif outcome == "crit" and a.bard:
			if absf(d.position.x - a.position.x) <= maxf(_reach(a, d), REACH) + RUN_SLACK:
				await anim_discord(a, d)
			else:
				await anim_crescendo(a, d)
		elif outcome == "crit" and a.magigirl:
			if absf(d.position.x - a.position.x) <= maxf(_reach(a, d), REACH) + RUN_SLACK:
				await anim_heart_burst(a, d)
			else:
				await anim_starfall_transformation(a, d)
		elif outcome == "crit" and a.exorcist:
			if absf(d.position.x - a.position.x) <= maxf(_reach(a, d), REACH) + RUN_SLACK:
				await anim_asperges(a, d)
			else:
				await anim_rite_of_banishment(a, d)
		elif outcome == "crit" and a.gazer:
			if absf(d.position.x - a.position.x) <= maxf(_reach(a, d), REACH) + RUN_SLACK:
				await anim_stare_down(a, d)
			else:
				await anim_withering_gaze(a, d)
		elif outcome == "crit" and a.occultist:
			if absf(d.position.x - a.position.x) <= maxf(_reach(a, d), REACH) + RUN_SLACK:
				await anim_forbidden_page(a, d)
			else:
				await anim_the_summoning(a, d)
		elif outcome == "crit" and a.necromancer:
			if absf(d.position.x - a.position.x) <= maxf(_reach(a, d), REACH) + RUN_SLACK:
				await anim_soul_rend(a, d)
			else:
				await anim_raise_the_dead(a, d)
		elif outcome == "crit" and a.abyssal:
			if absf(d.position.x - a.position.x) <= maxf(_reach(a, d), REACH) + RUN_SLACK:
				await anim_ink_cloud(a, d)
			else:
				await anim_drowning_deep(a, d)
		elif outcome == "crit" and a.onmyoji:
			if absf(d.position.x - a.position.x) <= maxf(_reach(a, d), REACH) + RUN_SLACK:
				await anim_shikigami(a, d)
			else:
				await anim_five_point_seal(a, d)
		elif outcome == "crit" and a.koboldshaman:
			if absf(d.position.x - a.position.x) <= maxf(_reach(a, d), REACH) + RUN_SLACK:
				await anim_candle_flare(a, d)
			else:
				await anim_kobold_cave_in(a, d)
		elif outcome == "crit" and a.kooka:
			if absf(d.position.x - a.position.x) <= maxf(_reach(a, d), REACH) + RUN_SLACK:
				await anim_venom_drain(a, d)
			else:
				await anim_swamp_curse(a, d)
		elif outcome == "crit" and a.archmage:
			if absf(d.position.x - a.position.x) <= maxf(_reach(a, d), REACH) + RUN_SLACK:
				await anim_arcane_nova(a, d)
			else:
				await anim_meteor_storm(a, d)
		elif outcome == "crit" and a.skald:
			if absf(d.position.x - a.position.x) <= maxf(_reach(a, d), REACH) + RUN_SLACK:
				await anim_war_chant(a, d)
			else:
				await anim_thunder_saga(a, d)
		elif outcome == "crit" and a.fallen:
			if absf(d.position.x - a.position.x) <= maxf(_reach(a, d), REACH) + RUN_SLACK:
				await anim_dark_embrace(a, d)
			else:
				await anim_fall_from_grace(a, d)
		elif outcome == "crit" and a.gorgon:
			if absf(d.position.x - a.position.x) <= maxf(_reach(a, d), REACH) + RUN_SLACK:
				await anim_snake_nest(a, d)
			else:
				await anim_gorgons_glare(a, d)
		elif outcome == "crit" and a.siren:
			if absf(d.position.x - a.position.x) <= maxf(_reach(a, d), REACH) + RUN_SLACK:
				await anim_tidal_shriek(a, d)
			else:
				await anim_siren_lure(a, d)
		elif outcome == "crit" and a.banshee:
			if absf(d.position.x - a.position.x) <= maxf(_reach(a, d), REACH) + RUN_SLACK:
				await anim_grave_chill(a, d)
			else:
				await anim_the_keening(a, d)
		elif outcome == "crit" and a.magister:
			if absf(d.position.x - a.position.x) <= maxf(_reach(a, d), REACH) + RUN_SLACK:
				await anim_binding_sigil(a, d)
			else:
				await anim_celestial_archive(a, d)
		elif outcome == "crit" and a.gnomeng:
			if absf(d.position.x - a.position.x) <= maxf(_reach(a, d), REACH) + RUN_SLACK:
				await anim_percussive_maintenance(a, d)
			else:
				await anim_sentry_gun(a, d)
		elif outcome == "crit" and a.magitek:
			if absf(d.position.x - a.position.x) <= maxf(_reach(a, d), REACH) + RUN_SLACK:
				await anim_short_circuit(a, d)
			else:
				await anim_overcharge(a, d)
		elif outcome == "crit" and a.telekinetic:
			if absf(d.position.x - a.position.x) <= maxf(_reach(a, d), REACH) + RUN_SLACK:
				await anim_ragdoll(a, d)
			else:
				await anim_upheaval(a, d)
		elif outcome == "crit" and a.slimegirl:
			if absf(d.position.x - a.position.x) <= maxf(_reach(a, d), REACH) + RUN_SLACK:
				await anim_bubble_trap(a, d)
			else:
				await anim_ooze_rain(a, d)
		elif outcome == "crit" and a.deepcaller:
			if absf(d.position.x - a.position.x) <= maxf(_reach(a, d), REACH) + RUN_SLACK:
				await anim_the_lure(a, d)
			else:
				await anim_call_of_the_deep(a, d)
		elif outcome == "crit" and a.armored:
			await _rampart_pillars(a, d)
		elif outcome == "crit" and a.mounted:
			if absf(d.position.x - a.position.x) <= maxf(_reach(a, d), REACH) + RUN_SLACK:
				await anim_starfall_ring(a, d)
			else:
				await anim_arcane_cavalcade(a, d)
		else:
			await _cast(a, d, outcome)
		if outcome == "crit":
			_tween_dim(0.0, 12)
	elif kind == "ranged":
		if outcome == "crit" and not (a.weapon_type in ["bow", "magitek"] and (a.miko or a.wolfmount or a.artificer or a.birdmount or a.witchhunter or a.cowboy or a.buccaneer)):
			await _crit_charge(a)
		await anim_ranged(a, d, outcome)
		if outcome == "crit":
			_tween_dim(0.0, 12)
	elif outcome == "crit":
		# the crit is chosen by distance (and weapon)
		# a dagger's lunge is short: anything within sword range counts as close
		var close := absf(d.position.x - a.position.x) <= maxf(_reach(a, d), REACH) + RUN_SLACK
		if CRITS.has(a.cls):
			await Callable(self, CRITS[a.cls]["close" if close else "far"]).call(a, d)
		elif a.crab:
			if close:
				await anim_crab_clamp(a, d)
			else:
				await anim_high_tide(a, d)
		elif a.triceratops:
			if close:
				await anim_horn_over(a, d)
			else:
				await anim_red_frill(a, d)
		elif a.cerberus:
			if close:
				await anim_no_way_out(a, d)
			else:
				await anim_howl_of_hades(a, d)
		elif a.frosttroll:
			if close:
				await anim_frozen_solid(a, d)
			else:
				await anim_black_ice(a, d)
		elif a.henshin:
			if close:
				await anim_full_charge(a, d)
			else:
				await anim_final_form(a, d)
		elif a.mime:
			if close:
				await anim_inside_box(a, d)
			else:
				await anim_piano_drop(a, d)
		elif a.frankenstein:
			if close:
				await anim_monster_mash(a, d)
			else:
				await anim_its_alive(a, d)
		elif a.knuckleduster:
			if close:
				await anim_lasting_impression(a, d)
			else:
				await anim_penny_drops(a, d)
		elif a.hussite:
			if close:
				await anim_threshing_time(a, d)
			else:
				await anim_war_wagon(a, d)
		elif a.cataphract:
			if close:
				await anim_stand_in_the_stirrups(a, d)
			else:
				await anim_carried_away(a, d)
		elif a.inuit:
			if close:
				await anim_breathing_hole(a, d)
			else:
				await anim_dog_team(a, d)
		elif a.lumberjack:
			if close:
				await anim_felling_cut(a, d)
			else:
				await anim_log_drive(a, d)
		elif a.zebrarider:
			if close:
				await anim_hindsight(a, d)
			else:
				await anim_dazzle(a, d)
		elif a.fairyknight:
			if close:
				await anim_locking_horns(a, d)
			else:
				await anim_fairy_ring(a, d)
		elif a.abomination:
			if close:
				await anim_armed_and_dangerous(a, d)
			else:
				await anim_piece_by_piece(a, d)
		elif a.wyrm:
			if close:
				await anim_heavenly_coils(a, d)
			else:
				await anim_chasing_the_pearl(a, d)
		elif a.troll:
			if close:
				await anim_caught_by_the_sun(a, d)
			else:
				await anim_tusk_and_furrow(a, d)
		elif a.caveelf:
			if close:
				await anim_stalactite(a, d)
			else:
				await anim_pitch_black(a, d)
		elif a.orc:
			if close:
				await anim_drive_it_home(a, d)
			else:
				await anim_bury_the_hatchet(a, d)
		elif a.jiangshi:
			if close:
				await anim_last_breath(a, d)
			else:
				await anim_seal_broken(a, d)
		elif a.gnomemech:
			if close:
				await anim_high_rise(a, d)
			else:
				await anim_tunnel_vision(a, d)
		elif a.cyclops:
			if close:
				await anim_pillar_and_pound(a, d)
			else:
				await anim_batter_up(a, d)
		elif a.ogre:
			if close:
				await anim_tenderizer(a, d)
			else:
				await anim_fee_fi_fo_fum(a, d)
		elif a.hobgoblin:
			if close:
				await anim_barracks_brawl(a, d)
			else:
				await anim_iron_jaws(a, d)
		elif a.seaelf:
			if close:
				await anim_ebb_and_flow(a, d)
			else:
				await anim_serpent_of_the_deep(a, d)
		elif a.darkelf:
			if close:
				await anim_black_moon(a, d)
			else:
				await anim_your_own_shadow(a, d)
		elif a.capoeirista:
			if close:
				await anim_rasteira(a, d)
			else:
				await anim_roda(a, d)
		elif a.varangian:
			if close:
				await anim_halfdan_was_here(a, d)
			else:
				await anim_greek_fire(a, d)
		elif a.tlingit:
			if close:
				await anim_the_other_end(a, d)
			else:
				await anim_box_of_daylight(a, d)
		elif a.luchador:
			if close:
				await anim_comet_suplex(a, d)
			else:
				await anim_top_rope(a, d)
		elif a.sharktooth:
			if close:
				await anim_do_not_touch(a, d)
			else:
				await anim_in_the_water(a, d)
		elif a.falxman:
			if close:
				await anim_carved_in_stone(a, d)
			else:
				await anim_howl_of_the_draco(a, d)
		elif a.hwarang:
			if close:
				await anim_mask_dance(a, d)
			else:
				await anim_split_rock(a, d)
		elif a.nihang:
			if close:
				await anim_gatka(a, d)
			else:
				await anim_ring_of_steel(a, d)
		elif a.agojie:
			if close:
				await anim_great_razor(a, d)
			else:
				await anim_wall_of_thorns(a, d)
		elif a.shotelai:
			if close:
				await anim_around_the_guard(a, d)
			else:
				await anim_hook_and_haul(a, d)
		elif a.chasqui:
			if close:
				await anim_special_delivery(a, d)
			else:
				await anim_royal_road(a, d)
		elif a.maasai:
			if close:
				await anim_lion_hunt(a, d)
			else:
				await anim_adumu(a, d)
		elif a.paladin:
			if close:
				await anim_laying_on_of_hands(a, d)
			else:
				await anim_first_light(a, d)
		elif a.flower:
			if close:
				await anim_loves_me_not(a, d)
			else:
				await anim_smell_the_flowers(a, d)
		elif a.draugr:
			if close:
				await anim_grave_pull(a, d)
			else:
				await anim_dead_mans_stare(a, d)
		elif a.diver:
			if close:
				await anim_open_porthole(a, d)
			else:
				await anim_full_fathom_five(a, d)
		elif a.katar:
			if close:
				await anim_three_blades(a, d)
			else:
				await anim_tall_grass(a, d)
		elif a.trex:
			if close:
				await anim_short_arms(a, d)
			else:
				await anim_tremors(a, d)
		elif a.sphinx:
			if close:
				await anim_three_ages(a, d)
			else:
				await anim_wrong_answer(a, d)
		elif a.drider:
			if close:
				await anim_eight_stilettos(a, d)
			else:
				await anim_marionette(a, d)
		elif a.spiderrider:
			if close:
				await anim_hop_and_stab(a, d)
			else:
				await anim_web_swing(a, d)
		elif a.chirurgion:
			if close:
				await anim_open_surgery(a, d)
			else:
				await anim_sutures(a, d)
		elif a.wuxia:
			if close:
				await anim_bamboo_dance(a, d)
			else:
				await anim_ten_thousand_swords(a, d)
		elif a.meteorhammer:
			if close:
				await anim_coiling_dragon(a, d)
			else:
				await anim_falling_star(a, d)
		elif a.nun:
			if close:
				await anim_vespers(a, d)
			else:
				await anim_rose_window(a, d)
		elif a.plainsrider:
			if close:
				await anim_ride_the_circle(a, d)
			else:
				await anim_over_the_flank(a, d)
		elif a.spider:
			if close:
				await anim_cocoon(a, d)
			else:
				await anim_web_snare(a, d)
		elif a.ox:
			if close:
				await anim_stubborn(a, d)
			else:
				await anim_plough_the_field(a, d)
		elif a.xiaolin:
			if close:
				await anim_five_animals(a, d)
			else:
				await anim_golden_palm(a, d)
		elif a.dryad:
			if close:
				await anim_thorn_waltz(a, d)
			else:
				await anim_briar_snare(a, d)
		elif a.cossack:
			if close:
				await anim_flankirovka(a, d)
			else:
				await anim_hopak(a, d)
		elif a.elfmage:
			if close:
				await anim_phase_cut(a, d)
			else:
				await anim_light_lance(a, d)
		elif a.yamabushi:
			if close:
				await anim_conch_blast(a, d)
			else:
				await anim_kuji_kiri(a, d)
		elif a.jaguar:
			if close:
				await anim_obsidian_fangs(a, d)
			else:
				await anim_pounce(a, d)
		elif a.dogsoldier:
			if close:
				await anim_dog_rope(a, d)
			else:
				await anim_counting_coup(a, d)
		elif a.mgolem:
			if close:
				await anim_piston_barrage(a, d)
			else:
				await anim_rocket_fist(a, d)
		elif a.centurion:
			if close:
				await anim_shield_and_gladius(a, d)
			else:
				await anim_pilum_charge(a, d)
		elif a.jitte:
			if close:
				await anim_blade_catch(a, d)
			else:
				await anim_torinawa(a, d)
		elif a.spy:
			if close:
				await anim_cloak_and_dagger(a, d)
			else:
				await anim_behind_you(a, d)
		elif a.highlander:
			if close:
				await anim_highland_fling(a, d)
			else:
				await anim_caber_toss(a, d)
		elif a.berserker:
			if close:
				await anim_red_mist(a, d)
			else:
				await anim_bear_shirt(a, d)
		elif a.mimic:
			if close:
				await anim_devour(a, d)
			else:
				await anim_fools_gold(a, d)
		elif a.slimey:
			if close:
				await anim_super_size(a, d)
			else:
				await anim_boing_boing(a, d)
		elif a.snailknight:
			if close:
				await anim_slime_and_steel(a, d)
			else:
				await anim_slow_and_steady(a, d)
		elif a.golem and not a.treant:
			if close:
				await anim_monolith(a, d)
			else:
				await anim_landslide(a, d)
		elif a.wyvern:
			if close:
				await anim_venom_lash(a, d)
			else:
				await anim_stinger_dive(a, d)
		elif a.gobtower:
			if close:
				await anim_double_trouble(a, d)
			else:
				await anim_tower_topple(a, d)
		elif a.urumi:
			if close:
				await anim_serpent_coil(a, d)
			else:
				await anim_steel_ribbons(a, d)
		elif a.mummy:
			if close:
				await anim_sealed_in_linen(a, d)
			else:
				await anim_curse_of_the_tomb(a, d)
		elif a.faceless:
			if close:
				await anim_no_face(a, d)
			else:
				await anim_static(a, d)
		elif a.treant:
			if close:
				await anim_timber(a, d)
			else:
				await anim_root_snare(a, d)
		elif a.hydra:
			if close:
				await anim_venom_torrent(a, d)
			else:
				await anim_many_headed_strike(a, d)
		elif a.zombie:
			if close:
				await anim_brains(a, d)
			else:
				await anim_hungry_dead(a, d)
		elif a.hashashin:
			if close:
				await anim_whispered_death(a, d)
			else:
				await anim_veil_of_smoke(a, d)
		elif a.vamphunter:
			if close:
				await anim_daybreak(a, d)
			else:
				await anim_silver_lash(a, d)
		elif a.lionman:
			if close:
				await anim_savage_maul(a, d)
			else:
				await anim_king_of_beasts(a, d)
		elif a.matador:
			if close:
				await anim_moment_of_truth(a, d)
			else:
				await anim_ole(a, d)
		elif a.poledancer:
			if close:
				await anim_heel_drop(a, d)
			else:
				await anim_center_stage(a, d)
		elif a.prisoner:
			if close:
				await anim_hard_time(a, d)
			else:
				await anim_hammer_throw(a, d)
		elif a.mamluk:
			if close:
				await anim_steel_whirlwind(a, d)
			else:
				await anim_furusiyya(a, d)
		elif a.muaythai:
			if close:
				await anim_the_clinch(a, d)
			else:
				await anim_flying_knee(a, d)
		elif a.rajput:
			if close:
				await anim_khanda_and_dhal(a, d)
			else:
				await anim_saffron_charge(a, d)
		elif a.skeleton and a.mounted:
			if close:
				await anim_trample_and_reap(a, d)
			else:
				await anim_pale_charge(a, d)
		elif a.skeleton:
			if close:
				await anim_danse_macabre(a, d)
			else:
				await anim_rattle_and_reform(a, d)
		elif a.lizbandit:
			if close:
				await anim_highway_robbery(a, d)
			else:
				await anim_axe_storm(a, d)
		elif a.balrog:
			if close:
				await anim_inferno(a, d)
			else:
				await anim_whip_of_flame(a, d)
		elif a.headless and a.mounted:
			if close:
				await anim_reaping_wheel(a, d)
			else:
				await anim_jack_o_lantern(a, d)
		elif a.headless:
			if close:
				await anim_soulfire_blade(a, d)
			else:
				await anim_phantom_stride(a, d)
		elif a.oni:
			if close:
				await anim_mountain_breaker(a, d)
			else:
				await anim_thunder_drop(a, d)
		elif a.caveman:
			if close:
				await anim_bonk_bonk_bonk(a, d)
			else:
				await anim_big_rock(a, d)
		elif a.amazon:
			if close:
				await anim_high_leap(a, d)
			else:
				await anim_javelin_gallop(a, d)
		elif a.centauress:
			if close:
				await anim_dance_of_hooves(a, d)
			else:
				await anim_buckler_rush(a, d)
		elif a.executioner:
			if close:
				await anim_the_sentence(a, d)
			else:
				await anim_the_long_walk(a, d)
		elif a.centaur:
			if close:
				await anim_hoof_and_hew(a, d)
			else:
				await anim_stampede(a, d)
		elif a.hussar:
			if close:
				await anim_pennant_whirl(a, d)
			else:
				await anim_winged_charge(a, d)
		elif a.hoplite:
			if close:
				await anim_shield_and_spear(a, d)
			else:
				await anim_phalanx(a, d)
		elif a.kraken:
			if close:
				await anim_crushing_grip(a, d)
			else:
				await anim_from_the_depths(a, d)
		elif a.maid:
			if close:
				await anim_tidy_up(a, d)
			else:
				await anim_silver_service(a, d)
		elif a.minoknight:
			if close:
				await anim_hammerfall(a, d)
			else:
				await anim_bull_rush(a, d)
		elif a.horseknight:
			if close:
				await anim_iron_bronco(a, d)
			else:
				await anim_wild_gallop(a, d)
		elif a.demonlord:
			if close:
				await anim_doom_cleave(a, d)
			else:
				await anim_hellgate(a, d)
		elif a.saboteur:
			if close:
				await anim_parting_gift(a, d)
			else:
				await anim_demolition(a, d)
		elif a.maori:
			if close:
				await anim_taiaha_whirl(a, d)
			else:
				await anim_the_challenge(a, d)
		elif a.miner:
			if close:
				await anim_mother_lode(a, d)
			else:
				await anim_cave_in(a, d)
		elif a.eaglewarrior:
			if close:
				await anim_obsidian_edge(a, d)
			else:
				await anim_sky_hunter(a, d)
		elif a.vampire:
			if close:
				await anim_crimson_waltz(a, d)
			else:
				await anim_night_flight(a, d)
		elif a.tengu:
			if close:
				await anim_feather_storm(a, d)
			else:
				await anim_tengu_gale(a, d)
		elif a.alchemist:
			if close:
				await anim_transmutation(a, d)
			else:
				await anim_volatile_flask(a, d)
		elif a.gravedigger:
			if close:
				await anim_last_rites(a, d)
			else:
				await anim_six_feet_under(a, d)
		elif a.mermaid:
			if close:
				await anim_tidal_cross(a, d)
			else:
				await anim_riptide(a, d)
		elif a.merman:
			if close:
				await anim_whirlpool(a, d)
			else:
				await anim_tidal_charge(a, d)
		elif a.lamia:
			if close:
				await anim_constrict(a, d)
			else:
				await anim_striking_cobra(a, d)
		elif a.harpy and a.angel:
			if close:
				await anim_wings_of_grace(a, d)
			else:
				await anim_judgment_from_on_high(a, d)
		elif a.harpy and a.fury:
			if close:
				await anim_scourge(a, d)
			else:
				await anim_the_hunt(a, d)
		elif a.harpy and a.valkyrie:
			if close:
				await anim_chooser_of_the_slain(a, d)
			else:
				await anim_skybreaker(a, d)
		elif a.succubus:
			if close:
				await anim_hell_hath_no_fury(a, d)
			else:
				await anim_fatal_attraction(a, d)
		elif a.acrobat:
			if close:
				await anim_cartwheel_crash(a, d)
			else:
				await anim_pole_vault(a, d)
		elif a.judge:
			if close:
				await anim_the_verdict(a, d)
			else:
				await anim_order_in_the_court(a, d)
		elif a.slime:
			if close:
				await anim_engulf(a, d)
			else:
				await anim_big_bounce(a, d)
		elif a.demon:
			if close:
				await anim_hellfire_edge(a, d)
			else:
				await anim_infernal_dive(a, d)
		elif a.imp:
			if close:
				await anim_pester(a, d)
			else:
				await anim_now_you_see_me(a, d)
		elif a.deathknight:
			if close:
				await anim_the_harvest(a, d)
			else:
				await anim_grasp_of_the_grave(a, d)
		elif a.blacksmith:
			if close:
				await anim_the_tempering(a, d)
			else:
				await anim_strike_while_hot(a, d)
		elif a.farmer:
			if close:
				await anim_pitch_over(a, d)
			else:
				await anim_make_hay(a, d)
		elif a.basilisk:
			if close:
				await anim_venom_fangs(a, d)
			else:
				await anim_burrowing_strike(a, d)
		elif a.cockatrice:
			if close:
				await anim_pecking_frenzy(a, d)
			else:
				await anim_crowing_dive(a, d)
		elif a.kitsune:
			if close:
				await anim_fox_illusions(a, d)
			else:
				await anim_foxfire_volley(a, d)
		elif a.tiger:
			if close:
				await anim_raking_claws(a, d)
			else:
				await anim_stalk_and_pounce(a, d)
		elif a.kiba:
			if close:
				await anim_hoof_and_blade(a, d)
			else:
				await anim_riding_draw(a, d)
		elif a.druid:
			if close:
				await anim_bear_form(a, d)
			else:
				await anim_grasping_roots(a, d)
		elif a.immortal:
			if close:
				await anim_counterweight(a, d)
			else:
				await anim_ten_thousand(a, d)
		elif a.kobold:
			if close:
				await anim_dirty_trick(a, d)
			else:
				await anim_kobold_swarm(a, d)
		elif a.lord:
			if close:
				await anim_royal_decree(a, d)
			else:
				await anim_sovereign_lance(a, d)
		elif a.pharaoh:
			if close:
				await anim_eternal_rest(a, d)
			else:
				await anim_plague_of_locusts(a, d)
		elif a.landsknecht:
			if close:
				await anim_mordhau(a, d)
			else:
				await anim_double_pay(a, d)
		elif a.adventurer:
			if close:
				await anim_spin_the_top(a, d)
			else:
				await anim_swing_across(a, d)
		elif a.plaguedoc:
			if close:
				await anim_house_call(a, d)
			else:
				await anim_miasma(a, d)
		elif a.monk:
			if close:
				await anim_seven_penances(a, d)
			else:
				await anim_holy_spirits(a, d)
		elif a.yeti:
			if close:
				await anim_abominable_slam(a, d)
			else:
				await anim_avalanche(a, d)
		elif a.ringmaster:
			if close:
				await anim_showstopper(a, d)
			else:
				await anim_main_event(a, d)
		elif a.kunoichi:
			if close:
				await anim_shadow_sickle(a, d)
			else:
				await anim_whirlwind_snare(a, d)
		elif a.sohei:
			if close:
				await anim_waterwheel(a, d)
			else:
				await anim_bell_of_the_mountain(a, d)
		elif a.mistress:
			if close:
				await anim_kneel(a, d)
			else:
				await anim_make_them_dance(a, d)
		elif a.gnome:
			if close:
				await anim_lawn_ornament(a, d)
			else:
				await anim_toadstool_bounce(a, d)
		elif a.zulu:
			if close:
				await anim_shield_hook(a, d)
			else:
				await anim_horns_of_the_buffalo(a, d)
		elif a.merchant:
			if close:
				await anim_hard_bargain(a, d)
			else:
				await anim_gold_rush(a, d)
		elif a.elder:
			if close:
				await anim_one_tap(a, d)
			else:
				await anim_spry_after_all(a, d)
		elif a.inquisitor:
			if close:
				await anim_verdict(a, d)
			else:
				await anim_brand_of_judgement(a, d)
		elif a.martial:
			if close:
				await anim_rising_storm(a, d)
			else:
				await anim_soaring_kick(a, d)
		elif a.bayonet:
			if close:
				await anim_butt_and_bayonet(a, d)
			else:
				await anim_fire_and_charge(a, d)
		elif a.lizard:
			if close:
				await anim_venom_fang(a, d)
			else:
				await anim_swamp_rush(a, d)
		elif a.goblin:
			if close:
				await anim_head_hacker(a, d)
			else:
				await anim_bomb_and_bash(a, d)
		elif a.birdmount:
			if close:
				await anim_beak_and_blade(a, d)
			else:
				await anim_gale_stride(a, d)
		elif a.bearmount:
			if close:
				await anim_maul_and_spear(a, d)
			else:
				await anim_ursine_charge(a, d)
		elif a.nightlady:
			if close:
				await anim_midnight_waltz(a, d)
			else:
				await anim_moonlit_lash(a, d)
		elif a.musketeer:
			if close:
				await anim_cape_riposte(a, d)
			else:
				await anim_volley_advance(a, d)
		elif a.janissary:
			if close:
				await anim_point_blank(a, d)
			else:
				await anim_thunder_volley(a, d)
		elif a.valkyrie:
			if close:
				await anim_winged_judgment(a, d)
			else:
				await anim_stormwing_dive(a, d)
		elif a.shamshir:
			if close:
				await anim_crescent_moon(a, d)
			else:
				await anim_desert_mirage(a, d)
		elif a.dragoon:
			if close:
				await anim_wyrmfire_lance(a, d)
			else:
				await anim_skyfall_lance(a, d)
		elif a.pirate:
			if close:
				await anim_parrot_ambush(a, d)
			else:
				await anim_boarding_swing(a, d)
		elif a.jester:
			if close:
				await anim_grand_finale(a, d)
			else:
				await anim_knife_cascade(a, d)
		elif a.minotaur:
			if close:
				await anim_horn_toss(a, d)
			else:
				await anim_labyrinth_charge(a, d)
		elif a.ninja:
			if close:
				await anim_shadow_clones(a, d)
			else:
				await anim_shadow_strike(a, d)
		elif a.fish:
			if close:
				await anim_maelstrom(a, d)
			else:
				await anim_tidal_harpoon(a, d)
		elif a.weapon_type == "flail":
			if close:
				await anim_chain_storm(a, d)
			else:
				await anim_iron_comet(a, d)
		elif a.gladiator:
			if close:
				await anim_crowd_pleaser(a, d)
			else:
				await anim_lions_leap(a, d)
		elif a.psychic:
			if close:
				await anim_psychic_crush(a, d)
			else:
				await anim_mind_hurl(a, d)
		elif a.reaper:
			if close:
				await anim_grim_harvest(a, d)
			else:
				await anim_reaping_crescent(a, d)
		elif a.werewolf:
			if close:
				await anim_rending_frenzy(a, d)
			else:
				await anim_moonlit_pounce(a, d)
		elif a.dragon:
			if close:
				await anim_inferno_maw(a, d)
			else:
				await anim_skyfall_fangs(a, d)
		elif a.brigand:
			if close:
				await anim_pillage(a, d)
			else:
				await anim_hurl_and_hack(a, d)
		elif a.corsair:
			if close:
				await anim_cutlass_flourish(a, d)
			else:
				await anim_broadside(a, d)
		elif a.viking:
			if close:
				await anim_berserker_fury(a, d)
			else:
				await anim_shield_rush(a, d)
		elif a.wolf:
			if close:
				await anim_wolf_frenzy(a, d)
			else:
				await anim_wolf_lunge(a, d)
		elif a.bear:
			if close:
				await anim_bear_maul(a, d)
			else:
				await anim_bear_charge(a, d)
		elif a.weapon_type == "holystaff":
			if close:
				await anim_penance(a, d)
			else:
				await anim_blessed_rush(a, d)
		elif a.dancer:
			if close:
				await anim_blade_waltz(a, d)
			else:
				await anim_sword_dance(a, d)
		elif a.weapon_type == "katana":
			if close:
				await anim_swallow_return(a, d)
			else:
				await anim_quickdraw(a, d)
		elif a.weapon_type == "rapier":
			if close:
				await anim_rapier_flourish(a, d)
			else:
				await anim_fleche(a, d)
		elif a.reindeer:
			if close:
				await anim_antler_fury(a, d)
			else:
				await anim_aurora_charge(a, d)
		elif a.elephant:
			if close:
				await anim_elephant_stomp(a, d)
			else:
				await anim_elephant_stampede(a, d)
		elif a.assassin:
			if close:
				await anim_death_mark(a, d)
			else:
				await anim_thousand_cuts(a, d)
		elif a.weapon_type == "dagger":
			if close:
				await anim_dagger_flurry(a, d)
			else:
				await anim_vanish_step(a, d)
		elif a.armored:
			if close:
				await anim_armor_crush(a, d)
			else:
				await anim_armor_charge(a, d)
		elif a.gryphon:
			if close:
				await anim_gryphon_tempest(a, d)
			else:
				await anim_gryphon_stoop(a, d)
		elif a.winged:
			if close:
				await anim_peg_triple(a, d)
			else:
				await anim_peg_dive(a, d)
		elif a.drake:
			if close:
				await anim_drake_maw(a, d)
			else:
				await anim_drake_pounce(a, d)
		elif a.mounted:
			if close:
				await anim_horse_stomp(a, d)
			else:
				await anim_horse_charge(a, d)
		elif a.weapon_type == "staff":
			if close:
				await anim_staff_flurry(a, d)
			else:
				await anim_staff_vault(a, d)
		elif a.weapon_type == "spear":
			if close:
				await anim_spear_flurry(a, d)
			else:
				await anim_spear_charge(a, d)
		elif a.weapon_type == "axe":
			if close:
				await anim_axe_whirl(a, d)
			else:
				await anim_axe_slam(a, d)
		elif close:
			await anim_crit_through(a, d)
		else:
			await anim_crit_rush(a, d)
	else:
		await anim_melee(a, d, outcome)
	if dims:
		_tween_dim(0.0, 12)
	while d.shown_hp > d.hp or d.reacting:
		await wait(1)
	d.pending_dmg = 0
	var shield := d.shield_skill
	d.shield_skill = ""
	d.shielded = false
	d.parried = false
	d.riposted = false
	d.warded = false
	d.phased = false
	d.gritted = false
	d.dreaded = false
	d.zenned = false
	d.dominating = false
	if d.miracled:
		d.miracled = false
		await _miracle_glow(d, SKILL_COLORS["endure"] if d.endured else Color(1, 0.95, 0.6))
		d.endured = false
	if not mods.has("silencer"):
		await _revive(d)  # a Silencer is final, as it is for Miracle
	if mods.has("detonate"):
		return await _detonated(a, d)  # nothing answers it: the attacker is already gone
	if shield == "absorb" and d.hp < d.max_hp:
		await _heal(d, blocked, SKILL_COLORS["absorb"])
	elif shield == "reflect":
		if await _counter(d, a, blocked, "reflect"):
			return true
	if riposte > 0 and d.hp > 0:
		if await _counter(d, a, riposte, "riposte"):
			return true
	if mods.has("sol") and dealt > 0 and a.hp < a.max_hp:
		await _heal(a, blow)
	if wheel == 8 and outcome != "miss" and a.hp < a.max_hp:
		await _heal(a, a.max_hp - a.hp, SKILL_COLORS["roulette"])
	elif wheel == 0 and dealt > 0 and d.hp > 0:
		if await _counter(d, a, maxi(1, blow / 2), "roulette"):
			return true
	# Leech is passive: every blow that deals damage drinks a quarter of it back
	# (scripted scenes only show it when the plan forces it)
	if _has(a, "leech") and dealt > 0 and a.hp < a.max_hp and (current == "random" or mods.has("leech")):
		_proc_label(a, "leech")
		await _leech(a, d, maxi(1, blow / 4))
	# Rally is passive: a survivor heals a quarter of the blow back
	if _has(d, "rally") and dealt > 0 and d.hp > 0 and (current == "random" or mods.has("rally")):
		_proc_label(d, "rally")
		await _heal(d, maxi(1, blow / 4), SKILL_COLORS["rally"])
	# Thorn is passive: a survivor throws a quarter of the blow back
	if _has(d, "thorn") and dealt > 0 and d.hp > 0 and (current == "random" or mods.has("thorn")):
		if await _counter(d, a, maxi(1, blow / 4), "thorn"):
			return true
	# Echo is passive: an aftershock of a quarter of the blow; it can kill
	# Encore: the whole blow again, in place of the Echo
	if dealt > 0 and d.hp > 0 and _has(a, "encore") and (mods.has("encore") or _proc(a, "encore")):
		if await _echo(a, d, blow, "encore"):
			return true
	elif _has(a, "echo") and dealt > 0 and d.hp > 0 and (current == "random" or mods.has("echo")):
		if await _echo(a, d, maxi(1, blow / 4)):
			return true
	if dealt > 0 and d.hp > 0 and _has(d, "counter") and (mods.has("counter") or _proc(d, "counter")):
		if await _counter(d, a, blow):
			return true
	# Regen: a hurt survivor may knit back to full HP
	if dealt > 0 and d.hp > 0 and d.hp < d.max_hp and _has(d, "regen") and (mods.has("regen") or _proc(d, "regen")):
		_proc_label(d, "regen")
		await _heal(d, d.max_hp - d.hp, SKILL_COLORS["regen"])
	if dealt > 0 and d.hp > 0:
		if await _survive_procs(d, a, mods):
			return true
	# Freeze: every blow that lands may thaw a defender who was frozen as it began, after the
	# procs above (one their own Chaos froze just now stays frozen)
	if d.frozen and d.hp > 0 and outcome != "miss" and (mods.has("thaw")
			or (was_frozen and current == "random" and battle_rng.randi_range(0, 99) < 50)):
		await _thaw(d)
	if d.hp <= 0:
		if mods.has("silencer"):
			await die(d)  # final: no Hurrah either
			return true
		if await _fall(d, a):
			return true
	if a.frozen and d.frozen and a.hp > 0 and d.hp > 0:
		await _ice_draw()  # nobody can move again: a draw
		return true
	await wait(6)
	return false


## Both fighters frozen (Chaos can do it): neither can ever act again, so the battle is a draw.
func _ice_draw() -> void:
	sfx("armor", 0.8, -4.0)
	flash = 0.3
	await wait(30)
	banner = _round_result(null)
	banner_t = 2.2
	await wait(40)


## A survivor's procs after the blow that hurt them: Equality (when they have
## less HP than the attacker), then the Spite / Focus / Hype / Surge / Deathmatch buffs,
## then Chaos. Returns true if the attacker's Mirror turned one of them into the end of the battle.
func _survive_procs(d: Fighter, a: Fighter, mods: Dictionary) -> bool:
	if d.hp < a.hp and _has(d, "equality") and (mods.has("equality") or _proc(d, "equality")):
		if await _equality(d, a):
			return true
	if not d.spited and _has(d, "spite") and (mods.has("spite") or _proc(d, "spite")):
		d.spited = not d.disarmed  # Spite and Disarm cancel out
		d.disarmed = false
		await _buff(d, "spite")
	if not d.focused and _hit_chance(d, a) < 100 and _has(d, "focus") and (mods.has("focus") or _proc(d, "focus")):
		d.focused = not d.hexed  # Focus and Hex cancel out
		d.hexed = false
		await _buff(d, "focus")
	if not d.hyped and _crt(d) < 100 and _has(d, "hype") and (mods.has("hype") or _proc(d, "hype")):
		d.hyped = not d.dulled  # Hype and Dull cancel out
		d.dulled = false
		await _buff(d, "hype")
	if not d.surged and _has_chances(d) and _has(d, "surge") and (mods.has("surge") or _proc(d, "surge")):
		d.surged = true
		await _buff(d, "surge")
		await _restore_skills(d)
	if not (d.spited and a.spited) and _has(d, "deathmatch") and (mods.has("deathmatch") or _proc(d, "deathmatch")):
		await _deathmatch(d, a)
	if _has(d, "chaos") and (mods.has("chaos") or _proc(d, "chaos")):
		return await _chaos(d, a, mods.get("chaos_rolls", []))
	return false


## True if a fighter has a %-chance skill for Surge to work on, besides Surge itself.
func _has_chances(f: Fighter) -> bool:
	for k in f.skills:
		if k != "surge" and int(f.skills[k]) > 0:
			return true
	if f.skills.has("emulate"):
		var o := _foe(f)
		for k in o.skills:
			if k != "surge" and int(o.skills[k]) > 0:
				return true
	return false


## Deathmatch: both fighters get Spite's double damage (or lose their Disarm
## instead), each with a red ring and a flashing DMG on the HUD.
func _deathmatch(o: Fighter, f: Fighter) -> void:
	_proc_label(o, "deathmatch", 0, 2)  # (the second row is DMG UP)
	o.glint = 1.0
	flash = 0.3
	for x: Fighter in [o, f]:
		fx.append({"type": "circle", "p": x.position, "col": SKILL_COLORS["deathmatch"], "life": 1.0, "age": 0.0})
		if x.spited:
			continue  # already doubled: nothing more to gain
		x.spited = not x.disarmed  # as with Spite, a Disarm and this cancel out
		x.disarmed = false
		x.disarm_t = 1.0
		x.flash = 0.5
		# side by side, not on top of each other, when they stand close
		var side := _away(f if x == o else o, x)
		_text_pop("DMG UP", x.position + Vector2(-12 + side * 16, -68), Color(0.45, 1.0, 0.5))
	await wait(30)


## Echo: a pale ring and a second, smaller impact on the defender. Encore uses it
## too, with a second ring and an impact as solid as the first. Off the defender's Mirror
## it hits the attacker instead; returns true if that ends the battle.
func _echo(a: Fighter, d: Fighter, amount: int, skill := "echo") -> bool:
	var col: Color = SKILL_COLORS[skill]
	var full := skill == "encore"
	_proc_label(a, skill)
	if full:
		a.glint = 1.0
		fx.append({"type": "circle", "p": a.position, "col": col, "life": 1.0, "age": 0.0})
	await wait(16 if full else 8)
	fx.append({"type": "circle", "p": d.position, "col": col, "life": 1.0, "age": 0.0})
	for i in 20 if full else 10:
		fx.append({"type": "spark", "p": d.position + Vector2(rng.randf_range(-6, 6), rng.randf_range(-26, -6)),
			"v": Vector2(rng.randf_range(-50, 50), rng.randf_range(-50, 20)), "col": col,
			"life": 1.0, "age": 0.0})
	if _mirrored(d, a):
		await _mirror(d, a)
		return await _take_back(a, d, amount)
	if _has(d, "poise"):
		await _poise(d)
		return false
	var dealt := mini(amount, d.hp)
	d.hp -= dealt
	d.pending_dmg = amount  # full blow, even if clamped by HP
	d.pending_crit = false
	d.flash = 0.8
	flash = 0.2
	shake = 1.5
	if full:
		_hit_sound(a, d, false)
		flash = 0.5
		shake = 4.0
		_knock(d, _away(a, d), 4.0)
	await _drain(d)
	await _revive(d)
	await wait(6)
	return false


## Counter: the defender throws the blow's damage straight back. Returns true
## if that kills the attacker. Reflect and Riposte use it too (their labels were
## already shown on the block, so it only changes the color), and so do Thorn and
## a Roulette that backfires. The attacker's Mirror throws it at the defender again (but
## not their own Roulette): then it returns true if that kills the defender.
func _counter(d: Fighter, a: Fighter, amount: int, skill := "counter") -> bool:
	if skill in ["counter", "thorn"]:
		_proc_label(d, skill)
	d.glint = 1.0
	var from := d.position + Vector2(0, -16)
	var to := a.position + Vector2(0, -16)
	for i in 16:
		var p := from + Vector2(rng.randf_range(-4, 4), rng.randf_range(-10, 10))
		# sparks keep 90% of their speed per frame, so total travel ~= v / 6
		fx.append({"type": "spark", "p": p, "v": (to - p) * 6.0 + Vector2(0, rng.randf_range(-30, 30)),
			"col": SKILL_COLORS[skill], "life": 1.0, "age": 0.0})
	await wait(14)
	if skill != "roulette" and _mirrored(a, d):
		await _mirror(a, d)
		return await _take_back(d, a, amount)
	return await _take_back(a, d, amount)


## Damage that is not a blow (a Counter, or something off a Mirror) reaches `a`, from d: their
## Poise stops it, and Revive and Hurrah can answer it. Returns true if the battle is over.
func _take_back(a: Fighter, d: Fighter, amount: int) -> bool:
	if _has(a, "poise"):
		await _poise(a)
		return false
	var dealt := mini(amount, a.hp)
	a.hp -= dealt
	a.pending_dmg = amount  # full blow, even if clamped by HP
	a.pending_crit = false
	a.flash = 1.0
	flash = 0.3
	shake = 2.0
	if not a.frozen:
		a.set_pose("hurt")
	await _drain(a)
	if a.hp <= 0 and not await _revive(a) and await _fall(a, d):
		return true
	await wait(10)
	if not a.frozen:
		a.set_pose("ready")
	await wait(6)
	return false
