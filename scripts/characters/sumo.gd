extends "res://scripts/characters/character.gd"
## A sumo wrestler: a mountain of a man in a purple mawashi, hair in a topknot, and
## open palms.


func _init() -> void:
	arm_w = 4.0
	leg_w = 4.8
	waist = 6.0
	chest = 5.6
	arm_len = 7.6
	hefty = true


func poses() -> Dictionary:
	return {
		"idle": {"lean": 6, "crouch": 3, "stance": 8, "arm": 42, "arm2": 62},
		"ready": {"lean": 16, "crouch": 5, "stance": 10, "arm": 12, "arm2": 34},
		"crit_ready": {"lean": 4, "crouch": 6, "stance": 11, "arm": 16, "arm2": 150},
		"windup": {"lean": 6, "crouch": 5, "stance": 10, "arm": 60, "arm2": 0},
		"slash": {"lean": 22, "crouch": 5, "stance": 12, "arm": 0, "arm2": 60, "ext": 3.0},
		"thrust": {"lean": 26, "crouch": 5, "stance": 13, "arm": 0, "arm2": 8, "ext": 3.0},
		"lowwind": {"lean": 22, "crouch": 7, "stance": 11, "arm": 60, "arm2": 70, "kick": 0.0},
		"slash_up": {"lean": 2, "crouch": 2, "stance": 11, "arm": -34, "arm2": -20, "kick": 0.0, "ext": 2.0},
		"run": {"lean": 26, "stance": 9, "arm": 20, "arm2": 60},
		"run2": {"lean": 24, "stance": 3, "arm": 50, "arm2": 20},
		"charge": {"lean": 48, "crouch": 5, "stance": 12, "arm": 6, "arm2": 20},
	}


## His arms start lower and further out than most: over the belly, clear of the face.
func _skeleton() -> void:
	super()
	hand += fwd * 2.2 - up * 2.6
	back += fwd * 2.4 - up * 2.0
	# a raised leg has to clear the belly to be seen
	var kk := clampf(float(p.get("kick", 0.0)), 0.0, 1.0)
	ff = hip + (ff - hip) * (1.0 + 0.4 * kk)
	fk = hip + (fk - hip) * (1.0 + 0.4 * kk)


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var q: Variant = dk("skin", 0.14) if rear else "skin"
	var r := hip + Vector2(-2.2 if rear else 2.0, 0)
	ln(r, k, q, leg_w + 1.0)
	ln(k, ft + Vector2(0, -2.0), q, leg_w - 0.6)
	shoe(k, ft, rear, "skin")


func torso() -> void:
	# the belly goes in front of everything
	dot(b(-1.6, 3.2), 5.9, "skin")
	dot(b(1.8, 2.4), 6.2, "skin")
	dot(b(0.2, 6.2), 5.2, "skin")
	var sd := dk("skin", 0.2)
	dln(b(0.6, 5.2), b(4.8, 5.0), sd, 0.8)
	dln(b(-3.4, 5.4), b(-0.6, 5.0), sd, 0.7)
	ddot(b(4.2, 1.8), 0.6, sd)
	# the mawashi: a thick belt, a front flap, stiff strings hanging off it
	ln(b(-6.6, -1.6), b(6.4, -2.2), "belt", 3.4)
	dln(b(-6.2, -0.6), b(6.0, -1.2), "gold", 0.7)
	poly([b(1.2, -2.0), b(5.4, -2.2), b(4.6, -6.4), b(1.8, -6.2)], "belt")
	for i in 3:
		dln(b(1.4 + i * 1.7, -3.4), b(1.2 + i * 1.8 - hf * 0.2, -7.6), "gold", 0.6)


func face() -> void:
	ln(b(0.6, 8.6), head, "skin", 5.0)
	dot(h(0.2, 0.2), 3.5, "skin")
	dot(h(1.2, 2.0), 2.4, "skin")  # jowls
	# oiled hair swept up into the topknot, folded forward over the crown
	poly([h(-3.6, 1.2), h(-3.7, -1.6), h(-1.6, -3.7), h(1.6, -3.4), h(2.0, -2.2), h(-1.0, -1.4), h(-2.0, 1.2)], "hair")
	ln(h(-2.8, -3.6), h(0.8, -4.9), "hair", 1.9)
	dln(h(-1.9, -4.4), h(-1.5, -3.4), "gold", 0.8)
	dln(h(1.2, -1.4), h(3.2, -0.7), "hair", 0.8)
	dln(h(1.5, 0.2), h(2.8, 0.2), "eye", 0.8)
	dln(h(1.8, 2.3), h(3.2, 2.2), dk("skin", 0.4), 0.6)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var q: Variant = dk("skin", 0.16) if rear else "skin"
	ln(from, from.lerp(to, 0.55), q, arm_w + 1.0)
	ln(from, to, q, arm_w - 0.4)
	# an open hand, the palm to the foe
	var v := (to - from).normalized()
	var n := Vector2(v.y, -v.x)
	ln(to - n * 1.2, to + n * 2.4 + v * 0.4, q, 2.0)
	if not rear:
		dln(from.lerp(to, 0.35) - n * 1.8, from.lerp(to, 0.95) - n * 1.7, dk("skin", 0.2), 0.6)
