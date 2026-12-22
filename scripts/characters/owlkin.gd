extends "res://scripts/characters/character.gd"
## Shared by the owlies (owly, owlysamurai): owl folk like owlets, small and nearly round,
## a short beak, huge eyes in a pale facial disc, two little ear tufts, wings that fold
## away into the round outline and taloned feet. Replaces draw(): the figure is one round
## body. Not a character of its own: there is no class "owlkin".
##
## Pose keys: "lean" tips the body ("tilt", degrees, sets it outright), "crouch" squashes
## it, "fly" (0 to 1) lifts it off the ground, bobbing, and spreads both wings beating;
## "spread" (0 to 1) opens them on the ground and "beat" (0 to 1) beats them; "kick" and "kang" reach the near talons
## out; "arm" and "sword" are the near wing used as an arm (see arm_wing) and what it
## holds; "squint" closes the eyes to slits; "glare" (0 to 1) makes them blaze.

var rb := 7.0  ## the body's radius
var arm_wing := false  ## the near wing works as an arm (it holds something), aimed by "arm"
var ctr := Vector2.ZERO  ## the middle of the body
var tilt := 0.0
var sq := 1.0
var lift := 0.0


func draw(pose: Dictionary, cc: Color, flat: bool) -> void:
	p = animate(pose)
	col = cc
	mono = flat
	var fl := float(p.get("fly", 0.0))
	hf = float(p.get("hair", 0.0)) + sin(f.t * 7.0) * 0.6
	lift = fl * (7.0 + sin(f.t * 9.0) * 1.6) + float(p.get("hop", 0.0))
	sq = clampf(1.0 - float(p["crouch"]) * 0.035, 0.7, 1.0)
	tilt = deg_to_rad(float(p.get("tilt", float(p["lean"]) * 0.45)))
	ctr = Vector2(0, -rb * sq - 2.4 - lift)
	fwd = Vector2(1, 0).rotated(tilt)
	up = Vector2(0, -1).rotated(tilt)
	var st := float(p["stance"])
	var hipf := o(1.6, -rb + 1.4)
	var hipb := o(-1.4, -rb + 1.6)
	ff = Vector2(st * 0.35 + 1.2, 0)
	bf = Vector2(-st * 0.3 - 0.6, 0)
	if fl > 0.0:
		ff = ff.lerp(hipf + Vector2(1.6, 2.6), fl)  # the talons dangle
		bf = bf.lerp(hipb + Vector2(-0.6, 2.4), fl)
	var kk := clampf(float(p.get("kick", 0.0)), 0.0, 1.0)
	if kk > 0.0:
		var kd := Vector2.from_angle(deg_to_rad(float(p.get("kang", 20.0))))
		ff = ff.lerp(hipf + kd * 7.0, kk)
	sw = Vector2.from_angle(deg_to_rad(float(p["sword"])))
	var shd := o(-2.6, 1.8)
	hand = shd + Vector2.from_angle(deg_to_rad(float(p["arm"]))) * (6.0 + float(p.get("ext", 0.0)))
	f._tip = f._tp(ff + Vector2(2.4, 0))
	behind()
	wing(o(-1.4, 2.6), fl, true)
	talon(hipb, bf, true)
	body()
	face_disc()
	weapon()
	if arm_wing:
		limb(shd, hand)
	else:
		wing(o(-3.0, 2.4), fl, false)
	talon(hipf, ff, false)
	front()


## A point on the body from its middle: x forward, y up, following the tilt and squash.
func o(x: float, y: float) -> Vector2:
	return ctr + Vector2(x, -y * sq).rotated(tilt)


## The round body: an egg of feathers, a paler belly with rows of little chevrons.
func body() -> void:
	var pts: Array = []
	for i in 22:
		var a := i * TAU / 22.0
		pts.append(o(cos(a) * rb, sin(a) * rb * (1.08 if sin(a) > 0.0 else 1.0)))
	poly(pts, "body")
	var bl: Array = []
	for i in 12:
		var a := -PI * 0.15 - i * PI * 0.62 / 11.0
		bl.append(o(1.2 + cos(a) * rb * 0.78, -0.6 + sin(a) * rb * 0.8))
	bl.append(o(1.6, -0.6))
	dpoly(bl, "belly")
	for r in 3:
		for k in 3:
			var q := o(0.8 + k * 1.7 - r * 0.3, -2.0 - r * 1.6)
			dln(q + fwd * -0.5 + up * 0.3, q, "body2", 0.5)
			dln(q, q + fwd * 0.5 + up * 0.3, "body2", 0.5)
	# the ear tufts
	poly([o(-2.6, rb * 0.92), o(-3.8, rb + 2.4), o(-1.0, rb + 0.6)], "body")
	poly([o(1.6, rb * 0.98), o(1.4, rb + 2.6), o(3.4, rb * 0.82)], "body")


