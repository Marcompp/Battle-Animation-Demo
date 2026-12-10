extends Node2D
## Battle-scene director in the style of 16-bit tactics-RPG battle animations:
## snappy key-frame poses, dash-in melee, slash arcs, white hit flashes,
## screen shake, HP that drains tick by tick, critical wind-ups with
## afterimages, a "go-through" critical counter, and a ranged wind blade.
##
## Keys: 1-7 pick a scene, R replays, TAB toggles slow motion.

signal tick

const Fighter = preload("res://fighter.gd")

const W := 256
const H := 224
const GROUND := 150.0
const PANEL_Y := 168.0

const REACH := 34.0      # striking distance
const RUN_LIMIT := 42.0  # farther than this -> run up first

const SCENES := ["chain", "dodge", "crit", "counter", "ranged", "random", "aftercut"]
const TITLES := {
	"chain": "1 HIT CHAIN",
	"dodge": "2 DODGE AND RUN-UP",
	"crit": "3 FAR CRITICAL - DASH",
	"counter": "4 CLOSE CRITICAL - CROSS CUT",
	"ranged": "5 WIND BLADE - RANGED",
	"random": "6 RANDOM BATTLE",
	"aftercut": "7 CROSS CUT - BATTLE GOES ON",
}

static var start_with := ""
static var slow := false

var player: Fighter
var enemy: Fighter
var fx_layer := Node2D.new()
var ui_layer := Node2D.new()
var fx: Array = []
var flash := 0.0
var dim := 0.0
var fade := 1.0
var shake := 0.0
var t := 0.0
var caption := ""
var current := "chain"
var banner := ""
var banner_t := 0.0
var active: Object = null
var rng := RandomNumberGenerator.new()


# ---------------------------------------------------------------- setup

func _ready() -> void:
	RenderingServer.set_default_clear_color(Color(0.04, 0.04, 0.08))
	Engine.time_scale = 0.3 if slow else 1.0
	rng.randomize()
	enemy = _make("VORN", "IRON BLADE", 30, 8, 72, 6, 80.0, 1, Color(1.0, 0.6, 0.7), {
		"hair": Color("#20202a"), "skin": Color("#d9a878"), "tunic": Color("#6a2e6e"),
		"tunic2": Color("#4a1e4e"), "coat": Color("#4f6b2e"), "pants": Color("#3a3a30"),
		"boots": Color("#2e2a22"), "belt": Color("#a07030"), "blade": Color("#c8ccd4"),
		"blade_hi": Color("#f0f0f0"), "gold": Color("#a08040"), "grip": Color("#3a2a1a"),
		"band": Color("#b03030"), "eye": Color("#100808")})
	player = _make("CORIN", "STEEL BLADE", 32, 10, 88, 18, 176.0, -1, Color(0.6, 0.85, 1.0), {
		"hair": Color("#6b3e26"), "skin": Color("#f2c79a"), "tunic": Color("#2b4c9a"),
		"tunic2": Color("#1d3370"), "coat": Color("#c43c3c"), "pants": Color("#3a3048"),
		"boots": Color("#5a3a22"), "belt": Color("#e0b040"), "blade": Color("#dfe8f0"),
		"blade_hi": Color("#ffffff"), "gold": Color("#e8c040"), "grip": Color("#6a3a20"),
		"band": Color("#e8e8e8"), "eye": Color("#1a1020")})
	add_child(fx_layer)
	add_child(ui_layer)
	fx_layer.draw.connect(_draw_fx)
	ui_layer.draw.connect(_draw_ui)
	_main()


func _make(n: String, wpn: String, hp: int, dmg: int, hit: int, crt: int, x: float, fc: int, gcol: Color, pal: Dictionary) -> Fighter:
	var f := Fighter.new()
	f.display_name = n
	f.weapon = wpn
	f.max_hp = hp
	f.dmg = dmg
	f.hit = hit
	f.crt = crt
	f.home_x = x
	f.home_facing = fc
	f.ground_y = GROUND
	f.ghost_col = gcol
	f.pal = pal
	add_child(f)
	return f


func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo:
		var k: int = e.keycode
		if k >= KEY_1 and k <= KEY_7:
			start_with = SCENES[k - KEY_1]
			get_tree().reload_current_scene()
		elif k == KEY_R:
			start_with = current
			get_tree().reload_current_scene()
		elif k == KEY_TAB:
			slow = not slow
			Engine.time_scale = 0.3 if slow else 1.0


