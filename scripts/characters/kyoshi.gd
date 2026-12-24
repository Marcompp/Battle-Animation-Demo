extends "res://scripts/characters/character.gd"
## A Kyoshi warrior: face painted white, red round the eyes, a gold headdress over a short
## auburn bob, a green kimono under dark lamellar. An iron fan in each hand: "shut" folds
## the front one, "shut2" the rear one ("sword2" aims it); "noweapon" and "noweapon2" are
## empty hands.


func _init() -> void:
	arm_w = 2.4
	waist = 2.4
	chest = 3.1
	arm2_rest = 150


func poses() -> Dictionary:
	return {
		"idle": {"lean": 0, "crouch": 1, "stance": 5, "arm": 40, "arm2": 74, "sword": -30, "sword2": 100, "shut2": true},
		"ready": {"lean": 2, "crouch": 4, "stance": 10, "arm": 8, "arm2": -150, "sword": -24, "sword2": -70},
		"run": {"arm": 120, "sword": 170, "arm2": 150, "sword2": 175, "shut": true, "shut2": true},
		"run2": {"arm": 115, "sword": 175, "arm2": 155, "sword2": 180, "shut": true, "shut2": true},
		"windup": {"lean": -8, "arm": -128, "sword": -140, "arm2": 0, "sword2": -20},
		"slash": {"lean": 20, "arm": 20, "sword": 26, "arm2": -160, "sword2": -150},
		"lowwind": {"arm": 112, "sword": 130, "arm2": -10, "sword2": -30},
		"slash_up": {"arm": -36, "sword": -50, "arm2": 140, "sword2": 150},
		"thrust": {"arm": 0, "sword": 0, "shut": true, "arm2": -165, "sword2": -150},
		"crit_ready": {"lean": -2, "crouch": 3, "stance": 9, "arm": -22, "sword": -50, "arm2": -146, "sword2": -120},
		"jump": {"arm": -30, "sword": -40, "arm2": -150, "sword2": -140},
		"hurt": {"arm": 76, "sword": 60, "arm2": 150, "sword2": 120},
		"fallen": {"arm": 86, "sword": 20, "arm2": 160, "sword2": 170, "shut": true, "shut2": true},
	}


func behind() -> void:
	if not p.get("noweapon2", false):
		war_fan(back, Vector2.from_angle(deg_to_rad(float(p.get("sword2", 160.0)))), p.get("shut2", false))


func torso() -> void:
	skirt("tunic", 2.4)
	dln(hip + Vector2(0.6, 2.0), Vector2((ff.x + hip.x) * 0.5, -3.6), "tunic2", 0.8)
	trunk("tunic")
	poly([b(-3.2, 7.6), b(3.1, 7.4), b(2.7, 1.8), b(-2.7, 1.8)], "coat")
	for i in 3:
		dln(b(-2.8, 6.0 - i * 1.6), b(2.8, 5.9 - i * 1.6), "gold", 0.6)
	poly([b(-2.7, 1.0), b(-0.3, 1.0), hip + Vector2(-1.0, 4.6), hip + Vector2(-3.8 - hf * 0.4, 4.6)], "coat")
	poly([b(0.4, 1.0), b(2.7, 1.0), hip + Vector2(4.0, 4.4), hip + Vector2(1.2, 4.6)], "coat")
	ln(b(-2.7, 1.4), b(2.7, 1.4), "belt", 1.5)
	dln(b(0.0, 8.7), b(1.6, 7.0), "gold", 0.9)
	ln(b(-3.4, 8.0), b(-1.8, 8.8), "coat", 1.8)


func face() -> void:
	ln(b(0.2, 8.0), head, "skin", 2.0)
	dot(h(0, 0), 3.1, "paint")
	poly([h(-3.7, 3.2), h(-3.9, -1.2), h(-2.0, -3.8), h(1.6, -3.7), h(3.2, -2.0), h(2.6, -1.3), h(0.4, -1.7), h(-0.8, -0.2), h(-1.0, 3.4)], "hair")
	# the red round the eyes
	dpoly([h(0.6, -1.4), h(3.2, -1.6), h(3.0, 0.1), h(1.0, 0.3)], "band")
	eye()
	dln(h(2.2, 1.7), h(2.8, 1.7), "band", 1.0)
	# the headdress: a fan of gold over the brow
	poly([h(-1.4, -3.2), h(-2.2, -6.0), h(0.2, -5.4), h(1.4, -7.2), h(2.4, -5.0), h(4.4, -5.4), h(3.4, -2.4)], "gold")
	ddot(h(1.6, -3.7), 0.8, "band")
	ln(h(-3.6, -1.4), h(3.3, -2.2), "tunic2", 0.9)


## An iron fan held at u, open along d or folded shut.
func war_fan(u: Vector2, d: Vector2, shut: bool) -> Vector2:
	if shut:
		ln(u - d * 1.6, u + d * 7.4, "gold", 1.7)
		dln(u + d * 1.0, u + d * 7.4, "blade", 0.7)
		return u + d * 7.4
	var pts: Array = [u + d * 0.8]
	var leaf: Array = [u + d * 1.4]
	for i in 9:
		pts.append(u + d.rotated((i / 8.0 - 0.5) * 2.3) * 8.4)
		leaf.append(u + d.rotated((i / 8.0 - 0.5) * 2.1) * 6.4)
	poly(pts, "gold")
	dpoly(leaf, "leaf")
	for i in 5:
		dln(u, u + d.rotated((i / 4.0 - 0.5) * 2.1) * 8.0, "gold", 0.6)
	return u + d * 8.4


func weapon() -> void:
	if p.get("noweapon", false):
		f._tip = f._tp(hand)
		return
	f._tip = f._tp(war_fan(hand, sw, p.get("shut", false)))


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var v := (to - from).normalized()
	var n := Vector2(v.y, -v.x)
	poly([from + n * 1.4, from.lerp(to, 0.66) + n * 1.5, from.lerp(to, 0.6) - n * 2.6, from - n * 1.4], "arm2" if rear else "arm")
	ln(from.lerp(to, 0.55), to, "coat", 2.1)
	dot(to, 1.4, dk("skin", 0.12) if rear else "skin")
	if not rear:
		ln(from + n * 1.2 - v * 0.6, from + v * 2.2 + n * 0.8, "coat", 2.0)
