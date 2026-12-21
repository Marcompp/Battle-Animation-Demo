extends "res://scripts/characters/character.gd"
## A boxer: a flat-top, a bare chest, red gloves as big as his head, white trunks with
## a red stripe, high boots. Bobs behind his guard.


func _init() -> void:
	arm_w = 2.9
	leg_w = 2.8
	waist = 2.6
	chest = 3.9
	arm_len = 6.2


func poses() -> Dictionary:
	return {
		"idle": {"lean": 8, "crouch": 3, "stance": 8, "arm": -8, "arm2": -26, "bob": 1.0},
		"ready": {"lean": 14, "crouch": 4, "stance": 9, "arm": -6, "arm2": -20, "bob": 1.0},
		"crit_ready": {"lean": 6, "crouch": 5, "stance": 10, "arm": 0, "arm2": 20},
		"windup": {"arm": 140, "arm2": -10},
		"slash": {"arm": 6, "arm2": -20, "ext": 3.0},
		"thrust": {"arm": 4, "arm2": -20, "ext": 3.0},
		# no kicks: he ducks, and comes up with an uppercut
		"lowwind": {"lean": 20, "crouch": 7, "stance": 10, "arm": 80, "arm2": -20, "kick": 0.0},
		"slash_up": {"lean": -8, "crouch": 0, "stance": 7, "arm": -52, "arm2": 10, "kick": 0.0, "ext": 1.5},
	}


func animate(q: Dictionary) -> Dictionary:
	if not q.has("bob"):
		return q
	q = q.duplicate()
	q["crouch"] = float(q["crouch"]) + sin(f.t * 5.0) * 1.0
	q["lean"] = float(q["lean"]) + sin(f.t * 2.5) * 6.0
	return q


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var q: Variant = dk("skin", 0.2) if rear else "skin"
	ln(hip, k, q, leg_w + 0.4)
	ln(k, ft + Vector2(0, -1), q, leg_w - 0.2)
	ln(k.lerp(ft, 0.45), ft + Vector2(0, -1.2), dk("boots", 0.15) if rear else "boots", leg_w)
	shoe(k, ft, rear, "boots")
	# the leg of the trunks
	ln(hip, hip.lerp(k, 0.72), dk("pants", 0.14) if rear else "pants", 4.4)
	if not rear:
		dln(hip + Vector2(0.4, 0), hip.lerp(k, 0.86) + Vector2(0.2, 0), "band", 1.0)


func torso() -> void:
	trunk("skin")
	var sd := dk("skin", 0.28)
	dln(b(0.4, 5.0), b(3.5, 4.9), sd, 0.8)
	dln(b(1.4, 4.8), b(1.3, 1.6), sd, 0.6)
	dln(b(0.2, 3.2), b(2.6, 3.2), sd, 0.6)
	ln(b(-2.8, 0.4), b(2.8, 0.4), "band", 1.9)


func face() -> void:
	ln(b(0.2, 8.0), head, "skin", 2.8)
	dot(h(0, 0), 3.1, "skin")
	poly([h(-3.2, 0.2), h(-3.4, -4.6), h(2.9, -5.0), h(3.0, -2.0), h(0.4, -1.8), h(-1.4, 0.4)], "hair")
	eye()
	dln(h(1.0, -1.3), h(2.9, -1.0), "hair", 0.7)
	dln(h(1.6, 1.9), h(3.0, 1.8), "blade_hi", 0.8)  # the gumshield


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	ln(from, to, dk("skin", 0.18) if rear else "skin", arm_w)
	var v := (to - from).normalized()
	var n := Vector2(v.y, -v.x)
	var g: Variant = dk("glove", 0.2) if rear else "glove"
	ln(to - v * 1.6, to - v * 0.4, "blade_hi", 2.8)
	dot(to + v * 1.2, 2.9, g)
	dot(to + v * 0.6 + n * 1.6, 1.4, g)
	ddot(to + v * 1.6 + n * 0.8, 0.9, "glove_hi")
