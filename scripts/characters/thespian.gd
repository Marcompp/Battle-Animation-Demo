extends "res://scripts/characters/character.gd"
## A thespian of the old playhouse: a plum doublet slashed with gold, a great white ruff, paned
## trunk hose over pale stockings, a half cape off one shoulder and a cap with a long plume. A
## stage rapier in one hand and a skull in the other, held out to be spoken to.
## Pose keys: "noskull" (true: it is out of his hand), "chin" (0 to 1, head thrown back).


func _init() -> void:
	arm_w = 2.4
	leg_w = 2.2
	waist = 2.5
	chest = 3.1
	arm2_rest = -20


func poses() -> Dictionary:
	return {
		"idle": {"lean": -3, "crouch": 0, "stance": 5, "arm": 74, "sword": 52, "arm2": 14, "nod": -4},
		"ready": {"lean": 2, "crouch": 3, "stance": 10, "arm": 8, "sword": -12, "arm2": -150},
		"run": {"lean": 22, "arm": 40, "sword": 4, "arm2": 170},
		"run2": {"lean": 20, "arm": 46, "sword": 8, "arm2": 160},
		"thrust_wind": {"lean": -10, "crouch": 3, "stance": 9, "arm": 164, "sword": -4, "arm2": -20},
		"thrust": {"lean": 24, "crouch": 5, "stance": 16, "arm": 0, "sword": 0, "arm2": -158, "ext": 0.8},
		"windup": {"lean": -8, "arm": -124, "sword": -150, "arm2": 24},
		"slash": {"lean": 20, "arm": 26, "sword": 34, "arm2": -160},
		"lowwind": {"arm": 112, "sword": 146, "arm2": 150},
		"slash_up": {"lean": -2, "arm": -44, "sword": -58, "arm2": 150},
		"crit_ready": {"lean": -8, "crouch": 0, "stance": 6, "arm": -74, "sword": -84, "arm2": 16, "nod": -10},
		"flick": {"arm": 20, "sword": -30, "arm2": 170},
		"jump": {"lean": 6, "arm": 10, "sword": -8, "arm2": -140},
		"dodge": {"lean": -26, "arm": 60, "sword": 30, "arm2": -110},
		"hurt": {"arm": 80, "sword": 60, "arm2": -120},
		"fallen": {"arm": 90, "sword": 150, "arm2": -150, "noskull": true},
	}


func behind() -> void:
	# the half cape, off the rear shoulder
	var s := sin(f.t * 2.3) * 0.6
	poly([b(0.6, 8.6), b(-2.8, 8.4), b(-5.4 - hf * 0.9, 1.4 + s), b(-5.0 - hf * 1.1, -4.4 - s), b(-2.2 - hf * 0.5, -5.0), b(-0.6, 1.0)], "coat")
	dln(b(-2.4, 7.0), b(-3.6 - hf * 0.8, -4.0), "gold", 0.7)
	# the plume
	ribbon([h(-1.0, -4.0), h(-4.0 - hf * 0.3, -6.4 + s * 0.6), h(-7.6 - hf * 0.7, -5.6 + s), h(-9.4 - hf * 1.0, -2.6 + s)], "plume", 2.8, 1.2)


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var s := 0.18 if rear else 0.0
	ln(hip.lerp(k, 0.6), k, dk("pants", s), leg_w + 0.3)
	ln(k, ft + Vector2(0, -1), dk("pants", s), leg_w)
	dln(k + Vector2(-1.3, 1.0), k + Vector2(1.4, 1.0), dk("gold", s), 0.9)  # garter
	# paned trunk hose, puffed out
	var m := hip.lerp(k, 0.38)
	dot(m, 3.0, dk("tunic2", s))
	var u := (k - hip).normalized()
	for i in 3:
		var n := u.orthogonal() * (i - 1) * 1.7
		dln(m + n - u * 2.0, m + n + u * 2.1, dk("gold", s), 0.7)
	shoe(k, ft, rear, "boots")
	if not rear:
		ddot(ft + Vector2(0.8, -1.8), 0.9, "plume")


