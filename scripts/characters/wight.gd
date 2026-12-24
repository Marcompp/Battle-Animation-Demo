extends "res://scripts/characters/character.gd"
## A wight: not a dead man come back but someone new, who woke up in a corpse and dressed it.
## Tall and thin, blue-white skin, long white hair under a crushed top hat, a ragged black
## suit with a wine-red waistcoat, all of it found, and a straight razor held like a violin bow.
##
## Pose keys: "nohat" (the hat is off), "hat_hand" (it is in the rear hand).


func _init() -> void:
	K = 1.08
	arm_w = 2.1
	leg_w = 2.2
	waist = 2.2
	chest = 3.0
	arm_len = 6.6
	arm2_rest = 118


func poses() -> Dictionary:
	return {
		"idle": {"lean": 2, "crouch": 0, "stance": 3, "arm": 58, "sword": -40, "arm2": 122},
		"ready": {"lean": 8, "crouch": 2, "stance": 7, "arm": 14, "sword": -50, "arm2": 150},
		"run": {"lean": 16, "arm": 60, "sword": -10, "arm2": 140, "hair": 4},
		"run2": {"lean": 15, "arm": 66, "sword": -6, "arm2": 130, "hair": 5},
		"windup": {"lean": -8, "arm": -120, "sword": -150, "arm2": 40},
		"slash": {"lean": 24, "arm": 30, "sword": 50, "arm2": 170, "ext": 0.6},
		"lowwind": {"lean": 16, "arm": 116, "sword": 150, "arm2": 40},
		"slash_up": {"lean": -4, "arm": -44, "sword": -70, "arm2": 150, "ext": 0.6},
		"thrust": {"lean": 20, "arm": 4, "sword": 0, "arm2": 170, "ext": 1.0},
		"flick": {"lean": 2, "arm": 40, "sword": -30, "arm2": 122},
		"crit_ready": {"lean": -2, "crouch": 0, "stance": 3, "arm": -46, "sword": -90, "arm2": -128},
		"jump": {"arm": -70, "sword": -100, "arm2": -130},
		"dodge": {"lean": -20, "arm": 50, "sword": -40, "arm2": -110},
		"hurt": {"lean": -18, "arm": 74, "sword": 20, "arm2": 150},
		"fallen": {"arm": 84, "sword": 30, "arm2": 160},
	}


func behind() -> void:
	var s := sin(f.t * 2.2) * 0.5
	# long white hair down the back, and the tail of the coat in rags
	poly([h(-0.8, -2.0), h(-3.6, -1.0), h(-4.4 - hf * 0.5, 3.0), h(-5.0 - hf * 1.0, 7.4 + s), h(-3.4 - hf * 0.7, 6.4), h(-2.8 - hf * 0.6, 8.2 + s), h(-0.8, 3.4)], "hair")
	poly([b(-waist + 0.4, 2.0), b(-waist - 1.2 - hf * 0.3, -1.6), b(-waist - 2.8 - hf * 0.8, -7.0 + s), b(-waist - 1.2 - hf * 0.5, -5.4), b(-waist - 0.6 - hf * 0.5, -8.0 - s), b(-waist + 1.0, -4.4), b(0.4, 0.0)], dk("coat", 0.2))


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	super(k, ft, rear)
	# trousers too short: a bare shin, and a patch
	var u := k.lerp(ft + Vector2(0, -1), 0.72)
	dln(u, ft + Vector2(0, -1.6), dk("skin", 0.2 if rear else 0.0), 1.5)
	if not rear:
		ddot(k + Vector2(0.3, 1.0), 0.9, "patch")


func torso() -> void:
	trunk("coat")
	# the waistcoat, a dirty shirt front, a loose tie
	poly([b(0.0, 8.4), b(chest - 0.3, 7.4), b(waist - 0.1, 0.4), b(0.4, 0.0)], "vest")
	poly([b(0.4, 8.8), b(2.6, 8.4), b(1.6, 5.2)], "shirt")
	poly([b(1.2, 8.2), b(2.0, 8.0), b(2.2, 4.4 + sin(f.t * 2.0) * 0.2), b(1.4, 3.6)], "band")
	for i in 2:
		ddot(b(1.0, 3.0 - i * 1.4), 0.4, "gold")
	# the lapel, and a tear with the ribs behind it
	dln(b(-0.2, 8.6), b(0.6, 3.4), dk("coat", -0.3), 0.8)
	dln(b(-2.4, 4.6), b(-1.0, 4.2), "skin", 0.6)
	dln(b(-2.4, 3.4), b(-1.2, 3.1), "skin", 0.6)


