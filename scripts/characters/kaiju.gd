extends "res://scripts/characters/character.gd"
## A kaiju: a volcanic giant standing upright, taller than the T-rex. Basalt hide cracked
## with magma, a row of obsidian plates down the back that light up from the tail to the
## head, two swept-back horns, a tail that drags along the ground, and clawed arms long
## enough to use (unlike the T-rex's). Replaces draw().
##
## Pose keys: "gallop" (a lumbering stride), "rise" (0 to 1, chest tipped up), "dip" (0 to
## 1, chest and head down), "maw" (0 to 1, jaw open), "howl" (0 to 1, head thrown back),
## "lunge" (px forward), "stomp" (0 to 1, the near foot raised), "swipe" (-1 to 1, the near
## arm raised back or raked forward), "glow" (0 to 1, plates and veins lit), "turn" (0 to 1,
## the body swung round so the tail leads, for the tail critical), "squint", "down" (fallen).


func _init() -> void:
	hefty = true
	tall = 26.0
	shadow = 22.0
	K = 1.08


func poses() -> Dictionary:
	return {
		"idle": {"maw": 0.0}, "ready": {"maw": 0.15, "dip": 0.1, "swipe": -0.2},
		"run": {"gallop": true, "dip": 0.2}, "run2": {"gallop": true, "dip": 0.2},
		"windup": {"rise": 0.4, "maw": 0.7, "swipe": -1.0, "lunge": -2},
		"slash": {"dip": 0.45, "maw": 1.0, "lunge": 7, "swipe": 1.0},
		"lowwind": {"dip": 0.6, "maw": 0.4, "lunge": -3, "swipe": 0.3},
		"slash_up": {"rise": 0.3, "maw": 1.0, "lunge": 5, "swipe": -0.6, "howl": 0.3},
		"thrust_wind": {"rise": 0.2, "maw": 0.5, "lunge": -3, "swipe": -0.5},
		"thrust": {"dip": 0.35, "maw": 1.0, "lunge": 8, "swipe": 0.6},
		"hurt": {"rise": 0.35, "lunge": -3, "maw": 0.5, "squint": true, "swipe": -0.3},
		"dodge": {"rise": 0.2, "lunge": -5},
		"crit_ready": {"rise": 0.5, "maw": 1.0, "howl": 0.6, "glow": 0.6, "swipe": -0.8},
		"crit_dash": {"gallop": true, "dip": 0.4, "maw": 0.6},
		"charge": {"gallop": true, "dip": 0.5, "maw": 0.4},
		"through": {"gallop": true, "dip": 0.3, "maw": 1.0},
		"jump": {"rise": 0.3, "stomp": 0.6}, "plunge": {"dip": 0.5, "maw": 1.0},
		"flick": {"swipe": 0.4}, "crouch_low": {"dip": 0.6, "stomp": 0.0},
		"fallen": {"down": 1.0, "squint": true},
	}


var tilt := 0.0
var piv := Vector2.ZERO
var gl := 0.0
var ph := 0.0
var gal := false
var down := 0.0
var turn := 0.0
var sink := 0.0


## A point of the upper body (everything over the hips), tipped by rise and dip.
func T(x: float, y: float) -> Vector2:
	return piv + (Vector2(x, y) - piv).rotated(tilt)


func draw(pose: Dictionary, cc: Color, flat: bool) -> void:
	p = animate(pose)
	col = cc
	mono = flat
	gal = bool(p.get("gallop", false))
	ph = f.t * 2.2 if gal else 0.0
	down = clampf(float(p.get("down", 0.0)), 0.0, 1.0)
	gl = clampf(float(p.get("glow", 0.0)), 0.0, 1.0)
	turn = clampf(float(p.get("turn", 0.0)), 0.0, 1.0)
	var rise := float(p.get("rise", 0.0))
	var dip := float(p.get("dip", 0.0))
	var stomp := float(p.get("stomp", 0.0))
	var bob := absf(sin(ph * TAU)) * 1.6 if gal else 0.0
	sink = down * 11.0
	f._base += Vector2(float(p.get("lunge", 0.0)), sink - bob) * K
	piv = Vector2(-2, -24)
	f._pivot = piv * K
	tilt = deg_to_rad(dip * 26.0 - rise * 22.0 - turn * 8.0 + down * 48.0)
	var breath := sin(f.t * 1.8) * 0.4
	var floor_y := -sink
	# far leg, far arm, the tail, then the body, the near leg and arm over it
	_leg(Vector2(0.5, -25.0), Vector2(7.0, floor_y), ph + 0.5, 0.0, true)
	_arm(T(9.0, -42.0), -0.2 + float(p.get("swipe", 0.0)) * 0.3, true)
	_tail()
	_plates(breath)
	_body(breath)
	_head(dip, rise)
	_leg(Vector2(-3.5, -24.5), Vector2(1.5, floor_y), ph, stomp, false)
	_arm(T(10.0, -41.0), float(p.get("swipe", 0.0)), false)


