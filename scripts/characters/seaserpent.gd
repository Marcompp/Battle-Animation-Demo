extends "res://scripts/characters/character.gd"
## A sea serpent, rearing up out of a patch of sea it brings with it, as the sandworm rears out
## of its sand (sandworm.gd). A long teal neck with a pale belly, a red fin running down its
## back like the old wyrm's crest and the lindworm's, one coil of its body arching out of the
## water behind it and the fin of its tail beyond that; its head is long-jawed and toothy, with
## a fan of fin behind the skull and two trailing barbels. Replaces draw().
##
## Pose keys: "hx", "hy" (where the head is, figure units), "hd" (degrees the snout points: 0
## straight ahead, positive down), "maw" (0 to 1), "dive" (0 to 1, sunk under the water),
## "squint", "down" (fallen: lying out along the water).


func _init() -> void:
	hefty = true
	tall = 16.0
	shadow = 18.0
	K = 1.2


func poses() -> Dictionary:
	return {
		"idle": {"hx": 8.0, "hy": -34.0, "hd": 15.0, "maw": 0.0},
		"ready": {"hx": 10.0, "hy": -31.0, "hd": 22.0, "maw": 0.2},
		"run": {"hx": 12.0, "hy": -18.0, "hd": 10.0, "dive": 0.3, "maw": 0.1},
		"run2": {"hx": 12.0, "hy": -20.0, "hd": 6.0, "dive": 0.3, "maw": 0.1},
		"windup": {"hx": -1.0, "hy": -40.0, "hd": -25.0, "maw": 0.8},
		"slash": {"hx": 19.0, "hy": -20.0, "hd": 45.0, "maw": 1.0},
		"lowwind": {"hx": 6.0, "hy": -18.0, "hd": 8.0, "maw": 0.4},
		"slash_up": {"hx": 17.0, "hy": -33.0, "hd": -20.0, "maw": 1.0},
		"thrust_wind": {"hx": 0.0, "hy": -34.0, "hd": -10.0, "maw": 0.6},
		"thrust": {"hx": 21.0, "hy": -25.0, "hd": 22.0, "maw": 1.0},
		"hurt": {"hx": -3.0, "hy": -32.0, "hd": -35.0, "maw": 0.4, "squint": true},
		"dodge": {"hx": 3.0, "hy": -26.0, "hd": 10.0, "dive": 0.4},
		"crit_ready": {"hx": 2.0, "hy": -44.0, "hd": -40.0, "maw": 1.0},
		"crit_dash": {"hx": 12.0, "hy": -18.0, "hd": 15.0, "dive": 0.3, "maw": 0.6},
		"charge": {"hx": 14.0, "hy": -18.0, "hd": 15.0, "dive": 0.3, "maw": 0.6},
		"through": {"hx": 18.0, "hy": -22.0, "hd": 25.0, "maw": 1.0},
		"jump": {"hx": 6.0, "hy": -42.0, "hd": -20.0, "maw": 0.6},
		"plunge": {"hx": 19.0, "hy": -16.0, "hd": 55.0, "maw": 1.0},
		"flick": {"hx": 12.0, "hy": -29.0, "hd": 25.0, "maw": 0.3},
		"crouch_low": {"hx": 8.0, "hy": -16.0, "hd": 15.0, "dive": 0.25},
		"fallen": {"hx": 22.0, "hy": -4.0, "hd": 5.0, "down": 1.0, "squint": true},
	}


var down := 0.0
var dive := 0.0


