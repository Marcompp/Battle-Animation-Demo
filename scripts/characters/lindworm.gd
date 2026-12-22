extends "res://scripts/characters/character.gd"
## A lindworm: a small wingless, armless dragon, all serpent from the neck down. Its tail
## lies along the ground and its neck rears up like a cobra's; a red crest runs down its
## back as on the old Wyrm, and its dragon's head has two swept-back horns, a spiny frill
## and a forked tongue. Replaces draw().
##
## Pose keys: "rise" (0 to 1, reared up), "dip" (0 to 1, head down to strike), "lunge" (px
## forward), "maw" (0 to 1), "howl" (0 to 1, head thrown back), "coil" (0 to 1, the neck
## drawn back in an S, ready to strike), "tail" (0 to 1, the tail swept round low in front),
## "stretch" (0 to 1, the whole body straight out like a thrown spear), "gallop"
## (slithering), "squint", "down" (fallen, stretched out).


func _init() -> void:
	shadow = 14.0


func poses() -> Dictionary:
	return {
		"idle": {"maw": 0.0}, "ready": {"coil": 0.3, "maw": 0.2},
		"run": {"gallop": true, "dip": 0.4, "rise": -0.2}, "run2": {"gallop": true, "dip": 0.4, "rise": -0.2},
		"windup": {"coil": 1.0, "rise": 0.3, "maw": 0.6},
		"slash": {"dip": 0.5, "lunge": 9, "maw": 1.0},
		"lowwind": {"coil": 0.6, "dip": 0.4, "maw": 0.3},
		"slash_up": {"rise": 0.4, "lunge": 7, "maw": 1.0, "howl": 0.3},
		"thrust_wind": {"coil": 0.9, "maw": 0.5},
		"thrust": {"lunge": 11, "dip": 0.3, "maw": 1.0},
		"hurt": {"rise": 0.3, "lunge": -4, "maw": 0.5, "squint": true, "howl": 0.3},
		"dodge": {"coil": 0.7, "lunge": -5, "rise": 0.2},
		"crit_ready": {"coil": 0.8, "rise": 0.6, "maw": 1.0, "howl": 0.4},
		"crit_dash": {"gallop": true, "dip": 0.5, "maw": 0.5},
		"charge": {"gallop": true, "dip": 0.5, "maw": 0.6},
		"through": {"stretch": 1.0, "maw": 1.0},
		"jump": {"stretch": 0.6, "maw": 0.6}, "plunge": {"dip": 0.8, "lunge": 8, "maw": 1.0},
		"flick": {"tail": 1.0, "maw": 0.3}, "crouch_low": {"coil": 0.5, "dip": 0.6, "rise": -0.3},
		"fallen": {"down": 1.0, "squint": true},
	}