func _process(delta: float) -> void:
	t += delta
	flash = maxf(0.0, flash - delta * 3.5)
	shake = maxf(0.0, shake - delta * 20.0)
	position = Vector2(rng.randf_range(-shake, shake), rng.randf_range(-shake, shake)).round() if shake > 0.3 else Vector2.ZERO
	banner_t = maxf(0.0, banner_t - delta)
	_update_fx(delta)
	queue_redraw()
	fx_layer.queue_redraw()
	ui_layer.queue_redraw()
	tick.emit()


## Wait a number of 60fps frames (respects slow motion). Awaiting our own
## signal means pending coroutines simply die when the scene is reloaded.
func wait(frames: float) -> void:
	var target := frames / 60.0 - 0.0001
	var el := 0.0
	while el < target:
		await tick
		el += get_process_delta_time()


# ---------------------------------------------------------------- scenes

func _main() -> void:
	var idx := 0
	if start_with != "":
		idx = SCENES.find(start_with)
		start_with = ""
	while true:
		await run_scene(SCENES[idx])
		idx = (idx + 1) % SCENES.size()


func reset() -> void:
	for f in [player, enemy]:
		f.hp = f.max_hp
		f.shown_hp = f.max_hp
		f.alpha = 1.0
		f.position = Vector2(f.home_x, GROUND)
		f.facing = f.home_facing
		f.trail = false
		f.ghosts.clear()
		f.stance = "neutral"
		f.reacting = false
		f.set_pose("idle")
	dim = 0.0
	active = null
	fx.clear()


## A scene is ONE continuous battle: attack -> counter -> follow-up, each
## blow chaining from wherever the units ended up. Nobody walks home.
func run_scene(sc: String) -> void:
	current = sc
	reset()
	if sc == "ranged":
		enemy.position.x = 56.0
		player.position.x = 200.0
	caption = TITLES[sc]
	await _tween_fade(0.0, 20)
	await wait(30)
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
			plan = [[player, enemy, "ranged", "hit"], [player, enemy, "ranged", "miss"]]
		"aftercut":
			# after the cross cut Corin stands behind Vorn facing away: Vorn
			# turns to hit back, then Corin turns when his turn comes around
			plan = [[enemy, player, "melee", "hit"], [player, enemy, "melee", "crit"],
				[enemy, player, "melee", "hit"], [player, enemy, "melee", "miss"],
				[enemy, player, "melee", "hit"], [player, enemy, "melee", "hit"]]
		"random":
			# trade blows until someone falls (the loop below stops on a death)
			for i in 100:
				var a: Fighter = player if i % 2 == 0 else enemy
				plan.append([a, enemy if a == player else player, "melee", _roll(a)])
	for s in plan:
		if await exchange(s[0], s[1], s[2], s[3]):
			break
	active = null
	await wait(70)
	await _tween_fade(1.0, 24)
	await wait(10)


func _roll(a: Fighter) -> String:
	if rng.randi_range(0, 99) < a.crt:
		return "crit"
	return "hit" if rng.randi_range(0, 99) < a.hit else "miss"


## One blow. Returns true if the defender died. The next blow starts as soon
## as the HP has finished scrolling and the defender has finished reacting.
func exchange(a: Fighter, d: Fighter, kind: String, outcome: String) -> bool:
	active = a
	var amount := 0
	if outcome == "hit":
		amount = a.dmg
	elif outcome == "crit":
		amount = a.dmg * 2
	d.hp = maxi(0, d.hp - amount)
	await _face(a, d)
	if kind == "ranged":
		await anim_ranged(a, d, outcome)
	elif outcome == "crit":
		# the crit is chosen by distance: close -> cross cut, far -> dash
		if absf(d.position.x - a.position.x) <= RUN_LIMIT:
			await anim_crit_through(a, d)
		else:
			await anim_crit_rush(a, d)
	else:
		await anim_melee(a, d, outcome)
	while d.shown_hp > d.hp or d.reacting:
		await wait(1)
	if d.hp <= 0:
		await die(d)
		return true
	await wait(6)
	return false


# ---------------------------------------------------------------- animations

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
	await _close_in(a, d)
	if a.stance == "low":
		await _upstrike(a, d, outcome)
	else:
		await _downstrike(a, d, outcome)


