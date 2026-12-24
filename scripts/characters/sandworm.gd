extends "res://scripts/characters/character.gd"
## A sandworm: a great ringed worm reared up out of a mound of sand, no eyes, no legs; its
## blunt head ends in a round mouth that opens into rings of inward-pointing teeth.
## Replaces draw().
##
## Pose keys: "hx", "hy" (where the head is, figure units), "hd" (degrees the mouth faces:
## 0 straight ahead, positive down), "maw" (0 to 1), "dive" (0 to 1, sunk into the sand),
## "squint" (the mouth clenched), "down" (fallen: stretched out on the sand).


func _init() -> void:
	hefty = true
	tall = 22.0
	shadow = 15.0
	K = 1.25


func poses() -> Dictionary:
	return {
		"idle": {"hx": 8.0, "hy": -40.0, "hd": 20.0, "maw": 0.1},
		"ready": {"hx": 10.0, "hy": -36.0, "hd": 30.0, "maw": 0.3},
		"run": {"hx": 12.0, "hy": -22.0, "hd": 20.0, "dive": 0.3, "maw": 0.2},
		"run2": {"hx": 12.0, "hy": -24.0, "hd": 15.0, "dive": 0.3, "maw": 0.2},
		"windup": {"hx": -2.0, "hy": -46.0, "hd": -30.0, "maw": 0.8},
		"slash": {"hx": 20.0, "hy": -24.0, "hd": 50.0, "maw": 1.0},
		"lowwind": {"hx": 6.0, "hy": -20.0, "hd": 10.0, "maw": 0.4},
		"slash_up": {"hx": 17.0, "hy": -38.0, "hd": -20.0, "maw": 1.0},
		"thrust_wind": {"hx": 0.0, "hy": -40.0, "hd": -10.0, "maw": 0.6},
		"thrust": {"hx": 22.0, "hy": -30.0, "hd": 25.0, "maw": 1.0},
		"hurt": {"hx": -4.0, "hy": -38.0, "hd": -40.0, "maw": 0.4, "squint": true},
		"dodge": {"hx": 4.0, "hy": -30.0, "hd": 10.0, "dive": 0.4},
		"crit_ready": {"hx": 2.0, "hy": -50.0, "hd": -50.0, "maw": 1.0},
		"crit_dash": {"hx": 12.0, "hy": -22.0, "hd": 20.0, "dive": 0.3, "maw": 0.6},
		"charge": {"hx": 14.0, "hy": -22.0, "hd": 20.0, "dive": 0.3, "maw": 0.6},
		"through": {"hx": 18.0, "hy": -26.0, "hd": 30.0, "maw": 1.0},
		"jump": {"hx": 6.0, "hy": -48.0, "hd": -20.0, "maw": 0.6},
		"plunge": {"hx": 20.0, "hy": -20.0, "hd": 60.0, "maw": 1.0},
		"flick": {"hx": 12.0, "hy": -34.0, "hd": 30.0, "maw": 0.3},
		"crouch_low": {"hx": 8.0, "hy": -20.0, "hd": 20.0, "dive": 0.25},
		"fallen": {"hx": 26.0, "hy": -4.0, "hd": 10.0, "down": 1.0, "squint": true},
	}


