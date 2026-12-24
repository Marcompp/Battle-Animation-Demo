extends "res://scripts/characters/character.gd"
## The eldritch terror: a hunched giant out of the deep, built like the kaiju (kaiju.gd) but
## wrong. Green scaly hide, a bulbous octopus head with two slit eyes that glow, a beard of
## face tentacles that never stop writhing (the kraken's arms, small), stunted bat wings on
## its back, long arms with hooked claws. Replaces draw().
##
## Pose keys: "gallop" (a lumbering stride), "rise" (0 to 1, chest up), "dip" (0 to 1, chest
## and head down), "lunge" (px forward), "swipe" (-1 to 1, the near arm drawn back or raked
## forward), "wings" (0 to 1, spread), "maw" (0 to 1, the tentacles part on the beak),
## "reach" (0 to 1, the face tentacles shoot forward), "glow" (0 to 1, the eyes blaze),
## "squint", "down" (fallen).


func _init() -> void:
	hefty = true
	tall = 22.0
	shadow = 18.0
	K = 1.05


func poses() -> Dictionary:
	return {
		"idle": {}, "ready": {"dip": 0.15, "swipe": -0.2, "wings": 0.2},
		"run": {"gallop": true, "dip": 0.25}, "run2": {"gallop": true, "dip": 0.25},
		"windup": {"rise": 0.4, "swipe": -1.0, "lunge": -2, "wings": 0.6, "maw": 0.4},
		"slash": {"dip": 0.45, "lunge": 7, "swipe": 1.0, "maw": 0.6},
		"lowwind": {"dip": 0.55, "lunge": -3, "swipe": 0.3},
		"slash_up": {"rise": 0.3, "lunge": 5, "swipe": -0.6, "maw": 0.6},
		"thrust_wind": {"rise": 0.2, "lunge": -3, "swipe": -0.5, "maw": 0.3},
		"thrust": {"dip": 0.35, "lunge": 8, "swipe": 0.6, "maw": 0.8, "reach": 0.5},
		"hurt": {"rise": 0.35, "lunge": -3, "squint": true, "swipe": -0.3, "maw": 0.5},
		"dodge": {"rise": 0.2, "lunge": -5, "wings": 0.5},
		"crit_ready": {"rise": 0.5, "maw": 1.0, "glow": 1.0, "wings": 1.0, "swipe": -0.8},
		"crit_dash": {"gallop": true, "dip": 0.4, "wings": 0.5}, "charge": {"gallop": true, "dip": 0.5, "wings": 0.6},
		"through": {"gallop": true, "dip": 0.3, "maw": 1.0},
		"jump": {"rise": 0.3, "wings": 1.0}, "plunge": {"dip": 0.5, "swipe": 1.0, "maw": 1.0},
		"flick": {"swipe": 0.4}, "crouch_low": {"dip": 0.6},
		"fallen": {"down": 1.0, "squint": true},
	}


var tilt := 0.0
var piv := Vector2.ZERO
var gl := 0.0
var ph := 0.0
var gal := false
var down := 0.0
var sink := 0.0


## A point of the upper body (everything over the hips), tipped by rise and dip.
func T(x: float, y: float) -> Vector2:
	return piv + (Vector2(x, y) - piv).rotated(tilt)


func draw(pose: Dictionary, cc: Color, flat: bool) -> void:
	p = animate(pose)
	col = cc
	mono = flat
	gal = bool(p.get("gallop", false))
	ph = f.t * 2.0 if gal else 0.0
	down = clampf(float(p.get("down", 0.0)), 0.0, 1.0)
	gl = clampf(float(p.get("glow", 0.0)), 0.0, 1.0)
	var rise := float(p.get("rise", 0.0))
	var dip := float(p.get("dip", 0.0))
	var bob := absf(sin(ph * TAU)) * 1.4 if gal else 0.0
	sink = down * 12.0
	f._base += Vector2(float(p.get("lunge", 0.0)), sink - bob) * K
	piv = Vector2(-1, -22)
	f._pivot = piv * K
	tilt = deg_to_rad(dip * 24.0 - rise * 20.0 + down * 50.0)
	var breath := sin(f.t * 1.6) * 0.5
	var floor_y := -sink
	var sw0 := float(p.get("swipe", 0.0))
	_wings(clampf(float(p.get("wings", 0.0)), 0.0, 1.0), breath)
	_leg(Vector2(1.0, -22.0), Vector2(6.0, floor_y), ph + 0.5, true)
	_arm(T(7.0, -42.0), -0.2 + sw0 * 0.3, true)
	_body(breath)
	_leg(Vector2(-3.0, -21.5), Vector2(0.5, floor_y), ph, false)
	_head(dip, rise, breath)
	_arm(T(8.0, -41.0), sw0, false)