func _close_in(a: Fighter, d: Fighter) -> void:
	if absf(d.position.x - a.position.x) <= RUN_LIMIT:
		return
	if a.stance == "neutral":
		a.set_pose("ready")
		await wait(6)
	var target_x := d.position.x - a.facing * REACH
	var k := 0
	while absf(target_x - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, target_x, 8.0)
		a.set_pose("run" if k % 2 == 0 else "run2")
		k += 1
		await wait(2)
	a.stance = "neutral"
	a.set_pose("ready")
	await wait(3)


func _downstrike(a: Fighter, d: Fighter, outcome: String) -> void:
	# sword already raised after an upward strike -> very short wind-up
	var windup: int = {"neutral": 8, "dodged": 6, "high": 3}.get(a.stance, 8)
	a.set_pose("windup")
	if outcome == "miss":
		_dodge(d, _away(a, d))
	await wait(windup)
	a.set_pose("slash")
	_arc(a, -110, 70, 20, Color.WHITE)
	if outcome != "miss":
		impact(a, d, false)
	a.stance = "low"
	await wait(14)


func _upstrike(a: Fighter, d: Fighter, outcome: String) -> void:
	a.set_pose("lowwind")
	if outcome == "miss":
		_dodge(d, _away(a, d))
	await wait(4)
	a.set_pose("slash_up")
	_arc(a, 80, -90, 19, Color(0.9, 0.95, 1.0))
	if outcome != "miss":
		impact(a, d, false)
	a.stance = "high"
	await wait(14)


func _crit_charge(a: Fighter) -> void:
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
	var target_x := d.position.x - dir * (REACH - 2.0)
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
		impact(a, d, false)
	await wait(10)


func impact(a: Fighter, d: Fighter, heavy: bool) -> void:
	d.flash = 1.0
	flash = 1.0 if heavy else 0.55
	shake = 6.0 if heavy else 3.0
	var away := _away(a, d)
	_sparks(d.position + Vector2(-away * 5, -18), away, 16 if heavy else 9)
	_knock(d, away, 10.0 if heavy else 4.0)
	_drain(d)


func _light_hit(a: Fighter, d: Fighter) -> void:
	d.flash = 0.8
	flash = 0.25
	shake = 1.5
	var away := _away(a, d)
	_sparks(d.position + Vector2(-away * 5, -18), away, 5)


## A hit only flashes and nudges the defender; they keep their stance/pose.
func _knock(d: Fighter, push: int, px: float) -> void:
	d.reacting = true
	for i in int(px / 2.0):
		d.position.x = clampf(d.position.x + push * 2, 20.0, W - 20.0)
		await wait(1)
	d.reacting = false


func _drain(d: Fighter) -> void:
	while d.shown_hp > d.hp:
		d.shown_hp -= 1
		await wait(2)


## A dodge is a backstep; the unit stays where it lands.
## Direction pointing from the attacker to the defender (knockback/backstep).
func _away(a: Fighter, d: Fighter) -> int:
	return 1 if d.position.x > a.position.x else -1


func _dodge(d: Fighter, away: int) -> void:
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


func die(d: Fighter) -> void:
	await wait(14)
	d.set_pose("fallen")
	for i in 10:
		d.flash = 1.0 if i % 2 == 0 else 0.0
		await wait(3)
	var n := 40
	for i in n:
		d.alpha = 1.0 - float(i + 1) / n
		d.flash = 0.6
		await wait(1)
	d.alpha = 0.0
	banner = d.display_name + " DEFEATED"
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

# ---------------------------------------------------------------- effects

func _arc(a: Fighter, from_deg: float, to_deg: float, r: float, col: Color) -> void:
	fx.append({"type": "arc", "c": a.position + Vector2(a.facing * 9, -20), "facing": a.facing,
		"from": from_deg, "to": to_deg, "r": r, "col": col, "life": 1.0, "age": 0.0})


func _sparks(p: Vector2, dir: int, n: int) -> void:
	for i in n:
		var v := Vector2.from_angle(rng.randf_range(-1.2, 1.2)) * rng.randf_range(60, 160)
		v.x *= dir
		fx.append({"type": "spark", "p": p, "v": v, "col": Color(1, 1, 0.7), "life": 1.0, "age": 0.0})


