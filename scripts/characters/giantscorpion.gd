extends "res://scripts/characters/character.gd"
## A giant scorpion, built like the old giant spider: a raised, armoured body of shaded
## plates rimmed in amber, eight legs that arch up high above it and splay out wide, two
## great pincers held up and out in front, and a thick knuckled tail that curls up over
## its back to a swollen amber sting.
##
## Pose keys: "sting" (0 to 1) whips the tail over the head to stab forward; "pinch" (0
## to 1) opens the pincers; "reach" (0 to 1) thrusts them out; "rise" (degrees) tips the
## front up; "lunge" (px); "dip" (0 to 1) crouches it low; "gallop" (the legs scuttle);
## "down" (rolled on its back, legs curled).
## Palette keys: "body", "body2" (darker), "leg", "leg2" (far legs), "mark" (the amber
## rims), "claw", "venom" (the sting's bulb), "stinger", "eyes".

var bob := 0.0
var tilt := 0.0


func _init() -> void:
	tall = 12.0
	shadow = 20.0
	hefty = true


func poses() -> Dictionary:
	return {
		"idle": {"pinch": 0.2}, "ready": {"pinch": 0.4, "sting": 0.1, "dip": 0.3},
		"run": {"gallop": true}, "run2": {"gallop": true},
		"windup": {"pinch": 1.0, "rise": 10.0, "lunge": -2, "sting": 0.15}, "slash": {"reach": 1.0, "pinch": 0.0, "lunge": 5, "dip": 0.4},
		"lowwind": {"pinch": 1.0, "dip": 1.0, "lunge": -2}, "slash_up": {"reach": 1.0, "pinch": 0.0, "rise": 12.0, "lunge": 4},
		"hurt": {"rise": 10.0, "pinch": 0.8, "lunge": -3}, "dodge": {"rise": 6.0, "lunge": -5},
		"crit_ready": {"rise": 14.0, "pinch": 1.0, "sting": 0.3}, "crit_dash": {"gallop": true, "pinch": 1.0},
		"jump": {"rise": 6.0, "pinch": 1.0}, "plunge": {"sting": 1.0, "dip": 0.6}, "through": {"gallop": true, "reach": 1.0},
		"flick": {"sting": 0.5}, "thrust_wind": {"sting": 0.0, "rise": 8.0, "lunge": -3, "pinch": 0.6}, "thrust": {"sting": 1.0, "lunge": 4, "dip": 0.5},
		"charge": {"gallop": true, "pinch": 1.0, "reach": 0.5}, "crouch_low": {"dip": 1.0},
		"fallen": {"down": true},
	}


## A point of the body, tipped by "rise" about the rear legs and bobbing.
func B(v: Vector2) -> Vector2:
	var pv := Vector2(-6, -8)
	return pv + (v - pv).rotated(tilt) + Vector2(0, bob)


## A shaded plate: an oval rx by ry turned "ang", its upper rim lit in the amber.
func plate(c0: Vector2, rx: float, ry: float, ang: float, k: Variant, rim := true) -> void:
	var pts: Array = []
	for i in 14:
		var a := TAU * i / 14.0
		pts.append(c0 + Vector2(cos(a) * rx, sin(a) * ry).rotated(ang))
	poly(pts, k)
	dpoly([c0 + Vector2(-rx * 0.8, ry * 0.15).rotated(ang), c0 + Vector2(rx * 0.8, ry * 0.15).rotated(ang), c0 + Vector2(rx * 0.6, ry * 0.8).rotated(ang), c0 + Vector2(-rx * 0.6, ry * 0.8).rotated(ang)], "body2")
	if rim:
		for i in 4:
			var a := PI + PI * (0.2 + i * 0.2)
			var b := PI + PI * (0.2 + (i + 1) * 0.2)
			dln(c0 + Vector2(cos(a) * rx * 0.92, sin(a) * ry * 0.92).rotated(ang), c0 + Vector2(cos(b) * rx * 0.92, sin(b) * ry * 0.92).rotated(ang), "mark", 0.6)


