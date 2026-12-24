extends "res://scripts/characters/character.gd"
## A snowman: three balls of snow, coal for eyes, buttons and a crooked grin, a carrot nose, a red
## scarf, a battered top hat, and two branches for arms. No legs: it hops ("hop" in the pose), and
## squashes as it lands. "headless" takes its head off its shoulders, "held" (a figure-space
## point) puts that head there; "gape" (0 to 1) opens the mouth.


func _init() -> void:
	arm_len = 8.0
	arm2_rest = 150
	shadow = 12.0
	K = 1.08


func poses() -> Dictionary:
	return {
		"idle": {"lean": 0, "crouch": 0, "stance": 4, "arm": -24, "arm2": -150},
		"ready": {"lean": 6, "crouch": 1, "stance": 4, "arm": -4, "arm2": -160},
		"run": {"lean": 14, "crouch": 0, "arm": -30, "arm2": -150, "hop": 1.0},
		"run2": {"lean": 14, "crouch": 0, "arm": -30, "arm2": -150, "hop": 1.0},
		"windup": {"lean": -16, "crouch": 2, "arm": -66, "arm2": -60},
		"slash": {"lean": 26, "crouch": 2, "arm": 24, "arm2": 170, "ext": 1.0},
		"lowwind": {"lean": 4, "crouch": 4, "arm": 130, "arm2": 160},
		"slash_up": {"lean": 10, "crouch": 0, "arm": -44, "arm2": 160, "ext": 1.0},
		"thrust_wind": {"lean": -14, "crouch": 2, "arm": -60, "arm2": -150},
		"thrust": {"lean": 22, "crouch": 1, "arm": 0, "arm2": 170, "ext": 1.6},
		"crit_ready": {"lean": -6, "crouch": 1, "arm": -60, "arm2": -120, "gape": 1.0},
		"crit_dash": {"lean": 26, "crouch": 0, "arm": -10, "arm2": -160},
		"charge": {"lean": 26, "crouch": 0, "arm": -10, "arm2": -160},
		"jump": {"lean": 0, "crouch": 0, "arm": -60, "arm2": -120},
		"plunge": {"lean": 10, "crouch": 0, "arm": -70, "arm2": -110},
		"dodge": {"lean": -22, "crouch": 0, "arm": -40, "arm2": -140},
		"hurt": {"lean": -20, "crouch": 2, "arm": -30, "arm2": -120, "gape": 0.7},
		"fallen": {"lean": 0, "crouch": 0, "arm": 20, "arm2": 160, "melt": 1.0},
	}


## The hop itself: up on a sine, and flattened at the bottom of it.
func animate(q: Dictionary) -> Dictionary:
	if float(q.get("hop", 0.0)) <= 0.0:
		return q
	var r := q.duplicate()
	var s := absf(sin(f.t * 11.0))
	r["air"] = s * 5.0
	r["crouch"] = 3.0 * (1.0 - minf(1.0, s * 2.5))
	return r


var low: Vector2
var mid: Vector2


func _skeleton() -> void:
	super()
	var cr := float(p["crouch"])
	var air := Vector2(0, -float(p.get("air", 0.0)))
	low = Vector2(0, -6.6 + cr * 0.3) + air
	mid = low + up * (9.6 - cr * 0.5) + fwd * 0.2
	head = mid + up * (8.2 - cr * 0.2) + fwd * 0.3
	hip = low
	sh = mid + up * 1.4
	var ad := Vector2.from_angle(deg_to_rad(float(p["arm"])))
	hand = sh + fwd * 3.6 + ad * (arm_len + float(p.get("ext", 0.0)))
	back = sh - fwd * 3.6 + Vector2.from_angle(deg_to_rad(float(p.get("arm2", -150.0)))) * arm_len


## A ball of snow, r wide, a little flattened, blue in its own shade.
func _ball(c0: Vector2, r: float, sq: float) -> void:
	var pts: Array = []
	for i in 18:
		var a := TAU * i / 18.0
		pts.append(c0 + Vector2(cos(a) * r * (1.0 + sq), sin(a) * r * (1.0 - sq)))
	poly(pts, "snow2")
	if not mono:
		var hi: Array = []
		for v: Vector2 in pts:
			hi.append(c0 + (v - c0) * 0.84 + Vector2(-0.7, -0.9))
		poly(hi, "snow")


func draw(pose: Dictionary, c0: Color, flat: bool) -> void:
	p = animate(pose)
	col = c0
	mono = flat
	_skeleton()
	f._eye = tp(h(1.6, -0.8))
	if float(p.get("melt", 0.0)) > 0.0:
		_melted()
		return
	_branch(sh - fwd * 3.0, back, true)
	var cr := float(p["crouch"]) * 0.02
	_ball(low, 7.0, 0.05 + cr)
	_ball(mid, 5.4, 0.03 + cr)
	for i in 3:
		ddot(mid + fwd * 3.4 + up * (2.6 - i * 2.4), 0.75, "coal")
	if not p.get("headless", false):
		_head(head, nod)
	elif p.has("held"):
		_head(p["held"], float(p.get("spin", 0.0)))
	_scarf()
	_branch(sh + fwd * 3.0, hand, false)
	f._tip = tp(hand)