func _pillars(a: Fighter) -> void:
	for ox in [-12.0, 12.0]:
		fx.append({"type": "pillar", "x": a.position.x + ox, "life": 1.0, "age": 0.0})


func _text_pop(s: String, p: Vector2) -> void:
	fx.append({"type": "text", "s": s, "p": p, "life": 1.0, "age": 0.0})


func _update_fx(delta: float) -> void:
	var extra: Array = []
	for e in fx:
		e["age"] += delta
		match e["type"]:
			"spark":
				e["p"] += e["v"] * delta
				e["v"] *= 0.9
				e["life"] -= delta * 3.0
			"arc":
				if e["age"] > 0.07:
					e["life"] -= delta * 3.2
			"pillar":
				e["life"] -= delta * 2.5
			"streak":
				e["life"] -= delta * 1.8
			"cut":
				e["life"] -= delta * 2.0
			"text":
				e["p"] += Vector2(0, -12.0 * delta)
				e["life"] -= delta * 1.2
			"wave":
				e["p"] += e["v"] * delta
				if e["p"].x < -30 or e["p"].x > W + 30:
					e["life"] = 0.0
				elif rng.randf() < 0.6:
					extra.append({"type": "spark", "p": e["p"] + Vector2(0, rng.randf_range(-8, 8)),
						"v": Vector2(-e["facing"] * 20.0, rng.randf_range(-10, 10)), "col": Color(1, 0.85, 0.3), "life": 0.7, "age": 0.0})
	fx.append_array(extra)
	fx = fx.filter(func(e): return e["life"] > 0.0)


func _crescent(ci: CanvasItem, c: Vector2, fc: float, a0: float, a1: float, r: float, thick: float, col: Color) -> void:
	if absf(a1 - a0) < 3.0:
		return
	var n := 12
	var outer := PackedVector2Array()
	var inner := PackedVector2Array()
	for i in n + 1:
		var f := float(i) / n
		var ang := deg_to_rad(lerpf(a0, a1, f))
		var d := Vector2(cos(ang) * fc, sin(ang))
		var th := 0.6 + thick * sin(f * PI)
		outer.append(c + d * r)
		inner.append(c + d * (r - th))
	inner.reverse()
	ci.draw_colored_polygon(outer + inner, col)


func _draw_fx() -> void:
	var L := fx_layer
	for e in fx:
		var life: float = e["life"]
		match e["type"]:
			"arc":
				var prog := clampf(e["age"] / 0.07, 0.0, 1.0)
				var a1 := lerpf(e["from"], e["to"], prog)
				var col: Color = e["col"]
				col.a = life
				_crescent(L, e["c"], e["facing"], e["from"], a1, e["r"], 6.0, Color(0.55, 0.75, 1.0, life * 0.7))
				_crescent(L, e["c"], e["facing"], e["from"], a1, e["r"] - 1.0, 4.0, col)
			"spark":
				var col: Color = e["col"]
				col.a = life
				L.draw_line(e["p"], e["p"] - e["v"] * 0.03, col, 1.0)
				L.draw_rect(Rect2(e["p"].floor(), Vector2(1, 1)), col)
			"pillar":
				var w := 7.0 * life
				var x: float = e["x"]
				L.draw_colored_polygon(PackedVector2Array([Vector2(x, GROUND - 64), Vector2(x + w * 0.5, GROUND - 30),
					Vector2(x, GROUND + 2), Vector2(x - w * 0.5, GROUND - 30)]), Color(1, 1, 1, life))
			"streak":
				var p: Vector2 = e["p"]
				var hl: float = e["len"] * 0.5
				var th := 0.5 + 1.8 * life
				L.draw_colored_polygon(PackedVector2Array([p + Vector2(-hl, 0), p + Vector2(0, -th), p + Vector2(hl, 0), p + Vector2(0, th)]),
					Color(0.7, 0.85, 1.0, life))
				L.draw_line(p + Vector2(-hl * 0.7, 0), p + Vector2(hl * 0.7, 0), Color(1, 1, 1, life), 1.0)
			"cut":
				var p: Vector2 = e["p"]
				var g := minf(1.0, e["age"] * 12.0) * 14.0
				L.draw_line(p + Vector2(-g, -g), p + Vector2(g, g), Color(1, 1, 1, life), 2.0)
				L.draw_line(p + Vector2(g, -g), p + Vector2(-g, g), Color(0.8, 0.9, 1, life), 1.0)
			"wave":
				var p: Vector2 = e["p"]
				var fc: float = e["facing"]
				_crescent(L, p, fc, -75, 75, 11, 5.0, Color(1, 0.75, 0.15, life))
				_crescent(L, p + Vector2(fc, 0), fc, -60, 60, 10, 2.5, Color(1, 1, 0.75, life))
			"text":
				_text(L, e["s"], e["p"].round(), 2, Color(1, 1, 1, life), true)
	if flash > 0.0:
		L.draw_rect(Rect2(-8, -8, W + 16, PANEL_Y + 8), Color(1, 1, 1, flash * 0.75))