func draw(pose: Dictionary, cc: Color, flat: bool) -> void:
	p = animate(pose)
	col = cc
	mono = flat
	down = clampf(float(p.get("down", 0.0)), 0.0, 1.0)
	dive = clampf(float(p.get("dive", 0.0)), 0.0, 1.0)
	var maw := clampf(float(p.get("maw", 0.0)), 0.0, 1.0)
	if p.get("squint", false):
		maw = minf(maw, 0.2)
	var wob := sin(f.t * 2.0) * 1.0 * (1.0 - down)
	var H := Vector2(float(p.get("hx", 8.0)), float(p.get("hy", -34.0)) + wob + dive * 46.0)
	var dv := Vector2.from_angle(deg_to_rad(float(p.get("hd", 15.0))))
	pool(false)
	tail_fin()
	hump()
	# the neck: a curve from under the water up to the head
	var P0 := Vector2(-5.0, 8.0).lerp(Vector2(-10.0, -1.0), down)
	var P1 := P0 + Vector2(-1.0 + wob * 0.4, -26.0).lerp(Vector2(10.0, 0.0), down)
	var P2 := H - dv * 12.0
	var pts: Array[Vector2] = []
	var n := 14
	for i in n + 1:
		var u := float(i) / n
		pts.append(P0.bezier_interpolate(P1, P2, H, u))
	var rad := func(i: int) -> float: return lerpf(5.4, 3.6, float(i) / n)
	for i in n:
		wet_ln(pts[i], pts[i + 1], "scale", rad.call(i) * 2.0)
	for i in range(1, n):
		if pts[i].y > -1.0:
			continue
		var d0 := (pts[i + 1] - pts[i - 1]).normalized()
		var nb := Vector2(d0.y, -d0.x)  # towards the back
		if nb.x > 0.3:
			nb = -nb
		var r: float = rad.call(i)
		# the belly, scales, and the fin down the back
		dln(pts[i] - nb * r * 0.6 + d0 * 0.7, pts[i] - nb * r * 0.6 - d0 * 0.7, "belly", r * 0.7)
		if i % 2 == 0:
			dln(pts[i] + nb * r * 0.2, pts[i] + nb * r * 0.2 + d0 * 1.2 - nb * 0.8, "scale2", 0.6)
		if i % 2 == 1 and i < n - 1:
			var base := pts[i] + nb * r * 0.8
			poly([base - d0 * 1.4, base + d0 * 1.4, base + nb * (2.2 + sin(f.t * 3.0 + i) * 0.3) - d0 * 0.8], "crest")
	if H.y > -3.0 and down < 0.5:
		pool(true)
		return
	head_at(H, dv, maw)
	pool(true)


## A piece of the body from u to v, as much of it as is above the water: a piece that crosses
## the waterline is cut off flat there, round end and all, so nothing shows under the pool.
func wet_ln(u: Vector2, v: Vector2, k: Variant, w: float) -> void:
	var wl := 0.5
	if u.y > wl and v.y > wl:
		return
	if u.y <= wl and v.y <= wl:
		ln(u, v, k, w)
		return
	var hi := u if u.y <= wl else v
	var lo := v if u.y <= wl else u
	var dir := (lo - hi).normalized()
	var nrm := Vector2(-dir.y, dir.x) * w * 0.5
	var quad: Array = []
	for e: Vector2 in [hi + nrm, hi - nrm]:
		quad.append(e)
	for e: Vector2 in [hi - nrm, hi + nrm]:
		var s := clampf((wl - e.y) / maxf(dir.y, 0.05), 0.0, w * 4.0)
		quad.append(e + dir * s)
	poly(quad, k)
	dot(hi, w * 0.5, k)


## The water round its body: the far half before it is drawn, the near half and the foam after,
## so that it comes up out of the middle.
func pool(near: bool) -> void:
	var cx := -6.0
	var rx := 21.0
	var ry := 3.2
	var pts: Array = []
	for i in 13:
		var a := PI * i / 12.0 * (1.0 if near else -1.0)
		var wv := sin(f.t * 3.0 + i * 1.3) * 0.3
		pts.append(Vector2(cx + cos(a) * rx, sin(a) * ry + wv - 0.4))
	poly(pts, "water" if near else dk("water", 0.2))
	if near:
		dln(Vector2(cx - rx * 0.6, 0.6), Vector2(cx - rx * 0.2, 1.0), "water2", 0.6)
		dln(Vector2(cx + rx * 0.1, 1.2), Vector2(cx + rx * 0.5, 0.8), "water2", 0.6)
		for i in 6:
			var x := cx - rx + 4.0 + i * (rx * 2.0 - 8.0) / 5.0
			var y := -0.6 + sin(f.t * 4.0 + i * 2.1) * 0.4
			ddot(Vector2(x, y), 0.7, "foam")
		ln(Vector2(cx - rx + 1.0, -0.4), Vector2(cx - rx + 4.0, -0.8 + sin(f.t * 3.0) * 0.3), "foam", 0.8)
		ln(Vector2(cx + rx - 4.0, -0.8 + sin(f.t * 3.0 + 1.0) * 0.3), Vector2(cx + rx - 1.0, -0.4), "foam", 0.8)