## Stunted bat wings on its back: a bony finger or two and a torn membrane, folded at rest.
func _wings(spread: float, breath: float) -> void:
	for s in 2:
		var root := T(-5.0 + s * 2.0, -42.0)
		var flap := sin(f.t * (6.0 if gal else 1.4) + s) * 0.08
		var ang := lerpf(-1.9, -2.6, spread) + flap - s * 0.25
		var reach := lerpf(9.0, 15.0, spread)
		var el := root + Vector2.from_angle(ang) * reach * 0.55
		var tipq := el + Vector2.from_angle(ang + lerpf(0.9, 0.35, spread)) * reach
		var lowq := root + Vector2.from_angle(ang - lerpf(1.3, 1.0, spread)) * reach * 0.8 + Vector2(0, breath)
		var k: Variant = dk("wing", 0.3) if s == 0 else "wing"
		poly([root, el, tipq, tipq.lerp(lowq, 0.35) + Vector2(1.0, 1.6), tipq.lerp(lowq, 0.7) + Vector2(-0.4, 0.6), lowq], k)
		ln(root, el, dk("hide", 0.2), 1.4)
		ln(el, tipq, dk("hide", 0.2), 1.0)
		dln(el, tipq.lerp(lowq, 0.4), dk("hide", 0.2), 0.6)


## The trunk: hunched and heavy, scales and a paler belly, a dim rune glowing on its chest.
func _body(breath: float) -> void:
	poly([T(-8.0, -20.0), T(-9.0, -30.0), T(-7.0, -40.0), T(-2.0, -47.0), T(4.0, -50.0 - breath), T(9.0, -48.0),
		T(12.0, -41.0), T(12.5, -33.0 + breath * 0.5), T(10.0, -24.0), T(5.0, -18.0), T(-3.0, -16.5)], "hide")
	poly([T(11.8, -40.0), T(12.4, -33.0 + breath * 0.5), T(10.0, -24.5), T(5.6, -19.0), T(2.6, -19.6), T(5.8, -26.0), T(7.6, -33.0), T(8.0, -40.0)], "belly")
	for i in 4:
		var y := -38.0 + i * 4.6
		dln(T(8.0 - i * 0.4, y), T(12.2 - i * 0.6, y + 0.6), dk("belly", 0.25), 0.6)
	# scales on the flank
	for i in 6:
		var at := T(-5.0 + (i % 3) * 3.0, -26.0 - int(i / 3.0) * 6.0 - (i % 2) * 2.0)
		dln(at, at + Vector2(1.2, 0.8), "hide2", 0.7)
		dln(at, at + Vector2(-1.2, 0.8), "hide2", 0.7)
	dln(T(-8.0, -24.0), T(-6.4, -38.0), "hide2", 1.2)


## The head: a bulbous mantle swept back over the shoulders, slit eyes glowing, and a beard
## of face tentacles round a hooked beak, writhing; "reach" flings them forward.
func _head(dip: float, rise: float, breath: float) -> void:
	var nb := T(6.0, -46.0)
	var hd := T(11.0, -58.0) + Vector2(dip * 2.0, dip * 2.0)
	var ha := tilt * 0.5 + rise * deg_to_rad(6.0)
	if down > 0.5:
		ha = deg_to_rad(40.0)
	var maw := clampf(float(p.get("maw", 0.0)), 0.0, 1.0)
	var reach := clampf(float(p.get("reach", 0.0)), 0.0, 1.0)
	var U := func(x: float, y: float) -> Vector2: return hd + Vector2(x, y).rotated(ha)
	ln(nb, hd, "hide", 7.0)
	# the tentacles: the far ones first, darker
	var mouth: Vector2 = U.call(4.4, 3.0)
	for pass_i in 2:
		for k in 6:
			if (k % 2 == 0) != (pass_i == 0):
				continue
			var spread := (k - 2.5) * (0.22 + maw * 0.14)
			var dir := Vector2.from_angle(ha + PI * 0.5 - 0.35 + spread)  # hanging down and a little forward
			var ahead := Vector2.from_angle(ha + (k - 2.5) * 0.08)
			var length := 13.0 + (2.5 - absf(k - 2.5)) * 2.2
			var pts: Array = []
			for i in 7:
				var u := i / 6.0
				var wr := sin(f.t * 3.4 + k * 1.3 - u * 4.0) * 1.4 * u
				var hang := mouth + dir * length * u + dir.orthogonal() * wr
				var shot := mouth + ahead * (length + 14.0) * u + Vector2(0, sin(u * PI) * 2.0 + wr * 0.5)
				pts.append(hang.lerp(shot, reach))
			var kc: Variant = dk("tent", 0.3) if pass_i == 0 else "tent"
			for i in 6:
				ln(pts[i], pts[i + 1], kc, lerpf(2.6, 0.8, i / 6.0))
			if pass_i == 1 and not mono:
				for i in range(1, 5):
					ddot(pts[i] + (pts[i + 1] - pts[i]).orthogonal().normalized() * 0.4, 0.35, "sucker")
			if reach > 0.5 and pass_i == 1 and k == 3:
				f._tip = tp(pts[6])
	# the beak, between the parted tentacles
	if maw > 0.2:
		poly([U.call(3.0, 2.6), U.call(6.4, 3.6 + maw), U.call(3.4, 4.4)], "beak")
		poly([U.call(3.0, 4.6), U.call(5.6, 4.4 + maw * 1.6), U.call(3.6, 5.6)], dk("beak", 0.2))
	# the mantle, swept back and up over the neck
	# the mantle: a great soft bulb leaning up and back, like the kraken's
	var mant: Array = []
	var mc := Vector2(-3.4, -6.4)
	for i in 18:
		var a := TAU * i / 18.0
		var q := Vector2(cos(a) * 6.4, sin(a) * (9.0 + breath * 0.3)).rotated(-0.62)
		mant.append(U.call(mc.x + q.x, mc.y + q.y))
	poly(mant, "head")
	for i in 4:
		var q := Vector2(-1.6 + (i % 2) * 2.4, -5.0 + i * 2.6).rotated(-0.62)
		ddot(U.call(mc.x + q.x, mc.y + q.y), 0.7 + (i % 2) * 0.35, dk("head", 0.2))
	var hl := Vector2(1.6, -6.0).rotated(-0.62)
	var hl2 := Vector2(3.4, -2.0).rotated(-0.62)
	dln(U.call(mc.x + hl.x, mc.y + hl.y), U.call(mc.x + hl2.x, mc.y + hl2.y), dk("head", -0.25), 0.9)
	# the face under the brow
	poly([U.call(1.8, -1.8), U.call(5.6, -0.6), U.call(5.8, 2.6), U.call(2.0, 3.4)], "head")
	var e: Vector2 = U.call(3.8, -0.4)
	f._eye = tp(e)
	if not (reach > 0.5):
		f._tip = tp(U.call(5.0, 8.0))
	if p.get("squint", false) or down > 0.5:
		dln(e + Vector2(-1.2, 0), e + Vector2(1.2, 0.2), dk("head", 0.4), 0.7)
		return
	if gl > 0.05 and not mono:
		dot(e, 2.2 + gl * 2.0, Color(0.6, 1.0, 0.4, 0.25 * gl))
	dln(e + Vector2(-1.4, 0.3).rotated(ha), e + Vector2(1.4, -0.3).rotated(ha), "eye", 1.1 + gl * 0.3)
	dln(U.call(2.2, 1.6), U.call(4.6, 1.2), "eye", 0.7)