# ---------------------------------------------------------------- background

const SKY := ["#3050a8", "#3c60b4", "#4a70c0", "#5a82cc", "#6c94d6", "#80a6de", "#96b8e6", "#acc8ec"]
const FIELD := [["#6cb04a", 6], ["#62a845", 8], ["#589e40", 10], ["#4e923a", 12], ["#448634", 14], ["#3c7c2e", 30]]


func _draw() -> void:
	# sky bands with a checker dither on each seam
	for i in SKY.size():
		var y0 := -8.0 if i == 0 else i * 12.0
		draw_rect(Rect2(-8, y0, W + 16, i * 12.0 + 12.0 - y0), Color(SKY[i]))
		if i > 0:
			var prev := Color(SKY[i - 1])
			for x in range(-8, W + 8, 2):
				draw_rect(Rect2(x + (i % 2), i * 12, 1, 1), prev)
	# drifting clouds
	for i in 4:
		var cx := fmod(i * 83.0 + t * (4.0 + i * 1.5), W + 80.0) - 40.0
		var cy := 18.0 + i * 13.0
		for j in 3:
			draw_circle(Vector2(cx + j * 8.0, cy + 1.0), 6.0 - absf(j - 1) * 1.5, Color("#c8d8f0"))
			draw_circle(Vector2(cx + j * 8.0, cy - 1.0), 6.0 - absf(j - 1) * 1.5, Color("#f4f8ff"))
	# far mountains, near hills
	draw_colored_polygon(PackedVector2Array([Vector2(-8, 100), Vector2(-8, 80), Vector2(30, 62), Vector2(62, 78), Vector2(100, 58),
		Vector2(140, 76), Vector2(180, 64), Vector2(220, 80), Vector2(264, 66), Vector2(264, 100)]), Color("#6a7fb8"))
	draw_colored_polygon(PackedVector2Array([Vector2(-8, 104), Vector2(-8, 90), Vector2(40, 84), Vector2(90, 92), Vector2(150, 82),
		Vector2(210, 90), Vector2(264, 86), Vector2(264, 104)]), Color("#3f7a4c"))
	# field bands get taller toward the viewer
	var y := 100.0
	for band in FIELD:
		draw_rect(Rect2(-8, y, W + 16, band[1]), Color(band[0]))
		y += band[1]
	for i in 34:
		var gx := float((i * 53) % W)
		var gy := 106.0 + float((i * 37) % 58)
		draw_line(Vector2(gx, gy), Vector2(gx - 1, gy - 2), Color("#2e6a26"), 1.0)
		draw_line(Vector2(gx + 1, gy), Vector2(gx + 2, gy - 2), Color("#2e6a26"), 1.0)
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.72, 0.7, 0.4, 0.35))
	if dim > 0.0:
		draw_rect(Rect2(-8, -8, W + 16, H + 16), Color(0.02, 0.0, 0.08, dim))


# ---------------------------------------------------------------- UI

func _draw_ui() -> void:
	var L := ui_layer
	# caption + key help
	L.draw_rect(Rect2(0, 0, W, 20), Color(0, 0, 0.1, 0.45))
	_text(L, caption, Vector2(4, 3), 1, Color(1, 0.95, 0.7))
	_text(L, "KEYS 1-7 SCENE  R REPLAY  TAB SLOW" + (" ON" if slow else ""), Vector2(4, 12), 1, Color(0.75, 0.8, 0.95))
	# stat windows
	_window(L, enemy, Rect2(2, PANEL_Y + 2, 124, 52), Color("#702030"), Color("#e07070"))
	_window(L, player, Rect2(130, PANEL_Y + 2, 124, 52), Color("#203a78"), Color("#80a8f0"))
	if banner_t > 0.0 and fmod(banner_t, 0.25) > 0.06:
		var bw := banner.length() * 8 - 2
		_text(L, banner, Vector2(roundf((W - bw) * 0.5), 60), 2, Color(1, 0.9, 0.4), true)
	if fade > 0.0:
		L.draw_rect(Rect2(-8, -8, W + 16, H + 16), Color(0, 0, 0, fade))


