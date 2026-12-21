extends "res://scripts/characters/character.gd"
## A fire elf: long bright red hair, a dancer's gold and crimson, bare arms and middle
## written over in red tattoos, a round brass shield and a broad curved sword.
## "bash" holds the shield in front; "noshield" has thrown it; "lit" (0 to 1) is how
## much the blade and the tattoos are burning.


func _init() -> void:
	arm_w = 2.2
	leg_w = 2.4
	waist = 2.1
	chest = 3.0
	arm2_rest = 10


func poses() -> Dictionary:
	return {
		"idle": {"lean": -2, "crouch": 1, "stance": 4, "arm": 60, "sword": -40, "arm2": 40},
		"ready": {"lean": 6, "crouch": 4, "stance": 9, "arm": -150, "sword": -40, "arm2": 6},
		"run": {"arm": 140, "sword": 170, "arm2": 0},
		"run2": {"arm": 136, "sword": 174, "arm2": 2},
		"windup": {"arm": -124, "sword": -140, "arm2": 10},
		"slash": {"lean": 24, "arm": 26, "sword": 36, "arm2": 150},
		"lowwind": {"arm": 116, "sword": 140, "arm2": 0},
		"slash_up": {"arm": -44, "sword": -66, "arm2": 140},
		"thrust": {"arm": 4, "sword": 6, "arm2": 150},
		"crit_ready": {"lean": -6, "crouch": 2, "stance": 7, "arm": -60, "sword": -120, "arm2": 10},
		"jump": {"arm": -90, "sword": -120, "arm2": 30},
		"dodge": {"arm": 110, "sword": 20, "arm2": 0},
		"hurt": {"arm": 70, "sword": 10, "arm2": 140},
		"fallen": {"arm": 76, "sword": 10, "arm2": 150},
	}


func shield() -> void:
	if p.get("noshield", false):
		return
	var m := back + Vector2(1.4, 0.2)
	dot(m, 5.6, "gold")
	ddot(m, 4.6, "brass")
	ddot(m, 3.4, "gold")
	for i in 6:
		var d := Vector2.from_angle(i * TAU / 6.0 + 0.3)
		dln(m + d * 1.4, m + d * 3.0, "tunic", 0.9)
	ddot(m, 1.2, "blade_hi")


func behind() -> void:
	var s := sin(f.t * 3.2) * 0.7
	poly([h(-1.0, -4.0), h(-4.6, -3.0), h(-7.0 - hf * 0.6, 1.4 + s), h(-8.4 - hf * 1.2, 7.0 - s), h(-9.8 - hf * 1.7, 11.0 + s), h(-6.0 - hf * 1.0, 9.6), h(-4.4 - hf * 0.6, 11.4 - s), h(-3.0, 5.0), h(-0.6, 1.0)], "hair")
	dln(h(-3.6, -1.6), h(-7.4 - hf * 1.0, 6.6), "hair2", 0.9)
	if not p.get("bash", false):
		shield()


func front() -> void:
	if p.get("bash", false):
		shield()


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	# sheer trousers, full at the knee and caught at the ankle
	var s := 0.18 if rear else 0.0
	ln(hip, k, dk("sheer", s), leg_w + 0.8)
	var m := k.lerp(ft, 0.45)
	dot(m, 2.3, dk("sheer", s))
	ln(k, m, dk("sheer", s), 3.8)
	ln(m, ft + Vector2(0, -1.6), dk("skin", s), 1.9)
	ln(ft + Vector2(-1.2, -2.2), ft + Vector2(1.2, -2.2), dk("gold", s), 0.9)
	foot(k, ft, rear)


