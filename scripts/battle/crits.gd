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
