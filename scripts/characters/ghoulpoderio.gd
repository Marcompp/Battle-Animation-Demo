extends "res://scripts/characters/ghoulkin.gd"
## A ghoul poderio: a ghoul grown strong enough for one mind to take hold and give it a
## shape. Ogre-sized and hunched, still all black shadow rimmed in violet, with a horned white
## mask, long arms and long white claws. Shadow smokes off its shoulders.


func _init() -> void:
	super()
	arm_w = 3.4
	leg_w = 3.4
	waist = 3.4
	chest = 4.6
	arm_len = 7.0
	arm2_rest = 110
	hefty = true


func poses() -> Dictionary:
	return {
		"idle": {"lean": 10, "crouch": 3, "stance": 6, "arm": 70, "sword": 70, "arm2": 110, "jaw": 0.0},
		"ready": {"lean": 18, "crouch": 4, "stance": 8, "arm": 40, "sword": 40, "arm2": 120, "jaw": 0.1},
		"windup": {"lean": -8, "crouch": 2, "stance": 9, "arm": -130, "sword": -130, "arm2": 140, "jaw": 0.8},
		"slash": {"lean": 30, "crouch": 5, "stance": 11, "arm": 50, "sword": 50, "arm2": 150, "jaw": 0.3},
		"slash_up": {"lean": 0, "crouch": 1, "stance": 8, "arm": -60, "sword": -60, "arm2": 140, "jaw": 0.3},
		"lowwind": {"lean": 22, "crouch": 5, "stance": 10, "arm": 110, "sword": 110, "arm2": 150, "jaw": 0.4},
		"thrust": {"lean": 26, "crouch": 4, "stance": 12, "arm": 5, "sword": 5, "arm2": 150, "ext": 1.0, "jaw": 0.4},
		"crit_ready": {"lean": -4, "crouch": 1, "stance": 6, "arm": -80, "sword": -80, "arm2": -100, "jaw": 0.8},
		"run": {"lean": 26, "arm": 80, "sword": 80, "arm2": 140, "hair": 4, "jaw": 0.1},
		"run2": {"lean": 24, "arm": 90, "sword": 90, "arm2": 130, "hair": 5, "jaw": 0.0},
		"dodge": {"lean": -20, "arm": 60, "sword": 60, "arm2": 150, "hair": 4, "jaw": 0.0},
		"hurt": {"lean": -18, "arm": 70, "sword": 90, "arm2": 150, "jaw": 0.5},
		"fallen": {"arm": 90, "sword": 150, "arm2": 160, "jaw": 0.6},
	}


func behind() -> void:
	var s := sin(f.t * 3.0)
	for k in 3:
		var r := b(-chest + 1.0 + k * 1.6, 8.4 - k * 0.4)
		ribbon([r, r + Vector2(-2.6 - hf, -2.6 - s * 0.6 - k), r + Vector2(-5.0 - hf * 1.5, -3.6 - s - k * 1.4)], "shade", 2.0, 0.4)


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var q: Variant = dk("shade", 0.3) if rear and not mono else "shade"
	ln(hip, k, q, leg_w + 0.6)
	ln(k, ft + Vector2(0, -1), q, leg_w)
	poly([ft + Vector2(-1.8, -2.2), ft + Vector2(1.6, -2.2), ft + Vector2(3.0, 0.2), ft + Vector2(-2.0, 0.2)], q)
	for i in 2:
		ln(ft + Vector2(2.4 + i * 0.4, -0.4), ft + Vector2(3.8 + i * 0.5, 0.2), "claw", 0.5)
	if not rear:
		rim([hip + Vector2(waist * 0.5, 0), k, ft + Vector2(1.4, -1.6)], 0.4)


func torso() -> void:
	# a hunched shadow, broad across the shoulders, ragged at the waist
	var pts := [b(-chest - 0.6, 7.2), b(-chest + 0.6, 9.4), b(chest - 0.4, 9.2), b(chest + 0.8, 6.8), b(waist + 0.4, 1.0),
		b(waist - 0.4, -1.8), b(1.0, -0.8), b(-0.6, -2.0), b(-2.2, -0.6), b(-waist - 0.2, -1.4), b(-waist, 1.0)]
	poly(pts, "shade")
	rim([b(-chest + 0.6, 9.4), b(chest - 0.4, 9.2), b(chest + 0.8, 6.8), b(waist + 0.4, 1.0)], 0.5)
	dpoly([b(0.4, 7.6), b(3.0, 7.0), b(1.6, 4.2)], "shade2")


func face() -> void:
	ln(b(0.6, 8.6), head + Vector2(0.4, 0.4), "shade", 3.0)
	dot(h(0.0, 0.0), 3.3, "shade")
	var mc := h(0.6, 0.0)
	# two horns off the brow of the mask, swept back
	poly([h(-1.6, -1.8), h(-3.6, -2.6), h(-4.4, -4.6), h(-3.4, -6.4), h(-3.0, -4.4), h(-2.0, -3.2), h(-0.6, -2.8)], "mask2")
	poly([h(0.6, -2.6), h(-0.4, -3.6), h(0.0, -5.4), h(1.6, -6.8), h(1.2, -5.0), h(1.8, -3.8), h(2.6, -3.2)], "mask2")
	mask(mc, 1.0, float(p.get("jaw", 0.0)), nod)
	f._eye = f._tp(mask_eye(mc, 1.0, nod))


## The long white claws of the front hand.
func weapon() -> void:
	var ad := (hand - sh).normalized()
	for k in 3:
		var a := ad.rotated((k - 1) * 0.32)
		var tip := hand + a * 4.2 + a.orthogonal() * 0.6
		poly([hand + a.orthogonal() * 0.5, tip, hand - a.orthogonal() * 0.5], "claw")
		if k == 1:
			f._tip = f._tp(tip)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var q: Variant = dk("shade", 0.3) if rear and not mono else "shade"
	ln(from, to, q, arm_w)
	dot(to, 2.0, q)
	if rear:
		var ad := (to - from).normalized()
		for k in 3:
			ln(to, to + ad.rotated((k - 1) * 0.35) * 2.6, "claw", 0.6)
	else:
		rim([from.lerp(to, 0.2), to], 0.4)