func torso() -> void:
	trunk("skin")
	mark(b(-1.6, 4.4), b(0.4, 3.0))
	mark(b(0.4, 3.0), b(-0.6, 1.6))
	mark(b(1.0, 4.4), b(1.8, 2.6))
	poly([b(-3.0, 7.0), b(-1.4, 8.2), b(1.4, 8.2), b(3.3, 6.6), b(2.4, 4.8), b(-2.4, 5.0)], "tunic")
	dln(b(-2.4, 5.1), b(2.6, 5.0), "gold", 0.8)
	# the belt of coins and the sash, swinging
	var s := sin(f.t * 2.6) * 0.7
	poly([b(-2.5, 1.0), b(2.6, 1.0), hip + Vector2(3.6, 2.8), hip + Vector2(1.6 + s, 8.4), hip + Vector2(-0.8 - hf * 0.4, 7.4), hip + Vector2(-3.4 - hf * 0.3, 3.0)], "tunic")
	ln(b(-2.6, 0.6), b(2.7, 0.4), "gold", 1.2)
	for i in 4:
		ddot(hip + Vector2(-2.2 + i * 1.6, 1.8 + s * 0.3), 0.7, "gold")


## A line of tattoo from u to v, glowing with "lit".
func mark(u: Vector2, v: Vector2) -> void:
	var q: Color = f.pal["mark"]
	dln(u, v, q.lerp(f.pal["glow"], float(p.get("lit", 0.0))), 0.8)


func face() -> void:
	skull()
	eye()
	mark(h(1.0, 1.2), h(2.8, 2.2))
	poly([h(-3.2, 2.4), h(-4.0, -1.2), h(-2.2, -4.2), h(1.4, -4.2), h(3.5, -2.2), h(1.6, -2.4), h(-0.4, -1.2), h(-0.8, 2.6)], "hair")
	dln(h(-2.4, -2.8), h(1.0, -3.4), "hair2", 0.8)
	ear("skin", 5.8, 3.2)
	dln(h(-3.0, -2.0), h(3.2, -2.5), "gold", 0.8)
	ddot(h(2.9, -2.4), 0.8, "glow")
	ddot(h(-1.0, 1.6), 0.8, "gold")


func weapon() -> void:
	var n := Vector2(sw.y, -sw.x)
	var lit := float(p.get("lit", 0.0))
	ln(hand - sw * 2.0, hand + sw * 1.2, "grip", 1.4)
	dot(hand - sw * 2.4, 1.1, "gold")
	ln(hand + sw * 1.4 - n * 1.8, hand + sw * 1.4 + n * 1.8, "gold", 1.1)
	var u := hand + sw * 1.8
	if lit > 0.0:
		for i in 5:
			var m := u + sw * (3.0 + i * 3.0) + n * (1.0 + sin(f.t * 21.0 + i * 2.0))
			ddot(m, lit * (2.8 - i * 0.2), Color(1.0, 0.45, 0.1, 0.75))
			ddot(m - n * 0.4, lit * 1.5, Color(1.0, 0.85, 0.35, 0.9))
	# broad towards the end, and curved
	poly([u + n * 0.9, u + sw * 6.0 + n * 1.0, u + sw * 11.0 + n * 2.2, u + sw * 15.6 + n * 4.6, u + sw * 13.6 + n * 0.4, u + sw * 10.4 - n * 1.8, u + sw * 5.0 - n * 1.4, u - n * 0.9], "blade")
	dln(u + sw * 5.0 - n * 1.0, u + sw * 10.4 - n * 1.3, "blade_hi", 0.7)
	dln(u + sw * 10.4 - n * 1.3, u + sw * 15.0 + n * 3.8, "blade_hi", 0.7)
	f._tip = f._tp(u + sw * 15.6 + n * 4.6)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var s := 0.15 if rear else 0.0
	ln(from, to, dk("skin", s), arm_w)
	if not rear:
		var v := (to - from).normalized()
		var n := Vector2(v.y, -v.x)
		mark(from.lerp(to, 0.2) + n, from.lerp(to, 0.4) - n)
		mark(from.lerp(to, 0.4) - n, from.lerp(to, 0.6) + n)
	ln(from.lerp(to, 0.74), from.lerp(to, 0.86), dk("gold", s), arm_w + 0.5)
	dot(to, 1.5, dk("skin", s))
