extends "res://scripts/characters/character.gd"
## A scissor, the arena's armoured gladiator: a smooth round helmet with two eye holes, like
## the secutor's, a coat of bronze scales to the hip, greaves on both shins, and his sword arm
## sealed to the elbow in a steel tube that ends in a crescent blade, its curved edge out.


func _init() -> void:
	arm_w = 3.0
	leg_w = 3.0
	waist = 3.1
	chest = 4.1
	arm2_rest = 40


func poses() -> Dictionary:
	return {
		"idle": {"lean": 3, "crouch": 1, "stance": 6, "arm": 40, "sword": 40, "arm2": 60},
		"ready": {"lean": 10, "crouch": 4, "stance": 9, "arm": 4, "sword": 4, "arm2": 30},
		"run": {"arm": 60, "arm2": 150},
		"run2": {"arm": 50, "arm2": 160},
		"windup": {"arm": -120, "arm2": 40},
		"slash": {"arm": 40, "arm2": 150},
		"lowwind": {"arm": 130, "arm2": 30},
		"slash_up": {"arm": -50, "arm2": 140},
		"thrust_wind": {"arm": 170, "arm2": 20},
		"thrust": {"arm": 4, "arm2": 150},
		"crit_ready": {"lean": -2, "crouch": 1, "stance": 7, "arm": -70, "arm2": 60},
		"jump": {"arm": -100, "arm2": 40},
		"dodge": {"arm": 90, "arm2": 30},
		"hurt": {"arm": 70, "arm2": 140},
		"fallen": {"arm": 80, "arm2": 150},
	}


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var s := 0.18 if rear else 0.0
	ln(hip, k, dk("skin", s), leg_w + 0.4)
	ln(k, ft + Vector2(0, -1), dk("skin", s), leg_w - 0.3)
	ln(k.lerp(ft, 0.05), k.lerp(ft, 0.85), dk("gold", s), leg_w + 0.1)
	dln(k.lerp(ft, 0.1) + Vector2(0.8, 0), k.lerp(ft, 0.8) + Vector2(0.8, 0), dk("blade_hi", s + 0.2), 0.6)
	foot(k, ft, rear)


func torso() -> void:
	var fl := hf * 0.4
	poly([b(-3.0, 1.2), b(3.1, 1.2), hip + Vector2(3.8, 4.2), hip + Vector2(1.0, 6.4), hip + Vector2(-1.4 - fl, 4.6), hip + Vector2(-3.8 - fl, 4.8)], "cloth")
	trunk("scale")
	# the scales, row on row
	for r in 5:
		for i in 4:
			var x := -2.6 + i * 1.8 + (0.9 if r % 2 == 1 else 0.0)
			dln(b(x - 0.7, 1.8 + r * 1.5), b(x + 0.7, 1.4 + r * 1.5), dk("scale", 0.35), 0.6)
	dln(b(2.6, 8.0), b(3.2, 2.4), dk("scale", -0.3), 0.7)
	ln(b(-3.2, 1.2), b(3.2, 1.2), "belt", 1.8)
	ddot(b(1.6, 1.2), 0.8, "gold")


func face() -> void:
	ln(b(0.2, 8.0), head, "skin", 2.4)
	poly([h(-3.6, 0.2), h(-3.2, -3.0), h(-0.8, -5.0), h(1.8, -4.6), h(3.6, -2.0), h(3.9, 1.0), h(2.8, 4.0), h(0.4, 4.4), h(-2.0, 3.2), h(-4.6, 4.0)], "helm")
	dln(h(-3.2, -0.4), h(-1.0, 3.2), "helm2", 1.0)
	dln(h(0.0, -3.8), h(2.4, -2.6), "blade_hi", 0.8)
	ddot(h(1.4, -0.6), 1.2, "helm2")
	ddot(h(1.5, -0.6), 0.8, "eye")
	ddot(h(3.5, -0.4), 0.6, "eye")
	# a plume of crest feathers, short and stiff
	poly([h(-1.6, -4.6), h(-3.4, -7.0), h(0.2, -6.6), h(1.0, -4.8)], "crest")


## The crescent at the end of the tube: a half moon set across the arm, curved edge out.
func weapon() -> void:
	var d := (hand - sh).normalized()
	var m := hand + d * 2.2
	var outer: Array = []
	var inner: Array = []
	for i in 9:
		var a := deg_to_rad(-90.0 + i * 22.5)
		outer.append(m + d.rotated(a) * 5.0)
		inner.push_front(m + d * 0.6 + d.rotated(a) * 2.4)
	poly(outer + inner, "blade")
	for i in 8:
		dln(outer[i], outer[i + 1], "blade_hi", 0.6)
	f._tip = f._tp(m + d * 5.0)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	if rear:
		ln(from, to, dk("skin", 0.15), arm_w)
		ln(from.lerp(to, 0.5), to, dk("wrap", 0.2), arm_w + 0.2)
		dot(to, 1.7, dk("skin", 0.15))
		return
	# a scale sleeve to the elbow, then the steel tube over the forearm and fist
	ln(from, from.lerp(to, 0.5), "scale", arm_w + 0.3)
	var d := (to - from).normalized()
	ln(from.lerp(to, 0.42), to + d * 2.4, "steel", 3.6)
	dln(from.lerp(to, 0.5) + d.orthogonal() * 1.0, to + d * 2.0 + d.orthogonal() * 1.0, "blade_hi", 0.6)
	for k: float in [0.55, 0.85]:
		var q := from.lerp(to, k)
		dln(q + d.orthogonal() * 1.8, q - d.orthogonal() * 1.8, dk("steel", 0.35), 0.7)