func draw(pose: Dictionary, cc: Color, flat: bool) -> void:
	p = animate(pose)
	col = cc
	mono = flat
	var rise := float(p.get("rise", 0.0))
	var dip := float(p.get("dip", 0.0))
	var lunge := float(p.get("lunge", 0.0))
	var howl := float(p.get("howl", 0.0))
	var maw := clampf(float(p.get("maw", 0.0)), 0.0, 1.0)
	var coil := clampf(float(p.get("coil", 0.0)), 0.0, 1.0)
	var tl := clampf(float(p.get("tail", 0.0)), 0.0, 1.0)
	var st := clampf(float(p.get("stretch", 0.0)), 0.0, 1.0)
	var down := clampf(float(p.get("down", 0.0)), 0.0, 1.0)
	var gal := bool(p.get("gallop", false))
	if p.get("squint", false):
		maw = minf(maw, 0.3)
	f._pivot = Vector2(-2, -6)
	var sway := sin(f.t * 2.0) * 0.8 * (1.0 - down)
	# where the head is
	var H := Vector2(11.0 + lunge + dip * 4.0 - rise * 2.0 - coil * 7.0,
		-21.0 - rise * 6.0 + dip * 9.0 + coil * 1.0 + sway)
	H = H.lerp(Vector2(14.0, -5.0), down)
	# the body along the ground, tail tip first
	var gx := [-26.0, -21.0, -15.5, -9.5, -3.5, 2.0]
	var gy := [-1.0, -1.5, -2.2, -2.9, -3.4, -4.6]
	var ws: Array = [1.0, 2.0, 3.3, 4.6, 5.4, 5.8]
	var pts: Array = []
	for i in gx.size():
		var wv := sin(f.t * 11.0 - i * 1.3) * 1.5 if gal else sin(f.t * 2.0 - i * 0.9) * 0.35
		var q := Vector2(gx[i], gy[i] + wv * (1.0 - down))
		if tl > 0.0 and i < 5:
			# the tail swung round in front, low, to sweep the foe's legs
			var k := tl * (1.0 - i / 5.0)
			var fore := Vector2(-gx[i] * 0.95 + 2.0, -3.0 - (4 - i) * 0.4)
			q = q.lerp(fore, k) + Vector2(0, -sin(k * PI) * 5.0)
		pts.append(q)
	# the neck, rising from the body to the head; with "coil" it bends in an S
	var n0: Vector2 = pts[pts.size() - 1]
	var c1 := n0 + Vector2(4.0 + coil * 9.0, -3.0 - coil * 2.0)
	var c2 := H + Vector2(-5.0 + coil * 10.0, 7.0 + coil * 1.0)
	c1 = c1.lerp(n0 + Vector2(4.0, 0.0), down)
	c2 = c2.lerp(H + Vector2(-5.0, 0.0), down)
	for i in range(1, 6):
		var u := i / 5.0
		pts.append(n0.bezier_interpolate(c1, c2, H, u))
	ws.append_array([5.6, 5.2, 4.8, 4.4, 4.0])
	# a thrown spear: everything in one line, nose first
	if st > 0.0:
		var cnt := pts.size()
		for i in cnt:
			var line := Vector2(lerpf(-22.0, 13.0 + lunge, i / float(cnt - 1)), -13.0 + sin(f.t * 14.0 - i) * 0.6)
			pts[i] = (pts[i] as Vector2).lerp(line, st)
	var n := pts.size()
	var ground := gx.size()
	# the crest along the back, then the body over it
	for i in range(2, n - 1):
		var a: Vector2 = pts[i]
		var bq: Vector2 = pts[i + 1]
		var d0 := (bq - a).normalized()
		var nb := _belly(d0, i < ground, st)
		var w: float = ws[i]
		var base := a.lerp(bq, 0.5) - nb * w * 0.4
		var hgt := 3.0 if i % 2 == 0 else 2.2
		poly([base - d0 * 1.6, base + d0 * 1.4, base + d0 * 2.2 - nb * hgt], "mane")
	for i in n - 1:
		ln(pts[i], pts[i + 1], "scale", (float(ws[i]) + float(ws[i + 1])) * 0.5)
		dot(pts[i + 1], float(ws[i + 1]) * 0.5, "scale")
	if not mono:
		for i in range(1, n - 2):
			var a: Vector2 = pts[i]
			var bq: Vector2 = pts[i + 1]
			var d0 := (bq - a).normalized()
			var nb := _belly(d0, i < ground, st)
			var w: float = ws[i]
			var w1: float = ws[i + 1]
			# the pale belly plates, and dark scales on the back
			dln(a + nb * w * 0.3, bq + nb * w1 * 0.3, "belly", w1 * 0.34)
			dln(a + nb * w * 0.32 + d0 * 0.4, a + nb * w * 0.32 - d0 * 0.2, dk("belly", 0.25), 0.5)
			var m := a.lerp(bq, 0.5) - nb * w * 0.15
			dln(m - d0 * 0.9 - nb * 0.8, m + d0 * 0.4, "scale2", 0.6)
			dln(m - d0 * 0.9 + nb * 0.8, m + d0 * 0.4, "scale2", 0.6)
	# a little fin at the tail tip
	var e: Vector2 = pts[0]
	var ed := ((pts[0] as Vector2) - (pts[1] as Vector2)).normalized()
	poly([e - ed.orthogonal() * 1.4, e + ed * 4.0 + ed.orthogonal() * 1.2, e + ed.orthogonal() * 1.4 + ed * 0.6], "mane")
	_head(pts[n - 1], pts[n - 2], maw, howl, dip, down, st)


## Which way the belly faces at a point of the body running along d: down along the ground
## and in a straight-out lunge, forward up the neck.
func _belly(d: Vector2, on_ground: bool, st: float) -> Vector2:
	var nrm := d.orthogonal()
	var want := Vector2(0, 1) if on_ground or st > 0.5 else Vector2(1, 0.4)
	return nrm if nrm.dot(want) >= 0.0 else -nrm


