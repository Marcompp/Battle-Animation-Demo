extends "res://scripts/characters/character.gd"
## A low elf thief: dark purple skin, a shock of pale pink hair with goggles pushed up in it,
## a teal scarf, a vest of pockets, and a knife in each hand, the front one on a reel of wire
## at the wrist ("noknife" when it is out on the end of it; "sword2" aims the rear one).


func _init() -> void:
	arm_w = 2.0
	leg_w = 2.2
	waist = 2.2
	chest = 2.6
	arm2_rest = 140


func poses() -> Dictionary:
	return {
		"idle": {"lean": 6, "crouch": 2, "stance": 5, "arm": 46, "arm2": 110, "sword": -30, "sword2": 170},
		"ready": {"lean": 22, "crouch": 5, "stance": 9, "arm": 20, "arm2": 150, "sword": -24, "sword2": 200, "nod": -8},
		"run": {"lean": 42, "crouch": 5, "arm": 140, "arm2": 170, "sword": 170, "sword2": 185, "nod": -24},
		"run2": {"lean": 40, "crouch": 3, "arm": 135, "arm2": 175, "sword": 174, "sword2": 190, "nod": -24},
		"windup": {"lean": -4, "arm": -130, "arm2": 20, "sword": -110, "sword2": -20},
		"slash": {"lean": 32, "arm": 24, "arm2": 170, "sword": 40, "sword2": 200, "nod": -14},
		"lowwind": {"arm": 112, "arm2": 30, "sword": 140, "sword2": -10},
		"slash_up": {"lean": -2, "arm": -40, "arm2": 150, "sword": -56, "sword2": 170},
		"thrust": {"lean": 30, "arm": 2, "arm2": 170, "sword": 0, "sword2": 180, "nod": -16},
		"crit_ready": {"lean": 4, "crouch": 3, "stance": 8, "arm": -24, "arm2": 150, "sword": -64, "sword2": 200},
		"jump": {"lean": 10, "arm": -40, "arm2": 160, "sword": 20, "sword2": 190, "kick": 0.4, "kang": 60.0},
		"hurt": {"sword2": 120},
		"fallen": {"sword": 40, "sword2": 160},
	}


func behind() -> void:
	knife(back, Vector2.from_angle(deg_to_rad(float(p.get("sword2", 160.0)))))
	var s := sin(f.t * 4.0) * 0.7
	ribbon([b(-1.4, 8.2), b(-5.0, 8.0) + Vector2(-hf * 0.6, s), b(-8.6, 6.0) + Vector2(-hf * 1.2, -s), b(-11.0, 5.0) + Vector2(-hf * 1.6, s * 1.4)], "scarf", 2.2, 1.6)


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	super(k, ft, rear)
	ln(k.lerp(ft, 0.35), ft + Vector2(0, -1.4), dk("boots", 0.2 if rear else 0.0), leg_w + 0.5)
	dln(k.lerp(ft, 0.4) - Vector2(1.2, 0), k.lerp(ft, 0.4) + Vector2(1.4, 0), "belt", 0.8)
	if not rear:
		dln(hip.lerp(k, 0.55) - Vector2(1.2, 0), hip.lerp(k, 0.55) + Vector2(1.4, 0.2), "belt", 0.9)


func torso() -> void:
	trunk("tunic2")
	poly([b(-2.6, 7.8), b(-0.6, 8.4), b(0.6, 1.6), b(-2.3, 1.6)], "tunic")
	poly([b(1.8, 7.8), b(2.6, 7.0), b(2.2, 1.6), b(1.4, 1.6)], "tunic")
	ddot(b(-1.2, 4.2), 0.8, "belt")
	ln(b(-2.3, 0.8), b(2.3, 0.8), "belt", 1.5)
	dot(b(-2.0, -0.6), 1.5, "purse")
	ddot(b(1.0, 0.8), 0.8, "gold")
	ln(b(-1.9, 8.2), b(1.9, 8.4), "scarf", 2.4)


func face() -> void:
	skull()
	dln(h(1.7, -0.8), h(1.7, 0.7), "eye", 1.3)
	dln(h(1.9, 1.9), h(2.8, 1.5), dk("skin", 0.5), 0.6)
	ear("skin", 5.6, 2.8)
	# hair every which way
	poly([h(-3.0, 1.6), h(-4.6 - hf * 0.3, 1.2), h(-3.7, -0.4), h(-5.6 - hf * 0.4, -2.6), h(-3.4, -2.6), h(-3.6 - hf * 0.2, -5.6), h(-0.8, -4.1), h(0.8, -6.0), h(1.8, -3.8), h(4.2, -3.0), h(3.4, -1.0), h(1.8, -2.0), h(0.2, -1.6), h(-1.6, -1.2)], "hair")
	dln(h(-2.4, -2.6), h(0.4, -3.2), "hair_hi", 0.8)
	# goggles
	dln(h(-3.2, -2.4), h(2.9, -2.6), "belt", 1.0)
	dot(h(1.6, -3.0), 1.4, "gold")
	ddot(h(1.7, -3.0), 0.9, "lens")


## A slim knife with a ring at the end of the grip, held at u, pointing along d.
func knife(u: Vector2, d: Vector2) -> Vector2:
	var n := Vector2(d.y, -d.x)
	ln(u - d * 1.6, u + d * 1.2, "grip", 1.3)
	dot(u - d * 2.2, 0.9, "scarf")
	poly([u + d * 1.3 + n * 0.9, u + d * 6.4 + n * 0.9, u + d * 9.6, u + d * 5.6 - n * 0.9, u + d * 1.3 - n * 0.9], "blade")
	dln(u + d * 1.6 - n * 0.5, u + d * 8.8, "blade_hi", 0.6)
	return u + d * 9.6


func weapon() -> void:
	if p.get("noknife", false):
		f._tip = f._tp(hand)
	else:
		f._tip = f._tp(knife(hand, sw))


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var s := 0.15 if rear else 0.0
	ln(from, to, dk("skin", s), arm_w)
	ln(from.lerp(to, 0.55), from.lerp(to, 0.9), dk("belt", s), arm_w + 0.5)
	if not rear:
		dot(from.lerp(to, 0.66), 1.6, "gold")
		ddot(from.lerp(to, 0.66), 0.8, "lens")
	dot(to, 1.4, dk("skin", s))