func draw(pose: Dictionary, cc: Color, flat: bool) -> void:
	p = animate(pose)
	col = cc
	mono = flat
	var down := bool(p.get("down", false))
	var gal := bool(p.get("gallop", false))
	var st := clampf(float(p.get("sting", 0.0)), 0.0, 1.0)
	var pinch := clampf(float(p.get("pinch", 0.0)), 0.0, 1.0)
	var reach := clampf(float(p.get("reach", 0.0)), 0.0, 1.0)
	var dip := clampf(float(p.get("dip", 0.0)), 0.0, 1.0)
	f._base.x += float(p.get("lunge", 0.0)) * K
	if down:
		f._pivot = Vector2(0, -8) * K
		f._rot += PI
	tilt = -deg_to_rad(float(p.get("rise", 0.0)))
	bob = sin(f.t * 2.4) * 0.3 + dip * 2.6 + (sin(f.t * 30.0) * 0.4 if gal else 0.0)
	var claw_tip := Vector2.ZERO
	# far legs and far pincer, behind the body
	for i in 4:
		leg_(3 - i, true, gal, down)
	claw_tip = pincer(true, pinch, reach)
	# the tail, from the last plate up and over
	var sting_tip := tail_(st, down)
	# the abdomen: seven plates from the tail forward, the thorax and head on the front
	for i in 7:
		var x := -12.5 + i * 2.2
		plate(B(Vector2(x, -10.2 - absf(i - 3.5) * 0.15)), 2.0, 3.9 - absf(i - 4.0) * 0.18, tilt, "body")
	plate(B(Vector2(5.5, -10.0)), 5.4, 3.6, tilt - 0.05, "body")
	dln(B(Vector2(1.4, -12.8)), B(Vector2(8.4, -12.6)), dk("body", -0.25), 0.6)
	# eyes: a pair on top, and smaller ones at the front corners, glowing
	if not mono:
		for e in [[Vector2(5.6, -13.0), 0.7], [Vector2(6.8, -13.0), 0.7], [Vector2(9.8, -11.6), 0.45], [Vector2(10.2, -10.6), 0.4]]:
			var eq: Vector2 = B(e[0])
			dot(eq, float(e[1]) * 1.9, Color(f.pal["eyes"], 0.25))
			dot(eq, e[1], "eyes")
	f._eye = tp(B(Vector2(6.2, -13.0)))
	# near legs and the near pincer over everything
	for i in 4:
		leg_(3 - i, false, gal, down)
	claw_tip = pincer(false, pinch, reach)
	f._tip = tp(sting_tip if st > 0.5 else claw_tip)


## One leg: from the body's underside up to a knee high above the back, and down and
## out to a pointed foot, banded in amber. The far ones are darker and set back.
func leg_(i: int, far: bool, gal: bool, down: bool) -> void:
	var hips := [Vector2(4.0, -8.4), Vector2(1.6, -8.6), Vector2(-0.8, -8.6), Vector2(-3.2, -8.4)]
	var knees := [Vector2(9.0, -16.0), Vector2(5.0, -17.5), Vector2(-4.0, -17.5), Vector2(-9.0, -16.0)]
	var feet := [14.0, 8.0, -7.0, -13.5]
	var ph: float = f.t * 24.0 + i * PI * 0.9 + (PI if far else 0.0)
	var h := B(hips[i])
	var k: Vector2 = Vector2(knees[i]) + Vector2(1.6 if far else 0.0, (-1.2 if far else 0.0) + bob)
	var ft := Vector2(float(feet[i]) + (2.0 if far else 0.0), 0.0)
	if gal:
		ft += Vector2(cos(ph) * 2.6, -maxf(0.0, sin(ph)) * 3.0)
		k += Vector2(cos(ph) * 1.2, -maxf(0.0, sin(ph)) * 1.2)
	if down:
		ft = Vector2(h.x + signf(ft.x) * 2.0, -3.0)
		k = Vector2(h.x + signf(ft.x) * 5.0, -5.5)
	var c0: Variant = "leg2" if far else "leg"
	ln(h, k, c0, 1.9)
	ln(k, ft, c0, 1.2)
	ln(ft, ft + (ft - k).normalized() * 1.2, dk("leg", 0.3), 0.8)
	if not mono:
		var bd: Variant = dk("mark", 0.4) if far else "mark"
		dln(h.lerp(k, 0.7), h.lerp(k, 0.88), bd, 1.9)
		dln(k.lerp(ft, 0.3), k.lerp(ft, 0.42), bd, 1.2)