## A leg: a thick thigh, a backward-bent shin, a webbed and clawed foot.
func _leg(top: Vector2, foot: Vector2, phase: float, rear: bool) -> void:
	if gal:
		foot += Vector2(sin(phase * TAU) * 6.0, -maxf(0.0, cos(phase * TAU)) * 4.0)
	foot += Vector2(4.0, 0.0) * down
	var heel := foot + Vector2(-3.4 - down * 3.0, -5.0 + down * 3.0)
	var knee := top.lerp(heel, 0.5) + Vector2(5.0 + down * 4.0, -1.0 + down * 2.0)
	var k: Variant = "hide2" if rear else "hide"
	dot(top, 6.0, k)
	ln(top, knee, k, 8.0)
	ln(knee, heel, k, 5.0)
	ln(heel, foot + Vector2(0, -1.2), k, 4.0)
	poly([foot + Vector2(-3.6, -2.6), foot + Vector2(2.6, -2.8), foot + Vector2(5.4, -0.4), foot + Vector2(5.0, 0.4), foot + Vector2(-4.0, 0.4)], k)
	for i in 3:
		var at := foot + Vector2(2.2 + i * 1.5, -0.4)
		dln(at, at + Vector2(1.4, 0.6), "claw", 0.8)
	if not rear:
		dln(top + Vector2(-2.0, -4.0), top + Vector2(2.0, 0.0), "hide2", 1.0)


## A long arm from the shoulder, three hooked claws. "s" from -1 (drawn back, claws high)
## to 1 (raked down and forward at full stretch), as the kaiju's but longer.
func _arm(sh0: Vector2, s: float, rear: bool) -> void:
	var a1 := deg_to_rad(lerpf(-150.0, 30.0, (s + 1.0) * 0.5) + 70.0)
	var elbow := sh0 + Vector2.from_angle(a1) * 8.0
	var a2 := a1 - deg_to_rad(lerpf(50.0, 10.0, (s + 1.0) * 0.5))
	var paw := elbow + Vector2.from_angle(a2) * 8.0 + Vector2(0, sin(f.t * 2.0) * 0.3)
	var k: Variant = "hide2" if rear else dk("hide", -0.08)
	if not rear:
		# a dark edge, so the arm shows against the body it hangs in front of
		dln(sh0, elbow, dk("hide", 0.45), 5.2)
		dln(elbow, paw, dk("hide", 0.45), 4.4)
	ln(sh0, elbow, k, 4.0)
	ln(elbow, paw, k, 3.2)
	var d0 := Vector2.from_angle(a2)
	for i in 3:
		var base := paw + Vector2(-d0.y, d0.x) * (i - 1) * 1.1
		ln(base, base + d0.rotated(0.6) * 3.0, "claw", 0.9)
