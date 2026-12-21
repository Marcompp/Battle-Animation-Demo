extends "res://scripts/characters/character.gd"
## A kung fu master: a jade silk jacket with white cuffs, black trousers, and a braid to
## her waist tied with a red ribbon. Open hands; "point" makes the front one two fingers.


func _init() -> void:
	arm_w = 2.5
	leg_w = 2.9
	waist = 2.2
	chest = 2.8


func poses() -> Dictionary:
	return {
		"idle": {"lean": 0, "crouch": 3, "stance": 9, "arm": -8, "arm2": 30},
		"ready": {"lean": 4, "crouch": 5, "stance": 11, "arm": -18, "arm2": 150},
		"crit_ready": {"lean": -6, "crouch": 1, "stance": 2, "arm": -40, "arm2": 200, "kick": 0.5, "kang": 30.0},
		"windup": {"lean": -8, "crouch": 5, "stance": 10, "arm": 150, "arm2": -10},
		"slash": {"arm": 6, "ext": 1.4},
		"thrust": {"arm": 6, "ext": 1.4},
		"slash_up": {"lean": -34, "crouch": 0, "stance": 2, "arm": 40, "arm2": 190, "kick": 1.0, "kang": -48.0},
	}


func behind() -> void:
	# the braid, trailing with every move
	var s := sin(f.t * 2.4) * 0.8
	var r := h(-2.6, 0.6)
	var pts := [r, r + Vector2(-1.8 - hf * 0.8, 3.4 - hf * 0.3), r + Vector2(-2.2 - hf * 1.6 + s * 0.5, 7.2 - hf * 0.7), r + Vector2(-2.0 - hf * 2.3 + s, 11.0 - hf * 1.2)]
	ribbon(pts, "hair", 2.2, 1.4)
	for i in 3:
		ddot((pts[i] as Vector2).lerp(pts[i + 1], 0.5), 0.6, "hair2")
	ln(pts[3], pts[3] + Vector2(-0.8 - hf * 0.4, 1.8), "band", 1.8)


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	super(k, ft, rear)
	dln(k.lerp(ft, 0.72) + Vector2(-1.2, 0), k.lerp(ft, 0.72) + Vector2(1.2, 0), "cuff", 1.0)


func torso() -> void:
	trunk("tunic")
	var fl := hf * 0.4
	poly([b(-2.4, 1.0), b(2.4, 1.0), hip + Vector2(3.6, 4.0), hip + Vector2(-3.4 - fl, 4.2)], "tunic")
	dln(hip + Vector2(-3.2 - fl, 4.0), hip + Vector2(3.4, 3.8), "gold", 0.8)
	ln(b(-2.4, 1.2), b(2.4, 1.2), "band", 1.4)
	ln(b(-1.0, 8.8), b(1.8, 8.6), "gold", 0.9)
	for i in 3:
		dln(b(0.4, 6.8 - i * 1.9), b(1.9, 6.8 - i * 1.9), "gold", 0.7)


func face() -> void:
	skull()
	poly([h(-3.5, 1.6), h(-3.6, -1.4), h(-1.6, -3.8), h(1.4, -3.8), h(3.2, -2.0), h(3.0, -0.6), h(1.2, -1.8), h(-0.4, -0.6), h(-1.4, 1.8)], "hair")
	dln(h(-1.8, -2.8), h(1.2, -3.0), "hair2", 0.7)
	ln(h(-3.4, -0.6), h(-2.9, 1.4), "band", 1.3)
	eye()
	dln(h(2.1, 1.7), h(2.9, 1.6), "band", 0.7)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	ln(from, from.lerp(to, 0.8), "arm2" if rear else "arm", arm_w + 0.3)
	ln(from.lerp(to, 0.7), from.lerp(to, 0.84), "cuff", 2.7)
	var v := (to - from).normalized()
	var n := Vector2(v.y, -v.x)
	var q: Variant = dk("skin", 0.12) if rear else "skin"
	if p.get("point", false) and not rear:
		dot(to, 1.4, q)
		ln(to, to + v * 2.8, q, 1.1)
	else:
		ln(to - v * 0.6, to + v * 0.6 + n * 1.8, q, 1.8)  # a palm
