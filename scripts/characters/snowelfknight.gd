extends "res://scripts/characters/character.gd"
## A snow elf knight: pale steel from head to foot, two long points on the helm for his ears,
## a plume of ice-blue hair, a cloak of white fur, and a two-handed sword with a blade of
## ice that does not melt. "big" (1 and up) is how far the ice on it has grown.


func _init() -> void:
	arm_w = 3.0
	leg_w = 3.2
	waist = 3.2
	chest = 4.2


func poses() -> Dictionary:
	return {
		"idle": {"lean": 0, "crouch": 1, "stance": 6, "arm": 40, "sword": -70},
		"ready": {"lean": 8, "crouch": 4, "stance": 10, "arm": 50, "sword": -40},
		"run": {"arm": 110, "sword": -150},
		"run2": {"arm": 106, "sword": -148},
		"windup": {"arm": -110, "sword": -140},
		"slash": {"arm": 34, "sword": 28},
		"lowwind": {"arm": 112, "sword": 158},
		"slash_up": {"arm": -36, "sword": -58},
		"thrust": {"arm": 8, "sword": 0},
		"crit_ready": {"lean": -2, "crouch": 1, "stance": 7, "arm": 4, "sword": -88},
		"jump": {"arm": -100, "sword": -130},
		"plunge": {"arm": 40, "sword": 60},
		"dodge": {"arm": 60, "sword": -60},
		"hurt": {"arm": 76, "sword": -20},
		"fallen": {"arm": 60, "sword": 2},
	}


func _skeleton() -> void:
	super()
	both_hands(-4.6, -2.9)


func behind() -> void:
	var s := sin(f.t * 2.2) * 0.6
	var w := hf * 0.9
	poly([b(0.4, 8.8), b(-4.0, 8.0), b(-6.6, 1.0) + Vector2(-w * 0.6, 0), Vector2(hip.x - 8.2 - w * 1.4, -3.4 + s), Vector2(hip.x - 5.4 - w, -1.8), Vector2(hip.x - 3.0 - w * 0.6, -3.0), hip + Vector2(-0.6, 2.0)], "cloak")
	dln(b(-3.8, 6.0), Vector2(hip.x - 6.4 - w * 1.2, -4.0), "cloak2", 0.9)


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var s := 0.18 if rear else 0.0
	ln(hip, k, dk("plate2", s), leg_w + 0.6)
	ln(k, ft + Vector2(0, -1), dk("plate", s), leg_w)
	poly([k + Vector2(-1.8, 0.8), k + Vector2(-0.6, -2.0), k + Vector2(2.6, -1.4), k + Vector2(1.8, 1.4)], dk("plate", s))
	dln(k.lerp(ft, 0.2) + Vector2(0.9, 0), ft + Vector2(0.9, -2.0), dk("blade_hi", s), 0.6)
	foot(k, ft, rear)


func torso() -> void:
	trunk("plate")
	dpoly([b(-3.8, 6.8), b(-1.0, 8.4), b(-1.4, 1.2), b(-3.0, 1.2)], "plate2")
	dln(b(0.8, 7.8), b(1.4, 2.0), "plate2", 0.7)
	dln(b(2.6, 7.0), b(2.6, 3.0), "blade_hi", 0.8)
	# the tassets, and a strip of blue between them
	poly([b(-3.3, 1.4), b(3.3, 1.4), hip + Vector2(4.8, 4.6), hip + Vector2(1.8, 5.2), hip + Vector2(-1.6, 5.0), hip + Vector2(-4.6, 4.8)], "plate2")
	dpoly([b(0.0, 1.0), b(1.8, 1.0), hip + Vector2(2.4, 5.0), hip + Vector2(0.4, 5.2)], "tunic")
	ln(b(-3.2, 1.2), b(3.2, 1.2), "gold", 1.2)


func face() -> void:
	# the plume
	var s := sin(f.t * 2.4) * 0.6
	ribbon([h(-1.4, -4.8), h(-4.8 - hf * 0.4, -6.0 + s), h(-7.8 - hf * 1.0, -2.8 - s), h(-9.0 - hf * 1.4, 2.6 + s)], "hair", 2.8, 1.4)
	ln(b(0.2, 8.0), head, "plate2", 2.6)
	poly([h(-3.5, 0.6), h(-3.4, -2.6), h(-1.6, -4.8), h(1.2, -4.8), h(3.4, -2.8), h(4.2, 0.4), h(3.0, 3.2), h(0.6, 3.8), h(-2.6, 3.0)], "plate")
	dpoly([h(-3.2, 0.6), h(-0.6, 1.0), h(0.0, 3.4), h(-2.4, 2.8)], "plate2")
	# the slit, and what is behind it
	dln(h(0.6, -0.7), h(4.0, -0.4), "eye", 1.5)
	ddot(h(2.4, -0.5), 0.7, "glow")
	dln(h(2.6, 0.8), h(2.4, 3.0), "plate2", 0.7)
	dln(h(-1.0, -4.4), h(3.2, -2.8), "blade_hi", 0.7)
	poly([h(-0.4, -1.6), h(-7.0, -5.4), h(-1.2, 1.4)], "plate")
	dln(h(-1.2, -0.6), h(-5.6, -4.2), "gold", 0.7)


func weapon() -> void:
	var n := Vector2(sw.y, -sw.x)
	var g := float(p.get("big", 1.0))
	ln(hand - sw * 5.6, hand + sw * 1.2, "grip", 1.5)
	dot(hand - sw * 6.0, 1.3, "gold")
	ln(hand + sw * 1.6 - n * 3.4, hand + sw * 1.6 + n * 3.4, "gold", 1.6)
	var u := hand + sw * 2.0
	var l := 17.0 * (1.0 + (g - 1.0) * 0.55)
	var w := 1.9 * g
	# a long crystal: not one edge of it quite straight
	poly([u + n * w * 0.7, u + sw * l * 0.3 + n * w * 1.1, u + sw * l * 0.45 + n * w * 0.8, u + sw * l * 0.8 + n * w, u + sw * l, u + sw * l * 0.86 - n * w * 0.9, u + sw * l * 0.55 - n * w * 0.8, u + sw * l * 0.35 - n * w * 1.1, u - n * w * 0.7], "blade")
	dpoly([u + n * w * 0.1, u + sw * l * 0.4 + n * w * 0.5, u + sw * l * 0.94, u + sw * l * 0.4 - n * w * 0.1], "blade2")
	dln(u + sw * 1.0 - n * w * 0.5, u + sw * l * 0.86 - n * w * 0.6, "blade_hi", 0.8)
	f._tip = f._tp(u + sw * l)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var s := 0.18 if rear else 0.0
	ln(from, to, dk("plate2", s), arm_w)
	ln(from.lerp(to, 0.45), from.lerp(to, 0.9), dk("plate", s), arm_w + 0.4)
	dot(to, 1.8, dk("plate", s))
	if not rear:
		dot(from, 3.0, "plate")
		dln(from + Vector2(-1.8, 1.0), from + Vector2(2.0, 0.8), "gold", 0.8)
	dot(from + Vector2(-1.4, -1.6), 1.6, dk("cloak", s))
	dot(from + Vector2(0.6, -2.0), 1.5, dk("cloak", s))