## The tail: thick at the root, out behind and down to drag its tip along the ground.
## With "turn" it swings forward low, past the legs, for a sweeping blow.
func _tail() -> void:
	var pts: Array[Vector2] = []
	for i in 9:
		var k := i / 8.0
		var sway := sin(f.t * (7.0 if gal else 1.6) - k * 3.0) * 2.0 * k * (1.0 - down)
		var back := Vector2(-6.0 - k * 34.0, -22.0 + k * k * 20.0 + sway * 0.5)
		var fore := Vector2(-4.0 + sin(k * PI * 0.9) * 10.0 + k * 34.0, -22.0 + k * 12.0 - sin(k * PI) * 4.0)
		var q := back.lerp(fore, turn)
		q.y = minf(q.y + sway * 0.3, -1.2 - sink)
		pts.append(q)
	for i in 8:
		ln(pts[i], pts[i + 1], "hide", 12.0 - i * 1.25)
	for i in range(1, 8):
		var half := (12.0 - i * 1.25) * 0.5
		dln(pts[i] + Vector2(0.4, -half + 0.3), pts[i] + Vector2(-0.6, -half * 0.2), "hide2", 1.0)
		ddot(pts[i] + Vector2(0, half * 0.35), half * 0.35, "belly")
	# little plates along the top of the tail
	for i in range(1, 7):
		var half := (12.0 - i * 1.25) * 0.5
		var base := pts[i] + Vector2(0, -half + 0.6)
		var d0: Vector2 = (pts[i + 1] - pts[i]).normalized()
		var n := Vector2(d0.y, -d0.x)
		if n.y > 0.0:
			n = -n
		var hgt := 4.0 - i * 0.45
		poly([base - d0 * 1.6, base + n * hgt + d0 * 0.3, base + d0 * 1.4], "plate")
		if gl > 0.05:
			var lit := clampf(gl * 9.0 - (8.0 - i), 0.0, 1.0)  # the light climbs from the tip
			dln(base, base + n * hgt * 0.7, Color(1.0, 0.6, 0.15, lit), 0.9)


## The obsidian plates down the back, biggest between the shoulders; magma burns in their
## cores, brighter with "glow", climbing from the tail up to the neck.
func _plates(breath: float) -> void:
	var spine := [Vector2(-8.0, -30.0), Vector2(-6.5, -36.0), Vector2(-4.0, -42.0), Vector2(-1.0, -47.0), Vector2(2.5, -51.0), Vector2(5.5, -54.0)]
	var hs := [5.0, 7.0, 8.5, 8.5, 7.0, 5.0]
	for i in spine.size():
		var s0: Vector2 = spine[i] + Vector2(0, breath * 0.3)
		var out := Vector2(-0.82, -0.57).rotated(i * 0.09)
		var tip := T(s0.x + out.x * hs[i], s0.y + out.y * hs[i])
		var a0 := T(s0.x - 1.8 + i * 0.2, s0.y + 2.2)
		var a1 := T(s0.x + 2.2, s0.y - 1.4)
		var mid := a0.lerp(a1, 0.5)
		var kink := mid.lerp(tip, 0.55) + (a1 - a0).normalized() * 1.4
		poly([a0, mid.lerp(tip, 0.5) - (a1 - a0).normalized() * 1.0, tip, kink, a1], "plate")
		var lit := clampf(gl * 2.2 - (5 - i) * 0.22, 0.0, 1.0) if gl > 0.0 else 0.0
		var core := Color(1.0, 0.42 + lit * 0.4, 0.1, 0.35 + lit * 0.65)
		dln(mid, mid.lerp(tip, 0.75), core, 1.0 + lit * 0.8)
		if lit > 0.4 and not mono:
			dot(tip, 1.2 + lit, Color(1.0, 0.75, 0.3, (lit - 0.4) * 0.6))


