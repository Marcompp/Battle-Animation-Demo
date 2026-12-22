extends "res://scripts/characters/ghoulkin.gd"
## A ghoul lorde: the last step of a ghoul's growth, when it has taken in enough to hold one
## shape for good. A man's size and build, of black shadow, with white bone over it: ribs,
## collarbones, forearm plates and shins. A mane of ash-white hair frames the mask. He fights
## with black fire, held in the front hand.


func _init() -> void:
	super()
	arm_w = 2.3
	leg_w = 2.6
	waist = 2.5
	chest = 3.3
	arm2_rest = 110


func poses() -> Dictionary:
	return {
		"idle": {"lean": 2, "crouch": 1, "stance": 5, "arm": 60, "sword": -40, "arm2": 110},
		"ready": {"lean": 6, "crouch": 2, "stance": 7, "arm": 20, "sword": -30, "arm2": 60},
		"cast": {"lean": -6, "crouch": 1, "stance": 7, "arm": -60, "sword": -70, "arm2": -120},
		"cast_up": {"lean": 10, "crouch": 3, "stance": 8, "arm": -4, "sword": 0, "arm2": 150, "ext": 0.8},
		"crit_ready": {"lean": -8, "crouch": 0, "stance": 5, "arm": -110, "sword": -90, "arm2": -70},
		"windup": {"lean": -10, "crouch": 2, "stance": 8, "arm": -130, "sword": -160, "arm2": -60},
		"slash": {"lean": 22, "crouch": 4, "stance": 11, "arm": 30, "sword": 50, "arm2": 150},
		"slash_up": {"lean": 4, "crouch": 2, "stance": 9, "arm": -50, "sword": -70, "arm2": 150},
		"thrust": {"lean": 18, "crouch": 3, "stance": 12, "arm": 0, "sword": 0, "arm2": 160, "ext": 1.0},
		"run": {"lean": 18, "arm": 60, "sword": -30, "arm2": 130, "hair": 4},
		"run2": {"lean": 17, "arm": 66, "sword": -26, "arm2": 120, "hair": 5},
		"jump": {"arm": -60, "sword": -80, "arm2": -100},
		"dodge": {"lean": -18, "arm": 50, "sword": -40, "arm2": 150, "hair": 4},
		"hurt": {"lean": -16, "arm": 70, "sword": 40, "arm2": 150},
		"fallen": {"arm": 90, "sword": 150, "arm2": 160},
	}


func behind() -> void:
	# the mane, down past the shoulders and blown back
	var s := sin(f.t * 2.6) * 0.6
	poly([h(-0.6, -3.8), h(-3.6, -3.2), h(-5.4 - hf * 0.6, 0.6), b(-chest - 2.8 - hf, 4.2 + s), b(-chest - 1.0, 3.0), b(-chest - 1.8 - hf * 0.6, 5.8 + s),
		b(-0.6, 7.6), h(-0.8, 3.0)], "hair")
	dln(h(-3.4, -1.6), b(-chest - 1.8 - hf * 0.8, 4.6 + s), dk("hair", 0.25), 0.5)
	dln(h(-2.2, 0.4), b(-chest - 0.8, 5.6 + s), dk("hair", 0.25), 0.5)


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var q: Variant = dk("shade", 0.3) if rear and not mono else "shade"
	ln(hip, k, q, leg_w + 0.2)
	ln(k, ft + Vector2(0, -1), q, leg_w)
	dln(k.lerp(ft, 0.15), k.lerp(ft, 0.8), "bone2" if rear else "bone", 1.1)
	poly([ft + Vector2(-1.6, -2.0), ft + Vector2(1.2, -2.0), ft + Vector2(2.8, 0.2), ft + Vector2(-1.8, 0.2)], q)
	ln(ft + Vector2(2.2, -0.2), ft + Vector2(3.4, 0.3), "bone", 0.5)


func torso() -> void:
	trunk("shade")
	rim([b(-chest + 1.0, 8.6), b(chest - 1.0, 8.6), b(chest, 7.2), b(waist, 0.0)], 0.45)
	# the bones over the shadow: collarbone, ribs, the spine's end at the waist
	dln(b(-chest + 0.8, 7.8), b(chest - 0.4, 7.6), "bone", 0.7)
	for i in 3:
		var y := 6.2 - i * 1.4
		dln(b(-0.4, y), b(chest - 0.6 - i * 0.3, y - 0.6), "bone", 0.6)
		dln(b(-0.4, y), b(-chest + 1.0 + i * 0.3, y - 0.6), "bone2", 0.6)
	dln(b(-0.4, 7.4), b(-0.4, 2.8), "bone", 0.7)
	poly([b(-waist - 0.2, 0.6), b(waist + 0.2, 0.6), b(waist + 0.6, -1.4), b(0.4, -0.4), b(-waist - 0.6, -1.4)], "shade")
	dln(b(-waist, 0.4), b(waist, 0.4), "bone2", 0.6)


func face() -> void:
	ln(b(0.2, 8.0), head, "shade", 2.2)
	dot(h(0, 0), 3.1, "shade")
	mask(h(0.3, 0.1), 0.88, float(p.get("jaw", 0.0)), nod)
	f._eye = f._tp(mask_eye(h(0.3, 0.1), 0.88, nod))
	# the mane's fringe over the brow and the locks down the sides of the mask
	var s := sin(f.t * 2.6) * 0.3
	poly([h(-2.8, -1.0), h(-2.6, -3.4), h(-0.6, -4.4), h(2.2, -4.0), h(3.6, -2.6), h(2.0, -3.0), h(2.4, -2.0), h(0.6, -3.0), h(-0.4, -2.4), h(-1.4, 0.4)], "hair")
	poly([h(-1.8, -1.0), h(-1.0, 1.4), h(-1.6, 4.6 + s), h(-2.8, 2.0)], "hair")


## Black fire in the front hand: a flickering tongue of it, darker than the shadow, with a
## violet edge.
func weapon() -> void:
	var ad := (hand - sh).normalized()
	var c := hand + ad * 1.2
	var u := Vector2(0, -1).lerp(ad, 0.3).normalized()
	var n := Vector2(-u.y, u.x)
	var s := sin(f.t * 11.0)
	var tip := c + u * (5.0 + s * 0.6) + n * (sin(f.t * 7.0) * 0.8)
	poly([c + n * 1.8, c + n * 1.4 + u * 2.2, c + n * 2.0 + u * 3.6 + n * 0.4 * s, c + n * 0.6 + u * 3.0, tip, c - n * 0.6 + u * 3.2, c - n * 1.8 + u * 3.0 - n * 0.4 * s, c - n * 1.4 + u * 1.6, c - n * 1.8], Color(0.08, 0.03, 0.12))
	if not mono:
		var g: Color = f.pal["glow"]
		ln(c + n * 1.8, c + n * 1.4 + u * 2.2, g, 0.5)
		ln(c + n * 0.6 + u * 3.0, tip, g, 0.5)
		ln(c - n * 1.8, c - n * 1.4 + u * 1.6, g, 0.5)
		ddot(c + u * 1.0, 0.8, Color(g, 0.6))
	f._tip = f._tp(tip)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var q: Variant = dk("shade", 0.3) if rear and not mono else "shade"
	ln(from, to, q, arm_w)
	dln(from.lerp(to, 0.55), from.lerp(to, 0.9), "bone2" if rear else "bone", 1.0)
	dot(to, 1.5, q)
	var ad := (to - from).normalized()
	for k in 2:
		ln(to, to + ad.rotated((k - 0.5) * 0.5) * 1.6, "bone", 0.5)
