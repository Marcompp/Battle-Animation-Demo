extends "res://scripts/characters/character.gd"
## A boxing kangaroo: upright on great hind legs and long feet, a thick tail behind, short
## arms in red boxing gloves, a long head with tall ears.
##
## Pose keys: "tilt" (degrees forward), "punch" and "punch2" (0 to 1, the front and rear
## glove out), "kick" (0 to 1, both feet up and forward, sitting back on the tail), "hop"
## (0 to 1, in the air, legs trailing), "gallop" (hopping), "squint", "down" (on its back).


func _init() -> void:
	tall = 4.0
	shadow = 10.0
	K = 1.1


func poses() -> Dictionary:
	return {
		"idle": {"tilt": 10.0}, "ready": {"tilt": 16.0, "punch": 0.1},
		"run": {"tilt": 34.0, "gallop": true, "hair": 4}, "run2": {"tilt": 34.0, "gallop": true, "hair": 5},
		"windup": {"tilt": -6.0, "punch": -0.6}, "slash": {"tilt": 26.0, "punch": 1.0},
		"lowwind": {"tilt": 20.0, "punch2": -0.5}, "slash_up": {"tilt": 4.0, "punch2": 1.0},
		"hurt": {"tilt": -18.0, "squint": true}, "dodge": {"tilt": -14.0, "hop": 0.6},
		"crit_ready": {"tilt": 4.0, "punch": -0.4, "punch2": -0.4}, "crit_dash": {"tilt": 40.0, "gallop": true, "hair": 7},
		"jump": {"tilt": 10.0, "hop": 1.0}, "plunge": {"tilt": -10.0, "kick": 1.0},
		"through": {"tilt": 30.0, "punch": 1.0}, "flick": {"punch2": 0.6},
		"thrust_wind": {"tilt": -16.0, "kick": 0.3}, "thrust": {"tilt": -20.0, "kick": 1.0},
		"charge": {"tilt": 36.0, "gallop": true}, "crouch_low": {"tilt": 26.0},
		"fallen": {"down": true, "squint": true},
	}