func _scarf() -> void:
	var n0 := mid + up * 4.6
	ln(n0 - fwd * 3.6, n0 + fwd * 3.8, "band", 2.4)
	dln(n0 - fwd * 3.4 - up * 0.8, n0 + fwd * 3.6 - up * 0.8, dk("band", 0.25), 0.7)
	var s := sin(f.t * 3.0) * 0.7
	ribbon([n0 - fwd * 2.6, n0 - fwd * 5.0 + Vector2(-hf * 0.8, 2.4 + s), n0 - fwd * 5.6 + Vector2(-hf * 1.6, 6.0 - s)], "band", 2.2, 1.9)


## The head on its own at c0, turned by "a".
func _head(c0: Vector2, a: float) -> void:
	_ball(c0, 4.3, 0.02)
	var q := func(x: float, y: float) -> Vector2: return c0 + Vector2(x, y).rotated(a)
	ddot(q.call(0.6, -1.0), 0.85, "coal")
	ddot(q.call(2.9, -1.0), 0.75, "coal")
	poly([q.call(2.0, -0.2), q.call(8.0, 0.9), q.call(2.0, 1.5)], "carrot")
	dln(q.call(3.6, 0.2), q.call(3.6, 1.0), dk("carrot", 0.25), 0.5)
	var g := float(p.get("gape", 0.0))
	if g > 0.1:
		ddot(q.call(1.6, 2.6), 0.7 + g * 0.6, "coal")
	else:
		for i in 4:
			ddot(q.call(-0.2 + i * 1.0, 2.2 + sin(i / 3.0 * PI) * 0.6), 0.45, "coal")
	# the hat, dented, a sprig of holly in the band
	poly([q.call(-3.0, -3.2), q.call(-3.4, -8.8), q.call(-0.6, -8.0), q.call(2.8, -9.2), q.call(2.8, -3.4)], "hat")
	ln(q.call(-5.0, -3.0), q.call(5.0, -3.5), "hat", 1.4)
	dln(q.call(-3.0, -4.4), q.call(2.8, -4.6), "band", 1.3)
	ddot(q.call(1.4, -5.2), 0.8, "leaf")
	ddot(q.call(2.2, -4.6), 0.6, "berry")


## A branch for an arm, with two twigs for fingers and one spare.
func _branch(from: Vector2, to: Vector2, rear: bool) -> void:
	var k: Variant = dk("wood", 0.25) if rear else "wood"
	var v := (to - from).normalized()
	var elbow := from.lerp(to, 0.5) + Vector2(0, 0.9)
	ln(from, elbow, k, 1.5)
	ln(elbow, to, k, 1.2)
	ln(elbow, elbow + v.rotated(-0.9) * 2.6, k, 0.8)
	for i in 3:
		ln(to, to + v.rotated((i - 1) * 0.6) * 2.8, k, 0.9)


## Beaten: a heap of slush, the hat on top of it, the carrot and the coal lying in it.
func _melted() -> void:
	var pts: Array = [Vector2(-13, 0.4)]
	for i in 9:
		var u := i / 8.0
		pts.append(Vector2(lerpf(-12.0, 12.0, u), -sin(u * PI) * 6.4 - (1.2 if i % 2 == 0 else 0.0)))
	pts.append(Vector2(13, 0.4))
	poly(pts, "snow2")
	dpoly([Vector2(-9, -0.6), Vector2(-6, -4.4), Vector2(-1, -6.2), Vector2(4, -5.2), Vector2(7, -2.6), Vector2(3, -1.4)], "snow")
	ln(Vector2(-10, -1.4), Vector2(-15, -5.0), "wood", 1.3)
	ln(Vector2(9, -1.6), Vector2(15, -3.6), "wood", 1.3)
	poly([Vector2(5.0, -4.0), Vector2(11.0, -2.0), Vector2(5.4, -2.0)], "carrot")
	ddot(Vector2(1.6, -3.4), 0.9, "coal")
	ddot(Vector2(4.0, -3.0), 0.8, "coal")
	ln(Vector2(-7, -3.2), Vector2(0, -2.2), "band", 2.0)
	var q := Vector2(-2.4, -7.0)
	poly([q + Vector2(-3.4, 0.2), q + Vector2(-4.6, -5.2), q + Vector2(1.2, -6.4), q + Vector2(2.6, -1.0)], "hat")
	ln(q + Vector2(-5.4, 0.9), q + Vector2(4.6, -1.4), "hat", 1.4)
	dln(q + Vector2(-3.7, -1.0), q + Vector2(2.3, -2.2), "band", 1.2)
	f._tip = tp(q)