## The pale facial disc, the two great eyes and the little beak.
func face_disc() -> void:
	var ne := o(3.4, 2.6)
	var fe := o(0.0, 2.9)
	dot(fe, 2.3, "face")
	dot(ne, 2.6, "face")
	var sqz := float(p.get("squint", 0.0))
	var gl := float(p.get("glare", 0.0))
	if sqz > 0.5:
		dln(fe + fwd * -1.2, fe + fwd * 1.2, "eye", 0.6)
		dln(ne + fwd * -1.4 + up * 0.4, ne + fwd * 1.4 - up * 0.2, "eye", 0.7)
	else:
		ddot(fe, 1.5 + gl * 0.4, "eyecol")
		ddot(ne, 1.8 + gl * 0.5, "eyecol")
		ddot(fe + fwd * 0.3, 0.8, "eye")
		ddot(ne + fwd * 0.4, 0.95, "eye")
		ddot(ne + fwd * 0.9 + up * 0.7, 0.4, Color(1, 1, 1))
		if gl > 0.0:
			ddot(ne, 2.6 * gl, Color(1.0, 1.0, 0.75, 0.45 * gl))
	brows()
	poly([o(4.4, 1.6), o(6.0, 0.6), o(4.4, -0.2)], "beak")
	f._eye = f._tp(ne)


## Anything over the brow (a frown, a hat's shadow).
func brows() -> void:
	pass


## A wing: folded, a dark leaf along the side of the body; spread ("fl" or "spread"), up
## and back, beating.
func wing(root: Vector2, fl: float, rear: bool) -> void:
	var k: Variant = dk("wing", 0.25) if rear else "wing"
	var spread := maxf(fl, float(p.get("spread", 0.0)))
	if spread <= 0.05:
		if rear:
			return
		poly([o(-2.6, 3.8), o(-4.4, 3.0), o(-5.9, 0.2), o(-6.0, -3.4), o(-3.8, -4.6), o(-2.0, -2.6), o(-2.2, 1.2)], k)
		dln(o(-3.4, 1.8), o(-5.0, -3.0), dk("wing", 0.35), 0.5)
		dln(o(-2.6, 0.0), o(-3.4, -3.8), dk("wing", 0.35), 0.5)
		return
	var fp := sin(f.t * 18.0 + (0.6 if not rear else 0.0)) * 5.0 * maxf(fl, float(p.get("beat", 0.0)))
	var tip := root + Vector2(-9.0, -6.0 - fp) * (0.6 + spread * 0.4)
	var mid := root + Vector2(-5.0, -2.6 - fp * 0.5) * (0.6 + spread * 0.4)
	poly([root + Vector2(0.8, 1.0), mid + Vector2(0, -1.2), tip, mid + Vector2(-2.6, 4.8), root + Vector2(-1.6, 4.4)], k)
	for i in 3:
		dln(mid + Vector2(-0.4 * i, 1.2 + i * 1.1), mid + Vector2(-3.4 - i, 4.4 + i * 0.5), dk("wing", 0.4), 0.5)


## The near wing used as an arm, from the shoulder to the wingtip that holds things.
func limb(from: Vector2, to: Vector2) -> void:
	var v := (to - from).normalized()
	var n := Vector2(-v.y, v.x)
	poly([from - n * 2.0 - v * 1.0, from + n * 1.8, to + n * 0.8, to + v * 1.0, to - n * 1.2, from.lerp(to, 0.5) - n * 2.4], "wing")
	dln(from.lerp(to, 0.3), to - v * 0.6, dk("wing", 0.35), 0.5)
	dot(to, 1.1, dk("wing", 0.15))


## A short leg and a foot of three forward toes and one back, black-clawed.
func talon(top: Vector2, ft: Vector2, rear: bool) -> void:
	var q: Variant = dk("talon", 0.2) if rear else "talon"
	ln(top, ft + Vector2(0, -0.6), dk("body", 0.2) if rear else "body", 1.8)
	var kd := (ft - top).normalized()
	var r := 0.0
	if not rear and float(p.get("kick", 0.0)) > 0.3:
		r = kd.angle() - PI / 2.0
	for v: Vector2 in [Vector2(2.4, 0.2), Vector2(1.2, 0.6), Vector2(-1.4, 0.2)]:
		var tv := v.rotated(r)
		ln(ft + Vector2(0, -0.4), ft + tv, q, 0.8)
		dln(ft + tv, ft + tv + Vector2(signf(v.x) * 0.6, 0.4).rotated(r), "claw", 0.6)