func face() -> void:
	skull()
	# gaunt: a hollow cheek, a long smile, a sunken eye with a cold light in it
	poly([h(0.2, 1.8), h(3.0, 1.4), h(2.6, 3.8), h(1.0, 4.0)], "skin")
	dpoly([h(-0.4, 0.6), h(1.2, 1.0), h(0.6, 2.8)], dk("skin", 0.25))
	dln(h(1.0, 2.5), h(3.0, 1.9), dk("skin", 0.65), 0.6)
	ddot(h(1.9, -0.4), 1.1, dk("skin", 0.6))
	ddot(h(2.0, -0.4), 0.6, "eye")
	poly([h(-3.2, 2.6), h(-3.4, -1.6), h(-1.4, -3.2), h(1.6, -3.2), h(0.2, -1.4), h(-0.8, 0.4), h(-1.2, 3.6)], "hair")
	if p.get("nohat", false) or p.get("hat_hand", false):
		poly([h(-2.8, -2.0), h(-1.4, -3.9), h(1.4, -3.8), h(3.0, -2.2), h(1.0, -2.4)], "hair")
	else:
		tophat(h(0.0, -2.4), Vector2(0, -1).rotated(nod - 0.12))


## The hat: a stovepipe with a dent in it and a wine-red band, its brim centred on c, crown along u.
func tophat(c0: Vector2, u: Vector2) -> void:
	var r := Vector2(-u.y, u.x)
	poly([c0 - r * 2.8, c0 - r * 3.2 + u * 4.0, c0 - r * 2.7 + u * 7.6, c0 + r * 0.4 + u * 6.8, c0 + r * 3.0 + u * 8.0, c0 + r * 3.0 + u * 4.0, c0 + r * 2.7], "hat")
	ln(c0 - r * 4.8 + u * 0.5, c0 + r * 4.8 + u * 0.1, "hat", 1.3)
	dln(c0 - r * 2.8 + u * 1.5, c0 + r * 2.7 + u * 1.4, "band", 1.2)
	dln(c0 + r * 1.6 + u * 2.6, c0 + r * 1.7 + u * 6.6, dk("hat", -0.25), 0.7)


## The razor: a bone handle folded back past the knuckles, a square-ended blade.
func weapon() -> void:
	var n := Vector2(sw.y, -sw.x)
	ln(hand + sw * 0.6, hand - sw * 2.0 + n * 4.2, "bone", 1.2)
	ln(hand, hand + sw * 2.4, "steel", 0.9)
	var u := hand + sw * 2.2
	poly([u + n * 0.5, u + sw * 6.4 + n * 0.5, u + sw * 6.6 - n * 1.1, u + sw * 0.4 - n * 1.1], "blade")
	dln(u + sw * 0.5 - n * 0.9, u + sw * 6.4 - n * 0.9, "blade_hi", 0.6)
	f._tip = tp(u + sw * 6.6 - n * 1.0)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var q: Variant = dk("coat", 0.2) if rear else dk("coat", -0.08)
	ln(from, from.lerp(to, 0.72), q, arm_w)
	ln(from.lerp(to, 0.72), from.lerp(to, 0.82), dk("shirt", 0.2 if rear else 0.0), arm_w - 0.4)
	ln(from.lerp(to, 0.8), to, dk("skin", 0.15) if rear else "skin", 1.2)
	dot(to, 1.4, dk("skin", 0.15) if rear else "skin")
	if rear:
		var d := (to - from).normalized()
		if p.get("hat_hand", false):
			tophat(to + d * 1.2, d)
		else:
			for i in 3:
				ln(to, to + d.rotated(-0.5 + i * 0.5) * 2.4, dk("skin", 0.15), 0.6)