func draw(pose: Dictionary, cc: Color, flat: bool) -> void:
	p = animate(pose)
	col = cc
	mono = flat
	var down := clampf(float(p.get("down", 0.0)), 0.0, 1.0)
	var dive := clampf(float(p.get("dive", 0.0)), 0.0, 1.0)
	var maw := clampf(float(p.get("maw", 0.0)), 0.0, 1.0)
	if p.get("squint", false):
		maw = 0.0
	var wob := sin(f.t * 2.2) * 1.0 * (1.0 - down)
	var H := Vector2(float(p.get("hx", 8.0)), float(p.get("hy", -40.0)) + wob)
	var hd := deg_to_rad(float(p.get("hd", 20.0)))
	var dv := Vector2.from_angle(hd)
	var sinkp := dive * 56.0
	H.y += sinkp
	# the body: a curve from deep in the sand up to the head
	var P0 := Vector2(-7.0, 12.0).lerp(Vector2(-14.0, -3.0), down)
	var P1 := P0 + Vector2(0.0 + wob * 0.5, -30.0).lerp(Vector2(10.0, 0.0), down)
	var P2 := H - dv * 14.0
	var pts: Array[Vector2] = []
	var n := 14
	for i in n + 1:
		var u := float(i) / n
		var q := P0.bezier_interpolate(P1, P2, H, u)
		if i < n:
			q.y = q.y if down < 0.5 else minf(q.y, -lerpf(10.0, 8.0, u))
		pts.append(q)
	var rad := func(i: int) -> float: return lerpf(10.0, 8.0, float(i) / n)
	# the far side's shadow, then the body over it, segment by segment
	for i in n:
		var r: float = rad.call(i)
		var u0 := pts[i]
		var u1 := pts[i + 1]
		var cut := -r if down < 0.5 else 99.0  # the line's round end must stay above the sand too
		if u0.y > cut and u1.y > cut:
			continue
		if u0.y > cut:
			u0 = u0.lerp(u1, (u0.y - cut) / (u0.y - u1.y))
			poly([u0 + Vector2(-r, 0), u0 + Vector2(r, 0), Vector2(u0.x + r, 0.0), Vector2(u0.x - r, 0.0)], "worm")
		elif u1.y > cut:
			u1 = u1.lerp(u0, (u1.y - cut) / (u1.y - u0.y))
			poly([u1 + Vector2(-r, 0), u1 + Vector2(r, 0), Vector2(u1.x + r, 0.0), Vector2(u1.x - r, 0.0)], "worm")
		ln(u0, u1, "worm", r * 2.0)
	for i in range(1, n):
		if pts[i].y > -2.0:
			continue
		var d0 := (pts[i + 1] - pts[i - 1]).normalized()
		var nn := d0.orthogonal()
		var r: float = rad.call(i)
		# a ring across the body, and the paler underside
		dln(pts[i] + nn * r * 0.95, pts[i] - nn * r * 0.95, "ring", 1.0)
		dln(pts[i] - nn * r * 0.75 + d0 * 0.8, pts[i] - nn * r * 0.75 - d0 * 0.8, dk("worm", -0.15), 1.6)
		dln(pts[i] + nn * r * 0.6 + d0 * 0.6, pts[i] + nn * r * 0.6 - d0 * 0.6, "worm2", 1.2)
	# the head: a blunt end, its lip a ring that opens into the mouth (gone when it is all under)
	if H.y > -5.0 and down < 0.5:
		_mound(dive, down)
		return
	var nh := dv.orthogonal()
	var R0 := 8.8
	dot(H - dv * 1.0, R0, "worm")
	var lip := H + dv * 1.4
	var rx := 1.2 + maw * 2.4
	var ring: Array = []
	for i in 14:
		var a := TAU * i / 14.0
		ring.append(lip + dv * cos(a) * rx + nh * sin(a) * R0 * (0.75 + maw * 0.25))
	poly(ring, "ring")
	if maw > 0.05 and not mono:
		var inner: Array = []
		for i in 14:
			var a := TAU * i / 14.0
			inner.append(lip + dv * cos(a) * rx * 0.7 + nh * sin(a) * R0 * (0.5 + maw * 0.3))
		poly(inner, "maw")
		dot(lip + dv * 0.4, R0 * 0.25 * maw, "throat")
		# teeth all round the lip, pointing in
		for i in 10:
			var a := TAU * i / 10.0 + 0.3
			var at := lip + dv * cos(a) * rx * 0.8 + nh * sin(a) * R0 * (0.62 + maw * 0.3)
			var to := lip + dv * cos(a) * rx * 0.3 + nh * sin(a) * R0 * (0.25 + maw * 0.1)
			var side := (to - at).orthogonal().normalized() * 0.7
			poly([at + side, at - side, at.lerp(to, 0.7)], "teeth")
	else:
		dln(lip - nh * R0 * 0.6, lip + nh * R0 * 0.6, "throat", 0.8)
	for k in 2:
		dln(H - dv * (3.0 + k * 2.4) + nh * R0 * 0.9, H - dv * (3.0 + k * 2.4) - nh * R0 * 0.9, "ring", 0.9)
	f._tip = tp(lip + dv * 2.0)
	f._eye = tp(H - dv * 2.0 - nh * 3.0)
	_mound(dive, down)


## The sand it comes out of.
func _mound(dive: float, down: float) -> void:
	if down < 0.5:
		var mh := 4.0 + dive * 4.0
		var mound: Array = [Vector2(-24.0, 0.4), Vector2(-18.0, -mh * 0.6), Vector2(-11.0, -mh), Vector2(-2.0, -mh * 0.9), Vector2(5.0, -mh * 0.5), Vector2(11.0, 0.4)]
		poly(mound, "sand")
		for i in 4:
			var x := -16.0 + i * 6.0
			dln(Vector2(x, -mh * 0.35), Vector2(x + 3.0, -mh * 0.55), "sand2", 0.8)
		for i in 3:
			ddot(Vector2(-12.0 + i * 7.0 + sin(f.t * 3.0 + i) * 0.8, -mh - 1.0 - fmod(f.t * 6.0 + i * 2.0, 4.0)), 0.5, "sand2")