func _window(L: CanvasItem, f: Fighter, r: Rect2, fill: Color, edge: Color) -> void:
	L.draw_rect(r, fill.darkened(0.35))
	L.draw_rect(Rect2(r.position, Vector2(r.size.x, r.size.y * 0.5)), fill)
	var e := edge
	if active == f:
		e = e.lerp(Color.WHITE, 0.5 + 0.5 * sin(t * 12.0))
	L.draw_rect(r, Color(0.05, 0.03, 0.1), false, 1.0)
	L.draw_rect(r.grow(-1), e, false, 1.0)
	var x := r.position.x + 6
	var y := r.position.y + 5
	_text(L, f.display_name, Vector2(x, y), 1, Color.WHITE)
	_text(L, f.weapon, Vector2(x, y + 8), 1, Color(0.8, 0.8, 0.9))
	_text(L, "HP", Vector2(x, y + 22), 1, Color(1, 0.9, 0.5))
	_text(L, "%2d" % f.shown_hp, Vector2(x + 10, y + 19), 2, Color.WHITE, true)
	var bar := Rect2(x + 36, y + 21, 74, 6)
	L.draw_rect(bar.grow(1), Color(0.05, 0.03, 0.1))
	L.draw_rect(bar, Color(0.25, 0.1, 0.1))
	var ratio := float(f.shown_hp) / f.max_hp
	var bc := Color("#58e070") if ratio > 0.5 else (Color("#f0d040") if ratio > 0.25 else Color("#f05040"))
	L.draw_rect(Rect2(bar.position, Vector2(bar.size.x * ratio, bar.size.y)), bc)
	L.draw_rect(Rect2(bar.position, Vector2(bar.size.x * ratio, 2)), bc.lightened(0.4))
	for nx in range(2, int(bar.size.x), 4):
		L.draw_rect(Rect2(bar.position.x + nx, bar.position.y, 1, bar.size.y), Color(0, 0, 0, 0.25))
	_text(L, "HIT%3d DMG%3d CRT%3d" % [f.hit, f.dmg, f.crt], Vector2(x, y + 36), 1, Color(0.85, 0.9, 1.0))


# 3x5 pixel font
const FONT := {
	"0": "111101101101111", "1": "010110010010111", "2": "111001111100111", "3": "111001111001111",
	"4": "101101111001001", "5": "111100111001111", "6": "111100111101111", "7": "111001001010010",
	"8": "111101111101111", "9": "111101111001111",
	"A": "010101111101101", "B": "110101110101110", "C": "011100100100011", "D": "110101101101110",
	"E": "111100110100111", "F": "111100110100100", "G": "011100101101011", "H": "101101111101101",
	"I": "111010010010111", "J": "001001001101010", "K": "101101110101101", "L": "100100100100111",
	"M": "101111111101101", "N": "110101101101101", "O": "010101101101010", "P": "110101110100100",
	"Q": "010101101110011", "R": "110101110101101", "S": "011100010001110", "T": "111010010010010",
	"U": "101101101101111", "V": "101101101101010", "W": "101101111111101", "X": "101101010101101",
	"Y": "101101010010010", "Z": "111001010100111",
	"-": "000000111000000", ":": "000010000010000", "/": "001001010100100", "!": "010010010000010",
	".": "000000000000010",
}


func _text(ci: CanvasItem, s: String, pos: Vector2, sc: int, col: Color, outline: bool = false) -> void:
	if outline:
		var oc := Color(0.05, 0.03, 0.1, col.a)
		for o in [Vector2(-1, 0), Vector2(1, 0), Vector2(0, -1), Vector2(0, 1)]:
			_text(ci, s, pos + o, sc, oc)
	var x := pos.x
	for ch in s:
		var g: String = FONT.get(ch, "")
		for i in g.length():
			if g[i] == "1":
				ci.draw_rect(Rect2(x + (i % 3) * sc, pos.y + int(i / 3.0) * sc, sc, sc), col)
		x += 4 * sc
