extends "res://scripts/characters/character.gd"
## Platokles, philosopher and pankratiast: a big white beard and a balding crown with
## a laurel on it, a white chiton off one shoulder with a blue hem, and a boxer's arms.
## Pose key "point" raises a finger to make one.


func _init() -> void:
	arm_w = 3.3
	leg_w = 3.1
	waist = 3.4
	chest = 4.4


func poses() -> Dictionary:
	return {
		"idle": {"lean": 2, "crouch": 1, "stance": 6, "arm": 8, "arm2": 20},
		"ready": {"lean": 10, "crouch": 3, "stance": 9, "arm": -12, "arm2": -20},
		"crit_ready": {"lean": -4, "crouch": 3, "stance": 9, "arm": -45, "arm2": 130, "ext": 2.0, "point": true},
		"slash": {"arm": 8, "ext": 2.0},
		"thrust": {"arm": 8, "ext": 2.0},
		# a knee, not a kick: he is not as young as he was
		"lowwind": {"lean": 14, "crouch": 3, "stance": 8, "arm": 0, "arm2": 10, "kick": 0.0},
		"slash_up": {"lean": -8, "crouch": 1, "stance": 5, "arm": 40, "arm2": 60, "kick": 0.62, "kang": -8.0},
	}


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var q: Variant = dk("skin", 0.16) if rear else "skin"
	ln(hip, k, q, leg_w + 0.4)
	ln(k, ft + Vector2(0, -1), q, leg_w - 0.3)
	shoe(k, ft, rear, "boots")
	for i in 2:
		var m := k.lerp(ft, 0.5 + i * 0.2)
		dln(m + Vector2(-1.3, 0.4), m + Vector2(1.3, -0.4), "boots", 0.6)


func torso() -> void:
	trunk("skin")
	dln(b(1.0, 5.4), b(4.0, 5.2), dk("skin", 0.22), 0.7)
	# the chiton: from the rear shoulder, across and down to the knee
	var fl := hf * 0.5
	poly([b(-4.4, 8.6), b(-1.0, 9.0), b(2.4, 3.6), b(4.0, 0.6), hip + Vector2(5.4, 5.6), hip + Vector2(-4.8 - fl, 6.2), b(-3.8, 0.6)], "tunic")
	ln(hip + Vector2(-4.7 - fl, 5.9), hip + Vector2(5.2, 5.3), "band", 1.2)
	dln(b(-0.8, 8.6), b(2.6, 3.4), "band", 0.9)
	for i in 3:
		dln(b(-2.4 + i * 2.2, 0.2), hip + Vector2(-2.8 + i * 2.6 - fl * 0.6, 5.0), "tunic2", 0.8)
	ln(b(-3.6, 0.8), b(3.8, 0.8), "gold", 1.2)


func face() -> void:
	skull()
	# hair round the sides only, and the beard
	poly([h(-3.5, -1.2), h(-1.6, -1.6), h(-0.8, 1.6), h(-1.8, 3.6), h(-4.0, 2.2)], "hair")
	var sway := sin(f.t * 2.4) * 0.4 - hf * 0.25
	poly([h(-0.8, 1.0), h(3.2, 1.0), h(3.8, 2.6), h(2.8 + sway, 6.4), h(1.6 + sway, 7.8), h(0.2 + sway * 0.5, 6.0), h(-1.0, 3.2)], "hair")
	dln(h(1.4, 2.6), h(1.6 + sway, 6.2), "hair2", 0.7)
	dln(h(1.8, 1.7), h(3.2, 1.7), dk("skin", 0.45), 0.6)
	dln(h(1.0, -1.4), h(3.3, -1.1), "hair", 1.0)
	dln(h(2.0, -0.5), h(2.0, 0.4), "eye", 0.8)
	# laurel
	ln(h(-3.1, -1.6), h(2.6, -2.2), "leaf", 0.9)
	for i in 4:
		dln(h(-2.6 + i * 1.6, -1.8), h(-3.2 + i * 1.6, -3.2), "leaf", 0.9)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var q: Variant = dk("skin", 0.15) if rear else "skin"
	ln(from, from.lerp(to, 0.5), q, arm_w + 0.7)
	ln(from, to, q, arm_w - 0.3)
	dot(to, 1.9, q)
	# leather thongs round the fist
	var v := (to - from).normalized()
	var n := Vector2(v.y, -v.x)
	dln(to - v * 1.6 - n * 1.4, to - v * 1.6 + n * 1.4, "boots", 1.2)
	if not rear and p.get("point", false):
		ln(to, to + v * 3.2, q, 1.0)
