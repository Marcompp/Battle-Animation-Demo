extends "res://scripts/characters/character.gd"
## A dominatrix: a high black ponytail, a black eye mask, red lips, a black leather corset
## laced in red, long gloves, thigh boots on high heels, and a long black bullwhip.


func _init() -> void:
	arm_w = 2.0
	leg_w = 2.3
	waist = 2.0
	chest = 2.8
	arm2_rest = 110


func poses() -> Dictionary:
	return {
		"idle": {"lean": -3, "crouch": 0, "stance": 3, "arm": 70, "sword": 70, "arm2": 110},
		"ready": {"lean": 0, "crouch": 1, "stance": 6, "arm": 40, "sword": 40, "arm2": 120},
		"crit_ready": {"lean": -6, "crouch": 0, "stance": 3, "arm": -70, "sword": -80, "arm2": 110},
		"run": {"lean": 16, "arm": 70, "sword": 70, "arm2": 130, "hair": 4},
		"run2": {"lean": 15, "arm": 76, "sword": 76, "arm2": 120, "hair": 5},
		"dodge": {"lean": -20, "arm": 50, "sword": 60, "arm2": 150, "hair": 4},
		"hurt": {"lean": -18, "arm": 70, "sword": 90, "arm2": 150},
		"fallen": {"arm": 90, "sword": 150, "arm2": 160},
	}


func behind() -> void:
	var s := sin(f.t * 3.0) * 0.6
	var t0 := h(-1.6, -3.6)
	ribbon([t0, t0 + Vector2(-3.0 - hf * 0.5, 1.0), t0 + Vector2(-4.6 - hf, 5.0 + s), t0 + Vector2(-5.0 - hf * 1.4, 9.0 + s)], "hair", 2.0, 0.8)


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var q: Variant = dk("boots", 0.2) if rear else "boots"
	ln(hip, k, dk("skin", 0.15) if rear else "skin", leg_w + 0.2)
	ln(hip.lerp(k, 0.7), k, q, leg_w + 0.3)
	ln(k, ft + Vector2(0.4, -1.4), q, leg_w)
	# a pointed toe and a stiletto heel
	poly([ft + Vector2(-0.8, -2.0), ft + Vector2(1.2, -1.6), ft + Vector2(3.4, 0.2), ft + Vector2(0.4, 0.2)], q)
	ln(ft + Vector2(-0.8, -1.8), ft + Vector2(-1.0, 0.3), q, 0.7)


func torso() -> void:
	trunk("tunic")
	poly([b(-chest, 7.4), b(chest, 7.2), b(chest - 0.2, 8.4), b(-chest + 0.6, 8.6)], "skin")
	for i in 4:
		dln(b(0.6, 1.4 + i * 1.5), b(2.2, 2.0 + i * 1.5), "lace", 0.5)
	dln(b(-chest + 0.2, 7.4), b(chest - 0.2, 7.2), "lace", 0.6)
	poly([b(-waist - 0.2, 0.8), b(waist + 0.2, 0.8), b(waist + 0.6, -1.6), b(-waist - 0.6, -1.6)], "tunic")


func face() -> void:
	skull()
	poly([h(-3.4, 1.4), h(-3.5, -1.6), h(-1.6, -3.6), h(1.2, -3.8), h(3.2, -2.4), h(2.4, -1.8), h(0.0, -2.6), h(-1.6, -0.6), h(-1.8, 1.6)], "hair")
	poly([h(-0.2, -1.2), h(3.4, -1.6), h(3.4, 0.0), h(2.0, 0.4), h(-0.2, 0.2)], "mask")
	dln(h(1.7, -0.6), h(1.7, 0.2), "eye", 0.9)
	dln(h(2.0, 1.8), h(2.9, 1.7), "lip", 1.0)


func weapon() -> void:
	f._whip(hand, sw, p, col, mono, int(p.get("echo", 0)))


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	ln(from, from.lerp(to, 0.4), dk("skin", 0.15) if rear else "skin", arm_w)
	ln(from.lerp(to, 0.4), to, "arm2" if rear else "arm", arm_w)
	dot(to, 1.4, "arm2" if rear else "arm")