## The head: a dragon's wedge of a skull, the jaw dropping open on four fangs, two horns
## swept back, a frill of spines behind the jaw, a yellow slit eye, a forked tongue.
func _head(hp: Vector2, prev: Vector2, maw: float, howl: float, dip: float, down: float, st: float) -> void:
	var hd := (hp - prev).normalized()
	hd = hd.lerp(Vector2(1, 0), 0.55 if st < 0.5 else 0.9).normalized().rotated(-howl * 0.7 + dip * 0.3 + down * 0.1)
	var hn := Vector2(hd.y, -hd.x)
	if hn.y > 0.0:
		hn = -hn  # hn points up out of the skull
	var z := 1.15
	var H := func(x: float, y: float) -> Vector2: return hp + (hd * x + hn * y) * z
	var hinge: Vector2 = H.call(-1.0, -0.6)
	var jd := hd.rotated(maw * 0.8 * (1.0 if hd.x >= 0.0 else -1.0))
	var jn := Vector2(jd.y, -jd.x)
	if jn.dot(hn) < 0.0:
		jn = -jn
	# the frill behind the jaw
	for k in 3:
		var fb: Vector2 = H.call(-2.6, 1.2 - k * 1.6)
		poly([fb + hn * 0.8, fb - hn * 0.8, fb - hd * (4.0 - absf(k - 1) * 1.0) + hn * (1.6 - k * 1.6)], "mane")
	# horns, the far one darker
	for s in 2:
		var r0: Vector2 = H.call(-1.4 + s * 1.2, 2.6)
		poly([r0 - hd * 0.9, r0 + hd * 1.0, H.call(-7.0 + s * 1.4, 5.4 - s * 0.6)], dk("horn", 0.3) if s == 0 else "horn")
	# the open mouth, the lower jaw and its fangs
	if maw > 0.15 and not mono:
		dpoly([hinge, H.call(6.0, -0.4), hinge + jd * 6.4 * z], "mouth")
		for k in 2:
			var fb: Vector2 = H.call(3.4 + k * 1.8, -0.5)
			dpoly([fb - hd * 0.4, fb + hd * 0.4, fb - hn * (1.8 - k * 0.5)], "teeth")
		var lb := hinge + jd * 4.6 * z
		dpoly([lb - jd * 0.4, lb + jd * 0.4, lb + jn * 1.5], "teeth")
	poly([hinge + jn * 0.6, hinge + jd * 6.8 * z + jn * 0.2, hinge + jd * 6.4 * z - jn * 1.0, hinge - jn * 1.2], "scale")
	dln(hinge - jn * 0.6 + jd * 0.6, hinge + jd * 6.0 * z - jn * 0.5, "belly", 0.8)
	# the skull
	poly([H.call(-3.0, 2.2), H.call(1.6, 2.8), H.call(5.0, 1.6), H.call(7.2, 0.6), H.call(7.2, -0.6), H.call(1.0, -1.4), H.call(-2.6, -1.4)], "scale")
	dln(H.call(1.4, 2.2), H.call(6.4, 0.6), "scale2", 0.6)
	ddot(H.call(6.4, 0.3), 0.35, "scale2")
	# a forked tongue that flickers out when the mouth is shut
	var tongue := maxf(0.0, sin(f.t * 5.0)) if maw < 0.2 and down < 0.5 else 0.0
	if tongue > 0.3 and not mono:
		var t0: Vector2 = H.call(7.0, -0.4)
		var t1 := t0 + hd * 3.0 * tongue
		dln(t0, t1, "tongue", 0.5)
		dln(t1, t1 + (hd + hn * 0.6).normalized() * 1.2, "tongue", 0.4)
		dln(t1, t1 + (hd - hn * 0.6).normalized() * 1.2, "tongue", 0.4)
	var eye: Vector2 = H.call(2.0, 1.0)
	f._eye = tp(eye)
	if p.get("squint", false) or down > 0.5:
		dln(eye - hd * 0.8, eye + hd * 0.8, "scale2", 0.6)
	else:
		ddot(eye, 1.0, "eye")
		dln(eye - hn * 0.6, eye + hn * 0.6, Color(0.1, 0.05, 0.02), 0.4)
	f._tip = tp(H.call(7.4, -0.6))
