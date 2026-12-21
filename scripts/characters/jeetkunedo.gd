extends "res://scripts/characters/character.gd"
## A Jeet Kune Do fighter: a yellow tracksuit with a black stripe down the side, a
## swept red-brown undercut, his strong hand forward. He never stops bouncing on his
## toes. Pose key "flat" stretches the front fingertips out to touch.


func _init() -> void:
	arm_w = 2.4
	leg_w = 2.7
	waist = 2.4
	chest = 3.2


func poses() -> Dictionary:
	return {
		"idle": {"lean": 4, "crouch": 2, "stance": 8, "arm": 12, "bounce": 1.0},
		"ready": {"lean": 8, "crouch": 3, "stance": 9, "arm": 2, "bounce": 1.0},
		"crit_ready": {"lean": -6, "crouch": 4, "stance": 10, "arm": -8, "arm2": 160},
		"slash": {"arm": 6, "ext": 1.6},
		"thrust": {"arm": 6, "ext": 1.6},
		"lowwind": {"lean": -8, "crouch": 2, "stance": 5, "arm": 20, "kick": 0.5, "kang": 20.0},
		"slash_up": {"lean": -40, "crouch": 1, "stance": 3, "arm": 60, "kick": 1.0, "kang": -20.0},
	}


func animate(q: Dictionary) -> Dictionary:
	if not q.has("bounce"):
		return q
	q = q.duplicate()
	q["crouch"] = float(q["crouch"]) + absf(sin(f.t * 6.5)) * 1.5 * float(q["bounce"])
	q["arm"] = float(q["arm"]) + sin(f.t * 6.5) * 7.0
	return q


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	super(k, ft, rear)
	if not rear:
		dln(hip + Vector2(0.2, 0.4), k + Vector2(-0.2, 0), "stripe", 0.9)
		dln(k + Vector2(-0.2, 0), ft + Vector2(-0.4, -2.0), "stripe", 0.9)


func torso() -> void:
	trunk("tunic")
	poly([b(-chest, 7.4), b(-chest + 1.4, 7.8), b(-waist + 1.2, -0.6), b(-waist, -0.6)], "stripe")
	dln(b(0.9, 8.0), b(1.0, 0.0), "tunic2", 0.6)
	ln(b(-0.8, 8.7), b(2.0, 8.4), "stripe", 1.2)


func face() -> void:
	skull()
	var fl := hf * 0.5
	# shaved at the sides, long on top and swept back
	poly([h(-3.2, 1.6), h(-3.3, -1.4), h(0.4, -2.0), h(-0.8, 0.8)], "hair2")
	poly([h(-3.2, -1.0), h(-5.4 - fl, -2.6), h(-4.0 - fl, -4.2), h(-0.6, -5.4), h(3.0, -4.4), h(3.4, -1.8), h(1.0, -1.7)], "hair")
	dln(h(-3.6 - fl, -3.0), h(1.6, -3.7), "hair2", 0.7)
	eye()
	dln(h(1.0, -1.0), h(2.9, -0.8), "hair2", 0.7)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	super(from, to, rear)
	if not rear:
		dln(from, from.lerp(to, 0.75), "stripe", 0.8)
	if p.get("flat", false) and not rear:
		var v := (to - from).normalized()
		ln(to, to + v * 1.8, "skin", 1.2)
