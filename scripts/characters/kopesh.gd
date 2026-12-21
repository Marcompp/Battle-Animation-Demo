extends "res://scripts/characters/character.gd"
## A khopesh warrior of the Nile: a black wig bound with a blue band, a broad collar of
## gold and lapis, a white linen kilt, a hide shield with a rounded top, and the bronze
## sickle-sword.


func _init() -> void:
	arm_w = 2.7
	leg_w = 2.8
	waist = 2.6
	chest = 3.6
	arm2_rest = 40


func poses() -> Dictionary:
	return {
		"idle": {"lean": 0, "crouch": 0, "stance": 5, "arm": 62, "arm2": 30, "sword": -46},
		"ready": {"lean": 8, "crouch": 3, "stance": 9, "arm": -160, "arm2": 6, "sword": -96},
		"run": {"arm2": 20},
		"run2": {"arm2": 20},
		"windup": {"lean": -8, "arm": -120, "sword": -128, "arm2": 10},
		"slash": {"arm": 26, "sword": 30, "arm2": 130},
		"lowwind": {"arm": 112, "sword": 140, "arm2": 10},
		"slash_up": {"arm": -42, "sword": -62, "arm2": 130},
		"crit_ready": {"lean": -2, "crouch": 0, "stance": 7, "arm": -46, "sword": -74, "arm2": 30},
		"jump": {"arm": -44, "sword": -80, "arm2": 150},
		"dodge": {"arm": 90, "sword": 60, "arm2": 10},
		"hurt": {"arm": 60, "sword": 20, "arm2": 140},
		"fallen": {"arm": 76, "sword": 4, "arm2": 150},
	}


func behind() -> void:
	# the shield, on the far arm
	var m := back + Vector2(0.6, -0.6)
	var v := fwd.lerp(Vector2.RIGHT, 0.5).normalized()
	var u := Vector2(v.y, -v.x)
	var pts: Array = [m - v * 3.6 - u * 6.0, m + v * 3.6 - u * 6.0]
	for i in 7:
		var a := i / 6.0 * PI
		pts.append(m + v * cos(a) * 3.8 + u * (2.4 + sin(a) * 4.2))
	poly(pts, "hide")
	ddot(m + v * 1.4 + u * 3.0, 1.7, "hide2")
	ddot(m - v * 1.6 - u * 1.6, 1.9, "hide2")
	dln(m - v * 3.4 - u * 5.6, m + v * 3.4 - u * 5.6, "gold", 0.9)
	ddot(m + u * 0.8, 1.2, "gold")


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var q: Variant = dk("skin", 0.18) if rear else "skin"
	ln(hip, k, q, leg_w + 0.2)
	ln(k, ft + Vector2(0, -1), q, leg_w - 0.3)
	foot(k, ft, rear)
	dln(ft + Vector2(-0.8, -2.2), ft + Vector2(1.2, -2.2), "boots", 0.8)


func torso() -> void:
	trunk("skin")
	dln(b(0.8, 3.8), b(1.0, 1.6), dk("skin", 0.2), 0.7)
	dln(b(0.0, 5.0), b(2.6, 4.8), dk("skin", 0.2), 0.7)
	poly([b(-2.8, 1.0), b(2.8, 1.0), hip + Vector2(4.4, 5.6), hip + Vector2(-3.6 - hf * 0.4, 5.4)], "tunic")
	poly([b(1.2, 1.0), b(2.8, 1.0), hip + Vector2(4.6, 6.8), hip + Vector2(2.0, 6.2)], "tunic2")
	dln(b(1.8, 0.6), hip + Vector2(3.2, 6.0), "gold", 0.8)
	ln(b(-2.8, 0.9), b(2.8, 0.9), "gold", 1.5)
	# the collar
	poly([b(-3.4, 8.8), b(3.4, 8.6), b(3.2, 6.4), b(0.6, 5.2), b(-2.8, 6.4)], "gold")
	dln(b(-2.8, 7.4), b(0.4, 6.4), "lapis", 0.9)
	dln(b(0.4, 6.4), b(3.0, 7.2), "lapis", 0.9)


func face() -> void:
	skull()
	# the wig, cut straight across at the jaw
	poly([h(-3.9, 3.6), h(-4.1, -1.2), h(-2.2, -4.1), h(1.6, -4.1), h(3.4, -2.2), h(3.2, -1.4), h(0.2, -1.4), h(-0.2, 3.6)], "hair")
	for i in 3:
		dln(h(-3.3 + i * 1.2, 0.0), h(-3.3 + i * 1.2, 3.2), "hair2", 0.5)
	ln(h(-4.0, -1.6), h(3.5, -2.1), "band", 1.2)
	ddot(h(3.0, -2.3), 0.9, "gold")
	eye()
	dln(h(1.7, 0.1), h(0.4, 0.5), "eye", 0.6)  # kohl


func weapon() -> void:
	var e := Vector2(-sw.y, sw.x)  # the edge side
	ln(hand - sw * 3.0, hand + sw * 1.0, "grip", 1.5)
	dot(hand - sw * 3.2, 1.0, "gold")
	var u := hand + sw * 1.0
	var pts: Array[Vector2] = [u, u + sw * 4.6, u + sw * 6.8 + e * 1.8, u + sw * 9.4 + e * 2.8, u + sw * 12.0 + e * 2.2, u + sw * 14.2 + e * 0.2]
	for i in 5:
		ln(pts[i], pts[i + 1], "blade", [1.5, 1.9, 2.5, 2.4, 1.6][i])
	for i in range(1, 5):
		dln(pts[i] + e * 0.8, pts[i + 1] + e * 0.7, "blade_hi", 0.6)
	f._tip = f._tp(pts[4])


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var q: Variant = dk("skin", 0.15) if rear else "skin"
	ln(from, to, q, arm_w)
	ln(from.lerp(to, 0.3), from.lerp(to, 0.42), "gold", 2.9)
	ln(from.lerp(to, 0.68), from.lerp(to, 0.86), "gold", 2.7)
	dot(to, 1.6, q)
