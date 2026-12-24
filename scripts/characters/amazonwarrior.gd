extends "res://scripts/characters/character.gd"
## An Amazon, on foot: a red-brown plait to the waist, a gold diadem, a leather cuirass over
## a short white tunic, tall boots, a crescent shield, and a double axe that cuts coming and
## going. "noshield" is while the shield is away.


func _init() -> void:
	arm_w = 2.4
	leg_w = 2.6
	waist = 2.2
	chest = 3.1
	arm2_rest = 20


func poses() -> Dictionary:
	return {
		"idle": {"lean": 0, "crouch": 0, "stance": 6, "arm": 58, "sword": 40, "arm2": 40},
		"ready": {"lean": 10, "crouch": 4, "stance": 10, "arm": -150, "sword": -100, "arm2": 0},
		"run": {"arm2": 20},
		"run2": {"arm2": 26},
		"windup": {"arm": -124, "sword": -136, "arm2": 4},
		"slash": {"arm": 28, "sword": 30, "arm2": 140},
		"lowwind": {"arm": 114, "sword": 150, "arm2": 6},
		"slash_up": {"arm": -36, "sword": -58, "arm2": 140},
		"crit_ready": {"lean": -2, "crouch": 0, "stance": 6, "arm": -40, "sword": -80, "arm2": 30},
		"jump": {"arm": -110, "sword": -130, "arm2": 10},
		"dodge": {"arm": 100, "sword": 60, "arm2": 0},
		"hurt": {"arm": 60, "sword": 20, "arm2": 140},
		"fallen": {"arm": 76, "sword": 4, "arm2": 150},
	}


func behind() -> void:
	# the plait
	var s := sin(f.t * 2.6) * 0.6
	var r := h(-3.0, 0.2)
	ribbon([r, r + Vector2(-1.8 - hf * 0.7, 3.4), r + Vector2(-2.0 - hf * 1.3 + s, 7.2 - hf * 0.5), r + Vector2(-1.4 - hf * 1.8 + s * 1.6, 10.6 - hf * 0.9)], "hair", 2.2, 1.5)
	dot(r + Vector2(-1.4 - hf * 1.8 + s * 1.6, 11.0 - hf * 0.9), 1.1, "gold")
	if p.get("noshield", false):
		return
	# the shield: a disc with a bite out of the top
	var m := back + Vector2(1.0, 0.4)
	var pts: Array = []
	for i in 13:
		var a := deg_to_rad(-48.0 + i * 23.0)
		pts.append(m + Vector2(cos(a) * 5.0, sin(a) * 6.4))
	for i in 5:
		var a := deg_to_rad(200.0 - i * 55.0)
		pts.append(m + Vector2(cos(a) * 2.5, -5.4 + sin(a) * 3.0))
	poly(pts, "shield")
	for i in 11:
		var a := deg_to_rad(-30.0 + i * 22.0)
		var a2 := deg_to_rad(-30.0 + (i + 1) * 22.0)
		if i < 10:
			dln(m + Vector2(cos(a) * 4.5, sin(a) * 5.8), m + Vector2(cos(a2) * 4.5, sin(a2) * 5.8), "gold", 0.8)
	ddot(m + Vector2(0.4, 1.4), 1.5, "gold")


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var q: Variant = dk("skin", 0.18) if rear else "skin"
	ln(hip, k, q, leg_w + 0.3)
	ln(k, ft + Vector2(0, -1), q, leg_w - 0.4)
	ln(k.lerp(ft, 0.2), ft + Vector2(0, -1), dk("boots", 0.2) if rear else "boots", leg_w)
	foot(k, ft, rear)
	if not rear:
		dln(k.lerp(ft, 0.2) + Vector2(-1.4, 0), k.lerp(ft, 0.2) + Vector2(1.4, 0), "gold", 0.8)


func torso() -> void:
	trunk("tunic")
	poly([b(-2.8, 7.2), b(-0.6, 8.0), b(2.4, 7.0), b(3.4, 5.4), b(2.2, 0.8), b(-2.2, 0.8)], "leather")
	dln(b(-0.2, 5.0), b(3.0, 4.8), "leather2", 0.8)
	dln(b(-0.4, 7.4), b(-0.2, 1.4), "gold", 0.7)
	var fl := hf * 0.5
	poly([b(-2.3, 1.0), b(2.3, 1.0), hip + Vector2(4.2, 4.8), hip + Vector2(-3.8 - fl, 5.0)], "tunic")
	for i in 3:
		dln(b(-1.4 + i * 1.5, 0.4), hip + Vector2(-2.4 + i * 2.4 - fl * 0.5, 4.4), "tunic2", 0.7)
	ln(b(-2.4, 0.9), b(2.4, 0.9), "gold", 1.3)


func face() -> void:
	skull()
	poly([h(-3.2, 1.6), h(-3.7, -1.0), h(-2.4, -3.5), h(0.6, -4.0), h(3.0, -2.6), h(2.4, -1.7), h(0.0, -1.5), h(-1.2, 1.8)], "hair")
	ln(h(-3.3, -1.7), h(3.0, -2.2), "gold", 0.9)
	poly([h(1.4, -2.2), h(3.1, -2.4), h(2.6, -4.4)], "gold")
	eye()
	dln(h(1.8, 2.0), h(2.7, 1.9), "lips", 0.7)
	ddot(h(-1.2, 1.8), 0.7, "gold")


func weapon() -> void:
	if p.get("noweapon", false):
		return
	var n := Vector2(sw.y, -sw.x)
	var u := hand + sw * 11.0
	ln(hand - sw * 4.0, u + sw * 2.6, "grip", 1.4)
	for s: float in [-1.0, 1.0]:
		var e := n * s
		poly([u - sw * 1.0 + e * 0.4, u - sw * 3.6 + e * 4.4, u + e * 5.6, u + sw * 3.6 + e * 4.4, u + sw * 1.0 + e * 0.4], "blade")
		dln(u - sw * 3.4 + e * 4.4, u + e * 5.4, "blade_hi", 0.8)
		dln(u + e * 5.4, u + sw * 3.4 + e * 4.4, "blade_hi", 0.8)
	ddot(u, 1.2, "gold")
	f._tip = f._tp(u + sw * 2.0)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var q: Variant = dk("skin", 0.15) if rear else "skin"
	ln(from, to, q, arm_w)
	ln(from.lerp(to, 0.55), from.lerp(to, 0.88), dk("leather", 0.2) if rear else "leather", 2.4)
	dot(to, 1.5, q)