## The trunk: a heavy pear, belly forward, shoulders hunched over it; magma veins in the
## cracks of the hide.
func _body(breath: float) -> void:
	poly([T(-9.0, -21.0), T(-10.0, -30.0), T(-7.0, -40.0), T(-2.0, -48.0), T(4.0, -53.0 - breath), T(10.0, -51.0),
		T(13.0, -44.0), T(14.0, -36.0 + breath * 0.5), T(12.0, -26.0), T(6.0, -18.0), T(-3.0, -16.5)], "hide")
	# the belly plates, pale and ridged
	poly([T(13.5, -43.0), T(14.4, -35.0 + breath * 0.5), T(12.6, -26.0), T(7.0, -18.6), T(3.0, -19.0), T(6.6, -26.0), T(8.6, -35.0), T(9.0, -44.0)], "belly")
	for i in 5:
		var y := -41.0 + i * 4.6
		dln(T(9.0 - i * 0.4, y), T(13.6 - i * 0.6, y + 0.6), dk("belly", 0.25), 0.6)
	dln(T(-9.0, -24.0), T(-7.0, -38.0), "hide2", 1.2)
	# magma veins, a dull red at rest and white-hot in a critical
	var vc := Color(1.0, 0.35 + gl * 0.5, 0.08, 0.45 + gl * 0.55)
	dln(T(-4.0, -24.0), T(-1.0, -31.0), vc, 0.7 + gl * 0.5)
	dln(T(-1.0, -31.0), T(-3.0, -37.0), vc, 0.7 + gl * 0.5)
	dln(T(-1.0, -31.0), T(3.0, -34.0), vc, 0.6 + gl * 0.4)
	dln(T(2.0, -44.0), T(5.0, -48.0), vc, 0.6 + gl * 0.4)
	dln(T(8.0, -24.0), T(5.0, -21.0), vc, 0.6 + gl * 0.4)


## The head on its short thick neck: a blunt reptile skull, a jaw that drops open wide,
## two horns swept back, a mean little eye under a heavy brow.
func _head(dip: float, rise: float) -> void:
	var nb := T(7.0, -49.0)
	var hd := T(12.0, -56.0) + Vector2(dip * 2.0, dip * 2.0)
	var ha := tilt * 0.4 - float(p.get("howl", 0.0)) * deg_to_rad(40.0) + rise * deg_to_rad(6.0)
	if down > 0.5:
		ha = deg_to_rad(40.0)
	var maw := clampf(float(p.get("maw", 0.0)), 0.0, 1.0)
	ln(nb, hd, "hide", 10.0)
	dln(nb + Vector2(3.0, 2.0), hd + Vector2(2.0, 3.0), "belly", 3.0)
	var au := ha - maw * 0.25
	var al := ha + maw * 0.6
	var U := func(x: float, y: float) -> Vector2: return hd + Vector2(x, y).rotated(au)
	var J := func(x: float, y: float) -> Vector2: return hd + Vector2(0.0, 1.6).rotated(au) + Vector2(x, y - 1.6).rotated(al)
	# the inside of the mouth, glowing when it breathes fire
	if maw > 0.1:
		var throat := Color(1.0, 0.5, 0.15) if gl > 0.3 else dk("mouth", 0.0)
		dpoly([U.call(0.5, 1.0), U.call(12.0, 1.4), J.call(11.0, 2.6), J.call(0.5, 3.2)], throat)
	# lower jaw and its teeth
	poly([J.call(-2.0, 0.6), J.call(5.0, 2.0), J.call(11.6, 2.0), J.call(11.0, 4.6), J.call(4.0, 5.8), J.call(-1.6, 4.8)], "hide")
	dln(J.call(1.0, 4.8), J.call(10.4, 3.8), "belly", 1.2)
	if maw > 0.15:
		for i in 4:
			poly([J.call(4.0 + i * 2.0, 2.2), J.call(5.2 + i * 2.0, 2.2), J.call(4.6 + i * 2.0, 0.4)], "teeth")
	# horns, swept back from the top of the skull
	for s: float in [0.0, 1.0]:
		var r0: Vector2 = U.call(-1.0 - s * 1.5, -5.0 + s * 0.6)
		poly([r0 + Vector2(-1.2, 1.0).rotated(au), r0 + Vector2(1.4, 0.4).rotated(au), U.call(-8.0 - s * 1.5, -9.6 + s * 1.6), U.call(-5.5 - s * 1.5, -6.0 + s)],
			dk("horn", 0.25) if s > 0.5 else "horn")
	# the skull
	dot(U.call(0.5, -1.0), 5.2, "hide")
	poly([U.call(-3.0, -5.0), U.call(4.0, -6.4), U.call(9.0, -4.6), U.call(13.0, -2.6), U.call(13.6, 0.2), U.call(12.6, 2.0), U.call(3.0, 2.4), U.call(-2.0, 3.0)], "hide")
	for i in 5:
		var tx := 4.0 + i * 1.9
		poly([U.call(tx, 1.6), U.call(tx + 1.3, 1.6), U.call(tx + 0.6, 3.6 + (i % 2) * 0.6)], "teeth")
	poly([U.call(2.0, -5.8), U.call(5.0, -7.4), U.call(8.0, -5.4), U.call(5.0, -4.4)], "hide2")
	dln(U.call(6.0, 1.4), U.call(12.6, 1.0), "hide2", 0.6)
	ddot(U.call(12.0, -1.6), 0.6, "hide2")
	f._tip = tp(U.call(12.0, 2.5))
	var e: Vector2 = U.call(4.6, -3.6)
	f._eye = tp(e)
	if p.get("squint", false) or down > 0.5:
		dln(e + Vector2(-1.0, 0), e + Vector2(1.0, 0.2), "hide2", 0.8)
	else:
		ddot(e, 1.1, "eye")
		dln(e + Vector2(0.2, -0.7), e + Vector2(0.2, 0.7), Color(0.1, 0.04, 0.02), 0.5)