func torso() -> void:
	trunk("tunic")
	poly([b(-waist, 1.4), b(waist, 1.4), b(waist + 0.6, -1.6), b(1.6, -2.6), b(-waist - 0.4, -1.6)], "tunic")  # peascod point
	for i in 3:
		dln(b(-1.6 + i * 1.7, 7.0), b(-1.2 + i * 1.5, 2.0), "gold", 0.8)
	dln(b(-2.4, 1.2), b(2.5, 1.0), "belt", 0.9)


func face() -> void:
	ln(b(0.2, 8.0), head, "skin", 2.0)
	# the ruff: a wide pleated wheel under the chin
	for i in 7:
		dot(b(-4.2 + i * 1.45, 9.5 + (0.5 if i % 2 == 0 else -0.2)), 1.3, "ruff")
	for i in 6:
		dln(b(-3.4 + i * 1.4, 8.8), b(-3.4 + i * 1.4, 10.2), "ruff2", 0.4)
	dot(h(0, -0.4), 3.0, "skin")
	poly([h(-3.1, 1.6), h(-3.4, -1.8), h(-0.8, -2.0), h(-1.4, 0.0), h(-1.8, 1.8)], "hair")
	dln(h(1.7, -1.0), h(1.7, 0.2), "eye", 0.9)
	dln(h(0.9, -2.0), h(2.6, -1.8), "hair", 0.6)
	# moustache and a pointed beard
	dln(h(1.4, 1.0), h(3.2, 0.7), "hair", 0.8)
	poly([h(0.9, 1.9), h(2.6, 1.7), h(2.4, 4.0)], "hair")
	# the soft cap
	poly([h(-3.6, -1.6), h(-4.6, -3.6), h(-1.6, -5.4), h(2.0, -4.8), h(3.6, -2.4)], "coat")
	ln(h(-3.7, -1.7), h(3.7, -2.3), "gold", 0.9)
	ddot(h(-0.8, -3.2), 0.9, "gem")


## A long stage rapier: a swept gilt hilt and a very bright blade.
func weapon() -> void:
	var n := Vector2(sw.y, -sw.x)
	ln(hand - sw * 2.4, hand + sw * 1.0, "grip", 1.2)
	dot(hand - sw * 2.9, 1.1, "gold")
	ln(hand + sw * 1.2 - n * 2.8, hand + sw * 1.2 + n * 2.8, "gold", 1.0)
	ln(hand + sw * 1.2 - n * 2.4, hand - sw * 1.8 - n * 1.6, "gold", 0.8)
	f._tip = f._tp(blade(hand + sw * 1.4, sw, 17.0, 1.2))


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var s := 0.18 if rear else 0.0
	ln(from, to, dk("tunic", s), arm_w)
	dot(from.lerp(to, 0.18), 2.3, dk("tunic2", s))  # a puffed shoulder
	dln(from.lerp(to, 0.05), from.lerp(to, 0.36), dk("gold", s), 0.7)
	ln(from.lerp(to, 0.8), from.lerp(to, 0.94), "ruff", 2.6)
	dot(to, 1.4, dk("skin", s))
	if rear and not p.get("noskull", false):
		skull_prop(to + Vector2(0.4, -2.4))


## Poor Yorick, looking the way the thespian faces.
func skull_prop(at: Vector2) -> void:
	dot(at, 2.3, "bone")
	poly([at + Vector2(-0.4, 1.0), at + Vector2(2.2, 0.8), at + Vector2(1.9, 3.0), at + Vector2(-0.2, 3.0)], "bone")
	ddot(at + Vector2(1.0, 0.0), 0.8, "eye")
	ddot(at + Vector2(2.1, 1.0), 0.35, "eye")
	dln(at + Vector2(0.2, 2.2), at + Vector2(2.0, 2.2), "eye", 0.4)
