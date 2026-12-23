extends "res://scripts/characters/character.gd"
## A spellsword: a long silver-white braid, a violet long coat split for riding under a
## steel breastplate and one pauldron, and a straight sword with a sigil on the fuller.
## Her rear hand is free for spells. Pose key "elem" lights the blade with an element:
## 1 fire, 2 ice, 3 lightning (0 or none: plain steel); "cast" (0 to 1) lights the open
## rear hand in the same colour.

const ELEM_COLS := [Color(0.75, 0.6, 1.0), Color(1.0, 0.55, 0.2), Color(0.6, 0.9, 1.0), Color(1.0, 0.95, 0.45)]


func _init() -> void:
	arm_w = 2.2
	leg_w = 2.4
	waist = 2.4
	chest = 3.0
	arm2_rest = 120


func poses() -> Dictionary:
	return {
		"idle": {"lean": 4, "crouch": 1, "stance": 5, "arm": 60, "sword": 70, "arm2": 110},
		"ready": {"lean": 12, "crouch": 4, "stance": 9, "arm": 30, "sword": -20, "arm2": 150, "elem": 0},
		"run": {"arm2": 170},
		"run2": {"arm2": 165},
		"windup": {"arm2": 30},
		"slash": {"arm2": 170},
		"thrust": {"arm2": 170},
		"crit_ready": {"lean": 0, "crouch": 1, "stance": 6, "arm": -60, "sword": -86, "arm2": 10, "cast": 1.0},
		"jump": {"arm2": 200},
		"dodge": {"arm2": 200},
		"hurt": {"arm2": 150},
		"fallen": {"arm2": 160},
	}


## The colour of element e (see ELEM_COLS).
func elem_col(e: int) -> Color:
	return ELEM_COLS[clampi(e, 0, 3)]


func behind() -> void:
	# the braid, swinging behind
	var s := sin(f.t * 3.0) * 0.6
	ribbon([h(-2.4, -0.6), h(-4.6 - hf * 0.4, 2.4 + s), h(-5.6 - hf * 0.8, 6.0), h(-6.4 - hf * 1.2, 9.4 + s)], "hair", 2.4, 1.2)
	ddot(h(-6.4 - hf * 1.2, 9.6 + s), 0.9, "gold")
	# the coat tails, split behind
	poly([b(-waist, 1.0), b(-0.4, 1.0), hip + Vector2(-1.6 - hf * 0.6, 9.4), hip + Vector2(-5.4 - hf * 1.4, 9.0)], dk("coat", 0.2))


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var s := 0.2 if rear else 0.0
	ln(hip, k, dk("pants", s), leg_w + 0.2)
	ln(k, ft + Vector2(0, -1), dk("pants", s), leg_w)
	ln(k.lerp(ft, 0.1), ft + Vector2(0, -1), dk("boots", s), leg_w + 0.5)
	shoe(k, ft, rear, "boots")


func torso() -> void:
	trunk("coat")
	# the front skirt of the coat
	poly([b(-waist, 1.0), b(waist, 1.0), b(waist + 1.6 + hf * 0.1, -6.0), b(waist - 0.6, -6.4), b(0.4, -0.6)], "coat")
	dln(b(waist - 0.2, 0.8), b(waist + 1.0, -5.8), "gold", 0.6)
	# the breastplate
	poly([b(-chest + 0.4, 7.6), b(chest - 0.2, 7.8), b(chest - 0.4, 3.4), b(waist - 0.2, 1.6), b(-waist + 0.4, 1.6)], "steel")
	dln(b(0.6, 7.4), b(0.6, 2.0), "steel_hi", 0.6)
	ln(b(-waist - 0.1, 1.0), b(waist + 0.1, 1.0), "belt", 1.1)
	ddot(b(1.4, 1.0), 0.7, "gold")


func face() -> void:
	skull()
	eye()
	dln(h(1.9, 2.0), h(2.7, 1.9), dk("skin", 0.35), 0.5)
	# swept silver hair with a gold circlet
	poly([h(-3.4, 1.4), h(-3.6, -1.6), h(-1.6, -3.6), h(1.4, -3.6), h(3.4, -2.2), h(3.2, -1.2), h(1.6, -2.0), h(0.2, -1.6), h(-1.0, -0.4), h(-1.6, 1.6)], "hair")
	dln(h(-3.2, -1.8), h(3.4, -1.6), "gold", 0.8)
	ddot(h(3.0, -1.6), 0.6, "gem")


func weapon() -> void:
	var n := Vector2(sw.y, -sw.x)
	ln(hand - sw * 2.0, hand + sw * 0.8, "grip", 1.2)
	dot(hand - sw * 2.4, 0.9, "gold")
	ln(hand + sw * 1.0 + n * 2.4, hand + sw * 1.0 - n * 2.4, "gold", 1.1)
	var tip := blade(hand + sw * 1.4, sw, 13.0, 2.0)
	var e := int(p.get("elem", 0))
	var ec := elem_col(e)
	ddot(hand + sw * 3.6, 0.6, ec)  # the sigil on the fuller
	if e > 0 and not mono:
		ln(hand + sw * 1.6, tip, Color(ec, 0.4), 4.0)
		dln(hand + sw * 1.6, tip, Color(ec.lightened(0.6), 0.9), 0.9)
		var fl := sin(f.t * 22.0) * 0.6
		for i in 3:
			var q := hand + sw * (4.0 + i * 3.6)
			dln(q, q + n * (2.0 + fl) - sw * 1.0, Color(ec, 0.7), 1.0)
	f._tip = tp(tip)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var s := 0.18 if rear else 0.0
	ln(from, to, dk("coat", s), arm_w)
	ln(from.lerp(to, 0.65), to, dk("glove", s), arm_w + 0.3)
	dot(to, 1.4, dk("glove", s))
	if not rear:
		dot(from, 2.2, "steel")  # the one pauldron
		dln(from + Vector2(-1.4, -0.6), from + Vector2(1.4, -0.6), "steel_hi", 0.5)
	else:
		var g := float(p.get("cast", 0.0))
		if g > 0.0 and not mono:
			var ec := elem_col(int(p.get("elem", 0)))
			dot(to, 2.0 + g * 1.6, Color(ec, 0.35 * g))
			dot(to, 1.0 + g * 0.6, Color(ec.lightened(0.6), 0.8 * g))