## One coil of the body arching out of the water behind the neck, fin along its top.
func hump() -> void:
	var sink := dive * 14.0 + down * 6.0
	var c0 := Vector2(-18.0, 2.0 + sink)
	var pts: Array = []
	for i in 9:
		var a := PI + PI * i / 8.0
		pts.append(c0 + Vector2(cos(a) * 6.0, sin(a) * (11.0 + sin(f.t * 2.0) * 0.6)))
	for i in 8:
		wet_ln(pts[i], pts[i + 1], dk("scale", 0.15), 6.0)
	for i in range(2, 7):
		var u: Vector2 = pts[i]
		if u.y > -2.0:
			continue
		var d0: Vector2 = ((pts[i + 1] as Vector2) - (pts[i - 1] as Vector2)).normalized()
		var nb := Vector2(d0.y, -d0.x)
		if nb.y > 0.0:
			nb = -nb
		poly([u + nb * 2.4 - d0 * 1.2, u + nb * 2.4 + d0 * 1.2, u + nb * 4.6 - d0 * 0.6], dk("crest", 0.2))
		dln(u - nb * 1.6 - d0 * 0.6, u - nb * 1.6 + d0 * 0.6, "belly", 1.0)


## The fin of the tail, standing up out of the water at the far end.
func tail_fin() -> void:
	var sink := dive * 10.0 + down * 4.0
	var b0 := Vector2(-27.0, 0.0 + sink)
	var flick := sin(f.t * 2.6) * 0.8
	if b0.y > 2.0:
		return
	poly([b0 + Vector2(-1.2, 0.0), b0 + Vector2(1.6, 0.0), b0 + Vector2(-2.0 + flick, -6.0), b0 + Vector2(-1.0, -2.6), b0 + Vector2(-4.0 + flick, -4.6)], dk("crest", 0.15))


## The head: a long skull, a jaw that drops with "maw", teeth, a fan of fin behind it, an eye.
func head_at(H: Vector2, dv: Vector2, maw: float) -> void:
	var nu := Vector2(dv.y, -dv.x)  # the top of the head
	# the fin behind the skull, and the barbels under it
	var fb := H - dv * 2.4 + nu * 2.2
	poly([fb, fb - dv * 4.6 + nu * 3.6, fb - dv * 3.0 + nu * 1.6, fb - dv * 5.0 + nu * 1.0, fb - dv * 2.6 - nu * 0.6], "crest")
	dln(fb, fb - dv * 4.2 + nu * 3.2, dk("crest", 0.3), 0.4)
	for k in 2:
		var at := H + dv * (4.0 - k * 1.4) - nu * 1.6
		var sway := sin(f.t * 3.0 + k) * 0.8
		ribbon([at, at - dv * 2.0 - nu * 2.0, at - dv * 4.0 - nu * (3.0 + sway)], dk("scale", 0.2), 0.6, 0.3)
	# the lower jaw, swung open
	var hinge := H + dv * 0.6 - nu * 0.8
	var jd := dv.rotated(maw * 0.65)
	var jn := Vector2(jd.y, -jd.x)
	poly([hinge + jn * 0.6, hinge + jd * 7.2 + jn * 0.2, hinge + jd * 7.0 - jn * 0.9, hinge - jn * 1.6], "scale2")
	if maw > 0.15:
		dpoly([hinge + jn * 0.5, H + dv * 7.4 - nu * 0.4, hinge + jd * 6.6 + jn * 0.1], "mouth")
		for i in 4:
			var t := hinge + jd * (2.0 + i * 1.4) + jn * 0.2
			dpoly([t, t + jd * 0.6, t + jn * 0.9 + jd * 0.3], "teeth")
	# the skull and upper jaw
	var sk: Array = []
	for i in 10:
		var a := TAU * i / 10.0
		sk.append(H + dv * cos(a) * 3.6 + nu * sin(a) * 2.6)
	poly(sk, "scale")
	poly([H + nu * 2.0, H + dv * 7.6 + nu * 0.2, H + dv * 7.8 - nu * 0.6, H - nu * 0.8], "scale")
	dpoly([H + dv * 2.0 - nu * 0.8, H + dv * 7.6 - nu * 0.6, H + dv * 7.0 - nu * 0.2, H + dv * 2.0 - nu * 0.2], "belly")
	if maw > 0.15:
		for i in 4:
			var t := H + dv * (2.4 + i * 1.4) - nu * 0.7
			dpoly([t, t + dv * 0.6, t - nu * 0.9 + dv * 0.3], "teeth")
	ddot(H + dv * 7.0 + nu * 0.1, 0.35, "scale2")  # the nostril
	var e := H + dv * 1.6 + nu * 0.8
	if p.get("squint", false) or down > 0.5:
		dln(e - dv * 0.7, e + dv * 0.7, "scale2", 0.6)
	else:
		ddot(e, 0.8, "eye")
		ddot(e + dv * 0.2, 0.35, Color(0.05, 0.05, 0.05))
	dln(e - dv * 0.8 + nu * 0.9, e + dv * 1.2 + nu * 0.6, "scale2", 0.6)
	f._tip = tp(H + dv * 8.0)
	f._eye = tp(e)
