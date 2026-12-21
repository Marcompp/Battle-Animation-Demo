extends "res://scripts/characters/character.gd"
## A goblin rogue: ragged black hood, one ear through a hole in it, a nose like a carrot,
## a belt of stolen purses, and a jagged knife in each fist ("sword2" aims the rear one).


func _init() -> void:
	arm_w = 2.3
	leg_w = 2.4
	waist = 2.6
	chest = 2.8
	arm2_rest = 150


func poses() -> Dictionary:
	return {
		"idle": {"lean": 22, "crouch": 4, "stance": 6, "arm": 50, "arm2": 100, "sword": -20, "sword2": 60, "nod": -14},
		"ready": {"lean": 30, "crouch": 6, "stance": 9, "arm": 24, "arm2": 130, "sword": -14, "sword2": 20, "nod": -20},
		"run": {"lean": 48, "crouch": 6, "arm": 130, "arm2": 170, "sword": 165, "sword2": 185, "nod": -34},
		"run2": {"lean": 46, "crouch": 4, "arm": 125, "arm2": 175, "sword": 170, "sword2": 190, "nod": -34},
		"windup": {"lean": 6, "crouch": 5, "arm": -120, "arm2": -140, "sword": -100, "sword2": -110},
		"slash": {"lean": 36, "crouch": 6, "arm": 20, "arm2": 40, "sword": 30, "sword2": 60, "nod": -20},
		"lowwind": {"arm": 110, "arm2": 130, "sword": 130, "sword2": 150},
		"slash_up": {"lean": 0, "arm": -36, "arm2": 10, "sword": -50, "sword2": -20},
		"thrust": {"lean": 34, "arm": 0, "arm2": 160, "sword": 0, "sword2": 170, "nod": -20},
		"crit_ready": {"lean": 12, "crouch": 6, "stance": 9, "arm": -20, "arm2": -160, "sword": -60, "sword2": -110, "nod": -10},
		"jump": {"lean": 14, "arm": -34, "arm2": -146, "sword": 40, "sword2": 100, "kick": 0.5, "kang": 50.0},
		"plunge": {"arm": 40, "arm2": 60, "sword": 60, "sword2": 80},
		"hurt": {"sword2": 130},
		"fallen": {"sword": 40, "sword2": 160},
	}


func behind() -> void:
	knife(back, Vector2.from_angle(deg_to_rad(float(p.get("sword2", 160.0)))))
	# the tail of the hood
	var s := sin(f.t * 3.4) * 0.5
	ribbon([h(-2.6, -2.0), h(-5.6 - hf * 0.5, -0.8 + s), h(-7.8 - hf * 1.1, 1.8 - s)], "hood", 2.6, 1.0)


func foot(_k: Vector2, ft: Vector2, rear: bool) -> void:
	# big bare feet
	poly([ft + Vector2(-1.8, -1.8), ft + Vector2(1.2, -2.0), ft + Vector2(4.2, -0.8), ft + Vector2(4.4, 0.3), ft + Vector2(-2.0, 0.3)], dk("skin", 0.2) if rear else "skin")
	dln(ft + Vector2(3.0, -0.6), ft + Vector2(3.0, 0.2), dk("skin", 0.35), 0.5)


func torso() -> void:
	trunk("tunic")
	poly([b(-2.8, 1.0), b(2.8, 1.0), hip + Vector2(3.8, 3.6), hip + Vector2(2.0, 2.8), hip + Vector2(0.8, 4.6), hip + Vector2(-1.0, 3.0), hip + Vector2(-3.4 - hf * 0.4, 4.8)], "tunic")
	ln(b(-2.6, 7.6), b(2.6, 1.6), "belt", 1.3)
	ln(b(-2.8, 0.8), b(2.8, 0.8), "belt", 1.4)
	dot(b(2.6, -0.4), 1.5, "purse")
	dot(b(-1.0, -0.8), 1.4, "purse")
	ddot(b(2.4, -0.7), 0.5, "gold")


func face() -> void:
	ln(b(0.2, 8.0), head, "skin", 2.2)
	dot(h(0, 0), 3.7, "skin")
	poly([h(2.6, -0.8), h(7.4, 1.0), h(6.8, 1.9), h(2.4, 1.4)], "skin")  # the nose
	poly([h(0.0, 2.0), h(3.2, 1.8), h(3.4, 3.2), h(1.6, 4.2)], "skin")
	dln(h(1.0, 2.5), h(3.6, 2.1), "eye", 0.8)
	ddot(h(2.6, 2.7), 0.5, "blade_hi")  # one tooth
	# the hood, and the ear out of it
	poly([h(-3.2, 3.6), h(-4.2, 0.0), h(-3.6, -3.0), h(-0.8, -5.0), h(2.2, -4.2), h(3.6, -1.9), h(1.2, -2.2), h(-0.2, -0.4), h(-0.8, 3.6)], "hood")
	poly([h(-1.2, -1.6), h(-8.2, -4.4 + sin(f.t * 5.0) * 0.4), h(-1.8, 1.0)], "skin")
	dln(h(-2.0, -0.8), h(-6.0, -3.0), dk("skin", 0.3), 0.7)
	ddot(h(1.9, -0.7), 1.1, "glow")
	dln(h(2.1, -1.2), h(2.1, -0.2), "eye", 0.7)
	dln(h(0.8, -2.0), h(3.0, -1.4), "hood", 0.9)


## A notched knife held at u, pointing along d.
func knife(u: Vector2, d: Vector2) -> Vector2:
	var n := Vector2(d.y, -d.x)
	ln(u - d * 1.8, u + d * 1.0, "grip", 1.4)
	ln(u + d * 1.1 - n * 1.2, u + d * 1.1 + n * 1.2, "gold", 0.9)
	poly([u + d * 1.2 + n * 1.0, u + d * 6.6 + n * 1.0, u + d * 9.4 - n * 0.4, u + d * 5.8 - n * 1.2, u + d * 5.0 - n * 0.5, u + d * 4.0 - n * 1.2, u + d * 1.2 - n * 1.0], "blade")
	dln(u + d * 1.6 + n * 0.6, u + d * 6.6 + n * 0.6, "blade_hi", 0.6)
	return u + d * 9.4 - n * 0.4


func weapon() -> void:
	f._tip = f._tp(knife(hand, sw))


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var q: Variant = dk("skin", 0.15) if rear else "skin"
	ln(from, to, q, arm_w)
	ln(from.lerp(to, 0.5), from.lerp(to, 0.85), "belt", 2.3)
	dot(to, 1.6, q)
