extends "res://scripts/characters/character.gd"
## A guard of the Pharaoh's own: a black and gold jackal's mask with tall ears over a
## striped headcloth, a gold collar, scales of gold over the chest, a white kilt, a tall
## shield with an eye on it and a long-bladed spear.


func _init() -> void:
	arm_w = 2.6
	leg_w = 2.7
	waist = 2.6
	chest = 3.6
	arm2_rest = 26


func poses() -> Dictionary:
	return {
		"idle": {"lean": 0, "crouch": 0, "stance": 4, "arm": 24, "sword": -74, "arm2": 40},
		"ready": {"lean": 8, "crouch": 3, "stance": 9, "arm": 150, "sword": -6, "arm2": 4},
		"run": {"arm": 136, "sword": -8, "arm2": 10},
		"run2": {"arm": 130, "sword": -6, "arm2": 12},
		"windup": {"arm": -110, "sword": -140, "arm2": 10},
		"slash": {"arm": 28, "sword": 22, "arm2": 130},
		"lowwind": {"arm": 112, "sword": 160, "arm2": 8},
		"slash_up": {"arm": -34, "sword": -54, "arm2": 130},
		"thrust_wind": {"arm": 160, "sword": -2, "arm2": 4},
		"thrust": {"arm": 4, "sword": -2, "arm2": 130},
		"crit_ready": {"lean": -2, "crouch": 0, "stance": 5, "arm": -6, "sword": -66, "arm2": 40},
		"jump": {"arm": -80, "sword": -110, "arm2": 20},
		"dodge": {"arm": 100, "sword": -30, "arm2": 0},
		"hurt": {"arm": 70, "sword": -30, "arm2": 140},
		"fallen": {"arm": 70, "sword": -4, "arm2": 150},
	}


func behind() -> void:
	var m := back + Vector2(0.8, 0.4)
	var v := fwd.lerp(Vector2.RIGHT, 0.6).normalized()
	var u := Vector2(v.y, -v.x)
	var pts: Array = [m - v * 3.6 - u * 7.0, m + v * 3.6 - u * 7.0]
	for i in 7:
		var a := i / 6.0 * PI
		pts.append(m + v * cos(a) * 3.6 + u * (3.4 + sin(a) * 4.0))
	poly(pts, "shield")
	dln(m - v * 3.3 - u * 6.6, m + v * 3.3 - u * 6.6, "gold", 1.0)
	dln(m - v * 3.2 - u * 6.0, m - v * 3.2 + u * 3.4, "gold", 0.7)
	dln(m + v * 3.2 - u * 6.0, m + v * 3.2 + u * 3.4, "gold", 0.7)
	# the eye
	dln(m - v * 2.0 + u * 2.6, m + v * 2.6 + u * 2.4, "gold", 0.9)
	ddot(m + v * 0.5 + u * 1.4, 1.1, "gold")
	dln(m + v * 0.2 + u * 0.6, m - v * 1.6 - u * 2.0, "gold", 0.8)
	dln(m + v * 1.2 + u * 0.4, m + v * 1.2 - u * 2.0, "gold", 0.8)


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var q: Variant = dk("skin", 0.2) if rear else "skin"
	ln(hip, k, q, leg_w + 0.2)
	ln(k, ft + Vector2(0, -1), q, leg_w - 0.4)
	ln(k.lerp(ft, 0.2), k.lerp(ft, 0.75), dk("gold", 0.25) if rear else "gold", leg_w - 0.3)
	foot(k, ft, rear)


func torso() -> void:
	trunk("scale")
	for j in 3:
		for i in 4:
			ddot(b(-2.3 + i * 1.6 + (j % 2) * 0.7, 5.4 - j * 1.6), 0.7, "gold")
	poly([b(-2.8, 1.0), b(2.8, 1.0), hip + Vector2(4.6, 6.0), hip + Vector2(-3.8 - hf * 0.4, 6.0)], "linen")
	poly([b(0.2, 1.0), b(2.2, 1.0), hip + Vector2(3.4, 7.2), hip + Vector2(1.0, 7.2)], "lapis")
	dln(b(1.2, 0.6), hip + Vector2(2.2, 6.8), "gold", 0.8)
	ln(b(-2.8, 0.9), b(2.8, 0.9), "gold", 1.5)
	poly([b(-3.8, 8.7), b(3.7, 8.6), b(3.4, 6.6), b(0.6, 5.6), b(-3.0, 6.6)], "gold")
	dln(b(-3.0, 7.5), b(0.5, 6.7), "lapis", 0.9)
	dln(b(0.5, 6.7), b(3.2, 7.3), "lapis", 0.9)


func face() -> void:
	ln(b(0.2, 8.0), head, "fur", 2.6)
	# the headcloth, hanging behind
	poly([h(1.0, -3.6), h(-2.6, -3.8), h(-4.4, -0.4), h(-5.2 - hf * 0.3, 5.0), h(-1.2, 5.4), h(-0.4, 0.6)], "lapis")
	for i in 3:
		dln(h(-4.0 - i * 0.3, -0.6 + i * 1.9), h(-0.8 - i * 0.1, 0.2 + i * 1.8), "gold", 0.8)
	# the ears
	poly([h(-2.6, -2.6), h(-2.9, -9.2), h(-0.4, -3.4)], "fur")
	poly([h(-0.6, -3.0), h(-0.2, -9.6), h(1.8, -2.8)], "fur")
	dln(h(0.1, -7.4), h(0.5, -3.6), "gold", 0.8)
	# the skull and the long muzzle
	poly([h(-1.8, -2.8), h(1.8, -3.2), h(3.4, -1.4), h(7.4, 0.2), h(7.6, 1.6), h(3.2, 2.4), h(-0.6, 2.8), h(-2.0, 0.6)], "fur")
	dln(h(3.0, 1.2), h(7.0, 1.2), "gold", 0.6)
	ddot(h(7.3, 0.5), 0.6, "gold")
	dln(h(0.2, -0.6), h(3.0, -0.8), "gold", 1.3)
	ddot(h(1.9, -0.7), 0.7, "glow")
	dln(h(-2.4, -3.2), h(1.6, -3.4), "gold", 0.9)


func weapon() -> void:
	if p.get("noweapon", false):
		return
	var n := Vector2(sw.y, -sw.x)
	var u := hand + sw * 12.0
	ln(hand - sw * 12.0, u, "grip", 1.4)
	ln(u - sw * 1.6, u, "gold", 2.2)
	poly([u + n * 0.7, u + sw * 2.4 + n * 1.9, u + sw * 9.6, u + sw * 2.4 - n * 1.9, u - n * 0.7], "blade")
	dln(u + sw * 0.6, u + sw * 8.6, "blade_hi", 0.6)
	f._tip = f._tp(u + sw * 9.0)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var q: Variant = dk("skin", 0.2) if rear else "skin"
	ln(from, to, q, arm_w)
	ln(from.lerp(to, 0.28), from.lerp(to, 0.42), "gold", 2.8)
	ln(from.lerp(to, 0.66), from.lerp(to, 0.86), "gold", 2.7)
	dot(to, 1.6, q)
