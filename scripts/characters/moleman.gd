extends "res://scripts/characters/character.gd"
## A moleman: the size of a dwarf, in a miner's helmet with a lamp (like Durgan the miner's),
## braces over a work shirt, and a mole's velvet-black head with a long pink snout and eyes
## like pinpricks. His arms are huge and furry, ending in broad pink digging paws with long
## claws, which are what he fights with.


func _init() -> void:
	arm_w = 3.4
	leg_w = 2.8
	waist = 3.2
	chest = 3.8
	arm_len = 6.4


func poses() -> Dictionary:
	return {
		"idle": {"lean": 10, "crouch": 3, "stance": 7, "arm": 70, "arm2": 110, "sword": 0},
		"ready": {"lean": 18, "crouch": 4, "stance": 9, "arm": 30, "arm2": 60, "sword": 0},
		"run": {"lean": 34, "crouch": 3, "arm": 110, "arm2": 70, "sword": 0},
		"run2": {"lean": 32, "crouch": 1, "arm": 70, "arm2": 110, "sword": 0},
		"windup": {"lean": -8, "crouch": 2, "stance": 8, "arm": -120, "arm2": -150, "sword": 0},
		"slash": {"lean": 30, "crouch": 5, "stance": 11, "arm": 50, "arm2": 80, "sword": 0},
		"lowwind": {"lean": 26, "crouch": 6, "stance": 10, "arm": 120, "arm2": 140, "sword": 0},
		"slash_up": {"lean": -6, "crouch": 1, "stance": 8, "arm": -60, "arm2": -40, "sword": 0},
		"thrust_wind": {"lean": -4, "crouch": 3, "stance": 9, "arm": 160, "arm2": 170, "sword": 0},
		"thrust": {"lean": 28, "crouch": 4, "stance": 13, "arm": 5, "arm2": 20, "sword": 0, "ext": 1.0},
		"crit_ready": {"lean": 4, "crouch": 3, "stance": 8, "arm": -70, "arm2": -110, "sword": 0},
		"crouch_low": {"lean": 40, "crouch": 7, "stance": 9, "arm": 80, "arm2": 100, "sword": 0},
		"jump": {"lean": -6, "crouch": 0, "stance": 3, "arm": -80, "arm2": -110, "sword": 0},
		"hurt": {"arm2": 120},
	}


func torso() -> void:
	trunk("tunic")
	# braces over the shirt, and work trousers up to the belly
	poly([b(-waist, 2.4), b(waist, 2.4), b(waist, -1.0), b(-waist, -1.0)], "pants")
	ln(b(-1.4, 2.2), b(-1.8, 8.4), "brace", 0.9)
	ln(b(1.4, 2.2), b(1.2, 8.4), "brace", 0.9)
	ddot(b(-1.4, 2.4), 0.5, "gold")
	ddot(b(1.4, 2.4), 0.5, "gold")
	ln(b(-waist, 2.4), b(waist, 2.4), "belt", 1.0)


func face() -> void:
	ln(b(0.2, 8.0), head, "skin", 2.6)
	dot(h(0, 0.2), 3.4, "skin")
	# the long pink snout, tipped with a star of a nose
	poly([h(2.0, -0.4), h(6.4, 0.6), h(6.6, 1.6), h(2.0, 2.2)], "skin")
	poly([h(5.4, 0.4), h(7.4, 0.8), h(7.6, 1.8), h(5.4, 1.8)], "snout")
	ddot(h(7.4, 1.3), 0.5, dk("snout", 0.4))
	dln(h(2.4, 2.4), h(4.8, 2.0), dk("skin", 0.5), 0.5)
	for i in 2:
		dln(h(6.0, 1.6 + i * 0.4), h(8.4, 1.2 + i * 1.2), "whisker", 0.3)
	ddot(h(1.6, -0.4), 0.4, "eye")
	# the miner's helmet, with its lamp lit
	poly([h(-3.8, -0.8), h(-3.2, -3.0), h(-1.2, -4.4), h(1.6, -4.2), h(3.4, -2.4), h(4.2, -0.8)], "helm")
	ln(h(-4.2, -0.6), h(4.6, -0.6), dk("helm", 0.25), 1.0)
	dln(h(-2.2, -3.6), h(1.2, -4.0), dk("helm", -0.3), 0.5)
	dot(h(3.4, -2.0), 1.1, "brass")
	ddot(h(3.6, -2.0), 0.7, "lamp")
	if not mono:
		dot(h(4.0, -2.0), 2.4, Color(1.0, 0.95, 0.6, 0.18))


## The arm: thick black fur to the wrist, then the broad pink paw, fingers splayed into
## long pale claws.
func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var q: Variant = dk("skin", 0.2) if rear else "skin"
	ln(from, to, q, arm_w)
	dln(from.lerp(to, 0.2), from.lerp(to, 0.75), dk("skin", -0.15), 0.6)
	var d := (to - from).normalized()
	var n := Vector2(d.y, -d.x)
	var pq: Variant = dk("paw", 0.2) if rear else "paw"
	poly([to - n * 2.0, to + n * 2.0, to + d * 2.2 + n * 2.4, to + d * 2.6 - n * 2.2], pq)
	for i in 4:
		var o := n * (-1.6 + i * 1.15)
		ln(to + d * 2.2 + o, to + d * 4.8 + o * 1.15 + n * 0.3, dk("claw", 0.2) if rear else "claw", 0.7)
	if not rear:
		f._tip = f._tp((to + d * 4.8) * K)