## A leg: a huge thigh, the shin slanting down to a heavy three-toed foot. "stomp" lifts it.
func _leg(top: Vector2, foot: Vector2, phase: float, stomp: float, rear: bool) -> void:
	if gal:
		foot += Vector2(sin(phase * TAU) * 7.0, -maxf(0.0, cos(phase * TAU)) * 5.0)
	foot += Vector2(5.0, -9.0) * stomp + Vector2(4.0, 0.0) * down
	var heel := foot + Vector2(-3.4 - down * 3.0, -5.0 + down * 3.0)
	var knee := top.lerp(heel, 0.5) + Vector2(5.5 + down * 4.0, -1.0 + down * 2.0)
	var k: Variant = "hide2" if rear else "hide"
	dot(top, 7.2, k)
	ln(top, knee, k, 9.6)
	ln(knee, heel, k, 6.4)
	ln(heel, foot + Vector2(0, -1.4), k, 5.0)
	poly([foot + Vector2(-4.0, -3.0), foot + Vector2(3.0, -3.2), foot + Vector2(5.4, -0.8), foot + Vector2(5.2, 0.4), foot + Vector2(-4.4, 0.4)], k)
	for i in 3:
		var at := foot + Vector2(2.4 + i * 1.6, -0.4)
		dln(at, at + Vector2(1.4, 0.6), "claw", 0.9)
	if not rear:
		dln(top + Vector2(-2.0, -5.0), top + Vector2(2.0, 0.0), "hide2", 1.2)
		dln(knee + Vector2(-1.0, 1.0), knee + Vector2(1.0, 4.0), Color(1.0, 0.4, 0.1, 0.35 + gl * 0.6), 0.6)


## An arm from the shoulder: upper arm down, forearm forward, three hooked claws. "s" from
## -1 (drawn back, claws high) to 1 (raked down and forward at full stretch).
func _arm(sh0: Vector2, s: float, rear: bool) -> void:
	var a1 := deg_to_rad(lerpf(-150.0, 30.0, (s + 1.0) * 0.5) + 70.0)
	var elbow := sh0 + Vector2.from_angle(a1) * 6.5
	var a2 := a1 - deg_to_rad(lerpf(45.0, 10.0, (s + 1.0) * 0.5))
	var paw := elbow + Vector2.from_angle(a2) * 6.5 + Vector2(0, sin(f.t * 2.0) * 0.3)
	var k: Variant = "hide2" if rear else "hide"
	ln(sh0, elbow, k, 4.6)
	ln(elbow, paw, k, 3.8)
	var d0 := Vector2.from_angle(a2)
	for i in 3:
		var base := paw + Vector2(-d0.y, d0.x) * (i - 1) * 1.1
		ln(base, base + d0.rotated(0.5) * 2.6, "claw", 0.9)