func draw(pose: Dictionary, cc: Color, flat: bool) -> void:
	p = animate(pose)
	col = cc
	mono = flat
	hf = float(p.get("hair", 0.0)) + sin(f.t * 7.0) * 0.6
	var kk := clampf(float(p.get("kick", 0.0)), 0.0, 1.0)
	var hp := clampf(float(p.get("hop", 0.0)), 0.0, 1.0)
	if p.get("gallop", false):
		hp = absf(sin(f.t * 9.0))
		f._base.y -= hp * 5.0 * K
	if p.get("down", false):
		f._pivot = Vector2(-4, 0) * K
		f._rot -= deg_to_rad(80.0)
	var lean := deg_to_rad(float(p.get("tilt", 10.0))) - kk * 0.5
	up = Vector2(0, -1).rotated(lean)
	fwd = Vector2(1, 0).rotated(lean)
	hip = Vector2(-1.5, -9.0 - kk * 2.0)
	var chest := hip + up * 9.0
	head = chest + up * 3.6 + fwd * 2.2
	# the tail: thick, down to the ground behind (propping it up in a kick)
	var t1 := Vector2(-8.0 - hf * 0.4, -3.0 + hp * 2.0)
	var t2 := Vector2(-13.0 + kk * 3.0 - hf * 0.6, -0.8 + hp * 3.0)
	ribbon([hip - fwd * 1.6, t1, t2], "fur", 3.4, 1.4)
	# the hind legs: a great thigh, the shin back to the heel, a long flat foot
	for rear in [true, false]:
		var k: Variant = dk("fur", 0.25) if rear else "fur"
		var o := Vector2(-0.8, 0) if rear else Vector2.ZERO
		var kn := hip + Vector2(3.6, 4.0).lerp(Vector2(1.0, 4.4), hp).lerp(Vector2(5.0, -0.4), kk) + o
		var heel := Vector2(-1.4, -1.0).lerp(hip + Vector2(-4.0, 7.0), hp).lerp(hip + Vector2(7.0, 1.6), kk) + o
		var toe := Vector2(5.4, 0.0).lerp(hip + Vector2(1.0, 9.0), hp).lerp(hip + Vector2(12.0, -1.6), kk) + o
		poly(oval(hip.lerp(kn, 0.45), 3.6, 2.8, (kn - hip).angle()), k)
		ln(kn, heel, k, 1.8)
		ln(heel, toe, dk("fur", 0.35) if rear else "paw", 1.4)
		if not rear and kk > 0.5:
			f._tip = tp(toe)
	# the rear arm
	arm_(chest - up * 1.6 + fwd * 0.6, float(p.get("punch2", 0.0)), true)
	# the body: a pear, broad at the hips, the pale front
	poly([hip - fwd * 3.6, hip + fwd * 3.0 - up * 0.6, chest + fwd * 2.4, chest + up * 1.4 + fwd * 0.4, chest - fwd * 2.0, hip - fwd * 4.0 + up * 3.0], "fur")
	dpoly([hip + fwd * 1.0, hip + fwd * 3.0 - up * 0.2, chest + fwd * 2.2, chest + fwd * 0.6 + up * 0.4], "belly")
	# the head: long, the ears up and back
	var hv := fwd.rotated(-0.25)
	for rear in [true, false]:
		var eb := head - hv * 0.8 + up * 1.6 - (hv * 0.6 if rear else Vector2.ZERO)
		var ev := (up - hv * 0.5).normalized().rotated(-hf * 0.04)
		poly([eb - ev.orthogonal() * 0.9, eb + ev * 5.0, eb + ev.orthogonal() * 0.9], dk("fur", 0.25) if rear else "fur")
		if not rear:
			dln(eb + ev * 0.8, eb + ev * 4.0, "inner", 0.5)
	poly(oval(head, 2.6, 2.2, (hv).angle()), "fur")
	poly([head + up * 1.2, head + hv * 5.0 + up * 0.2, head + hv * 5.2 - up * 1.0, head - up * 1.6], "fur")
	ddot(head + hv * 5.0, 0.6, "nose")
	var ey := head + hv * 1.4 + up * 0.6
	if p.get("squint", false):
		dln(ey - hv * 0.6, ey + hv * 0.6, "eye", 0.6)
	else:
		ddot(ey, 0.6, "eye")
	f._eye = tp(ey)
	# the front arm, over everything
	var g := arm_(chest - up * 1.2 + fwd * 1.6, float(p.get("punch", 0.0)), false)
	if kk <= 0.5:
		f._tip = tp(g)


## One short arm from the shoulder s, punching out by "out" (0 to 1; below 0, drawn back),
## a red glove on the end. Returns where the glove is.
func arm_(s: Vector2, out: float, rear: bool) -> Vector2:
	var guard := s + fwd * 3.0 + up * 0.4
	var hit := s + Vector2(8.0, -0.6)
	var cock := s - fwd * 1.0 + Vector2(0, 1.6)
	var g := guard.lerp(hit, out) if out >= 0.0 else guard.lerp(cock, -out)
	ln(s, g, dk("fur", 0.25) if rear else "fur", 1.4)
	poly(oval(g + Vector2(0.6, 0), 1.9, 1.7, 0.0), dk("glove", 0.25) if rear else "glove")
	dln(g + Vector2(-0.8, 0.9), g + Vector2(0.4, 1.4), "gold", 0.6)
	return g + Vector2(1.6, 0)


func oval(c0: Vector2, rx: float, ry: float, rot: float) -> Array:
	var pts: Array = []
	for i in 10:
		var a := TAU * i / 10.0
		pts.append(c0 + Vector2(cos(a) * rx, sin(a) * ry).rotated(rot))
	return pts
