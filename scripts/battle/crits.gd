extends "res://scripts/battle/animations.gd"
## Criticals and basic attacks of the newer characters, the ones hooked up through CRITS
## in base.gd. An effect only one of them uses is drawn here too, by a "custom" fx.


# ---- shared ----

## An effect drawn by its own function, draw.call(canvas, e). "fade" is how fast it goes
## (0: it stays until told to).
func _custom(draw: Callable, at: Vector2, extra: Dictionary = {}) -> Dictionary:
	var e := {"type": "custom", "draw": draw, "p": at, "life": 1.0, "age": 0.0}
	e.merge(extra, true)
	fx.append(e)
	return e


## The foe's middle, wherever that is on something their size.
func _mid(d: Fighter) -> Vector2:
	return d.position + Vector2(0, -20 - _tall(d) * 0.6)


## Sends d skidding dx px along the ground, slowing down, held in the hurt pose.
func _skid(d: Fighter, dx: float, frames: int, extra: Dictionary = {}) -> void:
	var x0 := d.position.x
	var x1 := clampf(x0 + dx, 20.0, W - 20.0)
	for i in frames:
		var f := float(i + 1) / frames
		d.reacting = true
		d.position.x = lerpf(x0, x1, 1.0 - (1.0 - f) * (1.0 - f))
		d.set_pose("hurt", extra)
		if i % 4 == 0:
			_dust(d.position)
		await wait(1)
	d.reacting = false


## The end of these criticals: the foe let go of, the light back up, and the attacker
## left in the pose they finished in.
func _crit_end(a: Fighter, d: Fighter) -> void:
	a.trail = false
	a.alpha = 1.0
	d.reacting = false
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## A white line of light from u to v, for a blow too fast to see ("w" wide).
func _draw_beamline(L: CanvasItem, e: Dictionary) -> void:
	var c: Color = e["col"]
	var w: float = e["w"]
	L.draw_line(e["p"], e["q"], Color(c.r, c.g, c.b, 0.45 * e["life"]), w * 2.4)
	L.draw_line(e["p"], e["q"], Color(1, 1, 1, e["life"]), w)


# ---- the sumo ----

## Sumo far critical: one leg up, sideways to the sky, and down; the ground jumps, and
## so does the foe. Then the charge off the line, all of him at once.
func anim_tachiai(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	for i in 12:
		var f := sin((i + 1) / 12.0 * PI * 0.5)
		a.set_pose("crit_ready", {"lean": -20.0 * f, "crouch": 0, "stance": 7, "arm": 100, "arm2": 125, "kick": f, "kang": 70.0 - 62.0 * f})
		await wait(1)
	await wait(7)
	a.set_pose("ready", {"crouch": 7, "stance": 13, "arm": 70, "arm2": 100, "lean": 8})
	sfx("boom", 1.0)
	shake = 8.0
	_dust(a.position + Vector2(dir * 14, 0))
	_earth_burst(a.position.x + dir * 14.0, 10)
	for i in 2:
		fx.append({"type": "tremor", "p": Vector2(a.position.x + dir * 14.0, GROUND + 2.0), "r": 6.0 + i * 12.0, "col": Color(0.95, 0.8, 0.55), "life": 1.0, "age": 0.0})
	d.reacting = true
	for i in 10:
		var f := (i + 1) / 10.0
		if i == 2:
			d.set_pose("hurt", {"lean": 14})
		d.position.y = GROUND - sin(f * PI) * (4.0 if _hefty(d) else 9.0)
		await wait(1)
	d.position.y = GROUND
	# fists on the ground, eye to eye
	a.set_pose("charge", {"lean": 44, "crouch": 8, "stance": 10, "arm": 70, "arm2": 80})
	await wait(9)
	a.trail = true
	sfx("whoosh", 0.7, 4.0)
	var stop := d.position.x - dir * (_reach(a, d) - 6.0)
	var k := 0
	while absf(stop - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, stop, 10.0)
		a.set_pose("charge", {"stance": 12 if (k / 2) % 2 == 0 else 4})
		if k % 2 == 0:
			_dust(a.position)
		k += 1
		await wait(1)
	a.set_pose("charge", {"lean": 40, "stance": 15, "arm": -4, "arm2": 0, "echo": 1})
	impact(a, d, true)
	sfx("thud", 0.7, 3.0)
	shake = 11.0
	fx.append({"type": "kiring", "p": _mid(d), "r": 6.0, "life": 1.0, "age": 0.0})
	await wait(2)
	a.trail = false
	await _skid(d, dir * (18.0 if _hefty(d) else 46.0), 16, {"lean": -34})
	a.set_pose("thrust", {"lean": 16, "crouch": 6})
	await wait(10)
	await _crit_end(a, d)


## The straw ring of a dohyo, seen from the side ("p" its middle, "r" half its width).
func _draw_dohyo(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var r: float = e["r"]
	var a: float = e["life"] * float(e["a"])
	L.draw_set_transform(p, 0.0, Vector2(1, 0.2))
	L.draw_circle(Vector2.ZERO, r, Color(0.8, 0.62, 0.38, 0.3 * a))
	L.draw_arc(Vector2.ZERO, r, 0, TAU, 48, Color(0.35, 0.24, 0.1, 0.9 * a), 9.0)
	L.draw_arc(Vector2.ZERO, r, 0, TAU, 48, Color(0.93, 0.8, 0.45, a), 5.0)
	L.draw_set_transform(Vector2.ZERO)
	for i in 16:
		var ang := (i + 0.5) / 16.0 * TAU
		var q := p + Vector2(cos(ang) * r, sin(ang) * r * 0.2)
		L.draw_line(q + Vector2(0, -1), q + Vector2(1, 1), Color(0.5, 0.35, 0.14, a), 1.0)


## Sumo close critical: a ring of straw closes round the two of them. Palm after palm
## walks the foe back to the edge of it, and the last one puts them out.
func anim_out_of_the_ring(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var ring := _custom(_draw_dohyo, Vector2(d.position.x - dir * 14.0, GROUND + 3.0), {"r": 10.0, "a": 0.0})
	a.set_pose("ready", {"crouch": 7})
	for i in 10:
		ring["r"] = lerpf(10.0, 58.0, (i + 1) / 10.0)
		ring["a"] = (i + 1) / 10.0
		await wait(1)
	await _run_to(a, d.position.x - dir * (_reach(a, d) - 5.0), 8.0)
	var gap := (d.position.x - a.position.x) * dir
	d.reacting = true
	for k in 6:
		var left := k % 2 == 1
		a.set_pose("slash", {"arm": 60 if left else -6, "arm2": -4 if left else 70, "lean": 20, "echo": 2, "stance": 11 if left else 7})
		_light_hit(a, d)
		sfx("thud", 1.4 + k * 0.05)
		d.set_pose("hurt", {"lean": -14 if left else -22})
		for i in 5:
			d.position.x = clampf(d.position.x + dir * 0.9, 20.0, W - 20.0)
			a.position.x = d.position.x - dir * gap
			await wait(1)
	a.set_pose("windup", {"arm": 70, "arm2": 80, "crouch": 8, "lean": -4})
	a.glint = 1.0
	await wait(9)
	a.trail = true
	a.position.x += dir * 4.0
	a.set_pose("thrust", {"lean": 34, "stance": 16, "echo": 3})
	impact(a, d, true)
	sfx("boom", 1.3)
	shake = 10.0
	_streak_fx(_mid(d), 80.0)
	await wait(2)
	a.trail = false
	await _skid(d, dir * (24.0 if _hefty(d) else 52.0), 18, {"lean": -36})
	ring["fade"] = 3.0
	a.set_pose("ready", {"lean": 4, "arm": 60, "arm2": 70})
	await wait(8)
	await _crit_end(a, d)


# ---- Platokles ----

## The ideal Fist, as geometry: a circle, a square and a triangle, drawn in light.
## "k" 0..1 is how much of it has been drawn, "r" the size.
func _draw_form(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var r: float = e["r"]
	var k: float = e["k"]
	var c := Color(1.0, 0.88, 0.5, 0.85 * e["life"])
	L.draw_arc(p, r, -PI / 2.0, -PI / 2.0 + TAU * k, 40, c, 1.0)
	for n: int in [3, 4]:
		var pts := PackedVector2Array()
		var steps := int(ceilf(n * k))
		for i in steps + 1:
			var a := float(i) / n * TAU - PI / 2.0 + (0.0 if n == 3 else PI / 4.0)
			pts.append(p + Vector2.from_angle(a) * r)
		if pts.size() > 1:
			L.draw_polyline(pts, Color(c.r, c.g, c.b, c.a * 0.7), 1.0)


## Platokles far critical: what he throws is only the shadow of a punch. The Form of the
## Fist, perfect and eternal and gold, is up there above him, and it does what his does.
func anim_ideal_fist(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var at := Vector2(clampf(a.position.x - dir * 4.0, 40.0, W - 40.0), GROUND - 78.0)
	var form := _custom(_draw_form, at, {"r": 27.0, "k": 0.0})
	sfx("shine", 0.9)
	for i in 14:
		form["k"] = (i + 1) / 14.0
		await wait(1)
	var fist := {"type": "lightfist", "p": at + Vector2(dir * 8, 0), "r": 0.2, "facing": float(dir), "col": Color(1.0, 0.8, 0.3), "life": 1.0, "age": 0.0}
	fx.append(fist)
	sfx("cast", 0.8)
	for i in 6:
		fist["r"] = lerpf(0.2, 2.3, (i + 1) / 6.0)
		await wait(1)
	# he draws his own back, and so does it
	for i in 12:
		a.set_pose("windup", {"lean": -4 - i, "stance": 11, "arm2": -10})
		fist["p"].x -= dir * 1.0
		await wait(1)
	form["fade"] = 4.0
	a.set_pose("thrust", {"lean": 32, "stance": 15, "echo": 3})
	sfx("whoosh", 0.6, 5.0)
	var p0: Vector2 = fist["p"]
	var p1 := _mid(d) + Vector2(-dir * 4, 0)
	for i in 8:
		var f := (i + 1) / 8.0
		fist["p"] = p0.lerp(p1, f * f)
		await wait(1)
	impact(a, d, true)
	sfx("boom", 0.9)
	shake = 11.0
	fx.append({"type": "kiring", "p": p1, "r": 8.0, "life": 1.0, "age": 0.0})
	for i in 18:
		fx.append({"type": "spark", "p": p1, "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(50, 150), "col": Color(1.0, 0.85, 0.4), "life": 1.0, "age": 0.0})
	await wait(2)
	fist["fade"] = true
	await _skid(d, dir * (12.0 if _hefty(d) else 34.0), 14, {"lean": -30})
	await wait(12)
	await _crit_end(a, d)


## Platokles close critical: the method of his teacher. One question, asked three times,
## each a little harder than the last.
func anim_socratic_method(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _run_to(a, d.position.x - dir * (_reach(a, d) - 4.0), 8.0)
	d.reacting = true
	var over := Vector2(a.position.x, GROUND - 74.0)
	var col := Color(1.0, 0.92, 0.6)
	# a jab
	_callout("WHY", over, col)
	var said: Dictionary = fx.back()
	said["hold"] = true
	a.set_pose("slash", {"echo": 1})
	_light_hit(a, d)
	d.set_pose("hurt", {"lean": -12})
	await wait(12)
	# a knee
	said["life"] = 0.0
	a.set_pose("slash_up", {"lean": 4, "kick": 0.25, "kang": 20.0})
	await wait(5)
	_callout("BUT WHY", over + Vector2(dir * 5, -6), col)
	said = fx.back()
	said["hold"] = true
	a.set_pose("slash_up", {"echo": 1})
	_light_hit(a, d)
	shake = 3.0
	d.set_pose("hurt", {"lean": 24, "crouch": 5})
	await wait(12)
	# and both fists, brought down from as high as they will go
	said["life"] = 0.0
	a.set_pose("crit_ready", {"arm": -98, "arm2": -100, "lean": -16, "point": false})
	a.glint = 1.0
	await wait(12)
	_callout("WHY!", over + Vector2(dir * 12, -14), Color(1.0, 0.7, 0.35))
	said = fx.back()
	said["hold"] = true
	a.set_pose("slash", {"lean": 40, "crouch": 6, "stance": 14, "arm": 34, "arm2": 26, "echo": 2})
	_arc(a, -110, 60, 24, Color(1, 0.95, 0.75))
	impact(a, d, true)
	sfx("boom", 1.1)
	shake = 10.0
	_dust(d.position)
	for i in 18:
		d.reacting = true
		d.set_pose("hurt", {"lean": 40, "crouch": 8})
		await wait(1)
	said["hold"] = false
	a.set_pose("idle", {"arm": -45, "ext": 2.0, "point": true})  # the point stands
	await wait(12)
	await _crit_end(a, d)


# ---- the Jeet Kune Do fighter ----

## A running stream seen from the side, from "p" to "q" along the ground, a crest at its head.
func _draw_stream(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var q: Vector2 = e["q"]
	var a: float = e["life"]
	var n := 14
	var dir := signf(q.x - p.x)
	var top := PackedVector2Array()
	for i in n + 1:
		var f := float(i) / n
		var y := sin(f * 9.0 - e["age"] * 22.0) * 1.6 - 2.0 - 19.0 * pow(f, 4.0)
		top.append(p.lerp(q, f) + Vector2(dir * 7.0 * pow(f, 6.0), y))
	var pts := top.duplicate()
	pts.append(q + Vector2(0, 2))
	pts.append(p + Vector2(0, 2))
	if absf(q.x - p.x) > 6.0 and not Geometry2D.triangulate_polygon(pts).is_empty():
		L.draw_colored_polygon(pts, Color(0.2, 0.55, 0.9, 0.75 * a))
	L.draw_polyline(top, Color(0.85, 0.97, 1.0, a), 1.5)


## Jeet Kune Do far critical: be water. He loses his shape, runs along the ground and
## straight through the foe's feet, and has a shape again on the other side: a kick.
func anim_be_water(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var x0 := a.position.x
	var gap := _reach(a, d) - 2.0
	var x1 := d.position.x + dir * gap
	var behind := x1 > 16.0 and x1 < W - 16.0
	if not behind:
		x1 = d.position.x - dir * gap  # no room back there
	var s := _custom(_draw_stream, Vector2(x0, GROUND + 1.0), {"q": Vector2(x0, GROUND + 1.0)})
	sfx("water", 1.2, 2.0)
	for i in 6:
		a.set_pose("ready", {"crouch": 4 + i})
		a.alpha = 1.0 - (i + 1) / 6.0
		await wait(1)
	_splash(a.position + Vector2(0, -8), 8)
	d.reacting = true
	var struck := false
	for i in 18:
		var f := (i + 1) / 18.0
		var x := lerpf(x0, x1, f)
		s["q"] = Vector2(x, GROUND + 1.0)
		s["p"] = Vector2(lerpf(x0, x1, maxf(0.0, f * 1.6 - 0.6)), GROUND + 1.0)
		if not struck and absf(d.position.x - x) < 10.0:
			struck = true
			_light_hit(a, d)
			d.set_pose("hurt", {"lean": 16})
			_splash(d.position + Vector2(0, -4), 10, dir)
		if i % 3 == 0:
			_splash(Vector2(x, GROUND - 6.0), 2, dir)
		await wait(1)
	s["fade"] = 6.0
	a.position.x = x1
	if behind:
		a.facing = -dir
	_splash(a.position + Vector2(0, -16), 14)
	a.set_pose("lowwind")
	for i in 6:
		a.alpha = (i + 1) / 6.0
		await wait(1)
	await wait(5)
	a.set_pose("slash_up", {"lean": -56, "kang": -8.0, "echo": 3})
	impact(a, d, true)
	sfx("water", 0.8, 2.0)
	shake = 9.0
	_splash(_mid(d), 22, a.facing)
	_streak_fx(_mid(d), 70.0)
	await wait(2)
	await _skid(d, a.facing * (12.0 if _hefty(d) else 36.0), 14, {"lean": -28})
	a.set_pose("ready")
	await wait(8)
	await _crit_end(a, d)


## Jeet Kune Do close critical: his fingertips touch the foe, and everything stops. The
## hand closes. It moves one inch.
func anim_one_inch_punch(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _run_to(a, d.position.x - dir * (21.0 + d.front_pad), 8.0)
	d.reacting = true
	d.set_pose("ready")
	var still := {"lean": 0, "crouch": 3, "stance": 10, "arm": -4, "arm2": 160, "ext": 2.5, "flat": true, "hair": 0}
	a.set_pose("thrust", still)
	await _tween_dim(0.82, 8)
	await wait(20)
	still["flat"] = false
	a.set_pose("thrust", still)
	sfx("click", 0.8)
	a.glint = 1.0
	await wait(16)
	still["lean"] = 9
	still["crouch"] = 4
	a.set_pose("thrust", still)
	a.position.x += dir * 1.5
	impact(a, d, true)
	sfx("boom", 0.8, 3.0)
	shake = 12.0
	var m := _mid(d) + Vector2(-dir * 6, 0)
	for i in 3:
		fx.append({"type": "kiring", "p": m + Vector2(dir * i * 14, 0), "r": 4.0 + i * 5.0, "life": 1.0, "age": 0.0})
	_streak_fx(m + Vector2(dir * 30, 0), 100.0)
	a.set_pose("thrust", still)
	await wait(2)
	await _skid(d, dir * (30.0 if _hefty(d) else 80.0), 20, {"lean": -40, "crouch": 4})
	_dust(d.position)
	await wait(10)
	await _crit_end(a, d)


# ---- the drunken master ----

## The wine gourd, tumbling ("rot"), stopper out.
func _draw_gourd(L: CanvasItem, e: Dictionary) -> void:
	L.draw_set_transform(e["p"], e["rot"], Vector2.ONE)
	for o: float in [1.0, 0.0]:
		var c := Color(0.12, 0.06, 0.04) if o > 0.0 else Color(0.82, 0.5, 0.2)
		L.draw_circle(Vector2(0, 2), 4.2 + o, c)
		L.draw_circle(Vector2(0, -3.4), 2.8 + o, c)
	L.draw_line(Vector2(-2.6, -1), Vector2(2.6, -1), Color(0.85, 0.2, 0.18), 1.6)
	L.draw_circle(Vector2(-1.4, 1), 1.0, Color(1.0, 0.78, 0.45))
	L.draw_set_transform(Vector2.ZERO)


## Wine thrown in an arc from u to v: a spatter of amber drops.
func _wine(p: Vector2, n: int, dir: int) -> void:
	for i in n:
		fx.append({"type": "spark", "p": p + Vector2(rng.randf_range(-4, 4), rng.randf_range(-4, 4)), "v": Vector2(dir * rng.randf_range(-20, 90), -rng.randf_range(10, 110)),
			"col": Color(1.0, 0.72, 0.3) if i % 2 == 0 else Color(1.0, 0.92, 0.7), "life": 1.0, "age": 0.0})


## Drunken master at range: he throws the gourd, and it comes back.
func _gourd_toss(a: Fighter, d: Fighter, outcome: String) -> void:
	var dir := a.facing
	a.set_pose("windup", {"arm2": -110})
	await wait(12)
	a.set_pose("slash", {"arm2": -6, "nogourd": true})
	sfx("throw")
	var p0 := a.position + Vector2(dir * 10, -28)
	var g := _custom(_draw_gourd, p0, {"rot": 0.0})
	var p1 := _mid(d) + Vector2(dir * (26.0 if outcome == "miss" else -4.0), 0)
	var n := maxi(12, int(absf(p1.x - p0.x) / 5.0))
	for i in n:
		var f := (i + 1.0) / n
		g["p"] = p0.lerp(p1, f) + Vector2(0, -sin(f * PI) * 22.0)
		g["rot"] += dir * 0.45
		if outcome == "miss" and i == int(n * 0.6):
			_dodge(d, _away(a, d))
		await wait(1)
	if outcome != "miss":
		_wine(p1, 10, dir)
		impact(a, d, outcome == "crit")
	for i in 20:
		var f := (i + 1.0) / 20.0
		g["p"] = p1.lerp(p0, f) + Vector2(0, -sin(f * PI) * 34.0)
		g["rot"] -= dir * 0.4
		if i == 14:
			a.set_pose("ready", {"arm2": -50, "nogourd": true})
		await wait(1)
	g["life"] = 0.0
	a.set_pose("ready")
	a.stance = "neutral"
	await wait(4)


## Drunken master far critical: have one on him. The gourd goes up in a lazy arc, the foe
## watches it all the way into their face, and never sees who is flying in behind it.
func anim_one_for_the_road(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("windup", {"arm2": 130, "lean": -20})
	await wait(5)
	a.set_pose("slash", {"arm2": -40, "nogourd": true, "lean": 24})
	sfx("throw", 0.9)
	var p0 := a.position + Vector2(dir * 10, -28)
	var p1 := d.position + Vector2(-dir * 5, -30 - _tall(d))
	var g := _custom(_draw_gourd, p0, {"rot": 0.0})
	var x0 := a.position.x
	var x1 := d.position.x - dir * (_reach(a, d) - 8.0)
	for i in 26:
		var f := (i + 1) / 26.0
		g["p"] = p0.lerp(p1, f) + Vector2(0, -sin(f * PI) * 40.0)
		g["rot"] += dir * 0.4
		if i == 8:
			a.trail = true
			sfx("whoosh", 0.9)
		if i >= 8:
			var r := (i - 7) / 24.0
			a.position = Vector2(lerpf(x0, x1, r), GROUND - sin(r * PI) * 34.0)
			a.set_pose("jump", {"nogourd": true, "lean": -30, "kick": 0.4, "kang": 30.0})
		await wait(1)
	d.reacting = true
	_light_hit(a, d)
	_wine(p1, 22, dir)
	sfx("water", 1.4)
	d.set_pose("hurt", {"lean": -16})
	var up0: Vector2 = g["p"]
	for i in 6:
		var r := (i + 19) / 24.0
		a.position = Vector2(lerpf(x0, x1, r), GROUND - sin(r * PI) * 34.0 - 5.0)
		a.set_pose("slash_up", {"nogourd": true, "lean": -70, "kick": 1.0, "kang": 4.0, "arm": 100, "echo": 2})
		g["p"] = up0 + Vector2(-dir * i * 1.5, -i * 5.0)
		await wait(1)
	impact(a, d, true)
	shake = 10.0
	_wine(_mid(d), 14, dir)
	fx.append({"type": "kiring", "p": _mid(d), "r": 6.0, "life": 1.0, "age": 0.0})
	await wait(2)
	a.trail = false
	a.position.y = GROUND
	_dust(a.position)
	# he lands sitting on nothing, a hand out for the gourd
	a.set_pose("ready", {"nogourd": true, "arm2": -80, "crouch": 7, "lean": -14, "reel": 0.0})
	var g0: Vector2 = g["p"]
	var g1 := a.position + Vector2(-dir * 2, -34)
	_skid(d, dir * (12.0 if _hefty(d) else 34.0), 16, {"lean": -30})
	for i in 18:
		var f := (i + 1) / 18.0
		g["p"] = g0.lerp(g1, f) + Vector2(0, -sin(f * PI) * 16.0)
		g["rot"] -= dir * 0.35
		await wait(1)
	g["life"] = 0.0
	a.set_pose("crit_ready", {"crouch": 5})
	await wait(12)
	await _crit_end(a, d)


## Drunken master close critical: he trips. The forehead lands first, then an elbow as he
## grabs for something to hold, and then he goes over backwards, feet last.
func anim_last_orders(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _run_to(a, d.position.x - dir * (_reach(a, d) + 2.0), 6.0, {"reel": 1.0})
	d.reacting = true
	# trips
	a.set_pose("ready", {"lean": 20, "crouch": 1, "stance": 3, "arm": -60, "arm2": 200, "reel": 0.0})
	await wait(5)
	a.set_pose("charge", {"lean": 62, "crouch": 3, "arm": 170, "arm2": 190, "nod": 10})
	a.position.x += dir * 6.0
	_light_hit(a, d)
	sfx("thud", 1.6)
	d.set_pose("hurt", {"lean": -20})
	await wait(9)
	# the spin, and the elbow
	for i in 6:
		a.facing = -dir if i % 4 < 2 else dir
		a.set_pose("windup", {"lean": 6, "arm": 20})
		await wait(1)
	a.facing = dir
	a.set_pose("slash", {"lean": 20, "arm": 40, "arm2": 20, "echo": 2})
	_light_hit(a, d)
	shake = 3.0
	d.set_pose("hurt", {"lean": 18})
	await wait(9)
	# over he goes
	for i in 7:
		var f := (i + 1) / 7.0
		a.set_pose("lowwind", {"rot": -62.0 * f, "lean": -10, "crouch": 5, "arm": 120, "kick": 0.5 * f, "kang": 30.0})
		a.position.y = GROUND + 4.0 * f
		await wait(1)
	await wait(5)
	a.set_pose("slash_up", {"rot": -66.0, "lean": 0, "crouch": 0, "stance": 2, "kick": 1.0, "kang": 22.0, "arm": 120, "arm2": 160, "echo": 3})
	impact(a, d, true)
	sfx("boom", 1.3)
	shake = 10.0
	fx.append({"type": "kiring", "p": _mid(d), "r": 6.0, "life": 1.0, "age": 0.0})
	d.reacting = true
	await wait(2)
	await _skid(d, dir * (14.0 if _hefty(d) else 42.0), 14, {"lean": -34})
	# and rolls up onto his feet as if he had meant it
	for i in 9:
		var f := (i + 1) / 9.0
		a.set_pose("ready", {"rot": -66.0 * (1.0 - f), "crouch": 8, "reel": 0.0})
		a.position.y = lerpf(GROUND + 4.0, GROUND, f)
		await wait(1)
	a.position.y = GROUND
	a.set_pose("crit_ready")
	await wait(10)
	await _crit_end(a, d)


# ---- the kung fu master ----

## Kung fu far critical: a whirlwind on one leg. She crosses the field spinning, and the
## kick comes round again, and again, and then over the top.
func anim_whirlwind_legs(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crouch_low")
	await wait(6)
	sfx("wind", 1.1, 3.0)
	a.trail = true
	var x0 := a.position.x
	var x1 := d.position.x - dir * (_reach(a, d) - 6.0)
	var n := maxi(14, int(absf(x1 - x0) / 7.0))
	d.reacting = true
	for i in n + 18:
		var f := minf(1.0, (i + 1.0) / n)
		a.position = Vector2(lerpf(x0, x1, f), GROUND - 12.0 * minf(1.0, i / 6.0))
		var back := i % 6 >= 3
		a.facing = -dir if back else dir
		a.set_pose("slash_up", {"lean": -12, "kang": -6.0, "arm": 170, "arm2": 10, "hair": 7})
		if i % 3 == 0:
			var hit := a.position + Vector2(0, -16)
			fx.append({"type": "arc", "c": hit, "facing": -dir if back else dir, "from": -50.0, "to": 40.0, "r": 21.0, "col": Color(0.75, 1.0, 0.85), "life": 1.0, "age": 0.0})
		if i >= n and (i - n) % 6 == 0:
			_light_hit(a, d)
			d.set_pose("hurt", {"lean": -10 - (i - n)})
		await wait(1)
	a.facing = dir
	# up, and the heel down
	for i in 9:
		a.position.y -= 3.2
		a.set_pose("jump", {"rot": -40.0 * (i + 1)})
		await wait(1)
	a.set_pose("plunge", {"kang": -30.0, "lean": -8})
	await wait(4)
	while a.position.y < GROUND - 0.5:
		a.position.y = move_toward(a.position.y, GROUND, 11.0)
		a.set_pose("plunge", {"kang": 20.0, "echo": 2})
		await wait(1)
	_arc(a, -100, 60, 24, Color(0.8, 1.0, 0.88))
	impact(a, d, true)
	shake = 10.0
	_dust(d.position)
	a.trail = false
	a.set_pose("slash", {"crouch": 7, "stance": 14, "lean": 14, "arm": -10, "arm2": 200})
	for i in 14:
		d.reacting = true
		d.set_pose("hurt", {"lean": 30, "crouch": 7})
		await wait(1)
	await wait(8)
	await _crit_end(a, d)


## A touched pressure point: a small star of light, pulsing ("hot" 0..1 as it is about to go).
func _draw_point(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var a: float = e["life"]
	var hot: float = e["hot"]
	var c := Color(0.4, 1.0, 0.7).lerp(Color(1.0, 0.5, 0.35), hot)
	var r := 2.4 + sin(e["age"] * 16.0) * 0.7 + hot * 2.5
	L.draw_circle(p, r * 1.9, Color(c.r, c.g, c.b, 0.3 * a))
	L.draw_circle(p, r * 0.6, Color(1, 1, 1, a))
	for v: Vector2 in [Vector2(1, 0), Vector2(0, 1)]:
		L.draw_line(p - v * r * 2.0, p + v * r * 2.0, Color(c.r, c.g, c.b, a), 1.0)


## Kung fu close critical: five touches of two fingers, so light they hardly hurt. She
## turns her back on the foe and straightens her cuff, and the five points go off.
func anim_five_points(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _run_to(a, d.position.x - dir * (_reach(a, d) - 5.0), 9.0)
	d.reacting = true
	var ex := _tall(d)
	var points: Array = []
	var spots := [Vector2(-5, -27), Vector2(5, -19), Vector2(-5, -9), Vector2(5, -31), Vector2(-1, -19)]
	for k in 5:
		var s: Vector2 = spots[k]
		a.set_pose("windup" if k % 2 == 0 else "lowwind", {"kick": 0.0, "arm": 90, "point": true})
		await wait(1)
		a.set_pose("thrust", {"arm": [-30, 6, 28, -36, 2][k], "arm2": 170, "point": true, "lean": 12 + (k % 2) * 8, "echo": 1})
		var pt := _custom(_draw_point, d.position + Vector2(s.x * dir, s.y - ex * 0.8), {"hot": 0.0})
		points.append(pt)
		sfx("click", 1.0 + k * 0.12)
		d.flash = 0.35
		d.set_pose("hurt", {"lean": -4 - k * 2})
		await wait(4)
	await wait(3)
	# done
	a.facing = -dir
	a.set_pose("idle", {"arm": -60, "arm2": -30, "crouch": 1, "stance": 5})
	for i in 20:
		for pt: Dictionary in points:
			pt["hot"] = (i + 1) / 20.0
		d.position.x += (1 if i % 2 == 0 else -1) * i * 0.08
		await wait(1)
	for pt: Dictionary in points:
		pt["fade"] = 8.0
		for i in 5:
			fx.append({"type": "spark", "p": pt["p"], "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(50, 130), "col": Color(1.0, 0.75, 0.45) if i % 2 == 0 else Color(0.6, 1.0, 0.8), "life": 1.0, "age": 0.0})
		fx.append({"type": "kiring", "p": pt["p"], "r": 3.0, "life": 1.0, "age": 0.0})
	impact(a, d, true)
	sfx("boom", 1.1)
	shake = 9.0
	for i in 16:
		d.reacting = true
		d.set_pose("hurt", {"lean": 34, "crouch": 8})
		await wait(1)
	await wait(8)
	await _crit_end(a, d)


# ---- the nunchaku fighter ----

## A wheel of blurred wood: the nunchaku going round too fast to follow ("r", "rot").
func _draw_wheel(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var r: float = e["r"]
	var a: float = e["life"]
	L.draw_circle(p, r, Color(1.0, 0.9, 0.6, 0.12 * a))
	for i in 3:
		var s: float = e["rot"] + i * TAU / 3.0
		L.draw_arc(p, r, s, s + 1.5, 14, Color(1.0, 0.95, 0.75, 0.85 * a), 2.0)
		L.draw_arc(p, r * 0.68, s + 0.6, s + 1.7, 10, Color(0.95, 0.7, 0.4, 0.6 * a), 1.5)
		var tip := p + Vector2.from_angle(s + 1.5) * r
		L.draw_line(tip, tip - Vector2.from_angle(s + 1.5) * r * 0.45, Color(0.5, 0.25, 0.12, a), 2.5)


## Nunchaku far critical: he spins them up until there is only a wheel of light in front
## of him, and walks it straight through whatever the foe has to say about it.
func anim_hurricane(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var w := _custom(_draw_wheel, a.position + Vector2(dir * 14, -22), {"r": 3.0, "rot": 0.0})
	sfx("wind", 1.4, 2.0)
	for i in 14:
		a.set_pose("ready", {"arm": -10, "whirl": 1.0})
		w["r"] = lerpf(3.0, 22.0, (i + 1) / 14.0)
		w["rot"] += dir * 0.7
		await wait(1)
	a.trail = true
	var stop := d.position.x - dir * (_reach(a, d) - 2.0)
	var k := 0
	while absf(stop - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, stop, 7.0)
		a.set_pose("run" if (k / 3) % 2 == 0 else "run2", {"arm": -6, "sword": -20, "whirl": 1.0})
		w["p"] = a.position + Vector2(dir * 14, -22)
		w["rot"] += dir * 0.8
		if k % 3 == 0:
			sfx("swing", 1.5)
			_dust(a.position)
		k += 1
		await wait(1)
	d.reacting = true
	for i in 24:
		a.set_pose("ready", {"lean": 16, "arm": -4, "sword": -10, "whirl": 1.0})
		a.position.x += dir * 0.4
		w["p"] = a.position + Vector2(dir * 16, -22)
		w["rot"] += dir * 0.9
		if i % 5 == 0:
			_light_hit(a, d)
			d.set_pose("hurt", {"lean": -12 - (i % 10)})
			d.position.x = clampf(d.position.x + dir * 2.0, 20.0, W - 20.0)
		await wait(1)
	w["fade"] = 7.0
	a.set_pose("windup", {"lean": -14})
	await wait(7)
	a.set_pose("slash", {"lean": 32, "crouch": 6, "stance": 14, "fold": 40, "echo": 3})
	_arc(a, -130, 60, 28, Color(1.0, 0.95, 0.7))
	impact(a, d, true)
	sfx("thud", 1.5, 4.0)
	shake = 10.0
	await wait(2)
	a.trail = false
	await _skid(d, dir * (12.0 if _hefty(d) else 32.0), 14, {"lean": -30})
	await wait(8)
	await _crit_end(a, d)


## Nunchaku close critical: over the shoulder, under the arm, behind the back. Every
## pass from one hand to the other goes through the foe on the way.
func anim_chain_reaction(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _run_to(a, d.position.x - dir * (_reach(a, d) - 3.0), 9.0)
	d.reacting = true
	var cuts := [[-110, 70], [80, -90], [-60, 30], [120, -40], [-130, 40], [70, -110]]
	for k in 6:
		var cut: Array = cuts[k]
		var rising: bool = cut[0] > 0
		a.set_pose("lowwind" if rising else "windup", {"lean": 6})
		await wait(maxf(1.0, 4.0 - k * 0.5))
		a.set_pose("slash_up" if rising else "slash", {"echo": 2, "lean": -4 if rising else 18})
		_arc(a, cut[0], cut[1], 21, Color(1.0, 0.95, 0.75))
		_light_hit(a, d)
		sfx("click", 0.9 + k * 0.12, 2.0)
		d.set_pose("hurt", {"lean": 14 if rising else -18})
		await wait(maxf(3.0, 6.0 - k * 0.6))
	# caught under the arm, dead still
	a.set_pose("idle", {"lean": 0, "crouch": 4, "stance": 11, "arm": -40, "arm2": 150, "sword": 60, "fold": 170, "hair": 0})
	sfx("click", 0.7)
	a.glint = 1.0
	await wait(13)
	a.trail = true
	a.set_pose("slash", {"lean": 36, "crouch": 6, "stance": 15, "arm": 0, "sword": 4, "fold": 6, "echo": 3})
	a.position.x += dir * 4.0
	impact(a, d, true)
	sfx("boom", 1.4)
	shake = 10.0
	_streak_fx(_mid(d) + Vector2(0, -6), 90.0)
	fx.append({"type": "kiring", "p": _mid(d) + Vector2(-dir * 4, -6), "r": 5.0, "life": 1.0, "age": 0.0})
	await wait(2)
	a.trail = false
	await _skid(d, dir * (12.0 if _hefty(d) else 30.0), 14, {"lean": -34})
	await wait(8)
	await _crit_end(a, d)


# ---- the Monkey King ----

## The "sword" angle that points the staff from a's hand (as in the thrust pose) at a point.
func _staff_aim(a: Fighter, at: Vector2) -> float:
	var from := a.position + Vector2(a.facing * 8.0, -27.0)
	return rad_to_deg(atan2(at.y - from.y, (at.x - from.x) * a.facing))


## Monkey King at range: he points the staff at the foe and tells it to grow.
func _staff_reach(a: Fighter, d: Fighter, outcome: String) -> void:
	var ang := _staff_aim(a, _mid(d))
	var far := (absf(d.position.x - a.position.x) - 12.0) / (Fighter.S * 13.0)
	if outcome == "miss":
		far += 1.6
	a.set_pose("thrust_wind")
	a.glint = 1.0
	await wait(12)
	sfx("whoosh", 1.2, 2.0)
	for i in 6:
		var f := (i + 1) / 6.0
		if outcome == "miss" and i == 2:
			_dodge(d, _away(a, d))
		a.set_pose("thrust", {"sword": ang, "arm": 0, "lean": 14, "grow": lerpf(1.0, far, f), "thick": 1.2})
		await wait(1)
	if outcome != "miss":
		impact(a, d, outcome == "crit")
	await wait(9)
	for i in 6:
		a.set_pose("thrust", {"sword": ang, "arm": 0, "lean": 14, "grow": lerpf(far, 1.0, (i + 1) / 6.0), "thick": 1.2})
		await wait(1)
	a.set_pose("ready")
	a.stance = "neutral"
	await wait(5)


## Monkey King far critical: the pillar that used to hold down the sea. It goes up out of
## his hand, and out of the picture, thick as a tree; and then it falls over.
func anim_pillar_of_the_sea(a: Fighter, d: Fighter) -> void:
	await _crit_charge(a)
	var hold := {"lean": -6, "crouch": 3, "stance": 10, "arm": -40, "arm2": -50, "sword": -90, "kick": 0.0}
	sfx("charge", 0.7)
	for i in 20:
		var f := (i + 1) / 20.0
		hold["grow"] = lerpf(1.0, 11.0, f * f)
		hold["thick"] = lerpf(1.0, 6.0, f)
		hold["crouch"] = 3.0 + 3.0 * f
		a.set_pose("crit_ready", hold)
		shake = 1.0 + f * 2.0
		await wait(1)
	a.glint = 1.0
	await wait(12)
	var ang := _staff_aim(a, d.position + Vector2(0, -25 - _tall(d)))
	sfx("whoosh", 0.5, 6.0)
	for i in 13:
		var f := (i + 1) / 13.0
		hold["sword"] = lerpf(-90.0, ang, f * f * f)
		hold["arm"] = lerpf(-40.0, 0.0, f)
		hold["arm2"] = lerpf(-50.0, 20.0, f)
		hold["lean"] = lerpf(-6.0, 24.0, f)
		a.set_pose("crit_ready", hold)
		await wait(1)
	impact(a, d, true)
	sfx("boom", 0.6, 4.0)
	shake = 14.0
	flash = 1.0
	_earth_burst(d.position.x, 18)
	for i in 3:
		fx.append({"type": "tremor", "p": Vector2(d.position.x, GROUND + 2.0), "r": 6.0 + i * 12.0, "col": Color(0.95, 0.8, 0.55), "life": 1.0, "age": 0.0})
	for i in 20:
		d.reacting = true
		d.set_pose("hurt", {"lean": 26, "crouch": 9})
		if i % 5 == 0:
			_dust(d.position)
		await wait(1)
	# and back to a size for carrying
	for i in 10:
		var f := (i + 1) / 10.0
		hold["grow"] = lerpf(11.0, 1.0, f)
		hold["thick"] = lerpf(6.0, 1.0, f)
		a.set_pose("crit_ready", hold)
		await wait(1)
	a.set_pose("idle")
	await wait(4)
	await _crit_end(a, d)


## Monkey King close critical: he plucks a pinch of his own fur and blows on it. Now there
## are five of him, and the foe is in the middle.
func anim_thousand_hairs(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready", {"arm2": -20, "lean": -4})
	for i in 12:
		fx.append({"type": "spark", "p": a.position + Vector2(dir * 10, -28), "v": Vector2(dir * rng.randf_range(40, 170), rng.randf_range(-70, 30)), "col": Color(1.0, 0.8, 0.35), "life": 1.0, "age": 0.0})
	sfx("wind", 1.6)
	await wait(12)
	var ex := _tall(d)
	var cl: Array = []
	for v: Array in [[28.0, 0.0], [-46.0, 0.0], [22.0, 44.0], [-20.0, 52.0]]:
		var x := d.position.x + dir * float(v[0])
		if x < 12.0 or x > W - 12.0:
			x = d.position.x - dir * absf(float(v[0]))
		var at := Vector2(x, GROUND - float(v[1]) - (ex if v[1] > 0.0 else 0.0))
		cl.append({"pos": at, "pose": _pose_of(a, "jump" if v[1] > 0.0 else "ready"), "facing": 1 if d.position.x > x else -1, "a": 0.0})
		_smoke(at)
	a.clones = cl
	sfx("cast", 1.3)
	for i in 6:
		for c: Dictionary in cl:
			c["a"] = (i + 1) / 6.0
		await wait(1)
	await wait(6)
	d.reacting = true
	for k in 4:
		var c: Dictionary = cl[k]
		c["pose"] = _pose_of(a, "slash", {"echo": 2})
		if k >= 2:
			c["pos"] = Vector2(c["pos"].x, d.position.y - 20.0 - ex)
		fx.append({"type": "arc", "c": c["pos"] + Vector2(c["facing"] * 9, -20), "facing": c["facing"], "from": -110.0, "to": 70.0, "r": 22.0, "col": Color(1.0, 0.95, 0.7), "life": 1.0, "age": 0.0})
		_light_hit(a, d)
		d.set_pose("hurt", {"lean": -16 if k % 2 == 0 else 16})
		await wait(7)
	for c: Dictionary in cl:
		c["pose"] = _pose_of(a, "windup")
	a.set_pose("windup")
	a.glint = 1.0
	await _run_to_pose(a, d.position.x - dir * (_reach(a, d) - 3.0), 5.0, "windup")
	await wait(7)
	for c: Dictionary in cl:
		c["pose"] = _pose_of(a, "slash", {"echo": 3})
	a.set_pose("slash", {"echo": 3, "lean": 28})
	_arc(a, -120, 80, 26, Color(1.0, 0.95, 0.7))
	impact(a, d, true)
	shake = 11.0
	fx.append({"type": "kiring", "p": _mid(d), "r": 7.0, "life": 1.0, "age": 0.0})
	for i in 12:
		d.reacting = true
		d.set_pose("hurt", {"lean": 20, "crouch": 8})
		await wait(1)
	for c: Dictionary in cl:
		_smoke(c["pos"])
	a.clones = []
	await wait(10)
	await _crit_end(a, d)


## Slides a to x holding one pose.
func _run_to_pose(a: Fighter, x: float, speed: float, pose: String) -> void:
	while absf(x - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, x, speed)
		a.set_pose(pose)
		await wait(1)


# ---- the boxer ----

## Boxer far critical: he bobs in under everything, down almost to the canvas, and springs
## off his back foot with the hook already on its way.
func anim_gazelle_hook(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	# in, weaving low
	var stop := d.position.x - dir * (_reach(a, d) + 22.0)
	var k := 0
	a.trail = true
	while absf(stop - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, stop, 6.0)
		var s := sin(k * 0.55)
		a.set_pose("ready", {"lean": 20.0 + s * 16.0, "crouch": 5.0 + absf(s) * 3.0, "stance": 9 if (k / 3) % 2 == 0 else 4, "bob": 1.0})
		k += 1
		await wait(1)
	d.reacting = true
	# under
	a.set_pose("lowwind", {"lean": 40, "crouch": 10, "stance": 13, "arm": 110, "arm2": 0})
	a.glint = 1.0
	await wait(12)
	sfx("whoosh", 1.0, 4.0)
	var x0 := a.position.x
	var x1 := d.position.x - dir * (_reach(a, d) - 9.0)
	for i in 8:
		var f := (i + 1) / 8.0
		a.position = Vector2(lerpf(x0, x1, f), GROUND - sin(f * PI * 0.62) * 17.0)
		a.set_pose("jump", {"lean": lerpf(30.0, -6.0, f), "crouch": 0, "stance": 7, "kick": 0.0, "arm": lerpf(110.0, 20.0, f), "arm2": 0, "echo": 1})
		await wait(1)
	a.set_pose("slash", {"lean": 26, "crouch": 0, "stance": 9, "arm": -14, "echo": 3})
	_arc(a, 70, -50, 22, Color(1.0, 0.8, 0.7))
	impact(a, d, true)
	sfx("boom", 1.1)
	shake = 12.0
	fx.append({"type": "kiring", "p": _mid(d) + Vector2(0, -6), "r": 7.0, "life": 1.0, "age": 0.0})
	d.reacting = true
	d.set_pose("hurt", {"lean": -36})
	await wait(5)
	a.trail = false
	_skid(d, dir * (12.0 if _hefty(d) else 38.0), 16, {"lean": -36})
	while a.position.y < GROUND:
		a.position.y = move_toward(a.position.y, GROUND, 4.0)
		await wait(1)
	_dust(a.position)
	a.set_pose("ready")
	await wait(16)
	await _crit_end(a, d)


## The path of his head in the weave: a figure of eight in light ("k" how far round, 0..1
## a lap, "r" its size).
func _draw_eight(L: CanvasItem, e: Dictionary) -> void:
	var pts := PackedVector2Array()
	for i in 16:
		var a: float = (e["k"] - i * 0.03) * TAU
		pts.append(e["p"] + Vector2(sin(a) * e["r"], sin(a * 2.0) * e["r"] * 0.42))
	for i in 15:
		L.draw_line(pts[i], pts[i + 1], Color(1.0, 0.75, 0.45, (1.0 - i / 15.0) * e["life"]), 2.5 - i * 0.12)


## Boxer close critical: his head never stops moving, side to side in a figure of eight,
## and out of each end of it comes a hook with his whole weight behind it. Then the uppercut.
func anim_figure_eight(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _run_to(a, d.position.x - dir * (_reach(a, d) - 5.0), 8.0)
	d.reacting = true
	var e := _custom(_draw_eight, a.position + Vector2(0, -30), {"k": 0.0, "r": 13.0})
	for i in 44:
		var ph := (i + 1) / 44.0 * (2.0 + 1.5 * i / 44.0)  # laps, picking up speed
		var s := sin(ph * TAU)
		var left := s < 0.0
		var hit := absf(s) > 0.8
		e["k"] = ph
		if hit:
			a.set_pose("slash", {"lean": 24, "crouch": 4, "stance": 11, "arm": 70 if left else -6, "arm2": -8 if left else 50, "echo": 2})
		else:
			a.set_pose("ready", {"lean": 10.0 + s * 26.0, "crouch": 5.0 + absf(cos(ph * TAU)) * 3.0, "stance": 11})
		var was := absf(sin(i / 44.0 * (2.0 + 1.5 * maxf(0.0, i - 1.0) / 44.0) * TAU)) > 0.8
		if hit and not was:
			_light_hit(a, d)
			sfx("thud", 1.3 + i * 0.01, 1.0)
			d.set_pose("hurt", {"lean": 18 if left else -20})
			d.position.x = clampf(d.position.x + dir * 1.0, 20.0, W - 20.0)
		await wait(1)
	e["fade"] = 6.0
	a.set_pose("lowwind", {"crouch": 9})
	d.set_pose("hurt", {"lean": 20})
	a.glint = 1.0
	await wait(8)
	a.trail = true
	a.set_pose("slash_up", {"echo": 3})
	_arc(a, 80, -90, 24, Color(1.0, 0.85, 0.7))
	impact(a, d, true)
	sfx("boom", 1.2)
	shake = 12.0
	_light_ring(_mid(d) + Vector2(0, -10))
	var big := _hefty(d)
	var x0 := d.position.x
	var x1 := clampf(x0 + dir * (10.0 if big else 30.0), 20.0, W - 20.0)
	for i in 20:
		var f := (i + 1) / 20.0
		d.reacting = true
		d.position = Vector2(lerpf(x0, x1, f), GROUND - sin(f * PI) * (6.0 if big else 30.0))
		d.set_pose("hurt", {"lean": -30, "rot": 0.0 if big else -40.0 * sin(f * PI)})
		if i < 8:
			a.position.y = GROUND - sin((i + 1) / 8.0 * PI) * 8.0
		await wait(1)
	d.position.y = GROUND
	a.position.y = GROUND
	a.trail = false
	_dust(d.position)
	sfx("thud", 0.9)
	a.set_pose("ready")
	await wait(8)
	await _crit_end(a, d)


func _light_ring(p: Vector2) -> void:
	fx.append({"type": "kiring", "p": p, "r": 7.0, "life": 1.0, "age": 0.0})


# ---- the bodyguard ----

## Bodyguard far critical: GET DOWN! He is in the air already, flat out, and it isn't
## the client he is taking to the ground.
func anim_get_down(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready", {"arm": -40, "lean": 0, "shine": 1.0})
	_callout("GET DOWN!", a.position + Vector2(0, -72), Color(1.0, 0.95, 0.8))
	var said: Dictionary = fx.back()
	said["hold"] = true
	await wait(12)
	a.trail = true
	await _run_to(a, d.position.x - dir * (_reach(a, d) + 34.0), 9.0)
	sfx("whoosh", 0.8, 4.0)
	d.reacting = true
	var big := _hefty(d)
	var x0 := a.position.x
	var x1 := d.position.x - dir * (18.0 + d.front_pad)
	for i in 12:
		var f := (i + 1) / 12.0
		a.position = Vector2(lerpf(x0, x1, f), GROUND - 6.0 - sin(f * PI) * 12.0)
		a.set_pose("charge", {"rot": 34.0 + 42.0 * f, "lean": 8, "crouch": 0, "stance": 3, "arm": -84, "arm2": -78, "shine": 1.0 - f})
		await wait(1)
	impact(a, d, true)
	said["hold"] = false
	sfx("thud", 0.7, 5.0)
	shake = 12.0
	var h0 := d.position.x
	var h1 := clampf(h0 + dir * (10.0 if big else 34.0), 20.0, W - 20.0)
	for i in 18:
		var f := (i + 1) / 18.0
		var g := 1.0 - (1.0 - f) * (1.0 - f)
		d.reacting = true
		d.position.x = lerpf(h0, h1, g)
		if big:
			d.set_pose("hurt", {"lean": -26, "crouch": 7})
		else:
			d.set_pose("fallen")
		a.position = Vector2(lerpf(x1, h1 - dir * (22.0 + d.front_pad), g), lerpf(GROUND - 6.0, GROUND + 5.0, minf(1.0, f * 2.0)))
		a.set_pose("charge", {"rot": 80.0, "lean": 8, "crouch": 0, "stance": 3, "arm": -84, "arm2": -78})
		if i % 3 == 0:
			_dust(Vector2(d.position.x, GROUND))
		await wait(1)
	a.trail = false
	await wait(8)
	for i in 8:
		var f := (i + 1) / 8.0
		a.position.y = lerpf(GROUND + 5.0, GROUND, f)
		a.set_pose("ready", {"rot": 80.0 * (1.0 - f), "crouch": 6.0 * (1.0 - f)})
		await wait(1)
	a.position.y = GROUND
	d.set_pose("hurt")
	a.set_pose("crit_ready")
	await wait(8)
	await _crit_end(a, d)


## A door with a green sign over it, opening ("open" 0..1) on a bright street.
func _draw_exit(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var a: float = e["life"] * float(e["a"])
	var o: float = e["open"]
	var s: float = e["facing"]
	L.draw_rect(Rect2(p + Vector2(-14, -52), Vector2(28, 52)), Color(0.12, 0.1, 0.14, a))
	L.draw_rect(Rect2(p + Vector2(-11, -49), Vector2(22, 49)), Color(1.0, 0.95, 0.75, a * (0.2 + 0.8 * o)))
	# the leaf, swung back on its far edge
	var w := 22.0 * (1.0 - o * 0.82)
	var hx := p.x + s * 11.0
	L.draw_colored_polygon(PackedVector2Array([Vector2(hx, p.y - 49), Vector2(hx - s * w, p.y - 49 - o * 4.0), Vector2(hx - s * w, p.y + o * 3.0), Vector2(hx, p.y)]), Color(0.45, 0.16, 0.14, a))
	L.draw_circle(Vector2(hx - s * (w - 3.0), p.y - 23), 1.3, Color(0.95, 0.8, 0.4, a))
	L.draw_rect(Rect2(p + Vector2(-17, -67), Vector2(34, 13)), Color(0.05, 0.3, 0.14, a))
	_text(L, "EXIT", p + Vector2(-15, -65), 2, Color(0.6, 1.0, 0.7, a))


## Bodyguard close critical: one finger settles the glasses. A short one to the ribs, a
## fistful of collar, and the foe is shown the door.
func anim_shown_the_door(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var big := _hefty(d)
	await _crit_charge(a)
	a.set_pose("crit_ready", {"shine": 1.0})
	a.glint = 1.0
	await wait(8)
	await _run_to(a, d.position.x - dir * (_reach(a, d) - 8.0), 8.0)
	d.reacting = true
	a.set_pose("slash_up", {"arm": 10, "arm2": -10, "lean": 16, "echo": 1})
	_light_hit(a, d)
	sfx("thud", 1.2, 2.0)
	d.set_pose("hurt", {"lean": 26, "crouch": 4})
	await wait(10)
	# the door, behind the foe if there is room
	var dx := clampf(d.position.x + dir * 58.0, 24.0, W - 24.0)
	var door := _custom(_draw_exit, Vector2(dx, GROUND + 1.0), {"a": 0.0, "open": 0.0, "facing": float(dir)})
	a.set_pose("slash", {"arm": -16, "arm2": 10, "lean": 10})
	_light_hit(a, d)
	d.set_pose("hurt", {"lean": 4})
	for i in 10:
		door["a"] = (i + 1) / 10.0
		door["open"] = clampf((i - 3) / 6.0, 0.0, 1.0)
		if not big:
			d.position.y = GROUND - (i + 1) * 0.7  # up on their toes
		await wait(1)
	sfx("click", 0.6, 3.0)
	a.set_pose("windup", {"lean": -14, "arm": 20, "arm2": 30})
	await wait(7)
	a.trail = true
	a.position.x += dir * 5.0
	a.set_pose("thrust", {"lean": 34, "stance": 15, "arm": -4, "arm2": 4, "echo": 2})
	impact(a, d, true)
	sfx("whoosh", 0.8, 4.0)
	shake = 9.0
	var x0 := d.position.x
	for i in 14:
		var f := (i + 1) / 14.0
		d.reacting = true
		d.position = Vector2(lerpf(x0, dx, f), GROUND - (0.0 if big else sin(f * PI) * 16.0))
		d.set_pose("hurt", {"lean": -30, "rot": 0.0 if big else -30.0 * sin(f * PI)})
		await wait(1)
	d.position.y = GROUND
	a.trail = false
	# through it, and it slams
	shake = 8.0
	sfx("boom", 1.3)
	_dust(d.position)
	d.flash = 0.6
	for i in 6:
		door["open"] = 1.0 - (i + 1) / 6.0
		await wait(1)
	door["fade"] = 4.0
	d.set_pose("hurt", {"lean": -20, "crouch": 6})
	a.set_pose("idle", {"arm": 20, "arm2": 40})  # dusts off his hands
	await wait(12)
	await _crit_end(a, d)


# ---- the superhero ----

## Superhero at range: a stare hot enough to hurt.
func _eye_beams(a: Fighter, d: Fighter, outcome: String) -> void:
	a.set_pose("ready", {"arm": 80, "arm2": 100, "lean": 6})
	a.glint = 1.0
	sfx("charge", 1.5)
	await wait(14)
	var eye := a.position + Vector2(a.facing * a._eye.x, a._eye.y) * Fighter.S * a.size
	var to := _mid(d)
	if outcome == "miss":
		_dodge(d, _away(a, d))
		await wait(3)
		to = Vector2(d.position.x + a.facing * 60.0, GROUND)
	var beams: Array = []
	for i in 2:
		beams.append(_custom(_draw_beamline, eye + Vector2(i * 2.0 * a.facing, 0), {"q": to + Vector2(0, i * 2.0), "w": 1.5, "col": Color(1.0, 0.25, 0.2)}))
	sfx("fire", 1.5, 2.0)
	if outcome != "miss":
		impact(a, d, outcome == "crit")
		_embers(to, 8, 6.0)
	await wait(9)
	for b: Dictionary in beams:
		b["fade"] = 6.0
	await wait(9)
	a.set_pose("ready")
	a.stance = "neutral"


## A comic-book burst with a word in it ("s"), "r" its size, "tilt" its lean.
func _draw_kapow(L: CanvasItem, e: Dictionary) -> void:
	var r: float = e["r"] * minf(1.0, 0.5 + e["age"] * 9.0)
	var a: float = e["life"]
	for m in 3:
		var g: float = [3.0, 0.0, -4.0][m]
		var c: Color = [Color(0.08, 0.04, 0.12), e["col"], Color(1.0, 0.95, 0.4)][m]
		var pts := PackedVector2Array()
		for i in 22:
			var ang: float = i / 22.0 * TAU + float(e["tilt"])
			var q := (r + g) * (1.0 if i % 2 == 0 else 0.68) * (1.0 + 0.12 * sin(i * 2.7))
			pts.append(e["p"] + Vector2(cos(ang) * q * 1.25, sin(ang) * q * 0.85))
		L.draw_colored_polygon(pts, Color(c, a))
	var s: String = e["s"]
	_text(L, s, (e["p"] - Vector2(s.length() * 4 - 1, 5)).round(), 2, Color(0.9, 0.12, 0.16, a), true)


## Superhero far critical: up, up, and out of the picture. A shadow grows round the
## foe's feet, and then he is back, fist first.
func anim_up_and_away(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crouch_low", {"arm": 90, "arm2": 100})
	await wait(9)
	sfx("whoosh", 0.8, 5.0)
	shake = 5.0
	_dust(a.position)
	fx.append({"type": "tremor", "p": Vector2(a.position.x, GROUND + 2.0), "r": 8.0, "col": Color(0.95, 0.9, 0.8), "life": 1.0, "age": 0.0})
	a.trail = true
	while a.position.y > -30.0:
		a.position.y -= 14.0
		a.set_pose("charge", {"lean": 0, "rot": 6, "crouch": 0, "stance": 2, "arm": -90, "arm2": 80, "soar": 1.0})
		await wait(1)
	a.trail = false
	a.ghosts.clear()
	var from := Vector2(clampf(d.position.x - dir * 92.0, -30.0, W + 30.0), -46.0)
	var to := Vector2(d.position.x - dir * (16.0 + d.front_pad), GROUND - 2.0 - _tall(d) * 0.4)
	a.position = from
	await wait(12)
	d.reacting = true
	sfx("shine", 1.2)
	a.trail = true
	var rot := rad_to_deg(atan2((to.x - from.x) * dir, -(to.y - from.y)))
	for i in 13:
		var f := (i + 1) / 13.0
		a.position = from.lerp(to, f * f)
		a.set_pose("charge", {"lean": 0, "rot": rot, "crouch": 0, "stance": 2, "arm": -90, "arm2": 80, "soar": 1.0})
		await wait(1)
	impact(a, d, true)
	sfx("boom", 0.8, 3.0)
	shake = 13.0
	flash = 1.0
	_earth_burst(d.position.x, 16)
	for i in 2:
		fx.append({"type": "tremor", "p": Vector2(d.position.x, GROUND + 2.0), "r": 8.0 + i * 12.0, "col": Color(0.95, 0.8, 0.55), "life": 1.0, "age": 0.0})
	# down on one knee, one fist on the ground
	a.trail = false
	var x1 := d.position.x - dir * (24.0 + d.front_pad)
	a.position = Vector2(x1, GROUND)
	var kneel := {"lean": 34, "crouch": 8, "stance": 11, "arm": 62, "arm2": 190}
	a.set_pose("slash", kneel)
	await wait(2)
	await _skid(d, dir * (12.0 if _hefty(d) else 40.0), 16, {"lean": -34})
	await wait(12)
	a.set_pose("ready")
	await wait(4)
	await _crit_end(a, d)


## Superhero close critical: three punches, each with its own sound effect. You can tell,
## because they are written down.
func anim_kapow(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _run_to(a, d.position.x - dir * (_reach(a, d) - 5.0), 9.0)
	d.reacting = true
	var ex := _tall(d)
	for k in 2:
		a.set_pose("windup" if k == 0 else "lowwind", {"lean": 0})
		await wait(4)
		a.set_pose("slash" if k == 0 else "slash_up", {"echo": 2})
		_light_hit(a, d)
		sfx("thud", 1.3, 3.0)
		shake = 4.0
		d.set_pose("hurt", {"lean": -18 if k == 0 else -26})
		_custom(_draw_kapow, d.position + Vector2(dir * (16.0 if k == 0 else -14.0), -52.0 - ex - k * 14.0), {"s": ["POW!", "BAM!"][k], "r": 17.0, "tilt": 0.2 + k,
			"col": [Color(0.3, 0.75, 1.0), Color(1.0, 0.55, 0.2)][k], "fade": 1.7})
		await wait(12)
	# winding up, and winding up
	for i in 14:
		a.set_pose("windup", {"lean": -10 - i * 0.6, "arm": 180.0 + i * 51.0, "arm2": 10, "stance": 12})
		await wait(1)
	a.trail = true
	a.position.x += dir * 5.0
	a.set_pose("thrust", {"lean": 36, "stance": 16, "crouch": 5, "echo": 3})
	impact(a, d, true)
	sfx("boom", 1.0, 3.0)
	shake = 13.0
	var at := d.position + Vector2(dir * 6.0, -82.0 - ex)
	at.x = clampf(at.x, 44.0, W - 44.0)
	var word := _custom(_draw_kapow, at, {"s": "KAPOW!", "r": 30.0, "tilt": 0.1, "col": Color(1.0, 0.35, 0.25)})
	await wait(2)
	a.trail = false
	await _skid(d, dir * (16.0 if _hefty(d) else 48.0), 18, {"lean": -38})
	a.set_pose("idle")
	await wait(12)
	word["fade"] = 4.0
	await _crit_end(a, d)


# ---- shared by the blades and duelists ----

## Like _custom(), but drawn behind the fighters: for something to stand in front of.
func _custom_back(draw: Callable, at: Vector2, extra: Dictionary = {}) -> Dictionary:
	var e := _custom(func(_L: CanvasItem, _e: Dictionary) -> void: pass, at, extra)
	var n := Node2D.new()
	add_child(n)
	move_child(n, 0)
	n.draw.connect(func() -> void: draw.call(n, e))
	_redraw_back(n, e)
	return e


## Keeps the node behind a _custom_back() drawing up to date, for as long as it lasts.
func _redraw_back(n: Node2D, e: Dictionary) -> void:
	while e["life"] > 0.0:
		n.queue_redraw()
		await tick
	n.queue_free()


## A cut that hangs in the air: a line of light "length" long through p, at "deg" degrees.
func _hanging_cut(p: Vector2, deg: float, length: float, col: Color) -> Dictionary:
	var v := Vector2.from_angle(deg_to_rad(deg)) * length * 0.5
	return _custom(_draw_beamline, p - v, {"q": p + v, "w": 1.0, "col": col})


## A burst of n sparks from p, in the two colours given.
func _burst(p: Vector2, n: int, c0: Color, c1: Color, speed := 130.0) -> void:
	for i in n:
		fx.append({"type": "spark", "p": p, "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(speed * 0.35, speed),
			"col": c0 if i % 2 == 0 else c1, "life": 1.0, "age": 0.0})


## A slow ring of light from p.
func _ring_fx(p: Vector2, r := 6.0) -> void:
	fx.append({"type": "kiring", "p": p, "r": r, "life": 1.0, "age": 0.0})


## x on the far side of d from "dir", gap away from them; or on the near side, if there is
## no room over there.
func _far_side(d: Fighter, dir: int, gap: float) -> float:
	var x := d.position.x + dir * gap
	return x if x > 16.0 and x < W - 16.0 else d.position.x - dir * gap


## Throws something at the foe that comes back to the hand: "draw" draws it, "gone" is
## what the pose has to say while it is away ({"nohat": true}), "high" the arc of it.
func _there_and_back(a: Fighter, d: Fighter, outcome: String, draw: Callable, gone: Dictionary, high: float) -> void:
	var dir := a.facing
	a.set_pose("windup")
	await wait(10)
	a.set_pose("slash", gone)
	sfx("throw", 1.1)
	var p0 := a.position + Vector2(dir * 12, -26)
	var g := _custom(draw, p0, {"rot": 0.0, "dir": dir})
	var p1 := _mid(d) + Vector2(dir * (26.0 if outcome == "miss" else -4.0), 0)
	var n := maxi(10, int(absf(p1.x - p0.x) / 6.5))
	for i in n:
		var f := (i + 1.0) / n
		g["p"] = p0.lerp(p1, f) + Vector2(0, -sin(f * PI) * high)
		g["rot"] += dir * 0.5
		if outcome == "miss" and i == int(n * 0.55):
			_dodge(d, _away(a, d))
		await wait(1)
	if outcome != "miss":
		impact(a, d, outcome == "crit")
	var pose_back := gone.duplicate()
	pose_back.merge({"arm": -20}, true)
	for i in 18:
		var f := (i + 1.0) / 18.0
		g["p"] = p1.lerp(p0, f) + Vector2(0, -sin(f * PI) * (high + 14.0))
		g["rot"] -= dir * 0.45
		if i == 10:
			a.set_pose("ready", pose_back)
		await wait(1)
	g["life"] = 0.0
	sfx("click", 1.2)
	a.set_pose("ready")
	a.stance = "neutral"
	await wait(4)


# ---- the Kensei ----

## Kensei run-up: there isn't one. She is over there, and then she is over here.
func _vanish_in(a: Fighter, x: float) -> void:
	var x0 := a.position.x
	a.set_pose("crit_ready", {"crouch": 6})
	await wait(4)
	sfx("whoosh", 1.4)
	a.clones = [{"pos": a.position, "pose": a.pose.duplicate(), "facing": a.facing, "a": 0.6}]
	a.alpha = 0.0
	_streak_fx(Vector2((x0 + x) * 0.5, GROUND - 18.0), absf(x - x0) * 0.8)
	await wait(4)
	a.position.x = x
	a.alpha = 1.0
	a.set_pose("ready")
	_dust(a.position)
	for i in 4:
		a.clones[0]["a"] = 0.6 * (1.0 - (i + 1) / 4.0)
		await wait(1)
	a.clones = []


## Kensei dodge: the blow goes through where she was. The second (while holding the first):
## it goes through two afterimages, one where she stood and one halfway, and she is further
## back, low.
func _vanish_dodge(d: Fighter, away: int) -> void:
	var second := d.dodge_held == 1
	d.reacting = true
	_text_pop("MISS", d.position + Vector2(-8, -48))
	if not second:
		d.set_pose("dodge")
	var x0 := d.position.x
	var dist := 18.0 if second else 14.0
	d.clones = [{"pos": d.position, "pose": d.pose.duplicate(), "facing": d.facing, "a": 0.75}]
	if second:
		d.clones.append({"pos": Vector2(clampf(x0 + away * dist * 0.5, 20.0, W - 20.0), d.position.y),
			"pose": d.pose.duplicate(), "facing": d.facing, "a": 0.5})
	d.alpha = 0.0
	d.position.x = clampf(x0 + away * dist, 20.0, W - 20.0)
	for i in 8:
		var fade := 1.0 - (i + 1) / 8.0
		d.clones[0]["a"] = 0.75 * fade
		if second:
			d.clones[1]["a"] = 0.5 * fade
		await wait(1)
	d.clones = []
	d.set_pose("dodge2" if second else "crit_ready")
	var p: Dictionary = d.pose
	for i in 3:
		d.alpha = (i + 1) / 3.0
		await wait(1)
	await wait(7)
	_hold_dodge(d, p, 2 if second else 1)
	d.stance = "dodged"
	d.reacting = false


## Kensei far critical: five steps, a cut to each, none of them seen. The cuts are left
## hanging in the air round the foe; the sword clicks home, and all of them open.
func anim_five_steps(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var m := _mid(d)
	var gap := _reach(a, d) - 6.0
	var col := Color(0.8, 0.75, 1.0)
	var cuts: Array = []
	d.reacting = true
	for k in 5:
		a.alpha = 0.0
		await wait(3)
		var side := dir if k % 2 == 0 else -dir
		a.position.x = _far_side(d, side, gap)
		a.facing = 1 if d.position.x > a.position.x else -1
		a.alpha = 1.0
		a.set_pose("slash" if k % 2 == 0 else "slash_up", {"echo": 2})
		_light_hit(a, d)
		sfx("swing", 1.1 + k * 0.08)
		cuts.append(_hanging_cut(m, [-24.0, 38.0, 84.0, -58.0, 8.0][k], 66.0, col))
		d.set_pose("hurt", {"lean": -16 if k % 2 == 0 else 14})
		await wait(5)
	# past them, her back turned, the blade going home
	a.alpha = 0.0
	await wait(3)
	a.position.x = _far_side(d, dir, gap + 8.0)
	a.facing = 1 if a.position.x > d.position.x else -1
	a.alpha = 1.0
	for i in 12:
		a.set_pose("idle", {"out": 1.0 - (i + 1) / 12.0, "hair": 3.0 - i * 0.2})
		await wait(1)
	sfx("click", 0.8, 5.0)
	a.glint = 1.0
	await wait(4)
	for c: Dictionary in cuts:
		c["w"] = 2.6
		c["fade"] = 2.6
	impact(a, d, true)
	sfx("swing", 0.7, 4.0)
	shake = 10.0
	_burst(m, 24, col, Color.WHITE, 170.0)
	for i in 18:
		d.reacting = true
		d.set_pose("hurt", {"lean": 30, "crouch": 7})
		await wait(1)
	await wait(6)
	await _crit_end(a, d)


## Still black water on the ground with the moon in it. "k" 0..1 is how far it has
## spread, "split" how far (px) the two halves of the moon have come apart.
func _draw_moonpool(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var k: float = e["k"]
	var a: float = e["life"]
	var s: float = e["split"]
	var pool := PackedVector2Array()
	for i in 32:
		pool.append(p + Vector2.from_angle(i / 32.0 * TAU) * Vector2(66.0, 12.0) * k)
	if k > 0.1:
		L.draw_colored_polygon(pool, Color(0.05, 0.07, 0.2, 0.85 * a))
	for i in 3:
		var r := fmod(e["age"] * 0.5 + i / 3.0, 1.0)
		var ring := PackedVector2Array()
		for j in 25:
			ring.append(p + Vector2.from_angle(j / 24.0 * TAU) * Vector2(62.0, 11.0) * k * r)
		L.draw_polyline(ring, Color(0.6, 0.75, 1.0, 0.45 * (1.0 - r) * a), 1.0)
	for side: int in [-1, 1]:
		var half := PackedVector2Array()
		for i in 13:
			var ang := -PI / 2.0 + i / 12.0 * PI
			half.append(p + Vector2(side * (cos(ang) * 21.0 + s), sin(ang) * 7.0 + side * s * 0.2) * k)
		if k > 0.1:
			L.draw_colored_polygon(half, Color(1.0, 0.97, 0.82, 0.9 * k * a))


## Kensei close critical: night, and water, and the moon in the water. She raises the
## sword and lets it fall, and the moon in the water is in two halves.
func anim_moon_in_the_water(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _vanish_in(a, d.position.x - dir * (_reach(a, d) - 4.0))
	var pool := _custom_back(_draw_moonpool, Vector2(d.position.x - dir * 6.0, GROUND + 5.0), {"k": 0.0, "split": 0.0})
	a.set_pose("windup", {"lean": 0, "crouch": 1, "stance": 6, "arm": -104, "sword": -108, "hair": 0})
	sfx("water", 0.7, -2.0)
	var moon := {"type": "moon", "p": Vector2(W * 0.5, 50), "a": 0.0, "life": 1.0, "age": 0.0}
	fx.append(moon)
	for i in 14:
		dim = lerpf(dim, 0.8, 0.25)
		moon["a"] = (i + 1) / 14.0
		pool["k"] = sin((i + 1) / 14.0 * PI * 0.5)
		await wait(1)
	a.glint = 1.0
	await wait(16)
	a.set_pose("slash", {"lean": 20, "crouch": 6, "stance": 13, "echo": 3})
	_arc(a, -110, 75, 26, Color(0.9, 0.92, 1.0))
	var line := _custom(_draw_beamline, Vector2(d.position.x, 24), {"q": Vector2(d.position.x, GROUND + 12.0), "w": 2.0, "col": Color(0.75, 0.85, 1.0)})
	line["fade"] = 4.0
	impact(a, d, true)
	sfx("water", 1.2, 3.0)
	shake = 9.0
	_splash(d.position, 18)
	d.reacting = true
	for i in 26:
		pool["split"] = 15.0 * (1.0 - pow(1.0 - minf(1.0, (i + 1) / 12.0), 2.0))
		d.reacting = true
		d.set_pose("hurt", {"lean": 30, "crouch": 7})
		await wait(1)
	pool["fade"] = 5.0
	for i in 8:
		moon["a"] = 1.0 - (i + 1) / 8.0
		await wait(1)
	moon["life"] = 0.0
	await _crit_end(a, d)


# ---- the hook swords ----

## Two hook swords caught one in the other, swung from the hand of "who" out by "v": the first
## held by its handle, the second hanging off the end of it.
func _draw_linked(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = _whip_tip(e["who"])
	var v: Vector2 = e["v"]
	var a: float = e["life"]
	var trail: Array = e["trail"]
	for i in trail.size() - 1:
		var f := float(i + 1) / trail.size()
		L.draw_line(p + trail[i], p + trail[i + 1], Color(1.0, 0.85, 0.55, 0.7 * f * a), 1.0 + 3.0 * f)
	var d := v.normalized()
	var n := Vector2(-d.y, d.x) * float(e["dir"])
	var m := p + v * 0.5
	var guard := p + v * 0.86 + n * 6.0
	for w: float in [4.4, 2.2]:
		var c := Color(0.07, 0.04, 0.1, a) if w > 3.0 else Color(0.86, 0.89, 0.94, a)
		L.draw_line(p, m, c, w)
		L.draw_line(m, p + v, c, w)
		# the two hooks, each curled round the other
		L.draw_polyline(PackedVector2Array([m, m + d * 4.0 + n * 1.5, m + d * 4.5 + n * 5.0, m + d * 1.0 + n * 6.5]), c, w)
		L.draw_polyline(PackedVector2Array([m, m - d * 4.0 - n * 1.5, m - d * 4.5 - n * 5.0, m - d * 1.0 - n * 6.5]), c, w)
		# the moon guard of the far one
		L.draw_polyline(PackedVector2Array([guard - d * 5.0 + n * 1.5, guard - d * 2.0 - n * 1.0, guard + d * 2.0 - n * 1.0, guard + d * 5.0 + n * 1.5]), c, w)
	L.draw_line(p + v * 0.8, p + v * 0.94, Color(0.7, 0.16, 0.14, a), 2.4)


## Hook swords far critical: one sword hooked onto the end of the other, and the pair of
## them let out in a wheel twice as wide as he should be able to reach.
func anim_linked_hooks(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var far := 46.0 + d.front_pad
	if absf(d.position.x - a.position.x) > far:
		await _run_to(a, d.position.x - dir * far, 8.0)
	else:
		await _spring_to(a, clampf(d.position.x - dir * far, 18.0, W - 18.0), 14.0, 12)
	a.set_pose("ready", {"arm": 0, "arm2": 10, "sword": -60, "sword2": 60})
	sfx("click", 0.8, 4.0)
	a.glint = 1.0
	await wait(8)
	var hold := {"lean": 4, "crouch": 4, "stance": 12, "noweapon": true, "noweapon2": true, "arm2": 160}
	a.set_pose("ready", hold)
	var w := _custom(_draw_linked, a.position + Vector2(dir * 6, -28), {"v": Vector2.ZERO, "trail": [], "dir": dir, "who": a})
	d.reacting = true
	var ang := -PI
	var hits := 0
	for i in 44:
		var was := ang
		ang += 0.36 + i * 0.002
		hold["arm"] = rad_to_deg(ang)
		hold["lean"] = 4.0 + sin(ang) * 8.0
		a.set_pose("ready", hold)
		_link_turn(w, Vector2(cos(ang) * dir * 45.0, sin(ang) * 17.0))
		if int(floorf(ang / TAU)) != int(floorf(was / TAU)):
			hits += 1
			_light_hit(a, d)
			sfx("swing", 0.9 + hits * 0.1)
			d.set_pose("hurt", {"lean": -14 - hits * 4})
		elif i % 9 == 4:
			sfx("swing", 1.3)
		await wait(1)
	# up over the top, and down
	for i in 6:
		var f := (i + 1) / 6.0
		var q := lerpf(-150.0, -90.0, f)
		hold["arm"] = q
		hold["lean"] = -10.0
		a.set_pose("ready", hold)
		_link_turn(w, Vector2(cos(deg_to_rad(q)) * dir, sin(deg_to_rad(q))) * 45.0)
		await wait(1)
	a.glint = 1.0
	await wait(3)
	for i in 4:
		var f := (i + 1) / 4.0
		var q := lerpf(-90.0, 14.0, f * f)
		hold["arm"] = q
		hold["lean"] = lerpf(-10.0, 28.0, f)
		a.set_pose("slash", hold)
		_link_turn(w, Vector2(cos(deg_to_rad(q)) * dir, sin(deg_to_rad(q))) * 45.0)
		await wait(1)
	impact(a, d, true)
	sfx("boom", 1.2)
	shake = 11.0
	_earth_burst(d.position.x, 10)
	for i in 16:
		d.reacting = true
		d.set_pose("hurt", {"lean": 32, "crouch": 8})
		await wait(1)
	# and one flick brings the second back to his hand
	w["life"] = 0.0
	sfx("click", 1.1)
	a.set_pose("ready")
	await wait(10)
	await _crit_end(a, d)


## Moves the linked swords "w" on to v, keeping the last few places for the blur.
func _link_turn(w: Dictionary, v: Vector2) -> void:
	w["v"] = v
	w["trail"].append(v)
	if w["trail"].size() > 7:
		w["trail"].pop_front()


## Hook swords close critical: one hook behind the knee, one behind the neck, and the foe
## is folded down between them; then both blades are laid across and torn apart.
func anim_open_the_gate(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var big := _hefty(d)
	await _crit_charge(a)
	await _run_to(a, d.position.x - dir * (_reach(a, d) - 3.0), 8.0)
	d.reacting = true
	var pull := 2.0 if big else 6.0
	# the knee
	a.set_pose("slash", {"lean": 34, "crouch": 8, "stance": 14, "arm": 50, "sword": 22, "arm2": -150, "sword2": -110, "echo": 1})
	_light_hit(a, d)
	d.set_pose("hurt", {"lean": -14, "crouch": 4})
	await wait(8)
	for i in 5:
		a.set_pose("windup", {"lean": 14 - i * 4, "crouch": 6, "arm": 70, "sword": 24, "arm2": -140, "sword2": -100})
		d.position.x -= dir * pull / 5.0
		d.set_pose("hurt", {"lean": -14 + i * 7, "crouch": 5})
		await wait(1)
	# the neck
	a.set_pose("slash", {"lean": 16, "arm": 60, "sword": 26, "arm2": -20, "sword2": -8, "echo": 1})
	_light_hit(a, d)
	sfx("swing", 1.2)
	await wait(8)
	for i in 5:
		a.set_pose("windup", {"lean": 6 - i * 4, "crouch": 5, "arm": 74, "sword": 20, "arm2": 10, "sword2": 14})
		d.set_pose("hurt", {"lean": 20 + i * 5, "crouch": 5 + i})
		await wait(1)
	# both across: the gate, shut
	a.set_pose("thrust", {"lean": 10, "crouch": 4, "stance": 10, "arm": 24, "sword": -34, "arm2": -14, "sword2": 34})
	sfx("click", 0.7, 5.0)
	a.glint = 1.0
	await wait(17)
	a.set_pose("slash", {"lean": -6, "crouch": 3, "stance": 13, "arm": -62, "sword": -84, "arm2": 96, "sword2": 80, "echo": 3})
	var m := d.position + Vector2(-dir * 2, -18 - _tall(d) * 0.6)
	fx.append({"type": "slice", "p": m, "ang": 0.75, "len": 62.0, "life": 1.0, "age": 0.0})
	fx.append({"type": "slice", "p": m, "ang": -0.75, "len": 62.0, "life": 1.0, "age": 0.0})
	impact(a, d, true)
	sfx("swing", 0.7, 5.0)
	shake = 11.0
	_burst(m, 20, Color(1.0, 0.8, 0.45), Color.WHITE)
	await wait(2)
	await _skid(d, dir * (12.0 if big else 36.0), 15, {"lean": -32})
	await wait(12)
	await _crit_end(a, d)


# ---- the Nuxia ----

## Her hat, seen from the side, turned by "rot"; "veil" px of gauze hang from it.
func _draw_strawhat(L: CanvasItem, e: Dictionary) -> void:
	var a: float = e["life"]
	var v: float = e.get("veil", 0.0)
	L.draw_set_transform(e["p"], e["rot"], Vector2.ONE)
	if v > 0.0:
		var s := sin(e["age"] * 9.0) * 1.5
		L.draw_colored_polygon(PackedVector2Array([Vector2(-9, 0), Vector2(9, 0), Vector2(11 + s, v), Vector2(4 + s, v - 2), Vector2(-3 + s, v + 1), Vector2(-11 + s, v - 1)]), Color(1, 1, 1, 0.62 * a))
		for x: float in [-6.0, 0.0, 6.0]:
			L.draw_line(Vector2(x, 0), Vector2(x * 1.2 + s, v - 2), Color(0.75, 0.82, 0.95, 0.7 * a), 1.0)
	L.draw_colored_polygon(PackedVector2Array([Vector2(-12, 1), Vector2(-1, -8), Vector2(1, -8), Vector2(12, 1), Vector2(10, 3), Vector2(-10, 3)]), Color(0.07, 0.04, 0.1, a))
	L.draw_colored_polygon(PackedVector2Array([Vector2(-10.5, 1), Vector2(-0.8, -6.8), Vector2(0.8, -6.8), Vector2(10.5, 1), Vector2(9, 2), Vector2(-9, 2)]), Color(0.85, 0.7, 0.41, a))
	L.draw_line(Vector2(-9, 1), Vector2(9, 1), Color(0.6, 0.45, 0.2, a), 1.0)
	L.draw_line(Vector2(0, -6), Vector2(-4, 1), Color(0.6, 0.45, 0.2, a), 1.0)
	L.draw_line(Vector2(0, -6), Vector2(4, 1), Color(0.6, 0.45, 0.2, a), 1.0)
	L.draw_set_transform(Vector2.ZERO)


## A bamboo leaf lying flat on the air, sinking a little where it was stepped on.
func _draw_stepleaf(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"] + Vector2(0, 2.0 * sin(minf(1.0, e["age"] * 6.0) * PI))
	var a: float = e["life"]
	for o: float in [1.0, 0.0]:
		var c := Color(0.05, 0.15, 0.08, a) if o > 0.0 else Color(0.45, 0.8, 0.35, a)
		L.draw_colored_polygon(PackedVector2Array([p + Vector2(-11 - o, 0), p + Vector2(-3, -2.4 - o), p + Vector2(11 + o, -1), p + Vector2(2, 1.8 + o)]), c)
	L.draw_line(p + Vector2(-9, 0), p + Vector2(9, -1), Color(0.8, 1.0, 0.6, a), 0.8)
	var r: float = 4.0 + e["age"] * 26.0
	L.draw_set_transform(p + Vector2(0, 2), 0.0, Vector2(1, 0.3))
	L.draw_arc(Vector2.ZERO, r, 0, TAU, 24, Color(0.85, 1.0, 0.9, 0.6 * a), 1.5)
	L.draw_set_transform(Vector2.ZERO)


## Nuxia far critical: she goes up the air like a stair, a leaf to every step, and from
## the top of it straight down, head first, behind the point of the sword.
func anim_cloud_stair(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var ex := _tall(d)
	var p0 := a.position
	var top := Vector2(d.position.x, GROUND - 88.0 - ex * 0.5)
	a.trail = true
	for k in 4:
		var u := a.position
		var v := p0.lerp(top, (k + 1) / 4.0)
		sfx("wind", 1.5 + k * 0.15, -3.0)
		for i in 7:
			var f := (i + 1) / 7.0
			a.position = u.lerp(v, f) + Vector2(0, -sin(f * PI) * 7.0)
			a.set_pose("jump", {"kick": 0.2 + 0.5 * f, "stance": 6.0 - 4.0 * f, "arm": 10, "sword": 170, "arm2": -150, "hair": 3})
			await wait(1)
		if k < 3:
			var leaf := _custom(_draw_stepleaf, a.position + Vector2(0, 2), {"fade": 1.8})
			leaf["v"] = Vector2(0, 6)
	# over she goes
	for i in 6:
		a.set_pose("jump", {"rot": 180.0 * (i + 1) / 6.0, "lean": 0, "kick": 0.0, "arm": lerpf(10.0, -84.0, (i + 1) / 6.0), "sword": -90, "arm2": 100})
		a.position.y -= 1.0
		await wait(1)
	a.glint = 1.0
	await wait(5)
	sfx("whoosh", 0.8, 6.0)
	var dive := {"rot": 180.0, "lean": 0, "crouch": 0, "stance": 2, "kick": 0.0, "arm": -86, "sword": -90, "arm2": 82, "hair": -5, "echo": 2}
	var stop := GROUND - 50.0 - ex
	while a.position.y < stop - 0.5:
		a.position.y = move_toward(a.position.y, stop, 9.0)
		a.set_pose("jump", dive)
		await wait(1)
	impact(a, d, true)
	sfx("boom", 1.4)
	shake = 9.0
	var hit := Vector2(d.position.x, GROUND - 28.0 - ex)
	_ring_fx(hit)
	_burst(hit, 20, Color(1.0, 0.85, 0.85), Color(0.6, 0.95, 0.5))
	dive["hair"] = 0
	# balanced there a moment on the point of it
	for i in 14:
		d.reacting = true
		d.set_pose("hurt", {"lean": 10, "crouch": 8})
		a.position.y = stop + minf(8.0, i * 2.0)
		a.set_pose("jump", dive)
		await wait(1)
	var x1 := d.position.x - dir * _reach(a, d)
	var y0 := a.position.y
	for i in 13:
		var f := (i + 1) / 13.0
		a.position = Vector2(lerpf(d.position.x, x1, f), lerpf(y0, GROUND, f * f) - sin(f * PI) * 14.0)
		a.set_pose("jump", {"rot": 180.0 - 180.0 * f})
		await wait(1)
	a.position = Vector2(x1, GROUND)
	a.trail = false
	_dust(a.position)
	a.set_pose("ready")
	await wait(8)
	await _crit_end(a, d)


## Nuxia close critical: the hat comes off and lands on the foe, gauze and all. The sword
## goes through the veil where a face ought to be, and again, and again.
func anim_through_the_veil(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _run_to(a, d.position.x - dir * _reach(a, d), 8.0)
	var ex := _tall(d)
	a.set_pose("windup", {"nohat": true, "arm2": -30, "arm": 160, "sword": 170})
	sfx("throw", 1.3)
	var p0 := a.position + Vector2(0, -42)
	var on := Vector2(0, -38.0 - ex)
	var hat := _custom(_draw_strawhat, p0, {"rot": 0.0, "veil": 4.0})
	for i in 9:
		var f := (i + 1) / 9.0
		hat["p"] = p0.lerp(d.position + on, f) + Vector2(0, -sin(f * PI) * 14.0)
		hat["rot"] = dir * TAU * f
		hat["veil"] = lerpf(4.0, 27.0, maxf(0.0, f * 2.0 - 1.0))
		await wait(1)
	hat["rot"] = 0.0
	d.reacting = true
	d.set_pose("hurt", {"lean": 4})
	var red := Color(1.0, 0.45, 0.5)
	for k in 3:
		a.set_pose("thrust_wind", {"nohat": true})
		await wait(3)
		var y: float = [-26.0, -16.0, -32.0][k]
		a.set_pose("thrust", {"nohat": true, "arm": [0, 14, -12][k], "sword": [-2, 8, -14][k], "echo": 2})
		_light_hit(a, d)
		sfx("swing", 1.2 + k * 0.1)
		var c := _hanging_cut(d.position + Vector2(0, y - ex * 0.7), [2.0, -10.0, 14.0][k] * dir, 44.0, red)
		c["fade"] = 2.5
		d.set_pose("hurt", {"lean": -8 - k * 5})
		hat["p"] = d.position + on + Vector2(dir * (3 + k * 3), k)
		await wait(6)
	a.set_pose("thrust_wind", {"nohat": true, "lean": -14, "crouch": 5})
	a.glint = 1.0
	await wait(10)
	a.trail = true
	a.position.x += dir * 5.0
	a.set_pose("thrust", {"nohat": true, "lean": 30, "stance": 16, "echo": 3})
	impact(a, d, true)
	sfx("boom", 1.5)
	shake = 9.0
	_streak_fx(_mid(d), 90.0)
	_burst(_mid(d), 20, red, Color.WHITE)
	# the hat goes up, and comes down where it belongs
	_skid(d, dir * (12.0 if _hefty(d) else 34.0), 15, {"lean": -32})
	var h0: Vector2 = hat["p"]
	for i in 22:
		var f := (i + 1) / 22.0
		if i == 9:
			a.trail = false
			a.set_pose("idle", {"nohat": true})
		hat["p"] = h0.lerp(a.position + Vector2(dir * 1.0, -40), f) + Vector2(0, -sin(f * PI) * 34.0)
		hat["rot"] = -dir * TAU * 2.0 * f
		hat["veil"] = lerpf(24.0, 6.0, minf(1.0, f * 2.0))
		await wait(1)
	hat["life"] = 0.0
	a.set_pose("idle")
	await wait(10)
	await _crit_end(a, d)


# ---- the Persian rogue ----

## A flying carpet, seen from just below its edge: red, blue-bordered, fringed, and
## rippling. "k" 0..1 is how far it has unrolled, "tilt" its bank.
func _draw_carpet(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var a: float = e["life"]
	var w: float = 25.0 * e["k"]
	var top := PackedVector2Array()
	var low := PackedVector2Array()
	for i in 13:
		var x := (i / 12.0 * 2.0 - 1.0)
		var y: float = sin(x * 4.0 - e["age"] * 14.0) * 1.8 + x * float(e["tilt"]) * 9.0
		top.append(p + Vector2(x * w + 3.0, y - 2.4))
		low.append(p + Vector2(x * w - 3.0, y + 2.4))
	var pts := top.duplicate()
	for i in 13:
		pts.append(low[12 - i])
	if w < 8.0:
		return
	L.draw_colored_polygon(pts, Color(0.72, 0.14, 0.2, a))
	L.draw_polyline(top, Color(0.14, 0.2, 0.5, a), 1.6)
	L.draw_polyline(low, Color(0.14, 0.2, 0.5, a), 2.0)
	for i in range(1, 12, 2):
		L.draw_circle(top[i].lerp(low[i], 0.5), 1.2, Color(1.0, 0.8, 0.3, a))
	for i in 13:
		L.draw_line(low[i], low[i] + Vector2(-0.6, 2.2), Color(0.95, 0.8, 0.45, a), 0.8)
	for v: Vector2 in [low[0], low[12]]:
		L.draw_line(v, v + Vector2(0, 5), Color(1.0, 0.75, 0.25, a), 1.6)


## Persian rogue far critical: a whistle, and the rug he was standing on takes off. One
## pass over the foe's head with the sword out, a tight turn, and he steps off on the
## way back.
func anim_flying_carpet(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var rug := _custom_back(_draw_carpet, a.position + Vector2(0, 1), {"k": 0.0, "tilt": 0.0})
	sfx("wind", 1.3, 2.0)
	a.set_pose("ready", {"arm": -20, "crouch": 4})
	for i in 10:
		var f := (i + 1) / 10.0
		rug["k"] = f
		a.position.y = GROUND - 30.0 * maxf(0.0, f * 2.0 - 1.0)
		rug["p"] = a.position + Vector2(0, 1)
		await wait(1)
	a.trail = true
	var ex := _tall(d)
	var ride := {"lean": 22, "crouch": 6, "stance": 11, "arm": 60, "sword": 50, "arm2": -150, "hair": 6}
	var fin := _far_side(d, dir, _reach(a, d) - 2.0)
	d.reacting = true
	var hx := d.position.x
	for leg in 2:
		var way := dir if leg == 0 else -dir
		var x0 := a.position.x
		var x1 := clampf(hx + way * 78.0, 24.0, W - 24.0)
		if leg == 1:
			x1 = fin
			if (hx - x0) * way > 0.0 and (hx - fin) * way > 0.0:
				x1 = hx - way * (_reach(a, d) + 6.0)
		a.facing = way
		var n := maxi(8, int(absf(x1 - x0) / 7.5))
		var y0 := a.position.y
		var struck := false
		sfx("whoosh", 1.0, 5.0)
		for i in n:
			var f := (i + 1.0) / n
			var x := lerpf(x0, x1, f)
			a.position = Vector2(x, lerpf(y0, GROUND - 46.0 - ex, f) + sin(f * PI) * 14.0)
			rug["p"] = a.position + Vector2(0, 1)
			rug["tilt"] = way * cos(f * PI) * 0.6
			var near := absf(x - hx) < 14.0
			a.set_pose("ready", ride if not near else {"lean": 34, "crouch": 7, "stance": 11, "arm": 70, "sword": 84, "arm2": -150, "hair": 6, "echo": 1})
			if near and not struck:
				struck = true
				_light_hit(a, d)
				sfx("swing", 1.1)
				var c := _hanging_cut(d.position + Vector2(0, -30.0 - ex), way * 14.0, 52.0, Color(0.85, 0.7, 1.0))
				c["fade"] = 2.6
				d.set_pose("hurt", {"lean": 16 * way * d.facing})
			await wait(1)
		if leg == 0:
			# hard over, and round
			for i in 7:
				rug["tilt"] = lerpf(-0.6 * way, 1.4 * way, sin((i + 1) / 7.0 * PI))
				a.set_pose("ready", {"lean": -14, "crouch": 7, "stance": 10, "arm": -20, "sword": -40})
				await wait(1)
	# he steps off
	rug["v"] = Vector2(a.facing * 130.0, -46.0)
	rug["fade"] = 1.6
	a.facing = 1 if hx > a.position.x else -1
	var land := hx - a.facing * (_reach(a, d) - 4.0)
	var s := a.position
	a.glint = 1.0
	for i in 9:
		var f := (i + 1) / 9.0
		a.position = Vector2(lerpf(s.x, land, f), lerpf(s.y, GROUND, f * f) - sin(f * PI) * 6.0)
		a.set_pose("jump" if i < 7 else "windup", {"arm": -100, "sword": -120, "echo": 1})
		await wait(1)
	a.position = Vector2(land, GROUND)
	a.set_pose("slash", {"echo": 3, "crouch": 7, "stance": 14})
	_arc(a, -120, 80, 26, Color(0.95, 0.85, 1.0))
	impact(a, d, true)
	sfx("boom", 1.4)
	shake = 10.0
	_dust(a.position)
	await wait(2)
	a.trail = false
	await _skid(d, a.facing * (10.0 if _hefty(d) else 30.0), 14, {"lean": -30})
	await wait(10)
	await _crit_end(a, d)


## Persian rogue close critical: over the foe's head, cutting on the way; back between
## their feet, cutting on the way; and up in front of them again with a flourish.
func anim_over_and_under(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _run_to(a, d.position.x - dir * (_reach(a, d) - 2.0), 9.0)
	var ex := _tall(d)
	var x0 := a.position.x
	var x1 := clampf(d.position.x + dir * (_reach(a, d) - 6.0), 10.0, W - 10.0)
	d.reacting = true
	a.trail = true
	sfx("whoosh", 1.2, 4.0)
	for i in 17:
		var f := (i + 1) / 17.0
		a.position = Vector2(lerpf(x0, x1, f), GROUND - sin(f * PI) * (52.0 + ex))
		a.set_pose("jump", {"rot": 360.0 * f, "lean": 10, "kick": 0.3, "arm": -60, "sword": -80})
		if i == 8:
			_light_hit(a, d)
			sfx("swing", 1.1)
			fx.append({"type": "slice", "p": d.position + Vector2(0, -34 - ex), "ang": 0.15 * dir, "len": 46.0, "life": 1.0, "age": 0.0})
			d.set_pose("hurt", {"lean": 20, "crouch": 5})
		await wait(1)
	a.position = Vector2(x1, GROUND)
	a.facing = -dir
	_dust(a.position)
	a.set_pose("crouch_low")
	await wait(4)
	# and under
	for i in 9:
		var f := (i + 1) / 9.0
		a.position.x = lerpf(x1, x0, f)
		a.set_pose("charge", {"lean": -58, "crouch": 9, "stance": 11, "arm": -10, "sword": -12, "arm2": 140, "hair": 7})
		if i % 2 == 0:
			_dust(a.position)
		if i == 4:
			_light_hit(a, d)
			sfx("swing", 1.3)
			fx.append({"type": "slice", "p": d.position + Vector2(0, -7), "ang": 0.0, "len": 50.0, "life": 1.0, "age": 0.0})
			d.set_pose("hurt", {"lean": -20, "crouch": 7})
		await wait(1)
	a.facing = dir
	# up, twirling it
	for i in 9:
		a.set_pose("ready", {"arm": 10, "sword": -30.0 + 80.0 * i, "crouch": 7.0 - i * 0.6, "echo": 1})
		await wait(1)
	a.set_pose("windup")
	a.glint = 1.0
	await wait(7)
	a.set_pose("slash", {"lean": 32, "crouch": 6, "stance": 15, "echo": 3})
	_arc(a, -130, 80, 27, Color(0.95, 0.85, 1.0))
	impact(a, d, true)
	sfx("boom", 1.3)
	shake = 10.0
	_ring_fx(_mid(d))
	await wait(2)
	a.trail = false
	await _skid(d, dir * (12.0 if _hefty(d) else 36.0), 15, {"lean": -32})
	a.set_pose("idle")
	await wait(10)
	await _crit_end(a, d)


# ---- the khopesh warrior ----

## The sun, huge and low: a white-gold disc in a haze, with rays that turn. "r" its size.
func _draw_bigsun(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var r: float = e["r"]
	var a: float = e["life"]
	for i in 12:
		var ang: float = i / 12.0 * TAU + e["age"] * 0.35
		var v := Vector2.from_angle(ang)
		var n := v.orthogonal() * r * 0.16
		L.draw_colored_polygon(PackedVector2Array([p + v * r * 1.02 + n, p + v * r * 1.02 - n, p + v * r * (1.75 if i % 2 == 0 else 1.45)]), Color(1.0, 0.75, 0.25, 0.7 * a))
	L.draw_circle(p, r * 1.25, Color(1.0, 0.7, 0.2, 0.28 * a))
	L.draw_circle(p, r, Color(1.0, 0.82, 0.3, a))
	L.draw_circle(p, r * 0.86, Color(1.0, 0.95, 0.7, a))


## Khopesh far critical: he jumps with the sun at his back. All the foe has to go on is
## a black shape in the middle of it, and then the shape comes down.
func anim_out_of_the_sun(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var x1 := d.position.x - dir * (_reach(a, d) - 4.0)
	var apex := Vector2(clampf(d.position.x - dir * 52.0, 34.0, W - 34.0), GROUND - 62.0)
	var sun := _custom_back(_draw_bigsun, apex + Vector2(0, 60), {"r": 14.0})
	sfx("shine", 0.7)
	for i in 10:
		var f := (i + 1) / 10.0
		sun["p"] = apex + Vector2(0, lerpf(60.0, -20.0, 1.0 - (1.0 - f) * (1.0 - f)))
		sun["r"] = lerpf(10.0, 33.0, f)
		await wait(1)
	a.set_pose("crouch_low")
	await wait(4)
	sfx("whoosh", 0.9, 4.0)
	var s := a.position
	for i in 12:
		var f := (i + 1) / 12.0
		a.position = Vector2(lerpf(s.x, apex.x, f), lerpf(s.y, apex.y, 1.0 - (1.0 - f) * (1.0 - f)))
		a.modulate = Color.WHITE.lerp(Color(0.16, 0.08, 0.05), f)
		a.set_pose("jump", {"arm": -120, "sword": -110, "arm2": 0, "lean": -8, "stance": 5})
		await wait(1)
	# there he is; and that is all of him there is to see
	d.reacting = true
	d.set_pose("hurt", {"lean": -12})
	for i in 14:
		a.position.y -= 0.3
		a.glint = 0.7 if i > 7 else 0.0
		await wait(1)
	a.trail = true
	s = a.position
	for i in 7:
		var f := (i + 1) / 7.0
		a.position = Vector2(lerpf(s.x, x1, f), lerpf(s.y, GROUND, f * f))
		a.modulate = Color(0.16, 0.08, 0.05).lerp(Color.WHITE, f)
		a.set_pose("windup", {"arm": -100, "sword": -100, "lean": 10, "echo": 1})
		await wait(1)
	a.modulate = Color.WHITE
	a.position = Vector2(x1, GROUND)
	a.set_pose("slash", {"crouch": 8, "stance": 14, "lean": 32, "echo": 3})
	_arc(a, -120, 80, 28, Color(1.0, 0.9, 0.55))
	impact(a, d, true)
	sfx("boom", 0.9, 2.0)
	shake = 12.0
	_earth_burst(d.position.x, 12)
	_burst(_mid(d), 22, Color(1.0, 0.8, 0.3), Color(1.0, 0.97, 0.8), 170.0)
	a.trail = false
	sun["fade"] = 2.2
	for i in 18:
		d.reacting = true
		d.set_pose("hurt", {"lean": 32, "crouch": 8})
		await wait(1)
	await wait(6)
	await _crit_end(a, d)


## A temple wall behind the two of them: sandstone, a carved border, an eye, an ankh, a
## feather and water down each side. "k" 0..1 is how far it has risen.
func _draw_templewall(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var k: float = e["k"]
	var a: float = e["life"]
	var top := p.y - 92.0 * k
	var cut := Color(0.45, 0.28, 0.12, a)
	L.draw_rect(Rect2(p.x - 58, top, 116, p.y - top), Color(0.86, 0.66, 0.38, a))
	L.draw_rect(Rect2(p.x - 62, top - 6, 124, 7), Color(0.94, 0.76, 0.46, a))
	L.draw_rect(Rect2(p.x - 62, top, 124, 1), cut)
	for i in 14:
		L.draw_rect(Rect2(p.x - 58 + i * 8.4, top + 3, 5, 5), Color(0.2, 0.45, 0.6, a) if i % 2 == 0 else Color(0.75, 0.25, 0.15, a))
	for s: float in [-1.0, 1.0]:
		var x := p.x + s * 48.0
		L.draw_line(Vector2(x - s * 9, top + 12), Vector2(x - s * 9, p.y), cut, 1.0)
		var y := top + 20.0
		if y + 62.0 > p.y + 6.0:
			continue
		# an eye
		L.draw_line(Vector2(x - 5, y), Vector2(x + 5, y), cut, 1.0)
		L.draw_line(Vector2(x - 5, y), Vector2(x, y - 3), cut, 1.0)
		L.draw_line(Vector2(x + 5, y), Vector2(x, y - 3), cut, 1.0)
		L.draw_circle(Vector2(x, y - 1), 1.3, cut)
		L.draw_line(Vector2(x, y), Vector2(x - s * 2, y + 4), cut, 1.0)
		# an ankh
		y += 15.0
		L.draw_arc(Vector2(x, y - 2), 2.4, 0, TAU, 12, cut, 1.0)
		L.draw_line(Vector2(x, y), Vector2(x, y + 7), cut, 1.4)
		L.draw_line(Vector2(x - 3, y + 2), Vector2(x + 3, y + 2), cut, 1.4)
		# a feather
		y += 13.0
		L.draw_colored_polygon(PackedVector2Array([Vector2(x - 2, y + 8), Vector2(x - 2, y), Vector2(x + 2, y - 2), Vector2(x + 2, y + 3)]), cut)
		# water
		y += 14.0
		for j in 2:
			for i in 4:
				L.draw_line(Vector2(x - 5 + i * 2.5, y + j * 4 + (i % 2) * 2), Vector2(x - 2.5 + i * 2.5, y + j * 4 + ((i + 1) % 2) * 2), cut, 1.0)


## Khopesh close critical: the shield in the face, the hook of the sword behind the neck,
## and the foe on their knees with a fistful of hair held; the pose on every temple wall
## in Egypt. And then the arm comes down.
func anim_smite(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var big := _hefty(d)
	await _crit_charge(a)
	await _run_to(a, d.position.x - dir * (_reach(a, d) - 6.0), 8.0)
	d.reacting = true
	a.set_pose("thrust", {"arm": 150, "sword": 200, "arm2": -4, "lean": 24, "echo": 1})
	_light_hit(a, d)
	sfx("thud", 1.0, 3.0)
	shake = 4.0
	d.set_pose("hurt", {"lean": -26})
	await wait(8)
	a.set_pose("slash", {"arm": -8, "sword": 14, "arm2": 120, "echo": 2})
	_arc(a, -90, 30, 24, Color(1.0, 0.85, 0.5))
	_light_hit(a, d)
	await wait(4)
	for i in 7:
		var f := (i + 1) / 7.0
		a.set_pose("slash", {"arm": lerpf(-8.0, 40.0, f), "sword": lerpf(14.0, 40.0, f), "lean": 24.0 - 26.0 * f, "arm2": 120})
		if not big:
			d.position.x -= dir * 0.9
		d.set_pose("hurt", {"lean": 34.0 * f, "crouch": (5.0 if big else 9.0) * f})
		await wait(1)
	var wall := _custom_back(_draw_templewall, Vector2(clampf((a.position.x + d.position.x) * 0.5, 62.0, W - 62.0), GROUND - 1.0), {"k": 0.0})
	sfx("thud", 0.6, 3.0)
	var smite := {"lean": -2, "crouch": 0, "stance": 13, "arm": -148, "sword": -84, "arm2": 14, "hair": 0}
	for i in 6:
		wall["k"] = (i + 1) / 6.0
		smite["arm"] = lerpf(40.0, -148.0, (i + 1) / 6.0)
		smite["sword"] = lerpf(40.0, -84.0, (i + 1) / 6.0)
		a.set_pose("windup", smite)
		shake = 2.0
		await wait(1)
	a.glint = 1.0
	await wait(20)
	a.set_pose("slash", {"lean": 34, "crouch": 7, "stance": 14, "arm": 34, "sword": 40, "echo": 3})
	_arc(a, -130, 80, 28, Color(1.0, 0.9, 0.55))
	impact(a, d, true)
	sfx("boom", 0.9, 2.0)
	shake = 12.0
	_dust(d.position)
	_burst(d.position + Vector2(0, -16), 18, Color(1.0, 0.8, 0.3), Color.WHITE)
	for i in 18:
		d.reacting = true
		d.set_pose("hurt", {"lean": 44, "crouch": 6 if big else 10})
		await wait(1)
	wall["fade"] = 4.0
	await wait(10)
	await _crit_end(a, d)


# ---- the gentleman ----

## His bowler on its way somewhere, turned by "rot".
func _draw_bowler(L: CanvasItem, e: Dictionary) -> void:
	var a: float = e["life"]
	L.draw_set_transform(e["p"], e["rot"], Vector2.ONE)
	for o: float in [1.0, 0.0]:
		var c := Color(0.07, 0.04, 0.1, a) if o > 0.0 else Color(0.42, 0.43, 0.47, a)
		var pts := PackedVector2Array()
		for i in 9:
			var ang := PI + i / 8.0 * PI
			pts.append(Vector2(cos(ang) * (4.5 + o), sin(ang) * (5.0 + o)))
		L.draw_colored_polygon(pts, c)
		L.draw_line(Vector2(-6.4 - o, 0.4), Vector2(6.4 + o, 0.4), c, 1.8 + o * 2.0)
	L.draw_line(Vector2(-4.4, -1.4), Vector2(4.4, -1.4), Color(0.11, 0.1, 0.13, a), 1.2)
	L.draw_set_transform(Vector2.ZERO)


## Gentleman at range: his hat, thrown flat, and it comes back.
func _hat_toss(a: Fighter, d: Fighter, outcome: String) -> void:
	await _there_and_back(a, d, outcome, _draw_bowler, {"nohat": true}, 8.0)


## Gentleman far critical: a bow, hat in hand. The lunge comes straight out of the bottom
## of it and crosses the field; then the hat goes back on.
func anim_after_you(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var bow := {"nohat": true, "hathand": true, "arm2": 150, "arm": 100, "sword": 150, "cane": true}
	for i in 8:
		bow["lean"] = 46.0 * (i + 1) / 8.0
		bow["stance"] = 3.0 + i * 0.6
		a.set_pose("idle", bow)
		await wait(1)
	_callout("AFTER YOU", a.position + Vector2(0, -62), Color(0.85, 1.0, 0.9))
	var said: Dictionary = fx.back()
	said["hold"] = true
	await wait(26)
	sfx("click", 1.0, 3.0)
	a.glint = 1.0
	await wait(5)
	var lunge := {"nohat": true, "hathand": true, "lean": 30, "crouch": 6, "stance": 17, "arm": 0, "sword": 0, "arm2": 172, "echo": 3}
	a.trail = true
	sfx("whoosh", 1.1, 6.0)
	var x0 := a.position.x
	var stop := d.position.x - dir * (_reach(a, d) - 8.0)
	while absf(stop - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, stop, 14.0)
		a.set_pose("thrust", lunge)
		await wait(1)
	_streak_fx(Vector2((x0 + d.position.x) * 0.5, GROUND - 24.0), absf(d.position.x - x0))
	a.set_pose("thrust", lunge)
	impact(a, d, true)
	said["hold"] = false
	sfx("boom", 1.5)
	shake = 9.0
	_ring_fx(_mid(d))
	await wait(3)
	a.trail = false
	await _skid(d, dir * (12.0 if _hefty(d) else 38.0), 16, {"lean": -34})
	# up straight, and the hat
	a.set_pose("idle", {"nohat": true, "hathand": true, "arm2": 110})
	await wait(7)
	a.set_pose("idle", {"arm2": -58})
	sfx("click", 0.8)
	await wait(12)
	a.set_pose("idle")
	await _crit_end(a, d)


## Gentleman close critical: the cane to the knuckles, the shin and the crown of the
## head, still in its sheath. Then a half turn of the handle.
func anim_mind_your_manners(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _run_to(a, d.position.x - dir * (_reach(a, d) - 8.0), 7.0)
	d.reacting = true
	var raps := [
		[{"arm": -60, "sword": -100, "lean": 0}, {"arm": 12, "sword": 14, "lean": 10}, {"lean": 12}],
		[{"arm": -20, "sword": -80, "lean": 4}, {"arm": 60, "sword": 34, "lean": 24, "crouch": 5}, {"lean": 26, "crouch": 4}],
		[{"arm": -90, "sword": -130, "lean": -8}, {"arm": -14, "sword": 6, "lean": 14}, {"lean": 8, "crouch": 8}]]
	for k in 3:
		var up: Dictionary = raps[k][0]
		var down: Dictionary = raps[k][1]
		up["cane"] = true
		down["cane"] = true
		down["echo"] = 1
		a.set_pose("windup", up)
		await wait(5)
		a.set_pose("slash", down)
		_light_hit(a, d)
		sfx("click", 0.7 + k * 0.15, 5.0)
		d.set_pose("hurt", raps[k][2])
		await wait(7)
	_callout("MANNERS!", a.position + Vector2(0, -64), Color(0.85, 1.0, 0.9))
	var said: Dictionary = fx.back()
	said["hold"] = true
	a.set_pose("ready", {"cane": true, "arm": 30, "sword": -6, "lean": -4, "stance": 7})
	a.glint = 1.0
	sfx("click", 1.3, 4.0)
	await wait(13)
	a.trail = true
	a.position.x += dir * 5.0
	a.set_pose("thrust", {"lean": 28, "stance": 16, "echo": 3})
	impact(a, d, true)
	sfx("boom", 1.4)
	shake = 9.0
	_streak_fx(_mid(d) + Vector2(0, 2), 96.0)
	await wait(2)
	a.trail = false
	await _skid(d, dir * (12.0 if _hefty(d) else 34.0), 15, {"lean": -34})
	said["hold"] = false
	a.set_pose("idle")
	sfx("click", 0.9)
	await wait(12)
	await _crit_end(a, d)


# ---- the keyblader ----

## The key itself, turning end over end ("rot").
func _draw_flyingkey(L: CanvasItem, e: Dictionary) -> void:
	var a: float = e["life"]
	L.draw_set_transform(e["p"], e["rot"], Vector2(1, float(e.get("dir", 1))))
	for o: float in [2.0, 0.0]:
		var gold := Color(0.07, 0.04, 0.1, a) if o > 0.0 else Color(0.96, 0.78, 0.22, a)
		var steel := Color(0.07, 0.04, 0.1, a) if o > 0.0 else Color(0.85, 0.89, 0.94, a)
		L.draw_rect(Rect2(-13, -3.5, 7, 7), gold, false, 1.8 + o)
		L.draw_line(Vector2(-6, 0), Vector2(12, 0), steel, 2.2 + o)
		L.draw_line(Vector2(11, 0), Vector2(11, 5), steel, 1.6 + o)
		L.draw_line(Vector2(7, 0), Vector2(7, 4), steel, 1.6 + o)
	L.draw_set_transform(Vector2.ZERO)


## Keyblader at range: he throws the key, and it comes back.
func _key_toss(a: Fighter, d: Fighter, outcome: String) -> void:
	await _there_and_back(a, d, outcome, _draw_flyingkey, {"noweapon": true}, 12.0)


## A keyhole in the air as tall as a door, rimmed in light. "k" 0..1 is its size, "open"
## 0..1 how bright it is on the other side.
func _draw_keyhole(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var k: float = e["k"]
	var a: float = e["life"]
	var o: float = e["open"]
	if k < 0.05:
		return
	if o > 0.0:
		for i in 14:
			var ang: float = i / 14.0 * TAU + e["age"] * 0.5
			var v := Vector2.from_angle(ang)
			var n := v.orthogonal() * 7.0 * o
			L.draw_colored_polygon(PackedVector2Array([p, p + v * 100.0 * o + n, p + v * 100.0 * o - n]), Color(1.0, 0.95, 0.7, 0.32 * a))
	for g: float in [4.0, 0.0]:
		var c := Color(0.6, 0.95, 1.0, 0.9 * a) if g > 0.0 else Color(0.04, 0.06, 0.16).lerp(Color(1.0, 1.0, 0.92), o)
		c.a *= a
		L.draw_circle(p + Vector2(0, -12) * k, (15.0 + g) * k, c)
		L.draw_colored_polygon(PackedVector2Array([p + Vector2(-6 - g, -6) * k, p + Vector2(6 + g, -6) * k, p + Vector2(13 + g, 30 + g) * k, p + Vector2(-13 - g, 30 + g) * k]), c)


## Keyblader far critical: a keyhole opens in the air behind the foe. He points the key; a
## line of light goes through the foe and into the lock; and he turns it.
func anim_unlock(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var m := _mid(d)
	var hole := _custom_back(_draw_keyhole, m + Vector2(dir * 6.0, -16.0), {"k": 0.0, "open": 0.0})
	sfx("cast", 1.2)
	a.set_pose("ready", {"arm": -30, "sword": -60, "lean": -4, "crouch": 2})
	for i in 12:
		hole["k"] = sin((i + 1) / 12.0 * PI * 0.62) / sin(PI * 0.62)
		await wait(1)
	a.set_pose("thrust_wind", {"arm": 170, "sword": 0})
	await wait(7)
	var aim := {"lean": 14, "crouch": 3, "stance": 12, "arm": -4, "sword": -4}
	a.set_pose("thrust", aim)
	a.glint = 1.0
	sfx("shine", 1.2)
	await wait(2)
	var tip := _whip_tip(a)
	var beam := _custom(_draw_beamline, tip, {"q": tip, "w": 1.5, "col": Color(0.6, 0.95, 1.0)})
	d.reacting = true
	for i in 7:
		beam["q"] = tip.lerp(m, (i + 1) / 7.0)
		await wait(1)
	_light_hit(a, d)
	var big := _hefty(d)
	for i in 14:
		d.reacting = true
		d.set_pose("hurt", {"lean": -14})
		if not big:
			d.position.y = GROUND - 10.0 * (i + 1) / 14.0
		beam["q"] = m + Vector2(0, d.position.y - GROUND)
		beam["w"] = 1.5 + sin(i * 1.4) * 0.8
		await wait(1)
	# the turn of the key
	for i in 5:
		aim["arm"] = -4.0 + 16.0 * (i + 1) / 5.0
		aim["sword"] = -4.0 + 50.0 * sin((i + 1) / 5.0 * PI)
		a.set_pose("thrust", aim)
		await wait(1)
	sfx("click", 0.6, 8.0)
	a.glint = 1.0
	await wait(4)
	beam["fade"] = 5.0
	impact(a, d, true)
	sfx("boom", 1.2, 2.0)
	shake = 11.0
	flash = 1.0
	_burst(m, 26, Color(1.0, 0.95, 0.6), Color(0.6, 0.95, 1.0), 200.0)
	var y0 := d.position.y
	for i in 22:
		hole["open"] = minf(1.0, (i + 1) / 5.0)
		d.reacting = true
		d.position.y = lerpf(y0, GROUND, minf(1.0, i / 10.0))
		d.set_pose("hurt", {"lean": 22, "crouch": minf(7.0, i * 0.6)})
		await wait(1)
	d.position.y = GROUND
	hole["fade"] = 4.0
	a.set_pose("ready")
	await wait(12)
	await _crit_end(a, d)


## Keyblader close critical: a second key comes to his other hand, dark where the first is
## bright. Left, right, left, right, and then both at once.
func anim_both_keys(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready", {"twin": true, "arm": -20, "sword": -56, "arm2": -150, "sword2": -120, "lean": -2, "crouch": 2})
	sfx("shine", 0.9)
	_burst(a.position + Vector2(-dir * 8, -34), 18, Color(0.7, 0.5, 1.0), Color.WHITE)
	flash = 0.5
	await wait(10)
	a.trail = true
	await _run_to(a, d.position.x - dir * (_reach(a, d) - 3.0), 10.0, {"twin": true, "sword2": 176})
	d.reacting = true
	var gold := Color(1.0, 0.92, 0.55)
	var dark := Color(0.8, 0.6, 1.0)
	for k in 6:
		if k % 2 == 0:
			a.set_pose("slash", {"twin": true, "arm": 22, "sword": 30, "arm2": -140, "sword2": -150, "echo": 2})
			_arc(a, -100, 60, 24, gold)
		else:
			a.set_pose("slash_up", {"twin": true, "arm": 130, "sword": 150, "arm2": -14, "sword2": -30, "lean": 18, "echo": 2})
			_arc(a, 80, -70, 24, dark)
		_light_hit(a, d)
		sfx("swing", 1.0 + k * 0.07)
		d.set_pose("hurt", {"lean": -18 if k % 2 == 0 else 10})
		d.position.x = clampf(d.position.x + dir * 1.0, 20.0, W - 20.0)
		a.position.x = d.position.x - dir * (_reach(a, d) - 3.0)
		await wait(6)
	# a jump, both of them over his head
	for i in 9:
		a.position.y = GROUND - 26.0 * sin((i + 1) / 9.0 * PI * 0.5)
		a.set_pose("jump", {"twin": true, "arm": -100, "sword": -130, "arm2": -120, "sword2": -140, "echo": 1})
		await wait(1)
	a.glint = 1.0
	await wait(6)
	while a.position.y < GROUND - 0.5:
		a.position.y = move_toward(a.position.y, GROUND, 9.0)
		await wait(1)
	a.position.y = GROUND
	a.set_pose("slash", {"twin": true, "arm": 40, "sword": 44, "arm2": 10, "sword2": -4, "lean": 32, "crouch": 7, "stance": 14, "echo": 3})
	var m := _mid(d)
	fx.append({"type": "slice", "p": m, "ang": 0.8, "len": 72.0, "life": 1.0, "age": 0.0})
	fx.append({"type": "slice", "p": m, "ang": -0.8, "len": 72.0, "life": 1.0, "age": 0.0})
	impact(a, d, true)
	sfx("boom", 1.2, 2.0)
	shake = 11.0
	_burst(m, 24, gold, dark, 180.0)
	await wait(2)
	a.trail = false
	await _skid(d, dir * (12.0 if _hefty(d) else 34.0), 15, {"lean": -32})
	_burst(a.position + Vector2(-dir * 4, -24), 10, dark, Color.WHITE, 80.0)
	a.set_pose("ready")
	await wait(8)
	await _crit_end(a, d)


# ---- the Kyoshi warrior ----

## An open iron fan spinning flat through the air.
func _draw_flyingfan(L: CanvasItem, e: Dictionary) -> void:
	var a: float = e["life"]
	L.draw_set_transform(e["p"], e["rot"], Vector2.ONE)
	for o: float in [1.2, 0.0, -2.6]:
		var c := Color(0.07, 0.04, 0.1, a) if o > 0.0 else (Color(0.93, 0.75, 0.28, a) if o == 0.0 else Color(0.23, 0.6, 0.35, a))
		var pts := PackedVector2Array([Vector2(-3 - o, 0)])
		for i in 9:
			pts.append(Vector2(-3, 0) + Vector2.from_angle((i / 8.0 - 0.5) * 2.3) * (11.0 + o))
		L.draw_colored_polygon(pts, c)
	for i in 5:
		L.draw_line(Vector2(-3, 0), Vector2(-3, 0) + Vector2.from_angle((i / 4.0 - 0.5) * 2.1) * 10.5, Color(0.93, 0.75, 0.28, a), 0.8)
	L.draw_set_transform(Vector2.ZERO)


## Kyoshi warrior at range: a fan, thrown wide, and it comes back.
func _fan_toss(a: Fighter, d: Fighter, outcome: String) -> void:
	await _there_and_back(a, d, outcome, _draw_flyingfan, {"noweapon": true}, 18.0)


## Kyoshi warrior far critical: both fans let go, one high and one low. They cross on the
## foe, and she is there to catch them, snap them shut and use them.
func anim_crosswind(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("windup", {"arm2": -150, "sword2": -150})
	await wait(7)
	a.set_pose("slash", {"noweapon": true, "noweapon2": true, "arm": -20, "arm2": 30, "echo": 1})
	sfx("throw", 1.1)
	sfx("wind", 1.4)
	var p0 := a.position + Vector2(dir * 12, -26)
	var m := _mid(d)
	var fans: Array = []
	for i in 2:
		fans.append(_custom(_draw_flyingfan, p0, {"rot": 0.0}))
	var x0 := a.position.x
	var stop := d.position.x - dir * (_reach(a, d) - 2.0)
	d.reacting = true
	for i in 18:
		var f := (i + 1) / 18.0
		for k in 2:
			var bend := -36.0 if k == 0 else 17.0
			fans[k]["p"] = p0.lerp(m, f) + Vector2(0, sin(f * PI) * bend)
			fans[k]["rot"] += (0.55 if k == 0 else -0.55) * dir
		if i == 5:
			a.trail = true
		if i > 5:
			a.position.x = lerpf(x0, stop, (i - 5) / 18.0)
			a.set_pose("run" if (i / 3) % 2 == 0 else "run2", {"noweapon": true, "noweapon2": true})
		await wait(1)
	for k in 2:
		_light_hit(a, d)
		var c := _hanging_cut(m, 40.0 if k == 0 else -40.0, 46.0, Color(0.7, 1.0, 0.75))
		c["fade"] = 2.4
		d.set_pose("hurt", {"lean": 16 if k == 0 else -16})
		await wait(3)
	# back into her hands as she gets there
	var x2 := a.position.x
	for i in 8:
		var f := (i + 1) / 8.0
		a.position.x = lerpf(x2, stop, f)
		a.set_pose("ready", {"noweapon": true, "noweapon2": true, "arm": -30, "arm2": -150, "crouch": 3})
		for k in 2:
			var hand := a.position + Vector2(dir * (13.0 if k == 0 else -8.0), -34)
			fans[k]["p"] = m.lerp(hand, f) + Vector2(0, -sin(f * PI) * (22.0 if k == 0 else 8.0))
			fans[k]["rot"] -= 0.6 * dir
		await wait(1)
	for e: Dictionary in fans:
		e["life"] = 0.0
	a.position.x = stop
	sfx("click", 1.2, 4.0)
	a.set_pose("windup", {"shut": true, "shut2": true, "arm": 170, "sword": 0, "arm2": 178, "sword2": 0, "lean": -8, "crouch": 5})
	a.glint = 1.0
	await wait(9)
	a.position.x += dir * 4.0
	a.set_pose("thrust", {"shut": true, "shut2": true, "arm": -8, "sword": -4, "arm2": 6, "sword2": 4, "lean": 30, "stance": 15, "echo": 3})
	impact(a, d, true)
	sfx("boom", 1.3)
	shake = 10.0
	_ring_fx(m)
	_ring_fx(m + Vector2(dir * 10, 0), 12.0)
	_burst(m, 18, Color(0.6, 1.0, 0.65), Color(1.0, 0.95, 0.7), 170.0)
	await wait(2)
	a.trail = false
	await _skid(d, dir * (14.0 if _hefty(d) else 42.0), 16, {"lean": -34})
	a.set_pose("ready")
	await wait(8)
	await _crit_end(a, d)


## Kyoshi warrior close critical: a shut fan to the wrist and one to the elbow, and the
## foe is already falling; all she does is turn round and help them on their way.
func anim_your_own_weight(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var big := _hefty(d)
	await _crit_charge(a)
	await _run_to(a, d.position.x - dir * (_reach(a, d) - 3.0), 8.0)
	d.reacting = true
	for k in 3:
		a.set_pose("slash" if k < 2 else "thrust", {"shut": true, "shut2": true, "arm": [-14, 150, 30][k], "sword": [10, 160, 30][k], "arm2": [150, 0, 160][k], "sword2": [160, 14, 170][k], "lean": 14 + k * 5, "echo": 1})
		_light_hit(a, d)
		sfx("click", 0.9 + k * 0.15, 4.0)
		d.set_pose("hurt", {"lean": [-8, 12, 30][k], "crouch": [2, 3, 5][k]})
		await wait(7)
	# under the arm, and round
	a.set_pose("crouch_low", {"shut": true, "shut2": true, "lean": 24, "crouch": 8, "arm": -40, "sword": -40})
	a.glint = 1.0
	await wait(7)
	sfx("whoosh", 0.7, 6.0)
	if big:
		# too heavy to go over: the front leg goes from under them instead
		a.trail = true
		a.set_pose("slash", {"lean": 36, "crouch": 8, "stance": 16, "arm": 40, "arm2": 20, "sword2": 30, "echo": 3})
		_arc(a, 90, -40, 26, Color(0.75, 1.0, 0.8))
		for i in 5:
			d.set_pose("hurt", {"lean": 8.0 * (i + 1), "crouch": 1.6 * (i + 1)})
			await wait(1)
	else:
		var x0 := d.position.x
		var x1 := a.position.x - dir * 34.0
		if x1 < 20.0 or x1 > W - 20.0:
			x1 = clampf(x0 + dir * 16.0, 20.0, W - 20.0)
		for i in 17:
			var f := (i + 1) / 17.0
			d.reacting = true
			d.position = Vector2(lerpf(x0, x1, f), GROUND - sin(f * PI) * 52.0)
			d.set_pose("hurt", {"lean": 20, "rot": 300.0 * f * (-dir * d.facing)})
			if i == 6:
				a.set_pose("slash_up", {"arm": -90, "sword": -100, "arm2": -110, "sword2": -110, "lean": -14, "crouch": 3})
			if i == 10:
				a.facing = 1 if x1 > a.position.x else -1
				a.set_pose("slash", {"lean": 30, "crouch": 6, "stance": 13, "arm": 40, "arm2": 20, "sword2": 20, "echo": 2})
			await wait(1)
		d.position = Vector2(x1, GROUND)
		d.set_pose("fallen")
	impact(a, d, true)
	sfx("boom", 0.9, 3.0)
	shake = 13.0
	_dust(d.position)
	_earth_burst(d.position.x, 10)
	fx.append({"type": "tremor", "p": Vector2(d.position.x, GROUND + 2.0), "r": 8.0, "col": Color(0.8, 1.0, 0.75), "life": 1.0, "age": 0.0})
	for i in 18:
		d.reacting = true
		if big:
			d.set_pose("hurt", {"lean": 34, "crouch": 8})
		else:
			d.set_pose("fallen")
		await wait(1)
	a.trail = false
	a.set_pose("ready")
	d.set_pose("hurt")
	await wait(8)
	await _crit_end(a, d)


# ---- the goblin rogue ----

## A barrel on its side, rolling ("rot"), with two knives sticking out of it.
func _draw_barrel(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var a: float = e["life"]
	var r := 12.0
	for i in 2:
		var v := Vector2.from_angle(float(e["rot"]) + i * PI)
		L.draw_line(p + v * r, p + v * (r + 8.0), Color(0.07, 0.04, 0.1, a), 3.6)
		L.draw_line(p + v * r, p + v * (r + 7.0), Color(0.85, 0.9, 0.93, a), 1.8)
	L.draw_circle(p, r + 1.2, Color(0.07, 0.04, 0.1, a))
	L.draw_circle(p, r, Color(0.5, 0.52, 0.56, a))
	L.draw_circle(p, r - 1.8, Color(0.62, 0.4, 0.2, a))
	for i in 5:
		var v := Vector2.from_angle(float(e["rot"])).orthogonal() * (i - 2) * 3.8
		var h := sqrt(maxf(0.0, 100.0 - v.length_squared()))
		var w := Vector2.from_angle(float(e["rot"])) * h
		L.draw_line(p + v - w, p + v + w, Color(0.36, 0.21, 0.1, a), 1.0)
	L.draw_circle(p, 2.4, Color(0.2, 0.1, 0.06, a))
	# two eyes in the bung hole's dark
	L.draw_circle(p + Vector2(-0.8, 0), 0.7, Color(1.0, 0.9, 0.3, a))
	L.draw_circle(p + Vector2(1.0, 0), 0.7, Color(1.0, 0.9, 0.3, a))


## One stave of a barrel that has come apart; it falls under its own weight.
func _draw_stave(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"] + Vector2(0, 150.0 * e["age"] * e["age"])
	p.y = minf(p.y, GROUND + 1.0)
	var v: Vector2 = Vector2.from_angle(float(e["rot"]) + e["age"] * float(e["spin"])) * 8.0
	L.draw_line(p - v * 1.1, p + v * 1.1, Color(0.07, 0.04, 0.1, e["life"]), 4.4)
	L.draw_line(p - v, p + v, Color(0.62, 0.4, 0.2, e["life"]), 2.4)


## Goblin rogue far critical: into a barrel, down the field at the foe with a knife out
## of each side, and out of the wreck of it with both of them.
func anim_barrel_run(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	_smoke(a.position)
	sfx("thud", 1.2, 3.0)
	a.alpha = 0.0
	var b := _custom(_draw_barrel, a.position + Vector2(0, -12), {"rot": 0.0})
	for i in 9:
		b["p"].x = a.position.x - dir * sin((i + 1) / 9.0 * PI) * 7.0  # rocks back
		b["rot"] = -dir * sin((i + 1) / 9.0 * PI) * 0.6
		await wait(1)
	var x0 := a.position.x
	var x1 := d.position.x - dir * (18.0 + d.front_pad)
	var n := maxi(10, int(absf(x1 - x0) / 5.0))
	for i in n:
		var f := (i + 1.0) / n
		var x := lerpf(x0, x1, f * (0.6 + 0.4 * f))
		b["rot"] += (x - b["p"].x) / 12.0
		b["p"] = Vector2(x, GROUND - 12.0 - absf(sin(f * PI * 3.0)) * 7.0)
		a.position.x = x
		if i % 4 == 0:
			_dust(Vector2(x, GROUND))
			sfx("thud", 1.5, -3.0)
		await wait(1)
	d.reacting = true
	_light_hit(a, d)
	sfx("boom", 1.5)
	shake = 7.0
	d.set_pose("hurt", {"lean": 24, "crouch": 4})
	b["life"] = 0.0
	for i in 8:
		_custom(_draw_stave, a.position + Vector2(0, -14), {"rot": i * 0.8, "spin": rng.randf_range(-9, 9), "v": Vector2(rng.randf_range(-90, 90), -rng.randf_range(50, 130)), "fade": 1.3})
	# and up out of it
	a.alpha = 1.0
	a.trail = true
	var top := 40.0 + _tall(d) * 1.4
	x1 = d.position.x - dir * (_reach(a, d) - 5.0)
	var s := a.position.x
	for i in 11:
		var f := (i + 1) / 11.0
		a.position = Vector2(lerpf(s, x1, f), GROUND - top * sin(f * PI * 0.5))
		a.set_pose("jump", {"rot": 360.0 * f, "echo": 1})
		await wait(1)
	a.set_pose("jump", {"arm": -100, "sword": -80, "arm2": -130, "sword2": -100, "kick": 0.6})
	a.glint = 1.0
	await wait(6)
	while a.position.y < GROUND - 0.5:
		a.position.y = move_toward(a.position.y, GROUND, 9.0)
		a.set_pose("plunge", {"echo": 2})
		await wait(1)
	a.position.y = GROUND
	a.set_pose("slash", {"echo": 3, "stance": 12})
	_arc(a, -120, 80, 22, Color(0.9, 1.0, 0.7))
	impact(a, d, true)
	sfx("boom", 1.3)
	shake = 10.0
	fx.append({"type": "cut", "p": _mid(d), "life": 1.0, "age": 0.0})
	a.trail = false
	for i in 16:
		d.reacting = true
		d.set_pose("hurt", {"lean": 30, "crouch": 6})
		await wait(1)
	a.set_pose("ready")
	await wait(8)
	await _crit_end(a, d)


## Goblin rogue close critical: they are too tall. An ankle, a knee and the back of the
## other knee, and now they are just the right height.
func anim_cut_down_to_size(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var gap := _reach(a, d) - 3.0
	await _run_to(a, d.position.x - dir * gap, 9.0)
	d.reacting = true
	a.trail = true
	var deep := 4.0 if _hefty(d) else 9.0
	var near := a.position.x
	var far := clampf(d.position.x + dir * gap, 12.0, W - 12.0)
	var low := {"lean": 58, "crouch": 9, "stance": 12, "arm": 30, "sword": 8, "arm2": 50, "sword2": 20, "nod": -40, "hair": 6}
	for k in 3:
		var x0 := a.position.x
		var x1 := far if k % 2 == 0 else near
		if k == 2:
			x1 = near + dir * 2.0  # a short jab from in front
		a.facing = 1 if d.position.x > a.position.x else -1
		sfx("whoosh", 1.5, 2.0)
		for i in 6:
			var f := (i + 1) / 6.0
			a.position.x = lerpf(x0, x1, f)
			a.set_pose("through", low)
			if i == 2:
				_light_hit(a, d)
				sfx("swing", 1.2 + k * 0.1)
				fx.append({"type": "slice", "p": d.position + Vector2(0, -4.0 - k * 3.0), "ang": [0.1, -0.25, 0.3][k], "len": 34.0, "life": 1.0, "age": 0.0})
				d.set_pose("hurt", {"lean": [-10, 14, 16][k], "crouch": deep * (k + 1) / 3.0, "stance": 7 + k * 2})
			await wait(1)
		_dust(a.position)
		await wait(3)
	a.trail = false
	# eye to eye
	a.position.x = d.position.x - dir * gap
	a.facing = dir
	a.set_pose("idle", {"lean": 2, "crouch": 0, "nod": 0, "arm": -20, "arm2": -150, "sword": -40, "sword2": -60})
	a.glint = 1.0
	await wait(16)
	a.trail = true
	a.position.x += dir * 4.0
	a.set_pose("thrust", {"arm": -8, "sword": 4, "arm2": 10, "sword2": -6, "lean": 40, "stance": 14, "echo": 3})
	impact(a, d, true)
	sfx("boom", 1.4)
	shake = 10.0
	var m := d.position + Vector2(-dir * 2, -20)
	fx.append({"type": "slice", "p": m, "ang": 0.7, "len": 46.0, "life": 1.0, "age": 0.0})
	fx.append({"type": "slice", "p": m, "ang": -0.7, "len": 46.0, "life": 1.0, "age": 0.0})
	await wait(2)
	a.trail = false
	await _skid(d, dir * (8.0 if _hefty(d) else 26.0), 14, {"lean": -34, "crouch": deep})
	await wait(12)
	await _crit_end(a, d)


# ---- the goblin duelist ----

## His hat, plume and all, on its own in the air.
func _draw_plumehat(L: CanvasItem, e: Dictionary) -> void:
	var a: float = e["life"]
	var s := sin(e["age"] * 7.0) * 1.2
	L.draw_set_transform(e["p"], e["rot"], Vector2(float(e["dir"]), 1))
	var plume := PackedVector2Array([Vector2(-1, -5), Vector2(-5, -9 + s), Vector2(-10, -8 + s), Vector2(-13, -4 + s)])
	L.draw_polyline(plume, Color(0.07, 0.04, 0.1, a), 5.0)
	L.draw_polyline(plume, Color(0.97, 0.94, 0.88, a), 3.0)
	for o: float in [1.0, 0.0]:
		var c := Color(0.07, 0.04, 0.1, a) if o > 0.0 else Color(0.21, 0.15, 0.35, a)
		L.draw_colored_polygon(PackedVector2Array([Vector2(-8 - o, -1 - o), Vector2(-3 - o, -1), Vector2(-3 - o, -5 - o), Vector2(3 + o, -5 - o), Vector2(3 + o, -1), Vector2(8 + o, -2 - o), Vector2(6 + o, 1 + o), Vector2(-6 - o, 1 + o)]), c)
	L.draw_line(Vector2(-3, -1.6), Vector2(3, -1.6), Color(0.94, 0.77, 0.27, a), 1.0)
	L.draw_set_transform(Vector2.ZERO)


## The air going round a drill: a corkscrew of light from "p" back along -"dir".
func _draw_corkscrew(L: CanvasItem, e: Dictionary) -> void:
	var pts := PackedVector2Array()
	var dir: float = e["dir"]
	for i in 40:
		var f := i / 39.0
		pts.append(e["p"] + Vector2(-dir * f * 38.0, sin(f * 22.0 - e["age"] * 40.0) * (1.5 + 10.0 * f)))
	for i in 39:
		L.draw_line(pts[i], pts[i + 1], Color(1.0, 0.95, 0.75, (1.0 - i / 45.0) * e["life"]), 1.6)


## Goblin duelist far critical: he goes so fast that his hat stays where it was. Point
## first, flat out, spinning like a drill; and he is back on his feet in time for the hat.
func anim_hold_my_hat(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("thrust_wind", {"crouch": 7, "lean": -14})
	a.glint = 1.0
	await wait(19)
	sfx("whoosh", 1.0, 6.0)
	var h0 := a.position + Vector2(-dir * 2, -31)
	var hat := _custom(_draw_plumehat, h0, {"rot": 0.0, "dir": dir})
	var screw := _custom(_draw_corkscrew, a.position, {"dir": float(dir)})
	a.trail = true
	var y := GROUND - 9.0 - _tall(d) * 0.7
	var x0 := a.position.x
	var stop := d.position.x - dir * (28.0 + d.front_pad)
	var fly := {"nohat": true, "rot": 90.0, "lean": 0, "crouch": 0, "stance": 1, "arm": -88, "sword": -90, "arm2": 96, "hair": 0, "kick": 0.0, "echo": 1}
	var n := maxi(6, int(absf(stop - x0) / 10.0))
	for i in n:
		var f := (i + 1.0) / n
		a.position = Vector2(lerpf(x0, stop, f), lerpf(GROUND, y, minf(1.0, f * 3.0)))
		a.set_pose("thrust", fly)
		screw["p"] = a.position + Vector2(dir * 32.0, -14.0)
		await wait(1)
	# boring in
	d.reacting = true
	for i in 18:
		if i % 5 == 0:
			_light_hit(a, d)
			_burst(a.position + Vector2(dir * 26, -14), 6, Color(1.0, 0.9, 0.5), Color.WHITE)
			d.set_pose("hurt", {"lean": -12 - i})
		var push := dir * 0.4
		d.position.x = clampf(d.position.x + push, 20.0, W - 20.0)
		a.position.x = d.position.x - dir * (26.0 + d.front_pad)
		a.set_pose("thrust", fly)
		screw["p"] = a.position + Vector2(dir * 32.0, -14.0)
		hat["p"] = h0 + Vector2(0, sin(i * 0.4) * 1.5)
		await wait(1)
	impact(a, d, true)
	sfx("boom", 1.3, 2.0)
	shake = 10.0
	_ring_fx(_mid(d))
	screw["fade"] = 8.0
	_skid(d, dir * (12.0 if _hefty(d) else 36.0), 16, {"lean": -34})
	# back off the point, over, and down under the hat
	var s := a.position
	var x1 := clampf(s.x - dir * 12.0, 16.0, W - 16.0)
	for i in 17:
		var f := (i + 1) / 17.0
		a.position = Vector2(lerpf(s.x, x1, f), lerpf(s.y, GROUND, f) - sin(f * PI) * 26.0)
		a.set_pose("jump", {"nohat": true, "rot": 90.0 - 450.0 * f})
		hat["p"] = h0.lerp(Vector2(x1, GROUND - 44.0), f) + Vector2(0, -sin(f * PI) * 16.0)
		hat["rot"] = sin(f * TAU) * 0.4
		await wait(1)
	a.position = Vector2(x1, GROUND)
	a.trail = false
	_dust(a.position)
	a.set_pose("idle", {"nohat": true})
	for i in 7:
		hat["p"].y = lerpf(GROUND - 44.0, GROUND - 29.0, (i + 1) / 7.0)
		await wait(1)
	hat["life"] = 0.0
	sfx("click", 1.0)
	a.set_pose("idle")
	await wait(12)
	await _crit_end(a, d)


## A capital G in strokes of light, "k" 0..1 of it written so far.
func _draw_initial(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var r: float = e["r"]
	var pts: Array[Vector2] = [Vector2(0.75, -0.8), Vector2(0.1, -1.0), Vector2(-0.65, -0.75), Vector2(-0.85, 0.0), Vector2(-0.6, 0.8), Vector2(0.1, 1.0), Vector2(0.75, 0.75), Vector2(0.8, 0.1), Vector2(0.05, 0.1)]
	var far: float = e["k"] * (pts.size() - 1)
	for i in pts.size() - 1:
		if far <= i:
			break
		var u := p + pts[i] * r
		var v := p + pts[i].lerp(pts[i + 1], minf(1.0, far - i)) * r
		L.draw_line(u, v, Color(1.0, 0.45, 0.3, 0.5 * e["life"]), 7.0)
		L.draw_circle(v, 1.6, Color(1.0, 0.95, 0.75, e["life"]))
		L.draw_line(u, v, Color(1.0, 0.95, 0.75, e["life"]), 3.0)


## Goblin duelist close critical: three flicks of the wrist and there it is, all down the
## front of them: his initial. He dots it.
func anim_signed_in_steel(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _run_to(a, d.position.x - dir * (_reach(a, d) - 4.0), 8.0)
	d.reacting = true
	var m := d.position + Vector2(0, -23 - _tall(d) * 0.6)
	var g := _custom(_draw_initial, m, {"k": 0.0, "r": 19.0})
	var flicks := [["slash_up", -40, -50], ["slash", 30, 34], ["thrust", -4, -6]]
	for k in 3:
		a.set_pose("windup" if k == 1 else "thrust_wind", {"arm2": -128})
		await wait(3)
		a.set_pose(flicks[k][0], {"arm": flicks[k][1], "sword": flicks[k][2], "lean": 14, "echo": 2})
		_light_hit(a, d)
		sfx("swing", 1.3 + k * 0.12)
		d.set_pose("hurt", {"lean": -6 - k * 5})
		for i in 6:
			g["k"] = (k + (i + 1) / 6.0) / 3.0
			await wait(1)
		await wait(2)
	# admires it
	a.set_pose("idle", {"lean": -14, "arm": -30, "sword": -70})
	a.glint = 1.0
	await wait(16)
	a.trail = true
	a.position.x += dir * 5.0
	a.set_pose("thrust", {"lean": 32, "stance": 16, "echo": 3, "arm": -8, "sword": -10})
	impact(a, d, true)
	sfx("boom", 1.4)
	shake = 9.0
	g["r"] = 24.0
	g["fade"] = 2.0
	_burst(m, 24, Color(1.0, 0.55, 0.35), Color(1.0, 0.95, 0.75), 180.0)
	_streak_fx(m, 80.0)
	await wait(2)
	a.trail = false
	await _skid(d, dir * (10.0 if _hefty(d) else 30.0), 15, {"lean": -32})
	a.set_pose("idle")
	await wait(12)
	await _crit_end(a, d)


# ---- shared by the polearms, shields and armour ----

## Carries both fighters dx px along the ground over some frames, the foe held in the hurt
## pose; whoever is held at the edge of the screen stops there, and so does the other.
func _drive(a: Fighter, d: Fighter, dx: float, frames: int, pose: String, extra: Dictionary, lean: float) -> void:
	var gap := d.position.x - a.position.x
	for i in frames:
		d.reacting = true
		d.position.x = clampf(d.position.x + dx / frames, 20.0, W - 20.0)
		a.position.x = d.position.x - gap
		a.set_pose(pose, extra.merged({"stance": 14 if (i / 3) % 2 == 0 else 8}, true))
		d.set_pose("hurt", {"lean": lean + (i % 4)})
		if i % 3 == 0:
			_dust(d.position)
			_dust(a.position)
		await wait(1)


## The foe held where they are in the hurt pose for some frames.
func _stay_hurt(d: Fighter, frames: int, extra: Dictionary) -> void:
	for i in frames:
		d.reacting = true
		d.set_pose("hurt", extra)
		await wait(1)


# ---- the akuso ----

## One of the weapons off his back, in the air, turned by "rot": TOOLS[kind] in akuso.gd.
func _draw_tool(L: CanvasItem, e: Dictionary) -> void:
	var a: float = e["life"]
	var who: Fighter = e["who"]
	L.draw_set_transform(e["p"], e["rot"], Vector2(1.45, 1.45))
	for o: float in [1.5, 0.0]:
		for s: Array in who.look.TOOLS[e["kind"]]:
			var c: Color = Color(0.07, 0.04, 0.1) if o > 0.0 else who.pal[s[2]]
			c.a = a
			var v := (s[1] - s[0] as Vector2).normalized() * o * 0.5
			L.draw_line(s[0] - v - Vector2(5, 0), s[1] + v - Vector2(5, 0), c, float(s[3]) + o)
	L.draw_set_transform(Vector2.ZERO)


## Akuso at range: he takes something off his back and throws it.
func _tool_toss(a: Fighter, d: Fighter, outcome: String) -> void:
	a.set_pose("idle", {"arm2": -150, "lean": -10, "stance": 9})
	await wait(12)
	a.set_pose("idle", {"arm2": 6, "lean": 22, "stance": 11, "tools": 6})
	sfx("throw", 0.8)
	var p0 := a.position + Vector2(a.facing * 8, -34)
	var p1 := _mid(d) + (Vector2(a.facing * 90.0, 14) if outcome == "miss" else Vector2(-a.facing * 4.0, 0))
	var e := _custom(_draw_tool, p0, {"kind": rng.randi_range(0, 6), "rot": 0.0, "who": a})
	var n := maxi(8, int(absf(p1.x - p0.x) / 6.5))
	var dodge_at := int(n * 0.25)
	for i in n:
		var f := (i + 1.0) / n
		e["p"] = p0.lerp(p1, f) + Vector2(0, -sin(f * PI) * 8.0)
		e["rot"] += a.facing * 0.5
		if outcome == "miss" and i == dodge_at:
			_dodge(d, _away(a, d))
		await wait(1)
	if outcome != "miss":
		impact(a, d, outcome == "crit")
		e["v"] = Vector2(-a.facing * 40.0, -110.0)
	e["fade"] = 4.0
	await wait(12)
	a.set_pose("ready", {"tools": 6})
	a.stance = "neutral"
	await wait(4)


## One of the four that Seven Tools throws: it flies, hits, and bounces off (run without await).
func _tool_volley(a: Fighter, d: Fighter, kind: int) -> void:
	var dir := a.facing
	var p0 := a.position + Vector2(dir * 8, -34)
	var e := _custom(_draw_tool, p0, {"kind": kind, "rot": 0.0, "who": a})
	for i in 9:
		var f := (i + 1) / 9.0
		e["p"] = p0.lerp(_mid(d) + Vector2(-dir * 4, (kind % 3 - 1) * 8.0), f) + Vector2(0, -sin(f * PI) * 12.0)
		e["rot"] += dir * 0.7
		await wait(1)
	_light_hit(a, d)
	d.reacting = true
	d.set_pose("hurt", {"lean": -14 if kind % 2 == 0 else 12})
	e["v"] = Vector2(-dir * (20.0 + kind * 14.0), -150.0)
	e["fade"] = 2.4


## Akuso far critical: a mallet, a sickle, an axe and a saw, one after another off his back
## and at the foe; and he is in the air behind the last of them with the naginata.
func anim_seven_tools(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	for k in 4:
		a.set_pose("idle", {"arm2": -150, "lean": -12, "stance": 9, "tools": 7 - k})
		await wait(4)
		a.set_pose("idle", {"arm2": 6, "lean": 24, "stance": 12, "tools": 6 - k})
		sfx("throw", 0.8 + k * 0.1)
		_tool_volley(a, d, k)
		await wait(4)
	a.set_pose("crouch_low", {"tools": 3})
	await wait(4)
	a.trail = true
	sfx("whoosh", 0.7, 5.0)
	var s := a.position
	var x1 := d.position.x - dir * (_reach(a, d) - 8.0)
	for i in 17:
		var f := (i + 1) / 17.0
		a.position = Vector2(lerpf(s.x, x1, f), GROUND - sin(f * PI) * 58.0)
		a.set_pose("jump", {"tools": 3, "sword": -130.0 + 60.0 * maxf(0.0, f * 2.0 - 1.0)})
		if i == 9:
			a.glint = 1.0
		await wait(1)
	a.position = Vector2(x1, GROUND)
	a.set_pose("slash", {"tools": 3, "crouch": 8, "stance": 15, "lean": 32})
	_arc(a, -120, 70, 34, Color(1.0, 0.75, 0.6))
	impact(a, d, true)
	sfx("boom", 0.9, 2.0)
	shake = 12.0
	_earth_burst(d.position.x, 12)
	_dust(a.position)
	a.trail = false
	await _stay_hurt(d, 20, {"lean": 32, "crouch": 8})
	await wait(6)
	await _crit_end(a, d)


## Akuso close critical: six more arms open behind him and each takes a weapon off his back.
## They go in one at a time, and then all of them together.
func anim_many_hands(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _run_to(a, d.position.x - dir * (_reach(a, d) - 14.0), 8.0)
	var pose := {"tools": 0, "arms": 0.0, "lean": 0, "crouch": 3, "stance": 12, "arm": 6, "sword": -70, "arm2": 120}
	sfx("dark", 1.1, 2.0)
	for i in 9:
		pose["arms"] = sin((i + 1) / 9.0 * PI * 0.5)
		a.set_pose("ready", pose)
		await wait(1)
	_ring_fx(a.position + Vector2(0, -28), 14.0)
	a.glint = 1.0
	await wait(13)
	for k in 6:
		pose["strike"] = [2, 5, 3, 1, 4, 0][k]
		pose["lean"] = 14 + (k % 2) * 6
		a.set_pose("ready", pose)
		_light_hit(a, d)
		sfx("swing", 0.9 + k * 0.07)
		d.reacting = true
		d.set_pose("hurt", {"lean": -16 if k % 2 == 0 else 8})
		await wait(4)
	pose["strike"] = -1
	pose["lean"] = -14
	pose["arm"] = -90
	pose["sword"] = -120
	a.set_pose("ready", pose)
	a.glint = 1.0
	await wait(11)
	for i in 3:
		pose["swing"] = (i + 1) / 3.0
		pose["lean"] = lerpf(-14.0, 32.0, (i + 1) / 3.0)
		pose["arm"] = lerpf(-90.0, 24.0, (i + 1) / 3.0)
		pose["sword"] = lerpf(-120.0, 22.0, (i + 1) / 3.0)
		a.set_pose("slash", pose)
		await wait(1)
	impact(a, d, true)
	sfx("boom", 0.9, 3.0)
	shake = 12.0
	for i in 4:
		_hanging_cut(_mid(d), dir * (-40.0 + i * 32.0), 62.0, Color(1.0, 0.6, 0.45))["fade"] = 2.6
	_burst(_mid(d), 20, Color(1.0, 0.7, 0.4), Color.WHITE, 170.0)
	await wait(2)
	await _skid(d, dir * (12.0 if _hefty(d) else 34.0), 15, {"lean": -34})
	for i in 8:
		pose["arms"] = 1.0 - (i + 1) / 8.0
		a.set_pose("slash", pose)
		await wait(1)
	a.set_pose("ready")
	await _crit_end(a, d)


# ---- the halberdier ----

## Halberdier far critical: he runs with the axe dragging behind him, ploughing sparks out of
## the ground; up it comes, and the foe with it; and down it comes.
func anim_dragged_edge(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var big := _hefty(d)
	await _crit_charge(a)
	var drag := {"arm": 128, "sword": 156, "lean": 34}
	a.set_pose("crouch_low", drag)
	sfx("click", 0.6, 4.0)
	await wait(8)
	var stop := d.position.x - dir * (_reach(a, d) - 8.0)
	var k := 0
	while absf(stop - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, stop, 5.0)
		a.set_pose("run" if (k / 3) % 2 == 0 else "run2", drag)
		var tip := Vector2(a.position.x - dir * 30.0, GROUND)
		for i in 3:
			fx.append({"type": "spark", "p": tip, "v": Vector2(-dir * rng.randf_range(10, 90), -rng.randf_range(30, 130)), "col": Color(1.0, 0.8, 0.35) if i < 2 else Color(1, 1, 0.85), "life": 1.0, "age": 0.0})
		if k % 4 == 0:
			_earth_burst(tip.x, 3)
			sfx("swing", 1.6, -8.0)
		k += 1
		await wait(1)
	a.trail = true
	a.set_pose("slash_up", {"lean": -10, "crouch": 1, "stance": 12})
	_arc(a, 110, -80, 36, Color(1.0, 0.9, 0.6))
	_light_hit(a, d)
	sfx("swing", 0.8, 3.0)
	shake = 5.0
	_earth_burst(d.position.x - dir * 8.0, 8)
	# up they go, or up on their hind legs at least
	var high := 7.0 if big else 34.0
	for i in 20:
		var f := (i + 1) / 20.0
		d.reacting = true
		d.position.y = GROUND - sin(f * PI) * high
		d.set_pose("hurt", {"lean": -24})
		if i == 6:
			a.set_pose("windup", {"lean": -14})
		if i == 11:
			a.glint = 1.0
		await wait(1)
	d.position.y = GROUND
	a.set_pose("slash", {"lean": 34, "crouch": 7, "stance": 15})
	_arc(a, -120, 65, 36, Color(1.0, 1.0, 0.85))
	impact(a, d, true)
	sfx("boom", 1.0, 2.0)
	shake = 11.0
	_earth_burst(d.position.x, 12)
	a.trail = false
	await _stay_hurt(d, 18, {"lean": 34, "crouch": 8})
	await wait(8)
	await _crit_end(a, d)


## Halberdier close critical: the spike to stop them, the hook to bring them back, and the
## axe, which is what the other two were for.
func anim_all_three_ends(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var big := _hefty(d)
	await _crit_charge(a)
	await _run_to(a, d.position.x - dir * (_reach(a, d) - 2.0), 7.0)
	# the spike
	a.set_pose("thrust_wind")
	await wait(4)
	a.set_pose("thrust")
	_light_hit(a, d)
	_streak_fx(a.position + Vector2(dir * 30, -20), 40.0)
	d.reacting = true
	d.set_pose("hurt", {"lean": -20})
	await wait(11)
	# over the shoulder, and the hook behind the knee
	a.set_pose("ready", {"arm": -20, "sword": -20, "lean": 14, "flip": true})
	await wait(5)
	a.set_pose("slash", {"flip": true, "arm": 30, "sword": 16, "lean": 28})
	_light_hit(a, d)
	sfx("click", 0.7, 5.0)
	await wait(6)
	sfx("swing", 0.7, 3.0)
	var x0 := d.position.x
	for i in 8:
		var f := (i + 1) / 8.0
		a.set_pose("ready", {"flip": true, "arm": 30.0 + 90.0 * f, "sword": 14, "lean": 28.0 - 42.0 * f, "stance": 13})
		d.position.x = x0 - dir * (4.0 if big else 15.0) * f
		d.set_pose("hurt", {"lean": 30.0 * f, "crouch": 7.0 * f})
		await wait(1)
	_dust(d.position)
	# a step back to make the room, and the axe
	a.set_pose("windup", {"lean": -12, "stance": 12})
	x0 = a.position.x
	var x1 := clampf(d.position.x - dir * (_reach(a, d) - 8.0), 14.0, W - 14.0)
	for i in 6:
		a.position.x = lerpf(x0, x1, (i + 1) / 6.0)
		await wait(1)
	a.glint = 1.0
	await wait(11)
	a.trail = true
	a.set_pose("slash", {"lean": 36, "crouch": 7, "stance": 16})
	_arc(a, -130, 65, 36, Color(1.0, 1.0, 0.85))
	impact(a, d, true)
	sfx("boom", 0.9, 3.0)
	shake = 12.0
	_earth_burst(d.position.x, 12)
	var cut := _hanging_cut(_mid(d), 90.0, 70.0, Color(1.0, 1.0, 0.85))
	cut["fade"] = 3.0
	await wait(2)
	a.trail = false
	await _stay_hurt(d, 18, {"lean": 40, "crouch": 9})
	await wait(8)
	await _crit_end(a, d)


# ---- the Swiss guard ----

## Swiss guard far critical: the partisan comes down level and he starts walking, and then
## running, and he does not stop when he gets there.
func anim_push_of_pike(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("charge", {"arm": 70, "sword": -1, "lean": 24})
	sfx("click", 0.8, 5.0)
	a.glint = 1.0
	await wait(11)
	a.trail = true
	sfx("whoosh", 0.8, 5.0)
	var stop := d.position.x - dir * (_reach(a, d) - 4.0)
	var level := {"arm": 70, "sword": -1, "lean": 36, "hair": 6}
	var k := 0
	while absf(stop - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, stop, minf(10.0, 3.0 + k))
		a.set_pose("run" if (k / 2) % 2 == 0 else "run2", level)
		k += 1
		await wait(1)
	_light_hit(a, d)
	sfx("thud", 0.8, 3.0)
	shake = 5.0
	level["lean"] = 42
	level["crouch"] = 6
	await _drive(a, d, dir * (30.0 if _hefty(d) else 58.0), 26, "charge", level, -26.0)
	# and the last yard of it
	a.set_pose("thrust_wind", {"lean": 4, "stance": 13, "crouch": 5})
	a.glint = 1.0
	await wait(7)
	a.set_pose("thrust", {"lean": 36, "stance": 17, "crouch": 6})
	impact(a, d, true)
	sfx("boom", 1.1, 2.0)
	shake = 11.0
	_streak_fx(_mid(d), 90.0)
	_burst(_mid(d), 18, Color(1.0, 0.85, 0.35), Color.WHITE, 160.0)
	await wait(2)
	a.trail = false
	await _skid(d, dir * (10.0 if _hefty(d) else 26.0), 14, {"lean": -38})
	await wait(12)
	await _crit_end(a, d)


## A broad band of one colour left in the air by a sweep, round p: from angle "a0" by "sweep"
## radians, of which "k" 0..1 has been drawn, at radius "r".
func _draw_colourband(L: CanvasItem, e: Dictionary) -> void:
	var c: Color = e["col"]
	var a: float = e["life"]
	var sw: float = e["sweep"] * maxf(0.02, e["k"])
	var wide: float = e.get("wide", 7.0)
	L.draw_arc(e["p"], e["r"], e["a0"], float(e["a0"]) + sw, 32, Color(0.07, 0.04, 0.1, a), wide + 2.0)
	L.draw_arc(e["p"], e["r"], e["a0"], float(e["a0"]) + sw, 32, Color(c.r, c.g, c.b, a), wide)
	L.draw_arc(e["p"], float(e["r"]) + 2.0, e["a0"], float(e["a0"]) + sw, 32, Color(1, 1, 1, 0.4 * a), 1.0)


## Swiss guard close critical: three sweeps of the partisan, and each leaves its colour in the
## air: the blue, the gold and the red. Then straight through the middle of them.
func anim_three_colours(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _run_to(a, d.position.x - dir * (_reach(a, d) - 4.0), 8.0)
	var at := a.position + Vector2(dir * 4.0, -24.0)
	var bands: Array = []
	var cols := [Color(0.2, 0.34, 0.8), Color(0.97, 0.76, 0.2), Color(0.86, 0.2, 0.18)]
	for k in 3:
		var down := k % 2 == 0
		a.set_pose("windup" if down else "lowwind")
		await wait(5)
		var u := deg_to_rad(-120.0 if down else 62.0)
		var sweep := deg_to_rad(182.0) * (1.0 if down else -1.0)
		if dir < 0:
			u = PI - u
			sweep = -sweep
		var e := _custom_back(_draw_colourband, at, {"r": 44.0 - k * 9.0, "a0": u, "sweep": sweep, "k": 0.0, "col": cols[k]})
		bands.append(e)
		sfx("swing", 0.9 + k * 0.15, 3.0)
		for i in 5:
			e["k"] = (i + 1) / 5.0
			if i == 1:
				a.set_pose("slash" if down else "slash_up")
			if i == 3:
				_light_hit(a, d)
				d.reacting = true
				d.set_pose("hurt", {"lean": -16 if down else 14})
			await wait(1)
		await wait(4)
	a.set_pose("thrust_wind", {"lean": -12, "crouch": 5, "stance": 12})
	a.glint = 1.0
	await wait(15)
	a.trail = true
	a.position.x += dir * 5.0
	a.set_pose("thrust", {"lean": 32, "stance": 17})
	impact(a, d, true)
	sfx("boom", 1.2, 2.0)
	shake = 10.0
	for k in 3:
		bands[k]["wide"] = 9.0
		bands[k]["fade"] = 2.2
		_burst(_mid(d), 9, cols[k], cols[k].lightened(0.4), 180.0)
	_streak_fx(_mid(d), 90.0)
	await wait(2)
	a.trail = false
	await _skid(d, dir * (12.0 if _hefty(d) else 34.0), 15, {"lean": -34})
	await wait(12)
	await _crit_end(a, d)


# ---- the Templar ----

## A horse and rider made of white light, at full gallop towards "dir", their feet at "p".
## The rider sits forward; there is room behind him for one more.
func _draw_ghostrider(L: CanvasItem, e: Dictionary) -> void:
	var a: float = e["life"] * float(e["a"])
	var t: float = e["age"] * 17.0
	L.draw_set_transform(e["p"] + Vector2(0, -absf(sin(t * 0.5)) * 3.0), 0.0, Vector2(float(e["dir"]), 1))
	for o: float in [1.6, 0.0]:
		var c := Color(0.35, 0.5, 0.85, 0.55 * a) if o > 0.0 else Color(0.9, 0.95, 1.0, 0.92 * a)
		var far := Color(0.35, 0.5, 0.85, 0.55 * a) if o > 0.0 else Color(0.66, 0.76, 0.94, 0.92 * a)
		for i in 4:
			var front := i % 2 == 1
			var root := Vector2(12.0 if front else -13.0, -17.0)
			var s := sin(t + (0.0 if front else 2.4) + (0.7 if i > 1 else 0.0))
			var knee := root + Vector2(s * 7.0 + (3.0 if front else -1.0), 8.0)
			var hoof := knee + Vector2(s * 5.0 - 3.0, 8.0 - maxf(0.0, -s) * 4.0)
			var q := far if i > 1 else c
			L.draw_line(root, knee, q, 4.0 + o)
			L.draw_line(knee, hoof, q, 2.6 + o)
		# the trunk, neck and head as one shape
		var pts := PackedVector2Array([Vector2(-17 - o, -26 - o), Vector2(-6, -24 - o), Vector2(8, -26 - o), Vector2(17, -38 - o), Vector2(21, -41 - o), Vector2(30 + o, -33), Vector2(28 + o, -30 + o), Vector2(21, -31 + o), Vector2(17 + o, -22), Vector2(14 + o, -15 + o), Vector2(-2, -13 + o), Vector2(-15 - o, -14 + o), Vector2(-19 - o, -20)])
		L.draw_colored_polygon(pts, c)
		var w := sin(t * 0.7) * 2.0
		L.draw_polyline(PackedVector2Array([Vector2(-17, -24), Vector2(-24, -25 + w), Vector2(-31, -20 + w * 1.5)]), c, 4.0 + o)
		L.draw_polyline(PackedVector2Array([Vector2(18, -39), Vector2(11, -36 + w * 0.4), Vector2(6, -29 + w * 0.4)]), c, 3.4 + o)
		# the brother: helm, body, shield arm and a lance
		L.draw_line(Vector2(6, -27), Vector2(7, -39), c, 7.0 + o)
		L.draw_rect(Rect2(3.6 - o * 0.5, -50 - o * 0.5, 8 + o, 10 + o), c)
		L.draw_line(Vector2(6, -28), Vector2(9, -19), c, 4.0 + o)
		L.draw_line(Vector2(-2, -34), Vector2(48, -31), c, 1.6 + o)
	L.draw_line(Vector2(7, -46), Vector2(12, -46), Color(0.2, 0.3, 0.6, a), 1.6)
	L.draw_line(Vector2(6, -38), Vector2(6, -29), Color(0.9, 0.25, 0.3, a), 1.8)
	L.draw_line(Vector2(3, -35), Vector2(9, -35), Color(0.9, 0.25, 0.3, a), 1.8)
	L.draw_circle(Vector2(24, -36), 0.9, Color(0.2, 0.3, 0.6, a))
	L.draw_set_transform(Vector2.ZERO)


## Templar far critical: a brother he buried comes by at the gallop, and there has always
## been room on that horse for two. The horse goes over the foe; he comes off it sword first.
func anim_brothers_in_arms(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var x := a.position.x - dir * 100.0
	var h := _custom_back(_draw_ghostrider, Vector2(x, GROUND), {"dir": dir, "a": 0.0})
	sfx("shine", 0.7, 2.0)
	sfx("whoosh", 0.6, 4.0)
	a.set_pose("ready", {"arm": -40, "sword": -84, "arm2": 150, "lean": 6})
	var n := 0
	while (a.position.x - x) * dir > 6.0:
		x += dir * 7.0
		h["p"] = Vector2(x, GROUND)
		h["a"] = minf(1.0, float(h["a"]) + 0.12)
		if n % 4 == 0:
			sfx("thud", 1.4, -4.0)
		n += 1
		await wait(1)
	# up behind him
	a.trail = true
	var ride := {"lean": 12, "crouch": 4, "stance": 7, "arm": -70, "sword": -96, "arm2": 20, "hair": 5}
	var up := 0.0
	var stop := d.position.x - dir * (44.0 + d.front_pad)
	var seat := a.position.x - x
	while (stop - x) * dir > 0.0:
		x += dir * 6.0
		up = minf(1.0, up + 0.2)
		seat = lerpf(seat, -dir * 6.0, 0.3)
		h["p"] = Vector2(x, GROUND)
		a.position = Vector2(x + seat, GROUND - 21.0 * up - absf(sin(h["age"] * 8.5)) * 3.0)
		a.set_pose("jump", ride)
		if n % 4 == 0:
			_dust(Vector2(x, GROUND))
			sfx("thud", 1.4, -2.0)
		n += 1
		await wait(1)
	# he goes up; they go on
	h["v"] = Vector2(dir * 380.0, 0)
	h["fade"] = 1.5
	var s := a.position
	var x1 := d.position.x - dir * (_reach(a, d) - 6.0)
	for i in 17:
		var f := (i + 1) / 17.0
		a.position = Vector2(lerpf(s.x, x1, f), lerpf(s.y, GROUND, f * f) - sin(f * PI) * 34.0)
		a.set_pose("jump", {"arm": -100, "sword": -110, "arm2": 10, "kick": 0.3})
		if i == 3:
			_light_hit(a, d)
			sfx("boom", 1.3)
			shake = 6.0
			d.reacting = true
			d.set_pose("hurt", {"lean": -26})
			_burst(_mid(d), 14, Color(0.7, 0.85, 1.0), Color.WHITE)
		if i == 9:
			a.glint = 1.0
		await wait(1)
	a.position = Vector2(x1, GROUND)
	a.set_pose("slash", {"lean": 32, "crouch": 7, "stance": 14})
	_arc(a, -120, 75, 30, Color(0.9, 0.95, 1.0))
	impact(a, d, true)
	sfx("boom", 1.0, 2.0)
	shake = 11.0
	_dust(a.position)
	_burst(_mid(d), 16, Color(1.0, 0.5, 0.5), Color.WHITE, 170.0)
	a.trail = false
	await _stay_hurt(d, 20, {"lean": 30, "crouch": 7})
	await wait(8)
	await _crit_end(a, d)


## A cross with splayed ends, in red with a white-hot edge, "r" its half height; "up" and
## "across" (0..1) are how much of the upright and of the arms has been cut.
func _draw_redcross(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var r: float = e["r"]
	var a: float = e["life"]
	for o: float in [2.0, 0.0]:
		var c := Color(1.0, 0.95, 0.8, 0.9 * a) if o > 0.0 else Color(0.85, 0.1, 0.16, a)
		if e["up"] > 0.02:
			var y1 := p.y - r + 2.0 * r * float(e["up"])
			L.draw_colored_polygon(PackedVector2Array([Vector2(p.x - r * 0.34 - o, p.y - r - o), Vector2(p.x + r * 0.34 + o, p.y - r - o), Vector2(p.x + r * 0.13 + o, p.y), Vector2(p.x + r * lerpf(0.13, 0.34, e["up"]) + o, maxf(p.y + 0.5, y1) + o), Vector2(p.x - r * lerpf(0.13, 0.34, e["up"]) - o, maxf(p.y + 0.5, y1) + o), Vector2(p.x - r * 0.13 - o, p.y)]), c)
		if e["across"] > 0.02:
			var q: float = r * 0.86 * e["across"]
			L.draw_colored_polygon(PackedVector2Array([Vector2(p.x - q - o, p.y - r * 0.34 - o), Vector2(p.x, p.y - r * 0.13 - o), Vector2(p.x + q + o, p.y - r * 0.34 - o), Vector2(p.x + q + o, p.y + r * 0.34 + o), Vector2(p.x, p.y + r * 0.13 + o), Vector2(p.x - q - o, p.y + r * 0.34 + o)]), c)


## Templar close critical: the shield, twice; one cut down and one across, and they stay
## there, red, the shape he wears; and he puts the sword through the middle of it.
func anim_sign_of_the_cross(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _run_to(a, d.position.x - dir * (_reach(a, d) - 6.0), 8.0)
	d.reacting = true
	for k in 2:
		a.set_pose("ready", {"arm2": 60, "lean": -4})
		await wait(4)
		a.set_pose("thrust", {"arm": 150, "sword": -60, "arm2": -10 + k * 10, "lean": 26})
		_light_hit(a, d)
		sfx("thud", 1.0 + k * 0.15, 4.0)
		shake = 3.0
		d.set_pose("hurt", {"lean": -16 - k * 8})
		await wait(6)
	var m := d.position + Vector2(-dir * 2.0, -24.0 - _tall(d) * 0.6)
	var x := _custom(_draw_redcross, m, {"r": 25.0, "up": 0.0, "across": 0.0})
	a.set_pose("windup", {"arm": -94, "sword": -96})
	await wait(5)
	a.set_pose("slash")
	_light_hit(a, d)
	sfx("swing", 0.8, 3.0)
	for i in 4:
		x["up"] = (i + 1) / 4.0
		await wait(1)
	await wait(5)
	a.set_pose("thrust_wind", {"arm": -170, "sword": -160, "arm2": 0})
	await wait(5)
	a.set_pose("thrust", {"arm": -4, "sword": 4})
	_light_hit(a, d)
	sfx("swing", 1.0, 3.0)
	for i in 4:
		x["across"] = (i + 1) / 4.0
		await wait(1)
	a.set_pose("thrust_wind", {"lean": -12, "crouch": 4, "stance": 12})
	a.glint = 1.0
	sfx("shine", 0.8, 2.0)
	await wait(17)
	a.trail = true
	a.position.x += dir * 5.0
	a.set_pose("thrust", {"lean": 32, "stance": 16})
	impact(a, d, true)
	sfx("boom", 1.0, 3.0)
	shake = 11.0
	_burst(m, 26, Color(1.0, 0.25, 0.3), Color(1.0, 0.95, 0.8), 200.0)
	_streak_fx(m, 90.0)
	x["fade"] = 2.6
	for i in 6:
		x["r"] += 2.5
		await wait(1)
	a.trail = false
	await _skid(d, dir * (12.0 if _hefty(d) else 34.0), 14, {"lean": -34})
	await wait(12)
	await _crit_end(a, d)


# ---- the secutor ----

## Secutor far critical: he hits them with the shield, and they go back, and he is there
## already. And again. There is only so much room.
func anim_the_chaser(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var big := _hefty(d)
	await _crit_charge(a)
	a.trail = true
	var wall := {"bash": true, "arm2": 4, "arm": 150, "sword": 4, "lean": 30, "crouch": 5}
	var gap := _reach(a, d) - 9.0
	for k in 3:
		sfx("whoosh", 0.9 + k * 0.15, 3.0)
		await _run_to(a, d.position.x - dir * gap, 9.0 + k, wall)
		a.set_pose("charge", wall.merged({"lean": 38, "stance": 15}, true))
		_light_hit(a, d)
		sfx("thud", 0.8 + k * 0.12, 4.0)
		shake = 4.0 + k
		if k == 2:
			_ring_fx(_mid(d))
		await wait(2)
		await _skid(d, dir * (6.0 if big else 14.0), 9, {"lean": -22 - k * 4})
		d.reacting = true
	await _run_to(a, d.position.x - dir * gap, 10.0, wall)
	# one breath, behind it
	a.set_pose("ready", {"bash": true, "arm2": 0, "arm": 162, "sword": -2, "crouch": 7, "stance": 13, "lean": 14})
	a.glint = 1.0
	await wait(12)
	a.position.x = d.position.x - dir * (gap + 7.0)
	a.set_pose("thrust", {"arm": -6, "sword": -14, "arm2": 130, "lean": 34, "crouch": 6, "stance": 16})
	impact(a, d, true)
	sfx("boom", 1.2, 2.0)
	shake = 10.0
	_streak_fx(_mid(d), 80.0)
	_burst(_mid(d), 18, Color(1.0, 0.75, 0.4), Color.WHITE, 160.0)
	a.trail = false
	await _stay_hurt(d, 20, {"lean": 26, "crouch": 5})
	await wait(8)
	await _crit_end(a, d)


## The hand of whoever is paying for the games, up in the box: a fist out of a purple sleeve.
## "turn" 0..1 takes the thumb from level to straight down; it points towards "dir" first.
func _draw_verdict(L: CanvasItem, e: Dictionary) -> void:
	var a: float = e["life"] * float(e["a"])
	var ink := Color(0.07, 0.04, 0.1, a)
	var skin := Color(0.88, 0.66, 0.48, a)
	var dark := Color(0.62, 0.4, 0.28, a)
	L.draw_set_transform(e["p"], 0.0, Vector2(float(e["dir"]), 1))
	for o: float in [1.5, 0.0]:
		# the sleeve, falling away behind the wrist
		L.draw_colored_polygon(PackedVector2Array([Vector2(-58 - o, -13 - o), Vector2(-25 + o, -9 - o), Vector2(-25 + o, 9 + o), Vector2(-46, 24 + o), Vector2(-62 - o, 20 + o)]), ink if o > 0.0 else Color(0.45, 0.14, 0.5, a))
		L.draw_line(Vector2(-27, 0), Vector2(-10, 0), ink if o > 0.0 else skin, 13.0 + o * 2.0)
		# the thumb
		var v := Vector2.from_angle(float(e["turn"]) * PI * 0.5)
		var root := Vector2(-3, 1)
		L.draw_line(root, root + v * (25.0 + o), ink if o > 0.0 else skin, 7.0 + o * 2.0)
		L.draw_circle(root + v * 25.0, 3.5 + o, ink if o > 0.0 else skin)
		# the fist
		L.draw_colored_polygon(PackedVector2Array([Vector2(-13 - o, -10 - o), Vector2(6, -12 - o), Vector2(12 + o, -8), Vector2(12 + o, 7), Vector2(7, 11 + o), Vector2(-12 - o, 9 + o)]), ink if o > 0.0 else skin)
	for i in 3:
		L.draw_line(Vector2(0, -6 + i * 5.0), Vector2(11, -5.6 + i * 5.0), dark, 1.2)
	L.draw_line(Vector2(0, -9), Vector2(-1, 8), dark, 1.2)
	L.draw_line(Vector2(-29, -9), Vector2(-29, 10), Color(0.95, 0.76, 0.3, a), 3.0)
	L.draw_circle(Vector2(5, -8.4), 1.8, Color(0.95, 0.76, 0.3, a))
	L.draw_set_transform(Vector2.ZERO)


## Secutor close critical: the shield, the sword, the shield, and the foe is on their knees.
## He looks up at the box, because you have to. The thumb goes down.
func anim_thumbs_down(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var big := _hefty(d)
	await _crit_charge(a)
	await _run_to(a, d.position.x - dir * (_reach(a, d) - 6.0), 8.0)
	d.reacting = true
	a.set_pose("charge", {"bash": true, "arm2": 0, "arm": 150, "sword": 0, "lean": 32})
	_light_hit(a, d)
	sfx("thud", 0.9, 4.0)
	d.set_pose("hurt", {"lean": -22})
	await wait(8)
	a.set_pose("thrust", {"arm": 20, "sword": 12})
	_light_hit(a, d)
	sfx("swing", 1.1)
	d.set_pose("hurt", {"lean": 20, "crouch": 3})
	await wait(8)
	a.set_pose("slash", {"bash": true, "arm2": 24, "arm": 150, "sword": -90, "lean": 26})
	_light_hit(a, d)
	sfx("thud", 0.7, 4.0)
	var low := {"lean": 30, "crouch": 4 if big else 9}
	d.set_pose("hurt", low)
	await wait(5)
	var hand := _custom_back(_draw_verdict, Vector2(clampf((a.position.x + d.position.x) * 0.5, 66.0, W - 66.0), 58.0), {"a": 0.0, "turn": 0.0, "dir": dir})
	a.set_pose("windup", {"arm": -78, "sword": 70, "lean": -10, "arm2": 60, "nod": -14, "stance": 9})
	for i in 6:
		hand["a"] = (i + 1) / 6.0
		await wait(1)
	await wait(9)
	for i in 6:
		hand["turn"] = pow((i + 1) / 6.0, 2.0)
		await wait(1)
	sfx("boom", 0.6, 1.0)
	shake = 3.0
	a.glint = 1.0
	await wait(13)
	a.trail = true
	a.set_pose("slash", {"arm": 34, "sword": 58, "lean": 40, "crouch": 7, "stance": 14, "arm2": 150})
	impact(a, d, true)
	sfx("boom", 0.9, 3.0)
	shake = 12.0
	_dust(d.position)
	_burst(d.position + Vector2(0, -16), 18, Color(1.0, 0.7, 0.35), Color.WHITE, 150.0)
	hand["fade"] = 3.0
	low["lean"] = 42
	a.trail = false
	await _stay_hurt(d, 20, low)
	await wait(8)
	await _crit_end(a, d)


# ---- the retiarius ----

## His net in the air: a disc of mesh with lead round the edge, "k" 0..1 open, turned by
## "rot" and lying at a slant.
func _draw_castnet(L: CanvasItem, e: Dictionary) -> void:
	var a: float = e["life"]
	var r: float = lerpf(5.0, 25.0, e.get("k", 0.7))
	var rot: float = e["rot"]
	L.draw_set_transform(e["p"], 0.0, Vector2(0.72, 1.0))
	var rim := PackedVector2Array()
	for i in 17:
		var ang := i / 16.0 * TAU + rot
		rim.append(Vector2.from_angle(ang) * r * (1.0 + 0.07 * sin(ang * 5.0 + rot)))
	L.draw_colored_polygon(rim.slice(0, 16), Color(0.45, 0.4, 0.28, 0.35 * a))
	for q: float in [0.36, 0.68, 1.0]:
		var ring := PackedVector2Array()
		for v in rim:
			ring.append(v * q)
		L.draw_polyline(ring, Color(0.85, 0.78, 0.6, a), 1.2)
	for i in 8:
		L.draw_line(Vector2.ZERO, rim[i * 2], Color(0.85, 0.78, 0.6, a), 1.2)
		L.draw_circle(rim[i * 2], 2.4, Color(0.07, 0.04, 0.1, a))
		L.draw_circle(rim[i * 2], 1.5, Color(0.5, 0.54, 0.64, a))
	L.draw_set_transform(Vector2.ZERO)


## The net over somebody, and the cord from it back to the trident or the hand: "who" is
## under it, "cord" is where the cord ends, "bag" 0..1 how far it has drawn shut below them.
func _draw_netted(L: CanvasItem, e: Dictionary) -> void:
	var d: Fighter = e["who"]
	var a: float = e["life"]
	var tall := 42.0 + _tall(d) * 0.9
	var half := 14.0 + _tall(d) * 1.3
	var o := d.position + Vector2(0, 1)
	var shut: float = e["bag"]
	var cord := Color(0.85, 0.78, 0.6, a)
	var pts := PackedVector2Array()
	for i in 13:
		var ang := PI + i / 12.0 * PI
		pts.append(o + Vector2(cos(ang) * half * 0.9, -tall * 0.62 + sin(ang) * tall * 0.38))
	var foot := PackedVector2Array()
	for i in 7:
		var f := i / 6.0
		foot.append(o + Vector2(lerpf(half * 1.15, -half * 1.15, f) * lerpf(1.0, 0.45, shut), sin(f * PI * 3.0) * 1.2 + 3.0 * shut))
	L.draw_line(pts[6], e["cord"], Color(0.07, 0.04, 0.1, a), 2.6)
	L.draw_line(pts[6], e["cord"], cord, 1.2)
	var all := pts.duplicate()
	all.append_array(foot)
	if not Geometry2D.triangulate_polygon(all).is_empty():
		L.draw_colored_polygon(all, Color(0.45, 0.4, 0.28, 0.3 * a))
	all.append(pts[0])
	L.draw_polyline(all, cord, 1.4)
	for i in 5:
		L.draw_line(pts[6].lerp(pts[2 + i * 2], 0.3), foot[5 - i], cord, 1.0)
	for j in 4:
		var y := -tall * (0.76 - j * 0.2)
		var w := half * (0.86 + j * 0.05)
		L.draw_polyline(PackedVector2Array([o + Vector2(-w, y), o + Vector2(0, y + 3), o + Vector2(w, y)]), cord, 1.0)
	for v in foot:
		L.draw_circle(v, 1.6, Color(0.5, 0.54, 0.64, a))


## Retiarius at range: the net goes out on its cord and comes back.
func _net_toss(a: Fighter, d: Fighter, outcome: String) -> void:
	await _there_and_back(a, d, outcome, _draw_castnet, {"nonet": true, "arm": 80, "sword": -60, "arm2": 4, "lean": 20}, 14.0)


## The net thrown from his rear hand onto d, over n frames; gives back the net that is on them.
func _net_over(a: Fighter, d: Fighter, n: int) -> Dictionary:
	var dir := a.facing
	a.set_pose("ready", {"nonet": true, "arm": 100, "sword": -30, "arm2": 0, "lean": 26, "stance": 13})
	sfx("throw", 0.8, 3.0)
	var p0 := a.position + Vector2(dir * 10, -34)
	var e := _custom(_draw_castnet, p0, {"rot": 0.0, "k": 0.1})
	for i in n:
		var f := (i + 1.0) / n
		e["p"] = p0.lerp(d.position + Vector2(0, -26.0 - _tall(d) * 0.6), f) + Vector2(0, -sin(f * PI) * 22.0)
		e["k"] = minf(1.0, f * 1.4)
		e["rot"] += dir * 0.22
		await wait(1)
	e["life"] = 0.0
	_light_hit(a, d)
	sfx("thud", 1.3, 2.0)
	d.reacting = true
	d.set_pose("hurt", {"lean": 8, "crouch": 3})
	return _custom(_draw_netted, d.position, {"who": d, "cord": a.position + Vector2(dir * 8, -24), "bag": 0.0})


## Retiarius far critical: three turns round his head and the net is away, and open, and
## down. He hauls them in on the cord to where the trident is.
func anim_cast_the_net(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var over := _custom(_draw_castnet, a.position + Vector2(0, -56), {"rot": 0.0, "k": 0.1})
	for i in 14:
		var ang := i * 0.9
		over["p"] = a.position + Vector2(cos(ang) * 15.0, -56.0 + sin(ang) * 4.0)
		over["k"] = 0.1 + i * 0.02
		over["rot"] += 0.4
		a.set_pose("ready", {"nonet": true, "arm": 90, "sword": -50, "arm2": -90.0 + sin(ang) * 20.0, "lean": -4})
		if i % 5 == 0:
			sfx("swing", 0.8 + i * 0.03, -2.0)
		await wait(1)
	over["life"] = 0.0
	var net: Dictionary = await _net_over(a, d, 11)
	await wait(4)
	# hand over hand; and whoever is the lighter does the moving
	var gap := _reach(a, d) - 6.0
	var far := absf(d.position.x - a.position.x)
	var mover := a if _hefty(d) else d
	for k in 2:
		var x0 := mover.position.x
		var x1 := x0 + (dir if mover == a else -dir) * maxf(0.0, far - gap) * 0.5
		sfx("swing", 0.7, 1.0)
		for i in 8:
			var f := sin((i + 1) / 8.0 * PI * 0.5)
			mover.position.x = lerpf(x0, x1, f)
			a.set_pose("ready", {"nonet": true, "arm": 90, "sword": -30, "arm2": lerpf(0.0, 150.0, f), "lean": lerpf(24.0, -14.0, f), "stance": 13})
			net["cord"] = a.position + Vector2(dir * lerpf(10.0, -6.0, f), -24)
			d.set_pose("hurt", {"lean": 14.0 + 14.0 * f, "crouch": 4})
			if i % 3 == 0:
				_dust(mover.position)
			await wait(1)
	a.set_pose("thrust_wind", {"nonet": true, "crouch": 5, "stance": 12})
	a.glint = 1.0
	await wait(9)
	a.trail = true
	a.position.x += dir * 4.0
	a.set_pose("thrust", {"nonet": true, "lean": 34, "stance": 16})
	impact(a, d, true)
	sfx("boom", 1.2, 2.0)
	shake = 10.0
	for i in 3:
		_streak_fx(_mid(d) + Vector2(0, -5 + i * 5), 80.0)
	net["fade"] = 2.4
	await wait(2)
	a.trail = false
	await _skid(d, dir * (10.0 if _hefty(d) else 26.0), 14, {"lean": -34})
	await wait(12)
	await _crit_end(a, d)


## Retiarius close critical: the net over them, the cord over the trident, and up they come
## like something off the end of a pier. He has a look at the size of them, and drops them.
func anim_catch_of_the_day(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var big := _hefty(d)
	await _crit_charge(a)
	await _run_to(a, d.position.x - dir * (_reach(a, d) - 4.0), 8.0)
	a.set_pose("slash", {"arm": 40, "sword": 26})
	_light_hit(a, d)
	d.reacting = true
	d.set_pose("hurt", {"lean": -14})
	await wait(8)
	var net: Dictionary = await _net_over(a, d, 7)
	await wait(3)
	# the trident for a rod
	var high := 8.0 if big else 27.0
	var x0 := d.position.x
	var x1 := a.position.x + dir * (_reach(a, d) - 12.0)
	var rod := {"nonet": true, "arm": 20, "sword": -20, "arm2": 60, "lean": 24, "stance": 13, "crouch": 5}
	sfx("swing", 0.6, 3.0)
	for i in 12:
		var f := sin((i + 1) / 12.0 * PI * 0.5)
		rod["lean"] = 24.0 - 38.0 * f
		rod["sword"] = -20.0 - 36.0 * f
		rod["arm"] = 20.0 - 30.0 * f
		a.set_pose("ready", rod)
		d.reacting = true
		d.position = Vector2(lerpf(x0, x1, f), GROUND - high * f)
		d.set_pose("hurt", {"lean": 12, "crouch": 5})
		net["bag"] = f
		net["cord"] = _whip_tip(a)
		await wait(1)
	# there they hang
	for i in 20:
		d.reacting = true
		d.position.x = x1 + sin(i * 0.32) * (1.0 if big else 3.5)
		d.position.y = GROUND - high + sin(i * 0.6) * 1.5
		rod["lean"] = -14.0 + sin(i * 0.6) * 1.5
		a.set_pose("ready", rod)
		net["cord"] = _whip_tip(a)
		if i == 9:
			a.glint = 1.0
		await wait(1)
	# up a bit further, and down
	for i in 6:
		d.position.y -= 1.0 if big else 3.0
		rod["sword"] -= 6.0
		a.set_pose("ready", rod)
		net["cord"] = _whip_tip(a)
		await wait(1)
	x0 = d.position.x
	x1 = clampf(x0 + dir * 8.0, 20.0, W - 20.0)
	var y0 := d.position.y
	for i in 5:
		var f := (i + 1) / 5.0
		d.position = Vector2(lerpf(x0, x1, f), lerpf(y0, GROUND, f * f))
		a.set_pose("slash", {"nonet": true, "arm": lerpf(-20.0, 34.0, f), "sword": lerpf(-90.0, 22.0, f), "lean": lerpf(-14.0, 34.0, f), "crouch": 6, "stance": 14})
		net["cord"] = _whip_tip(a)
		await wait(1)
	impact(a, d, true)
	sfx("boom", 0.8, 3.0)
	shake = 13.0
	_dust(d.position)
	_earth_burst(d.position.x, 14)
	fx.append({"type": "tremor", "p": Vector2(d.position.x, GROUND + 2.0), "r": 8.0, "col": Color(0.6, 0.9, 1.0), "life": 1.0, "age": 0.0})
	net["fade"] = 1.8
	await _stay_hurt(d, 20, {"lean": 34, "crouch": 9})
	await wait(8)
	await _crit_end(a, d)


# ---- the Pharaonic guard ----

## The scales that hearts are weighed on, all in gold, as tall as a house: "k" 0..1 has risen
## out of the ground, "tilt" 0..1 how far the pan on the "dir" side has gone down. The feather
## is in the other one.
func _draw_heartscales(L: CanvasItem, e: Dictionary) -> void:
	var a: float = e["life"]
	var p: Vector2 = e["p"] + Vector2(0, 100.0 * (1.0 - float(e["k"])))
	var dir: float = e["dir"]
	var top := p + Vector2(0, -92)
	var gold := Color(0.95, 0.76, 0.28, a)
	var hi := Color(1.0, 0.95, 0.7, a)
	var ink := Color(0.1, 0.05, 0.08, a)
	var beam := Vector2.from_angle(float(e["tilt"]) * 0.3 * dir) * 44.0
	for o: float in [2.4, 0.0]:
		var c := ink if o > 0.0 else gold
		L.draw_line(p + Vector2(0, 0.5), top, c, 4.0 + o)
		L.draw_colored_polygon(PackedVector2Array([p + Vector2(-15 - o, 1), p + Vector2(-8 - o, -7 - o), p + Vector2(8 + o, -7 - o), p + Vector2(15 + o, 1)]), c)
		L.draw_line(top - beam, top + beam, c, 3.0 + o)
		L.draw_circle(top, 4.6 + o * 0.6, c)
		for s: float in [-1.0, 1.0]:
			var q := top + beam * s
			var pan := q + Vector2(0, 34)
			L.draw_line(q, pan + Vector2(-13, 0), c, 1.0 + o * 0.6)
			L.draw_line(q, pan + Vector2(13, 0), c, 1.0 + o * 0.6)
			var bowl := PackedVector2Array()
			for i in 9:
				var t := i / 8.0 * PI
				bowl.append(pan + Vector2(cos(t) * (14.0 + o * 0.6), sin(t) * (6.0 + o * 0.6)))
			L.draw_colored_polygon(bowl, c)
			L.draw_line(pan + Vector2(-14, 0), pan + Vector2(14, 0), c if o > 0.0 else hi, 1.2 + o * 0.6)
	L.draw_line(p + Vector2(-0.8, -8), top + Vector2(-0.8, 0), hi, 1.0)
	L.draw_circle(top, 1.8, Color(0.2, 0.45, 0.85, a))
	# the feather
	var u := top - beam * dir + Vector2(0, 33)
	L.draw_colored_polygon(PackedVector2Array([u + Vector2(-2, 0), u + Vector2(-5, -9), u + Vector2(-1, -17), u + Vector2(4, -15), u + Vector2(4, -7), u]), Color(0.97, 0.97, 1.0, a))
	L.draw_line(u + Vector2(-1, 1), u + Vector2(0, -14), Color(0.35, 0.5, 0.8, a), 1.0)


## Where the heart's pan of those scales is.
func _heart_pan(e: Dictionary) -> Vector2:
	return e["p"] + Vector2(0, -58) + Vector2.from_angle(float(e["tilt"]) * 0.3 * float(e["dir"])) * 44.0 * float(e["dir"])


## A heart, beating, with a glow round it.
func _draw_heart(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var a: float = e["life"]
	var s := 1.0 + 0.16 * maxf(0.0, sin(e["age"] * 14.0))
	L.draw_circle(p, 11.0 * s, Color(1.0, 0.2, 0.25, 0.25 * a))
	for o: float in [1.4, 0.0]:
		var c := Color(0.15, 0.02, 0.06, a) if o > 0.0 else Color(0.92, 0.14, 0.22, a)
		L.draw_circle(p + Vector2(-2.6, -1.6) * s, 3.3 * s + o, c)
		L.draw_circle(p + Vector2(2.6, -1.6) * s, 3.3 * s + o, c)
		L.draw_colored_polygon(PackedVector2Array([p + Vector2(-5.8 * s - o, -0.6), p + Vector2(5.8 * s + o, -0.6), p + Vector2(0, 6.6 * s + o)]), c)
	L.draw_circle(p + Vector2(-2.6, -2.6) * s, 1.1, Color(1.0, 0.75, 0.75, a))


## Pharaonic guard far critical: the spear takes the heart out of the foe as a light, and it
## goes in the pan opposite a feather. It is the heavier. He sees to the rest.
func anim_weighing_of_the_heart(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var x := clampf((a.position.x + d.position.x) * 0.5, 64.0, W - 64.0)
	var sc := _custom_back(_draw_heartscales, Vector2(x, GROUND - 1.0), {"k": 0.0, "tilt": 0.0, "dir": dir})
	a.set_pose("thrust", {"lean": 12, "arm2": 40})
	a.glint = 1.0
	sfx("cast", 0.8)
	sfx("thud", 0.6, 1.0)
	for i in 9:
		sc["k"] = sin((i + 1) / 9.0 * PI * 0.5)
		shake = 1.5
		await wait(1)
	_light_hit(a, d)
	d.reacting = true
	d.set_pose("hurt", {"lean": -16})
	var m := _mid(d)
	var heart := _custom(_draw_heart, m, {})
	_burst(m, 10, Color(1.0, 0.3, 0.35), Color(1.0, 0.8, 0.6), 90.0)
	for i in 14:
		var f := smoothstep(0.0, 1.0, (i + 1) / 14.0)
		heart["p"] = m.lerp(_heart_pan(sc) + Vector2(0, -6), f) + Vector2(0, -sin(f * PI) * 16.0)
		d.set_pose("hurt", {"lean": -16 - i * 0.6})
		await wait(1)
	# down it goes
	for i in 9:
		sc["tilt"] = pow((i + 1) / 9.0, 2.0)
		heart["p"] = _heart_pan(sc) + Vector2(0, -6)
		await wait(1)
	sfx("boom", 0.7, 2.0)
	sfx("click", 0.5, 6.0)
	shake = 5.0
	a.set_pose("ready", {"lean": 14, "crouch": 6})
	a.glint = 1.0
	await wait(12)
	a.trail = true
	sfx("whoosh", 1.0, 4.0)
	var stop := d.position.x - dir * (_reach(a, d) - 5.0)
	while absf(stop - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, stop, 13.0)
		a.set_pose("thrust", {"lean": 32, "stance": 15, "arm": 60, "sword": -2})
		await wait(1)
	a.set_pose("thrust", {"lean": 34, "stance": 17})
	impact(a, d, true)
	sfx("boom", 1.0, 2.0)
	shake = 11.0
	_streak_fx(_mid(d), 100.0)
	_burst(heart["p"], 26, Color(1.0, 0.25, 0.3), Color(1.0, 0.85, 0.5), 170.0)
	heart["life"] = 0.0
	sc["fade"] = 1.8
	await wait(2)
	a.trail = false
	await _skid(d, dir * (10.0 if _hefty(d) else 28.0), 14, {"lean": -34})
	await wait(10)
	await _crit_end(a, d)


## An obelisk of red granite standing on "p", "h" px of it out of the ground, a gold cap on
## it. "lit" 0..1 is how far up the carving on it has begun to shine.
func _draw_obelisk(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var tall: float = e["h"]
	var a: float = e["life"]
	if tall < 4.0:
		return
	var cap := minf(9.0, tall * 0.5)
	for o: float in [1.4, 0.0]:
		var c := Color(0.1, 0.05, 0.08, a) if o > 0.0 else Color(0.74, 0.42, 0.34, a)
		L.draw_colored_polygon(PackedVector2Array([p + Vector2(-12 - o, 2), p + Vector2(-8.5 - o, -tall + cap), p + Vector2(8.5 + o, -tall + cap), p + Vector2(12 + o, 2)]), c)
		L.draw_colored_polygon(PackedVector2Array([p + Vector2(-8.5 - o, -tall + cap), p + Vector2(0, -tall - o * 1.4), p + Vector2(8.5 + o, -tall + cap)]), c if o > 0.0 else Color(1.0, 0.84, 0.36, a))
	L.draw_colored_polygon(PackedVector2Array([p + Vector2(4, 2), p + Vector2(3, -tall + cap), p + Vector2(8.5, -tall + cap), p + Vector2(12, 2)]), Color(0.55, 0.28, 0.25, a))
	var y := 4.0
	var i := 0
	while y < tall - cap - 6.0:
		var on: bool = y < tall * float(e["lit"])
		var c := Color(1.0, 0.95, 0.55, a) if on else Color(0.42, 0.18, 0.18, a)
		var q := p + Vector2(-2.5, -y - 3.0)
		match i % 4:
			0:
				L.draw_arc(q, 2.2, 0, TAU, 10, c, 1.2)
			1:
				L.draw_line(q + Vector2(-3, 1), q + Vector2(3, 1), c, 1.2)
				L.draw_line(q + Vector2(0, -2), q + Vector2(0, 2), c, 1.2)
			2:
				L.draw_polyline(PackedVector2Array([q + Vector2(-3, 1), q + Vector2(-1, -1), q + Vector2(1, 1), q + Vector2(3, -1)]), c, 1.2)
			3:
				L.draw_rect(Rect2(q + Vector2(-2, -2), Vector2(4, 4)), c)
		y += 9.0
		i += 1


## Pharaonic guard close critical: two thrusts, and the butt of the spear on the ground: an
## obelisk comes up out of it with the foe on top. He knocks again, the carving lights up
## from the bottom, and the light has only one way out.
func anim_obelisk(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var big := _hefty(d)
	await _crit_charge(a)
	await _run_to(a, d.position.x - dir * (_reach(a, d) - 4.0), 8.0)
	d.reacting = true
	for k in 2:
		a.set_pose("thrust_wind")
		await wait(3)
		a.set_pose("thrust", {"arm": 8 - k * 14, "sword": 4 - k * 12})
		_light_hit(a, d)
		sfx("swing", 1.1 + k * 0.15)
		d.set_pose("hurt", {"lean": -14 - k * 6})
		await wait(6)
	var knock := {"lean": -2, "crouch": 0, "stance": 7, "arm": 0, "sword": -88, "arm2": 60}
	a.set_pose("idle", knock.merged({"arm": -40}, true))
	await wait(7)
	a.set_pose("idle", knock.merged({"arm": 34, "crouch": 3}, true))
	sfx("boom", 0.8, 3.0)
	shake = 8.0
	_dust(a.position + Vector2(dir * 6, 0))
	var high := 22.0 if big else 58.0
	var o := _custom_back(_draw_obelisk, Vector2(d.position.x, GROUND), {"h": 0.0, "lit": 0.0})
	_earth_burst(d.position.x, 14)
	for i in 9:
		var f := sin((i + 1) / 9.0 * PI * 0.5)
		o["h"] = high * f
		d.reacting = true
		d.position.y = GROUND - high * f
		d.set_pose("hurt", {"lean": 10, "crouch": 5})
		_dust(Vector2(d.position.x, GROUND))
		await wait(1)
	await wait(4)
	a.set_pose("idle", knock.merged({"arm": -40}, true))
	await wait(6)
	a.set_pose("idle", knock.merged({"arm": 34, "crouch": 3}, true))
	sfx("thud", 0.6, 5.0)
	shake = 4.0
	for i in 12:
		o["lit"] = (i + 1) / 12.0
		if i % 4 == 0:
			sfx("shine", 0.8 + i * 0.05, -2.0)
		d.reacting = true
		await wait(1)
	var top := Vector2(d.position.x, GROUND - high)
	var beam := _custom(_draw_beamline, top, {"q": Vector2(top.x, -10.0), "w": 12.0, "col": Color(1.0, 0.85, 0.35), "fade": 2.6})
	impact(a, d, true)
	sfx("boom", 1.1, 4.0)
	shake = 12.0
	_burst(top + Vector2(0, -14), 28, Color(1.0, 0.85, 0.35), Color(1.0, 1.0, 0.85), 210.0)
	_ring_fx(top + Vector2(0, -14), 10.0)
	for i in 10:
		beam["w"] = 12.0 + sin(i * 2.0) * 4.0
		d.reacting = true
		d.position.y = GROUND - high - (4.0 if big else 10.0) * sin((i + 1) / 10.0 * PI * 0.5)
		d.set_pose("hurt", {"lean": -28})
		await wait(1)
	o["fade"] = 2.4
	var y0 := d.position.y
	for i in 9:
		var f := (i + 1) / 9.0
		d.reacting = true
		d.position.y = lerpf(y0, GROUND, f * f)
		o["h"] = high * (1.0 - f)
		d.set_pose("hurt", {"lean": -28})
		await wait(1)
	d.position.y = GROUND
	_dust(d.position)
	sfx("thud", 0.9, 2.0)
	await _stay_hurt(d, 12, {"lean": 26, "crouch": 8})
	await _crit_end(a, d)


# ---- the demigod ----

## His club, end over end ("rot").
func _draw_flyingclub(L: CanvasItem, e: Dictionary) -> void:
	var a: float = e["life"]
	L.draw_set_transform(e["p"], e["rot"], Vector2.ONE)
	for o: float in [1.4, 0.0]:
		var c := Color(0.07, 0.04, 0.1, a) if o > 0.0 else Color(0.54, 0.35, 0.19, a)
		L.draw_colored_polygon(PackedVector2Array([Vector2(-14 - o, -1.2 - o), Vector2(-2, -1.8 - o), Vector2(6, -4.2 - o), Vector2(11, -3.6 - o), Vector2(13 + o, 0), Vector2(11, 3.6 + o), Vector2(6, 4.2 + o), Vector2(-2, 1.8 + o), Vector2(-14 - o, 1.2 + o)]), c)
	L.draw_line(Vector2(-6, -0.6), Vector2(9, -1.8), Color(0.75, 0.55, 0.32, a), 1.2)
	L.draw_set_transform(Vector2.ZERO)


## Demigod at range: he throws the club, and it knows better than not to come back.
func _club_toss(a: Fighter, d: Fighter, outcome: String) -> void:
	await _there_and_back(a, d, outcome, _draw_flyingclub, {"noweapon": true}, 10.0)


## Demigod far critical: he holds the club up and his father answers. It comes down with the
## lightning still in it.
func anim_son_of_thunder(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready", {"arm": -84, "sword": -88})
	sfx("thunder", 0.7, -4.0)
	for i in 8:
		dim = lerpf(dim, 0.8, 0.3)
		await wait(1)
	for k in 3:
		_bolt_to(_whip_tip(a))
		flash = 0.6
		shake = 3.0 + k
		a.set_pose("crit_ready", {"arm": -84, "sword": -88, "charged": true, "crouch": k})
		_burst(_whip_tip(a), 6, Color(1.0, 1.0, 0.6), Color.WHITE)
		await wait(6)
	await wait(7)
	a.trail = true
	sfx("whoosh", 0.7, 5.0)
	var s := a.position
	var x1 := d.position.x - dir * (_reach(a, d) - 8.0)
	var top := Vector2(lerpf(s.x, x1, 0.8), GROUND - 62.0)
	for i in 12:
		var f := (i + 1) / 12.0
		a.position = Vector2(lerpf(s.x, top.x, f), lerpf(s.y, top.y, sin(f * PI * 0.5)))
		a.set_pose("jump", {"charged": true, "arm": -104, "sword": -124, "arm2": -110})
		if i % 3 == 0:
			var tip := _whip_tip(a)
			fx.append({"type": "zap", "a": tip, "b": tip + Vector2(rng.randf_range(-22, 22), rng.randf_range(-22, 22)), "life": 1.0, "age": 0.0})
		await wait(1)
	a.glint = 1.0
	await wait(8)
	for i in 5:
		var f := (i + 1) / 5.0
		a.position = Vector2(lerpf(top.x, x1, f), lerpf(top.y, GROUND, f * f))
		a.set_pose("windup", {"charged": true, "arm": lerpf(-104.0, -40.0, f), "sword": lerpf(-124.0, -50.0, f), "lean": 14})
		await wait(1)
	a.position = Vector2(x1, GROUND)
	a.set_pose("slash", {"charged": true, "lean": 36, "crouch": 8, "stance": 15})
	impact(a, d, true)
	for k in 3:
		_bolt_to(d.position + Vector2((k - 1) * 9.0, -4.0))
	sfx("boom", 0.7, 4.0)
	shake = 14.0
	_earth_burst(d.position.x, 14)
	_burst(_mid(d), 26, Color(1.0, 1.0, 0.55), Color(0.7, 0.9, 1.0), 210.0)
	fx.append({"type": "tremor", "p": Vector2(d.position.x, GROUND + 2.0), "r": 8.0, "col": Color(1.0, 1.0, 0.7), "life": 1.0, "age": 0.0})
	a.trail = false
	for i in 20:
		d.reacting = true
		d.set_pose("hurt", {"lean": 32.0 + (i % 3) * 2.0, "crouch": 8})
		if i in [5, 11]:
			_bolt_to(d.position + Vector2(rng.randf_range(-12, 12), -4.0))
		await wait(1)
	a.set_pose("slash", {"lean": 30, "crouch": 6})
	await wait(6)
	await _crit_end(a, d)


## Demigod close critical: the club twice, and then he puts it down, because the way to do
## this properly is over your head. He can lift anything; he has held up the sky.
func anim_thirteenth_labor(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _run_to(a, d.position.x - dir * (_reach(a, d) - 5.0), 8.0)
	d.reacting = true
	for k in 2:
		a.set_pose("windup" if k == 0 else "lowwind")
		await wait(4)
		a.set_pose("slash" if k == 0 else "slash_up")
		_arc(a, -110 if k == 0 else 80, 70 if k == 0 else -80, 27, Color(1.0, 0.95, 0.7))
		_light_hit(a, d)
		sfx("thud", 0.9 + k * 0.2, 3.0)
		d.set_pose("hurt", {"lean": 16 if k == 0 else -20, "crouch": 3})
		await wait(6)
	var club := _custom(_draw_flyingclub, a.position + Vector2(dir * 10, -30), {"rot": -1.0, "v": Vector2(-dir * 40.0, 60.0), "fade": 1.6})
	sfx("throw", 0.7)
	# in under them, and up
	var hold := {"noweapon": true, "arm": 30, "arm2": 20, "lean": 30, "crouch": 7, "stance": 11}
	a.position.x += (d.position.x - a.position.x) * 0.5
	a.set_pose("ready", hold)
	await wait(5)
	var x0 := d.position.x
	var lift := 42.0
	# a person is laid flat over his head; a big beast is long already, so it only tips back
	var turn := -14.0 if _hefty(d) else -90.0
	sfx("swing", 0.6, 3.0)
	for i in 10:
		var f := smoothstep(0.0, 1.0, (i + 1) / 10.0)
		club["rot"] += 0.2 * dir
		hold["arm"] = lerpf(30.0, -76.0, f)
		hold["arm2"] = lerpf(20.0, -104.0, f)
		hold["lean"] = lerpf(30.0, -2.0, f)
		hold["crouch"] = lerpf(7.0, 1.0, f)
		a.set_pose("ready", hold)
		d.reacting = true
		d.position = Vector2(lerpf(x0, a.position.x, f), GROUND - lift * f)
		d.set_pose("hurt", {"lean": 0, "rot": turn * f})
		await wait(1)
	shake = 3.0
	for i in 18:
		d.reacting = true
		d.position.y = GROUND - lift + sin(i * 0.9) * 1.0
		d.set_pose("hurt", {"lean": 0, "rot": turn + sin(i * 0.7) * 4.0})
		if i == 6:
			_ring_fx(a.position + Vector2(0, -30), 16.0)
		await wait(1)
	# and down; if there is no room in front of him he steps back from the edge as he throws
	var ax0 := a.position.x
	var x1 := clampf(ax0 + dir * (_reach(a, d) + 2.0), 20.0, W - 20.0)
	var ax1 := x1 - dir * (_reach(a, d) + 2.0)
	a.trail = true
	for i in 6:
		var f := (i + 1) / 6.0
		d.position = Vector2(lerpf(ax0, x1, f), lerpf(GROUND - lift, GROUND, f * f))
		d.set_pose("hurt", {"lean": 0, "rot": lerpf(turn, turn * 0.22, f)})
		a.position.x = lerpf(ax0, ax1, f)
		a.set_pose("slash", {"noweapon": true, "arm": lerpf(-76.0, 30.0, f), "arm2": lerpf(-104.0, 20.0, f), "lean": lerpf(-2.0, 38.0, f), "crouch": 6, "stance": 14})
		await wait(1)
	impact(a, d, true)
	sfx("boom", 0.7, 5.0)
	shake = 15.0
	_dust(d.position)
	_earth_burst(d.position.x, 18)
	for i in 2:
		fx.append({"type": "tremor", "p": Vector2(d.position.x, GROUND + 2.0), "r": 6.0 + i * 12.0, "col": Color(1.0, 0.9, 0.6), "life": 1.0, "age": 0.0})
	a.trail = false
	await _stay_hurt(d, 20, {"lean": 36, "crouch": 9})
	a.set_pose("ready", {"noweapon": true, "arm": 40, "arm2": 60})
	await wait(8)
	await _crit_end(a, d)


# ---- the Amazon ----

## Her crescent shield, spinning ("rot"); "flat" 0..1 lays it down on the air to be stood on.
func _draw_flyingpelta(L: CanvasItem, e: Dictionary) -> void:
	var a: float = e["life"]
	var rot: float = e["rot"]
	L.draw_set_transform(e["p"], 0.0, Vector2(1.0, lerpf(1.0, 0.32, e["flat"])))
	for o: float in [1.5, 0.0, -1.8]:
		var c := Color(0.07, 0.04, 0.1, a) if o > 0.0 else (Color(0.93, 0.74, 0.24, a) if o == 0.0 else Color(0.66, 0.19, 0.16, a))
		var pts := PackedVector2Array()
		for i in 15:
			pts.append(Vector2.from_angle(rot + deg_to_rad(-55.0 + i * 20.7)) * (10.5 + o))
		for i in 5:
			pts.append(Vector2.from_angle(rot - PI / 2.0) * 9.0 + Vector2.from_angle(rot + deg_to_rad(180.0 - i * 45.0)) * (5.4 - o))
		if not Geometry2D.triangulate_polygon(pts).is_empty():
			L.draw_colored_polygon(pts, c)
	L.draw_circle(Vector2.from_angle(rot + PI / 2.0) * 2.0, 2.6, Color(0.93, 0.74, 0.24, a))
	L.draw_set_transform(Vector2.ZERO)


## Amazon far critical: the shield goes first. It comes up off the foe's head, spinning, and
## for as long as it hangs there it is something to jump off.
func anim_springboard(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready", {"arm2": 170, "lean": -8})
	await wait(6)
	a.set_pose("slash", {"noshield": true, "arm": 130, "sword": 150, "arm2": 0, "lean": 24})
	sfx("throw", 1.0, 2.0)
	var p0 := a.position + Vector2(dir * 10, -28)
	var disc := _custom(_draw_flyingpelta, p0, {"rot": 0.0, "flat": 0.0})
	var hit := d.position + Vector2(-dir * 4.0, -34.0 - _tall(d))
	var step := Vector2(d.position.x - dir * (36.0 + d.front_pad), GROUND - 40.0 - _tall(d) * 0.5)
	for i in 11:
		disc["p"] = p0.lerp(hit, (i + 1) / 11.0)
		disc["rot"] += dir * 0.6
		if i > 4:
			a.position.x = move_toward(a.position.x, step.x, 3.0)
			a.set_pose("run" if (i / 3) % 2 == 0 else "run2", {"noshield": true})
		await wait(1)
	_light_hit(a, d)
	sfx("click", 0.7, 6.0)
	d.reacting = true
	d.set_pose("hurt", {"lean": -18})
	a.trail = true
	var x0 := a.position.x
	for i in 14:
		var f := (i + 1) / 14.0
		disc["p"] = hit.lerp(step, f) + Vector2(0, -sin(f * PI) * 26.0)
		disc["rot"] += dir * 0.4
		disc["flat"] = f
		# she is up to meet it
		var g := clampf((f - 0.35) / 0.65, 0.0, 1.0)
		a.position = Vector2(lerpf(x0, step.x, f), lerpf(GROUND, step.y, sin(g * PI * 0.5)))
		if g > 0.0:
			a.set_pose("jump", {"noshield": true, "arm": 120, "sword": 150, "arm2": -20, "kick": 0.5})
		else:
			a.set_pose("run" if (i / 3) % 2 == 0 else "run2", {"noshield": true})
		await wait(1)
	# off it
	a.position = step
	a.set_pose("crouch_low", {"noshield": true, "crouch": 6, "stance": 5})
	disc["p"] = step + Vector2(0, 2)
	sfx("thud", 1.5, 3.0)
	_ring_fx(step, 6.0)
	await wait(4)
	disc["v"] = Vector2(-dir * 20.0, 130.0)
	disc["fade"] = 2.6
	sfx("whoosh", 1.0, 5.0)
	var x1 := d.position.x - dir * (_reach(a, d) - 6.0)
	var top := Vector2(d.position.x - dir * 24.0, GROUND - 92.0)
	for i in 10:
		var f := (i + 1) / 10.0
		a.position = step.lerp(top, sin(f * PI * 0.5))
		a.set_pose("jump", {"noshield": true, "rot": 360.0 * f, "arm2": -110})
		await wait(1)
	a.glint = 1.0
	await wait(5)
	for i in 6:
		var f := (i + 1) / 6.0
		a.position = Vector2(lerpf(top.x, x1, f), lerpf(top.y, GROUND, f * f))
		a.set_pose("windup", {"noshield": true, "arm": lerpf(-124.0, -50.0, f), "sword": lerpf(-136.0, -60.0, f), "arm2": -100, "lean": 14})
		await wait(1)
	a.position = Vector2(x1, GROUND)
	a.set_pose("slash", {"noshield": true, "lean": 36, "crouch": 8, "stance": 15})
	_arc(a, -130, 75, 32, Color(1.0, 0.9, 0.6))
	impact(a, d, true)
	sfx("boom", 0.9, 3.0)
	shake = 12.0
	_earth_burst(d.position.x, 12)
	_burst(_mid(d), 18, Color(1.0, 0.75, 0.35), Color.WHITE, 170.0)
	a.trail = false
	await _stay_hurt(d, 18, {"lean": 34, "crouch": 8})
	a.set_pose("ready")
	await wait(8)
	await _crit_end(a, d)


## A crescent of light, the shape a blade leaves: round p, "r" big, its back towards "ang"
## (radians). "k" 0..1 is how much of it is there.
func _draw_moonblade(L: CanvasItem, e: Dictionary) -> void:
	var a: float = e["life"]
	var c: Color = e["col"]
	var r: float = e["r"]
	var half := PI * 0.5 * float(e["k"])
	var out := PackedVector2Array()
	for i in 17:
		out.append(e["p"] + Vector2.from_angle(float(e["ang"]) + lerpf(-half, half, i / 16.0)) * r)
	for i in range(1, 16):
		var f := 1.0 - i / 16.0
		out.append(e["p"] + Vector2.from_angle(float(e["ang"]) + lerpf(-half, half, f)) * (r - r * 0.42 * sin(f * PI)))
	if not Geometry2D.triangulate_polygon(out).is_empty():
		L.draw_colored_polygon(out, Color(c.r, c.g, c.b, 0.85 * a))
	L.draw_polyline(out.slice(0, 17), Color(1, 1, 1, a), 1.6)


## Amazon close critical: an axe with two edges does not have to be turned round. Down with
## the one, back up with the other, quicker each time; and then a whole turn behind both.
func anim_both_edges(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _run_to(a, d.position.x - dir * (_reach(a, d) - 4.0), 9.0)
	d.reacting = true
	a.set_pose("thrust", {"arm": 150, "sword": 160, "arm2": -6, "lean": 26})
	_light_hit(a, d)
	sfx("thud", 1.2, 3.0)
	d.set_pose("hurt", {"lean": -20})
	await wait(7)
	var gold := Color(1.0, 0.84, 0.4)
	var red := Color(1.0, 0.45, 0.35)
	for k in 5:
		var down := k % 2 == 0
		a.set_pose("slash" if down else "slash_up")
		_arc(a, -115 if down else 75, 70 if down else -85, 30, gold if down else red)
		_light_hit(a, d)
		sfx("swing", 0.9 + k * 0.09, 2.0)
		d.set_pose("hurt", {"lean": 14 if down else -18})
		await wait(7 - k)
	# coiled up behind it
	a.set_pose("windup", {"lean": -16, "crouch": 6, "stance": 13, "arm": 176, "sword": 190, "arm2": 0})
	a.glint = 1.0
	await wait(13)
	a.trail = true
	sfx("whoosh", 0.9, 5.0)
	for i in 8:
		a.facing = dir if i < 2 or i > 5 else -dir
		a.position.y = GROUND - sin((i + 1) / 8.0 * PI) * 9.0
		a.set_pose("jump", {"arm": -10, "sword": -4, "lean": 8, "arm2": 170, "kick": 0.3})
		await wait(1)
	a.facing = dir
	a.position.y = GROUND
	a.set_pose("slash", {"lean": 34, "crouch": 7, "stance": 16, "arm": 10, "sword": 8})
	var m := _mid(d)
	impact(a, d, true)
	sfx("boom", 1.0, 3.0)
	shake = 12.0
	# one moon for each edge, back to back
	var moons: Array = []
	for s: int in [-1, 1]:
		moons.append(_custom(_draw_moonblade, m + Vector2(s * 5.0, 0), {"ang": 0.0 if s > 0 else PI, "r": 24.0, "k": 0.3, "col": gold if s == dir else red}))
	_burst(m, 22, gold, Color.WHITE, 190.0)
	for i in 12:
		for e: Dictionary in moons:
			e["k"] = minf(1.0, 0.3 + 0.7 * (i + 1) / 5.0)
		d.reacting = true
		d.set_pose("hurt", {"lean": -30})
		await wait(1)
	for e: Dictionary in moons:
		e["v"] = Vector2(120.0 if e["ang"] == 0.0 else -120.0, 0)
		e["fade"] = 3.0
	a.trail = false
	await _skid(d, dir * (10.0 if _hefty(d) else 26.0), 13, {"lean": -34})
	await wait(12)
	await _crit_end(a, d)


# ---- the toy soldier ----

## Toy soldier run-up: legs like a pair of compasses, a click to every step.
func _toy_march(a: Fighter, x: float) -> void:
	var k := 0
	while absf(x - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, x, 3.4)
		a.set_pose("run" if (k / 3) % 2 == 0 else "run2", {"key": k * 0.5, "sway": 3.0 if (k / 3) % 2 == 0 else -3.0})
		if k % 3 == 0:
			sfx("click", 1.4 if (k / 3) % 2 == 0 else 1.2, -4.0)
		k += 1
		await wait(1)


## A cork on its way, turned by "rot".
func _draw_cork(L: CanvasItem, e: Dictionary) -> void:
	L.draw_set_transform(e["p"], e["rot"], Vector2.ONE)
	L.draw_rect(Rect2(-5, -4, 10, 8), Color(0.07, 0.04, 0.1, e["life"]))
	L.draw_rect(Rect2(-4, -3, 8, 6), Color(0.82, 0.62, 0.38, e["life"]))
	L.draw_rect(Rect2(-4, -3, 8, 2), Color(0.95, 0.8, 0.56, e["life"]))
	L.draw_set_transform(Vector2.ZERO)


## Toy soldier at range: a pop gun is still a gun.
func _pop_gun(a: Fighter, d: Fighter, outcome: String) -> void:
	var dir := a.facing
	a.set_pose("ready", {"arm": 10, "sword": 0, "lean": -2})
	a.glint = 0.6
	await wait(14)
	a.set_pose("ready", {"arm": 20, "sword": -14, "lean": -14})
	sfx("gun", 1.8, -6.0)
	sfx("click", 0.8, 4.0)
	var p := a.position + Vector2(dir * 26, -23)
	_burst(p, 8, Color(0.9, 0.9, 0.95), Color.WHITE, 60.0)
	var e := _custom(_draw_cork, p, {"rot": 0.0})
	var dodged := false
	while (d.position.x - e["p"].x) * dir > 8.0:
		e["p"].x += dir * 6.0
		e["rot"] += dir * 0.3
		if outcome == "miss" and not dodged and absf(d.position.x - e["p"].x) < 60.0:
			_dodge(d, _away(a, d))
			dodged = true
		await wait(1)
	if outcome == "miss":
		if not dodged:
			_dodge(d, _away(a, d))
		e["v"] = Vector2(dir * 360.0, 0)
		e["fade"] = 2.0
	else:
		impact(a, d, outcome == "crit")
		e["v"] = Vector2(-dir * 60.0, -120.0)
		e["fade"] = 3.0
	await wait(14)
	a.set_pose("ready")
	a.stance = "neutral"
	await wait(4)


## Toy soldier far critical: the key goes round, and round, and a good way past where it
## ought to stop. Then something lets go of it.
func anim_wound_too_tight(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var key := 0.0
	for i in 26:
		key += 0.25 + i * 0.012
		a.set_pose("ready", {"key": key, "sway": sin(i * 2.4) * i * 0.2, "stance": 3, "arm": 30, "sword": -60})
		if i % 4 == 0:
			sfx("click", 0.7 + i * 0.03, 2.0)
		await wait(1)
	a.set_pose("ready", {"key": key, "arm": 50, "sword": -2, "stance": 9})
	a.glint = 1.0
	await wait(6)
	a.trail = true
	sfx("whoosh", 1.2, 5.0)
	var gap := _reach(a, d) - 5.0
	var stop := d.position.x - dir * gap
	var march := {"arm": 40, "sword": -2, "lean": 14}
	var k := 0
	while absf(stop - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, stop, 8.0)
		march["key"] = key - k * 0.9
		a.set_pose("run" if k % 2 == 0 else "run2", march)
		if k % 2 == 0:
			_dust(a.position)
			sfx("click", 1.5, 0.0)
		k += 1
		await wait(1)
	# he has arrived, but his legs have not been told
	for i in 25:
		d.reacting = true
		march["key"] = key - (k + i) * 0.9
		march["arm"] = 40 if i % 5 > 1 else 8
		march["lean"] = 14 if i % 5 > 1 else 22
		a.set_pose("run" if (i / 2) % 2 == 0 else "run2", march)
		if i % 5 == 0:
			_light_hit(a, d)
			sfx("click", 1.2 + i * 0.02, 3.0)
			d.set_pose("hurt", {"lean": -10 - i * 0.7})
		d.position.x = clampf(d.position.x + dir * 0.7, 20.0, W - 20.0)
		a.position.x = d.position.x - dir * gap
		await wait(1)
	# the spring goes
	a.set_pose("thrust", {"arm": 4, "lean": 30, "stance": 15, "key": key})
	impact(a, d, true)
	sfx("boom", 1.6, 2.0)
	shake = 10.0
	_streak_fx(_mid(d), 90.0)
	_burst(a.position + Vector2(-dir * 9, -24), 16, Color(1.0, 0.85, 0.35), Color.WHITE, 150.0)
	_burst(_mid(d), 14, Color(1.0, 0.6, 0.4), Color.WHITE, 160.0)
	await wait(2)
	a.trail = false
	_skid(d, dir * (12.0 if _hefty(d) else 38.0), 16, {"lean": -34})
	# and he runs down, rocking
	for i in 28:
		var f := 1.0 - (i + 1) / 28.0
		a.set_pose("ready", {"key": key - i * 0.5 * f, "sway": sin(i * 0.55) * 13.0 * f, "stance": 4})
		await wait(1)
	await _crit_end(a, d)


## A jack in the box: a painted box, its lid, a crank turned by "crank", and when "h" is more
## than nothing, a spring that high with a boxing glove on the end.
func _draw_jackbox(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var a: float = e["life"]
	var high: float = e["h"]
	var dir: float = e["dir"]
	var ink := Color(0.07, 0.04, 0.1, a)
	var red := Color(0.86, 0.18, 0.21, a)
	var gold := Color(0.97, 0.79, 0.25, a)
	var wob: float = e["wob"]
	if high > 0.0:
		var top := p + Vector2(wob, -14.0 - high)
		var pts := PackedVector2Array()
		for i in 13:
			var f := i / 12.0
			pts.append(p + Vector2(wob * f * f + (4.5 if i % 2 == 0 else -4.5), -13.0 - high * f))
		L.draw_polyline(pts, ink, 3.6)
		L.draw_polyline(pts, Color(0.82, 0.87, 0.94, a), 1.6)
		for o: float in [1.4, 0.0]:
			L.draw_circle(top + Vector2(0, -7), 8.0 + o, ink if o > 0.0 else red)
			L.draw_circle(top + Vector2(-6.0 * dir, -4), 3.6 + o, ink if o > 0.0 else red)
			L.draw_rect(Rect2(top.x - 5 - o, top.y - 1 - o, 10 + o * 2, 4 + o * 2), ink if o > 0.0 else Color(0.97, 0.95, 0.9, a))
		L.draw_circle(top + Vector2(-2, -10), 2.0, Color(1.0, 0.6, 0.6, a))
	var b := p + Vector2(sin(e["age"] * 50.0) * float(e["rattle"]), 0)
	L.draw_rect(Rect2(b.x - 11, b.y - 17, 22, 18), ink)
	L.draw_rect(Rect2(b.x - 10, b.y - 16, 20, 16), Color(0.2, 0.42, 0.8, a))
	L.draw_colored_polygon(PackedVector2Array([b + Vector2(0, -15), b + Vector2(8, -8), b + Vector2(0, -1), b + Vector2(-8, -8)]), gold)
	L.draw_circle(b + Vector2(0, -8), 2.6, red)
	# the lid, shut or thrown back
	if high > 0.0:
		L.draw_line(b + Vector2(11.0 * dir, -17), b + Vector2(18.0 * dir, -30), ink, 4.4)
		L.draw_line(b + Vector2(11.0 * dir, -17), b + Vector2(18.0 * dir, -29), red, 2.4)
	else:
		L.draw_rect(Rect2(b.x - 12, b.y - 19, 24, 5), ink)
		L.draw_rect(Rect2(b.x - 11, b.y - 18, 22, 3), red)
	var u := b + Vector2(-13.0 * dir, -8)
	var v := u + Vector2.from_angle(float(e["crank"])) * 5.0
	L.draw_line(u, v, ink, 3.0)
	L.draw_line(u, v, gold, 1.4)
	L.draw_circle(v, 1.8, gold)


## Toy soldier close critical: a box, put down at the foe's feet. Three pokes of the bayonet,
## and with each of them the crank goes round and it plays a little more of the tune. Then it
## gets to the end of the tune.
func anim_jack_in_the_box(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var big := _hefty(d)
	await _crit_charge(a)
	await _toy_march(a, d.position.x - dir * (_reach(a, d) - 2.0))
	var at := Vector2(d.position.x - dir * (12.0 + d.front_pad * 0.5), GROUND + 3.0)
	var box := _custom(_draw_jackbox, at + Vector2(0, -30), {"h": 0.0, "crank": 0.0, "rattle": 0.0, "wob": 0.0, "dir": dir})
	a.set_pose("ready", {"arm": 20, "sword": -40, "lean": 6})
	for i in 5:
		box["p"] = at + Vector2(0, -30.0 * (1.0 - pow((i + 1) / 5.0, 2.0)))
		await wait(1)
	sfx("thud", 1.3, 2.0)
	_dust(at)
	d.reacting = true
	for k in 3:
		a.set_pose("thrust_wind")
		await wait(3)
		a.set_pose("thrust", {"arm": 6, "sword": -10})
		_light_hit(a, d)
		d.set_pose("hurt", {"lean": -8 - k * 4})
		for i in 8:
			box["crank"] += 0.78 * dir
			if i % 4 == 0:
				sfx("shine", [1.0, 1.25, 1.12, 1.5, 1.35, 1.7][k * 2 + i / 4])
			await wait(1)
	# it stops
	a.set_pose("idle", {"arm2": 60})
	await wait(9)
	box["rattle"] = 1.5
	await wait(8)
	box["rattle"] = 0.0
	sfx("boom", 1.7, 3.0)
	sfx("click", 0.5, 6.0)
	var y := 26.0 + _tall(d)
	box["h"] = y
	impact(a, d, true)
	shake = 11.0
	_burst(at + Vector2(0, -20.0 - y), 24, Color(1.0, 0.8, 0.3), Color(0.5, 0.8, 1.0), 190.0)
	_ring_fx(at + Vector2(0, -20.0 - y), 8.0)
	var x0 := d.position.x
	var x1 := clampf(x0 + dir * (10.0 if big else 34.0), 20.0, W - 20.0)
	for i in 24:
		var f := (i + 1) / 24.0
		box["h"] = y + 12.0 * sin(minf(1.0, f * 2.0) * PI) + sin(i * 1.1) * 5.0 * (1.0 - f)
		box["wob"] = sin(i * 0.8) * 9.0 * (1.0 - f)
		d.reacting = true
		d.position = Vector2(lerpf(x0, x1, f), GROUND - sin(f * PI) * (6.0 if big else 34.0))
		d.set_pose("hurt", {"lean": -34})
		await wait(1)
	d.position.y = GROUND
	_dust(d.position)
	sfx("thud", 0.9, 1.0)
	box["fade"] = 2.4
	await _stay_hurt(d, 10, {"lean": -20, "crouch": 6})
	await _crit_end(a, d)


# ---- the goblin berserker ----

## His axe, off on its own, turned by "rot" ("dir": which way he faces). With "stuck" it is
## head down in the ground at p instead, "shaft" the angle its handle stands at.
func _draw_bigaxe(L: CanvasItem, e: Dictionary) -> void:
	var a: float = e["life"]
	var ink := Color(0.07, 0.04, 0.1, a)
	var wood := Color(0.48, 0.3, 0.16, a)
	if e.get("stuck", false):
		var p: Vector2 = e["p"]
		var v := Vector2.from_angle(float(e["shaft"])) * 21.0
		L.draw_line(p, p + v * 1.05, ink, 4.6)
		L.draw_line(p, p + v, wood, 2.2)
		var side := Vector2(float(e["dir"]), 0)
		L.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -7), p + side * 13.0 + Vector2(0, -8), p + side * 14.0 + Vector2(0, 2), p + Vector2(0, 2)]), ink)
		L.draw_colored_polygon(PackedVector2Array([p + side + Vector2(0, -6), p + side * 11.6 + Vector2(0, -6.6), p + side * 12.6 + Vector2(0, 2), p + side + Vector2(0, 2)]), Color(0.66, 0.68, 0.72, a))
		for i in 6:
			L.draw_circle(p + side * (i * 4.0 - 5.0) + Vector2(0, 2.0), 3.4 if i % 2 == 0 else 2.6, Color(0.42, 0.28, 0.16, a))
		return
	L.draw_set_transform(e["p"], e["rot"], Vector2(1.0, e["dir"]))
	var head := PackedVector2Array([Vector2(3, 0), Vector2(-1, 8), Vector2(5, 9), Vector2(11, 9.5), Vector2(15, 5), Vector2(9, 0)])
	L.draw_line(Vector2(-14, 0), Vector2(11, 0), ink, 4.6)
	for i in head.size():
		L.draw_line(head[i], head[(i + 1) % head.size()], ink, 2.8)
	L.draw_line(Vector2(-13, 0), Vector2(10, 0), wood, 2.2)
	L.draw_colored_polygon(head, Color(0.66, 0.68, 0.72, a))
	L.draw_polyline(head.slice(1, 5), Color(1, 1, 1, a), 1.2)
	L.draw_set_transform(Vector2.ZERO)


## A clod of earth ("r" big) thrown up; it falls under its own weight.
func _draw_clod(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"] + Vector2(0, 330.0 * e["age"] * e["age"])
	p.y = minf(p.y, GROUND)
	var r: float = e["r"]
	L.draw_circle(p, r + 1.0, Color(0.07, 0.04, 0.1, e["life"]))
	L.draw_circle(p, r, Color(0.46, 0.31, 0.18, e["life"]))
	L.draw_circle(p + Vector2(0, -r * 0.5), r * 0.55, Color(0.62, 0.45, 0.26, e["life"]))


## Goblin berserker at range: the whole axe, end over end, there and back.
func _bigaxe_toss(a: Fighter, d: Fighter, outcome: String) -> void:
	await _there_and_back(a, d, outcome, _draw_bigaxe, {"noweapon": true, "arm2": 150}, 10.0)


## Goblin berserker far critical: round and round with the axe until it is the axe that is
## doing the pulling. It leaves, and he goes with it, flat out behind like a flag.
func anim_axe_first(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var hot := Color(1.0, 0.55, 0.25)
	var turn := 0
	for w: int in [6, 5, 5, 4, 4, 3, 3, 2, 2, 2]:
		a.facing = dir if turn % 2 == 0 else -dir
		a.set_pose("slash", {"lean": -14, "crouch": 4, "stance": 7, "arm": 4, "sword": -4, "nod": 0, "hair": 5})
		sfx("swing", 0.7 + turn * 0.08, 1.0)
		_arc(a, -30, 30, 28, hot)
		if turn % 2 == 0:
			_dust(a.position)
		await wait(w)
		turn += 1
	# lift off
	a.facing = dir
	a.trail = true
	var fly := {"lean": 78, "crouch": 0, "arm": -4, "sword": 0, "fly": 1.0, "nod": -62, "hair": 7}
	_callout("WUGGAAA!", a.position + Vector2(0, -58), hot)
	sfx("whoosh", 0.9, 6.0)
	_dust(a.position)
	var x0 := a.position.x
	var x1 := d.position.x - dir * (_reach(a, d) - 6.0)
	var n := maxi(12, int(absf(x1 - x0) / 4.0))
	for i in n:
		var f := (i + 1.0) / n
		a.position = Vector2(lerpf(x0, x1, f), GROUND - sin(minf(1.0, f * 3.0) * PI * 0.5) * (8.0 + _tall(d) * 0.6) - sin(f * PI * 4.0) * 3.0)
		a.set_pose("thrust", fly)
		await wait(1)
	impact(a, d, true)
	sfx("boom", 0.9, 3.0)
	shake = 12.0
	_streak_fx(_mid(d), 70.0)
	_burst(_mid(d), 22, hot, Color.WHITE, 190.0)
	_skid(d, dir * (12.0 if _hefty(d) else 34.0), 16, {"lean": -34})
	await wait(3)
	# the axe has stopped; he has not, quite
	var s := a.position
	for i in 11:
		var f := (i + 1) / 11.0
		a.position = Vector2(s.x, lerpf(s.y, GROUND, f) - sin(f * PI) * 16.0)
		a.set_pose("jump", {"rot": 360.0 * f})
		await wait(1)
	a.position.y = GROUND
	a.trail = false
	_dust(a.position)
	sfx("thud", 1.2, 2.0)
	a.set_pose("ready", {"crouch": 8, "stance": 13})
	await wait(14)
	await _crit_end(a, d)


## Goblin berserker close critical: the first chop goes through the foe and into the ground,
## and stays there. He has a head, so he uses that; and when the axe does come out, the
## ground comes with it.
func anim_stuck_fast(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var gap := _reach(a, d) - 4.0
	var big := _hefty(d)
	await _crit_charge(a)
	await _run_to(a, d.position.x - dir * gap, 9.0)
	a.set_pose("windup")
	await wait(5)
	var grip := {"noweapon": true, "lean": 30, "crouch": 7, "stance": 12, "arm": 62, "arm2": 40}
	a.set_pose("slash", grip)
	_arc(a, -120, 80, 26, Color(1.0, 0.7, 0.4))
	d.reacting = true
	_light_hit(a, d)
	sfx("thud", 0.8, 4.0)
	d.set_pose("hurt", {"lean": -16})
	var at := Vector2(a.position.x + dir * 15.0, GROUND)
	_earth_burst(at.x, 10)
	var stuck := _custom(_draw_bigaxe, at, {"stuck": true, "shaft": -PI / 2.0 - dir * 0.62, "dir": dir})
	await wait(8)
	# the head, twice
	var x0 := a.position.x
	var x1 := d.position.x - dir * (15.0 + d.front_pad)
	for k in 2:
		a.set_pose("ready", {"noweapon": true, "lean": -22, "arm": 130, "arm2": 170, "nod": -20})
		await wait(4)
		for i in 5:
			var f := (i + 1) / 5.0
			a.position = Vector2(lerpf(a.position.x, x1, f), GROUND - sin(f * PI * 0.5) * 9.0)
			a.set_pose("jump", {"noweapon": true, "lean": 52, "arm": 160, "arm2": 180, "nod": 24, "kick": 0.0})
			await wait(1)
		_light_hit(a, d)
		sfx("thud", 1.3 + k * 0.2, 4.0)
		_burst(d.position + Vector2(-dir * 7.0, -27.0), 7, Color(1.0, 0.9, 0.5), Color.WHITE, 100.0)
		d.set_pose("hurt", {"lean": -22 - k * 8})
		await wait(3)
		for i in 4:
			a.position = Vector2(lerpf(a.position.x, x0, (i + 1) / 4.0), move_toward(a.position.y, GROUND, 3.0))
			await wait(1)
		a.position = Vector2(x0, GROUND)
	# heave
	for i in 12:
		grip["lean"] = 26 - i * 2
		a.set_pose("slash", grip)
		stuck["shaft"] = -PI / 2.0 - dir * (0.62 + i * 0.02 + (i % 2) * 0.08)
		if i % 3 == 0:
			_earth_burst(at.x, 4)
			sfx("click", 0.6, 3.0)
		await wait(1)
	stuck["life"] = 0.0
	stuck["fade"] = 60.0
	a.set_pose("slash_up", {"slab": true})
	_light_hit(a, d)
	sfx("boom", 1.3, 1.0)
	_earth_burst(at.x, 14)
	d.set_pose("hurt", {"lean": -34})
	await wait(5)
	# and up it goes
	a.set_pose("windup", {"slab": true, "lean": -6, "crouch": 1, "arm": -92, "sword": -92, "stance": 10})
	a.glint = 1.0
	for i in 17:
		if i % 5 == 0:
			_custom(_draw_clod, a.position + Vector2(rng.randf_range(-10, 10), -46), {"r": 1.4, "v": Vector2.ZERO, "fade": 2.0})
		await wait(1)
	a.set_pose("windup", {"slab": true, "lean": 14, "arm": -50, "sword": -40})
	await wait(2)
	a.set_pose("slash", {"lean": 42, "crouch": 7, "stance": 15})
	_arc(a, -120, 80, 32, Color(1.0, 0.7, 0.4))
	impact(a, d, true)
	sfx("boom", 0.7, 4.0)
	shake = 14.0
	for i in 11:
		_custom(_draw_clod, _mid(d) + Vector2(rng.randf_range(-9, 9), rng.randf_range(-12, 4)), {"r": rng.randf_range(1.8, 5.0), "v": Vector2(rng.randf_range(-100, 100), -rng.randf_range(30, 140)), "fade": 1.3})
	_earth_burst(d.position.x, 16)
	_dust(d.position)
	a.trail = false
	await _stay_hurt(d, 20, {"lean": 30, "crouch": 4 if big else 9})
	await wait(6)
	await _crit_end(a, d)


# ---- the gambler ----

## One of his cards in the air, turning over and over ("rot": the way it flies).
func _draw_dealt(L: CanvasItem, e: Dictionary) -> void:
	var a: float = e["life"]
	var w := maxf(0.25, absf(cos(float(e["age"]) * 20.0)))
	L.draw_set_transform(e["p"], e["rot"], Vector2(1.0, w))
	L.draw_rect(Rect2(-6, -4.5, 12, 9), Color(0.07, 0.04, 0.1, a))
	L.draw_rect(Rect2(-5, -3.5, 10, 7), Color(0.98, 0.97, 0.92, a))
	L.draw_circle(Vector2.ZERO, 1.7, Color(0.85, 0.12, 0.2, a) if e["red"] else Color(0.12, 0.1, 0.2, a))
	L.draw_set_transform(Vector2.ZERO)


## Gambler at range: three cards dealt flat across the table, one after another.
func _deal(a: Fighter, d: Fighter, outcome: String) -> void:
	var dir := a.facing
	a.set_pose("ready", {"arm": 170, "sword": 180, "lean": -4})
	a.glint = 0.6
	await wait(9)
	var cards: Array = []
	var p0 := a.position + Vector2(dir * 12, -24)
	var p1 := _mid(d) + Vector2(dir * (90.0 if outcome == "miss" else -4.0), 0)
	var n := maxi(8, int(absf(p1.x - p0.x) / 7.0))
	for i in n + 8:
		if i % 4 == 0 and cards.size() < 3:
			a.set_pose("slash", {"arm": 4 + cards.size() * 8, "sword": 0, "one": cards.size() < 2, "noweapon": cards.size() == 2})
			sfx("knife", 1.2 + cards.size() * 0.1)
			cards.append(_custom(_draw_dealt, p0, {"rot": 0.0, "red": cards.size() % 2 == 0, "from": i, "to": p1 + Vector2(0, (cards.size() - 1) * 5.0)}))
		for c: Dictionary in cards:
			var f := clampf((i + 1.0 - c["from"]) / n, 0.0, 1.0)
			c["p"] = p0.lerp(c["to"], f)
			if f >= 1.0 and not c.has("fade"):
				c["fade"] = 6.0
				if outcome != "miss":
					c["v"] = Vector2(-dir * 50.0, -90.0)
					if is_same(c, cards.back()):
						impact(a, d, outcome == "crit")
					else:
						_light_hit(a, d)
		if outcome == "miss" and i == int(n * 0.2):
			_dodge(d, _away(a, d))
		await wait(1)
	await wait(10)
	a.set_pose("ready")
	a.stance = "neutral"
	await wait(4)


## A casino die, "r" half its width, turned by "rot", with "n" pips showing.
func _draw_die(L: CanvasItem, e: Dictionary) -> void:
	var a: float = e["life"]
	var r: float = e["r"]
	var ink := Color(0.07, 0.04, 0.1, a)
	L.draw_set_transform(e["p"], e["rot"], Vector2.ONE)
	L.draw_rect(Rect2(-r - 1.0, -r - 1.0, r * 2.0 + 2.0, r * 2.0 + 2.0), ink)
	L.draw_rect(Rect2(-r, -r, r * 2.0, r * 2.0), Color(0.62, 0.05, 0.14, a))
	L.draw_rect(Rect2(-r, -r, r * 1.84, r * 1.84), Color(0.88, 0.14, 0.2, a))
	L.draw_line(Vector2(-r * 0.9, -r * 0.88), Vector2(r * 0.7, -r * 0.88), Color(1.0, 0.6, 0.58, a), maxf(1.0, r * 0.1))
	var n: int = e["n"]
	var g := r * 0.52
	var pips: Array = []
	if n % 2 == 1:
		pips.append(Vector2.ZERO)
	if n >= 2:
		pips.append_array([Vector2(-g, -g), Vector2(g, g)])
	if n >= 4:
		pips.append_array([Vector2(g, -g), Vector2(-g, g)])
	if n == 6:
		pips.append_array([Vector2(-g, 0), Vector2(g, 0)])
	for v: Vector2 in pips:
		L.draw_circle(v, maxf(0.8, r * 0.19), Color(1, 1, 1, a))
	L.draw_set_transform(Vector2.ZERO)


## Gambler far critical: a shake of the fist and two dice, which grow as they go. The first
## bowls into the foe, the second comes down on top of them, and it is a pair of sixes.
func anim_boxcars(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var big := _hefty(d)
	await _crit_charge(a)
	for i in 16:
		a.set_pose("crit_ready", {"noweapon": true, "arm": -30 + (10 if (i / 2) % 2 == 0 else -14), "lean": -8})
		if i % 3 == 0:
			sfx("click", 1.3 + (i % 2) * 0.3, 3.0)
		await wait(1)
	a.set_pose("slash", {"noweapon": true, "lean": 32, "arm": 20, "stance": 14})
	sfx("throw", 0.8)
	var r1 := 13.0
	var from := a.position + Vector2(dir * 13, -20)
	var hits := [Vector2(d.position.x - dir * (d.front_pad + 20.0), GROUND - r1), Vector2(d.position.x - dir * 2.0, GROUND - 36.0 - r1 - _tall(d))]
	var dice: Array = []
	for k in 2:
		dice.append(_custom(_draw_die, from, {"r": 2.5, "rot": 0.0, "n": 3 + k}))
	var late := 13  # the second is this far behind the first
	var n := 26
	d.reacting = true
	for i in n + late:
		for k in 2:
			var f := (i + 1.0 - k * late) / n
			if f <= 0.0 or f > 1.0:
				continue
			var e: Dictionary = dice[k]
			e["r"] = lerpf(2.5, r1, minf(1.0, f * 1.5))
			var at := from.lerp(hits[k], f)
			if k == 0:
				# two bounces along the ground
				at.y = GROUND - e["r"] - absf(cos(f * PI * 1.5)) * lerpf(26.0, 12.0, f)
				if i in [8, 25]:
					_dust(Vector2(at.x, GROUND))
					sfx("thud", 1.2, 2.0)
			else:
				at.y -= sin(f * PI) * 40.0
			e["p"] = at
			e["rot"] += dir * 0.3
			e["n"] = 1 + (i / 3 + k * 2) % 6
		if i == n - 1:
			_light_hit(a, d)
			sfx("thud", 0.9, 4.0)
			shake = 5.0
			d.set_pose("hurt", {"lean": 20 if big else 30})
		await wait(1)
	impact(a, d, true)
	sfx("boom", 1.0, 3.0)
	shake = 12.0
	_ring_fx(hits[1], 8.0)
	_burst(hits[1] + Vector2(0, r1), 20, Color(1.0, 0.85, 0.35), Color(1.0, 0.4, 0.4), 180.0)
	_dust(d.position)
	await wait(2)
	# they come to rest one on top of the other, where the foe was standing
	_skid(d, dir * (12.0 if big else 32.0), 14, {"lean": -34})
	var rest_x := clampf(hits[0].x, a.position.x + 28.0 if dir > 0 else 16.0, W - 16.0 if dir > 0 else a.position.x - 28.0)
	var s0: Vector2 = dice[0]["p"]
	var s1: Vector2 = dice[1]["p"]
	var turn: Array = [dice[0]["rot"], dice[1]["rot"]]
	for i in 13:
		var f := (i + 1) / 13.0
		dice[0]["p"] = s0.lerp(Vector2(rest_x, GROUND - r1), f)
		dice[1]["p"] = s1.lerp(Vector2(rest_x + dir * 2.0, GROUND - r1 * 3.0 - 1.0), f) + Vector2(0, -sin(f * PI) * 16.0)
		for k in 2:
			dice[k]["rot"] = lerpf(turn[k], snappedf(turn[k], PI / 2.0) + dir * PI * 0.5 * k, f)
			dice[k]["n"] = 6 if f > 0.5 else 1 + i % 6
		await wait(1)
	for k in 2:
		dice[k]["rot"] = 0.0
	sfx("click", 0.7, 6.0)
	_callout("BOXCARS!", Vector2(rest_x, GROUND - 78.0), Color(1.0, 0.85, 0.35))
	var said: Dictionary = fx.back()
	said["hold"] = true
	_coin_burst(Vector2(rest_x, GROUND - r1 * 4.0), 12)
	sfx("coin")
	a.set_pose("idle", {"chip": false})
	await wait(26)
	said["hold"] = false
	for k in 2:
		dice[k]["fade"] = 5.0
	await _crit_end(a, d)


## A playing card as big as a shield, "s" its size (0 to 1), turned by "rot", of spades.
## "k" says which one it is, and "gold" (0 to 1) lights it up.
func _draw_bigcard(L: CanvasItem, e: Dictionary) -> void:
	var s: float = e["s"]
	if s <= 0.0:
		return
	var a: float = e["life"]
	var g: float = e["gold"]
	var ink := Color(0.1, 0.06, 0.16, a)
	L.draw_set_transform(e["p"], e["rot"], Vector2(s, s))
	L.draw_rect(Rect2(-11, -16, 22, 32), Color(1.0, 0.8, 0.25, a).lerp(ink, 1.0 - g))
	L.draw_rect(Rect2(-10, -15, 20, 30), Color(0.98, 0.97, 0.93, a).lerp(Color(1.0, 0.93, 0.6, a), g))
	_text(L, e["k"], Vector2(-8, -13), 2, ink)
	var m := Vector2(2, 5)
	L.draw_colored_polygon(PackedVector2Array([m + Vector2(0, -7), m + Vector2(5.5, 0.5), m + Vector2(-5.5, 0.5)]), ink)
	for x: float in [-2.8, 2.8]:
		L.draw_circle(m + Vector2(x, 1.0), 2.9, ink)
	L.draw_colored_polygon(PackedVector2Array([m + Vector2(0, 1), m + Vector2(2.4, 7), m + Vector2(-2.4, 7)]), ink)
	L.draw_set_transform(Vector2.ZERO)


## Gambler close critical: he lays his hand down on the foe a card at a time. Ten, jack,
## queen, king, a cut for each; and then the one from up his sleeve.
func anim_royal_flush(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _run_to(a, d.position.x - dir * (_reach(a, d) - 3.0), 8.0)
	d.reacting = true
	a.trail = true
	var foot := Vector2(clampf(d.position.x, 54.0, W - 54.0), GROUND - 20.0 - _tall(d))
	var held: Array = []
	for i in 5:
		var ang := deg_to_rad(-52.0 + i * 26.0)
		held.append(_custom_back(_draw_bigcard, _mid(d), {"k": ["10", "J", "Q", "K", "A"][i], "s": 0.0, "rot": ang, "gold": 0.0,
			"to": foot + Vector2.from_angle(ang - PI / 2.0) * 42.0}))
	for k in 4:
		var low := k % 2 == 1
		a.set_pose("lowwind" if low else "windup")
		await wait(3)
		a.set_pose("slash_up" if low else "slash", {"echo": 1})
		_arc(a, 80 if low else -110, -90 if low else 70, 18, Color(1.0, 0.95, 0.8))
		_light_hit(a, d)
		sfx("click", 0.9 + k * 0.15, 4.0)
		d.set_pose("hurt", {"lean": -10 - k * 4})
		for i in 6:
			_lay_card(held[k], _mid(d), (i + 1) / 6.0)
			await wait(1)
	# he only had four
	a.trail = false
	a.set_pose("crit_ready", {"one": true, "arm": -62, "sword": -80, "lean": -10})
	a.glint = 1.0
	sfx("shine", 1.2)
	await wait(13)
	a.set_pose("thrust", {"one": true, "lean": 32, "echo": 2})
	_streak_fx(_mid(d), 70.0)
	impact(a, d, true)
	sfx("boom", 1.2, 2.0)
	shake = 10.0
	_burst(_mid(d), 22, Color(1.0, 0.85, 0.35), Color.WHITE, 180.0)
	for i in 28:
		d.reacting = true
		d.set_pose("hurt", {"lean": -34})
		if i < 6:
			_lay_card(held[4], _mid(d), (i + 1) / 6.0)
		else:
			for j in 5:
				held[j]["gold"] = clampf((i - 6 - j * 2) / 4.0, 0.0, 1.0)
		if i == 8:
			sfx("coin")
		await wait(1)
	_cards_burst(foot + Vector2(0, -34), 14)
	for c: Dictionary in held:
		c["fade"] = 5.0
	a.set_pose("ready")
	await wait(6)
	await _crit_end(a, d)


## A card of the royal flush on its way from "from" to its place in the hand (f: 0 to 1).
func _lay_card(c: Dictionary, from: Vector2, f: float) -> void:
	c["p"] = from.lerp(c["to"], 1.0 - (1.0 - f) * (1.0 - f))
	c["s"] = f


# ---- shared by the elves and the ice ----

const ICE_LIT := Color(0.88, 0.97, 1.0)
const ICE_MID := Color(0.5, 0.8, 1.0)


## A splinter of crystal from u to v, w wide at the thick of it: one side lit, one not.
func _splinter(L: CanvasItem, u: Vector2, v: Vector2, w: float, lit: Color, mid: Color) -> void:
	if u.distance_squared_to(v) < 1.0 or w < 0.2:
		return
	var n := (v - u).normalized().orthogonal() * w * 0.5
	var m := u.lerp(v, 0.35)
	L.draw_colored_polygon(PackedVector2Array([u - n * 0.6, m - n, v, m + n, u + n * 0.6]), mid)
	L.draw_colored_polygon(PackedVector2Array([u, m - n, v]), lit)


## The foe thrown up off the ground and down again: "high" px over some frames.
func _into_air(d: Fighter, high: float, frames: int, lean := -24.0) -> void:
	for i in frames:
		d.reacting = true
		d.position.y = GROUND - sin((i + 1.0) / frames * PI) * high
		d.set_pose("hurt", {"lean": lean})
		await wait(1)
	d.position.y = GROUND


# ---- the cave elf sentinel ----

## Cave elf sentinel far critical: curled up behind the shield and rolling, a boulder down a
## tunnel. It bowls the foe into the air, bounces, and comes down with the spear out of it.
func anim_rolling_stone(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	for i in 6:
		a.set_pose("ready", {"crouch": 5 + i, "lean": 12 + i * 6, "bash": true})
		await wait(1)
	sfx("thud", 0.8, 2.0)
	var stop := d.position.x - dir * (13.0 + d.front_pad)
	var roll := 0.0
	var v := 2.0
	var k := 0
	while absf(stop - a.position.x) > 0.5:
		v = minf(v + 0.35, 8.0)
		var x := move_toward(a.position.x, stop, v)
		roll += absf(x - a.position.x) / 10.5
		a.position = Vector2(x, GROUND - absf(sin(k * 0.35)) * 4.0)
		a.set_pose("ready", {"ball": roll})
		if k % 3 == 0:
			_dust(Vector2(a.position.x - dir * 6, GROUND))
			_earth_burst(a.position.x - dir * 8.0, 2)
			sfx("thud", 1.5, -8.0)
		k += 1
		await wait(1)
	_light_hit(a, d)
	sfx("boom", 1.3)
	shake = 6.0
	_burst(_mid(d), 12, Color(0.4, 1.0, 0.88), Color.WHITE, 150.0)
	_into_air(d, 6.0 if _hefty(d) else 22.0, 20)
	# off the foe, up, and open
	var s := Vector2(a.position.x, GROUND)
	var x1 := clampf(d.position.x - dir * (_reach(a, d) - 12.0), 16.0, W - 16.0)
	for i in 21:
		var f := (i + 1) / 21.0
		a.position = Vector2(lerpf(s.x, x1, f), GROUND - sin(f * PI) * 52.0)
		if i < 9:
			roll -= 0.35
			a.set_pose("ready", {"ball": roll})
		else:
			a.set_pose("jump", {"arm": -120, "sword": 44, "lean": 10, "bash": true})
		if i == 9:
			a.glint = 1.0
			a.trail = true
			sfx("shine", 1.2)
		await wait(1)
	a.position = Vector2(x1, GROUND)
	a.set_pose("thrust", {"lean": 34, "crouch": 7, "stance": 15, "arm": 20, "sword": 8})
	impact(a, d, true)
	sfx("boom", 0.9, 2.0)
	shake = 11.0
	_dust(a.position)
	_streak_fx(_mid(d), 60.0)
	_burst(_mid(d), 18, Color(0.4, 1.0, 0.88), Color.WHITE, 170.0)
	await wait(2)
	a.trail = false
	await _skid(d, dir * (8.0 if _hefty(d) else 24.0), 14, {"lean": -34})
	await wait(8)
	await _crit_end(a, d)


## A thicket of cave crystal growing up out of the ground at p, leaning over towards "dir";
## "k" (0 to 1) is how much of it is up.
func _draw_gemwall(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var a: float = e["life"]
	var k: float = e["k"]
	var dir: float = e["dir"]
	for i in 7:
		var up_by := clampf(k * 1.8 - (i % 4) * 0.2, 0.0, 1.0)
		var at := p + Vector2((i - 3) * 5.0, 2.0)
		var tall: float = [22.0, 40.0, 58.0, 70.0, 54.0, 36.0, 20.0][i]
		_splinter(L, at, at + Vector2(-dir * (8.0 - i * 0.6) + (i - 3) * 3.5, -tall * up_by), 11.0, Color(0.7, 1.0, 0.95, a), Color(0.13, 0.55, 0.62, a) if i % 2 == 0 else Color(0.2, 0.72, 0.74, a))


## Cave elf sentinel close critical: a stamp, and crystal shoots up behind the foe. The shield
## walks them back against it; there is nowhere to go, and here comes the spear.
func anim_nowhere_to_go(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _run_to(a, d.position.x - dir * (_reach(a, d) - 6.0), 8.0, {"bash": true})
	a.set_pose("ready", {"bash": true, "kick": 0.5, "kang": 40.0, "lean": -8})
	await wait(5)
	a.set_pose("ready", {"bash": true, "crouch": 6, "stance": 12})
	sfx("boom", 1.2)
	shake = 6.0
	_dust(a.position)
	var room := 24.0 + d.front_pad + (12.0 if _hefty(d) else 0.0)
	var wall_x := clampf(d.position.x + dir * (room + 12.0), 14.0, W - 14.0)
	var wall := _custom_back(_draw_gemwall, Vector2(wall_x, GROUND), {"k": 0.0, "dir": float(dir)})
	_earth_burst(wall_x, 14)
	sfx("ward", 0.8, 3.0)
	d.reacting = true
	for i in 9:
		wall["k"] = (i + 1) / 9.0
		await wait(1)
	# the shield, and then the shield again
	var gap := (d.position.x - a.position.x) * dir - 8.0
	for k in 2:
		a.set_pose("ready", {"bash": true, "lean": -4, "arm2": 40})
		await wait(4)
		a.set_pose("charge", {"bash": true, "lean": 30, "stance": 14 - k * 4, "arm": 170, "arm2": 0})
		_light_hit(a, d)
		sfx("ward", 1.1 + k * 0.1)
		shake = 3.0
		for i in 6:
			d.position.x = clampf(move_toward(d.position.x, wall_x - dir * room, 2.2), 20.0, W - 20.0)
			a.position.x = d.position.x - dir * gap
			d.set_pose("hurt", {"lean": -16 - k * 6})
			await wait(1)
	_burst(_mid(d) + Vector2(dir * 10, 0), 10, Color(0.4, 1.0, 0.88), Color.WHITE, 110.0)
	# a step back, for the length of the spear
	var x0 := a.position.x
	var x1 := clampf(d.position.x - dir * (_reach(a, d) - 6.0), 14.0, W - 14.0)
	for i in 10:
		a.position.x = lerpf(x0, x1, minf(1.0, (i + 1) / 6.0))
		a.set_pose("thrust_wind", {"lean": -4, "crouch": 5, "stance": 12})
		if i == 4:
			a.glint = 1.0
		await wait(1)
	a.set_pose("thrust", {"lean": 34, "stance": 16, "crouch": 6})
	impact(a, d, true)
	sfx("boom", 1.0, 3.0)
	shake = 12.0
	_streak_fx(_mid(d), 90.0)
	# right through the wall
	wall["fade"] = 9.0
	for i in 26:
		var at := Vector2(wall_x + rng.randf_range(-16, 16), GROUND - rng.randf_range(4, 60))
		fx.append({"type": "spark", "p": at, "v": Vector2(dir * rng.randf_range(20, 190), rng.randf_range(-120, 60)), "col": Color(0.4, 1.0, 0.88) if i % 2 == 0 else Color.WHITE, "life": 1.0, "age": 0.0})
	await _stay_hurt(d, 22, {"lean": -36})
	await wait(6)
	await _crit_end(a, d)


# ---- the low elf thief ----

## The thief's wire from "p" to "q", with a sag of "sag" px, and the knife on the end of it
## pointing along "ang" (no knife when "ang" is missing).
func _draw_wire(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var q: Vector2 = e["q"]
	var a: float = e["life"]
	var pts := PackedVector2Array()
	for i in 9:
		var f := i / 8.0
		pts.append(p.lerp(q, f) + Vector2(0, sin(f * PI) * float(e.get("sag", 0.0))))
	L.draw_polyline(pts, Color(0.1, 0.05, 0.14, 0.6 * a), 2.0)
	L.draw_polyline(pts, Color(0.75, 1.0, 0.97, a), 1.0)
	if e.has("ang"):
		var v := Vector2.from_angle(e["ang"])
		var n := v.orthogonal()
		L.draw_colored_polygon(PackedVector2Array([q - v * 4.0 + n * 2.6, q + v * 9.0, q - v * 4.0 - n * 2.6]), Color(0.1, 0.05, 0.14, a))
		L.draw_colored_polygon(PackedVector2Array([q - v * 3.0 + n * 1.6, q + v * 7.4, q - v * 3.0 - n * 1.6]), Color(0.9, 0.95, 1.0, a))


## Low elf thief far critical: the knife goes out on its wire and bites, and the reel pulls
## her in after it, under the foe's guard and out behind them; and then she pulls.
func anim_hook_line_and_sinker(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("windup")
	await wait(7)
	a.set_pose("thrust", {"noknife": true})
	sfx("throw", 1.3)
	var w := _custom(_draw_wire, _whip_tip(a), {"q": _whip_tip(a), "ang": 0.0 if dir > 0 else PI})
	for i in 9:
		w["q"] = _whip_tip(a).lerp(_mid(d) + Vector2(-dir * 5, 0), (i + 1) / 9.0)
		await wait(1)
	_light_hit(a, d)
	d.reacting = true
	d.set_pose("hurt", {"lean": 18})
	sfx("click", 1.5, 4.0)
	a.set_pose("ready", {"noknife": true, "lean": -12, "arm": -6, "crouch": 6})
	await wait(9)
	# in she goes
	a.trail = true
	sfx("whoosh", 1.2, 4.0)
	var x0 := a.position.x
	var gap := _reach(a, d) + 6.0
	var x1 := d.position.x + dir * gap
	var behind := x1 > 16.0 and x1 < W - 16.0
	if not behind:
		x1 = d.position.x - dir * gap  # no room back there
	var cut := false
	for i in 13:
		var f := (i + 1) / 13.0
		a.position.x = lerpf(x0, x1, f)
		a.set_pose("through", {"noknife": true, "lean": 54, "crouch": 8, "arm": -10, "arm2": 30, "sword2": 20})
		w["p"] = _whip_tip(a)
		w["q"] = _mid(d)
		if i % 2 == 0:
			_dust(a.position)
		if not cut and (d.position.x - a.position.x) * dir < 14.0:
			cut = true
			w.erase("ang")
			_light_hit(a, d)
			sfx("knife", 1.2)
			_hanging_cut(_mid(d), dir * -12.0, 56.0, Color(1.0, 0.7, 0.85))["fade"] = 3.0
			d.set_pose("hurt", {"lean": -18})
		await wait(1)
	a.trail = false
	if behind:
		a.facing = -dir
	var way := a.facing
	# slack; and no slack
	for i in 14:
		var f := minf(1.0, (i + 1) / 8.0)
		a.set_pose("ready", {"noknife": true, "lean": -4.0 - 8.0 * f, "crouch": 6, "stance": 11, "arm": 10.0 - 24.0 * f, "arm2": -20.0 * f})
		w["p"] = _whip_tip(a)
		w["sag"] = 9.0 * (1.0 - f)
		if i == 8:
			a.glint = 1.0
			sfx("click", 1.8, 4.0)
		await wait(1)
	a.set_pose("windup", {"lean": -26, "stance": 13, "crouch": 6, "arm": -160})
	w["p"] = _whip_tip(a)
	impact(a, d, true)
	sfx("boom", 1.3, 1.0)
	shake = 10.0
	_burst(_mid(d), 20, Color(1.0, 0.7, 0.85), Color.WHITE, 170.0)
	w["fade"] = 7.0
	# pulled off their feet, towards her
	var pull := 5.0 if _hefty(d) else 13.0
	var dx := d.position.x
	for i in 18:
		var f := (i + 1) / 18.0
		d.reacting = true
		d.position = Vector2(dx - way * pull * f, GROUND - (0.0 if _hefty(d) else sin(minf(1.0, f * 1.6) * PI) * 9.0))
		d.set_pose("hurt", {"lean": 40 if a.facing != d.facing else -40, "crouch": 7.0 * f})
		await wait(1)
	d.position.y = GROUND
	_dust(d.position)
	await wait(8)
	await _crit_end(a, d)


## A coin turning over in the air, big enough to watch; "cut" (0 to 1) slides its halves apart.
func _draw_bigcoin(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var a: float = e["life"]
	var w := 0.25 + 0.75 * absf(cos(e["age"] * 11.0))
	var s: float = e["cut"] * 9.0
	for half: float in [-1.0, 1.0]:
		var pts := PackedVector2Array()
		var rim := PackedVector2Array()
		for i in 9:
			var v := Vector2.from_angle(i / 8.0 * PI + (0.0 if half > 0.0 else PI))
			pts.append(p + Vector2(v.x * 5.0 * w + half * s, v.y * 5.0 + half * s * 0.5))
			rim.append(p + Vector2(v.x * 6.2 * w + half * s, v.y * 6.2 + half * s * 0.5))
		L.draw_colored_polygon(rim, Color(0.35, 0.18, 0.04, a))
		L.draw_colored_polygon(pts, Color(1.0, 0.82, 0.25, a))
	if e["cut"] == 0.0:
		L.draw_circle(p, 1.8 * w, Color(1.0, 0.96, 0.7, a))


## Low elf thief close critical: a cut from here, a cut from there, and money falls out of the
## foe at every one. She tosses the last coin up; when it comes down she goes through it.
func anim_shakedown(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _run_to(a, d.position.x - dir * (_reach(a, d) - 2.0), 9.0)
	d.reacting = true
	a.trail = true
	for k in 5:
		var low := k % 2 == 1
		a.set_pose("slash_up" if low else "slash", {"echo": 1, "stance": 13 - (k % 3) * 3})
		_arc(a, 80 if low else -110, -90 if low else 70, 17, Color(1.0, 0.8, 0.9))
		_light_hit(a, d)
		sfx("knife", 1.0 + k * 0.08)
		d.set_pose("hurt", {"lean": -18 if low else 12})
		for i in 3:
			fx.append({"type": "coin", "p": _mid(d), "v": Vector2(rng.randf_range(-70, 70), -rng.randf_range(60, 150)), "spin": rng.randf() * 3.0, "life": 1.0, "age": 0.0})
		await wait(5)
	a.trail = false
	a.set_pose("idle", {"arm": -40, "lean": -8, "sword": -120})
	sfx("coin", 0.9, 4.0)
	var top := Vector2(a.position.x + dir * 13.0, GROUND - 44.0)
	var coin := _custom(_draw_bigcoin, top, {"cut": 0.0})
	for i in 22:
		var f := (i + 1) / 22.0
		coin["p"] = top + Vector2(dir * 5.0 * f, -sin(f * PI) * 34.0 + 18.0 * f * f)
		if i == 9:
			a.set_pose("lowwind", {"lean": 14, "crouch": 7, "arm2": 120, "sword2": 150})
			a.glint = 1.0
		await wait(1)
	a.trail = true
	a.set_pose("thrust", {"lean": 38, "stance": 16, "arm": -6, "arm2": 8, "sword2": 6, "echo": 3})
	impact(a, d, true)
	sfx("coin", 1.4, 4.0)
	shake = 10.0
	_hanging_cut(coin["p"], dir * -28.0, 84.0, Color(1.0, 0.8, 0.9))["fade"] = 2.6
	_burst(_mid(d), 18, Color(1.0, 0.85, 0.35), Color.WHITE, 170.0)
	for i in 8:
		fx.append({"type": "coin", "p": _mid(d), "v": Vector2(dir * rng.randf_range(-20, 110), -rng.randf_range(80, 180)), "spin": rng.randf() * 3.0, "life": 1.0, "age": 0.0})
	coin["fade"] = 1.6
	_ease_fx(coin, "cut", 1.0, 14)
	await wait(2)
	a.trail = false
	await _skid(d, dir * (10.0 if _hefty(d) else 30.0), 15, {"lean": -32})
	await wait(10)
	await _crit_end(a, d)


# ---- the dark elf rogue ----

## A shadow lying on the ground at p, r wide, its edge creeping.
func _draw_shadowpool(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var r: float = e["r"]
	if r < 1.0:
		return
	for o: float in [1.6, 0.0]:
		var pts := PackedVector2Array()
		for i in 24:
			var ang := i / 24.0 * TAU
			var q := r * (1.0 + 0.12 * sin(ang * 5.0 + e["age"] * 9.0)) + o
			pts.append(p + Vector2(cos(ang) * q, sin(ang) * (q * 0.2 + o * 0.4)))
		L.draw_colored_polygon(pts, Color(0.55, 0.3, 0.85, 0.8 * e["life"]) if o > 0.0 else Color(0.05, 0.02, 0.1, e["life"]))


## The legs of a spider of shadow reaching up out of the ground round p: "k" (0 to 1) is how
## far up they are, "stab" (0 to 1) how far they have come in on whoever is in the middle.
## "near" draws the front four, otherwise the back four.
func _draw_shadowlegs(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var k: float = e["k"]
	var a: float = e["life"]
	if k <= 0.01:
		return
	for side: float in [-1.0, 1.0]:
		for i in 2:
			var out := (30.0 if i == 0 else 19.0) + (0.0 if e["near"] else 6.0)
			var tall := (56.0 if i == 0 else 72.0) + (0.0 if e["near"] else 10.0) + float(e["tall"])
			var root := p + Vector2(side * out * 0.55, 2.0 if e["near"] else -2.0)
			var knee := p + Vector2(side * (out + sin(e["age"] * 7.0 + i * 2.0) * 1.5), -tall * k)
			var tip := knee + Vector2(side * 9.0 * (1.0 - k), 12.0).lerp(Vector2(side * -4.0, 22.0), k)
			tip = tip.lerp(p + Vector2(side * 4.0, -16.0 - i * 9.0), float(e["stab"]))
			for o: float in [1.4, 0.0]:
				var c := Color(0.6, 0.32, 0.95, a) if o > 0.0 else Color(0.05, 0.02, 0.1, a)
				var n := (knee - root).normalized().orthogonal() * (2.6 + o)
				L.draw_colored_polygon(PackedVector2Array([root - n, root + n, knee + n * 0.6, knee - n * 0.6]), c)
				L.draw_circle(knee, 2.2 + o, c)
				var v := (tip - knee).normalized()
				var m := v.orthogonal() * (2.0 + o)
				L.draw_colored_polygon(PackedVector2Array([knee - m, knee + m, tip + v * o * 1.6]), c)


## Dark elf rogue far critical: the rogue goes down into their own shadow, and it runs along
## the ground to the foe. It has more legs than it ought to. They close, and up comes the
## rogue between them, both fangs first.
func anim_cast_a_shadow(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var pool := _custom_back(_draw_shadowpool, Vector2(a.position.x, GROUND + 2.0), {"r": 0.0})
	sfx("dark", 0.9, 3.0)
	for i in 10:
		var f := (i + 1) / 10.0
		pool["r"] = 18.0 * f
		a.set_pose("crouch_low", {"crouch": 4 + i * 0.6})
		a.alpha = 1.0 - f
		await wait(1)
	var x0 := a.position.x
	for i in 14:
		var f := smoothstep(0.0, 1.0, (i + 1) / 14.0)
		pool["p"].x = lerpf(x0, d.position.x, f)
		pool["r"] = lerpf(18.0, 34.0, f)
		await wait(1)
	d.reacting = true
	d.set_pose("hurt", {"lean": 6})
	var at := Vector2(d.position.x, GROUND)
	var tall := _tall(d) * 1.4
	var legs := [_custom_back(_draw_shadowlegs, at, {"k": 0.0, "stab": 0.0, "near": false, "tall": tall}), _custom(_draw_shadowlegs, at, {"k": 0.0, "stab": 0.0, "near": true, "tall": tall})]
	sfx("dark", 0.6, 5.0)
	for i in 8:
		for l: Dictionary in legs:
			l["k"] = sin((i + 1) / 8.0 * PI * 0.5)
		await wait(1)
	await wait(15)
	for i in 4:
		for l: Dictionary in legs:
			l["stab"] = (i + 1) / 4.0
		await wait(1)
	_light_hit(a, d)
	sfx("knife", 0.7, 3.0)
	shake = 4.0
	d.set_pose("hurt", {"lean": -14})
	await wait(9)
	# up out of it
	for l: Dictionary in legs:
		l["fade"] = 6.0
	a.position.x = clampf(d.position.x - dir * (_reach(a, d) - 4.0), 16.0, W - 16.0)
	a.alpha = 1.0
	a.trail = true
	a.set_pose("slash_up", {"lean": -8, "stance": 13, "echo": 3})
	_arc(a, 100, -90, 28, Color(0.8, 0.5, 1.0))
	impact(a, d, true)
	sfx("boom", 1.1, 2.0)
	shake = 11.0
	for s: float in [-1.0, 1.0]:
		_hanging_cut(_mid(d), 90.0 + s * 32.0, 66.0, Color(0.8, 0.5, 1.0))["fade"] = 2.6
	_burst(_mid(d), 20, Color(0.7, 1.0, 0.35), Color(0.75, 0.45, 1.0), 170.0)
	pool["fade"] = 2.5
	await wait(2)
	a.trail = false
	await _into_air(d, 4.0 if _hefty(d) else 16.0, 18, -34.0)
	_dust(d.position)
	await wait(8)
	await _crit_end(a, d)


## An orb web hung behind p, "r" across, "k" (0 to 1) of it spun; "sag" is the pull of whoever
## is stuck in the middle, and it comes apart as it fades.
func _draw_orbweb(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var a: float = e["life"]
	var r: float = e["r"]
	var k: float = e["k"]
	var c := Color(0.93, 0.9, 1.0, 0.95 * a)
	var hub := p + Vector2(0, float(e["sag"]) + sin(e["age"] * 26.0) * float(e["sag"]) * 0.12)
	var ends := PackedVector2Array()
	for i in 12:
		var ang := i / 12.0 * TAU + 0.13
		ends.append(p + Vector2.from_angle(ang) * r * (1.0 + 0.14 * sin(i * 2.4)) * minf(1.0, k * 2.0))
		L.draw_line(hub, ends[i], c, 1.0)
	for j in 6:
		var f := (j + 1) / 6.5
		if f > k * 1.4 - 0.4:
			break
		for i in 12:
			var u := hub.lerp(ends[i], f)
			var v := hub.lerp(ends[(i + 1) % 12], f)
			var m := (u + v) * 0.5
			L.draw_polyline(PackedVector2Array([u, m.lerp(hub, 0.1), v]), Color(c.r, c.g, c.b, c.a * 0.8), 1.0)


## Dark elf rogue close critical: into my parlour. A web is spun behind the foe before they
## know it, a kick puts them in it, and the spider comes down on them with both fangs.
func anim_into_my_parlour(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var big := _hefty(d)
	await _crit_charge(a)
	var room := 16.0 + d.front_pad * 0.5
	var at := Vector2(clampf(d.position.x + dir * room, 34.0, W - 34.0), GROUND - 30.0 - _tall(d) * 0.5)
	var web := _custom_back(_draw_orbweb, at, {"r": 38.0 + _tall(d) * 0.4, "k": 0.0, "sag": 0.0})
	a.set_pose("slash_up", {"lean": -10})
	sfx("throw", 1.5)
	for i in 12:
		web["k"] = (i + 1) / 12.0
		await wait(1)
	await _run_to(a, d.position.x - dir * (_reach(a, d) - 3.0), 9.0)
	a.set_pose("slash", {"lean": -20, "kick": 1.0, "kang": -8.0, "arm": 120, "arm2": 150})
	_light_hit(a, d)
	sfx("thud", 1.2, 2.0)
	shake = 4.0
	var s := d.position
	var hang := 0.0 if big else 10.0
	for i in 7:
		var f := (i + 1) / 7.0
		d.reacting = true
		d.position = s.lerp(Vector2(at.x, GROUND - hang), f)
		d.set_pose("hurt", {"lean": -20, "arm": -30, "sword": -70, "stance": 9})
		web["sag"] = 6.0 * f
		await wait(1)
	# stuck. the rogue is already in the air
	a.set_pose("crouch_low")
	await wait(5)
	a.trail = true
	sfx("whoosh", 1.1, 3.0)
	s = a.position
	var x1 := clampf(at.x - dir * (_reach(a, d) - 7.0), 16.0, W - 16.0)
	for i in 20:
		var f := (i + 1) / 20.0
		a.position = Vector2(lerpf(s.x, x1, f), GROUND - sin(f * PI) * 60.0)
		a.set_pose("jump", {"arm": -100, "arm2": -120, "sword": -80, "sword2": -100, "lean": 14, "kick": 0.0, "crouch": 3, "stance": 8})
		if i == 10:
			a.glint = 1.0
		await wait(1)
	a.position = Vector2(x1, GROUND)
	a.set_pose("slash", {"arm": 16, "arm2": 30, "sword": 20, "sword2": 40, "lean": 38, "crouch": 7, "stance": 14})
	impact(a, d, true)
	sfx("boom", 1.0, 2.0)
	shake = 11.0
	for o: float in [-6.0, 6.0]:
		_hanging_cut(_mid(d) + Vector2(o, 0), 90.0 - dir * 24.0, 58.0, Color(0.75, 1.0, 0.4))["fade"] = 2.6
	_burst(_mid(d), 22, Color(0.7, 1.0, 0.35), Color(0.75, 0.45, 1.0), 160.0)
	web["fade"] = 4.0
	a.trail = false
	for i in 20:
		var f := minf(1.0, (i + 1) / 6.0)
		d.reacting = true
		d.position.y = GROUND - hang * (1.0 - f * f)
		web["sag"] = 6.0 + 20.0 * f
		d.set_pose("hurt", {"lean": 30.0 * f, "crouch": 8.0 * f})
		await wait(1)
	d.position.y = GROUND
	await wait(6)
	await _crit_end(a, d)


# ---- the sea elf witch ----

## A waterspout standing on p, "h" tall: rings of water going round, wider at the top. The
## near half of every ring is drawn when "near", the far half when not.
func _draw_waterspout(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var tall: float = e["h"]
	var a: float = e["life"]
	if tall < 2.0:
		return
	var n := int(tall / 3.0)
	for i in n:
		var f := float(i) / maxf(1.0, n - 1.0)
		var r := (9.0 + 17.0 * pow(f, 1.4) + float(e["wide"])) * (1.0 + 0.08 * sin(e["age"] * 13.0 + i * 0.9))
		var m := p + Vector2(sin(e["age"] * 5.0 + f * 5.0) * 4.0 * f, -f * tall)
		var pts := PackedVector2Array()
		for j in 11:
			var ang := (j / 10.0 + (0.0 if e["near"] else 1.0)) * PI
			pts.append(m + Vector2(cos(ang) * r, sin(ang) * r * 0.24))
		var c := Color(0.16, 0.42, 0.8) if i % 3 == 0 else (Color(0.3, 0.66, 0.95) if i % 3 == 1 else Color(0.62, 0.9, 1.0))
		c.a = a * (0.5 if e["near"] else 0.85)
		L.draw_polyline(pts, c, 3.4)
		if e["near"] and i % 2 == 0:
			# foam, going round
			var ang := fmod(e["age"] * 12.0 + i * 1.9, TAU)
			if ang < PI:
				L.draw_circle(m + Vector2(cos(ang) * r, sin(ang) * r * 0.24), 1.4, Color(1, 1, 1, a))


## Sea elf witch far critical: she stirs the air with her staff, and there is a waterspout
## under the foe, taking them up and round and round; she knocks the staff on the ground, and
## the sea lets go of them.
func anim_waterspout(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var big := _hefty(d)
	var was := d.facing
	var at := Vector2(d.position.x, GROUND + 1.0)
	var wide := 16.0 if d.mounted or d.dragon or d.elephant or d.trex else (6.0 if big else 0.0)
	a.set_pose("cast")
	var spout := [_custom_back(_draw_waterspout, at, {"h": 0.0, "wide": wide, "near": false}), _custom(_draw_waterspout, at, {"h": 0.0, "wide": wide, "near": true})]
	sfx("water", 0.7, 5.0)
	var high := 8.0 if big else 34.0
	for i in 44:
		var f := minf(1.0, (i + 1) / 14.0)
		var turn := i * 0.42
		a.set_pose("cast_up", {"arm": -34.0 + sin(turn) * 12.0, "sword": -66.0 + cos(turn) * 16.0, "hair": 4})
		for w: Dictionary in spout:
			w["h"] = (66.0 + _tall(d)) * f
		d.reacting = true
		d.position.y = GROUND - high * smoothstep(0.0, 1.0, minf(1.0, i / 18.0))
		d.position.x = at.x + (0.0 if big else sin(turn) * 5.0)
		if not big:
			d.facing = was if cos(turn) > 0.0 else -was
		d.set_pose("hurt", {"lean": -16.0 + sin(turn) * 10.0})
		if i % 4 == 0:
			_splash(at + Vector2(rng.randf_range(-14, 14), 0), 3)
		if i % 11 == 10:
			_light_hit(a, d)
			sfx("water", 1.0 + i * 0.01, 0.0)
		await wait(1)
	d.facing = was
	d.position.x = at.x
	# the staff comes down
	a.set_pose("cast", {"arm": 40, "sword": -84, "lean": 14, "crouch": 5})
	sfx("click", 0.6, 5.0)
	_ring_fx(a.position + Vector2(dir * 10, 0), 5.0)
	for w: Dictionary in spout:
		w["fade"] = 5.0
	for i in 7:
		var f := (i + 1) / 7.0
		d.position.y = GROUND - high * (1.0 - f * f)
		for w: Dictionary in spout:
			w["wide"] = wide + 26.0 * f
			w["h"] = float(w["h"]) * 0.8
		await wait(1)
	d.position.y = GROUND
	impact(a, d, true)
	sfx("water", 0.6, 6.0)
	sfx("boom", 0.8)
	shake = 12.0
	_splash(at, 34)
	_splash(at + Vector2(-16, 0), 14, -1)
	_splash(at + Vector2(16, 0), 14, 1)
	await _stay_hurt(d, 24, {"lean": 30, "crouch": 9})
	await wait(6)
	await _crit_end(a, d)


## A moray eel, from a hole in nothing at "p" to its head at "q": a thick green body in a
## wave, a fin along the top, and jaws open by "jaw" (0 to 1).
func _draw_moray(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var q: Vector2 = e["q"]
	var a: float = e["life"]
	if p.distance_to(q) < 6.0:
		return
	var v := (q - p).normalized()
	var n := v.orthogonal()
	if n.y > 0.0:
		n = -n  # up
	var pts := PackedVector2Array()
	for i in 13:
		var f := i / 12.0
		pts.append(p.lerp(q, f) + n * sin(f * 8.0 - e["age"] * 9.0 + float(e["ph"])) * 5.0 * sin(f * PI) + n * float(e["bow"]) * sin(f * PI))
	for pass_i in 3:
		for i in 12:
			var w := lerpf(5.0, 8.4, i / 11.0)
			var off := Vector2.ZERO
			var c := Color(0.03, 0.12, 0.14, a)
			if pass_i == 0:
				w += 2.4
			elif pass_i == 1:
				c = Color(0.26, 0.6, 0.38, a) if i % 3 != 1 else Color(0.18, 0.46, 0.32, a)
			else:
				w = 1.8
				off = -n * 2.4
				c = Color(0.84, 0.88, 0.5, a)
			L.draw_line(pts[i] + off, pts[i + 1] + off, c, w)
			L.draw_circle(pts[i + 1] + off, w * 0.5, c)
		if pass_i == 1:
			for i in 11:
				L.draw_line(pts[i] + n * 3.6, pts[i + 1] + n * 5.6, Color(0.95, 0.62, 0.3, a), 1.6)
	# the head
	var hv := (pts[12] - pts[10]).normalized()
	var hn := hv.orthogonal()
	if hn.y > 0.0:
		hn = -hn
	var jaw := float(e["jaw"]) * 0.5
	for s: float in [1.0, -1.0]:
		var jv := hv.rotated((1.0 if hn.dot(hv.orthogonal()) > 0.0 else -1.0) * s * jaw)
		var o: Vector2 = q + hn * s * 1.4
		L.draw_colored_polygon(PackedVector2Array([o - hv * 5.0 + hn * s * 4.0, o + jv * 11.0 + hn * s * 1.6, o + jv * 12.0, o - hv * 3.0 - hn * s * 1.4]), Color(0.03, 0.12, 0.14, a))
		L.draw_colored_polygon(PackedVector2Array([o - hv * 4.0 + hn * s * 2.8, o + jv * 9.6 + hn * s * 0.8, o + jv * 10.0, o - hv * 2.0 - hn * s * 0.6]), Color(0.3, 0.66, 0.42, a))
		for t in 3:
			var g: Vector2 = o + jv * (3.4 + t * 2.6)
			L.draw_line(g, g - hn * s * 2.2, Color(1, 1, 0.94, a), 1.0)
	L.draw_circle(q + hn * 3.4 - hv * 1.0, 1.7, Color(1.0, 0.92, 0.35, a))
	L.draw_circle(q + hn * 3.4 - hv * 0.4, 0.8, Color(0.05, 0.05, 0.1, a))


## Sends a moray's head to "to" in some frames, its jaws opening on the way and shut at the end.
func _moray_strike(e: Dictionary, to: Vector2, frames: int) -> void:
	var from: Vector2 = e["q"]
	for i in frames:
		var f := (i + 1.0) / frames
		e["q"] = from.lerp(to, f * f)
		e["jaw"] = minf(1.0, f * 2.0) if f < 1.0 else 0.15
		await wait(1)


## Sea elf witch close critical: something has been living under that gown. Two morays come
## out from under the hem of it, bite, and hold on; and then they shake.
func anim_moray(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	a.set_pose("cast", {"lean": -8})
	await wait(5)
	var from := a.position + Vector2(dir * 2.0, -7.0)
	var eels: Array = []
	for k in 2:
		eels.append(_custom(_draw_moray, from, {"q": from, "jaw": 0.0, "ph": k * 2.6, "bow": [16.0, -2.0][k]}))
	_splash(from, 12, dir)
	sfx("water", 1.2, 3.0)
	a.set_pose("cast_up", {"lean": -10})
	# out, and a look at what there is
	for i in 13:
		var f := sin((i + 1) / 13.0 * PI * 0.5)
		eels[0]["q"] = from + Vector2(dir * 22.0, -36.0) * f
		eels[1]["q"] = from + Vector2(dir * 26.0, -8.0) * f
		eels[0]["jaw"] = f * 0.7
		eels[1]["jaw"] = f * 0.7
		await wait(1)
	await wait(8)
	d.reacting = true
	var bite := [_mid(d) + Vector2(-dir * 7.0, -9.0), _mid(d) + Vector2(-dir * 7.0, 9.0)]
	for k in 2:
		await _moray_strike(eels[1 - k], bite[1 - k], 5)
		_light_hit(a, d)
		sfx("leech", 1.0 + k * 0.2, 3.0)
		d.set_pose("hurt", {"lean": 14 if k == 0 else -16})
		await wait(6)
	# they have hold: a good shake
	var x0 := d.position.x
	for i in 18:
		var s := sin(i * 1.1)
		d.position.x = x0 + s * (1.0 if _hefty(d) else 3.0)
		d.set_pose("hurt", {"lean": -8.0 + s * 16.0})
		for k in 2:
			eels[k]["q"] = bite[k] + Vector2(s * 3.0, s * 2.0)
		if i % 6 == 0:
			_splash(_mid(d), 4)
		await wait(1)
	d.position.x = x0
	a.set_pose("cast", {"arm": 10, "sword": -20, "lean": 16, "stance": 11})
	a.glint = 1.0
	impact(a, d, true)
	sfx("water", 0.7, 5.0)
	sfx("boom", 1.0, 2.0)
	shake = 11.0
	_bite_fx(d)
	_splash(_mid(d), 26, dir)
	for m: Dictionary in eels:
		m["jaw"] = 0.8
	for i in 10:
		var f := (i + 1) / 10.0
		d.reacting = true
		d.position.x = clampf(x0 + dir * (6.0 if _hefty(d) else 18.0) * sin(f * PI * 0.5), 20.0, W - 20.0)
		d.set_pose("hurt", {"lean": -34})
		for k in 2:
			eels[k]["q"] = (bite[k] as Vector2).lerp(from, f * f)
		await wait(1)
	for m: Dictionary in eels:
		m["life"] = 0.0
	_splash(from, 8)
	await wait(14)
	await _crit_end(a, d)


# ---- the snow elf maiden ----

## One flake of snow, r across the arm, "k" (0 to 1) of it grown, turned by "rot"; "flat"
## (0 to 1) squashes it, as if tipping over to lie edge on.
func _draw_bigflake(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var a: float = e["life"]
	var k: float = e["k"]
	var r: float = float(e["r"]) * minf(1.0, k * 1.5)
	if r < 1.0:
		return
	L.draw_set_transform(p, e["rot"], Vector2(1.0 - 0.72 * float(e["flat"]), 1.0))
	for o in 2:
		var c := Color(0.2, 0.42, 0.78, a) if o == 0 else Color(0.92, 0.98, 1.0, a)
		var w := 4.6 if o == 0 else 2.0
		for i in 6:
			var v := Vector2.from_angle(i * TAU / 6.0)
			L.draw_line(Vector2.ZERO, v * r, c, w)
			for j in 3:
				var f := 0.36 + j * 0.24
				var l := r * (0.34 - j * 0.08) * clampf(k * 3.0 - 1.2 - j * 0.4, 0.0, 1.0)
				for s: float in [-1.0, 1.0]:
					L.draw_line(v * r * f, v * r * f + v.rotated(s * 1.0) * l, c, w * 0.8)
	var hub := PackedVector2Array()
	for i in 6:
		hub.append(Vector2.from_angle((i + 0.5) * TAU / 6.0) * r * 0.24)
	L.draw_colored_polygon(hub, Color(0.55, 0.85, 1.0, a))
	L.draw_set_transform(Vector2.ZERO)


## Snow elf maiden far critical: one flake, the first of the year. It takes its time over the
## foe's head and is as wide as a cartwheel by the time she lets it fall.
func anim_first_snow(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	a.set_pose("cast")
	var up_at := _mid(d) + Vector2(0, -44.0 - _tall(d) * 0.4)
	var from := _whip_tip(a)
	var flake := _custom(_draw_bigflake, from, {"r": 32.0, "k": 0.08, "rot": 0.0, "flat": 0.0})
	sfx("shine", 1.3)
	for i in 16:
		var f := smoothstep(0.0, 1.0, (i + 1) / 16.0)
		flake["p"] = from.lerp(up_at, f) + Vector2(sin(i * 0.5) * 3.0, -sin(f * PI) * 10.0)
		flake["rot"] += 0.06
		await wait(1)
	a.set_pose("cast_up")
	sfx("ward", 1.2)
	for i in 26:
		flake["k"] = 0.08 + 0.92 * minf(1.0, (i + 1) / 18.0)
		flake["rot"] += dir * 0.03
		if i % 2 == 0:
			fx.append({"type": "spark", "p": up_at + Vector2(rng.randf_range(-44, 44), rng.randf_range(-30, 10)), "v": Vector2(rng.randf_range(-14, 14), 60), "col": Color.WHITE, "life": 1.0, "age": 0.0})
		await wait(1)
	# the wand comes down, and so does it
	a.set_pose("cast", {"arm": 26, "sword": 20, "lean": 12})
	a.glint = 1.0
	sfx("whoosh", 0.8, 5.0)
	var to := _mid(d)
	for i in 8:
		var f := (i + 1) / 8.0
		flake["p"] = up_at + Vector2(0, -8.0 * sin(minf(1.0, f * 2.0) * PI)) + (to - up_at) * f * f * f
		flake["flat"] = f
		flake["rot"] += dir * 0.12
		await wait(1)
	flake["life"] = 0.0
	impact(a, d, true)
	sfx("ward", 0.7, 5.0)
	sfx("boom", 1.1)
	shake = 11.0
	for i in 12:
		var v := Vector2.from_angle(i / 12.0 * TAU)
		_custom(_draw_shard, to, {"v": v * rng.randf_range(70, 150), "ang": v.angle(), "len": rng.randf_range(7, 14), "fade": 2.2})
	_burst(to, 26, ICE_LIT, ICE_MID, 200.0)
	_snow(d.position)
	await wait(2)
	await _skid(d, dir * (8.0 if _hefty(d) else 22.0), 16, {"lean": 28, "crouch": 7})
	await wait(12)
	await _crit_end(a, d)


## A splinter of ice in the air, "len" long, along "ang".
func _draw_shard(L: CanvasItem, e: Dictionary) -> void:
	var v := Vector2.from_angle(e["ang"]) * float(e["len"]) * 0.5
	var a: float = clampf(e["life"] * 1.6, 0.0, 1.0)
	_splinter(L, e["p"] - v, e["p"] + v, 4.0, Color(ICE_LIT, a), Color(ICE_MID, a))


## A rose of ice round whoever stands at p: "open" 0 is a shut bud, 1 lies wide open. "near"
## draws the petals in front of them, otherwise the ones behind.
func _draw_icerose(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var a: float = e["life"]
	var k: float = e["k"]
	var open: float = e["open"]
	var tall: float = e["h"] * k
	if tall < 2.0:
		return
	var n := 4 if e["near"] else 5
	for i in n:
		var side := (float(i) / (n - 1) - 0.5) * 2.0
		var way := side * (0.16 + 1.15 * open)
		var up_v := Vector2(sin(way), -cos(way))
		var root := p + Vector2(side * float(e["w"]) * 0.45, 3.0 if e["near"] else -2.0)
		var out := up_v.orthogonal() * (float(e["w"]) * 0.36)
		var h := tall * (0.86 if e["near"] else 1.0) * (1.0 - 0.12 * absf(side))
		var tip := root + up_v * h + Vector2(-side * float(e["w"]) * 0.5 * (1.0 - open), 0)
		var alpha := a * (0.62 if e["near"] else 0.95)
		var pts := PackedVector2Array([root - out * 0.4, root.lerp(tip, 0.45) - out, tip, root.lerp(tip, 0.45) + out, root + out * 0.4])
		L.draw_colored_polygon(pts, Color(ICE_MID.darkened(0.12 if i % 2 == 0 else 0.0), alpha))
		L.draw_colored_polygon(PackedVector2Array([root, root.lerp(tip, 0.45) - out * 0.7, tip]), Color(ICE_LIT, alpha))
		L.draw_polyline(pts, Color(1, 1, 1, a), 1.0)


## Snow elf maiden close critical: petals of ice come up round the foe's feet and shut over
## their head, a bud with somebody in it. She touches it, and it blooms all at once.
func anim_winter_rose(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	a.set_pose("cast", {"arm": 30, "sword": 10})
	var wide := 30.0 + d.front_pad * 1.4 + (12.0 if _hefty(d) else 0.0)
	var at := Vector2(d.position.x, GROUND)
	var rose := [_custom_back(_draw_icerose, at, {"k": 0.0, "open": 1.0, "w": wide, "h": 58.0 + _tall(d), "near": false}), _custom(_draw_icerose, at, {"k": 0.0, "open": 1.0, "w": wide, "h": 58.0 + _tall(d), "near": true})]
	sfx("ward", 1.3)
	for i in 14:
		for r: Dictionary in rose:
			r["k"] = sin((i + 1) / 14.0 * PI * 0.5)
		if i % 3 == 0:
			_snow(at)
		await wait(1)
	a.set_pose("cast_up")
	d.reacting = true
	for i in 9:
		var f := smoothstep(0.0, 1.0, (i + 1) / 9.0)
		for r: Dictionary in rose:
			r["open"] = 1.0 - f
		await wait(1)
	_light_hit(a, d)
	sfx("ward", 0.9, 3.0)
	d.set_pose("hurt", {"lean": 4, "crouch": 4, "stance": 3})
	await wait(20)
	# one finger's worth
	a.set_pose("cast", {"arm": -2, "sword": -4, "lean": 18, "stance": 10})
	a.glint = 1.0
	sfx("click", 1.7, 5.0)
	await wait(7)
	for i in 3:
		for r: Dictionary in rose:
			r["open"] = (i + 1) / 3.0
		await wait(1)
	impact(a, d, true)
	sfx("ward", 0.7, 5.0)
	sfx("boom", 1.2, 1.0)
	shake = 11.0
	for r: Dictionary in rose:
		r["fade"] = 3.4
	for i in 14:
		var v := Vector2.from_angle(PI + (i + 0.5) / 14.0 * PI)
		_custom(_draw_shard, _mid(d) + v * 10.0, {"v": v * rng.randf_range(90, 170), "ang": v.angle(), "len": rng.randf_range(8, 16), "fade": 2.2})
	_burst(_mid(d), 26, ICE_LIT, ICE_MID, 190.0)
	await wait(2)
	await _skid(d, dir * (6.0 if _hefty(d) else 20.0), 16, {"lean": -32})
	await wait(12)
	await _crit_end(a, d)


# ---- the snow elf knight ----

## A road of ice hanging in the air, along the curve p - "c" - "q", drawn from "from" to
## "to" (0 to 1).
func _draw_iceroad(L: CanvasItem, e: Dictionary) -> void:
	var a: float = e["life"]
	var u: float = e["from"]
	var v: float = e["to"]
	if v - u < 0.02:
		return
	var pts := PackedVector2Array()
	for i in 25:
		pts.append(_on_curve(e["p"], e["c"], e["q"], lerpf(u, v, i / 24.0)))
	for i in 24:
		if i % 3 == 0:
			_splinter(L, pts[i] + Vector2(0, 2), pts[i] + Vector2(0, 9.0 + (i * 7) % 11), 4.0, Color(ICE_LIT, a * 0.9), Color(ICE_MID, a * 0.9))
	L.draw_polyline(pts, Color(0.2, 0.42, 0.75, a), 7.0)
	L.draw_polyline(pts, Color(ICE_MID, a), 5.0)
	for i in pts.size():
		pts[i].y -= 1.6
	L.draw_polyline(pts, Color(0.97, 1.0, 1.0, a), 1.6)


## The point a fraction f along the curve from p to q that bends towards c.
func _on_curve(p: Vector2, c: Vector2, q: Vector2, f: float) -> Vector2:
	return p.lerp(c, f).lerp(c.lerp(q, f), f)


## Snow elf knight far critical: the air freezes in front of his feet, and he skates up it,
## off the end of it, and down.
func anim_the_frozen_road(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("lowwind")
	await wait(4)
	a.set_pose("slash_up", {"lean": 10})
	_arc(a, 90, -60, 34, ICE_LIT)
	var x1 := clampf(d.position.x - dir * (_reach(a, d) - 8.0), 16.0, W - 16.0)
	var p0 := Vector2(a.position.x, GROUND)
	var q := Vector2(lerpf(p0.x, x1, 0.72), GROUND - 74.0)
	var c := Vector2(lerpf(p0.x, x1, 0.62), GROUND + 6.0)
	var road := _custom_back(_draw_iceroad, p0, {"c": c, "q": q, "from": 0.0, "to": 0.0})
	sfx("ward", 1.1, 3.0)
	for i in 10:
		road["to"] = (i + 1) / 10.0
		await wait(1)
	a.trail = true
	sfx("whoosh", 0.9, 4.0)
	for i in 24:
		var f := pow((i + 1) / 24.0, 1.25)
		a.position = _on_curve(p0, c, q, f)
		var left := (i / 6) % 2 == 0
		a.set_pose("run" if left else "run2", {"lean": 26 if left else 20, "stance": 13 if left else 4, "crouch": 5, "arm": 120, "sword": 165})
		road["from"] = maxf(0.0, f - 0.7)
		_burst(a.position, 2, ICE_LIT, Color.WHITE, 70.0)
		await wait(1)
	road["fade"] = 3.0
	# off the end
	var s := a.position
	for i in 13:
		var f := (i + 1) / 13.0
		a.position = Vector2(lerpf(s.x, x1, f), lerpf(s.y, GROUND, f * f) - sin(f * PI) * 14.0)
		a.set_pose("jump", {"arm": -104, "sword": -120 + 10 * f, "lean": -6})
		if i == 3:
			a.glint = 1.0
		await wait(1)
	a.position = Vector2(x1, GROUND)
	a.set_pose("slash", {"lean": 36, "crouch": 8, "stance": 16})
	_arc(a, -130, 65, 36, ICE_LIT)
	impact(a, d, true)
	sfx("boom", 0.8, 3.0)
	sfx("ward", 0.7, 3.0)
	shake = 13.0
	for i in 5:
		fx.append({"type": "rockspike", "x": d.position.x + dir * (i * 9.0 - 8.0), "h": 34.0 - i * 5.0, "w": 9.0, "lean": dir * 9.0, "col": ICE_MID if i % 2 == 0 else Color(0.74, 0.93, 1.0), "life": 1.0, "age": 0.0})
	_snow(d.position)
	_snow(a.position)
	a.trail = false
	await _stay_hurt(d, 22, {"lean": 34, "crouch": 8})
	await wait(6)
	await _crit_end(a, d)


## Snow elf knight close critical: a cut to open with. Then the sword goes straight up, the
## cold comes in to it from all round, and it has got a good deal bigger when it comes down.
func anim_white_weight(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _run_to(a, d.position.x - dir * (_reach(a, d) - 6.0), 7.0)
	a.set_pose("lowwind")
	await wait(4)
	a.set_pose("slash_up", {"echo": 1, "stance": 13})
	_arc(a, 90, -80, 34, ICE_LIT)
	_light_hit(a, d)
	d.reacting = true
	d.set_pose("hurt", {"lean": -22})
	await wait(9)
	var high := {"arm": -84, "sword": -92, "lean": -6, "crouch": 2, "stance": 12, "big": 1.0}
	sfx("ward", 0.9, 2.0)
	for i in 24:
		high["big"] = 1.0 + 2.3 * smoothstep(0.0, 1.0, (i + 1) / 20.0)
		high["crouch"] = 2.0 + 3.0 * i / 24.0
		a.set_pose("crit_ready", high)
		var m := _whip_tip(a) + Vector2(0, 22)
		for k in 2:
			var v := Vector2.from_angle(rng.randf() * TAU)
			fx.append({"type": "spark", "p": m + v * rng.randf_range(24, 44), "v": -v * 200.0, "col": ICE_LIT if k == 0 else ICE_MID, "life": 1.0, "age": 0.0})
		await wait(1)
	a.glint = 1.0
	await wait(9)
	a.trail = true
	sfx("whoosh", 0.6, 6.0)
	for i in 3:
		var f := (i + 1) / 3.0
		high["arm"] = lerpf(-84.0, 26.0, f)
		high["sword"] = lerpf(-92.0, 18.0, f)
		high["lean"] = lerpf(-6.0, 34.0, f)
		high["crouch"] = 7
		high["stance"] = 16
		a.set_pose("slash", high)
		await wait(1)
	impact(a, d, true)
	sfx("boom", 0.7, 4.0)
	shake = 14.0
	a.trail = false
	# the ice that was on it goes everywhere
	for i in 14:
		var v := Vector2.from_angle(-rng.randf_range(0.1, 1.5))
		v.x *= dir
		_custom(_draw_shard, d.position + Vector2(dir * rng.randf_range(-24, 14), -rng.randf_range(4, 26)), {"v": v * rng.randf_range(70, 180), "ang": v.angle(), "len": rng.randf_range(8, 17), "fade": 2.0})
	_burst(_mid(d), 24, ICE_LIT, ICE_MID, 190.0)
	_snow(d.position)
	high["big"] = 1.0
	a.set_pose("slash", high)
	await _stay_hurt(d, 24, {"lean": 38, "crouch": 9})
	await wait(6)
	await _crit_end(a, d)


# ---- the fire elf ----

## A tail of fire through the points of "pts", oldest first, thickening towards the last.
func _draw_firetail(L: CanvasItem, e: Dictionary) -> void:
	var pts: PackedVector2Array = e["pts"]
	var a: float = e["life"]
	if pts.size() < 2:
		return
	for o in 3:
		var c: Color = [Color(0.75, 0.12, 0.05, 0.75 * a), Color(1.0, 0.5, 0.1, 0.9 * a), Color(1.0, 0.92, 0.5, a)][o]
		for i in pts.size() - 1:
			var f := (i + 1.0) / pts.size()
			var w: float = [9.0, 5.6, 2.2][o] * (0.25 + 0.75 * f) * (1.0 + 0.2 * sin(e["age"] * 30.0 + i))
			L.draw_line(pts[i], pts[i + 1], c, w)
			L.draw_circle(pts[i + 1], w * 0.5, c)


## Fire elf far critical: she lights the sword and dances the whole way over, round and round,
## a ribbon of fire going round with her, and the last turn is through the foe.
func anim_dance_of_sparks(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready", {"lit": 1.0, "arm": -70, "sword": -100})
	sfx("fire", 1.1)
	_embers(_whip_tip(a), 10, 8.0)
	await wait(10)
	var tail := _custom(_draw_firetail, a.position, {"pts": PackedVector2Array()})
	var x0 := a.position.x
	var x1 := d.position.x - dir * (_reach(a, d) - 6.0)
	var n := 34
	for i in n:
		var f := (i + 1.0) / n
		var turn := f * TAU * 2.5
		a.position = Vector2(lerpf(x0, x1, f), GROUND - absf(sin(turn)) * 5.0)
		a.facing = dir if cos(turn) >= 0.0 else -dir
		a.set_pose("slash", {"lit": 1.0, "lean": 6, "crouch": 2, "stance": 4 + 5 * absf(sin(turn)), "arm": -10, "sword": -14, "arm2": 180, "hair": 5})
		var pts: PackedVector2Array = tail["pts"]
		pts.append(a.position + Vector2(dir * cos(turn) * 30.0, -24.0 + sin(turn) * 9.0 - 8.0 * f))
		if pts.size() > 15:
			pts.remove_at(0)
		tail["pts"] = pts
		if i % 7 == 0:
			sfx("swing", 1.1 + f * 0.4)
		if i % 2 == 0:
			_embers(pts[pts.size() - 1], 2, 3.0)
		await wait(1)
	a.facing = dir
	a.position = Vector2(x1, GROUND)
	a.set_pose("lowwind", {"lit": 1.0, "crouch": 7, "lean": 20})
	a.glint = 1.0
	d.reacting = true
	await wait(6)
	a.trail = true
	a.set_pose("slash_up", {"lit": 1.0, "stance": 14, "echo": 3})
	_arc(a, 110, -100, 38, Color(1.0, 0.55, 0.15))
	_arc(a, 110, -80, 28, Color(1.0, 0.9, 0.45))
	impact(a, d, true)
	sfx("fire", 0.8, 4.0)
	sfx("boom", 1.0)
	shake = 11.0
	tail["fade"] = 4.0
	_embers(_mid(d), 26, 14.0)
	_burst(_mid(d), 20, Color(1.0, 0.55, 0.15), Color(1.0, 0.9, 0.5), 190.0)
	await wait(2)
	a.trail = false
	await _into_air(d, 5.0 if _hefty(d) else 20.0, 20, -36.0)
	_dust(d.position)
	await wait(6)
	await _crit_end(a, d)


## A knot of fire, one line crossing itself, round p: "k" (0 to 1) of it drawn, "r" half its
## width, "hot" (0 to 1) how white it has gone.
func _draw_fireknot(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var a: float = e["life"]
	var n := int(56 * float(e["k"]))
	if n < 2:
		return
	var pts := PackedVector2Array()
	for i in n + 1:
		pts.append(_knot_pt(p, e["r"], i / 56.0))
	var hot: float = e["hot"]
	for o in 3:
		var c: Color = [Color(0.8, 0.14, 0.05, 0.8 * a), Color(1.0, 0.5, 0.1, a), Color(1.0, 0.95, 0.6, a)][o]
		var w: float = [8.0, 5.0, 2.0][o] + hot * 2.0 + sin(e["age"] * 34.0) * 0.6
		L.draw_polyline(pts, c.lerp(Color(1, 1, 1, a), hot * 0.8), w)
	L.draw_circle(pts[n], 3.6, Color(1.0, 0.98, 0.8, a * (1.0 - hot)))


## A point on the fire elf's knot: a figure of eight on its side.
func _knot_pt(p: Vector2, r: float, f: float) -> Vector2:
	var t0 := f * TAU
	return p + Vector2(sin(t0) * r, sin(t0 * 2.0) * r * 0.42)


## Fire elf close critical: her sword never stops, and the line of fire it leaves never ends,
## round one side of the foe and back round the other. She turns the blade, and the knot
## pulls tight.
func anim_the_burning_knot(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _run_to(a, d.position.x - dir * (_reach(a, d) - 4.0), 8.0, {"lit": 1.0})
	d.reacting = true
	var r := 30.0 + d.front_pad + _tall(d) * 0.4
	var knot := _custom(_draw_fireknot, _mid(d), {"k": 0.0, "r": -r * dir, "hot": 0.0})
	sfx("fire", 1.2)
	for k in 4:
		var up_cut := k % 2 == 0
		a.set_pose("slash_up" if up_cut else "slash", {"lit": 1.0, "stance": 12 - k, "echo": 1})
		_light_hit(a, d)
		sfx("swing", 1.0 + k * 0.1)
		d.set_pose("hurt", {"lean": -16 if up_cut else 12})
		for i in 7:
			knot["k"] = (k + (i + 1) / 7.0) / 4.0
			_embers(_knot_pt(knot["p"], knot["r"], knot["k"]), 2, 2.0)
			await wait(1)
	# done; it only wants tying off
	a.set_pose("crit_ready", {"lit": 1.0, "arm": 10, "sword": -90, "lean": -6, "stance": 11, "crouch": 4})
	for i in 14:
		knot["hot"] = (i + 1) / 14.0
		if i == 6:
			a.glint = 1.0
			sfx("shine", 0.9)
		await wait(1)
	a.trail = true
	a.set_pose("slash", {"lit": 1.0, "lean": 32, "stance": 15, "arm": 6, "sword": 4, "echo": 2})
	for i in 4:
		knot["r"] = lerpf(-r * dir, -5.0 * dir, (i + 1) / 4.0)
		await wait(1)
	knot["life"] = 0.0
	impact(a, d, true)
	sfx("fire", 0.7, 5.0)
	sfx("boom", 0.9, 3.0)
	flash = 0.5
	shake = 12.0
	for i in 3:
		_ring_fx(_mid(d), 6.0 + i * 8.0)
	_embers(_mid(d), 34, 18.0)
	_burst(_mid(d), 26, Color(1.0, 0.55, 0.15), Color(1.0, 0.95, 0.6), 220.0)
	await wait(2)
	a.trail = false
	await _skid(d, dir * (10.0 if _hefty(d) else 30.0), 16, {"lean": -34})
	await wait(10)
	await _crit_end(a, d)


# ---- the star elf shaman ----

## The Great Bear, facing right with its back feet at (0, 0): the outline in order, nose first.
const BEAR_STARS := [Vector2(56, -27), Vector2(49, -37), Vector2(44, -42), Vector2(38, -38), Vector2(27, -42), Vector2(10, -36), Vector2(-3, -30), Vector2(-7, -21), Vector2(-3, -11),
	Vector2(-5, 0), Vector2(5, 0), Vector2(12, -16), Vector2(26, -17), Vector2(29, 0), Vector2(39, 0), Vector2(41, -19), Vector2(50, -21)]


## The Great Bear, in stars and the lines between them. p is where its back feet are, "rear"
## (radians) how far up on them it stands, "k" (0 to 1) how much of it has been drawn.
func _draw_starbear(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var a: float = e["life"]
	var k: float = e["k"]
	var dir: float = e["dir"]
	var pts := PackedVector2Array()
	for i in BEAR_STARS.size():
		var v: Vector2 = BEAR_STARS[i]
		# standing up, the front half turns about the back feet, and the paws come up to strike
		if i > 11 and i < 15:
			v += Vector2(12.0, -9.0) * float(e["rear"])
		if i != 9 and i != 10:
			v = v.rotated(-float(e["rear"]))
		pts.append(p + Vector2(v.x * dir, v.y) * float(e["size"]))
	var full := clampf(k * 2.0 - 1.0, 0.0, 1.0)
	if full > 0.0 and not Geometry2D.triangulate_polygon(pts).is_empty():
		L.draw_colored_polygon(pts, Color(0.3, 0.36, 0.95, 0.5 * full * a))
	var n := pts.size()
	for i in n:
		var f := clampf(k * n * 1.2 - i, 0.0, 1.0)
		if f <= 0.0:
			break
		L.draw_line(pts[i], pts[i].lerp(pts[(i + 1) % n], f), Color(0.55, 0.88, 1.0, 0.9 * a), 1.2)
	for i in n:
		if k * n * 1.2 < i:
			break
		var r := 1.6 + 0.7 * sin(e["age"] * 9.0 + i * 1.7) + (1.2 if i % 4 == 0 else 0.0)
		L.draw_line(pts[i] - Vector2(r * 1.7, 0), pts[i] + Vector2(r * 1.7, 0), Color(1.0, 0.96, 0.6, a), 1.0)
		L.draw_line(pts[i] - Vector2(0, r * 1.7), pts[i] + Vector2(0, r * 1.7), Color(1.0, 0.96, 0.6, a), 1.0)
		L.draw_circle(pts[i], r * 0.6, Color(1, 1, 1, a))
	if full > 0.0:
		var eye := pts[1].lerp(pts[15], 0.28)
		L.draw_circle(eye, 1.6, Color(1.0, 0.95, 0.45, a * full))


## Star elf shaman far critical: she joins up some stars, and it is the Great Bear, on its
## hind legs. It comes down on the foe with both paws.
func anim_the_great_bear(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	a.set_pose("cast_up")
	await _tween_dim(0.8, 6)
	var stand := Vector2(d.position.x - dir * 84.0, GROUND)
	var bear := _custom(_draw_starbear, stand, {"rear": 0.35, "k": 0.0, "dir": float(dir), "size": 1.25})
	sfx("shine", 1.0, 3.0)
	for i in 24:
		bear["k"] = (i + 1) / 24.0
		if i % 5 == 0:
			sfx("click", 1.5 + i * 0.03, 3.0)
		await wait(1)
	a.set_pose("cast", {"lean": 8})
	sfx("roar", 0.8, 3.0)
	for i in 10:
		bear["rear"] = lerpf(0.35, 0.95, sin((i + 1) / 10.0 * PI * 0.5))
		await wait(1)
	await wait(12)
	a.set_pose("cast", {"arm": 20, "sword": -10, "lean": 18, "stance": 10})
	d.reacting = true
	for i in 7:
		var f := (i + 1) / 7.0
		bear["rear"] = lerpf(0.95, -0.02, f * f)
		bear["p"] = stand + Vector2(dir * 40.0 * f, -10.0 * sin(f * PI))
		await wait(1)
	impact(a, d, true)
	sfx("boom", 0.7, 4.0)
	shake = 13.0
	flash = 0.3
	fx.append({"type": "claw", "p": _mid(d), "d": Vector2(dir * 0.4, 1).normalized(), "life": 1.0, "age": 0.0})
	_ring_fx(d.position + Vector2(0, -6), 10.0)
	_burst(_mid(d), 26, Color(0.55, 0.88, 1.0), Color(1.0, 0.96, 0.6), 200.0)
	_dust(d.position)
	await _stay_hurt(d, 14, {"lean": 34, "crouch": 9})
	# back to being stars
	bear["fade"] = 3.0
	for q: Vector2 in BEAR_STARS:
		fx.append({"type": "spark", "p": bear["p"] + Vector2(q.x * dir, q.y) * 1.25, "v": Vector2(rng.randf_range(-20, 20), -rng.randf_range(60, 170)), "col": Color(1.0, 0.96, 0.6), "life": 1.0, "age": 0.0})
	await _stay_hurt(d, 12, {"lean": 34, "crouch": 9})
	await _crit_end(a, d)


## A star small enough to hold, at p, "r" across, with rays that turn.
func _draw_littlestar(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var r: float = e["r"]
	var a: float = e["life"]
	for o in 2:
		var pts := PackedVector2Array()
		for i in 16:
			var q: float = r * ([3.0, 1.9][o] if i % 4 == 0 else ([1.7, 1.1][o] if i % 2 == 0 else 0.75))
			pts.append(p + Vector2.from_angle(i / 16.0 * TAU + e["age"] * (1.4 if o == 0 else -0.9)) * q)
		L.draw_colored_polygon(pts, Color(0.45, 0.72, 1.0, 0.65 * a) if o == 0 else Color(1.0, 0.93, 0.5, a))
	L.draw_circle(p, r * 0.7, Color(1, 1, 1, a))


## Star elf shaman close critical: she gives the foe a star, a very little one. All the light
## there is goes into it. Then it comes out.
func anim_little_star(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	a.set_pose("cast", {"arm": -10})
	var from := _whip_tip(a)
	var star := _custom(_draw_littlestar, from, {"r": 1.0})
	sfx("shine", 1.4)
	for i in 8:
		star["r"] = lerpf(1.0, 5.0, (i + 1) / 8.0)
		await wait(1)
	a.set_pose("cast", {"arm": 6, "sword": -30, "lean": 12, "arm2": 0})
	var to := _mid(d) + Vector2(-dir * 2, 0)
	for i in 15:
		var f := smoothstep(0.0, 1.0, (i + 1) / 15.0)
		star["p"] = from.lerp(to, f) + Vector2(0, -sin(f * PI) * 12.0)
		await wait(1)
	_light_hit(a, d)
	d.reacting = true
	d.set_pose("hurt", {"lean": 14, "crouch": 4})
	# everything goes in
	sfx("cast", 0.6, 4.0)
	for i in 22:
		var f := (i + 1) / 22.0
		dim = lerpf(0.6, 0.94, minf(1.0, f * 1.4))
		star["r"] = lerpf(5.0, 1.3, minf(1.0, f * 1.3))
		var v := Vector2.from_angle(rng.randf() * TAU)
		for k in 2:
			fx.append({"type": "spark", "p": to + v.rotated(k * 2.4) * rng.randf_range(24, 52), "v": -v.rotated(k * 2.4) * 230.0, "col": Color(0.55, 0.85, 1.0) if k == 0 else Color(1.0, 0.95, 0.6), "life": 1.0, "age": 0.0})
		await wait(1)
	await wait(6)
	a.set_pose("cast_up", {"lean": -12})
	impact(a, d, true)
	sfx("boom", 0.7, 5.0)
	flash = 1.0
	shake = 13.0
	star["fade"] = 3.2
	for i in 4:
		_ring_fx(to, 6.0 + i * 9.0)
	_burst(to, 34, Color(0.55, 0.85, 1.0), Color(1.0, 0.95, 0.6), 260.0)
	var x0 := d.position.x
	var far := 10.0 if _hefty(d) else 34.0
	for i in 18:
		var f := (i + 1) / 18.0
		star["r"] = lerpf(4.0, 20.0, sin(minf(1.0, f * 2.0) * PI * 0.5))
		dim = lerpf(0.94, 0.3, f)
		d.reacting = true
		d.position.x = clampf(x0 + dir * far * sin(f * PI * 0.5), 20.0, W - 20.0)
		d.set_pose("hurt", {"lean": -36})
		await wait(1)
	await wait(12)
	await _crit_end(a, d)


# ---- the green elf ----

## The green elf's arrow in flight, its point at p, along "ang".
func _draw_vinearrow(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var a: float = e["life"]
	var v := Vector2.from_angle(e["ang"])
	var n := v.orthogonal()
	L.draw_line(p - v * 21.0, p - v * 3.0, Color(0.16, 0.08, 0.04, a), 3.0)
	L.draw_line(p - v * 21.0, p - v * 3.0, Color(0.62, 0.4, 0.2, a), 1.2)
	L.draw_colored_polygon(PackedVector2Array([p, p - v * 5.0 + n * 2.2, p - v * 5.0 - n * 2.2]), Color(0.9, 0.95, 0.95, a))
	for s: float in [-1.0, 1.0]:
		L.draw_line(p - v * 19.0, p - v * 22.0 + n * s * 2.6, Color(0.95, 0.36, 0.55, a), 1.4)


## Looses an arrow from her bow along the way it points, and flies it to "to" at "speed" px a
## frame. Returns the arrow, still there, for whatever it hits.
func _loose_arrow(a: Fighter, to: Vector2, speed: float) -> Dictionary:
	var from := _whip_tip(a)
	a.set_pose("aim", {"arm": a.pose["arm"], "sword": a.pose["sword"], "draw": 0.0, "nock": false})
	sfx("arrow")
	var e := _custom(_draw_vinearrow, from, {"ang": (to - from).angle()})
	var n := maxi(3, int(from.distance_to(to) / speed))
	for i in n:
		e["p"] = from.lerp(to, (i + 1.0) / n)
		await wait(1)
	return e


## The degrees from level that aim at "to" from her bow, for the pose keys "arm" and "sword".
func _aim_at(a: Fighter, to: Vector2) -> float:
	var v := to - (a.position + Vector2(a.facing * 6.0, -24.0))
	return rad_to_deg(Vector2(v.x * a.facing, v.y).angle())


## A hornets' nest at p: a paper lantern in bands, with a hole; it hangs by "stem" px of
## stalk from a branch (none when 0). "buzz" is how many hornets are out of it.
func _draw_hornetnest(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var a: float = e["life"]
	var stem: float = e["stem"]
	if stem > 0.0:
		var y := p.y - 13.0 - stem
		L.draw_line(p + Vector2(0, -12), Vector2(p.x, y), Color(0.3, 0.2, 0.1, a), 2.0)
		L.draw_line(Vector2(p.x - 42.0, y - 5.0), Vector2(p.x + 8.0, y), Color(0.3, 0.2, 0.1, a), 5.0)
		L.draw_line(Vector2(p.x + 8.0, y), Vector2(p.x + 40.0, y - 6.0), Color(0.3, 0.2, 0.1, a), 3.0)
		for i in 9:
			L.draw_circle(Vector2(p.x - 38.0 + i * 9.5, y - 6.0 + (i * 5) % 7), 5.0, Color(0.2, 0.5, 0.24, a) if i % 2 == 0 else Color(0.32, 0.66, 0.3, a))
	if e["paper"]:
		for o: float in [1.6, 0.0]:
			for i in 6:
				var f := i / 5.0
				var r := 5.0 + 7.0 * sin((0.18 + f * 0.7) * PI)
				var c := Color(0.24, 0.14, 0.06, a) if o > 0.0 else (Color(0.86, 0.68, 0.4, a) if i % 2 == 0 else Color(0.7, 0.5, 0.28, a))
				L.draw_rect(Rect2(p.x - r - o, p.y - 12.0 + i * 4.0 - o, (r + o) * 2.0, 4.4 + o * 2.0), c)
		L.draw_circle(p + Vector2(0, 5), 2.8, Color(0.14, 0.07, 0.03, a))
	for i in int(e["buzz"]):
		var t0: float = e["age"] * (7.0 + i % 3) + i * 2.1
		var q := p + Vector2(cos(t0) * (14.0 + (i * 5) % 13), sin(t0 * 1.7) * 11.0 + (i % 5) * 3.0 - 4.0)
		L.draw_line(q - Vector2(1.6, 0), q + Vector2(1.6, 0), Color(0.1, 0.06, 0.04, a), 3.0)
		L.draw_line(q - Vector2(0.4, 0), q + Vector2(0.8, 0), Color(1.0, 0.82, 0.15, a), 2.0)
		if int(t0 * 6.0) % 2 == 0:
			L.draw_line(q, q + Vector2(-1, -2.6), Color(1, 1, 1, 0.8 * a), 1.0)


## Green elf far critical: the first arrow is not for the foe. It is for the stalk of the
## hornets' nest over their head. The second goes through both.
func anim_hornets_nest(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var hang := Vector2(d.position.x, 46.0)
	var nest := _custom(_draw_hornetnest, hang + Vector2(0, -60), {"stem": 14.0, "buzz": 3, "paper": true})
	var stalk := hang + Vector2(0, -18)
	var up_at := _aim_at(a, stalk)
	for i in 14:
		var f := smoothstep(0.0, 1.0, (i + 1) / 14.0)
		nest["p"] = hang + Vector2(0, -60.0 * (1.0 - f))
		a.set_pose("aim", {"arm": up_at, "sword": up_at, "draw": f, "lean": -10})
		await wait(1)
	await wait(5)
	var one := await _loose_arrow(a, stalk, 13.0)
	one["v"] = Vector2.from_angle(one["ang"]) * 700.0
	one["fade"] = 4.0
	nest["stem"] = 0.0
	sfx("click", 0.8, 5.0)
	# on the foe's head: on, not next to
	var crown := Vector2(d.position.x, d.position.y - 42.0 - _tall(d) * 1.3)
	for i in 9:
		var f := (i + 1) / 9.0
		nest["p"] = hang.lerp(crown, f * f)
		if i == 2:
			a.set_pose("ready", {"draw": 0.0, "nock": false, "arm2": 170})
		await wait(1)
	_light_hit(a, d)
	sfx("thud", 1.3, 3.0)
	d.reacting = true
	nest["buzz"] = 16
	var mark := _aim_at(a, crown)
	for i in 30:
		var s := sin(i * 0.9)
		d.set_pose("hurt", {"lean": s * 14.0, "arm": -60.0 + s * 30.0, "crouch": 3})
		nest["p"] = crown + Vector2(d.facing * s * 4.0, absf(s) * 1.5)
		if i % 9 == 4:
			_light_hit(a, d)
		if i >= 9:
			a.set_pose("aim", {"arm": mark, "sword": mark, "draw": minf(1.0, (i - 8) / 10.0)})
		if i == 22:
			a.glint = 1.0
		await wait(1)
	var two := await _loose_arrow(a, crown, 17.0)
	impact(a, d, true)
	sfx("boom", 1.2, 1.0)
	shake = 10.0
	two["v"] = Vector2.from_angle(two["ang"]) * 420.0
	two["fade"] = 3.0
	nest["paper"] = false
	nest["fade"] = 1.0
	_streak_fx(crown, 80.0)
	_burst(crown, 26, Color(0.86, 0.68, 0.4), Color(1.0, 0.82, 0.2), 180.0)
	await wait(2)
	await _skid(d, dir * (8.0 if _hefty(d) else 24.0), 16, {"lean": -34})
	nest["fade"] = 4.0
	a.set_pose("ready")
	await wait(10)
	await _crit_end(a, d)


## A flytrap as big as a door, grown out of the ground at p: "k" (0 to 1) how much of it,
## "shut" (0 to 1) how far its two leaves have closed. "near" draws the leaf in front.
func _draw_flytrap(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var a: float = e["life"]
	var k: float = e["k"]
	var shut: float = e["shut"]
	var w: float = float(e["w"]) * k
	if w < 3.0:
		return
	for side: float in [-1.0, 1.0]:
		# each leaf is a half moon, hinged at the ground, leaning out until it shuts
		var lean := side * lerpf(1.05, 0.1, shut)
		var ax := Vector2(sin(lean), -cos(lean))
		var out := ax.orthogonal() * -side
		var root := p + Vector2(side * 3.0, 3.0)
		var tall: float = float(e["h"]) * k
		var belly := lerpf(0.2, 0.5, shut) * w
		var back_edge := PackedVector2Array()
		var lip := PackedVector2Array()
		for i in 9:
			var f := i / 8.0
			back_edge.append(root + ax * tall * f + out * -sin(f * PI) * belly)
			lip.append(root + ax * tall * f + out * sin(f * PI) * belly * 0.25 * (1.0 - shut))
		if e["near"]:
			var leaf := back_edge.duplicate()
			var rev := lip.duplicate()
			rev.reverse()
			leaf.append_array(rev)
			if not Geometry2D.triangulate_polygon(leaf).is_empty():
				L.draw_colored_polygon(leaf, Color(0.24, 0.56, 0.24, a))
			L.draw_polyline(back_edge, Color(0.08, 0.22, 0.1, a), 2.0)
			for i in 3:
				L.draw_line(root.lerp(back_edge[3 + i * 2], 0.2), back_edge[3 + i * 2], Color(0.5, 0.8, 0.36, a), 1.0)
			for i in 8:
				var q := lip[i].lerp(lip[i + 1], 0.5)
				var tooth := q + (out * 8.0 + ax * 3.0) * (0.6 + 0.4 * sin((i + 0.5) / 8.0 * PI))
				L.draw_colored_polygon(PackedVector2Array([lip[i], tooth, lip[i + 1]]), Color(0.98, 0.97, 0.8, a))
		else:
			var gum := back_edge.duplicate()
			var rev := PackedVector2Array()
			for i in 9:
				var f := (8 - i) / 8.0
				rev.append(root + ax * tall * f + out * sin(f * PI) * belly * 0.7)
			gum.append_array(rev)
			if not Geometry2D.triangulate_polygon(gum).is_empty():
				L.draw_colored_polygon(gum, Color(0.86, 0.2, 0.38, a))


## Green elf close critical: an arrow into the ground between the foe's feet. She does not
## miss: there was a seed on it.
func anim_flytrap(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var wide := 40.0 + d.front_pad * 1.6 + (14.0 if _hefty(d) else 0.0)
	# room for it: a hop back, with the arrow already on the string
	var x1 := clampf(d.position.x - dir * (wide + 26.0), 16.0, W - 16.0)
	if (x1 - a.position.x) * dir < -4.0:
		var x0 := a.position.x
		for i in 12:
			var f := (i + 1) / 12.0
			a.position = Vector2(lerpf(x0, x1, f), GROUND - sin(f * PI) * 16.0)
			a.set_pose("jump", {"lean": -14, "arm": 20, "sword": 24, "draw": f})
			await wait(1)
		a.position.y = GROUND
		_dust(a.position)
	var at := Vector2(d.position.x, GROUND)
	var down := _aim_at(a, at)
	a.set_pose("aim", {"arm": down, "sword": down})
	a.glint = 0.8
	await wait(7)
	var seed_arrow := await _loose_arrow(a, at + Vector2(-dir * 4.0, 1.0), 14.0)
	sfx("thud", 1.6, 2.0)
	_earth_burst(at.x, 8)
	seed_arrow["fade"] = 2.0
	d.reacting = true
	var h := 58.0 + _tall(d) * 1.2
	var trap := [_custom_back(_draw_flytrap, at, {"k": 0.0, "shut": 0.0, "w": wide, "h": h, "near": false}), _custom(_draw_flytrap, at, {"k": 0.0, "shut": 0.0, "w": wide, "h": h, "near": true})]
	sfx("water", 0.8, 2.0)
	for i in 11:
		var f := (i + 1) / 11.0
		for q: Dictionary in trap:
			q["k"] = sin(f * PI * 0.5) * (1.0 + 0.12 * sin(f * PI))
		if i % 3 == 0:
			_earth_burst(at.x, 4)
			shake = 2.0
		await wait(1)
	a.set_pose("ready", {"draw": 0.0, "nock": false, "lean": 0})
	await wait(15)
	for i in 3:
		for q: Dictionary in trap:
			q["shut"] = (i + 1) / 3.0
		await wait(1)
	impact(a, d, true)
	sfx("leech", 0.6, 5.0)
	sfx("boom", 1.1, 2.0)
	shake = 12.0
	_bite_fx(d)
	_burst(_mid(d), 20, Color(0.5, 0.9, 0.35), Color(1.0, 0.45, 0.6), 160.0)
	# it has a chew
	for i in 21:
		d.reacting = true
		d.set_pose("hurt", {"lean": sin(i * 1.0) * 12.0, "crouch": 4})
		for q: Dictionary in trap:
			q["shut"] = 1.0 - 0.22 * maxf(0.0, sin(i * 0.9 - 1.4))
		if i % 7 == 6:
			sfx("leech", 0.9, 0.0)
			shake = 3.0
		await wait(1)
	for i in 8:
		for q: Dictionary in trap:
			q["shut"] = 1.0 - (i + 1) / 8.0
			q["fade"] = 4.0
		d.set_pose("hurt", {"lean": 26, "crouch": 7})
		await wait(1)
	await wait(6)
	await _crit_end(a, d)


# ---- the yuki-onna ----

## A whiteout: the whole picture gone to driving snow, "k" (0 to 1) of the way; and her face
## in it, as big as a hill, "face" (0 to 1) of the way out, her eyes on the one at "look".
func _draw_whiteout(L: CanvasItem, e: Dictionary) -> void:
	var k: float = e["k"] * e["life"]
	var dir: float = e["dir"]
	if k <= 0.0:
		return
	L.draw_rect(Rect2(0, 0, W, 224), Color(0.86, 0.93, 1.0, 0.9 * k))
	var a: float = float(e["face"]) * k
	if a > 0.0:
		var c := Vector2(e["p"].x, 74.0)
		var hair := Color(0.1, 0.11, 0.2, a)
		# the hair: two curtains and a straight fringe
		L.draw_colored_polygon(PackedVector2Array([c + Vector2(-34, -52), c + Vector2(34, -52), c + Vector2(46, -30), c + Vector2(52, 60), c + Vector2(34, 74), c + Vector2(28, -14), c + Vector2(-28, -14), c + Vector2(-34, 74), c + Vector2(-52, 60), c + Vector2(-46, -30)]), hair)
		L.draw_colored_polygon(PackedVector2Array([c + Vector2(-29, -20), c + Vector2(29, -20), c + Vector2(28, 14), c + Vector2(17, 36), c + Vector2(0, 46), c + Vector2(-17, 36), c + Vector2(-28, 14)]), Color(0.97, 0.99, 1.0, a))
		L.draw_colored_polygon(PackedVector2Array([c + Vector2(-32, -34), c + Vector2(32, -34), c + Vector2(30, -9), c + Vector2(-30, -9)]), hair)
		for s: float in [-1.0, 1.0]:
			var m := c + Vector2(s * 13.5, 4.0)
			var open: float = e["eyes"]
			if open > 0.1:
				L.draw_colored_polygon(PackedVector2Array([m + Vector2(-8, 0), m + Vector2(0, -4.5 * open), m + Vector2(8, 0), m + Vector2(0, 4.0 * open)]), Color(0.3, 0.55, 0.95, a))
				L.draw_circle(m + Vector2(dir * 2.0, 0.5), 2.6 * open, Color(0.05, 0.08, 0.25, a))
				L.draw_circle(m + Vector2(dir * 2.0 - 1.0, -0.6), 0.9, Color(1, 1, 1, a))
			L.draw_line(m + Vector2(-9, 0.5), m + Vector2(0, -4.5 * open), Color(0.1, 0.11, 0.2, a), 1.6)
			L.draw_line(m + Vector2(0, -4.5 * open), m + Vector2(9, 0.5), Color(0.1, 0.11, 0.2, a), 1.6)
		L.draw_colored_polygon(PackedVector2Array([c + Vector2(-6, 27), c + Vector2(-2, 24.5), c + Vector2(0, 25.5), c + Vector2(2, 24.5), c + Vector2(6, 27), c + Vector2(0, 30.0 + 2.0 * float(e["blow"]))]), Color(0.28, 0.45, 0.82, a))
	for i in 46:
		var sp := 260.0 + (i % 5) * 90.0
		var x := fposmod(i * 67.0 + e["age"] * sp * dir, W + 40.0) - 20.0
		var y := fposmod(i * 41.0 + e["age"] * (30.0 + i % 7 * 9.0), 170.0)
		L.draw_line(Vector2(x, y), Vector2(x - dir * (6.0 + i % 4 * 3.0), y - 1.4), Color(1, 1, 1, minf(1.0, k * 1.6)), 1.0 + (i % 3) * 0.6)


## Yuki-onna far critical: the snow comes in sideways until there is nothing else, and she is
## gone. Then she opens her eyes: she is the snow. She breathes out.
func anim_whiteout(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	a.set_pose("cast_up", {"arm": -80, "arm2": -100, "lean": -8, "hair": 5})
	var snow := _custom(_draw_whiteout, Vector2(clampf(d.position.x - dir * 34.0, 58.0, W - 58.0), 0), {"k": 0.0, "face": 0.0, "eyes": 0.0, "blow": 0.0, "dir": float(dir)})
	sfx("wind", 0.8, 5.0)
	for i in 18:
		var f := (i + 1) / 18.0
		snow["k"] = f * 0.86
		a.alpha = 1.0 - clampf(f * 1.6 - 0.5, 0.0, 1.0)
		await wait(1)
	for i in 12:
		snow["face"] = (i + 1) / 12.0
		await wait(1)
	sfx("cast", 0.6, 3.0)
	for i in 6:
		snow["eyes"] = (i + 1) / 6.0
		await wait(1)
	await wait(18)
	snow["blow"] = 1.0
	sfx("wind", 0.6, 7.0)
	d.reacting = true
	for i in 9:
		for n in 6:
			fx.append({"type": "spark", "p": Vector2(snow["p"].x, 101) + Vector2(rng.randf_range(-6, 6), 0), "v": Vector2(dir * rng.randf_range(100, 480), rng.randf_range(20, 170)), "col": ICE_MID if n % 2 == 0 else Color.WHITE, "life": 1.0, "age": 0.0})
		d.set_pose("hurt", {"lean": -8 - i * 2, "hair": 6})
		await wait(1)
	impact(a, d, true)
	sfx("boom", 0.8, 2.0)
	sfx("ward", 0.8, 3.0)
	shake = 11.0
	snow["fade"] = 2.6
	for i in 12:
		var v := Vector2.from_angle(rng.randf() * TAU)
		_custom(_draw_shard, _mid(d) + v * 6.0, {"v": v * rng.randf_range(60, 150) + Vector2(dir * 50.0, 0), "ang": v.angle(), "len": rng.randf_range(7, 13), "fade": 2.0})
	# she was beside them all along
	a.position.x = clampf(d.position.x - dir * (34.0 + d.front_pad), 16.0, W - 16.0)
	a.set_pose("cast", {"lean": 14})
	var x0 := d.position.x
	for i in 18:
		var f := (i + 1) / 18.0
		a.alpha = minf(1.0, f * 1.6)
		d.reacting = true
		d.position.x = clampf(x0 + dir * (8.0 if _hefty(d) else 26.0) * sin(f * PI * 0.5), 20.0, W - 20.0)
		d.set_pose("hurt", {"lean": -32})
		if i % 5 == 0:
			_snow(d.position)
		await wait(1)
	await wait(10)
	await _crit_end(a, d)


## Yuki-onna close critical: she drifts up close enough for a kiss and breathes on them
## instead. The frost climbs. She taps it with one finger, to see if it is done.
func anim_cold_kiss(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var frozen := d.frozen  # already ice: leave that to Freeze
	var x0 := a.position.x
	var x1 := clampf(d.position.x - dir * (24.0 + d.front_pad), 16.0, W - 16.0)
	for i in 12:
		a.position.x = lerpf(x0, x1, smoothstep(0.0, 1.0, (i + 1) / 12.0))
		a.set_pose("run", {"lean": 14, "arm": 40, "arm2": 60})
		await wait(1)
	d.reacting = true
	var mouth := {"lean": 20, "arm": 60, "arm2": 40, "nod": 6}
	a.set_pose("cast", mouth)
	sfx("wind", 1.3, 3.0)
	var from := a.position + Vector2(dir * 13.0, -34.0)
	d.set_pose("hurt", {"lean": -6})
	for i in 28:
		var f := (i + 1) / 28.0
		for n in 3:
			fx.append({"type": "spark", "p": from, "v": Vector2(dir * rng.randf_range(80, 260), rng.randf_range(-50, 110)), "col": Color.WHITE if n > 0 else ICE_MID, "life": 1.0, "age": 0.0})
		if not frozen:
			d.ice = f * 0.96
		if i % 7 == 0:
			fx.append({"type": "rockspike", "x": d.position.x + rng.randf_range(-13, 13), "h": 10.0 + 14.0 * f, "w": 6.0, "lean": rng.randf_range(-4, 4), "col": Color(0.74, 0.93, 1.0), "life": 1.0, "age": 0.0})
			sfx("click", 1.3 + f, 0.0)
		await wait(1)
	# stock still, white from head to foot
	a.set_pose("cast", {"lean": 2, "arm": -30})
	await wait(15)
	a.set_pose("cast", {"lean": 10, "arm": -4, "ext": 2.0})
	sfx("click", 2.0, 6.0)
	_ring_fx(_whip_tip(a), 3.0)
	await wait(5)
	if not frozen:
		d.ice = 0.0
	impact(a, d, true)
	sfx("ward", 0.7, 6.0)
	sfx("boom", 1.2, 1.0)
	shake = 11.0
	for i in 16:
		var v := Vector2.from_angle(rng.randf() * TAU)
		_custom(_draw_shard, _mid(d) + Vector2(v.x * 8.0, v.y * 16.0), {"v": v * rng.randf_range(70, 170), "ang": v.angle(), "len": rng.randf_range(8, 15), "fade": 2.0})
	_burst(_mid(d), 26, ICE_LIT, ICE_MID, 200.0)
	_snow(d.position)
	await wait(2)
	await _skid(d, dir * (6.0 if _hefty(d) else 22.0), 16, {"lean": -30})
	await wait(12)
	await _crit_end(a, d)


# ---- batch 5: horse bodies ----

## Gallops a rider to x at speed, in pose n with "gallop" on, plus extra; a thud of hooves
## every few strides.
func _gallop_to(a: Fighter, x: float, speed: float, n := "ready", extra: Dictionary = {}) -> void:
	var k := 0
	var q := extra.duplicate()
	q["gallop"] = true
	while absf(x - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, x, speed)
		a.set_pose(n, q)
		if k % 8 == 0:
			sfx("thud", 0.8, -4.0)
		k += 1
		await wait(1)


## Halberd warlord far critical: a gallop in with the halberd wheeling over his head, and at
## the end of it one great flat sweep of the crescent at full stretch.
func anim_unmatched_rider(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.trail = true
	var stop := clampf(d.position.x - dir * (_reach(a, d) - 2.0), 20.0, W - 20.0)
	var k := 0
	while absf(stop - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, stop, 7.0)
		a.set_pose("ready", {"gallop": true, "arm": -84, "sword": wrapf(k * 38.0, -180.0, 180.0), "echo": 1, "lean": -4})
		if k % 7 == 0:
			sfx("whoosh", 0.8 + (k % 3) * 0.1)
		k += 1
		await wait(1)
	# drawn right back, the whole length of it behind him
	a.set_pose("windup", {"arm": -150, "sword": 170, "lean": -10})
	a.glint = 1.0
	await wait(14)
	sfx("whoosh", 0.6, 4.0)
	for i in 4:
		var f := (i + 1) / 4.0
		a.set_pose("slash", {"arm": lerpf(-150.0, 10.0, f), "sword": lerpf(170.0, 6.0, f), "lean": 20.0 * f, "echo": 2})
		await wait(1)
	_arc(a, -170, 20, 44, Color(1.0, 0.6, 0.4))
	impact(a, d, true)
	sfx("boom", 0.9, 2.0)
	shake = 12.0
	_burst(_mid(d), 18, Color(1.0, 0.5, 0.3), Color(1.0, 0.9, 0.6), 190.0)
	a.trail = false
	await _skid(d, dir * (8.0 if _hefty(d) else 22.0), 16, {"lean": -30})
	await wait(10)
	await _crit_end(a, d)


## Halberd warlord close critical: a jab, then the crescent hooks in behind the foe and drags
## them onto the point.
func anim_crescent_hook(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _gallop_to(a, clampf(d.position.x - dir * (_reach(a, d) - 4.0), 20.0, W - 20.0), 6.0)
	a.set_pose("thrust_wind")
	await wait(5)
	a.set_pose("thrust", {"echo": 1})
	_light_hit(a, d)
	d.reacting = true
	d.set_pose("hurt", {"lean": -18})
	await wait(8)
	# reach past them, and haul back with the crescent
	a.set_pose("thrust", {"arm": -10, "sword": -8, "ext": 3})
	await wait(5)
	sfx("swing1", 0.7)
	var x0 := d.position.x
	var pull := 0.0 if _hefty(d) else 10.0
	for i in 8:
		var f := (i + 1) / 8.0
		a.set_pose("thrust_wind", {"lean": -8.0 * f})
		d.reacting = true
		d.position.x = x0 - dir * pull * smoothstep(0.0, 1.0, f)
		d.set_pose("hurt", {"lean": 24})
		await wait(1)
	a.glint = 1.0
	await wait(10)
	a.set_pose("thrust", {"echo": 2, "lean": 16})
	_streak_fx(_mid(d) + Vector2(-dir * 10, 0), 44.0)
	impact(a, d, true)
	sfx("boom", 1.0, 2.0)
	shake = 10.0
	_burst(_mid(d), 14, Color(1.0, 0.45, 0.3), Color(1.0, 0.85, 0.5), 160.0)
	await _stay_hurt(d, 18, {"lean": -32, "crouch": 6})
	await wait(6)
	await _crit_end(a, d)


## Iron pagoda far critical: the slow iron horse comes on at a trot that shakes the ground,
## the mace high all the way, and nothing about it hurries until the mace comes down.
func anim_iron_tide(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var stop := clampf(d.position.x - dir * (_reach(a, d) - 4.0), 20.0, W - 20.0)
	var k := 0
	while absf(stop - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, stop, 4.5)
		a.set_pose("crit_ready", {"gallop": true, "lean": 8})
		if k % 9 == 0:
			sfx("thud", 0.6, 3.0)
			sfx("armor", 0.7, -6.0)
			shake = 3.0
			_dust(a.position + Vector2(dir * 12, 0))
		k += 1
		await wait(1)
	a.set_pose("crit_ready", {"lean": 4})
	a.glint = 1.0
	await wait(12)
	a.set_pose("windup", {"lean": -8})
	await wait(5)
	a.set_pose("slash", {"lean": 20, "echo": 2})
	_arc(a, -120, 70, 34, Color(0.82, 0.84, 0.95))
	impact(a, d, true)
	sfx("boom", 0.7, 3.0)
	sfx("armor", 0.6, 2.0)
	shake = 14.0
	_burst(_mid(d), 14, Color(0.7, 0.72, 0.8), Color(1.0, 0.9, 0.6), 170.0)
	_dust(d.position)
	await _skid(d, dir * (6.0 if _hefty(d) else 26.0), 16, {"lean": -30})
	await wait(8)
	await _crit_end(a, d)


## Iron pagoda close critical: a backhand with the mace to stagger, then the armoured horse
## rears over the foe and comes down, hooves and mace together.
func anim_pagoda_falls(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _gallop_to(a, clampf(d.position.x - dir * (_reach(a, d) - 8.0), 20.0, W - 20.0), 5.0)
	a.set_pose("lowwind")
	await wait(4)
	a.set_pose("slash_up", {"echo": 1})
	_arc(a, 80, -60, 30, Color(0.82, 0.84, 0.95))
	_light_hit(a, d)
	sfx("armor", 0.9)
	d.reacting = true
	d.set_pose("hurt", {"lean": -16})
	await wait(5)
	for i in 10:
		var f := (i + 1) / 10.0
		a.set_pose("crit_ready", {"rear": -32.0 * sin(f * PI * 0.5)})
		d.reacting = true
		await wait(1)
	a.glint = 1.0
	sfx("charge", 0.7)
	await wait(14)
	for i in 4:
		var f := (i + 1) / 4.0
		a.set_pose("slash", {"rear": -32.0 * (1.0 - f), "echo": 2})
		await wait(1)
	impact(a, d, true)
	sfx("boom", 0.6, 4.0)
	shake = 15.0
	_dust(d.position)
	_dust(a.position + Vector2(dir * 14, 0))
	_burst(_mid(d) + Vector2(0, 8), 16, Color(0.7, 0.72, 0.8), Color(0.75, 0.62, 0.42), 150.0)
	await _stay_hurt(d, 20, {"lean": 30, "crouch": 10})
	await wait(4)
	await _crit_end(a, d)


## Flail rider far critical: he comes on at the gallop with the morning star whirling over his
## head, faster at every stride, and lets the whole weight of it fall at the end.
func anim_wrecking_ball(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.trail = true
	var stop := clampf(d.position.x - dir * (_reach(a, d) - 2.0), 20.0, W - 20.0)
	var ang := -90.0
	var k := 0
	while absf(stop - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, stop, 7.0)
		ang += 34.0 + k * 0.8
		a.set_pose("ready", {"gallop": true, "arm": -84, "sword": -90, "chain": ang, "echo": 1})
		if k % 8 == 0:
			sfx("whoosh", 0.9 + k * 0.01)
		k += 1
		await wait(1)
	a.glint = 1.0
	for i in 14:
		ang += 48.0
		a.set_pose("ready", {"arm": -88, "sword": -90, "chain": ang, "echo": 2, "lean": -6})
		if i % 5 == 0:
			sfx("whoosh", 1.2)
		await wait(1)
	var aim := _fig_pt(a, _mid(d) + Vector2(0, -6))
	for i in 4:
		var f := (i + 1) / 4.0
		a.set_pose("slash", {"arm": lerpf(-88.0, 30.0, f), "sword": lerpf(-90.0, 24.0, f), "aim": aim, "reach": f, "echo": 2, "lean": 14.0 * f})
		await wait(1)
	impact(a, d, true)
	sfx("boom", 0.8, 3.0)
	shake = 13.0
	_sparks(_mid(d), dir, 8)
	_burst(_mid(d), 12, Color(0.7, 0.72, 0.8), Color(1.0, 0.85, 0.3), 170.0)
	a.trail = false
	await _stay_hurt(d, 18, {"lean": 32, "crouch": 8})
	a.set_pose("slash", {"lean": 10})
	await wait(6)
	await _crit_end(a, d)


## Flail rider close critical: a flick of the ball into the foe, then it goes up and right
## round over his head in one big circle, and comes down on top of them.
func anim_round_the_head(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _gallop_to(a, clampf(d.position.x - dir * (_reach(a, d) - 4.0), 20.0, W - 20.0), 6.0)
	var aim := _fig_pt(a, _mid(d))
	a.set_pose("slash", {"aim": aim, "reach": 1.0, "echo": 1})
	_light_hit(a, d)
	sfx("hit2", 1.1)
	d.reacting = true
	d.set_pose("hurt", {"lean": -16})
	await wait(6)
	a.trail = true
	sfx("whoosh", 0.8, 3.0)
	for i in 16:
		var f := (i + 1) / 16.0
		a.set_pose("ready", {"arm": -80, "sword": -90, "chain": lerpf(30.0, -330.0, f), "echo": 2, "lean": -6})
		if i == 10:
			a.glint = 1.0
		await wait(1)
	a.set_pose("windup", {"chain": -100.0, "lean": -8})
	await wait(8)
	var top := _fig_pt(a, d.position + Vector2(0, -36 - _tall(d)))
	for i in 4:
		var f := (i + 1) / 4.0
		a.set_pose("slash", {"aim": top.lerp(aim, f), "reach": 1.0, "echo": 2, "lean": 16.0 * f})
		await wait(1)
	impact(a, d, true)
	sfx("boom", 0.7, 3.0)
	shake = 13.0
	_burst(_mid(d) + Vector2(0, -10), 16, Color(0.7, 0.72, 0.8), Color(1.0, 0.85, 0.3), 160.0)
	a.trail = false
	await _stay_hurt(d, 20, {"lean": 20, "crouch": 10})
	await wait(4)
	await _crit_end(a, d)


## Charioteer far critical: the horse flat out, the wheel blades a blur and the dust going up
## behind, the spear up for the throw-down; the horse barges into the foe and the spear follows.
func anim_scythe_run(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.trail = true
	var stop := clampf(d.position.x - dir * (_reach(a, d) - 12.0), 20.0, W - 20.0)
	var k := 0
	while absf(stop - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, stop, 8.0)
		a.set_pose("crit_ready", {"gallop": true, "arm": -100, "sword": 14, "lean": 6})
		if k % 3 == 0:
			_dust(a.position + Vector2(-dir * 8, 0))
		if k % 6 == 0:
			sfx("thud", 0.8, -2.0)
		if k % 9 == 4:
			sfx("whoosh", 1.3, -4.0)
		k += 1
		await wait(1)
	_light_hit(a, d)
	sfx("thud", 0.6, 4.0)
	shake = 6.0
	d.reacting = true
	d.set_pose("hurt", {"lean": -24})
	a.set_pose("crit_ready", {"gallop": true, "arm": -100, "sword": 14})
	a.glint = 1.0
	await wait(12)
	a.set_pose("thrust", {"arm": 20, "sword": 22, "echo": 2, "lean": 12})
	_streak_fx(_mid(d) + Vector2(-dir * 10, -4), 44.0)
	impact(a, d, true)
	sfx("boom", 0.9, 2.0)
	shake = 11.0
	_burst(_mid(d), 16, Color(1.0, 0.75, 0.35), Color(1.0, 0.95, 0.7), 170.0)
	a.trail = false
	await _skid(d, dir * (6.0 if _hefty(d) else 24.0), 16, {"lean": -32})
	await wait(8)
	await _crit_end(a, d)


## Charioteer close critical: the horse rears in the traces and strikes out with its hooves,
## and while the foe reels the spear comes down over its head.
func anim_rearing_team(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _gallop_to(a, clampf(d.position.x - dir * (_reach(a, d) - 10.0), 20.0, W - 20.0), 6.0)
	sfx("charge", 0.8)
	for i in 10:
		var f := (i + 1) / 10.0
		a.set_pose("ready", {"rear": -34.0 * sin(f * PI * 0.5), "arm": -60, "sword": 10})
		await wait(1)
	for i in 2:
		_light_hit(a, d)
		sfx("thud", 1.0 + i * 0.1, 2.0)
		d.reacting = true
		d.set_pose("hurt", {"lean": -14.0 - i * 8.0})
		for j in 5:
			a.set_pose("ready", {"rear": -34.0 + (4.0 if j < 2 else 0.0), "arm": -80, "sword": 12})
			await wait(1)
	a.set_pose("crit_ready", {"rear": -20.0, "arm": -110, "sword": 20})
	a.glint = 1.0
	await wait(12)
	a.set_pose("thrust", {"rear": 0.0, "arm": 24, "sword": 30, "echo": 2, "lean": 12})
	_dust(a.position + Vector2(dir * 26, 0))
	_streak_fx(_mid(d) + Vector2(-dir * 8, -6), 40.0)
	impact(a, d, true)
	sfx("boom", 0.9, 2.0)
	shake = 11.0
	_burst(_mid(d), 14, Color(1.0, 0.75, 0.35), Color(1.0, 0.95, 0.7), 160.0)
	await _stay_hurt(d, 20, {"lean": -30, "crouch": 8})
	await wait(4)
	await _crit_end(a, d)


## Centaur knight far critical: three great strides and a leap, the hammer up over his helm
## at the top of it, and down with him on landing; the ground cracks round the foe.
func anim_thunder_hooves(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var x1 := clampf(d.position.x - dir * (_reach(a, d) - 6.0), 20.0, W - 20.0)
	var xj := x1 - dir * 46.0
	if (xj - a.position.x) * dir > 0.0:
		await _gallop_to(a, xj, 7.0, "ready", {"lean": 8})
	a.trail = true
	sfx("whoosh", 0.7, 2.0)
	var x0 := a.position.x
	for i in 20:
		var f := (i + 1) / 20.0
		a.position = Vector2(lerpf(x0, x1, f), GROUND - sin(f * PI) * 34.0)
		a.set_pose("crit_ready", {"gallop": f < 0.3, "rear": -14.0 * (1.0 - f), "lean": -6})
		if i == 8:
			a.glint = 1.0
		await wait(1)
	a.position.y = GROUND
	a.set_pose("slash", {"echo": 2, "lean": 22})
	_arc(a, -120, 70, 34, Color(0.8, 0.88, 1.0))
	impact(a, d, true)
	sfx("boom", 0.6, 4.0)
	shake = 15.0
	for i in 4:
		fx.append({"type": "rockspike", "x": d.position.x + dir * (i * 9.0 - 10.0), "h": 22.0 - i * 4.0, "w": 8.0, "lean": dir * 8.0, "col": Color(0.6, 0.54, 0.46) if i % 2 == 0 else Color(0.5, 0.45, 0.38), "life": 1.0, "age": 0.0})
	_dust(d.position)
	_dust(a.position)
	a.trail = false
	await _stay_hurt(d, 20, {"lean": 32, "crouch": 10})
	await wait(6)
	await _crit_end(a, d)


## Centaur knight close critical: a punch with the shield, then the hammer goes right round
## behind him and comes up underneath the foe, off their feet if they are light enough.
func anim_shield_and_hammer(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _gallop_to(a, clampf(d.position.x - dir * (_reach(a, d) - 8.0), 20.0, W - 20.0), 6.0)
	a.set_pose("ready", {"arm2": 0, "lean": 18, "arm": 80, "sword": -150})
	_light_hit(a, d)
	sfx("armor", 0.8, 2.0)
	d.reacting = true
	d.set_pose("hurt", {"lean": -20})
	await wait(8)
	a.trail = true
	sfx("whoosh", 0.7, 3.0)
	for i in 12:
		var f := (i + 1) / 12.0
		a.set_pose("ready", {"arm": lerpf(80.0, 150.0, f), "sword": lerpf(-150.0, 170.0, f), "arm2": 40, "lean": lerpf(18.0, -6.0, f), "echo": 1})
		await wait(1)
	a.set_pose("lowwind", {"lean": -4})
	a.glint = 1.0
	await wait(10)
	a.set_pose("slash_up", {"echo": 2, "lean": -10})
	_arc(a, 110, -80, 36, Color(0.8, 0.88, 1.0))
	impact(a, d, true)
	sfx("boom", 0.8, 3.0)
	shake = 12.0
	_burst(_mid(d), 16, Color(0.8, 0.88, 1.0), Color(1.0, 0.9, 0.5), 170.0)
	a.trail = false
	var lift := 0.0 if _hefty(d) else 26.0
	var x0 := d.position.x
	for i in 20:
		var f := (i + 1) / 20.0
		d.reacting = true
		d.position = Vector2(clampf(x0 + dir * 14.0 * f, 20.0, W - 20.0), GROUND - sin(f * PI) * lift)
		d.set_pose("hurt", {"lean": -34})
		await wait(1)
	d.position.y = GROUND
	_dust(d.position)
	await wait(6)
	await _crit_end(a, d)


# ---- the sling rider ----

## Sling rider's shot: the sling whirls over his head, the arm whips through, and the stone
## goes from where the pouch is.
func _horse_sling(a: Fighter, d: Fighter, outcome: String) -> void:
	var dir := a.facing
	a.set_pose("aim", {"whirl": 0.6})
	await wait(8)
	a.set_pose("aim", {"whirl": 1.0})
	await wait(8)
	a.set_pose("release")
	var p1 := _head_pt(a, d)
	if outcome == "miss":
		_dodge(d, _away(a, d))
		p1 = d.position + Vector2(dir * 26, -14)
	sfx("throw")
	await _stone_fly(_whip_tip(a), p1, 9.0, 6.0, false)
	if outcome != "miss":
		impact(a, d, false)
	await wait(12)
	a.set_pose("ready")
	await wait(6)


## Sling rider far critical: off at the gallop, the sling going round faster with every stride,
## and the stone let go at full tilt, the whole speed of the horse behind it.
## (exchange() plays the crit charge-up before a ranged critical and fades back after.)
func anim_running_shot(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var x1 := clampf(a.position.x + dir * 34.0, 20.0, W - 20.0)
	if absf(d.position.x - x1) < _reach(a, d) + 20.0:
		x1 = a.position.x
	var x0 := a.position.x
	for i in 26:
		var f := (i + 1) / 26.0
		a.position.x = lerpf(x0, x1, f)
		a.set_pose("aim", {"gallop": true, "whirl": 0.4 + f * 1.8, "lean": -4.0})
		if i % 6 == 0:
			sfx("whoosh", 0.8 + f * 0.6)
		if i % 4 == 0:
			_dust(a.position + Vector2(-dir * 8, 0))
		await wait(1)
	a.glint = 1.0
	a.set_pose("aim", {"gallop": true, "whirl": 2.4, "lean": -10})
	await wait(8)
	a.set_pose("release", {"gallop": true, "lean": 22})
	flash = 0.3
	sfx("throw", 0.8, 3.0)
	await _stone_fly(_whip_tip(a), _head_pt(a, d), 16.0, 2.0, true, 2.0)
	impact(a, d, true)
	sfx("boom", 1.3, 2.0)
	shake = 8.0
	for i in 10:
		fx.append({"type": "spark", "p": _head_pt(a, d), "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(40, 120),
			"col": Color(0.75, 0.72, 0.68), "life": 1.0, "age": 0.0})
	await _skid(d, dir * (6.0 if _hefty(d) else 20.0), 14, {"lean": -34})
	a.set_pose("ready")
	await wait(10)
	await _crit_end(a, d)


## Sling rider close critical: he wheels away as if running for it, the sling already going,
## then spins the horse round on its hind legs and lets fly from point blank.
func anim_parting_shot(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var x1 := clampf(a.position.x - dir * 30.0, 20.0, W - 20.0)
	a.facing = -dir
	await _gallop_to(a, x1, 6.0, "aim", {"whirl": 1.2})
	sfx("charge", 1.1)
	for i in 8:
		var f := (i + 1) / 8.0
		a.set_pose("aim", {"whirl": 1.6, "rear": -30.0 * sin(f * PI)})
		if i == 4:
			a.facing = dir
		await wait(1)
	a.glint = 1.0
	a.set_pose("aim", {"whirl": 2.2, "lean": -8})
	await wait(10)
	a.set_pose("release", {"lean": 20})
	sfx("throw", 0.9, 3.0)
	await _stone_fly(_whip_tip(a), _head_pt(a, d), 14.0, 1.0, true, 2.0)
	impact(a, d, true)
	sfx("boom", 1.2, 2.0)
	shake = 8.0
	_burst(_head_pt(a, d), 10, Color(0.75, 0.72, 0.68), Color(1.0, 0.95, 0.75), 120.0)
	await _stay_hurt(d, 18, {"lean": -34, "crouch": 6})
	a.set_pose("ready")
	await wait(6)
	await _crit_end(a, d)


# ---- the harrier ----

## Harrier far critical: up she goes, high over the field, and from the top of the climb three
## arrows straight down, the last one with the whole dive behind it.
## (exchange() plays the crit charge-up before a ranged critical and fades back after.)
func anim_stoop_volley(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var x0 := a.position.x
	for i in 16:
		var f := (i + 1) / 16.0
		a.position = Vector2(x0 - dir * 8.0 * f, GROUND - 56.0 * (1.0 - pow(1.0 - f, 2.0)))
		a.set_pose("ready", {"gallop": true, "rot": -10.0 * f})
		await wait(1)
	for n in 3:
		var last := n == 2
		var from := _whip_tip(a)
		var aim := rad_to_deg((_mid(d) - from).angle())
		var local := aim if dir == 1 else 180.0 - aim
		a.set_pose("aim", {"sword": wrapf(local, -180.0, 180.0), "draw": 1.0, "nock": true, "gallop": true})
		if last:
			a.glint = 1.0
		await wait(14 if last else 6)
		a.set_pose("aim", {"sword": wrapf(local, -180.0, 180.0), "draw": 0.0, "nock": false, "gallop": true})
		sfx("arrow", 1.0 if last else 1.2, 2.0 if last else 0.0)
		await _arrow_fly(a, _whip_tip(a), _mid(d) + Vector2(rng.randf_range(-4, 4), 0), 14.0 if last else 11.0, last)
		if last:
			impact(a, d, true)
			sfx("boom", 1.1, 2.0)
			shake = 9.0
			_burst(_mid(d), 14, Color(0.9, 0.85, 0.7), Color(1.0, 1.0, 0.85), 150.0)
		else:
			_light_hit(a, d)
			d.reacting = true
			d.set_pose("hurt", {"lean": -12.0 - n * 8.0})
	var top := a.position
	var x1 := x0
	for i in 16:
		var f := (i + 1) / 16.0
		a.position = Vector2(lerpf(top.x, x1, f), lerpf(top.y, GROUND, f * f))
		a.set_pose("ready", {"gallop": true})
		d.reacting = true
		d.set_pose("hurt", {"lean": -30, "crouch": 6})
		await wait(1)
	a.position.y = GROUND
	await _crit_end(a, d)


## Harrier close critical: the pegasus rears and beats its wings once, hard, and the gust
## throws the foe back a step; she has an arrow on the string before they have their feet.
func anim_wingbeat(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	for i in 8:
		var f := (i + 1) / 8.0
		a.set_pose("ready", {"rear": -24.0 * f, "gallop": true})
		await wait(1)
	sfx("wind", 0.8, 4.0)
	for i in 6:
		var y := -10.0 - i * 9.0
		_streak_fx(Vector2(lerpf(a.position.x, d.position.x, 0.55), GROUND + y), 40.0)
	_light_hit(a, d)
	await _skid(d, dir * (4.0 if _hefty(d) else 16.0), 10, {"lean": -26})
	d.reacting = true
	a.set_pose("aim", {"rear": 0.0, "draw": 1.0, "nock": true, "sword": 4})
	a.glint = 1.0
	for i in 14:
		d.reacting = true
		d.set_pose("hurt", {"lean": -20})
		await wait(1)
	a.set_pose("aim", {"draw": 0.0, "nock": false, "sword": 4})
	sfx("arrow", 0.9, 3.0)
	await _arrow_fly(a, _whip_tip(a), _mid(d), 16.0, true)
	impact(a, d, true)
	sfx("boom", 1.1, 2.0)
	shake = 9.0
	_burst(_mid(d), 14, Color(0.9, 0.85, 0.7), Color(1.0, 1.0, 0.85), 150.0)
	await _stay_hurt(d, 18, {"lean": -32, "crouch": 6})
	a.set_pose("ready")
	await wait(4)
	await _crit_end(a, d)


# ---- the unicorn maiden ----

## Where the unicorn's horn tip is on screen, with the horse reared by "rear".
func _horn_pt(a: Fighter) -> Vector2:
	var hp: Vector2 = load("res://scripts/characters/unicorn.gd").HORN
	var pv := Vector2(-9, -2)
	var q := pv + (hp - pv).rotated(deg_to_rad(float(a.pose.get("rear", 0.0))))
	return a.position + Vector2(a.facing * q.x, q.y) * Fighter.S * a.size


## Unicorn maiden far critical: the horn gathers moonlight until it is too bright to look at,
## and lets it go in one white lance across the field.
## (exchange() plays the crit charge-up before a ranged critical and fades back after.)
func anim_moonlit_lance(a: Fighter, d: Fighter) -> void:
	sfx("shine", 0.9)
	for i in 18:
		var f := (i + 1) / 18.0
		a.set_pose("cast_up", {"shine": f, "rear": -10.0 * f})
		var hp := _horn_pt(a)
		var v := Vector2.from_angle(rng.randf() * TAU)
		fx.append({"type": "spark", "p": hp + v * rng.randf_range(14, 30), "v": -v * 160.0, "col": Color(1.0, 0.95, 0.75) if i % 2 == 0 else Color(0.7, 0.85, 1.0), "life": 1.0, "age": 0.0})
		await wait(1)
	a.glint = 1.0
	await wait(10)
	a.set_pose("cast", {"shine": 1.0, "rear": 0.0})
	var from := _horn_pt(a)
	var to := _mid(d)
	var beam := _custom(_draw_beamline, from, {"q": from, "col": Color(1.0, 0.95, 0.75), "w": 3.0})
	sfx("purge", 1.0, 3.0)
	for i in 5:
		beam["q"] = from.lerp(to, (i + 1) / 5.0)
		await wait(1)
	impact(a, d, true)
	sfx("boom", 1.1, 2.0)
	flash = 0.6
	shake = 10.0
	for i in 3:
		_ring_fx(to, 6.0 + i * 8.0)
	_burst(to, 22, Color(1.0, 0.95, 0.75), Color(0.7, 0.85, 1.0), 200.0)
	for i in 14:
		beam["w"] = 3.0 * (1.0 - (i + 1) / 14.0) + 0.5
		d.reacting = true
		d.set_pose("hurt", {"lean": -30})
		await wait(1)
	beam["fade"] = 4.0
	a.set_pose("cast", {"shine": 0.0})
	await wait(8)
	await _crit_end(a, d)


## Unicorn maiden close critical: the unicorn tosses its head and the shining horn catches the
## foe; she adds a little falling star of her own while they reel.
func anim_unicorn_toss(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	for i in 10:
		var f := (i + 1) / 10.0
		a.set_pose("ready", {"shine": f, "rear": 8.0 * f})
		await wait(1)
	a.glint = 1.0
	await wait(6)
	sfx("swing1", 0.9)
	for i in 4:
		var f := (i + 1) / 4.0
		a.set_pose("ready", {"shine": 1.0, "rear": lerpf(8.0, -22.0, f)})
		await wait(1)
	_light_hit(a, d)
	_burst(_horn_pt(a), 10, Color(1.0, 0.95, 0.75), Color(0.7, 0.85, 1.0), 140.0)
	d.reacting = true
	d.set_pose("hurt", {"lean": -24})
	a.set_pose("cast_up", {"shine": 0.6, "rear": -22.0})
	await wait(12)
	# the wand comes down, and a star with it
	var top := d.position + Vector2(-dir * 6, -96)
	var to := _mid(d)
	a.set_pose("cast", {"shine": 0.3, "rear": 0.0})
	sfx("shine", 1.3)
	for i in 8:
		var q := top.lerp(to, (i + 1) / 8.0)
		_streak_fx(q, 10.0)
		fx.append({"type": "spark", "p": q, "v": Vector2(rng.randf_range(-30, 30), -40), "col": Color(1.0, 0.95, 0.75), "life": 1.0, "age": 0.0})
		await wait(1)
	impact(a, d, true)
	sfx("purge", 1.2, 2.0)
	flash = 0.5
	shake = 9.0
	_ring_fx(to, 8.0)
	_ring_fx(to, 18.0)
	_burst(to, 20, Color(1.0, 0.95, 0.75), Color(0.7, 0.85, 1.0), 180.0)
	await _stay_hurt(d, 18, {"lean": -30, "crouch": 6})
	a.set_pose("ready", {"shine": 0.0})
	await wait(4)
	await _crit_end(a, d)


# ---- the pegasus sage ----

## Pegasus sage far critical: up into the sky with the staff raised, the light going, and three
## bolts down on the foe, the last the biggest.
## (exchange() plays the crit charge-up before a ranged critical and fades back after.)
func anim_eye_of_the_storm(a: Fighter, d: Fighter) -> void:
	var y0 := a.position.y
	for i in 16:
		var f := (i + 1) / 16.0
		a.position.y = y0 - 30.0 * (1.0 - (1.0 - f) * (1.0 - f))
		a.set_pose("cast_up", {"gallop": true})
		dim = maxf(dim, 0.5 * f)
		await wait(1)
	a.glint = 1.0
	sfx("wind", 0.7, 2.0)
	await wait(8)
	for n in 3:
		var last := n == 2
		_spell_thunder(d.position, last)
		sfx("thunder", 1.1 - n * 0.1, 2.0 if last else 0.0)
		if last:
			impact(a, d, true)
			shake = 12.0
			_burst(_mid(d), 18, Color(1.0, 1.0, 0.55), Color(1, 1, 1), 190.0)
		else:
			_light_hit(a, d)
			d.reacting = true
			d.set_pose("hurt", {"lean": -12.0 - n * 10.0})
		await wait(12 if not last else 4)
	var top := a.position.y
	for i in 14:
		var f := (i + 1) / 14.0
		a.position.y = lerpf(top, y0, f * f)
		a.set_pose("cast", {"gallop": true})
		d.reacting = true
		d.set_pose("hurt", {"lean": -30, "crouch": 6})
		await wait(1)
	a.position.y = y0
	await _crit_end(a, d)


## Pegasus sage close critical: the pegasus beats its wings, and the gale carries a crackle of
## lightning off the end of her staff straight into the foe.
func anim_gale_wings(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	a.set_pose("cast", {"gallop": true, "rear": -16.0})
	sfx("wind", 0.9, 3.0)
	for i in 14:
		if i % 2 == 0:
			_streak_fx(Vector2(lerpf(a.position.x, d.position.x, 0.5), GROUND - 14.0 - rng.randf() * 50.0), 36.0)
		if i == 6:
			_light_hit(a, d)
			d.reacting = true
			d.set_pose("hurt", {"lean": -18})
		await wait(1)
	a.set_pose("cast_up", {"rear": 0.0})
	a.glint = 1.0
	await wait(12)
	a.set_pose("cast", {"lean": 6})
	var from := _whip_tip(a)
	var to := _mid(d)
	var pts := PackedVector2Array()
	for i in 7:
		var q := from.lerp(to, i / 6.0)
		if i > 0 and i < 6:
			q += Vector2(0, rng.randf_range(-7, 7))
		pts.append(q)
	fx.append({"type": "bolt", "pts": pts, "life": 1.0, "age": 0.0})
	flash = 0.6
	sfx("thunder", 1.0, 3.0)
	impact(a, d, true)
	shake = 10.0
	_burst(to, 16, Color(1.0, 1.0, 0.55), Color(1, 1, 1), 170.0)
	await _skid(d, dir * (6.0 if _hefty(d) else 22.0), 14, {"lean": -32})
	a.set_pose("cast")
	await wait(8)
	await _crit_end(a, d)


# ---- the beast riders and tritons ----

## Lifts d off the ground and drops them back, held hurt: for a foe thrown by antlers or jaws.
func _toss_held(d: Fighter, high: float, frames: int, dx: float = 0.0) -> void:
	var x0 := d.position.x
	var x1 := clampf(x0 + dx, 20.0, W - 20.0)
	var h := high * (0.35 if _hefty(d) else 1.0)
	for i in frames:
		var f := float(i + 1) / frames
		d.reacting = true
		d.position = Vector2(lerpf(x0, x1, f), GROUND - sin(f * PI) * h)
		d.set_pose("hurt", {"lean": -30})
		await wait(1)
	d.position.y = GROUND
	_dust(d.position)


## Tiger rider far critical: the tiger sinks low, then springs the whole distance in one bound
## with her glaive raised high, and she brings it down as they land.
func anim_tiger_leap(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready", {"dip": 1.0, "howl": 0.0, "maw": 1.0, "lunge": -3})
	sfx("roar", 1.2)
	await wait(14)
	var x0 := a.position.x
	var x1 := clampf(d.position.x - dir * (_reach(a, d) - 4.0), 20.0, W - 20.0)
	a.trail = true
	sfx("whoosh", 0.8)
	var n := 24
	for i in n:
		var f := float(i + 1) / n
		a.position = Vector2(lerpf(x0, x1, f), GROUND - sin(f * PI) * 42.0)
		a.set_pose("crit_ready", {"gallop": true, "howl": 0.4, "maw": 1.0})
		if i == 10:
			a.glint = 1.0
		await wait(1)
	a.position.y = GROUND
	a.set_pose("slash", {"echo": 2, "lean": 18})
	_arc(a, -120, 60, 34, Color(1.0, 0.85, 0.6))
	impact(a, d, true)
	sfx("boom", 0.9)
	shake = 12.0
	_dust(a.position)
	_dust(d.position)
	_burst(_mid(d), 12, Color(1.0, 0.6, 0.2), Color(1.0, 0.95, 0.8), 160.0)
	a.trail = false
	await _skid(d, dir * (6.0 if _hefty(d) else 22.0), 16, {"lean": -30})
	await wait(6)
	await _crit_end(a, d)


## Tiger rider close critical: the tiger rakes the foe with a forepaw, and as they reel she
## sweeps the crescent blade up through them.
func anim_claw_and_crescent(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _gallop_to(a, clampf(d.position.x - dir * (_reach(a, d) - 6.0), 20.0, W - 20.0), 6.0)
	a.set_pose("ready", {"paw": 1.0, "maw": 1.0, "lunge": 3})
	sfx("roar", 1.0)
	_light_hit(a, d)
	_bite_fx(d)
	d.reacting = true
	d.set_pose("hurt", {"lean": -18})
	await wait(10)
	a.set_pose("lowwind", {"maw": 0.5})
	a.glint = 1.0
	await wait(10)
	a.set_pose("slash_up", {"echo": 2, "maw": 0.8, "lunge": 4})
	_arc(a, 90, -80, 34, Color(1.0, 0.85, 0.6))
	impact(a, d, true)
	sfx("crit")
	shake = 11.0
	_burst(_mid(d), 12, Color(1.0, 0.6, 0.2), Color(1.0, 0.95, 0.8), 150.0)
	await _toss_held(d, 14.0, 16, dir * 10.0)
	await _stay_hurt(d, 8, {"lean": -24})
	await _crit_end(a, d)


## Elk rider far critical: the knotwork on her arms lights blue, and the elk comes on at a
## flat run, antlers down, and throws the foe up off its crown.
func anim_wild_hunt(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready")
	_ring_fx(a.position + Vector2(-dir * 2, -36), 8.0)
	sfx("shine", 0.8)
	await wait(12)
	a.trail = true
	var stop := clampf(d.position.x - dir * (_reach(a, d) - 8.0), 20.0, W - 20.0)
	var k := 0
	while absf(stop - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, stop, 9.0)
		a.set_pose("charge")
		if k % 6 == 0:
			sfx("thud", 0.8, -3.0)
			_dust(a.position)
		k += 1
		await wait(1)
	a.set_pose("thrust", {"echo": 2})
	impact(a, d, true)
	sfx("boom", 0.8)
	shake = 12.0
	_burst(_mid(d), 12, Color(0.4, 0.6, 1.0), Color(0.9, 1.0, 0.9), 160.0)
	a.set_pose("slash_up")
	a.trail = false
	await _toss_held(d, 30.0, 22, dir * 18.0)
	await _stay_hurt(d, 8, {"lean": -30})
	await _crit_end(a, d)


## Elk rider close critical: a jab of the antlers, then the elk rears high over the foe and
## brings the whole crown of tines down on them.
func anim_rear_and_rake(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _gallop_to(a, clampf(d.position.x - dir * (_reach(a, d) - 6.0), 20.0, W - 20.0), 6.0)
	a.set_pose("slash")
	_light_hit(a, d)
	d.reacting = true
	d.set_pose("hurt", {"lean": -16})
	await wait(6)
	for i in 10:
		var f := (i + 1) / 10.0
		a.set_pose("ready", {"rear": -30.0 * sin(f * PI * 0.5), "toss": f})
		d.reacting = true
		await wait(1)
	a.glint = 1.0
	sfx("roar", 1.4)
	await wait(16)
	for i in 4:
		var f := (i + 1) / 4.0
		a.set_pose("slash", {"rear": -30.0 * (1.0 - f), "echo": 2})
		await wait(1)
	impact(a, d, true)
	sfx("boom", 0.7, 3.0)
	shake = 14.0
	_dust(d.position)
	_burst(_mid(d) + Vector2(0, 6), 14, Color(0.88, 0.82, 0.68), Color(0.6, 0.45, 0.3), 150.0)
	await _stay_hurt(d, 20, {"lean": 30, "crouch": 10})
	await _crit_end(a, d)


## Sled rider far critical: the reindeer takes off and pulls the sleigh up into the sky, a trail
## of golden sparkles behind it; she waves from the top of the climb, and down they come,
## antlers first.
func anim_sleigh_ride(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var x0 := a.position.x
	var x1 := clampf(d.position.x - dir * (_reach(a, d) - 6.0), 20.0, W - 20.0)
	a.trail = true
	sfx("shine", 1.2)
	var n := 22
	for i in n:
		var f := float(i + 1) / n
		a.position = Vector2(lerpf(x0, lerpf(x0, x1, 0.45), f), GROUND - sin(f * PI * 0.5) * 50.0)
		a.set_pose("run", {"cheer": i > 12})
		if i % 2 == 0:
			_burst(a.position + Vector2(-dir * 30, -6), 2, Color(1.0, 0.85, 0.3), Color(1.0, 1.0, 0.9), 40.0)
		await wait(1)
	a.glint = 1.0
	sfx("coin", 1.2)
	for i in 14:
		a.set_pose("run", {"cheer": true})
		if i % 2 == 0:
			_burst(a.position + Vector2(-dir * 30, -6), 2, Color(1.0, 0.85, 0.3), Color(1.0, 1.0, 0.9), 40.0)
		await wait(1)
	var xs := a.position.x
	var ys := a.position.y
	n = 10
	for i in n:
		var f := float(i + 1) / n
		a.position = Vector2(lerpf(xs, x1, f), lerpf(ys, GROUND, f * f))
		a.set_pose("charge")
		await wait(1)
	a.position.y = GROUND
	a.set_pose("thrust", {"echo": 2})
	impact(a, d, true)
	sfx("boom", 0.8)
	shake = 12.0
	_dust(a.position)
	_burst(_mid(d), 16, Color(1.0, 0.85, 0.3), Color(0.9, 0.2, 0.2), 170.0)
	a.trail = false
	await _skid(d, dir * (6.0 if _hefty(d) else 24.0), 16, {"lean": -30})
	await wait(4)
	await _crit_end(a, d)


## A wrapped present, turning in the air: green paper and a gold ribbon.
func _draw_present(L: CanvasItem, e: Dictionary) -> void:
	L.draw_set_transform(e["p"], e["rot"], Vector2.ONE)
	L.draw_rect(Rect2(-4, -4, 8, 8), Color(0.06, 0.04, 0.08))
	L.draw_rect(Rect2(-3.4, -3.4, 6.8, 6.8), Color(0.25, 0.6, 0.32))
	L.draw_rect(Rect2(-0.6, -3.4, 1.2, 6.8), Color(0.95, 0.8, 0.25))
	L.draw_rect(Rect2(-3.4, -0.6, 6.8, 1.2), Color(0.95, 0.8, 0.25))
	L.draw_circle(Vector2(-1.2, -4.2), 1.2, Color(0.95, 0.8, 0.25))
	L.draw_circle(Vector2(1.2, -4.2), 1.2, Color(0.95, 0.8, 0.25))
	L.draw_set_transform(Vector2.ZERO)


## Sled rider close critical: she lobs a present from the sack, and it bursts on the foe in
## a shower of ribbon; while they are covered in it, the reindeer gores them.
func anim_sled_delivery(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _gallop_to(a, clampf(d.position.x - dir * (_reach(a, d) - 4.0), 20.0, W - 20.0), 6.0)
	a.set_pose("ready", {"cheer": true})
	sfx("throw", 1.2)
	var p0 := a.position + Vector2(-dir * 24, -26)
	var p1 := _mid(d)
	var gift := _custom(_draw_present, p0, {"rot": 0.0})
	for i in 18:
		var f := float(i + 1) / 18
		gift["p"] = p0.lerp(p1, f) + Vector2(0, -sin(f * PI) * 30.0)
		gift["rot"] = f * TAU * 1.5
		await wait(1)
	gift["life"] = 0.0
	_light_hit(a, d)
	sfx("coin", 1.4)
	_burst(p1, 16, Color(0.95, 0.8, 0.25), Color(0.85, 0.2, 0.25), 120.0)
	d.reacting = true
	d.set_pose("hurt", {"lean": -14})
	a.set_pose("windup")
	a.glint = 1.0
	await wait(12)
	a.set_pose("slash", {"echo": 2})
	impact(a, d, true)
	sfx("crit")
	shake = 11.0
	_burst(_mid(d), 12, Color(0.25, 0.6, 0.32), Color(1.0, 1.0, 0.9), 150.0)
	await _toss_held(d, 16.0, 16, dir * 14.0)
	await _stay_hurt(d, 8, {"lean": -24})
	await _crit_end(a, d)


## Lizardman rider far critical: the drake bounds high off its hind legs, tucks, and comes down
## on the foe from above with the obsidian spear driven down ahead of it.
func anim_raptor_leap(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready")
	sfx("roar", 1.6)
	await wait(10)
	var x0 := a.position.x
	var x1 := clampf(d.position.x - dir * (_reach(a, d) - 10.0), 20.0, W - 20.0)
	a.trail = true
	sfx("whoosh", 0.9)
	var n := 22
	for i in n:
		var f := float(i + 1) / n
		a.position = Vector2(lerpf(x0, x1, f), GROUND - sin(f * PI) * 52.0)
		if f < 0.5:
			a.set_pose("jump", {"rear": -12.0})
		else:
			a.set_pose("plunge", {"rear": 14.0, "arm": 40, "sword": 50, "echo": 2})
		if i == 9:
			a.glint = 1.0
		await wait(1)
	a.position.y = GROUND
	a.set_pose("plunge", {"arm": 40, "sword": 50, "echo": 2})
	impact(a, d, true)
	sfx("boom", 0.8)
	shake = 13.0
	_dust(a.position)
	_dust(d.position)
	_burst(_mid(d), 14, Color(0.6, 0.5, 0.9), Color(1.0, 0.9, 0.6), 160.0)
	a.trail = false
	await _stay_hurt(d, 18, {"lean": 30, "crouch": 10})
	a.set_pose("ready")
	await wait(4)
	await _crit_end(a, d)


## Lizardman rider close critical: the drake snaps at the foe and holds on, and while it has
## them he runs them through.
func anim_twin_jaws(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _gallop_to(a, clampf(d.position.x - dir * (_reach(a, d) - 10.0), 20.0, W - 20.0), 6.0)
	a.set_pose("windup", {"maw": 1.0})
	await wait(4)
	a.set_pose("ready", {"maw": 0.2})
	_bite_fx(d)
	_light_hit(a, d)
	d.reacting = true
	d.set_pose("hurt", {"lean": -14})
	a.set_pose("thrust_wind", {"maw": 0.2, "jaw": 1.0})
	a.glint = 1.0
	sfx("roar", 1.8)
	await wait(16)
	a.set_pose("thrust", {"echo": 3, "maw": 0.2, "jaw": 0.4})
	_streak_fx(d.position + Vector2(-dir * 8, -24), 34.0)
	impact(a, d, true)
	sfx("crit")
	shake = 11.0
	_burst(_mid(d), 12, Color(0.6, 0.5, 0.9), Color(1.0, 0.9, 0.6), 150.0)
	await _skid(d, dir * (5.0 if _hefty(d) else 20.0), 14, {"lean": -28})
	await wait(6)
	await _crit_end(a, d)


## Demon rider far critical: the thestral beats up into the air with a shriek, hangs a moment
## with the axe raised, its edges flaring, and drops onto the foe in one cleaving dive.
func anim_nightmare_dive(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var x0 := a.position.x
	var x1 := clampf(d.position.x - dir * (_reach(a, d) - 4.0), 20.0, W - 20.0)
	var xm := lerpf(x0, x1, 0.4)
	sfx("roar", 0.7)
	for i in 16:
		var f := float(i + 1) / 16
		a.position = Vector2(lerpf(x0, xm, f), GROUND - sin(f * PI * 0.5) * 46.0)
		a.set_pose("crit_ready", {"gallop": true, "rear": -14.0 * f})
		await wait(1)
	a.glint = 1.0
	sfx("fire", 0.7)
	for i in 14:
		a.set_pose("crit_ready", {"rear": -14.0, "echo": 2})
		if i % 3 == 0:
			_embers(a.position + Vector2(dir * 6, -58), 3, 6.0)
		await wait(1)
	a.trail = true
	var ys := a.position.y
	for i in 8:
		var f := float(i + 1) / 8
		a.position = Vector2(lerpf(xm, x1, f), lerpf(ys, GROUND, f * f))
		a.set_pose("windup", {"gallop": true, "rear": lerpf(-14.0, 10.0, f)})
		await wait(1)
	a.position.y = GROUND
	a.set_pose("slash", {"echo": 3, "lean": 22})
	_arc(a, -130, 70, 36, Color(1.0, 0.5, 0.2))
	impact(a, d, true)
	sfx("boom", 0.7, 3.0)
	shake = 14.0
	_dust(a.position)
	_embers(_mid(d), 14, 14.0)
	_burst(_mid(d), 12, Color(1.0, 0.45, 0.15), Color(0.2, 0.1, 0.15), 170.0)
	a.trail = false
	await _skid(d, dir * (6.0 if _hefty(d) else 24.0), 16, {"lean": -30})
	await wait(6)
	await _crit_end(a, d)


## Demon rider close critical: a short backhand with the axe, then he raises it in both hands
## while hellfire crawls up the blades, and splits the ground with it in a burst of flame.
func anim_hellfire_cleave(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _gallop_to(a, clampf(d.position.x - dir * (_reach(a, d) - 4.0), 20.0, W - 20.0), 6.0)
	a.set_pose("lowwind")
	await wait(4)
	a.set_pose("slash_up", {"echo": 1})
	_arc(a, 80, -60, 28, Color(1.0, 0.5, 0.2))
	_light_hit(a, d)
	d.reacting = true
	d.set_pose("hurt", {"lean": -16})
	await wait(6)
	a.set_pose("crit_ready", {"rear": -10.0})
	a.glint = 1.0
	sfx("fire", 0.8)
	for i in 18:
		a.set_pose("crit_ready", {"rear": -10.0, "echo": 1 + i % 2})
		d.reacting = true
		if i % 3 == 0:
			_embers(a.position + Vector2(dir * 8, -60), 4, 6.0)
		await wait(1)
	a.set_pose("slash", {"echo": 3, "lean": 24})
	_arc(a, -130, 75, 36, Color(1.0, 0.5, 0.2))
	impact(a, d, true)
	sfx("boom", 0.6, 4.0)
	sfx("fire", 0.6)
	shake = 15.0
	_embers(d.position + Vector2(0, -6), 18, 18.0)
	_burst(d.position + Vector2(0, -8), 16, Color(1.0, 0.45, 0.15), Color(1.0, 0.85, 0.3), 160.0)
	_dust(d.position)
	await _stay_hurt(d, 20, {"lean": 30, "crouch": 10})
	await _crit_end(a, d)


## Fish rider basic attack: the piranha opens wide and snaps.
func _piranha_bite(a: Fighter, d: Fighter, outcome: String) -> void:
	var windup: int = {"neutral": 7, "dodged": 5, "high": 3}.get(a.stance, 7)
	a.set_pose("windup")
	if outcome == "miss":
		_dodge(d, _away(a, d))
	await wait(windup)
	a.set_pose("slash")
	sfx("swing", 1.3)
	if outcome != "miss":
		_bite_fx(d)
		impact(a, d, false)
	a.stance = "low"
	await wait(14)


## Fish rider far critical: the piranha darts in and bites, and bites, and bites, each one
## quicker than the last, and the last one takes a piece out.
func anim_feeding_frenzy(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.trail = true
	await _gallop_to(a, clampf(d.position.x - dir * (_reach(a, d) - 4.0), 20.0, W - 20.0), 9.0, "charge")
	for k in 3:
		a.set_pose("windup")
		await wait(5 - k)
		a.set_pose("slash", {"echo": 1})
		_bite_fx(d)
		_light_hit(a, d)
		sfx("swing", 1.3 + k * 0.1)
		d.reacting = true
		d.set_pose("hurt", {"lean": -12 - k * 4})
		await wait(4)
	a.set_pose("crit_ready")
	a.glint = 1.0
	await wait(12)
	a.set_pose("slash", {"echo": 3, "lunge": 8})
	_bite_fx(d)
	impact(a, d, true)
	sfx("crit")
	shake = 12.0
	_burst(_mid(d), 14, Color(0.85, 0.15, 0.15), Color(1.0, 1.0, 1.0), 150.0)
	a.trail = false
	await _skid(d, dir * (5.0 if _hefty(d) else 18.0), 14, {"lean": -28})
	await wait(6)
	await _crit_end(a, d)


## Fish rider close critical: the piranha draws back and opens its jaws wider than its whole
## body, and he points: it shoots forward and they shut on the foe.
func anim_jaws_of_the_deep(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _gallop_to(a, clampf(d.position.x - dir * (_reach(a, d) + 4.0), 20.0, W - 20.0), 6.0)
	for i in 6:
		a.set_pose("crit_ready", {"lunge": -1.0 * (i + 1)})
		await wait(1)
	a.glint = 1.0
	sfx("water", 0.6)
	_splash(a.position + Vector2(dir * 16, -24), 6, dir)
	await wait(18)
	var x0 := a.position.x
	var x1 := clampf(d.position.x - dir * (_reach(a, d) - 6.0), 20.0, W - 20.0)
	for i in 4:
		a.position.x = lerpf(x0, x1, (i + 1) / 4.0)
		a.set_pose("charge", {"maw": 1.0, "echo": 2})
		await wait(1)
	a.set_pose("slash", {"lunge": 6, "echo": 3})
	_bite_fx(d)
	impact(a, d, true)
	sfx("crit")
	sfx("water", 0.9)
	shake = 13.0
	_splash(_mid(d), 10, dir)
	_burst(_mid(d), 12, Color(0.85, 0.15, 0.15), Color(0.7, 0.9, 1.0), 150.0)
	await _toss_held(d, 12.0, 14, dir * 12.0)
	await _stay_hurt(d, 10, {"lean": -26})
	await _crit_end(a, d)


## The harpoon in flight from a triton's hand to "p", the line paying out behind it to "from".
func _draw_harpoon(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var from: Vector2 = e["from"]
	var d: Vector2 = Vector2(float(e["dir"]), 0.0)
	var sag := float(e.get("sag", 4.0))
	var prev := from
	for i in 8:
		var f := (i + 1) / 8.0
		var q := from.lerp(p - d * 12.0, f) + Vector2(0, sin(f * PI) * sag)
		L.draw_line(prev, q, Color(0.85, 0.78, 0.6), 1.0)
		prev = q
	L.draw_line(p - d * 14.0, p - d * 1.0, Color(0.06, 0.04, 0.08), 2.4)
	L.draw_line(p - d * 13.4, p - d * 1.0, Color(0.42, 0.29, 0.16), 1.2)
	L.draw_colored_polygon(PackedVector2Array([p - d * 3.0 + Vector2(0, -1.4), p + d * 3.0, p - d * 3.0 + Vector2(0, 1.4)]), Color(0.85, 0.6, 0.25))


## Triton far critical: he hurls the harpoon on its line, it strikes home, and he hauls the
## foe in hand over hand to his feet.
func anim_harpoon_and_line(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("thrust_wind", {"lean": -12})
	a.glint = 1.0
	await wait(12)
	a.set_pose("thrust", {"thrown": true, "lean": 18})
	sfx("throw", 0.9)
	var hand := a.position + Vector2(dir * 8, -16)
	var p1 := _mid(d) + Vector2(-dir * 4, 0)
	var e := _custom(_draw_harpoon, hand, {"from": hand, "dir": dir})
	var n := maxi(6, int(absf(p1.x - hand.x) / 12.0))
	for i in n:
		e["p"] = hand.lerp(p1, float(i + 1) / n)
		await wait(1)
	impact(a, d, true)
	sfx("hit", 0.9)
	shake = 10.0
	_burst(p1, 10, Color(0.85, 0.6, 0.25), Color(1.0, 1.0, 0.9), 140.0)
	d.reacting = true
	d.set_pose("hurt", {"lean": -26})
	e["sag"] = 0.0
	await wait(10)
	# the haul: two hard pulls on the line, the foe dragged in on each
	var near := clampf(a.position.x + dir * (_reach(a, d) - 4.0), 20.0, W - 20.0)
	var dx := 0.0 if _hefty(d) else (near - d.position.x)
	for k in 2:
		a.set_pose("thrust_wind", {"thrown": true, "lean": -16})
		sfx("swing", 0.8)
		var x0 := d.position.x
		for i in 8:
			d.position.x = lerpf(x0, x0 + dx * 0.5, (i + 1) / 8.0)
			e["p"] = _mid(d) + Vector2(-dir * 4, 0)
			d.reacting = true
			d.set_pose("hurt", {"lean": 20})
			await wait(1)
		_dust(d.position)
		a.set_pose("ready", {"thrown": true})
		await wait(4)
	e["fade"] = 6.0
	await _stay_hurt(d, 6, {"lean": -20})
	a.set_pose("ready")
	await _crit_end(a, d)


## A wave rearing up, its crest curling over in the direction "dir"; "rise" 0..1 is its height.
func _draw_breaker(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var s := float(e["dir"])
	var h := 46.0 * float(e["rise"])
	var a := float(e["life"])
	if h < 2.0 or a <= 0.0:
		return
	# the back of the wave rising to the crest, the lip thrown forward, the face falling away under it
	var pts := PackedVector2Array()
	for i in 11:
		var f := i / 10.0
		pts.append(p + Vector2(lerpf(-28.0, 10.0, f) * s, -h * sin(f * PI * 0.5)))
	pts.append(p + Vector2(18.0 * s, -h * 0.82))
	pts.append(p + Vector2(15.0 * s, -h * 0.62))
	pts.append(p + Vector2(11.0 * s, -h * 0.5))
	pts.append(p + Vector2(13.0 * s, 0))
	L.draw_colored_polygon(pts, Color(0.18, 0.45, 0.75, 0.85 * a))
	for i in 12:
		L.draw_line(pts[i], pts[i + 1], Color(0.85, 0.95, 1.0, a), 2.0)


## Triton close critical: a wave rears up behind him and carries him up on its crest, and he
## comes down with it, the harpoon driven into the foe as the wave breaks over them.
func anim_breaker(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var wave := _custom_back(_draw_breaker, Vector2(a.position.x, GROUND), {"dir": dir, "rise": 0.0})
	sfx("water", 0.6)
	var x0 := a.position.x
	for i in 16:
		var f := float(i + 1) / 16
		wave["rise"] = f
		a.position.y = GROUND - 30.0 * f
		a.set_pose("crit_ready", {"arm": -70, "sword": -100})
		await wait(1)
	a.glint = 1.0
	await wait(12)
	var x1 := clampf(d.position.x - dir * (_reach(a, d) - 10.0), 20.0, W - 20.0)
	a.trail = true
	for i in 8:
		var f := float(i + 1) / 8
		a.position = Vector2(lerpf(x0, x1, f), GROUND - 30.0 * (1.0 - f * f))
		wave["p"] = Vector2(lerpf(x0, x1, f) - dir * 8.0, GROUND)
		a.set_pose("plunge", {"arm": 40, "sword": 55, "echo": 2})
		await wait(1)
	a.position.y = GROUND
	impact(a, d, true)
	sfx("water", 1.0, 3.0)
	sfx("crit")
	shake = 12.0
	_splash(d.position + Vector2(0, -10), 16, dir)
	_splash(a.position + Vector2(0, -6), 8, -dir)
	wave["fade"] = 4.0
	a.trail = false
	await _stay_hurt(d, 18, {"lean": 30, "crouch": 8})
	a.set_pose("ready")
	await _crit_end(a, d)


# ---- batch 7: guns and ranged, shared ----

## Plays a shooter's own critical, far or close. They fight from where they stand, so the
## distance seldom decides it: scene 3 has the far one and scene 4 the close one; otherwise
## the close one if the foe is in reach, or either.
func _ranged_crit(a: Fighter, d: Fighter) -> void:
	var near := absf(d.position.x - a.position.x) <= maxf(_reach(a, d), REACH) + RUN_SLACK
	var close := current == "counter" or (current != "crit" and (near or rng.randi_range(0, 1) == 1))
	await Callable(self, CRITS[a.cls]["close" if close else "far"]).call(a, d)


## A gunshot from a's muzzle: a flash and a puff of smoke there, a streak across to d, sparks
## where it lands. If not hit, it goes past behind them. Returns where it struck.
func _gunfire(a: Fighter, d: Fighter, hit: bool, pitch := 1.0, db := 0.0, smoke := true) -> Vector2:
	var dir := a.facing
	var mz := _whip_tip(a)
	sfx("gun", pitch, db)
	for i in 4:
		fx.append({"type": "spark", "p": mz, "v": Vector2(dir * rng.randf_range(50, 130), rng.randf_range(-30, 30)),
			"col": Color(1, rng.randf_range(0.6, 0.95), 0.3), "life": 0.5, "age": 0.0})
	if smoke:
		fx.append({"type": "puff", "p": mz + Vector2(dir * 3, 0), "v": Vector2(dir * 14, -8), "r": 2.0, "life": 0.6, "age": 0.0})
	var hy := clampf(mz.y, d.position.y - 30.0 - _tall(d), d.position.y - 8.0)
	var hx := d.position.x - dir * 5.0 if hit else d.position.x + dir * 40.0
	fx.append({"type": "streak", "p": Vector2((mz.x + hx) * 0.5, (mz.y + hy) * 0.5), "len": absf(hx - mz.x), "life": 0.6, "age": 0.0})
	if hit:
		_sparks(Vector2(hx, hy), dir, 3)
	return Vector2(hx, hy)


## The plain shot of a gunner: the gun comes level, one shot with a kick, a beat on aim.
func _plain_shot(a: Fighter, d: Fighter, outcome: String, aim := 10, pitch := 1.0, db := 0.0, smoke := true) -> void:
	a.set_pose("aim")
	await wait(aim)
	if outcome == "miss":
		_dodge(d, _away(a, d))
	a.set_pose("aim", {"recoil": 1.0, "flash": 1.0})
	_gunfire(a, d, outcome != "miss", pitch, db, smoke)
	if outcome != "miss":
		impact(a, d, outcome == "crit")
	await wait(4)
	a.set_pose("aim")
	await wait(12)
	a.set_pose("ready")
	await wait(4)


## Runs a along the ground to x, in the run poses.
func _run_to7(a: Fighter, x: float, speed := 8.0) -> void:
	var i := 0
	while absf(x - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, x, speed)
		a.set_pose("run" if (i / 4) % 2 == 0 else "run2")
		i += 1
		await wait(1)


## A crossbow bolt in flight: shaft, head and red fletching, pointing along "d". It moves
## by "v" (px a second) and is gone at "stop" (a point it flies past), or off screen.
func _draw_bolt7(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var d: Vector2 = e["d"]
	if e.get("stop") != null and (Vector2(e["stop"]) - p).dot(d) <= 0.0 or p.x < -20.0 or p.x > W + 20.0 or p.y > GROUND + 4.0:
		e["life"] = 0.0
		return
	if p.y < -30.0:
		return
	var a: float = e["life"]
	var n := d.orthogonal()
	L.draw_line(p - d * 8.0, p, Color(0.5, 0.32, 0.18, a), 1.2)
	L.draw_colored_polygon(PackedVector2Array([p + d * 2.6, p + n * 1.2, p - n * 1.2]), Color(0.86, 0.9, 0.94, a))
	L.draw_line(p - d * 8.0 + n * 1.2, p - d * 6.0, Color(0.9, 0.3, 0.25, a), 1.0)
	L.draw_line(p - d * 8.0 - n * 1.2, p - d * 6.0, Color(0.9, 0.3, 0.25, a), 1.0)


## Looses a bolt from `from` at v px a second, gone when it reaches `stop` (if given).
func _bolt7(from: Vector2, v: Vector2, stop: Variant = null) -> Dictionary:
	return _custom(_draw_bolt7, from, {"v": v, "d": v.normalized(), "stop": stop})


## A magitek bolt in a's own colour (palette "glow") from the muzzle to `to`, `speed` px a
## frame. Returns its fx.
func _glow_bolt(a: Fighter, to: Vector2, speed: float, big: bool) -> Dictionary:
	var m := _whip_tip(a)
	var e := {"type": "mtbolt", "p": m, "v": (to - m).normalized() * speed * 60.0, "col": a.pal["glow"], "big": big, "life": 1.0, "age": 0.0}
	fx.append(e)
	sfx("gun", 0.8 if big else 1.4, 2.0 if big else -4.0)
	_embers(m, 2, 2.0, a.pal["glow"])
	return e


## Waits for a bolt or stone fx to reach x (moving along dir), or to be gone.
func _until_x(e: Dictionary, x: float, dir: int) -> void:
	var n := 0
	while (x - float(e["p"].x)) * dir > 6.0 and float(e["life"]) > 0.0 and n < 90:
		n += 1
		await wait(1)


# ---- the chu-ko-nu ----

## The chu-ko-nu's shot: three bolts as fast as the lever can work, the last one the one that
## counts.
func _repeater_shot(a: Fighter, d: Fighter, outcome: String) -> void:
	if outcome == "crit":
		await _ranged_crit(a, d)
		return
	var dir := a.facing
	a.set_pose("aim")
	await wait(8)
	var last := {}
	var hx := d.position.x - dir * 6.0
	for k in 3:
		var stop: Variant = Vector2(hx, 0) if outcome != "miss" else null
		last = _bolt7(_whip_tip(a), Vector2(dir * 480.0, 0), stop)
		sfx("arrow", 1.2 + k * 0.1)
		if outcome == "miss" and k == 1:
			_dodge(d, _away(a, d))
		a.set_pose("aim", {"pump": 1.0})
		await wait(3)
		a.set_pose("aim", {"pump": 0.0})
		await wait(3)
	await _until_x(last, hx, dir)
	if outcome != "miss":
		impact(a, d, false)
	await wait(10)
	a.set_pose("ready")
	await wait(4)


## Chu-ko-nu far critical: aimed at the sky, the lever pumped as fast as it goes, a cloud of
## bolts up out of sight; a breath, and they come down on the foe like rain.
func anim_rain_of_bolts(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	for i in 8:
		a.set_pose("aim", {"arm": -42, "sword": -48, "lean": -8, "pump": 1.0 if i % 2 == 0 else 0.0})
		_bolt7(_whip_tip(a), Vector2(dir * 140.0, -560.0))
		sfx("arrow", 1.1 + (i % 3) * 0.1)
		await wait(4)
	a.set_pose("aim", {"arm": -42, "sword": -48, "lean": -8})
	await wait(10)
	# the rain
	d.reacting = true
	var top := d.position.y - 24.0 - _tall(d)
	var rain: Array = []
	for i in 10:
		var x := d.position.x + rng.randf_range(-14.0, 14.0) + (i - 5) * 1.5
		rain.append(_bolt7(Vector2(x - dir * 40.0, -20.0 - i * 18.0), Vector2(dir * 90.0, 560.0), Vector2(x, top + rng.randf_range(0, 14))))
	a.set_pose("ready", {"lean": 0})
	var hits := 0
	for i in 44:
		for e: Dictionary in rain:
			if float(e["life"]) <= 0.0 and not e.get("landed", false):
				e["landed"] = true
				hits += 1
				if hits < rain.size():
					if hits % 3 == 1:
						_light_hit(a, d)
					d.set_pose("hurt", {"crouch": 5})
					sfx("light", 1.3)
				else:
					impact(a, d, true)
					shake = 7.0
					_dust(d.position)
		if hits >= rain.size():
			break
		await wait(1)
	if hits < rain.size():
		impact(a, d, true)
	d.set_pose("hurt", {"crouch": 7})
	await wait(20)
	await _crit_end(a, d)


## Chu-ko-nu close critical: the crossbow braced on the hip and the lever worked flat out:
## ten bolts in a breath, the last of them a heavy one that throws the foe back.
func anim_ten_in_a_breath(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	a.set_pose("aim", {"crouch": 5, "stance": 10, "lean": -4})
	await wait(8)
	d.reacting = true
	var hx := d.position.x - dir * 6.0
	for i in 10:
		a.set_pose("aim", {"crouch": 5, "stance": 10, "lean": -4, "pump": 1.0 if i % 2 == 0 else 0.0})
		var e := _bolt7(_whip_tip(a) + Vector2(0, rng.randf_range(-2, 2)), Vector2(dir * 620.0, 0), Vector2(hx, 0))
		sfx("arrow", 1.3)
		if i < 9:
			if i % 3 == 2:
				_light_hit(a, d)
				d.set_pose("hurt")
				d.position.x = clampf(d.position.x + dir * 1.5, 20.0, W - 20.0)
		else:
			await _until_x(e, hx, dir)
			impact(a, d, true)
			shake = 6.0
		await wait(3)
	a.set_pose("aim", {"crouch": 3, "stance": 9, "lean": -10})
	await _skid(d, dir * 18.0, 12)
	await wait(14)
	await _crit_end(a, d)


# ---- the cangaceiro ----

## The cangaceiro's shot: one from the lever rifle, then the lever worked for the next.
func _lever_shot(a: Fighter, d: Fighter, outcome: String) -> void:
	if outcome == "crit":
		await _ranged_crit(a, d)
		return
	await _plain_shot(a, d, outcome, 10, 0.95)
	sfx("click", 1.1)


## Spins the lever rifle once round the hand (cocking it), over `frames`.
func _lever_twirl(a: Fighter, frames: int) -> void:
	for i in frames:
		a.set_pose("aim", {"arm": 10, "sword": float(i + 1) / frames * 360.0, "lean": -2})
		await wait(1)
	sfx("click", 1.2)


## Cangaceiro far critical: the rifle spun round the hand to cock it, fired walking in, spun
## and fired again, and the third shot is the one that drops them.
func anim_lever_spin(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	for k in 3:
		await _lever_twirl(a, 10)
		a.position.x = clampf(a.position.x + dir * 6.0, 20.0, W - 20.0)
		a.set_pose("aim", {"recoil": 1.0, "flash": 1.0})
		_gunfire(a, d, true, 0.95 - k * 0.05)
		if k < 2:
			_light_hit(a, d)
			d.reacting = true
			d.set_pose("hurt")
		else:
			impact(a, d, true)
			shake = 6.0
		await wait(6)
	a.set_pose("aim")
	await _skid(d, dir * 14.0, 10)
	await wait(12)
	await _crit_end(a, d)


## Cangaceiro close critical: in fast, the rifle butt to the ribs, then the long knife.
func anim_peixeira(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _run_to7(a, d.position.x - dir * (_reach(a, d) - 4.0), 9.0)
	a.set_pose("ready", {"arm": 10, "sword": 180, "lean": 22, "stance": 10})
	_light_hit(a, d)
	d.reacting = true
	d.set_pose("hurt", {"crouch": 4})
	await wait(10)
	a.set_pose("windup")
	sfx("swing1", 1.2)
	await wait(6)
	a.set_pose("thrust")
	_streak_fx(_mid(d) + Vector2(-dir * 6, 2), 26.0)
	impact(a, d, true)
	shake = 5.0
	await wait(24)
	await _crit_end(a, d)


# ---- the bandeirante ----

## The bandeirante's shot: the match blown on, a long aim, and a loud, smoky bang.
func _arquebus_shot(a: Fighter, d: Fighter, outcome: String) -> void:
	if outcome == "crit":
		await _ranged_crit(a, d)
		return
	await _plain_shot(a, d, outcome, 16, 0.75, 2.0)
	_smoke(_whip_tip(a))


## Bandeirante far critical: down on one knee, the match blown to a glow, a long steady
## aim, and the arquebus goes off in a cloud of smoke that the foe is blown back out of.
func anim_slow_match(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var kneel := {"crouch": 7, "stance": 10, "lean": -2, "match": true}
	a.set_pose("aim", kneel)
	_dust(a.position)
	await wait(8)
	for i in 14:
		if i % 3 == 0:
			_embers(_whip_tip(a) - Vector2(dir * 15.0, -1.0), 2, 1.5)
		await wait(1)
	a.glint = 1.0
	await wait(14)
	var k := kneel.duplicate()
	k["recoil"] = 1.0
	k["flash"] = 1.0
	a.set_pose("aim", k)
	flash = 0.6
	_gunfire(a, d, true, 0.6, 4.0)
	sfx("boom", 1.2, -2.0)
	impact(a, d, true)
	shake = 8.0
	var mz := _whip_tip(a)
	for i in 9:
		fx.append({"type": "puff", "p": mz.lerp(_mid(d), i / 9.0) + Vector2(0, rng.randf_range(-6, 6)), "v": Vector2(dir * rng.randf_range(6, 20), rng.randf_range(-10, -2)),
			"r": 3.0 + rng.randf() * 2.0, "life": 1.0, "age": 0.0})
	await _skid(d, dir * 22.0, 14)
	await wait(14)
	a.set_pose("ready")
	await _crit_end(a, d)


## Bandeirante close critical: the machete out, and the way cut through to the foe as through
## brush: two hacks with leaves flying, then the heavy downward chop.
func anim_trailblazer(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var stop := d.position.x - dir * (_reach(a, d) - 2.0)
	var x0 := a.position.x
	for k in 2:
		a.set_pose("windup")
		await wait(5)
		a.position.x = lerpf(x0, stop, (k + 1) / 2.0) - dir * (16.0 if k == 0 else 0.0)
		a.set_pose("slash")
		sfx("swing2", 1.1)
		_burst(a.position + Vector2(dir * 14, -16), 8, Color(0.3, 0.6, 0.2), Color(0.55, 0.8, 0.3), 90.0)
		if k == 1:
			_light_hit(a, d)
			d.reacting = true
			d.set_pose("hurt")
		await wait(8)
	a.position.x = stop
	a.set_pose("windup", {"lean": -12})
	await wait(8)
	a.set_pose("slash", {"lean": 34, "crouch": 7})
	sfx("swing3", 0.9)
	impact(a, d, true)
	shake = 7.0
	_dust(d.position)
	d.set_pose("hurt", {"crouch": 7})
	await wait(26)
	await _crit_end(a, d)


# ---- the hitman ----

## The hitman's shot: up, and one quiet cough of the suppressor.
func _hitman_shot(a: Fighter, d: Fighter, outcome: String) -> void:
	if outcome == "crit":
		await _ranged_crit(a, d)
		return
	await _plain_shot(a, d, outcome, 8, 1.9, -12.0, false)


## A thin red line from a's muzzle to `to`, "k" (0 to 1) of the way lit.
func _draw_laser7(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var q: Vector2 = e["q"]
	var a: float = e["life"] * float(e.get("k", 1.0))
	L.draw_line(p, q, Color(1.0, 0.15, 0.1, 0.55 * a), 1.0)
	L.draw_circle(q, 1.6, Color(1.0, 0.2, 0.15, a))
	L.draw_circle(q, 0.7, Color(1.0, 0.9, 0.85, a))


## Hitman far critical: the pistol raised in one smooth motion, a red dot settles on the foe
## and stays there; one cough of the suppressor, and a spent case rings on the ground.
func anim_clean_shot(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	a.set_pose("aim")
	await wait(6)
	var to := d.position + Vector2(-dir * 2.0, -26.0 - _tall(d))
	var sight := _custom(_draw_laser7, _whip_tip(a), {"q": to + Vector2(dir * 10, -14), "k": 0.0})
	for i in 12:
		sight["k"] = (i + 1) / 12.0
		sight["q"] = (to + Vector2(dir * 10, -14)).lerp(to, smoothstep(0.0, 1.0, (i + 1) / 12.0))
		await wait(1)
	sfx("click", 1.6)
	a.glint = 1.0
	await wait(20)
	sight["fade"] = 6.0
	a.set_pose("aim", {"recoil": 1.0})
	sfx("gun", 1.9, -10.0)
	fx.append({"type": "streak", "p": (_whip_tip(a) + to) * 0.5, "len": absf(to.x - _whip_tip(a).x), "life": 0.6, "age": 0.0})
	impact(a, d, true)
	_sparks(to, dir, 4)
	d.set_pose("hurt", {"nod": -20})
	# the spent case
	fx.append({"type": "spark", "p": a.position + Vector2(dir * 6, -22), "v": Vector2(-dir * 40, -60), "col": Color(0.95, 0.8, 0.4), "life": 0.9, "age": 0.0})
	await wait(10)
	sfx("coin", 1.8, -8.0)
	await wait(14)
	a.set_pose("ready")
	await _crit_end(a, d)


## Hitman close critical: a quick walk in to arm's length, two shots to the chest (the second
## is the one), and he straightens his tie.
func anim_double_tap(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	a.trail = true
	await _run_to7(a, d.position.x - dir * (_reach(a, d) + 2.0), 9.0)
	a.trail = false
	a.set_pose("aim", {"ext": 0.6})
	await wait(5)
	for k in 2:
		a.set_pose("aim", {"ext": 0.6, "recoil": 1.0})
		sfx("gun", 1.9, -10.0)
		_sparks(_mid(d) + Vector2(-dir * 4, k * 3.0), dir, 3)
		if k == 0:
			_light_hit(a, d)
			d.reacting = true
			d.set_pose("hurt")
		else:
			impact(a, d, true)
		await wait(6)
		a.set_pose("aim", {"ext": 0.6})
		await wait(4)
	await wait(10)
	a.set_pose("idle", {"arm2": -60})
	await wait(20)
	await _crit_end(a, d)


## The hitman's Silencer: the lights go out. One quiet flash in the dark, from right beside
## the foe; when they come back up he is already putting the gun away.
func anim_hitman_silencer(a: Fighter, d: Fighter) -> void:
	var away := _away(a, d)
	await _tween_dim(0.95, 14)
	a.glint = 1.0
	await wait(8)
	for i in 6:
		a.alpha = 1.0 - float(i + 1) / 6.0
		await wait(1)
	await wait(14)
	a.position.x = clampf(d.position.x - away * 26.0, 20.0, W - 20.0)
	a.facing = away
	a.set_pose("aim", {"ext": 0.4, "recoil": 1.0})
	sfx("gun", 1.9, -6.0)
	fx.append({"type": "spark", "p": _whip_tip(a), "v": Vector2.ZERO, "col": Color(1.0, 0.9, 0.5), "life": 0.6, "age": 0.0})
	await wait(20)
	a.alpha = 1.0
	impact(a, d, true)
	d.shown_hp = d.hp  # no countdown: the bar simply empties
	await wait(10)
	a.set_pose("idle")
	await _tween_dim(0.0, 12)


## Praetorian Silencer: the guard who makes emperors, and unmakes them. The field dims; he
## walks up and holds out a golden crown, sets it on the foe's head, steps back and bows low.
## Rising from the bow, one stab. The crown topples off, and the bar simply empties.
func anim_praetorian_silencer(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _tween_dim(0.85, 12)
	# up to them at a walk, not a charge
	var stop := clampf(d.position.x - dir * (44.0 + d.front_pad + a.front_pad), 16.0, W - 16.0)
	var k := 0
	while absf(stop - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, stop, 2.5)
		a.facing = dir
		a.set_pose("run" if (k / 8) % 2 == 0 else "run2", {"lean": 4})
		k += 1
		await wait(1)
	# the crown, held out in both hands
	a.set_pose("ready", {"arm": 30, "sword": -84, "lean": 8})
	var head := _eye_pt(d) + Vector2(-d.facing * 1.0, -7.0 * d.size)
	var held := a.position + Vector2(dir * 15.0, -20.0)
	var crown := _custom(_draw_crown, held, {"ang": 0.0})
	sfx("shine", 1.2, -4.0)
	await wait(14)
	for i in 14:
		var f := smoothstep(0.0, 1.0, (i + 1) / 14.0)
		crown["p"] = held.lerp(head, f) + Vector2(0, -sin(f * PI) * 8.0)
		await wait(1)
	sfx("coin", 0.9, -4.0)
	fx.append({"type": "spark", "p": head + Vector2(0, -3), "v": Vector2.ZERO, "col": Color(1.0, 0.9, 0.4), "life": 0.7, "age": 0.0})
	await wait(8)
	# a step back, and a deep bow to the new emperor
	a.position.x -= dir * 4.0
	for i in 6:
		a.set_pose("idle", {"lean": 10.0 + 9.0 * (i + 1), "crouch": 1.0 + i, "arm": 80, "sword": -70})
		await wait(1)
	await wait(24)
	# up out of the bow, and in
	a.set_pose("thrust_wind", {"lean": -4})
	a.glint = 1.0
	var reach_x := d.position.x - dir * (_reach(a, d) - 6.0)
	for i in 4:
		a.position.x = lerpf(a.position.x, reach_x, 0.5 if i < 3 else 1.0)
		await wait(1)
	a.position.x = reach_x
	a.set_pose("thrust", {"echo": 1})
	sfx("swing1", 1.3, -4.0)
	_streak_fx(_aim_point(d) - Vector2(dir * 4.0, 0), 22.0)
	await wait(20)
	# the crown slips, and falls
	var c0: Vector2 = crown["p"]
	for i in 12:
		var f := (i + 1) / 12.0
		crown["p"] = c0 + Vector2(dir * 10.0 * f, (GROUND - 2.0 - c0.y) * f * f)
		crown["ang"] = dir * f * 1.6
		await wait(1)
	sfx("coin", 0.6, -2.0)
	impact(a, d, true)
	d.shown_hp = d.hp  # no countdown: the bar simply empties
	flash = 0.6
	await wait(12)
	a.set_pose("ready")
	a.stance = "low"
	await _tween_dim(0.0, 12)


## A small golden crown with three points and a red jewel, tipped by "ang".
func _draw_crown(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var r := float(e.get("ang", 0.0))
	var g := Color(1.0, 0.8, 0.25, e["life"])
	var dk := Color(0.6, 0.38, 0.08, e["life"])
	var pts := PackedVector2Array()
	for v: Vector2 in [Vector2(-5, 1.5), Vector2(-5, -3), Vector2(-3, -0.8), Vector2(0, -4.5), Vector2(3, -0.8), Vector2(5, -3), Vector2(5, 1.5)]:
		pts.append(p + v.rotated(r))
	L.draw_colored_polygon(pts, g)
	pts.append(pts[0])
	L.draw_polyline(pts, dk, 1.0)
	L.draw_line(p + Vector2(-5, 0.6).rotated(r), p + Vector2(5, 0.6).rotated(r), dk, 1.0)
	L.draw_rect(Rect2(p + Vector2(-0.5, -1.4).rotated(r), Vector2(1.2, 1.2)), Color(0.85, 0.1, 0.15, e["life"]))


# ---- the don ----

## The don's shot: a short burst from the hip; the last round is the one that counts.
func _drum_shot(a: Fighter, d: Fighter, outcome: String) -> void:
	if outcome == "crit":
		await _ranged_crit(a, d)
		return
	a.set_pose("aim")
	await wait(8)
	if outcome == "miss":
		_dodge(d, _away(a, d))
	for k in 4:
		a.set_pose("aim", {"recoil": 1.0, "flash": 1.0, "lean": -6 - k})
		_gunfire(a, d, outcome != "miss", 1.2, -4.0, k == 3)
		await wait(2)
		a.set_pose("aim", {"lean": -6})
		await wait(2)
	if outcome != "miss":
		impact(a, d, false)
	await wait(12)
	a.set_pose("ready")
	await wait(4)


## Don far critical: feet planted, and the trigger held down: the drum empties itself in a long
## clattering roar of muzzle flashes, walking up the foe, the last rounds knocking them back.
func anim_typewriter(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	a.set_pose("aim", {"stance": 10, "crouch": 4})
	await wait(8)
	d.reacting = true
	for i in 16:
		a.set_pose("aim", {"stance": 10, "crouch": 4, "lean": -8 + sin(i * 2.0) * 2.0, "sword": -i * 0.6, "recoil": 1.0 if i % 2 == 0 else 0.0, "flash": 1.0 if i % 2 == 0 else 0.0})
		_gunfire(a, d, true, 1.1 + (i % 3) * 0.08, -4.0, i % 4 == 0)
		if i % 4 == 3:
			_light_hit(a, d)
			d.set_pose("hurt")
			d.position.x = clampf(d.position.x + dir * 1.5, 20.0, W - 20.0)
		await wait(2)
	impact(a, d, true)
	shake = 6.0
	a.set_pose("aim", {"stance": 10, "crouch": 4})
	await _skid(d, dir * 16.0, 10)
	for i in 10:
		if i % 3 == 0:
			fx.append({"type": "puff", "p": _whip_tip(a), "v": Vector2(rng.randf_range(-4, 4), -14), "r": 1.6, "life": 0.7, "age": 0.0})
		await wait(1)
	await _crit_end(a, d)


## Don close critical: he walks up without hurrying, puts the stock into the foe's face, and
## empties a burst into them from the hip.
func anim_family_business(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _run_to7(a, d.position.x - dir * (_reach(a, d) + 4.0), 5.0)
	a.set_pose("ready", {"arm": -20, "sword": 180, "lean": 18, "stance": 9})
	sfx("swing1", 0.9)
	_light_hit(a, d)
	d.reacting = true
	d.set_pose("hurt", {"nod": -20})
	await wait(10)
	for k in 5:
		a.set_pose("aim", {"recoil": 1.0, "flash": 1.0, "lean": -8})
		_gunfire(a, d, true, 1.15, -3.0, k == 4)
		d.set_pose("hurt")
		await wait(3)
	impact(a, d, true)
	shake = 6.0
	a.set_pose("aim")
	await _skid(d, dir * 14.0, 10)
	await wait(14)
	await _crit_end(a, d)


# ---- the detective ----

## The detective's shot: the revolver up, a crack.
func _revolver_shot(a: Fighter, d: Fighter, outcome: String) -> void:
	if outcome == "crit":
		await _ranged_crit(a, d)
		return
	await _plain_shot(a, d, outcome, 10, 1.05)


## A great lens over the foe, its ring at "p", "k" (0 to 1) grown, with a red mark on the
## weak spot at "q".
func _draw_lens7(L: CanvasItem, e: Dictionary) -> void:
	var c: Vector2 = e["p"]
	var a: float = e["life"]
	var r: float = 22.0 * float(e["k"])
	if r <= 1.0:
		return
	L.draw_circle(c, r, Color(0.75, 0.9, 1.0, 0.18 * a))
	L.draw_arc(c, r, 0, TAU, 40, Color(0.85, 0.66, 0.25, a), 2.0)
	L.draw_line(c + Vector2(r * 0.7, r * 0.7), c + Vector2(r * 1.3, r * 1.3), Color(0.4, 0.26, 0.14, a), 3.0)
	if float(e["k"]) >= 1.0:
		var q: Vector2 = e["q"]
		L.draw_line(q + Vector2(-3, -3), q + Vector2(3, 3), Color(1, 0.2, 0.15, a), 1.5)
		L.draw_line(q + Vector2(-3, 3), q + Vector2(3, -3), Color(1, 0.2, 0.15, a), 1.5)


## Detective far critical: the glass up to the eye, and a great lens swings over the foe and
## finds the weak spot, marked in red; one shot, straight into it.
func anim_deduction(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	a.set_pose("ready", {"lens": true, "arm": 50, "sword": 60})
	sfx("shine", 1.3)
	var spot := _mid(d) + Vector2(-dir * 2.0, -4.0)
	var lens := _custom(_draw_lens7, spot + Vector2(-dir * 30, -20), {"k": 0.0, "q": spot})
	for i in 12:
		lens["k"] = (i + 1) / 12.0
		lens["p"] = (spot + Vector2(-dir * 30, -20)).lerp(spot, smoothstep(0.0, 1.0, (i + 1) / 12.0))
		await wait(1)
	sfx("click", 1.5)
	await wait(20)
	a.set_pose("aim")
	await wait(4)
	lens["fade"] = 5.0
	a.set_pose("aim", {"recoil": 1.0, "flash": 1.0})
	_gunfire(a, d, true, 1.0, 2.0)
	impact(a, d, true)
	_sparks(spot, dir, 5)
	shake = 5.0
	await wait(20)
	a.set_pose("ready")
	await _crit_end(a, d)


## Detective close critical: in close, a pistol-whip across the jaw with the revolver's butt,
## and the muzzle back on them for the shot that closes the case.
func anim_case_closed(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _run_to7(a, d.position.x - dir * (_reach(a, d) - 2.0), 9.0)
	a.set_pose("windup", {"arm": -100, "sword": 160})
	await wait(5)
	a.set_pose("slash", {"arm": 30, "sword": 150})
	sfx("swing1", 1.2)
	_light_hit(a, d)
	d.reacting = true
	d.set_pose("hurt", {"nod": -20})
	await wait(10)
	a.set_pose("aim", {"ext": 0.4, "recoil": 1.0, "flash": 1.0})
	_gunfire(a, d, true, 1.0, 2.0)
	impact(a, d, true)
	shake = 5.0
	await _skid(d, dir * 12.0, 10)
	await wait(14)
	await _crit_end(a, d)


# ---- the astronaut and the alien: ray guns ----

## A ray gun's shot (the astronaut's and the alien's): a whine as it charges, and one bolt in
## its own colour.
func _ray_shot(a: Fighter, d: Fighter, outcome: String) -> void:
	if outcome == "crit":
		await _ranged_crit(a, d)
		return
	var dir := a.facing
	sfx("click", 1.4)
	a.set_pose("aim")
	for i in 3:
		_embers(_whip_tip(a), 1, 1.5, a.pal["glow"])
		await wait(4)
	var aim := _mid(d)
	if outcome == "miss":
		_dodge(d, _away(a, d))
	var e := _glow_bolt(a, aim, 7.0, false)
	a.set_pose("aim", {"recoil": 1.0})
	await _until_x(e, aim.x, dir)
	if outcome != "miss":
		e["life"] = 0.0
		_embers(aim, 8, 4.0, a.pal["glow"])
		impact(a, d, false)
	await wait(10)
	a.set_pose("ready")
	await wait(6)


## A beam straight down from the sky onto x, "k" (0 to 1) wide, in colour "col".
func _draw_skybeam(L: CanvasItem, e: Dictionary) -> void:
	var x: float = e["p"].x
	var k: float = float(e["k"]) * e["life"]
	if k <= 0.0:
		return
	var c: Color = e["col"]
	var w := 16.0 * k
	L.draw_rect(Rect2(x - w, 0, w * 2.0, GROUND), Color(c.r, c.g, c.b, 0.35 * k))
	L.draw_rect(Rect2(x - w * 0.5, 0, w, GROUND), Color(c.r, c.g, c.b, 0.7 * k))
	L.draw_rect(Rect2(x - w * 0.2, 0, w * 0.4, GROUND), Color(1, 1, 1, 0.9 * k))
	L.draw_circle(Vector2(x, GROUND), w * 1.2, Color(1, 1, 1, 0.5 * k))


## Astronaut far critical: a flare up into the sky to mark the foe, a beep from the satellite
## overhead, and a column of light comes straight down on them.
func anim_orbital_strike(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	a.set_pose("aim", {"arm": -80, "sword": -86, "lean": -6})
	await wait(6)
	var e := _glow_bolt(a, _whip_tip(a) + Vector2(0, -200), 9.0, false)
	await wait(14)
	e["life"] = 0.0
	sfx("click", 1.8, 4.0)
	_text_pop("BEEP", Vector2(d.position.x - 12.0, 20.0), a.pal["glow"])
	a.set_pose("ready")
	await wait(16)
	var beam := _custom(_draw_skybeam, d.position, {"k": 0.0, "col": a.pal["glow"]})
	sfx("thunder", 1.3)
	d.reacting = true
	for i in 26:
		beam["k"] = minf(1.0, (i + 1) / 5.0) * (1.0 + 0.1 * sin(i * 2.0))
		if i % 8 == 4:
			_light_hit(a, d)
		d.set_pose("hurt", {"crouch": 6})
		if i % 3 == 0:
			_embers(Vector2(d.position.x, GROUND - 2.0), 3, 8.0, a.pal["glow"])
		await wait(1)
	impact(a, d, true)
	flash = 0.6
	shake = 8.0
	beam["fade"] = 4.0
	_dust(d.position)
	await wait(24)
	await _crit_end(a, d)


## Astronaut close critical: the pack lights and she floats up and over in a slow bound,
## hangs above the foe, and fires straight down into them before she settles.
func anim_zero_g(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var x0 := a.position.x
	var x1 := clampf(d.position.x - dir * 18.0, 20.0, W - 20.0)
	sfx("wind", 1.4)
	for i in 24:
		var f := (i + 1) / 24.0
		a.position = Vector2(lerpf(x0, x1, smoothstep(0.0, 1.0, f)), GROUND - sin(f * PI * 0.5) * 34.0)
		a.set_pose("jump", {"jets": 1.0, "lean": -6})
		await wait(1)
	var down := _aim_at(a, _mid(d))
	a.set_pose("aim", {"jets": 0.6, "arm": down, "sword": down})
	await wait(10)
	var e := _glow_bolt(a, _mid(d), 8.0, true)
	await wait(3)
	e["life"] = 0.0
	impact(a, d, true)
	_embers(_mid(d), 14, 6.0, a.pal["glow"])
	shake = 6.0
	for i in 16:
		var f := (i + 1) / 16.0
		a.position.y = GROUND - (1.0 - f * f) * 34.0
		a.position.x = clampf(a.position.x - dir * 1.2, 20.0, W - 20.0)
		a.set_pose("jump", {"jets": 0.5 * (1.0 - f)})
		await wait(1)
	a.position.y = GROUND
	_dust(a.position)
	a.set_pose("ready")
	await wait(12)
	await _crit_end(a, d)


## A flying saucer at "p", "beam" (0 to 1) shining its tractor beam down to the ground.
func _draw_saucer(L: CanvasItem, e: Dictionary) -> void:
	var c: Vector2 = e["p"]
	var a: float = e["life"]
	var bm: float = e["beam"]
	if bm > 0.0:
		L.draw_colored_polygon(PackedVector2Array([c + Vector2(-5, 3), c + Vector2(5, 3), Vector2(c.x + 22, GROUND), Vector2(c.x - 22, GROUND)]), Color(0.6, 1.0, 0.7, 0.3 * bm * a))
	L.draw_circle(c + Vector2(0, -3), 6.0, Color(0.6, 0.9, 1.0, 0.85 * a))
	L.draw_colored_polygon(PackedVector2Array([c + Vector2(-18, 0), c + Vector2(-8, -4), c + Vector2(8, -4), c + Vector2(18, 0), c + Vector2(8, 4), c + Vector2(-8, 4)]), Color(0.6, 0.64, 0.7, a))
	L.draw_line(c + Vector2(-18, 0), c + Vector2(18, 0), Color(0.35, 0.38, 0.45, a), 1.0)
	for i in 5:
		var on := int(e["age"] * 12.0 + i) % 2 == 0
		L.draw_circle(c + Vector2(-12 + i * 6, 1), 1.0, Color(1, 0.9, 0.3, a) if on else Color(0.3, 1, 0.5, a))


## Alien far critical: a whistle up at the sky, a saucer drops in over the foe, the beam lifts
## them off their feet and zaps them, and drops them.
func anim_abduction(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	a.set_pose("aim", {"arm": -70, "sword": -80, "psi": 1.0})
	var over := Vector2(d.position.x, 36.0 - _tall(d) * 0.5)
	var ufo := _custom(_draw_saucer, Vector2(over.x - dir * 160.0, 10.0), {"beam": 0.0})
	for i in 16:
		ufo["p"] = Vector2(over.x - dir * 160.0, 10.0).lerp(over, smoothstep(0.0, 1.0, (i + 1) / 16.0))
		await wait(1)
	sfx("shine", 0.7)
	a.set_pose("ready", {"psi": 0.6})
	d.reacting = true
	var lift := 0.0 if _hefty(d) else 22.0
	var y0 := d.position.y
	for i in 24:
		ufo["beam"] = minf(1.0, (i + 1) / 4.0)
		d.position.y = y0 - lift * smoothstep(0.0, 1.0, (i + 1) / 24.0)
		d.set_pose("hurt", {"lean": sin(i * 0.5) * 10.0})
		if i == 16:
			_light_hit(a, d)
		await wait(1)
	# the zap, and drop
	fx.append({"type": "streak", "p": (ufo["p"] + _mid(d)) * 0.5, "len": 6.0, "life": 0.6, "age": 0.0})
	sfx("thunder", 1.6)
	ufo["beam"] = 0.0
	for i in 5:
		d.position.y = lerpf(y0 - lift, y0, (i + 1) / 5.0)
		await wait(1)
	d.position.y = y0
	impact(a, d, true)
	shake = 7.0
	_dust(d.position)
	_embers(_mid(d), 10, 6.0, a.pal["glow"])
	ufo["v"] = Vector2(dir * 300.0, -160.0)
	ufo["fade"] = 1.5
	await wait(24)
	await _crit_end(a, d)


## Rings of thought rolling out from "p" to "q": "k" (0 to 1) of the way, in "col".
func _draw_psiwave(L: CanvasItem, e: Dictionary) -> void:
	var c: Color = e["col"]
	var a: float = e["life"]
	var p: Vector2 = e["p"]
	var q: Vector2 = e["q"]
	for i in 4:
		var f := fposmod(float(e["k"]) - i * 0.18, 1.0)
		if float(e["k"]) < i * 0.18:
			continue
		var m := p.lerp(q, f)
		L.draw_arc(m, 4.0 + f * 10.0, -0.9 + (0.0 if q.x > p.x else PI), 0.9 + (0.0 if q.x > p.x else PI), 12, Color(c.r, c.g, c.b, a * (1.0 - f * 0.5)), 1.5)


## Alien close critical: its great head swells with light, it presses two fingers to its brow,
## and rings of thought roll out over the foe until their head rings with it.
func anim_mind_blast(a: Fighter, d: Fighter) -> void:
	a.set_pose("ready", {"psi": 1.0, "arm2": -100, "arm": 60})
	sfx("eclipse", 1.4)
	await wait(10)
	var head := a.position + Vector2(a.facing * 3, -30.0 * a.size)
	var w := _custom(_draw_psiwave, head, {"q": _mid(d) + Vector2(0, -6), "k": 0.0, "col": a.pal["glow"]})
	d.reacting = true
	for i in 30:
		w["k"] = (i + 1) / 10.0
		if i % 10 == 9 and i < 29:
			_light_hit(a, d)
			d.set_pose("hurt", {"nod": -20})
		await wait(1)
	w["fade"] = 5.0
	impact(a, d, true)
	flash = 0.5
	shake = 5.0
	_embers(_mid(d) + Vector2(0, -8), 12, 6.0, a.pal["glow"])
	d.set_pose("hurt", {"crouch": 6, "nod": -30})
	await wait(24)
	a.set_pose("ready")
	await _crit_end(a, d)


# ---- the magitek drone ----

## The drone's shot: the turret heats and spits two bolts, the second the one that counts.
func _turret_shot(a: Fighter, d: Fighter, outcome: String) -> void:
	if outcome == "crit":
		await _ranged_crit(a, d)
		return
	var dir := a.facing
	sfx("click", 1.3)
	var aim := _mid(d)
	var down := _aim_at(a, aim)
	for i in 12:
		a.set_pose("aim", {"sword": down, "charge": (i + 1) / 12.0})
		await wait(1)
	if outcome == "miss":
		_dodge(d, _away(a, d))
	var last := {}
	for k in 2:
		last = _glow_bolt(a, aim + Vector2(0, (k - 1) * 4.0), 8.0, false)
		a.set_pose("aim", {"sword": down, "lean": -6})
		await wait(4)
		a.set_pose("aim", {"sword": down})
		await wait(3)
	await _until_x(last, aim.x, dir)
	if outcome != "miss":
		last["life"] = 0.0
		_embers(aim, 6, 4.0, a.pal["glow"])
		impact(a, d, false)
	await wait(10)
	a.set_pose("ready")
	await wait(4)


## Magitek drone far critical: it climbs, a red scan sweeps the foe top to bottom, the lock
## tightens three times, and the turret lets go one long, thick beam.
func anim_target_lock(a: Fighter, d: Fighter) -> void:
	var c := _mid(d)
	a.set_pose("crit_ready")
	var ring := {"type": "reticle", "p": c + Vector2(0, -26), "r": 22.0, "lock": 0, "life": 1.0, "age": 0.0}
	fx.append(ring)
	for i in 12:
		ring["p"] = (c + Vector2(0, -26)).lerp(c, (i + 1) / 12.0)
		await wait(1)
	for k in 3:
		ring["lock"] = k + 1
		sfx("click", 1.5 + k * 0.2, 4.0)
		for i in 6:
			ring["r"] = 22.0 - (k + (i + 1) / 6.0) * 4.0
			await wait(1)
		await wait(2)
	var down := _aim_at(a, c)
	for i in 10:
		a.set_pose("aim", {"sword": down, "alt": 20, "charge": (i + 1) / 10.0})
		_embers(_whip_tip(a), 1, 2.0, a.pal["glow"])
		await wait(1)
	ring["life"] = 0.0
	var beam := _custom(_draw_beamline, _whip_tip(a), {"q": c, "col": a.pal["glow"], "w": 3.0, "fade": 2.0})
	sfx("thunder", 1.5)
	flash = 0.5
	impact(a, d, true)
	shake = 7.0
	for i in 14:
		beam["p"] = _whip_tip(a)
		a.set_pose("aim", {"sword": down, "alt": 20, "lean": -8, "charge": 1.0})
		_embers(c, 2, 5.0, a.pal["glow"])
		await wait(1)
	await wait(10)
	a.set_pose("ready")
	await _crit_end(a, d)


## Magitek drone close critical: its rotors scream up and it rams the foe spinning, grinding
## sparks off them, then puts the turret against them and fires.
func anim_rotor_ram(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	for i in 10:
		a.set_pose("ready", {"spin": (i + 1) / 10.0})
		await wait(1)
	sfx("wind", 1.6)
	a.trail = true
	var stop := d.position.x - dir * maxf(14.0, d.front_pad + 12.0)
	while absf(stop - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, stop, 10.0)
		a.set_pose("charge", {"spin": 1.0})
		await wait(1)
	a.trail = false
	d.reacting = true
	for i in 12:
		a.set_pose("charge", {"spin": 1.0, "lean": 30 + sin(i * 1.5) * 6.0})
		_sparks(_mid(d) + Vector2(-dir * 6, rng.randf_range(-4, 4)), -dir, 2)
		if i % 6 == 0:
			_light_hit(a, d)
			d.set_pose("hurt")
		await wait(1)
	var down := _aim_at(a, _mid(d))
	a.set_pose("aim", {"sword": down, "charge": 1.0})
	await wait(4)
	sfx("gun", 0.8, 2.0)  # point blank: a blast at the muzzle, no bolt to fly
	flash = 0.4
	_embers(_whip_tip(a), 6, 3.0, a.pal["glow"])
	impact(a, d, true)
	_embers(_mid(d), 12, 6.0, a.pal["glow"])
	shake = 6.0
	await _skid(d, dir * 16.0, 10)
	a.set_pose("ready")
	await wait(12)
	await _crit_end(a, d)


# ---- the boomerang hunter ----

## A boomerang spinning at "p", "size" times the boomerang hunter's (the giant boomerang's
## is about 2.5, painted with white dots).
func _draw_boomerang(L: CanvasItem, e: Dictionary) -> void:
	var c: Vector2 = e["p"]
	var a: float = e["life"]
	var s: float = e["spin"]
	var k: float = e.get("size", 1.0)
	var u := Vector2.from_angle(s) * 6.0 * k
	var v := Vector2.from_angle(s + 2.0) * 6.0 * k
	if k > 1.5:
		L.draw_line(c - u * 0.2, c + u, Color(0.0, 0.0, 0.0, 0.35 * a), 2.0 * k + 1.0)
		L.draw_line(c - u * 0.2, c + v, Color(0.0, 0.0, 0.0, 0.35 * a), 2.0 * k + 1.0)
	L.draw_line(c - u * 0.2, c + u, Color(0.66, 0.42, 0.2, a), 2.0 * minf(k, 1.6))
	L.draw_line(c - u * 0.2, c + v, Color(0.66, 0.42, 0.2, a), 2.0 * minf(k, 1.6))
	if k > 1.5:
		for i in 3:
			L.draw_circle(c + u * (0.3 + i * 0.25), 0.6, Color(0.94, 0.92, 0.88, a))
			L.draw_circle(c + v * (0.3 + i * 0.25), 0.6, Color(0.82, 0.47, 0.16, a))
	else:
		L.draw_circle(c + u, 1.0, Color(0.8, 0.25, 0.18, a))
		L.draw_circle(c + v, 1.0, Color(0.8, 0.25, 0.18, a))


## Flies the boomerang out from a's hand to x and back on a loop "high" px tall (negative:
## below the line), over `frames`; at the far end, call `at_far` (if valid). "size" scales the
## boomerang (see _draw_boomerang).
func _boomerang_loop(a: Fighter, x: float, high: float, frames: int, at_far: Callable = Callable(), size := 1.0) -> void:
	var p0 := _whip_tip(a)
	var b := _custom(_draw_boomerang, p0, {"spin": 0.0, "size": size})
	for i in frames:
		var f := (i + 1) / float(frames)
		b["p"] = Vector2(lerpf(p0.x, x, sin(f * PI)), p0.y - sin(f * TAU) * high * 0.5)
		b["spin"] = float(b["spin"]) + 0.7
		if i % 6 == 0:
			sfx("whoosh", 1.3)
		if i == frames / 2 and at_far.is_valid():
			at_far.call()
		await wait(1)
	b["life"] = 0.0


## The boomerang hunter's throw: a sidearm throw, the boomerang curves out to the foe and comes
## back to his hand.
func _boomerang_shot(a: Fighter, d: Fighter, outcome: String) -> void:
	if outcome == "crit":
		await _ranged_crit(a, d)
		return
	a.set_pose("aim")
	await wait(10)
	a.set_pose("slash")
	sfx("throw")
	if outcome == "miss":
		_dodge(d, _away(a, d))
	var on_hit := func() -> void:
		if outcome != "miss":
			impact(a, d, false)
	await _boomerang_loop(a, d.position.x, 18.0, 30, on_hit)
	a.set_pose("slash_up")
	sfx("light", 0.8)
	await wait(10)
	a.set_pose("ready")
	await wait(4)


## Boomerang far critical: one thrown high and one thrown low, on two loops that cross on the
## foe: the first clips them, the second hits home, and both come back to his hands.
func anim_crossfire(a: Fighter, d: Fighter) -> void:
	a.set_pose("aim")
	await wait(6)
	a.set_pose("slash")
	sfx("throw")
	_boomerang_loop(a, d.position.x, 40.0, 36, func() -> void:
		_light_hit(a, d)
		d.reacting = true
		d.set_pose("hurt"))
	await wait(8)
	a.set_pose("aim", {"arm": 150, "sword": 120, "lean": 4})
	await wait(4)
	a.set_pose("slash", {"arm": 40, "lean": 26, "crouch": 6})
	sfx("throw", 0.9)
	await _boomerang_loop(a, d.position.x, -14.0, 32, func() -> void:
		impact(a, d, true)
		shake = 5.0
		d.set_pose("hurt", {"crouch": 6}))
	a.set_pose("slash_up")
	sfx("light", 0.8)
	await wait(18)
	await _crit_end(a, d)


## Boomerang close critical: thrown wide, it swings out past the foe; he runs in and lands a
## punch, and the boomerang comes round and takes them across the back of the head.
func anim_from_behind(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	a.set_pose("aim")
	await wait(4)
	a.set_pose("slash")
	sfx("throw")
	var p0 := _whip_tip(a)
	var bx := d.position.x + dir * 40.0
	var b := _custom(_draw_boomerang, p0, {"spin": 0.0})
	var stop := d.position.x - dir * (_reach(a, d) - 6.0)
	var x0 := a.position.x
	var arrived := false
	for i in 40:
		var f := (i + 1) / 40.0
		# out high past the foe, round behind them, and back in at head height
		b["p"] = Vector2(lerpf(p0.x, bx, sin(f * PI * 0.62) / sin(PI * 0.62)), p0.y - 30.0 * sin(f * PI) + 6.0 * f)
		b["spin"] = float(b["spin"]) + 0.7
		if i < 16:
			a.position.x = lerpf(x0, stop, (i + 1) / 16.0)
			a.set_pose("run" if (i / 4) % 2 == 0 else "run2")
		elif i == 16:
			a.set_pose("slash", {"arm": 0, "sword": 0, "ext": 2.0})
			sfx("swing1", 1.2)
			_light_hit(a, d)
			d.reacting = true
			d.set_pose("hurt")
		if i % 6 == 0:
			sfx("whoosh", 1.3)
		await wait(1)
	b["life"] = 0.0
	impact(a, d, true)
	shake = 5.0
	_sparks(d.position + Vector2(dir * 4, -26.0 - _tall(d)), -dir, 5)
	d.set_pose("hurt", {"lean": 20, "nod": 30})
	a.set_pose("slash_up")
	await wait(20)
	await _crit_end(a, d)


# ---- the satyr ----

## The satyr's shot: the sling whirled overhead, the arm whipped through, a stone at the head.
func _satyr_sling(a: Fighter, d: Fighter, outcome: String) -> void:
	if outcome == "crit":
		await _ranged_crit(a, d)
		return
	var dir := a.facing
	a.set_pose("aim", {"whirl": 0.6})
	await wait(8)
	a.set_pose("aim")
	await wait(8)
	a.set_pose("slash")
	var p1 := _head_pt(a, d)
	if outcome == "miss":
		_dodge(d, _away(a, d))
		p1 = d.position + Vector2(dir * 26, -14)
	await _stone_fly(_whip_tip(a), p1, 9.0, 6.0, false)
	if outcome != "miss":
		impact(a, d, false)
	await wait(12)
	a.set_pose("ready")
	await wait(6)


## Satyr far critical: two great goat bounds forward, the sling whirling, and from the top of
## the second the stone comes down on the foe's head like a hammer.
func anim_goat_leap(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var x0 := a.position.x
	var gap := absf(d.position.x - x0)
	var hop := minf(28.0, maxf(0.0, (gap - 60.0) * 0.5))
	for k in 2:
		var from := a.position.x
		var tall := 16.0 if k == 0 else 34.0
		for i in 14:
			var f := (i + 1) / 14.0
			a.position = Vector2(from + dir * hop * f, GROUND - sin(f * PI * (1.0 if k == 0 else 0.5)) * tall)
			a.set_pose("jump", {"whirl": 1.0})
			if i % 5 == 0:
				sfx("whoosh", 1.0 + k * 0.2)
			await wait(1)
		if k == 0:
			_dust(a.position)
	a.glint = 1.0
	a.set_pose("slash", {"lean": 30})
	flash = 0.3
	await _stone_fly(_whip_tip(a), _head_pt(a, d), 12.0, -4.0, true)
	impact(a, d, true)
	shake = 6.0
	_text_pop("CRACK!", d.position + Vector2(-16, -62), Color(0.85, 1.0, 0.6))
	d.set_pose("hurt", {"nod": 30, "crouch": 6})
	var y0 := a.position.y
	for i in 10:
		a.position.y = lerpf(y0, GROUND, ((i + 1) / 10.0) * ((i + 1) / 10.0))
		a.set_pose("jump")
		await wait(1)
	a.position.y = GROUND
	_dust(a.position)
	a.set_pose("ready")
	await wait(14)
	await _crit_end(a, d)


## Satyr close critical: a stone to stagger them, then head down and a charge on goat legs that
## ends in both horns in their middle.
func anim_headbutt(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	a.set_pose("aim", {"whirl": 1.0})
	await wait(8)
	a.set_pose("slash")
	await _stone_fly(_whip_tip(a), _head_pt(a, d), 10.0, 4.0, false)
	_light_hit(a, d)
	d.reacting = true
	d.set_pose("hurt")
	a.trail = true
	var stop := d.position.x - dir * maxf(16.0, _reach(a, d) - 10.0)
	while absf(stop - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, stop, 9.0)
		a.set_pose("charge")
		await wait(1)
	a.trail = false
	impact(a, d, true)
	sfx("thud", 0.9)
	shake = 8.0
	await _skid(d, dir * 26.0, 14)
	a.set_pose("ready")
	await wait(14)
	await _crit_end(a, d)


# ---- batch 8: music, stage and whips, shared ----

const B8_SAND := [Color(0.95, 0.8, 0.5), Color(0.85, 0.65, 0.38), Color(1.0, 0.93, 0.75)]


## A batch 8 caster's turn: its own spell for a plain hit or a miss, its critical for a crit
## (the charge-up has already played).
func _b8_cast(a: Fighter, d: Fighter, outcome: String) -> void:
	if outcome == "crit":
		await _ranged_crit(a, d)
		return
	var col: Color = a.pal["glow"]
	a.set_pose("cast")
	fx.append({"type": "circle", "p": a.position, "col": col, "life": 1.0, "age": 0.0})
	sfx("cast")
	a.glint = 0.8
	await wait(16)
	a.set_pose("cast_up")
	await wait(1)
	var tp := _mid(d)
	if outcome == "miss":
		_dodge(d, _away(a, d))
	match a.cls:
		"komuso":
			await _b8_song(a, tp, [col, Color(0.92, 0.95, 1.0), NOTE_COLS[0]], 0.7, false)
		"maestro":
			await _b8_song(a, tp, [col, Color.WHITE, Color(1.0, 0.7, 0.35)], 1.1, false)
		"harpyharpist":
			await _b8_song(a, tp, NOTE_COLS, 1.25, false)
		"conch":
			await _b8_song(a, tp, [col, Color(0.6, 0.85, 1.0), Color(0.95, 0.85, 0.75)], 0.55, false)
		"demonguitar":
			await _b8_song(a, tp, [col, Color(1.0, 0.65, 0.2), Color(1.0, 0.9, 0.5)], 0.8, true)
		"bellydancer":
			await _b8_sand(a, tp, 16)
		"illusionist":
			await _b8_cards(a, tp, 3)
	if outcome != "miss":
		impact(a, d, false)
	await wait(14)
	a.set_pose("ready")
	await wait(4)


## A batch 8 musician's song, after the bard's: three notes leave the instrument one after
## another and bob along a wave to tp, ripples of sound following them, each bursting in a
## ring there. "cols" colour the notes in turn, "pitch" tunes the song, and "hot" trails fire.
func _b8_song(a: Fighter, tp: Vector2, cols: Array, pitch: float, hot: bool) -> void:
	var from := _whip_tip(a)
	sfx("song", pitch)
	var notes := []
	for i in 3:
		var nt := {"type": "note", "p": from, "s": 1.3, "col": cols[i % cols.size()], "pair": i % 2 == 1,
			"k": -i * 0.22, "ph": rng.randf_range(0.0, TAU), "life": 1.0, "age": 0.0}
		fx.append(nt)
		notes.append(nt)
	_sound_ring(from, a.facing, 50.0, cols[0])
	var done := false
	var fr := 0
	while not done:
		done = true
		fr += 1
		if fr % 8 == 0 and fr < 30:
			_sound_ring(from, a.facing, 50.0, cols[fr / 8 % cols.size()])
		for nt: Dictionary in notes:
			nt["k"] = float(nt["k"]) + 0.05
			var k := clampf(float(nt["k"]), 0.0, 1.0)
			nt["p"] = from.lerp(tp, k) + Vector2(0, sin(k * TAU * 1.5 + float(nt["ph"])) * 7.0 * (1.0 - k))
			if hot and fr % 2 == 0 and k < 1.0:
				_embers(nt["p"], 1, 1.5, nt["col"])
			if k < 1.0:
				done = false
			elif float(nt["life"]) > 0.0:
				nt["life"] = 0.0
				_sound_ring(tp, 0, 60.0, nt["col"])
				flash = maxf(flash, 0.15)
		await wait(1)


## A twisting ribbon of sand from the dancer's hand to tp.
func _b8_sand(a: Fighter, tp: Vector2, frames: int) -> void:
	var from := _whip_tip(a)
	sfx("wind", 1.2)
	for i in frames:
		var k := (i + 1.0) / frames
		var q := from.lerp(tp, k)
		for j in 3:
			var ang := k * TAU * 2.0 + j * TAU / 3.0
			fx.append({"type": "spark", "p": q + Vector2(0, sin(ang) * 6.0), "v": Vector2(rng.randf_range(-20, 20), rng.randf_range(-20, 20)), "col": B8_SAND[j], "life": 0.6, "age": 0.0})
		await wait(1)
	_burst(tp, 10, B8_SAND[0], B8_SAND[2], 100.0)
	_dust(Vector2(tp.x, GROUND))


## A fan of n cards flicked from the wand at tp.
func _b8_cards(a: Fighter, tp: Vector2, n: int) -> void:
	var from := _whip_tip(a)
	var cards := []
	for i in n:
		var e := {"type": "card", "p": from, "v": (tp + Vector2(0, (i - (n - 1) * 0.5) * 5.0) - from).normalized() * 330.0, "life": 1.0, "age": 0.0}
		fx.append(e)
		cards.append(e)
		sfx("throw", 1.5)
		await wait(2)
	await _until_x(cards[n - 1], tp.x, a.facing)
	for e: Dictionary in cards:
		e["life"] = 0.0
	_burst(tp, 6, Color.WHITE, Color(0.8, 0.1, 0.2), 80.0)


## Brings a up to "gap" px from d (more from a big foe) over "frames", in pose n; a run
## alternates its two strides. Stays put if already that close.
func _b8_step_in(a: Fighter, d: Fighter, gap: float, frames: int, n := "run", extra: Dictionary = {}) -> void:
	var x0 := a.position.x
	var x1 := clampf(d.position.x - a.facing * (gap + d.front_pad), 16.0, W - 16.0)
	if (x1 - x0) * a.facing < 4.0:
		return
	for i in frames:
		a.position.x = lerpf(x0, x1, smoothstep(0.0, 1.0, (i + 1.0) / frames))
		var pn := n
		if n == "run" and i % 8 >= 4:
			pn = "run2"
		a.set_pose(pn, extra)
		if i % 6 == 0:
			_dust(a.position)
		await wait(1)


## Where d's knees are, in a's figure space: for a whip wound round the legs.
func _knee_pt(a: Fighter, d: Fighter) -> Vector2:
	return Vector2((d.position.x - a.position.x) * a.facing, d.position.y - 7.0 - a.position.y) / (Fighter.S * a.size)


## A whip cracked at d from a's hand: five frames out, then the crack.
func _b8_crack(a: Fighter, d: Fighter) -> void:
	var aim := _aim_pt(a, d)
	for i in 5:
		var f := (i + 1) / 5.0
		a.set_pose("slash", {"aim": aim, "lash": f * f * (3.0 - 2.0 * f), "fling": 1.0})
		await wait(1)
	a.set_pose("slash", {"aim": aim, "lash": 1.0, "fling": 1.0, "crack": true})


# ---- the komuso ----

## A ghostly temple bell, the middle of its rim at p: "a" how solid it is, "wob" how hard it shakes.
func _draw_b8_bell(L: CanvasItem, e: Dictionary) -> void:
	var a: float = float(e["a"]) * float(e["life"])
	if a <= 0.01:
		return
	var p: Vector2 = e["p"] + Vector2(sin(float(e["age"]) * 50.0) * float(e["wob"]), 0)
	var body := Color(0.75, 0.62, 0.3, 0.5 * a)
	var lit := Color(1.0, 0.92, 0.6, 0.85 * a)
	var pts := PackedVector2Array([p + Vector2(-22, 0), p + Vector2(-19, -6), p + Vector2(-15, -30), p + Vector2(-13, -40), p + Vector2(-6, -45), p + Vector2(6, -45), p + Vector2(13, -40), p + Vector2(15, -30), p + Vector2(19, -6), p + Vector2(22, 0)])
	L.draw_colored_polygon(pts, body)
	L.draw_polyline(pts, lit, 1.2)
	L.draw_line(p + Vector2(-22, 0), p + Vector2(22, 0), lit, 1.6)
	L.draw_line(p + Vector2(-18, -10), p + Vector2(18, -10), lit, 1.0)
	L.draw_line(p + Vector2(-15, -28), p + Vector2(15, -28), lit, 1.0)
	for i in 3:
		for j in 2:
			L.draw_circle(p + Vector2(-8 + i * 8, -36 + j * 4), 1.0, lit)
	L.draw_arc(p + Vector2(0, -48), 3.0, 0.0, TAU, 10, lit, 1.2)


## Komuso far critical: one long low note from the flute, and a temple bell of light comes
## down over the foe. The note strikes it; it rings once, very loud.
func anim_empty_bell(a: Fighter, d: Fighter) -> void:
	var col: Color = a.pal["glow"]
	a.set_pose("cast", {"lean": -6})
	sfx("song", 0.5, 3.0)
	var bell := _custom(_draw_b8_bell, Vector2(d.position.x, -10.0), {"a": 0.0, "wob": 0.0})
	var rest := d.position.y + 2.0
	for i in 22:
		var f := (i + 1) / 22.0
		if i % 4 == 0:
			_sound_ring(_whip_tip(a), a.facing, 40.0, col)
		bell["a"] = minf(1.0, f * 1.6)
		bell["p"] = Vector2(d.position.x, lerpf(-10.0, rest, f * f))
		await wait(1)
	sfx("thud", 0.6, 4.0)
	shake = 4.0
	_dust(d.position + Vector2(-16, 0))
	_dust(d.position + Vector2(16, 0))
	a.set_pose("cast_up", {"lean": -14})
	await wait(20)
	# the note arrives
	d.reacting = true
	bell["wob"] = 2.4
	impact(a, d, true)
	sfx("purge", 0.5, 6.0)
	sfx("boom", 0.7)
	shake = 9.0
	flash = 0.5
	for i in 4:
		_sound_ring(d.position + Vector2(0, -22), 0, 70.0 + i * 30.0, col if i % 2 == 0 else Color(1.0, 0.92, 0.6))
	for i in 20:
		bell["wob"] = 2.4 * (1.0 - (i + 1) / 20.0)
		d.set_pose("hurt", {"lean": -20, "crouch": 4})
		if i % 6 == 0:
			_sound_ring(d.position + Vector2(0, -22), 0, 90.0, Color(1.0, 0.92, 0.6))
		await wait(1)
	bell["fade"] = 2.5
	await wait(8)
	await _crit_end(a, d)


## Komuso close critical: the flute is heavy bamboo, root end and all. A jab to the middle,
## then down on the crown like a temple drum.
func anim_root_end(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _b8_step_in(a, d, 22.0, 12)
	a.set_pose("thrust")
	sfx("swing", 1.2)
	await wait(3)
	_light_hit(a, d)
	_ring_fx(_whip_tip(a), 3.0)
	await wait(6)
	a.set_pose("windup")
	sfx("swing", 0.8)
	await wait(14)
	a.set_pose("slash", {"echo": 2})
	await wait(2)
	impact(a, d, true)
	sfx("thud", 0.8, 4.0)
	sfx("song", 0.5, 2.0)
	shake = 8.0
	_ring_fx(d.position + Vector2(0, -34 - _tall(d)), 8.0)
	_sound_ring(d.position + Vector2(0, -30 - _tall(d)), 0, 70.0, a.pal["glow"])
	await _skid(d, dir * (6.0 if _hefty(d) else 16.0), 14, {"crouch": 6, "lean": -14})
	await wait(10)
	await _crit_end(a, d)


# ---- the maestro ----

## A stave of five lines of light from p to "q", drawn in as "k" goes to 1.
func _draw_b8_stave(L: CanvasItem, e: Dictionary) -> void:
	var a: float = float(e["life"])
	var p: Vector2 = e["p"]
	var q: Vector2 = e["q"]
	var k: float = clampf(float(e["k"]), 0.0, 1.0)
	var c := Color(1.0, 0.86, 0.45, 0.8 * a)
	for i in 5:
		var o := Vector2(0, i * 3.0 + sin(float(e["age"]) * 6.0 + i) * 0.6)
		L.draw_line(p + o, p.lerp(q, k) + o, c, 1.0)
	if k > 0.3:
		L.draw_line(p + Vector2(0, -1), p + Vector2(0, 13), c, 1.4)


## Maestro far critical: three beats of the baton, a note to the foe on each; then both arms
## up, the music written across the sky between them, and the downbeat.
func anim_fortissimo(a: Fighter, d: Fighter) -> void:
	var col: Color = a.pal["glow"]
	for k in 3:
		a.set_pose("cast")
		await wait(5)
		a.set_pose("cast_up")
		sfx("song", 1.0 + k * 0.15)
		var from := _whip_tip(a)
		var nt := {"type": "note", "p": from, "s": 1.6, "col": col, "pair": k == 1, "life": 1.0, "age": 0.0}
		fx.append(nt)
		for i in 6:
			nt["p"] = from.lerp(_mid(d), (i + 1) / 6.0)
			await wait(1)
		nt["life"] = 0.0
		_light_hit(a, d)
		_sound_ring(_mid(d), 0, 40.0, col)
	a.set_pose("crit_ready")
	var y := d.position.y - 64.0 - _tall(d)
	var stave := _custom(_draw_b8_stave, Vector2(a.position.x, y), {"q": Vector2(d.position.x + a.facing * 20.0, y), "k": 0.0})
	sfx("cast", 0.7, 4.0)
	for i in 14:
		stave["k"] = (i + 1) / 14.0
		await wait(1)
	await wait(8)
	# the downbeat
	a.set_pose("cast_up", {"lean": 18, "crouch": 4, "echo": 2})
	d.reacting = true
	impact(a, d, true)
	sfx("song", 0.6, 6.0)
	sfx("boom", 0.9)
	shake = 9.0
	flash = 0.4
	for i in 4:
		_sound_ring(_mid(d), 0, 60.0 + i * 25.0, col if i % 2 == 0 else Color.WHITE)
	for i in 6:
		fx.append({"type": "note", "p": Vector2(lerpf(a.position.x, d.position.x, (i + 1) / 6.0), y + 6.0), "s": 1.5, "col": col, "pair": i % 2 == 0, "life": 1.0, "age": 0.0})
	stave["fade"] = 2.0
	await _stay_hurt(d, 18, {"lean": -24, "crouch": 3})
	await _crit_end(a, d)


## Maestro close critical: two taps of the baton on the foe's head, in time, as on a music
## stand; then the cut-off, a sharp circle of the baton closed into a fist.
func anim_cut_off(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var col: Color = a.pal["glow"]
	await _b8_step_in(a, d, 20.0, 12)
	for k in 2:
		a.set_pose("windup", {"arm": -60, "sword": -40})
		await wait(5)
		a.set_pose("thrust", {"arm": -20, "sword": 10})
		sfx("click", 1.6, 4.0)
		_light_hit(a, d)
		_ring_fx(_whip_tip(a), 3.0)
		await wait(5)
	a.set_pose("crit_ready")
	await wait(6)
	a.set_pose("slash", {"echo": 3})
	_arc(a, -110, 80, 22, col)
	sfx("swing", 1.3)
	await wait(2)
	impact(a, d, true)
	sfx("song", 0.7, 4.0)
	shake = 7.0
	_burst(_mid(d), 14, col, Color.WHITE, 140.0)
	await _skid(d, dir * (6.0 if _hefty(d) else 20.0), 14, {"lean": -24})
	a.set_pose("ready", {"arm": 60, "sword": 90, "arm2": 70})
	await wait(10)
	await _crit_end(a, d)


# ---- the conch caller ----

## Conch caller far critical: the conch sounds, the tide comes in, and something answers it:
## a fin cuts across to the foe and the shark comes up under them.
func anim_conch_call(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var top := GROUND - 6.0
	a.set_pose("cast_up")
	sfx("song", 0.4, 6.0)
	var sea := {"type": "flood", "top": GROUND + 8.0, "life": 1.0, "age": 0.0}
	fx.append(sea)
	for i in 10:
		sea["top"] = lerpf(GROUND + 8.0, top, (i + 1) / 10.0)
		if i % 3 == 0:
			_sound_ring(_whip_tip(a), dir, 50.0, a.pal["glow"])
		await wait(1)
	sfx("water", 0.9)
	var fin := {"type": "sharkfin", "x": a.position.x + dir * 16.0, "y": top + 1.0, "dir": float(dir), "up": 0.0, "life": 1.0, "age": 0.0}
	fx.append(fin)
	while absf(d.position.x - float(fin["x"])) > 0.5:
		fin["x"] = move_toward(float(fin["x"]), d.position.x, 7.0)
		var left := absf(d.position.x - float(fin["x"]))
		fin["up"] = minf(1.0, float(fin["up"]) + 0.2) if left > 26.0 else maxf(0.0, float(fin["up"]) - 0.25)
		if rng.randf() < 0.4:
			_splash(Vector2(float(fin["x"]), top), 1)
		await wait(1)
	fin["life"] = 0.0
	await wait(4)
	var big := _hefty(d)
	var jaws := {"type": "bigshark", "p": Vector2(d.position.x, GROUND + 20.0), "open": 1.0, "facing": float(-dir), "life": 1.0, "age": 0.0}
	fx.append(jaws)
	sfx("roar", 0.7)
	sfx("water", 0.6, 4.0)
	d.reacting = true
	for i in 3:
		_splash(Vector2(d.position.x + (i - 1) * 16.0, top), 14)
	var rise := 10.0 if big else 30.0
	for i in 12:
		var f := sin((i + 1) / 12.0 * PI * 0.5)
		jaws["p"] = Vector2(d.position.x, lerpf(GROUND + 20.0, GROUND - 60.0, f))
		jaws["open"] = 1.0 if i < 7 else maxf(0.0, 1.0 - (i - 6) / 4.0)
		d.position.y = GROUND - rise * f
		d.set_pose("hurt", {"lean": -26})
		await wait(1)
	impact(a, d, true)
	shake = 10.0
	sfx("crit", 0.8)
	_splash(Vector2(d.position.x, top), 24)
	await wait(10)
	for i in 12:
		var f := (i + 1) / 12.0
		jaws["p"] = (jaws["p"] as Vector2) + Vector2(0, 3.0 + i)
		jaws["life"] = 1.0 - f
		sea["top"] = lerpf(top, GROUND + 10.0, f)
		d.position.y = lerpf(GROUND - rise, GROUND, f * f)
		d.set_pose("hurt", {"lean": -26, "crouch": 4})
		await wait(1)
	d.position.y = GROUND
	jaws["life"] = 0.0
	sea["life"] = 0.0
	_splash(Vector2(d.position.x, GROUND - 2.0), 12)
	a.set_pose("ready")
	await _crit_end(a, d)


## A whirl of sea water round p: "k" (0 to 1) how much of it there is.
func _draw_b8_whirl(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var k: float = float(e["k"]) * float(e["life"])
	if k <= 0.01:
		return
	var g: float = float(e["age"])
	for j in 3:
		var pts := PackedVector2Array()
		for i in 16:
			var t := i / 15.0
			var ang := g * 12.0 + j * TAU / 3.0 + t * 5.0
			pts.append(p + Vector2(cos(ang) * (14.0 - t * 6.0) * k, -t * 40.0 * k + sin(ang) * 4.0))
		L.draw_polyline(pts, Color(0.5, 0.9, 1.0, 0.75 * k), 2.2 - j * 0.4)
		L.draw_polyline(pts, Color(0.92, 1.0, 1.0, 0.6 * k), 0.8)


## Conch caller close critical: the conch right in the foe's face, and the sea comes out of it:
## a whirl of water winds round them, and the last of the breath bursts it.
func anim_undertow(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _b8_step_in(a, d, 22.0, 12)
	a.set_pose("cast")
	sfx("song", 0.5, 4.0)
	sfx("water", 0.8)
	d.reacting = true
	var whirl := _custom(_draw_b8_whirl, d.position, {"k": 0.0})
	for i in 24:
		whirl["k"] = minf(1.0, (i + 1) / 10.0)
		d.set_pose("hurt", {"lean": -10 + sin(i * 0.8) * 8.0})
		if i % 8 == 7:
			_light_hit(a, d)
			_splash(_mid(d), 6, dir)
		await wait(1)
	a.set_pose("cast_up", {"lean": -20})
	impact(a, d, true)
	sfx("water", 0.6, 6.0)
	sfx("boom", 0.9)
	shake = 9.0
	whirl["fade"] = 4.0
	_splash(_mid(d), 26, dir)
	_sound_ring(_whip_tip(a), dir, 80.0, a.pal["glow"])
	await _skid(d, dir * (6.0 if _hefty(d) else 22.0), 16, {"lean": -28})
	await wait(10)
	await _crit_end(a, d)


# ---- the harpy harpist ----

## A flight feather flying point first along "v", or stuck where it hit.
func _draw_b8_quill(L: CanvasItem, e: Dictionary) -> void:
	var a: float = float(e["life"])
	var p: Vector2 = e["p"]
	var d: Vector2 = (e["v"] as Vector2).normalized()
	var n := Vector2(-d.y, d.x)
	var c: Color = e["col"]
	c.a *= a
	L.draw_colored_polygon(PackedVector2Array([p, p - d * 4.0 + n * 2.6, p - d * 14.0 + n * 2.2, p - d * 16.0, p - d * 14.0 - n * 1.2, p - d * 4.0 - n * 1.8]), c)
	L.draw_polyline(PackedVector2Array([p, p - d * 4.0 + n * 2.6, p - d * 14.0 + n * 2.2, p - d * 16.0, p - d * 14.0 - n * 1.2, p - d * 4.0 - n * 1.8, p]), Color(0.1, 0.06, 0.04, a), 0.8)
	L.draw_line(p + d * 1.5, p - d * 18.0, Color(1, 1, 1, 0.9 * a), 0.8)


## Moves every quill one frame on, 7 frames from its start to its mark. Returns how many
## arrived this frame.
func _b8_quills_on(quills: Array) -> int:
	var n := 0
	for q: Dictionary in quills:
		q["t"] = int(q["t"]) + 1
		q["p"] = (q["from"] as Vector2).lerp(q["to"], minf(1.0, int(q["t"]) / 7.0))
		if int(q["t"]) == 7:
			n += 1
	return n


## Harpy harpist far critical: up on her wings, one sweep down all the strings, and a feather
## leaves with every note; the last chord drives them all home.
func anim_feather_glissando(a: Fighter, d: Fighter) -> void:
	var col: Color = a.pal["glow"]
	a.set_pose("cast", {"fly": 1.0})
	await wait(6)
	var quills := []
	for i in 7:
		a.set_pose("cast", {"fly": 1.0, "arm": 4 + i * 6})
		sfx("song", 1.5 - i * 0.08)
		var from := _whip_tip(a) + Vector2(0, -4)
		var to := _mid(d) + Vector2(rng.randf_range(-5, 5), rng.randf_range(-10, 10))
		quills.append(_custom(_draw_b8_quill, from, {"v": to - from, "to": to, "from": from, "t": 0, "col": a.pal["wing"]}))
		fx.append({"type": "note", "p": from, "s": 1.2, "col": col, "pair": false, "life": 0.5, "age": 0.0})
		for j in 3:
			if _b8_quills_on(quills) > 0 and i < 6:
				_light_hit(a, d)
			await wait(1)
	for i in 7:
		_b8_quills_on(quills)
		await wait(1)
	a.set_pose("cast_up", {"fly": 1.0, "arm": -40, "echo": 2})
	await wait(4)
	impact(a, d, true)
	sfx("song", 0.8, 6.0)
	sfx("crit", 1.1)
	shake = 8.0
	flash = 0.3
	for q: Dictionary in quills:
		q["fade"] = 3.0
	_sound_ring(_mid(d), 0, 80.0, col)
	_burst(_mid(d), 14, a.pal["wing"], Color.WHITE, 120.0)
	await _stay_hurt(d, 14, {"lean": -24})
	a.set_pose("ready")
	await _crit_end(a, d)


## Harpy harpist close critical: she flies at them strumming and rakes with her talons, left
## and right in time with the harp, and the last kick on the loudest note.
func anim_talon_arpeggio(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var col: Color = a.pal["glow"]
	var x := clampf(d.position.x - dir * (20.0 + d.front_pad), 16.0, W - 16.0)
	if (x - a.position.x) * dir > 4.0:
		await _spring_to(a, x, 22.0, 14)
	for k in 2:
		a.set_pose("cast", {"fly": 1.0, "kick": 1.0, "kang": -20.0 + k * 30.0, "lean": -10})
		sfx("song", 1.2 + k * 0.2)
		sfx("swing", 1.3)
		_light_hit(a, d)
		_sound_ring(_whip_tip(a), 0, 40.0, col)
		await wait(6)
		a.set_pose("cast", {"fly": 1.0, "lean": 4})
		await wait(4)
	a.set_pose("cast_up", {"fly": 1.0, "kick": 1.0, "kang": -10.0, "lean": -16, "echo": 2})
	await wait(2)
	impact(a, d, true)
	sfx("song", 0.8, 6.0)
	shake = 8.0
	_burst(_mid(d), 12, a.pal["wing"], col, 130.0)
	_sound_ring(_mid(d), 0, 70.0, col)
	await _skid(d, dir * (6.0 if _hefty(d) else 20.0), 14, {"lean": -26})
	a.set_pose("ready")
	await wait(8)
	await _crit_end(a, d)


# ---- the demon guitarist ----

## An amp stack in flames, its foot at p, "up" (0 to 1) risen out of the floor.
func _draw_b8_amp(L: CanvasItem, e: Dictionary) -> void:
	var a: float = float(e["life"])
	var up: float = float(e["up"])
	var p: Vector2 = e["p"]
	var h := 44.0 * up
	if h < 1.0:
		return
	var ink := Color(0.04, 0.03, 0.05, a)
	for j in 2:
		var x := p.x - 22.0 + j * 23.0
		L.draw_rect(Rect2(x, p.y - h, 21.0, h), Color(0.1, 0.09, 0.12, a))
		for k in 2:
			var cy := p.y - h + 11.0 + k * 22.0
			if cy < p.y - 2.0:
				L.draw_circle(Vector2(x + 10.5, cy), 7.0, Color(0.2, 0.18, 0.22, a))
				L.draw_circle(Vector2(x + 10.5, cy), 3.0, ink)
		L.draw_rect(Rect2(x, p.y - h, 21.0, h), Color(0.75, 0.7, 0.6, a), false, 1.0)
	for i in 6:
		var x0 := p.x - 22.0 + i * 9.0
		var fl := 6.0 + sin(float(e["age"]) * 20.0 + i * 1.7) * 3.0
		L.draw_colored_polygon(PackedVector2Array([Vector2(x0 - 3, p.y - h), Vector2(x0 + 3, p.y - h), Vector2(x0, p.y - h - fl)]), Color(1.0, 0.5, 0.1, 0.85 * a))


## A wall of sound rolling along the ground, its front at p: arcs stacked up into a red wall.
func _draw_b8_soundwall(L: CanvasItem, e: Dictionary) -> void:
	var a: float = float(e["life"])
	var p: Vector2 = e["p"]
	var dir: float = e["dir"]
	var g: float = float(e["age"])
	for i in 4:
		var x := p.x - dir * i * 7.0
		var c := Color(1.0, 0.3 + i * 0.12, 0.2, (0.8 - i * 0.18) * a)
		var a0 := -0.95 if dir > 0 else PI - 0.95
		L.draw_arc(Vector2(x - dir * 30.0, p.y - 26.0), 34.0, a0, a0 + 1.9, 14, c, 3.0 - i * 0.5)
	for i in 5:
		var y := p.y - 6.0 - i * 10.0
		L.draw_line(Vector2(p.x, y), Vector2(p.x - dir * (8.0 + sin(g * 30.0 + i) * 4.0), y), Color(1.0, 0.85, 0.4, 0.8 * a), 1.0)


## Demon guitarist far critical: the amps come up out of the floor in flames behind him, and
## he hits the one chord; a wall of sound rolls over the foe.
func anim_wall_of_sound(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var col: Color = a.pal["glow"]
	var ax := clampf(a.position.x - dir * 34.0, 24.0, W - 24.0)
	var amp := _custom_back(_draw_b8_amp, Vector2(ax, GROUND), {"up": 0.0})
	sfx("fire", 0.8)
	shake = 3.0
	a.set_pose("crit_ready")
	for i in 12:
		amp["up"] = (i + 1) / 12.0
		_embers(Vector2(ax, GROUND - 44.0 * (i + 1) / 12.0), 1, 18.0)
		await wait(1)
	await wait(14)
	a.set_pose("cast_up", {"echo": 2})
	sfx("song", 0.5, 7.0)
	sfx("boom", 0.7)
	flash = 0.5
	shake = 6.0
	var wx := a.position.x + dir * 12.0
	var wall := _custom(_draw_b8_soundwall, Vector2(wx, GROUND), {"dir": float(dir)})
	d.reacting = true
	var x1 := d.position.x + dir * 6.0
	while (x1 - wx) * dir > 0.0:
		wx = move_toward(wx, x1, 9.0)
		wall["p"] = Vector2(wx, GROUND)
		_embers(Vector2(wx, GROUND - rng.randf_range(4, 44)), 1, 4.0, col)
		await wait(1)
	impact(a, d, true)
	sfx("fire", 0.7, 4.0)
	shake = 10.0
	_embers(_mid(d), 16, 12.0)
	for i in 3:
		_sound_ring(_mid(d), 0, 70.0 + i * 30.0, col)
	wall["fade"] = 3.0
	amp["fade"] = 1.5
	await _skid(d, dir * (6.0 if _hefty(d) else 24.0), 16, {"lean": -30})
	await wait(8)
	await _crit_end(a, d)


## Demon guitarist close critical: the guitar comes off the strap and down on the foe like an
## axe, sparks and strings flying. It is a demon's guitar: it will be fine.
func anim_smash_the_stage(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var col: Color = a.pal["glow"]
	await _b8_step_in(a, d, 24.0, 12)
	a.set_pose("windup")
	sfx("swing", 0.8)
	await wait(18)
	a.set_pose("slash", {"echo": 3})
	await wait(2)
	impact(a, d, true)
	sfx("crit", 0.9)
	sfx("song", 0.4, 6.0)
	shake = 10.0
	flash = 0.3
	var at := _whip_tip(a)
	_sparks(at, dir, 8)
	_embers(at, 12, 6.0)
	for i in 5:
		fx.append({"type": "spark", "p": at, "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(80, 160), "col": Color(1, 1, 0.9), "life": 1.0, "age": 0.0})
	await _skid(d, dir * (6.0 if _hefty(d) else 18.0), 14, {"crouch": 6, "lean": -20})
	a.set_pose("cast_up")
	_sound_ring(_whip_tip(a), dir, 60.0, col)
	await wait(12)
	await _crit_end(a, d)


# ---- the belly dancer ----

## A sand twister standing on p: "k" (0 to 1) how tall it has grown.
func _draw_b8_twister(L: CanvasItem, e: Dictionary) -> void:
	var a: float = float(e["life"])
	var k: float = float(e["k"])
	var p: Vector2 = e["p"]
	var g: float = float(e["age"])
	for i in 9:
		var t := i / 8.0
		var y := p.y - t * 56.0 * k
		var w := (4.0 + t * t * 20.0) * k
		var c: Color = B8_SAND[i % 3]
		c.a = 0.7 * a
		var ox := sin(g * 9.0 + t * 4.0) * 3.0 * t
		L.draw_arc(Vector2(p.x + ox, y), maxf(w, 0.5), 0.0, TAU, 14, c, 2.0)
		var q := Vector2(p.x + ox + cos(g * 16.0 + i) * w, y + sin(g * 16.0 + i) * 1.5)
		L.draw_circle(q, 1.2, Color(1, 0.95, 0.8, a))


## Belly dancer far critical: she spins and her veil pulls the desert up after her into a
## twister, which walks across to the foe and takes them in.
func anim_desert_whirl(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	a.set_pose("cast", {"twirl": 1.0})
	sfx("wind", 0.8, 4.0)
	var tx := a.position.x + dir * 16.0
	var tw := _custom(_draw_b8_twister, Vector2(tx, GROUND), {"k": 0.0})
	for i in 12:
		tw["k"] = (i + 1) / 12.0
		a.set_pose("cast" if i % 6 < 3 else "cast_up", {"twirl": 1.0})
		await wait(1)
	a.set_pose("cast_up", {"twirl": 1.0})
	while absf(d.position.x - tx) > 0.5:
		tx = move_toward(tx, d.position.x, 7.0)
		tw["p"] = Vector2(tx, GROUND)
		if rng.randf() < 0.5:
			_dust(Vector2(tx, GROUND))
		await wait(1)
	sfx("wind", 0.6, 6.0)
	d.reacting = true
	for i in 16:
		d.set_pose("hurt", {"lean": -10 + sin(i * 1.3) * 14.0})
		if i % 5 == 4:
			_light_hit(a, d)
		await wait(1)
	impact(a, d, true)
	sfx("boom", 0.9)
	shake = 9.0
	tw["fade"] = 4.0
	_burst(_mid(d), 22, B8_SAND[0], B8_SAND[2], 160.0)
	for i in 3:
		_dust(d.position + Vector2((i - 1) * 12.0, 0))
	await _skid(d, dir * (6.0 if _hefty(d) else 20.0), 14, {"lean": -26, "crouch": 3})
	a.set_pose("ready")
	await wait(6)
	await _crit_end(a, d)


## One lash of a veil about p, sweeping round from "from" to "to" (degrees) as it plays.
func _draw_b8_veilswipe(L: CanvasItem, e: Dictionary) -> void:
	var a: float = float(e["life"])
	var p: Vector2 = e["p"]
	var k := clampf(float(e["age"]) * 9.0, 0.0, 1.0)
	var a0 := deg_to_rad(float(e["from"]))
	var a1 := lerpf(a0, deg_to_rad(float(e["to"])), k)
	if absf(a1 - a0) < 0.05:
		return
	var c: Color = e["col"]
	for j in 3:
		var r := 14.0 + j * 2.5
		c.a = (0.6 - j * 0.15) * a
		L.draw_arc(p, r, minf(a0, a1), maxf(a0, a1), 12, c, 3.0)


## Belly dancer close critical: seven veils, and she lets each of them go at the foe in turn,
## high and low as she turns; the seventh carries the hip and all the coins behind it.
func anim_seven_veils(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var vc: Color = a.pal["veil"]
	vc.a = 1.0
	await _b8_step_in(a, d, 22.0, 12, "run", {"twirl": 1.0})
	d.reacting = true
	for k in 6:
		var high := k % 2 == 0
		a.set_pose("slash" if high else "slash_up", {"twirl": 1.0})
		var fr := -140.0 if high else 140.0
		var sweep := 100.0 if high else -100.0
		if dir < 0:
			fr = 180.0 - fr
			sweep = -sweep
		_custom(_draw_b8_veilswipe, _mid(d) + Vector2(-dir * 4.0, -6.0 if high else 6.0), {"from": fr, "to": fr + sweep, "col": vc, "fade": 3.0})
		sfx("whoosh", 1.3 + k * 0.05)
		if k % 2 == 1:
			sfx("coin", 1.4)
		_light_hit(a, d)
		d.set_pose("hurt", {"lean": -8 - k * 2})
		await wait(4)
	a.set_pose("windup", {"twirl": 1.0})
	await wait(6)
	a.set_pose("slash", {"lean": 24, "echo": 3})
	_custom(_draw_b8_veilswipe, _mid(d), {"from": -160.0 if dir > 0 else -20.0, "to": 60.0 if dir > 0 else 120.0, "col": vc, "fade": 2.0})
	impact(a, d, true)
	sfx("coin", 1.0, 4.0)
	shake = 8.0
	_coin_burst(_mid(d), 8)
	await _skid(d, dir * (6.0 if _hefty(d) else 20.0), 14, {"lean": -26})
	await wait(8)
	await _crit_end(a, d)


# ---- the illusionist ----

## A stage magician's poof at p: a quick ring of smoke and violet sparkles.
func _b8_poof(a: Fighter, p: Vector2) -> void:
	for i in 7:
		var v := Vector2.from_angle(i * TAU / 7.0)
		fx.append({"type": "puff", "p": p + v * 3.0, "v": v * 26.0, "r": 3.0, "life": 0.5, "age": 0.0})
	_burst(p, 8, a.pal["glow"], Color.WHITE, 90.0)

## Illusionist far critical: a sweep of the cape and he is gone in smoke. A whirl of cards
## closes on the foe; he steps out of it, right in front of them, wand first.
func anim_vanishing_act(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	a.set_pose("crit_ready")
	await wait(4)
	sfx("dark", 1.3)
	_b8_poof(a, a.position + Vector2(0, -16))
	a.alpha = 0.0
	var cards := []
	var c0 := a.position + Vector2(0, -20)
	for i in 10:
		var e := {"type": "card", "p": c0, "v": Vector2.ZERO, "life": 1.0, "age": 0.0}
		fx.append(e)
		cards.append(e)
	for i in 32:
		var f := (i + 1) / 32.0
		var m := c0.lerp(_mid(d), minf(1.0, f * 1.6))
		var r := lerpf(18.0, 8.0, f)
		for j in cards.size():
			var ang := f * TAU * 2.0 + j * TAU / cards.size()
			cards[j]["p"] = m + Vector2(cos(ang) * r, sin(ang) * r * 1.6)
		if i == 22:
			_light_hit(a, d)
		await wait(1)
	# out of the cards
	a.position.x = clampf(d.position.x - dir * (22.0 + d.front_pad), 16.0, W - 16.0)
	_b8_poof(a, a.position + Vector2(0, -16))
	a.alpha = 1.0
	a.set_pose("thrust", {"echo": 2})
	await wait(2)
	impact(a, d, true)
	sfx("crit", 1.0)
	sfx("shine", 1.2)
	shake = 8.0
	flash = 0.3
	for j in cards.size():
		var e: Dictionary = cards[j]
		e["v"] = Vector2.from_angle(j * TAU / cards.size()) * 200.0
		e["fall"] = true
	_burst(_mid(d), 12, a.pal["glow"], Color.WHITE, 140.0)
	await _skid(d, dir * (6.0 if _hefty(d) else 20.0), 14, {"lean": -24})
	await wait(8)
	await _crit_end(a, d)


## Illusionist close critical: he springs a whole deck from hand to hand and then straight
## into the foe's face, and the last card out is a bang of violet fire.
func anim_card_spring(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var col: Color = a.pal["glow"]
	await _b8_step_in(a, d, 26.0, 12)
	a.set_pose("cast", {"arm2": 30})
	sfx("click", 1.3)
	for i in 8:
		var k := (i + 1) / 8.0
		var p0 := a.position + Vector2(dir * 2.0, -24)
		fx.append({"type": "card", "p": p0 + Vector2(dir * k * 10.0, -sin(k * PI) * 8.0), "v": Vector2.ZERO, "life": 1.0, "age": 0.0, "fall": true})
		await wait(1)
	a.set_pose("thrust")
	var aim := _mid(d)
	for i in 12:
		var from := _whip_tip(a)
		fx.append({"type": "card", "p": from, "v": (aim + Vector2(0, rng.randf_range(-8, 8)) - from).normalized() * 420.0, "life": 1.0, "age": 0.0})
		sfx("click", 1.6 + i * 0.03, -2.0)
		if i % 4 == 3:
			_light_hit(a, d)
		await wait(1)
	await wait(3)
	impact(a, d, true)
	sfx("fire", 1.2)
	sfx("boom", 1.1)
	shake = 8.0
	flash = 0.3
	_burst(aim, 20, col, Color.WHITE, 160.0)
	_ring_fx(aim, 8.0)
	await _skid(d, dir * (6.0 if _hefty(d) else 20.0), 14, {"lean": -26})
	a.set_pose("ready")
	await wait(8)
	await _crit_end(a, d)


# ---- the dominatrix ----

## Dominatrix far critical: the lash goes round the foe's knees and she pulls them down
## kneeling, and holds them there. Then one crack, straight down.
func anim_on_your_knees(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("windup")
	sfx("swing", 1.2)
	await wait(6)
	var knee := _knee_pt(a, d)
	for i in 6:
		var f := (i + 1) / 6.0
		a.set_pose("thrust", {"aim": knee, "lash": f})
		await wait(1)
	sfx("whip", 1.2)
	d.reacting = true
	# the pull
	sfx("thud", 1.0)
	_light_hit(a, d)
	for i in 20:
		d.set_pose("hurt", {"crouch": 8, "lean": 10})
		a.set_pose("ready", {"wrap": _knee_pt(a, d), "lean": -14, "arm": 10})
		await wait(1)
	_dust(d.position)
	a.set_pose("windup", {"lean": -6})
	await wait(6)
	await _b8_crack(a, d)
	impact(a, d, true)
	sfx("whip", 0.9, 4.0)
	shake = 9.0
	_sparks(_whip_tip(a), dir, 8)
	await _stay_hurt(d, 16, {"crouch": 8, "lean": -16})
	a.set_pose("ready")
	await _crit_end(a, d)


## Dominatrix close critical: the heel first, high, to the chest; then the whip at arm's
## length, which is no length at all.
func anim_stiletto(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _b8_step_in(a, d, 18.0, 10)
	a.set_pose("ready", {"kick": 1.0, "kang": -25.0, "lean": -14, "arm": 100, "sword": 100})
	sfx("swing", 1.4)
	await wait(3)
	_light_hit(a, d)
	d.reacting = true
	d.set_pose("hurt", {"lean": -12})
	await wait(12)
	a.set_pose("windup")
	await wait(10)
	await _b8_crack(a, d)
	impact(a, d, true)
	sfx("whip", 1.0, 4.0)
	shake = 8.0
	_sparks(_whip_tip(a), dir, 8)
	await _skid(d, dir * (6.0 if _hefty(d) else 22.0), 14, {"lean": -26})
	a.set_pose("ready")
	await wait(8)
	await _crit_end(a, d)


# ---- the gaucho ----

## Bolas in flight, or wound round the legs: three stones on cords about p, turned by "spin";
## "flat" squashes the circle they make.
func _draw_b8_bolas(L: CanvasItem, e: Dictionary) -> void:
	var a: float = float(e["life"])
	var p: Vector2 = e["p"]
	var r: float = e["r"]
	var s: float = float(e["spin"])
	var rope := Color(0.66, 0.53, 0.35, a)
	for i in 3:
		var q := p + Vector2.from_angle(s + i * TAU / 3.0) * Vector2(r, r * float(e["flat"]))
		L.draw_line(p, q, rope, 1.0)
		L.draw_circle(q, 2.2, Color(0.35, 0.31, 0.28, a))
		L.draw_arc(q, 2.2, 0.0, TAU, 8, Color(0.08, 0.06, 0.05, a), 0.8)


## Gaucho far critical: the bolas round his head, and away; they wrap the foe's legs and down
## they go to one knee; the whip finishes it.
func anim_boleadoras(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var spin := 0.0
	for i in 16:
		spin += 0.7
		a.set_pose("crit_ready", {"bolas": spin, "arm": -90})
		if i % 5 == 0:
			sfx("whoosh", 1.2)
		await wait(1)
	a.set_pose("slash", {"lash": 0.0})
	sfx("throw", 0.9)
	var from := _whip_tip(a)
	var to := d.position + Vector2(0, -8)
	var bo := _custom(_draw_b8_bolas, from, {"r": 7.0, "spin": 0.0, "flat": 1.0})
	for i in 12:
		var f := (i + 1) / 12.0
		bo["p"] = from.lerp(to, f) + Vector2(0, -sin(f * PI) * 14.0)
		bo["spin"] = float(bo["spin"]) + 0.6
		await wait(1)
	d.reacting = true
	bo["r"] = 4.0
	bo["flat"] = 0.3
	sfx("thud", 1.1)
	_light_hit(a, d)
	_dust(d.position)
	for i in 10:
		bo["spin"] = float(bo["spin"]) + 0.3
		bo["p"] = d.position + Vector2(0, -6 + i * 0.3)
		d.set_pose("hurt", {"crouch": 8, "lean": -6})
		await wait(1)
	a.set_pose("windup")
	await wait(5)
	await _b8_crack(a, d)
	impact(a, d, true)
	sfx("whip", 0.9, 4.0)
	shake = 9.0
	_sparks(_whip_tip(a), dir, 8)
	bo["fade"] = 2.0
	await _stay_hurt(d, 14, {"crouch": 8, "lean": -20})
	a.set_pose("ready")
	await _crit_end(a, d)


## Gaucho close critical: the poncho wound round one arm, the facon out in the other, the old
## way. A cut low to bring the guard down, and the thrust over it.
func anim_facon(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var kn := {"facon": true, "arm2": 30}
	await _crit_charge(a)
	a.set_pose("ready", kn)
	sfx("click", 1.2)
	_ring_fx(_whip_tip(a), 3.0)
	await wait(14)
	await _b8_step_in(a, d, 18.0, 10, "run", kn)
	a.set_pose("lowwind", kn)
	await wait(4)
	a.set_pose("slash_up", kn.merged({"echo": 2}))
	sfx("swing", 1.3)
	_light_hit(a, d)
	d.reacting = true
	d.set_pose("hurt", {"crouch": 4})
	await wait(8)
	a.set_pose("thrust", kn.merged({"echo": 3, "ext": 1.0}))
	sfx("swing", 1.0)
	await wait(2)
	impact(a, d, true)
	shake = 8.0
	_streak_fx(_mid(d), 24.0)
	_sparks(_mid(d), dir, 6)
	await _skid(d, dir * (6.0 if _hefty(d) else 20.0), 14, {"lean": -26})
	await wait(8)
	await _crit_end(a, d)


# ---- batch 9: casters and elementals, shared ----

const B9_LEAF := [Color(0.42, 0.75, 0.3), Color(0.62, 0.86, 0.36), Color(0.95, 0.55, 0.7)]
const B9_FIRE := [Color(1.0, 0.45, 0.1), Color(1.0, 0.75, 0.25), Color(1.0, 0.95, 0.7)]


## A batch 9 caster's turn: its own spell for a plain hit or a miss, its critical for a crit
## (the charge-up has already played).
func _b9_cast(a: Fighter, d: Fighter, outcome: String) -> void:
	if outcome == "crit":
		await _ranged_crit(a, d)
		return
	var col: Color = a.pal["glow"]
	a.set_pose("cast")
	fx.append({"type": "circle", "p": a.position, "col": col, "life": 1.0, "age": 0.0})
	sfx("cast")
	a.glint = 0.8
	await wait(14)
	a.set_pose("cast_up")
	await wait(1)
	var tp := _mid(d)
	if outcome == "miss":
		_dodge(d, _away(a, d))
	match a.cls:
		"saci":
			await _b9_dustdevil(a, tp)
		"strategist":
			await _b9_gust(a, tp, col)
		"nymph":
			await _b9_petals(a, tp)
		"pyriad":
			await _b9_flamestream(a, tp)
		"philosopher":
			await _b9_orb(a, tp, "tri", col, 16)
		"enlightened":
			await _b9_orb(a, tp, "palm", col, 16)
		"shaman", "medium":
			await _b9_orb(a, tp, "wisp", col, 18)
		"nereid":
			await _b9_orb(a, tp, "water", col, 14)
		_:
			await _b9_orb(a, tp, "fire", col, 14)
	if outcome != "miss":
		impact(a, d, false)
	await wait(14)
	a.set_pose("ready")
	await wait(4)


## An open palm of light at p, fingers up, the thumb on the side away from "dir"; s its scale.
func _b9_palm_shape(L: CanvasItem, p: Vector2, s: float, dir: float, c: Color) -> void:
	var halo := Color(c, c.a * 0.35)
	for pass_ in 2:
		var w := 1.0 if pass_ == 0 else 0.0
		var k: Color = halo if pass_ == 0 else c
		L.draw_colored_polygon(PackedVector2Array([p + Vector2(-2.4 - w, -1.0) * s, p + Vector2(2.4 + w, -1.0) * s, p + Vector2(2.0 + w, 3.4 + w) * s, p + Vector2(-2.0 - w, 3.4 + w) * s]), k)
		for i in 4:
			var x := -1.8 + i * 1.2
			L.draw_line(p + Vector2(x, -0.6) * s, p + Vector2(x * 1.08, -4.6 - (1.0 - absf(i - 1.5) * 0.5) - w) * s, k, (1.0 + w * 1.4) * s)
		L.draw_line(p + Vector2(-2.0 * dir, 1.6) * s, p + Vector2(-4.0 * dir - w * dir, -0.6 - w) * s, k, (1.1 + w * 1.4) * s)
	L.draw_line(p + Vector2(-1.6, 1.0) * s, p + Vector2(1.6, 1.0) * s, Color(1, 1, 1, c.a * 0.6), 0.6 * s)


## A batch 9 bolt at p: "kind" is "tri" (a spinning triangle of light), "palm", "wisp" (a
## spirit, with a face if "face"), "fire" or "water"; "hd" is the way it flies.
func _draw_b9_orb(L: CanvasItem, e: Dictionary) -> void:
	var a: float = e["life"]
	var p: Vector2 = e["p"]
	var c: Color = e["col"]
	var g: float = e["age"]
	var s: float = float(e.get("s", 1.0))
	var hd: Vector2 = e["hd"]
	match String(e["kind"]):
		"tri":
			var pts := PackedVector2Array()
			for i in 3:
				pts.append(p + Vector2.from_angle(g * 14.0 + i * TAU / 3.0) * 6.0 * s)
			L.draw_colored_polygon(pts, Color(c, 0.35 * a))
			pts.append(pts[0])
			L.draw_polyline(pts, Color(1, 1, 1, a), 1.2)
			L.draw_arc(p, 3.0 * s, 0.0, TAU, 12, Color(c, 0.8 * a), 0.8)
		"palm":
			_b9_palm_shape(L, p, s, float(e.get("dir", 1.0)), Color(c, 0.85 * a))
		"wisp":
			for i in 5:
				L.draw_circle(p - hd * i * 3.0 + Vector2(0, sin(g * 12.0 + i) * 1.2), (3.6 - i * 0.6) * s, Color(c, 0.3 * a * (1.0 - i / 5.0)))
			L.draw_circle(p, 3.2 * s, Color(c, 0.6 * a))
			L.draw_circle(p, 1.6 * s, Color(1, 1, 1, a))
			if e.get("face", false):
				var fw := 1.0 if hd.x >= 0.0 else -1.0
				L.draw_circle(p + Vector2(fw * 0.6 - 0.8, -0.6) * s, 0.6 * s, Color(0.1, 0.2, 0.15, a))
				L.draw_circle(p + Vector2(fw * 0.6 + 0.8, -0.6) * s, 0.6 * s, Color(0.1, 0.2, 0.15, a))
				L.draw_circle(p + Vector2(fw * 0.6, 1.0) * s, 0.7 * s, Color(0.1, 0.2, 0.15, a))
		"fire":
			for i in 4:
				L.draw_circle(p - hd * i * 2.6, (4.0 - i * 0.8) * s, Color(c, 0.35 * a))
			L.draw_circle(p, 3.0 * s, Color(c.lightened(0.3), 0.9 * a))
			L.draw_circle(p, 1.5 * s, Color(1, 1, 0.85, a))
		"water":
			L.draw_circle(p, 4.0 * s, Color(0.3, 0.68, 1.0, 0.65 * a))
			L.draw_arc(p, 4.0 * s, 0.0, TAU, 14, Color(0.9, 1.0, 1.0, 0.8 * a), 0.8)
			L.draw_circle(p + Vector2(-1.2, -1.2) * s, 1.2 * s, Color(1, 1, 1, 0.9 * a))


## Sends a batch 9 bolt from a's hand to tp over "frames", and bursts it there.
func _b9_orb(a: Fighter, tp: Vector2, kind: String, col: Color, frames: int) -> void:
	var from := _whip_tip(a)
	var e := _custom(_draw_b9_orb, from, {"kind": kind, "col": col, "hd": (tp - from).normalized(), "dir": float(a.facing), "face": a.cls == "medium"})
	match kind:
		"fire":
			sfx("fire", 1.1)
		"water":
			sfx("water", 1.2)
		"wisp":
			if a.cls == "medium":
				sfx("dark", 1.4)
			else:
				sfx("song", 1.3, -4.0)
		_:
			sfx("shine", 1.3)
	for i in frames:
		var k := (i + 1.0) / frames
		e["p"] = from.lerp(tp, k) + Vector2(0, sin(k * PI) * (-10.0 if kind == "wisp" else 0.0))
		if kind == "fire" and i % 2 == 0:
			_embers(e["p"], 1, 2.0, col)
		await wait(1)
	e["life"] = 0.0
	match kind:
		"water":
			_splash(tp, 12, a.facing)
		"fire":
			_burst(tp, 10, col, B9_FIRE[2], 110.0)
			_embers(tp, 4, 6.0, col)
		_:
			_burst(tp, 8, col, Color.WHITE, 100.0)
			_ring_fx(tp, 4.0)


## A whirlwind of air standing on p: grey-white streaks and a leaf or two; "k" (0 to 1) how
## tall it has grown. With "cap", the saci's red cap whirls round its top.
func _draw_b9_whirl(L: CanvasItem, e: Dictionary) -> void:
	var a: float = float(e["life"])
	var k: float = float(e["k"])
	var p: Vector2 = e["p"]
	var g: float = float(e["age"])
	var tall: float = float(e.get("h", 60.0))
	for i in 10:
		var t := i / 9.0
		var y := p.y - t * tall * k
		var w := (3.0 + t * t * 18.0) * k
		var ox := sin(g * 8.0 + t * 4.0) * 3.0 * t
		var c := Color(0.92, 0.95, 1.0, (0.35 + 0.3 * (i % 2)) * a)
		var a0 := g * 18.0 + i
		L.draw_arc(Vector2(p.x + ox, y), maxf(w, 0.5), a0, a0 + PI * 1.3, 12, c, 1.6)
		if i % 3 == 1:
			var q := Vector2(p.x + ox + cos(g * 15.0 + i) * w, y + sin(g * 15.0 + i) * 2.0)
			L.draw_circle(q, 1.2, Color(B9_LEAF[i % 2], a))
	if e.get("cap", false):
		var ct := Vector2(p.x + sin(g * 8.0 + 4.0) * 3.0 + cos(g * 20.0) * 10.0 * k, p.y - tall * k * 0.86 + sin(g * 20.0) * 2.0)
		L.draw_colored_polygon(PackedVector2Array([ct + Vector2(-3, 1.5), ct + Vector2(3, 1.5), ct + Vector2(1.0, -2.0), ct + Vector2(-2.0 + cos(g * 20.0) * 3.0, -4.0)]), Color(0.85, 0.16, 0.12, a))


## The saci's plain spell: a little dust devil that runs along the ground to the foe.
func _b9_dustdevil(a: Fighter, tp: Vector2) -> void:
	var x0 := a.position.x + a.facing * 8.0
	var tw := _custom(_draw_b9_whirl, Vector2(x0, GROUND), {"k": 0.4, "h": 34.0})
	sfx("wind", 1.3)
	for i in 14:
		var k := (i + 1.0) / 14.0
		tw["p"] = Vector2(lerpf(x0, tp.x, k), GROUND)
		tw["k"] = 0.4 + k * 0.5
		if i % 4 == 0:
			_dust(tw["p"])
		await wait(1)
	tw["fade"] = 5.0
	_burst(tp, 8, Color(0.95, 0.95, 1.0), Color(0.75, 0.68, 0.55), 100.0)


## A white line of wind, a streak "len" long at p, blowing along "v".
func _draw_b9_gustline(L: CanvasItem, e: Dictionary) -> void:
	var a: float = float(e["life"])
	var p: Vector2 = e["p"]
	var v: Vector2 = e["v"]
	var n := v.normalized()
	var ln_: float = float(e["len"])
	L.draw_line(p - n * ln_, p, Color(1, 1, 1, 0.55 * a), 1.0)
	L.draw_line(p - n * ln_ * 0.4, p, Color(1, 1, 1, 0.85 * a), 1.0)


## A line of wind from p that blows along at "speed" px a second and fades.
func _b9_wind(p: Vector2, dir: int, speed: float, length: float, fade: float = 2.5) -> void:
	_custom(_draw_b9_gustline, p, {"v": Vector2(dir * speed, 0), "len": length, "fade": fade})


## The scholar general's plain spell: a sweep of the fan, a gust with white feathers in it.
func _b9_gust(a: Fighter, tp: Vector2, col: Color) -> void:
	var from := _whip_tip(a)
	sfx("wind", 1.1)
	for i in 12:
		var q := from.lerp(tp, (i + 1.0) / 12.0)
		if i % 2 == 0:
			_b9_wind(q + Vector2(0, rng.randf_range(-6, 6)), a.facing, 160.0, 10.0, 4.0)
		fx.append({"type": "spark", "p": q + Vector2(0, rng.randf_range(-4, 4)), "v": Vector2(a.facing * 60.0, rng.randf_range(-15, 15)), "col": Color.WHITE if i % 2 else col, "life": 0.8, "age": 0.0})
		await wait(1)
	_burst(tp, 10, Color.WHITE, col, 110.0)


## The nymph's plain spell: a ribbon of petals and leaves blown at the foe.
func _b9_petals(a: Fighter, tp: Vector2) -> void:
	var from := _whip_tip(a)
	sfx("wind", 1.4)
	for i in 14:
		var k := (i + 1.0) / 14.0
		var q := from.lerp(tp, k) + Vector2(0, sin(k * TAU) * 4.0)
		for j in 2:
			fx.append({"type": "galepetal", "p": q, "v": Vector2(a.facing * 70.0, rng.randf_range(-20, 20)), "ph": rng.randf() * TAU, "col": B9_LEAF[(i + j) % 3], "life": 0.7, "age": 0.0})
		await wait(1)
	_burst(tp, 10, B9_LEAF[2], B9_LEAF[1], 100.0)


## The pyriad's plain spell: a stream of fire flicked from her fingers.
func _b9_flamestream(a: Fighter, tp: Vector2) -> void:
	var from := _whip_tip(a)
	sfx("fire", 1.2)
	for i in 12:
		var q := from.lerp(tp, (i + 1.0) / 12.0)
		for j in 2:
			fx.append({"type": "ember", "p": q + Vector2(rng.randf_range(-2, 2), rng.randf_range(-3, 3)), "v": Vector2(a.facing * 40.0, -rng.randf_range(10, 40)), "r": 2.2 - j * 0.8, "col": B9_FIRE[(i + j) % 3], "life": 1.0, "age": 0.0})
		await wait(1)
	_burst(tp, 12, B9_FIRE[0], B9_FIRE[1], 120.0)


## A jagged bolt of lightning from the sky to p, in colour c, gone quickly.
func _b9_zap(p: Vector2, c: Color) -> void:
	var pts := PackedVector2Array()
	var x := p.x + rng.randf_range(-8, 8)
	var y := -10.0
	while y < p.y - 8.0:
		pts.append(Vector2(x, y))
		y += rng.randf_range(10, 18)
		x += rng.randf_range(-7, 7)
	pts.append(p)
	_custom(_draw_b9_bolt, p, {"pts": pts, "col": c, "fade": 5.0})


func _draw_b9_bolt(L: CanvasItem, e: Dictionary) -> void:
	var a: float = float(e["life"])
	var c: Color = e["col"]
	L.draw_polyline(e["pts"], Color(c, 0.5 * a), 4.0)
	L.draw_polyline(e["pts"], Color(c.lightened(0.5), a), 1.6)
	L.draw_polyline(e["pts"], Color(1, 1, 1, a), 0.6)


# ---- the philosopher ----

## A golden spiral of light about p, winding in from radius "r", drawn as "k" goes to 1, with
## the square and circle it was constructed in.
func _draw_b9_spiral(L: CanvasItem, e: Dictionary) -> void:
	var a: float = float(e["life"])
	var p: Vector2 = e["p"]
	var r: float = float(e["r"])
	var k: float = clampf(float(e["k"]), 0.0, 1.0)
	var rot: float = float(e["rot"])
	var c: Color = e["col"]
	var faint := Color(c, 0.35 * a * minf(1.0, k * 3.0))
	var sq := PackedVector2Array()
	for i in 5:
		sq.append(p + Vector2.from_angle(rot + PI * 0.25 + i * PI * 0.5) * r * 1.414 * minf(1.0, k * 2.0))
	L.draw_polyline(sq, faint, 1.0)
	L.draw_arc(p, r * minf(1.0, k * 2.0), 0.0, TAU, 32, faint, 1.0)
	var pts := PackedVector2Array()
	var turns := 3.5 * PI
	var n := int(64 * k)
	for i in n + 1:
		var th := turns * i / 64.0
		pts.append(p + Vector2.from_angle(rot + th) * r * pow(0.618, th / (PI * 0.5)))
	if pts.size() > 1:
		L.draw_polyline(pts, Color(c, 0.5 * a), 3.0)
		L.draw_polyline(pts, Color(1, 1, 1, a), 1.2)
		L.draw_circle(pts[pts.size() - 1], 1.8, Color(1, 1, 1, a))


## Philosopher far critical: he points to the sky, and the golden spiral draws itself round
## the foe, square and circle and all. He points at them: it winds shut on its eye.
func anim_golden_ratio(a: Fighter, d: Fighter) -> void:
	var col: Color = a.pal["glow"]
	var c := _mid(d)
	var r := 30.0 + _tall(d) * 0.5
	a.set_pose("crit_ready")
	sfx("shine", 0.8)
	var sp := _custom(_draw_b9_spiral, c, {"r": r, "k": 0.0, "rot": 0.0, "col": col})
	for i in 26:
		sp["k"] = (i + 1) / 26.0
		sp["rot"] = i * 0.02
		if i % 8 == 0:
			sfx("click", 1.4 + i * 0.02, -4.0)
		await wait(1)
	a.set_pose("cast_up")
	await wait(14)
	# the proof closes
	sfx("whoosh", 1.2)
	for i in 6:
		sp["r"] = r * (1.0 - (i + 1) / 6.0 * 0.85)
		sp["rot"] = float(sp["rot"]) + 0.5
		await wait(1)
	d.reacting = true
	impact(a, d, true)
	sfx("boom", 0.9)
	sfx("shine", 1.2, 4.0)
	flash = 0.5
	shake = 8.0
	sp["fade"] = 3.0
	_burst(c, 20, col, Color.WHITE, 150.0)
	_ring_fx(c, 10.0)
	await _skid(d, a.facing * (6.0 if _hefty(d) else 18.0), 16, {"lean": -24})
	await wait(8)
	await _crit_end(a, d)


## A figure of geometry hung in the air at p: "kind" 0 a triangle, 1 a circle, 2 a square.
func _draw_b9_glyph(L: CanvasItem, e: Dictionary) -> void:
	var a: float = float(e["life"])
	var p: Vector2 = e["p"]
	var r: float = float(e["r"])
	var c: Color = e["col"]
	var pts := PackedVector2Array()
	match int(e["kind"]):
		0:
			for i in 4:
				pts.append(p + Vector2.from_angle(-PI * 0.5 + i * TAU / 3.0) * r)
		1:
			L.draw_arc(p, r, 0.0, TAU, 20, Color(c, 0.5 * a), 3.0)
			L.draw_arc(p, r, 0.0, TAU, 20, Color(1, 1, 1, a), 1.2)
			return
		_:
			for i in 5:
				pts.append(p + Vector2.from_angle(PI * 0.25 + i * PI * 0.5) * r)
	L.draw_polyline(pts, Color(c, 0.5 * a), 3.0)
	L.draw_polyline(pts, Color(1, 1, 1, a), 1.2)


## Philosopher close critical: a rap of the scroll, and a triangle hangs where it struck; a
## rap, a circle; the scroll driven home, a square, and all three close on the point.
func anim_qed(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var col: Color = a.pal["glow"]
	await _b8_step_in(a, d, 20.0, 12)
	var c := _mid(d)
	var glyphs := []
	for k in 3:
		a.set_pose("windup" if k < 2 else "crit_ready", {"rap": true} if k < 2 else {"rap": true, "arm": 160, "sword": 0})
		await wait(5)
		a.set_pose("slash" if k < 2 else "thrust")
		sfx("click", 1.2 + k * 0.2, 4.0)
		var g := _custom(_draw_b9_glyph, c + Vector2(-dir * 10.0 + (k - 1) * 12.0 * dir, -14.0 + k * 6.0), {"kind": k, "r": 7.0, "col": col})
		glyphs.append(g)
		if k < 2:
			_light_hit(a, d)
			await wait(7)
	await wait(4)
	# quod erat demonstrandum
	for i in 5:
		for j in 3:
			var g: Dictionary = glyphs[j]
			g["p"] = (g["p"] as Vector2).lerp(c, 0.45)
			g["r"] = float(g["r"]) + 1.0
		await wait(1)
	d.reacting = true
	impact(a, d, true)
	sfx("shine", 1.0, 4.0)
	sfx("boom", 1.1)
	shake = 7.0
	for g: Dictionary in glyphs:
		g["fade"] = 4.0
	_burst(c, 16, col, Color.WHITE, 140.0)
	await _skid(d, dir * (6.0 if _hefty(d) else 18.0), 14, {"lean": -22})
	await wait(10)
	await _crit_end(a, d)


# ---- the scholar general ----

## Scholar general far critical: he tests the wind with the fan, sweeps it once, and the east
## wind comes, streaking across the field with fire riding on it, onto the foe.
func anim_east_wind(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	a.set_pose("crit_ready")
	for i in 10:
		if i % 3 == 0:
			_b9_wind(Vector2(a.position.x - dir * rng.randf_range(10, 40), rng.randf_range(GROUND - 60, GROUND - 10)), dir, 140.0, 12.0)
		await wait(1)
	a.set_pose("windup")
	sfx("wind", 0.7, 4.0)
	await wait(8)
	a.set_pose("slash")
	sfx("wind", 0.9, 6.0)
	sfx("fire", 0.8, 2.0)
	var x0 := a.position.x
	for i in 20:
		for j in 2:
			var y := rng.randf_range(GROUND - 56.0 - _tall(d), GROUND - 6.0)
			_b9_wind(Vector2(x0 + dir * rng.randf_range(-20, 60) + dir * i * 6.0, y), dir, 260.0, rng.randf_range(10, 22), 3.0)
		var fxp := Vector2(lerpf(x0, d.position.x, (i + 1) / 20.0), rng.randf_range(GROUND - 40.0, GROUND - 8.0))
		fx.append({"type": "ember", "p": fxp, "v": Vector2(dir * 160.0, -rng.randf_range(10, 40)), "r": 2.6, "col": B9_FIRE[i % 3], "life": 1.0, "age": 0.0})
		if i == 10:
			_light_hit(a, d)
		await wait(1)
	d.reacting = true
	for k in 3:
		fx.append({"type": "hellfire", "x": d.position.x + (k - 1) * 10.0, "h": 60.0 + _tall(d) if k == 1 else 40.0, "w": 9.0 if k == 1 else 6.0, "life": 1.0, "age": 0.0})
	impact(a, d, true)
	sfx("boom", 0.8)
	shake = 9.0
	flash = 0.3
	_embers(_mid(d), 10, 12.0, B9_FIRE[0])
	await _skid(d, dir * (6.0 if _hefty(d) else 18.0), 16, {"lean": -24, "crouch": 3})
	await wait(10)
	await _crit_end(a, d)


## The eight trigrams on the ground about p (squashed into an ellipse), turned by "rot", "k"
## how far they have spread; "rise" raises a wall of light from each.
func _draw_b9_bagua(L: CanvasItem, e: Dictionary) -> void:
	var a: float = float(e["life"])
	var p: Vector2 = e["p"]
	var k: float = clampf(float(e["k"]), 0.0, 1.0)
	var rise: float = float(e["rise"])
	var rot: float = float(e["rot"])
	var c: Color = e["col"]
	var r := float(e["r"]) * k
	const FLAT := 0.35
	var oct := PackedVector2Array()
	for i in 9:
		var v := Vector2.from_angle(rot + i * TAU / 8.0 + PI / 8.0) * r * 1.08
		oct.append(p + Vector2(v.x, v.y * FLAT))
	L.draw_polyline(oct, Color(c, 0.7 * a), 1.0)
	L.draw_arc(p, r * 0.3, 0.0, TAU, 16, Color(c, 0.5 * a), 1.0)
	for i in 8:
		var ang := rot + i * TAU / 8.0
		var out := Vector2.from_angle(ang)
		var tg := Vector2(-out.y, out.x)
		for bar in 3:
			var m := out * r * (0.62 + bar * 0.13)
			var broken := ((i >> bar) & 1) == 1
			var u := m - tg * r * 0.17
			var w := m + tg * r * 0.17
			var pu := p + Vector2(u.x, u.y * FLAT)
			var pw := p + Vector2(w.x, w.y * FLAT)
			if broken:
				L.draw_line(pu, pu.lerp(pw, 0.4), Color(1, 1, 1, a), 1.2)
				L.draw_line(pu.lerp(pw, 0.6), pw, Color(1, 1, 1, a), 1.2)
			else:
				L.draw_line(pu, pw, Color(1, 1, 1, a), 1.2)
		if rise > 0.01:
			var base := p + Vector2(out.x * r * 0.75, out.y * r * 0.75 * FLAT)
			L.draw_line(base, base + Vector2(0, -70.0 * rise), Color(c, 0.3 * a), 4.0)
			L.draw_line(base, base + Vector2(0, -70.0 * rise), Color(1, 1, 1, 0.7 * a), 1.0)


## Scholar general close critical: the fan snaps shut and taps the foe once, and the eight
## trigrams open on the ground beneath them. Walls of light rise from them; the fan opens.
func anim_eight_trigrams(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var col: Color = a.pal["glow"]
	await _b8_step_in(a, d, 22.0, 12)
	a.set_pose("thrust")
	sfx("click", 1.4, 4.0)
	await wait(3)
	_light_hit(a, d)
	var bg := _custom(_draw_b9_bagua, Vector2(d.position.x, GROUND + 1.0), {"r": 28.0 + d.front_pad * 0.5, "k": 0.0, "rise": 0.0, "rot": 0.0, "col": col})
	sfx("cast", 0.8, 2.0)
	a.set_pose("crit_ready", {"shut": true})
	for i in 16:
		bg["k"] = smoothstep(0.0, 1.0, (i + 1) / 16.0)
		bg["rot"] = (1.0 - float(bg["k"])) * 2.0
		await wait(1)
	d.reacting = true
	sfx("shine", 0.8)
	for i in 12:
		bg["rise"] = (i + 1) / 12.0
		d.set_pose("hurt", {"lean": -6, "crouch": 2})
		await wait(1)
	await wait(6)
	a.set_pose("slash_up")
	sfx("wind", 0.8, 6.0)
	impact(a, d, true)
	sfx("boom", 1.0)
	shake = 8.0
	flash = 0.4
	bg["fade"] = 3.0
	for i in 8:
		var q := Vector2(d.position.x + rng.randf_range(-24, 24), GROUND - rng.randf_range(0, 50))
		fx.append({"type": "spark", "p": q, "v": Vector2(0, -rng.randf_range(80, 160)), "col": Color.WHITE if i % 2 else col, "life": 1.0, "age": 0.0})
	await _skid(d, dir * (6.0 if _hefty(d) else 16.0), 14, {"lean": -24, "crouch": 3})
	await wait(10)
	await _crit_end(a, d)


# ---- the enlightened one ----

## A fan of arms of light round p, behind him: "n" of them, reaching out as "k" goes to 1,
## each with an open palm.
func _draw_b9_arms(L: CanvasItem, e: Dictionary) -> void:
	var a: float = float(e["life"])
	var p: Vector2 = e["p"]
	var k: float = clampf(float(e["k"]), 0.0, 1.0)
	var c: Color = e["col"]
	var n: int = int(e["n"])
	var g: float = float(e["age"])
	var dir: float = float(e["dir"])
	for i in n:
		var t := i / (n - 1.0)
		var ang := lerpf(-PI * 0.95, -PI * 0.05, t)
		var ln_ := (20.0 + sin(t * PI) * 14.0) * k
		var tip := p + Vector2.from_angle(ang + sin(g * 3.0 + i) * 0.03) * ln_
		L.draw_line(p, tip, Color(c, 0.22 * a), 3.4)
		L.draw_line(p, tip, Color(c, 0.5 * a), 1.2)
		if k > 0.3:
			_b9_palm_shape(L, tip, 0.8, dir, Color(c, 0.75 * a * k))


## Enlightened far critical: a thousand arms of light open round him like a fan, and their
## palms go out one after another onto the foe; the last is his own, three times their size.
func anim_thousand_hands(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var col: Color = a.pal["glow"]
	a.set_pose("crit_ready")
	sfx("shine", 0.6, 2.0)
	var root := a.position + Vector2(-dir * 2.0, -22.0)
	var arms := _custom_back(_draw_b9_arms, root, {"k": 0.0, "n": 11, "col": col, "dir": float(dir)})
	for i in 16:
		arms["k"] = smoothstep(0.0, 1.0, (i + 1) / 16.0)
		await wait(1)
	await wait(12)
	# the palms go out, one after another
	var tp := _mid(d)
	var palms := []
	for i in 6:
		var t := (i * 2 + 1) / 12.0
		var from := root + Vector2.from_angle(lerpf(-PI * 0.95, -PI * 0.05, t)) * (20.0 + sin(t * PI) * 14.0)
		palms.append(_custom(_draw_b9_orb, from, {"kind": "palm", "col": col, "hd": Vector2(dir, 0), "dir": float(dir), "s": 1.2, "from": from}))
	a.set_pose("cast_up")
	for fr in 6 * 3 + 6:
		for i in 6:
			var pe: Dictionary = palms[i]
			var kk := clampf((fr - i * 3) / 6.0, 0.0, 1.0)
			if kk <= 0.0 or float(pe["life"]) <= 0.0:
				continue
			pe["p"] = (pe["from"] as Vector2).lerp(tp + Vector2(0, (i % 3 - 1) * 6.0), kk)
			if kk >= 1.0:
				pe["life"] = 0.0
				_light_hit(a, d)
				_burst(pe["p"], 4, col, Color.WHITE, 80.0)
		await wait(1)
	# his own palm
	a.set_pose("thrust", {"finger": false})
	var big := _custom(_draw_b9_orb, _whip_tip(a), {"kind": "palm", "col": col, "hd": Vector2(dir, 0), "dir": float(dir), "s": 3.0})
	sfx("whoosh", 0.7, 4.0)
	var from2 := _whip_tip(a)
	for i in 6:
		big["p"] = from2.lerp(tp, (i + 1) / 6.0)
		await wait(1)
	d.reacting = true
	impact(a, d, true)
	sfx("boom", 0.8)
	sfx("shine", 0.9, 4.0)
	flash = 0.6
	shake = 9.0
	big["fade"] = 4.0
	arms["fade"] = 3.0
	_burst(tp, 18, col, Color.WHITE, 150.0)
	await _skid(d, dir * (6.0 if _hefty(d) else 20.0), 16, {"lean": -26})
	await wait(8)
	await _crit_end(a, d)


## A lotus of light on the ground at p: "size" how big, "open" from a closed bud (0) to
## wide open (1), "shut" folds it up tall round whatever stands in it.
func _draw_b9_lotus(L: CanvasItem, e: Dictionary) -> void:
	var a: float = float(e["life"])
	var p: Vector2 = e["p"]
	var sz: float = float(e["size"])
	var op: float = float(e["open"])
	var sh_: float = float(e["shut"])
	var c: Color = e["col"]
	for layer in 2:
		var n := 7 if layer == 0 else 5
		var ln_ := sz * (1.0 + sh_ * 1.4) * (1.0 if layer == 0 else 0.7)
		for i in n:
			var t := i / (n - 1.0) - 0.5
			var spread := lerpf(0.25, 1.35, op) * (1.0 - sh_ * 0.8)
			var ang := -PI * 0.5 + t * spread * 2.0
			var tip := p + Vector2.from_angle(ang) * ln_
			var side := Vector2.from_angle(ang + PI * 0.5) * ln_ * 0.22
			var mid := p.lerp(tip, 0.5)
			var pts := PackedVector2Array([p, mid + side, tip, mid - side])
			var fill := Color(1.0, 0.75, 0.85, 0.35 * a) if layer == 0 else Color(c, 0.4 * a)
			L.draw_colored_polygon(pts, fill)
			pts.append(p)
			L.draw_polyline(pts, Color(1, 1, 1, 0.8 * a), 0.8)


## Enlightened close critical: he floats up to the foe and touches them with one finger. A
## lotus of light opens beneath them, then folds shut round them, and bursts.
func anim_lotus_seal(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var col: Color = a.pal["glow"]
	await _b8_step_in(a, d, 20.0, 12)
	a.set_pose("thrust")
	sfx("click", 1.6, 2.0)
	await wait(2)
	_light_hit(a, d)
	_ring_fx(_whip_tip(a), 3.0)
	await wait(4)
	var lo := _custom(_draw_b9_lotus, Vector2(d.position.x, GROUND), {"size": 4.0, "open": 0.0, "shut": 0.0, "col": col})
	sfx("shine", 0.7)
	a.set_pose("crit_ready")
	for i in 14:
		var f := (i + 1) / 14.0
		lo["size"] = lerpf(4.0, 18.0 + _tall(d) * 0.3, f)
		lo["open"] = f
		await wait(1)
	d.reacting = true
	sfx("whoosh", 0.9)
	for i in 8:
		lo["shut"] = (i + 1) / 8.0
		d.set_pose("hurt", {"lean": -4, "crouch": 2})
		await wait(1)
	await wait(12)
	a.set_pose("cast_up")
	impact(a, d, true)
	sfx("boom", 0.9)
	sfx("miracle", 1.2)
	flash = 0.6
	shake = 8.0
	lo["fade"] = 4.0
	for i in 14:
		fx.append({"type": "galepetal", "p": _mid(d) + Vector2(rng.randf_range(-8, 8), rng.randf_range(-12, 12)), "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(40, 110), "ph": rng.randf() * TAU, "col": Color(1.0, 0.75, 0.85) if i % 2 else col, "life": 1.0, "age": 0.0})
	await _skid(d, dir * (6.0 if _hefty(d) else 16.0), 14, {"lean": -24})
	await wait(10)
	await _crit_end(a, d)


# ---- the saci ----

## Saci far critical: he spins on his one leg and is gone into a whirlwind. It runs to the
## foe, lifts them, turns them over and over, and lets them drop; out he hops.
func anim_redemoinho(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var tx := a.position.x
	a.set_pose("crit_ready")
	sfx("wind", 0.8, 4.0)
	var tw := _custom(_draw_b9_whirl, Vector2(tx, GROUND), {"k": 0.0, "h": 64.0 + _tall(d) * 0.5})
	for i in 12:
		tw["k"] = (i + 1) / 12.0
		a.alpha = 1.0 - (i + 1) / 12.0
		a.set_pose("cast" if i % 4 < 2 else "cast_up")
		await wait(1)
	tw["cap"] = true
	while absf(d.position.x - tx) > 0.5:
		tx = move_toward(tx, d.position.x, 6.0)
		tw["p"] = Vector2(tx, GROUND)
		if rng.randf() < 0.5:
			_dust(Vector2(tx, GROUND))
		await wait(1)
	# up they go
	d.reacting = true
	sfx("wind", 0.6, 6.0)
	var lift := 6.0 if _hefty(d) else 22.0
	for i in 22:
		var f := minf(1.0, (i + 1) / 10.0)
		d.position.y = GROUND - lift * f + sin(i * 0.9) * 1.5
		d.set_pose("hurt", {"lean": -10, "rot": (i * 40.0 if not _hefty(d) else sin(i * 0.8) * 14.0)})
		if i == 8 or i == 16:
			_light_hit(a, d)
		await wait(1)
	# and down
	tw["fade"] = 4.0
	for i in 4:
		d.position.y = lerpf(GROUND - lift, GROUND, (i + 1) / 4.0)
		d.set_pose("hurt", {"lean": -20, "crouch": 4})
		await wait(1)
	d.position.y = GROUND
	impact(a, d, true)
	sfx("thud", 0.8, 4.0)
	shake = 9.0
	for i in 3:
		_dust(d.position + Vector2((i - 1) * 12.0, 0))
	# out of the wind, beside them
	a.position.x = clampf(d.position.x - dir * (24.0 + d.front_pad), 16.0, W - 16.0)
	a.alpha = 1.0
	a.set_pose("ready")
	_burst(a.position + Vector2(0, -12), 8, Color(0.95, 0.95, 1.0), Color(0.85, 0.16, 0.12), 80.0)
	await _stay_hurt(d, 14, {"lean": -22, "crouch": 5})
	await _crit_end(a, d)


## Saci close critical: a long pull on the pipe, the smoke blown full in the foe's face, and
## while they cough, a hop and a kick with the one leg he has.
func anim_cachimbo(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _b8_step_in(a, d, 18.0, 10)
	a.set_pose("idle", {"lean": -8, "nod": -10})
	sfx("fire", 1.6, -6.0)
	for i in 10:
		_embers(a.position + Vector2(dir * 7.0, -24.0), 1, 1.0, Color(1.0, 0.55, 0.2))
		await wait(1)
	a.set_pose("ready", {"lean": 14, "nod": 6})
	sfx("wind", 1.5)
	d.reacting = true
	for i in 10:
		fx.append({"type": "puff", "p": a.position + Vector2(dir * 8.0, -24.0), "v": Vector2(dir * rng.randf_range(60, 110), rng.randf_range(-20, 10)), "r": 2.4 + i * 0.2, "life": 0.35, "age": 0.0})
		d.set_pose("hurt", {"lean": -6 + sin(i * 1.5) * 6.0, "nod": 12})
		if i == 6:
			_light_hit(a, d)
		await wait(1)
	a.set_pose("windup", {"crouch": 5})
	await wait(6)
	sfx("swing", 1.3)
	var x0 := a.position.x
	for i in 5:
		a.position.x = x0 + dir * 6.0 * (i + 1) / 5.0
		a.position.y = GROUND - sin((i + 1) / 5.0 * PI * 0.5) * 6.0
		a.set_pose("thrust", {"lean": -18, "crouch": 0, "arm": -110, "arm2": -140, "kick": 1.0, "kang": -6})
		await wait(1)
	impact(a, d, true)
	sfx("hit", 0.9, 4.0)
	shake = 7.0
	_sparks(_mid(d), dir, 6)
	for i in 4:
		a.position.y = lerpf(GROUND - 6.0, GROUND, (i + 1) / 4.0)
		d.set_pose("hurt", {"lean": -26})
		await wait(1)
	a.position.y = GROUND
	a.set_pose("ready")
	await _skid(d, dir * (6.0 if _hefty(d) else 22.0), 14, {"lean": -26})
	await wait(8)
	await _crit_end(a, d)


# ---- the shaman ----

## A spirit wolf at p (its feet), running towards "dir": a pale glowing outline, its legs
## turning over with "ph"; s its size.
func _draw_b9_wolf(L: CanvasItem, e: Dictionary) -> void:
	var a: float = float(e["life"])
	var p: Vector2 = e["p"]
	var c: Color = e["col"]
	var dir: float = float(e["dir"])
	var ph: float = float(e["ph"])
	var s: float = float(e.get("s", 1.0))
	var q := func(x: float, y: float) -> Vector2: return p + Vector2(x * dir, y) * s
	var body := PackedVector2Array([q.call(-12, -14), q.call(-6, -17), q.call(6, -17), q.call(10, -19), q.call(13, -24), q.call(15, -25), q.call(16, -22), q.call(21, -21), q.call(21, -19), q.call(15, -17), q.call(12, -11), q.call(4, -10), q.call(-8, -10), q.call(-12, -11)])
	var fill := Color(c, 0.35 * a)
	var edge := Color(1, 1, 1, 0.85 * a)
	for i in 4:
		var hipx: float = [-9.0, -6.0, 8.0, 11.0][i]
		var sw := sin(ph + i * PI * 0.5 + (PI if i >= 2 else 0.0)) * 5.0
		var top: Vector2 = q.call(hipx, -11)
		var ft: Vector2 = q.call(hipx + sw, 0)
		L.draw_line(top, ft, Color(c, 0.5 * a), 2.0 * s)
	L.draw_colored_polygon(body, fill)
	body.append(body[0])
	L.draw_polyline(body, edge, 1.0)
	L.draw_colored_polygon(PackedVector2Array([q.call(13, -24), q.call(12, -29), q.call(15, -25)]), edge)
	L.draw_line(q.call(-12, -14), q.call(-19, -18 + sin(ph) * 2.0), Color(c, 0.6 * a), 2.4 * s)
	L.draw_circle(q.call(17, -22), 0.9 * s, Color(1, 1, 1, a))


## Shaman far critical: three beats on the drum, and on the third a wolf of spirit leaps out
## of it, runs the field and springs on the foe.
func anim_spirit_wolf(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var col: Color = a.pal["glow"]
	var drum := a.position + Vector2(dir * 8.0, -18.0)
	for k in 3:
		a.set_pose("cast")
		await wait(4)
		a.set_pose("cast_up")
		sfx("thud", 1.2 - k * 0.1, 2.0 + k * 2.0)
		_sound_ring(drum, 0, 50.0 + k * 20.0, col)
		await wait(4)
	sfx("roar", 1.3, -2.0)
	var wolf := _custom(_draw_b9_wolf, Vector2(drum.x, GROUND), {"col": col, "dir": float(dir), "ph": 0.0, "s": 0.4})
	var x := drum.x
	var stop := d.position.x - dir * (26.0 + d.front_pad)
	var n := 0
	while (stop - x) * dir > 0.5 and n < 60:
		x = move_toward(x, stop, 7.0)
		wolf["p"] = Vector2(x, GROUND)
		wolf["ph"] = float(wolf["ph"]) + 0.9
		wolf["s"] = minf(1.3, float(wolf["s"]) + 0.14)
		if n % 3 == 0:
			_embers(Vector2(x - dir * 10.0, GROUND - 14.0), 1, 3.0, col)
		n += 1
		await wait(1)
	# the spring
	var x1 := d.position.x - dir * 6.0
	for i in 7:
		var f := (i + 1) / 7.0
		wolf["p"] = Vector2(lerpf(stop, x1, f), GROUND - sin(f * PI) * 14.0 - _tall(d) * 0.3 * f)
		await wait(1)
	d.reacting = true
	impact(a, d, true)
	_bite_fx(d)
	sfx("crit", 1.0)
	shake = 9.0
	wolf["fade"] = 4.0
	for i in 10:
		fx.append({"type": "spark", "p": _mid(d), "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(40, 120), "col": col if i % 2 else Color.WHITE, "life": 1.0, "age": 0.0})
	await _skid(d, dir * (6.0 if _hefty(d) else 20.0), 14, {"lean": -26, "crouch": 3})
	a.set_pose("ready")
	await wait(8)
	await _crit_end(a, d)


## A great spirit bear standing up behind the shaman, its feet at p, facing "dir": "rise" (0
## to 1) how far it has come into being, "paw" (0 to 1) its forepaw from raised high to swept
## down.
func _draw_b9_bear(L: CanvasItem, e: Dictionary) -> void:
	var rise: float = clampf(float(e["rise"]), 0.0, 1.0)
	var a: float = float(e["life"]) * rise
	if a <= 0.01:
		return
	var p: Vector2 = e["p"] + Vector2(0, (1.0 - rise) * 14.0)
	var c: Color = e["col"]
	var dir: float = float(e["dir"])
	var paw: float = float(e["paw"])
	var q := func(x: float, y: float) -> Vector2: return p + Vector2(x * dir, y)
	var fill := Color(c, 0.32 * a)
	var edge := Color(1, 1, 1, 0.8 * a)
	# the rear forepaw, hanging
	L.draw_line(q.call(-2, -50), q.call(-6, -24), Color(c, 0.3 * a), 8.0)
	# the body: broad hips, a hump at the shoulders, the chest out front
	var body := PackedVector2Array([q.call(-14, 0), q.call(-20, -14), q.call(-22, -32), q.call(-18, -50), q.call(-8, -62), q.call(4, -64), q.call(12, -58), q.call(16, -44), q.call(15, -26), q.call(10, -10), q.call(12, 0)])
	L.draw_colored_polygon(body, fill)
	body.append(body[0])
	L.draw_polyline(body, edge, 1.0)
	L.draw_line(q.call(-4, 0), q.call(-2, -14), edge, 0.8)
	# the head: a round skull, a blunt snout, round ears
	var hd: Vector2 = q.call(12, -66)
	L.draw_circle(q.call(8, -76), 3.4, fill)
	L.draw_arc(q.call(8, -76), 3.4, 0.0, TAU, 10, edge, 0.8)
	L.draw_circle(hd, 8.0, fill)
	L.draw_arc(hd, 8.0, 0.0, TAU, 20, edge, 1.0)
	var sn := PackedVector2Array([hd + Vector2(4 * dir, -3), hd + Vector2(13 * dir, -1), hd + Vector2(14 * dir, 3), hd + Vector2(5 * dir, 5)])
	L.draw_colored_polygon(sn, fill)
	L.draw_polyline(PackedVector2Array([sn[0], sn[1], sn[2], sn[3]]), edge, 1.0)
	L.draw_circle(hd + Vector2(13.5 * dir, 0), 1.4, edge)
	L.draw_circle(hd + Vector2(3 * dir, -3), 1.2, Color(1, 1, 1, a))
	# the front forepaw, raised high, then swept down
	var sh_: Vector2 = q.call(8, -52)
	var ang := lerpf(-PI * 0.6, PI * 0.2, paw)
	var pw := sh_ + Vector2(cos(ang) * dir, sin(ang)) * 30.0
	L.draw_line(sh_, pw, Color(c, 0.4 * a), 10.0)
	L.draw_line(sh_ + Vector2(0, -4), pw + Vector2(0, -3), edge, 0.8)
	L.draw_circle(pw, 5.4, fill)
	L.draw_arc(pw, 5.4, 0.0, TAU, 12, edge, 0.8)
	for i in 3:
		var cv := Vector2(cos(ang + (i - 1) * 0.45) * dir, sin(ang + (i - 1) * 0.45)) * 9.0
		L.draw_line(pw + cv * 0.5, pw + cv, edge, 1.2)


## Shaman close critical: one hard beat on the drum, and a bear of spirit rises out of the
## ground behind her, roaring; its paw comes down on the foe.
func anim_bear_spirit(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var col: Color = a.pal["glow"]
	await _b8_step_in(a, d, 24.0, 12)
	a.set_pose("cast")
	await wait(5)
	a.set_pose("cast_up")
	sfx("thud", 0.8, 6.0)
	_sound_ring(a.position + Vector2(dir * 8.0, -18.0), 0, 70.0, col)
	var bear := _custom_back(_draw_b9_bear, Vector2(a.position.x - dir * 10.0, GROUND), {"col": col, "dir": float(dir), "rise": 0.0, "paw": 0.0})
	for i in 14:
		bear["rise"] = smoothstep(0.0, 1.0, (i + 1) / 14.0)
		await wait(1)
	sfx("roar", 0.6, 4.0)
	shake = 3.0
	a.set_pose("crit_ready")
	await wait(12)
	sfx("whoosh", 0.7, 4.0)
	for i in 6:
		bear["paw"] = (i + 1) / 6.0
		await wait(1)
	d.reacting = true
	impact(a, d, true)
	sfx("crit", 0.8)
	shake = 10.0
	for k in 3:
		fx.append({"type": "claw", "p": _mid(d) + Vector2((k - 1) * 4.0 * dir, 0), "d": Vector2(dir * 0.4, 1).normalized(), "life": 1.0, "age": 0.0})
	_burst(_mid(d), 12, col, Color.WHITE, 120.0)
	bear["fade"] = 3.0
	await _skid(d, dir * (6.0 if _hefty(d) else 22.0), 16, {"lean": -28, "crouch": 4})
	await wait(8)
	await _crit_end(a, d)


# ---- the orc shaman ----

## Orc shaman far critical: the skull staff raised to the sky, the skull's eyes blaze, the
## light goes; green lightning, twice, then all of it at once.
func anim_green_lightning(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var col: Color = a.pal["glow"]
	a.set_pose("crit_ready")
	a.glint = 1.0
	sfx("thunder", 0.7, -4.0)
	_tween_dim(0.6, 10)
	for i in 12:
		if i % 3 == 0:
			_embers(_whip_tip(a), 2, 3.0, col)
		await wait(1)
	var tp := Vector2(d.position.x, GROUND - 2.0)
	for k in 2:
		_b9_zap(tp + Vector2((k * 2 - 1) * 6.0, 0), col)
		sfx("thunder", 1.2, -2.0)
		_light_hit(a, d)
		_embers(tp, 4, 6.0, col)
		await wait(9)
	a.set_pose("cast_up", {"sword": -90, "arm": -60})
	await wait(4)
	d.reacting = true
	impact(a, d, true)
	sfx("thunder", 0.8, 6.0)
	sfx("boom", 0.9)
	shake = 10.0
	flash = 0.5
	for i in 10:
		if i % 2 == 0:
			_b9_zap(tp + Vector2(rng.randf_range(-6, 6), 0), col)
		d.set_pose("hurt", {"lean": -12 + sin(i * 2.0) * 8.0, "crouch": 4})
		_embers(tp + Vector2(0, -rng.randf_range(0, 30)), 2, 6.0, col)
		await wait(1)
	await _skid(d, dir * (6.0 if _hefty(d) else 14.0), 12, {"lean": -24, "crouch": 4})
	await wait(8)
	await _crit_end(a, d)


## Orc shaman close critical: the skull on the staff snaps at the foe and bites; pulled back,
## it opens wide, and green fire pours out of it into them.
func anim_skull_bite(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var col: Color = a.pal["glow"]
	await _b8_step_in(a, d, 18.0, 12)
	a.set_pose("thrust", {"jaw": 1.0})
	sfx("swing", 1.0)
	await wait(4)
	a.set_pose("thrust", {"jaw": 0.0})
	sfx("click", 0.8, 4.0)
	_bite_fx(d)
	_light_hit(a, d)
	await wait(6)
	a.set_pose("windup", {"jaw": 0.4})
	await wait(8)
	a.set_pose("thrust", {"jaw": 1.0, "lean": 22})
	sfx("fire", 0.7, 6.0)
	d.reacting = true
	for i in 16:
		var m := _whip_tip(a)
		for j in 2:
			fx.append({"type": "ember", "p": m, "v": Vector2(dir * rng.randf_range(120, 200), rng.randf_range(-40, 30)), "r": 2.6 - j, "col": col if j == 0 else Color(0.85, 1.0, 0.6), "life": 1.0, "age": 0.0})
		d.set_pose("hurt", {"lean": -10 - i * 0.6, "crouch": 2})
		if i == 6:
			_light_hit(a, d)
		await wait(1)
	impact(a, d, true)
	sfx("boom", 1.0)
	shake = 8.0
	_burst(_mid(d), 16, col, Color(0.85, 1.0, 0.6), 140.0)
	a.set_pose("thrust", {"jaw": 0.0})
	await _skid(d, dir * (6.0 if _hefty(d) else 20.0), 14, {"lean": -26})
	await wait(8)
	await _crit_end(a, d)


# ---- the medium ----

## Hands of the dead, pale green, risen out of the ground round p: "rise" how far up they
## have come, "grip" how far they have closed in on the middle.
func _draw_b9_hands(L: CanvasItem, e: Dictionary) -> void:
	var a: float = float(e["life"])
	var p: Vector2 = e["p"]
	var c: Color = e["col"]
	var rise: float = clampf(float(e["rise"]), 0.0, 1.0)
	var grip: float = clampf(float(e["grip"]), 0.0, 1.0)
	var w: float = float(e["w"])
	var g: float = float(e["age"])
	for i in 4:
		var side := -1.0 if i % 2 == 0 else 1.0
		var x0 := p.x + side * (w + (i >> 1) * 6.0)
		var top := Vector2(lerpf(x0, p.x + side * 4.0, grip * 0.7) + sin(g * 5.0 + i) * 1.0, GROUND - (20.0 + (i >> 1) * 10.0) * rise)
		var base := Vector2(x0, GROUND + 2.0)
		L.draw_line(base, top, Color(c, 0.4 * a), 6.0)
		L.draw_line(base + Vector2(side, 0), top + Vector2(side, 0), Color(1, 1, 1, 0.6 * a), 0.8)
		L.draw_circle(top, 3.4, Color(c, 0.6 * a))
		for f in 4:
			var ang := -PI * 0.5 + (f - 1.5) * 0.38 - side * grip * 1.2
			var tip := top + Vector2.from_angle(ang) * 7.0
			L.draw_line(top, tip, Color(c, 0.85 * a), 1.6)
			L.draw_line(tip, tip + Vector2.from_angle(ang - side * 0.8) * 2.0, Color(1, 1, 1, 0.8 * a), 1.0)
		L.draw_line(top, top + Vector2.from_angle(-PI * 0.5 + side * 1.4) * 4.0, Color(c, 0.85 * a), 1.6)


## Medium far critical: the crystal ball raised, a light in it; the dead answer. Their hands
## come up out of the ground round the foe, take hold, and pull them down.
func anim_seance(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var col: Color = a.pal["glow"]
	a.set_pose("crit_ready")
	a.glint = 1.0
	sfx("dark", 0.8)
	_tween_dim(0.5, 10)
	for i in 8:
		_embers(_whip_tip(a), 1, 4.0, col)
		await wait(1)
	var hands := _custom(_draw_b9_hands, Vector2(d.position.x, GROUND), {"col": col, "rise": 0.0, "grip": 0.0, "w": 9.0 + d.front_pad * 0.5})
	sfx("dark", 0.6, 4.0)
	for i in 14:
		hands["rise"] = smoothstep(0.0, 1.0, (i + 1) / 14.0)
		if i % 4 == 0:
			_dust(Vector2(d.position.x + rng.randf_range(-12, 12), GROUND))
		await wait(1)
	d.reacting = true
	for i in 6:
		hands["grip"] = (i + 1) / 6.0
		d.set_pose("hurt", {"lean": -6, "crouch": 2})
		await wait(1)
	_light_hit(a, d)
	await wait(10)
	# down
	a.set_pose("cast_up", {"arm": 40})
	impact(a, d, true)
	sfx("purge", 0.7, 4.0)
	shake = 9.0
	for i in 12:
		hands["rise"] = 1.0 - (i + 1) / 12.0 * 0.6
		d.set_pose("hurt", {"lean": -4, "crouch": 2 + i * 0.6})
		if i % 3 == 0:
			_burst(_mid(d), 3, col, Color.WHITE, 80.0)
		await wait(1)
	hands["fade"] = 3.0
	await _stay_hurt(d, 10, {"lean": -14, "crouch": 9})
	await _crit_end(a, d)


## A wailing ghost flying along "dir": a pale sheet with a ragged tail, hollow eyes and an
## open mouth.
func _draw_b9_ghost(L: CanvasItem, e: Dictionary) -> void:
	var a: float = float(e["life"])
	var p: Vector2 = e["p"]
	var c: Color = e["col"]
	var dir: float = float(e["dir"])
	var g: float = float(e["age"])
	var s: float = float(e["s"])
	var fill := Color(c, 0.5 * a)
	var edge := Color(1, 1, 1, 0.85 * a)
	# the ragged tail, streaming back from the head in tapering pieces
	var prev := p
	for i in 6:
		var t := (i + 1) / 6.0
		var q := p + Vector2(-t * 20.0 * dir, sin(g * 20.0 + t * 6.0) * 2.0 * t + t * 2.0) * s
		var w0 := (6.0 - i * 1.0) * s
		var w1 := (5.0 - i * 1.0) * s
		L.draw_colored_polygon(PackedVector2Array([prev + Vector2(0, -w0), q + Vector2(0, -maxf(w1, 0.4)), q + Vector2(0, maxf(w1, 0.4)), prev + Vector2(0, w0)]), fill)
		L.draw_line(prev + Vector2(0, -w0), q + Vector2(0, -maxf(w1, 0.4)), edge, 0.8)
		L.draw_line(prev + Vector2(0, w0), q + Vector2(0, maxf(w1, 0.4)), edge, 0.8)
		prev = q
	L.draw_circle(p, 7.0 * s, fill)
	L.draw_arc(p, 7.0 * s, 0.0, TAU, 20, edge, 1.0)
	var dark := Color(0.05, 0.12, 0.1, a)
	L.draw_circle(p + Vector2(2.2 * dir, -2.0) * s, 1.3 * s, dark)
	L.draw_circle(p + Vector2(-1.0 * dir, -2.0) * s, 1.3 * s, dark)
	L.draw_circle(p + Vector2(1.0 * dir, 2.4) * s, 1.8 * s, dark)


## Medium close critical: she holds the crystal ball up to the foe's face, and something in it
## is let out: a wailing ghost bursts from the glass, straight through them.
func anim_crystal_gaze(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var col: Color = a.pal["glow"]
	await _b8_step_in(a, d, 22.0, 12)
	a.set_pose("windup")
	await wait(5)
	a.set_pose("thrust")
	sfx("shine", 1.2)
	for i in 10:
		if i % 3 == 0:
			fx.append({"type": "circle", "p": _whip_tip(a) + Vector2(0, 6), "col": col, "life": 0.6, "age": 0.0})
		await wait(1)
	sfx("dark", 1.0, 4.0)
	sfx("roar", 1.6, -4.0)
	var from := _whip_tip(a)
	var tp := _mid(d)
	var gh := _custom(_draw_b9_ghost, from, {"col": col, "dir": float(dir), "s": 0.4})
	d.reacting = true
	for i in 16:
		var f := (i + 1) / 16.0
		gh["p"] = from.lerp(tp + Vector2(dir * 60.0, -10.0), f)
		gh["s"] = minf(1.6, 0.4 + f * 3.0)
		if i == 5:
			impact(a, d, true)
			shake = 8.0
			flash = 0.3
			_burst(tp, 14, col, Color.WHITE, 130.0)
		if i >= 5:
			d.set_pose("hurt", {"lean": -24, "crouch": 3})
		await wait(1)
	gh["fade"] = 4.0
	await _skid(d, dir * (6.0 if _hefty(d) else 14.0), 12, {"lean": -24, "crouch": 3})
	await wait(8)
	await _crit_end(a, d)


# ---- the ifrit ----

## Ifrit far critical: wings spread and both hands ablaze; he strikes the ground, a line of
## fire runs to the foe, and a pillar of it goes up where they stand.
func anim_inferno_pillar(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var col: Color = a.pal["glow"]
	a.set_pose("crit_ready", {"wings": 0.5})
	sfx("fire", 0.7, 2.0)
	for i in 12:
		_embers(a.position + Vector2(rng.randf_range(-10, 10), -rng.randf_range(10, 40)), 1, 2.0, col)
		await wait(1)
	a.set_pose("windup", {"wings": 0.5})
	await wait(5)
	a.set_pose("slash", {"wings": 0.3, "arm": 70, "lean": 30, "crouch": 6})
	sfx("thud", 0.9, 2.0)
	shake = 3.0
	var x0 := a.position.x + dir * 10.0
	var x1 := d.position.x
	for i in 12:
		var x := lerpf(x0, x1, (i + 1) / 12.0)
		fx.append({"type": "hellfire", "x": x, "h": 12.0, "w": 4.0, "life": 0.7, "age": 0.0})
		_embers(Vector2(x, GROUND - 2.0), 1, 3.0, col)
		await wait(1)
	d.reacting = true
	sfx("fire", 0.5, 6.0)
	for k in 3:
		fx.append({"type": "hellfire", "x": x1 + (k - 1) * 9.0, "h": (90.0 if k == 1 else 60.0) + _tall(d), "w": 11.0 if k == 1 else 7.0, "life": 1.0, "age": 0.0})
	impact(a, d, true)
	sfx("boom", 0.7)
	shake = 10.0
	flash = 0.4
	a.set_pose("cast_up", {"wings": 0.5, "arm": -40})
	for i in 18:
		_embers(Vector2(x1 + rng.randf_range(-10, 10), GROUND - rng.randf_range(0, 70)), 1, 4.0, B9_FIRE[i % 3])
		d.set_pose("hurt", {"lean": -14 + sin(i * 1.4) * 6.0, "crouch": 3})
		await wait(1)
	await _skid(d, dir * (6.0 if _hefty(d) else 14.0), 12, {"lean": -24, "crouch": 3})
	a.set_pose("ready")
	await wait(6)
	await _crit_end(a, d)


## Ifrit close critical: a curved sword of flame takes shape in his hand; a cut across, and
## a great cut down, the fire following the blade.
func anim_flame_scimitar(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var col: Color = a.pal["glow"]
	a.set_pose("crit_ready", {"blade": true, "arm": 20, "sword": -60})
	sfx("fire", 1.0, 2.0)
	for i in 8:
		_embers(_whip_tip(a), 2, 3.0, col)
		await wait(1)
	await _b8_step_in(a, d, 26.0, 12, "run", {"blade": true})
	a.set_pose("windup", {"blade": true, "arm": -40, "sword": -20, "lean": -4})
	await wait(5)
	a.set_pose("slash", {"blade": true, "arm": 40, "sword": 60})
	_arc(a, -40, 70, 26, col)
	sfx("swing", 1.0)
	_light_hit(a, d)
	_embers(_mid(d), 4, 6.0, col)
	await wait(7)
	a.set_pose("windup", {"blade": true})
	await wait(8)
	a.set_pose("slash", {"blade": true, "echo": 2})
	_arc(a, -120, 80, 30, col)
	sfx("swing", 0.8, 2.0)
	await wait(2)
	impact(a, d, true)
	sfx("fire", 0.6, 6.0)
	sfx("crit", 0.9)
	shake = 9.0
	_burst(_mid(d), 18, B9_FIRE[0], B9_FIRE[1], 150.0)
	fx.append({"type": "hellfire", "x": d.position.x, "h": 44.0 + _tall(d), "w": 8.0, "life": 1.0, "age": 0.0})
	await _skid(d, dir * (6.0 if _hefty(d) else 20.0), 14, {"lean": -26})
	await wait(8)
	a.set_pose("ready")
	await _crit_end(a, d)


# ---- the nereid ----

## A wave rolling along "dir", its crest at x: "h" how tall, a curl of foam on top.
func _draw_b9_wave(L: CanvasItem, e: Dictionary) -> void:
	var a: float = float(e["life"])
	var x: float = float(e["x"])
	var dir: float = float(e["dir"])
	var hh: float = float(e["h"])
	var g: float = float(e["age"])
	var bl: float = float(e.get("back", 70.0))
	if hh <= 0.5:
		return
	var back := PackedVector2Array()
	back.append(Vector2(x - dir * bl, GROUND + 2.0))
	for i in 9:
		var t := i / 8.0
		back.append(Vector2(x - dir * (bl - t * (bl - 4.0)), GROUND - hh * pow(t, 1.6) + sin(g * 8.0 + t * 6.0) * 1.2))
	var crest := Vector2(x + dir * 4.0, GROUND - hh)
	back.append(crest)
	back.append(crest + Vector2(dir * 8.0, hh * 0.18))
	back.append(Vector2(x + dir * 6.0, GROUND - hh * 0.5))
	back.append(Vector2(x + dir * 2.0, GROUND + 2.0))
	L.draw_colored_polygon(back, Color(0.2, 0.55, 0.9, 0.7 * a))
	var inner := PackedVector2Array()
	for i in back.size():
		inner.append(back[i].lerp(Vector2(x - dir * bl * 0.3, GROUND), 0.35))
	L.draw_colored_polygon(inner, Color(0.35, 0.75, 1.0, 0.5 * a))
	L.draw_polyline(PackedVector2Array([back[7], back[8], back[9], crest, crest + Vector2(dir * 8.0, hh * 0.18)]), Color(0.95, 1.0, 1.0, a), 2.0)
	for i in 5:
		L.draw_circle(crest + Vector2(dir * (2.0 + i * 1.6), hh * 0.04 * i + sin(g * 14.0 + i) * 1.2), 1.4, Color(1, 1, 1, a))


## Nereid far critical: her arms go up and the sea comes up with them: a wave rises in front of
## her, rolls across the field and breaks over the foe.
func anim_tidal_wave(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	a.set_pose("crit_ready")
	sfx("water", 0.6, 4.0)
	var x := a.position.x + dir * 26.0
	var x0 := x
	var top := 54.0 + _tall(d)
	var wave := _custom(_draw_b9_wave, Vector2.ZERO, {"x": x, "dir": float(dir), "h": 0.0, "back": 18.0})
	for i in 14:
		wave["h"] = top * smoothstep(0.0, 1.0, (i + 1) / 14.0)
		if i % 4 == 0:
			_splash(Vector2(x, GROUND - 2.0), 3, dir)
		await wait(1)
	a.set_pose("cast_up")
	sfx("water", 0.5, 6.0)
	var stop := d.position.x - dir * 4.0
	var n := 0
	while (stop - x) * dir > 0.5 and n < 60:
		x = move_toward(x, stop, 7.0)
		wave["x"] = x
		wave["back"] = minf(70.0, 18.0 + absf(x - x0))
		if n % 3 == 0:
			_splash(Vector2(x, GROUND - 2.0), 2, dir)
		n += 1
		await wait(1)
	# it breaks
	d.reacting = true
	impact(a, d, true)
	sfx("boom", 0.8)
	shake = 10.0
	for i in 3:
		_splash(_mid(d) + Vector2(0, -i * 10.0), 14, dir)
	for i in 12:
		var f := (i + 1) / 12.0
		wave["x"] = float(wave["x"]) + dir * 4.0
		wave["h"] = top * (1.0 - f)
		d.set_pose("hurt", {"lean": -24, "crouch": 3})
		await wait(1)
	wave["life"] = 0.0
	await _skid(d, dir * (6.0 if _hefty(d) else 16.0), 12, {"lean": -24, "crouch": 3})
	a.set_pose("ready")
	await wait(6)
	await _crit_end(a, d)


## Nereid close critical: the water of her hair lashes out at the foe, high and then low; at
## the third it comes all together, a spear of the sea, straight through.
func anim_sea_tresses(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _b8_step_in(a, d, 26.0, 12)
	var aim := _aim_pt(a, d)
	for k in 2:
		var at := aim + Vector2(0, -4.0 if k == 0 else 6.0)
		sfx("water", 1.3 - k * 0.2)
		for i in 5:
			a.set_pose("cast_up", {"lash": (i + 1) / 5.0, "aim": at, "lean": -6})
			await wait(1)
		_light_hit(a, d)
		_splash(_mid(d), 6, dir)
		for i in 4:
			a.set_pose("cast_up", {"lash": 1.0 - (i + 1) / 4.0, "aim": at, "lean": -6})
			await wait(1)
		await wait(2)
	a.set_pose("crit_ready", {"lash": 0.0})
	await wait(8)
	sfx("water", 0.7, 6.0)
	for i in 3:
		a.set_pose("thrust", {"lash": (i + 1) / 3.0, "aim": aim + Vector2(8, 0)})
		await wait(1)
	impact(a, d, true)
	sfx("boom", 1.0)
	shake = 8.0
	_splash(_mid(d), 20, dir)
	_splash(_mid(d) + Vector2(dir * 10.0, 0), 10, dir)
	await _skid(d, dir * (6.0 if _hefty(d) else 20.0), 14, {"lean": -26})
	for i in 5:
		a.set_pose("ready", {"lash": 1.0 - (i + 1) / 5.0, "aim": aim})
		await wait(1)
	await wait(4)
	await _crit_end(a, d)


# ---- the pyriad ----

## A lash of fire from p to "q", bowed up in an arc; "k" (0 to 1) how far it has reached.
func _draw_b9_firelash(L: CanvasItem, e: Dictionary) -> void:
	var a: float = float(e["life"])
	var p: Vector2 = e["p"]
	var q: Vector2 = e["q"]
	var k: float = clampf(float(e["k"]), 0.0, 1.0)
	var g: float = float(e["age"])
	var pts := PackedVector2Array()
	var n := int(20 * k) + 1
	for i in n + 1:
		var t := (i / 20.0)
		pts.append(p.lerp(q, t) + Vector2(0, -sin(t * PI) * 26.0 + sin(g * 30.0 + t * 10.0) * 1.0))
	if pts.size() < 2:
		return
	L.draw_polyline(pts, Color(B9_FIRE[0], 0.5 * a), 7.0)
	L.draw_polyline(pts, Color(B9_FIRE[1], 0.85 * a), 3.4)
	L.draw_polyline(pts, Color(B9_FIRE[2], a), 1.2)


## Pyriad far critical: her hair goes up in a blaze twice her height; she throws her head and
## the whole of it lashes out across the field onto the foe.
func anim_wildfire_lash(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	a.set_pose("crit_ready", {"flare": 1.0})
	sfx("fire", 0.7, 4.0)
	for i in 16:
		_embers(a.position + Vector2(-dir * rng.randf_range(0, 10), -rng.randf_range(30, 46)), 1, 3.0, B9_FIRE[i % 3])
		await wait(1)
	a.set_pose("windup", {"flare": 1.0})
	await wait(6)
	a.set_pose("slash", {"flare": 1.0, "nod": 20})
	sfx("whoosh", 0.8, 4.0)
	var lash := _custom(_draw_b9_firelash, a.position + Vector2(dir * 2.0, -34.0), {"q": _mid(d), "k": 0.0})
	for i in 6:
		lash["k"] = (i + 1) / 6.0
		await wait(1)
	d.reacting = true
	impact(a, d, true)
	sfx("fire", 0.5, 6.0)
	sfx("crit", 1.0)
	shake = 9.0
	flash = 0.3
	_burst(_mid(d), 20, B9_FIRE[0], B9_FIRE[1], 160.0)
	for k in 3:
		fx.append({"type": "hellfire", "x": d.position.x + (k - 1) * 12.0, "h": 30.0 + _tall(d) * 0.5, "w": 6.0, "life": 0.9, "age": 0.0})
	lash["fade"] = 5.0
	a.set_pose("slash", {"flare": 0.4})
	await _skid(d, dir * (6.0 if _hefty(d) else 18.0), 14, {"lean": -26})
	await wait(8)
	await _crit_end(a, d)


## A little heart of fire at p, beating with "beat".
func _draw_b9_heart(L: CanvasItem, e: Dictionary) -> void:
	var a: float = float(e["life"])
	var p: Vector2 = e["p"]
	var s: float = float(e["s"]) * (1.0 + float(e.get("beat", 0.0)) * absf(sin(float(e["age"]) * 18.0)) * 0.4)
	for pass_ in 2:
		var w := 1.2 if pass_ == 0 else 0.0
		var c: Color = Color(B9_FIRE[0], 0.4 * a) if pass_ == 0 else Color(B9_FIRE[1], a)
		L.draw_circle(p + Vector2(-1.2, -0.8) * s, (1.4 + w) * s, c)
		L.draw_circle(p + Vector2(1.2, -0.8) * s, (1.4 + w) * s, c)
		L.draw_colored_polygon(PackedVector2Array([p + Vector2(-2.6 - w, -0.4) * s, p + Vector2(2.6 + w, -0.4) * s, p + Vector2(0, 2.8 + w) * s]), c)
	L.draw_circle(p + Vector2(-1.0, -1.0) * s, 0.5 * s, Color(1, 1, 0.9, a))


## Pyriad close critical: a kiss blown from her fingertips: a little heart of fire floats over
## to the foe and settles on them, beats once, twice, and goes up.
func anim_blown_kiss(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _b8_step_in(a, d, 28.0, 10)
	a.set_pose("cast", {"arm": -150, "ext": -2.0})
	await wait(10)
	a.set_pose("cast_up", {"arm": -20})
	sfx("shine", 1.6, -2.0)
	var from := a.position + Vector2(dir * 8.0, -28.0)
	var tp := _mid(d) + Vector2(-dir * 4.0, -2.0)
	var ht := _custom(_draw_b9_heart, from, {"s": 1.4})
	for i in 18:
		var f := (i + 1) / 18.0
		ht["p"] = from.lerp(tp, f) + Vector2(0, sin(f * TAU) * 3.0)
		if i % 4 == 0:
			_embers(ht["p"], 1, 1.0, B9_FIRE[1])
		await wait(1)
	ht["beat"] = 1.0
	d.reacting = true
	d.set_pose("hurt", {"lean": -4})
	sfx("fire", 1.4, -2.0)
	await wait(10)
	impact(a, d, true)
	sfx("boom", 0.8)
	sfx("fire", 0.6, 6.0)
	shake = 9.0
	flash = 0.4
	ht["life"] = 0.0
	_burst(tp, 24, B9_FIRE[0], B9_FIRE[2], 170.0)
	fx.append({"type": "hellfire", "x": d.position.x, "h": 50.0 + _tall(d), "w": 10.0, "life": 1.0, "age": 0.0})
	a.set_pose("ready")
	await _skid(d, dir * (6.0 if _hefty(d) else 20.0), 14, {"lean": -26, "crouch": 3})
	await wait(8)
	await _crit_end(a, d)


# ---- the nymph ----

## A vine growing along the ground from p towards "q", leaves sprouting on it; "k" (0 to 1)
## how far it has got.
func _draw_b9_creeper(L: CanvasItem, e: Dictionary) -> void:
	var a: float = float(e["life"])
	var p: Vector2 = e["p"]
	var q: Vector2 = e["q"]
	var k: float = clampf(float(e["k"]), 0.0, 1.0)
	var pts := PackedVector2Array()
	var n := int(24 * k) + 1
	for i in n + 1:
		var t := i / 24.0
		pts.append(p.lerp(q, t) + Vector2(0, sin(t * 18.0) * 1.6 - 1.0))
	if pts.size() < 2:
		return
	L.draw_polyline(pts, Color(0.25, 0.5, 0.18, a), 2.2)
	for i in range(2, pts.size(), 3):
		var up := -1.0 if i % 2 == 0 else 1.0
		var lp := pts[i] + Vector2(0, -3.0 if up < 0.0 else -1.6)
		L.draw_colored_polygon(PackedVector2Array([pts[i], lp + Vector2(-1.8, 0), lp + Vector2(0, -1.6), lp + Vector2(1.8, 0)]), Color(B9_LEAF[i % 2], a))


## Flowers opening all over p's tangle: "k" (0 to 1) how far they have bloomed.
func _draw_b9_blooms(L: CanvasItem, e: Dictionary) -> void:
	var a: float = float(e["life"])
	var p: Vector2 = e["p"]
	var k: float = clampf(float(e["k"]), 0.0, 1.0)
	var spots: Array = e["spots"]
	for i in spots.size():
		var c: Vector2 = p + (spots[i] as Vector2)
		var r := 2.6 * clampf(k * 1.6 - i * 0.08, 0.0, 1.0)
		if r <= 0.1:
			continue
		for j in 5:
			L.draw_circle(c + Vector2.from_angle(j * TAU / 5.0) * r * 0.8, r * 0.6, Color(B9_LEAF[2], a))
		L.draw_circle(c, r * 0.45, Color(1.0, 0.9, 0.4, a))


## Nymph far critical: a hand to the earth, and a vine runs from it across the ground to the
## foe; roots burst up round them and take hold, and flowers open all over them as they
## squeeze.
func anim_overgrowth(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var col: Color = a.pal["glow"]
	a.set_pose("crouch_low")
	sfx("cast", 0.9)
	_ring_fx(a.position + Vector2(dir * 8.0, -2.0), 4.0)
	await wait(6)
	var vine := _custom(_draw_b9_creeper, a.position + Vector2(dir * 8.0, 0.0), {"q": Vector2(d.position.x, GROUND), "k": 0.0})
	for i in 14:
		vine["k"] = (i + 1) / 14.0
		if i % 4 == 0:
			_dust(Vector2(lerpf(a.position.x, d.position.x, (i + 1) / 14.0), GROUND))
		await wait(1)
	d.reacting = true
	sfx("thud", 1.1, 2.0)
	var rt := {"type": "roots", "p": d.position, "grow": 0.0, "squeeze": 0.0, "life": 1.0, "age": 0.0}
	fx.append(rt)
	for i in 10:
		rt["grow"] = (i + 1) / 10.0
		d.set_pose("hurt", {"lean": -6, "crouch": 2})
		await wait(1)
	_light_hit(a, d)
	var spots := []
	for i in 9:
		spots.append(Vector2(rng.randf_range(-12, 12), -rng.randf_range(4, 30 + _tall(d) * 0.5)))
	var bl := _custom(_draw_b9_blooms, Vector2(d.position.x, GROUND), {"k": 0.0, "spots": spots})
	a.set_pose("cast_up")
	sfx("shine", 1.3)
	for i in 14:
		bl["k"] = (i + 1) / 14.0
		rt["squeeze"] = (i + 1) / 14.0
		d.set_pose("hurt", {"lean": -4, "crouch": 2 + i * 0.2})
		await wait(1)
	impact(a, d, true)
	sfx("crit", 1.1)
	shake = 8.0
	for i in 14:
		fx.append({"type": "galepetal", "p": _mid(d) + Vector2(rng.randf_range(-10, 10), rng.randf_range(-14, 14)), "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(40, 110), "ph": rng.randf() * TAU, "col": B9_LEAF[i % 3], "life": 1.0, "age": 0.0})
	_burst(_mid(d), 10, col, B9_LEAF[2], 120.0)
	await _stay_hurt(d, 16, {"lean": -10, "crouch": 5})
	bl["fade"] = 3.0
	vine["fade"] = 3.0
	rt["life"] = 0.0
	await _skid(d, dir * (4.0 if _hefty(d) else 10.0), 10, {"lean": -22, "crouch": 3})
	await _crit_end(a, d)


## A thorned vine whip from p to "q", hanging in a curve that straightens as "k" goes to 1.
func _draw_b9_bramble(L: CanvasItem, e: Dictionary) -> void:
	var a: float = float(e["life"])
	var p: Vector2 = e["p"]
	var q: Vector2 = e["q"]
	var k: float = clampf(float(e["k"]), 0.0, 1.0)
	var sag: float = float(e.get("sag", 8.0))
	var end := p.lerp(q, k)
	var pts := PackedVector2Array()
	for i in 13:
		var t := i / 12.0
		pts.append(p.lerp(end, t) + Vector2(0, sin(t * PI) * sag * (1.0 - k * 0.7)))
	L.draw_polyline(pts, Color(0.22, 0.45, 0.16, a), 2.0)
	L.draw_polyline(pts, Color(0.45, 0.72, 0.3, a), 0.8)
	for i in range(1, 12, 2):
		var v := (pts[i + 1] - pts[i]).normalized()
		var n := Vector2(-v.y, v.x) * (1.0 if i % 4 == 1 else -1.0)
		L.draw_line(pts[i], pts[i] + n * 1.8 - v * 0.6, Color(0.85, 0.8, 0.6, a), 0.8)
	L.draw_circle(end, 1.4, Color(B9_LEAF[2], a))


## Nymph close critical: a bramble whips out of her open hand, high and then low; the third
## time it wraps them round and she pulls it tight.
func anim_bramble_lash(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _b8_step_in(a, d, 28.0, 12)
	var whip := _custom(_draw_b9_bramble, _whip_tip(a), {"q": _mid(d), "k": 0.0})
	for k in 2:
		a.set_pose("windup")
		whip["k"] = 0.0
		await wait(5)
		a.set_pose("slash")
		sfx("whoosh", 1.3 - k * 0.2)
		var tq := _mid(d) + Vector2(0, -6.0 if k == 0 else 8.0)
		for i in 4:
			whip["p"] = _whip_tip(a)
			whip["q"] = tq
			whip["k"] = (i + 1) / 4.0
			await wait(1)
		_light_hit(a, d)
		_burst(tq, 4, B9_LEAF[0], B9_LEAF[2], 80.0)
		await wait(4)
	a.set_pose("crit_ready")
	whip["k"] = 0.0
	await wait(6)
	# the wrap
	a.set_pose("cast_up")
	sfx("whoosh", 0.8, 4.0)
	d.reacting = true
	var rings := []
	for i in 8:
		whip["p"] = _whip_tip(a)
		whip["q"] = _mid(d)
		whip["k"] = minf(1.0, (i + 1) / 4.0)
		if i >= 4:
			rings.append(_custom(_draw_b9_bramble, _mid(d) + Vector2(-8.0, (i - 6) * 5.0), {"q": _mid(d) + Vector2(8.0, (i - 6) * 5.0 + 2.0), "k": 1.0, "sag": 3.0}))
		d.set_pose("hurt", {"lean": -4})
		await wait(1)
	await wait(6)
	a.set_pose("windup", {"lean": -16})
	impact(a, d, true)
	sfx("crit", 1.1)
	shake = 8.0
	_burst(_mid(d), 14, B9_LEAF[2], B9_LEAF[1], 130.0)
	whip["fade"] = 5.0
	for r: Dictionary in rings:
		r["fade"] = 4.0
	await _stay_hurt(d, 14, {"lean": 10, "crouch": 4})
	a.set_pose("ready")
	await wait(4)
	await _crit_end(a, d)


# ---- batch 10: ghosts, ghouls and haunts, shared ----

const B10_SHADE := Color(0.08, 0.06, 0.11)
const B10_RIM := Color(0.36, 0.29, 0.5)
const B10_BONE := Color(0.94, 0.92, 0.89)
const B10_CERO := Color(1.0, 0.16, 0.22)


## draw_colored_polygon(), skipped when the shape has folded flat (a wing mid-beat).
func _b10_poly(L: CanvasItem, pts: PackedVector2Array, c: Color) -> void:
	if not Geometry2D.triangulate_polygon(pts).is_empty():
		L.draw_colored_polygon(pts, c)


## A spirit's or a ghoul's run-up: it leans in and slides there, no footfalls. The giant
## ghoul oozes, slowly, and the ground feels it.
func _b10_glide(a: Fighter, x: float) -> void:
	var big := a.cls == "giantghoul"
	var k := 0
	while absf(x - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, x, 3.5 if big else 6.5)
		a.set_pose("run" if (k / 6) % 2 == 0 else "run2")
		if big and k % 12 == 0:
			shake = 1.5
			sfx("thud", 0.6, -8.0)
		k += 1
		await wait(1)
	a.set_pose("ready")


## A spirit's dodge: the blow goes through it. It thins to mist and drifts aside. The second
## (while holding the first): it comes apart into wisps, which gather again further back.
func _b10_phase_dodge(d: Fighter, away: int) -> void:
	var second := d.dodge_held == 1
	d.reacting = true
	_text_pop("MISS", d.position + Vector2(-8, -48 - _tall(d)))
	sfx("whoosh", 0.7, -4.0)
	var x0 := d.position.x
	if second:
		var top := -24.0 - _tall(d)
		for i in 12:
			fx.append({"type": "spark", "p": d.position + Vector2(rng.randf_range(-8, 8), rng.randf_range(top, -2)),
				"v": Vector2(away * rng.randf_range(20, 70), rng.randf_range(-30, 10)), "col": d.ghost_col,
				"life": 1.0, "age": 0.0})
		for i in 4:
			d.alpha = 1.0 - (i + 1) / 4.0
			await wait(1)
		d.position.x = clampf(x0 + away * (DODGE2_FAR_STEP if dodge_far else DODGE2_STEP), 20.0, W - 20.0)
		d.set_pose("dodge2" if dodge_far else "dodge")  # from a shot or a spell, deeper and farther
		await wait(5)
		for i in 6:
			d.alpha = (i + 1) / 6.0
			await wait(1)
	else:
		d.set_pose("dodge" if dodge_far else "dodge_lt")  # from a shot or a spell, a real step back
		var x1 := clampf(x0 + away * (DODGE1_FAR_STEP if dodge_far else DODGE1_STEP), 20.0, W - 20.0)
		for i in 14:
			var k := (i + 1) / 14.0
			d.alpha = 1.0 - sin(k * PI) * 0.75
			d.position.x = lerpf(x0, x1, smoothstep(0.0, 1.0, k))
			await wait(1)
	d.alpha = 1.0
	var p: Dictionary = d.pose
	await wait(4)
	_hold_dodge(d, p, 2 if second else 1)
	d.reacting = false


## Where a ghoul's mouth is on screen: just under and ahead of the mask's eye.
func _b10_mouth(a: Fighter) -> Vector2:
	var e := a.position + Vector2(a.facing * a._eye.x, a._eye.y) * Fighter.S * a.size
	return e + Vector2(a.facing * 1.4, 3.4) * Fighter.S * a.size


## A ghoul's white mask on screen, its middle at c, facing "dir", s its scale, the jaw open
## by "jaw" (0 to 1).
func _b10_mask(L: CanvasItem, c: Vector2, s: float, dir: float, jaw: float, a: float) -> void:
	var m := PackedVector2Array()
	for v: Vector2 in [Vector2(-1.8, -3.0), Vector2(0.8, -3.6), Vector2(3.0, -2.6), Vector2(3.8, -0.6), Vector2(3.6, 0.9), Vector2(-1.6, 0.9), Vector2(-2.4, -1.0)]:
		m.append(c + Vector2(v.x * dir, v.y) * s)
	var j := PackedVector2Array()
	var jo := jaw * 2.4
	for v: Vector2 in [Vector2(-1.4, 1.0 + jo * 0.3), Vector2(3.4, 1.0 + jo), Vector2(2.8, 2.8 + jo), Vector2(0.2, 3.0 + jo * 0.6), Vector2(-1.2, 2.0)]:
		j.append(c + Vector2(v.x * dir, v.y) * s)
	if jaw > 0.05:
		_b10_poly(L, PackedVector2Array([m[5], m[4], j[1], j[0]]), Color(0.35, 0.02, 0.06, a))
	_b10_poly(L, j, Color(B10_BONE, a))
	_b10_poly(L, m, Color(B10_BONE, a))
	_b10_poly(L, PackedVector2Array([c + Vector2(1.3 * dir, -1.7) * s, c + Vector2(3.2 * dir, -1.5) * s, c + Vector2(2.8 * dir, -0.4) * s, c + Vector2(1.6 * dir, -0.6) * s]), Color(0.05, 0.03, 0.08, a))
	L.draw_circle(c + Vector2(2.3 * dir, -1.0) * s, 0.4 * s, Color(1.0, 0.82, 0.25, a))
	L.draw_line(c + Vector2(0.2 * dir, -3.3) * s, c + Vector2(0.9 * dir, -0.2) * s, Color(0.65, 0.08, 0.15, a), 0.6 * s)


## A ghoul the size of the plain one (s about 1.35 on screen), facing "dir", at p on the
## ground: a lump of shadow with its mask, the jaw open by "jaw".
func _draw_b10_minighoul(L: CanvasItem, e: Dictionary) -> void:
	var a: float = e["life"]
	var p: Vector2 = e["p"]
	var s: float = e["s"]
	var dir: float = e["dir"]
	var w := sin(float(e["age"]) * 9.0 + float(e.get("ph", 0.0)))
	var pts := PackedVector2Array()
	for v: Vector2 in [Vector2(6.5, 0.0), Vector2(6.6, 4.0), Vector2(5.0, 9.0), Vector2(1.5, 12.5), Vector2(-3.0, 12.0), Vector2(-6.0, 8.0), Vector2(-7.5, 3.0), Vector2(-10.0, 0.5 + w * 0.6), Vector2(-5.0, 0.0)]:
		pts.append(p + Vector2((v.x + (v.y * 0.25 * float(e.get("lean", 0.0)))) * dir, -v.y) * s)
	_b10_poly(L, pts, Color(B10_SHADE, a))
	var outl := pts.duplicate()
	outl.append(pts[0])
	L.draw_polyline(outl, Color(B10_RIM, a), 1.0)
	_b10_mask(L, p + Vector2((3.4 + 2.2 * float(e.get("lean", 0.0))) * dir, -8.6) * s, s * 0.9, dir, float(e["jaw"]), a)


## A beam from p to q, "w" wide: a glow of "col" round a "core".
func _draw_b10_beam(L: CanvasItem, e: Dictionary) -> void:
	var a: float = e["life"]
	var p: Vector2 = e["p"]
	var q: Vector2 = e["q"]
	var w: float = e["w"]
	var c: Color = e["col"]
	var core: Color = e["core"]
	var fl := 1.0 + sin(float(e["age"]) * 40.0) * 0.12
	L.draw_line(p, q, Color(c, 0.3 * a), w * 2.4 * fl)
	L.draw_line(p, q, Color(c, 0.9 * a), w * 1.4 * fl)
	L.draw_line(p, q, Color(core, a), w * 0.6)
	L.draw_circle(p, w * 1.3 * fl, Color(c, 0.85 * a))
	L.draw_circle(p, w * 0.6, Color(core, a))
	L.draw_circle(q, w * 1.0 * fl, Color(c, 0.6 * a))


## A ball of energy gathering at p, "r" across, crackling.
func _draw_b10_charge(L: CanvasItem, e: Dictionary) -> void:
	var a: float = e["life"]
	var p: Vector2 = e["p"]
	var r: float = e["r"]
	var c: Color = e["col"]
	var core: Color = e["core"]
	var g: float = e["age"]
	L.draw_circle(p, r * 1.8, Color(c, 0.22 * a))
	L.draw_circle(p, r, Color(c, 0.9 * a))
	L.draw_circle(p, r * 0.5, Color(core, a))
	for i in 6:
		var d := Vector2.from_angle(g * 9.0 + i * 1.7)
		var far := r + 3.0 + absf(sin(g * 31.0 + i * 2.3)) * 6.0
		L.draw_line(p + d * far, p + d * (far + 2.0), Color(c, 0.8 * a), 1.0)


## A ghoul's cero: the jaw wide, a ball of red light gathers in front of the mouth, then
## goes off as a beam through the foe. "big" for the poderio's: bigger, with a black core.
func _b10_cero(a: Fighter, d: Fighter, big: bool) -> void:
	var dir := a.facing
	var core := Color(0.08, 0.0, 0.04) if big else Color(1.0, 0.9, 0.92)
	var r_max := 7.0 if big else 4.6
	a.set_pose("crit_ready", {"jaw": 1.0})
	var ch := _custom(_draw_b10_charge, _b10_mouth(a), {"r": 0.0, "col": B10_CERO, "core": core})
	sfx("charge", 0.6 if big else 0.8)
	sfx("dark", 0.7, -2.0)
	for i in 26:
		ch["r"] = r_max * (i + 1) / 26.0
		ch["p"] = _b10_mouth(a) + Vector2(dir * ch["r"] * 0.8, 0)
		if i % 4 == 0:
			_embers(ch["p"], 1, r_max, B10_CERO)
		await wait(1)
	var from: Vector2 = ch["p"]
	ch["life"] = 0.0
	var tp := _mid(d)
	var end := from + (tp - from).normalized() * (from.distance_to(tp) + 40.0)
	var beam := _custom(_draw_b10_beam, from, {"q": from, "w": r_max * 0.8, "col": B10_CERO, "core": core})
	sfx("boom", 1.4 if big else 1.7)
	flash = 0.4
	a.set_pose("thrust", {"jaw": 1.0})
	for i in 5:
		beam["q"] = from.lerp(end, (i + 1) / 5.0)
		await wait(1)
	impact(a, d, true)
	shake = 11.0 if big else 7.0
	_burst(tp, 16, B10_CERO, Color(1, 0.8, 0.8), 150.0)
	_skid(d, dir * (6.0 if _hefty(d) else (20.0 if big else 14.0)), 16, {"lean": -24})
	for i in 16:
		beam["w"] = r_max * 0.8 * (1.0 - (i + 1) / 16.0)
		if i % 4 == 0:
			_embers(tp, 2, 6.0, B10_CERO)
		await wait(1)
	beam["life"] = 0.0
	a.set_pose("ready")
	await wait(6)


## A thrown or conjured bolt at p, flying along "hd": "kind" is "plate", "book", "candle"
## (the poltergeist's), "star" (a genie's wish), "blackfire" or "skull".
func _draw_b10_bolt(L: CanvasItem, e: Dictionary) -> void:
	var a: float = e["life"]
	var p: Vector2 = e["p"]
	var g: float = e["age"]
	var hd: Vector2 = e["hd"]
	var c: Color = e["col"]
	var spin := g * 18.0
	match String(e["kind"]):
		"plate":
			var u := Vector2.from_angle(spin) * 4.0
			var n := Vector2(-u.y, u.x).normalized() * 1.4
			_b10_poly(L, PackedVector2Array([p - u, p - u * 0.7 + n, p + u * 0.7 + n, p + u, p + u * 0.7 - n, p - u * 0.7 - n]), Color(0.94, 0.92, 0.88, a))
			L.draw_line(p - u * 0.8, p + u * 0.8, Color(0.23, 0.42, 0.7, a), 0.8)
		"book":
			var flap := sin(g * 30.0) * 2.0
			var u := Vector2.from_angle(spin * 0.5)
			var n := Vector2(-u.y, u.x)
			_b10_poly(L, PackedVector2Array([p - u * 3.4 - n * flap, p, p + u * 3.4 - n * flap, p + u * 3.4 + n * (3.0 - flap), p + n * 3.0, p - u * 3.4 + n * (3.0 - flap)]), Color(0.54, 0.16, 0.16, a))
			L.draw_line(p, p + n * 3.0, Color(0.94, 0.9, 0.8, a), 0.8)
		"candle":
			var u := Vector2.from_angle(spin * 0.7 - PI * 0.5)
			L.draw_line(p - u * 3.0, p + u * 1.0, Color(0.85, 0.7, 0.3, a), 1.4)
			L.draw_line(p + u * 1.0, p + u * 4.0, Color(0.91, 0.85, 0.63, a), 1.8)
			L.draw_circle(p + u * 5.0, 1.2, Color(1.0, 0.8, 0.25, a))
		"star":
			for i in 4:
				L.draw_circle(p - hd * i * 3.0, 3.0 - i * 0.6, Color(c, 0.3 * a))
			var pts := PackedVector2Array()
			for i in 8:
				pts.append(p + Vector2.from_angle(spin * 0.4 + i * TAU / 8.0) * (5.0 if i % 2 == 0 else 1.8))
			_b10_poly(L, pts, Color(c, 0.9 * a))
			L.draw_circle(p, 1.4, Color(1, 1, 1, a))
		"blackfire":
			for i in 4:
				L.draw_circle(p - hd * i * 3.0 + Vector2(0, -i * 0.8), 4.0 - i * 0.7, Color(c, 0.35 * a))
			var pts := PackedVector2Array()
			for i in 7:
				var ang := -PI * 0.5 + (i - 3) * 0.5
				pts.append(p + Vector2.from_angle(ang) * (4.0 + (2.6 if i % 2 == 0 else 0.0) + sin(g * 30.0 + i) * 0.8) + Vector2(0, 2.0))
			pts.append(p + Vector2(3.4, 2.6))
			pts.append(p + Vector2(-3.4, 2.6))
			_b10_poly(L, pts, Color(0.06, 0.02, 0.1, a))
			var rimp := pts.duplicate()
			rimp.append(pts[0])
			L.draw_polyline(rimp, Color(c, a), 0.8)
		"skull":
			for i in 5:
				L.draw_circle(p - hd * (i + 1) * 2.6 + Vector2(0, sin(g * 20.0 + i) * 0.8), 3.2 - i * 0.5, Color(c, 0.4 * a * (1.0 - i / 5.0)))
			var fw := 1.0 if hd.x >= 0.0 else -1.0
			L.draw_circle(p, 3.0, Color(B10_BONE, a))
			_b10_poly(L, PackedVector2Array([p + Vector2(-0.6 * fw, 1.6), p + Vector2(2.8 * fw, 1.4), p + Vector2(2.4 * fw, 3.6), p + Vector2(0.0, 3.6)]), Color(B10_BONE, a))
			L.draw_circle(p + Vector2(1.4 * fw, -0.4), 0.9, Color(0.05, 0.03, 0.08, a))
			L.draw_circle(p + Vector2(1.4 * fw, -0.4), 0.45, Color(c, a))
			L.draw_line(p + Vector2(0.4 * fw, 2.6), p + Vector2(2.4 * fw, 2.5), Color(0.4, 0.38, 0.3, a), 0.5)


## Sends a batch 10 bolt from "from" to tp over "frames", and bursts it there.
func _b10_bolt(from: Vector2, tp: Vector2, kind: String, col: Color, frames: int, arc := 0.0) -> void:
	var e := _custom(_draw_b10_bolt, from, {"kind": kind, "col": col, "hd": (tp - from).normalized()})
	for i in frames:
		var k := (i + 1.0) / frames
		e["p"] = from.lerp(tp, k) + Vector2(0, -sin(k * PI) * arc)
		if kind == "blackfire" and i % 2 == 0:
			_embers(e["p"], 1, 2.0, Color(0.25, 0.1, 0.4))
		await wait(1)
	e["life"] = 0.0
	match kind:
		"plate", "book", "candle":
			sfx("click", 0.7)
			_burst(tp, 10, Color(0.94, 0.92, 0.88), col, 120.0)
		"blackfire":
			sfx("dark", 1.1)
			_burst(tp, 10, Color(0.1, 0.04, 0.16), col, 110.0)
			_embers(tp, 4, 6.0, Color(0.3, 0.1, 0.5))
		_:
			_burst(tp, 12, col, Color.WHITE, 110.0)


## A batch 10 caster's turn: its own spell for a plain hit or a miss, its critical for a crit
## (the charge-up has already played).
func _b10_cast(a: Fighter, d: Fighter, outcome: String) -> void:
	if outcome == "crit":
		await _ranged_crit(a, d)
		return
	var col: Color = a.pal["glow"]
	var dir := a.facing
	a.set_pose("cast")
	sfx("cast")
	a.glint = 0.8
	if a.cls != "poltergeist":
		fx.append({"type": "circle", "p": a.position, "col": col, "life": 1.0, "age": 0.0})
	await wait(14)
	a.set_pose("cast_up")
	await wait(1)
	var tp := _mid(d)
	if outcome == "miss":
		_dodge(d, _away(a, d))
	match a.cls:
		"poltergeist":
			sfx("throw", 1.2)
			var kind: String = ["plate", "book", "candle"][rng.randi_range(0, 2)]
			await _b10_bolt(a.position + Vector2(dir * 4, -24), tp, kind, col, 14, 10.0)
		"genie":
			sfx("shine", 1.4)
			await _b10_bolt(_whip_tip(a), tp, "star", col, 14)
		"ghoullorde":
			sfx("fire", 0.7)
			await _b10_bolt(_whip_tip(a), tp, "blackfire", col, 16)
		_:
			sfx("dark", 1.3)
			await _b10_bolt(_whip_tip(a), tp, "skull", col, 16, 6.0)
	if outcome != "miss":
		impact(a, d, false)
	await wait(14)
	a.set_pose("ready")
	await wait(4)


## A ghoul's bite: it rears back with the jaw wide, then snaps forward onto the foe.
func _b10_bite(a: Fighter, d: Fighter, outcome: String) -> void:
	var rising := a.stance == "low"
	var windup: int = {"neutral": 7, "dodged": 5, "high": 3}.get(a.stance, 7)
	a.set_pose("lowwind" if rising else "windup")
	sfx("dark", 1.6, -8.0)
	if outcome == "miss":
		_dodge(d, _away(a, d))
	await wait(windup)
	a.set_pose("slash_up" if rising else "slash", {"jaw": 0.8})
	await wait(2)
	a.set_pose("slash_up" if rising else "slash", {"jaw": 0.0})
	sfx("swing", 1.4)
	if outcome != "miss":
		_bite_fx(d)
		impact(a, d, false)
	a.stance = "high" if rising else "low"
	await wait(14)


## The giant ghoul's blow: a great tendril up, and down on the foe like a falling tree.
func _b10_maul(a: Fighter, d: Fighter, outcome: String) -> void:
	a.set_pose("windup")
	if outcome == "miss":
		_dodge(d, _away(a, d))
	await wait(10)
	a.set_pose("slash")
	sfx("swing", 0.7)
	await wait(2)
	shake = 4.0
	_dust(d.position)
	if outcome != "miss":
		impact(a, d, false)
	else:
		sfx("thud", 0.7)
	a.stance = "low"
	await wait(16)


# ---- the ghost ----

## Ghost far critical: the chains rattle and he rises; then he flies straight at the foe and
## through them, and they go white with the cold of it. He turns on the far side.
func anim_passing_through(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready", {"lash": 0.0})
	sfx("click", 0.6)
	for i in 24:
		a.position.y = GROUND - (i + 1) * 0.35
		a.set_pose("crit_ready", {"lash": 0.0, "arm": -70.0 + sin(i * 1.4) * 8.0})
		if i % 4 == 0:
			sfx("click", 0.5 + i * 0.02, -4.0)
		await wait(1)
	sfx("whoosh", 0.6)
	sfx("dark", 0.8)
	a.trail = true
	a.alpha = 0.7
	var x0 := a.position.x
	var x1 := _far_side(d, dir, 30.0 + d.front_pad)
	var through := false
	var n := 20
	for i in n:
		var k := (i + 1.0) / n
		a.position = Vector2(lerpf(x0, x1, k * k * (3.0 - 2.0 * k)), GROUND - 8.4 + sin(k * PI) * 2.0)
		a.set_pose("run", {"lean": 30})
		if not through and (a.position.x - d.position.x) * dir >= 0.0:
			through = true
			impact(a, d, true)
			flash = 0.5
			shake = 8.0
			d.flash = 1.0
			_burst(_mid(d), 16, Color(0.7, 0.95, 1.0), Color.WHITE, 120.0)
			sfx("ward", 0.6)
		if through:
			d.reacting = true
			d.set_pose("hurt", {"lean": 14, "crouch": 2})
		await wait(1)
	a.trail = false
	a.alpha = 1.0
	if not through:
		impact(a, d, true)
	a.facing = -dir
	a.set_pose("crit_ready")
	for i in 8:
		a.position.y = lerpf(a.position.y, GROUND, 0.35)
		await wait(1)
	a.position.y = GROUND
	await _stay_hurt(d, 14, {"lean": 10, "crouch": 3})
	await _crit_end(a, d)


## Ghost close critical: he whirls the chain over his head, the padlock singing round, and
## brings it down on the foe's crown.
func anim_dead_weight(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _b8_step_in(a, d, 26.0, 10, "run")
	a.set_pose("crit_ready", {"lash": 1.0, "wang": -90.0, "wlen": 24.0})
	for i in 30:
		a.set_pose("crit_ready", {"lash": 1.0, "wang": -90.0 + (i + 1) * 36.0, "wlen": 22.0 + i * 0.2})
		if i % 10 == 0:
			sfx("whoosh", 1.0 + i * 0.02)
		await wait(1)
	# (aim points are in figure space, under the float he is drawn at)
	var crown := Vector2((d.position.x - a.position.x) * dir, d.position.y - 34.0 - _tall(d) - a.position.y) / (Fighter.S * a.size) + Vector2(0, 5.0)
	var aim := _aim_pt(a, d) + Vector2(0, 5.0)
	a.set_pose("windup", {"lash": 1.0, "wang": -100.0, "wlen": 28.0})
	await wait(4)
	for i in 4:
		a.set_pose("slash", {"aim": crown.lerp(aim, (i + 1) / 4.0), "lash": 1.0})
		await wait(1)
	a.set_pose("slash", {"aim": aim, "lash": 1.0, "crack": true})
	impact(a, d, true)
	sfx("thud", 0.8)
	shake = 10.0
	_sparks(_whip_tip(a), dir, 8)
	await _stay_hurt(d, 18, {"crouch": 8, "lean": -10})
	a.set_pose("ready", {"lash": 0.6})
	await wait(6)
	await _crit_end(a, d)


# ---- the poltergeist ----

## A tall wardrobe, its feet at p, tipped by "rot"; the doors swing open by "open".
func _draw_b10_wardrobe(L: CanvasItem, e: Dictionary) -> void:
	var a: float = e["life"]
	var p: Vector2 = e["p"]
	var rot: float = e["rot"]
	var op: float = e["open"]
	var wd := 13.0
	var ht := 38.0
	var T := func(x: float, y: float) -> Vector2: return p + Vector2(x, -y).rotated(rot)
	var wood := Color(0.48, 0.3, 0.17, a)
	var dark := Color(0.3, 0.18, 0.1, a)
	_b10_poly(L, PackedVector2Array([T.call(-wd, 0), T.call(wd, 0), T.call(wd, ht), T.call(-wd, ht)]), wood)
	_b10_poly(L, PackedVector2Array([T.call(-wd - 1.4, ht), T.call(wd + 1.4, ht), T.call(wd + 1.0, ht + 2.4), T.call(-wd - 1.0, ht + 2.4)]), dark)
	for x in [-wd + 1.0, wd - 2.0]:
		L.draw_line(T.call(x, 0), T.call(x + 1.0, -1.6), dark, 1.6)
	# the doors: as they swing out they narrow, and the dark inside shows
	var dw := wd * (1.0 - op * 0.75)
	_b10_poly(L, PackedVector2Array([T.call(-wd + 1.0, 2.0), T.call(wd - 1.0, 2.0), T.call(wd - 1.0, ht - 2.0), T.call(-wd + 1.0, ht - 2.0)]), Color(0.08, 0.05, 0.04, a))
	for sgn in [-1.0, 1.0]:
		var hinge: float = sgn * (wd - 1.0)
		var edge: float = hinge - sgn * dw
		_b10_poly(L, PackedVector2Array([T.call(hinge, 2.0), T.call(edge, 2.0 - op * 1.5), T.call(edge, ht - 2.0 + op * 1.5), T.call(hinge, ht - 2.0)]), Color(0.56, 0.36, 0.2, a))
		L.draw_circle(T.call(edge + sgn * 1.2, ht * 0.5), 0.8, Color(0.85, 0.7, 0.3, a))
	L.draw_line(T.call(-wd, 0), T.call(-wd, ht), dark, 0.8)
	L.draw_line(T.call(wd, 0), T.call(wd, ht), dark, 0.8)


## Poltergeist far critical: everything it holds drops; a whole wardrobe rises behind it,
## doors banging, and flies over to come down on the foe.
func anim_flying_furniture(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	a.set_pose("crit_ready", {"bare": true})
	var p0 := Vector2(a.position.x - dir * 22.0, GROUND)
	var wr := _custom(_draw_b10_wardrobe, p0, {"rot": 0.0, "open": 0.0})
	sfx("thud", 0.6)
	for i in 22:
		var k := (i + 1) / 22.0
		wr["p"] = p0 + Vector2(0, -k * 36.0)
		wr["rot"] = sin(i * 0.9) * 0.12 * (1.0 - k * 0.5)
		wr["open"] = absf(sin(i * 0.5)) * 0.8
		if i % 6 == 0:
			sfx("click", 0.6 + k * 0.3)
			shake = 1.5
		await wait(1)
	a.set_pose("cast_up", {"bare": true})
	sfx("throw", 0.7)
	var from: Vector2 = wr["p"]
	var land := Vector2(d.position.x, GROUND - 6.0 - _tall(d) * 0.5)
	for i in 16:
		var k := (i + 1) / 16.0
		wr["p"] = from.lerp(land, k * k) + Vector2(0, -sin(k * PI) * 30.0)
		wr["rot"] = dir * k * 0.5
		wr["open"] = 0.3 + k * 0.6
		await wait(1)
	impact(a, d, true)
	sfx("boom", 1.0)
	shake = 12.0
	flash = 0.3
	wr["fade"] = 6.0
	_burst(land, 18, Color(0.48, 0.3, 0.17), Color(0.85, 0.7, 0.3), 150.0)
	_dust(d.position)
	_dust(d.position + Vector2(10, 0))
	await _stay_hurt(d, 18, {"crouch": 8, "lean": -12})
	a.set_pose("ready")
	await _crit_end(a, d)


## A ring of knives and forks round p, "r" across and turned by "spin", all pointing in.
func _draw_b10_cutlery(L: CanvasItem, e: Dictionary) -> void:
	var a: float = e["life"]
	var p: Vector2 = e["p"]
	var r: float = e["r"]
	var spin: float = e["spin"]
	var steel := Color(0.85, 0.88, 0.92, a)
	for i in 8:
		var ang := spin + i * TAU / 8.0
		var c := p + Vector2(cos(ang) * r, sin(ang) * r * 0.55)
		var inward := (p - c).normalized()
		if inward == Vector2.ZERO:
			inward = Vector2.DOWN
		var n := Vector2(-inward.y, inward.x)
		L.draw_line(c - inward * 4.5, c, Color(0.55, 0.4, 0.25, a), 2.0)
		if i % 2 == 0:
			_b10_poly(L, PackedVector2Array([c + n * 1.4, c + inward * 8.0, c - n * 0.8]), steel)
		else:
			L.draw_line(c, c + inward * 3.0, steel, 1.6)
			for t in 3:
				L.draw_line(c + inward * 3.0 + n * (t - 1) * 1.2, c + inward * 7.0 + n * (t - 1) * 1.2, steel, 0.9)


## Poltergeist close critical: every knife and fork in the house comes up round the foe,
## whirls round them faster and faster, and then they all come in at once.
func anim_cutlery_storm(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	a.set_pose("crit_ready")
	var c := _mid(d)
	var ring := _custom(_draw_b10_cutlery, c, {"r": 30.0, "spin": 0.0})
	ring["life"] = 0.0
	sfx("click", 1.4)
	for i in 12:
		ring["life"] = (i + 1) / 12.0
		ring["r"] = 30.0 - i * 0.5
		ring["spin"] += 0.08
		if i % 3 == 0:
			sfx("knife", 1.6, -6.0)
		await wait(1)
	a.set_pose("cast", {"lean": -12})
	d.reacting = true
	for i in 20:
		ring["spin"] += 0.1 + i * 0.012
		ring["r"] = 24.0 - i * 0.3
		if i == 8 or i == 16:
			_light_hit(a, d)
			d.set_pose("hurt", {"lean": -8})
		if i % 4 == 0:
			sfx("whoosh", 1.4 + i * 0.02, -6.0)
		await wait(1)
	a.set_pose("cast_up")
	sfx("knife", 1.0)
	for i in 4:
		ring["r"] = 18.0 * (1.0 - (i + 1) / 4.0)
		await wait(1)
	ring["life"] = 0.0
	impact(a, d, true)
	shake = 9.0
	_burst(c, 18, Color(0.85, 0.88, 0.92), Color(1.0, 0.4, 0.4), 140.0)
	await _skid(d, dir * (4.0 if _hefty(d) else 10.0), 14, {"lean": -22, "crouch": 3})
	a.set_pose("ready")
	await wait(6)
	await _crit_end(a, d)


# ---- the genie ----

## A giant fist of blue smoke punching down, its knuckles at p, "s" its scale; a smoky arm
## trails up from it.
func _draw_b10_fist(L: CanvasItem, e: Dictionary) -> void:
	var a: float = e["life"]
	var p: Vector2 = e["p"]
	var s: float = e["s"]
	var dir: float = e["dir"]
	var g: float = e["age"]
	var skin: Color = e["col"]
	var smoke := Color(0.55, 0.72, 1.0, 0.5 * a)
	# the arm, rising out of sight in curls of smoke
	for i in 6:
		var q := p + Vector2(-dir * (i * 2.0 + sin(g * 6.0 + i) * 1.5), -16.0 - i * 9.0) * s
		L.draw_circle(q, (7.0 - i * 0.4) * s, smoke)
	_b10_poly(L, PackedVector2Array([p + Vector2(-6.5, -10) * s, p + Vector2(6.5, -10) * s, p + Vector2(5.5 - dir * 4.0, -40) * s, p + Vector2(-5.5 - dir * 4.0, -40) * s]), Color(skin, 0.75 * a))
	# the gold cuff
	_b10_poly(L, PackedVector2Array([p + Vector2(-7.5, -11) * s, p + Vector2(7.5, -11) * s, p + Vector2(7.2, -15) * s, p + Vector2(-7.2, -15) * s]), Color(0.94, 0.78, 0.3, a))
	# the fist: four knuckles to the ground, the thumb across the front
	_b10_poly(L, PackedVector2Array([p + Vector2(-8, -11) * s, p + Vector2(8, -11) * s, p + Vector2(8.5, -2) * s, p + Vector2(-8.5, -2) * s]), Color(skin, a))
	for i in 4:
		L.draw_circle(p + Vector2(-6.0 + i * 4.0, -2.0) * s, 2.4 * s, Color(skin, a))
		L.draw_line(p + Vector2(-4.0 + i * 4.0, -9.0) * s, p + Vector2(-4.0 + i * 4.0, -2.5) * s, Color(skin.darkened(0.35), a), 0.8)
	_b10_poly(L, PackedVector2Array([p + Vector2(dir * 8.0, -9) * s, p + Vector2(dir * 10.5, -6) * s, p + Vector2(dir * 3.0, -4.5) * s, p + Vector2(dir * 2.0, -7) * s]), Color(skin.lightened(0.1), a))


## Genie far critical: the smoke of him climbs, and high over the foe it makes a fist the
## size of a house, which comes down.
func anim_mighty_fist(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var skin: Color = a.pal["skin"]
	a.set_pose("crit_ready")
	sfx("wind", 0.7)
	var top := Vector2(d.position.x, GROUND - 66.0 - _tall(d))
	for i in 10:
		if i % 2 == 0:
			fx.append({"type": "puff", "p": a.position + Vector2(-dir * 4 + rng.randf_range(-4, 4), -10.0 - i * 4.0),
				"v": Vector2(rng.randf_range(-6, 6), -rng.randf_range(20, 40)), "r": 2.0, "life": 0.7, "age": 0.0})
		await wait(1)
	var fist := _custom(_draw_b10_fist, top, {"s": 1.6, "dir": float(dir), "col": skin})
	fist["life"] = 0.0
	sfx("dark", 0.6)
	for i in 16:
		fist["life"] = (i + 1) / 16.0
		fist["p"] = top + Vector2(0, -sin(i * 0.4) * 2.0)
		await wait(1)
	a.set_pose("windup")
	for i in 8:
		fist["p"] = top + Vector2(0, -i * 1.2)
		await wait(1)
	a.set_pose("slash", {"lean": 30})
	var from: Vector2 = fist["p"]
	var land := Vector2(d.position.x, GROUND - 22.0 - _tall(d) * 1.2)
	sfx("whoosh", 0.6)
	for i in 6:
		fist["p"] = from.lerp(land, ((i + 1) / 6.0) * ((i + 1) / 6.0))
		await wait(1)
	impact(a, d, true)
	sfx("boom", 0.8)
	shake = 14.0
	flash = 0.35
	for k in 4:
		_dust(d.position + Vector2((k - 1.5) * 10.0, 0))
	_ring_fx(Vector2(d.position.x, GROUND - 2.0), 10.0)
	await _stay_hurt(d, 10, {"crouch": 9, "lean": 6})
	fist["fade"] = 3.0
	for i in 6:
		fx.append({"type": "puff", "p": land + Vector2(rng.randf_range(-16, 16), rng.randf_range(-20, 0)),
			"v": Vector2(rng.randf_range(-20, 20), -rng.randf_range(10, 30)), "r": 3.0, "life": 0.5, "age": 0.0})
	await _stay_hurt(d, 8, {"crouch": 8, "lean": 4})
	a.set_pose("ready")
	await _crit_end(a, d)


## A whirlwind of blue smoke on the ground at p, "k" (0 to 1) how tall it has grown.
func _draw_b10_cyclone(L: CanvasItem, e: Dictionary) -> void:
	var a: float = e["life"]
	var p: Vector2 = e["p"]
	var k: float = e["k"]
	var g: float = e["age"]
	var c: Color = e["col"]
	var ht := 54.0 * k
	for i in 9:
		var f := i / 8.0
		var y := p.y - f * ht
		var r := 4.0 + f * f * 18.0
		var x := p.x + sin(g * 5.0 + f * 4.0) * f * 4.0
		L.draw_arc(Vector2(x, y), r, 0.0, TAU, 18, Color(c, 0.5 * a), 2.6)
		var ang := g * 16.0 + i * 1.1
		L.draw_line(Vector2(x + cos(ang) * r, y + sin(ang) * r * 0.3), Vector2(x + cos(ang + 0.8) * r, y + sin(ang + 0.8) * r * 0.3), Color(1, 1, 1, 0.7 * a), 1.0)


## Genie close critical: he spins himself into a whirlwind of smoke, takes the foe up in it
## and around, and throws them down; then he pulls himself back together beside them.
func anim_smoke_cyclone(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var col: Color = a.pal["smoke2"]
	a.set_pose("crit_ready")
	sfx("wind", 1.0)
	var cy := _custom(_draw_b10_cyclone, Vector2(a.position.x, GROUND), {"k": 0.2, "col": col})
	for i in 10:
		cy["k"] = 0.2 + (i + 1) * 0.06
		a.alpha = 1.0 - (i + 1) / 10.0
		await wait(1)
	var x0 := a.position.x
	var x1 := d.position.x
	sfx("wind", 0.8)
	for i in 12:
		cy["p"] = Vector2(lerpf(x0, x1, (i + 1) / 12.0), GROUND)
		cy["k"] = minf(1.0, float(cy["k"]) + 0.03)
		if i % 4 == 0:
			_dust(cy["p"])
		await wait(1)
	a.position.x = clampf(x1 - dir * _reach(a, d), 16.0, W - 16.0)
	d.reacting = true
	var lift := 0.0 if _hefty(d) else 18.0
	for i in 22:
		var k := (i + 1) / 22.0
		d.position.y = GROUND - sin(minf(1.0, k * 1.4) * PI * 0.5) * lift
		d.set_pose("hurt", {"lean": -14 + sin(i * 0.9) * 14.0})
		if i == 6 or i == 14:
			_light_hit(a, d)
		await wait(1)
	impact(a, d, true)
	sfx("thud", 0.8)
	shake = 10.0
	cy["fade"] = 3.0
	for i in 5:
		d.position.y = lerpf(d.position.y, GROUND, 0.5)
		await wait(1)
	d.position.y = GROUND
	_dust(d.position)
	for i in 8:
		a.alpha = (i + 1) / 8.0
		a.set_pose("ready")
		await wait(1)
	await _stay_hurt(d, 10, {"crouch": 7, "lean": -16})
	await _crit_end(a, d)


# ---- the ghoul ----

## Ghoul far critical: the jaw drops open, red light gathers in the mouth, and it lets go a
## beam straight through the foe.
func anim_cero(a: Fighter, d: Fighter) -> void:
	await _crit_charge(a)
	a.set_pose("windup")
	sfx("roar", 1.6, -4.0)
	await wait(10)
	await _b10_cero(a, d, false)
	await _crit_end(a, d)


## Jaws of shadow round p, "s" their scale, open by "open" (0 to 1), facing "dir": a black
## upper and lower jaw ringed with white teeth, the ghoul's mask on top.
func _draw_b10_maw(L: CanvasItem, e: Dictionary) -> void:
	var a: float = e["life"]
	var p: Vector2 = e["p"]
	var s: float = e["s"]
	var op: float = e["open"]
	var dir: float = e["dir"]
	var gap := op * 14.0 * s
	for half in 2:
		var sg := -1.0 if half == 0 else 1.0
		var base := p + Vector2(0, sg * gap * 0.5)
		var pts := PackedVector2Array()
		for i in 9:
			var t := i / 8.0
			pts.append(base + Vector2((t - 0.5) * 30.0 * s, sg * sin(t * PI) * 10.0 * s))
		pts.append(base + Vector2(-dir * 18.0 * s, sg * 4.0 * s))
		_b10_poly(L, pts, Color(B10_SHADE, a))
		var outl := pts.duplicate()
		outl.append(pts[0])
		L.draw_polyline(outl, Color(B10_RIM, a), 1.0)
		for i in 7:
			var x := (i - 3) * 3.8 * s
			_b10_poly(L, PackedVector2Array([base + Vector2(x - 1.4 * s, 0), base + Vector2(x + 1.4 * s, 0), base + Vector2(x, -sg * 4.0 * s)]), Color(B10_BONE, a))
	# the ghoul's own mask, riding the top of the upper jaw
	_b10_mask(L, p + Vector2(dir * 4.0 * s, -gap * 0.5 - 9.0 * s), 1.3 * s, dir, 0.0, a)


## Ghoul close critical: it springs onto the foe and opens far wider than it is, a mouth of
## shadow round them, and shuts.
func anim_devour(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _b8_step_in(a, d, 20.0, 8, "run")
	a.set_pose("lowwind", {"jaw": 1.0})
	await wait(6)
	sfx("whoosh", 1.2)
	var x0 := a.position.x
	var xm := d.position.x - dir * 6.0
	a.set_pose("jump", {"jaw": 1.0})
	for i in 8:
		var k := (i + 1) / 8.0
		a.position = Vector2(lerpf(x0, xm, k), GROUND - sin(k * PI * 0.5) * (16.0 + _tall(d)))
		await wait(1)
	var c := _mid(d)
	var maw := _custom(_draw_b10_maw, c, {"s": 1.4 + _tall(d) * 0.03, "open": 0.0, "dir": float(dir)})
	sfx("dark", 0.7)
	sfx("roar", 1.3, -4.0)
	a.alpha = 0.0
	d.reacting = true
	for i in 10:
		maw["open"] = (i + 1) / 10.0
		await wait(1)
	await wait(10)
	for i in 3:
		maw["open"] = 1.0 - (i + 1) / 3.0
		await wait(1)
	impact(a, d, true)
	sfx("crit")
	shake = 10.0
	_bite_fx(d)
	_burst(c, 16, Color(0.85, 0.1, 0.15), B10_BONE, 140.0)
	await _stay_hurt(d, 8, {"lean": -18, "crouch": 4})
	maw["fade"] = 4.0
	a.position = Vector2(clampf(d.position.x - dir * _reach(a, d), 16.0, W - 16.0), GROUND)
	a.set_pose("ready")
	for i in 6:
		a.alpha = (i + 1) / 6.0
		await wait(1)
	await _stay_hurt(d, 8, {"lean": -14, "crouch": 3})
	await _crit_end(a, d)


# ---- the giant ghoul ----

## Giant ghoul far critical: it comes apart into the ghouls it is made of, and they all go
## for the foe at once, biting; then they pile back together into the giant, over there.
func anim_legion(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready")
	sfx("roar", 0.7)
	shake = 3.0
	await wait(8)
	var minis: Array = []
	var spots := [Vector2(-18, 0), Vector2(-6, -26), Vector2(8, -40), Vector2(14, -14), Vector2(-14, -48)]
	for i in spots.size():
		var sp: Vector2 = spots[i]
		minis.append(_custom(_draw_b10_minighoul, a.position + Vector2(sp.x * dir, sp.y), {"s": 1.25, "dir": float(dir), "jaw": 0.6, "lean": 0.4, "ph": i * 1.3}))
	sfx("dark", 0.9)
	sfx("purge", 0.6, -4.0)
	for i in 8:
		a.alpha = 1.0 - (i + 1) / 8.0
		await wait(1)
	# down to the ground, then the rush
	var starts: Array = []
	for m in minis:
		starts.append(m["p"])
	var reform := clampf(d.position.x - dir * _reach(a, d), 24.0, W - 24.0)
	d.reacting = true
	var bites := 0
	for i in 26:
		for j in minis.size():
			var m: Dictionary = minis[j]
			var k := clampf((i - j * 2.5) / 16.0, 0.0, 1.0)
			var tx := d.position.x - dir * (10.0 - j * 4.0 + d.front_pad * 0.5)
			var s0: Vector2 = starts[j]
			var ground := Vector2(lerpf(s0.x, tx, k), GROUND)
			m["p"] = ground + Vector2(0, (s0.y - GROUND) * (1.0 - k) - sin(k * PI) * 10.0)
			m["jaw"] = 0.5 + 0.5 * sin(i * 0.8 + j)
			if k >= 1.0 and not m.get("bit", false):
				m["bit"] = true
				bites += 1
				if bites < minis.size():
					_light_hit(a, d)
					_bite_fx(d)
					d.set_pose("hurt", {"lean": -8 - bites * 3})
		await wait(1)
	sfx("crit")
	impact(a, d, true)
	shake = 10.0
	_burst(_mid(d), 16, Color(0.85, 0.1, 0.15), B10_BONE, 140.0)
	await _stay_hurt(d, 10, {"lean": -20, "crouch": 4})
	# back together, beside the foe
	a.position.x = reform
	var from: Array = []
	for m in minis:
		from.append(m["p"])
	for i in 12:
		var k := (i + 1) / 12.0
		for j in minis.size():
			var m: Dictionary = minis[j]
			var f0: Vector2 = from[j]
			m["p"] = f0.lerp(Vector2(reform, GROUND - 20.0), k)
			m["life"] = 1.0 - k * 0.6
		a.alpha = k
		a.set_pose("ready")
		if i % 4 == 0:
			_dust(Vector2(reform, GROUND))
		await wait(1)
	for m in minis:
		m["life"] = 0.0
	a.alpha = 1.0
	await _stay_hurt(d, 6, {"lean": -14, "crouch": 3})
	await _crit_end(a, d)


## A dome of shadow over p, "w" wide and "k" (0 to 1) how far it has risen, with masks in it
## biting at whatever is inside.
func _draw_b10_dome(L: CanvasItem, e: Dictionary) -> void:
	var a: float = e["life"]
	var p: Vector2 = e["p"]
	var w: float = e["w"]
	var k: float = e["k"]
	var g: float = e["age"]
	var dir: float = e["dir"]
	var pts := PackedVector2Array()
	for i in 13:
		var t := i / 12.0
		var ang := PI + t * PI
		pts.append(p + Vector2(cos(ang) * w, sin(ang) * w * 1.1 * k + sin(g * 8.0 + i) * 1.2 * k))
	_b10_poly(L, pts, Color(B10_SHADE, 0.92 * a))
	L.draw_polyline(pts, Color(B10_RIM, a), 1.0)
	if k < 0.6:
		return
	var masks := [Vector2(-0.5, 0.55), Vector2(0.35, 0.7), Vector2(0.0, 0.3), Vector2(0.55, 0.3), Vector2(-0.45, 0.25)]
	for i in masks.size():
		var m: Vector2 = masks[i]
		var md := dir if i % 2 == 0 else -dir
		_b10_mask(L, p + Vector2(m.x * w, -m.y * w * 1.1 * k), 1.1, md, 0.5 + 0.5 * sin(g * 14.0 + i * 1.9), a)


## Giant ghoul close critical: it rears up and falls forward over the foe, swallowing them
## in a dome of itself, where all its masks bite at once; then it lets them out.
func anim_engulf(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _b10_glide(a, clampf(d.position.x - dir * (_reach(a, d) - 6.0), 24.0, W - 24.0))
	a.set_pose("windup")
	sfx("roar", 0.6)
	await wait(12)
	a.set_pose("slash", {"lean": 40, "jaw": 1.0})
	sfx("whoosh", 0.5)
	await wait(3)
	var dome := _custom(_draw_b10_dome, Vector2(d.position.x, GROUND), {"w": 22.0 + d.front_pad, "k": 0.0, "dir": float(dir)})
	shake = 6.0
	sfx("dark", 0.6)
	d.reacting = true
	for i in 6:
		dome["k"] = (i + 1) / 6.0 * (1.2 + _tall(d) * 0.03)
		await wait(1)
	for i in 18:
		if i % 6 == 2:
			_light_hit(a, d)
			sfx("swing", 1.5, -4.0)
		d.set_pose("hurt", {"lean": -10 + sin(i * 1.3) * 8.0, "crouch": 4})
		await wait(1)
	impact(a, d, true)
	sfx("crit")
	shake = 11.0
	flash = 0.3
	_burst(_mid(d), 16, Color(0.85, 0.1, 0.15), B10_BONE, 150.0)
	a.set_pose("ready")
	for i in 8:
		dome["k"] = float(dome["k"]) * 0.7
		await wait(1)
	dome["life"] = 0.0
	await _stay_hurt(d, 12, {"lean": -18, "crouch": 6})
	await _crit_end(a, d)


# ---- the ghoul poderio ----

## A ring of sound going out from p, dark red, wider as it fades.
func _draw_b10_howl(L: CanvasItem, e: Dictionary) -> void:
	var a: float = e["life"]
	var r := 4.0 + float(e["age"]) * 70.0
	L.draw_arc(e["p"], r, 0.0, TAU, 28, Color(0.75, 0.1, 0.15, 0.7 * a), 2.0)
	L.draw_arc(e["p"], r * 0.8, 0.0, TAU, 24, Color(0.1, 0.02, 0.06, 0.6 * a), 1.0)


## Ghoul poderio far critical: it throws its head back and howls, and the air shakes; then it
## levels the mask at the foe, and the black-hearted cero goes through them.
func anim_howling_cero(a: Fighter, d: Fighter) -> void:
	await _crit_charge(a)
	a.set_pose("crit_ready", {"nod": -30, "lean": -14, "jaw": 1.0})
	sfx("roar", 0.8)
	for i in 18:
		if i % 6 == 0:
			_custom(_draw_b10_howl, _b10_mouth(a), {"fade": 2.2})
			shake = 3.0
		await wait(1)
	await _b10_cero(a, d, true)
	await _crit_end(a, d)


## Ghoul poderio close critical: a rake, a rake back, and then both claws up and down
## together through the foe.
func anim_rending_claws(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _b8_step_in(a, d, _reach(a, d) - d.front_pad - 6.0, 8, "run")
	for k in 2:
		a.set_pose("windup" if k == 0 else "lowwind")
		await wait(5)
		a.set_pose("slash" if k == 0 else "slash_up", {"jaw": 0.4})
		sfx("swing", 1.1 + k * 0.1)
		_light_hit(a, d)
		fx.append({"type": "claw", "p": _mid(d), "d": Vector2(dir * 0.4, 1 if k == 0 else -1).normalized(), "life": 1.0, "age": 0.0})
		d.reacting = true
		d.set_pose("hurt", {"lean": -10 - k * 4})
		await wait(6)
	a.set_pose("crit_ready", {"arm": -120, "sword": -120, "arm2": -110, "jaw": 1.0})
	sfx("roar", 1.1, -4.0)
	await wait(12)
	a.set_pose("slash", {"arm": 70, "arm2": 80, "jaw": 0.3, "lean": 34})
	sfx("swing", 0.8)
	impact(a, d, true)
	shake = 10.0
	for k in 2:
		fx.append({"type": "claw", "p": _mid(d) + Vector2((k - 0.5) * 6.0 * dir, 0), "d": Vector2(dir * 0.3, 1).normalized(), "life": 1.0, "age": 0.0})
	_burst(_mid(d), 14, Color(0.85, 0.1, 0.15), B10_BONE, 140.0)
	await _skid(d, dir * (5.0 if _hefty(d) else 14.0), 14, {"lean": -24, "crouch": 3})
	a.set_pose("ready")
	await wait(4)
	await _crit_end(a, d)


# ---- the ghoul lorde ----

## A tall burning of black fire on the ground at p, "w" wide, "k" (0 to 1) how high it has
## climbed: tongues of near-black flame with violet edges.
func _draw_b10_blackfire(L: CanvasItem, e: Dictionary) -> void:
	var a: float = e["life"]
	var p: Vector2 = e["p"]
	var w: float = e["w"]
	var k: float = e["k"]
	var g: float = e["age"]
	var c: Color = e["col"]
	var ht: float = float(e.get("h", 70.0)) * k
	for i in 9:
		var x := p.x + (i - 4) * w / 4.5
		var tall := ht * (0.55 + 0.45 * absf(sin(g * 6.0 + i * 1.7))) * (1.0 - absf(i - 4) * 0.08)
		var sway := sin(g * 9.0 + i) * 3.0
		var pts := PackedVector2Array([Vector2(x - w * 0.22, p.y), Vector2(x + w * 0.22, p.y), Vector2(x + w * 0.12 + sway * 0.5, p.y - tall * 0.6), Vector2(x + sway, p.y - tall), Vector2(x - w * 0.12 + sway * 0.5, p.y - tall * 0.6)])
		_b10_poly(L, pts, Color(0.06, 0.02, 0.1, 0.95 * a))
		var outl := pts.duplicate()
		outl.append(pts[0])
		L.draw_polyline(outl, Color(c, 0.85 * a), 0.8)


## Ghoul lorde far critical: he points; black fire catches round the foe's feet, and when he
## closes his hand it goes up in a pillar over their head.
func anim_black_pyre(a: Fighter, d: Fighter) -> void:
	var col: Color = a.pal["glow"]
	a.set_pose("thrust", {"ext": 1.2})
	sfx("dark", 0.7)
	var pyre := _custom(_draw_b10_blackfire, Vector2(d.position.x, GROUND), {"w": 14.0 + d.front_pad * 0.6, "k": 0.0, "col": col, "h": 70.0 + _tall(d) * 2.0})
	for i in 26:
		pyre["k"] = 0.18 * (i + 1) / 26.0
		if i % 5 == 0:
			_embers(Vector2(d.position.x + rng.randf_range(-12, 12), GROUND - 2), 1, 4.0, Color(0.3, 0.1, 0.5))
		await wait(1)
	a.set_pose("cast_up", {"arm": -60})
	await wait(6)
	a.set_pose("crit_ready")
	sfx("fire", 0.6)
	sfx("boom", 0.9)
	d.reacting = true
	for i in 6:
		pyre["k"] = 0.18 + 0.82 * (i + 1) / 6.0
		await wait(1)
	impact(a, d, true)
	shake = 10.0
	flash = 0.3
	for i in 16:
		d.set_pose("hurt", {"lean": -10, "crouch": 3})
		if i % 3 == 0:
			_embers(_mid(d) + Vector2(rng.randf_range(-8, 8), rng.randf_range(-10, 10)), 1, 6.0, col)
		await wait(1)
	pyre["fade"] = 3.0
	await _stay_hurt(d, 8, {"lean": -14, "crouch": 5})
	a.set_pose("ready")
	await _crit_end(a, d)


## Ghoul lorde close critical: he takes the foe by the face, and black fire runs out of his
## hand over them; then it all goes up at once.
func anim_burning_grip(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var col: Color = a.pal["glow"]
	await _b8_step_in(a, d, 20.0, 12, "run")
	var face := Vector2((d.position.x - a.position.x) * dir - 4.0, d.position.y - 30.0 - _tall(d) - a.position.y) / (Fighter.S * a.size)
	var reach := face - Vector2(1.0, -19.0)  # from the shoulder
	a.set_pose("thrust", {"arm": rad_to_deg(reach.angle()), "ext": maxf(0.0, reach.length() - 6.0)})
	sfx("swing", 1.2)
	await wait(3)
	_light_hit(a, d)
	d.reacting = true
	var burn := _custom(_draw_b10_blackfire, Vector2(d.position.x, GROUND - 6.0), {"w": 6.0 + d.front_pad * 0.4, "k": 0.0, "col": col, "h": 34.0 + _tall(d)})
	sfx("dark", 0.9)
	for i in 22:
		burn["k"] = (i + 1) / 22.0
		d.set_pose("hurt", {"lean": 6, "crouch": 1})
		if i == 12:
			_light_hit(a, d)
		await wait(1)
	sfx("fire", 0.6)
	sfx("boom", 1.1)
	impact(a, d, true)
	shake = 9.0
	flash = 0.3
	_burst(_mid(d), 16, Color(0.08, 0.02, 0.12), col, 150.0)
	burn["fade"] = 3.0
	a.set_pose("ready")
	await _skid(d, dir * (5.0 if _hefty(d) else 16.0), 14, {"lean": -24, "crouch": 3})
	await wait(4)
	await _crit_end(a, d)


# ---- the lich ----

## Lich far critical: he lifts the staff, and skulls burning green come up out of the
## ground round him, circle him once, and go at the foe one after another.
func anim_skull_storm(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var col: Color = a.pal["glow"]
	a.set_pose("crit_ready")
	sfx("dark", 0.6)
	var n := 6
	var skulls: Array = []
	for i in n:
		skulls.append(_custom(_draw_b10_bolt, Vector2(a.position.x, GROUND), {"kind": "skull", "col": col, "hd": Vector2(0, -1)}))
	for i in 20:
		var k := (i + 1) / 20.0
		for j in n:
			var ang := j * TAU / n + k * TAU * 0.75
			var s: Dictionary = skulls[j]
			var q := a.position + Vector2(cos(ang) * 16.0, -10.0 - k * 22.0 + sin(ang) * 5.0)
			s["hd"] = (q - Vector2(s["p"])).normalized() if q != Vector2(s["p"]) else Vector2(0, -1)
			s["p"] = q
		if i % 5 == 0:
			_dust(Vector2(a.position.x + rng.randf_range(-14, 14), GROUND))
			sfx("dark", 1.2 + i * 0.02, -6.0)
		await wait(1)
	a.set_pose("cast_up", {"sword": -40})
	var tp := _mid(d)
	d.reacting = true
	for j in n:
		var s: Dictionary = skulls[j]
		var from: Vector2 = s["p"]
		s["life"] = 0.0
		sfx("whoosh", 1.3, -4.0)
		if j < n - 1:
			_b10_bolt(from, tp + Vector2(0, rng.randf_range(-6, 6)), "skull", col, 10, 8.0)
			await wait(4)
			if j > 0:
				_light_hit(a, d)
				d.set_pose("hurt", {"lean": -8 - j * 2})
		else:
			await _b10_bolt(from, tp, "skull", col, 10, 4.0)
	impact(a, d, true)
	sfx("purge", 0.8)
	shake = 9.0
	_burst(tp, 16, col, B10_BONE, 140.0)
	await _skid(d, dir * (4.0 if _hefty(d) else 12.0), 14, {"lean": -22, "crouch": 3})
	a.set_pose("ready")
	await wait(4)
	await _crit_end(a, d)


## Lich close critical: a bony hand into the foe's chest, and out again with their soul in its
## fist, stretched pale and green between them; he crushes it, and it snaps back.
func anim_soul_rend(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var col: Color = a.pal["glow"]
	await _b8_step_in(a, d, 22.0, 12, "run")
	a.set_pose("windup", {"arm2": 150})
	await wait(5)
	a.set_pose("thrust", {"ext": 1.6})
	sfx("swing", 1.3)
	await wait(3)
	_light_hit(a, d)
	d.reacting = true
	d.set_pose("hurt", {"lean": 14, "crouch": 1})
	await wait(6)
	# pulled out
	var c := _mid(d)
	var soul := _custom(_draw_b9_ghost, c, {"col": col, "dir": float(-dir), "s": 0.5})
	sfx("dark", 0.8)
	sfx("leech", 0.8)
	for i in 16:
		var k := (i + 1) / 16.0
		a.set_pose("ready", {"lean": -10 - k * 6, "arm": 10})
		soul["p"] = c.lerp(_whip_tip(a) + Vector2(dir * 4.0, -4.0), k * 0.7)
		soul["s"] = 0.5 + k * 0.5
		d.set_pose("hurt", {"lean": 18, "crouch": 1})
		await wait(1)
	await wait(6)
	# crushed
	a.set_pose("crit_ready", {"arm": 0})
	impact(a, d, true)
	sfx("purge", 0.7)
	shake = 9.0
	flash = 0.3
	_burst(soul["p"], 14, col, Color.WHITE, 120.0)
	var sp: Vector2 = soul["p"]
	for i in 6:
		soul["p"] = sp.lerp(c, (i + 1) / 6.0)
		soul["s"] = 1.0 - (i + 1) * 0.1
		await wait(1)
	soul["life"] = 0.0
	await _stay_hurt(d, 14, {"lean": -18, "crouch": 6})
	a.set_pose("ready")
	await _crit_end(a, d)


# ---- the scarecrow ----

## A crow at p flying along "dir", its wings beating with "ph".
func _draw_b10_crow(L: CanvasItem, e: Dictionary) -> void:
	var a: float = e["life"]
	var p: Vector2 = e["p"]
	var dir: float = e["dir"]
	var wv := sin(float(e["age"]) * 22.0 + float(e.get("ph", 0.0)))
	var black := Color(0.08, 0.07, 0.1, a)
	_b10_poly(L, PackedVector2Array([p + Vector2(-4.0 * dir, 0), p + Vector2(-1.0 * dir, -1.6), p + Vector2(3.0 * dir, -1.4), p + Vector2(3.4 * dir, 0.6), p + Vector2(-1.0 * dir, 1.2)]), black)
	L.draw_circle(p + Vector2(3.0 * dir, -1.0), 1.5, black)
	_b10_poly(L, PackedVector2Array([p + Vector2(4.2 * dir, -1.5), p + Vector2(6.4 * dir, -0.8), p + Vector2(4.2 * dir, -0.3)]), Color(0.3, 0.28, 0.25, a))
	L.draw_circle(p + Vector2(3.4 * dir, -1.4), 0.4, Color(1.0, 0.6, 0.15, a))
	_b10_poly(L, PackedVector2Array([p + Vector2(-3.4 * dir, 0), p + Vector2(-6.4 * dir, -1.4), p + Vector2(-6.4 * dir, 1.2)]), black)
	_b10_poly(L, PackedVector2Array([p + Vector2(-1.6 * dir, -0.8), p + Vector2(-3.4 * dir, -1.0 - 6.0 * wv), p + Vector2(0.4 * dir, -0.6 - 5.0 * wv), p + Vector2(1.6 * dir, -0.8)]), black)


## Scarecrow far critical: he spreads his arms like a scarecrow on its pole, and crows burst
## out of his coat and go for the foe, a black cloud of them, pecking.
func anim_murder_of_crows(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready", {"arm": -10, "sword": -100, "lean": -4})
	sfx("roar", 1.8, -6.0)
	var crows: Array = []
	for i in 10:
		var c := _custom(_draw_b10_crow, a.position + Vector2(0, -20), {"dir": float(dir), "ph": i * 0.9})
		c["vel"] = Vector2(rng.randf_range(-40, 40), -rng.randf_range(40, 90))
		c["home"] = Vector2(rng.randf_range(-10, 10), rng.randf_range(-12, 10))
		crows.append(c)
		if i % 3 == 0:
			sfx("whoosh", 1.5 + i * 0.03, -6.0)
		for cr in crows:
			cr["p"] = Vector2(cr["p"]) + Vector2(cr["vel"]) / 60.0
		await wait(1)
	for i in 8:
		for cr in crows:
			cr["p"] = Vector2(cr["p"]) + Vector2(cr["vel"]) / 60.0
			cr["vel"] = Vector2(cr["vel"]) * 0.9
		await wait(1)
	a.set_pose("slash_up", {"lean": 6})
	var tp := _mid(d)
	d.reacting = true
	var starts: Array = []
	for cr in crows:
		starts.append(cr["p"])
	for i in 30:
		var k := minf(1.0, (i + 1) / 12.0)
		for j in crows.size():
			var cr: Dictionary = crows[j]
			var s0: Vector2 = starts[j]
			var spot: Vector2 = tp + Vector2(cr["home"]) + Vector2(sin(i * 0.5 + j) * 5.0, cos(i * 0.6 + j * 1.3) * 4.0)
			cr["p"] = s0.lerp(spot, k * k * (3.0 - 2.0 * k))
			cr["dir"] = float(dir) if (spot.x - s0.x) * dir >= 0.0 or k >= 1.0 else -float(dir)
		if i == 14 or i == 20 or i == 26:
			_light_hit(a, d)
			d.set_pose("hurt", {"lean": -10, "crouch": 2})
			sfx("knife", 1.8, -6.0)
		await wait(1)
	impact(a, d, true)
	sfx("crit")
	shake = 9.0
	_burst(tp, 14, Color(0.08, 0.07, 0.1), Color(0.85, 0.1, 0.15), 140.0)
	for cr in crows:
		cr["vel"] = Vector2(rng.randf_range(-60, 60), -rng.randf_range(80, 140))
	for i in 18:
		for cr in crows:
			cr["p"] = Vector2(cr["p"]) + Vector2(cr["vel"]) / 60.0
			cr["life"] = 1.0 - (i + 1) / 18.0
		d.set_pose("hurt", {"lean": -16, "crouch": 4})
		await wait(1)
	for cr in crows:
		cr["life"] = 0.0
	a.set_pose("ready")
	await _crit_end(a, d)


## Scarecrow close critical: the blade hooked low behind the foe's legs and pulled, and down
## they go; then the scythe comes over high, and down on them.
func anim_harvest(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _b8_step_in(a, d, 30.0, 10, "run")
	a.set_pose("lowwind")
	await wait(6)
	a.set_pose("slash_up", {"sword": 10, "arm": 20, "lean": -10})
	sfx("swing", 0.9)
	await wait(3)
	_light_hit(a, d)
	d.reacting = true
	for i in 10:
		d.set_pose("hurt", {"lean": -20 - i * 2.4, "crouch": 2 + i * 0.5})
		await wait(1)
	shake = 3.0
	_dust(d.position)
	sfx("thud", 0.8)
	a.set_pose("windup")
	await wait(12)
	a.set_pose("slash", {"sword": 110})
	sfx("swing", 0.7)
	await wait(2)
	impact(a, d, true)
	shake = 10.0
	_burst(_mid(d) + Vector2(0, 8), 14, Color(0.85, 0.1, 0.15), Color(0.9, 0.95, 1.0), 140.0)
	for i in 4:
		fx.append({"type": "confetti", "p": a.position + Vector2(rng.randf_range(-6, 6), -14 + rng.randf_range(-6, 6)),
			"v": Vector2(rng.randf_range(-50, 50), -rng.randf_range(40, 100)), "col": a.pal["straw"],
			"spin": rng.randf_range(5, 11), "life": 1.0, "age": 0.0})
	await _stay_hurt(d, 18, {"lean": -44, "crouch": 8})
	await _crit_end(a, d)


# ---- batch 11: the winged, shared ----

const B11_PINK := Color(1.0, 0.36, 0.55)
const B11_GOLD := Color(1.0, 0.82, 0.3)
const B11_VENOM := Color(0.6, 1.0, 0.25)


## A flyer's run-up: it lifts off and flies there, wings beating. An owly bobs up and down
## as it goes, and settles when it gets there.
func _b11_fly_in(a: Fighter, x: float) -> void:
	var bob := a.cls == "owly"
	var k := 0
	while absf(x - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, x, 6.0)
		a.set_pose("run" if (k / 5) % 2 == 0 else "run2")
		if bob:
			a.position.y = GROUND - absf(sin(k * 0.3)) * 6.0
		if k % 10 == 0:
			sfx("whoosh", 1.3, -10.0)
		k += 1
		await wait(1)
	while a.position.y < GROUND:
		a.position.y = move_toward(a.position.y, GROUND, 1.5)
		await wait(1)
	a.set_pose("ready")


## A flyer's dodge: a short beat of the wings takes it up and back over the blow, and down again.
## The second (while holding the first): a full climb, higher and further back.
func _b11_fly_dodge(d: Fighter, away: int) -> void:
	var second := d.dodge_held == 1
	d.reacting = true
	_text_pop("MISS", d.position + Vector2(-8, -48 - _tall(d)))
	# from a shot or a spell, which nobody runs up to, each dodge is one step deeper and farther
	d.set_pose(("dodge2" if dodge_far else "dodge") if second else ("dodge" if dodge_far else "dodge_lt"))
	sfx("whoosh", 1.25 if second else 1.1, -4.0)
	var x0 := d.position.x
	var step := (DODGE2_FAR_STEP if dodge_far else DODGE2_STEP) if second else (DODGE1_FAR_STEP if dodge_far else DODGE1_STEP)
	var x1 := clampf(x0 + away * step, 20.0, W - 20.0)
	var n := 16 if second else 10
	for i in n:
		var k := (i + 1) / float(n)
		d.position = Vector2(lerpf(x0, x1, smoothstep(0.0, 1.0, k)), GROUND - sin(k * PI) * (14.0 if second else 8.0))
		await wait(1)
	d.position.y = GROUND
	var p: Dictionary = d.pose
	await wait(3)
	_hold_dodge(d, p, 2 if second else 1)
	d.reacting = false


## Where a figure point (x forward, y down) of a is on screen.
func _b11_pt(a: Fighter, v: Vector2) -> Vector2:
	return a.position + Vector2(a.facing * v.x, v.y) * Fighter.S * a.size


## A talon strike, for the owly, the eagle and the phoenix: the wings go up, then it lunges
## and rakes with its feet (from low, a rising kick).
func _b11_talons(a: Fighter, d: Fighter, outcome: String) -> void:
	var dir := a.facing
	var rising := a.stance == "low"
	var windup: int = {"neutral": 8, "dodged": 6, "high": 4}.get(a.stance, 8)
	a.set_pose("lowwind" if rising else "windup")
	sfx("whoosh", 1.2, -6.0)
	if outcome == "miss":
		_dodge(d, _away(a, d))
	await wait(windup)
	var x0 := a.position.x
	for i in 3:
		a.position.x = x0 + dir * (i + 1) * 2.0
		a.set_pose("slash_up" if rising else "slash")
		await wait(1)
	sfx("swing", 1.3)
	if outcome != "miss":
		fx.append({"type": "claw", "p": _mid(d) + Vector2(-dir * 2, 0), "d": Vector2(dir * 0.4, -1.0 if rising else 1.0).normalized(), "life": 1.0, "age": 0.0})
		impact(a, d, false)
	a.stance = "high" if rising else "low"
	await wait(6)
	for i in 4:
		a.position.x = lerpf(x0 + dir * 6.0, x0, (i + 1) / 4.0)
		await wait(1)
	await wait(6)


## The giant bat's bite: it rears up with the mouth wide, and darts in fangs first.
func _b11_bite(a: Fighter, d: Fighter, outcome: String) -> void:
	var dir := a.facing
	var rising := a.stance == "low"
	var windup: int = {"neutral": 7, "dodged": 5, "high": 3}.get(a.stance, 7)
	a.set_pose("lowwind" if rising else "windup")
	sfx("dark", 1.6, -8.0)
	if outcome == "miss":
		_dodge(d, _away(a, d))
	await wait(windup)
	var x0 := a.position.x
	for i in 3:
		a.position.x = x0 + dir * (i + 1) * 2.5
		a.set_pose("thrust", {"jaw": 1.0 - i * 0.4})
		await wait(1)
	sfx("swing", 1.5)
	if outcome != "miss":
		_bite_fx(d)
		impact(a, d, false)
	a.stance = "high" if rising else "low"
	await wait(8)
	for i in 4:
		a.position.x = lerpf(x0 + dir * 7.5, x0, (i + 1) / 4.0)
		a.set_pose("ready")
		await wait(1)
	await wait(4)


## The apis's sting: the abdomen swings back, then forward under her, and she darts in
## behind the stinger.
func _b11_sting(a: Fighter, d: Fighter, outcome: String) -> void:
	var dir := a.facing
	var rising := a.stance == "low"
	var windup: int = {"neutral": 7, "dodged": 5, "high": 3}.get(a.stance, 7)
	a.set_pose("lowwind" if rising else "windup")
	sfx("wind", 2.0, -10.0)
	if outcome == "miss":
		_dodge(d, _away(a, d))
	await wait(windup)
	var x0 := a.position.x
	for i in 3:
		a.position.x = x0 + dir * (i + 1) * 2.0
		a.set_pose("slash_up" if rising else "slash")
		await wait(1)
	sfx("swing", 1.6)
	if outcome != "miss":
		_venom(_mid(d) + Vector2(-dir * 4, 2), 6)
		impact(a, d, false)
	a.stance = "high" if rising else "low"
	await wait(8)
	for i in 4:
		a.position.x = lerpf(x0 + dir * 6.0, x0, (i + 1) / 4.0)
		await wait(1)
	await wait(4)


## A heart-tipped arrow at p, flying along "dir", "s" its scale, glowing "col".
func _draw_b11_arrow(L: CanvasItem, e: Dictionary) -> void:
	var a := clampf(e["life"], 0.0, 1.0)
	if a <= 0.0:
		return
	var p: Vector2 = e["p"]
	var d: Vector2 = e["dir"]
	var s: float = e["s"]
	var c: Color = e["col"]
	var n := Vector2(-d.y, d.x)
	L.draw_circle(p, 4.0 * s, Color(c.r, c.g, c.b, 0.25 * a))
	L.draw_line(p - d * 12.0 * s, p, Color(0.85, 0.66, 0.42, a), maxf(1.0, s))
	for k: float in [-1.0, 1.0]:
		L.draw_line(p - d * 12.0 * s, p - d * 9.0 * s + n * k * 2.0 * s, Color(1, 0.94, 0.96, a), 1.0)
	var hc := Color(c.r, c.g, c.b, a)
	L.draw_circle(p + d * 0.4 * s + n * 1.2 * s, 1.3 * s, hc)
	L.draw_circle(p + d * 0.4 * s - n * 1.2 * s, 1.3 * s, hc)
	L.draw_colored_polygon(PackedVector2Array([p + n * 2.4 * s - d * 0.2 * s, p + d * 3.4 * s, p - n * 2.4 * s - d * 0.2 * s]), hc)


## A cupid's arrow, from a's bow to "to" over "frames", arcing "arc" px; returns it.
func _b11_loose(a: Fighter, to: Vector2, frames: int, arc: float, s: float) -> Dictionary:
	var p0 := _whip_tip(a)
	var ar := _custom(_draw_b11_arrow, p0, {"dir": (to - p0).normalized(), "s": s, "col": a.pal["heart"]})
	var prev := p0
	for i in frames:
		var k := (i + 1.0) / frames
		var q := p0.lerp(to, k) + Vector2(0, -sin(k * PI) * arc)
		ar["dir"] = (q - prev).normalized()
		ar["p"] = q
		prev = q
		await wait(1)
	return ar


## The cupid's shot: she draws, aims and looses one heart-tipped arrow. A miss sails past.
func _b11_heart_shot(a: Fighter, d: Fighter, outcome: String) -> void:
	if outcome == "crit":
		await _ranged_crit(a, d)
		return
	var dir := a.facing
	a.set_pose("aim")
	await wait(10)
	a.set_pose("aim", {"draw": 0.0, "nock": false})
	sfx("arrow", 1.3)
	var to := _mid(d) + Vector2(-dir * 4, 0)
	if outcome == "miss":
		_dodge(d, _away(a, d))
		to = Vector2(clampf(d.position.x + dir * 70.0, -20.0, W + 20.0), to.y)
	var frames := maxi(8, int(absf(to.x - a.position.x) / 9.0))
	var ar: Dictionary = await _b11_loose(a, to, frames, 6.0, 1.0)
	ar["fade"] = 6.0
	if outcome != "miss":
		fx.append({"type": "heart", "p": to + Vector2(0, -8), "s": 1.6, "col": a.pal["heart"], "fade": true, "life": 1.0, "age": 0.0})
		impact(a, d, false)
	await wait(12)
	a.set_pose("ready")
	await wait(4)


## A fireball at p, "r" across, flickering.
func _draw_b11_fireball(L: CanvasItem, e: Dictionary) -> void:
	var a := clampf(e["life"], 0.0, 1.0)
	var p: Vector2 = e["p"]
	var r: float = e["r"] * (1.0 + sin(e["age"] * 30.0) * 0.08)
	L.draw_circle(p, r * 1.8, Color(1.0, 0.4, 0.08, 0.25 * a))
	L.draw_circle(p, r, Color(1.0, 0.6, 0.15, 0.85 * a))
	L.draw_circle(p, r * 0.55, Color(1.0, 0.95, 0.6, a))


## The phoenix's fire: it rears back and spits a ball of flame from its beak (a bigger one
## on a critical blow, a crit landing hard).
func _b11_fireball(a: Fighter, d: Fighter, outcome: String) -> void:
	var dir := a.facing
	var big := outcome == "crit"
	a.set_pose("windup", {"beak": 1.0, "talon": 0.0, "blaze": 0.6 if big else 0.2})
	sfx("fire", 1.3)
	await wait(10)
	a.set_pose("slash", {"beak": 1.0, "talon": 0.0, "wing": -0.2})
	await wait(1)
	var p0 := a.position + Vector2(a.facing * a._eye.x, a._eye.y) * Fighter.S * a.size + Vector2(dir * 6, 3)
	var to := _mid(d)
	if outcome == "miss":
		_dodge(d, _away(a, d))
		to = Vector2(clampf(d.position.x + dir * 60.0, -20.0, W + 20.0), to.y)
	var ball := _custom(_draw_b11_fireball, p0, {"r": 5.0 if big else 3.5})
	var n := maxi(8, int(absf(to.x - p0.x) / 8.0))
	for i in n:
		ball["p"] = p0.lerp(to, (i + 1.0) / n)
		if i % 2 == 0:
			fx.append({"type": "ember", "p": ball["p"], "v": Vector2(-dir * 30.0, -rng.randf_range(10, 40)), "r": 2.0, "life": 1.0, "age": 0.0})
		await wait(1)
	ball["fade"] = 8.0
	if outcome != "miss":
		_spell_fire(d.position, big)
		impact(a, d, big)
	await wait(14)
	a.set_pose("ready")
	await wait(4)


# ---- the cupid ----

## Cupid far critical: up on her wings, she draws until a great heart glows on the bow, and
## the arrow she looses arcs high and comes down into the foe; the heart bursts over them.
func anim_heartseeker(a: Fighter, d: Fighter) -> void:
	var pink: Color = a.pal["heart"]
	a.set_pose("aim", {"fly": 1.0, "arm": -38, "sword": -38, "lean": -8})
	sfx("shine", 1.3)
	await wait(6)
	var h := {"type": "heart", "p": _whip_tip(a), "s": 1.0, "col": pink, "life": 1.0, "age": 0.0}
	fx.append(h)
	for i in 18:
		h["s"] = 1.0 + i * 0.35
		h["p"] = _whip_tip(a)
		await wait(1)
	h["fade"] = true
	a.set_pose("aim", {"fly": 1.0, "arm": -38, "sword": -38, "lean": -8, "draw": 0.0, "nock": false})
	sfx("arrow", 0.8)
	var to := _mid(d)
	var p0 := _whip_tip(a)
	var ar := _custom(_draw_b11_arrow, p0, {"dir": Vector2(a.facing, -1).normalized(), "s": 1.6, "col": pink})
	var prev := p0
	var n := 22
	for i in n:
		var k := (i + 1.0) / n
		var q := p0.lerp(to, k) + Vector2(0, -sin(k * PI) * 46.0)
		ar["dir"] = (q - prev).normalized()
		ar["p"] = q
		prev = q
		if i % 4 == 1:
			fx.append({"type": "heart", "p": q, "s": 2.5, "col": pink, "fade": true, "life": 1.0, "age": 0.0})
		await wait(1)
	ar["fade"] = 8.0
	impact(a, d, true)
	sfx("shine", 0.8)
	shake = 8.0
	flash = 0.3
	var big := {"type": "heart", "p": to + Vector2(0, -4), "s": 4.0, "col": pink, "life": 1.0, "age": 0.0}
	fx.append(big)
	_burst(to, 14, pink, Color.WHITE, 120.0)
	for i in 12:
		d.reacting = true
		d.set_pose("hurt", {"lean": -24})
		big["s"] = 4.0 + i * 0.6
		await wait(1)
	for i in 10:
		d.set_pose("hurt", {"lean": -24})
		big["split"] = (i + 1) / 10.0
		await wait(1)
	big["fade"] = true
	a.set_pose("ready")
	await wait(4)
	await _crit_end(a, d)


## Cupid close critical: she flits in over the foe and looses two arrows point-blank; a
## great heart lights up over them, and the third arrow breaks it in two.
func anim_heartbreak(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var pink: Color = a.pal["heart"]
	await _b8_step_in(a, d, 30.0, 10, "run")
	for k in 2:
		a.set_pose("aim", {"fly": 0.6})
		await wait(5)
		a.set_pose("aim", {"fly": 0.6, "draw": 0.0, "nock": false})
		sfx("arrow", 1.4 + k * 0.1)
		var ar: Dictionary = await _b11_loose(a, _mid(d) + Vector2(-dir * 3, -4 + k * 6), 4, 0.0, 1.0)
		ar["fade"] = 8.0
		_light_hit(a, d)
		d.reacting = true
		d.set_pose("hurt", {"lean": -12})
		await wait(4)
	var h := {"type": "heart", "p": d.position + Vector2(0, -50 - _tall(d)), "s": 1.0, "col": pink, "life": 1.0, "age": 0.0}
	fx.append(h)
	sfx("shine", 1.1)
	a.set_pose("aim", {"fly": 0.8, "lean": -10, "arm": -20, "sword": -24})
	for i in 14:
		h["s"] = minf(11.0, 1.0 + i * 0.8)
		await wait(1)
	a.set_pose("aim", {"fly": 0.8, "lean": -10, "arm": -20, "sword": -24, "draw": 0.0, "nock": false})
	sfx("arrow", 0.9)
	var last: Dictionary = await _b11_loose(a, h["p"], 5, 0.0, 1.3)
	last["fade"] = 8.0
	impact(a, d, true)
	sfx("crit", 0.8)
	shake = 8.0
	flash = 0.25
	_burst(h["p"], 12, pink, Color.WHITE, 110.0)
	for i in 14:
		h["split"] = (i + 1) / 14.0
		d.set_pose("hurt", {"lean": -24, "crouch": 4})
		await wait(1)
	h["fade"] = true
	a.set_pose("ready")
	await wait(6)
	await _crit_end(a, d)


# ---- the harpy knight ----

## Harpy knight far critical: up off the ground on a beat of his wings, he skims across the
## field behind his shield, rams it into the foe and runs the sword in past it.
func anim_skimming_charge(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready", {"fly": 1.0, "crouch": 4})
	sfx("wind", 1.2)
	for i in 12:
		if i % 4 == 0:
			_dust(a.position)
		await wait(1)
	a.trail = true
	var stop := d.position.x - dir * (24.0 + d.front_pad)
	var k := 0
	while absf(stop - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, stop, 9.0)
		a.set_pose("charge")
		if k % 3 == 0:
			_dust(a.position)
		k += 1
		await wait(1)
	a.trail = false
	sfx("block")
	_light_hit(a, d)
	shake = 4.0
	await _skid(d, dir * 5.0, 5, {"lean": -14})
	d.reacting = true
	a.set_pose("thrust", {"bash": 0.6, "fly": 0.3})
	await wait(1)
	impact(a, d, true)
	shake = 8.0
	_sparks(_mid(d), dir, 8)
	_feathers(a.position + Vector2(0, -26), 6, a.pal["wing"])
	await _skid(d, dir * (6.0 if _hefty(d) else 16.0), 12, {"lean": -24})
	await wait(4)
	a.set_pose("ready")
	await wait(4)
	await _crit_end(a, d)


## Harpy knight close critical: the shield in their face, then a great beat of both wings
## that blows them back off their feet, and he follows it with a rising cut.
func anim_shield_gust(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _b8_step_in(a, d, 22.0, 8, "run")
	a.set_pose("ready", {"bash": 1.0, "lean": 24})
	sfx("block")
	_light_hit(a, d)
	await _skid(d, dir * 6.0, 6, {"lean": -14})
	d.reacting = true
	a.set_pose("jump", {"fly": 1.0})
	sfx("wind", 0.9)
	for i in 12:
		if i % 2 == 0:
			_streak_fx(a.position + Vector2(dir * (14 + i * 3), -10 - (i % 4) * 6), 14.0)
		if i % 3 == 0:
			_dust(d.position)
		d.position.x = clampf(d.position.x + dir * 1.2, 20.0, W - 20.0)
		d.set_pose("hurt", {"lean": -26})
		await wait(1)
	await _b8_step_in(a, d, 24.0, 6, "run", {"fly": 0.5})
	a.set_pose("lowwind")
	await wait(4)
	a.set_pose("slash_up")
	_arc(a, 70, -80, 22, Color.WHITE)
	impact(a, d, true)
	shake = 8.0
	_sparks(_mid(d), dir, 8)
	await _skid(d, dir * (5.0 if _hefty(d) else 14.0), 12, {"lean": -28})
	await wait(4)
	await _crit_end(a, d)


# ---- the garuda ----

## A blaze of sun at p, "a" (0 to 1) how bright: a white disc, a glare, turning rays.
func _draw_b11_sun(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var k: float = float(e["a"]) * clampf(e["life"], 0.0, 1.0)
	if k <= 0.0:
		return
	L.draw_circle(p, 36.0, Color(1, 0.9, 0.5, 0.16 * k))
	L.draw_circle(p, 22.0, Color(1, 0.95, 0.65, 0.4 * k))
	L.draw_circle(p, 12.0, Color(1, 1, 0.9, 0.95 * k))
	for i in 12:
		var v := Vector2.from_angle(i * TAU / 12.0 + e["age"] * 0.6)
		L.draw_line(p + v * 15.0, p + v * (25.0 + (i % 2) * 9.0), Color(1, 0.95, 0.6, 0.5 * k), 2.0)


## Garuda far critical: she climbs into the sun until she is a shape against the glare, and
## comes down out of it spear first, a streak of gold, onto the foe.
func anim_sun_dive(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var sun := _custom(_draw_b11_sun, Vector2(clampf(a.position.x + dir * 30.0, 40.0, W - 40.0), 30.0), {"a": 0.0})
	a.set_pose("crit_ready")
	sfx("wind", 0.8)
	var y0 := a.position.y
	var x0 := a.position.x
	for i in 16:
		var k := (i + 1) / 16.0
		a.position = Vector2(x0 + dir * 18.0 * k, y0 - 76.0 * (1.0 - (1.0 - k) * (1.0 - k)))
		sun["a"] = k
		await wait(1)
	sfx("shine", 0.9)
	a.glint = 1.0
	flash = 0.4
	for i in 12:
		a.set_pose("crit_ready", {"arm": -30.0 - i * 4.0})
		await wait(1)
	a.set_pose("plunge")
	a.trail = true
	sfx("whoosh", 0.7)
	var p0 := a.position
	var p1 := Vector2(d.position.x - dir * (22.0 + d.front_pad), GROUND)
	for i in 10:
		var k := (i + 1) / 10.0
		a.position = p0.lerp(p1, k * k)
		fx.append({"type": "ember", "p": a.position + Vector2(rng.randf_range(-4, 4), -20), "v": Vector2(-dir * 20.0, -30.0), "r": 2.5, "col": B11_GOLD, "life": 1.0, "age": 0.0})
		await wait(1)
	a.trail = false
	a.position = p1
	impact(a, d, true)
	shake = 10.0
	flash = 0.3
	_burst(_mid(d), 16, B11_GOLD, Color.WHITE, 140.0)
	_dust(a.position)
	sun["fade"] = 3.0
	a.set_pose("thrust")
	await _skid(d, dir * (6.0 if _hefty(d) else 16.0), 14, {"lean": -26, "crouch": 4})
	await wait(4)
	a.set_pose("ready")
	await _crit_end(a, d)


## Garuda close critical: three quick thrusts, then one beat of the great wings carries
## her into a fourth with all her weight behind it, and golden feathers fly.
func anim_golden_gale(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _b8_step_in(a, d, a.reach - 6.0, 8, "run")
	for k in 3:
		a.set_pose("thrust_wind")
		await wait(4)
		a.set_pose("thrust")
		sfx("swing", 1.3 + k * 0.1)
		_light_hit(a, d)
		d.reacting = true
		d.set_pose("hurt", {"lean": -10})
		await wait(4)
	a.set_pose("thrust_wind", {"fly": 1.0})
	sfx("wind", 1.0)
	await wait(10)
	var x0 := a.position.x
	for i in 3:
		a.position.x = x0 + dir * (i + 1) * 3.0
		a.set_pose("thrust", {"fly": 0.6, "lean": 34})
		await wait(1)
	impact(a, d, true)
	shake = 9.0
	_feathers(_mid(d), 10, a.pal["wing2"])
	_burst(_mid(d), 12, B11_GOLD, Color.WHITE, 130.0)
	await _skid(d, dir * (6.0 if _hefty(d) else 18.0), 14, {"lean": -26})
	await wait(4)
	a.set_pose("ready")
	await _crit_end(a, d)


# ---- the owly ----

## Owly far critical: up into the dark it goes, where only its two eyes burn; then it drops
## out of the night without a sound, talons first.
func anim_silent_swoop(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("jump")
	sfx("whoosh", 0.9, -6.0)
	var x0 := a.position.x
	for i in 14:
		var k := (i + 1) / 14.0
		a.position = Vector2(x0 - dir * 8.0 * k, GROUND - 60.0 * (1.0 - (1.0 - k) * (1.0 - k)))
		await wait(1)
	_tween_dim(0.85, 8)
	a.set_pose("crit_ready", {"fly": 1.0, "glare": 1.0})
	await wait(4)
	sfx("shine", 1.6, -4.0)
	await wait(14)
	a.set_pose("plunge")
	a.trail = true
	var p0 := a.position
	var p2 := Vector2(d.position.x - dir * (16.0 + d.front_pad), GROUND - 4.0)
	var p1 := Vector2(lerpf(p0.x, p2.x, 0.3), GROUND - 4.0)
	for i in 14:
		var k := (i + 1) / 14.0
		var q := p0.lerp(p1, k).lerp(p1.lerp(p2, k), k)
		a.position = q
		if k > 0.6:
			a.set_pose("crit_dash")
		await wait(1)
	a.trail = false
	impact(a, d, true)
	sfx("swing", 0.9)
	shake = 8.0
	for k in 2:
		fx.append({"type": "claw", "p": _mid(d) + Vector2(-dir * 2, -3 + k * 6), "d": Vector2(dir, 0.6 - k * 1.2).normalized(), "life": 1.0, "age": 0.0})
	_feathers(a.position + Vector2(0, -12), 6, a.pal["wing"])
	for i in 8:
		a.position.y = move_toward(a.position.y, GROUND, 1.0)
		d.reacting = true
		d.set_pose("hurt", {"lean": -22})
		await wait(1)
	a.position.y = GROUND
	a.set_pose("ready")
	await _skid(d, dir * (4.0 if _hefty(d) else 10.0), 10, {"lean": -22})
	await _crit_end(a, d)


## Two great owl's eyes at p, s their scale, blazing amber, looking along "dir".
func _draw_b11_eyes(L: CanvasItem, e: Dictionary) -> void:
	var a := clampf(e["life"], 0.0, 1.0)
	if a <= 0.0:
		return
	var p: Vector2 = e["p"]
	var s: float = e["s"]
	var dr: float = e["dir"]
	for k: float in [-1.0, 1.0]:
		var c := p + Vector2(k * 9.0 * s, 0)
		L.draw_circle(c, 8.5 * s, Color(1.0, 0.95, 0.7, 0.18 * a))
		L.draw_circle(c, 6.0 * s, Color(1.0, 0.72, 0.15, 0.85 * a))
		L.draw_circle(c + Vector2(dr * 0.8 * s, 0), 2.6 * s, Color(0.05, 0.03, 0.02, a))
		L.draw_circle(c + Vector2(dr * 1.8 * s, -1.6 * s), 0.9 * s, Color(1, 1, 1, a))


## Owly close critical: it puffs up and its eyes open wider and wider, until two great
## burning eyes stare out over it and the foe reels; then it is on them, talons first.
func anim_wide_eyes(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _b8_step_in(a, d, 26.0, 8, "run")
	a.set_pose("crit_ready", {"glare": 1.0, "crouch": 3})
	var eyes := _custom(_draw_b11_eyes, a.position + Vector2(dir * 4, -50), {"s": 0.3, "dir": float(dir)})
	sfx("shine", 1.2)
	for i in 14:
		eyes["s"] = 0.3 + i * 0.13
		await wait(1)
	flash = 0.6
	sfx("ward", 1.3)
	_light_hit(a, d)
	d.reacting = true
	await wait(6)
	eyes["fade"] = 4.0
	var x := clampf(d.position.x - dir * (14.0 + d.front_pad), 16.0, W - 16.0)
	var xs := a.position.x
	a.set_pose("jump")
	for i in 8:
		var k := (i + 1) / 8.0
		a.position = Vector2(lerpf(xs, x, k), GROUND - sin(k * PI) * 14.0)
		d.set_pose("hurt", {"lean": -16})
		await wait(1)
	a.position = Vector2(x, GROUND - 2.0)
	a.set_pose("slash", {"glare": 0.6})
	impact(a, d, true)
	sfx("swing", 1.1)
	shake = 8.0
	for k in 2:
		fx.append({"type": "claw", "p": _mid(d) + Vector2(-dir * 2, -2 + k * 5), "d": Vector2(dir * 0.5, 1).normalized(), "life": 1.0, "age": 0.0})
	_feathers(_mid(d), 5, a.pal["wing"])
	await wait(4)
	a.position.y = GROUND
	a.set_pose("ready")
	await _skid(d, dir * (4.0 if _hefty(d) else 12.0), 10, {"lean": -24})
	await _crit_end(a, d)


# ---- the owly samurai ----

## A gleam at p: a four-pointed star of light, shrinking as it fades.
func _draw_b11_gleam(L: CanvasItem, e: Dictionary) -> void:
	var a := clampf(e["life"], 0.0, 1.0)
	if a <= 0.0:
		return
	var p: Vector2 = e["p"]
	var r := 9.0 * a
	var c := Color(1.0, 1.0, 0.85, a)
	L.draw_colored_polygon(PackedVector2Array([p + Vector2(-r, 0), p + Vector2(0, -1.2), p + Vector2(r, 0), p + Vector2(0, 1.2)]), c)
	L.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -r), p + Vector2(1.2, 0), p + Vector2(0, r), p + Vector2(-1.2, 0)]), c)
	L.draw_circle(p, 1.6, Color(1, 1, 1, a))


## Owly samurai far critical: he crouches, wing to the hilt, and his eye flashes; then he is
## through the foe and out the other side in one line of light, and only feathers drift where
## he was. The sword clicks home, and the cut lands.
func anim_feather_flash(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("iai")
	await wait(12)
	var gl := _custom(_draw_b11_gleam, a.position + Vector2(a.facing * a._eye.x, a._eye.y) * Fighter.S * a.size, {"fade": 3.0})
	sfx("shine", 1.7)
	await wait(12)
	var x0 := a.position.x
	var x1 := _far_side(d, dir, 34.0 + d.front_pad)
	var passed := (x1 - d.position.x) * dir > 0.0
	sfx("swing", 0.8)
	a.trail = true
	for i in 3:
		a.position.x = lerpf(x0, x1, (i + 1) / 3.0)
		a.set_pose("iai_cut")
		await wait(1)
	a.trail = false
	var y := GROUND - 14.0
	_custom(_draw_beamline, Vector2(x0, y), {"q": Vector2(x1, y), "w": 1.5, "col": Color(0.8, 0.9, 1.0), "fade": 2.5})
	_feathers(Vector2(x0, GROUND - 14.0), 12, a.pal["wing"])
	_feathers(Vector2(x0, GROUND - 14.0), 6, a.pal["belly"])
	await wait(16)
	gl["life"] = 0.0
	if passed:
		a.facing = -dir
	a.set_pose("sheathe")
	sfx("click", 1.4)
	await wait(2)
	impact(a, d, true)
	shake = 9.0
	flash = 0.3
	_custom(_draw_beamline, _mid(d) + Vector2(-14, 8), {"q": _mid(d) + Vector2(14, -8), "w": 1.2, "col": Color.WHITE, "fade": 3.0})
	_burst(_mid(d), 12, Color.WHITE, Color(0.8, 0.9, 1.0), 120.0)
	await _stay_hurt(d, 16, {"lean": 12, "crouch": 5})
	a.set_pose("ready")
	await _crit_end(a, d)


## Owly samurai close critical: from low he cuts up through the foe and rises with the
## stroke; then he comes down flapping, bobbing as he goes, and lands a little way back.
func anim_rising_cut(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _b8_step_in(a, d, 24.0, 10, "run")
	a.set_pose("iai")
	await wait(10)
	a.set_pose("lowwind")
	sfx("whoosh", 1.2, -4.0)
	await wait(6)
	a.set_pose("slash_up")
	_arc(a, 70, -80, 22, Color(0.85, 0.95, 1.0))
	impact(a, d, true)
	shake = 8.0
	_sparks(_mid(d), dir, 8)
	var y0 := a.position.y
	for i in 8:
		var k := (i + 1) / 8.0
		a.position.y = y0 - 26.0 * (1.0 - (1.0 - k) * (1.0 - k))
		d.reacting = true
		d.set_pose("hurt", {"lean": 14, "crouch": 2})
		await wait(1)
	var top := a.position.y
	var xs := a.position.x
	var xe := clampf(xs - dir * 18.0, 16.0, W - 16.0)
	sfx("whoosh", 1.0, -6.0)
	for i in 26:
		var k := (i + 1) / 26.0
		a.position = Vector2(lerpf(xs, xe, k), lerpf(top, GROUND, k) - sin(k * PI * 3.0) * 3.0 * (1.0 - k))
		a.set_pose("jump", {"beat": 1.0, "spread": 1.0, "arm": -40, "sword": -60})
		if i % 8 == 0:
			sfx("whoosh", 1.4, -10.0)
		if i < 12:
			d.set_pose("hurt", {"lean": 14, "crouch": 2})
		await wait(1)
	a.position = Vector2(xe, GROUND)
	_dust(a.position)
	a.set_pose("ready")
	await _crit_end(a, d)


# ---- the apis ----

## Apis far critical: she hums, and a swarm of bees pours out round her and goes for the
## foe; while they sting she darts in after them and drives her own sting home.
func anim_hive_call(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready")
	var sw := {"type": "swarm", "p": a.position + Vector2(-dir * 6, -22), "r": 3.0, "n": 90, "hold": true, "life": 1.0, "age": 0.0}
	fx.append(sw)
	sfx("wind", 1.9, -2.0)
	for i in 10:
		sw["r"] = 3.0 + i * 1.0
		await wait(1)
	var s0: Vector2 = sw["p"]
	for i in 14:
		sw["p"] = s0.lerp(_mid(d), (i + 1) / 14.0)
		sw["r"] = 12.0 + i * 0.3
		await wait(1)
	for i in 12:
		if i % 6 == 0:
			_light_hit(a, d)
			sfx("wind", 2.2, -6.0)
		d.reacting = true
		d.set_pose("hurt", {"lean": -12})
		await wait(1)
	var x := clampf(d.position.x - dir * (18.0 + d.front_pad), 16.0, W - 16.0)
	a.trail = true
	var xs := a.position.x
	for i in 8:
		a.position.x = lerpf(xs, x, (i + 1) / 8.0)
		a.set_pose("run")
		await wait(1)
	a.trail = false
	a.set_pose("thrust")
	impact(a, d, true)
	sfx("swing", 1.5)
	shake = 8.0
	_venom(_mid(d), 12)
	sw["hold"] = false
	await _skid(d, dir * (4.0 if _hefty(d) else 12.0), 12, {"lean": -20, "crouch": 3})
	await wait(4)
	a.set_pose("ready")
	await _crit_end(a, d)


## Apis close critical: she curls the sting under her and jabs it in, four times as fast as
## a needle; then she draws back and drives it in deep, and the venom bursts out green.
func anim_stinger_drill(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _b8_step_in(a, d, 22.0, 8, "run")
	a.set_pose("windup")
	sfx("wind", 2.0, -6.0)
	await wait(8)
	var x0 := a.position.x
	for k in 4:
		a.position.x = x0 + dir * 2.0
		a.set_pose("thrust", {"kang": 15.0 + k * 6.0})
		sfx("swing", 1.6 + k * 0.05)
		_light_hit(a, d)
		d.reacting = true
		d.set_pose("hurt", {"lean": -10})
		await wait(3)
		a.position.x = x0
		a.set_pose("ready", {"sting": 0.5})
		await wait(3)
	a.set_pose("windup")
	await wait(6)
	for i in 3:
		a.position.x = x0 + dir * (i + 1) * 2.0
		a.set_pose("thrust", {"kang": 10.0})
		await wait(1)
	impact(a, d, true)
	sfx("crit", 1.3)
	shake = 9.0
	_venom(_mid(d), 14)
	fx.append({"type": "circle", "p": d.position, "col": B11_VENOM, "life": 1.0, "age": 0.0})
	await _stay_hurt(d, 16, {"lean": 8, "crouch": 6})
	a.position.x = x0
	a.set_pose("ready")
	await _crit_end(a, d)


# ---- the gargoyle ----

## A spear stuck in or flying through the air, its point at p, turned "rot" (radians),
## in the colours "grip" and "blade".
func _draw_b11_spear(L: CanvasItem, e: Dictionary) -> void:
	var a := clampf(e["life"], 0.0, 1.0)
	if a <= 0.0:
		return
	var p: Vector2 = e["p"]
	var d := Vector2.from_angle(e["rot"])
	var n := Vector2(-d.y, d.x)
	var g: Color = e["grip"]
	var bl: Color = e["blade"]
	g.a = a
	bl.a = a
	L.draw_line(p - d * 38.0, p - d * 8.0, g, 2.2)
	L.draw_colored_polygon(PackedVector2Array([p - d * 8.0 + n * 2.6, p, p - d * 8.0 - n * 2.6, p - d * 6.0]), bl)


## Gargoyle far critical: it beats up into the air and hangs there, wings wide; it hurls the
## spear down into the foe, and drops after it, both clawed feet first.
func anim_pinning_drop(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("jump")
	var x0 := a.position.x
	var xt := clampf(lerpf(x0, d.position.x, 0.4), 20.0, W - 20.0)
	for i in 14:
		var k := (i + 1) / 14.0
		a.position = Vector2(lerpf(x0, xt, k), GROUND - 62.0 * (1.0 - (1.0 - k) * (1.0 - k)))
		if i % 5 == 0:
			sfx("whoosh", 0.6, -4.0)
		await wait(1)
	a.set_pose("windup", {"spread": 1.0, "sword": -150, "arm": -120})
	for i in 14:
		if i % 7 == 0:
			sfx("whoosh", 0.5, -6.0)
		await wait(1)
	a.set_pose("slash", {"spread": 1.0, "noweapon": true})
	sfx("throw", 0.8)
	var p0 := a.position + Vector2(dir * 10, -30)
	var to := _mid(d) + Vector2(-dir * 2, 4)
	var sp := _custom(_draw_b11_spear, p0, {"rot": (to - p0).angle(), "grip": a.pal["grip"], "blade": a.pal["blade"]})
	for i in 6:
		sp["p"] = p0.lerp(to, (i + 1) / 6.0)
		await wait(1)
	_light_hit(a, d)
	d.reacting = true
	d.set_pose("hurt", {"lean": -10, "crouch": 3})
	a.set_pose("plunge", {"noweapon": true})
	var p1 := a.position
	var p2 := Vector2(clampf(d.position.x - dir * (26.0 + d.front_pad), 16.0, W - 16.0), GROUND)
	for i in 8:
		var k := (i + 1) / 8.0
		a.position = p1.lerp(p2, k * k)
		d.set_pose("hurt", {"lean": -10, "crouch": 3})
		await wait(1)
	a.position = p2
	impact(a, d, true)
	sfx("boom", 0.7)
	shake = 12.0
	_dust(a.position)
	_dust(d.position)
	_rock_bits(d.position + Vector2(0, -4), 10, 0, 150.0)
	fx.append({"type": "tremor", "p": Vector2(d.position.x, GROUND), "col": Color(0.85, 0.85, 0.9), "r": 10.0, "life": 1.0, "age": 0.0})
	a.set_pose("crouch_low", {"noweapon": true})
	await _skid(d, dir * (3.0 if _hefty(d) else 8.0), 8, {"crouch": 8, "lean": -16})
	await _stay_hurt(d, 6, {"crouch": 8, "lean": -16})
	sp["fade"] = 8.0
	a.set_pose("ready")
	sfx("click", 0.7)
	await wait(6)
	await _crit_end(a, d)


## Gargoyle close critical: the butt of the spear into the foe's middle, the horns into
## their face, and then the point, all the way through.
func anim_horn_and_haft(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _b8_step_in(a, d, 26.0, 10, "run")
	a.set_pose("ready", {"arm": 40, "sword": 175, "lean": 10})
	await wait(5)
	a.set_pose("ready", {"arm": 10, "sword": 178, "lean": 26})
	sfx("thud", 1.2)
	_light_hit(a, d)
	d.reacting = true
	d.set_pose("hurt", {"lean": 14, "crouch": 4})
	await wait(8)
	var x0 := a.position.x
	a.set_pose("charge", {"lean": 50, "crouch": 6, "arm": 130, "sword": 170})
	for i in 3:
		a.position.x = x0 + dir * (i + 1) * 2.0
		await wait(1)
	sfx("thud", 0.8)
	_light_hit(a, d)
	d.set_pose("hurt", {"lean": -20})
	await wait(6)
	a.position.x = x0
	a.set_pose("thrust_wind")
	await wait(6)
	a.set_pose("thrust")
	impact(a, d, true)
	shake = 10.0
	_sparks(_mid(d), dir, 10)
	await _skid(d, dir * (6.0 if _hefty(d) else 18.0), 14, {"lean": -26})
	await wait(4)
	a.set_pose("ready")
	await _crit_end(a, d)


# ---- the giant bat ----

## A ring of sound flying along "v" from where it began, an arc that widens as it goes.
func _draw_b11_sonar(L: CanvasItem, e: Dictionary) -> void:
	var a := clampf(e["life"], 0.0, 1.0)
	if a <= 0.0:
		return
	var c: Color = e["col"]
	var r := 5.0 + float(e["age"]) * 90.0
	var a0 := 0.0 if float(e["dir"]) > 0.0 else PI
	L.draw_arc(e["p"], r, a0 - 0.9, a0 + 0.9, 16, Color(c.r, c.g, c.b, a), 2.0)
	L.draw_arc(e["p"], r * 0.7, a0 - 0.7, a0 + 0.7, 10, Color(c.r, c.g, c.b, a * 0.5), 1.0)


## Giant bat far critical: it screeches, and ring after ring of sound hits the foe and
## shakes them; then it is on them, fangs first.
func anim_sonar_screech(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready")
	var col := Color(0.8, 0.6, 1.0)
	for k in 3:
		var p0 := a.position + Vector2(a.facing * a._tip.x, a._tip.y) * Fighter.S * a.size
		var ring := _custom(_draw_b11_sonar, p0, {"v": Vector2(dir * 480.0, 0), "col": col, "dir": float(dir)})
		sfx("wind", 2.2, -4.0)
		while (d.position.x - ring["p"].x) * dir > 6.0:
			await wait(1)
		ring["fade"] = 6.0
		ring["v"] = Vector2.ZERO
		_light_hit(a, d)
		d.reacting = true
		d.set_pose("hurt", {"lean": -12})
		await wait(2)
	var x := clampf(d.position.x - dir * (16.0 + d.front_pad), 16.0, W - 16.0)
	a.set_pose("crit_dash")
	a.trail = true
	var xs := a.position.x
	for i in 8:
		a.position.x = lerpf(xs, x, (i + 1) / 8.0)
		await wait(1)
	a.trail = false
	a.set_pose("thrust", {"jaw": 0.0})
	_bite_fx(d)
	impact(a, d, true)
	shake = 8.0
	_burst(_mid(d), 12, Color(0.85, 0.1, 0.2), col, 120.0)
	await _skid(d, dir * (4.0 if _hefty(d) else 12.0), 12, {"lean": -22})
	await wait(4)
	a.set_pose("ready")
	await _crit_end(a, d)


## Giant bat close critical: it fastens on the foe and folds its wings round them like a
## cloak; their blood runs out to it in a stream, and it tears free with the last of it.
func anim_blood_drain(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _b8_step_in(a, d, 14.0, 10, "run")
	a.set_pose("thrust", {"wrap": 1.0, "jaw": 1.0, "tilt": 10.0})
	_bite_fx(d)
	_light_hit(a, d)
	sfx("leech", 0.8)
	d.reacting = true
	for i in 22:
		var mouth := a.position + Vector2(a.facing * a._tip.x, a._tip.y) * Fighter.S * a.size
		var src := _mid(d) + Vector2(rng.randf_range(-5, 5), rng.randf_range(-8, 8))
		if i % 2 == 0:
			fx.append({"type": "spark", "p": src, "v": (mouth - src) * 5.0, "col": Color(0.85, 0.08, 0.15), "life": 1.0, "age": 0.0})
		d.flash = 0.4 if i % 8 < 2 else 0.0
		d.set_pose("hurt", {"lean": -8, "crouch": 3})
		a.set_pose("thrust", {"wrap": 1.0, "jaw": 0.3, "tilt": 10.0})
		await wait(1)
	a.set_pose("windup", {"wrap": 0.0})
	impact(a, d, true)
	sfx("leech", 1.2)
	shake = 8.0
	_burst(_mid(d), 14, Color(0.85, 0.08, 0.15), Color(0.5, 0.0, 0.05), 120.0)
	var xs := a.position.x
	var xe := clampf(xs - dir * 10.0, 16.0, W - 16.0)
	for i in 8:
		a.position.x = lerpf(xs, xe, (i + 1) / 8.0)
		d.set_pose("hurt", {"lean": -20, "crouch": 4})
		await wait(1)
	a.set_pose("ready")
	await _stay_hurt(d, 6, {"lean": -20, "crouch": 4})
	await _crit_end(a, d)


# ---- the eagle ----

## Eagle far critical: it screams and climbs; then down it comes in one long, low stoop,
## and at the last instant the wings flare and the talons swing forward into the foe.
func anim_raptor_strike(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready")
	sfx("roar", 1.8, -4.0)
	await wait(12)
	a.set_pose("jump")
	var x0 := a.position.x
	for i in 10:
		var k := (i + 1) / 10.0
		a.position = Vector2(x0 - dir * 10.0 * k, GROUND - 34.0 * (1.0 - (1.0 - k) * (1.0 - k)))
		await wait(1)
	a.glint = 1.0
	await wait(8)
	a.set_pose("plunge", {"talon": 0.0})
	a.trail = true
	sfx("whoosh", 0.7)
	var p0 := a.position
	var p1 := Vector2(clampf(d.position.x - dir * (20.0 + d.front_pad), 16.0, W - 16.0), GROUND)
	for i in 14:
		var k := (i + 1) / 14.0
		a.position = Vector2(lerpf(p0.x, p1.x, k), lerpf(p0.y, p1.y, sin(k * PI * 0.5)))
		a.set_pose("plunge" if k < 0.5 else "run", {"talon": 0.0, "wing": 0.2})
		await wait(1)
	a.trail = false
	a.set_pose("slash", {"wing": 1.0, "talon": 1.0, "tang": 10.0})
	impact(a, d, true)
	sfx("swing", 0.9)
	shake = 9.0
	for k in 2:
		fx.append({"type": "claw", "p": _mid(d) + Vector2(-dir * 2, -3 + k * 6), "d": Vector2(dir, 0.7 - k * 1.4).normalized(), "life": 1.0, "age": 0.0})
	_feathers(a.position + Vector2(0, -22), 5, a.pal["wing"])
	await _skid(d, dir * (6.0 if _hefty(d) else 16.0), 14, {"lean": -24})
	await wait(4)
	a.set_pose("ready")
	await _crit_end(a, d)


## Eagle close critical: it takes the foe in its talons and beats up into the sky with them,
## and lets go. Someone too big to lift gets the talons and then the beak.
func anim_snatch_and_drop(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _b8_step_in(a, d, 16.0 + d.front_pad * 0.5, 10, "run")
	a.set_pose("slash", {"talon": 1.0, "tang": 30.0})
	sfx("swing", 1.1)
	_light_hit(a, d)
	d.reacting = true
	d.set_pose("hurt", {"lean": -10})
	await wait(6)
	if _hefty(d) or _tall(d) > 0.0:
		a.set_pose("windup", {"beak": 1.0})
		await wait(8)
		a.set_pose("thrust", {"beak": 0.0, "talon": 1.0})
		impact(a, d, true)
		sfx("thud", 1.0)
		shake = 8.0
		_sparks(_mid(d), dir, 8)
		await _skid(d, dir * 6.0, 12, {"lean": -22})
		a.set_pose("ready")
		await _crit_end(a, d)
		return
	# up they go, the foe hanging from the talons
	var ya := a.position.y
	var yd := d.position.y
	sfx("whoosh", 0.8)
	for i in 20:
		var k := (i + 1) / 20.0
		var up := 52.0 * (1.0 - (1.0 - k) * (1.0 - k))
		a.position.y = ya - up
		d.position.y = yd - up
		a.set_pose("jump", {"talon": 1.0, "tang": 60.0, "wing": sin(i * 0.9)})
		d.set_pose("hurt", {"lean": -6, "crouch": 0})
		if i % 6 == 0:
			sfx("whoosh", 0.9, -6.0)
		await wait(1)
	a.set_pose("windup", {"talon": 0.0})
	sfx("roar", 2.0, -6.0)
	var v := 0.0
	while d.position.y < GROUND:
		v += 0.9
		d.position.y = minf(GROUND, d.position.y + v)
		d.set_pose("hurt", {"lean": -30, "crouch": 2})
		await wait(1)
	impact(a, d, true)
	sfx("thud", 0.7)
	shake = 10.0
	_dust(d.position)
	d.set_pose("hurt", {"lean": -24, "crouch": 8})
	var ys := a.position.y
	var xs := a.position.x
	var xe := clampf(d.position.x - dir * (24.0 + d.front_pad), 16.0, W - 16.0)
	for i in 12:
		var k := (i + 1) / 12.0
		a.position = Vector2(lerpf(xs, xe, k), lerpf(ys, GROUND, k * k))
		a.set_pose("ready")
		d.set_pose("hurt", {"lean": -24, "crouch": 8})
		await wait(1)
	a.position.y = GROUND
	await _crit_end(a, d)


# ---- the phoenix ----

## A great bird of fire at p, "s" its scale, flying along "dir", its wings beating.
func _draw_b11_firebird(L: CanvasItem, e: Dictionary) -> void:
	var a := clampf(e["life"], 0.0, 1.0)
	if a <= 0.0:
		return
	var p: Vector2 = e["p"]
	var s: float = e["s"]
	var dr: float = e["dir"]
	var fl := sin(float(e["age"]) * 14.0)
	var cols := [Color(1.0, 0.35, 0.08, 0.45 * a), Color(1.0, 0.68, 0.2, 0.75 * a), Color(1.0, 0.95, 0.7, 0.9 * a)]
	for layer in 3:
		var w: float = [1.0, 0.72, 0.42][layer]
		var c: Color = cols[layer]
		var P := func(x, y) -> Vector2: return p + Vector2(x * dr, y) * s * w
		L.draw_colored_polygon(PackedVector2Array([P.call(20, -3), P.call(12, -7), P.call(-8, -5), P.call(-20, 0), P.call(-8, 5), P.call(12, 5)]), c)
		_b10_poly(L, PackedVector2Array([P.call(8, -4), P.call(-4, -16 - fl * 6), P.call(-26, -26 - fl * 12), P.call(-14, -6)]), c)
		_b10_poly(L, PackedVector2Array([P.call(-14, 0), P.call(-40, -8 + fl * 2), P.call(-46, 4), P.call(-34, 6), P.call(-42, 12), P.call(-16, 4)]), c)
		L.draw_circle(P.call(22, -7), 5.0 * s * w, c)
		_b10_poly(L, PackedVector2Array([P.call(25, -9), P.call(33, -6), P.call(25, -4)]), c)


## Phoenix far critical: it bursts into flame, and out of the fire rises a great bird of it
## that sweeps across the field and through the foe.
func anim_firebird(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready")
	sfx("fire", 0.8)
	for i in 12:
		a.set_pose("crit_ready", {"blaze": 0.6 + i * 0.035})
		fx.append({"type": "ember", "p": a.position + Vector2(rng.randf_range(-12, 12), rng.randf_range(-34, -8)), "v": Vector2(rng.randf_range(-15, 15), -rng.randf_range(40, 90)), "r": rng.randf_range(2.0, 3.5), "life": 1.0, "age": 0.0})
		await wait(1)
	var bird := _custom(_draw_b11_firebird, a.position + Vector2(0, -30), {"dir": float(dir), "s": 0.4})
	sfx("roar", 1.5, -2.0)
	flash = 0.4
	for i in 12:
		bird["s"] = 0.4 + i * 0.07
		bird["p"] = a.position + Vector2(dir * i * 1.0, -30.0 - i * 1.5)
		await wait(1)
	var b0: Vector2 = bird["p"]
	var b1 := Vector2(d.position.x + dir * 60.0, _mid(d).y - 4.0)
	var through := false
	sfx("fire", 1.0)
	for i in 14:
		var k := (i + 1) / 14.0
		bird["p"] = b0.lerp(b1, k)
		if i % 2 == 0:
			fx.append({"type": "ember", "p": bird["p"] + Vector2(-dir * 20, rng.randf_range(-6, 6)), "v": Vector2(-dir * 30.0, -rng.randf_range(10, 40)), "r": 3.0, "life": 1.0, "age": 0.0})
		if not through and (bird["p"].x - d.position.x) * dir >= -6.0:
			through = true
			impact(a, d, true)
			shake = 10.0
			flash = 0.4
			d.flash = 1.0
			_spell_fire(d.position, true)
		if through:
			d.reacting = true
			d.set_pose("hurt", {"lean": -24})
		await wait(1)
	if not through:
		impact(a, d, true)
	bird["fade"] = 5.0
	await _stay_hurt(d, 12, {"lean": -20, "crouch": 3})
	a.set_pose("ready")
	await _crit_end(a, d)


## A ring of fire at p, "r" across, thinning as it spreads.
func _draw_b11_nova(L: CanvasItem, e: Dictionary) -> void:
	var a := clampf(e["life"], 0.0, 1.0)
	if a <= 0.0:
		return
	var r: float = e["r"]
	L.draw_arc(e["p"], r, 0.0, TAU, 40, Color(1.0, 0.45, 0.1, 0.6 * a), 6.0)
	L.draw_arc(e["p"], r, 0.0, TAU, 40, Color(1.0, 0.9, 0.5, a), 2.0)
	L.draw_circle(e["p"], r * 0.6, Color(1.0, 0.8, 0.4, 0.15 * a))


## Phoenix close critical: it wraps its wings round itself and glows white-hot, embers
## streaming in; then it flings them open, and a ring of fire blasts out over the foe.
func anim_pyre_nova(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _b8_step_in(a, d, 24.0, 8, "run")
	sfx("fire", 0.6)
	for i in 18:
		a.set_pose("ready", {"fold": true, "blaze": 0.3 + i * 0.04, "tilt": -4.0})
		a.flash = 0.5 if i % 6 < 2 else 0.0
		var c := a.position + Vector2(0, -24)
		var from := c + Vector2.from_angle(rng.randf() * TAU) * 22.0
		fx.append({"type": "ember", "p": from, "v": (c - from) * 4.0, "r": 2.5, "life": 1.0, "age": 0.0})
		await wait(1)
	a.flash = 0.0
	a.set_pose("slash", {"wing": 1.0, "blaze": 1.0, "talon": 0.0, "beak": 1.0})
	sfx("boom", 1.1)
	flash = 0.6
	var ctr := a.position + Vector2(0, -24)
	var nova := _custom(_draw_b11_nova, ctr, {"r": 4.0})
	var hit := false
	for i in 12:
		nova["r"] = 4.0 + i * 6.0
		if not hit and nova["r"] >= absf(d.position.x - a.position.x) - 4.0:
			hit = true
			impact(a, d, true)
			shake = 10.0
			_spell_fire(d.position, true)
		await wait(1)
	if not hit:
		impact(a, d, true)
	nova["fade"] = 5.0
	a.set_pose("ready")
	await _skid(d, dir * (6.0 if _hefty(d) else 18.0), 14, {"lean": -26})
	await _crit_end(a, d)


# ---- batch 12: the animals ----

## What kind of blow each beast strikes with (see _b12_strike): batch 12, the batch 13 tanuki
## and nekomata, the batch 14 giants that bite, gore or claw, the batch 15 mushroom's cap butt,
## and the batch 17 sludge monster's fist of goo.
const B12_BLOW := {"giantrat": "bite", "shark": "bite", "hippo": "bite", "killerrabbit": "bite", "lion": "claw",
	"manticore": "sting", "giantscorpion": "sting", "jellyfish": "sting", "rhino": "gore", "boar": "gore",
	"mammoth": "gore", "kangaroo": "punch", "tanuki": "bite", "nekomata": "claw",
	"kaiju": "bite", "tarrasque": "bite", "sandworm": "bite", "dracolich": "bite", "behemoth": "gore", "fiend": "claw",
	"mushroom": "gore", "lindworm": "bite", "eldritch": "claw", "sludge": "punch",
	"cactus": "punch", "seaserpent": "bite", "chimera": "claw"}


## Where the tip of a's weapon (its mouth, horn, sting or glove) is on screen.
func _b12_tip(a: Fighter) -> Vector2:
	return a.position + Vector2(a.facing * a._tip.x, a._tip.y) * Fighter.S * a.size


## A batch 12 beast's basic blow, by its kind in B12_BLOW, made like the old beasts' (the
## tiger's _downstrike, the ox's _ox_gore): a wind-up pose, then straight into the blow
## with a swipe, a streak or a bite, held there. From low, a rising one.
func _b12_strike(a: Fighter, d: Fighter, outcome: String) -> void:
	var dir := a.facing
	var kind: String = B12_BLOW.get(a.cls, "bite")
	var rising := a.stance == "low"
	var windup: int = {"neutral": 8, "dodged": 6, "high": 3}.get(a.stance, 8)
	if rising:
		windup = 4
	if kind == "gore" and not rising:
		windup += 1
	var wind := "lowwind" if rising or kind == "gore" else ("thrust_wind" if kind == "sting" else "windup")
	var blow := "slash_up" if rising else ("thrust" if kind in ["sting", "bite"] else "slash")
	a.set_pose(wind)
	if kind == "gore" and not rising:
		_dust(a.position + Vector2(dir * 6, 0))
	if outcome == "miss":
		_dodge(d, _away(a, d))
	await wait(windup)
	a.set_pose(blow)
	var at := Vector2(d.position.x - dir * 6.0, _mid(d).y)
	match kind:
		"claw":
			_arc(a, 80 if rising else -110, -90 if rising else 70, 24, Color.WHITE)
		"gore":
			if rising:
				_arc(a, 70, -80, 24, Color.WHITE)
			else:
				_streak_fx(at, 24.0)
		"sting":
			_arc(a, -150, 30, 26, Color(0.85, 1.0, 0.7))
		"punch":
			_streak_fx(at, 16.0)
		_:
			if rising:
				_arc(a, 70, -70, 20, Color.WHITE)
	if outcome != "miss":
		match kind:
			"bite":
				_bite_fx(d)
			"claw":
				fx.append({"type": "claw", "p": _mid(d), "d": Vector2(dir * 0.4, -1.0 if rising else 1.0).normalized(), "life": 1.0, "age": 0.0})
			"sting":
				_venom(_mid(d), 6)
		impact(a, d, false)
	a.stance = "high" if rising else "low"
	await wait(14)


## A hopper's run-up (the killer rabbit, the kangaroo): bound after bound to x.
func _b12_hop_in(a: Fighter, x: float) -> void:
	var far := 22.0 if a.cls == "kangaroo" else 16.0
	while absf(x - a.position.x) > 0.5:
		var xs := a.position.x
		var xe := move_toward(xs, x, far)
		a.set_pose("jump")
		for i in 9:
			var k := (i + 1) / 9.0
			a.position = Vector2(lerpf(xs, xe, k), GROUND - sin(k * PI) * 8.0)
			await wait(1)
		a.position.y = GROUND
		_dust(a.position)
		a.set_pose("ready")
		await wait(2)


## The foe flung up "high" px and dropped again, over "frames", in the hurt pose; someone too
## big to lift only rocks back.
func _b12_fling(d: Fighter, high: float, frames: int) -> void:
	d.reacting = true
	if _hefty(d):
		await _stay_hurt(d, frames / 2, {"lean": -22})
		return
	for i in frames:
		var k := (i + 1.0) / frames
		d.position.y = GROUND - sin(k * PI) * high
		d.set_pose("hurt", {"lean": -30})
		await wait(1)
	d.position.y = GROUND
	_dust(d.position)
	shake = 4.0


## A rush along the ground to stop at x, "sp" px a frame, in pose n, leaving afterimages.
func _b12_rush(a: Fighter, x: float, sp: float, n: String, extra: Dictionary = {}) -> void:
	a.trail = true
	var k := 0
	while absf(x - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, x, sp)
		a.set_pose(n, extra)
		if k % 3 == 0:
			_dust(a.position)
		k += 1
		await wait(1)
	a.trail = false


# ---- the giant rat ----

## A little rat at p running along "dir", its legs a blur ("k" counts its steps).
func _draw_b12_rat(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var dir: float = e["dir"]
	var a: float = e["life"]
	var k: float = e["k"]
	var bob := -absf(sin(k * 0.8)) * 1.5
	var fur := Color(0.36, 0.31, 0.28, a)
	var pts := PackedVector2Array()
	for i in 8:
		var t := TAU * i / 8.0
		pts.append(p + Vector2(cos(t) * 4.0, sin(t) * 2.2 + bob - 2.6))
	L.draw_colored_polygon(pts, fur)
	L.draw_circle(p + Vector2(dir * 4.0, bob - 3.0), 1.8, fur)
	L.draw_line(p + Vector2(dir * 5.0, bob - 3.0), p + Vector2(dir * 7.2, bob - 2.4), fur, 1.2)
	L.draw_line(p + Vector2(-dir * 3.6, bob - 2.2), p + Vector2(-dir * 9.0, bob - 3.0 + sin(k)), Color(0.85, 0.6, 0.6, a), 0.8)
	L.draw_circle(p + Vector2(dir * 4.8, bob - 3.6), 0.6, Color(1.0, 0.2, 0.15, a))


## Giant rat far critical: it squeals, and a pack of rats pours out round it and over the
## foe, biting as they go; it leaps in after them and sinks its own teeth in.
func anim_plague_swarm(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready")
	sfx("dark", 1.8, -4.0)
	var rats: Array = []
	for i in 8:
		rats.append(_custom(_draw_b12_rat, Vector2(a.position.x - dir * rng.randf_range(0.0, 24.0), GROUND + rng.randf_range(-3.0, 3.0)),
			{"dir": float(dir), "k": float(i), "sp": rng.randf_range(4.5, 5.5)}))
	var bites := 0
	for f in 60:
		var lead := -INF
		for r: Dictionary in rats:
			r["p"].x += dir * r["sp"]
			r["k"] += 1.0
			lead = maxf(lead, (r["p"].x - d.position.x) * dir)
		if bites < 3 and lead > -4.0 + bites * 14.0:
			bites += 1
			_light_hit(a, d)
			_bite_fx(d)
			d.reacting = true
			d.set_pose("hurt", {"lean": -10, "crouch": 2})
		if bites >= 3:
			break
		await wait(1)
	for r: Dictionary in rats:
		r["fade"] = 4.0
	var x := clampf(d.position.x - dir * _reach(a, d), 16.0, W - 16.0)
	a.trail = true
	await _spring_to(a, x, 10.0, 10)
	a.trail = false
	a.set_pose("thrust", {"maw": 1.0})
	_bite_fx(d)
	impact(a, d, true)
	shake = 6.0
	_burst(_mid(d), 12, Color(0.8, 0.1, 0.15), Color(0.55, 0.8, 0.3), 110.0)
	await _skid(d, dir * (4.0 if _hefty(d) else 10.0), 10, {"lean": -20})
	await _crit_end(a, d)


## Giant rat close critical: it fastens on and gnaws, three quick bites, then wrenches its
## head up and tears free.
func anim_gnaw(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _b8_step_in(a, d, a.reach, 8, "run")
	d.reacting = true
	for k in 3:
		a.set_pose("thrust", {"maw": 1.0, "lunge": 8})
		await wait(3)
		a.set_pose("thrust", {"maw": 0.1, "lunge": 9})
		_bite_fx(d)
		_light_hit(a, d)
		sfx("swing", 1.8, -6.0)
		d.set_pose("hurt", {"lean": -8 - k * 4, "crouch": 2})
		await wait(4)
	a.set_pose("slash_up", {"maw": 0.2, "toss": 1.0})
	impact(a, d, true)
	shake = 6.0
	_burst(_mid(d), 12, Color(0.8, 0.1, 0.15), Color(0.5, 0.0, 0.05), 110.0)
	await _skid(d, dir * (3.0 if _hefty(d) else 8.0), 10, {"lean": -22})
	await _crit_end(a, d)


# ---- the shark ----

## A dorsal fin cutting along the ground at p, a wake of water behind it ("k" counts frames).
func _draw_b12_fin(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var dir: float = e["dir"]
	var a: float = e["life"]
	var k: float = e["k"]
	L.draw_line(p + Vector2(-dir * 26.0, 1.0), p + Vector2(dir * 4.0, 1.0), Color(0.55, 0.8, 1.0, 0.7 * a), 2.0)
	for i in 3:
		var x := -dir * (6.0 + i * 7.0)
		L.draw_line(p + Vector2(x, 0.0), p + Vector2(x - dir * 3.0, -1.6 - absf(sin(k * 0.5 + i))), Color(1, 1, 1, 0.6 * a), 1.0)
	L.draw_colored_polygon(PackedVector2Array([p + Vector2(-dir * 6.0, 0.5), p + Vector2(dir * 3.0, 0.5), p + Vector2(-dir * 4.0, -12.0)]), Color(0.42, 0.49, 0.56, a))


## Shark far critical: it dives out of sight, and only its fin shows, cutting along the
## ground towards the foe; then it bursts up under them, jaws wide.
func anim_blood_in_the_water(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("plunge")
	sfx("whoosh", 0.8, -4.0)
	for i in 8:
		a.alpha = 1.0 - (i + 1) / 8.0
		a.position.y = GROUND + (i + 1) * 1.5
		await wait(1)
	var fin := _custom(_draw_b12_fin, Vector2(a.position.x, GROUND), {"dir": float(dir), "k": 0.0})
	var x1 := d.position.x - dir * 8.0
	while (x1 - fin["p"].x) * dir > 0.0:
		fin["p"].x += dir * 4.5
		fin["k"] += 1.0
		await wait(1)
	fin["fade"] = 8.0
	sfx("water", 1.0)
	_burst(Vector2(d.position.x, GROUND - 2), 16, Color(0.6, 0.85, 1.0), Color(1, 1, 1), 120.0)
	a.position = Vector2(d.position.x - dir * 8.0, GROUND + 10.0)
	a.alpha = 1.0
	a.set_pose("jump", {"maw": 1.0})
	for i in 6:
		a.position.y = GROUND + 10.0 - (i + 1) * 4.0
		await wait(1)
	a.set_pose("slash_up", {"maw": 0.1})
	_bite_fx(d)
	impact(a, d, true)
	shake = 8.0
	_burst(_mid(d), 12, Color(0.85, 0.1, 0.15), Color(0.6, 0.85, 1.0), 120.0)
	_b12_fling(d, 14.0, 16)
	var xe := clampf(d.position.x - dir * _reach(a, d), 16.0, W - 16.0)
	var p0 := a.position
	a.set_pose("ready")
	for i in 16:
		var k := (i + 1) / 16.0
		a.position = Vector2(lerpf(p0.x, xe, k), lerpf(p0.y, GROUND, k * k))
		await wait(1)
	a.position = Vector2(xe, GROUND)
	await wait(2)
	await _crit_end(a, d)


## Shark close critical: it bites and holds, and rolls over and over with the foe in its
## jaws; then it lets go with a shake of the head.
func anim_death_roll(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _b8_step_in(a, d, a.reach, 8, "run")
	a.set_pose("thrust", {"maw": 0.3})
	_bite_fx(d)
	_light_hit(a, d)
	d.reacting = true
	for i in 26:
		var r := TAU * 2.0 * (i + 1) / 26.0
		a.set_pose("thrust", {"roll": r, "maw": 0.3})
		d.set_pose("hurt", {"lean": -10 + sin(r) * 14.0})
		if i == 12:
			_light_hit(a, d)
		if i % 4 == 0:
			fx.append({"type": "spark", "p": _b12_tip(a), "v": Vector2(rng.randf_range(-60, 60), -rng.randf_range(30, 90)), "col": Color(0.6, 0.85, 1.0), "life": 1.0, "age": 0.0})
		await wait(1)
	a.set_pose("slash_up", {"maw": 1.0})
	impact(a, d, true)
	shake = 8.0
	_burst(_mid(d), 14, Color(0.85, 0.1, 0.15), Color(0.6, 0.85, 1.0), 120.0)
	await _skid(d, dir * (4.0 if _hefty(d) else 14.0), 12, {"lean": -22})
	a.set_pose("ready")
	await _crit_end(a, d)


# ---- the mammoth ----

## Mammoth far critical: it rears and trumpets, and the ground shakes; then it charges
## the length of the field, tusks low, and runs the foe down.
func anim_stampede(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready")
	sfx("roar", 0.7)
	for i in 18:
		if i % 6 == 0:
			_dust(a.position + Vector2(dir * 10, 0))
			shake = 3.0
		await wait(1)
	var x := clampf(d.position.x - dir * _reach(a, d), 16.0, W - 16.0)
	await _b12_rush(a, x, 6.0, "charge")
	a.set_pose("slash")
	_sparks(_mid(d), dir, 10)
	impact(a, d, true)
	shake = 12.0
	_dust(d.position)
	await _skid(d, dir * (8.0 if _hefty(d) else 22.0), 14, {"lean": -26})
	await _crit_end(a, d)


## Mammoth close critical: it gets its tusks under the foe and heaves its head up, and
## the foe goes up off the ground with it and comes down hard.
func anim_tusk_heave(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready")
	sfx("roar", 0.8, -6.0)
	await wait(10)
	await _b8_step_in(a, d, a.reach, 10, "run")
	a.set_pose("lowwind")
	sfx("whoosh", 0.7, -4.0)
	await wait(14)
	a.set_pose("slash_up", {"trunk": 1.0})
	impact(a, d, true)
	shake = 8.0
	_sparks(_mid(d), dir, 8)
	await _b12_fling(d, 26.0, 22)
	shake = 8.0
	await _skid(d, dir * 6.0, 8, {"lean": -24})
	await _crit_end(a, d)


# ---- the giant scorpion ----

## Giant scorpion far critical: it digs itself into the ground, and a ridge of earth
## races to the foe; it bursts up in front of them, sting first.
func anim_burrow_strike(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crouch_low")
	for i in 10:
		a.alpha = 1.0 - (i + 1) / 10.0
		a.position.y = GROUND + (i + 1) * 0.8
		if i % 3 == 0:
			_dust(Vector2(a.position.x + rng.randf_range(-8, 8), GROUND))
		await wait(1)
	var x := clampf(d.position.x - dir * _reach(a, d), 16.0, W - 16.0)
	var k := 0
	while absf(x - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, x, 5.0)
		if k % 2 == 0:
			_dust(Vector2(a.position.x, GROUND))
		if k % 6 == 0:
			shake = 2.0
		k += 1
		await wait(1)
	a.position.y = GROUND + 6.0
	a.alpha = 1.0
	a.set_pose("thrust")
	for i in 3:
		a.position.y = GROUND + 6.0 - (i + 1) * 2.0
		_dust(Vector2(a.position.x + rng.randf_range(-10, 10), GROUND))
		await wait(1)
	a.position.y = GROUND
	_venom(_mid(d), 10)
	impact(a, d, true)
	shake = 8.0
	await _b12_fling(d, 10.0, 12)
	await _skid(d, dir * (4.0 if _hefty(d) else 8.0), 8, {"lean": -20})
	await _crit_end(a, d)


## Giant scorpion close critical: both pincers clamp on the foe and hold them fast; the
## tail comes over its back and drives the sting in.
func anim_pincer_and_sting(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _b8_step_in(a, d, a.reach, 8, "run")
	a.set_pose("windup")
	await wait(6)
	a.set_pose("slash", {"pinch": 0.0})
	_light_hit(a, d)
	sfx("swing", 1.6, -4.0)
	d.reacting = true
	for i in 16:
		d.set_pose("hurt", {"lean": -6, "crouch": 2})
		a.set_pose("slash", {"pinch": 0.0, "sting": (i + 1) / 16.0 * 0.5})
		await wait(1)
	a.set_pose("thrust", {"reach": 1.0, "pinch": 0.0})
	_venom(_mid(d), 12)
	impact(a, d, true)
	shake = 7.0
	_burst(_mid(d), 10, Color(0.55, 1.0, 0.3), Color(0.3, 0.6, 0.1), 100.0)
	await _stay_hurt(d, 10, {"lean": -20, "crouch": 3})
	await _skid(d, dir * (3.0 if _hefty(d) else 8.0), 8, {"lean": -20})
	await _crit_end(a, d)


# ---- the lion ----

## Lion far critical: it roars, and the roar rolls across the field and staggers the foe;
## then it bounds after it and comes down on them, claws out.
func anim_kings_roar(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready")
	sfx("roar", 1.0)
	shake = 4.0
	var col := Color(1.0, 0.85, 0.45)
	for k in 2:
		var ring := _custom(_draw_b11_sonar, _b12_tip(a), {"v": Vector2(dir * 420.0, 0), "col": col, "dir": float(dir)})
		while (d.position.x - ring["p"].x) * dir > 6.0:
			await wait(1)
		ring["fade"] = 6.0
		ring["v"] = Vector2.ZERO
		if k == 1:
			_light_hit(a, d)
			d.reacting = true
			d.set_pose("hurt", {"lean": -14})
		else:
			await wait(3)
	var x := clampf(d.position.x - dir * _reach(a, d), 16.0, W - 16.0)
	a.trail = true
	var xs := a.position.x
	for i in 12:
		var f := (i + 1) / 12.0
		a.position = Vector2(lerpf(xs, x, f), GROUND - sin(f * PI) * 16.0)
		a.set_pose("plunge" if f > 0.5 else "jump")
		await wait(1)
	a.position.y = GROUND
	a.trail = false
	a.set_pose("slash")
	for k in 2:
		fx.append({"type": "claw", "p": _mid(d) + Vector2(dir * (k * 4 - 2), 0), "d": Vector2(dir * 0.4, 1).normalized(), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	shake = 9.0
	_dust(a.position)
	await _skid(d, dir * (5.0 if _hefty(d) else 14.0), 12, {"lean": -24})
	await _crit_end(a, d)


## Lion close critical: it rears up and mauls: a swipe of one paw, a swipe of the other,
## and then the jaws.
func anim_maul(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _b8_step_in(a, d, a.reach, 8, "run")
	d.reacting = true
	for k in 2:
		a.set_pose("windup", {"rise": 0.6})
		await wait(6)
		a.set_pose("slash", {"rise": 0.2})
		fx.append({"type": "claw", "p": _mid(d), "d": Vector2(dir * 0.4, 1.0 if k == 0 else -1.0).normalized(), "life": 1.0, "age": 0.0})
		_light_hit(a, d)
		sfx("swing", 1.2, -4.0)
		d.set_pose("hurt", {"lean": -10 - k * 6})
		await wait(6)
	a.set_pose("windup", {"maw": 1.0, "rise": 0.3})
	await wait(5)
	a.set_pose("thrust", {"maw": 0.2, "lunge": 9})
	_bite_fx(d)
	impact(a, d, true)
	shake = 8.0
	sfx("roar", 1.2, -6.0)
	_burst(_mid(d), 12, Color(0.85, 0.1, 0.15), Color(1.0, 0.8, 0.4), 110.0)
	await _skid(d, dir * (4.0 if _hefty(d) else 10.0), 10, {"lean": -22})
	await _crit_end(a, d)


# ---- the killer rabbit ----

## Killer rabbit far critical: it sits there, nose twitching; then it crouches, quivers,
## and goes for the throat in one white streak.
func anim_leap_of_death(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready")
	await wait(10)
	for i in 14:
		a.set_pose("crouch_low", {"lunge": (i % 2) * 0.6, "maw": 0.0})
		await wait(1)
	var p0 := a.position
	var to := Vector2(d.position.x - dir * (6.0 + d.front_pad), _mid(d).y + 8.0)
	a.set_pose("crit_dash")
	a.trail = true
	sfx("whoosh", 1.6)
	for i in 7:
		a.position = p0.lerp(to, (i + 1) / 7.0)
		await wait(1)
	a.trail = false
	a.set_pose("thrust", {"maw": 1.0})
	_bite_fx(d)
	impact(a, d, true)
	shake = 8.0
	_burst(_mid(d), 18, Color(0.9, 0.08, 0.12), Color(0.6, 0.0, 0.05), 140.0)
	_skid(d, dir * (3.0 if _hefty(d) else 8.0), 10, {"lean": -24})
	var xe := clampf(d.position.x - dir * _reach(a, d), 16.0, W - 16.0)
	var q0 := a.position
	a.set_pose("jump")
	for i in 12:
		var k := (i + 1) / 12.0
		a.position = Vector2(lerpf(q0.x, xe, k), lerpf(q0.y, GROUND, k) - sin(k * PI) * 6.0)
		await wait(1)
	a.position = Vector2(xe, GROUND)
	a.set_pose("ready", {"maw": 0.6})
	await _crit_end(a, d)


## Killer rabbit close critical: it bounces at the foe again and again, biting high and
## low, too fast to follow; the last bite goes deep.
func anim_frenzy(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var x0 := clampf(d.position.x - dir * _reach(a, d), 16.0, W - 16.0)
	await _b12_hop_in(a, x0)
	d.reacting = true
	var heights := [16.0, 4.0, 24.0]
	for k in 3:
		var p0 := Vector2(x0, GROUND)
		var to := Vector2(d.position.x - dir * (4.0 + d.front_pad), GROUND - heights[k])
		a.set_pose("charge")
		for i in 4:
			a.position = p0.lerp(to, (i + 1) / 4.0)
			await wait(1)
		a.set_pose("thrust", {"maw": 1.0})
		_bite_fx(d)
		_light_hit(a, d)
		d.reacting = true
		d.set_pose("hurt", {"lean": -8 - k * 4})
		for i in 4:
			a.position = to.lerp(p0, (i + 1) / 4.0)
			await wait(1)
	a.set_pose("crit_dash")
	var to2 := Vector2(d.position.x - dir * (6.0 + d.front_pad), _mid(d).y + 6.0)
	for i in 4:
		a.position = Vector2(x0, GROUND).lerp(to2, (i + 1) / 4.0)
		await wait(1)
	a.set_pose("thrust", {"maw": 1.0})
	_bite_fx(d)
	impact(a, d, true)
	shake = 7.0
	_burst(_mid(d), 16, Color(0.9, 0.08, 0.12), Color(0.6, 0.0, 0.05), 130.0)
	var q0 := a.position
	for i in 8:
		var k := (i + 1) / 8.0
		a.position = Vector2(lerpf(q0.x, x0, k), lerpf(q0.y, GROUND, k))
		await wait(1)
	a.position = Vector2(x0, GROUND)
	a.set_pose("ready", {"maw": 0.6})
	await _stay_hurt(d, 6, {"lean": -20})
	await _crit_end(a, d)


# ---- the rhino ----

## Rhino far critical: it lowers its head and paws the ground, once, twice; then it
## charges, and nothing stops it.
func anim_living_ram(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	for k in 2:
		a.set_pose("lowwind", {"lunge": -2})
		await wait(5)
		a.set_pose("lowwind", {"lunge": 0})
		_dust(a.position + Vector2(dir * 8, 0))
		await wait(5)
	var x := clampf(d.position.x - dir * _reach(a, d), 16.0, W - 16.0)
	await _b12_rush(a, x, 7.0, "charge")
	a.set_pose("slash")
	_sparks(_mid(d), dir, 10)
	impact(a, d, true)
	shake = 12.0
	await _b12_fling(d, 8.0, 10)
	await _skid(d, dir * (8.0 if _hefty(d) else 24.0), 14, {"lean": -28})
	await _crit_end(a, d)


## Rhino close critical: it shoves the foe back with the horn, and again, and on the third
## it hooks the horn under them and tosses its head.
func anim_horn_hook(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _b8_step_in(a, d, a.reach, 8, "run")
	for k in 2:
		a.set_pose("lowwind")
		await wait(6)
		a.set_pose("slash")
		_sparks(_mid(d), dir, 4)
		_light_hit(a, d)
		await _skid(d, dir * (2.0 if _hefty(d) else 5.0), 4, {"lean": -12})
		await _b8_step_in(a, d, a.reach, 4, "run")
	a.set_pose("lowwind", {"sink": 3.0})
	await wait(6)
	a.set_pose("slash_up")
	impact(a, d, true)
	shake = 9.0
	_sparks(_mid(d), dir, 10)
	await _b12_fling(d, 22.0, 18)
	await _skid(d, dir * 6.0, 8, {"lean": -24})
	await _crit_end(a, d)


# ---- the hippo ----

## A wave of water at p, rising behind it and cresting over it, "h" high.
func _draw_b12_wave(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var dir: float = e["dir"]
	var h: float = e["h"]
	var a: float = e["life"]
	var pts := PackedVector2Array()
	pts.append(p + Vector2(-dir * 44.0, 2.0))
	for i in 9:
		var k := i / 8.0
		pts.append(p + Vector2(-dir * lerpf(44.0, -6.0, k), 2.0 - h * sin(k * PI * 0.85) - sin(k * 9.0 + float(e["k"]) * 0.4)))
	pts.append(p + Vector2(dir * 8.0, 2.0))
	for i in range(1, pts.size() - 2):
		var t0 := Vector2(pts[i].x, minf(pts[i].y, p.y + 1.0))
		var t1 := Vector2(pts[i + 1].x, minf(pts[i + 1].y, p.y + 1.0))
		L.draw_colored_polygon(PackedVector2Array([Vector2(t0.x, p.y + 2.0), t0, t1, Vector2(t1.x, p.y + 2.0)]), Color(0.3, 0.55, 0.85, 0.75 * a))
	for i in range(1, pts.size() - 2):
		L.draw_line(pts[i], pts[i + 1], Color(0.85, 0.95, 1.0, 0.8 * a), 1.2)


## Hippo far critical: it opens its jaws wide, and the river comes with it: a wave rises
## under it and carries it the length of the field, and it crashes down on the foe.
func anim_river_surge(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready")
	sfx("water", 0.7)
	var wave := _custom_back(_draw_b12_wave, a.position, {"dir": float(dir), "h": 0.0, "k": 0.0})
	for i in 14:
		wave["h"] = (i + 1) * 1.6
		wave["k"] += 1.0
		await wait(1)
	var x := clampf(d.position.x - dir * _reach(a, d), 16.0, W - 16.0)
	a.set_pose("charge", {"maw": 1.2})
	a.trail = true
	while absf(x - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, x, 6.0)
		a.position.y = GROUND - 8.0
		wave["p"] = Vector2(a.position.x, GROUND)
		wave["k"] += 1.0
		await wait(1)
	a.trail = false
	a.position.y = GROUND
	a.set_pose("thrust", {"maw": 0.0})
	_bite_fx(d)
	impact(a, d, true)
	shake = 10.0
	wave["fade"] = 4.0
	sfx("water", 1.1)
	_burst(_mid(d), 22, Color(0.5, 0.75, 1.0), Color(1, 1, 1), 150.0)
	await _skid(d, dir * (6.0 if _hefty(d) else 18.0), 14, {"lean": -26})
	await _crit_end(a, d)


## Hippo close critical: it yawns, wider and wider, until the foe is looking into a cave
## of tusks; then the jaws slam shut on them.
func anim_crushing_yawn(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _b8_step_in(a, d, a.reach, 8, "run")
	for i in 14:
		a.set_pose("ready", {"maw": (i + 1) / 14.0 * 1.6, "toss": (i + 1) / 14.0 * 0.4})
		await wait(1)
	await wait(18)
	a.set_pose("thrust", {"maw": 0.0, "dip": 0.4})
	_bite_fx(d)
	impact(a, d, true)
	shake = 11.0
	_burst(_mid(d), 14, Color(0.85, 0.1, 0.15), Color(1.0, 0.95, 0.85), 120.0)
	await _stay_hurt(d, 8, {"lean": -24, "crouch": 4})
	await _skid(d, dir * (4.0 if _hefty(d) else 10.0), 10, {"lean": -24})
	await _crit_end(a, d)


# ---- the boar ----

## Boar far critical: its bristles stand up and it snorts and stamps; then it charges in
## head down and rips upward with its tusks.
func anim_bristling_charge(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready", {"bristle": 1.0})
	for i in 20:
		if i % 4 == 0:
			_dust(a.position + Vector2(dir * 6, 0))
		await wait(1)
	var x := clampf(d.position.x - dir * _reach(a, d), 16.0, W - 16.0)
	await _b12_rush(a, x, 6.5, "charge", {"bristle": 1.0})
	a.set_pose("slash_up", {"bristle": 1.0})
	_sparks(_mid(d), dir, 10)
	impact(a, d, true)
	shake = 9.0
	await _b12_fling(d, 12.0, 12)
	await _skid(d, dir * (5.0 if _hefty(d) else 16.0), 12, {"lean": -24})
	await _crit_end(a, d)


## Boar close critical: it thrashes its head from side to side, the tusks slashing high,
## low, high; the last swing rips up through the foe.
func anim_tusk_flurry(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _b8_step_in(a, d, a.reach, 8, "run", {"bristle": 1.0})
	d.reacting = true
	for k in 3:
		a.set_pose("slash" if k % 2 == 0 else "slash_up", {"bristle": 1.0})
		_sparks(_mid(d) + Vector2(0, -4 + (k % 2) * 8), dir, 4)
		_light_hit(a, d)
		sfx("swing", 1.4, -6.0)
		d.reacting = true
		d.set_pose("hurt", {"lean": -8 - k * 3})
		await wait(6)
	a.set_pose("lowwind", {"bristle": 1.0})
	await wait(6)
	a.set_pose("slash_up", {"bristle": 1.0, "lunge": 9})
	impact(a, d, true)
	shake = 8.0
	_burst(_mid(d), 12, Color(0.85, 0.1, 0.15), Color(1.0, 0.95, 0.85), 120.0)
	await _skid(d, dir * (4.0 if _hefty(d) else 12.0), 10, {"lean": -24})
	await _crit_end(a, d)


# ---- the giant jellyfish ----

## Giant jellyfish far critical: its bell glows brighter and brighter, and bolts of
## stinging light crackle down its tentacles and across to the foe; the last is the worst.
func anim_living_current(a: Fighter, d: Fighter) -> void:
	await _crit_charge(a)
	var col := Color(0.85, 0.6, 1.0)
	for i in 16:
		a.set_pose("crit_ready", {"glow": (i + 1) / 16.0})
		await wait(1)
	for k in 3:
		a.set_pose("slash", {"glow": 1.0})
		var from := _b12_tip(a)
		var to := _mid(d) + Vector2(rng.randf_range(-3, 3), rng.randf_range(-6, 6))
		var mid := from.lerp(to, 0.5) + Vector2(0, rng.randf_range(-10, 10))
		_custom(_draw_beamline, from, {"q": mid, "w": 1.0 + k * 0.5, "col": col, "fade": 5.0})
		_custom(_draw_beamline, mid, {"q": to, "w": 1.0 + k * 0.5, "col": col, "fade": 5.0})
		sfx("thunder", 1.6 - k * 0.2, -8.0)
		if k < 2:
			_light_hit(a, d)
			d.reacting = true
			d.set_pose("hurt", {"lean": -8 - k * 4})
			await wait(8)
	d.flash = 1.0
	_venom(_mid(d), 10)
	impact(a, d, true)
	shake = 8.0
	_burst(_mid(d), 16, col, Color(1, 1, 1), 130.0)
	await _stay_hurt(d, 12, {"lean": -22, "crouch": 3})
	a.set_pose("ready")
	await _crit_end(a, d)


## Giant jellyfish close critical: it drifts over the foe and wraps them in its tentacles,
## and its bell pulses, once, twice, a sting with each; the third pulse floods them.
func anim_stinging_bloom(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _b8_step_in(a, d, a.reach, 10, "run")
	d.reacting = true
	for k in 3:
		for i in 6:
			a.set_pose("thrust", {"pulse": (i + 1) / 6.0, "glow": (i + 1) / 6.0})
			d.set_pose("hurt", {"lean": -6, "crouch": 2})
			await wait(1)
		a.set_pose("thrust", {"pulse": 0.0, "glow": 1.0})
		if k < 2:
			_light_hit(a, d)
			d.reacting = true
			_venom(_mid(d), 4)
			await wait(4)
	_venom(_mid(d), 14)
	impact(a, d, true)
	shake = 7.0
	_burst(_mid(d), 14, Color(0.85, 0.6, 1.0), Color(0.55, 1.0, 0.4), 110.0)
	await _stay_hurt(d, 8, {"lean": -20, "crouch": 3})
	await _skid(d, dir * (3.0 if _hefty(d) else 8.0), 8, {"lean": -20})
	await _crit_end(a, d)


# ---- the manticore ----

## A tail spike flying at p along "v": a dark barb on a pale shaft.
func _draw_b12_spike(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var v: Vector2 = (e["v"] as Vector2).normalized()
	var a: float = e["life"]
	L.draw_line(p - v * 14.0, p, Color(0.07, 0.04, 0.1, a), 3.2)
	L.draw_line(p - v * 13.0, p, Color(0.9, 0.82, 0.6, a), 1.8)
	L.draw_colored_polygon(PackedVector2Array([p + v * 5.0, p + v.orthogonal() * 2.2, p - v.orthogonal() * 2.2]), Color(0.15, 0.08, 0.08, a))
	L.draw_line(p - v * 14.0, p - v * 20.0, Color(1.0, 0.85, 0.6, 0.4 * a), 1.0)


## Manticore far critical: it spreads its wings and whips its tail over, and the spikes on
## it fly, one, two, three, into the foe.
func anim_stinger_volley(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready")
	sfx("roar", 1.1, -4.0)
	await wait(10)
	for k in 3:
		a.set_pose("thrust_wind", {"spread": 1.0})
		await wait(4)
		a.set_pose("thrust", {"spread": 1.0})
		sfx("whoosh", 1.6, -4.0)
		var from := _b12_tip(a)
		var to := _mid(d) + Vector2(0, -4 + k * 4)
		var sp := _custom(_draw_b12_spike, from, {"v": to - from})
		for i in 6:
			sp["p"] = from.lerp(to, (i + 1) / 6.0)
			await wait(1)
		sp["fade"] = 6.0
		if k < 2:
			_light_hit(a, d)
			d.reacting = true
			d.set_pose("hurt", {"lean": -8 - k * 4})
	_venom(_mid(d), 10)
	impact(a, d, true)
	shake = 8.0
	await _skid(d, dir * (4.0 if _hefty(d) else 12.0), 12, {"lean": -24})
	a.set_pose("ready")
	await _crit_end(a, d)


## Manticore close critical: it springs on the foe and pins them under its claws; the
## scorpion tail arches over its head and stings.
func anim_venom_pounce(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crouch_low", {"spread": 0.6, "sting": 0.3})
	await wait(10)
	var x := clampf(d.position.x - dir * _reach(a, d), 16.0, W - 16.0)
	await _spring_to(a, x, 12.0, 10)
	a.set_pose("slash", {"spread": 0.8})
	fx.append({"type": "claw", "p": _mid(d), "d": Vector2(dir * 0.4, 1).normalized(), "life": 1.0, "age": 0.0})
	_light_hit(a, d)
	d.reacting = true
	for i in 12:
		a.set_pose("slash", {"spread": 0.8, "sting": (i + 1) / 12.0 * 0.6})
		d.set_pose("hurt", {"lean": -10, "crouch": 3})
		await wait(1)
	a.set_pose("thrust", {"spread": 1.0})
	_venom(_mid(d), 14)
	impact(a, d, true)
	shake = 8.0
	_burst(_mid(d), 12, Color(0.55, 1.0, 0.3), Color(0.85, 0.1, 0.15), 110.0)
	await _skid(d, dir * (4.0 if _hefty(d) else 10.0), 10, {"lean": -22})
	await _crit_end(a, d)


# ---- the kangaroo ----

## Kangaroo far critical: it comes across the field in great bounds, each higher than the
## last, and the last one ends in both feet driven into the foe.
func anim_bounding_blitz(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var x := clampf(d.position.x - dir * _reach(a, d), 16.0, W - 16.0)
	var xs := a.position.x
	for k in 2:
		var h0 := a.position.x
		var h1 := lerpf(xs, x - dir * 14.0, (k + 1.0) / 2.0)
		a.set_pose("jump")
		for i in 10:
			var f := (i + 1) / 10.0
			a.position = Vector2(lerpf(h0, h1, f), GROUND - sin(f * PI) * (10.0 + k * 6.0))
			await wait(1)
		a.position.y = GROUND
		_dust(a.position)
		await wait(2)
	var p0 := a.position.x
	a.trail = true
	for i in 10:
		var f := (i + 1) / 10.0
		a.position = Vector2(lerpf(p0, x, f), GROUND - sin(f * PI * 0.5) * 12.0)
		a.set_pose("plunge" if f > 0.4 else "jump")
		await wait(1)
	a.trail = false
	_sparks(_mid(d), dir, 10)
	impact(a, d, true)
	shake = 9.0
	_skid(d, dir * (6.0 if _hefty(d) else 20.0), 14, {"lean": -26})
	var y0 := a.position.y
	for i in 8:
		a.position.y = lerpf(y0, GROUND, (i + 1) / 8.0)
		await wait(1)
	_dust(a.position)
	a.set_pose("ready")
	await wait(6)
	await _crit_end(a, d)


## Kangaroo close critical: a jab, a cross, and then it sits back on its tail and kicks
## the foe away with both feet.
func anim_one_two_kick(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _b8_step_in(a, d, a.reach, 8, "run")
	d.reacting = true
	a.set_pose("slash")
	_sparks(_mid(d), dir, 4)
	_light_hit(a, d)
	d.reacting = true
	d.set_pose("hurt", {"lean": -8})
	await wait(7)
	a.set_pose("slash_up")
	_sparks(_mid(d), dir, 4)
	_light_hit(a, d)
	d.reacting = true
	d.set_pose("hurt", {"lean": -14})
	await wait(7)
	a.set_pose("thrust_wind")
	await wait(6)
	a.set_pose("thrust")
	_sparks(_mid(d), dir, 10)
	impact(a, d, true)
	shake = 9.0
	await _skid(d, dir * (6.0 if _hefty(d) else 20.0), 14, {"lean": -26})
	await _crit_end(a, d)


# ---- batch 13: beast-folk and smallfolk ----

## A point of a's figure (px, facing right, feet at 0) on screen.
func _b13_pt(a: Fighter, v: Vector2) -> Vector2:
	return a.position + Vector2(a.facing * v.x, v.y) * Fighter.S * a.size


## A batch 13 caster's turn (the kyubi, the reptilian, the gnome witch): its own spell for a
## plain hit or a miss, its critical for a crit (the charge-up has already played).
func _b13_cast(a: Fighter, d: Fighter, outcome: String) -> void:
	if outcome == "crit":
		await _ranged_crit(a, d)
		return
	var col: Color = a.pal["glow"]
	var dir := a.facing
	a.set_pose("cast")
	sfx("cast")
	a.glint = 0.8
	if a.cls != "kyubi":
		fx.append({"type": "circle", "p": a.position, "col": col, "life": 1.0, "age": 0.0})
	await wait(12)
	a.set_pose("cast_up")
	await wait(1)
	var tp := _mid(d)
	if outcome == "miss":
		_dodge(d, _away(a, d))
	match a.cls:
		"kyubi":
			# a wisp of foxfire spat from the jaws
			sfx("fire", 1.3, -4.0)
			var from := _whip_tip(a)
			var w := {"type": "foxfire", "p": from, "col": col, "hold": true, "s": 1.2, "life": 1.0, "age": 0.0}
			fx.append(w)
			for i in 14:
				var k := (i + 1) / 14.0
				w["p"] = from.lerp(tp, k) + Vector2(0, -sin(k * PI) * 8.0)
				if i % 2 == 0:
					_embers(w["p"], 1, 2.0, col)
				await wait(1)
			w["life"] = 0.0
			_burst(tp, 12, col, Color.WHITE, 110.0)
		"reptilian":
			# a stone torn out of the ground in front of it, lifted, and flung
			var rp := a.position + Vector2(dir * 12.0, 0.0)
			fx.append({"type": "circle", "p": rp, "col": col, "life": 1.0, "age": 0.0})
			_dust(rp)
			sfx("thud", 1.2, -4.0)
			var r := {"type": "stone", "p": rp + Vector2(0, -2), "r": 3.0, "life": 1.0, "age": 0.01}
			fx.append(r)
			var top := rp + Vector2(0, -30)
			for i in 6:
				r["p"] = (rp + Vector2(0, -2)).lerp(top, (i + 1) / 6.0)
				_b13_mote(a, Vector2(r["p"]))
				await wait(1)
			sfx("throw", 0.9)
			for i in 10:
				r["p"] = top.lerp(tp, (i + 1) / 10.0)
				await wait(1)
			r["life"] = 0.0
			sfx("thud", 0.9)
			_burst(tp, 10, Color(0.6, 0.57, 0.52), col, 110.0)
		_:
			# a green hex, wobbling through the air
			sfx("dark", 1.5, -2.0)
			var from := _whip_tip(a)
			var e := _custom(_draw_b13_hex, from, {"col": col})
			for i in 14:
				var k := (i + 1) / 14.0
				e["p"] = from.lerp(tp, k) + Vector2(0, sin(k * TAU * 1.5) * 4.0)
				await wait(1)
			e["life"] = 0.0
			_burst(tp, 10, col, Color(0.35, 0.1, 0.45), 100.0)
	if outcome != "miss":
		impact(a, d, false)
	await wait(14)
	a.set_pose("ready")
	await wait(4)


## A mote of a caster's own light drifting up off p.
func _b13_mote(a: Fighter, p: Vector2) -> void:
	fx.append({"type": "spark", "p": p + Vector2(rng.randf_range(-6, 6), rng.randf_range(-4, 4)),
		"v": Vector2(rng.randf_range(-20, 20), -rng.randf_range(20, 50)), "col": a.pal["glow"], "life": 1.0, "age": 0.0})


## A hex: a green orb with a dark heart, three sparks circling it.
func _draw_b13_hex(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var c: Color = e["col"]
	var a := clampf(e["life"], 0.0, 1.0)
	var g: float = e["age"]
	L.draw_circle(p, 5.0, Color(c.r, c.g, c.b, 0.25 * a))
	L.draw_circle(p, 2.6, Color(c.r, c.g, c.b, a))
	L.draw_circle(p, 1.2, Color(0.25, 0.08, 0.3, a))
	for k in 3:
		var q := p + Vector2.from_angle(g * 14.0 + k * TAU / 3.0) * 4.4
		L.draw_circle(q, 0.8, Color(0.9, 1.0, 0.8, a))


## Tanuki dodge: the kitsune's trick (_fox_dodge) done with leaf-craft. A puff of smoke, only a
## leaf drifting down where it stood, and the tanuki back on its feet a few steps away. The
## second (while holding the first): the tanuki itself becomes the leaf, which the blow's wind
## blows further back, and it turns back into the tanuki where the leaf lands.
func _b13_leaf_dodge(d: Fighter, away: int) -> void:
	var second := d.dodge_held == 1
	d.reacting = true
	var p0 := d.position
	_text_pop("MISS", p0 + Vector2(-8, -48))
	_smoke_puff(p0 + Vector2(0, -10), 8)
	sfx("wind", 1.6, -6.0)
	d.alpha = 0.0
	var leaf := _custom(_draw_b13_leaf, p0 + Vector2(0, -18), {"k": 0.0, "col": d.pal.get("leaf", Color(0.35, 0.66, 0.23))})
	d.position.x = clampf(p0.x + away * (18.0 if second else 26.0), 20.0, W - 20.0)
	for i in 14:
		if second:
			# the leaf flutters across to where the tanuki will be
			var k := (i + 1) / 14.0
			leaf["p"] = Vector2(lerpf(p0.x, d.position.x, k) + sin(i * 0.7) * 1.5, p0.y - 18.0 + k * 12.0)
		else:
			leaf["p"] += Vector2(sin(i * 0.7) * 0.9, 0.8)
		leaf["k"] = float(leaf["k"]) + 1.0
		await wait(1)
	leaf["fade"] = 4.0
	d.set_pose("dodge2" if second else "dodge")
	var p: Dictionary = d.pose
	_smoke_puff(d.position + Vector2(0, -10), 4)
	for i in 5:
		d.alpha = (i + 1) / 5.0
		await wait(1)
	await wait(4)
	_hold_dodge(d, p, 2 if second else 1)
	d.stance = "dodged"
	d.reacting = false


## A leaf, turning as it falls ("k" counts frames).
func _draw_b13_leaf(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var c: Color = e["col"]
	c.a = clampf(e["life"], 0.0, 1.0)
	var r := sin(float(e["k"]) * 0.4) * 0.9
	var u := Vector2.from_angle(r - PI / 2.0)
	var n := Vector2(u.y, -u.x)
	L.draw_colored_polygon(PackedVector2Array([p - u * 3.0, p + n * 1.6, p + u * 3.0, p - n * 1.6]), c)
	L.draw_line(p - u * 3.4, p + u * 2.6, c.darkened(0.35), 0.5)


# ---- the kyubi ----

## A fox's head of flame, "s" big, facing "dir", its jaw opened by "maw".
func _draw_b13_foxhead(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var c: Color = e["col"]
	var a := clampf(e["life"], 0.0, 1.0)
	var s: float = e["s"] * 9.0
	var dr: float = e["dir"]
	var mw: float = e["maw"]
	var fl := sin(float(e["age"]) * 20.0) * 0.08
	var P := func(x: float, y: float) -> Vector2: return p + Vector2(dr * x, y) * s
	L.draw_circle(p, s * 1.9, Color(c.r, c.g, c.b, 0.18 * a))
	# flames streaming back off the head
	for k in 5:
		var y := -0.8 + k * 0.45
		L.draw_colored_polygon(PackedVector2Array([P.call(-0.6, y - 0.25), P.call(-0.6, y + 0.25), P.call(-1.9 - fl * 4.0 - (k % 2) * 0.5, y + 0.1)]), Color(c.r, c.g, c.b, 0.7 * a))
	# the skull and the upper jaw
	L.draw_colored_polygon(PackedVector2Array([P.call(-0.8, -0.2), P.call(-0.4, -0.9), P.call(0.4, -0.9), P.call(1.7, -0.1), P.call(1.8, 0.2 + fl), P.call(0.2, 0.3), P.call(-0.8, 0.6)]), Color(c.r, c.g, c.b, a))
	# the lower jaw, dropped
	var j0: Vector2 = P.call(0.0, 0.3)
	var jd := Vector2(dr, 0.0).rotated(dr * mw * 0.6)
	L.draw_colored_polygon(PackedVector2Array([j0, j0 + jd * s * 1.5, j0 + jd * s * 1.4 + Vector2(0, s * 0.3), j0 + Vector2(-dr * s * 0.5, s * 0.4)]), Color(c.r, c.g, c.b, a))
	# the ears
	for k in 2:
		var x := -0.3 - k * 0.5
		L.draw_colored_polygon(PackedVector2Array([P.call(x, -0.7), P.call(x - 0.2, -1.8), P.call(x + 0.4, -0.8)]), Color(c.r, c.g, c.b, a * (1.0 - k * 0.3)))
	# a white-hot heart and eye
	L.draw_circle(P.call(0.1, -0.1), s * 0.35, Color(0.95, 0.9, 1.0, 0.7 * a))
	L.draw_line(P.call(0.5, -0.45), P.call(0.95, -0.35), Color(1, 1, 1, a), maxf(1.0, s * 0.12))


## Kyubi far critical: the nine tails fan out and a wisp of foxfire kindles at the tip of
## each; they run together over its back into one great fox's head of flame, which opens
## its jaws and flies at the foe.
func anim_ninefold_flame(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var col: Color = a.pal["fire"]
	a.set_pose("crit_ready")
	var wisps: Array = []
	for k in 9:
		var fp := Vector2(-10.5, -18.5) + Vector2.from_angle(deg_to_rad(176.0 + k * 14.0)) * 18.0
		var w := {"type": "foxfire", "p": _b13_pt(a, fp), "col": col, "hold": true, "s": 0.8, "life": 1.0, "age": 0.0}
		fx.append(w)
		wisps.append(w)
		sfx("cast", 1.1 + k * 0.05, -8.0)
		await wait(2)
	await wait(6)
	var c0 := _b13_pt(a, Vector2(0, -50))
	for i in 10:
		for w: Dictionary in wisps:
			w["p"] = Vector2(w["p"]).lerp(c0, 0.3)
		await wait(1)
	for w: Dictionary in wisps:
		w["life"] = 0.0
	sfx("fire", 0.8)
	var head := _custom(_draw_b13_foxhead, c0, {"col": col, "dir": float(dir), "s": 0.4, "maw": 0.1})
	_embers(c0, 10, 8.0, col)
	for i in 8:
		head["s"] = lerpf(0.4, 1.4, (i + 1) / 8.0)
		await wait(1)
	for i in 12:
		head["maw"] = minf(1.0, (i + 1) / 8.0)
		if i % 3 == 0:
			_embers(Vector2(head["p"]), 2, 8.0, col)
		await wait(1)
	sfx("roar", 1.4, -4.0)
	var tp := _mid(d)
	for i in 10:
		head["p"] = c0.lerp(tp, (i + 1) / 10.0)
		if i % 2 == 0:
			_embers(Vector2(head["p"]), 2, 6.0, col)
		await wait(1)
	head["maw"] = 0.0
	impact(a, d, true)
	shake = 9.0
	head["fade"] = 4.0
	_burst(tp, 18, col, Color.WHITE, 150.0)
	_embers(tp, 12, 12.0, col)
	a.set_pose("ready")
	await _skid(d, dir * (5.0 if _hefty(d) else 14.0), 14, {"lean": -24})
	await _crit_end(a, d)


## A column of foxfire standing on p, "h" tall.
func _draw_b13_pillar(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var c: Color = e["col"]
	var a := clampf(e["life"], 0.0, 1.0)
	var hh: float = e["h"]
	var g: float = e["age"]
	var w := 9.0
	L.draw_rect(Rect2(p.x - w * 1.5, p.y - hh, w * 3.0, hh), Color(c.r, c.g, c.b, 0.2 * a))
	var pts := PackedVector2Array()
	for i in 9:
		var y := p.y - hh * i / 8.0
		pts.append(Vector2(p.x - w + sin(g * 18.0 + i) * 1.5, y))
	for i in range(8, -1, -1):
		var y := p.y - hh * i / 8.0
		pts.append(Vector2(p.x + w + sin(g * 16.0 + i * 1.3) * 1.5, y))
	L.draw_colored_polygon(pts, Color(c.r, c.g, c.b, 0.75 * a))
	L.draw_rect(Rect2(p.x - w * 0.35, p.y - hh, w * 0.7, hh), Color(0.95, 0.9, 1.0, 0.8 * a))


## Kyubi close critical: a ring of nine foxfire wisps springs up round the foe and closes in,
## and then a pillar of foxfire roars up through the middle of it.
func anim_foxfire_pillar(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var col: Color = a.pal["fire"]
	a.set_pose("crit_ready")
	var c0 := d.position + Vector2(0, -6)
	var wisps: Array = []
	for k in 9:
		var ang := TAU * k / 9.0
		var w := {"type": "foxfire", "p": c0 + Vector2(cos(ang) * 22.0, sin(ang) * 6.0), "col": col, "hold": true, "s": 0.9, "life": 1.0, "age": 0.0}
		fx.append(w)
		wisps.append(w)
		if k % 2 == 0:
			sfx("cast", 1.2 + k * 0.04, -8.0)
		await wait(2)
	var spin := 0.0
	for i in 12:
		spin += 0.22
		var rr := lerpf(22.0, 8.0, (i + 1) / 12.0)
		for k in 9:
			var ang := TAU * k / 9.0 + spin
			wisps[k]["p"] = c0 + Vector2(cos(ang) * rr, sin(ang) * rr * 0.28)
		if i == 8:
			_light_hit(a, d)
			d.reacting = true
			d.set_pose("hurt", {"lean": -8, "crouch": 3})
		await wait(1)
	for w: Dictionary in wisps:
		w["life"] = 0.0
	a.set_pose("cast_up")
	sfx("fire", 0.7, 2.0)
	var pil := _custom(_draw_b13_pillar, d.position, {"col": col, "h": 0.0})
	for i in 5:
		pil["h"] = 90.0 * (i + 1) / 5.0
		await wait(1)
	impact(a, d, true)
	shake = 9.0
	_embers(_mid(d), 14, 10.0, col)
	pil["fade"] = 2.5
	await _b12_fling(d, 20.0, 18)
	d.set_pose("hurt", {"lean": -16})
	await wait(6)
	await _crit_end(a, d)


# ---- the tanuki ----

## A great glazed-clay tanuki, the kind that stands outside an inn: a straw hat, a round
## pale belly, a sake flask in one paw. Drawn standing on p, facing "dir".
func _draw_b13_statue(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var a := clampf(e["life"], 0.0, 1.0)
	var dr: float = e["dir"]
	var sq: float = e.get("sq", 0.0)
	var P := func(x: float, y: float) -> Vector2: return p + Vector2(dr * x * (1.0 + sq * 0.15), -y * (1.0 - sq * 0.12))
	var clay := Color(0.48, 0.32, 0.2, a)
	var dark := Color(0.32, 0.2, 0.12, a)
	var pale := Color(0.9, 0.82, 0.66, a)
	var hat := Color(0.82, 0.68, 0.36, a)
	var O := func(cx: float, cy: float, rx: float, ry: float) -> PackedVector2Array:
		var pts := PackedVector2Array()
		for i in 16:
			var t := TAU * i / 16.0
			pts.append(P.call(cx + cos(t) * rx, cy + sin(t) * ry))
		return pts
	L.draw_colored_polygon(O.call(0.0, 3.0, 14.0, 3.0), dark)  # the feet and the base
	L.draw_colored_polygon(O.call(-1.0, 16.0, 14.0, 14.0), clay)  # the body
	L.draw_colored_polygon(O.call(2.0, 13.0, 9.5, 9.5), pale)  # the belly
	L.draw_arc(P.call(2.0, 13.0), 9.5, 0.0, TAU, 20, Color(1, 1, 1, 0.25 * a), 1.0)
	L.draw_colored_polygon(O.call(-14.0, 6.0, 4.0, 5.0), dark)  # the tail
	# the sake flask in the near paw
	L.draw_colored_polygon(O.call(11.5, 15.0, 3.6, 4.4), Color(0.85, 0.85, 0.8, a))
	L.draw_rect(Rect2(P.call(10.6, 22.0), Vector2(2.0 * dr, 3.0)), Color(0.85, 0.85, 0.8, a))
	L.draw_line(P.call(9.0, 16.0), P.call(14.0, 16.0), Color(0.6, 0.15, 0.12, a), 1.0)
	L.draw_colored_polygon(O.call(9.0, 19.0, 3.0, 2.6), clay)
	# the head, the mask round the eyes, the ears, the snout
	L.draw_colored_polygon(O.call(2.0, 34.0, 9.0, 7.5), clay)
	L.draw_colored_polygon(O.call(4.0, 35.0, 5.0, 2.4), dark)
	L.draw_circle(P.call(2.5, 35.0), 1.6, Color(1, 1, 1, a))
	L.draw_circle(P.call(6.5, 35.0), 1.6, Color(1, 1, 1, a))
	L.draw_circle(P.call(2.8, 35.0), 0.8, Color(0.05, 0.03, 0.02, a))
	L.draw_circle(P.call(6.8, 35.0), 0.8, Color(0.05, 0.03, 0.02, a))
	L.draw_colored_polygon(O.call(7.0, 30.5, 3.6, 2.6), pale)
	L.draw_circle(P.call(9.6, 31.0), 1.1, Color(0.1, 0.06, 0.04, a))
	L.draw_arc(P.call(5.0, 28.6), 2.6, 0.3, 2.6, 8, dark, 0.8)
	# the straw hat
	L.draw_colored_polygon(PackedVector2Array([P.call(-11.0, 39.0), P.call(13.0, 39.0), P.call(9.0, 43.0), P.call(1.0, 47.0), P.call(-7.0, 43.0)]), hat)
	L.draw_line(P.call(-10.0, 39.4), P.call(12.0, 39.4), hat.darkened(0.3), 1.0)


## Tanuki far critical: it rears up and slaps its leaf, and is gone in a puff of smoke; a
## huge clay tanuki statue drops out of the sky onto the foe. In another puff the statue
## is gone and the tanuki stands there in its place, grinning.
func anim_statue_drop(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready", {"drum": 0.0, "paw": 1.0})
	await wait(8)
	_smoke(a.position + Vector2(0, -4))
	sfx("wind", 1.4)
	a.alpha = 0.0
	await wait(10)
	var st := _custom(_draw_b13_statue, Vector2(d.position.x, -60.0), {"dir": float(dir)})
	sfx("throw", 0.6)
	var y0 := -60.0
	for i in 10:
		var k := (i + 1) / 10.0
		st["p"] = Vector2(d.position.x, lerpf(y0, GROUND, k * k))
		await wait(1)
	impact(a, d, true)
	sfx("boom", 0.8)
	shake = 11.0
	_dust(d.position + Vector2(-12, 0))
	_dust(d.position + Vector2(12, 0))
	fx.append({"type": "tremor", "p": Vector2(d.position.x, GROUND), "col": Color(1.0, 0.9, 0.7), "r": 8.0, "life": 1.0, "age": 0.0})
	d.reacting = true
	d.set_pose("hurt", {"crouch": 7, "lean": 10})
	for i in 4:
		st["sq"] = 1.0 - i / 4.0
		await wait(1)
	st["sq"] = 0.0
	await wait(16)
	_smoke(Vector2(d.position.x, GROUND - 4))
	sfx("wind", 1.2)
	st["life"] = 0.0
	a.position.x = clampf(d.position.x - dir * _reach(a, d), 16.0, W - 16.0)
	a.alpha = 1.0
	a.set_pose("ready", {"maw": 0.6})
	await _skid(d, dir * (3.0 if _hefty(d) else 8.0), 10, {"lean": -20})
	await _crit_end(a, d)


## Tanuki close critical: up on its hind legs, it drums on its belly, and every beat is a
## ring of sound that hits the foe; the third is the loudest.
func anim_belly_drum(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _b8_step_in(a, d, a.reach, 8, "run")
	d.reacting = true
	var col := Color(1.0, 0.9, 0.6)
	for k in 3:
		a.set_pose("crit_ready", {"drum": 1.0, "paw": 1.0})
		await wait(5 if k < 2 else 8)
		a.set_pose("crit_ready", {"drum": 1.0, "maw": 0.8})
		sfx("thud", 1.1 - k * 0.15, -2.0 + k * 2.0)
		var bp := _b13_pt(a, Vector2(2.0, -12.0))
		var ring := _custom(_draw_b11_sonar, bp, {"v": Vector2(dir * 300.0, 0), "col": col, "dir": float(dir), "fade": 3.0})
		await wait(3)
		ring["v"] = Vector2.ZERO
		ring["fade"] = 6.0
		if k < 2:
			_light_hit(a, d)
			d.set_pose("hurt", {"lean": -8 - k * 6, "crouch": 2})
			shake = 2.0
		else:
			impact(a, d, true)
			shake = 9.0
			_burst(_mid(d), 12, col, Color.WHITE, 120.0)
		await wait(5)
	a.set_pose("ready", {"maw": 0.5})
	await _skid(d, dir * (5.0 if _hefty(d) else 14.0), 12, {"lean": -24})
	await _crit_end(a, d)


# ---- the nekomata ----

## Threads of ghost-light from the cat's raised paw ("p") to the wisps it has set in the foe.
func _draw_b13_strings(L: CanvasItem, e: Dictionary) -> void:
	var c: Color = e["col"]
	var a := clampf(e["life"], 0.0, 1.0)
	var p: Vector2 = e["p"]
	for q: Vector2 in e["to"]:
		var mid := p.lerp(q, 0.5) + Vector2(0, 4.0 + sin(float(e["age"]) * 9.0) * 1.5)
		var pts := PackedVector2Array([p, p.lerp(mid, 0.5) + Vector2(0, 1.0), mid, mid.lerp(q, 0.5) + Vector2(0, 1.0), q])
		L.draw_polyline(pts, Color(c.r, c.g, c.b, 0.35 * a), 2.0)
		L.draw_polyline(pts, Color(0.95, 0.9, 1.0, 0.8 * a), 0.6)


## Nekomata far critical: the onibi leave its two tails and sink into the foe; ghostly threads
## run back to the cat's paw, and it works the foe like a puppet: up, jerked towards it,
## and dashed down at its feet.
func anim_puppet_dance(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var col: Color = a.pal["fire"]
	a.set_pose("crit_ready")
	sfx("dark", 1.6)
	var wisps: Array = []
	var starts: Array = []
	for k in 2:
		var w := {"type": "foxfire", "p": _b13_pt(a, Vector2(-6.0 + k * 4.0, -30.0)), "col": col, "hold": true, "s": 0.8, "life": 1.0, "age": 0.0}
		fx.append(w)
		wisps.append(w)
		starts.append(w["p"])
	for i in 14:
		var k := (i + 1) / 14.0
		for j in 2:
			var tgt := d.position + Vector2(0, -28.0 + j * 12.0 - _tall(d) * 0.6)
			wisps[j]["p"] = Vector2(starts[j]).lerp(tgt, k) + Vector2(0, -sin(k * PI) * (14.0 + j * 6.0))
		await wait(1)
	var ths := _custom(_draw_b13_strings, _whip_tip(a), {"col": col, "to": [wisps[0]["p"], wisps[1]["p"]]})
	d.reacting = true
	var gy := d.position.y
	var x0 := d.position.x
	var x1 := x0
	if not _hefty(d):
		x1 = clampf(a.position.x + dir * _reach(a, d), 20.0, W - 20.0)
	var lift := 10.0 if _hefty(d) else 22.0
	# up...
	for i in 8:
		a.set_pose("crit_ready", {"rise": 0.9, "paw": 1.0, "toss": 0.6})
		d.position.y = gy - lift * 0.6 * (i + 1) / 8.0
		d.set_pose("hurt", {"lean": 14, "crouch": 0, "arm": -60})
		_b13_threads(ths, wisps, a, d)
		await wait(1)
	_light_hit(a, d)
	# ...jerked towards the cat...
	for i in 8:
		var k := (i + 1) / 8.0
		d.position = Vector2(lerpf(x0, x1, k), gy - lift * (0.6 + 0.4 * sin(k * PI * 0.5)))
		d.set_pose("hurt", {"lean": -20, "arm": 120})
		a.set_pose("windup", {"rise": 0.5, "lunge": -3})
		_b13_threads(ths, wisps, a, d)
		await wait(1)
	_light_hit(a, d)
	await wait(4)
	# ...and dashed down
	a.set_pose("slash", {"paw": 1.0})
	for i in 4:
		d.position.y = lerpf(d.position.y, gy, 0.6 if i < 3 else 1.0)
		_b13_threads(ths, wisps, a, d)
		await wait(1)
	d.position.y = gy
	impact(a, d, true)
	shake = 9.0
	_dust(d.position)
	fx.append({"type": "tremor", "p": Vector2(d.position.x, GROUND), "col": col, "r": 6.0, "life": 1.0, "age": 0.0})
	ths["fade"] = 4.0
	for w: Dictionary in wisps:
		w["life"] = 0.0
		_embers(Vector2(w["p"]), 6, 6.0, col)
	await _stay_hurt(d, 14, {"crouch": 6, "lean": 16})
	await _crit_end(a, d)


## Keeps the nekomata's threads and wisps on the cat's paw and the foe.
func _b13_threads(ths: Dictionary, wisps: Array, a: Fighter, d: Fighter) -> void:
	for j in 2:
		wisps[j]["p"] = d.position + Vector2(0, -28.0 + j * 12.0 - _tall(d) * 0.6)
	ths["p"] = _b13_pt(a, Vector2(12.0, -16.0))
	ths["to"] = [wisps[0]["p"], wisps[1]["p"]]


## Nekomata close critical: two rakes of the claws, then it springs onto the foe's shoulders
## and sinks its fangs into the neck, and kicks off back to the ground.
func anim_shoulder_bite(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _b8_step_in(a, d, a.reach, 8, "run")
	d.reacting = true
	for k in 2:
		a.set_pose("windup", {"rise": 0.5})
		await wait(5)
		a.set_pose("slash", {"rise": 0.2, "paw": 1.0})
		fx.append({"type": "claw", "p": _mid(d), "d": Vector2(dir * 0.4, 1.0 if k == 0 else -1.0).normalized(), "life": 1.0, "age": 0.0})
		_light_hit(a, d)
		sfx("swing", 1.4, -4.0)
		d.set_pose("hurt", {"lean": -8 - k * 6})
		await wait(5)
	var p0 := a.position
	var top := Vector2(d.position.x - dir * 4.0, d.position.y - 22.0 - _tall(d))
	a.set_pose("jump")
	for i in 7:
		var k := (i + 1) / 7.0
		a.position = p0.lerp(top, k) + Vector2(0, -sin(k * PI) * 8.0)
		await wait(1)
	a.set_pose("plunge", {"maw": 1.0})
	await wait(3)
	a.set_pose("thrust", {"maw": 0.1, "dip": 0.8})
	_bite_fx(d)
	impact(a, d, true)
	shake = 8.0
	_burst(_mid(d), 12, Color(0.85, 0.1, 0.15), a.pal["fire"], 110.0)
	d.set_pose("hurt", {"lean": 18, "crouch": 5})
	await wait(12)
	var xe := clampf(d.position.x - dir * _reach(a, d), 16.0, W - 16.0)
	var q0 := a.position
	a.set_pose("jump")
	for i in 10:
		var k := (i + 1) / 10.0
		a.position = Vector2(lerpf(q0.x, xe, k), lerpf(q0.y, GROUND, k) - sin(k * PI) * 10.0)
		await wait(1)
	a.position = Vector2(xe, GROUND)
	_dust(a.position)
	a.set_pose("ready")
	await _skid(d, dir * (3.0 if _hefty(d) else 8.0), 8, {"lean": -18})
	await _crit_end(a, d)


# ---- the wildborn ----

## Wildborn far critical: she rears back and howls, and in a burst of fur she is a grey wolf;
## the wolf runs the foe down and bites deep, and in another burst she is herself again.
func anim_wolf_within(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready")
	sfx("roar", 1.5, -2.0)
	await wait(10)
	_b13_fur_burst(a)
	var wolf := {"wolf": true}
	a.set_pose("ready", {"wolf": true, "howl": 0.9, "maw": 0.8})
	await wait(12)
	var x := clampf(d.position.x - dir * (_reach(a, d) + 12.0), 16.0, W - 16.0)  # the wolf is longer than she is
	await _b12_rush(a, x, 9.0, "run", {"wolf": true, "gallop": true, "maw": 0.5})
	a.set_pose("thrust", wolf.merged({"lunge": 8, "maw": 1.0}))
	await wait(2)
	a.set_pose("thrust", wolf.merged({"lunge": 9, "maw": 0.1}))
	_bite_fx(d)
	impact(a, d, true)
	shake = 8.0
	_burst(_mid(d), 14, Color(0.85, 0.1, 0.15), Color(0.85, 0.85, 0.9), 120.0)
	await _skid(d, dir * (4.0 if _hefty(d) else 12.0), 12, {"lean": -22})
	await wait(4)
	_b13_fur_burst(a)
	a.set_pose("ready")
	await wait(4)
	await _crit_end(a, d)


## A burst of grey fur and smoke off a, for the wildborn's change of shape.
func _b13_fur_burst(a: Fighter) -> void:
	sfx("wind", 0.8)
	a.flash = 0.8
	_smoke_puff(a.position + Vector2(0, -12), 8)
	for i in 14:
		fx.append({"type": "spark", "p": a.position + Vector2(rng.randf_range(-8, 8), -rng.randf_range(4, 24)),
			"v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(40, 110), "col": Color(0.6, 0.6, 0.66), "life": 1.0, "age": 0.0})


## Wildborn close critical: a swipe down, a swipe up, then she drops to all fours and goes for
## the foe with her teeth, like a wolf.
func anim_savage_rend(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _b8_step_in(a, d, a.reach, 8, "run")
	d.reacting = true
	a.set_pose("windup")
	await wait(5)
	a.set_pose("slash")
	fx.append({"type": "claw", "p": _mid(d), "d": Vector2(dir * 0.4, 1.0).normalized(), "life": 1.0, "age": 0.0})
	_light_hit(a, d)
	sfx("swing", 1.3, -4.0)
	d.set_pose("hurt", {"lean": -10})
	await wait(6)
	a.set_pose("slash_up")
	fx.append({"type": "claw", "p": _mid(d), "d": Vector2(dir * 0.4, -1.0).normalized(), "life": 1.0, "age": 0.0})
	_light_hit(a, d)
	sfx("swing", 1.5, -4.0)
	d.set_pose("hurt", {"lean": -16})
	await wait(6)
	a.set_pose("thrust_wind")
	await wait(6)
	a.set_pose("thrust")
	_bite_fx(d)
	impact(a, d, true)
	shake = 8.0
	_burst(_mid(d), 12, Color(0.85, 0.1, 0.15), Color(0.6, 0.0, 0.05), 110.0)
	await _skid(d, dir * (4.0 if _hefty(d) else 10.0), 10, {"lean": -22})
	await _crit_end(a, d)


# ---- the pigman ----

## Pigman far critical: he paws the ground and snorts, three times, then charges head down and
## bowls the foe over.
func anim_hog_wild(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	for k in 3:
		a.set_pose("crouch_low", {"stance": 5 if k % 2 == 0 else 11})
		_dust(a.position + Vector2(-dir * 6, 0))
		fx.append({"type": "puff", "p": _whip_tip(a) + Vector2(dir * 2, 0), "v": Vector2(dir * 20.0, -6.0), "r": 2.0, "life": 0.6, "age": 0.0})
		sfx("wind", 1.8, -8.0)
		await wait(6)
	var x := clampf(d.position.x - dir * _reach(a, d) * 0.6, 16.0, W - 16.0)
	await _b12_rush(a, x, 9.0, "charge")
	sfx("thud", 0.8)
	_sparks(_mid(d) + Vector2(0, 8), dir, 8)
	impact(a, d, true)
	shake = 9.0
	_skid(d, dir * (5.0 if _hefty(d) else 18.0), 18, {"lean": -30})
	await _b12_fling(d, 20.0, 18)
	a.set_pose("ready")
	await _crit_end(a, d)


## Pigman close critical: he roots in the dirt with his snout and flings it up in the foe's
## face; while they splutter, he hops up and brings the cleaver down.
func anim_snout_and_cleaver(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _b8_step_in(a, d, a.reach, 8, "run")
	d.reacting = true
	for k in 2:
		a.set_pose("crouch_low", {"nod": -50, "lean": 60})
		await wait(4)
		a.set_pose("crouch_low", {"nod": -10, "lean": 40})
		for i in 6:
			fx.append({"type": "shard", "p": a.position + Vector2(dir * 10, -2), "v": Vector2(dir * rng.randf_range(80, 150), -rng.randf_range(60, 130)),
				"rot": rng.randf() * TAU, "spin": rng.randf_range(-9, 9), "s": rng.randf_range(1.6, 3.0), "col": DIRT_COL.darkened(rng.randf_range(0.0, 0.3)), "life": 1.0, "age": 0.0})
		sfx("wind", 1.4, -6.0)
		await wait(4)
		_light_hit(a, d)
		d.set_pose("hurt", {"lean": -12, "arm": -60})
		await wait(3)
	var p0 := a.position
	a.set_pose("windup")
	for i in 8:
		var k := (i + 1) / 8.0
		a.position = Vector2(p0.x, GROUND - sin(k * PI * 0.5) * 14.0)
		await wait(1)
	a.set_pose("slash")
	_arc(a, -110, 70, 16, Color.WHITE)
	for i in 3:
		a.position.y = lerpf(a.position.y, GROUND, 0.6)
		await wait(1)
	a.position.y = GROUND
	impact(a, d, true)
	shake = 8.0
	_dust(a.position)
	_burst(_mid(d), 12, Color(0.85, 0.1, 0.15), Color.WHITE, 110.0)
	await _skid(d, dir * (3.0 if _hefty(d) else 10.0), 10, {"lean": -22})
	await _crit_end(a, d)


# ---- the moleman ----

## The moleman digging: both claws churning, one forward and one back, then the other way.
const B13_DIG := {"lean": 44, "crouch": 6, "stance": 10, "arm": 70, "arm2": 120, "sword": 0}
const B13_DIG2 := {"lean": 44, "crouch": 6, "stance": 10, "arm": 120, "arm2": 70, "sword": 0}

## Moleman far critical: he digs straight down out of sight; a ridge of earth runs across the
## field to the foe, the ground heaves under them, and he bursts up with both claws.
func anim_tunnel_ambush(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var x0 := a.position.x
	var burrow := {"type": "burrow", "x": x0, "x0": x0, "h": 0.0, "life": 1.0, "age": 0.0}
	fx.append(burrow)
	for i in 12:
		var f := (i + 1) / 12.0
		a.set_pose("crouch_low", B13_DIG if i % 4 < 2 else B13_DIG2)
		a.position.y = GROUND + 24.0 * f
		a.alpha = clampf((1.0 - f) * 2.0, 0.0, 1.0)
		burrow["h"] = 10.0 * f
		_dirt_bits(Vector2(x0, GROUND), 3, 150.0)
		if i % 3 == 0:
			sfx("thud", 1.2, -4.0)
		await wait(1)
	a.alpha = 0.0
	var k0 := maxi(10, int(absf(d.position.x - x0) / 6.0))
	for i in k0:
		burrow["x"] = lerpf(x0, d.position.x, (i + 1) / float(k0))
		_dirt_bits(Vector2(burrow["x"], GROUND), 2, 100.0)
		shake = maxf(shake, 2.0)
		if i % 4 == 0:
			sfx("thud", 0.7 + i * 0.02, -4.0)
		await wait(1)
	_light_hit(a, d)
	d.reacting = true
	for i in 6:
		d.position.y = GROUND - (i % 2) * 2.0
		d.set_pose("hurt", {"lean": 8, "crouch": 5})
		shake = maxf(shake, 3.0)
		await wait(1)
	d.position.y = GROUND
	burrow["h"] = 0.0
	burrow["life"] = 0.0
	a.position = Vector2(clampf(d.position.x - dir * _reach(a, d) * 0.75, 16.0, W - 16.0), GROUND + 16.0)
	_dirt_bits(Vector2(d.position.x, GROUND), 24, 240.0)
	fx.append({"type": "tremor", "p": Vector2(d.position.x, GROUND), "col": Color(1.0, 0.86, 0.6), "r": 6.0, "life": 1.0, "age": 0.0})
	sfx("boom", 1.0)
	a.set_pose("slash_up")
	for i in 4:
		var f := (i + 1) / 4.0
		a.alpha = f
		a.position.y = GROUND + 16.0 * (1.0 - f) - sin(f * PI) * 4.0
		await wait(1)
	a.position.y = GROUND
	for k in 2:
		fx.append({"type": "claw", "p": _mid(d) + Vector2(dir * (k * 4 - 2), 0), "d": Vector2(dir * 0.3, -1).normalized(), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	shake = 9.0
	_skid(d, dir * (4.0 if _hefty(d) else 12.0), 18, {"lean": -26})
	await _b12_fling(d, 30.0, 18)
	await _crit_end(a, d)


## Moleman close critical: he digs at the foe as if they were a wall of earth, his claws a
## blur, pelting them with clods; then a two-handed scoop throws them up into the air.
func anim_dig_frenzy(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _b8_step_in(a, d, a.reach, 8, "run")
	d.reacting = true
	for k in 8:
		a.set_pose("crouch_low", B13_DIG if k % 2 == 0 else B13_DIG2)
		for i in 3:
			fx.append({"type": "shard", "p": _whip_tip(a), "v": Vector2(dir * rng.randf_range(90, 160), -rng.randf_range(30, 110)),
				"rot": rng.randf() * TAU, "spin": rng.randf_range(-9, 9), "s": rng.randf_range(1.6, 3.2), "col": DIRT_COL.darkened(rng.randf_range(0.0, 0.3)), "life": 1.0, "age": 0.0})
		if k % 2 == 1:
			sfx("swing", 1.6 + k * 0.03, -6.0)
		if k == 3 or k == 7:
			_light_hit(a, d)
			d.set_pose("hurt", {"lean": -8 - k, "crouch": 2})
		await wait(3)
	a.set_pose("lowwind")
	await wait(6)
	a.set_pose("slash_up")
	_arc(a, 80, -80, 24, Color.WHITE)
	for k in 2:
		fx.append({"type": "claw", "p": _mid(d) + Vector2(dir * (k * 4 - 2), 0), "d": Vector2(dir * 0.3, -1).normalized(), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	shake = 8.0
	_dirt_bits(Vector2(d.position.x, GROUND), 10, 160.0)
	_skid(d, dir * (3.0 if _hefty(d) else 10.0), 18, {"lean": -26})
	await _b12_fling(d, 30.0, 18)
	await _crit_end(a, d)


# ---- the horned saurian ----

## Horned saurian far critical: he throws back his head and bellows, scrapes the ground, and
## charges like the beast he takes after; the horns catch the foe and toss them.
func anim_horn_charge(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready")
	sfx("roar", 0.8)
	shake = 3.0
	await wait(12)
	for k in 2:
		a.set_pose("lowwind", {"stance": 6 if k == 0 else 12})
		_dust(a.position + Vector2(-dir * 6, 0))
		await wait(5)
	var x := clampf(d.position.x - dir * _reach(a, d), 16.0, W - 16.0)
	await _b12_rush(a, x, 8.0, "crit_dash")
	a.set_pose("slash_up")
	_arc(a, 60, -80, 26, Color.WHITE)
	sfx("thud", 0.7)
	impact(a, d, true)
	shake = 10.0
	_sparks(_mid(d), dir, 10)
	_skid(d, dir * (5.0 if _hefty(d) else 18.0), 20, {"lean": -30})
	await _b12_fling(d, 34.0, 20)
	await _crit_end(a, d)


## Horned saurian close critical: two butts with the brow, and then the horns dip low and
## come up under the foe and toss them.
func anim_skull_cracker(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _b8_step_in(a, d, a.reach, 8, "run")
	d.reacting = true
	for k in 2:
		a.set_pose("thrust_wind", {"nod": -20})
		await wait(5)
		a.set_pose("thrust")
		_sparks(_mid(d) + Vector2(0, -6), dir, 5)
		_light_hit(a, d)
		sfx("thud", 1.2, -2.0)
		d.set_pose("hurt", {"lean": -10 - k * 6})
		shake = 3.0
		await wait(6)
	a.set_pose("lowwind")
	await wait(6)
	a.set_pose("slash_up")
	_arc(a, 60, -80, 26, Color.WHITE)
	impact(a, d, true)
	shake = 9.0
	_sparks(_mid(d), dir, 10)
	_skid(d, dir * (3.0 if _hefty(d) else 10.0), 18, {"lean": -28})
	await _b12_fling(d, 30.0, 18)
	await _crit_end(a, d)


# ---- the longneck saurian ----

## Longneck saurian far critical: one great leap across the field, and she comes down on both
## feet just short of the foe; the ground jumps, and so do they.
func anim_thunder_stomp(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crouch_low")
	await wait(6)
	var xs := a.position.x
	var x := clampf(d.position.x - dir * _reach(a, d), 16.0, W - 16.0)
	a.trail = true
	for i in 16:
		var f := (i + 1) / 16.0
		a.position = Vector2(lerpf(xs, x, f), GROUND - sin(f * PI) * 40.0)
		a.set_pose("jump" if f < 0.6 else "plunge")
		await wait(1)
	a.trail = false
	a.position.y = GROUND
	a.set_pose("crouch_low", {"crane": 20})
	sfx("boom", 0.7)
	shake = 12.0
	_dust(a.position + Vector2(-8, 0))
	_dust(a.position + Vector2(8, 0))
	fx.append({"type": "tremor", "p": Vector2(a.position.x, GROUND), "col": Color(1.0, 0.9, 0.7), "r": 6.0, "life": 1.0, "age": 0.0})
	_dirt_bits(Vector2(d.position.x, GROUND), 12, 180.0)
	impact(a, d, true)
	_skid(d, dir * (4.0 if _hefty(d) else 12.0), 18, {"lean": -26})
	await _b12_fling(d, 26.0, 18)
	a.set_pose("ready")
	await _crit_end(a, d)


## Longneck saurian close critical: a jab, a cross, and then her long neck coils right back and
## swings her head into the foe like a wrecking ball.
func anim_wrecking_neck(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _b8_step_in(a, d, a.reach, 8, "run")
	d.reacting = true
	a.set_pose("slash")
	_sparks(_mid(d), dir, 4)
	_light_hit(a, d)
	sfx("swing", 1.2, -4.0)
	d.set_pose("hurt", {"lean": -8})
	await wait(7)
	a.set_pose("thrust")
	_sparks(_mid(d), dir, 4)
	_light_hit(a, d)
	sfx("swing", 1.1, -4.0)
	d.set_pose("hurt", {"lean": -14})
	await wait(7)
	for i in 10:
		a.set_pose("windup", {"crane": lerpf(-24.0, -80.0, (i + 1) / 10.0), "lean": -14})
		await wait(1)
	await wait(4)
	sfx("swing", 0.7)
	for i in 4:
		a.set_pose("thrust", {"crane": lerpf(-80.0, 60.0, (i + 1) / 4.0), "lean": 30})
		await wait(1)
	_sparks(_mid(d) + Vector2(0, -6), dir, 12)
	impact(a, d, true)
	shake = 10.0
	await _skid(d, dir * (6.0 if _hefty(d) else 20.0), 14, {"lean": -28})
	await _crit_end(a, d)


# ---- the reptilian ----

## A great lumpy boulder of radius "r", turned "rot", ringed with psychic light if "lit".
func _draw_b13_boulder(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var a := clampf(e["life"], 0.0, 1.0)
	var r: float = e["r"]
	var rot: float = e.get("rot", 0.0)
	if e.get("lit", false):
		var c: Color = e["col"]
		L.draw_circle(p, r * 1.35, Color(c.r, c.g, c.b, 0.22 * a))
	var pts := PackedVector2Array()
	for i in 9:
		var t := TAU * i / 9.0 + rot
		pts.append(p + Vector2.from_angle(t) * r * (0.82 + 0.18 * sin(i * 2.7)))
	L.draw_colored_polygon(pts, Color(0.5, 0.47, 0.43, a))
	L.draw_circle(p + Vector2(-0.3, -0.3) * r, r * 0.45, Color(0.66, 0.63, 0.58, a))
	L.draw_line(p + Vector2.from_angle(rot + 0.6) * r * 0.2, p + Vector2.from_angle(rot + 0.9) * r * 0.8, Color(0.34, 0.32, 0.3, a), 1.0)
	L.draw_circle(p + Vector2.from_angle(rot + 2.4) * r * 0.5, r * 0.15, Color(0.36, 0.34, 0.31, a))


## Reptilian far critical: the ground behind it splits and a boulder bigger than it is rises,
## glowing, over its head; it holds it there, then hurls it at the foe.
func anim_boulder_hurl(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var col: Color = a.pal["glow"]
	a.set_pose("cast_up")
	var bp := a.position + Vector2(-dir * 10.0, 0.0)
	fx.append({"type": "circle", "p": bp, "col": col, "life": 1.0, "age": 0.0})
	_dirt_bits(bp, 10, 160.0)
	sfx("boom", 1.3, -4.0)
	shake = 4.0
	var rock := _custom(_draw_b13_boulder, bp + Vector2(0, 4), {"r": 13.0, "col": col, "lit": true})
	var top := a.position + Vector2(-dir * 2.0, -62.0)
	for i in 16:
		var k := (i + 1) / 16.0
		rock["p"] = (bp + Vector2(0, 4)).lerp(top, k * (2.0 - k))
		rock["rot"] = k * 0.6
		if i % 2 == 0:
			_b13_mote(a, Vector2(rock["p"]) + Vector2(0, 10))
		await wait(1)
	for i in 10:
		rock["p"] = top + Vector2(0, sin(i * 0.8) * 1.2)
		if i % 3 == 0:
			_b13_mote(a, top + Vector2(0, 12))
		await wait(1)
	a.set_pose("cast", {"lean": 14})
	sfx("throw", 0.6)
	var tp := _mid(d)
	for i in 10:
		var k := (i + 1) / 10.0
		rock["p"] = top.lerp(tp, k) + Vector2(0, -sin(k * PI) * 10.0)
		rock["rot"] = 0.6 + k * dir * 3.0
		await wait(1)
	rock["life"] = 0.0
	impact(a, d, true)
	sfx("boom", 0.9)
	shake = 10.0
	for i in 10:
		fx.append({"type": "shard", "p": tp + Vector2(rng.randf_range(-6, 6), rng.randf_range(-6, 6)), "v": Vector2(rng.randf_range(-120, 120), -rng.randf_range(40, 180)),
			"rot": rng.randf() * TAU, "spin": rng.randf_range(-9, 9), "s": rng.randf_range(2.0, 4.6), "col": Color(0.5, 0.47, 0.43).darkened(rng.randf_range(0.0, 0.3)), "life": 1.0, "age": 0.0})
	_burst(tp, 10, col, Color.WHITE, 120.0)
	a.set_pose("ready")
	await _skid(d, dir * (5.0 if _hefty(d) else 16.0), 14, {"lean": -26})
	await _crit_end(a, d)


## A fist of rocks held together by psychic light, "s" big, facing "dir".
func _draw_b13_stonefist(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var a := clampf(e["life"], 0.0, 1.0)
	var dr: float = e["dir"]
	var s: float = e["s"]
	var c: Color = e["col"]
	L.draw_circle(p, 11.0 * s, Color(c.r, c.g, c.b, 0.22 * a))
	var stone := Color(0.5, 0.47, 0.43, a)
	var lite := Color(0.66, 0.63, 0.58, a)
	# the knuckles, the back of the hand, the thumb
	for k in 4:
		var q := p + Vector2(dr * 5.0, -4.5 + k * 3.0) * s
		L.draw_circle(q, 2.0 * s, stone)
		L.draw_circle(q + Vector2(-0.5, -0.5) * s, 0.9 * s, lite)
	L.draw_colored_polygon(PackedVector2Array([p + Vector2(dr * 4.0, -6.0) * s, p + Vector2(-dr * 5.0, -5.0) * s, p + Vector2(-dr * 6.0, 4.0) * s, p + Vector2(dr * 4.0, 6.0) * s]), stone)
	L.draw_circle(p + Vector2(dr * 1.0, 5.6) * s, 2.2 * s, stone)
	L.draw_line(p + Vector2(-dr * 3.0, -3.0) * s, p + Vector2(dr * 2.0, 1.0) * s, Color(0.34, 0.32, 0.3, a), 1.0)
	L.draw_line(p + Vector2(-dr * 4.0, 2.0) * s, p + Vector2(dr * 1.0, 3.0) * s, Color(c.r, c.g, c.b, a), 0.8)


## Reptilian close critical: stones fly up off the ground and pack round its fist into a great
## stone fist, which it drives into the foe and lets fly.
func anim_stone_gauntlet(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var col: Color = a.pal["glow"]
	a.set_pose("crit_ready")
	var hp := _b13_pt(a, Vector2(8.0, -16.0))
	var bits: Array = []
	for k in 6:
		var from := a.position + Vector2(rng.randf_range(-30, 30), 0)
		_dust(from)
		var r := {"type": "stone", "p": from, "r": 2.4, "life": 1.0, "age": 0.01}
		fx.append(r)
		bits.append([r, from])
		await wait(1)
	sfx("thud", 1.3, -4.0)
	for i in 10:
		var k := (i + 1) / 10.0
		for b: Array in bits:
			b[0]["p"] = Vector2(b[1]).lerp(hp, k * k) + Vector2(0, -sin(k * PI) * 16.0)
		await wait(1)
	for b: Array in bits:
		b[0]["life"] = 0.0
	sfx("boom", 1.4, -6.0)
	var fist := _custom(_draw_b13_stonefist, hp, {"dir": float(dir), "s": 0.6, "col": col})
	for i in 6:
		fist["s"] = lerpf(0.6, 1.35, (i + 1) / 6.0)
		await wait(1)
	a.set_pose("cast", {"arm": -170, "lean": -6})
	for i in 8:
		fist["p"] = hp.lerp(_b13_pt(a, Vector2(-4.0, -18.0)), (i + 1) / 8.0)
		await wait(1)
	await wait(6)
	a.set_pose("cast", {"lean": 20, "arm": 0, "ext": 2.0})
	sfx("swing", 0.7)
	var tp := Vector2(d.position.x - dir * 6.0, _mid(d).y)
	var f0: Vector2 = fist["p"]
	for i in 5:
		fist["p"] = f0.lerp(tp, (i + 1) / 5.0)
		await wait(1)
	impact(a, d, true)
	shake = 10.0
	_sparks(tp, dir, 10)
	fist["fade"] = 4.0
	fist["v"] = Vector2(dir * 60.0, 0)
	await _skid(d, dir * (6.0 if _hefty(d) else 20.0), 14, {"lean": -28})
	await _crit_end(a, d)


# ---- the leprechaun ----

## The leprechaun's jig: a heel kicked out front, then back, the shillelagh held high.
const B13_JIG := {"lean": 0, "crouch": 0, "stance": 3, "arm": -40, "arm2": -130, "sword": -110, "kick": 0.7, "kang": 20.0}
const B13_JIG2 := {"lean": 4, "crouch": 1, "stance": 3, "arm": -20, "arm2": -140, "sword": -90, "kick": 0.7, "kang": -10.0}

## A rainbow from p to "q", arched "h" high, drawn as far as "show" (0 to 1) along it.
func _draw_b13_rainbow(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var q: Vector2 = e["q"]
	var hh: float = e["h"]
	var sh: float = e["show"]
	var a := clampf(e["life"], 0.0, 1.0)
	var cols := [Color(0.95, 0.25, 0.25), Color(1.0, 0.6, 0.2), Color(1.0, 0.92, 0.3), Color(0.35, 0.85, 0.35), Color(0.3, 0.6, 1.0), Color(0.6, 0.35, 0.9)]
	var n := maxi(2, int(24 * sh))
	for b in cols.size():
		var pts := PackedVector2Array()
		for i in n + 1:
			var k := sh * i / float(n)
			pts.append(p.lerp(q, k) + Vector2(0, -sin(k * PI) * hh + b * 1.6))
		var c: Color = cols[b]
		L.draw_polyline(pts, Color(c.r, c.g, c.b, 0.8 * a), 1.8)


## A point on the rainbow e, k (0 to 1) along it, on its top band.
func _b13_bow_at(e: Dictionary, k: float) -> Vector2:
	return Vector2(e["p"]).lerp(Vector2(e["q"]), k) + Vector2(0, -sin(k * PI) * float(e["h"]))


## Leprechaun far critical: he taps his hat and a rainbow springs from his feet to the foe; he
## hops on and slides down it, scattering gold, and lands with his shillelagh on their head.
func anim_over_the_rainbow(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready")
	sfx("shine", 1.3)
	var land := Vector2(clampf(d.position.x - dir * (_reach(a, d) * 0.6), 16.0, W - 16.0), GROUND - 22.0 - _tall(d) * 0.5)
	var bow := _custom(_draw_b13_rainbow, a.position + Vector2(0, -4), {"q": land, "h": 34.0, "show": 0.0})
	for i in 10:
		bow["show"] = (i + 1) / 10.0
		await wait(1)
	var p0 := a.position
	a.trail = true
	for i in 18:
		var k := (i + 1) / 18.0
		var kk := k * k * (3.0 - 2.0 * k)
		a.position = _b13_bow_at(bow, kk) + Vector2(0, 2.0)
		a.set_pose("jump", B13_JIG if i % 8 < 4 else B13_JIG2)
		if i % 3 == 0:
			_coins(a.position + Vector2(0, -8), 1, -dir * 30.0, -80.0)
		await wait(1)
	a.trail = false
	a.set_pose("windup")
	await wait(3)
	a.set_pose("slash")
	_arc(a, -110, 70, 22, Color(1.0, 0.95, 0.5))
	sfx("thud", 1.3)
	impact(a, d, true)
	shake = 8.0
	_coins(_mid(d) + Vector2(0, -6), 10, dir * 40.0, -160.0)
	bow["fade"] = 2.0
	d.reacting = true
	d.set_pose("hurt", {"crouch": 6, "lean": 12})
	var q0 := a.position
	var xe := clampf(d.position.x - dir * _reach(a, d), 16.0, W - 16.0)
	a.set_pose("jump")
	for i in 8:
		var k := (i + 1) / 8.0
		a.position = Vector2(lerpf(q0.x, xe, k), lerpf(q0.y, GROUND, k) - sin(k * PI) * 6.0)
		await wait(1)
	a.position = Vector2(xe, GROUND)
	_dust(a.position)
	a.set_pose("ready")
	await _stay_hurt(d, 8, {"crouch": 4, "lean": 8})
	await _crit_end(a, d)


## Leprechaun close critical: he dances a jig at the foe, a whack of the shillelagh on every
## other step; then a hop, and the hardest whack of all, and a shower of gold.
func anim_shillelagh_jig(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _b8_step_in(a, d, a.reach, 8, "run")
	d.reacting = true
	for k in 2:
		for i in 6:
			a.set_pose("jump", B13_JIG if i < 3 else B13_JIG2)
			a.position.y = GROUND - absf(sin((i + 1) / 6.0 * PI)) * 4.0
			await wait(1)
		a.position.y = GROUND
		a.set_pose("slash")
		_arc(a, -110, 70, 18, Color.WHITE)
		_light_hit(a, d)
		sfx("thud", 1.5, -4.0)
		d.set_pose("hurt", {"lean": -8 - k * 6})
		await wait(4)
	var p0 := a.position
	a.set_pose("windup")
	for i in 8:
		a.position.y = GROUND - sin((i + 1) / 8.0 * PI * 0.5) * 14.0
		await wait(1)
	a.set_pose("slash")
	_arc(a, -120, 80, 22, Color(1.0, 0.95, 0.5))
	for i in 3:
		a.position.y = lerpf(a.position.y, GROUND, 0.6)
		await wait(1)
	a.position = Vector2(p0.x, GROUND)
	impact(a, d, true)
	shake = 8.0
	sfx("coin", 1.0)
	_coins(_mid(d) + Vector2(0, -8), 12, dir * 30.0, -170.0)
	for i in 6:
		fx.append({"type": "spark", "p": _mid(d) + Vector2(rng.randf_range(-8, 8), rng.randf_range(-10, 4)), "v": Vector2(rng.randf_range(-40, 40), -rng.randf_range(30, 70)),
			"col": Color(0.35, 0.9, 0.35), "life": 1.0, "age": 0.0})
	await _skid(d, dir * (3.0 if _hefty(d) else 10.0), 10, {"lean": -22})
	await _crit_end(a, d)


# ---- the gnome witch ----

## A sackcloth doll on p with button eyes and stitches, a long pin pushed "pin" (0 to 1) into
## it from the side away from "dir"; "n" pins already stuck in.
func _draw_b13_doll(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var a := clampf(e["life"], 0.0, 1.0)
	var dr: float = e["dir"]
	var cloth := Color(0.76, 0.64, 0.44, a)
	var dark := Color(0.4, 0.3, 0.2, a)
	L.draw_circle(p, 13.0, Color(0.5, 1.0, 0.4, 0.15 * a))
	L.draw_circle(p + Vector2(0, -7), 4.2, cloth)
	L.draw_colored_polygon(PackedVector2Array([p + Vector2(-3.0, -3.2), p + Vector2(3.0, -3.2), p + Vector2(3.4, 4.0), p + Vector2(-3.4, 4.0)]), cloth)
	L.draw_line(p + Vector2(-3.0, -2.4), p + Vector2(-7.0, 1.0), cloth, 2.2)
	L.draw_line(p + Vector2(3.0, -2.4), p + Vector2(7.0, 1.0), cloth, 2.2)
	L.draw_line(p + Vector2(-2.0, 4.0), p + Vector2(-3.0, 9.0), cloth, 2.4)
	L.draw_line(p + Vector2(2.0, 4.0), p + Vector2(3.0, 9.0), cloth, 2.4)
	L.draw_line(p + Vector2(-1.6, -8.4), p + Vector2(-0.4, -7.2), dark, 0.7)
	L.draw_line(p + Vector2(-0.4, -8.4), p + Vector2(-1.6, -7.2), dark, 0.7)
	L.draw_circle(p + Vector2(1.6, -7.8), 0.8, dark)
	L.draw_line(p + Vector2(-1.8, -5.2), p + Vector2(1.8, -5.2), dark, 0.5)
	for i in 3:
		L.draw_line(p + Vector2(-0.6, -2.0 + i * 1.8), p + Vector2(0.6, -1.6 + i * 1.8), dark, 0.5)
	var spots := [Vector2(0.6, -1.0), Vector2(-1.0, 2.0), Vector2(0.4, -7.0)]
	var n: int = e["n"]
	for i in mini(n, 3):
		var s: Vector2 = spots[i]
		L.draw_line(p + s, p + s + Vector2(-dr * 7.0, -3.0), Color(0.8, 0.82, 0.86, a), 0.7)
		L.draw_circle(p + s + Vector2(-dr * 7.0, -3.0), 1.0, Color(0.85, 0.15, 0.2, a))
	if n < 3:
		var s2: Vector2 = spots[n]
		var off := lerpf(12.0, 0.0, float(e["pin"]))
		var q := p + s2 + Vector2(-dr * (7.0 + off), -3.0 - off * 0.4)
		L.draw_line(q, q + Vector2(dr * 7.0, 3.0), Color(0.8, 0.82, 0.86, a), 0.7)
		L.draw_circle(q, 1.0, Color(0.85, 0.15, 0.2, a))


## Gnome witch far critical: she holds up a little sackcloth doll of the foe and pushes pins
## into it, one, two, three; each one lands on the foe, and the third goes deepest.
func anim_hex_doll(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var col: Color = a.pal["glow"]
	a.set_pose("crit_ready")
	var dp := _b13_pt(a, Vector2(10.0, -34.0))
	_smoke_puff(dp, 5)
	sfx("dark", 1.6, -4.0)
	var doll := _custom(_draw_b13_doll, dp, {"dir": float(dir), "pin": 0.0, "n": 0})
	await wait(14)
	var marks := [Vector2(0, 2), Vector2(-3, 10), Vector2(0, -8)]
	for k in 3:
		for i in (6 if k < 2 else 10):
			doll["pin"] = (i + 1) / (6.0 if k < 2 else 10.0) * 0.4
			await wait(1)
		for i in 3:
			doll["pin"] = 0.4 + (i + 1) / 3.0 * 0.6
			await wait(1)
		doll["n"] = k + 1
		doll["pin"] = 0.0
		var hp: Vector2 = _mid(d) + marks[k]
		_burst(hp, 6 if k < 2 else 14, col, Color(0.85, 0.15, 0.2), 90.0 if k < 2 else 130.0)
		if k < 2:
			sfx("click", 1.4)
			_light_hit(a, d)
			d.reacting = true
			d.set_pose("hurt", {"lean": -8 - k * 8, "crouch": 2 + k})
			await wait(6)
		else:
			sfx("dark", 1.0)
			impact(a, d, true)
			shake = 8.0
	doll["fade"] = 2.0
	a.set_pose("ready")
	await _stay_hurt(d, 14, {"lean": -20, "crouch": 5})
	await _crit_end(a, d)


## A witch's black cauldron standing on p (tipped "tip" of the way over towards "dir"),
## green brew bubbling at its mouth.
func _draw_b13_cauldron(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var a := clampf(e["life"], 0.0, 1.0)
	var dr: float = e["dir"]
	var tip: float = e["tip"]
	var c: Color = e["col"]
	var g: float = e["age"]
	var R := func(v: Vector2) -> Vector2: return p + Vector2(dr * v.x, v.y).rotated(dr * tip * 1.2)
	var iron := Color(0.16, 0.15, 0.18, a)
	var pot := PackedVector2Array()
	for i in 13:
		var t := PI * i / 12.0
		pot.append(R.call(Vector2(cos(t) * 8.0, -6.0 + sin(t) * 6.0)))
	pot.append(R.call(Vector2(-7.0, -11.0)))
	pot.append(R.call(Vector2(7.0, -11.0)))
	L.draw_colored_polygon(pot, iron)
	L.draw_line(R.call(Vector2(-8.5, -11.0)), R.call(Vector2(8.5, -11.0)), Color(0.28, 0.27, 0.3, a), 2.0)
	L.draw_line(R.call(Vector2(-5.0, -1.0)), R.call(Vector2(-6.0, 1.0)), iron, 1.4)
	L.draw_line(R.call(Vector2(5.0, -1.0)), R.call(Vector2(6.0, 1.0)), iron, 1.4)
	L.draw_line(R.call(Vector2(-4.0, -8.0)), R.call(Vector2(2.0, -4.0)), Color(0.34, 0.33, 0.37, a), 0.8)
	if tip < 0.3:
		L.draw_colored_polygon(PackedVector2Array([R.call(Vector2(-7.0, -11.0)), R.call(Vector2(7.0, -11.0)), R.call(Vector2(5.0, -12.6)), R.call(Vector2(-5.0, -12.6))]), Color(c.r, c.g, c.b, a))
		for k in 3:
			var bx := -4.0 + k * 4.0
			var by := -13.0 - fmod(g * 10.0 + k * 1.7, 4.0)
			L.draw_circle(R.call(Vector2(bx, by)), 1.0, Color(c.r, c.g, c.b, a * 0.8))


## A wave of green brew sloshing along the ground from "p" towards "q" ("k" of the way there).
func _draw_b13_slosh(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var q: Vector2 = e["q"]
	var c: Color = e["col"]
	var a := clampf(e["life"], 0.0, 1.0)
	var k: float = e["k"]
	var front := p.lerp(q, k)
	var dr := signf(q.x - p.x)
	var pts := PackedVector2Array([Vector2(p.x, GROUND)])
	for i in 7:
		var x := lerpf(p.x, front.x, i / 6.0)
		var y := GROUND - 3.0 - sin(i / 6.0 * PI) * 8.0 * (0.4 + k) - sin(float(e["age"]) * 20.0 + i) * 1.0
		pts.append(Vector2(x, y))
	pts.append(Vector2(front.x + dr * 3.0, GROUND))
	L.draw_colored_polygon(pts, Color(c.r, c.g, c.b, 0.85 * a))
	L.draw_polyline(pts, Color(0.85, 1.0, 0.75, 0.7 * a), 0.8)


## Gnome witch close critical: in a puff of smoke her cauldron is there between them, bubbling;
## she kicks it over, and the brew washes over the foe.
func anim_cauldron_kick(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var col: Color = a.pal["glow"]
	a.set_pose("cast_up")
	var cx := lerpf(a.position.x, d.position.x, 0.35)
	cx = clampf(cx, 16.0, W - 16.0)
	_smoke_puff(Vector2(cx, GROUND - 8), 10)
	sfx("wind", 1.2)
	var pot := _custom(_draw_b13_cauldron, Vector2(cx, GROUND), {"dir": float(dir), "tip": 0.0, "col": col})
	for i in 14:
		if i % 5 == 0:
			fx.append({"type": "puff", "p": Vector2(cx, GROUND - 14), "v": Vector2(0, -14.0), "r": 2.0, "col": col, "life": 0.6, "age": 0.0})
		await wait(1)
	a.set_pose("ready", {"kick": 1.0, "kang": 0.0, "lean": -10})
	sfx("click", 0.6)
	for i in 6:
		pot["tip"] = (i + 1) / 6.0
		await wait(1)
	sfx("water", 1.2)
	var wave := _custom(_draw_b13_slosh, Vector2(cx + dir * 6.0, GROUND), {"q": Vector2(d.position.x + dir * 6.0, GROUND), "col": col, "k": 0.0})
	for i in 8:
		wave["k"] = (i + 1) / 8.0
		await wait(1)
	impact(a, d, true)
	shake = 7.0
	_venom(_mid(d), 10)
	_burst(_mid(d) + Vector2(0, 8), 12, col, Color(0.85, 1.0, 0.7), 120.0)
	wave["fade"] = 2.5
	a.set_pose("ready")
	await _stay_hurt(d, 10, {"lean": -18, "crouch": 4})
	_smoke_puff(Vector2(cx, GROUND - 8), 6)
	pot["life"] = 0.0
	await wait(6)
	await _crit_end(a, d)


# ---- batch 14: giants and many-armed ----

const B14_MAGMA := [Color(1.0, 0.45, 0.1), Color(1.0, 0.75, 0.2), Color(1.0, 0.95, 0.6)]
const B14_GRAVE := [Color(0.35, 0.95, 0.5), Color(0.65, 1.0, 0.7), Color(0.85, 1.0, 0.9)]


## A glowing glob (magma, a ball of green fire): a soft halo, the colour, a hot core.
func _draw_b14_glob(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var a := clampf(e["life"], 0.0, 1.0)
	var r: float = e["r"]
	var c: Color = e["col"]
	L.draw_circle(p, r * 1.8, Color(c.r, c.g, c.b, 0.25 * a))
	L.draw_circle(p, r, Color(c.r, c.g, c.b, a))
	L.draw_circle(p + Vector2(-0.3, -0.3) * r, r * 0.5, Color(1.0, 1.0, 0.85, a))


## Flies a glob ("col", radius r) from p0 to p1 in an arc "high" px up, over "frames",
## shedding embers. Leaves it gone.
func _b14_lob(p0: Vector2, p1: Vector2, frames: int, high: float, col: Color, r: float) -> void:
	var g := _custom(_draw_b14_glob, p0, {"r": r, "col": col})
	for i in frames:
		var k := (i + 1.0) / frames
		g["p"] = p0.lerp(p1, k) + Vector2(0, -sin(k * PI) * high)
		fx.append({"type": "ember", "p": g["p"], "v": Vector2(rng.randf_range(-15, 15), -rng.randf_range(10, 40)), "r": r * 0.6, "col": col, "life": 0.7, "age": 0.0})
		await wait(1)
	g["life"] = 0.0


## A weapon of golden light: a sword (kind 0), an axe (1), a spear (2) or a hammer (3),
## pointing along "ang" from "p", its grip end.
func _draw_b14_arm(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var a := clampf(e["life"], 0.0, 1.0)
	var d := Vector2.from_angle(e["ang"])
	var n := d.orthogonal()
	var s: float = e.get("s", 1.0)
	var glow := Color(1.0, 0.85, 0.4, 0.3 * a)
	var c := Color(1.0, 0.9, 0.55, a)
	var hi := Color(1.0, 1.0, 0.9, a)
	match int(e["kind"]):
		0:
			L.draw_line(p, p + d * 5.0 * s, glow, 4.0)
			L.draw_line(p, p + d * 4.0 * s, c, 1.4)
			L.draw_line(p + d * 4.0 * s - n * 3.0 * s, p + d * 4.0 * s + n * 3.0 * s, c, 1.2)
			L.draw_colored_polygon(PackedVector2Array([p + d * 4.0 * s + n * 1.4 * s, p + d * 20.0 * s, p + d * 4.0 * s - n * 1.4 * s]), c)
			L.draw_line(p + d * 5.0 * s, p + d * 18.0 * s, hi, 0.6)
		1:
			L.draw_line(p, p + d * 16.0 * s, c, 1.4)
			L.draw_colored_polygon(PackedVector2Array([p + d * 11.0 * s, p + d * 12.0 * s + n * 6.0 * s, p + d * 17.0 * s + n * 5.0 * s, p + d * 16.0 * s]), c)
			L.draw_line(p + d * 12.0 * s + n * 6.0 * s, p + d * 17.0 * s + n * 5.0 * s, hi, 0.7)
		2:
			L.draw_line(p, p + d * 22.0 * s, c, 1.2)
			L.draw_colored_polygon(PackedVector2Array([p + d * 20.0 * s + n * 1.8 * s, p + d * 27.0 * s, p + d * 20.0 * s - n * 1.8 * s]), c)
		_:
			L.draw_line(p, p + d * 14.0 * s, c, 1.4)
			L.draw_colored_polygon(PackedVector2Array([p + d * 12.0 * s + n * 4.0 * s, p + d * 17.0 * s + n * 4.0 * s, p + d * 17.0 * s - n * 4.0 * s, p + d * 12.0 * s - n * 4.0 * s]), c)
	L.draw_circle(p + d * 10.0 * s, 9.0 * s, Color(1.0, 0.85, 0.4, 0.12 * a))


## A javelin of lightning flying along "ang" from "p": a jagged white-blue shaft, a bright head.
func _draw_b14_javelin(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var a := clampf(e["life"], 0.0, 1.0)
	var d := Vector2.from_angle(e["ang"])
	var n := d.orthogonal()
	var pts := PackedVector2Array()
	for i in 7:
		pts.append(p - d * (i * 4.0) + n * (rng.randf_range(-1.6, 1.6) if i > 0 else 0.0))
	L.draw_polyline(pts, Color(0.55, 0.8, 1.0, 0.45 * a), 4.0)
	L.draw_polyline(pts, Color(0.75, 0.9, 1.0, a), 1.6)
	L.draw_polyline(pts, Color(1, 1, 1, a), 0.6)
	L.draw_colored_polygon(PackedVector2Array([p + n * 2.0, p + d * 6.0, p - n * 2.0]), Color(1, 1, 1, a))


## The god of combat's plain blow: a spear thrust, or from low, a rising cut.
func _b14_spear_strike(a: Fighter, d: Fighter, outcome: String) -> void:
	if a.stance == "low":
		await _upstrike(a, d, outcome)
	else:
		await _thrust(a, d, outcome)


# ---- the kaiju ----

## The kaiju at range: the plates flicker, it rears back and spits a glob of magma that
## bursts on the foe.
func _b14_magma_spit(a: Fighter, d: Fighter, outcome: String) -> void:
	var dir := a.facing
	a.set_pose("windup", {"glow": 0.5, "maw": 0.4})
	sfx("fire", 0.7)
	await wait(10)
	a.set_pose("thrust", {"glow": 0.3})
	await wait(1)
	var p0 := _b12_tip(a)
	var p1 := _mid(d) + Vector2(-dir * 4, 0)
	if outcome == "miss":
		_dodge(d, _away(a, d))
		p1 = Vector2(d.position.x + dir * 26.0, GROUND - 4.0)
	await _b14_lob(p0, p1, 12, 14.0, B14_MAGMA[0], 3.2)
	_burst(p1, 12, B14_MAGMA[1], B14_MAGMA[0], 120.0)
	if outcome != "miss":
		impact(a, d, outcome == "crit")
	await wait(12)
	a.set_pose("ready")
	a.stance = "neutral"
	await wait(6)


## Kaiju far critical: the plates on its back light up one after another from the tail to the
## head, it rears, and a beam of magma crosses the field and holds on the foe until they burst
## into flame.
func anim_magma_breath(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	sfx("fire", 0.5)
	for i in 20:
		var k := (i + 1) / 20.0
		a.set_pose("crit_ready", {"glow": k, "howl": 0.2 + k * 0.4, "maw": 0.3})
		shake = maxf(shake, 1.5)
		if i % 2 == 0:
			fx.append({"type": "ember", "p": a.position + Vector2(-dir * rng.randf_range(4, 26), -rng.randf_range(30, 70)), "v": Vector2(0, -rng.randf_range(20, 60)), "r": 1.6, "col": B14_MAGMA[i % 3], "life": 0.8, "age": 0.0})
		await wait(1)
	a.set_pose("windup", {"glow": 1.0, "maw": 0.6, "rise": 0.5})
	await wait(8)
	a.set_pose("thrust", {"glow": 1.0, "maw": 1.0})
	await wait(1)
	var m := _b12_tip(a)
	var to := _mid(d) + Vector2(-dir * 3, 0)
	var bm := {"type": "beam", "a": m, "b": m, "w": 4.0, "col": B14_MAGMA[0], "hold": true, "life": 1.0, "age": 0.0}
	fx.append(bm)
	sfx("boom", 0.7, -2.0)
	flash = 0.6
	for i in 5:
		bm["b"] = m.lerp(to, (i + 1) / 5.0)
		await wait(1)
	d.reacting = true
	for i in 22:
		to = _mid(d) + Vector2(-dir * 3, 0)
		bm["b"] = to
		bm["w"] = 6.0 + sin(i * 1.4) * 1.5
		shake = maxf(shake, 3.0)
		d.set_pose("hurt", {"lean": -20 + sin(i * 1.7) * 4.0})
		d.flash = 0.5 if i % 4 < 2 else 0.0
		fx.append({"type": "ember", "p": to + Vector2(rng.randf_range(-6, 6), rng.randf_range(-10, 10)), "v": Vector2(dir * rng.randf_range(10, 50), -rng.randf_range(30, 90)), "r": 2.0, "col": B14_MAGMA[i % 3], "life": 0.9, "age": 0.0})
		await wait(1)
	impact(a, d, true)
	bm["hold"] = false
	sfx("boom", 0.8)
	shake = 10.0
	_burst(to, 18, B14_MAGMA[2], B14_MAGMA[0], 150.0)
	fx.append({"type": "hellfire", "x": d.position.x, "h": 40.0 + _tall(d), "w": 8.0, "life": 1.0, "age": 0.0})
	a.set_pose("ready", {"glow": 0.4})
	await _skid(d, dir * (4.0 if _hefty(d) else 16.0), 16, {"lean": -26})
	await _crit_end(a, d)


## Kaiju close critical: a rake of the claw, then one huge foot comes down and the ground throws the foe up; it swings
## round and the tail sweeps through them, then it turns back to face what is left.
func anim_tail_hammer(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _b8_step_in(a, d, a.reach - 8.0, 8, "run")
	# a rake of the near claw first
	a.set_pose("windup", {"glow": 0.5})
	await wait(6)
	sfx("swing", 0.9)
	a.set_pose("slash", {"glow": 0.5})
	_light_hit(a, d)
	fx.append({"type": "claw", "p": _mid(d), "d": Vector2(dir * 0.4, 1.0).normalized(), "life": 1.0, "age": 0.0})
	await wait(8)
	a.set_pose("ready", {"stomp": 1.0, "rise": 0.3, "glow": 0.5})
	await wait(12)
	a.set_pose("ready", {"stomp": 0.0, "dip": 0.2, "glow": 0.5})
	d.reacting = true
	_light_hit(a, d)
	await _tremor(a, d, 0.8)
	d.set_pose("hurt", {"lean": -12})
	# round it goes: the tail swings low through the foe
	sfx("swing", 0.6)
	for i in 7:
		var k := (i + 1) / 7.0
		a.set_pose("ready", {"turn": k, "rise": 0.15, "glow": 0.5})
		if i == 4:
			_streak_fx(Vector2(d.position.x, d.position.y - 12.0 - _tall(d) * 0.4), 34.0)
		await wait(1)
	impact(a, d, true)
	sfx("boom", 0.9)
	shake = 11.0
	_sparks(_mid(d), dir, 10)
	_dust(d.position)
	_skid(d, dir * (6.0 if _hefty(d) else 22.0), 20, {"lean": -30})
	await _b12_fling(d, 26.0, 20)
	for i in 10:
		a.set_pose("ready", {"turn": 1.0 - (i + 1) / 10.0, "glow": 0.5 - i * 0.05})
		await wait(1)
	await _crit_end(a, d)


# ---- the tarrasque ----

## Tarrasque far critical: it slams its forefeet down, draws everything into its spiked shell,
## spins up in place and comes rolling across the field like a boulder, straight through the foe, and bounces back to stand.
func anim_shell_roll(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	# it rears and slams its forefeet down, spikes bristling
	a.set_pose("windup", {"maw": 1.0})
	await wait(6)
	a.set_pose("ready", {"maw": 0.6})
	sfx("thud", 0.9)
	shake = 4.0
	_dust(a.position + Vector2(a.facing * 10, 0))
	await wait(5)
	for i in 8:
		a.set_pose("ready", {"tuck": (i + 1) / 8.0})
		await wait(1)
	sfx("thud", 0.7)
	var roll := 0.0
	# it spins up in place, spikes grinding the ground, before it lets go
	for i in 18:
		roll += 6.0 + i * 1.1
		a.set_pose("ready", {"tuck": 1.0, "roll": roll})
		if i % 4 == 0:
			_dust(a.position + Vector2(-dir * 8, 0))
			_dirt_bits(a.position + Vector2(-dir * 6, -2), 3, 90.0)
			shake = maxf(shake, 1.5)
		await wait(1)
	var stop := d.position.x - dir * (_reach(a, d) - 12.0)
	var k := 0
	while absf(stop - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, stop, 6.0)
		roll += 26.0
		a.set_pose("ready", {"tuck": 1.0, "roll": roll})
		if k % 3 == 0:
			_dust(a.position)
			shake = maxf(shake, 2.0)
		k += 1
		await wait(1)
	impact(a, d, true)
	sfx("boom", 0.8)
	shake = 11.0
	_rock_bits(_mid(d), 12, dir, 170.0)
	_sparks(_mid(d), dir, 8)
	_skid(d, dir * (6.0 if _hefty(d) else 22.0), 20, {"lean": -30})
	_b12_fling(d, 30.0, 20)
	# the bounce back
	var x0 := a.position.x
	for i in 12:
		var f := (i + 1) / 12.0
		a.position = Vector2(x0 - dir * 10.0 * f, GROUND - sin(f * PI) * 12.0)
		roll -= 14.0 * (1.0 - f)
		a.set_pose("ready", {"tuck": 1.0, "roll": roll})
		await wait(1)
	a.position.y = GROUND
	_dust(a.position)
	for i in 8:
		a.set_pose("ready", {"tuck": 1.0 - (i + 1) / 8.0})
		await wait(1)
	await wait(6)
	await _crit_end(a, d)


## Tarrasque close critical: a snap of the jaws, then the barbed tail rises over the shell like a scorpion's, holds,
## and drives down into the foe.
func anim_tail_spike(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _b8_step_in(a, d, a.reach - 6.0, 8, "run")
	# a snap of the jaws to pin the foe
	a.set_pose("slash_up", {"toss": 0.2})
	_light_hit(a, d)
	await wait(6)
	for i in 12:
		a.set_pose("ready", {"sting": (i + 1) / 12.0, "maw": 0.4, "toss": 0.2})
		await wait(1)
	a.glint = 1.0
	await wait(14)
	sfx("swing", 0.7)
	for i in 4:
		a.set_pose("thrust", {"stab": (i + 1) / 4.0})
		await wait(1)
	impact(a, d, true)
	sfx("boom", 1.0)
	shake = 10.0
	_sparks(_mid(d) + Vector2(0, -4), dir, 12)
	fx.append({"type": "kiring", "p": _mid(d), "r": 4.0, "life": 1.0, "age": 0.0})
	d.reacting = true
	await _stay_hurt(d, 10, {"lean": 16, "crouch": 8})
	for i in 10:
		a.set_pose("ready", {"sting": 1.0 - (i + 1) / 10.0})
		await wait(1)
	await _skid(d, dir * (3.0 if _hefty(d) else 12.0), 12, {"lean": -24})
	await _crit_end(a, d)


# ---- the sandworm ----

## The sandworm's run-up: down into the sand, a mound racing along the ground, and up again
## at x in a spray of sand.
func _b14_burrow_in(a: Fighter, x: float) -> void:
	for i in 8:
		a.set_pose("crouch_low", {"dive": (i + 1) / 8.0})
		await wait(1)
	_dirt_bits(a.position, 8, 120.0)
	var k := 0
	while absf(x - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, x, 5.0)
		a.set_pose("crouch_low", {"dive": 1.0})
		if k % 3 == 0:
			_dirt_bits(a.position, 2, 70.0)
		k += 1
		await wait(1)
	_dirt_bits(a.position, 10, 150.0)
	sfx("thud", 0.8)
	for i in 8:
		a.set_pose("ready", {"dive": 1.0 - (i + 1) / 8.0})
		await wait(1)
	a.set_pose("ready")


## The sandworm's dodge: down into the sand and up again where it was, back in its ready stance.
func _b14_sink_dodge(d: Fighter, away: int) -> void:
	await _sink_dodge(d, away, func(p: Vector2) -> void: _dirt_bits(p, 6, 90.0))


## A dodge down into the ground (or water) and back up where it was, for the sandworm and the
## sea serpent. It ends in the ready stance, with no second dodge. `burst` throws up the sand or
## spray at a point.
func _sink_dodge(d: Fighter, _away: int, burst: Callable) -> void:
	for i in 6:
		d.set_pose("dodge", {"dive": 0.3 + (i + 1) / 6.0 * 0.6})
		await wait(1)
	burst.call(d.position)
	await wait(10)
	for i in 8:
		d.set_pose("ready", {"dive": 0.9 - (i + 1) / 8.0 * 0.9})
		await wait(1)
	d.set_pose("ready")


## Sandworm far critical: it sinks, a ridge of sand races under the foe, and the worm bursts up
## around them with its mouth wide; it shuts on them, sinks halfway, and spits them out to
## fall. Someone too big to swallow is caught in the jaws and thrown off.
func anim_swallowed_whole(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	for i in 10:
		a.set_pose("crouch_low", {"dive": (i + 1) / 10.0})
		if i % 3 == 0:
			_dirt_bits(a.position, 3, 100.0)
		await wait(1)
	# where it comes up: under the foe, if there is room to throw them on the far side
	var land := clampf(d.position.x + dir * 40.0, 20.0, W - 20.0)
	var ex := d.position.x
	if absf(land - ex) < 34.0:
		ex = land - dir * 40.0
	var k := 0
	while absf(ex - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, ex, 6.0)
		a.set_pose("crouch_low", {"dive": 1.0})
		if k % 2 == 0:
			_dirt_bits(a.position, 2, 80.0)
		shake = maxf(shake, 1.5)
		k += 1
		await wait(1)
	d.reacting = true
	for i in 8:
		d.set_pose("hurt", {"lean": sin(i * 2.1) * 8.0})
		shake = 3.0
		await wait(1)
	# up through the sand, mouth open to the sky
	sfx("boom", 0.7)
	_dirt_bits(Vector2(ex, GROUND), 16, 190.0)
	var swallow := not _hefty(d)
	var d0 := d.position
	var mouth := Vector2(ex, GROUND - 58.0)
	for i in 8:
		var f := (i + 1) / 8.0
		a.set_pose("crit_ready", {"dive": 1.0 - f, "hx": 0.0, "hy": -44.0, "hd": -90.0, "maw": 1.0})
		if swallow:
			d.position = d0.lerp(mouth, f * f)
			d.set_pose("hurt", {"rot": -40.0 * f})
		await wait(1)
	_light_hit(a, d)
	if swallow:
		d.visible = false
	sfx("thud", 0.6, 2.0)
	for i in 14:
		a.set_pose("crit_ready", {"hx": sin(i * 1.3) * 1.5, "hy": -38.0, "hd": -80.0, "maw": 0.0, "squint": true})
		shake = 2.0
		await wait(1)
	# and out
	a.set_pose("slash_up", {"hx": 6.0, "hy": -44.0, "hd": -50.0})
	d.visible = true
	d.position = mouth + Vector2(dir * 6.0, 0)
	var p0 := d.position
	var p1 := Vector2(land, GROUND)
	for i in 16:
		var f := (i + 1) / 16.0
		d.position = p0.lerp(p1, f) + Vector2(0, -sin(f * PI) * 26.0)
		d.set_pose("hurt", {"rot": -60.0 + 60.0 * f})
		await wait(1)
	d.position = p1
	impact(a, d, true)
	sfx("boom", 0.9)
	shake = 10.0
	_dust(d.position)
	_dirt_bits(d.position, 10, 140.0)
	a.set_pose("ready")
	await _stay_hurt(d, 14, {"lean": -24, "crouch": 6})
	await _crit_end(a, d)


## Sandworm close critical: a low snap at the foe, then it rears up to its full height, sand pouring off it, and comes
## crashing down across the foe like a falling tower.
func anim_sand_crush(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	# a low snap at the foe first
	var near_x := absf(d.position.x - a.position.x) / (Fighter.S * a.size * 1.25) - 8.0
	for i in 5:
		var f := (i + 1) / 5.0
		a.set_pose("thrust", {"hx": lerpf(8.0, near_x, f), "hy": lerpf(-36.0, -26.0, f), "hd": lerpf(20.0, 10.0, f), "maw": 1.0})
		await wait(1)
	_light_hit(a, d)
	await wait(5)
	for i in 5:
		var f := (i + 1) / 5.0
		a.set_pose("ready", {"hx": lerpf(near_x, 8.0, f), "hy": lerpf(-26.0, -36.0, f), "hd": lerpf(10.0, 20.0, f)})
		await wait(1)
	for i in 12:
		var f := (i + 1) / 12.0
		a.set_pose("crit_ready", {"hx": lerpf(8.0, -6.0, f), "hy": lerpf(-36.0, -54.0, f), "hd": lerpf(20.0, -60.0, f), "maw": 1.0})
		if i % 3 == 0:
			fx.append({"type": "shard", "p": a.position + Vector2(rng.randf_range(-10, 10), -rng.randf_range(30, 70)), "v": Vector2(rng.randf_range(-20, 20), 20.0), "rot": 0.0, "spin": 3.0, "s": 2.0, "col": Color(0.86, 0.74, 0.5), "life": 1.0, "age": 0.0})
		await wait(1)
	a.glint = 1.0
	await wait(14)
	sfx("swing", 0.5)
	var reach_x := absf(d.position.x - a.position.x) / (Fighter.S * a.size * 1.25) - 4.0
	for i in 5:
		var f := (i + 1) / 5.0
		a.set_pose("plunge", {"hx": lerpf(-6.0, reach_x, f), "hy": lerpf(-54.0, -10.0, f), "hd": lerpf(-60.0, 70.0, f)})
		await wait(1)
	impact(a, d, true)
	sfx("boom", 0.7, 2.0)
	shake = 13.0
	fx.append({"type": "tremor", "p": Vector2(d.position.x, GROUND), "col": Color(1.0, 0.9, 0.65), "r": 6.0, "life": 1.0, "age": 0.0})
	for s: int in [-1, 0, 1]:
		_dust(d.position + Vector2(s * 12, 0))
	_dirt_bits(Vector2(d.position.x, GROUND), 18, 190.0)
	d.reacting = true
	await _stay_hurt(d, 16, {"lean": 16, "crouch": 10})
	for i in 10:
		var f := (i + 1) / 10.0
		a.set_pose("ready", {"hx": lerpf(reach_x, 10.0, f), "hy": lerpf(-10.0, -36.0, f), "hd": lerpf(70.0, 30.0, f)})
		await wait(1)
	await _crit_end(a, d)


# ---- the dracolich ----

## The dracolich at range: green fire gathers in its ribs and it breathes a short gout of it.
func _b14_grave_breath(a: Fighter, d: Fighter, outcome: String) -> void:
	var dir := a.facing
	a.set_pose("windup", {"fire": 0.6})
	sfx("dark", 1.1)
	await wait(10)
	a.set_pose("slash", {"fire": 1.0, "maw": 1.2})
	await wait(1)
	if outcome == "miss":
		_dodge(d, _away(a, d))
	var from := _b12_tip(a)
	var tp := _mid(d) if outcome != "miss" else Vector2(d.position.x + dir * 30.0, GROUND - 20.0)
	await _b14_breath(from, tp, 12)
	if outcome != "miss":
		_burst(tp, 10, B14_GRAVE[2], B14_GRAVE[0], 110.0)
		impact(a, d, outcome == "crit")
	await wait(12)
	a.set_pose("ready")
	a.stance = "neutral"
	await wait(6)


## A stream of green grave-fire from "from" to "tp", "frames" long, spreading as it goes.
func _b14_breath(from: Vector2, tp: Vector2, frames: int) -> void:
	var way := tp - from
	for i in frames:
		for k in 3:
			var f := clampf(i / 7.0 + rng.randf_range(-0.3, 0.05), 0.0, 1.0)
			fx.append({"type": "ember", "p": from + way * f + Vector2(0, rng.randf_range(-1.0, 1.0) * (1.5 + 8.0 * f)), "v": way.normalized() * rng.randf_range(60, 150),
				"r": rng.randf_range(1.6, 3.0), "col": B14_GRAVE[k], "life": 0.8, "age": 0.0})
		await wait(1)


## Dracolich far critical: the soul in its ribs flares as it draws the life out of the air,
## then it breathes a long river of grave-fire across the field onto the foe.
func anim_death_breath(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	sfx("dark", 0.7)
	for i in 16:
		a.set_pose("crit_ready", {"fire": (i + 1) / 16.0})
		var c := a.position + Vector2(dir * 4.0, -30.0)
		var ang := rng.randf() * TAU
		fx.append({"type": "spark", "p": c + Vector2.from_angle(ang) * rng.randf_range(22, 34), "v": -Vector2.from_angle(ang) * rng.randf_range(70, 120), "col": B14_GRAVE[i % 3], "life": 0.6, "age": 0.0})
		await wait(1)
	a.set_pose("slash", {"fire": 1.0, "maw": 1.2, "dip": 0.3, "flap": 1.0})
	await wait(1)
	sfx("fire", 0.6)
	d.reacting = true
	var from := _b12_tip(a)
	var tp := _mid(d)
	_b14_breath(from, tp, 24)
	for i in 24:
		if i > 6:
			d.set_pose("hurt", {"lean": -18 + sin(i * 1.5) * 4.0})
			d.flash = 0.4 if i % 4 < 2 else 0.0
			shake = maxf(shake, 2.0)
		await wait(1)
	impact(a, d, true)
	shake = 9.0
	_burst(tp, 16, B14_GRAVE[2], B14_GRAVE[0], 140.0)
	for i in 6:
		fx.append({"type": "spark", "p": d.position + Vector2(rng.randf_range(-8, 8), -rng.randf_range(6, 30)), "v": Vector2(rng.randf_range(-10, 10), -rng.randf_range(30, 70)), "col": B14_GRAVE[1], "life": 1.0, "age": 0.0})
	a.set_pose("ready", {"fire": 0.4})
	await _skid(d, dir * (4.0 if _hefty(d) else 14.0), 16, {"lean": -26})
	await _crit_end(a, d)


## Dracolich close critical: a rake of bone claws, the jaws shut on the foe, and it pulls back,
## dragging the foe's pale soul out of them and swallowing it.
func anim_soul_harvest(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _b8_step_in(a, d, a.reach - 4.0, 8, "run")
	a.set_pose("windup")
	await wait(6)
	a.set_pose("slash", {"maw": 0.2})
	fx.append({"type": "claw", "p": _mid(d), "d": Vector2(dir * 0.4, 1.0).normalized(), "life": 1.0, "age": 0.0})
	_light_hit(a, d)
	d.reacting = true
	d.set_pose("hurt", {"lean": -12})
	await wait(8)
	a.set_pose("slash", {"maw": 1.2, "lunge": 9, "paw": 0.0})
	await wait(3)
	a.set_pose("slash", {"maw": 0.0, "lunge": 9, "paw": 0.0, "fire": 0.6})
	_bite_fx(d)
	_light_hit(a, d)
	await wait(4)
	# the soul comes away with it
	sfx("leech", 0.8)
	var soul := {"pos": d.position, "pose": d.pose.duplicate(), "facing": d.facing, "a": 0.7, "tint": B14_GRAVE[2]}
	d.clones.append(soul)
	var s0 := d.position
	for i in 20:
		var f := (i + 1) / 20.0
		a.set_pose("hurt", {"maw": 0.0, "lunge": -4, "rise": 0.3, "fire": 0.6 + f * 0.4, "squint": false, "flap": 0.8})
		soul["pos"] = s0.lerp(_b12_tip(a) + Vector2(0, 16), f * f) + Vector2(0, -sin(f * PI) * 6.0)
		soul["a"] = 0.7 * (1.0 - f * f)
		d.set_pose("hurt", {"lean": -24, "crouch": 4})
		if i % 3 == 0:
			fx.append({"type": "spark", "p": soul["pos"] + Vector2(0, -14), "v": Vector2(-dir * 30.0, -20.0), "col": B14_GRAVE[1], "life": 0.6, "age": 0.0})
		await wait(1)
	d.clones.erase(soul)
	impact(a, d, true)
	sfx("dark", 0.8)
	shake = 8.0
	_burst(_b12_tip(a), 10, B14_GRAVE[2], B14_GRAVE[0], 90.0)
	a.set_pose("crit_ready", {"fire": 1.0})
	await _stay_hurt(d, 16, {"lean": 14, "crouch": 9})
	await _crit_end(a, d)


# ---- the behemoth ----

## Behemoth far critical: it paws the ground, lowers the great horns and charges, the ground
## catching fire under its hooves; the horns catch the foe and fling them into the air.
func anim_hellfire_stampede(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	for k in 3:
		a.set_pose("lowwind", {"burn": 1.0, "paw": 1.0})
		await wait(4)
		a.set_pose("lowwind", {"burn": 1.0})
		_dust(a.position + Vector2(dir * 10, 0))
		_embers(a.position + Vector2(dir * 10, -2), 4, 6.0)
		sfx("thud", 0.8)
		await wait(6)
	# head down, horns levelled at the foe
	a.set_pose("charge", {"burn": 1.0, "maw": 1.0})
	a.glint = 1.0
	sfx("roar", 0.7)
	await wait(10)
	var x := clampf(d.position.x - dir * _reach(a, d), 16.0, W - 16.0)
	a.trail = true
	var k := 0
	while absf(x - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, x, 8.0)
		a.set_pose("charge")
		if k % 3 == 0:
			_dust(a.position)
			fx.append({"type": "ember", "p": a.position + Vector2(-dir * 8, -2), "v": Vector2(0, -rng.randf_range(20, 50)), "r": 3.0, "col": B14_MAGMA[k % 3], "life": 1.0, "age": 0.0})
			shake = maxf(shake, 2.0)
		k += 1
		await wait(1)
	a.trail = false
	a.set_pose("slash_up", {"burn": 1.0})
	_arc(a, 70, -80, 30, Color(1.0, 0.7, 0.3))
	impact(a, d, true)
	sfx("boom", 0.9)
	shake = 11.0
	_sparks(_mid(d), dir, 10)
	fx.append({"type": "hellfire", "x": d.position.x, "h": 50.0 + _tall(d), "w": 9.0, "life": 1.0, "age": 0.0})
	_skid(d, dir * (6.0 if _hefty(d) else 20.0), 22, {"lean": -30})
	await _b12_fling(d, 40.0, 22)
	a.set_pose("ready")
	await _crit_end(a, d)


## Behemoth close critical: a hook of the horns, then it rears up on its hind legs, the cracks in its hide blazing, and
## comes down horns first; the ground under the foe bursts into hellfire.
func anim_doomhorn(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _b8_step_in(a, d, a.reach - 4.0, 8, "run")
	# a hook of the horns to stagger the foe
	a.set_pose("slash_up", {"burn": 0.5})
	_light_hit(a, d)
	await wait(8)
	sfx("roar", 0.6)
	for i in 12:
		var f := (i + 1) / 12.0
		a.set_pose("windup", {"rise": f, "toss": 0.5 * f, "burn": f, "maw": 1.0})
		await wait(1)
	await wait(13)
	for i in 4:
		var f := (i + 1) / 4.0
		a.set_pose("slash", {"rise": 1.0 - f, "dip": f, "burn": 1.0, "lunge": 8.0 * f})
		await wait(1)
	impact(a, d, true)
	sfx("boom", 0.7, 3.0)
	shake = 13.0
	fx.append({"type": "tremor", "p": Vector2(d.position.x, GROUND), "col": Color(1.0, 0.6, 0.3), "r": 6.0, "life": 1.0, "age": 0.0})
	for s: int in [-1, 1]:
		fx.append({"type": "hellfire", "x": d.position.x + s * 9.0, "h": 34.0, "w": 6.0, "life": 1.0, "age": 0.0})
	fx.append({"type": "hellfire", "x": d.position.x, "h": 50.0 + _tall(d), "w": 9.0, "life": 1.0, "age": 0.0})
	_rock_bits(Vector2(d.position.x, GROUND - 3.0), 14, 0, 170.0)
	d.reacting = true
	await _stay_hurt(d, 18, {"lean": 14, "crouch": 10})
	a.set_pose("ready")
	await _crit_end(a, d)


# ---- the fiend ----

## Fiend far critical: the great wings snap open and it is in the air, high over the field;
## it hangs there on two wingbeats, then folds them and drops on the foe claws first.
func anim_infernal_swoop(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("lowwind", {"spread": 0.9})
	await wait(6)
	sfx("wind", 0.8)
	_dust(a.position)
	var p0 := a.position
	var top := Vector2(lerpf(a.position.x, d.position.x, 0.35), GROUND - 64.0)
	for i in 14:
		var f := (i + 1) / 14.0
		a.position = p0.lerp(top, 1.0 - (1.0 - f) * (1.0 - f))
		a.set_pose("jump", {"spread": 1.0})
		await wait(1)
	# it hangs there on two great wingbeats, claws alight
	for i in 16:
		a.set_pose("crit_ready", {"spread": 0.75 + 0.25 * cos(i * PI / 4.0), "burn": 1.0})
		a.position.y = top.y - sin(i * PI / 8.0) * 2.0
		if i == 0 or i == 8:
			sfx("wind", 0.5)
		await wait(1)
	a.position = top
	a.trail = true
	var land := Vector2(clampf(d.position.x - dir * (_reach(a, d) - 4.0), 16.0, W - 16.0), GROUND)
	sfx("swing", 0.8)
	for i in 7:
		a.position = top.lerp(land, (i + 1) / 7.0)
		a.set_pose("plunge", {"spread": 0.4, "burn": 1.0})
		await wait(1)
	a.trail = false
	a.position = land
	a.set_pose("slash", {"burn": 1.0, "spread": 0.6})
	for s: int in [-1, 1]:
		fx.append({"type": "claw", "p": _mid(d) + Vector2(dir * s * 3, 0), "d": Vector2(dir * 0.3, 1.0).normalized(), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	sfx("boom", 1.0)
	shake = 10.0
	_dust(a.position)
	_burst(_mid(d), 12, B14_MAGMA[1], B14_MAGMA[0], 130.0)
	await _skid(d, dir * (4.0 if _hefty(d) else 16.0), 18, {"lean": -28})
	await _crit_end(a, d)


## Fiend close critical: a rake, a rake back, and then the claws catch fire and it tears up
## through the foe; hellfire bursts up out of the wounds.
func anim_hellfire_rend(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _b8_step_in(a, d, a.reach - 4.0, 8, "run")
	d.reacting = true
	a.set_pose("windup")
	await wait(5)
	a.set_pose("slash")
	fx.append({"type": "claw", "p": _mid(d), "d": Vector2(dir * 0.4, 1.0).normalized(), "life": 1.0, "age": 0.0})
	_light_hit(a, d)
	d.set_pose("hurt", {"lean": -10})
	await wait(6)
	a.set_pose("lowwind")
	await wait(4)
	a.set_pose("slash_up")
	fx.append({"type": "claw", "p": _mid(d), "d": Vector2(dir * 0.4, -1.0).normalized(), "life": 1.0, "age": 0.0})
	_light_hit(a, d)
	d.set_pose("hurt", {"lean": -16})
	await wait(6)
	sfx("fire", 0.8)
	for i in 12:
		a.set_pose("lowwind", {"burn": (i + 1) / 12.0, "spread": 0.7})
		_embers(_b12_tip(a), 1, 3.0)
		await wait(1)
	a.set_pose("slash_up", {"burn": 1.0, "spread": 0.8, "ext": 1.5})
	_arc(a, 80, -90, 30, Color(1.0, 0.6, 0.25))
	for s: int in [-1, 0, 1]:
		fx.append({"type": "claw", "p": _mid(d) + Vector2(dir * s * 3, 0), "d": Vector2(dir * 0.3, -1.0).normalized(), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	sfx("boom", 0.9)
	shake = 10.0
	fx.append({"type": "hellfire", "x": d.position.x, "h": 46.0 + _tall(d), "w": 8.0, "life": 1.0, "age": 0.0})
	await _b12_fling(d, 28.0, 18)
	await _crit_end(a, d)


# ---- the hekatonkheir ----

## The hekatonkheir at range: a fist into the ground, a rock torn out of it, and thrown.
func _b14_boulder_toss(a: Fighter, d: Fighter, outcome: String) -> void:
	var dir := a.facing
	a.set_pose("lowwind")
	_dust(a.position + Vector2(dir * 10, 0))
	await wait(6)
	a.set_pose("windup", {"hold": 1.0, "arm": -80})
	var top := a.position + Vector2(-dir * 2.0, -66.0)
	var rock := _custom(_draw_b13_boulder, top, {"r": 5.0})
	await wait(10)
	a.set_pose("thrust", {"fists": 1.0})
	var p1 := _mid(d)
	if outcome == "miss":
		_dodge(d, _away(a, d))
		p1 = Vector2(d.position.x + dir * 28.0, GROUND - 6.0)
	await _b14_rock_fly(rock, top, p1, 12, 16.0)
	if outcome != "miss":
		impact(a, d, outcome == "crit")
	await wait(12)
	a.set_pose("ready")
	a.stance = "neutral"
	await wait(6)


## Flies a boulder (made by _custom(_draw_b13_boulder)) from p0 to p1 in an arc, tumbling, and
## breaks it there.
func _b14_rock_fly(rock: Dictionary, p0: Vector2, p1: Vector2, frames: int, high: float) -> void:
	sfx("throw", 0.7)
	for i in frames:
		var k := (i + 1.0) / frames
		rock["p"] = p0.lerp(p1, k) + Vector2(0, -sin(k * PI) * high)
		rock["rot"] = float(rock.get("rot", 0.0)) + 0.4
		await wait(1)
	rock["life"] = 0.0
	sfx("boom", 1.3, -3.0)
	_rock_bits(p1, int(rock["r"]) + 4, 0, 130.0)


## Hekatonkheir far critical: his hands tear rocks out of the ground all round him and he
## throws them one after another, then heaves up one the size of a cart with every arm he has
## and brings it down on the foe.
func anim_titan_volley(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("lowwind", {"fan": 1.0})
	sfx("boom", 1.2, -3.0)
	shake = 4.0
	var rocks: Array = []
	var spots := [Vector2(-dir * 18.0, -58.0), Vector2(dir * 2.0, -72.0), Vector2(dir * 18.0, -56.0)]
	for k in 3:
		var at: Vector2 = a.position + Vector2(spots[k].x, 0.0)
		_dirt_bits(at, 6, 140.0)
		rocks.append(_custom(_draw_b13_boulder, at, {"r": 4.5, "rot": k * 1.3}))
	for i in 12:
		var f := (i + 1) / 12.0
		for k in 3:
			rocks[k]["p"] = a.position + Vector2(spots[k].x, 0.0).lerp(spots[k], 1.0 - (1.0 - f) * (1.0 - f))
		a.set_pose("crit_ready", {"fan": 1.0})
		await wait(1)
	d.reacting = true
	for k in 3:
		a.set_pose("thrust" if k % 2 == 0 else "slash", {"fists": 0.7})
		var to := _mid(d) + Vector2(0, (k - 1) * 6.0)
		await _b14_rock_fly(rocks[k], rocks[k]["p"], to, 8, 8.0)
		_light_hit(a, d)
		d.set_pose("hurt", {"lean": -8 - k * 5})
		await wait(2)
	# the big one
	var top := a.position + Vector2(-dir * 2.0, -78.0)
	var big := _custom(_draw_b13_boulder, a.position + Vector2(dir * 10.0, 0.0), {"r": 12.0})
	_dirt_bits(a.position + Vector2(dir * 10.0, 0.0), 12, 170.0)
	sfx("boom", 0.9)
	shake = 6.0
	var b0: Vector2 = big["p"]
	for i in 12:
		var f := (i + 1) / 12.0
		big["p"] = b0.lerp(top, f)
		a.set_pose("windup", {"hold": f, "arm": -85})
		await wait(1)
	await wait(6)
	a.set_pose("slash", {"fists": 1.0})
	var p1 := Vector2(d.position.x, d.position.y - 14.0 - _tall(d) * 0.5)
	await _b14_rock_fly(big, top, p1, 10, 10.0)
	impact(a, d, true)
	shake = 13.0
	_rock_bits(p1, 20, dir, 190.0)
	fx.append({"type": "tremor", "p": Vector2(d.position.x, GROUND), "col": Color(1.0, 0.86, 0.6), "r": 6.0, "life": 1.0, "age": 0.0})
	await _stay_hurt(d, 14, {"lean": 14, "crouch": 10})
	await _crit_end(a, d)


## Hekatonkheir close critical: a storm of fists, too many to count, from every side at once;
## then all of them rise together and hammer down.
func anim_hundred_hands(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _b8_step_in(a, d, a.reach - 6.0, 8, "run")
	d.reacting = true
	for i in 26:
		a.set_pose("thrust", {"fists": 1.0, "flurry": true, "arm": -10.0 + sin(i * 2.3) * 25.0})
		if i % 3 == 0:
			var hp := _mid(d) + Vector2(-dir * 4.0, rng.randf_range(-12, 10))
			_streak_fx(hp - Vector2(dir * 8.0, 0), 12.0)
			_sparks(hp, dir, 3)
			sfx("hit", rng.randf_range(0.9, 1.3), -6.0)
		if i % 6 == 0:
			_light_hit(a, d)
		d.set_pose("hurt", {"lean": -12 + sin(i * 1.9) * 6.0})
		d.position.x += dir * 0.3
		await wait(1)
	for i in 8:
		a.set_pose("windup", {"hold": (i + 1) / 8.0, "arm": -85})
		await wait(1)
	await wait(4)
	a.set_pose("slash", {"fists": 1.0, "crouch": 7})
	impact(a, d, true)
	sfx("boom", 0.7, 3.0)
	shake = 13.0
	fx.append({"type": "tremor", "p": Vector2(d.position.x, GROUND), "col": Color(1.0, 0.86, 0.6), "r": 6.0, "life": 1.0, "age": 0.0})
	_rock_bits(Vector2(d.position.x, GROUND - 3.0), 12, 0, 160.0)
	await _stay_hurt(d, 16, {"lean": 16, "crouch": 10})
	await _crit_end(a, d)


# ---- the asura ----

## Asura far critical: the ring of fire behind his head blazes up, he leaps high over the field,
## and comes down on the foe with all six fists; a ring of fire runs out along the ground.
func anim_halo_descent(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crouch_low", {"blaze": 1.0, "wrath": true})
	await wait(6)
	sfx("fire", 1.0)
	var p0 := a.position
	var land := Vector2(clampf(d.position.x - dir * (_reach(a, d) - 6.0), 16.0, W - 16.0), GROUND)
	var top := Vector2(lerpf(p0.x, land.x, 0.75), GROUND - 76.0)
	a.trail = true
	for i in 16:
		var f := (i + 1) / 16.0
		a.position = p0.lerp(top, f) + Vector2(0, -sin(f * PI) * 10.0)
		a.set_pose("jump", {"blaze": 1.0, "wrath": true})
		await wait(1)
	a.trail = false
	a.set_pose("crit_ready", {"blaze": 1.0, "wrath": true, "fan": 1.0})
	for i in 18:
		_embers(a.position + Vector2(0, -40), 1, 14.0)
		await wait(1)
	a.trail = true
	for i in 6:
		a.position = top.lerp(land, (i + 1) / 6.0)
		a.set_pose("plunge", {"blaze": 1.0, "wrath": true})
		await wait(1)
	a.trail = false
	a.position = land
	a.set_pose("slash", {"fists": 1.0, "crouch": 7, "blaze": 1.0, "wrath": true})
	impact(a, d, true)
	sfx("boom", 0.8)
	shake = 11.0
	fx.append({"type": "tremor", "p": Vector2(d.position.x, GROUND), "col": Color(1.0, 0.6, 0.25), "r": 6.0, "life": 1.0, "age": 0.0})
	for i in 10:
		var s := -1.0 if i % 2 == 0 else 1.0
		fx.append({"type": "ember", "p": Vector2(d.position.x + s * (i / 2) * 6.0, GROUND - 2.0), "v": Vector2(s * 40.0, -rng.randf_range(20, 60)), "r": 3.0, "col": B14_MAGMA[i % 3], "life": 1.0, "age": 0.0})
	await _skid(d, dir * (4.0 if _hefty(d) else 14.0), 16, {"lean": -26})
	await _crit_end(a, d)


## Asura close critical: his face turns fierce, and the six fists land one after another, each
## from a different arm; the last two arms drive in together.
func anim_six_armed_fury(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _b8_step_in(a, d, a.reach, 8, "run")
	a.set_pose("ready", {"wrath": true, "blaze": 0.6})
	await wait(5)
	d.reacting = true
	var angs := [-30.0, 20.0, -5.0, 35.0, -20.0]
	for k in 5:
		a.set_pose("thrust" if k % 2 == 0 else "slash", {"wrath": true, "blaze": 0.6, "fists": 0.6, "arm": angs[k], "ext": 1.0})
		var hp := _mid(d) + Vector2(-dir * 4.0, angs[k] * 0.25)
		_streak_fx(hp - Vector2(dir * 8.0, 0), 14.0)
		_sparks(hp, dir, 4)
		_light_hit(a, d)
		sfx("hit", 1.0 + k * 0.06, -4.0)
		d.set_pose("hurt", {"lean": -8 - k * 3})
		await wait(5)
	a.set_pose("windup", {"wrath": true, "blaze": 1.0, "hold": 0.6})
	await wait(8)
	a.set_pose("thrust", {"wrath": true, "blaze": 1.0, "fists": 1.0, "ext": 2.0})
	_streak_fx(_mid(d) - Vector2(dir * 10.0, 0), 24.0)
	impact(a, d, true)
	sfx("boom", 1.1)
	shake = 10.0
	fx.append({"type": "kiring", "p": _mid(d), "r": 5.0, "life": 1.0, "age": 0.0})
	_burst(_mid(d), 10, B14_MAGMA[2], B14_MAGMA[0], 120.0)
	await _skid(d, dir * (5.0 if _hefty(d) else 18.0), 16, {"lean": -28})
	await _crit_end(a, d)


# ---- the god of combat ----

## The god of combat at range: he draws back and hurls a javelin of lightning; his own spear
## stays in his hand.
func _b14_thunder_javelin(a: Fighter, d: Fighter, outcome: String) -> void:
	var dir := a.facing
	a.set_pose("thrust_wind", {"arm": -150, "sword": -10})
	a.glint = 1.0
	await wait(10)
	a.set_pose("thrust")
	var p0 := _whip_tip(a)
	var p1 := _mid(d) + Vector2(-dir * 4, 0)
	if outcome == "miss":
		_dodge(d, _away(a, d))
		p1 = Vector2(d.position.x + dir * 40.0, d.position.y - 16.0)
	await _b14_javelin_fly(p0, p1, 8)
	if outcome != "miss":
		_b9_zap(p1, Color(0.7, 0.9, 1.0))
		impact(a, d, outcome == "crit")
	await wait(12)
	a.set_pose("ready")
	a.stance = "neutral"
	await wait(6)


## A javelin of lightning flying straight from p0 to p1 over "frames".
func _b14_javelin_fly(p0: Vector2, p1: Vector2, frames: int) -> void:
	sfx("thunder", 1.4, -6.0)
	var jv := _custom(_draw_b14_javelin, p0, {"ang": (p1 - p0).angle()})
	for i in frames:
		jv["p"] = p0.lerp(p1, (i + 1.0) / frames)
		await wait(1)
	jv["life"] = 0.0
	_burst(p1, 10, Color.WHITE, Color(0.6, 0.85, 1.0), 120.0)


## God of combat far critical: he raises the spear and the arms of light behind him call down
## the arsenal of heaven; a sword, an axe and a hammer of gold fall on the foe one after
## another, and he hurls the lightning after them.
func anim_arsenal_of_heaven(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready", {"ghost": 1.0})
	sfx("shine", 1.0)
	var arms: Array = []
	for k in 3:
		var at := Vector2(d.position.x + (k - 1) * 14.0, GROUND - 92.0 - _tall(d) + absf(k - 1) * 8.0)
		arms.append(_custom(_draw_b14_arm, at, {"kind": [0, 1, 3][k], "ang": PI * 0.5, "life": 0.0, "s": 1.5}))
		for i in 5:
			arms[k]["life"] = (i + 1) / 5.0
			await wait(1)
	await wait(4)
	d.reacting = true
	for k in 3:
		var e: Dictionary = arms[k]
		var p0: Vector2 = e["p"]
		var p1 := Vector2(d.position.x + (k - 1) * 3.0, d.position.y - 40.0 - _tall(d) * 0.6)
		for i in 5:
			e["p"] = p0.lerp(p1, (i + 1) / 5.0)
			await wait(1)
		e["fade"] = 4.0
		_sparks(_mid(d), dir, 6)
		_light_hit(a, d)
		sfx("armor", 1.2, -2.0)
		d.set_pose("hurt", {"lean": -10 - k * 4, "crouch": 2 + k})
		await wait(3)
	a.set_pose("thrust_wind", {"arm": -150, "sword": -10, "ghost": 1.0})
	a.glint = 1.0
	await wait(8)
	a.set_pose("thrust", {"ghost": 1.0})
	var p0j := _whip_tip(a)
	var tp := _mid(d)
	await _b14_javelin_fly(p0j, tp, 7)
	impact(a, d, true)
	_b9_zap(Vector2(d.position.x, d.position.y - 10.0), Color(0.7, 0.9, 1.0))
	flash = 0.7
	shake = 10.0
	sfx("thunder", 0.9)
	await _skid(d, dir * (4.0 if _hefty(d) else 16.0), 16, {"lean": -28})
	await _crit_end(a, d)


## God of combat close critical: his arms of light each take up a weapon, a sword and an axe,
## and cut; then the lightning spear drives home and thunder answers it.
func anim_four_armed_war(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _b8_step_in(a, d, a.reach - 4.0, 8, "run")
	a.set_pose("ready", {"ghost": 1.0})
	var sh := a.position + Vector2(-dir * 2.0, -46.0)
	var sword := _custom(_draw_b14_arm, sh + Vector2(dir * 6.0, -4.0), {"kind": 0, "ang": -PI * 0.5, "life": 0.0, "s": 1.3})
	var axe := _custom(_draw_b14_arm, sh + Vector2(-dir * 6.0, -2.0), {"kind": 1, "ang": -PI * 0.5, "life": 0.0, "s": 1.3})
	sfx("shine", 1.2)
	for i in 6:
		sword["life"] = (i + 1) / 6.0
		axe["life"] = (i + 1) / 6.0
		await wait(1)
	await wait(4)
	d.reacting = true
	var dirv := Vector2(dir, 0)
	for e: Dictionary in [sword, axe]:
		var a0: float = -PI * 0.5
		var a1 := dirv.angle() + 0.7 * (1.0 if dir > 0 else -1.0)
		sfx("swing", 1.1)
		for i in 4:
			var f := (i + 1) / 4.0
			e["ang"] = lerp_angle(a0, a1, f)
			e["p"] = Vector2(e["p"]).lerp(Vector2(d.position.x - dir * 22.0, d.position.y - 40.0), 0.35)
			await wait(1)
		e["fade"] = 4.0
		fx.append({"type": "slice", "p": _mid(d), "len": 34.0, "life": 1.0, "age": 0.0})
		_light_hit(a, d)
		d.set_pose("hurt", {"lean": -14})
		await wait(5)
	a.set_pose("thrust_wind", {"ghost": 1.0})
	await wait(7)
	a.set_pose("thrust", {"ghost": 1.0})
	_streak_fx(_mid(d) - Vector2(dir * 8.0, 0), 22.0)
	impact(a, d, true)
	_b9_zap(Vector2(d.position.x, d.position.y - 12.0), Color(0.7, 0.9, 1.0))
	flash = 0.7
	shake = 10.0
	sfx("thunder", 1.0)
	await _skid(d, dir * (4.0 if _hefty(d) else 16.0), 16, {"lean": -28})
	await _crit_end(a, d)


# ---- batch 15: the shapeshifters, and the mushroom monster ----

const GOO_COL := Color(0.78, 0.6, 1.0)  # the slime shifter's goo
const SPORE_COL := Color(0.92, 0.9, 0.55)

## The cloth colours turned round the wheel, so a copy reads apart from the one it copies: a
## mirror match, and the doppelganger's Mimic.
const ALT_KEYS := ["petal", "petal2", "pelt", "fur", "tunic", "tunic2", "coat", "arm", "arm2", "band", "pants", "shield", "mane"]


## pal with its cloth colours turned round the wheel (ALT_KEYS). "wide" turns every colour
## but skin, eyes, mouth and steel, for a copy of someone whose colours have names of their
## own (the mushroom's cap, a beast's hide): the doppelganger's Mimic.
func _alt_colors(pal: Dictionary, wide := false) -> Dictionary:
	var out := pal.duplicate()
	for k in (out.keys() if wide else ALT_KEYS):
		if wide and k in ["skin", "skin2", "eye", "mouth", "blade", "blade_hi"]:
			continue
		if out.has(k) and out[k] is Color:
			var c: Color = out[k]
			out[k] = Color.from_hsv(fmod(c.h + 0.45, 1.0), c.s, c.v * 0.9, c.a)
	return out


## pal with every colour half way to the slime shifter's purple goo: its Mimic.
func _goo_colors(pal: Dictionary) -> Dictionary:
	var out := pal.duplicate()
	for k in out:
		if out[k] is Color:
			var c: Color = out[k]
			out[k] = c.lerp(GOO_COL, 0.5).lightened(0.08)
	return out


## A puddle of purple goo on the ground at p, r wide, its edge wobbling, a shine on it.
func _draw_goopool(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var r: float = e["r"]
	if r < 1.0:
		return
	for o: float in [1.4, 0.0]:
		var pts := PackedVector2Array()
		for i in 24:
			var ang := i / 24.0 * TAU
			var q := r * (1.0 + 0.08 * sin(ang * 4.0 + e["age"] * 7.0)) + o
			pts.append(p + Vector2(cos(ang) * q, sin(ang) * (q * 0.22 + o * 0.4)))
		L.draw_colored_polygon(pts, Color(0.35, 0.2, 0.55, e["life"]) if o > 0.0 else Color(GOO_COL, 0.9 * e["life"]))
	L.draw_line(p + Vector2(-r * 0.5, -r * 0.08), p + Vector2(-r * 0.1, -r * 0.12), Color(1, 1, 1, 0.5 * e["life"]), 1.0)


## MIMIC: m takes on foe's shape (Fighter.mimic_as), each shapeshifter in its own way. The
## boogieman sinks into its own shadow and stands up out of it as the foe, still a shadow (as
## the Dark Elf's is in Your Own Shadow). The doppelganger folds its wings round itself and
## opens them as the foe, in other colours. The slime shifter slumps into a puddle and pulls
## itself up out of it in the foe's shape, in goo. The apparition thins away into mist, and
## the mist draws together into the foe's shape, gone pale and cold. Anyone else (Corin in the demo) just fades
## through. Then the HUD's numbers flicker over to the foe's.
func _b15_shift(m: Fighter, foe: Fighter) -> void:
	var kind := m.cls
	var src: Fighter = (allies if m == player else foes)[foe.cls]
	var colours: Dictionary = src.get_meta("base_pal", src.pal).duplicate()
	if kind == "slimeshifter":
		colours = _goo_colors(colours)
	elif kind == "apparition":
		colours = _b18_ghost_colors(colours)
	elif kind == "imposter":
		colours = _b19_false_colors(colours)
	else:
		colours = _alt_colors(colours, true)
	var at := Vector2(m.position.x, GROUND)
	_proc_label(m, "mimic")
	m.glint = 1.0
	var pool := {}
	var ts: Array = []
	match kind:
		"imposter":
			sfx("dark", 0.9)
			ts = _b19_tendrils(at, 9.0, 30.0)
		"boogieman":
			pool = _custom_back(_draw_shadowpool, at + Vector2(0, 2), {"r": 0.0})
			sfx("dark", 0.8, 3.0)
		"slimeshifter":
			pool = _custom_back(_draw_goopool, at + Vector2(0, 1), {"r": 0.0})
			sfx("water", 0.8)
		"doppelganger":
			sfx("wind", 1.2)
		"apparition":
			sfx("ward", 0.7)
			sfx("dark", 1.0, -3.0)
		_:
			sfx("dark", 1.2)
	# the true form goes
	for i in 16:
		var f := (i + 1) / 16.0
		match kind:
			"imposter":
				m.set_pose("crit_ready", {"spread": f, "unmask": f})
				for t: Dictionary in ts:
					t["k"] = f
					t["grip"] = f
				m.alpha = 1.0 - maxf(0.0, f - 0.5) * 2.0
			"boogieman":
				pool["r"] = 20.0 * f
				m.set_pose("crouch_low", {"crouch": 4 + i * 0.5})
				m.alpha = 1.0 - f
			"slimeshifter":
				pool["r"] = 18.0 * f
				m.set_pose("idle", {"down": f})
				m.alpha = 1.0 - f * f
			"doppelganger":
				m.set_pose("idle", {"wrap": minf(1.0, f * 1.4), "lean": 0})
				m.flash = maxf(0.0, (f - 0.6) * 2.5)
			"apparition":
				m.alpha = 1.0 - f
				if i % 2 == 0:
					_wisp(_mid(m) + Vector2(rng.randf_range(-7, 7), rng.randf_range(-10, 8)), Vector2(rng.randf_range(-6, 6), -26), Color(0.82, 0.94, 1.0))
			_:
				m.alpha = 1.0 - f
		await wait(1)
	m.mimic_as(src, colours)
	m.weapon = foe.weapon
	m.spell_i = 0
	var full := m.size
	m.set_pose("ready")
	if kind == "doppelganger":
		_burst(_mid(m), 18, Color(1, 1, 1), Color(0.85, 0.85, 0.95), 110.0)
		sfx("shine", 0.9)
	elif kind == "slimeshifter":
		sfx("water", 1.2)
	# and the foe's shape comes
	for i in 16:
		var f := (i + 1) / 16.0
		var g := smoothstep(0.0, 1.0, f)
		match kind:
			"imposter":
				m.alpha = f
				for t: Dictionary in ts:
					t["k"] = 1.0 - f
			"boogieman":
				m.alpha = f
				m.size = full * lerpf(0.35, 1.0, g)
				pool["r"] = 20.0 * (1.0 - f * 0.7)
			"slimeshifter":
				m.alpha = f
				m.size = full * lerpf(0.2, 1.0, g)
				pool["r"] = 18.0 * (1.0 - f * 0.8)
				if i % 3 == 0:
					_burst(m.position + Vector2(rng.randf_range(-8, 8), -12.0 * g), 3, GOO_COL, Color(0.95, 0.85, 1.0), 50.0)
			"doppelganger":
				m.flash = 1.0 - f
			"apparition":
				m.alpha = f * f
				if i % 3 == 0:
					var from := _mid(m) + Vector2.from_angle(rng.randf() * TAU) * 18.0
					_wisp(from, (_mid(m) - from) * 3.0, Color(0.82, 0.94, 1.0))
			_:
				m.alpha = f
		await wait(1)
	m.size = full
	m.alpha = 1.0
	if not pool.is_empty():
		pool["fade"] = 3.0
	for t: Dictionary in ts:
		t["life"] = 0.0
	m.disarm_t = 1.2
	m.hex_t = 1.2
	m.hype_t = 1.2
	await wait(28)


## The shapeshifters' basic blow: a long-armed claw swing from high, or a rising rake from low.
## Each leaves its own colour on the claw marks.
func _b15_claw(a: Fighter, d: Fighter, outcome: String) -> void:
	var dir := a.facing
	var tint := Color(0.75, 0.45, 1.0) if a.shady else Color(0.95, 0.95, 1.0)
	if a.stance == "low":
		a.set_pose("lowwind")
		if outcome == "miss":
			_dodge(d, _away(a, d))
		await wait(6)
		a.set_pose("slash_up", {"echo": 2})
		_arc(a, 80, -90, 26, tint)
		if outcome != "miss":
			impact(a, d, false)
			_claw_fx(a, d, false)
		a.stance = "high"
		await wait(14)
		return
	var windup: int = {"neutral": 9, "dodged": 7, "high": 5}.get(a.stance, 9)
	a.set_pose("windup")
	if outcome == "miss":
		_dodge(d, _away(a, d))
	await wait(windup)
	a.set_pose("slash", {"echo": 2})
	_arc(a, -110, 70, 26, tint)
	if outcome != "miss":
		impact(a, d, false)
		_claw_fx(a, d, true)
	_streak_fx(a.position + Vector2(dir * 18, -24), 14.0)
	a.stance = "low"
	await wait(14)


# ---- the boogieman ----

## Two red eyes in the dark at p, "k" (0 to 1) how open they are.
func _draw_redeyes(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var a: float = e["life"]
	var k: float = e["k"]
	for x: float in [-2.2, 2.2]:
		var q := p + Vector2(x, 0)
		L.draw_circle(q, 4.0, Color(1.0, 0.15, 0.2, 0.22 * a * k))
		if k > 0.3:
			L.draw_circle(q, 1.5, Color(1.0, 0.25, 0.3, a))
			L.draw_circle(q, 0.7, Color(1.0, 0.85, 0.85, a))
		else:
			L.draw_line(q - Vector2(1.6, 0), q + Vector2(1.6, 0), Color(1.0, 0.25, 0.3, a), 1.0)


## Where a's eyes are on screen.
func _eye_pt(a: Fighter) -> Vector2:
	return a.position + Vector2(a.facing * a._eye.x, a._eye.y) * Fighter.S * a.size


## Boogieman far critical: the lights go out. All that is left is two red eyes, and they come
## across the dark to the foe. Claws flash out of the black, once, twice, and the third time
## the lights come back up on the boogieman standing over them.
func anim_lights_out(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready")
	sfx("dark", 0.7, 4.0)
	var eyes := _custom(_draw_redeyes, _eye_pt(a), {"k": 1.0})
	var d0 := dim
	for i in 10:
		var f := (i + 1) / 10.0
		dim = lerpf(d0, 1.0, f)
		a.alpha = 1.0 - f
		d.modulate = Color.WHITE.lerp(Color(0.28, 0.24, 0.36), f)
		await wait(1)
	# the eyes cross the dark, and blink once on the way
	var p0: Vector2 = eyes["p"]
	var p1 := Vector2(d.position.x - dir * 16.0, _mid(d).y - 8.0)
	for i in 16:
		var f := smoothstep(0.0, 1.0, (i + 1) / 16.0)
		eyes["p"] = p0.lerp(p1, f) + Vector2(0, sin(f * PI) * 3.0)
		eyes["k"] = 0.0 if i in [8, 9, 10] else 1.0
		await wait(1)
	await wait(6)
	# out of the black
	d.reacting = true
	for k in 2:
		var dn := k == 0
		fx.append({"type": "claw", "p": _mid(d), "d": Vector2(dir * 0.5, 1.0 if dn else -1.0).normalized(), "life": 1.0, "age": 0.0})
		_hanging_cut(_mid(d), (50.0 if dn else -50.0) * dir, 40.0, Color(0.8, 0.5, 1.0))["fade"] = 3.0
		_light_hit(a, d)
		sfx("knife", 0.8 + k * 0.2, 2.0)
		d.set_pose("hurt", {"lean": 14 - k * 22, "crouch": 4})
		await wait(8)
	# the lights come back up on it
	eyes["life"] = 0.0
	a.position.x = clampf(d.position.x - dir * (_reach(a, d) - 2.0), 16.0, W - 16.0)
	a.alpha = 1.0
	a.set_pose("slash", {"echo": 3, "grin": 1.0})
	_arc(a, -120, 80, 32, Color(0.8, 0.5, 1.0))
	fx.append({"type": "claw", "p": _mid(d), "d": Vector2(dir * 0.3, 1.0).normalized(), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	d.modulate = Color.WHITE
	dim = d0
	shake = 10.0
	_embers(_mid(d), 18, 10.0, Color(0.75, 0.45, 1.0))
	await _skid(d, dir * (6.0 if _hefty(d) else 20.0), 14, {"lean": -30})
	await wait(14)
	await _crit_end(a, d)


## Boogieman close critical: boo. It stands up to its full height, half as big again and
## more, leaning over the foe and grinning; then both hands come down.
func anim_boo(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var s0 := a.size
	var big := s0 * (1.5 if _hefty(d) else 1.85)
	a.position.x = clampf(d.position.x - dir * (_reach(a, d) - 6.0), 16.0, W - 16.0)
	sfx("dark", 0.6, 5.0)
	sfx("roar", 0.6, -6.0)
	for i in 14:
		var f := smoothstep(0.0, 1.0, (i + 1) / 14.0)
		a.size = lerpf(s0, big, f)
		a.set_pose("crit_ready", {"lean": lerpf(4.0, 30.0, f), "arm": -70, "arm2": -110, "grin": 1.0})
		if i % 4 == 0:
			shake = 2.0
		await wait(1)
	await wait(20)
	a.set_pose("windup", {"lean": 10, "arm": -150, "arm2": -160, "grin": 1.0})
	await wait(5)
	a.set_pose("slash", {"lean": 44, "arm": 70, "arm2": 60, "grin": 1.0, "echo": 3})
	for s: float in [-1.0, 1.0]:
		fx.append({"type": "claw", "p": _mid(d) + Vector2(s * 4.0, -6.0), "d": Vector2(dir * 0.25, 1.0).normalized(), "life": 1.0, "age": 0.0})
	_hanging_cut(_mid(d), 80.0 * dir, 60.0, Color(0.8, 0.5, 1.0))["fade"] = 2.5
	impact(a, d, true)
	shake = 12.0
	_dust(d.position)
	d.reacting = true
	d.set_pose("hurt", {"lean": 20, "crouch": 9})
	await wait(16)
	for i in 10:
		var f := (i + 1) / 10.0
		a.size = lerpf(big, s0, f)
		a.set_pose("ready", {"grin": 1.0 - f})
		await wait(1)
	a.size = s0
	await _crit_end(a, d)


# ---- the doppelganger ----

## Doppelganger far critical: it glides in on open wings and splits in two, white copies of
## itself that go through the foe from both sides at once, high and low, and cross in an X. They
## come back together on the far side, and the X hangs in the air a moment.
func anim_split_image(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.trail = true
	var stop := d.position.x - dir * (_reach(a, d) + 12.0)
	while absf(stop - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, stop, 9.0)
		a.set_pose("crit_dash", {"spread": 1.0})
		await wait(1)
	a.trail = false
	# it splits
	sfx("shine", 1.2)
	var x0 := a.position.x
	var x1 := _far_side(d, dir, _reach(a, d) - 2.0)
	var ways := [-1.0, 1.0]
	var tint := Color(0.96, 0.96, 1.0)
	var copies: Array = []
	for w: float in ways:
		copies.append({"pos": a.position, "pose": _pose_for(a, "through", {"spread": 1.0}), "facing": dir, "a": 0.9, "tint": tint})
	a.clones = copies
	a.alpha = 0.0
	for i in 5:
		for j in 2:
			copies[j]["pos"] = Vector2(x0, GROUND + float(ways[j]) * 6.0 * (i + 1) / 5.0)
		await wait(1)
	# through, high and low
	var hit := false
	for i in 10:
		var f := (i + 1) / 10.0
		for j in 2:
			copies[j]["pos"] = Vector2(lerpf(x0, x1, f), GROUND + float(ways[j]) * 6.0 * (1.0 - f) - (1.0 - float(ways[j])) * 8.0 * sin(f * PI))
		if f >= 0.5 and not hit:
			hit = true
			d.reacting = true
			_light_hit(a, d)
			d.set_pose("hurt", {"lean": 10})
		await wait(1)
	# together again, on the far side
	a.position.x = x1
	a.facing = -dir
	a.clones = []
	a.alpha = 1.0
	a.set_pose("slash", {"spread": 0.8, "echo": 2})
	for s: float in [-1.0, 1.0]:
		_hanging_cut(_mid(d), 45.0 * s, 64.0, Color(0.9, 0.9, 1.0))["fade"] = 1.6
	impact(a, d, true)
	shake = 9.0
	flash = 0.5
	_burst(_mid(d), 16, Color(1, 1, 1), Color(0.8, 0.8, 0.95), 120.0)
	d.set_pose("hurt", {"lean": -20, "crouch": 6})
	await wait(22)
	await _crit_end(a, d)


## A white glow wrapped round p, "k" (0 to 1) how bright, like a cocoon of wings shut tight.
func _draw_whitecocoon(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var k: float = e["k"] * e["life"]
	var rx: float = e["rx"]
	var ry: float = e["ry"]
	for i in 3:
		var s := 1.0 + i * 0.25
		var pts := PackedVector2Array()
		for j in 20:
			var ang := j / 20.0 * TAU
			pts.append(p + Vector2(cos(ang) * rx * s, sin(ang) * ry * s))
		L.draw_colored_polygon(pts, Color(1, 1, 1, k * (0.45 - i * 0.13)))


## Doppelganger close critical: white out. It steps right in, folds its wings round the foe
## and itself, and the two of them go white inside them. Claws come through the white, and
## the wings fly open on the last one.
func anim_white_out(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var x0 := clampf(d.position.x - dir * (10.0 + d.front_pad * 0.5), 16.0, W - 16.0)
	for i in 6:
		a.position.x = lerpf(a.position.x, x0, 0.5)
		a.set_pose("charge", {"spread": 1.0})
		await wait(1)
	a.position.x = x0
	sfx("wind", 0.9)
	for i in 8:
		a.set_pose("ready", {"wrap": (i + 1) / 8.0, "lean": 20, "arm": 10})
		await wait(1)
	var mid := Vector2((a.position.x + d.position.x) * 0.5, _mid(d).y + 2.0)
	var glow := _custom(_draw_whitecocoon, mid, {"k": 0.0, "rx": 16.0 + d.front_pad * 0.5, "ry": 24.0 + _tall(d) * 0.5})
	sfx("shine", 0.8)
	for i in 8:
		glow["k"] = (i + 1) / 8.0
		await wait(1)
	d.reacting = true
	for k in 2:
		fx.append({"type": "claw", "p": _mid(d) + Vector2(dir * 6.0, 0), "d": Vector2(dir, -0.6 + k * 1.2).normalized(), "life": 1.0, "age": 0.0})
		_light_hit(a, d)
		sfx("knife", 1.2 + k * 0.15, 2.0)
		d.set_pose("hurt", {"lean": 12 - k * 20})
		await wait(7)
	a.set_pose("thrust", {"spread": 1.0, "wrap": 0.0, "echo": 3})
	glow["fade"] = 4.0
	flash = 0.8
	impact(a, d, true)
	shake = 10.0
	for i in 14:
		fx.append({"type": "spark", "p": mid, "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(60, 140), "col": Color(1, 1, 1), "life": 1.0, "age": 0.0})
	await _skid(d, dir * (6.0 if _hefty(d) else 24.0), 15, {"lean": -30})
	await wait(10)
	await _crit_end(a, d)


# ---- the slime shifter ----

## A great hammer of goo grown up out of the slime: a thick stalk from "b" (its root) "len" long,
## leaning "ang" radians off straight up, ending in a wide mallet head; "k" (0 to 1) is how far
## it has grown.
func _draw_goohammer(L: CanvasItem, e: Dictionary) -> void:
	var a: float = e["life"]
	var k: float = e["k"]
	if k <= 0.01:
		return
	var b: Vector2 = e["b"]
	var u := Vector2(0, -1).rotated(float(e["ang"]))
	var n := u.orthogonal()
	var top := b + u * float(e["len"]) * k
	var c0 := Color(GOO_COL, 0.92 * a)
	var c1 := Color(0.45, 0.26, 0.65, a)
	for o: float in [1.2, 0.0]:
		var c := c1 if o > 0.0 else c0
		L.draw_colored_polygon(PackedVector2Array([b - n * (5.0 + o), b + n * (5.0 + o), top + n * (3.0 + o), top - n * (3.0 + o)]), c)
		var hw := (13.0 + o) * k
		var hh := (8.0 + o) * k
		L.draw_colored_polygon(PackedVector2Array([top - n * hw - u * hh * 0.2, top + n * hw - u * hh * 0.2, top + n * hw * 0.92 + u * hh, top - n * hw * 0.92 + u * hh]), c)
	L.draw_line(top - n * 10.0 * k + u * 5.0 * k, top - n * 2.0 * k + u * 6.4 * k, Color(1, 1, 1, 0.55 * a), 1.0)


## Slime shifter far critical: goo hammer. It slides up, rears, and the top of it grows up and
## out into a great hammer of goo, held up high a moment, then brought down on the foe.
func anim_goo_hammer(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var stop := d.position.x - dir * (_reach(a, d) + 4.0)
	await _b12_rush(a, stop, 8.0, "run")
	a.set_pose("ready", {"rise": 1.0})
	sfx("water", 0.7)
	var root := a.position + Vector2(dir * 2.0, -24.0)
	var reach := absf(d.position.x - root.x) + 4.0
	var ham := _custom(_draw_goohammer, root, {"b": root, "ang": -dir * 0.25, "len": reach * 0.9, "k": 0.0})
	for i in 12:
		ham["k"] = smoothstep(0.0, 1.0, (i + 1) / 12.0)
		await wait(1)
	await wait(14)
	# down
	sfx("swing", 0.7)
	var a0: float = ham["ang"]
	var a1 := dir * 1.42
	for i in 5:
		ham["ang"] = lerpf(a0, a1, pow((i + 1) / 5.0, 2.0))
		a.set_pose("ready", {"rise": 1.0 - i * 0.2, "lunge": i * 0.6})
		await wait(1)
	a.set_pose("ready", {"dip": 1.0, "lunge": 3.0})
	impact(a, d, true)
	shake = 12.0
	sfx("water", 1.0, 3.0)
	_dust(d.position)
	_burst(Vector2(d.position.x, _mid(d).y - 10.0), 22, GOO_COL, Color(0.95, 0.85, 1.0), 150.0)
	d.reacting = true
	await _stay_hurt(d, 18, {"lean": 10, "crouch": 9})
	ham["fade"] = 4.0
	await wait(8)
	await _crit_end(a, d)


## Spikes of goo bursting out of the slime at p in every direction, "k" (0 to 1) how far out;
## the ones toward "dir" are longest ("long" px).
func _draw_goospikes(L: CanvasItem, e: Dictionary) -> void:
	var a: float = e["life"]
	var k: float = e["k"]
	if k <= 0.01:
		return
	var p: Vector2 = e["p"]
	var dir: float = e["dir"]
	for i in 11:
		var ang := -PI + PI * i / 10.0
		var v := Vector2.from_angle(ang)
		var toward := maxf(0.0, v.x * dir)
		var length := (14.0 + toward * (float(e["long"]) - 14.0)) * k * (0.85 + 0.15 * sin(i * 2.7))
		var n := v.orthogonal()
		for o: float in [1.2, 0.0]:
			var c := Color(0.45, 0.26, 0.65, a) if o > 0.0 else Color(GOO_COL, 0.95 * a)
			L.draw_colored_polygon(PackedVector2Array([p + n * (3.4 + o), p - n * (3.4 + o), p + v * (length + o * 1.5)]), c)


## Slime shifter close critical: spike out. It squashes down tight, a single spike jabs out
## at the foe, and then the whole of it bursts into a ball of spikes that runs them through
## and throws them up.
func anim_spike_out(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.position.x = clampf(d.position.x - dir * (_reach(a, d) - 8.0), 16.0, W - 16.0)
	for i in 8:
		a.set_pose("ready", {"dip": (i + 1) / 8.0})
		await wait(1)
	var c := a.position + Vector2(0, -9.0)
	var long := absf(d.position.x - c.x) + 10.0
	var jab := _custom(_draw_goospikes, c, {"k": 0.0, "dir": float(dir), "long": long})
	# one spike first
	sfx("water", 1.4)
	jab["k"] = 0.35
	a.set_pose("ready", {"dip": 0.4, "lunge": 2.0})
	_light_hit(a, d)
	d.reacting = true
	d.set_pose("hurt", {"lean": 8})
	await wait(4)
	jab["k"] = 0.0
	for i in 8:
		a.set_pose("ready", {"dip": 1.0})
		await wait(1)
	# then all of them
	sfx("water", 0.8, 3.0)
	sfx("knife", 0.7)
	for i in 4:
		jab["k"] = (i + 1) / 4.0
		a.set_pose("ready", {"rise": 0.6})
		await wait(1)
	impact(a, d, true)
	shake = 11.0
	_burst(_mid(d), 18, GOO_COL, Color(0.95, 0.85, 1.0), 140.0)
	await _into_air(d, 4.0 if _hefty(d) else 22.0, 18, -30.0)
	_dust(d.position)
	for i in 8:
		jab["k"] = 1.0 - (i + 1) / 8.0
		await wait(1)
	jab["life"] = 0.0
	a.set_pose("ready")
	await wait(8)
	await _crit_end(a, d)


# ---- the mushroom monster ----

## A cloud of spores puffed out at p, n motes drifting up and away.
func _spores(p: Vector2, n: int, spread := 10.0) -> void:
	for i in n:
		fx.append({"type": "spark", "p": p + Vector2(rng.randf_range(-spread, spread), rng.randf_range(-spread * 0.5, spread * 0.5)),
			"v": Vector2(rng.randf_range(-30, 30), -rng.randf_range(10, 45)), "col": SPORE_COL if i % 3 > 0 else Color(0.75, 0.85, 0.45),
			"life": 1.0, "age": 0.0})


## Pale threads of mycelium running along the ground from x0 to x1 (as far as "k", 0 to 1),
## branching as they go.
func _draw_mycelium(L: CanvasItem, e: Dictionary) -> void:
	var a: float = e["life"]
	var x0: float = e["x0"]
	var x1: float = e["x1"]
	var k: float = e["k"]
	var y := GROUND + 1.0
	for j in 3:
		var last := Vector2(x0, y)
		for i in 1 + int(k * 14.0):
			var u := (i + 1) / 15.0
			var q := Vector2(lerpf(x0, x1, u), y + sin(u * 20.0 + j * 2.1) * (1.2 + j * 0.6))
			L.draw_line(last, q, Color(0.95, 0.92, 0.8, 0.8 * a), 1.0)
			if i % 4 == 2:
				L.draw_line(q, q + Vector2(3.0 * sign(x1 - x0), -2.0 - j), Color(0.95, 0.92, 0.8, 0.6 * a), 1.0)
			last = q


## A giant toadstool at p, "h" tall (0: not up yet), its cap "w" wide.
func _draw_bigshroom(L: CanvasItem, e: Dictionary) -> void:
	var a: float = e["life"]
	var p: Vector2 = e["p"]
	var h: float = e["h"]
	if h <= 0.5:
		return
	var w: float = e["w"]
	var top := p + Vector2(0, -h)
	var sw := w * 0.22
	L.draw_colored_polygon(PackedVector2Array([p + Vector2(-sw - 1, 1), p + Vector2(sw + 1, 1), top + Vector2(sw * 0.7 + 1, 0), top + Vector2(-sw * 0.7 - 1, 0)]), Color(0.35, 0.25, 0.18, a))
	L.draw_colored_polygon(PackedVector2Array([p + Vector2(-sw, 0), p + Vector2(sw, 0), top + Vector2(sw * 0.7, 0), top + Vector2(-sw * 0.7, 0)]), Color(0.94, 0.88, 0.74, a))
	var cap := PackedVector2Array()
	var rim := PackedVector2Array()
	for i in 13:
		var ang := PI * i / 12.0
		cap.append(top + Vector2(cos(ang) * w, -sin(ang) * w * 0.62))
		rim.append(top + Vector2(cos(ang) * (w + 1.0), -sin(ang) * (w * 0.62 + 1.0)))
	rim.append(top + Vector2(-w - 1.0, 1.5))
	rim.append(top + Vector2(w + 1.0, 1.5))
	L.draw_colored_polygon(rim, Color(0.3, 0.08, 0.06, a))
	L.draw_colored_polygon(cap, Color(0.78, 0.22, 0.18, a))
	L.draw_rect(Rect2(top + Vector2(-w, -0.4), Vector2(w * 2.0, 1.6)), Color(0.88, 0.78, 0.6, a))
	for s: Vector2 in [Vector2(-0.5, 0.35), Vector2(0.15, 0.6), Vector2(0.6, 0.3)]:
		L.draw_circle(top + Vector2(s.x * w, -s.y * w * 0.62), maxf(1.0, w * 0.12), Color(1, 0.97, 0.9, a))


## Mushroom monster far critical: mycelium. It stamps, and pale threads run off through the
## ground with it trotting along behind them. It stamps again at the foe's feet, little
## toadstools pop up round them, and then a giant one comes up right underneath.
func anim_mycelium(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready", {"crouch": 5, "puff": 1.0})
	sfx("thud", 0.8)
	shake = 3.0
	_dust(a.position)
	_spores(a.position + Vector2(0, -26), 8)
	await wait(6)
	var stop := d.position.x - dir * (_reach(a, d) + 4.0)
	var threads := _custom_back(_draw_mycelium, a.position, {"x0": a.position.x, "x1": d.position.x + dir * 6.0, "k": 0.0})
	var k := 0
	while absf(stop - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, stop, 6.0)
		threads["k"] = minf(1.0, threads["k"] + 0.1)
		a.set_pose("run" if (k / 3) % 2 == 0 else "run2")
		k += 1
		await wait(1)
	while threads["k"] < 1.0:
		threads["k"] = minf(1.0, threads["k"] + 0.1)
		await wait(1)
	a.set_pose("ready", {"crouch": 6})
	sfx("thud", 1.0)
	_dust(a.position)
	# little ones round the foe's feet
	var at := Vector2(d.position.x, GROUND)
	var little: Array = []
	for s: float in [-1.0, 1.0]:
		little.append(_custom(_draw_bigshroom, at + Vector2(s * (14.0 + d.front_pad * 0.5), 0), {"h": 0.0, "w": 5.0}))
	for i in 5:
		for l: Dictionary in little:
			l["h"] = 9.0 * (i + 1) / 5.0
		await wait(1)
	_light_hit(a, d)
	d.reacting = true
	d.set_pose("hurt", {"lean": 8})
	_spores(at + Vector2(0, -8), 8, 14.0)
	await wait(8)
	# and the big one, right under them
	var big := _custom_back(_draw_bigshroom, at, {"h": 0.0, "w": 14.0 + d.front_pad * 0.4})
	sfx("boom", 0.8)
	var high := 4.0 if _hefty(d) else 26.0
	for i in 5:
		var f := (i + 1) / 5.0
		big["h"] = 24.0 * f
		d.position.y = GROUND - high * f
		d.set_pose("hurt", {"lean": -28})
		await wait(1)
	impact(a, d, true)
	shake = 10.0
	_spores(at + Vector2(0, -24), 20, 16.0)
	await wait(14)
	for i in 8:
		var f := (i + 1) / 8.0
		d.position.y = GROUND - high * (1.0 - f * f)
		big["h"] = 24.0 * (1.0 - f)
		for l: Dictionary in little:
			l["h"] = 9.0 * (1.0 - f)
		await wait(1)
	d.position.y = GROUND
	_dust(d.position)
	big["life"] = 0.0
	for l: Dictionary in little:
		l["life"] = 0.0
	threads["fade"] = 3.0
	await wait(6)
	await _crit_end(a, d)


## Mushroom monster close critical: cap slam. A butt with the cap to rock the foe, then the cap
## swells to three times its size, and it hops up and brings the whole of it down on their
## head. Spores everywhere.
func anim_cap_slam(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var x0 := clampf(d.position.x - dir * (_reach(a, d) - 2.0), 16.0, W - 16.0)
	a.position.x = x0
	a.set_pose("lowwind")
	await wait(5)
	a.set_pose("slash")
	_light_hit(a, d)
	d.reacting = true
	d.set_pose("hurt", {"lean": -14})
	_spores(_mid(d), 6)
	await wait(8)
	# the cap swells
	sfx("charge", 0.7, -4.0)
	for i in 12:
		var f := smoothstep(0.0, 1.0, (i + 1) / 12.0)
		a.set_pose("crit_ready", {"cap": lerpf(1.0, 2.6, f), "puff": f})
		await wait(1)
	await wait(6)
	# up, and down on them
	for i in 10:
		var f := (i + 1) / 10.0
		a.position = Vector2(lerpf(x0, x0 + dir * 4.0, f), GROUND - sin(f * PI * 0.5) * 26.0)
		a.set_pose("jump", {"cap": 2.6, "lean": -10.0 * f})
		await wait(1)
	for i in 4:
		var f := (i + 1) / 4.0
		a.position.y = GROUND - 26.0 * (1.0 - f)
		a.set_pose("slash", {"cap": 2.6, "lean": lerpf(0.0, 55.0, f)})
		await wait(1)
	a.position.y = GROUND
	impact(a, d, true)
	shake = 12.0
	sfx("thud", 0.6, 3.0)
	_dust(d.position)
	_dust(a.position)
	_spores(_mid(d) + Vector2(0, -6), 24, 18.0)
	d.set_pose("hurt", {"lean": 16, "crouch": 10})
	await _stay_hurt(d, 16, {"lean": 16, "crouch": 10})
	for i in 10:
		var f := (i + 1) / 10.0
		a.set_pose("ready", {"cap": lerpf(2.6, 1.0, f)})
		await wait(1)
	await _crit_end(a, d)


# ---- Detonates of their own ----

## A piece thrown off a Detonate: "kind" (gear, plate, spring, blade, key or bolt) in colour
## "col", flung from "p0" at "vel", falling and tumbling ("spin" a second) until it lands.
func _draw_scrap(L: CanvasItem, e: Dictionary) -> void:
	var t: float = e["age"]
	var p: Vector2 = Vector2(e["p0"]) + Vector2(e["vel"]) * t + Vector2(0, 300.0 * t * t)
	var rot: float = float(e["spin"]) * t
	if p.y >= GROUND - 1.0:
		if not e.has("rest"):
			e["rest"] = Vector2(p.x, rot)
		p = Vector2(e["rest"].x, GROUND - 1.0)
		rot = e["rest"].y
	var a: float = e["life"]
	var ink := Color(0.07, 0.04, 0.1, a)
	var c: Color = e["col"]
	c.a = a
	L.draw_set_transform(p, rot, Vector2.ONE)
	match String(e["kind"]):
		"gear":
			for k in 6:
				var v := Vector2.from_angle(k * TAU / 6.0)
				L.draw_line(v * 1.5, v * 4.6, ink, 3.0)
				L.draw_line(v * 1.5, v * 4.0, c, 1.6)
			L.draw_circle(Vector2.ZERO, 3.4, ink)
			L.draw_circle(Vector2.ZERO, 2.6, c)
			L.draw_circle(Vector2.ZERO, 0.9, ink)
		"plate":
			L.draw_rect(Rect2(-3.6, -2.4, 7.2, 4.8), ink)
			L.draw_rect(Rect2(-2.8, -1.6, 5.6, 3.2), c)
			L.draw_circle(Vector2(-1.6, 0), 0.5, c.lightened(0.35))
		"spring":
			var pts := PackedVector2Array()
			for k in 9:
				pts.append(Vector2(-6.0 + k * 1.5, 2.2 if k % 2 == 0 else -2.2))
			L.draw_polyline(pts, ink, 2.6)
			L.draw_polyline(pts, c, 1.2)
		"blade":
			L.draw_line(Vector2(-8, 0), Vector2(8, 0), ink, 3.0)
			L.draw_line(Vector2(-7, 0), Vector2(7, 0), c, 1.4)
			L.draw_circle(Vector2.ZERO, 1.6, ink)
		"key":
			L.draw_line(Vector2(0, 0), Vector2(0, 7), ink, 3.0)
			L.draw_line(Vector2(0, 0), Vector2(0, 7), c, 1.4)
			for s in [-1.0, 1.0]:
				L.draw_circle(Vector2(s * 3.4, -1.6), 3.2, ink)
				L.draw_circle(Vector2(s * 3.4, -1.6), 2.2, c)
				L.draw_circle(Vector2(s * 3.4, -1.6), 0.9, ink)
		_:
			L.draw_circle(Vector2.ZERO, 1.8, ink)
			L.draw_circle(Vector2.ZERO, 1.1, c)
	L.draw_set_transform(Vector2.ZERO)


## n pieces of scrap flung up and out from p, each a kind from "kinds" and a colour from "cols".
func _scrap(p: Vector2, n: int, kinds: Array, cols: Array, speed := 170.0) -> void:
	for i in n:
		var v := Vector2.from_angle(rng.randf_range(-PI * 0.92, -PI * 0.08)) * rng.randf_range(speed * 0.4, speed)
		_custom(_draw_scrap, p, {"p0": p, "vel": v, "spin": rng.randf_range(-14.0, 14.0), "kind": kinds[i % kinds.size()],
			"col": cols[i % cols.size()], "fade": rng.randf_range(0.5, 0.8)})


## A foe getting clear of a Detonate's blast: the usual dodge, then a hop further back.
func _clear_blast(d: Fighter, away: int) -> void:
	await _dodge(d, away)
	var x0 := d.position.x
	var x1 := clampf(x0 + away * 26.0, 20.0, W - 20.0)
	for i in 10:
		var f := (i + 1) / 10.0
		d.reacting = true
		d.position = Vector2(lerpf(x0, x1, f), GROUND - sin(f * PI) * 8.0)
		await wait(1)
	d.position.y = GROUND
	d.reacting = false


## Dark smoke rising off where something blew up, at p on the ground.
func _wreck_smoke(p: Vector2, n: int) -> void:
	for i in n:
		fx.append({"type": "puff", "p": p + Vector2(rng.randf_range(-8, 8), -rng.randf_range(2, 14)),
			"v": Vector2(rng.randf_range(-12, 12), -rng.randf_range(20, 40)), "r": rng.randf_range(2.2, 3.2),
			"col": Color(0.3, 0.3, 0.32), "life": 1.0, "age": 0.0})


## A ball of light "r" across at p, in "col", with a white-hot middle.
func _draw_core_orb(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var r: float = e["r"]
	var a: float = e["life"]
	var c: Color = e["col"]
	L.draw_circle(p, r * 1.6, Color(c.r, c.g, c.b, 0.22 * a))
	L.draw_circle(p, r, Color(c.r, c.g, c.b, 0.75 * a))
	L.draw_circle(p, r * 0.5, Color(1, 1, 1, 0.9 * a))


## MK-IX's Detonate, CORE BREACH: it clamps onto the foe, and the core in its chest swells
## past the porthole, light splitting out through the seams, until the whole golem goes up in
## one blast of crystal light and iron plate. (A foe who slips the grab is clear of it.)
func anim_core_breach(a: Fighter, d: Fighter, outcome: String) -> void:
	var dir := a.facing
	var miss := outcome == "miss"
	var gl: Color = a.pal.get("glow", Color(0.5, 1.0, 0.85))
	await _close_in(a, d)
	await _face(a, d)
	await _tween_dim(0.6, 10)
	a.set_pose("windup", {"arm": 120, "lean": -8})
	await wait(8)
	a.set_pose("thrust", {"lean": 24})
	if miss:
		_clear_blast(d, _away(a, d))
	else:
		d.reacting = true
		d.set_pose("hurt", {"lean": -10})
		sfx("block", 0.6)
		shake = 3.0
	await wait(6)
	var core := a.position + Vector2(dir * 4.0, -30.0)
	var orb := _custom(_draw_core_orb, core, {"r": 3.0, "col": gl})
	_callout("CORE BREACH.", a.position + Vector2(0, -78), gl)
	var line: Dictionary = fx.back()
	line["hold"] = true
	sfx("charge", 0.6)
	for i in 40:
		var f := (i + 1) / 40.0
		orb["r"] = 3.0 + f * f * 15.0
		a.flash = 0.35 if (i / maxi(1, 6 - i / 8)) % 2 == 0 else 0.0
		a.glint = 1.0
		a.set_pose("thrust", {"lean": 24 + sin(i * 2.3) * 3.0 * f})
		if i % 5 == 0:
			fx.append({"type": "puff", "p": a.position + Vector2(-dir * 9, -50), "v": Vector2(-dir * 10.0, -50.0), "r": 2.4,
				"life": 1.0, "age": 0.0})
		if i % 6 == 3:
			sfx("click", 0.8 + f, 2.0)
			_hanging_cut(core, rng.randf_range(0.0, 360.0), 14.0 + f * 26.0, gl)["fade"] = 3.0
		shake = maxf(shake, f * 3.0)
		if not miss:
			d.reacting = true
			d.set_pose("hurt", {"lean": -10 - f * 8})
		await wait(1)
	line["hold"] = false
	orb["fade"] = 4.0
	_sab_blast(core, true)
	_burst(core, 36, Color.WHITE, gl, 230.0)
	_ring_fx(core, 10.0)
	fx.append({"type": "circle", "p": a.position, "col": gl, "life": 1.0, "age": 0.0})
	flash = 1.0
	shake = 12.0
	_scrap(core, 18, ["plate", "bolt", "plate", "gear", "plate"], [a.pal.get("tunic", Color(0.42, 0.44, 0.47)), a.pal.get("brass", Color(0.78, 0.59, 0.18))], 200.0)
	_wreck_smoke(a.position, 8)
	a.alpha = 0.0  # nothing left of it but plate
	if not miss:
		impact(a, d, true)
		_skid(d, dir * (12.0 if _hefty(d) else 30.0), 14, {"lean": -30})
	await wait(26)
	await _tween_dim(0.0, 12)


## UNIT-7's Detonate, CRASH DIVE: it climbs, its lens blinks red faster and faster, and it
## drops on the foe rotors screaming; the drone goes up on impact, and one rotor blade goes
## spinning off on its own.
func anim_crash_dive(a: Fighter, d: Fighter, outcome: String) -> void:
	var dir := a.facing
	var miss := outcome == "miss"
	var sc := Fighter.S * a.size
	await _face(a, d)
	sfx("wind", 1.7)
	var alt := 20.0
	for i in 14:
		alt = 20.0 + (i + 1) * 1.6
		a.set_pose("crit_ready", {"alt": alt})
		await wait(1)
	for gap in [9, 7, 5, 4, 3, 2]:
		sfx("click", 2.0, 5.0)
		_custom(_draw_core_orb, _eye_pt(a), {"r": 2.6, "col": Color(1.0, 0.2, 0.15), "fade": 6.0})
		a.flash = 0.6
		a.set_pose("crit_ready", {"alt": alt, "lean": -6})
		await wait(gap)
	var x0 := a.position.x
	var stop := d.position.x - dir * 6.0
	var alt1 := maxf(4.0, (GROUND - _mid(d).y) / sc)  # the hull at the foe's middle
	if miss:
		_clear_blast(d, _away(a, d))
	a.trail = true
	sfx("wind", 2.0, 4.0)
	for i in 12:
		var f := (i + 1) / 12.0
		a.position.x = lerpf(x0, stop, f)
		a.set_pose("charge", {"alt": lerpf(alt, alt1, f * f), "lean": 50, "spin": 1.0})
		await wait(1)
	a.trail = false
	var p := a.position + Vector2(0, -alt1 * sc)
	var gl: Color = a.pal.get("glow", Color(1.0, 0.3, 0.25))
	_sab_blast(p, true)
	_burst(p, 30, Color.WHITE, gl, 210.0)
	_ring_fx(p, 8.0)
	flash = 1.0
	shake = 10.0
	_scrap(p, 9, ["plate", "bolt", "plate"], [a.pal.get("tunic", Color(0.5, 0.5, 0.55)), a.pal.get("iron", Color(0.35, 0.36, 0.4))])
	_custom(_draw_scrap, p, {"p0": p, "vel": Vector2(-dir * 45.0, -230.0), "spin": 26.0, "kind": "blade",
		"col": Color(0.8, 0.85, 0.9), "fade": 0.55})
	a.set_pose("fallen")  # the wreck drops, and falls in the usual way after
	_wreck_smoke(a.position, 5)
	if not miss:
		impact(a, d, true)
		_skid(d, dir * (10.0 if _hefty(d) else 28.0), 12, {"lean": -30})
	await wait(24)


## TOBIN's Detonate, OVERWOUND: his key spins faster than any key should, smoke and sparks
## spit from his seams, and he marches stiff-legged straight into the foe and bursts in a
## shower of gears and springs; the key sails up out of it and clatters down.
func anim_overwound(a: Fighter, d: Fighter, outcome: String) -> void:
	var dir := a.facing
	var miss := outcome == "miss"
	await _face(a, d)
	var key := 0.0
	for i in 30:
		key += 0.4 + i * 0.03
		a.set_pose("ready", {"key": key, "sway": sin(i * 3.1) * (1.0 + i * 0.15), "stance": 3})
		if i % 3 == 0:
			sfx("click", 1.0 + i * 0.03, 2.0)
		if i % 5 == 0:
			fx.append({"type": "puff", "p": a.position + Vector2(-dir * 6, -30), "v": Vector2(-dir * 12.0, -40.0), "r": 2.0,
				"col": Color(0.35, 0.35, 0.38), "life": 1.0, "age": 0.0})
			_sparks(a.position + Vector2(0, -22), -dir, 3)
		a.flash = 0.4 if i > 15 and i % 4 < 2 else 0.0
		await wait(1)
	var stop := d.position.x - dir * maxf(8.0, _reach(a, d) - 12.0)
	if miss:
		_clear_blast(d, _away(a, d))
	var k := 0
	while absf(stop - a.position.x) > 0.5 and k < 40:
		a.position.x = move_toward(a.position.x, stop, 6.0)
		key += 1.2
		a.set_pose("run" if (k / 2) % 2 == 0 else "run2", {"key": key, "arm": 40, "sword": -2, "lean": 10})
		if k % 2 == 0:
			sfx("click", 1.6, 0.0)
		if k % 3 == 0:
			fx.append({"type": "puff", "p": a.position + Vector2(-dir * 6, -30), "v": Vector2(-dir * 20.0, -30.0), "r": 2.0,
				"col": Color(0.35, 0.35, 0.38), "life": 1.0, "age": 0.0})
		k += 1
		await wait(1)
	var p := a.position + Vector2(dir * 4.0, -20.0)
	var gold := Color(0.97, 0.79, 0.25)
	_sab_blast(p, true)
	_burst(p, 20, gold, Color.WHITE, 190.0)
	_burst(p, 16, Color(0.86, 0.18, 0.21), Color(0.2, 0.42, 0.8), 150.0)
	_ring_fx(p, 8.0)
	flash = 1.0
	shake = 10.0
	_scrap(p, 14, ["gear", "spring", "gear", "bolt"], [gold, Color(0.78, 0.8, 0.86), Color(0.86, 0.18, 0.21)])
	_custom(_draw_scrap, p, {"p0": p + Vector2(-dir * 6.0, -8.0), "vel": Vector2(-dir * 40.0, -240.0), "spin": 14.0, "kind": "key",
		"col": gold, "fade": 0.45})
	_wreck_smoke(a.position, 6)
	a.alpha = 0.0  # gears, springs and a key
	if not miss:
		impact(a, d, true)
		_skid(d, dir * (12.0 if _hefty(d) else 30.0), 14, {"lean": -30})
	await wait(30)


# ---- batch 16: the ikko-ikki ----

## The stock driven forward, the barrel trailing back under the arm: extras over the
## shared thrust poses (a drawing file cannot add pose names).
const IKKO_BUTT_WIND := {"lean": -6, "crouch": 3, "stance": 9, "arm": 150, "sword": 176}
const IKKO_BUTT := {"lean": 32, "crouch": 4, "stance": 12, "arm": 24, "sword": 168, "ext": 1.0}

## The ikko-ikki's shot: the gun levelled, a beat on aim, a heavy bang and a cloud of smoke.
func _b16_matchlock_shot(a: Fighter, d: Fighter, outcome: String) -> void:
	if outcome == "crit":
		await _ranged_crit(a, d)
		return
	await _plain_shot(a, d, outcome, 14, 0.8, 1.0)
	_smoke_puff(_whip_tip(a), 3)


## Ikko-ikki far critical: one shot that staggers the foe and leaves a bank of smoke
## between them, and out of it he comes at a run, the gun turned stock first, and drives
## the butt into them.
func anim_into_the_smoke(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	a.set_pose("aim", {"match": true})
	await wait(10)
	a.set_pose("aim", {"recoil": 1.0, "flash": 1.0})
	_gunfire(a, d, true, 0.7, 2.0)
	sfx("boom", 1.3, -6.0)
	_light_hit(a, d)
	d.reacting = true
	d.set_pose("hurt")
	var mz := _whip_tip(a)
	for i in 10:
		fx.append({"type": "puff", "p": mz + Vector2(dir * (4.0 + i * 3.5), rng.randf_range(-10, 6)),
			"v": Vector2(dir * rng.randf_range(4, 12), rng.randf_range(-6, 0)), "r": 3.5 + rng.randf() * 2.0, "life": 1.0, "age": 0.0})
	await wait(5)
	a.set_pose("aim")
	await wait(6)
	a.trail = true
	await _run_to7(a, clampf(d.position.x - dir * (26.0 + d.front_pad), 20.0, W - 20.0), 7.0)
	a.set_pose("thrust_wind", IKKO_BUTT_WIND)
	await wait(5)
	a.set_pose("thrust", IKKO_BUTT)
	sfx("swing3", 0.9)
	impact(a, d, true)
	shake = 8.0
	_dust(d.position)
	a.trail = false
	await _skid(d, dir * (8.0 if _hefty(d) else 20.0), 14, {"lean": -28})
	await wait(12)
	a.set_pose("ready")
	await _crit_end(a, d)


## Ikko-ikki close critical: the muzzle jabbed into the foe's belly like a spear, held
## there while the match glows, and the gun goes off against them.
func anim_point_blank(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var stop := clampf(d.position.x - dir * (40.0 + d.front_pad), 20.0, W - 20.0)
	if absf(stop - a.position.x) > 2.0:
		await _run_to7(a, stop, 7.0)
	a.set_pose("aim", {"lean": -6})
	await wait(5)
	var hold := {"lean": 24, "crouch": 4, "stance": 12, "ext": 3.0, "match": true}
	a.set_pose("aim", hold)
	sfx("swing2", 1.0)
	_light_hit(a, d)
	for i in 18:
		if i % 5 == 0:
			_embers(_whip_tip(a) - Vector2(dir * 15.0, -1.0), 1, 1.0)
		if i == 6:
			a.glint = 1.0
		d.reacting = true
		d.set_pose("hurt", {"lean": 20, "crouch": 5})
		await wait(1)
	hold["recoil"] = 1.0
	hold["flash"] = 1.0
	a.set_pose("aim", hold)
	flash = 0.7
	_gunfire(a, d, true, 0.6, 4.0)
	sfx("boom", 1.1)
	impact(a, d, true)
	shake = 10.0
	_smoke_puff(_mid(d), 6)
	await _skid(d, dir * (10.0 if _hefty(d) else 30.0), 16, {"lean": -32})
	a.set_pose("aim")
	await wait(12)
	a.set_pose("ready")
	await _crit_end(a, d)


# ---- the onna-bugeisha ----

## The naginata skimming along the ground at the height of a shin (over "slash").
const ONNA_SWEEP := {"lean": 22, "crouch": 7, "stance": 14, "arm": 72, "sword": 26, "hair": 5, "echo": 2}

## Onna-bugeisha far critical: in low and fast, the naginata skimming the ground to cut
## the foe's legs from under them, then up over her head and down on them.
func anim_shin_cutter(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.trail = true
	var stop := clampf(d.position.x - dir * (_reach(a, d) - 6.0), 20.0, W - 20.0)
	var k := 0
	while absf(stop - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, stop, 8.0)
		a.set_pose("lowwind", {"lean": 30, "crouch": 7, "stance": 12, "hair": 7})
		if k % 4 == 0:
			_dust(a.position)
		k += 1
		await wait(1)
	a.set_pose("slash", ONNA_SWEEP)
	_arc(a, 160, 40, 26, Color(1.0, 0.8, 0.85))
	sfx("swing2", 1.1)
	_light_hit(a, d)
	_dust(d.position)
	d.reacting = true
	d.set_pose("hurt", {"crouch": 7, "lean": 12})
	await wait(8)
	a.set_pose("windup", {"lean": -10, "crouch": 2})
	a.glint = 1.0
	await wait(10)
	a.set_pose("slash", {"lean": 30, "crouch": 6, "echo": 3})
	_arc(a, -120, 70, 30, Color(1.0, 0.8, 0.85))
	sfx("swing3", 0.9)
	impact(a, d, true)
	shake = 9.0
	_dust(d.position)
	a.trail = false
	await _stay_hurt(d, 20, {"crouch": 8, "lean": -26})
	await wait(6)
	await _crit_end(a, d)


## Onna-bugeisha close critical: the butt of the shaft jabbed into the foe first, then
## the whole naginata wheeled over in one turn, blurring, and the blade comes down.
func anim_water_wheel(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var stop := clampf(d.position.x - dir * (_reach(a, d) - 12.0), 20.0, W - 20.0)
	if absf(stop - a.position.x) > 2.0:
		await _run_to(a, stop, 6.0)
	a.set_pose("ready", {"arm": 120, "sword": 178, "lean": -4})
	await wait(5)
	a.set_pose("thrust", {"arm": 14, "sword": 182, "lean": 22})
	sfx("swing1", 1.2)
	_light_hit(a, d)
	d.reacting = true
	d.set_pose("hurt", {"lean": -20})
	await wait(6)
	sfx("whoosh", 1.0, 4.0)
	for i in 12:
		var f := (i + 1) / 12.0
		a.set_pose("windup", {"arm": lerpf(14.0, -110.0, f), "sword": 182.0 + 330.0 * f, "lean": lerpf(22.0, -8.0, f), "echo": 3})
		d.reacting = true
		if i == 6:
			sfx("whoosh", 1.2, 4.0)
		await wait(1)
	a.glint = 1.0
	await wait(4)
	a.set_pose("slash", {"echo": 3, "lean": 32, "crouch": 6})
	_arc(a, -150, 70, 30, Color(1.0, 0.8, 0.85))
	sfx("swing3", 0.9)
	impact(a, d, true)
	shake = 9.0
	_burst(_mid(d), 12, Color(1.0, 0.85, 0.9), Color(1.0, 1.0, 1.0), 150.0)
	await _skid(d, dir * (6.0 if _hefty(d) else 18.0), 14, {"lean": -28})
	await wait(10)
	await _crit_end(a, d)


# ---- the terracotta warrior ----

const CLAY_LIT := Color(0.85, 0.62, 0.48)
const CLAY_DARK := Color(0.55, 0.38, 0.28)


## Terracotta warrior far critical: two more clay soldiers stand up out of a cloud of
## earth behind him, and the rank of three marches on the foe in step and lowers their
## dagger-axes together. Then the two crumble back to dust.
func anim_army_of_clay(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready")
	var cl: Array = []
	for i in 2:
		var c := {"pos": a.position + Vector2(-dir * (20.0 + i * 20.0), 0), "pose": _pose_of(a, "crit_ready"), "facing": dir, "a": 0.0}
		cl.append(c)
		_dust(c["pos"])
		_burst(c["pos"] + Vector2(0, -12), 8, CLAY_LIT, CLAY_DARK, 80.0)
	a.clones = cl
	sfx("thud", 0.6, 2.0)
	for i in 8:
		for c: Dictionary in cl:
			c["a"] = (i + 1) / 8.0
		await wait(1)
	await wait(4)
	var stop := clampf(d.position.x - dir * (_reach(a, d) - 4.0), 20.0, W - 20.0)
	var k := 0
	while absf(stop - a.position.x) > 0.5:
		var x0 := a.position.x
		a.position.x = move_toward(a.position.x, stop, 5.0)
		var pn := "run" if (k / 4) % 2 == 0 else "run2"
		a.set_pose(pn)
		var cp := _pose_of(a, pn)
		for c: Dictionary in cl:
			c["pos"] += Vector2(a.position.x - x0, 0)
			c["pose"] = cp
		if k % 8 == 0:
			sfx("thud", 0.7)
			shake = 2.0
			_dust(a.position)
		k += 1
		await wait(1)
	a.set_pose("thrust_wind")
	for c: Dictionary in cl:
		c["pose"] = _pose_of(a, "thrust_wind")
	await wait(8)
	a.glint = 1.0
	a.set_pose("thrust", {"ext": 2.0})
	for c: Dictionary in cl:
		c["pose"] = _pose_of(a, "thrust", {"ext": 2.0})
	_streak_fx(_mid(d) + Vector2(-dir * 10, 0), 40.0)
	sfx("swing3", 0.8)
	impact(a, d, true)
	shake = 9.0
	_burst(_mid(d), 14, Color(0.6, 0.85, 0.72), Color(1.0, 0.95, 0.8), 160.0)
	await _skid(d, dir * (8.0 if _hefty(d) else 22.0), 14, {"lean": -30})
	sfx("thud", 1.2, -4.0)
	for c: Dictionary in cl:
		_burst(c["pos"] + Vector2(0, -14), 12, CLAY_LIT, CLAY_DARK, 90.0)
		_dust(c["pos"])
	for i in 10:
		for c: Dictionary in cl:
			c["a"] = 1.0 - (i + 1) / 10.0
		await wait(1)
	a.clones = []
	await wait(4)
	await _crit_end(a, d)


## Terracotta warrior close critical: the dagger-axe hooks the foe in, and then he goes
## over stiff as stone, the whole statue of him falling forward with the blade, and
## comes up again cracked all over.
func anim_falling_statue(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var stop := clampf(d.position.x - dir * (_reach(a, d) - 2.0), 20.0, W - 20.0)
	if absf(stop - a.position.x) > 2.0:
		await _run_to(a, stop, 5.0)
	a.set_pose("thrust", {"ext": 2.0})
	await wait(5)
	sfx("swing1", 0.7)
	_light_hit(a, d)
	var x0 := d.position.x
	var pull := 0.0 if _hefty(d) else 5.0
	for i in 7:
		var f := (i + 1) / 7.0
		a.set_pose("thrust_wind", {"lean": -10.0 * f, "crouch": 3, "stance": 10, "arm": 150, "sword": 6})
		d.reacting = true
		d.position.x = x0 - dir * pull * smoothstep(0.0, 1.0, f)
		d.set_pose("hurt", {"lean": 24})
		await wait(1)
	a.set_pose("crit_ready", {"arm": -60, "sword": -90})
	a.glint = 1.0
	for i in 10:
		d.reacting = true
		await wait(1)
	sfx("whoosh", 0.6, 4.0)
	for i in 9:
		var f := (i + 1) / 9.0
		f *= f
		a.set_pose("crit_ready", {"rot": 72.0 * f, "arm": lerpf(-60.0, 0.0, f), "sword": lerpf(-90.0, -30.0, f), "lean": 0, "crouch": 0, "stance": 5})
		d.reacting = true
		await wait(1)
	var down := {"rot": 72.0, "arm": 0, "sword": -30, "lean": 0, "crouch": 0, "stance": 5, "cracks": 1.0}
	a.set_pose("crit_ready", down)
	impact(a, d, true)
	sfx("boom", 0.7, 2.0)
	sfx("thud", 0.6, 4.0)
	shake = 12.0
	_dust(d.position)
	_dust(d.position + Vector2(-dir * 10, 0))
	_burst(d.position + Vector2(-dir * 6, -8), 14, CLAY_LIT, CLAY_DARK, 120.0)
	await _stay_hurt(d, 18, {"crouch": 8, "lean": -30})
	for i in 10:
		var f := 1.0 - (i + 1) / 10.0
		a.set_pose("crit_ready", {"rot": 72.0 * f, "arm": lerpf(60.0, 0.0, f), "sword": lerpf(-86.0, -30.0, f), "lean": 0, "crouch": 0, "stance": 5, "cracks": 1.0})
		if i % 3 == 0:
			_burst(a.position + Vector2(dir * 6, -14), 3, CLAY_LIT, CLAY_DARK, 40.0)
		await wait(1)
	a.set_pose("ready", {"cracks": 1.0})
	await wait(6)
	await _crit_end(a, d)


# ---- the princess ----

const ROYAL_PINK := Color(1.0, 0.62, 0.8)
## A deep curtsy: knees bent, head bowed, the skirt held out, the axe low behind her
## (over "crouch_low").
const CURTSY := {"lean": 8, "crouch": 6, "stance": 3, "arm": 128, "sword": 162, "nod": 22, "arm2": 60, "flare": 0.25}


## Princess far critical: she waltzes across the floor in a spin, the gown belled out
## and the axe at full stretch, catches the foe twice on the turn, and on the last turn
## it comes down.
func anim_grand_waltz(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.trail = true
	var stop := clampf(d.position.x - dir * (_reach(a, d) - 4.0), 20.0, W - 20.0)
	var spin := {"arm": 0, "sword": 0, "lean": 0, "crouch": 2, "stance": 4, "flare": 1.0, "echo": 2}
	var k := 0
	while absf(stop - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, stop, 6.0)
		a.facing = dir if (k / 3) % 2 == 0 else -dir
		a.set_pose("slash", spin)
		if k % 6 == 0:
			sfx("whoosh", 1.1)
		k += 1
		await wait(1)
	for t in 2:
		a.facing = -dir
		a.set_pose("slash", spin)
		await wait(3)
		a.facing = dir
		a.set_pose("slash", spin)
		sfx("swing2", 1.2)
		_light_hit(a, d)
		d.reacting = true
		d.set_pose("hurt")
		await wait(3)
	a.facing = dir
	a.set_pose("windup", {"flare": 0.6})
	a.glint = 1.0
	await wait(10)
	a.set_pose("slash", {"echo": 3, "lean": 30, "crouch": 6, "flare": 0.5})
	_arc(a, -130, 70, 28, ROYAL_PINK)
	sfx("swing3", 0.85)
	impact(a, d, true)
	shake = 10.0
	_burst(_mid(d), 14, ROYAL_PINK, Color(1.0, 0.9, 0.5), 170.0)
	a.trail = false
	await _skid(d, dir * (8.0 if _hefty(d) else 22.0), 14, {"lean": -30})
	await wait(10)
	await _crit_end(a, d)


## Princess close critical: a deep, perfect curtsy, held, and from the bottom of it the
## great axe swings up and throws the foe into the air.
func anim_curtsy(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var stop := clampf(d.position.x - dir * (_reach(a, d) - 6.0), 20.0, W - 20.0)
	if absf(stop - a.position.x) > 2.0:
		await _run_to(a, stop, 6.0)
	a.set_pose("crouch_low", CURTSY)
	await wait(14)
	a.glint = 1.0
	await wait(6)
	a.set_pose("lowwind", {"flare": 0.3, "crouch": 5})
	await wait(3)
	a.set_pose("slash_up", {"echo": 3, "flare": 0.5, "lean": -10})
	_arc(a, 100, -100, 28, ROYAL_PINK)
	sfx("swing3", 0.9)
	impact(a, d, true)
	shake = 10.0
	_burst(_mid(d), 12, ROYAL_PINK, Color(1.0, 0.9, 0.5), 150.0)
	if _hefty(d):
		await _stay_hurt(d, 20, {"lean": -30, "crouch": 4})
	else:
		var y0 := d.position.y
		for i in 18:
			var f := (i + 1) / 18.0
			d.reacting = true
			d.position.y = y0 - sin(f * PI) * 30.0
			d.set_pose("hurt", {"lean": -30})
			await wait(1)
		d.position.y = y0
		_dust(d.position)
		sfx("thud", 0.9)
		shake = 4.0
	await wait(8)
	await _crit_end(a, d)


# ---- the stratioti ----

## Stratioti far critical: he wheels about and gallops off as if beaten, then the horse
## rears round on its hind legs and he comes back at full tilt, the lance couched.
func anim_feigned_flight(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.facing = -dir
	await _gallop_to(a, clampf(a.position.x - dir * 40.0, 24.0, W - 24.0), 4.0, "idle")
	a.facing = dir
	for i in 6:
		a.set_pose("crit_ready", {"rear": 30.0 * (i + 1) / 6.0})
		await wait(1)
	sfx("thud", 0.7)
	a.glint = 1.0
	await wait(10)
	a.trail = true
	await _gallop_to(a, clampf(d.position.x - dir * (_reach(a, d) - 2.0), 20.0, W - 20.0), 9.0, "charge")
	a.set_pose("charge", {"ext": 2.0, "lean": 20})
	_streak_fx(_mid(d) + Vector2(-dir * 10, 0), 44.0)
	sfx("swing3", 0.8)
	impact(a, d, true)
	shake = 10.0
	_burst(_mid(d), 14, Color(1.0, 0.45, 0.35), Color(1.0, 0.9, 0.5), 170.0)
	a.trail = false
	await _skid(d, dir * (8.0 if _hefty(d) else 24.0), 14, {"lean": -30})
	await wait(10)
	await _crit_end(a, d)


## Stratioti close critical: the horse rears and its forehooves come down on the foe,
## and as they land he drives the lance down from the saddle.
func anim_hooves_and_steel(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var stop := clampf(d.position.x - dir * (44.0 + d.front_pad), 20.0, W - 20.0)
	if absf(stop - a.position.x) > 2.0:
		await _gallop_to(a, stop, 6.0)
	for i in 8:
		a.set_pose("crit_ready", {"rear": 32.0 * (i + 1) / 8.0})
		await wait(1)
	await wait(6)
	for i in 4:
		a.set_pose("crit_ready", {"rear": 32.0 * (1.0 - (i + 1) / 4.0)})
		await wait(1)
	sfx("thud", 0.8, 2.0)
	_light_hit(a, d)
	_dust(d.position)
	shake = 4.0
	d.reacting = true
	d.set_pose("hurt", {"crouch": 6})
	a.set_pose("ready", {"arm": -20, "sword": -40})
	await wait(6)
	a.glint = 1.0
	a.set_pose("thrust", {"lean": 18, "crouch": 2, "stance": 8, "arm": 30, "sword": 30, "ext": 1.0})
	_streak_fx(_mid(d) + Vector2(-dir * 6, 4), 36.0)
	sfx("swing3", 0.9)
	impact(a, d, true)
	shake = 9.0
	_burst(_mid(d), 12, Color(1.0, 0.45, 0.35), Color(1.0, 0.9, 0.5), 150.0)
	await _stay_hurt(d, 18, {"lean": -30, "crouch": 7})
	await wait(6)
	await _crit_end(a, d)


# ---- batch 16: casters and shooters, shared ----

## A batch 16 caster's turn (the ghost mage, the prophet): its own spell for a plain hit or
## a miss, its critical for a crit (the charge-up has already played).
func _b16_cast(a: Fighter, d: Fighter, outcome: String) -> void:
	if outcome == "crit":
		await _ranged_crit(a, d)
		return
	var col: Color = a.pal["glow"]
	a.set_pose("cast")
	fx.append({"type": "circle", "p": a.position, "col": col, "life": 1.0, "age": 0.0})
	sfx("cast")
	a.glint = 0.8
	await wait(14)
	a.set_pose("cast_up")
	await wait(1)
	var tp := _mid(d)
	if outcome == "miss":
		_dodge(d, _away(a, d))
	if a.cls == "ghostmage":
		await _b16_soul(_whip_tip(a), tp, col, 18, 1.0, 10.0)
	else:
		await _b16_ray(_whip_tip(a), tp, col, 1.0)
	if outcome != "miss":
		impact(a, d, false)
	await wait(14)
	a.set_pose("ready")
	await wait(4)


## A soul out of the ghost mage's lantern: a wisp with a face that flies from "from" to tp
## over "frames" along a curve "arc" high, s its size, and bursts there.
func _b16_soul(from: Vector2, tp: Vector2, col: Color, frames: int, s := 1.0, arc := 10.0) -> void:
	var e := _custom(_draw_b9_orb, from, {"kind": "wisp", "col": col, "hd": (tp - from).normalized(), "face": true, "s": s})
	sfx("dark", 1.4 / s, -4.0)
	for i in frames:
		var k := (i + 1.0) / frames
		var q := from.lerp(tp, k) + Vector2(0, -sin(k * PI) * arc)
		e["hd"] = (q - Vector2(e["p"])).normalized() if q != e["p"] else e["hd"]
		e["p"] = q
		await wait(1)
	e["life"] = 0.0
	_burst(tp, int(8 * s), col, Color.WHITE, 100.0 * s)


## A ray of light from "from" to tp, w wide, fading fast, with a flash where it lands.
func _b16_ray(from: Vector2, tp: Vector2, col: Color, w: float) -> void:
	sfx("shine", 1.2)
	_custom(_draw_beamline, from, {"q": tp, "w": w, "col": col, "fade": 3.0})
	_burst(tp, 10, col, Color.WHITE, 110.0)
	await wait(4)


# ---- the ghost mage ----

## Ghost mage far critical: the lantern held up and its door swung open, and the souls pour
## out of it at the foe one after another, the last and biggest for the blow.
func anim_soul_lantern(a: Fighter, d: Fighter) -> void:
	var col: Color = a.pal["glow"]
	a.set_pose("crit_ready", {"open": true})
	sfx("dark", 0.8)
	await wait(8)
	for i in 3:
		var tp := _mid(d) + Vector2(rng.randf_range(-4, 4), rng.randf_range(-6, 6))
		_b16_soul_hit(a, d, tp, col, 14, 8.0 + i * 6.0)
		await wait(5)
	await wait(3)
	a.set_pose("cast_up", {"flare": 1.0})
	a.glint = 1.0
	await _b16_soul(_whip_tip(a), _mid(d), col, 16, 1.9, 18.0)
	impact(a, d, true)
	flash = 0.4
	shake = 8.0
	_burst(_mid(d), 18, col, Color.WHITE, 170.0)
	await _skid(d, a.facing * (6.0 if _hefty(d) else 18.0), 14, {"lean": -28})
	await wait(10)
	a.set_pose("ready")
	await _crit_end(a, d)


## One of the smaller souls: it flies, and lands as a light hit.
func _b16_soul_hit(a: Fighter, d: Fighter, tp: Vector2, col: Color, frames: int, arc: float) -> void:
	await _b16_soul(_whip_tip(a), tp, col, frames, 1.0, arc)
	_light_hit(a, d)
	d.reacting = true
	d.set_pose("hurt")


## Ghost mage close critical: he glides up and thrusts the lantern into the foe's face, its
## door open, and the ghostfire roars up round them in a column of green flame.
func anim_deaths_chill(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var col: Color = a.pal["glow"]
	var stop := clampf(d.position.x - dir * (24.0 + d.front_pad), 20.0, W - 20.0)
	if absf(stop - a.position.x) > 2.0:
		await _b10_glide(a, stop)
	a.set_pose("cast", {"arm": -4, "sword": -30, "open": true, "flare": 1.0, "lean": 14})
	sfx("dark", 1.0)
	await wait(6)
	_light_hit(a, d)
	var top := 32.0 + _tall(d)
	for i in 16:
		for k in 2:
			_embers(d.position + Vector2(rng.randf_range(-9, 9), -rng.randf_range(0, top)), 1, 3.0, col)
		_wisp(d.position + Vector2(rng.randf_range(-6, 6), -rng.randf_range(4, top)), Vector2(rng.randf_range(-6, 6), -rng.randf_range(30, 50)), col)
		if i == 8:
			a.glint = 1.0
		d.reacting = true
		d.set_pose("hurt", {"lean": -14})
		await wait(1)
	sfx("fire", 0.8, 2.0)
	impact(a, d, true)
	flash = 0.5
	shake = 8.0
	_burst(_mid(d), 18, col, Color.WHITE, 160.0)
	await _skid(d, dir * (6.0 if _hefty(d) else 16.0), 14, {"lean": -28})
	await wait(10)
	a.set_pose("ready")
	await _crit_end(a, d)


## Ghost mage and specter Abscond: the lantern's flame (or the light in the face) gutters and goes out, and he goes with it,
## thinning away into wisps.
func anim_snuffed_out(a: Fighter, d: Fighter) -> void:
	var up := "cast_up" if a.weapon_type == "tome" else "crit_ready"
	a.set_pose(up, {"flare": 1.0})
	await wait(8)
	for i in 10:
		a.set_pose(up, {"flare": 1.0 if i % 3 != 0 else 0.0})
		await wait(1)
	a.set_pose(up, {"flare": 0.0})
	sfx("wind", 0.8)
	await _wisp_out(a)
	a.alpha = 0.0
	await wait(12)


# ---- the prophet ----

## An eye in the sky at e.p: "open" (0 to 1) how far its lids have parted, a halo of "col".
func _draw_b16_eye(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var a: float = e["life"]
	var o: float = e["open"]
	var c: Color = e["col"]
	L.draw_circle(p, 18.0, Color(c, 0.12 * a * o))
	var pts := PackedVector2Array()
	for i in 17:
		var t := i / 16.0
		pts.append(p + Vector2(lerpf(-16, 16, t), -sin(t * PI) * 7.0 * o))
	for i in range(15, 0, -1):
		var t := i / 16.0
		pts.append(p + Vector2(lerpf(-16, 16, t), sin(t * PI) * 7.0 * o))
	if o > 0.05:
		L.draw_colored_polygon(pts, Color(1.0, 0.98, 0.9, a))
		L.draw_circle(p, 5.0 * o, Color(c.darkened(0.3), a))
		L.draw_circle(p, 2.4 * o, Color(0.08, 0.06, 0.12, a))
		L.draw_circle(p + Vector2(-1.4, -1.4), 0.9 * o, Color(1, 1, 1, a))
	pts.append(pts[0])
	L.draw_polyline(pts, Color(c, a), 1.0)


## Prophet far critical: the staff raised to the sky, and an eye opens there over the foe,
## looks down on them, and its gaze comes down as a pillar of light.
func anim_revelation(a: Fighter, d: Fighter) -> void:
	var col: Color = a.pal["glow"]
	a.set_pose("crit_ready")
	_callout("BEHOLD!", a.position + Vector2(0, -66), col)
	var line: Dictionary = fx.back()
	line["hold"] = true
	sfx("shine", 0.6)
	var eye := _custom(_draw_b16_eye, Vector2(d.position.x, 36.0), {"open": 0.0, "col": col})
	for i in 10:
		eye["open"] = (i + 1) / 10.0
		await wait(1)
	line["hold"] = false
	await wait(14)
	_custom(_draw_beamline, Vector2(eye["p"]) + Vector2(0, 6), {"q": d.position + Vector2(0, -2), "w": 4.0, "col": col, "fade": 2.0})
	sfx("thunder", 1.3, -4.0)
	impact(a, d, true)
	flash = 0.8
	shake = 10.0
	_burst(_mid(d), 18, col, Color.WHITE, 170.0)
	_dust(d.position)
	eye["fade"] = 2.5
	await _stay_hurt(d, 18, {"crouch": 8, "lean": 18})
	await wait(6)
	a.set_pose("ready")
	await _crit_end(a, d)


## Prophet close critical: he takes the foe's head in his hand, and light swells out
## between his fingers until it bursts and drops them to their knees.
func anim_laying_on_hands(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var col: Color = a.pal["glow"]
	var stop := clampf(d.position.x - dir * (23.0 + d.front_pad), 20.0, W - 20.0)
	if absf(stop - a.position.x) > 2.0:
		await _run_to(a, stop, 5.0)
	var reach := {"lean": 10, "crouch": 1, "stance": 7, "arm": 70, "sword": -80, "arm2": -8}
	a.set_pose("ready", reach)
	sfx("swing1", 1.3, -4.0)
	_light_hit(a, d)
	_callout("REPENT!", a.position + Vector2(0, -66), col)
	var line: Dictionary = fx.back()
	line["hold"] = true
	var orb := _custom(_draw_core_orb, d.position + Vector2(0, -30 - _tall(d)), {"r": 1.0, "col": col})
	sfx("charge", 1.2, -4.0)
	for i in 18:
		var f := (i + 1) / 18.0
		orb["r"] = 1.0 + f * f * 9.0
		if i % 4 == 0:
			_hanging_cut(orb["p"], rng.randf_range(0.0, 360.0), 8.0 + f * 16.0, col)["fade"] = 4.0
		d.reacting = true
		d.set_pose("hurt", {"lean": -10 - f * 8})
		await wait(1)
	line["hold"] = false
	orb["fade"] = 4.0
	impact(a, d, true)
	flash = 1.0
	shake = 9.0
	_burst(orb["p"], 22, col, Color.WHITE, 180.0)
	await _stay_hurt(d, 20, {"crouch": 9, "lean": 10})
	a.set_pose("ready")
	await wait(6)
	await _crit_end(a, d)


# ---- the stand user ----

## How far out (figure units, from his hip) the stand's hip must be for a fist at full
## stretch to land on d.
func _stand_sx(a: Fighter, d: Fighter) -> float:
	var px := absf(d.position.x - a.position.x) - 6.0 - d.front_pad
	return maxf(4.0, px / (Fighter.S * a.size) - 15.0)


## The stand user's blow: he points, and his stand steps out of him and strikes. Like a sword's
## strikes they alternate: a straight punch, then both fists raised and hammered down on the
## foe, then (the stand already out and up) a quick punch again, and so on.
func _b16_stand_strike(a: Fighter, d: Fighter, outcome: String) -> void:
	var sx := _stand_sx(a, d)
	var hammer := a.stance == "low"
	if hammer:
		# the stand rises over him with both fists up
		a.set_pose("slash", {"stand": 1.0, "spose": "hammer", "spunch": 0.0, "sx": sx * 0.5, "sy": 6.0})
		sfx("whoosh", 0.9)
		await wait(6)
	else:
		a.set_pose("slash", {"stand": 1.0, "spose": "guard", "sx": sx * 0.5, "sy": 2.0})
		sfx("whoosh", 1.1)
		await wait(2 if a.stance == "high" else 4)
	if outcome == "miss":
		_dodge(d, _away(a, d))
	if hammer:
		for i in 4:
			var k := (i + 1) / 4.0
			a.set_pose("slash", {"stand": 1.0, "spose": "hammer", "spunch": k, "sx": lerpf(sx * 0.5, sx, k), "sy": lerpf(6.0, 2.0, k)})
			await wait(1)
	else:
		for i in 3:
			a.set_pose("slash", {"stand": 1.0, "spose": "punch", "spunch": (i + 1) / 3.0, "sx": lerpf(sx * 0.5, sx, (i + 1) / 3.0), "sy": 2.0})
			await wait(1)
	if outcome != "miss":
		impact(a, d, false)
		if hammer:
			shake = maxf(shake, 2.5)
			_dust(d.position)
	a.stance = "high" if hammer else "low"
	await wait(10)
	for i in 6:
		a.set_pose("ready", {"stand": 1.0 - (i + 1) / 6.0, "spose": "hammer" if hammer else "guard", "spunch": 1.0, "sx": sx, "sy": 2.0})
		await wait(1)
	a.set_pose("ready")
	await wait(4)


## Stand user far critical: the stand comes out of him and flies at the foe, and buries them
## in a blur of fists, then one last punch with everything behind it.
func anim_barrage(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	for i in 6:
		a.set_pose("crit_ready", {"stand": (i + 1) / 6.0, "sx": -9.0, "sy": 4.0})
		await wait(1)
	a.glint = 1.0
	await wait(6)
	var sx := _stand_sx(a, d)
	sfx("whoosh", 0.9, 4.0)
	for i in 8:
		var f := (i + 1) / 8.0
		a.set_pose("slash", {"stand": 1.0, "spose": "guard", "sx": lerpf(-9.0, sx, f * f), "sy": lerpf(4.0, 2.0, f)})
		await wait(1)
	for i in 22:
		a.set_pose("slash", {"stand": 1.0, "spose": "rush", "sx": sx, "sy": 2.0})
		if i % 5 == 0:
			_light_hit(a, d)
		if i % 2 == 0:
			_sparks(_mid(d) + Vector2(-dir * 4, rng.randf_range(-8, 8)), dir, 1)
			sfx("hit1", 1.2 + rng.randf() * 0.4, -6.0)
		d.reacting = true
		d.set_pose("hurt", {"lean": -16 - (i % 3) * 4})
		await wait(1)
	a.set_pose("slash", {"stand": 1.0, "spose": "punch", "spunch": 0.0, "sx": sx - 2.0, "sy": 2.0})
	await wait(5)
	a.set_pose("slash", {"stand": 1.0, "spose": "punch", "spunch": 1.0, "sx": sx, "sy": 2.0})
	impact(a, d, true)
	shake = 11.0
	_burst(_mid(d), 18, a.pal["glow"], Color.WHITE, 190.0)
	await _skid(d, dir * (10.0 if _hefty(d) else 30.0), 16, {"lean": -32})
	for i in 8:
		a.set_pose("ready", {"stand": 1.0 - (i + 1) / 8.0, "spose": "guard", "sx": sx, "sy": 2.0})
		await wait(1)
	await _crit_end(a, d)


## Stand user close critical: the stand rises up over him with both fists locked together
## high overhead, holds there, and brings them down on the foe like a hammer.
func anim_hammer_fist(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var stop := clampf(d.position.x - dir * _reach(a, d), 20.0, W - 20.0)
	if absf(stop - a.position.x) > 2.0:
		await _run_to(a, stop, 6.0)
	var sx := _stand_sx(a, d) + 4.0
	for i in 8:
		var f := (i + 1) / 8.0
		a.set_pose("crit_ready", {"stand": f, "spose": "hammer", "spunch": 0.0, "sx": lerpf(-9.0, sx, f), "sy": lerpf(4.0, 6.0, f)})
		await wait(1)
	a.glint = 1.0
	sfx("charge", 0.8, -4.0)
	await wait(16)
	sfx("whoosh", 0.7, 4.0)
	for i in 4:
		a.set_pose("crit_ready", {"stand": 1.0, "spose": "hammer", "spunch": (i + 1) / 4.0, "sx": sx, "sy": lerpf(6.0, 2.0, (i + 1) / 4.0)})
		await wait(1)
	impact(a, d, true)
	sfx("boom", 0.8, 2.0)
	shake = 12.0
	_dust(d.position)
	_dust(d.position + Vector2(dir * 8, 0))
	_burst(d.position + Vector2(0, -10), 14, a.pal["glow"], Color.WHITE, 150.0)
	await _stay_hurt(d, 18, {"crouch": 9, "lean": 16})
	for i in 8:
		a.set_pose("ready", {"stand": 1.0 - (i + 1) / 8.0, "spose": "hammer", "spunch": 1.0, "sx": sx, "sy": 2.0})
		await wait(1)
	await _crit_end(a, d)


# ---- the fireworker ----

const FIREWORK_COLS := [Color(1.0, 0.3, 0.25), Color(1.0, 0.8, 0.25), Color(0.4, 1.0, 0.5), Color(0.5, 0.7, 1.0), Color(1.0, 0.5, 0.9)]


## A rocket in flight at e.p, pointing along e.hd: the red tube, the gold cone, the stick.
func _draw_b16_rocket(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var hd: Vector2 = e["hd"]
	var a: float = e["life"]
	var n := hd.orthogonal()
	L.draw_line(p - hd * 7.0, p - hd * 1.0, Color(0.72, 0.6, 0.35, a), 0.8)
	L.draw_line(p - hd * 1.0, p + hd * 3.4, Color(0.85, 0.22, 0.2, a), 2.0)
	L.draw_colored_polygon(PackedVector2Array([p + hd * 3.4 + n * 1.1, p + hd * 5.4, p + hd * 3.4 - n * 1.1]), Color(0.95, 0.75, 0.3, a))
	L.draw_circle(p - hd * 1.6, 1.0, Color(1.0, 0.9, 0.5, a))


## Flies a rocket from "from" to tp over "frames", bending "arc" up, sparks spitting from
## its tail; it bursts there in a flower of col, s its size.
func _b16_fly_rocket(from: Vector2, tp: Vector2, frames: int, arc: float, col: Color, s := 1.0) -> void:
	var e := _custom(_draw_b16_rocket, from, {"hd": (tp - from).normalized()})
	sfx("whoosh", 1.4, -2.0)
	for i in frames:
		var k := (i + 1.0) / frames
		var q := from.lerp(tp, k) + Vector2(0, -sin(k * PI) * arc)
		if q != e["p"]:
			e["hd"] = (q - Vector2(e["p"])).normalized()
		e["p"] = q
		fx.append({"type": "spark", "p": q - Vector2(e["hd"]) * 6.0, "v": -Vector2(e["hd"]) * 30.0 + Vector2(rng.randf_range(-15, 15), rng.randf_range(-15, 15)),
			"col": Color(1.0, rng.randf_range(0.6, 0.95), 0.3), "life": 0.5, "age": 0.0})
		await wait(1)
	e["life"] = 0.0
	_b16_flower(tp, col, s)


## A firework's flower at p: a ring of sparks in col and a second, smaller one of white,
## and a bang. Size 0: nothing.
func _b16_flower(p: Vector2, col: Color, s := 1.0) -> void:
	if s <= 0.0:
		return  # a rocket still climbing: no flower yet
	sfx("gun", 1.6 / s, -4.0)
	var n := int(14 * s)
	for i in n:
		var v := Vector2.from_angle(i * TAU / n + rng.randf() * 0.2)
		fx.append({"type": "spark", "p": p, "v": v * 140.0 * s, "col": col, "life": 1.0, "age": 0.0})
		if i % 2 == 0:
			fx.append({"type": "spark", "p": p, "v": v * 70.0 * s, "col": Color(1.0, 1.0, 0.9), "life": 0.8, "age": 0.0})


## The fireworker's shot: the fuse lit off the joss stick, and the rocket goes.
func _b16_rocket(a: Fighter, d: Fighter, outcome: String) -> void:
	if outcome == "crit":
		await _ranged_crit(a, d)
		return
	a.set_pose("aim")
	await wait(10)
	if outcome == "miss":
		_dodge(d, _away(a, d))
	var from := _whip_tip(a)
	a.set_pose("aim", {"held": false, "lit": false})
	await _b16_fly_rocket(from, _mid(d), 12, 6.0, FIREWORK_COLS[rng.randi() % FIREWORK_COLS.size()])
	if outcome != "miss":
		impact(a, d, false)
	await wait(12)
	a.set_pose("ready")
	await wait(4)


## Fireworker far critical: every rocket on his back lit at once. They climb one after
## another, turn over high above, and come down on the foe bursting in flowers.
func anim_thousand_flowers(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	a.set_pose("crit_ready", {"held": false})
	sfx("click", 0.9)
	await wait(6)
	var mid := (a.position.x + d.position.x) * 0.5
	for i in 5:
		a.set_pose("crit_ready", {"held": false, "rockets": 4 - i})
		var from := a.position + Vector2(-dir * 6, -36)
		var apex := Vector2(mid + rng.randf_range(-20, 20), 22.0 + rng.randf_range(0, 14))
		var tp := _mid(d) + Vector2(rng.randf_range(-6, 6), rng.randf_range(-8, 8))
		var col: Color = FIREWORK_COLS[i]
		if i < 4:
			_b16_arc_rocket(a, d, from, apex, tp, col)
			await wait(3)
		else:
			a.glint = 1.0
			await _b16_fly_rocket(from, apex, 12, 0.0, Color(0, 0, 0, 0), 0.0)
			await _b16_fly_rocket(apex, tp, 10, 0.0, col, 1.8)
	impact(a, d, true)
	flash = 0.5
	shake = 10.0
	_burst(_mid(d), 16, Color(1.0, 0.9, 0.5), Color(1.0, 0.4, 0.3), 170.0)
	await _stay_hurt(d, 18, {"crouch": 7, "lean": -24})
	a.set_pose("ready", {"rockets": 0})
	await wait(6)
	await _crit_end(a, d)


## One of the smaller rockets of Thousand Flowers: up to the apex, down on the foe, and a
## light hit when it bursts there.
func _b16_arc_rocket(a: Fighter, d: Fighter, from: Vector2, apex: Vector2, tp: Vector2, col: Color) -> void:
	await _b16_fly_rocket(from, apex, 12, 0.0, Color(0, 0, 0, 0), 0.0)
	await _b16_fly_rocket(apex, tp, 10, 0.0, col)
	_light_hit(a, d)
	d.reacting = true
	d.set_pose("hurt")


## A string of firecrackers lying on the ground from e.p along e.dir: "n" still to go off.
func _draw_b16_string(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var dir: float = e["dir"]
	var a: float = e["life"]
	for i in int(e["n"]):
		var q := p + Vector2(dir * i * 2.2, -1.0 - (i % 2) * 1.2)
		L.draw_line(q + Vector2(-0.8, 0), q + Vector2(0.8, 0), Color(0.88, 0.2, 0.18, a), 1.6)
		L.draw_line(q, q + Vector2(dir * 2.2, (1 - (i % 2) * 2) * 1.2), Color(0.3, 0.22, 0.18, a), 0.4)


## Fireworker close critical: a string of firecrackers flung at the foe's feet goes off in
## a clatter of bangs and red paper, and then one rocket straight at them, point blank.
func anim_firecracker_string(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	a.set_pose("windup", {"held": false})
	await wait(5)
	a.set_pose("slash", {"held": false})
	sfx("throw", 1.0)
	var n := 10
	var st := _custom(_draw_b16_string, d.position + Vector2(-dir * 12, 0), {"n": n, "dir": float(dir)})
	await wait(6)
	for i in n:
		var q: Vector2 = Vector2(st["p"]) + Vector2(dir * (n - 1 - i) * 2.2, -2.0)
		st["n"] = n - 1 - i
		sfx("click", 1.4 + rng.randf() * 0.5, 2.0)
		_burst(q, 4, Color(0.95, 0.25, 0.2), Color(1.0, 0.85, 0.4), 70.0)
		if i % 3 == 1:
			_light_hit(a, d)
		d.reacting = true
		d.set_pose("hurt", {"lean": -14 + (i % 2) * 8})
		await wait(2)
	st["life"] = 0.0
	a.set_pose("aim")
	await wait(6)
	a.glint = 1.0
	var from := _whip_tip(a)
	a.set_pose("aim", {"held": false, "lit": false})
	await _b16_fly_rocket(from, _mid(d), 6, 0.0, FIREWORK_COLS[1], 1.6)
	impact(a, d, true)
	shake = 9.0
	await _skid(d, dir * (8.0 if _hefty(d) else 22.0), 14, {"lean": -30})
	await wait(10)
	a.set_pose("ready")
	await _crit_end(a, d)


## Fireworker Detonate, RACK FINALE: up close with every fuse on his rack lit at once, it
## spits sparks faster and faster until the whole lot goes up in one great burst of every
## colour; a few last rockets climb out of the smoke and flower over the field.
func anim_rack_finale(a: Fighter, d: Fighter, outcome: String) -> void:
	var dir := a.facing
	var miss := outcome == "miss"
	await _close_in(a, d)
	await _face(a, d)
	await _tween_dim(0.6, 10)
	a.set_pose("crit_ready", {"held": true, "lit": true})
	sfx("charge", 0.7)
	for i in 32:
		var f := (i + 1) / 32.0
		var col: Color = FIREWORK_COLS[i % FIREWORK_COLS.size()]
		for k in (1 if i < 16 else 2):
			fx.append({"type": "spark", "p": a.position + Vector2(-dir * rng.randf_range(4, 9), -rng.randf_range(28, 40)),
				"v": Vector2(rng.randf_range(-60, 60), -rng.randf_range(30, 90)), "col": col, "life": 0.8, "age": 0.0})
		if i % 4 == 0:
			sfx("click", 1.0 + f, -2.0)
		a.flash = 0.35 if (i / maxi(1, 6 - i / 6)) % 2 == 0 else 0.0
		a.glint = 1.0
		shake = maxf(shake, f * 3.0)
		if not miss:
			d.reacting = true
			d.set_pose("hurt", {"lean": -10 - f * 6})
		await wait(1)
	if miss:
		await _clear_blast(d, _away(a, d))
	var core := a.position + Vector2(dir * 6, -22)
	_sab_blast(core, true)
	for k in 3:
		_b16_flower(core + Vector2(rng.randf_range(-10, 10), rng.randf_range(-10, 6)), FIREWORK_COLS[k * 2 % FIREWORK_COLS.size()], 1.8)
	fx.append({"type": "circle", "p": a.position, "col": FIREWORK_COLS[1], "life": 1.0, "age": 0.0})
	flash = 1.0
	shake = 12.0
	_wreck_smoke(a.position, 8)
	a.alpha = 0.0
	if not miss:
		impact(a, d, true)
		_skid(d, dir * (12.0 if _hefty(d) else 30.0), 14, {"lean": -30})
	await wait(10)
	for k in 3:
		_b16_fly_rocket(a.position + Vector2(rng.randf_range(-8, 8), -6), Vector2(a.position.x + rng.randf_range(-50, 50), 26.0 + k * 8.0), 14, 0.0, FIREWORK_COLS[(k + 2) % FIREWORK_COLS.size()], 1.3)
		await wait(5)
	await wait(24)
	await _tween_dim(0.0, 12)


# ---- the magitek knight ----

## A magitek bolt at e.p flying along e.hd: a hot core and a fading tail.
func _draw_b16_bolt(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var hd: Vector2 = e["hd"]
	var a: float = e["life"]
	var c: Color = e["col"]
	var s: float = float(e.get("s", 1.0))
	for i in 4:
		L.draw_circle(p - hd * i * 2.6 * s, (2.6 - i * 0.5) * s, Color(c, 0.35 * a))
	L.draw_circle(p, 1.8 * s, Color(c.lightened(0.4), a))
	L.draw_circle(p, 0.9 * s, Color(1, 1, 1, a))


## Fires a magitek bolt from "from" to tp over "frames"; it bursts there.
func _b16_bolt(from: Vector2, tp: Vector2, col: Color, frames: int, s := 1.0) -> void:
	var e := _custom(_draw_b16_bolt, from, {"hd": (tp - from).normalized(), "col": col, "s": s})
	for i in frames:
		e["p"] = from.lerp(tp, (i + 1.0) / frames)
		await wait(1)
	e["life"] = 0.0
	_burst(tp, int(10 * s), col, Color.WHITE, 110.0 * s)


## The blade levelled at the foe like a gun (over "thrust").
const MK_AIM := {"lean": 0, "crouch": 3, "stance": 9, "arm": 0, "sword": 0, "ext": 1.0}


## The magitek knight at range: the blade levelled, the channel lights, and a bolt leaves
## its tip.
func _b16_blade_shot(a: Fighter, d: Fighter, outcome: String) -> void:
	if outcome == "crit":
		await _ranged_crit(a, d)
		return
	var col: Color = a.pal["glow"]
	var q := MK_AIM.duplicate()
	q["charge"] = 0.0
	for i in 10:
		q["charge"] = (i + 1) / 10.0
		a.set_pose("thrust", q)
		await wait(1)
	if outcome == "miss":
		_dodge(d, _away(a, d))
	sfx("cast", 1.6, -2.0)
	q["charge"] = 0.2
	q["lean"] = -4
	a.set_pose("thrust", q)
	await _b16_bolt(_whip_tip(a), _mid(d) if outcome != "miss" else _mid(d) + Vector2(a.facing * 40, 0), col, 8)
	if outcome != "miss":
		impact(a, d, false)
	await wait(12)
	a.set_pose("ready")
	await wait(4)


## Magitek knight far critical: the blade raised, the core and the channel filling with
## light until it hums, then levelled at the foe and fired in one great beam.
func anim_full_charge(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var col: Color = a.pal["glow"]
	await _crit_charge(a)
	sfx("charge", 0.9)
	for i in 16:
		a.set_pose("crit_ready", {"charge": (i + 1) / 16.0})
		if i % 3 == 0:
			_embers(_whip_tip(a), 1, 3.0, col)
			fx.append({"type": "puff", "p": a.position + Vector2(-dir * 10, -28), "v": Vector2(-dir * 14, -20), "r": 2.0, "life": 0.8, "age": 0.0})
		await wait(1)
	a.glint = 1.0
	var q := MK_AIM.duplicate()
	q["charge"] = 1.0
	a.set_pose("thrust", q)
	await wait(8)
	q["lean"] = -6
	q["charge"] = 0.3
	a.set_pose("thrust", q)
	var from := _whip_tip(a)
	_custom(_draw_beamline, from, {"q": _mid(d) + Vector2(dir * 20, 0), "w": 4.0, "col": col, "fade": 2.0})
	sfx("thunder", 1.4, -2.0)
	impact(a, d, true)
	flash = 0.5
	shake = 10.0
	_burst(_mid(d), 18, col, Color.WHITE, 180.0)
	await _skid(d, dir * (8.0 if _hefty(d) else 24.0), 14, {"lean": -30})
	await wait(10)
	a.set_pose("ready")
	await _crit_end(a, d)


## Magitek knight close critical: the back vents blast steam and drive him in behind a
## thrust, and the blade discharges up through the foe in a rising cut.
func anim_vent_strike(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var col: Color = a.pal["glow"]
	await _crit_charge(a)
	a.set_pose("thrust_wind", {"charge": 0.6})
	await wait(6)
	for k in 6:
		fx.append({"type": "puff", "p": a.position + Vector2(-dir * 12, -26 + k * 2), "v": Vector2(-dir * rng.randf_range(40, 70), rng.randf_range(-10, 10)), "r": 2.4, "life": 0.9, "age": 0.0})
	sfx("wind", 1.4)
	a.trail = true
	var stop := clampf(d.position.x - dir * (_reach(a, d) - 6.0), 20.0, W - 20.0)
	var x0 := a.position.x
	for i in 5:
		a.position.x = lerpf(x0, stop, (i + 1) / 5.0)
		a.set_pose("thrust", {"charge": 0.6})
		await wait(1)
	_light_hit(a, d)
	d.reacting = true
	d.set_pose("hurt", {"lean": -16})
	await wait(6)
	a.set_pose("lowwind", {"charge": 1.0})
	a.glint = 1.0
	await wait(6)
	a.set_pose("slash_up", {"charge": 1.0})
	_arc(a, 80, -100, 26, col)
	sfx("thunder", 1.6, -4.0)
	impact(a, d, true)
	shake = 9.0
	for i in 3:
		_hanging_cut(_mid(d), rng.randf_range(-120, -60), 26.0, col)["fade"] = 3.0
	_burst(_mid(d), 16, col, Color.WHITE, 170.0)
	a.trail = false
	await _stay_hurt(d, 18, {"lean": -30})
	await wait(6)
	await _crit_end(a, d)


# ---- batch 16, odd bodies: the lindworm ----

## Lindworm far critical: it slithers in, draws its neck back into an S, and springs, the
## whole body straight out like a thrown spear, jaws first into the foe.
func anim_serpent_lunge(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var stop := clampf(d.position.x - dir * (_reach(a, d) + 26.0), 20.0, W - 20.0)
	if absf(stop - a.position.x) > 2.0 and signf(stop - a.position.x) == dir:
		await _b12_rush(a, stop, 6.0, "charge")
	for i in 5:
		a.set_pose("crit_ready", {"coil": lerpf(0.3, 1.0, (i + 1) / 5.0)})
		await wait(1)
	a.glint = 1.0
	sfx("charge", 1.3, -4.0)
	await wait(16)
	var x0 := a.position.x
	var x1 := clampf(d.position.x - dir * (_reach(a, d) - 4.0), 20.0, W - 20.0)
	a.trail = true
	sfx("whoosh", 1.2, 2.0)
	for i in 8:
		var k := (i + 1) / 8.0
		a.position = Vector2(lerpf(x0, x1, k), GROUND - sin(k * PI) * 8.0)
		a.set_pose("through")
		await wait(1)
	a.position.y = GROUND
	a.trail = false
	a.set_pose("thrust", {"maw": 1.0})
	_bite_fx(d)
	impact(a, d, true)
	shake = 8.0
	_venom(_mid(d), 10)
	await _skid(d, dir * 12.0, 14)
	await wait(10)
	await _crit_end(a, d)


## Lindworm close critical: its tail sweeps round low and knocks the foe's legs, then it
## rears up high over them, jaws wide, and strikes straight down.
func anim_tail_and_fang(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var stop := clampf(d.position.x - dir * (_reach(a, d) - 12.0), 20.0, W - 20.0)
	if absf(stop - a.position.x) > 2.0:
		await _run_to(a, stop, 5.0)
	a.set_pose("lowwind")
	await wait(5)
	sfx("whoosh", 1.0)
	for i in 6:
		a.set_pose("flick", {"tail": (i + 1) / 6.0})
		await wait(1)
	_light_hit(a, d)
	_dust(d.position)
	d.reacting = true
	d.set_pose("hurt", {"crouch": 4, "lean": -10})
	await wait(5)
	for i in 8:
		var k := (i + 1) / 8.0
		a.set_pose("crit_ready", {"rise": 1.0, "coil": 0.3, "tail": 1.0 - k, "lunge": k * 4.0})
		await wait(1)
	a.glint = 1.0
	sfx("roar", 1.5, -6.0)
	await wait(16)
	for i in 3:
		a.set_pose("plunge", {"lunge": 6.0 + i * 2.0})
		await wait(1)
	_bite_fx(d)
	impact(a, d, true)
	shake = 7.0
	_venom(_mid(d), 12)
	_dust(d.position)
	await _stay_hurt(d, 18, {"crouch": 8, "lean": 14})
	await _crit_end(a, d)


# ---- the hellbound ----

## The crack in the ground under the foe, opening onto the fire below ("open" 0 to 1).
func _draw_b16c_pit(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var o: float = e["open"]
	var a: float = clampf(e["life"], 0.0, 1.0)
	var rx := 6.0 + o * 14.0
	L.draw_circle(p, rx * 1.2, Color(1.0, 0.35, 0.05, 0.18 * a))
	var pts := PackedVector2Array()
	for i in 14:
		var t := TAU * i / 14.0
		var j := 1.0 + (0.25 if i % 2 == 0 else -0.1)
		pts.append(p + Vector2(cos(t) * rx * j, sin(t) * rx * 0.22 * j))
	L.draw_colored_polygon(pts, Color(1.0, 0.45, 0.08, a))
	L.draw_colored_polygon(PackedVector2Array([p + Vector2(-rx * 0.6, 0), p + Vector2(0, -rx * 0.12), p + Vector2(rx * 0.6, 0), p + Vector2(0, rx * 0.12)]), Color(1.0, 0.9, 0.5, a))


## Chains bursting up out of the pit at e.p, each to one of e.tops on the foe; "g" (0 to 1)
## is how far they have grown.
func _draw_b16c_bind(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var g: float = e["g"]
	var a: float = clampf(e["life"], 0.0, 1.0)
	var tops: Array = e["tops"]
	for k in tops.size():
		var from := p + Vector2((k - 1) * 9.0, 0.0)
		var to: Vector2 = from.lerp(tops[k], g)
		L.draw_line(from, to, Color(1.0, 0.45, 0.1, 0.35 * a), 4.0)
		L.draw_line(from, to, Color(0.22, 0.18, 0.18, a), 2.2)
		var n := int(from.distance_to(to) / 3.0)
		var dv := (to - from).normalized()
		for i in n:
			var q := from.lerp(to, (i + 0.5) / maxf(1.0, n))
			var c := Color(0.62, 0.55, 0.5, a) if i % 2 == 0 else Color(1.0, 0.6, 0.25, a)
			L.draw_line(q - dv * 1.0, q + dv * 1.0, c, 1.6 if i % 2 == 0 else 0.8)
		L.draw_circle(to, 2.0, Color(1.0, 0.6, 0.2, 0.6 * a))


## Hellbound far critical: his chain flies out and winds round the foe and drags them to him;
## then the ground opens under them and chains of the Underworld burst up and bind them in
## the fire.
func anim_bound_below(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("windup", {"blaze": 0.6})
	sfx("swing")
	await wait(6)
	a.set_pose("slash", {"wrap": _fig_pt(a, _mid(d)), "blaze": 0.6})
	_light_hit(a, d)
	await wait(8)
	if not _hefty(d):
		var x0 := d.position.x
		var x1 := clampf(a.position.x + dir * (_reach(a, d) - 10.0), 20.0, W - 20.0)
		d.reacting = true
		for i in 10:
			var k := (i + 1) / 10.0
			d.position.x = lerpf(x0, x1, 1.0 - (1.0 - k) * (1.0 - k))
			d.set_pose("hurt", {"lean": 20})
			a.set_pose("ready", {"lean": -18, "stance": 10, "arm": 150, "sword": 170, "wrap": _fig_pt(a, _mid(d)), "blaze": 0.8})
			if i % 3 == 0:
				_dust(d.position)
			await wait(1)
	a.set_pose("crit_ready", {"blaze": 1.0})
	var pit := _custom_back(_draw_b16c_pit, Vector2(d.position.x, GROUND), {"open": 0.0})
	var m := _mid(d)
	var bind := _custom(_draw_b16c_bind, Vector2(d.position.x, GROUND), {"g": 0.0, "tops": [m + Vector2(-6, -4), m + Vector2(0, 6), m + Vector2(6, -8)]})
	sfx("fire", 0.8)
	shake = 4.0
	for i in 8:
		var k := (i + 1) / 8.0
		pit["open"] = k
		bind["g"] = k
		if i % 2 == 0:
			_embers(Vector2(d.position.x, GROUND), 4, 14.0)
		await wait(1)
	_light_hit(a, d)
	d.reacting = true
	d.set_pose("hurt", {"crouch": 5, "lean": 6})
	await wait(16)
	impact(a, d, true)
	sfx("fire", 0.6, 2.0)
	shake = 10.0
	_burst(m, 16, Color(1.0, 0.5, 0.1), Color(1.0, 0.9, 0.4), 150.0)
	_embers(Vector2(d.position.x, GROUND), 14, 18.0)
	await _stay_hurt(d, 18, {"crouch": 9, "lean": 10})
	pit["fade"] = 3.0
	bind["fade"] = 4.0
	await _crit_end(a, d)


## A ring of fire left by the chain whirling round the hand at e.p, e.r across.
func _draw_b16c_wheel(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var r: float = e["r"]
	var a: float = clampf(e["life"], 0.0, 1.0)
	L.draw_arc(p, r, 0.0, TAU, 28, Color(1.0, 0.4, 0.08, 0.35 * a), 4.0)
	L.draw_arc(p, r, 0.0, TAU, 28, Color(1.0, 0.75, 0.25, 0.7 * a), 1.6)


## Hellbound close critical: he whirls his chain into a wheel of fire that grinds through the
## foe, round and round, then brings it down on them with a crack.
func anim_burning_wheel(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var stop := clampf(d.position.x - dir * (_reach(a, d) - 6.0), 20.0, W - 20.0)
	if absf(stop - a.position.x) > 2.0:
		await _run_to(a, stop, 5.0)
	var hand := a.position + Vector2(dir * 6.0, -30.0)
	var wheel := _custom(_draw_b16c_wheel, hand, {"r": 0.0})
	sfx("whoosh", 0.8)
	for i in 24:
		var ang := -90.0 + i * 30.0
		a.set_pose("crit_ready", {"lash": 1.0, "wang": ang, "wlen": 22.0, "blaze": 1.0, "arm": -10, "sword": -10})
		wheel["r"] = minf(1.0, (i + 1) / 6.0) * 22.0 * Fighter.S
		var tip: Vector2 = hand + Vector2.from_angle(deg_to_rad(ang)) * Vector2(dir, 1.0) * float(wheel["r"])
		fx.append({"type": "spark", "p": tip, "v": Vector2(rng.randf_range(-20, 20), rng.randf_range(-40, -10)),
			"col": Color(1.0, rng.randf_range(0.4, 0.8), 0.15), "life": 0.6, "age": 0.0})
		if i == 9 or i == 21:
			_light_hit(a, d)
			sfx("whoosh", 1.1)
		await wait(1)
	wheel["fade"] = 4.0
	a.glint = 1.0
	a.set_pose("windup", {"lash": 1.0, "wang": -100.0, "wlen": 26.0, "blaze": 1.0})
	await wait(4)
	sfx("swing", 0.8, 2.0)
	a.set_pose("slash", {"lash": 1.0, "wang": 40.0, "aim": _fig_pt(a, _mid(d) + Vector2(0, 6)), "crack": true, "blaze": 1.0})
	impact(a, d, true)
	sfx("fire", 0.7)
	shake = 10.0
	_burst(_mid(d), 16, Color(1.0, 0.5, 0.1), Color(1.0, 0.9, 0.4), 150.0)
	_embers(_mid(d), 10, 10.0)
	await _stay_hurt(d, 18, {"crouch": 6, "lean": 16})
	await _crit_end(a, d)


# ---- the kasa-obake ----

## The tongue's reach and aim (pose keys "tongue" and "tang") for a kasa-obake tipped "tilt"
## degrees to lick the screen point at.
func _b16c_tongue_to(a: Fighter, at: Vector2, tilt: float) -> Dictionary:
	var target := _fig_pt(a, at)
	var mouth := (Vector2(4.4, -13.8) - Vector2(0, -1)).rotated(deg_to_rad(tilt)) + Vector2(0, -1)
	var v := target - mouth
	return {"tongue": v.length(), "tang": rad_to_deg(v.angle()) - tilt, "tilt": tilt}


## The kasa-obake's basic blow: it rocks back, then its long tongue shoots out and slaps the
## foe, and snaps back in.
func _b16c_lick(a: Fighter, d: Fighter, outcome: String) -> void:
	a.set_pose("thrust_wind")
	await wait(6)
	if outcome == "miss":
		_dodge(d, _away(a, d))
	var aim := _b16c_tongue_to(a, _mid(d) + Vector2(0, 2), 16.0)
	var full: float = aim["tongue"]
	sfx("whoosh", 1.5)
	for i in 3:
		aim["tongue"] = full * (i + 1) / 3.0
		a.set_pose("thrust", aim)
		await wait(1)
	if outcome != "miss":
		impact(a, d, false)
	await wait(8)
	for i in 3:
		aim["tongue"] = full * (2 - i) / 3.0
		a.set_pose("thrust", aim)
		await wait(1)
	a.set_pose("ready")
	await wait(4)


## Kasa-obake far critical: it snaps open, leaps, and comes whirling down on the foe like a
## top, flinging rain off its rim, grinding into them until the spin throws them away.
func anim_parasol_spin(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	for i in 4:
		a.set_pose("crit_ready", {"open": (i + 1) / 4.0})
		await wait(1)
	sfx("whoosh", 1.4)
	a.glint = 1.0
	await wait(10)
	var x0 := a.position.x
	var x1 := clampf(d.position.x - dir * 18.0, 20.0, W - 20.0)
	a.trail = true
	sfx("wind", 1.2)
	for i in 24:
		var k := (i + 1) / 24.0
		a.position = Vector2(lerpf(x0, x1, k), GROUND - sin(k * PI) * 30.0)
		a.set_pose("through")
		if i % 2 == 0:
			_b16c_rain(a)
		await wait(1)
	a.position.y = GROUND
	for i in 18:
		a.set_pose("through", {"tilt": 14.0})
		if i % 2 == 0:
			_b16c_rain(a)
		if i % 6 == 0:
			_light_hit(a, d)
		await wait(1)
	a.trail = false
	impact(a, d, true)
	shake = 7.0
	sfx("whoosh", 0.9, 2.0)
	_b16c_rain(a)
	await _skid(d, dir * 18.0, 14)
	for i in 4:
		a.set_pose("ready", {"open": 1.0 - (i + 1) / 4.0})
		await wait(1)
	await wait(6)
	await _crit_end(a, d)


## A spray of raindrops flung off the rim of the spinning umbrella.
func _b16c_rain(a: Fighter) -> void:
	var c := a.position + Vector2(0, -24.0 * Fighter.S)
	for k in 4:
		var t := rng.randf() * TAU
		fx.append({"type": "spark", "p": c + Vector2(cos(t) * 20.0, sin(t) * 3.0), "v": Vector2(cos(t) * 90.0, rng.randf_range(-20, 10)),
			"col": Color(0.6, 0.8, 1.0) if k % 2 == 0 else Color(0.85, 0.95, 1.0), "life": 0.7, "age": 0.0})


## Kasa-obake close critical: two quick licks, then its one eye goes wide, and a huge lick
## from the foe's feet up over their head throws them up in the air.
func anim_long_tongue(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var stop := clampf(d.position.x - dir * (_reach(a, d) - 6.0), 20.0, W - 20.0)
	if absf(stop - a.position.x) > 2.0:
		await _b12_hop_in(a, stop)
	for n in 2:
		var aim := _b16c_tongue_to(a, _mid(d) + Vector2(0, -6 + n * 10), 14.0)
		a.set_pose("thrust", aim)
		sfx("whoosh", 1.6)
		_light_hit(a, d)
		await wait(5)
		a.set_pose("thrust_wind")
		await wait(4)
	a.set_pose("crit_ready", {"open": 0.0, "wide": true, "hop": 0.6, "tilt": -6.0})
	a.glint = 1.0
	await wait(16)
	var low := _b16c_tongue_to(a, d.position + Vector2(0, -2), 12.0)
	var high := _b16c_tongue_to(a, _mid(d) + Vector2(dir * 4.0, -16.0 - _tall(d) * 0.4), 12.0)
	sfx("whoosh", 1.2, 2.0)
	for i in 8:
		var k := (i + 1) / 8.0
		a.set_pose("slash_up", {"tilt": lerpf(12.0, 4.0, k), "tongue": lerpf(low["tongue"], high["tongue"], k) + 3.0, "tang": lerpf(low["tang"], high["tang"], k)})
		if i == 4:
			impact(a, d, true)
			shake = 6.0
		await wait(1)
	await _b12_fling(d, 16.0, 18)
	a.set_pose("ready")
	await wait(4)
	await _crit_end(a, d)


# ---- the eldritch terror ----

## The sign that glows on the ground under the foe: a ring, a five-pointed star whose points
## are uneven, and runes going round; "s" (0 to 1) its size, "up" a column of light over it.
func _draw_b16c_sigil(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var s: float = e["s"]
	var up: float = e.get("up", 0.0)
	var a: float = clampf(e["life"], 0.0, 1.0)
	var rx := 26.0 * s
	var ry := rx * 0.28
	var c := Color(0.55, 1.0, 0.45, 0.85 * a)
	if up > 0.0:
		L.draw_rect(Rect2(p.x - rx * 0.7, p.y - 120.0, rx * 1.4, 120.0), Color(0.5, 1.0, 0.4, 0.14 * up * a))
		L.draw_rect(Rect2(p.x - rx * 0.3, p.y - 120.0, rx * 0.6, 120.0), Color(0.7, 1.0, 0.6, 0.18 * up * a))
	var ring := PackedVector2Array()
	for i in 33:
		var t := TAU * i / 32.0
		ring.append(p + Vector2(cos(t) * rx, sin(t) * ry))
	L.draw_polyline(ring, c, 1.0)
	var star := PackedVector2Array()
	for i in 6:
		var t: float = float(e.get("spin", 0.0)) + TAU * float(i * 2 % 5) / 5.0
		var j := 0.85 + 0.15 * sin(i * 2.3)
		star.append(p + Vector2(cos(t) * rx * j, sin(t) * ry * j))
	L.draw_polyline(star, c, 1.0)
	for i in 10:
		var t: float = e.get("spin", 0.0) * -0.5 + TAU * i / 10.0
		var q := p + Vector2(cos(t) * rx * 1.15, sin(t) * ry * 1.15)
		L.draw_line(q + Vector2(-1, -1), q + Vector2(1, 1), c, 1.0)


## Eldritch terror far critical: it spreads its wings and its eyes blaze; a sign glows on the
## ground under the foe, and something unseen presses down on them, harder, until it crushes
## them into it.
func anim_elder_sign(a: Fighter, d: Fighter) -> void:
	await _crit_charge(a)
	a.set_pose("crit_ready")
	sfx("dark", 0.8)
	var sig := _custom_back(_draw_b16c_sigil, Vector2(d.position.x, GROUND), {"s": 0.0, "spin": 0.0})
	for i in 10:
		sig["s"] = (i + 1) / 10.0
		sig["spin"] = i * 0.05
		await wait(1)
	a.glint = 1.0
	for i in 22:
		sig["spin"] = 0.5 + i * 0.04
		sig["up"] = minf(1.0, i / 10.0)
		if i == 6 or i == 14:
			_light_hit(a, d)
			d.reacting = true
			d.set_pose("hurt", {"crouch": 3 + i / 4, "lean": 8})
		await wait(1)
	impact(a, d, true)
	sfx("dark", 0.6, 4.0)
	shake = 10.0
	_dust(d.position)
	_dust(d.position + Vector2(10, 0))
	_burst(d.position + Vector2(0, -8), 14, Color(0.55, 1.0, 0.45), Color(0.9, 1.0, 0.8), 130.0)
	sig["up"] = 1.0
	await _stay_hurt(d, 20, {"crouch": 10, "lean": 20})
	sig["fade"] = 3.0
	await _crit_end(a, d)


## Eldritch terror close critical: the tentacles of its face shoot out and seize the foe's
## head and lift them off their feet while its eyes blaze, then its claws rake them.
func anim_grasp_of_madness(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var stop := clampf(d.position.x - dir * (_reach(a, d) - 4.0), 20.0, W - 20.0)
	if absf(stop - a.position.x) > 2.0:
		await _run_to(a, stop, 4.0)
	sfx("whoosh", 0.8)
	for i in 6:
		a.set_pose("thrust", {"reach": (i + 1) / 6.0, "maw": 1.0, "swipe": -0.4})
		await wait(1)
	_light_hit(a, d)
	d.reacting = true
	var lift := 0.0 if _hefty(d) else 10.0
	sfx("dark", 1.0)
	for i in 18:
		var k := minf(1.0, (i + 1) / 8.0)
		d.position.y = GROUND - lift * k
		d.set_pose("hurt", {"lean": -18})
		a.set_pose("windup", {"reach": 1.0, "maw": 1.0, "glow": k, "dip": 0.0, "rise": 0.3 * k})
		if i == 8:
			a.glint = 1.0
		await wait(1)
	sfx("whoosh", 0.7, 2.0)
	a.set_pose("slash", {"reach": 0.6, "glow": 1.0})
	fx.append({"type": "claw", "p": _mid(d), "d": Vector2(dir * 0.4, 1.0).normalized(), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	shake = 9.0
	for i in 5:
		d.position.y = GROUND - lift * (1.0 - (i + 1) / 5.0)
		await wait(1)
	d.position.y = GROUND
	_dust(d.position)
	await _stay_hurt(d, 14, {"crouch": 6, "lean": 14})
	await _crit_end(a, d)


# ---- batch 17: chainsaws, shared (the serial killer and the chainsaw low elf) ----

## Sparks, and now and then a puff of smoke, thrown off where a running chainsaw bites at p.
func _b17_saw_bite(a: Fighter, p: Vector2, n: int) -> void:
	_sparks(p, a.facing, n)
	if rng.randf() < 0.3:
		fx.append({"type": "puff", "p": p + Vector2(0, -2), "v": Vector2(a.facing * rng.randf_range(4, 14), -rng.randf_range(4, 12)),
			"r": 1.6 + rng.randf(), "life": 0.6, "age": 0.0})


## Where the saw meets the foe: their middle, on the near side.
func _b17_saw_pt(a: Fighter, d: Fighter) -> Vector2:
	return Vector2(d.position.x - a.facing * (4.0 + d.front_pad * 0.5), _mid(d).y + 2.0)


## A sawyer's basic blow: the saw swung down into the foe, where it bites and chatters a moment
## before it comes free; from low, swung up instead.
func _b17_saw_strike(a: Fighter, d: Fighter, outcome: String) -> void:
	var rising := a.stance == "low"
	var windup: int = 5 if rising else {"neutral": 9, "dodged": 7, "high": 4}.get(a.stance, 9)
	var blow := "slash_up" if rising else "slash"
	a.set_pose("lowwind" if rising else "windup", {"rev": 0.6})
	sfx("saw", 1.0, -4.0)
	if outcome == "miss":
		_dodge(d, _away(a, d))
	await wait(windup)
	a.set_pose(blow, {"rev": 1.0})
	_arc(a, 80 if rising else -110, -90 if rising else 60, 24, Color(1.0, 0.85, 0.6))
	if outcome != "miss":
		impact(a, d, false)
		sfx("saw", 1.25)
		for i in 8:
			a.set_pose(blow, {"rev": 1.0})
			if i % 2 == 0:
				_b17_saw_bite(a, _b17_saw_pt(a, d), 2)
			await wait(1)
		await wait(6)
	else:
		await wait(14)
	a.stance = "high" if rising else "low"


# ---- the serial killer ----

## The serial killer's run-up: there isn't one. He walks, one heavy step after another, the
## saw ticking over.
func _b17_stalk_in(a: Fighter, x: float) -> void:
	var k := 0
	while absf(x - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, x, 2.6)
		var step := (k / 7) % 2 == 0
		a.set_pose("ready", {"stance": 3 if step else 9, "crouch": 4 if step else 2, "lean": 18, "nod": 8})
		if k % 7 == 0:
			sfx("thud", 0.7, -12.0)
		k += 1
		await wait(1)
	a.set_pose("ready")
	await wait(2)


## Serial killer far critical: the lights flicker. Each time they come back up he is nearer,
## standing still, the saw running; the last time he is already swinging it.
func anim_flicker(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var d0 := dim
	var x0 := a.position.x
	var stop := clampf(d.position.x - dir * (_reach(a, d) - 4.0), 20.0, W - 20.0)
	sfx("saw", 0.9)
	for k in 4:
		dim = 1.0
		a.alpha = 0.0
		d.modulate = Color(0.3, 0.28, 0.34)
		sfx("click", 0.5, -2.0)
		await wait(4 if k == 0 else 3)
		a.position.x = lerpf(x0, stop, (k + 1) / 4.0)
		a.alpha = 1.0
		dim = d0
		d.modulate = Color.WHITE
		if k == 3:
			break
		a.set_pose("ready", {"lean": 16, "nod": 14, "rev": 1.0, "arm": 60, "sword": -14})
		if k == 1:
			sfx("saw", 1.0)
		await wait(10)
	a.set_pose("windup", {"rev": 1.0})
	await wait(3)
	a.set_pose("slash", {"rev": 1.0, "echo": 2})
	_arc(a, -110, 60, 28, Color(1.0, 0.8, 0.6))
	impact(a, d, true)
	shake = 9.0
	sfx("saw", 1.3)
	d.reacting = true
	for i in 12:
		a.set_pose("slash", {"rev": 1.0})
		d.set_pose("hurt", {"lean": -14 - (i % 2) * 4, "crouch": 4})
		if i % 2 == 0:
			_b17_saw_bite(a, _b17_saw_pt(a, d), 3)
		await wait(1)
	await _skid(d, dir * (6.0 if _hefty(d) else 18.0), 12, {"lean": -26})
	await wait(8)
	await _crit_end(a, d)


## Serial killer close critical: a shove with the shoulder that rocks the foe back, then the
## saw goes up over his head in both hands and stays there, roaring, before it comes down on
## them and bites.
func anim_final_cut(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var stop := clampf(d.position.x - dir * (_reach(a, d) - 6.0), 20.0, W - 20.0)
	if absf(stop - a.position.x) > 2.0:
		await _b17_stalk_in(a, stop)
	a.set_pose("thrust", {"arm": 70, "sword": -10, "lean": 34, "ext": 0.0, "nod": 10})
	sfx("swing1", 0.7)
	_light_hit(a, d)
	d.reacting = true
	d.set_pose("hurt", {"lean": -24, "crouch": 5})
	await wait(6)
	sfx("saw", 0.85)
	for i in 20:
		a.set_pose("windup", {"arm": -95, "sword": -92, "lean": -4, "rev": 1.0, "nod": -6})
		d.reacting = true
		d.set_pose("hurt", {"lean": -20, "crouch": 5})
		if i == 8:
			sfx("saw", 1.0)
		if i == 14:
			a.glint = 1.0
		await wait(1)
	a.set_pose("slash", {"rev": 1.0, "echo": 3, "lean": 36, "crouch": 6})
	_arc(a, -100, 60, 30, Color(1.0, 0.8, 0.6))
	impact(a, d, true)
	shake = 11.0
	sfx("saw", 1.35)
	for i in 14:
		a.set_pose("slash", {"rev": 1.0, "lean": 36, "crouch": 6})
		d.reacting = true
		d.set_pose("hurt", {"lean": 16, "crouch": 8})
		if i % 2 == 0:
			_b17_saw_bite(a, _b17_saw_pt(a, d) + Vector2(0, 4), 3)
		await wait(1)
	await _stay_hurt(d, 8, {"lean": 16, "crouch": 8})
	await _crit_end(a, d)


# ---- the enigma ----

## The poses a man would not stand in that the enigma passes through between cuts, by number.
const ENIGMA_ODD := [
	{"lean": 24, "crouch": 1, "stance": 6, "arm": 150, "arm2": 20, "nod": -50, "still": true},
	{"lean": -14, "crouch": 4, "stance": 9, "arm": -40, "arm2": 170, "nod": 70, "still": true},
	{"lean": 38, "crouch": 6, "stance": 4, "nod": 30, "limp": 1.0, "still": true},
	{"lean": 6, "crouch": 0, "stance": 3, "arm": -110, "arm2": -70, "nod": -80, "still": true},
	{"lean": 18, "crouch": 7, "stance": 11, "arm": 60, "arm2": 120, "nod": 90, "still": true},
]


## The enigma's run-up: no running. He is still, and then he is nearer in some other pose, as
## if frames had been cut out of the film.
func _b17_jerk_in(a: Fighter, x: float) -> void:
	var x0 := a.position.x
	var n := maxi(2, ceili(absf(x - x0) / 28.0))
	var j := rng.randi_range(0, ENIGMA_ODD.size() - 1)
	for i in n:
		a.position.x = lerpf(x0, x, (i + 1.0) / n)
		a.set_pose("ready", ENIGMA_ODD[(j + i) % ENIGMA_ODD.size()])
		sfx("click", 0.6 + rng.randf() * 0.3, -6.0)
		await wait(5)
	a.set_pose("ready")
	await wait(2)


## Enigma far critical: stop motion. He comes at the foe in still frames, a different wrong
## pose in each and nothing in between, a click at every cut and the last frame's ghost left
## behind; the final frame is his claws already through them. Then he holds dead still, and
## his head snaps round.
func anim_stop_motion(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var x0 := a.position.x
	var stop := clampf(d.position.x - dir * (_reach(a, d) - 4.0), 20.0, W - 20.0)
	for i in 5:
		a.clones = [{"pos": a.position, "pose": a.pose.duplicate(), "facing": dir, "a": 0.35}]
		a.position.x = lerpf(x0, stop, (i + 1) / 6.0)
		a.set_pose("ready", ENIGMA_ODD[i])
		sfx("click", 0.55 + i * 0.05, -2.0)
		flash = 0.12
		await wait(8)
	a.clones = [{"pos": a.position, "pose": a.pose.duplicate(), "facing": dir, "a": 0.35}]
	a.position.x = stop
	a.set_pose("slash", {"echo": 3, "nod": -30, "still": true, "lean": 40})
	for s: float in [-1.0, 1.0]:
		fx.append({"type": "claw", "p": _mid(d) + Vector2(s * 3.0, -4.0), "d": Vector2(dir * 0.35, 1.0).normalized(), "life": 1.0, "age": 0.0})
	_hanging_cut(_mid(d), 60.0 * dir, 40.0, Color(0.95, 0.92, 0.85))["fade"] = 2.5
	sfx("knife", 0.7, 2.0)
	impact(a, d, true)
	shake = 9.0
	_skid(d, dir * (6.0 if _hefty(d) else 18.0), 12, {"lean": -28})
	await wait(4)
	a.clones = []
	await wait(10)
	a.set_pose("slash", {"nod": 70, "still": true, "lean": 40})
	sfx("click", 0.45)
	await wait(14)
	await _crit_end(a, d)


## Enigma close critical: he bends over backwards, further than a spine goes, until the brim of
## his hat all but touches the ground behind him, arms hanging, and stays there. Then he snaps
## up and forward all at once, and both claws come down on the foe.
func anim_backbend(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var stop := clampf(d.position.x - dir * (_reach(a, d) - 6.0), 20.0, W - 20.0)
	if absf(stop - a.position.x) > 2.0:
		await _b17_jerk_in(a, stop)
	sfx("dark", 0.6, 2.0)
	for i in 14:
		var k := smoothstep(0.0, 1.0, (i + 1) / 14.0)
		a.set_pose("ready", {"lean": lerpf(10.0, -100.0, k), "nod": lerpf(0.0, -110.0, k), "crouch": lerpf(2.0, 0.0, k),
			"stance": 5, "limp": 1.0, "still": true})
		await wait(1)
	sfx("click", 0.4, 2.0)
	await wait(20)
	a.set_pose("windup", {"lean": 6, "arm": -140, "arm2": -120, "nod": 0, "still": true})
	sfx("whoosh", 0.9)
	await wait(3)
	a.set_pose("slash", {"lean": 40, "arm": 40, "arm2": 150, "nod": 10, "echo": 3, "still": true})
	fx.append({"type": "claw", "p": _mid(d), "d": Vector2(dir * 0.4, 1.0).normalized(), "life": 1.0, "age": 0.0})
	_light_hit(a, d)
	sfx("knife", 0.9)
	d.reacting = true
	d.set_pose("hurt", {"lean": 14, "crouch": 4})
	await wait(6)
	a.set_pose("slash", {"lean": 44, "arm": 150, "arm2": 30, "nod": 20, "echo": 3, "crouch": 6, "still": true})
	fx.append({"type": "claw", "p": _mid(d) + Vector2(0, -3), "d": Vector2(dir * 0.3, 1.0).normalized(), "life": 1.0, "age": 0.0})
	_hanging_cut(_mid(d), -60.0 * dir, 40.0, Color(0.95, 0.92, 0.85))["fade"] = 2.5
	sfx("knife", 0.7, 2.0)
	impact(a, d, true)
	shake = 10.0
	await _skid(d, dir * (6.0 if _hefty(d) else 20.0), 14, {"lean": -30})
	await wait(8)
	await _crit_end(a, d)


## The enigma's coat and hat at e.p, from standing (k 0) to crumpled empty on the ground (k 1).
func _draw_b17_coat(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var k: float = e["k"]
	var a: float = clampf(e["life"], 0.0, 1.0)
	var s: float = e["dir"] * Fighter.S * e["size"]
	var stand := [Vector2(-3.2, -21.0), Vector2(3.0, -21.0), Vector2(4.4, -5.0), Vector2(2.0, -4.4), Vector2(-2.0, -4.6), Vector2(-4.0, -5.0)]
	var heap := [Vector2(-3.0, -2.6), Vector2(2.6, -3.0), Vector2(6.0, -0.2), Vector2(2.0, 0.0), Vector2(-3.0, 0.0), Vector2(-6.4, -0.2)]
	var pts := PackedVector2Array()
	for i in stand.size():
		var v: Vector2 = stand[i].lerp(heap[i], k)
		pts.append(p + Vector2(v.x * s, v.y * absf(s)))
	var coat: Color = e["coat"]
	L.draw_colored_polygon(pts, Color(coat, a))
	L.draw_polyline(pts + PackedVector2Array([pts[0]]), Color(coat.darkened(0.4), a), 1.0)
	var hat: Color = e["hat"]
	var hy := lerpf(-27.0, -3.4, k * k) * absf(s)
	var hp := p + Vector2(lerpf(0.0, 1.6, k) * s, hy)
	var tilt := k * 0.5 * signf(s)
	var brim := Vector2(5.0, 0).rotated(tilt) * absf(s)
	var top := Vector2(0, -2.8).rotated(tilt) * absf(s)
	L.draw_line(hp - brim, hp + brim, Color(hat, a), 1.2 * absf(s))
	L.draw_colored_polygon(PackedVector2Array([hp - brim * 0.55, hp + brim * 0.55, hp + brim * 0.45 + top, hp - brim * 0.5 + top]), Color(hat, a))


## The enigma's Abscond: he goes still, arms dead at his sides, and then he is not in his clothes
## any more: the coat drops empty and the hat falls on it. A moment later they are gone too.
func anim_empty_coat(a: Fighter, d: Fighter) -> void:
	a.set_pose("ready", {"limp": 1.0, "nod": 40, "still": true, "lean": 0})
	await wait(16)
	a.set_pose("ready", {"limp": 1.0, "nod": -60, "still": true, "lean": 0})
	sfx("click", 0.45)
	await wait(10)
	var heap := _custom(_draw_b17_coat, a.position, {"k": 0.0, "dir": a.facing, "size": a.size, "coat": a.pal["coat"], "hat": a.pal["hat"]})
	a.alpha = 0.0
	for i in 12:
		heap["k"] = smoothstep(0.0, 1.0, (i + 1) / 12.0)
		await wait(1)
	sfx("thud", 0.6, -6.0)
	_dust(a.position)
	await wait(30)
	heap["fade"] = 2.0
	await wait(20)


# ---- the giant boomerang ----

## The boomerang swung back over his shoulder to throw (extras over "windup": only shooters have "aim").
const JARRAH_AIM := {"lean": -12, "crouch": 4, "stance": 10, "arm": 172, "sword": 150, "arm2": 20}

## The giant boomerang's throw: swung back over his shoulder and hurled sidearm, it goes out to
## the foe on a long low loop and comes back to his hand.
func _b17_big_throw(a: Fighter, d: Fighter, outcome: String) -> void:
	if outcome == "crit":
		await _ranged_crit(a, d)
		return
	a.set_pose("windup", JARRAH_AIM)
	await wait(10)
	a.set_pose("slash", {"thrown": true, "arm2": 150})
	sfx("throw", 0.7)
	if outcome == "miss":
		_dodge(d, _away(a, d))
	var on_hit := func() -> void:
		if outcome != "miss":
			impact(a, d, false)
	await _boomerang_loop(a, d.position.x, 22.0, 36, on_hit, 2.5)
	a.set_pose("slash_up")
	sfx("light", 0.7)
	await wait(10)
	a.set_pose("ready")
	await wait(4)


## A point on the quadratic curve from p0 to p2 by way of c, at t.
func _b17_bez(p0: Vector2, c: Vector2, p2: Vector2, t: float) -> Vector2:
	return p0.lerp(c, t).lerp(c.lerp(p2, t), t)


## Giant boomerang far critical: he hurls the boomerang on a long loop that clips the foe as it
## goes past and swings round high behind them. He sprints in under it, and as it comes back he
## leaps, catches it at the top of the jump, and brings it down on them.
func anim_return_flight(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("windup", JARRAH_AIM)
	await wait(8)
	a.set_pose("slash", {"thrown": true, "arm2": 150})
	sfx("throw", 0.6)
	var p0 := _whip_tip(a)
	var b := _custom(_draw_boomerang, p0, {"spin": 0.0, "size": 2.5})
	var stop := clampf(d.position.x - dir * (_reach(a, d) - 8.0), 20.0, W - 20.0)
	var x0 := a.position.x
	var m := _mid(d)
	var apex := Vector2(clampf(d.position.x + dir * 34.0, 8.0, W - 8.0), GROUND - 64.0 - _tall(d))
	var high := 26.0
	var catch := Vector2(stop + dir * 6.0, GROUND - high - 36.0)
	var clipped := false
	var n := 36
	for i in n:
		var f := (i + 1) / float(n)
		if f <= 0.5:
			b["p"] = _b17_bez(p0, Vector2(apex.x, m.y + 4.0), apex, f * 2.0)
		else:
			b["p"] = _b17_bez(apex, Vector2(lerpf(apex.x, catch.x, 0.5), apex.y - 14.0), catch, f * 2.0 - 1.0)
		b["spin"] = float(b["spin"]) + 0.6
		if i % 6 == 0:
			sfx("whoosh", 0.8)
		if not clipped and dir * (b["p"].x - d.position.x) > -4.0:
			clipped = true
			_light_hit(a, d)
			d.reacting = true
			d.set_pose("hurt", {"lean": -16})
		if i >= 6 and i < 22:
			a.position.x = lerpf(x0, stop, (i - 5) / 16.0)
			a.set_pose("run" if (i / 4) % 2 == 0 else "run2", {"thrown": true})
		elif i >= 22:
			var k := (i - 21) / float(n - 22)
			a.position = Vector2(stop, GROUND - sin(k * PI * 0.5) * high)
			a.set_pose("jump", {"thrown": true, "arm": -80, "arm2": -100})
		await wait(1)
	b["life"] = 0.0
	a.position = Vector2(stop, GROUND - high)
	a.set_pose("windup", {"two": true, "lean": -10})
	sfx("light", 0.6)
	a.glint = 1.0
	await wait(8)
	for i in 6:
		a.position.y = GROUND - high * (1.0 - (i + 1) / 6.0)
		a.set_pose("slash", {"two": true, "echo": 3, "lean": 34, "crouch": 3})
		await wait(1)
	a.position.y = GROUND
	a.set_pose("slash", {"two": true, "lean": 36, "crouch": 7})
	_arc(a, -130, 70, 30, Color(0.85, 0.6, 0.35))
	impact(a, d, true)
	shake = 11.0
	_dust(d.position)
	_earth_burst(d.position.x, 8)
	await _stay_hurt(d, 18, {"crouch": 9, "lean": 18})
	await _crit_end(a, d)


## Giant boomerang close critical: the bend of the boomerang hooked behind the foe's knee and
## yanked, and down they go on one knee; then up over his head in both hands and down on them.
func anim_hook_and_smash(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var stop := clampf(d.position.x - dir * (_reach(a, d) - 6.0), 20.0, W - 20.0)
	if absf(stop - a.position.x) > 2.0:
		await _run_to(a, stop, 6.0)
	a.set_pose("lowwind", {"arm": 100, "sword": 70, "arm2": 40, "crouch": 6})
	await wait(5)
	a.set_pose("slash_up", {"lean": -14, "arm": 150, "sword": 120, "arm2": 160, "crouch": 4})
	sfx("swing1", 0.8)
	_light_hit(a, d)
	d.reacting = true
	if not _hefty(d):
		var dx := -dir * 6.0
		for i in 4:
			d.position.x += dx / 4.0
			d.set_pose("hurt", {"lean": 20, "crouch": 8})
			await wait(1)
	d.set_pose("hurt", {"lean": 20, "crouch": 9})
	_dust(d.position)
	await wait(4)
	a.set_pose("windup", {"two": true, "lean": -12})
	a.glint = 1.0
	for i in 14:
		d.reacting = true
		d.set_pose("hurt", {"lean": 20, "crouch": 9})
		await wait(1)
	a.set_pose("slash", {"two": true, "echo": 3, "crouch": 7, "lean": 36})
	_arc(a, -130, 70, 30, Color(0.85, 0.6, 0.35))
	impact(a, d, true)
	shake = 11.0
	_dust(d.position)
	_earth_burst(d.position.x, 8)
	await _stay_hurt(d, 18, {"crouch": 9, "lean": 22})
	await _crit_end(a, d)


# ---- the sludge monster ----

## A column of sludge at e.p, rising round whoever is in it: "h" high, "w" across.
func _draw_b17_column(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var h: float = e["h"]
	var w: float = e["w"]
	var a: float = clampf(e["life"], 0.0, 1.0)
	var t: float = e["age"]
	if h < 1.0:
		return
	var goo: Color = e["goo"]
	var goo2: Color = e["goo2"]
	var pts := PackedVector2Array()
	for i in 9:
		var y := -h * i / 8.0
		pts.append(p + Vector2(w * 0.5 + sin(t * 9.0 + i * 1.3) * 1.4, y))
	for i in 7:
		var q := TAU * 0.5 * (i + 1) / 8.0
		pts.append(p + Vector2(cos(q) * w * 0.5, -h - sin(q) * 4.0))
	for i in 9:
		var y := -h * (8 - i) / 8.0
		pts.append(p + Vector2(-w * 0.5 + sin(t * 8.0 + i * 1.7) * 1.4, y))
	L.draw_colored_polygon(pts, Color(goo, 0.82 * a))
	L.draw_polyline(pts, Color(goo2, a), 1.0)
	L.draw_line(p + Vector2(-w * 0.2, -2.0), p + Vector2(-w * 0.15, -h * 0.85), Color(1.0, 1.0, 0.8, 0.3 * a), 1.0)
	for i in 4:
		var k := fmod(t * 1.4 + i * 0.27, 1.0)
		L.draw_circle(p + Vector2((i - 1.5) * w * 0.22, -k * h), 0.6 + k, Color(0.8, 0.95, 0.45, 0.7 * a * (1.0 - k)))


## Sludge left round the foe's feet at e.p, "w" across, "h" deep.
func _draw_b17_splat(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var w: float = e["w"]
	var h: float = e["h"]
	var a: float = clampf(e["life"], 0.0, 1.0)
	var t: float = e["age"]
	var goo: Color = e["goo"]
	var pts := PackedVector2Array()
	for i in 13:
		var q := PI * i / 12.0
		var lump := 1.0 + sin(t * 5.0 + i * 2.3) * 0.12
		pts.append(p + Vector2(-cos(q) * w * 0.5, -sin(q) * h * lump))
	L.draw_colored_polygon(pts, Color(goo, a))
	L.draw_polyline(pts, Color(e["goo2"], a), 1.0)


## Sludge monster far critical: it melts into its puddle, and the puddle slides across the
## ground and under the foe; then all of it surges up round them in one column, holds them in
## it, bubbling, and drops away, and the monster pulls itself back up beside them.
func anim_low_tide(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	sfx("water", 0.6)
	for i in 10:
		a.set_pose("ready", {"melt": (i + 1) / 10.0})
		await wait(1)
	var x1 := d.position.x
	var k := 0
	while absf(x1 - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, x1, 6.0)
		a.set_pose("ready", {"melt": 1.0})
		if k % 3 == 0:
			fx.append({"type": "spark", "p": a.position + Vector2(-dir * 8, -1), "v": Vector2(-dir * rng.randf_range(20, 50), -rng.randf_range(20, 50)),
				"col": a.pal["goo"], "life": 0.6, "age": 0.0})
		k += 1
		await wait(1)
	var col := _custom(_draw_b17_column, Vector2(x1, GROUND), {"h": 0.0, "w": 14.0 + d.front_pad * 1.5, "goo": a.pal["goo"], "goo2": a.pal["goo2"]})
	var top := 36.0 + _tall(d) * 1.2
	sfx("water", 0.8, 2.0)
	shake = 4.0
	d.reacting = true
	for i in 8:
		col["h"] = (i + 1) / 8.0 * top
		d.set_pose("hurt", {"lean": 10, "crouch": 3})
		await wait(1)
	for i in 18:
		d.set_pose("hurt", {"lean": 6 + (i % 3) * 3, "crouch": 3})
		if i == 3 or i == 11:
			_light_hit(a, d)
			sfx("water", 1.2, -4.0)
		await wait(1)
	impact(a, d, true)
	shake = 8.0
	_burst(_mid(d), 16, a.pal["goo"], a.pal["bubble"], 150.0)
	var xs := a.position.x
	var xe := clampf(d.position.x - dir * (_reach(a, d) - 2.0), 16.0, W - 16.0)
	for i in 10:
		var f := (i + 1) / 10.0
		col["h"] = top * (1.0 - f) * (1.0 - f)
		a.position.x = lerpf(xs, xe, f)
		a.set_pose("ready", {"melt": 1.0 - f})
		d.set_pose("hurt", {"lean": -16, "crouch": 6})
		await wait(1)
	col["life"] = 0.0
	await _stay_hurt(d, 10, {"crouch": 6, "lean": -16})
	await _crit_end(a, d)


## Sludge monster close critical: a backhand to the foe, then both arms go up and run together
## into one great ball of sludge over its head, swelling and dripping; it brings the whole mass
## down on them, and they are left knee-deep in the splash.
func anim_sludge_slam(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var stop := clampf(d.position.x - dir * (_reach(a, d) - 4.0), 20.0, W - 20.0)
	if absf(stop - a.position.x) > 2.0:
		await _run_to(a, stop, 4.0)
	a.set_pose("lowwind")
	await wait(4)
	a.set_pose("slash_up", {"echo": 2})
	_arc(a, 80, -80, 22, Color(0.8, 1.0, 0.5))
	_light_hit(a, d)
	d.reacting = true
	d.set_pose("hurt", {"lean": -18})
	await wait(6)
	for i in 16:
		a.set_pose("crit_ready", {"glob": (i + 1) / 16.0, "arm": -78, "arm2": -102})
		d.reacting = true
		d.set_pose("hurt", {"lean": -12})
		if i % 5 == 0:
			sfx("water", 0.5 + i * 0.02, -4.0)
		await wait(1)
	a.glint = 1.0
	await wait(6)
	a.set_pose("windup", {"arm": -110, "arm2": -120, "glob": 1.0, "lean": -10})
	await wait(4)
	a.set_pose("slash", {"arm": 40, "arm2": 30, "lean": 36, "ext": 2.0, "echo": 2})
	var splat := _custom(_draw_b17_splat, d.position, {"w": 20.0 + d.front_pad * 1.5, "h": 9.0, "goo": a.pal["goo"], "goo2": a.pal["goo2"]})
	impact(a, d, true)
	sfx("water", 0.7)
	shake = 10.0
	_burst(_mid(d) + Vector2(0, -6), 18, a.pal["goo"], a.pal["bubble"], 160.0)
	await _stay_hurt(d, 20, {"crouch": 9, "lean": 14})
	splat["fade"] = 2.0
	await _crit_end(a, d)


# ---- the chainsaw low elf ----

## The chainsaw low elf's run-up: she guns the saw and digs its nose in, and it drags her to the
## foe in a spray of sparks and dirt, heels skidding.
func _b17_saw_drag_in(a: Fighter, x: float) -> void:
	var dir := a.facing
	sfx("saw", 1.1)
	var k := 0
	while absf(x - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, x, 5.0)
		a.set_pose("charge", {"lean": 2, "crouch": 6, "stance": 12, "arm": 52, "sword": 30, "rev": 1.0, "hair": 7})
		if k % 2 == 0:
			fx.append({"type": "spark", "p": a.position + Vector2(dir * 18.0, -1.0), "v": Vector2(-dir * rng.randf_range(40, 110), -rng.randf_range(20, 80)),
				"col": Color(1, 1, 0.7) if k % 4 == 0 else Color(0.55, 0.4, 0.25), "life": 0.6, "age": 0.0})
		if k % 6 == 0:
			_dust(a.position)
		k += 1
		await wait(1)
	a.set_pose("ready")
	await wait(2)


## The furrow the saw tears through the ground, from e.p to e.x1.
func _draw_b17_trench(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var x1: float = e["x1"]
	var a: float = clampf(e["life"], 0.0, 1.0)
	L.draw_line(p, Vector2(x1, p.y), Color(0.22, 0.14, 0.08, 0.9 * a), 2.0)
	L.draw_line(p + Vector2(0, -1.5), Vector2(x1, p.y - 1.5), Color(0.55, 0.4, 0.25, 0.8 * a), 1.0)
	var n := int(absf(x1 - p.x) / 7.0)
	for i in n:
		var x := lerpf(p.x, x1, (i + 0.5) / maxf(1.0, n))
		L.draw_circle(Vector2(x, p.y - 2.0 - (i % 2)), 1.0, Color(0.45, 0.3, 0.17, a))


## Chainsaw low elf far critical: she drives the saw into the ground and it tears a furrow
## straight to the foe, dragging her behind it in a spray of dirt, and rips up out of the earth
## under them.
func anim_ground_ripper(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	sfx("saw", 0.9)
	for i in 10:
		a.set_pose("crit_ready")
		if i % 4 == 0:
			sfx("saw", 1.0 + i * 0.03, -4.0)
		await wait(1)
	a.set_pose("lowwind", {"rev": 1.0, "arm": 80, "sword": 58, "lean": -6, "crouch": 6})
	_earth_burst(a.position.x + dir * 16.0, 8)
	shake = 3.0
	await wait(8)
	var x0 := a.position.x + dir * 16.0
	var stop := clampf(d.position.x - dir * (_reach(a, d) - 6.0), 20.0, W - 20.0)
	var trench := _custom_back(_draw_b17_trench, Vector2(x0, GROUND), {"x1": x0})
	a.trail = true
	var k := 0
	while absf(stop - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, stop, 6.0)
		a.set_pose("charge", {"lean": 0, "crouch": 7, "stance": 13, "arm": 64, "sword": 44, "rev": 1.0, "hair": 7})
		trench["x1"] = a.position.x + dir * 16.0
		if k % 2 == 0:
			_earth_burst(a.position.x + dir * 16.0, 2)
		if k % 6 == 0:
			sfx("saw", 1.0 + k * 0.02, -2.0)
		k += 1
		await wait(1)
	a.trail = false
	a.set_pose("slash_up", {"rev": 1.0, "echo": 3})
	_arc(a, 80, -90, 28, a.pal["glow"])
	_earth_burst(d.position.x, 12)
	impact(a, d, true)
	shake = 10.0
	_burst(_mid(d), 14, a.pal["glow"], Color(1, 1, 0.7), 160.0)
	await _b12_fling(d, 16.0, 18)
	trench["fade"] = 1.5
	await wait(6)
	await _crit_end(a, d)


## Chainsaw low elf close critical: the saw driven into the foe, and while it grinds she
## overclocks the magitek engine until the whole saw glows; the engine backfires a burst of green
## light through them, and the kick of it skids her back.
func anim_overclock(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var stop := clampf(d.position.x - dir * (_reach(a, d) - 8.0), 20.0, W - 20.0)
	if absf(stop - a.position.x) > 2.0:
		await _b17_saw_drag_in(a, stop)
	a.set_pose("thrust_wind", {"rev": 1.0})
	sfx("saw", 1.0)
	await wait(5)
	a.set_pose("thrust", {"rev": 1.0, "ext": 1.2})
	_light_hit(a, d)
	d.reacting = true
	var glow: Color = a.pal["glow"]
	for i in 26:
		a.set_pose("thrust", {"rev": 1.0, "ext": 1.2, "lean": 24 + (i % 2) * 2})
		d.set_pose("hurt", {"lean": -12, "crouch": 4})
		_b17_saw_bite(a, _b17_saw_pt(a, d), 1)
		if i % 3 == 0:
			_embers(_whip_tip(a) - Vector2(dir * 10.0, 0.0), 1, 3.0, glow)
		if i % 6 == 0:
			sfx("saw", 1.1 + i * 0.02)
		a.flash = 0.5 if i > 14 and i % 4 < 2 else 0.0
		if i == 13:
			_light_hit(a, d)
		await wait(1)
	a.flash = 0.0
	flash = 0.6
	sfx("boom", 1.4, -4.0)
	_burst(_b17_saw_pt(a, d), 22, glow, Color.WHITE, 200.0)
	fx.append({"type": "circle", "p": _b17_saw_pt(a, d), "col": glow, "life": 1.0, "age": 0.0})
	impact(a, d, true)
	shake = 10.0
	_skid(d, dir * (8.0 if _hefty(d) else 26.0), 14, {"lean": -30})
	var ax := a.position.x
	for i in 8:
		a.position.x = clampf(lerpf(ax, ax - dir * 10.0, 1.0 - pow(1.0 - (i + 1) / 8.0, 2.0)), 16.0, W - 16.0)
		a.set_pose("ready", {"lean": -14, "rev": 0.5})
		await wait(1)
	await wait(8)
	await _crit_end(a, d)


# ---- the hylian hero ----

## A beam of light the shape of a sword's point, flying along e.dir, moved by its "v".
func _draw_b17_beam(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var a: float = clampf(e["life"], 0.0, 1.0)
	var d: float = e["dir"]
	var tip := p + Vector2(d * 9.0, 0)
	var tail := p - Vector2(d * 9.0, 0)
	L.draw_line(tail, tip, Color(0.6, 0.9, 1.0, 0.35 * a), 6.0)
	L.draw_colored_polygon(PackedVector2Array([tail, p + Vector2(0, -2.2), tip, p + Vector2(0, 2.2)]), Color(0.8, 0.97, 1.0, a))
	L.draw_line(tail + Vector2(d * 3.0, 0), tip, Color(1, 1, 1, a), 1.0)


## A flat ring of light round e.p, "r" across, in e.col: a blade swung all the way round.
func _draw_b17_ring(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var r: float = e["r"]
	var a: float = clampf(e["life"], 0.0, 1.0)
	var c: Color = e["col"]
	var pts := PackedVector2Array()
	for i in 29:
		var t := TAU * i / 28.0
		pts.append(p + Vector2(cos(t) * r, sin(t) * r * 0.32))
	L.draw_polyline(pts, Color(c, 0.35 * a), 4.0)
	L.draw_polyline(pts, Color(c.lightened(0.5), 0.9 * a), 1.4)


## Hylian hero far critical: a thrust from where he stands sends a beam of light off the point
## of his sword to strike the foe; he is right behind it, leaps, and comes down on them with the
## blade.
func anim_sword_beam(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("thrust_wind", {"glow": 1.0})
	sfx("shine", 1.2)
	await wait(6)
	a.set_pose("thrust", {"glow": 1.0})
	sfx("cast", 1.4)
	var bp := _whip_tip(a)
	bp.y = clampf(bp.y, _mid(d).y - 6.0, _mid(d).y + 6.0)
	var beam := _custom(_draw_b17_beam, bp, {"dir": float(dir), "v": Vector2(dir * 540.0, 0.0)})
	var hx := d.position.x - dir * (6.0 + d.front_pad * 0.5)
	var stop := clampf(d.position.x - dir * (_reach(a, d) - 6.0), 20.0, W - 20.0)
	var jump_at := stop - dir * 24.0
	var hit := false
	var k := 0
	var x0 := a.position.x
	while not hit or dir * (jump_at - a.position.x) > 0.5:
		if not hit and dir * (beam["p"].x - hx) >= 0.0:
			hit = true
			beam["life"] = 0.0
			beam.erase("v")
			_light_hit(a, d)
			_burst(Vector2(hx, beam["p"].y), 10, Color(0.7, 0.95, 1.0), Color.WHITE, 120.0)
			d.reacting = true
			d.set_pose("hurt", {"lean": -18})
		if k >= 4 and dir * (jump_at - a.position.x) > 0.5:
			a.position.x = move_toward(a.position.x, jump_at, 6.0)
			a.set_pose("run" if (k / 4) % 2 == 0 else "run2")
		elif dir * (jump_at - x0) <= 0.5:
			a.set_pose("ready")
		k += 1
		await wait(1)
	var xs := a.position.x
	for i in 12:
		var f := (i + 1) / 12.0
		a.position = Vector2(lerpf(xs, stop, f), GROUND - sin(f * PI) * 26.0)
		a.set_pose("jump" if i < 5 else "windup", {"glow": 1.0, "lean": -10})
		if i == 5:
			a.glint = 1.0
		d.reacting = true
		await wait(1)
	a.position.y = GROUND
	a.set_pose("slash", {"glow": 1.0, "echo": 3, "crouch": 7})
	_arc(a, -120, 70, 30, Color(0.75, 0.95, 1.0))
	impact(a, d, true)
	shake = 9.0
	_dust(a.position)
	await _stay_hurt(d, 18, {"crouch": 8, "lean": 12})
	await _crit_end(a, d)


## Hylian hero close critical: the spin attack. He crouches with the sword drawn back and holds
## it there while it fills with light; then he lets go, one whole turn and another, a ring of
## light round him that cuts through the foe each time round.
func anim_spin_attack(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var stop := clampf(d.position.x - dir * (_reach(a, d) - 2.0), 20.0, W - 20.0)
	if absf(stop - a.position.x) > 2.0:
		await _run_to(a, stop, 6.0)
	sfx("charge", 1.3, -4.0)
	for i in 22:
		var g := (i + 1) / 22.0
		a.set_pose("lowwind", {"glow": g, "crouch": 7, "stance": 12, "lean": 10, "arm": 160, "sword": 178, "arm2": 30})
		if i % 3 == 0:
			var tip := _whip_tip(a)
			var from := tip + Vector2.from_angle(rng.randf() * TAU) * 12.0
			fx.append({"type": "spark", "p": from, "v": (tip - from) * 6.0, "col": Color(0.75, 0.95, 1.0), "life": 0.3, "age": 0.0})
		await wait(1)
	a.glint = 1.0
	sfx("shine", 1.4)
	await wait(4)
	var ring := _custom(_draw_b17_ring, a.position + Vector2(0, -18), {"r": 0.0, "col": Color(0.6, 0.92, 1.0)})
	sfx("whoosh", 0.8, 4.0)
	for i in 16:
		var turn := fmod((i + 1) / 8.0, 1.0)
		a.facing = dir if turn < 0.25 or turn >= 0.75 else -dir
		a.set_pose("slash", {"glow": 1.0, "arm": 10, "sword": 4, "lean": 12, "crouch": 5, "echo": 2})
		ring["r"] = minf(1.0, (i + 1) / 4.0) * 30.0
		if i == 3:
			_light_hit(a, d)
			d.reacting = true
			d.set_pose("hurt", {"lean": -14})
		if i == 8:
			sfx("whoosh", 1.0, 4.0)
		await wait(1)
	a.facing = dir
	a.set_pose("slash", {"glow": 1.0, "echo": 3, "lean": 30, "crouch": 6})
	_arc(a, -150, 60, 30, Color(0.75, 0.95, 1.0))
	ring["fade"] = 4.0
	impact(a, d, true)
	shake = 9.0
	_burst(_mid(d), 14, Color(0.75, 0.95, 1.0), Color.WHITE, 150.0)
	await _skid(d, dir * (6.0 if _hefty(d) else 20.0), 14, {"lean": -28})
	await wait(6)
	a.set_pose("ready")
	await _crit_end(a, d)


# ---- batch 18 ----

# ---- the apparition ----

## Frost spreading over the ground round e.p, "r" wide: a pale sheet with crystals on it.
func _draw_b18_frost(L: CanvasItem, e: Dictionary) -> void:
	var a: float = clampf(e["life"], 0.0, 1.0)
	var p: Vector2 = e["p"]
	var r: float = e["r"]
	if r < 1.0:
		return
	var pts := PackedVector2Array()
	for i in 20:
		var t := TAU * i / 20.0
		var q := r * (1.0 + 0.12 * sin(t * 5.0 + 1.3))
		pts.append(p + Vector2(cos(t) * q, sin(t) * q * 0.22))
	L.draw_colored_polygon(pts, Color(0.8, 0.94, 1.0, 0.55 * a))
	for i in 7:
		var x := p.x + (i - 3) * r * 0.26
		var hgt := 3.0 + (i % 3) * 2.0
		L.draw_line(Vector2(x, p.y), Vector2(x + (i % 2) * 1.5 - 0.7, p.y - hgt * minf(1.0, r / 18.0)), Color(0.92, 0.98, 1.0, 0.85 * a), 1.0)


## Ice creeping over the foe at e.p, "k" (0 to 1) how far it has grown: shards round their
## middle, growing up and out.
func _draw_b18_rime(L: CanvasItem, e: Dictionary) -> void:
	var a: float = clampf(e["life"], 0.0, 1.0)
	var p: Vector2 = e["p"]
	var k: float = e["k"]
	var s: float = e["s"]
	for i in 9:
		var ang := -PI * 0.5 + (i - 4) * 0.42
		var ln_ := (5.0 + (i % 3) * 3.0) * k * s
		var base := p + Vector2(cos(ang + PI * 0.5) * 7.0 * s, 10.0 * s - absf(i - 4) * 1.6 * s)
		var tip := base + Vector2.from_angle(ang) * ln_
		var side := Vector2.from_angle(ang).orthogonal() * 1.4
		L.draw_colored_polygon(PackedVector2Array([base + side, base - side, tip]), Color(0.75, 0.92, 1.0, 0.7 * a))
		L.draw_line(base, tip, Color(1, 1, 1, 0.8 * a), 0.6)


## Apparition far critical: she fades to nothing, and the ground under the foe goes white with
## frost; she is there in front of them, face to face, and throws back her veil.
func anim_unveiled(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var col: Color = a.pal["glow"]
	await _crit_charge(a)
	a.set_pose("crit_ready")
	sfx("dark", 0.8)
	for i in 10:
		a.alpha = 1.0 - (i + 1) / 10.0
		if i % 2 == 0:
			_wisp(_mid(a) + Vector2(rng.randf_range(-6, 6), rng.randf_range(-8, 8)), Vector2(0, -30), col)
		await wait(1)
	var frost := _custom_back(_draw_b18_frost, Vector2(d.position.x, GROUND + 1), {"r": 0.0})
	sfx("ward", 0.6)
	for i in 10:
		frost["r"] = 22.0 * (i + 1) / 10.0 + d.front_pad * 0.5
		await wait(1)
	a.position.x = clampf(d.position.x - dir * (16.0 + d.front_pad), 16.0, W - 16.0)
	a.set_pose("ready", {"arm": 30, "arm2": 40, "ext": 0.4})
	for i in 6:
		a.alpha = (i + 1) / 6.0
		await wait(1)
	a.set_pose("crit_ready", {"unveil": 1.0, "arm": -60, "arm2": -70, "lean": 8})
	a.glint = 1.0
	sfx("dark", 1.4, 2.0)
	impact(a, d, true)
	flash = 0.6
	shake = 7.0
	d.flash = 1.0
	_burst(_mid(d), 16, col, Color.WHITE, 140.0)
	await _skid(d, dir * (4.0 if _hefty(d) else 12.0), 18, {"lean": -30, "crouch": 3})
	frost["fade"] = 2.0
	await wait(4)
	await _crit_end(a, d)


## Apparition close critical: she glides into the foe and puts her arms round them, and the
## ice climbs over them while she holds on; she lets go, and it shatters.
func anim_last_embrace(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var stop := clampf(d.position.x - dir * (15.0 + d.front_pad * 0.7), 16.0, W - 16.0)
	if absf(stop - a.position.x) > 2.0:
		await _b10_glide(a, stop)
	a.set_pose("ready", {"lean": 18, "arm": -4, "arm2": 6, "ext": 1.4})
	_light_hit(a, d)
	d.reacting = true
	var sz := 1.0 + _tall(d) / 28.0
	var rime := _custom(_draw_b18_rime, _mid(d), {"k": 0.0, "s": sz})
	sfx("ward", 0.7)
	for i in 18:
		rime["k"] = (i + 1) / 18.0
		if i % 3 == 0:
			_wisp(_mid(d) + Vector2(rng.randf_range(-8, 8), rng.randf_range(-10, 4)), Vector2(rng.randf_range(-4, 4), -24), Color(0.8, 0.95, 1.0))
		d.set_pose("hurt", {"lean": -10, "crouch": 2})
		await wait(1)
	a.set_pose("dodge", {"lean": -8, "arm": 60, "arm2": 80})
	for i in 6:
		a.position.x -= dir * 1.4
		await wait(1)
	rime["life"] = 0.0
	impact(a, d, true)
	sfx("ward", 1.3, 2.0)
	shake = 8.0
	flash = 0.4
	_burst(_mid(d), 18, Color(0.75, 0.92, 1.0), Color.WHITE, 160.0)
	await _stay_hurt(d, 16, {"crouch": 8, "lean": 10})
	a.set_pose("ready")
	await _crit_end(a, d)


## The colours a shape takes when the apparition wears it: everything gone pale and cold,
## half way to her own grave-white.
func _b18_ghost_colors(pal: Dictionary) -> Dictionary:
	var out := pal.duplicate()
	for k in out:
		if out[k] is Color:
			var c: Color = out[k]
			out[k] = c.lerp(Color(0.82, 0.92, 1.0, c.a), 0.55)
	return out


# ---- the barbarian ----

## Barbarian far critical: a roar with the greatsword up, a run, and a leap that brings
## him down out of the sky on the foe with the whole weight of the blade.
func anim_leaping_cleave(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready", {"maw": 1.0})
	sfx("roar", 0.8)
	shake = 3.0
	await wait(10)
	var stop := clampf(d.position.x - dir * (_reach(a, d) - 8.0), 20.0, W - 20.0)
	var jump_at := stop - dir * 28.0
	if dir * (jump_at - a.position.x) > 2.0:
		await _run_to(a, jump_at, 7.0)
	var xs := a.position.x
	a.trail = true
	for i in 16:
		var f := (i + 1) / 16.0
		a.position = Vector2(lerpf(xs, stop, f), GROUND - sin(f * PI) * 34.0)
		a.set_pose("jump" if i < 6 else "windup", {"lean": -14})
		if i == 7:
			a.glint = 1.0
			sfx("swing3", 0.7)
		d.reacting = true
		await wait(1)
	a.trail = false
	a.position.y = GROUND
	a.set_pose("slash", {"echo": 3, "crouch": 8, "lean": 36})
	_arc(a, -130, 80, 32, Color(1.0, 0.85, 0.6))
	impact(a, d, true)
	shake = 11.0
	_dust(a.position)
	_dust(d.position)
	_furrow(d.position + Vector2(-dir * 4, 0), dir, 8)
	await _stay_hurt(d, 20, {"crouch": 9, "lean": 12})
	await _crit_end(a, d)


## Barbarian close critical: he butts the foe in the face with his forehead, and while they
## reel he heaves the greatsword back over his head and splits the air down onto them.
func anim_skull_splitter(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _b8_step_in(a, d, 26.0, 8, "run")
	a.set_pose("ready", {"lean": -4, "nod": -10})
	await wait(5)
	a.set_pose("ready", {"lean": 34, "nod": 24, "crouch": 4})
	sfx("thud", 1.2)
	_light_hit(a, d)
	d.reacting = true
	for i in 8:
		d.set_pose("hurt", {"lean": -26, "nod": -20})
		await wait(1)
	a.set_pose("windup", {"lean": -16, "arm": -100, "sword": -125})
	a.glint = 1.0
	await wait(10)
	a.set_pose("slash", {"echo": 3, "crouch": 8, "lean": 38, "arm": 60, "sword": 95})
	sfx("swing3", 0.8)
	_arc(a, -150, 90, 30, Color(1.0, 0.85, 0.6))
	impact(a, d, true)
	shake = 10.0
	_sparks(_mid(d), dir, 10)
	_furrow(d.position + Vector2(-dir * 2, 0), dir, 6)
	await _stay_hurt(d, 18, {"crouch": 9, "lean": 14})
	await _crit_end(a, d)


# ---- the painter and the saint, shared ----

## A batch 18 caster's turn (the painter, the saint): its own spell for a plain hit or a
## miss, its critical for a crit (the charge-up has already played).
func _b18_cast(a: Fighter, d: Fighter, outcome: String) -> void:
	if outcome == "crit":
		await _ranged_crit(a, d)
		return
	if a.cls == "painter":
		var hue := a.spell_i % 5
		a.spell_i += 1
		var col: Color = a.look.PAINTS[hue]
		a.set_pose("cast", {"hue": hue})
		sfx("swing", 1.3, -4.0)
		await wait(10)
		a.set_pose("cast_up", {"hue": hue})
		if outcome == "miss":
			_dodge(d, _away(a, d))
		await _b18_blob(_whip_tip(a), _mid(d), col, 14, 12.0)
		if outcome != "miss":
			impact(a, d, false)
		await wait(14)
		a.set_pose("ready", {"hue": hue})
		await wait(4)
		return
	# the saint: a hand raised in blessing, and a ray of light from it
	var gold: Color = a.pal["glow"]
	a.set_pose("cast")
	fx.append({"type": "circle", "p": a.position, "col": gold, "life": 1.0, "age": 0.0})
	sfx("cast")
	a.glint = 0.8
	await wait(14)
	a.set_pose("cast_up", {"arm": -20})
	await wait(1)
	if outcome == "miss":
		_dodge(d, _away(a, d))
	await _b16_ray(_whip_tip(a), _mid(d), gold, 1.0)
	if outcome != "miss":
		impact(a, d, false)
	await wait(14)
	a.set_pose("ready")
	await wait(4)


# ---- the painter ----

## A blob of paint flying at e.p in e.col, trailing drops behind it along e.hd.
func _draw_b18_blob(L: CanvasItem, e: Dictionary) -> void:
	var a: float = clampf(e["life"], 0.0, 1.0)
	var p: Vector2 = e["p"]
	var c: Color = e["col"]
	var hd: Vector2 = e["hd"]
	var s: float = float(e.get("s", 1.0))
	for i in 4:
		L.draw_circle(p - hd * (i + 1) * 3.0 * s, (2.2 - i * 0.45) * s, Color(c, a * (0.8 - i * 0.15)))
	L.draw_circle(p, 3.0 * s, Color(c.darkened(0.35), a))
	L.draw_circle(p, 2.5 * s, Color(c, a))
	L.draw_circle(p + Vector2(-0.9, -0.9) * s, 0.8 * s, Color(1, 1, 1, 0.8 * a))


## Flies a blob of paint from "from" to tp over "frames" along an arc "arc" high, and
## splashes it there.
func _b18_blob(from: Vector2, tp: Vector2, col: Color, frames: int, arc: float, s := 1.0) -> void:
	var e := _custom(_draw_b18_blob, from, {"col": col, "hd": (tp - from).normalized(), "s": s})
	sfx("water", 1.4 / s, -4.0)
	for i in frames:
		var k := (i + 1.0) / frames
		var q := from.lerp(tp, k) + Vector2(0, -sin(k * PI) * arc)
		if q != Vector2(e["p"]):
			e["hd"] = (q - Vector2(e["p"])).normalized()
		e["p"] = q
		await wait(1)
	e["life"] = 0.0
	_burst(tp, int(10 * s), col, col.lightened(0.35), 110.0 * s)
	sfx("water", 1.1, -2.0)


## A great brushstroke of bands of colour (e.cols) along a curve from e.p to e.q bowed "bow"
## px up, painted as far as "g" (0 to 1). "drop" (0 to 1) whips its far end down to e.hit:
## the stroke comes off the canvas.
func _draw_b18_stroke(L: CanvasItem, e: Dictionary) -> void:
	var a: float = clampf(e["life"], 0.0, 1.0)
	var p0: Vector2 = e["p"]
	var dr: float = e["drop"]
	var q: Vector2 = Vector2(e["q"]).lerp(Vector2(e["hit"]), dr)
	var c0 := p0.lerp(q, 0.5) + Vector2(0, -float(e["bow"]) * (1.0 - dr * 0.7))
	var g: float = e["g"]
	var cols: Array = e["cols"]
	var n := 26
	for band in cols.size():
		var off := (band - (cols.size() - 1) * 0.5) * 1.7 * (1.0 + dr * 0.5)
		var pts := PackedVector2Array()
		for i in n + 1:
			var t := g * i / n
			var bp := p0.lerp(c0, t).lerp(c0.lerp(q, t), t)
			var tg := (c0 - p0).lerp(q - c0, t).normalized()
			pts.append(bp + Vector2(-tg.y, tg.x) * off)
		L.draw_polyline(pts, Color(cols[band], a), 2.0)
	var tip := p0.lerp(c0, g).lerp(c0.lerp(q, g), g)
	L.draw_circle(tip, 1.6, Color(1, 1, 1, 0.6 * a))


## Painter far critical: one long sweep of the brush paints a rainbow across the sky, from
## over her head to over the foe's; then she snaps the brush down, and the stroke comes off
## the sky and down on them in a splash of every colour.
func anim_broad_stroke(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var paints: Array = a.look.PAINTS
	a.set_pose("crit_ready", {"hue": 0})
	sfx("shine", 1.2)
	await wait(6)
	var top := GROUND - 62.0 - _tall(d) * 0.5
	var st := _custom(_draw_b18_stroke, Vector2(a.position.x + dir * 6.0, GROUND - 46.0), {"q": Vector2(d.position.x, top),
		"hit": _mid(d), "bow": 26.0, "g": 0.0, "drop": 0.0, "cols": paints})
	sfx("swing", 0.8, -2.0)
	for i in 20:
		var k := (i + 1) / 20.0
		st["g"] = k
		a.set_pose("cast_up", {"hue": int(k * 4.9), "arm": lerpf(-100.0, 10.0, k), "sword": lerpf(-110.0, 0.0, k), "lean": lerpf(-8.0, 10.0, k)})
		if i % 4 == 0:
			sfx("water", 1.6, -8.0)
		await wait(1)
	a.glint = 1.0
	await wait(12)
	a.set_pose("windup", {"hue": 4})
	await wait(4)
	a.set_pose("slash", {"hue": 4, "lean": 26})
	sfx("swing3", 0.9)
	for i in 5:
		st["drop"] = (i + 1) / 5.0
		await wait(1)
	impact(a, d, true)
	shake = 9.0
	flash = 0.3
	for c: Color in paints:
		_burst(_mid(d), 5, c, c.lightened(0.3), 160.0)
	sfx("water", 0.8, 2.0)
	st["fade"] = 4.0
	await _skid(d, dir * (6.0 if _hefty(d) else 18.0), 16, {"lean": -28})
	await wait(6)
	a.set_pose("ready")
	await _crit_end(a, d)


## A gilt picture frame round rect e.r, its sides drawn in as "sides" goes from 0 to 4;
## "cut" (0 to 2) paints the two strokes of a red X across it.
func _draw_b18_frame(L: CanvasItem, e: Dictionary) -> void:
	var a: float = clampf(e["life"], 0.0, 1.0)
	var r: Rect2 = e["r"]
	var sides: float = e["sides"]
	var corners := [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]
	var gold := Color(0.92, 0.72, 0.25, a)
	var dark := Color(0.45, 0.3, 0.08, a)
	for i in 4:
		var k := clampf(sides - i, 0.0, 1.0)
		if k <= 0.0:
			break
		var u: Vector2 = corners[i]
		var v: Vector2 = corners[(i + 1) % 4]
		L.draw_line(u, u.lerp(v, k), dark, 4.4)
		L.draw_line(u, u.lerp(v, k), gold, 2.6)
		L.draw_line(u, u.lerp(v, k), Color(1.0, 0.95, 0.65, a), 0.8)
	if sides >= 4.0:
		for c: Vector2 in corners:
			L.draw_circle(c, 2.8, dark)
			L.draw_circle(c, 2.0, gold)
	var cut: float = e["cut"]
	var red := Color(0.92, 0.2, 0.18, a)
	if cut > 0.0:
		var p1 := r.position + Vector2(4, 4)
		var p2 := r.end - Vector2(4, 4)
		L.draw_line(p1, p1.lerp(p2, clampf(cut, 0.0, 1.0)), red, 3.2)
	if cut > 1.0:
		var p3 := Vector2(r.end.x - 4, r.position.y + 4)
		var p4 := Vector2(r.position.x + 4, r.end.y - 4)
		L.draw_line(p3, p3.lerp(p4, clampf(cut - 1.0, 0.0, 1.0)), red, 3.2)


## The canvas behind a foe who has been painted: a pale rect, e.r, its weave faintly showing.
func _draw_b18_canvas(L: CanvasItem, e: Dictionary) -> void:
	var a: float = clampf(e["life"], 0.0, 1.0) * float(e["k"])
	var r: Rect2 = e["r"]
	L.draw_rect(r, Color(0.95, 0.92, 0.82, 0.8 * a))
	for y in range(int(r.position.y) + 3, int(r.end.y), 4):
		L.draw_line(Vector2(r.position.x, y), Vector2(r.end.x, y), Color(0.82, 0.77, 0.64, 0.5 * a), 1.0)


## Painter close critical: four flicks of the brush and there is a gilt frame round the foe,
## and a canvas behind them: they are a still life now. Then she paints a big red X across
## the picture, and it breaks.
func anim_still_life(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var hw := 14.0 + d.front_pad * 0.8 + (8.0 if _hefty(d) else 0.0)
	var ht := 44.0 + _tall(d)
	var r := Rect2(d.position.x - hw, GROUND - ht, hw * 2.0, ht + 2.0)
	var canvas := _custom_back(_draw_b18_canvas, r.position, {"r": r, "k": 0.0})
	var frame := _custom(_draw_b18_frame, r.position, {"r": r, "sides": 0.0, "cut": 0.0})
	for s in 4:
		a.set_pose("cast" if s % 2 == 0 else "cast_up", {"hue": 2})
		sfx("swing", 1.4, -4.0)
		for i in 5:
			frame["sides"] = s + (i + 1) / 5.0
			canvas["k"] = frame["sides"] / 4.0
			await wait(1)
	sfx("shine", 1.0)
	a.glint = 1.0
	d.reacting = true
	d.flash = 0.8
	for i in 16:
		d.set_pose("hurt", {"lean": -6, "crouch": 1})
		await wait(1)
	a.set_pose("windup", {"hue": 0})
	await wait(3)
	a.set_pose("slash", {"hue": 0, "lean": 22})
	sfx("swing", 1.1)
	for i in 4:
		frame["cut"] = (i + 1) / 4.0
		await wait(1)
	_light_hit(a, d)
	a.set_pose("cast_up", {"hue": 0, "arm": -70, "sword": -100})
	await wait(5)
	a.set_pose("slash", {"hue": 0, "lean": 24})
	sfx("swing3", 1.0)
	for i in 4:
		frame["cut"] = 1.0 + (i + 1) / 4.0
		await wait(1)
	impact(a, d, true)
	shake = 9.0
	flash = 0.4
	_burst(r.get_center(), 14, Color(0.92, 0.72, 0.25), Color(0.92, 0.2, 0.18), 170.0)
	frame["fade"] = 4.0
	canvas["fade"] = 4.0
	await _skid(d, dir * (6.0 if _hefty(d) else 16.0), 16, {"lean": -28, "crouch": 4})
	await wait(4)
	a.set_pose("ready")
	await _crit_end(a, d)


# ---- the warden ----

## Warden far critical: the chain whirls over his head and flies out low, and the cuff on
## its end snaps shut round the foe's ankle. He hauls, and their feet go out from under them;
## then the chain comes down on them where they lie.
func anim_shackled(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	for i in 12:
		a.set_pose("crit_ready", {"lash": 1.0, "wang": -90.0 + (i + 1) * 40.0, "wlen": 18.0})
		if i % 6 == 0:
			sfx("whoosh", 1.0)
		await wait(1)
	var ankle := Vector2(d.position.x - dir * (3.0 + d.front_pad * 0.4), GROUND - 3.0)
	a.set_pose("slash", {"lash": 1.0, "aim": _fig_pt(a, ankle)})
	sfx("swing", 1.1)
	await wait(3)
	sfx("click", 0.8, 2.0)
	_light_hit(a, d)
	_sparks(ankle, dir, 5)
	d.reacting = true
	await wait(5)
	var big := _hefty(d)
	var x0 := d.position.x
	var x1 := clampf(x0 - dir * (6.0 if big else 14.0), 20.0, W - 20.0)
	for i in 10:
		var k := (i + 1) / 10.0
		d.position.x = lerpf(x0, x1, k)
		ankle.x = d.position.x - dir * (3.0 + d.front_pad * 0.4)
		a.set_pose("ready", {"lean": -20, "stance": 10, "arm": 150, "sword": 170, "lash": 1.0, "aim": _fig_pt(a, ankle)})
		if big:
			d.set_pose("hurt", {"lean": 16, "crouch": 3})
		else:
			d.set_pose("hurt", {"rot": -80.0 * k, "lean": -20, "crouch": 2})
			d.position.y = GROUND - sin(k * PI) * 6.0
		if i % 3 == 0:
			_dust(d.position)
		await wait(1)
	d.position.y = GROUND
	if not big:
		shake = 4.0
		sfx("thud", 0.9)
	a.glint = 1.0
	a.set_pose("windup", {"lash": 1.0, "wang": -110.0, "wlen": 30.0})
	await wait(5)
	var lie := Vector2(d.position.x, GROUND - (14.0 if big else 6.0) - _tall(d) * 0.5)
	a.set_pose("slash", {"lash": 1.0, "aim": _fig_pt(a, lie), "crack": true, "lean": 26})
	sfx("swing3", 0.8)
	impact(a, d, true)
	shake = 10.0
	_sparks(lie, dir, 10)
	_dust(d.position)
	if big:
		await _stay_hurt(d, 18, {"crouch": 8, "lean": 12})
	else:
		await _stay_hurt(d, 18, {"rot": -80.0, "lean": -20, "crouch": 2})
	await _crit_end(a, d)


## A big iron padlock at e.p; its shackle drops shut as "shut" goes from 0 to 1.
func _draw_b18_padlock(L: CanvasItem, e: Dictionary) -> void:
	var a: float = clampf(e["life"], 0.0, 1.0)
	var p: Vector2 = e["p"]
	var sh: float = e["shut"]
	var iron := Color(0.42, 0.44, 0.48, a)
	var hi := Color(0.75, 0.78, 0.82, a)
	var lift := (1.0 - sh) * 4.0
	L.draw_arc(p + Vector2(0, -3.0 - lift), 3.0, PI, TAU, 10, Color(0.08, 0.08, 0.1, a), 2.6)
	L.draw_arc(p + Vector2(0, -3.0 - lift), 3.0, PI, TAU, 10, hi, 1.4)
	L.draw_rect(Rect2(p + Vector2(-4.6, -3.4), Vector2(9.2, 7.6)), Color(0.08, 0.08, 0.1, a))
	L.draw_rect(Rect2(p + Vector2(-4.0, -2.8), Vector2(8.0, 6.4)), iron)
	L.draw_line(p + Vector2(-3.6, -2.2), p + Vector2(3.6, -2.2), hi, 0.8)
	L.draw_circle(p + Vector2(0, 0.0), 0.9, Color(0.05, 0.05, 0.06, a))
	L.draw_line(p + Vector2(0, 0.4), p + Vector2(0, 2.2), Color(0.05, 0.05, 0.06, a), 0.9)


## Warden close critical: he lashes the chain round and round the foe, snaps a great padlock
## shut on it, and with them trussed up he heaves on the chain and slams them into the ground.
func anim_lockdown(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _b8_step_in(a, d, 30.0, 10, "run")
	a.set_pose("windup", {"lash": 1.0, "wang": -120.0, "wlen": 24.0})
	await wait(4)
	sfx("swing", 1.0)
	a.set_pose("slash", {"wrap": _wrap_pt(a, d)})
	_light_hit(a, d)
	d.reacting = true
	for i in 8:
		a.set_pose("ready", {"wrap": _wrap_pt(a, d), "lean": -6 - i, "arm": 90, "sword": 120})
		d.set_pose("hurt", {"lean": 4, "crouch": 1, "arm": 80, "sword": 100})
		if i % 3 == 0:
			sfx("click", 1.4, -6.0)
		await wait(1)
	var lock := _custom(_draw_b18_padlock, _mid(d) + Vector2(-dir * 4.0, 0), {"shut": 0.0})
	for i in 4:
		lock["shut"] = (i + 1) / 4.0
		await wait(1)
	sfx("click", 0.7, 4.0)
	a.glint = 1.0
	_sparks(lock["p"], dir, 4)
	for i in 12:
		d.set_pose("hurt", {"lean": 4, "crouch": 1, "arm": 80, "sword": 100})
		await wait(1)
	var big := _hefty(d)
	var y0 := d.position.y
	a.set_pose("crit_ready", {"wrap": _wrap_pt(a, d), "lean": -14})
	sfx("swing3", 0.7)
	for i in 8:
		var k := (i + 1) / 8.0
		if not big:
			d.position.y = y0 - sin(k * PI * 0.5) * 22.0
		lock["p"] = _mid(d) + Vector2(-dir * 4.0, 0)
		a.set_pose("crit_ready", {"wrap": _wrap_pt(a, d), "lean": -14})
		d.set_pose("hurt", {"lean": -10, "crouch": 0, "arm": 80, "sword": 100})
		await wait(1)
	for i in 4:
		var k := (i + 1) / 4.0
		if not big:
			d.position.y = lerpf(y0 - 22.0, y0, k * k)
		lock["p"] = _mid(d) + Vector2(-dir * 4.0, 0)
		a.set_pose("slash", {"wrap": _wrap_pt(a, d), "lean": 30})
		await wait(1)
	d.position.y = y0
	impact(a, d, true)
	shake = 11.0
	sfx("thud", 0.7, 3.0)
	_dust(d.position)
	_burst(lock["p"], 10, Color(0.75, 0.78, 0.82), Color.WHITE, 140.0)
	lock["fade"] = 4.0
	await _stay_hurt(d, 16, {"crouch": 9, "lean": 10})
	a.set_pose("ready", {"lash": 0.6})
	await _crit_end(a, d)


# ---- the saint ----

## A column of light from the top of the screen down onto e.p, "w" wide, with a bright core.
func _draw_b18_pillar(L: CanvasItem, e: Dictionary) -> void:
	var a: float = clampf(e["life"], 0.0, 1.0)
	var p: Vector2 = e["p"]
	var w: float = e["w"]
	if w <= 0.1:
		return
	L.draw_rect(Rect2(p.x - w * 0.5 - 3.0, 0.0, w + 6.0, p.y), Color(1.0, 0.9, 0.5, 0.18 * a))
	L.draw_rect(Rect2(p.x - w * 0.5, 0.0, w, p.y), Color(1.0, 0.92, 0.6, 0.45 * a))
	L.draw_rect(Rect2(p.x - w * 0.18, 0.0, w * 0.36, p.y), Color(1.0, 1.0, 0.92, 0.85 * a))
	L.draw_arc(p, w * 0.7, PI, TAU, 16, Color(1.0, 0.95, 0.7, 0.7 * a), 1.2)


## Saint far critical: she kneels and prays, and the sky opens over the foe: a thin thread
## of light, then a column of it bearing down on them, and at the amen it blazes.
func anim_heavens_light(a: Fighter, d: Fighter) -> void:
	var col: Color = a.pal["glow"]
	a.set_pose("crit_ready", {"pray": true, "crouch": 6, "lean": 8, "stance": 3, "lit": 1.0})
	sfx("song", 0.8, -2.0)
	var col_ := _custom(_draw_b18_pillar, Vector2(d.position.x, GROUND), {"w": 0.0})
	var wide := 16.0 + d.front_pad * 0.6
	for i in 12:
		col_["w"] = 1.5 + (i % 3) * 0.3
		await wait(1)
	sfx("shine", 0.8)
	for i in 8:
		col_["w"] = lerpf(2.0, wide, (i + 1) / 8.0)
		await wait(1)
	_light_hit(a, d)
	d.reacting = true
	for i in 14:
		d.set_pose("hurt", {"crouch": 4, "lean": 4})
		if i % 2 == 0:
			fx.append({"type": "spark", "p": Vector2(d.position.x + rng.randf_range(-wide * 0.4, wide * 0.4), GROUND - rng.randf_range(0, 40)),
				"v": Vector2(0, -rng.randf_range(30, 70)), "col": col, "life": 0.7, "age": 0.0})
		await wait(1)
	a.glint = 1.0
	col_["w"] = wide * 1.6
	impact(a, d, true)
	flash = 0.6
	shake = 9.0
	sfx("miracle", 0.9)
	_burst(_mid(d), 18, col, Color.WHITE, 160.0)
	await _stay_hurt(d, 10, {"crouch": 9, "lean": 6})
	col_["fade"] = 3.0
	await _stay_hurt(d, 8, {"crouch": 9, "lean": 6})
	a.set_pose("ready")
	await _crit_end(a, d)


## The saint's halo flying free at e.p: a spinning ring of gold light, "r" across.
func _draw_b18_halo(L: CanvasItem, e: Dictionary) -> void:
	var a: float = clampf(e["life"], 0.0, 1.0)
	var p: Vector2 = e["p"]
	var r: float = e["r"]
	var sq: float = 0.45 + 0.55 * absf(cos(float(e["age"]) * 9.0))
	var pts := PackedVector2Array()
	for i in 21:
		var t := TAU * i / 20.0
		pts.append(p + Vector2(cos(t) * r * sq, sin(t) * r))
	L.draw_polyline(pts, Color(1.0, 0.85, 0.35, 0.45 * a), 4.0)
	L.draw_polyline(pts, Color(1.0, 0.97, 0.75, a), 1.4)


## Saint close critical: she lifts the halo from behind her head, and it grows in her hand;
## she sends it spinning at the foe, it cuts through them, and it comes home to her.
func anim_halo_ring(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	a.set_pose("crit_ready", {"nohalo": true, "arm": -100, "arm2": 140})
	var halo := _custom(_draw_b18_halo, _whip_tip(a), {"r": 6.0})
	sfx("shine", 1.2)
	for i in 10:
		halo["r"] = 6.0 + (i + 1) * 0.5
		halo["p"] = _whip_tip(a)
		await wait(1)
	a.set_pose("slash", {"nohalo": true, "arm": 10, "arm2": 140, "lean": 16})
	sfx("whoosh", 1.2)
	var from := _whip_tip(a)
	var hitp := _mid(d)
	var past := Vector2(_far_side(d, dir, 26.0 + d.front_pad), hitp.y - 6.0)
	var n := clampi(int(absf(hitp.x - from.x) / 7.0), 6, 18)
	for i in n:
		halo["p"] = from.lerp(hitp, (i + 1.0) / n)
		await wait(1)
	impact(a, d, true)
	shake = 8.0
	flash = 0.4
	_burst(hitp, 16, Color(1.0, 0.9, 0.5), Color.WHITE, 150.0)
	sfx("miracle", 1.2)
	for i in 6:
		halo["p"] = hitp.lerp(past, (i + 1) / 6.0)
		await wait(1)
	d.reacting = true
	d.set_pose("hurt", {"lean": -28, "crouch": 4})
	var home := a.position + Vector2(0, -48)
	var m := clampi(int(absf(past.x - home.x) / 8.0), 6, 18)
	for i in m:
		var k := (i + 1.0) / m
		halo["p"] = past.lerp(home, k) + Vector2(0, -sin(k * PI) * 16.0)
		halo["r"] = lerpf(11.0, 5.0, k)
		d.set_pose("hurt", {"lean": -28, "crouch": 4})
		await wait(1)
	halo["life"] = 0.0
	a.set_pose("ready")
	a.glint = 1.0
	sfx("shine", 1.6, -4.0)
	await wait(6)
	await _crit_end(a, d)


# ---- the fisherman ----

## Fisherman far critical: a long cast, and the hook takes the foe by the collar; he sets it
## with a jerk and heaves the rod up over his shoulder, and lands them behind him like a big
## catch. Someone too big to land is dragged in until the hook tears out.
func anim_reel_in(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("windup", {"lash": 0.3})
	await wait(8)
	var collar := _mid(d) + Vector2(-dir * 3.0, -6.0)
	for i in 4:
		a.set_pose("slash", {"lash": 1.0, "aim": _fig_pt(a, collar), "lean": 18})
		await wait(1)
	sfx("whoosh", 1.4)
	_light_hit(a, d)
	d.reacting = true
	d.set_pose("hurt", {"lean": 16})
	await wait(5)
	a.set_pose("slash_up", {"lash": 1.0, "aim": _fig_pt(a, collar), "lean": -16, "arm": -30, "sword": -50})
	sfx("click", 1.2)
	a.glint = 1.0
	await wait(5)
	if _hefty(d):
		var x0 := d.position.x
		var x1 := clampf(x0 - dir * 14.0, 20.0, W - 20.0)
		for i in 14:
			d.position.x = lerpf(x0, x1, (i + 1) / 14.0)
			collar = _mid(d) + Vector2(-dir * 3.0, -6.0)
			a.set_pose("slash_up", {"lash": 1.0, "aim": _fig_pt(a, collar), "lean": -24, "arm": -40, "sword": -70, "stance": 10})
			d.set_pose("hurt", {"lean": 20, "crouch": 2})
			if i % 3 == 0:
				_dust(d.position)
				_dust(a.position)
			await wait(1)
		impact(a, d, true)
		shake = 9.0
		_burst(collar, 14, Color(0.9, 0.9, 0.95), Color(1.0, 0.4, 0.3), 150.0)
		a.set_pose("ready", {"lean": -16})
		await _stay_hurt(d, 18, {"lean": -24, "crouch": 6})
		await _crit_end(a, d)
		return
	var p0 := d.position
	var p1 := Vector2(clampf(a.position.x - dir * 30.0, 18.0, W - 18.0), GROUND)
	sfx("swing3", 0.8)
	var n := 22
	for i in n:
		var k := (i + 1.0) / n
		d.position = Vector2(lerpf(p0.x, p1.x, k), GROUND - sin(k * PI) * 64.0)
		d.set_pose("hurt", {"rot": -300.0 * k * dir * a.facing, "lean": -10})
		collar = _mid(d)
		var ang := lerpf(-40.0, -150.0, k)
		a.set_pose("slash_up", {"lash": 1.0, "aim": _fig_pt(a, collar), "arm": ang, "sword": ang - 10.0, "lean": lerpf(-10.0, -24.0, k)})
		await wait(1)
	d.position = p1
	impact(a, d, true)
	shake = 10.0
	sfx("thud", 0.8, 3.0)
	_dust(d.position)
	_splash(d.position + Vector2(0, -4), 10, -dir)
	d.set_pose("hurt", {"lean": -36, "crouch": 8})
	await _stay_hurt(d, 10, {"lean": -36, "crouch": 8})
	a.facing = -dir
	a.set_pose("ready")
	await _stay_hurt(d, 8, {"lean": -36, "crouch": 8})
	await _crit_end(a, d)


## Fisherman close critical: he pulls a great silver fish out of his creel and slaps the foe
## across the face with it, and then brings it down over their head with both hands' worth.
func anim_fish_slap(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _b8_step_in(a, d, 26.0, 10, "run")
	a.set_pose("ready", {"fish": true, "arm2": 170, "lean": -6})
	sfx("water", 1.3)
	await wait(8)
	a.set_pose("slash", {"fish": true, "arm2": 6, "lean": 22, "arm": 80, "sword": 100})
	sfx("thud", 1.5)
	_light_hit(a, d)
	_splash(_mid(d) + Vector2(0, -10), 6, dir)
	d.reacting = true
	for i in 8:
		d.set_pose("hurt", {"lean": -16, "nod": -24})
		await wait(1)
	a.set_pose("windup", {"fish": true, "arm2": -110, "lean": -12, "arm": 70, "sword": 100})
	a.glint = 1.0
	await wait(8)
	a.set_pose("slash", {"fish": true, "arm2": 40, "lean": 30, "crouch": 6, "arm": 80, "sword": 100})
	sfx("thud", 0.9, 2.0)
	impact(a, d, true)
	shake = 9.0
	_splash(_mid(d) + Vector2(0, -12), 14, dir)
	_burst(_mid(d) + Vector2(0, -8), 8, Color(0.75, 0.85, 1.0), Color.WHITE, 120.0)
	await _stay_hurt(d, 18, {"crouch": 9, "lean": 8})
	a.set_pose("ready")
	await _crit_end(a, d)


# ---- the gnoll ----

## Gnoll far critical: it drops onto all fours and runs the foe down in long loping bounds,
## springs on them jaws first, and chops into them with the axe while its teeth hold.
func anim_run_down(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready")
	sfx("roar", 1.5, -2.0)
	await wait(8)
	var stop := clampf(d.position.x - dir * (_reach(a, d) - 6.0), 20.0, W - 20.0)
	var spring_at := stop - dir * 26.0
	var k := 0
	a.trail = true
	while dir * (spring_at - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, spring_at, 6.0)
		var ph := k * 0.5
		a.position.y = GROUND - absf(sin(ph)) * 4.0
		a.set_pose("crit_dash", {"lean": 64, "crouch": 6, "arm": 95 + sin(ph) * 25.0, "arm2": 95 - sin(ph) * 25.0, "sword": 170, "stance": 6 + sin(ph) * 5.0})
		if k % 4 == 0:
			_dust(a.position)
		k += 1
		await wait(1)
	var xs := a.position.x
	for i in 10:
		var f := (i + 1) / 10.0
		a.position = Vector2(lerpf(xs, stop, f), GROUND - sin(f * PI) * 16.0)
		a.set_pose("thrust", {"maw": 1.0, "lean": 40, "arm": -40, "sword": -90})
		await wait(1)
	a.position.y = GROUND
	a.trail = false
	a.set_pose("thrust", {"maw": 0.0, "lean": 40, "arm": -60, "sword": -110})
	_bite_fx(d)
	_light_hit(a, d)
	d.reacting = true
	d.set_pose("hurt", {"lean": -20})
	await wait(6)
	a.set_pose("slash", {"maw": 0.2, "echo": 2, "lean": 36})
	_arc(a, -110, 70, 26, Color(1.0, 0.9, 0.6))
	sfx("swing3", 1.0)
	impact(a, d, true)
	shake = 9.0
	_sparks(_mid(d), dir, 8)
	await _skid(d, dir * (6.0 if _hefty(d) else 16.0), 16, {"lean": -28, "crouch": 4})
	await wait(4)
	await _crit_end(a, d)


## Gnoll close critical: it throws its head back and cackles, and still laughing it hacks at
## the foe, once, twice, and then sinks its teeth in.
func anim_cackle(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _b8_step_in(a, d, 30.0, 8, "run")
	_callout("HYA HA HA HA!", a.position + Vector2(0, -60), Color(1.0, 0.85, 0.4))
	var cap: Dictionary = fx.back()
	cap["hold"] = true
	sfx("roar", 1.8, -4.0)
	for i in 12:
		a.set_pose("crit_ready", {"crouch": 1 + (i % 4) * 0.8, "maw": 1.0 if i % 4 < 2 else 0.6})
		await wait(1)
	for s in 2:
		a.set_pose("windup" if s == 0 else "lowwind", {"maw": 1.0})
		await wait(4)
		a.set_pose("slash" if s == 0 else "slash_up", {"maw": 1.0, "echo": 2})
		_arc(a, -110 if s == 0 else 80, 70 if s == 0 else -90, 24, Color(1.0, 0.9, 0.6))
		sfx("swing", 1.2)
		_light_hit(a, d)
		d.reacting = true
		d.set_pose("hurt", {"lean": -14 - s * 8})
		await wait(5)
	a.set_pose("thrust", {"maw": 1.2, "lean": 44, "arm": 90, "sword": 150})
	await wait(3)
	a.set_pose("thrust", {"maw": 0.0, "lean": 46, "arm": 90, "sword": 150})
	_bite_fx(d)
	impact(a, d, true)
	shake = 9.0
	_burst(_mid(d), 10, Color(0.9, 0.2, 0.2), Color(1.0, 0.85, 0.4), 120.0)
	cap["hold"] = false
	await _stay_hurt(d, 16, {"crouch": 8, "lean": -16})
	a.set_pose("ready", {"maw": 1.0})
	await _crit_end(a, d)


# ---- the stegosaur ----

## Turns a (a stegosaur) round to put its tail to the foe, or back to face them: a lurch
## of the body over three frames.
func _b18_turn(a: Fighter, to: int, pose: String, extra: Dictionary = {}) -> void:
	for i in 3:
		a.set_pose(pose, extra)
		a.position.x += -to * 1.0
		if i == 1:
			a.facing = to
		await wait(1)


## The side the foe is on from a (1 right, -1 left), whichever way a is facing.
func _b18_toward(a: Fighter, d: Fighter) -> int:
	return 1 if d.position.x > a.position.x else -1


## The stegosaur's (and ankylosaur's) blow: it swings round to put its rump to the foe (unless
## its last blow left it so) and strikes with the tail, then holds there. Like a sword's
## strikes they alternate: the tail raised and brought down on the foe, then from there swept
## low and up again, then (already raised) quickly down, and so on.
func _b18_tail_swipe(a: Fighter, d: Fighter, outcome: String) -> void:
	var dir := _b18_toward(a, d)
	var rising := a.stance == "low"
	if a.facing == dir:
		rising = false  # turning round, it raises the tail as it goes: it strikes from above
		await _b18_turn(a, -dir, "windup")
	elif rising:
		a.set_pose("lowwind", {"swing": 0.75, "dip": 0.5})  # the tail drawn back low and level
		await wait(3)
	else:
		a.set_pose("windup")
		await wait(3)
	if outcome == "miss":
		_dodge(d, _away(a, d))
	# the tail already up (after a rising sweep) comes down sooner
	await wait(5 if rising else {"neutral": 6, "dodged": 5, "high": 3}.get(a.stance, 6))
	# the swing's arc goes on the foe's side: _arc() would put it in front of the head
	var arc := {"type": "arc", "c": a.position + Vector2(dir * 9, -20), "facing": dir, "r": 34.0,
		"col": Color(1.0, 0.95, 0.8), "life": 1.0, "age": 0.0}
	if rising:
		a.set_pose("slash_up", {"swing": -0.9})  # flung up through the foe, and left raised
		arc.merge({"from": 80.0, "to": -110.0})
	else:
		a.set_pose("slash")
		arc.merge({"from": -110.0, "to": 70.0})
	fx.append(arc)
	sfx("swing", 0.9 if rising else 0.8)
	if outcome != "miss":
		impact(a, d, false)
		_sparks(_whip_tip(a), dir, 5)
	a.stance = "high" if rising else "low"
	await wait(12)


## Stegosaur far critical: the plates flush red and it charges, and as it reaches the foe it
## plants its forefeet and swings its whole back end round: the thagomizer comes down on them
## and throws them.
func anim_thagomizer(a: Fighter, d: Fighter) -> void:
	var dir := _b18_toward(a, d)
	if a.facing != dir:
		await _b18_turn(a, dir, "ready")
	await _crit_charge(a)
	for i in 10:
		a.set_pose("crit_ready", {"flush": (i + 1) / 10.0})
		await wait(1)
	sfx("roar", 0.6)
	shake = 3.0
	await wait(6)
	var stop := clampf(d.position.x - dir * (_reach(a, d) - 4.0), 20.0, W - 20.0)
	a.trail = true
	var k := 0
	while dir * (stop - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, stop, 6.0)
		a.set_pose("charge", {"flush": 1.0})
		if k % 3 == 0:
			_dust(a.position + Vector2(-dir * 14, 0))
			sfx("thud", 0.7, -6.0)
			shake = maxf(shake, 2.5)
		k += 1
		await wait(1)
	a.trail = false
	_furrow(a.position + Vector2(dir * 10, 0), dir, 6)
	await _b18_turn(a, -dir, "windup", {"flush": 1.0})
	a.glint = 1.0
	await wait(6)
	a.set_pose("slash", {"flush": 1.0, "swing": 1.0})
	sfx("swing3", 0.7)
	_arc(a, -160, 30, 38, Color(1.0, 0.8, 0.6))
	impact(a, d, true)
	shake = 11.0
	_sparks(_whip_tip(a), dir, 10)
	_burst(_mid(d), 12, Color(1.0, 0.95, 0.8), Color(1.0, 0.45, 0.3), 150.0)
	if _hefty(d):
		await _skid(d, dir * 10.0, 16, {"lean": -28, "crouch": 4})
	else:
		var x0 := d.position.x
		var x1 := clampf(x0 + dir * 30.0, 20.0, W - 20.0)
		for i in 18:
			var f := (i + 1) / 18.0
			d.reacting = true
			d.position = Vector2(lerpf(x0, x1, f), GROUND - sin(f * PI) * 26.0)
			d.set_pose("hurt", {"lean": -30, "rot": -160.0 * f})
			await wait(1)
		d.position.y = GROUND
		_dust(d.position)
		shake = 5.0
	a.set_pose("slash", {"flush": 0.6, "swing": 1.0})
	await wait(6)
	await _crit_end(a, d)


## Stegosaur close critical: the blood rushes into its plates in two great flushes, like the
## triceratops's frill; it rears and stamps, and the ground throws the foe off balance; then it
## spins and sweeps the spiked tail through them.
func anim_plate_flare(a: Fighter, d: Fighter) -> void:
	var dir := _b18_toward(a, d)
	if a.facing != dir:
		await _b18_turn(a, dir, "ready")
	await _crit_charge(a)
	var stop := clampf(d.position.x - dir * (_reach(a, d) - 2.0), 20.0, W - 20.0)
	if absf(stop - a.position.x) > 2.0:
		await _run_to(a, stop, 5.0)
	for k in 2:
		for i in 7:
			var f := (i + 1) / 7.0
			a.set_pose("crit_ready", {"flush": sin(f * PI) * 0.5 + k * 0.5})
			await wait(1)
		sfx("thud", 0.8, -3.0)
	a.set_pose("crit_ready", {"flush": 1.0, "rise": 0.45})
	await wait(8)
	a.set_pose("ready", {"flush": 1.0, "rise": 0.0, "sink": 3.0})
	shake = 7.0
	sfx("thud", 0.6, 3.0)
	_dust(a.position + Vector2(dir * 14, 0))
	_furrow(a.position + Vector2(dir * 16, 0), dir, 8)
	_light_hit(a, d)
	d.reacting = true
	d.set_pose("hurt", {"lean": 14, "crouch": 3})
	if not _hefty(d):
		await _toss_up(d, 8.0, 8)
	else:
		await wait(8)
	await _b18_turn(a, -dir, "windup", {"flush": 1.0})
	await wait(4)
	a.set_pose("slash", {"flush": 1.0, "swing": 1.0})
	sfx("swing3", 0.7)
	_arc(a, -150, 30, 36, Color(1.0, 0.8, 0.6))
	impact(a, d, true)
	shake = 10.0
	_sparks(_whip_tip(a), dir, 10)
	await _skid(d, dir * (8.0 if _hefty(d) else 20.0), 16, {"lean": -30, "crouch": 5})
	a.set_pose("slash", {"flush": 0.5, "swing": 1.0})
	await wait(4)
	await _crit_end(a, d)


# ---- batch 19 ----

## A lasher's blow at range (the imposter's tentacle, the giant frog's tongue): it pays out
## right across the field to the foe, strikes, and is drawn back in. The whips' _long_reach,
## without the crack's caption.
func _b19_long_lash(a: Fighter, d: Fighter, outcome: String) -> void:
	var rising := a.stance == "low"
	var aim := _aim_pt(a, d)
	a.glint = 0.8
	a.set_pose("lowwind" if rising else "windup")
	await wait(10)
	var pn := "slash_up" if rising else "slash"
	sfx("whoosh", 1.4 if a.cls == "giantfrog" else 0.9)
	for i in 9:
		var f := float(i + 1) / 9.0
		a.set_pose(pn, {"aim": aim, "lash": f * f * (3.0 - 2.0 * f)})
		if outcome == "miss" and i == 5:
			_dodge(d, _away(a, d))
		await wait(1)
	a.set_pose(pn, {"aim": aim, "lash": 1.0, "crack": true})
	await wait(1)
	_sparks(_whip_tip(a), a.facing, 4)
	if outcome != "miss":
		impact(a, d, outcome == "crit")
	await wait(4)
	for i in 7:
		a.set_pose(pn, {"aim": aim, "lash": 1.0 - float(i + 1) / 7.0 * 0.9})
		await wait(1)
	a.set_pose("ready")
	a.stance = "high" if rising else "low"
	await wait(8)


# ---- the imposter ----

const B19_TENT := Color(0.6, 0.38, 0.66)
const B19_TENT_DARK := Color(0.42, 0.25, 0.5)

## Tentacles coming up out of the ground round e.p, "w" to each side and "h" tall, grown as far
## as "k" (0 to 1); "grip" (0 to 1) curls their tips in over the middle. Only every other one
## ("side" 0 or 1), so that one set can stand behind the foe and the other in front.
func _draw_b19_tendrils(L: CanvasItem, e: Dictionary) -> void:
	var a: float = clampf(e["life"], 0.0, 1.0)
	var p: Vector2 = e["p"]
	var k: float = e["k"]
	var w: float = e["w"]
	var hh: float = e["h"]
	var grip: float = e["grip"]
	var g: float = e["age"]
	var side: int = e["side"]
	if k <= 0.01:
		return
	if side == 0:
		var pts := PackedVector2Array()
		for i in 16:
			var t := TAU * i / 16.0
			pts.append(p + Vector2(cos(t) * (w + 6.0), sin(t) * 3.0))
		L.draw_colored_polygon(pts, Color(0.12, 0.07, 0.12, 0.6 * a * minf(1.0, k * 3.0)))
	for i in 6:
		if i % 2 != side:
			continue
		var x0 := p.x + lerpf(-w, w, i / 5.0)
		var inward := signf(p.x - x0)
		var top := hh * k * (0.75 + 0.25 * sin(i * 2.3))
		var pts: Array = []
		for j in 9:
			var u := j / 8.0
			var curl := inward * grip * u * u * w * 1.1
			var wr := sin(g * 7.0 + i * 1.7 - u * 5.0) * 2.0 * u * (1.0 - grip * 0.6)
			pts.append(Vector2(x0 + curl + wr, p.y + 2.0 - top * u + grip * u * u * u * top * 0.25))
		for j in 8:
			L.draw_line(pts[j], pts[j + 1], Color(0.12, 0.06, 0.14, a), lerpf(4.4, 1.4, j / 7.0) + 1.6)
		for j in 8:
			L.draw_line(pts[j], pts[j + 1], Color(B19_TENT if side == 1 else B19_TENT_DARK, a), lerpf(4.4, 1.4, j / 7.0))
		for j in range(1, 7):
			L.draw_circle(Vector2(pts[j]) + Vector2(inward * 1.0, 0), 0.6, Color(0.9, 0.72, 0.86, a))


## A pair of _draw_b19_tendrils, behind and in front, sharing their settings (set both).
func _b19_tendrils(at: Vector2, w: float, hh: float) -> Array:
	var bk := _custom_back(_draw_b19_tendrils, at, {"k": 0.0, "w": w, "h": hh, "grip": 0.0, "side": 0})
	var fr := _custom(_draw_b19_tendrils, at, {"k": 0.0, "w": w, "h": hh, "grip": 0.0, "side": 1})
	return [bk, fr]


## Imposter far critical: its tentacles splay out, and it pours itself down into the ground
## where it stands. The ground heaves under the foe, and tentacles come up all round them,
## close over them and crush; then it rises out of the earth again at their side.
func anim_from_below(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	sfx("dark", 0.8)
	for i in 14:
		a.set_pose("crit_ready", {"spread": 1.0})
		_sink(a, (i + 1) / 14.0 * 64.0)
		if i % 3 == 0:
			_dirt_bits(Vector2(a.position.x, GROUND), 3, 80.0)
		await wait(1)
	var ts := _b19_tendrils(Vector2(d.position.x, GROUND), 13.0 + d.front_pad * 0.6, 36.0 + _tall(d))
	sfx("dark", 1.2, 2.0)
	_dirt_bits(Vector2(d.position.x, GROUND), 10, 130.0)
	shake = 4.0
	for i in 10:
		for t: Dictionary in ts:
			t["k"] = (i + 1) / 10.0
		await wait(1)
	_light_hit(a, d)
	d.reacting = true
	a.glint = 1.0
	for i in 16:
		for t: Dictionary in ts:
			t["grip"] = minf(1.0, (i + 1) / 10.0)
		d.set_pose("hurt", {"crouch": 2 + i * 0.3, "lean": 6})
		await wait(1)
	impact(a, d, true)
	shake = 9.0
	flash = 0.3
	sfx("dark", 0.6, 4.0)
	_burst(_mid(d), 14, B19_TENT, Color(0.95, 0.75, 1.0), 140.0)
	for t: Dictionary in ts:
		t["fade"] = 3.0
	a.position.x = clampf(d.position.x - dir * (_reach(a, d) - 4.0), 16.0, W - 16.0)
	a.facing = 1 if d.position.x > a.position.x else -1
	_dirt_bits(Vector2(a.position.x, GROUND), 8, 110.0)
	for i in 12:
		a.set_pose("ready", {"spread": 1.0 - (i + 1) / 12.0})
		_sink(a, 64.0 * (1.0 - (i + 1) / 12.0))
		d.set_pose("hurt", {"crouch": 7, "lean": 10})
		await wait(1)
	_sink(a, 0.0)
	await _crit_end(a, d)


## Imposter close critical: it steps up close and lifts its mask away. What is under it looks
## at the foe; the long tentacle whips round them, lifts them, and slams them down.
func anim_unmasked(a: Fighter, d: Fighter) -> void:
	await _crit_charge(a)
	await _b8_step_in(a, d, 26.0, 10, "run")
	sfx("dark", 1.4)
	for i in 10:
		a.set_pose("crit_ready", {"unmask": (i + 1) / 10.0, "spread": (i + 1) / 10.0 * 0.7})
		await wait(1)
	a.glint = 1.0
	flash = 0.15
	for i in 16:
		a.set_pose("crit_ready", {"unmask": 1.0, "spread": 0.7 + sin(i * 0.5) * 0.1})
		await wait(1)
	sfx("whoosh", 0.8)
	a.set_pose("slash", {"unmask": 1.0, "spread": 0.8, "wrap": _wrap_pt(a, d)})
	_light_hit(a, d)
	d.reacting = true
	var big := _hefty(d)
	var y0 := d.position.y
	for i in 10:
		var k := (i + 1) / 10.0
		if not big:
			d.position.y = y0 - sin(k * PI * 0.5) * 16.0
		a.set_pose("crit_ready", {"unmask": 1.0, "spread": 0.9, "wrap": _wrap_pt(a, d), "lean": -8})
		d.set_pose("hurt", {"lean": -12, "arm": 80})
		await wait(1)
	for i in 4:
		if not big:
			d.position.y = lerpf(y0 - 16.0, y0, ((i + 1) / 4.0) * ((i + 1) / 4.0))
		a.set_pose("slash", {"unmask": 1.0, "spread": 1.0, "wrap": _wrap_pt(a, d), "lean": 26})
		await wait(1)
	d.position.y = y0
	impact(a, d, true)
	shake = 10.0
	sfx("thud", 0.8, 3.0)
	_dust(d.position)
	_burst(_mid(d), 12, B19_TENT, Color(0.95, 0.75, 1.0), 130.0)
	for i in 6:
		a.set_pose("ready", {"unmask": 1.0 - (i + 1) / 6.0, "spread": 1.0 - (i + 1) / 6.0})
		d.set_pose("hurt", {"crouch": 9, "lean": 10})
		await wait(1)
	await _stay_hurt(d, 10, {"crouch": 9, "lean": 10})
	await _crit_end(a, d)


## The colours a shape takes when the imposter wears it: the foe's own, near enough, but the
## eyes give it away, lit violet.
func _b19_false_colors(pal: Dictionary) -> Dictionary:
	var out := pal.duplicate()
	for k in out:
		if out[k] is Color:
			var c: Color = out[k]
			out[k] = c.lerp(Color(0.55, 0.4, 0.7, c.a), 0.1)
	if out.has("eye"):
		out["eye"] = Color(0.8, 0.45, 1.0)
	return out


# ---- the ankylosaurus ----

## Ankylosaurus far critical: it charges head-down like a ram, and as it reaches the foe it
## plants its forefeet and skids round; the whole back end comes round with the club at the
## end of it, and the foe is bowled away.
func anim_full_swing(a: Fighter, d: Fighter) -> void:
	var dir := _b18_toward(a, d)
	if a.facing != dir:
		await _b18_turn(a, dir, "ready")
	await _crit_charge(a)
	a.set_pose("crit_ready")
	sfx("roar", 0.5)
	shake = 3.0
	await wait(8)
	var skid := 18.75
	var stop := clampf(d.position.x - dir * (_reach(a, d) - 4.0 + skid), 20.0, W - 20.0)
	a.trail = true
	var k := 0
	while dir * (stop - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, stop, 5.0)
		a.set_pose("charge")
		if k % 3 == 0:
			_dust(a.position + Vector2(-dir * 14, 0))
			sfx("thud", 0.7, -6.0)
			shake = maxf(shake, 2.5)
		k += 1
		await wait(1)
	a.trail = false
	sfx("swing", 0.6)
	for i in 10:
		a.position.x = clampf(a.position.x + dir * (3.0 - i * 0.25), 20.0, W - 20.0)
		if i == 4:
			a.facing = -dir
		a.set_pose("windup" if i < 4 else "slash", {"swing": lerpf(-0.6, 1.0, i / 9.0), "sink": 2.0})
		if i % 2 == 0:
			_dirt_bits(a.position + Vector2(dir * 10, 0), 3, 100.0)
			_dust(a.position + Vector2(-dir * 6, 0))
		await wait(1)
	_furrow(a.position, dir, 8)
	a.set_pose("slash", {"swing": 1.0})
	_arc(a, -40, 40, 40, Color(1.0, 0.9, 0.7))
	impact(a, d, true)
	shake = 11.0
	sfx("thud", 0.6, 4.0)
	_sparks(_whip_tip(a), dir, 10)
	_burst(_mid(d), 12, Color(1.0, 0.95, 0.8), Color(0.85, 0.7, 0.45), 150.0)
	if _hefty(d):
		await _skid(d, dir * 12.0, 16, {"lean": -28, "crouch": 4})
	else:
		var x0 := d.position.x
		var x1 := clampf(x0 + dir * 38.0, 20.0, W - 20.0)
		for i in 18:
			var f := (i + 1) / 18.0
			d.reacting = true
			d.position = Vector2(lerpf(x0, x1, f), GROUND - sin(f * PI) * 22.0)
			d.set_pose("hurt", {"lean": -30, "rot": -200.0 * f})
			await wait(1)
		d.position.y = GROUND
		d.set_pose("hurt", {"crouch": 8, "lean": -20})
		_dust(d.position)
		shake = 5.0
	a.set_pose("slash", {"swing": 0.8})
	await wait(6)
	await _crit_end(a, d)


## Ankylosaurus close critical: rump to the foe, it sweeps the club low through their legs;
## it heaves the club up high behind it, holds it there, and brings it down on them like a
## hammer.
func anim_bone_breaker(a: Fighter, d: Fighter) -> void:
	var dir := _b18_toward(a, d)
	if a.facing == dir:
		await _b18_turn(a, -dir, "windup")
	await _crit_charge(a)
	var stop := clampf(d.position.x - dir * (_reach(a, d) - 2.0), 20.0, W - 20.0)
	while dir * (stop - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, stop, 3.0)
		a.set_pose("ready")
		await wait(1)
	a.set_pose("lowwind", {"swing": -0.4})
	await wait(6)
	a.set_pose("slash", {"swing": 1.0, "sink": 3.0})
	sfx("swing", 0.8)
	_arc(a, 20, 70, 34, Color(1.0, 0.95, 0.8))
	_light_hit(a, d)
	d.reacting = true
	if _hefty(d):
		await _stay_hurt(d, 8, {"lean": 14, "crouch": 3})
	else:
		d.set_pose("hurt", {"lean": 20, "crouch": 0})
		await _toss_up(d, 8.0, 8)
	a.set_pose("windup", {"swing": -1.0})
	a.glint = 1.0
	sfx("roar", 0.6, -4.0)
	for i in 14:
		d.set_pose("hurt", {"lean": 10, "crouch": 2})
		await wait(1)
	a.set_pose("slash", {"swing": 1.0})
	sfx("swing3", 0.6)
	_arc(a, -160, 20, 38, Color(1.0, 0.85, 0.6))
	impact(a, d, true)
	shake = 11.0
	sfx("thud", 0.6, 4.0)
	_furrow(d.position, dir, 8)
	_dust(d.position)
	_sparks(_whip_tip(a), dir, 10)
	await _stay_hurt(d, 18, {"crouch": 9, "lean": 12})
	await _crit_end(a, d)


# ---- the cactus monster ----

## A volley of spines in flight from e.p to e.q (each to its own spot near it, e.offs), as far
## as "k" (0 to 1); they leave one after another.
func _draw_b19_volley(L: CanvasItem, e: Dictionary) -> void:
	var a: float = clampf(e["life"], 0.0, 1.0)
	var p0: Vector2 = e["p"]
	var p1: Vector2 = e["q"]
	var offs: Array = e["offs"]
	var n := offs.size()
	for i in n:
		var ki := clampf(float(e["k"]) * 1.3 - i * 0.3 / maxf(1.0, n - 1.0), 0.0, 1.0)
		if ki <= 0.0 or ki >= 1.0:
			continue
		var to: Vector2 = p1 + offs[i]
		var pos := p0.lerp(to, ki) + Vector2(0, -sin(ki * PI) * 3.0)
		var hd := (to - p0).normalized()
		L.draw_line(pos - hd * 5.0, pos, Color(0.1, 0.12, 0.06, a), 2.2)
		L.draw_line(pos - hd * 5.0, pos, Color(0.96, 0.93, 0.78, a), 1.0)


## Spines stuck in the foe, e.who: short pale lines standing out of them, wherever they go.
func _draw_b19_stuck(L: CanvasItem, e: Dictionary) -> void:
	var a: float = clampf(e["life"], 0.0, 1.0)
	var p: Vector2 = _mid(e["who"])
	for v: Vector3 in e["spines"]:
		var at := p + Vector2(v.x, v.y)
		var dv := Vector2.from_angle(v.z)
		L.draw_line(at, at + dv * 3.5, Color(0.1, 0.12, 0.06, a), 1.8)
		L.draw_line(at, at + dv * 3.5, Color(0.96, 0.93, 0.78, a), 0.8)


## Shoots n spines from a's middle at tp over "frames".
func _b19_shoot_needles(a: Fighter, tp: Vector2, n: int, frames: int, spread := 6.0) -> void:
	var offs: Array = []
	for i in n:
		offs.append(Vector2(rng.randf_range(-spread * 0.5, spread * 0.5), rng.randf_range(-spread, spread)))
	var e := _custom(_draw_b19_volley, a.position + Vector2(a.facing * 8.0, -26.0), {"q": tp, "offs": offs, "k": 0.0})
	sfx("arrow", 1.5, -2.0)
	for i in frames:
		e["k"] = (i + 1.0) / frames
		await wait(1)
	e["life"] = 0.0


## Leaves a few spines stuck in d, pointing back towards dir.
func _b19_stick(d: Fighter, dir: int, n: int) -> void:
	var sp: Array = []
	for i in n:
		sp.append(Vector3(rng.randf_range(-4, 4) - dir * 2.0, rng.randf_range(-9, 9), (PI if dir > 0 else 0.0) + rng.randf_range(-0.6, 0.6)))
	_custom(_draw_b19_stuck, _mid(d), {"spines": sp, "who": d, "fade": 1.5})


## The cactus monster's shot: it puffs up, and fires a spray of spines at the foe.
func _b19_needles(a: Fighter, d: Fighter, outcome: String) -> void:
	a.set_pose("thrust_wind", {"swell": 0.6})
	await wait(10)
	a.set_pose("thrust", {"swell": 0.2})
	if outcome == "miss":
		_dodge(d, _away(a, d))
	await _b19_shoot_needles(a, _mid(d), 5, 10)
	if outcome != "miss":
		impact(a, d, outcome == "crit")
		_b19_stick(d, a.facing, 3)
	await wait(12)
	a.set_pose("ready")
	await wait(4)


## Cactus monster far critical: it swells up with every spine on end, and lets fly: one
## volley, a second, and a third that is all of them at once.
func anim_needle_storm(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	sfx("charge", 1.2)
	for i in 10:
		a.set_pose("crit_ready", {"swell": (i + 1) / 10.0})
		await wait(1)
	a.glint = 1.0
	await wait(10)
	for v in 2:
		a.set_pose("thrust" if v == 0 else "slash_up", {"swell": 0.8})
		await _b19_shoot_needles(a, _mid(d) + Vector2(0, -4 + v * 8), 6, 7)
		_light_hit(a, d)
		d.reacting = true
		d.set_pose("hurt", {"lean": -10 - v * 6})
		_b19_stick(d, dir, 3)
		await wait(2)
	a.set_pose("crit_ready", {"swell": 1.0, "maw": 1.0})
	await wait(4)
	a.set_pose("thrust", {"swell": 0.0, "maw": 1.0})
	await _b19_shoot_needles(a, _mid(d), 14, 8, 12.0)
	impact(a, d, true)
	shake = 9.0
	_b19_stick(d, dir, 8)
	_burst(_mid(d), 12, Color(0.96, 0.93, 0.78), Color(0.5, 0.8, 0.4), 140.0)
	await _skid(d, dir * (6.0 if _hefty(d) else 16.0), 14, {"lean": -26})
	a.set_pose("ready")
	await wait(4)
	await _crit_end(a, d)


## Cactus monster close critical: it opens its arms wide, steps in, and hugs the foe tight,
## every spine in; it squeezes once more, and lets them go.
func anim_prickly_hug(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _b8_step_in(a, d, 20.0, 10, "run")
	a.set_pose("crit_ready", {"swell": 0.4, "arm": -150, "arm2": -40, "maw": 0.4})
	await wait(8)
	for i in 4:
		a.set_pose("ready", {"hug": (i + 1) / 4.0, "lean": 14, "swell": 0.4})
		await wait(1)
	_light_hit(a, d)
	d.reacting = true
	for k in 2:
		for i in 8:
			var f := sin((i + 1) / 8.0 * PI)
			a.set_pose("ready", {"hug": 1.0, "lean": 14, "swell": 0.4 + f * 0.6, "maw": f})
			d.set_pose("hurt", {"lean": -4, "crouch": 2 + f * 2.0})
			await wait(1)
		if k == 0:
			_light_hit(a, d)
			_sparks(_mid(d), dir, 4)
	impact(a, d, true)
	shake = 8.0
	sfx("thud", 1.1)
	_b19_stick(d, dir, 9)
	_burst(_mid(d), 10, Color(0.96, 0.93, 0.78), Color(0.95, 0.4, 0.5), 120.0)
	a.set_pose("ready", {"swell": 0.2})
	await _skid(d, dir * (5.0 if _hefty(d) else 12.0), 14, {"lean": -22, "crouch": 3})
	await wait(4)
	await _crit_end(a, d)


# ---- the mandrake ----

const B19_SHRIEK := Color(0.8, 1.0, 0.65)

## The mandrake's cast: it throws its arms out and screams, and rings of sound roll out of its
## mouth onto the foe; its critical for a crit (the charge-up has already played).
func _b19_shriek(a: Fighter, d: Fighter, outcome: String) -> void:
	if outcome == "crit":
		await _ranged_crit(a, d)
		return
	a.set_pose("cast")
	fx.append({"type": "circle", "p": a.position, "col": B19_SHRIEK, "life": 1.0, "age": 0.0})
	sfx("cast")
	a.glint = 0.8
	await wait(14)
	a.set_pose("cast_up")
	if outcome == "miss":
		_dodge(d, _away(a, d))
	var from := _whip_tip(a)
	sfx("song", 2.0, -2.0)
	for i in 14:
		if i % 3 == 0:
			_sound_ring(from, a.facing, 80.0, B19_SHRIEK)
		await wait(1)
	if outcome != "miss":
		impact(a, d, false)
		_sound_ring(_mid(d), 0, 60.0, B19_SHRIEK)
	await wait(12)
	a.set_pose("ready")
	await wait(4)


## Mandrake far critical: it digs itself into the ground till only its leaves show; then it
## tears itself up out of the earth, and lets out the scream a mandrake screams when it is
## pulled up.
func anim_uprooted(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	a.set_pose("crouch_low")
	for i in 10:
		_sink(a, (i + 1) / 10.0 * 15.0)
		if i % 3 == 0:
			_dirt_bits(Vector2(a.position.x, GROUND), 3, 70.0)
		await wait(1)
	await wait(10)
	sfx("thud", 1.3)
	_dirt_bits(Vector2(a.position.x, GROUND), 14, 140.0)
	for i in 5:
		_sink(a, 15.0 * (1.0 - (i + 1) / 5.0))
		a.set_pose("jump", {"scream": 1.0})
		await wait(1)
	_sink(a, 0.0)
	for i in 8:
		a.position.y = GROUND - sin((i + 1) / 8.0 * PI) * 10.0
		await wait(1)
	a.position.y = GROUND
	a.set_pose("cast_up", {"scream": 1.0})
	a.glint = 1.0
	_text_pop("SKREEEEE!", Vector2(clampf(a.position.x - 26.0, 4.0, W - 70.0), a.position.y - 50.0), B19_SHRIEK)
	sfx("song", 2.4, 4.0)
	var mouth := _whip_tip(a)
	for i in 18:
		if i % 3 == 0:
			_sound_ring(mouth, dir, 110.0, B19_SHRIEK if i % 2 == 0 else Color.WHITE)
		if i == 9:
			_light_hit(a, d)
			d.reacting = true
		if i > 9:
			d.set_pose("hurt", {"lean": -8 - (i % 3) * 3})
		shake = maxf(shake, 1.5)
		await wait(1)
	impact(a, d, true)
	flash = 0.4
	shake = 7.0
	_sound_ring(_mid(d), 0, 90.0, Color.WHITE)
	_sound_ring(_mid(d), 0, 60.0, B19_SHRIEK)
	await _skid(d, dir * (6.0 if _hefty(d) else 14.0), 14, {"lean": -26})
	a.set_pose("ready")
	await wait(4)
	await _crit_end(a, d)


## Mandrake close critical: it runs in and jumps up onto the foe, clings on by their head and
## screams straight into their ear; then it kicks off them back to the ground.
func anim_earful(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _b8_step_in(a, d, 12.0, 10, "run")
	var perch := Vector2(d.position.x - dir * (5.0 + d.front_pad * 0.5), d.position.y - 30.0 - _tall(d))
	var x0 := a.position
	for i in 10:
		var k := (i + 1) / 10.0
		a.position = x0.lerp(perch, k) + Vector2(0, -sin(k * PI) * 12.0)
		a.set_pose("jump")
		await wait(1)
	a.position = perch
	sfx("thud", 1.6, -4.0)
	_light_hit(a, d)
	d.reacting = true
	a.set_pose("cast_up", {"scream": 1.0, "lean": 18, "arm": -10, "arm2": -30})
	a.glint = 1.0
	sfx("song", 2.6, 4.0)
	for i in 22:
		if i % 3 == 0:
			_sound_ring(_whip_tip(a), 0, 70.0, B19_SHRIEK if i % 2 == 0 else Color.WHITE)
		d.set_pose("hurt", {"lean": -10 - (i % 2) * 6, "nod": -20})
		shake = maxf(shake, 1.2)
		if i == 11:
			_light_hit(a, d)
		await wait(1)
	impact(a, d, true)
	flash = 0.3
	shake = 6.0
	var land := Vector2(clampf(d.position.x - dir * (26.0 + d.front_pad), 16.0, W - 16.0), GROUND)
	var p0 := a.position
	for i in 10:
		var k := (i + 1) / 10.0
		a.position = p0.lerp(land, k) + Vector2(0, -sin(k * PI) * 10.0)
		a.set_pose("jump", {"scream": 0.4})
		d.set_pose("hurt", {"lean": -20, "crouch": 4})
		await wait(1)
	a.position = land
	_dust(a.position)
	a.set_pose("ready")
	await _stay_hurt(d, 6, {"lean": -20, "crouch": 4})
	await _crit_end(a, d)


## The mandrake's Silencer: whoever hears a mandrake's scream dies. It opens its mouth, and for
## a moment there is no sound at all; then there is.
func anim_death_scream(a: Fighter, d: Fighter) -> void:
	await _tween_dim(0.9, 14)
	a.set_pose("crit_ready")
	a.glint = 1.0
	await wait(10)
	a.set_pose("cast_up", {"scream": 1.0})
	await wait(16)
	sfx("dark", 0.5, 4.0)
	sfx("song", 2.8, 6.0)
	flash = 1.0
	shake = 6.0
	var mouth := _whip_tip(a)
	for i in 3:
		_sound_ring(mouth, 0, 140.0 - i * 30.0, Color.WHITE if i % 2 == 0 else B19_SHRIEK)
	await wait(8)
	impact(a, d, true)
	d.shown_hp = d.hp  # no countdown: the bar simply empties
	await wait(24)
	a.set_pose("ready")
	await _tween_dim(0.0, 12)


# ---- the sea serpent ----

## The sea serpent's run-up: under the water, the patch of sea sliding along the ground with
## it, and up again at x.
func _b19_swim_in(a: Fighter, x: float) -> void:
	for i in 8:
		a.set_pose("crouch_low", {"dive": (i + 1) / 8.0})
		await wait(1)
	_splash(a.position + Vector2(0, -2), 6, 0)
	sfx("water", 0.9)
	var k := 0
	while absf(x - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, x, 5.0)
		a.set_pose("crouch_low", {"dive": 1.0})
		if k % 3 == 0:
			_splash(a.position + Vector2(0, -2), 2, a.facing)
		k += 1
		await wait(1)
	_splash(a.position + Vector2(0, -2), 10, 0)
	sfx("water", 0.8)
	for i in 8:
		a.set_pose("ready", {"dive": 1.0 - (i + 1) / 8.0})
		await wait(1)
	a.set_pose("ready")


## The sea serpent's dodge: down under the water and up again where it was, back in its ready stance.
func _b19_dive_dodge(d: Fighter, away: int) -> void:
	await _sink_dodge(d, away, func(p: Vector2) -> void: _splash(p + Vector2(0, -2), 6, 0))


## Sea serpent far critical: it rears up and the sea rises behind it into a great wave (the
## nereid's, _draw_b9_wave); the wave carries it across the field, and as it breaks over the foe
## the serpent comes down on them jaws first.
func anim_rogue_wave(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready")
	sfx("roar", 0.7)
	var top := 60.0 + _tall(d) * 0.6
	var wave := _custom_back(_draw_b9_wave, Vector2.ZERO, {"x": a.position.x + dir * 4.0, "dir": float(dir), "h": 0.0, "back": 34.0})
	sfx("water", 0.6, 4.0)
	for i in 14:
		wave["h"] = top * smoothstep(0.0, 1.0, (i + 1) / 14.0)
		if i % 4 == 0:
			_splash(Vector2(a.position.x, GROUND - 2.0), 3, dir)
		await wait(1)
	a.glint = 1.0
	await wait(4)
	var stop := clampf(d.position.x - dir * (_reach(a, d) - 6.0), 20.0, W - 20.0)
	var x0 := a.position.x
	sfx("water", 0.5, 6.0)
	var n := 0
	while dir * (stop - a.position.x) > 0.5 and n < 60:
		a.position.x = move_toward(a.position.x, stop, 6.0)
		wave["x"] = a.position.x + dir * 4.0
		wave["back"] = minf(70.0, 34.0 + absf(a.position.x - x0))
		a.set_pose("windup", {"dive": 0.1})
		if n % 3 == 0:
			_splash(Vector2(a.position.x + dir * 6.0, GROUND - 2.0), 2, dir)
		n += 1
		await wait(1)
	a.set_pose("plunge")
	wave["x"] = d.position.x
	_bite_fx(d)
	impact(a, d, true)
	d.reacting = true
	sfx("boom", 0.8)
	shake = 10.0
	for i in 3:
		_splash(_mid(d) + Vector2(0, -i * 10.0), 12, dir)
	for i in 12:
		var f := (i + 1) / 12.0
		wave["x"] = float(wave["x"]) + dir * 4.0
		wave["h"] = top * (1.0 - f)
		d.set_pose("hurt", {"lean": -24, "crouch": 3})
		await wait(1)
	wave["life"] = 0.0
	await _skid(d, dir * (6.0 if _hefty(d) else 16.0), 12, {"lean": -24, "crouch": 3})
	a.set_pose("ready")
	await wait(4)
	await _crit_end(a, d)


## The coils of the serpent's body round the foe at e.p: three loops "w" wide, as high as "h",
## climbing as "k" goes from 0 to 1 and drawn tighter by "sq"; the back half of each loop for
## "side" 0, the front half for 1. "from" is where the body comes from along the ground.
func _draw_b19_coils(L: CanvasItem, e: Dictionary) -> void:
	var a: float = clampf(e["life"], 0.0, 1.0)
	var p: Vector2 = e["p"]
	var k: float = e["k"]
	var w: float = float(e["w"]) * (1.0 - float(e["sq"]) * 0.18)
	var hh: float = e["h"]
	var side: int = e["side"]
	var body := Color(0.18, 0.48, 0.54, a)
	var dark := Color(0.06, 0.16, 0.2, a)
	var belly := Color(0.78, 0.88, 0.75, a)
	if side == 1 and k > 0.0:
		var fx0: float = e["from"]
		var x1 := p.x - signf(p.x - fx0) * w
		L.draw_line(Vector2(fx0, p.y - 3.0), Vector2(x1, p.y - 3.0), dark, 8.0)
		L.draw_line(Vector2(fx0, p.y - 3.0), Vector2(x1, p.y - 3.0), body, 6.0)
	for r in 3:
		if (0.15 + r * 0.3) > k + 0.05:
			continue
		var y := p.y - 4.0 - hh * (0.15 + r * 0.3)
		var pts := PackedVector2Array()
		for i in 13:
			var t := PI * i / 12.0 * (1.0 if side == 1 else -1.0)
			pts.append(Vector2(p.x + cos(t) * w, y + sin(t) * w * 0.3))
		L.draw_polyline(pts, dark, 6.0)
		L.draw_polyline(pts, body if side == 1 else body.darkened(0.25), 4.4)
		if side == 1:
			L.draw_polyline(pts, belly, 1.2)


## Sea serpent close critical: its body rises out of the ground round the foe in coils, one
## above another, and squeezes; then it strikes down at them out of the coils.
func anim_coiled(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var stop := clampf(d.position.x - dir * (_reach(a, d) - 6.0), 20.0, W - 20.0)
	if absf(stop - a.position.x) > 14.0:
		await _b19_swim_in(a, stop)
	a.set_pose("windup")
	await wait(5)
	var cfg := {"k": 0.0, "w": 11.0 + d.front_pad * 0.6 + (5.0 if _hefty(d) else 0.0), "h": 30.0 + _tall(d), "sq": 0.0, "from": a.position.x + dir * 6.0}
	var bk := _custom_back(_draw_b19_coils, Vector2(d.position.x, GROUND), cfg.merged({"side": 0}))
	var fr := _custom(_draw_b19_coils, Vector2(d.position.x, GROUND), cfg.merged({"side": 1}))
	sfx("water", 0.9)
	_splash(Vector2(d.position.x, GROUND - 2.0), 8, 0)
	for i in 12:
		bk["k"] = (i + 1) / 12.0
		fr["k"] = bk["k"]
		a.set_pose("crit_ready")
		await wait(1)
	_light_hit(a, d)
	d.reacting = true
	a.glint = 1.0
	for i in 16:
		var s := sin((i + 1) / 16.0 * PI * 2.0) * 0.5 + 0.5
		bk["sq"] = s
		fr["sq"] = s
		d.set_pose("hurt", {"crouch": 2 + s * 2.0, "lean": 4})
		if i == 8:
			_light_hit(a, d)
		await wait(1)
	a.set_pose("slash")
	sfx("swing", 0.9)
	_bite_fx(d)
	impact(a, d, true)
	shake = 9.0
	_splash(_mid(d), 10, dir)
	bk["fade"] = 4.0
	fr["fade"] = 4.0
	await _stay_hurt(d, 16, {"crouch": 8, "lean": 12})
	a.set_pose("ready")
	await _crit_end(a, d)


# ---- the giant frog ----

## A round shadow on the ground at e.p, "r" across: something coming down from above.
func _draw_b19_shadow(L: CanvasItem, e: Dictionary) -> void:
	var a: float = clampf(e["life"], 0.0, 1.0)
	var r: float = e["r"]
	if r < 1.0:
		return
	var pts := PackedVector2Array()
	for i in 16:
		var t := TAU * i / 16.0
		pts.append(Vector2(e["p"]) + Vector2(cos(t) * r, sin(t) * r * 0.25))
	L.draw_colored_polygon(pts, Color(0.0, 0.0, 0.05, 0.4 * a))


## Giant frog far critical: its throat swells with a croak, and it leaps, high; its shadow grows
## on the ground under the foe, and it comes down on them belly first. It bounds off again.
func anim_belly_flop(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready")
	sfx("roar", 1.6, -4.0)
	await wait(10)
	a.set_pose("crouch_low")
	await wait(4)
	var x0 := a.position.x
	var x1 := clampf(d.position.x - dir * (6.0 + d.front_pad * 0.4), 16.0, W - 16.0)
	var sh := _custom_back(_draw_b19_shadow, Vector2(x1, GROUND + 1.0), {"r": 0.0})
	sfx("whoosh", 1.0)
	_dust(a.position)
	var n := 22
	for i in n:
		var k := (i + 1.0) / n
		a.position = Vector2(lerpf(x0, x1, k), GROUND - sin(k * PI) * 70.0)
		a.set_pose("jump" if k < 0.5 else "plunge", {"tilt": lerpf(24.0, -8.0, k), "hop": 1.0})
		sh["r"] = 18.0 * k
		await wait(1)
	a.position.y = GROUND
	a.set_pose("crouch_low", {"squash": 1.0, "hop": 0.6})
	impact(a, d, true)
	shake = 12.0
	flash = 0.2
	sfx("thud", 0.6, 4.0)
	_dust(a.position + Vector2(-8, 0))
	_dust(a.position + Vector2(8, 0))
	_burst(_mid(d), 12, Color(0.6, 0.9, 0.4), Color(1.0, 0.95, 0.6), 140.0)
	sh["life"] = 0.0
	await _stay_hurt(d, 12, {"crouch": 10, "lean": 8})
	var xb := clampf(d.position.x - dir * _reach(a, d), 16.0, W - 16.0)
	var xs := a.position.x
	for i in 10:
		var k := (i + 1) / 10.0
		a.position = Vector2(lerpf(xs, xb, k), GROUND - sin(k * PI) * 12.0)
		a.set_pose("jump", {"tilt": -10.0})
		d.set_pose("hurt", {"crouch": 9, "lean": 8})
		await wait(1)
	a.position.y = GROUND
	_dust(a.position)
	a.set_pose("ready")
	await _crit_end(a, d)


## Giant frog close critical: its tongue shoots out and winds round the foe and reels them in,
## and it swallows them whole; its throat bulges; then it spits them out across the field.
## Someone too big to swallow is hauled in and lashed instead.
func anim_gulp(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var stop := clampf(d.position.x - dir * (_reach(a, d) - 4.0), 16.0, W - 16.0)
	if absf(stop - a.position.x) > 4.0:
		await _b12_hop_in(a, stop)
	var aim := _aim_pt(a, d)
	sfx("whoosh", 1.5)
	for i in 4:
		a.set_pose("thrust", {"lash": (i + 1) / 4.0, "aim": aim})
		await wait(1)
	a.set_pose("thrust", {"wrap": _wrap_pt(a, d)})
	_light_hit(a, d)
	d.reacting = true
	await wait(4)
	if _hefty(d):
		var hx0 := d.position.x
		var hx1 := hx0 - dir * 8.0
		for i in 10:
			d.position.x = lerpf(hx0, hx1, (i + 1) / 10.0)
			a.set_pose("ready", {"wrap": _wrap_pt(a, d), "tilt": -10.0, "squash": 0.4})
			d.set_pose("hurt", {"lean": 16, "crouch": 2})
			if i % 3 == 0:
				_dust(d.position)
			await wait(1)
		a.set_pose("windup")
		a.glint = 1.0
		await wait(8)
		for i in 4:
			a.set_pose("slash", {"lash": (i + 1) / 4.0, "aim": _aim_pt(a, d)})
			await wait(1)
		a.set_pose("slash", {"lash": 1.0, "aim": _aim_pt(a, d), "crack": true})
		impact(a, d, true)
		shake = 9.0
		sfx("thud", 1.0)
		await _stay_hurt(d, 14, {"crouch": 8, "lean": 12})
		a.set_pose("ready")
		await _crit_end(a, d)
		return
	# reeled in, into the mouth
	var p0 := d.position
	var mouth := a.position + Vector2(dir * 16.0, 0.0)
	for i in 8:
		var k := (i + 1) / 8.0
		d.position = p0.lerp(mouth, k * k) + Vector2(0, -sin(k * PI) * 8.0)
		d.alpha = 1.0 if k < 0.7 else 1.0 - (k - 0.7) / 0.3
		a.set_pose("thrust", {"wrap": _wrap_pt(a, d)})
		d.set_pose("hurt", {"lean": 20})
		await wait(1)
	d.alpha = 0.0
	sfx("water", 0.6)
	for i in 18:
		a.set_pose("ready", {"puff": 1.0, "squash": 0.2 + sin(i * 0.9) * 0.15, "tilt": 6.0})
		if i == 6:
			a.glint = 1.0
		await wait(1)
	# and spat out
	var land := Vector2(clampf(a.position.x + dir * (_reach(a, d) + 14.0), 20.0, W - 20.0), GROUND)
	d.position = a.position + Vector2(dir * 14.0, -14.0)
	d.alpha = 1.0
	a.set_pose("slash_up", {"lash": 0.0, "maw": 1.0})
	impact(a, d, true)
	shake = 8.0
	sfx("thud", 1.2)
	_splash(d.position, 8, dir)
	var p1 := d.position
	for i in 14:
		var k := (i + 1) / 14.0
		d.position = p1.lerp(land, k) + Vector2(0, -sin(k * PI) * 18.0)
		d.set_pose("hurt", {"lean": -30, "rot": -220.0 * k})
		await wait(1)
	d.position = land
	d.set_pose("hurt", {"crouch": 8, "lean": -16})
	_dust(d.position)
	a.set_pose("ready")
	await _stay_hurt(d, 10, {"crouch": 8, "lean": -16})
	await _crit_end(a, d)


# ---- the chimera ----

## Chimera far critical: the goat's head comes forward and breathes fire, a long stream of it
## across the field onto the foe, and a second; and through the flames the lion springs.
func anim_chimera_flame(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready", {"goat": 1.0})
	sfx("roar", 0.9)
	await wait(8)
	a.set_pose("ready", {"goat": 1.0, "maw": 0.4})
	await wait(1)
	await _b9_flamestream(a, _mid(d))
	_light_hit(a, d)
	d.reacting = true
	d.set_pose("hurt", {"lean": -14})
	for k in 3:
		fx.append({"type": "hellfire", "x": d.position.x + (k - 1) * 10.0, "h": 24.0 + _tall(d) * 0.5, "w": 5.0, "life": 0.9, "age": 0.0})
	await _b9_flamestream(a, _mid(d) + Vector2(0, 4))
	var stop := clampf(d.position.x - dir * (_reach(a, d) - 6.0), 20.0, W - 20.0)
	var xs := a.position.x
	a.trail = true
	sfx("roar", 1.1, -2.0)
	for i in 12:
		var f := (i + 1) / 12.0
		a.position = Vector2(lerpf(xs, stop, f), GROUND - sin(f * PI) * 18.0)
		a.set_pose("jump" if i < 6 else "windup", {"goat": 0.4})
		d.set_pose("hurt", {"lean": -14})
		await wait(1)
	a.trail = false
	a.position.y = GROUND
	a.set_pose("slash", {"goat": 0.4})
	_arc(a, -110, 70, 26, Color(1.0, 0.7, 0.3))
	fx.append({"type": "claw", "p": _mid(d), "d": Vector2(dir * 0.4, 1.0).normalized(), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	shake = 10.0
	_embers(_mid(d), 10, 10.0)
	await _skid(d, dir * (6.0 if _hefty(d) else 16.0), 14, {"lean": -28, "crouch": 4})
	await wait(4)
	await _crit_end(a, d)


## Chimera close critical: it rears up with all three heads at once, and they strike in turn:
## the lion bites, the goat breathes a burst of fire in the foe's face, the snake sinks its fangs.
func anim_threefold(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var stop := clampf(d.position.x - dir * (_reach(a, d) - 4.0), 20.0, W - 20.0)
	if absf(stop - a.position.x) > 2.0:
		await _run_to(a, stop, 5.0)
	a.set_pose("crit_ready")
	sfx("roar", 0.8)
	a.glint = 1.0
	await wait(14)
	# the lion
	a.set_pose("windup", {"snake": 0.0, "goat": 0.0})
	await wait(4)
	a.set_pose("thrust", {"maw": 1.0, "snake": 0.0})
	_bite_fx(d)
	_light_hit(a, d)
	d.reacting = true
	d.set_pose("hurt", {"lean": -12})
	await wait(6)
	# the goat
	a.set_pose("ready", {"goat": 1.0, "lunge": 3})
	await wait(2)
	sfx("fire", 1.3)
	_embers(_whip_tip(a) + Vector2(dir * 6, 0), 10, 6.0)
	_burst(_mid(d) + Vector2(0, -6), 8, B9_FIRE[0], B9_FIRE[1], 110.0)
	_light_hit(a, d)
	d.set_pose("hurt", {"lean": -18, "nod": -16})
	await wait(6)
	# the snake
	a.set_pose("thrust_wind", {"snake": 0.3})
	await wait(4)
	a.set_pose("thrust", {"snake": 1.0, "maw": 0.2})
	sfx("swing", 1.3)
	_venom(_mid(d), 8)
	impact(a, d, true)
	shake = 9.0
	await _stay_hurt(d, 16, {"crouch": 8, "lean": -16})
	a.set_pose("ready")
	await _crit_end(a, d)


# ---- the bugbear ----

## The bugbear's run-up: it creeps, low, in long soft strides.
func _b19_sneak_in(a: Fighter, x: float) -> void:
	var k := 0
	while absf(x - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, x, 4.5)
		a.set_pose("crouch_low", {"stance": 10 if (k / 5) % 2 == 0 else 4})
		k += 1
		await wait(1)
	a.set_pose("ready")


## Bugbear far critical: it crouches into the shadows and is gone; a moment later it is behind
## the foe, rearing up to its full height with the morningstar raised, and brings it down.
func anim_ambush(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crouch_low")
	sfx("dark", 1.3, -4.0)
	for i in 10:
		a.alpha = 1.0 - (i + 1) / 10.0
		await wait(1)
	await wait(8)
	a.position.x = _far_side(d, dir, _reach(a, d) - 8.0)
	a.facing = 1 if d.position.x > a.position.x else -1
	a.set_pose("crit_ready")
	sfx("roar", 0.9)
	for i in 4:
		a.alpha = (i + 1) / 4.0
		await wait(1)
	a.glint = 1.0
	await wait(14)
	a.set_pose("windup")
	await wait(4)
	a.set_pose("slash", {"echo": 2})
	sfx("swing3", 0.8)
	_arc(a, -130, 80, 30, Color(1.0, 0.9, 0.7))
	impact(a, d, true)
	shake = 11.0
	_sparks(_mid(d), a.facing, 10)
	_dust(d.position)
	await _skid(d, a.facing * (6.0 if _hefty(d) else 16.0), 16, {"lean": 24, "crouch": 5})
	await wait(4)
	await _crit_end(a, d)


## A sack pulled down over someone's head at e.p, as far as "k" (0 to 1), "s" its size.
func _draw_b19_sack(L: CanvasItem, e: Dictionary) -> void:
	var a: float = clampf(e["life"], 0.0, 1.0)
	var p: Vector2 = e["p"]
	var s: float = e["s"]
	var k: float = e["k"]
	var top := p.y - 8.0 * s
	var bot := lerpf(top + 3.0 * s, p.y + 7.0 * s, k)
	var w := 6.0 * s
	var mid := Vector2(p.x, (top + bot) * 0.5)
	var pts := PackedVector2Array([Vector2(p.x - w * 0.6, top), Vector2(p.x, top - 2.0 * s), Vector2(p.x + w * 0.6, top),
		Vector2(p.x + w, mid.y), Vector2(p.x + w * 0.8, bot), Vector2(p.x - w * 0.8, bot), Vector2(p.x - w, mid.y)])
	var out := PackedVector2Array()
	for q in pts:
		out.append(q + (q - mid).normalized() * 1.0)
	L.draw_colored_polygon(out, Color(0.15, 0.1, 0.06, a))
	L.draw_colored_polygon(pts, Color(0.72, 0.6, 0.41, a))
	L.draw_line(Vector2(p.x - w * 0.8, bot - 1.5), Vector2(p.x + w * 0.8, bot - 1.5), Color(0.45, 0.32, 0.18, a), 1.2)
	L.draw_line(Vector2(p.x - w * 0.3, top + 3.0 * s), Vector2(p.x + w * 0.2, top + 6.0 * s), Color(0.55, 0.44, 0.28, a), 1.0)


## Bugbear close critical: it steps in and jams its sack down over the foe's head, and while
## they flail it raises the morningstar and wallops them, twice; the sack flies off.
func anim_sacked(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _b8_step_in(a, d, 24.0, 8, "run")
	var s := 1.0 + _tall(d) / 30.0
	var hp := d.position + Vector2(0, (-32.0 if d.mounted else -24.0) - _tall(d))
	a.set_pose("windup", {"nosack": true, "arm2": -70})
	await wait(4)
	var sack := _custom(_draw_b19_sack, hp + Vector2(0, -10.0), {"k": 0.0, "s": s})
	sfx("whoosh", 1.3)
	a.set_pose("ready", {"nosack": true, "arm2": 10, "lean": 26})
	for i in 5:
		sack["k"] = (i + 1) / 5.0
		sack["p"] = hp + Vector2(0, -10.0 * (1.0 - (i + 1) / 5.0))
		await wait(1)
	_light_hit(a, d)
	d.reacting = true
	a.set_pose("windup", {"nosack": true, "roar": 1.0})
	a.glint = 1.0
	for i in 14:
		d.set_pose("hurt", {"lean": -6 + (i % 4) * 4, "arm": -60 + (i % 3) * 40})
		sack["p"] = hp + Vector2((i % 2) * 1.0, 0)
		await wait(1)
	a.set_pose("slash", {"nosack": true, "echo": 1})
	sfx("swing", 1.0)
	_light_hit(a, d)
	d.set_pose("hurt", {"lean": -16})
	await wait(6)
	a.set_pose("lowwind", {"nosack": true})
	await wait(4)
	a.set_pose("slash_up", {"nosack": true, "echo": 2})
	sfx("swing3", 0.9)
	_arc(a, 80, -90, 28, Color(1.0, 0.9, 0.7))
	impact(a, d, true)
	shake = 10.0
	_sparks(hp, dir, 8)
	var p0: Vector2 = sack["p"]
	for i in 8:
		sack["p"] = p0 + Vector2(dir * i * 2.0, -i * 4.0)
		sack["k"] = 1.0 - (i + 1) / 10.0
		d.set_pose("hurt", {"lean": -26, "nod": -20})
		await wait(1)
	sack["fade"] = 5.0
	await _skid(d, dir * (6.0 if _hefty(d) else 14.0), 12, {"lean": -26, "crouch": 4})
	a.set_pose("ready")
	await _crit_end(a, d)


# ---- batch 20 ----

# ---- the knight ----

## Knight far critical: shield up, he runs at the foe behind it and slams it into them, then
## swings the longsword over its rim and down on them.
func anim_bulwark_charge(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("charge")
	sfx("armor", 0.9)
	await wait(6)
	a.trail = true
	var stop := clampf(d.position.x - dir * (_reach(a, d) - 12.0), 16.0, W - 16.0)
	var k := 0
	while absf(stop - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, stop, 7.0)
		a.set_pose("charge", {"crouch": 6 if (k / 4) % 2 == 0 else 4, "stance": 12 if (k / 4) % 2 == 0 else 6})
		if k % 5 == 0:
			_dust(a.position)
		k += 1
		await wait(1)
	a.trail = false
	sfx("thud", 0.8)
	_light_hit(a, d)
	shake = 5.0
	_sparks(a.position + Vector2(dir * 14, -20), dir, 6)
	await _skid(d, dir * (3.0 if _hefty(d) else 10.0), 8, {"lean": -20})
	d.reacting = true
	a.set_pose("windup", {"guard": 0.6})
	a.glint = 1.0
	for i in 10:
		d.set_pose("hurt", {"lean": -16})
		await wait(1)
	a.set_pose("slash", {"echo": 2, "guard": 0.6})
	sfx("swing3", 0.9)
	_arc(a, -130, 70, 30, Color(0.8, 0.9, 1.0))
	impact(a, d, true)
	shake = 9.0
	await _stay_hurt(d, 14, {"crouch": 7, "lean": 14})
	await _crit_end(a, d)


## Knight close critical: the murder stroke. A half-sword thrust, his rear gauntlet on the
## blade, doubles the foe over; he takes the sword by the blade in both hands and brings the
## crossguard down on them like a hammer.
func anim_murder_stroke(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var stop := clampf(d.position.x - dir * (_reach(a, d) - 8.0), 16.0, W - 16.0)
	if absf(stop - a.position.x) > 2.0:
		await _run_to(a, stop, 6.0)
	a.set_pose("thrust_wind", {"arm2": 10})
	await wait(5)
	a.set_pose("thrust", {"arm2": 8, "echo": 1})
	sfx("swing", 1.2)
	_light_hit(a, d)
	d.reacting = true
	d.set_pose("hurt", {"lean": 20, "crouch": 6})
	await wait(5)
	a.set_pose("windup", {"hilt": true, "arm2": -100})
	sfx("armor", 1.2)
	for i in 14:
		d.set_pose("hurt", {"lean": 22, "crouch": 6})
		if i == 8:
			a.glint = 1.0
		await wait(1)
	a.set_pose("slash", {"hilt": true, "arm2": 50, "echo": 3, "crouch": 6})
	sfx("thud", 0.7)
	impact(a, d, true)
	shake = 11.0
	_sparks(_mid(d) + Vector2(0, -6), dir, 10)
	await _stay_hurt(d, 18, {"crouch": 8, "lean": 26, "nod": 20})
	a.set_pose("ready")
	await _crit_end(a, d)


# ---- the squire ----

## Squire far critical: he hefts his knight's great striped lance, far too long for him, its
## point wavering, tucks it under his arm and charges on foot; it takes the foe square and
## bursts into splinters, and he is left holding his own spear.
func anim_borrowed_lance(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	sfx("armor", 1.3)
	for i in 16:
		a.set_pose("ready", {"lance": true, "sword": sin(i * 0.8) * 7.0 - 3.0, "lean": 4 + (i % 4), "crouch": 5})
		await wait(1)
	a.glint = 1.0
	a.trail = true
	var stop := clampf(d.position.x - dir * (_reach(a, d) + 20.0 + d.front_pad), 16.0, W - 16.0)
	var k := 0
	while absf(stop - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, stop, 8.0)
		a.set_pose("run" if (k / 3) % 2 == 0 else "run2", {"lance": true, "sword": 2.0, "lean": 22})
		if k % 4 == 0:
			_dust(a.position)
		k += 1
		await wait(1)
	a.trail = false
	a.set_pose("charge", {"lance": true, "sword": 0.0, "echo": 2})
	impact(a, d, true)
	sfx("thud", 0.9)
	shake = 10.0
	var tip := _whip_tip(a)
	for i in 14:
		fx.append({"type": "spark", "p": tip + Vector2(-dir * rng.randf_range(0, 20), rng.randf_range(-3, 3)),
			"v": Vector2(dir * rng.randf_range(-60, 140), -rng.randf_range(20, 140)),
			"col": a.pal["tunic"] if i % 3 == 0 else (a.pal["gold"] if i % 3 == 1 else Color(0.85, 0.7, 0.45)), "life": 1.0, "age": 0.0})
	await wait(2)
	a.set_pose("charge")
	await _skid(d, dir * (6.0 if _hefty(d) else 22.0), 14, {"lean": -26})
	a.set_pose("ready")
	await _crit_end(a, d)


## Squire close critical: a low sweep of the spear's butt takes the foe's legs, and as they
## drop to a knee he drives the point down into them.
func anim_sweep_and_stab(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var stop := clampf(d.position.x - dir * (_reach(a, d) - 14.0), 16.0, W - 16.0)
	if absf(stop - a.position.x) > 2.0:
		await _run_to(a, stop, 6.0)
	a.set_pose("lowwind", {"arm": 90, "sword": -150})
	await wait(6)
	a.set_pose("slash", {"arm": 50, "sword": -176, "lean": 26, "crouch": 7, "echo": 1})
	sfx("whoosh", 1.2)
	_light_hit(a, d)
	_dust(d.position)
	d.reacting = true
	d.set_pose("hurt", {"crouch": 8, "lean": 10})
	await wait(6)
	a.set_pose("jump", {"arm": -60, "sword": -40, "lean": 6})
	a.glint = 1.0
	for i in 10:
		d.set_pose("hurt", {"crouch": 8, "lean": 12})
		await wait(1)
	a.set_pose("thrust", {"sword": 34, "arm": 30, "crouch": 6, "echo": 2})
	sfx("swing3", 1.1)
	impact(a, d, true)
	shake = 9.0
	_sparks(_mid(d) + Vector2(0, 4), dir, 8)
	await _stay_hurt(d, 16, {"crouch": 8, "lean": 18})
	a.set_pose("ready")
	await _crit_end(a, d)


# ---- the spellsword ----

## The colour of the spellsword's element e: 1 fire, 2 ice, 3 lightning.
func _b20_elem_col(e: int) -> Color:
	return [Color(0.75, 0.6, 1.0), Color(1.0, 0.55, 0.2), Color(0.6, 0.9, 1.0), Color(1.0, 0.95, 0.45)][clampi(e, 0, 3)]


## A spell off the spellsword's blade at e.p: a ball of fire, a shard of ice or a crackling
## spark of lightning ("elem" 1, 2, 3), "r" its size.
func _draw_b20_bolt(L: CanvasItem, e: Dictionary) -> void:
	var a := clampf(e["life"], 0.0, 1.0)
	var p: Vector2 = e["p"]
	var r: float = e["r"]
	var el: int = e["elem"]
	var c := _b20_elem_col(el)
	L.draw_circle(p, r * 2.0, Color(c, 0.25 * a))
	match el:
		2:
			var dv: Vector2 = e.get("dir", Vector2.RIGHT)
			var n := dv.orthogonal()
			L.draw_colored_polygon(PackedVector2Array([p + dv * r * 2.0, p + n * r * 0.8, p - dv * r * 1.4, p - n * r * 0.8]), Color(c, 0.9 * a))
			L.draw_line(p - dv * r, p + dv * r * 1.6, Color(1, 1, 1, a), 1.0)
		3:
			L.draw_circle(p, r * 0.8, Color(c, 0.9 * a))
			for i in 4:
				var v := Vector2.from_angle(i * TAU / 4.0 + float(e["age"]) * 20.0) * r * 1.8
				L.draw_polyline(PackedVector2Array([p, p + v * 0.5 + v.orthogonal() * 0.3, p + v]), Color(1, 1, 0.8, a), 1.0)
		_:
			L.draw_circle(p, r, Color(c, 0.9 * a))
			L.draw_circle(p, r * 0.5, Color(1, 0.95, 0.7, a))


## The spellsword's spell at range: the blade lights with an element, a flick of it sends the
## spell at the foe.
func _b20_spell_bolt(a: Fighter, d: Fighter, outcome: String) -> void:
	var dir := a.facing
	var big := outcome == "crit"
	var el := rng.randi_range(1, 3)
	var c := _b20_elem_col(el)
	a.set_pose("windup", {"elem": el, "cast": 1.0})
	sfx("cast", 1.2)
	await wait(10)
	a.set_pose("slash", {"elem": el, "echo": 1})
	sfx(["fire", "wind", "thunder"][el - 1], 1.3, -3.0)
	var p0 := _whip_tip(a)
	var to := _mid(d)
	if outcome == "miss":
		_dodge(d, _away(a, d))
		to = Vector2(clampf(d.position.x + dir * 60.0, -20.0, W + 20.0), to.y)
	var orb := _custom(_draw_b20_bolt, p0, {"elem": el, "r": 4.4 if big else 3.0, "dir": (to - p0).normalized()})
	var n := maxi(8, int(absf(to.x - p0.x) / 9.0))
	for i in n:
		orb["p"] = p0.lerp(to, (i + 1.0) / n)
		if i % 2 == 0:
			fx.append({"type": "spark", "p": orb["p"], "v": Vector2(-dir * 30.0, rng.randf_range(-20, 20)), "col": c, "life": 0.6, "age": 0.0})
		await wait(1)
	orb["fade"] = 8.0
	if outcome != "miss":
		_burst(to, 10 if big else 6, c, Color.WHITE, 100.0)
		impact(a, d, big)
	await wait(12)
	a.set_pose("ready")
	await wait(4)


## A crescent of flame sweeping along at e.p, facing "dir", "r" tall.
func _draw_b20_crescent(L: CanvasItem, e: Dictionary) -> void:
	var a := clampf(e["life"], 0.0, 1.0)
	var p: Vector2 = e["p"]
	var r: float = e["r"]
	var f: float = e["dir"]
	var outer := PackedVector2Array()
	var inner := PackedVector2Array()
	for i in 13:
		var t := lerpf(-1.25, 1.25, i / 12.0)
		outer.append(p + Vector2(cos(t) * r * 0.55 * f, sin(t) * r))
		inner.insert(0, p + Vector2((cos(t) * r * 0.55 - r * 0.28 * cos(t * 0.8)) * f, sin(t) * r * 0.82))
	L.draw_colored_polygon(outer + inner, Color(1.0, 0.45, 0.12, 0.75 * a))
	L.draw_polyline(outer, Color(1.0, 0.85, 0.4, a), 2.0)
	L.draw_polyline(outer, Color(1, 1, 0.85, a), 0.8)


## Spellsword far critical: fire runs up her blade, and one great cut sends a crescent of
## flame racing over the ground at the foe; she follows in its wake and runs them through
## while they burn.
func anim_flame_crescent(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("windup", {"elem": 1, "cast": 1.0})
	sfx("fire", 0.9)
	for i in 8:
		_embers(_whip_tip(a), 1, 4.0)
		await wait(1)
	a.set_pose("slash", {"elem": 1, "echo": 2})
	sfx("swing3", 0.9)
	var cr := _custom(_draw_b20_crescent, a.position + Vector2(dir * 18, -18), {"r": 16.0, "dir": float(dir)})
	var hx := d.position.x - dir * (4.0 + d.front_pad * 0.5)
	var stop := clampf(d.position.x - dir * (_reach(a, d) - 6.0), 16.0, W - 16.0)
	var hit := false
	var k := 0
	a.trail = true
	while not hit or absf(stop - a.position.x) > 0.5:
		if not hit:
			var cp: Vector2 = cr["p"]
			cr["p"] = Vector2(move_toward(cp.x, hx, 9.0), cp.y)
			if absf(cp.x - hx) < 9.5:
				hit = true
				cr["fade"] = 6.0
				_light_hit(a, d)
				_spell_fire(d.position, false)
				d.reacting = true
				d.set_pose("hurt", {"lean": -18})
		if k >= 5 and absf(stop - a.position.x) > 0.5:
			a.position.x = move_toward(a.position.x, stop, 7.0)
			a.set_pose("run" if (k / 3) % 2 == 0 else "run2", {"elem": 1})
		k += 1
		await wait(1)
	a.trail = false
	a.set_pose("thrust_wind", {"elem": 1})
	await wait(4)
	a.set_pose("thrust", {"elem": 1, "echo": 3})
	sfx("fire", 1.2)
	impact(a, d, true)
	shake = 9.0
	_burst(_mid(d), 14, Color(1.0, 0.55, 0.2), Color(1.0, 0.9, 0.5), 140.0)
	await _skid(d, dir * (6.0 if _hefty(d) else 16.0), 14, {"lean": -24})
	await _crit_end(a, d)


## Jagged lightning from the sky to "to", as a "bolt" fx.
func _b20_lightning(to: Vector2) -> void:
	var pts := PackedVector2Array()
	var x := to.x + rng.randf_range(-10, 10)
	for i in 8:
		var y := lerpf(-10.0, to.y, i / 7.0)
		pts.append(Vector2(lerpf(x, to.x, i / 7.0) + (rng.randf_range(-6, 6) if i < 7 else 0.0), y))
	fx.append({"type": "bolt", "pts": pts, "life": 1.0, "age": 0.0})


## Spellsword close critical: three cuts, the blade changing with each: fire, then ice, then
## she holds it up, lightning comes down into it, and she brings it down on the foe.
func anim_three_edges(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var stop := clampf(d.position.x - dir * (_reach(a, d) - 6.0), 16.0, W - 16.0)
	if absf(stop - a.position.x) > 2.0:
		await _run_to(a, stop, 6.0)
	a.set_pose("windup", {"elem": 1})
	await wait(4)
	a.set_pose("slash", {"elem": 1, "echo": 1})
	sfx("fire", 1.3)
	_arc(a, -110, 60, 26, _b20_elem_col(1))
	_light_hit(a, d)
	_embers(_mid(d), 6, 6.0)
	d.reacting = true
	d.set_pose("hurt", {"lean": -14})
	await wait(5)
	a.set_pose("slash_up", {"elem": 2, "echo": 1})
	sfx("wind", 1.4)
	_arc(a, 80, -80, 26, _b20_elem_col(2))
	_light_hit(a, d)
	_burst(_mid(d), 8, _b20_elem_col(2), Color.WHITE, 90.0)
	d.set_pose("hurt", {"lean": -20})
	await wait(5)
	a.set_pose("crit_ready", {"elem": 3, "cast": 0.0, "arm": -80, "sword": -90})
	await wait(2)
	_b20_lightning(_whip_tip(a))
	sfx("thunder", 1.2)
	flash = 0.3
	a.glint = 1.0
	for i in 10:
		d.set_pose("hurt", {"lean": -20})
		await wait(1)
	a.set_pose("slash", {"elem": 3, "echo": 3, "crouch": 6})
	sfx("swing3", 1.0)
	_arc(a, -140, 70, 30, _b20_elem_col(3))
	impact(a, d, true)
	shake = 10.0
	_b20_lightning(_mid(d))
	_burst(_mid(d), 12, _b20_elem_col(3), Color.WHITE, 140.0)
	await _stay_hurt(d, 16, {"crouch": 7, "lean": 16})
	await _crit_end(a, d)


# ---- the rune knight ----

## One rune's strokes, in a 2x3 box (y down), by id: the varangian's letters.
func _b20_rune_strokes(id: int) -> Array:
	return [
		[[0, -1.5, 0, 1.5], [-0.8, -0.7, 0.8, 0.7], [0.8, -0.7, -0.8, 0.7]],
		[[0, -1.5, 0, 1.5], [-0.7, -0.4, 0.7, 0.4]],
		[[-0.2, -1.5, -0.2, 1.5], [-0.2, -1.5, 0.8, -0.5]],
		[[-0.4, -1.5, -0.4, 1.5], [-0.4, -0.3, 0.8, -1.3], [-0.4, 0.7, 0.8, -0.3]],
		[[0, -1.5, 0, 1.5], [0, -1.5, -0.8, -0.5], [0, -1.5, 0.8, -0.5]],
		[[0, -1.5, 0, 1.5], [0.7, -0.4, -0.7, 0.4]]][id % 6]


## A rune at p, s px a unit, laid flat on the ground if "flat" (squashed), glowing c.
func _b20_rune(L: CanvasItem, p: Vector2, id: int, s: float, flat: bool, c: Color, a: float) -> void:
	var sy := 0.35 if flat else 1.0
	for l: Array in _b20_rune_strokes(id):
		var q0 := p + Vector2(l[0] * s, l[1] * s * sy)
		var q1 := p + Vector2(l[2] * s, l[3] * s * sy)
		L.draw_line(q0, q1, Color(c, 0.35 * a), 3.4)
		L.draw_line(q0, q1, Color(c.lightened(0.5), a), 1.0)


## Runes cut along the ground from e.p to e.q, as far as "k" (0 to 1).
func _draw_b20_runetrail(L: CanvasItem, e: Dictionary) -> void:
	var a := clampf(e["life"], 0.0, 1.0)
	var p: Vector2 = e["p"]
	var q: Vector2 = e["q"]
	var n := maxi(1, int(absf(q.x - p.x) / 10.0))
	for i in n:
		var t := (i + 0.5) / n
		if t > float(e["k"]):
			break
		_b20_rune(L, p.lerp(q, t), i * 5 + 1, 3.0, true, Color(0.5, 0.85, 1.0), a)


## A ring of runes on the ground round e.p, "r" across, and a pillar of light over it as
## high as "pillar" (0 to 1).
func _draw_b20_runering(L: CanvasItem, e: Dictionary) -> void:
	var a := clampf(e["life"], 0.0, 1.0)
	var p: Vector2 = e["p"]
	var r: float = e["r"]
	var c := Color(0.5, 0.85, 1.0)
	L.draw_set_transform(p, 0.0, Vector2(1, 0.3))
	L.draw_arc(Vector2.ZERO, r, 0.0, TAU, 40, Color(c, 0.5 * a), 2.0)
	L.draw_arc(Vector2.ZERO, r * 0.72, 0.0, TAU, 40, Color(c, 0.4 * a), 1.0)
	L.draw_set_transform(Vector2.ZERO)
	for i in 6:
		var t := i * TAU / 6.0 + float(e["age"]) * 0.8
		_b20_rune(L, p + Vector2(cos(t) * r * 0.86, sin(t) * r * 0.86 * 0.3), i, 2.6, true, c, a)
	var pl: float = e["pillar"]
	if pl > 0.0:
		var hgt := 90.0 * pl
		L.draw_rect(Rect2(p.x - r * 0.8, p.y - hgt, r * 1.6, hgt), Color(c, 0.25 * a))
		L.draw_rect(Rect2(p.x - r * 0.4, p.y - hgt, r * 0.8, hgt), Color(0.85, 0.97, 1.0, 0.5 * a))


## Rune knight far critical: he drives his greatsword's point into the earth and runes run
## along the ground from it to the foe and ring them round; light bursts up out of the ring,
## and he charges through the glare and cleaves upward.
func anim_rune_circle(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("plunge", {"glow": 1.0, "crouch": 6, "arm": 70, "sword": 88})
	sfx("thud", 0.7)
	shake = 4.0
	_dust(a.position + Vector2(dir * 14, 0))
	await wait(6)
	var p0 := Vector2(a.position.x + dir * 16.0, GROUND + 2.0)
	var p1 := Vector2(d.position.x - dir * 14.0, GROUND + 2.0)
	var trail := _custom_back(_draw_b20_runetrail, p0, {"q": p1, "k": 0.0})
	sfx("shine", 0.8)
	for i in 12:
		trail["k"] = (i + 1) / 12.0
		await wait(1)
	var ring := _custom_back(_draw_b20_runering, Vector2(d.position.x, GROUND + 2.0), {"r": 18.0 + d.front_pad * 0.5, "pillar": 0.0})
	sfx("cast", 0.8)
	await wait(6)
	for i in 6:
		ring["pillar"] = (i + 1) / 6.0
		await wait(1)
	_light_hit(a, d)
	flash = 0.25
	d.reacting = true
	d.set_pose("hurt", {"lean": -10, "nod": -20})
	trail["fade"] = 3.0
	var stop := clampf(d.position.x - dir * (_reach(a, d) - 4.0), 16.0, W - 16.0)
	a.trail = true
	var k := 0
	while absf(stop - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, stop, 8.0)
		a.set_pose("run" if (k / 3) % 2 == 0 else "run2", {"glow": 1.0})
		d.set_pose("hurt", {"lean": -10, "nod": -20})
		k += 1
		await wait(1)
	a.trail = false
	a.set_pose("lowwind", {"glow": 1.0})
	await wait(4)
	a.set_pose("slash_up", {"glow": 1.0, "echo": 3})
	sfx("swing3", 0.8)
	_arc(a, 90, -90, 32, Color(0.6, 0.9, 1.0))
	impact(a, d, true)
	ring["fade"] = 4.0
	shake = 10.0
	_burst(_mid(d), 14, Color(0.6, 0.9, 1.0), Color.WHITE, 150.0)
	await _skid(d, dir * (6.0 if _hefty(d) else 18.0), 14, {"lean": -28})
	await _crit_end(a, d)


## Rune knight close critical: three strokes of the greatsword cut a rune in the air on the
## foe, stroke by stroke, the way the varangian cuts his with an axe; then it blazes and
## bursts.
func anim_bind_rune(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var stop := clampf(d.position.x - dir * (_reach(a, d) - 6.0), 16.0, W - 16.0)
	if absf(stop - a.position.x) > 2.0:
		await _run_to(a, stop, 6.0)
	var rune := {"type": "axerune", "id": 0, "p": _mid(d) + Vector2(-dir * 2, -2), "draw": 0.0, "hot": 0.0, "s": 1.8, "life": 1.0, "age": 0.0}
	fx.append(rune)
	var cuts := [["windup", "slash", -120.0, 60.0], ["lowwind", "slash_up", 70.0, -80.0], ["windup", "slash", -150.0, 80.0]]
	for c in 3:
		var cut: Array = cuts[c]
		a.set_pose(cut[0], {"glow": 0.4 + c * 0.3})
		await wait(4)
		a.set_pose(cut[1], {"glow": 0.4 + c * 0.3, "echo": 1})
		sfx("swing", 1.1 + c * 0.1)
		_arc(a, cut[2], cut[3], 28, Color(1.0, 0.6, 0.3))
		rune["draw"] = (c + 1) / 3.0
		if c < 2:
			_light_hit(a, d)
			d.reacting = true
			d.set_pose("hurt", {"lean": -12 - c * 6})
		await wait(6 if c < 2 else 2)
	a.set_pose("crit_ready", {"glow": 1.0})
	a.glint = 1.0
	sfx("charge", 1.2, -4.0)
	for i in 12:
		rune["hot"] = (i + 1) / 12.0
		d.set_pose("hurt", {"lean": -18})
		await wait(1)
	sfx("boom", 1.1)
	impact(a, d, true)
	rune["life"] = 0.0
	shake = 11.0
	flash = 0.3
	_burst(rune["p"], 18, Color(1.0, 0.55, 0.2), Color(1.0, 0.9, 0.6), 160.0)
	await _skid(d, dir * (6.0 if _hefty(d) else 20.0), 14, {"lean": -26})
	a.set_pose("ready")
	await _crit_end(a, d)


# ---- the archers (ranger, hunter, trapper) ----

## A plain arrow in flight at e.p, pointing along e.dir: a wooden shaft, a steel head and
## fletching in "col"; "s" scales it.
func _draw_b20_arrow(L: CanvasItem, e: Dictionary) -> void:
	var a := clampf(e["life"], 0.0, 1.0)
	if a <= 0.0:
		return
	var p: Vector2 = e["p"]
	var d: Vector2 = e["dir"]
	var s: float = e.get("s", 1.0)
	var c: Color = e["col"]
	var n := Vector2(-d.y, d.x)
	L.draw_line(p - d * 13.0 * s, p, Color(0.62, 0.44, 0.24, a), maxf(1.0, s))
	L.draw_colored_polygon(PackedVector2Array([p + n * 1.6 * s, p + d * 3.4 * s, p - n * 1.6 * s]), Color(0.85, 0.88, 0.92, a))
	for k: float in [-1.0, 1.0]:
		L.draw_line(p - d * 13.0 * s, p - d * 9.5 * s + n * k * 2.0 * s, Color(c, a), 1.2)


## An arrow from a's bow to "to" over "frames", arcing "arc" px up; returns it.
func _b20_loose(a: Fighter, to: Vector2, frames: int, arc: float, s := 1.0) -> Dictionary:
	var p0 := _whip_tip(a)
	var ar := _custom(_draw_b20_arrow, p0, {"dir": (to - p0).normalized(), "s": s, "col": a.pal["fletch"]})
	var prev := p0
	for i in frames:
		var k := (i + 1.0) / frames
		var q := p0.lerp(to, k) + Vector2(0, -sin(k * PI) * arc)
		ar["dir"] = (q - prev).normalized()
		ar["p"] = q
		prev = q
		await wait(1)
	return ar


## The batch 20 archers' shot: draw, aim, loose one arrow. A miss flies past.
func _b20_shot(a: Fighter, d: Fighter, outcome: String) -> void:
	if outcome == "crit":
		await _ranged_crit(a, d)
		return
	var dir := a.facing
	a.set_pose("aim")
	await wait(10)
	a.set_pose("aim", {"draw": 0.0, "nock": false})
	sfx("arrow")
	var to := _mid(d) + Vector2(-dir * 4, 0)
	if outcome == "miss":
		_dodge(d, _away(a, d))
		to = Vector2(clampf(d.position.x + dir * 70.0, -20.0, W + 20.0), to.y)
	var frames := maxi(8, int(absf(to.x - a.position.x) / 10.0))
	var ar: Dictionary = await _b20_loose(a, to, frames, 5.0)
	ar["fade"] = 6.0
	if outcome != "miss":
		impact(a, d, false)
	await wait(12)
	a.set_pose("ready")
	await wait(4)


# ---- the ranger ----

## Ranger far critical: he looses arrow after arrow high into the sky, and they come down
## together on the foe in a dark rain, the last one striking home hardest.
func anim_arrow_rain(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var up := {"arm": -55, "sword": -55, "lean": -10}
	for i in 5:
		a.set_pose("aim", up)
		await wait(4)
		var p0 := _whip_tip(a)
		var ar := _custom(_draw_b20_arrow, p0, {"dir": Vector2(dir, -1.6).normalized(), "col": a.pal["fletch"], "fade": 2.0})
		a.set_pose("aim", {"arm": -55, "sword": -55, "lean": -10, "draw": 0.0, "nock": false})
		sfx("arrow", 1.1 + i * 0.05)
		for j in 3:
			ar["p"] = Vector2(ar["p"]) + Vector2(dir * 1.5, -5.0) * 3.0
			await wait(1)
		ar["life"] = 0.0
	a.set_pose("aim", {"arm": -20, "sword": -20, "draw": 0.0, "nock": false})
	await wait(8)
	var target := _mid(d)
	var fall: Array = []
	for i in 9:
		var at := Vector2(target.x + rng.randf_range(-12, 12) - dir * 20.0, target.y - 110.0 - i * 12.0)
		fall.append(_custom(_draw_b20_arrow, at, {"dir": Vector2(dir * 0.2, 1).normalized(), "col": a.pal["fletch"], "s": 1.1}))
	var landed := 0
	for f in 40:
		for i in fall.size():
			var ar: Dictionary = fall[i]
			if ar.has("fade"):
				continue
			var p: Vector2 = ar["p"]
			p += Vector2(ar["dir"]) * 11.0
			ar["p"] = p
			if p.y >= target.y - 6.0 + (i % 3) * 5.0:
				ar["fade"] = 4.0
				landed += 1
				if landed < 9:
					if landed % 3 == 1:
						_light_hit(a, d)
					d.reacting = true
					d.set_pose("hurt", {"lean": -10 - (landed % 3) * 4, "crouch": 5})
				else:
					impact(a, d, true)
					shake = 8.0
		if landed >= 9:
			break
		await wait(1)
	if landed < 9:
		impact(a, d, true)
	_dust(d.position)
	await _stay_hurt(d, 16, {"crouch": 7, "lean": -16})
	a.set_pose("ready")
	await _crit_end(a, d)


## An arrow from a's bow to "to" in "frames", then a light hit on d; it runs on its own
## (don't await it).
func _b20_quick_arrow(a: Fighter, d: Fighter, to: Vector2, frames: int) -> void:
	var ar: Dictionary = await _b20_loose(a, to, frames, 0.0)
	ar["fade"] = 6.0
	_light_hit(a, d)
	d.reacting = true
	d.set_pose("hurt", {"lean": -14})


## Ranger close critical: he springs back out of reach, looses one arrow in mid-air, lands
## on one knee and puts the second straight after it.
func anim_tumble_shot(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var xs := a.position.x
	var x1 := clampf(xs - dir * 34.0, 16.0, W - 16.0)
	sfx("whoosh", 1.3)
	for i in 14:
		var f := (i + 1) / 14.0
		a.position = Vector2(lerpf(xs, x1, f), GROUND - sin(f * PI) * 24.0)
		a.set_pose("aim", {"lean": -24, "crouch": 0, "stance": 4, "kick": 0.3, "kang": 40.0, "draw": 1.0 if i < 6 else 0.0, "nock": i < 6})
		if i == 6:
			sfx("arrow", 1.2)
			_b20_quick_arrow(a, d, _mid(d), 7)
		await wait(1)
	a.position.y = GROUND
	_dust(a.position)
	a.set_pose("aim", {"crouch": 8, "stance": 10, "lean": 4})
	a.glint = 1.0
	for i in 10:
		d.reacting = true
		d.set_pose("hurt", {"lean": -14})
		await wait(1)
	a.set_pose("aim", {"crouch": 8, "stance": 10, "lean": 4, "draw": 0.0, "nock": false})
	sfx("arrow", 0.9)
	var ar: Dictionary = await _b20_loose(a, _mid(d) + Vector2(-dir * 4, 0), 6, 0.0, 1.3)
	ar["fade"] = 6.0
	impact(a, d, true)
	shake = 8.0
	_sparks(_mid(d), dir, 8)
	await _skid(d, dir * (4.0 if _hefty(d) else 14.0), 12, {"lean": -24})
	a.set_pose("ready")
	await _crit_end(a, d)


# ---- the hunter ----

## The hunter's falcon in flight at e.p, facing "dir": wings beating, or folded back in a
## stoop if "stoop"; "talons" shows its feet reaching.
func _draw_b20_falcon(L: CanvasItem, e: Dictionary) -> void:
	var a := clampf(e["life"], 0.0, 1.0)
	var p: Vector2 = e["p"]
	var f: float = e["dir"]
	var tilt: float = e.get("tilt", 0.0)
	var P := func(x: float, y: float) -> Vector2: return p + Vector2(x * f, y).rotated(tilt * f)
	var slate := Color(0.54, 0.38, 0.22, a)
	var dark := Color(0.29, 0.19, 0.13, a)
	var ink := Color(0.08, 0.08, 0.1, a)
	var gold := Color(0.95, 0.75, 0.2, a)
	var beat := sin(float(e["age"]) * 22.0)
	var wing: Array
	if e.get("stoop", false):
		wing = [P.call(2, -1), P.call(-8, -3), P.call(-12, 0), P.call(-2, 1)]
	else:
		wing = [P.call(3, -1), P.call(-2, -8.0 * beat - 2.0), P.call(-9, -9.0 * beat - 1.0), P.call(-4, 1)]
	var body := [P.call(6, -1.5), P.call(4, -3), P.call(-3, -2), P.call(-9, -1), P.call(-10, 1.5), P.call(-3, 2), P.call(4, 1.5)]
	for pts: Array in [body, wing]:
		var ctr := Vector2.ZERO
		for q: Vector2 in pts:
			ctr += q
		ctr /= pts.size()
		var out := PackedVector2Array()
		for q: Vector2 in pts:
			out.append(q + (q - ctr).normalized() * 0.9)
		L.draw_colored_polygon(out, ink)
	L.draw_colored_polygon(PackedVector2Array(body), slate)
	L.draw_colored_polygon(PackedVector2Array(wing), dark)
	L.draw_circle(P.call(5, -2), 2.0, dark)
	L.draw_colored_polygon(PackedVector2Array([P.call(6.6, -2.6), P.call(8.6, -1.6), P.call(6.6, -0.8)]), gold)
	L.draw_circle(P.call(5.6, -2.4), 0.6, gold)
	if e.get("talons", false):
		L.draw_line(P.call(1, 1.5), P.call(3, 4.5), gold, 1.0)
		L.draw_line(P.call(-1, 1.5), P.call(1, 4.5), gold, 1.0)


## Hunter far critical: he raises his gauntlet and his falcon is off his shoulder, climbing
## out of sight; it stoops out of the sky onto the foe's face, and while they claw at it he
## draws and shoots. The bird comes back to his shoulder.
func anim_falcon_stoop(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var perch := a.position + Vector2(-dir * 4, -30)
	a.set_pose("crit_ready", {"nofalcon": true})
	sfx("wind", 1.4, -4.0)
	var bird := _custom(_draw_b20_falcon, perch, {"dir": float(dir), "tilt": -0.6})
	for i in 14:
		bird["p"] = perch.lerp(perch + Vector2(dir * 30, -90), (i + 1) / 14.0)
		await wait(1)
	bird["p"] = Vector2(-60.0, -60.0)
	a.set_pose("aim", {"nofalcon": true})
	await wait(6)
	var top := Vector2(d.position.x - dir * 50.0, -20.0)
	var face := d.position + Vector2(0, -26.0 - _tall(d))
	bird["stoop"] = true
	bird["tilt"] = 0.9
	sfx("whoosh", 0.8, 4.0)
	for i in 10:
		bird["p"] = top.lerp(face, (i + 1) / 10.0)
		await wait(1)
	bird["stoop"] = false
	bird["talons"] = true
	bird["tilt"] = -0.3
	_light_hit(a, d)
	d.reacting = true
	for i in 14:
		bird["p"] = face + Vector2(sin(i * 1.3) * 4.0, cos(i * 1.7) * 3.0 - 2.0)
		d.set_pose("hurt", {"lean": -12 + (i % 3) * 6, "nod": -20, "arm": -60 + (i % 2) * 30})
		if i % 4 == 0:
			fx.append({"type": "spark", "p": face, "v": Vector2(rng.randf_range(-50, 50), -rng.randf_range(10, 50)), "col": Color(0.54, 0.38, 0.22), "life": 1.0, "age": 0.0})
		if i == 6:
			a.glint = 1.0
		await wait(1)
	a.set_pose("aim", {"nofalcon": true, "draw": 0.0, "nock": false})
	sfx("arrow", 0.9)
	var p0: Vector2 = bird["p"]
	bird["talons"] = false
	bird["dir"] = float(-dir)
	bird["tilt"] = -0.5
	var ar: Dictionary = await _b20_loose(a, _mid(d) + Vector2(-dir * 4, 2), maxi(6, int(absf(d.position.x - a.position.x) / 14.0)), 2.0, 1.2)
	ar["fade"] = 6.0
	impact(a, d, true)
	shake = 8.0
	var home := a.position + Vector2(-dir * 4, -30)
	var from: Vector2 = bird["p"]
	if from.distance_to(p0) < 1.0:
		from = p0
	for i in 16:
		var f := (i + 1) / 16.0
		bird["p"] = from.lerp(home, f) + Vector2(0, -sin(f * PI) * 26.0)
		if i == 12:
			bird["dir"] = float(dir)
		d.reacting = true
		d.set_pose("hurt", {"lean": -24, "crouch": 5})
		await wait(1)
	bird["life"] = 0.0
	a.set_pose("ready")
	await _crit_end(a, d)


## Hunter close critical: he drops into a crouch, the broad hunting knife already out in his
## rear hand, opens the foe up with a slash and drives it in.
func anim_hunting_knife(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var stop := clampf(d.position.x - dir * (REACH - 6.0 + d.front_pad), 16.0, W - 16.0)
	if absf(stop - a.position.x) > 2.0:
		await _run_to(a, stop, 7.0, {"knife": true, "arm2": 160})
	a.set_pose("crouch_low", {"knife": true, "arm": 80, "sword": 90, "arm2": -150, "draw": 0.0})
	await wait(6)
	a.set_pose("slash", {"knife": true, "arm": 100, "sword": 100, "arm2": 30, "draw": 0.0, "echo": 1})
	sfx("swing", 1.3)
	_light_hit(a, d)
	d.reacting = true
	d.set_pose("hurt", {"lean": -16})
	await wait(5)
	a.set_pose("windup", {"knife": true, "arm": 100, "sword": 100, "arm2": 190, "draw": 0.0})
	a.glint = 1.0
	for i in 10:
		d.set_pose("hurt", {"lean": -16})
		await wait(1)
	a.set_pose("thrust", {"knife": true, "arm": 110, "sword": 100, "arm2": 2, "draw": 0.0, "echo": 2, "crouch": 6})
	sfx("swing3", 1.2)
	impact(a, d, true)
	shake = 9.0
	_sparks(_mid(d), dir, 8)
	await _stay_hurt(d, 16, {"crouch": 7, "lean": 18})
	a.set_pose("ready")
	await _crit_end(a, d)


# ---- the trapper ----

## Trapper far critical: he slings the iron trap off his belt; it skids over the ground under
## the foe's feet and bites shut on their leg (the hobgoblin's trap), and he shoots them
## where they stand.
func anim_leghold(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	a.set_pose("windup", {"arm2": -120, "draw": 0.0, "nock": false})
	await wait(8)
	a.set_pose("slash", {"arm2": 20, "draw": 0.0, "nock": false, "notrap": true})
	sfx("throw", 0.9)
	var p0 := a.position + Vector2(dir * 8, -6)
	var to := Vector2(d.position.x - dir * 2.0, GROUND)
	var trap := {"type": "jawtrap", "p": p0, "open": 1.0, "s": 6.0, "life": 1.0, "age": 0.0}
	fx.append(trap)
	var n := maxi(10, int(absf(to.x - p0.x) / 9.0))
	for i in n:
		var f := (i + 1.0) / n
		trap["p"] = p0.lerp(to, f) + Vector2(0, -sin(minf(f * 2.0, 1.0) * PI) * 10.0 * (1.0 - f))
		if f > 0.5 and i % 3 == 0:
			_dust(trap["p"])
		await wait(1)
	a.set_pose("aim", {"notrap": true})
	for i in 4:
		trap["open"] = 1.0 - (i + 1) / 4.0
		await wait(1)
	sfx("thud", 1.4)
	_light_hit(a, d)
	_sparks(to + Vector2(0, -4), -dir, 5)
	d.reacting = true
	shake = 4.0
	a.glint = 1.0
	for i in 12:
		d.set_pose("hurt", {"lean": 14, "crouch": 7})
		await wait(1)
	a.set_pose("aim", {"notrap": true, "draw": 0.0, "nock": false})
	sfx("arrow", 0.9)
	var ar: Dictionary = await _b20_loose(a, _mid(d) + Vector2(-dir * 4, 6), maxi(6, int(absf(d.position.x - a.position.x) / 12.0)), 3.0, 1.2)
	ar["fade"] = 6.0
	impact(a, d, true)
	shake = 8.0
	await _stay_hurt(d, 16, {"crouch": 8, "lean": 20})
	trap["life"] = 0.0
	a.set_pose("ready")
	await _crit_end(a, d)


## A snare line from e.p (his hand) to a noose round e.q (the foe's ankle): it sags until
## "taut" is 1.
func _draw_b20_snare(L: CanvasItem, e: Dictionary) -> void:
	var a := clampf(e["life"], 0.0, 1.0)
	var p: Vector2 = e["p"]
	var q: Vector2 = e["q"]
	var t: float = e["taut"]
	var pts := PackedVector2Array()
	for i in 13:
		var k := i / 12.0
		pts.append(p.lerp(q, k) + Vector2(0, sin(k * PI) * 10.0 * (1.0 - t)))
	L.draw_polyline(pts, Color(0.2, 0.14, 0.08, a), 2.2)
	L.draw_polyline(pts, Color(0.78, 0.66, 0.44, a), 1.0)
	L.draw_arc(q + Vector2(0, -1), 3.0, 0.0, TAU, 12, Color(0.2, 0.14, 0.08, a), 2.2)
	L.draw_arc(q + Vector2(0, -1), 3.0, 0.0, TAU, 12, Color(0.78, 0.66, 0.44, a), 1.0)


## Trapper close critical: a line he had laid in the grass jerks tight round the foe's ankle
## as he hauls on it, and they go down; he puts an arrow into them where they fall.
func anim_snare_line(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var ank := Vector2(d.position.x - dir * 2.0, GROUND - 2.0)
	a.set_pose("crouch_low", {"arm2": 20, "draw": 0.0, "nock": false})
	await wait(4)
	var line := _custom(_draw_b20_snare, a.position + Vector2(dir * 2, -8), {"q": ank, "taut": 0.0})
	await wait(6)
	sfx("whoosh", 1.4)
	a.set_pose("dodge", {"arm2": 170, "draw": 0.0, "nock": false, "lean": -26})
	line["p"] = a.position + Vector2(-dir * 4, -14)
	for i in 4:
		line["taut"] = (i + 1) / 4.0
		await wait(1)
	_light_hit(a, d)
	d.reacting = true
	var down := not _hefty(d)
	for i in 8:
		var f := (i + 1) / 8.0
		d.set_pose("hurt", {"lean": lerpf(-10.0, -40.0 if down else -20.0, f), "crouch": lerpf(3.0, 7.0, f)})
		line["q"] = ank + Vector2(-dir * f * 4.0, -f * (4.0 if down else 1.0))
		await wait(1)
	sfx("thud", 0.8)
	_dust(d.position)
	shake = 4.0
	line["fade"] = 4.0
	a.set_pose("aim", {"crouch": 6, "arm": 16, "sword": 16})
	a.glint = 1.0
	for i in 10:
		d.set_pose("hurt", {"lean": -40.0 if down else -20.0, "crouch": 7})
		await wait(1)
	a.set_pose("aim", {"crouch": 6, "arm": 16, "sword": 16, "draw": 0.0, "nock": false})
	sfx("arrow", 0.9)
	var ar: Dictionary = await _b20_loose(a, d.position + Vector2(-dir * 2, -12.0 - _tall(d) * 0.4), 6, 0.0, 1.2)
	ar["fade"] = 6.0
	impact(a, d, true)
	shake = 8.0
	await _stay_hurt(d, 16, {"lean": -40.0 if down else -22.0, "crouch": 7})
	a.set_pose("ready")
	await _crit_end(a, d)


# ---- the thief ----

## Thief far critical: a dash too quick to follow carries him past the foe with a cut on the
## way, their purse bursting in a spray of coins; he turns with it in his hand and puts the
## dirk in their back.
func anim_cutpurse(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_dash")
	await wait(4)
	var past := _far_side(d, dir, 26.0 + d.front_pad)
	var side := 1 if past > d.position.x else -1
	a.trail = true
	var cut := false
	var x0 := a.position.x
	var n := maxi(6, int(absf(past - x0) / 14.0))
	sfx("whoosh", 1.3, 3.0)
	for i in n:
		a.position.x = lerpf(x0, past, (i + 1.0) / n)
		a.set_pose("through")
		if not cut and side * (a.position.x - d.position.x) > 0.0:
			cut = true
			_light_hit(a, d)
			sfx("coin", 1.2)
			for j in 10:
				fx.append({"type": "spark", "p": _mid(d), "v": Vector2(rng.randf_range(-70, 70), -rng.randf_range(40, 140)), "col": Color(1.0, 0.85, 0.3), "life": 1.0, "age": 0.0})
			d.reacting = true
			d.set_pose("hurt", {"lean": -16})
		await wait(1)
	a.trail = false
	if not cut:
		_light_hit(a, d)
		d.reacting = true
	a.facing = 1 if d.position.x > a.position.x else -1
	a.set_pose("ready", {"coin": true})
	_dust(a.position)
	a.glint = 1.0
	for i in 12:
		d.set_pose("hurt", {"lean": -16})
		await wait(1)
	var stop := clampf(d.position.x - a.facing * (_reach(a, d) - 6.0), 16.0, W - 16.0)
	if absf(stop - a.position.x) > 2.0:
		await _run_to(a, stop, 7.0, {"coin": true})
	a.set_pose("thrust", {"coin": true, "echo": 2})
	sfx("swing3", 1.3)
	impact(a, d, true)
	shake = 8.0
	_sparks(_mid(d), a.facing, 8)
	await _skid(d, a.facing * (4.0 if _hefty(d) else 14.0), 12, {"lean": 22, "crouch": 5})
	await _crit_end(a, d)


## A puff of smoke round p, n balls of it.
func _b20_smoke(p: Vector2, n: int, r: float) -> void:
	for i in n:
		fx.append({"type": "puff", "p": p + Vector2(rng.randf_range(-r, r), rng.randf_range(-r, r * 0.4)),
			"v": Vector2(rng.randf_range(-18, 18), -rng.randf_range(4, 20)), "r": rng.randf_range(2.5, 4.5), "life": 1.0, "age": 0.0})


## A smoke pellet in flight at e.p.
func _draw_b20_pellet(L: CanvasItem, e: Dictionary) -> void:
	var a := clampf(e["life"], 0.0, 1.0)
	L.draw_circle(e["p"], 1.8, Color(0.1, 0.1, 0.12, a))
	L.draw_circle(e["p"], 1.0, Color(0.55, 0.55, 0.6, a))


## Thief close critical: a dirty trick. He flicks a smoke pellet into the foe's face, and
## while they reel, blinded, he slips in low: a cut, and the dirk driven home.
func anim_dirty_trick(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("windup", {"arm2": -60})
	await wait(5)
	a.set_pose("ready", {"arm2": 10, "lean": 26})
	sfx("throw", 1.4)
	var face := d.position + Vector2(0, -26.0 - _tall(d))
	var p0 := a.position + Vector2(dir * 4, -24)
	var pel := _custom(_draw_b20_pellet, p0)
	var n := maxi(5, int(absf(face.x - p0.x) / 12.0))
	for i in n:
		pel["p"] = p0.lerp(face, (i + 1.0) / n)
		await wait(1)
	pel["life"] = 0.0
	sfx("dark", 1.5, -4.0)
	_b20_smoke(face, 10, 7.0)
	_light_hit(a, d)
	d.reacting = true
	var stop := clampf(d.position.x - dir * (_reach(a, d) - 10.0), 16.0, W - 16.0)
	var k := 0
	while absf(stop - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, stop, 7.0)
		a.set_pose("crouch_low", {"stance": 10 if (k / 3) % 2 == 0 else 4})
		d.set_pose("hurt", {"lean": -8 + (k % 4) * 4, "arm": -70 + (k % 3) * 30, "nod": -20})
		k += 1
		await wait(1)
	a.set_pose("slash", {"crouch": 7, "echo": 1})
	sfx("swing", 1.4)
	_light_hit(a, d)
	d.set_pose("hurt", {"lean": -14, "nod": -20})
	await wait(5)
	a.set_pose("lowwind", {"crouch": 7})
	a.glint = 1.0
	await wait(6)
	a.set_pose("thrust", {"crouch": 6, "echo": 2, "sword": -10})
	sfx("swing3", 1.3)
	impact(a, d, true)
	shake = 8.0
	_sparks(_mid(d), dir, 8)
	await _stay_hurt(d, 16, {"crouch": 7, "lean": 20})
	a.set_pose("ready")
	await _crit_end(a, d)


## The thief's Abscond: he dashes a smoke bomb at his own feet, and when the smoke clears he
## is gone, a coin or two spinning on the ground where he stood.
func anim_smoke_bomb(a: Fighter, _d: Fighter) -> void:
	a.set_pose("crouch_low", {"arm2": 60})
	await wait(8)
	sfx("dark", 1.2)
	_b20_smoke(a.position + Vector2(0, -10), 16, 10.0)
	await wait(4)
	_b20_smoke(a.position + Vector2(0, -18), 10, 12.0)
	for i in 6:
		a.alpha = 1.0 - (i + 1) / 6.0
		await wait(1)
	a.alpha = 0.0
	sfx("coin", 1.3, -4.0)
	for i in 3:
		fx.append({"type": "spark", "p": a.position + Vector2(0, -4), "v": Vector2(rng.randf_range(-30, 30), -rng.randf_range(20, 50)), "col": Color(1.0, 0.85, 0.3), "life": 1.0, "age": 0.0})
	await wait(24)


# ---- Abscond exits of their own ----


## Phantom thief Abscond: a showman's bow, then a leap straight up out of the picture in a
## burst of cards. One calling card flutters down and settles where the thief stood.
func anim_curtain_call(a: Fighter, d: Fighter) -> void:
	await _face(a, d)
	a.set_pose("idle", {"lean": 24})  # the bow
	await wait(14)
	a.set_pose("crouch_low")
	await wait(4)
	sfx("whoosh", 1.2)
	_cards_burst(a.position + Vector2(0, -14), 8)
	_dust(a.position)
	a.set_pose("jump")
	a.trail = true
	var x := a.position.x
	var y0 := a.position.y
	for i in 10:
		a.position.y = lerpf(y0, -50.0, smoothstep(0.0, 1.0, (i + 1) / 10.0))
		await wait(1)
	a.trail = false
	a.alpha = 0.0
	a.position.y = y0
	# the calling card, left behind
	await wait(6)
	sfx("throw", 1.6, -8.0)
	var card := {"type": "card", "p": Vector2(x, -6.0), "v": Vector2.ZERO, "life": 1.0, "age": 0.0}
	fx.append(card)
	var n := 56
	for i in n:
		var f := (i + 1) / float(n)
		card["p"] = Vector2(x + sin(f * TAU * 1.5) * 10.0 * (1.0 - f), lerpf(-6.0, GROUND - 3.0, f))
		await wait(1)
	card["age"] = 0.0  # lying flat: cos(0) shows its face
	await wait(10)


## Sasquatch Abscond: he turns his back and ambles off the edge of the picture in long heavy
## strides. All that is left is a line of big footprints.
func anim_only_footprints(a: Fighter, d: Fighter) -> void:
	var dir := _away(d, a)
	a.set_pose("ready")
	await wait(8)
	a.facing = dir
	var end := -40.0 if dir < 0 else W + 40.0
	var k := 0
	while absf(end - a.position.x) > 1.0:
		a.position.x = move_toward(a.position.x, end, 2.6)
		a.set_pose("run" if (k / 10) % 2 == 0 else "run2", {"lean": 6})
		if k % 10 == 5 and a.position.x > 4.0 and a.position.x < W - 4.0:
			_custom_back(_draw_footprint, Vector2(a.position.x, GROUND + (1.0 if (k / 10) % 2 == 0 else -1.0)), {"dir": float(dir)})
			sfx("thud", 0.6, -8.0)
			shake = maxf(shake, 0.6)
		k += 1
		await wait(1)
	a.alpha = 0.0
	await wait(16)


## One big bare footprint pressed into the ground, toes towards "dir".
func _draw_footprint(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var dr := float(e["dir"])
	var c := Color(0.08, 0.05, 0.03, 0.6)
	var pts := PackedVector2Array()
	for i in 12:
		var t := TAU * i / 12.0
		pts.append(p + Vector2(cos(t) * 5.0 + dr * 0.8 * (1.0 if cos(t) * dr > 0.0 else 0.0), sin(t) * 1.8))
	L.draw_colored_polygon(pts, c)
	for j in 3:
		L.draw_rect(Rect2(p + Vector2(dr * 6.8 - 0.5, -2.0 + j * 1.4), Vector2(1.2, 1.2)), c)


## Sea serpent Abscond: it sinks under in a splash, and its wake runs away to the edge of the
## picture.
func anim_under_the_waves(a: Fighter, d: Fighter) -> void:
	var dir := _away(d, a)
	a.facing = dir
	a.set_pose("ready")
	await wait(6)
	sfx("water", 0.8)
	for i in 10:
		a.set_pose("dodge", {"dive": (i + 1) / 10.0})
		a.alpha = 1.0 - maxf(0.0, (i - 5) / 5.0)
		await wait(1)
	a.alpha = 0.0
	_splash(a.position + Vector2(0, -2), 8, 0)
	var x := a.position.x
	var end := -20.0 if dir < 0 else W + 20.0
	var k := 0
	while absf(end - x) > 1.0:
		x = move_toward(x, end, 5.0)
		if k % 3 == 0:
			_splash(Vector2(x, GROUND - 2.0), 2, -dir)
		k += 1
		await wait(1)
	await wait(16)




# ---- batch 21 ----

# ---- the scissor ----

## A pale crescent left in the air by the scissor's swing, centred on e.p, "r" across: its
## outer edge faces "dir", and "k" (0 to 1) is how much of it the blade has drawn so far.
func _draw_b21_crescent(L: CanvasItem, e: Dictionary) -> void:
	var a := clampf(e["life"], 0.0, 1.0)
	if a <= 0.0:
		return
	var c: Vector2 = e["p"]
	var r: float = e["r"]
	var dir: float = e["dir"]
	var k: float = e["k"]
	var n := maxi(2, int(16 * k))
	var outer := PackedVector2Array()
	var inner := PackedVector2Array()
	for i in n + 1:
		var t := deg_to_rad(-90.0 + 180.0 * k * i / n)
		outer.append(c + Vector2(dir * cos(t), sin(t)) * r)
		inner.append(c + Vector2(-dir * r * 0.45, 0) + Vector2(dir * cos(t), sin(t)) * r * 0.92)
	var pts := outer.duplicate()
	for i in range(inner.size() - 1, -1, -1):
		var q: Vector2 = inner[i]
		if (q - c).length() < r:
			pts.append(q)
	if pts.size() >= 3:
		L.draw_colored_polygon(pts, Color(1.0, 0.95, 0.8, 0.55 * a))
	L.draw_polyline(outer, Color(1.0, 1.0, 1.0, a), 1.5)


## Scissor far critical: a charge across the sand, then one great round swing of the arm
## blade over his head and down through the foe, which leaves a pale crescent hanging where
## it passed.
func anim_crescent_reap(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.trail = true
	await _run_to(a, clampf(d.position.x - dir * (_reach(a, d) - 4.0), 16.0, W - 16.0), 7.0)
	a.trail = false
	a.set_pose("windup", {"arm": -150, "lean": -10})
	sfx("armor", 0.8)
	a.glint = 1.0
	await wait(10)
	var c := _mid(d) + Vector2(-dir * 4.0, -2.0)
	var moon := _custom(_draw_b21_crescent, c, {"dir": float(dir), "k": 0.0, "r": 22.0 + _tall(d) * 0.4})
	sfx("swing3", 0.8)
	for i in 6:
		var f := (i + 1) / 6.0
		moon["k"] = f
		a.set_pose("slash", {"arm": lerpf(-150.0, 60.0, f), "lean": 20.0 + i * 2.0, "echo": 1})
		await wait(1)
	impact(a, d, true)
	shake = 9.0
	_sparks(c, dir, 8)
	await _stay_hurt(d, 20, {"lean": -20, "crouch": 5})
	moon["fade"] = 6.0
	await _skid(d, dir * (4.0 if _hefty(d) else 12.0), 10, {"lean": -22})
	await _crit_end(a, d)


## Scissor close critical: no quarter. A punch with the steel tube rocks the foe, he raises
## the crescent high over them and holds it there, and brings it down.
func anim_sine_missione(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var stop := clampf(d.position.x - dir * (_reach(a, d) - 8.0), 16.0, W - 16.0)
	if absf(stop - a.position.x) > 2.0:
		await _run_to(a, stop, 6.0)
	a.set_pose("thrust_wind")
	await wait(5)
	a.set_pose("thrust", {"arm": -4, "echo": 1})
	sfx("thud", 1.1)
	_light_hit(a, d)
	d.reacting = true
	await _skid(d, dir * (2.0 if _hefty(d) else 5.0), 5, {"lean": -18, "nod": -14})
	d.reacting = true
	a.set_pose("windup", {"arm": -100, "lean": -10, "crouch": 2})
	sfx("armor", 1.0)
	for i in 16:
		if i == 6:
			a.glint = 1.0
		d.set_pose("hurt", {"lean": -14, "crouch": 4})
		await wait(1)
	a.set_pose("slash", {"arm": 70, "lean": 30, "crouch": 6, "echo": 2})
	sfx("swing3", 0.9)
	_arc(a, -100, 70, 26, Color(1.0, 0.85, 0.6))
	impact(a, d, true)
	shake = 10.0
	_sparks(_mid(d), dir, 10)
	await _stay_hurt(d, 18, {"crouch": 8, "lean": 18})
	await _crit_end(a, d)


# ---- the chef ----

## Chef far critical: a splash of brandy in the pan and it goes up in a column of fire; he
## runs in with it blazing and swings the burning pan into the foe.
func anim_flambe(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready", {"arm2": -20})
	var pan := a.position + Vector2(dir * 13.0, -24.0)
	for i in 3:
		fx.append({"type": "spark", "p": pan + Vector2(-dir * 4.0, -10.0 - i * 3.0), "v": Vector2(dir * 20.0, 60.0), "col": Color(0.85, 0.55, 0.25), "life": 0.3, "age": 0.0})
	sfx("water", 1.5, -6.0)
	await wait(6)
	sfx("fire", 1.0)
	for i in 16:
		a.set_pose("crit_ready", {"arm2": -20, "flame": minf(1.0, (i + 1) / 4.0) * (1.6 if i < 8 else 1.0)})
		if i % 3 == 0:
			_embers(pan + Vector2(0, -10), 3, 6.0)
		await wait(1)
	a.trail = true
	var stop := clampf(d.position.x - dir * (_reach(a, d) - 2.0), 16.0, W - 16.0)
	await _run_to(a, stop, 7.0, {"arm2": -10, "flame": 1.0})
	a.trail = false
	a.set_pose("windup", {"arm2": -110, "flame": 1.0})
	await wait(4)
	a.set_pose("slash", {"arm2": 20, "flame": 0.6, "lean": 26, "echo": 2})
	sfx("armor", 1.5)
	impact(a, d, true)
	shake = 9.0
	_burst(_mid(d), 16, Color(1.0, 0.5, 0.15), Color(1.0, 0.9, 0.5), 140.0)
	await _skid(d, dir * (4.0 if _hefty(d) else 14.0), 12, {"lean": -24})
	a.set_pose("ready")
	await _crit_end(a, d)


## Chef close critical: chop, chop, chop, chop with the cleaver, fast as he would at the board,
## and then the pan, flat, with a clang.
func anim_julienne(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var stop := clampf(d.position.x - dir * (_reach(a, d) - 8.0), 16.0, W - 16.0)
	if absf(stop - a.position.x) > 2.0:
		await _run_to(a, stop, 6.0)
	for i in 4:
		a.set_pose("windup", {"arm": -80, "sword": -110, "lean": 4})
		await wait(3)
		a.set_pose("slash", {"arm": 50, "sword": 80, "lean": 22, "echo": 1})
		sfx("swing", 1.4 + i * 0.1)
		_sparks(_mid(d) + Vector2(-dir * 3.0, -4.0 + i * 3.0), dir, 2)
		if i % 2 == 0:
			_light_hit(a, d)
		d.reacting = true
		d.set_pose("hurt", {"lean": -8 - i * 3})
		await wait(4)
	a.set_pose("windup", {"arm2": -130, "lean": -8})
	a.glint = 1.0
	await wait(8)
	a.set_pose("slash", {"arm2": 10, "lean": 28, "crouch": 5, "echo": 2})
	sfx("armor", 1.7)
	impact(a, d, true)
	shake = 10.0
	_sparks(_mid(d) + Vector2(0, -8), dir, 10)
	await _stay_hurt(d, 18, {"lean": -26, "nod": -24, "crouch": 4})
	await _crit_end(a, d)


# ---- the seamstress ----

## A dressmaker's pin in flight at e.p, pointing along e.dir: a steel shank, a red head.
func _draw_b21_pin(L: CanvasItem, e: Dictionary) -> void:
	var a := clampf(e["life"], 0.0, 1.0)
	if a <= 0.0:
		return
	var p: Vector2 = e["p"]
	var d: Vector2 = e["dir"]
	L.draw_line(p - d * 6.0, p, Color(0.85, 0.9, 0.95, a), 1.0)
	L.draw_circle(p - d * 6.0, 1.2, Color(e["col"], a))


## Seamstress far critical: a fan of pins from between her fingers pins the foe where they
## stand, and she is across the floor with the shears round them before they can pull free.
func anim_pinned(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("thrust", {"arm2": -20, "open": 0.0})
	sfx("throw", 1.4)
	var p0 := a.position + Vector2(dir * 8.0, -20.0)
	var pins: Array = []
	var ends: Array = []
	for i in 5:
		var to := d.position + Vector2(-dir * 4.0, -6.0 - i * 6.0 - _tall(d) * 0.5)
		pins.append(_custom(_draw_b21_pin, p0, {"dir": (to - p0).normalized(), "col": a.pal["cushion"]}))
		ends.append(to)
	var frames := maxi(8, int(absf(d.position.x - a.position.x) / 12.0))
	for i in frames:
		var f := (i + 1.0) / frames
		for j in 5:
			var e: Dictionary = pins[j]
			e["p"] = p0.lerp(ends[j], clampf(f * (1.0 + j * 0.08), 0.0, 1.0))
		await wait(1)
	_light_hit(a, d)
	d.reacting = true
	d.set_pose("hurt", {"lean": -6, "crouch": 2})
	sfx("click", 1.8)
	a.set_pose("crit_dash", {"open": 1.0})
	a.trail = true
	var stop := clampf(d.position.x - dir * (_reach(a, d) - 6.0), 16.0, W - 16.0)
	while absf(stop - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, stop, 10.0)
		d.set_pose("hurt", {"lean": -6, "crouch": 2})
		await wait(1)
	a.trail = false
	a.set_pose("thrust", {"open": 1.0, "arm": 0})
	await wait(6)
	a.set_pose("thrust", {"open": 0.0, "arm": 0, "echo": 2})
	sfx("click", 0.9)
	sfx("swing3", 1.3)
	impact(a, d, true)
	shake = 8.0
	_sparks(_mid(d), dir, 8)
	for e: Dictionary in pins:
		e["fade"] = 4.0
	await _stay_hurt(d, 18, {"lean": -18, "crouch": 5})
	await _crit_end(a, d)


## A red thread run in and out across the foe: "pts" the stitches so far, from her shears'
## tip at "from"; "tight" (0 to 1) pulls the slack out of it.
func _draw_b21_thread(L: CanvasItem, e: Dictionary) -> void:
	var a := clampf(e["life"], 0.0, 1.0)
	if a <= 0.0:
		return
	var pts: Array = e["pts"]
	var c := Color(0.85, 0.15, 0.2, a)
	var prev: Vector2 = e["from"]
	var sag := 4.0 * (1.0 - float(e["tight"]))
	for q: Vector2 in pts:
		var m := (prev + q) * 0.5 + Vector2(0, sag)
		L.draw_line(prev, m, c, 1.0)
		L.draw_line(m, q, c, 1.0)
		prev = q


## Seamstress close critical: three quick stabs of the closed shears run a red thread in and
## out across the foe; she hauls it tight, and snips.
func anim_stitch_up(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var stop := clampf(d.position.x - dir * (_reach(a, d) - 4.0), 16.0, W - 16.0)
	if absf(stop - a.position.x) > 2.0:
		await _run_to(a, stop, 6.0)
	var th := _custom(_draw_b21_thread, a.position, {"pts": [], "from": _whip_tip(a), "tight": 0.0})
	for i in 3:
		a.set_pose("thrust_wind", {"open": 0.0, "arm": 150 - i * 20})
		await wait(4)
		a.set_pose("thrust", {"open": 0.0, "sword": -14 + i * 14, "echo": 1})
		sfx("swing", 1.6)
		var pts: Array = th["pts"]
		pts.append(_mid(d) + Vector2(-dir * 2.0 + dir * (i % 2) * 6.0, -8.0 + i * 7.0))
		th["from"] = _whip_tip(a)
		if i != 1:
			_light_hit(a, d)
		d.reacting = true
		d.set_pose("hurt", {"lean": -6, "crouch": 2 + i})
		await wait(5)
	a.set_pose("ready", {"lean": -14, "arm": 150, "open": 0.0})
	sfx("whoosh", 1.2)
	for i in 8:
		th["tight"] = (i + 1) / 8.0
		th["from"] = _whip_tip(a)
		d.set_pose("hurt", {"lean": 6, "crouch": 7})
		await wait(1)
	a.set_pose("windup", {"open": 1.0})
	a.glint = 1.0
	await wait(8)
	a.set_pose("slash", {"open": 0.0, "echo": 2})
	sfx("click", 0.8)
	impact(a, d, true)
	shake = 8.0
	th["fade"] = 5.0
	_sparks(_mid(d), dir, 8)
	await _stay_hurt(d, 16, {"crouch": 8, "lean": 16})
	await _crit_end(a, d)


# ---- the ronin ----

## A crossroads marker at dusk, on the ground at e.p: a weathered post, two boards nailed
## across it pointing different ways, and a little roof over them.
func _draw_b21_waypost(L: CanvasItem, e: Dictionary) -> void:
	var a := clampf(e["life"], 0.0, 1.0) * float(e.get("k", 1.0))
	if a <= 0.0:
		return
	var p: Vector2 = e["p"]
	var wood := Color(0.22, 0.16, 0.12, a)
	L.draw_line(p, p + Vector2(0, -46), wood, 2.0)
	L.draw_colored_polygon(PackedVector2Array([p + Vector2(-10, -30), p + Vector2(9, -32), p + Vector2(12, -29), p + Vector2(9, -26), p + Vector2(-10, -26)]), wood)
	L.draw_colored_polygon(PackedVector2Array([p + Vector2(10, -20), p + Vector2(-8, -22), p + Vector2(-11, -19), p + Vector2(-8, -16), p + Vector2(10, -16)]), wood)
	L.draw_colored_polygon(PackedVector2Array([p + Vector2(-6, -46), p + Vector2(0, -51), p + Vector2(6, -46)]), wood)


## Ronin far critical: crossroads killing. The light goes to dusk round a marker post where
## the roads cross; he walks at the foe without hurrying, hat low, and is past them in a blink
## with one cut; the blade goes home in its scabbard, and then the foe feels it.
func anim_crossroads(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var post := _custom_back(_draw_b21_waypost, Vector2((a.position.x + d.position.x) * 0.5, GROUND), {"k": 0.0})
	var near := clampf(d.position.x - dir * (_reach(a, d) + 4.0), 16.0, W - 16.0)
	var k := 0
	while absf(near - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, near, 3.0)
		a.set_pose("run" if (k / 9) % 2 == 0 else "run2", {"lean": 6, "crouch": 1, "arm": 70, "arm2": 80})
		post["k"] = minf(1.0, k / 12.0)
		k += 1
		await wait(1)
	post["k"] = 1.0
	a.set_pose("crit_ready", {"sheathed": true})
	await wait(6)
	var past := d.position.x + dir * (30.0 + d.front_pad)
	var through := past >= 16.0 and past <= W - 16.0
	var x0 := a.position.x
	var x1 := past if through else a.position.x
	sfx("whoosh", 1.5)
	a.clones = [{"pos": a.position, "pose": a.pose.duplicate(), "facing": a.facing, "a": 0.6}]
	a.position.x = x1
	a.set_pose("through", {"both": true, "lean": 30})
	_custom(_draw_beamline, Vector2(x0, GROUND - 20.0), {"q": Vector2(x1 + dir * 10.0, GROUND - 22.0), "col": Color(0.8, 0.85, 1.0), "w": 1.0, "fade": 5.0})
	_light_hit(a, d)
	d.reacting = true
	await wait(4)
	a.clones = []
	if through:
		a.facing = -dir
	for i in 18:
		a.set_pose("crit_ready", {"sheathed": true, "out": 1.0 - smoothstep(0.0, 1.0, (i + 1) / 18.0)})
		d.set_pose("ready")
		await wait(1)
	sfx("click", 1.2)
	impact(a, d, true)
	shake = 8.0
	_sparks(_mid(d), dir, 10)
	post["fade"] = 3.0
	await _stay_hurt(d, 20, {"crouch": 8, "lean": 22, "nod": 16})
	await _crit_end(a, d)


## The ronin's straw hat in flight at e.p, spinning by e.rot.
func _draw_b21_hat(L: CanvasItem, e: Dictionary) -> void:
	var a := clampf(e["life"], 0.0, 1.0)
	if a <= 0.0:
		return
	var c: Color = e["col"]
	L.draw_set_transform(e["p"], e["rot"], Vector2(1.0, 0.5 + 0.5 * absf(cos(float(e["rot"]) * 2.0))))
	L.draw_colored_polygon(PackedVector2Array([Vector2(-8, 1), Vector2(0, -3), Vector2(8, 1), Vector2(7, 2.5), Vector2(-7, 2.5)]), Color(c, a))
	L.draw_line(Vector2(-7, 1.6), Vector2(7, 1.6), Color(c.darkened(0.3), a), 0.8)
	L.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Ronin close critical: he skims his straw hat into the foe's face, and behind it the sword
## comes out and up through them; the hat comes down, and he catches it on his head.
func anim_hat_trick(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var stop := clampf(d.position.x - dir * (_reach(a, d) - 4.0), 16.0, W - 16.0)
	if absf(stop - a.position.x) > 2.0:
		await _run_to(a, stop, 6.0)
	var head := a.position + Vector2(0, -32)
	a.set_pose("crit_ready", {"sheathed": true, "nohat": true, "arm2": -10})
	var hat := _custom(_draw_b21_hat, head, {"rot": 0.0, "col": a.pal["hat"]})
	sfx("throw", 1.2)
	var face := _mid(d) + Vector2(-dir * 2.0, -10.0)
	for i in 7:
		hat["p"] = head.lerp(face, (i + 1) / 7.0)
		hat["rot"] = float(hat["rot"]) + 0.9 * dir
		await wait(1)
	_light_hit(a, d)
	d.reacting = true
	d.set_pose("hurt", {"nod": -26, "lean": -10})
	var up0: Vector2 = hat["p"]
	a.set_pose("slash_up", {"echo": 2, "nohat": true})
	sfx("swing3", 1.1)
	_arc(a, 60, -70, 24, Color(0.85, 0.9, 1.0))
	impact(a, d, true)
	shake = 9.0
	_sparks(_mid(d), dir, 8)
	for i in 22:
		var f := (i + 1) / 22.0
		hat["p"] = up0.lerp(head, f) + Vector2(0, -sin(f * PI) * 26.0)
		hat["rot"] = float(hat["rot"]) + 0.5 * dir
		d.set_pose("hurt", {"lean": -22, "crouch": 5})
		await wait(1)
	hat["life"] = 0.0
	a.set_pose("ready")
	await _crit_end(a, d)


# ---- the pikeman ----

## Pikeman far critical: the drill. Four measured steps forward, the long pike coming down
## from upright a quarter at a time, until it is level and its point is at the foe; then the
## push.
func anim_level_pikes(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var x0 := a.position.x
	var stop := clampf(d.position.x - dir * (_reach(a, d) - 4.0), 16.0, W - 16.0)
	for s in 4:
		var from := -88.0 + s * 22.0
		var to := -88.0 + (s + 1) * 22.0
		for i in 7:
			var f := (i + 1) / 7.0
			a.position.x = lerpf(x0, stop, (s + f) / 4.0)
			a.set_pose("ready", {"sword": lerpf(from, to, f), "arm": lerpf(30.0, 50.0, (s + f) / 4.0), "stance": 6.0 + 4.0 * sin(f * PI), "lean": 6})
			await wait(1)
		sfx("thud", 1.5, -6.0)
		_dust(a.position)
		await wait(3)
	a.glint = 1.0
	await wait(4)
	a.set_pose("thrust", {"echo": 2})
	sfx("swing3", 0.9)
	_streak_fx(_whip_tip(a) + Vector2(-dir * 16, 0), 30.0)
	impact(a, d, true)
	shake = 8.0
	_sparks(_mid(d), dir, 8)
	await _skid(d, dir * (4.0 if _hefty(d) else 14.0), 12, {"lean": -22})
	await _crit_end(a, d)


## Pikeman close critical: too close for the point. Hands up the shaft, he drives it across the
## foe's chest and shoves them back a pike's length, and slides back to the butt to thrust.
func anim_short_pike(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var stop := clampf(d.position.x - dir * 20.0, 16.0, W - 16.0)
	if absf(stop - a.position.x) > 2.0:
		await _run_to(a, stop, 6.0)
	a.set_pose("ready", {"choke": true, "sword": -86, "arm": 70, "lean": -4})
	await wait(5)
	a.set_pose("thrust", {"choke": true, "sword": -86, "arm": 0, "lean": 22, "echo": 1})
	sfx("thud", 1.0)
	_light_hit(a, d)
	await _skid(d, dir * (8.0 if _hefty(d) else 30.0), 12, {"lean": -20})
	d.reacting = true
	a.set_pose("thrust_wind")
	a.glint = 1.0
	for i in 10:
		d.set_pose("hurt", {"lean": -14})
		await wait(1)
	a.set_pose("thrust", {"echo": 2})
	sfx("swing3", 1.0)
	impact(a, d, true)
	shake = 9.0
	_sparks(_mid(d), dir, 8)
	await _stay_hurt(d, 18, {"lean": -20, "crouch": 5})
	await _crit_end(a, d)


# ---- the flagbearer ----

## The company's colours, flown big from the top of the planted standard at e.p: a long
## swallow-tailed banner streaming away from "dir", "k" (0 to 1) of it unfurled.
func _draw_b21_colours(L: CanvasItem, e: Dictionary) -> void:
	var a := clampf(e["life"], 0.0, 1.0)
	var k: float = e["k"]
	if a <= 0.0 or k <= 0.0:
		return
	var p: Vector2 = e["p"]
	var dir: float = e["dir"]
	var t: float = e["age"] * 6.0
	var span := 46.0 * k
	var c := Color(e["col"], a)
	var top: Array = []
	var bot: Array = []
	for i in 9:
		var f := i / 8.0
		var wave := sin(t - f * 4.0) * 3.0 * f
		top.append(p + Vector2(-dir * span * f, wave + f * 2.0))
		bot.append(p + Vector2(-dir * span * f, 18.0 + wave + f * 3.0))
	# a strip of quads, the last two cut into the swallow tail
	for i in 8:
		var q0: Vector2 = top[i]
		var q1: Vector2 = top[i + 1]
		var q2: Vector2 = bot[i + 1]
		var q3: Vector2 = bot[i]
		if i >= 6:
			var cut := (i - 5) / 3.0
			var m1 := (q1 + q2) * 0.5 + Vector2(dir * 8.0 * k * cut, 0)
			L.draw_colored_polygon(PackedVector2Array([q0, q1, m1, (q0 + q3) * 0.5]), c)
			L.draw_colored_polygon(PackedVector2Array([(q0 + q3) * 0.5, m1, q2, q3]), c)
		else:
			L.draw_colored_polygon(PackedVector2Array([q0, q1, q2, q3]), c)
	L.draw_line(top[0], bot[0], Color(e["col2"], a), 2.0)
	if k > 0.5:
		var m: Vector2 = (Vector2(top[3]) + Vector2(bot[3])) * 0.5
		L.draw_line(m + Vector2(0, -6), m + Vector2(0, 6), Color(e["em"], a), 2.0)
		L.draw_line(m + Vector2(-5, -2), m + Vector2(5, -2), Color(e["em"], a), 2.0)


## Flagbearer far critical: she whirls the colours round her head, runs at the foe with them
## streaming, leaps, and drives the spear down through them into the ground; the standard
## stands there and the banner opens out over the field, big.
func anim_plant_the_colours(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	sfx("wind", 1.2)
	for i in 16:
		a.set_pose("windup", {"arm": -90, "sword": -90.0 - (i + 1) * 22.5, "spread": 1.0})
		await wait(1)
	a.trail = true
	var stop := clampf(d.position.x - dir * (_reach(a, d) + 6.0), 16.0, W - 16.0)
	await _run_to(a, stop, 8.0, {"spread": 1.0})
	var x0 := a.position.x
	var x1 := clampf(d.position.x - dir * (16.0 + d.front_pad), 16.0, W - 16.0)
	for i in 10:
		var f := (i + 1) / 10.0
		a.position = Vector2(lerpf(x0, x1, f), GROUND - sin(f * PI) * 20.0)
		a.set_pose("jump" if f < 0.6 else "plunge", {"sword": -60.0 if f < 0.6 else 80.0, "arm": -60.0 if f < 0.6 else 50.0, "spread": 1.0})
		await wait(1)
	a.position.y = GROUND
	a.trail = false
	a.set_pose("plunge", {"sword": 86, "arm": 40, "crouch": 6, "echo": 2, "furl": 0.4})
	sfx("thud", 0.8)
	impact(a, d, true)
	shake = 10.0
	_dust(d.position)
	_sparks(_mid(d) + Vector2(0, 6), dir, 10)
	d.reacting = true
	for i in 6:
		d.set_pose("hurt", {"crouch": 8, "lean": 12})
		await wait(1)
	# the standard planted upright, and the colours open out
	a.set_pose("idle", {"sword": -88, "arm": 40, "spread": 1.0, "lean": -4})
	sfx("wind", 0.9)
	await wait(1)  # (the tip is where the last drawing put it)
	var top := _whip_tip(a) + Vector2(0, 6)
	var col := _custom(_draw_b21_colours, top, {"dir": float(dir), "k": 0.0, "col": a.pal["flag"], "col2": a.pal["flag2"], "em": a.pal["emblem"]})
	_skid(d, dir * (3.0 if _hefty(d) else 10.0), 14, {"crouch": 8, "lean": 16})
	for i in 30:
		col["k"] = minf(1.0, (i + 1) / 10.0)
		await wait(1)
	col["fade"] = 4.0
	await _crit_end(a, d)


## The banner wound round the foe's head, centred on e.p: a band of the flag's colour with
## its gold edge, the loose end flapping off behind.
func _draw_b21_wrap(L: CanvasItem, e: Dictionary) -> void:
	var a := clampf(e["life"], 0.0, 1.0)
	if a <= 0.0:
		return
	var p: Vector2 = e["p"]
	var dir: float = e["dir"]
	var s := sin(e["age"] * 14.0) * 2.0
	var c := Color(e["col"], a)
	L.draw_colored_polygon(PackedVector2Array([p + Vector2(-5, -4), p + Vector2(5, -5), p + Vector2(6, 3), p + Vector2(-6, 4)]), c)
	L.draw_line(p + Vector2(-5, -1), p + Vector2(5, -2), Color(e["col2"], a), 1.0)
	L.draw_colored_polygon(PackedVector2Array([p + Vector2(dir * 5, -3), p + Vector2(dir * 14, -1 + s), p + Vector2(dir * 13, 4 + s), p + Vector2(dir * 5, 2)]), c)


## Flagbearer close critical: a sweep of the banner wraps its cloth round the foe's head; she
## lets them blunder in it for a moment, then tears it free and runs them through.
func anim_colour_wrap(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var stop := clampf(d.position.x - dir * (_reach(a, d) - 10.0), 16.0, W - 16.0)
	if absf(stop - a.position.x) > 2.0:
		await _run_to(a, stop, 6.0)
	a.set_pose("windup", {"sword": -160, "spread": 1.0})
	await wait(5)
	a.set_pose("slash", {"sword": -40, "arm": 0, "furl": 1.0, "echo": 1})
	sfx("whoosh", 1.0)
	var wrap := _custom(_draw_b21_wrap, _eye_pt(d), {"dir": float(dir), "col": a.pal["flag"], "col2": a.pal["flag2"]})
	_light_hit(a, d)
	d.reacting = true
	for i in 20:
		var sway := sin(i * 0.5) * 8.0
		d.set_pose("hurt", {"lean": sway, "nod": -sway})
		wrap["p"] = _eye_pt(d)
		await wait(1)
	a.set_pose("thrust_wind", {"spread": 1.0})
	sfx("whoosh", 1.4)
	wrap["life"] = 0.0
	await wait(4)
	a.set_pose("thrust", {"spread": 1.0, "echo": 2})
	sfx("swing3", 1.0)
	impact(a, d, true)
	shake = 9.0
	_sparks(_mid(d), dir, 8)
	await _skid(d, dir * (4.0 if _hefty(d) else 12.0), 12, {"lean": -22})
	await _crit_end(a, d)


# ---- the sniper ----

## The sniper's plain shot: a long steady aim, and the crack of the rifle.
func _b21_rifle_shot(a: Fighter, d: Fighter, outcome: String) -> void:
	if outcome == "crit":
		await _ranged_crit(a, d)
		return
	await _plain_shot(a, d, outcome, 14, 0.8)


## Snow falling over the whole field, thicker as e.k goes up to 1.
func _draw_b21_snow(L: CanvasItem, e: Dictionary) -> void:
	var a := clampf(e["life"], 0.0, 1.0) * float(e["k"])
	if a <= 0.0:
		return
	var t: float = e["age"]
	for i in 46:
		var x := fposmod(i * 37.7 + sin(t * 1.3 + i) * 6.0 - t * 10.0, float(W))
		var y := fposmod(i * 53.3 + t * (22.0 + (i % 5) * 4.0), float(GROUND) + 8.0)
		L.draw_circle(Vector2(x, y), 0.6 + (i % 3) * 0.3, Color(1, 1, 1, a * 0.9))


## Sniper far critical: snow begins to fall. He drops to one knee and goes still behind the
## scope while it settles; a glint in the glass, one crack, and the foe's head snaps back.
func anim_snowfall(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var snow := _custom(_draw_b21_snow, Vector2.ZERO, {"k": 0.0})
	a.set_pose("aim", {"crouch": 9, "stance": 6, "lean": 4})
	sfx("wind", 0.7, -8.0)
	for i in 14:
		snow["k"] = (i + 1) / 14.0
		await wait(1)
	_tween_dim(0.5, 12)
	await wait(14)
	var scope := a.position + Vector2(dir * 9.0, -24.0)
	fx.append({"type": "spark", "p": scope, "v": Vector2.ZERO, "col": Color(0.8, 0.95, 1.0), "life": 0.7, "age": 0.0})
	sfx("shine", 1.6, -6.0)
	await wait(12)
	a.set_pose("aim", {"crouch": 9, "stance": 6, "lean": 0, "recoil": 1.0, "flash": 1.0})
	sfx("gun", 0.7)
	var to := d.position + Vector2(-dir * 2.0, -27.0 - _tall(d))
	fx.append({"type": "streak", "p": (_whip_tip(a) + to) * 0.5, "len": absf(to.x - _whip_tip(a).x), "life": 0.6, "age": 0.0})
	impact(a, d, true)
	shake = 6.0
	_sparks(to, dir, 5)
	await _stay_hurt(d, 8, {"nod": -30, "lean": -16})
	a.set_pose("aim", {"crouch": 9, "stance": 6, "arm2": 60})
	sfx("click", 1.0)
	await _stay_hurt(d, 14, {"nod": -24, "lean": -14})
	snow["fade"] = 2.0
	a.set_pose("ready")
	await _crit_end(a, d)


## Sniper close critical: the foe has come too close for a rifleman. The butt of the rifle
## swung round into their face knocks them back a step, and he fires from the hip.
func anim_rifle_butt(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var stop := clampf(d.position.x - dir * (_reach(a, d) - 2.0), 16.0, W - 16.0)
	if absf(stop - a.position.x) > 2.0:
		await _run_to7(a, stop, 8.0)
	a.set_pose("windup", {"arm": -40, "sword": 120})
	await wait(5)
	a.set_pose("thrust", {"arm": -10, "sword": 178, "ext": 1.5, "lean": 24, "echo": 1})
	sfx("thud", 1.2)
	_light_hit(a, d)
	d.reacting = true
	await _skid(d, dir * (4.0 if _hefty(d) else 12.0), 8, {"nod": -24, "lean": -18})
	d.reacting = true
	a.set_pose("aim", {"arm": 16, "sword": 6, "crouch": 4})
	a.glint = 1.0
	for i in 8:
		d.set_pose("hurt", {"lean": -14})
		await wait(1)
	a.set_pose("aim", {"arm": 16, "sword": 6, "crouch": 4, "recoil": 1.0, "flash": 1.0})
	_gunfire(a, d, true, 0.7)
	impact(a, d, true)
	shake = 8.0
	await _skid(d, dir * (4.0 if _hefty(d) else 14.0), 12, {"lean": -24})
	a.set_pose("ready")
	await _crit_end(a, d)


# ---- the sidekick ----

## Sidekick far critical: a running jump far higher than a boy should manage, a heroic pose at
## the top like his mentor's, cape out, and down feet first onto the foe.
func anim_leap_of_faith(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.trail = true
	var mid := clampf(d.position.x - dir * 50.0, 16.0, W - 16.0)
	if (mid - a.position.x) * dir > 0.0:
		await _run_to(a, mid, 7.0)
	var x0 := a.position.x
	var top := Vector2(lerpf(x0, d.position.x, 0.6), GROUND - 70.0)
	sfx("whoosh", 1.2)
	for i in 12:
		var f := (i + 1) / 12.0
		a.position = Vector2(lerpf(x0, top.x, f), lerpf(GROUND, top.y, 1.0 - (1.0 - f) * (1.0 - f)))
		a.set_pose("jump", {"soar": 1.0, "arm": -80})
		await wait(1)
	a.trail = false
	a.set_pose("crit_ready", {"soar": 0.6, "arm": -90, "arm2": 40, "kick": 0.5, "kang": 60})
	a.glint = 1.0
	await wait(12)
	var land := Vector2(clampf(d.position.x - dir * 10.0, 16.0, W - 16.0), GROUND - 22.0 - _tall(d) * 0.6)
	var p0 := a.position
	a.trail = true
	for i in 7:
		a.position = p0.lerp(land, (i + 1) / 7.0)
		a.set_pose("ready", {"kick": 1.0, "kang": 30, "lean": -14, "soar": 1.0, "arm": -60})
		await wait(1)
	sfx("thud", 0.9)
	impact(a, d, true)
	shake = 9.0
	_sparks(_mid(d), dir, 8)
	var p1 := a.position
	var x2 := clampf(d.position.x - dir * (_reach(a, d) + 16.0), 16.0, W - 16.0)
	_skid(d, dir * (4.0 if _hefty(d) else 16.0), 12, {"lean": -24})
	for i in 10:
		var f := (i + 1) / 10.0
		a.position = Vector2(lerpf(p1.x, x2, f), lerpf(p1.y, GROUND, f) - sin(f * PI) * 10.0)
		a.set_pose("jump", {"soar": 0.4})
		await wait(1)
	a.trail = false
	a.position.y = GROUND
	_dust(a.position)
	a.set_pose("ready")
	await wait(4)
	await _crit_end(a, d)


## Sidekick close critical: jab, jab, and a jumping uppercut with everything he has, and the
## sound of it written in the air the way his mentor's are.
func anim_biff(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var stop := clampf(d.position.x - dir * (_reach(a, d) - 6.0), 16.0, W - 16.0)
	if absf(stop - a.position.x) > 2.0:
		await _run_to(a, stop, 6.0)
	for i in 2:
		a.set_pose("ready", {"arm": 20, "arm2": 10})
		await wait(3)
		a.set_pose("slash", {"arm": 4, "ext": 2.4, "echo": 1} if i == 0 else {"arm": 30, "arm2": -4, "echo": 1})
		sfx("hit", 1.4 + i * 0.1)
		_light_hit(a, d)
		d.reacting = true
		d.set_pose("hurt", {"lean": -8 - i * 6})
		await wait(4)
	a.set_pose("lowwind")
	await wait(6)
	var y0 := a.position.y
	a.set_pose("slash_up", {"ext": 2.6, "echo": 2})
	sfx("swing3", 1.3)
	impact(a, d, true)
	shake = 9.0
	_sparks(_mid(d) + Vector2(0, -10), dir, 10)
	_callout("BIFF!", d.position + Vector2(0, -56 - _tall(d)), Color(1.0, 0.9, 0.3))
	var cap: Dictionary = fx.back()
	cap["hold"] = true
	for i in 10:
		var f := (i + 1) / 10.0
		a.position.y = y0 - sin(f * PI) * 10.0
		d.set_pose("hurt", {"lean": -28, "nod": -28})
		await wait(1)
	a.position.y = y0
	_dust(a.position)
	await _stay_hurt(d, 10, {"lean": -26, "nod": -24})
	cap["hold"] = false
	await _crit_end(a, d)


# ---- the longbowman ----

## Longbowman far critical: three arrows stuck point-down in the turf before him, one plucked
## and laid on the string; he bends the great bow with his whole back, holds it, and the
## bodkin goes flat and fast through everything in the way.
func anim_bodkin(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var stuck: Array = []
	for i in 3:
		a.set_pose("ready", {"arm": 60, "sword": 50, "arm2": 70, "lean": 20, "crouch": 6, "draw": 0.0, "nock": false})
		var at := Vector2(a.position.x + dir * (8.0 + i * 3.0), GROUND - 4.0)
		stuck.append(_custom(_draw_b20_arrow, at, {"dir": Vector2(dir * 0.15, 1).normalized(), "col": a.pal["fletch"]}))
		sfx("thud", 1.8, -10.0)
		await wait(5)
	var ar0: Dictionary = stuck.pop_back()
	ar0["life"] = 0.0
	a.set_pose("aim", {"draw": 0.3})
	await wait(5)
	for i in 18:
		a.set_pose("aim", {"draw": minf(1.0, 0.3 + i * 0.1), "lean": -4 - minf(6.0, i * 0.6), "stance": 11})
		if i == 12:
			a.glint = 1.0
		await wait(1)
	a.set_pose("aim", {"draw": 0.0, "nock": false, "lean": 2, "stance": 11})
	sfx("arrow", 0.7)
	var to := _mid(d) + Vector2(-dir * 4.0, 0)
	var ar: Dictionary = await _b20_loose(a, to, maxi(5, int(absf(to.x - a.position.x) / 18.0)), 1.0, 1.4)
	_streak_fx(to + Vector2(-dir * 20, 0), 40.0)
	impact(a, d, true)
	shake = 8.0
	ar["fade"] = 4.0
	_sparks(to, dir, 6)
	await _skid(d, dir * (4.0 if _hefty(d) else 14.0), 12, {"lean": -22})
	for e: Dictionary in stuck:
		e["fade"] = 3.0
	a.set_pose("ready")
	await _crit_end(a, d)


## Longbowman close critical: the lead maul off his belt, the one he drives the stakes in with,
## into the side of the foe's head; while they reel he has an arrow on the string and looses
## it from arm's length.
func anim_maul_and_loose(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var stop := clampf(d.position.x - dir * (_reach(a, d) - 4.0), 16.0, W - 16.0)
	if absf(stop - a.position.x) > 2.0:
		await _run_to(a, stop, 8.0)
	a.set_pose("windup", {"maul": true, "arm": 90, "sword": 70, "arm2": -120, "draw": 0.0})
	await wait(6)
	a.set_pose("slash", {"maul": true, "arm": 90, "sword": 70, "arm2": 30, "draw": 0.0, "echo": 1})
	sfx("thud", 1.0)
	_light_hit(a, d)
	d.reacting = true
	await _skid(d, dir * (4.0 if _hefty(d) else 16.0), 10, {"nod": -24, "lean": -18})
	d.reacting = true
	a.set_pose("aim", {"draw": 0.4})
	await wait(4)
	for i in 6:
		a.set_pose("aim", {"draw": 0.4 + i * 0.1})
		d.set_pose("hurt", {"lean": -14})
		await wait(1)
	a.glint = 1.0
	a.set_pose("aim", {"draw": 0.0, "nock": false})
	sfx("arrow", 0.9)
	var to := _mid(d) + Vector2(-dir * 4.0, 0)
	var ar: Dictionary = await _b20_loose(a, to, 3, 0.0, 1.2)
	impact(a, d, true)
	shake = 8.0
	ar["fade"] = 5.0
	_sparks(to, dir, 6)
	await _skid(d, dir * (4.0 if _hefty(d) else 12.0), 12, {"lean": -22})
	a.set_pose("ready")
	await _crit_end(a, d)


# ---- the delinquent ----

## The delinquent's school coat, flung, at e.p: tumbling while "flying", draped over the foe's
## head and shoulders once it lands.
func _draw_b21_coat(L: CanvasItem, e: Dictionary) -> void:
	var a := clampf(e["life"], 0.0, 1.0)
	if a <= 0.0:
		return
	var c := Color(e["col"], a)
	var s := sin(e["age"] * 9.0) * 1.5
	if e.get("flying", true):
		L.draw_set_transform(e["p"], e["rot"], Vector2.ONE)
		L.draw_colored_polygon(PackedVector2Array([Vector2(-9, -3), Vector2(9, -4), Vector2(11, 3 + s), Vector2(2, 6), Vector2(-10, 4 - s)]), c)
		L.draw_line(Vector2(-9, -3), Vector2(-13, 4), c, 2.0)
		L.draw_line(Vector2(9, -4), Vector2(13, 3), c, 2.0)
		L.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		return
	var p: Vector2 = e["p"]
	L.draw_colored_polygon(PackedVector2Array([p + Vector2(-5, -5), p + Vector2(0, -7), p + Vector2(5, -5), p + Vector2(8, 10 + s), p + Vector2(0, 12), p + Vector2(-8, 10 - s)]), c)
	L.draw_circle(p + Vector2(2, -3), 0.8, Color(e["gold"], a))


## Delinquent far critical: he shrugs off the coat and flings it over the foe's head, walks in
## while they claw at it, two swings of the pipe, and then swings the coat back up onto his
## shoulders.
func anim_coat_toss(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("thrust", {"nocoat": true, "arm2": -20, "arm": 100, "sword": -70})
	sfx("whoosh", 0.9)
	var p0 := a.position + Vector2(dir * 6.0, -26.0)
	var hd := _eye_pt(d)
	var coat := _custom(_draw_b21_coat, p0, {"rot": 0.0, "col": a.pal["coat"], "gold": a.pal["gold"]})
	var n := maxi(8, int(absf(hd.x - p0.x) / 9.0))
	for i in n:
		var f := (i + 1.0) / n
		coat["p"] = p0.lerp(hd, f) + Vector2(0, -sin(f * PI) * 18.0)
		coat["rot"] = float(coat["rot"]) + 0.5 * dir
		await wait(1)
	coat["flying"] = false
	d.reacting = true
	var stop := clampf(d.position.x - dir * (_reach(a, d) - 6.0), 16.0, W - 16.0)
	var k := 0
	while absf(stop - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, stop, 5.0)
		a.set_pose("run" if (k / 4) % 2 == 0 else "run2", {"nocoat": true})
		d.set_pose("hurt", {"lean": sin(k * 0.5) * 8.0, "arm": -60})
		coat["p"] = _eye_pt(d)
		k += 1
		await wait(1)
	a.set_pose("windup", {"nocoat": true})
	await wait(4)
	a.set_pose("slash", {"nocoat": true, "echo": 1})
	sfx("swing", 1.1)
	_light_hit(a, d)
	d.set_pose("hurt", {"lean": -12})
	coat["p"] = _eye_pt(d)
	await wait(5)
	a.set_pose("slash_up", {"nocoat": true, "arm": -70, "sword": -110})
	await wait(4)
	a.set_pose("slash", {"nocoat": true, "arm": 50, "sword": 80, "lean": 30, "crouch": 6, "echo": 2})
	sfx("thud", 0.8)
	impact(a, d, true)
	shake = 10.0
	_sparks(_mid(d) + Vector2(0, -8), dir, 10)
	coat["flying"] = true
	var c0: Vector2 = coat["p"]
	var sh := a.position + Vector2(0, -26)
	for i in 14:
		var f := (i + 1) / 14.0
		coat["p"] = c0.lerp(sh, f) + Vector2(0, -sin(f * PI) * 16.0)
		coat["rot"] = float(coat["rot"]) - 0.4 * dir
		d.set_pose("hurt", {"crouch": 7, "lean": 18})
		await wait(1)
	coat["life"] = 0.0
	a.set_pose("idle")
	await _stay_hurt(d, 6, {"crouch": 7, "lean": 18})
	await _crit_end(a, d)


## Delinquent close critical: he takes the foe by the collar, pulls them in to a headbutt, and
## while they're seeing stars brings the pipe down two-handed.
func anim_collar_grab(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var stop := clampf(d.position.x - dir * 14.0, 16.0, W - 16.0)
	if absf(stop - a.position.x) > 2.0:
		await _run_to(a, stop, 6.0)
	a.set_pose("ready", {"arm2": -6, "lean": 4})
	await wait(4)
	a.set_pose("ready", {"arm2": 10, "lean": -10})
	d.reacting = true
	for i in 4:
		d.set_pose("hurt", {"lean": 12})
		await wait(1)
	a.set_pose("ready", {"arm2": 10, "lean": 28, "nod": 20})
	sfx("thud", 1.3)
	_light_hit(a, d)
	_sparks(_eye_pt(d), dir, 4)
	await _skid(d, dir * (2.0 if _hefty(d) else 6.0), 6, {"nod": -26, "lean": -16})
	d.reacting = true
	a.set_pose("windup", {"arm": -100, "sword": -170, "arm2": -100, "lean": -8})
	a.glint = 1.0
	for i in 12:
		d.set_pose("hurt", {"nod": -20, "lean": -12, "crouch": 3})
		await wait(1)
	a.set_pose("slash", {"arm": 50, "sword": 70, "arm2": 50, "lean": 30, "crouch": 6, "echo": 2})
	sfx("thud", 0.7)
	impact(a, d, true)
	shake = 11.0
	_sparks(_mid(d) + Vector2(0, -8), dir, 10)
	await _stay_hurt(d, 18, {"crouch": 8, "lean": 20, "nod": 20})
	await _crit_end(a, d)


## A rifle scope's sight picture over e.p: a dark ring, crosshairs with a gap at the centre,
## "r" across, "k" (0 to 1) how far it has faded in.
func _draw_b21_reticle(L: CanvasItem, e: Dictionary) -> void:
	var a := clampf(e["life"], 0.0, 1.0) * float(e.get("k", 1.0))
	if a <= 0.0:
		return
	var p: Vector2 = e["p"]
	var r: float = e["r"]
	var dark := Color(0.05, 0.05, 0.08, a * 0.8)
	var c := Color(0.85, 0.95, 1.0, a)
	L.draw_arc(p, r, 0.0, TAU, 40, dark, 3.0)
	L.draw_arc(p, r, 0.0, TAU, 40, c, 1.0)
	for d: Vector2 in [Vector2.RIGHT, Vector2.LEFT, Vector2.UP, Vector2.DOWN]:
		L.draw_line(p + d * (r + 3.0), p + d * 3.0, dark, 2.0)
		L.draw_line(p + d * (r + 3.0), p + d * 3.0, c, 1.0)
	L.draw_circle(p, 0.8, Color(0.9, 0.15, 0.1, a))


## The sniper's Silencer: snow begins to fall and the light goes. A scope's crosshairs drift
## onto the foe's head and settle; he lets out his breath, and one crack from where he lies
## ends it. The bar simply empties.
func anim_sniper_silencer(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var snow := _custom(_draw_b21_snow, Vector2.ZERO, {"k": 0.0})
	a.set_pose("aim", {"crouch": 9, "stance": 6, "lean": 4})
	_tween_dim(0.85, 14)
	for i in 14:
		snow["k"] = (i + 1) / 14.0
		await wait(1)
	var head := _eye_pt(d)
	var ret := _custom(_draw_b21_reticle, head + Vector2(dir * 18.0, -10.0), {"r": 16.0, "k": 0.0})
	for i in 24:
		var f := smoothstep(0.0, 1.0, (i + 1) / 24.0)
		ret["k"] = minf(1.0, (i + 1) / 8.0)
		ret["p"] = (head + Vector2(dir * 18.0, -10.0)).lerp(head, f) + Vector2(sin(i * 0.7) * 1.5 * (1.0 - f), cos(i * 0.9) * 1.5 * (1.0 - f))
		await wait(1)
	ret["p"] = head
	await wait(16)
	a.set_pose("aim", {"crouch": 9, "stance": 6, "lean": 0, "recoil": 1.0, "flash": 1.0})
	sfx("gun", 0.6)
	shake = 4.0
	ret["life"] = 0.0
	fx.append({"type": "streak", "p": (_whip_tip(a) + head) * 0.5, "len": absf(head.x - _whip_tip(a).x), "life": 0.6, "age": 0.0})
	impact(a, d, true)
	d.shown_hp = d.hp  # no countdown: the bar simply empties
	_sparks(head, dir, 4)
	await wait(14)
	a.set_pose("aim", {"crouch": 9, "stance": 6, "arm2": 60})
	sfx("click", 1.0)
	await wait(12)
	snow["fade"] = 2.0
	a.set_pose("ready")
	await _tween_dim(0.0, 12)


## A falling leaf at e.p, turned by e.rot; "cut" splits it in two halves drifting apart by e.gap.
func _draw_b21_leaf(L: CanvasItem, e: Dictionary) -> void:
	var a := clampf(e["life"], 0.0, 1.0)
	if a <= 0.0:
		return
	var c := Color(0.85, 0.45, 0.15, a)
	var gap: float = e.get("gap", 0.0)
	var halves: Array = [Vector2.ZERO] if not e.get("cut", false) else [Vector2(-gap, gap * 0.4), Vector2(gap, -gap * 0.2)]
	for i in halves.size():
		var off: Vector2 = halves[i]
		L.draw_set_transform(Vector2(e["p"]) + off, float(e["rot"]) + i * 0.8, Vector2.ONE)
		if e.get("cut", false):
			var s := -1.0 if i == 0 else 1.0
			L.draw_colored_polygon(PackedVector2Array([Vector2(0, 0), Vector2(s * 3.0, -1.6), Vector2(s * 3.6, 0.4), Vector2(s * 1.0, 1.4)]), c)
		else:
			L.draw_colored_polygon(PackedVector2Array([Vector2(-4, 0), Vector2(-1, -2), Vector2(4, 0), Vector2(-1, 2)]), c)
			L.draw_line(Vector2(-4, 0), Vector2(4, 0), Color(0.55, 0.25, 0.08, a), 0.6)
	L.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## The ronin's Silencer: the light goes, and neither moves. One leaf comes down between them;
## as it passes the height of a sword there is one flash, and he is past the foe with the
## blade out and the leaf in two halves. Back still to the foe, he sheathes it calmly; it goes home with a click, and the bar
## simply empties.
func anim_ronin_silencer(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _tween_dim(0.9, 14)
	a.set_pose("crit_ready", {"sheathed": true})
	var mx := (a.position.x + d.position.x) * 0.5
	var leaf := _custom(_draw_b21_leaf, Vector2(mx, GROUND - 70.0), {"rot": 0.0})
	for i in 40:
		leaf["p"] = Vector2(mx + sin(i * 0.18) * 10.0, GROUND - 70.0 + i * 1.2)
		leaf["rot"] = sin(i * 0.18) * 0.7
		await wait(1)
	# the cut
	var past := d.position.x + dir * (30.0 + d.front_pad)
	var through := past >= 16.0 and past <= W - 16.0
	var x0 := a.position.x
	var x1 := past if through else a.position.x
	sfx("whoosh", 1.6)
	a.clones = [{"pos": a.position, "pose": a.pose.duplicate(), "facing": a.facing, "a": 0.6}]
	a.position.x = x1
	a.set_pose("through", {"both": true, "lean": 30})
	_custom(_draw_beamline, Vector2(x0, GROUND - 21.0), {"q": Vector2(x1 + dir * 10.0, GROUND - 22.0), "col": Color(0.8, 0.85, 1.0), "w": 1.0, "fade": 4.0})
	leaf["cut"] = true
	var lp: Vector2 = leaf["p"]
	await wait(4)
	a.clones = []
	# his back to the foe, he straightens and puts the sword away without hurrying
	for i in 36:
		leaf["gap"] = minf(6.0, i * 0.2)
		leaf["p"] = lp + Vector2(0, i * 0.6)
		a.set_pose("idle", {"sheathed": true, "lean": 2, "crouch": 0, "out": 1.0 - smoothstep(0.0, 1.0, (i + 1) / 36.0)})
		await wait(1)
	sfx("click", 1.2)
	leaf["fade"] = 3.0
	impact(a, d, true)
	d.shown_hp = d.hp  # no countdown: the bar simply empties
	await wait(14)
	a.set_pose("idle")
	await _tween_dim(0.0, 12)


# ==== batch 22: the undead ====

# ---- the will-o'-wisp ----

## A tongue of marsh fire at e.p, trailing back along -e.hd (or standing up if there is none),
## "s" its size, with the wisp's own face in it if "face".
func _draw_b22_foxfire(L: CanvasItem, e: Dictionary) -> void:
	var a := clampf(e["life"], 0.0, 1.0)
	var s: float = float(e.get("s", 1.0))
	if a <= 0.0 or s <= 0.05:
		return
	var hd: Vector2 = e.get("hd", Vector2.ZERO)
	var tail := (Vector2(0, -1) - hd * 1.4).normalized()
	var n := tail.orthogonal()
	var g: float = e["age"]
	var p: Vector2 = e["p"]
	L.draw_circle(p, 7.0 * s, Color(0.3, 0.6, 1.0, 0.18 * a))
	for o in 3:
		var r: float = [4.2, 3.0, 1.8][o] * s
		var ht: float = [11.0, 7.4, 4.2][o] * s * (1.0 + 0.14 * sin(g * 26.0 + o * 2.0 + p.x))
		var c: Color = [Color("#2f6ae0"), Color("#6accff"), Color("#eaffff")][o]
		var pts := PackedVector2Array()
		for i in 7:
			pts.append(p + (-tail * cos((i - 3) * 0.52) + n * sin((i - 3) * 0.52)) * r)
		pts.append(p + tail * ht + n * sin(g * 19.0 + o) * r * 0.4)
		_b10_poly(L, pts, Color(c, a))
	if e.get("face", false):
		for x: float in [-1.0, 1.0]:
			L.draw_line(p + Vector2(x * 0.6, -0.4) * s, p + Vector2(x * 1.6, -1.2) * s, Color(0.06, 0.1, 0.32, a), 0.8 * s)
		L.draw_line(p + Vector2(-1.2, 1.0) * s, p + Vector2(1.2, 1.0) * s, Color(0.06, 0.1, 0.32, a), 0.8 * s)


## Blue sparks flung up round p.
func _b22_blue_embers(p: Vector2, n: int, spread: float) -> void:
	_embers(p, n, spread, Color(0.3, 0.62, 1.0))


## The will-o'-wisp's turn: it flings the two fires that circle it, one after the other, on
## looping paths that meet at the foe. A critical goes to its own.
func _b22_foxfire(a: Fighter, d: Fighter, outcome: String) -> void:
	if outcome == "crit":
		await _ranged_crit(a, d)
		return
	a.set_pose("cast")
	sfx("cast")
	a.glint = 0.8
	fx.append({"type": "circle", "p": a.position, "col": a.pal["glow"], "life": 1.0, "age": 0.0})
	await wait(14)
	a.set_pose("cast_up")
	sfx("fire", 1.5)
	var from := a.position + Vector2(a.facing * 8.0, -20.0)
	var tp := _mid(d)
	if outcome == "miss":
		_dodge(d, _away(a, d))
	var es: Array = []
	for k in 2:
		es.append(_custom(_draw_b22_foxfire, from, {"s": 0.0, "hd": Vector2(a.facing, 0)}))
	for i in 18:
		for k in 2:
			var f := clampf((i + 1.0 - k * 2.0) / 16.0, 0.0, 1.0)
			var q := from.lerp(tp, f) + Vector2(0, sin(f * PI) * (-20.0 if k == 0 else 9.0))
			es[k]["hd"] = (q - Vector2(es[k]["p"])).limit_length(1.0)
			es[k]["p"] = q
			es[k]["s"] = minf(1.0, f * 5.0)
		await wait(1)
	for e: Dictionary in es:
		e["life"] = 0.0
	_burst(tp, 12, Color("#6accff"), Color.WHITE, 110.0)
	_b22_blue_embers(tp, 5, 6.0)
	if outcome != "miss":
		impact(a, d, false)
	await wait(14)
	a.set_pose("ready")
	await wait(4)


## Will-o'-wisp far critical: it winks out. Lights come up one by one in the dark all round the
## foe, the way they do to lead a traveller into the marsh, and then every one of them comes in
## at once and they go up in a pillar of blue fire. It kindles again where it was, laughing.
func anim_led_astray(a: Fighter, d: Fighter) -> void:
	sfx("dark", 1.4)
	for i in 8:
		a.set_pose("ready", {"shrink": (i + 1) / 8.0})
		a.alpha = 1.0 - i / 8.0
		await wait(1)
	a.alpha = 0.0
	var c := _mid(d)
	var lights: Array = []
	var n := 7
	for i in 36:
		if i % 4 == 0 and lights.size() < n:
			var ang := TAU * lights.size() * 3.0 / n - PI * 0.5  # not in order: here, then over there
			var at := c + Vector2(cos(ang) * (38.0 + d.front_pad * 0.5), sin(ang) * 24.0 - 4.0)
			at.x = clampf(at.x, 8.0, W - 8.0)
			lights.append(_custom(_draw_b22_foxfire, at, {"s": 0.0, "at": at, "face": lights.size() == n - 1}))
			sfx("shine", 0.8 + lights.size() * 0.1, -8.0)
		for k in lights.size():
			var e: Dictionary = lights[k]
			e["s"] = minf(1.3 if e["face"] else 1.0, float(e["s"]) + 0.12)
			e["p"] = Vector2(e["at"]) + Vector2(sin(i * 0.16 + k * 2.0) * 3.0, cos(i * 0.13 + k) * 2.0)
		await wait(1)
	sfx("fire", 1.2)
	for i in 9:
		for e: Dictionary in lights:
			var q := Vector2(e["at"]).lerp(c, pow((i + 1) / 9.0, 2.0))
			e["hd"] = (q - Vector2(e["p"])).limit_length(1.0)
			e["p"] = q
		if i == 5:
			_light_hit(a, d)
		await wait(1)
	for e: Dictionary in lights:
		e["life"] = 0.0
	sfx("fire", 0.7, 3.0)
	impact(a, d, true)
	flash = 0.5
	shake = 9.0
	_burst(c, 18, Color("#6accff"), Color.WHITE, 170.0)
	var fires: Array = []
	for k in 5:
		fires.append(_custom(_draw_b22_foxfire, Vector2(d.position.x + (k - 2) * 7.0, GROUND - 3.0), {"s": 0.0}))
	for i in 24:
		for k in 5:
			fires[k]["s"] = sin(minf(1.0, (i + 1) / 24.0) * PI) * (4.2 - absf(k - 2) * 0.9) * (1.0 + _tall(d) / 40.0)
		if i % 2 == 0:
			_b22_blue_embers(d.position + Vector2(0, -14), 2, 10.0)
		d.reacting = true
		d.set_pose("hurt", {"lean": -24})
		if i >= 12:
			a.alpha = (i - 11) / 12.0
			a.set_pose("cast_up", {"shrink": 1.0 - (i - 11) / 12.0})
		await wait(1)
	for e: Dictionary in fires:
		e["life"] = 0.0
	await _crit_end(a, d)


## The glow of a fire burning inside someone: a hot core at e.p, light leaking out of them in
## rays, "k" (0 to 1) how far it has caught, "s" their size.
func _draw_b22_inner_fire(L: CanvasItem, e: Dictionary) -> void:
	var a := clampf(e["life"], 0.0, 1.0)
	var k: float = e["k"]
	var s: float = e["s"]
	var p: Vector2 = e["p"]
	var g: float = e["age"]
	for i in 3:
		L.draw_circle(p, (13.0 - i * 4.0) * s * k, Color([Color("#2f6ae0"), Color("#6accff"), Color("#eaffff")][i], (0.28 + i * 0.16) * a))
	for i in 7:
		var u := Vector2.from_angle(i * TAU / 7.0 + g * 1.5)
		var r := (12.0 + 9.0 * absf(sin(g * 7.0 + i * 1.9))) * s * k
		_b10_poly(L, PackedVector2Array([p + u * 5.0 * s * k, p + u.rotated(0.13) * r, p + u.rotated(-0.13) * r]), Color(0.75, 0.93, 1.0, 0.7 * a))


## Will-o'-wisp close critical: it draws itself in to a spark and darts down the foe's throat.
## They light up blue from the inside, and it bursts back out of them.
func anim_kindled(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var c := _mid(d)
	for i in 8:
		a.set_pose("ready", {"shrink": (i + 1) / 8.0 * 0.9})
		await wait(1)
	a.alpha = 0.0
	var from := a.position + Vector2(0, -20)
	var e := _custom(_draw_b22_foxfire, from, {"s": 0.8})
	sfx("whoosh", 1.7)
	for i in 10:
		var f := (i + 1) / 10.0
		var q := from.lerp(c, f) + Vector2(0, -sin(f * PI) * 16.0)
		e["hd"] = (q - Vector2(e["p"])).limit_length(1.0)
		e["p"] = q
		await wait(1)
	e["life"] = 0.0
	_light_hit(a, d)
	var glow := _custom(_draw_b22_inner_fire, c, {"k": 0.0, "s": 1.0 + _tall(d) / 24.0})
	sfx("fire", 0.9)
	for i in 26:
		glow["k"] = (i + 1) / 26.0
		d.reacting = true
		d.set_pose("hurt", {"lean": -10.0 - i * 0.6 + (2.0 if i % 4 < 2 else -2.0), "nod": -14})
		if i % 3 == 0:
			_b22_blue_embers(c, 2, 8.0)
		await wait(1)
	glow["life"] = 0.0
	sfx("fire", 0.7, 3.0)
	impact(a, d, true)
	flash = 0.6
	shake = 10.0
	_burst(c, 24, Color("#6accff"), Color.WHITE, 200.0)
	_b22_blue_embers(c, 10, 10.0)
	a.position.x = clampf(d.position.x - dir * (28.0 + d.front_pad), 16.0, W - 16.0)
	for i in 14:
		var f := (i + 1) / 14.0
		a.alpha = minf(1.0, f * 2.0)
		a.set_pose("cast_up", {"shrink": 1.0 - f, "flare": 1.0})
		d.reacting = true
		d.set_pose("hurt", {"lean": -28, "crouch": 4})
		await wait(1)
	a.set_pose("ready", {"jaw": 1.0})
	await _stay_hurt(d, 8, {"lean": 12, "crouch": 6})
	await _crit_end(a, d)


# ---- the wraith ----

## A wave of torn black cloth running along the ground from e.x0 to its crest at e.p.x, "h" high,
## curling over by "curl" (0 to 1); two red eyes in the crest.
func _draw_b22_tide(L: CanvasItem, e: Dictionary) -> void:
	var a := clampf(e["life"], 0.0, 1.0)
	var h: float = e["h"]
	if a <= 0.0 or h < 2.0:
		return
	var dir: float = e["dir"]
	var x: float = e["p"].x
	var len_: float = maxf(34.0, absf(x - float(e["x0"])))
	var g: float = e["age"]
	var curl: float = e["curl"]
	for o in 2:
		var hh := h * (1.0 if o == 0 else 0.76)
		var c := Color(0.13, 0.115, 0.17, a) if o == 0 else Color(0.055, 0.045, 0.08, a)
		var pts := PackedVector2Array()
		pts.append(Vector2(x - dir * len_, GROUND + 3))
		for i in 9:
			var f := (i + 1) / 9.0
			var jag := (3.4 if i % 2 == 0 else -2.0) * (1.0 - f * 0.5)
			pts.append(Vector2(x - dir * len_ * (1.0 - f), GROUND - hh * f * f - jag - sin(g * 11.0 + i * 1.6) * 1.6))
		# the lip, reaching out over whatever is in front, and the hollow under it
		pts.append(Vector2(x + dir * (8.0 + 18.0 * curl), GROUND - hh * (1.02 - 0.18 * curl)))
		pts.append(Vector2(x + dir * (13.0 + 25.0 * curl), GROUND - hh * (0.84 - 0.42 * curl)))
		pts.append(Vector2(x + dir * (5.0 + 14.0 * curl), GROUND - hh * (0.74 - 0.12 * curl)))
		pts.append(Vector2(x + dir * 3.0, GROUND - hh * 0.4))
		pts.append(Vector2(x + dir * 9.0, GROUND + 3))
		_b10_poly(L, pts, c)
	for k in 6:  # long tatters streaming back off the slope, like the hem of the robe
		var f := 0.95 - k * 0.15
		var q := Vector2(x - dir * len_ * (1.0 - f), GROUND - h * f * f + 2.0)
		var sway := sin(g * 10.0 + k * 1.7) * 3.0
		var tip := q + Vector2(-dir * (22.0 - k * 1.5), -5.0 + sway)
		_b10_poly(L, PackedVector2Array([q + Vector2(0, -4), q.lerp(tip, 0.5) + Vector2(0, -3.0 - sway * 0.5), tip, q.lerp(tip, 0.45) + Vector2(0, 2.0), q + Vector2(0, 7)]), Color(0.2, 0.175, 0.25, a) if k % 2 == 0 else Color(0.1, 0.085, 0.13, a))
	for k in 4:  # folds of cloth, running up into the crest
		var f := 0.3 + k * 0.17
		var foot := Vector2(x - dir * len_ * (1.0 - f), GROUND + 2.0)
		var head := Vector2(x + dir * (2.0 + 6.0 * curl - k * 1.5), GROUND - h * (0.52 + k * 0.08))
		var mid := foot.lerp(head, 0.5) + Vector2(dir * 4.0, h * 0.1 + sin(g * 8.0 + k) * 1.5)
		L.draw_polyline(PackedVector2Array([foot, mid, head]), Color(0.3, 0.27, 0.36, 0.8 * a), 1.0)
	var ey := Vector2(x + dir * (3.0 + 13.0 * curl), GROUND - h * (0.86 - 0.12 * curl))
	for k in 2:
		var u := ey + Vector2(dir * (k * 7.0 - 3.0), 0.0)
		L.draw_circle(u, 3.4, Color(1.0, 0.15, 0.08, 0.3 * a))
		L.draw_line(u + Vector2(-2.2, -1.2 + k * 2.0), u + Vector2(2.2, 0.8 - k * 2.0), Color(1.0, 0.3, 0.18, a), 1.6)


## Wraith far critical: it rears up to twice its height, comes apart into a wave of black cloth
## that races along the ground, and breaks over the foe, claws and all.
func anim_black_tide(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	sfx("roar", 0.7)
	for i in 16:
		a.set_pose("crit_ready", {"swell": smoothstep(0.0, 1.0, (i + 1) / 16.0), "jaw": 1.0, "hair": 3})
		if i % 3 == 0:
			_embers(a.position + Vector2(0, -20), 2, 14.0, Color(0.5, 0.08, 0.1))
		await wait(1)
	await wait(6)
	var x0 := a.position.x
	var tide := _custom(_draw_b22_tide, Vector2(x0, GROUND), {"x0": x0, "h": 0.0, "curl": 0.0, "dir": float(dir)})
	var top := 60.0 + _tall(d)
	for i in 6:
		tide["h"] = top * (i + 1) / 6.0
		a.alpha = 1.0 - (i + 1) / 6.0
		await wait(1)
	sfx("water", 0.6, 2.0)
	sfx("dark", 0.7)
	var stop := clampf(d.position.x - dir * (16.0 + d.front_pad), 12.0, W - 12.0)
	var x := x0
	while absf(stop - x) > 0.5:
		x = move_toward(x, stop, 6.5)
		tide["p"] = Vector2(x, GROUND)
		tide["x0"] = x - dir * minf(absf(x - x0), 54.0)
		tide["curl"] = clampf(1.0 - absf(stop - x) / 40.0, 0.0, 1.0) * 0.7
		shake = maxf(shake, 1.5)
		await wait(1)
	for i in 6:
		tide["curl"] = 0.7 + 0.3 * (i + 1) / 6.0
		if i % 3 == 0:
			_light_hit(a, d)
			_claw_fx(a, d, i == 0)
			d.reacting = true
			d.set_pose("hurt", {"lean": -14})
		await wait(1)
	impact(a, d, true)
	sfx("thud", 0.6, 2.0)
	flash = 0.4
	shake = 11.0
	_claw_fx(a, d, true)
	_burst(_mid(d), 16, Color(0.2, 0.17, 0.26), Color(1.0, 0.25, 0.15), 160.0)
	a.position.x = clampf(d.position.x - dir * (26.0 + d.front_pad), 16.0, W - 16.0)
	for i in 18:
		var f := (i + 1) / 18.0
		tide["h"] = top * (1.0 - f)
		tide["curl"] = 1.0
		a.alpha = clampf(f * 2.0 - 0.6, 0.0, 1.0)
		a.set_pose("slash", {"arm2": 40})
		d.reacting = true
		d.set_pose("hurt", {"crouch": 8, "lean": 18, "nod": 18})
		await wait(1)
	tide["life"] = 0.0
	await _crit_end(a, d)


## Wraith close critical: it goes at the foe with both hands, left, right, left, right, faster
## each time, then throws its arms wide and brings all ten talons down together.
func anim_torn_to_ribbons(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var stop := clampf(d.position.x - dir * (_reach(a, d) - 8.0), 16.0, W - 16.0)
	if absf(stop - a.position.x) > 2.0:
		await _b10_glide(a, stop)
	for i in 6:
		var hi := i % 2 == 0
		a.set_pose("slash" if hi else "slash_up", {"arm": 44 if hi else -90, "arm2": -100 if hi else 30, "ext": 1.2, "jaw": 1.0, "echo": 1})
		sfx("swing", 1.2 + i * 0.08)
		_claw_fx(a, d, hi)
		if hi:
			_light_hit(a, d)
		d.reacting = true
		d.set_pose("hurt", {"lean": -10.0 - i * 2.0, "nod": -10.0 if hi else 10.0})
		await wait(7 - i / 2)
	a.set_pose("crit_ready", {"arm": -60, "arm2": -130, "swell": 0.3, "jaw": 1.0})
	a.glint = 1.0
	sfx("roar", 0.9)
	for i in 10:
		a.set_pose("crit_ready", {"arm": -70, "arm2": -120, "swell": 0.3 * (i + 1) / 10.0, "jaw": 1.0})
		await wait(1)
	a.set_pose("slash", {"arm": 40, "arm2": 56, "ext": 1.6, "crouch": 4, "echo": 3, "jaw": 1.0})
	_arc(a, -120, 75, 30, Color(1.0, 0.45, 0.35))
	impact(a, d, true)
	_claw_fx(a, d, true)
	_claw_fx(a, d, false)
	shake = 10.0
	_burst(_mid(d), 14, Color(0.3, 0.26, 0.36), Color(1.0, 0.3, 0.2), 150.0)
	await _stay_hurt(d, 18, {"crouch": 7, "lean": 20, "nod": 16})
	await _crit_end(a, d)


# ---- the specter ----

## The specter's blow from afar: one hand flies off across the field, rakes the foe and comes
## home again.
func _b22_far_hand(a: Fighter, d: Fighter, outcome: String) -> void:
	a.set_pose("windup", {"wail": 0.6})
	sfx("dark", 1.5, -4.0)
	await wait(10)
	var home := a.position + Vector2(a.facing * 12.0, -24.0)
	var tp := _mid(d) + Vector2(-a.facing * 3.0, 0)
	if outcome == "miss":
		_dodge(d, _away(a, d))
	sfx("throw", 0.8)
	for i in 10:
		a.set_pose("thrust", {"reach_to": _fig_pt(a, home.lerp(tp, (i + 1) / 10.0) + Vector2(0, -sin((i + 1) / 10.0 * PI) * 8.0)), "wail": 0.6})
		await wait(1)
	a.set_pose("thrust", {"reach_to": _fig_pt(a, tp + Vector2(a.facing * 2.0, 6.0)), "grab": true, "wail": 0.8})
	if outcome != "miss":
		impact(a, d, false)
		_claw_fx(a, d, true)
	await wait(6)
	for i in 10:
		a.set_pose("thrust", {"reach_to": _fig_pt(a, tp.lerp(home, (i + 1) / 10.0)), "wail": 0.4})
		await wait(1)
	a.set_pose("ready")
	await wait(4)


## Specter far critical: both hands fly out, shut on the foe and haul them in, right up to the
## face, which has grown as big as they are; and it screams. (Someone too big to drag it hauls
## itself up to instead.)
func anim_dragged_in(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready", {"wail": 0.2})
	var h1 := a.position + Vector2(dir * 10.0, -30.0)
	var h2 := a.position + Vector2(-dir * 6.0, -30.0)
	var g1 := Vector2(-dir * 4.0, -26.0 - _tall(d) * 0.6)
	var g2 := Vector2(-dir * 2.0, -12.0 - _tall(d) * 0.4)
	sfx("throw", 0.7)
	for i in 12:
		var f := pow((i + 1) / 12.0, 1.5)
		a.set_pose("thrust", {"lean": 8, "reach_to": _fig_pt(a, h1.lerp(d.position + g1, f)), "reach2": _fig_pt(a, h2.lerp(d.position + g2, f)), "wail": 0.3})
		await wait(1)
	_light_hit(a, d)
	var heavy := _hefty(d)
	var gap := 32.0 + d.front_pad
	var near := a.position.x + dir * gap
	var mine := d.position.x - dir * gap
	sfx("whoosh", 0.6)
	var k := 0
	while k < 60 and (absf(mine - a.position.x) > 0.5 if heavy else (near - d.position.x) * dir < -0.5):
		if heavy:
			a.position.x = move_toward(a.position.x, mine, 6.0)
		else:
			d.position.x = move_toward(d.position.x, near, 5.0)
			if k % 4 == 0:
				_dust(d.position)
		a.set_pose("thrust", {"lean": -4, "grab": true, "reach_to": _fig_pt(a, d.position + g1), "reach2": _fig_pt(a, d.position + g2), "loom": minf(1.0, k / 14.0), "wail": 0.3})
		d.reacting = true
		d.set_pose("hurt", {"lean": 20, "crouch": 3})
		k += 1
		await wait(1)
	for i in 10:
		a.set_pose("thrust", {"lean": 6.0 + i, "grab": true, "reach_to": _fig_pt(a, d.position + g1), "reach2": _fig_pt(a, d.position + g2), "loom": 1.0, "wail": 0.3})
		d.reacting = true
		d.set_pose("hurt", {"lean": -4})
		await wait(1)
	await _b22_wail(a, d, 1.0)


## The specter's scream, face to face: "loom" how big the face has grown. The blow lands here.
func _b22_wail(a: Fighter, d: Fighter, loom: float) -> void:
	var dir := a.facing
	sfx("roar", 1.7, 2.0)
	sfx("dark", 1.3)
	a.set_pose("crit_ready", {"lean": 18, "arm": -30, "arm2": -110, "loom": loom, "wail": 1.0})
	impact(a, d, true)
	flash = 0.6
	shake = 10.0
	_burst(_mid(d), 16, Color(0.85, 0.65, 1.0), Color.WHITE, 160.0)
	var x0 := d.position.x
	for i in 18:
		if i % 5 == 0:
			fx.append({"type": "roar", "p": a.position + Vector2(dir * 12, -30), "facing": dir, "life": 1.0, "age": 0.0})
		d.reacting = true
		d.position.x = clampf(x0 + dir * (4.0 if _hefty(d) else 22.0) * smoothstep(0.0, 1.0, (i + 1) / 18.0), 20.0, W - 20.0)
		d.set_pose("hurt", {"lean": -32, "nod": -16})
		a.set_pose("crit_ready", {"lean": 18, "arm": -30, "arm2": -110, "loom": loom, "wail": 0.85 + 0.15 * sin(i * 1.6)})
		await wait(1)
	for i in 8:
		a.set_pose("ready", {"loom": loom * (1.0 - (i + 1) / 8.0), "wail": 0.4})
		await wait(1)
	await _crit_end(a, d)


## Specter close critical: its hands come round and clap shut on either side of the foe's head,
## and hold it still while the face leans in, larger and larger, nose to nose; and it screams.
func anim_face_to_face(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var stop := clampf(d.position.x - dir * (28.0 + d.front_pad), 16.0, W - 16.0)
	if absf(stop - a.position.x) > 2.0:
		await _b10_glide(a, stop)
	var hd := d.position + Vector2(0, -32.0 - _tall(d))
	for i in 8:
		var f := (i + 1) / 8.0
		a.set_pose("ready", {"reach_to": _fig_pt(a, hd + Vector2(dir * lerpf(26.0, 6.0, f), -8.0 * (1.0 - f))), "reach2": _fig_pt(a, hd + Vector2(-dir * lerpf(24.0, 6.0, f), -8.0 * (1.0 - f)))})
		await wait(1)
	sfx("thud", 1.5)
	_light_hit(a, d)
	for i in 22:
		a.set_pose("ready", {"grab": true, "lean": 12.0 + i * 0.5, "loom": smoothstep(0.0, 1.0, (i + 1) / 18.0) * 0.9, "wail": 0.0,
			"reach_to": _fig_pt(a, hd + Vector2(dir * 6.0, 0)), "reach2": _fig_pt(a, hd + Vector2(-dir * 6.0, 0))})
		d.reacting = true
		d.set_pose("hurt", {"lean": -4, "crouch": 1})
		await wait(1)
	await _b22_wail(a, d, 0.9)


# ---- the shinigami ----

## The river between this shore and the other, risen over the field: a band of dark water with
## mist on it at the ground line, "k" (0 to 1) how far it has come up, paper lanterns drifting by.
func _draw_b22_river(L: CanvasItem, e: Dictionary) -> void:
	var a := clampf(e["life"], 0.0, 1.0) * float(e["k"])
	if a <= 0.0:
		return
	var g: float = e["age"]
	var y: float = e["p"].y
	L.draw_rect(Rect2(-8, y - 9, W + 16, 34), Color(0.09, 0.1, 0.24, 0.85 * a))
	for i in 5:
		L.draw_rect(Rect2(-8, y - 9 - i * 2.0, W + 16, 2), Color(0.8, 0.75, 0.95, (0.4 - i * 0.07) * a))
	for i in 16:
		var x := fposmod(i * 41.0 - g * (26.0 + (i % 3) * 14.0), W + 40.0) - 20.0
		L.draw_line(Vector2(x, y - 5.0 + (i * 7) % 26), Vector2(x + 10.0 + (i % 4) * 4.0, y - 5.0 + (i * 7) % 26), Color(0.55, 0.62, 0.95, 0.55 * a), 1.0)
	for i in 5:
		var q := Vector2(fposmod(i * 58.0 + 12.0 - g * 16.0, W + 30.0) - 15.0, y - 7.0 + sin(g * 2.0 + i) * 1.2)
		L.draw_circle(q + Vector2(0, -3), 7.0, Color(1.0, 0.65, 0.3, 0.2 * a))
		L.draw_rect(Rect2(q.x - 2.5, q.y - 6.0, 5, 6), Color(1.0, 0.8, 0.5, a))
		L.draw_rect(Rect2(q.x - 3.0, q.y - 0.5, 6, 1), Color(0.35, 0.2, 0.14, a))


## Shinigami far critical: the river of the dead rises across the field, lanterns and all, and
## she comes down it on her oar like a boat on the current, spray flying, straight into the foe.
func anim_river_crossing(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var river := _custom_back(_draw_b22_river, Vector2(0, GROUND), {"k": 0.0})
	sfx("water", 0.7)
	a.set_pose("ready")
	for i in 18:
		river["k"] = (i + 1) / 18.0
		if i > 8:
			a.position.x -= dir * 1.0  # a pull back, before the current takes her
			a.set_pose("ready", {"lean": -10, "tilt": -10})
		await wait(1)
	sfx("water", 1.1, 2.0)
	sfx("whoosh", 0.9)
	a.trail = true
	var stop := clampf(d.position.x - dir * (26.0 + d.front_pad), 16.0, W - 16.0)
	var k := 0
	while absf(stop - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, stop, minf(9.0, 3.0 + k * 0.7))
		a.position.y = GROUND + 2.0 + sin(k * 0.8) * 1.5
		a.set_pose("charge")
		for j in 2:
			fx.append({"type": "spark", "p": a.position + Vector2(-dir * rng.randf_range(4, 18), -4), "v": Vector2(-dir * rng.randf_range(30, 110), -rng.randf_range(40, 120)), "col": Color(0.75, 0.82, 1.0), "life": 1.0, "age": 0.0})
		k += 1
		await wait(1)
	a.trail = false
	sfx("thud", 0.9)
	impact(a, d, true)
	flash = 0.4
	shake = 10.0
	_burst(_mid(d), 18, Color(0.7, 0.8, 1.0), Color(1.0, 0.75, 0.88), 180.0)
	var x0 := d.position.x
	for i in 20:
		var f := (i + 1) / 20.0
		d.reacting = true
		d.position.x = clampf(x0 + dir * (5.0 if _hefty(d) else 24.0) * (1.0 - (1.0 - f) * (1.0 - f)), 20.0, W - 20.0)
		d.set_pose("hurt", {"lean": -32, "crouch": 3})
		# she rides up over the splash and settles
		a.position.y = GROUND - sin(f * PI) * 10.0
		a.set_pose("ready", {"lean": -8, "tilt": -5.0 - 14.0 * sin(f * PI)})
		river["k"] = 1.0 - f
		await wait(1)
	a.position.y = GROUND
	river["life"] = 0.0
	await _crit_end(a, d)


## Shinigami close critical: she hops off the oar and lays about her with it: the flat to one
## ear, the flat to the other, a twirl, and a full swing from the ground up that lifts the foe
## off their feet.
func anim_paddled(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var stop := clampf(d.position.x - dir * (_reach(a, d) - 6.0), 16.0, W - 16.0)
	if absf(stop - a.position.x) > 2.0:
		await _b10_glide(a, stop)
	for i in 2:
		a.set_pose("windup" if i == 0 else "lowwind")
		await wait(5)
		a.set_pose("slash" if i == 0 else "slash_up", {"echo": 1})
		sfx("thud", 1.6 - i * 0.2)
		_arc(a, -110 if i == 0 else 80, 70 if i == 0 else -80, 28, Color(1.0, 0.85, 0.92))
		_light_hit(a, d)
		d.reacting = true
		d.set_pose("hurt", {"nod": 24 if i == 0 else -24, "lean": 8 if i == 0 else -12})
		await wait(7)
	for i in 12:
		a.set_pose("lowwind", {"arm": 40, "sword": 146 - (12 - i) * 60, "lean": 4, "hair": 4})
		if i % 4 == 0:
			sfx("swing", 1.3 + i * 0.03)
		await wait(1)
	a.set_pose("lowwind", {"lean": 24, "crouch": 3})
	a.glint = 1.0
	await wait(6)
	a.set_pose("slash_up", {"echo": 3, "lean": -14})
	sfx("thud", 0.8, 2.0)
	_arc(a, 90, -100, 32, Color(1.0, 0.8, 0.9))
	impact(a, d, true)
	shake = 10.0
	_burst(_mid(d), 14, Color(1.0, 0.7, 0.85), Color.WHITE, 150.0)
	d.reacting = true
	d.set_pose("hurt", {"lean": -36, "nod": -20})
	if _hefty(d):
		await _skid(d, dir * 5.0, 16, {"lean": -26})
	else:
		var x0 := d.position.x
		for i in 24:
			var f := (i + 1) / 24.0
			d.position = Vector2(clampf(x0 + dir * 20.0 * f, 20.0, W - 20.0), GROUND - sin(f * PI) * 26.0)
			d.set_pose("hurt", {"lean": -36, "nod": -20})
			await wait(1)
		d.position.y = GROUND
		_dust(d.position)
		shake = 4.0
		await _stay_hurt(d, 6, {"crouch": 7, "lean": 14})
	await _crit_end(a, d)


## Shinigami Silencer: nothing is struck. The field goes dark; she drifts over to the foe and
## holds out a hand, and their soul comes up out of them, settles on the oar behind her, and she
## rides up and away with it. The bar simply empties. She comes back alone.
func anim_shinigami_silencer(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _tween_dim(0.9, 14)
	var x1 := clampf(d.position.x - dir * (30.0 + d.front_pad), 16.0, W - 16.0)
	while absf(x1 - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, x1, 3.0)
		a.set_pose("run", {"lean": 4, "hair": 2})
		await wait(1)
	a.set_pose("ready", {"arm": -8, "lean": 6})
	sfx("shine", 0.6)
	await wait(12)
	var from := _mid(d)
	var soul := _custom(_draw_b9_orb, from, {"kind": "wisp", "col": Color(0.8, 0.92, 1.0), "hd": Vector2(0, -1), "face": true, "s": 0.0})
	for i in 30:
		var f := smoothstep(0.0, 1.0, (i + 1) / 30.0)
		var seat := a.position + Vector2(-dir * 12.0, -26.0)
		soul["s"] = minf(1.4, i * 0.12)
		soul["p"] = from.lerp(seat, f) + Vector2(0, -sin(f * PI) * 24.0)
		await wait(1)
	a.facing = -dir
	soul["hd"] = Vector2(-dir, 0)
	var p0 := a.position
	for i in 26:
		var f := pow((i + 1) / 26.0, 1.6)
		a.position = p0 + Vector2(-dir * 60.0 * f, -80.0 * f)
		a.set_pose("run", {"tilt": -16, "lean": 6})
		a.alpha = 1.0 - f
		soul["p"] = a.position + Vector2(dir * 12.0, -26.0)
		soul["life"] = maxf(0.01, 1.0 - f)
		await wait(1)
	soul["life"] = 0.0
	impact(a, d, true)
	d.shown_hp = d.hp  # no countdown: the bar simply empties
	await wait(20)
	a.facing = dir
	a.position = Vector2(clampf(p0.x, 16.0, W - 16.0), GROUND)
	a.set_pose("idle")
	for i in 10:
		a.alpha = (i + 1) / 10.0
		await wait(1)
	await _tween_dim(0.0, 12)


# ---- the pure one ----

## Blank paper over the whole field, "k" (0 to 1) how white.
func _draw_b22_paper(L: CanvasItem, e: Dictionary) -> void:
	L.draw_rect(Rect2(-12, -12, W + 24, H + 24), Color(0.97, 0.97, 0.95, clampf(e["life"], 0.0, 1.0) * float(e["k"])))


## One stroke of a wet brush from e.p to e.q, "k" (0 to 1) of it painted, running dry at the end.
func _draw_b22_ink(L: CanvasItem, e: Dictionary) -> void:
	var a := clampf(e["life"], 0.0, 1.0)
	var k: float = e["k"]
	if a <= 0.0 or k <= 0.02:
		return
	var p: Vector2 = e["p"]
	var q: Vector2 = p.lerp(e["q"], k)
	var c := Color(0.05, 0.05, 0.08, a)
	var top := PackedVector2Array()
	var low := PackedVector2Array()
	for i in 15:
		var f := i / 14.0
		var m := p.lerp(q, f) + Vector2(0, -sin(f * PI) * 5.0)
		var w := (5.5 * sin(clampf(f * 5.0, 0.0, PI * 0.5)) * (1.0 - f * 0.72) + 0.4) * (1.0 + 0.16 * sin(i * 2.3))
		top.append(m + Vector2(0, -w))
		low.append(m + Vector2(0, w * 0.8))
	low.reverse()
	top.append_array(low)
	_b10_poly(L, top, c)
	# the bristles splitting, and drops thrown off
	for i in 4:
		var y := -3.0 + i * 1.8
		L.draw_line(p.lerp(q, 0.7) + Vector2(0, y - 3.6), q + Vector2(0, y * 0.9), Color(c, 0.8 * a), 0.8)
	for i in 9:
		var f := fmod(i * 0.37 + 0.1, 1.0)
		if f < k:
			L.draw_circle(p.lerp(e["q"], f) + Vector2(0, (9.0 + (i * 5) % 7) * (1.0 if i % 2 == 0 else -1.2)), 0.8 + (i % 3) * 0.5, c)


## Pure one far critical: the whole field goes white as paper, and the cut is one stroke of ink
## across it, through the foe. The stroke hangs there while the sword goes back; at the click
## the ink bursts and the world comes back.
func anim_one_stroke(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready")
	var paper := _custom_back(_draw_b22_paper, Vector2.ZERO, {"k": 0.0})
	sfx("shine", 0.7)
	var d0 := dim
	for i in 14:
		paper["k"] = (i + 1) / 14.0
		dim = d0 * (1.0 - (i + 1) / 14.0)
		await wait(1)
	await wait(8)
	var x0 := a.position.x
	var x1 := _far_side(d, dir, 32.0 + d.front_pad)
	var end := Vector2(d.position.x + dir * (46.0 + d.front_pad), _mid(d).y - 4.0)
	a.clones = [{"pos": a.position, "pose": a.pose.duplicate(), "facing": a.facing, "a": 0.5}]
	a.alpha = 0.0
	var ink := _custom(_draw_b22_ink, Vector2(x0 + dir * 6.0, _mid(d).y + 5.0), {"q": end, "k": 0.0})
	sfx("whoosh", 1.5)
	for i in 6:
		ink["k"] = (i + 1) / 6.0
		await wait(1)
	_light_hit(a, d)
	a.clones = []
	a.position.x = x1
	a.alpha = 1.0
	if (x1 - d.position.x) * dir > 0.0:
		a.set_pose("through", {"both": true, "lean": 28})
	else:
		a.set_pose("slash")
	d.reacting = true
	d.set_pose("ready")
	await wait(10)
	a.facing = 1 if d.position.x > a.position.x else -1
	for i in 16:
		a.set_pose("crit_ready", {"sheathed": true, "out": 1.0 - smoothstep(0.0, 1.0, (i + 1) / 16.0)})
		await wait(1)
	sfx("click", 1.2)
	impact(a, d, true)
	shake = 9.0
	ink["life"] = 0.0
	for i in 26:
		fx.append({"type": "spark", "p": Vector2(ink["p"]).lerp(end, rng.randf()), "v": Vector2(rng.randf_range(-70, 70), rng.randf_range(-110, 60)), "col": Color(0.05, 0.05, 0.08), "life": 1.0, "age": 0.0})
	for i in 18:
		paper["k"] = 1.0 - (i + 1) / 18.0
		d.reacting = true
		d.set_pose("hurt", {"crouch": 8, "lean": 20, "nod": 14})
		await wait(1)
	paper["life"] = 0.0
	await _crit_end(a, d)


## The ghoul the pure one used to be, standing up behind them at e.p: a tall blob of shadow with
## a white mask, "k" (0 to 1) how far it has risen, "bite" how far it has leaned out over them,
## "white" how much of it has been washed clean.
func _draw_b22_old_self(L: CanvasItem, e: Dictionary) -> void:
	var a := clampf(e["life"], 0.0, 1.0)
	var k: float = e["k"]
	if a <= 0.0 or k <= 0.03:
		return
	var dir: float = e["dir"]
	var g: float = e["age"]
	var p: Vector2 = e["p"]
	var bite: float = e["bite"]
	var ht := 62.0 * k
	var body := Color(0.07, 0.05, 0.11).lerp(Color(0.92, 0.96, 1.0), e["white"])
	var pts := PackedVector2Array()
	var shape := [Vector2(15, 0), Vector2(14, 0.3), Vector2(14, 0.62), Vector2(10, 0.86), Vector2(3, 1.0), Vector2(-6, 0.96), Vector2(-12, 0.78), Vector2(-15, 0.45), Vector2(-19, 0.12), Vector2(-22, 0)]
	for i in shape.size():
		var v: Vector2 = shape[i]
		pts.append(p + Vector2(dir * (v.x + bite * 30.0 * v.y * v.y) + sin(g * 5.0 + i * 1.8) * 1.4, -ht * v.y))
	_b10_poly(L, pts, Color(body, 0.92 * a))
	L.draw_polyline(pts, Color(0.55, 0.35, 0.9, 0.7 * a), 1.0)
	# one long arm, up, then over and down as it leans
	var s0 := p + Vector2(dir * (6.0 + bite * 16.0), -ht * 0.66)
	var h0 := s0 + Vector2.from_angle(lerpf(-1.9, 0.5, bite)) * Vector2(dir, 1.0) * 30.0 * k
	L.draw_line(s0, h0, Color(body, a), 6.0)
	for i in 3:
		L.draw_line(h0, h0 + (h0 - s0).normalized().rotated((i - 1) * 0.5) * 8.0, Color(0.96, 0.95, 0.9, a), 1.6)
	# the mask, with the ghouls' slanted eye and red mark
	var m := p + Vector2(dir * (8.0 + bite * 24.0), -ht * 0.82)
	var M := func(x: float, y: float) -> Vector2: return m + Vector2(x * dir, y) * 2.3 * k
	_b10_poly(L, PackedVector2Array([M.call(-1.8, -3.0), M.call(0.8, -3.6), M.call(2.8, -2.8), M.call(3.8, -1.0), M.call(3.6, 1.6), M.call(2.6, 3.0), M.call(0.2, 3.0), M.call(-1.8, 1.2), M.call(-2.4, -1.0)]), Color(0.96, 0.95, 0.9, a))
	_b10_poly(L, PackedVector2Array([M.call(1.0, -1.9), M.call(3.3, -1.5), M.call(2.9, -0.2), M.call(1.4, -0.5)]), Color(0.05, 0.03, 0.08, a))
	L.draw_circle(M.call(2.4, -1.0), 1.2 * k, Color(1.0, 0.85, 0.2, a))
	L.draw_line(M.call(0.0, -3.2), M.call(0.7, 0.6), Color(0.75, 0.1, 0.14, a), 1.4)
	L.draw_line(M.call(0.4, 1.7), M.call(3.4, 1.5), Color(0.1, 0.06, 0.1, a), 1.2)


## Pure one close critical: the ghoul it once was stands up out of its shadow, and strikes when
## it strikes: the claw, and then the sword straight through claw, shadow and foe together. The
## old shape goes white and blows away.
func anim_what_it_was(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var stop := clampf(d.position.x - dir * _reach(a, d), 16.0, W - 16.0)
	if absf(stop - a.position.x) > 2.0:
		await _run_to(a, stop, 6.0)
	a.set_pose("crit_ready")
	var old := _custom_back(_draw_b22_old_self, a.position + Vector2(-dir * 8.0, 2.0), {"k": 0.0, "bite": 0.0, "white": 0.0, "dir": float(dir)})
	sfx("roar", 1.1)
	for i in 18:
		old["k"] = smoothstep(0.0, 1.0, (i + 1) / 18.0)
		await wait(1)
	await wait(8)
	sfx("swing3", 0.7)
	for i in 7:
		old["bite"] = (i + 1) / 7.0
		await wait(1)
	_light_hit(a, d)
	_claw_fx(a, d, true)
	shake = 5.0
	d.reacting = true
	a.set_pose("windup")
	a.glint = 1.0
	for i in 9:
		d.set_pose("hurt", {"lean": -20, "crouch": 3})
		await wait(1)
	a.set_pose("slash", {"echo": 2})
	sfx("swing", 1.5)
	_arc(a, -120, 75, 30, Color(0.7, 0.88, 1.0))
	_custom(_draw_beamline, d.position + Vector2(-dir * 30.0, -46.0), {"q": d.position + Vector2(dir * 20.0, -6.0), "col": Color(0.6, 0.82, 1.0), "w": 1.6, "fade": 4.0})
	impact(a, d, true)
	flash = 0.6
	shake = 9.0
	for i in 18:
		old["white"] = minf(1.0, (i + 1) / 7.0)
		old["life"] = 1.0 - (i + 1) / 18.0
		if i % 2 == 0:
			_wisp(old["p"] + Vector2(dir * rng.randf_range(-10, 26), -rng.randf_range(8, 56)), Vector2(rng.randf_range(-8, 8), -rng.randf_range(26, 48)), Color(0.85, 0.94, 1.0))
		d.reacting = true
		d.set_pose("hurt", {"crouch": 7, "lean": 20, "nod": 14})
		await wait(1)
	old["life"] = 0.0
	await _crit_end(a, d)


# ---- the revenant ----

## Revenant far critical: he walks. No hurry, the axe dragging behind him along the ground and
## striking sparks off it; and when he gets there it comes up off the drag and then down.
func anim_axe_to_grind(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var drag := {"arm": 128, "sword": 158, "arm2": 60, "lean": 12, "crouch": 1}
	var stop := clampf(d.position.x - dir * (_reach(a, d) - 6.0), 16.0, W - 16.0)
	var k := 0
	while absf(stop - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, stop, 3.4)
		a.set_pose("run" if (k / 8) % 2 == 0 else "run2", drag)
		if k % 8 == 0:
			sfx("thud", 0.9, -8.0)
		if k % 10 == 0:
			sfx("armor", 0.7, -10.0)
		for j in 2:
			fx.append({"type": "spark", "p": Vector2(a.position.x - dir * 26.0, GROUND - 2.0), "v": Vector2(-dir * rng.randf_range(20, 90), -rng.randf_range(20, 90)), "col": Color(1.0, 0.75, 0.3), "life": 0.7, "age": 0.0})
		k += 1
		await wait(1)
	a.set_pose("lowwind")
	a.glint = 1.0
	await wait(5)
	a.set_pose("slash_up", {"echo": 2})
	sfx("swing3", 0.8)
	_arc(a, 95, -85, 32, Color(1.0, 0.8, 0.45))
	_light_hit(a, d)
	shake = 5.0
	d.reacting = true
	for i in 14:
		if not _hefty(d):
			d.position.y = GROUND - sin((i + 1) / 14.0 * PI) * 12.0
		d.set_pose("hurt", {"lean": -28, "nod": -20})
		if i == 5:
			a.set_pose("windup")
		await wait(1)
	d.position.y = GROUND
	a.set_pose("slash", {"echo": 3, "crouch": 7, "lean": 34})
	_arc(a, -120, 80, 32, Color(1.0, 0.85, 0.5))
	impact(a, d, true)
	shake = 12.0
	_sparks(_mid(d), dir, 10)
	_dust(d.position)
	await _stay_hurt(d, 18, {"crouch": 8, "lean": 24, "nod": 20})
	await _crit_end(a, d)


## Revenant close critical: the axe goes into the foe's shoulder and sticks. He plants a boot on
## them, kicks them off the blade, and steps after them to do it properly.
func anim_bury_the_hatchet(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var stop := clampf(d.position.x - dir * (_reach(a, d) - 8.0), 16.0, W - 16.0)
	if absf(stop - a.position.x) > 2.0:
		await _run_to(a, stop, 5.0)
	a.set_pose("windup")
	await wait(6)
	a.set_pose("slash", {"arm": 10, "sword": 20, "echo": 2})
	sfx("thud", 1.1)
	_arc(a, -110, 20, 28, Color(1.0, 0.85, 0.6))
	_light_hit(a, d)
	shake = 4.0
	d.reacting = true
	# stuck: he works it, twice
	for i in 12:
		a.set_pose("slash", {"arm": 10.0 + (4.0 if i % 6 < 3 else -4.0), "sword": 20, "lean": 14.0 if i % 6 < 3 else 6.0})
		d.set_pose("hurt", {"lean": 12.0 if i % 6 < 3 else 4.0, "crouch": 4})
		if i % 6 == 0:
			sfx("click", 0.6)
		await wait(1)
	a.set_pose("ready", {"kick": 1.0, "kang": -6, "lean": -16, "arm": -10, "sword": -40})
	sfx("thud", 0.8)
	_light_hit(a, d)
	await _skid(d, dir * (3.0 if _hefty(d) else 14.0), 8, {"lean": -28})
	d.reacting = true
	a.set_pose("windup", {"lean": -14})
	a.glint = 1.0
	var x1 := clampf(d.position.x - dir * (_reach(a, d) - 6.0), 16.0, W - 16.0)
	for i in 10:
		a.position.x = move_toward(a.position.x, x1, 2.4)
		d.set_pose("hurt", {"lean": -18, "crouch": 4})
		await wait(1)
	a.set_pose("slash", {"echo": 3, "crouch": 7, "lean": 36})
	sfx("thud", 0.6, 2.0)
	_arc(a, -125, 85, 32, Color(1.0, 0.85, 0.5))
	impact(a, d, true)
	shake = 12.0
	_sparks(_mid(d) + Vector2(0, -6), dir, 10)
	_dust(d.position)
	await _stay_hurt(d, 18, {"crouch": 9, "lean": 26, "nod": 22})
	await _crit_end(a, d)


# ---- the wight ----

## The wight's shadow, hat and all, lying along the ground from his feet at e.p and stretching
## out "len" px towards "dir".
func _draw_b22_long_shadow(L: CanvasItem, e: Dictionary) -> void:
	var a := clampf(e["life"], 0.0, 1.0)
	var n: float = e["len"]
	if a <= 0.0 or n < 3.0:
		return
	var p: Vector2 = e["p"]
	var dir: float = e["dir"]
	var c := Color(0.02, 0.02, 0.06, 0.88 * a)
	var P := func(f: float, y: float) -> Vector2: return p + Vector2(dir * n * f, y)
	# legs, coat, shoulders, head; the brim and the crown of the hat at the far end
	_b10_poly(L, PackedVector2Array([P.call(0.0, -2.0), P.call(0.35, -2.6), P.call(0.62, -4.4), P.call(0.68, -1.6), P.call(0.76, -1.8), P.call(0.76, 2.4), P.call(0.68, 2.2), P.call(0.62, 5.0), P.call(0.35, 3.2), P.call(0.0, 2.6)]), c)
	_b10_poly(L, PackedVector2Array([P.call(0.75, -4.6), P.call(0.79, -4.6), P.call(0.79, 5.2), P.call(0.75, 5.2)]), c)
	_b10_poly(L, PackedVector2Array([P.call(0.785, -2.8), P.call(1.0, -3.2), P.call(0.98, 3.8), P.call(0.785, 3.4)]), c)
	# the arm with the razor
	L.draw_line(P.call(0.6, -3.6), P.call(0.8, -8.0), c, 1.8)
	L.draw_line(P.call(0.8, -8.0), P.call(0.95, -9.4), c, 1.4)


## Wight far critical: he takes off his hat and bows, low. His shadow runs out along the ground
## to the foe's feet; he drops into it, and rises out of the other end razor first.
func anim_tip_of_the_hat(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	for i in 14:
		var f := smoothstep(0.0, 1.0, (i + 1) / 14.0)
		a.set_pose("idle", {"hat_hand": true, "lean": 4.0 + 42.0 * f, "nod": 20.0 * f, "arm": 110, "sword": 60, "arm2": -110.0 + 250.0 * f, "crouch": 1})
		await wait(1)
	var x1 := clampf(d.position.x - dir * (20.0 + d.front_pad), 16.0, W - 16.0)
	var sd := _custom_back(_draw_b22_long_shadow, Vector2(a.position.x, GROUND + 1.0), {"len": 0.0, "dir": float(dir)})
	sfx("dark", 0.7)
	var full := maxf(24.0, absf(d.position.x + dir * 6.0 - a.position.x))
	for i in 16:
		sd["len"] = full * smoothstep(0.0, 1.0, (i + 1) / 16.0)
		await wait(1)
	await wait(6)
	sfx("whoosh", 0.7)
	for i in 8:
		_sink(a, 60.0 * (i + 1) / 8.0)
		await wait(1)
	a.alpha = 0.0
	a.position.x = x1
	await wait(6)
	a.alpha = 1.0
	sfx("swing3", 1.2)
	for i in 5:
		_sink(a, 60.0 * (1.0 - (i + 1) / 5.0))
		a.set_pose("lowwind", {"crouch": 2})
		await wait(1)
	_sink(a, 0.0)
	a.set_pose("slash_up", {"echo": 3, "ext": 1.4})
	_arc(a, 90, -100, 26, Color(0.75, 0.95, 1.0))
	impact(a, d, true)
	flash = 0.4
	shake = 9.0
	_burst(_mid(d), 14, Color(0.7, 0.95, 1.0), Color(0.1, 0.1, 0.16), 150.0)
	sd["fade"] = 3.0
	await _skid(d, dir * (3.0 if _hefty(d) else 10.0), 18, {"lean": -34, "nod": -22})
	await _crit_end(a, d)


## Wight close critical: he takes the foe by the waist and waltzes them round, twice, the razor
## going in on every turn; then he dips them, and draws it across. (Someone too big to lead, he
## dances round instead.)
func anim_last_waltz(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var fd := d.facing
	await _crit_charge(a)
	var r := 20.0 + d.front_pad
	var stop := clampf(d.position.x - dir * r, 16.0, W - 16.0)
	if absf(stop - a.position.x) > 2.0:
		await _run_to(a, stop, 5.0)
	a.set_pose("ready", {"arm": -20, "sword": -70, "arm2": 6})
	await wait(4)
	var heavy := _hefty(d)
	var c := d.position.x if heavy else (a.position.x + d.position.x) * 0.5
	c = clampf(c, 20.0 + r, W - 20.0 - r) if heavy else clampf(c, 20.0 + r * 0.5, W - 20.0 - r * 0.5)
	var ra := r if heavy else r * 0.5
	sfx("song", 1.0, -4.0)
	d.reacting = true
	var n := 40
	var ax := a.position.x
	var dx := d.position.x
	for i in n:
		var f := (i + 1.0) / n
		var ang := f * TAU * 2.0
		var side := cos(ang)
		var ease_ := minf(1.0, f * 6.0)
		a.position = Vector2(lerpf(ax, c - dir * side * ra, ease_), GROUND - absf(sin(ang)) * 3.0)
		a.facing = dir if side >= 0.0 else -dir
		if heavy:
			d.position.x = lerpf(dx, c, ease_)
		else:
			d.position = Vector2(lerpf(dx, c + dir * side * ra, ease_), GROUND - absf(sin(ang)) * 3.0)
			d.facing = fd if side >= 0.0 else -fd
		a.set_pose("ready", {"arm": -20, "sword": -70, "arm2": 6, "lean": 4, "stance": 3.0 + absf(sin(ang)) * 6.0, "hair": 4})
		d.set_pose("hurt", {"lean": -8, "crouch": 1, "stance": 3.0 + absf(sin(ang)) * 5.0})
		if i % 20 == 10:
			sfx("swing", 1.6)
			_light_hit(a, d)
		await wait(1)
	a.facing = dir
	d.facing = fd
	a.position.y = GROUND
	d.position.y = GROUND
	# the dip
	for i in 14:
		var f := smoothstep(0.0, 1.0, minf(1.0, (i + 1) / 8.0))
		a.set_pose("ready", {"lean": 8.0 + 22.0 * f, "arm2": 14, "arm": -20.0 - 80.0 * f, "sword": -70.0 - 40.0 * f, "crouch": 3})
		d.set_pose("hurt", {"lean": -10.0 - (18.0 if heavy else 44.0) * f, "crouch": 4, "nod": -24.0 * f})
		if i == 8:
			a.glint = 1.0
		await wait(1)
	a.set_pose("slash", {"lean": 32, "arm2": 20, "echo": 3})
	sfx("swing3", 1.5)
	_arc(a, -110, 60, 24, Color(0.8, 0.97, 1.0))
	impact(a, d, true)
	flash = 0.4
	shake = 8.0
	_sparks(_mid(d), dir, 10)
	await _stay_hurt(d, 18, {"lean": -30 if heavy else -48, "crouch": 7, "nod": -26})
	await _crit_end(a, d)


# ---- the skeleton knight ----

## Skeleton knight far critical: he lifts his sword and calls, and the ghost of his old charger
## comes up under him out of the ground. One last charge, sword levelled; at the blow the horse
## goes to mist, and he lands on his own two feet.
func anim_ghost_charger(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var col: Color = a.pal["glow"]
	await _crit_charge(a)
	sfx("roar", 1.4, -4.0)
	sfx("wind", 0.8)
	for i in 6:
		_wisp(a.position + Vector2(rng.randf_range(-16, 18), -rng.randf_range(2, 20)), Vector2(rng.randf_range(-6, 6), -36), col)
	a.set_pose("crit_ready", {"horse": true, "rear": -16, "jaw": 0.8})
	a.flash = 1.0
	flash = 0.3
	await wait(16)
	a.trail = true
	sfx("thud", 0.8)
	var stop := clampf(d.position.x - dir * (_reach(a, d) + 10.0), 20.0, W - 20.0)
	var k := 0
	while absf(stop - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, stop, minf(8.0, 3.0 + k * 0.6))
		a.set_pose("charge", {"horse": true, "gallop": true, "lean": 26, "crouch": 0, "arm": 6, "sword": 6, "guard": 0.0, "jaw": 0.8})
		if k % 5 == 0:
			_dust(a.position)
			sfx("thud", 1.2, -6.0)
		if k % 2 == 0:
			_wisp(a.position + Vector2(-dir * 14.0, -rng.randf_range(6, 26)), Vector2(-dir * 30.0, -14), col)
		k += 1
		await wait(1)
	a.trail = false
	a.set_pose("thrust", {"horse": true, "gallop": true, "lean": 30, "crouch": 0, "arm": 8, "sword": 8, "jaw": 1.0, "echo": 2})
	_streak_fx(_mid(d), 46.0)
	impact(a, d, true)
	flash = 0.5
	shake = 11.0
	_sparks(_mid(d), dir, 10)
	_burst(_mid(d), 12, col, Color.WHITE, 150.0)
	await _skid(d, dir * (4.0 if _hefty(d) else 16.0), 10, {"lean": -32})
	d.reacting = true
	sfx("wind", 1.1)
	for i in 14:
		_wisp(a.position + Vector2(rng.randf_range(-18, 22), -rng.randf_range(2, 34)), Vector2(rng.randf_range(-12, 12), -rng.randf_range(24, 44)), col)
	for i in 8:
		var f := (i + 1) / 8.0
		a.position.y = GROUND - 14.0 * (1.0 - f * f)
		a.set_pose("jump", {"arm": 30, "sword": 40, "lean": 10})
		d.set_pose("hurt", {"lean": -24, "crouch": 3})
		await wait(1)
	a.position.y = GROUND
	_dust(a.position)
	sfx("click", 0.7)
	a.set_pose("slash", {"crouch": 6})
	await _stay_hurt(d, 8, {"lean": -14, "crouch": 5})
	await _crit_end(a, d)


## Skeleton knight close critical: the shield in the foe's face, and then the sword arm goes
## round and round at the shoulder like a windmill, which no one with flesh on them could do,
## catching the foe on every turn, until he brings it down for good.
func anim_loose_joints(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var stop := clampf(d.position.x - dir * (_reach(a, d) - 8.0), 16.0, W - 16.0)
	if absf(stop - a.position.x) > 2.0:
		await _run_to(a, stop, 5.0)
	a.set_pose("charge", {"guard": 1.0, "lean": 28})
	sfx("block", 0.9)
	_light_hit(a, d)
	d.reacting = true
	for i in 7:
		d.set_pose("hurt", {"lean": -18})
		await wait(1)
	var ang := -90.0
	var step := 14.0
	for i in 40:
		ang += step
		step = minf(40.0, step + 1.2)
		a.set_pose("ready", {"crank": ang, "echo": 1, "lean": 12, "crouch": 3, "jaw": 0.8 if i % 6 < 3 else 0.2, "arm2": 110})
		var turned := fposmod(ang, 360.0)
		if turned < step:  # level with the foe
			_light_hit(a, d)
			sfx("click", 0.8 + i * 0.02)
			d.set_pose("hurt", {"lean": -12.0 - (i % 2) * 8.0, "crouch": 3})
		if i % 8 == 0:
			sfx("swing", 1.0 + i * 0.015)
		await wait(1)
	a.set_pose("windup", {"jaw": 1.0})
	a.glint = 1.0
	await wait(6)
	a.set_pose("slash", {"echo": 3, "crouch": 6})
	sfx("swing3", 0.9)
	_arc(a, -130, 75, 30, Color(0.7, 1.0, 0.85))
	impact(a, d, true)
	shake = 10.0
	_sparks(_mid(d), dir, 10)
	await _stay_hurt(d, 18, {"crouch": 8, "lean": 22, "nod": 18})
	await _crit_end(a, d)
