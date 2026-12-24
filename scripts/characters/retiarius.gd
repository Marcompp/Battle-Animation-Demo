extends "res://scripts/characters/character.gd"
## A retiarius, the gladiator with the net: curly hair and a blue headband, no helmet, a
## bronze guard standing up off his shoulder, a sea-blue loincloth, a trident, and a weighted
## net over his other arm. "nonet" is after he has thrown it.


func _init() -> void:
	arm_w = 2.6
	leg_w = 2.7
	waist = 2.5
	chest = 3.6
	arm2_rest = 70


func poses() -> Dictionary:
	return {
		"idle": {"lean": 2, "crouch": 1, "stance": 6, "arm": 26, "sword": -80, "arm2": 76},
		"ready": {"lean": 12, "crouch": 4, "stance": 10, "arm": 140, "sword": -10, "arm2": 26},
		"run": {"arm": 130, "sword": -12, "arm2": 60},
		"run2": {"arm": 126, "sword": -10, "arm2": 66},
		"windup": {"arm": -110, "sword": -140, "arm2": 40},
		"slash": {"arm": 28, "sword": 22, "arm2": 140},
		"lowwind": {"arm": 114, "sword": 160, "arm2": 40},
		"slash_up": {"arm": -34, "sword": -54, "arm2": 130},
		"thrust_wind": {"arm": 150, "sword": -2, "arm2": 10},
		"thrust": {"arm": 6, "sword": -2, "arm2": 140},
		"crit_ready": {"lean": 0, "crouch": 1, "stance": 6, "arm": -30, "sword": -80, "arm2": 60},
		"jump": {"arm": -80, "sword": -110, "arm2": 40},
		"dodge": {"arm": 90, "sword": -40, "arm2": 30},
		"hurt": {"arm": 70, "sword": -30, "arm2": 130},
		"fallen": {"arm": 70, "sword": -4, "arm2": 140},
	}


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var q: Variant = dk("skin", 0.18) if rear else "skin"
	ln(hip, k, q, leg_w + 0.4)
	ln(k, ft + Vector2(0, -1), q, leg_w - 0.4)
	ln(k.lerp(ft, 0.45), k.lerp(ft, 0.85), dk("wrap", 0.2) if rear else "wrap", leg_w - 0.2)
	foot(k, ft, rear)


func torso() -> void:
	trunk("skin")
	dln(b(0.0, 5.0), b(3.0, 4.8), dk("skin", 0.22), 0.7)
	dln(b(0.8, 3.8), b(0.8, 1.8), dk("skin", 0.22), 0.7)
	var fl := hf * 0.4
	poly([b(-2.5, 1.2), b(2.6, 1.2), hip + Vector2(3.8, 4.0), hip + Vector2(1.2, 6.4), hip + Vector2(-1.2 - fl, 4.6), hip + Vector2(-3.6 - fl, 4.8)], "cloth")
	dln(hip + Vector2(3.4, 3.8), hip + Vector2(1.2, 5.8), "gold", 0.6)
	ln(b(-2.7, 1.2), b(2.7, 1.2), "belt", 2.0)
	ddot(b(1.4, 1.2), 0.9, "gold")
	dln(b(-3.0, 7.6), b(3.0, 5.4), "belt", 0.9)


func face() -> void:
	skull()
	for v: Vector2 in [Vector2(-2.8, 1.0), Vector2(-3.4, -0.8), Vector2(-2.7, -2.7), Vector2(-0.9, -3.7), Vector2(1.1, -3.5), Vector2(2.5, -2.5)]:
		dot(h(v.x, v.y), 1.5, "hair")
	ln(h(-3.6, -1.2), h(3.0, -1.9), "cloth", 1.1)
	ribbon([h(-3.6, -1.2), h(-5.4 - hf * 0.7, 0.2 + sin(f.t * 3.0) * 0.4), h(-6.8 - hf * 1.2, 1.4 + sin(f.t * 3.0 + 1.0) * 0.6)], "cloth", 1.0, 0.8)
	eye()
	dln(h(1.6, 2.0), h(2.8, 1.8), dk("skin", 0.4), 0.6)


func weapon() -> void:
	if p.get("noweapon", false):
		return
	var n := Vector2(sw.y, -sw.x)
	var u := hand + sw * 13.0
	ln(hand - sw * 11.0, u, "grip", 1.4)
	ln(u - n * 3.2, u + n * 3.2, "blade", 1.4)
	for s: float in [-1.0, 0.0, 1.0]:
		var q := u + n * 3.2 * s
		var tip := q + sw * (6.6 if s == 0.0 else 5.0)
		ln(q, tip, "blade", 1.2)
		dln(q, tip, "blade_hi", 0.5)
	f._tip = f._tp(u + sw * 6.5)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var q: Variant = dk("skin", 0.15) if rear else "skin"
	ln(from, to, q, arm_w)
	dot(to, 1.6, q)
	if not rear:
		ln(from.lerp(to, 0.45), from.lerp(to, 0.9), "wrap", 2.5)
		return
	# the shoulder guard, a bronze plate standing up beside his neck
	poly([from + Vector2(-3.4, 1.6), from + Vector2(-3.8, -4.4), from + Vector2(-0.6, -5.0), from + Vector2(1.6, 1.0)], "gold")
	dln(from + Vector2(-3.0, -3.6), from + Vector2(-2.6, 1.0), "blade_hi", 0.6)
	if not p.get("nonet", false):
		net(to)


## The net, bunched in the hand and hanging from it.
func net(u: Vector2) -> void:
	var s := sin(f.t * 2.4) * 0.6 - hf * 0.5
	poly([u + Vector2(-1.4, -0.8), u + Vector2(1.4, -0.8), u + Vector2(3.0 + s * 0.6, 4.4), u + Vector2(2.4 + s, 8.4), u + Vector2(-2.4 + s, 8.8), u + Vector2(-3.0 + s * 0.6, 4.4)], "net2")
	for i in 3:
		dln(u + Vector2(-1.0 + i, -0.4), u + Vector2(-2.2 + i * 2.2 + s, 8.2), "net", 0.6)
		dln(u + Vector2(-2.4 + s * 0.5, 2.0 + i * 2.4), u + Vector2(2.4 + s * 0.5, 2.6 + i * 2.2), "net", 0.6)
	for x: float in [-2.3, 0.0, 2.3]:
		dot(u + Vector2(x + s, 8.8), 0.9, "lead")
