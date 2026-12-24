extends "res://scripts/characters/character.gd"
## A Templar: a flat-topped great helm, mail to the fingertips, a white surcoat and mantle
## and a white shield, a red cross on each of them, and a plain good sword.


func _init() -> void:
	arm_w = 2.8
	leg_w = 2.7
	waist = 3.0
	chest = 3.7
	arm2_rest = 34


func poses() -> Dictionary:
	return {
		"idle": {"lean": 0, "crouch": 0, "stance": 5, "arm": 66, "sword": 62, "arm2": 26},
		"ready": {"lean": 6, "crouch": 3, "stance": 9, "arm": -150, "sword": -70, "arm2": 4},
		"run": {"arm2": 10},
		"run2": {"arm2": 10},
		"windup": {"arm": -118, "sword": -132, "arm2": 6},
		"slash": {"arm": 26, "sword": 32, "arm2": 130},
		"lowwind": {"arm": 112, "sword": 142, "arm2": 6},
		"slash_up": {"arm": -42, "sword": -60, "arm2": 130},
		"thrust_wind": {"arm": 168, "sword": 0, "arm2": 4},
		"thrust": {"arm": 4, "sword": 0, "arm2": 130},
		"crit_ready": {"lean": -2, "crouch": 0, "stance": 5, "arm": -38, "sword": -88, "arm2": 40},
		"jump": {"arm": -100, "sword": -120, "arm2": 20},
		"dodge": {"arm": 100, "sword": 60, "arm2": 0},
		"hurt": {"arm": 60, "sword": 20, "arm2": 140},
		"fallen": {"arm": 76, "sword": 4, "arm2": 150},
	}


func behind() -> void:
	# the mantle
	var s := sin(f.t * 2.2) * 0.5
	poly([b(-1.6, 8.8), b(1.0, 8.8), hip + Vector2(-2.0 - hf * 0.6, 4.0), hip + Vector2(-4.0 - hf * 1.2 + s, 8.6 - hf * 0.5), hip + Vector2(-7.4 - hf * 1.6 + s, 7.4 - hf * 0.6), b(-4.4, 5.0)], "white2")
	# the shield: flat across the top, coming to a point
	var m := back + Vector2(0.8, 0.6)
	var v := fwd.lerp(Vector2.RIGHT, 0.5).normalized()
	var u := Vector2(v.y, -v.x)
	poly([m - v * 4.6 + u * 5.4, m + v * 4.6 + u * 5.4, m + v * 4.5 + u * 0.4, m + v * 2.6 - u * 4.2, m - u * 7.4, m - v * 2.6 - u * 4.2, m - v * 4.5 + u * 0.4], "white")
	dln(m + u * 5.0, m - u * 6.0, "cross", 1.9)
	dln(m - v * 4.0 + u * 1.8, m + v * 4.2 + u * 1.8, "cross", 1.9)


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var q: Variant = dk("mail", 0.25) if rear else "mail"
	ln(hip, k, q, leg_w + 0.2)
	ln(k, ft + Vector2(0, -1), q, leg_w - 0.2)
	foot(k, ft, rear)
	dln(k + Vector2(-1, 1.4), k + Vector2(1.2, 1.4), "mail2", 0.6)


func torso() -> void:
	trunk("white")
	var x1 := lerpf(hip.x, fk.x, 0.8) + 2.4
	var x0 := lerpf(hip.x, bk.x, 0.9) - 2.6 - hf * 0.5
	poly([b(-3.0, 1.2), b(3.0, 1.2), Vector2(x1, hip.y + 7.4), Vector2((x0 + x1) * 0.5 + 0.6, hip.y + 6.4), Vector2(x0, hip.y + 7.6)], "white")
	dln(b(0.4, 0.4), Vector2((x0 + x1) * 0.5 + 0.6, hip.y + 6.2), "white2", 0.9)
	dln(b(-2.6, 7.2), b(-2.2, 1.4), "white2", 1.0)
	dln(b(1.0, 7.6), b(0.9, 2.4), "cross", 1.7)
	dln(b(-1.4, 5.8), b(3.4, 5.6), "cross", 1.7)
	ln(b(-3.1, 1.0), b(3.0, 1.0), "belt", 1.3)
	ddot(b(1.8, 1.0), 0.8, "gold")


func face() -> void:
	ln(b(0.2, 8.0), head, "mail", 3.6)
	poly([h(-3.5, -4.4), h(3.2, -4.6), h(3.9, -0.4), h(3.2, 3.6), h(0.0, 4.2), h(-3.4, 3.4), h(-3.8, -0.6)], "steel")
	dln(h(-3.0, -4.0), h(-3.2, 2.8), "steel2", 1.3)
	dln(h(-3.2, -4.3), h(3.0, -4.5), "steel2", 0.7)
	# the sight, and the gold cross it is the arms of
	dln(h(1.9, -3.8), h(2.1, 3.4), "gold", 0.9)
	dln(h(-1.4, -1.0), h(3.8, -0.9), "gold", 1.9)
	dln(h(-0.4, -1.0), h(3.7, -0.9), "eye", 0.9)
	for i in 2:
		ddot(h(0.2, 1.4 + i * 1.3), 0.4, "eye")


func weapon() -> void:
	if p.get("noweapon", false):
		return
	var n := Vector2(sw.y, -sw.x)
	ln(hand - sw * 2.6, hand + sw * 1.0, "grip", 1.4)
	dot(hand - sw * 3.2, 1.2, "gold")
	ln(hand + sw * 1.4 - n * 3.0, hand + sw * 1.4 + n * 3.0, "gold", 1.3)
	f._tip = f._tp(blade(hand + sw * 1.8, sw, 16.0, 2.3))
	dln(hand + sw * 3.0, hand + sw * 13.0, "steel2", 0.6)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var q: Variant = dk("mail", 0.25) if rear else "mail"
	ln(from, to, q, arm_w)
	dln(from.lerp(to, 0.4) + Vector2(-0.8, -0.8), from.lerp(to, 0.4) + Vector2(0.8, 0.8), "mail2", 0.6)
	dln(from.lerp(to, 0.7) + Vector2(-0.8, -0.8), from.lerp(to, 0.7) + Vector2(0.8, 0.8), "mail2", 0.6)
	dot(to, 1.8, q)