## A pincer: the arm out from the head in two joints to a fat claw, its two fingers
## opening by "pinch". Returns the point between the fingertips.
func pincer(far: bool, pinch: float, reach: float) -> Vector2:
	var k: Variant = dk("claw", 0.3) if far else "claw"
	var o := Vector2(1.4, -1.4) if far else Vector2.ZERO
	var s0 := B(Vector2(9.0, -9.0)) + o
	var el := B(Vector2(12.0 + reach * 3.0, -14.0 + reach * 2.0)) + o
	var wr := B(Vector2(16.0 + reach * 6.0, -12.6 + reach * 1.4)) + o
	ln(s0, el, k, 2.0)
	ln(el, wr, k, 2.2)
	var ca := (wr - el).angle() * 0.4
	var cc := wr + Vector2(3.0, 0.2).rotated(ca)
	plate(cc, 3.8, 2.6, ca, k, not far)
	var root := cc + Vector2(3.0, -0.2).rotated(ca)
	var op := pinch * 0.55
	var up_f := Vector2(1, 0).rotated(ca - op)
	var lo_f := Vector2(1, 0).rotated(ca + op * 0.7)
	poly([root + up_f.orthogonal() * 1.3, root + up_f * 5.4 + up_f.orthogonal() * 0.2, root + up_f * 6.0 - up_f.orthogonal() * 0.9, root - up_f.orthogonal() * 0.2], k)
	poly([root + lo_f.orthogonal() * 0.2, root + lo_f * 4.4 - lo_f.orthogonal() * 0.6, root + lo_f * 4.8 + lo_f.orthogonal() * 0.5, root - lo_f.orthogonal() * 1.2], dk("claw", 0.15) if not far else k)
	if not far:
		dln(cc + Vector2(-2.6, -1.6).rotated(ca), cc + Vector2(2.4, -1.9).rotated(ca), "mark", 0.6)
	return root + up_f.lerp(lo_f, 0.5) * 5.2


## The tail: five thick knuckled segments curling up over the back, tapering, then the
## amber bulb of the sting and its hooked point. Returns the point of the sting.
func tail_(st: float, down: bool) -> Vector2:
	var rest := [Vector2(-13.5, -10.0), Vector2(-17.0, -14.0), Vector2(-18.0, -19.6), Vector2(-15.6, -24.6), Vector2(-10.6, -27.4), Vector2(-5.4, -26.6), Vector2(-2.6, -22.8)]
	var stab := [Vector2(-13.5, -10.0), Vector2(-15.0, -16.0), Vector2(-12.0, -22.0), Vector2(-5.0, -25.6), Vector2(3.0, -25.6), Vector2(10.0, -22.0), Vector2(14.0, -16.6)]
	var pts: Array = []
	for i in 7:
		var v: Vector2 = (rest[i] as Vector2).lerp(stab[i], st) + Vector2(sin(f.t * 2.0 + i * 0.6) * 0.1 * i, 0)
		if down:
			v = Vector2(-13.5 - i * 2.0, -9.0 + sin(i / 6.0 * PI) * 2.0)
		pts.append(B(v))
	for i in 5:
		var a: Vector2 = pts[i]
		var b2: Vector2 = pts[i + 1]
		var w := 5.4 - i * 0.55
		var m := a.lerp(b2, 0.5)
		plate(m, a.distance_to(b2) * 0.62, w * 0.5, (b2 - a).angle(), "body")
		ddot(b2, 0.6, "mark")
	var bulb: Vector2 = pts[6]
	var v: Vector2 = (bulb - (pts[5] as Vector2)).normalized()
	plate(bulb, 2.6, 2.0, v.angle(), "venom", false)
	ddot(bulb + v.orthogonal() * -0.8, 0.6, dk("venom", -0.4))
	var hook := bulb + v * 2.4 + v.rotated(1.3) * 3.4
	poly([bulb + v * 1.8 + v.orthogonal() * 0.9, bulb + v * 3.4 + v.rotated(0.7) * 2.0, hook, bulb + v * 2.2 - v.orthogonal() * 0.8], "stinger")
	return hook
