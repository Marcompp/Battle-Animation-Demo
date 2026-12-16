extends "res://scripts/battle/effects.gd"
## Attack animations: the shared melee/ranged/crit moves and every class's special.


func _proc_label(f: Fighter, skill: String) -> void:
	var label := skill.to_upper()
	sfx("skill")
	f.proc_t = 1.2
	f.proc_name = skill
	_text_pop(label, f.position + Vector2(-label.length() * 4 + 1, -58), SKILL_COLORS.get(skill, Color(1, 0.85, 0.3)))



## Turn toward the target if it is behind us (e.g. after a cross cut).
func _face(a: Fighter, d: Fighter) -> void:
	var want := 1 if d.position.x > a.position.x else -1
	if want == a.facing:
		return
	a.set_pose("idle")
	await wait(3)
	a.facing = want
	a.set_pose("ready")
	a.stance = "neutral"
	await wait(5)


## Melee: run up only if out of reach, then pick the strike from the stance
## the attacker is currently holding.
func anim_melee(a: Fighter, d: Fighter, outcome: String) -> void:
	if a.capoeirista:
		await _capoeira_in(a, d)
	await _close_in(a, d)
	if a.weapon_type == "whip":
		await _whip_lash(a, d, outcome)
	elif a.lizard or a.lionman:
		await _lizard_bite(a, d, outcome)
	elif a.sphinx:
		await _sphinx_claw(a, d, outcome)
	elif a.flower:
		await _flower_strike(a, d, outcome)
	elif a.trex:
		await _trex_bite(a, d, outcome)
	elif a.katar:
		await _katar_strike(a, d, outcome)
	elif a.ox:
		await _ox_gore(a, d, outcome)
	elif a.yeti or a.monk or a.golem or a.zombie or a.mummy or a.faceless:
		await _yeti_strike(a, d, outcome)
	elif a.luchador:
		await _lucha_strike(a, d, outcome)
	elif a.capoeirista:
		await _capoeira_strike(a, d, outcome)
	elif a.martial or a.muaythai:
		await _martial_strike(a, d, outcome)
	elif a.weapon_type in ["spear", "rapier"] and a.stance != "low":
		await _thrust(a, d, outcome)
	elif a.stance == "low":
		await _upstrike(a, d, outcome)
	else:
		await _downstrike(a, d, outcome)


## Striking distance from a to d: the weapon's reach plus room for d's body
## (a horse takes up more space than a person on foot).
func _reach(a: Fighter, d: Fighter) -> float:
	return a.reach + d.front_pad


func _close_in(a: Fighter, d: Fighter) -> void:
	if absf(d.position.x - a.position.x) <= _reach(a, d) + RUN_SLACK:
		return
	if a.stance == "neutral":
		a.set_pose("ready")
		await wait(6)
	var target_x := d.position.x - a.facing * _reach(a, d)
	var k := 0
	while absf(target_x - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, target_x, 4.0 if a.armored or a.diver else 8.0)
		if a.mounted:
			a.set_pose("ready", {"gallop": true})
		elif a.armored or a.diver:
			# slow, heavy march: a stride, then a thud on every footfall
			a.set_pose("ready", {"stance": 3 if k % 2 == 0 else 9, "crouch": 4 if k % 2 == 0 else 2})
			if k % 2 == 1:
				shake = maxf(shake, 1.5)
		else:
			a.set_pose("run" if k % 2 == 0 else "run2")
		k += 1
		await wait(2)
	a.stance = "neutral"
	a.set_pose("ready")
	await wait(3)


func _downstrike(a: Fighter, d: Fighter, outcome: String) -> void:
	# sword already raised after an upward strike -> very short wind-up
	var windup: int = {"neutral": 8, "dodged": 6, "high": 3}.get(a.stance, 8)
	var axe := a.weapon_type == "axe"
	if axe:
		windup += 4  # axes are slower to lift
	elif a.weapon_type == "dagger":
		windup = maxi(2, windup - 3)  # daggers are quick
	if a.dancer and a.stance != "high":
		await _pirouette(a, 4)
		windup = 3
	if a.weapon_type == "staff" and a.stance != "high":
		# signature double twirl before the overhead strike
		for i in 8:
			a.set_pose("ready", {"sword": -15 + (i + 1) * 90, "arm": 40, "echo": 1})
			await wait(1)
		windup = 4
	a.set_pose("windup")
	if outcome == "miss":
		_dodge(d, _away(a, d))
	await wait(windup)
	a.set_pose("slash")
	_arc(a, -110, 75 if axe else 70, {"axe": 25, "staff": 24, "dagger": 14, "holystaff": 25, "scythe": 28, "flail": 27}.get(a.weapon_type, 20), Color.WHITE)
	if outcome != "miss":
		impact(a, d, false)
	a.stance = "low"
	await wait(14)


## Spear: a lunging thrust takes the place of the downward strike. It leaves
## the spear low, so the next attack from there is the rising sweep.
func _thrust(a: Fighter, d: Fighter, outcome: String) -> void:
	var windup: int = {"neutral": 7, "dodged": 5, "high": 3}.get(a.stance, 7)
	a.set_pose("thrust_wind")
	if outcome == "miss":
		_dodge(d, _away(a, d))
	await wait(windup)
	a.set_pose("thrust")
	if absf(d.position.x - a.position.x) > _reach(a, d):
		a.position.x += a.facing * 6.0  # lunge only when the target is past reach
	_streak_fx(a.position + Vector2(a.facing * 26, -17), 30.0)
	if outcome != "miss":
		impact(a, d, false)
	a.stance = "low"
	await wait(14)


## Whip: overhead lash, or from a low stance a rising sidearm one; either way
## the whip unfurls over a few frames and the popper cracks at the foe.
func _whip_lash(a: Fighter, d: Fighter, outcome: String) -> void:
	var rising := a.stance == "low"
	var windup: int = {"neutral": 8, "dodged": 6, "high": 4, "low": 5}.get(a.stance, 8)
	a.set_pose("lowwind" if rising else "windup")
	if outcome == "miss":
		_dodge(d, _away(a, d))
	await wait(windup)
	var pn := "slash_up" if rising else "slash"
	for i in 3:
		a.set_pose(pn, {"lash": 0.45 + 0.18 * i})
		await wait(1)
	a.set_pose(pn, {"lash": 1.0, "crack": true, "echo": 1})
	await wait(1)
	_sparks(_whip_tip(a), a.facing, 4)
	if outcome != "miss":
		impact(a, d, false)
	await wait(2)
	a.set_pose(pn, {"lash": 0.85})
	a.stance = "high" if rising else "low"
	await wait(12)


## Whip or flail at range: the lash (or the chain) pays out right across the
## field to the foe, strikes, and is reeled back in.
func _long_reach(a: Fighter, d: Fighter, outcome: String) -> void:
	var whip := a.weapon_type == "whip"
	var rising := a.stance == "low"
	var key := "lash" if whip else "reach"
	var aim := _aim_pt(a, d)  # where they stand now, even if they then dodge
	a.glint = 0.8
	a.set_pose("lowwind" if rising else "windup")
	await wait(10)
	var pn := "slash_up" if rising else "slash"
	var n := 9
	for i in n:
		var f := float(i + 1) / n
		a.set_pose(pn, {"aim": aim, key: f * f * (3.0 - 2.0 * f), "fling": 1.0})
		if outcome == "miss" and i == n - 4:
			_dodge(d, _away(a, d))
		await wait(1)
	a.set_pose(pn, {"aim": aim, key: 1.0, "fling": 1.0, "crack": true})
	await wait(1)
	var tip := _whip_tip(a)
	_sparks(tip, a.facing, 6 if outcome == "crit" else 4)
	if whip:
		_text_pop("CRACK!", tip + Vector2(-12, -26), Color(1, 0.6, 0.8))
	if outcome != "miss":
		impact(a, d, outcome == "crit")
	await wait(4)
	for i in 7:
		a.set_pose(pn, {"aim": aim, key: 1.0 - float(i + 1) / 7.0 * 0.9, "fling": 1.0})
		await wait(1)
	a.set_pose("ready")
	a.stance = "high" if rising else "low"
	await wait(8)


## A point at chest height on d, in a's figure space.
func _aim_pt(a: Fighter, d: Fighter) -> Vector2:
	var dy := -30.0 if d.mounted else (-22.0 if d.dragon or d.bear else -18.0)
	return Vector2((d.position.x - a.position.x) * a.facing, d.position.y + dy - a.position.y) / (Fighter.S * a.size)


## Lizardfolk: rear back with the jaws open, then a darting bite that snaps
## shut on the foe (or, from low, a rising snap at the throat).
func _lizard_bite(a: Fighter, d: Fighter, outcome: String) -> void:
	var rising := a.stance == "low"
	var windup: int = {"neutral": 7, "dodged": 5, "high": 3}.get(a.stance, 7)
	a.set_pose("lowwind" if rising else "windup")
	if outcome == "miss":
		_dodge(d, _away(a, d))
	await wait(windup)
	var pn := "slash_up" if rising else "slash"
	a.set_pose(pn)
	await wait(2)
	a.set_pose(pn, {"jaw": 0.0})
	if outcome != "miss":
		_bite_fx(d)
		impact(a, d, false)
	a.stance = "high" if rising else "low"
	await wait(14)


## Martial artist: from guard, a jab and a hard cross; from a low stance
## (after the punches) a high kick.
func _martial_strike(a: Fighter, d: Fighter, outcome: String) -> void:
	if a.stance == "low":
		a.set_pose("lowwind")
		if outcome == "miss":
			_dodge(d, _away(a, d))
		await wait(5)
		a.set_pose("slash_up", {"echo": 1})
		_arc(a, 70, -70, 20, Color.WHITE)
		if outcome != "miss":
			impact(a, d, false)
		a.stance = "high"
		await wait(14)
		return
	var windup: int = {"neutral": 6, "dodged": 5, "high": 3}.get(a.stance, 6)
	a.set_pose("windup", {"arm": 120})
	if outcome == "miss":
		_dodge(d, _away(a, d))
	await wait(windup)
	a.set_pose("slash")
	if outcome != "miss":
		d.flash = 0.4
	await wait(3)
	a.set_pose("windup")
	await wait(2)
	a.set_pose("thrust", {"echo": 1})
	_streak_fx(a.position + Vector2(a.facing * 16, -20), 14.0)
	if outcome != "miss":
		impact(a, d, false)
	a.stance = "low"
	await wait(14)


## Martial artist at range: draws in breath, then a two-palm thrust that sends
## a ball of ki streaking across the field.
func _ki_blast(a: Fighter, d: Fighter, outcome: String) -> void:
	var dir := a.facing
	var big := outcome == "crit"
	a.set_pose("windup", {"crouch": 6})
	var c := a.position + Vector2(-dir * 4, -18)
	for i in 14:
		var ang := rng.randf() * TAU
		fx.append({"type": "spark", "p": c + Vector2.from_angle(ang) * 14.0, "v": -Vector2.from_angle(ang) * 60.0,
			"col": Color(0.6, 0.9, 1.0), "life": 0.5, "age": 0.0})
		await wait(1)
	a.set_pose("thrust", {"echo": 2})
	var p0 := a.position + Vector2(dir * 14, -19)
	var p1 := d.position + Vector2(-dir * 4, -20)
	var dur := absf(p1.x - p0.x) / 260.0
	fx.append({"type": "orb", "a": p0, "b": (p0 + p1) * 0.5, "c": p1, "dur": dur, "big": true,
		"col": Color(0.55, 0.85, 1.0), "life": 1.0, "age": 0.0})
	if outcome == "miss":
		await wait(int(dur * 60.0 * 0.6))
		_dodge(d, _away(a, d))
		await wait(int(dur * 60.0 * 0.4) + 4)
	else:
		await wait(int(dur * 60.0))
		fx.append({"type": "kiring", "p": p1, "r": 4.0, "life": 1.0, "age": 0.0})
		impact(a, d, big)
	await wait(14)
	a.set_pose("ready")
	a.stance = "neutral"


## A foe too big to be spun or tossed around like a person.
func _hefty(d: Fighter) -> bool:
	return d.mounted or d.bear or d.wolf or d.dragon or d.elephant or d.armored


## Green venom droplets spattering from a bite.
func _venom(p: Vector2, n: int) -> void:
	for i in n:
		fx.append({"type": "spark", "p": p + Vector2(rng.randf_range(-4, 4), rng.randf_range(-4, 4)),
			"v": Vector2(rng.randf_range(-70, 70), -rng.randf_range(20, 110)), "col": Color(0.5, 1.0, 0.3),
			"life": 1.0, "age": 0.0})


## Where the whip's popper is on screen (from the last drawn frame).
func _whip_tip(a: Fighter) -> Vector2:
	return a.position + Vector2(a.facing * a._tip.x, a._tip.y) * Fighter.S * a.size


## A point on d in a's figure space, for a whip wrapped round them.
func _wrap_pt(a: Fighter, d: Fighter) -> Vector2:
	var dy := -32.0 if d.mounted else (-22.0 if d.dragon or d.bear else -15.0)
	return Vector2((d.position.x - a.position.x) * a.facing, d.position.y + dy - a.position.y) / (Fighter.S * a.size)


## Rose petals drifting down slowly (confetti physics, crimson and pink).
func _rose_petals(p: Vector2, n: int) -> void:
	var cols := [Color("#d0183a"), Color("#a01030"), Color("#f06080"), Color("#ffd0e0")]
	for i in n:
		fx.append({"type": "confetti", "p": p + Vector2(rng.randf_range(-8, 8), rng.randf_range(-6, 6)),
			"v": Vector2(rng.randf_range(-60, 60), -rng.randf_range(40, 120)), "col": cols[i % cols.size()],
			"spin": rng.randf_range(5, 11), "life": 1.0, "age": 0.0})


## Night falls over the field: the stage darkens and a crescent moon rises.
func _nightfall() -> Dictionary:
	var moon := {"type": "moon", "p": Vector2(W * 0.5, 50), "a": 0.0, "life": 1.0, "age": 0.0}
	fx.append(moon)
	for i in 14:
		dim = lerpf(dim, 0.85, 0.25)
		moon["a"] = float(i + 1) / 14.0
		moon["p"].y = 58.0 - 8.0 * moon["a"]
		await wait(1)
	return moon


func _nightlift(moon: Dictionary) -> void:
	for i in 14:
		moon["a"] = 1.0 - float(i + 1) / 14.0
		await wait(1)
	moon["life"] = 0.0
	await _tween_dim(0.0, 12)


func _streak_fx(p: Vector2, length: float) -> void:
	fx.append({"type": "streak", "p": p, "len": length, "life": 1.0, "age": 0.0})


func _upstrike(a: Fighter, d: Fighter, outcome: String) -> void:
	a.set_pose("lowwind")
	if outcome == "miss":
		_dodge(d, _away(a, d))
	await wait(7 if a.weapon_type == "axe" else 4)
	a.set_pose("slash_up")
	_arc(a, 80, -90, {"axe": 24, "spear": 27, "staff": 24, "dagger": 14, "holystaff": 25, "scythe": 28, "flail": 27}.get(a.weapon_type, 19), Color(0.9, 0.95, 1.0))
	if outcome != "miss":
		impact(a, d, false)
	a.stance = "high"
	await wait(14)


func _crit_charge(a: Fighter) -> void:
	sfx("charge")
	a.set_pose("crit_ready")
	await wait(8)
	a.glint = 1.0
	for i in 2:
		flash = 0.8
		await wait(7)
	_pillars(a)
	await _tween_dim(0.6, 10)
	await wait(14)


func anim_crit_rush(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready")
	await wait(4)
	a.trail = true
	a.set_pose("crit_dash")
	var target_x := d.position.x - dir * (_reach(a, d) - 2.0)
	while absf(target_x - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, target_x, 9.0)
		await wait(1)
	# flurry of alternating slashes
	for k in 3:
		a.set_pose("windup" if k % 2 == 0 else "lowwind")
		await wait(2)
		if k % 2 == 0:
			a.set_pose("slash")
			_arc(a, -110, 70, 20, Color.WHITE)
		else:
			a.set_pose("slash_up")
			_arc(a, 80, -90, 19, Color.WHITE)
		_light_hit(a, d)
		await wait(5)
	# leap, spin, plunge
	a.set_pose("jump", {"echo": 2})
	for i in 8:
		a.position.y -= 5.0
		await wait(1)
	for i in 10:
		a.set_pose("jump", {"echo": 2, "rot": (i + 1) * 36})
		await wait(1)
	a.set_pose("plunge", {"echo": 3})
	await wait(4)
	while a.position.y < GROUND:
		a.position.y = move_toward(a.position.y, GROUND, 10.0)
		await wait(1)
	a.set_pose("slash", {"echo": 1})
	_arc(a, -120, 85, 24, Color(1, 1, 0.9))
	impact(a, d, true)
	await wait(20)
	a.trail = false
	a.set_pose("slash")
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Close-range critical (cross cut): dash THROUGH the target and the cut lands
## late. The attacker stays on the far side; whoever attacks next turns around.
func anim_crit_through(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready")
	await wait(6)
	await _dash_streak(a, clampf(d.position.x + dir * 44.0, 20.0, W - 20.0))
	a.set_pose("flick")
	await wait(26)
	fx.append({"type": "cut", "p": d.position + Vector2(0, -18), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	a.stance = "low"
	await wait(20)
	await _tween_dim(0.0, 12)


func _dash_streak(a: Fighter, end_x: float) -> void:
	a.set_pose("through")
	a.trail = true
	var start_x := a.position.x
	var n := 5
	for i in n:
		var x := lerpf(start_x, end_x, float(i + 1) / n)
		fx.append({"type": "streak", "p": Vector2((a.position.x + x) * 0.5, GROUND - 17), "len": absf(x - a.position.x) * 0.8, "life": 1.0, "age": 0.0})
		a.position.x = x
		await wait(1)
	a.trail = false
	await wait(4)


## Ranged: no run-up. Swing direction also follows the current stance.
func anim_ranged(a: Fighter, d: Fighter, outcome: String) -> void:
	if a.mgolem:
		await _rocket_punch(a, d, outcome)
		return
	if a.centurion or a.sharktooth or a.tlingit:
		await _javelin(a, d, outcome)  # a pilum, or a fishing spear, or a hunting one
		return
	if a.caveman or a.oni or a.golem or a.sasquatch:
		await _rock_throw(a, d, outcome)
		return
	if a.weapon_type == "axe" or a.nihang:
		await _hand_axe(a, d, outcome)  # (a quoit, for the Nihang)
		return
	if a.diver:
		await _harpoon_cast(a, d, outcome)
		return
	if a.weapon_type == "spear":
		await _javelin(a, d, outcome)
		return
	if a.weapon_type == "bow":
		await _shoot(a, d, outcome)
		return
	if a.weapon_type == "dagger":
		await _throw_knives(a, d, outcome)
		return
	if a.janissary or a.musketeer or a.bayonet or a.agojie:
		await _musket_shot(a, d, outcome)
		return
	if a.weapon_type in ["whip", "flail"]:
		await _long_reach(a, d, outcome)
		return
	if a.yeti:
		await _snowball_throw(a, d, outcome)
		return
	if a.martial:
		await _ki_blast(a, d, outcome)
		return
	a.glint = 0.8
	if a.stance == "low":
		a.set_pose("lowwind")
		await wait(10)
		a.set_pose("slash_up")
		_arc(a, 80, -90, 19, Color(1, 0.95, 0.6))
		a.stance = "high"
	else:
		a.set_pose("windup")
		await wait(14)
		a.set_pose("slash")
		_arc(a, -110, 70, 20, Color(1, 0.95, 0.6))
		a.stance = "low"
	var w := {"type": "wave", "p": a.position + Vector2(a.facing * 16, -18), "v": Vector2(a.facing * 180.0, 0), "facing": a.facing, "life": 1.0, "age": 0.0}
	fx.append(w)
	var target := d.position.x
	var dodged := false
	while (target - w["p"].x) * a.facing > 8.0:
		if outcome == "miss" and not dodged and absf(target - w["p"].x) < 44.0:
			_dodge(d, _away(a, d))
			dodged = true
		await wait(1)
	if outcome != "miss":
		w["life"] = 0.0
		impact(a, d, outcome == "crit")
	await wait(10)


## Throwing knives: a quick flick sends a fan of knives (five on a crit).
func _throw_knives(a: Fighter, d: Fighter, outcome: String) -> void:
	a.set_pose("windup")
	a.glint = 0.6
	await wait(8)
	a.set_pose("slash")
	a.stance = "low"
	var n := 5 if outcome == "crit" else 3
	var knives: Array = []
	for i in n:
		var w := {"type": "card" if a.phantom else "knife", "p": a.position + Vector2(a.facing * 12, -22 + (i - (n - 1) * 0.5) * 3.0),
			"v": Vector2(a.facing * 360.0, (i - (n - 1) * 0.5) * 6.0), "pal": a.pal, "life": 1.0, "age": 0.0}
		fx.append(w)
		knives.append(w)
		await wait(2)
	var lead: Dictionary = knives[0]
	var target := d.position.x
	var dodged := false
	while (target - lead["p"].x) * a.facing > 8.0:
		if outcome == "miss" and not dodged and absf(target - lead["p"].x) < 68.0:
			_dodge(d, _away(a, d))
			dodged = true
		await wait(1)
	if outcome != "miss":
		for w in knives:
			w["life"] = 0.0
		impact(a, d, outcome == "crit")
	await wait(10)
	a.set_pose("ready")
	a.stance = "neutral"


## Fencer far-range critical: the fleche, a sprinting lunge that crosses the
## field in a blink and lands point-first.
func anim_fleche(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("thrust_wind", {"crouch": 6})
	a.glint = 0.8
	await wait(12)
	a.trail = true
	var tx := d.position.x - dir * (_reach(a, d) - 2.0)
	while absf(tx - a.position.x) > 0.5:
		var x0 := a.position.x
		a.position.x = move_toward(a.position.x, tx, 14.0)
		a.set_pose("thrust", {"lean": 34, "echo": 1})
		_streak_fx(Vector2((x0 + a.position.x) * 0.5, GROUND - 18), 20.0)
		await wait(1)
	a.set_pose("thrust", {"lean": 30, "echo": 2})
	_streak_fx(a.position + Vector2(dir * 30, -17), 56.0)
	impact(a, d, true)
	a.glint = 1.6
	await wait(24)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Fencer close-range critical: a salute, a circular flourish of the blade,
## then a single precise thrust.
func anim_rapier_flourish(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	# salute: blade upright before the face
	a.set_pose("ready", {"lean": -2, "arm": -50, "sword": -90, "stance": 6})
	a.glint = 1.0
	await wait(14)
	a.trail = true
	for i in 12:
		a.set_pose("ready", {"arm": 20, "sword": -90 + (i + 1) * 30, "echo": 2})
		await wait(1)
	_arc(a, -170, 170, 20, Color(1.0, 0.85, 0.9))
	a.set_pose("thrust_wind")
	await wait(8)
	a.set_pose("thrust", {"echo": 2})
	_streak_fx(a.position + Vector2(dir * 30, -17), 44.0)
	impact(a, d, true)
	a.glint = 1.6
	await wait(24)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Samurai: slide the katana home. From wherever the blade is, it comes to
## the scabbard mouth, then sinks in a step at a time (`step` frames each).
func _sheathe(a: Fighter, step: int) -> void:
	for o in [1.0, 0.75, 0.5, 0.25]:
		a.set_pose("sheathe", {"out": o})
		await wait(step)
	a.set_pose("sheathe", {"out": 0.0})


## Samurai far-range critical: QUICKDRAW. Sheathe, sink into the iai stance
## and hold perfectly still while petals drift by. A glint at the scabbard
## mouth, one white frame, and the samurai is already past the foe with the
## blade out. Nothing happens. They flick the blood off and slowly sheathe,
## and only when the guard clicks home does the cut open.
func anim_quickdraw(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _sheathe(a, 2)
	await wait(4)
	a.set_pose("iai")
	await _tween_dim(0.75, 14)
	for i in 3:
		_petals(Vector2(a.position.x + dir * rng.randf_range(12, 60), GROUND - rng.randf_range(28, 48)), 1)
		await wait(10)
	a.glint = 1.0
	await wait(18)
	# the draw: no in-between frames at all
	var x0 := a.position.x
	var x1 := clampf(d.position.x + dir * 46.0, 20.0, W - 20.0)
	flash = 1.0
	a.position.x = x1
	a.set_pose("iai_cut")
	fx.append({"type": "streak", "p": Vector2((x0 + x1) * 0.5, GROUND - 19), "len": absf(x1 - x0), "life": 1.0, "age": 0.0})
	await wait(42)
	a.set_pose("flick")  # chiburi: shake the blade clean
	await wait(10)
	await _sheathe(a, 6)
	await wait(4)
	a.glint = 0.6
	fx.append({"type": "slice", "p": d.position + Vector2(0, -19), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	await wait(24)
	a.set_pose("idle")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Samurai close-range critical: SWALLOW RETURN. From the sheathed stance a
## rising draw-cut, and on the very next frames the blade turns back down
## along the same line. Then a slow, calm sheathe.
func anim_swallow_return(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _sheathe(a, 2)
	a.set_pose("iai")
	await _tween_dim(0.6, 10)
	a.glint = 1.0
	await wait(20)
	a.position.x += dir * 4.0
	a.set_pose("slash_up", {"echo": 2, "lean": 10})
	_arc(a, 100, -100, 24, Color(0.85, 0.95, 1.0))
	_light_hit(a, d)
	await wait(3)
	a.set_pose("slash", {"echo": 2})
	_arc(a, -110, 80, 25, Color.WHITE)
	fx.append({"type": "cut", "p": d.position + Vector2(0, -18), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	await wait(28)
	await _sheathe(a, 5)
	a.glint = 0.5
	await wait(10)
	a.set_pose("idle")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Dancer pirouette: the facing flips every two frames (a turn seen from the
## side), skirt flared and arm raised. Even counts end facing the same way.
func _pirouette(a: Fighter, flips: int) -> void:
	for i in flips:
		a.facing = -a.facing
		a.set_pose("ready", {"arm": -35, "sword": -100, "flare": 4.0, "hair": 5})
		if i % 2 == 0:
			_petals(a.position + Vector2(0, -14), 2)
		await wait(2)


func _petals(p: Vector2, n: int) -> void:
	for i in n:
		var c: Color = [Color("#f080a0"), Color("#ffd0e0"), Color("#40b0a0"), Color("#ffffff")][rng.randi_range(0, 3)]
		fx.append({"type": "spark", "p": p + Vector2(rng.randf_range(-6, 6), rng.randf_range(-8, 8)),
			"v": Vector2(rng.randf_range(-50, 50), -rng.randf_range(10, 60)), "col": c, "life": 1.0, "age": 0.0})


## Dancer far-range critical: she spins across the field in a stream of
## petals, then leaps into a turning slash.
func anim_sword_dance(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.trail = true
	var tx := d.position.x - dir * (_reach(a, d) + 14.0)
	var k := 0
	while absf(tx - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, tx, 5.0)
		a.facing = dir if int(k / 2.0) % 2 == 0 else -dir
		a.set_pose("ready", {"arm": -35, "sword": -100, "flare": 5.0, "hair": 6})
		if k % 2 == 0:
			_petals(a.position + Vector2(0, -14), 2)
		k += 1
		await wait(1)
	a.facing = dir
	var x0 := a.position.x
	var tx2 := d.position.x - dir * (_reach(a, d) - 6.0)
	var n := 16
	for i in n:
		var f := float(i + 1) / n
		a.position.x = lerpf(x0, tx2, f)
		a.position.y = GROUND - sin(f * PI) * 28.0
		if f < 0.65:
			a.set_pose("jump", {"rot": 360.0 * f / 0.65, "flare": 5.0, "echo": 1})
		else:
			a.set_pose("windup", {"flare": 4.0, "echo": 1})
		await wait(1)
	a.position.y = GROUND
	a.set_pose("slash", {"echo": 2, "flare": 3.0})
	_arc(a, -120, 75, 22, Color(1.0, 0.8, 0.9))
	impact(a, d, true)
	_petals(d.position + Vector2(0, -18), 16)
	await wait(22)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Dancer close-range critical: three beats, each a full turn into a cut;
## the last one lands heavy.
func anim_blade_waltz(a: Fighter, d: Fighter) -> void:
	await _crit_charge(a)
	a.trail = true
	for beat in 3:
		await _pirouette(a, 4)
		if beat % 2 == 0:
			a.set_pose("slash", {"echo": 2, "flare": 3.0})
			_arc(a, -120, 70, 20, Color(1.0, 0.8, 0.9))
		else:
			a.set_pose("slash_up", {"echo": 2, "flare": 3.0})
			_arc(a, 80, -90, 20, Color(0.8, 1.0, 0.95))
		_petals(d.position + Vector2(0, -18), 6)
		if beat < 2:
			_light_hit(a, d)
			await wait(6)
		else:
			impact(a, d, true)
	_petals(d.position + Vector2(0, -18), 14)
	await wait(22)
	a.trail = false
	a.stance = "high"
	await _tween_dim(0.0, 12)


func _holy_sparks(p: Vector2, n: int) -> void:
	for i in n:
		fx.append({"type": "spark", "p": p + Vector2(rng.randf_range(-5, 5), rng.randf_range(-5, 5)),
			"v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(30, 80),
			"col": Color(1, 0.95, 0.6) if i % 2 == 0 else Color(1, 1, 1), "life": 1.0, "age": 0.0})


## Priest far-range critical: the staff head kindles, he charges, and an
## overhead smite cracks the ground in a fan of rays.
func anim_blessed_rush(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crouch_low", {"arm": -60, "sword": -90})  # a brief prayer, staff upright
	a.glint = 1.5
	_holy_sparks(a.position + Vector2(dir * 6, -40), 10)
	await wait(14)
	a.trail = true
	var tx := d.position.x - dir * _reach(a, d)
	var k := 0
	while absf(tx - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, tx, 9.0)
		a.set_pose("run" if k % 2 == 0 else "run2", {"arm": -40, "sword": -110})
		a.glint = 1.0
		k += 1
		await wait(2)
	a.set_pose("windup", {"echo": 1})
	await wait(8)
	a.set_pose("slash", {"echo": 2, "crouch": 7})
	_arc(a, -120, 80, 27, Color(1, 0.95, 0.7))
	impact(a, d, true)
	shake = 8.0
	for i in 5:
		fx.append({"type": "pillar", "x": d.position.x + (i - 2) * 9.0, "life": 1.0, "age": 0.0})
	_dust(d.position + Vector2(-dir * 6, 0))
	await wait(24)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Priest close-range critical: butt jab, rising swing, then an overhead
## smite that leaves a blazing cross on the foe.
func anim_penance(a: Fighter, d: Fighter) -> void:
	await _crit_charge(a)
	a.trail = true
	a.set_pose("thrust_wind")
	await wait(5)
	a.set_pose("thrust", {"echo": 1})
	_light_hit(a, d)
	await wait(7)
	a.set_pose("lowwind")
	await wait(4)
	a.set_pose("slash_up", {"echo": 2})
	_arc(a, 80, -90, 25, Color(1, 0.95, 0.7))
	_light_hit(a, d)
	await wait(8)
	a.set_pose("windup", {"echo": 1})
	a.glint = 1.5
	await wait(10)
	a.set_pose("slash", {"echo": 2})
	_arc(a, -120, 80, 27, Color(1, 0.95, 0.7))
	fx.append({"type": "holycross", "p": d.position + Vector2(0, -20), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	await wait(24)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Puff of smoke for the rogue's vanish.
func _smoke(p: Vector2) -> void:
	for i in 40:
		var g := rng.randf_range(0.65, 0.9)
		fx.append({"type": "spark", "p": p + Vector2(rng.randf_range(-7, 7), -rng.randf_range(0, 24)),
			"v": Vector2(rng.randf_range(-60, 60), -rng.randf_range(10, 60)), "col": Color(g, g * 0.95, g * 1.1),
			"life": 1.0, "age": 0.0})


## Rogue far-range critical: vanish in a puff of smoke, reappear behind the
## foe and stab them in the back. The rogue stays there, facing the foe's
## back; the foe turns around when their turn comes.
func anim_vanish_step(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crouch_low")
	await wait(6)
	_smoke(a.position)
	a.alpha = 0.0
	shake = 1.0
	await wait(22)
	a.position.x = clampf(d.position.x + dir * (a.reach + 2.0), 20.0, W - 20.0)
	a.facing = -dir
	_smoke(a.position)
	a.set_pose("windup")
	for i in 4:
		a.alpha = (i + 1) / 4.0
		await wait(1)
	await wait(4)
	a.set_pose("slash", {"echo": 2})
	_arc(a, -110, 70, 16, Color.WHITE)
	fx.append({"type": "cut", "p": d.position + Vector2(0, -18), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	await wait(22)
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Rogue close-range critical: a blur of alternating stabs, then a final cut.
func anim_dagger_flurry(a: Fighter, d: Fighter) -> void:
	await _crit_charge(a)
	a.trail = true
	# darting step into knife range
	var tx := d.position.x - a.facing * _reach(a, d)
	while absf(tx - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, tx, 6.0)
		a.set_pose("run")
		await wait(1)
	for k in 6:
		if k % 2 == 0:
			a.set_pose("thrust", {"echo": 1})
		else:
			a.set_pose("slash_up", {"echo": 1})
		_light_hit(a, d)
		await wait(3)
		a.set_pose("ready")
		await wait(2)
	a.set_pose("windup")
	await wait(6)
	a.set_pose("slash", {"echo": 2})
	_arc(a, -110, 70, 16, Color.WHITE)
	fx.append({"type": "cut", "p": d.position + Vector2(0, -18), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	await wait(22)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Hand axe: throw a spinning axe that flies to the target and comes back.
func _hand_axe(a: Fighter, d: Fighter, outcome: String) -> void:
	a.set_pose("windup")
	a.glint = 0.6
	await wait(12)
	a.set_pose("slash", {"noweapon": not a.nihang})
	a.stance = "low"
	var w := {"type": "quoit" if a.nihang else "handaxe", "p": a.position + Vector2(a.facing * 12, -22), "v": Vector2(a.facing * 320.0, 0),
		"spin": float(a.facing), "star": a.chasqui, "pal": a.pal, "life": 1.0, "age": 0.0}
	fx.append(w)
	var target := d.position.x
	var dodged := false
	while (target - w["p"].x) * a.facing > 8.0:
		if outcome == "miss" and not dodged and absf(target - w["p"].x) < 80.0:
			_dodge(d, _away(a, d))
			dodged = true
		await wait(1)
	if outcome != "miss":
		impact(a, d, outcome == "crit")
	w["v"] = -w["v"]
	while (w["p"].x - a.position.x) * a.facing > 10.0:
		await wait(1)
	w["life"] = 0.0
	a.set_pose("ready")
	a.stance = "neutral"
	await wait(10)


## Bow: draw, release, arrow flies. A crit is a long charged draw that looses
## a glowing arrow with a streaking trail.
func _shoot(a: Fighter, d: Fighter, outcome: String) -> void:
	if a.witchhunter and outcome == "crit":
		if current == "counter" or (current != "crit" and rng.randi_range(0, 1) == 1):
			await anim_holy_water(a, d)
		else:
			await anim_silver_bolt(a, d)
		return
	if a.birdmount and outcome == "crit":
		if current == "counter" or (current != "crit" and rng.randi_range(0, 1) == 1):
			await anim_feather_veil(a, d)
		else:
			await anim_skyfall_volley(a, d)
		return
	if a.miko and outcome == "crit":
		if current == "counter" or (current != "crit" and rng.randi_range(0, 1) == 1):
			await anim_purification(a, d)
		else:
			await anim_sacred_arrow(a, d)
		return
	if a.wolfmount and outcome == "crit":
		if current == "counter" or (current != "crit" and rng.randi_range(0, 1) == 1):
			await anim_fang_and_arrow(a, d)
		else:
			await anim_howling_hunt(a, d)
		return
	if a.harpy and outcome == "crit":
		if current == "counter" or (current != "crit" and rng.randi_range(0, 1) == 1):
			await anim_talon_snatch(a, d)
		else:
			await anim_featherstorm(a, d)
		return
	if a.blowdart:
		if outcome == "crit":
			if current == "counter" or (current != "crit" and rng.randi_range(0, 1) == 1):
				await anim_thorn_volley(a, d)
			else:
				await anim_silent_death(a, d)
		else:
			await _dart_shot(a, d, outcome)
		return
	if a.skelpirate:
		if outcome == "crit":
			if current == "counter" or (current != "crit" and rng.randi_range(0, 1) == 1):
				await anim_left_a_bit(a, d)
			else:
				await anim_ghost_broadside(a, d)
		else:
			await _flint_shot(a, d, outcome)
		return
	if a.taseti and outcome == "crit":
		if current == "counter" or (current != "crit" and rng.randi_range(0, 1) == 1):
			await anim_pupil_smiter(a, d)
		else:
			await anim_land_of_the_bow(a, d)
		return
	if a.skelarcher and outcome == "crit":
		if current == "counter" or (current != "crit" and rng.randi_range(0, 1) == 1):
			await anim_hands_from_below(a, d)
		else:
			await anim_marrow_arrow(a, d)
		return
	if a.buccaneer:
		if outcome == "crit":
			if current == "counter" or (current != "crit" and rng.randi_range(0, 1) == 1):
				await anim_say_goodnight(a, d)
			else:
				await anim_brace_of_pistols(a, d)
		else:
			await _flint_shot(a, d, outcome)
		return
	if a.khan and outcome == "crit":
		if current == "counter" or (current != "crit" and rng.randi_range(0, 1) == 1):
			await anim_whistling_arrow(a, d)
		else:
			await anim_feigned_retreat(a, d)
		return
	if a.outlaw and outcome == "crit":
		if current == "counter" or (current != "crit" and rng.randi_range(0, 1) == 1):
			await anim_stand_and_deliver(a, d)
		else:
			await anim_trick_shot(a, d)
		return
	if a.gobslinger and outcome == "crit":
		if current == "counter" or (current != "crit" and rng.randi_range(0, 1) == 1):
			await anim_pocket_sand(a, d)
		else:
			await anim_boulder(a, d)
		return
	if a.vandal and outcome == "crit":
		if current == "counter" or (current != "crit" and rng.randi_range(0, 1) == 1):
			await anim_whole_sack(a, d)
		else:
			await anim_marble_bust(a, d)
		return
	if a.slinger:
		if outcome == "crit":
			if current == "counter" or (current != "crit" and rng.randi_range(0, 1) == 1):
				await anim_stone_rain(a, d)
			else:
				await anim_whirlwind_sling(a, d)
		else:
			await _sling_shot(a, d, outcome)
		return
	if a.clown:
		if outcome == "crit":
			if current == "counter" or (current != "crit" and rng.randi_range(0, 1) == 1):
				await anim_pie_in_the_face(a, d)
			else:
				await anim_bang_flag(a, d)
		else:
			await _clown_shot(a, d, outcome)
		return
	if a.cowboy:
		if outcome == "crit":
			if current == "counter" or (current != "crit" and rng.randi_range(0, 1) == 1):
				await anim_ricochet(a, d)
			else:
				await anim_rope_and_ride(a, d)
		else:
			await _cow_shot(a, d, outcome)
		return
	if a.gunslinger:
		if outcome == "crit":
			if current == "counter" or (current != "crit" and rng.randi_range(0, 1) == 1):
				await anim_high_noon(a, d)
			else:
				await anim_fan_the_hammer(a, d)
		else:
			await _gun_shot(a, d, outcome)
		return
	if a.artificer:
		if outcome == "crit":
			if current == "counter" or (current != "crit" and rng.randi_range(0, 1) == 1):
				await anim_lightning_tether(a, d)
			else:
				await anim_clockwork_barrage(a, d)
		else:
			# the repeater reloads itself: a hiss of steam and a clack
			await _crossbow_shot(a, d, outcome, true)
			_steam(a)
			a.set_pose("ready", {"spanned": true, "loaded": true})
			await wait(8)
		return
	if a.crossbow:
		if outcome == "crit":
			if current == "counter" or (current != "crit" and rng.randi_range(0, 1) == 1):
				await anim_fire_quarrel(a, d)
			else:
				await anim_pavise_shot(a, d)
		else:
			await _crossbow_shot(a, d, outcome)
		return
	var crit := outcome == "crit"
	var siege := crit and a.armored
	if crit and a.mounted:
		await _riding_volley(a, d, outcome)
		return
	if siege:
		# armored archer: plants the feet with two heavy stomps first
		for i in 2:
			a.set_pose("ready")
			await wait(8)
			a.set_pose("aim", {"draw": 0.0})
			shake = maxf(shake, 2.5)
			_dust(a.position)
			await wait(10)
	a.set_pose("aim", {"draw": 0.35})
	await wait(6)
	a.set_pose("aim")
	if crit:
		a.glint = 1.0
	await wait(40 if siege else (22 if crit else 10))
	a.set_pose("aim", {"draw": 0.0, "nock": false})
	var w := {"type": "arrow", "p": a.position + Vector2(a.facing * 18, -54.0 if a.birdmount else (-40.0 if a.wolfmount else -19.0)), "v": Vector2(a.facing * (600.0 if siege else (520.0 if crit else 420.0)), 0),
		"facing": float(a.facing), "power": crit, "siege": siege, "pal": a.pal, "life": 1.0, "age": 0.0}
	fx.append(w)
	if siege:
		# the release kicks like a ballista: recoil, a shockwave and a jolt
		shake = maxf(shake, 3.0)
		flash = maxf(flash, 0.4)
		fx.append({"type": "wave", "p": a.position + Vector2(a.facing * 16, -19), "v": Vector2(a.facing * 120.0, 0), "facing": a.facing, "life": 1.0, "age": 0.0})
		create_tween().tween_property(a, "position:x", a.position.x - a.facing * 6.0, 0.15)
	var target := d.position.x
	var dodged := false
	while (target - w["p"].x) * a.facing > 6.0:
		if outcome == "miss" and not dodged and absf(target - w["p"].x) < 90.0:
			_dodge(d, _away(a, d))
			dodged = true
		if crit:
			_streak_fx(w["p"] - Vector2(a.facing * 10, 0), 22.0)
		await wait(1)
	if outcome != "miss":
		w["life"] = 0.0
		impact(a, d, crit)
		if siege and not d.shielded:
			_knock(d, a.facing, 14.0)
	await wait(12)
	a.set_pose("ready")
	await wait(6)


const SPELL_COLORS := {"fire": Color(1, 0.55, 0.2), "thunder": Color(1, 1, 0.5), "wind": Color(0.5, 1, 0.6),
	"hex": Color(0.8, 0.4, 1.0), "starlight": Color(1.0, 0.6, 0.85), "song": Color(0.6, 0.9, 1.0), "ooze": Color(0.4, 0.9, 0.95), "soul": Color(0.4, 1.0, 0.55),
	"abyss": Color(0.3, 0.9, 0.7), "occult": Color(0.7, 0.35, 1.0), "gaze": Color(1.0, 0.75, 0.2), "purge": Color(1.0, 0.92, 0.55),
	"stonegaze": Color(0.75, 1.0, 0.45), "venom": Color(0.45, 0.95, 0.3), "blackflame": Color(0.6, 0.25, 0.9), "fallenstar": Color(0.85, 0.3, 0.4),
	"fling": Color(0.45, 0.9, 1.0), "arcbolt": Color(0.5, 1.0, 0.85), "popshot": Color(0.5, 1.0, 0.85), "starmote": Color(1.0, 0.88, 0.45),
	"aria": Color(1.0, 0.86, 0.45), "hymn": Color(0.65, 0.88, 1.0),
	"wedges": Color(1.0, 0.82, 0.45), "tablet": Color(0.9, 0.62, 0.4)}
## What a caster's weapon reads as while a spell is up: "FIRE TOME", "HEX WAND",
## the gazer's bare "GAZE"; the gorgon's spells have names of their own.
const SPELL_NAMES := {"stonegaze": "STONE GAZE", "venom": "VENOM SPIT", "blackflame": "BLACK FLAME", "fallenstar": "FALLEN STAR", "fling": "TELEKINESIS", "arcbolt": "AETHER CANNON", "popshot": "POP CANNON", "starmote": "STAR MOTES", "aria": "SOARING ARIA", "hymn": "VALKYRIE HYMN", "wedges": "WEDGE SCRIPT", "tablet": "CLAY TABLET"}


func _spell_label(f: Fighter, spell: String) -> String:
	if SPELL_NAMES.has(spell):
		return SPELL_NAMES[spell]
	return spell.to_upper() + (" WAND" if f.wand else ("" if f.gazer else " TOME"))


## The sound each spell lands with (thunder's comes from its bolts).
const SPELL_SOUNDS := {"fire": "fire", "wind": "wind", "hex": "dark", "starlight": "shine", "song": "song",
	"ooze": "water", "soul": "fenrir", "abyss": "fenrir", "occult": "dark", "gaze": "eclipse", "purge": "purge",
	"stonegaze": "eclipse", "venom": "water", "blackflame": "dark", "fallenstar": "eclipse", "fling": "wind", "starmote": "shine", "aria": "song", "hymn": "song", "wedges": "shine", "tablet": "cast"}


## Armored mage critical: two heavy stomps to anchor the plate, then the tome
## opens over a sigil and pillars of light burst from the ground in a line,
## marching out to the foe and erupting around them.
func _rampart_pillars(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	a.weapon = "RAMPART TOME"
	for i in 2:
		a.set_pose("idle")
		await wait(8)
		a.set_pose("ready", {"crouch": 5})
		shake = maxf(shake, 2.5)
		_dust(a.position)
		await wait(10)
	a.set_pose("cast")
	fx.append({"type": "circle", "p": a.position, "col": Color(0.85, 0.75, 1.0), "life": 1.0, "age": 0.0})
	a.glint = 1.0
	await wait(24)
	a.set_pose("cast_up")
	flash = 0.3
	var x0 := a.position.x + dir * 22.0
	var n := 5
	for i in n:
		var x := lerpf(x0, d.position.x - dir * 10.0, float(i) / (n - 1))
		fx.append({"type": "pillar", "x": x, "life": 1.0, "age": 0.0})
		_dust(Vector2(x, GROUND))
		shake = maxf(shake, 2.5)
		await wait(4)
	# the last burst rings the foe
	for i in 3:
		fx.append({"type": "pillar", "x": d.position.x + (i - 1) * 10.0, "life": 1.0, "age": 0.0})
	fx.append({"type": "circle", "p": d.position, "col": Color(0.85, 0.75, 1.0), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	shake = 8.0
	await wait(20)
	a.set_pose("ready")
	await wait(4)


## Mage: casts from wherever they stand (no run-up), cycling through their
## spells. The spell lands on the target's spot, so a dodge steps out of it.
func _cast(a: Fighter, d: Fighter, outcome: String) -> void:
	var crit := outcome == "crit"
	var spell: String = a.spells[a.spell_i % a.spells.size()]
	a.spell_i += 1
	if not (a.banshee or a.slimegirl or a.necromancer or a.siren):
		a.weapon = _spell_label(a, spell)
	a.set_pose("cast")
	fx.append({"type": "circle", "p": a.position, "col": SPELL_COLORS[spell], "life": 1.0, "age": 0.0})
	sfx("cast")
	a.glint = 0.8
	await wait(26 if crit else 18)
	if not (a.magitek or a.gnomeng):  # the engineers keep the cannon levelled; it fires from the "cast" pose
		a.set_pose("cast_up")
	# thunder sounds from its bolts (FX_SOUNDS)
	if SPELL_SOUNDS.has(spell):
		sfx(SPELL_SOUNDS[spell], 0.9 if crit else 1.0, 2.0 if crit else 0.0)
	var tp := d.position
	if outcome == "miss":
		_dodge(d, _away(a, d))
	match spell:
		"fire":
			await _spell_fire(tp, crit)
		"thunder":
			await _spell_thunder(tp, crit)
		"wind":
			await _spell_wind(tp, a.facing, crit)
		"hex":
			await _spell_hex(a.position + Vector2(a.facing * 12, -30), tp, crit)
		"starlight":
			await _spell_starlight(a.position + Vector2(a.facing * 14, -32), tp, crit)
		"song":
			await _spell_song(a, tp, crit)
		"ooze":
			await _spell_ooze(a, tp, crit)
		"soul":
			await _spell_soul(a, tp, crit)
		"abyss":
			await _spell_abyss(tp, crit)
		"occult":
			await _spell_occult(tp, crit)
		"gaze":
			await _spell_gaze(a, tp, crit)
		"purge":
			await _spell_purge(tp, crit)
		"stonegaze":
			await _spell_stonegaze(a, tp, crit)
		"venom":
			await _spell_venom(a, tp, crit)
		"blackflame":
			await _spell_blackflame(tp, crit)
		"fallenstar":
			await _spell_fallenstar(a, tp, crit)
		"fling":
			await _spell_fling(a, d, tp, crit, outcome == "miss")
		"arcbolt":
			await _spell_arcbolt(a, tp, crit)
		"popshot":
			await _spell_popshot(a, tp, crit)
		"starmote":
			await _spell_starmote(a, tp, crit)
		"aria":
			await _spell_aria(a, tp, crit)
		"hymn":
			await _spell_hymn(a, tp, crit)
		"wedges":
			await _spell_wedges(a, tp, crit)
		"tablet":
			await _spell_tablet(tp, crit)
	if outcome != "miss":
		impact(a, d, crit)
	await wait(16)
	a.set_pose("ready")
	await wait(4)


func _spell_fire(p: Vector2, big: bool) -> void:
	for i in (14 if big else 9):
		for k in (6 if big else 4):
			fx.append({"type": "ember", "p": p + Vector2(rng.randf_range(-9, 9), rng.randf_range(-4, 2)),
				"v": Vector2(rng.randf_range(-15, 15), -rng.randf_range(40, 110)),
				"r": rng.randf_range(2.0, 4.5) * (1.4 if big else 1.0), "life": 1.0, "age": 0.0})
		await wait(1)


func _spell_thunder(p: Vector2, big: bool) -> void:
	for k in (3 if big else 2):
		var pts := PackedVector2Array()
		var x := p.x + rng.randf_range(-6, 6)
		var y := -10.0
		while y < p.y - 14.0:
			pts.append(Vector2(x, y))
			y += rng.randf_range(10, 18)
			x += rng.randf_range(-7, 7)
		pts.append(Vector2(p.x, p.y - 12.0))
		fx.append({"type": "bolt", "pts": pts, "life": 1.0, "age": 0.0})
		flash = 0.6
		shake = 2.0
		await wait(5)


## Hex: orbs of dark light leave the wand, arc high and converge on the
## target, then burst.
func _spell_hex(from: Vector2, p: Vector2, big: bool) -> void:
	var n := 5 if big else 3
	var to := p + Vector2(0, -18)
	for i in n:
		var mid := (from + to) * 0.5 + Vector2(rng.randf_range(-10, 10), -rng.randf_range(30, 55))
		fx.append({"type": "orb", "a": from, "b": mid, "c": to, "dur": 0.38, "big": big, "life": 1.0, "age": 0.0})
		await wait(4)
	await wait(18)
	for i in (26 if big else 16):
		fx.append({"type": "spark", "p": to, "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(40, 110),
			"col": Color(0.85, 0.5, 1.0), "life": 1.0, "age": 0.0})
	flash = 0.4 if big else 0.2


func _spell_wind(p: Vector2, fc: int, big: bool) -> void:
	for k in (5 if big else 3):
		var c := p + Vector2(rng.randf_range(-6, 6), -18 + rng.randf_range(-8, 8))
		var a0 := rng.randf_range(-180, 180)
		fx.append({"type": "arc", "c": c, "facing": fc, "from": a0, "to": a0 + 200.0,
			"r": rng.randf_range(12, 18), "col": Color(0.6, 1, 0.65), "life": 1.0, "age": 0.0})
		for i in 4:
			fx.append({"type": "spark", "p": c, "v": Vector2.from_angle(rng.randf() * TAU) * 70.0,
				"col": Color(0.7, 1, 0.7), "life": 0.8, "age": 0.0})
		await wait(3)


## Javelin: thrown straight; it does not come back (a spare is drawn after).
func _javelin(a: Fighter, d: Fighter, outcome: String) -> void:
	a.set_pose("thrust_wind")
	a.glint = 0.6
	await wait(12)
	a.set_pose("thrust", {"noweapon": true})
	a.stance = "low"
	var w := {"type": "javelin", "p": a.position + Vector2(a.facing * 14, -20), "v": Vector2(a.facing * 360.0, 0),
		"facing": float(a.facing), "pal": a.pal, "life": 1.0, "age": 0.0}
	fx.append(w)
	var target := d.position.x
	var dodged := false
	while (target - w["p"].x) * a.facing > 8.0:
		if outcome == "miss" and not dodged and absf(target - w["p"].x) < 78.0:
			_dodge(d, _away(a, d))
			dodged = true
		await wait(1)
	if outcome != "miss":
		w["life"] = 0.0
		impact(a, d, outcome == "crit")
	await wait(14)
	a.set_pose("ready")
	a.stance = "neutral"
	await wait(6)


func _cls(f: Fighter) -> String:
	for id in ["capoeirista", "scribe", "varangian", "tlingit", "praetorian", "luchador", "sharktooth", "falxman", "hwarang", "nihang", "agojie", "shotelai", "chasqui", "maasai", "taseti", "opera", "flower", "paladin", "trooper", "draugr", "diver", "katar", "trex", "matador", "poledancer", "prisoner", "blowdart", "mamluk", "muaythai", "rajput", "hashashin", "vamphunter", "lionman", "treant", "hydra", "zombie", "wyvern", "gobtower", "urumi", "mummy", "onmyoji", "koboldshaman", "faceless", "vandal", "telekinetic", "mimic", "slimey", "outlaw", "spy", "gobslinger", "highlander", "berserker", "magitek", "mgolem", "khan", "centurion", "jitte", "elfmage", "yamabushi", "jaguar", "dogsoldier", "dryad", "cossack", "magister", "spider", "ox", "gnomeng", "sasquatch", "xiaolin", "drider", "meteorhammer", "nun", "plainsrider", "spiderrider", "skelpirate", "chirurgion", "wuxia", "sphinx"]:
		if f.get(id):
			return id
	if f.skelarcher:
		return "skelarcher"
	if f.skeleton and f.mounted:
		return "skelrider"
	if f.skeleton:
		return "skeleton"
	if f.snailknight:
		return "snailknight"
	if f.kooka:
		return "lizwitch"
	if f.lizbandit:
		return "lizbandit"
	if f.golem:
		return "golem"
	if f.abyssal:
		return "abyssal"
	if f.kraken:
		return "kraken"
	if f.maid:
		return "maid"
	if f.archmage:
		return "archmage"
	if f.buccaneer:
		return "buccaneer"
	if f.skald:
		return "skald"
	if f.minoknight:
		return "minoknight"
	if f.horseknight:
		return "horseknight"
	if f.demonlord:
		return "demonlord"
	if f.saboteur:
		return "saboteur"
	if f.maori:
		return "maori"
	if f.miner:
		return "miner"
	if f.fallen:
		return "fallen"
	if f.eaglewarrior:
		return "eaglewarrior"
	if f.vampire:
		return "vampire"
	if f.tengu:
		return "tengu"
	if f.alchemist:
		return "alchemist"
	if f.gravedigger:
		return "gravedigger"
	if f.basilisk:
		return "basilisk"
	if f.cockatrice:
		return "cockatrice"
	if f.kitsune:
		return "kitsune"
	if f.gorgon:
		return "gorgon"
	if f.siren:
		return "siren"
	if f.mermaid:
		return "mermaid"
	if f.headless and f.mounted:
		return "horseman"
	if f.headless:
		return "dullahan"
	if f.oni:
		return "oni"
	if f.caveman:
		return "caveman"
	if f.balrog:
		return "balrog"
	if f.amazon:
		return "amazon"
	if f.centauress:
		return "centauress"
	if f.centaur:
		return "centaur"
	if f.executioner:
		return "executioner"
	if f.slinger:
		return "slinger"
	if f.hussar:
		return "hussar"
	if f.hoplite:
		return "hoplite"
	if f.necromancer:
		return "necromancer"
	if f.merman:
		return "merman"
	if f.lamia:
		return "lamia"
	if f.harpy:
		if f.angel:
			return "angel"
		if f.fury:
			return "fury"
		if f.valkyrie:
			return "truevalkyrie"
		return "harpy"
	if f.succubus:
		return "succubus"
	if f.banshee:
		return "banshee"
	if f.acrobat:
		return "acrobat"
	if f.clown:
		return "clown"
	if f.slimegirl:
		return "slimegirl"
	if f.judge:
		return "judge"
	if f.slime:
		return "slime"
	if f.demon:
		return "demon"
	if f.imp:
		return "imp"
	if f.deathknight:
		return "deathknight"
	if f.blacksmith:
		return "blacksmith"
	if f.farmer:
		return "farmer"
	if f.tiger:
		return "tiger"
	if f.exorcist:
		return "exorcist"
	if f.kiba:
		return "horsesamurai"
	if f.druid:
		return "druid"
	if f.immortal:
		return "immortal"
	if f.kobold:
		return "kobold"
	if f.lord:
		return "lord"
	if f.pharaoh:
		return "pharaoh"
	if f.gazer:
		return "gazer"
	if f.landsknecht:
		return "landsknecht"
	if f.cowboy:
		return "cowboy"
	if f.adventurer:
		return "adventurer"
	if f.plaguedoc:
		return "plaguedoc"
	if f.witchhunter:
		return "witchhunter"
	if f.ringmaster:
		return "ringmaster"
	if f.yeti:
		return "yeti"
	if f.occultist:
		return "occultist"
	if f.monk:
		return "monk"
	if f.deepcaller:
		return "deepcaller"
	if f.kunoichi:
		return "kunoichi"
	if f.sohei:
		return "sohei"
	if f.mistress:
		return "mistress"
	if f.gnome:
		return "gnome"
	if f.zulu:
		return "zulu"
	if f.birdmount and f.weapon_type == "bow":
		return "birdarcher"
	if f.magigirl:
		return "magigirl"
	if f.bard:
		return "bard"
	if f.inquisitor:
		return "inquisitor"
	if f.artificer:
		return "artificer"
	if f.merchant:
		return "merchant"
	if f.miko:
		return "miko"
	if f.elder:
		return "elder"
	if f.wolfmount:
		return "wolfrider"
	if f.elephant:
		return "elephant"
	if f.reindeer:
		return "reindeer"
	if f.weapon_type == "flail":
		return "flail"
	if f.fish:
		return "fishrider"
	if f.ninja:
		return "ninja"
	if f.minotaur:
		return "minotaur"
	if f.jester:
		return "jester"
	if f.pirate:
		return "pirate"
	if f.mounted and f.weapon_type == "tome":
		return "horsemage"
	if f.dragoon:
		return "dragoon"
	if f.valkyrie:
		return "valkyrie"
	if f.janissary:
		return "janissary"
	if f.musketeer:
		return "musketeer"
	if f.nightlady:
		return "nightlady"
	if f.lizard:
		return "lizard"
	if f.crossbow:
		return "crossbow"
	if f.martial:
		return "martial"
	if f.gunslinger:
		return "gunslinger"
	if f.bayonet:
		return "bayonet"
	if f.goblin:
		return "goblin"
	if f.birdmount:
		return "birdrider"
	if f.bearmount:
		return "bearrider"
	if f.shamshir:
		return "camelsword"
	if f.phantom:
		return "phantom"
	if f.assassin:
		return "assassin"
	if f.bear:
		return "bear"
	if f.wolf:
		return "wolf"
	if f.dragon:
		return "dragon"
	if f.werewolf:
		return "werewolf"
	if f.viking:
		return "viking"
	if f.brigand:
		return "brigand"
	if f.corsair:
		return "corsair"
	if f.reaper:
		return "reaper"
	if f.psychic:
		return "psychic"
	if f.gladiator:
		return "gladiator"
	if f.armored and f.weapon_type == "axe":
		return "armoraxe"
	if f.armored and f.weapon_type == "tome":
		return "armormage"
	if f.armored and f.weapon_type == "staff":
		return "armorstaff"
	if f.armored and f.weapon_type == "sword":
		return "armorsword"
	if f.armored and f.weapon_type == "bow":
		return "armorbow"
	if f.dancer:
		return "dancer"
	if f.broom:
		return "witch"
	if f.armored:
		return "armor"
	if f.gryphon:
		return "gryphon"
	if f.winged:
		return "pegasus"
	if f.camel:
		return "camel"
	if f.drake:
		return "drake"
	if f.mounted:
		return "horse" if f.weapon_type == "spear" else "horse" + f.weapon_type
	return f.weapon_type


## Armor far-range critical: an unstoppable march that speeds up step by
## step, a shield bash, then a heavy lance thrust.
func anim_armor_charge(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.trail = true
	var tx := d.position.x - dir * (_reach(a, d) + 4.0)
	var step := 5.0
	var k := 0
	while absf(tx - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, tx, step)
		a.set_pose("ready", {"stance": 3 if k % 2 == 0 else 9, "crouch": 5 if k % 2 == 0 else 2, "lean": 18})
		shake = maxf(shake, 2.0 + step * 0.2)
		_dust(a.position + Vector2(-dir * 4, 0))
		step = minf(step + 1.5, 12.0)
		k += 1
		await wait(4)
	# shield bash
	a.set_pose("ready", {"lean": 26, "ox": 5})
	_light_hit(a, d)
	shake = 4.0
	await wait(8)
	if a.weapon_type == "axe":
		# fortress cleave: the axe comes down over the shield
		a.set_pose("windup", {"echo": 1})
		await wait(9)
		a.set_pose("slash", {"echo": 2, "crouch": 6})
		_arc(a, -120, 75, 28, Color(1, 0.9, 0.8))
		impact(a, d, true)
		shake = 9.0
		_dust(d.position + Vector2(-dir * 6, 0))
	elif a.weapon_type == "staff":
		# iron tempest: the staff whirls three times off the bash, then a
		# two-handed overhead smash that shakes the ground
		for w in 3:
			for j in 4:
				a.set_pose("ready", {"sword": j * 90 + 45, "arm": 30, "echo": 2, "lean": 20})
				await wait(1)
			_arc(a, -170, 170, 20, Color.WHITE)
			_light_hit(a, d)
		a.set_pose("windup", {"echo": 1})
		await wait(7)
		a.set_pose("slash", {"echo": 2, "crouch": 6})
		_arc(a, -115, 75, 26, Color(1, 0.95, 0.8))
		impact(a, d, true)
		shake = 9.0
		_dust(d.position + Vector2(-dir * 6, 0))
	elif a.weapon_type == "sword":
		# ironclad rush: a rising cut off the bash, then the heavy downstroke
		a.set_pose("lowwind")
		await wait(4)
		a.set_pose("slash_up", {"echo": 2})
		_arc(a, 75, -85, 24, Color.WHITE)
		_light_hit(a, d)
		await wait(6)
		a.set_pose("windup", {"echo": 1})
		await wait(7)
		a.set_pose("slash", {"echo": 2, "crouch": 6})
		_arc(a, -115, 75, 26, Color(0.9, 0.95, 1.0))
		impact(a, d, true)
		shake = 8.0
		_dust(d.position + Vector2(-dir * 6, 0))
	else:
		a.set_pose("thrust_wind")
		await wait(6)
		a.set_pose("thrust", {"echo": 2})
		_streak_fx(a.position + Vector2(dir * 30, -20), 50.0)
		impact(a, d, true)
	await wait(22)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Armor close-range critical: the lance is raised overhead and brought down
## with the full weight of the armor, shaking the ground.
func anim_armor_crush(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.trail = true
	if a.weapon_type == "sword":
		await _bastion_strike(a, d)
		return
	if a.weapon_type == "staff":
		await _pole_quake(a, d)
		return
	for i in 3:
		a.set_pose("windup", {"crouch": 2 - i})
		await wait(3)
	a.set_pose("windup", {"crouch": -2, "echo": 1})
	a.glint = 1.0
	await wait(16)
	a.set_pose("slash", {"crouch": 6, "arm": 35, "sword": 28, "echo": 2})
	_arc(a, -110, 80, 30, Color(1, 0.95, 0.85))
	impact(a, d, true)
	shake = 10.0
	_dust(a.position + Vector2(dir * 26, 0))
	_dust(a.position + Vector2(dir * 10, 0))
	await wait(24)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Armor staff close critical: the staff is raised high and driven into the
## ground; a tremor runs along the earth and throws the foe up, and the staff
## sweeps up to meet them.
func _pole_quake(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	a.set_pose("windup", {"sword": -95, "arm": -95})
	a.glint = 1.0
	await wait(16)
	# plant: the staff tip slams straight down in front
	a.set_pose("ready", {"sword": 95, "arm": 70, "crouch": 6, "lean": 20, "echo": 1})
	shake = 6.0
	flash = 0.4
	_dust(a.position + Vector2(dir * 12, 0))
	await wait(3)
	# the tremor travels to the foe
	var x0 := a.position.x + dir * 12.0
	var steps := 5
	for i in steps:
		var x := lerpf(x0, d.position.x + dir * 24.0, float(i + 1) / steps)  # rolls on past the foe
		_dust(Vector2(x, GROUND))
		shake = maxf(shake, 3.0)
		await wait(2)
	# thrown off their feet, then the rising sweep
	_light_hit(a, d)
	var y0 := d.position.y
	for i in 6:
		d.position.y = y0 - sin(float(i + 1) / 6.0 * PI * 0.5) * 10.0
		await wait(1)
	a.set_pose("lowwind")
	await wait(2)
	a.set_pose("slash_up", {"echo": 2})
	_arc(a, 75, -90, 26, Color(1, 0.95, 0.8))
	impact(a, d, true)
	for i in 5:
		d.position.y = lerpf(y0 - 10.0, y0, float(i + 1) / 5.0)
		await wait(1)
	d.position.y = y0
	shake = 7.0
	_dust(d.position)
	await wait(22)
	a.trail = false
	a.stance = "high"
	await _tween_dim(0.0, 12)


## Armor sword close critical: brace behind the tower shield, slam it into the
## foe so they stagger back, then one stride and a piercing thrust.
func _bastion_strike(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	a.set_pose("ready", {"crouch": 6, "lean": 4, "sword": -70, "arm": -30})
	a.glint = 1.0
	await wait(16)
	a.set_pose("ready", {"lean": 30, "ox": 6, "crouch": 3})
	_light_hit(a, d)
	shake = 5.0
	fx.append({"type": "pavise", "p": a.position + Vector2(dir * 14, -18), "life": 1.0, "age": 0.0})
	await _knock(d, dir, 30.0)
	d.reacting = false
	await wait(4)
	# one heavy stride to close the gap again
	var tx := d.position.x - dir * (_reach(a, d) + 4.0)
	a.set_pose("ready", {"stance": 9, "crouch": 4, "lean": 20})
	while absf(tx - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, tx, 4.0)
		await wait(1)
	shake = 2.0
	_dust(a.position)
	a.set_pose("thrust_wind")
	await wait(6)
	a.set_pose("thrust", {"echo": 2})
	_streak_fx(a.position + Vector2(dir * 28, -20), 48.0)
	impact(a, d, true)
	shake = 8.0
	await wait(24)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Pegasus far-range critical: climb high above the field, hang there, then
## dive steeply onto the foe, lance first.
func anim_peg_dive(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.trail = true
	var x0 := a.position.x
	var n := 16
	for i in n:
		var f := float(i + 1) / n
		a.position.x = x0 - dir * 14.0 * f
		a.position.y = GROUND - 50.0 * (1.0 - pow(1.0 - f, 2.0))
		a.set_pose("ready", {"gallop": true, "rot": -14.0 * f})
		await wait(1)
	a.set_pose("thrust_wind", {"gallop": true})
	a.glint = 1.0
	await wait(14)
	var sx := a.position.x
	var sy := a.position.y
	var tx := d.position.x - dir * (_reach(a, d) - 6.0)
	n = 9
	for i in n:
		var f := float(i + 1) / n
		var px := a.position
		a.position = Vector2(lerpf(sx, tx, f), lerpf(sy, GROUND, f * f))
		a.set_pose("thrust", {"gallop": true, "rot": 26.0, "echo": 2})
		_streak_fx((px + a.position) * 0.5 + Vector2(0, -24), 18.0)
		await wait(1)
	a.position.y = GROUND
	a.set_pose("thrust", {"echo": 1})
	_streak_fx(a.position + Vector2(dir * 34, -30), 56.0)
	impact(a, d, true)
	shake = 8.0
	_dust(d.position + Vector2(-dir * 4, 0))
	await wait(22)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Gryphon far critical: climb high, then stoop like a hawk straight through
## the target, cutting on the way past, and pull up on the far side.
func anim_gryphon_stoop(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.trail = true
	var x0 := a.position.x
	var n := 16
	for i in n:
		var f := float(i + 1) / n
		a.position.x = x0 - dir * 12.0 * f
		a.position.y = GROUND - 54.0 * (1.0 - pow(1.0 - f, 2.0))
		a.set_pose("windup", {"gallop": true, "rot": -12.0 * f})
		await wait(1)
	a.glint = 1.0
	await wait(12)
	# the stoop: a steep dive that bottoms out at the target and carries on past
	var sx := a.position.x
	var sy := a.position.y
	var ex := clampf(d.position.x + dir * 58.0, 24.0, W - 24.0)
	var cut := false
	n = 12
	for i in n:
		var f := float(i + 1) / n
		var px := a.position
		a.position = Vector2(lerpf(sx, ex, f), lerpf(sy, GROUND - 4.0, sqrt(f)))
		var past := (a.position.x - d.position.x) * dir > -10.0
		a.set_pose("through" if past else "windup", {"gallop": true, "rot": 20.0 * (1.0 - f), "echo": 1})
		_streak_fx((px + a.position) * 0.5 + Vector2(0, -24), 20.0)
		if past and not cut:
			cut = true
			_arc(a, -100, 70, 24, Color.WHITE)
		await wait(1)
	a.position.y = GROUND
	a.set_pose("ready", {"gallop": true})
	await wait(4)
	a.set_pose("flick")
	await wait(20)
	fx.append({"type": "cut", "p": d.position + Vector2(0, -18), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	await wait(20)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Gryphon close critical: rise on beating wings, a gust that staggers the foe,
## a rake of the talons, then the rider's heavy downward cut.
func anim_gryphon_tempest(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.trail = true
	for i in 8:
		a.position.y = GROUND - 2.0 * (i + 1)
		a.set_pose("ready", {"gallop": true})
		await wait(1)
	# the wingbeat gust
	for k in 3:
		for j in 3:
			_streak_fx(a.position + Vector2(dir * (26 + k * 8), -10 - j * 10), 26.0)
		await wait(3)
	_light_hit(a, d)
	_knock(d, dir, 6.0)
	await wait(4)
	# talons rake
	a.set_pose("ready", {"gallop": true, "rot": 14.0})
	for r in [15.0, 18.0, 21.0]:
		fx.append({"type": "arc", "c": a.position + Vector2(dir * 18, -8), "facing": dir, "from": -70.0, "to": 60.0,
			"r": r, "col": Color(1, 0.9, 0.6), "life": 1.0, "age": 0.0})
	_light_hit(a, d)
	await wait(6)
	a.set_pose("windup", {"gallop": true})
	await wait(6)
	a.set_pose("slash", {"gallop": true, "echo": 2})
	_arc(a, -110, 75, 26, Color.WHITE)
	impact(a, d, true)
	await wait(10)
	for i in 8:
		a.position.y = minf(GROUND, a.position.y + 2.0)
		await wait(1)
	a.position.y = GROUND
	a.set_pose("ready")
	await wait(8)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Pegasus close-range critical: rise on a wingbeat, then three lightning
## thrusts, the last one heavy.
func anim_peg_triple(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.trail = true
	for i in 6:
		a.position.y = GROUND - 2.0 * (i + 1)
		a.set_pose("ready", {"gallop": true})
		await wait(1)
	await wait(4)
	for k in 3:
		a.set_pose("thrust_wind", {"gallop": true})
		await wait(4 if k < 2 else 7)
		a.set_pose("thrust", {"gallop": true, "echo": 2})
		_streak_fx(a.position + Vector2(dir * 34, -30 + (k - 1) * 4), 44.0)
		if k < 2:
			_light_hit(a, d)
			await wait(5)
		else:
			impact(a, d, true)
	await wait(10)
	a.set_pose("thrust")
	for i in 6:
		a.position.y = minf(GROUND, a.position.y + 2.0)
		await wait(1)
	a.position.y = GROUND
	await wait(6)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Rear the horse up over a few frames and hold it.
func _rear(a: Fighter, frames_up: int, hold: int) -> void:
	for i in frames_up:
		a.set_pose("ready", {"rear": -38.0 * (i + 1) / frames_up})
		await wait(1)
	shake = 1.5
	await wait(hold)


## Cavalry far-range critical: the horse rears, then a full gallop into a
## heavy lance thrust.
func anim_horse_charge(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _rear(a, 8, 10)
	for i in 5:
		a.set_pose("ready", {"rear": -38.0 + (i + 1) * 7.6})
		await wait(1)
	a.trail = true
	if a.weapon_type == "sword":
		await _ride_through(a, d)
		return
	# a lance drives in deep; shorter weapons pull up at their own reach
	var target_x := d.position.x - dir * (_reach(a, d) - (8.0 if a.weapon_type == "spear" else 0.0))
	var spin := 0
	while absf(target_x - a.position.x) > 0.5:
		var x0 := a.position.x
		a.position.x = move_toward(a.position.x, target_x, 11.0)
		if a.weapon_type == "axe":
			a.set_pose("windup", {"gallop": true})  # axe held high all the way in
		elif a.weapon_type == "staff":
			a.set_pose("ready", {"gallop": true, "sword": spin * 90 + 45, "arm": 30, "echo": 2})  # twirling
			spin += 1
		else:
			a.set_pose("charge", {"gallop": true})
		_streak_fx(Vector2((x0 + a.position.x) * 0.5, GROUND - 24), 16.0)
		if a.camel and spin % 2 == 0:
			_dust(a.position - Vector2(dir * 10, 0))  # a sandstorm kicked up behind
		await wait(1)
	await _horse_finish(a, d, 1)
	await wait(22)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Toss the target up off the ground and let them crash back down.
func _toss_up(d: Fighter, height: float, frames: int) -> void:
	var y0 := GROUND
	for i in frames:
		var k := float(i + 1) / frames
		d.position.y = y0 - sin(k * PI) * height
		await wait(1)
	d.position.y = y0
	shake = maxf(shake, 5.0)
	_dust(d.position)


## Elephant far critical: a trumpeting rear, then a thundering charge that
## ends in a goring thrust and a toss of the tusks that flings the foe up.
func anim_elephant_stampede(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready")
	shake = 4.0
	for i in 3:
		fx.append({"type": "roar", "p": a.position + Vector2(dir * 40, -60), "facing": dir, "life": 1.0, "age": 0.0})
		await wait(5)
	await wait(6)
	a.trail = true
	var tx := d.position.x - dir * (_reach(a, d) + 2.0)
	var k := 0
	while absf(tx - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, tx, 7.0)
		a.set_pose("charge")
		if k % 3 == 0:
			_dust(a.position + Vector2(-dir * 10, 0))
			shake = maxf(shake, 3.0)
		k += 1
		await wait(1)
	a.set_pose("thrust_wind")
	await wait(5)
	a.set_pose("thrust")
	_streak_fx(a.position + Vector2(dir * 40, -26), 40.0)
	_light_hit(a, d)
	await wait(4)
	a.set_pose("slash_up")
	impact(a, d, true)
	await _toss_up(d, 30.0, 14)
	await wait(20)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Elephant close critical: rear up high and bring the forefeet down like a
## landslide; the ground bucks, the foe is thrown, and the tusks drive in.
func anim_elephant_stomp(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.trail = true
	for i in 10:
		a.set_pose("ready", {"rear": -30.0 * (i + 1) / 10.0, "trunk": 1.0, "toss": 0.6})
		await wait(1)
	fx.append({"type": "roar", "p": a.position + Vector2(dir * 38, -62), "facing": dir, "life": 1.0, "age": 0.0})
	await wait(14)
	for i in 4:
		a.set_pose("ready", {"rear": -30.0 + (i + 1) * 7.5, "gore": 0.5})
		await wait(1)
	shake = 10.0
	flash = 0.5
	for x in [-24.0, -8.0, 8.0, 24.0, 40.0]:
		_dust(a.position + Vector2(dir * x, 0))
	_toss_up(d, 12.0, 8)
	await wait(10)
	a.set_pose("thrust_wind")
	await wait(4)
	a.set_pose("thrust")
	_streak_fx(a.position + Vector2(dir * 40, -26), 40.0)
	impact(a, d, true)
	shake = 8.0
	await wait(24)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Phantom thief far critical: a sweep of the cape and the thief is gone; a
## rain of calling cards falls on the foe, the last ones blazing, and the
## thief reappears behind them with a bow.
func anim_sleight_of_hand(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crouch_low")
	await wait(4)
	_smoke(a.position)
	_cards_burst(a.position + Vector2(0, -20), 8)
	a.alpha = 0.0
	await wait(16)
	# the card rain
	for i in 18:
		fx.append({"type": "card", "p": Vector2(d.position.x + rng.randf_range(-16, 16), -10.0),
			"v": Vector2(rng.randf_range(-15, 15), rng.randf_range(260, 320)), "life": 1.0, "age": 0.0})
		if i % 5 == 4:
			_light_hit(a, d)
		await wait(2)
	await wait(8)
	a.position.x = clampf(d.position.x + dir * 34.0, 20.0, W - 20.0)
	a.facing = -dir
	_smoke(a.position)
	a.set_pose("slash", {"echo": 2})
	a.alpha = 1.0
	fx.append({"type": "cut", "p": d.position + Vector2(0, -18), "life": 1.0, "age": 0.0})
	_cards_burst(d.position + Vector2(0, -20), 10)
	impact(a, d, true)
	await wait(16)
	a.set_pose("idle", {"lean": 24})  # a showman's bow
	await wait(14)
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Phantom thief close critical: the cape flares, and the thief blinks from one
## side of the foe to the other, cutting each time, then lands where they
## started as if nothing happened.
func anim_stolen_moment(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var home := a.position.x
	await _crit_charge(a)
	a.trail = true
	for k in 4:
		var side := -dir if k % 2 == 0 else dir
		_smoke(a.position)
		a.alpha = 0.0
		await wait(3)
		a.position.x = clampf(d.position.x - side * 26.0, 20.0, W - 20.0)
		a.facing = side
		a.alpha = 1.0
		a.set_pose("slash" if k % 2 == 0 else "slash_up", {"echo": 1})
		_arc(a, -100 if k % 2 == 0 else 80, 70 if k % 2 == 0 else -90, 18, Color.WHITE)
		_light_hit(a, d)
		await wait(5)
	_smoke(a.position)
	a.alpha = 0.0
	await wait(6)
	a.position.x = home
	a.facing = dir
	a.alpha = 1.0
	a.set_pose("flick")
	await wait(18)
	fx.append({"type": "cut", "p": d.position + Vector2(0, -18), "life": 1.0, "age": 0.0})
	_cards_burst(d.position + Vector2(0, -20), 10)
	impact(a, d, true)
	await wait(22)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## SILENCER: time seems to stop. The field darkens, the assassin melts away,
## reappears behind the target and is already past them; one thin line of
## light, a silent beat, and the target falls.
func anim_silencer(a: Fighter, d: Fighter) -> void:
	await _tween_dim(0.9, 16)
	a.glint = 1.0
	await wait(10)
	for i in 6:
		a.alpha = 1.0 - float(i + 1) / 6.0
		await wait(1)
	await wait(10)
	var away := _away(a, d)
	a.position.x = clampf(d.position.x + away * 28.0, 20.0, W - 20.0)
	a.facing = away  # already past them, back turned: the cut is done
	a.set_pose("through")
	a.alpha = 1.0
	fx.append({"type": "streak", "p": d.position + Vector2(0, -18), "len": 70.0, "life": 1.0, "age": 0.0})
	await wait(34)
	impact(a, d, true)
	d.shown_hp = d.hp  # no countdown: the bar simply empties
	flash = 1.0
	await wait(10)
	a.facing = -away
	a.set_pose("ready")
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Assassin far critical: a dash straight through the target that leaves
## afterimages; a beat later the cuts open one after another.
func anim_thousand_cuts(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_dash")
	await wait(6)
	await _dash_streak(a, clampf(d.position.x + dir * 40.0, 20.0, W - 20.0))
	a.set_pose("flick")
	await wait(16)
	for i in 3:
		fx.append({"type": "cut", "p": d.position + Vector2(rng.randf_range(-5, 5), -12 - i * 6), "life": 1.0, "age": 0.0})
		_light_hit(a, d)
		await wait(5)
	fx.append({"type": "cut", "p": d.position + Vector2(0, -18), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	a.stance = "low"
	await wait(20)
	await _tween_dim(0.0, 12)


## Assassin close critical: a flip over the target's head, landing behind them,
## and a stab down into the back.
func anim_death_mark(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.trail = true
	var x0 := a.position.x
	var x1 := clampf(d.position.x + dir * 22.0, 20.0, W - 20.0)
	var n := 14
	for i in n:
		var k := float(i + 1) / n
		a.position.x = lerpf(x0, x1, k)
		a.position.y = GROUND - sin(k * PI) * 40.0
		a.set_pose("jump", {"rot": -dir * k * 360.0})
		await wait(1)
	a.position.y = GROUND
	a.facing = -dir
	a.set_pose("crouch_low")
	await wait(6)
	a.set_pose("plunge", {"echo": 2})
	_streak_fx(d.position + Vector2(0, -20), 30.0)
	impact(a, d, true)
	await wait(24)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Fangs closing on the target: rows of teeth snap together.
func _bite_fx(d: Fighter) -> void:
	fx.append({"type": "bite", "p": d.position + Vector2(0, -20 if not d.mounted else -28), "life": 1.0, "age": 0.0})


## Brigand far critical: he hurls his axe end over end into the foe, charges
## in bare-handed, wrenches it free and brings it down with both hands.
func anim_hurl_and_hack(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("windup", {"lean": -10})
	await wait(10)
	a.set_pose("slash", {"noweapon": true})
	var w := {"type": "handaxe", "p": a.position + Vector2(dir * 12, -22), "v": Vector2(dir * 360.0, 0),
		"spin": float(dir), "pal": a.pal, "life": 1.0, "age": 0.0}
	fx.append(w)
	while (d.position.x - w["p"].x) * dir > 6.0:
		await wait(1)
	w["v"] = Vector2.ZERO
	w["spin"] = 0.0  # it bites in and stays there
	_light_hit(a, d)
	shake = 4.0
	await wait(6)
	a.trail = true
	var tx := d.position.x - dir * _reach(a, d)
	var k := 0
	while (tx - a.position.x) * dir > 0.5:
		var x0 := a.position.x
		a.position.x = move_toward(a.position.x, tx, 9.0)
		a.set_pose("run" if k % 8 < 4 else "run2", {"noweapon": true})
		_streak_fx(Vector2((x0 + a.position.x) * 0.5, GROUND - 16), 14.0)
		k += 1
		await wait(1)
	# wrench it out...
	w["life"] = 0.0
	a.set_pose("slash_up")
	_sparks(d.position + Vector2(-dir * 5, -20), dir, 6)
	d.flash = 0.6
	await wait(5)
	a.set_pose("windup", {"lean": -14, "crouch": 1})
	a.glint = 1.0
	await wait(12)
	# ...and down with both hands
	a.set_pose("slash", {"echo": 2})
	_arc(a, -110, 75, 25, Color(1, 0.85, 0.7))
	impact(a, d, true)
	shake = 9.0
	_dust(d.position + Vector2(-dir * 8, 0))
	await wait(24)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Brigand close critical: a brutal headbutt, two wild chops, then an
## overhead blow that cracks the ground.
func anim_pillage(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var home := a.position.x
	await _crit_charge(a)
	a.set_pose("ready", {"lean": -12})
	await wait(8)
	a.set_pose("ready", {"lean": 38, "ox": 6, "crouch": 4})
	_light_hit(a, d)
	shake = 4.0
	_sparks(d.position + Vector2(-dir * 4, -30), dir, 6)
	await _knock(d, dir, 10.0)
	d.reacting = false
	a.position.x = home + dir * 5.0
	a.trail = true
	for sw in [["windup", "slash", -110, 75], ["lowwind", "slash_up", 80, -90]]:
		a.set_pose(sw[0])
		await wait(4)
		a.set_pose(sw[1])
		_arc(a, sw[2], sw[3], 24, Color(1, 0.8, 0.6))
		_light_hit(a, d)
		await wait(6)
	a.set_pose("windup", {"lean": -16})
	a.glint = 1.0
	await wait(14)
	a.set_pose("slash", {"echo": 2, "crouch": 7})
	_arc(a, -120, 85, 26, Color(1, 0.9, 0.7))
	impact(a, d, true)
	shake = 10.0
	for i in 3:
		_dust(d.position + Vector2(-dir * (6 + i * 8), 0))
	await wait(24)
	a.position.x = home
	a.set_pose("ready")
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Corsair far critical: the flintlock comes up and fires across the field,
## then she dashes through the smoke and cuts.
func anim_broadside(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready", {"pistol": true, "lean": 0, "arm": 150})
	await wait(16)
	var muzzle := a.position + Vector2(dir * 20, -24)
	flash = 0.9
	shake = 3.0
	for i in 12:
		var g := rng.randf_range(0.7, 0.9)
		fx.append({"type": "spark", "p": muzzle + Vector2(dir * rng.randf_range(0, 6), rng.randf_range(-3, 3)),
			"v": Vector2(dir * rng.randf_range(10, 50), -rng.randf_range(5, 30)), "col": Color(g, g, g),
			"life": 1.0, "age": 0.0})
	var hit_x := d.position.x - dir * 6.0
	fx.append({"type": "streak", "p": Vector2((muzzle.x + hit_x) * 0.5, muzzle.y), "len": absf(hit_x - muzzle.x), "life": 1.0, "age": 0.0})
	await wait(2)
	_light_hit(a, d)
	await wait(14)
	a.set_pose("crit_dash")
	await wait(4)
	await _dash_streak(a, d.position.x - dir * _reach(a, d))
	a.set_pose("windup")
	await wait(4)
	a.set_pose("slash", {"echo": 2})
	_arc(a, -110, 70, 20, Color(0.85, 0.95, 1.0))
	impact(a, d, true)
	shake = 8.0
	await wait(24)
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Corsair close critical: a showy twirl of the cutlass, a kick of sand into
## the foe's eyes, then a crossing double cut.
func anim_cutlass_flourish(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	for i in 10:
		a.set_pose("ready", {"sword": -90 + i * 72, "arm": 120})
		await wait(2)
	a.set_pose("lowwind", {"lean": -6})
	await wait(4)
	_dust(a.position + Vector2(dir * 10, 0))
	_dust(d.position + Vector2(-dir * 4, -10))
	d.flash = 0.4
	await wait(10)
	a.trail = true
	a.set_pose("windup")
	await wait(3)
	a.set_pose("slash", {"echo": 2})
	_arc(a, -110, 70, 20, Color.WHITE)
	_light_hit(a, d)
	await wait(4)
	a.set_pose("slash_up", {"echo": 2})
	_arc(a, 80, -90, 19, Color.WHITE)
	fx.append({"type": "cut", "p": d.position + Vector2(0, -20), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	shake = 8.0
	await wait(24)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Viking far critical: shield up, a headlong charge, the boss slammed into
## the foe to stagger them, then a rising cut through the opening.
func anim_shield_rush(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready", {"bash": 1.0, "lean": 18, "crouch": 5})
	await wait(10)
	a.trail = true
	var tx := d.position.x - dir * (_reach(a, d) - 4.0)
	var k := 0
	while (tx - a.position.x) * dir > 0.5:
		var x0 := a.position.x
		a.position.x = move_toward(a.position.x, tx, 9.0)
		a.set_pose("run" if k % 8 < 4 else "run2", {"bash": 1.0, "lean": 20})
		_streak_fx(Vector2((x0 + a.position.x) * 0.5, GROUND - 16), 14.0)
		k += 1
		await wait(1)
	# the slam
	a.set_pose("ready", {"bash": 1.6, "lean": 30, "ox": 4, "crouch": 4})
	_light_hit(a, d)
	shake = 6.0
	_dust(a.position + Vector2(dir * 8, 0))
	_sparks(a.position + Vector2(dir * 16, -18), dir, 10)
	await _knock(d, dir, 26.0)
	d.reacting = false
	await wait(3)
	# step into the opening and cut upward
	tx = d.position.x - dir * _reach(a, d)
	a.set_pose("lowwind")
	while absf(tx - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, tx, 6.0)
		await wait(1)
	await wait(4)
	a.set_pose("slash_up")
	_arc(a, 80, -90, 20, Color(1, 0.95, 0.85))
	impact(a, d, true)
	shake = 8.0
	await wait(24)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Viking close critical: she bites the rim of her shield as the battle-fury
## takes her, then hacks three times and smashes the shield boss home.
func anim_berserker_fury(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready", {"bash": -0.4, "crouch": 6, "lean": 6, "arm": 150})
	for i in 14:
		if i % 2 == 0:
			fx.append({"type": "ember", "p": a.position + Vector2(rng.randf_range(-9, 9), rng.randf_range(-30, -4)),
				"v": Vector2(rng.randf_range(-10, 10), rng.randf_range(-40, -20)), "r": 2.5, "life": 1.0, "age": 0.0})
		a.position.x += 1.0 if i % 2 == 0 else -1.0
		await wait(2)
	a.set_pose("windup", {"crouch": 4})
	for i in 2:
		fx.append({"type": "roar", "p": a.position + Vector2(dir * 10, -24), "facing": dir, "life": 1.0, "age": 0.0})
		await wait(5)
	a.trail = true
	var swings := [["windup", "slash", -110, 70], ["slash", "slash_up", 80, -90], ["windup", "slash", -110, 70]]
	for sw in swings:
		a.set_pose(sw[0])
		await wait(3)
		a.set_pose(sw[1])
		_arc(a, sw[2], sw[3], 20, Color(1, 0.7, 0.5))
		_light_hit(a, d)
		await wait(5)
	a.set_pose("ready", {"bash": 1.6, "lean": 28, "ox": 5, "crouch": 4})
	_sparks(a.position + Vector2(dir * 16, -18), dir, 10)
	impact(a, d, true)
	shake = 9.0
	await wait(24)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Two jets of steam snorted from the minotaur's nostrils.
func _snort(a: Fighter) -> void:
	var nose := a.position + Vector2(a.facing * 11, -26)
	for i in 10:
		fx.append({"type": "spark", "p": nose, "v": Vector2(a.facing * rng.randf_range(30, 80), rng.randf_range(10, 40)),
			"col": Color(0.92, 0.92, 0.95), "life": 1.0, "age": 0.0})


## Minotaur far critical: she paws the ground and snorts, bellows, then
## charges head-down across the field and gores the foe up into the air.
func anim_labyrinth_charge(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	for i in 3:
		a.set_pose("lowwind")
		_dust(a.position + Vector2(-dir * 4, 0))
		await wait(5)
		a.set_pose("ready")
		_snort(a)
		await wait(6)
	a.set_pose("crit_ready")
	shake = 3.0
	fx.append({"type": "roar", "p": a.position + Vector2(dir * 18, -34), "facing": dir, "life": 1.0, "age": 0.0})
	await wait(16)
	a.trail = true
	var tx := d.position.x - dir * (_reach(a, d) - 4.0)
	var k := 0
	while absf(tx - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, tx, 9.0)
		a.set_pose("charge")
		if k % 3 == 0:
			_dust(a.position + Vector2(-dir * 6, 0))
			shake = maxf(shake, 2.0)
		k += 1
		await wait(1)
	a.set_pose("slash", {"echo": 2})
	_streak_fx(a.position + Vector2(dir * 26, -20), 36.0)
	_light_hit(a, d)
	await wait(4)
	a.set_pose("slash_up", {"echo": 2})
	_arc(a, 70, -80, 22, Color(1, 0.95, 0.85))
	impact(a, d, true)
	await _toss_up(d, 34.0, 16)
	await wait(18)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Minotaur close critical: three hooks of the horns, a stamp that bucks the
## ground, then she gets her head under the foe and flings them clean over
## her shoulders to crash down behind her.
func anim_horn_toss(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.trail = true
	for k in 3:
		a.set_pose("lowwind" if k % 2 == 0 else "windup")
		await wait(3)
		a.set_pose("slash_up" if k % 2 == 0 else "slash", {"echo": 1})
		if k % 2 == 0:
			_arc(a, 70, -80, 20, Color.WHITE)
		else:
			_arc(a, -100, 70, 20, Color.WHITE)
		_light_hit(a, d)
		await wait(5)
	a.set_pose("crit_ready")
	_snort(a)
	await wait(6)
	a.set_pose("ready")
	shake = 6.0
	_dust(a.position + Vector2(dir * 6, 0))
	_dust(d.position)
	_toss_up(d, 6.0, 6)
	await wait(8)
	# head under the foe, and over the top they go
	a.set_pose("lowwind")
	await wait(5)
	a.set_pose("slash_up", {"echo": 2})
	d.reacting = true
	var x0 := d.position.x
	var lx := clampf(a.position.x - dir * 34.0, 20.0, W - 20.0)
	var n := 16
	for i in n:
		var f := float(i + 1) / n
		d.position.x = lerpf(x0, lx, f)
		d.position.y = GROUND - sin(f * PI) * 52.0
		d.set_pose("hurt", {"rot": -dir * 360.0 * f})
		await wait(1)
	d.position.y = GROUND
	d.set_pose("hurt")
	d.reacting = false
	impact(a, d, true)
	shake = 9.0
	_dust(d.position)
	_dust(d.position + Vector2(-dir * 8, 0))
	await wait(10)
	d.facing = 1 if a.position.x > d.position.x else -1  # back on their feet, facing her
	d.set_pose("ready")
	await wait(14)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Ninja dodge: a puff of smoke and the blow lands on a wooden log; the
## ninja is already crouched a step further back.
func _log_dodge(d: Fighter, away: int) -> void:
	d.reacting = true
	_text_pop("MISS", d.position + Vector2(-8, -48))
	_smoke(d.position)
	fx.append({"type": "log", "p": d.position + Vector2(0, -12), "life": 1.0, "age": 0.0})
	d.alpha = 0.0
	await wait(8)
	d.position.x = clampf(d.position.x + away * 22.0, 20.0, W - 20.0)
	d.set_pose("crouch_low")
	d.alpha = 1.0
	await wait(10)
	d.set_pose("ready")
	d.stance = "dodged"
	d.reacting = false


## A shuriken flung from one point to another; it hits when it arrives.
func _shuriken(a: Fighter, d: Fighter, from: Vector2, to: Vector2) -> void:
	var ttl := maxf(0.08, from.distance_to(to) / 450.0)
	fx.append({"type": "shuriken", "p": from, "v": (to - from) / ttl, "ttl": ttl, "life": 1.0, "age": 0.0})
	await wait(ttl * 60.0)
	_light_hit(a, d)


## The pose dictionary a fighter would take for a pose name (for clones).
func _pose_of(f: Fighter, n: String, extra: Dictionary = {}) -> Dictionary:
	var keep: Dictionary = f.pose
	f.set_pose(n, extra)
	var p: Dictionary = f.pose.duplicate()
	f.pose = keep
	return p


## Ninja far critical: a leap back that flings three volleys of shuriken,
## a smoke bomb, and the ninja drops out of the sky onto the foe, cuts, and
## flips back out of reach.
func anim_shadow_strike(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.trail = true
	a.set_pose("jump")
	for i in 8:
		a.position.y -= 4.0
		a.position.x = clampf(a.position.x - dir * 1.5, 20.0, W - 20.0)
		await wait(1)
	for k in 3:
		a.set_pose("flick")
		for j in 2:
			_shuriken(a, d, a.position + Vector2(dir * 8, -26), d.position + Vector2(0, -12 - j * 9 + k * 3))
		await wait(5)
		a.set_pose("jump")
		await wait(3)
	await wait(14)
	a.trail = false
	_smoke(a.position + Vector2(0, 12))
	a.alpha = 0.0
	await wait(14)
	a.position = Vector2(clampf(d.position.x - dir * 10.0, 20.0, W - 20.0), GROUND - 56.0)
	a.set_pose("plunge", {"echo": 2})
	a.alpha = 1.0
	a.glint = 1.0
	await wait(6)
	while a.position.y < GROUND:
		a.position.y = move_toward(a.position.y, GROUND, 11.0)
		await wait(1)
	a.set_pose("slash", {"echo": 3})
	_arc(a, -130, 85, 24, Color.WHITE)
	fx.append({"type": "cut", "p": d.position + Vector2(0, -18), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	await wait(14)
	# backflip out of reach
	var x0 := a.position.x
	var tx := clampf(d.position.x - dir * (_reach(a, d) + 4.0), 20.0, W - 20.0)
	for i in 10:
		var f := float(i + 1) / 10.0
		a.position.x = lerpf(x0, tx, f)
		a.position.y = GROUND - sin(f * PI) * 22.0
		a.set_pose("jump", {"rot": -36.0 * (i + 1)})
		await wait(1)
	a.position.y = GROUND
	a.set_pose("crouch_low")
	await wait(8)
	a.set_pose("ready")
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Ninja close critical: a hand sign, and two shadow clones burst out of the
## smoke, one behind the foe and one in the air above. They take turns, then
## all three cut together and the clones vanish.
func anim_shadow_clones(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready")
	a.glint = 1.0
	await wait(10)
	var bx := clampf(d.position.x + dir * 30.0, 20.0, W - 20.0)
	var c1 := {"pos": Vector2(bx, GROUND), "pose": _pose_of(a, "ready"), "facing": -dir, "a": 0.0}
	var c2 := {"pos": Vector2(d.position.x - dir * 6.0, GROUND - 46.0), "pose": _pose_of(a, "jump"), "facing": dir, "a": 0.0}
	a.clones = [c1, c2]
	_smoke(c1["pos"])
	_smoke(c2["pos"] + Vector2(0, 14))
	for i in 6:
		c1["a"] = float(i + 1) / 6.0
		c2["a"] = c1["a"]
		await wait(1)
	await wait(8)
	# the clone behind cuts first, then the real one
	c1["pose"] = _pose_of(a, "slash", {"echo": 2})
	fx.append({"type": "arc", "c": c1["pos"] + Vector2(-dir * 9, -20), "facing": -dir, "from": -110.0, "to": 70.0,
		"r": 20.0, "col": Color.WHITE, "life": 1.0, "age": 0.0})
	_light_hit(a, d)
	await wait(6)
	a.set_pose("slash_up", {"echo": 2})
	_arc(a, 80, -90, 20, Color.WHITE)
	_light_hit(a, d)
	await wait(6)
	# the clone above drops onto the foe
	c2["pose"] = _pose_of(a, "plunge", {"echo": 2})
	var cp: Vector2 = c2["pos"]
	while cp.y < GROUND - 8.0:
		cp.y = move_toward(cp.y, GROUND - 8.0, 10.0)
		c2["pos"] = cp
		await wait(1)
	_light_hit(a, d)
	await wait(6)
	# all three together
	c1["pose"] = _pose_of(a, "windup")
	c2["pose"] = _pose_of(a, "lowwind")
	a.set_pose("windup")
	await wait(7)
	c1["pose"] = _pose_of(a, "slash", {"echo": 3})
	c2["pose"] = _pose_of(a, "slash_up", {"echo": 3})
	a.set_pose("slash", {"echo": 3})
	_arc(a, -120, 80, 24, Color.WHITE)
	fx.append({"type": "cut", "p": d.position + Vector2(0, -18), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	await wait(16)
	_smoke(c1["pos"])
	_smoke(c2["pos"])
	a.clones = []
	await wait(12)
	a.set_pose("ready")
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Jester dodge: a back handspring out of the way, landing in a crouch.
func _tumble_dodge(d: Fighter, away: int) -> void:
	d.reacting = true
	_text_pop("MISS", d.position + Vector2(-8, -48))
	var x0 := d.position.x
	for i in 12:
		var f := float(i + 1) / 12.0
		d.position.x = clampf(x0 + away * 26.0 * f, 20.0, W - 20.0)
		d.position.y = GROUND - sin(f * PI) * 14.0
		d.set_pose("jump", {"rot": -360.0 * f, "stance": 6})
		await wait(1)
	d.position.y = GROUND
	d.set_pose("crouch_low")
	await wait(8)
	d.set_pose("ready")
	d.stance = "dodged"
	d.reacting = false


## Acrobat dodge: she plants the pole and vaults away backward, a high
## double back somersault, and lands poised.
func _pole_dodge(d: Fighter, away: int) -> void:
	d.reacting = true
	_text_pop("MISS", d.position + Vector2(-8, -48))
	d.set_pose("thrust", {"lean": -10})
	await wait(2)
	var x0 := d.position.x
	for i in 16:
		var f := float(i + 1) / 16.0
		d.position.x = clampf(x0 + away * 34.0 * f, 20.0, W - 20.0)
		d.position.y = GROUND - sin(f * PI) * 24.0
		d.set_pose("jump", {"rot": -720.0 * f, "stance": 4})
		await wait(1)
	d.position.y = GROUND
	d.set_pose("crit_ready")
	await wait(10)
	d.set_pose("ready")
	d.stance = "dodged"
	d.reacting = false


## Clown dodge: he trips over his own enormous shoes and goes flat on his
## back, so the blow sails clean over him; then bounces up again. HONK!
func _pratfall_dodge(d: Fighter, away: int) -> void:
	d.reacting = true
	_text_pop("WHOA!", d.position + Vector2(-12, -48), Color(1.0, 0.85, 0.4))
	var x0 := d.position.x
	for i in 5:
		var f := float(i + 1) / 5.0
		d.position.x = clampf(x0 + away * 8.0 * f, 20.0, W - 20.0)
		d.set_pose("hurt", {"rot": -85.0 * f, "oy": 10.0 * f})
		await wait(1)
	_dust(d.position)
	_text_pop("MISS", d.position + Vector2(-8, -36))
	for i in 12:
		d.set_pose("hurt", {"rot": -85.0 + sin(i * 0.9) * 4.0, "oy": 10.0})
		await wait(1)
	for i in 6:
		var f := float(i + 1) / 6.0
		d.position.y = GROUND - sin(f * PI) * 8.0
		d.set_pose("jump", {"rot": -85.0 * (1.0 - f), "oy": 10.0 * (1.0 - f)})
		await wait(1)
	d.position.y = GROUND
	_text_pop("HONK!", d.position + Vector2(-10, -50), Color(1.0, 0.85, 0.4))
	d.set_pose("ready")
	await wait(8)
	d.stance = "dodged"
	d.reacting = false


## A single knife thrown from one point to another; it hits when it arrives.
func _thrown_knife(a: Fighter, d: Fighter, from: Vector2, to: Vector2) -> void:
	var ttl := maxf(0.08, from.distance_to(to) / 450.0)
	var w := {"type": "knife", "p": from, "v": (to - from) / ttl, "pal": a.pal, "life": 1.0, "age": 0.0}
	fx.append(w)
	await wait(ttl * 60.0)
	w["life"] = 0.0
	_light_hit(a, d)


## Confetti bursting up from a point.
func _confetti(p: Vector2, n: int) -> void:
	var cols := [Color(0.9, 0.2, 0.3), Color(0.95, 0.8, 0.25), Color(0.4, 0.7, 1.0), Color(0.5, 0.9, 0.5), Color(1, 1, 1)]
	for i in n:
		fx.append({"type": "confetti", "p": p + Vector2(rng.randf_range(-6, 6), 0),
			"v": Vector2(rng.randf_range(-70, 70), -rng.randf_range(60, 150)), "col": cols[i % cols.size()],
			"spin": rng.randf_range(6, 14), "life": 1.0, "age": 0.0})


## A run of forward handsprings, from where the fighter stands to tx.
func _handsprings(a: Fighter, tx: float, n: int) -> void:
	var x0 := a.position.x
	for k in n:
		for i in 12:
			var f := float(i + 1) / 12.0
			a.position.x = lerpf(x0, tx, (k + f) / n)
			a.position.y = GROUND - sin(f * PI) * 11.0
			a.set_pose("jump", {"rot": 360.0 * f, "stance": 7})
			await wait(1)
		a.position.y = GROUND
		_dust(a.position)
	a.set_pose("crouch_low")


## Jester far critical: juggles three knives, then five, and flings them one
## after another at the foe; a run of handsprings across the field, a high
## somersault, and both knives come down on the foe.
func anim_knife_cascade(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var jg := {"type": "juggle", "f": a, "n": 3, "pal": a.pal, "life": 1.0, "age": 0.0}
	fx.append(jg)
	for i in 14:
		if i == 7:
			jg["n"] = 5
			a.glint = 1.0
		a.set_pose("ready", {"arm": -35 if i % 2 == 0 else -65, "sword": -70, "lean": 0, "noweapon": true})
		await wait(5)
	for k in 5:
		jg["n"] = 4 - k
		a.set_pose("slash" if k % 2 == 0 else "slash_up", {"noweapon": k < 4})
		_thrown_knife(a, d, a.position + Vector2(dir * 10, -30), d.position + Vector2(0, -24 + k * 3))
		await wait(6)
	jg["life"] = 0.0
	await wait(12)
	var tx := clampf(d.position.x - dir * 46.0, 20.0, W - 20.0)
	if absf(tx - a.position.x) > 30.0:
		await _handsprings(a, tx, clampi(int(absf(tx - a.position.x) / 40.0), 1, 3))
		await wait(3)
	# high somersault, coming down knives-first onto the foe
	var x0 := a.position.x
	var x1 := clampf(d.position.x - dir * 8.0, 20.0, W - 20.0)
	for i in 18:
		var f := float(i + 1) / 18.0
		a.position.x = lerpf(x0, x1, f)
		a.position.y = GROUND - sin(f * PI * 0.55) * 46.0
		a.set_pose("jump", {"rot": 360.0 * f, "stance": 2})
		await wait(1)
	a.set_pose("plunge", {"echo": 3})
	a.glint = 1.0
	while a.position.y < GROUND:
		a.position.y = move_toward(a.position.y, GROUND, 9.0)
		await wait(1)
	_arc(a, -120, 85, 18, Color.WHITE)
	fx.append({"type": "cut", "p": d.position + Vector2(0, -18), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	await wait(14)
	# backflip out of reach
	var bx := a.position.x
	var btx := clampf(d.position.x - dir * (_reach(a, d) + 16.0), 20.0, W - 20.0)
	for i in 10:
		var f := float(i + 1) / 10.0
		a.position.x = lerpf(bx, btx, f)
		a.position.y = GROUND - sin(f * PI) * 18.0
		a.set_pose("jump", {"rot": -360.0 * f})
		await wait(1)
	a.position.y = GROUND
	a.set_pose("crouch_low")
	await wait(8)
	a.set_pose("ready")
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Jester close critical: a spinning pirouette of cuts, a vault into a
## handstand on the foe's head, a spring up into a double somersault that
## ends knives-first, and a deep bow in a shower of confetti.
func anim_grand_finale(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	# pirouette: two spinning cuts
	for k in 2:
		for i in 6:
			a.facing = -dir if i % 2 == 0 else dir
			a.set_pose("slash", {"echo": 2, "lean": 6})
			await wait(1)
		a.facing = dir
		a.set_pose("slash" if k == 0 else "slash_up", {"echo": 3})
		_arc(a, -110 if k == 0 else 80, 75 if k == 0 else -90, 16, Color.WHITE)
		_light_hit(a, d)
		await wait(6)
	# vault into a handstand on the foe's head, legs split
	var x0 := a.position.x
	var top := GROUND - (46.0 if d.mounted else 34.0)
	for i in 12:
		var f := float(i + 1) / 12.0
		a.position.x = lerpf(x0, d.position.x, f)
		a.position.y = lerpf(GROUND, top, f) - sin(f * PI) * 14.0
		a.set_pose("jump", {"rot": 180.0 * f, "arm": -90, "sword": -90, "stance": 2.0 + 8.0 * f})
		await wait(1)
	d.flash = 0.4
	d.set_pose("hurt")
	shake = 1.0
	_text_pop("HUP!", d.position + Vector2(-dir * 24 - 8, -44), Color(1, 0.9, 0.4))
	for i in 3:
		a.set_pose("jump", {"rot": 180.0, "arm": -90, "sword": -90, "stance": 10.0 - i, "lean": 0})
		await wait(5)
	# spring up into a double somersault
	a.glint = 1.0
	var y0 := a.position.y
	for i in 20:
		var f := float(i + 1) / 20.0
		a.position.y = y0 - sin(f * PI * 0.5) * 34.0
		a.set_pose("jump", {"rot": 180.0 + 540.0 * f, "stance": 2})
		await wait(1)
	a.set_pose("plunge", {"echo": 3})
	var lx := clampf(d.position.x - dir * (_reach(a, d) + 8.0), 20.0, W - 20.0)
	var sx := a.position.x
	var sy := a.position.y
	for i in 8:
		var f := float(i + 1) / 8.0
		a.position.x = lerpf(sx, lx, f)
		a.position.y = lerpf(sy, GROUND, f * f)
		await wait(1)
	a.position.y = GROUND
	_arc(a, -120, 85, 18, Color.WHITE)
	fx.append({"type": "cut", "p": d.position + Vector2(0, -18), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	await wait(14)
	# take a bow
	a.set_pose("ready", {"lean": 38, "crouch": 4, "arm": 120, "sword": 160, "stance": 7})
	_confetti(a.position + Vector2(0, -36), 30)
	await wait(8)
	_confetti(a.position + Vector2(-dir * 14, -32), 22)
	await wait(36)
	a.set_pose("ready")
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Pirate far critical: a rope drops from the rigging; he leaps for it and
## swings across the field, boots first into the foe, lets go and comes down
## with the saber.
func anim_boarding_swing(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var ax := (a.position.x + d.position.x) * 0.5
	var h := absf(a.position.x - ax)
	var rl := maxf(80.0, h / sin(deg_to_rad(40.0)))
	var anchor := Vector2(ax, GROUND - 6.0 - rl)
	var rope := {"type": "rope", "a": anchor, "f": a, "drop": 0.0, "life": 1.0, "age": 0.0}
	fx.append(rope)
	a.set_pose("ready", {"arm": -40, "sword": -60})
	for i in 10:
		rope["drop"] = float(i + 1) / 10.0
		await wait(1)
	_text_pop("ARR!", a.position + Vector2(-10, -50), Color(1, 0.85, 0.4))
	await wait(10)
	# leap up onto the rope
	var phi0 := asin(clampf((a.position.x - ax) / rl, -1.0, 1.0))
	var start := anchor + Vector2(sin(phi0), cos(phi0)) * rl
	var p0 := a.position
	for i in 8:
		var f := float(i + 1) / 8.0
		a.position = p0.lerp(start, f) - Vector2(0, sin(f * PI) * 6.0)
		a.set_pose("jump", {"rope": true, "arm": 150, "sword": 170})
		await wait(1)
	# the swing: fastest at the bottom, slowing as he climbs toward the foe
	var tx := d.position.x - dir * 15.0
	var u := 0.0
	var phi := phi0
	while (anchor.x + sin(phi) * rl - tx) * dir < 0.0 and u < 1.0:
		u += 1.0 / 30.0
		phi = phi0 * cos(PI * u)
		a.position = anchor + Vector2(sin(phi), cos(phi)) * rl
		a.set_pose("jump", {"rope": true, "arm": 150, "sword": 170, "stance": 7, "rot": rad_to_deg(-phi) * dir})
		if absf(phi) < 0.08:
			_dust(Vector2(a.position.x, GROUND))
		await wait(1)
	# boots first into the foe
	a.set_pose("plunge", {"rope": true, "stance": 12, "lean": -20, "rot": rad_to_deg(-phi) * dir})
	_light_hit(a, d)
	d.set_pose("hurt")
	_text_pop("THUD", d.position + Vector2(-10, -46))
	await wait(6)
	# let go and come down with the saber
	rope["end"] = a.position + Vector2(a.facing * 1.0, -35.0)
	var rp := a.position
	var lx := clampf(d.position.x - dir * (_reach(a, d) - 4.0), 20.0, W - 20.0)
	a.set_pose("windup")
	a.glint = 1.0
	for i in 10:
		var f := float(i + 1) / 10.0
		a.position = Vector2(lerpf(rp.x, lx, f), lerpf(rp.y, GROUND, f * f) - sin(f * PI) * 8.0)
		rope["drop"] = 1.0 - f * 0.6
		await wait(1)
	a.position.y = GROUND
	a.set_pose("slash", {"echo": 3})
	_arc(a, -115, 75, 22, Color.WHITE)
	fx.append({"type": "cut", "p": d.position + Vector2(0, -18), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	for i in 6:
		rope["drop"] = 0.4 * (1.0 - float(i + 1) / 6.0)
		await wait(1)
	rope["life"] = 0.0
	await wait(10)
	a.set_pose("crit_ready")
	await wait(14)
	a.set_pose("ready")
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Pirate close critical: a whistle, and the parrot flies off his shoulder
## into the foe's face, pecking; while the foe flails at it, the saber cuts
## twice and then once more, hard. The parrot comes home.
func anim_parrot_ambush(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready", {"lean": -6})
	_text_pop("SQUAWK!", a.position + Vector2(-dir * 12 - 14, -52), Color(0.5, 1, 0.55))
	a.parrot_away = true
	var pr := {"type": "parrot", "p": a.position + Vector2(-dir * 5.0, -31.0), "facing": dir, "pal": a.pal, "life": 1.0, "age": 0.0}
	fx.append(pr)
	var p0: Vector2 = pr["p"]
	var tgt := d.position + Vector2(-dir * 3.0, -40.0)
	for i in 18:
		var f := float(i + 1) / 18.0
		pr["p"] = p0.lerp(tgt, f) - Vector2(0, sin(f * PI) * 18.0)
		await wait(1)
	# pecking at the face
	for k in 3:
		pr["p"] = tgt + Vector2(dir * 2.0, 7.0)
		_light_hit(a, d)
		d.set_pose("hurt")
		for j in 4:
			fx.append({"type": "spark", "p": tgt + Vector2(0, 6), "v": Vector2(rng.randf_range(-60, 60), rng.randf_range(-70, 10)),
				"col": Color(0.2, 0.75, 0.3) if j % 2 == 0 else Color(0.9, 0.2, 0.2), "life": 1.0, "age": 0.0})
		await wait(4)
		pr["p"] = tgt + Vector2(-dir * 4.0, -3.0)
		await wait(6)
	# the parrot circles the foe's head while the saber goes to work
	pr["orbit"] = d.position + Vector2(0, -42.0)
	d.set_pose("ready", {"arm": -100, "sword": -120, "lean": -14})
	a.set_pose("windup")
	await wait(8)
	a.set_pose("slash", {"echo": 2})
	_arc(a, -110, 70, 21, Color.WHITE)
	_light_hit(a, d)
	await wait(6)
	a.set_pose("lowwind")
	await wait(5)
	a.set_pose("slash_up", {"echo": 2})
	_arc(a, 80, -90, 21, Color.WHITE)
	_light_hit(a, d)
	await wait(8)
	a.set_pose("windup", {"lean": -14})
	a.glint = 1.0
	await wait(10)
	a.set_pose("slash", {"echo": 3})
	_arc(a, -120, 80, 24, Color.WHITE)
	fx.append({"type": "cut", "p": d.position + Vector2(0, -18), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	await wait(14)
	# the parrot flies home
	pr.erase("orbit")
	var q0: Vector2 = pr["p"]
	pr["facing"] = -dir
	for i in 14:
		var f := float(i + 1) / 14.0
		var home := a.position + Vector2(-dir * 5.0, -31.0)
		pr["p"] = q0.lerp(home, f) - Vector2(0, sin(f * PI) * 14.0)
		await wait(1)
	pr["life"] = 0.0
	a.parrot_away = false
	a.set_pose("crit_ready")
	_text_pop("ARR!", a.position + Vector2(-10, -50), Color(1, 0.85, 0.4))
	await wait(16)
	a.set_pose("ready")
	a.stance = "low"
	await _tween_dim(0.0, 12)


## A spell orb from the caster's tome that arcs onto the foe and stings.
func _mage_orb(a: Fighter, d: Fighter, col: Color) -> void:
	var from := a.position + Vector2(a.facing * 12, -40 if a.mounted else -26)
	var to := d.position + Vector2(0, -18)
	var mid := (from + to) * 0.5 + Vector2(0, -rng.randf_range(24, 40))
	fx.append({"type": "orb", "a": from, "b": mid, "c": to, "dur": 0.3, "big": false, "col": col, "life": 1.0, "age": 0.0})
	await wait(18)
	_light_hit(a, d)
	for i in 6:
		fx.append({"type": "spark", "p": to, "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(40, 100),
			"col": col, "life": 1.0, "age": 0.0})


## The spell a mage knight casts next (and its tome's name on the panel).
func _next_spell(a: Fighter) -> String:
	var spell: String = a.spells[a.spell_i % a.spells.size()]
	a.spell_i += 1
	a.weapon = spell.to_upper() + " TOME"
	return spell


## Mage knight far critical: the horse rears as the tome opens; a gallop
## toward the foe with three orbs flung from the saddle, then the horse
## pulls up rearing and the full spell comes down on the foe.
func anim_arcane_cavalcade(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var spell := _next_spell(a)
	var col: Color = SPELL_COLORS[spell]
	await _rear(a, 8, 4)
	a.set_pose("cast_up", {"rear": -38.0})
	fx.append({"type": "circle", "p": a.position, "col": col, "life": 1.0, "age": 0.0})
	a.glint = 1.0
	await wait(12)
	for i in 5:
		a.set_pose("cast", {"rear": -38.0 + (i + 1) * 7.6})
		await wait(1)
	a.trail = true
	var target_x := d.position.x - dir * 72.0
	var bolts := 0
	var k := 0
	while (target_x - a.position.x) * dir > 0.5:
		var x0 := a.position.x
		a.position.x = move_toward(a.position.x, target_x, 5.0)
		a.set_pose("cast", {"gallop": true})
		_streak_fx(Vector2((x0 + a.position.x) * 0.5, GROUND - 24), 12.0)
		k += 1
		if k % 5 == 0 and bolts < 3:
			bolts += 1
			_mage_orb(a, d, col)
		await wait(1)
	a.trail = false
	while bolts < 3:
		bolts += 1
		a.set_pose("cast", {"gallop": true})
		_mage_orb(a, d, col)
		await wait(6)
	# pull up rearing, and the full spell
	await _rear(a, 6, 2)
	a.set_pose("cast_up", {"rear": -38.0})
	fx.append({"type": "circle", "p": d.position, "col": col, "life": 1.0, "age": 0.0})
	await wait(14)
	match spell:
		"fire":
			await _spell_fire(d.position, true)
		"thunder":
			await _spell_thunder(d.position, true)
		"wind":
			await _spell_wind(d.position, dir, true)
		_:
			await _spell_hex(a.position + Vector2(dir * 12, -40), d.position, true)
	impact(a, d, true)
	for i in 5:
		a.set_pose("cast", {"rear": -38.0 + (i + 1) * 7.6})
		await wait(1)
	shake = maxf(shake, 2.0)
	_dust(a.position + Vector2(dir * 12, 0))
	await wait(16)
	a.set_pose("ready")
	await wait(4)


## Mage knight close critical: the horse rears high, a ring of sigil-orbs
## rises around the foe and converges on them, and as the hooves come down
## pillars of light burst up around the foe.
func anim_starfall_ring(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var spell := _next_spell(a)
	var col: Color = SPELL_COLORS[spell]
	await _rear(a, 10, 4)
	a.set_pose("cast_up", {"rear": -38.0})
	a.glint = 1.0
	fx.append({"type": "circle", "p": a.position, "col": col, "life": 1.0, "age": 0.0})
	fx.append({"type": "circle", "p": d.position, "col": col, "life": 1.0, "age": 0.0})
	await wait(8)
	var c := d.position + Vector2(0, -18)
	for i in 6:
		var ang := i * TAU / 6.0
		var from := d.position + Vector2(cos(ang) * 18.0, sin(ang) * 4.0)
		var mid := c + Vector2(cos(ang) * 28.0, -32.0)
		fx.append({"type": "orb", "a": from, "b": mid, "c": c, "dur": 0.5, "big": true, "col": col, "life": 1.0, "age": 0.0})
		await wait(3)
	await wait(22)
	# hooves down: the burst
	for i in 5:
		a.set_pose("cast", {"rear": -38.0 + (i + 1) * 7.6})
		await wait(1)
	shake = 7.0
	flash = 0.8
	_dust(a.position + Vector2(dir * 14, 0))
	_dust(d.position)
	for i in 3:
		fx.append({"type": "pillar", "x": d.position.x + (i - 1) * 11.0, "life": 1.0, "age": 0.0})
	for i in 26:
		fx.append({"type": "spark", "p": c, "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(50, 140),
			"col": col, "life": 1.0, "age": 0.0})
	impact(a, d, true)
	await wait(22)
	a.set_pose("ready")
	await wait(4)


## Dragoon far critical: the drake coils and springs straight up out of
## sight; its shadow slides across to the foe, and drake and rider come
## plummeting down lance-first.
func anim_skyfall_lance(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	for i in 8:
		a.set_pose("thrust_wind", {"rear": -i * 1.5})
		await wait(1)
	await wait(6)
	_dust(a.position)
	_dust(a.position + Vector2(dir * 10, 0))
	shake = 3.0
	var x0 := a.position.x
	for i in 14:
		var f := float(i + 1) / 14.0
		a.position.y = lerpf(GROUND, -80.0, 1.0 - (1.0 - f) * (1.0 - f))
		a.set_pose("jump", {"tuck": true, "rear": -12.0})
		for k in 2:
			fx.append({"type": "spark", "p": a.position + Vector2(rng.randf_range(-14, 14), rng.randf_range(0, 10)),
				"v": Vector2(0, rng.randf_range(80, 160)), "col": Color(1, 1, 1), "life": 1.0, "age": 0.0})
		await wait(1)
	await wait(2)
	# only the shadow on the ground, gliding over to the foe, and a glint
	# high in the sky above it
	var tx := clampf(d.position.x - dir * 42.0, 20.0, W - 20.0)
	for i in 10:
		var f := float(i + 1) / 10.0
		a.position.x = lerpf(x0, tx, f * f * (3.0 - 2.0 * f))
		if i % 3 == 0:
			fx.append({"type": "spark", "p": Vector2(a.position.x, 34.0), "v": Vector2.ZERO, "col": Color(1, 1, 0.85), "life": 1.0, "age": 0.0})
		await wait(1)
	for i in 4:
		fx.append({"type": "spark", "p": Vector2(a.position.x + rng.randf_range(-2, 2), 34.0), "v": Vector2(0, 40), "col": Color(1, 1, 0.85), "life": 1.0, "age": 0.0})
		await wait(1)
	# the plunge
	a.set_pose("plunge", {"tuck": true, "rear": 16.0, "arm": 35, "sword": 48, "echo": 2})
	a.glint = 1.0
	while a.position.y < GROUND:
		a.position.y = move_toward(a.position.y, GROUND, 17.0)
		await wait(1)
	flash = 1.0
	impact(a, d, true)
	shake = 9.0
	for ox in [-16.0, 0.0, 16.0]:
		_dust(Vector2(a.position.x + ox, GROUND))
	_dust(d.position)
	await wait(18)
	# hop back out to lance reach
	var bx := a.position.x
	var btx := clampf(d.position.x - dir * _reach(a, d), 20.0, W - 20.0)
	for i in 10:
		var f := float(i + 1) / 10.0
		a.position.x = lerpf(bx, btx, f)
		a.position.y = GROUND - sin(f * PI) * 14.0
		a.set_pose("ready", {"tuck": true})
		await wait(1)
	a.position.y = GROUND
	_dust(a.position)
	a.set_pose("ready")
	await wait(10)
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Dragoon close critical: the drake breathes fire down the length of the
## lance, the rider stabs three times through the flames, then the drake
## lunges and the burning lance goes in deep.
func anim_wyrmfire_lance(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("thrust_wind", {"maw": 0.0, "rear": -10.0})
	await wait(8)
	a.glint = 1.0
	for i in 16:
		a.set_pose("thrust_wind", {"maw": 3.0, "rear": 2.0})
		var mouth := a.position + Vector2(dir * 22, -34)
		for k in 3:
			fx.append({"type": "ember", "p": mouth, "v": Vector2(dir * rng.randf_range(90, 170), rng.randf_range(-10, 40)),
				"r": rng.randf_range(2.0, 4.0), "life": 1.0, "age": 0.0})
		if i % 5 == 4:
			_light_hit(a, d)
		await wait(1)
	var hit := d.position + Vector2(-dir * 6, -22)
	for k in 3:
		a.set_pose("thrust", {"echo": 2, "maw": 1.0})
		for j in 6:
			fx.append({"type": "ember", "p": hit, "v": Vector2(dir * rng.randf_range(20, 80), -rng.randf_range(10, 70)),
				"r": rng.randf_range(1.8, 3.2), "life": 1.0, "age": 0.0})
		_light_hit(a, d)
		await wait(5)
		a.set_pose("thrust_wind", {"maw": 0.5})
		await wait(4)
	# the drake lunges, the lance driven home in a burst of fire
	a.set_pose("thrust_wind", {"rear": -14.0, "maw": 1.0})
	await wait(8)
	var x0 := a.position.x
	for i in 3:
		a.position.x += dir * 3.0
		a.set_pose("thrust", {"echo": 3, "rear": 6.0, "maw": 2.0})
		await wait(1)
	_spell_fire(d.position, true)
	impact(a, d, true)
	shake = 7.0
	await wait(22)
	for i in 6:
		a.position.x = lerpf(x0 + dir * 9.0, x0, float(i + 1) / 6.0)
		a.set_pose("ready")
		await wait(1)
	a.stance = "low"
	await _tween_dim(0.0, 12)


## A lightning bolt from the top of the screen down to a point.
func _bolt_to(p: Vector2) -> void:
	var pts := PackedVector2Array()
	var x := p.x + rng.randf_range(-8, 8)
	var y := -10.0
	while y < p.y - 8.0:
		pts.append(Vector2(x, y))
		y += rng.randf_range(10, 18)
		x += rng.randf_range(-7, 7)
	pts.append(p)
	fx.append({"type": "bolt", "pts": pts, "life": 1.0, "age": 0.0})


## Valkyrie far critical: the pegasus climbs high, she raises her sword and
## lightning strikes the blade; a crackling dive down onto the foe, and the
## storm comes down with the cut.
func anim_stormwing_dive(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var x0 := a.position.x
	for i in 16:
		var f := float(i + 1) / 16.0
		a.position.x = x0 - dir * 12.0 * f
		a.position.y = GROUND - 40.0 * (1.0 - pow(1.0 - f, 2.0))
		a.set_pose("crit_ready", {"gallop": true, "rot": -10.0 * f})
		await wait(1)
	await wait(6)
	for k in 2:
		_bolt_to(a.position + Vector2(dir * 4, -66))
		flash = 0.7
		shake = 2.5
		a.glint = 1.0
		await wait(6)
	for i in 10:
		fx.append({"type": "spark", "p": a.position + Vector2(dir * 4, -60), "v": Vector2.from_angle(rng.randf() * TAU) * 60.0,
			"col": Color(1, 1, 0.6), "life": 1.0, "age": 0.0})
	a.set_pose("windup", {"gallop": true})
	await wait(10)
	var sx := a.position.x
	var sy := a.position.y
	var tx := d.position.x - dir * (_reach(a, d) - 6.0)
	for i in 10:
		var f := float(i + 1) / 10.0
		var px := a.position
		a.position = Vector2(lerpf(sx, tx, f), lerpf(sy, GROUND, f * f))
		a.set_pose("windup", {"gallop": true, "rot": 22.0})
		_streak_fx((px + a.position) * 0.5 + Vector2(0, -26), 18.0)
		fx.append({"type": "spark", "p": a.position + Vector2(-dir * 4, -40), "v": Vector2(-dir * 60, rng.randf_range(-30, 30)),
			"col": Color(1, 1, 0.6), "life": 1.0, "age": 0.0})
		await wait(1)
	a.position.y = GROUND
	a.set_pose("slash", {"echo": 3})
	fx.append({"type": "arc", "c": a.position + Vector2(dir * 8, -32), "facing": dir, "from": -115.0, "to": 75.0,
		"r": 26.0, "col": Color(1, 1, 0.7), "life": 1.0, "age": 0.0})
	_spell_thunder(d.position, true)
	impact(a, d, true)
	shake = 8.0
	_dust(d.position)
	await wait(24)
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Valkyrie close critical: the wings beat and a gale of feathers staggers
## the foe; three cuts from the hover, a rising cut that lifts the foe off
## their feet, and the last blow lands under a beam of light.
func anim_winged_judgment(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var y0 := a.position.y
	for k in 3:
		a.set_pose("ready", {"gallop": true, "rear": -12.0})
		a.position.y = y0 - 6.0
		for j in 6:
			fx.append({"type": "spark", "p": a.position + Vector2(dir * 10, -30 + rng.randf_range(-10, 10)),
				"v": Vector2(dir * rng.randf_range(110, 190), rng.randf_range(-30, 30)), "col": Color(1, 0.98, 0.9), "life": 1.0, "age": 0.0})
		d.set_pose("hurt")
		_knock(d, _away(a, d), 2.0)
		await wait(5)
		a.position.y = y0 - 2.0
		await wait(4)
	var cuts := [["windup", "slash", -110.0, 70.0], ["lowwind", "slash_up", 80.0, -90.0], ["windup", "slash", -110.0, 70.0]]
	for c in cuts:
		a.set_pose(c[0], {"gallop": true})
		await wait(4)
		a.set_pose(c[1], {"gallop": true, "echo": 2})
		fx.append({"type": "arc", "c": a.position + Vector2(dir * 8, -30), "facing": dir, "from": c[2], "to": c[3],
			"r": 22.0, "col": Color.WHITE, "life": 1.0, "age": 0.0})
		_light_hit(a, d)
		await wait(5)
	# the rising cut lifts the foe; she rises with them
	a.set_pose("lowwind", {"gallop": true})
	await wait(6)
	a.set_pose("slash_up", {"gallop": true, "echo": 3})
	fx.append({"type": "arc", "c": a.position + Vector2(dir * 8, -30), "facing": dir, "from": 80.0, "to": -100.0,
		"r": 26.0, "col": Color(1, 1, 0.8), "life": 1.0, "age": 0.0})
	_light_hit(a, d)
	_toss_up(d, 30.0, 30)
	for i in 10:
		a.position.y = lerpf(y0, y0 - 26.0, float(i + 1) / 10.0)
		await wait(1)
	a.set_pose("windup", {"gallop": true})
	a.glint = 1.0
	await wait(4)
	# judgment
	fx.append({"type": "pillar", "x": d.position.x, "life": 1.0, "age": 0.0})
	a.set_pose("slash", {"gallop": true, "echo": 3})
	fx.append({"type": "arc", "c": a.position + Vector2(dir * 8, -30), "facing": dir, "from": -120.0, "to": 80.0,
		"r": 28.0, "col": Color(1, 1, 0.8), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	await wait(16)
	for i in 10:
		a.position.y = lerpf(y0 - 26.0, y0, float(i + 1) / 10.0)
		a.set_pose("ready", {"gallop": true})
		await wait(1)
	a.position.y = y0
	a.set_pose("ready")
	await wait(8)
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Sand whipped up around a point, blowing in a direction.
func _sand(p: Vector2, dir: int, n: int) -> void:
	for i in n:
		fx.append({"type": "spark", "p": p + Vector2(rng.randf_range(-16, 16), -rng.randf_range(0, 36)),
			"v": Vector2(dir * rng.randf_range(60, 160), rng.randf_range(-30, 20)),
			"col": Color(0.86, 0.72, 0.46) if i % 3 else Color(0.95, 0.86, 0.62), "life": 1.0, "age": 0.0})


## Camel warrior far critical: a sandstorm rises around the rider; the camel
## charges through it trailing mirages, two shamshir cuts, then the shield
## slams into the foe and the last cut follows.
func anim_desert_mirage(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready")
	for i in 16:
		_sand(a.position, dir if i % 2 == 0 else -dir, 5)
		if i % 4 == 0:
			_dust(a.position + Vector2(rng.randf_range(-14, 14), 0))
		await wait(1)
	a.trail = true
	var target_x := d.position.x - dir * _reach(a, d)
	while absf(target_x - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, target_x, 9.0)
		a.set_pose("windup", {"gallop": true})
		_sand(a.position, -dir, 4)
		await wait(1)
	a.set_pose("slash", {"echo": 2})
	fx.append({"type": "arc", "c": a.position + Vector2(dir * 10, -36), "facing": dir, "from": -110.0, "to": 70.0,
		"r": 24.0, "col": Color.WHITE, "life": 1.0, "age": 0.0})
	_light_hit(a, d)
	await wait(6)
	a.set_pose("slash_up", {"echo": 2})
	fx.append({"type": "arc", "c": a.position + Vector2(dir * 10, -36), "facing": dir, "from": 80.0, "to": -90.0,
		"r": 24.0, "col": Color.WHITE, "life": 1.0, "age": 0.0})
	_light_hit(a, d)
	await wait(6)
	a.trail = false
	a.set_pose("ready", {"bash": 1.0})
	_light_hit(a, d)
	_bonk(d)
	await wait(8)
	a.set_pose("windup", {"bash": 0.0})
	a.glint = 1.0
	await wait(6)
	a.set_pose("slash", {"echo": 3})
	fx.append({"type": "arc", "c": a.position + Vector2(dir * 10, -36), "facing": dir, "from": -125.0, "to": 80.0,
		"r": 28.0, "col": Color(1, 0.9, 0.6), "life": 1.0, "age": 0.0})
	fx.append({"type": "cut", "p": d.position + Vector2(0, -18), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	_sand(d.position, dir, 14)
	await wait(22)
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Camel warrior close critical: a shield bash that rings the foe's head,
## the camel spits in their face, then the shamshir draws a crescent moon
## upward and comes down through it.
func anim_crescent_moon(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready", {"bash": 0.0})
	await wait(4)
	a.set_pose("ready", {"bash": 1.0})
	_light_hit(a, d)
	_bonk(d)
	await wait(12)
	a.set_pose("ready", {"bash": 0.0})
	await wait(4)
	# the camel spits
	_text_pop("PTOO!", a.position + Vector2(dir * 30 - 10, -62), Color(0.75, 0.9, 1.0))
	var mouth := a.position + Vector2(dir * 36, -50)
	var face := d.position + Vector2(-dir * 2, -32)
	a.set_pose("ready", {"rear": 6.0})
	fx.append({"type": "orb", "a": mouth, "b": (mouth + face) * 0.5 + Vector2(0, -8), "c": face, "dur": 0.22,
		"big": true, "col": Color(0.82, 0.92, 0.8), "life": 1.0, "age": 0.0})
	await wait(14)
	a.set_pose("ready")
	for i in 12:
		fx.append({"type": "spark", "p": face, "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(30, 90),
			"col": Color(0.85, 0.95, 0.88), "life": 1.0, "age": 0.0})
	d.set_pose("hurt")
	d.flash = 0.3
	await wait(10)
	# the crescent
	a.set_pose("lowwind")
	await wait(8)
	a.set_pose("slash_up", {"echo": 3})
	fx.append({"type": "arc", "c": a.position + Vector2(dir * 10, -36), "facing": dir, "from": 100.0, "to": -110.0,
		"r": 34.0, "col": Color(1, 0.85, 0.4), "life": 1.0, "age": 0.0})
	_light_hit(a, d)
	await wait(8)
	a.set_pose("windup")
	a.glint = 1.0
	await wait(8)
	a.set_pose("slash", {"echo": 3})
	fx.append({"type": "arc", "c": a.position + Vector2(dir * 10, -36), "facing": dir, "from": -125.0, "to": 85.0,
		"r": 30.0, "col": Color(1, 0.9, 0.6), "life": 1.0, "age": 0.0})
	fx.append({"type": "cut", "p": d.position + Vector2(0, -18), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	await wait(22)
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Musket muzzle: flash, sparks and a rolling cloud of gunsmoke.
func _muzzle_blast(p: Vector2, dir: int, big: bool) -> void:
	sfx("gun", 0.85 if big else 1.0, 2.0 if big else 0.0)
	flash = 0.9 if big else 0.5
	shake = maxf(shake, 3.5 if big else 2.0)
	for i in (12 if big else 7):
		fx.append({"type": "spark", "p": p, "v": Vector2(dir * rng.randf_range(60, 180), rng.randf_range(-40, 40)),
			"col": Color(1, rng.randf_range(0.5, 0.9), 0.2), "life": 1.0, "age": 0.0})
	for i in (6 if big else 3):
		fx.append({"type": "puff", "p": p + Vector2(dir * rng.randf_range(0, 10), rng.randf_range(-3, 3)),
			"v": Vector2(dir * rng.randf_range(10, 50), -rng.randf_range(4, 18)), "r": rng.randf_range(2.5, 4.5),
			"life": 1.0, "age": 0.0})


## The janissary's ranged attack: shoulder the musket, the match glows, fire.
func _musket_shot(a: Fighter, d: Fighter, outcome: String) -> void:
	var dir := a.facing
	a.set_pose("ready", {"musket": true, "arm": 0, "sword": 0, "lean": 0, "match": true})
	await wait(14)
	var muzzle := a.position + Vector2(dir * 28, -22)
	_muzzle_blast(muzzle, dir, outcome == "crit")
	a.position.x -= dir * 2.0
	if outcome == "miss":
		_dodge(d, _away(a, d))
		await wait(4)
	else:
		var hit_x := d.position.x - dir * 6.0
		fx.append({"type": "streak", "p": Vector2((muzzle.x + hit_x) * 0.5, muzzle.y), "len": absf(hit_x - muzzle.x), "life": 1.0, "age": 0.0})
		await wait(2)
		impact(a, d, outcome == "crit")
	await wait(16)
	a.position.x += dir * 2.0
	a.set_pose("ready")
	a.stance = "neutral"


## Janissary far critical: down on one knee, the musket levelled, the slow
## match fizzing; a thunderous shot that leaves a wall of smoke, and the
## janissary charges out of the smoke, yatagan first.
func anim_thunder_volley(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready", {"musket": true, "arm": 0, "sword": 0, "lean": 4, "crouch": 8, "stance": 10, "match": true})
	await wait(8)
	for i in 14:
		if i % 2 == 0:
			fx.append({"type": "spark", "p": a.position + Vector2(dir * 4, -14), "v": Vector2(rng.randf_range(-20, 20), -rng.randf_range(20, 50)),
				"col": Color(1, 0.7, 0.2), "life": 1.0, "age": 0.0})
		await wait(1)
	var muzzle := a.position + Vector2(dir * 28, -16)
	_muzzle_blast(muzzle, dir, true)
	_text_pop("BOOM!", muzzle + Vector2(dir * 6 - 10, -20), Color(1, 0.8, 0.4))
	for i in 4:
		fx.append({"type": "puff", "p": muzzle + Vector2(dir * (8 + i * 8), rng.randf_range(-4, 2)),
			"v": Vector2(dir * 10, -6), "r": 5.0, "life": 1.0, "age": 0.0})
	var hit_x := d.position.x - dir * 6.0
	fx.append({"type": "streak", "p": Vector2((muzzle.x + hit_x) * 0.5, muzzle.y - 4), "len": absf(hit_x - muzzle.x), "life": 1.0, "age": 0.0})
	for i in 3:
		a.position.x -= dir * 2.0
		await wait(1)
	_light_hit(a, d)
	_knock(d, _away(a, d), 6.0)
	await wait(18)
	# up, the musket back over the shoulder, yatagan out: through the smoke
	a.set_pose("crit_dash")
	await wait(6)
	a.trail = true
	var tx := d.position.x - dir * _reach(a, d)
	while absf(tx - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, tx, 8.0)
		a.set_pose("crit_dash")
		if rng.randf() < 0.5:
			fx.append({"type": "puff", "p": a.position + Vector2(rng.randf_range(-6, 6), -rng.randf_range(8, 26)),
				"v": Vector2(-dir * 20, -4), "r": 3.0, "life": 0.7, "age": 0.0})
		await wait(1)
	a.trail = false
	a.set_pose("windup")
	await wait(4)
	a.set_pose("slash", {"echo": 2})
	_arc(a, -110, 70, 20, Color.WHITE)
	_light_hit(a, d)
	await wait(6)
	a.set_pose("slash_up", {"echo": 3})
	_arc(a, 85, -95, 22, Color(1, 0.95, 0.8))
	fx.append({"type": "cut", "p": d.position + Vector2(0, -18), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	await wait(24)
	a.stance = "high"
	await _tween_dim(0.0, 12)


## Janissary close critical: a butt-stroke with the musket, two quick yatagan
## cuts, then a step back and the musket goes off point-blank.
func anim_point_blank(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("windup", {"musket": true, "butt": true, "arm": -30, "sword": -40})
	await wait(8)
	a.set_pose("slash", {"musket": true, "butt": true, "arm": 30, "sword": 20})
	_light_hit(a, d)
	_text_pop("THWACK", d.position + Vector2(-14, -46), Color(1, 0.9, 0.5))
	_knock(d, _away(a, d), 4.0)
	await wait(10)
	a.set_pose("windup")
	await wait(4)
	a.set_pose("slash", {"echo": 2})
	_arc(a, -110, 70, 20, Color.WHITE)
	_light_hit(a, d)
	await wait(6)
	a.set_pose("lowwind")
	await wait(3)
	a.set_pose("slash_up", {"echo": 2})
	_arc(a, 80, -90, 20, Color.WHITE)
	_light_hit(a, d)
	await wait(6)
	# step back, level the musket at the foe
	for i in 4:
		a.position.x -= dir * 1.5
		a.set_pose("ready", {"musket": true, "arm": 0, "sword": 0, "lean": 0, "match": true})
		await wait(1)
	a.glint = 1.0
	await wait(12)
	var muzzle := a.position + Vector2(dir * 28, -22)
	_muzzle_blast(muzzle, dir, true)
	_text_pop("BOOM!", muzzle + Vector2(-8, -22), Color(1, 0.8, 0.4))
	for i in 5:
		fx.append({"type": "puff", "p": d.position + Vector2(rng.randf_range(-10, 10), -rng.randf_range(8, 30)),
			"v": Vector2(dir * rng.randf_range(5, 25), -rng.randf_range(4, 14)), "r": 5.0, "life": 1.0, "age": 0.0})
	impact(a, d, true)
	shake = 7.0
	for i in 3:
		a.position.x -= dir * 2.0
		await wait(1)
	await wait(24)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Musketeer far critical: he plants a forked rest, lays the musket in it and
## fires; leaving the musket in the fork, he draws the rapier, salutes, and
## fences his way in: advance, advance, and a flurry of thrusts.
func anim_volley_advance(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var rest := {"type": "rest", "x": a.position.x + dir * 15.0, "facing": dir, "h": 0.0, "musket": false, "life": 1.0, "age": 0.0}
	fx.append(rest)
	a.set_pose("ready", {"musket": true, "arm": 50, "sword": -70, "lean": 0})
	for i in 6:
		rest["h"] = float(i + 1) / 6.0
		await wait(1)
	_dust(Vector2(rest["x"], GROUND))
	await wait(6)
	a.set_pose("ready", {"musket": true, "arm": 0, "sword": 0, "lean": 2, "match": true})
	await wait(16)
	var muzzle := a.position + Vector2(dir * 28, -22)
	_muzzle_blast(muzzle, dir, true)
	_text_pop("BOOM!", muzzle + Vector2(dir * 4 - 10, -20), Color(1, 0.8, 0.4))
	var hit_x := d.position.x - dir * 6.0
	fx.append({"type": "streak", "p": Vector2((muzzle.x + hit_x) * 0.5, muzzle.y), "len": absf(hit_x - muzzle.x), "life": 1.0, "age": 0.0})
	for i in 2:
		a.position.x -= dir * 1.5
		await wait(1)
	_light_hit(a, d)
	_knock(d, _away(a, d), 4.0)
	await wait(14)
	# the musket stays in the fork; the rapier comes out with a salute
	rest["musket"] = true
	a.musket_away = true
	a.set_pose("crit_ready")
	a.glint = 1.0
	await wait(12)
	a.set_pose("ready")
	await wait(4)
	# advance, advance...
	var tx := d.position.x - dir * (_reach(a, d) + 2.0)
	var x0 := a.position.x
	var steps := 3
	for k in steps:
		var sx2 := a.position.x
		var ex := lerpf(x0, tx, float(k + 1) / steps)
		for i in 5:
			var f := float(i + 1) / 5.0
			a.position.x = lerpf(sx2, ex, f)
			a.position.y = GROUND - sin(f * PI) * 3.0
			a.set_pose("ready", {"stance": 6.0 + 5.0 * f})
			await wait(1)
		a.position.y = GROUND
		_dust(a.position + Vector2(dir * 6, 0))
		await wait(3)
	# ...and the flurry
	for k in 3:
		a.set_pose("thrust_wind")
		await wait(3)
		a.set_pose("thrust", {"echo": 2})
		fx.append({"type": "streak", "p": a.position + Vector2(dir * 24, -21 + (k - 1) * 3), "len": 22.0, "life": 1.0, "age": 0.0})
		if k < 2:
			_light_hit(a, d)
		await wait(4)
	fx.append({"type": "cut", "p": d.position + Vector2(0, -20), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	await wait(24)
	rest["life"] = 0.0
	a.musket_away = false
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Musketeer close critical: the cape whirls off his shoulders over the foe's
## head; while they fight free of it, a riposte flurry, a beat on their blade,
## and the finishing thrust. Then a bow with the hat swept off.
func anim_cape_riposte(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("windup")
	await wait(6)
	a.cape = false
	var cl := {"type": "cloth", "p": a.position + Vector2(-dir * 2, -24), "col": a.pal["coat"], "life": 1.0, "age": 0.0}
	fx.append(cl)
	var c0: Vector2 = cl["p"]
	var c1 := d.position + Vector2(0, -34)
	a.set_pose("slash", {"noweapon": false})
	for i in 10:
		var f := float(i + 1) / 10.0
		cl["p"] = c0.lerp(c1, f) - Vector2(0, sin(f * PI) * 12.0)
		await wait(1)
	d.set_pose("ready", {"arm": -100, "sword": -120, "lean": -10})
	d.flash = 0.3
	for k in 3:
		a.set_pose("thrust_wind")
		await wait(3)
		a.set_pose("thrust", {"echo": 2})
		_light_hit(a, d)
		cl["p"] = c1 + Vector2(rng.randf_range(-2, 2), rng.randf_range(-1, 1))
		await wait(4)
	# the beat: rapier knocks the foe's blade aside in a spray of sparks
	a.set_pose("slash_up", {"echo": 1})
	for i in 10:
		fx.append({"type": "spark", "p": d.position + Vector2(-dir * 8, -24), "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(50, 120),
			"col": Color(1, 1, 0.8), "life": 1.0, "age": 0.0})
	shake = 2.0
	await wait(8)
	# the cape slides off; the finishing thrust
	cl["fall"] = true
	cl["v"] = Vector2(dir * 20, 0)
	a.set_pose("thrust_wind")
	a.glint = 1.0
	await wait(8)
	a.set_pose("thrust", {"echo": 3})
	fx.append({"type": "streak", "p": a.position + Vector2(dir * 26, -21), "len": 28.0, "life": 1.0, "age": 0.0})
	fx.append({"type": "cut", "p": d.position + Vector2(0, -20), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	await wait(16)
	# a bow, hat in hand
	a.set_pose("ready", {"doff": true, "lean": 26, "crouch": 3, "arm": 120, "sword": 150})
	await wait(30)
	a.set_pose("ready")
	cl["life"] = 0.0
	a.cape = true
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Night lady far critical: night falls and a crescent moon rises; bats burst
## from behind her and swarm the foe; her whip snakes out and wraps round them,
## she hauls them in stumbling, and a last crack sends them flying.
func anim_moonlit_lash(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var moon: Dictionary = await _nightfall()
	# the bats: out from behind her skirts, a fluttering stream at the foe
	a.set_pose("crit_ready", {"lash": 0.7, "wang": -95.0, "kiss": true, "blow": 1.0})
	var bats := []
	for i in 8:
		var b := {"type": "bat", "p": a.position + Vector2(-dir * 4, -16), "flap": rng.randf() * TAU, "life": 1.0, "age": 0.0}
		bats.append(b)
		fx.append(b)
	var src := a.position + Vector2(-dir * 4, -16)
	var dst := d.position + Vector2(-dir * 2, -22)
	for fr in 40:
		for i in bats.size():
			var f := clampf((fr - i * 2.5) / 22.0, 0.0, 1.0)
			var b: Dictionary = bats[i]
			var wob := sin(f * PI * 3.0 + i) * (6.0 + i)
			if f >= 1.0:
				# swirl past the foe and away into the night sky
				b["p"] += Vector2(dir * 1.5, -2.6)
			else:
				b["p"] = src.lerp(dst, f) + Vector2(0, -sin(f * PI) * (16.0 + i * 3.0) + wob)
		if fr in [14, 20, 26]:
			_light_hit(a, d)
			d.set_pose("hurt")
		await wait(1)
	for b in bats:
		b["life"] = 0.0
	d.set_pose("ready")
	# the lash: whip coils back, snakes out and wraps round the foe
	a.set_pose("windup")
	await wait(8)
	for i in 4:
		a.set_pose("slash", {"lash": 0.4 + 0.15 * i, "wlen": 34.0 + i * 12.0, "echo": 1})
		await wait(1)
	a.set_pose("slash", {"wrap": _wrap_pt(a, d)})
	_text_pop("CRACK!", d.position + Vector2(-12, -48), Color(1, 0.6, 0.8))
	_light_hit(a, d)
	await wait(10)
	# haul them in: she leans back on the whip and they stumble toward her
	var x0 := d.position.x
	var x1 := a.position.x + dir * 54.0
	for i in 16:
		var f := float(i + 1) / 16.0
		d.position.x = lerpf(x0, x1, 1.0 - pow(1.0 - f, 2.0))
		d.set_pose("hurt", {"lean": 18})
		a.set_pose("ready", {"lean": -18, "stance": 10, "arm": 150, "sword": 170, "wrap": _wrap_pt(a, d)})
		if i % 4 == 0:
			_dust(d.position)
		await wait(1)
	# let go, wind up overhead, and the finishing crack
	a.set_pose("crit_ready", {"lash": 0.7, "wang": -95.0})
	d.set_pose("ready")
	await wait(6)
	a.set_pose("windup")
	a.glint = 1.0
	await wait(6)
	for i in 3:
		a.set_pose("slash", {"lash": 0.45 + 0.18 * i, "echo": 2})
		await wait(1)
	a.set_pose("slash", {"lash": 1.0, "crack": true, "echo": 3})
	await wait(1)
	_sparks(_whip_tip(a), dir, 8)
	impact(a, d, true)
	await wait(4)
	a.set_pose("slash", {"lash": 0.85})
	await wait(22)
	a.set_pose("ready")
	await _nightlift(moon)
	a.stance = "neutral"


## Night lady close critical: the whip wraps round the foe and with a pull she
## twirls them like a dance partner; dizzy, they get a blown kiss, a rose that
## bursts into petals, and a last crack of the whip.
func anim_midnight_waltz(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var moon: Dictionary = await _nightfall()
	# a quick flick: the whip wraps round them
	a.set_pose("lowwind")
	await wait(6)
	for i in 2:
		a.set_pose("slash_up", {"lash": 0.5 + 0.25 * i})
		await wait(1)
	a.set_pose("slash_up", {"wrap": _wrap_pt(a, d)})
	_light_hit(a, d)
	await wait(8)
	# the twirl: a pull, and the foe spins round and round, unwinding
	var big := d.mounted or d.bear or d.wolf or d.dragon or d.elephant
	var dface := d.facing
	for i in 18:
		a.set_pose("ready", {"lean": -14, "stance": 9, "arm": 140 - i * 4, "sword": 160, "wrap": _wrap_pt(a, d)})
		if not big and i % 3 == 0:
			d.facing = -d.facing
			_rose_petals(d.position + Vector2(0, -20), 2)
		elif big:
			d.position.x += (1.5 if i % 2 == 0 else -1.5)
		d.set_pose("hurt", {"lean": 4, "hair": 6})
		await wait(1)
	d.facing = dface
	a.set_pose("ready", {"lash": 0.0})
	fx.append({"type": "dizzy", "f": d, "dy": -46.0 if d.mounted else -36.0, "life": 1.0, "age": 0.0})
	d.set_pose("ready", {"lean": -6})
	# step back and blow a kiss: a rose flies from her fingers
	var bx0 := a.position.x
	for i in 8:
		a.position.x = lerpf(bx0, bx0 - dir * 12.0, float(i + 1) / 8.0)
		a.set_pose("ready", {"kiss": true, "blow": 0.0})
		await wait(1)
	await wait(8)
	a.set_pose("ready", {"kiss": true, "blow": 1.0, "lean": 18})
	var rose := {"type": "rose", "p": a.position + Vector2(dir * 10, -22), "spin": 0.0, "life": 1.0, "age": 0.0}
	fx.append(rose)
	var r0: Vector2 = rose["p"]
	var r1 := d.position + Vector2(-dir * 2, -22)
	for i in 12:
		var f := float(i + 1) / 12.0
		rose["p"] = r0.lerp(r1, f) - Vector2(0, sin(f * PI) * 8.0)
		rose["spin"] = f * TAU * 2.0
		await wait(1)
	rose["life"] = 0.0
	_rose_petals(r1, 16)
	_light_hit(a, d)
	d.set_pose("hurt")
	await wait(10)
	# the finishing crack
	a.set_pose("windup")
	a.glint = 1.0
	await wait(8)
	for i in 3:
		a.set_pose("slash", {"lash": 0.45 + 0.18 * i, "echo": 2})
		await wait(1)
	a.set_pose("slash", {"lash": 1.0, "crack": true, "echo": 3})
	await wait(1)
	_sparks(_whip_tip(a), dir, 8)
	_rose_petals(d.position + Vector2(0, -24), 10)
	impact(a, d, true)
	await wait(4)
	a.set_pose("slash", {"lash": 0.85})
	await wait(24)
	a.set_pose("ready")
	await _nightlift(moon)
	a.stance = "neutral"


## Lizardfolk far critical: a hiss and a flick of the tongue, then she drops
## to all fours and scuttles across the field, leaps jaws-first onto the foe
## and clamps on in a death roll before letting go with a final bite.
func anim_swamp_rush(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready", {"tongue": true, "jaw": 0.35, "tail": 0.6})
	_text_pop("HSSSS!", a.position + Vector2(-14, -48), Color(0.6, 1.0, 0.5))
	await wait(18)
	# scuttle on all fours, body wriggling, tail swinging
	var tx := d.position.x - dir * (_reach(a, d) + 10.0)
	var k := 0
	while absf(tx - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, tx, 9.0)
		a.set_pose("charge", {"lean": 72, "crouch": 8, "stance": 6 if k % 2 == 0 else 13, "arm": 95 if k % 2 == 0 else 70,
			"sword": 100, "rot": 3.0 if k % 2 == 0 else -3.0, "tail": 0.4, "jaw": 0.3})
		if k % 2 == 0:
			_dust(a.position + Vector2(-dir * 4, 0))
		k += 1
		await wait(1)
	# the leap, jaws wide
	var x0 := a.position.x
	var x1 := d.position.x - dir * (_reach(a, d) - 6.0)
	for i in 9:
		var f := float(i + 1) / 9.0
		a.position.x = lerpf(x0, x1, f)
		a.position.y = GROUND - sin(f * PI) * 16.0
		a.set_pose("slash", {"jaw": 1.0, "tail": 0.8})
		await wait(1)
	a.position.y = GROUND
	a.set_pose("slash", {"jaw": 0.0, "tail": 0.5})
	_bite_fx(d)
	_light_hit(a, d)
	await wait(6)
	# the death roll: clamped on, both spin over
	var spin := not _hefty(d)
	for r in 2:
		for i in 10:
			var ang := float(i + 1) / 10.0 * 360.0
			a.set_pose("slash", {"jaw": 0.0, "rot": ang * dir, "tail": 1.0})
			if spin:
				d.set_pose("hurt", {"rot": ang * dir})
			else:
				d.position.x += 1.5 if i % 2 == 0 else -1.5
			if i % 3 == 0:
				fx.append({"type": "spark", "p": d.position + Vector2(rng.randf_range(-10, 10), -2), "v": Vector2(rng.randf_range(-60, 60), -rng.randf_range(40, 110)),
					"col": Color(0.55, 0.45, 0.3), "life": 1.0, "age": 0.0})
			await wait(1)
		_light_hit(a, d)
		shake = 3.0
	# let go with one last snap
	d.set_pose("hurt")
	a.set_pose("windup")
	a.glint = 1.0
	await wait(6)
	a.set_pose("slash", {"jaw": 1.0, "echo": 2})
	await wait(2)
	a.set_pose("slash", {"jaw": 0.0, "echo": 2})
	_bite_fx(d)
	impact(a, d, true)
	await wait(24)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Lizardfolk close critical: a venomous bite that turns the foe sickly green,
## a spin that brings the tail cracking round across them, and a last bite
## full of venom.
func anim_venom_fang(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready", {"tongue": true, "jaw": 0.35})
	await wait(12)
	# the venom bite
	a.set_pose("windup")
	await wait(5)
	a.set_pose("slash")
	await wait(2)
	a.set_pose("slash", {"jaw": 0.0})
	_bite_fx(d)
	_venom(d.position + Vector2(-dir * 4, -20), 10)
	_light_hit(a, d)
	d.modulate = Color(0.6, 1.0, 0.55)
	d.set_pose("hurt")
	await wait(14)
	# spin: the tail comes round and lashes across them
	for i in 3:
		a.facing = -a.facing
		a.set_pose("ready", {"tail": 0.6 + i * 0.2, "lean": 20})
		await wait(2)
	a.facing = -dir
	a.set_pose("slash", {"tail": 1.0, "lean": 30, "jaw": 0.2})
	_arc(a, -60, 90, 26, Color(0.7, 1.0, 0.6))
	_light_hit(a, d)
	shake = 3.0
	_knock(d, _away(a, d), 4.0)
	await wait(10)
	a.facing = dir
	a.set_pose("ready", {"tongue": true, "jaw": 0.3})
	await wait(8)
	# the last bite, dripping venom
	a.set_pose("windup")
	a.glint = 1.0
	await wait(6)
	a.set_pose("slash", {"jaw": 1.0, "echo": 2})
	if absf(d.position.x - a.position.x) > _reach(a, d):
		a.position.x += dir * 6.0
	await wait(2)
	a.set_pose("slash", {"jaw": 0.0, "echo": 2})
	_bite_fx(d)
	_venom(d.position + Vector2(-dir * 4, -20), 16)
	impact(a, d, true)
	for i in 20:
		d.modulate = Color(0.6, 1.0, 0.55).lerp(Color.WHITE, float(i + 1) / 20.0)
		await wait(1)
	d.modulate = Color.WHITE
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Goblin far critical: cackling, he lights a round bomb and lobs it; while the
## foe reels in the blast and the soot, he scurries in and hacks away in a
## frenzy, ending with a leaping two-handed chop.
func anim_bomb_and_bash(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	_text_pop("HEHEHE!", a.position + Vector2(-14, -40), Color(0.8, 1.0, 0.4))
	var bomb := {"type": "bomb", "p": a.position + Vector2(-dir * 6, -16), "spin": 0.0, "life": 1.0, "age": 0.0}
	fx.append(bomb)
	a.set_pose("windup")
	for i in 14:
		bomb["p"] = a.position + Vector2(-dir * 7, -24 + sin(i * 0.8) * 1.0)
		if i % 2 == 0:
			_fuse_spark(bomb)
		await wait(1)
	# the lob
	a.set_pose("slash", {"noweapon": false})
	var b0: Vector2 = bomb["p"]
	var b1 := d.position + Vector2(-dir * 4, -3)
	for i in 18:
		var f := float(i + 1) / 18.0
		bomb["p"] = b0.lerp(b1, f) - Vector2(0, sin(f * PI) * 40.0)
		bomb["spin"] = f * TAU * 2.0
		_fuse_spark(bomb)
		await wait(1)
	for i in 5:
		_fuse_spark(bomb)
		await wait(1)
	# BOOM
	bomb["life"] = 0.0
	sfx("boom")
	var bp: Vector2 = b1
	flash = 1.0
	shake = 6.0
	for i in 22:
		fx.append({"type": "spark", "p": bp, "v": Vector2.from_angle(rng.randf_range(-PI, 0)) * rng.randf_range(60, 200),
			"col": Color(1, rng.randf_range(0.4, 0.9), 0.15), "life": 1.0, "age": 0.0})
	for i in 6:
		fx.append({"type": "puff", "p": bp + Vector2(rng.randf_range(-10, 10), -rng.randf_range(0, 12)),
			"v": Vector2(rng.randf_range(-40, 40), -rng.randf_range(20, 50)), "r": rng.randf_range(2.5, 4.0),
			"life": 0.7, "age": 0.0})
	_text_pop("BOOM!", bp + Vector2(-12, -42), Color(1, 0.7, 0.3))
	_light_hit(a, d)
	d.modulate = Color(0.45, 0.42, 0.42)
	d.set_pose("hurt")
	await wait(14)
	# scurry in on quick little feet
	var tx := d.position.x - dir * _reach(a, d)
	var k := 0
	while absf(tx - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, tx, 7.0)
		a.set_pose("run" if k % 2 == 0 else "run2")
		k += 1
		await wait(1)
	# the frenzy
	for i in 4:
		a.set_pose("windup" if i % 2 == 0 else "lowwind")
		await wait(2)
		a.set_pose("slash" if i % 2 == 0 else "slash_up", {"echo": 1})
		_arc(a, -110 if i % 2 == 0 else 80, 70 if i % 2 == 0 else -90, 18, Color.WHITE)
		_light_hit(a, d)
		await wait(3)
	# the leaping chop
	var y0 := a.position.y
	for i in 7:
		var f := float(i + 1) / 7.0
		a.position.y = y0 - sin(f * PI * 0.5) * 14.0
		a.set_pose("windup", {"lean": -14})
		await wait(1)
	a.glint = 1.0
	for i in 3:
		a.position.y = lerpf(y0 - 14.0, y0, float(i + 1) / 3.0)
		a.set_pose("slash", {"echo": 2})
		await wait(1)
	a.position.y = y0
	_arc(a, -110, 75, 24, Color.WHITE)
	impact(a, d, true)
	await wait(4)
	for i in 16:
		d.modulate = Color(0.45, 0.42, 0.42).lerp(Color.WHITE, float(i + 1) / 16.0)
		await wait(1)
	d.modulate = Color.WHITE
	await wait(6)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


func _fuse_spark(bomb: Dictionary) -> void:
	var fp: Vector2 = bomb["p"] + Vector2.from_angle(float(bomb["spin"]) - PI * 0.5) * 3.5
	fx.append({"type": "spark", "p": fp, "v": Vector2(rng.randf_range(-30, 30), -rng.randf_range(20, 60)),
		"col": Color(1, rng.randf_range(0.6, 1.0), 0.3), "life": 0.6, "age": 0.0})


## Goblin close critical: he springs up onto the foe's head and hacks away at
## them from there, brings the axe down two-handed, then backflips off and
## lands with a cheeky taunt.
func anim_head_hacker(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var top := GROUND - (50.0 if d.mounted else (40.0 if d.bear or d.dragon else 33.0))
	var x0 := a.position.x
	var x1 := d.position.x - dir * 2.0
	for i in 12:
		var f := float(i + 1) / 12.0
		a.position.x = lerpf(x0, x1, f)
		a.position.y = lerpf(GROUND, top, f) - sin(f * PI) * 18.0
		a.set_pose("jump", {"rot": -f * 30.0 * dir})
		await wait(1)
	a.position.y = top
	a.set_pose("crouch_low")
	d.set_pose("hurt", {"lean": -10})
	d.flash = 0.5
	shake = 2.0
	await wait(6)
	# hack, hack, hack
	for i in 3:
		a.set_pose("windup", {"crouch": 7})
		await wait(3)
		a.set_pose("slash", {"crouch": 7, "lean": 50, "echo": 1})
		_light_hit(a, d)
		d.position.x += 2.0 if i % 2 == 0 else -2.0
		await wait(3)
	# the big two-handed chop
	a.set_pose("windup", {"crouch": 4, "lean": -16})
	a.glint = 1.0
	await wait(8)
	a.set_pose("slash", {"crouch": 7, "lean": 60, "echo": 3})
	impact(a, d, true)
	await wait(6)
	# backflip off, and a taunt
	var bx0 := a.position.x
	var bx1 := d.position.x - dir * 36.0
	for i in 14:
		var f := float(i + 1) / 14.0
		a.position.x = lerpf(bx0, bx1, f)
		a.position.y = lerpf(top, GROUND, f) - sin(f * PI) * 20.0
		a.set_pose("jump", {"rot": -f * 360.0 * dir})
		await wait(1)
	a.position.y = GROUND
	_dust(a.position)
	a.set_pose("crit_ready", {"lean": -6})
	_text_pop("NYEH!", a.position + Vector2(-10, -38), Color(0.8, 1.0, 0.4))
	await wait(20)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Bear rider far critical: the bear rears up roaring, drops to all fours and
## charges; it crashes in jaws first, and the rider drives the spear home over
## its head.
func anim_ursine_charge(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	for i in 8:
		a.set_pose("ready", {"rear": -34.0 * (i + 1) / 8.0, "maw": 1.0})
		await wait(1)
	fx.append({"type": "roar", "p": a.position + Vector2(dir * 36, -54), "facing": dir, "life": 1.0, "age": 0.0})
	shake = 3.0
	await wait(20)
	for i in 4:
		a.set_pose("ready", {"rear": -34.0 * (1.0 - float(i + 1) / 4.0), "maw": 0.6})
		await wait(1)
	shake = 3.5
	_dust(a.position + Vector2(dir * 14, 0))
	await wait(4)
	# the charge
	var tx := d.position.x - dir * (_reach(a, d) - 6.0)
	var k := 0
	while absf(tx - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, tx, 10.0)
		a.set_pose("thrust_wind", {"gallop": true, "maw": 0.7})
		if k % 3 == 0:
			_dust(a.position + Vector2(-dir * 10, 0))
		k += 1
		await wait(1)
	# jaws first...
	a.set_pose("thrust_wind", {"maw": 1.0, "lunge": 8})
	_bite_fx(d)
	_light_hit(a, d)
	await wait(6)
	# ...and the spear driven home
	a.glint = 1.0
	a.set_pose("thrust", {"maw": 0.4, "lunge": 8, "echo": 3})
	_streak_fx(a.position + Vector2(dir * 34, -36), 34.0)
	impact(a, d, true)
	await wait(24)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Bear rider close critical: the bear rears and slams its forepaws down on the
## foe, then bites; the rider whirls the spear overhead and plunges it down.
func anim_maul_and_spear(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	for i in 8:
		a.set_pose("ready", {"rear": -30.0 * (i + 1) / 8.0, "maw": 1.0})
		await wait(1)
	fx.append({"type": "roar", "p": a.position + Vector2(dir * 34, -52), "facing": dir, "life": 1.0, "age": 0.0})
	shake = 2.5
	await wait(12)
	# the slam
	for i in 3:
		a.set_pose("ready", {"rear": -30.0 * (1.0 - float(i + 1) / 3.0), "maw": 0.8, "lunge": 4.0 * (i + 1) / 3.0})
		await wait(1)
	shake = 6.0
	_dust(d.position + Vector2(-dir * 10, 0))
	_dust(d.position + Vector2(dir * 6, 0))
	_claw_fx(a, d, true)
	_light_hit(a, d)
	d.set_pose("hurt")
	await wait(8)
	# the bite
	a.set_pose("ready", {"maw": 1.0, "lunge": 8})
	await wait(3)
	a.set_pose("ready", {"maw": 0.0, "lunge": 8})
	_bite_fx(d)
	_light_hit(a, d)
	await wait(8)
	# the rider whirls the spear and plunges it down
	for i in 10:
		a.set_pose("ready", {"arm": -60, "sword": -90 + (i + 1) * 72, "echo": 1, "maw": 0.3})
		await wait(1)
	a.set_pose("windup", {"maw": 0.3})
	a.glint = 1.0
	await wait(6)
	a.set_pose("plunge", {"echo": 3, "maw": 0.8, "lunge": 6})
	impact(a, d, true)
	await wait(24)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Gold coins flung from p: they spin, arc, bounce on the floor and fade.
func _coins(p: Vector2, n: int, vx: float, vy: float) -> void:
	for i in n:
		fx.append({"type": "coin", "p": p + Vector2(rng.randf_range(-3, 3), rng.randf_range(-3, 3)),
			"v": Vector2(vx * rng.randf_range(0.6, 1.3) + rng.randf_range(-30, 30), vy * rng.randf_range(0.7, 1.2)),
			"spin": rng.randf_range(0.0, TAU), "life": 1.0, "age": 0.0})


## Merchant far critical: a fistful of gold flung high over the foe, whose
## eyes follow it ("?!"), and while they gawp he charges and comes down on
## them with the axe; the coins jump off the floor with the blow.
func anim_gold_rush(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("windup", {"sack": true})
	await wait(8)
	a.set_pose("slash_up", {"sack": true})
	_text_pop("CATCH!", a.position + Vector2(dir * 8 - 14, -52), Color(1.0, 0.85, 0.4))
	var dx := absf(d.position.x - a.position.x)
	_coins(a.position + Vector2(dir * 6, -30), 14, dir * dx * 1.1, -170.0)
	await wait(14)
	d.set_pose("idle")
	_text_pop("OOH!", d.position + Vector2(-14, -52), Color(1, 1, 1))
	await wait(16)
	var tx := d.position.x - dir * (_reach(a, d) + 14.0)
	a.trail = true
	while absf(tx - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, tx, 8.0)
		a.set_pose("crit_dash")
		await wait(1)
	var x0 := a.position.x
	for i in 10:
		var f := float(i + 1) / 10.0
		a.position.x = x0 + dir * f * 14.0
		a.position.y = GROUND - sin(f * PI * 0.8) * 22.0
		a.set_pose("windup")
		await wait(1)
	a.set_pose("plunge", {"echo": 3})
	a.position.y = GROUND
	a.trail = false
	_arc(a, -110, 75, 25, Color(1.0, 0.9, 0.5))
	impact(a, d, true)
	shake = 6.0
	_dust(d.position)
	_coins(d.position + Vector2(0, -2), 10, 0.0, -150.0)
	await wait(26)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Merchant close critical: a swing of the heavy money sack bursts it over
## the foe's head in a shower of gold, then the axe comes down: "SOLD!"
func anim_hard_bargain(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("lowwind", {"sack": true})
	await wait(10)
	a.set_pose("slash_up", {"sack": true})
	_light_hit(a, d)
	d.set_pose("hurt")
	_coins(d.position + Vector2(-dir * 4, -30), 16, dir * 60.0, -140.0)
	shake = 2.5
	await wait(16)
	a.set_pose("windup")
	a.glint = 1.0
	await wait(10)
	a.set_pose("slash", {"echo": 3})
	_arc(a, -110, 75, 25, Color(1.0, 0.9, 0.5))
	impact(a, d, true)
	_text_pop("SOLD!", a.position + Vector2(dir * 10 - 14, -56), Color(1.0, 0.85, 0.4))
	for i in 3:
		_coins(Vector2(d.position.x + rng.randf_range(-20, 20), -10.0), 4, 0.0, 40.0)
		await wait(4)
	await wait(18)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## The miko's paper talisman (ofuda): a small white slip with red script.
func _ofuda(p: Vector2) -> Dictionary:
	var o := {"type": "ofuda", "p": p, "rot": rng.randf_range(-0.4, 0.4), "glow": 0.0, "life": 1.0, "age": 0.0}
	fx.append(o)
	return o


## Miko critical (scene 3): she draws slowly while six talismans circle her;
## they fall in behind the arrow, and it flies as a shaft of white light.
func anim_sacred_arrow(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("aim", {"draw": 0.3})
	var c := a.position + Vector2(0, -24)
	var slips := []
	for i in 6:
		slips.append(_ofuda(c))
	for k in 36:
		for i in 6:
			var an := k * 0.18 + i * TAU / 6.0
			slips[i]["p"] = c + Vector2(cos(an) * 16.0, sin(an) * 7.0)
			slips[i]["rot"] = sin(an) * 0.4
		if k == 18:
			a.set_pose("aim")
			a.glint = 1.0
		await wait(1)
	a.set_pose("aim", {"draw": 0.0, "nock": false})
	flash = 0.8
	var from := a.position + Vector2(dir * 18, -19)
	var to := d.position + Vector2(-dir * 4, -20)
	var w := {"type": "arrow", "p": from, "v": Vector2.ZERO, "facing": float(dir), "power": true, "pal": a.pal, "life": 1.0, "age": 0.0}
	fx.append(w)
	var n := maxi(4, int(absf(to.x - from.x) / 11.0))
	for i in n:
		w["p"] = from.lerp(to, float(i + 1) / n)
		_streak_fx(w["p"] - Vector2(dir * 12, 0), 28.0)
		for j in 6:
			var lag := clampf(float(i + 1) / n - (j + 1) * 0.08, 0.0, 1.0)
			slips[j]["p"] = from.lerp(to, lag) + Vector2(0, sin(i * 0.8 + j) * 3.0)
		await wait(1)
	w["life"] = 0.0
	for o in slips:
		o["life"] = 0.0
	fx.append({"type": "holycross", "p": d.position + Vector2(0, -20), "life": 1.0, "age": 0.0})
	_holy_sparks(d.position + Vector2(0, -20), 14)
	impact(a, d, true)
	await wait(26)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Miko critical (scene 4): three talismans flicked across one by one stick to
## the foe; two sharp claps, and they flare and burst in purifying light.
func anim_purification(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var slips := []
	var spots := [Vector2(-dir * 3, -26), Vector2(dir * 1, -18), Vector2(-dir * 1, -32)]
	for k in 3:
		a.set_pose("slash", {"draw": 0.0, "nock": false})
		var from := a.position + Vector2(dir * 10, -24)
		var o := _ofuda(from)
		slips.append(o)
		for i in 8:
			o["p"] = from.lerp(d.position + spots[k], float(i + 1) / 8.0)
			o["rot"] += 0.6
			await wait(1)
		o["rot"] = rng.randf_range(-0.3, 0.3)
		_light_hit(a, d)
		d.set_pose("hurt")
		a.set_pose("ready")
		await wait(6)
	await _tween_dim(0.55, 8)
	for k in 2:
		a.set_pose("ready", {"arm": -30, "sword": 80})
		await wait(6)
		a.set_pose("ready")
		_text_pop("CLAP", a.position + Vector2(-8, -48 - k * 8), Color(1, 1, 1))
		flash = 0.3
		for o in slips:
			o["glow"] = 0.5 + k * 0.5
		await wait(10)
	for o in slips:
		o["life"] = 0.0
	flash = 1.0
	fx.append({"type": "holycross", "p": d.position + Vector2(0, -24), "life": 1.0, "age": 0.0})
	for k in 3:
		_holy_sparks(d.position + spots[k], 8)
	impact(a, d, true)
	await wait(28)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Elder far critical: he hobbles forward, one creaking step at a time, stops,
## straightens with a crack of the back... and is suddenly everywhere at once:
## three blinding strikes from all sides and a bonk on the crown. Then he
## stoops again and coughs.
func anim_spry_after_all(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	for i in 3:
		a.set_pose("ready", {"lean": 16, "stance": 3})
		await wait(8)
		a.position.x += dir * 4.0
		a.set_pose("ready", {"lean": 14, "stance": 6})
		await wait(10)
	a.set_pose("idle", {"lean": -6})
	_text_pop("CRACK", a.position + Vector2(-12, -48), Color(1, 0.9, 0.7))
	shake = 1.5
	await wait(16)
	a.glint = 1.0
	a.trail = true
	var spots := [d.position.x - dir * 28.0, d.position.x + dir * 28.0, d.position.x - dir * 26.0]
	for k in 3:
		var tx: float = spots[k]
		var x0 := a.position.x
		for i in 4:
			a.position.x = lerpf(x0, tx, float(i + 1) / 4.0)
			a.set_pose("crit_dash")
			await wait(1)
		a.facing = 1 if d.position.x > a.position.x else -1
		a.set_pose("slash" if k % 2 == 0 else "slash_up", {"echo": 2})
		_light_hit(a, d)
		d.set_pose("hurt")
		await wait(4)
	a.facing = dir
	var x1 := a.position.x
	for i in 8:
		a.position.y = GROUND - sin(float(i + 1) / 8.0 * PI * 0.5) * 22.0
		a.set_pose("jump")
		await wait(1)
	a.set_pose("plunge", {"echo": 3})
	a.position.y = GROUND
	a.trail = false
	impact(a, d, true)
	_text_pop("BONK", d.position + Vector2(-10, -54), Color(1, 1, 0.8))
	await wait(22)
	a.set_pose("idle")
	await wait(10)
	_text_pop("COUGH", a.position + Vector2(-12, -46), Color(0.85, 0.85, 0.85))
	a.position.x = x1
	await wait(18)
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Elder close critical: very, very slowly he extends the staff and touches
## the foe's brow ("TAP.")... a long silence... and then the blow lands all at
## once, rings of force throwing them back.
func anim_one_tap(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	for i in 30:
		var f := float(i + 1) / 30.0
		a.set_pose("thrust_wind" if f < 0.3 else "thrust", {"lean": lerpf(12.0, 4.0, f)})
		await wait(1)
	var tp := d.position + Vector2(-dir * 2, -34)
	fx.append({"type": "spark", "p": tp, "v": Vector2.ZERO, "col": Color(1, 1, 1), "life": 1.0, "age": 0.0})
	_text_pop("TAP.", a.position + Vector2(dir * 10 - 8, -52), Color(1, 1, 1))
	await wait(40)
	a.set_pose("ready")
	await wait(6)
	flash = 1.0
	shake = 6.0
	for j in 3:
		fx.append({"type": "soundring", "p": tp, "r": 3.0 + j * 5.0, "sp": 120.0 + j * 30.0, "dir": 0, "v": Vector2.ZERO,
			"col": Color(1.0, 0.95, 0.8), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	_knock(d, dir, 16.0)
	await wait(28)
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Gnome far critical: a giant toadstool pops out of the ground ("POP"); he
## hops onto its cap, sinks it flat, and it flings him ("BOING!") in a high
## arc clear across, to come down axe-first on the foe.
func anim_toadstool_bounce(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var mp := a.position + Vector2(dir * 24, 0)
	var ts := {"type": "toadstool", "p": mp, "grow": 0.0, "squash": 0.0, "life": 1.0, "age": 0.0}
	fx.append(ts)
	_dust(mp)
	for i in 8:
		var g := float(i + 1) / 8.0
		ts["grow"] = g + sin(g * PI) * 0.2
		await wait(1)
	ts["grow"] = 1.0
	_text_pop("POP", mp + Vector2(-8, -36), Color(1, 0.6, 0.6))
	await wait(12)
	# hop up onto the cap
	var x0 := a.position.x
	for i in 10:
		var f := float(i + 1) / 10.0
		a.position.x = lerpf(x0, mp.x, f)
		a.position.y = GROUND - sin(f * PI) * 12.0 - f * 20.0
		a.set_pose("jump")
		await wait(1)
	# sink the cap flat...
	for i in 5:
		ts["squash"] = float(i + 1) / 5.0
		a.position.y = GROUND - 20.0 + float(ts["squash"]) * 5.0
		a.set_pose("crouch_low")
		await wait(1)
	await wait(4)
	_text_pop("BOING!", mp + Vector2(-16, -48), Color(1, 0.9, 0.5))
	shake = 2.0
	# ...and it flings him across
	var tx := d.position.x - dir * (_reach(a, d) - 4.0)
	var x1 := a.position.x
	var y1 := a.position.y
	a.trail = true
	a.glint = 1.0
	for i in 22:
		var f := float(i + 1) / 22.0
		ts["squash"] = maxf(0.0, 1.0 - f * 3.0)
		a.position.x = lerpf(x1, tx, f)
		a.position.y = lerpf(y1, GROUND, f) - sin(f * PI) * 60.0
		if f < 0.75:
			a.set_pose("windup")
		else:
			a.set_pose("plunge", {"echo": 3})
		await wait(1)
	a.position.y = GROUND
	a.trail = false
	_arc(a, -110, 75, 22, Color(1, 0.9, 0.6))
	impact(a, d, true)
	shake = 6.0
	_dust(d.position)
	# the toadstool sinks back into the ground
	for i in 8:
		ts["grow"] = 1.0 - float(i + 1) / 8.0
		await wait(1)
	ts["life"] = 0.0
	await wait(18)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Gnome close critical: he goes perfectly still, like a garden ornament.
## The foe leans in for a closer look ("...") and he springs: "BOO!", a chop
## to the shins and a leaping, rising cleave.
func anim_lawn_ornament(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("idle", {"lean": 0, "crouch": 0, "stance": 3, "arm": 80, "sword": -60})
	await wait(16)
	_text_pop("...", d.position + Vector2(-6, -54), Color(1, 1, 1))
	await wait(18)
	for i in 12:
		d.set_pose("ready", {"lean": 14.0 + i * 1.5})
		await wait(1)
	await wait(14)
	_text_pop("BOO!", a.position + Vector2(dir * 6 - 10, -44), Color(1, 0.6, 0.5))
	d.set_pose("hurt")
	shake = 2.0
	a.set_pose("lowwind")
	await wait(3)
	a.set_pose("slash", {"echo": 2})
	_light_hit(a, d)
	_sparks(d.position + Vector2(-dir * 4, -8), dir, 3)
	await wait(6)
	a.set_pose("lowwind")
	a.glint = 1.0
	await wait(5)
	a.trail = true
	for i in 10:
		var f := float(i + 1) / 10.0
		a.position.y = GROUND - sin(f * PI) * 26.0
		a.set_pose("slash_up", {"echo": 3})
		if i == 2:
			_arc(a, 80, -100, 22, Color(1, 0.9, 0.6))
			impact(a, d, true)
			_toss_up(d, 18.0, 22)
		await wait(1)
	a.position.y = GROUND
	a.trail = false
	_dust(a.position)
	await wait(26)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Bird archer far critical: the bird screeches and leaps, wings beating, and
## hangs at the top of the jump while the rider looses down from the sky, two
## quick shafts and one glowing one, before they glide back to earth.
func anim_skyfall_volley(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var plume := Color(a.pal["horse"]).lightened(0.2)
	await _crit_charge(a)
	for i in 6:
		a.set_pose("ready", {"flare": (i + 1) / 6.0, "rear": -10.0 * (i + 1) / 6.0})
		await wait(1)
	_text_pop("KREEE!", a.position + Vector2(dir * 18 - 16, -80), Color(1, 0.8, 0.5))
	shake = 2.0
	_feathers(a.position + Vector2(-dir * 2, -32), 6, plume)
	await wait(16)
	# the leap
	_dust(a.position)
	a.trail = true
	for i in 14:
		var f := float(i + 1) / 14.0
		a.position.y = GROUND - sin(f * PI * 0.5) * 46.0
		a.set_pose("aim", {"tuck": true, "flare": 0.5 + 0.5 * sin(f * TAU * 2.0), "draw": 0.3, "sword": 20})
		await wait(1)
	a.trail = false
	a.glint = 1.0
	# hanging in the air, loosing down
	for j in 3:
		for i in 5:
			a.position.y = GROUND - 46.0 + sin(i * PI / 2.5) * 2.0
			a.set_pose("aim", {"tuck": true, "flare": 0.5 + 0.5 * sin(i * PI / 2.5), "draw": 0.6, "sword": 25})
			await wait(1)
		a.set_pose("aim", {"tuck": true, "flare": 1.0, "draw": 0.0, "nock": false, "sword": 25})
		if j < 2:
			_loose(a, d, false)
		else:
			flash = 0.6
			await _loose(a, d, true)
			_feathers(a.position + Vector2(0, -30), 5, plume)
		await wait(4)
	# glide back down
	for i in 16:
		var f := float(i + 1) / 16.0
		a.position.y = lerpf(GROUND - 46.0, GROUND, f * f)
		a.set_pose("ready", {"flare": 1.0 - f * 0.7, "tuck": f < 0.8})
		await wait(1)
	a.position.y = GROUND
	shake = 2.0
	_dust(a.position)
	await wait(20)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Bird archer close critical: the bird darts in and flares its wings in the
## foe's face in a burst of feathers; it wheels back out of reach, and the
## rider shoots through the drifting cloud, once quick and once true.
func anim_feather_veil(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var plume := Color(a.pal["horse"]).lightened(0.2)
	await _crit_charge(a)
	var tx := d.position.x - dir * (_reach(a, d) - 4.0)
	a.trail = true
	var k := 0
	while absf(tx - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, tx, 9.0)
		a.set_pose("ready", {"gallop": true, "lean": 6})
		if k % 3 == 0:
			_dust(a.position + Vector2(-dir * 8, 0))
		k += 1
		await wait(1)
	a.trail = false
	for i in 4:
		a.set_pose("ready", {"flare": (i + 1) / 4.0, "rear": -8.0 * (i + 1) / 4.0})
		await wait(1)
	_text_pop("KREEE!", a.position + Vector2(dir * 18 - 16, -80), Color(1, 0.8, 0.5))
	_feathers(d.position + Vector2(-dir * 6, -30), 16, plume)
	_light_hit(a, d)
	d.set_pose("hurt")
	shake = 2.0
	await wait(8)
	# wheel back out of reach, the bow coming up
	var x0 := a.position.x
	for i in 12:
		var f := float(i + 1) / 12.0
		a.position.x = x0 - dir * f * 34.0
		a.set_pose("aim", {"gallop": true, "draw": 0.4, "flare": 0.6 * (1.0 - f)})
		await wait(1)
	a.glint = 1.0
	a.set_pose("aim", {"draw": 0.6})
	await wait(8)
	a.set_pose("aim", {"draw": 0.0, "nock": false})
	await _loose(a, d, false)
	await wait(6)
	a.set_pose("aim", {"draw": 0.7})
	await wait(10)
	a.set_pose("aim", {"draw": 0.0, "nock": false})
	flash = 0.6
	await _loose(a, d, true)
	_feathers(d.position + Vector2(0, -28), 6, plume)
	await wait(26)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Zulu warrior far critical: three heavy beats of the spear haft on the
## cowhide shield ("DUM"), then the charge: two great horns of force sweep
## round to pin the foe, the shield slams into them, and the iklwa goes in.
func anim_horns_of_the_buffalo(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	for j in 3:
		a.set_pose("ready", {"arm": -60, "sword": -100, "bash": 0.2})
		await wait(6)
		a.set_pose("ready", {"arm": 50, "sword": 150, "bash": 0.5})
		var sp := a.position + Vector2(dir * 8, -24)
		fx.append({"type": "soundring", "p": sp, "r": 3.0, "sp": 70.0 + j * 20.0, "dir": 0, "v": Vector2.ZERO,
			"col": Color(1.0, 0.9, 0.7), "life": 1.0, "age": 0.0})
		_text_pop("DUM", a.position + Vector2(dir * 10 - 8 + j * 3, -50 - j * 6), Color(1, 0.9, 0.7))
		shake = 1.5 + j * 0.8
		await wait(8)
	await wait(6)
	# the horns close round the foe
	var hc := d.position + Vector2(0, -22)
	for s2 in [-1, 1]:
		fx.append({"type": "arc", "c": hc, "facing": dir * s2, "from": -160.0, "to": 20.0, "r": 30.0,
			"col": Color(1.0, 0.85, 0.55), "life": 1.0, "age": 0.0})
	d.set_pose("hurt")
	await wait(8)
	# the charge, shield first
	var tx := d.position.x - dir * (_reach(a, d) - 2.0)
	a.trail = true
	var k := 0
	while absf(tx - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, tx, 9.0)
		a.set_pose("charge", {"bash": 0.6})
		if k % 3 == 0:
			_dust(a.position + Vector2(-dir * 6, 0))
		k += 1
		await wait(1)
	a.set_pose("ready", {"bash": 1.0, "lean": 24})
	_light_hit(a, d)
	_knock(d, dir, 3.0)
	shake = 3.0
	await wait(5)
	a.set_pose("thrust_wind", {"bash": 0.6})
	a.glint = 1.0
	await wait(6)
	a.set_pose("thrust", {"echo": 3, "bash": 0.3})
	a.trail = false
	impact(a, d, true)
	shake = 5.0
	_dust(d.position)
	await wait(28)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Zulu warrior close critical: the edge of the tall shield hooks behind the
## foe's guard and wrenches it aside, and the short stabbing spear drives into
## the opening under the arm; then he steps back behind the shield.
func anim_shield_hook(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready", {"bash": 1.0, "lean": 22})
	_light_hit(a, d)
	d.set_pose("hurt")
	shake = 2.0
	await wait(5)
	# the wrench: shield swept aside, the foe pulled off balance
	for i in 6:
		var f := float(i + 1) / 6.0
		a.set_pose("ready", {"bash": 1.0 - f * 0.9, "lean": 22.0 - f * 18.0})
		await wait(1)
	_knock(d, -dir, 3.0)
	d.set_pose("dodge")
	a.set_pose("thrust_wind", {"bash": 0.0})
	a.glint = 1.0
	await wait(8)
	a.set_pose("thrust", {"echo": 3, "bash": 0.2})
	impact(a, d, true)
	shake = 4.5
	await wait(14)
	# withdraw the blade and step back behind the shield
	var x0 := a.position.x
	for i in 6:
		a.position.x = x0 - dir * (i + 1) * 1.0
		a.set_pose("ready", {"bash": 0.5})
		await wait(1)
	await wait(18)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## A figure-space point on the ground just in front of d's feet, for the
## whip to crack at (off: pixels further toward or past them).
func _feet_pt(a: Fighter, d: Fighter, off: float) -> Vector2:
	return Vector2((d.position.x - a.position.x) * a.facing - 6.0 + off, d.position.y - 1.0 - a.position.y) / Fighter.S


## A startled little hop, no landing shake.
func _hop(d: Fighter, height: float, frames: int) -> void:
	var y0 := GROUND
	for i in frames:
		var k := float(i + 1) / frames
		d.position.y = y0 - sin(k * PI) * height
		d.set_pose("jump" if k < 0.8 else "ready")
		await wait(1)
	d.position.y = y0


## Mistress far critical: she walks in, unhurried; the whip cracks at the
## foe's feet once, twice, three times and they hop each time ("DANCE!");
## then she raises it overhead for the real blow.
func anim_make_them_dance(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var tx := d.position.x - dir * (_reach(a, d) + 8.0)
	var k := 0
	while absf(tx - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, tx, 2.5)
		a.set_pose("ready" if (k / 6) % 2 == 0 else "idle")
		k += 1
		await wait(1)
	a.set_pose("ready")
	await wait(8)
	for j in 3:
		a.set_pose("windup")
		await wait(5)
		var fp := _feet_pt(a, d, (j - 1) * 5.0)
		for i in 3:
			a.set_pose("slash", {"lash": 0.5 + 0.2 * i, "aim": fp})
			await wait(1)
		a.set_pose("slash", {"lash": 1.0, "aim": fp, "crack": true})
		await wait(1)
		var gp := _whip_tip(a)
		_sparks(gp, dir, 5)
		_dust(Vector2(gp.x, GROUND))
		shake = maxf(shake, 1.5)
		_text_pop("CRACK", Vector2(gp.x - 12, GROUND - 46 - j * 6), Color(1, 0.75, 0.8))
		_hop(d, 9.0, 10)
		await wait(4)
		a.set_pose("slash", {"lash": 0.8})
		await wait(8)
	_text_pop("DANCE!", a.position + Vector2(dir * 6 - 14, -54), Color(1, 0.6, 0.75))
	await wait(14)
	a.set_pose("windup")
	a.glint = 1.0
	await wait(10)
	for i in 3:
		a.set_pose("slash", {"lash": 0.45 + 0.18 * i, "echo": 2})
		await wait(1)
	a.set_pose("slash", {"lash": 1.0, "crack": true, "echo": 3})
	await wait(1)
	_sparks(_whip_tip(a), dir, 8)
	impact(a, d, true)
	await wait(4)
	a.set_pose("slash", {"lash": 0.85})
	await wait(24)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Mistress close critical: a low snap wraps the whip round the foe's ankles
## and a yank takes their feet out from under them; "KNEEL." A pause, and one
## precise crack.
func anim_kneel(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("lowwind")
	await wait(6)
	var fp := _feet_pt(a, d, 7.0)
	for i in 2:
		a.set_pose("slash_up", {"lash": 0.5 + 0.25 * i})
		await wait(1)
	a.set_pose("slash_up", {"wrap": fp})
	_light_hit(a, d)
	await wait(8)
	# the yank
	for i in 6:
		a.set_pose("ready", {"lean": -4.0 - i * 3.0, "stance": 10, "arm": 150, "sword": 170, "wrap": _feet_pt(a, d, 7.0)})
		await wait(1)
	d.set_pose("fallen")
	_knock(d, -dir, 3.0)
	shake = 3.0
	_dust(d.position)
	await wait(6)
	a.set_pose("ready", {"lash": 0.0})
	_text_pop("KNEEL.", a.position + Vector2(dir * 6 - 14, -54), Color(1, 0.6, 0.75))
	await wait(30)
	a.set_pose("windup")
	a.glint = 1.0
	await wait(8)
	for i in 3:
		a.set_pose("slash", {"lash": 0.45 + 0.18 * i, "echo": 2})
		await wait(1)
	a.set_pose("slash", {"lash": 1.0, "crack": true, "echo": 3})
	await wait(1)
	_sparks(_whip_tip(a), dir, 8)
	impact(a, d, true)
	await wait(28)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Kunoichi far critical: she whirls the weighted chain overhead, faster and
## faster, and lets it fly; it wraps round the foe, she hauls them in as she
## runs to meet them, and the sickle cuts across as they come together.
func anim_whirlwind_snare(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var ang := -90.0
	for i in 30:
		ang += 20.0 + i * 1.4
		a.set_pose("crit_ready", {"lash": 0.6, "wang": ang, "wlen": 20.0})
		await wait(1)
	a.set_pose("windup")
	await wait(4)
	for i in 4:
		a.set_pose("slash", {"lash": 0.4 + 0.15 * i, "wlen": 34.0 + i * 14.0, "echo": 1})
		await wait(1)
	a.set_pose("slash", {"wrap": _wrap_pt(a, d)})
	_light_hit(a, d)
	await wait(8)
	# haul them in, running to meet them
	var ax0 := a.position.x
	var dx0 := d.position.x
	var meet := (ax0 + dx0) * 0.5
	a.trail = true
	for i in 12:
		var f := float(i + 1) / 12.0
		d.position.x = lerpf(dx0, meet + dir * 13.0, f * f)
		a.position.x = lerpf(ax0, meet - dir * 13.0, f)
		d.set_pose("hurt", {"lean": 18})
		a.set_pose("crit_dash", {"wrap": _wrap_pt(a, d)})
		if i % 4 == 0:
			_dust(d.position)
		await wait(1)
	a.trail = false
	a.glint = 1.0
	a.set_pose("windup", {"lash": 0.0})
	await wait(3)
	a.set_pose("slash", {"lash": 0.0})
	_arc(a, -110, 75, 20, Color(0.85, 0.9, 1.0))
	impact(a, d, true)
	shake = 4.0
	await wait(28)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Kunoichi close critical: a smoke bomb and she is gone; she steps out of a
## second cloud behind the foe, swings the weight into the back of their head
## ("CLONK"), hooks the sickle across, and vanishes back to where she stood.
func anim_shadow_sickle(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var hx := a.position.x
	await _crit_charge(a)
	a.set_pose("crouch_low", {"lash": 0.0})
	await wait(5)
	_smoke(a.position)
	a.alpha = 0.0
	shake = 1.0
	await wait(16)
	a.position.x = clampf(d.position.x + dir * 22.0, 20.0, W - 20.0)
	a.facing = -dir
	_smoke(a.position)
	a.set_pose("lowwind", {"lash": 0.0})
	for i in 4:
		a.alpha = (i + 1) / 4.0
		await wait(1)
	await wait(3)
	for i in 3:
		a.set_pose("slash_up", {"lash": 0.5 + 0.2 * i, "wlen": 26.0})
		await wait(1)
	a.set_pose("slash_up", {"lash": 1.0, "wlen": 26.0, "crack": true})
	_light_hit(a, d)
	d.set_pose("hurt")
	_text_pop("CLONK", d.position + Vector2(-12, -50), Color(0.85, 0.9, 1.0))
	await wait(8)
	a.set_pose("windup", {"lash": 0.0})
	a.glint = 1.0
	await wait(6)
	a.set_pose("slash", {"lash": 0.0})
	_arc(a, -110, 75, 20, Color(0.85, 0.9, 1.0))
	impact(a, d, true)
	await wait(20)
	_smoke(a.position)
	a.alpha = 0.0
	await wait(14)
	a.position.x = hx
	a.facing = dir
	_smoke(a.position)
	a.set_pose("ready")
	for i in 4:
		a.alpha = (i + 1) / 4.0
		await wait(1)
	await wait(14)
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## A temple bell tolling over the field: rings of bronze sound.
func _bell_toll(p: Vector2) -> void:
	for j in 3:
		fx.append({"type": "soundring", "p": p, "r": 4.0 + j * 6.0, "sp": 90.0 + j * 25.0, "dir": 0, "v": Vector2.ZERO,
			"col": Color(0.95, 0.75, 0.4), "life": 1.0, "age": 0.0})
	_text_pop("GONG", p + Vector2(-12, -8), Color(1.0, 0.85, 0.5))
	shake = maxf(shake, 2.5)


## Sohei far critical: a great temple bell tolls twice; he charges with the
## naginata whirling like a wheel, leaps, and brings it down in a great sweep.
func anim_bell_of_the_mountain(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("idle", {"lean": 0})
	for j in 2:
		_bell_toll(a.position + Vector2(0, -66))
		await wait(22)
	a.set_pose("ready")
	await wait(4)
	var tx := d.position.x - dir * (_reach(a, d) + 8.0)
	a.trail = true
	var k := 0
	while absf(tx - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, tx, 7.0)
		a.set_pose("charge", {"arm": 40.0, "sword": float((k * 45) % 360)})
		if k % 3 == 0:
			_dust(a.position + Vector2(-dir * 6, 0))
		k += 1
		await wait(1)
	for i in 8:
		var f := float(i + 1) / 8.0
		a.position.x += dir * 1.0
		a.position.y = GROUND - sin(f * PI * 0.5) * 18.0
		a.set_pose("windup")
		await wait(1)
	a.glint = 1.0
	await wait(2)
	a.position.y = GROUND
	a.trail = false
	a.set_pose("slash", {"echo": 3})
	_arc(a, -120, 80, 30, Color(1.0, 0.9, 0.7))
	impact(a, d, true)
	shake = 6.0
	_dust(d.position)
	await wait(28)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Sohei close critical: a low sweep at the legs that pops the foe off their
## feet, the naginata spun round twice like a water wheel, and a rising cut.
func anim_waterwheel(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crouch_low")
	await wait(5)
	a.set_pose("through", {"echo": 2, "sword": 25.0})
	_light_hit(a, d)
	_hop(d, 12.0, 14)
	await wait(6)
	for i in 16:
		a.set_pose("ready", {"arm": i * 45.0, "sword": i * 45.0 + 90.0})
		if i in [5, 11]:
			_light_hit(a, d)
			d.set_pose("hurt")
			_sparks(d.position + Vector2(-dir * 4, -24), dir, 3)
		await wait(1)
	a.set_pose("lowwind")
	a.glint = 1.0
	await wait(5)
	a.set_pose("slash_up", {"echo": 3})
	_arc(a, 80, -100, 30, Color(1.0, 0.9, 0.7))
	impact(a, d, true)
	await wait(28)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Abyss: tentacles burst out of the ground under the foe, lash, and sink
## back down.
func _spell_abyss(p: Vector2, big: bool) -> void:
	var n := 4 if big else 2
	for i in n:
		var bx := p.x + (i - (n - 1) * 0.5) * 9.0 + rng.randf_range(-2, 2)
		fx.append({"type": "tentacle", "p": Vector2(bx, GROUND), "len": rng.randf_range(26, 36) * (1.2 if big else 1.0),
			"grow": 0.0, "side": 1.0 if bx < p.x else -1.0, "curl": 1.2, "ph": rng.randf() * TAU,
			"col": Color(0.3, 0.5, 0.42), "auto": true, "dur": 0.55, "life": 1.0, "age": 0.0})
		_dust(Vector2(bx, GROUND))
		shake = maxf(shake, 1.5)
		await wait(3)
	await wait(6)


## Deep caller far critical: the sky darkens and a vast eye opens above the
## field and turns to look at the foe; a ring of tentacles bursts from the
## ground round them, squeezes three times, and the abyss takes its due.
func anim_call_of_the_deep(a: Fighter, d: Fighter) -> void:
	await _crit_charge(a)
	a.set_pose("cast", {"lure": 0.5})
	a.glint = 1.0
	var eye := {"type": "eldereye", "p": Vector2(W * 0.5, 42), "open": 0.0, "look": Vector2.ZERO, "life": 1.0, "age": 0.0}
	fx.append(eye)
	shake = 1.0
	for i in 30:
		eye["open"] = (i + 1) / 30.0
		await wait(1)
	var lk := Vector2(clampf((d.position.x - W * 0.5) * 0.15, -14.0, 14.0), 3.0)
	for i in 12:
		eye["look"] = Vector2.ZERO.lerp(lk, (i + 1) / 12.0)
		await wait(1)
	d.set_pose("hurt")
	await wait(16)
	a.set_pose("cast_up", {"lure": 1.0})
	var tents := []
	for i in 6:
		var bx := d.position.x - 20.0 + i * 8.0
		var tt := {"type": "tentacle", "p": Vector2(bx, GROUND), "len": 34.0 + (i % 3) * 8.0, "grow": 0.0,
			"side": 1.0 if bx < d.position.x else -1.0, "curl": 1.4, "ph": rng.randf() * TAU,
			"col": Color(0.28, 0.48, 0.4), "life": 1.0, "age": 0.0}
		fx.append(tt)
		tents.append(tt)
		_dust(Vector2(bx, GROUND))
		shake = maxf(shake, 2.0)
		await wait(2)
	for i in 10:
		for tt in tents:
			tt["grow"] = minf(1.0, float(tt["grow"]) + 0.12)
		await wait(1)
	for j in 3:
		for tt in tents:
			tt["curl"] = 2.3
		_light_hit(a, d)
		d.set_pose("hurt")
		shake = 2.5
		await wait(6)
		for tt in tents:
			tt["curl"] = 1.2
		await wait(6)
	flash = 0.8
	impact(a, d, true)
	shake = 6.0
	await wait(16)
	for i in 12:
		for tt in tents:
			tt["grow"] = maxf(0.0, float(tt["grow"]) - 0.09)
		eye["open"] = 1.0 - (i + 1) / 12.0
		await wait(1)
	for tt in tents:
		tt["life"] = 0.0
	eye["life"] = 0.0
	a.set_pose("ready")
	await wait(10)
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Deep caller close critical: the anglerfish's lure swells and sways; the
## foe's eyes glaze over and they drift toward the light, step by step...
## until the jaws snap shut on them.
func anim_the_lure(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	for i in 20:
		a.set_pose("ready", {"lure": (i + 1) / 20.0})
		await wait(1)
	fx.append({"type": "dizzy", "f": d, "dy": -46.0 if d.mounted else -36.0, "life": 1.0, "age": 0.0})
	await wait(12)
	var x0 := d.position.x
	var tx := a.position.x + dir * 40.0
	if (x0 - tx) * dir > 0.0:
		for i in 24:
			d.position.x = lerpf(x0, tx, (i + 1) / 24.0)
			d.set_pose("idle" if (i / 6) % 2 == 0 else "ready", {"lean": 10})
			a.set_pose("ready", {"lure": 1.0})
			await wait(1)
	await wait(14)
	a.set_pose("ready", {"lure": 0.2, "gallop": true})
	a.position.x += dir * 8.0
	_bite_fx(d)
	_text_pop("CHOMP", d.position + Vector2(-14, -52), Color(0.55, 1.0, 0.85))
	impact(a, d, true)
	shake = 5.0
	await wait(10)
	a.position.x -= dir * 8.0
	a.set_pose("ready")
	await wait(24)
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## A puff of the plague doctor's green miasma.
func _plague_puff(p: Vector2, r: float) -> void:
	fx.append({"type": "puff", "p": p + Vector2(rng.randf_range(-4, 4), rng.randf_range(-3, 3)),
		"v": Vector2(rng.randf_range(-12, 12), -rng.randf_range(2, 10)), "r": r,
		"col": Color(0.45, 0.75, 0.3), "life": 1.0, "age": 0.0})


## Plague doctor far critical: he swings the censer and a green fog pours out
## and rolls across the field; the foe chokes in it ("COUGH"), and he strides
## out of the murk to reap them.
func anim_miasma(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	for i in 20:
		a.set_pose("ready", {"lean": 6.0 + sin(i * 0.6) * 6.0})
		if i % 2 == 0:
			_plague_puff(a.position + Vector2(-dir * 4, -14), 3.0)
		await wait(1)
	for i in 30:
		if i % 2 == 0:
			var q := a.position.lerp(d.position, float(i) / 30.0)
			_plague_puff(Vector2(q.x, GROUND - rng.randf_range(4, 26)), rng.randf_range(4.0, 6.5))
		await wait(1)
	d.set_pose("hurt", {"lean": 20})
	_text_pop("COUGH", d.position + Vector2(-14, -50), Color(0.7, 0.95, 0.55))
	_light_hit(a, d)
	await wait(12)
	_text_pop("COUGH", d.position + Vector2(-6, -60), Color(0.7, 0.95, 0.55))
	await wait(12)
	var tx := d.position.x - dir * (_reach(a, d) + 2.0)
	var k := 0
	while absf(tx - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, tx, 4.0)
		a.set_pose("ready" if (k / 5) % 2 == 0 else "idle", {"lean": 12})
		if k % 3 == 0:
			_plague_puff(a.position + Vector2(0, -rng.randf_range(4, 20)), 4.0)
		k += 1
		await wait(1)
	a.set_pose("windup")
	a.glint = 1.0
	await wait(8)
	a.set_pose("slash", {"echo": 3})
	_arc(a, -110, 75, 28, Color(0.7, 1.0, 0.6))
	impact(a, d, true)
	for i in 6:
		_plague_puff(d.position + Vector2(rng.randf_range(-10, 10), -rng.randf_range(6, 26)), 4.5)
	await wait(26)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Plague doctor close critical: he leans in, beak to the patient's face, and
## considers ("HMM..."); the diagnosis ("TERMINAL.") and the treatment, a
## rising sweep of the scythe.
func anim_house_call(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready", {"lean": 32})
	d.set_pose("ready", {"lean": -10})
	await wait(12)
	_text_pop("HMM...", a.position + Vector2(dir * 8 - 14, -54), Color(0.75, 1.0, 0.65))
	for i in 3:
		a.set_pose("ready", {"lean": 30.0 + (i % 2) * 6.0})
		await wait(9)
	await wait(10)
	_text_pop("TERMINAL.", a.position + Vector2(dir * 8 - 22, -64), Color(1.0, 0.55, 0.5))
	await wait(24)
	a.set_pose("lowwind")
	a.glint = 1.0
	await wait(6)
	a.set_pose("slash_up", {"echo": 3})
	_arc(a, 80, -100, 28, Color(0.7, 1.0, 0.6))
	impact(a, d, true)
	shake = 4.0
	await wait(10)
	for i in 4:
		_plague_puff(a.position + Vector2(-dir * 4, -14), 3.0)
		await wait(3)
	await wait(18)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## A heavy blessed bolt from the crossbow straight into d.
func _holy_bolt(a: Fighter, d: Fighter) -> void:
	var from := a.position + Vector2(a.facing * 20, -19)
	var to := d.position + Vector2(-a.facing * 4, -22)
	var w := {"type": "arrow", "p": from, "v": Vector2.ZERO, "facing": float(a.facing), "power": true, "pal": a.pal, "life": 1.0, "age": 0.0}
	fx.append(w)
	var n := maxi(3, int(absf(to.x - from.x) / 14.0))
	for i in n:
		w["p"] = from.lerp(to, float(i + 1) / n)
		_streak_fx(w["p"] - Vector2(a.facing * 10, 0), 22.0)
		await wait(1)
	w["life"] = 0.0
	impact(a, d, true)
	fx.append({"type": "holycross", "p": d.position + Vector2(0, -20), "life": 1.0, "age": 0.0})
	for i in 12:
		fx.append({"type": "spark", "p": to, "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(40, 120),
			"col": Color(0.85, 0.95, 1.0) if i % 2 == 0 else Color(1, 1, 0.85), "life": 1.0, "age": 0.0})


## Witch hunter far critical: the bolt is dipped in holy water, a warding
## seal turns in the air before the bow, and the blessed bolt is loosed
## through it to pin the foe in a burst of holy light.
func anim_silver_bolt(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready", {"spanned": true, "loaded": false})
	await wait(8)
	for i in 6:
		fx.append({"type": "spark", "p": a.position + Vector2(dir * 8, -22), "v": Vector2(rng.randf_range(-30, 30), -rng.randf_range(20, 50)),
			"col": Color(0.7, 0.9, 1.0), "life": 0.8, "age": 0.0})
	a.set_pose("ready", {"spanned": true, "loaded": true})
	await wait(10)
	a.set_pose("aim")
	var sig := {"type": "wardsigil", "p": a.position + Vector2(dir * 30, -19), "r": 9.0, "rot": 0.0, "hold": true, "life": 1.0, "age": 0.0}
	fx.append(sig)
	a.glint = 1.0
	await wait(30)
	a.set_pose("aim", {"spanned": false, "loaded": false})
	flash = 0.6
	shake = 2.0
	sig["hold"] = false
	await _holy_bolt(a, d)
	_knock(d, dir, 8.0)
	await wait(22)
	await _span(a, 2)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Witch hunter close critical: a vial of holy water flung into the foe's
## face bursts in a hiss of white fire ("HISS"); before they can recover,
## the crossbow comes up for a point-blank blessed bolt.
func anim_holy_water(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready", {"lean": -6})
	await wait(6)
	var v := {"type": "vial", "p": a.position + Vector2(dir * 4, -26), "spin": 0.0, "life": 1.0, "age": 0.0}
	fx.append(v)
	var p0: Vector2 = v["p"]
	var p1 := d.position + Vector2(-dir * 2, -26)
	for i in 12:
		var f := float(i + 1) / 12.0
		v["p"] = p0.lerp(p1, f) - Vector2(0, sin(f * PI) * 12.0)
		v["spin"] = f * TAU * 1.5 * dir
		await wait(1)
	v["life"] = 0.0
	for i in 18:
		fx.append({"type": "spark", "p": p1, "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(30, 110),
			"col": Color(0.75, 0.9, 1.0) if i % 2 == 0 else Color(1, 1, 1), "life": 1.0, "age": 0.0})
	_light_hit(a, d)
	d.set_pose("hurt")
	_text_pop("HISS", d.position + Vector2(-10, -52), Color(0.8, 0.92, 1.0))
	await wait(12)
	a.set_pose("aim")
	a.glint = 1.0
	await wait(8)
	a.set_pose("aim", {"spanned": false, "loaded": false})
	flash = 0.5
	await _holy_bolt(a, d)
	_knock(d, dir, 6.0)
	await wait(20)
	await _span(a, 2)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Ringmaster far critical: "SHOWTIME!" A spotlight snaps on over the foe
## and a hoop of fire rises in front of them; two cracks at their heels make
## them hop, the third wraps round them and hauls them flying through the
## hoop. "TA-DA!" and confetti.
func anim_main_event(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready", {"lash": 0.7, "wang": -95.0})
	_text_pop("SHOWTIME!", a.position + Vector2(dir * 6 - 22, -60), Color(1.0, 0.85, 0.3))
	await wait(12)
	var spot := {"type": "spotlight", "p": d.position, "on": 0.0, "life": 1.0, "age": 0.0}
	fx.append(spot)
	for i in 6:
		spot["on"] = (i + 1) / 6.0
		await wait(1)
	var hp := d.position + Vector2(-dir * 24, -16)
	var hoop := {"type": "firehoop", "p": hp, "s": 0.0, "life": 1.0, "age": 0.0}
	fx.append(hoop)
	for i in 8:
		hoop["s"] = (i + 1) / 8.0
		await wait(1)
	await wait(10)
	for j in 2:
		a.set_pose("windup")
		await wait(5)
		var fp := _feet_pt(a, d, 8.0)
		for i in 3:
			a.set_pose("slash", {"lash": 0.5 + 0.2 * i, "aim": fp})
			await wait(1)
		a.set_pose("slash", {"lash": 1.0, "aim": fp, "crack": true})
		await wait(1)
		_sparks(_whip_tip(a), dir, 5)
		shake = maxf(shake, 1.5)
		_hop(d, 10.0, 10)
		await wait(12)
	a.set_pose("windup")
	await wait(5)
	a.set_pose("slash", {"wrap": _wrap_pt(a, d)})
	_light_hit(a, d)
	await wait(6)
	var x0 := d.position.x
	var x1 := hp.x - dir * 16.0
	spot["p"] = Vector2(hp.x, GROUND)
	for i in 14:
		var f := float(i + 1) / 14.0
		d.position.x = lerpf(x0, x1, f)
		d.position.y = GROUND - sin(f * PI) * 14.0
		d.set_pose("jump")
		a.set_pose("ready", {"lean": -16, "stance": 10, "arm": 150, "sword": 170, "wrap": _wrap_pt(a, d)})
		if i == 7:
			for k in 10:
				fx.append({"type": "ember", "p": hp + Vector2(rng.randf_range(-4, 4), rng.randf_range(-12, 12)),
					"v": Vector2(rng.randf_range(-30, 30), -rng.randf_range(20, 70)), "r": rng.randf_range(1.5, 3.0), "life": 1.0, "age": 0.0})
		await wait(1)
	d.position.y = GROUND
	a.set_pose("ready", {"lash": 0.0})
	impact(a, d, true)
	_confetti(d.position + Vector2(0, -30), 24)
	_text_pop("TA-DA!", a.position + Vector2(dir * 6 - 16, -60), Color(1.0, 0.85, 0.3))
	for i in 10:
		hoop["s"] = 1.0 - (i + 1) / 10.0
		spot["on"] = 1.0 - (i + 1) / 10.0
		await wait(1)
	hoop["life"] = 0.0
	spot["life"] = 0.0
	await wait(18)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Ringmaster close critical: a sweep of the top hat and a flock of white
## doves bursts out in the foe's face ("VOILA!"); a flurry of whip cracks in
## the confusion, the big finish, and a deep bow.
func anim_showstopper(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("idle", {"lean": 10})
	_text_pop("VOILA!", a.position + Vector2(dir * 6 - 14, -62), Color(1.0, 0.85, 0.3))
	_feathers(a.position + Vector2(dir * 4, -46), 16, Color(1, 1, 1))
	for i in 6:
		_feathers(a.position.lerp(d.position, 0.5 + i * 0.08) + Vector2(0, -36), 3, Color(1, 1, 1))
		await wait(2)
	d.set_pose("hurt")
	await wait(6)
	for j in 4:
		var up := j % 2 == 1
		a.set_pose("lowwind" if up else "windup")
		await wait(3)
		for i in 2:
			a.set_pose("slash_up" if up else "slash", {"lash": 0.6 + 0.3 * i})
			await wait(1)
		a.set_pose("slash_up" if up else "slash", {"lash": 1.0, "crack": true})
		await wait(1)
		_sparks(_whip_tip(a), dir, 3)
		_light_hit(a, d)
		d.set_pose("hurt")
		await wait(3)
	a.set_pose("windup")
	a.glint = 1.0
	await wait(8)
	for i in 3:
		a.set_pose("slash", {"lash": 0.45 + 0.18 * i, "echo": 2})
		await wait(1)
	a.set_pose("slash", {"lash": 1.0, "crack": true, "echo": 3})
	await wait(1)
	_sparks(_whip_tip(a), dir, 8)
	impact(a, d, true)
	_confetti(d.position + Vector2(0, -30), 18)
	await wait(14)
	a.set_pose("idle", {"lean": 38, "lash": 0.0})
	_text_pop("THANK YOU!", a.position + Vector2(dir * 6 - 26, -56), Color(1.0, 0.85, 0.3))
	await wait(26)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## A puff of steam from the artificer's boiler stack.
func _steam(a: Fighter) -> void:
	fx.append({"type": "puff", "p": a.position + Vector2(-a.facing * 5, -36.0 - a.hover * 1.35),
		"v": Vector2(-a.facing * rng.randf_range(4, 14), -rng.randf_range(14, 26)), "r": 1.8, "life": 0.8, "age": 0.0})


## The muzzle of a hovering artificer's crossbow.
func _art_tip(a: Fighter) -> Vector2:
	return a.position + Vector2(a.facing * 20, -19.0 - a.hover * 1.35)


## One bolt from the artificer into d: a light hit, or with power an
## overcharged bolt crackling with lightning and a heavy one.
func _art_bolt(a: Fighter, d: Fighter, power: bool) -> void:
	var from := _art_tip(a)
	var to := d.position + Vector2(-a.facing * 4, -22)
	var w := {"type": "arrow", "p": from, "v": Vector2.ZERO, "facing": float(a.facing), "power": power, "pal": a.pal, "life": 1.0, "age": 0.0}
	fx.append(w)
	var n := maxi(3, int(absf(to.x - from.x) / 12.0))
	for i in n:
		w["p"] = from.lerp(to, float(i + 1) / n)
		if power:
			_streak_fx(w["p"] - Vector2(a.facing * 10, 0), 22.0)
			fx.append({"type": "spark", "p": w["p"], "v": Vector2(rng.randf_range(-40, 40), rng.randf_range(-40, 40)),
				"col": Color(0.6, 0.85, 1.0), "life": 1.0, "age": 0.0})
		await wait(1)
	w["life"] = 0.0
	if power:
		impact(a, d, true)
		for i in 14:
			fx.append({"type": "spark", "p": to, "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(50, 140),
				"col": Color(0.6, 0.85, 1.0) if i % 2 == 0 else Color(1, 1, 1), "life": 1.0, "age": 0.0})
	else:
		_light_hit(a, d)
		d.set_pose("hurt")


## Artificer critical (scene 3): the wings whir up to full speed and she
## climbs, venting steam; the drum-fed repeater looses five bolts in a rattle,
## then the boiler pours everything into one overcharged bolt.
func anim_clockwork_barrage(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var h0 := a.hover
	await _crit_charge(a)
	for i in 16:
		a.hover = h0 + 12.0 * (i + 1) / 16.0
		a.set_pose("aim", {"gallop": true})
		if i % 3 == 0:
			_steam(a)
		await wait(1)
	_text_pop("FULL STEAM!", a.position + Vector2(dir * 8 - 26, -66), Color(1.0, 0.8, 0.5))
	await wait(10)
	for i in 5:
		a.set_pose("aim", {"gallop": true, "spanned": false, "loaded": false})
		_art_bolt(a, d, false)
		a.position.x -= dir * 1.0
		shake = maxf(shake, 1.2)
		await wait(3)
		a.set_pose("aim", {"gallop": true})
		_steam(a)
		await wait(3)
	a.position.x += dir * 5.0
	await wait(10)
	a.glint = 1.0
	_text_pop("OVERCHARGE!", a.position + Vector2(dir * 8 - 26, -66), Color(0.6, 0.85, 1.0))
	for i in 18:
		a.set_pose("aim", {"gallop": true})
		fx.append({"type": "spark", "p": _art_tip(a), "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(20, 60),
			"col": Color(0.6, 0.85, 1.0), "life": 0.8, "age": 0.0})
		if i % 4 == 0:
			_steam(a)
		await wait(1)
	a.set_pose("aim", {"gallop": true, "spanned": false, "loaded": false})
	flash = 1.0
	shake = 3.0
	await _art_bolt(a, d, true)
	await wait(16)
	for i in 12:
		a.hover = lerpf(h0 + 12.0, h0, float(i + 1) / 12.0)
		a.set_pose("ready")
		await wait(1)
	a.hover = h0
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Artificer critical (scene 4): a harpoon bolt trailing a copper wire bites
## into the foe; she cranks the dynamo on her back, sparks climbing the
## boiler, and a bolt of lightning runs down the wire into them.
func anim_lightning_tether(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("aim")
	await wait(8)
	a.set_pose("aim", {"spanned": false, "loaded": false})
	var from := _art_tip(a)
	var to := d.position + Vector2(-dir * 4, -22)
	var w := {"type": "arrow", "p": from, "v": Vector2.ZERO, "facing": float(dir), "power": false, "pal": a.pal, "life": 1.0, "age": 0.0}
	fx.append(w)
	var teth := {"type": "tether", "p0": from, "p1": from, "zap": 0.0, "life": 1.0, "age": 0.0}
	fx.append(teth)
	var n := maxi(3, int(absf(to.x - from.x) / 10.0))
	for i in n:
		w["p"] = from.lerp(to, float(i + 1) / n)
		teth["p1"] = w["p"]
		await wait(1)
	_light_hit(a, d)
	d.set_pose("hurt")
	await wait(10)
	# the dynamo
	for i in 24:
		a.set_pose("ready", {"crank": i * 60.0, "spanned": false, "loaded": false, "gallop": i > 12})
		teth["p0"] = _art_tip(a)
		teth["zap"] = float(i + 1) / 24.0 * 0.35
		if i % 3 == 0:
			fx.append({"type": "spark", "p": a.position + Vector2(-dir * 5, -32.0 - a.hover * 1.35),
				"v": Vector2(rng.randf_range(-40, 40), -rng.randf_range(20, 60)), "col": Color(0.6, 0.85, 1.0), "life": 0.8, "age": 0.0})
		if i % 6 == 0:
			_steam(a)
		await wait(1)
	_text_pop("ZZZAP!", a.position + Vector2(dir * 30 - 14, -62), Color(0.6, 0.9, 1.0))
	a.set_pose("aim", {"spanned": false, "loaded": false})
	teth["p0"] = _art_tip(a)
	teth["zap"] = 1.0
	flash = 1.0
	shake = 5.0
	impact(a, d, true)
	for i in 18:
		d.flash = 0.8 if i % 2 == 0 else 0.0
		if i % 2 == 0:
			fx.append({"type": "spark", "p": d.position + Vector2(rng.randf_range(-8, 8), rng.randf_range(-36, -4)),
				"v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(30, 90), "col": Color(0.6, 0.85, 1.0), "life": 1.0, "age": 0.0})
		await wait(1)
	teth["life"] = 0.0
	w["life"] = 0.0
	fx.append({"type": "puff", "p": d.position + Vector2(0, -30), "v": Vector2(0, -16), "r": 2.4, "life": 0.8, "age": 0.0})
	await wait(16)
	a.set_pose("ready", {"spanned": true, "loaded": true})
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Inquisitor far critical: the lantern comes up and its flame flares; a
## trail of burning sigils marches across the ground and a pyre erupts under
## the foe, then he strides through the flames and cuts them down.
func anim_brand_of_judgement(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	for i in 6:
		a.set_pose("ready", {"lantern": (i + 1) / 6.0})
		await wait(1)
	a.glint = 1.0
	fx.append({"type": "wardsigil", "p": a.position + Vector2(dir * 10, -44), "r": 7.0, "rot": 0.0, "life": 1.0, "age": 0.0})
	_text_pop("REPENT!", a.position + Vector2(dir * 8 - 16, -60), Color(1.0, 0.75, 0.4))
	await wait(18)
	var x0 := a.position.x + dir * 18.0
	var x1 := d.position.x
	for i in 5:
		var xx := lerpf(x0, x1, float(i + 1) / 5.0)
		fx.append({"type": "circle", "p": Vector2(xx, GROUND), "col": Color(1.0, 0.6, 0.2), "life": 1.0, "age": 0.0})
		_spell_fire(Vector2(xx, GROUND), false)
		shake = maxf(shake, 1.5)
		await wait(5)
	_spell_fire(d.position, true)
	_light_hit(a, d)
	d.set_pose("hurt")
	await wait(12)
	var tx := d.position.x - dir * (_reach(a, d) - 2.0)
	a.trail = true
	while absf(tx - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, tx, 8.0)
		a.set_pose("crit_dash", {"lantern": 0.3})
		await wait(1)
	a.trail = false
	a.set_pose("windup", {"lantern": 0.6})
	await wait(5)
	a.set_pose("slash", {"echo": 3})
	_arc(a, -110, 70, 21, Color(1.0, 0.8, 0.5))
	impact(a, d, true)
	await wait(24)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Inquisitor close critical: he holds up the lantern and a seal of runes
## closes round the foe, holding them fast ("GUILTY!"); then a leap and the
## sentence comes down overhead, and the seal bursts in golden light.
func anim_verdict(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready", {"lantern": 1.0})
	a.glint = 1.0
	await wait(6)
	var seal := {"type": "wardsigil", "p": d.position + Vector2(0, -32 if d.mounted else -22), "r": 3.0, "rot": 0.0, "hold": true, "life": 1.0, "age": 0.0}
	fx.append(seal)
	for i in 14:
		seal["r"] = 3.0 + 11.0 * (i + 1) / 14.0
		await wait(1)
	d.set_pose("hurt")
	d.flash = 0.6
	_text_pop("GUILTY!", a.position + Vector2(dir * 8 - 18, -56), Color(1.0, 0.85, 0.5))
	await wait(20)
	a.set_pose("windup", {"lantern": 0.3})
	await wait(5)
	for i in 8:
		a.position.y = GROUND - sin(float(i + 1) / 8.0 * PI * 0.5) * 18.0
		a.set_pose("jump", {"lantern": 0.3})
		await wait(1)
	a.set_pose("plunge", {"echo": 3, "lantern": 0.3})
	for i in 3:
		a.position.y = GROUND - 18.0 * (1.0 - float(i + 1) / 3.0)
		await wait(1)
	a.position.y = GROUND
	seal["life"] = 0.0
	flash = 1.0
	_holy_sparks(d.position + Vector2(0, -20), 16)
	impact(a, d, true)
	shake = 6.0
	await wait(26)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## One arrow loosed by a (from the rider's bow height) straight into d: a
## light hit, or with power a glowing shot and a heavy one.
func _loose(a: Fighter, d: Fighter, power: bool) -> void:
	var from := a.position + Vector2(a.facing * 18, -54.0 if a.birdmount else -40.0)
	var to := d.position + Vector2(-a.facing * 4, -26)
	var w := {"type": "arrow", "p": from, "v": Vector2.ZERO, "facing": float(a.facing), "power": power, "pal": a.pal, "life": 1.0, "age": 0.0}
	if a.birdmount:
		w["dirv"] = (to - from).normalized()  # shot from the saddle, angled down at the foe
	fx.append(w)
	var n := maxi(3, int(absf(to.x - from.x) / (10.0 if power else 8.0)))
	for i in n:
		w["p"] = from.lerp(to, float(i + 1) / n)
		if power:
			_streak_fx(w["p"] - Vector2(a.facing * 10, 0), 22.0)
		await wait(1)
	w["life"] = 0.0
	if power:
		impact(a, d, true)
	else:
		_light_hit(a, d)
		d.set_pose("hurt")


## Wolf rider far critical: the wolf throws back its head and howls, then
## races in while the rider looses arrow after arrow from its back; a bound,
## and as the wolf lands the rider draws to the ear for one glowing shot.
func anim_howling_hunt(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	for i in 6:
		a.set_pose("ready", {"howl": (i + 1) / 6.0, "maw": 0.8})
		await wait(1)
	fx.append({"type": "roar", "p": a.position + Vector2(dir * 22, -42), "facing": dir, "life": 1.0, "age": 0.0})
	_text_pop("AWOOO!", a.position + Vector2(dir * 14 - 16, -56), Color(0.8, 0.9, 1.0))
	shake = 2.0
	await wait(26)
	a.set_pose("ready", {"maw": 0.3})
	await wait(4)
	# the run, loosing on the move
	a.trail = true
	var tx := d.position.x - dir * 74.0
	var k := 0
	var shots := 0
	while absf(tx - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, tx, 6.0)
		a.set_pose("aim", {"gallop": true, "maw": 0.5})
		if k % 3 == 0:
			_dust(a.position + Vector2(-dir * 8, 0))
		if k % 5 == 2 and shots < 3:
			_loose(a, d, false)
			shots += 1
		k += 1
		await wait(1)
	# the bound
	var x0 := a.position.x
	for i in 14:
		var f := float(i + 1) / 14.0
		a.position.x = x0 + dir * f * 16.0
		a.position.y = GROUND - sin(f * PI) * 22.0
		a.set_pose("aim", {"gallop": true, "maw": 0.7, "draw": 0.4})
		await wait(1)
	a.position.y = GROUND
	a.trail = false
	shake = 3.0
	_dust(a.position + Vector2(dir * 6, 0))
	a.set_pose("aim", {"maw": 0.4, "lunge": -3})
	a.glint = 1.0
	await wait(16)
	a.set_pose("aim", {"draw": 0.0, "nock": false, "maw": 0.4})
	flash = 0.6
	await _loose(a, d, true)
	await wait(24)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Wolf rider close critical: the wolf bounds in and sinks its fangs in,
## worrying the foe twice; it springs back off them, and before it lands the
## rider puts an arrow in point-blank.
func anim_fang_and_arrow(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var tx := d.position.x - dir * (_reach(a, d) - 2.0)
	a.trail = true
	var k := 0
	while absf(tx - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, tx, 9.0)
		a.set_pose("ready", {"gallop": true, "maw": 0.8})
		if k % 3 == 0:
			_dust(a.position + Vector2(-dir * 8, 0))
		k += 1
		await wait(1)
	a.trail = false
	a.set_pose("ready", {"maw": 1.0, "lunge": 8})
	await wait(2)
	a.set_pose("ready", {"maw": 0.1, "lunge": 8})
	_bite_fx(d)
	_light_hit(a, d)
	d.set_pose("hurt")
	await wait(5)
	for j in 2:
		a.set_pose("ready", {"maw": 0.2, "lunge": 8, "dip": 0.8})
		_knock(d, dir, 1.5)
		await wait(4)
		a.set_pose("ready", {"maw": 0.2, "lunge": 7, "dip": -0.3})
		await wait(4)
	_light_hit(a, d)
	# spring back, the bow coming up
	var x0 := a.position.x
	a.glint = 1.0
	for i in 12:
		var f := float(i + 1) / 12.0
		a.position.x = x0 - dir * f * 30.0
		a.position.y = GROUND - sin(f * PI) * 18.0
		a.set_pose("aim", {"gallop": true, "maw": 0.4})
		if i == 6:
			a.set_pose("aim", {"draw": 0.0, "nock": false, "maw": 0.4})
			flash = 0.6
			_loose(a, d, true)
		await wait(1)
	a.position.y = GROUND
	shake = 2.0
	_dust(a.position)
	await wait(28)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


const NOTE_COLS := [Color(0.6, 0.9, 1.0), Color(1.0, 0.85, 0.4), Color(0.85, 0.6, 1.0)]


## A ripple of sound: an arc of rings that travels from p in direction dir
## (0 for a full ring that swells in place).
func _sound_ring(p: Vector2, dir: int, sp: float, col: Color) -> void:
	fx.append({"type": "soundring", "p": p, "r": 4.0, "sp": sp, "dir": dir, "v": Vector2(dir * 90.0, 0), "col": col, "life": 1.0, "age": 0.0})


## Song: music notes leave the lute one after another and bob along a wave to
## the target, each one bursting in a little ring of sound.
func _spell_song(a: Fighter, p: Vector2, big: bool) -> void:
	var from := _eye_pt(a) if a.siren else a.position + Vector2(a.facing * 10, -24)
	var to := p + Vector2(0, -20)
	var n := 6 if big else 3
	var notes := []
	for i in n:
		var nt := {"type": "note", "p": from, "s": 1.6 if big else 1.3, "col": NOTE_COLS[i % 3], "pair": i % 2 == 1,
			"k": -i * 0.22, "ph": rng.randf_range(0.0, TAU), "life": 1.0, "age": 0.0}
		fx.append(nt)
		notes.append(nt)
	_sound_ring(from, a.facing, 50.0, NOTE_COLS[0])
	var done := false
	var fr := 0
	while not done:
		done = true
		fr += 1
		if fr % 8 == 0 and fr < 30:
			_sound_ring(from, a.facing, 50.0, NOTE_COLS[fr / 8 % 3])
		for nt in notes:
			nt["k"] += 0.05
			var k := clampf(nt["k"], 0.0, 1.0)
			nt["p"] = from.lerp(to, k) + Vector2(0, sin(k * TAU * 1.5 + nt["ph"]) * 7.0 * (1.0 - k))
			if nt["k"] < 1.0:
				done = false
			elif nt["life"] > 0.0:
				nt["life"] = 0.0
				_sound_ring(to, 0, 60.0, nt["col"])
				flash = maxf(flash, 0.15)
		await wait(1)


## Bard far critical: she strikes up a tune and a five-line stave unrolls
## from the lute across the field, notes riding it; the rings of sound grow
## louder and wider... then one fortissimo chord and the whole stave bursts on
## the foe.
func anim_crescendo(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	a.set_pose("cast", {"strum": true})
	a.glint = 1.0
	await wait(10)
	await _tween_dim(0.5, 8)
	var from := a.position + Vector2(dir * 10, -24)
	var to := d.position + Vector2(0, -24)
	var stave := {"type": "stave", "x0": from.x, "x1": from.x, "y": from.y, "ph": 0.0, "a": 1.0, "life": 1.0, "age": 0.0}
	fx.append(stave)
	var riders := []
	for i in 30:
		var f := float(i + 1) / 30.0
		stave["x1"] = lerpf(from.x, to.x, f)
		stave["y"] = lerpf(from.y, to.y, f)
		stave["ph"] += 0.25
		if i % 6 == 0:
			var nt := {"type": "note", "p": from, "s": 1.4, "col": NOTE_COLS[(i / 6) % 3], "pair": (i / 6) % 2 == 0, "life": 1.0, "age": 0.0}
			fx.append(nt)
			riders.append([nt, f])
		for r in riders:
			var nt2: Dictionary = r[0]
			var u: float = clampf(f - r[1] + 0.05, 0.0, 1.0) * 1.4
			var xx := lerpf(from.x, to.x, minf(u, f))
			nt2["p"] = Vector2(xx, lerpf(from.y, to.y, minf(u, f)) + sin(xx * 0.08 + stave["ph"]) * 4.0 - 4.0)
		if i % 5 == 0:
			_sound_ring(from, dir, 60.0 + i * 3.0, NOTE_COLS[i % 3])
		await wait(1)
	# louder...
	for j in 3:
		a.set_pose("cast", {"strum": true, "lean": -4 - j * 2})
		_sound_ring(from, dir, 90.0 + j * 30.0, NOTE_COLS[j % 3])
		for r in riders:
			r[0]["s"] = 1.4 + j * 0.4
		shake = 1.0 + j
		await wait(8)
	# fortissimo
	a.set_pose("cast_up", {"strum": true})
	_text_pop("FORTISSIMO!", a.position + Vector2(dir * 10 - 30, -52), Color(1.0, 0.9, 0.5))
	await wait(6)
	for r in riders:
		r[0]["life"] = 0.0
	stave["life"] = 0.0
	flash = 1.0
	shake = 6.0
	for j in 3:
		fx.append({"type": "soundring", "p": to, "r": 4.0 + j * 6.0, "sp": 110.0 + j * 30.0, "dir": 0, "v": Vector2.ZERO,
			"col": NOTE_COLS[j], "life": 1.0, "age": 0.0})
	impact(a, d, true)
	_knock(d, dir, 8.0)
	await wait(28)
	a.set_pose("ready")
	a.stance = "neutral"


## Bard close critical: a sweet lullaby; soft notes drift over the foe, who
## sways, dazed... then she wrenches out a harsh, jangling chord, and the blast
## of discord throws them back.
func anim_discord(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	a.set_pose("cast", {"strum": true})
	_text_pop("LA LA LA", a.position + Vector2(dir * 6 - 18, -46), Color(0.85, 0.75, 1.0))
	var notes := []
	for i in 4:
		var nt := {"type": "note", "p": a.position + Vector2(dir * 10, -26), "s": 1.3, "col": NOTE_COLS[i % 3], "pair": i % 2 == 0,
			"ph": i * 1.6, "life": 1.0, "age": 0.0}
		fx.append(nt)
		notes.append(nt)
	var x0 := d.position.x
	for i in 50:
		for j in notes.size():
			var nt: Dictionary = notes[j]
			var f := clampf((i - j * 6) / 26.0, 0.0, 1.0)
			var tgt := d.position + Vector2(sin(i * 0.12 + nt["ph"]) * 10.0, -44.0 - j * 3.0)
			nt["p"] = (a.position + Vector2(dir * 10, -26)).lerp(tgt, f)
		d.position.x = x0 + sin(i * 0.15) * 2.0
		if i == 22:
			fx.append({"type": "dizzy", "f": d, "dy": -46.0 if d.mounted else -36.0, "life": 1.0, "age": 0.0})
			d.set_pose("hurt")
		await wait(1)
	d.position.x = x0
	await _tween_dim(0.5, 8)
	# the discord
	a.set_pose("cast_up", {"strum": true, "lean": -10})
	a.glint = 1.0
	await wait(8)
	for nt in notes:
		nt["col"] = Color(1.0, 0.3, 0.3)
		nt["s"] = 2.0
	_text_pop("TWANNG!", a.position + Vector2(dir * 18 - 18, -56), Color(1.0, 0.45, 0.4))
	a.set_pose("cast", {"strum": true, "lean": 6})
	flash = 1.0
	shake = 6.0
	for j in 3:
		fx.append({"type": "soundring", "p": a.position + Vector2(dir * 12, -26), "r": 4.0 + j * 5.0, "sp": 120.0 + j * 25.0,
			"dir": dir, "v": Vector2(dir * 160.0, 0), "col": Color(1.0, 0.4 + j * 0.2, 0.35), "life": 1.0, "age": 0.0})
	await wait(5)
	for nt in notes:
		nt["life"] = 0.0
	impact(a, d, true)
	_knock(d, dir, 12.0)
	await wait(28)
	a.set_pose("ready")
	a.stance = "neutral"


const STAR_COLS := [Color(1.0, 0.85, 0.3), Color(1.0, 0.55, 0.8), Color(0.6, 0.85, 1.0)]


## A shower of pink, gold and blue sparkles bursting from p.
func _twinkle(p: Vector2, n: int) -> void:
	for i in n:
		var v := Vector2.from_angle(rng.randf_range(0.0, TAU)) * rng.randf_range(40, 120)
		fx.append({"type": "spark", "p": p, "v": v, "col": STAR_COLS[i % 3], "life": 1.0, "age": 0.0})


## Starlight: spinning stars leave the wand one after another, arc up and
## come down on the target, each one bursting in sparkles.
func _spell_starlight(from: Vector2, p: Vector2, big: bool) -> void:
	var to := p + Vector2(0, -18)
	var n := 6 if big else 3
	var stars := []
	for i in n:
		var st := {"type": "mgstar", "p": from, "r": 3.2 if big else 2.6, "rot": 0.0, "col": STAR_COLS[i % 3],
			"a0": from, "m": (from + to) * 0.5 + Vector2(rng.randf_range(-14, 14), -rng.randf_range(24, 50)),
			"k": -i * 0.2, "life": 1.0, "age": 0.0}
		fx.append(st)
		stars.append(st)
	var done := false
	while not done:
		done = true
		for st in stars:
			st["k"] += 0.06
			var k := clampf(st["k"], 0.0, 1.0)
			var a0: Vector2 = st["a0"]
			var m: Vector2 = st["m"]
			st["p"] = a0.lerp(m, k).lerp(m.lerp(to, k), k)
			st["rot"] += 0.35
			if st["k"] < 1.0:
				done = false
			elif st["life"] > 0.0:
				st["life"] = 0.0
				_twinkle(to, 4)
				flash = maxf(flash, 0.2)
		await wait(1)


## Magical girl far critical: the transformation. Rays of light open behind
## her, she rises spinning as a white silhouette wrapped in ribbons of light,
## and lands in a burst of sparkles, fully powered; then she raises the wand
## and calls down a giant falling star onto the foe.
func anim_starfall_transformation(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var y0 := a.position.y
	var rays := {"type": "mgrays", "p": a.position + Vector2(0, -24), "a": 0.0, "rot": 0.0, "life": 1.0, "age": 0.0}
	fx.append(rays)
	a.set_pose("cast_up")
	a.glint = 1.0
	for i in 12:
		rays["a"] = float(i + 1) / 12.0
		rays["rot"] += 0.03
		await wait(1)
	await _tween_dim(0.5, 8)
	# rise and spin in the ribbons
	var rib := {"type": "mgribbon", "p": a.position, "ph": 0.0, "a": 1.0, "life": 1.0, "age": 0.0}
	fx.append(rib)
	for i in 40:
		var f := float(i + 1) / 40.0
		a.position.y = y0 - sin(f * PI) * 14.0
		rib["p"] = a.position
		rib["ph"] += 0.35
		rays["rot"] += 0.04
		rays["p"] = a.position + Vector2(0, -24)
		a.flash = 1.0
		if i % 4 == 0:
			a.facing = -a.facing
		a.set_pose("cast_up", {"twirl": i * 30.0, "flare": 2.5})
		if i % 5 == 0:
			_twinkle(a.position + Vector2(rng.randf_range(-10, 10), rng.randf_range(-40, -5)), 2)
		await wait(1)
	a.facing = dir
	a.position.y = y0
	rib["life"] = 0.0
	# the reveal
	flash = 1.0
	shake = 2.0
	_twinkle(a.position + Vector2(0, -24), 18)
	a.set_pose("cast", {"twirl": -20.0})
	_text_pop("STARLIGHT!", a.position + Vector2(dir * 8 - 22, -50), Color(1.0, 0.7, 0.9))
	await wait(20)
	for i in 8:
		rays["a"] = 1.0 - float(i + 1) / 8.0
		await wait(1)
	rays["life"] = 0.0
	# the falling star
	a.set_pose("cast_up", {"twirl": -40.0})
	a.glint = 1.0
	await wait(8)
	var to := d.position + Vector2(0, -16)
	var from := Vector2(d.position.x - dir * 70.0, -30.0)
	var big := {"type": "mgstar", "p": from, "r": 11.0, "rot": 0.0, "col": STAR_COLS[0], "life": 1.0, "age": 0.0}
	fx.append(big)
	for i in 20:
		var f := float(i + 1) / 20.0
		big["p"] = from.lerp(to, f * f)
		big["rot"] += 0.25
		if i % 2 == 0:
			fx.append({"type": "spark", "p": big["p"], "v": Vector2(rng.randf_range(-30, 30), rng.randf_range(-40, -10)),
				"col": STAR_COLS[i % 3], "life": 1.0, "age": 0.0})
		await wait(1)
	big["life"] = 0.0
	flash = 1.0
	shake = 6.0
	_twinkle(to, 24)
	impact(a, d, true)
	await wait(26)
	a.set_pose("ready")
	a.stance = "neutral"


## Magical girl close critical: she twirls the wand and traces a heart in the
## air between them; it swells, glows... and bursts into a beam of pink light
## straight through the foe, scattering little hearts.
func anim_heart_burst(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	a.set_pose("cast")
	a.glint = 1.0
	for i in 14:
		a.set_pose("cast", {"twirl": (i + 1) * 40.0})
		if i % 3 == 0:
			_twinkle(a.position + Vector2(dir * 14, -34), 2)
		await wait(1)
	await _tween_dim(0.5, 8)
	var hp := a.position + Vector2(dir * 18, -24)
	var heart := {"type": "mgheart", "p": hp, "s": 0.0, "a": 1.0, "life": 1.0, "age": 0.0}
	fx.append(heart)
	a.set_pose("cast", {"twirl": -30.0})
	for i in 14:
		heart["s"] = 7.0 * sin(float(i + 1) / 14.0 * PI * 0.5)
		if i % 2 == 0:
			_twinkle(hp + Vector2.from_angle(i * 0.9) * 7.0, 1)
		await wait(1)
	_text_pop("HEART...", a.position + Vector2(dir * 8 - 18, -50), Color(1.0, 0.7, 0.9))
	for i in 12:
		heart["s"] = 7.0 + sin(i * 1.1) * 0.8
		await wait(1)
	# the burst
	a.set_pose("cast_up", {"twirl": -60.0})
	_text_pop("BURST!", a.position + Vector2(dir * 30 - 14, -68), Color(1.0, 0.55, 0.8))
	var x1 := d.position.x + dir * 120.0
	var beam := {"type": "mgbeam", "x0": hp.x, "x1": x1, "y": hp.y, "w": 2.0, "a": 1.0, "life": 1.0, "age": 0.0}
	fx.append(beam)
	flash = 1.0
	shake = 5.0
	impact(a, d, true)
	for i in 8:
		var v := Vector2.from_angle(rng.randf_range(0.0, TAU)) * rng.randf_range(30, 70)
		fx.append({"type": "mgheart", "p": d.position + Vector2(0, -18), "s": 2.0, "a": 1.0, "v": v, "decay": 1.2, "life": 1.0, "age": 0.0})
	for i in 24:
		var f := float(i + 1) / 24.0
		beam["w"] = 2.0 + sin(minf(f * 2.0, 1.0) * PI * 0.5) * 6.0 * (1.0 - f * 0.6)
		beam["a"] = 1.0 - maxf(0.0, f - 0.6) / 0.4
		heart["s"] = 7.0 * (1.0 - f)
		await wait(1)
	beam["life"] = 0.0
	heart["life"] = 0.0
	await wait(14)
	a.set_pose("ready")
	a.stance = "neutral"


## A handful of loose feathers drifting down from p.
func _feathers(p: Vector2, n: int, col: Color) -> void:
	for i in n:
		fx.append({"type": "feather", "p": p + Vector2(rng.randf_range(-6, 6), rng.randf_range(-4, 4)),
			"v": Vector2(rng.randf_range(-40, 40), rng.randf_range(-50, -10)), "col": col,
			"ph": rng.randf_range(0.0, TAU), "life": 1.0, "age": 0.0})


## A sword arc centred on a mounted rider's hand height.
func _ride_arc(a: Fighter, from_deg: float, to_deg: float) -> void:
	fx.append({"type": "arc", "c": a.position + Vector2(a.facing * 10, -40), "facing": a.facing,
		"from": from_deg, "to": to_deg, "r": 22.0, "col": Color(0.9, 0.95, 1.0), "life": 1.0, "age": 0.0})


## Bird rider far critical: the bird flares its wings and screeches, sprints
## across in a blur of long legs, then leaps over the foe's guard; the rider
## cuts down as they land, and the talons rake on the way in.
func anim_gale_stride(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var plume := Color("#4a5e8a").lightened(0.2)
	await _crit_charge(a)
	for i in 6:
		a.set_pose("ready", {"flare": (i + 1) / 6.0, "rear": -10.0 * (i + 1) / 6.0})
		await wait(1)
	_text_pop("KREEE!", a.position + Vector2(dir * 18 - 16, -80), Color(1, 0.8, 0.5))
	shake = 2.0
	_feathers(a.position + Vector2(-dir * 2, -32), 6, plume)
	await wait(18)
	a.set_pose("ready", {"flare": 0.3})
	await wait(4)
	# the sprint
	a.trail = true
	var tx := d.position.x - dir * (_reach(a, d) + 30.0)
	var k := 0
	while absf(tx - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, tx, 12.0)
		a.set_pose("ready", {"gallop": true, "lean": 6, "flare": 0.2})
		if k % 3 == 0:
			_dust(a.position + Vector2(-dir * 8, 0))
		k += 1
		await wait(1)
	# the leap, wings beating
	_dust(a.position + Vector2(dir * 4, 0))
	var x0 := a.position.x
	var x1 := d.position.x - dir * (_reach(a, d) - 6.0)
	for i in 14:
		var f := float(i + 1) / 14.0
		a.position.x = lerpf(x0, x1, f)
		a.position.y = GROUND - sin(f * PI) * 28.0
		a.set_pose("windup", {"tuck": true, "flare": 0.5 + 0.5 * sin(f * TAU * 3.0)})
		if i == 6:
			_feathers(a.position + Vector2(0, -30), 4, plume)
		await wait(1)
	a.position.y = GROUND
	a.trail = false
	# land: talons first, then the sword comes down
	a.set_pose("windup", {"rake": 1.0, "flare": 1.0})
	_claw_fx(a, d, true)
	_light_hit(a, d)
	shake = 4.0
	_dust(a.position + Vector2(dir * 6, 0))
	await wait(5)
	a.glint = 1.0
	a.set_pose("slash", {"echo": 3, "flare": 0.6})
	_ride_arc(a, -100, 70)
	impact(a, d, true)
	_feathers(a.position + Vector2(0, -32), 5, plume)
	await wait(24)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Bird rider close critical: three quick pecks of the hooked beak, a talon
## kick that throws the foe up, and the rider's rising cut catches them in the
## air.
func anim_beak_and_blade(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready")
	await wait(4)
	for j in 3:
		for i in 3:
			a.set_pose("ready", {"peck": (i + 1) / 3.0, "lean": -4})
			await wait(1)
		_light_hit(a, d)
		d.set_pose("hurt")
		_sparks(d.position + Vector2(-dir * 4, -24 + j * 3), dir, 2)
		for i in 3:
			a.set_pose("ready", {"peck": 1.0 - (i + 1) / 3.0})
			await wait(1)
		await wait(3)
	# the talon kick
	for i in 4:
		a.set_pose("ready", {"rake": (i + 1) / 4.0, "rear": -10.0 * (i + 1) / 4.0, "flare": (i + 1) / 4.0})
		await wait(1)
	_claw_fx(a, d, false)
	_light_hit(a, d)
	shake = 3.0
	_toss_up(d, 26.0, 26)
	await wait(5)
	# the rising cut
	a.set_pose("lowwind", {"rake": 0.4, "rear": -6})
	a.glint = 1.0
	await wait(4)
	a.set_pose("slash_up", {"echo": 3, "flare": 0.8})
	_ride_arc(a, 80, -100)
	impact(a, d, true)
	_feathers(a.position + Vector2(0, -34), 5, Color("#4a5e8a").lightened(0.2))
	await wait(30)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## One revolver shot from a at d: a muzzle flash, a bullet streak across to
## them (unless it misses), and a jerk of recoil. back: the off-hand gun.
func _bang(a: Fighter, d: Fighter, back: bool, hit: bool) -> void:
	var dir := a.facing
	var mz := a.position + Vector2(dir * 18, -23.0 if back else -20.0)
	sfx("gun", 1.15, -2.0)
	flash = maxf(flash, 0.3)
	shake = maxf(shake, 1.2)
	for i in 5:
		fx.append({"type": "spark", "p": mz, "v": Vector2(dir * rng.randf_range(50, 130), rng.randf_range(-30, 30)),
			"col": Color(1, rng.randf_range(0.6, 0.95), 0.3), "life": 0.6, "age": 0.0})
	fx.append({"type": "puff", "p": mz + Vector2(dir * 3, 0), "v": Vector2(dir * 14, -8), "r": 2.0, "life": 0.6, "age": 0.0})
	var hx := d.position.x - dir * 5.0
	if not hit:
		hx = d.position.x + dir * 30.0
	fx.append({"type": "streak", "p": Vector2((mz.x + hx) * 0.5, mz.y), "len": absf(hx - mz.x), "life": 0.7, "age": 0.0})
	if hit:
		_sparks(Vector2(hx, mz.y), dir, 3)


## Gunslinger's shot: both guns come up level, the front one fires, then the
## second one for the hit.
func _gun_shot(a: Fighter, d: Fighter, outcome: String) -> void:
	a.set_pose("aim")
	await wait(10)
	if outcome == "miss":
		_dodge(d, _away(a, d))
	_bang(a, d, false, outcome != "miss")
	_text_pop("BANG", a.position + Vector2(a.facing * 6 - 10, -40), Color(1, 0.85, 0.5))
	if outcome != "miss":
		d.flash = 0.5
	await wait(5)
	_bang(a, d, true, outcome != "miss")
	if outcome != "miss":
		impact(a, d, false)
	await wait(14)
	a.set_pose("ready")
	a.stance = "neutral"
	await wait(4)


## Gunslinger critical (scene 3): a lightning quick-draw from the hip, and the
## off hand fans the hammer: six shots in a blink, then a twirl of the gun and
## back into the holster.
func anim_fan_the_hammer(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	a.set_pose("idle")
	await wait(14)
	a.glint = 1.0
	await wait(10)
	# the draw
	a.set_pose("aim", {"both": false, "fan": 0.0, "crouch": 4, "stance": 10})
	flash = 0.4
	await wait(3)
	_text_pop("BANG BANG BANG!", a.position + Vector2(dir * 10 - 30, -44), Color(1, 0.85, 0.5))
	for i in 6:
		a.set_pose("aim", {"both": false, "fan": 1.0, "crouch": 4, "stance": 10, "lean": -2})
		_bang(a, d, false, true)
		a.position.x -= dir * 0.6
		if i < 5:
			d.flash = 0.6
			d.set_pose("hurt")
			_knock(d, dir, 2.0)
		await wait(2)
		a.set_pose("aim", {"both": false, "fan": 0.0, "crouch": 4, "stance": 10})
		await wait(2)
	impact(a, d, true)
	await wait(16)
	# the twirl, and back in the holster
	for i in 12:
		a.set_pose("ready", {"arm": 20, "sword": 30 + (i + 1) * 60, "echo": 1})
		await wait(1)
	a.set_pose("idle")
	await wait(10)
	a.stance = "neutral"


## Gunslinger critical (scene 4): high noon. The light turns to a sunset
## orange, a tumbleweed rolls across between them, a long stare... then both
## guns clear leather in one flash and fire together. She blows the smoke
## from the barrel.
func anim_high_noon(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var sun := {"type": "sunset", "a": 0.0, "life": 1.0, "age": 0.0}
	fx.append(sun)
	a.set_pose("idle")
	for i in 16:
		sun["a"] = float(i + 1) / 16.0
		await wait(1)
	var tw := {"type": "tumbleweed", "p": Vector2(-dir * 20.0 + (W if dir < 0 else 0.0), GROUND - 5.0), "spin": 0.0, "life": 1.0, "age": 0.0}
	if dir > 0:
		tw["p"].x = -20.0
	else:
		tw["p"].x = W + 20.0
	fx.append(tw)
	var tx0: float = tw["p"].x
	var tx1: float = W + 20.0 if dir > 0 else -20.0
	for i in 60:
		var f := float(i + 1) / 60.0
		tw["p"] = Vector2(lerpf(tx0, tx1, f), GROUND - 5.0 - absf(sin(f * PI * 5.0)) * 6.0)
		tw["spin"] = f * TAU * 4.0 * dir
		await wait(1)
	tw["life"] = 0.0
	await wait(10)
	a.glint = 1.0
	_text_pop("...", a.position + Vector2(-4, -40), Color(1, 0.9, 0.7))
	await wait(24)
	# the draw: both guns, one flash
	a.set_pose("aim", {"crouch": 3, "stance": 10})
	flash = 1.0
	_bang(a, d, false, true)
	_bang(a, d, true, true)
	_text_pop("BANG!", a.position + Vector2(dir * 8 - 12, -44), Color(1, 0.85, 0.5))
	impact(a, d, true)
	await wait(30)
	# blow the smoke off the barrel
	a.set_pose("ready", {"arm": -50, "sword": -80, "both": false})
	for i in 14:
		if i % 3 == 0:
			fx.append({"type": "puff", "p": a.position + Vector2(dir * 7, -36), "v": Vector2(rng.randf_range(-4, 4), -14), "r": 1.6, "life": 0.7, "age": 0.0})
		await wait(1)
	for i in 12:
		a.set_pose("ready", {"arm": 20, "sword": 30 + (i + 1) * 60, "echo": 1})
		await wait(1)
	a.set_pose("idle")
	for i in 12:
		sun["a"] = 1.0 - float(i + 1) / 12.0
		await wait(1)
	sun["life"] = 0.0
	a.stance = "neutral"


## A crossbow bolt from a to d: loose with a thunk and a kick, the bolt flies
## flat and fast; then the reload (crossbow nose down, foot in the stirrup,
## the string hauled back) unless no_reload.
func _crossbow_shot(a: Fighter, d: Fighter, outcome: String, no_reload: bool = false) -> void:
	var dir := a.facing
	a.set_pose("aim")
	await wait(10)
	a.set_pose("aim", {"spanned": false, "loaded": false})
	shake = maxf(shake, 1.2)
	a.position.x -= dir * 1.5
	var w := {"type": "arrow", "p": a.position + Vector2(dir * 20, -19.0 - (a.hover * 1.35 if a.artificer else 0.0)), "v": Vector2(dir * 475.0, 0),
		"facing": float(dir), "power": false, "siege": false, "pal": a.pal, "life": 1.0, "age": 0.0}
	fx.append(w)
	var dodged := false
	while (d.position.x - w["p"].x) * dir > 6.0:
		if outcome == "miss" and not dodged and absf(d.position.x - w["p"].x) < 75.0:
			_dodge(d, _away(a, d))
			dodged = true
		await wait(1)
	if outcome != "miss":
		w["life"] = 0.0
		impact(a, d, false)
	a.position.x += dir * 1.5
	await wait(6)
	if not no_reload:
		await _span(a, 3)
	a.set_pose("ready")
	await wait(4)


## Reload: nose down with a foot in the stirrup, the string pulled back to the
## nut (cranks of the windlass, each with a click), then a fresh bolt.
func _span(a: Fighter, cranks: int) -> void:
	for i in cranks * 4:
		a.set_pose("ready", {"arm": 70, "sword": 95, "crouch": 6, "lean": 22, "spanned": false, "loaded": false,
			"crank": i * 90.0})
		if i % 4 == 3:
			_text_pop("CLICK", a.position + Vector2(-10, -40 - (i / 4) * 6), Color(0.85, 0.85, 0.9))
		await wait(2)
	a.set_pose("ready", {"arm": 70, "sword": 95, "crouch": 6, "lean": 22, "spanned": true, "loaded": false})
	await wait(6)
	a.set_pose("ready", {"spanned": true, "loaded": true})
	await wait(4)


## Crossbow critical (scene 3): a tall painted pavise is planted in front of
## him; kneeling behind it he cranks the windlass to full draw, rests the
## crossbow on its top and looses a heavy quarrel that pins the foe back.
func anim_pavise_shot(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var pv := {"type": "pavise_wall", "p": a.position + Vector2(dir * 14, 0), "h": 0.0, "facing": dir, "pal": a.pal, "life": 1.0, "age": 0.0}
	fx.append(pv)
	for i in 8:
		pv["h"] = float(i + 1) / 8.0
		await wait(1)
	shake = 2.5
	_dust(pv["p"])
	await wait(8)
	# down behind it, cranking hard
	a.set_pose("aim", {"crouch": 8, "stance": 10, "spanned": false, "loaded": false})
	await wait(6)
	for i in 16:
		a.set_pose("ready", {"arm": 70, "sword": 95, "crouch": 9, "stance": 10, "lean": 24, "spanned": false, "loaded": false,
			"crank": i * 70.0})
		if i % 5 == 4:
			_text_pop("CLICK", a.position + Vector2(-10, -38 - (i / 5) * 6), Color(0.85, 0.85, 0.9))
		await wait(2)
	a.set_pose("aim", {"crouch": 8, "stance": 10, "sword": -4})
	a.glint = 1.0
	await wait(24)
	# the heavy quarrel
	a.set_pose("aim", {"crouch": 8, "stance": 10, "sword": -4, "spanned": false, "loaded": false})
	shake = 4.0
	flash = 0.5
	var w := {"type": "arrow", "p": a.position + Vector2(dir * 22, -19), "v": Vector2(dir * 575.0, 0),
		"facing": float(dir), "power": true, "siege": true, "pal": a.pal, "life": 1.0, "age": 0.0}
	fx.append(w)
	fx.append({"type": "wave", "p": a.position + Vector2(dir * 20, -15), "v": Vector2(dir * 120.0, 0), "facing": dir, "life": 1.0, "age": 0.0})
	while (d.position.x - w["p"].x) * dir > 6.0:
		_streak_fx(w["p"] - Vector2(dir * 12, 0), 24.0)
		await wait(1)
	w["life"] = 0.0
	impact(a, d, true)
	if not d.shielded:
		_knock(d, dir, 16.0)
	await wait(24)
	pv["life"] = 0.0
	await _span(a, 1)
	a.set_pose("ready")
	a.stance = "neutral"


## Crossbow critical (scene 4): he lights a pitch-soaked bolt from a tinder
## pot, takes careful aim through the smoke and looses a fire quarrel that
## streaks across trailing flame and bursts on the foe.
func anim_fire_quarrel(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	a.set_pose("aim", {"sword": 70, "arm": 60})
	await wait(6)
	var tip := a.position + Vector2(dir * 14, -6)
	for i in 14:
		if i % 2 == 0:
			fx.append({"type": "ember", "p": tip + Vector2(rng.randf_range(-2, 2), 0),
				"v": Vector2(rng.randf_range(-10, 10), -rng.randf_range(30, 60)), "r": rng.randf_range(1.5, 2.5), "life": 1.0, "age": 0.0})
		await wait(1)
	_text_pop("FWOOSH", a.position + Vector2(-14, -42), Color(1, 0.7, 0.3))
	a.set_pose("aim")
	a.glint = 1.0
	var aimtip := a.position + Vector2(dir * 26, -21)
	for i in 20:
		if i % 2 == 0:
			fx.append({"type": "ember", "p": aimtip, "v": Vector2(-dir * 10, -rng.randf_range(20, 50)), "r": 1.8, "life": 1.0, "age": 0.0})
		await wait(1)
	# loose
	a.set_pose("aim", {"spanned": false, "loaded": false})
	shake = 2.5
	var w := {"type": "arrow", "p": a.position + Vector2(dir * 20, -19), "v": Vector2(dir * 425.0, 0),
		"facing": float(dir), "power": true, "siege": false, "pal": a.pal, "life": 1.0, "age": 0.0}
	fx.append(w)
	while (d.position.x - w["p"].x) * dir > 6.0:
		fx.append({"type": "ember", "p": w["p"] - Vector2(dir * 8, 0), "v": Vector2(-dir * 20, -rng.randf_range(5, 25)),
			"r": rng.randf_range(1.6, 2.8), "life": 1.0, "age": 0.0})
		await wait(1)
	w["life"] = 0.0
	flash = 0.8
	shake = 5.0
	for i in 16:
		fx.append({"type": "spark", "p": d.position + Vector2(-dir * 4, -20), "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(60, 160),
			"col": Color(1, rng.randf_range(0.4, 0.85), 0.15), "life": 1.0, "age": 0.0})
	_spell_fire(d.position + Vector2(0, -4), true)
	impact(a, d, true)
	await wait(30)
	await _span(a, 1)
	a.set_pose("ready")
	a.stance = "neutral"


## Fusilier far critical: down on one knee for a volley, the smoke rolls out,
## "CHARGE!", and he comes through it at a dead run, bayonet levelled, to
## drive it home.
func anim_fire_and_charge(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready", {"musket": true, "arm": 0, "sword": 0, "lean": 4, "crouch": 8, "stance": 10, "match": true})
	await wait(16)
	var muzzle := a.position + Vector2(dir * 28, -16)
	_muzzle_blast(muzzle, dir, true)
	_text_pop("BOOM!", muzzle + Vector2(dir * 6 - 10, -20), Color(1, 0.8, 0.4))
	for i in 4:
		fx.append({"type": "puff", "p": muzzle + Vector2(dir * (8 + i * 8), rng.randf_range(-4, 2)),
			"v": Vector2(dir * 10, -6), "r": 4.0, "life": 1.0, "age": 0.0})
	var hit_x := d.position.x - dir * 6.0
	fx.append({"type": "streak", "p": Vector2((muzzle.x + hit_x) * 0.5, muzzle.y - 4), "len": absf(hit_x - muzzle.x), "life": 1.0, "age": 0.0})
	_light_hit(a, d)
	d.set_pose("hurt")
	await wait(16)
	# fix... CHARGE!
	a.set_pose("ready")
	_text_pop("CHARGE!", a.position + Vector2(-16, -42), Color(1, 0.85, 0.5))
	a.glint = 1.0
	await wait(12)
	var tx := d.position.x - dir * (_reach(a, d) - 4.0)
	var k := 0
	while absf(tx - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, tx, 9.0)
		a.set_pose("charge", {"stance": 6 if k % 2 == 0 else 13, "crouch": 4 if k % 2 == 0 else 6})
		if k % 3 == 0:
			_dust(a.position + Vector2(-dir * 4, 0))
		k += 1
		await wait(1)
	a.set_pose("thrust", {"echo": 3})
	a.position.x += dir * 4.0
	_streak_fx(a.position + Vector2(dir * 28, -17), 30.0)
	impact(a, d, true)
	await wait(24)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Fusilier close critical: a butt-stroke to the jaw with the musket stock, a
## low sweep that takes the foe off their feet, and the bayonet driven down.
func anim_butt_and_bayonet(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	# butt-stroke: stock swung up and forward into the jaw
	a.set_pose("ready", {"arm": 120, "sword": 30, "lean": -6})
	await wait(6)
	a.set_pose("ready", {"arm": -30, "sword": 160, "lean": 22, "stance": 12, "echo": 1})
	_light_hit(a, d)
	shake = 3.0
	d.set_pose("hurt", {"lean": -24})
	fx.append({"type": "dizzy", "f": d, "dy": -46.0 if d.mounted else -36.0, "life": 1.0, "age": 0.0})
	await wait(12)
	# the low sweep
	a.set_pose("ready", {"arm": 100, "sword": -170, "lean": 10, "crouch": 7})
	await wait(5)
	a.set_pose("ready", {"arm": 60, "sword": 170, "lean": 30, "crouch": 8, "stance": 13, "echo": 2})
	_light_hit(a, d)
	_dust(d.position)
	var hefty := _hefty(d)
	if not hefty:
		d.set_pose("fallen")
	else:
		d.set_pose("hurt", {"lean": -30})
	await wait(12)
	# the bayonet driven down
	var y0 := a.position.y
	for i in 6:
		a.position.y = y0 - sin(float(i + 1) / 6.0 * PI * 0.5) * 10.0
		a.set_pose("windup", {"arm": -100, "sword": -60})
		await wait(1)
	a.glint = 1.0
	await wait(4)
	for i in 3:
		a.position.y = lerpf(y0 - 10.0, y0, float(i + 1) / 3.0)
		a.set_pose("ready", {"arm": 60, "sword": 60 if not hefty else 20, "lean": 30, "crouch": 6, "echo": 3})
		await wait(1)
	a.position.y = y0
	impact(a, d, true)
	await wait(24)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Violet occult flames licking up from around a point.
func _occult_flames(p: Vector2, n: int, spread: float) -> void:
	for i in n:
		fx.append({"type": "ember", "p": p + Vector2(rng.randf_range(-spread, spread), rng.randf_range(-3, 2)),
			"v": Vector2(rng.randf_range(-15, 15), -rng.randf_range(40, 110)), "r": rng.randf_range(1.6, 3.6),
			"col": Color(0.7, 0.35, 1.0), "life": 1.0, "age": 0.0})


## Occult: a seal flares on the ground under the foe and violet fire pours
## up out of it.
func _spell_occult(p: Vector2, big: bool) -> void:
	fx.append({"type": "groundseal", "p": p, "r": 14.0 if big else 11.0, "rot": 0.0, "col": Color(0.75, 0.4, 1.0),
		"life": 1.0, "age": 0.0})
	await wait(8)
	for i in (12 if big else 8):
		_occult_flames(p, 3 if big else 2, 9.0)
		await wait(1)


## Occultist far critical: the grimoire opens and he begins the rite
## ("VENI..."); the world darkens and a summoning seal draws itself under
## the foe, runes rising off it. "VENI!" A vast shadow hand reaches up out of
## the seal, closes round them, squeezes, and crushes.
func anim_the_summoning(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("cast")
	a.glint = 1.0
	_text_pop("VENI...", a.position + Vector2(dir * 4 - 14, -50), Color(0.8, 0.6, 1.0))
	await _tween_dim(0.6, 16)
	var seal := {"type": "groundseal", "p": d.position, "r": 2.0, "rot": 0.0, "col": Color(0.75, 0.4, 1.0),
		"hold": true, "life": 1.0, "age": 0.0}
	fx.append(seal)
	for i in 24:
		seal["r"] = lerpf(2.0, 22.0, (i + 1) / 24.0)
		if i % 3 == 0:
			fx.append({"type": "spark", "p": d.position + Vector2(rng.randf_range(-18, 18), 0),
				"v": Vector2(0, -rng.randf_range(40, 80)), "col": Color(0.8, 0.55, 1.0), "life": 1.0, "age": 0.0})
		await wait(1)
	_text_pop("VENI!", a.position + Vector2(dir * 4 - 12, -58), Color(0.9, 0.7, 1.0))
	a.set_pose("cast_up")
	shake = 3.0
	var hand := {"type": "shadowhand", "p": d.position + Vector2(0, 1), "rise": 0.0, "grip": 0.0, "life": 1.0, "age": 0.0}
	fx.append(hand)
	for i in 14:
		var f := float(i + 1) / 14.0
		hand["rise"] = 1.0 - (1.0 - f) * (1.0 - f)
		if i % 2 == 0:
			_occult_flames(d.position, 2, 10.0)
		await wait(1)
	await wait(8)
	for i in 8:
		hand["grip"] = (i + 1) / 8.0
		await wait(1)
	d.set_pose("hurt")
	_light_hit(a, d)
	for k in 2:
		await wait(10)
		shake = 3.0
		d.flash = 0.6
		d.set_pose("hurt")
		_occult_flames(d.position + Vector2(0, -16), 4, 8.0)
	await wait(10)
	impact(a, d, true)
	shake = 8.0
	_occult_flames(d.position + Vector2(0, -10), 24, 12.0)
	for i in 10:
		var f2 := float(i + 1) / 10.0
		hand["rise"] = 1.0 - f2
		hand["grip"] = 1.0 - f2 * 0.3
		await wait(1)
	hand["life"] = 0.0
	seal["hold"] = false
	await wait(24)
	a.set_pose("ready")
	await _tween_dim(0.0, 12)


## Occultist close critical: he tears a page out of the grimoire; it catches
## violet fire in his fingers, he flings it onto the foe's chest where it
## sticks, and "...BURN." It goes up in a burst of violet flame.
func anim_forbidden_page(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("cast")
	await wait(10)
	_text_pop("RIIP", a.position + Vector2(dir * 8 - 10, -46), Color(0.92, 0.86, 0.7))
	var pg := {"type": "page", "p": a.position + Vector2(dir * 10, -26), "rot": 0.0, "burn": 0.0, "life": 1.0, "age": 0.0}
	fx.append(pg)
	a.set_pose("ready", {"arm": -30})
	for i in 18:
		pg["burn"] = (i + 1) / 18.0 * 0.5
		pg["p"] += Vector2(0, -0.3)
		pg["rot"] = sin(i * 0.4) * 0.3
		if i % 3 == 0:
			_occult_flames(pg["p"], 1, 2.0)
		await wait(1)
	# flung onto the foe
	a.set_pose("cast", {"lean": 14, "stance": 11})
	var p0: Vector2 = pg["p"]
	var p1 := d.position + Vector2(-dir * 3, -22)
	for i in 7:
		pg["p"] = p0.lerp(p1, (i + 1) / 7.0)
		pg["rot"] = (i + 1) * 0.9 * dir
		await wait(1)
	pg["rot"] = 0.0
	_light_hit(a, d)
	d.set_pose("hurt")
	await wait(6)
	_text_pop("...BURN.", a.position + Vector2(dir * 4 - 18, -50), Color(0.85, 0.6, 1.0))
	for i in 22:
		pg["burn"] = 0.5 + (i + 1) / 22.0 * 0.5
		pg["p"] = d.position + Vector2(-dir * 3, -22)
		if i % 2 == 0:
			_occult_flames(pg["p"], 1, 3.0)
		await wait(1)
	pg["life"] = 0.0
	flash = 1.0
	impact(a, d, true)
	shake = 7.0
	_occult_flames(p1, 30, 10.0)
	await wait(26)
	a.set_pose("ready")
	await _tween_dim(0.0, 12)


## Monk far critical: a long pull from the abbey's ale jug ("GLUG GLUG"),
## "AHH!", the jug tossed over his shoulder to smash; then he hitches up his
## habit, charges and lands one enormous haymaker.
func anim_holy_spirits(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready", {"jug": true})
	await wait(10)
	a.set_pose("idle", {"jug": true, "swig": true, "lean": -14})
	_text_pop("GLUG GLUG", a.position + Vector2(dir * 4 - 20, -48), Color(1.0, 0.85, 0.5))
	await wait(30)
	a.set_pose("ready", {"lean": 8})
	_text_pop("AHH!", a.position + Vector2(dir * 4 - 10, -56), Color(1.0, 0.9, 0.6))
	var jg := {"type": "jug", "p": a.position + Vector2(-dir * 2, -30), "spin": 0.0, "life": 1.0, "age": 0.0}
	fx.append(jg)
	var j0: Vector2 = jg["p"]
	var j1 := Vector2(a.position.x - dir * 40.0, GROUND - 2.0)
	for i in 14:
		var f := float(i + 1) / 14.0
		jg["p"] = j0.lerp(j1, f) - Vector2(0, sin(f * PI) * 18.0)
		jg["spin"] = -f * TAU * 1.5 * dir
		await wait(1)
	jg["life"] = 0.0
	for i in 10:
		fx.append({"type": "spark", "p": j1, "v": Vector2(rng.randf_range(-60, 60), -rng.randf_range(30, 100)),
			"col": Color(0.65, 0.38, 0.22) if i % 2 == 0 else Color(1.0, 0.85, 0.45), "life": 1.0, "age": 0.0})
	a.glint = 1.0
	shake = 2.0
	await wait(10)
	# the charge
	var tx := d.position.x - dir * _reach(a, d)
	var k := 0
	while (tx - a.position.x) * dir > 0.5:
		a.position.x = move_toward(a.position.x, tx, 6.0)
		a.set_pose("run" if (k / 3) % 2 == 0 else "run2", {"flare": 2.0})
		if k % 6 == 0:
			_dust(a.position)
		k += 1
		await wait(1)
	# the haymaker
	a.set_pose("windup", {"arm": 150, "lean": -10})
	await wait(7)
	a.set_pose("thrust", {"echo": 3})
	_streak_fx(a.position + Vector2(dir * 16, -22), 18.0)
	impact(a, d, true)
	_knock(d, dir, 8.0)
	shake = 8.0
	await wait(26)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Monk close critical: six punches, each counted off in Roman numerals,
## then a gathered breath and the seventh, an uppercut that lifts the foe off
## their feet. "VII!"
func anim_seven_penances(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var nums := ["I", "II", "III", "IV", "V", "VI"]
	# one count over the foe's head, ticking up with each blow
	var tp := d.position + Vector2(-dir * 6 - 6, -46)
	var tally := {"type": "text", "s": "", "p": tp, "col": Color(1.0, 0.9, 0.6), "life": 1.0, "age": 0.0}
	fx.append(tally)
	for i in 6:
		a.set_pose("slash" if i % 2 == 0 else "thrust", {"echo": 2, "arm": -6.0 + (i % 3) * 6.0})
		tally["s"] = nums[i]
		tally["p"] = tp
		tally["life"] = 1.0
		_sparks(d.position + Vector2(-dir * 5, -20 + rng.randf_range(-5, 5)), dir, 3)
		d.flash = 0.5
		d.set_pose("hurt")
		shake = 1.5
		await wait(5)
		a.set_pose("ready")
		await wait(2)
	a.set_pose("thrust_wind", {"crouch": 8})
	a.glint = 1.0
	await wait(12)
	a.set_pose("flick", {"echo": 3})
	tally["s"] = "VII!"
	tally["p"] = tp + Vector2(0, -16)
	tally["life"] = 1.0
	tally["col"] = Color(1.0, 0.8, 0.3)
	impact(a, d, true)
	if not _hefty(d):
		await _toss_up(d, 30.0, 20)
	await wait(22)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## A point in a's node space (what the "grab" and "rope" pose keys take).
func _node_pt(a: Fighter, p: Vector2) -> Vector2:
	return Vector2((p.x - a.position.x) * a.facing, p.y - a.position.y) / (Fighter.S * a.size)


## Gaze: the eye fixes on the foe and a ray of golden light lances out.
func _spell_gaze(a: Fighter, p: Vector2, big: bool) -> void:
	var from := _fist_pt(a)
	var to := p + Vector2(-a.facing * 3, -18)
	var w := 3.0 if big else 2.0
	var bm := {"type": "beam", "a": from, "b": from, "w": w, "col": Color(1.0, 0.75, 0.2), "hold": true, "life": 1.0, "age": 0.0}
	fx.append(bm)
	for i in 5:
		bm["b"] = from.lerp(to, (i + 1) / 5.0)
		await wait(1)
	for i in (14 if big else 9):
		bm["w"] = w + sin(i * 1.7) * 0.7
		if i % 2 == 0:
			fx.append({"type": "spark", "p": to, "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(40, 100),
				"col": Color(1.0, 0.85, 0.4), "life": 1.0, "age": 0.0})
		await wait(1)
	bm["hold"] = false


## Gazer far critical: the world dims and the great eye opens wide; light
## pours into it from all around until the iris blazes, then a withering ray
## burns across the field and holds on the foe, ash streaming off them.
func anim_withering_gaze(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("cast", {"stare": 0.0})
	_text_pop("...", a.position + Vector2(-4, -60), Color(1.0, 0.85, 0.4))
	await _tween_dim(0.75, 12)
	for i in 30:
		a.set_pose("cast", {"stare": (i + 1) / 30.0})
		var ep := _fist_pt(a)
		var ang := rng.randf() * TAU
		fx.append({"type": "spark", "p": ep + Vector2.from_angle(ang) * rng.randf_range(18, 30),
			"v": -Vector2.from_angle(ang) * rng.randf_range(70, 120), "col": Color(1.0, 0.8, 0.3), "life": 0.8, "age": 0.0})
		await wait(1)
	a.glint = 1.0
	shake = 4.0
	flash = 0.8
	var from := _fist_pt(a)
	var bm := {"type": "beam", "a": from, "b": from, "w": 3.0, "col": Color(1.0, 0.7, 0.15), "hold": true, "life": 1.0, "age": 0.0}
	fx.append(bm)
	var to := d.position + Vector2(-dir * 3, -20.0 if not d.mounted else -32.0)
	for i in 5:
		bm["b"] = from.lerp(to, (i + 1) / 5.0)
		bm["w"] = 3.0 + i
		await wait(1)
	d.set_pose("hurt")
	for i in 36:
		to = d.position + Vector2(-dir * 3, -20.0 if not d.mounted else -32.0)
		bm["b"] = to
		bm["w"] = 7.0 + sin(i * 1.3) * 1.5
		shake = maxf(shake, 2.0)
		d.flash = 0.6 if i % 4 < 2 else 0.0
		if i % 2 == 0:
			fx.append({"type": "spark", "p": to + Vector2(rng.randf_range(-6, 6), rng.randf_range(-10, 10)),
				"v": Vector2(dir * rng.randf_range(10, 50), -rng.randf_range(30, 90)),
				"col": Color(0.55, 0.5, 0.48) if i % 4 == 0 else Color(1.0, 0.6, 0.2), "life": 1.0, "age": 0.0})
		if i % 9 == 0:
			_knock(d, dir, 2.0)
		await wait(1)
	impact(a, d, true)
	bm["hold"] = false
	for i in 16:
		fx.append({"type": "spark", "p": d.position + Vector2(rng.randf_range(-8, 8), -rng.randf_range(4, 34)),
			"v": Vector2(rng.randf_range(-10, 10), -rng.randf_range(20, 60)), "col": Color(0.5, 0.46, 0.44), "life": 1.0, "age": 0.0})
	await wait(28)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Gazer close critical: the front tentacles whip out and coil round the
## foe, reel them up to the eye ("SKREEE!"), and hold them there while rings
## of light roll out of the iris; the foe sags, spellbound, and the eye
## flares point-blank before it lets them drop.
func anim_stare_down(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var hefty := _hefty(d)
	var dy := -30.0 if d.mounted else -16.0
	var start := a.position + Vector2(dir * 8, -16)
	for i in 6:
		a.set_pose("ready", {"grab": _node_pt(a, start.lerp(d.position + Vector2(0, dy), (i + 1) / 6.0))})
		await wait(1)
	_light_hit(a, d)
	d.set_pose("hurt")
	await wait(8)
	var d0 := d.position
	var near := Vector2(a.position.x + dir * 27.0, GROUND - 10.0)
	if hefty:
		near = Vector2(lerpf(d0.x, a.position.x, 0.3), GROUND)
	_text_pop("SKREEE!", a.position + Vector2(dir * 4 - 18, -62), Color(1.0, 0.8, 0.4))
	for i in 14:
		var f := float(i + 1) / 14.0
		d.position = d0.lerp(near, f * f * (3.0 - 2.0 * f))
		d.set_pose("hurt")
		a.set_pose("ready", {"grab": _node_pt(a, d.position + Vector2(0, dy))})
		await wait(1)
	var hy := {"type": "hypno", "p": _fist_pt(a), "r": 4.0, "rot": 0.0, "hold": true, "life": 1.0, "age": 0.0}
	fx.append(hy)
	await _tween_dim(0.5, 8)
	for i in 40:
		a.set_pose("cast", {"grab": _node_pt(a, d.position + Vector2(0, dy)), "stare": (i + 1) / 40.0})
		hy["p"] = _fist_pt(a)
		hy["r"] = lerpf(4.0, 16.0, (i + 1) / 40.0)
		if i == 18:
			d.set_pose("hurt", {"lean": -8, "arm": 100, "sword": 140})
			fx.append({"type": "dizzy", "f": d, "dy": -46.0 if d.mounted else -36.0, "life": 1.0, "age": 0.0})
		await wait(1)
	flash = 1.0
	shake = 5.0
	var from := _fist_pt(a)
	var bm := {"type": "beam", "a": from, "b": d.position + Vector2(-dir * 2, dy - 2.0), "w": 9.0, "col": Color(1.0, 0.75, 0.2),
		"life": 1.0, "age": 0.0}
	fx.append(bm)
	impact(a, d, true)
	hy["hold"] = false
	await wait(10)
	a.set_pose("ready")
	if not hefty:
		var y0 := d.position.y
		for i in 6:
			d.position.y = lerpf(y0, GROUND, (i + 1) / 6.0)
			await wait(1)
		d.position.y = GROUND
		shake = 2.0
		_dust(d.position)
	await wait(24)
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Landsknecht far critical: the drum rolls ("RUM-PUM-PUM!") and he stamps
## in time with the great sword on his shoulder, bellows, and charges; at
## the foe he whirls the zweihander round in a full turn, cut and rising
## cut, and the pay comes pouring out ("DOUBLE PAY!").
func anim_double_pay(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	_text_pop("RUM-PUM-PUM!", a.position + Vector2(dir * 4 - 26, -60), Color(1.0, 0.85, 0.5))
	for i in 4:
		a.set_pose("idle", {"arm": -110, "sword": -140, "stance": 4 + (i % 2) * 4, "lean": 0})
		shake = 1.2
		_dust(a.position + Vector2(dir * (2 if i % 2 == 0 else -4), 0))
		await wait(9)
	_text_pop("FOR DOUBLE PAY!", a.position + Vector2(dir * 4 - 34, -66), Color(1.0, 0.75, 0.3))
	a.set_pose("crit_ready", {"arm": -110, "sword": -140})
	await wait(14)
	a.trail = true
	a.set_pose("charge", {"arm": -120, "sword": -150})
	var target_x := d.position.x - dir * (_reach(a, d) + 2.0)
	while absf(target_x - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, target_x, 7.0)
		await wait(1)
	a.trail = false
	a.set_pose("windup", {"echo": 1})
	await wait(4)
	a.set_pose("slash", {"echo": 3})
	_arc(a, -80, 70, 26, Color(1, 0.9, 0.6))
	_light_hit(a, d)
	d.set_pose("hurt")
	await wait(5)
	# the turn: round he goes with the blade
	a.facing = -dir
	a.set_pose("slash", {"lean": 10, "echo": 2})
	await wait(3)
	a.facing = dir
	a.set_pose("lowwind", {"echo": 1})
	await wait(4)
	a.set_pose("slash_up", {"echo": 3})
	_arc(a, 80, -90, 26, Color(1, 0.9, 0.6))
	impact(a, d, true)
	for i in 14:
		fx.append({"type": "coin", "p": d.position + Vector2(rng.randf_range(-4, 4), -22),
			"v": Vector2(rng.randf_range(-70, 70), -rng.randf_range(90, 170)), "spin": rng.randf() * TAU, "life": 1.0, "age": 0.0})
	_text_pop("DOUBLE PAY!", a.position + Vector2(dir * 4 - 26, -62), Color(1.0, 0.85, 0.3))
	await wait(30)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Landsknecht close critical: he tosses the zweihander up, catches it by
## the blade ("MORDHAU!"), steps in and brings the crossguard down on the
## foe like a war hammer; then flips it back and leans on it, point down.
func anim_mordhau(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready", {"arm": -30, "sword": -90})
	await wait(6)
	# the flip
	for i in 8:
		a.set_pose("ready", {"arm": -40, "sword": -90 + (i + 1) * 22.5, "mord": i >= 4})
		await wait(1)
	a.glint = 1.0
	_text_pop("MORDHAU!", a.position + Vector2(dir * 4 - 20, -60), Color(1.0, 0.85, 0.5))
	a.set_pose("windup", {"mord": true})
	await wait(14)
	# a step in: the cross only reaches half as far as the point
	var x1 := d.position.x - dir * 24.0
	if (x1 - a.position.x) * dir > 0.0:
		for i in 4:
			a.position.x = lerpf(a.position.x, x1, 0.5 if i < 3 else 1.0)
			await wait(1)
	a.set_pose("slash", {"mord": true, "echo": 2})
	await wait(1)
	_text_pop("CLANG!", d.position + Vector2(-16, -52), Color(1, 1, 0.8))
	for i in 10:
		fx.append({"type": "spark", "p": d.position + Vector2(0, -30), "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(50, 120),
			"col": Color(1, 1, 0.8), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	shake = 8.0
	fx.append({"type": "dizzy", "f": d, "dy": -46.0 if d.mounted else -36.0, "life": 1.0, "age": 0.0})
	await wait(20)
	# flip it back and lean on it
	for i in 4:
		a.set_pose("ready", {"arm": 20, "sword": 65 - (i + 1) * 40, "mord": i < 2})
		await wait(1)
	a.set_pose("idle", {"arm": 70, "sword": 90, "lean": 6})
	await wait(28)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Roughly where the cowboy's gun hand is: aim from it.
func _cow_aim(a: Fighter, d: Fighter) -> float:
	var h := a.position + Vector2(a.facing * 8, -46)
	var to := d.position + Vector2(0, -22.0 if not d.mounted else -34.0)
	return rad_to_deg(atan2(to.y - h.y, absf(to.x - h.x) + 0.01))


## One shot from the cowboy's six-shooter: a flash at the muzzle and a
## tracer down to the foe (or past them).
func _cow_bang(a: Fighter, d: Fighter, hit: bool) -> void:
	var dir := a.facing
	var mz := _whip_tip(a)
	sfx("gun", 1.1, -2.0)
	flash = maxf(flash, 0.3)
	shake = maxf(shake, 1.2)
	for i in 5:
		fx.append({"type": "spark", "p": mz, "v": Vector2(dir * rng.randf_range(50, 130), rng.randf_range(-30, 30)),
			"col": Color(1, rng.randf_range(0.6, 0.95), 0.3), "life": 0.6, "age": 0.0})
	fx.append({"type": "puff", "p": mz + Vector2(dir * 3, 0), "v": Vector2(dir * 14, -8), "r": 2.0, "life": 0.6, "age": 0.0})
	var to := d.position + Vector2(-dir * 5, -22.0 if not d.mounted else -34.0)
	if not hit:
		to = d.position + Vector2(dir * 30, -30)
	fx.append({"type": "tracer", "a": mz, "b": to, "life": 1.0, "age": 0.0})
	if hit:
		_sparks(to, dir, 3)


## The cowboy's shot: the six-shooter comes up from the saddle, one shot,
## the kick of the recoil.
func _cow_shot(a: Fighter, d: Fighter, outcome: String) -> void:
	var ang := _cow_aim(a, d)
	a.set_pose("aim", {"sword": ang, "arm": ang})
	await wait(10)
	if outcome == "miss":
		_dodge(d, _away(a, d))
	_cow_bang(a, d, outcome != "miss")
	_text_pop("BANG", a.position + Vector2(a.facing * 6 - 10, -62), Color(1, 0.85, 0.5))
	a.set_pose("aim", {"sword": ang - 30, "arm": ang - 12})
	if outcome != "miss":
		impact(a, d, false)
	await wait(4)
	a.set_pose("aim", {"sword": ang, "arm": ang})
	await wait(14)
	a.set_pose("ready")
	a.stance = "neutral"
	await wait(4)


## A twirl of the six-shooter round the finger, and back in the holster.
func _cow_twirl(a: Fighter) -> void:
	for i in 12:
		a.set_pose("ready", {"arm": 20, "sword": 30 + (i + 1) * 60, "echo": 1})
		await wait(1)
	a.set_pose("idle")


## Cowboy critical (scene 3): the horse rears ("YEEHAW!"), the lasso spins
## up overhead and sails out over the foe; the horse sits back on its haunches,
## the rope snaps taut and the foe is yanked off their feet and flung down
## in front of the horse, and the six-shooter finishes it.
func anim_rope_and_ride(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	for i in 8:
		a.set_pose("ready", {"rear": -(i + 1) * 3.0})
		await wait(1)
	_text_pop("YEEHAW!", a.position + Vector2(dir * 4 - 18, -76), Color(1, 0.85, 0.5))
	await wait(12)
	for i in 6:
		a.set_pose("ready", {"rear": -24.0 + (i + 1) * 4.0})
		await wait(1)
	shake = 2.0
	_dust(a.position + Vector2(dir * 12, 0))
	await _tween_dim(0.5, 10)
	a.set_pose("ready", {"rope": "twirl"})
	await wait(40)
	var dy := -34.0 if d.mounted else -20.0
	var h0 := a.position + Vector2(dir * 10, -52)
	var tgt := d.position + Vector2(0, dy)
	for i in 12:
		var f := float(i + 1) / 12.0
		var pt := h0.lerp(tgt, f) - Vector2(0, sin(f * PI) * 22.0)
		a.set_pose("thrust", {"rope": _node_pt(a, pt), "loop": lerpf(5.5, 3.8, f), "sag": 0.0})
		await wait(1)
	for i in 4:
		a.set_pose("thrust", {"rope": _node_pt(a, tgt + Vector2(0, i)), "loop": lerpf(3.8, 2.8, (i + 1) / 4.0), "sag": 0.0})
		await wait(1)
	_light_hit(a, d)
	d.set_pose("hurt")
	await wait(8)
	var hefty := _hefty(d)
	for i in 6:
		a.set_pose("ready", {"rope": _node_pt(a, d.position + Vector2(0, dy)), "loop": 2.8, "sag": 0.0, "rear": -(i + 1) * 3.5})
		await wait(1)
	var d0 := d.position
	var land := a.position.x + dir * 48.0
	if hefty:
		land = lerpf(d0.x, a.position.x, 0.25)
	for i in 16:
		var f := float(i + 1) / 16.0
		d.position = Vector2(lerpf(d0.x, land, f), GROUND - (0.0 if hefty else sin(f * PI) * 30.0))
		d.set_pose("hurt" if hefty else "dodge")
		a.set_pose("ready", {"rope": _node_pt(a, d.position + Vector2(0, dy)), "loop": 2.8, "sag": 1.0 + f * 3.0, "rear": -21.0 + f * 21.0})
		if hefty and i % 3 == 0:
			_dust(d.position)
		await wait(1)
	d.position.y = GROUND
	d.set_pose("hurt")
	shake = 4.0
	_dust(d.position)
	await wait(6)
	var ang := _cow_aim(a, d)
	a.set_pose("aim", {"sword": ang, "arm": ang})
	await wait(8)
	flash = 1.0
	_cow_bang(a, d, true)
	_text_pop("BANG!", a.position + Vector2(dir * 8 - 12, -64), Color(1, 0.85, 0.5))
	impact(a, d, true)
	a.set_pose("aim", {"sword": ang - 30, "arm": ang - 12})
	await wait(4)
	a.set_pose("aim", {"sword": ang, "arm": ang})
	await wait(24)
	await _cow_twirl(a)
	await wait(10)
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Cowboy critical (scene 4): "HEADS OR TAILS?" A coin flicked high off the
## thumb; the six-shooter tracks it up and fires. PING! The bullet glances
## off the coin and comes down into the foe. A breath of smoke off the barrel.
func anim_ricochet(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	a.set_pose("idle")
	await wait(10)
	a.glint = 1.0
	_text_pop("HEADS OR TAILS?", Vector2(clampf(a.position.x - 32.0, 4.0, W - 66.0), a.position.y - 74.0), Color(1, 0.85, 0.5))
	await _tween_dim(0.5, 10)
	await wait(10)
	var coin := {"type": "coin", "p": a.position + Vector2(dir * 10, -46), "v": Vector2(dir * 18.0, -200.0), "spin": 0.0, "life": 1.0, "age": 0.0}
	fx.append(coin)
	a.set_pose("ready", {"arm": -40})
	await wait(6)
	for i in 26:
		var cp: Vector2 = coin["p"]
		var hp := a.position + Vector2(dir * 8, -50)
		var ang := maxf(-85.0, rad_to_deg(atan2(cp.y - hp.y, absf(cp.x - hp.x) + 0.01)))
		a.set_pose("aim", {"sword": ang, "arm": maxf(ang, -70.0)})
		await wait(1)
	var c2: Vector2 = coin["p"]
	coin["life"] = 0.0
	var mz := _whip_tip(a)
	flash = 0.6
	shake = 1.5
	fx.append({"type": "tracer", "a": mz, "b": c2, "life": 1.0, "age": 0.0})
	fx.append({"type": "puff", "p": mz, "v": Vector2(0, -10), "r": 2.0, "life": 0.6, "age": 0.0})
	_text_pop("PING!", c2 + Vector2(-10, -14), Color(1, 1, 0.7))
	for i in 12:
		fx.append({"type": "spark", "p": c2, "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(40, 110),
			"col": Color(1.0, 0.85, 0.3) if i % 2 == 0 else Color(1, 1, 1), "life": 1.0, "age": 0.0})
	await wait(4)
	var to := d.position + Vector2(-dir * 3, -22.0 if not d.mounted else -34.0)
	fx.append({"type": "tracer", "a": c2, "b": to, "life": 1.0, "age": 0.0})
	flash = 1.0
	impact(a, d, true)
	await wait(26)
	a.set_pose("ready", {"arm": -50, "sword": -80})
	for i in 14:
		if i % 3 == 0:
			fx.append({"type": "puff", "p": _whip_tip(a), "v": Vector2(rng.randf_range(-4, 4), -14), "r": 1.6, "life": 0.7, "age": 0.0})
		await wait(1)
	await _cow_twirl(a)
	await wait(10)
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Adventurer far critical: the whip lashes up and wraps round a bough
## overhead; she leaps, swings down across the field on it boots first into
## the foe, lets go at the bottom of the arc and lands in a crouch.
func anim_swing_across(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var A := Vector2(d.position.x - dir * 24.0, 34.0)
	var bough := {"type": "bough", "p": A, "facing": float(dir), "life": 1.0, "age": 0.0}
	fx.append(bough)
	await wait(8)
	var GO := Vector2(dir * 2.0, -34.0)  # the whip hand while hanging, from the feet
	var L := GROUND - 2.0 + GO.y - A.y
	var s0 := (A.x - a.position.x) * dir / L
	if s0 > 0.9:
		# too far to reach in one swing: run in first
		s0 = 0.9
		var rx := A.x - dir * L * s0
		a.set_pose("run")
		while absf(rx - a.position.x) > 0.5:
			a.position.x = move_toward(a.position.x, rx, 5.0)
			a.set_pose("run" if int(a.position.x / 10.0) % 2 == 0 else "run2")
			await wait(1)
	s0 = maxf(s0, 0.3)
	var th0 := asin(s0)
	a.set_pose("windup")
	await wait(6)
	for i in 3:
		a.set_pose("slash_up", {"lash": 0.5 + 0.2 * i, "aim": _node_pt(a, A)})
		await wait(1)
	a.set_pose("slash_up", {"wrap": _node_pt(a, A)})
	_text_pop("HYAH!", a.position + Vector2(dir * 4 - 12, -56), Color(1, 0.85, 0.5))
	for i in 6:
		fx.append({"type": "spark", "p": A, "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(30, 80),
			"col": Color(0.5, 0.35, 0.2), "life": 1.0, "age": 0.0})
	shake = 1.5
	await wait(12)
	# the leap up onto the arc
	var p0 := a.position
	var g0 := A + Vector2(-dir * sin(th0), cos(th0)) * L - GO
	for i in 8:
		var f := float(i + 1) / 8.0
		a.position = p0.lerp(g0, f) - Vector2(0, sin(f * PI) * 6.0)
		a.set_pose("jump", {"wrap": _node_pt(a, A)})
		await wait(1)
	# the swing
	a.trail = true
	var n := 16
	for i in n:
		var f := float(i + 1) / n
		var th := lerpf(th0, 0.0, f * f * (3.0 - 2.0 * f))
		a.position = A + Vector2(-dir * sin(th), cos(th)) * L - GO
		if th > 0.2:
			a.set_pose("jump", {"wrap": _node_pt(a, A), "kick": 0.5, "kang": 40.0})
		else:
			a.set_pose("jump", {"wrap": _node_pt(a, A), "kick": 1.0, "kang": 5.0, "lean": -14})
		await wait(1)
	impact(a, d, true)
	_text_pop("WHAM!", d.position + Vector2(-14, -50), Color(1, 1, 0.8))
	a.set_pose("jump", {"wrap": _node_pt(a, A), "kick": 1.0, "kang": 5.0, "lean": -14})
	await wait(3)
	a.trail = false
	# she rebounds off the kick, swinging back up, then lets go
	for i in 8:
		var f := float(i + 1) / 8.0
		var th := 0.4 * sin(f * PI * 0.5)
		a.position = A + Vector2(-dir * sin(th), cos(th)) * L - GO
		a.set_pose("jump", {"wrap": _node_pt(a, A)})
		await wait(1)
	a.set_pose("jump", {"lash": 0.2})
	var y0 := a.position.y
	for i in 7:
		var f := float(i + 1) / 7.0
		a.position.y = lerpf(y0, GROUND, f * f)
		a.position.x -= dir * 1.0
		await wait(1)
	a.position.y = GROUND
	bough["fade"] = true
	a.set_pose("crouch_low", {"lash": 0.0})
	_dust(a.position)
	await wait(14)
	a.set_pose("ready")
	await wait(16)
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Adventurer close critical: "GOT YOU!" The whip wraps round the foe; she
## hauls back hard and the unwinding whip spins them like a top; while
## they reel, one big crack.
func anim_spin_the_top(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("windup")
	await wait(5)
	for i in 3:
		a.set_pose("slash", {"lash": 0.5 + 0.2 * i, "aim": _wrap_pt(a, d)})
		await wait(1)
	a.set_pose("slash", {"wrap": _wrap_pt(a, d)})
	_light_hit(a, d)
	d.set_pose("hurt")
	_text_pop("GOT YOU!", a.position + Vector2(dir * 4 - 18, -58), Color(1, 0.85, 0.5))
	await wait(12)
	a.set_pose("ready", {"lean": -16, "stance": 10, "arm": 150, "sword": 170, "wrap": _wrap_pt(a, d)})
	await wait(5)
	a.set_pose("ready", {"lean": -22, "stance": 12, "arm": 165, "sword": 175, "lash": 0.35, "wang": 175.0})
	shake = 2.0
	var f0 := d.facing
	for i in 28:
		d.facing = 1 if (i / 2) % 2 == 0 else -1
		d.set_pose("dodge" if i % 4 < 2 else "hurt")
		if i % 3 == 0:
			fx.append({"type": "spark", "p": d.position + Vector2(rng.randf_range(-8, 8), -1),
				"v": Vector2(rng.randf_range(-70, 70), -rng.randf_range(10, 40)), "col": Color(0.78, 0.65, 0.42), "life": 1.0, "age": 0.0})
		await wait(1)
	d.facing = f0
	d.set_pose("hurt", {"lean": -10})
	fx.append({"type": "dizzy", "f": d, "dy": -46.0 if d.mounted else -36.0, "life": 1.0, "age": 0.0})
	a.set_pose("windup")
	a.glint = 1.0
	await wait(8)
	for i in 3:
		a.set_pose("slash", {"lash": 0.45 + 0.18 * i, "echo": 2})
		await wait(1)
	a.set_pose("slash", {"lash": 1.0, "crack": true, "echo": 3})
	await wait(1)
	_sparks(_whip_tip(a), dir, 8)
	impact(a, d, true)
	await wait(28)
	a.set_pose("ready", {"lash": 0.0})
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Kobold far critical: "YIP YIP YIP!" Three more kobolds come scurrying in
## from all sides and the whole pack mobs the foe, stabbing in turn; the last
## leaps on top, and then they scatter, the real one hopping back home.
func anim_kobold_swarm(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready")
	_text_pop("YIP YIP YIP!", a.position + Vector2(dir * 4 - 26, -44), Color(1.0, 0.7, 0.35))
	await wait(14)
	var tx := d.position.x
	var x0 := a.position.x
	var starts := [Vector2(clampf(tx + dir * 110.0, -20.0, W + 20.0), GROUND), Vector2(clampf(tx + dir * 80.0, -20.0, W + 20.0), GROUND),
		Vector2(clampf(x0 - dir * 70.0, -20.0, W + 20.0), GROUND)]
	var spots := [Vector2(tx + dir * 15.0, GROUND), Vector2(tx + dir * 25.0, GROUND), Vector2(tx - dir * 26.0, GROUND)]
	var cl := []
	for i in 3:
		var sp: Vector2 = starts[i]
		cl.append({"pos": sp, "pose": _pose_of(a, "run"), "facing": 1 if tx > sp.x else -1, "a": 1.0})
	a.clones = cl
	var a0 := a.position
	var a1 := Vector2(tx - dir * 15.0, GROUND)
	for i in 18:
		var f := float(i + 1) / 18.0
		var rp := "run" if (i / 3) % 2 == 0 else "run2"
		for k in 3:
			cl[k]["pos"] = (starts[k] as Vector2).lerp(spots[k], f)
			cl[k]["pose"] = _pose_of(a, rp)
		a.position = a0.lerp(a1, f)
		a.set_pose(rp)
		await wait(1)
	for k in 3:
		cl[k]["pose"] = _pose_of(a, "ready")
	a.set_pose("ready")
	await wait(4)
	# the mob: everyone stabs in turn, round and round
	for r in 2:
		for k in 4:
			if k < 3:
				cl[k]["pose"] = _pose_of(a, "thrust", {"echo": 1})
			else:
				a.set_pose("thrust", {"echo": 1})
			_light_hit(a, d)
			d.set_pose("hurt")
			await wait(3)
			if k < 3:
				cl[k]["pose"] = _pose_of(a, "ready")
			else:
				a.set_pose("ready")
	_text_pop("STAB STAB!", d.position + Vector2(-20, -44), Color(1, 1, 0.8))
	# one leaps on the foe's head and they all go in together
	var top: Dictionary = cl[1]
	var tp0: Vector2 = top["pos"]
	for i in 6:
		var f := float(i + 1) / 6.0
		top["pos"] = tp0.lerp(Vector2(tx + dir * 3.0, GROUND - 30.0), f) - Vector2(0, sin(f * PI) * 8.0)
		top["pose"] = _pose_of(a, "jump")
		await wait(1)
	for k in 3:
		cl[k]["pose"] = _pose_of(a, "plunge" if k == 1 else "thrust", {"echo": 2})
	a.set_pose("thrust", {"echo": 2})
	impact(a, d, true)
	await wait(14)
	# scatter
	_text_pop("YIP!", a.position + Vector2(-6, -40), Color(1.0, 0.7, 0.35))
	var from := []
	for k in 3:
		from.append(cl[k]["pos"])
		cl[k]["facing"] = 1 if (starts[k] as Vector2).x > (from[k] as Vector2).x else -1
	var a2 := a.position
	a.facing = -dir
	for i in 18:
		var f := float(i + 1) / 18.0
		var rp2 := "run" if (i / 3) % 2 == 0 else "run2"
		for k in 3:
			var pk: Vector2 = (from[k] as Vector2).lerp(starts[k], f)
			pk.y = minf(pk.y, GROUND) if k != 1 else lerpf(GROUND - 30.0, GROUND, minf(1.0, f * 3.0))
			cl[k]["pos"] = Vector2((from[k] as Vector2).lerp(starts[k], f).x, pk.y)
			cl[k]["pose"] = _pose_of(a, rp2)
		a.position = a2.lerp(Vector2(x0, GROUND), f)
		a.set_pose(rp2)
		await wait(1)
	a.clones = []
	a.position = Vector2(x0, GROUND)
	a.facing = dir
	a.set_pose("ready")
	await wait(12)
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Kobold close critical: a handful of dirt flung in the foe's eyes ("HEH
## HEH!"), a dive between their legs, three quick stabs from behind, a hop
## up for one in the back, and a scamper back round.
func anim_dirty_trick(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var x0 := a.position.x
	await _crit_charge(a)
	a.set_pose("lowwind")
	await wait(8)
	a.set_pose("slash_up")
	for i in 16:
		fx.append({"type": "spark", "p": a.position + Vector2(dir * 8, -14),
			"v": Vector2(dir * rng.randf_range(90, 180), -rng.randf_range(30, 110)), "col": Color(0.6, 0.45, 0.25), "life": 1.0, "age": 0.0})
	_text_pop("HEH HEH!", a.position + Vector2(dir * 4 - 16, -40), Color(1.0, 0.7, 0.35))
	await wait(4)
	d.flash = 0.4
	d.set_pose("hurt", {"lean": -18, "arm": -60})
	await wait(12)
	# through the legs
	var x1 := clampf(d.position.x + dir * 20.0, 14.0, W - 14.0)
	a.trail = true
	a.set_pose("crit_dash", {"crouch": 8, "lean": 60})
	while absf(x1 - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, x1, 8.0)
		await wait(1)
	a.trail = false
	a.facing = -dir
	a.set_pose("ready")
	await wait(4)
	for i in 3:
		a.set_pose("thrust", {"echo": 1})
		_light_hit(a, d)
		d.set_pose("hurt")
		if i == 0:
			_text_pop("STAB STAB STAB!", d.position + Vector2(-30, -46), Color(1, 1, 0.8))
		await wait(4)
		a.set_pose("ready")
		await wait(2)
	# the hop and the one in the back
	for i in 5:
		a.position.y = GROUND - sin((i + 1) / 5.0 * PI * 0.5) * 14.0
		a.set_pose("jump")
		await wait(1)
	a.set_pose("plunge", {"echo": 2})
	impact(a, d, true)
	for i in 5:
		a.position.y = lerpf(GROUND - 14.0, GROUND, (i + 1) / 5.0)
		await wait(1)
	a.position.y = GROUND
	await wait(16)
	# and back round the long way, with a hop over
	var p0 := a.position
	a.facing = dir
	a.set_pose("jump")
	for i in 16:
		var f := float(i + 1) / 16.0
		a.position = Vector2(lerpf(p0.x, x0, f), GROUND - sin(f * PI) * 34.0)
		await wait(1)
	a.position.y = GROUND
	a.set_pose("ready")
	await wait(10)
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Lord far critical: the royal spear raised high, a ring of light ("FOR THE
## REALM!"); hurled the length of the field trailing gold, it runs the foe
## through, and comes back to his hand in a flash.
func anim_sovereign_lance(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready", {"arm": -110, "sword": -85})
	_text_pop("FOR THE REALM!", a.position + Vector2(dir * 4 - 28, -62), Color(1.0, 0.9, 0.5))
	for i in 20:
		var ang := float(i) / 20.0 * TAU
		fx.append({"type": "spark", "p": _fist_pt(a) + Vector2.from_angle(ang) * 10.0, "v": -Vector2.from_angle(ang) * 30.0,
			"col": Color(1.0, 0.88, 0.4), "life": 0.8, "age": 0.0})
		await wait(1)
	a.glint = 1.0
	await wait(6)
	a.set_pose("thrust_wind", {"lean": -10})
	await wait(10)
	a.set_pose("thrust", {"noweapon": true, "echo": 2})
	shake = 2.0
	var w := {"type": "javelin", "p": a.position + Vector2(dir * 16, -22), "v": Vector2(dir * 410.0, 0), "facing": float(dir), "pal": a.pal, "life": 1.0, "age": 0.0}
	fx.append(w)
	while (d.position.x - w["p"].x) * dir > 6.0:
		fx.append({"type": "spark", "p": w["p"] - Vector2(dir * 14, rng.randf_range(-1, 1)), "v": Vector2(-dir * 20, rng.randf_range(-15, 15)),
			"col": Color(1.0, 0.85, 0.35), "life": 0.7, "age": 0.0})
		await wait(1)
	impact(a, d, true)
	for i in 14:
		fx.append({"type": "spark", "p": d.position + Vector2(0, -20), "v": Vector2(dir * rng.randf_range(40, 140), rng.randf_range(-70, 70)),
			"col": Color(1.0, 0.9, 0.5), "life": 1.0, "age": 0.0})
	await wait(4)
	w["life"] = 0.0
	await wait(14)
	# it returns: a flash of gold and the spear is in his hand again
	flash = 0.5
	a.set_pose("ready")
	a.glint = 1.0
	for i in 10:
		fx.append({"type": "spark", "p": a.position + Vector2(dir * 6, -22), "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(30, 70),
			"col": Color(1.0, 0.9, 0.5), "life": 0.8, "age": 0.0})
	await wait(24)
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Lord close critical: "KNEEL!" A low sweep of the shaft takes the foe's
## legs and drops them to one knee; he vaults up on the spear and drives it
## down on them.
func anim_royal_decree(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	_text_pop("KNEEL!", a.position + Vector2(dir * 4 - 12, -60), Color(1.0, 0.9, 0.5))
	a.set_pose("lowwind")
	await wait(8)
	a.set_pose("slash", {"sword": 110, "arm": 70, "crouch": 7, "echo": 2})
	fx.append({"type": "arc", "c": a.position + Vector2(dir * 10, -6), "facing": dir, "from": 40.0, "to": 150.0,
		"r": 18.0, "col": Color(1.0, 0.9, 0.6), "life": 1.0, "age": 0.0})
	_light_hit(a, d)
	d.set_pose("hurt", {"crouch": 8, "lean": 24, "stance": 9})
	shake = 2.0
	_dust(d.position)
	await wait(14)
	# the vault
	var p0 := a.position
	var p1 := Vector2(d.position.x - dir * 14.0, GROUND - 30.0)
	a.set_pose("jump", {"sword": -70, "arm": -70})
	for i in 10:
		var f := float(i + 1) / 10.0
		a.position = p0.lerp(p1, f) - Vector2(0, sin(f * PI) * 8.0)
		await wait(1)
	a.glint = 1.0
	await wait(4)
	a.set_pose("plunge", {"echo": 3, "sword": 75})
	for i in 4:
		a.position.y = lerpf(GROUND - 30.0, GROUND - 6.0, (i + 1) / 4.0)
		await wait(1)
	impact(a, d, true)
	for i in 12:
		fx.append({"type": "spark", "p": d.position + Vector2(0, -16), "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(40, 120),
			"col": Color(1.0, 0.9, 0.5), "life": 1.0, "age": 0.0})
	await wait(6)
	for i in 4:
		a.position.y = lerpf(GROUND - 6.0, GROUND, (i + 1) / 4.0)
		await wait(1)
	a.position.y = GROUND
	a.set_pose("ready")
	await wait(24)
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Pharaoh far critical: the sceptre raised ("BEHOLD!"), the sky darkens and
## a cloud of locusts pours off the ankh, sweeps across the field and
## swallows the foe, biting and biting, before it lifts away.
func anim_plague_of_locusts(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready", {"arm": -105, "sword": -90})
	_text_pop("BEHOLD!", a.position + Vector2(dir * 4 - 14, -62), Color(1.0, 0.85, 0.4))
	await _tween_dim(0.65, 12)
	var sw := {"type": "swarm", "p": _fist_pt(a), "r": 2.0, "n": 50, "hold": true, "life": 1.0, "age": 0.0}
	fx.append(sw)
	for i in 24:
		sw["r"] = lerpf(2.0, 14.0, (i + 1) / 24.0)
		sw["p"] = _fist_pt(a) + Vector2(0, -4)
		await wait(1)
	a.set_pose("thrust", {"sword": 0})
	var s0: Vector2 = sw["p"]
	var s1 := d.position + Vector2(0, -20)
	for i in 20:
		var f := float(i + 1) / 20.0
		sw["p"] = s0.lerp(s1, f) - Vector2(0, sin(f * PI) * 16.0)
		sw["r"] = lerpf(14.0, 18.0, f)
		await wait(1)
	for i in 40:
		sw["p"] = d.position + Vector2(0, -20)
		if i % 8 == 0:
			_light_hit(a, d)
			d.set_pose("hurt" if (i / 8) % 2 == 0 else "dodge")
		await wait(1)
	impact(a, d, true)
	sw["hold"] = false
	for i in 20:
		sw["p"] += Vector2(0, -2.0)
		sw["r"] += 1.5
		await wait(1)
	a.set_pose("ready")
	await wait(16)
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Pharaoh close critical: "SLEEP." A gold sarcophagus rises from the sand
## behind the foe, its lid swung open; strips of linen stream from the ankh
## and haul them inside; the lid slams (CLANG); a long moment; it opens
## again and they stagger out, and the coffin sinks back into the sand.
func anim_eternal_rest(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var hefty := _hefty(d)
	a.set_pose("crit_ready", {"arm": -105, "sword": -90})
	_text_pop("SLEEP.", a.position + Vector2(dir * 4 - 12, -62), Color(1.0, 0.85, 0.4))
	var cx := clampf(d.position.x + dir * 16.0, 16.0, W - 16.0)
	var sc := {"type": "sarco", "p": Vector2(cx, GROUND + 50.0), "open": 1.0, "side": float(dir), "life": 1.0, "age": 0.0}
	if hefty:
		sc["p"] = Vector2(d.position.x, GROUND + 50.0)
		sc["open"] = 0.0
	fx.append(sc)
	for i in 16:
		sc["p"] = Vector2(sc["p"].x, lerpf(GROUND + 50.0, GROUND, (i + 1) / 16.0))
		if i % 2 == 0:
			_dust(Vector2(sc["p"].x, GROUND))
		shake = maxf(shake, 1.5)
		await wait(1)
	await wait(8)
	if hefty:
		# too big to put away: the coffin topples onto them instead
		a.set_pose("thrust", {"sword": 0})
		for i in 6:
			sc["p"] = Vector2(sc["p"].x, GROUND - 6.0 * (i + 1) / 6.0)
			await wait(1)
		impact(a, d, true)
		_text_pop("CLANG!", d.position + Vector2(-14, -58), Color(1, 1, 0.8))
	else:
		# the linen
		a.set_pose("thrust", {"sword": 0})
		var strips := []
		for k in 3:
			var ln := {"type": "linen", "a": _fist_pt(a), "b": _fist_pt(a), "hold": true, "life": 1.0, "age": 0.0}
			strips.append(ln)
			fx.append(ln)
		for i in 8:
			for k in 3:
				strips[k]["a"] = _fist_pt(a)
				strips[k]["b"] = (_fist_pt(a) as Vector2).lerp(d.position + Vector2(0, -10.0 - k * 7.0), (i + 1) / 8.0)
			await wait(1)
		_light_hit(a, d)
		d.set_pose("hurt", {"arm": 90, "sword": 100, "lean": 0})
		await wait(8)
		var d0 := d.position
		for i in 10:
			d.position.x = lerpf(d0.x, cx, (i + 1) / 10.0)
			for k in 3:
				strips[k]["a"] = _fist_pt(a)
				strips[k]["b"] = d.position + Vector2(0, -10.0 - k * 7.0)
			await wait(1)
		for k in 3:
			strips[k]["hold"] = false
		# the lid slams
		for i in 6:
			sc["open"] = 1.0 - (i + 1) / 6.0
			await wait(1)
		d.alpha = 0.0
		shake = 5.0
		flash = 0.4
		_text_pop("CLANG!", Vector2(cx - 14, GROUND - 64), Color(1, 1, 0.8))
		await wait(30)
		impact(a, d, true)
		for i in 3:
			shake = 3.0
			await wait(8)
		# out they come
		for i in 6:
			sc["open"] = (i + 1) / 6.0
			await wait(1)
		d.alpha = 1.0
		d.set_pose("hurt")
		var d1 := d.position
		for i in 8:
			d.position.x = lerpf(d1.x, d0.x, (i + 1) / 8.0)
			await wait(1)
	await wait(14)
	# and back into the sand
	for i in 14:
		sc["p"] = Vector2(sc["p"].x, lerpf(GROUND, GROUND + 50.0, (i + 1) / 14.0))
		if i % 3 == 0:
			_dust(Vector2(sc["p"].x, GROUND))
		await wait(1)
	sc["life"] = 0.0
	a.set_pose("ready")
	await wait(12)
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Purge: a cross of light over the target and white pillars falling round it.
func _spell_purge(p: Vector2, big: bool) -> void:
	fx.append({"type": "holycross", "p": p + Vector2(0, -22), "life": 1.0, "age": 0.0})
	for i in (3 if big else 2):
		fx.append({"type": "pillar", "x": p.x + rng.randf_range(-7, 7), "life": 1.0, "age": 0.0})
		await wait(3)
	for i in (18 if big else 10):
		fx.append({"type": "spark", "p": p + Vector2(rng.randf_range(-8, 8), -rng.randf_range(4, 30)),
			"v": Vector2(rng.randf_range(-30, 30), -rng.randf_range(20, 60)), "col": Color(1.0, 0.92, 0.6), "life": 1.0, "age": 0.0})
	flash = 0.4 if big else 0.2
	await wait(8)


## Exorcist far critical: the rituale opens ("IN NOMINE..."); the world
## darkens and a gold seal writes itself under the foe. "BEGONE!" The thing
## inside them is dragged out, a black wraith with burning eyes, shrieking;
## a great cross of light falls on it and it bursts apart.
func anim_rite_of_banishment(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("cast")
	a.glint = 1.0
	_text_pop("IN NOMINE...", a.position + Vector2(dir * 4 - 24, -50), Color(1.0, 0.92, 0.6))
	await _tween_dim(0.65, 16)
	var seal := {"type": "groundseal", "p": d.position, "r": 2.0, "rot": 0.0, "col": Color(1.0, 0.85, 0.4),
		"hold": true, "life": 1.0, "age": 0.0}
	fx.append(seal)
	for i in 22:
		seal["r"] = lerpf(2.0, 20.0, (i + 1) / 22.0)
		if i % 3 == 0:
			fx.append({"type": "spark", "p": d.position + Vector2(rng.randf_range(-16, 16), 0),
				"v": Vector2(0, -rng.randf_range(40, 80)), "col": Color(1.0, 0.9, 0.5), "life": 1.0, "age": 0.0})
		await wait(1)
	_text_pop("BEGONE!", a.position + Vector2(dir * 4 - 14, -58), Color(1.0, 0.95, 0.7))
	a.set_pose("cast_up")
	d.set_pose("hurt", {"lean": -24, "arm": -70})
	d.flash = 0.6
	shake = 3.0
	var sd := {"type": "shade", "p": d.position + Vector2(0, -18), "rise": 0.0, "hold": true, "life": 1.0, "age": 0.0}
	fx.append(sd)
	for i in 30:
		var f := float(i + 1) / 30.0
		sd["rise"] = minf(1.0, f * 2.0)
		sd["p"] = d.position + Vector2(sin(i * 0.7) * 2.0, -18.0 - f * 26.0)
		if i % 6 == 0:
			_light_hit(a, d)
			d.set_pose("hurt" if (i / 6) % 2 == 0 else "dodge")
		await wait(1)
	_text_pop("SKREEEE!", sd["p"] + Vector2(-20, -26), Color(0.8, 0.5, 1.0))
	await wait(10)
	fx.append({"type": "holycross", "p": sd["p"] + Vector2(0, -4), "life": 1.0, "age": 0.0})
	for i in 3:
		fx.append({"type": "pillar", "x": d.position.x + (i - 1) * 9.0, "life": 1.0, "age": 0.0})
	flash = 1.0
	shake = 7.0
	sd["hold"] = false
	for i in 26:
		fx.append({"type": "spark", "p": sd["p"], "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(40, 140),
			"col": Color(0.35, 0.12, 0.5) if i % 2 == 0 else Color(1.0, 0.92, 0.6), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	seal["hold"] = false
	await wait(26)
	a.set_pose("ready")
	await _tween_dim(0.0, 12)


## Exorcist close critical: holy water flicked from the fingers three times
## (it hisses and steams where it lands), then he steps in and presses the
## open rituale to the foe's brow: "BEGONE!" A cross of light throws them back.
func anim_asperges(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready", {"arm": -40})
	_text_pop("ASPERGES ME...", a.position + Vector2(dir * 4 - 28, -50), Color(0.75, 0.9, 1.0))
	await wait(14)
	for k in 3:
		a.set_pose("cast", {"arm": -50.0 + k * 30.0, "open": false, "lean": 6})
		var from := a.position + Vector2(dir * 10, -26)
		for i in 7:
			var to := d.position + Vector2(rng.randf_range(-6, 6), -rng.randf_range(12, 30))
			fx.append({"type": "spark", "p": from, "v": (to - from) * rng.randf_range(2.4, 3.2), "col": Color(0.7, 0.9, 1.0), "life": 1.0, "age": 0.0})
		await wait(4)
		a.set_pose("ready", {"arm": -40})
		await wait(3)
	d.flash = 0.7
	_light_hit(a, d)
	d.set_pose("hurt", {"lean": -16})
	_text_pop("HSSSS!", d.position + Vector2(-16, -50), Color(0.85, 0.95, 1.0))
	for i in 16:
		fx.append({"type": "spark", "p": d.position + Vector2(rng.randf_range(-7, 7), -rng.randf_range(8, 30)),
			"v": Vector2(rng.randf_range(-10, 10), -rng.randf_range(20, 45)), "col": Color(0.9, 0.95, 1.0, 0.8), "life": 1.0, "age": 0.0})
		if i % 2 == 0:
			await wait(1)
	await wait(8)
	# in close, the book to the brow
	var x0 := a.position.x
	var tx := d.position.x - dir * 15.0
	if (tx - x0) * dir > 0.0:
		for i in 6:
			a.position.x = lerpf(x0, tx, (i + 1) / 6.0)
			a.set_pose("run" if i % 2 == 0 else "run2")
			await wait(1)
	a.set_pose("cast", {"arm": -25, "lean": 14, "stance": 10})
	a.glint = 1.0
	_text_pop("BEGONE!", a.position + Vector2(dir * 4 - 14, -58), Color(1.0, 0.95, 0.7))
	await wait(12)
	flash = 1.0
	fx.append({"type": "holycross", "p": d.position + Vector2(0, -24), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	shake = 6.0
	var d0 := d.position.x
	d.set_pose("hurt", {"lean": -26})
	for i in 8:
		d.position.x = lerpf(d0, d0 + dir * 14.0, sin((i + 1) / 8.0 * PI * 0.5))
		await wait(1)
	await wait(18)
	for i in 8:
		d.position.x = lerpf(d0 + dir * 14.0, d0, (i + 1) / 8.0)
		await wait(1)
	d.position.x = d0
	a.set_pose("ready")
	await wait(6)
	await _tween_dim(0.0, 12)


## Mounted samurai far critical: the tachi goes home in its scabbard, the
## horse rears, and he gallops at the foe with his hand on the hilt. One white
## frame and he is already past them with the blade out; he reins in, flicks
## it clean and sheathes, and only when the guard clicks home does the cut open.
func anim_riding_draw(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _sheathe(a, 2)
	for i in 8:
		a.set_pose("idle", {"rear": -38.0 * (i + 1) / 8.0})
		await wait(1)
	shake = 1.5
	await wait(10)
	for i in 5:
		a.set_pose("idle", {"rear": -38.0 + (i + 1) * 7.6})
		await wait(1)
	a.trail = true
	await _tween_dim(0.6, 6)
	var stop := d.position.x - dir * 64.0
	while (stop - a.position.x) * dir > 0.5:
		var xp := a.position.x
		a.position.x = move_toward(a.position.x, stop, 9.0)
		a.set_pose("iai", {"gallop": true})
		_streak_fx(Vector2((xp + a.position.x) * 0.5, GROUND - 24), 14.0)
		await wait(1)
	a.glint = 1.0
	await wait(3)
	var x0 := a.position.x
	var x1 := clampf(d.position.x + dir * 58.0, 24.0, W - 24.0)
	flash = 1.0
	a.position.x = x1
	a.set_pose("iai_cut", {"gallop": true})
	fx.append({"type": "streak", "p": Vector2((x0 + x1) * 0.5, GROUND - 26), "len": absf(x1 - x0), "life": 1.0, "age": 0.0})
	await wait(8)
	for i in 10:
		a.position.x = clampf(a.position.x + dir * (10 - i) * 0.5, 20.0, W - 20.0)
		a.set_pose("iai_cut", {"rear": -i * 2.4})
		await wait(1)
	a.trail = false
	a.set_pose("flick")
	await wait(16)
	await _sheathe(a, 6)
	a.glint = 0.6
	fx.append({"type": "slice", "p": d.position + Vector2(0, -19), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	await wait(24)
	a.set_pose("idle")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Mounted samurai close critical: "HAAH!" The horse rears up over the foe
## and its forehooves strike twice; it comes down with him cutting from high
## overhead, then wheels round for a rising backhand cut.
func anim_hoof_and_blade(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	_text_pop("HAAH!", a.position + Vector2(dir * 4 - 10, -66), Color(1.0, 0.7, 0.6))
	for i in 8:
		a.set_pose("ready", {"rear": -44.0 * (i + 1) / 8.0, "arm": -80, "sword": -110})
		await wait(1)
	shake = 1.5
	for k in 2:
		a.set_pose("ready", {"rear": -32.0, "arm": -80, "sword": -110})
		_light_hit(a, d)
		d.set_pose("hurt")
		_dust(d.position)
		await wait(6)
		a.set_pose("ready", {"rear": -44.0, "arm": -80, "sword": -110})
		await wait(5)
	a.glint = 1.0
	await wait(4)
	for i in 4:
		a.set_pose("ready", {"rear": -44.0 * (1.0 - (i + 1) / 4.0), "arm": -80, "sword": -110})
		await wait(1)
	a.set_pose("slash", {"echo": 2})
	_arc(a, -110, 80, 26, Color.WHITE)
	fx.append({"type": "cut", "p": d.position + Vector2(0, -20), "life": 1.0, "age": 0.0})
	_light_hit(a, d)
	shake = 3.0
	_dust(a.position)
	await wait(12)
	# the horse wheels about
	for k in 2:
		a.facing = -dir
		a.set_pose("ready", {"gallop": true})
		await wait(3)
		a.facing = dir
		a.set_pose("ready", {"gallop": true})
		await wait(3)
	a.set_pose("slash_up", {"echo": 2})
	_arc(a, 100, -100, 25, Color(0.85, 0.95, 1.0))
	fx.append({"type": "slice", "p": d.position + Vector2(0, -19), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	await wait(24)
	await _sheathe(a, 5)
	a.set_pose("idle")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Druid far critical: the staff raised ("RISE!") and driven into the earth;
## something ripples under the ground to the foe, and thorned roots burst up
## round them, coil in and crush, then sink back.
func anim_grasping_roots(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready", {"arm": -100, "sword": -90})
	_text_pop("RISE!", a.position + Vector2(dir * 4 - 10, -62), Color(0.7, 1.0, 0.5))
	await _tween_dim(0.55, 12)
	a.set_pose("plunge", {"sword": 90, "arm": 60})
	shake = 3.0
	_dust(a.position + Vector2(dir * 8, 0))
	await wait(6)
	var x0 := a.position.x + dir * 10.0
	for i in 16:
		var xr := lerpf(x0, d.position.x, (i + 1) / 16.0)
		if i % 2 == 0:
			_dust(Vector2(xr, GROUND))
		fx.append({"type": "spark", "p": Vector2(xr, GROUND - 1), "v": Vector2(rng.randf_range(-20, 20), -rng.randf_range(30, 70)),
			"col": Color(0.45, 0.32, 0.18), "life": 0.8, "age": 0.0})
		shake = maxf(shake, 1.0)
		await wait(1)
	var rt := {"type": "roots", "p": d.position, "grow": 0.0, "squeeze": 0.0, "life": 1.0, "age": 0.0}
	fx.append(rt)
	shake = 4.0
	for i in 10:
		var f := float(i + 1) / 10.0
		rt["grow"] = 1.0 - (1.0 - f) * (1.0 - f)
		await wait(1)
	d.set_pose("hurt", {"arm": 80, "sword": 90})
	_light_hit(a, d)
	for i in 18:
		rt["squeeze"] = (i + 1) / 18.0
		if i % 6 == 5:
			d.flash = 0.5
			shake = 2.0
			d.set_pose("hurt", {"arm": 80, "sword": 90, "lean": -6 if i % 12 == 5 else 6})
		await wait(1)
	impact(a, d, true)
	for i in 12:
		fx.append({"type": "spark", "p": d.position + Vector2(rng.randf_range(-10, 10), -rng.randf_range(6, 36)),
			"v": Vector2(rng.randf_range(-50, 50), -rng.randf_range(10, 60)), "col": Color(0.4, 0.75, 0.3), "life": 1.0, "age": 0.0})
	await wait(18)
	for i in 12:
		rt["grow"] = 1.0 - (i + 1) / 12.0
		rt["squeeze"] = 1.0 - (i + 1) / 24.0
		await wait(1)
	rt["life"] = 0.0
	a.set_pose("ready")
	await wait(10)
	await _tween_dim(0.0, 12)


## A whirl of leaves round the druid, for the change and the change back.
func _leaf_whirl(a: Fighter, frames: int) -> void:
	for i in frames:
		for k in 3:
			var ang := (i * 0.5 + k * TAU / 3.0)
			var lp := a.position + Vector2(cos(ang) * 12.0, -18.0 + sin(ang) * 14.0)
			fx.append({"type": "spark", "p": lp, "v": Vector2(-sin(ang), cos(ang)) * 50.0 + Vector2(0, -10),
				"col": Color(0.4, 0.75, 0.3) if (i + k) % 3 != 0 else Color(0.65, 0.45, 0.2), "life": 0.9, "age": 0.0})
		await wait(1)


## Druid close critical: the staff raised and a whirlwind of leaves closes
## round him; a flash, and a great bear stands there instead (RRAWR!). It
## mauls the foe, and the leaves take it back: the old man straightens his
## beard ("...hrm.").
func anim_bear_form(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	# the bear will need room: hop back first
	var want := d.position.x - dir * 50.0
	if (a.position.x - want) * dir > 0.5:
		var hp0 := a.position
		a.set_pose("jump")
		for i in 8:
			var f := float(i + 1) / 8.0
			a.position = Vector2(lerpf(hp0.x, clampf(want, 16.0, W - 16.0), f), GROUND - sin(f * PI) * 10.0)
			await wait(1)
		a.position.y = GROUND
	a.set_pose("crit_ready", {"arm": -100, "sword": -90})
	await _leaf_whirl(a, 22)
	flash = 0.8
	a.bear = true
	a.set_pose("crit_ready")
	fx.append({"type": "circle", "p": a.position, "col": Color(0.5, 1.0, 0.45), "life": 1.0, "age": 0.0})
	shake = 3.0
	_text_pop("RRAWR!", a.position + Vector2(dir * 6 - 14, -60), Color(1.0, 0.85, 0.6))
	for i in 3:
		fx.append({"type": "roar", "p": a.position + Vector2(dir * 22, -34), "facing": dir, "life": 1.0, "age": 0.0})
		await wait(5)
	await wait(8)
	var tx := d.position.x - dir * 46.0
	if (tx - a.position.x) * dir > 0.5:
		while (tx - a.position.x) * dir > 0.5:
			a.position.x = move_toward(a.position.x, tx, 6.0)
			a.set_pose("run")
			await wait(1)
	a.set_pose("windup")
	await wait(8)
	a.set_pose("slash")
	_arc(a, -100, 70, 20, Color(1.0, 0.9, 0.8))
	_light_hit(a, d)
	d.set_pose("hurt")
	await wait(7)
	a.set_pose("lowwind")
	await wait(4)
	a.set_pose("slash_up")
	_arc(a, 80, -90, 20, Color(1.0, 0.9, 0.8))
	_light_hit(a, d)
	d.set_pose("hurt", {"lean": -12})
	await wait(7)
	a.set_pose("jump")
	await wait(5)
	a.set_pose("plunge")
	impact(a, d, true)
	shake = 6.0
	await wait(20)
	await _leaf_whirl(a, 16)
	flash = 0.6
	a.bear = false
	a.set_pose("ready")
	await wait(10)
	_text_pop("...HRM.", a.position + Vector2(dir * 4 - 14, -50), Color(0.8, 1.0, 0.7))
	await wait(20)
	await _tween_dim(0.0, 12)


## Immortal far critical: "IMMORTALS!" A file of spearmen fills in behind
## him out of the dust; "LOOSE!" A volley comes over their heads and rains
## on the foe; then the whole line advances in step and the spears go in together.
func anim_ten_thousand(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready")
	_text_pop("IMMORTALS!", a.position + Vector2(dir * 4 - 22, -56), Color(1.0, 0.85, 0.45))
	var x0 := a.position.x
	var cl := []
	for k in 4:
		var sp := Vector2(clampf(x0 - dir * (14.0 + k * 13.0), -10.0, W + 10.0), GROUND)
		cl.append({"pos": sp, "pose": _pose_of(a, "ready"), "facing": dir, "a": 0.0})
	a.clones = cl
	for i in 14:
		for k in 4:
			cl[k]["a"] = clampf((i + 1 - k * 2) / 8.0, 0.0, 1.0) * 0.9
			if i == k * 2:
				_dust(cl[k]["pos"])
		await wait(1)
	await _tween_dim(0.55, 10)
	_text_pop("LOOSE!", a.position + Vector2(dir * 4 - 14, -60), Color(1.0, 0.85, 0.45))
	var arrows := []
	for n in 14:
		var from := Vector2(x0 - dir * rng.randf_range(30.0, 70.0), GROUND - rng.randf_range(30.0, 45.0))
		var to := Vector2(d.position.x + rng.randf_range(-12, 12), GROUND - rng.randf_range(2.0, 30.0))
		var w := {"type": "arrow", "p": from, "v": Vector2.ZERO, "facing": float(dir), "pal": a.pal, "power": false,
			"dirv": Vector2(dir, 0), "life": 1.0, "age": 0.0}
		arrows.append({"fx": w, "from": from, "to": to, "t0": n * 2, "done": false})
	var hits := 0
	for fr in 54:
		for ar in arrows:
			var f0: int = ar["t0"]
			if ar["done"] or fr < f0:
				continue
			var w2: Dictionary = ar["fx"]
			if fr == f0:
				fx.append(w2)
			var u := clampf((fr - f0) / 22.0, 0.0, 1.0)
			var A: Vector2 = ar["from"]
			var B: Vector2 = ar["to"]
			var pos := A.lerp(B, u) - Vector2(0, sin(u * PI) * 50.0)
			var nxt := A.lerp(B, minf(1.0, u + 0.05)) - Vector2(0, sin(minf(1.0, u + 0.05) * PI) * 50.0)
			w2["p"] = pos
			if nxt.distance_to(pos) > 0.01:
				w2["dirv"] = (nxt - pos).normalized()
			if u >= 1.0:
				ar["done"] = true
				w2["life"] = 0.0
				_dust(Vector2(pos.x, GROUND))
				hits += 1
				if hits % 4 == 1:
					_light_hit(a, d)
					d.set_pose("hurt" if hits % 8 == 1 else "dodge")
		await wait(1)
	# the advance
	_text_pop("ADVANCE!", a.position + Vector2(dir * 4 - 18, -60), Color(1.0, 0.85, 0.45))
	var tx := d.position.x - dir * (_reach(a, d) - 6.0)
	var dx := tx - a.position.x
	var c0 := []
	for k in 4:
		c0.append(cl[k]["pos"])
	var a0 := a.position
	var steps := maxi(8, int(absf(dx) / 5.0))
	for i in steps:
		var f := float(i + 1) / steps
		var rp := "run" if (i / 3) % 2 == 0 else "run2"
		a.position = a0 + Vector2(dx * f, 0)
		a.set_pose(rp)
		for k in 4:
			cl[k]["pos"] = (c0[k] as Vector2) + Vector2(dx * f, 0)
			cl[k]["pose"] = _pose_of(a, rp)
		if i % 4 == 0:
			shake = maxf(shake, 1.0)
		await wait(1)
	a.set_pose("thrust_wind")
	for k in 4:
		cl[k]["pose"] = _pose_of(a, "thrust_wind")
	await wait(8)
	a.set_pose("thrust", {"echo": 2})
	for k in 4:
		cl[k]["pose"] = _pose_of(a, "thrust", {"echo": 1})
	impact(a, d, true)
	shake = 6.0
	await wait(18)
	for i in 12:
		for k in 4:
			cl[k]["a"] = 0.9 * (1.0 - (i + 1) / 12.0)
		await wait(1)
	a.clones = []
	a.set_pose("ready")
	await wait(8)
	await _tween_dim(0.0, 12)


## Immortal close critical: the wicker shield slammed into the foe, the spear
## turned about and the silver pomegranate cracked up under their jaw
## (CLONK!), then turned back and the point driven home.
func anim_counterweight(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready", {"bash": 0.0, "lean": 2})
	await wait(8)
	a.position.x += dir * 4.0
	a.set_pose("ready", {"bash": 1.0, "lean": 16})
	_light_hit(a, d)
	d.set_pose("hurt", {"lean": -14})
	shake = 2.0
	for i in 8:
		fx.append({"type": "spark", "p": d.position + Vector2(-dir * 6, -22), "v": Vector2(dir * rng.randf_range(20, 70), rng.randf_range(-60, 40)),
			"col": Color(0.8, 0.66, 0.4), "life": 0.8, "age": 0.0})
	await wait(12)
	a.set_pose("lowwind", {"arm": 60, "sword": 120})
	await wait(6)
	a.set_pose("slash_up", {"arm": -30, "sword": 165, "lean": 12, "echo": 1})
	a.glint = 1.0
	_light_hit(a, d)
	_text_pop("CLONK!", d.position + Vector2(-14, -54), Color(0.9, 0.95, 1.0))
	for i in 10:
		fx.append({"type": "spark", "p": d.position + Vector2(-dir * 4, -30), "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(40, 100),
			"col": Color(0.95, 0.97, 1.0), "life": 0.8, "age": 0.0})
	d.set_pose("hurt", {"lean": -30})
	await _toss_up(d, 8.0, 8)
	await wait(6)
	a.set_pose("thrust_wind")
	await wait(8)
	a.position.x += dir * 6.0
	a.set_pose("thrust", {"echo": 2})
	impact(a, d, true)
	await wait(22)
	a.set_pose("ready")
	await wait(6)
	await _tween_dim(0.0, 12)


## Death knight far critical: "RISE." He grounds the scythe, and skeletal
## hands claw up out of the earth round the foe and seize them; he glides in
## and reaps them where they stand, their soul torn loose in pale motes.
func anim_grasp_of_the_grave(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready")
	_text_pop("RISE.", a.position + Vector2(dir * 4 - 10, -58), Color(0.6, 1.0, 0.95))
	await _tween_dim(0.7, 14)
	a.set_pose("lowwind")
	shake = 2.0
	_dust(a.position + Vector2(dir * 10, 0))
	await wait(6)
	var hands := []
	for k in 4:
		var hb := {"type": "bonehand", "p": Vector2(d.position.x + (k - 1.5) * 7.0, GROUND), "rise": 0.0, "grip": 0.0,
			"lean": (1.5 - k) * 1.2, "life": 1.0, "age": 0.0}
		hands.append(hb)
		fx.append(hb)
	for i in 12:
		for k in 4:
			hands[k]["rise"] = clampf((i + 1 - k) / 8.0, 0.0, 1.0)
		if i % 3 == 0:
			_dust(Vector2(d.position.x + rng.randf_range(-12, 12), GROUND))
		await wait(1)
	for i in 6:
		for k in 4:
			hands[k]["grip"] = (i + 1) / 6.0
		await wait(1)
	_light_hit(a, d)
	d.set_pose("hurt", {"crouch": 4})
	await wait(10)
	# the glide in
	a.trail = true
	a.set_pose("windup")
	var tx := d.position.x - dir * (_reach(a, d) - 4.0)
	while (tx - a.position.x) * dir > 0.5:
		a.position.x = move_toward(a.position.x, tx, 7.0)
		await wait(1)
	a.glint = 1.0
	await wait(6)
	a.set_pose("slash", {"echo": 3})
	_reap_arc(a, -130, 85, 30.0)
	_streak_fx(d.position + Vector2(0, -22), 46.0)
	impact(a, d, true)
	for k in 3:
		_soul_wisps(d, 8)
		await wait(4)
	await wait(10)
	for i in 8:
		for k in 4:
			hands[k]["rise"] = 1.0 - (i + 1) / 8.0
		await wait(1)
	for hb in hands:
		hb["life"] = 0.0
	a.trail = false
	a.set_pose("ready")
	await wait(10)
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Death knight close critical: the scythe blade hooked behind the foe and
## a yank ("COME.") hauls them onto a spiked pauldron; then the blade comes
## back round in a reverse reap.
func anim_the_harvest(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("windup")
	await wait(10)
	a.set_pose("slash", {"sword": 30, "arm": 10, "echo": 1})
	_light_hit(a, d)
	d.set_pose("hurt", {"lean": 22})
	_text_pop("COME.", a.position + Vector2(dir * 4 - 10, -58), Color(0.6, 1.0, 0.95))
	await wait(6)
	var d0 := d.position.x
	var dt := d.position.x - dir * 8.0
	for i in 6:
		d.position.x = lerpf(d0, dt, (i + 1) / 6.0)
		await wait(1)
	a.position.x += dir * 4.0
	a.set_pose("ready", {"lean": 26})
	_light_hit(a, d)
	shake = 3.0
	for i in 8:
		fx.append({"type": "spark", "p": d.position + Vector2(-dir * 5, -26), "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(30, 80),
			"col": Color(0.85, 0.85, 0.9), "life": 0.8, "age": 0.0})
	d.set_pose("hurt", {"lean": -20})
	await wait(12)
	a.set_pose("lowwind")
	await wait(6)
	a.set_pose("slash_up", {"echo": 3})
	_reap_arc(a, 85, -120, 28.0)
	impact(a, d, true)
	_soul_wisps(d, 10)
	for i in 8:
		d.position.x = lerpf(dt, d0, (i + 1) / 8.0)
		await wait(1)
	d.position.x = d0
	await wait(18)
	a.set_pose("ready")
	a.stance = "low"
	await _tween_dim(0.0, 12)


## The death knight's SILENCER: the world goes black. "IT IS TIME." A vast
## spectral scythe swings across the whole field and through the foe; a
## silent beat, and their soul streams up out of them as they fall.
func anim_deathknight_silencer(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _tween_dim(0.95, 20)
	a.glint = 1.0
	a.set_pose("crit_ready")
	_text_pop("IT IS TIME.", a.position + Vector2(dir * 4 - 22, -60), Color(0.6, 1.0, 0.95))
	await wait(30)
	var gs := {"type": "ghostscythe", "c": d.position + Vector2(-dir * 8.0, -74.0), "ang": deg_to_rad(90.0 - dir * 75.0),
		"sweep": float(dir), "life": 1.0, "age": 0.0}
	fx.append(gs)
	a.set_pose("slash", {"echo": 3})
	for i in 14:
		var f := float(i + 1) / 14.0
		f = f * f * (3.0 - 2.0 * f)
		gs["ang"] = deg_to_rad(90.0 - dir * 75.0 + dir * 150.0 * f)
		if i % 2 == 0:
			var tipp: Vector2 = gs["c"] + Vector2.from_angle(float(gs["ang"])) * 64.0
			fx.append({"type": "spark", "p": tipp, "v": Vector2(rng.randf_range(-20, 20), rng.randf_range(-20, 20)),
				"col": Color(0.6, 1.0, 0.95), "life": 1.0, "age": 0.0})
		await wait(1)
	_streak_fx(d.position + Vector2(0, -20), 60.0)
	gs["fade"] = true
	await wait(30)
	impact(a, d, true)
	d.shown_hp = d.hp  # no countdown: the bar simply empties
	flash = 1.0
	for k in 6:
		_soul_wisps(d, 12)
		await wait(4)
	await wait(14)
	a.set_pose("ready")
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Blacksmith far critical: an anvil set down with a thud, a red-hot
## horseshoe on it; three ringing blows (CLANG!), then the shoe flung
## spinning at the foe; and he charges in with the glowing hammer.
func anim_strike_while_hot(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var av := {"type": "anvil", "p": a.position + Vector2(dir * 16, 0), "facing": float(dir), "hot": 1.0, "life": 1.0, "age": 0.0}
	fx.append(av)
	shake = 2.0
	_dust(av["p"])
	_text_pop("WHILE IT'S HOT!", Vector2(clampf(a.position.x - 40.0, 4.0, W - 110.0), a.position.y - 56.0), Color(1.0, 0.7, 0.35))
	await wait(10)
	for k in 3:
		a.set_pose("windup")
		await wait(6)
		a.set_pose("slash", {"echo": 1})
		shake = 1.5
		for i in 8:
			fx.append({"type": "spark", "p": av["p"] + Vector2(0, -13), "v": Vector2(rng.randf_range(-90, 90), -rng.randf_range(30, 120)),
				"col": Color(1.0, 0.7, 0.25), "life": 0.8, "age": 0.0})
		if k == 0:
			_text_pop("CLANG!", av["p"] + Vector2(-14, -30), Color(1, 0.95, 0.8))
		await wait(6)
	# the shoe, flung
	av["hot"] = 0.0
	var hs := {"type": "shoe", "p": av["p"] + Vector2(0, -13), "spin": 0.0, "life": 1.0, "age": 0.0}
	fx.append(hs)
	a.set_pose("slash_up", {"echo": 2})
	var s0: Vector2 = hs["p"]
	var s1 := d.position + Vector2(0, -22)
	for i in 12:
		var f := float(i + 1) / 12.0
		hs["p"] = s0.lerp(s1, f) - Vector2(0, sin(f * PI) * 14.0)
		hs["spin"] = f * TAU * 2.0 * dir
		await wait(1)
	hs["life"] = 0.0
	_light_hit(a, d)
	d.flash = 0.7
	d.set_pose("hurt", {"lean": -18})
	for i in 10:
		fx.append({"type": "spark", "p": s1, "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(30, 90),
			"col": Color(1.0, 0.6, 0.2), "life": 0.8, "age": 0.0})
	av["fade"] = true
	await wait(10)
	# the charge
	var tx := d.position.x - dir * _reach(a, d)
	var k2 := 0
	while (tx - a.position.x) * dir > 0.5:
		a.position.x = move_toward(a.position.x, tx, 6.0)
		a.set_pose("run" if (k2 / 3) % 2 == 0 else "run2", {"hot": true})
		k2 += 1
		await wait(1)
	a.set_pose("windup", {"hot": true})
	a.glint = 1.0
	await wait(10)
	a.set_pose("slash", {"hot": true, "echo": 2, "crouch": 5})
	impact(a, d, true)
	shake = 7.0
	for i in 16:
		fx.append({"type": "spark", "p": d.position + Vector2(0, -18), "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(40, 130),
			"col": Color(1.0, 0.65, 0.25), "life": 1.0, "age": 0.0})
	await wait(24)
	a.set_pose("ready")
	await wait(6)
	await _tween_dim(0.0, 12)


## Blacksmith close critical: "HOLD STILL." He works the foe like iron on
## the anvil: three ringing blows, harder each time, then the hammer raised
## high and glowing and brought down with everything he has.
func anim_the_tempering(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	_text_pop("HOLD STILL.", a.position + Vector2(dir * 4 - 20, -56), Color(1.0, 0.7, 0.35))
	await wait(10)
	for k in 3:
		a.set_pose("windup")
		await wait(8 - k * 2)
		a.set_pose("slash", {"echo": 1})
		_light_hit(a, d)
		d.set_pose("hurt", {"crouch": 3 + k * 3})
		shake = 2.0 + k
		for i in 6 + k * 3:
			fx.append({"type": "spark", "p": d.position + Vector2(-dir * 2, -26 + k * 2), "v": Vector2(rng.randf_range(-90, 90), -rng.randf_range(30, 110)),
				"col": Color(1.0, 0.7, 0.25), "life": 0.8, "age": 0.0})
		_text_pop("CLANG!", d.position + Vector2(-14, -50 - k * 9), Color(1, 0.95, 0.8))
		await wait(6)
	a.set_pose("crit_ready", {"hot": true})
	a.glint = 1.0
	await wait(16)
	a.set_pose("slash", {"hot": true, "echo": 3, "crouch": 7})
	impact(a, d, true)
	shake = 9.0
	flash = 0.5
	fx.append({"type": "circle", "p": d.position, "col": Color(1.0, 0.6, 0.25), "life": 1.0, "age": 0.0})
	_dust(d.position)
	for i in 20:
		fx.append({"type": "spark", "p": d.position + Vector2(0, -16), "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(40, 140),
			"col": Color(1.0, 0.65, 0.25), "life": 1.0, "age": 0.0})
	await wait(26)
	a.set_pose("ready")
	await wait(6)
	await _tween_dim(0.0, 12)


## Farmer far critical: a bale of hay forked up overhead ("HUP!") and
## hurled; it bursts all over the foe (FWUMP!), and he comes charging in
## after it, fork first.
func anim_make_hay(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var bale := {"type": "hay", "p": a.position + Vector2(dir * 16, -5), "spin": 0.0, "life": 1.0, "age": 0.0}
	fx.append(bale)
	a.set_pose("lowwind")
	await wait(10)
	_text_pop("HUP!", a.position + Vector2(dir * 4 - 8, -56), Color(1.0, 0.9, 0.5))
	a.set_pose("slash_up", {"sword": -70, "arm": -70})
	var b0: Vector2 = bale["p"]
	var b1 := a.position + Vector2(dir * 6, -42)
	for i in 10:
		bale["p"] = b0.lerp(b1, (i + 1) / 10.0)
		await wait(1)
	await wait(8)
	a.set_pose("thrust", {"echo": 2})
	var b2 := d.position + Vector2(0, -20)
	for i in 14:
		var f := float(i + 1) / 14.0
		bale["p"] = b1.lerp(b2, f) - Vector2(0, sin(f * PI) * 22.0)
		bale["spin"] = f * TAU * 0.75 * dir
		await wait(1)
	bale["life"] = 0.0
	_light_hit(a, d)
	d.set_pose("hurt", {"lean": -16})
	_text_pop("FWUMP!", d.position + Vector2(-16, -52), Color(1.0, 0.9, 0.5))
	for i in 30:
		fx.append({"type": "spark", "p": b2 + Vector2(rng.randf_range(-6, 6), rng.randf_range(-4, 4)),
			"v": Vector2(rng.randf_range(-90, 90), rng.randf_range(-110, 30)), "col": Color(0.95, 0.82, 0.4), "life": 1.0, "age": 0.0})
	await wait(10)
	var tx := d.position.x - dir * (_reach(a, d) - 6.0)
	var k2 := 0
	while (tx - a.position.x) * dir > 0.5:
		a.position.x = move_toward(a.position.x, tx, 6.0)
		a.set_pose("run" if (k2 / 3) % 2 == 0 else "run2")
		k2 += 1
		await wait(1)
	a.set_pose("thrust_wind")
	await wait(8)
	a.set_pose("thrust", {"echo": 2})
	impact(a, d, true)
	await wait(24)
	a.set_pose("ready")
	await wait(6)
	await _tween_dim(0.0, 12)


## Farmer close critical: the fork driven in under the foe, and "HUP!" he
## heaves them up and over his shoulder like a forkful of hay; they land in
## a heap behind him (THUD!) and pick themselves up. A foe too big to lift
## just gets the fork, twice.
func anim_pitch_over(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("thrust_wind")
	await wait(8)
	a.set_pose("thrust", {"echo": 1})
	_light_hit(a, d)
	d.set_pose("hurt")
	await wait(8)
	if _hefty(d):
		_text_pop("...NOPE.", a.position + Vector2(dir * 4 - 14, -56), Color(1.0, 0.9, 0.5))
		await wait(14)
		a.set_pose("thrust_wind")
		await wait(6)
		a.set_pose("thrust", {"echo": 2})
		impact(a, d, true)
		await wait(24)
	else:
		_text_pop("HUP!", a.position + Vector2(dir * 4 - 8, -56), Color(1.0, 0.9, 0.5))
		a.set_pose("slash_up", {"sword": -70, "arm": -70, "lean": -14})
		var d0 := d.position
		var dt := Vector2(clampf(a.position.x - dir * 32.0, 16.0, W - 16.0), GROUND)
		for i in 18:
			var f := float(i + 1) / 18.0
			d.position = d0.lerp(dt, f) - Vector2(0, sin(f * PI) * 42.0)
			d.set_pose("hurt", {"rot": -f * 300.0 * dir})
			await wait(1)
		d.position = dt
		d.set_pose("hurt", {"crouch": 8})
		impact(a, d, true)
		shake = 6.0
		_dust(dt)
		_text_pop("THUD!", dt + Vector2(-12, -40), Color(1, 0.95, 0.8))
		a.set_pose("ready")
		await wait(26)
		for i in 16:
			d.position.x = lerpf(dt.x, d0.x, (i + 1) / 16.0)
			d.set_pose("run" if (i / 3) % 2 == 0 else "run2")
			await wait(1)
		d.position = d0
		d.set_pose("ready")
		await wait(8)
	a.set_pose("ready")
	await _tween_dim(0.0, 12)


## Tiger far critical: down low in the grass, it stalks forward a step at a
## time; the hindquarters wiggle, and then the great pounce through the air,
## landing on the foe claws first, and a roar over them.
func anim_stalk_and_pounce(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("lowwind", {"down": 0.5})
	await _tween_dim(0.6, 10)
	var x1 := d.position.x - dir * 90.0
	var n := 0
	while (x1 - a.position.x) * dir > 0.5 and n < 40:
		a.position.x = move_toward(a.position.x, x1, 1.6)
		a.set_pose("lowwind", {"down": 0.5, "gallop": n % 8 < 4})
		n += 1
		await wait(1)
	for i in 8:
		a.set_pose("lowwind", {"down": 0.55, "lunge": -2.0 + (i % 2) * 2.0})
		await wait(2)
	a.glint = 1.0
	await wait(6)
	var p0 := a.position
	var p1 := Vector2(d.position.x - dir * (_reach(a, d) - 10.0), GROUND)
	a.trail = true
	a.set_pose("jump")
	for i in 14:
		var f := float(i + 1) / 14.0
		a.position = p0.lerp(p1, f) - Vector2(0, sin(f * PI) * 34.0)
		await wait(1)
	a.position = p1
	a.set_pose("plunge")
	_light_hit(a, d)
	_claw_fx(a, d, true)
	d.set_pose("hurt", {"crouch": 8})
	shake = 4.0
	await wait(7)
	a.set_pose("slash")
	_light_hit(a, d)
	_claw_fx(a, d, false)
	await wait(7)
	a.set_pose("slash", {"maw": 1.0, "dip": 1.0})
	impact(a, d, true)
	a.trail = false
	await wait(8)
	a.set_pose("ready", {"howl": 1.0, "maw": 1.0})
	_text_pop("RRROAR!", a.position + Vector2(dir * 10 - 14, -58), Color(1.0, 0.75, 0.4))
	for i in 3:
		fx.append({"type": "roar", "p": a.position + Vector2(dir * 20, -40), "facing": dir, "life": 1.0, "age": 0.0})
		await wait(5)
	await wait(12)
	a.set_pose("ready")
	await _tween_dim(0.0, 12)


## Tiger close critical: it rears up over the foe with a roar, rakes with
## one paw and the other and the first again, then drops on them with a bite.
func anim_raking_claws(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready")
	_text_pop("RRRAWR!", a.position + Vector2(dir * 10 - 14, -64), Color(1.0, 0.75, 0.4))
	for i in 3:
		fx.append({"type": "roar", "p": a.position + Vector2(dir * 22, -46), "facing": dir, "life": 1.0, "age": 0.0})
		await wait(5)
	await wait(6)
	for k in 3:
		a.set_pose("windup")
		await wait(4)
		a.set_pose("slash", {"rise": 0.5, "paw": 1.0})
		_claw_fx(a, d, k % 2 == 0)
		_light_hit(a, d)
		d.set_pose("hurt", {"lean": -8 - k * 4})
		await wait(6)
	a.set_pose("slash", {"maw": 1.0, "lunge": 8, "dip": 0.5})
	impact(a, d, true)
	shake = 6.0
	await wait(24)
	a.set_pose("ready")
	await _tween_dim(0.0, 12)


## An angle for a swing that mirrors with facing: from_deg..to_deg as drawn
## facing right, reflected facing left.
func _mirror_ang(dir: int, from_deg: float, to_deg: float, f: float) -> float:
	var deg := lerpf(from_deg, to_deg, f)
	return deg_to_rad(deg if dir > 0 else 180.0 - deg)


## A puff of brimstone: yellow-grey smoke and a scatter of sparks.
func _brimstone(p: Vector2) -> void:
	for i in 6:
		fx.append({"type": "puff", "p": p + Vector2(rng.randf_range(-6, 6), -rng.randf_range(4, 26)),
			"v": Vector2(rng.randf_range(-20, 20), -rng.randf_range(4, 20)), "r": rng.randf_range(3.0, 5.0),
			"col": Color(0.62, 0.55, 0.42), "life": 1.0, "age": 0.0})
	for i in 6:
		fx.append({"type": "ember", "p": p + Vector2(rng.randf_range(-6, 6), -rng.randf_range(4, 26)),
			"v": Vector2(rng.randf_range(-40, 40), -rng.randf_range(10, 50)), "r": 1.6, "col": Color(1.0, 0.5, 0.15), "life": 1.0, "age": 0.0})


## Judge far critical: two raps of the gavel ("ORDER!" ... "ORDER!"), then
## he raises it, and a vast golden gavel swings down out of the sky onto the
## foe's head.
func anim_order_in_the_court(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _tween_dim(0.6, 10)
	for k in 2:
		a.set_pose("windup")
		await wait(6)
		a.set_pose("slash", {"echo": 1, "crouch": 3})
		shake = 1.5 + k
		_dust(a.position + Vector2(dir * 14, 0))
		fx.append({"type": "circle", "p": a.position + Vector2(dir * 14, 0), "col": Color(1.0, 0.85, 0.4), "life": 1.0, "age": 0.0})
		_text_pop("ORDER!", Vector2(clampf(a.position.x - 16.0, 4.0, W - 50.0), a.position.y - 54.0 - k * 9), Color(1.0, 0.88, 0.5))
		await wait(12)
	a.set_pose("crit_ready")
	a.glint = 1.0
	var g := {"type": "biggavel", "c": d.position + Vector2(-dir * 36.0, -46.0), "ang": _mirror_ang(dir, -100.0, 0.0, 0.0),
		"life": 0.0, "age": 0.0}
	fx.append(g)
	for i in 12:
		g["life"] = (i + 1) / 12.0
		await wait(1)
	await wait(8)
	a.set_pose("slash", {"echo": 3, "crouch": 5})
	for i in 8:
		var f := float(i + 1) / 8.0
		g["ang"] = _mirror_ang(dir, -100.0, 0.0, f * f)
		await wait(1)
	impact(a, d, true)
	d.set_pose("hurt", {"crouch": 8})
	shake = 8.0
	flash = 0.4
	_dust(d.position)
	for i in 16:
		fx.append({"type": "spark", "p": d.position + Vector2(0, -36), "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(40, 120),
			"col": Color(1.0, 0.85, 0.4), "life": 1.0, "age": 0.0})
	await wait(16)
	g["fade"] = true
	await wait(12)
	a.set_pose("ready")
	await wait(6)
	await _tween_dim(0.0, 12)


## Judge close critical: "THE COURT FINDS..." The scales of justice appear
## over the foe and waver, then one pan drops like a stone: "GUILTY." And
## the gavel comes down.
func anim_the_verdict(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	_text_pop("THE COURT FINDS...", Vector2(clampf(a.position.x - 50.0, 4.0, W - 130.0), a.position.y - 58.0), Color(1.0, 0.88, 0.5))
	var sc := {"type": "scales", "p": d.position + Vector2(dir * 4.0, -80.0), "tilt": 0.0, "life": 0.0, "age": 0.0}
	fx.append(sc)
	for i in 10:
		sc["life"] = (i + 1) / 10.0
		await wait(1)
	for i in 24:
		sc["tilt"] = sin(i * 0.5) * 0.35 * (1.0 - i / 24.0)
		await wait(1)
	for i in 4:
		sc["tilt"] = 0.6 * dir * (i + 1) / 4.0
		await wait(1)
	shake = 2.0
	_text_pop("GUILTY.", Vector2(clampf(d.position.x - 14.0, 4.0, W - 50.0), d.position.y - 94.0), Color(1.0, 0.5, 0.4))
	await wait(14)
	a.set_pose("windup")
	a.glint = 1.0
	await wait(12)
	a.set_pose("slash", {"echo": 3, "crouch": 7})
	impact(a, d, true)
	shake = 8.0
	flash = 0.4
	sc["fade"] = true
	fx.append({"type": "circle", "p": d.position, "col": Color(1.0, 0.85, 0.4), "life": 1.0, "age": 0.0})
	_dust(d.position)
	for i in 14:
		fx.append({"type": "spark", "p": d.position + Vector2(0, -20), "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(40, 120),
			"col": Color(1.0, 0.85, 0.4), "life": 1.0, "age": 0.0})
	await wait(24)
	a.set_pose("ready")
	await wait(6)
	await _tween_dim(0.0, 12)


## Slime far critical: it squashes down and boings in on two little hops,
## then one enormous leap that comes down on top of the foe (SPLAT!), and
## it bounces back off.
func anim_big_bounce(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("lowwind")
	await wait(10)
	var x0 := a.position.x
	var xt := d.position.x - dir * (_reach(a, d) + 16.0)
	for k in 2:
		var p0 := a.position
		var p1 := Vector2(lerpf(x0, xt, (k + 1) / 2.0), GROUND)
		a.set_pose("jump", {"rise": 0.6, "maw": 0.2, "paw": 0.0})
		for i in 10:
			var f := float(i + 1) / 10.0
			a.position = p0.lerp(p1, f) - Vector2(0, sin(f * PI) * 16.0)
			await wait(1)
		a.position = p1
		a.set_pose("lowwind")
		_dust(p1)
		await wait(5)
	a.glint = 1.0
	await wait(8)
	var p2 := a.position
	var p3 := Vector2(d.position.x - dir * 2.0, GROUND)
	a.trail = true
	a.set_pose("jump", {"rise": 1.0, "maw": 1.0, "paw": 0.0})
	for i in 16:
		var f := float(i + 1) / 16.0
		a.position = p2.lerp(p3, f) - Vector2(0, sin(f * PI) * 48.0)
		await wait(1)
	a.position = p3
	a.set_pose("plunge", {"dip": 1.0, "lunge": 0, "maw": 0.4})
	impact(a, d, true)
	d.set_pose("hurt", {"crouch": 10})
	shake = 7.0
	_text_pop("SPLAT!", Vector2(clampf(d.position.x - 14.0, 4.0, W - 50.0), d.position.y - 50.0), Color(0.6, 1.0, 0.6))
	for i in 24:
		fx.append({"type": "spark", "p": d.position + Vector2(rng.randf_range(-8, 8), -6), "v": Vector2(rng.randf_range(-110, 110), -rng.randf_range(20, 130)),
			"col": Color(0.45, 0.95, 0.5), "life": 1.0, "age": 0.0})
	await wait(18)
	var p4 := Vector2(d.position.x - dir * _reach(a, d), GROUND)
	a.set_pose("jump", {"rise": 0.6, "paw": 0.0})
	for i in 12:
		var f := float(i + 1) / 12.0
		a.position = p3.lerp(p4, f) - Vector2(0, sin(f * PI) * 20.0)
		await wait(1)
	a.position = p4
	a.set_pose("lowwind")
	_dust(p4)
	a.trail = false
	await wait(6)
	a.set_pose("ready")
	await wait(10)
	await _tween_dim(0.0, 12)


## Slime close critical: "GLORP!" It rears up, surges forward and closes
## right over the foe; they churn about inside it, then it spits them out.
func anim_engulf(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready")
	_text_pop("GLORP!", a.position + Vector2(dir * 4 - 12, -50), Color(0.6, 1.0, 0.6))
	await wait(14)
	var x0 := a.position.x
	var x1 := d.position.x - dir * 10.0
	a.set_pose("slash", {"lunge": 10, "rise": 0.8, "maw": 1.0, "paw": 0.0})
	var g := {"type": "goo", "p": d.position, "r": 0.0, "life": 1.0, "age": 0.0}
	fx.append(g)
	for i in 10:
		g["r"] = (i + 1) / 10.0
		a.position.x = lerpf(x0, x1, (i + 1) / 10.0)
		await wait(1)
	_light_hit(a, d)
	for k in 3:
		d.set_pose("hurt", {"lean": -14 + (k % 2) * 28, "crouch": 2 + k * 2})
		d.flash = 0.5
		for i in 5:
			fx.append({"type": "spark", "p": d.position + Vector2(rng.randf_range(-10, 10), -rng.randf_range(4, 36)), "v": Vector2(rng.randf_range(-10, 10), -rng.randf_range(20, 50)),
				"col": Color(0.7, 1.0, 0.75), "life": 0.8, "age": 0.0})
		await wait(10)
	impact(a, d, true)
	shake = 5.0
	g["fade"] = true
	_text_pop("PTOO!", a.position + Vector2(dir * 4 - 10, -50), Color(0.6, 1.0, 0.6))
	d.set_pose("hurt", {"lean": -24})
	for i in 18:
		fx.append({"type": "spark", "p": d.position + Vector2(0, -20), "v": Vector2(dir * rng.randf_range(30, 120), -rng.randf_range(0, 100)),
			"col": Color(0.45, 0.95, 0.5), "life": 1.0, "age": 0.0})
	a.set_pose("ready")
	for i in 8:
		a.position.x = lerpf(x1, x0, (i + 1) / 8.0)
		await wait(1)
	await wait(18)
	await _tween_dim(0.0, 12)


## Demon far critical: the great wings beat and he rises clean out of
## sight; a beat in the dark, then he falls on the foe out of the sky in a
## streak of hellfire, and the ground bursts into flame round them.
func anim_infernal_dive(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready", {"fly": true})
	await wait(10)
	var p0 := a.position
	_dust(p0)
	for i in 16:
		var f := float(i + 1) / 16.0
		a.position = p0 + Vector2(-dir * 10.0 * f, -f * f * 120.0)
		a.set_pose("jump", {"fly": true})
		await wait(1)
	await _tween_dim(0.7, 12)
	await wait(10)
	var top := Vector2(d.position.x - dir * 70.0, GROUND - 110.0)
	var land := Vector2(d.position.x - dir * (_reach(a, d) - 4.0), GROUND)
	a.position = top
	a.trail = true
	a.glint = 1.0
	a.set_pose("plunge", {"fly": true, "echo": 2})
	for i in 10:
		var f := float(i + 1) / 10.0
		a.position = top.lerp(land, f * f)
		fx.append({"type": "ember", "p": a.position + Vector2(rng.randf_range(-4, 4), -20 + rng.randf_range(-6, 6)),
			"v": Vector2(rng.randf_range(-20, 20), -rng.randf_range(10, 40)), "r": 2.5, "col": Color(1.0, 0.35, 0.15), "life": 1.0, "age": 0.0})
		await wait(1)
	a.position = land
	a.set_pose("slash", {"echo": 3, "crouch": 6, "fly": true})
	_streak_fx(d.position + Vector2(0, -22), 50.0)
	impact(a, d, true)
	shake = 8.0
	flash = 0.4
	fx.append({"type": "circle", "p": d.position, "col": Color(1.0, 0.3, 0.15), "life": 1.0, "age": 0.0})
	for i in 24:
		fx.append({"type": "ember", "p": d.position + Vector2(rng.randf_range(-16, 16), -rng.randf_range(0, 6)),
			"v": Vector2(rng.randf_range(-30, 30), -rng.randf_range(30, 90)), "r": rng.randf_range(1.5, 3.0), "col": Color(1.0, 0.35, 0.15), "life": 1.0, "age": 0.0})
	await wait(26)
	a.trail = false
	a.set_pose("ready")
	await wait(8)
	await _tween_dim(0.0, 12)


## Demon close critical: "BURN." Black fire runs up the blade; two cuts
## that leave burning trails, then the last stroke lets the fire loose
## all over the foe.
func anim_hellfire_edge(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready", {"fly": true})
	_text_pop("BURN.", a.position + Vector2(dir * 4 - 10, -60), Color(1.0, 0.4, 0.25))
	for i in 14:
		fx.append({"type": "ember", "p": a.position + Vector2(dir * rng.randf_range(0, 16), -rng.randf_range(20, 44)),
			"v": Vector2(rng.randf_range(-10, 10), -rng.randf_range(20, 50)), "r": 1.8, "col": Color(1.0, 0.3, 0.12), "life": 1.0, "age": 0.0})
		await wait(1)
	for k in 2:
		a.set_pose("windup" if k == 0 else "lowwind")
		await wait(5)
		a.set_pose("slash" if k == 0 else "slash_up", {"echo": 2})
		if k == 0:
			_arc(a, -110, 80, 26.0, Color(1.0, 0.35, 0.15))
		else:
			_arc(a, 80, -110, 26.0, Color(1.0, 0.35, 0.15))
		_light_hit(a, d)
		d.set_pose("hurt", {"lean": -10 - k * 6})
		for i in 6:
			fx.append({"type": "ember", "p": d.position + Vector2(rng.randf_range(-6, 6), -rng.randf_range(10, 34)),
				"v": Vector2(rng.randf_range(-30, 30), -rng.randf_range(10, 50)), "r": 2.0, "col": Color(1.0, 0.35, 0.15), "life": 1.0, "age": 0.0})
		await wait(7)
	a.set_pose("windup", {"fly": true})
	a.glint = 1.0
	await wait(10)
	a.set_pose("slash", {"echo": 3, "crouch": 5})
	_arc(a, -130, 90, 30.0, Color(1.0, 0.3, 0.1))
	impact(a, d, true)
	shake = 7.0
	fx.append({"type": "circle", "p": d.position, "col": Color(1.0, 0.3, 0.15), "life": 1.0, "age": 0.0})
	for i in 6:
		fx.append({"type": "puff", "p": d.position + Vector2(rng.randf_range(-8, 8), -rng.randf_range(8, 30)),
			"v": Vector2(rng.randf_range(-20, 20), -rng.randf_range(10, 30)), "r": rng.randf_range(3.0, 5.0), "col": Color(0.35, 0.1, 0.1), "life": 1.0, "age": 0.0})
	for i in 20:
		fx.append({"type": "ember", "p": d.position + Vector2(rng.randf_range(-8, 8), -rng.randf_range(6, 34)),
			"v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(30, 90), "r": rng.randf_range(1.5, 3.0), "col": Color(1.0, 0.35, 0.15), "life": 1.0, "age": 0.0})
	await wait(26)
	a.set_pose("ready")
	await wait(6)
	await _tween_dim(0.0, 12)


## Imp far critical: "HEE HEE!" Gone in a puff of brimstone; it pops up
## behind the foe for a jab in the back, vanishes again, drops on them
## spear-first from above, and pops back home.
func anim_now_you_see_me(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var home := a.position
	await _crit_charge(a)
	_text_pop("HEE HEE!", Vector2(clampf(a.position.x - 16.0, 4.0, W - 50.0), a.position.y - 48.0), Color(1.0, 0.6, 0.3))
	await wait(14)
	_brimstone(a.position)
	a.alpha = 0.0
	await wait(14)
	a.position = Vector2(clampf(d.position.x + dir * 26.0, 14.0, W - 14.0), GROUND)
	a.facing = -dir
	_brimstone(a.position)
	a.alpha = 1.0
	a.set_pose("thrust_wind")
	await wait(8)
	a.set_pose("thrust", {"echo": 1})
	_light_hit(a, d)
	d.set_pose("hurt", {"lean": 16})
	await wait(12)
	_brimstone(a.position)
	a.alpha = 0.0
	await wait(10)
	var top := d.position + Vector2(-dir * 6.0, -60.0)
	a.position = top
	a.facing = dir
	_brimstone(top)
	a.alpha = 1.0
	a.set_pose("crit_ready")
	a.glint = 1.0
	await wait(10)
	a.trail = true
	a.set_pose("thrust", {"echo": 2})
	var land := Vector2(d.position.x - dir * 16.0, GROUND)
	for i in 6:
		a.position = top.lerp(land, (i + 1) / 6.0)
		await wait(1)
	a.position = land
	impact(a, d, true)
	d.set_pose("hurt", {"crouch": 8})
	shake = 5.0
	await wait(18)
	a.trail = false
	_brimstone(a.position)
	a.alpha = 0.0
	await wait(10)
	a.position = home
	_brimstone(home)
	a.alpha = 1.0
	a.set_pose("ready")
	await wait(10)
	await _tween_dim(0.0, 12)


## Imp close critical: "NYAH NYAH!" It buzzes round and round the foe,
## jabbing from the front, from behind, from above, then darts back in
## front for the hardest jab of all.
func anim_pester(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	_text_pop("NYAH NYAH!", Vector2(clampf(a.position.x - 24.0, 4.0, W - 70.0), a.position.y - 48.0), Color(1.0, 0.6, 0.3))
	await wait(10)
	var spots := [Vector2(-dir * 20.0, -30.0), Vector2(dir * 22.0, -10.0), Vector2(-dir * 4.0, -50.0), Vector2(-dir * 22.0, -6.0)]
	a.trail = true
	for k in spots.size():
		var from := a.position
		var to: Vector2 = d.position + spots[k]
		to.x = clampf(to.x, 12.0, W - 12.0)
		a.set_pose("jump")
		for i in 6:
			var f := float(i + 1) / 6.0
			a.position = from.lerp(to, f) - Vector2(0, sin(f * PI) * 6.0)
			await wait(1)
		a.facing = 1 if d.position.x > a.position.x else -1
		a.set_pose("thrust", {"echo": 1})
		_light_hit(a, d)
		d.set_pose("hurt", {"lean": -8 if k % 2 == 0 else 8})
		await wait(6)
	var from2 := a.position
	var fin := Vector2(d.position.x - dir * _reach(a, d), GROUND)
	a.set_pose("jump")
	for i in 6:
		a.position = from2.lerp(fin, (i + 1) / 6.0)
		await wait(1)
	a.position = fin
	a.facing = dir
	a.set_pose("thrust_wind")
	a.glint = 1.0
	await wait(8)
	a.set_pose("thrust", {"echo": 3})
	impact(a, d, true)
	await wait(20)
	a.trail = false
	a.set_pose("ready")
	await wait(6)
	await _tween_dim(0.0, 12)


## A burst of party confetti, mostly toward dir (0: all round).
func _party_pop(p: Vector2, dir: int, n: int) -> void:
	var cols := [Color("#ff4a4a"), Color("#ffd23a"), Color("#3ac8ff"), Color("#6ae06a"), Color("#ff7ae0"), Color("#ffffff")]
	for i in n:
		var v := Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(40, 120) + Vector2(dir * 60.0, -50.0)
		fx.append({"type": "confetti", "p": p, "v": v, "col": cols[i % cols.size()], "spin": rng.randf_range(6, 14), "life": 1.0, "age": 0.0})


## A splash of goo: droplets that fly out and drip down.
func _goo_splat(p: Vector2, big: bool) -> void:
	for i in (18 if big else 9):
		fx.append({"type": "droplet", "p": p + Vector2(rng.randf_range(-3, 3), rng.randf_range(-3, 3)),
			"v": Vector2(rng.randf_range(-90, 90), -rng.randf_range(20, 110)), "col": Color(0.35, 0.85, 0.95).lerp(Color(0.7, 1.0, 1.0), rng.randf()),
			"life": 1.0, "age": 0.0})
	fx.append({"type": "circle", "p": p + Vector2(0, 16), "col": Color(0.4, 0.9, 0.95), "life": 1.0, "age": 0.0})


## Ooze: the slime girl lobs blobs of goo in high arcs that splat on the
## target.
func _spell_ooze(a: Fighter, p: Vector2, big: bool) -> void:
	var from := a.position + Vector2(a.facing * 10, -34)
	var to := p + Vector2(0, -16)
	var n := 3 if big else 1
	for i in n:
		var c := to + Vector2(rng.randf_range(-4, 4), rng.randf_range(-4, 4))
		fx.append({"type": "orb", "a": from, "b": (from + c) * 0.5 + Vector2(0, -50.0 - i * 10.0), "c": c, "dur": 0.35, "big": big,
			"col": Color(0.4, 0.9, 0.95), "life": 1.0, "age": 0.0})
		await wait(5)
	await wait(18)
	_goo_splat(to, big)


## Clown's shot: the blunderbuss comes up, BLAM, and a puff of confetti.
func _clown_shot(a: Fighter, d: Fighter, outcome: String) -> void:
	a.set_pose("aim")
	await wait(10)
	if outcome == "miss":
		_dodge(d, _away(a, d))
	_bang(a, d, false, outcome != "miss")
	_text_pop("BLAM!", a.position + Vector2(a.facing * 6 - 10, -44), Color(1.0, 0.85, 0.3))
	_party_pop(a.position + Vector2(a.facing * 18, -20), a.facing, 8)
	if outcome != "miss":
		impact(a, d, false)
	a.position.x -= a.facing * 2.0
	await wait(14)
	a.position.x += a.facing * 2.0
	a.set_pose("ready")
	a.stance = "neutral"
	await wait(4)


## Succubus far critical: "COME HERE..." She blows a kiss; a heart floats over
## and the charmed foe drifts toward her in a daze, little hearts circling
## their head; then the whip, three times, and the heart breaks.
func anim_fatal_attraction(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready")
	_text_pop("COME HERE...", Vector2(clampf(a.position.x - 30.0, 4.0, W - 80.0), a.position.y - 58.0), Color(1.0, 0.55, 0.8))
	await wait(12)
	var h := {"type": "heart", "p": a.position + Vector2(dir * 8, -32), "s": 3.2, "col": Color(1.0, 0.35, 0.65), "life": 1.0, "age": 0.0}
	fx.append(h)
	var h0: Vector2 = h["p"]
	var h1 := d.position + Vector2(0, -30)
	for i in 26:
		var f := float(i + 1) / 26.0
		h["p"] = h0.lerp(h1, f) + Vector2(0, -sin(f * PI) * 16.0 + sin(f * TAU * 2.0) * 3.0)
		await wait(1)
	d.flash = 0.6
	fx.append({"type": "circle", "p": d.position, "col": Color(1.0, 0.45, 0.75), "life": 1.0, "age": 0.0})
	h["fade"] = true
	var orbit := []
	for k in 3:
		var oh := {"type": "heart", "p": d.position, "s": 1.5, "col": Color(1.0, 0.5, 0.75), "life": 1.0, "age": 0.0}
		fx.append(oh)
		orbit.append(oh)
	var x0 := d.position.x
	var x1 := x0
	if absf(x0 - a.position.x) > 44.0:
		x1 = a.position.x + dir * 44.0
	var fr := 0
	for i in 30:
		fr += 1
		d.position.x = lerpf(x0, x1, float(i + 1) / 30.0)
		d.set_pose("idle", {"lean": sin(i * 0.35) * 8.0})
		for k in 3:
			var ang := fr * 0.25 + k * TAU / 3.0
			orbit[k]["p"] = d.position + Vector2(cos(ang) * 9.0, -50.0 + sin(ang) * 3.0)
		await wait(1)
	for k in 3:
		a.set_pose("windup" if k % 2 == 0 else "lowwind")
		for j in 4:
			fr += 1
			for m in 3:
				orbit[m]["p"] = d.position + Vector2(cos(fr * 0.25 + m * TAU / 3.0) * 9.0, -50.0 + sin(fr * 0.25 + m * TAU / 3.0) * 3.0)
			await wait(1)
		a.set_pose("slash" if k % 2 == 0 else "slash_up", {"echo": 1})
		_light_hit(a, d)
		d.set_pose("hurt", {"lean": -8 - k * 4})
		for i in 4:
			fx.append({"type": "ember", "p": d.position + Vector2(rng.randf_range(-6, 6), -rng.randf_range(10, 34)),
				"v": Vector2(rng.randf_range(-30, 30), -rng.randf_range(10, 50)), "r": 2.0, "col": Color(1.0, 0.3, 0.6), "life": 1.0, "age": 0.0})
		for j in 6:
			fr += 1
			for m in 3:
				orbit[m]["p"] = d.position + Vector2(cos(fr * 0.25 + m * TAU / 3.0) * 9.0, -50.0 + sin(fr * 0.25 + m * TAU / 3.0) * 3.0)
			await wait(1)
	for oh in orbit:
		oh["fade"] = true
	var bh := {"type": "heart", "p": d.position + Vector2(0, -56), "s": 3.6, "col": Color(1.0, 0.3, 0.6), "life": 1.0, "age": 0.0}
	fx.append(bh)
	a.set_pose("crit_ready", {"lash": 0.7, "wang": -95.0})
	a.glint = 1.0
	await wait(10)
	a.set_pose("windup")
	await wait(5)
	for i in 3:
		a.set_pose("slash", {"lash": 0.45 + 0.18 * i, "echo": 2})
		await wait(1)
	a.set_pose("slash", {"lash": 1.0, "crack": true, "echo": 3})
	_text_pop("HEARTBREAKER!", Vector2(clampf(d.position.x - 36.0, 4.0, W - 96.0), d.position.y - 78.0), Color(1.0, 0.45, 0.7))
	impact(a, d, true)
	shake = 6.0
	flash = 0.3
	for i in 18:
		fx.append({"type": "ember", "p": d.position + Vector2(rng.randf_range(-8, 8), -rng.randf_range(6, 36)),
			"v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(30, 90), "r": rng.randf_range(1.5, 3.0), "col": Color(1.0, 0.3, 0.55), "life": 1.0, "age": 0.0})
	for i in 14:
		bh["split"] = (i + 1) / 14.0
		if i < 10:
			d.position.x = lerpf(x1, x0, 1.0 - pow(1.0 - (i + 1) / 10.0, 2.0))
		await wait(1)
	d.position.x = x0
	bh["fade"] = true
	a.set_pose("slash", {"lash": 0.85})
	await wait(14)
	a.set_pose("ready")
	await wait(6)
	await _tween_dim(0.0, 12)


## Succubus close critical: "HOW DARE YOU." Her wings beat and she rises
## over the foe, lashing down at them three times in pink hellfire, then
## swoops down for the last crack of the whip.
func anim_hell_hath_no_fury(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var home := a.position
	await _crit_charge(a)
	a.set_pose("crit_ready", {"fly": true})
	_text_pop("HOW DARE YOU.", Vector2(clampf(a.position.x - 34.0, 4.0, W - 90.0), a.position.y - 58.0), Color(1.0, 0.4, 0.6))
	await wait(14)
	var top := Vector2(lerpf(home.x, d.position.x, 0.35), GROUND - 44.0)
	_dust(home)
	for i in 14:
		var f := float(i + 1) / 14.0
		a.position = home.lerp(top, f * (2.0 - f))
		a.set_pose("jump", {"fly": true})
		await wait(1)
	for k in 3:
		a.set_pose("windup", {"fly": true})
		await wait(5)
		a.set_pose("plunge", {"fly": true, "echo": 2, "wang": 38.0 + k * 6.0, "wlen": 46.0})
		_light_hit(a, d)
		d.set_pose("hurt", {"crouch": 3 + k * 2})
		for i in 6:
			fx.append({"type": "ember", "p": d.position + Vector2(rng.randf_range(-8, 8), -rng.randf_range(8, 36)),
				"v": Vector2(rng.randf_range(-30, 30), -rng.randf_range(10, 60)), "r": 2.2, "col": Color(1.0, 0.3, 0.55), "life": 1.0, "age": 0.0})
		await wait(7)
	a.set_pose("crit_ready", {"fly": true, "lash": 0.7, "wang": -95.0})
	a.glint = 1.0
	await wait(10)
	var land := Vector2(d.position.x - dir * minf(_reach(a, d), 40.0), GROUND)
	a.trail = true
	for i in 7:
		var f := float(i + 1) / 7.0
		a.position = top.lerp(land, f * f)
		a.set_pose("windup", {"fly": true})
		await wait(1)
	a.position = land
	a.set_pose("slash", {"lash": 1.0, "crack": true, "echo": 3, "fly": true})
	impact(a, d, true)
	shake = 7.0
	flash = 0.4
	fx.append({"type": "circle", "p": d.position, "col": Color(1.0, 0.3, 0.6), "life": 1.0, "age": 0.0})
	for i in 20:
		fx.append({"type": "ember", "p": d.position + Vector2(rng.randf_range(-12, 12), -rng.randf_range(0, 30)),
			"v": Vector2(rng.randf_range(-40, 40), -rng.randf_range(30, 90)), "r": rng.randf_range(1.5, 3.0), "col": Color(1.0, 0.3, 0.55), "life": 1.0, "age": 0.0})
	await wait(22)
	a.trail = false
	a.set_pose("ready")
	await wait(6)
	await _tween_dim(0.0, 12)


## Banshee far critical: she rises, hair streaming, and keens: rings of
## sound roll out across the field one after another while the foe
## shudders, until the last of them bursts right over them.
func anim_the_keening(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var home := a.position
	a.set_pose("cast_up", {"wail": true})
	a.glint = 1.0
	await _tween_dim(0.7, 10)
	for i in 12:
		a.position = home + Vector2(0, -12.0 * (i + 1) / 12.0)
		await wait(1)
	_text_pop("AAAAAAHHHH...", Vector2(clampf(a.position.x - 40.0, 4.0, W - 110.0), a.position.y - 72.0), Color(0.75, 1.0, 0.95))
	var mouth := a.position + Vector2(dir * 8, -36)
	for i in 40:
		if i % 4 == 0:
			_sound_ring(mouth, dir, 70.0, Color(0.7, 1.0, 0.92))
		if i > 10 and i % 6 == 0:
			d.set_pose("hurt", {"lean": -6 - (i % 12)})
			d.flash = 0.4
		shake = maxf(shake, 1.0)
		await wait(1)
	_sound_ring(d.position + Vector2(0, -24), 0, 90.0, Color(0.85, 1.0, 0.95))
	_sound_ring(d.position + Vector2(0, -24), 0, 60.0, Color(0.6, 0.95, 0.9))
	impact(a, d, true)
	flash = 0.5
	shake = 6.0
	for i in 16:
		fx.append({"type": "spark", "p": d.position + Vector2(0, -24), "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(40, 120),
			"col": Color(0.75, 1.0, 0.95), "life": 1.0, "age": 0.0})
	await wait(24)
	a.set_pose("ready")
	var up := a.position
	for i in 10:
		a.position = up.lerp(home, (i + 1) / 10.0)
		await wait(1)
	a.position = home
	await wait(6)
	await _tween_dim(0.0, 12)


## Banshee close critical: "...SO COLD..." She streams straight through the
## foe, leaving them rimed with frost; turns, face to face, and shrieks;
## then drifts back through them home.
func anim_grave_chill(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var home := a.position
	a.set_pose("cast")
	_text_pop("...SO COLD...", Vector2(clampf(a.position.x - 30.0, 4.0, W - 80.0), a.position.y - 64.0), Color(0.7, 0.95, 1.0))
	await wait(16)
	var far := Vector2(clampf(d.position.x + dir * 30.0, 12.0, W - 12.0), GROUND)
	a.trail = true
	a.alpha = 0.55
	for i in 12:
		a.position = home.lerp(far, (i + 1) / 12.0)
		fx.append({"type": "puff", "p": a.position + Vector2(rng.randf_range(-4, 4), -rng.randf_range(8, 30)), "v": Vector2(-dir * 10, -6),
			"r": rng.randf_range(2.5, 4.0), "col": Color(0.75, 0.92, 1.0), "life": 1.0, "age": 0.0})
		if i == 6:
			d.flash = 0.8
			_light_hit(a, d)
			d.set_pose("hurt", {"crouch": 4})
		await wait(1)
	a.alpha = 1.0
	a.trail = false
	for i in 14:
		if i % 2 == 0:
			fx.append({"type": "spark", "p": d.position + Vector2(rng.randf_range(-8, 8), -rng.randf_range(4, 36)), "v": Vector2(rng.randf_range(-8, 8), -rng.randf_range(4, 16)),
				"col": Color(0.8, 0.96, 1.0), "life": 1.0, "age": 0.0})
		await wait(1)
	a.facing = -dir
	a.set_pose("cast_up", {"wail": true})
	a.glint = 1.0
	await wait(8)
	_text_pop("SHRIEEEK!", Vector2(clampf(a.position.x - 30.0, 4.0, W - 80.0), a.position.y - 66.0), Color(0.75, 1.0, 0.95))
	for k in 3:
		_sound_ring(a.position + Vector2(-dir * 8, -36), -dir, 80.0, Color(0.7, 1.0, 0.92))
		await wait(3)
	impact(a, d, true)
	shake = 7.0
	flash = 0.4
	await wait(20)
	a.set_pose("ready")
	a.alpha = 0.55
	for i in 12:
		a.position = far.lerp(home, (i + 1) / 12.0)
		await wait(1)
	a.alpha = 1.0
	a.position = home
	a.facing = dir
	await wait(6)
	await _tween_dim(0.0, 12)


## Acrobat far critical: "HUP!" A sprint in with the pole lowered, then she
## vaults: a high somersault right over the gap that comes down pole-first
## on the foe. "TA-DA!"
func anim_pole_vault(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	_text_pop("HUP!", a.position + Vector2(dir * 4 - 8, -50), Color(1.0, 0.7, 0.85))
	var x0 := a.position.x
	var xp := d.position.x - dir * 64.0
	if dir * (xp - x0) < 0.0:
		xp = x0
	for i in 14:
		a.position.x = lerpf(x0, xp, float(i + 1) / 14.0)
		a.set_pose("run" if (i / 3) % 2 == 0 else "run2")
		if i % 4 == 0:
			_dust(a.position)
		await wait(1)
	a.set_pose("thrust", {"echo": 1})
	_dust(a.position + Vector2(dir * 14, 0))
	await wait(4)
	var p0 := a.position
	var land := Vector2(d.position.x - dir * 20.0, GROUND)
	a.trail = true
	for i in 22:
		var f := float(i + 1) / 22.0
		a.position = p0.lerp(land, f) - Vector2(0, sin(f * PI) * 64.0)
		if f < 0.75:
			a.set_pose("jump", {"rot": 360.0 * f / 0.75, "echo": 1})
		else:
			a.set_pose("windup")
		await wait(1)
	a.position = land
	a.set_pose("slash", {"echo": 3, "crouch": 6})
	_arc(a, -120, 75, 28, Color(1.0, 0.7, 0.85))
	impact(a, d, true)
	shake = 7.0
	_dust(d.position)
	fx.append({"type": "circle", "p": d.position, "col": Color(1.0, 0.6, 0.8), "life": 1.0, "age": 0.0})
	await wait(14)
	a.trail = false
	a.set_pose("crit_ready")
	_text_pop("TA-DA!", a.position + Vector2(dir * 4 - 12, -54), Color(1.0, 0.85, 0.4))
	await wait(18)
	a.set_pose("ready")
	await wait(6)
	await _tween_dim(0.0, 12)


## Acrobat close critical: "ALLEZ-OOP!" Two cartwheels in, the pole cracking
## down at the end of each; it whirls; then she springs straight up off it
## into a somersault and comes down with everything she has.
func anim_cartwheel_crash(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	_text_pop("ALLEZ-OOP!", Vector2(clampf(a.position.x - 24.0, 4.0, W - 70.0), a.position.y - 54.0), Color(1.0, 0.7, 0.85))
	await wait(8)
	for k in 2:
		var xs := a.position.x
		var xe := xs + dir * 10.0
		if dir * (d.position.x - xe) < 16.0:
			xe = d.position.x - dir * 16.0
		if dir * (xe - xs) < 0.0:
			xe = xs
		for i in 10:
			var f := float(i + 1) / 10.0
			a.position = Vector2(lerpf(xs, xe, f), GROUND - sin(f * PI) * 10.0)
			a.set_pose("jump", {"rot": 360.0 * f, "echo": 1})
			await wait(1)
		a.position.y = GROUND
		a.set_pose("slash", {"echo": 2})
		_arc(a, -100, 70, 24, Color(1.0, 0.8, 0.9))
		_light_hit(a, d)
		d.set_pose("hurt", {"lean": -8 - k * 6})
		await wait(6)
	for w in 2:
		for j in 4:
			a.set_pose("ready", {"sword": j * 90 + 45, "arm": 30, "echo": 2, "lean": 10})
			await wait(1)
		_arc(a, -170, 170, 20, Color(1.0, 0.8, 0.9))
		_light_hit(a, d)
	var p0 := a.position
	a.glint = 1.0
	a.trail = true
	for i in 18:
		var f := float(i + 1) / 18.0
		a.position = p0 - Vector2(0, sin(f * PI) * 40.0)
		if f < 0.8:
			a.set_pose("jump", {"rot": -360.0 * f / 0.8, "echo": 1})
		else:
			a.set_pose("windup")
		await wait(1)
	a.position = p0
	a.set_pose("slash", {"echo": 3, "crouch": 6})
	_arc(a, -130, 80, 30, Color(1.0, 0.7, 0.85))
	impact(a, d, true)
	shake = 7.0
	flash = 0.3
	_dust(d.position)
	await wait(14)
	a.trail = false
	a.set_pose("crit_ready")
	_text_pop("TA-DA!", a.position + Vector2(dir * 4 - 12, -54), Color(1.0, 0.85, 0.4))
	await wait(18)
	a.set_pose("ready")
	await wait(6)
	await _tween_dim(0.0, 12)


## Clown far critical: he takes careful aim... click. Out pops a little
## "BANG!" flag. "HONK HONK!" He doubles over laughing while the foe lowers
## their guard; the flag springs back in, and this time it is real.
func anim_bang_flag(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	a.set_pose("aim")
	await wait(12)
	a.glint = 1.0
	await wait(8)
	var mz := a.position + Vector2(dir * 18, -21)
	var fl := {"type": "bangflag", "p": mz, "dir": dir, "ext": 0.0, "life": 1.0, "age": 0.0}
	fx.append(fl)
	for i in 6:
		fl["ext"] = (i + 1) / 6.0
		await wait(1)
	_text_pop("BANG!", mz + Vector2(dir * 18 - 12, -14), Color(1.0, 0.3, 0.3))
	await wait(14)
	_text_pop("HONK HONK!", Vector2(clampf(a.position.x - 26.0, 4.0, W - 70.0), a.position.y - 58.0), Color(1.0, 0.85, 0.4))
	d.set_pose("idle")
	for i in 18:
		a.set_pose("ready", {"lean": -4 - absf(sin(i * 0.7)) * 12.0})
		await wait(1)
	a.set_pose("aim", {"crouch": 4})
	for i in 4:
		fl["ext"] = 1.0 - (i + 1) / 4.0
		await wait(1)
	fl["life"] = 0.0
	await wait(10)
	_bang(a, d, false, true)
	_bang(a, d, true, true)
	_text_pop("KA-BOOM!", Vector2(clampf(d.position.x - 24.0, 4.0, W - 70.0), d.position.y - 64.0), Color(1.0, 0.6, 0.3))
	flash = 0.5
	shake = 7.0
	for i in 3:
		fx.append({"type": "puff", "p": mz + Vector2(dir * rng.randf_range(0, 10), rng.randf_range(-4, 4)), "v": Vector2(dir * rng.randf_range(10, 40), -rng.randf_range(4, 20)),
			"r": rng.randf_range(1.6, 2.6), "life": 1.0, "age": 0.0})
	_party_pop(d.position + Vector2(0, -24), 0, 30)
	impact(a, d, true)
	var x0 := a.position.x
	for i in 6:
		a.position.x = x0 - dir * 8.0 * sin((i + 1) / 6.0 * PI * 0.5)
		a.set_pose("ready", {"lean": -14})
		await wait(1)
	await wait(14)
	for i in 6:
		a.position.x = lerpf(x0 - dir * 8.0, x0, (i + 1) / 6.0)
		await wait(1)
	a.position.x = x0
	a.set_pose("ready")
	await wait(6)
	await _tween_dim(0.0, 12)


## Clown close critical: "HEY! CATCH!" A cream pie out of nowhere, straight
## in the face; and while the foe paws at the cream he levels the blunderbuss
## right at them. "...AND BANG."
func anim_pie_in_the_face(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	a.set_pose("ready")
	_text_pop("HEY! CATCH!", Vector2(clampf(a.position.x - 26.0, 4.0, W - 70.0), a.position.y - 58.0), Color(1.0, 0.85, 0.4))
	await wait(12)
	var pie := {"type": "pie", "p": a.position + Vector2(dir * 8, -26), "dir": dir, "stuck": false, "life": 1.0, "age": 0.0}
	fx.append(pie)
	var p0: Vector2 = pie["p"]
	a.set_pose("thrust_wind")
	await wait(5)
	a.set_pose("thrust")
	var face := d.position + Vector2(-dir * 2.0, -34.0)
	for i in 6:
		pie["p"] = p0.lerp(face, (i + 1) / 6.0) - Vector2(0, sin((i + 1) / 6.0 * PI) * 6.0)
		await wait(1)
	pie["stuck"] = true
	pie["p"] = face
	_text_pop("SPLAT!", Vector2(clampf(d.position.x - 16.0, 4.0, W - 50.0), d.position.y - 64.0), Color(1.0, 0.95, 0.85))
	_light_hit(a, d)
	d.set_pose("hurt", {"lean": -14})
	for i in 14:
		fx.append({"type": "droplet", "p": face, "v": Vector2(rng.randf_range(-80, 80), -rng.randf_range(10, 90)),
			"col": Color(1, 0.98, 0.92), "life": 1.0, "age": 0.0})
	await wait(14)
	a.set_pose("aim")
	a.glint = 1.0
	for i in 14:
		d.set_pose("hurt", {"lean": sin(i * 0.7) * 10.0})
		pie["p"] = d.position + Vector2(-dir * 2.0, -34.0)
		await wait(1)
	_text_pop("...AND BANG.", Vector2(clampf(a.position.x - 30.0, 4.0, W - 80.0), a.position.y - 58.0), Color(1.0, 0.6, 0.3))
	await wait(8)
	_bang(a, d, false, true)
	flash = 0.5
	shake = 7.0
	pie["fade"] = true
	_party_pop(d.position + Vector2(0, -24), dir, 28)
	impact(a, d, true)
	await wait(22)
	a.set_pose("ready")
	await wait(6)
	await _tween_dim(0.0, 12)


## Slime girl far critical: "DRIP DROP!" She flings blob after blob of goo
## straight up out of sight... a beat... and it rains down on the foe, then
## one great dollop on top. SPLOOSH!
func anim_ooze_rain(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var col := Color(0.4, 0.9, 0.95)
	a.set_pose("cast_up")
	a.glint = 1.0
	_text_pop("DRIP DROP!", Vector2(clampf(a.position.x - 26.0, 4.0, W - 70.0), a.position.y - 60.0), Color(0.5, 0.95, 1.0))
	var hand := a.position + Vector2(dir * 8, -40)
	for k in 4:
		fx.append({"type": "orb", "a": hand, "b": hand + Vector2(dir * 6, -60), "c": hand + Vector2(dir * 12, -150), "dur": 0.3, "big": false,
			"col": col, "life": 1.0, "age": 0.0})
		await wait(5)
	await _tween_dim(0.5, 8)
	await wait(10)
	var lands := []
	for fr in 44:
		if fr % 4 == 0 and fr < 32:
			var xx := d.position.x + rng.randf_range(-14, 14)
			var hit := Vector2(xx, d.position.y - rng.randf_range(6, 30))
			fx.append({"type": "orb", "a": Vector2(xx, -20), "b": Vector2(xx, hit.y * 0.5), "c": hit, "dur": 0.2, "big": false,
				"col": col, "life": 1.0, "age": 0.0})
			lands.append([fr + 12, hit])
		for l in lands:
			if l[0] == fr:
				_goo_splat(l[1], false)
				if fr % 8 == 0:
					_light_hit(a, d)
					d.set_pose("hurt", {"crouch": 3})
		await wait(1)
	a.set_pose("cast")
	fx.append({"type": "orb", "a": Vector2(d.position.x, -40), "b": Vector2(d.position.x, d.position.y - 90), "c": d.position + Vector2(0, -20),
		"dur": 0.3, "big": true, "col": col, "life": 1.0, "age": 0.0})
	await wait(18)
	_text_pop("SPLOOSH!", Vector2(clampf(d.position.x - 22.0, 4.0, W - 70.0), d.position.y - 62.0), Color(0.5, 0.95, 1.0))
	impact(a, d, true)
	shake = 6.0
	_goo_splat(d.position + Vector2(0, -20), true)
	_goo_splat(d.position + Vector2(0, -10), true)
	await wait(24)
	a.set_pose("ready")
	await wait(6)
	await _tween_dim(0.0, 12)


## Slime girl close critical: "BLUB BLUB!" A bubble swells from her palm and
## closes round the foe, lifting them off their feet; they bob about inside
## it, helpless, until she snaps her fingers. POP! And down they come.
func anim_bubble_trap(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	a.set_pose("cast")
	_text_pop("BLUB BLUB!", Vector2(clampf(a.position.x - 26.0, 4.0, W - 70.0), a.position.y - 60.0), Color(0.5, 0.95, 1.0))
	await wait(10)
	var b := {"type": "bubble", "p": a.position + Vector2(dir * 10, -32), "r": 2.0, "life": 1.0, "age": 0.0}
	fx.append(b)
	var b0: Vector2 = b["p"]
	var y0 := d.position.y
	var tgt := d.position + Vector2(0, -22)
	for i in 18:
		var f := float(i + 1) / 18.0
		b["p"] = b0.lerp(tgt, f)
		b["r"] = lerpf(2.0, 24.0, f)
		await wait(1)
	_light_hit(a, d)
	for i in 34:
		var f := float(i + 1) / 34.0
		d.position.y = y0 - sin(minf(f * 1.5, 1.0) * PI * 0.5) * 22.0 + sin(i * 0.3) * 2.0
		b["p"] = d.position + Vector2(0, -22)
		d.set_pose("hurt", {"lean": sin(i * 0.5) * 14.0})
		await wait(1)
	a.set_pose("cast_up")
	a.glint = 1.0
	await wait(10)
	var bp: Vector2 = b["p"]
	b["life"] = 0.0
	_text_pop("POP!", Vector2(clampf(bp.x - 12.0, 4.0, W - 40.0), bp.y - 34.0), Color(0.7, 1.0, 1.0))
	flash = 0.3
	for i in 20:
		var ang := TAU * i / 20.0
		fx.append({"type": "droplet", "p": bp + Vector2.from_angle(ang) * 24.0, "v": Vector2.from_angle(ang) * rng.randf_range(30, 70),
			"col": Color(0.55, 0.95, 1.0), "life": 1.0, "age": 0.0})
	var yt := d.position.y
	for i in 6:
		var f := float(i + 1) / 6.0
		d.position.y = lerpf(yt, y0, f * f)
		await wait(1)
	d.position.y = y0
	impact(a, d, true)
	shake = 6.0
	_dust(d.position)
	await wait(22)
	a.set_pose("ready")
	await wait(6)
	await _tween_dim(0.0, 12)


## An arrow loosed from any point (from the sky, say) straight at another.
func _sky_arrow(a: Fighter, from: Vector2, to: Vector2, power: bool) -> void:
	var w := {"type": "arrow", "p": from, "v": Vector2.ZERO, "facing": float(a.facing), "power": power, "pal": a.pal,
		"dirv": (to - from).normalized(), "life": 1.0, "age": 0.0}
	fx.append(w)
	var n := maxi(3, int(from.distance_to(to) / 11.0))
	for i in n:
		w["p"] = from.lerp(to, float(i + 1) / n)
		if power:
			_streak_fx(w["p"], 18.0)
		await wait(1)
	w["life"] = 0.0


## Harpy far critical: "SKREEEE!" She beats her wings and climbs high over
## the field, then looses arrow after arrow down on the foe from above in a
## storm of falling feathers, the last one a killing shot; and glides home.
func anim_featherstorm(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var home := a.position
	_text_pop("SKREEEE!", Vector2(clampf(a.position.x - 22.0, 4.0, W - 60.0), a.position.y - 58.0), Color(1.0, 0.8, 0.45))
	a.set_pose("ready", {"fly": true})
	var top := Vector2(lerpf(home.x, d.position.x, 0.3), GROUND - 70.0)
	for i in 16:
		var f := float(i + 1) / 16.0
		a.position = home.lerp(top, f * (2.0 - f))
		a.set_pose("ready", {"fly": true})
		if i % 4 == 0:
			_feathers(a.position + Vector2(-dir * 6, -24), 1, a.pal["wing"])
		await wait(1)
	await _tween_dim(0.5, 8)
	for k in 5:
		a.set_pose("aim", {"fly": true, "sword": 30})
		await wait(4)
		a.set_pose("aim", {"fly": true, "sword": 30, "draw": 0.0, "nock": false})
		var tgt := d.position + Vector2(rng.randf_range(-6, 6), -rng.randf_range(10, 30))
		_sky_arrow(a, a.position + Vector2(dir * 14, -16), tgt, false)
		_feathers(Vector2(d.position.x + rng.randf_range(-30, 30), 20.0), 2, a.pal["wing"])
		await wait(6)
		_light_hit(a, d)
		d.set_pose("hurt", {"crouch": 2 + k})
	a.set_pose("aim", {"fly": true, "sword": 32})
	a.glint = 1.0
	await wait(16)
	a.set_pose("aim", {"fly": true, "sword": 32, "draw": 0.0, "nock": false})
	await _sky_arrow(a, a.position + Vector2(dir * 14, -16), d.position + Vector2(0, -22), true)
	impact(a, d, true)
	shake = 6.0
	_feathers(d.position + Vector2(0, -26), 10, a.pal["wing"])
	await wait(16)
	for i in 16:
		var f := float(i + 1) / 16.0
		a.position = top.lerp(home, f * f)
		a.set_pose("ready", {"fly": f < 0.6})
		await wait(1)
	a.position = home
	a.set_pose("ready")
	await wait(8)
	await _tween_dim(0.0, 12)


## Harpy close critical: she swoops on the foe and seizes them in her
## talons, hauls them up into the air and lets go; and as they fall she
## looses an arrow straight down into them.
func anim_talon_snatch(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var home := a.position
	var y0 := d.position.y
	a.set_pose("jump", {"fly": true})
	a.glint = 1.0
	await wait(8)
	var grab := Vector2(d.position.x, GROUND - 30.0)
	a.trail = true
	for i in 10:
		var f := float(i + 1) / 10.0
		a.position = home.lerp(grab, f) - Vector2(0, sin(f * PI) * 14.0)
		a.set_pose("charge", {"fly": true})
		await wait(1)
	a.trail = false
	_light_hit(a, d)
	_text_pop("GOTCHA!", Vector2(clampf(d.position.x - 20.0, 4.0, W - 60.0), d.position.y - 76.0), Color(1.0, 0.8, 0.45))
	_feathers(a.position + Vector2(0, -10), 6, a.pal["wing"])
	for i in 22:
		var f := float(i + 1) / 22.0
		a.position.y = grab.y - f * 40.0 + sin(i * 0.9) * 1.0
		d.position.y = a.position.y + 30.0
		a.set_pose("ready", {"fly": true})
		d.set_pose("hurt", {"lean": sin(i * 0.7) * 12.0})
		await wait(1)
	_text_pop("BYE!", Vector2(clampf(a.position.x - 10.0, 4.0, W - 40.0), a.position.y - 52.0), Color(1.0, 0.8, 0.45))
	var drop_y := d.position.y
	a.position += Vector2(-dir * 16.0, -10.0)
	a.set_pose("aim", {"fly": true, "sword": 60})
	for i in 4:
		d.position.y = lerpf(drop_y, y0, pow((i + 1) / 10.0, 2.0))
		await wait(1)
	a.set_pose("aim", {"fly": true, "sword": 60, "draw": 0.0, "nock": false})
	_sky_arrow(a, a.position + Vector2(dir * 12, -14), d.position + Vector2(0, -20), true)
	for i in range(4, 10):
		d.position.y = lerpf(drop_y, y0, pow((i + 1) / 10.0, 2.0))
		await wait(1)
	d.position.y = y0
	impact(a, d, true)
	shake = 7.0
	_dust(d.position)
	_feathers(d.position + Vector2(0, -20), 6, a.pal["wing"])
	await wait(16)
	var up := a.position
	for i in 14:
		var f := float(i + 1) / 14.0
		a.position = up.lerp(home, f)
		a.set_pose("ready", {"fly": true})
		await wait(1)
	a.position = home
	a.set_pose("ready")
	await wait(6)
	await _tween_dim(0.0, 12)


## Angel far critical: she rises out of sight; a ray of light falls from
## heaven onto the foe, and she comes down it like a falling star, sword
## first. A cross of light, and white feathers drifting down.
func anim_judgment_from_on_high(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready", {"fly": true})
	await wait(8)
	var p0 := a.position
	_feathers(p0 + Vector2(0, -20), 6, a.pal["wing"])
	for i in 14:
		var f := float(i + 1) / 14.0
		a.position = p0 + Vector2(0, -f * f * 120.0)
		a.set_pose("jump", {"fly": true})
		await wait(1)
	await _tween_dim(0.7, 10)
	var beam := {"type": "beam", "a": Vector2(d.position.x, -10.0), "b": d.position + Vector2(0, 2), "w": 2.0, "col": Color(1.0, 0.92, 0.55),
		"hold": true, "life": 1.0, "age": 0.0}
	fx.append(beam)
	for i in 14:
		beam["w"] = 2.0 + i * 0.6
		await wait(1)
	var top := Vector2(d.position.x - dir * 10.0, GROUND - 110.0)
	var land := Vector2(d.position.x - dir * (_reach(a, d) - 4.0), GROUND)
	a.position = top
	a.trail = true
	a.glint = 1.0
	a.set_pose("plunge", {"fly": true, "echo": 2})
	for i in 10:
		var f := float(i + 1) / 10.0
		a.position = top.lerp(land, f * f)
		_holy_sparks(a.position + Vector2(0, -20), 1)
		await wait(1)
	a.position = land
	a.set_pose("slash", {"echo": 3, "crouch": 6})
	impact(a, d, true)
	shake = 7.0
	flash = 0.6
	beam["hold"] = false
	fx.append({"type": "holycross", "p": d.position + Vector2(0, -20), "life": 1.0, "age": 0.0})
	_holy_sparks(d.position + Vector2(0, -20), 16)
	_feathers(Vector2(d.position.x, 10.0), 10, a.pal["wing"])
	await wait(26)
	a.trail = false
	a.set_pose("ready")
	await wait(6)
	await _tween_dim(0.0, 12)


## Angel close critical: her wings sweep forward in one great buffet that
## staggers the foe in a blizzard of white feathers; three quick cuts in
## gold, then the last stroke leaves a cross of light.
func anim_wings_of_grace(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready", {"fly": true})
	await wait(10)
	a.set_pose("ready", {"fly": true, "lean": -12})
	await wait(4)
	_text_pop("BEGONE!", Vector2(clampf(a.position.x - 18.0, 4.0, W - 50.0), a.position.y - 60.0), Color(1.0, 0.95, 0.7))
	for i in 16:
		fx.append({"type": "feather", "p": a.position + Vector2(dir * rng.randf_range(0, 10), -rng.randf_range(10, 40)),
			"v": Vector2(dir * rng.randf_range(80, 160), rng.randf_range(-40, 20)), "col": a.pal["wing"], "ph": rng.randf_range(0.0, TAU),
			"life": 1.0, "age": 0.0})
	_light_hit(a, d)
	d.set_pose("hurt", {"lean": -18})
	_knock(d, dir, 6.0)
	await wait(12)
	for k in 3:
		a.set_pose("windup" if k % 2 == 0 else "lowwind", {"fly": true})
		await wait(4)
		a.set_pose("slash" if k % 2 == 0 else "slash_up", {"echo": 2, "fly": true})
		_arc(a, -110 if k % 2 == 0 else 80, 80 if k % 2 == 0 else -110, 26.0, Color(1.0, 0.9, 0.5))
		_light_hit(a, d)
		d.set_pose("hurt", {"lean": -8 - k * 4})
		await wait(6)
	a.set_pose("windup", {"fly": true})
	a.glint = 1.0
	await wait(10)
	a.set_pose("slash", {"echo": 3, "crouch": 5})
	_arc(a, -130, 90, 30.0, Color(1.0, 0.95, 0.7))
	impact(a, d, true)
	shake = 6.0
	flash = 0.5
	fx.append({"type": "holycross", "p": d.position + Vector2(0, -20), "life": 1.0, "age": 0.0})
	_holy_sparks(d.position + Vector2(0, -20), 14)
	await wait(26)
	a.set_pose("ready")
	await wait(6)
	await _tween_dim(0.0, 12)


## Fury far critical: "SKRAAAH!" She takes wing and comes in low, raking the
## foe with the whip as she screams past; wheels round for a second pass;
## then hangs over them for the last, cruellest crack.
func anim_the_hunt(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var home := a.position
	await _crit_charge(a)
	_text_pop("SKRAAAH!", Vector2(clampf(a.position.x - 22.0, 4.0, W - 60.0), a.position.y - 58.0), Color(1.0, 0.4, 0.3))
	a.set_pose("crit_ready", {"fly": true})
	await wait(10)
	var near_x := clampf(d.position.x - dir * 46.0, 14.0, W - 14.0)
	var far_x := clampf(d.position.x + dir * 46.0, 14.0, W - 14.0)
	var y := GROUND - 16.0
	a.trail = true
	for ps in 2:
		var xs := a.position.x
		var xe := far_x if ps == 0 else near_x
		var sy := a.position.y
		for i in 14:
			var f := float(i + 1) / 14.0
			a.position = Vector2(lerpf(xs, xe, f), lerpf(sy, y, minf(f * 3.0, 1.0)))
			a.set_pose("slash" if i % 4 < 2 else "windup", {"fly": true, "echo": 1})
			if i == 7:
				_light_hit(a, d)
				d.set_pose("hurt", {"lean": -12 if ps == 0 else 12})
				_feathers(a.position + Vector2(0, -20), 3, a.pal["wing"])
				for j in 5:
					fx.append({"type": "spark", "p": d.position + Vector2(rng.randf_range(-6, 6), -rng.randf_range(10, 34)),
						"v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(40, 100), "col": Color(1.0, 0.25, 0.2), "life": 1.0, "age": 0.0})
			await wait(1)
		a.facing = 1 if d.position.x > a.position.x else -1
		await wait(4)
	a.trail = false
	var top := Vector2(d.position.x - a.facing * 30.0, GROUND - 40.0)
	var p1 := a.position
	for i in 8:
		a.position = p1.lerp(top, (i + 1) / 8.0)
		a.set_pose("jump", {"fly": true})
		await wait(1)
	a.set_pose("crit_ready", {"fly": true, "lash": 0.7, "wang": -95.0})
	a.glint = 1.0
	await wait(10)
	a.set_pose("windup", {"fly": true})
	await wait(5)
	a.set_pose("plunge", {"fly": true, "lash": 1.0, "crack": true, "echo": 3, "wang": 45.0, "wlen": 46.0})
	impact(a, d, true)
	shake = 7.0
	flash = 0.4
	fx.append({"type": "circle", "p": d.position, "col": Color(1.0, 0.25, 0.2), "life": 1.0, "age": 0.0})
	await wait(22)
	var p2 := a.position
	for i in 12:
		a.position = p2.lerp(home, (i + 1) / 12.0)
		a.set_pose("ready", {"fly": true})
		await wait(1)
	a.position = home
	a.facing = dir
	a.set_pose("ready")
	await wait(6)
	await _tween_dim(0.0, 12)


## Fury close critical: she drops on the foe talons first and pins them,
## then the whip falls again and again, faster and faster; "VENGEANCE!"
## and the last crack.
func anim_scourge(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var home := a.position
	await _crit_charge(a)
	a.set_pose("jump", {"fly": true})
	await wait(6)
	var over := Vector2(d.position.x - dir * 6.0, GROUND - 30.0)
	for i in 8:
		var f := float(i + 1) / 8.0
		a.position = home.lerp(over, f) - Vector2(0, sin(f * PI) * 16.0)
		a.set_pose("jump", {"fly": true})
		await wait(1)
	_light_hit(a, d)
	d.set_pose("hurt", {"crouch": 8})
	shake = 3.0
	_feathers(a.position + Vector2(0, -10), 5, a.pal["wing"])
	await wait(6)
	var side := Vector2(d.position.x - dir * 36.0, GROUND - 10.0)
	for i in 6:
		a.position = over.lerp(side, (i + 1) / 6.0)
		await wait(1)
	for k in 6:
		a.set_pose("windup" if k % 2 == 0 else "lowwind", {"fly": true})
		await wait(maxi(2, 5 - k))
		a.set_pose("slash" if k % 2 == 0 else "slash_up", {"fly": true, "echo": 1})
		_light_hit(a, d)
		d.set_pose("hurt", {"crouch": 6, "lean": -6 - (k % 2) * 6})
		for j in 3:
			fx.append({"type": "spark", "p": d.position + Vector2(rng.randf_range(-6, 6), -rng.randf_range(10, 34)),
				"v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(40, 90), "col": Color(1.0, 0.25, 0.2), "life": 1.0, "age": 0.0})
		await wait(3)
	_text_pop("VENGEANCE!", Vector2(clampf(a.position.x - 28.0, 4.0, W - 80.0), a.position.y - 60.0), Color(1.0, 0.35, 0.3))
	a.set_pose("crit_ready", {"fly": true, "lash": 0.7, "wang": -95.0})
	a.glint = 1.0
	await wait(12)
	a.set_pose("windup", {"fly": true})
	await wait(4)
	a.set_pose("slash", {"fly": true, "lash": 1.0, "crack": true, "echo": 3})
	impact(a, d, true)
	shake = 7.0
	flash = 0.4
	for i in 16:
		fx.append({"type": "ember", "p": d.position + Vector2(rng.randf_range(-10, 10), -rng.randf_range(4, 34)),
			"v": Vector2(rng.randf_range(-40, 40), -rng.randf_range(20, 80)), "r": rng.randf_range(1.5, 2.8), "col": Color(1.0, 0.25, 0.2), "life": 1.0, "age": 0.0})
	await wait(20)
	var p2 := a.position
	var rest := Vector2(d.position.x - dir * minf(_reach(a, d), 44.0), GROUND)
	for i in 8:
		a.position = p2.lerp(rest, (i + 1) / 8.0)
		await wait(1)
	a.position = rest
	a.set_pose("ready")
	await wait(6)
	await _tween_dim(0.0, 12)


## Valkyrie far critical: "SKYBREAKER!" She hurls the axe; it wheels
## through the air in a golden arc, bites the foe going out and again coming
## back; she snatches it from the air and swoops in for the finishing chop.
func anim_skybreaker(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("windup", {"fly": true})
	a.glint = 1.0
	await wait(12)
	_text_pop("SKYBREAKER!", Vector2(clampf(a.position.x - 30.0, 4.0, W - 80.0), a.position.y - 62.0), Color(1.0, 0.88, 0.45))
	a.set_pose("slash", {"fly": true, "noweapon": true})
	var from := a.position + Vector2(dir * 10, -26)
	var hit := d.position + Vector2(0, -22)
	var ax := {"type": "spinaxe", "p": from, "ang": 0.0, "pal": a.pal, "life": 1.0, "age": 0.0}
	fx.append(ax)
	for leg in 2:
		var p0: Vector2 = ax["p"]
		var p1 := hit if leg == 0 else from
		var bow := -30.0 if leg == 0 else 22.0
		for i in 14:
			var f := float(i + 1) / 14.0
			ax["p"] = p0.lerp(p1, f) + Vector2(0, sin(f * PI) * bow)
			ax["ang"] = float(ax["ang"]) + dir * 0.7
			if i % 2 == 0:
				fx.append({"type": "spark", "p": ax["p"], "v": Vector2.ZERO, "col": Color(1.0, 0.85, 0.4), "life": 0.7, "age": 0.0})
			if leg == 0 and i == 13:
				_light_hit(a, d)
				d.set_pose("hurt", {"lean": -14})
				_holy_sparks(hit, 6)
			if leg == 1 and i == 1:
				_light_hit(a, d)
				d.set_pose("hurt", {"lean": 10})
			await wait(1)
	ax["life"] = 0.0
	a.set_pose("crit_ready", {"fly": true})
	await wait(10)
	var p0 := a.position
	var land := Vector2(d.position.x - dir * (_reach(a, d) - 2.0), GROUND)
	a.trail = true
	a.set_pose("windup", {"fly": true, "echo": 1})
	for i in 10:
		var f := float(i + 1) / 10.0
		a.position = p0.lerp(land, f) - Vector2(0, sin(f * PI) * 22.0)
		await wait(1)
	a.position = land
	a.set_pose("slash", {"echo": 3, "crouch": 7, "fly": true})
	_arc(a, -120, 75, 28, Color(1.0, 0.9, 0.5))
	impact(a, d, true)
	shake = 8.0
	flash = 0.5
	_dust(d.position)
	fx.append({"type": "circle", "p": d.position, "col": Color(1.0, 0.85, 0.4), "life": 1.0, "age": 0.0})
	_feathers(d.position + Vector2(0, -24), 8, a.pal["wing"])
	await wait(24)
	a.trail = false
	a.set_pose("ready")
	await wait(6)
	await _tween_dim(0.0, 12)


## Valkyrie close critical: the golden wings spread wide. "YOUR TIME HAS
## COME." Three heavy blows; then she rises on her wings, blazing gold, and
## brings the axe down in one final chop that bursts in golden light.
func anim_chooser_of_the_slain(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready", {"fly": true})
	_text_pop("YOUR TIME HAS COME.", Vector2(clampf(a.position.x - 50.0, 4.0, W - 140.0), a.position.y - 62.0), Color(1.0, 0.88, 0.45))
	await wait(18)
	for k in 3:
		a.set_pose("windup" if k != 1 else "lowwind")
		await wait(5)
		a.set_pose("slash" if k != 1 else "slash_up", {"echo": 2})
		_arc(a, -110 if k != 1 else 80, 80 if k != 1 else -110, 26.0, Color(1.0, 0.85, 0.4))
		_light_hit(a, d)
		d.set_pose("hurt", {"lean": -8 - k * 4})
		shake = 2.0 + k
		await wait(7)
	var p0 := a.position
	var top := p0 + Vector2(-dir * 4.0, -34.0)
	a.glint = 1.0
	for i in 12:
		var f := float(i + 1) / 12.0
		a.position = p0.lerp(top, f * (2.0 - f))
		a.set_pose("windup", {"fly": true, "echo": 1})
		if i % 3 == 0:
			_feathers(a.position + Vector2(-dir * 6, -24), 1, a.pal["wing"])
		await wait(1)
	fx.append({"type": "circle", "p": a.position + Vector2(0, -20), "col": Color(1.0, 0.85, 0.4), "life": 1.0, "age": 0.0})
	await wait(8)
	a.trail = true
	for i in 5:
		a.position = top.lerp(p0, (i + 1) / 5.0)
		a.set_pose("slash", {"fly": true, "echo": 3, "crouch": 4})
		await wait(1)
	a.position = p0
	_arc(a, -140, 80, 32.0, Color(1.0, 0.9, 0.5))
	impact(a, d, true)
	shake = 9.0
	flash = 0.6
	fx.append({"type": "circle", "p": d.position, "col": Color(1.0, 0.85, 0.4), "life": 1.0, "age": 0.0})
	_holy_sparks(d.position + Vector2(0, -20), 12)
	_feathers(d.position + Vector2(0, -24), 10, a.pal["wing"])
	_dust(d.position)
	await wait(24)
	a.trail = false
	a.set_pose("ready")
	await wait(6)
	await _tween_dim(0.0, 12)


## A skeletal hand clawing up out of the ground at x: it rises, clutches,
## and sinks again. Returns the fx so the caller can hold or fade it.
func _raise_hand(x: float, lean: float) -> Dictionary:
	var hb := {"type": "bonehand", "p": Vector2(x, GROUND), "rise": 0.0, "grip": 0.0, "lean": lean, "life": 1.0, "age": 0.0}
	fx.append(hb)
	_dust(Vector2(x, GROUND))
	return hb


## Soul bolt: green wisps of soul-fire fly from the skull staff to the
## target, and a bony hand snatches at them from the ground.
func _spell_soul(a: Fighter, p: Vector2, big: bool) -> void:
	var from := a.position + Vector2(a.facing * 6, -38)
	var to := p + Vector2(0, -20)
	var n := 3 if big else 2
	for i in n:
		fx.append({"type": "orb", "a": from, "b": (from + to) * 0.5 + Vector2(0, -20.0 + i * 14.0), "c": to, "dur": 0.3, "big": big,
			"col": Color(0.4, 1.0, 0.55), "life": 1.0, "age": 0.0})
		await wait(4)
	var hb := _raise_hand(p.x + a.facing * -2.0, 0.0)
	for i in 10:
		hb["rise"] = minf(1.0, (i + 1) / 6.0)
		hb["grip"] = clampf((i - 5) / 4.0, 0.0, 1.0)
		await wait(1)
	for i in 8:
		fx.append({"type": "spark", "p": to, "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(30, 80),
			"col": Color(0.4, 1.0, 0.55), "life": 1.0, "age": 0.0})
	hb["fade"] = true


## Necromancer far critical: "RISE." He plants the staff; a ripple of
## skeletal hands bursts up out of the earth one after another across the
## field toward the foe, and a whole crowd of them seizes the foe at the end.
func anim_raise_the_dead(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	a.set_pose("cast_up")
	a.glint = 1.0
	await _tween_dim(0.7, 10)
	_text_pop("RISE.", Vector2(clampf(a.position.x - 12.0, 4.0, W - 40.0), a.position.y - 64.0), Color(0.5, 1.0, 0.6))
	shake = 2.0
	var hands := []
	var x0 := a.position.x + dir * 16.0
	var x1 := d.position.x - dir * 14.0
	var n := maxi(2, int(absf(x1 - x0) / 12.0))
	for i in n:
		var hb := _raise_hand(lerpf(x0, x1, float(i) / maxf(1.0, n - 1.0)), rng.randf_range(-1.5, 1.5))
		hands.append(hb)
		for j in 3:
			for h in hands:
				if not h.get("fade", false):
					h["rise"] = minf(1.0, float(h["rise"]) + 0.35)
					h["grip"] = minf(1.0, float(h["grip"]) + 0.12)
			await wait(1)
		if i >= 2:
			hands[i - 2]["fade"] = true
	var grab := []
	for k in 5:
		var hb := _raise_hand(d.position.x + (k - 2) * 6.0, (2 - k) * 1.0)
		grab.append(hb)
	for i in 8:
		for h in grab:
			h["rise"] = minf(1.0, (i + 1) / 5.0)
		await wait(1)
	for h in hands:
		h["fade"] = true
	_light_hit(a, d)
	d.set_pose("hurt", {"crouch": 8})
	for i in 12:
		for h in grab:
			h["grip"] = minf(1.0, (i + 1) / 6.0)
		d.set_pose("hurt", {"crouch": 8, "lean": sin(i * 0.9) * 8.0})
		await wait(1)
	impact(a, d, true)
	shake = 6.0
	flash = 0.4
	fx.append({"type": "circle", "p": d.position, "col": Color(0.4, 1.0, 0.55), "life": 1.0, "age": 0.0})
	for i in 16:
		fx.append({"type": "spark", "p": d.position + Vector2(rng.randf_range(-10, 10), -rng.randf_range(0, 30)),
			"v": Vector2(rng.randf_range(-30, 30), -rng.randf_range(30, 90)), "col": Color(0.4, 1.0, 0.55), "life": 1.0, "age": 0.0})
	await wait(14)
	for h in grab:
		h["fade"] = true
	await wait(10)
	a.set_pose("ready")
	await wait(6)
	await _tween_dim(0.0, 12)


## Necromancer close critical: he reaches out a clawed hand and a green
## thread of light hooks into the foe; their soul is dragged out of them in
## wisps and into the skull on his staff. Then he closes his fist.
func anim_soul_rend(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	a.set_pose("cast")
	a.glint = 1.0
	await _tween_dim(0.6, 8)
	var from := a.position + Vector2(dir * 10, -28)
	var to := d.position + Vector2(0, -22)
	var bm := {"type": "beam", "a": from, "b": to, "w": 1.0, "col": Color(0.4, 1.0, 0.55), "hold": true, "life": 1.0, "age": 0.0}
	fx.append(bm)
	_text_pop("YOUR SOUL IS MINE.", Vector2(clampf(a.position.x - 46.0, 4.0, W - 130.0), a.position.y - 62.0), Color(0.5, 1.0, 0.6))
	var skull := a.position + Vector2(dir * 4, -46)
	for i in 36:
		bm["w"] = 1.0 + sin(i * 0.6) * 0.6
		d.set_pose("hurt", {"lean": 10.0 * dir + sin(i * 1.1) * 6.0})
		d.flash = 0.3 if i % 6 < 3 else 0.0
		if i % 4 == 0:
			fx.append({"type": "orb", "a": to + Vector2(rng.randf_range(-4, 4), rng.randf_range(-6, 6)), "b": (to + skull) * 0.5 + Vector2(0, -18), "c": skull,
				"dur": 0.35, "big": false, "col": Color(0.6, 1.0, 0.7), "life": 1.0, "age": 0.0})
		if i % 12 == 6:
			_light_hit(a, d)
		await wait(1)
	bm["hold"] = false
	a.set_pose("cast_up")
	fx.append({"type": "circle", "p": a.position, "col": Color(0.4, 1.0, 0.55), "life": 1.0, "age": 0.0})
	await wait(10)
	impact(a, d, true)
	shake = 6.0
	flash = 0.4
	for i in 16:
		fx.append({"type": "spark", "p": to, "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(40, 110),
			"col": Color(0.4, 1.0, 0.55), "life": 1.0, "age": 0.0})
	await wait(22)
	a.set_pose("ready")
	await wait(6)
	await _tween_dim(0.0, 12)


## The necromancer's SILENCER: the world goes black. "KNEEL." The ground
## round the foe splits and a ring of skeletal hands claws up and drags them
## down to their knees; a silent beat, and their soul is drawn out of them
## and up into the skull on his staff.
func anim_necromancer_silencer(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _tween_dim(0.9, 16)
	a.set_pose("cast_up")
	a.glint = 1.0
	await wait(10)
	_text_pop("KNEEL.", Vector2(clampf(d.position.x - 16.0, 4.0, W - 50.0), d.position.y - 64.0), Color(0.5, 1.0, 0.6))
	var ring := []
	for k in 6:
		ring.append(_raise_hand(d.position.x + (k - 2.5) * 6.0, (2.5 - k) * 1.2))
		for h in ring:
			h["rise"] = minf(1.0, float(h["rise"]) + 0.3)
		await wait(2)
	for i in 10:
		for h in ring:
			h["rise"] = minf(1.0, float(h["rise"]) + 0.2)
			h["grip"] = minf(1.0, (i + 1) / 8.0)
		d.set_pose("hurt", {"crouch": 4.0 + i})
		await wait(1)
	shake = 3.0
	await wait(30)
	impact(a, d, true)
	d.shown_hp = d.hp  # no countdown: the bar simply empties
	flash = 1.0
	var skull := a.position + Vector2(dir * 4, -46)
	for k in 8:
		fx.append({"type": "orb", "a": d.position + Vector2(rng.randf_range(-6, 6), -rng.randf_range(14, 30)), "b": (d.position + skull) * 0.5 + Vector2(0, -40),
			"c": skull, "dur": 0.45, "big": false, "col": Color(0.6, 1.0, 0.7), "life": 1.0, "age": 0.0})
		await wait(3)
	for h in ring:
		h["fade"] = true
	await wait(20)
	a.set_pose("ready")
	await _tween_dim(0.0, 12)


## Merman far critical: he lifts the trident and the sea answers: a great
## wave rises behind him, he rides its crest across the field and it breaks
## right over the foe with him coming down trident first.
func anim_tidal_charge(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready")
	_text_pop("RISE, O SEA!", Vector2(clampf(a.position.x - 30.0, 4.0, W - 80.0), a.position.y - 60.0), Color(0.6, 0.9, 1.0))
	var tide := {"type": "tide", "x": a.position.x + dir * 2.0, "dir": dir, "h": 0.0, "life": 1.0, "age": 0.0}
	fx.append(tide)
	for i in 16:
		var f := float(i + 1) / 16.0
		tide["h"] = 40.0 * f
		tide["x"] = a.position.x + dir * 2.0
		a.position.y = GROUND - 40.0 * f * 0.85
		await wait(1)
	var x0 := a.position.x
	var land := d.position.x - dir * (_reach(a, d) - 2.0)
	a.set_pose("thrust_wind", {"echo": 1})
	a.trail = true
	var steps := 18
	for i in steps:
		var f := float(i + 1) / steps
		a.position.x = lerpf(x0, land, f)
		tide["x"] = a.position.x + dir * 2.0
		if f > 0.7:
			tide["h"] = 40.0 * (1.0 - (f - 0.7) / 0.3 * 0.5)
		a.position.y = GROUND - float(tide["h"]) * 0.85 * (1.0 - pow(maxf(0.0, f - 0.6) / 0.4, 2.0))
		if i % 2 == 0:
			fx.append({"type": "spark", "p": Vector2(float(tide["x"]), GROUND - float(tide["h"])), "v": Vector2(dir * rng.randf_range(20, 70), -rng.randf_range(20, 60)),
				"col": Color(0.85, 0.95, 1.0), "life": 1.0, "age": 0.0})
		await wait(1)
	a.position = Vector2(land, GROUND)
	a.set_pose("thrust", {"echo": 3})
	impact(a, d, true)
	shake = 8.0
	flash = 0.3
	tide["fade"] = true
	for i in 26:
		fx.append({"type": "spark", "p": d.position + Vector2(rng.randf_range(-14, 14), -rng.randf_range(0, 20)),
			"v": Vector2(rng.randf_range(-90, 90), -rng.randf_range(40, 140)), "col": Color(0.6, 0.85, 1.0) if i % 2 == 0 else Color(1, 1, 1),
			"life": 1.0, "age": 0.0})
	await wait(24)
	a.trail = false
	a.set_pose("ready")
	await wait(6)
	await _tween_dim(0.0, 12)


## Merman close critical: he spins the trident and the water spins with it,
## a whirlpool round the foe; three thrusts out of the spray, then one
## upward heave and a geyser hurls them up.
func anim_whirlpool(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	_text_pop("DROWN!", Vector2(clampf(a.position.x - 14.0, 4.0, W - 50.0), a.position.y - 60.0), Color(0.6, 0.9, 1.0))
	for j in 8:
		a.set_pose("ready", {"sword": j * 45 + 45, "arm": 30, "echo": 2, "lean": 6})
		for k in 2:
			var ang := (j * 2 + k) * 0.8
			fx.append({"type": "spark", "p": d.position + Vector2(cos(ang) * 14.0, -6.0 + sin(ang) * 4.0),
				"v": Vector2(-sin(ang) * 60.0, -20.0), "col": Color(0.6, 0.85, 1.0), "life": 1.0, "age": 0.0})
		await wait(2)
	for k in 3:
		a.set_pose("thrust_wind")
		await wait(4)
		a.set_pose("thrust", {"echo": 2})
		_light_hit(a, d)
		d.set_pose("hurt", {"lean": -8 - k * 4})
		for i in 5:
			fx.append({"type": "spark", "p": d.position + Vector2(0, -20), "v": Vector2(dir * rng.randf_range(20, 80), -rng.randf_range(10, 60)),
				"col": Color(0.85, 0.95, 1.0), "life": 1.0, "age": 0.0})
		await wait(6)
	a.set_pose("lowwind")
	a.glint = 1.0
	await wait(10)
	a.set_pose("slash_up", {"echo": 3})
	var gy := {"type": "beam", "a": Vector2(d.position.x, GROUND), "b": Vector2(d.position.x, GROUND - 90.0), "w": 6.0, "col": Color(0.45, 0.75, 1.0),
		"hold": true, "life": 1.0, "age": 0.0}
	fx.append(gy)
	var y0 := d.position.y
	impact(a, d, true)
	shake = 7.0
	for i in 16:
		var f := float(i + 1) / 16.0
		d.position.y = y0 - sin(f * PI) * 28.0
		gy["w"] = 6.0 + sin(f * PI) * 3.0
		fx.append({"type": "spark", "p": Vector2(d.position.x + rng.randf_range(-6, 6), GROUND - rng.randf_range(10, 80)),
			"v": Vector2(rng.randf_range(-40, 40), -rng.randf_range(20, 80)), "col": Color(0.85, 0.95, 1.0), "life": 1.0, "age": 0.0})
		await wait(1)
	d.position.y = y0
	gy["hold"] = false
	_dust(d.position)
	await wait(20)
	a.set_pose("ready")
	await wait(6)
	await _tween_dim(0.0, 12)


## Lamia far critical: the hood flares wide, "HSSSS...", and she draws
## her coils back low; then she strikes like a cobra, the whole length of
## her flung across the field in a blur, the shamshir first; venom spatters.
func anim_striking_cobra(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	for i in 8:
		a.set_pose("crit_ready", {"hood": (i + 1) / 8.0})
		await wait(1)
	_text_pop("HSSSSS...", Vector2(clampf(a.position.x - 24.0, 4.0, W - 70.0), a.position.y - 60.0), Color(0.6, 1.0, 0.5))
	a.set_pose("lowwind", {"hood": 1.0, "crouch": 6, "lean": -14})
	var x0 := a.position.x
	for i in 10:
		a.position.x = x0 - dir * 4.0 * (i + 1) / 10.0
		await wait(1)
	await wait(8)
	a.glint = 1.0
	var xs := a.position.x
	var land := d.position.x - dir * (_reach(a, d) - 6.0)
	a.trail = true
	a.set_pose("thrust", {"hood": 1.0, "echo": 3, "lean": 30})
	for i in 6:
		var f := float(i + 1) / 6.0
		a.position = Vector2(lerpf(xs, land, f), GROUND - sin(f * PI) * 8.0)
		_streak_fx(a.position + Vector2(0, -18), 30.0)
		await wait(1)
	a.position = Vector2(land, GROUND)
	a.set_pose("slash", {"hood": 1.0, "echo": 3, "crouch": 5})
	_arc(a, -120, 75, 28, Color(0.6, 1.0, 0.5))
	impact(a, d, true)
	shake = 7.0
	for i in 16:
		fx.append({"type": "spark", "p": d.position + Vector2(0, -22), "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(30, 100),
			"col": Color(0.55, 1.0, 0.35), "life": 1.0, "age": 0.0})
	await wait(22)
	a.trail = false
	for i in 8:
		a.set_pose("ready", {"hood": 1.0 - (i + 1) / 8.0})
		await wait(1)
	await wait(6)
	await _tween_dim(0.0, 12)


## Lamia close critical: her tail whips round the foe and winds tight, loop
## on loop; she squeezes ("HSSS..."), cuts twice with the shamshir while
## they are held fast, then lets go with a last slash.
func anim_constrict(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready", {"hood": 1.0})
	await wait(8)
	var x0 := a.position.x
	var near := d.position.x - dir * 22.0
	for i in 6:
		a.position.x = lerpf(x0, near, (i + 1) / 6.0)
		await wait(1)
	var cl := {"type": "coil", "p": d.position, "pal": a.pal, "squeeze": 0.0, "life": 0.0, "age": 0.0}
	fx.append(cl)
	for i in 8:
		cl["life"] = (i + 1) / 8.0
		await wait(1)
	_text_pop("HSSSSS...", Vector2(clampf(a.position.x - 24.0, 4.0, W - 70.0), a.position.y - 60.0), Color(0.6, 1.0, 0.5))
	_light_hit(a, d)
	for i in 20:
		cl["squeeze"] = minf(1.0, (i + 1) / 14.0)
		d.set_pose("hurt", {"lean": sin(i * 0.8) * 5.0})
		if i % 7 == 6:
			d.flash = 0.5
		await wait(1)
	for k in 2:
		a.set_pose("windup" if k == 0 else "lowwind", {"hood": 1.0})
		await wait(4)
		a.set_pose("slash" if k == 0 else "slash_up", {"hood": 1.0, "echo": 2})
		_arc(a, -110 if k == 0 else 80, 80 if k == 0 else -110, 24.0, Color(0.6, 1.0, 0.5))
		_light_hit(a, d)
		await wait(6)
	cl["fade"] = true
	a.set_pose("windup", {"hood": 1.0})
	a.glint = 1.0
	await wait(8)
	a.set_pose("slash", {"hood": 1.0, "echo": 3, "crouch": 5})
	_arc(a, -130, 90, 30.0, Color(0.6, 1.0, 0.5))
	impact(a, d, true)
	shake = 7.0
	await wait(20)
	for i in 6:
		a.position.x = lerpf(near, x0, (i + 1) / 6.0)
		await wait(1)
	a.set_pose("ready")
	await wait(6)
	await _tween_dim(0.0, 12)


## Embers rising off a fighter (or anywhere): n of them round p.
func _embers(p: Vector2, n: int, spread: float, col: Color = Color(1.0, 0.4, 0.12)) -> void:
	for i in n:
		fx.append({"type": "ember", "p": p + Vector2(rng.randf_range(-spread, spread), rng.randf_range(-spread * 0.5, spread * 0.5)),
			"v": Vector2(rng.randf_range(-20, 20), -rng.randf_range(20, 70)), "r": rng.randf_range(1.5, 3.0), "col": col,
			"life": 1.0, "age": 0.0})


## Balrog far critical: the great wings spread and the lash burns white-hot;
## it cracks out across the whole field, coils round the foe and hauls them
## in through the fire, and he meets them with an overhead lash that bursts
## into flame.
func anim_whip_of_flame(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready", {"fly": true})
	for i in 12:
		_embers(a.position + Vector2(0, -40), 2, 18.0)
		await wait(1)
	_text_pop("BURN!", Vector2(clampf(a.position.x - 14.0, 4.0, W - 50.0), a.position.y - 80.0), Color(1.0, 0.55, 0.2))
	a.glint = 1.0
	a.set_pose("windup", {"fly": true})
	await wait(10)
	var n := 9
	for i in n:
		var f := float(i + 1) / n
		a.set_pose("slash", {"aim": _aim_pt(a, d), "lash": f * f * (3.0 - 2.0 * f), "fling": 1.0, "fly": true})
		await wait(1)
	a.set_pose("slash", {"aim": _aim_pt(a, d), "lash": 1.0, "crack": true, "fly": true})
	await wait(1)
	_sparks(_whip_tip(a), dir, 6)
	_text_pop("CRACK!", _whip_tip(a) + Vector2(-12, -26), Color(1.0, 0.6, 0.25))
	a.set_pose("slash", {"wrap": _wrap_pt(a, d), "fly": true})
	_light_hit(a, d)
	d.set_pose("hurt")
	_embers(d.position + Vector2(0, -20), 8, 6.0)
	await wait(10)
	# reel them in through the fire
	var x0 := d.position.x
	var tx := a.position.x + dir * (_reach(a, d) * 0.55)
	for i in 12:
		var f := float(i + 1) / 12.0
		d.position.x = lerpf(x0, tx, f * f)
		d.set_pose("hurt", {"lean": -30})
		a.set_pose("lowwind", {"wrap": _wrap_pt(a, d), "fly": true})
		_embers(d.position + Vector2(0, -14), 2, 6.0)
		await wait(1)
	a.set_pose("windup", {"fly": true})
	await wait(5)
	a.set_pose("slash", {"lash": 1.0, "crack": true, "echo": 3, "wang": 55.0, "fly": true})
	impact(a, d, true)
	shake = 8.0
	flash = 0.4
	fx.append({"type": "circle", "p": d.position, "col": Color(1.0, 0.4, 0.12), "life": 1.0, "age": 0.0})
	for i in 26:
		fx.append({"type": "ember", "p": d.position + Vector2(rng.randf_range(-8, 8), -rng.randf_range(6, 34)),
			"v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(30, 100), "r": rng.randf_range(1.5, 3.2),
			"col": Color(1.0, 0.4, 0.12), "life": 1.0, "age": 0.0})
	await wait(26)
	a.set_pose("ready")
	await wait(8)
	await _tween_dim(0.0, 12)


## Balrog close critical: "GRRAAAH!" The wings spread wide and the light
## dies; fire climbs in a ring round the foe, the whip cracks down twice
## through the flames, and the whole ring erupts.
func anim_inferno(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready", {"fly": true})
	fx.append({"type": "roar", "p": a.position + Vector2(dir * 30, -78), "facing": dir, "life": 1.0, "age": 0.0})
	_text_pop("GRRAAAH!", Vector2(clampf(a.position.x - 26.0, 4.0, W - 70.0), a.position.y - 84.0), Color(1.0, 0.5, 0.2))
	shake = 3.0
	await _tween_dim(0.85, 10)
	# the ring of fire climbs round the foe
	for i in 22:
		for s in [-1.0, 1.0]:
			fx.append({"type": "ember", "p": d.position + Vector2(s * rng.randf_range(12, 20), -rng.randf_range(0, 4)),
				"v": Vector2(rng.randf_range(-6, 6), -rng.randf_range(40, 90)), "r": rng.randf_range(2.0, 3.4),
				"col": Color(1.0, 0.4, 0.12), "life": 1.0, "age": 0.0})
		if i % 6 == 0:
			d.set_pose("hurt", {"lean": -8})
		await wait(1)
	for k in 2:
		a.set_pose("windup" if k == 0 else "lowwind", {"fly": true})
		await wait(4)
		a.set_pose("slash" if k == 0 else "slash_up", {"lash": 1.0, "crack": true, "echo": 2, "fly": true})
		await wait(1)
		_sparks(_whip_tip(a), dir, 5)
		_light_hit(a, d)
		_embers(d.position + Vector2(0, -20), 8, 8.0)
		d.set_pose("hurt", {"lean": -12 - k * 8})
		await wait(7)
	a.set_pose("windup", {"fly": true})
	a.glint = 1.0
	await wait(10)
	a.set_pose("slash", {"lash": 1.0, "crack": true, "echo": 3, "wang": 60.0, "fly": true})
	impact(a, d, true)
	shake = 9.0
	flash = 0.5
	fx.append({"type": "circle", "p": d.position, "col": Color(1.0, 0.45, 0.12), "life": 1.0, "age": 0.0})
	for i in 36:
		fx.append({"type": "ember", "p": d.position + Vector2(rng.randf_range(-20, 20), -rng.randf_range(0, 10)),
			"v": Vector2(rng.randf_range(-40, 40), -rng.randf_range(50, 140)), "r": rng.randf_range(2.0, 3.6),
			"col": Color(1.0, 0.4, 0.12), "life": 1.0, "age": 0.0})
	for i in 5:
		fx.append({"type": "puff", "p": d.position + Vector2(rng.randf_range(-10, 10), -rng.randf_range(10, 30)),
			"v": Vector2(rng.randf_range(-15, 15), -rng.randf_range(10, 30)), "r": rng.randf_range(3.0, 5.0),
			"col": Color(0.25, 0.12, 0.1), "life": 1.0, "age": 0.0})
	await wait(26)
	a.set_pose("ready")
	await wait(6)
	await _tween_dim(0.0, 12)


## Centaur far critical: he paws the earth, rears with a war cry and
## thunders across the field; at the foe he rears high, the forehooves crash
## down, and the labrys follows them in one great cleave.
func anim_stampede(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	for i in 4:
		a.set_pose("crit_ready", {"rear": -12.0 if i % 2 == 0 else -2.0})
		_dust(a.position + Vector2(dir * 12, 0))
		await wait(5)
	a.set_pose("windup", {"rear": -26.0})
	_text_pop("HYAAH!", Vector2(clampf(a.position.x - 18.0, 4.0, W - 60.0), a.position.y - 66.0), Color(1.0, 0.85, 0.5))
	fx.append({"type": "roar", "p": a.position + Vector2(dir * 26, -60), "facing": dir, "life": 1.0, "age": 0.0})
	await wait(14)
	a.trail = true
	var land := d.position.x - dir * (_reach(a, d) - 6.0)
	var k := 0
	while absf(land - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, land, 10.0)
		a.set_pose("ready", {"gallop": true, "lean": 20, "sword": -120, "arm": -100})
		if k % 3 == 0:
			_dust(a.position - Vector2(dir * 10, 0))
		shake = maxf(shake, 1.2)
		k += 1
		await wait(1)
	a.set_pose("windup", {"rear": -34.0})
	await wait(7)
	a.set_pose("windup", {"rear": 0.0, "crouch": 4})
	_light_hit(a, d)
	_dust(d.position + Vector2(-dir * 6, 0))
	shake = 4.0
	await wait(4)
	a.set_pose("slash", {"echo": 3, "crouch": 5})
	_arc(a, -120, 85, 32, Color(1.0, 0.9, 0.6))
	impact(a, d, true)
	shake = 8.0
	fx.append({"type": "circle", "p": d.position, "col": Color(1.0, 0.85, 0.5), "life": 1.0, "age": 0.0})
	for i in 3:
		_dust(d.position + Vector2(rng.randf_range(-12, 12), 0))
	await wait(24)
	a.trail = false
	a.set_pose("ready")
	await wait(8)
	await _tween_dim(0.0, 12)


## Centaur close critical: he rears over the foe and the forehooves batter
## them, once, twice; then he drops and swings the labrys round in a full
## circle that ends in the foe.
func anim_hoof_and_hew(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	for k in 2:
		a.set_pose("crit_ready", {"rear": -32.0})
		await wait(6)
		a.set_pose("crit_ready", {"rear": -6.0})
		_light_hit(a, d)
		d.set_pose("hurt", {"lean": -10 - k * 8})
		_dust(d.position + Vector2(-dir * 6, 0))
		shake = 3.0
		await wait(6)
	a.glint = 1.0
	for i in 10:
		a.set_pose("ready", {"sword": -90.0 + (i + 1) * 36.0, "arm": -40.0 + (i + 1) * 18.0, "echo": 2})
		await wait(1)
	a.set_pose("windup")
	await wait(5)
	a.set_pose("slash", {"echo": 3, "crouch": 5})
	_arc(a, -130, 90, 32, Color(1.0, 0.9, 0.6))
	impact(a, d, true)
	shake = 7.0
	await wait(24)
	a.set_pose("ready")
	await wait(6)
	await _tween_dim(0.0, 12)


## Feathers shaken loose from a hussar's wings, trailing behind him.
func _hussar_feathers(a: Fighter, n: int) -> void:
	for i in n:
		fx.append({"type": "feather", "p": a.position + Vector2(-a.facing * rng.randf_range(4, 12), -rng.randf_range(50, 66)),
			"v": Vector2(-a.facing * rng.randf_range(20, 60), rng.randf_range(-20, 0)), "ph": rng.randf() * TAU,
			"col": Color(0.96, 0.94, 0.9), "life": 1.0, "age": 0.0})


## Hussar far critical: "CHARGE!" He levels the lance and the field shakes
## as he charges, faster and faster, the wings roaring like a gale; the lance
## shatters on the foe in a burst of splinters, he thunders on through,
## and wheels round beyond them brandishing the stump.
func anim_winged_charge(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready", {"sword": -70, "arm": -40})
	_text_pop("CHARGE!", Vector2(clampf(a.position.x - 22.0, 4.0, W - 64.0), a.position.y - 72.0), Color(1.0, 0.45, 0.45))
	await wait(14)
	a.trail = true
	var hit_x := d.position.x - dir * (_reach(a, d) - 4.0)
	var step := 3.0
	var k := 0
	while (hit_x - a.position.x) * dir > 0.5:
		step = minf(12.0, step + 0.7)
		a.position.x = move_toward(a.position.x, hit_x, step)
		a.set_pose("charge", {"gallop": true, "echo": 1 if step > 8.0 else 0})
		if k % 3 == 0:
			_dust(a.position - Vector2(dir * 10, 0))
		if k % 4 == 0:
			_hussar_feathers(a, 1)
		shake = maxf(shake, 1.0 + step * 0.1)
		k += 1
		await wait(1)
	_streak_fx(d.position + Vector2(0, -26), 50.0)
	impact(a, d, true)
	a.lance_broken = true
	shake = 8.0
	flash = 0.4
	_text_pop("CRACK!", d.position + Vector2(-14, -60), Color(1.0, 0.9, 0.6))
	for i in 18:
		fx.append({"type": "spark", "p": d.position + Vector2(-dir * 6, -26), "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(40, 130),
			"col": Color(0.92, 0.85, 0.7) if i % 2 == 0 else Color(0.85, 0.15, 0.2), "life": 1.0, "age": 0.0})
	# on through and past the foe
	var past := clampf(d.position.x + dir * 42.0, 30.0, W - 30.0)  # whole horse stays on screen
	while absf(past - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, past, 9.0)
		a.set_pose("ready", {"gallop": true})
		await wait(1)
	a.trail = false
	_hussar_feathers(a, 4)
	# wheel round where he pulled up and brandish the stump; the fresh lance
	# comes at the start of his next strike (exchange() clears lance_broken)
	a.facing = -dir
	a.set_pose("ready", {"rear": -18.0, "sword": -75, "arm": -60})
	await wait(20)
	a.set_pose("ready")
	await wait(8)
	await _tween_dim(0.0, 12)


## Hussar close critical: the horse rears and he whirls the long lance round
## over his head, the pennant snapping and feathers shaken from the wings,
## clipping the foe on every turn; then he drives it down from the saddle.
func anim_pennant_whirl(a: Fighter, d: Fighter) -> void:
	await _crit_charge(a)
	a.set_pose("crit_ready", {"rear": -20.0})
	await wait(8)
	for i in 16:
		a.set_pose("ready", {"rear": -20.0, "sword": -90.0 + (i + 1) * 45.0, "arm": -70.0, "echo": 1})
		if i % 5 == 4:
			_light_hit(a, d)
			d.set_pose("hurt", {"lean": -10})
		if i % 4 == 0:
			_hussar_feathers(a, 1)
		await wait(1)
	a.set_pose("windup", {"rear": -28.0, "sword": -40.0})
	a.glint = 1.0
	await wait(9)
	a.set_pose("thrust", {"rear": 4.0, "sword": 22.0, "echo": 3})
	_streak_fx(d.position + Vector2(0, -24), 40.0)
	impact(a, d, true)
	shake = 7.0
	_hussar_feathers(a, 3)
	await wait(24)
	a.set_pose("ready")
	await wait(6)
	await _tween_dim(0.0, 12)


## Hoplite far critical: "PHALANX!" He sets the aspis and advances behind
## it at a steady, stamping march, the spear levelled over the rim; a shield
## bash shoves the foe off balance, and the dory drives home.
func anim_phalanx(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("thrust_wind", {"bash": 0.3})
	_text_pop("PHALANX!", Vector2(clampf(a.position.x - 24.0, 4.0, W - 70.0), a.position.y - 60.0), Color(1.0, 0.8, 0.4))
	await wait(14)
	var tx := d.position.x - dir * (_reach(a, d) - 14.0)
	var k := 0
	while absf(tx - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, tx, 5.0)
		a.set_pose("thrust_wind", {"stance": 3 if k % 2 == 0 else 9, "crouch": 4 if k % 2 == 0 else 2, "bash": 0.3})
		if k % 2 == 1:
			shake = maxf(shake, 1.5)
			_dust(a.position)
		k += 1
		await wait(3)
	a.set_pose("ready", {"bash": 1.0, "lean": 20})
	_light_hit(a, d)
	d.set_pose("hurt", {"lean": -20})
	await _knock(d, _away(a, d), 12.0)
	a.set_pose("thrust_wind", {"bash": 0.2})
	a.glint = 1.0
	await wait(8)
	a.set_pose("thrust", {"echo": 3, "bash": 0.2})
	a.position.x += dir * 8.0
	_streak_fx(a.position + Vector2(dir * 30, -18), 34.0)
	impact(a, d, true)
	shake = 7.0
	fx.append({"type": "circle", "p": d.position, "col": Color(1.0, 0.8, 0.4), "life": 1.0, "age": 0.0})
	await wait(24)
	a.set_pose("ready")
	await wait(6)
	await _tween_dim(0.0, 12)


## Hoplite close critical: the aspis cracks into the foe's face, two quick
## overhand stabs come over its rim, and the last thrust lifts them off
## their feet.
func anim_shield_and_spear(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready", {"bash": 0.0})
	await wait(4)
	a.set_pose("ready", {"bash": 1.0, "lean": 20})
	_light_hit(a, d)
	_text_pop("CLANG!", d.position + Vector2(-14, -52), Color(1.0, 0.8, 0.4))
	d.set_pose("hurt", {"lean": -18})
	await wait(8)
	for k in 2:
		a.set_pose("thrust_wind", {"sword": -20.0, "arm": 150.0, "bash": 0.3})
		await wait(4)
		a.set_pose("thrust", {"sword": 12.0, "echo": 2, "bash": 0.3})
		_streak_fx(a.position + Vector2(dir * 28, -22), 26.0)
		_light_hit(a, d)
		d.set_pose("hurt", {"lean": -10 - k * 8})
		await wait(6)
	a.set_pose("thrust_wind", {"crouch": 6, "bash": 0.2})
	a.glint = 1.0
	await wait(9)
	a.set_pose("thrust", {"sword": -12.0, "echo": 3, "bash": 0.2, "lean": 30})
	impact(a, d, true)
	shake = 7.0
	var x0 := d.position.x
	var away := _away(a, d)
	for i in 10:
		var f := float(i + 1) / 10.0
		d.position = Vector2(clampf(x0 + away * 20.0 * f, 20.0, W - 20.0), GROUND - sin(f * PI) * 14.0)
		d.set_pose("hurt", {"lean": -30})
		await wait(1)
	d.position.y = GROUND
	_dust(d.position)
	await wait(20)
	a.set_pose("ready")
	await wait(6)
	await _tween_dim(0.0, 12)


## Where the fist is on screen (from the last drawn frame).
## Where a thrown stone strikes a fighter: the head, a little in front.
func _head_pt(a: Fighter, d: Fighter) -> Vector2:
	return d.position + Vector2(-_away(a, d) * 2.0, -34.0 if d.mounted else -26.0)


## Fly a stone from p0 to p1 over a shallow arc (higher with `arc`), `speed`
## px a frame. Returns once it arrives (the stone is removed).
func _stone_fly(p0: Vector2, p1: Vector2, speed: float, arc: float, power: bool, r: float = 1.5) -> void:
	var st := {"type": "stone", "p": p0, "power": power, "r": r, "dir": (p1 - p0).normalized(), "life": 1.0, "age": 0.0}
	fx.append(st)
	var n := maxi(4, int(p0.distance_to(p1) / speed))
	var prev := p0
	for i in n:
		var f := float(i + 1) / n
		var q := p0.lerp(p1, f) - Vector2(0, sin(f * PI) * arc)
		st["dir"] = (q - prev).normalized()
		st["p"] = q
		prev = q
		if power and i % 2 == 0:
			_streak_fx(q - Vector2(signf(p1.x - p0.x) * 8.0, 0), 12.0)
		await wait(1)
	st["life"] = 0.0


## Slinger's shot: the sling whirls overhead, the arm whips through and the
## stone flies at the foe's head.
func _sling_shot(a: Fighter, d: Fighter, outcome: String) -> void:
	var dir := a.facing
	a.set_pose("aim", {"whirl": 0.6})
	await wait(8)
	a.set_pose("aim", {"whirl": 1.0})
	await wait(8)
	a.set_pose("release")
	var p0 := a.position + Vector2(dir * 12, -30)
	var p1 := _head_pt(a, d)
	if outcome == "miss":
		_dodge(d, _away(a, d))
		p1 = d.position + Vector2(dir * 26, -14)
	await _stone_fly(p0, p1, 9.0, 6.0, false)
	if outcome != "miss":
		impact(a, d, false)
	await wait(12)
	a.set_pose("ready")
	await wait(6)


## Slinger far critical: the sling spins faster and faster overhead until it
## sings; the stone leaves like a shot, cracks the foe on the brow and knocks
## them flat on their back.
## (exchange() plays the crit charge-up before a ranged critical and fades back after.)
func anim_whirlwind_sling(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	for i in 30:
		a.set_pose("aim", {"whirl": 0.4 + i * 0.05, "lean": -4.0 - i * 0.2})
		if i % 6 == 0:
			sfx("whoosh", 0.8 + i * 0.03)
		if i > 14 and i % 3 == 0:
			var hp := a.position + Vector2(dir * 2, -44)
			fx.append({"type": "spark", "p": hp + Vector2.from_angle(rng.randf() * TAU) * 7.0, "v": Vector2(0, -20),
				"col": Color(1.0, 0.95, 0.75), "life": 0.6, "age": 0.0})
		await wait(1)
	_text_pop("WHIRR!", a.position + Vector2(dir * 2 - 14, -62), Color(0.8, 0.95, 0.6))
	a.glint = 1.0
	a.set_pose("aim", {"whirl": 2.0, "lean": -12.0})
	await wait(10)
	a.set_pose("release", {"lean": 24})
	flash = 0.3
	await _stone_fly(a.position + Vector2(dir * 12, -30), _head_pt(a, d), 15.0, 2.0, true)
	impact(a, d, true)
	_text_pop("THWACK!", d.position + Vector2(-16, -62), Color(1.0, 0.9, 0.6))
	for i in 10:
		fx.append({"type": "spark", "p": _head_pt(a, d), "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(40, 110),
			"col": Color(0.75, 0.72, 0.68), "life": 1.0, "age": 0.0})
	await wait(6)
	d.set_pose("fallen")
	shake = 5.0
	_dust(d.position)
	await wait(30)
	if d.hp > 0:
		d.set_pose("ready")
	a.set_pose("ready")
	await wait(8)


## Slinger close critical: a hop back out of reach, four stones lobbed high
## in quick succession, and while they come raining down on the foe the
## sling whirls again for a last stone straight at the head.
func anim_stone_rain(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var bx := clampf(a.position.x - dir * 16.0, 20.0, W - 20.0)
	for i in 6:
		a.position.x = lerpf(a.position.x, bx, 0.4)
		a.position.y = GROUND - sin((i + 1) / 6.0 * PI) * 6.0
		a.set_pose("ready")
		await wait(1)
	a.position = Vector2(bx, GROUND)
	_dust(a.position)
	var lobs: Array = []
	var f := 0
	while true:
		var k := int(f / 7.0)
		if k < 4 and f % 7 == 0:
			a.set_pose("aim", {"whirl": 1.0})
		elif k < 4 and f % 7 == 4:
			a.set_pose("release", {"sling": -70.0})
			var p0 := a.position + Vector2(dir * 8, -36)
			var p1 := d.position + Vector2(rng.randf_range(-6, 6), -30.0 if d.mounted else -24.0)
			var st := {"type": "stone", "p": p0, "power": false, "life": 1.0, "age": 0.0}
			fx.append(st)
			lobs.append({"fx": st, "p0": p0, "p1": p1, "t0": f, "n": 34, "done": false})
		elif f == 40:
			a.set_pose("aim", {"whirl": 1.4})
		var live := 0
		for l in lobs:
			if l["done"]:
				continue
			var u := float(f - int(l["t0"])) / float(l["n"])
			if u >= 1.0:
				l["done"] = true
				l["fx"]["life"] = 0.0
				_light_hit(a, d)
				d.set_pose("hurt", {"lean": -12})
				continue
			live += 1
			l["fx"]["p"] = Vector2(l["p0"]).lerp(Vector2(l["p1"]), u) - Vector2(0, sin(u * PI) * 64.0)
		f += 1
		await wait(1)
		if lobs.size() == 4 and live == 0:
			break
	a.glint = 1.0
	a.set_pose("release", {"lean": 22})
	await _stone_fly(a.position + Vector2(dir * 12, -30), _head_pt(a, d), 13.0, 2.0, true)
	impact(a, d, true)
	shake = 6.0
	await wait(24)
	a.set_pose("ready")
	await wait(8)


## Executioner far critical: no hurry. He walks to the foe step by heavy
## step, the axe-head dragging behind him and striking sparks off the
## ground, then heaves it up over his head, holds it, and brings it down.
func anim_the_long_walk(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var stop := d.position.x - dir * (_reach(a, d) - 2.0)
	while (stop - a.position.x) * dir > 0.5:
		for j in 5:
			a.position.x = move_toward(a.position.x, stop, 2.0)
			a.set_pose("idle", {"lean": 10, "stance": 6 - j, "arm": 110, "sword": 160})
			if j % 2 == 0:
				var tp := _fist_pt(a)
				fx.append({"type": "spark", "p": Vector2(tp.x, GROUND - 1), "v": Vector2(-dir * rng.randf_range(30, 80), -rng.randf_range(20, 60)),
					"col": Color(1.0, 0.8, 0.4), "life": 0.7, "age": 0.0})
			await wait(1)
		shake = maxf(shake, 1.5)
		_dust(a.position + Vector2(dir * 4, 0))
		await wait(4)
	await wait(10)
	a.set_pose("crit_ready", {"arm": -95, "sword": -100})
	a.glint = 1.0
	await _tween_dim(0.8, 10)
	await wait(16)
	a.set_pose("windup", {"lean": -14})
	await wait(5)
	a.set_pose("slash", {"echo": 3, "crouch": 8, "sword": 92, "arm": 55, "lean": 36})
	_arc(a, -130, 95, 32, Color(1.0, 0.85, 0.8))
	impact(a, d, true)
	shake = 10.0
	flash = 1.0
	for i in 4:
		_dust(d.position + Vector2(rng.randf_range(-14, 14), 0))
	await wait(30)
	a.set_pose("ready")
	await wait(8)
	await _tween_dim(0.0, 12)


## Executioner close critical: a shove of the haft drives the foe to their
## knees; "ANY LAST WORDS?" The axe goes up, the world goes dark and silent
## for a beat, and then it falls.
func anim_the_sentence(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("thrust_wind", {"sword": -30, "arm": 140})
	await wait(6)
	a.set_pose("thrust", {"sword": -30, "arm": 20})
	_light_hit(a, d)
	_knock(d, dir, 4.0)
	d.set_pose("crouch_low")
	_dust(d.position)
	await wait(16)
	_text_pop("ANY LAST WORDS?", a.position + Vector2(-28, -66), Color(0.9, 0.85, 0.85))
	a.set_pose("crit_ready", {"arm": -95, "sword": -100})
	a.glint = 1.0
	await _tween_dim(0.9, 14)
	await wait(28)
	a.set_pose("windup", {"lean": -16})
	await wait(4)
	a.set_pose("slash", {"echo": 3, "crouch": 9, "sword": 95, "arm": 55, "lean": 38})
	_arc(a, -140, 100, 30, Color(1.0, 0.3, 0.3))
	impact(a, d, true)
	shake = 11.0
	flash = 1.0
	_dust(d.position)
	await wait(34)
	if d.hp > 0:
		d.set_pose("ready")
	a.set_pose("ready")
	await wait(8)
	await _tween_dim(0.0, 12)


## Amazon far critical: "ALALA!" She rears with the war cry and gallops in;
## halfway there a javelin from her quiver flies ahead of her, and as it
## strikes she arrives behind it and drives the xyston home.
func anim_javelin_gallop(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready", {"rear": -28.0})
	_text_pop("ALALA!", Vector2(clampf(a.position.x - 16.0, 4.0, W - 56.0), a.position.y - 70.0), Color(1.0, 0.6, 0.45))
	fx.append({"type": "roar", "p": a.position + Vector2(dir * 26, -60), "facing": dir, "life": 1.0, "age": 0.0})
	await wait(16)
	a.trail = true
	var hit_x := d.position.x - dir * (_reach(a, d) - 6.0)
	var throw_x := a.position.x + (hit_x - a.position.x) * 0.35
	var thrown := false
	var jav: Dictionary = {}
	var landed := false
	var k := 0
	while (hit_x - a.position.x) * dir > 0.5:
		a.position.x = move_toward(a.position.x, hit_x, 8.0)
		if not thrown and (throw_x - a.position.x) * dir <= 0.0:
			thrown = true
			a.set_pose("thrust", {"gallop": true, "sword": -12})
			jav = {"type": "javelin", "p": a.position + Vector2(dir * 14, -34), "v": Vector2(dir * 420.0, 0),
				"facing": float(dir), "pal": a.pal, "life": 1.0, "age": 0.0}
			fx.append(jav)
		elif not thrown:
			a.set_pose("thrust_wind", {"gallop": true})
		else:
			a.set_pose("charge", {"gallop": true})
		if thrown and not landed and (d.position.x - jav["p"].x) * dir < 8.0:
			landed = true
			jav["life"] = 0.0
			_light_hit(a, d)
			d.set_pose("hurt", {"lean": -14})
		if k % 3 == 0:
			_dust(a.position - Vector2(dir * 10, 0))
		k += 1
		await wait(1)
	if thrown and not landed:
		jav["life"] = 0.0
		_light_hit(a, d)
	a.set_pose("thrust", {"echo": 3})
	_streak_fx(d.position + Vector2(0, -28), 44.0)
	impact(a, d, true)
	shake = 7.0
	await wait(24)
	a.trail = false
	a.set_pose("ready")
	await wait(8)
	await _tween_dim(0.0, 12)


## Amazon close critical: she gathers on her hind legs and leaps clean off
## the ground, spear turned point-down, and comes down on the foe with her
## whole weight behind it.
func anim_high_leap(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready", {"rear": -36.0, "crouch": 3})
	await wait(10)
	var x0 := a.position.x
	var x1 := d.position.x - dir * maxf(30.0, _reach(a, d) - 12.0)
	var n := 16
	for i in n:
		var f := float(i + 1) / n
		a.position.x = lerpf(x0, x1, f)
		a.position.y = GROUND - sin(f * PI) * 34.0
		if f < 0.5:
			a.set_pose("thrust_wind", {"rear": -20.0, "gallop": true})
		else:
			a.set_pose("plunge", {"rear": 10.0, "sword": 60, "echo": 2})
		await wait(1)
	a.position.y = GROUND
	a.set_pose("plunge", {"sword": 55, "echo": 3, "crouch": 6})
	_streak_fx(d.position + Vector2(0, -24), 30.0)
	impact(a, d, true)
	shake = 9.0
	fx.append({"type": "circle", "p": d.position, "col": Color(1.0, 0.75, 0.55), "life": 1.0, "age": 0.0})
	for i in 3:
		_dust(a.position + Vector2(rng.randf_range(-14, 14), 0))
	await wait(26)
	a.set_pose("ready")
	await wait(8)
	await _tween_dim(0.0, 12)


## Centauress far critical: she canters in behind the buckler, punches it
## into the foe's face, then the kopis cuts up and back down in a cross.
func anim_buckler_rush(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.trail = true
	var stop := d.position.x - dir * (_reach(a, d) - 4.0)
	var k := 0
	while (stop - a.position.x) * dir > 0.5:
		a.position.x = move_toward(a.position.x, stop, 9.0)
		a.set_pose("ready", {"gallop": true, "bash": 0.4, "sword": -40, "arm": -10})
		if k % 3 == 0:
			_dust(a.position - Vector2(dir * 10, 0))
		k += 1
		await wait(1)
	a.trail = false
	a.set_pose("ready", {"bash": 1.0, "sword": -40, "arm": -10})
	_light_hit(a, d)
	d.set_pose("hurt", {"lean": -16})
	shake = 3.0
	await wait(8)
	a.set_pose("lowwind")
	await wait(4)
	a.set_pose("slash_up", {"echo": 2})
	_arc(a, 80, -95, 24, Color(0.75, 0.9, 1.0))
	_light_hit(a, d)
	await wait(6)
	a.set_pose("windup")
	a.glint = 1.0
	await wait(5)
	a.set_pose("slash", {"echo": 3})
	_arc(a, -120, 85, 26, Color(1.0, 1.0, 1.0))
	impact(a, d, true)
	shake = 7.0
	await wait(24)
	a.set_pose("ready")
	await wait(8)
	await _tween_dim(0.0, 12)


## Centauress close critical: she prances, forehooves high, turning the foe's
## guard aside with ringing taps of the buckler, then wheels through three
## quick cuts of the kopis, the last one a full sweep.
func anim_dance_of_hooves(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	for i in 3:
		a.set_pose("ready", {"rear": -22.0, "bash": 0.8, "sword": -60, "arm": -20})
		var cp := a.position + Vector2(dir * 18, -36)
		fx.append({"type": "parry", "p": cp, "life": 1.0, "age": 0.0})
		for j in 5:
			fx.append({"type": "spark", "p": cp, "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(40, 100),
				"col": Color(1, 1, 0.85), "life": 0.8, "age": 0.0})
		sfx("parry")
		await wait(6)
		a.set_pose("ready", {"rear": -4.0, "bash": 0.3})
		_dust(a.position + Vector2(dir * 12, 0))
		await wait(5)
	a.glint = 1.0
	for i in 3:
		var last := i == 2
		a.set_pose("windup" if i % 2 == 0 else "lowwind")
		await wait(3)
		if i % 2 == 0:
			a.set_pose("slash", {"echo": 3 if last else 2})
			_arc(a, -120, 85, 28 if last else 22, Color(1, 1, 1) if last else Color(0.75, 0.9, 1.0))
		else:
			a.set_pose("slash_up", {"echo": 2})
			_arc(a, 80, -95, 22, Color(0.75, 0.9, 1.0))
		if last:
			impact(a, d, true)
			shake = 7.0
		else:
			_light_hit(a, d)
			d.set_pose("hurt", {"lean": -10 - i * 6})
		await wait(5)
	await wait(20)
	a.set_pose("ready")
	await wait(8)
	await _tween_dim(0.0, 12)


## Caveman / oni at range: stoop for a rock, heave it overhead and hurl it.
func _rock_throw(a: Fighter, d: Fighter, outcome: String) -> void:
	var dir := a.facing
	a.set_pose("slash", {"crouch": 8, "lean": 36, "arm": 70, "noweapon": true})
	_dust(a.position + Vector2(dir * 10, 0))
	await wait(8)
	a.set_pose("windup", {"noweapon": true})
	var top := a.position + Vector2(-dir * 2, -46.0 * a.size)
	var held := {"type": "stone", "p": top, "r": 3.4, "power": false, "life": 1.0, "age": 0.0}
	fx.append(held)
	await wait(10)
	held["life"] = 0.0
	a.set_pose("slash", {"noweapon": true})
	var p1 := _head_pt(a, d) + Vector2(0, 4)
	if outcome == "miss":
		_dodge(d, _away(a, d))
		p1 = d.position + Vector2(dir * 26, -8)
	await _stone_fly(top, p1, 8.0, 18.0, false, 3.4)
	if outcome != "miss":
		impact(a, d, outcome == "crit")
		for i in 6:
			fx.append({"type": "spark", "p": p1, "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(30, 90),
				"col": Color(0.6, 0.57, 0.52), "life": 0.8, "age": 0.0})
	await wait(12)
	a.set_pose("ready")
	a.stance = "neutral"
	await wait(6)


## Caveman far critical: he squats, wrenches a boulder the size of his torso
## out of the ground, hoists it over his head with a grunt and lets fly.
func anim_big_rock(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("slash", {"crouch": 10, "lean": 40, "arm": 70, "noweapon": true})
	var rock := {"type": "stone", "p": a.position + Vector2(dir * 12, -5), "r": 6.0, "power": false, "life": 1.0, "age": 0.0}
	fx.append(rock)
	for i in 3:
		shake = 2.5
		_dust(a.position + Vector2(dir * 12, 0))
		await wait(6)
	var p0: Vector2 = rock["p"]
	var top := a.position + Vector2(-dir * 2, -54)
	for i in 12:
		var f := float(i + 1) / 12.0
		rock["p"] = p0.lerp(top, f)
		a.set_pose("crit_ready" if f > 0.5 else "slash_up", {"noweapon": true, "arm": -95})
		await wait(1)
	_text_pop("UNNGH!", a.position + Vector2(-14, -74), Color(0.95, 0.8, 0.55))
	a.glint = 1.0
	await wait(16)
	rock["life"] = 0.0
	a.set_pose("slash", {"noweapon": true, "lean": 36})
	await _stone_fly(top, _head_pt(a, d) + Vector2(0, 6), 7.0, 26.0, false, 6.0)
	impact(a, d, true)
	shake = 9.0
	for i in 14:
		fx.append({"type": "spark", "p": d.position + Vector2(0, -20), "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(40, 130),
			"col": Color(0.62, 0.58, 0.52), "life": 1.0, "age": 0.0})
	_dust(d.position)
	await wait(28)
	a.set_pose("ready")
	await wait(8)
	await _tween_dim(0.0, 12)


## Caveman close critical: three overhead clubbings on the foe's head, BONK,
## BONK, BONK, each one driving them a little lower; then a great two-handed
## upswing that pitches them into the air.
func anim_bonk_bonk_bonk(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	for i in 3:
		a.set_pose("windup")
		await wait(5)
		a.set_pose("slash", {"sword": 38, "arm": 30, "echo": 1})
		_light_hit(a, d)
		d.set_pose("hurt", {"crouch": 3 + i * 2, "lean": -6})
		_text_pop("BONK!", d.position + Vector2(-10 + (i - 1) * 16, -52 - i * 11), Color(1.0, 0.9, 0.5))
		shake = 2.5 + i
		await wait(7)
	a.set_pose("lowwind", {"crouch": 7})
	a.glint = 1.0
	await wait(10)
	a.set_pose("slash_up", {"echo": 3})
	_arc(a, 90, -100, 26, Color(1.0, 0.95, 0.75))
	impact(a, d, true)
	shake = 8.0
	await _toss_up(d, 26.0, 18)
	await wait(18)
	if d.hp > 0:
		d.set_pose("ready")
	a.set_pose("ready")
	await wait(8)
	await _tween_dim(0.0, 12)


## Oni far critical: he raises the kanabo and lightning strikes it, the iron
## crackling; he laughs, bounds across the field in one great leap and drives
## it down on the foe in a thunderclap.
func anim_thunder_drop(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready", {"arm": -95, "sword": -92})
	await wait(4)
	_spell_thunder(_fist_pt(a) + Vector2(0, 12), false)
	sfx("thunder")
	a.glint = 1.0
	_text_pop("GAHAHA!", Vector2(clampf(a.position.x - 18.0, 4.0, W - 60.0), a.position.y - 80.0), Color(1.0, 0.85, 0.4))
	for i in 14:
		if i % 4 == 0:
			var tp := _fist_pt(a)
			for k in 3:
				fx.append({"type": "spark", "p": tp + Vector2(rng.randf_range(-4, 4), rng.randf_range(0, 14)), "v": Vector2.from_angle(rng.randf() * TAU) * 40.0,
					"col": Color(1, 1, 0.6), "life": 0.5, "age": 0.0})
		await wait(1)
	a.set_pose("crit_ready", {"crouch": 6, "arm": -95, "sword": -92})
	await wait(6)
	a.trail = true
	var x0 := a.position.x
	var x1 := d.position.x - dir * (_reach(a, d) - 4.0)
	var n := 18
	for i in n:
		var f := float(i + 1) / n
		a.position.x = lerpf(x0, x1, f)
		a.position.y = GROUND - sin(f * PI) * 44.0
		a.set_pose("jump" if f < 0.6 else "windup")
		await wait(1)
	a.position.y = GROUND
	a.trail = false
	a.set_pose("slash", {"echo": 3, "crouch": 8, "sword": 95, "arm": 55})
	_arc(a, -130, 95, 34, Color(1.0, 1.0, 0.7))
	impact(a, d, true)
	_spell_thunder(d.position, true)
	shake = 10.0
	fx.append({"type": "circle", "p": d.position, "col": Color(1.0, 1.0, 0.6), "life": 1.0, "age": 0.0})
	for i in 3:
		_dust(d.position + Vector2(rng.randf_range(-14, 14), 0))
	await wait(28)
	a.set_pose("ready")
	await wait(8)
	await _tween_dim(0.0, 12)


## Oni close critical: he winds the kanabo all the way round behind him,
## sinks low, and brings it up and through in a swing that would flatten a
## mountainside, hurling the foe across the field.
func anim_mountain_breaker(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	for i in 12:
		a.set_pose("ready", {"sword": -90.0 + (i + 1) * 30.0, "arm": -40.0 + (i + 1) * 15.0, "echo": 2})
		if i % 4 == 0:
			sfx("whoosh", 0.7)
		await wait(1)
	a.set_pose("lowwind", {"crouch": 9})
	a.glint = 1.0
	shake = 2.0
	await wait(12)
	a.set_pose("slash_up", {"echo": 3, "lean": -10})
	_arc(a, 100, -110, 36, Color(1.0, 0.85, 0.7))
	impact(a, d, true)
	shake = 11.0
	flash = 1.0
	_text_pop("SMASH!", d.position + Vector2(-14, -62), Color(1.0, 0.6, 0.4))
	d.set_pose("hurt", {"lean": -30})
	_knock(d, dir, 36.0)
	for i in 10:
		_dust(d.position + Vector2(dir * i * 3.0, 0))
		await wait(2)
	await wait(14)
	if d.hp > 0:
		d.set_pose("ready")
	a.set_pose("ready")
	await wait(8)
	await _tween_dim(0.0, 12)


## Ghostfire rising off a headless warrior's wisp.
func _ghostfire(f: Fighter, n: int, col: Color) -> void:
	var top := f.position + Vector2(0, -(48.0 if f.mounted else 36.0) * f.size)
	_embers(top, n, 4.0, col)


## Dullahan far critical: the wisp flares and the armour comes apart into
## ghostly mist, drifts across the field, and pulls itself together again
## beside the foe, the grave blade already falling.
func anim_phantom_stride(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var gc := Color(0.45, 1.0, 0.8)
	await _crit_charge(a)
	_ghostfire(a, 14, gc)
	a.glint = 1.0
	await wait(10)
	for i in 12:
		a.alpha = 1.0 - (i + 1) / 12.0
		_embers(a.position + Vector2(rng.randf_range(-8, 8), -rng.randf_range(4, 34)), 1, 2.0, gc)
		await wait(1)
	var x1 := d.position.x - dir * (_reach(a, d) - 2.0)
	for i in 10:
		_embers(Vector2(lerpf(a.position.x, x1, (i + 1) / 10.0), GROUND - rng.randf_range(6, 30)), 2, 3.0, gc)
		await wait(1)
	a.position.x = x1
	a.set_pose("windup")
	for i in 12:
		a.alpha = (i + 1) / 12.0
		_embers(a.position + Vector2(rng.randf_range(-8, 8), -rng.randf_range(4, 34)), 1, 2.0, gc)
		await wait(1)
	a.alpha = 1.0
	await wait(4)
	a.set_pose("slash", {"echo": 3})
	_arc(a, -125, 85, 26, gc)
	impact(a, d, true)
	_embers(d.position + Vector2(0, -20), 16, 8.0, gc)
	shake = 7.0
	await wait(26)
	a.set_pose("ready")
	await wait(8)
	await _tween_dim(0.0, 12)


## Dullahan close critical: the wisp roars up into a column of ghostfire and
## the blade catches it; two burning cuts and a thrust that bursts in green
## flame.
func anim_soulfire_blade(a: Fighter, d: Fighter) -> void:
	var gc := Color(0.45, 1.0, 0.8)
	await _crit_charge(a)
	a.set_pose("crit_ready")
	for i in 16:
		_ghostfire(a, 3, gc)
		if i % 4 == 0:
			_embers(_fist_pt(a), 2, 2.0, gc)
		await wait(1)
	fx.append({"type": "circle", "p": a.position, "col": gc, "life": 1.0, "age": 0.0})
	a.glint = 1.0
	var steps := [["windup", "slash", -120.0, 85.0], ["lowwind", "slash_up", 80.0, -95.0]]
	for st in steps:
		a.set_pose(String(st[0]))
		await wait(4)
		a.set_pose(String(st[1]), {"echo": 2})
		_arc(a, float(st[2]), float(st[3]), 24, gc)
		_light_hit(a, d)
		_embers(d.position + Vector2(0, -22), 5, 5.0, gc)
		await wait(6)
	a.set_pose("thrust_wind")
	await wait(6)
	a.set_pose("thrust", {"echo": 3})
	_streak_fx(d.position + Vector2(0, -22), 36.0)
	impact(a, d, true)
	_embers(d.position + Vector2(0, -22), 22, 9.0, gc)
	shake = 8.0
	await wait(26)
	a.set_pose("ready")
	await wait(8)
	await _tween_dim(0.0, 12)


## Headless Horseman far critical: the horse rears, its wisp streaming; he
## gallops in, hurls a blazing jack-o'-lantern that bursts on the foe, and
## reaps them as he thunders past, wheeling round beyond.
func anim_jack_o_lantern(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var oc := Color(1.0, 0.6, 0.2)
	await _crit_charge(a)
	a.set_pose("crit_ready", {"rear": -28.0})
	_ghostfire(a, 10, oc)
	fx.append({"type": "roar", "p": a.position + Vector2(dir * 26, -60), "facing": dir, "life": 1.0, "age": 0.0})
	await wait(16)
	a.trail = true
	var throw_x := a.position.x + (d.position.x - a.position.x) * 0.3
	var thrown := false
	var pk: Dictionary = {}
	var pk0 := Vector2.ZERO
	var pk_t := 0
	var burst := false
	var cut := false
	var end_x := clampf(d.position.x + dir * 42.0, 30.0, W - 30.0)
	var k := 0
	while absf(end_x - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, end_x, 8.0)
		var past := (a.position.x - d.position.x) * dir > -16.0
		if not thrown and (throw_x - a.position.x) * dir <= 0.0:
			thrown = true
			pk0 = a.position + Vector2(dir * 8, -42)
			pk = {"type": "pumpkin", "p": pk0, "facing": float(dir), "life": 1.0, "age": 0.0}
			fx.append(pk)
			a.set_pose("slash", {"gallop": true, "noweapon": false})
		elif past:
			a.set_pose("through", {"gallop": true, "echo": 2})
		else:
			a.set_pose("windup", {"gallop": true})
		if thrown and not burst:
			pk_t += 1
			var f := minf(1.0, pk_t / 12.0)
			var tgt := d.position + Vector2(-dir * 2, -28)
			pk["p"] = pk0.lerp(tgt, f) - Vector2(0, sin(f * PI) * 16.0)
			if f >= 1.0:
				burst = true
				pk["life"] = 0.0
				_light_hit(a, d)
				d.set_pose("hurt", {"lean": -14})
				_embers(tgt, 16, 6.0, oc)
				fx.append({"type": "spark", "p": tgt, "v": Vector2(0, -30), "col": oc, "life": 0.8, "age": 0.0})
		if past and not cut:
			cut = true
			_arc(a, -110, 80, 30, oc)
			impact(a, d, true)
			shake = 7.0
		if k % 3 == 0:
			_dust(a.position - Vector2(dir * 10, 0))
		k += 1
		await wait(1)
	if thrown and not burst:
		pk["life"] = 0.0
	if not cut:
		impact(a, d, true)
	a.trail = false
	a.facing = -dir
	a.set_pose("ready", {"rear": -18.0})
	_ghostfire(a, 8, oc)
	await wait(20)
	a.set_pose("ready")
	await wait(8)
	await _tween_dim(0.0, 12)


## Headless Horseman close critical: the horse rears over the foe and the
## scythe wheels round twice overhead trailing fire, clipping them on every
## turn, then comes down in one long reap.
func anim_reaping_wheel(a: Fighter, d: Fighter) -> void:
	var oc := Color(1.0, 0.6, 0.2)
	await _crit_charge(a)
	a.set_pose("crit_ready", {"rear": -24.0})
	await wait(6)
	for i in 16:
		a.set_pose("ready", {"rear": -24.0, "sword": -90.0 + (i + 1) * 45.0, "arm": -70.0, "echo": 2})
		if i % 2 == 0:
			_embers(_fist_pt(a), 2, 2.0, oc)
		if i % 8 == 5:
			_light_hit(a, d)
			d.set_pose("hurt", {"lean": -10})
		await wait(1)
	a.set_pose("windup", {"rear": -10.0})
	a.glint = 1.0
	await wait(7)
	a.set_pose("slash", {"rear": 2.0, "echo": 3})
	_arc(a, -130, 90, 34, oc)
	impact(a, d, true)
	_embers(d.position + Vector2(0, -24), 14, 7.0, oc)
	shake = 8.0
	await wait(26)
	a.set_pose("ready")
	await wait(8)
	await _tween_dim(0.0, 12)


## Where a fighter's eyes are (a siren's mouth), from the last frame drawn;
## a figure with no face drawn falls back to about head height.
func _eye_pt(a: Fighter) -> Vector2:
	if a._eye == Vector2.ZERO:
		return a.position + Vector2(a.facing * 4.0, -34.0)
	return a.position + Vector2(a.facing * a._eye.x, a._eye.y) * Fighter.S * a.size


## Water thrown up off a wave or a blow: blue and white droplets.
func _splash(p: Vector2, n: int, dir: int = 0) -> void:
	for i in n:
		var v := Vector2.from_angle(rng.randf_range(-PI * 0.95, -PI * 0.05)) * rng.randf_range(40, 120)
		if dir != 0:
			v.x = absf(v.x) * dir
		fx.append({"type": "spark", "p": p + Vector2(rng.randf_range(-4, 4), rng.randf_range(-3, 3)), "v": v,
			"col": Color(0.55, 0.82, 1.0) if i % 3 else Color(0.95, 0.98, 1.0), "life": 1.0, "age": 0.0})


## Petrify: the attacker's eyes flare and a pale glare washes over the foe,
## who turns to stone from the feet up and freezes where they stand. It is
## not a kill (they are still alive), but the battle is over.
func anim_petrify(a: Fighter, d: Fighter) -> void:
	var dir := _away(a, d)
	await _face(a, d)
	await _tween_dim(0.6, 10)
	a.set_pose("cast_up" if a.weapon_type == "tome" else "crit_ready", {"open": true})
	a.glint = 1.0
	sfx("eclipse", 0.6, 3.0)
	await wait(12)
	var from := _eye_pt(a)
	var to := d.position + Vector2(-dir * 2.0, -28.0 if d.mounted else -20.0)
	var gc: Color = SKILL_COLORS["petrify"].lightened(0.3)
	var bm := {"type": "beam", "a": from, "b": from, "w": 2.0, "col": gc, "hold": true, "life": 1.0, "age": 0.0}
	fx.append(bm)
	for i in 6:
		bm["b"] = from.lerp(to, (i + 1) / 6.0)
		await wait(1)
	d.reacting = true
	d.set_pose("hurt")
	d.flash = 0.6
	var n := 42
	for i in n:
		d.stone = float(i + 1) / n
		bm["w"] = 2.0 + sin(i * 1.4) * 0.6
		if i % 2 == 0:
			var gy := -2.0 - float(i) / n * (40.0 if d.mounted else 32.0)
			fx.append({"type": "spark", "p": d.position + Vector2(rng.randf_range(-8, 8), gy),
				"v": Vector2(rng.randf_range(-30, 30), -rng.randf_range(10, 40)), "col": Color(0.72, 0.7, 0.64), "life": 1.0, "age": 0.0})
		if i % 10 == 0:
			sfx("armor", 0.6 + i * 0.01, -6.0)
		await wait(1)
	bm["hold"] = false
	sfx("block", 0.7)
	shake = 3.0
	flash = 0.4
	_text_pop("PETRIFIED", Vector2(clampf(d.position.x - 36.0, 4.0, W - 76.0), d.position.y - 60.0), SKILL_COLORS["petrify"])
	await wait(26)
	a.set_pose("ready")
	await _tween_dim(0.0, 12)
	banner = _win_banner(a)
	banner_t = 2.2
	await wait(40)


## Kitsune dodge: the blow falls on an illusion, which flickers and goes up
## in blue foxfire; the real fox is already a bound away and fades back in.
func _fox_dodge(d: Fighter, away: int) -> void:
	d.reacting = true
	var ff: Color = d.pal.get("fire", Color(0.42, 0.72, 1.0))
	var cl := {"pos": d.position, "pose": d.pose.duplicate(), "facing": d.facing, "a": 1.0}
	d.clones = [cl]
	d.alpha = 0.0
	d.position.x = clampf(d.position.x + away * 26.0, 20.0, W - 20.0)
	await wait(6)
	var cp: Vector2 = cl["pos"]
	_text_pop("MISS", cp + Vector2(-8, -48))
	for i in 6:
		cl["a"] = 0.85 if i % 2 == 0 else 0.3
		await wait(1)
	d.clones = []
	_embers(cp + Vector2(0, -16), 16, 10.0, ff)
	fx.append({"type": "foxfire", "p": cp + Vector2(0, -18), "col": ff, "s": 1.4, "life": 1.0, "age": 0.0})
	sfx("cast", 1.5, -6.0)
	d.set_pose("ready")
	for i in 5:
		d.alpha = (i + 1) / 5.0
		await wait(1)
	await wait(6)
	d.stance = "dodged"
	d.reacting = false


## Kitsune far critical: one wisp of foxfire kindles over each tail; they
## hang there, then fly at the foe one after another, and the fox streaks
## in behind the last of them for the bite.
func anim_foxfire_volley(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var ff: Color = a.pal["fire"]
	a.set_pose("ready", {"howl": 0.7, "maw": 0.6})
	var wisps := []
	for i in 5:
		var wp := a.position + Vector2(-dir * 18.0 + dir * i * 9.0, -44.0 - sin(i / 4.0 * PI) * 10.0)
		var w := {"type": "foxfire", "p": wp, "col": ff, "hold": true, "life": 1.0, "age": 0.0}
		fx.append(w)
		wisps.append(w)
		_embers(wp, 4, 3.0, ff)
		sfx("cast", 1.2 + i * 0.08, -4.0)
		await wait(4)
	a.set_pose("ready", {"maw": 0.3})
	for i in 12:
		for k in wisps.size():
			var w: Dictionary = wisps[k]
			w["p"] += Vector2(0, sin(i * 0.5 + k) * 0.4)
		await wait(1)
	# away they go, each on its own arc
	var starts := []
	for w in wisps:
		starts.append(w["p"])
	var to := d.position + Vector2(-dir * 2.0, -20.0 if not d.mounted else -28.0)
	var dur := 10
	var stagger := 4
	for f in wisps.size() * stagger + dur:
		for k in wisps.size():
			var lf := f - k * stagger
			if lf < 0 or lf >= dur:
				continue
			var kk := float(lf + 1) / dur
			var w: Dictionary = wisps[k]
			w["p"] = Vector2(starts[k]).lerp(to, kk) + Vector2(0, -sin(kk * PI) * (16.0 + k * 3.0))
			if lf == dur - 1:
				w["life"] = 0.0
				w["hold"] = false
				_embers(to, 8, 6.0, ff)
				_light_hit(a, d)
		await wait(1)
	# the fox comes in right behind them, low and fast, and leaps for the bite
	a.trail = true
	var lx := d.position.x - dir * (_reach(a, d) + 26.0)
	while (lx - a.position.x) * dir > 0.5:
		var x0 := a.position.x
		a.position.x = move_toward(a.position.x, lx, 12.0)
		a.set_pose("run", {"dip": 0.6})
		_streak_fx(Vector2((x0 + a.position.x) * 0.5, GROUND - 12), 16.0)
		if int(a.position.x) % 3 == 0:
			_embers(a.position + Vector2(-dir * 12, -14), 1, 3.0, ff)
		await wait(1)
	var x0 := a.position.x
	var x1 := d.position.x - dir * (_reach(a, d) - 2.0)
	for i in 9:
		var k := float(i + 1) / 9
		a.position.x = lerpf(x0, x1, k)
		a.position.y = GROUND - sin(k * PI) * 18.0
		a.set_pose("jump", {"maw": 1.0, "rise": 0.4 - k * 0.6})
		await wait(1)
	a.position.y = GROUND
	a.set_pose("slash", {"maw": 1.0})
	_bite_fx(d)
	_embers(to, 16, 10.0, ff)
	impact(a, d, true)
	await wait(24)
	a.trail = false
	a.set_pose("ready")
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Kitsune close critical: the fox goes up in foxfire, and illusions of it
## spring at the foe from every side, each bursting into flame as it bites;
## then the real one comes out of the last of the fire for the throat.
func anim_fox_illusions(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var ff: Color = a.pal["fire"]
	a.set_pose("crouch_low")
	await wait(6)
	_embers(a.position + Vector2(0, -14), 16, 10.0, ff)
	sfx("cast", 1.3)
	for i in 4:
		a.alpha = 1.0 - (i + 1) / 4.0
		await wait(1)
	var fx0 := d.position.x
	var spots := [[fx0 + dir * 34.0, GROUND, -dir, "thrust"], [fx0 - dir * 34.0, GROUND, dir, "thrust"],
		[fx0 + dir * 26.0, GROUND - 22.0, -dir, "jump"], [fx0 - dir * 26.0, GROUND - 22.0, dir, "jump"]]
	for s in spots:
		var sx: float = clampf(s[0], 20.0, W - 20.0)
		var c := {"pos": Vector2(sx, s[1]), "pose": _pose_of(a, "thrust_wind" if s[3] == "thrust" else "jump", {"maw": 0.5}), "facing": s[2], "a": 0.0}
		a.clones = [c]
		_embers(c["pos"] + Vector2(0, -14), 6, 6.0, ff)
		for i in 3:
			c["a"] = (i + 1) / 3.0
			await wait(1)
		await wait(3)
		# the spring: in toward the foe, jaws wide
		var p0: Vector2 = c["pos"]
		var p1 := Vector2(p0.x + float(s[2]) * 12.0, minf(GROUND, p0.y + 10.0))
		c["pose"] = _pose_of(a, s[3], {"maw": 1.0})
		for i in 3:
			c["pos"] = p0.lerp(p1, (i + 1) / 3.0)
			await wait(1)
		_bite_fx(d)
		_light_hit(a, d)
		await wait(3)
		for i in 4:
			c["a"] = 0.8 if i % 2 == 0 else 0.25
			await wait(1)
		a.clones = []
		_embers(Vector2(c["pos"]) + Vector2(0, -14), 12, 8.0, ff)
		await wait(2)
	# the real fox, out of the fire
	a.position.x = clampf(d.position.x - dir * (_reach(a, d) + 10.0), 20.0, W - 20.0)
	a.set_pose("crouch_low")
	_embers(a.position + Vector2(0, -14), 10, 8.0, ff)
	for i in 3:
		a.alpha = (i + 1) / 3.0
		await wait(1)
	await wait(4)
	var x0 := a.position.x
	var x1 := d.position.x - dir * (_reach(a, d) - 2.0)
	for i in 6:
		var k := float(i + 1) / 6.0
		a.position.x = lerpf(x0, x1, k)
		a.position.y = GROUND - sin(k * PI) * 12.0
		a.set_pose("jump", {"maw": 1.0})
		await wait(1)
	a.position.y = GROUND
	a.set_pose("slash_up", {"maw": 1.0})
	_bite_fx(d)
	_embers(d.position + Vector2(0, -20), 18, 10.0, ff)
	impact(a, d, true)
	await wait(22)
	a.set_pose("ready")
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Gorgon spell: a stony glare from her eyes, crusting the foe with grit.
func _spell_stonegaze(a: Fighter, p: Vector2, big: bool) -> void:
	var from := _eye_pt(a)
	var to := p + Vector2(-a.facing * 3, -20)
	var w := 2.6 if big else 1.8
	var bm := {"type": "beam", "a": from, "b": from, "w": w, "col": SPELL_COLORS["stonegaze"], "hold": true, "life": 1.0, "age": 0.0}
	fx.append(bm)
	for i in 5:
		bm["b"] = from.lerp(to, (i + 1) / 5.0)
		await wait(1)
	for i in (14 if big else 9):
		bm["w"] = w + sin(i * 1.7) * 0.6
		if i % 2 == 0:
			fx.append({"type": "spark", "p": to, "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(30, 80),
				"col": Color(0.72, 0.7, 0.64), "life": 1.0, "age": 0.0})
		await wait(1)
	bm["hold"] = false


## Gorgon spell: gobs of venom spat from her open hand, arcing onto the foe
## and bursting green.
func _spell_venom(a: Fighter, p: Vector2, big: bool) -> void:
	var from := _fist_pt(a)
	var to := p + Vector2(0, -16)
	var vc: Color = SPELL_COLORS["venom"]
	var n := 5 if big else 3
	for i in n:
		var mid := (from + to) * 0.5 + Vector2(rng.randf_range(-8, 8), -rng.randf_range(24, 44))
		fx.append({"type": "orb", "a": from, "b": mid, "c": to + Vector2(rng.randf_range(-4, 4), rng.randf_range(-4, 4)),
			"dur": 0.34, "big": big, "col": vc, "life": 1.0, "age": 0.0})
		await wait(4)
	await wait(16)
	for i in (24 if big else 14):
		fx.append({"type": "spark", "p": to, "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(40, 100),
			"col": vc if i % 2 else vc.lightened(0.4), "life": 1.0, "age": 0.0})
	flash = 0.3 if big else 0.15


## Gorgon far critical: the snakes in her hair rear up hissing and her eyes
## blaze; a broad glare crosses the field and holds on the foe, who greys
## over with stone... until it cracks apart around them.
func anim_gorgons_glare(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	a.set_pose("cast_up", {"open": true, "strike": 0.5})
	a.glint = 1.0
	sfx("cast", 0.7)
	for i in 16:
		if i % 5 == 0:
			fx.append({"type": "roar", "p": _eye_pt(a) + Vector2(-dir * 4, -6), "facing": dir, "life": 1.0, "age": 0.0})
		await wait(1)
	var from := _eye_pt(a)
	var to := d.position + Vector2(-dir * 3, -28.0 if d.mounted else -22.0)
	var gc: Color = SPELL_COLORS["stonegaze"]
	var bm := {"type": "beam", "a": from, "b": from, "w": 4.0, "col": gc, "hold": true, "life": 1.0, "age": 0.0}
	fx.append(bm)
	sfx("eclipse", 0.8, 2.0)
	for i in 6:
		bm["b"] = from.lerp(to, (i + 1) / 6.0)
		await wait(1)
	d.reacting = true
	d.set_pose("hurt")
	for i in 30:
		bm["w"] = 4.0 + sin(i * 1.3) * 1.0
		d.stone = minf(0.75, d.stone + 0.03)
		if i % 3 == 0:
			fx.append({"type": "spark", "p": to + Vector2(rng.randf_range(-6, 6), rng.randf_range(-8, 14)),
				"v": Vector2(rng.randf_range(-30, 30), -rng.randf_range(10, 40)), "col": Color(0.72, 0.7, 0.64), "life": 1.0, "age": 0.0})
		if i % 10 == 0:
			sfx("armor", 0.7 + i * 0.01, -6.0)
		await wait(1)
	bm["hold"] = false
	d.reacting = false
	# the stone shell bursts
	impact(a, d, true)
	for i in 22:
		fx.append({"type": "spark", "p": d.position + Vector2(rng.randf_range(-8, 8), rng.randf_range(-34, -2)),
			"v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(50, 130), "col": Color(0.78, 0.76, 0.7), "life": 1.0, "age": 0.0})
	for i in 8:
		d.stone = maxf(0.0, d.stone - 0.1)
		await wait(1)
	d.stone = 0.0
	await wait(14)
	a.set_pose("ready")
	await wait(6)


## Gorgon close critical: she glides in and the snakes of her hair strike,
## one bite after another; then she whips round and the great tail lashes
## the foe off their feet.
func anim_snake_nest(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var x0 := a.position.x
	var tx := d.position.x - dir * 28.0
	if (tx - x0) * dir > 0.0:
		for i in 8:
			a.position.x = lerpf(x0, tx, (i + 1) / 8.0)
			a.set_pose("cast", {"open": true})
			await wait(1)
	var vc: Color = SPELL_COLORS["venom"]
	for k in 3:
		a.set_pose("cast", {"open": true, "strike": 0.0})
		await wait(4)
		a.set_pose("cast", {"open": true, "strike": 1.0})
		sfx("leech", 1.2 + k * 0.1, -3.0)
		_bite_fx(d)
		_light_hit(a, d)
		for i in 5:
			fx.append({"type": "spark", "p": d.position + Vector2(-dir * 3, -22), "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(30, 80),
				"col": vc, "life": 1.0, "age": 0.0})
		await wait(6)
	# the tail lash: she turns her back and the tail sweeps through
	a.set_pose("idle")
	await wait(4)
	a.facing = -dir
	a.set_pose("ready", {"lean": 24})
	sfx("whoosh")
	await wait(3)
	fx.append({"type": "arc", "c": a.position + Vector2(dir * 14, -6), "facing": dir, "from": 120.0, "to": -40.0,
		"r": 18.0, "col": Color(0.75, 0.9, 0.5), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	_knock(d, dir, 10.0)
	_dust(d.position)
	await wait(16)
	a.set_pose("idle")
	await wait(3)
	a.facing = dir
	a.set_pose("ready")
	await wait(6)


## Siren far critical: she sings, and the song winds round the foe and draws
## them toward her, lulled, step by step... then she breaks it off in one
## piercing shriek that blasts them back.
func anim_siren_lure(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	a.set_pose("cast_up", {"open": true, "fly": true})
	a.glint = 1.0
	sfx("song", 1.0, 2.0)
	var notes := []
	for i in 4:
		var nt := {"type": "note", "p": _eye_pt(a), "s": 1.4, "col": NOTE_COLS[i % 3], "pair": i % 2 == 1, "life": 1.0, "age": 0.0}
		fx.append(nt)
		notes.append(nt)
	d.reacting = true
	d.set_pose("idle")
	var stop_x := a.position.x + dir * (_reach(a, d) + 6.0)
	for f in 60:
		if f % 10 == 0:
			_sound_ring(_eye_pt(a), dir, 55.0, NOTE_COLS[f / 10 % 3])
		var hc := d.position + Vector2(0, -38.0 if d.mounted else -30.0)
		for i in notes.size():
			var ang := f * 0.12 + i * TAU / notes.size()
			var want := hc + Vector2(cos(ang) * 12.0, sin(ang) * 4.0)
			var nt: Dictionary = notes[i]
			nt["p"] = Vector2(nt["p"]).lerp(want, 0.25)
		if f > 12 and (stop_x - d.position.x) * -dir > 0.5:
			d.position.x = move_toward(d.position.x, stop_x, 1.0)
			d.set_pose("run" if (f / 8) % 2 == 0 else "idle")
		if f == 16:
			_text_pop("LULLED", Vector2(clampf(d.position.x - 24.0, 4.0, W - 52.0), d.position.y - 56.0), Color(0.75, 0.9, 1.0))
		await wait(1)
	d.set_pose("idle")
	await wait(6)
	# the shriek
	a.set_pose("cast_up", {"wail": true, "fly": true})
	sfx("song", 0.6, 4.0)
	flash = 0.5
	for nt in notes:
		nt["life"] = 0.0
	for k in 3:
		_sound_ring(_eye_pt(a), dir, 140.0, NOTE_COLS[k])
		await wait(3)
	d.reacting = false
	impact(a, d, true)
	_knock(d, dir, 16.0)
	shake = 6.0
	await wait(20)
	a.set_pose("ready")
	await wait(6)


## Siren close critical: her wing-fins beat and she rises high over the foe,
## shrieking down at them, then she dives through the rings of her own voice
## in a burst of spray and soars back.
func anim_tidal_shriek(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var home := a.position
	a.set_pose("cast", {"fly": true})
	for i in 12:
		a.position.y -= 2.2
		await wait(1)
	await wait(6)
	a.set_pose("cast_up", {"wail": true, "fly": true})
	sfx("song", 0.7, 3.0)
	for k in 4:
		_sound_ring(_eye_pt(a), 0, 80.0, NOTE_COLS[k % 3])
		await wait(4)
	# the dive
	var p0 := a.position
	var p1 := Vector2(d.position.x - dir * 14.0, GROUND - 6.0)
	a.trail = true
	for i in 7:
		a.position = p0.lerp(p1, (i + 1) / 7.0)
		a.set_pose("cast", {"wail": true, "fly": true, "lean": 20})
		await wait(1)
	_splash(d.position + Vector2(-dir * 4, -16), 26)
	for k in 2:
		_sound_ring(d.position + Vector2(0, -20), 0, 110.0, NOTE_COLS[k])
	impact(a, d, true)
	await wait(14)
	for i in 10:
		a.position = p1.lerp(home, (i + 1) / 10.0)
		a.set_pose("cast", {"fly": true})
		await wait(1)
	a.position = home
	a.trail = false
	a.set_pose("ready")
	await wait(6)


## Mermaid far critical: a wave rises under her and she rides its crest
## across the field; it breaks over the foe, her shell shield slams in on
## it, and the cutlass comes up through the spray.
func anim_riptide(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready")
	var wv := {"type": "surf", "p": Vector2(a.position.x + dir * 10.0, GROUND), "dir": float(dir), "h": 0.0, "hold": true, "life": 1.0, "age": 0.0}
	fx.append(wv)
	sfx("water", 0.8)
	for i in 10:
		var k := float(i + 1) / 10.0
		wv["h"] = 18.0 * k
		a.position.y = GROUND - 13.0 * k
		_splash(Vector2(a.position.x + dir * 10.0, GROUND - 2.0), 2)
		await wait(1)
	a.trail = true
	var tx := d.position.x - dir * (_reach(a, d) + 2.0)
	while (tx - a.position.x) * dir > 0.5:
		a.position.x = move_toward(a.position.x, tx, 8.0)
		wv["p"] = Vector2(a.position.x + dir * 10.0, GROUND)
		a.set_pose("crit_dash")
		_splash(Vector2(a.position.x + dir * 12.0, GROUND - 17.0), 2, -dir)
		await wait(1)
	# the wave breaks
	wv["hold"] = false
	sfx("water", 1.0, 2.0)
	_splash(d.position + Vector2(-dir * 4, -18), 24, dir)
	for i in 4:
		a.position.y = move_toward(a.position.y, GROUND, 4.0)
		a.set_pose("ready", {"bash": float(i + 1) / 4.0})
		await wait(1)
	a.position.y = GROUND
	_light_hit(a, d)
	await wait(6)
	a.set_pose("lowwind")
	await wait(4)
	a.set_pose("slash_up", {"echo": 3})
	_arc(a, 80, -90, 22, Color(0.6, 0.9, 1.0))
	_splash(d.position + Vector2(0, -20), 14)
	impact(a, d, true)
	await wait(20)
	a.trail = false
	a.set_pose("ready")
	a.stance = "high"
	await _tween_dim(0.0, 12)


## Mermaid close critical: the sea spirals up round her blade; she cuts an
## X through the foe, each stroke throwing water, and slams the shell
## shield home.
func anim_tidal_cross(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready")
	sfx("water", 0.9)
	for i in 14:
		if i % 4 == 0:
			var a0 := rng.randf_range(-180, 180)
			fx.append({"type": "arc", "c": a.position + Vector2(0, -18), "facing": dir, "from": a0, "to": a0 + 240.0,
				"r": 16.0 - i * 0.4, "col": Color(0.55, 0.85, 1.0), "life": 1.0, "age": 0.0})
		_splash(a.position + Vector2(rng.randf_range(-10, 10), -2), 1)
		await wait(1)
	a.set_pose("windup")
	await wait(4)
	a.set_pose("slash", {"echo": 2})
	_arc(a, -110, 70, 21, Color(0.6, 0.9, 1.0))
	_splash(d.position + Vector2(-dir * 3, -20), 10, dir)
	_light_hit(a, d)
	await wait(6)
	a.set_pose("lowwind")
	await wait(3)
	a.set_pose("slash_up", {"echo": 2})
	_arc(a, 80, -90, 21, Color(0.6, 0.9, 1.0))
	_splash(d.position + Vector2(-dir * 3, -20), 10, dir)
	_light_hit(a, d)
	await wait(6)
	# the shield
	a.set_pose("ready", {"bash": 0.0})
	await wait(4)
	var x0 := a.position.x
	for i in 3:
		a.position.x = x0 + dir * 2.0 * (i + 1)
		a.set_pose("ready", {"bash": float(i + 1) / 3.0})
		await wait(1)
	sfx("block", 0.8)
	_splash(d.position + Vector2(-dir * 4, -18), 22, dir)
	impact(a, d, true)
	await wait(18)
	for i in 4:
		a.position.x = lerpf(x0 + dir * 6.0, x0, (i + 1) / 4.0)
		await wait(1)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Venom spattering off a bite: green droplets.
func _venom_burst(p: Vector2, n: int) -> void:
	for i in n:
		fx.append({"type": "spark", "p": p, "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(30, 90),
			"col": Color(0.45, 0.95, 0.3) if i % 2 else Color(0.75, 1.0, 0.5), "life": 1.0, "age": 0.0})


## Basilisk far critical: it rears and hisses, then pours itself into the
## earth; a ridge of churned dirt races across the field, and the serpent
## bursts up under the foe jaws first.
func anim_burrowing_strike(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready", {"rise": 1.0, "maw": 1.0})
	sfx("roar", 1.4, -2.0)
	for i in 3:
		fx.append({"type": "roar", "p": _eye_pt(a) + Vector2(dir * 6, 0), "facing": dir, "life": 1.0, "age": 0.0})
		await wait(5)
	await wait(4)
	# down into the ground
	a.set_pose("ready", {"dip": 1.0, "maw": 0.2})
	for i in 8:
		a.position.y += 2.5
		a.alpha = 1.0 - (i + 1) / 8.0
		if i % 2 == 0:
			_dust(Vector2(a.position.x + dir * 8, GROUND))
		shake = maxf(shake, 1.5)
		await wait(1)
	a.alpha = 0.0
	# the ridge of dirt racing under the field
	var x := a.position.x
	var tx := d.position.x - dir * 6.0
	var k := 0
	while (tx - x) * dir > 4.0:
		x = move_toward(x, tx, 9.0)
		if k % 2 == 0:
			_dust(Vector2(x, GROUND))
		shake = maxf(shake, 1.5)
		k += 1
		await wait(1)
	# up it comes under them
	a.position = Vector2(clampf(d.position.x - dir * (_reach(a, d) - 8.0), 20.0, W - 20.0), GROUND + 18.0)
	a.set_pose("slash_up", {"maw": 1.0, "rise": 0.6})
	sfx("roar", 1.2)
	for i in 5:
		a.position.y = lerpf(GROUND + 18.0, GROUND, (i + 1) / 5.0)
		a.alpha = (i + 1) / 5.0
		_dust(Vector2(d.position.x, GROUND))
		await wait(1)
	_bite_fx(d)
	_venom_burst(d.position + Vector2(-dir * 3, -20), 14)
	impact(a, d, true)
	shake = 6.0
	await wait(24)
	a.set_pose("ready")
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Basilisk close critical: the crowned head sways side to side, slow and
## hypnotic, holding the foe transfixed; three quick strikes, then it draws
## right back and sinks its fangs in to the hilt.
func anim_venom_fangs(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	for i in 30:
		a.set_pose("ready", {"rise": 0.5 + sin(i * 0.35) * 0.5, "dip": maxf(0.0, -sin(i * 0.35)) * 0.4, "maw": 0.3, "open": true})
		if i == 10:
			_text_pop("TRANSFIXED", Vector2(clampf(d.position.x - 40.0, 4.0, W - 84.0), d.position.y - 56.0), Color(1.0, 0.9, 0.4))
		await wait(1)
	for k in 3:
		a.set_pose("thrust_wind")
		await wait(3)
		a.set_pose("thrust", {"dip": 0.5 if k % 2 == 0 else 0.0})
		_bite_fx(d)
		_venom_burst(d.position + Vector2(-dir * 3, -20), 5)
		_light_hit(a, d)
		await wait(5)
	a.set_pose("crit_ready")
	sfx("roar", 1.3, -3.0)
	await wait(8)
	a.set_pose("slash", {"lunge": 12, "maw": 1.0})
	_bite_fx(d)
	_venom_burst(d.position + Vector2(-dir * 3, -20), 18)
	impact(a, d, true)
	await wait(24)
	a.set_pose("ready")
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Cockatrice far critical: it throws back its head and crows, beats its
## wings up into the air, and dives on the foe beak and talons first.
func anim_crowing_dive(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready", {"howl": 1.0, "maw": 1.0, "rise": 0.5})
	sfx("roar", 1.9, -2.0)
	for i in 3:
		fx.append({"type": "roar", "p": _eye_pt(a) + Vector2(dir * 4, -2), "facing": dir, "life": 1.0, "age": 0.0})
		await wait(6)
	a.trail = true
	for i in 12:
		a.position.y -= 3.5
		a.position.x = clampf(a.position.x + dir * 2.0, 20.0, W - 20.0)
		a.set_pose("jump", {"rise": 1.0})
		await wait(1)
	await wait(5)
	var p0 := a.position
	var p1 := Vector2(clampf(d.position.x - dir * (_reach(a, d) - 4.0), 20.0, W - 20.0), GROUND)
	sfx("whoosh")
	for i in 8:
		a.position = p0.lerp(p1, (i + 1) / 8.0)
		a.set_pose("plunge", {"paw": 1.0})
		await wait(1)
	a.position.y = GROUND
	a.set_pose("slash", {"paw": 1.0})
	_bite_fx(d)
	impact(a, d, true)
	_dust(a.position + Vector2(dir * 8, 0))
	await wait(22)
	a.trail = false
	a.set_pose("ready")
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Cockatrice close critical: a frenzy of pecks, high and low, faster and
## faster, then a flapping hop and both talons raked down the foe.
func anim_pecking_frenzy(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	for k in 6:
		a.set_pose("thrust_wind")
		await wait(3 if k < 3 else 2)
		a.set_pose("thrust", {"dip": 1.0 if k % 2 == 0 else 0.3})
		_light_hit(a, d)
		await wait(3 if k < 3 else 2)
	a.set_pose("crouch_low")
	await wait(6)
	var x0 := a.position.x
	for i in 6:
		var f := (i + 1) / 6.0
		a.position.x = x0 + dir * 6.0 * f
		a.position.y = GROUND - sin(f * PI) * 14.0
		a.set_pose("jump", {"rise": 1.0, "paw": 1.0})
		await wait(1)
	a.position.y = GROUND
	a.set_pose("slash", {"paw": 1.0})
	fx.append({"type": "arc", "c": d.position + Vector2(-dir * 4, -20), "facing": dir, "from": -60.0, "to": 70.0,
		"r": 12.0, "col": Color(1.0, 0.85, 0.5), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	await wait(22)
	a.set_pose("ready")
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Tengu far critical: TENGU GALE. The crow wings open and he beats up
## into the air; two great wingbeats send blades of wind slicing down at
## the foe, then he folds and dives on them, katana first, in a storm of
## black feathers.
func anim_tengu_gale(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var dark := Color(0.12, 0.12, 0.16)
	await _crit_charge(a)
	a.set_pose("crit_ready", {"fly": true})
	_feathers(a.position + Vector2(-dir * 6, -26), 5, dark)
	await wait(10)
	var p0 := a.position
	_dust(p0)
	for i in 14:
		var f := float(i + 1) / 14.0
		a.position = p0 + Vector2(-dir * 4.0 * f, -f * 32.0)
		a.set_pose("jump", {"fly": true})
		if i % 4 == 0:
			_feathers(a.position + Vector2(-dir * 6, -24), 2, dark)
		await wait(1)
	for k in 2:
		a.set_pose("windup", {"fly": true})
		await wait(8)
		a.set_pose("slash", {"fly": true, "echo": 2})
		_arc(a, -110, 70, 22, Color(0.85, 0.95, 1.0))
		var w := {"type": "wave", "p": a.position + Vector2(dir * 16, -18), "v": Vector2(dir * 330.0, 0.0), "facing": dir, "life": 1.0, "age": 0.0}
		fx.append(w)
		var guard := 0
		while (d.position.x - w["p"].x) * dir > 8.0 and guard < 90:
			guard += 1
			await wait(1)
		w["life"] = 0.0
		_light_hit(a, d)
		d.set_pose("hurt", {"lean": 12 + k * 6})
		_feathers(d.position + Vector2(0, -24), 3, dark)
		await wait(6)
	a.glint = 1.0
	a.set_pose("crit_ready", {"fly": true})
	await wait(10)
	var top := a.position
	var land := Vector2(d.position.x - dir * (_reach(a, d) - 4.0), p0.y)
	a.trail = true
	a.set_pose("plunge", {"fly": true, "echo": 2})
	for i in 10:
		var f := float(i + 1) / 10.0
		a.position = top.lerp(land, f * f)
		await wait(1)
	a.position = land
	a.set_pose("slash", {"echo": 3, "crouch": 6})
	_arc(a, -120, 80, 26, Color.WHITE)
	_streak_fx(d.position + Vector2(0, -22), 40.0)
	impact(a, d, true)
	_feathers(a.position + Vector2(0, -28), 10, dark)
	a.trail = false
	await wait(24)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Tengu close critical: FEATHER STORM. He bursts into a swirl of black
## feathers and is suddenly behind the foe, cutting; gone again, and in
## front, cutting; gone a third time, and back where he began for a last
## rising cut that throws the feathers everywhere.
func anim_feather_storm(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var dark := Color(0.12, 0.12, 0.16)
	await _crit_charge(a)
	a.set_pose("crit_ready")
	await wait(10)
	var spots := [d.position.x + dir * 22.0, d.position.x - dir * 22.0, d.position.x + dir * 20.0]
	for k in 3:
		_feathers(a.position + Vector2(0, -20), 10, dark)
		a.visible = false
		await wait(6)
		a.position.x = clampf(float(spots[k]), 20.0, W - 20.0)
		a.facing = -dir if k % 2 == 0 else dir
		_feathers(a.position + Vector2(0, -20), 8, dark)
		a.visible = true
		a.set_pose("slash", {"echo": 2})
		_arc(a, -110, 80, 22, Color(0.9, 0.95, 1.0))
		_light_hit(a, d)
		d.set_pose("hurt", {"lean": 12 if k % 2 == 0 else -12})
		await wait(9)
	_feathers(a.position + Vector2(0, -20), 10, dark)
	a.visible = false
	await wait(6)
	a.position.x = d.position.x - dir * _reach(a, d)
	a.facing = dir
	a.visible = true
	a.set_pose("lowwind")
	a.glint = 1.0
	await wait(8)
	a.set_pose("slash_up", {"echo": 3})
	_arc(a, 80, -100, 26, Color.WHITE)
	impact(a, d, true)
	shake = 4.0
	for i in 3:
		_feathers(d.position + Vector2(rng.randf_range(-10, 10), -30), 5, dark)
		await wait(3)
	await wait(16)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Alchemist far critical: VOLATILE FLASK. "EUREKA!" The flask bubbles
## over, he lobs it end over end and it bursts on the foe; the green brew
## closes over them like a slime and fizzes ominously, then reacts with a
## BOOM of fire and noxious smoke.
func anim_volatile_flask(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready")
	_text_pop("EUREKA!", a.position + Vector2(dir * 4 - 18, -54), Color(0.7, 1.0, 0.6))
	for i in 12:
		fx.append({"type": "spark", "p": a.position + Vector2(-dir * 2, -20), "v": Vector2(rng.randf_range(-12, 12), -rng.randf_range(20, 50)),
			"col": Color(0.6, 1.0, 0.5), "life": 0.8, "age": 0.0})
		await wait(2)
	a.set_pose("windup", {"noflask": true})
	await wait(8)
	a.set_pose("slash", {"noflask": true})
	var from := a.position + Vector2(dir * 8, -26)
	var to := d.position + Vector2(-dir * 2, -18)
	var fl := {"type": "flask", "p": from, "rot": 0.0, "dir": float(dir), "life": 1.0, "age": 0.0}
	fx.append(fl)
	for i in 22:
		var f := float(i + 1) / 22.0
		fl["p"] = from.lerp(to, f) - Vector2(0, sin(f * PI) * 40.0)
		fl["rot"] = f * TAU * 2.0 * dir
		await wait(1)
	fl["life"] = 0.0
	for i in 12:
		fx.append({"type": "spark", "p": to, "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(40, 110),
			"col": Color(0.85, 0.97, 0.95) if i % 2 == 0 else Color(0.5, 0.95, 0.4), "life": 1.0, "age": 0.0})
	_light_hit(a, d)
	_text_pop("SPLOSH!", d.position + Vector2(-16, -52), Color(0.6, 1.0, 0.6))
	var g := {"type": "goo", "p": d.position, "r": 0.0, "life": 1.0, "age": 0.0}
	fx.append(g)
	for i in 8:
		g["r"] = (i + 1) / 8.0
		await wait(1)
	a.set_pose("ready")
	d.set_pose("hurt", {"crouch": 4})
	await wait(10)
	_text_pop("FIZZ...", d.position + Vector2(-12, -72), Color(0.7, 1.0, 0.6))
	for i in 24:
		if i % 3 == 0:
			_plague_puff(d.position + Vector2(rng.randf_range(-8, 8), -rng.randf_range(20, 40)), 2.5)
		d.flash = 0.3 if i % 6 < 3 else 0.0
		await wait(1)
	g["fade"] = true
	flash = 0.8
	shake = 7.0
	impact(a, d, true)
	_text_pop("BOOM!", d.position + Vector2(-12, -56), Color(1.0, 0.7, 0.3))
	for i in 24:
		fx.append({"type": "ember", "p": d.position + Vector2(rng.randf_range(-8, 8), -rng.randf_range(6, 30)),
			"v": Vector2(rng.randf_range(-70, 70), -rng.randf_range(20, 90)), "r": 3.0, "col": Color(1.0, 0.5, 0.15), "life": 1.0, "age": 0.0})
	for i in 6:
		_plague_puff(d.position + Vector2(rng.randf_range(-10, 10), -rng.randf_range(6, 30)), 5.0)
	await wait(30)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Alchemist close critical: TRANSMUTATION. He knocks back the flask
## ("GULP!") and the brew takes hold: he swells to half again his size,
## green and steaming ("RAAGH!"), brings the axe down with monstrous force,
## then shrinks back in a puff of smoke ("...hic").
func anim_transmutation(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready", {"lean": -10})
	await wait(8)
	_text_pop("GULP!", a.position + Vector2(dir * 4 - 12, -52), Color(0.7, 1.0, 0.6))
	await wait(16)
	a.set_pose("ready", {"noflask": true})
	var s0 := a.size
	for i in 20:
		var f := float(i + 1) / 20.0
		a.size = s0 * (1.0 + 0.35 * f + sin(i * 1.3) * 0.03)
		a.modulate = Color.WHITE.lerp(Color(0.7, 1.0, 0.6), f)
		if i % 3 == 0:
			_plague_puff(a.position + Vector2(rng.randf_range(-6, 6), -rng.randf_range(10, 34)), 3.5)
		await wait(1)
	_text_pop("RAAGH!", a.position + Vector2(dir * 4 - 14, -76), Color(0.7, 1.0, 0.5))
	shake = 3.0
	await wait(12)
	a.set_pose("windup", {"noflask": true})
	a.glint = 1.0
	await wait(10)
	a.set_pose("slash", {"echo": 3, "noflask": true})
	_arc(a, -120, 80, 32, Color(0.7, 1.0, 0.6))
	impact(a, d, true)
	shake = 7.0
	for i in 16:
		fx.append({"type": "spark", "p": d.position + Vector2(0, -18), "v": Vector2(dir * rng.randf_range(20, 120), -rng.randf_range(0, 100)),
			"col": Color(0.55, 1.0, 0.45), "life": 1.0, "age": 0.0})
	await wait(22)
	for i in 14:
		var f := float(i + 1) / 14.0
		a.size = lerpf(s0 * 1.35, s0, f)
		a.modulate = Color(0.7, 1.0, 0.6).lerp(Color.WHITE, f)
		if i % 3 == 0:
			_plague_puff(a.position + Vector2(rng.randf_range(-6, 6), -rng.randf_range(10, 30)), 4.0)
		await wait(1)
	a.size = s0
	a.modulate = Color.WHITE
	a.set_pose("ready")
	_text_pop("...HIC", a.position + Vector2(dir * 4 - 12, -52), Color(0.8, 0.9, 0.75))
	await wait(16)
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Gravedigger far critical: SIX FEET UNDER. "DIG..." Three spadefuls of
## grave earth flung across the field, each landing on the foe a little
## higher; then he hefts the spade, strides in and lays it flat across
## them with a BONG.
func anim_six_feet_under(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	_text_pop("DIG...", a.position + Vector2(dir * 4 - 12, -54), Color(0.85, 0.75, 0.55))
	for k in 3:
		a.set_pose("lowwind")
		await wait(8)
		_dust(a.position + Vector2(dir * 14, 0))
		a.set_pose("slash_up", {"echo": 1})
		var from := a.position + Vector2(dir * 16, -22)
		var to := d.position + Vector2(rng.randf_range(-3, 3), -12 - k * 7)
		var c := {"type": "clod", "p": from, "r": 3.0 + k * 0.6, "dir": float(dir), "life": 1.0, "age": 0.0}
		fx.append(c)
		for i in 14:
			var f := float(i + 1) / 14.0
			c["p"] = from.lerp(to, f) - Vector2(0, sin(f * PI) * 36.0)
			await wait(1)
		c["life"] = 0.0
		_light_hit(a, d)
		d.set_pose("hurt", {"lean": 10 + k * 4})
		for i in 10:
			fx.append({"type": "spark", "p": to, "v": Vector2(rng.randf_range(-60, 60), -rng.randf_range(10, 70)),
				"col": Color(0.45, 0.32, 0.2), "life": 1.0, "age": 0.0})
		await wait(4)
	var tx := d.position.x - dir * (_reach(a, d) + 2.0)
	a.trail = true
	var guard := 0
	while absf(tx - a.position.x) > 0.5 and guard < 120:
		guard += 1
		a.position.x = move_toward(a.position.x, tx, 5.0)
		a.set_pose("crit_dash")
		await wait(1)
	a.trail = false
	a.set_pose("windup")
	a.glint = 1.0
	await wait(8)
	a.set_pose("slash", {"echo": 3})
	_arc(a, -120, 70, 28, Color(0.95, 0.9, 0.75))
	impact(a, d, true)
	shake = 6.0
	_text_pop("BONG!", d.position + Vector2(-10, -52), Color(1.0, 0.95, 0.7))
	_dust(d.position)
	await wait(26)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Gravedigger close critical: LAST RITES. A headstone grinds up out of the
## earth behind the foe; "REST IN PEACE." One great swing of the spade
## slams them back against it hard enough to crack it, and it sinks away.
func anim_last_rites(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var ts := {"type": "tombstone", "p": Vector2(clampf(d.position.x + dir * 16.0, 12.0, W - 12.0), GROUND), "rise": 0.0, "life": 1.0, "age": 0.0}
	fx.append(ts)
	shake = 2.0
	for i in 20:
		ts["rise"] = (i + 1) / 20.0
		if i % 5 == 0:
			_dust(ts["p"])
		await wait(1)
	a.set_pose("ready", {"lean": -4})
	_text_pop("REST IN PEACE.", Vector2(clampf(a.position.x + dir * 4 - 30, 4.0, W - 120.0), a.position.y - 56), Color(0.85, 0.85, 0.8))
	await wait(26)
	a.set_pose("windup")
	a.glint = 1.0
	await wait(10)
	a.set_pose("slash", {"echo": 3})
	_arc(a, -120, 80, 28, Color(0.95, 0.9, 0.75))
	impact(a, d, true)
	ts["crack"] = true
	shake = 7.0
	_text_pop("THUD!", d.position + Vector2(-10, -52), Color(0.9, 0.9, 0.85))
	await _knock(d, dir, 6.0)
	for i in 8:
		fx.append({"type": "spark", "p": Vector2(ts["p"].x, GROUND - 16), "v": Vector2(rng.randf_range(-50, 50), -rng.randf_range(10, 60)),
			"col": Color(0.6, 0.6, 0.62), "life": 1.0, "age": 0.0})
	await wait(20)
	ts["fade"] = true
	await wait(18)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Black flame: a column of violet-black fire licks up round the target.
func _spell_blackflame(p: Vector2, big: bool) -> void:
	for i in (14 if big else 9):
		for k in (6 if big else 4):
			fx.append({"type": "ember", "p": p + Vector2(rng.randf_range(-9, 9), rng.randf_range(-4, 2)),
				"v": Vector2(rng.randf_range(-15, 15), -rng.randf_range(40, 110)), "col": Color(0.5, 0.15, 0.8) if k % 2 == 0 else Color(0.2, 0.05, 0.3),
				"r": rng.randf_range(2.0, 4.5) * (1.4 if big else 1.0), "life": 1.0, "age": 0.0})
		await wait(1)


## Fallen star: a dark red star drops out of the sky onto the target,
## trailing sparks, and bursts.
func _spell_fallenstar(a: Fighter, p: Vector2, big: bool) -> void:
	var to := p + Vector2(0, -16)
	var from := Vector2(p.x - a.facing * 40.0, -10.0)
	var st := {"type": "foxfire", "p": from, "col": Color(0.9, 0.25, 0.35), "s": 1.6 if big else 1.2, "hold": true, "life": 1.0, "age": 0.0}
	fx.append(st)
	for i in 10:
		st["p"] = from.lerp(to, (i + 1) / 10.0)
		fx.append({"type": "spark", "p": st["p"], "v": Vector2(rng.randf_range(-20, 20), -rng.randf_range(10, 40)),
			"col": Color(1.0, 0.5, 0.55), "life": 0.8, "age": 0.0})
		await wait(1)
	st["life"] = 0.0
	for i in (24 if big else 14):
		fx.append({"type": "spark", "p": to, "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(40, 120),
			"col": Color(0.95, 0.3, 0.4) if i % 2 == 0 else Color(0.4, 0.1, 0.5), "life": 1.0, "age": 0.0})
	flash = 0.4 if big else 0.2


## A swarm of little bats flitting from src to dst along a rising arc,
## strung out one after another; they vanish on arrival.
func _bat_flight(src: Vector2, dst: Vector2, n: int, frames: int, arc: float) -> void:
	var bats := []
	for i in n:
		var b := {"type": "bat", "p": src + Vector2(rng.randf_range(-6, 6), rng.randf_range(-10, 6)), "flap": rng.randf() * TAU, "life": 1.0, "age": 0.0}
		fx.append(b)
		bats.append(b)
	var span := maxf(1.0, frames - n * 1.0)
	for fr in frames:
		for i in n:
			var f := clampf((fr - i * 1.0) / span, 0.0, 1.0)
			var b: Dictionary = bats[i]
			b["p"] = src.lerp(dst, f) + Vector2(sin(f * TAU + i) * 5.0, -sin(f * PI) * (arc + (i % 3) * 4.0) + (i % 4) * 3.0 - 6.0)
		await wait(1)
	for b in bats:
		b["life"] = 0.0


## Vampire dodge: the blow passes through a burst of bats. They flit over
## the attacker and the vampire re-forms behind them, and stays there (like
## the phantom, everyone turns round afterwards as needed). With no attacker
## to slip past (or no room behind them) the bats just scatter and re-form
## where he stood.
func _bat_dodge(d: Fighter, a: Fighter, nx: float) -> void:
	d.reacting = true
	_text_pop("MISS", d.position + Vector2(-8, -48))
	d.alpha = 0.0
	var src := d.position + Vector2(0, -18)
	await _bat_flight(src, Vector2(nx, d.position.y - 18), 7, 10 if a != null else 8, 22.0 if a != null else 12.0)
	d.position.x = nx
	if a != null:
		d.facing = 1 if a.position.x > nx else -1
	d.set_pose("ready")
	for i in 3:
		d.alpha = (i + 1) / 3.0
		await wait(1)
	d.alpha = 1.0
	await wait(10)
	d.stance = "dodged"
	d.reacting = false


## Miner far critical: CAVE-IN. He drives the pick into the ground; a crack
## races along it to the foe, and the roof comes down on them, rock after
## rock, the last one the biggest.
func anim_cave_in(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("windup")
	a.glint = 1.0
	await wait(10)
	a.set_pose("slash", {"echo": 2})
	var gx := a.position.x + dir * 16.0
	shake = 5.0
	_dust(Vector2(gx, GROUND))
	for i in 10:
		fx.append({"type": "spark", "p": Vector2(gx, GROUND - 2), "v": Vector2(rng.randf_range(-80, 80), -rng.randf_range(30, 110)),
			"col": Color(1.0, 0.7, 0.3), "life": 1.0, "age": 0.0})
	_text_pop("CRACK!", Vector2(gx - 14, GROUND - 46), Color(1.0, 0.85, 0.5))
	for i in 16:
		var x := lerpf(gx, d.position.x, (i + 1) / 16.0)
		if i % 2 == 0:
			for k in 3:
				fx.append({"type": "spark", "p": Vector2(x, GROUND), "v": Vector2(rng.randf_range(-20, 20), -rng.randf_range(20, 60)),
					"col": Color(0.55, 0.45, 0.35), "life": 0.8, "age": 0.0})
		shake = maxf(shake, 1.5)
		await wait(1)
	_text_pop("CAVE-IN!", d.position + Vector2(-18, -62), Color(1.0, 0.85, 0.5))
	for k in 5:
		var big := k == 4
		var rx := d.position.x + rng.randf_range(-6, 6)
		var to := Vector2(rx, d.position.y - (22.0 if big else rng.randf_range(16, 30)))
		var rk := {"type": "clod", "p": Vector2(rx, -10.0), "r": 5.0 if big else rng.randf_range(2.2, 3.4), "col": Color(0.45, 0.42, 0.4), "dir": 0.0, "life": 1.0, "age": 0.0}
		fx.append(rk)
		var from: Vector2 = rk["p"]
		for i in 7:
			var f := float(i + 1) / 7.0
			rk["p"] = from.lerp(to, f * f)
			await wait(1)
		rk["life"] = 0.0
		for i in 8:
			fx.append({"type": "spark", "p": to, "v": Vector2(rng.randf_range(-70, 70), -rng.randf_range(10, 80)),
				"col": Color(0.6, 0.56, 0.52), "life": 1.0, "age": 0.0})
		if big:
			impact(a, d, true)
			shake = 8.0
			_dust(d.position)
		else:
			_light_hit(a, d)
			d.set_pose("hurt", {"crouch": 2 + k * 2})
		await wait(3)
	await wait(24)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Miner close critical: MOTHER LODE. He works the foe like a rock face,
## three quick pick strokes in a spray of sparks (TINK! TINK! TINK!), then
## hits the seam: one great swing and a burst of gold and gems.
func anim_mother_lode(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	for k in 3:
		a.set_pose("windup")
		await wait(6)
		a.set_pose("slash", {"echo": 1})
		_light_hit(a, d)
		d.set_pose("hurt", {"lean": 8 + k * 3})
		for i in 8:
			fx.append({"type": "spark", "p": d.position + Vector2(-dir * 4, -18), "v": Vector2(-dir * rng.randf_range(10, 90), -rng.randf_range(10, 90)),
				"col": Color(1.0, 0.75, 0.3), "life": 0.9, "age": 0.0})
		_text_pop("TINK!", d.position + Vector2(-24 + k * 16, -48 - k * 12), Color(1.0, 0.9, 0.6))
		await wait(8)
	a.set_pose("windup")
	a.glint = 1.0
	await wait(10)
	a.set_pose("slash", {"echo": 3})
	_arc(a, -120, 80, 28, Color(1.0, 0.85, 0.45))
	impact(a, d, true)
	shake = 7.0
	_text_pop("MOTHER LODE!", d.position + Vector2(-28, -70), Color(1.0, 0.85, 0.3))
	var gems := [Color(1.0, 0.85, 0.3), Color(0.3, 0.9, 0.5), Color(0.9, 0.2, 0.3), Color(0.4, 0.6, 1.0)]
	for i in 28:
		fx.append({"type": "spark", "p": d.position + Vector2(0, -20), "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(40, 130),
			"col": gems[i % 4], "life": 1.0, "age": 0.0})
	await wait(28)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Fallen angel far critical: FALL FROM GRACE. She rises on black wings and
## the broken halo flares; black feathers rain over the whole field, and a
## pillar of black fire bursts up under the foe.
func anim_fall_from_grace(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var dark := Color(0.12, 0.1, 0.16)
	a.set_pose("cast_up", {"fly": true})
	a.glint = 1.0
	sfx("cast", 0.6)
	var p0 := a.position
	for i in 16:
		a.position = p0 + Vector2(0, -(i + 1) * 1.4)
		if i % 3 == 0:
			_feathers(a.position + Vector2(-dir * 6, -26), 2, dark)
		await wait(1)
	_text_pop("FALL.", a.position + Vector2(dir * 4 - 10, -60), Color(0.85, 0.35, 0.45))
	for i in 30:
		if i % 2 == 0:
			_feathers(Vector2(lerpf(a.position.x, d.position.x, rng.randf()) + rng.randf_range(-20, 20), GROUND - rng.randf_range(80, 100)), 1, dark)
		await wait(1)
	sfx("dark", 0.7, 2.0)
	flash = 0.5
	for i in 18:
		for k in 5:
			fx.append({"type": "ember", "p": d.position + Vector2(rng.randf_range(-10, 10), rng.randf_range(-4, 2)),
				"v": Vector2(rng.randf_range(-12, 12), -rng.randf_range(70, 150)), "col": Color(0.5, 0.15, 0.8) if k % 2 == 0 else Color(0.15, 0.04, 0.22),
				"r": rng.randf_range(3.0, 5.5), "life": 1.0, "age": 0.0})
		if i == 6:
			impact(a, d, true)
			shake = 6.0
		await wait(1)
	for i in 10:
		a.position = p0 + Vector2(0, -22.4 * (1.0 - (i + 1) / 10.0))
		await wait(1)
	a.position = p0
	await wait(10)
	a.set_pose("ready")
	await wait(6)


## Fallen angel close critical: DARK EMBRACE. She glides to the foe and folds
## her black wings round them; darkness swirls ("KNEEL."), then the wings
## snap open in a storm of feathers and violet light.
func anim_dark_embrace(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var dark := Color(0.12, 0.1, 0.16)
	a.set_pose("cast", {"fly": true})
	sfx("cast", 0.7)
	var x0 := a.position.x
	var x1 := d.position.x - dir * 24.0
	for i in 12:
		a.position.x = lerpf(x0, x1, (i + 1) / 12.0)
		await wait(1)
	d.reacting = true
	d.set_pose("hurt")
	_text_pop("KNEEL.", a.position + Vector2(dir * 4 - 12, -58), Color(0.85, 0.35, 0.45))
	for i in 30:
		var ang := i * 0.5
		for k in 2:
			fx.append({"type": "spark", "p": d.position + Vector2(cos(ang + k * PI) * 12.0, -18 + sin(ang + k * PI) * 14.0),
				"v": Vector2(-sin(ang + k * PI), cos(ang + k * PI)) * 40.0, "col": Color(0.7, 0.35, 1.0) if k == 0 else Color(0.95, 0.3, 0.45), "life": 0.8, "age": 0.0})
		d.flash = 0.25 if i % 8 < 4 else 0.0
		await wait(1)
	d.reacting = false
	a.set_pose("cast_up", {"fly": true})
	sfx("dark", 0.8, 2.0)
	impact(a, d, true)
	shake = 6.0
	_feathers(d.position + Vector2(0, -24), 14, dark)
	for i in 20:
		fx.append({"type": "spark", "p": d.position + Vector2(0, -20), "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(50, 130),
			"col": Color(0.7, 0.3, 1.0), "life": 1.0, "age": 0.0})
	await wait(24)
	a.set_pose("ready")
	await wait(6)


## Eagle warrior far critical: SKY HUNTER. "KREEE!" He throws his arms wide,
## runs, and leaps in a great arc like a stooping eagle, coming down on the
## foe with the macuahuitl in a spray of obsidian glints.
func anim_sky_hunter(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready", {"arm": -40})
	_text_pop("KREEE!", a.position + Vector2(dir * 4 - 14, -56), Color(1.0, 0.85, 0.4))
	_feathers(a.position + Vector2(-dir * 6, -24), 4, Color(0.48, 0.3, 0.16))
	await wait(16)
	var tx := a.position.x + dir * 20.0
	while absf(tx - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, tx, 4.0)
		a.set_pose("run")
		await wait(1)
	var p0 := a.position
	var land := Vector2(d.position.x - dir * (_reach(a, d) - 4.0), p0.y)
	_dust(p0)
	a.trail = true
	a.set_pose("jump")
	for i in 20:
		var f := float(i + 1) / 20.0
		a.position = p0.lerp(land, f) - Vector2(0, sin(f * PI) * 60.0)
		if i == 12:
			a.set_pose("plunge", {"echo": 2})
			a.glint = 1.0
		await wait(1)
	a.position = land
	a.set_pose("slash", {"echo": 3, "crouch": 6})
	_arc(a, -130, 70, 26, Color(1.0, 0.9, 0.6))
	impact(a, d, true)
	shake = 6.0
	for i in 16:
		fx.append({"type": "spark", "p": d.position + Vector2(0, -20), "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(40, 120),
			"col": Color(0.15, 0.12, 0.2) if i % 2 == 0 else Color(0.7, 0.62, 0.9), "life": 1.0, "age": 0.0})
	_feathers(a.position + Vector2(0, -26), 6, Color(0.48, 0.3, 0.16))
	a.trail = false
	await wait(24)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Eagle warrior close critical: OBSIDIAN EDGE. A bash of the feathered
## shield, two quick cuts each throwing off obsidian glints, and a last
## overhead blow that lands in a flash of sunlight.
func anim_obsidian_edge(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready", {"lean": 20})
	a.position.x += dir * 4.0
	_light_hit(a, d)
	d.set_pose("hurt", {"lean": 10})
	await wait(10)
	for k in 2:
		a.set_pose("slash" if k == 0 else "slash_up", {"echo": 2})
		if k == 0:
			_arc(a, -110, 70, 22, Color(0.75, 0.68, 0.95))
		else:
			_arc(a, 80, -100, 22, Color(0.75, 0.68, 0.95))
		_light_hit(a, d)
		for i in 8:
			fx.append({"type": "spark", "p": d.position + Vector2(-dir * 3, -20), "v": Vector2(dir * rng.randf_range(20, 90), -rng.randf_range(10, 80)),
				"col": Color(0.15, 0.12, 0.2) if i % 2 == 0 else Color(0.7, 0.62, 0.9), "life": 0.9, "age": 0.0})
		await wait(9)
	a.set_pose("windup")
	a.glint = 1.0
	await wait(10)
	a.set_pose("slash", {"echo": 3})
	_arc(a, -130, 80, 28, Color(1.0, 0.85, 0.4))
	impact(a, d, true)
	shake = 6.0
	flash = 0.6
	fx.append({"type": "circle", "p": d.position, "col": Color(1.0, 0.8, 0.3), "life": 1.0, "age": 0.0})
	for i in 18:
		fx.append({"type": "spark", "p": d.position + Vector2(0, -20), "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(40, 120),
			"col": Color(1.0, 0.85, 0.35), "life": 1.0, "age": 0.0})
	await wait(26)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Vampire: the blood drawn out of the foe in a thin red stream of motes
## that flows back into him.
func _blood_drain(a: Fighter, d: Fighter, frames: int) -> void:
	for i in frames:
		var from := d.position + Vector2(rng.randf_range(-4, 4), -rng.randf_range(14, 26))
		var to := a.position + Vector2(0, -20)
		fx.append({"type": "spark", "p": from, "v": (to - from) * 2.2, "col": Color(0.9, 0.08, 0.15), "life": 0.6, "age": 0.0})
		await wait(1)


## Vampire far critical: NIGHT FLIGHT. He bursts into a cloud of bats that
## streams over the foe and re-forms behind them; a thrust in the back, a
## long draught of their blood, and he scatters into bats again to re-form
## in front of them.
func anim_night_flight(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready")
	_text_pop("GOOD EVENING...", Vector2(clampf(a.position.x + dir * 4 - 34, 4.0, W - 150.0), a.position.y - 56), Color(1.0, 0.45, 0.5))
	await wait(18)
	a.alpha = 0.0
	var bx := clampf(d.position.x + dir * 26.0, 20.0, W - 20.0)
	await _bat_flight(a.position + Vector2(0, -18), Vector2(bx, a.position.y - 18), 10, 22, 30.0)
	a.position.x = bx
	a.facing = -dir
	a.set_pose("thrust_wind")
	for i in 4:
		a.alpha = (i + 1) / 4.0
		await wait(1)
	a.glint = 1.0
	await wait(8)
	a.set_pose("thrust", {"echo": 2})
	_streak_fx(d.position + Vector2(0, -20), 30.0)
	impact(a, d, true)
	d.set_pose("hurt", {"lean": -16})
	await _blood_drain(a, d, 20)
	await wait(8)
	a.alpha = 0.0
	var fx2 := clampf(d.position.x - dir * _reach(a, d), 20.0, W - 20.0)
	await _bat_flight(a.position + Vector2(0, -18), Vector2(fx2, a.position.y - 18), 8, 16, 24.0)
	a.position.x = fx2
	a.facing = dir
	a.set_pose("ready")
	for i in 4:
		a.alpha = (i + 1) / 4.0
		await wait(1)
	a.alpha = 1.0
	await wait(16)
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Vampire close critical: CRIMSON WALTZ. A flurry of rapier thrusts, each
## leaving a red streak, a last lunge to the heart; the blood flows back to
## him and bats burst out from under his cape.
func anim_crimson_waltz(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	for k in 4:
		a.set_pose("thrust_wind")
		await wait(4)
		a.set_pose("thrust", {"echo": 1})
		fx.append({"type": "streak", "p": d.position + Vector2(-dir * 2, -16 - k * 3), "len": 14.0, "life": 1.0, "age": 0.0})
		_light_hit(a, d)
		d.set_pose("hurt", {"lean": 6 + k * 2})
		await wait(5)
	a.set_pose("thrust_wind")
	a.glint = 1.0
	await wait(10)
	a.position.x += dir * 6.0
	a.set_pose("thrust", {"echo": 3})
	_streak_fx(d.position + Vector2(0, -20), 36.0)
	impact(a, d, true)
	shake = 4.0
	_text_pop("DELICIOUS.", a.position + Vector2(dir * 4 - 22, -58), Color(1.0, 0.45, 0.5))
	await _blood_drain(a, d, 22)
	_bat_flight(a.position + Vector2(-dir * 4, -18), a.position + Vector2(-dir * 60, -70), 6, 18, 10.0)
	await wait(22)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Minotaur knight far critical: BULL RUSH. He paws the ground and snorts
## steam, then thunders across the field behind his shield, bowls into the
## foe and brings the warhammer down so hard they bounce.
func anim_bull_rush(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	for i in 2:
		a.set_pose("lowwind")
		_dust(a.position + Vector2(-dir * 4, 0))
		await wait(5)
		a.set_pose("ready")
		_snort(a)
		await wait(6)
	sfx("roar", 0.7)
	_text_pop("HRRMM!", a.position + Vector2(-16, -64), Color(1.0, 0.8, 0.5))
	a.trail = true
	var tx := d.position.x - dir * (_reach(a, d) - 6.0)
	var k := 0
	while absf(tx - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, tx, 6.0)
		a.set_pose("charge")
		if k % 3 == 0:
			_dust(a.position + Vector2(-dir * 6, 0))
			shake = maxf(shake, 2.0)
		k += 1
		await wait(1)
	sfx("armor", 0.8)
	_light_hit(a, d)
	shake = 5.0
	_text_pop("BASH!", d.position + Vector2(-12, -50), Color(1.0, 0.9, 0.6))
	await _knock(d, _away(a, d), 10.0)
	a.position.x += dir * 4.0
	a.set_pose("crit_ready")
	a.glint = 1.0
	await wait(10)
	a.set_pose("slash", {"echo": 3})
	_arc(a, -150, 80, 32, Color(1.0, 0.85, 0.6))
	impact(a, d, true)
	shake = 10.0
	flash = 0.5
	for x in [-16.0, -6.0, 6.0, 16.0]:
		_dust(d.position + Vector2(x, 0))
	for i in 14:
		fx.append({"type": "spark", "p": d.position + Vector2(rng.randf_range(-12, 12), 0), "v": Vector2(rng.randf_range(-60, 60), -rng.randf_range(40, 120)),
			"col": Color(0.6, 0.5, 0.4), "life": 1.0, "age": 0.0})
	_toss_up(d, 12.0, 10)
	await wait(32)
	a.trail = false
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Minotaur knight close critical: HAMMERFALL. A shove of the shield to make
## room, then he leaps with the warhammer high over his horns and comes down
## like a falling tower, the ground cracking out from the blow.
func anim_hammerfall(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("charge")
	sfx("armor", 0.9)
	_light_hit(a, d)
	_knock(d, _away(a, d), 6.0)
	await wait(8)
	a.set_pose("crit_ready")
	_snort(a)
	await wait(8)
	var p0 := a.position
	a.set_pose("jump")
	for i in 12:
		var f := float(i + 1) / 12.0
		a.position = p0 + Vector2(dir * 8.0 * f, -sin(f * PI * 0.5) * 30.0)
		if i == 6:
			a.set_pose("crit_ready")
			a.glint = 1.0
		await wait(1)
	await wait(6)
	a.set_pose("slash", {"echo": 3})
	for i in 4:
		a.position.y = minf(GROUND, a.position.y + 9.0)
		await wait(1)
	a.position.y = GROUND
	_arc(a, -160, 80, 34, Color(1.0, 0.85, 0.6))
	impact(a, d, true)
	sfx("boom", 0.7, -4.0)
	shake = 12.0
	flash = 0.6
	_text_pop("HAMMERFALL!", d.position + Vector2(-30, -70), Color(1.0, 0.8, 0.4))
	for s in [-1.0, 1.0]:
		for i in 6:
			_dust(Vector2(d.position.x + s * i * 7.0, GROUND))
	for i in 18:
		fx.append({"type": "spark", "p": d.position + Vector2(rng.randf_range(-20, 20), 0), "v": Vector2(rng.randf_range(-50, 50), -rng.randf_range(50, 140)),
			"col": Color(0.55, 0.48, 0.4), "life": 1.0, "age": 0.0})
	d.set_pose("hurt", {"crouch": 8})
	await wait(34)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Horse knight far critical: WILD GALLOP. He rears and whinnies, the flail
## already whirling, then gallops across the field at full tilt, dust
## flying from every stride, and smashes through the foe at the end of it.
func anim_wild_gallop(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var p0 := a.position
	a.set_pose("jump", {"chain": -60.0})
	for i in 8:
		a.position.y = p0.y - sin(float(i + 1) / 8.0 * PI * 0.5) * 6.0
		await wait(1)
	sfx("roar", 1.4, -2.0)
	_text_pop("NEIGH!", a.position + Vector2(-14, -66), Color(0.95, 0.9, 1.0))
	_snort(a)
	await wait(10)
	a.position.y = p0.y
	shake = 3.0
	_dust(a.position)
	a.trail = true
	var ang := -90.0
	var tx := d.position.x - dir * (_reach(a, d) - 2.0)
	var k := 0
	while absf(tx - a.position.x) > 0.5 or k < 6:
		a.position.x = move_toward(a.position.x, tx, 6.5)
		ang += 50.0
		a.set_pose("crit_ready" if k % 2 == 0 else "charge", {"chain": ang, "echo": 2})
		a.position.y = p0.y - (2.0 if k % 2 == 0 else 0.0)
		if k % 2 == 0:
			_dust(a.position + Vector2(-dir * 6, 0))
		if k % 4 == 0:
			fx.append({"type": "arc", "c": a.position + Vector2(dir, -44), "facing": dir, "from": -170.0, "to": 170.0,
				"r": 14.0, "col": Color(1, 0.9, 0.7), "life": 1.0, "age": 0.0})
			shake = maxf(shake, 2.0)
		k += 1
		await wait(1)
	a.position.y = p0.y
	a.set_pose("windup", {"chain": -150.0, "echo": 2})
	a.glint = 1.0
	await wait(5)
	a.set_pose("slash", {"echo": 3})
	_arc(a, -140, 80, 30, Color(1, 0.9, 0.7))
	impact(a, d, true)
	shake = 10.0
	flash = 0.5
	_dust(d.position)
	await _knock(d, _away(a, d), 12.0)
	_bonk(d)
	await wait(30)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Horse knight close critical: IRON BRONCO. Two whirling flail strokes, a
## butt of the steel-plated head that rocks the foe back, a rear and a
## whinny, then one smashing overhead blow.
func anim_iron_bronco(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.trail = true
	for k in 2:
		a.set_pose("windup" if k == 0 else "lowwind")
		await wait(3)
		a.set_pose("slash" if k == 0 else "slash_up", {"echo": 2})
		_arc(a, -120 if k == 0 else 80, 75 if k == 0 else -95, 26, Color.WHITE)
		_light_hit(a, d)
		await wait(5)
	a.position.x += dir * 6.0
	a.set_pose("charge", {"chain": 100.0})
	sfx("armor", 1.1)
	_light_hit(a, d)
	_text_pop("CLANG!", d.position + Vector2(-14, -52), Color(0.9, 0.9, 1.0))
	shake = 4.0
	_knock(d, _away(a, d), 6.0)
	await wait(6)
	a.position.x -= dir * 6.0
	var y0 := a.position.y
	a.set_pose("crit_ready", {"chain": -90.0})
	for i in 6:
		a.position.y = y0 - (i + 1) * 1.0
		await wait(1)
	sfx("roar", 1.5, -4.0)
	_snort(a)
	a.glint = 1.0
	await wait(10)
	a.position.y = y0
	a.set_pose("slash", {"echo": 3})
	_arc(a, -150, 80, 30, Color(1, 0.9, 0.7))
	impact(a, d, true)
	shake = 9.0
	_dust(a.position + Vector2(-dir * 2, 0))
	_dust(d.position)
	_bonk(d)
	await wait(36)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## A column of hellfire bursting up from the ground.
func _hellfire(x: float, h: float, n: int) -> void:
	for k in n:
		fx.append({"type": "ember", "p": Vector2(x + rng.randf_range(-6, 6), GROUND - rng.randf_range(0, 4)),
			"v": Vector2(rng.randf_range(-14, 14), -rng.randf_range(h * 0.6, h)),
			"col": Color(1.0, 0.35, 0.1) if k % 3 != 2 else Color(0.25, 0.04, 0.04), "r": rng.randf_range(1.5, 3.0), "life": 1.0, "age": 0.0})


## Demon lord far critical: HELLGATE. He drives the doom blade into the
## earth; a burning seam runs out across the field to the foe, the ground
## splits open under them and three pillars of hellfire roar up.
func anim_hellgate(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready")
	a.glint = 1.0
	sfx("dark", 0.6, 2.0)
	_text_pop("KNEEL.", a.position + Vector2(-12, -70), Color(1.0, 0.4, 0.25))
	await wait(16)
	a.set_pose("plunge")
	var gx := a.position.x + dir * 14.0
	shake = 5.0
	_hellfire(gx, 60.0, 8)
	await wait(4)
	for i in 18:
		var x := lerpf(gx, d.position.x, (i + 1) / 18.0)
		fx.append({"type": "ember", "p": Vector2(x, GROUND), "v": Vector2(rng.randf_range(-8, 8), -rng.randf_range(20, 50)),
			"col": Color(1.0, 0.4, 0.1), "r": rng.randf_range(1.0, 2.2), "life": 1.0, "age": 0.0})
		shake = maxf(shake, 1.5)
		await wait(1)
	sfx("boom", 0.6, -2.0)
	flash = 0.3
	_text_pop("HELLGATE!", d.position + Vector2(-24, -72), Color(1.0, 0.45, 0.2))
	for k in 3:
		var px := d.position.x + (k - 1) * 12.0
		fx.append({"type": "hellfire", "x": px, "h": 70.0 if k == 1 else 52.0, "w": 9.0 if k == 1 else 7.0, "life": 1.0, "age": 0.0})
		for i in 6:
			_hellfire(px, 150.0, 4)
			if k == 1 and i == 0:
				impact(a, d, true)
				shake = 9.0
				d.modulate = Color(1.0, 0.5, 0.35)
			elif i == 0:
				_light_hit(a, d)
			await wait(1)
		await wait(3)
	_toss_up(d, 10.0, 10)
	for i in 24:
		if i % 3 == 0:
			_hellfire(d.position.x + rng.randf_range(-14, 14), 70.0, 2)
		d.modulate = Color(1.0, 0.5, 0.35).lerp(Color.WHITE, float(i + 1) / 24.0)
		await wait(1)
	d.modulate = Color.WHITE
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Demon lord close critical: DOOM CLEAVE. He runs a clawed hand down the
## blade and it catches fire; a backhand to stagger the foe, then the
## burning blade comes down in one vast cleave that leaves them smouldering.
func anim_doom_cleave(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready")
	sfx("dark", 0.8)
	for i in 14:
		var bp := a.position + Vector2(dir * rng.randf_range(-4, 16), -rng.randf_range(30, 56))
		fx.append({"type": "ember", "p": bp, "v": Vector2(rng.randf_range(-10, 10), -rng.randf_range(10, 40)),
			"col": Color(1.0, 0.4, 0.1), "r": rng.randf_range(1.0, 2.2), "life": 1.0, "age": 0.0})
		await wait(1)
	a.set_pose("slash_up", {"echo": 1})
	_arc(a, 80, -90, 22, Color(1.0, 0.5, 0.3))
	_light_hit(a, d)
	d.set_pose("hurt", {"lean": 10})
	await wait(8)
	a.set_pose("windup")
	a.glint = 1.0
	await wait(12)
	a.set_pose("slash", {"echo": 3})
	_arc(a, -170, 85, 36, Color(1.0, 0.45, 0.2))
	impact(a, d, true)
	shake = 10.0
	flash = 0.7
	_text_pop("DOOM.", d.position + Vector2(-14, -70), Color(1.0, 0.4, 0.2))
	fx.append({"type": "hellfire", "x": d.position.x, "h": 44.0, "w": 8.0, "life": 1.0, "age": 0.0})
	for i in 26:
		fx.append({"type": "ember", "p": d.position + Vector2(rng.randf_range(-6, 6), -rng.randf_range(4, 36)),
			"v": Vector2.from_angle(rng.randf_range(-PI, 0)) * rng.randf_range(30, 120), "col": Color(1.0, 0.4, 0.1), "r": rng.randf_range(1.0, 2.2), "life": 1.0, "age": 0.0})
	d.modulate = Color(0.5, 0.4, 0.4)
	for i in 28:
		if i % 4 == 0:
			_hellfire(d.position.x, 40.0, 2)
		d.modulate = Color(0.5, 0.4, 0.4).lerp(Color.WHITE, float(i + 1) / 28.0)
		await wait(1)
	d.modulate = Color.WHITE
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## One of the saboteur's bombs going off.
func _sab_blast(bp: Vector2, big: bool) -> void:
	sfx("boom", 0.8 if big else 1.15, 0.0 if big else -4.0)
	flash = maxf(flash, 0.8 if big else 0.3)
	shake = maxf(shake, 8.0 if big else 4.0)
	for i in (26 if big else 12):
		fx.append({"type": "spark", "p": bp, "v": Vector2.from_angle(rng.randf_range(-PI, 0)) * rng.randf_range(50, 200 if big else 130),
			"col": Color(1, rng.randf_range(0.4, 0.9), 0.15), "life": 1.0, "age": 0.0})
	for i in (7 if big else 3):
		fx.append({"type": "puff", "p": bp + Vector2(rng.randf_range(-10, 10), -rng.randf_range(0, 12)),
			"v": Vector2(rng.randf_range(-40, 40), -rng.randf_range(20, 50)), "r": rng.randf_range(2.5, 4.0),
			"life": 0.7, "age": 0.0})


## Saboteur far critical: DEMOLITION. Three bombs from the bandolier, fuses
## lit and lobbed one after another at the foe's feet; two little blasts
## to soften them up and then the big one.
func anim_demolition(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crouch_low")
	sfx("click")
	_text_pop("TICK... TICK...", Vector2(minf(a.position.x - 26, W - 124), a.position.y - 46), Color(1.0, 0.8, 0.4))
	await wait(14)
	var bombs := []
	for k in 3:
		var bomb := {"type": "bomb", "p": a.position + Vector2(-dir * 6, -22), "spin": 0.0, "life": 1.0, "age": 0.0}
		fx.append(bomb)
		bombs.append(bomb)
		a.set_pose("windup")
		await wait(4)
		a.set_pose("slash", {"noweapon": false})
		var b0: Vector2 = bomb["p"]
		var b1 := d.position + Vector2(-dir * (10 - k * 6), -3)
		for i in 12:
			var f := float(i + 1) / 12.0
			bomb["p"] = b0.lerp(b1, f) - Vector2(0, sin(f * PI) * (34.0 + k * 6.0))
			bomb["spin"] = f * TAU * 2.0
			for bb in bombs:
				if i % 2 == 0:
					_fuse_spark(bb)
			await wait(1)
	a.set_pose("crouch_low")
	for i in 6:
		for bb in bombs:
			_fuse_spark(bb)
		await wait(1)
	for k in 3:
		var bb: Dictionary = bombs[k]
		bb["life"] = 0.0
		var big := k == 2
		_sab_blast(bb["p"], big)
		if big:
			_text_pop("KA-BOOM!", d.position + Vector2(-22, -62), Color(1, 0.7, 0.3))
			impact(a, d, true)
			d.modulate = Color(0.45, 0.42, 0.42)
			_toss_up(d, 12.0, 10)
		else:
			_text_pop("BOOM!", d.position + Vector2(-26 + k * 24, -46 - k * 16), Color(1, 0.75, 0.35))
			_light_hit(a, d)
			d.set_pose("hurt", {"crouch": 2 + k * 3})
		await wait(7)
	for i in 30:
		d.modulate = Color(0.45, 0.42, 0.42).lerp(Color.WHITE, float(i + 1) / 30.0)
		await wait(1)
	d.modulate = Color.WHITE
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## A puff of grey smoke for the saboteur to vanish into.
func _smoke_puff(p: Vector2, n: int) -> void:
	for i in n:
		fx.append({"type": "puff", "p": p + Vector2(rng.randf_range(-6, 6), rng.randf_range(-8, 6)),
			"v": Vector2(rng.randf_range(-16, 16), -rng.randf_range(4, 16)), "r": rng.randf_range(2.5, 4.0),
			"col": Color(0.55, 0.55, 0.58), "life": 0.8, "age": 0.0})


## Saboteur close critical: PARTING GIFT. A puff of smoke and he is behind the
## foe; a hatchet chop in the back, a bomb slapped on while they reel, a
## hop back over their head to safety, and a click.
func anim_parting_gift(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var home := a.position
	await _crit_charge(a)
	_smoke_puff(a.position + Vector2(0, -14), 6)
	a.alpha = 0.0
	await wait(8)
	a.position.x = clampf(d.position.x + dir * (_reach(a, d) - 2.0), 20.0, W - 20.0)
	a.facing = -dir
	_smoke_puff(a.position + Vector2(0, -14), 4)
	a.set_pose("windup")
	for i in 3:
		a.alpha = (i + 1) / 3.0
		await wait(1)
	a.alpha = 1.0
	await wait(4)
	a.set_pose("slash", {"echo": 2})
	_arc(a, -110, 75, 20, Color.WHITE)
	_light_hit(a, d)
	d.set_pose("hurt", {"lean": -8})
	_text_pop("SURPRISE!", d.position + Vector2(-20, -54), Color(1.0, 0.8, 0.4))
	await wait(8)
	var bomb := {"type": "bomb", "p": d.position + Vector2(dir * 5, -20), "spin": 0.4, "life": 1.0, "age": 0.0}
	fx.append(bomb)
	sfx("click")
	a.set_pose("thrust")
	await wait(6)
	var p0 := a.position
	a.set_pose("jump")
	for i in 16:
		var f := float(i + 1) / 16.0
		a.position = Vector2(lerpf(p0.x, home.x, f), GROUND - sin(f * PI) * 34.0)
		bomb["p"] = d.position + Vector2(dir * 5, -20)
		if i % 2 == 0:
			_fuse_spark(bomb)
		await wait(1)
	a.position = home
	a.facing = dir
	a.set_pose("crouch_low")
	for i in 8:
		_fuse_spark(bomb)
		await wait(1)
	bomb["life"] = 0.0
	_sab_blast(bomb["p"], true)
	_text_pop("BOOM!", d.position + Vector2(-12, -62), Color(1, 0.7, 0.3))
	impact(a, d, true)
	d.modulate = Color(0.45, 0.42, 0.42)
	for i in 30:
		d.modulate = Color(0.45, 0.42, 0.42).lerp(Color.WHITE, float(i + 1) / 30.0)
		await wait(1)
	d.modulate = Color.WHITE
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Maori warrior far critical: THE CHALLENGE. He stamps twice, sets his
## feet and spins the taiaha before him, then crosses the field in a low
## rush and drives the point in with all his weight behind it.
func anim_the_challenge(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	for k in 2:
		a.set_pose("crouch_low")
		await wait(4)
		a.set_pose("ready")
		shake = 3.0
		_dust(a.position + Vector2(dir * 3, 0))
		_dust(a.position + Vector2(-dir * 3, 0))
		await wait(6)
	for k in 3:
		a.set_pose("windup" if k % 2 == 0 else "lowwind")
		await wait(2)
		a.set_pose("slash" if k % 2 == 0 else "slash_up", {"echo": 1})
		_arc(a, -120 if k % 2 == 0 else 80, 75 if k % 2 == 0 else -95, 20, Color(1.0, 0.95, 0.8))
		sfx("whoosh", 1.0 + k * 0.1)
		await wait(3)
	a.set_pose("thrust_wind")
	a.glint = 1.0
	await wait(8)
	a.trail = true
	var tx := d.position.x - dir * _reach(a, d)
	var k2 := 0
	while absf(tx - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, tx, 8.0)
		a.set_pose("crit_dash")
		if k2 % 2 == 0:
			_streak_fx(a.position + Vector2(-dir * 10, -22 + rng.randf_range(-6, 6)), 18.0)
		k2 += 1
		await wait(1)
	a.set_pose("thrust", {"echo": 3})
	impact(a, d, true)
	shake = 9.0
	flash = 0.5
	for i in 12:
		fx.append({"type": "spark", "p": d.position + Vector2(0, -22), "v": Vector2(dir * rng.randf_range(40, 150), rng.randf_range(-60, 30)),
			"col": Color(1.0, 0.9, 0.6), "life": 1.0, "age": 0.0})
	await _knock(d, _away(a, d), 12.0)
	await wait(28)
	a.trail = false
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Maori warrior close critical: TAIAHA WHIRL. The staff becomes a blur,
## striking with blade and point in turn, a sweep at the legs that drops
## the foe low, and a two-handed blow brought down from overhead.
func anim_taiaha_whirl(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.trail = true
	var poses := [["windup", "slash", -120, 75], ["lowwind", "slash_up", 80, -95], ["thrust_wind", "thrust", 0, 0]]
	for k in 3:
		var pz: Array = poses[k]
		a.set_pose(pz[0])
		await wait(3)
		a.set_pose(pz[1], {"echo": 2})
		if k < 2:
			_arc(a, pz[2], pz[3], 26, Color(1.0, 0.95, 0.8))
		sfx("whoosh", 1.1)
		_light_hit(a, d)
		d.set_pose("hurt", {"lean": 6 + k * 3})
		await wait(5)
	a.set_pose("crouch_low")
	await wait(3)
	a.set_pose("slash_up", {"echo": 2})
	_arc(a, 120, 20, 24, Color(1.0, 0.95, 0.8))
	_light_hit(a, d)
	d.set_pose("hurt", {"crouch": 8})
	_dust(d.position)
	await wait(8)
	a.set_pose("crit_ready")
	a.glint = 1.0
	await wait(10)
	a.set_pose("slash", {"echo": 3})
	_arc(a, -160, 80, 32, Color(1.0, 0.9, 0.6))
	impact(a, d, true)
	shake = 9.0
	_dust(d.position)
	await wait(32)
	a.trail = false
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Maid far critical: SILVER SERVICE. A curtsey, a fan of knives appearing
## between her fingers, then a leap: she rains a volley down on the foe from
## the top of it, lands, and sends the last one home. "...Spotless."
func anim_silver_service(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crouch_low")
	_text_pop("PARDON ME.", Vector2(minf(a.position.x - 22, W - 90), a.position.y - 44), Color(0.9, 0.9, 1.0))
	await wait(14)
	a.set_pose("windup")
	a.glint = 1.0
	await wait(8)
	var p0 := a.position
	a.set_pose("jump")
	for i in 10:
		var f := float(i + 1) / 10.0
		a.position = p0 + Vector2(0, -sin(f * PI * 0.5) * 32.0)
		await wait(1)
	for k in 6:
		a.set_pose("slash" if k % 2 == 0 else "slash_up", {"echo": 1})
		var from := a.position + Vector2(dir * 10, -22)
		var to := d.position + Vector2(rng.randf_range(-4, 4), -rng.randf_range(10, 30))
		_thrown_knife(a, d, from, to)
		sfx("whoosh", 1.3 + k * 0.05, -4.0)
		await wait(3)
	await wait(4)
	a.set_pose("jump")
	for i in 8:
		var f := float(i + 1) / 8.0
		a.position.y = lerpf(p0.y - 32.0, p0.y, f * f)
		await wait(1)
	a.position = p0
	_dust(a.position)
	a.set_pose("windup")
	await wait(8)
	a.set_pose("slash", {"echo": 3})
	var w := {"type": "knife", "p": a.position + Vector2(dir * 12, -22), "v": Vector2(dir * 520.0, 0), "pal": a.pal, "life": 1.0, "age": 0.0}
	fx.append(w)
	while (d.position.x - w["p"].x) * dir > 6.0:
		await wait(1)
	w["life"] = 0.0
	impact(a, d, true)
	shake = 6.0
	for i in 12:
		fx.append({"type": "spark", "p": d.position + Vector2(0, -22), "v": Vector2(dir * rng.randf_range(30, 120), rng.randf_range(-70, 40)),
			"col": Color(0.9, 0.95, 1.0), "life": 1.0, "age": 0.0})
	await wait(16)
	a.set_pose("crouch_low")
	_text_pop("...SPOTLESS.", Vector2(minf(a.position.x - 26, W - 104), a.position.y - 44), Color(0.9, 0.9, 1.0))
	await wait(24)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Maid close critical: TIDY UP. A whirl of knife-work too quick to follow,
## a sweep that takes the foe's legs, and a knife driven down to finish:
## then she brushes off her apron.
func anim_tidy_up(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.trail = true
	for k in 5:
		a.set_pose("windup" if k % 2 == 0 else "lowwind")
		await wait(2)
		a.set_pose("slash" if k % 2 == 0 else "slash_up", {"echo": 2})
		_arc(a, -110 if k % 2 == 0 else 80, 70 if k % 2 == 0 else -90, 18, Color(0.9, 0.95, 1.0))
		_light_hit(a, d)
		d.set_pose("hurt", {"lean": 4 + k * 2})
		await wait(3)
	a.set_pose("crouch_low")
	await wait(3)
	a.set_pose("slash_up", {"echo": 2})
	_arc(a, 120, 20, 20, Color(0.9, 0.95, 1.0))
	_light_hit(a, d)
	_text_pop("TIDY UP!", d.position + Vector2(-18, -56), Color(0.9, 0.9, 1.0))
	d.set_pose("hurt", {"crouch": 10})
	_dust(d.position)
	await wait(8)
	var p0 := a.position
	a.set_pose("jump")
	for i in 6:
		a.position.y = p0.y - (i + 1) * 3.0
		await wait(1)
	a.glint = 1.0
	await wait(4)
	a.set_pose("plunge", {"echo": 3})
	for i in 3:
		a.position.y = minf(p0.y, a.position.y + 7.0)
		await wait(1)
	a.position = p0
	impact(a, d, true)
	shake = 7.0
	await wait(20)
	a.trail = false
	a.set_pose("idle")
	await wait(16)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Archmage far critical: METEOR STORM. He lifts the staff and the crystal
## blazes; the sky tears open and burning stones fall on the foe, three small
## and then one great one.
func anim_meteor_storm(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	a.set_pose("cast_up")
	a.glint = 1.0
	sfx("cast", 0.7)
	fx.append({"type": "circle", "p": a.position, "col": Color(1.0, 0.55, 0.2), "life": 1.0, "age": 0.0})
	_text_pop("BEHOLD.", a.position + Vector2(dir * 4 - 16, -68), Color(1.0, 0.7, 0.4))
	await wait(24)
	for k in 4:
		var big := k == 3
		var to := d.position + Vector2(rng.randf_range(-6, 6) if not big else 0.0, -14.0)
		var from := to + Vector2(-dir * 60.0, -150.0)
		var rk := {"type": "clod", "p": from, "r": 7.0 if big else 4.0, "col": Color(1.0, 0.55, 0.2), "dir": 0.0, "life": 1.0, "age": 0.0}
		fx.append(rk)
		var n := 12 if big else 8
		for i in n:
			var f := float(i + 1) / n
			rk["p"] = from.lerp(to, f)
			for e in (3 if big else 2):
				fx.append({"type": "ember", "p": rk["p"] + Vector2(rng.randf_range(-2, 2), rng.randf_range(-2, 2)),
					"v": Vector2(dir * rng.randf_range(-30, -10), -rng.randf_range(10, 40)), "col": Color(1.0, 0.5, 0.15),
					"r": rng.randf_range(1.0, 2.4 if big else 1.6), "life": 1.0, "age": 0.0})
			await wait(1)
		rk["life"] = 0.0
		for i in (24 if big else 10):
			fx.append({"type": "spark", "p": to, "v": Vector2.from_angle(rng.randf_range(-PI, 0)) * rng.randf_range(40, 160 if big else 100),
				"col": Color(1, rng.randf_range(0.4, 0.85), 0.15), "life": 1.0, "age": 0.0})
		if big:
			sfx("boom", 0.7)
			fx.append({"type": "hellfire", "x": d.position.x, "h": 40.0, "w": 10.0, "life": 1.0, "age": 0.0})
			flash = 0.7
			shake = 10.0
			impact(a, d, true)
			_text_pop("METEOR!", d.position + Vector2(-20, -70), Color(1.0, 0.7, 0.3))
			_toss_up(d, 10.0, 10)
		else:
			sfx("boom", 1.3, -6.0)
			shake = 4.0
			_light_hit(a, d)
			d.set_pose("hurt", {"crouch": 2 + k * 2})
		await wait(4 if not big else 2)
	await wait(30)
	a.set_pose("ready")
	a.stance = "neutral"


## Archmage close critical: ARCANE NOVA. He brings the staff down on the
## ground; runes flare in a ring round his feet and a wave of raw force
## blasts outward, hurling the foe back.
func anim_arcane_nova(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var arc_col := Color(0.6, 0.85, 1.0)
	a.set_pose("cast_up")
	a.glint = 1.0
	sfx("cast", 0.8)
	await wait(18)
	a.set_pose("cast")
	shake = 4.0
	_dust(a.position + Vector2(dir * 6, 0))
	for k in 3:
		fx.append({"type": "circle", "p": a.position, "col": arc_col, "life": 1.0, "age": 0.0})
		_sound_ring(a.position + Vector2(dir * 6, -20), dir, 80.0, arc_col)
		await wait(6)
	sfx("thunder", 1.3, -2.0)
	flash = 0.8
	_text_pop("BEGONE!", a.position + Vector2(dir * 4 - 16, -60), arc_col)
	for i in 30:
		fx.append({"type": "spark", "p": a.position + Vector2(dir * 8, -20), "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(60, 180),
			"col": arc_col if i % 2 == 0 else Color(1, 1, 1), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	shake = 9.0
	await _knock(d, _away(a, d), 14.0)
	await wait(28)
	a.set_pose("ready")
	a.stance = "neutral"


## The buccaneer's ordinary shot: the pistol comes up level, a crack and a
## cloud of powder smoke.
func _flint_shot(a: Fighter, d: Fighter, outcome: String) -> void:
	a.set_pose("aim", {"both": false})
	await wait(12)
	if outcome == "miss":
		_dodge(d, _away(a, d))
	_bang(a, d, false, outcome != "miss")
	_text_pop("BANG", a.position + Vector2(a.facing * 6 - 10, -40), Color(1, 0.85, 0.5))
	for i in 3:
		fx.append({"type": "puff", "p": a.position + Vector2(a.facing * (20 + i * 3), -20), "v": Vector2(a.facing * 10, -6 - i * 3),
			"r": 2.5 + i * 0.5, "col": Color(0.85, 0.85, 0.85), "life": 0.8, "age": 0.0})
	if outcome != "miss":
		impact(a, d, outcome == "crit")
	await wait(16)
	a.set_pose("ready")
	a.stance = "neutral"
	await wait(4)


## Buccaneer far critical: BRACE OF PISTOLS. One pistol fired and flung
## away, a second drawn from the sash and fired, then two at once: the last
## ball goes home through the smoke.
func anim_brace_of_pistols(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	_text_pop("FOUR PISTOLS...", Vector2(minf(a.position.x - 26, W - 124), a.position.y - 46), Color(1, 0.85, 0.5))
	for k in 2:
		a.set_pose("aim", {"both": false})
		await wait(8)
		_bang(a, d, false, true)
		_light_hit(a, d)
		d.set_pose("hurt", {"lean": 6 + k * 3})
		fx.append({"type": "puff", "p": a.position + Vector2(dir * 20, -20), "v": Vector2(dir * 10, -8), "r": 3.0,
			"col": Color(0.85, 0.85, 0.85), "life": 0.8, "age": 0.0})
		await wait(6)
		# fling the spent pistol over the shoulder and draw the next
		a.set_pose("ready", {"arm": 120, "sword": 150})
		fx.append({"type": "clod", "p": a.position + Vector2(-dir * 4, -34), "r": 1.6, "col": Color(0.4, 0.3, 0.2), "dir": -dir, "life": 0.6, "age": 0.0})
		await wait(6)
	a.set_pose("aim", {"both": true})
	a.glint = 1.0
	_text_pop("...FOUR SHOTS!", Vector2(minf(a.position.x - 24, W - 118), a.position.y - 58), Color(1, 0.85, 0.5))
	await wait(12)
	_bang(a, d, false, true)
	await wait(2)
	_bang(a, d, true, true)
	flash = 0.6
	impact(a, d, true)
	shake = 7.0
	for i in 5:
		fx.append({"type": "puff", "p": a.position + Vector2(dir * (18 + i * 3), -21 + rng.randf_range(-3, 3)), "v": Vector2(dir * 12, -6 - i * 2),
			"r": 2.5 + i * 0.6, "col": Color(0.85, 0.85, 0.85), "life": 0.9, "age": 0.0})
	await _knock(d, _away(a, d), 8.0)
	await wait(28)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Buccaneer close critical: SAY GOODNIGHT. He swaggers in, cracks the foe
## across the face with the pistol butt, jams the barrel against them, and
## fires. Then he blows the smoke away and strolls back.
func anim_say_goodnight(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var home := a.position
	await _crit_charge(a)
	var tx := d.position.x - dir * _reach(a, d)
	var k := 0
	while absf(tx - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, tx, 5.0)
		a.set_pose("run" if k % 6 < 3 else "run2")
		k += 1
		await wait(1)
	a.set_pose("windup")
	await wait(5)
	a.set_pose("slash", {"echo": 2})
	_light_hit(a, d)
	_text_pop("CRACK!", d.position + Vector2(-14, -52), Color(1, 0.85, 0.5))
	d.set_pose("hurt", {"lean": 10})
	await wait(8)
	a.position.x += dir * 4.0
	a.set_pose("aim", {"both": false})
	a.glint = 1.0
	_text_pop("SAY GOODNIGHT.", Vector2(minf(a.position.x - 26, W - 118), a.position.y - 66), Color(1, 0.85, 0.5))
	await wait(18)
	_bang(a, d, false, true)
	sfx("gun", 0.8, 2.0)
	flash = 0.9
	impact(a, d, true)
	shake = 8.0
	for i in 4:
		fx.append({"type": "puff", "p": d.position + Vector2(-dir * 4, -20), "v": Vector2(dir * rng.randf_range(10, 30), -rng.randf_range(4, 16)),
			"r": 3.0, "col": Color(0.85, 0.85, 0.85), "life": 0.9, "age": 0.0})
	await _knock(d, _away(a, d), 10.0)
	await wait(14)
	a.set_pose("ready", {"arm": 20, "sword": -60})
	await wait(14)
	a.facing = -dir
	k = 0
	while absf(home.x - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, home.x, 3.0)
		a.set_pose("run" if k % 8 < 4 else "run2")
		k += 1
		await wait(1)
	a.facing = dir
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Skald far critical: THUNDER SAGA. He strikes up the lyre and chants the
## old saga; the notes rise into a darkening sky, and the thunder answers
## with three bolts on the foe.
func anim_thunder_saga(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	a.set_pose("cast", {"strum": true})
	sfx("song", 0.7, 3.0)
	_text_pop("HEAR THE SAGA!", Vector2(minf(a.position.x - 30, W - 112), a.position.y - 56), Color(0.75, 0.9, 1.0))
	for i in 24:
		if i % 4 == 0:
			fx.append({"type": "note", "p": a.position + Vector2(dir * 8, -24), "s": 1.5, "col": NOTE_COLS[(i / 4) % 3], "pair": i % 8 == 0,
				"k": 0.0, "ph": 0.0, "life": 1.0, "age": 0.0})
		await wait(1)
	for nt in fx:
		if nt.get("type", "") == "note":
			nt["life"] = 0.0
	a.set_pose("cast_up")
	a.glint = 1.0
	await wait(8)
	sfx("thunder", 0.8, 2.0)
	await _spell_thunder(d.position, true)
	impact(a, d, true)
	shake = 9.0
	_text_pop("THUNDER!", d.position + Vector2(-20, -66), Color(1.0, 1.0, 0.6))
	for i in 18:
		fx.append({"type": "spark", "p": d.position + Vector2(0, -16), "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(40, 140),
			"col": Color(1, 1, 0.6), "life": 1.0, "age": 0.0})
	await wait(32)
	a.set_pose("ready")
	a.stance = "neutral"


## Skald close critical: WAR CHANT. He roars out a battle-verse and hammers
## the lyre: each line lands on the foe as a ring of sound, the last one
## loud enough to knock them flat.
func anim_war_chant(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	a.set_pose("cast", {"strum": true})
	sfx("roar", 1.0, -2.0)
	var lines := ["HO!", "HO!", "HOOO!"]
	for k in 3:
		_text_pop(lines[k], a.position + Vector2(-24 + k * 14, -44 - k * 12), Color(0.75, 0.9, 1.0))
		sfx("song", 0.8 + k * 0.1, 2.0)
		for r in 2:
			_sound_ring(a.position + Vector2(dir * 10, -24), dir, 90.0, NOTE_COLS[(k + r) % 3])
			await wait(3)
		if k < 2:
			_light_hit(a, d)
			d.set_pose("hurt", {"lean": 6 + k * 4})
			_knock(d, _away(a, d), 3.0)
		await wait(8)
	a.set_pose("cast_up")
	a.glint = 1.0
	await wait(6)
	for r in 3:
		_sound_ring(a.position + Vector2(dir * 10, -24), dir, 120.0, Color(1, 1, 1))
	flash = 0.5
	impact(a, d, true)
	shake = 8.0
	await _knock(d, _away(a, d), 12.0)
	d.set_pose("hurt", {"crouch": 8})
	await wait(28)
	a.set_pose("ready")
	a.stance = "neutral"


## Abyssal far critical: THE DROWNING DEEP. She raises the pearl and the ground
## under the foe turns to churning sea: rings of dark water spin tighter and
## tighter round them, spray flying, until the deep pulls them under and
## spits them back up.
func anim_drowning_deep(a: Fighter, d: Fighter) -> void:
	var sea := Color(0.3, 0.9, 0.75)
	a.set_pose("cast_up")
	a.glint = 1.0
	sfx("water", 0.7, 2.0)
	_text_pop("DROWN.", a.position + Vector2(-14, -64), sea)
	await wait(16)
	for k in 8:
		fx.append({"type": "circle", "p": d.position, "col": sea if k % 2 == 0 else Color(0.15, 0.35, 0.5), "life": 1.0, "age": 0.0})
		for i in 6:
			var ang := rng.randf() * TAU
			fx.append({"type": "spark", "p": d.position + Vector2(cos(ang) * 14.0, sin(ang) * 4.0),
				"v": Vector2(-sin(ang) * 80.0, -rng.randf_range(30, 90)), "col": Color(0.7, 0.95, 1.0), "life": 1.0, "age": 0.0})
		d.position.x += sin(k * 1.6) * 2.0
		if k % 3 == 2:
			_light_hit(a, d)
		d.set_pose("hurt", {"crouch": 2 + k})
		shake = maxf(shake, 2.0)
		await wait(4)
	sfx("water", 0.5, 4.0)
	_text_pop("THE DEEP!", d.position + Vector2(-18, -70), sea)
	for i in 8:
		d.modulate = Color(1, 1, 1, 1.0 - (i + 1) / 8.0)
		await wait(1)
	await wait(10)
	flash = 0.6
	for i in 30:
		fx.append({"type": "spark", "p": d.position + Vector2(rng.randf_range(-6, 6), 0), "v": Vector2(rng.randf_range(-50, 50), -rng.randf_range(80, 200)),
			"col": Color(0.7, 0.95, 1.0) if i % 2 == 0 else sea, "life": 1.0, "age": 0.0})
	d.modulate = Color.WHITE
	impact(a, d, true)
	shake = 9.0
	_toss_up(d, 16.0, 12)
	await wait(32)
	a.set_pose("ready")
	a.stance = "neutral"


## Abyssal close critical: INK CLOUD. A gout of black ink from beneath her
## blinds the foe; in the murk her arms lash out three times, and a tentacle
## of the deep bursts up under them to finish it.
func anim_ink_cloud(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	a.set_pose("cast")
	sfx("water", 1.2)
	for i in 14:
		fx.append({"type": "puff", "p": a.position + Vector2(dir * rng.randf_range(4, 30), -rng.randf_range(2, 26)),
			"v": Vector2(dir * rng.randf_range(20, 60), -rng.randf_range(0, 14)), "r": rng.randf_range(3.0, 5.0),
			"col": Color(0.08, 0.06, 0.12), "life": 1.2, "age": 0.0})
		if i % 3 == 0:
			await wait(1)
	_text_pop("INK!", d.position + Vector2(-8, -50), Color(0.6, 0.5, 0.8))
	d.modulate = Color(0.4, 0.38, 0.5)
	await wait(10)
	for k in 3:
		var w := {"type": "tentacle", "p": d.position + Vector2(-dir * (10 - k * 4), 0), "len": 26.0, "grow": 0.0, "side": float(dir),
			"curl": 1.4, "ph": k * 1.3, "col": Color(0.48, 0.16, 0.36), "life": 1.0, "age": 0.0}
		fx.append(w)
		for i in 4:
			w["grow"] = (i + 1) / 4.0
			await wait(1)
		_light_hit(a, d)
		d.set_pose("hurt", {"lean": 6 + k * 3})
		await wait(4)
		w["life"] = 0.0
	a.set_pose("cast_up")
	a.glint = 1.0
	await wait(8)
	var big := {"type": "tentacle", "p": d.position + Vector2(0, 2), "len": 44.0, "grow": 0.0, "side": float(-dir),
		"curl": 0.8, "ph": 0.0, "col": Color(0.3, 0.5, 0.42), "life": 1.0, "age": 0.0}
	fx.append(big)
	_dust(d.position)
	for i in 5:
		big["grow"] = (i + 1) / 5.0
		await wait(1)
	impact(a, d, true)
	shake = 8.0
	_toss_up(d, 14.0, 12)
	for i in 24:
		d.modulate = Color(0.4, 0.38, 0.5).lerp(Color.WHITE, (i + 1) / 24.0)
		big["grow"] = maxf(0.0, 1.0 - (i + 1) / 16.0)
		await wait(1)
	big["life"] = 0.0
	d.modulate = Color.WHITE
	a.set_pose("ready")
	a.stance = "neutral"


## Kraken far critical: FROM THE DEPTHS. The kraken heaves its arms into the
## earth and sinks low; the ground round the foe splits and arm after arm
## bursts up, lashing them from every side, and the biggest of them all
## comes up beneath and flings them skyward.
func anim_from_the_depths(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var flesh := Color(0.66, 0.23, 0.29)
	await _crit_charge(a)
	a.set_pose("crit_ready")
	sfx("roar", 0.5, 2.0)
	_text_pop("GRRRLLLBH!", a.position + Vector2(-24, -66), Color(1.0, 0.55, 0.5))
	shake = 4.0
	await wait(16)
	a.set_pose("crouch_low", {"down": 0.4})
	for i in 3:
		_dust(a.position + Vector2(dir * (8 + i * 8), 0))
	shake = 5.0
	await wait(10)
	var arms := []
	for k in 4:
		var sx := (k - 1.5) * 9.0
		var w := {"type": "tentacle", "p": d.position + Vector2(sx, 0), "len": 30.0, "grow": 0.0, "side": -signf(sx),
			"curl": 1.6, "ph": k * 1.1, "col": flesh, "life": 1.0, "age": 0.0}
		fx.append(w)
		arms.append(w)
		_dust(d.position + Vector2(sx, 0))
		for i in 4:
			w["grow"] = (i + 1) / 4.0
			await wait(1)
		_light_hit(a, d)
		d.set_pose("hurt", {"lean": 6 + k * 2})
		shake = maxf(shake, 3.0)
		await wait(3)
	await wait(6)
	var big := {"type": "tentacle", "p": d.position + Vector2(0, 2), "len": 56.0, "grow": 0.0, "side": float(dir),
		"curl": 0.6, "ph": 0.0, "col": flesh.darkened(0.15), "life": 1.0, "age": 0.0}
	fx.append(big)
	sfx("boom", 0.6, -4.0)
	for i in 5:
		big["grow"] = (i + 1) / 5.0
		await wait(1)
	_text_pop("FROM THE DEPTHS!", Vector2(clampf(d.position.x - 40, 4, W - 132), d.position.y - 76), Color(1.0, 0.55, 0.5))
	impact(a, d, true)
	flash = 0.5
	shake = 10.0
	_toss_up(d, 20.0, 14)
	for i in 20:
		var f := 1.0 - (i + 1) / 20.0
		big["grow"] = f
		for w in arms:
			w["grow"] = f
		await wait(1)
	big["life"] = 0.0
	for w in arms:
		w["life"] = 0.0
	a.set_pose("ready")
	a.stance = "neutral"
	await wait(14)
	await _tween_dim(0.0, 12)


## Kraken close critical: CRUSHING GRIP. An arm whips round the foe and
## hauls them up off the ground; it squeezes three times, slams them down,
## and the beak comes down for a bite.
func anim_crushing_grip(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var flesh := Color(0.66, 0.23, 0.29)
	await _crit_charge(a)
	a.set_pose("windup")
	await wait(8)
	a.set_pose("slash", {"paw": 1.0, "lunge": 4})
	_light_hit(a, d)
	var grip := {"type": "tentacle", "p": d.position + Vector2(-dir * 6, 0), "len": 30.0, "grow": 0.0, "side": float(dir),
		"curl": 2.0, "ph": 0.0, "col": flesh, "life": 1.0, "age": 0.0}
	fx.append(grip)
	for i in 5:
		grip["grow"] = (i + 1) / 5.0
		await wait(1)
	_text_pop("GOTCHA.", a.position + Vector2(-14, -60), Color(1.0, 0.55, 0.5))
	var y0 := d.position.y
	for i in 12:
		d.position.y = y0 - (i + 1) * 1.6
		grip["len"] = 30.0 + (i + 1) * 1.6
		d.set_pose("hurt", {"crouch": 2})
		await wait(1)
	for k in 3:
		d.set_pose("hurt", {"crouch": 8, "lean": 4})
		_light_hit(a, d)
		_text_pop("SQUEEZE", d.position + Vector2(-20 + k * 10, -46 - k * 12), Color(1.0, 0.7, 0.65))
		shake = 3.0
		await wait(6)
		d.set_pose("hurt", {"crouch": 2})
		await wait(4)
	a.set_pose("crit_ready")
	await wait(6)
	for i in 4:
		d.position.y = minf(y0, d.position.y + 6.0)
		grip["len"] = maxf(20.0, grip["len"] - 6.0)
		await wait(1)
	d.position.y = y0
	shake = 7.0
	_dust(d.position)
	grip["life"] = 0.0
	a.set_pose("slash", {"lunge": 9, "maw": 1.0, "dip": 0.6})
	impact(a, d, true)
	sfx("hit", 0.7)
	for i in 10:
		fx.append({"type": "spark", "p": d.position + Vector2(0, -18), "v": Vector2(dir * rng.randf_range(20, 90), -rng.randf_range(10, 80)),
			"col": Color(1.0, 0.85, 0.8), "life": 1.0, "age": 0.0})
	await wait(30)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Snail knight far critical: SLOW AND STEADY. The snail sets off at its
## own unhurried pace, a trail of slime behind it, and nothing will turn it
## aside: the lance pushes the foe back step by step, three times, and the
## fourth push lands with the whole weight of the shell behind it.
func anim_slow_and_steady(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var slime := Color(0.75, 0.92, 0.55)
	await _crit_charge(a)
	a.set_pose("ready", {"stalk": 1.0})
	a.glint = 1.0
	_text_pop("SLOW AND STEADY...", Vector2(clampf(a.position.x - 70, 4, W - 150), a.position.y - 78), slime)
	await wait(18)
	var tx := d.position.x - dir * (_reach(a, d) - 4.0)
	var k := 0
	while absf(tx - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, tx, 3.0)
		a.set_pose("thrust_wind", {"gallop": true, "stalk": 0.6})
		if k % 3 == 0:
			fx.append({"type": "puff", "p": a.position + Vector2(-dir * 24, -1), "v": Vector2.ZERO, "r": 2.0,
				"col": slime, "life": 1.0, "age": 0.0})
		k += 1
		await wait(1)
	for j in 3:
		a.set_pose("thrust_wind", {"lunge": -2})
		await wait(6)
		a.set_pose("thrust", {"lunge": 4, "echo": 1})
		_light_hit(a, d)
		d.position.x += dir * 4.0
		a.position.x += dir * 4.0
		d.set_pose("hurt", {"crouch": 3 + j * 2})
		shake = 2.0 + j
		await wait(8)
	a.set_pose("thrust_wind", {"lunge": -4, "stalk": 1.0})
	a.glint = 1.0
	await wait(12)
	a.set_pose("thrust", {"lunge": 8, "echo": 3})
	_streak_fx(a.position + Vector2(dir * 34, -36), 34.0)
	_text_pop("...WINS THE RACE.", Vector2(clampf(d.position.x - 64, 4, W - 142), d.position.y - 74), slime)
	impact(a, d, true)
	shake = 8.0
	await _knock(d, _away(a, d), 14.0)
	await wait(24)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Snail knight close critical: SLIME AND STEEL. The snail stretches its
## head out and spits a gob of slime that glues the foe where they stand;
## while they wriggle, the knight lances them twice and then drives the
## lance home.
func anim_slime_and_steel(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var slime := Color(0.72, 0.92, 0.5)
	await _crit_charge(a)
	a.set_pose("ready", {"stalk": 1.0, "lunge": -2})
	await wait(10)
	a.set_pose("ready", {"stalk": 0.4, "lunge": 7})
	sfx("water", 0.6)
	for i in 12:
		fx.append({"type": "puff", "p": d.position + Vector2(rng.randf_range(-8, 8), -rng.randf_range(4, 30)),
			"v": Vector2(dir * rng.randf_range(5, 30), rng.randf_range(-10, 10)), "r": rng.randf_range(2.5, 4.5),
			"col": slime, "life": 1.0, "age": 0.0})
	d.modulate = Color(0.75, 1.0, 0.6)
	_text_pop("SPLAT!", d.position + Vector2(-12, -54), slime)
	await wait(10)
	_text_pop("STUCK!", d.position + Vector2(-12, -68), slime)
	for i in 8:
		d.set_pose("hurt", {"lean": 6 if i % 2 == 0 else -4})
		await wait(2)
	for j in 2:
		a.set_pose("thrust_wind")
		await wait(5)
		a.set_pose("thrust", {"lunge": 3, "echo": 2})
		_light_hit(a, d)
		d.set_pose("hurt", {"crouch": 4})
		await wait(6)
	a.set_pose("thrust_wind", {"stalk": 1.0, "lunge": -3})
	a.glint = 1.0
	await wait(12)
	a.set_pose("thrust", {"lunge": 8, "echo": 3})
	_streak_fx(a.position + Vector2(dir * 34, -36), 34.0)
	impact(a, d, true)
	d.modulate = Color.WHITE
	shake = 8.0
	await _knock(d, _away(a, d), 12.0)
	await wait(24)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Motes of stolen life drifting from the foe back to the caster.
func _life_motes(a: Fighter, d: Fighter, n: int, col: Color) -> void:
	var p0 := d.position + Vector2(0, -22)
	var p1 := a.position + Vector2(0, -26)
	for i in n:
		var f := float(i + 1) / n
		for j in 2:
			fx.append({"type": "spark", "p": p0.lerp(p1, f) + Vector2(rng.randf_range(-3, 3), -sin(f * PI) * 14.0 + rng.randf_range(-3, 3)),
				"v": Vector2(rng.randf_range(-10, 10), -rng.randf_range(5, 20)), "col": col, "life": 1.0, "age": 0.0})
		await wait(1)


## Lizardman witch far critical: SWAMP CURSE. Kooka cackles and raises her
## fetish staff; the ground under the foe turns to bubbling bog, slimy vines
## whip up out of it and lash them, the hex bursts, and the stolen life
## drifts back to her.
func anim_swamp_curse(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var bog := Color(0.35, 0.55, 0.2)
	var hexc := Color(0.6, 1.0, 0.35)
	a.set_pose("cast_up")
	a.glint = 1.0
	sfx("dark", 0.8)
	_text_pop("HEH HEH HEH.", Vector2(clampf(a.position.x - 46, 4, W - 102), a.position.y - 68), hexc)
	await wait(16)
	for i in 12:
		fx.append({"type": "puff", "p": d.position + Vector2(rng.randf_range(-18, 18), -rng.randf_range(0, 4)),
			"v": Vector2(rng.randf_range(-6, 6), -rng.randf_range(6, 20)), "r": rng.randf_range(3.0, 5.0),
			"col": bog.darkened(0.3), "life": 1.2, "age": 0.0})
	fx.append({"type": "circle", "p": d.position, "col": bog, "life": 1.0, "age": 0.0})
	d.modulate = Color(0.7, 0.85, 0.6)
	sfx("water", 0.5)
	await wait(8)
	var vines := []
	for k in 3:
		var sx := (k - 1) * 12.0
		var w := {"type": "tentacle", "p": d.position + Vector2(sx, 0), "len": 30.0, "grow": 0.0,
			"side": (-signf(sx) if sx != 0.0 else float(dir)), "curl": 1.8, "ph": k * 1.4, "col": bog, "life": 1.0, "age": 0.0}
		fx.append(w)
		vines.append(w)
		for i in 4:
			w["grow"] = (i + 1) / 4.0
			await wait(1)
		_light_hit(a, d)
		d.set_pose("hurt", {"lean": 6 + k * 2, "crouch": 2 + k * 2})
		await wait(4)
	a.set_pose("cast")
	_text_pop("SWAMP CURSE!", Vector2(clampf(d.position.x - 46, 4, W - 102), d.position.y - 74), hexc)
	flash = 0.4
	for i in 16:
		fx.append({"type": "spark", "p": d.position + Vector2(0, -20), "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(40, 130),
			"col": hexc if i % 2 == 0 else Color(0.8, 0.4, 1.0), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	shake = 7.0
	for w in vines:
		w["life"] = 0.0
	await _life_motes(a, d, 14, hexc)
	a.glint = 1.0
	for i in 12:
		d.modulate = Color(0.7, 0.85, 0.6).lerp(Color.WHITE, (i + 1) / 12.0)
		await wait(1)
	await wait(16)
	a.set_pose("ready")
	a.stance = "neutral"


## Lizardman witch close critical: VENOM DRAIN. Kooka spits venom in the
## foe's face, cracks them with the skull on her staff, then holds it up and
## draws the life out of them.
func anim_venom_drain(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var ven := Color(0.45, 0.95, 0.3)
	a.set_pose("cast", {"jaw": 1.0, "tongue": true})
	sfx("water", 1.3)
	for i in 12:
		fx.append({"type": "spark", "p": a.position + Vector2(dir * 8, -30), "v": Vector2(dir * rng.randf_range(120, 220), rng.randf_range(-30, 20)),
			"col": ven, "life": 1.0, "age": 0.0})
	_text_pop("PTOO!", a.position + Vector2(-10, -62), ven)
	await wait(6)
	d.modulate = Color(0.6, 1.0, 0.5)
	_light_hit(a, d)
	d.set_pose("hurt", {"lean": 8})
	await wait(12)
	a.set_pose("windup")
	await wait(8)
	a.set_pose("slash", {"echo": 2})
	_light_hit(a, d)
	d.set_pose("hurt", {"lean": 10, "crouch": 4})
	shake = 3.0
	await wait(8)
	a.set_pose("cast_up")
	a.glint = 1.0
	_text_pop("YOUR LIFE IS MINE.", Vector2(clampf(a.position.x - 70, 4, W - 150), a.position.y - 70), ven)
	sfx("dark", 1.0)
	await _life_motes(a, d, 16, ven)
	impact(a, d, true)
	shake = 6.0
	for i in 16:
		d.modulate = Color(0.6, 1.0, 0.5).lerp(Color.WHITE, (i + 1) / 16.0)
		await wait(1)
	await wait(16)
	a.set_pose("ready")
	a.stance = "neutral"


## Lizardman bandit far critical: AXE STORM. "Stand and deliver!" He flings
## four axes one after another, catching a fresh one off his belt each time,
## and while the foe reels from them he runs in and brings both blades down.
func anim_axe_storm(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	_text_pop("STAND AND DELIVER!", Vector2(clampf(a.position.x - 70, 4, W - 150), a.position.y - 70), Color(1.0, 0.6, 0.4))
	var axes := []
	for k in 4:
		a.set_pose("windup" if k % 2 == 0 else "lowwind")
		await wait(4)
		a.set_pose("slash" if k % 2 == 0 else "slash_up")
		var w := {"type": "handaxe", "p": a.position + Vector2(dir * 12, -22 - (k % 2) * 6), "v": Vector2(dir * 380.0, 0),
			"spin": float(dir), "pal": a.pal, "life": 1.0, "age": 0.0}
		fx.append(w)
		axes.append(w)
		await wait(3)
	var landed := 0
	var guard := 0
	while landed < axes.size() and guard < 90:
		for w in axes:
			if w["life"] > 0.0 and (d.position.x - w["p"].x) * dir <= 8.0:
				w["life"] = 0.0
				landed += 1
				_light_hit(a, d)
				d.set_pose("hurt", {"lean": 4 + landed * 2})
		guard += 1
		await wait(1)
	for w in axes:
		w["life"] = 0.0
	var tx := d.position.x - dir * (_reach(a, d) - 2.0)
	var k2 := 0
	while absf(tx - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, tx, 12.0)
		a.set_pose("run" if k2 % 8 < 4 else "run2")
		k2 += 1
		await wait(1)
	a.set_pose("windup", {"arm": 150, "lean": -10})
	a.glint = 1.0
	await wait(10)
	a.set_pose("slash", {"echo": 3})
	_arc(a, -110, 70, 20, Color(1, 0.85, 0.6))
	impact(a, d, true)
	shake = 8.0
	await _knock(d, _away(a, d), 12.0)
	await wait(22)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Lizardman bandit close critical: HIGHWAY ROBBERY. A flurry of chops from
## both axes, a sweep of the tail that takes the foe's legs out, a quick hand
## through their pockets, and a last two-handed chop.
func anim_highway_robbery(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	for k in 5:
		a.set_pose("windup" if k % 2 == 0 else "lowwind")
		await wait(3)
		a.set_pose("slash" if k % 2 == 0 else "slash_up", {"echo": 2})
		if k % 2 == 0:
			_arc(a, -110, 70, 18, Color(1, 0.9, 0.7))
		else:
			_arc(a, 80, -90, 18, Color(1, 0.9, 0.7))
		_light_hit(a, d)
		d.set_pose("hurt", {"lean": 4 + k})
		await wait(4)
	a.set_pose("crouch_low", {"tail": 1.0})
	d.set_pose("hurt", {"crouch": 10, "lean": -10})
	_dust(d.position)
	_text_pop("TRIP!", d.position + Vector2(-10, -50), Color(1.0, 0.85, 0.6))
	shake = 3.0
	await wait(10)
	a.set_pose("ready", {"arm": 10})
	_coins(d.position + Vector2(0, -20), 7, -dir * 40.0, -120.0)
	_text_pop("I'LL TAKE THAT.", Vector2(clampf(a.position.x - 58, 4, W - 126), a.position.y - 66), Color(1.0, 0.85, 0.3))
	await wait(16)
	a.set_pose("windup", {"arm": 150, "lean": -10})
	a.glint = 1.0
	await wait(10)
	a.set_pose("slash", {"echo": 3})
	_arc(a, -110, 70, 20, Color(1, 0.85, 0.6))
	impact(a, d, true)
	shake = 8.0
	await _knock(d, _away(a, d), 12.0)
	await wait(22)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Chips and grit flying off a stone fist.
func _rock_chips(p: Vector2, n: int) -> void:
	for i in n:
		fx.append({"type": "spark", "p": p + Vector2(rng.randf_range(-4, 4), rng.randf_range(-4, 4)),
			"v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(40, 130),
			"col": Color(0.62, 0.58, 0.52) if i % 3 != 0 else Color(0.42, 0.4, 0.36), "life": 1.0, "age": 0.0})


## Golem far critical: LANDSLIDE. The golem raises both fists and drives
## them into the ground; a ridge of jagged rock tears its way across the
## field to the foe, and the biggest spur of all bursts up under them.
func anim_landslide(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var rock := Color(0.55, 0.52, 0.48)
	await _crit_charge(a)
	a.set_pose("crit_ready")
	a.glint = 1.0
	_text_pop("RUMBLE.", a.position + Vector2(-20, -84), Color(0.6, 0.85, 1.0))
	shake = 3.0
	await wait(18)
	a.set_pose("thrust", {"crouch": 10, "lean": 30, "arm": 80})
	sfx("boom", 0.6)
	shake = 8.0
	flash = 0.2
	for i in 3:
		_dust(a.position + Vector2(dir * (10 + i * 8), 0))
	_rock_chips(a.position + Vector2(dir * 16, -2), 8)
	await wait(6)
	var x0 := a.position.x + dir * 22.0
	var n := 7
	for i in n:
		var x := lerpf(x0, d.position.x - dir * 10.0, float(i) / (n - 1))
		fx.append({"type": "rockspike", "x": x, "h": 12.0 + i * 3.0, "w": 9.0, "lean": dir * 3.0, "col": rock, "life": 1.0, "age": 0.0})
		_dust(Vector2(x, GROUND))
		shake = maxf(shake, 3.0)
		await wait(3)
	fx.append({"type": "rockspike", "x": d.position.x, "h": 50.0, "w": 16.0, "lean": dir * 4.0, "col": rock.darkened(0.1), "life": 1.0, "age": 0.0})
	for s in [-1, 1]:
		fx.append({"type": "rockspike", "x": d.position.x + s * 11.0, "h": 26.0, "w": 9.0, "lean": s * 5.0, "col": rock, "life": 1.0, "age": 0.0})
	sfx("boom", 0.5)
	_text_pop("LANDSLIDE!", Vector2(clampf(d.position.x - 40, 4, W - 86), d.position.y - 80), Color(0.6, 0.85, 1.0))
	impact(a, d, true)
	shake = 10.0
	_rock_chips(d.position + Vector2(0, -10), 14)
	_toss_up(d, 22.0, 14)
	await wait(30)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Golem close critical: MONOLITH. Two hammering blows, then the golem
## locks its fists together high overhead and brings them down like a
## falling standing stone, pounding the foe into the ground; rock spurs
## crack up round them.
func anim_monolith(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	for k in 2:
		a.set_pose("windup", {"arm": 150, "lean": -10})
		await wait(6)
		a.set_pose("thrust", {"echo": 2})
		_rock_chips(d.position + Vector2(-dir * 4, -22), 6)
		_light_hit(a, d)
		d.set_pose("hurt", {"lean": 6 + k * 4})
		shake = 3.0
		await wait(6)
	a.set_pose("crit_ready", {"arm": -100})
	a.glint = 1.0
	_text_pop("CRUSH.", a.position + Vector2(-16, -86), Color(0.6, 0.85, 1.0))
	await wait(18)
	a.set_pose("slash", {"crouch": 8, "lean": 24, "arm": 60, "echo": 3})
	impact(a, d, true)
	sfx("boom", 0.5)
	shake = 12.0
	flash = 0.3
	d.set_pose("hurt", {"crouch": 14})
	for s in [-1, 1]:
		for i in 2:
			fx.append({"type": "rockspike", "x": d.position.x + s * (10.0 + i * 8.0), "h": 18.0 - i * 5.0, "w": 8.0,
				"lean": s * 4.0, "col": Color(0.55, 0.52, 0.48), "life": 1.0, "age": 0.0})
	for i in 3:
		_dust(d.position + Vector2((i - 1) * 8, 0))
	_rock_chips(d.position + Vector2(0, -4), 12)
	await wait(30)
	d.set_pose("hurt")
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## A skeleton coming apart: a handful of loose bones (and the skull) flung out
## from p to tumble and clatter down. Returns the pieces, for animations that
## pick them up again.
func _bone_burst(f: Fighter, p: Vector2, n: int, skull: bool) -> Array:
	var bc: Color = f.pal["skin"]
	var out: Array = []
	sfx("click", 0.8)
	for i in n:
		var b := {"type": "bone", "p": p + Vector2(rng.randf_range(-5, 5), rng.randf_range(-12, 6)),
			"v": Vector2(rng.randf_range(-70, 70), -rng.randf_range(30, 130)), "rot": rng.randf() * TAU,
			"spin": rng.randf_range(-14.0, 14.0), "len": rng.randf_range(5.0, 9.0), "col": bc, "life": 1.0, "age": 0.0}
		fx.append(b)
		out.append(b)
	if skull:
		var s := {"type": "bone", "skull": true, "r": 2.6, "glow": f.pal["eye"], "p": p + Vector2(0, -10),
			"v": Vector2(rng.randf_range(-30, 30), -rng.randf_range(80, 120)), "rot": 0.0 if f.facing > 0 else PI,
			"spin": rng.randf_range(-6.0, 6.0), "col": bc, "life": 1.0, "age": 0.0}
		fx.append(s)
		out.append(s)
	return out


## Skeleton far critical: RATTLE AND REFORM. The skull cackles, its jaw
## clattering, and the skeleton falls apart in a heap of bones; the bones go
## hopping and skittering across the ground to the foe in a trail of
## ghostlight, leap together into a skeleton again right in front of them,
## the scimitar already raised, and cut them down.
func anim_rattle_and_reform(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var gc: Color = a.pal["eye"]
	await _crit_charge(a)
	_text_pop("KEKEKEK!", Vector2(clampf(a.position.x - 30.0, 4.0, W - 70.0), a.position.y - 62.0), gc)
	for i in 8:
		a.set_pose("crit_ready", {"jaw": 1.0 if i % 2 == 0 else 0.15})
		if i % 2 == 0:
			sfx("click", 1.3 + i * 0.05)
		await wait(3)
	a.set_pose("hurt", {"crouch": 8, "jaw": 0.6})
	await wait(4)
	sfx("thud", 1.4)
	var bones := _bone_burst(a, a.position + Vector2(0, -18), 9, true)
	a.alpha = 0.0
	shake = 2.0
	await wait(26)
	# the heap gathers itself and skitters across the field
	var x1 := d.position.x - dir * (_reach(a, d) - 2.0)
	var starts: Array = []
	var ends: Array = []
	for j in bones.size():
		var b: Dictionary = bones[j]
		b["drive"] = true
		starts.append(b["p"])
		ends.append(Vector2(x1 + (j % 5 - 2) * 2.6, GROUND - 1.0 - float(b.get("r", 0.0))))
	var n := 18
	for i in n:
		var f := float(i + 1) / n
		for j in bones.size():
			var b: Dictionary = bones[j]
			var hop := absf(sin((f * 3.0 + j * 0.37) * PI)) * 7.0
			b["p"] = Vector2(starts[j]).lerp(ends[j], f) - Vector2(0, hop)
			b["rot"] = float(b["rot"]) + 0.5 * dir
		if i % 2 == 0:
			_embers(Vector2(lerpf(a.position.x, x1, f), GROUND - 3.0), 1, 4.0, gc)
		if i % 4 == 0:
			sfx("click", 0.9 + i * 0.03)
		await wait(1)
	# ...and leaps together into a skeleton again, blade high
	a.position.x = x1
	var core := a.position + Vector2(0, -20)
	for i in 6:
		var f := float(i + 1) / 6.0
		for j in bones.size():
			bones[j]["p"] = Vector2(ends[j]).lerp(core + Vector2((j % 3 - 1) * 4.0, (j % 4 - 2) * 5.0) * (1.0 - f), f)
		await wait(1)
	for b in bones:
		b["life"] = 0.0
	a.set_pose("windup", {"jaw": 0.7})
	a.alpha = 1.0
	a.flash = 1.0
	sfx("click", 1.5)
	_embers(core, 10, 8.0, gc)
	await wait(7)
	a.set_pose("slash", {"echo": 3})
	_arc(a, -125, 85, 24, gc)
	impact(a, d, true)
	_embers(d.position + Vector2(0, -20), 12, 7.0, gc)
	shake = 7.0
	await wait(24)
	a.set_pose("ready")
	a.stance = "low"
	await _tween_dim(0.0, 12)


## One clattering spin on the spot: the skeleton whirls round (twice through
## the turn, so it ends facing the way it started), bone dust flying.
func _bone_spin(a: Fighter, gc: Color) -> void:
	for i in 2:
		a.facing = -a.facing
		a.set_pose("ready", {"arm": -35, "sword": -100 + i * 60, "jaw": 0.5, "echo": 1})
		_embers(a.position + Vector2(0, -16), 1, 6.0, gc)
		await wait(2)


## Skeleton close critical: DANSE MACABRE. "LET US DANCE!" It whirls in
## a clattering spin and cuts, spins and cuts, spins and cuts, and then
## leaps, the skull cackling, to bring the scimitar down from on high.
func anim_danse_macabre(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var gc: Color = a.pal["eye"]
	await _crit_charge(a)
	a.set_pose("ready", {"jaw": 1.0, "arm": -20, "sword": -60})
	_text_pop("LET US DANCE!", Vector2(clampf(a.position.x - 38.0, 4.0, W - 100.0), a.position.y - 62.0), gc)
	sfx("click", 1.2)
	await wait(18)
	var cuts := [["slash", -110.0, 75.0], ["slash_up", 80.0, -90.0], ["slash", -100.0, 80.0]]
	for k in cuts.size():
		await _bone_spin(a, gc)
		a.set_pose(String(cuts[k][0]), {"echo": 2, "jaw": 0.8})
		_arc(a, float(cuts[k][1]), float(cuts[k][2]), 21, gc)
		_light_hit(a, d)
		sfx("click", 1.1 + k * 0.1)
		d.set_pose("hurt", {"lean": -8 - k * 5})
		await wait(5)
	# the leap: up, the jaw hanging open in a silent cackle, and down
	a.set_pose("jump", {"jaw": 1.0})
	a.glint = 1.0
	var y0 := a.position.y
	for i in 8:
		a.position.y = y0 - sin(float(i + 1) / 8.0 * PI * 0.5) * 20.0
		await wait(1)
	await wait(6)
	a.set_pose("plunge", {"echo": 3, "jaw": 1.0})
	for i in 4:
		a.position.y = lerpf(y0 - 20.0, y0, float(i + 1) / 4.0)
		await wait(1)
	a.position.y = y0
	_arc(a, -130, 95, 27, gc)
	impact(a, d, true)
	_dust(a.position + Vector2(dir * 8, 0))
	_embers(d.position + Vector2(0, -20), 14, 7.0, gc)
	shake = 8.0
	await wait(26)
	a.set_pose("ready")
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Loose an arrow from a skeleton archer and wait for it to land; "bone"
## shoots one of its ribs. Returns once the shot has reached the foe.
func _skel_shot(a: Fighter, d: Fighter, power: bool, bone: bool, speed: float) -> void:
	var dir := a.facing
	var gc: Color = a.pal["eye"]
	var w := {"type": "arrow", "p": a.position + Vector2(dir * 18, -19.0), "v": Vector2(dir * speed, 0), "facing": float(dir),
		"power": power, "bone": bone, "glow": Color(gc.r, gc.g, gc.b, 0.45), "pal": a.pal, "life": 1.0, "age": 0.0}
	fx.append(w)
	var k := 0
	while (d.position.x - w["p"].x) * dir > 6.0:
		if power and k % 2 == 0:
			_embers(w["p"] - Vector2(dir * 8, 0), 1, 2.0, gc)
		k += 1
		await wait(1)
	w["life"] = 0.0


## Skeleton archer far critical: MARROW ARROW. CRACK! - it tears a rib out
## of its own chest and nocks it; the rib takes a cold green fire, and the
## shot punches through the foe and bursts, splinters of bone flying.
func anim_marrow_arrow(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var gc: Color = a.pal["eye"]
	a.set_pose("ready", {"draw": 0.0, "nock": false, "jaw": 0.4})
	await wait(8)
	_text_pop("CRACK!", Vector2(clampf(a.position.x - 20.0, 4.0, W - 60.0), a.position.y - 60.0), Color(0.95, 0.92, 0.8))
	sfx("click", 0.7)
	sfx("thud", 1.7)
	a.flash = 0.7
	var rib := {"type": "bone", "drive": true, "p": a.position + Vector2(dir * 3, -25), "rot": -PI * 0.5, "spin": 0.0,
		"len": 8.0, "col": a.pal["skin"], "life": 1.0, "age": 0.0}
	fx.append(rib)
	var r0: Vector2 = rib["p"]
	var r1 := a.position + Vector2(dir * 14, -26)
	for i in 8:
		var f := float(i + 1) / 8.0
		rib["p"] = r0.lerp(r1, f) - Vector2(0, sin(f * PI) * 5.0)
		rib["rot"] = lerpf(-PI * 0.5, 0.0 if dir > 0 else PI, f)
		await wait(1)
	rib["life"] = 0.0
	a.set_pose("aim", {"draw": 0.3})
	await wait(5)
	a.set_pose("aim")
	a.glint = 1.0
	for i in 20:
		if i % 2 == 0:
			_embers(a.position + Vector2(dir * 20, -26), 1, 3.0, gc)
		await wait(1)
	a.set_pose("aim", {"draw": 0.0, "nock": false})
	shake = maxf(shake, 2.0)
	await _skel_shot(a, d, true, true, 600.0)
	impact(a, d, true)
	_embers(d.position + Vector2(0, -20), 16, 8.0, gc)
	_soul_wisps(d, 6)
	for i in 5:
		fx.append({"type": "bone", "p": d.position + Vector2(dir * 4, -20), "v": Vector2(dir * rng.randf_range(40, 120), -rng.randf_range(30, 110)),
			"rot": rng.randf() * TAU, "spin": rng.randf_range(-16.0, 16.0), "len": rng.randf_range(2.5, 4.0), "col": a.pal["skin"],
			"fade": true, "life": 2.0, "age": 0.0})
	shake = 6.0
	await wait(24)
	a.set_pose("ready")
	a.stance = "neutral"
	await wait(6)
	await _tween_dim(0.0, 12)


## Skeleton archer close critical: HANDS FROM BELOW. "STAY." Bony hands claw
## up out of the ground round the foe and seize their legs; held fast, they
## take two quick arrows and then one drawn all the way back.
func anim_hands_from_below(a: Fighter, d: Fighter) -> void:
	var gc: Color = a.pal["eye"]
	a.set_pose("ready", {"jaw": 1.0})
	_text_pop("STAY.", Vector2(clampf(a.position.x - 10.0, 4.0, W - 40.0), a.position.y - 60.0), gc)
	await wait(10)
	var hands := []
	for k in 4:
		var hb := {"type": "bonehand", "p": Vector2(d.position.x + (k - 1.5) * 6.0, GROUND), "rise": 0.0, "grip": 0.0,
			"lean": (1.5 - k) * 1.2, "life": 1.0, "age": 0.0}
		hands.append(hb)
		fx.append(hb)
	for i in 12:
		for k in 4:
			hands[k]["rise"] = clampf((i + 1 - k) / 8.0, 0.0, 1.0)
		if i % 3 == 0:
			_dust(Vector2(d.position.x + rng.randf_range(-10, 10), GROUND))
		await wait(1)
	for i in 6:
		for k in 4:
			hands[k]["grip"] = (i + 1) / 6.0
		await wait(1)
	sfx("click", 0.9)
	d.set_pose("hurt", {"crouch": 4})
	await wait(8)
	for k in 2:
		a.set_pose("aim", {"draw": 0.4})
		await wait(3)
		a.set_pose("aim")
		await wait(5)
		a.set_pose("aim", {"draw": 0.0, "nock": false})
		await _skel_shot(a, d, false, false, 520.0)
		_light_hit(a, d)
		d.set_pose("hurt", {"crouch": 4, "lean": -10 - k * 6})
	a.set_pose("aim", {"draw": 0.3})
	await wait(4)
	a.set_pose("aim", {"jaw": 0.6})
	a.glint = 1.0
	await wait(16)
	a.set_pose("aim", {"draw": 0.0, "nock": false})
	await _skel_shot(a, d, true, false, 620.0)
	impact(a, d, true)
	_embers(d.position + Vector2(0, -20), 12, 7.0, gc)
	shake = 6.0
	await wait(14)
	for i in 8:
		for k in 4:
			hands[k]["rise"] = 1.0 - (i + 1) / 8.0
		await wait(1)
	for hb in hands:
		hb["life"] = 0.0
	a.set_pose("ready")
	a.stance = "neutral"
	await wait(6)
	await _tween_dim(0.0, 12)


## Skeleton rider far critical: PALE CHARGE. The bone horse rears with a
## dead shriek; they come thundering across the field leaving hoofprints of
## ghostlight, the scythe reaps the foe in passing, and they wheel round
## beyond as the foe's soul streams out of them.
func anim_pale_charge(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var gc: Color = a.pal["eye"]
	await _crit_charge(a)
	a.set_pose("crit_ready", {"rear": -28.0, "jaw": 1.0})
	fx.append({"type": "roar", "p": a.position + Vector2(dir * 26, -60), "facing": dir, "life": 1.0, "age": 0.0})
	_text_pop("RIDE.", Vector2(clampf(a.position.x - 12.0, 4.0, W - 40.0), a.position.y - 70.0), gc)
	await wait(18)
	a.trail = true
	var cut := false
	var end_x := clampf(d.position.x + dir * 42.0, 30.0, W - 30.0)
	var k := 0
	while absf(end_x - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, end_x, 8.0)
		var past := (a.position.x - d.position.x) * dir > -16.0
		if past:
			a.set_pose("through", {"gallop": true, "echo": 2})
		else:
			a.set_pose("windup", {"gallop": true})
		if past and not cut:
			cut = true
			_reap_arc(a, -120, 85, 30.0)
			impact(a, d, true)
			shake = 7.0
		if k % 2 == 0:
			_embers(Vector2(a.position.x - dir * 8.0, GROUND - 2.0), 1, 3.0, gc)
		if k % 3 == 0:
			_dust(a.position - Vector2(dir * 10, 0))
		k += 1
		await wait(1)
	if not cut:
		impact(a, d, true)
	a.trail = false
	a.facing = -dir
	a.set_pose("ready", {"rear": -18.0})
	for i in 3:
		_soul_wisps(d, 5)
		await wait(4)
	await wait(10)
	a.set_pose("ready")
	await wait(8)
	await _tween_dim(0.0, 12)


## Skeleton rider close critical: TRAMPLE AND REAP. The bone horse rears and
## its bare hooves come down on the foe, once, twice; then the rider leans
## out of the saddle and the scythe reaps them in one long pale sweep.
func anim_trample_and_reap(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var gc: Color = a.pal["eye"]
	await _crit_charge(a)
	var x0 := a.position.x
	for k in 2:
		a.set_pose("crit_ready", {"rear": -30.0, "jaw": 0.6})
		sfx("click", 0.8)
		await wait(8)
		a.set_pose("ready", {"rear": 4.0})
		a.position.x += dir * 3.0
		_light_hit(a, d)
		d.set_pose("hurt", {"crouch": 3 + k * 3})
		_dust(d.position)
		shake = 3.5
		await wait(7)
	a.set_pose("windup", {"jaw": 1.0})
	a.glint = 1.0
	_text_pop("REAP.", Vector2(clampf(a.position.x - 12.0, 4.0, W - 40.0), a.position.y - 70.0), gc)
	await wait(10)
	a.set_pose("slash", {"echo": 3})
	_reap_arc(a, -130, 90, 32.0)
	impact(a, d, true)
	_embers(d.position + Vector2(0, -22), 10, 7.0, gc)
	shake = 8.0
	for k in 3:
		_soul_wisps(d, 6)
		await wait(4)
	await wait(12)
	for i in 6:
		a.position.x = lerpf(x0 + dir * 6.0, x0, (i + 1) / 6.0)
		await wait(1)
	a.set_pose("ready")
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Matador far critical: OLE! A stamp and a flourish of the muleta, "TORO!",
## and the foe comes charging; the cape swirls and they thunder past - OLE! -
## wheel and come back - OLE! - and while they stagger, dazed, the matador
## walks in and sinks the estoque over the top.
func anim_ole(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var red: Color = a.pal["cape"]
	await _crit_charge(a)
	for i in 8:
		a.set_pose("ready", {"sweep": sin(float(i + 1) / 8.0 * PI), "lean": -6})
		await wait(1)
	sfx("thud", 1.3)
	_dust(a.position)
	_text_pop("TORO!", Vector2(clampf(a.position.x - 14.0, 4.0, W - 50.0), a.position.y - 60.0), red)
	await wait(14)
	var dx := d.position.x
	var dface := d.facing
	for pass_i in 2:
		var to := -dir if pass_i == 0 else dir
		var end_x := clampf(a.position.x + to * 34.0 if pass_i == 0 else dx, 20.0, W - 20.0)
		d.facing = to
		d.trail = true
		var swept := false
		var k := 0
		while absf(end_x - d.position.x) > 0.5:
			d.position.x = move_toward(d.position.x, end_x, 7.0)
			d.set_pose("charge")
			var gap := (d.position.x - a.position.x) * -to
			if gap < 30.0:
				a.set_pose("ready", {"sweep": clampf(1.0 - gap / 30.0, 0.0, 1.0), "lean": -14})
			if gap < 4.0 and not swept:
				swept = true
				_text_pop("OLE!", Vector2(clampf(a.position.x - 10.0, 4.0, W - 40.0), a.position.y - 58.0 - pass_i * 6.0), Color(1.0, 0.85, 0.3))
				sfx("wind", 1.3)
				for j in 5:
					fx.append({"type": "spark", "p": a.position + Vector2(rng.randf_range(-6, 6), -rng.randf_range(6, 20)),
						"v": Vector2(to * rng.randf_range(20, 60), -rng.randf_range(10, 40)), "col": red, "life": 0.8, "age": 0.0})
			if k % 3 == 0:
				_dust(d.position)
			k += 1
			await wait(1)
		d.trail = false
		a.set_pose("ready", {"sweep": 0.3})
		await wait(8)
	d.facing = dface
	d.set_pose("hurt", {"crouch": 5})
	await wait(10)
	# the estocada: in over the horns
	a.set_pose("thrust_wind", {"lean": -10, "sweep": 0.0})
	a.glint = 1.0
	await wait(10)
	var x1 := d.position.x - dir * (_reach(a, d) - 2.0)
	a.trail = true
	while absf(x1 - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, x1, 9.0)
		a.set_pose("crit_dash" if absf(x1 - a.position.x) > 12.0 else "thrust_wind")
		await wait(1)
	a.trail = false
	a.set_pose("thrust", {"echo": 3, "sweep": 1.0})
	_streak_fx(a.position + Vector2(dir * 20, -22), 26.0)
	impact(a, d, true)
	shake = 7.0
	await wait(22)
	a.set_pose("ready", {"lean": -8, "sweep": 0.6})
	await wait(10)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Matador close critical: MOMENT OF TRUTH. Two slow veronicas - the cape
## drawn across the foe's eyes and a prick of the estoque behind each - then
## up on the toes, the blade sighted along the arm, and the killing thrust.
## A rose comes sailing down from the stands.
func anim_moment_of_truth(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var red: Color = a.pal["cape"]
	await _crit_charge(a)
	for k in 2:
		for i in 7:
			a.set_pose("ready", {"sweep": float(i + 1) / 7.0, "lean": -4 - i})
			await wait(1)
		d.set_pose("hurt", {"lean": -6})
		sfx("wind", 1.2 + k * 0.1)
		await wait(4)
		a.set_pose("thrust", {"echo": 1, "sweep": 1.0})
		_light_hit(a, d)
		await wait(6)
		for i in 5:
			a.set_pose("ready", {"sweep": 1.0 - float(i + 1) / 5.0})
			await wait(1)
	a.set_pose("thrust_wind", {"lean": -12, "crouch": 0, "sweep": 0.0})
	a.glint = 1.0
	_text_pop("ESTOCADA!", Vector2(clampf(a.position.x - 26.0, 4.0, W - 80.0), a.position.y - 60.0), red)
	await wait(22)
	a.position.x += dir * 4.0
	a.set_pose("thrust", {"echo": 3, "lean": 34})
	_streak_fx(a.position + Vector2(dir * 20, -22), 28.0)
	impact(a, d, true)
	shake = 8.0
	await wait(16)
	a.set_pose("ready", {"lean": -10, "sweep": 0.8})
	_text_pop("OLE!", Vector2(clampf(a.position.x - 10.0, 4.0, W - 40.0), a.position.y - 60.0), Color(1.0, 0.85, 0.3))
	var rose := {"type": "rose", "p": Vector2(a.position.x - dir * 30.0, -10.0), "spin": 0.0, "life": 1.0, "age": 0.0}
	fx.append(rose)
	var r0: Vector2 = rose["p"]
	var r1 := a.position + Vector2(-dir * 6, -1)
	for i in 30:
		var f := float(i + 1) / 30.0
		rose["p"] = r0.lerp(r1, f) - Vector2(0, sin(f * PI) * 18.0)
		rose["spin"] = float(rose["spin"]) + 0.5
		await wait(1)
	await wait(12)
	rose["life"] = 0.0
	a.set_pose("ready")
	a.position.x -= dir * 4.0
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Spin round a planted pole: the dancer circles it, climbing as she goes,
## from x0 a radius out; ends on the far side or the near side.
func _pole_spin(a: Fighter, px: float, turns: float, rise: float, frames: int, kick: bool) -> void:
	var dir := a.facing
	for i in frames:
		var f := float(i + 1) / frames
		var ang := f * turns * TAU
		a.position.x = px - dir * cos(ang) * 7.0
		a.position.y = GROUND - rise * f
		a.facing = dir if sin(ang) >= 0.0 else -dir
		var pz := {"noweapon": true, "arm": -100, "lean": -18, "hair": 6, "echo": 1}
		if kick:
			pz["kick"] = 0.6 + 0.4 * absf(sin(ang))
			pz["kang"] = 10.0
		a.set_pose("jump", pz)
		if i % 3 == 0:
			_petals(Vector2(px, a.position.y - 16), 1)
		await wait(1)
	a.facing = dir


## Pole dancer far critical: CENTER STAGE. She vaults across on the chrome
## pole, plants it beside the foe with a ring, and goes round it - once to
## climb, once with the heels out, kicking the foe twice in passing - then
## swings out of the top with both heels into their face.
func anim_center_stage(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	_text_pop("SHOWTIME!", Vector2(clampf(a.position.x - 26.0, 4.0, W - 80.0), a.position.y - 60.0), Color(1.0, 0.55, 0.85))
	a.set_pose("ready", {"hair": 4})
	await wait(12)
	var px := d.position.x - dir * (_reach(a, d) * 0.55)
	a.trail = true
	a.set_pose("crit_dash")
	while absf(px - dir * 7.0 - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, px - dir * 7.0, 9.0)
		await wait(1)
	a.trail = false
	var pole := {"type": "pole", "x": px, "h": 0.0, "life": 1.0, "age": 0.0}
	fx.append(pole)
	for i in 4:
		pole["h"] = float(i + 1) / 4.0
		await wait(1)
	sfx("click", 1.6)
	_sparks(Vector2(px, GROUND), dir, 5)
	_dust(Vector2(px, GROUND))
	await wait(4)
	await _pole_spin(a, px, 1.0, 14.0, 16, false)
	for k in 2:
		var y0 := a.position.y
		for i in 8:
			var f := float(i + 1) / 8.0
			var ang := f * TAU
			a.position.x = px - dir * cos(ang) * 9.0
			a.position.y = y0 - f * 4.0
			a.facing = dir if sin(ang) >= 0.0 else -dir
			a.set_pose("jump", {"noweapon": true, "arm": -100, "lean": -24, "hair": 6, "kick": 1.0, "kang": 5.0, "echo": 2})
			if i == 4:
				_light_hit(a, d)
				d.set_pose("hurt", {"lean": -10 - k * 6})
			await wait(1)
	a.facing = dir
	a.position.x = px - dir * 3.0
	a.set_pose("jump", {"noweapon": true, "arm": -120, "lean": -40, "kick": 1.0, "kang": -60.0, "hair": 6})
	a.glint = 1.0
	await wait(10)
	var y1 := a.position.y
	for i in 5:
		var f := float(i + 1) / 5.0
		a.position.x = px + dir * f * 3.0
		a.position.y = lerpf(y1, y1 + 4.0, f)
		a.set_pose("plunge", {"noweapon": true, "arm": -110, "lean": -30, "kick": 1.0, "kang": lerpf(-60.0, 10.0, f), "echo": 3})
		await wait(1)
	impact(a, d, true)
	_petals(d.position + Vector2(0, -20), 8)
	shake = 7.0
	await wait(10)
	for i in 8:
		a.position.y = lerpf(a.position.y, GROUND, 0.5)
		await wait(1)
	a.position.y = GROUND
	a.position.x = px - dir * 7.0
	a.set_pose("ready")
	_dust(a.position)
	await wait(6)
	for i in 4:
		pole["h"] = 1.0 - float(i + 1) / 4.0
		await wait(1)
	pole["life"] = 0.0
	a.stance = "neutral"
	await wait(6)
	await _tween_dim(0.0, 12)


## Pole dancer close critical: HEEL DROP. All out: the pole stabbed into the
## ground at her side, up it in two pulls, upside down at the top with her
## heels to the sky, and down they come on the foe like an axe.
func anim_heel_drop(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var px := a.position.x + dir * 2.0
	var pole := {"type": "pole", "x": px, "h": 0.0, "life": 1.0, "age": 0.0}
	fx.append(pole)
	for i in 4:
		pole["h"] = float(i + 1) / 4.0
		await wait(1)
	sfx("click", 1.6)
	_dust(Vector2(px, GROUND))
	await _pole_spin(a, px, 1.5, 26.0, 20, false)
	a.position.x = px - dir * 2.0
	_text_pop("ALL OUT!", Vector2(clampf(a.position.x - 22.0, 4.0, W - 70.0), a.position.y - 50.0), Color(1.0, 0.55, 0.85))
	# inverted, heels high
	for i in 8:
		var f := float(i + 1) / 8.0
		a.set_pose("jump", {"noweapon": true, "rot": -150.0 * f, "arm": 90, "lean": 0, "kick": 1.0, "kang": -80.0, "hair": -4})
		await wait(1)
	a.glint = 1.0
	await wait(10)
	var xa := a.position.x
	var ya := a.position.y
	var xb := d.position.x - dir * 16.0
	for i in 6:
		var f := float(i + 1) / 6.0
		a.position.x = lerpf(xa, xb, f)
		a.position.y = lerpf(ya, GROUND - 14.0, f * f)
		a.set_pose("plunge", {"noweapon": true, "rot": lerpf(-150.0, -40.0, f), "arm": 90, "lean": 0, "kick": 1.0, "kang": lerpf(-80.0, 20.0, f), "echo": 3})
		await wait(1)
	impact(a, d, true)
	_dust(d.position)
	_petals(d.position + Vector2(0, -24), 8)
	d.set_pose("hurt", {"crouch": 8})
	shake = 8.0
	await wait(12)
	var y0 := a.position.y
	for i in 8:
		var f := float(i + 1) / 8.0
		a.position.y = lerpf(y0, GROUND, f)
		a.position.x = lerpf(xb, px - dir * 4.0, f)
		a.set_pose("jump", {"noweapon": true, "rot": lerpf(-40.0, 0.0, f), "hair": 4})
		await wait(1)
	a.position.y = GROUND
	a.position.x = px - dir * 4.0
	a.set_pose("ready")
	_dust(a.position)
	await wait(8)
	for i in 4:
		pole["h"] = 1.0 - float(i + 1) / 4.0
		await wait(1)
	pole["life"] = 0.0
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Prisoner far critical: HAMMER THROW. He spins on the spot like a hammer
## thrower, the iron ball humming round him on the chain, faster and wider,
## and lets it fly out the full length of the chain into the foe.
func anim_hammer_throw(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	_text_pop("GET BACK HERE!", Vector2(clampf(a.position.x - 40.0, 4.0, W - 110.0), a.position.y - 60.0), Color(1.0, 0.8, 0.3))
	for i in 24:
		a.facing = dir if (i / 3) % 2 == 0 else -dir
		a.set_pose("through", {"lean": -10, "echo": 1 if i > 10 else 0})
		if i % 6 == 0:
			sfx("swing", 0.8 + i * 0.03)
		if i % 2 == 0:
			_dust(a.position + Vector2(rng.randf_range(-4, 4), 0))
		await wait(1 if i > 12 else 2)
	a.facing = dir
	a.set_pose("windup")
	a.glint = 1.0
	await wait(6)
	var aim := _aim_pt(a, d)
	for i in 7:
		var f := float(i + 1) / 7.0
		a.set_pose("slash", {"aim": aim, "reach": f * f * (3.0 - 2.0 * f), "fling": 1.0, "echo": 2})
		await wait(1)
	a.set_pose("slash", {"aim": aim, "reach": 1.0, "fling": 1.0, "crack": true})
	impact(a, d, true)
	_dust(d.position)
	shake = 8.0
	await wait(18)
	for i in 8:
		a.set_pose("slash", {"aim": aim, "reach": 1.0 - float(i + 1) / 8.0 * 0.95, "fling": 1.0})
		await wait(1)
	a.set_pose("ready")
	a.stance = "neutral"
	await wait(6)
	await _tween_dim(0.0, 12)


## Prisoner close critical: HARD TIME. He grabs the foe and headbutts them,
## twice, then hauls the ball up over his head by the chain and brings it
## down on them like a falling anvil.
func anim_hard_time(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	for k in 2:
		a.set_pose("windup", {"lean": -16, "arm": 30, "sword": 80})
		await wait(7)
		a.position.x += dir * 3.0
		a.set_pose("charge", {"lean": 44, "arm": 30, "sword": 80})
		_light_hit(a, d)
		sfx("thud", 1.1)
		_text_pop("BONK!", d.position + Vector2(-12, -40 - k * 6), Color(1, 1, 1))
		d.set_pose("hurt", {"lean": -12 - k * 8})
		await wait(6)
		a.position.x -= dir * 3.0
	a.set_pose("crit_ready", {"arm": -100, "sword": -100})
	a.glint = 1.0
	_text_pop("LIGHTS OUT!", Vector2(clampf(a.position.x - 30.0, 4.0, W - 90.0), a.position.y - 74.0), Color(1.0, 0.8, 0.3))
	await wait(18)
	a.set_pose("windup", {"echo": 2})
	await wait(4)
	a.set_pose("slash", {"echo": 3, "lean": 40})
	impact(a, d, true)
	d.set_pose("hurt", {"crouch": 9})
	_dust(d.position)
	_dust(d.position + Vector2(_away(a, d) * 6, 0))
	shake = 9.0
	await wait(26)
	a.set_pose("ready")
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Fly a blowgun dart from a's mouth to the foe; "poison" leaves a green
## trail. Returns when it arrives.
func _dart_fly(a: Fighter, d: Fighter, speed: float, poison: bool) -> void:
	var dir := a.facing
	var w := {"type": "arrow", "p": a.position + Vector2(dir * 24, -27.0), "v": Vector2(dir * speed, 0), "facing": float(dir),
		"power": false, "dart": true, "pal": a.pal, "life": 1.0, "age": 0.0}
	fx.append(w)
	sfx("wind", 2.0, -4.0)
	var k := 0
	while (d.position.x - w["p"].x) * dir > 6.0:
		if poison and k % 2 == 0:
			fx.append({"type": "spark", "p": w["p"] - Vector2(dir * 8, 0), "v": Vector2(0, rng.randf_range(-6, 6)),
				"col": Color(0.55, 1.0, 0.35), "life": 0.6, "age": 0.0})
		k += 1
		await wait(1)
	w["life"] = 0.0


func _poison_cloud(d: Fighter, n: int) -> void:
	for i in n:
		fx.append({"type": "puff", "p": d.position + Vector2(rng.randf_range(-8, 8), -rng.randf_range(10, 30)),
			"v": Vector2(rng.randf_range(-10, 10), -rng.randf_range(6, 18)), "r": rng.randf_range(2.5, 4.5),
			"col": Color(0.4, 0.85, 0.3), "life": 1.0, "age": 0.0})


## Blowdart hunter's shot: up to the lips, a breath, and a puff.
func _dart_shot(a: Fighter, d: Fighter, outcome: String) -> void:
	a.set_pose("aim", {"draw": 0.0})
	await wait(10)
	a.set_pose("aim")
	await wait(4)
	if outcome == "miss":
		_dodge(d, _away(a, d))
	await _dart_fly(a, d, 460.0, false)
	if outcome != "miss":
		impact(a, d, false)
	await wait(12)
	a.set_pose("ready")
	await wait(6)


## Blowdart hunter far critical: SILENT DEATH. The dart is dipped in a gourd
## of frog poison, still dripping; a long, still breath, then one puff. The
## dart takes the foe in the neck and the poison blooms in a green cloud.
func anim_silent_death(a: Fighter, d: Fighter) -> void:
	a.set_pose("ready", {"draw": 0.0, "nock": false})
	await wait(6)
	for i in 6:
		fx.append({"type": "spark", "p": a.position + Vector2(a.facing * 8, -18), "v": Vector2(0, rng.randf_range(10, 30)),
			"col": Color(0.55, 1.0, 0.35), "life": 0.8, "age": 0.0})
		await wait(2)
	sfx("water", 1.6, -6.0)
	a.set_pose("aim")
	_text_pop("SHHH.", Vector2(clampf(a.position.x - 14.0, 4.0, W - 50.0), a.position.y - 56.0), Color(0.7, 1.0, 0.6))
	a.glint = 1.0
	await wait(30)
	await _dart_fly(a, d, 620.0, true)
	impact(a, d, true)
	_poison_cloud(d, 10)
	for k in 3:
		d.set_pose("hurt", {"lean": -10 + k * 8, "crouch": 3 + k * 2})
		_poison_cloud(d, 3)
		await wait(8)
	a.set_pose("ready")
	a.stance = "neutral"
	await wait(8)
	await _tween_dim(0.0, 12)


## Blowdart hunter close critical: THORN VOLLEY. Three darts in three quick
## breaths, then a last deep one that blows the gourd's dust after the dart
## in a choking green cloud.
func anim_thorn_volley(a: Fighter, d: Fighter) -> void:
	a.set_pose("aim")
	await wait(6)
	for k in 3:
		a.set_pose("aim", {"lean": 3})
		await _dart_fly(a, d, 560.0, false)
		_light_hit(a, d)
		d.set_pose("hurt", {"lean": -6 - k * 4})
		a.set_pose("aim", {"lean": -2})
		await wait(4)
	a.set_pose("aim", {"lean": -6})
	a.glint = 1.0
	_text_pop("HHH...", Vector2(clampf(a.position.x - 16.0, 4.0, W - 50.0), a.position.y - 56.0), Color(0.7, 1.0, 0.6))
	await wait(16)
	a.set_pose("aim", {"lean": 6})
	for i in 8:
		fx.append({"type": "puff", "p": a.position + Vector2(a.facing * (26 + i * 6), -27), "v": Vector2(a.facing * 60, rng.randf_range(-6, 6)),
			"r": 2.5 + i * 0.2, "col": Color(0.4, 0.85, 0.3), "life": 1.0, "age": 0.0})
	await _dart_fly(a, d, 640.0, true)
	impact(a, d, true)
	_poison_cloud(d, 12)
	await wait(24)
	a.set_pose("ready")
	a.stance = "neutral"
	await wait(6)
	await _tween_dim(0.0, 12)


## One galloping pass through the foe from where a stands to end_x, the
## kilij cutting as the horse goes by.
func _gallop_pass(a: Fighter, d: Fighter, end_x: float, heavy: bool) -> void:
	var dir := a.facing
	var cut := false
	a.trail = true
	var k := 0
	while absf(end_x - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, end_x, 8.0)
		var past := (a.position.x - d.position.x) * dir > -14.0
		a.set_pose("through" if past else "windup", {"gallop": true, "echo": 2 if past else 0})
		if past and not cut:
			cut = true
			_arc(a, -120, 80, 28, Color(1.0, 0.9, 0.6))
			if heavy:
				impact(a, d, true)
			else:
				_light_hit(a, d)
				d.set_pose("hurt", {"lean": -12})
		if k % 3 == 0:
			_dust(a.position - Vector2(dir * 10, 0))
		k += 1
		await wait(1)
	a.trail = false


## Mamluk far critical: FURUSIYYA. Horsemanship: a charge across the field
## with a cut in passing, a tight wheel beyond, and a second pass back
## through the reeling foe with a cut that lands for real.
func anim_furusiyya(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var x0 := a.position.x
	await _crit_charge(a)
	a.set_pose("crit_ready", {"rear": -20.0})
	_text_pop("FOR THE SULTAN!", Vector2(clampf(a.position.x - 40.0, 4.0, W - 110.0), a.position.y - 70.0), Color(1.0, 0.85, 0.45))
	await wait(16)
	await _gallop_pass(a, d, clampf(d.position.x + dir * 44.0, 30.0, W - 30.0), false)
	a.set_pose("ready", {"rear": -16.0})
	await wait(6)
	a.facing = -dir
	a.set_pose("windup", {"rear": -10.0})
	a.glint = 1.0
	await wait(8)
	await _gallop_pass(a, d, clampf(lerpf(x0, d.position.x, 0.4), 30.0, W - 30.0), true)
	shake = 7.0
	await wait(10)
	a.facing = dir
	a.set_pose("ready")
	a.stance = "neutral"
	await wait(8)
	await _tween_dim(0.0, 12)


## Mamluk close critical: STEEL WHIRLWIND. The horse rears and turns under
## him as the kilij goes round, cut after cut from the saddle, and the last
## comes down from on high as the forehooves land.
func anim_steel_whirlwind(a: Fighter, d: Fighter) -> void:
	await _crit_charge(a)
	var cuts := [["slash", -110.0, 75.0], ["slash_up", 80.0, -90.0], ["slash", -100.0, 80.0]]
	for k in cuts.size():
		a.set_pose("windup" if k != 1 else "lowwind", {"rear": -8.0 - k * 4.0})
		await wait(4)
		a.set_pose(String(cuts[k][0]), {"echo": 2, "rear": -4.0})
		_arc(a, float(cuts[k][1]), float(cuts[k][2]), 26, Color(1.0, 0.9, 0.6))
		_light_hit(a, d)
		sfx("swing", 1.1 + k * 0.1)
		d.set_pose("hurt", {"lean": -8 - k * 5})
		await wait(5)
	a.set_pose("crit_ready", {"rear": -30.0})
	a.glint = 1.0
	await wait(14)
	a.set_pose("slash", {"echo": 3, "rear": 4.0})
	_arc(a, -130, 95, 30, Color(1.0, 0.9, 0.6))
	impact(a, d, true)
	_dust(a.position + Vector2(a.facing * 14, 0))
	shake = 8.0
	await wait(24)
	a.set_pose("ready")
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Muay thai far critical: FLYING KNEE. A sprint, a step up, and they fly
## knee-first into the foe's chin, and on the way down an elbow to the crown.
func anim_flying_knee(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready", {"kick": 0.4, "kang": -30.0})
	await wait(10)
	var launch := d.position.x - dir * (_reach(a, d) + 40.0)
	var k := 0
	while (launch - a.position.x) * dir > 0.5:
		a.position.x = move_toward(a.position.x, launch, 8.0)
		a.set_pose("run" if k % 2 == 0 else "run2")
		k += 1
		await wait(1)
	var x0 := a.position.x
	var x1 := d.position.x - dir * (_reach(a, d) - 4.0)
	for i in 12:
		var f := float(i + 1) / 12.0
		a.position.x = lerpf(x0, x1, f)
		a.position.y = GROUND - sin(f * PI * 0.6) * 22.0
		a.set_pose("jump", {"kick": 0.55, "kang": -45.0, "lean": 20, "arm": -100, "echo": 1})
		if i % 2 == 0:
			_streak_fx(a.position + Vector2(-dir * 6, -14), 18.0)
		await wait(1)
	impact(a, d, true)
	_text_pop("KHAO LOI!", Vector2(clampf(a.position.x - 26.0, 4.0, W - 80.0), a.position.y - 50.0), Color(1.0, 0.85, 0.4))
	_toss_up(d, 8.0, 10)
	await wait(3)
	a.set_pose("slash", {"echo": 2, "arm": -60})
	_light_hit(a, d)
	var y0 := a.position.y
	for i in 6:
		a.position.y = lerpf(y0, GROUND, float(i + 1) / 6.0)
		await wait(1)
	a.position.y = GROUND
	_dust(a.position)
	await wait(18)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Muay thai close critical: THE CLINCH. Both hands locked behind the foe's
## head, the knees come up into the ribs - one, two, three - and the clinch
## breaks with a slashing elbow.
func anim_the_clinch(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.position.x += dir * 6.0
	a.set_pose("thrust", {"arm": -40, "lean": 18})
	d.set_pose("hurt", {"lean": 14, "crouch": 3})
	await wait(8)
	for k in 3:
		a.set_pose("thrust", {"arm": -40, "lean": 12, "kick": 0.6, "kang": -40.0, "echo": 1})
		_light_hit(a, d)
		d.set_pose("hurt", {"lean": 18, "crouch": 4 + k})
		await wait(5)
		a.set_pose("thrust", {"arm": -40, "lean": 18})
		await wait(5)
	a.set_pose("windup", {"arm": -150})
	a.glint = 1.0
	_text_pop("SOK!", Vector2(clampf(a.position.x - 10.0, 4.0, W - 40.0), a.position.y - 58.0), Color(1.0, 0.85, 0.4))
	await wait(12)
	a.set_pose("slash", {"echo": 3, "arm": -20, "lean": 34})
	_arc(a, -100, 40, 14, Color.WHITE)
	impact(a, d, true)
	shake = 7.0
	await wait(12)
	a.position.x -= dir * 6.0
	a.set_pose("ready")
	a.stance = "high"
	await wait(10)
	await _tween_dim(0.0, 12)


## Rajput far critical: SAFFRON CHARGE. A war cry and a run with the dhal
## up, trailing saffron; the shield boss crashes into the foe and the khanda
## comes over the top in one great two-handed cut.
func anim_saffron_charge(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var saffron := Color(1.0, 0.6, 0.12)
	await _crit_charge(a)
	_text_pop("FOR HONOR!", Vector2(clampf(a.position.x - 36.0, 4.0, W - 100.0), a.position.y - 60.0), saffron)
	a.set_pose("crit_ready")
	await wait(16)
	var x1 := d.position.x - dir * (_reach(a, d) - 6.0)
	a.trail = true
	var k := 0
	while absf(x1 - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, x1, 8.0)
		a.set_pose("charge")
		if k % 2 == 0:
			_embers(a.position + Vector2(-dir * 6, -16), 1, 5.0, saffron)
		k += 1
		await wait(1)
	a.trail = false
	sfx("thud", 0.9)
	_light_hit(a, d)
	_knock(d, dir, 6.0)
	d.set_pose("hurt", {"lean": -16})
	await wait(6)
	a.set_pose("windup", {"lean": -12})
	a.glint = 1.0
	await wait(10)
	a.set_pose("slash", {"echo": 3})
	_arc(a, -130, 90, 26, saffron)
	impact(a, d, true)
	_embers(d.position + Vector2(0, -20), 12, 7.0, saffron)
	shake = 8.0
	await wait(24)
	a.set_pose("ready")
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Rajput close critical: KHANDA AND DHAL. The dhal punches the foe off
## balance, the khanda rips up under it, and with the guard broken the
## broad blade comes down full force.
func anim_khanda_and_dhal(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var saffron := Color(1.0, 0.6, 0.12)
	await _crit_charge(a)
	a.set_pose("charge", {"lean": 30})
	a.position.x += dir * 3.0
	sfx("thud", 1.0)
	_light_hit(a, d)
	d.set_pose("hurt", {"lean": -14})
	await wait(7)
	a.position.x -= dir * 3.0
	a.set_pose("lowwind")
	await wait(4)
	a.set_pose("slash_up", {"echo": 2})
	_arc(a, 80, -90, 22, saffron)
	_light_hit(a, d)
	d.set_pose("hurt", {"lean": -20})
	await wait(6)
	a.set_pose("crit_ready", {"arm": -110, "sword": -100})
	a.glint = 1.0
	_text_pop("JAI!", Vector2(clampf(a.position.x - 8.0, 4.0, W - 40.0), a.position.y - 60.0), saffron)
	await wait(14)
	a.set_pose("slash", {"echo": 3, "lean": 36})
	_arc(a, -135, 95, 27, saffron)
	impact(a, d, true)
	_embers(d.position + Vector2(0, -20), 10, 7.0, saffron)
	shake = 8.0
	await wait(24)
	a.set_pose("ready")
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Hashashin Silencer: the screen darkens, he is gone in a puff of smoke,
## and a heartbeat later he drops out of the sky onto the foe, the jambiya
## first. One blow; nothing more is needed.
func anim_hashashin_silencer(a: Fighter, d: Fighter) -> void:
	var away := _away(a, d)
	await _tween_dim(0.9, 16)
	a.glint = 1.0
	await wait(8)
	_smoke_puff(a.position + Vector2(0, -14), 8)
	sfx("wind", 0.7)
	a.alpha = 0.0
	await wait(30)
	var lx := clampf(d.position.x - away * 6.0, 20.0, W - 20.0)
	a.position = Vector2(lx, GROUND - 110.0)
	a.facing = away
	a.alpha = 1.0
	a.set_pose("jump", {"sword": -100, "arm": -100})
	for i in 10:
		a.position.y = lerpf(GROUND - 110.0, GROUND - 12.0, float(i + 1) / 10.0)
		if i > 4:
			a.set_pose("plunge", {"echo": 2})
		await wait(1)
	a.position.y = GROUND
	a.set_pose("crouch_low")
	impact(a, d, true)
	d.shown_hp = d.hp  # no countdown: the bar simply empties
	flash = 1.0
	_dust(a.position)
	await wait(30)
	a.position.x = clampf(d.position.x - away * 30.0, 20.0, W - 20.0)
	_smoke_puff(a.position + Vector2(0, -14), 4)
	a.set_pose("ready")
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Hashashin far critical: VEIL OF SMOKE. A clay smoke bomb bursts at the
## foe's feet; he walks into the cloud, three cuts flash inside it, and he
## steps out the far side, the last cut landing as he sheathes.
func anim_veil_of_smoke(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("windup")
	await wait(6)
	a.set_pose("slash")
	sfx("throw")
	await _stone_fly(a.position + Vector2(dir * 10, -26), d.position + Vector2(0, -4), 8.0, 14.0, false, 1.8)
	sfx("boom", 1.6, -6.0)
	for i in 3:
		_smoke_puff(d.position + Vector2(0, -16), 8)
		await wait(3)
	a.trail = true
	a.set_pose("crit_dash")
	var x1 := d.position.x - dir * 6.0
	while absf(x1 - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, x1, 9.0)
		await wait(1)
	a.trail = false
	a.alpha = 0.25
	for k in 3:
		fx.append({"type": "cut", "p": d.position + Vector2(rng.randf_range(-5, 5), -12 - k * 6), "life": 1.0, "age": 0.0})
		_light_hit(a, d)
		_smoke_puff(d.position + Vector2(0, -16), 2)
		await wait(6)
	a.alpha = 1.0
	a.position.x = clampf(d.position.x + dir * 30.0, 20.0, W - 20.0)
	a.set_pose("through", {"echo": 2})
	_smoke_puff(a.position + Vector2(-dir * 8, -14), 3)
	await wait(18)
	fx.append({"type": "cut", "p": d.position + Vector2(0, -18), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	await wait(18)
	a.facing = -dir
	a.set_pose("ready")
	a.stance = "low"
	await wait(8)
	await _tween_dim(0.0, 12)


## Hashashin close critical: WHISPERED DEATH. "BE STILL." He slips inside
## the foe's guard, the jambiya darts in and out faster than the eye can
## follow, and a last backhand draw across finishes it.
func anim_whispered_death(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	_text_pop("BE STILL.", Vector2(clampf(a.position.x - 26.0, 4.0, W - 80.0), a.position.y - 58.0), Color(0.95, 0.4, 0.4))
	a.trail = true
	a.position.x += dir * 6.0
	a.set_pose("crouch_low")
	await wait(14)
	a.trail = false
	for k in 6:
		a.set_pose("thrust" if k % 2 == 0 else "flick", {"echo": 2, "arm": -10.0 + (k % 3) * 10.0})
		_streak_fx(a.position + Vector2(dir * 14, -18 - (k % 3) * 3), 10.0)
		_light_hit(a, d)
		d.set_pose("hurt", {"lean": -6 - k * 2})
		await wait(3)
	a.set_pose("windup", {"lean": -10})
	a.glint = 1.0
	await wait(10)
	a.set_pose("slash", {"echo": 3})
	fx.append({"type": "cut", "p": d.position + Vector2(0, -18), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	await wait(22)
	a.position.x -= dir * 6.0
	a.set_pose("ready")
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Vampire hunter far critical: SILVER LASH. The whip cracks out the full
## width of the field and coils round the foe; he hauls them in hand over
## hand, and meets them with a stake to the heart.
func anim_silver_lash(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("windup")
	await wait(8)
	var aim := _aim_pt(a, d)
	for i in 6:
		var f := float(i + 1) / 6.0
		a.set_pose("slash", {"aim": aim, "lash": f, "fling": 1.0})
		await wait(1)
	sfx("whip", 1.0)
	_text_pop("GOT YOU!", Vector2(clampf(a.position.x - 22.0, 4.0, W - 70.0), a.position.y - 58.0), Color(0.85, 0.9, 1.0))
	a.set_pose("slash", {"wrap": aim})
	d.set_pose("hurt", {"lean": 10})
	_sparks(d.position + Vector2(0, -18), -dir, 6)
	await wait(12)
	var dx := d.position.x
	var x1 := a.position.x + dir * 22.0
	var k := 0
	while absf(x1 - d.position.x) > 0.5:
		d.position.x = move_toward(d.position.x, x1, 6.0)
		a.set_pose("windup", {"wrap": _aim_pt(a, d), "lean": -14})
		d.set_pose("hurt", {"lean": 16})
		if k % 3 == 0:
			_dust(d.position)
		k += 1
		await wait(1)
	a.set_pose("thrust", {"stake": true, "echo": 2, "lean": 30})
	a.glint = 1.0
	impact(a, d, true)
	_holy_sparks(d.position + Vector2(0, -18), 14)
	shake = 8.0
	await wait(16)
	for i in 10:
		d.position.x = lerpf(x1, dx, float(i + 1) / 10.0)
		await wait(1)
	await wait(10)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Vampire hunter close critical: DAYBREAK. "BEGONE!" The silver cross is
## thrust out and blazes like the rising sun; the foe reels from the light,
## two cracks of the whip, and the stake goes home.
func anim_daybreak(a: Fighter, d: Fighter) -> void:
	await _crit_charge(a)
	a.set_pose("ready", {"cross": true, "lean": 6})
	_text_pop("BEGONE!", Vector2(clampf(a.position.x - 20.0, 4.0, W - 70.0), a.position.y - 60.0), Color(1.0, 0.95, 0.7))
	sfx("shine")
	await wait(8)
	for i in 3:
		flash = 0.6
		_holy_sparks(a.position + Vector2(a.facing * 10, -24), 10)
		await wait(5)
	_light_hit(a, d)
	d.set_pose("hurt", {"lean": -18})
	await wait(10)
	var aim := _aim_pt(a, d)
	for k in 2:
		a.set_pose("windup")
		await wait(4)
		a.set_pose("slash", {"aim": aim, "lash": 1.0, "fling": 1.0, "crack": true})
		sfx("whip", 1.1 + k * 0.1)
		_light_hit(a, d)
		await wait(6)
	a.set_pose("thrust_wind", {"stake": true})
	a.glint = 1.0
	await wait(12)
	a.position.x += a.facing * 4.0
	a.set_pose("thrust", {"stake": true, "echo": 3, "lean": 32})
	impact(a, d, true)
	_holy_sparks(d.position + Vector2(0, -18), 16)
	shake = 8.0
	await wait(24)
	a.position.x -= a.facing * 4.0
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Lionman far critical: KING OF BEASTS. A roar that shakes the field and
## cows the foe; he comes bounding across, pounces, rakes them with his
## claws and closes his jaws on them.
func anim_king_of_beasts(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready", {"jaw": 1.0})
	sfx("roar")
	for i in 3:
		fx.append({"type": "roar", "p": a.position + Vector2(dir * 16, -34), "facing": dir, "life": 1.0, "age": 0.0})
		shake = 4.0
		await wait(5)
	_text_pop("ROAAAR!", Vector2(clampf(a.position.x - 22.0, 4.0, W - 70.0), a.position.y - 62.0), Color(1.0, 0.8, 0.35))
	d.set_pose("hurt", {"crouch": 4})
	await wait(14)
	var launch := d.position.x - dir * (_reach(a, d) + 34.0)
	a.trail = true
	var k := 0
	while (launch - a.position.x) * dir > 0.5:
		a.position.x = move_toward(a.position.x, launch, 9.0)
		a.set_pose("charge", {"lean": 64 if k % 4 < 2 else 52, "crouch": 7})
		if k % 3 == 0:
			_dust(a.position)
		k += 1
		await wait(1)
	var x0 := a.position.x
	var x1 := d.position.x - dir * (_reach(a, d) - 6.0)
	for i in 10:
		var f := float(i + 1) / 10.0
		a.position.x = lerpf(x0, x1, f)
		a.position.y = GROUND - sin(f * PI) * 18.0
		a.set_pose("jump", {"jaw": 1.0, "arm": -60, "echo": 1})
		await wait(1)
	a.position.y = GROUND
	a.trail = false
	a.set_pose("slash", {"jaw": 0.6})
	_arc(a, -80, 60, 16, Color(1, 0.95, 0.85))
	_light_hit(a, d)
	await wait(6)
	a.set_pose("thrust", {"jaw": 1.0})
	await wait(6)
	a.set_pose("thrust", {"jaw": 0.0, "echo": 2})
	_bite_fx(d)
	impact(a, d, true)
	shake = 8.0
	await wait(24)
	a.set_pose("ready")
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Lionman close critical: SAVAGE MAUL. Claws, forehand and backhand, then
## he seizes the foe in his jaws and shakes them like prey.
func anim_savage_maul(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var swipes := [["slash", -100.0, 60.0], ["slash_up", 70.0, -80.0]]
	for k in swipes.size():
		a.set_pose("windup" if k == 0 else "lowwind")
		await wait(5)
		a.set_pose(String(swipes[k][0]), {"echo": 2})
		_arc(a, float(swipes[k][1]), float(swipes[k][2]), 16, Color(1, 0.95, 0.85))
		_light_hit(a, d)
		d.set_pose("hurt", {"lean": -10 - k * 6})
		await wait(6)
	a.set_pose("thrust", {"jaw": 1.0})
	a.glint = 1.0
	await wait(8)
	a.position.x += dir * 4.0
	a.set_pose("thrust", {"jaw": 0.0})
	_bite_fx(d)
	sfx("roar", 1.2, -6.0)
	for i in 6:
		var s := 2.0 if i % 2 == 0 else -2.0
		a.position.y = GROUND - absf(s) * 0.5
		d.position.x += s
		d.set_pose("hurt", {"lean": 8 * s})
		if i % 2 == 0:
			_light_hit(a, d)
		await wait(3)
	a.position.y = GROUND
	a.set_pose("slash", {"jaw": 0.3, "echo": 2})
	impact(a, d, true)
	shake = 8.0
	await wait(24)
	a.position.x -= dir * 4.0
	a.set_pose("ready")
	a.stance = "low"
	await _tween_dim(0.0, 12)


func _leaves(p: Vector2, n: int) -> void:
	for i in n:
		var c: Color = [Color("#4a9a3a"), Color("#7ab048"), Color("#2e6a2a"), Color("#c8d060")][rng.randi_range(0, 3)]
		fx.append({"type": "spark", "p": p + Vector2(rng.randf_range(-8, 8), rng.randf_range(-10, 6)),
			"v": Vector2(rng.randf_range(-60, 60), -rng.randf_range(10, 70)), "col": c, "life": 1.0, "age": 0.0})


## Treant far critical: ROOT SNARE. It stamps, and roots burst out of the
## ground round the foe and close on them, squeezing; the treant lumbers
## over and brings both gnarled fists down like a falling bough.
func anim_root_snare(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready")
	await wait(6)
	a.set_pose("slash", {"crouch": 7})
	sfx("thud", 0.7)
	shake = 5.0
	_dust(a.position)
	await wait(8)
	var roots := []
	for k in 4:
		var rt := {"type": "root", "x": d.position.x + (k - 1.5) * 7.0, "rise": 0.0, "lean": (1.5 - k) * 0.8, "life": 1.0, "age": 0.0}
		roots.append(rt)
		fx.append(rt)
	for i in 12:
		for k in 4:
			roots[k]["rise"] = clampf((i + 1 - k * 2) / 8.0, 0.0, 1.0)
		if i % 3 == 0:
			_dust(Vector2(d.position.x + rng.randf_range(-12, 12), GROUND))
		await wait(1)
	sfx("click", 0.6)
	for k in 2:
		for r in roots:
			r["lean"] = -float(r["lean"]) * 0.6
		_light_hit(a, d)
		d.set_pose("hurt", {"crouch": 4 + k * 2})
		await wait(10)
	var x1 := d.position.x - dir * (_reach(a, d) - 2.0)
	var k2 := 0
	while absf(x1 - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, x1, 4.0)
		a.set_pose("run" if (k2 / 4) % 2 == 0 else "run2")
		if k2 % 8 == 0:
			sfx("thud", 0.6, -6.0)
			shake = maxf(shake, 2.0)
		k2 += 1
		await wait(1)
	a.set_pose("windup", {"arm": 170, "lean": -14})
	a.glint = 1.0
	await wait(14)
	a.set_pose("thrust", {"echo": 3, "lean": 40, "crouch": 6})
	impact(a, d, true)
	_leaves(d.position + Vector2(0, -24), 12)
	_dust(d.position)
	shake = 9.0
	await wait(16)
	for i in 8:
		for r in roots:
			r["rise"] = 1.0 - float(i + 1) / 8.0
		await wait(1)
	for r in roots:
		r["life"] = 0.0
	await wait(8)
	a.set_pose("ready")
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Treant close critical: TIMBER. It creaks back to its full height, roots
## tearing loose, and topples onto the foe like a felled oak, leaves
## everywhere; then it hauls itself upright again.
func anim_timber(a: Fighter, d: Fighter) -> void:
	await _crit_charge(a)
	_text_pop("TIMBER!", Vector2(clampf(a.position.x - 20.0, 4.0, W - 70.0), a.position.y - 76.0), Color(0.85, 1.0, 0.5))
	for i in 16:
		a.set_pose("crit_ready", {"rot": -float(i) * 0.8, "arm": -100})
		if i % 5 == 0:
			sfx("click", 0.5 + i * 0.02)
			_dust(a.position + Vector2(rng.randf_range(-6, 6), 0))
		await wait(1)
	a.glint = 1.0
	await wait(10)
	for i in 8:
		var f := float(i + 1) / 8.0
		a.set_pose("thrust", {"rot": lerpf(-12.0, 58.0, f * f), "arm": -10, "lean": 20, "echo": 2 if f > 0.5 else 0})
		await wait(1)
	impact(a, d, true)
	sfx("thud", 0.5)
	_leaves(d.position + Vector2(0, -20), 18)
	_dust(d.position)
	_dust(a.position + Vector2(a.facing * 20, 0))
	d.set_pose("hurt", {"crouch": 9})
	shake = 10.0
	await wait(22)
	for i in 12:
		var f := float(i + 1) / 12.0
		a.set_pose("ready", {"rot": lerpf(58.0, 0.0, f)})
		await wait(1)
	a.set_pose("ready")
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Where the hydra's head k has its jaws (it is posed for a frame to find out).
func _hydra_mouth(a: Fighter, k: int, extra: Dictionary) -> Vector2:
	var e := extra.duplicate()
	e["hk"] = k
	a.set_pose("ready", e)
	await wait(1)
	return _fist_pt(a)


## Hydra far critical: MANY-HEADED STRIKE. Its coils carry it across the
## field and the three heads strike one after another - left, right - and
## the last, the great middle head, sinks its fangs in deep.
func anim_many_headed_strike(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready", {"howl": 1.0})
	sfx("roar", 0.8)
	for i in 2:
		fx.append({"type": "roar", "p": a.position + Vector2(dir * 16, -62), "facing": dir, "life": 1.0, "age": 0.0})
		await wait(6)
	var x1 := d.position.x - dir * (_reach(a, d) - 2.0)
	a.trail = true
	while absf(x1 - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, x1, 8.0)
		a.set_pose("crit_dash")
		await wait(1)
	a.trail = false
	for k in [2, 1]:
		a.set_pose("thrust_wind", {"hk": k})
		await wait(5)
		a.set_pose("thrust", {"hk": k, "lunge": 10, "maw": 1.0})
		_bite_fx(d)
		_light_hit(a, d)
		d.set_pose("hurt", {"lean": -10})
		await wait(6)
	a.set_pose("crit_ready", {"hk": 0})
	a.glint = 1.0
	await wait(10)
	a.set_pose("slash", {"hk": 0, "lunge": 13, "maw": 1.0, "dip": 0.4})
	_bite_fx(d)
	_venom_burst(d.position + Vector2(-dir * 3, -20), 14)
	impact(a, d, true)
	await wait(24)
	a.set_pose("ready")
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Hydra close critical: VENOM TORRENT. The three heads rear up together
## and spew venom over the foe in turn, then all three bite at once.
func anim_venom_torrent(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	for k in 3:
		var mouth: Vector2 = await _hydra_mouth(a, k, {"rise": 0.6, "maw": 1.0, "howl": 0.3})
		sfx("water", 1.2 + k * 0.1, -4.0)
		for i in 10:
			var tgt := d.position + Vector2(rng.randf_range(-4, 4), -rng.randf_range(12, 28))
			fx.append({"type": "puff", "p": mouth.lerp(tgt, float(i) / 10.0), "v": (tgt - mouth).normalized() * 30.0,
				"r": 2.0 + i * 0.15, "col": Color(0.45, 0.9, 0.3), "life": 1.0, "age": 0.0})
			if i % 3 == 0:
				await wait(1)
		_light_hit(a, d)
		d.set_pose("hurt", {"lean": -8 - k * 4})
		await wait(6)
	a.set_pose("crit_ready")
	a.glint = 1.0
	await wait(10)
	a.set_pose("slash", {"lunge": 12, "maw": 1.0})
	_bite_fx(d)
	_bite_fx(d)
	_venom_burst(d.position + Vector2(-dir * 3, -20), 18)
	impact(a, d, true)
	await wait(24)
	a.set_pose("ready")
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Zombie far critical: THE HUNGRY DEAD. A long groan; rotting hands claw up
## out of the ground and hold the foe fast while the zombie shambles over,
## arms out, and sinks its teeth in.
func anim_hungry_dead(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready", {"jaw": 1.0})
	_text_pop("UUURGH...", Vector2(clampf(a.position.x - 26.0, 4.0, W - 80.0), a.position.y - 60.0), Color(0.7, 0.9, 0.6))
	await wait(16)
	var hands := []
	for k in 4:
		var hb := {"type": "bonehand", "p": Vector2(d.position.x + (k - 1.5) * 6.0, GROUND), "rise": 0.0, "grip": 0.0,
			"lean": (1.5 - k) * 1.2, "col": a.pal["skin"], "life": 1.0, "age": 0.0}
		hands.append(hb)
		fx.append(hb)
	for i in 12:
		for k in 4:
			hands[k]["rise"] = clampf((i + 1 - k) / 8.0, 0.0, 1.0)
		if i % 3 == 0:
			_dust(Vector2(d.position.x + rng.randf_range(-10, 10), GROUND))
		await wait(1)
	for i in 6:
		for k in 4:
			hands[k]["grip"] = (i + 1) / 6.0
		await wait(1)
	d.set_pose("hurt", {"crouch": 4})
	var x1 := d.position.x - dir * (_reach(a, d) - 2.0)
	var k2 := 0
	while absf(x1 - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, x1, 3.0 if (k2 / 5) % 2 == 0 else 1.0)
		a.set_pose("run" if (k2 / 5) % 2 == 0 else "ready", {"lean": 20 + (k2 % 10), "arm": -10, "jaw": 0.6})
		k2 += 1
		await wait(1)
	a.set_pose("thrust", {"arm": -20, "lean": 30, "jaw": 1.0})
	await wait(8)
	a.set_pose("thrust", {"arm": -20, "lean": 38, "jaw": 0.1, "echo": 1})
	_bite_fx(d)
	_embers(d.position + Vector2(0, -22), 8, 5.0, Color(0.8, 0.1, 0.15))
	impact(a, d, true)
	await wait(18)
	for i in 8:
		for k in 4:
			hands[k]["rise"] = 1.0 - (i + 1) / 8.0
		await wait(1)
	for hb in hands:
		hb["life"] = 0.0
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Zombie close critical: BRAINS. It seizes the foe with both cold hands,
## drags them close, and bites, and bites again.
func anim_brains(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.position.x += dir * 5.0
	a.set_pose("thrust", {"arm": -20, "lean": 24, "jaw": 0.8})
	d.set_pose("hurt", {"lean": 14})
	_text_pop("BRAINS!", Vector2(clampf(a.position.x - 20.0, 4.0, W - 70.0), a.position.y - 60.0), Color(0.7, 0.9, 0.6))
	for i in 12:
		d.position.x += (1.0 if i % 2 == 0 else -1.0) * 1.5
		await wait(2)
	for k in 2:
		a.set_pose("thrust", {"arm": -20, "lean": 20, "jaw": 1.0})
		await wait(6)
		a.set_pose("thrust", {"arm": -20, "lean": 36, "jaw": 0.0, "echo": 1})
		_bite_fx(d)
		_embers(d.position + Vector2(0, -22), 6 + k * 6, 5.0, Color(0.8, 0.1, 0.15))
		if k == 0:
			_light_hit(a, d)
		else:
			impact(a, d, true)
		await wait(10)
	await wait(12)
	a.position.x -= dir * 5.0
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Wyvern far critical: STINGER DIVE. It springs up and beats into the air,
## wheels high over the field and drops on the foe tail-first, driving the
## barbed stinger home; venom bursts from the wound.
func anim_stinger_dive(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready", {"wing": 1.0})
	sfx("roar", 1.4, -3.0)
	await wait(10)
	var x0 := a.position.x
	var y0 := a.position.y
	a.trail = true
	for i in 16:
		var f := float(i + 1) / 16.0
		a.position.y = y0 - f * 46.0
		a.position.x = lerpf(x0, lerpf(x0, d.position.x, 0.5), f)
		a.set_pose("jump", {"fly": true})
		if i % 5 == 0:
			sfx("wind", 1.3, -6.0)
		await wait(1)
	a.set_pose("jump", {"fly": true, "sting": 1.0})
	a.glint = 1.0
	await wait(10)
	var x1 := d.position.x - dir * (_reach(a, d) * 0.7)
	var xs := a.position.x
	var ys := a.position.y
	for i in 8:
		var f := float(i + 1) / 8.0
		a.position.x = lerpf(xs, x1, f)
		a.position.y = lerpf(ys, y0 - 8.0, f * f)
		a.set_pose("plunge", {"wing": 1.0, "sting": 1.0, "lunge": 6})
		await wait(1)
	impact(a, d, true)
	_venom_burst(d.position + Vector2(-dir * 3, -24), 16)
	shake = 8.0
	await wait(10)
	for i in 6:
		a.position.y = lerpf(y0 - 8.0, y0, float(i + 1) / 6.0)
		await wait(1)
	a.position.y = y0
	a.trail = false
	_dust(a.position)
	a.set_pose("ready")
	await wait(14)
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Wyvern close critical: VENOM LASH. The tail whips up over its back and
## the stinger stabs down at the foe, twice, and then the jaws close on them.
func anim_venom_lash(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	for k in 2:
		a.set_pose("windup", {"sting": 0.4, "wing": 0.8})
		await wait(6)
		a.set_pose("slash", {"sting": 1.0, "lunge": 6, "maw": 0.4})
		_light_hit(a, d)
		_venom_burst(d.position + Vector2(-dir * 3, -24), 5)
		d.set_pose("hurt", {"lean": -8 - k * 6})
		await wait(7)
	a.set_pose("crit_ready", {"wing": 1.0, "maw": 1.0})
	a.glint = 1.0
	sfx("roar", 1.2, -3.0)
	await wait(12)
	a.set_pose("slash", {"lunge": 10, "maw": 1.0, "dip": 0.4})
	await wait(3)
	a.set_pose("slash", {"lunge": 10, "maw": 0.0, "dip": 0.4})
	_bite_fx(d)
	_venom_burst(d.position + Vector2(-dir * 3, -22), 14)
	impact(a, d, true)
	await wait(24)
	a.set_pose("ready")
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Goblin tower far critical: TOWER TOPPLE. "CHAAARGE!" - the bottom goblin
## runs flat out with the top one's spear levelled, trips at the last
## moment, and the whole tower topples spear-first onto the foe.
func anim_tower_topple(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	_text_pop("CHAAARGE!", Vector2(clampf(a.position.x - 26.0, 4.0, W - 80.0), a.position.y - 62.0), Color(0.75, 1.0, 0.4))
	a.set_pose("charge")
	await wait(12)
	var x1 := d.position.x - dir * (_reach(a, d) + 6.0)
	a.trail = true
	var k := 0
	while absf(x1 - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, x1, 8.0)
		a.set_pose("charge", {"gallop": true})
		if k % 3 == 0:
			_dust(a.position)
		k += 1
		await wait(1)
	a.trail = false
	_text_pop("WHOOPS", Vector2(clampf(a.position.x - 16.0, 4.0, W - 60.0), a.position.y - 50.0), Color(1, 1, 1))
	for i in 9:
		var f := float(i + 1) / 9.0
		a.position.x += dir * 1.5
		a.set_pose("thrust", {"rot": f * f * 70.0, "maw": 1.0, "echo": 2 if f > 0.5 else 0})
		await wait(1)
	impact(a, d, true)
	_dust(d.position)
	_dust(a.position + Vector2(dir * 14, 0))
	shake = 8.0
	_text_pop("OOF!", d.position + Vector2(-10, -44), Color(1, 1, 1))
	await wait(20)
	for i in 10:
		var f := float(i + 1) / 10.0
		a.set_pose("ready", {"rot": lerpf(70.0, 0.0, f)})
		await wait(1)
	a.position.x -= dir * 13.5
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Goblin tower close critical: DOUBLE TROUBLE. The bottom goblin bites the
## foe's shin while the top one pokes, pokes, pokes - and then they both
## heave together for one big stab.
func anim_double_trouble(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready", {"maw": 1.0, "lunge": 6})
	await wait(5)
	a.set_pose("ready", {"maw": 0.0, "lunge": 8})
	_bite_fx(d)
	_light_hit(a, d)
	_text_pop("CHOMP", d.position + Vector2(-14, -10), Color(1, 1, 1))
	d.set_pose("hurt", {"crouch": 4})
	await wait(8)
	for k in 3:
		a.set_pose("thrust_wind", {"lunge": 2})
		await wait(3)
		a.set_pose("thrust", {"echo": 1, "lunge": 4})
		_light_hit(a, d)
		await wait(4)
	_text_pop("HEAVE!", Vector2(clampf(a.position.x - 18.0, 4.0, W - 60.0), a.position.y - 62.0), Color(0.75, 1.0, 0.4))
	a.set_pose("thrust_wind", {"lunge": -4, "rot": -10.0})
	a.glint = 1.0
	await wait(14)
	a.set_pose("thrust", {"echo": 3, "lunge": 10, "rot": 10.0})
	_streak_fx(a.position + Vector2(dir * 24, -30), 26.0)
	impact(a, d, true)
	await wait(24)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Urumi far critical: STEEL RIBBONS. She whirls the urumi round her body in
## a singing circle of steel, and lets it fly out across the field - once,
## twice, three times - the last lash cutting deep.
func anim_steel_ribbons(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	for i in 24:
		var ang := -90.0 + i * 45.0
		a.set_pose("slash", {"lash": 0.7, "wang": ang, "echo": 1})
		if i % 6 == 0:
			sfx("swing", 1.2 + i * 0.02)
			_arc(a, -120, 60, 22, Color(0.85, 0.9, 1.0))
		if i % 3 == 0:
			_sparks(a.position + Vector2(rng.randf_range(-14, 14), -rng.randf_range(8, 34)), dir, 1)
		await wait(1)
	var aim := _aim_pt(a, d)
	for k in 3:
		a.set_pose("windup" if k % 2 == 0 else "lowwind")
		await wait(4)
		for i in 4:
			var f := float(i + 1) / 4.0
			a.set_pose("slash" if k % 2 == 0 else "slash_up", {"aim": aim, "lash": f, "fling": 1.0, "echo": 1})
			await wait(1)
		a.set_pose("slash" if k % 2 == 0 else "slash_up", {"aim": aim, "lash": 1.0, "fling": 1.0, "crack": true})
		if k < 2:
			_light_hit(a, d)
			d.set_pose("hurt", {"lean": -8 - k * 6})
		else:
			impact(a, d, true)
			_sparks(d.position + Vector2(0, -20), -dir, 10)
		await wait(6)
	await wait(14)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Urumi close critical: SERPENT COIL. The steel coils round the foe like a
## snake; she spins, wrenching it tight, and the ribbons slice as they
## unwind.
func anim_serpent_coil(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("windup")
	await wait(6)
	var aim := _aim_pt(a, d)
	a.set_pose("slash", {"wrap": aim})
	_sparks(d.position + Vector2(0, -18), -dir, 5)
	d.set_pose("hurt", {"lean": 10})
	await wait(10)
	for i in 8:
		a.facing = -a.facing
		a.set_pose("through", {"wrap": _aim_pt(a, d), "echo": 1})
		if i % 2 == 0:
			_light_hit(a, d)
			sfx("swing", 1.4)
		await wait(2)
	a.facing = dir
	a.set_pose("windup", {"wrap": _aim_pt(a, d), "lean": -16})
	a.glint = 1.0
	await wait(12)
	a.set_pose("slash", {"lash": 1.0, "wang": -40.0, "echo": 3})
	impact(a, d, true)
	for i in 3:
		fx.append({"type": "cut", "p": d.position + Vector2(rng.randf_range(-4, 4), -12 - i * 6), "life": 1.0, "age": 0.0})
	_sparks(d.position + Vector2(0, -20), -dir, 12)
	await wait(24)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Mummy far critical: CURSE OF THE TOMB. Sand whirls up round it; linen
## strips lash out across the field and bind the foe fast, and the mummy
## lurches over and brings both fists down.
func anim_curse_of_the_tomb(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready")
	for i in 18:
		fx.append({"type": "puff", "p": a.position + Vector2(rng.randf_range(-14, 14), -rng.randf_range(2, 30)),
			"v": Vector2(rng.randf_range(-30, 30), -rng.randf_range(4, 20)), "r": rng.randf_range(2.0, 3.5),
			"col": Color(0.85, 0.75, 0.5), "life": 1.0, "age": 0.0})
		if i % 6 == 0:
			sfx("wind", 0.8)
		await wait(1)
	var strips := []
	for k in 3:
		var st := {"type": "bandage", "a": a.position + Vector2(dir * 8, -22 + k * 4), "b": d.position + Vector2(0, -26 + k * 8),
			"f": 0.0, "life": 1.0, "age": 0.0}
		strips.append(st)
		fx.append(st)
	for i in 10:
		for st in strips:
			st["f"] = float(i + 1) / 10.0
		await wait(1)
	var rings := []
	for k in 3:
		var rg := {"type": "bandage", "ring": true, "p": d.position + Vector2(0, -10 - k * 7), "rx": 5.0, "life": 1.0, "age": 0.0}
		rings.append(rg)
		fx.append(rg)
		await wait(3)
	_light_hit(a, d)
	d.set_pose("hurt", {"crouch": 3})
	for st in strips:
		st["life"] = 0.0
	var x1 := d.position.x - dir * (_reach(a, d) - 2.0)
	var k2 := 0
	while absf(x1 - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, x1, 3.0 if (k2 / 5) % 2 == 0 else 1.0)
		a.set_pose("run" if (k2 / 5) % 2 == 0 else "ready", {"lean": 20, "arm": -10})
		k2 += 1
		await wait(1)
	a.set_pose("windup", {"arm": 170, "lean": -12})
	a.glint = 1.0
	await wait(12)
	a.set_pose("thrust", {"echo": 3, "lean": 40, "crouch": 6})
	impact(a, d, true)
	_dust(d.position)
	shake = 8.0
	await wait(18)
	for rg in rings:
		rg["life"] = 0.0
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Mummy close critical: SEALED IN LINEN. Its wrappings unwind and wind
## round the foe band by band, squeezing tighter, until it seals them in
## and strikes.
func anim_sealed_in_linen(a: Fighter, d: Fighter) -> void:
	await _crit_charge(a)
	a.set_pose("ready", {"arm": -40})
	var rings := []
	for k in 5:
		var rg := {"type": "bandage", "ring": true, "p": d.position + Vector2(0, -4 - k * 6), "rx": 7.0, "life": 1.0, "age": 0.0}
		rings.append(rg)
		fx.append(rg)
		sfx("wind", 1.4 + k * 0.1, -8.0)
		await wait(4)
	for k in 3:
		for rg in rings:
			rg["rx"] = 7.0 - (k + 1) * 0.6
		_light_hit(a, d)
		d.set_pose("hurt", {"crouch": 2 + k * 2})
		await wait(8)
	_text_pop("SEALED.", Vector2(clampf(a.position.x - 20.0, 4.0, W - 60.0), a.position.y - 60.0), Color(0.4, 0.95, 1.0))
	a.set_pose("windup", {"arm": 170, "lean": -12})
	a.glint = 1.0
	await wait(14)
	a.set_pose("thrust", {"echo": 3, "lean": 40, "crouch": 6})
	impact(a, d, true)
	shake = 8.0
	await wait(18)
	for rg in rings:
		rg["life"] = 0.0
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Onmyoji far critical: FIVE POINT SEAL. Haruaki chants the nine syllables
## while five talismans wheel round him, flings them out to stand at the five
## points round the foe, and the seal between them closes and blazes.
func anim_five_point_seal(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var gc := Color(0.65, 0.85, 1.0)
	a.set_pose("cast_up")
	a.glint = 1.0
	sfx("cast", 1.0)
	_text_pop("RIN PYO TO SHA KAI.", Vector2(clampf(a.position.x - 70, 4, W - 150), a.position.y - 72), gc)
	var c := a.position + Vector2(dir * 6, -34)
	var slips := []
	for i in 5:
		slips.append(_ofuda(c))
	for k in 24:
		var rr := 12.0 * minf(1.0, (k + 1) / 8.0)
		for i in 5:
			var an := -PI / 2.0 + i * TAU / 5.0 + k * 0.14
			slips[i]["p"] = c + Vector2(cos(an), sin(an)) * rr
			slips[i]["rot"] = an
		await wait(1)
	a.set_pose("cast")
	sfx("throw", 1.2)
	var dc := d.position + Vector2(0, -32 if d.mounted else -22)
	var p0s := []
	for o in slips:
		p0s.append(o["p"])
	for k in 14:
		var f := float(k + 1) / 14.0
		var e := 1.0 - (1.0 - f) * (1.0 - f)
		for i in 5:
			var tgt: Vector2 = dc + Vector2.from_angle(-PI / 2.0 + i * TAU / 5.0) * 17.0
			slips[i]["p"] = (p0s[i] as Vector2).lerp(tgt, e) - Vector2(0, sin(f * PI) * 10.0)
			slips[i]["rot"] += 0.5
		await wait(1)
	for o in slips:
		o["rot"] = 0.0
		o["glow"] = 0.15
	_light_hit(a, d)
	d.set_pose("hurt", {"lean": 6})
	sfx("ward", 0.9)
	var sig := {"type": "wardsigil", "p": dc, "r": 4.0, "rot": 0.0, "hold": true, "life": 1.0, "age": 0.0}
	fx.append(sig)
	var seal := {"type": "groundseal", "p": d.position, "r": 2.0, "rot": 0.0, "col": gc, "hold": true, "life": 1.0, "age": 0.0}
	fx.append(seal)
	for k in 16:
		sig["r"] = 4.0 + (k + 1) * 0.8
		seal["r"] = 2.0 + (k + 1) * 0.9
		for o in slips:
			o["glow"] = 0.15 + (k + 1) / 64.0
		await wait(1)
	d.modulate = Color(0.7, 0.85, 1.0)
	_text_pop("SEALED.", Vector2(clampf(d.position.x - 20, 4, W - 60), d.position.y - 70), gc)
	await wait(14)
	flash = 0.5
	sfx("shine", 1.0)
	for i in 16:
		fx.append({"type": "spark", "p": dc, "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(40, 140),
			"col": gc if i % 2 == 0 else Color(1, 1, 1), "life": 1.0, "age": 0.0})
	fx.append({"type": "pillar", "x": d.position.x, "life": 1.0, "age": 0.0})
	impact(a, d, true)
	shake = 7.0
	for o in slips:
		o["life"] = 0.0
	for i in 5:
		fx.append({"type": "confetti", "p": dc + Vector2.from_angle(-PI / 2.0 + i * TAU / 5.0) * 17.0,
			"v": Vector2(rng.randf_range(-20, 20), -rng.randf_range(10, 30)), "spin": rng.randf_range(3.0, 7.0),
			"col": Color(0.98, 0.96, 0.9), "life": 1.0, "age": 0.0})
	sig["hold"] = false
	seal["hold"] = false
	for i in 12:
		d.modulate = Color(0.7, 0.85, 1.0).lerp(Color.WHITE, (i + 1) / 12.0)
		await wait(1)
	await wait(16)
	a.set_pose("ready")
	a.stance = "neutral"


## Onmyoji close critical: SHIKIGAMI. He flicks three talismans into the air;
## they fold themselves into paper birds that dart in and peck at the foe in
## turn, then dive together, glowing, and burst into scraps.
func anim_shikigami(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var gc := Color(0.65, 0.85, 1.0)
	a.set_pose("cast", {"open": true})
	sfx("throw", 1.4)
	_text_pop("SHIKIGAMI. GO.", Vector2(clampf(a.position.x - 50, 4, W - 110), a.position.y - 70), gc)
	var hp := a.position + Vector2(dir * 10, -28)
	var cranes := []
	for i in 3:
		var o := _ofuda(hp)
		var tgt := a.position + Vector2(dir * (2 + i * 6), -48 - (i % 2) * 8)
		for k in 8:
			o["p"] = hp.lerp(tgt, (k + 1) / 8.0)
			o["rot"] += 0.6
			await wait(1)
		o["life"] = 0.0
		for j in 4:
			fx.append({"type": "confetti", "p": tgt, "v": Vector2(rng.randf_range(-24, 24), -rng.randf_range(10, 30)),
				"spin": rng.randf_range(3.0, 7.0), "col": Color(0.98, 0.96, 0.9), "life": 0.6, "age": 0.0})
		var cr := {"type": "papercrane", "p": tgt, "fc": float(dir), "ph": i * 1.3, "glow": 0.0, "life": 1.0, "age": 0.0}
		fx.append(cr)
		cranes.append(cr)
		sfx("wind", 1.6 + i * 0.1, -6.0)
	await wait(8)
	var dc := d.position + Vector2(0, -30 if d.mounted else -22)
	for i in 3:
		var cr: Dictionary = cranes[i]
		var p0: Vector2 = cr["p"]
		for k in 8:
			var f := (k + 1) / 8.0
			cr["p"] = p0.lerp(dc + Vector2(-dir * 2, -4 + i * 4), f) - Vector2(0, sin(f * PI) * 8.0)
			await wait(1)
		_light_hit(a, d)
		d.set_pose("hurt", {"lean": 4 + i * 3, "crouch": i * 2})
		fx.append({"type": "spark", "p": dc, "v": Vector2(dir * 80, -40), "col": gc, "life": 1.0, "age": 0.0})
		var back: Vector2 = dc + Vector2(-dir * (14 + i * 4), -20 - i * 6)
		var p1: Vector2 = cr["p"]
		for k in 6:
			cr["p"] = p1.lerp(back, (k + 1) / 6.0)
			await wait(1)
	a.set_pose("cast_up")
	a.glint = 1.0
	sfx("cast", 1.2)
	for cr in cranes:
		cr["glow"] = 1.0
	await wait(10)
	var ps := []
	for cr in cranes:
		ps.append(cr["p"])
	for k in 7:
		for i in 3:
			cranes[i]["p"] = (ps[i] as Vector2).lerp(dc, (k + 1) / 7.0)
		await wait(1)
	flash = 0.45
	impact(a, d, true)
	shake = 7.0
	for cr in cranes:
		cr["life"] = 0.0
	for i in 18:
		fx.append({"type": "confetti", "p": dc + Vector2(rng.randf_range(-6, 6), rng.randf_range(-6, 6)),
			"v": Vector2(rng.randf_range(-60, 60), -rng.randf_range(20, 70)), "spin": rng.randf_range(3.0, 8.0),
			"col": Color(0.98, 0.96, 0.9) if i % 3 != 0 else Color(0.8, 0.1, 0.12), "life": 1.0, "age": 0.0})
	await wait(30)
	a.set_pose("ready")
	a.stance = "neutral"


## Kobold shaman far critical: CAVE IN. Yipzik raises the crystal and the
## roof of the world answers: dust sifts down, pebbles patter on the foe's
## head, then a boulder drops on them.
func anim_kobold_cave_in(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var cc := Color(1.0, 0.6, 0.25)
	a.set_pose("cast_up")
	a.glint = 1.0
	sfx("charge", 0.8)
	_text_pop("ROCKS FALL.", Vector2(clampf(a.position.x - 40, 4, W - 84), a.position.y - 60), cc)
	shake = 3.0
	for i in 14:
		fx.append({"type": "puff", "p": Vector2(d.position.x + rng.randf_range(-20, 20), rng.randf_range(4, 14)),
			"v": Vector2(rng.randf_range(-4, 4), rng.randf_range(10, 26)), "r": rng.randf_range(2.0, 4.0),
			"col": Color(0.55, 0.5, 0.45), "life": 1.0, "age": 0.0})
	await wait(16)
	var top := d.position.y - (34.0 if d.mounted else 24.0)
	for k in 4:
		var x0 := d.position.x + rng.randf_range(-8, 8)
		_stone_fly(Vector2(x0, -6), Vector2(x0 + rng.randf_range(-3, 3), top), 9.0, 0.0, false, 2.0 + k * 0.4)
		await wait(6)
		_light_hit(a, d)
		_rock_chips(Vector2(x0, top), 4)
		d.set_pose("hurt", {"lean": 4 + k * 2, "crouch": k * 2})
		sfx("thud", 1.4 - k * 0.1, -4.0)
	a.set_pose("cast")
	shake = 5.0
	sfx("thunder", 0.6)
	await wait(10)
	var bx := d.position.x
	await _stone_fly(Vector2(bx, -16), Vector2(bx, top + 2), 8.0, 0.0, false, 7.0)
	flash = 0.35
	sfx("boom", 0.8)
	impact(a, d, true)
	shake = 9.0
	_rock_chips(Vector2(bx, top), 10)
	_dust(d.position)
	for i in 8:
		fx.append({"type": "puff", "p": d.position + Vector2(rng.randf_range(-16, 16), -rng.randf_range(0, 6)),
			"v": Vector2(rng.randf_range(-30, 30), -rng.randf_range(4, 16)), "r": rng.randf_range(3.0, 5.0),
			"col": Color(0.6, 0.55, 0.5), "life": 1.0, "age": 0.0})
	_text_pop("BONK.", Vector2(clampf(d.position.x - 14, 4, W - 50), d.position.y - 74), cc)
	await wait(30)
	a.set_pose("ready")
	a.stance = "neutral"


## Kobold shaman close critical: CANDLE FLARE. He bows his head at the foe
## and the candle stub on his skull roars up into a jet of flame; then the
## crystal on his staff bursts in their face.
func anim_candle_flare(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var fc := Color(1.0, 0.55, 0.15)
	a.set_pose("cast", {"lean": 14, "jaw": 1.0})
	sfx("fire", 1.2)
	_text_pop("HOT HOT HOT.", Vector2(clampf(a.position.x - 40, 4, W - 90), a.position.y - 58), fc)
	var cp := a.position + Vector2(dir * 4.0, -29.0) * Fighter.S * a.size
	var dc := d.position + Vector2(0, -30 if d.mounted else -22)
	for k in 20:
		for j in 2:
			var v := (dc - cp).normalized().rotated(rng.randf_range(-0.18, 0.18)) * rng.randf_range(160, 240)
			fx.append({"type": "spark", "p": cp, "v": v, "col": fc if (k + j) % 3 != 0 else Color(1.0, 0.9, 0.4), "life": 1.0, "age": 0.0})
		if k % 5 == 4:
			_light_hit(a, d)
			d.set_pose("hurt", {"lean": 4 + k / 2})
			_embers(dc, 3, 6.0)
		await wait(1)
	d.modulate = Color(1.0, 0.7, 0.5)
	await wait(6)
	a.set_pose("windup")
	await wait(6)
	a.set_pose("cast", {"open": true})
	a.glint = 1.0
	flash = 0.4
	sfx("boom", 1.2)
	_embers(dc, 14, 10.0)
	for i in 14:
		fx.append({"type": "spark", "p": dc, "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(50, 150),
			"col": fc if i % 2 == 0 else Color(1, 0.9, 0.5), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	shake = 7.0
	for i in 14:
		d.modulate = Color(1.0, 0.7, 0.5).lerp(Color.WHITE, (i + 1) / 14.0)
		await wait(1)
	await wait(16)
	a.set_pose("ready")
	a.stance = "neutral"


## A burst of static: grey and white streaks smeared across the field.
func _static_burst(y0: float, y1: float, n: int) -> void:
	for i in n:
		var y := rng.randf_range(y0, y1)
		if i % 3 == 0:
			_streak_fx(Vector2(rng.randf_range(0, W), y), rng.randf_range(12.0, 40.0))
			continue
		fx.append({"type": "spark", "p": Vector2(rng.randf_range(0, W), y), "v": Vector2(rng.randf_range(-400, 400), 0),
			"col": Color(0.85, 0.85, 0.9) if i % 2 == 0 else Color(0.35, 0.35, 0.4), "life": 0.5, "age": 0.0})


## Faceless far critical: STATIC. The world crackles and it is gone; each
## time the static clears it is standing nearer, never seen to move, until
## it is right there, and the claws come down.
func anim_static(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var x1 := d.position.x - dir * (_reach(a, d) - 2.0)
	var x0 := a.position.x
	for k in 3:
		sfx("eclipse" if k == 0 else "dark", 1.4 + k * 0.2, -4.0)
		_static_burst(a.position.y - 90, a.position.y, 26)
		flash = 0.25
		a.alpha = 0.0
		await wait(8)
		a.position.x = lerpf(x0, x1, (k + 1) / 3.0)
		_static_burst(a.position.y - 90, a.position.y, 14)
		a.alpha = 1.0
		a.set_pose("ready", {"lean": 6 + k * 6, "arm": 30 - k * 20})
		if k < 2:
			d.set_pose("ready", {"lean": -6 - k * 4})
			await wait(18)
	_text_pop("IT IS HERE.", Vector2(clampf(a.position.x - 30, 4, W - 80), a.position.y - 92), Color(0.8, 0.8, 0.9))
	await wait(10)
	a.set_pose("windup", {"arm": 160, "lean": -14})
	await wait(6)
	a.set_pose("thrust", {"echo": 3, "lean": 30, "crouch": 4})
	_claw_fx(a, d, true)
	sfx("crit", 1.0)
	impact(a, d, true)
	shake = 8.0
	await wait(8)
	_claw_fx(a, d, false)
	await wait(22)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Faceless close critical: NO FACE. Two long rakes of the claws, then it
## takes the foe by the throat and lifts them up to its blank face; the
## screen fills with static, and it lets them fall.
func anim_no_face(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("windup", {"arm": 150})
	await wait(6)
	a.set_pose("slash", {"echo": 2})
	_claw_fx(a, d, true)
	_light_hit(a, d)
	d.set_pose("hurt", {"lean": 6})
	await wait(8)
	a.set_pose("slash_up", {"echo": 2})
	_claw_fx(a, d, false)
	_light_hit(a, d)
	d.set_pose("hurt", {"lean": 10, "crouch": 3})
	await wait(10)
	a.set_pose("thrust", {"arm": -40, "lean": 4})
	sfx("dark", 0.7)
	d.reacting = true
	var y0 := d.position.y
	for i in 18:
		d.position.y = y0 - (i + 1) * 1.3
		d.set_pose("hurt", {"lean": -6})
		await wait(1)
	_text_pop("LOOK AT ME.", Vector2(clampf(a.position.x - 30, 4, W - 80), a.position.y - 96), Color(0.8, 0.8, 0.9))
	for k in 3:
		_static_burst(a.position.y - 110, a.position.y, 30)
		sfx("eclipse", 1.6 + k * 0.2, -6.0)
		flash = 0.3
		await wait(10)
	await _tween_dim(0.95, 6)
	await wait(10)
	_static_burst(a.position.y - 110, a.position.y, 40)
	await _tween_dim(0.5, 4)
	a.set_pose("ready", {"arm": 40})
	d.position.y = y0
	d.reacting = false
	impact(a, d, true)
	shake = 8.0
	_dust(d.position)
	await wait(24)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


func _fist_pt(a: Fighter) -> Vector2:
	return a.position + Vector2(a.facing * a._tip.x, a._tip.y) * Fighter.S * a.size


## Snow bursting off a blow: white and ice-blue flecks and a soft cloud.
func _snow_burst(p: Vector2, n: int) -> void:
	for i in n:
		fx.append({"type": "spark", "p": p + Vector2(rng.randf_range(-4, 4), rng.randf_range(-4, 4)),
			"v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(40, 130),
			"col": Color(0.95, 0.98, 1.0) if i % 3 != 0 else Color(0.7, 0.85, 1.0), "life": 1.0, "age": 0.0})


## Snow sifting down over the field between the two fighters.
func _snowfall(a: Fighter, d: Fighter, n: int) -> void:
	var mx := (a.position.x + d.position.x) * 0.5
	for i in n:
		fx.append({"type": "confetti", "p": Vector2(mx + rng.randf_range(-120, 120), GROUND - rng.randf_range(60, 150)),
			"v": Vector2(rng.randf_range(-10, 10), rng.randf_range(4, 18)), "spin": rng.randf_range(2.0, 6.0),
			"col": Color(0.95, 0.98, 1.0), "life": 1.0, "age": 0.0})


## Yeti in melee: a wide haymaker from high, a rising uppercut from low;
## either way snow bursts off the fur on the hit.
func _yeti_strike(a: Fighter, d: Fighter, outcome: String) -> void:
	var dir := a.facing
	if a.stance == "low":
		a.set_pose("thrust_wind", {"crouch": 7})
		if outcome == "miss":
			_dodge(d, _away(a, d))
		await wait(7)
		a.set_pose("flick", {"echo": 2})
		if outcome != "miss":
			impact(a, d, false)
			if a.yeti:
				_snow_burst(d.position + Vector2(-dir * 4, -22), 6)
			elif a.golem:
				_rock_chips(d.position + Vector2(-dir * 4, -22), 6)
			elif a.faceless:
				_claw_fx(a, d, false)
		a.stance = "high"
		await wait(14)
		return
	var windup: int = {"neutral": 9, "dodged": 7, "high": 5}.get(a.stance, 9)
	a.set_pose("windup", {"arm": 150, "lean": -10})
	if outcome == "miss":
		_dodge(d, _away(a, d))
	await wait(windup)
	a.set_pose("thrust", {"echo": 2})
	_streak_fx(a.position + Vector2(dir * 18, -26), 16.0)
	if outcome != "miss":
		impact(a, d, false)
		if a.yeti:
			_snow_burst(d.position + Vector2(-dir * 4, -20), 6)
		elif a.golem:
			_rock_chips(d.position + Vector2(-dir * 4, -20), 6)
		elif a.faceless:
			_claw_fx(a, d, true)
	a.stance = "low"
	await wait(14)


## Yeti at range: he scoops up snow, packs it, and lobs a snowball.
func _snowball_throw(a: Fighter, d: Fighter, outcome: String) -> void:
	var dir := a.facing
	a.set_pose("slash", {"crouch": 8, "lean": 34, "arm": 60})
	_snow_burst(a.position + Vector2(dir * 10, -2), 5)
	await wait(8)
	a.set_pose("thrust_wind")
	await wait(1)
	var sb := {"type": "snowball", "p": _fist_pt(a), "r": 3.0, "spin": 0.0, "life": 1.0, "age": 0.0}
	fx.append(sb)
	await wait(8)
	a.set_pose("thrust", {"echo": 1})
	var p0: Vector2 = sb["p"]
	var p1 := d.position + Vector2(-dir * 3, -20)
	if outcome == "miss":
		_dodge(d, _away(a, d))
		p1 = d.position + Vector2(dir * 14, -2)
	var n := maxi(10, int(absf(p1.x - p0.x) / 8.0))
	for i in n:
		var f := float(i + 1) / n
		sb["p"] = p0.lerp(p1, f) - Vector2(0, sin(f * PI) * 16.0)
		sb["spin"] = f * TAU * dir
		await wait(1)
	sb["life"] = 0.0
	_snow_burst(p1, 12)
	if outcome != "miss":
		impact(a, d, outcome == "crit")
	await wait(14)
	a.set_pose("ready")
	a.stance = "neutral"


## Yeti far critical: a roar that shakes snow out of the sky; he beats his
## chest, tears a boulder of packed snow out of the ground, heaves it
## overhead and hurls it, and it bursts over the foe like an avalanche.
func anim_avalanche(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready", {"arm": -100, "lean": -12})
	_text_pop("ROOOAR!", a.position + Vector2(dir * 4 - 20, -74), Color(0.8, 0.93, 1.0))
	shake = 5.0
	_snowfall(a, d, 30)
	await wait(16)
	# chest beats, snow shaken loose from the fur
	for i in 4:
		a.set_pose("ready", {"arm": 75.0 if i % 2 == 0 else 105.0, "lean": -8})
		shake = 2.0
		_snow_burst(a.position + Vector2(dir * 4, -38), 3)
		await wait(6)
	# both fists into the ground, and up comes a boulder of snow
	a.set_pose("slash", {"crouch": 10, "lean": 40, "arm": 60})
	await wait(1)
	var r := 4.0
	var sb := {"type": "snowball", "p": a.position + Vector2(dir * 12, -4), "r": r, "spin": 0.0, "life": 1.0, "age": 0.0}
	fx.append(sb)
	_snow_burst(a.position + Vector2(dir * 12, -2), 10)
	shake = 3.0
	await wait(8)
	a.set_pose("crit_ready", {"arm": -95, "crouch": 4})
	await wait(1)
	var g0: Vector2 = sb["p"]
	var top := _fist_pt(a)
	for i in 16:
		var f := float(i + 1) / 16.0
		r = lerpf(4.0, 12.0, f)
		sb["r"] = r
		sb["p"] = g0.lerp(top - Vector2(0, r - 2.0), f)
		if i % 4 == 0:
			_snow_burst(sb["p"] + Vector2(rng.randf_range(-r, r), r), 2)
		await wait(1)
	_text_pop("HRRAAGH!", a.position + Vector2(dir * 4 - 22, -90), Color(0.8, 0.93, 1.0))
	await wait(10)
	# the heave
	a.set_pose("thrust_wind", {"lean": -16})
	await wait(1)
	sb["p"] = _fist_pt(a) - Vector2(0, r - 2.0)
	await wait(8)
	a.set_pose("thrust", {"echo": 2, "lean": 30})
	var p0: Vector2 = sb["p"]
	var p1 := d.position + Vector2(-dir * 4, -22)
	var n := maxi(14, int(absf(p1.x - p0.x) / 7.0))
	for i in n:
		var f := float(i + 1) / n
		sb["p"] = p0.lerp(p1, f) - Vector2(0, sin(f * PI) * 24.0)
		sb["spin"] = f * TAU * 1.5 * dir
		await wait(1)
	sb["life"] = 0.0
	impact(a, d, true)
	shake = 9.0
	_snow_burst(p1, 40)
	for i in 5:
		fx.append({"type": "puff", "p": d.position + Vector2(rng.randf_range(-14, 14), -rng.randf_range(4, 30)),
			"v": Vector2(rng.randf_range(-30, 30), -rng.randf_range(5, 20)), "r": 3.5,
			"col": Color(0.94, 0.97, 1.0), "life": 1.0, "age": 0.0})
	_snowfall(a, d, 20)
	await wait(30)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Yeti close critical: he grabs the foe in both fists, hoists them high
## over his head with a roar and slams them down into the snow. Anything too
## big to lift gets both fists brought down on it like a hammer instead.
func anim_abominable_slam(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var hefty := _hefty(d)
	# the lunging grab
	a.set_pose("thrust", {"echo": 1, "arm": -10})
	_light_hit(a, d)
	d.set_pose("hurt")
	await wait(8)
	var d0 := d.position
	if not hefty:
		a.set_pose("crit_ready", {"arm": -95, "lean": -10})
		await wait(1)
		# held flat overhead: the foe's hips (their pivot) just above his fists
		var over := Vector2(a.position.x - dir * 2.0, _fist_pt(a).y - 16.0 - Fighter.PIVOT.y * Fighter.S * d.size)
		for i in 14:
			var f := float(i + 1) / 14.0
			d.position = d0.lerp(over, f) - Vector2(0, sin(f * PI) * 6.0)
			d.set_pose("hurt", {"rot": -90.0 * f})
			await wait(1)
		_text_pop("HRRAAGH!", a.position + Vector2(dir * 4 - 22, -96), Color(0.8, 0.93, 1.0))
		shake = 2.0
		await wait(14)
		# and down
		a.set_pose("slash", {"crouch": 10, "lean": 40, "arm": 40, "echo": 2})
		for i in 6:
			d.position = over.lerp(d0, float(i + 1) / 6.0)
			d.set_pose("hurt", {"rot": -90.0})
			await wait(1)
		d.position = d0
		d.set_pose("hurt")
	else:
		# too big to lift: both fists raised high, brought down like a hammer
		a.set_pose("crit_ready", {"arm": -100, "lean": -14})
		a.glint = 1.0
		_text_pop("HRRAAGH!", a.position + Vector2(dir * 4 - 22, -80), Color(0.8, 0.93, 1.0))
		await wait(16)
		a.set_pose("slash", {"crouch": 10, "lean": 40, "arm": 40, "echo": 2})
		await wait(2)
	impact(a, d, true)
	shake = 9.0
	_snow_burst(d.position + Vector2(0, -4), 30)
	_dust(d.position)
	_dust(d.position + Vector2(-dir * 10, 0))
	_snowfall(a, d, 14)
	await wait(28)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Martial artist far critical: a kiai, a sprint, and a soaring flying kick
## from far out; she lands in a blur of punches and finishes with a palm
## strike that bursts in a ring of ki.
func anim_soaring_kick(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	_text_pop("HYAAH!", a.position + Vector2(-14, -40), Color(1, 0.85, 0.5))
	a.set_pose("crit_ready")
	await wait(10)
	# the sprint
	var launch := d.position.x - dir * (_reach(a, d) + 56.0)
	var k := 0
	while (launch - a.position.x) * dir > 0.5:
		a.position.x = move_toward(a.position.x, launch, 8.0)
		a.set_pose("run" if k % 2 == 0 else "run2")
		k += 1
		await wait(1)
	# the leap and the flying kick
	var x0 := a.position.x
	var x1 := d.position.x - dir * (_reach(a, d) + 2.0)
	for i in 14:
		var f := float(i + 1) / 14.0
		a.position.x = lerpf(x0, x1, f)
		a.position.y = GROUND - sin(f * PI) * 24.0
		if f < 0.35:
			a.set_pose("jump")
		else:
			a.set_pose("slash_up", {"kick": 1.0, "kang": 12.0, "lean": -34, "arm": -110, "echo": 1})
			if i % 2 == 0:
				_streak_fx(a.position + Vector2(-dir * 6, -14), 18.0)
		await wait(1)
	a.position.y = GROUND
	_light_hit(a, d)
	shake = 3.0
	_knock(d, dir, 4.0)
	await wait(3)
	a.set_pose("ready")
	await wait(4)
	# the flurry
	if absf(d.position.x - a.position.x) > _reach(a, d):
		a.position.x = d.position.x - dir * _reach(a, d)
	for i in 12:
		a.set_pose("slash" if i % 2 == 0 else "thrust", {"echo": 3, "arm": -8.0 + (i % 3) * 8.0})
		if i % 2 == 0:
			_sparks(d.position + Vector2(-dir * 5, -20 + rng.randf_range(-5, 5)), dir, 2)
			d.flash = 0.5
			d.set_pose("hurt")
		await wait(1)
	# the palm strike
	a.set_pose("windup", {"crouch": 6})
	a.glint = 1.0
	await wait(8)
	a.set_pose("thrust", {"echo": 3, "crouch": 6, "stance": 14})
	fx.append({"type": "kiring", "p": d.position + Vector2(-dir * 4, -20), "r": 5.0, "life": 1.0, "age": 0.0})
	impact(a, d, true)
	await wait(24)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Martial artist close critical: a blur of punches, a spinning back kick, an
## uppercut that launches the foe into the air, and she leaps after them to
## bring an axe kick down and slam them into the ground.
func anim_rising_storm(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	for i in 10:
		a.set_pose("slash" if i % 2 == 0 else "thrust", {"echo": 3, "arm": -6.0 + (i % 3) * 6.0})
		if i % 2 == 0:
			_sparks(d.position + Vector2(-dir * 5, -20 + rng.randf_range(-5, 5)), dir, 2)
			d.flash = 0.5
			d.set_pose("hurt")
		await wait(1)
	# the spinning back kick
	a.set_pose("ready")
	await wait(2)
	a.facing = -dir
	a.set_pose("ready", {"lean": 6})
	await wait(3)
	a.set_pose("slash_up", {"kick": 1.0, "kang": 176.0, "lean": 24, "arm": 40})
	_light_hit(a, d)
	shake = 3.0
	await wait(8)
	a.facing = dir
	a.set_pose("ready", {"crouch": 7})
	await wait(5)
	# the uppercut, and the foe goes up
	var hefty := _hefty(d)
	a.set_pose("flick", {"echo": 2})
	_light_hit(a, d)
	_text_pop("HAH!", a.position + Vector2(-8, -40), Color(1, 0.85, 0.5))
	if not hefty:
		_toss_up(d, 34.0, 22)
	await wait(4)
	# up after them, the heel raised high...
	var y0 := a.position.y
	for i in 8:
		a.position.y = y0 - sin(float(i + 1) / 8.0 * PI * 0.5) * 30.0
		a.set_pose("jump")
		await wait(1)
	a.set_pose("slash_up", {"kick": 1.0, "kang": -80.0, "lean": -10, "arm": -100})
	a.glint = 1.0
	await wait(4)
	# ...and down
	for i in 6:
		a.position.y = lerpf(y0 - 30.0, y0, float(i + 1) / 6.0)
		a.set_pose("plunge", {"echo": 1})
		await wait(1)
	a.position.y = y0
	if not hefty:
		d.position.y = GROUND
	_dust(d.position)
	_dust(d.position + Vector2(-dir * 10, 0))
	impact(a, d, true)
	await wait(24)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Spray of water flung up from a point.
## Fish rider far critical: the harpoon is hurled on its rope and bites into
## the foe; the rider hauls them in hand over hand while the fish surges
## forward, then drives the harpoon home in a burst of spray.
func anim_tidal_harpoon(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("thrust_wind", {"gallop": true})
	a.glint = 1.0
	await wait(10)
	a.set_pose("thrust", {"noweapon": true, "gallop": true})
	var hand := a.position + Vector2(dir * 10, -50)
	var w := {"type": "harpoon", "f": a, "p": hand, "pal": a.pal, "slack": true, "life": 1.0, "age": 0.0}
	fx.append(w)
	var dy := -30.0 if d.mounted else -22.0
	var n := 8
	for i in n:
		w["p"] = hand.lerp(d.position + Vector2(-dir * 4, dy), float(i + 1) / n)
		await wait(1)
	_light_hit(a, d)
	_splash(d.position + Vector2(-dir * 4, dy), 8)
	w["slack"] = false
	await wait(8)
	# haul them in
	d.reacting = true
	var pull_to := a.position.x + dir * (_reach(a, d) - 6.0)
	var k := 0
	while (d.position.x - pull_to) * dir > 0.5:
		d.position.x = move_toward(d.position.x, pull_to, 6.0)
		w["p"] = d.position + Vector2(-dir * 4, dy)
		a.set_pose("ready", {"noweapon": true, "gallop": true, "arm": 150 if k % 6 < 3 else 120})
		if k % 3 == 0:
			_dust(d.position)
		k += 1
		await wait(1)
	d.reacting = false
	w["life"] = 0.0
	a.set_pose("thrust_wind", {"gallop": true, "echo": 1, "sword": 20})
	await wait(5)
	a.set_pose("thrust", {"gallop": true, "echo": 2, "sword": 24})
	_streak_fx(a.position + Vector2(dir * 34, -26), 50.0)
	impact(a, d, true)
	_splash(d.position + Vector2(-dir * 4, dy), 22)
	shake = 7.0
	await wait(22)
	a.set_pose("ready")
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Fish rider close critical: a whirlpool of spray spins up around the foe,
## three lightning harpoon jabs through it, then the fish wheels round and
## slaps them away with its tail.
func anim_maelstrom(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.trail = true
	var dy := -30.0 if d.mounted else -20.0
	for k in 4:
		fx.append({"type": "arc", "c": d.position + Vector2(0, dy), "facing": dir, "from": -170.0, "to": 170.0,
			"r": 12.0 + k * 4.0, "col": Color(0.45, 0.8, 1.0), "life": 1.0, "age": 0.0})
		_splash(d.position + Vector2(0, -4), 6)
		await wait(4)
	for k in 3:
		a.set_pose("thrust_wind", {"gallop": true, "sword": 16})
		await wait(3)
		a.set_pose("thrust", {"gallop": true, "echo": 2, "sword": 20.0 + (k - 1) * 8.0})
		_streak_fx(a.position + Vector2(dir * 32, -28 + (k - 1) * 5), 34.0)
		_light_hit(a, d)
		_splash(d.position + Vector2(-dir * 4, dy), 5)
		await wait(4)
	# the fish wheels round and its tail slaps the foe away
	a.position.x += dir * 12.0
	a.facing = -dir
	a.set_pose("ready", {"gallop": true})
	await wait(5)
	impact(a, d, true)
	_splash(d.position + Vector2(0, dy), 24)
	shake = 8.0
	await wait(10)
	a.facing = dir
	a.position.x -= dir * 12.0
	a.set_pose("ready")
	await wait(14)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## BONK: the foe sees stars for a moment.
func _bonk(d: Fighter) -> void:
	_text_pop("BONK!", d.position + Vector2(-10, -54 if d.mounted else -46), Color(1, 0.9, 0.3))
	fx.append({"type": "dizzy", "f": d, "dy": -46.0 if d.mounted else -36.0, "life": 1.0, "age": 0.0})


## Flail knight far critical: the flail whirls overhead faster and faster
## as the knight marches in, then comes down like a falling star: the ground
## shakes, the foe bounces, and sees stars.
func anim_iron_comet(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.trail = true
	var ang := -90.0
	for i in 18:
		ang += 20.0 + i * 2.5
		a.set_pose("crit_ready", {"chain": ang, "echo": 2 if i > 8 else 1})
		if i % 6 == 5:
			fx.append({"type": "arc", "c": a.position + Vector2(dir, -44), "facing": dir, "from": -170.0, "to": 170.0,
				"r": 14.0, "col": Color(1, 0.9, 0.7), "life": 1.0, "age": 0.0})
		await wait(1)
	var tx := d.position.x - dir * (_reach(a, d) - 2.0)
	var k := 0
	while absf(tx - a.position.x) > 0.5 or k < 8:
		a.position.x = move_toward(a.position.x, tx, 5.0)
		ang += 55.0
		a.set_pose("crit_ready", {"chain": ang, "echo": 2})
		if k % 4 == 0:
			fx.append({"type": "arc", "c": a.position + Vector2(dir, -44), "facing": dir, "from": -170.0, "to": 170.0,
				"r": 14.0, "col": Color(1, 0.9, 0.7), "life": 1.0, "age": 0.0})
			shake = maxf(shake, 1.5)
		k += 1
		await wait(1)
	a.set_pose("windup", {"chain": -150.0, "echo": 2})
	a.glint = 1.0
	await wait(6)
	a.set_pose("slash", {"echo": 3})
	_arc(a, -140, 80, 30, Color(1, 0.9, 0.7))
	impact(a, d, true)
	shake = 10.0
	flash = 0.6
	for x in [-14.0, 0.0, 14.0]:
		_dust(d.position + Vector2(x, 0))
	_toss_up(d, 14.0, 10)
	_bonk(d)
	await wait(34)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Flail knight close critical: a figure-eight storm of four alternating
## swings, a shove of the shield, then the flail held high overhead and one
## mighty bonk that leaves the foe seeing stars.
func anim_chain_storm(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.trail = true
	for k in 4:
		if k % 2 == 0:
			a.set_pose("windup")
			await wait(2)
			a.set_pose("slash", {"echo": 2})
			_arc(a, -120, 75, 26, Color.WHITE)
		else:
			a.set_pose("lowwind")
			await wait(2)
			a.set_pose("slash_up", {"echo": 2})
			_arc(a, 80, -95, 26, Color.WHITE)
		_light_hit(a, d)
		await wait(4)
	a.position.x += dir * 5.0
	a.set_pose("charge", {"chain": 100.0})
	_light_hit(a, d)
	_knock(d, _away(a, d), 4.0)
	shake = 3.0
	await wait(6)
	a.position.x -= dir * 5.0
	a.set_pose("crit_ready", {"chain": -90.0})
	a.glint = 1.0
	await wait(12)
	a.set_pose("slash", {"echo": 3})
	_arc(a, -150, 80, 30, Color(1, 0.9, 0.7))
	impact(a, d, true)
	shake = 9.0
	_dust(d.position)
	_bonk(d)
	await wait(36)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Snow kicked up off the ground.
func _snow(p: Vector2) -> void:
	for i in 14:
		fx.append({"type": "spark", "p": p + Vector2(rng.randf_range(-6, 6), 0),
			"v": Vector2(rng.randf_range(-90, 90), -rng.randf_range(30, 90)), "col": Color(0.92, 0.96, 1.0),
			"life": 1.0, "age": 0.0})


## Reindeer far critical: a bellow under a flaring aurora, a charge across
## the field throwing up snow, antlers lowered into the foe, then a toss of
## the head that flings them into the air.
func anim_aurora_charge(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	fx.append({"type": "aurora", "life": 1.0, "age": 0.0})
	a.set_pose("crit_ready")
	shake = 3.0
	for i in 2:
		fx.append({"type": "roar", "p": a.position + Vector2(dir * 30, -52), "facing": dir, "life": 1.0, "age": 0.0})
		await wait(6)
	await wait(10)
	a.trail = true
	var tx := d.position.x - dir * (_reach(a, d) - 4.0)
	var k := 0
	while absf(tx - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, tx, 8.0)
		a.set_pose("charge")
		if k % 3 == 0:
			_snow(a.position + Vector2(-dir * 8, 0))
		k += 1
		await wait(1)
	a.set_pose("thrust", {"echo": 1})
	_streak_fx(a.position + Vector2(dir * 32, -24), 40.0)
	_light_hit(a, d)
	await wait(5)
	a.set_pose("slash_up")
	impact(a, d, true)
	_snow(d.position)
	await _toss_up(d, 32.0, 16)
	await wait(18)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Reindeer close critical: pawing the snow, three raking sweeps of the
## antlers, then a rear and a crash down antlers-first.
func anim_antler_fury(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.trail = true
	for i in 3:
		a.set_pose("ready", {"rear": -8.0, "gore": 0.3})
		_snow(a.position + Vector2(dir * 12, 0))
		await wait(4)
		a.set_pose("ready", {"gore": 0.3})
		await wait(4)
	var seq := [["lowwind", "slash"], ["lowwind", "slash_up"], ["thrust_wind", "thrust"]]
	for k in 3:
		a.set_pose(seq[k][0])
		await wait(3)
		a.set_pose(seq[k][1], {"echo": 1})
		_claw_fx(a, d, k % 2 == 0)
		_light_hit(a, d)
		await wait(5)
	for i in 10:
		a.set_pose("ready", {"rear": -32.0 * (i + 1) / 10.0, "toss": 0.8})
		await wait(1)
	fx.append({"type": "roar", "p": a.position + Vector2(dir * 30, -56), "facing": dir, "life": 1.0, "age": 0.0})
	await wait(12)
	for i in 4:
		a.set_pose("ready", {"rear": -32.0 + (i + 1) * 8.0, "gore": 0.25 * (i + 1)})
		await wait(1)
	a.set_pose("thrust", {"echo": 2})
	shake = 9.0
	for x in [-10.0, 10.0, 30.0]:
		_snow(a.position + Vector2(dir * x, 0))
	impact(a, d, true)
	await wait(24)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## The crowd loves it: red and white petals showering down over the arena.
func _crowd_petals(frames: int) -> void:
	for i in frames:
		for j in 3:
			fx.append({"type": "spark", "p": Vector2(rng.randf_range(10, W - 10), rng.randf_range(0, 90)),
				"v": Vector2(rng.randf_range(-40, 40), rng.randf_range(120, 220)),
				"col": Color(0.9, 0.15, 0.2) if rng.randf() < 0.6 else Color(1, 0.95, 0.9), "life": 1.0, "age": 0.0})
		await wait(1)


## Gladiator far critical: a salute to the crowd, spear raised and beaten on
## the shield; a sprint kicking up sand, then a leap that comes down spear
## first onto the foe.
func anim_lions_leap(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	for k in 2:
		a.set_pose("crit_ready", {"bash": 1.0})
		_sparks(a.position + Vector2(dir * 6, -30), dir, 5)
		shake = 1.5
		await wait(6)
		a.set_pose("crit_ready", {"bash": 0.0})
		await wait(5)
	a.trail = true
	var run_to := d.position.x - dir * 62.0
	var k2 := 0
	while (run_to - a.position.x) * dir > 0.5:
		a.position.x = move_toward(a.position.x, run_to, 9.0)
		a.set_pose("run" if k2 % 6 < 3 else "run2")
		if k2 % 4 == 0:
			_dust(a.position + Vector2(-dir * 6, 0))
		k2 += 1
		await wait(1)
	a.trail = false  # the leap is near vertical: afterimages would stack into a column
	a.set_pose("crouch_low")
	await wait(4)
	var x0 := a.position.x
	var tx := d.position.x - dir * (_reach(a, d) - 16.0)
	var n := 16
	for i in n:
		var f := float(i + 1) / n
		a.position.x = lerpf(x0, tx, f)
		a.position.y = GROUND - sin(f * PI) * 48.0
		if f < 0.5:
			a.set_pose("jump", {"echo": 1})
		else:
			a.set_pose("plunge", {"sword": 60, "echo": 2})
		await wait(1)
	a.position.y = GROUND
	a.set_pose("plunge", {"sword": 45, "echo": 1})
	_streak_fx(d.position + Vector2(-dir * 4, -20), 40.0)
	impact(a, d, true)
	shake = 9.0
	_dust(d.position + Vector2(-8, 0))
	_dust(d.position + Vector2(8, 0))
	await wait(16)
	a.trail = false
	a.set_pose("crit_ready")
	await _crowd_petals(20)
	await wait(10)
	a.set_pose("ready")
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Gladiator close critical: a shield bash, two quick jabs high and low, the
## spear spun end over end, a heavy finishing thrust, and a salute while the
## crowd showers the arena with petals.
func anim_crowd_pleaser(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.trail = true
	a.set_pose("ready", {"bash": 1.0})
	_sparks(d.position + Vector2(-dir * 6, -20), dir, 8)
	_light_hit(a, d)
	_knock(d, _away(a, d), 4.0)
	shake = 3.0
	await wait(7)
	for k in 2:
		a.set_pose("thrust_wind", {"echo": 1})
		await wait(2)
		a.set_pose("thrust", {"echo": 1, "sword": -10 if k == 0 else 12})
		_streak_fx(a.position + Vector2(dir * 26, -21 + k * 9), 28.0)
		_light_hit(a, d)
		await wait(4)
	for j in 8:
		a.set_pose("ready", {"sword": j * 45 + 45, "arm": 30, "echo": 2})
		if j % 4 == 3:
			fx.append({"type": "arc", "c": a.position + Vector2(dir * 8, -18), "facing": dir, "from": -170.0, "to": 170.0,
				"r": 22.0, "col": Color.WHITE, "life": 1.0, "age": 0.0})
			_light_hit(a, d)
		await wait(1)
	a.set_pose("thrust_wind", {"echo": 2})
	a.glint = 1.0
	await wait(7)
	a.set_pose("thrust", {"echo": 2})
	_streak_fx(a.position + Vector2(dir * 30, -17), 60.0)
	impact(a, d, true)
	await wait(14)
	a.trail = false
	a.set_pose("crit_ready")
	await _crowd_petals(20)
	await wait(10)
	a.set_pose("ready")
	a.stance = "low"
	await _tween_dim(0.0, 12)


const PSI_COL := Color(0.88, 0.55, 1.0)


## A mote of the psychic field, drifting off a point.
func _psi_mote(p: Vector2) -> void:
	fx.append({"type": "spark", "p": p + Vector2(rng.randf_range(-3, 3), rng.randf_range(-3, 3)),
		"v": Vector2(rng.randf_range(-30, 30), rng.randf_range(-40, 10)), "col": PSI_COL, "life": 1.0, "age": 0.0})


## Psychic far critical: the axe tears loose from the palm and flies at the
## foe, carves three passes around them, climbs, hangs blade-down, and drops
## like a guillotine before flying home to the hand.
func anim_mind_hurl(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("thrust", {"noweapon": true})
	var w := {"type": "handaxe", "p": a.position + Vector2(dir * 16, -26), "v": Vector2.ZERO,
		"spin": float(dir), "pal": a.pal, "life": 1.0, "age": 0.0}
	fx.append(w)
	var c := d.position + Vector2(0, -20)
	var p0: Vector2 = w["p"]
	var n := 10
	for i in n:
		var f := float(i + 1) / n
		w["p"] = p0.lerp(c + Vector2(-dir * 16, 0), f) + Vector2(0, -sin(f * PI) * 14.0)
		_psi_mote(w["p"])
		await wait(1)
	# three carving passes around the foe
	var a0 := PI if dir == 1 else 0.0
	for k in 3:
		for j in 8:
			var ang := a0 + dir * (j + 1) * TAU / 8.0
			w["p"] = c + Vector2(cos(ang) * 16.0, sin(ang) * 12.0)
			_psi_mote(w["p"])
			if j == 1:
				fx.append({"type": "cut", "p": c + Vector2(rng.randf_range(-4, 4), -4 + k * 4), "life": 1.0, "age": 0.0})
				_light_hit(a, d)
			await wait(1)
	# climb above the foe and hang there, blade down
	var top := c + Vector2(0, -46)
	p0 = w["p"]
	for i in 8:
		w["p"] = p0.lerp(top, float(i + 1) / 8.0)
		_psi_mote(w["p"])
		await wait(1)
	w["spin"] = 0.0
	a.set_pose("crit_ready", {"noweapon": true})
	for i in 14:
		_psi_mote(top + Vector2(0, 4))
		await wait(1)
	# the drop
	a.set_pose("slash", {"noweapon": true})
	for i in 5:
		w["p"] = top.lerp(c + Vector2(0, 4), float(i + 1) / 5.0)
		_streak_fx(w["p"] + Vector2(0, -10), 6.0)
		await wait(1)
	impact(a, d, true)
	shake = 8.0
	_dust(d.position)
	for i in 10:
		_psi_mote(w["p"])
	await wait(16)
	# home to the hand
	w["spin"] = float(dir)
	p0 = w["p"]
	var home := a.position + Vector2(dir * 16, -26)
	for i in 10:
		w["p"] = p0.lerp(home, float(i + 1) / 10.0) + Vector2(0, -sin(float(i + 1) / 10.0 * PI) * 12.0)
		await wait(1)
	w["life"] = 0.0
	a.set_pose("ready")
	a.stance = "neutral"
	await wait(8)
	await _tween_dim(0.0, 12)


## Psychic close critical: the foe is lifted off the ground and held
## quivering in the air while the axe whirls overhead; then the palm comes
## down, slamming them into the earth as the axe cleaves after them.
func anim_psychic_crush(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready")
	d.reacting = true
	d.set_pose("hurt")
	var gy := d.position.y
	for i in 16:
		d.position.y = gy - 30.0 * (i + 1) / 16.0
		_psi_mote(d.position + Vector2(rng.randf_range(-10, 10), rng.randf_range(-30, 0)))
		if i % 5 == 0:
			fx.append({"type": "arc", "c": d.position + Vector2(0, -16), "facing": dir, "from": -170.0, "to": 170.0,
				"r": 15.0 + i * 0.4, "col": PSI_COL, "life": 1.0, "age": 0.0})
		await wait(1)
	# held aloft, quivering, while the axe whirls in the air
	for k in 2:
		for j in 6:
			a.set_pose("crit_ready", {"sword": -90.0 + (j + 1) * 60.0, "echo": 2})
			d.position.x += 1.0 if j % 2 == 0 else -1.0
			_psi_mote(d.position + Vector2(rng.randf_range(-10, 10), rng.randf_range(-30, 0)))
			await wait(1)
		fx.append({"type": "arc", "c": a.position + Vector2(dir * 4, -42), "facing": dir, "from": -170.0, "to": 170.0,
			"r": 20.0, "col": PSI_COL, "life": 1.0, "age": 0.0})
	a.set_pose("windup")
	a.glint = 1.0
	await wait(6)
	# the slam
	a.set_pose("slash", {"echo": 3})
	_arc(a, -130, 80, 30, PSI_COL)
	_arc(a, -130, 80, 26, Color.WHITE)
	for i in 4:
		d.position.y = minf(gy, d.position.y + 9.0)
		await wait(1)
	d.position.y = gy
	d.reacting = false
	d.set_pose("ready")
	_dust(d.position)
	_dust(d.position + Vector2(dir * 6, 0))
	impact(a, d, true)
	shake = 9.0
	await wait(24)
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Pale motes of a soul tugged loose, drifting up off the target.
func _soul_wisps(d: Fighter, n: int) -> void:
	for i in n:
		fx.append({"type": "spark", "p": d.position + Vector2(rng.randf_range(-6, 6), rng.randf_range(-28, -8)),
			"v": Vector2(rng.randf_range(-12, 12), -rng.randf_range(90, 200)), "col": Color(0.7, 1.0, 0.95),
			"life": 1.0, "age": 0.0})


## Pale motes shed by the spinning thrown scythe.
func _scythe_wake(p: Vector2, col: Color) -> void:
	for i in 2:
		fx.append({"type": "spark", "p": p + Vector2(rng.randf_range(-6, 6), rng.randf_range(-6, 6)),
			"v": Vector2(rng.randf_range(-15, 15), rng.randf_range(-30, 5)), "col": col, "life": 1.0, "age": 0.0})


## The thrown scythe reaping through the foe in passing.
func _scythe_cut(a: Fighter, d: Fighter, p: Vector2) -> void:
	fx.append({"type": "cut", "p": p, "life": 1.0, "age": 0.0})
	_light_hit(a, d)
	_soul_wisps(d, 4)


## A huge reaping crescent from the rider's seat: pale outer edge, white core.
func _reap_arc(a: Fighter, from_deg: float, to_deg: float, r: float) -> void:
	for k in 2:
		fx.append({"type": "arc", "c": a.position + Vector2(a.facing * 10, -36), "facing": a.facing,
			"from": from_deg, "to": to_deg, "r": r + 6.0 * (1 - k),
			"col": Color(0.6, 1.0, 0.95) if k == 0 else Color.WHITE, "life": 1.0, "age": 0.0})


## Reaper far critical: the scythe is hurled end over end as a pale spinning
## crescent. It reaps through the foe, swings round behind them and reaps
## again on the way home, while the thestral charges in to catch it and
## finish with one huge reaping sweep.
func anim_reaping_crescent(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var wisp := Color(0.65, 1.0, 0.95)
	await _crit_charge(a)
	a.set_pose("windup", {"echo": 1})
	a.glint = 1.0
	await wait(12)
	# the throw
	a.set_pose("slash", {"noweapon": true})
	shake = 2.0
	var p0 := a.position + Vector2(dir * 14, -38)
	var w := {"type": "scythe", "p": p0, "v": Vector2.ZERO, "spin": float(dir), "facing": float(dir),
		"pal": a.pal, "life": 1.0, "age": 0.0}
	fx.append(w)
	var c := d.position + Vector2(0, -28 if d.mounted else -20)
	var far := c + Vector2(dir * 34, -10)
	var cut := false
	var n := 14
	for i in n:
		var f := float(i + 1) / n
		w["p"] = p0.lerp(far, f) + Vector2(0, -sin(f * PI) * 10.0)
		_scythe_wake(w["p"], wisp)
		if not cut and (w["p"].x - c.x) * dir >= 0.0:
			cut = true
			_scythe_cut(a, d, c)
		await wait(1)
	# it swings round behind the foe
	a.set_pose("crit_ready", {"noweapon": true})
	var hang: Vector2 = w["p"]
	for i in 6:
		w["p"] = hang + Vector2(dir * sin(float(i + 1) / 6.0 * PI) * 6.0, -float(i + 1))
		_scythe_wake(w["p"], wisp)
		await wait(1)
	# ...and comes home through the foe while the thestral charges to meet it
	a.trail = true
	var back: Vector2 = w["p"]
	var sx := a.position.x
	var tx := d.position.x - dir * _reach(a, d)
	cut = false
	n = 14
	for i in n:
		var f := float(i + 1) / n
		var px := a.position.x
		a.position.x = lerpf(sx, tx, f)
		a.set_pose("ready", {"gallop": true, "noweapon": true})
		_streak_fx(Vector2((px + a.position.x) * 0.5, GROUND - 24), 16.0)
		var hand := a.position + Vector2(dir * 14, -38)
		w["p"] = back.lerp(hand, f) + Vector2(0, sin(f * PI) * 12.0)
		_scythe_wake(w["p"], wisp)
		if not cut and (w["p"].x - c.x) * dir <= 0.0:
			cut = true
			_scythe_cut(a, d, c + Vector2(0, 6))
		await wait(1)
	if not cut:
		_scythe_cut(a, d, c + Vector2(0, 6))
	# the catch, and the harvest
	w["life"] = 0.0
	a.set_pose("windup", {"echo": 1})
	a.glint = 1.0
	_sparks(a.position + Vector2(dir * 14, -38), dir, 4)
	await wait(8)
	a.set_pose("slash", {"echo": 3})
	_reap_arc(a, -130, 85, 30.0)
	impact(a, d, true)
	shake = 8.0
	_dust(d.position + Vector2(-dir * 4, 0))
	_soul_wisps(d, 18)
	await wait(24)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Reaper close critical: the thestral rears with a shriek while the scythe
## whirls overhead, then three reaps: a hook that drags the foe in, a rising
## cut, and the great downward harvest.
func anim_grim_harvest(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.trail = true
	await _rear(a, 8, 2)
	fx.append({"type": "roar", "p": a.position + Vector2(dir * 26, -40), "facing": dir, "life": 1.0, "age": 0.0})
	for k in 2:
		for j in 6:
			a.set_pose("ready", {"rear": -38.0, "sword": -90.0 + (j + 1) * 60.0, "arm": -70, "echo": 2})
			await wait(1)
		fx.append({"type": "arc", "c": a.position + Vector2(dir * 4, -50), "facing": dir, "from": -170.0, "to": 170.0,
			"r": 22.0, "col": Color(0.6, 1.0, 0.95), "life": 1.0, "age": 0.0})
	for i in 3:
		a.set_pose("ready", {"rear": -38.0 + (i + 1) * 12.67})
		await wait(1)
	_dust(a.position + Vector2(dir * 18, 0))
	shake = 3.0
	# the hook: reach past the foe and drag them in
	a.set_pose("through", {"echo": 1})
	await wait(4)
	a.set_pose("flick", {"echo": 2})
	fx.append({"type": "arc", "c": a.position + Vector2(dir * 10, -34), "facing": dir, "from": 5.0, "to": 115.0,
		"r": 28.0, "col": Color(0.85, 1.0, 0.95), "life": 1.0, "age": 0.0})
	_light_hit(a, d)
	_knock(d, -_away(a, d), 6.0)
	await wait(7)
	# the rising cut
	a.set_pose("lowwind")
	await wait(3)
	a.set_pose("slash_up", {"echo": 2})
	_arc(a, 80, -90, 28, Color(0.9, 1.0, 1.0))
	_light_hit(a, d)
	await wait(6)
	# the harvest
	a.set_pose("windup")
	a.glint = 1.0
	await wait(8)
	a.set_pose("slash", {"echo": 3})
	_reap_arc(a, -130, 85, 28.0)
	impact(a, d, true)
	_soul_wisps(d, 18)
	await wait(24)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## The reaper's SILENCER: the world goes black and still. The rider melts
## into the dark and rises again behind the foe, scythe already raised; one
## slow reaping pull, a pale soul drifts up, and the foe falls.
func anim_reaper_silencer(a: Fighter, d: Fighter) -> void:
	await _tween_dim(0.95, 20)
	a.glint = 1.0
	await wait(14)
	for i in 8:
		a.alpha = 1.0 - float(i + 1) / 8.0
		await wait(1)
	await wait(16)
	var away := _away(a, d)
	a.position.x = clampf(d.position.x + away * 40.0, 24.0, W - 24.0)
	a.facing = 1 if d.position.x > a.position.x else -1
	a.set_pose("windup", {"gallop": true})
	for i in 10:
		a.alpha = float(i + 1) / 10.0
		await wait(1)
	a.glint = 1.0
	await wait(24)
	a.set_pose("slash", {"echo": 3})
	_reap_arc(a, -130, 85, 30.0)
	_streak_fx(d.position + Vector2(0, -22), 50.0)
	await wait(30)
	impact(a, d, true)
	d.shown_hp = d.hp  # no countdown: the bar simply empties
	flash = 1.0
	for k in 6:
		_soul_wisps(d, 12)
		await wait(4)
	await wait(14)
	a.set_pose("ready")
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Claw marks raked across the foe; diagonal down (dn) or up.
func _claw_fx(a: Fighter, d: Fighter, dn: bool) -> void:
	var dir := float(a.facing)
	var cd := Vector2(dir, 1.0 if dn else -1.0).normalized()
	fx.append({"type": "claw", "p": d.position + Vector2(-dir * 2, -20), "d": cd, "life": 1.0, "age": 0.0})


## Werewolf far critical: it howls at the darkening sky, then bounds in on
## all-fours leaps and lands on the foe with both claws raking down.
func anim_moonlit_pounce(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready", {"lean": -24, "arm": -70, "sword": -100, "maw": 1.0})
	for i in 3:
		fx.append({"type": "roar", "p": a.position + Vector2(dir * 8, -38), "facing": dir, "life": 1.0, "age": 0.0})
		await wait(6)
	await _tween_dim(0.75, 10)
	a.trail = true
	var x0 := a.position.x
	var x1 := d.position.x - dir * _reach(a, d)
	for hop in 2:
		var hs := lerpf(x0, x1, hop * 0.5)
		var he := lerpf(x0, x1, (hop + 1) * 0.5)
		a.set_pose("crouch_low", {"maw": 0.6})
		await wait(4)
		var n := 9
		for i in n:
			var k := float(i + 1) / n
			a.position.x = lerpf(hs, he, k)
			a.position.y = GROUND - sin(k * PI) * (18.0 if hop == 0 else 30.0)
			a.set_pose("thrust" if hop == 0 else "windup", {"maw": 1.0})
			await wait(1)
		a.position.y = GROUND
		_dust(a.position)
	a.set_pose("slash", {"echo": 2, "maw": 1.0})
	_claw_fx(a, d, true)
	_light_hit(a, d)
	await wait(5)
	a.set_pose("slash_up", {"echo": 2, "maw": 1.0})
	_claw_fx(a, d, false)
	impact(a, d, true)
	shake = 8.0
	await wait(24)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Werewolf close critical: a blur of alternating swipes, each leaving claw
## marks, then it seizes the foe and bites down.
func anim_rending_frenzy(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var home := a.position.x
	await _crit_charge(a)
	a.trail = true
	for i in 5:
		var dn := i % 2 == 0
		a.set_pose("windup" if dn else "lowwind", {"maw": 0.6})
		await wait(2)
		a.position.x = home + dir * 3.0
		a.set_pose("slash" if dn else "slash_up", {"echo": 1, "maw": 1.0})
		_claw_fx(a, d, dn)
		_light_hit(a, d)
		await wait(4)
		a.position.x = home
	a.set_pose("crouch_low", {"maw": 0.4})
	await wait(8)
	a.position.x = home + dir * 8.0
	a.set_pose("thrust", {"maw": 1.0, "lean": 30})
	_bite_fx(d)
	impact(a, d, true)
	shake = 9.0
	await wait(24)
	a.position.x = home
	a.set_pose("ready")
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Dragon far critical: wings beat and it climbs into the sky, hangs there,
## then folds its wings and drops jaws-first onto the foe.
func anim_skyfall_fangs(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready", {"wing": 1.0, "maw": 0.6, "rise": 0.3})
	fx.append({"type": "roar", "p": a.position + Vector2(dir * 30, -46), "facing": dir, "life": 1.0, "age": 0.0})
	await wait(12)
	a.trail = true
	_dust(a.position)
	var x0 := a.position.x
	var n := 18
	for i in n:
		var f := float(i + 1) / n
		a.position.x = x0 - dir * 10.0 * f
		a.position.y = GROUND - 56.0 * (1.0 - pow(1.0 - f, 2.0))
		a.set_pose("ready", {"fly": true, "rise": 0.2})
		if i % 6 == 0:
			_dust(Vector2(a.position.x, GROUND))
		await wait(1)
	for i in 14:
		a.set_pose("ready", {"fly": true, "maw": 0.4})
		a.position.y = GROUND - 56.0 + sin(i * 0.45) * 2.0
		await wait(1)
	a.glint = 1.0
	await wait(6)
	var sx := a.position.x
	var sy := a.position.y
	var tx := d.position.x - dir * (_reach(a, d) - 4.0)
	n = 9
	for i in n:
		var f := float(i + 1) / n
		var pp := a.position
		a.position = Vector2(lerpf(sx, tx, f), lerpf(sy, GROUND, f * f))
		a.set_pose("plunge", {"wing": 0.0, "maw": 1.0, "dip": 1.0})
		_streak_fx((pp + a.position) * 0.5 + Vector2(0, -26), 18.0)
		await wait(1)
	a.position.y = GROUND
	a.set_pose("slash", {"maw": 1.0, "wing": 0.8})
	_bite_fx(d)
	impact(a, d, true)
	shake = 10.0
	_dust(a.position)
	_dust(a.position + Vector2(dir * 16, 0))
	await wait(26)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Dragon close critical: it rears up with wings flared and breathes a
## torrent of fire over the foe, then lunges down and clamps its jaws shut.
func anim_inferno_maw(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready", {"rise": 0.7, "wing": 1.0, "maw": 0.3})
	await wait(12)
	for i in 22:
		a.set_pose("ready", {"rise": 0.45, "wing": 1.0, "maw": 1.0, "dip": 0.4})
		var mouth := a.position + Vector2(dir * 40, -44)
		for k in 4:
			var vx := rng.randf_range(170, 280)
			fx.append({"type": "ember", "p": mouth, "v": Vector2(dir * vx, vx * rng.randf_range(0.3, 0.6)),
				"r": rng.randf_range(3.0, 5.5), "life": 1.0, "age": 0.0})
		if i % 5 == 4:
			_light_hit(a, d)
		shake = maxf(shake, 1.5)
		await wait(1)
	a.set_pose("windup", {"wing": 0.8})
	await wait(8)
	a.trail = true
	a.set_pose("plunge", {"wing": 0.5, "maw": 1.0, "dip": 1.0})
	_bite_fx(d)
	impact(a, d, true)
	shake = 9.0
	await wait(24)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Wolf far critical: a howl, a low sprint, then a long leap through the air
## jaws first; it lands on the foe with a savage bite.
func anim_wolf_lunge(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready", {"howl": 1.0, "maw": 0.8, "rise": 0.2})
	for i in 3:
		fx.append({"type": "roar", "p": a.position + Vector2(dir * 20, -40), "facing": dir, "life": 1.0, "age": 0.0})
		await wait(6)
	await wait(6)
	a.trail = true
	var lx := d.position.x - dir * (_reach(a, d) + 40.0)
	while (lx - a.position.x) * dir > 0.5:
		var x0 := a.position.x
		a.position.x = move_toward(a.position.x, lx, 11.0)
		a.set_pose("run", {"dip": 0.6})
		_streak_fx(Vector2((x0 + a.position.x) * 0.5, GROUND - 12), 16.0)
		await wait(1)
	# the leap
	var x0 := a.position.x
	var x1 := d.position.x - dir * (_reach(a, d) - 2.0)
	var n := 12
	for i in n:
		var k := float(i + 1) / n
		a.position.x = lerpf(x0, x1, k)
		a.position.y = GROUND - sin(k * PI) * 26.0
		a.set_pose("jump", {"maw": 1.0, "rise": 0.4 - k * 0.6})
		await wait(1)
	a.position.y = GROUND
	a.set_pose("slash")
	_bite_fx(d)
	impact(a, d, true)
	shake = 6.0
	_dust(a.position + Vector2(dir * 10, 0))
	await wait(24)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Wolf close critical: darting in and out, snapping high and low, then a
## lunge for the throat.
func anim_wolf_frenzy(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var home := a.position.x
	await _crit_charge(a)
	a.trail = true
	for k in 3:
		a.set_pose("thrust_wind", {"dip": 1.0 if k % 2 == 0 else 0.0})
		await wait(3)
		a.position.x = home + dir * 8.0
		a.set_pose("thrust", {"dip": 1.0 if k % 2 == 0 else 0.0, "rise": 0.0 if k % 2 == 0 else 0.35})
		_bite_fx(d)
		_light_hit(a, d)
		await wait(4)
		a.position.x = home
	a.set_pose("crouch_low")
	await wait(8)
	for i in 6:
		a.position.y = GROUND - sin(float(i + 1) / 6.0 * PI) * 12.0
		a.position.x = home + dir * 8.0 * (i + 1) / 6.0
		a.set_pose("jump", {"maw": 1.0})
		await wait(1)
	a.position.y = GROUND
	a.set_pose("slash_up", {"maw": 1.0})
	_bite_fx(d)
	impact(a, d, true)
	await wait(22)
	a.position.x = home
	a.set_pose("ready")
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Bear far critical: a roar, then a bounding charge; the bear rears up at the
## end of it and crashes down jaws first.
func anim_bear_charge(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	# roar
	a.set_pose("crit_ready")
	shake = 4.0
	for i in 3:
		fx.append({"type": "roar", "p": a.position + Vector2(dir * 10, -48), "facing": dir, "life": 1.0, "age": 0.0})
		await wait(5)
	a.trail = true
	var tx := d.position.x - dir * (_reach(a, d) + 6.0)
	var k := 0
	while absf(tx - a.position.x) > 0.5:
		var x0 := a.position.x
		a.position.x = move_toward(a.position.x, tx, 10.0)
		a.set_pose("run")
		_streak_fx(Vector2((x0 + a.position.x) * 0.5, GROUND - 14), 14.0)
		if k % 3 == 0:
			_dust(a.position)
			shake = maxf(shake, 2.0)
		k += 1
		await wait(1)
	a.set_pose("windup")
	await wait(8)
	a.set_pose("slash")
	_bite_fx(d)
	impact(a, d, true)
	shake = 9.0
	_dust(d.position)
	_dust(a.position + Vector2(dir * 14, 0))
	await wait(24)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Bear close critical: rear up roaring, two raking paw swipes, then a
## crushing bite.
func anim_bear_maul(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.trail = true
	for i in 2:
		a.set_pose("windup")
		await wait(6)
		a.set_pose("slash_up", {"paw": 1.0, "rise": 0.45})
		for r in [16.0, 19.0, 22.0]:
			_arc(a, -60 if i == 0 else 60, 60 if i == 0 else -60, r, Color(1, 0.92, 0.8))
		_light_hit(a, d)
		await wait(6)
	a.set_pose("thrust_wind")
	await wait(6)
	a.set_pose("thrust")
	_bite_fx(d)
	impact(a, d, true)
	shake = 8.0
	await wait(24)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Drake far critical: the drake coils back on its haunches, then leaps in a
## high arc at the enemy; the rider raises the axe in flight and cleaves on landing.
func anim_drake_pounce(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	# coil: rock back onto the tail
	for i in 8:
		a.set_pose("windup", {"rear": -i * 1.5})
		await wait(1)
	await wait(6)
	a.trail = true
	var x0 := a.position.x
	var x1 := d.position.x - dir * _reach(a, d)
	_dust(a.position)
	shake = 2.0
	var n := 22
	for i in n:
		var k := float(i + 1) / n
		a.position.x = lerpf(x0, x1, k)
		a.position.y = GROUND - sin(k * PI) * 52.0
		a.set_pose("windup", {"tuck": k < 0.8, "rear": 10.0 - k * 16.0})
		await wait(1)
	a.position.y = GROUND
	# landing: the cleave comes down with the full weight of the drake
	a.set_pose("slash", {"echo": 2})
	fx.append({"type": "arc", "c": a.position + Vector2(dir * 8, -30), "facing": dir, "from": -110.0, "to": 75.0,
		"r": 27.0, "col": Color.WHITE, "life": 1.0, "age": 0.0})
	impact(a, d, true)
	shake = 7.0
	_dust(a.position)
	_dust(d.position)
	await wait(24)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Drake close critical: the drake rears its head and breathes a gout of
## flame over the enemy, then the rider cleaves through the smoke.
func anim_drake_maw(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.trail = true
	a.set_pose("ready", {"maw": 0.0, "rear": -10.0})
	await wait(8)
	for i in 14:
		a.set_pose("ready", {"maw": 3.0, "rear": 4.0})
		var mouth := a.position + Vector2(dir * 22, -34)
		for k in 3:
			fx.append({"type": "ember", "p": mouth, "v": Vector2(dir * rng.randf_range(90, 170), rng.randf_range(-20, 35)),
				"r": rng.randf_range(2.0, 4.0), "life": 1.0, "age": 0.0})
		if i % 4 == 3:
			_light_hit(a, d)
		await wait(1)
	a.set_pose("windup")
	await wait(6)
	a.set_pose("slash", {"echo": 2})
	fx.append({"type": "arc", "c": a.position + Vector2(dir * 8, -30), "facing": dir, "from": -110.0, "to": 70.0,
		"r": 26.0, "col": Color(1, 0.8, 0.5), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	await wait(24)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## The finishing blow of a cavalry critical, by weapon.
func _horse_finish(a: Fighter, d: Fighter, echo: int) -> void:
	var dir := a.facing
	match a.weapon_type:
		"axe":
			a.set_pose("windup", {"echo": echo})
			await wait(6)
			a.set_pose("slash", {"echo": echo + 1})
			fx.append({"type": "arc", "c": a.position + Vector2(dir * 8, -30), "facing": dir, "from": -110.0, "to": 70.0,
				"r": 26.0, "col": Color.WHITE, "life": 1.0, "age": 0.0})
			impact(a, d, true)
			shake = 5.0
			_dust(d.position)
		"sword":
			a.set_pose("windup")
			await wait(3)
			a.set_pose("slash", {"echo": echo})
			fx.append({"type": "arc", "c": a.position + Vector2(dir * 8, -30), "facing": dir, "from": -100.0, "to": 70.0,
				"r": 22.0, "col": Color.WHITE, "life": 1.0, "age": 0.0})
			impact(a, d, true)
		"staff":
			a.set_pose("thrust_wind", {"echo": 1})
			await wait(4)
			a.set_pose("thrust", {"echo": echo})
			_streak_fx(a.position + Vector2(dir * 30, -30), 48.0)
			impact(a, d, true)
		_:
			if echo > 1:
				a.set_pose("thrust_wind")
				await wait(5)
			a.set_pose("thrust", {"echo": echo})
			_streak_fx(a.position + Vector2(dir * 34, -30), 60.0 if echo == 1 else 52.0)
			impact(a, d, true)


## Sword cavalry far critical: gallop straight through the target, cutting
## on the way past, and pull up on the far side (turning later as needed).
func _ride_through(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var end_x := clampf(d.position.x + dir * 56.0, 24.0, W - 24.0)
	var cut := false
	while absf(end_x - a.position.x) > 0.5:
		var x0 := a.position.x
		a.position.x = move_toward(a.position.x, end_x, 13.0)
		var past := (a.position.x - d.position.x) * dir > -14.0
		a.set_pose("through" if past else "windup", {"gallop": true, "echo": 1 if past else 0})
		_streak_fx(Vector2((x0 + a.position.x) * 0.5, GROUND - 24), 18.0)
		if past and not cut:
			cut = true
			fx.append({"type": "arc", "c": d.position + Vector2(0, -22), "facing": dir, "from": -100.0, "to": 70.0,
				"r": 22.0, "col": Color.WHITE, "life": 1.0, "age": 0.0})
		await wait(1)
	a.set_pose("ready")
	await wait(4)
	a.set_pose("flick")
	await wait(22)
	fx.append({"type": "cut", "p": d.position + Vector2(0, -18), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	await wait(20)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Horse archer critical: rear, then gallop forward loosing three arrows on
## the run; the last one is the charged shot.
func _riding_volley(a: Fighter, d: Fighter, outcome: String) -> void:
	var dir := a.facing
	await _rear(a, 8, 6)
	for i in 4:
		a.set_pose("ready", {"rear": -38.0 + (i + 1) * 9.5})
		await wait(1)
	a.trail = true
	var stop_x := d.position.x - dir * 90.0
	var arrows: Array = []
	for k in 3:
		for f in 6:
			var x0 := a.position.x
			if (stop_x - a.position.x) * dir > 0.0:
				a.position.x = move_toward(a.position.x, stop_x, 6.0)
				_streak_fx(Vector2((x0 + a.position.x) * 0.5, GROUND - 24), 10.0)
			a.set_pose("aim", {"gallop": true, "draw": 0.2 + f * 0.15})
			await wait(1)
		var last := k == 2
		if last:
			a.glint = 1.0
			await wait(8)
		a.set_pose("aim", {"gallop": true, "draw": 0.0, "nock": false})
		var w := {"type": "arrow", "p": a.position + Vector2(dir * 18, -31), "v": Vector2(dir * (470.0 if last else 400.0), 0),
			"facing": float(dir), "power": last, "pal": a.pal, "life": 1.0, "age": 0.0}
		fx.append(w)
		arrows.append(w)
	a.set_pose("aim", {"draw": 0.0, "nock": false})
	var dodged := false
	while not arrows.is_empty():
		for w in arrows.duplicate():
			if outcome == "miss" and not dodged and absf(d.position.x - w["p"].x) < 75.0:
				_dodge(d, _away(a, d))
				dodged = true
			if w["power"]:
				_streak_fx(w["p"] - Vector2(dir * 10, 0), 22.0)
			if (d.position.x - w["p"].x) * dir <= 6.0:
				arrows.erase(w)
				if outcome == "miss":
					continue
				w["life"] = 0.0
				if w["power"]:
					impact(a, d, true)
				else:
					_light_hit(a, d)
		await wait(1)
	a.trail = false
	await wait(12)
	a.set_pose("ready")
	await wait(6)


## Cavalry close-range critical: rear up, slam the hooves down, then thrust.
func anim_horse_stomp(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.trail = true
	await _rear(a, 10, 8)
	for i in 3:
		a.set_pose("ready", {"rear": -38.0 + (i + 1) * 12.67})
		await wait(1)
	a.set_pose("ready")
	_dust(a.position + Vector2(dir * 18, 0))
	_light_hit(a, d)
	shake = 4.0
	await wait(6)
	if a.weapon_type == "staff":
		# the staff whirls from the saddle before the finishing jab
		for k in 3:
			for j in 4:
				a.set_pose("ready", {"sword": j * 90 + 45, "arm": 30, "echo": 2})
				await wait(1)
			fx.append({"type": "arc", "c": a.position + Vector2(dir * 10, -36 if a.camel else -30), "facing": dir, "from": -170.0, "to": 170.0,
				"r": 19.0, "col": Color.WHITE, "life": 1.0, "age": 0.0})
			_light_hit(a, d)
			if a.camel:
				_dust(d.position)  # the whirl whips up the sand
	elif a.weapon_type == "sword":
		# a rising cut first, then the downward finisher
		a.set_pose("lowwind")
		await wait(3)
		a.set_pose("slash_up", {"echo": 2})
		fx.append({"type": "arc", "c": a.position + Vector2(dir * 8, -30), "facing": dir, "from": 70.0, "to": -80.0,
			"r": 22.0, "col": Color.WHITE, "life": 1.0, "age": 0.0})
		_light_hit(a, d)
		await wait(5)
	await _horse_finish(a, d, 2)
	await wait(22)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Staff far-range critical: sprint in, plant the staff, vault through the air
## with a spin and come down in an overhead smash.
func anim_staff_vault(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.trail = true
	a.set_pose("crit_dash")
	var run_to := d.position.x - dir * 72.0
	while (run_to - a.position.x) * dir > 0.5:
		a.position.x = move_toward(a.position.x, run_to, 9.0)
		await wait(1)
	a.set_pose("crouch_low", {"arm": 60, "sword": 75})  # staff planted ahead
	await wait(5)
	var x0 := a.position.x
	var tx := d.position.x - dir * (_reach(a, d) - 12.0)
	var n := 18
	for i in n:
		var f := float(i + 1) / n
		a.position.x = lerpf(x0, tx, f)
		a.position.y = GROUND - sin(f * PI) * 42.0
		if f < 0.6:
			a.set_pose("jump", {"rot": 360.0 * f / 0.6, "sword": 90, "echo": 1})
		else:
			a.set_pose("windup", {"echo": 2})
		await wait(1)
	a.position.y = GROUND
	a.set_pose("slash", {"echo": 2})
	_arc(a, -130, 90, 27, Color(1, 0.95, 0.85))
	impact(a, d, true)
	shake = 8.0
	_dust(a.position + Vector2(dir * 14, 0))
	await wait(22)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Staff close-range critical: four whirling spins, then a straight jab.
func anim_staff_flurry(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.trail = true
	for k in 4:
		for j in 4:
			a.set_pose("ready", {"sword": j * 90 + 45, "arm": 30, "echo": 2})
			await wait(1)
		fx.append({"type": "arc", "c": a.position + Vector2(dir * 8, -18), "facing": dir, "from": -170.0, "to": 170.0,
			"r": 19.0, "col": Color.WHITE, "life": 1.0, "age": 0.0})
		_light_hit(a, d)
	a.set_pose("thrust_wind", {"echo": 1})
	await wait(5)
	a.set_pose("thrust", {"echo": 1})
	_streak_fx(a.position + Vector2(dir * 28, -17), 44.0)
	impact(a, d, true)
	await wait(22)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Spear far-range critical: crouch, then a sprinting lance charge that ends in
## a piercing thrust.
func anim_spear_charge(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crouch_low")
	await wait(6)
	a.trail = true
	a.set_pose("charge")
	var target_x := d.position.x - dir * (_reach(a, d) - 12.0)
	while absf(target_x - a.position.x) > 0.5:
		var x0 := a.position.x
		a.position.x = move_toward(a.position.x, target_x, 10.0)
		_streak_fx(Vector2((x0 + a.position.x) * 0.5, GROUND - 17), 14.0)
		await wait(1)
	a.set_pose("thrust", {"echo": 1})
	_streak_fx(a.position + Vector2(dir * 30, -17), 60.0)
	impact(a, d, true)
	await wait(22)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Spear close-range critical: six rapid jabs, then one heavy thrust.
func anim_spear_flurry(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.trail = true
	for k in 6:
		a.set_pose("thrust_wind", {"echo": 1})
		await wait(2)
		a.set_pose("thrust", {"echo": 1, "sword": rng.randf_range(-8, 8)})
		_streak_fx(a.position + Vector2(dir * 26, -17 + rng.randf_range(-6, 6)), 24.0)
		_light_hit(a, d)
		await wait(2)
	a.set_pose("thrust_wind", {"echo": 2})
	await wait(6)
	a.set_pose("thrust", {"echo": 2})
	_streak_fx(a.position + Vector2(dir * 30, -17), 52.0)
	impact(a, d, true)
	await wait(22)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Axe far-range critical: crouch, somersault high across the field, then slam
## the axe down onto the target.
func anim_axe_slam(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crouch_low")
	await wait(8)
	a.trail = true
	var x0 := a.position.x
	var tx := d.position.x - dir * (_reach(a, d) - 10.0)
	var n := 16
	for i in n:
		var f := float(i + 1) / n
		a.position.x = lerpf(x0, tx, f)
		a.position.y = GROUND - sin(f * PI * 0.5) * 48.0
		a.set_pose("windup", {"rot": 360.0 * f, "echo": 1})
		await wait(1)
	a.set_pose("windup", {"echo": 2})
	await wait(5)
	a.set_pose("plunge", {"echo": 2})
	while a.position.y < GROUND:
		a.position.y = move_toward(a.position.y, GROUND, 12.0)
		await wait(1)
	a.set_pose("slash", {"echo": 1})
	_arc(a, -130, 90, 28, Color(1, 0.95, 0.85))
	impact(a, d, true)
	shake = 9.0
	_dust(a.position + Vector2(dir * 14, 0))
	await wait(22)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Axe close-range critical: step in, whirlwind spin three times, then a
## final overhead chop.
func anim_axe_whirl(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.trail = true
	a.set_pose("crit_dash")
	var target_x := d.position.x - dir * (_reach(a, d) - 4.0)
	while absf(target_x - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, target_x, 9.0)
		await wait(1)
	for k in 3:
		for j in 4:
			a.facing = dir if j < 2 else -dir
			a.set_pose("slash" if j % 2 == 0 else "lowwind", {"echo": 1})
			await wait(2)
		fx.append({"type": "arc", "c": a.position + Vector2(0, -16), "facing": dir, "from": -170.0, "to": 170.0,
			"r": 22.0, "col": Color.WHITE, "life": 1.0, "age": 0.0})
		_light_hit(a, d)
	a.facing = dir
	a.set_pose("windup", {"echo": 1})
	await wait(5)
	a.set_pose("slash", {"echo": 2})
	_arc(a, -120, 85, 26, Color(1, 1, 0.9))
	impact(a, d, true)
	await wait(22)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


func _dust(p: Vector2) -> void:
	for i in 16:
		fx.append({"type": "spark", "p": p + Vector2(rng.randf_range(-6, 6), 0),
			"v": Vector2(rng.randf_range(-90, 90), -rng.randf_range(20, 70)), "col": Color(0.78, 0.65, 0.42), "life": 1.0, "age": 0.0})


func impact(a: Fighter, d: Fighter, heavy: bool) -> void:
	if a.weapon_type == "holystaff" and not d.shielded:
		_holy_sparks(d.position + Vector2(0, -18), 12 if heavy else 6)
	if d.gritted:
		d.gritted = false
		_proc_label(d, "grit")
		d.glint = 1.0
	if d.warded:
		# Ward: a seal of runes flares up in front and the spell breaks on it;
		# half of it still gets through (the hit itself plays on below)
		d.warded = false
		_proc_label(d, "ward")
		sfx("ward")
		d.glint = 1.0
		fx.append({"type": "wardsigil", "p": d.position + Vector2(-_away(a, d) * 9, -32 if d.mounted else -22), "r": 9.0,
			"rot": 0.0, "life": 1.0, "age": 0.0})
		for i in 8:
			fx.append({"type": "spark", "p": d.position + Vector2(-_away(a, d) * 9, -22), "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(40, 100),
				"col": SKILL_COLORS["ward"], "life": 1.0, "age": 0.0})
	if d.shielded:
		# Pavise: a barrier takes the blow, nothing gets through (Absorb and
		# Reflect are the same barrier in their own color: Absorb's sparks
		# sink into the defender, Reflect's fly back at the attacker)
		var away := _away(a, d)
		var sk := d.shield_skill if d.shield_skill != "" else "pavise"
		_proc_label(d, sk)
		sfx("block")
		d.glint = 1.0
		flash = 0.3
		shake = 2.0
		var bar := {"type": "pavise", "p": d.position + Vector2(-away * 10, -18), "life": 1.0, "age": 0.0}
		if sk != "pavise":
			bar["col"] = SKILL_COLORS[sk]
		fx.append(bar)
		var spark_col: Color = Color(0.7, 0.92, 1.0) if sk == "pavise" else SKILL_COLORS[sk]
		var sdir := away if sk == "absorb" else -away
		for i in 12:
			fx.append({"type": "spark", "p": d.position + Vector2(-away * 10, -18 + rng.randf_range(-8, 8)),
				"v": Vector2(sdir * rng.randf_range(40, 110), rng.randf_range(-60, 30)), "col": spark_col,
				"life": 1.0, "age": 0.0})
		_knock(d, away, 2.0)
		return
	if d.parried and not d.reacting:
		# Parry: the defender's weapon meets the blow; a ringing clash
		var pa := _away(a, d)
		var cp := d.position + Vector2(-pa * 9, -22 if not d.mounted else -32)
		_proc_label(d, "parry")
		sfx("parry")
		d.set_pose("ready", {"sword": -60, "arm": -20})
		d.glint = 1.0
		d.flash = 0.5
		flash = 0.35
		shake = 2.5
		fx.append({"type": "parry", "p": cp, "life": 1.0, "age": 0.0})
		for i in 10:
			fx.append({"type": "spark", "p": cp, "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(50, 120),
				"col": Color(1, 1, 0.8), "life": 1.0, "age": 0.0})
		_knock(d, pa, 4.0)
		_drain(d)
		return
	elif d.parried:
		_light_hit(a, d)
		return
	if d.miracled:
		_proc_label(d, "endure" if d.endured else "miracle")
	_hit_sound(a, d, heavy)
	d.flash = 1.0
	flash = 1.0 if heavy else 0.55
	var axe := a.weapon_type == "axe"
	shake = 6.0 if heavy else (4.5 if axe else 3.0)
	var away := _away(a, d)
	_sparks(d.position + Vector2(-away * 5, -18), away, 16 if heavy else 9)
	_knock(d, away, 10.0 if heavy else (6.0 if axe else 4.0))
	_drain(d)


## Miracle: a halo and rising motes of light keep the defender on their feet.
func _miracle_glow(d: Fighter, col: Color = Color(1, 0.95, 0.6)) -> void:
	var top := -46.0 if d.mounted else -36.0
	fx.append({"type": "halo", "p": d.position + Vector2(0, top), "life": 1.0, "age": 0.0})
	sfx("miracle")
	d.glint = 1.0
	flash = 0.5
	for i in 30:
		fx.append({"type": "spark", "p": d.position + Vector2(rng.randf_range(-10, 10), rng.randf_range(-30, 0)),
			"v": Vector2(rng.randf_range(-10, 10), -rng.randf_range(30, 80)), "col": col,
			"life": 1.0, "age": 0.0})
	d.set_pose("idle")
	await wait(30)
	d.set_pose("ready")
	await wait(8)


## The sound of a blow landing: a critical has its own heavier sound, and
## the blow that kills (HP is already down, its damage not yet popped) its own;
## plate clanks.
func _hit_sound(a: Fighter, d: Fighter, heavy: bool) -> void:
	_hit_ms = Time.get_ticks_msec()
	if heavy:
		sfx("crit")
	elif d.hp <= 0 and d.pending_dmg > 0:
		sfx("final")
	else:
		# the spell or arrow already made its noise
		sfx("hit", 1.0, -5.0 if a.weapon_type in ["tome", "bow"] else 0.0)
	if d.armored or d.diver or d.paladin or d.trooper:
		sfx("armor")


func _light_hit(a: Fighter, d: Fighter) -> void:
	sfx("light")
	d.flash = 0.8
	flash = 0.25
	shake = 1.5
	var away := _away(a, d)
	_sparks(d.position + Vector2(-away * 5, -18), away, 5)


## A hit only flashes and nudges the defender; they keep their stance/pose.
func _knock(d: Fighter, push: int, px: float) -> void:
	if d.armored:
		px *= 0.5  # plate barely budges
	d.reacting = true
	for i in int(px / 2.0):
		d.position.x = clampf(d.position.x + push * 2, 20.0, W - 20.0)
		await wait(1)
	d.reacting = false


func _drain(d: Fighter) -> void:
	_damage_pop(d)
	while d.shown_hp > d.hp:
		d.shown_hp -= 1
		await wait(2)


## A dodge is a backstep; the unit stays where it lands.
## Direction pointing from the attacker to the defender (knockback/backstep).
func _away(a: Fighter, d: Fighter) -> int:
	return 1 if d.position.x > a.position.x else -1


func _dodge(d: Fighter, away: int) -> void:
	sfx("miss")
	if d.phantom and active != null and active != d:
		var a: Fighter = active
		var room := 34.0 + (16.0 if a.mounted or a.bear or a.wolf or a.dragon or a.werewolf else 0.0)
		var nx := clampf(a.position.x - away * room, 20.0, W - 20.0)
		if absf(nx - a.position.x) >= room - 2.0:
			await _phantom_dodge(d, a, nx)
			return
	if d.ninja:
		await _log_dodge(d, away)
		return
	if d.kitsune:
		await _fox_dodge(d, away)
		return
	if d.vampire:
		if active != null and active != d:
			var va: Fighter = active
			var vroom := 30.0 + (16.0 if va.mounted or va.bear or va.wolf or va.dragon or va.werewolf else 0.0)
			var vx := clampf(va.position.x - away * vroom, 20.0, W - 20.0)
			if absf(vx - va.position.x) >= vroom - 2.0:
				await _bat_dodge(d, va, vx)
				return
		await _bat_dodge(d, null, clampf(d.position.x + away * 4.0, 20.0, W - 20.0))
		return
	if d.jester:
		await _tumble_dodge(d, away)
		return
	if d.acrobat:
		await _pole_dodge(d, away)
		return
	if d.clown:
		await _pratfall_dodge(d, away)
		return
	d.reacting = true
	d.set_pose("dodge")
	_text_pop("MISS", d.position + Vector2(-8, -48))
	for i in 4:
		d.position.x = clampf(d.position.x + away * 3, 20.0, W - 20.0)
		await wait(1)
	await wait(14)
	d.set_pose("ready")
	d.stance = "dodged"
	d.reacting = false


## Phantom thief dodge: gone in a puff of smoke, and back on the far side of
## the attacker, tipping the hat. Everyone turns around afterwards as needed.
func _phantom_dodge(d: Fighter, a: Fighter, nx: float) -> void:
	d.reacting = true
	_text_pop("MISS", d.position + Vector2(-8, -48))
	d.set_pose("crouch_low")
	_smoke(d.position)
	d.alpha = 0.0
	await wait(10)
	d.position.x = nx
	d.facing = 1 if a.position.x > nx else -1
	_smoke(d.position)
	d.set_pose("flick", {"noweapon": false})
	for i in 4:
		d.alpha = (i + 1) / 4.0
		await wait(1)
	_cards_burst(d.position + Vector2(0, -20), 6)
	await wait(12)
	d.set_pose("ready")
	d.stance = "dodged"
	d.reacting = false


## A little flurry of calling cards scattering from a point.
func _cards_burst(p: Vector2, n: int) -> void:
	for i in n:
		fx.append({"type": "card", "p": p, "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(40, 90),
			"life": 1.0, "age": 0.0, "fall": true})


func die(d: Fighter) -> void:
	await wait(14)
	sfx("death")
	d.set_pose("fallen")
	for i in 10:
		d.flash = 1.0 if i % 2 == 0 else 0.0
		await wait(3)
	if d.skeleton:
		# a skeleton does not fade: it comes apart, and the bones stay where
		# they clatter down
		sfx("thud", 1.3)
		_bone_burst(d, d.position + Vector2(0, -26.0 if d.mounted else -16.0), 14 if d.mounted else 9, true)
		d.alpha = 0.0
		await wait(30)
	else:
		var n := 40
		for i in n:
			d.alpha = 1.0 - float(i + 1) / n
			d.flash = 0.6
			await wait(1)
	d.alpha = 0.0
	var w: Fighter = enemy if d == player else player
	banner = _win_banner(w)
	banner_t = 2.2
	await wait(40)


func _tween_dim(target: float, frames: int) -> void:
	var start := dim
	for i in frames:
		dim = lerpf(start, target, float(i + 1) / frames)
		await wait(1)


func _tween_fade(target: float, frames: int) -> void:
	var start := fade
	for i in frames:
		fade = lerpf(start, target, float(i + 1) / frames)
		await wait(1)


# ---- the Vandal, the telekinetic, the mimic and Slimey ----


## A text pop centred over a point and kept on screen (8 px a letter).
func _callout(s: String, over: Vector2, col: Color) -> void:
	var w := s.length() * 8 - 2
	_text_pop(s, Vector2(clampf(over.x - w / 2.0, 4.0, W - 4.0 - w), over.y), col)


## A shower of gold coins bursting from a point; they bounce and lie there.
func _coin_burst(p: Vector2, n: int) -> void:
	for i in n:
		fx.append({"type": "coin", "p": p + Vector2(rng.randf_range(-3, 3), rng.randf_range(-3, 3)),
			"v": Vector2(rng.randf_range(-90, 90), -rng.randf_range(60, 160)), "spin": rng.randf() * TAU,
			"life": 1.0, "age": 0.0})


## Fly a piece of the Vandal's loot (a "loot" fx) from p0 to p1 over an arc.
func _loot_fly(e: Dictionary, p0: Vector2, p1: Vector2, speed: float, arc: float, power: bool) -> void:
	var n := maxi(4, int(p0.distance_to(p1) / speed))
	for i in n:
		var f := float(i + 1) / n
		e["p"] = p0.lerp(p1, f) - Vector2(0, sin(f * PI) * arc)
		if power and i % 2 == 0:
			_streak_fx(Vector2(e["p"]) - Vector2(signf(p1.x - p0.x) * 8.0, 0), 12.0)
		await wait(1)


## A new piece of loot at p; "age" starts past zero so it makes no throw
## sound until it is really thrown.
func _loot(kind: String, p: Vector2) -> Dictionary:
	var e := {"type": "loot", "kind": kind, "p": p, "spin": 0.0, "rate": 0.0, "life": 1.0, "age": 0.01}
	fx.append(e)
	return e


## Vandal far critical: he digs a marble bust of some emperor out of his
## loot sack, loads it into the sling and whirls it round his head, faster
## and faster; it cracks over the foe's head, bursts into chips of marble
## and knocks them flat.
## (exchange() plays the crit charge-up before a ranged critical and fades back after.)
func anim_marble_bust(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	a.set_pose("ready", {"loaded": false})
	var b := _loot("bust", a.position + Vector2(-dir * 6, -16))
	_callout("SPOILS OF ROME!", a.position + Vector2(0, -66), Color(1.0, 0.85, 0.4))
	var c0 := a.position + Vector2(dir * 2, -46)
	var p0: Vector2 = b["p"]
	for i in 10:
		b["p"] = p0.lerp(c0 + Vector2(dir * 9, 0), (i + 1) / 10.0) - Vector2(0, sin((i + 1) / 10.0 * PI) * 6.0)
		await wait(1)
	var ang := 0.0
	for i in 30:
		a.set_pose("aim", {"whirl": 0.5 + i * 0.05, "lean": -4.0 - i * 0.25, "loaded": false})
		ang += 0.3 + i * 0.012
		b["p"] = c0 + Vector2(cos(ang) * 9.0 * dir, sin(ang) * 2.6)
		b["spin"] = ang * dir
		if i % 6 == 0:
			sfx("whoosh", 0.75 + i * 0.03)
		await wait(1)
	_text_pop("WHIRR!", a.position + Vector2(dir * 2 - 14, -62), Color(0.8, 0.95, 0.6))
	a.glint = 1.0
	a.set_pose("release", {"lean": 24, "loaded": false})
	sfx("throw")
	b["rate"] = 16.0 * dir
	flash = 0.3
	await _loot_fly(b, Vector2(b["p"]), _head_pt(a, d), 11.0, 10.0, true)
	b["life"] = 0.0
	impact(a, d, true)
	_text_pop("CRACK!", d.position + Vector2(-14, -62), Color(1.0, 1.0, 0.95))
	for i in 18:
		fx.append({"type": "spark", "p": _head_pt(a, d), "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(40, 120),
			"col": Color(0.92, 0.9, 0.86) if i % 3 else Color(0.45, 0.62, 0.3), "life": 1.0, "age": 0.0})
	await wait(6)
	d.set_pose("fallen")
	shake = 5.0
	_dust(d.position)
	await wait(30)
	if d.hp > 0:
		d.set_pose("ready")
	a.set_pose("ready")
	await wait(8)


## Vandal close critical: a hop back, and three pieces of plunder slung at
## the foe one after another (a goblet, a candlestick, another goblet);
## then he swings the whole loot sack round his head on its cord and lets
## it go. It bursts over the foe in a shower of gold.
func anim_whole_sack(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var bx := clampf(a.position.x - dir * 16.0, 20.0, W - 20.0)
	for i in 6:
		a.position.x = lerpf(a.position.x, bx, 0.4)
		a.position.y = GROUND - sin((i + 1) / 6.0 * PI) * 6.0
		a.set_pose("ready")
		await wait(1)
	a.position = Vector2(bx, GROUND)
	_dust(a.position)
	for k in 3:
		a.set_pose("aim", {"whirl": 1.2, "loaded": false})
		await wait(7)
		a.set_pose("release", {"loaded": false})
		var e := _loot(["goblet", "candle", "goblet"][k], a.position + Vector2(dir * 12, -30))
		e["age"] = 0.0
		e["rate"] = 18.0 * dir
		var hp := _head_pt(a, d) + Vector2(0, rng.randf_range(-3, 6))
		await _loot_fly(e, Vector2(e["p"]), hp, 10.0, 6.0, false)
		e["life"] = 0.0
		_light_hit(a, d)
		d.set_pose("hurt", {"lean": -10})
		_coin_burst(hp, 2)
	var sk := _loot("sack", a.position + Vector2(-dir * 5, -15))
	_callout("THE WHOLE SACK!", a.position + Vector2(0, -66), Color(1.0, 0.85, 0.4))
	var c0 := a.position + Vector2(dir * 2, -46)
	var ang := 0.0
	for i in 24:
		a.set_pose("aim", {"whirl": 1.4 + i * 0.04, "lean": -6.0, "loaded": false})
		ang += 0.55
		sk["p"] = Vector2(sk["p"]).lerp(c0 + Vector2(cos(ang) * 11.0 * dir, sin(ang) * 3.0), 0.5 if i < 4 else 1.0)
		sk["spin"] = ang * dir * 0.5
		if i % 6 == 0:
			sfx("whoosh", 0.7)
		await wait(1)
	a.glint = 1.0
	a.set_pose("release", {"lean": 24, "loaded": false})
	sfx("throw")
	sk["rate"] = 10.0 * dir
	await _loot_fly(sk, Vector2(sk["p"]), d.position + Vector2(0, -22), 9.0, 14.0, true)
	sk["life"] = 0.0
	impact(a, d, true)
	shake = 7.0
	_text_pop("JACKPOT!", d.position + Vector2(-16, -62), Color(1.0, 0.85, 0.3))
	_coin_burst(d.position + Vector2(0, -22), 18)
	await wait(28)
	a.set_pose("ready")
	await wait(8)


const TK_COL := Color(0.45, 0.9, 1.0)


## A mote of telekinetic force drifting up off a point.
func _tk_mote(p: Vector2) -> void:
	fx.append({"type": "spark", "p": p + Vector2(rng.randf_range(-8, 8), rng.randf_range(-6, 6)),
		"v": Vector2(rng.randf_range(-20, 20), -rng.randf_range(20, 60)), "col": TK_COL, "life": 1.0, "age": 0.0})


## The telekinetic's grip closing on a spot: a ring on the ground and motes.
func _tk_grip(p: Vector2) -> void:
	fx.append({"type": "circle", "p": p, "col": TK_COL, "life": 1.0, "age": 0.0})
	for i in 6:
		_tk_mote(p + Vector2(0, -rng.randf_range(4, 28)))


## Carry a gripped fighter to `to` over n frames, shedding motes.
func _tk_move(d: Fighter, to: Vector2, n: int) -> void:
	var p0 := d.position
	to.x = clampf(to.x, 20.0, W - 20.0)
	for i in n:
		d.position = p0.lerp(to, float(i + 1) / n)
		if i % 2 == 0:
			_tk_mote(d.position + Vector2(0, -16))
		await wait(1)


## Telekinesis, the telekinetic's spell: the foe is gripped, hauled up off
## their feet, shaken, and slammed back down. A dodge leaves the grip
## closing on empty air.
func _spell_fling(a: Fighter, d: Fighter, tp: Vector2, crit: bool, miss: bool) -> void:
	_tk_grip(tp)
	if miss:
		for i in 3:
			_tk_mote(tp + Vector2(0, -14))
			await wait(4)
		return
	d.reacting = true
	d.set_pose("hurt")
	var gy := d.position.y
	var h := 26.0 if crit else 16.0
	for i in 10:
		d.position.y = gy - h * sin((i + 1) / 10.0 * PI * 0.5)
		if i % 3 == 0:
			_tk_mote(d.position + Vector2(0, -16))
		await wait(1)
	for i in (8 if crit else 6):
		d.position.x += 1.0 if i % 2 == 0 else -1.0
		await wait(1)
	a.set_pose("cast", {"lean": 10})
	for i in 4:
		d.position.y = minf(gy, d.position.y + h / 3.0)
		await wait(1)
	d.position.y = gy
	d.reacting = false
	d.set_pose("ready")
	_dust(d.position)


## Telekinetic far critical: the ground round the foe cracks and three
## slabs of rock tear loose and rise, the foe with them; the rocks circle
## and batter them one by one, then the foe is hauled high overhead and
## driven down into the earth.
## (exchange() plays the crit charge-up before a caster's critical and fades back after.)
func anim_upheaval(a: Fighter, d: Fighter) -> void:
	a.set_pose("cast_up")
	_tk_grip(d.position)
	shake = 3.0
	sfx("thud")
	_text_pop("RISE.", a.position + Vector2(-10, -60), TK_COL)
	var gy := d.position.y
	var rocks: Array = []
	for k in 3:
		var rx := d.position.x + (k - 1) * 14.0
		var r := {"type": "stone", "p": Vector2(rx, GROUND - 2.0), "power": false, "r": 3.6 - k * 0.4, "dir": Vector2.RIGHT,
			"life": 1.0, "age": 0.01}
		fx.append(r)
		rocks.append(r)
		_dust(Vector2(rx, GROUND))
	d.reacting = true
	d.set_pose("hurt")
	var ang := 0.0
	for i in 18:
		var f := (i + 1) / 18.0
		d.position.y = gy - 20.0 * f
		ang += 0.18
		for k in 3:
			var tgt := Vector2(d.position.x, d.position.y - 18.0) + Vector2(cos(ang + k * TAU / 3.0) * 20.0, sin(ang + k * TAU / 3.0) * 7.0)
			rocks[k]["p"] = Vector2(rocks[k]["p"]).lerp(tgt, 0.3)
		if i % 4 == 0:
			_tk_mote(d.position + Vector2(0, -16))
		await wait(1)
	# round and round, then each rock in turn smashes into them
	for k in 3:
		for j in 6:
			ang += 0.3
			for m in range(k, 3):
				rocks[m]["p"] = Vector2(d.position.x, d.position.y - 18.0) + Vector2(cos(ang + m * TAU / 3.0) * 20.0, sin(ang + m * TAU / 3.0) * 7.0)
			await wait(1)
		var rp: Vector2 = rocks[k]["p"]
		for j in 3:
			rocks[k]["p"] = rp.lerp(d.position + Vector2(0, -18), (j + 1) / 3.0)
			await wait(1)
		rocks[k]["life"] = 0.0
		_light_hit(a, d)
		for i in 6:
			fx.append({"type": "spark", "p": d.position + Vector2(0, -18), "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(40, 100),
				"col": Color(0.6, 0.57, 0.52), "life": 1.0, "age": 0.0})
		d.set_pose("hurt", {"lean": -14 + k * 14})
	# hauled high, then down
	a.set_pose("cast_up")
	for i in 10:
		d.position.y = lerpf(d.position.y, gy - 56.0, 0.3)
		await wait(1)
	await wait(6)
	a.glint = 1.0
	a.set_pose("cast", {"lean": 12})
	for i in 5:
		d.position.y = minf(gy, d.position.y + 14.0)
		_streak_fx(d.position + Vector2(0, -40), 10.0)
		await wait(1)
	d.position.y = gy
	d.reacting = false
	d.set_pose("fallen")
	impact(a, d, true)
	shake = 9.0
	_dust(d.position)
	_dust(d.position + Vector2(8, 0))
	await wait(26)
	if d.hp > 0:
		d.set_pose("ready")
	a.set_pose("ready")
	await wait(6)


## Telekinetic close critical: he takes hold of the foe and simply throws
## them about: into the dirt on one side, then the other, then the first
## again; then up, high, and one last time straight down, hard.
func anim_ragdoll(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	a.set_pose("cast")
	_tk_grip(d.position)
	_text_pop("RAGDOLL.", a.position + Vector2(-18, -60), TK_COL)
	d.reacting = true
	d.set_pose("hurt")
	var home := d.position
	var gy := home.y
	await _tk_move(d, home + Vector2(0, -22), 10)
	var xs := [home.x + dir * 22.0, home.x - dir * 8.0, home.x + dir * 12.0]
	var leans := [30.0, -30.0, 24.0]
	for k in 3:
		a.set_pose("cast_up" if k % 2 == 1 else "cast", {"lean": 8.0 if k % 2 == 0 else -6.0})
		await _tk_move(d, Vector2(xs[k], gy - 22.0), 5)
		d.set_pose("hurt", {"lean": leans[k], "crouch": 6})
		await _tk_move(d, Vector2(xs[k], gy), 3)
		_light_hit(a, d)
		_dust(d.position)
		shake = 3.0
		sfx("thud")
		await wait(4)
		await _tk_move(d, d.position + Vector2(0, -24), 6)
	a.set_pose("cast_up")
	await _tk_move(d, Vector2(home.x, gy - 50.0), 10)
	await wait(6)
	a.glint = 1.0
	a.set_pose("cast", {"lean": 12})
	await _tk_move(d, Vector2(home.x, gy), 4)
	d.position.y = gy
	d.reacting = false
	d.set_pose("fallen")
	impact(a, d, true)
	shake = 9.0
	_dust(d.position)
	_dust(d.position + Vector2(-8, 0))
	await wait(26)
	if d.hp > 0:
		d.set_pose("ready")
	a.set_pose("ready")
	await wait(6)


## Mimic far critical: it sits shut and still, just a treasure chest, a
## glint of gold at the lock... then the lid yawns open and it spits a
## stream of gold coins at the foe, hops in after them and bites down.
func anim_fools_gold(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("idle", {"maw": 0.0})
	for i in 3:
		fx.append({"type": "spark", "p": a.position + Vector2(dir * rng.randf_range(-6, 8), -rng.randf_range(10, 18)), "v": Vector2(0, -10),
			"col": Color(1.0, 0.9, 0.4), "life": 1.0, "age": 0.0})
		sfx("coin", 1.4)
		await wait(8)
	_callout("FOOL'S GOLD!", a.position + Vector2(0, -54), Color(1.0, 0.85, 0.3))
	a.set_pose("crit_ready")
	await wait(10)
	a.set_pose("slash", {"lunge": 2, "maw": 1.0, "dip": 0.0})
	var mouth := a.position + Vector2(dir * 6, -16)
	var tgt := d.position + Vector2(0, -20)
	for i in 14:
		var v := (tgt - mouth) / 0.32 + Vector2(rng.randf_range(-20, 20), -50.0 + rng.randf_range(-30, 10))
		fx.append({"type": "coin", "p": mouth, "v": v, "spin": rng.randf() * TAU, "life": 1.0, "age": 0.0})
		if i == 6 or i == 12:
			_light_hit(a, d)
			d.set_pose("hurt", {"lean": -10})
		await wait(2)
	var x0 := a.position.x
	var xt := d.position.x - dir * (_reach(a, d) - 2.0)
	for k in 2:
		var p0 := a.position
		var p1 := Vector2(lerpf(x0, xt, (k + 1) / 2.0), GROUND)
		a.set_pose("jump", {"maw": 0.3, "paw": 0.0})
		for i in 9:
			var f := float(i + 1) / 9.0
			a.position = p0.lerp(p1, f) - Vector2(0, sin(f * PI) * 12.0)
			await wait(1)
		a.position = p1
		a.set_pose("lowwind")
		_dust(p1)
		sfx("thud")
		await wait(4)
	a.glint = 1.0
	a.set_pose("crit_ready")
	await wait(6)
	a.set_pose("slash", {"lunge": 10, "maw": 1.0, "dip": 0.0})
	a.position.x += dir * 6.0
	await wait(3)
	a.set_pose("slash", {"lunge": 10, "maw": 0.0})
	_text_pop("CHOMP!", d.position + Vector2(-14, -58), Color(1.0, 0.9, 0.6))
	impact(a, d, true)
	await wait(22)
	a.set_pose("ready")
	await wait(8)
	await _tween_dim(0.0, 12)


## Mimic close critical: the tongue lashes out and wraps the foe, reels
## them in to the open lid, and the chest slams shut on them, chomping
## once, twice, three times, before spitting them back out.
func anim_devour(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready")
	await wait(10)
	a.set_pose("ready", {"maw": 1.0, "paw": 1.8, "lunge": 3})
	sfx("whoosh")
	await wait(4)
	_light_hit(a, d)
	_text_pop("SHLUP!", d.position + Vector2(-14, -58), Color(1.0, 0.55, 0.7))
	d.reacting = true
	d.set_pose("hurt", {"lean": 20})
	var home := d.position
	var mx := a.position.x + dir * 14.0
	for i in 10:
		var f := float(i + 1) / 10.0
		d.position.x = lerpf(home.x, mx, f)
		a.set_pose("ready", {"maw": 1.0, "paw": 1.8 * (1.0 - f), "lunge": 3})
		await wait(1)
	for k in 3:
		a.set_pose("slash", {"lunge": 4, "maw": 0.0, "dip": 0.5})
		_text_pop("CHOMP!", Vector2(mx - 14 + (k - 1) * 8, home.y - 50 - k * 6), Color(1.0, 0.9, 0.6))
		_light_hit(a, d)
		d.set_pose("hurt", {"crouch": 6, "lean": -10 + k * 10})
		await wait(6)
		a.set_pose("ready", {"maw": 1.0, "rise": 0.4})
		await wait(5)
	_text_pop("PTOO!", a.position + Vector2(dir * 4 - 10, -40), Color(1.0, 0.55, 0.7))
	a.set_pose("slash", {"lunge": 8, "maw": 1.0})
	for i in 8:
		var f := float(i + 1) / 8.0
		d.position = Vector2(lerpf(mx, home.x, f), home.y - sin(f * PI) * 10.0)
		await wait(1)
	d.position = home
	d.reacting = false
	impact(a, d, true)
	shake = 6.0
	await wait(18)
	a.set_pose("ready")
	await wait(6)
	await _tween_dim(0.0, 12)


## Slimey far critical: it boings over in two little hops and lands on the
## foe's head. Boing. Boing. BOING! Then it bounces back down in front of
## them, very pleased with itself.
func anim_boing_boing(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var blue := Color(0.6, 0.85, 1.0)
	await _crit_charge(a)
	a.set_pose("lowwind")
	await wait(8)
	var x0 := a.position.x
	var xt := d.position.x - dir * (_reach(a, d) + 12.0)
	for k in 2:
		var p0 := a.position
		var p1 := Vector2(lerpf(x0, xt, (k + 1) / 2.0), GROUND)
		a.set_pose("jump", {"rise": 0.6, "maw": 0.2, "paw": 0.0})
		for i in 8:
			var f := float(i + 1) / 8.0
			a.position = p0.lerp(p1, f) - Vector2(0, sin(f * PI) * 12.0)
			await wait(1)
		a.position = p1
		a.set_pose("lowwind")
		_dust(p1)
		await wait(4)
	var hy := 46.0 if d.mounted or d.bear or d.elephant or d.dragon else 34.0
	var head := Vector2(d.position.x, d.position.y - hy)
	var p2 := a.position
	a.trail = true
	a.set_pose("jump", {"rise": 0.8, "maw": 0.4, "paw": 0.0})
	for i in 14:
		var f := float(i + 1) / 14.0
		a.position = p2.lerp(head, f) - Vector2(0, sin(f * PI) * 30.0)
		await wait(1)
	var words := ["BOING", "BOING", "BOING!"]
	for k in 3:
		a.position = head
		a.set_pose("plunge", {"dip": 1.0, "lunge": 0, "maw": 0.4})
		d.set_pose("hurt", {"crouch": 4 + k * 3})
		if k < 2:
			_light_hit(a, d)
		else:
			impact(a, d, true)
			shake = 6.0
		_text_pop(words[k], head + Vector2(-12 + k * 4, -16 - k * 7), blue)
		sfx("thud", 1.5 + k * 0.2)
		await wait(4)
		if k < 2:
			a.set_pose("jump", {"rise": 1.0, "maw": 0.6, "paw": 0.0})
			var hgt := 18.0 + k * 10.0
			for i in 10:
				var f := float(i + 1) / 10.0
				a.position = head - Vector2(0, sin(f * PI) * hgt)
				await wait(1)
	await wait(8)
	var land := Vector2(clampf(d.position.x - dir * _reach(a, d), 20.0, W - 20.0), GROUND)
	a.set_pose("jump", {"rise": 0.6, "paw": 0.0})
	for i in 12:
		var f := float(i + 1) / 12.0
		a.position = head.lerp(land, f) - Vector2(0, sin(f * PI) * 14.0)
		await wait(1)
	a.position = land
	a.trail = false
	_dust(land)
	a.set_pose("lowwind")
	await wait(6)
	a.set_pose("ready")
	await wait(10)
	await _tween_dim(0.0, 12)


## Slimey close critical: "!" It quivers, puffs itself up, and keeps on
## puffing until it is enormous, then flops forward onto the foe with all
## of its weight, and shrinks back down with a pop.
func anim_super_size(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var blue := Color(0.6, 0.85, 1.0)
	await _crit_charge(a)
	var s0 := a.size
	var big := s0 * 3.4
	_text_pop("!", a.position + Vector2(-2, -24), Color.WHITE)
	var x0 := a.position.x
	for i in 10:
		a.set_pose("ready", {"rise": 0.3 * (i % 2)})
		a.position.x = x0 + (1.0 if i % 2 == 0 else -1.0)
		await wait(1)
	a.position.x = x0
	_callout("SUPER SIZE!", a.position + Vector2(0, -66), blue)
	sfx("charge", 1.4)
	for i in 24:
		var f := float(i + 1) / 24.0
		a.size = lerpf(s0, big, f * f)
		a.set_pose("crit_ready", {"rise": 0.6, "maw": 0.4, "paw": 0.0})
		if i % 6 == 0:
			shake = 1.5
		await wait(1)
	a.glint = 1.0
	await wait(10)
	var x1 := d.position.x - dir * 8.0
	a.set_pose("slash", {"lunge": 10, "maw": 1.0, "dip": 0.0, "rise": 0.4})
	for i in 6:
		a.position.x = lerpf(x0, x1, (i + 1) / 6.0)
		await wait(1)
	a.set_pose("plunge", {"dip": 1.0, "lunge": 6, "maw": 0.4})
	impact(a, d, true)
	d.set_pose("hurt", {"crouch": 12})
	shake = 9.0
	_text_pop("SQUISH!", d.position + Vector2(-18, -60), blue)
	for i in 20:
		fx.append({"type": "spark", "p": d.position + Vector2(rng.randf_range(-12, 12), -4), "v": Vector2(rng.randf_range(-120, 120), -rng.randf_range(20, 130)),
			"col": Color(0.45, 0.75, 1.0), "life": 1.0, "age": 0.0})
	await wait(20)
	for i in 8:
		a.size = lerpf(big, s0, (i + 1) / 8.0)
		await wait(1)
	a.size = s0
	_text_pop("POP!", a.position + Vector2(-8, -24), Color.WHITE)
	sfx("click", 1.5)
	var x2 := clampf(d.position.x - dir * _reach(a, d), 20.0, W - 20.0)
	a.set_pose("jump", {"rise": 0.6, "paw": 0.0})
	for i in 8:
		var f := float(i + 1) / 8.0
		a.position = Vector2(lerpf(x1, x2, f), GROUND - sin(f * PI) * 10.0)
		await wait(1)
	a.position = Vector2(x2, GROUND)
	_dust(a.position)
	a.set_pose("ready")
	await wait(10)
	await _tween_dim(0.0, 12)


# ---- the outlaw, the spy, the goblin slinger, the highlander, the berserker ----


## Fly an arrow (an "arrow" fx) straight from `from` to `to`, `speed` px a
## frame, pointing along its path.
func _arrow_fly(a: Fighter, from: Vector2, to: Vector2, speed: float, power: bool) -> void:
	var w := {"type": "arrow", "p": from, "v": Vector2.ZERO, "facing": float(a.facing), "dirv": (to - from).normalized(),
		"power": power, "pal": a.pal, "life": 1.0, "age": 0.0}
	fx.append(w)
	var n := maxi(3, int(from.distance_to(to) / speed))
	for i in n:
		w["p"] = from.lerp(to, float(i + 1) / n)
		await wait(1)
	w["life"] = 0.0


## Outlaw far critical: he flips a coin high into the air ("HEADS!"), draws
## and shoots it at the top of its arc; the arrow pings off the coin and
## glances down onto the foe.
## (exchange() plays the crit charge-up before a ranged critical and fades back after.)
func anim_trick_shot(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	a.set_pose("ready", {"nock": false})
	var c := _loot("coin", a.position + Vector2(dir * 6, -22))
	c["rate"] = 9.0
	sfx("coin", 1.2)
	var top := Vector2(lerpf(a.position.x, d.position.x, 0.5), GROUND - 96.0)
	var c0: Vector2 = c["p"]
	_callout("HEADS!", a.position + Vector2(0, -60), Color(1.0, 0.85, 0.3))
	for i in 26:
		var f := float(i + 1) / 26.0
		c["p"] = Vector2(lerpf(c0.x, top.x, f), lerpf(c0.y, top.y, 1.0 - (1.0 - f) * (1.0 - f)))
		var aim := rad_to_deg((Vector2(c["p"]) - (a.position + Vector2(dir * 12, -22))).angle())
		var local := aim if dir == 1 else 180.0 - aim
		a.set_pose("aim", {"sword": wrapf(local, -180.0, 180.0), "draw": minf(1.0, f * 1.6)})
		if i == 16:
			a.glint = 1.0
		await wait(1)
	a.set_pose("aim", {"sword": a.pose["sword"], "draw": 0.0, "nock": false})
	await _arrow_fly(a, a.position + Vector2(dir * 12, -22), Vector2(c["p"]), 14.0, true)
	sfx("parry", 1.4)
	flash = 0.4
	for i in 10:
		fx.append({"type": "spark", "p": c["p"], "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(40, 110),
			"col": Color(1.0, 0.9, 0.5), "life": 1.0, "age": 0.0})
	_callout("PING!", Vector2(c["p"]) + Vector2(0, -16), Color.WHITE)
	c["rate"] = 30.0
	var cp: Vector2 = c["p"]
	var hp := _head_pt(a, d)
	var cv := Vector2(dir * 40.0, -60.0)
	await _arrow_fly(a, cp, hp, 13.0, true)
	c["life"] = 0.0
	fx.append({"type": "coin", "p": cp, "v": cv, "spin": 0.0, "life": 1.0, "age": 0.0})
	impact(a, d, true)
	_text_pop("TAILS.", d.position + Vector2(-20, -62), Color(1.0, 0.85, 0.3))
	await wait(26)
	a.set_pose("ready")
	await wait(8)


## Outlaw close critical: he strides up to the foe with the bow drawn and
## levelled at their face: "STAND AND DELIVER!" They flinch and their purse
## spills; he looses three arrows point-blank and backs off again.
func anim_stand_and_deliver(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var x0 := a.position.x
	var xt := clampf(d.position.x - dir * 34.0, 20.0, W - 20.0)
	a.set_pose("aim", {"draw": 0.6})
	var k := 0
	while absf(xt - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, xt, 2.5)
		a.position.y = GROUND - absf(sin(k * 0.5)) * 1.5
		k += 1
		await wait(1)
	a.position.y = GROUND
	a.set_pose("aim", {"draw": 1.0})
	_callout("STAND AND DELIVER!", a.position + Vector2(0, -62), Color(1.0, 0.85, 0.4))
	await wait(20)
	d.set_pose("hurt", {"lean": -12, "arm": -100})
	_coin_burst(d.position + Vector2(0, -16), 8)
	await wait(14)
	for s in 3:
		a.set_pose("aim", {"draw": 1.0})
		await wait(4)
		a.set_pose("aim", {"draw": 0.0, "nock": false})
		await _arrow_fly(a, a.position + Vector2(dir * 14, -19), d.position + Vector2(-dir * 3, -20 - s * 3), 12.0, s == 2)
		if s < 2:
			_light_hit(a, d)
		else:
			impact(a, d, true)
		await wait(3)
	await wait(14)
	a.set_pose("ready")
	k = 0
	while absf(x0 - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, x0, 3.0)
		await wait(1)
	await wait(6)


## Goblin slinger far critical: he heaves a rock far too big for him into
## the sling ("HNNNG!"), staggers about whirling it round his head, and
## lobs it sky-high; it comes down on the foe's head. BONK.
func anim_boulder(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var x0 := a.position.x
	var rk := _loot("rock", a.position + Vector2(dir * 8, -4))
	rk["r"] = 5.0
	a.set_pose("ready", {"crouch": 6, "loaded": false})
	_callout("HNNNG!", a.position + Vector2(0, -50), Color(0.8, 1.0, 0.45))
	var r0: Vector2 = rk["p"]
	var c0 := a.position + Vector2(dir * 2, -42)
	for i in 18:
		var f := float(i + 1) / 18.0
		rk["p"] = r0.lerp(c0 + Vector2(dir * 8, 0), f) + Vector2(sin(i * 1.7) * 1.0, 0)
		a.position.x = x0 + sin(i * 1.3) * 1.5
		await wait(1)
	var ang := 0.0
	for i in 36:
		a.set_pose("aim", {"whirl": 0.4 + i * 0.03, "lean": -6.0 + sin(i * 0.4) * 8.0, "loaded": false})
		ang += 0.22 + i * 0.006
		a.position.x = x0 + sin(i * 0.3) * 4.0
		var cc := a.position + Vector2(dir * 2, -42)
		rk["p"] = cc + Vector2(cos(ang) * 10.0 * dir, sin(ang) * 3.0)
		rk["spin"] = ang
		if i % 8 == 0:
			sfx("whoosh", 0.6)
		await wait(1)
	a.position.x = x0
	a.glint = 1.0
	a.set_pose("release", {"lean": 20, "loaded": false})
	sfx("throw", 0.8)
	rk["rate"] = 6.0 * dir
	await _loot_fly(rk, Vector2(rk["p"]), _head_pt(a, d) + Vector2(0, -4), 6.0, 70.0, false)
	rk["life"] = 0.0
	impact(a, d, true)
	shake = 8.0
	_text_pop("BONK!", d.position + Vector2(-14, -62), Color(1.0, 1.0, 0.8))
	for i in 14:
		fx.append({"type": "spark", "p": _head_pt(a, d), "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(40, 110),
			"col": Color(0.6, 0.57, 0.52), "life": 1.0, "age": 0.0})
	d.set_pose("hurt", {"crouch": 10})
	_dust(d.position)
	await wait(26)
	a.set_pose("ready")
	await wait(8)


## Goblin slinger close critical: "HEHEHE!" A fistful of dirt flung in the
## foe's eyes, and while they rub at them, five stones in a row, the last
## one whistling.
func anim_pocket_sand(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	_callout("HEHEHE!", a.position + Vector2(0, -46), Color(0.8, 1.0, 0.45))
	a.set_pose("ready", {"loaded": false, "crouch": 4})
	await wait(10)
	a.set_pose("release", {"loaded": false})
	sfx("throw", 1.3)
	var hp := _head_pt(a, d)
	for i in 20:
		var p0 := a.position + Vector2(dir * 8, -16)
		fx.append({"type": "spark", "p": p0, "v": (hp - p0) * rng.randf_range(2.4, 3.6) + Vector2(rng.randf_range(-30, 30), rng.randf_range(-40, 20)),
			"col": Color(0.6, 0.45, 0.28), "life": 1.0, "age": 0.0})
	await wait(10)
	_text_pop("MY EYES!", d.position + Vector2(-30, -60), Color(1.0, 0.7, 0.6))
	d.set_pose("hurt", {"lean": -16, "arm": -110})
	for s in 5:
		a.set_pose("aim", {"whirl": 1.6})
		await wait(4)
		a.set_pose("release")
		var last := s == 4
		await _stone_fly(a.position + Vector2(dir * 10, -26), _head_pt(a, d) + Vector2(0, rng.randf_range(-4, 4)), 14.0, 2.0, last)
		if last:
			impact(a, d, true)
		else:
			_light_hit(a, d)
			d.set_pose("hurt", {"lean": -10 + (s % 2) * 6, "arm": -110})
	await wait(22)
	a.set_pose("ready")
	await wait(8)


## Spy far critical: a puff of smoke and he is simply gone. The foe looks
## about ("?")... and he is standing behind them. "BEHIND YOU." One stab in
## the back, and he vanishes again, back where he was.
func anim_behind_you(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var home := a.position
	_smoke(a.position)
	for i in 8:
		a.modulate.a = 1.0 - (i + 1) / 8.0
		await wait(1)
	await wait(10)
	_text_pop("?", d.position + Vector2(-2, -46), Color.WHITE)
	d.set_pose("ready", {"lean": -8})
	await wait(20)
	a.position = Vector2(clampf(d.position.x + dir * 22.0, 20.0, W - 20.0), GROUND)
	a.facing = -dir
	a.set_pose("ready")
	_smoke(a.position)
	for i in 6:
		a.modulate.a = (i + 1) / 6.0
		await wait(1)
	_callout("BEHIND YOU.", a.position + Vector2(0, -56), Color(0.85, 0.85, 1.0))
	await wait(16)
	a.glint = 1.0
	a.set_pose("thrust_wind")
	await wait(4)
	a.set_pose("thrust", {"echo": 2})
	impact(a, d, true)
	await wait(18)
	_smoke(a.position)
	for i in 6:
		a.modulate.a = 1.0 - (i + 1) / 6.0
		await wait(1)
	a.position = Vector2(clampf(d.position.x - dir * _reach(a, d), 20.0, W - 20.0), GROUND)
	a.facing = dir
	a.set_pose("ready")
	_smoke(a.position)
	for i in 6:
		a.modulate.a = (i + 1) / 6.0
		await wait(1)
	a.modulate = Color.WHITE
	await wait(8)
	await _tween_dim(0.0, 12)


## Spy close critical: he whips off his cloak and throws it over the foe's
## head; three stabs through the cloth while they struggle blind, and as it
## slides off, the last one.
func anim_cloak_and_dagger(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("windup")
	await wait(6)
	a.spy_cloak = false
	var cl := {"type": "cloth", "p": a.position + Vector2(-dir * 2, -24), "col": a.pal["cloak"], "life": 1.0, "age": 0.0}
	fx.append(cl)
	var c0: Vector2 = cl["p"]
	var c1 := d.position + Vector2(0, -30)
	a.set_pose("slash")
	for i in 10:
		var f := float(i + 1) / 10.0
		cl["p"] = c0.lerp(c1, f) - Vector2(0, sin(f * PI) * 12.0)
		await wait(1)
	_text_pop("MMPH!", d.position + Vector2(-16, -50), Color.WHITE)
	for k in 3:
		d.set_pose("hurt", {"lean": -12 + k * 12, "arm": -100})
		a.set_pose("thrust_wind")
		await wait(3)
		a.set_pose("thrust", {"echo": 1})
		_light_hit(a, d)
		cl["p"] = c1 + Vector2(rng.randf_range(-2, 2), rng.randf_range(-1, 1))
		await wait(6)
	cl["fall"] = true
	cl["v"] = Vector2(dir * 20, 0)
	a.set_pose("thrust_wind")
	a.glint = 1.0
	await wait(8)
	a.set_pose("thrust", {"echo": 3})
	impact(a, d, true)
	await wait(20)
	cl["life"] = 0.0
	a.spy_cloak = true
	_smoke(a.position)
	a.set_pose("ready")
	await wait(8)
	await _tween_dim(0.0, 12)


## Highlander far critical: he plants the claymore, hefts a whole tree-trunk
## caber upright ("HUP!"), runs and tosses it end over end; it crashes down
## across the foe, and he charges in after it and cleaves it, and them, in
## two.
func anim_caber_toss(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("windup", {"noweapon": true, "arm": -80})
	var cb := _loot("caber", a.position + Vector2(dir * 4, -18))
	cb["spin"] = -PI / 2.0
	_callout("HUP!", a.position + Vector2(0, -62), Color(1.0, 0.85, 0.5))
	for i in 12:
		cb["p"] = a.position + Vector2(dir * 4, -18 - (i + 1) * 0.8)
		await wait(1)
	var x0 := a.position.x
	for i in 12:
		a.position.x = x0 + dir * (i + 1) * 1.6
		a.position.y = GROUND - absf(sin(i * 0.6)) * 2.0
		cb["p"] = a.position + Vector2(dir * 4, -28 + sin(i * 0.6))
		await wait(1)
	a.position.y = GROUND
	a.set_pose("slash", {"noweapon": true})
	sfx("throw", 0.6)
	var p0: Vector2 = cb["p"]
	var p1 := d.position + Vector2(0, -14)
	for i in 22:
		var f := float(i + 1) / 22.0
		cb["p"] = p0.lerp(p1, f) - Vector2(0, sin(f * PI) * 40.0)
		cb["spin"] = -PI / 2.0 + dir * f * PI * 1.5
		await wait(1)
	_light_hit(a, d)
	shake = 5.0
	_dust(d.position)
	d.set_pose("hurt", {"crouch": 8})
	_text_pop("THUD!", d.position + Vector2(-14, -54), Color(1.0, 0.85, 0.5))
	a.set_pose("ready")
	await wait(10)
	a.trail = true
	a.set_pose("crit_dash")
	var xt := d.position.x - dir * (_reach(a, d) - 2.0)
	while absf(xt - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, xt, 8.0)
		await wait(1)
	a.trail = false
	a.set_pose("windup", {"echo": 1})
	a.glint = 1.0
	await wait(6)
	a.set_pose("slash", {"echo": 3})
	_arc(a, -120, 80, 28, Color(1.0, 0.95, 0.8))
	cb["life"] = 0.0
	for i in 16:
		fx.append({"type": "spark", "p": d.position + Vector2(rng.randf_range(-14, 14), -12), "v": Vector2(rng.randf_range(-90, 90), -rng.randf_range(30, 120)),
			"col": Color(0.6, 0.42, 0.24), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	await wait(24)
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Highlander close critical: a few springing steps of a highland jig,
## hands on hips, "HEUCH!", then the claymore spins round him twice and
## comes down in one great two-handed blow.
func anim_highland_fling(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var x0 := a.position.x
	_callout("HEUCH!", a.position + Vector2(0, -62), Color(1.0, 0.85, 0.5))
	for k in 4:
		a.set_pose("idle", {"lean": 10.0 if k % 2 == 0 else -10.0, "stance": 2})
		for i in 6:
			a.position.y = GROUND - sin((i + 1) / 6.0 * PI) * 7.0
			a.position.x = x0 + (1.0 if k % 2 == 0 else -1.0) * sin((i + 1) / 6.0 * PI) * 2.0
			await wait(1)
		a.position = Vector2(x0, GROUND)
		sfx("thud", 1.6)
		await wait(2)
	for k in 2:
		a.set_pose("windup", {"echo": 2})
		await wait(3)
		a.set_pose("slash", {"echo": 3})
		_arc(a, -170, 170, 24, Color(0.9, 0.95, 1.0))
		_light_hit(a, d)
		await wait(4)
		a.set_pose("slash_up", {"echo": 2})
		await wait(4)
	a.set_pose("crit_ready")
	a.glint = 1.0
	await wait(10)
	a.set_pose("slash", {"echo": 3})
	_arc(a, -130, 80, 30, Color.WHITE)
	impact(a, d, true)
	shake = 8.0
	_dust(d.position)
	await wait(24)
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Berserker far critical: he throws back his head and roars, the bear
## pelt bristling, and charges; one great leap and both axes come down
## together.
func anim_bear_shirt(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready")
	fx.append({"type": "roar", "p": a.position + Vector2(dir * 14, -32), "facing": dir, "life": 1.0, "age": 0.0})
	_callout("RAAARGH!", a.position + Vector2(0, -62), Color(1.0, 0.4, 0.35))
	shake = 4.0
	await wait(20)
	a.trail = true
	a.set_pose("crit_dash")
	var xj := d.position.x - dir * (_reach(a, d) + 26.0)
	while (xj - a.position.x) * dir > 0.5:
		a.position.x = move_toward(a.position.x, xj, 7.0)
		await wait(1)
	var p0 := a.position
	var p1 := Vector2(d.position.x - dir * (_reach(a, d) - 6.0), GROUND)
	a.set_pose("jump")
	for i in 12:
		var f := float(i + 1) / 12.0
		a.position = p0.lerp(p1, f) - Vector2(0, sin(f * PI) * 30.0)
		if i == 5:
			a.set_pose("windup", {"echo": 1})
			a.glint = 1.0
		await wait(1)
	a.position = p1
	a.set_pose("plunge", {"echo": 3})
	_arc(a, -140, 70, 26, Color(1.0, 0.5, 0.4))
	impact(a, d, true)
	shake = 9.0
	_dust(p1)
	a.trail = false
	await wait(24)
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Berserker close critical: the red mist comes down: the whole field
## washes blood-red and he hacks with both axes, left, right, left, right,
## faster and faster, then brings both down at once.
func anim_red_mist(a: Fighter, d: Fighter) -> void:
	await _crit_charge(a)
	var mist := {"type": "redmist", "decay": 0.0, "life": 1.0, "age": 0.0}
	fx.append(mist)
	_callout("RED MIST", a.position + Vector2(0, -62), Color(1.0, 0.35, 0.3))
	a.set_pose("crit_ready")
	sfx("roar", 1.2)
	await wait(14)
	for k in 6:
		var gap := maxi(1, 4 - k / 2)
		a.set_pose("windup" if k % 2 == 0 else "lowwind", {"echo": 1})
		await wait(gap)
		if k % 2 == 0:
			a.set_pose("slash", {"echo": 2})
			_arc(a, -110, 70, 20, Color(1.0, 0.6, 0.55))
		else:
			a.set_pose("slash_up", {"echo": 2})
			_arc(a, 80, -90, 19, Color(1.0, 0.6, 0.55))
		_light_hit(a, d)
		d.set_pose("hurt", {"lean": -10 + (k % 2) * 8})
		await wait(gap + 1)
	a.set_pose("crit_ready", {"echo": 2})
	a.glint = 1.0
	await wait(8)
	a.set_pose("slash", {"echo": 3})
	_arc(a, -130, 80, 28, Color.WHITE)
	_arc(a, -130, 80, 24, Color(1.0, 0.4, 0.35))
	impact(a, d, true)
	shake = 9.0
	mist["decay"] = 1.2
	await wait(24)
	a.stance = "low"
	await _tween_dim(0.0, 12)


# ---- the magitek engineer ----


const AETHER_COL := Color(0.5, 1.0, 0.85)


## A crackling arc of aether from `from` to `to`: a jagged chain of short
## rays that flickers out in a few frames.
func _aether_arc(from: Vector2, to: Vector2, w: float) -> void:
	var n := maxi(2, int(from.distance_to(to) / 7.0))
	var nrm := (to - from).normalized().orthogonal()
	var prev := from
	for i in range(1, n + 1):
		var q := from.lerp(to, float(i) / n)
		if i < n:
			q += nrm * rng.randf_range(-4.0, 4.0)
		fx.append({"type": "beam", "a": prev, "b": q, "w": w, "col": AETHER_COL, "life": rng.randf_range(0.6, 1.0), "age": 0.0})
		prev = q


## A puff of steam (white) or smoke (grey) drifting up off a point.
func _mk_vent(p: Vector2, v: Vector2, r: float, smoke: bool) -> void:
	var e := {"type": "puff", "p": p, "v": v, "r": r, "life": 1.0, "age": 0.0}
	if smoke:
		e["col"] = Color(0.4, 0.4, 0.42)
	fx.append(e)


## Where the engineer's core pack sits on screen (on the back, between the
## shoulder blades).
func _pack_pt(a: Fighter) -> Vector2:
	return a.position + Vector2(-a.facing * 7.0, -21.0) * a.size


## Aether Cannon, the engineer's spell: the crystal flares, the cannon kicks
## and a bolt of aether shoots out straight and bursts on the target in a
## crackle of arcs; the breech vents a breath of steam.
func _spell_arcbolt(a: Fighter, tp: Vector2, big: bool) -> void:
	a.set_pose("cast", {"charge": 1.0})
	await wait(1)
	var m := _whip_tip(a)
	var tgt := tp + Vector2(0, -18)
	sfx("gun", 0.7 if big else 0.85)
	flash = 0.3
	a.set_pose("cast", {"charge": 0.4, "lean": -14})
	fx.append({"type": "orb", "a": m, "b": m.lerp(tgt, 0.5), "c": tgt, "dur": 0.2 if big else 0.26, "big": big,
		"col": AETHER_COL, "life": 1.0, "age": 0.0})
	_mk_vent(m, Vector2(a.facing * 20.0, -10.0), 2.0, false)
	await wait(12 if big else 15)
	a.set_pose("cast", {"charge": 0.2})
	sfx("thunder", 1.5, -4.0)
	flash = 0.45 if big else 0.25
	shake = maxf(shake, 4.0 if big else 2.0)
	for k in (5 if big else 3):
		_aether_arc(tgt, tgt + Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(10, 20 if big else 14), 1.2)
	for i in (14 if big else 8):
		fx.append({"type": "spark", "p": tgt, "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(40, 120),
			"col": AETHER_COL, "life": 1.0, "age": 0.0})
	fx.append({"type": "circle", "p": tp, "col": AETHER_COL, "life": 1.0, "age": 0.0})
	_mk_vent(_pack_pt(a) + Vector2(0, -8), Vector2(-a.facing * 6.0, -18.0), 1.6, false)


## Magitek engineer far critical: she snaps the goggles down and braces;
## the core pack screams as the crystal charges, motes of aether streaming
## into the muzzle and steam hissing off the stacks, the gauge needle in the
## red. Then a beam as thick as she is tears across the field through the
## foe, shoving her back in the dirt; after, the pack vents in a great cloud
## and the goggles go back up.
## (exchange() plays the crit charge-up before a caster's critical and fades back after.)
func anim_overcharge(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var x0 := a.position.x
	a.set_pose("ready", {"goggles": true})
	sfx("click")
	await wait(10)
	a.set_pose("cast", {"goggles": true, "crouch": 6})
	_dust(a.position)
	shake = maxf(shake, 2.0)
	await wait(6)
	sfx("charge", 0.8)
	_callout("PRESSURE RISING!", a.position + Vector2(0, -60), AETHER_COL)
	for i in 48:
		var f := float(i + 1) / 48.0
		a.set_pose("cast", {"goggles": true, "crouch": 6, "charge": f})
		a.position.x = x0 + (sin(i * 2.3) * f * 1.2 if f > 0.5 else 0.0)
		var m := _whip_tip(a)
		# motes of aether drawn in from all round to the muzzle
		if i % 2 == 0:
			var from := m + Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(18, 34)
			fx.append({"type": "spark", "p": from, "v": (m - from) * 6.0, "col": AETHER_COL, "life": 1.0, "age": 0.0})
		if i % 6 == 0:
			_mk_vent(_pack_pt(a) + Vector2(rng.randf_range(-2, 2), -8), Vector2(-dir * rng.randf_range(4, 14), -rng.randf_range(16, 30)), 1.4 + f, false)
		if f > 0.6 and i % 5 == 0:
			_aether_arc(_pack_pt(a), m, 0.8)
		shake = maxf(shake, f * 1.6)
		await wait(1)
	a.position.x = x0
	_callout("OVERLOAD!", a.position + Vector2(0, -60), Color(1.0, 0.35, 0.3))
	await wait(14)
	# fire: the beam runs on through the foe to the edge of the field
	var m2 := _whip_tip(a)
	var tgt := d.position + Vector2(0, -18)
	var far := m2 + (tgt - m2).normalized() * float(W) * 1.2
	var beam := {"type": "beam", "a": m2, "b": far, "w": 2.0, "col": AETHER_COL, "hold": true, "life": 1.0, "age": 0.0}
	fx.append(beam)
	sfx("boom", 0.8)
	sfx("thunder", 0.7)
	flash = 0.9
	shake = 8.0
	a.set_pose("cast", {"goggles": true, "crouch": 3, "charge": 1.0, "lean": -16})
	impact(a, d, true)
	d.reacting = true
	d.set_pose("hurt")
	var dx := d.position.x
	for i in 28:
		var bw := 7.0 + sin(i * 1.7) * 1.2 if i < 22 else 7.0 * (28 - i) / 6.0
		beam["w"] = bw
		# the recoil shoves her back, digging her heels in
		if i < 10:
			a.position.x -= dir * 0.9
			if i % 3 == 0:
				_dust(a.position)
		beam["a"] = _whip_tip(a)
		d.position.x = dx + (1.0 if i % 2 == 0 else -1.0)
		d.flash = 0.6 if i % 4 < 2 else 0.0
		if i % 3 == 0:
			var on := d.position + Vector2(rng.randf_range(-6, 6), -rng.randf_range(6, 30))
			_aether_arc(tgt, on, 0.9)
		if i % 2 == 0:
			fx.append({"type": "spark", "p": tgt + Vector2(dir * 8.0, 0), "v": Vector2(dir * rng.randf_range(60, 160), rng.randf_range(-70, 70)),
				"col": AETHER_COL, "life": 1.0, "age": 0.0})
		shake = maxf(shake, 3.0)
		await wait(1)
	beam["hold"] = false
	d.position.x = dx
	d.flash = 0.0
	d.reacting = false
	_text_pop("FWOOM.", d.position + Vector2(-20, -62), AETHER_COL)
	# the pack vents everything at once
	a.set_pose("cast", {"goggles": true, "charge": 0.0, "crouch": 2})
	sfx("wind", 0.6)
	for i in 10:
		_mk_vent(_pack_pt(a) + Vector2(0, -8), Vector2(-dir * rng.randf_range(10, 40), -rng.randf_range(20, 50)), rng.randf_range(2.0, 3.4), false)
	_mk_vent(_whip_tip(a), Vector2(dir * 10.0, -14.0), 2.4, true)
	await wait(22)
	a.set_pose("ready")
	sfx("click", 1.2)
	await wait(6)
	while absf(x0 - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, x0, 1.5)
		await wait(1)
	a.position.x = x0
	await wait(6)


## Magitek engineer close critical: she steps in and jams the muzzle into
## the foe's ribs ("HOLD STILL!") and dumps the whole core through it: arcs
## crawl all over them, BZZZT, until the cannon shorts out with a bang that
## throws them both apart. It coughs black smoke; she gives it a smack on
## the breech and it sputters back to life.
func anim_short_circuit(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var x0 := a.position.x
	var xt := clampf(d.position.x - dir * 26.0, 20.0, W - 20.0)
	a.set_pose("ready", {"goggles": true})
	while absf(xt - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, xt, 3.0)
		await wait(1)
	a.set_pose("cast", {"goggles": true, "arm": 15, "lean": 6, "charge": 0.6})
	sfx("click")
	_callout("HOLD STILL!", a.position + Vector2(0, -60), AETHER_COL)
	await wait(18)
	d.reacting = true
	d.set_pose("hurt", {"lean": -8})
	var dx := d.position.x
	sfx("thunder", 1.3)
	for i in 36:
		var f := float(i + 1) / 36.0
		a.set_pose("cast", {"goggles": true, "arm": 15, "lean": 6, "charge": 0.6 + f * 0.4})
		var m := _whip_tip(a)
		if i % 2 == 0:
			_aether_arc(m, d.position + Vector2(rng.randf_range(-6, 6), -rng.randf_range(4, 30)), 1.0)
		if i % 5 == 0:
			_aether_arc(d.position + Vector2(-5, -rng.randf_range(4, 30)), d.position + Vector2(5, -rng.randf_range(4, 30)), 0.8)
		d.position.x = dx + (1.0 if i % 2 == 0 else -1.0)
		d.flash = 0.7 if i % 3 == 0 else 0.0
		a.position.x = xt + (0.5 if i % 2 == 0 else -0.5)
		if i == 10:
			_text_pop("BZZZT!", d.position + Vector2(-18, -60), AETHER_COL)
			_light_hit(a, d)
		if i == 22:
			_light_hit(a, d)
			sfx("thunder", 1.1)
		if i % 7 == 0:
			_mk_vent(_pack_pt(a) + Vector2(0, -8), Vector2(-dir * 10.0, -24.0), 1.6, false)
		await wait(1)
	# the short: a white flash and a bang, and both are thrown apart
	var m3 := _whip_tip(a)
	flash = 1.0
	shake = 7.0
	sfx("boom", 1.1)
	for i in 16:
		fx.append({"type": "spark", "p": m3, "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(60, 170),
			"col": AETHER_COL if i % 2 == 0 else Color(1, 1, 0.85), "life": 1.0, "age": 0.0})
	_mk_vent(m3, Vector2.ZERO, 3.0, true)
	d.position.x = dx
	d.flash = 0.0
	impact(a, d, true)
	for i in 10:
		a.position.x -= dir * 1.6
		a.position.y = GROUND - sin((i + 1) / 10.0 * PI) * 5.0
		await wait(1)
	a.position.y = GROUND
	d.reacting = false
	a.set_pose("ready", {"goggles": true, "charge": 0.0})
	# black smoke coughs out of the muzzle; a smack on the breech
	for i in 3:
		_mk_vent(_whip_tip(a), Vector2(dir * 4.0, -16.0), 1.6, true)
		await wait(6)
	_text_pop("COUGH!", a.position + Vector2(-20, -58), Color(0.7, 0.7, 0.72))
	await wait(10)
	a.set_pose("ready", {"crouch": 4})
	sfx("click", 0.8)
	await wait(6)
	a.set_pose("cast", {"charge": 0.5})
	_aether_arc(_pack_pt(a), _whip_tip(a), 0.7)
	await wait(14)
	a.set_pose("ready")
	while absf(x0 - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, x0, 3.0)
		await wait(1)
	a.position.x = x0
	await wait(6)

# ---- the magitek golem, the khan, the centurion, the jitte officer ----


## Fly the magitek golem's fist (an "ironfist" loot) from p0 to p1, `speed`
## px a frame, its rocket spitting fire behind it; `back` flies it home
## knuckles first, the jet firing forward to brake.
func _fist_path(f: Dictionary, p0: Vector2, p1: Vector2, speed: float, back: bool) -> void:
	var dir := signf(p1.x - p0.x)
	if dir == 0.0:
		dir = 1.0
	f["back"] = back
	var n := maxi(3, int(p0.distance_to(p1) / speed))
	for i in n:
		f["p"] = p0.lerp(p1, float(i + 1) / n)
		var jet := -dir if not back else dir
		var fd: float = f["dir"]
		var tail: Vector2 = Vector2(f["p"]) + Vector2((-fd if not back else fd) * 4.0, 0)
		fx.append({"type": "ember", "p": tail, "v": Vector2(jet * rng.randf_range(20, 60), rng.randf_range(-14, 14)), "r": 1.8,
			"life": 1.0, "age": 0.0})
		await wait(1)


## Bring the golem's fist home to its wrist socket and lock it back on.
func _fist_home(a: Fighter, f: Dictionary) -> void:
	var p0: Vector2 = f["p"]
	await _fist_path(f, p0, _fist_pt(a), 8.0, true)
	f["life"] = 0.0
	a.set_pose("thrust")
	sfx("click", 0.7)
	await wait(4)


## The magitek golem's ranged blow: a rocket punch. The fist fires off the
## wrist, flies at the foe on a jet of flame and comes back to dock.
func _rocket_punch(a: Fighter, d: Fighter, outcome: String) -> void:
	a.set_pose("thrust_wind")
	a.glint = 0.6
	await wait(12)
	a.set_pose("thrust")
	await wait(1)
	var p0 := _fist_pt(a)
	a.set_pose("thrust", {"nofist": true})
	var f := _loot("ironfist", p0)
	f["dir"] = float(a.facing)
	sfx("boom", 1.6, -6.0)
	var tgt := d.position + Vector2(-a.facing * 4, -20)
	if outcome == "miss":
		_dodge(d, _away(a, d))
	await _fist_path(f, p0, tgt, 9.0, false)
	if outcome != "miss":
		impact(a, d, outcome == "crit")
	await wait(8)
	await _fist_home(a, f)
	a.set_pose("ready")
	await wait(6)


## Magitek golem far critical: the eye narrows to a red pinpoint, a
## targeting ring locks onto the foe ("TARGET LOCKED."), the forearm opens
## and the fist fires off on a roaring jet; it slams into the foe and keeps
## driving, then bursts off them in a gout of flame and flies home. The
## stack belches black smoke.
func anim_rocket_fist(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("thrust_wind", {"crouch": 6})
	a.glint = 1.0
	for i in 3:
		fx.append({"type": "circle", "p": d.position, "col": Color(1.0, 0.3, 0.25), "life": 1.0, "age": 0.0})
		sfx("click", 1.4)
		await wait(6)
	_text_pop("TARGET LOCKED.", d.position + Vector2(-54, -66), Color(1.0, 0.35, 0.3))
	await wait(16)
	a.set_pose("thrust", {"lean": 20})
	await wait(1)
	var p0 := _fist_pt(a)
	a.set_pose("thrust", {"nofist": true, "lean": 14})
	var f := _loot("ironfist", p0)
	f["dir"] = float(dir)
	f["big"] = true
	sfx("boom", 0.9)
	flash = 0.5
	shake = 5.0
	for i in 6:
		fx.append({"type": "puff", "p": p0 - Vector2(dir * 4, 0), "v": Vector2(-dir * rng.randf_range(20, 60), rng.randf_range(-20, 10)),
			"r": 2.2, "col": Color(0.85, 0.85, 0.88), "life": 1.0, "age": 0.0})
	var tgt := d.position + Vector2(-dir * 4, -20)
	var p1 := p0.lerp(tgt, 0.5)
	await _fist_path(f, p0, p1, 6.0, false)
	for i in 4:
		_streak_fx(Vector2(f["p"]) - Vector2(dir * 10, 0), 22.0)
	await _fist_path(f, p1, tgt, 11.0, false)
	impact(a, d, true)
	d.reacting = true
	d.set_pose("hurt", {"lean": -16})
	var dx := d.position.x
	# the jet keeps driving it in
	for i in 16:
		d.position.x = dx + dir * minf(10.0, i * 1.2)
		f["p"] = d.position + Vector2(-dir * 4, -20)
		fx.append({"type": "ember", "p": Vector2(f["p"]) - Vector2(dir * 5, 0), "v": Vector2(-dir * rng.randf_range(40, 90), rng.randf_range(-24, 24)),
			"r": 2.2, "life": 1.0, "age": 0.0})
		shake = maxf(shake, 3.0)
		await wait(1)
	sfx("boom", 0.6)
	flash = 0.6
	shake = 8.0
	for i in 12:
		fx.append({"type": "ember", "p": Vector2(f["p"]), "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(40, 120),
			"r": 2.4, "life": 1.0, "age": 0.0})
	_text_pop("KA-BOOM.", d.position + Vector2(-30, -62), Color(1.0, 0.7, 0.3))
	await wait(10)
	d.reacting = false
	await _fist_home(a, f)
	# the stack belches smoke
	for i in 6:
		fx.append({"type": "puff", "p": a.position + Vector2(-dir * 9, -50), "v": Vector2(-dir * rng.randf_range(4, 16), -rng.randf_range(20, 40)),
			"r": 2.6, "col": Color(0.3, 0.3, 0.32), "life": 1.0, "age": 0.0})
	await wait(20)
	d.set_pose("hurt")
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Magitek golem close critical: the pistons hiss and it hammers the foe
## with a blur of punches, steam jetting off the elbows at every one; then
## it hauls back with the boiler screaming and lands one huge steam-driven
## blow that lifts the foe off their feet. HSSSS.
func anim_piston_barrage(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	_text_pop("PISTONS ENGAGED.", a.position + Vector2(-60, -86), Color(0.5, 1.0, 0.85))
	sfx("wind", 1.4)
	await wait(10)
	d.reacting = true
	for k in 8:
		a.set_pose("thrust" if k % 2 == 0 else "slash", {"echo": 1, "lean": 22 + (k % 2) * 4})
		var hp := d.position + Vector2(-dir * 4, -16 - (k % 3) * 5)
		fx.append({"type": "spark", "p": hp, "v": Vector2(dir * rng.randf_range(40, 90), rng.randf_range(-60, 20)), "col": Color(1, 0.95, 0.7),
			"life": 1.0, "age": 0.0})
		fx.append({"type": "puff", "p": a.position + Vector2(-dir * 4, -30), "v": Vector2(-dir * rng.randf_range(20, 40), -rng.randf_range(10, 30)),
			"r": 1.8, "life": 1.0, "age": 0.0})
		if k % 2 == 1:
			_light_hit(a, d)
		d.set_pose("hurt", {"lean": -6 - (k % 2) * 6})
		d.position.x += dir * 0.6
		shake = maxf(shake, 2.0)
		await wait(3)
		a.set_pose("ready", {"lean": 16})
		await wait(1)
	# the big one
	a.set_pose("windup", {"arm": 160, "lean": -14})
	a.glint = 1.0
	sfx("charge", 0.7)
	for i in 18:
		if i % 3 == 0:
			fx.append({"type": "puff", "p": a.position + Vector2(-dir * 9, -50), "v": Vector2(-dir * 10.0, -40.0), "r": 2.4, "life": 1.0, "age": 0.0})
		shake = maxf(shake, 1.5)
		await wait(1)
	a.set_pose("slash", {"crouch": 8, "lean": 30, "arm": -20, "echo": 3})
	impact(a, d, true)
	sfx("boom", 0.7)
	shake = 10.0
	flash = 0.4
	for i in 10:
		fx.append({"type": "puff", "p": a.position + Vector2(dir * 6, -30), "v": Vector2(rng.randf_range(-60, 60), -rng.randf_range(10, 60)),
			"r": 2.6, "life": 1.0, "age": 0.0})
	var gy := d.position.y
	for i in 14:
		var f := float(i + 1) / 14.0
		d.position.y = gy - sin(f * PI) * 16.0
		d.position.x += dir * 1.0
		await wait(1)
	d.position.y = gy
	_dust(d.position)
	d.set_pose("hurt", {"crouch": 12})
	_text_pop("HSSSS.", a.position + Vector2(-20, -86), Color(0.9, 0.9, 0.95))
	await wait(26)
	d.reacting = false
	d.set_pose("hurt")
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Where the khan's bow is on screen, wherever he faces.
func _khan_bow(a: Fighter) -> Vector2:
	return a.position + Vector2(a.facing * 14, -40)


## Khan far critical: he wheels his horse and gallops off as if fleeing,
## then turns in the saddle and shoots back over the horse's rump, twice;
## at the end of the run he wheels round again, the horse rears, and he
## puts a last arrow through the foe before trotting back.
## (exchange() plays the crit charge-up before a ranged critical and fades back after.)
func anim_feigned_retreat(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var x0 := a.position.x
	a.facing = -dir
	_callout("RETREAT!", a.position + Vector2(0, -66), Color(1.0, 0.75, 0.4))
	# the run lasts the same whatever room there is behind him: near the edge
	# of the field he just gallops slower
	var xr := clampf(x0 - dir * 56.0, 24.0, W - 24.0)
	var run := 34
	var spd := absf(xr - x0) / run
	var shots := 0
	for k in run:
		a.position.x = move_toward(a.position.x, xr, spd)
		var turned := k > 6
		a.set_pose("aim" if turned else "ready", {"gallop": true, "sword": 180.0 if turned else 15.0, "draw": 1.0 if turned else 0.2})
		if k % 4 == 0:
			_dust(a.position + Vector2(dir * 8, 0))
		if turned and k % 7 == 0 and shots < 2:
			a.set_pose("aim", {"gallop": true, "sword": 180.0, "draw": 0.0, "nock": false})
			_arrow_fly(a, a.position + Vector2(dir * 10, -40), d.position + Vector2(-dir * 3, -24 + shots * 4), 9.0, false)
			shots += 1
			if shots == 1:
				_callout("HA!", a.position + Vector2(0, -80), Color(1.0, 0.75, 0.4))
		await wait(1)
	_light_hit(a, d)
	d.set_pose("hurt")
	# wheel about, rear, and loose
	a.facing = dir
	a.set_pose("aim", {"rear": -18.0, "draw": 0.4})
	_dust(a.position)
	sfx("roar", 1.6, -8.0)
	await wait(12)
	a.set_pose("aim", {"rear": -10.0, "draw": 1.0})
	a.glint = 1.0
	await wait(14)
	a.set_pose("aim", {"draw": 0.0, "nock": false})
	flash = 0.5
	await _arrow_fly(a, _khan_bow(a), d.position + Vector2(-dir * 3, -22), 13.0, true)
	impact(a, d, true)
	await wait(18)
	a.set_pose("ready", {"gallop": true})
	while absf(x0 - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, x0, 2.0)
		await wait(1)
	a.position.x = x0
	a.set_pose("ready")
	await wait(6)


## Khan close critical: he draws a whistling arrow and shoots it straight up,
## shrieking ("FWEEEEE"); at the signal his horde rides up out of the dust
## behind him ("URAGSH!"), bows raised high. Two volleys go up in tall arcs,
## turn over and come down on the foe; the misses bristle in the ground
## round them, and the last arrow, the khan's own, finds its mark.
func anim_whistling_arrow(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var x0 := a.position.x
	a.set_pose("aim", {"sword": -80.0, "draw": 1.0})
	a.glint = 1.0
	await wait(16)
	a.set_pose("aim", {"sword": -80.0, "draw": 0.0, "nock": false})
	sfx("wind", 2.0)
	_callout("FWEEEEE!", a.position + Vector2(0, -70), Color(1.0, 1.0, 0.8))
	await _arrow_fly(a, a.position + Vector2(dir * 4, -46), a.position + Vector2(dir * 10, -160), 8.0, false)
	await wait(16)
	# the horde rides up behind him (near the edge of the field, half of it
	# stays past the edge)
	_callout("URAGSH!", a.position + Vector2(0, -66), Color(1.0, 0.75, 0.4))
	a.set_pose("ready", {"rear": -12.0})
	sfx("roar", 1.4, -6.0)
	var cl := []
	for k in 4:
		var cp := Vector2(x0 - dir * (24.0 + k * 20.0), GROUND - (k % 2) * 3.0)
		cl.append({"pos": cp, "pose": _pose_of(a, "ready", {"gallop": true}), "facing": dir, "a": 0.0})
	a.clones = cl
	for i in 18:
		for k in 4:
			cl[k]["a"] = clampf((i + 1 - k * 3) / 8.0, 0.0, 1.0) * 0.7
			if i == k * 3:
				_dust(cl[k]["pos"])
		await wait(1)
	# bows up, high
	a.set_pose("aim", {"sword": -45.0, "draw": 1.0})
	for k in 4:
		cl[k]["pose"] = _pose_of(a, "aim", {"sword": -45.0, "draw": 1.0})
	await wait(14)
	d.reacting = true
	var arrows := []
	var stuck := []
	var bows := [a.position]
	for k in 4:
		bows.append(cl[k]["pos"])
	for v in 2:
		for n in 12:
			var bp: Vector2 = bows[(n + v) % bows.size()]
			var from := bp + Vector2(dir * 10, -44)
			var on_foe := n % 3 == 0
			var to := d.position + Vector2(rng.randf_range(-6, 6), -rng.randf_range(8, 28)) if on_foe else \
				Vector2(clampf(d.position.x + rng.randf_range(-28, 28), 4.0, W - 4.0), GROUND - 1.0)
			arrows.append({"from": from, "to": to, "t0": v * 34 + n * 2, "foe": on_foe, "h": rng.randf_range(80.0, 100.0),
				"fx": {"type": "arrow", "p": from, "v": Vector2.ZERO, "facing": float(dir), "pal": a.pal, "power": false,
					"dirv": Vector2(dir, -1).normalized(), "life": 1.0, "age": 0.0}})
	# the khan's own arrow comes last, glowing
	arrows.append({"from": a.position + Vector2(dir * 10, -44), "to": d.position + Vector2(-dir * 2, -20), "t0": 34 + 28, "foe": true,
		"h": 90.0, "last": true, "fx": {"type": "arrow", "p": Vector2.ZERO, "v": Vector2.ZERO, "facing": float(dir), "pal": a.pal,
			"power": true, "dirv": Vector2(dir, -1).normalized(), "life": 1.0, "age": 0.0}})
	var hits := 0
	for fr in 100:
		if fr == 0 or fr == 34:
			a.set_pose("aim", {"sword": -45.0, "draw": 0.0, "nock": false})
			for k in 4:
				cl[k]["pose"] = _pose_of(a, "aim", {"sword": -45.0, "draw": 0.0, "nock": false})
		if fr == 20 or fr == 54:
			a.set_pose("aim", {"sword": -45.0, "draw": 1.0})
			for k in 4:
				cl[k]["pose"] = _pose_of(a, "aim", {"sword": -45.0, "draw": 1.0})
		var all_done := true
		for ar in arrows:
			if ar.get("done", false):
				continue
			all_done = false
			var f0: int = ar["t0"]
			if fr < f0:
				continue
			var w: Dictionary = ar["fx"]
			if fr == f0:
				fx.append(w)
			var u := clampf((fr - f0) / 28.0, 0.0, 1.0)
			var A: Vector2 = ar["from"]
			var B: Vector2 = ar["to"]
			var hh: float = ar["h"]
			var pos := A.lerp(B, u) - Vector2(0, sin(u * PI) * hh)
			var u2 := minf(1.0, u + 0.04)
			var nxt := A.lerp(B, u2) - Vector2(0, sin(u2 * PI) * hh)
			w["p"] = pos
			if nxt.distance_to(pos) > 0.01:
				w["dirv"] = (nxt - pos).normalized()
			if u >= 1.0:
				ar["done"] = true
				if ar.get("last", false):
					w["life"] = 0.0
					impact(a, d, true)
					d.set_pose("hurt", {"crouch": 10})
				elif ar["foe"]:
					w["life"] = 0.0
					hits += 1
					_light_hit(a, d)
					d.set_pose("hurt", {"lean": -10 - (hits % 2) * 8})
				else:
					stuck.append(w)  # left standing in the ground
					_dust(Vector2(pos.x, GROUND))
		if all_done:
			break
		await wait(1)
	await wait(20)
	# the horde fades back into the dust, the arrows with it
	a.set_pose("ready")
	for i in 14:
		for k in 4:
			cl[k]["a"] = 0.7 * (1.0 - (i + 1) / 14.0)
		await wait(1)
	a.clones = []
	for w in stuck:
		w["life"] = 0.0
	d.reacting = false
	await wait(8)


## Centurion far critical: he hefts a pilum and hurls it ("PILA!"); while it
## is still in the air he is charging behind it, scutum up. The pilum
## strikes, the shield boss slams in after it, and the gladius goes home
## from behind the shield.
func anim_pilum_charge(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("thrust_wind", {"noweapon": true})
	a.glint = 1.0
	_callout("PILA!", a.position + Vector2(0, -60), Color(1.0, 0.85, 0.5))
	await wait(16)
	a.set_pose("thrust", {"noweapon": true})
	var w := {"type": "javelin", "p": a.position + Vector2(dir * 14, -20), "v": Vector2(dir * 300.0, 0), "facing": float(dir),
		"pal": a.pal, "life": 1.0, "age": 0.0}
	fx.append(w)
	await wait(6)
	a.trail = true
	var stop := d.position.x - dir * (_reach(a, d) - 4.0)
	var hit := false
	var k := 0
	while (stop - a.position.x) * dir > 0.5:
		a.position.x = move_toward(a.position.x, stop, 5.0)
		a.set_pose("charge", {"bash": 0.6})
		if k % 3 == 0:
			_dust(a.position + Vector2(-dir * 6, 0))
		if not hit and (d.position.x - Vector2(w["p"]).x) * dir < 8.0:
			hit = true
			w["life"] = 0.0
			_light_hit(a, d)
			d.set_pose("hurt", {"lean": -10})
		k += 1
		await wait(1)
	if not hit:
		w["life"] = 0.0
		_light_hit(a, d)
	a.trail = false
	a.set_pose("ready", {"bash": 1.0, "lean": 24})
	sfx("thud")
	shake = 5.0
	_light_hit(a, d)
	d.set_pose("hurt", {"lean": -18})
	await wait(8)
	a.set_pose("thrust_wind", {"bash": 0.5})
	a.glint = 1.0
	await wait(10)
	a.set_pose("thrust", {"bash": 0.5, "echo": 2})
	impact(a, d, true)
	shake = 6.0
	await wait(28)
	d.set_pose("hurt")
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Centurion close critical: he plants the scutum and crouches behind it
## ("HOLD THE LINE!"); three quick stabs of the gladius from behind its
## edge, then the boss smashed into the foe's face, and as they reel, a
## last thrust. FOR ROME!
func anim_shield_and_gladius(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready", {"bash": 0.4, "crouch": 7, "lean": 18})
	_dust(a.position)
	_callout("HOLD THE LINE!", a.position + Vector2(0, -60), Color(1.0, 0.85, 0.5))
	await wait(18)
	for s in 3:
		a.set_pose("thrust_wind", {"bash": 0.4, "crouch": 7, "arm": 140})
		await wait(4)
		a.set_pose("thrust", {"bash": 0.4, "crouch": 6, "echo": 1})
		_light_hit(a, d)
		d.set_pose("hurt", {"lean": -6 - s * 3})
		await wait(5)
	a.set_pose("ready", {"bash": 1.0, "lean": 28})
	sfx("thud", 0.8)
	shake = 6.0
	flash = 0.3
	for i in 6:
		fx.append({"type": "spark", "p": d.position + Vector2(-dir * 3, -26), "v": Vector2(dir * rng.randf_range(30, 90), rng.randf_range(-70, 10)),
			"col": Color(1, 0.9, 0.6), "life": 1.0, "age": 0.0})
	d.reacting = true
	d.set_pose("hurt", {"lean": -24})
	var dx := d.position.x
	for i in 6:
		d.position.x = dx + dir * (i + 1) * 1.2
		await wait(1)
	await wait(6)
	a.set_pose("thrust_wind", {"bash": 0.3})
	a.glint = 1.0
	await wait(10)
	a.set_pose("thrust", {"bash": 0.3, "echo": 3, "lean": 32})
	impact(a, d, true)
	_callout("FOR ROME!", a.position + Vector2(0, -60), Color(1.0, 0.85, 0.5))
	shake = 7.0
	await wait(20)
	d.reacting = false
	d.set_pose("hurt")
	await wait(8)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Jitte officer far critical: "BY ORDER OF THE MAGISTRATE!" He whirls the
## binding cord and casts it; it snakes out and coils round the foe, pinning
## their arms. A yank pulls them stumbling; he dashes in and raps them with
## the jitte, wrist and temple. "YOU'RE UNDER ARREST."
func anim_torinawa(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	_callout("BY ORDER OF THE MAGISTRATE!", a.position + Vector2(0, -60), Color(0.85, 0.7, 1.0))
	var ang := 0.0
	var wt := _loot("rock", a.position + Vector2(dir * 6, -30))
	wt["r"] = 1.0
	var cord := {"type": "tether", "p0": a.position + Vector2(dir * 6, -20), "p1": wt["p"], "zap": 0.0, "life": 1.0, "age": 0.0}
	fx.append(cord)
	for i in 24:
		a.set_pose("slash_up", {"arm": -100})
		ang += 0.5
		var hp := a.position + Vector2(dir * 4, -34)
		wt["p"] = hp + Vector2(cos(ang) * 8.0, sin(ang) * 3.0 - 4.0)
		cord["p0"] = hp
		cord["p1"] = wt["p"]
		if i % 8 == 0:
			sfx("whoosh", 1.2)
		await wait(1)
	a.set_pose("thrust")
	sfx("throw")
	var p0: Vector2 = wt["p"]
	var tgt := d.position + Vector2(0, -18)
	var n := 10
	for i in n:
		var f := float(i + 1) / n
		wt["p"] = p0.lerp(tgt, f) - Vector2(0, sin(f * PI) * 10.0)
		cord["p0"] = a.position + Vector2(dir * 10, -22)
		cord["p1"] = wt["p"]
		await wait(1)
	wt["life"] = 0.0
	var bind := _loot("binding", d.position + Vector2(0, -18))
	d.reacting = true
	d.set_pose("hurt", {"arm": 80, "lean": -4})
	sfx("click", 0.9)
	_text_pop("BOUND!", d.position + Vector2(-20, -62), Color(0.85, 0.7, 1.0))
	await wait(14)
	# the yank
	a.set_pose("ready", {"lean": -20})
	sfx("whoosh", 0.8)
	var dx := d.position.x
	for i in 8:
		d.position.x = dx - dir * (i + 1) * 1.5
		bind["p"] = d.position + Vector2(0, -18)
		cord["p0"] = a.position + Vector2(dir * 8, -22)
		cord["p1"] = d.position + Vector2(-dir * 4, -18)
		await wait(1)
	d.set_pose("hurt", {"arm": 80, "crouch": 8, "lean": 10})
	_dust(d.position)
	await wait(6)
	cord["life"] = 0.0
	a.trail = true
	var stop := d.position.x - dir * (_reach(a, d) - 4.0)
	while (stop - a.position.x) * dir > 0.5:
		a.position.x = move_toward(a.position.x, stop, 7.0)
		a.set_pose("charge")
		await wait(1)
	a.trail = false
	a.set_pose("windup")
	await wait(4)
	a.set_pose("slash")
	_light_hit(a, d)
	await wait(6)
	a.set_pose("slash_up", {"echo": 2})
	await wait(3)
	a.set_pose("slash", {"echo": 3})
	impact(a, d, true)
	_callout("YOU'RE UNDER ARREST.", a.position + Vector2(0, -60), Color(0.85, 0.7, 1.0))
	await wait(24)
	bind["life"] = 0.0
	d.reacting = false
	d.set_pose("hurt")
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Jitte officer close critical: he lets the foe swing, catches the blade in
## the jitte's hook with a ring of steel, twists, and wrenches it out of
## their hands to go spinning away; two raps, wrist and temple, and he
## spins the jitte back into his grip.
func anim_blade_catch(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var armed := d.weapon_type in ["sword", "katana", "rapier", "dagger", "axe", "spear"]
	a.set_pose("ready", {"arm": -40, "sword": -70})
	await wait(10)
	d.reacting = true
	d.set_pose("windup")
	await wait(10)
	d.set_pose("slash")
	var cp := a.position + Vector2(dir * 12, -30)
	a.set_pose("slash_up", {"arm": -60, "sword": -60})
	sfx("parry", 1.1)
	flash = 0.4
	fx.append({"type": "parry", "p": cp, "life": 1.0, "age": 0.0})
	for j in 6:
		fx.append({"type": "spark", "p": cp, "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(40, 100),
			"col": Color(1, 1, 0.85), "life": 1.0, "age": 0.0})
	_text_pop("CAUGHT!", a.position + Vector2(-24, -62), Color(0.85, 0.7, 1.0))
	await wait(14)
	# the twist
	a.set_pose("lowwind", {"lean": -8})
	sfx("click", 1.3)
	if armed:
		d.set_pose("hurt", {"noweapon": true, "lean": -14})
		var bl := _loot("blade", cp)
		bl["rate"] = 14.0 * dir
		var land := Vector2(clampf(d.position.x + dir * 36.0, 10.0, W - 10.0), GROUND - 2.0)
		_loot_fly(bl, cp, land, 4.0, 40.0, false)
		_text_pop("DISARMED!", d.position + Vector2(-28, -62), Color(1.0, 0.85, 0.4))
		get_tree().create_timer(1.6).timeout.connect(func(): bl["life"] = 0.0)
	else:
		d.set_pose("hurt", {"lean": -14})
	await wait(12)
	a.set_pose("windup")
	await wait(4)
	a.set_pose("slash", {"echo": 1})
	_light_hit(a, d)
	d.set_pose("hurt", {"noweapon": armed, "lean": -8})
	await wait(6)
	a.set_pose("slash_up", {"echo": 2})
	await wait(3)
	a.set_pose("slash", {"echo": 3})
	impact(a, d, true)
	d.set_pose("hurt", {"noweapon": armed, "crouch": 8})
	await wait(20)
	# the jitte spun back into his grip
	for i in 8:
		a.set_pose("ready", {"sword": -15.0 + i * 45.0})
		await wait(1)
	a.set_pose("ready")
	await wait(14)
	d.reacting = false
	d.set_pose("hurt")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)

# ---- the high elf magitek swordsman, the yamabushi, the jaguar warrior, the dog soldier ----


const ELF_COL := Color(0.45, 0.85, 1.0)


## High elf far critical: he levels the energy blade at the foe, which is
## far out of reach ("EXTEND."); the crystal flares and the blade runs out
## into a lance of light that spears them where they stand, holds, and
## snaps back to a sword's length.
func anim_light_lance(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("thrust_wind")
	a.glint = 1.0
	await wait(12)
	a.set_pose("thrust", {"lean": 10, "arm": 6, "sword": 0})
	_callout("EXTEND.", a.position + Vector2(0, -60), ELF_COL)
	await wait(14)
	var reach := absf(d.position.x - a.position.x) - 4.0
	var full := maxf(1.0, (reach / (Fighter.S * a.size) - 7.0) / 16.0)
	sfx("charge", 1.6, -6.0)
	for i in 8:
		var f := float(i + 1) / 8.0
		a.set_pose("thrust", {"lean": 10, "arm": 6, "sword": 0, "blen": lerpf(1.0, full, f * f)})
		await wait(1)
	sfx("shine", 0.8)
	flash = 0.6
	shake = 5.0
	impact(a, d, true)
	d.reacting = true
	d.set_pose("hurt", {"lean": -16})
	for i in 18:
		a.set_pose("thrust", {"lean": 10, "arm": 6, "sword": 0, "blen": full + sin(i * 1.3) * 0.08})
		if i % 3 == 0:
			fx.append({"type": "spark", "p": d.position + Vector2(-dir * 2, -22), "v": Vector2(dir * rng.randf_range(30, 110), rng.randf_range(-60, 40)),
				"col": ELF_COL, "life": 1.0, "age": 0.0})
		await wait(1)
	for i in 6:
		a.set_pose("thrust", {"lean": 6, "arm": 6, "sword": 0, "blen": lerpf(full, 1.0, float(i + 1) / 6.0)})
		await wait(1)
	d.reacting = false
	d.set_pose("hurt")
	await wait(16)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## High elf close critical: he flickers, and is behind the foe; then in
## front; then behind again, each blink leaving a fading afterimage and a
## streak of light cut through the foe. He settles where he began, switches
## the blade off ("...DISENGAGE."), and every cut flares at once.
func anim_phase_cut(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var x0 := a.position.x
	await _crit_charge(a)
	a.set_pose("ready")
	await wait(6)
	var cl := []
	a.clones = cl
	var spots := [d.position.x + dir * 24.0, d.position.x - dir * 22.0, d.position.x + dir * 20.0, d.position.x - dir * 26.0]
	var cuts := []
	for k in spots.size():
		# leave an afterimage where he was, and reappear at the next spot
		cl.append({"pos": a.position, "pose": a.pose.duplicate(), "facing": a.facing, "a": 0.6})
		var to := clampf(float(spots[k]), 16.0, W - 16.0)
		sfx("swing", 1.6)
		var mid := Vector2((a.position.x + to) * 0.5, GROUND - 22.0 + (k % 2) * 6.0)
		fx.append({"type": "beam", "a": Vector2(a.position.x, GROUND - 22.0), "b": Vector2(to, GROUND - 18.0 - (k % 2) * 8.0), "w": 1.6,
			"col": ELF_COL, "life": 1.0, "age": 0.0})
		cuts.append(mid)
		a.position.x = to
		a.facing = 1 if d.position.x > to else -1
		a.set_pose("slash" if k % 2 == 0 else "slash_up", {"echo": 2})
		_light_hit(a, d)
		d.set_pose("hurt", {"lean": -8 + (k % 2) * 14})
		for c in cl:
			c["a"] = maxf(0.0, float(c["a"]) - 0.15)
		await wait(7)
	# home again
	cl.append({"pos": a.position, "pose": a.pose.duplicate(), "facing": a.facing, "a": 0.5})
	a.position.x = x0
	a.facing = dir
	a.set_pose("ready", {"sword": -60})
	for i in 10:
		for c in cl:
			c["a"] = maxf(0.0, float(c["a"]) - 0.06)
		await wait(1)
	a.clones = []
	_callout("...DISENGAGE.", a.position + Vector2(0, -60), ELF_COL)
	await wait(16)
	a.set_pose("ready", {"sword": -60, "off": true})
	sfx("click", 1.5)
	await wait(6)
	flash = 0.6
	shake = 6.0
	for q in cuts:
		fx.append({"type": "cut", "p": d.position + Vector2(0, -18) + (Vector2(q) - Vector2(d.position.x, GROUND - 22.0)) * 0.2, "life": 1.0, "age": 0.0})
		for i in 4:
			fx.append({"type": "spark", "p": d.position + Vector2(0, -18), "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(40, 120),
				"col": ELF_COL, "life": 1.0, "age": 0.0})
	impact(a, d, true)
	await wait(24)
	a.set_pose("ready")
	sfx("charge", 2.0, -10.0)
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Yamabushi far critical: he cuts the nine syllables into the air with two
## fingers, calling each one, RIN PYO TO SHA KAI JIN RETSU ZAI ZEN, five
## strokes across and four down; the glowing grid hangs before him, then
## flies at the foe and slams into them.
func anim_kuji_kiri(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var words := ["RIN", "PYO", "TO", "SHA", "KAI", "JIN", "RETSU", "ZAI", "ZEN"]
	var gc := a.position + Vector2(dir * 26, -26)
	var lines := []
	var gold := Color(1.0, 0.85, 0.4)
	for k in 9:
		var across := k % 2 == 0
		var j := k / 2
		var e := {}
		if across:
			var y := -8.0 + j * 4.0
			e = {"type": "beam", "a": gc + Vector2(-9, y), "b": gc + Vector2(9, y), "w": 1.0, "col": gold, "hold": true, "life": 1.0, "age": 0.0}
		else:
			var x := -6.0 + j * 4.0
			e = {"type": "beam", "a": gc + Vector2(x, -11), "b": gc + Vector2(x, 11), "w": 1.0, "col": gold, "hold": true, "life": 1.0, "age": 0.0}
		fx.append(e)
		lines.append(e)
		a.set_pose("slash" if across else "slash_up", {"lean": 4})
		_text_pop(words[k], a.position + Vector2(-8 + (k % 3) * 10 - 10, -64 - (k / 3) * 9), gold)
		sfx("swing", 1.4 + k * 0.05, -6.0)
		await wait(7)
	a.set_pose("ready")
	a.glint = 1.0
	await wait(14)
	# the grid flies at the foe
	a.set_pose("thrust")
	sfx("shine")
	var tgt := d.position + Vector2(0, -20)
	var n := 12
	var g0 := gc
	for i in n:
		var off: Vector2 = g0.lerp(tgt, float(i + 1) / n) - gc
		gc += off
		for e in lines:
			e["a"] = Vector2(e["a"]) + off
			e["b"] = Vector2(e["b"]) + off
			e["w"] = 1.0 + i * 0.1
		await wait(1)
	flash = 0.7
	shake = 7.0
	impact(a, d, true)
	for e in lines:
		e["hold"] = false
	for i in 12:
		fx.append({"type": "spark", "p": tgt, "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(40, 120), "col": gold, "life": 1.0, "age": 0.0})
	fx.append({"type": "circle", "p": d.position, "col": gold, "life": 1.0, "age": 0.0})
	await wait(28)
	d.set_pose("hurt")
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Yamabushi close critical: he lifts the conch to his lips and blows. The
## blast rolls out in rings and shoves the foe back across the ground
## (BWOOOOM); he strides after them and brings the shakujo down, its rings
## jangling.
func anim_conch_blast(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready", {"conch": true, "lean": -6})
	await wait(16)
	sfx("roar", 0.6)
	_callout("BWOOOOOM!", a.position + Vector2(0, -60), Color(1.0, 0.95, 0.8))
	d.reacting = true
	d.set_pose("hurt", {"lean": -20})
	var dx := d.position.x
	var mouth := a.position + Vector2(dir * 12, -26)
	for i in 30:
		a.set_pose("ready", {"conch": true, "lean": -10 + sin(i * 0.8) * 2.0})
		if i % 4 == 0:
			fx.append({"type": "soundring", "p": mouth, "r": 3.0, "sp": 90.0, "v": Vector2(dir * 60.0, 0), "col": Color(1.0, 0.95, 0.8),
				"dir": dir, "life": 1.0, "age": 0.0})
		if i < 18:
			d.position.x = dx + dir * minf(20.0, i * 1.4)
			if i % 3 == 0:
				_dust(d.position + Vector2(-dir * 4, 0))
		shake = maxf(shake, 2.0)
		await wait(1)
	if absf(d.position.x - dx) > 0:
		_light_hit(a, d)
	# after them, and the staff comes down
	a.set_pose("ready")
	var stop := d.position.x - dir * (_reach(a, d) - 4.0)
	while (stop - a.position.x) * dir > 0.5:
		a.position.x = move_toward(a.position.x, stop, 4.0)
		a.set_pose("run" if int(a.position.x / 6.0) % 2 == 0 else "run2")
		await wait(1)
	a.set_pose("windup")
	sfx("click", 1.8)
	await wait(8)
	a.set_pose("slash", {"echo": 3})
	impact(a, d, true)
	sfx("coin", 0.7)
	shake = 6.0
	_text_pop("JANGLE.", d.position + Vector2(-24, -62), Color(1.0, 0.85, 0.4))
	await wait(24)
	d.reacting = false
	d.set_pose("hurt")
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Jaguar warrior far critical: he sinks down low and snarls, a jaguar's
## roar rolling out of the jaws of his helmet; then he springs in one long
## bound across the field and comes down spear-first on the foe, raking
## them as he lands.
func anim_pounce(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crouch_low")
	await wait(10)
	fx.append({"type": "roar", "p": a.position + Vector2(dir * 10, -22), "facing": dir, "life": 1.0, "age": 0.0})
	_callout("RRRAAAWR!", a.position + Vector2(0, -50), Color(1.0, 0.8, 0.3))
	shake = 2.0
	await wait(24)
	a.trail = true
	var x0 := a.position.x
	var tx := d.position.x - dir * (_reach(a, d) - 8.0)
	var n := 22
	for i in n:
		var f := float(i + 1) / n
		a.position.x = lerpf(x0, tx, f)
		a.position.y = GROUND - sin(f * PI) * 46.0
		a.set_pose("jump" if f < 0.5 else "plunge")
		await wait(1)
	a.position.y = GROUND
	a.trail = false
	a.set_pose("thrust", {"crouch": 6, "echo": 2})
	fx.append({"type": "claw", "p": d.position + Vector2(0, -20), "d": Vector2(dir * 0.3, 1).normalized(), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	_dust(a.position)
	shake = 7.0
	await wait(26)
	d.set_pose("hurt")
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Jaguar warrior close critical: the obsidian edges of the spear rake the
## foe like claws, once, twice, three times, each leaving three bloody
## streaks; then he coils, snarls, and drives the point home.
func anim_obsidian_fangs(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var dirs := [Vector2(dir * 0.5, 1), Vector2(-dir * 0.5, 1), Vector2(dir, 0.2)]
	for k in 3:
		a.set_pose("lowwind" if k % 2 == 0 else "windup")
		await wait(4)
		a.set_pose("slash" if k % 2 == 0 else "slash_up", {"echo": 1})
		fx.append({"type": "claw", "p": d.position + Vector2(-dir * 2, -20 + k * 2), "d": (dirs[k] as Vector2).normalized(), "life": 1.0, "age": 0.0})
		_light_hit(a, d)
		d.set_pose("hurt", {"lean": -6 - k * 4})
		await wait(6)
	a.set_pose("crouch_low")
	fx.append({"type": "roar", "p": a.position + Vector2(dir * 10, -20), "facing": dir, "life": 1.0, "age": 0.0})
	a.glint = 1.0
	await wait(16)
	a.position.x += dir * 6.0
	a.set_pose("thrust", {"echo": 3, "lean": 32})
	impact(a, d, true)
	shake = 6.0
	await wait(26)
	a.position.x -= dir * 6.0
	d.set_pose("hurt")
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Dog soldier far critical: counting coup. He races in and touches the foe
## with the club, no more ("COUP!"), and springs back out of reach as they
## swing at empty air; then he comes in again for real.
func anim_counting_coup(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.trail = true
	var stop := d.position.x - dir * (_reach(a, d) - 2.0)
	var k := 0
	while (stop - a.position.x) * dir > 0.5:
		a.position.x = move_toward(a.position.x, stop, 7.0)
		a.set_pose("run" if (k / 3) % 2 == 0 else "run2")
		k += 1
		await wait(1)
	a.trail = false
	a.set_pose("flick")
	sfx("click", 1.2)
	fx.append({"type": "spark", "p": d.position + Vector2(-dir * 4, -26), "v": Vector2(0, -40), "col": Color.WHITE, "life": 1.0, "age": 0.0})
	_callout("COUP!", a.position + Vector2(0, -58), Color(1.0, 0.85, 0.5))
	await wait(8)
	# the foe swings; he is gone
	d.reacting = true
	d.set_pose("windup")
	var xb := a.position.x - dir * 22.0
	for i in 10:
		var f := float(i + 1) / 10.0
		a.position.x = lerpf(stop, xb, f)
		a.position.y = GROUND - sin(f * PI) * 10.0
		a.set_pose("dodge")
		if i == 5:
			d.set_pose("slash")
			sfx("swing", 0.9)
		await wait(1)
	a.position.y = GROUND
	_text_pop("MISS", d.position + Vector2(-12, -56), Color(0.8, 0.8, 0.8))
	await wait(14)
	d.set_pose("ready")
	d.reacting = false
	# and now for real
	a.set_pose("windup")
	a.glint = 1.0
	await wait(8)
	a.trail = true
	while (stop - a.position.x) * dir > 0.5:
		a.position.x = move_toward(a.position.x, stop, 8.0)
		await wait(1)
	a.trail = false
	a.set_pose("slash", {"echo": 3})
	impact(a, d, true)
	shake = 6.0
	await wait(26)
	d.set_pose("hurt")
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Dog soldier close critical: the dog rope. He drives the stake at the end
## of his sash into the ground: here he stands, and will not be moved
## ("I STAND HERE."). The foe's blow glances off him; then the war club,
## three times, the last one overhead.
func anim_dog_rope(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crouch_low")
	await wait(6)
	sfx("thud")
	shake = 3.0
	_dust(a.position + Vector2(-dir * 15, 0))
	a.set_pose("ready", {"crouch": 5})
	_callout("I STAND HERE.", a.position + Vector2(0, -58), Color(1.0, 0.85, 0.5))
	await wait(18)
	d.reacting = true
	d.set_pose("windup")
	await wait(8)
	d.set_pose("slash")
	sfx("parry", 0.9)
	var cp := a.position + Vector2(dir * 6, -26)
	fx.append({"type": "parry", "p": cp, "life": 1.0, "age": 0.0})
	for j in 5:
		fx.append({"type": "spark", "p": cp, "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(40, 100), "col": Color(1, 0.95, 0.8),
			"life": 1.0, "age": 0.0})
	await wait(10)
	d.set_pose("ready")
	for s in 2:
		a.set_pose("windup" if s == 0 else "lowwind")
		await wait(5)
		a.set_pose("slash" if s == 0 else "slash_up", {"echo": 1})
		_light_hit(a, d)
		d.set_pose("hurt", {"lean": -8 - s * 6})
		await wait(7)
	a.set_pose("windup", {"arm": -140})
	a.glint = 1.0
	await wait(12)
	a.set_pose("slash", {"echo": 3, "crouch": 6})
	impact(a, d, true)
	shake = 7.0
	_dust(d.position)
	await wait(26)
	d.reacting = false
	d.set_pose("hurt")
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)

## "NAME THE CLASS WINS!", word-wrapped so no line is wider than the screen
## at scale 2 (8px a glyph).
func _win_banner(f: Fighter) -> String:
	var words := (f.display_name + " THE " + f.class_title + " WINS!").split(" ")
	var lines: Array[String] = []
	var cur := ""
	for wd in words:
		var trial := wd if cur == "" else cur + " " + wd
		if cur != "" and trial.length() * 8 - 2 > W - 8:
			lines.append(cur)
			cur = wd
		else:
			cur = trial
	lines.append(cur)
	return "\n".join(lines)

# ---- the dryad, the cossack, the high elf magister ----


const DRYAD_COL := Color(0.55, 0.95, 0.4)
const PETAL_COL := Color(1.0, 0.62, 0.76)
const MAGISTER_COL := Color(1.0, 0.88, 0.45)
const COSSACK_COL := Color(1.0, 0.55, 0.45)


## A point on screen in a's figure space (what the whip's "aim" and "wrap"
## take).
func _fig_pt(a: Fighter, sp: Vector2) -> Vector2:
	return Vector2((sp.x - a.position.x) * a.facing, sp.y - a.position.y) / (Fighter.S * a.size)


## A burst of rose petals, a few leaves among them.
func _bloom_burst(p: Vector2, n: int, sp: float) -> void:
	for i in n:
		fx.append({"type": "spark", "p": p + Vector2(rng.randf_range(-6, 6), rng.randf_range(-8, 8)),
			"v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(20.0, sp),
			"col": PETAL_COL if i % 3 != 0 else Color(0.5, 0.85, 0.35), "life": 1.0, "age": 0.0})


## Dryad far critical: she cracks the thorn whip down into the earth; the
## ground heaves in a line out to the foe, and brambles burst up round
## them, thorned roots and green vines coiling tight ("TAKE ROOT."). The
## thorns bite, twice; then every vine flowers at once and the roses burst
## in a storm of petals.
func anim_briar_snare(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("windup")
	await wait(8)
	var gx := a.position.x + dir * 26.0
	var gl := _fig_pt(a, Vector2(gx, GROUND))
	for i in 5:
		a.set_pose("slash", {"aim": gl, "lash": float(i + 1) / 5.0, "lean": 18})
		await wait(1)
	a.set_pose("slash", {"aim": gl, "lash": 1.0, "lean": 18, "crack": true})
	sfx("swing", 1.5)
	sfx("thud")
	_dust(Vector2(gx, GROUND))
	shake = 3.0
	await wait(3)
	a.set_pose("slash", {"aim": gl, "lash": 1.0, "lean": 18})
	await wait(5)
	# the earth heaves in a line out to the foe, roots clawing up as it goes
	var sprouts := []
	var n := 6
	for k in n:
		var x := lerpf(gx, d.position.x - dir * 10.0, float(k + 1) / n)
		_dust(Vector2(x, GROUND))
		var r := {"type": "root", "x": x + rng.randf_range(-3, 3), "rise": 0.0, "lean": float(dir), "life": 1.0, "age": 0.0}
		fx.append(r)
		sprouts.append(r)
		shake = maxf(shake, 2.0)
		if k % 2 == 0:
			sfx("thud", 1.2, -4.0)
		for i in 3:
			for s in sprouts:
				s["rise"] = minf(0.55, float(s["rise"]) + 0.12)
			await wait(1)
	_callout("TAKE ROOT.", a.position + Vector2(0, -60), DRYAD_COL)
	var dx := d.position.x
	var roots := {"type": "roots", "p": d.position, "grow": 0.0, "squeeze": 0.0, "life": 1.0, "age": 0.0}
	fx.append(roots)
	var vines := []
	for k in 4:
		var s := -1.0 if k % 2 == 0 else 1.0
		var v := {"type": "vine", "a": Vector2(dx + s * (6.0 + k * 2.0), GROUND + 1), "b": Vector2(dx - s * (14.0 + k), GROUND - 12.0 - k * 4.0),
			"c": Vector2(dx + s * (10.0 - k), GROUND - 26.0 - k * 4.0), "grow": 0.0, "bloom": 0.0, "w": 2.2, "life": 1.0, "age": 0.0}
		fx.append(v)
		vines.append(v)
	d.reacting = true
	d.set_pose("hurt", {"lean": 6})
	sfx("thud", 0.8)
	shake = 5.0
	for i in 12:
		var f := float(i + 1) / 12.0
		roots["grow"] = f
		for v in vines:
			v["grow"] = minf(1.0, f * 1.3)
		await wait(1)
	# the brambles squeeze and the thorns bite
	for i in 20:
		var f := float(i + 1) / 20.0
		roots["squeeze"] = f
		for k in vines.size():
			var v: Dictionary = vines[k]
			var s := -1.0 if k % 2 == 0 else 1.0
			v["b"] = Vector2(dx - s * lerpf(14.0 + k, 7.0, f), GROUND - 12.0 - k * 4.0)
			v["c"] = Vector2(dx + s * lerpf(10.0 - k, 3.0, f), GROUND - 26.0 - k * 4.0)
		d.position.x = dx + (0.6 if i % 2 == 0 else -0.6)
		if i == 6 or i == 16:
			_light_hit(a, d)
			d.set_pose("hurt", {"lean": -10 if i == 6 else 10, "crouch": 4})
		await wait(1)
	d.position.x = dx
	await wait(8)
	# every vine flowers at once...
	sfx("shine", 1.2)
	for i in 10:
		for v in vines:
			v["bloom"] = float(i + 1) / 10.0
		await wait(1)
	await wait(12)
	# ...and the roses burst
	flash = 0.7
	for v in vines:
		v["bloom"] = 0.0
	_bloom_burst(d.position + Vector2(0, -18), 30, 150.0)
	_bloom_burst(d.position + Vector2(0, -30), 16, 110.0)
	d.reacting = false
	impact(a, d, true)
	for i in 14:
		var fl := 1.0 - float(i + 1) / 14.0
		roots["life"] = fl
		for v in vines:
			v["life"] = fl
		for s in sprouts:
			s["rise"] = 0.55 * fl
		await wait(1)
	roots["life"] = 0.0
	for v in vines:
		v["life"] = 0.0
	for s in sprouts:
		s["life"] = 0.0
	await wait(10)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Dryad close critical: "SHALL WE DANCE?" She twirls, her gown of leaves
## flaring and the thorn whip streaming out round her; each time it comes
## round it rakes the foe. On the last turn it winds round them and the
## thorns drink, sap and blood running back up the vine to her, before she
## cracks it free in a burst of petals.
func anim_thorn_waltz(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready")
	_callout("SHALL WE DANCE?", a.position + Vector2(0, -60), PETAL_COL)
	await wait(18)
	for s in 3:
		for i in 8:
			var ang := float(i) / 8.0 * TAU
			# turning: her back to the foe for the middle of each turn
			a.facing = dir if i < 2 or i > 5 else -dir
			a.set_pose("slash", {"lash": 1.0, "wang": -8.0 + sin(ang) * 12.0, "wlen": 30.0, "flare": 3.0, "lean": 4, "arm": 10, "echo": 1})
			if i == 0:
				sfx("swing", 1.3 + s * 0.1)
				_light_hit(a, d)
				d.set_pose("hurt", {"lean": -6 - s * 4})
				_bloom_burst(d.position + Vector2(0, -20), 6, 90.0)
			elif i == 4:
				_bloom_burst(a.position + Vector2(0, -12), 4, 60.0)
			await wait(1)
	a.facing = dir
	a.set_pose("windup", {"flare": 1.0})
	await wait(5)
	var aim := _aim_pt(a, d)
	for i in 4:
		a.set_pose("slash", {"aim": aim, "lash": float(i + 1) / 4.0})
		await wait(1)
	sfx("swing", 1.2)
	a.set_pose("slash", {"wrap": aim})
	d.reacting = true
	d.set_pose("hurt", {"lean": 12})
	_sparks(d.position + Vector2(0, -18), -dir, 6)
	await wait(8)
	a.set_pose("windup", {"wrap": _aim_pt(a, d), "lean": -16})
	_callout("BLOOM.", a.position + Vector2(0, -60), PETAL_COL)
	var dx := d.position.x
	sfx("leech")
	# the thorns drink: motes run back along the vine to her
	for i in 22:
		if i % 2 == 0:
			var from := d.position + Vector2(rng.randf_range(-4, 4), -rng.randf_range(10, 26))
			var to := a.position + Vector2(0, -22)
			fx.append({"type": "spark", "p": from, "v": (to - from) * 5.5, "col": Color(0.9, 0.2, 0.3) if i % 4 == 0 else DRYAD_COL, "life": 1.0, "age": 0.0})
		d.position.x = dx + (0.6 if i % 2 == 0 else -0.6)
		d.flash = 0.5 if i % 4 < 2 else 0.0
		await wait(1)
	d.position.x = dx
	d.flash = 0.0
	# the lash cracks free in a burst of petals
	a.set_pose("slash", {"lash": 1.0, "crack": true, "echo": 2, "flare": 2.0})
	sfx("swing", 1.6)
	_bloom_burst(d.position + Vector2(0, -18), 32, 150.0)
	d.reacting = false
	impact(a, d, true)
	await wait(22)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Cossack far critical: "HEY!" He drops into the squat of the hopak and
## comes kicking across the field, a leg shooting out on every hop and the
## shashka twirling over his head ("HEY! HEY!"), then springs into a great
## split leap ("HOPAK!") and comes down on the foe with a cut.
func anim_hopak(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready", {"arm": -100, "sword": -90})
	_callout("HEY!", a.position + Vector2(0, -60), COSSACK_COL)
	await wait(12)
	var stop := d.position.x - dir * (_reach(a, d) + 30.0)
	var x0 := a.position.x
	var hops := maxi(4, int(absf(stop - x0) / 9.0))
	var tw := 0.0
	for h in hops:
		var xa := lerpf(x0, stop, float(h) / hops)
		var xb := lerpf(x0, stop, float(h + 1) / hops)
		var kick := h % 2 == 0
		for i in 6:
			var f := float(i + 1) / 6.0
			a.position.x = lerpf(xa, xb, f)
			a.position.y = GROUND - sin(f * PI) * 3.0
			tw += 40.0
			a.set_pose("ready", {"crouch": 7, "lean": -8, "stance": 3, "arm": -105, "sword": -90.0 + tw,
				"kick": (sin(f * PI) if kick else 0.0), "kang": 6.0})
			await wait(1)
		a.position.y = GROUND
		_dust(a.position)
		sfx("thud", 1.4, -6.0)
		if h == hops / 2:
			_callout("HEY!", a.position + Vector2(0, -56), COSSACK_COL)
	# the leap: a split jump over the last stretch, and down with the blade
	var lx0 := a.position.x
	var lx1 := d.position.x - dir * (_reach(a, d) - 4.0)
	a.set_pose("ready", {"crouch": 7, "arm": -105, "sword": -100})
	await wait(5)
	_callout("HOPAK!", a.position + Vector2(0, -70), COSSACK_COL)
	sfx("whoosh")
	for i in 16:
		var f := float(i + 1) / 16.0
		a.position.x = lerpf(lx0, lx1, f)
		a.position.y = GROUND - sin(f * PI) * 30.0
		if f < 0.62:
			a.set_pose("jump", {"kick": 1.0, "kang": -6.0, "stance": 9, "arm": -115, "sword": -125})
		else:
			a.set_pose("plunge", {"echo": 2})
		await wait(1)
	a.position.y = GROUND
	a.set_pose("slash", {"echo": 3, "crouch": 6})
	_arc(a, -110, 70, 22, Color(1, 0.92, 0.88))
	_dust(a.position)
	impact(a, d, true)
	shake = 8.0
	await wait(24)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Cossack close critical: the flankirovka. The shashka whirls in figure
## eights, looping on one side of him and then the other, faster and faster
## as he presses in, the spinning blade raking the foe; then one great cut
## from high, and the blade comes up before his face in salute.
func anim_flankirovka(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready", {"sword": -60})
	await wait(6)
	_callout("FLANKIROVKA!", a.position + Vector2(0, -60), COSSACK_COL)
	var xt := d.position.x - dir * maxf(_reach(a, d) - 8.0, 14.0)
	var ang := -60.0
	for i in 40:
		var side := (i / 8) % 2
		ang += (34.0 + i * 1.1) * (1.0 if side == 0 else -1.0)
		var arm := (25.0 if side == 0 else -45.0) + sin(deg_to_rad(ang)) * 22.0
		a.set_pose("ready", {"sword": ang, "arm": arm, "lean": 10, "stance": 8, "echo": 2})
		a.position.x = move_toward(a.position.x, xt, 0.6)
		if i % 8 == 7:
			if side == 0:
				_arc(a, -100, 80, 17, Color(0.92, 0.95, 1.0))
			else:
				_arc(a, 80, -100, 15, Color(0.92, 0.95, 1.0))
		if i == 13 or i == 23 or i == 33:
			_light_hit(a, d)
			d.set_pose("hurt", {"lean": -6 - (i / 10) * 3})
		await wait(1)
	a.set_pose("windup")
	a.glint = 1.0
	await wait(7)
	a.set_pose("slash", {"echo": 3, "crouch": 6})
	_arc(a, -120, 75, 22, Color(1, 0.92, 0.88))
	fx.append({"type": "cut", "p": d.position + Vector2(0, -18), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	await wait(22)
	a.set_pose("ready", {"arm": -40, "sword": -88, "lean": 0})
	sfx("click", 1.3)
	await wait(18)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Star Motes, the magister's spell: motes of starlight gather and circle
## the open grimoire, then dart off one after another on curving paths and
## burst on the target under a turning seal.
func _spell_starmote(a: Fighter, tp: Vector2, big: bool) -> void:
	var m := _whip_tip(a)
	var tgt := tp + Vector2(0, -18)
	var n := 5 if big else 3
	sfx("shine", 1.4, -4.0)
	for i in 10:
		for k in n:
			var ang := i * 0.5 + k * TAU / n
			fx.append({"type": "spark", "p": m + Vector2(cos(ang) * 8.0, sin(ang) * 3.0), "v": Vector2.ZERO, "col": MAGISTER_COL, "life": 1.0, "age": 0.0})
		await wait(1)
	for k in n:
		var ang := 5.0 + k * TAU / n
		var p0 := m + Vector2(cos(ang) * 8.0, sin(ang) * 3.0)
		var mid := p0.lerp(tgt, 0.5) + Vector2(rng.randf_range(-12, 12), -rng.randf_range(18, 40))
		fx.append({"type": "orb", "a": p0, "b": mid, "c": tgt, "dur": 0.3, "big": big, "col": MAGISTER_COL, "life": 1.0, "age": 0.0})
		sfx("cast", 1.6, -6.0)
		await wait(4)
	await wait(14)
	flash = 0.4 if big else 0.25
	fx.append({"type": "wardsigil", "p": tgt, "r": 9.0 if big else 7.0, "rot": 0.0, "life": 1.0, "age": 0.0})
	for i in (16 if big else 10):
		fx.append({"type": "spark", "p": tgt, "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(40, 120),
			"col": MAGISTER_COL if i % 2 == 0 else Color(1, 1, 0.9), "life": 1.0, "age": 0.0})


## High elf magister far critical: "THE ARCHIVE OPENS." The grimoire's
## pages tear free and rise to circle her, shining gold; one by one they
## dart off at the foe as bolts of light, and with the last a great seal
## turns over them and a column of light comes down.
## (exchange() plays the crit charge-up before a caster's critical and fades back after.)
func anim_celestial_archive(a: Fighter, d: Fighter) -> void:
	a.set_pose("cast")
	sfx("cast")
	await wait(10)
	a.set_pose("cast_up")
	_callout("THE ARCHIVE OPENS.", a.position + Vector2(0, -64), MAGISTER_COL)
	sfx("wind", 1.5, -6.0)
	var c := a.position + Vector2(0, -26)
	var pages := []
	for k in 8:
		var pg := {"type": "page", "p": _whip_tip(a), "rot": rng.randf() * TAU, "burn": 0.0, "gcol": MAGISTER_COL, "life": 1.0, "age": 0.0}
		fx.append(pg)
		pages.append(pg)
	for i in 40:
		for k in pages.size():
			var pg: Dictionary = pages[k]
			var ang := i * 0.12 + k * TAU / pages.size()
			if i >= k * 3:
				pg["p"] = Vector2(pg["p"]).lerp(c + Vector2(cos(ang) * 28.0, sin(ang) * 10.0 - 4.0), 0.25)
			pg["rot"] = float(pg["rot"]) + 0.2
			pg["burn"] = minf(0.55, i / 50.0)
		await wait(1)
	var tgt := d.position + Vector2(0, -18)
	var arrivals := []
	var frame := 0
	while frame < pages.size() * 5 + 16:
		for k in pages.size():
			var pg: Dictionary = pages[k]
			if float(pg["life"]) <= 0.0:
				continue
			var ang := (40 + frame) * 0.12 + k * TAU / pages.size()
			pg["p"] = c + Vector2(cos(ang) * 28.0, sin(ang) * 10.0 - 4.0)
			pg["rot"] = float(pg["rot"]) + 0.2
			if frame == k * 5:
				pg["life"] = 0.0
				var p0: Vector2 = pg["p"]
				fx.append({"type": "orb", "a": p0, "b": p0.lerp(tgt, 0.5) + Vector2(0, -rng.randf_range(10, 30)), "c": tgt, "dur": 0.22, "big": false,
					"col": MAGISTER_COL, "life": 1.0, "age": 0.0})
				sfx("cast", 1.5 + k * 0.05, -6.0)
				arrivals.append(frame + 13)
		if frame in arrivals:
			for j in 5:
				fx.append({"type": "spark", "p": tgt, "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(40, 110), "col": MAGISTER_COL, "life": 1.0, "age": 0.0})
			if arrivals.find(frame) % 2 == 0:
				_light_hit(a, d)
			d.set_pose("hurt", {"lean": -6 - (frame % 3) * 4})
		frame += 1
		await wait(1)
	# the great seal, and the column of light
	var seal := {"type": "wardsigil", "p": tgt, "r": 14.0, "rot": 0.0, "hold": true, "life": 1.0, "age": 0.0}
	var gs := {"type": "groundseal", "p": d.position, "r": 18.0, "rot": 0.0, "col": MAGISTER_COL, "hold": true, "life": 1.0, "age": 0.0}
	fx.append(gs)
	fx.append(seal)
	sfx("ward")
	a.set_pose("cast_up", {"lean": -12})
	await wait(22)
	seal["hold"] = false
	gs["hold"] = false
	for k in 3:
		fx.append({"type": "pillar", "x": d.position.x + (k - 1) * 8.0, "life": 1.0, "age": 0.0})
	sfx("shine", 0.7)
	flash = 0.9
	shake = 7.0
	for i in 18:
		fx.append({"type": "spark", "p": tgt, "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(50, 150), "col": MAGISTER_COL, "life": 1.0, "age": 0.0})
	impact(a, d, true)
	await wait(24)
	a.set_pose("ready")
	await wait(6)


## High elf magister close critical: she steps in and lays a palm out at
## the foe ("BE STILL."); a seal of light opens on their chest and another
## on the ground under them, runes rising round them as they stand held
## there, flickering; then the seal folds in on itself and bursts in a
## column of light. She closes the book with a snap.
func anim_binding_sigil(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var x0 := a.position.x
	var xt := clampf(d.position.x - dir * 24.0, 20.0, W - 20.0)
	a.set_pose("ready")
	while absf(xt - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, xt, 2.5)
		await wait(1)
	a.set_pose("cast", {"arm": 10, "lean": 8})
	_callout("BE STILL.", a.position + Vector2(0, -60), MAGISTER_COL)
	sfx("ward")
	var tgt := d.position + Vector2(0, -20)
	var seal := {"type": "wardsigil", "p": tgt, "r": 4.0, "rot": 0.0, "hold": true, "life": 1.0, "age": 0.0}
	fx.append(seal)
	d.reacting = true
	d.set_pose("hurt", {"lean": 4})
	for i in 10:
		seal["r"] = lerpf(4.0, 10.0, float(i + 1) / 10.0)
		await wait(1)
	var gs := {"type": "groundseal", "p": d.position, "r": 16.0, "rot": 0.0, "col": MAGISTER_COL, "hold": true, "life": 1.0, "age": 0.0}
	fx.append(gs)
	var dx := d.position.x
	sfx("charge", 1.5, -6.0)
	for i in 36:
		if i % 2 == 0:
			var ra := rng.randf() * TAU
			fx.append({"type": "spark", "p": d.position + Vector2(cos(ra) * 16.0, sin(ra) * 5.0), "v": Vector2(0, -rng.randf_range(50, 90)),
				"col": MAGISTER_COL, "life": 1.0, "age": 0.0})
		d.position.x = dx
		d.flash = 0.4 if i % 6 < 3 else 0.0
		if i == 12 or i == 24:
			_light_hit(a, d)
		await wait(1)
	for i in 6:
		seal["r"] = lerpf(10.0, 3.0, float(i + 1) / 6.0)
		await wait(1)
	seal["life"] = 0.0
	gs["hold"] = false
	flash = 1.0
	shake = 7.0
	sfx("boom", 1.3)
	sfx("shine")
	fx.append({"type": "pillar", "x": d.position.x, "life": 1.0, "age": 0.0})
	for i in 20:
		fx.append({"type": "spark", "p": tgt, "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(60, 160),
			"col": MAGISTER_COL if i % 2 == 0 else Color(1, 1, 0.9), "life": 1.0, "age": 0.0})
	d.flash = 0.0
	d.reacting = false
	impact(a, d, true)
	await wait(16)
	a.set_pose("ready")
	sfx("click", 1.4)
	await wait(10)
	while absf(x0 - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, x0, 2.5)
		await wait(1)
	a.position.x = x0
	await wait(6)

# ---- the giant spider, the ox, the gnome engineer, the sasquatch, the xiaolin ----


const SILK_COL := Color(0.92, 0.94, 1.0)
const GNOMENG_COL := Color(0.5, 1.0, 0.85)
const PALM_COL := Color(1.0, 0.85, 0.35)


## The ox in melee: the head goes down and it drives in horns first, or from
## low it hooks them up through the foe.
func _ox_gore(a: Fighter, d: Fighter, outcome: String) -> void:
	var dir := a.facing
	if a.stance == "low":
		a.set_pose("lowwind")
		if outcome == "miss":
			_dodge(d, _away(a, d))
		await wait(6)
		a.set_pose("slash_up")
		_arc(a, 70, -80, 22, Color.WHITE)
		if outcome != "miss":
			impact(a, d, false)
		a.stance = "high"
		await wait(14)
		return
	var windup: int = {"neutral": 9, "dodged": 7, "high": 5}.get(a.stance, 9)
	a.set_pose("lowwind", {"scrape": 1.0})
	_dust(a.position + Vector2(dir * 6, 0))
	if outcome == "miss":
		_dodge(d, _away(a, d))
	await wait(windup)
	a.set_pose("slash")
	_streak_fx(a.position + Vector2(dir * 34, -22), 22.0)
	if outcome != "miss":
		impact(a, d, false)
	a.stance = "low"
	await wait(14)


func _aether_sparks(p: Vector2, n: int) -> void:
	for i in n:
		fx.append({"type": "spark", "p": p, "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(40, 120),
			"col": GNOMENG_COL, "life": 1.0, "age": 0.0})


## Pop Cannon, the gnome engineer's spell: where the big engineer fires one
## heavy bolt, his little cannon goes pop, pop, pop, rocking him back on his
## heels each time, and the last one bursts in a crackle of arcs.
func _spell_popshot(a: Fighter, tp: Vector2, big: bool) -> void:
	var tgt := tp + Vector2(0, -18)
	var n := 5 if big else 3
	for k in n:
		a.set_pose("cast", {"charge": 1.0})
		await wait(2)
		var m := _whip_tip(a)
		var q := tgt + Vector2(0, [-6.0, 6.0, 0.0][k % 3] if k < n - 1 else 0.0)
		sfx("gun", 1.35 + k * 0.1, -3.0)
		fx.append({"type": "orb", "a": m, "b": m.lerp(q, 0.5), "c": q, "dur": 0.15, "big": false, "col": AETHER_COL, "life": 1.0, "age": 0.0})
		_mk_vent(m, Vector2(a.facing * 16.0, -12.0), 1.2, false)
		a.set_pose("cast", {"charge": 0.3, "lean": -14 - k * 3, "ext": 7.0})
		await wait(4)
		a.set_pose("cast", {"charge": 0.5, "lean": -8})
		await wait(4)
		_aether_sparks(q, 4)
		_aether_arc(q, q + Vector2.from_angle(rng.randf() * TAU) * 10.0, 0.9)
	sfx("thunder", 1.7, -5.0)
	flash = 0.25
	shake = maxf(shake, 2.0)
	for k in 3:
		_aether_arc(tgt, tgt + Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(10, 16), 1.2)
	_aether_sparks(tgt, 8)
	fx.append({"type": "circle", "p": tp, "col": AETHER_COL, "life": 1.0, "age": 0.0})
	_mk_vent(_pack_pt(a) + Vector2(0, -6), Vector2(-a.facing * 6.0, -18.0), 1.4, false)


## Giant spider far critical: the abdomen swings up over its back and shoots
## a strand of silk across the field; the web splats on the foe, and they are
## reeled in, heels dragging, to the fangs.
func anim_web_snare(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready", {"dip": 0.8})
	for i in 10:
		a.set_pose("ready", {"dip": 0.8, "spin": float(i + 1) / 10.0})
		await wait(1)
	await wait(8)
	var from := a.position + Vector2(-dir * 12, -42)
	var to := d.position + Vector2(0, -20)
	var strand := {"type": "webline", "a": from, "b": from, "sag": -10.0, "life": 1.0, "age": 0.0}
	fx.append(strand)
	sfx("throw")
	for i in 9:
		strand["b"] = from.lerp(to, float(i + 1) / 9.0)
		await wait(1)
	var web := {"type": "web", "p": to, "r": 3.0, "life": 1.0, "age": 0.0}
	fx.append(web)
	d.reacting = true
	d.set_pose("hurt", {"lean": 14})
	_light_hit(a, d)
	for i in 6:
		web["r"] = 3.0 + (i + 1) * 2.2
		await wait(1)
	_callout("SKREEEE!", a.position + Vector2(0, -66), Color(1.0, 0.55, 0.4))
	sfx("roar", 1.8, -4.0)
	await wait(12)
	# hand over hand it hauls them in
	var x0 := d.position.x
	var x1 := a.position.x + dir * (_reach(a, d) - 6.0)
	var n := maxi(1, int(absf(x1 - x0) / 2.6))
	for i in n:
		var f := float(i + 1) / n
		d.position.x = lerpf(x0, x1, f)
		d.set_pose("hurt", {"lean": 18 + (i / 5 % 2) * 6})
		a.set_pose("ready", {"spin": 1.0, "paw": 0.5 + 0.5 * sin(i * 0.7), "dip": 0.4})
		web["p"] = d.position + Vector2(0, -20)
		strand["b"] = web["p"]
		strand["sag"] = lerpf(-10.0, 0.0, f)
		if i % 6 == 0:
			_dust(d.position)
		await wait(1)
	strand["life"] = 0.0
	a.set_pose("crit_ready")
	a.glint = 1.0
	await wait(10)
	a.set_pose("slash", {"maw": 1.0, "lunge": 10})
	_bite_fx(d)
	_venom(d.position + Vector2(0, -20), 14)
	impact(a, d, true)
	for i in 10:
		web["life"] = 1.0 - float(i + 1) / 10.0
		web["p"] = d.position + Vector2(0, -20)
		await wait(1)
	await wait(16)
	d.reacting = false
	d.set_pose("hurt")
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Giant spider close critical: it springs back and forth over the foe,
## winding them in silk with every pass until only a cocoon is left; then it
## climbs a thread out of sight, and drops on them fangs first.
func anim_cocoon(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var x0 := a.position.x
	await _crit_charge(a)
	d.reacting = true
	d.set_pose("hurt")
	var tall: float = 50.0 if d.mounted or d.bear or d.dragon or d.elephant else 38.0
	var wide := 21.0 if tall > 40.0 else (15.0 if d.front_pad > 8.0 else 9.0)
	var coc := {"type": "cocoon", "p": d.position, "grow": 0.0, "w": wide, "h": tall, "life": 1.0, "age": 0.0}
	fx.append(coc)
	var strand := {"type": "webline", "a": d.position, "b": a.position, "sag": 0.0, "life": 1.0, "age": 0.0}
	fx.append(strand)
	var near := x0
	var far := clampf(d.position.x + dir * absf(d.position.x - x0), 22.0, W - 22.0)
	for k in 4:
		var s0 := near if k % 2 == 0 else far
		var s1 := far if k % 2 == 0 else near
		a.set_pose("jump")
		sfx("swing", 1.5)
		for i in 12:
			var f := float(i + 1) / 12.0
			a.position = Vector2(lerpf(s0, s1, f), GROUND - sin(f * PI) * (tall + 12.0))
			coc["grow"] = (k + f) / 4.0
			strand["a"] = d.position + Vector2(0, -tall * (k + f) / 4.0)
			strand["b"] = a.position + Vector2(0, -14)
			await wait(1)
		a.position.y = GROUND
		a.facing = 1 if d.position.x > a.position.x else -1
		a.set_pose("ready", {"dip": 0.8})
		_light_hit(a, d)
		await wait(4)
	strand["life"] = 0.0
	await wait(8)
	# up the thread...
	a.set_pose("crouch_low")
	await wait(6)
	var thread := {"type": "webline", "a": Vector2(a.position.x, -10), "b": a.position + Vector2(0, -20), "sag": 0.0, "life": 1.0, "age": 0.0}
	fx.append(thread)
	a.set_pose("jump", {"gallop": true})
	for i in 18:
		a.position.y = lerpf(GROUND, -40.0, pow(float(i + 1) / 18.0, 1.6))
		thread["b"] = a.position + Vector2(0, -20)
		await wait(1)
	thread["life"] = 0.0
	# ...the cocoon twitches...
	for i in 24:
		coc["p"] = d.position + Vector2(1.5 if (i / 2) % 2 == 0 else -1.5, 0)
		await wait(1)
	coc["p"] = d.position
	# ...and down
	a.position.x = d.position.x
	a.set_pose("plunge", {"paw": 1.0, "maw": 1.0})
	a.trail = true
	for i in 9:
		a.position.y = lerpf(-40.0, GROUND - tall * 0.55, float(i + 1) / 9.0)
		await wait(1)
	a.trail = false
	_bite_fx(d)
	_venom(d.position + Vector2(0, -24), 18)
	impact(a, d, true)
	shake = 8.0
	coc["life"] = 0.0
	for i in 18:
		fx.append({"type": "spark", "p": d.position + Vector2(rng.randf_range(-8, 8), -rng.randf_range(4, tall)),
			"v": Vector2(rng.randf_range(-90, 90), rng.randf_range(-70, 30)), "col": SILK_COL, "life": 1.0, "age": 0.0})
	await wait(8)
	var p0 := a.position
	a.set_pose("jump")
	for i in 12:
		var f := float(i + 1) / 12.0
		a.position = p0.lerp(Vector2(x0, GROUND), f) - Vector2(0, sin(f * PI) * 22.0)
		await wait(1)
	a.position = Vector2(x0, GROUND)
	a.facing = dir
	_dust(a.position)
	a.set_pose("ready")
	await wait(12)
	d.reacting = false
	d.set_pose("hurt")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Ox far critical: it paws the earth, lowers its horns and charges; it does
## not stop when it hits. The foe is driven back across the field, earth
## turning over in a furrow behind, and tossed off the end of the row.
func anim_plough_the_field(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	for k in 3:
		for i in 6:
			a.set_pose("lowwind", {"scrape": float(i + 1) / 6.0})
			await wait(1)
		a.set_pose("lowwind", {"scrape": 0.0})
		_furrow(a.position + Vector2(dir * 8, 0), dir, 8)
		sfx("thud", 1.1, -4.0)
		await wait(5)
	_callout("MRROOOO!", a.position + Vector2(0, -60), Color(1.0, 0.85, 0.6))
	sfx("roar", 0.8)
	a.set_pose("windup")
	await wait(16)
	a.trail = true
	var stop := d.position.x - dir * (_reach(a, d) - 8.0)
	var k := 0
	while (stop - a.position.x) * dir > 0.5:
		a.position.x = move_toward(a.position.x, stop, 7.0)
		a.set_pose("charge", {"gore": 1.0})
		if k % 3 == 0:
			_dust(a.position + Vector2(-dir * 14, 0))
			shake = maxf(shake, 2.0)
		k += 1
		await wait(1)
	_light_hit(a, d)
	shake = 5.0
	d.reacting = true
	# on it goes, the foe on its horns
	var gap := d.position.x - a.position.x
	var edge := 26.0 if dir < 0 else W - 26.0
	var n := 0
	while (edge - d.position.x) * dir > 0.5 or n < 14:
		if (edge - d.position.x) * dir > 0.5:
			a.position.x += dir * minf(2.6, absf(edge - d.position.x))
			d.position.x = a.position.x + gap
		a.set_pose("charge", {"gore": 1.0})
		d.set_pose("hurt", {"lean": -30, "stance": 10})
		if n % 3 == 0:
			_furrow(d.position, -dir, 5)
			shake = maxf(shake, 2.5)
		if n % 9 == 8:
			_light_hit(a, d)
		n += 1
		await wait(1)
	a.trail = false
	a.set_pose("slash_up", {"toss": 1.0})
	_arc(a, 60, -90, 24, Color(1, 0.95, 0.85))
	impact(a, d, true)
	d.reacting = true
	await _toss_up(d, 44.0, 20)
	_furrow(d.position, dir, 14)
	await wait(20)
	d.reacting = false
	d.set_pose("hurt")
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Clods of earth thrown up from the ground at p, away along dir.
func _furrow(p: Vector2, dir: int, n: int) -> void:
	for i in n:
		fx.append({"type": "spark", "p": p + Vector2(rng.randf_range(-5, 5), -1), "v": Vector2(dir * rng.randf_range(-10, 90), -rng.randf_range(40, 150)),
			"col": Color(0.42, 0.28, 0.16) if i % 2 == 0 else Color(0.58, 0.42, 0.24), "life": 1.0, "age": 0.0})


## Ox close critical: the foe hits it as hard as they can. It chews. They hit
## it again. It looks at them ("...MOO."), turns round without hurrying, and
## kicks them with both hind hooves.
func anim_stubborn(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("idle")
	await wait(8)
	d.reacting = true
	for k in 2:
		d.set_pose("windup")
		await wait(7)
		d.set_pose("slash" if k == 0 else "slash_up")
		var cp := a.position + Vector2(dir * 18, -24 + k * 5)
		sfx("parry", 0.7)
		fx.append({"type": "parry", "p": cp, "life": 1.0, "age": 0.0})
		_sparks(cp, dir, 5)
		_text_pop("TINK", cp + Vector2(-8, -24 - k * 8), Color(0.85, 0.88, 0.95))
		await wait(13)
	d.set_pose("ready")
	await wait(12)
	_callout("...MOO.", a.position + Vector2(0, -58), Color(1.0, 0.95, 0.8))
	await wait(30)
	# about face
	a.set_pose("crouch_low")
	await wait(5)
	a.facing = -dir
	a.set_pose("idle")
	await wait(14)
	a.glint = 1.0
	a.set_pose("lowwind")
	await wait(9)
	a.set_pose("ready", {"buck": 0.5})
	await wait(2)
	a.set_pose("ready", {"buck": 1.0})
	_streak_fx(d.position + Vector2(-dir * 14, -22), 30.0)
	impact(a, d, true)
	shake = 9.0
	d.reacting = true
	d.set_pose("hurt", {"lean": -30})
	_dust(a.position + Vector2(-dir * 8, 0))
	await _toss_up(d, 24.0, 16)
	a.set_pose("idle")
	_dust(a.position + Vector2(dir * 10, 0))
	await wait(14)
	d.reacting = false
	d.set_pose("hurt")
	a.facing = dir
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Gnome engineer far critical: he lobs a brass box into the field; it lands,
## sprouts three legs and a barrel ("SENTRY UP!"), rattles off a burst of
## aether bolts while he pops away beside it; then both overcharge for one
## great crossed beam, and the sentry blows itself to bits ("WARRANTY VOID.").
## (exchange() plays the crit charge-up before a caster's critical and fades back after.)
func anim_sentry_gun(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var lift := a.position + Vector2(-dir * 14, -26)
	a.set_pose("ready", {"claw2": _fig_pt(a, lift), "grip": 0.3})
	var box := {"type": "loot", "kind": "turret", "p": lift + Vector2(0, -2), "spin": 0.0, "rate": 0.0, "dir": float(dir), "open": 0.0,
		"hot": 0.0, "kick": 0.0, "life": 1.0, "age": 0.0}
	fx.append(box)
	await wait(12)
	a.set_pose("ready", {"claw2": _fig_pt(a, a.position + Vector2(dir * 16, -30)), "grip": 1.0, "lean": 20})
	sfx("throw")
	var p0: Vector2 = box["p"]
	# it needs room for the barrel, wherever the two of them stand
	var p1 := Vector2(lerpf(a.position.x, d.position.x, 0.42), GROUND)
	for i in 18:
		var f := float(i + 1) / 18.0
		box["p"] = p0.lerp(p1, f) - Vector2(0, sin(f * PI) * 34.0)
		box["spin"] = dir * f * TAU
		await wait(1)
	box["spin"] = 0.0
	sfx("thud")
	_dust(p1)
	shake = 3.0
	await wait(8)
	_callout("SENTRY UP!", a.position + Vector2(0, -56), GNOMENG_COL)
	for i in 10:
		box["open"] = float(i + 1) / 10.0
		if i % 3 == 0:
			sfx("click", 1.2 + i * 0.05)
		await wait(1)
	a.set_pose("ready")
	await wait(12)
	d.reacting = true
	var mz := p1 + Vector2(dir * 15, -12)
	for k in 7:
		box["hot"] = 0.6
		box["kick"] = 2.0
		var hit := d.position + Vector2(rng.randf_range(-4, 4), -rng.randf_range(12, 28))
		fx.append({"type": "beam", "a": mz, "b": hit, "w": 1.2, "col": GNOMENG_COL, "life": 1.0, "age": 0.0})
		sfx("click", 0.7, 4.0)
		if k % 2 == 1:  # every other shot is his own
			a.set_pose("cast", {"charge": 1.0, "lean": -14, "ext": 8.0})
			fx.append({"type": "beam", "a": _whip_tip(a), "b": hit + Vector2(0, -4), "w": 1.0, "col": GNOMENG_COL, "life": 1.0, "age": 0.0})
		else:
			a.set_pose("cast", {"charge": 0.3})
		_light_hit(a, d)
		_aether_sparks(hit, 2)
		d.set_pose("hurt", {"lean": -8 - (k % 2) * 8})
		await wait(2)
		box["hot"] = 0.1
		box["kick"] = 0.0
		await wait(3)
	# overcharge
	_callout("MORE POWER!", a.position + Vector2(0, -56), Color(1.0, 0.9, 0.5))
	sfx("charge", 1.3)
	for i in 26:
		box["hot"] = float(i + 1) / 26.0
		a.set_pose("cast", {"charge": float(i + 1) / 26.0, "crouch": 4})
		box["p"] = p1 + Vector2(rng.randf_range(-1, 1), 0) * float(i) / 18.0
		if i % 4 == 0:
			_aether_sparks(mz, 2)
		await wait(1)
	var ray := {"type": "beam", "a": mz, "b": d.position + Vector2(dir * 4, -20), "w": 7.0, "col": GNOMENG_COL, "hold": true, "life": 1.0, "age": 0.0}
	fx.append(ray)
	var ray2 := {"type": "beam", "a": _whip_tip(a), "b": d.position + Vector2(dir * 4, -20), "w": 4.0, "col": GNOMENG_COL, "hold": true, "life": 1.0, "age": 0.0}
	fx.append(ray2)
	a.set_pose("cast", {"charge": 1.0, "lean": -18})
	sfx("boom", 1.2)
	flash = 0.8
	impact(a, d, true)
	shake = 8.0
	for i in 14:
		ray["b"] = d.position + Vector2(dir * 4, -20)
		ray["w"] = 7.0 + sin(i * 2.0) * 1.5
		ray2["a"] = _whip_tip(a)
		ray2["b"] = ray["b"]
		ray2["w"] = 4.0 + sin(i * 2.4)
		box["kick"] = 3.0
		_aether_sparks(d.position + Vector2(0, -20), 1)
		await wait(1)
	ray["hold"] = false
	ray2["hold"] = false
	# and that was the last of it
	box["hot"] = 0.0
	for i in 12:
		box["p"] = p1 + Vector2(1.5 if i % 2 == 0 else -1.5, 0)
		if i % 3 == 0:
			fx.append({"type": "puff", "p": p1 + Vector2(rng.randf_range(-4, 4), -14), "v": Vector2(rng.randf_range(-20, 20), -70), "r": 1.8, "col": Color(0.45, 0.45, 0.48),
				"life": 0.5, "age": 0.0})
		await wait(1)
	box["life"] = 0.0
	sfx("boom", 1.6, -5.0)
	shake = 4.0
	for i in 16:
		fx.append({"type": "spark", "p": p1 + Vector2(0, -10), "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(50, 150),
			"col": Color(0.9, 0.7, 0.3) if i % 2 == 0 else Color(1.0, 0.5, 0.2), "life": 1.0, "age": 0.0})
	_callout("WARRANTY VOID.", a.position + Vector2(0, -56), Color(1.0, 0.8, 0.5))
	a.set_pose("ready")
	await wait(26)
	d.reacting = false
	d.set_pose("hurt")
	a.stance = "neutral"


## Gnome engineer close critical: he trots in, the claw picks the foe up by
## the middle ("HOLD STILL."), and he knocks on them three times with the
## cannon's barrel like a stuck boiler, CLANG, CLANG, CLANG; then he puts the
## muzzle to their ribs, lets the whole core go through it, and the blast
## throws them out of the claw.
func anim_percussive_maintenance(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var x0 := a.position.x
	var xt := clampf(d.position.x - dir * (30.0 + d.front_pad), 20.0, W - 20.0)
	a.set_pose("ready")
	while absf(xt - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, xt, 3.0)
		await wait(1)
	var mid := Vector2(0, -20)
	var barrel := 11.0 * Fighter.S * a.size  # breech to muzzle
	a.set_pose("ready", {"claw2": _fig_pt(a, d.position + mid), "grip": 0.8})
	_light_hit(a, d)
	sfx("click", 0.8)
	d.reacting = true
	d.set_pose("hurt")
	await wait(6)
	for i in 14:
		d.position.y = GROUND - 16.0 * sin(float(i + 1) / 14.0 * PI * 0.5)
		a.set_pose("ready", {"claw2": _fig_pt(a, d.position + mid), "grip": 0.4})
		await wait(1)
	_callout("HOLD STILL.", a.position + Vector2(0, -54), GNOMENG_COL)
	await wait(20)
	for k in 3:
		var at := d.position + Vector2(-dir * (barrel + 3.0), -30)
		a.set_pose("ready", {"claw2": _fig_pt(a, d.position + mid), "grip": 0.4, "claw": _fig_pt(a, at + Vector2(-dir * 4, -4)), "aim": -75})
		await wait(7)
		a.set_pose("ready", {"claw2": _fig_pt(a, d.position + mid), "grip": 0.4, "claw": _fig_pt(a, at), "aim": 5})
		_light_hit(a, d)
		sfx("armor", 0.9 + k * 0.1, 4.0)
		_text_pop("CLANG!", d.position + Vector2(-14 + (k - 1) * 14, -50 - k * 12), Color(1.0, 0.9, 0.5))
		d.set_pose("hurt", {"lean": -12 + (k % 2) * 24})
		shake = 3.0
		await wait(8)
	# muzzle to the ribs, and the whole core through it
	sfx("charge", 1.2)
	for i in 30:
		var f := float(i + 1) / 30.0
		a.set_pose("ready", {"claw2": _fig_pt(a, d.position + mid), "grip": 0.4, "charge": f, "aim": -8,
			"claw": _fig_pt(a, d.position + Vector2(-dir * (barrel + 2.0), -17))})
		if i % 4 == 0:
			_aether_arc(_whip_tip(a), d.position + Vector2(rng.randf_range(-8, 8), -rng.randf_range(4, 34)), 1.0)
			d.flash = 0.7
		d.set_pose("hurt", {"lean": -18 if (i / 2) % 2 == 0 else 10})
		shake = maxf(shake, f * 2.0)
		await wait(1)
	var mz := _whip_tip(a)
	a.set_pose("cast", {"lean": -24, "charge": 1.0, "grip": 1.0})
	sfx("boom", 1.2)
	impact(a, d, true)
	d.reacting = true
	d.set_pose("hurt", {"lean": -34})
	flash = 1.0
	shake = 8.0
	_aether_sparks(mz, 20)
	_mk_vent(mz, Vector2(dir * 8.0, -14.0), 2.6, true)
	var dx := d.position.x
	var far := clampf(dx + dir * 16.0, 20.0, W - 20.0)
	for i in 12:
		var f := float(i + 1) / 12.0
		d.position = Vector2(lerpf(dx, far, f), GROUND - 16.0 * (1.0 - f * f))
		a.position.x = xt - dir * 8.0 * f  # and him a step the other way
		await wait(1)
	d.position.y = GROUND
	_dust(d.position)
	await wait(12)
	_callout("GOOD AS NEW!", a.position + Vector2(0, -66), Color(1.0, 0.9, 0.5))
	a.set_pose("ready")
	await wait(20)
	d.reacting = false
	d.set_pose("hurt")
	while absf(x0 - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, x0, 3.0)
		await wait(1)
	a.position.x = x0
	a.stance = "neutral"


## Sasquatch far critical: the picture goes grainy. He strides through the
## frame, turns to look straight at the camera, CLICK, and is gone. The foe
## looks about; nothing. He is behind them.
func anim_blurry_footage(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _tween_dim(0.0, 8)
	var film := {"type": "film", "life": 1.0, "age": 0.0}
	fx.append(film)
	sfx("click")
	var x0 := a.position.x
	var xm := x0 + dir * minf(34.0, absf(d.position.x - x0) * 0.4)
	var n := 48
	for i in n:
		var f := float(i + 1) / n
		a.position.x = lerpf(x0, xm, f)
		var step := sin(f * TAU * 2.0)
		a.set_pose("idle", {"lean": 12, "crouch": 4, "stance": 8.0 * step, "arm": 92.0 - step * 34.0, "sword": 130, "look": f > 0.45 and f < 0.9})
		if i % 12 == 0:
			sfx("click", 0.8, -6.0)
		await wait(1)
	a.set_pose("idle", {"lean": 10, "crouch": 4, "stance": 8, "arm": 70, "sword": 130, "look": true})
	await wait(10)
	_callout("CLICK!", Vector2(W * 0.5, 60), Color.WHITE)
	sfx("click", 1.3, 6.0)
	flash = 1.0
	a.alpha = 0.0
	await wait(8)
	film["life"] = 0.0
	# gone: a few leaves where he stood
	for i in 8:
		fx.append({"type": "feather", "p": a.position + Vector2(rng.randf_range(-10, 10), -rng.randf_range(10, 40)), "v": Vector2(rng.randf_range(-30, 30), -20),
			"ph": rng.randf() * TAU, "col": Color(0.4, 0.6, 0.25) if i % 2 == 0 else Color(0.7, 0.5, 0.2), "life": 1.0, "age": 0.0})
	d.reacting = true
	await wait(16)
	var df := d.facing
	for k in 2:
		d.facing = -d.facing
		d.set_pose("idle")
		await wait(13)
	d.facing = df
	d.set_pose("ready")
	_callout("...HUH!", d.position + Vector2(0, -56), Color(0.9, 0.95, 1.0))
	await wait(16)
	await _tween_dim(0.6, 8)
	# room behind them, or failing that back in front
	var bx := d.position.x + dir * (a.reach + 2.0)
	if bx < 18.0 or bx > W - 18.0:
		bx = d.position.x - dir * _reach(a, d)
	a.position.x = bx
	a.facing = 1 if d.position.x > bx else -1
	a.set_pose("windup")
	for i in 8:
		a.alpha = float(i + 1) / 8.0
		await wait(1)
	a.glint = 1.0
	await wait(16)
	a.set_pose("slash", {"echo": 3, "crouch": 7})
	_arc(a, -120, 80, 28, Color(1, 0.95, 0.8))
	impact(a, d, true)
	shake = 8.0
	_dust(d.position)
	await wait(26)
	d.reacting = false
	d.set_pose("hurt")
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Sasquatch close critical: he backhands the foe, turns to the nearest pine,
## hugs it round the trunk, and heaves.
func anim_tree_hugger(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("lowwind")
	await wait(5)
	a.set_pose("slash_up", {"echo": 2})
	_arc(a, 80, -90, 26, Color.WHITE)
	_light_hit(a, d)
	d.set_pose("hurt", {"lean": -16})
	await wait(10)
	# a pine shoots up behind him
	var foot := a.position + Vector2(-dir * 12, 1)
	var up := -PI / 2.0
	var tall := clampf(absf(d.position.x - foot.x) / 50.0, 1.0, 1.6)  # tall enough to reach them
	var tree := {"type": "loot", "kind": "pine", "p": foot, "spin": up, "rate": 0.0, "grow": 0.1, "life": 1.0, "age": 0.0}
	fx.append(tree)
	for i in 10:
		tree["grow"] = tall * float(i + 1) / 10.0
		await wait(1)
	_dust(foot)
	await wait(8)
	for k in 3:
		a.set_pose("ready", {"lean": -14 - k * 4, "crouch": 5, "noweapon": true, "arm": 150})
		sfx("thud", 1.0 - k * 0.1)
		shake = 2.5 + k
		_dust(foot)
		for i in 6:
			tree["spin"] = up + dir * 0.05 * sin(i * 1.6) * (k + 1)
			fx.append({"type": "feather", "p": foot + Vector2(rng.randf_range(-12, 12), -rng.randf_range(30, 56)), "v": Vector2(rng.randf_range(-20, 20), 0),
				"ph": rng.randf() * TAU, "col": Color(0.22, 0.5, 0.26), "life": 0.8, "age": 0.0})
			await wait(1)
		await wait(4)
	_callout("HRAAAGH!", a.position + Vector2(0, -74), Color(0.8, 1.0, 0.6))
	a.set_pose("crit_ready", {"noweapon": true})
	await wait(10)
	# and over it goes
	d.reacting = true
	var lie := up + dir * PI * 0.47
	var fall := 18
	for i in fall:
		var f := float(i + 1) / fall
		tree["spin"] = lerpf(up, lie, f * f)
		if i == 12:
			a.set_pose("slash", {"noweapon": true})
			d.set_pose("hurt", {"crouch": 8})
		await wait(1)
	impact(a, d, true)
	sfx("boom", 0.8, -2.0)
	shake = 10.0
	for k in 3:
		_dust(foot + Vector2(dir * (18 + k * 16), 0))
	d.set_pose("hurt", {"crouch": 12, "lean": -30})
	await wait(26)
	for i in 14:
		tree["life"] = 1.0 - float(i + 1) / 14.0
		await wait(1)
	tree["life"] = 0.0
	d.reacting = false
	d.set_pose("hurt")
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Xiaolin far critical: staff on his back, palms together, one slow breath;
## a ring of light opens under him. He thrusts out a single palm, and a palm
## of golden light the size of a house comes down on the foe.
func anim_golden_palm(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("idle", {"stow": true, "pray": true, "crouch": 5, "stance": 9, "lean": 0})
	_callout("...BREATHE.", a.position + Vector2(0, -56), PALM_COL)
	for i in 36:
		if i % 12 == 0:
			fx.append({"type": "circle", "p": a.position, "col": PALM_COL, "life": 1.0, "age": 0.0})
		var ang := rng.randf() * TAU
		fx.append({"type": "spark", "p": a.position + Vector2(0, -20) + Vector2.from_angle(ang) * 22.0, "v": -Vector2.from_angle(ang) * 100.0,
			"col": PALM_COL, "life": 0.8, "age": 0.0})
		await wait(1)
	await _tween_dim(0.85, 8)
	a.set_pose("thrust_wind", {"stow": true, "arm": 170})
	await wait(8)
	var palm := {"type": "goldpalm", "p": Vector2(d.position.x, -40), "r": 2.2, "dir": dir, "life": 0.0001, "age": 0.0}
	fx.append(palm)
	sfx("shine", 0.6)
	a.set_pose("thrust", {"stow": true, "arm": -50, "lean": -6, "crouch": 2})
	for i in 14:
		palm["life"] = float(i + 1) / 14.0
		palm["p"] = Vector2(d.position.x, lerpf(-40.0, 62.0, float(i + 1) / 14.0))
		await wait(1)
	await wait(16)
	d.reacting = true
	a.set_pose("thrust", {"stow": true, "arm": 30, "echo": 2})
	sfx("whoosh", 0.7, 6.0)
	for i in 6:
		palm["p"] = Vector2(d.position.x, lerpf(62.0, GROUND - 20.0, float(i + 1) / 6.0))
		await wait(1)
	impact(a, d, true)
	sfx("boom", 0.8)
	flash = 1.0
	shake = 10.0
	d.set_pose("hurt", {"crouch": 12})
	for s in [-1, 0, 1]:
		_dust(d.position + Vector2(s * 16, 0))
	for r in [4.0, 14.0]:
		fx.append({"type": "kiring", "p": d.position + Vector2(0, -6), "r": r, "life": 1.0, "age": 0.0})
	for i in 20:
		fx.append({"type": "spark", "p": d.position + Vector2(rng.randf_range(-20, 20), -4), "v": Vector2(rng.randf_range(-100, 100), -rng.randf_range(30, 130)),
			"col": PALM_COL, "life": 1.0, "age": 0.0})
	await wait(20)
	for i in 14:
		palm["life"] = 1.0 - float(i + 1) / 14.0
		await wait(1)
	palm["life"] = 0.0
	a.set_pose("idle", {"stow": true, "pray": true})
	await wait(16)
	d.reacting = false
	d.set_pose("hurt")
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Xiaolin close critical: the five animals. Staff on his back, he passes
## through them a blow at a time: the tiger's claw, the leopard's fist, the
## snake's fingers, the crane's kick, and the dragon, spinning up from the
## ground.
func anim_five_animals(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready", {"stow": true, "pray": true})
	await wait(10)
	d.reacting = true
	var chest := Vector2(-dir * 3, -22)
	# tiger
	_callout("TIGER", a.position + Vector2(-dir * 10, -58), Color(1.0, 0.65, 0.25))
	a.set_pose("windup", {"stow": true})
	await wait(7)
	a.set_pose("slash", {"stow": true, "arm": 15})
	_claw_fx(a, d, true)
	_light_hit(a, d)
	d.set_pose("hurt", {"lean": -10})
	await wait(13)
	# leopard: two short fast fists
	_callout("LEOPARD", a.position + Vector2(-dir * 10, -73), Color(1.0, 0.9, 0.4))
	for k in 3:
		a.set_pose("ready", {"stow": true, "arm": 150})
		await wait(2)
		a.set_pose("thrust", {"stow": true, "arm": -5 + k * 12})
		_light_hit(a, d)
		d.set_pose("hurt", {"lean": -6 - k * 5})
		await wait(4)
	await wait(6)
	# snake: the fingers dart, under and up
	_callout("SNAKE", a.position + Vector2(-dir * 10, -88), Color(0.55, 1.0, 0.45))
	a.set_pose("crouch_low", {"stow": true, "arm": 60})
	await wait(8)
	a.set_pose("thrust", {"stow": true, "crouch": 8, "lean": 34, "arm": -22})
	_streak_fx(d.position + chest, 22.0)
	_venom(d.position + chest, 8)
	_light_hit(a, d)
	d.set_pose("hurt", {"lean": -24})
	await wait(13)
	# crane: up on one leg, wings wide, and the kick
	_callout("CRANE", a.position + Vector2(-dir * 10, -103), Color(0.92, 0.96, 1.0))
	a.set_pose("crit_ready", {"stow": true, "kick": 0.45, "kang": 45.0, "arm": -35, "wings": true})
	await wait(14)
	a.set_pose("crit_ready", {"stow": true, "kick": 1.0, "kang": -38.0, "lean": -20, "arm": -60, "wings": true})
	_arc(a, 60, -70, 22, Color(0.92, 0.96, 1.0))
	_feathers(d.position + Vector2(0, -26), 8, Color(0.95, 0.97, 1.0))
	_light_hit(a, d)
	d.set_pose("hurt", {"lean": -34})
	await wait(14)
	# dragon: round and up
	a.set_pose("crouch_low", {"stow": true})
	a.glint = 1.0
	_callout("DRAGON", a.position + Vector2(-dir * 10, -118), PALM_COL)
	await wait(14)
	a.trail = true
	for i in 12:
		var f := float(i + 1) / 12.0
		a.position.y = GROUND - sin(f * PI * 0.5) * 30.0
		a.set_pose("slash_up", {"stow": true, "arm": -80, "echo": 2})
		if i % 3 == 1:
			a.facing = -a.facing
		fx.append({"type": "ember", "p": a.position + Vector2(cos(f * TAU * 2.0) * 12.0, -18), "v": Vector2(0, -40), "r": 3.0, "col": PALM_COL, "life": 1.0, "age": 0.0})
		if i == 2:
			impact(a, d, true)
			d.reacting = true
			d.set_pose("hurt", {"lean": -40})
		if i >= 2:
			d.position.y = GROUND - sin(minf(1.0, (i - 1) / 10.0) * PI * 0.5) * 34.0
		await wait(1)
	a.facing = dir
	await wait(5)
	for i in 10:
		var f := float(i + 1) / 10.0
		a.position.y = GROUND - 30.0 * (1.0 - f * f)
		d.position.y = GROUND - 34.0 * (1.0 - f * f)
		a.set_pose("jump", {"stow": true})
		await wait(1)
	a.position.y = GROUND
	d.position.y = GROUND
	a.trail = false
	shake = 6.0
	_dust(d.position)
	a.set_pose("idle", {"stow": true, "pray": true})
	await wait(26)
	d.reacting = false
	d.set_pose("hurt")
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


# ---- the drider, the meteor hammer, the nun, the plains rider ----


const GLASS_COLS := [Color(0.95, 0.25, 0.3), Color(0.25, 0.5, 1.0), Color(1.0, 0.8, 0.25), Color(0.3, 0.85, 0.45), Color(0.75, 0.4, 1.0)]
const FLAME_COL := Color(1.0, 0.6, 0.2)


## What every one of these criticals ends on: the foe let go of, the attacker
## back on guard, the light back up.
func _crit_done(a: Fighter, d: Fighter) -> void:
	d.reacting = false
	d.set_pose("hurt")
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Drider far critical: her whip cracks at the sky and threads of silk come
## down out of the dark onto the foe's wrists, knee and crown. Strung up, they
## dance as her fingers move, walk to her against their will, and are hoisted
## high; then she cuts the strings.
func anim_marionette(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("slash_up", {"wang": -80.0, "lash": 1.0, "crack": true, "rise": 0.5})
	sfx("swing", 1.4)
	_streak_fx(_whip_tip(a), 18.0)
	await wait(14)
	var tall := 18.0 if d.mounted or d.bear or d.dragon or d.elephant else 0.0
	var ties := [Vector2(-9, -18 - tall), Vector2(9, -18 - tall), Vector2(0, -36 - tall), Vector2(5, -7)]
	var lines := []
	for v in ties:
		var s := {"type": "webline", "a": Vector2(d.position.x + v.x * 2.2, -8), "b": Vector2(d.position.x + v.x * 2.2, -8), "sag": 0.0, "life": 1.0, "age": 0.0}
		fx.append(s)
		lines.append(s)
	# every string hangs from straight above and ends on its limb
	var string_up := func() -> void:
		for i in ties.size():
			var v: Vector2 = ties[i]
			lines[i]["a"] = Vector2(d.position.x + v.x * 2.2, -8)
			lines[i]["b"] = d.position + v
	for k in 10:
		for i in ties.size():
			var v: Vector2 = ties[i]
			lines[i]["b"] = Vector2(d.position.x + v.x * 2.2, -8).lerp(d.position + v, float(k + 1) / 10.0)
		await wait(1)
	d.reacting = true
	_light_hit(a, d)
	_callout("DANCE LITTLE FLY.", a.position + Vector2(0, -70), Color(0.9, 0.7, 1.0))
	# jerked off the ground, and made to dance on the spot
	var dfc := d.facing
	var steps := ["crit_ready", "crouch_low", "jump", "slash_up", "hurt", "crit_ready"]
	for k in steps.size():
		d.set_pose(steps[k], {"rot": 14.0 if k % 2 == 0 else -14.0})
		d.facing = dfc if k % 3 != 2 else -dfc
		a.set_pose("crit_ready", {"lash": 0.0, "rise": 0.3, "arm": -70 + (k % 2) * 45, "sword": -60})
		sfx("click", 0.8 + k * 0.08)
		for i in 9:
			d.position.y = GROUND - 8.0 - sin((i + 1) / 9.0 * PI) * 9.0
			string_up.call()
			await wait(1)
	d.facing = dfc
	# walked across to her, feet hardly touching
	var x0 := d.position.x
	var x1 := a.position.x + dir * (_reach(a, d) - 4.0)
	var n := maxi(8, int(absf(x1 - x0) / 2.4))
	for i in n:
		var f := float(i + 1) / n
		d.position = Vector2(lerpf(x0, x1, f), GROUND - 3.0 - absf(sin(f * n * 0.22)) * 4.0)
		d.set_pose("run" if (i / 6) % 2 == 0 else "run2", {"lean": -8, "rot": sin(i * 0.3) * 8.0})
		a.set_pose("crit_ready", {"lash": 0.0, "rise": 0.3, "arm": -45 + sin(i * 0.3) * 25.0, "sword": -60})
		string_up.call()
		await wait(1)
	# hoisted
	a.set_pose("crit_ready", {"lash": 0.0, "rise": 0.8, "arm": -60})
	sfx("whoosh", 1.2, 4.0)
	for i in 12:
		d.position.y = lerpf(GROUND - 3.0, GROUND - 52.0, 1.0 - pow(1.0 - (i + 1) / 12.0, 2.0))
		d.set_pose("jump", {"rot": sin(i * 0.8) * 8.0})
		string_up.call()
		await wait(1)
	await wait(12)
	# the strings cut
	a.set_pose("windup")
	await wait(6)
	a.set_pose("slash_up", {"wang": -50.0, "lash": 1.0, "crack": true, "echo": 2})
	sfx("swing", 1.3)
	for s in lines:
		var q: Vector2 = Vector2(s["a"]).lerp(s["b"], 0.6)
		for i in 4:
			fx.append({"type": "spark", "p": q, "v": Vector2(rng.randf_range(-60, 60), rng.randf_range(-60, 60)), "col": SILK_COL, "life": 1.0, "age": 0.0})
		s["life"] = 0.0
	var y0 := d.position.y
	for i in 8:
		d.position.y = lerpf(y0, GROUND, pow((i + 1) / 8.0, 2.0))
		d.set_pose("hurt", {"lean": -30})
		if i == 4:
			a.set_pose("slash", {"lash": 0.7})
		await wait(1)
	d.position.y = GROUND
	a.set_pose("slash", {"lash": 1.0, "crack": true, "echo": 2, "rise": 0.8})
	impact(a, d, true)
	d.reacting = true
	shake = 8.0
	_dust(d.position)
	_dust(d.position + Vector2(dir * 8, 0))
	await wait(26)
	await _crit_done(a, d)


## Drider close critical: she rears up over the foe and her front legs go in
## like needles, left and right, faster and faster; then the whip takes them
## round the middle, drags them in, and the last two land together.
func anim_eight_stilettos(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var x0 := a.position.x
	var dx := d.position.x
	await _crit_charge(a)
	d.reacting = true
	# near enough for the points of her legs
	var near := d.position.x - dir * (40.0 + d.front_pad * 0.5)
	for i in 8:
		a.position.x = lerpf(x0, near, float(i + 1) / 8.0)
		a.set_pose("ready", {"gallop": true, "rise": float(i + 1) / 8.0})
		await wait(1)
	a.set_pose("crit_ready", {"rise": 1.0, "lash": 0.0, "arm": -40, "sword": -60, "lean": -8})
	await wait(12)
	for k in 6:
		var key := "stab" if k % 2 == 0 else "stab2"
		a.set_pose("crit_ready", {"rise": 1.0, "lash": 0.0, "arm": -40, "sword": -60, "lean": 4, key: 1.0, "ox": 3.0})
		var hp := d.position + Vector2(-dir * 4, -14 - (k * 7) % 16)
		_streak_fx(hp, 16.0)
		_light_hit(a, d)
		for i in 4:
			fx.append({"type": "spark", "p": hp, "v": Vector2(dir * rng.randf_range(20, 110), rng.randf_range(-70, 40)),
				"col": Color(0.95, 0.3, 0.5), "life": 1.0, "age": 0.0})
		d.set_pose("hurt", {"lean": -8 - (k % 3) * 8})
		await wait(maxi(2, 7 - k))
		a.set_pose("crit_ready", {"rise": 1.0, "lash": 0.0, "arm": -40, "sword": -60, "lean": -2})
		await wait(maxi(2, 5 - k))
	await wait(8)
	# the whip, round them
	a.set_pose("windup", {"rise": 0.6})
	await wait(6)
	for i in 4:
		a.set_pose("slash", {"lash": 0.4 + i * 0.2, "aim": _aim_pt(a, d)})
		await wait(1)
	_light_hit(a, d)
	d.set_pose("hurt", {"lean": 12})
	a.set_pose("ready", {"lash": 1.0, "wrap": _wrap_pt(a, d), "rise": 1.0})
	_callout("COME HERE.", a.position + Vector2(0, -70), Color(0.9, 0.7, 1.0))
	await wait(16)
	sfx("whoosh", 1.0, 5.0)
	for i in 6:
		d.position.x = dx - dir * 8.0 * (i + 1) / 6.0
		d.set_pose("hurt", {"lean": 26})
		a.set_pose("ready", {"lash": 1.0, "wrap": _wrap_pt(a, d), "rise": 1.0, "lean": -14, "arm": 150})
		await wait(1)
	a.set_pose("ready", {"lash": 1.0, "wrap": _wrap_pt(a, d), "rise": 1.0, "stab": 1.0, "stab2": 1.0, "lean": 10, "ox": 4.0})
	for s in [-5.0, 5.0]:
		_streak_fx(d.position + Vector2(dir * 4, -18 + s), 34.0)
	impact(a, d, true)
	d.reacting = true
	for i in 16:
		fx.append({"type": "spark", "p": d.position + Vector2(0, -18), "v": Vector2(dir * rng.randf_range(20, 170), rng.randf_range(-100, 60)),
			"col": Color(0.95, 0.3, 0.5) if i % 2 == 0 else SILK_COL, "life": 1.0, "age": 0.0})
	d.set_pose("hurt", {"lean": -34})
	await wait(16)
	for i in 8:
		d.position.x = lerpf(dx - dir * 8.0, dx, float(i + 1) / 8.0)
		a.position.x = lerpf(near, x0, float(i + 1) / 8.0)
		a.set_pose("ready", {"gallop": true, "rise": 1.0 - (i + 1) / 8.0})
		await wait(1)
	a.position.x = x0
	d.position.x = dx
	await wait(10)
	await _crit_done(a, d)


## Sparks and embers off the burning hammer.
func _meteor_trail(p: Vector2, n: int) -> void:
	for i in n:
		fx.append({"type": "ember", "p": p + Vector2(rng.randf_range(-3, 3), rng.randf_range(-3, 3)), "v": Vector2(rng.randf_range(-30, 30), rng.randf_range(-50, 5)),
			"r": rng.randf_range(1.5, 3.5), "col": FLAME_COL, "life": 1.0, "age": 0.0})


## Meteor hammer far critical: the ball is whirled until it catches fire, let
## go straight up, and the cord runs out after it into the sky. A quiet
## moment; then one long pull, and it comes back down as a falling star.
func anim_falling_star(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	for i in 54:
		var f := float(i + 1) / 54.0
		a.set_pose("ready", {"whirl": 0.85 + f * 0.45, "fire": clampf(f * 1.6 - 0.4, 0.0, 1.0), "arm": -40, "feed": 0.0, "lean": 4})
		if i % 9 == 0:
			sfx("swing", 0.7 + f * 0.7, -4.0)
		if f > 0.4 and i % 2 == 0:
			_meteor_trail(_whip_tip(a), 1)
		await wait(1)
	# up it goes
	a.set_pose("crouch_low", {"whirl": 1.0, "wha": 90.0, "fire": 1.0})
	await wait(6)
	var top := Vector2(lerpf(a.position.x, d.position.x, 0.55), -50)
	sfx("throw", 0.8)
	sfx("fire")
	for i in 8:
		a.set_pose("slash_up", {"aim": _fig_pt(a, top), "reach": float(i + 1) / 8.0, "fire": 1.0, "lean": -14})
		_meteor_trail(_whip_tip(a), 2)
		await wait(1)
	shake = 3.0
	for i in 34:
		a.set_pose("slash_up", {"aim": _fig_pt(a, top + Vector2(sin(i * 0.5) * 3.0, 0)), "reach": 1.0, "lean": -14})
		if i == 8:
			_callout("...", d.position + Vector2(0, -62), Color.WHITE)
		await wait(1)
	# and the pull
	d.reacting = true
	a.set_pose("plunge", {"aim": _fig_pt(a, top), "reach": 1.0})
	sfx("whoosh", 0.6, 8.0)
	await wait(5)
	var from := Vector2(d.position.x - dir * 46.0, -46.0)
	var to := d.position + Vector2(0, -34 if d.mounted else -24)
	for i in 8:
		var q := from.lerp(to, pow((i + 1) / 8.0, 1.4))
		a.set_pose("slash", {"aim": _fig_pt(a, q), "reach": 1.0, "fire": 1.0})
		_meteor_trail(q, 4)
		shake = maxf(shake, 1.0 + i * 0.5)
		await wait(1)
	impact(a, d, true)
	d.reacting = true
	sfx("boom")
	flash = 1.0
	shake = 11.0
	d.set_pose("hurt", {"crouch": 12, "lean": -10})
	var low := d.position + Vector2(dir * 6, -5)
	a.set_pose("slash", {"aim": _fig_pt(a, low), "reach": 1.0, "fire": 1.0})
	for r in [3.0, 14.0]:
		fx.append({"type": "kiring", "p": d.position + Vector2(0, -6), "r": r, "life": 1.0, "age": 0.0})
	for s in [-1, 0, 1]:
		_dust(d.position + Vector2(s * 14, 0))
	for i in 26:
		fx.append({"type": "spark", "p": d.position + Vector2(rng.randf_range(-12, 12), -4), "v": Vector2(rng.randf_range(-140, 140), -rng.randf_range(40, 190)),
			"col": FLAME_COL if i % 3 > 0 else Color(0.5, 0.36, 0.22), "life": 1.0, "age": 0.0})
	for i in 24:
		if i % 3 == 0:
			_meteor_trail(low, 2)
		await wait(1)
	# hauled home along the ground
	for i in 8:
		a.set_pose("ready", {"whirl": 0.0, "aim": _fig_pt(a, low), "reach": 1.0 - (i + 1) / 9.0, "arm": 35 + i * 12})
		await wait(1)
	await _crit_done(a, d)


## One shot of the meteor hammer off a bend of the body: out to the foe, and
## back to the hand.
func _bent_shot(a: Fighter, d: Fighter, pn: String, ex: Dictionary, bend: Vector2, lean: float) -> void:
	var p := ex.duplicate()
	p["bend"] = bend
	p["whirl"] = 0.0
	for i in 3:
		p["aim"] = _aim_pt(a, d)
		p["reach"] = float(i + 1) / 3.0
		a.set_pose(pn, p)
		await wait(1)
	_streak_fx(d.position + Vector2(-a.facing * 10, -20), 20.0)
	_light_hit(a, d)
	d.set_pose("hurt", {"lean": lean})
	await wait(3)
	for i in 3:
		p["reach"] = 1.0 - float(i + 1) / 3.0
		a.set_pose(pn, p)
		await wait(1)


## Meteor hammer close critical: the cord runs round the body and the ball
## shoots out from wherever it is turned: off the elbow, off the knee, off the
## heel, off the back of the neck. Then it coils about the foe, and the other
## ball comes over the top.
func anim_coiling_dragon(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var dx := d.position.x
	await _crit_charge(a)
	d.reacting = true
	var shots := [
		["ready", {"arm": -70, "lean": 6}, Vector2(6, -22), -10.0],
		["crit_ready", {"kick": 0.5, "kang": 10.0, "arm": -60, "lean": -8}, Vector2(8, -12), -18.0],
		["crit_ready", {"kick": 1.0, "kang": -8.0, "arm": -100, "lean": -22}, Vector2(12, -13), -24.0],
		["through", {"arm": 150, "lean": 34}, Vector2(4, -20), -12.0]]
	for k in shots.size():
		# a full turn between shots, the cord whirling round
		for i in 8:
			a.facing = -dir if i in [2, 3, 4, 5] else dir
			a.set_pose("ready", {"whirl": 1.0, "arm": -50, "stance": 4, "hair": 6})
			if i == 2:
				sfx("swing", 0.9 + k * 0.12)
			await wait(1)
		a.facing = dir
		var s: Array = shots[k]
		await _bent_shot(a, d, s[0], s[1], s[2], s[3])
	# round and round the foe
	sfx("throw")
	var mid := d.position + Vector2(0, -30 if d.mounted else -19)
	for i in 22:
		var f := float(i + 1) / 22.0
		var ang := f * TAU * 2.5
		var r := lerpf(26.0, 9.0, f)
		a.set_pose("thrust", {"aim": _fig_pt(a, mid + Vector2(-cos(ang) * r * dir, sin(ang) * r * 0.35 + lerpf(-8.0, 6.0, f))), "reach": 1.0, "fire": f})
		if i % 7 == 6:
			_light_hit(a, d)
			d.set_pose("hurt", {"lean": 8})
		await wait(1)
	var hold := _fig_pt(a, mid + Vector2(dir * 4, 2))
	a.set_pose("ready", {"whirl": 0.0, "aim": hold, "reach": 1.0, "fire": 1.0, "lean": -14, "arm": 160})
	a.glint = 1.0
	await wait(12)
	# hauled in, off balance
	for i in 6:
		d.position.x = dx - dir * 2.0 * (i + 1)
		d.set_pose("hurt", {"lean": 28})
		a.set_pose("ready", {"whirl": 0.0, "aim": _fig_pt(a, d.position + Vector2(dir * 4, mid.y - GROUND)), "reach": 1.0, "fire": 1.0, "lean": -20, "arm": 170})
		await wait(1)
	a.trail = true
	for i in 10:
		var f := float(i + 1) / 10.0
		a.position.y = GROUND - sin(f * PI) * 26.0
		a.set_pose("jump" if f < 0.6 else "plunge", {"whirl": 1.1, "twin": true, "fire": 1.0} if f < 0.6 else {"fling": 1.0, "fire": 1.0, "echo": 2})
		_meteor_trail(_whip_tip(a), 1)
		await wait(1)
	a.trail = false
	a.position.y = GROUND
	a.set_pose("slash", {"aim": _aim_pt(a, d) + Vector2(0, 6), "reach": 1.0, "fire": 1.0, "echo": 2})
	_arc(a, -120, 70, 30, FLAME_COL)
	impact(a, d, true)
	d.reacting = true
	shake = 9.0
	_dust(a.position)
	_dust(d.position)
	_meteor_trail(d.position + Vector2(0, -16), 14)
	fx.append({"type": "kiring", "p": d.position + Vector2(0, -12), "r": 4.0, "life": 1.0, "age": 0.0})
	for i in 8:
		d.position.x = lerpf(dx - dir * 12.0, dx, float(i + 1) / 8.0)
		d.set_pose("hurt", {"lean": -36})
		await wait(1)
	d.position.x = dx
	await wait(20)
	await _crit_done(a, d)


## Nun far critical: she kneels to pray and a great rose window lights up in the
## dark above her. She opens her arms, it breaks, and every pane of it is a
## dagger of coloured light.
func anim_rose_window(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("idle", {"pray": true, "crouch": 5, "lean": 12, "stance": 6})
	await _tween_dim(0.8, 8)
	var c := Vector2(clampf(a.position.x + dir * 26.0, 50.0, W - 50.0), 60.0)
	var win := {"type": "rosewindow", "p": c, "r": 34.0, "grow": 0.0, "crack": 0.0, "life": 1.0, "age": 0.0}
	fx.append(win)
	sfx("song", 0.9)
	for i in 50:
		win["grow"] = minf(1.0, (i + 1) / 40.0)
		if i % 5 == 0:
			_holy_sparks(a.position + Vector2(0, -18), 1)
		await wait(1)
	_callout("GRANT ME STRENGTH.", a.position + Vector2(0, -43), Color(1.0, 0.95, 0.65))
	await wait(26)
	a.set_pose("crit_ready", {"spread": true, "arm": -35, "sword": -35})
	a.glint = 1.0
	for i in 10:
		win["crack"] = float(i + 1) / 10.0
		await wait(1)
	win["life"] = 0.0
	flash = 0.9
	shake = 4.0
	sfx("ward", 1.5)
	sfx("shine", 1.4)
	# the panes hang where they broke, then turn their points on the foe
	var to := d.position + Vector2(-dir * 2, -32 if d.mounted else -20)
	var panes := []
	var n := 14
	for i in n:
		var ang := TAU * i / n + 0.2
		var r := 17.0 if i % 2 == 0 else 30.0
		var q := c + Vector2.from_angle(ang) * r
		var s := {"type": "pane", "p": q, "ang": ang, "a0": ang, "from": q, "len": 15.0, "col": GLASS_COLS[i % GLASS_COLS.size()], "life": 1.0, "age": 0.0}
		fx.append(s)
		panes.append(s)
	for i in 18:
		var f := smoothstep(0.0, 1.0, (i + 1) / 18.0)
		for s in panes:
			s["p"] = Vector2(s["from"]) + Vector2.from_angle(s["a0"]) * 5.0 * f
			s["ang"] = lerp_angle(s["a0"], (to - Vector2(s["p"])).angle(), f)
		await wait(1)
	for s in panes:
		s["from"] = s["p"]
	await wait(6)
	d.reacting = true
	a.set_pose("thrust", {"lean": 12, "stance": 8})
	sfx("throw")
	# away they go, one after another; the last strikes home
	var fly := 7
	var gap := 3
	for k in (n - 1) * gap + fly:
		for i in n:
			var s: Dictionary = panes[i]
			var f := float(k + 1 - i * gap) / fly
			if f <= 0.0 or s["life"] <= 0.0:
				continue
			s["p"] = Vector2(s["from"]).lerp(to + Vector2(0, (i * 5) % 14 - 7), minf(1.0, f))
			if f >= 1.0:
				s["life"] = 0.0
				for j in 4:
					fx.append({"type": "spark", "p": s["p"], "v": Vector2(dir * rng.randf_range(-40, 120), rng.randf_range(-90, 60)), "col": s["col"], "life": 1.0, "age": 0.0})
				if i < n - 1:
					if i % 2 == 0:
						_light_hit(a, d)
					d.set_pose("hurt", {"lean": -10 - (i % 3) * 8})
		await wait(1)
	impact(a, d, true)
	d.reacting = true
	fx.append({"type": "holycross", "p": d.position + Vector2(0, -20), "life": 1.0, "age": 0.0})
	_holy_sparks(d.position + Vector2(0, -20), 16)
	d.set_pose("hurt", {"lean": -34})
	await wait(12)
	a.set_pose("idle", {"pray": true})
	await wait(22)
	await _crit_done(a, d)


## A church bell somewhere out of sight.
func _toll(a: Fighter, k: int) -> void:
	sfx("block", 0.42, 2.0)
	fx.append({"type": "soundring", "p": Vector2(W * 0.5, 22), "r": 6.0, "sp": 90.0, "v": Vector2.ZERO, "dir": 0,
		"col": Color(1.0, 0.92, 0.6), "life": 1.0, "age": 0.0})
	if k == 0:
		_callout("VESPERS.", a.position + Vector2(0, -56), Color(1.0, 0.95, 0.65))


## Nun close critical: the evening bell. She prays; at each stroke she is
## suddenly on the other side of the foe, and a cross of light is cut where she
## passed. At the last she is back on her knees with her daggers put away, and
## says amen.
func anim_vespers(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var x0 := a.position.x
	var far := clampf(d.position.x + dir * absf(d.position.x - x0), 20.0, W - 20.0)
	if absf(far - d.position.x) < 14.0:
		far = d.position.x + dir * 14.0
	await _crit_charge(a)
	a.set_pose("idle", {"pray": true})
	_toll(a, 0)
	await _tween_dim(0.85, 10)
	await wait(22)
	d.reacting = true
	var h := 14.0 if d.mounted else 0.0
	var cuts := [Vector2(-10, -14 - h), Vector2(10, -25 - h), Vector2(9, -12 - h), Vector2(-8, -26 - h)]
	for k in 4:
		var s0 := x0 if k % 2 == 0 else far
		var s1 := far if k % 2 == 0 else x0
		_toll(a, k + 1)
		a.trail = true
		for i in 4:
			a.position.x = lerpf(s0, s1, float(i + 1) / 4.0)
			a.set_pose("through", {"echo": 2})
			await wait(1)
		a.trail = false
		var q: Vector2 = d.position + cuts[k]
		fx.append({"type": "streak", "p": Vector2((s0 + s1) * 0.5, q.y), "len": 44.0, "life": 1.0, "age": 0.0})
		fx.append({"type": "holycross", "p": q + Vector2(0, 2), "life": 1.4, "age": 0.0})
		_light_hit(a, d)
		_holy_sparks(q, 6)
		d.set_pose("hurt", {"lean": -14 if k % 2 == 0 else 14})
		await wait(3)
		a.facing = -a.facing
		a.set_pose("ready" if k < 3 else "crouch_low")
		await wait(maxi(6, 15 - k * 3))
	a.facing = -dir  # her back to the foe
	a.set_pose("idle", {"pray": true, "crouch": 6, "lean": 14, "stance": 7})
	await wait(22)
	_callout("AMEN.", a.position + Vector2(0, -50), Color(1.0, 0.95, 0.65))
	await wait(14)
	fx.append({"type": "holycross", "p": d.position + Vector2(0, -19 - h), "life": 1.3, "age": 0.0})
	for v in cuts:
		_holy_sparks(d.position + v, 8)
	fx.append({"type": "kiring", "p": d.position + Vector2(0, -18 - h), "r": 4.0, "life": 1.0, "age": 0.0})
	sfx("shine")
	impact(a, d, true)
	d.reacting = true
	flash = 0.9
	d.set_pose("hurt", {"lean": -32})
	await wait(30)
	a.facing = dir
	await _crit_done(a, d)


## Hooves at a gallop: one frame of the horse's dust.
func _hoof_dust(a: Fighter, k: int) -> void:
	if k % 3 == 0:
		_dust(a.position - Vector2(a.facing * 12, 0))
		if k % 6 == 0:
			sfx("thud", 1.5, -10.0)


## Plains rider far critical: at full gallop the rider drops down the far side
## of the horse. The foe swings at an empty saddle, the lance takes them from
## under the pony's neck, and horse and rider are gone off the field; then back
## they come, the rider upright again and the lance level.
func anim_over_the_flank(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var x0 := a.position.x
	await _crit_charge(a)
	await _rear(a, 8, 8)
	var out := W + 44.0 if dir > 0 else -44.0
	var k := 0
	var struck := false
	var dropped := false
	while (out - a.position.x) * dir > 0.5:
		a.position.x = move_toward(a.position.x, out, 5.0)
		var left := (d.position.x - a.position.x) * dir
		if k < 5:
			a.set_pose("ready", {"gallop": true})
		else:
			a.set_pose("ready", {"gallop": true, "flank": true})
			if not dropped:
				dropped = true
				sfx("whoosh", 1.2, 4.0)
				_feathers(a.position + Vector2(0, -44), 3, Color(0.96, 0.94, 0.9))
		if left < 62.0 and left > 34.0:
			# the foe's swing goes over the empty saddle
			d.reacting = true
			d.set_pose("windup" if left > 50.0 else "slash")
		if not struck and left <= 34.0:
			struck = true
			_streak_fx(d.position + Vector2(-dir * 6, -22), 34.0)
			_light_hit(a, d)
			d.set_pose("hurt", {"lean": -24})
		_hoof_dust(a, k)
		k += 1
		await wait(1)
	await wait(16)
	# the foe turns, and here they come
	d.facing = dir
	d.set_pose("hurt", {"lean": -4})
	a.facing = -dir
	a.trail = true
	struck = false
	while (a.position.x - x0) * dir > 0.5:
		a.position.x = move_toward(a.position.x, x0, 7.0)
		var left := (a.position.x - d.position.x) * dir
		a.set_pose("thrust" if left < 70.0 and left > -30.0 else "ready", {"gallop": true, "echo": 1 if left < 70.0 else 0})
		if not struck and left <= 40.0:
			struck = true
			_streak_fx(d.position + Vector2(0, -24), 60.0)
			impact(a, d, true)
			d.reacting = true
			d.set_pose("hurt", {"lean": -36})
			shake = 7.0
			_feathers(d.position + Vector2(0, -28), 6, Color(0.96, 0.94, 0.9))
			# the blow hangs for a breath
			await wait(5)
		_hoof_dust(a, k)
		k += 1
		await wait(1)
	a.trail = false
	a.position.x = x0
	a.set_pose("ready")
	await wait(6)
	a.facing = dir
	await _rear(a, 6, 8)
	d.facing = -dir
	await _crit_done(a, d)


## Plains rider close critical: round and round the foe at the gallop, behind
## and before, a jab at every turn and the dust climbing until there is nothing
## else to see; and out of the dust, the lance.
func anim_ride_the_circle(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var x0 := a.position.x
	var r := absf(d.position.x - x0)
	var dfc := d.facing
	await _crit_charge(a)
	d.reacting = true
	var ang := 0.0
	var speed := 0.07
	var turns := 3.0
	var k := 0
	var jab := 0
	var hold := 0
	while ang < TAU * turns:
		speed = minf(0.2, speed + 0.0016)
		ang = minf(TAU * turns, ang + speed)
		var depth := sin(ang)  # > 0 in front of the foe, < 0 behind
		a.position = Vector2(d.position.x - dir * cos(ang) * r, GROUND + depth * 9.0)
		a.ground_y = a.position.y
		a.size = 1.0 + depth * 0.07
		a.facing = dir if depth >= 0.0 else -dir
		d.z_index = 0 if depth >= 0.0 else 1
		if depth < 0.0:
			a.z_index = 0
		else:
			a.z_index = 1
		if int(ang / PI + 0.5) > jab:
			# passing across the foe: a jab
			jab += 1
			hold = 8
			_light_hit(a, d)
			d.set_pose("hurt", {"lean": -16 if jab % 2 == 0 else 14})
			d.facing = dfc if jab % 2 == 1 else -dfc
		hold -= 1
		a.set_pose("slash" if hold > 0 else "ready", {"gallop": true, "echo": 1 if hold > 0 else 0})
		_hoof_dust(a, k)
		if k % 2 == 0:
			var pa := rng.randf() * TAU
			fx.append({"type": "puff", "p": d.position + Vector2(cos(pa) * r * 0.9, sin(pa) * 8.0 - rng.randf_range(0.0, 10.0 + ang * 1.4)),
				"v": Vector2(rng.randf_range(-12, 12), -rng.randf_range(4, 20)), "r": rng.randf_range(4.0, 8.0), "col": Color(0.78, 0.66, 0.48), "life": 0.8, "age": 0.0})
		k += 1
		await wait(1)
	a.z_index = 0
	d.z_index = 0
	a.size = 1.0
	a.ground_y = GROUND
	a.position = Vector2(x0, GROUND)
	a.facing = dir
	d.facing = dfc
	await _rear(a, 8, 12)
	a.glint = 1.0
	a.set_pose("thrust_wind")
	await wait(5)
	a.set_pose("thrust", {"echo": 2})
	_streak_fx(a.position + Vector2(dir * 34, -30), 60.0)
	impact(a, d, true)
	d.reacting = true
	d.set_pose("hurt", {"lean": -36})
	shake = 7.0
	_feathers(d.position + Vector2(0, -28), 6, Color(0.96, 0.94, 0.9))
	for i in 12:
		fx.append({"type": "spark", "p": d.position + Vector2(0, -22), "v": Vector2(dir * rng.randf_range(40, 190), rng.randf_range(-80, 50)),
			"col": Color(1.0, 0.85, 0.55), "life": 1.0, "age": 0.0})
	await wait(26)
	await _crit_done(a, d)


# ---- the goblin spider rider, the skeleton pirate, the chirurgion, the wuxia ----


const GHOST_COL := Color(0.45, 1.0, 0.7)
const QI_COL := Color(0.65, 0.88, 1.0)
const GOB_COL := Color(0.8, 1.0, 0.45)
const SURGEON_COL := Color(0.85, 1.0, 0.95)


## A foe's extra height on horseback, or of a big beast, for aiming at.
func _tall(d: Fighter) -> float:
	return 14.0 if d.mounted or d.bear or d.dragon or d.elephant or d.trex or d.flower else 0.0


## A leap along the ground to x, "high" px up at the middle.
func _spring_to(a: Fighter, x: float, high: float, frames: int) -> void:
	var xs := a.position.x
	if absf(x - xs) < 2.0:
		return
	a.set_pose("jump")
	for i in frames:
		var f := float(i + 1) / frames
		a.position = Vector2(lerpf(xs, x, f), GROUND - sin(f * PI) * high)
		await wait(1)
	a.position = Vector2(x, GROUND)
	_dust(a.position)
	a.set_pose("ready")


## Spider rider far critical: the spider shoots a line of silk at the sky and
## away they go on the end of it, down and through the foe and up the other
## side, and back again, the goblin whooping; the third time they let go.
func anim_web_swing(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var x0 := a.position.x
	await _crit_charge(a)
	for i in 10:
		a.set_pose("ready", {"dip": 0.8, "spin": float(i + 1) / 10.0})
		await wait(1)
	var up := Vector2(d.position.x, -64.0)
	var line := {"type": "webline", "a": a.position + Vector2(-dir * 10, -40), "b": a.position + Vector2(-dir * 10, -40), "sag": 0.0, "life": 1.0, "age": 0.0}
	fx.append(line)
	sfx("throw")
	for i in 8:
		line["b"] = Vector2(line["a"]).lerp(up, float(i + 1) / 8.0)
		await wait(1)
	_callout("HANG ON!", a.position + Vector2(0, -70), GOB_COL)
	await wait(14)
	# a pendulum hung over the foe's head
	var r := GROUND - 10.0 - up.y
	var phi0 := asin(clampf((x0 - up.x) / r, -0.6, 0.6))
	if absf(phi0) < 0.3:
		phi0 = -dir * 0.3
	var p0 := up + Vector2(sin(phi0), cos(phi0)) * r
	var p1 := a.position
	a.set_pose("jump")
	for i in 8:
		a.position = p1.lerp(p0, float(i + 1) / 8.0)
		line["a"] = a.position + Vector2(0, -30)
		await wait(1)
	d.reacting = true
	a.trail = true
	var ph := 0.0
	var prev := phi0
	var k := 0
	while true:
		ph += 0.08
		var phi := phi0 * cos(ph)
		var gap := absf(sin(phi)) * r
		a.position = up + Vector2(sin(phi), cos(phi)) * r
		a.facing = 1 if -phi0 * sin(ph) > 0.0 else -1
		a.set_pose("thrust" if gap < 44.0 else "ready", {"rot": -rad_to_deg(phi) * a.facing, "rise": 0.35, "hair": 6})
		line["a"] = a.position + Vector2(-sin(phi), -cos(phi)) * 30.0
		if signf(phi) != signf(prev) and k < 2:
			_light_hit(a, d)
			_streak_fx(d.position + Vector2(0, -24), 44.0)
			d.set_pose("hurt", {"lean": -24 if a.facing == dir else 20})
			sfx("swing", 0.8 + k * 0.2)
			if k == 0:
				_callout("WHEEEE!", d.position + Vector2(dir * 8, -78), GOB_COL)
			k += 1
		prev = phi
		if ph > TAU and gap <= _reach(a, d) + 6.0:
			break
		await wait(1)
	# let go
	line["life"] = 0.0
	a.facing = dir
	var pa := a.position
	var pb := Vector2(d.position.x - dir * _reach(a, d), GROUND)
	for i in 4:
		a.position = pa.lerp(pb, (i + 1) / 4.0)
		a.set_pose("thrust", {"rise": 0.5, "echo": 1})
		await wait(1)
	a.trail = false
	_streak_fx(d.position + Vector2(-dir * 8, -24), 50.0)
	_bite_fx(d)
	_venom(d.position + Vector2(0, -22), 14)
	impact(a, d, true)
	d.reacting = true
	shake = 8.0
	_dust(a.position)
	_dust(d.position)
	d.set_pose("hurt", {"lean": -34})
	await wait(24)
	await _spring_to(a, x0, 18.0, 12)
	await _crit_done(a, d)


## Spider rider close critical: a faceful of web to hold them, spear and fangs
## by turns; then the spider bucks, the goblin goes up out of the saddle and
## comes down on the foe point first, and bounces back into it.
func anim_hop_and_stab(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	_callout("HOLD 'EM STILL!", a.position + Vector2(0, -72), GOB_COL)
	for i in 8:
		a.set_pose("ready", {"dip": 0.7, "spin": float(i + 1) / 8.0})
		await wait(1)
	await wait(8)
	var mid := d.position + Vector2(0, -20 - _tall(d) * 0.6)
	var web := {"type": "web", "p": mid, "r": 3.0, "life": 1.0, "age": 0.0}
	fx.append(web)
	sfx("throw", 1.3)
	d.reacting = true
	_light_hit(a, d)
	d.set_pose("hurt", {"lean": -12})
	for i in 6:
		web["r"] = 3.0 + (i + 1) * 2.4
		await wait(1)
	await wait(6)
	for k in 4:
		if k % 2 == 0:
			a.set_pose("thrust_wind")
			await wait(4)
			a.set_pose("thrust", {"echo": 1})
			_streak_fx(mid + Vector2(-dir * 8, -4), 24.0)
		else:
			a.set_pose("windup", {"maw": 1.0, "rise": 0.3})
			await wait(4)
			a.set_pose("ready", {"maw": 1.0, "lunge": 8})
			_bite_fx(d)
			_venom(mid, 6)
		_light_hit(a, d)
		d.set_pose("hurt", {"lean": -8 - k * 5})
		await wait(6)
	# up he goes
	a.set_pose("crouch_low", {"dip": 1.0})
	await wait(9)
	sfx("swing", 1.4)
	_callout("UPSY DAISY!", a.position + Vector2(0, -84), GOB_COL)
	var to := _fig_pt(a, d.position + Vector2(-dir * 7, -36 - _tall(d))) - Vector2(3, -29)
	for i in 26:
		var f := float(i + 1) / 26.0
		var hop := Vector2(to.x * f, to.y * f - sin(f * PI) * 46.0)
		if f < 0.6:
			a.set_pose("jump", {"hop": hop, "rise": 0.7 * (1.0 - f), "lean": -360.0 * f / 0.6})
		else:
			a.set_pose("plunge", {"hop": hop, "rise": 0.0, "arm": 40, "sword": 72, "lean": 20, "echo": 1})
		await wait(1)
	a.set_pose("slash", {"hop": to + Vector2(0, 2), "arm": 60, "sword": 74, "lean": 26, "maw": 1.0, "lunge": 7, "rise": 0.0})
	web["life"] = 0.0
	for i in 12:
		fx.append({"type": "spark", "p": mid, "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(50, 130), "col": SILK_COL, "life": 1.0, "age": 0.0})
	_bite_fx(d)
	_venom(mid, 16)
	impact(a, d, true)
	d.reacting = true
	shake = 8.0
	d.set_pose("hurt", {"lean": -26, "crouch": 8})
	await wait(22)
	for i in 16:
		var f := 1.0 - float(i + 1) / 16.0
		a.set_pose("jump", {"hop": Vector2(to.x * f, to.y * f - sin(f * PI) * 30.0), "rise": 0.0, "lean": 360.0 * f})
		await wait(1)
	a.set_pose("ready", {"dip": 0.9})
	sfx("thud", 1.4, -6.0)
	await wait(8)
	await _crit_done(a, d)


## A shot of the skeleton pirate's that goes where the barrel points, and not
## where it ought to.
func _wild_shot(a: Fighter, to: Vector2) -> void:
	var mz := _whip_tip(a)
	sfx("gun", 1.1, -2.0)
	flash = maxf(flash, 0.3)
	shake = maxf(shake, 1.5)
	fx.append({"type": "tracer", "a": mz, "b": to, "life": 1.0, "age": 0.0})
	for i in 3:
		fx.append({"type": "puff", "p": mz, "v": Vector2(a.facing * rng.randf_range(4, 18), -rng.randf_range(4, 14)), "r": 2.4, "col": Color(0.85, 0.85, 0.85), "life": 0.8, "age": 0.0})


## Skeleton pirate far critical: one shot in the air, and something answers.
## His old ship comes up out of the mist behind him, gun ports open, and he
## drops his arm.
func anim_ghost_broadside(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	a.set_pose("ready", {"arm": -82, "sword": -88, "jaw": 1.0, "lean": -6})
	_callout("TO ME YE DOGS!", a.position + Vector2(0, -66), GHOST_COL)
	await wait(20)
	_wild_shot(a, Vector2(a.position.x + dir * 8, -10))
	await _tween_dim(0.82, 14)
	var cx := clampf(a.position.x + dir * 34.0, 70.0, W - 70.0)
	var ship := {"type": "ghostship", "p": Vector2(cx - dir * 46.0, 104.0), "dir": dir, "a": 0.0, "life": 1.0, "age": 0.0}
	fx.append(ship)
	sfx("fenrir", 0.7)
	sfx("song", 0.5, -4.0)
	for i in 64:
		var f := smoothstep(0.0, 1.0, (i + 1) / 64.0)
		ship["a"] = f
		ship["p"] = Vector2(cx - dir * 46.0 * (1.0 - f), 104.0)
		if i % 4 == 0:
			_embers(Vector2(cx + rng.randf_range(-50, 50), 108), 1, 6.0, GHOST_COL)
		if i == 30:
			a.set_pose("ready", {"arm": -70, "sword": -75})
			d.set_pose("ready", {"lean": -16})
		await wait(1)
	a.set_pose("windup", {"jaw": 1.0})
	await wait(10)
	a.set_pose("aim", {"both": false, "jaw": 1.0})
	a.glint = 1.0
	_callout("FIRE!", a.position + Vector2(dir * 10, -56), Color(1, 0.85, 0.5))
	await wait(6)
	d.reacting = true
	var mid := d.position + Vector2(0, -18 - _tall(d) * 0.7)
	var balls := []
	for k in 6 * 4 + 12:
		if k % 6 == 0 and k < 30:
			var i := k / 6
			var port := Vector2(ship["p"]) + Vector2((24.0 - i * 12.5) * dir, -6.0)
			sfx("boom", 1.3 + i * 0.05, -4.0)
			shake = maxf(shake, 3.0)
			for j in 3:
				fx.append({"type": "puff", "p": port + Vector2(dir * 4, 0), "v": Vector2(dir * rng.randf_range(10, 40), rng.randf_range(-14, 6)), "r": 3.0, "col": Color(0.7, 1.0, 0.85), "life": 0.8, "age": 0.0})
			var b := {"type": "ghostball", "p": port, "v": Vector2.ZERO, "from": port, "to": mid + Vector2((i * 7) % 12 - 6, (i * 11) % 18 - 9), "k": 0, "n": i, "life": 1.0, "age": 0.0}
			fx.append(b)
			balls.append(b)
		for b in balls:
			if b["life"] <= 0.0:
				continue
			b["k"] += 1
			var f: float = b["k"] / 11.0
			var q := Vector2(b["from"]).lerp(b["to"], f) - Vector2(0, sin(f * PI) * 14.0)
			b["v"] = q - Vector2(b["p"])
			b["p"] = q
			if f >= 1.0:
				b["life"] = 0.0
				for j in 8:
					fx.append({"type": "spark", "p": q, "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(40, 150), "col": GHOST_COL if j % 2 == 0 else Color(1, 0.85, 0.5), "life": 1.0, "age": 0.0})
				fx.append({"type": "kiring", "p": q, "r": 3.0, "life": 0.8, "age": 0.0})
				if int(b["n"]) < 4:
					_light_hit(a, d)
					d.set_pose("hurt", {"lean": -10 - (int(b["n"]) % 2) * 16})
				else:
					impact(a, d, true)
					d.reacting = true
					sfx("boom")
					flash = 0.9
					shake = 11.0
					d.set_pose("hurt", {"lean": -36, "crouch": 6})
					_dust(d.position)
					_embers(mid, 16, 12.0, GHOST_COL)
		await wait(1)
	a.set_pose("ready", {"arm": -100, "sword": -80, "jaw": 1.0})
	for i in 34:
		ship["a"] = 1.0 - float(i + 1) / 34.0
		ship["p"] += Vector2(dir * 0.4, 0)
		await wait(1)
	ship["life"] = 0.0
	d.reacting = false
	d.set_pose("hurt")
	a.set_pose("ready")
	a.stance = "neutral"


## Skeleton pirate close critical: he takes off his own head and throws it. It
## fastens its teeth in the foe and shouts directions, while the rest of him,
## which cannot see a thing, does its best with the pistol.
func anim_left_a_bit(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	a.set_pose("ready", {"arm": -60, "sword": -90, "jaw": 1.0, "lean": 0})
	_callout("LEND ME YER HEAD.", a.position + Vector2(0, -66), GHOST_COL)
	await wait(34)
	var neck := a.position + Vector2(dir * 2, -31)
	var skull := {"type": "pirateskull", "p": neck, "dir": dir, "rot": 0.0, "jaw": 0.0, "pal": a.pal, "life": 1.0, "age": 0.0}
	fx.append(skull)
	a.set_pose("windup", {"nohead": true})
	sfx("click", 0.8)
	for i in 8:
		skull["p"] = neck.lerp(a.position + Vector2(-dir * 10, -42), float(i + 1) / 8.0)
		await wait(1)
	a.set_pose("slash", {"nohead": true})
	sfx("throw")
	var from: Vector2 = skull["p"]
	var bite := d.position + Vector2(-dir * 7, -37 - _tall(d) * 1.2)
	for i in 18:
		var f := float(i + 1) / 18.0
		skull["p"] = from.lerp(bite, f) - Vector2(0, sin(f * PI) * 26.0)
		skull["rot"] = TAU * f * dir
		skull["jaw"] = f
		await wait(1)
	skull["rot"] = 0.0
	skull["jaw"] = 0.0
	d.reacting = true
	_light_hit(a, d)
	_bite_fx(d)
	_callout("CHOMP!", bite + Vector2(dir * 10, -20), Color(1, 0.85, 0.5))
	# two shots that go wide, the head calling the corrections
	var shots := [["DOWN A BIT!", -42.0, Vector2(d.position.x - dir * 10, -8)], ["UP! UP!", 38.0, Vector2(lerpf(a.position.x, d.position.x, 0.6), GROUND)]]
	for s in shots:
		var aim: float = s[1]
		for i in 20:
			d.set_pose("hurt", {"lean": 10.0 + sin(i * 1.1) * 12.0})
			skull["p"] = bite + Vector2(sin(i * 1.1) * 3.0, 0)
			skull["jaw"] = 0.0
			var gr := aim * 0.6 + sin(i * 0.7) * 24.0
			a.set_pose("aim", {"both": false, "nohead": true, "arm": gr, "sword": gr})
			await wait(1)
		a.set_pose("aim", {"both": false, "nohead": true, "arm": aim, "sword": aim})
		await wait(5)
		_wild_shot(a, s[2])
		if aim < 0.0:
			# somebody up there was minding their own business
			_feathers(Vector2(d.position.x - dir * 10, 12), 6, Color(0.96, 0.96, 0.98))
		else:
			_dust(s[2])
		await wait(8)
		_callout(s[0], bite + Vector2(0, -24), GHOST_COL)
		for i in 26:
			skull["jaw"] = absf(sin(i * 0.6))
			d.set_pose("hurt", {"lean": 10.0 + sin(i * 1.1) * 8.0})
			skull["p"] = bite + Vector2(sin(i * 1.1) * 2.0, 0)
			await wait(1)
	a.set_pose("aim", {"both": false, "nohead": true})
	await wait(8)
	_callout("THERE!", bite + Vector2(0, -24), Color(1, 0.85, 0.5))
	skull["jaw"] = 1.0
	a.glint = 1.0
	await wait(14)
	_bang(a, d, false, true)
	flash = 0.9
	impact(a, d, true)
	d.reacting = true
	shake = 8.0
	d.set_pose("hurt", {"lean": -34})
	# the jolt sends the head home
	from = skull["p"]
	for i in 24:
		var f := float(i + 1) / 24.0
		skull["p"] = from.lerp(a.position + Vector2(dir * 2, -31), f) - Vector2(0, sin(f * PI) * 44.0)
		skull["rot"] = -TAU * 2.0 * f * dir
		if i == 12:
			a.set_pose("ready", {"nohead": true, "arm": -50, "sword": -90})
		await wait(1)
	skull["life"] = 0.0
	a.set_pose("ready", {"crouch": 5})
	sfx("click", 0.7, 4.0)
	a.glint = 1.0
	await wait(14)
	d.reacting = false
	d.set_pose("hurt")
	a.set_pose("ready")
	a.stance = "neutral"


## Chirurgion far critical: a needle on a red thread, thrown across the field;
## it goes in and out of the foe like a hem, and then he pulls.
func anim_sutures(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready", {"tool": "needle", "arm": -50, "sword": -90, "lean": 0})
	a.glint = 1.0
	_callout("THIS MAY STING.", a.position + Vector2(0, -60), SURGEON_COL)
	await wait(30)
	a.set_pose("windup", {"tool": "needle"})
	await wait(8)
	a.set_pose("slash", {"noweapon": true, "arm": 5})
	sfx("throw", 1.4)
	var hand := a.position + Vector2(dir * 16, -20)
	var pts: Array = [hand, hand]
	var th := {"type": "thread", "pts": pts, "life": 1.0, "age": 0.0}
	var nd := {"type": "needle", "p": hand, "ang": 0.0, "life": 1.0, "age": 0.0}
	fx.append(th)
	fx.append(nd)
	d.reacting = true
	var sc := 1.0 + _tall(d) / 40.0
	var wide := 10.0 + d.front_pad * 0.6
	for k in 8:
		var q := d.position + Vector2((-wide if k % 2 == 0 else wide) * dir, (-7.0 - k * 3.6) * sc)
		var p0: Vector2 = nd["p"]
		var n := 10 if k == 0 else 5
		nd["ang"] = (q - p0).angle()
		for i in n:
			nd["p"] = p0.lerp(q, float(i + 1) / n)
			pts[pts.size() - 1] = nd["p"]
			await wait(1)
		pts.append(q)
		if k > 0:
			_light_hit(a, d)
			d.set_pose("hurt", {"lean": -14 if k % 2 == 1 else 14})
			sfx("click", 1.0 + k * 0.08)
	nd["life"] = 0.0
	pts.pop_back()
	await wait(6)
	# and pulls
	a.set_pose("windup", {"noweapon": true, "lean": -22, "arm": 170})
	sfx("charge", 1.6, -4.0)
	var base := pts.duplicate()
	for i in 12:
		var f := float(i + 1) / 12.0
		pts[0] = hand.lerp(a.position + Vector2(-dir * 8, -24), f)
		for j in range(1, pts.size()):
			var bq: Vector2 = base[j]
			pts[j] = Vector2(lerpf(bq.x, d.position.x, f * 0.75), bq.y)
		d.set_pose("hurt", {"lean": -6, "stance": 6.0 * (1.0 - f), "crouch": 3.0 - f * 2.0})
		await wait(1)
	for j in range(1, pts.size()):
		_embers(pts[j], 2, 2.0, Color(1.0, 0.35, 0.4))
	fx.append({"type": "cut", "p": d.position + Vector2(0, -20), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	d.reacting = true
	shake = 7.0
	d.set_pose("hurt", {"lean": -32})
	for i in 10:
		th["life"] = 1.0 - float(i + 1) / 10.0
		await wait(1)
	await wait(10)
	a.set_pose("ready", {"arm": -30, "sword": -70})
	_callout("COME BACK TUESDAY.", a.position + Vector2(0, -60), SURGEON_COL)
	await wait(30)
	await _crit_done(a, d)


## Chirurgion close critical: the lamp comes on. Anaesthetic is a mallet. Then
## he is all elbows over the patient, and the things that come out are not the
## things that ought to be in there.
func anim_open_surgery(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var x0 := a.position.x
	await _crit_charge(a)
	var lamp := {"type": "spotlight", "p": Vector2(d.position.x, GROUND), "on": 0.0, "life": 1.0, "age": 0.0}
	fx.append(lamp)
	sfx("click", 0.7, 4.0)
	for i in 8:
		lamp["on"] = float(i + 1) / 8.0 * 1.6
		await wait(1)
	_callout("ANAESTHETIC.", a.position + Vector2(0, -60), SURGEON_COL)
	a.set_pose("idle", {"tool": "mallet", "arm": -40, "sword": -80})
	await wait(28)
	a.set_pose("windup", {"tool": "mallet"})
	await wait(9)
	a.set_pose("slash", {"tool": "mallet"})
	_arc(a, -110, 60, 22, Color.WHITE)
	d.reacting = true
	_light_hit(a, d)
	sfx("block", 0.7)
	_callout("BONK!", d.position + Vector2(0, -56 - _tall(d)), Color(1, 0.9, 0.3))
	fx.append({"type": "dizzy", "f": d, "dy": -38.0 - _tall(d), "life": 1.0, "age": 0.0})
	for i in 20:
		d.set_pose("hurt", {"lean": sin(i * 0.5) * 14.0, "crouch": 3 + i * 0.25})
		await wait(1)
	d.set_pose("fallen")
	sfx("thud")
	_dust(d.position)
	await wait(12)
	var near := d.position.x - dir * (16.0 + d.front_pad * 0.5)
	for i in 8:
		a.position.x = lerpf(x0, near, float(i + 1) / 8.0)
		a.set_pose("run" if i % 4 < 2 else "run2")
		await wait(1)
	# the operation: what he says, and what turns up
	var out := []
	for step in [["SNIP", "fish"], ["SAW SAW SAW", "goblet"], ["TWIST", "coin"], ["HMM...", "candle"]]:
		if step[0] == "HMM...":
			a.set_pose("idle", {"lean": 34, "crouch": 5})
			_callout("HMM...", a.position + Vector2(0, -58), Color.WHITE)
			for i in 12:
				_fall_items(out)
				await wait(1)
		else:
			_callout(step[0], d.position + Vector2(0, -48), Color.WHITE)
			await _operate(a, d, 16, out)
			_light_hit(a, d)
		out.append(_surgery_item(d, step[1]))
	await _operate(a, d, 10, out)
	a.set_pose("slash", {"lean": 40, "crouch": 7, "arm": 60, "sword": 50, "echo": 2})
	_callout("OOPS.", a.position + Vector2(0, -56), Color(1, 0.6, 0.5))
	impact(a, d, true)
	d.reacting = true
	shake = 8.0
	for i in 14:
		fx.append({"type": "puff", "p": d.position + Vector2(0, -8), "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(20, 70), "r": 4.0, "col": Color(0.92, 0.93, 0.96), "life": 0.9, "age": 0.0})
	for i in 34:
		d.set_pose("fallen" if i < 22 else "hurt", {"crouch": 8})
		_fall_items(out)
		if i == 8:
			a.set_pose("ready", {"lean": 0, "arm": 70, "sword": 80})
		await wait(1)
	_callout("STILL BREATHING.", a.position + Vector2(0, -60), SURGEON_COL)
	for i in 26:
		for o in out:
			o["life"] = 1.0 - float(i + 1) / 26.0
		lamp["on"] = 1.6 * (1.0 - float(i + 1) / 26.0)
		await wait(1)
	lamp["life"] = 0.0
	a.facing = -dir
	for i in 10:
		a.position.x = lerpf(near, x0, float(i + 1) / 10.0)
		a.set_pose("run" if i % 4 < 2 else "run2")
		await wait(1)
	a.position.x = x0
	a.facing = dir
	await _crit_done(a, d)


## The chirurgion hard at it over a foe on the ground, in a cloud of lint.
func _operate(a: Fighter, d: Fighter, frames: int, out: Array) -> void:
	for i in frames:
		var down := (i / 2) % 2 == 1
		a.set_pose("slash" if down else "lowwind", {"lean": 38, "crouch": 7, "arm": 76 if down else 50, "sword": 40, "stance": 8})
		d.set_pose("fallen", {"crouch": 8 if down else 7})
		if i % 4 == 0:
			sfx("handaxe", 1.3, -5.0)
			_sparks(d.position + Vector2(0, -8), a.facing if i % 8 == 0 else -a.facing, 3)
		if i % 2 == 0:
			fx.append({"type": "puff", "p": d.position + Vector2(rng.randf_range(-14, 14), -rng.randf_range(2, 16)), "v": Vector2(rng.randf_range(-20, 20), -rng.randf_range(4, 16)),
				"r": rng.randf_range(3.0, 5.5), "col": Color(0.92, 0.93, 0.96), "life": 0.7, "age": 0.0})
		_fall_items(out)
		await wait(1)


## Something that was inside the patient, on its way up.
func _surgery_item(d: Fighter, kind: String) -> Dictionary:
	sfx("coin", 0.8)
	var e := {"type": "loot", "kind": kind, "p": d.position + Vector2(0, -10), "v": Vector2(rng.randf_range(-1.4, 1.4), -4.2), "spin": 0.0, "rate": 9.0, "life": 1.0, "age": 0.0}
	fx.append(e)
	return e


## One frame of those things falling.
func _fall_items(out: Array) -> void:
	for e in out:
		var v: Vector2 = e["v"]
		var p := Vector2(e["p"]) + v
		v.y += 0.2
		if p.y > GROUND - 3.0:
			p.y = GROUND - 3.0
			v = Vector2.ZERO
			e["rate"] = 0.0
		e["p"] = p
		e["v"] = v


## Wuxia far critical: he throws his sword in the air and steps onto it. Up it
## carries him toward the foe, and behind him, out of nothing, ten thousand
## more open like a fan. He points.
func anim_ten_thousand_swords(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var x0 := a.position.x
	await _crit_charge(a)
	a.set_pose("crit_ready", {"seal": true, "noweapon": true, "arm": -60})
	var sw := {"type": "flysword", "p": a.position + Vector2(dir * 6, -40), "ang": -PI * 0.5, "col": QI_COL, "life": 1.0, "age": 0.0}
	fx.append(sw)
	sfx("throw", 1.3)
	var flat := 0.0 if dir > 0 else PI
	for i in 22:
		var f := float(i + 1) / 22.0
		sw["p"] = a.position + Vector2(dir * 6.0 * (1.0 - f), -40.0 - sin(f * PI) * 34.0 + 43.0 * f)
		sw["ang"] = lerpf(-PI * 0.5, flat + TAU * dir, f)
		if i >= 12:
			a.set_pose("jump", {"noweapon": true, "seal": true})
			a.position.y = GROUND - 8.0 * (i - 11) / 10.0
		await wait(1)
	# away on it, along a rising curve
	var p0 := a.position
	var p2 := Vector2(clampf(d.position.x - dir * 52.0, 34.0, W - 34.0), 84.0)
	var p1 := Vector2(lerpf(p0.x, p2.x, 0.8), p0.y - 4.0)
	a.trail = true
	sfx("wind", 1.2)
	var ride := {"noweapon": true, "seal": true, "arm": -10, "lean": 12, "crouch": 4, "stance": 7, "hair": 7}
	for i in 34:
		var f := smoothstep(0.0, 1.0, (i + 1) / 34.0)
		var q := p0.lerp(p1, f).lerp(p1.lerp(p2, f), f)
		var v := q - a.position
		a.position = q
		a.set_pose("ready", ride)
		sw["p"] = q + Vector2(0, 3)
		if v.length() > 0.2:
			sw["ang"] = lerp_angle(sw["ang"], v.angle(), 0.25)
		if i % 3 == 0:
			fx.append({"type": "puff", "p": q + Vector2(-dir * 10, 4), "v": Vector2(-dir * 12, 2), "r": 3.0, "col": Color(0.9, 0.95, 1.0), "life": 0.7, "age": 0.0})
		await wait(1)
	a.trail = false
	for i in 8:
		sw["ang"] = lerp_angle(sw["ang"], flat, 0.4)
		await wait(1)
	# the fan
	_callout("TEN THOUSAND SWORDS.", a.position + Vector2(0, -72), QI_COL)
	sfx("charge", 1.3)
	var c := a.position + Vector2(0, -18)
	var blades := []
	for ring in 2:
		for i in 9:
			var ang := lerpf(-PI * 1.02, PI * 0.02, i / 8.0)
			var b := {"type": "flysword", "ghost": true, "p": c, "ang": ang, "a0": ang, "rr": 26.0 + ring * 15.0, "s": 0.62, "a": 0.0, "col": QI_COL, "life": 1.0, "age": 0.0}
			fx.append(b)
			blades.append(b)
	a.set_pose("crit_ready", {"noweapon": true, "seal": true, "arm": -78, "hair": 5})
	for i in 28:
		var f := clampf((i + 1) / 20.0, 0.0, 1.0)
		for b in blades:
			b["a"] = f
			b["p"] = c + Vector2.from_angle(b["a0"]) * float(b["rr"]) * f
		sw["p"] = a.position + Vector2(0, 3)
		await wait(1)
	var mid := d.position + Vector2(0, -18 - _tall(d) * 0.7)
	for i in 10:
		for b in blades:
			b["ang"] = lerp_angle(b["a0"], (mid - Vector2(b["p"])).angle(), (i + 1) / 10.0)
		await wait(1)
	ride["arm"] = 30
	a.set_pose("ready", ride)
	d.reacting = true
	for b in blades:
		b["from"] = b["p"]
	var fly := 7
	var gap := 2
	for k in (blades.size() - 1) * gap + fly:
		for i in blades.size():
			var b: Dictionary = blades[(i * 7) % blades.size()]
			var f := float(k + 1 - i * gap) / fly
			if f <= 0.0 or b["life"] <= 0.0:
				continue
			if k == i * gap:
				sfx("knife", 1.3, -5.0)
			b["p"] = Vector2(b["from"]).lerp(mid + Vector2((i * 5) % 13 - 6, (i * 7) % 20 - 10), minf(1.0, f * f))
			if f >= 1.0:
				b["life"] = 0.0
				for j in 3:
					fx.append({"type": "spark", "p": b["p"], "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(40, 120), "col": QI_COL, "life": 1.0, "age": 0.0})
				if i % 3 == 0:
					_light_hit(a, d)
				d.set_pose("hurt", {"lean": -8 - (i % 3) * 9})
		await wait(1)
	# and the last one, with him behind it
	await wait(4)
	sw["life"] = 0.0
	a.set_pose("windup")
	a.glint = 1.0
	await wait(7)
	a.trail = true
	var s0 := a.position
	var s1 := Vector2(d.position.x - dir * _reach(a, d), GROUND)
	for i in 6:
		a.position = s0.lerp(s1, pow((i + 1) / 6.0, 1.5))
		a.set_pose("plunge", {"echo": 2})
		await wait(1)
	a.trail = false
	a.set_pose("slash", {"echo": 2})
	_arc(a, -130, 75, 28, QI_COL)
	fx.append({"type": "kiring", "p": mid, "r": 4.0, "life": 1.0, "age": 0.0})
	impact(a, d, true)
	d.reacting = true
	shake = 8.0
	_dust(a.position)
	d.set_pose("hurt", {"lean": -36})
	await wait(26)
	await _spring_to(a, x0, 34.0, 18)
	await _crit_done(a, d)


## Where the tip of a bamboo stalk is: what he stands on.
func _bamboo_top(b: Dictionary) -> Vector2:
	var bend: float = b["bend"]
	return Vector2(float(b["x"]) + bend, GROUND + 1.0 - float(b["h"]) * float(b["grow"]) + absf(bend) * 0.25)


## Wuxia close critical: bamboo rises all round them, and he is off the ground,
## one foot on a bending tip, then another; each stalk throws him through the
## foe to the next. He comes down behind them, puts his sword away, and only
## then does anything fall.
func anim_bamboo_dance(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var x0 := a.position.x
	var dx := d.position.x
	await _crit_charge(a)
	a.set_pose("idle", {"seal": true, "hair": 3})
	sfx("wind", 0.8)
	var grove := []
	var spots := [-58.0, -38.0, -20.0, 21.0, 37.0, 56.0]
	for i in spots.size():
		var b := {"type": "bamboo", "x": clampf(dx + float(spots[i]), 10.0, W - 10.0), "h": 88.0 + (i * 17) % 26, "grow": 0.0, "bend": 0.0, "cut": 0.0, "ph": i, "life": 1.0, "age": 0.0}
		fx.append(b)
		grove.append(b)
	for i in 34:
		for j in grove.size():
			grove[j]["grow"] = 1.0 - pow(1.0 - clampf((i + 1 - j * 2) / 20.0, 0.0, 1.0), 3.0)
			grove[j]["bend"] = sin(i * 0.15 + j) * 3.0
		await wait(1)
	_feathers(Vector2(dx, 50), 7, Color(0.5, 0.75, 0.35))
	# up to the first
	var order := [1, 4, 0, 5] if dir > 0 else [4, 1, 5, 0]
	var p0 := a.position
	a.set_pose("jump", {"hair": 6})
	sfx("swing", 1.2)
	for i in 14:
		var f := float(i + 1) / 14.0
		a.position = p0.lerp(_bamboo_top(grove[order[0]]), f) - Vector2(0, sin(f * PI) * 14.0)
		await wait(1)
	d.reacting = true
	for k in 4:
		var b: Dictionary = grove[order[k]]
		var side := 1 if dx > float(b["x"]) else -1
		a.facing = side
		# the stalk gives under him, bending back away from the foe
		for i in 14:
			b["bend"] = lerpf(float(b["bend"]), -side * 26.0, 0.28)
			a.position = _bamboo_top(b)
			a.set_pose("crit_ready", {"kick": 0.55, "kang": 60.0, "seal": true, "arm": -30, "sword": -20, "crouch": 2, "hair": 4})
			await wait(1)
		if k == 3:
			break
		# and throws him: a swoop down to the foe and up again
		var s0 := a.position
		var nxt := _bamboo_top(grove[order[k + 1]])
		var low := d.position + Vector2(-side * 10.0, 34.0)  # (the curve only gets halfway to it)
		a.trail = true
		for i in 16:
			var f := float(i + 1) / 16.0
			a.position = s0.lerp(low, f).lerp(low.lerp(nxt, f), f)
			if f > 0.3 and f < 0.65:
				a.set_pose("through", {"echo": 2})
			else:
				a.set_pose("plunge" if f < 0.5 else "jump", {"hair": 7})
			b["bend"] = cos(i * 1.1) * 14.0 * -side * (1.0 - f)
			if i == 7:
				_arc(a, -100, 80, 22, QI_COL)
				_light_hit(a, d)
				fx.append({"type": "slice", "p": d.position + Vector2(0, -20 - _tall(d) * 0.6), "ang": 0.5 if k % 2 == 0 else -0.5, "len": 40.0, "life": 1.0, "age": 0.0})
				d.set_pose("hurt", {"lean": -18 if side == dir else 18})
			await wait(1)
		a.trail = false
		b["bend"] = 0.0
	# the last stalk: a breath, and the straight cut down through everything
	a.glint = 1.0
	await wait(12)
	var lastb: Dictionary = grove[order[3]]
	var sd := 1 if dx > float(lastb["x"]) else -1
	var from := a.position
	var land := Vector2(clampf(dx + sd * (34.0 + d.front_pad), 20.0, W - 20.0), GROUND)
	a.trail = true
	sfx("whoosh", 1.3, 6.0)
	for i in 6:
		a.position = from.lerp(land, float(i + 1) / 6.0)
		a.set_pose("through", {"echo": 3})
		await wait(1)
	a.trail = false
	lastb["bend"] = 0.0
	_streak_fx(Vector2(dx, GROUND - 22), 90.0)
	a.set_pose("crouch_low", {"hair": 6})
	_dust(a.position)
	await wait(18)
	# the sword goes home over his shoulder
	a.set_pose("idle", {"arm": -120, "sword": 110})
	await wait(10)
	a.set_pose("idle", {"stow": true, "seal": true})
	sfx("click", 1.5, 5.0)
	a.glint = 1.0
	await wait(16)
	for q in [-0.5, 0.0, 0.55]:
		fx.append({"type": "slice", "p": d.position + Vector2(0, -20 - _tall(d) * 0.6), "ang": q, "len": 52.0, "life": 1.0, "age": 0.0})
	impact(a, d, true)
	d.reacting = true
	shake = 7.0
	flash = 0.8
	d.set_pose("hurt", {"lean": -32 if sd == dir else 26})
	sfx("handaxe", 0.7)
	_feathers(Vector2(dx, 60), 12, Color(0.5, 0.75, 0.35))
	for i in 34:
		for j in grove.size():
			grove[j]["bend"] = -4.0 if j % 2 == 0 else 4.0
			grove[j]["cut"] = clampf((i - j) / 26.0, 0.0, 1.0)
			if i > 20:
				grove[j]["life"] = 1.0 - (i - 20) / 14.0
		if i == 22:
			sfx("thud", 0.9)
		await wait(1)
	a.facing = dir
	await _spring_to(a, x0, 46.0, 20)
	await _crit_done(a, d)


# ---- the sphinx ----

const SPHINX_COL := Color(1.0, 0.85, 0.45)


## Sphinx: a forepaw comes down with the talons out, or from a low stance
## rakes back up. Claws only, never a bite.
func _sphinx_claw(a: Fighter, d: Fighter, outcome: String) -> void:
	var rising := a.stance == "low"
	var windup: int = {"neutral": 8, "dodged": 6, "high": 3, "low": 4}.get(a.stance, 8)
	a.set_pose("lowwind" if rising else "windup")
	if outcome == "miss":
		_dodge(d, _away(a, d))
	await wait(windup)
	a.set_pose("slash_up" if rising else "slash")
	_claw_arc(a, rising)
	if outcome != "miss":
		_claw_fx(a, d, not rising)
		impact(a, d, false)
	a.stance = "high" if rising else "low"
	await wait(14)


## The sweep of the sphinx's paw, out in front of her chest.
func _claw_arc(a: Fighter, rising: bool) -> void:
	fx.append({"type": "arc", "c": a.position + Vector2(a.facing * 18, -26), "facing": a.facing, "from": 70.0 if rising else -110.0,
		"to": -90.0 if rising else 70.0, "r": 20.0, "col": SPHINX_COL, "life": 1.0, "age": 0.0})


## Sphinx far critical: she sits, unhurried, and asks. A riddle hangs burning
## over the foe while the sand stirs; they have no answer ("WRONG!"), so she
## takes wing, hangs above them, and stoops claws first: one paw, then the other,
## then both together.
func anim_wrong_answer(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("idle")
	await wait(10)
	_callout("ANSWER ME THIS...", a.position + Vector2(0, -104), SPHINX_COL)
	var q := {"type": "riddle", "p": d.position + Vector2(0, -66 - _tall(d)), "r": 11.0, "col": SPHINX_COL, "hold": true, "life": 1.0, "age": 0.0}
	fx.append(q)
	sfx("shine", 0.7)
	for i in 54:
		if i % 5 == 0:
			_sand(d.position, dir if i % 10 == 0 else -dir, 2)
		a.set_pose("idle", {"wing": i / 54.0 * 0.5})
		await wait(1)
	q["col"] = Color(1.0, 0.25, 0.2)
	q["hold"] = false
	_callout("WRONG!", a.position + Vector2(0, -74), Color(1.0, 0.4, 0.3))
	a.glint = 1.0
	shake = 3.0
	await wait(16)
	# up, on beating wings, to hang over the foe
	var p0 := a.position
	var p1 := Vector2(clampf(d.position.x - dir * 64.0, 24.0, W - 24.0), GROUND - 50.0)
	_dust(a.position)
	sfx("wind")
	for i in 26:
		var f := float(i + 1) / 26.0
		a.position = p0.lerp(p1, f * f * (3.0 - 2.0 * f))
		a.set_pose("jump", {"fly": true, "claw": 60, "claw2": 75, "rise": 0.35})
		if i % 8 == 0:
			_feathers(a.position + Vector2(-dir * 10, -24), 2, Color(0.25, 0.75, 0.75))
		await wait(1)
	for i in 12:
		a.position.y = p1.y + sin(i * 0.5) * 1.5
		a.set_pose("crit_ready", {"fly": true, "rise": 0.6})
		await wait(1)
	# the stoop
	a.trail = true
	a.set_pose("plunge")
	sfx("whoosh", 1.2)
	p1 = a.position
	var p2 := Vector2(d.position.x - dir * (_reach(a, d) - 8.0), GROUND)
	for i in 8:
		var f := float(i + 1) / 8.0
		a.position = p1.lerp(p2, f * f)
		await wait(1)
	a.position = p2
	a.trail = false
	_dust(a.position)
	d.reacting = true
	for k in 2:
		a.set_pose("slash" if k == 0 else "slash_up")
		_claw_arc(a, k == 1)
		_claw_fx(a, d, k == 0)
		_light_hit(a, d)
		shake = 4.0
		d.set_pose("hurt", {"lean": -14 - k * 8})
		await wait(8)
	a.set_pose("crit_ready")
	await wait(9)
	a.set_pose("plunge", {"lunge": 8})
	_claw_arc(a, false)
	_claw_fx(a, d, true)
	_claw_fx(a, d, false)
	impact(a, d, true)
	shake = 8.0
	_sand(d.position, dir, 18)
	await wait(26)
	await _crit_done(a, d)


## Sphinx close critical, the old riddle acted out: on FOUR legs a low rake, on
## TWO she rears and brings both paws down, and on THREE, one paw lifted high
## and held there, comes the blow that ends it.
func anim_three_ages(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var over := Vector2(0, -78)
	d.reacting = true
	# four
	a.set_pose("crouch_low")
	_callout("FOUR LEGS...", a.position + over, SPHINX_COL)
	await wait(18)
	a.set_pose("slash_up", {"rise": 0.1, "claw": 5})
	_claw_arc(a, true)
	_claw_fx(a, d, false)
	_light_hit(a, d)
	d.set_pose("hurt", {"lean": -12})
	await wait(14)
	# two
	a.set_pose("crit_ready")
	_callout("TWO LEGS...", a.position + over, SPHINX_COL)
	await wait(18)
	a.set_pose("plunge")
	_claw_arc(a, false)
	_claw_fx(a, d, true)
	_light_hit(a, d)
	shake = 4.0
	_dust(a.position + Vector2(dir * 16, 0))
	d.set_pose("hurt", {"lean": -20, "crouch": 6})
	await wait(14)
	# three
	a.set_pose("ready", {"claw": -36, "wing": 1.0, "howl": 0.3})
	_callout("THREE!", a.position + over, Color(1.0, 0.5, 0.35))
	a.glint = 1.0
	sfx("shine")
	await wait(26)
	a.set_pose("slash", {"lunge": 12})
	_claw_arc(a, false)
	_claw_fx(a, d, true)
	fx.append({"type": "slice", "p": d.position + Vector2(0, -20 - _tall(d) * 0.6), "ang": 0.8 * dir, "len": 56.0, "life": 1.0, "age": 0.0})
	impact(a, d, true)
	shake = 7.0
	await wait(26)
	await _crit_done(a, d)


# ---- the tyrannosaur ----

const TREX_COL := Color(1.0, 0.55, 0.3)


## Tyrannosaur in melee: the head rears back and the jaws come down on the foe
## and snap shut, or from low they snap up through them.
func _trex_bite(a: Fighter, d: Fighter, outcome: String) -> void:
	var rising := a.stance == "low"
	var windup: int = {"neutral": 10, "dodged": 8, "high": 5, "low": 6}.get(a.stance, 10)
	a.set_pose("lowwind" if rising else "windup")
	if outcome == "miss":
		_dodge(d, _away(a, d))
	await wait(windup)
	var pn := "slash_up" if rising else "slash"
	a.set_pose(pn)
	sfx("whoosh", 0.8)
	await wait(3)
	a.set_pose(pn, {"maw": 0.0})
	if outcome != "miss":
		_bite_fx(d)
		impact(a, d, false)
	a.stance = "high" if rising else "low"
	await wait(14)


## A footfall that shakes the field: how hard is 0..1. Rings run out along the
## ground, and a foe standing on it is jolted into the air.
func _tremor(a: Fighter, d: Fighter, hard: float) -> void:
	var p := a.position + Vector2(a.facing * 4.0, 0)
	sfx("thud", 0.9 - hard * 0.3)
	shake = maxf(shake, 2.0 + hard * 5.0)
	_dust(p)
	fx.append({"type": "tremor", "p": p, "r": 8.0, "col": Color(0.95, 0.8, 0.55), "life": 1.0, "age": 0.0})
	fx.append({"type": "tremor", "p": Vector2(d.position.x, GROUND), "r": 2.0, "col": Color(0.95, 0.8, 0.55), "life": 0.5 + hard * 0.5, "age": 0.0})
	var up := 2.0 + hard * 6.0
	for i in 8:
		d.position.y = GROUND - sin((i + 1) / 8.0 * PI) * up
		await wait(1)
	d.position.y = GROUND


## A roar out of the tyrannosaur's open mouth.
func _trex_roar(a: Fighter) -> void:
	fx.append({"type": "roar", "p": a.position + Vector2(a.facing * 52, -60), "facing": a.facing, "life": 1.0, "age": 0.0})


## Tyrannosaur far critical: THUD. Something big is coming, one step at a time,
## and every step bounces the foe off the ground. It stops to roar in their
## face, charges, and the jaws close; then it roars again, for itself.
func anim_tremors(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("idle")
	await wait(16)
	d.reacting = true
	var stop := d.position.x - dir * _reach(a, d)
	var stride := maxf(0.0, (stop - a.position.x) * dir - 14.0) / 3.0  # leaves a little for the charge
	for k in 3:
		a.set_pose("ready", {"stomp": 1.0, "rise": 0.12})
		for i in 10:
			a.position.x += dir * stride / 10.0
			await wait(1)
		a.set_pose("ready", {"dip": 0.12})
		_text_pop(["THUD", "THUD", "THUD!"][k], a.position + Vector2(-14, -92), TREX_COL)
		await _tremor(a, d, (k + 1) / 3.0)
		d.set_pose("ready" if k < 2 else "hurt")
		await wait(20 - k * 5)
	# the roar
	a.set_pose("windup", {"maw": 0.2})
	await wait(12)
	for i in 30:
		if i % 12 == 0:
			_trex_roar(a)
		a.set_pose("ready", {"maw": 1.0, "lunge": 4, "toss": sin(i * 1.3) * 3.0})
		d.set_pose("hurt", {"lean": -16 + sin(i * 1.7) * 3.0, "hair": 8})
		shake = 3.0
		await wait(1)
	# the charge
	a.trail = true
	a.set_pose("charge")
	sfx("whoosh", 0.7)
	while absf(stop - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, stop, 5.0)
		await wait(1)
	a.set_pose("windup")
	await wait(5)
	a.set_pose("slash", {"lunge": 9})
	await wait(3)
	a.trail = false
	a.set_pose("slash", {"lunge": 9, "maw": 0.0})
	_bite_fx(d)
	impact(a, d, true)
	shake = 9.0
	_dust(d.position)
	await wait(26)
	a.set_pose("ready", {"howl": 1.0, "maw": 1.0, "rise": 0.4})
	_trex_roar(a)
	shake = 4.0
	await wait(34)
	await _crit_done(a, d)


## Tyrannosaur close critical: it tries to slap them. The arms do not reach.
## It stretches; they still do not reach. Then it loses its temper, snatches the
## foe up in its jaws, shakes them like a rag and slams them down (a foe too big
## to lift is worried where they stand).
func anim_short_arms(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	for k in 2:
		a.set_pose("ready", {"arms": 1.0, "lunge": 2 + k * 5, "dip": k * 0.12, "howl": k * 0.35})
		_callout(["SLAP! SLAP!", "NNNGH..."][k], a.position + Vector2(0, -92), TREX_COL)
		for i in 5:
			sfx("miss", 1.5)
			await wait(6)
		a.set_pose("idle")
		await wait(8)
	_callout("...", d.position + Vector2(dir * 22, -44 - _tall(d)), Color.WHITE)
	await wait(26)
	# enough of that
	a.set_pose("crit_ready")
	_trex_roar(a)
	shake = 5.0
	await wait(20)
	d.reacting = true
	a.set_pose("slash")
	await wait(3)
	a.set_pose("slash", {"maw": 0.3})
	_bite_fx(d)
	_light_hit(a, d)
	var at := d.position
	var lift := not _hefty(d)
	for k in 4:
		var sd := 1.0 if k % 2 == 0 else -1.0
		for i in 7:
			var f := sin((i + 1) / 7.0 * PI) * sd
			a.set_pose("ready", {"maw": 0.3, "toss": f * 22.0, "lunge": 4, "dip": 0.0 if lift else 0.6})
			if lift:
				# held by the middle, at the end of the snout
				d.position = d.position.lerp(Vector2(clampf(a.position.x + dir * 56.0, 12.0, W - 12.0), GROUND - 33.0 + f * 10.0), 0.6)
				d.set_pose("hurt", {"rot": -70.0 + f * 35.0})
			else:
				d.position.x = at.x + f * 3.0
				d.set_pose("hurt", {"lean": -12 + f * 8.0})
			await wait(1)
		_light_hit(a, d)
	# up, and down
	a.set_pose("windup", {"maw": 0.3})
	var top := d.position
	for i in 8:
		if lift:
			d.position = top.lerp(Vector2(top.x, GROUND - 58.0), (i + 1) / 8.0)
		await wait(1)
	a.set_pose("slash", {"maw": 0.5})
	top = d.position
	for i in 5:
		var f := (i + 1) / 5.0
		d.position = top.lerp(at, f * f)
		await wait(1)
	d.position = at
	d.set_pose("hurt", {"crouch": 7})
	impact(a, d, true)
	_tremor(a, d, 0.5)
	shake = 9.0
	_dust(d.position)
	await wait(28)
	await _crit_done(a, d)


# ---- the diver, the katar fighter ----


const DEEP_COL := Color(0.5, 0.9, 1.0)
const TIGER_COL := Color(1.0, 0.72, 0.25)


## Air bubbles wobbling up from p; they burst at the height "top".
func _air(p: Vector2, n: int, spread: float = 4.0, top: float = 20.0) -> void:
	for i in n:
		fx.append({"type": "airbubble", "p": p + Vector2(rng.randf_range(-spread, spread), rng.randf_range(-spread, spread) * 0.6),
			"r": rng.randf_range(0.8, 2.6), "ph": rng.randf() * TAU, "top": top, "life": 1.0, "age": 0.0})


## The diver at range: the harpoon goes out on its line, and whether it bites
## or not he hauls it back hand over hand.
func _harpoon_cast(a: Fighter, d: Fighter, outcome: String) -> void:
	var dir := a.facing
	a.set_pose("thrust_wind")
	a.glint = 0.6
	await wait(14)
	a.set_pose("thrust", {"noweapon": true})
	var hand := a.position + Vector2(dir * 10, -22)
	var aim := d.position + Vector2(-dir * 4, -20 - _tall(d) * 0.6)
	if outcome == "miss":
		aim.x += dir * 26.0
	var w := {"type": "harpoon", "f": a, "p": hand, "hy": -22.0, "pal": a.pal, "slack": true, "life": 1.0, "age": 0.0}
	fx.append(w)
	var dodged := false
	while Vector2(w["p"]).distance_to(aim) > 0.5:
		w["p"] = Vector2(w["p"]).move_toward(aim, 6.0)
		if outcome == "miss" and not dodged and absf(d.position.x - w["p"].x) < 78.0:
			_dodge(d, _away(a, d))
			dodged = true
		await wait(1)
	if outcome != "miss":
		impact(a, d, outcome == "crit")
		_splash(aim, 6)
	w["slack"] = false
	await wait(12)
	for i in 12:
		w["p"] = aim.lerp(hand + Vector2(dir * 12, 0), float(i + 1) / 12.0)
		a.set_pose("ready", {"noweapon": true, "arm": 150 if i % 6 < 3 else 60})
		await wait(1)
	w["life"] = 0.0
	a.set_pose("ready")
	a.stance = "neutral"
	await wait(8)


## Diver far critical: the sea comes in. It rises over the field, and the foe
## floats off the ground in it, while he, in his lead boots, walks. The harpoon
## goes up on its line, he hauls them down to the sea bed and drives it home.
func anim_full_fathom_five(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("idle")
	_callout("GOING DOWN.", a.position + Vector2(0, -62), DEEP_COL)
	await wait(22)
	var sea := {"type": "flood", "top": GROUND + 8.0, "life": 1.0, "age": 0.0}
	fx.append(sea)
	sfx("water", 0.7)
	d.reacting = true
	var top := 26.0
	var lift := 20.0 if _hefty(d) else 38.0
	var home := d.position
	var bob := 0.0
	for i in 54:
		var f := smoothstep(0.0, 1.0, (i + 1) / 54.0)
		sea["top"] = lerpf(GROUND + 8.0, top, f)
		var up := clampf((f - 0.35) / 0.65, 0.0, 1.0)
		bob += 1.0
		d.position.y = GROUND - lift * up
		d.set_pose("ready" if up <= 0.0 else "hurt", {"rot": sin(bob * 0.07) * 14.0 * up, "hair": 3.0 * up})
		if i % 5 == 0:
			_air(Vector2(rng.randf_range(10.0, W - 10.0), GROUND), 2, 8.0, float(sea["top"]))
		if i == 34:
			sfx("water", 1.0)
		await wait(1)
	_callout("BLUB BLUB!", d.position + Vector2(0, -54 - _tall(d)), Color.WHITE)
	_air(d.position + Vector2(dir * -3, -26), 8, 3.0, top)
	# three steps along the bottom
	var stop := d.position.x - dir * (_reach(a, d) + 30.0)
	var stride := maxf(0.0, (stop - a.position.x) * dir) / 3.0
	for k in 3:
		for i in 16:
			bob += 1.0
			a.position.x += dir * stride / 16.0
			a.set_pose("ready", {"stance": 2 if i < 8 else 9, "crouch": 2 if i < 8 else 4, "arm": 60, "sword": -70})
			_drift(d, bob, lift)
			await wait(1)
		sfx("thud", 0.8)
		shake = 2.5
		for j in 5:
			fx.append({"type": "puff", "p": a.position + Vector2(rng.randf_range(-8, 8), -2), "v": Vector2(rng.randf_range(-16, 16), -rng.randf_range(4, 14)),
				"r": 3.0, "col": Color(0.75, 0.72, 0.55), "life": 0.7, "age": 0.0})
		_air(a.position + Vector2(-dir * 4, -40), 4, 2.0, top)
	# the cast
	a.set_pose("thrust_wind", {"lean": -14, "sword": -30, "arm": 150})
	a.glint = 1.0
	for i in 16:
		bob += 1.0
		_drift(d, bob, lift)
		await wait(1)
	a.set_pose("thrust", {"noweapon": true, "arm": -30, "lean": 12})
	var hand := a.position + Vector2(dir * 10, -22)
	var mid := Vector2(-dir * 4, -18 - _tall(d) * 0.6)
	var w := {"type": "harpoon", "f": a, "p": hand, "hy": -22.0, "pal": a.pal, "slack": true, "life": 1.0, "age": 0.0}
	fx.append(w)
	for i in 10:
		w["p"] = hand.lerp(d.position + mid, float(i + 1) / 10.0)
		_air(w["p"], 2, 1.5, top)
		await wait(1)
	_light_hit(a, d)
	w["slack"] = false
	d.set_pose("hurt", {"lean": -30})
	_air(d.position + mid, 12, 6.0, top)
	await wait(10)
	# hauled down, three pulls on the line
	var from := d.position
	var to := Vector2(a.position.x + dir * _reach(a, d), GROUND)
	if (home.x - to.x) * dir < 0.0:
		to.x = home.x
	for k in 3:
		for i in 10:
			var f := (k + smoothstep(0.0, 1.0, (i + 1) / 10.0)) / 3.0
			d.position = from.lerp(to, f)
			d.set_pose("hurt", {"rot": sin(f * 9.0) * 16.0 * (1.0 - f), "hair": 6})
			w["p"] = d.position + mid
			a.set_pose("ready", {"noweapon": true, "arm": 20 if i < 4 else 150, "lean": 6 if i < 4 else -14})
			await wait(1)
		_air(d.position + Vector2(0, -20), 4, 5.0, top)
		sfx("swing", 0.7)
	d.position = to
	_dust(d.position)
	w["life"] = 0.0
	a.set_pose("thrust_wind", {"echo": 1})
	a.glint = 1.0
	await wait(9)
	a.set_pose("thrust", {"echo": 2})
	_streak_fx(a.position + Vector2(dir * 32, -19), 50.0)
	impact(a, d, true)
	d.reacting = true
	shake = 8.0
	_air(d.position + Vector2(0, -20), 34, 12.0, top)
	fx.append({"type": "kiring", "p": d.position + Vector2(0, -20), "r": 4.0, "life": 1.0, "age": 0.0})
	d.set_pose("hurt", {"lean": -34})
	await wait(26)
	# and the sea goes out again
	sfx("water", 0.8)
	a.set_pose("idle")
	for i in 34:
		sea["top"] = lerpf(top, GROUND + 10.0, smoothstep(0.0, 1.0, (i + 1) / 34.0))
		for e in fx:
			if e["type"] == "airbubble":
				e["top"] = sea["top"]  # no water, no bubbles
		await wait(1)
	sea["life"] = 0.0
	_splash(a.position, 8)
	_splash(d.position, 8)
	await _crit_done(a, d)


## A foe afloat in the diver's sea, turning slowly.
func _drift(d: Fighter, bob: float, lift: float) -> void:
	d.position.y = GROUND - lift - sin(bob * 0.09) * 3.0
	d.set_pose("hurt", {"rot": sin(bob * 0.07) * 14.0, "hair": 3.0 + sin(bob * 0.1) * 3.0})
	if int(bob) % 14 == 0:
		_air(d.position + Vector2(0, -26), 2, 3.0, 26.0)


## Diver close critical: something gurgles, and his helmet fills with water. The
## foe leans in for a look. He opens the window, and out comes the sea with
## everything in it; then the harpoon.
func anim_open_porthole(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var stand := {"arm": 35, "sword": -80, "lean": 0}
	_callout("GLUG GLUG GLUG", a.position + Vector2(0, -62), DEEP_COL)
	for i in 34:
		stand["flood"] = float(i + 1) / 34.0
		a.set_pose("idle", stand)
		if i % 11 == 0:
			sfx("water", 1.5, -6.0)
		await wait(1)
	# a closer look
	d.reacting = true
	d.set_pose("ready", {"lean": 24})
	_callout("...", d.position + Vector2(0, -50 - _tall(d)), Color.WHITE)
	await wait(34)
	a.set_pose("idle", stand.merged({"lean": 12}, true))
	for i in 5:
		stand["port"] = float(i + 1) / 5.0
		a.set_pose("ready", stand.merged({"lean": 12}, true))
		await wait(1)
	sfx("click", 0.8, 5.0)
	await wait(5)
	var muzzle := a.position + Vector2(a.facing * a._eye.x, a._eye.y) * Fighter.S * a.size
	var hit := d.position + Vector2(-dir * 4, -22 - _tall(d) * 0.6)
	var jet := {"type": "waterjet", "a": muzzle, "b": muzzle, "w": 2.0, "life": 1.0, "age": 0.0}
	fx.append(jet)
	sfx("water", 0.8, 3.0)
	var caught := []
	var catch_of := ["fish", "crab", "fish", "boot", "fish"]
	var said := ["SPLASH!", "", "", "IS THAT A BOOT!", ""]
	for i in 72:
		jet["b"] = muzzle.lerp(hit, minf(1.0, (i + 1) / 5.0))
		jet["w"] = minf(8.0, 2.0 + i * 0.8)
		a.set_pose("ready", stand.merged({"lean": 12 + sin(i * 1.9) * 2.0, "flood": 1.0 - i / 72.0}, true))
		if i >= 5:
			d.set_pose("hurt", {"lean": -20 + sin(i * 1.4) * 5.0, "hair": 8})
			shake = maxf(shake, 1.2)
			if i % 3 == 0:
				_splash(hit, 4, dir)
		if i >= 4 and i % 13 == 4 and caught.size() < catch_of.size():
			var k := caught.size()
			var o := {"type": "loot", "kind": catch_of[k], "p": muzzle, "v": Vector2.ZERO, "spin": 0.0, "rate": 14.0, "k": i, "life": 1.0, "age": 0.0}
			fx.append(o)
			caught.append(o)
			if said[k] != "":
				_callout(said[k], d.position + Vector2(-dir * 10, -60 - _tall(d) - k * 2), DEEP_COL)
		for o in caught:
			var n: int = i - int(o["k"])
			if n < 7:
				o["p"] = muzzle.lerp(hit, float(n + 1) / 7.0)
			elif n == 7:
				_light_hit(a, d)
				o["v"] = Vector2(-dir * rng.randf_range(0.3, 1.3), -rng.randf_range(2.6, 3.8))
		_fall_items(caught.filter(func(o): return i - int(o["k"]) >= 7))
		await wait(1)
	for i in 8:
		jet["w"] = 8.0 * (1.0 - float(i + 1) / 8.0)
		jet["a"] = muzzle.lerp(hit, float(i + 1) / 10.0)
		_fall_items(caught)
		await wait(1)
	jet["life"] = 0.0
	# drip, drip
	d.set_pose("hurt", {"lean": 6, "crouch": 4})
	a.set_pose("idle", {"port": 1.0})
	for i in 24:
		_fall_items(caught)
		if i % 4 == 0:
			_splash(d.position + Vector2(0, -20), 1)
		await wait(1)
	a.set_pose("thrust_wind", {"port": 1.0})
	a.glint = 1.0
	await wait(10)
	a.set_pose("thrust", {"port": 1.0, "echo": 2})
	_streak_fx(a.position + Vector2(dir * 32, -19), 50.0)
	impact(a, d, true)
	d.reacting = true
	shake = 8.0
	_splash(d.position + Vector2(0, -20), 24)
	d.set_pose("hurt", {"lean": -34})
	await wait(24)
	sfx("click", 0.8, 5.0)
	a.set_pose("idle")
	for i in 18:
		for o in caught:
			o["life"] = (1.0 - float(i + 1) / 18.0) * 0.34  # (loot only fades under a third)
		await wait(1)
	await _crit_done(a, d)


## The katar fighter in melee: a jab with the rear blade, then the front one
## straight through; from low, one rising punch.
func _katar_strike(a: Fighter, d: Fighter, outcome: String) -> void:
	if a.stance == "low":
		a.set_pose("lowwind")
		if outcome == "miss":
			_dodge(d, _away(a, d))
		await wait(5)
		a.set_pose("slash_up", {"echo": 1})
		_arc(a, 75, -80, 17, Color(0.9, 0.95, 1.0))
		if outcome != "miss":
			impact(a, d, false)
		a.stance = "high"
		await wait(14)
		return
	var windup: int = {"neutral": 6, "dodged": 5, "high": 3}.get(a.stance, 6)
	a.set_pose("windup", {"arm2": 150})
	if outcome == "miss":
		_dodge(d, _away(a, d))
	await wait(windup)
	a.set_pose("windup", {"lean": 16, "stance": 12, "arm2": 2})
	_streak_fx(a.position + Vector2(a.facing * 20, -22), 18.0)
	if outcome != "miss":
		_light_hit(a, d)
	await wait(5)
	a.set_pose("slash", {"echo": 1})
	_streak_fx(a.position + Vector2(a.facing * 24, -18), 28.0)
	if outcome != "miss":
		impact(a, d, false)
	a.stance = "low"
	await wait(14)


## Katar far critical: tall grass comes up over the field and she goes down into
## it. Something rustles past the foe, who turns round to look; and a pair of
## eyes opens behind them.
func anim_tall_grass(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var alpha0 := a.alpha
	var face0 := d.facing
	await _crit_charge(a)
	var g := {"type": "tallgrass", "grow": 0.0, "rx": a.position.x, "rush": 0.0, "eye": 0.0, "ep": Vector2.ZERO, "life": 1.0, "age": 0.0}
	fx.append(g)
	sfx("wind", 0.7)
	for i in 34:
		g["grow"] = 1.0 - pow(1.0 - (i + 1) / 34.0, 2.5)
		a.set_pose("idle" if i < 16 else "crouch_low")
		if i >= 18:
			a.alpha = alpha0 * (1.0 - (i - 17) / 16.0)
		await wait(1)
	a.alpha = 0.0
	d.reacting = true
	d.set_pose("ready")
	await wait(14)
	# past them it goes, and away
	var r0 := a.position.x
	var r1 := clampf(d.position.x + dir * 44.0, 10.0, W - 10.0)
	for i in 46:
		var f := float(i + 1) / 46.0
		g["rx"] = lerpf(r0, r1, f)
		g["rush"] = sin(f * PI) * 0.5 + 0.5
		if i % 16 == 4:
			_text_pop("RUSTLE", Vector2(clampf(float(g["rx"]) - 23.0, 4.0, W - 52.0), GROUND - 58.0), Color(0.75, 0.9, 0.45))
			sfx("miss", 0.7)
		if i == 34:
			d.facing = dir  # what was that
		await wait(1)
	g["rush"] = 0.0
	d.set_pose("ready", {"lean": 20})
	_callout("...", d.position + Vector2(0, -50 - _tall(d)), Color.WHITE)
	await wait(22)
	# wrong way
	var lair := clampf(d.position.x - dir * (_reach(a, d) + 34.0), 16.0, W - 16.0)
	g["ep"] = Vector2(lair, GROUND - 25.0)
	g["rx"] = lair
	for i in 10:
		g["eye"] = float(i + 1) / 10.0
		await wait(1)
	sfx("roar", 0.8, -8.0)
	await wait(14)
	g["eye"] = 0.1
	await wait(4)
	g["eye"] = 1.0
	await wait(16)
	a.position = Vector2(lair, GROUND)
	a.alpha = alpha0
	a.trail = true
	g["eye"] = 0.0
	g["rush"] = 1.0
	sfx("roar", 1.2)
	_feathers(Vector2(lair, GROUND - 28), 10, Color(0.6, 0.75, 0.3))
	var land := d.position.x - dir * _reach(a, d)
	for i in 13:
		var f := float(i + 1) / 13.0
		a.position = Vector2(lerpf(lair, land, f), GROUND - sin(f * PI) * 40.0)
		g["grow"] = 1.0 - f * 0.62  # flattened by the rush of it, so the blows show
		a.set_pose("jump" if f < 0.5 else "plunge", {"echo": 1})
		await wait(1)
	a.trail = false
	a.position = Vector2(land, GROUND)
	for k in 2:
		a.set_pose("slash" if k == 0 else "windup", {"echo": 2} if k == 0 else {"lean": 22, "stance": 13, "arm2": 10})
		fx.append({"type": "claw", "p": d.position + Vector2(-dir * 2, -20 - _tall(d) * 0.5), "d": Vector2(dir, 0.9 if k == 0 else -0.9).normalized(), "life": 1.0, "age": 0.0})
		_light_hit(a, d)
		d.set_pose("hurt", {"lean": 22})
		await wait(7)
	a.set_pose("thrust_wind")
	await wait(7)
	a.set_pose("thrust", {"echo": 2})
	_streak_fx(d.position + Vector2(-dir * 6, -20), 46.0)
	fx.append({"type": "claw", "p": d.position + Vector2(0, -20 - _tall(d) * 0.5), "d": Vector2(dir, 0.1).normalized(), "life": 1.0, "age": 0.0})
	d.facing = face0
	impact(a, d, true)
	d.reacting = true
	shake = 8.0
	d.set_pose("hurt", {"lean": -34})
	_feathers(d.position + Vector2(0, -30), 12, Color(0.6, 0.75, 0.3))
	await wait(22)
	for i in 22:
		g["grow"] = 0.38 * (1.0 - float(i + 1) / 22.0)
		g["rush"] = 0.0
		await wait(1)
	g["life"] = 0.0
	await _crit_done(a, d)


## Katar close critical: fist after fist, too quick to follow, then both blades
## in together and left there. A spring clicks, and each of them is three.
func anim_three_blades(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	d.reacting = true
	var near := d.position.x - dir * (_reach(a, d) - 5.0)
	a.trail = true
	for k in 10:
		var front := k % 2 == 0
		var aim := float([4, -16, 14, -6, 22, -24, 8, -10, 18, 0][k])
		a.position.x = lerpf(a.position.x, near, 0.5)
		a.set_pose("slash", {"arm": aim, "arm2": 150, "echo": 2} if front else {"arm": 160, "arm2": aim, "lean": 20})
		_streak_fx(a.position + Vector2(dir * 24, -20 + aim * 0.35), 24.0)
		_light_hit(a, d)
		d.set_pose("hurt", {"lean": -10 - (k % 3) * 7, "crouch": 2 + k % 3})
		await wait(maxi(3, 7 - k / 2))
	a.trail = false
	a.set_pose("thrust_wind")
	a.glint = 1.0
	await wait(14)
	a.position.x = near
	a.set_pose("thrust", {"arm": -6, "arm2": 12, "echo": 2})
	_streak_fx(d.position + Vector2(-dir * 8, -20), 44.0)
	_light_hit(a, d)
	d.set_pose("hurt", {"lean": 14, "crouch": 4})
	await wait(26)
	_callout("CLICK.", a.position + Vector2(0, -60), TIGER_COL)
	sfx("click", 1.2, 6.0)
	await wait(10)
	for i in 3:
		a.set_pose("thrust", {"arm": -6, "arm2": 12, "open": float(i + 1) / 3.0})
		await wait(1)
	var c := d.position + Vector2(0, -20 - _tall(d) * 0.6)
	for q in [-0.6, 0.0, 0.6]:
		fx.append({"type": "slice", "p": c, "ang": q, "len": 56.0, "life": 1.0, "age": 0.0})
	_embers(c, 14, 8.0, TIGER_COL)
	impact(a, d, true)
	d.reacting = true
	shake = 9.0
	d.set_pose("hurt", {"lean": -34})
	await wait(16)
	# off their chest and over backwards
	var x0 := a.position.x
	var x1 := clampf(d.position.x - dir * (_reach(a, d) + 6.0), 18.0, W - 18.0)
	sfx("swing", 1.2)
	for i in 20:
		var f := float(i + 1) / 20.0
		a.position = Vector2(lerpf(x0, x1, f), GROUND - sin(f * PI) * 34.0)
		a.set_pose("jump", {"rot": -360.0 * f, "open": 1.0})
		await wait(1)
	a.position = Vector2(x1, GROUND)
	_dust(a.position)
	a.set_pose("crouch_low", {"open": 1.0})
	await wait(12)
	for i in 4:
		a.set_pose("ready", {"open": 1.0 - float(i + 1) / 4.0})
		await wait(1)
	sfx("click", 1.5, 4.0)
	await wait(8)
	await _crit_done(a, d)


# ---- the draugr ----

const HEL_COL := Color(0.55, 0.9, 1.0)


## Cold grave mist rolling off the ground round p.
func _grave_mist(p: Vector2, n: int, spread: float = 10.0) -> void:
	for i in n:
		fx.append({"type": "puff", "p": p + Vector2(rng.randf_range(-spread, spread), -rng.randf_range(0, 8)), "v": Vector2(rng.randf_range(-18, 18), -rng.randf_range(4, 16)),
			"r": rng.randf_range(3.0, 6.0), "col": Color(0.6, 0.78, 0.9), "life": 0.8, "age": 0.0})


## Draugr far critical: he goes down into the earth like smoke, and his burial
## mound comes up in his place. The door slides back on a heap of gold, and the
## foe cannot help themselves. "MINE." In they go, the door slams, the whole
## mound jumps; then it throws them out again and he comes after them.
func anim_barrow_robber(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var alpha0 := a.alpha
	var foe_alpha := d.alpha
	var home := d.position.x
	a.set_pose("crouch_low")
	sfx("dark")
	for i in 24:
		a.alpha = alpha0 * (1.0 - (i + 1) / 24.0)
		if i % 3 == 0:
			_grave_mist(a.position, 2)
		await wait(1)
	d.reacting = true
	d.facing = -dir
	d.set_pose("ready")
	# the mound is an effect, and effects are drawn over the fighters: lift them
	# in front of it until it has gone
	a.z_index = 1
	d.z_index = 1
	var door := Vector2(clampf(home - dir * (52.0 + d.front_pad * 0.6), 52.0, W - 52.0), GROUND)
	var b := {"type": "barrow", "p": door, "rise": 0.0, "door": 0.0, "eyes": 0.0, "jolt": 0.0, "life": 1.0, "age": 0.0}
	fx.append(b)
	for i in 40:
		b["rise"] = smoothstep(0.0, 1.0, (i + 1) / 40.0)
		shake = maxf(shake, 2.0)
		if i % 10 == 0:
			sfx("thud", 0.7)
			_dust(door + Vector2(-36, 0))
			_dust(door + Vector2(36, 0))
		d.set_pose("ready", {"lean": -12 + sin(i * 1.9) * 2.0})
		await wait(1)
	await wait(10)
	sfx("thud", 0.6)
	for i in 22:
		b["door"] = (i + 1) / 22.0
		shake = maxf(shake, 1.0)
		await wait(1)
	_coin_burst(door + Vector2(dir * 6, -10), 12)
	_grave_mist(door, 5, 14.0)
	d.set_pose("ready", {"lean": 18})
	_callout("OOH! GOLD!", d.position + Vector2(0, -56 - _tall(d)), Color(1.0, 0.88, 0.4))
	await wait(34)
	# over they come (a big foe stops short, so the eyes are not hidden)
	var big := _hefty(d)
	var brink := door.x + dir * (26.0 if big else 6.0)
	var steps := maxi(18, int(absf(door.x - home) / 1.6))
	for i in steps:
		d.position.x = lerpf(home, brink, float(i + 1) / steps)
		d.set_pose("run" if (i / 5) % 2 == 0 else "run2", {"gallop": true, "lean": 16})
		await wait(1)
	d.set_pose("crouch_low")
	await wait(12)
	for i in 8:
		b["eyes"] = (i + 1) / 8.0
		await wait(1)
	_callout("MINE.", door + Vector2(0, -80), HEL_COL)
	await wait(26)
	d.set_pose("hurt")
	await wait(8)
	for i in 6:
		d.position.x = lerpf(brink, door.x, (i + 1) / 6.0)
		d.alpha = foe_alpha * (1.0 - (i + 1) / 6.0)
		await wait(1)
	d.alpha = 0.0
	for i in 4:
		b["door"] = 1.0 - (i + 1) / 4.0
		await wait(1)
	b["eyes"] = 0.0
	sfx("boom", 0.8)
	shake = 6.0
	_dust(door)
	await wait(16)
	# what goes on in there
	var said := ["CLANG!", "OW!", "THUD!", "NOT THE FACE!"]
	for k in 4:
		_light_hit(a, d)
		shake = 3.0 + k
		_callout(said[k], Vector2(door.x + [-16, 18, -20, 0][k], GROUND - [78.0, 90.0, 78.0, 92.0][k]), HEL_COL if k % 2 == 0 else Color.WHITE)
		for i in 8:
			b["jolt"] = sin((i + 1) / 8.0 * PI) * (4.0 + k * 1.5)
			await wait(1)
		_dust(door + Vector2([-30, 30][k % 2], 0))
		await wait(9 - k)
	b["jolt"] = 0.0
	await wait(24)
	# out
	b["door"] = 1.0
	sfx("boom")
	shake = 8.0
	_coin_burst(door + Vector2(dir * 8, -16), 18)
	_grave_mist(door, 8, 14.0)
	for i in 18:
		var f := float(i + 1) / 18.0
		d.alpha = foe_alpha * minf(1.0, f * 4.0)
		d.position = Vector2(lerpf(door.x, home, f), GROUND - sin(f * PI) * (10.0 if big else 34.0))
		d.set_pose("hurt", {"rot": 0.0 if big else -360.0 * f, "hair": 8})
		await wait(1)
	d.alpha = foe_alpha
	d.position = Vector2(home, GROUND)
	d.set_pose("hurt", {"crouch": 7})
	_dust(d.position)
	sfx("thud")
	# and he comes after them
	a.position = door
	for i in 10:
		a.alpha = alpha0 * (i + 1) / 10.0
		a.set_pose("ready", {"stare": 1.0})
		await wait(1)
	a.alpha = alpha0
	var stop := clampf(home - dir * _reach(a, d), 16.0, W - 16.0)
	var k2 := 0
	while absf(stop - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, stop, 1.6)
		a.set_pose("ready", {"stare": 1.0, "stance": 3 if (k2 / 7) % 2 == 0 else 9})
		k2 += 1
		await wait(1)
	a.set_pose("windup", {"stare": 1.0})
	a.glint = 1.0
	await wait(16)
	a.set_pose("slash", {"echo": 3, "stare": 1.0})
	_arc(a, -120, 75, 26, HEL_COL)
	impact(a, d, true)
	d.reacting = true
	shake = 8.0
	_dust(d.position)
	d.set_pose("hurt", {"lean": -34})
	await wait(24)
	sfx("thud", 0.6)
	for i in 30:
		b["rise"] = 1.0 - smoothstep(0.0, 1.0, (i + 1) / 30.0)
		b["door"] = maxf(0.0, 1.0 - i / 12.0)
		shake = maxf(shake, 1.0)
		await wait(1)
	b["life"] = 0.0
	_dust(door)
	a.z_index = 0
	d.z_index = 0
	await _crit_done(a, d)


## Draugr close critical: the clouds draw back from the moon and the light gets
## into his eyes. The foe looks, as everyone does, and the cold climbs them from
## the feet up. He raps on the ice twice, to be sure, and then breaks it.
func anim_dead_mans_stare(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var tint := d.modulate
	var cold := Color(0.5, 0.78, 1.0)
	var moon := {"type": "corpsemoon", "p": Vector2(W * 0.5, 52.0), "a": 0.0, "part": 0.0, "life": 1.0, "age": 0.0}
	fx.append(moon)
	sfx("wind", 0.6)
	a.set_pose("idle", {"lean": 12})
	await _tween_dim(0.8, 10)
	for i in 34:
		var f := float(i + 1) / 34.0
		moon["a"] = minf(1.0, f * 2.0)
		moon["part"] = smoothstep(0.3, 1.0, f)
		a.set_pose("idle", {"lean": 12.0 - f * 8.0, "stare": smoothstep(0.5, 1.0, f)})
		await wait(1)
	_callout("LOOK AT ME.", a.position + Vector2(0, -62), HEL_COL)
	a.set_pose("ready", {"stare": 1.0, "lean": 18})
	sfx("eclipse")
	await wait(22)
	d.reacting = true
	var ice := {"type": "rime", "p": Vector2(d.position.x, GROUND), "w": 15.0 + d.front_pad * 0.9, "h": 48.0 + _tall(d) * 1.6, "grow": 0.0, "life": 1.0, "age": 0.0}
	fx.append(ice)
	for i in 48:
		var f := float(i + 1) / 48.0
		ice["grow"] = f
		d.modulate = tint.lerp(cold, f)
		# shivering, less and less
		d.set_pose("ready", {"lean": -10 + sin(i * 2.3) * 4.0 * (1.0 - f)})
		if i % 8 == 0:
			sfx("click", 1.6 + f * 0.5, -4.0)
			_grave_mist(d.position, 1, 14.0)
		if i == 8:
			_callout("B-B-BRRR!", d.position + Vector2(0, -60 - _tall(d)), Color.WHITE)
		await wait(1)
	await wait(20)
	# anybody in?
	for k in 2:
		a.set_pose("windup", {"stare": 1.0, "arm": -20, "sword": -120, "lean": 8})
		await wait(7)
		a.set_pose("thrust", {"stare": 1.0, "arm": -12, "sword": -120, "lean": 22})
		_callout("KNOCK", d.position + Vector2(-8 + k * 16, -58 - _tall(d) - k * 12), HEL_COL)
		sfx("click", 0.8, 4.0)
		_light_hit(a, d)
		await wait(8)
	a.set_pose("ready", {"stare": 1.0})
	await wait(24)
	a.set_pose("windup", {"stare": 1.0})
	a.glint = 1.0
	await wait(14)
	a.set_pose("slash", {"echo": 3, "stare": 1.0})
	_arc(a, -125, 80, 27, HEL_COL)
	_streak_fx(d.position + Vector2(0, -22), 54.0)
	ice["broken"] = true
	sfx("shine", 0.8)
	impact(a, d, true)
	d.reacting = true
	shake = 9.0
	d.set_pose("hurt", {"lean": -34})
	for i in 16:
		fx.append({"type": "spark", "p": d.position + Vector2(rng.randf_range(-12, 12), -rng.randf_range(4, 40)), "v": Vector2(dir * rng.randf_range(10, 130), -rng.randf_range(10, 110)),
			"col": Color(0.8, 0.96, 1.0), "life": 1.0, "age": 0.0})
	await wait(14)
	for i in 22:
		var f := float(i + 1) / 22.0
		d.modulate = cold.lerp(tint, f)
		moon["a"] = 1.0 - f
		moon["part"] = 1.0 - f * 0.8
		a.set_pose("slash", {"stare": 1.0 - f})
		await wait(1)
	d.modulate = tint
	moon["life"] = 0.0
	await _crit_done(a, d)


# ---- the viking opera singer ----


const ARIA_COL := Color(1.0, 0.86, 0.45)
const HYMN_COL := Color(0.65, 0.88, 1.0)


## Where the singer's open mouth is on screen.
func _mouth_pt(a: Fighter) -> Vector2:
	return a.position + Vector2(a.facing * (a._eye.x + 2.0), a._eye.y + 2.5) * Fighter.S * a.size


## Soaring Aria: the notes climb away from her, hang a moment at the top of the
## phrase, and come down on the target one after another.
func _spell_aria(a: Fighter, tp: Vector2, big: bool) -> void:
	a.set_pose("cast_up", {"sing": 1.0})
	await wait(1)
	var from := _mouth_pt(a)
	var to := tp + Vector2(0, -20)
	var top := (from + to) * 0.5 + Vector2(0, -78.0)
	var n := 7 if big else 4
	var notes := []
	for i in n:
		var nt := {"type": "note", "p": from, "s": 1.9 if big else 1.5, "col": ARIA_COL if i % 2 == 0 else Color(1, 0.97, 0.85), "pair": i % 3 == 1, "life": 1.0, "age": 0.0}
		fx.append(nt)
		notes.append(nt)
	var last := 34 + (n - 1) * 5
	for fr in last:
		if fr % 9 == 0 and fr < 30:
			_sound_ring(from, a.facing, 50.0, ARIA_COL)
		for i in n:
			var nt: Dictionary = notes[i]
			var k := clampf((fr - i * 5) / 33.0, 0.0, 1.0)
			k = k + sin(k * TAU) * 0.09  # slow over the top of the phrase
			nt["p"] = from.lerp(top, k).lerp(top.lerp(to, k), k)
			if fr == 33 + i * 5:
				nt["life"] = 0.0
				_sound_ring(to, 0, 70.0, ARIA_COL)
				flash = maxf(flash, 0.15)
				shake = maxf(shake, 1.0)
		await wait(1)


## Valkyrie Hymn: she sings, and the ones she sings about answer: spears of
## pale light come down out of the sky.
func _spell_hymn(a: Fighter, tp: Vector2, big: bool) -> void:
	a.set_pose("cast_up", {"sing": 1.0})
	await wait(1)
	var n := 5 if big else 3
	var spears := []
	for i in n:
		_sound_ring(_mouth_pt(a), a.facing, 50.0, HYMN_COL)
		var x := tp.x + (i - (n - 1) * 0.5) * 9.0
		var e := {"type": "ghostspear", "p": Vector2(x - a.facing * 26.0, 40.0 + (i % 2) * 8.0), "to": Vector2(x, GROUND - 2.0), "a": 0.0, "life": 1.0, "age": 0.0}
		e["dir"] = (Vector2(e["to"]) - Vector2(e["p"])).normalized()
		fx.append(e)
		spears.append(e)
		for j in 5:
			for s in spears:
				s["a"] = minf(1.0, float(s["a"]) + 0.12)
			await wait(1)
	await wait(4)
	for e in spears:
		var p0: Vector2 = e["p"]
		for j in 4:
			e["p"] = p0.lerp(e["to"], (j + 1) / 4.0)
			await wait(1)
		sfx("throw", 1.3)
		shake = maxf(shake, 2.0)
		_embers(Vector2(e["to"]) + Vector2(0, -6), 4, 4.0, HYMN_COL)
	for e in spears:
		e["fade"] = true


## Roses thrown up on stage from the seats: n of them, landing round x.
func _bouquet(x: float, n: int) -> void:
	for i in n:
		var to := Vector2(clampf(x + rng.randf_range(-30.0, 30.0), 8.0, W - 8.0), GROUND + rng.randf_range(0.0, 8.0))
		_throw_rose(Vector2(to.x + rng.randf_range(-50.0, 50.0), PANEL_Y + 4.0), to, i * 4)


## One rose of a bouquet: up from the seats, over, and left lying a while.
func _throw_rose(from: Vector2, to: Vector2, delay: int) -> void:
	await wait(delay + 1)
	var e := {"type": "rose", "p": from, "spin": rng.randf() * TAU, "life": 1.0, "age": 0.0}
	fx.append(e)
	for i in 24:
		var f := (i + 1) / 24.0
		e["p"] = from.lerp(to, f) + Vector2(0, -sin(f * PI) * 46.0)
		e["spin"] = float(e["spin"]) + 0.3 * (1.0 - f)
		await wait(1)
	await wait(50)
	e["life"] = 0.0


## Draw the stage curtain shut (to 1.0) or open again (to 0.0).
func _pull_curtain(c: Dictionary, to: float, frames: int) -> void:
	var from: float = c["shut"]
	for i in frames:
		c["shut"] = lerpf(from, to, smoothstep(0.0, 1.0, (i + 1) / float(frames)))
		await wait(1)


## Opera singer far critical: the curtain closes on the battlefield and opens
## on a stage, with her in the spotlight. She goes up for the high note, and up
## again, and the air itself begins to crack; she holds it; it shatters.
## (exchange() plays the crit charge-up before a caster's critical and fades back after.)
func anim_high_c(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var spot := {"type": "spotlight", "p": a.position, "on": 0.0, "life": 1.0, "age": 0.0}
	fx.append(spot)
	var cur := {"type": "curtain", "shut": 0.0, "top": 0.0, "life": 1.0, "age": 0.0}
	fx.append(cur)
	a.set_pose("idle")
	for i in 14:
		cur["top"] = (i + 1) / 14.0
		await wait(1)
	sfx("wind", 0.7)
	await _pull_curtain(cur, 1.0, 20)
	await wait(12)
	spot["on"] = 1.0
	a.set_pose("idle", {"arm": 20})
	sfx("wind", 0.9)
	await _pull_curtain(cur, 0.0, 22)
	await wait(14)
	d.reacting = true
	var c := d.position + Vector2(0, -24 - _tall(d) * 0.6)
	var crack := {"type": "aircrack", "p": c, "grow": 0.0, "seed": rng.randi() % 1000, "life": 1.0, "age": 0.0}
	fx.append(crack)
	for k in 3:
		a.set_pose("cast", {"breath": 1.0, "lean": -10})
		await wait(12)
		a.set_pose("cast_up", {"sing": 0.5 + k * 0.25, "wide": k / 2.0, "lean": -6 - k * 3})
		sfx("song", 1.0 + k * 0.3)
		_callout(["LAAA!", "LAAAAAA!", "LAAAAAAAAAA!"][k], a.position + Vector2(0, -74), ARIA_COL)
		for i in 20 + k * 8:
			if i % 6 == 0:
				_sound_ring(_mouth_pt(a), dir, 60.0 + k * 25.0, ARIA_COL if i % 12 == 0 else Color(1, 0.97, 0.85))
			crack["grow"] = minf(1.0, float(crack["grow"]) + 0.011)
			d.set_pose("hurt", {"lean": -8 - k * 4 + sin(i * 1.9) * (1.0 + k), "hair": 4 + k * 2})
			shake = maxf(shake, 0.6 + k * 0.6)
			await wait(1)
		sfx("click", 1.5, 4.0)
	# silence
	a.set_pose("cast_up", {"sing": 0.0, "wide": 1.0, "lean": -12})
	d.set_pose("hurt", {"lean": -4})
	shake = 0.0
	await wait(20)
	_callout("TINK.", c + Vector2(0, -34), Color.WHITE)
	crack["grow"] = 1.0
	sfx("click", 1.8, 6.0)
	await wait(18)
	crack["life"] = 0.0
	sfx("shine", 1.2)
	sfx("boom", 1.3)
	for i in 34:
		var v := Vector2.from_angle(rng.randf() * TAU)
		fx.append({"type": "shard", "p": c + v * rng.randf_range(2.0, 34.0), "v": v * rng.randf_range(30.0, 130.0) + Vector2(0, -30), "rot": rng.randf() * TAU,
			"spin": rng.randf_range(-9.0, 9.0), "s": rng.randf_range(2.0, 6.0), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	d.reacting = true
	shake = 9.0
	d.set_pose("hurt", {"lean": -34})
	await wait(26)
	# she takes her bow
	a.set_pose("idle", {"lean": 34, "arm": 60})
	_bouquet(a.position.x, 7)
	await wait(44)
	for i in 14:
		cur["top"] = 1.0 - (i + 1) / 14.0
		spot["on"] = 1.0 - (i + 1) / 14.0
		await wait(1)
	cur["life"] = 0.0
	spot["life"] = 0.0
	await _crit_done(a, d)


## Opera singer close critical: she clears her throat and breathes in, and goes
## on breathing in, till the dust and the foe are sliding towards her. Then she
## sings it in their face, and the curtain slams on them.
func anim_final_curtain(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var x0 := d.position.x
	_callout("AHEM.", a.position + Vector2(0, -66), ARIA_COL)
	a.set_pose("ready")
	await wait(26)
	d.reacting = true
	sfx("wind", 1.3)
	var near := a.position.x + dir * (24.0 + d.front_pad)
	var pulled := x0 if _hefty(d) or (x0 - near) * dir < 0.0 else near
	for i in 46:
		var f := (i + 1) / 46.0
		a.set_pose("cast", {"breath": f, "lean": -4 - f * 14.0, "sing": 0.25})
		var m := _mouth_pt(a)
		for k in 2:
			var from := m + Vector2(dir * rng.randf_range(30.0, 90.0), rng.randf_range(-34.0, 30.0))
			fx.append({"type": "spark", "p": from, "v": (m - from) * 5.0, "col": Color(0.9, 0.95, 1.0), "life": 1.0, "age": 0.0})
		d.position.x = lerpf(x0, pulled, f * f)
		d.set_pose("ready", {"lean": 6 + f * 18.0, "hair": -4.0 * f})
		await wait(1)
	await wait(14)
	_callout("HOJOTOHO!", a.position + Vector2(0, -74), ARIA_COL)
	sfx("song", 0.7, 4.0)
	sfx("roar", 1.5, -4.0)
	var back := clampf(x0 + dir * 22.0, 20.0, W - 20.0)
	var here := d.position.x
	for i in 44:
		var f := (i + 1) / 44.0
		a.set_pose("cast", {"breath": 1.0 - f, "lean": 10.0 + sin(i * 1.7) * 1.5, "sing": 1.0, "wide": 1.0})
		if i % 3 == 0:
			_sound_ring(_mouth_pt(a), dir, 110.0, ARIA_COL if i % 6 == 0 else Color(1, 0.97, 0.85))
		if i % 11 == 5:
			_light_hit(a, d)
		d.position.x = lerpf(here, back, 1.0 - (1.0 - f) * (1.0 - f))
		d.set_pose("hurt", {"lean": -26 + sin(i * 1.9) * 4.0, "hair": 11, "stance": 11})
		shake = maxf(shake, 3.0)
		await wait(1)
	a.set_pose("idle")
	d.set_pose("hurt", {"lean": -6, "crouch": 5})
	await wait(14)
	var cur := {"type": "curtain", "shut": 0.0, "top": 1.0, "life": 1.0, "age": 0.0}
	fx.append(cur)
	sfx("whoosh", 0.7)
	await _pull_curtain(cur, 1.0, 6)
	impact(a, d, true)
	d.reacting = true
	sfx("thud", 0.8)
	shake = 9.0
	await wait(16)
	_callout("FINE.", Vector2(W * 0.5, 74.0), ARIA_COL)
	a.set_pose("idle", {"lean": 34, "arm": 60})
	d.set_pose("hurt", {"crouch": 7, "lean": -30})
	await wait(34)
	await _pull_curtain(cur, 0.0, 22)
	_bouquet(a.position.x, 8)
	for i in 14:
		cur["top"] = 1.0 - (i + 1) / 14.0
		await wait(1)
	cur["life"] = 0.0
	await wait(24)
	await _crit_done(a, d)


# ---- the flower monster ----


const BLOOM_COL := Color(1.0, 0.5, 0.75)


## Petals shed into the air round p, in the flower monster's own colours.
func _shed_petals(a: Fighter, p: Vector2, n: int) -> void:
	for i in n:
		fx.append({"type": "confetti", "p": p + Vector2(rng.randf_range(-6, 6), rng.randf_range(-5, 5)),
			"v": Vector2(rng.randf_range(-70, 70), -rng.randf_range(30, 120)), "col": a.pal["petal" if i % 2 == 0 else "petal2"],
			"spin": rng.randf_range(5, 11), "life": 1.0, "age": 0.0})


## Earth thrown up out of the ground at x.
func _earth_burst(x: float, n: int) -> void:
	for i in n:
		fx.append({"type": "spark", "p": Vector2(x + rng.randf_range(-12, 12), GROUND - 1), "v": Vector2(rng.randf_range(-60, 60), -rng.randf_range(30, 120)),
			"col": Color(0.45, 0.3, 0.17) if i % 2 == 0 else Color(0.62, 0.45, 0.26), "life": 1.0, "age": 0.0})


## The flower monster in melee: a vine cracks across the foe and the blossom
## comes down after it and snaps shut; from low, one rising snap.
func _flower_strike(a: Fighter, d: Fighter, outcome: String) -> void:
	var rising := a.stance == "low"
	var hit_pt := _fig_pt(a, d.position + Vector2(0, -20 - _tall(d) * 0.5))
	a.set_pose("lowwind" if rising else "windup")
	if not rising:
		await wait(8)
		a.set_pose("windup", {"vine1": hit_pt, "rise": 0.4})
		sfx("swing", 1.2)
		if outcome != "miss":
			_light_hit(a, d)
	if outcome == "miss":
		_dodge(d, _away(a, d))
	await wait(6)
	var pn := "slash_up" if rising else "slash"
	a.set_pose(pn)
	await wait(3)
	a.set_pose(pn, {"maw": 0.0})
	if outcome != "miss":
		_bite_fx(d)
		_shed_petals(a, d.position + Vector2(0, -24), 4)
		impact(a, d, false)
	a.stance = "high" if rising else "low"
	await wait(14)


## Flower monster far critical: it draws itself down into the earth and is
## gone. A pretty little daisy comes up at the foe's feet, and they stoop to
## smell it. The ground opens, the petals shut, and it chews them over before
## spitting them out (a foe too big to swallow is bitten from below).
func anim_smell_the_flowers(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var a_alpha := a.alpha
	var d_alpha := d.alpha
	await _crit_charge(a)
	sfx("thud", 1.2)
	for i in 26:
		var f := (i + 1) / 26.0
		a.set_pose("ready", {"sink": f * f, "bud": f})
		if i % 3 == 0:
			_earth_burst(a.position.x, 5)
		await wait(1)
	a.alpha = 0.0
	await wait(20)
	d.reacting = true
	var big := _hefty(d)
	var bud := {"type": "daisy", "p": Vector2(d.position.x - dir * (16.0 + d.front_pad), GROUND), "grow": 0.0, "wig": 0.0, "life": 1.0, "age": 0.0}
	fx.append(bud)
	sfx("shine", 1.4, -6.0)
	for i in 18:
		bud["grow"] = sin((i + 1) / 18.0 * PI * 0.62) / sin(PI * 0.62)
		await wait(1)
	d.set_pose("ready")
	_callout("OH! A FLOWER!", d.position + Vector2(0, -54 - _tall(d)), Color.WHITE)
	await wait(34)
	for k in 2:
		d.set_pose("ready", {"lean": 34, "crouch": 5})
		bud["wig"] = 1.0
		_callout("SNIFF", Vector2(bud["p"]) + Vector2(k * 10, -36 - k * 18), Color(1.0, 0.95, 0.6))
		await wait(12)
		d.set_pose("ready", {"lean": 24, "crouch": 4})
		await wait(8)
	# the daisy is not alone down there
	for i in 22:
		bud["wig"] = 3.0
		shake = maxf(shake, i * 0.12)
		if i % 4 == 0:
			_earth_burst(d.position.x, 3)
		await wait(1)
	bud["life"] = 0.0
	var home := d.position
	a.position = Vector2(clampf(d.position.x - dir * (_reach(a, d) if big else 8.0), 16.0, W - 16.0), GROUND)
	a.alpha = a_alpha
	sfx("boom", 1.1)
	sfx("roar", 0.8)
	shake = 8.0
	_earth_burst(a.position.x, 34)
	_shed_petals(a, a.position + Vector2(0, -20), 10)
	for i in 7:
		var f := (i + 1) / 7.0
		a.set_pose("ready", {"sink": 1.0 - f, "maw": 1.0, "rise": 0.3})
		if not big:
			d.position.y = GROUND - sin(f * PI * 0.5) * 34.0
			d.set_pose("hurt", {"rot": -40.0 * f})
		await wait(1)
	if not big:
		d.alpha = 0.0  # in they go
		a.set_pose("ready", {"bud": 1.0, "maw": 0.0})
	_bite_fx(d)
	_light_hit(a, d)
	await wait(12)
	for k in 3:
		_callout(["CHOMP", "CHEW", "CHEW"][k], a.position + Vector2(0, -86 - k * 3), BLOOM_COL)
		for i in 12:
			var f := sin((i + 1) / 12.0 * PI)
			if big:
				a.set_pose("ready", {"maw": f, "dip": 0.6, "lunge": f * 6.0})
				d.set_pose("hurt", {"lean": -8 - f * 10.0})
			else:
				a.set_pose("ready", {"bud": 1.0 - f * 0.25, "dip": f * 0.25, "rise": 0.1})
			await wait(1)
		_light_hit(a, d)
		await wait(5)
	if big:
		a.set_pose("windup")
		await wait(10)
		a.set_pose("slash")
		await wait(3)
		a.set_pose("slash", {"maw": 0.0})
		_bite_fx(d)
		impact(a, d, true)
	else:
		a.set_pose("ready", {"bud": 1.0, "rise": 0.8})
		await wait(16)
		a.set_pose("slash", {"dip": 0.2})
		_callout("PTOOEY!", a.position + Vector2(0, -92), BLOOM_COL)
		sfx("water", 1.3)
		var from := a.position + Vector2(dir * 22, -44)
		var land := Vector2(clampf(home.x + dir * 22.0, 20.0, W - 20.0), GROUND)
		d.alpha = d_alpha
		for i in 14:
			var f := (i + 1) / 14.0
			d.position = from.lerp(land, f) + Vector2(0, -sin(f * PI) * 14.0)
			d.set_pose("hurt", {"rot": -360.0 * f})
			if i % 2 == 0:
				_venom(d.position + Vector2(0, -14), 1)
			await wait(1)
		d.position = land
		impact(a, d, true)
		_dust(d.position)
	d.reacting = true
	d.set_pose("hurt", {"crouch": 7})
	shake = 8.0
	_shed_petals(a, d.position + Vector2(0, -20), 14)
	await wait(22)
	# room for both of them again
	var x1 := clampf(d.position.x - dir * _reach(a, d), 18.0, W - 18.0)
	while absf(x1 - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, x1, 3.0)
		a.set_pose("run")
		await wait(1)
	await _crit_done(a, d)


## Flower monster close critical: one vine has the foe by the waist. With the
## other it plucks its own petals: loves me, loves me not, faster and faster,
## down to the last one. It is not good news.
func anim_loves_me_not(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	d.reacting = true
	var big := _hefty(d)
	var home := d.position
	var lift := 0.0 if big else 20.0
	var grip := Vector2(0, -15 - _tall(d) * 0.6)
	sfx("swing", 0.9)
	a.set_pose("ready", {"vine2": _fig_pt(a, d.position + grip)})
	_light_hit(a, d)
	for i in 14:
		d.position.y = GROUND - lift * smoothstep(0.0, 1.0, (i + 1) / 14.0)
		d.set_pose("hurt", {"lean": -10})
		a.set_pose("ready", {"vine2": _fig_pt(a, d.position + grip)})
		await wait(1)
	for k in 8:
		# reach up to the petal, and pluck
		var hold: int = [26, 24, 20, 16, 12, 9, 7, 30][k]
		for i in hold:
			var f := minf(1.0, (i + 1) / minf(6.0, hold * 0.5))
			var to := Vector2(15.0, -12.0).lerp(Vector2(4.0 + (k % 3) * 5.0, -44.0 + (k % 2) * 6.0), f)
			d.position.y = GROUND - lift - (0.0 if big else sin((i + k * 9) * 0.2) * 1.5)
			d.set_pose("hurt", {"lean": -10 + sin(i * 0.5) * 5.0})
			a.set_pose("ready", {"petals": 8 - k, "vine1": to, "vine2": _fig_pt(a, d.position + grip), "maw": 0.1})
			await wait(1)
		a.set_pose("ready", {"petals": 7 - k, "vine1": Vector2(17.0, -30.0), "vine2": _fig_pt(a, d.position + grip), "maw": 0.35})
		sfx("click", 1.0 + k * 0.08, 4.0)
		_shed_petals(a, a.position + Vector2(dir * 8, -58), 2)
		_callout("LOVES ME" if k % 2 == 0 else "LOVES ME NOT", a.position + Vector2(0, -84 - (k % 2) * 26), BLOOM_COL if k % 2 == 0 else Color(0.75, 0.9, 1.0))
		await wait(26 if k == 7 else 5)
	_callout("...", d.position + Vector2(dir * 6, -50 - _tall(d)), Color.WHITE)
	await wait(30)
	# bad news
	a.set_pose("ready", {"petals": 0, "rise": 0.9, "maw": 1.0, "vine2": _fig_pt(a, d.position + grip)})
	fx.append({"type": "roar", "p": a.position + Vector2(dir * 18, -62), "facing": dir, "life": 1.0, "age": 0.0})
	shake = 5.0
	await wait(24)
	for k in 2:
		a.set_pose("slash", {"petals": 0, "dip": 0.35})
		await wait(3)
		a.set_pose("slash", {"petals": 0, "dip": 0.35, "maw": 0.0})
		_bite_fx(d)
		if k == 0:
			_light_hit(a, d)
			await wait(8)
			a.set_pose("windup", {"petals": 0})
			await wait(9)
	impact(a, d, true)
	d.reacting = true
	shake = 9.0
	_venom(d.position + Vector2(0, -20), 10)
	var y0 := d.position.y
	for i in 8:
		d.position.y = lerpf(y0, GROUND, pow((i + 1) / 8.0, 2.0))
		d.set_pose("hurt", {"lean": -30})
		await wait(1)
	d.position.y = home.y
	_dust(d.position)
	await wait(14)
	# it grows them back
	for k in 8:
		a.set_pose("ready", {"petals": k + 1})
		sfx("click", 1.2 + k * 0.06)
		await wait(3)
	await wait(6)
	await _crit_done(a, d)


# ---- the paladin ----


const DAWN_COL := Color(1.0, 0.85, 0.4)


## Paladin far critical: he lifts his sword and the sun comes up behind him;
## the blade drinks in the morning till it is as long as the field is wide, and
## he brings it down on the foe from where he stands.
func anim_first_light(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready", {"bash": 0.4})
	_callout("THE NIGHT IS OVER!", a.position + Vector2(0, -66), DAWN_COL)
	await wait(24)
	var sun := {"type": "dawn", "p": Vector2(a.position.x, GROUND - 2.0), "rise": 0.0, "a": 0.0, "life": 1.0, "age": 0.0}
	fx.append(sun)
	# how much light it takes to reach just past them
	var span := maxf(20.0, (absf(d.position.x - a.position.x) + 14.0) / (Fighter.S * a.size) - 25.0)
	a.set_pose("crit_ready", {"bash": 0.3})
	sfx("charge", 0.7)
	d.reacting = true
	for i in 60:
		var f := smoothstep(0.0, 1.0, (i + 1) / 60.0)
		sun["rise"] = f
		sun["a"] = f
		a.set_pose("crit_ready", {"bash": 0.3, "light": span * f * f})
		d.set_pose("ready", {"lean": 14 - f * 26.0})
		if i % 3 == 0:
			var q := a.position + Vector2(rng.randf_range(-40, 40), -rng.randf_range(0, 30))
			fx.append({"type": "spark", "p": q, "v": (a.position + Vector2(dir * 2, -50) - q) * 3.0, "col": DAWN_COL, "life": 1.0, "age": 0.0})
		shake = maxf(shake, f * 1.4)
		await wait(1)
	sfx("shine", 0.8)
	await wait(16)
	# down it comes
	sfx("whoosh", 0.6)
	sfx("swing", 0.6)
	for i in 8:
		var f := (i + 1) / 8.0
		a.set_pose("slash", {"light": span, "bash": 0.3, "sword": lerpf(-104.0, 7.0, f * f), "arm": lerpf(-80.0, 12.0, f * f), "lean": lerpf(-8.0, 20.0, f)})
		await wait(1)
	impact(a, d, true)
	d.reacting = true
	shake = 10.0
	sfx("boom", 0.8)
	var x0 := a.position.x + dir * 24.0
	for i in 7:
		var x := lerpf(x0, d.position.x + dir * 8.0, i / 6.0)
		_embers(Vector2(x, GROUND - 4), 5, 5.0, DAWN_COL)
		if i >= 4:
			fx.append({"type": "pillar", "x": x, "life": 1.0, "age": 0.0})
	d.set_pose("hurt", {"crouch": 7, "lean": -26})
	await wait(18)
	for i in 24:
		var f := (i + 1) / 24.0
		a.set_pose("slash", {"light": span * (1.0 - f), "bash": 0.3, "sword": 7, "arm": 12, "lean": 20})
		sun["a"] = 1.0 - f
		await wait(1)
	sun["life"] = 0.0
	await _crit_done(a, d)


## Paladin close critical: the shield, twice, and they are on their knees.
## He puts up his sword, lays a hand on their head, and says one word.
func anim_laying_on_of_hands(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	d.reacting = true
	var near := d.position.x - dir * (22.0 + d.front_pad)
	for k in 2:
		a.set_pose("ready", {"bash": -0.4, "lean": -6})
		await wait(9 - k * 2)
		if (near - a.position.x) * dir > 0.0:
			a.position.x = near
		a.set_pose("ready", {"bash": 1.0, "lean": 22, "stance": 12})
		_light_hit(a, d)
		sfx("block")
		fx.append({"type": "parry", "p": d.position + Vector2(-dir * 8, -24 - _tall(d) * 0.5), "life": 1.0, "age": 0.0})
		d.set_pose("hurt", {"lean": -24})
		shake = 4.0
		await wait(13)
	fx.append({"type": "dizzy", "f": d, "dy": -36.0 - _tall(d), "life": 1.0, "age": 0.0})
	d.set_pose("hurt", {"crouch": 8, "lean": 16})
	await wait(16)
	a.set_pose("idle", {"noweapon": true})
	sfx("click", 0.8)
	await wait(14)
	# the hand comes down, gently
	for i in 12:
		var f := (i + 1) / 12.0
		a.set_pose("idle", {"noweapon": true, "arm": lerpf(-70.0, 4.0, f), "lean": 4.0 + f * 12.0})
		await wait(1)
	var spot := {"type": "spotlight", "p": d.position, "on": 0.0, "life": 1.0, "age": 0.0}
	fx.append(spot)
	sfx("miracle")
	for i in 30:
		spot["on"] = (i + 1) / 15.0
		if i % 3 == 0:
			_holy_sparks(d.position + Vector2(rng.randf_range(-12, 12), -rng.randf_range(20, 60)), 2)
		await wait(1)
	_callout("REPENT.", a.position + Vector2(0, -66), DAWN_COL)
	await wait(34)
	sfx("purge")
	for i in 3:
		fx.append({"type": "pillar", "x": d.position.x + (i - 1) * 9.0, "life": 1.0, "age": 0.0})
	fx.append({"type": "holycross", "p": d.position + Vector2(0, -24 - _tall(d) * 0.5), "life": 1.0, "age": 0.0})
	fx.append({"type": "kiring", "p": d.position + Vector2(0, -20), "r": 4.0, "life": 1.0, "age": 0.0})
	_embers(d.position + Vector2(0, -16), 26, 14.0, DAWN_COL)
	impact(a, d, true)
	d.reacting = true
	shake = 9.0
	d.set_pose("hurt", {"lean": -34})
	await wait(26)
	for i in 12:
		spot["on"] = 2.0 * (1.0 - (i + 1) / 12.0)
		await wait(1)
	spot["life"] = 0.0
	a.glint = 1.0
	await _crit_done(a, d)


# ---- the magitek trooper ----


const TROOPER_COL := Color(1.0, 0.45, 0.3)


## One bolt out of the magitek gun, from the muzzle toward `to`, `speed` pixels
## a frame; returns its fx, so the caller can wait for it to arrive.
func _mt_bolt(a: Fighter, to: Vector2, speed: float, big: bool) -> Dictionary:
	var m := _whip_tip(a)
	var e := {"type": "mtbolt", "p": m, "v": (to - m).normalized() * speed * 60.0, "col": TROOPER_COL, "big": big, "life": 1.0, "age": 0.0}
	fx.append(e)
	sfx("gun", 0.8 if big else 1.25, 2.0 if big else -3.0)
	_embers(m, 2, 2.0, TROOPER_COL)
	return e


## The trooper's ordinary shot: the gun comes up, whines, and lets off three
## bolts, the last of them the one that counts.
func _trooper_burst(a: Fighter, d: Fighter, outcome: String) -> void:
	var dir := a.facing
	sfx("click", 1.2)
	for i in 14:
		a.set_pose("aim", {"scan": 1.0, "charge": (i + 1) / 14.0})
		await wait(1)
	var aim := d.position + Vector2(0, -19 - _tall(d) * 0.6)
	var last := {}
	for k in 3:
		last = _mt_bolt(a, aim + Vector2(0, (k - 1) * 3.0), 8.0, false)
		a.set_pose("aim", {"scan": 1.0, "charge": 0.3, "lean": -7, "sword": -4})
		if outcome == "miss" and k == 1:
			_dodge(d, _away(a, d))
		await wait(3)
		a.set_pose("aim", {"scan": 1.0, "charge": 0.8})
		await wait(3)
	while (aim.x - float(last["p"].x)) * dir > 8.0 and last["life"] > 0.0:
		await wait(1)
	if outcome != "miss":
		last["life"] = 0.0
		_embers(aim, 8, 4.0, TROOPER_COL)
		impact(a, d, false)
	_mk_vent(_whip_tip(a), Vector2(dir * 6.0, -14.0), 1.6, false)
	await wait(12)
	a.set_pose("ready")
	await wait(6)


## Trooper far critical: the visor lights up and a targeting ring goes hunting
## over the field. It finds the foe, locks, locks and locks again; then the
## pack opens and everything in it comes over at once, and one from the gun.
## (exchange() plays the crit charge-up before a ranged critical.)
func anim_seeker_swarm(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	a.set_pose("ready", {"scan": 1.0})
	_callout("SCANNING...", a.position + Vector2(0, -66), TROOPER_COL)
	var c := d.position + Vector2(0, -21 - _tall(d) * 0.6)
	var ring := {"type": "reticle", "p": a.position + Vector2(dir * 30, -60), "r": 24.0, "lock": 0, "life": 1.0, "age": 0.0}
	fx.append(ring)
	for q: Vector2 in [Vector2(W * 0.5, 44.0), Vector2(d.position.x - dir * 30.0, GROUND - 8.0), c + Vector2(dir * 12.0, -38.0), c]:
		var from: Vector2 = ring["p"]
		for i in 12:
			ring["p"] = from.lerp(q, smoothstep(0.0, 1.0, (i + 1) / 12.0))
			await wait(1)
		sfx("click", 1.4, 2.0)
		await wait(8)
	a.set_pose("aim", {"scan": 1.0})
	d.reacting = true
	d.set_pose("ready", {"lean": -10})
	for k in 3:
		ring["lock"] = k + 1
		sfx("click", 1.6 + k * 0.2, 6.0)
		for i in 7:
			ring["r"] = 24.0 - (k + (i + 1) / 7.0) * 4.0
			await wait(1)
		await wait(5)
	_callout("ALL TUBES - FIRE!", a.position + Vector2(0, -66), TROOPER_COL)
	await wait(24)
	# the pack empties itself
	var n := 9
	for i in n + 3:
		if i < n:
			var from := _pack_pt(a) + Vector2(0, -8)
			var bend := Vector2(lerpf(from.x, c.x, 0.25 + (i % 3) * 0.2), from.y - 46.0 - (i % 4) * 14.0)
			var to := c + Vector2(rng.randf_range(-7, 7), rng.randf_range(-12, 12))
			fx.append({"type": "orb", "a": from, "b": bend, "c": to, "dur": 0.42, "big": false, "col": TROOPER_COL, "life": 1.0, "age": 0.0})
			_mk_vent(from, Vector2(-dir * 14.0, -10.0), 1.8, true)
			sfx("throw", 1.4)
			a.set_pose("aim", {"scan": 1.0, "crouch": 3 + i % 2})
		await wait(5)
		if i >= 4:
			_light_hit(a, d)
			_embers(c + Vector2(rng.randf_range(-8, 8), rng.randf_range(-12, 12)), 5, 4.0, TROOPER_COL)
			d.set_pose("hurt", {"lean": -12 - (i % 3) * 6})
	for i in 16:
		a.set_pose("aim", {"scan": 1.0, "charge": (i + 1) / 16.0, "crouch": 4})
		await wait(1)
	var beam := {"type": "beam", "a": _whip_tip(a), "b": c, "w": 5.0, "col": TROOPER_COL, "hold": true, "life": 1.0, "age": 0.0}
	fx.append(beam)
	sfx("gun", 0.6, 3.0)
	sfx("boom", 0.9)
	a.set_pose("aim", {"scan": 1.0, "charge": 1.0, "lean": -14, "sword": -3})
	ring["life"] = 0.0
	impact(a, d, true)
	d.reacting = true
	shake = 9.0
	d.set_pose("hurt", {"lean": -34})
	_embers(c, 20, 10.0, TROOPER_COL)
	for i in 10:
		beam["a"] = _whip_tip(a)
		beam["w"] = 5.0 * (1.0 - i / 12.0)
		await wait(1)
	beam["hold"] = false
	for i in 4:
		_mk_vent(_pack_pt(a) + Vector2(0, -8), Vector2(-dir * rng.randf_range(4, 24), -rng.randf_range(14, 34)), 2.2, false)
	await wait(22)
	await _crit_done(a, d)


## Trooper close critical: too close, so he goes up. The jets lift him over the
## foe's head, where the gun's own recoil holds him while he empties it
## straight down; he comes down behind them and fires the last one without
## turning round (with no room there, he drops back on the near side).
func anim_jump_jets(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	a.set_pose("crouch_low", {"sword": 60, "arm": 60, "scan": 1.0})
	_callout("TOO CLOSE.", a.position + Vector2(0, -66), TROOPER_COL)
	await wait(24)
	sfx("fire", 0.8)
	shake = 4.0
	_dust(a.position)
	d.reacting = true
	var x0 := a.position.x
	var over := d.position.x - dir * 2.0
	var high := GROUND - 64.0 - _tall(d)
	for i in 26:
		var f := smoothstep(0.0, 1.0, (i + 1) / 26.0)
		a.position = Vector2(lerpf(x0, over, f * f), lerpf(GROUND, high, sqrt(f)))
		a.set_pose("aim", {"jet": 1.0, "scan": 1.0, "sword": lerpf(0.0, 90.0, f), "lean": 8.0 * (1.0 - f), "stance": 3, "crouch": 2})
		if i % 2 == 0:
			_mk_vent(_pack_pt(a) + Vector2(0, 18), Vector2(rng.randf_range(-8, 8), 30.0), 1.8, true)
		await wait(1)
	d.set_pose("ready", {"lean": -20})
	_callout("...", d.position + Vector2(dir * 24, -40 - _tall(d)), Color.WHITE)
	await wait(14)
	for k in 8:
		a.set_pose("aim", {"jet": 0.5, "scan": 1.0, "sword": 90 + (k % 3 - 1) * 7, "charge": 1.0, "stance": 3, "crouch": 3})
		var to := Vector2(d.position.x + (k % 3 - 1) * 5.0, GROUND - 22.0 - _tall(d))
		var b := _mt_bolt(a, to, 7.0, false)
		a.position.y = high - 3.0
		await wait(3)
		b["life"] = 0.0
		_light_hit(a, d)
		_embers(to, 4, 4.0, TROOPER_COL)
		d.set_pose("hurt", {"crouch": 3 + k % 3, "lean": -8 + (k % 2) * 12})
		a.position.y = high
		a.set_pose("aim", {"jet": 1.0, "scan": 1.0, "sword": 90, "stance": 3, "crouch": 2})
		await wait(3)
	# and down, on the far side if there is one
	var off := 34.0 + d.front_pad
	var far_x := d.position.x + dir * off
	var past := far_x > 18.0 and far_x < W - 18.0
	var land := far_x if past else d.position.x - dir * off
	for i in 14:
		var f := (i + 1) / 14.0
		a.position = Vector2(lerpf(over, land, f), lerpf(high, GROUND, f * f))
		a.set_pose("aim", {"jet": 1.0 - f, "scan": 1.0, "sword": 70, "stance": 4, "crouch": 2})
		await wait(1)
	a.position = Vector2(land, GROUND)
	sfx("thud", 0.8)
	shake = 5.0
	_dust(a.position)
	a.set_pose("aim", {"crouch": 7, "stance": 10, "sword": 50})
	await wait(18)
	var back := {"sword": 180.0, "lean": 0} if past else {}
	for i in 16:
		a.set_pose("aim", back.merged({"charge": minf(1.0, (i + 1) / 12.0), "scan": 1.0}))
		await wait(1)
	var aim := d.position + Vector2(0, -20 - _tall(d) * 0.5)
	var shot := _mt_bolt(a, aim, 9.0, true)
	await wait(3)
	shot["life"] = 0.0
	impact(a, d, true)
	d.reacting = true
	shake = 9.0
	_embers(aim, 22, 8.0, TROOPER_COL)
	fx.append({"type": "kiring", "p": aim, "r": 4.0, "life": 1.0, "age": 0.0})
	d.set_pose("hurt", {"lean": 26 if past else -34})
	await wait(20)
	if past:
		a.facing = -dir
		a.set_pose("aim")
		await wait(1)
	_mk_vent(_whip_tip(a), Vector2(a.facing * 4.0, -16.0), 2.0, true)
	await wait(10)
	await _crit_done(a, d)


# ---- the Agojie, the Shotelai, the Chasqui, the Maasai warrior and the Ta-Seti ----


const AGOJIE_COL := Color(0.6, 0.8, 1.0)
const SHOTEL_COL := Color(1.0, 0.85, 0.45)
const CHASQUI_COL := Color(1.0, 0.7, 0.35)
const MAASAI_COL := Color(1.0, 0.5, 0.4)
const TASETI_COL := Color(1.0, 0.82, 0.4)


## Runs a along the ground to x, "speed" pixels a frame.
func _run_to(a: Fighter, x: float, speed: float, extra: Dictionary = {}) -> void:
	var k := 0
	while absf(x - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, x, speed)
		a.set_pose("run" if (k / 3) % 2 == 0 else "run2", extra)
		k += 1
		await wait(1)


## Leaves and thorns knocked off the Agojie's wall at p.
func _thorn_bits(p: Vector2, n: int) -> void:
	for i in n:
		fx.append({"type": "spark", "p": p + Vector2(rng.randf_range(-7, 7), rng.randf_range(-5, 5)), "v": Vector2(rng.randf_range(-60, 60), -rng.randf_range(0, 60)),
			"col": Color(0.5, 0.62, 0.28) if i % 2 == 0 else Color(0.75, 0.62, 0.42), "life": 1.0, "age": 0.0})


## Agojie far critical: a wall of acacia thorn heaves up in front of the foe,
## who feels quite safe behind it. She trained on these. She goes up it
## barefoot, stands on the top, and comes down on them machete first.
func anim_wall_of_thorns(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready")
	var land := d.position.x - dir * _reach(a, d)
	var wx := land - dir * 10.0
	var wall := {"type": "thornwall", "x": wx, "grow": 0.0, "shake": 0.0, "life": 1.0, "age": 0.0}
	fx.append(wall)
	sfx("thud", 0.8)
	for i in 24:
		wall["grow"] = smoothstep(0.0, 1.0, (i + 1) / 24.0)
		shake = maxf(shake, 1.5)
		if i % 4 == 0:
			_earth_burst(wx, 3)
		await wait(1)
	d.reacting = true
	d.set_pose("idle", {"lean": -8})
	_callout("SAFE.", d.position + Vector2(0, -52 - _tall(d)), Color.WHITE)
	await wait(34)
	_callout("CONQUER OR DIE!", a.position + Vector2(0, -66), AGOJIE_COL)
	await wait(22)
	# straight at it, and straight up it
	a.trail = true
	await _run_to(a, wx - dir * 12.0, 7.0)
	var x0 := a.position.x
	for k in 4:
		for i in 5:
			var f := (k + (i + 1) / 5.0) / 4.0
			a.position = Vector2(lerpf(x0, wx, f), GROUND - 46.0 * f)
			a.set_pose("run" if k % 2 == 0 else "run2", {"rot": -24.0})
			await wait(1)
		sfx("hit", 1.5, -8.0)
		wall["shake"] = 1.0
		_thorn_bits(a.position, 5)
	a.trail = false
	a.set_pose("idle", {"arm": -70, "sword": -80})
	a.glint = 1.0
	d.set_pose("ready", {"lean": -24})
	await wait(22)
	_callout("...", d.position + Vector2(dir * 6, -52 - _tall(d)), Color.WHITE)
	await wait(20)
	a.trail = true
	sfx("whoosh", 1.1)
	for i in 12:
		var f := (i + 1) / 12.0
		a.position = Vector2(lerpf(wx, land, f), GROUND - 46.0 * (1.0 - f * f) - sin(f * PI) * 20.0)
		a.set_pose("jump" if i < 7 else "plunge", {"echo": 1})
		await wait(1)
	a.position = Vector2(land, GROUND)
	a.set_pose("slash", {"echo": 2})
	_arc(a, -120, 85, 24, Color.WHITE)
	a.trail = false
	impact(a, d, true)
	d.reacting = true
	d.set_pose("hurt", {"crouch": 7, "lean": -28})
	shake = 9.0
	_dust(a.position)
	await wait(20)
	for i in 16:
		wall["grow"] = 1.0 - (i + 1) / 16.0
		if i % 4 == 0:
			_thorn_bits(Vector2(wx, GROUND - 20.0), 4)
		await wait(1)
	wall["life"] = 0.0
	await _crit_done(a, d)


## Agojie close critical: she puts the machete away and takes out something
## longer. It unfolds, click by click, until the foe can see what it is: a
## razor the length of her leg. One shave; then she folds it up again.
func anim_great_razor(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("idle", {"noweapon": true})
	sfx("click", 0.7)
	await wait(16)
	var held := {"arm": 20, "sword": -40, "lean": 2}
	a.set_pose("ready", held.merged({"razor": 0.0}))
	_callout("HOLD STILL.", a.position + Vector2(0, -66), AGOJIE_COL)
	await wait(30)
	d.reacting = true
	for k in 3:
		for i in 5:
			a.set_pose("ready", held.merged({"razor": (k + (i + 1) / 5.0) / 3.0}))
			await wait(1)
		sfx("click", 1.1 - k * 0.15, 5.0)
		d.set_pose("ready", {"lean": -6 - k * 9})
		await wait(13)
	a.glint = 1.0
	sfx("shine", 1.2)
	_callout("GULP", d.position + Vector2(dir * 4, -52 - _tall(d)), Color.WHITE)
	await wait(30)
	for i in 14:
		a.set_pose("windup", {"razor": 1.0, "arm": -150, "sword": -165, "lean": -14.0 * (i + 1) / 14.0})
		await wait(1)
	await wait(8)
	var near := d.position.x - dir * (_reach(a, d) + 2.0)
	if (near - a.position.x) * dir > 0.0:
		a.position.x = near
	for i in 4:
		a.set_pose("slash", {"razor": 1.0, "arm": lerpf(-80.0, 20.0, i / 3.0), "sword": lerpf(-90.0, 14.0, i / 3.0)})
		await wait(1)
	sfx("swing", 0.7, 3.0)
	var cut := d.position + Vector2(0, -24 - _tall(d))
	fx.append({"type": "slice", "p": cut, "len": 92.0, "ang": 0.14 * dir, "life": 1.0, "age": 0.0})
	dim = 0.85
	# nothing seems to have happened
	d.set_pose("ready")
	await wait(26)
	_callout("HM", d.position + Vector2(0, -52 - _tall(d)), Color.WHITE)
	await wait(24)
	for i in 8:
		a.set_pose("idle", {"razor": 1.0 - (i + 1) / 8.0, "arm": 30, "sword": -30})
		await wait(1)
	sfx("click", 0.8, 8.0)
	_callout("SNAP", a.position + Vector2(0, -62), AGOJIE_COL)
	impact(a, d, true)
	d.reacting = true
	d.set_pose("hurt", {"lean": -34, "crouch": 5})
	shake = 8.0
	_embers(cut, 14, 8.0, Color(1.0, 0.35, 0.3))
	await wait(34)
	await _crit_done(a, d)


## Shotelai far critical: he runs the foe down and goes straight past, and
## the hook of the blade takes them along. He hauls them over the field, swings
## them up over his head, and is there when they land (a foe too big to haul
## is hooked from one side and then the other instead).
func anim_hook_and_haul(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var face0 := d.facing
	var home := d.position.x
	await _crit_charge(a)
	_callout("COME ALONG!", a.position + Vector2(0, -66), SHOTEL_COL)
	a.set_pose("lowwind")
	await wait(22)
	a.trail = true
	if _hefty(d):
		await _hook_round(a, d)
	else:
		await _run_to(a, home - dir * 12.0, 8.0, {"bash": 0.4})
		d.reacting = true
		sfx("swing", 0.8)
		_light_hit(a, d)
		# on past them, the blade round their middle
		var far := W - 26.0 if dir > 0 else 26.0
		var k := 0
		while absf(far - a.position.x) > 0.5:
			a.position.x = move_toward(a.position.x, far, 5.0)
			d.position.x = a.position.x - dir * 15.0
			a.set_pose("run" if (k / 3) % 2 == 0 else "run2", {"arm": 170, "sword": 190, "bash": 0.5})
			d.set_pose("hurt", {"lean": 38, "crouch": 6, "stance": 12})
			if k % 3 == 0:
				_dust(d.position)
			k += 1
			await wait(1)
		# the heave, up and back the way they came
		sfx("whoosh", 0.8)
		var from := d.position
		var to := Vector2(W * 0.5, GROUND)
		a.facing = -dir
		for i in 22:
			var f := (i + 1) / 22.0
			a.set_pose("slash" if f > 0.35 else "windup", {"echo": 1, "bash": 0.3})
			d.position = from.lerp(to, f) + Vector2(0, -sin(f * PI) * 62.0)
			d.set_pose("hurt", {"rot": -300.0 * f})
			await wait(1)
		d.position = to
		d.facing = dir
		d.set_pose("hurt", {"crouch": 8, "lean": -30})
		_light_hit(a, d)
		d.reacting = true
		_dust(d.position)
		shake = 5.0
		sfx("thud")
		await wait(8)
		await _spring_to(a, to.x + dir * _reach(a, d), 34.0, 14)
		a.set_pose("windup")
		a.glint = 1.0
		await wait(10)
		a.set_pose("slash", {"echo": 3})
		_arc(a, -120, 80, 24, Color.WHITE)
	a.trail = false
	impact(a, d, true)
	d.reacting = true
	shake = 9.0
	_dust(d.position)
	await wait(26)
	if a.facing == dir:
		d.facing = face0
	await _crit_done(a, d)


## Hook and Haul against something too heavy to move: in from the front, over
## its back, hooked from behind, and back over again for the last blow (which
## the caller lands).
func _hook_round(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var off := _reach(a, d) + 2.0
	await _run_to(a, d.position.x - dir * off, 8.0, {"bash": 0.4})
	d.reacting = true
	for k in 3:
		a.set_pose("slash", {"echo": 2})
		_arc(a, -100, 70, 22, SHOTEL_COL)
		d.set_pose("hurt", {"lean": -14.0 if k % 2 == 0 else 14.0})
		if k == 2:
			return
		_light_hit(a, d)
		await wait(10)
		var x0 := a.position.x
		var x1 := clampf(d.position.x + a.facing * off, 16.0, W - 16.0)
		for i in 18:
			var f := (i + 1) / 18.0
			a.position = Vector2(lerpf(x0, x1, f), GROUND - sin(f * PI) * (46.0 + _tall(d)))
			a.set_pose("jump", {"rot": 360.0 * f})
			await wait(1)
		a.position = Vector2(x1, GROUND)
		a.facing = -a.facing
		a.set_pose("windup")
		_dust(a.position)
		await wait(7)


## Shotelai close critical: the foe gets behind a good stout wall of a shield.
## He raps on it, twice, to be sure. Then he remembers what the bend in the
## sword is for.
func anim_around_the_shield(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var near := d.position.x - dir * (_reach(a, d) + 3.0)
	if (near - a.position.x) * dir > 0.0:
		a.position.x = near
	d.reacting = true
	var sx := d.position.x - dir * (13.0 + d.front_pad)
	var guard := {"type": "bigshield", "p": Vector2(sx, GROUND + 1.0), "up": 0.0, "knock": 0.0, "facing": float(-dir), "life": 1.0, "age": 0.0}
	fx.append(guard)
	sfx("block", 0.8)
	for i in 8:
		guard["up"] = (i + 1) / 8.0
		d.set_pose("ready", {"crouch": 5, "lean": 4})
		await wait(1)
	await wait(14)
	for k in 2:
		a.set_pose("windup")
		await wait(9)
		a.set_pose("slash", {"sword": 20})
		sfx("parry")
		guard["knock"] = 1.0
		_callout("KNOCK", Vector2(sx - dir * 10.0, GROUND - 66.0 - k * 12.0), SHOTEL_COL)
		_sparks(Vector2(sx - dir * 4.0, GROUND - 24.0), -dir, 8)
		shake = 2.5
		await wait(15)
	_callout("HA!", d.position + Vector2(dir * 8, -54 - _tall(d)), Color.WHITE)
	a.set_pose("idle", {"lean": -2})
	await wait(34)
	_callout("...", a.position + Vector2(0, -62), SHOTEL_COL)
	await wait(34)
	# slowly, over the rim and round the back
	for i in 26:
		var f := smoothstep(0.0, 1.0, (i + 1) / 26.0)
		a.set_pose("thrust", {"arm": lerpf(-60.0, -34.0, f), "sword": lerpf(-70.0, 2.0, f), "lean": lerpf(0.0, 24.0, f)})
		await wait(1)
	a.glint = 1.0
	sfx("shine", 1.3)
	d.set_pose("ready", {"crouch": 5, "lean": 12})
	await wait(26)
	a.set_pose("windup", {"arm": -30, "sword": 40, "lean": -10, "echo": 2})
	_arc(a, -60, 80, 24, Color.WHITE)
	impact(a, d, true)
	d.reacting = true
	d.set_pose("hurt", {"lean": 34, "crouch": 6})
	shake = 8.0
	for i in 14:
		guard["up"] = 1.0 - (i + 1) / 14.0
		await wait(1)
	guard["life"] = 0.0
	await wait(18)
	await _crit_done(a, d)


## Chasqui far critical: he sounds the conch and runs the royal road: out of
## one side of the world and in at the other, once for each quarter of the
## empire, faster every time, and the foe is standing in the road.
func anim_royal_road(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var face0 := d.facing
	await _crit_charge(a)
	a.set_pose("idle", {"conch": true, "lean": -12, "arm": 110, "sword": 150})
	sfx("song", 0.45, 2.0)
	_callout("PUTUTUUU", a.position + Vector2(0, -68), CHASQUI_COL)
	for i in 36:
		if i % 9 == 0:
			_sound_ring(a.position + Vector2(dir * 12, -34), dir, 60.0, CHASQUI_COL)
		await wait(1)
	d.reacting = true
	d.set_pose("ready")
	a.trail = true
	var off := W + 24.0 if dir > 0 else -24.0
	var on := -24.0 if dir > 0 else W + 24.0
	for k in 4:
		_callout(["CHINCHAYSUYU!", "ANTISUYU!", "QULLASUYU!", "KUNTISUYU!"][k], Vector2(W * 0.5, 40.0 + k * 13.0), CHASQUI_COL)
		var struck := false
		var n := 0
		while (off - a.position.x) * dir > 0.5:
			a.position.x = move_toward(a.position.x, off, 7.0 + k * 2.5)
			var gap := (d.position.x - a.position.x) * dir
			if struck or gap > 26.0:
				a.set_pose("run" if (n / 2) % 2 == 0 else "run2")
			else:
				a.set_pose("through", {"echo": 2})
			if n % 4 == 0:
				_dust(a.position - Vector2(dir * 6, 0))
			if not struck and gap <= 8.0:
				struck = true
				_light_hit(a, d)
				_arc(a, -90, 60, 20, Color.WHITE)
				d.set_pose("hurt", {"lean": -16 + (k % 2) * 34})
				shake = 3.0 + k
			n += 1
			await wait(1)
		a.trail = false
		a.ghosts.clear()
		if k < 3:
			# the foe looks after him, and he is already behind them
			d.set_pose("ready")
			d.facing = dir if k % 2 == 0 else face0
			if k == 0:
				_callout("HUH", d.position + Vector2(0, -52 - _tall(d)), Color.WHITE)
			await wait(18 - k * 5)
		else:
			d.facing = face0
			d.set_pose("hurt", {"crouch": 6})
			await wait(26)
		a.position.x = on
		a.trail = true
	# the last lap ends here
	sfx("whoosh", 1.2)
	var stop := d.position.x - dir * _reach(a, d)
	await _run_to(a, stop - dir * 26.0, 12.0)
	await _spring_to(a, stop, 40.0, 12)
	a.set_pose("slash", {"echo": 3})
	_arc(a, -120, 85, 25, Color.WHITE)
	a.trail = false
	impact(a, d, true)
	d.reacting = true
	shake = 10.0
	for i in 6:
		for s in 3:
			fx.append({"type": "spark", "p": d.position + Vector2(0, -24), "v": Vector2.from_angle(i * TAU / 6.0) * (120.0 + s * 50.0), "col": CHASQUI_COL, "life": 1.0, "age": 0.0})
	fx.append({"type": "kiring", "p": d.position + Vector2(0, -24), "r": 4.0, "life": 1.0, "age": 0.0})
	await wait(26)
	await _crit_done(a, d)


## Chasqui close critical: a message, knotted in string, all the way from the
## capital. The foe cannot read it, so he reads it out for them.
func anim_special_delivery(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	d.reacting = true
	a.set_pose("idle", {"quipu": true, "lean": 8, "arm": 125, "sword": 165})
	_callout("MESSAGE FOR YOU!", a.position + Vector2(0, -68), CHASQUI_COL)
	sfx("shine", 1.2, -4.0)
	d.set_pose("idle")
	await wait(46)
	for k in 2:
		d.set_pose("ready", {"lean": 24, "crouch": 3})
		_callout("HMM" if k == 0 else "KNOTS...", d.position + Vector2(0, -54 - _tall(d)), Color.WHITE)
		await wait(30)
		d.set_pose("idle", {"lean": 12})
		await wait(14)
	a.set_pose("ready", {"quipu": true, "lean": 4, "arm": -40, "sword": -60})
	_callout("IT SAYS -", a.position + Vector2(0, -68), CHASQUI_COL)
	d.set_pose("ready", {"lean": 28, "crouch": 3})
	await wait(36)
	a.set_pose("windup", {"quipu": true})
	a.glint = 1.0
	await wait(16)
	var near := d.position.x - dir * _reach(a, d)
	if (near - a.position.x) * dir > 0.0:
		a.position.x = near
	a.set_pose("slash", {"echo": 3})
	_arc(a, -120, 80, 25, Color.WHITE)
	_callout("DUCK!", a.position + Vector2(dir * 10, -78), CHASQUI_COL)
	impact(a, d, true)
	d.reacting = true
	d.set_pose("hurt", {"crouch": 9, "lean": 20})
	shake = 9.0
	fx.append({"type": "kiring", "p": d.position + Vector2(0, -32 - _tall(d)), "r": 3.0, "life": 1.0, "age": 0.0})
	fx.append({"type": "dizzy", "f": d, "dy": -36.0 - _tall(d), "life": 1.0, "age": 0.0})
	await wait(40)
	a.set_pose("idle", {"conch": true, "lean": -8})
	sfx("song", 0.6)
	_callout("DELIVERED.", a.position + Vector2(0, -68), CHASQUI_COL)
	await wait(34)
	await _crit_done(a, d)


## Maasai far critical: the adumu, the jumping dance. Straight up and straight
## down, stiff as his spear, higher every time, until he goes up and does not
## come down; and then he does, on the foe, point first.
func anim_adumu(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var still := {"stance": 1, "crouch": 0, "lean": 0, "arm": 72, "sword": -86}
	a.set_pose("idle", still)
	await wait(12)
	for k in 4:
		var high: float = [16.0, 30.0, 50.0, 78.0][k]
		var n := 16 + k * 4
		_callout(["HOH", "HOH", "HOHH", "HOHHH!"][k], a.position + Vector2(0, -66 - k * 4), MAASAI_COL)
		sfx("whoosh", 1.3 - k * 0.1)
		for i in n:
			var f := (i + 1) / float(n)
			a.position.y = GROUND - 4.0 * f * (1.0 - f) * high
			a.set_pose("idle", still.merged({"hair": lerpf(-5.0, 6.0, f)}))
			await wait(1)
		a.position.y = GROUND
		a.set_pose("idle", still.merged({"crouch": 2}, true))
		shake = 1.5 + k * 1.3
		sfx("thud", 1.3 - k * 0.15)
		_dust(a.position)
		fx.append({"type": "tremor", "p": Vector2(a.position.x, GROUND + 2.0), "r": 4.0 + k * 3.0, "col": Color(0.85, 0.7, 0.5), "life": 1.0, "age": 0.0})
		await wait(7)
	d.reacting = true
	a.set_pose("idle", still.merged({"crouch": 7}, true))
	await wait(16)
	a.trail = true
	sfx("whoosh", 0.8, 4.0)
	for i in 18:
		a.position.y -= 12.0
		a.set_pose("idle", still)
		await wait(1)
	a.trail = false
	a.ghosts.clear()
	d.set_pose("ready", {"lean": -22})
	_callout("WHERE...", d.position + Vector2(0, -54 - _tall(d)), Color.WHITE)
	await wait(44)
	a.position = Vector2(d.position.x - dir * (15.0 + d.front_pad * 0.5), -60.0)
	a.trail = true
	sfx("whoosh", 0.6, 4.0)
	var low := GROUND - 14.0
	while a.position.y < low:
		a.position.y = move_toward(a.position.y, low, 17.0)
		a.set_pose("plunge", {"arm": 30, "sword": 72, "lean": 18})
		await wait(1)
	impact(a, d, true)
	d.reacting = true
	d.set_pose("hurt", {"crouch": 9, "lean": -30})
	shake = 10.0
	sfx("boom", 0.9)
	for i in 4:
		a.position.y = lerpf(low, GROUND, (i + 1) / 4.0)
		await wait(1)
	a.trail = false
	_dust(a.position)
	_dust(d.position)
	for s: float in [-1.0, 1.0]:
		fx.append({"type": "tremor", "p": Vector2(d.position.x + s * 8.0, GROUND + 2.0), "r": 8.0, "col": Color(0.85, 0.7, 0.5), "life": 1.0, "age": 0.0})
	a.set_pose("crouch_low", {"arm": 30, "sword": 60})
	await wait(22)
	# a step back, to give them both room
	await _spring_to(a, clampf(d.position.x - dir * _reach(a, d), 18.0, W - 18.0), 12.0, 10)
	await _crit_done(a, d)


## Maasai close critical: a warrior proves himself on a lion. There is no
## lion here, so he makes one: a mane on the foe will have to do. The club to
## stun it, the shield to turn it, the spear to finish.
func anim_lion_hunt(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready")
	_callout("I HUNT LIONS.", a.position + Vector2(0, -68), MAASAI_COL)
	await wait(44)
	d.reacting = true
	var mane := {"type": "lionmane", "f": d, "grow": 0.0, "life": 1.0, "age": 0.0}
	fx.append(mane)
	sfx("click", 0.8, 6.0)
	for i in 10:
		mane["grow"] = sin((i + 1) / 10.0 * PI * 0.62) / sin(PI * 0.62)
		await wait(1)
	d.set_pose("ready", {"lean": 0})
	await wait(24)
	_callout("...ROAR", d.position + Vector2(0, -66 - _tall(d)), Color(1.0, 0.8, 0.4))
	await wait(42)
	_callout("LION!", a.position + Vector2(0, -68), MAASAI_COL)
	a.set_pose("windup", {"club": true})
	await wait(16)
	a.set_pose("slash", {"noweapon": true})
	var from := a.position + Vector2(dir * 10, -32)
	var to := d.position + Vector2(-dir * 4, -36 - _tall(d))
	var club := {"type": "rungu", "p": from, "spin": float(dir), "pal": a.pal, "life": 1.0, "age": 0.0}
	fx.append(club)
	sfx("throw")
	for i in 9:
		var f := (i + 1) / 9.0
		club["p"] = from.lerp(to, f) - Vector2(0, sin(f * PI) * 8.0)
		await wait(1)
	_light_hit(a, d)
	sfx("thud", 1.5)
	_callout("BONK", to + Vector2(0, -34), Color.WHITE)
	d.set_pose("hurt", {"lean": -24})
	var v := Vector2(-dir * 1.6, -5.0)
	for i in 18:
		club["p"] = Vector2(club["p"]) + v
		v.y += 0.55
		if i == 8:
			a.set_pose("ready")
		await wait(1)
	club["life"] = 0.0
	# shield, shield, spear
	for k in 2:
		a.set_pose("ready", {"bash": -0.3, "lean": -4})
		await wait(7)
		var near := d.position.x - dir * (24.0 + d.front_pad)
		if (near - a.position.x) * dir > 0.0:
			a.position.x = near
		a.set_pose("ready", {"bash": 1.0, "lean": 22})
		_light_hit(a, d)
		sfx("block", 0.9)
		d.set_pose("hurt", {"lean": -14 - k * 12})
		shake = 3.0
		await wait(10)
	# back to a spear's length
	var back := d.position.x - dir * _reach(a, d)
	for i in 8:
		a.position.x = move_toward(a.position.x, back, 3.0)
		a.set_pose("thrust_wind")
		await wait(1)
	a.glint = 1.0
	await wait(14)
	a.set_pose("thrust", {"echo": 2})
	_streak_fx(d.position + Vector2(-dir * 8, -22 - _tall(d) * 0.5), 44.0)
	impact(a, d, true)
	d.reacting = true
	d.set_pose("hurt", {"lean": -34, "crouch": 6})
	shake = 9.0
	fx.append({"type": "roar", "p": d.position + Vector2(-dir * 6, -38 - _tall(d)), "facing": -dir, "life": 1.0, "age": 0.0})
	await wait(26)
	for i in 10:
		mane["grow"] = 1.0 - (i + 1) / 10.0
		await wait(1)
	mane["life"] = 0.0
	await _crit_done(a, d)


## One of the Ta-Seti's arrows, loosed from p at v; returns its fx.
func _seti_arrow(a: Fighter, p: Vector2, v: Vector2) -> Dictionary:
	var e := {"type": "arrow", "p": p, "v": v, "dirv": v.normalized(), "facing": float(a.facing), "power": false, "pal": a.pal, "life": 1.0, "age": 0.0}
	fx.append(e)
	return e


## Stops every falling arrow in the list that has reached the ground there.
func _stick_arrows(list: Array) -> void:
	for e in list:
		if e["v"] != Vector2.ZERO and float(e["p"].y) >= GROUND - 1.0:
			e["p"].y = GROUND + 1.0
			e["v"] = Vector2.ZERO


## The Ta-Seti's power shot, aimed "high" pixels above the chest: looses it
## and returns as it arrives.
func _seti_shot(a: Fighter, d: Fighter, high: float) -> void:
	var dir := a.facing
	var from := _whip_tip(a)
	var to := d.position + Vector2(-dir * 4, -21 - _tall(d) * 0.8 - high)
	a.set_pose("aim", {"draw": 0.0, "nock": false})
	var e := _seti_arrow(a, from, (to - from).normalized() * 640.0)
	e["power"] = true
	e["glow"] = Color(1.0, 0.85, 0.4, 0.5)
	while (to.x - float(e["p"].x)) * dir > 10.0 and e["life"] > 0.0:
		_streak_fx(Vector2(e["p"]) - Vector2(dir * 10, 0), 22.0)
		await wait(1)
	e["life"] = 0.0


## Ta-Seti far critical: she names her country, and it stands up behind her,
## rank on rank of bowmen. They loose together, the sky goes dark, and then it
## all comes down. (exchange() plays the crit charge-up before a bow's
## critical.)
func anim_land_of_the_bow(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	a.set_pose("ready", {"sword": -70, "lean": -4})
	_callout("TA-SETI!", a.position + Vector2(0, -68), TASETI_COL)
	var line := {"type": "bowline", "x": a.position.x - dir * 4.0, "facing": float(dir), "rise": 0.0, "draw": 0.0, "life": 1.0, "age": 0.0}
	fx.append(line)
	sfx("charge", 0.7)
	for i in 40:
		line["rise"] = smoothstep(0.0, 1.0, (i + 1) / 40.0)
		if i % 12 == 0:
			shake = maxf(shake, 2.0)
			sfx("thud", 0.9, -4.0)
		await wait(1)
	await wait(12)
	for i in 22:
		var f := (i + 1) / 22.0
		line["draw"] = f
		a.set_pose("aim", {"sword": -58, "draw": f, "lean": -8})
		await wait(1)
	a.glint = 1.0
	d.reacting = true
	d.set_pose("ready", {"lean": -14})
	await wait(16)
	_callout("LOOSE!", a.position + Vector2(0, -74), TASETI_COL)
	line["draw"] = 0.0
	a.set_pose("aim", {"sword": -58, "draw": 0.0, "nock": false, "lean": -8})
	var up := Vector2.from_angle(deg_to_rad(-58.0)) * Vector2(dir, 1)
	for k in 3:
		for i in 6:
			_seti_arrow(a, Vector2(a.position.x + dir * (14.0 - i * 13.0), GROUND - 30.0 - (i % 2) * 8.0 - k * 5.0), up * 560.0)
		sfx("arrow", 0.9 + k * 0.1)
		await wait(4)
	for i in 24:
		dim = lerpf(dim, 0.85, 0.15)
		line["rise"] = 1.0 - (i + 1) / 24.0
		await wait(1)
	line["life"] = 0.0
	d.set_pose("ready", {"lean": -26})
	_callout("OH NO", d.position + Vector2(0, -54 - _tall(d)), Color.WHITE)
	await wait(24)
	var down := Vector2.from_angle(deg_to_rad(66.0)) * Vector2(dir, 1)
	var rain: Array = []
	for i in 64:
		if i < 40:
			var gx := d.position.x + (rng.randf_range(-6.0, 6.0) if i % 4 == 0 else rng.randf_range(-44.0, 44.0))
			rain.append(_seti_arrow(a, Vector2(gx, GROUND + 1.0) - down * 175.0, down * 620.0))
		_stick_arrows(rain)
		if i > 14 and i < 54 and i % 5 == 0:
			_light_hit(a, d)
			d.set_pose("hurt", {"lean": -10 - (i % 3) * 8, "crouch": 3 + i % 4})
			shake = maxf(shake, 3.0)
		await wait(1)
	# and one more, from her
	a.set_pose("aim", {"draw": 1.0})
	a.glint = 1.0
	await wait(22)
	await _seti_shot(a, d, 0.0)
	impact(a, d, true)
	d.reacting = true
	d.set_pose("hurt", {"lean": -34})
	shake = 8.0
	_embers(d.position + Vector2(0, -20), 16, 8.0, TASETI_COL)
	await wait(28)
	for e in rain:
		e["life"] = 0.0
	await _crit_done(a, d)


## Ta-Seti close critical: old travellers called her people the pupil
## smiters. A look down the arrow, very close; a breath; and then they see why.
func anim_pupil_smiter(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	a.set_pose("aim", {"draw": 0.3})
	_callout("LOOK AT ME.", a.position + Vector2(0, -68), TASETI_COL)
	await wait(40)
	var eye := {"type": "eyeband", "open": 0.0, "lid": 1.0, "iris": 1.0, "facing": float(dir), "skin": a.pal["skin"], "life": 1.0, "age": 0.0}
	fx.append(eye)
	sfx("whoosh", 0.7)
	for i in 10:
		eye["open"] = smoothstep(0.0, 1.0, (i + 1) / 10.0)
		a.set_pose("aim", {"draw": 0.3 + 0.07 * (i + 1)})
		await wait(1)
	for i in 12:
		eye["lid"] = 1.0 - smoothstep(0.0, 1.0, (i + 1) / 12.0)
		await wait(1)
	await wait(22)
	# narrowing on the mark
	sfx("shine", 1.5)
	for i in 26:
		var f := (i + 1) / 26.0
		eye["iris"] = 1.0 - f
		eye["lid"] = f * 0.42
		await wait(1)
	await wait(18)
	for i in 6:
		eye["open"] = 1.0 - (i + 1) / 6.0
		await wait(1)
	eye["life"] = 0.0
	d.reacting = true
	d.set_pose("ready", {"lean": -8})
	_callout("!", d.position + Vector2(0, -54 - _tall(d)), Color.WHITE)
	a.glint = 1.0
	await wait(14)
	await _seti_shot(a, d, 12.0)
	impact(a, d, true)
	d.reacting = true
	d.set_pose("hurt", {"lean": -38})
	shake = 9.0
	var head := d.position + Vector2(0, -35 - _tall(d))
	fx.append({"type": "kiring", "p": head, "r": 3.0, "life": 1.0, "age": 0.0})
	fx.append({"type": "slice", "p": head, "len": 68.0, "life": 1.0, "age": 0.0})
	_embers(head, 12, 5.0, TASETI_COL)
	await wait(24)
	_callout("MY EYE!", d.position + Vector2(0, -58 - _tall(d)), Color.WHITE)
	d.set_pose("hurt", {"crouch": 6, "lean": 18})
	await wait(34)
	await _crit_done(a, d)


# ---- the Luchador, the shark-tooth warrior, the Falxman, the Hwarang and the Nihang ----


const LUCHA_COL := Color(1.0, 0.8, 0.3)
const REEF_COL := Color(0.5, 0.9, 0.9)
const DACIA_COL := Color(1.0, 0.6, 0.4)
const HWARANG_COL := Color(1.0, 0.7, 0.85)
const NIHANG_COL := Color(0.6, 0.78, 1.0)


## The Luchador in melee: an open-handed chop across the chest; from low, a
## dropkick, both boots.
func _lucha_strike(a: Fighter, d: Fighter, outcome: String) -> void:
	if a.stance == "low":
		a.set_pose("lowwind", {"kick": 0.0, "crouch": 7})
		if outcome == "miss":
			_dodge(d, _away(a, d))
		await wait(5)
		for i in 5:
			a.position.y = GROUND - 13.0 * sin((i + 1) / 5.0 * PI * 0.5)
			a.set_pose("plunge", {"kick": 1.0, "kang": -14.0, "rot": -38.0 * (i + 1) / 5.0, "lean": -10, "echo": 1})
			await wait(1)
		_streak_fx(a.position + Vector2(a.facing * 16, -14), 18.0)
		if outcome != "miss":
			impact(a, d, false)
		await wait(5)
		for i in 5:
			a.position.y = GROUND - 13.0 * (1.0 - (i + 1) / 5.0)
			await wait(1)
		a.position.y = GROUND
		_dust(a.position)
		a.set_pose("slash", {"crouch": 6, "lean": 10})
		a.stance = "high"
		await wait(9)
		return
	var windup: int = {"neutral": 8, "dodged": 6, "high": 4}.get(a.stance, 8)
	a.set_pose("windup", {"arm": -165, "lean": -16})
	if outcome == "miss":
		_dodge(d, _away(a, d))
	await wait(windup)
	a.set_pose("slash", {"arm": 8, "lean": 26, "echo": 2})
	_arc(a, -70, 30, 17, Color.WHITE)
	if outcome != "miss":
		impact(a, d, false)
	a.stance = "low"
	await wait(14)


## One of the ring's corner posts at x, its ropes running off to "side".
func _ring_corner(x: float, side: int) -> Dictionary:
	var e := {"type": "ringpost", "x": x, "side": float(side), "rise": 0.0, "dip": 0.0, "life": 1.0, "age": 0.0}
	fx.append(e)
	return e


## Luchador far critical: two corners of a ring come up out of the ground. He
## is up on the top rope in one jump, and off it clean out of the picture. What
## comes back down is a comet.
func anim_top_rope(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var cx := 18.0 if dir > 0 else W - 18.0
	var posts: Array[Dictionary] = [_ring_corner(cx, -dir), _ring_corner(W - cx, dir)]
	sfx("thud", 0.8)
	_earth_burst(cx, 5)
	_earth_burst(W - cx, 5)
	# up onto the top rope as it rises
	var x0 := a.position.x
	for i in 16:
		var f := (i + 1) / 16.0
		for e in posts:
			e["rise"] = minf(1.0, f * 1.5)
		a.position = Vector2(lerpf(x0, cx, f), GROUND - 45.0 * f - sin(f * PI) * 24.0)
		a.set_pose("jump", {"lean": 6})
		await wait(1)
	posts[0]["dip"] = 1.0
	sfx("light", 0.7)
	a.set_pose("idle", {"armsup": true, "arm": -62, "lean": -2, "stance": 3, "crouch": 0})
	_callout("EL COMETA!", a.position + Vector2(0, -64), LUCHA_COL)
	await wait(18)
	a.set_pose("idle", {"crouch": 7, "lean": 14, "arm": 110})
	await wait(6)
	a.trail = true
	posts[0]["dip"] = 1.0
	sfx("whoosh", 1.0, 4.0)
	while a.position.y > -50.0:
		a.position += Vector2(dir * 2.4, -13.0)
		a.set_pose("jump", {"lean": 10, "armsup": true, "arm": -80, "kick": 0.0})
		await wait(1)
	a.trail = false
	a.ghosts.clear()
	var sky := Vector2(clampf(d.position.x - dir * 120.0, 16.0, W - 16.0), 26.0)
	fx.append({"type": "kiring", "p": sky, "r": 2.0, "life": 1.0, "age": 0.0})
	sfx("shine", 1.5)
	await wait(14)
	# and down
	var to := d.position + Vector2(-dir * (8.0 + d.front_pad * 0.5), -16.0 - _tall(d) * 0.6)
	var from := sky + Vector2(-dir * 40.0, -60.0)
	var fire := {"type": "luchacomet", "p": from, "v": to - from, "life": 1.0, "age": 0.0}
	fx.append(fire)
	sfx("fire", 0.8, 3.0)
	for i in 22:
		var f := (i + 1) / 22.0
		var p := from.lerp(to, f * f)
		a.position = p + Vector2(0, 13.0 * Fighter.S)
		a.set_pose("charge", {"rot": 62.0, "lean": 20, "arm": -30, "armsup": true, "stance": 2, "crouch": 0})
		fire["p"] = p
		await wait(1)
	fire["life"] = 0.0
	impact(a, d, true)
	d.reacting = true
	d.set_pose("hurt", {"crouch": 9, "lean": -34})
	shake = 12.0
	flash = 1.0
	sfx("boom")
	_embers(to, 26, 14.0)
	_earth_burst(d.position.x, 16)
	for s: float in [-1.0, 1.0]:
		fx.append({"type": "tremor", "p": Vector2(d.position.x + s * 8.0, GROUND + 2.0), "r": 8.0, "col": LUCHA_COL, "life": 1.0, "age": 0.0})
	await wait(4)
	# he bounces off them and lands on his feet, and the ring goes
	var b0 := a.position
	var bx := clampf(d.position.x - dir * _reach(a, d), 18.0, W - 18.0)
	for i in 16:
		var f := (i + 1) / 16.0
		a.position = Vector2(lerpf(b0.x, bx, f), lerpf(b0.y, GROUND, f) - sin(f * PI) * 26.0)
		a.set_pose("jump", {"rot": 62.0 - 422.0 * f})
		for e in posts:
			e["rise"] = 1.0 - f
		await wait(1)
	for e in posts:
		e["life"] = 0.0
	a.position = Vector2(bx, GROUND)
	_dust(a.position)
	a.set_pose("idle", {"armsup": true, "arm": -62, "lean": -4})
	await wait(10)
	await _crit_done(a, d)


## Luchador close critical: he gets his arms round the foe and jumps, and both
## of them go straight off the top of the screen. They come back down the same
## way, upside down and on fire, foe first. (A foe too big to lift gets used as
## the springboard, and then landed on.)
func anim_comet_suplex(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var home := d.position.x
	var big := _hefty(d) or _tall(d) > 0.0 or d.front_pad >= 8.0
	await _crit_charge(a)
	var back := clampf(home - dir * _reach(a, d), 18.0, W - 18.0)
	# in, and a good tight hold
	var from := a.position.x
	var hold := home - dir * (8.0 + (d.front_pad if big else 0.0))
	for i in 5:
		a.position.x = lerpf(from, hold, (i + 1) / 5.0)
		a.set_pose("thrust", {"arm": 10, "lean": 24, "crouch": 3})
		await wait(1)
	d.reacting = true
	_light_hit(a, d)
	a.set_pose("thrust", {"arm": 4, "lean": 16, "crouch": 8})
	d.set_pose("hurt", {"lean": 8, "crouch": 6})
	await wait(10)
	# up
	sfx("whoosh", 0.8, 4.0)
	sfx("thud", 0.8)
	_dust(Vector2(home, GROUND))
	_earth_burst(home, 8)
	shake = 5.0
	a.trail = true
	if big:
		d.set_pose("hurt", {"lean": -14, "crouch": 9})
	while a.position.y > -50.0:
		a.position.y -= 13.0
		if big:
			a.set_pose("jump", {"lean": 10, "armsup": true, "arm": -80})
		else:
			d.position = Vector2(a.position.x + dir * 8.0, a.position.y - 3.0)
			a.set_pose("thrust", {"arm": 4, "lean": -6, "crouch": 0, "stance": 3})
			d.set_pose("hurt", {"lean": 4, "stance": 3})
		await wait(1)
	a.trail = false
	a.ghosts.clear()
	var sky := Vector2(home - dir * 4.0, 28.0)
	fx.append({"type": "kiring", "p": sky, "r": 2.0, "life": 1.0, "age": 0.0})
	sfx("shine", 1.5)
	await wait(8)
	# and down, head first, the fire streaming off their boots
	var land := GROUND - (_tall(d) + 20.0 if big else 0.0)
	var fire := {"type": "luchacomet", "p": Vector2(sky.x, -60.0), "v": Vector2(0, 1), "life": 1.0, "age": 0.0}
	fx.append(fire)
	sfx("fire", 0.8, 3.0)
	for i in 20:
		var f := (i + 1) / 20.0
		var y := lerpf(-20.0, land, f * f)
		a.position = Vector2(sky.x - dir * (0.0 if big else 4.0), y)
		if big:
			a.set_pose("charge", {"rot": 90.0, "lean": 10, "arm": -30, "armsup": true, "stance": 2, "crouch": 0})
		else:
			a.set_pose("thrust", {"rot": -180.0, "arm": 4, "lean": 0, "crouch": 0, "stance": 3})
			d.position = Vector2(sky.x + dir * 4.0, y)
			d.set_pose("hurt", {"rot": 180.0, "lean": 0, "stance": 3})
		fire["p"] = Vector2(sky.x, y - 36.0)
		await wait(1)
	fire["life"] = 0.0
	impact(a, d, true)
	d.reacting = true
	if big:
		d.set_pose("hurt", {"crouch": 9, "lean": -30})
	else:
		d.set_pose("hurt", {"rot": 180.0, "lean": 0, "stance": 3})
	shake = 12.0
	flash = 1.0
	sfx("boom")
	_embers(Vector2(home, GROUND - 10.0), 26, 14.0)
	_earth_burst(home, 18)
	for s: float in [-1.0, 1.0]:
		fx.append({"type": "tremor", "p": Vector2(home + s * 8.0, GROUND + 2.0), "r": 8.0, "col": LUCHA_COL, "life": 1.0, "age": 0.0})
	await wait(14)
	# he rolls off one way, and they topple the other
	var a0 := a.position
	var d0 := d.position
	for i in 14:
		var f := (i + 1) / 14.0
		a.position = Vector2(lerpf(a0.x, back, f), lerpf(a0.y, GROUND, f) - sin(f * PI) * 18.0)
		a.set_pose("jump", {"rot": (90.0 if big else -180.0) * (1.0 - f)})
		if not big:
			d.position.x = lerpf(d0.x, home, f)
			d.set_pose("hurt", {"rot": 180.0 * (1.0 - f), "lean": -10, "crouch": 4})
		await wait(1)
	a.position = Vector2(back, GROUND)
	d.position = Vector2(home, GROUND)
	_dust(a.position)
	a.set_pose("idle", {"armsup": true, "arm": -62, "lean": -4})
	await wait(10)
	await _crit_done(a, d)


## Shark-tooth warrior far critical: the tide comes in, knee deep, and he goes
## under it. A fin runs straight at the foe, and sinks. Then the shark, up from
## below; and as it falls back, the man, sword first.
func anim_in_the_water(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var top := GROUND - 13.0
	var sea := {"type": "flood", "top": GROUND + 8.0, "life": 1.0, "age": 0.0}
	fx.append(sea)
	sfx("water", 0.8)
	# in comes the tide, and in he goes
	var x0 := a.position.x
	for i in 18:
		sea["top"] = lerpf(GROUND + 8.0, top, smoothstep(0.0, 1.0, (i + 1) / 10.0))
		if i >= 8:
			var f := (i - 7) / 10.0
			a.position = Vector2(x0 + dir * 22.0 * f, GROUND - sin(f * PI) * 26.0 + 34.0 * f * f)
			a.set_pose("plunge", {"rot": 110.0 * f, "arm": -20, "sword": -10})
			a.alpha = clampf((1.0 - f) * 3.0, 0.0, 1.0)
		await wait(1)
	a.alpha = 0.0
	_splash(Vector2(a.position.x, top), 22)
	sfx("water", 1.2)
	d.reacting = true
	var fin := {"type": "sharkfin", "x": a.position.x, "y": top + 1.0, "dir": float(dir), "up": 0.0, "life": 1.0, "age": 0.0}
	fx.append(fin)
	var left := absf(d.position.x - float(fin["x"]))
	while left > 0.5:
		fin["x"] = move_toward(float(fin["x"]), d.position.x, 6.0)
		left = absf(d.position.x - float(fin["x"]))
		# it goes under before it gets there
		fin["up"] = minf(1.0, float(fin["up"]) + 0.2) if left > 30.0 else maxf(0.0, float(fin["up"]) - 0.22)
		if rng.randf() < 0.4:
			_splash(Vector2(float(fin["x"]), top), 1)
		await wait(1)
	fin["life"] = 0.0
	await wait(6)
	# up
	var big := _hefty(d)
	var jaws := {"type": "bigshark", "p": Vector2(d.position.x, GROUND + 20.0), "open": 1.0, "facing": float(-dir), "life": 1.0, "age": 0.0}
	fx.append(jaws)
	sfx("roar", 0.7)
	sfx("water", 0.6, 4.0)
	shake = 8.0
	for i in 3:
		_splash(Vector2(d.position.x + (i - 1) * 16.0, top), 16)
	var rise := 12.0 if big else 40.0
	for i in 12:
		var f := sin((i + 1) / 12.0 * PI * 0.5)
		jaws["p"] = Vector2(d.position.x, lerpf(GROUND + 20.0, GROUND - 62.0, f))
		jaws["open"] = 1.0 if i < 6 else maxf(0.0, 1.0 - (i - 5) / 4.0)
		d.position.y = GROUND - rise * f
		d.set_pose("hurt", {"rot": 0.0 if big else -50.0 * f, "lean": -26})
		if i == 9:
			_light_hit(a, d)
			shake = 6.0
		await wait(1)
	await wait(3)
	# and the man, as it falls away
	var stop := clampf(d.position.x - dir * _reach(a, d), 18.0, W - 18.0)
	a.alpha = 1.0
	a.trail = true
	sfx("whoosh", 0.9, 3.0)
	for i in 12:
		var f := (i + 1) / 12.0
		jaws["p"] = (jaws["p"] as Vector2) + Vector2(0, 2.0 + i * 1.1)
		jaws["life"] = 1.0 - f
		a.position = Vector2(lerpf(d.position.x - dir * 4.0, stop, f), lerpf(-30.0, GROUND, f * f))
		a.set_pose("windup" if i < 8 else "slash", {"echo": 1})
		d.position.y = lerpf(GROUND - rise, GROUND, f * f)
		d.set_pose("hurt", {"rot": 0.0 if big else -50.0 * (1.0 - f)})
		await wait(1)
	a.position = Vector2(stop, GROUND)
	d.position.y = GROUND
	a.set_pose("slash", {"echo": 3})
	_arc(a, -120, 85, 25, Color.WHITE)
	a.trail = false
	impact(a, d, true)
	d.reacting = true
	d.set_pose("hurt", {"crouch": 8, "lean": -28})
	shake = 10.0
	_splash(Vector2(d.position.x, top), 30)
	_splash(Vector2(a.position.x, top), 14)
	await wait(14)
	for i in 14:
		sea["top"] = lerpf(top, GROUND + 10.0, smoothstep(0.0, 1.0, (i + 1) / 14.0))
		await wait(1)
	sea["life"] = 0.0
	await _crit_done(a, d)


## Shark-tooth warrior close critical: his helmet was a porcupinefish once, and
## has not forgotten how. One breath and it is all spines; he puts it in the
## foe's face, and rakes the shark teeth back across them.
func anim_do_not_touch(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	sfx("whoosh", 1.3, 2.0)
	for i in 10:
		a.set_pose("ready", {"lean": -4 - i, "arm": 80, "sword": 110, "puff": sin((i + 1) / 10.0 * PI * 0.5)})
		await wait(1)
	await wait(5)
	# head first
	var stop := d.position.x - dir * (17.0 + d.front_pad)
	var from := a.position.x
	a.trail = true
	for i in 6:
		var f := (i + 1) / 6.0
		a.position = Vector2(lerpf(from, stop, f), GROUND - sin(f * PI) * 8.0)
		a.set_pose("charge", {"lean": lerpf(-14.0, 58.0, f), "arm": 120, "sword": 150, "puff": 1.0})
		await wait(1)
	a.position = Vector2(stop, GROUND)
	d.reacting = true
	_light_hit(a, d)
	d.set_pose("hurt", {"lean": -24, "crouch": 3})
	shake = 6.0
	var c := d.position + Vector2(-dir * 6, -30 - _tall(d) * 0.7)
	fx.append({"type": "kiring", "p": c, "r": 4.0, "life": 1.0, "age": 0.0})
	for i in 14:
		var v := Vector2.from_angle(i * TAU / 14.0)
		fx.append({"type": "spark", "p": c + v * 8.0, "v": v * 190.0, "col": Color(1.0, 0.97, 0.85), "life": 1.0, "age": 0.0})
	await wait(7)
	# off the spines, and onto the teeth
	var near := clampf(d.position.x - dir * _reach(a, d), 18.0, W - 18.0)
	for i in 5:
		a.position.x = lerpf(stop, near, (i + 1) / 5.0)
		a.set_pose("windup", {"puff": 1.0})
		await wait(1)
	a.set_pose("slash", {"echo": 2, "puff": 0.7})
	_arc(a, -120, 85, 25, Color.WHITE)
	_light_hit(a, d)
	d.set_pose("hurt", {"lean": -14, "crouch": 5})
	await wait(7)
	a.set_pose("slash_up", {"echo": 3, "puff": 0.35})
	_arc(a, 80, -90, 25, REEF_COL)
	a.trail = false
	impact(a, d, true)
	d.reacting = true
	d.set_pose("hurt", {"lean": -36, "crouch": 5})
	shake = 10.0
	await wait(24)
	await _crit_done(a, d)


## Falxman far critical: he holds up the draco, his people's wolf-headed
## standard. The wind gets into its mouth, it howls, and it is off the pole and
## round the foe with its teeth out; and he comes in behind it.
func anim_howl_of_the_draco(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("idle", {"arm": -80, "sword": -88, "lean": -4})
	var mouth := a.position + Vector2(dir * 6, -64)
	var pts: Array = []
	for i in 26:
		pts.append(mouth + Vector2(-dir * i * 3.6, absf(sin(i * 0.5)) * 2.0))
	var wolf := {"type": "draco", "pts": pts, "open": 0.0, "life": 1.0, "age": 0.0}
	fx.append(wolf)
	sfx("wind", 0.8)
	for i in 12:
		wolf["open"] = (i + 1) / 12.0
		await wait(1)
	sfx("roar", 1.2, 3.0)
	_sound_ring(mouth + Vector2(dir * 14, 0), dir, 60.0, DACIA_COL)
	shake = 3.0
	await wait(8)
	d.reacting = true
	var c := d.position + Vector2(0, -26 - _tall(d) * 0.7)
	var r := 34.0 + _tall(d) * 0.5
	# over to them, once round, and off the top of the screen
	var path: Array[Vector2] = []
	var gate := c + Vector2(-dir * r, 0)
	for i in 18:
		var f := (i + 1) / 18.0
		path.append(mouth.lerp(gate, f) + Vector2(0, -sin(f * PI) * 22.0))
	for i in 24:
		var an := PI + (i + 1) / 24.0 * TAU
		path.append(c + Vector2(cos(an) * r * dir, sin(an) * r * 0.62))
	for i in 24:
		path.append(gate + Vector2(-dir * i * 2.0, -i * i * 0.9 - i * 4.0))
	var stop := d.position.x - dir * _reach(a, d)
	for i in path.size():
		pts.push_front(path[i])
		pts.pop_back()
		# the jaws work as it goes
		wolf["open"] = 0.5 + 0.5 * sin(i * 0.55)
		if i in [20, 29, 38]:
			_light_hit(a, d)
			d.set_pose("hurt", {"lean": 20 if i == 29 else -18, "crouch": 4})
			_embers(c, 4, 8.0, DACIA_COL)
			shake = 3.0
		if i >= 24 and i < 50:
			a.trail = true
			if (stop - a.position.x) * dir > 0.5:
				a.position.x = move_toward(a.position.x, stop, 6.0)
				a.set_pose("run" if (i / 3) % 2 == 0 else "run2")
			else:
				a.set_pose("windup")
		elif i == 50:
			a.glint = 1.0
		elif i == 54:
			# he strikes while its tail is still going up
			a.position.x = stop
			a.set_pose("slash", {"echo": 3})
			_arc(a, -130, 90, 28, Color.WHITE)
			a.trail = false
			impact(a, d, true)
			d.reacting = true
			d.set_pose("hurt", {"crouch": 8, "lean": -30})
			shake = 10.0
			_embers(c, 12, 10.0, DACIA_COL)
		await wait(1)
	wolf["life"] = 0.0
	await wait(12)
	await _crit_done(a, d)


## Falxman close critical: the inside of the blade is the sharp side. He hooks
## the foe, drags them in and brings it down through the helmet, and for one
## moment the blow is already a carving on somebody's column. Then the stone
## breaks.
func anim_carved_in_stone(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var home := d.position.x
	await _crit_charge(a)
	var near := home - dir * _reach(a, d)
	if (near - a.position.x) * dir > 0.0:
		a.position.x = near
	# over the shoulder, and hooked
	a.set_pose("windup")
	await wait(5)
	a.set_pose("slash", {"echo": 2, "lean": 26})
	_arc(a, -110, 60, 26, DACIA_COL)
	d.reacting = true
	_light_hit(a, d)
	d.set_pose("hurt", {"lean": 14, "crouch": 3})
	await wait(7)
	# and in they come
	var pull := 3.0 if _hefty(d) or _tall(d) > 0.0 else 9.0
	var a0 := a.position.x
	sfx("whoosh", 0.8, 2.0)
	_dust(d.position)
	for i in 7:
		var f := smoothstep(0.0, 1.0, (i + 1) / 7.0)
		d.position.x = home - dir * pull * f
		a.position.x = clampf(a0 - dir * pull * f, 18.0, W - 18.0)
		a.set_pose("ready", {"lean": -16.0 * f, "arm": lerpf(20.0, 60.0, f)})
		d.set_pose("hurt", {"lean": 14.0 + 12.0 * f, "crouch": 5})
		await wait(1)
	a.set_pose("windup", {"lean": -14})
	a.glint = 1.0
	await wait(8)
	a.set_pose("slash", {"echo": 3})
	_arc(a, -130, 90, 28, Color.WHITE)
	sfx("swing", 0.8)
	await wait(2)
	# the moment, in marble
	var foot := 0
	if d.mounted:
		foot = 1
	elif d.bear or d.wolf or d.dragon or d.elephant or d.trex or d.flower or d.sphinx or d.slime or d.kraken or d.hydra or d.spider or d.ox:
		foot = 2
	var band := {"type": "frieze", "cover": 1.0, "turn": 2.0, "crack": 0.0, "facing": float(dir), "foot": foot, "life": 1.0, "age": 0.0}
	fx.append(band)
	flash = 0.6
	shake = 5.0
	sfx("boom", 1.3, -2.0)
	await wait(20)
	for k in 3:
		band["crack"] = (k + 1) / 3.0
		sfx("block", 1.0 - k * 0.1)
		shake = 3.0 + k
		await wait(4)
	band["life"] = 0.0
	for i in 60:
		# the column, in pieces
		fx.append({"type": "spark", "p": Vector2(rng.randf_range(10, W - 10), rng.randf_range(30, GROUND)), "v": Vector2(rng.randf_range(-160, 160), rng.randf_range(-160, 60)),
			"col": Color(0.9, 0.87, 0.8) if i % 2 == 0 else Color(0.66, 0.62, 0.56), "life": 1.0, "age": 0.0})
	flash = 1.0
	impact(a, d, true)
	d.reacting = true
	d.set_pose("hurt", {"crouch": 8, "lean": -30})
	shake = 11.0
	sfx("boom", 0.9)
	for i in 26:
		d.position.x = move_toward(d.position.x, home, 1.0)
		await wait(1)
	d.position.x = home
	await _crit_done(a, d)


## Hwarang far critical: the old story of the general who prayed on a mountain
## for a sword, and was sent a star. A boulder comes up between him and the
## foe, the star comes down into his blade, and one cut makes a road through.
func anim_split_rock(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var stop := d.position.x - dir * _reach(a, d)
	var rx := clampf((a.position.x + d.position.x) * 0.5, 40.0, W - 40.0)
	var rock := {"type": "splitrock", "x": rx, "y": GROUND + 70.0, "cut": 0.0, "part": 0.0, "life": 1.0, "age": 0.0}
	fx.append(rock)
	sfx("thud", 0.6)
	# the star is on its way before the rock is all the way up
	a.set_pose("idle", {"arm": -70, "sword": -86, "lean": -2})
	var tip := _whip_tip(a)
	var from := Vector2(tip.x + dir * 90.0, -20.0)
	var star := {"type": "swordstar", "p": from, "tail": (tip - from).normalized() * 40.0, "life": 1.0, "age": 0.0}
	for i in 24:
		rock["y"] = lerpf(GROUND + 70.0, GROUND + 3.0, smoothstep(0.0, 1.0, (i + 1) / 12.0))
		if i < 12 and i % 4 == 0:
			shake = maxf(shake, 2.0)
			_earth_burst(rx, 5)
		if i == 8:
			fx.append(star)
			sfx("shine", 0.8, 2.0)
		if i >= 8:
			var f := (i - 7) / 16.0
			star["p"] = from.lerp(tip, f * f)
		await wait(1)
	star["life"] = 0.0
	flash = 0.7
	sfx("miracle", 1.2)
	fx.append({"type": "kiring", "p": tip, "r": 3.0, "life": 1.0, "age": 0.0})
	a.set_pose("idle", {"arm": -70, "sword": -86, "star": true, "lean": -2})
	a.glint = 1.0
	await wait(7)
	a.set_pose("windup", {"star": true, "arm": -110, "sword": -125})
	await wait(4)
	a.set_pose("slash", {"star": true, "echo": 2})
	_arc(a, -120, 85, 26, Color(0.75, 0.92, 1.0))
	for i in 4:
		rock["cut"] = (i + 1) / 4.0
		await wait(1)
	await wait(6)
	sfx("boom", 0.8)
	shake = 6.0
	d.reacting = true
	_earth_burst(rx, 8)
	for i in 10:
		rock["part"] = pow((i + 1) / 10.0, 2.0)
		await wait(1)
	# down the road between
	a.trail = true
	await _run_to(a, stop, 13.0, {"star": true})
	a.set_pose("slash", {"star": true, "echo": 3})
	_arc(a, -120, 85, 26, Color(0.75, 0.92, 1.0))
	a.trail = false
	impact(a, d, true)
	d.reacting = true
	d.set_pose("hurt", {"lean": -32, "crouch": 6})
	shake = 10.0
	_embers(d.position + Vector2(0, -24), 18, 12.0, Color(0.7, 0.9, 1.0))
	for i in 20:
		rock["life"] = 1.0 - i / 20.0
		await wait(1)
	rock["life"] = 0.0
	await _crit_done(a, d)


## Hwarang close critical: another old story, of the boy who danced in a mask
## with a sword before an enemy's throne. Four turns, two of them through the
## foe, and the last step of the dance is the cut.
func anim_mask_dance(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var home := a.position.x
	await _crit_charge(a)
	a.set_pose("idle", {"mask": true})
	sfx("click", 0.9, 5.0)
	a.glint = 0.7
	await wait(8)
	var steps: Array[Dictionary] = [{"arm": -60, "sword": -100, "lean": -8, "stance": 3}, {"arm": 10, "sword": -20, "lean": 14, "stance": 11},
		{"arm": 150, "sword": 190, "lean": -10, "stance": 8}, {"arm": 80, "sword": 120, "lean": 22}]
	var tune := [0.0, 0.12, 0.25, 0.5]
	var near := d.position.x - dir * _reach(a, d)
	var out := clampf(near - dir * 20.0, 18.0, W - 18.0)
	d.reacting = true
	for k in 4:
		a.facing = dir if k != 2 else -dir
		a.set_pose("idle", steps[k].merged({"mask": true, "hair": 5 if k % 2 == 0 else -4, "echo": 1}))
		sfx("song", 0.9 + tune[k], -2.0)
		_arc(a, -100 + k * 15, 60, 20, HWARANG_COL)
		_petals(a.position + Vector2(0, -24), 6)
		var from := a.position.x
		var goal := near if k % 2 == 1 else (home if k == 0 else out)
		for i in 9:
			var f := (i + 1) / 9.0
			a.position = Vector2(lerpf(from, goal, smoothstep(0.0, 1.0, f)), GROUND - sin(f * PI) * 5.0)
			await wait(1)
		if k == 1 or k == 2:
			_light_hit(a, d)
			d.set_pose("hurt", {"lean": -10 - k * 5})
	a.position = Vector2(near, GROUND)
	a.facing = dir
	await wait(5)
	# up out of the bow, and the mask is off
	a.set_pose("slash_up", {"echo": 2})
	_arc(a, 80, -90, 25, Color.WHITE)
	fx.append({"type": "slice", "p": d.position + Vector2(0, -24 - _tall(d)), "len": 84.0, "ang": -0.5 * dir, "life": 1.0, "age": 0.0})
	await wait(4)
	impact(a, d, true)
	d.reacting = true
	d.set_pose("hurt", {"lean": -30, "crouch": 6})
	shake = 8.0
	_petals(d.position + Vector2(0, -26), 24)
	await wait(24)
	await _crit_done(a, d)


## One steel quoit of the Nihang's, at p.
func _quoit(p: Vector2) -> Dictionary:
	var e := {"type": "quoit", "p": p, "v": Vector2.ZERO, "hit": false, "life": 1.0, "age": 0.0}
	fx.append(e)
	return e


## Two frames of the Nihang's quoits on their way out past the foe, each one
## nicking them as it goes by.
func _fly_quoits(rings: Array[Dictionary], d: Fighter, dir: int) -> void:
	for e in rings:
		var was: float = e["p"].x
		e["p"] += Vector2(dir * 18.0, sin(float(e["age"]) * 12.0) * 2.0)
		if (was - d.position.x) * dir < 0.0 and (e["p"].x - d.position.x) * dir >= 0.0:
			_sparks(d.position + Vector2(0, -24 - _tall(d) * 0.6), dir, 5)
			d.flash = 0.6
			d.set_pose("hurt", {"lean": -14})
			sfx("parry", 1.4)
	await wait(2)


## Nihang far critical: the quoits come off his turban and all five go through
## the foe and off the edge of the world. They come back the other way, and
## under them, so does he.
func anim_ring_of_steel(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	for i in 12:
		a.set_pose("ready", {"ring": true, "lean": 10 - i})
		if i % 6 == 0:
			sfx("knife", 0.8 + i * 0.03)
		await wait(1)
	d.reacting = true
	var rings: Array[Dictionary] = []
	for k in 5:
		a.set_pose("slash" if k % 2 == 0 else "windup", {"ring": k < 4})
		rings.append(_quoit(a.position + Vector2(dir * 12, -30)))
		for i in 2:
			await _fly_quoits(rings, d, dir)
	a.set_pose("ready")
	for i in 5:
		await _fly_quoits(rings, d, dir)
	# and back they come
	var stop := d.position.x - dir * _reach(a, d)
	for k in 5:
		rings[k]["p"] = Vector2(W * 0.5 + dir * (W * 0.5 + 10.0 + k * 15.0), GROUND - 22.0 - _tall(d) * 0.6 + sin(k * 2.3) * 11.0)
		rings[k]["hit"] = false
	sfx("whoosh", 1.2, 2.0)
	a.trail = true
	for i in 26:
		for k in 5:
			var e := rings[k]
			e["p"] += Vector2(-dir * 14.0, 0)
			if not e["hit"] and (e["p"].x - d.position.x) * dir < 0.0:
				e["hit"] = true
				if k % 2 == 0:
					_light_hit(a, d)
					d.set_pose("hurt", {"lean": 18, "crouch": 3})
					sfx("parry", 1.3)
		# under them, he comes
		if (stop - a.position.x) * dir > 0.5:
			a.position.x = move_toward(a.position.x, stop, 7.0)
			a.set_pose("run" if (i / 3) % 2 == 0 else "run2", {"bash": 0.5})
		else:
			a.set_pose("windup")
		await wait(1)
	for e in rings:
		e["life"] = 0.0
	await _run_to(a, stop, 10.0)
	a.set_pose("windup")
	a.glint = 1.0
	await wait(3)
	a.set_pose("slash", {"echo": 3})
	_arc(a, -120, 85, 25, Color.WHITE)
	a.trail = false
	impact(a, d, true)
	d.reacting = true
	d.set_pose("hurt", {"lean": -32, "crouch": 7})
	shake = 10.0
	fx.append({"type": "kiring", "p": d.position + Vector2(0, -24 - _tall(d) * 0.6), "r": 4.0, "life": 1.0, "age": 0.0})
	await wait(24)
	await _crit_done(a, d)


## One frame of the Nihang turning his sword, and the wheel it makes.
func _whirl(a: Fighter, wheel: Dictionary, i: int) -> void:
	a.set_pose("ready", {"arm": 8.0 + sin(i * 0.9) * 26.0, "sword": i * 52.0, "lean": 8})
	wheel["p"] = a.position + Vector2(a.facing * 15.0, -23.0)
	await wait(1)


## Nihang close critical: he touches the ground, as every bout of gatka begins,
## and the sword starts to turn. Soon it is not a sword but a wheel, and he
## walks it through the foe. When it stops, it stops on one cut.
func anim_gatka(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crouch_low", {"arm": 80, "sword": 30, "lean": 30, "crouch": 7})
	await wait(9)
	var home := a.position.x
	var wheel := {"type": "bladewheel", "p": a.position + Vector2(dir * 15.0, -23.0), "r": 0.0, "facing": float(dir), "life": 1.0, "age": 0.0}
	fx.append(wheel)
	for i in 12:
		wheel["r"] = 21.0 * smoothstep(0.0, 1.0, (i + 1) / 12.0)
		if i % 6 == 0:
			sfx("swing", 0.8 + i * 0.03)
		await _whirl(a, wheel, i)
	var x1 := d.position.x - dir * (20.0 + d.front_pad)
	if (x1 - home) * dir < 0.0:
		x1 = home
	d.reacting = true
	for i in 28:
		a.position.x = lerpf(home, x1, smoothstep(0.0, 1.0, (i + 1) / 12.0))
		if i > 6 and i % 5 == 0:
			_light_hit(a, d)
			d.set_pose("hurt", {"lean": -10 - ((i / 5) % 2) * 14, "crouch": 3})
			shake = 3.0
			sfx("swing", 1.2)
		await _whirl(a, wheel, i + 12)
	# a step back, and it all stops
	wheel["life"] = 0.0
	a.set_pose("windup")
	a.glint = 1.0
	var near := d.position.x - dir * _reach(a, d)
	for i in 8:
		a.position.x = move_toward(a.position.x, near, 3.0)
		await wait(1)
	a.set_pose("slash", {"echo": 3})
	_arc(a, -120, 85, 26, Color.WHITE)
	fx.append({"type": "slice", "p": d.position + Vector2(0, -24 - _tall(d)), "len": 84.0, "ang": 0.5 * dir, "life": 1.0, "age": 0.0})
	impact(a, d, true)
	d.reacting = true
	d.set_pose("hurt", {"lean": -34, "crouch": 7})
	shake = 10.0
	await wait(24)
	await _crit_done(a, d)


# ---- the Capoeirista, the Scribe, the Varangian Guard, the Tlingit warrior and the Praetorian Guard ----


const CAPOEIRA_COL := Color(0.8, 1.0, 0.45)
const SCRIBE_COL := Color(1.0, 0.82, 0.45)
const VARANGIAN_COL := Color(1.0, 0.62, 0.4)
const TLINGIT_COL := Color(0.55, 0.95, 0.88)


## The aú, capoeira's cartwheel: she turns over and over along the ground to
## x, "turns" times.
func _au(a: Fighter, x: float, turns: int, frames: int) -> void:
	var x0 := a.position.x
	for i in frames:
		var f := (i + 1) / float(frames)
		var an := f * turns * TAU
		a.position = Vector2(lerpf(x0, x, f), GROUND - 7.0 * (0.5 - 0.5 * cos(an)))
		a.set_pose("jump", {"rot": rad_to_deg(an), "stance": 11, "lean": 0})
		if i % int(ceil(frames / float(turns))) == 2:
			sfx("whoosh", 1.2)
		await wait(1)
	a.position = Vector2(x, GROUND)
	a.set_pose("ready")


## The Capoeirista never just runs in: she cartwheels, if there is room to.
func _capoeira_in(a: Fighter, d: Fighter) -> void:
	var gap := absf(d.position.x - a.position.x) - _reach(a, d)
	if gap <= RUN_SLACK:
		return
	a.set_pose("ready")
	await wait(8)
	var turns := clampi(roundi(gap / 40.0), 1, 4)
	await _au(a, d.position.x - a.facing * _reach(a, d), turns, turns * 13)
	a.stance = "neutral"
	await wait(3)


## Her spin kick, the meia lua de compasso: both hands to the floor, her back
## to the foe, and the heel comes round. Ends with the foot where they are.
func _compasso(a: Fighter) -> void:
	var dir := a.facing
	a.facing = -dir
	a.set_pose("crouch_low", {"lean": 62, "arm": 90, "arm2": 70})
	await wait(4)
	a.set_pose("slash_up", {"kang": 20.0, "lean": 60, "crouch": 6})
	await wait(2)
	a.facing = dir
	a.set_pose("slash_up", {"echo": 1})
	_arc(a, 70, -80, 21, Color.WHITE)


## The Capoeirista in melee: a high swinging kick, and from low the spinning
## one; after that a straight push with the sole of the foot.
func _capoeira_strike(a: Fighter, d: Fighter, outcome: String) -> void:
	if a.stance == "low":
		if outcome == "miss":
			_dodge(d, _away(a, d))
		await _compasso(a)
		if outcome != "miss":
			impact(a, d, false)
		a.stance = "high"
		await wait(14)
		return
	var push := a.stance == "high"
	a.set_pose("thrust_wind" if push else "windup")
	if outcome == "miss":
		_dodge(d, _away(a, d))
	await wait(5 if push else 8)
	if push:
		a.set_pose("thrust")
		_streak_fx(a.position + Vector2(a.facing * 18, -17), 18.0)
	else:
		a.set_pose("slash")
		_arc(a, 60, -60, 20, Color.WHITE)
	if outcome != "miss":
		impact(a, d, false)
	a.stance = "low"
	await wait(14)


## Brings a held effect's "key" from where it is to v over some frames.
func _ease_fx(e: Dictionary, key: String, v: float, frames: int) -> void:
	var v0: float = e[key]
	for i in frames:
		e[key] = lerpf(v0, v, smoothstep(0.0, 1.0, (i + 1) / float(frames)))
		await wait(1)


## Capoeirista far critical: a berimbau starts up and there are people all
## round them, clapping: this is a roda now. She is already cartwheeling in, and
## every kick lands on the beat.
func anim_roda(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var ring := {"type": "roda", "rise": 0.0, "beat": 0.0, "side": float(-dir), "life": 1.0, "age": 0.0}
	fx.append(ring)
	a.set_pose("ready")
	sfx("song", 0.6)
	_callout("PARANAUE!", Vector2(W * 0.5, GROUND - 78.0), Color(1.0, 0.95, 0.6))
	for i in 20:
		ring["rise"] = smoothstep(0.0, 1.0, (i + 1) / 16.0)
		ring["beat"] = i / 10.0
		if i % 10 == 5:
			sfx("click", 0.8, 4.0)
		await wait(1)
	a.trail = true
	var near := d.position.x - dir * _reach(a, d)
	var turns := clampi(roundi(absf(near - a.position.x) / 40.0), 1, 2)
	await _au(a, near, turns, turns * 10)
	d.reacting = true
	# one, two, each on the clap
	for k in 2:
		ring["beat"] = 4.0 + k
		if k == 0:
			a.set_pose("windup")
			await wait(3)
			a.set_pose("slash", {"echo": 1})
			_arc(a, 60, -60, 21, CAPOEIRA_COL)
		else:
			await _compasso(a)
		_light_hit(a, d)
		sfx("click", 0.8, 4.0)
		d.set_pose("hurt", {"lean": -26 if k == 0 else 12, "crouch": 3})
		shake = 2.5
		for i in 7:
			ring["beat"] = 4.0 + k + (i + 1) / 7.0
			await wait(1)
	# and once round the world
	a.set_pose("crouch_low")
	await wait(4)
	sfx("whoosh", 1.0, 3.0)
	for i in 16:
		var f := (i + 1) / 16.0
		a.position.y = GROUND - sin(f * PI) * (34.0 + _tall(d))
		a.facing = dir if int(f * 4.0) % 2 == 0 else -dir
		a.set_pose("slash", {"rot": -24.0 * sin(f * PI), "kang": -10.0, "echo": 1})
		ring["beat"] = 6.0 + f
		await wait(1)
	a.position.y = GROUND
	a.facing = dir
	a.set_pose("slash", {"echo": 2})
	_arc(a, 80, -90, 25, Color.WHITE)
	a.trail = false
	impact(a, d, true)
	d.reacting = true
	d.set_pose("hurt", {"lean": -36, "crouch": 6})
	shake = 9.0
	_dust(a.position)
	fx.append({"type": "kiring", "p": d.position + Vector2(0, -26 - _tall(d) * 0.6), "r": 4.0, "life": 1.0, "age": 0.0})
	for i in 28:
		ring["beat"] = 7.0 + i / 7.0  # everybody likes that one
		ring["rise"] = 1.0 - smoothstep(0.0, 1.0, (i - 12) / 16.0)
		if i % 7 == 3:
			sfx("click", 0.8, 2.0)
		await wait(1)
	ring["life"] = 0.0
	await _crit_done(a, d)


## Capoeirista close critical: the leg goes behind theirs once, then again from
## the other side, and they are off their feet (a foe too big to trip only
## staggers). She is already in the air, and the heel meets them coming down.
func anim_rasteira(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var near := d.position.x - dir * (_reach(a, d) - 2.0)
	var big := _hefty(d)
	d.reacting = true
	a.trail = true
	for k in 2:
		a.facing = -dir
		a.set_pose("crouch_low", {"lean": 58})
		await wait(4)
		a.facing = dir
		a.position.x = near
		a.set_pose("crouch_low", {"lean": 46, "kick": 1.0, "kang": 12.0, "arm": 110, "arm2": 70, "echo": 1})
		fx.append({"type": "streak", "p": Vector2(near + dir * 14.0, GROUND - 4.0), "len": 34.0, "life": 1.0, "age": 0.0})
		sfx("whoosh", 1.2 + k * 0.15)
		_light_hit(a, d)
		_dust(d.position)
		shake = 2.5
		if k == 0:
			d.set_pose("hurt", {"lean": 22, "crouch": 5})
			await wait(7)
	# their feet go up as she does
	sfx("whoosh", 1.0, 3.0)
	for i in 18:
		var f := (i + 1) / 18.0
		var g := minf(1.0, (i + 1) / 13.0)
		if big:
			d.set_pose("hurt", {"lean": -24.0 * sin(g * PI), "crouch": 5})
		else:
			d.position.y = GROUND - sin(g * PI) * 18.0
			d.set_pose("hurt", {"rot": -86.0 * g, "oy": 9.0 * g})
		a.position.y = GROUND - sin(f * PI) * (40.0 + _tall(d))
		if f < 0.55:
			a.set_pose("jump", {"rot": 360.0 * f / 0.55, "stance": 8})
		else:
			a.set_pose("slash", {"kang": lerpf(-80.0, 26.0, (f - 0.55) / 0.45), "lean": -10, "echo": 1})
		await wait(1)
	a.position.y = GROUND
	d.position.y = GROUND
	a.set_pose("slash", {"kang": 30.0, "crouch": 4, "lean": -6, "echo": 2})
	_arc(a, -100, 80, 22, Color.WHITE)
	a.trail = false
	impact(a, d, true)
	d.reacting = true
	shake = 10.0
	_dust(d.position)
	_earth_burst(d.position.x, 10)
	await wait(18)
	if not big:
		for i in 8:
			var f := 1.0 - (i + 1) / 8.0
			d.set_pose("hurt", {"rot": -86.0 * f, "oy": 9.0 * f, "crouch": 6})
			await wait(1)
	await _crit_done(a, d)


## Wedge Script, the scribe's first spell: she presses a line of wedges into
## the air over the tablet, and they fly off it like arrowheads.
func _spell_wedges(a: Fighter, tp: Vector2, big: bool) -> void:
	var dir := a.facing
	var n := 7 if big else 5
	var marks: Array[Dictionary] = []
	a.set_pose("cast", {"write": true})
	for i in n:
		var e := {"type": "wedge", "p": a.position + Vector2(dir * (-4.0 + (i % 4) * 9.0), -54.0 - floorf(i / 4.0) * 11.0), "ang": 1.57 if i % 3 == 1 else (0.0 if dir > 0 else PI),
			"grow": 0.0, "life": 1.0, "age": 0.0}
		fx.append(e)
		marks.append(e)
		sfx("click", 1.4, 3.0)
		await _ease_fx(e, "grow", 1.0, 3)
	await wait(5)
	a.set_pose("cast_up")
	sfx("throw", 1.3)
	var tgt := tp + Vector2(0, -20)
	var from: Array[Vector2] = []
	for e in marks:
		from.append(e["p"])
		e["ang"] = (tgt - Vector2(e["p"])).angle()
	for k in 8 + n * 2:
		for i in n:
			var e := marks[i]
			var f := clampf((k - i * 2) / 8.0, 0.0, 1.0)
			if f >= 1.0 and float(e["life"]) > 0.0:
				e["life"] = 0.0
				_embers(tgt + Vector2(0, rng.randf_range(-8, 8)), 4, 4.0, SCRIBE_COL)
				sfx("light")
				shake = maxf(shake, 1.5)
			e["p"] = from[i].lerp(tgt + Vector2(0, (i % 3 - 1) * 6.0), f * f)
		await wait(1)
	flash = 0.3


## Clay falls to pieces at p: n bits of it.
func _clay_bits(p: Vector2, n: int) -> void:
	for i in n:
		fx.append({"type": "spark", "p": p + Vector2(rng.randf_range(-8, 8), rng.randf_range(-8, 8)), "v": Vector2(rng.randf_range(-110, 110), -rng.randf_range(20, 120)),
			"col": Color(0.78, 0.53, 0.35) if i % 2 == 0 else Color(0.6, 0.36, 0.22), "life": 1.0, "age": 0.0})


## A clay tablet at p, s times the usual size.
func _claytab(p: Vector2, s: float) -> Dictionary:
	var e := {"type": "claytablet", "p": p, "s": s, "rot": 0.0, "glow": 0.0, "life": 1.0, "age": 0.0}
	fx.append(e)
	return e


## Clay Tablet, the scribe's second spell: the same thing, but the size of a
## door, and from above.
func _spell_tablet(tp: Vector2, big: bool) -> void:
	var e := _claytab(Vector2(tp.x, 34.0), 0.1)
	var to := 2.6 if big else 2.0
	for i in 14:
		e["s"] = lerpf(0.1, to, sin((i + 1) / 14.0 * PI * 0.5))
		e["glow"] = (i + 1) / 14.0
		await wait(1)
	await wait(6)
	sfx("whoosh", 0.8)
	for i in 8:
		var f := (i + 1) / 8.0
		e["p"] = Vector2(tp.x, lerpf(34.0, GROUND - 10.0 * to, f * f))
		e["rot"] = 0.12 * f
		await wait(1)
	e["life"] = 0.0
	sfx("thud")
	shake = 5.0
	_clay_bits(tp + Vector2(0, -18), 30 if big else 20)


## Scribe far critical: tablet six of the Epic of Gilgamesh. The stars join up
## into the Bull of Heaven, and it comes down and goes through the foe.
## (exchange() plays the crit charge-up before a caster's critical.)
func anim_bull_of_heaven(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	a.weapon = "TABLET SIX"
	a.set_pose("cast", {"write": true})
	dim = maxf(dim, 0.75)
	sfx("shine", 0.8)
	var sky := Vector2(clampf(a.position.x + dir * 4.0, 62.0, W - 62.0), 88.0)
	var bull := {"type": "starbull", "p": sky, "facing": float(dir), "drawn": 0.0, "solid": 0.0, "gallop": 0.0, "dip": 0.0, "life": 1.0, "age": 0.0}
	fx.append(bull)
	for i in 24:
		bull["drawn"] = (i + 1) / 24.0
		if i % 4 == 0:
			sfx("click", 1.2 + i * 0.025, 3.0)
		await wait(1)
	a.set_pose("cast_up")
	var words := _hold_line("GO BULL OF HEAVEN!", Vector2(W * 0.5, 98.0))
	sfx("roar", 0.6, 3.0)
	flash = 0.4
	shake = 4.0
	for i in 22:
		bull["solid"] = minf(1.0, (i + 1) / 8.0)
		bull["dip"] = 0.5 + 0.5 * sin(i * 0.5)
		await wait(1)
	words["hold"] = false  # it only starts to fade once the bull moves
	# down out of the sky behind her, and over the ground
	var start := Vector2(a.position.x - dir * 90.0, GROUND)
	for i in 11:
		var f := (i + 1) / 11.0
		bull["p"] = sky.lerp(start, f) + Vector2(0, -sin(f * PI) * 18.0)
		bull["gallop"] = float(bull["gallop"]) + 0.08
		await wait(1)
	bull["dip"] = 1.0
	a.set_pose("cast")
	d.reacting = true
	var stop := d.position.x - dir * (46.0 + d.front_pad)
	while (stop - float(bull["p"].x)) * dir > 0.5:
		bull["p"] = Vector2(move_toward(float(bull["p"].x), stop, 13.0), GROUND)
		bull["gallop"] = float(bull["gallop"]) + 0.1
		shake = 3.0
		_dust(bull["p"] - Vector2(dir * 24.0, 0))
		sfx("thud", 1.2)
		await wait(1)
	impact(a, d, true)
	d.reacting = true
	shake = 11.0
	fx.append({"type": "kiring", "p": d.position + Vector2(0, -26), "r": 5.0, "life": 1.0, "age": 0.0})
	_embers(d.position + Vector2(0, -24), 18, 12.0, SCRIBE_COL)
	var up := 0.0 if _hefty(d) else 64.0
	for i in 24:
		var f := (i + 1) / 24.0
		bull["p"] = (bull["p"] as Vector2) + Vector2(dir * 11.0, 0)
		bull["gallop"] = float(bull["gallop"]) + 0.1
		bull["dip"] = maxf(-0.6, 1.0 - f * 4.0)
		bull["life"] = minf(1.0, 2.0 - f * 2.0) if i < 23 else 0.0
		d.position.y = GROUND - sin(f * PI) * up
		d.set_pose("hurt", {"rot": -360.0 * f if up > 0.0 else 0.0, "lean": -26})
		await wait(1)
	d.position.y = GROUND
	d.set_pose("hurt", {"crouch": 8, "lean": -28})
	shake = 4.0
	_dust(d.position)
	sfx("thud")
	await wait(10)
	await _crit_done(a, d)


## A line the scribe reads out, which stays lit until its "hold" is turned off
## (or its "life" is set to 0, to make room for the next one).
func _hold_line(s: String, over: Vector2) -> Dictionary:
	_callout(s, over, SCRIBE_COL)
	var e: Dictionary = fx.back()
	e["hold"] = true
	return e


## Scribe close critical: the oldest written complaint in the world, about
## some bad copper, delivered by hand. One tablet to the head, then another,
## then the whole file, and the top copy is the size of a door. She reads it out
## as she throws it; the foe doesn't get a word in.
func anim_formal_complaint(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	a.weapon = "COMPLAINTS"
	d.reacting = true
	var head := d.position + Vector2(0, -32 - _tall(d))
	var says := Vector2(a.position.x, GROUND - 92.0)
	for k in 2:
		a.set_pose("cast_up", {"open": false})
		var words := _hold_line("TO EA-NASIR -" if k == 0 else "YOUR COPPER IS BAD.", says)
		await wait(14 + k * 6)
		a.set_pose("cast", {"open": false, "noweapon": true, "lean": 16})
		var e := _claytab(a.position + Vector2(dir * 12, -34), 0.8)
		sfx("throw", 1.0 + k * 0.1)
		var p0: Vector2 = e["p"]
		for i in 5:
			var f := (i + 1) / 5.0
			e["p"] = p0.lerp(head, f) + Vector2(0, -sin(f * PI) * 6.0)
			e["rot"] = f * TAU * dir
			await wait(1)
		e["life"] = 0.0
		_light_hit(a, d)
		_clay_bits(head, 12)
		d.set_pose("hurt", {"lean": -24 if k == 0 else 14, "crouch": k * 3})
		shake = 2.5
		await wait(6 + k * 4)
		words["life"] = 0.0
	var more := _hold_line("AND FURTHERMORE -", says)
	var n := 10
	for i in n:
		a.set_pose("ready", {"carry": i + 1, "arm": 30, "lean": -2 - i * 0.6})
		if i % 2 == 0:
			sfx("click", 0.7 + i * 0.06, 4.0)
		await wait(2)
	await wait(4)
	a.set_pose("cast", {"open": false, "noweapon": true, "lean": 26})
	sfx("whoosh", 0.8, 3.0)
	# all of them, one on the heels of another
	var tabs: Array[Dictionary] = []
	var from := a.position + Vector2(dir * 10, -30)
	for i in n:
		tabs.append(_claytab(from + Vector2(0, -i * 3.4), 0.7))
	for k in 11 + n:
		for i in n:
			var f := clampf((k + 1 - i) / 11.0, 0.0, 1.0)
			var e := tabs[n - 1 - i]
			var rest := Vector2(d.position.x + sin(i * 2.4) * 9.0, GROUND - 4.0 - i * 3.6)
			var p0 := from + Vector2(0, -(n - 1 - i) * 3.4)
			e["p"] = p0.lerp(rest, f) + Vector2(0, -sin(f * PI) * 40.0)
			e["rot"] = (1.0 - f) * TAU * dir + PI * 0.5 + sin(i * 1.7) * 0.2
			if k == i + 10:
				_clay_bits(rest, 3)
				sfx("thud", 1.5, -6.0)
				shake = maxf(shake, 2.0)
				d.flash = 0.4
		if k == 11:
			d.set_pose("hurt", {"crouch": 9, "lean": -14})
		await wait(1)
	a.set_pose("cast_up", {"open": false, "noweapon": true})
	more["life"] = 0.0
	var last := _claytab(Vector2(d.position.x, 14.0), 2.4)
	last["glow"] = 1.0
	for i in 8:
		var f := (i + 1) / 8.0
		last["p"] = Vector2(d.position.x, lerpf(14.0, GROUND - 30.0, f * f))
		await wait(1)
	a.set_pose("cast", {"open": false, "noweapon": true, "lean": 18})
	for e in tabs:
		e["life"] = 0.0
	last["life"] = 0.0
	_clay_bits(d.position + Vector2(0, -16), 46)
	impact(a, d, true)
	d.reacting = true
	d.set_pose("hurt", {"crouch": 9, "lean": -30})
	shake = 11.0
	sfx("thud", 0.8, 3.0)
	_dust(d.position)
	var sign_off := _hold_line("SIGNED - NANNI.", says)
	await wait(28)
	sign_off["hold"] = false
	await _crit_done(a, d)


## Varangian far critical: the Emperor lends him a ship. She comes in with a
## bronze lion on her bow, the lion breathes Greek fire from one side of the
## field to the other, and he goes through the fire with his axe alight.
func anim_greek_fire(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("idle")
	var sea := {"type": "flood", "top": GROUND + 8.0, "life": 1.0, "age": 0.0}
	fx.append(sea)
	var edge := -30.0 if dir > 0 else W + 30.0
	var berth := clampf(a.position.x, 62.0, W - 62.0)
	var ship := {"type": "dromon", "x": edge, "facing": float(dir), "heat": 0.0, "life": 1.0, "age": 0.0}
	fx.append(ship)
	sfx("water", 0.8)
	# aboard as she comes by: he stands on the rail, behind the lion
	var x0 := a.position.x
	for i in 28:
		var f := smoothstep(0.0, 1.0, (i + 1) / 28.0)
		sea["top"] = lerpf(GROUND + 8.0, GROUND - 4.0, f)
		ship["x"] = lerpf(edge, berth, f)
		var g := clampf((i - 13) / 13.0, 0.0, 1.0)
		if g > 0.0:
			var deck := float(ship["x"]) - dir * 54.0
			a.position = Vector2(lerpf(x0, deck, g), lerpf(GROUND, GROUND - 28.0, g) - sin(g * PI) * 26.0)
			a.set_pose("jump" if g < 1.0 else "crit_ready")
		if i % 3 == 0:
			_splash(Vector2(float(ship["x"]), GROUND - 2.0), 2, -dir)
		await wait(1)
	a.position = Vector2(berth - dir * 54.0, GROUND - 28.0)
	a.set_pose("crit_ready")
	_callout("BURN!", a.position + Vector2(dir * 30, -56), VARANGIAN_COL)
	await _ease_fx(ship, "heat", 1.0, 8)
	sfx("fire", 0.8, 3.0)
	a.set_pose("ready")
	d.reacting = true
	var muzzle := Vector2(berth - dir * 8.0, GROUND - 36.0)
	var tgt := d.position + Vector2(0, -20)
	for i in 28:
		for k in 6:
			# the stream, thickening as it goes
			var f := rng.randf()
			if f > (i + 1) / 7.0:
				continue
			var p := muzzle.lerp(tgt, f) + Vector2(0, -sin(f * PI) * 12.0 + rng.randf_range(-3, 3) * (1.0 + f * 2.0))
			fx.append({"type": "ember", "p": p, "v": Vector2(dir * rng.randf_range(90, 190), rng.randf_range(-16, 26)), "r": rng.randf_range(2.5, 4.0) + f * 3.0,
				"col": [Color(1.0, 0.45, 0.1), Color(1.0, 0.7, 0.2), Color(0.4, 0.95, 0.6)][rng.randi_range(0, 2)], "life": 0.7, "age": 0.0})
		if i > 6 and i % 8 == 0:
			_light_hit(a, d)
			d.set_pose("hurt", {"lean": -14 - (i / 8 % 2) * 14, "crouch": 3})
			shake = 3.0
			fx.append({"type": "hellfire", "x": d.position.x + rng.randf_range(-12, 12), "h": 34.0, "w": 8.0, "life": 1.0, "age": 0.0})
			sfx("fire", 1.1)
		await wait(1)
	# off the rail, axe first, through the middle of it
	a.trail = true
	sfx("whoosh", 0.8, 3.0)
	var from := a.position
	var land := Vector2(d.position.x - dir * _reach(a, d), GROUND)
	for i in 16:
		var f := (i + 1) / 16.0
		a.position = from.lerp(land, f) + Vector2(0, -sin(f * PI) * 36.0)
		a.set_pose("windup" if f < 0.75 else "slash", {"echo": 1})
		_embers(_whip_tip(a), 2, 3.0)
		ship["heat"] = 1.0 - f
		await wait(1)
	a.position = land
	a.set_pose("slash", {"echo": 3})
	_arc(a, -120, 85, 28, Color(1.0, 0.8, 0.4))
	a.trail = false
	impact(a, d, true)
	d.reacting = true
	d.set_pose("hurt", {"lean": -34, "crouch": 7})
	shake = 11.0
	for k in 3:
		fx.append({"type": "hellfire", "x": d.position.x + (k - 1) * 13.0, "h": 62.0 if k == 1 else 44.0, "w": 9.0, "life": 1.0, "age": 0.0})
	sfx("fire", 0.8, 3.0)
	for i in 28:
		var f := smoothstep(0.0, 1.0, (i + 1) / 28.0)
		ship["x"] = lerpf(berth, edge - dir * 20.0, f)
		sea["top"] = lerpf(GROUND - 4.0, GROUND + 10.0, f)
		await wait(1)
	ship["life"] = 0.0
	sea["life"] = 0.0
	await _crit_done(a, d)


## Varangian close critical: a guardsman, bored on duty, once cut his name into
## the marble of Hagia Sophia. Seven blows, faster and faster, and every one
## leaves a rune hanging over the foe; the last swing brings the lot down.
func anim_halfdan_was_here(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var near := d.position.x - dir * (_reach(a, d) + 2.0)
	if (near - a.position.x) * dir > 0.0:
		a.position.x = near
	d.reacting = true
	var runes: Array[Dictionary] = []
	var cx := clampf(d.position.x, 56.0, W - 56.0)
	var y := GROUND - 66.0 - _tall(d)
	for k in 7:
		var up := k % 2 == 1
		a.set_pose("lowwind" if up else "windup")
		await wait(5 if k < 2 else 2)
		a.set_pose("slash_up" if up else "slash", {"echo": 2})
		_arc(a, 80 if up else -110, -80 if up else 60, 26, VARANGIAN_COL)
		# it reads from left to right, whichever side he stands on
		var e := {"type": "axerune", "id": k, "p": Vector2(cx + (k - 3) * 14.0, y), "draw": 0.0, "hot": 0.0, "life": 1.0, "age": 0.0}
		fx.append(e)
		runes.append(e)
		_light_hit(a, d)
		_sparks(e["p"], dir, 4)
		sfx("parry", 0.9 + k * 0.05, -3.0)
		d.set_pose("hurt", {"lean": 12 if up else -22, "crouch": 2 + k % 3})
		shake = 2.5
		await _ease_fx(e, "draw", 1.0, 6 if k < 2 else 4)
	a.set_pose("windup", {"lean": -16})
	a.glint = 1.0
	sfx("charge", 1.2)
	for i in 12:
		for e in runes:
			e["hot"] = (i + 1) / 12.0
		await wait(1)
	a.set_pose("slash", {"echo": 3})
	_arc(a, -120, 85, 28, Color.WHITE)
	for i in 4:
		var f := (i + 1) / 4.0
		for k in 7:
			runes[k]["p"] = Vector2(lerpf(cx + (k - 3) * 14.0, d.position.x + (k - 3) * 3.0, f), lerpf(y, GROUND - 24.0, f * f))
		await wait(1)
	for e in runes:
		e["life"] = 0.0
	impact(a, d, true)
	d.reacting = true
	d.set_pose("hurt", {"lean": -34, "crouch": 8})
	shake = 11.0
	_embers(d.position + Vector2(0, -22), 30, 14.0)
	fx.append({"type": "kiring", "p": d.position + Vector2(0, -24), "r": 4.0, "life": 1.0, "age": 0.0})
	_callout("HALFDAN WAS HERE.", Vector2(cx, y - 6.0), VARANGIAN_COL)
	await wait(30)
	await _crit_done(a, d)


## Tlingit warrior far critical: it was dark, in the beginning, because
## somebody kept the daylight in a box. Raven stole it. The lid comes up, Raven
## goes over with the light in his beak, and he runs in under the glare.
func anim_box_of_daylight(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("idle", {"noweapon": true, "box": true, "arm": 50})
	sfx("click", 0.7, 4.0)
	await _tween_dim(0.94, 10)
	await wait(6)
	_callout("DAYLIGHT.", a.position + Vector2(0, -70), TLINGIT_COL)
	a.set_pose("ready", {"noweapon": true, "box": true, "arm": -30})
	var lid := a.position + Vector2(dir * 16, -34)
	# the light is in his beak: the bird hangs back from it by that much
	var beak := Vector2(dir * 35.0, 1.0)
	var bird := {"type": "daylightraven", "p": lid - beak, "facing": float(dir), "span": 0.0, "sun": 0.0, "life": 1.0, "age": 0.0}
	fx.append(bird)
	sfx("shine", 0.7, 4.0)
	for i in 10:
		bird["sun"] = 4.0 * (i + 1) / 10.0
		dim = lerpf(0.94, 0.7, (i + 1) / 10.0)
		await wait(1)
	sfx("whoosh", 0.7, 4.0)
	var high := Vector2(W * 0.5 - dir * 26.0, 66.0)
	for i in 24:
		var f := smoothstep(0.0, 1.0, (i + 1) / 24.0)
		bird["span"] = minf(1.0, f * 1.8)
		bird["sun"] = lerpf(4.0, 8.0, f)
		bird["p"] = (lid - beak).lerp(high, f) + Vector2(-dir * sin(f * PI) * 22.0, 0)
		dim = lerpf(0.7, 0.35, f)
		if i % 10 == 0:
			sfx("wind", 1.4, -4.0)
		await wait(1)
	# all of it at once
	flash = 1.0
	sfx("purge", 1.1)
	d.reacting = true
	d.set_pose("hurt", {"lean": -24, "arm": -60})
	a.set_pose("crit_dash")
	a.glint = 1.0
	for i in 12:
		bird["sun"] = 8.0 + sin((i + 1) / 12.0 * PI) * 9.0
		dim = lerpf(0.35, 0.0, (i + 1) / 12.0)
		await wait(1)
	a.trail = true
	sfx("whoosh", 1.2, 3.0)
	var off := bird["p"] as Vector2
	await _run_to(a, d.position.x - dir * _reach(a, d), 14.0)
	a.set_pose("thrust", {"echo": 2})
	_streak_fx(d.position + Vector2(-dir * 6, -20), 46.0)
	a.trail = false
	impact(a, d, true)
	d.reacting = true
	d.set_pose("hurt", {"lean": -36, "crouch": 6})
	shake = 9.0
	_embers(d.position + Vector2(0, -24), 20, 10.0, Color(1.0, 0.85, 0.4))
	for i in 28:
		# away over the edge of the world, where he let it go
		var f := (i + 1) / 28.0
		bird["p"] = off + Vector2(dir * f * f * 230.0, -f * f * 70.0)
		await wait(1)
	bird["life"] = 0.0
	await _crit_done(a, d)


## Tlingit warrior close critical: in with one end of the dagger, and while it
## is still there his fist turns over and the other end comes up through them.
func anim_the_other_end(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var near := d.position.x - dir * _reach(a, d)
	a.set_pose("thrust_wind")
	await wait(6)
	a.trail = true
	sfx("whoosh", 1.2)
	a.position.x = near + dir * 3.0
	a.set_pose("thrust", {"echo": 2})
	_streak_fx(d.position + Vector2(-dir * 8, -20), 30.0)
	_light_hit(a, d)
	d.reacting = true
	d.set_pose("hurt", {"lean": 16, "crouch": 4})
	shake = 3.0
	await wait(9)
	# the fist turns over, down by his hip
	for i in 7:
		var f := (i + 1) / 7.0
		a.set_pose("lowwind", {"sword": lerpf(0.0, 200.0, f), "lean": 12, "crouch": 5, "flip": true})
		await wait(1)
	a.glint = 1.0
	sfx("shine", 1.4)
	await wait(6)
	a.position.x = near + dir * 8.0
	sfx("whoosh", 0.9, 3.0)
	a.set_pose("slash_up", {"flip": true, "sword": -150, "echo": 3})
	_arc(a, 80, -100, 24, Color.WHITE)
	fx.append({"type": "slice", "p": d.position + Vector2(0, -24 - _tall(d)), "len": 62.0, "ang": -1.0 * dir, "life": 1.0, "age": 0.0})
	a.trail = false
	impact(a, d, true)
	d.reacting = true
	shake = 9.0
	var up := 0.0 if _hefty(d) else 14.0
	for i in 16:
		d.position.y = GROUND - sin((i + 1) / 16.0 * PI) * up
		d.set_pose("hurt", {"lean": -36, "crouch": 4})
		await wait(1)
	d.position.y = GROUND
	_dust(d.position)
	await wait(14)
	a.position.x = near
	await _crit_done(a, d)


## Praetorian far critical: the spear first, and it sticks in their guard and
## drags it down; then him, behind the shield, at a run. He takes the spear back
## out on the way past and returns it.
func anim_lancea_and_shield(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("thrust_wind")
	a.glint = 0.8
	await wait(8)
	a.set_pose("thrust", {"noweapon": true, "echo": 1})
	sfx("whoosh", 1.0, 3.0)
	var stuck := Vector2(d.position.x - dir * (20.0 + d.front_pad * 0.6), GROUND - 22.0)
	var spear := {"type": "javelin", "p": a.position + Vector2(dir * 16, -22), "v": Vector2(dir * 540.0, 0), "facing": float(dir),
		"ang": 0.0, "pal": a.pal, "life": 1.0, "age": 0.0}
	fx.append(spear)
	while (stuck.x - float(spear["p"].x)) * dir > 4.0:
		await wait(1)
	spear["v"] = Vector2.ZERO
	spear["p"] = stuck
	_light_hit(a, d)
	sfx("parry", 0.8)
	d.reacting = true
	d.set_pose("hurt", {"lean": -18, "crouch": 2})
	shake = 4.0
	# the shaft sags, and takes the foe's guard with it, as he comes
	a.trail = true
	var stop := d.position.x - dir * (_reach(a, d) - 8.0)
	var k := 0
	while k < 8 or absf(stop - a.position.x) > 0.5:
		var f := minf(1.0, (k + 1) / 8.0)
		spear["ang"] = -0.45 * f
		spear["p"] = stuck + Vector2(0, 5.0 * f)
		d.set_pose("hurt", {"lean": lerpf(-18.0, 20.0, f), "crouch": 2.0 + 3.0 * f})
		if k >= 3:
			a.position.x = move_toward(a.position.x, stop, 9.0)
			a.set_pose("charge", {"bash": 0.6, "noweapon": true})
			if k % 4 == 0:
				_dust(a.position)
		k += 1
		await wait(1)
	# shield
	a.set_pose("ready", {"bash": 1.0, "lean": 24, "noweapon": true, "echo": 1})
	_light_hit(a, d)
	sfx("armor", 0.8, 3.0)
	fx.append({"type": "kiring", "p": d.position + Vector2(-dir * 8, -24), "r": 3.0, "life": 1.0, "age": 0.0})
	d.set_pose("hurt", {"lean": -30, "crouch": 4})
	shake = 6.0
	await wait(6)
	# and the spear back, the short way
	spear["life"] = 0.0
	_sparks(stuck, -dir, 8)
	sfx("click", 0.8, 4.0)
	a.set_pose("thrust_wind", {"lean": -12})
	a.glint = 1.0
	await wait(7)
	a.set_pose("thrust", {"echo": 3})
	_streak_fx(d.position + Vector2(-dir * 8, -22), 52.0)
	a.trail = false
	impact(a, d, true)
	d.reacting = true
	d.set_pose("hurt", {"lean": -38, "crouch": 6})
	shake = 10.0
	_dust(d.position)
	await wait(28)
	a.position.x = d.position.x - dir * _reach(a, d)
	await _crit_done(a, d)


## Praetorian close critical: the drill. Shield up under the chin, a short stab
## round the rim of it, shield again, and then the whole weight behind the spear.
func anim_guard_drill(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var near := d.position.x - dir * _reach(a, d)
	d.reacting = true
	a.trail = true
	for k in 2:
		a.set_pose("ready", {"bash": 0.0, "lean": -8, "crouch": 4})
		await wait(4 - k)
		a.position.x = near + dir * 9.0
		a.set_pose("ready", {"bash": 1.0, "lean": 24, "echo": 1})
		_light_hit(a, d)
		sfx("armor", 0.9 - k * 0.1, 3.0)
		fx.append({"type": "kiring", "p": d.position + Vector2(-dir * 8, -24), "r": 2.0 + k * 2.0, "life": 1.0, "age": 0.0})
		d.set_pose("hurt", {"lean": -24 - k * 8, "crouch": 2})
		shake = 4.0 + k * 2.0
		await wait(6)
		if k == 0:
			a.position.x = near + dir * 2.0
			a.set_pose("thrust", {"bash": 0.5, "echo": 1})
			_streak_fx(d.position + Vector2(-dir * 10, -20), 26.0)
			_light_hit(a, d)
			d.set_pose("hurt", {"lean": 16, "crouch": 5})
			shake = 3.0
			await wait(6)
	a.position.x = near - dir * 6.0
	a.set_pose("thrust_wind", {"lean": -14, "crouch": 5})
	a.glint = 1.0
	sfx("shine", 1.3)
	await wait(10)
	a.position.x = near
	a.set_pose("thrust", {"echo": 3})
	_streak_fx(d.position + Vector2(-dir * 6, -22), 60.0)
	a.trail = false
	impact(a, d, true)
	d.reacting = true
	d.set_pose("hurt", {"lean": -38, "crouch": 7})
	shake = 10.0
	_dust(d.position)
	_dust(a.position)
	await wait(28)
	await _crit_done(a, d)
