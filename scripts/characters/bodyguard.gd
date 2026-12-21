extends "res://scripts/characters/character.gd"
## A bodyguard: a wall in a black tuxedo. Cropped hair, black glasses that catch the
## light ("shine" 0..1), a curl of wire behind the ear. At ease he folds his hands in
## front of him; "glasses" has him settle them on his nose.


func _init() -> void:
	arm_w = 3.3
	leg_w = 3.1
	waist = 3.3
	chest = 4.8
	arm_len = 6.6


func poses() -> Dictionary:
	return {
		"idle": {"lean": 0, "crouch": 0, "stance": 4, "arm": 66, "arm2": 52},
		"ready": {"lean": 6, "crouch": 2, "stance": 8, "arm": 4, "arm2": 20},
		"crit_ready": {"lean": -2, "crouch": 0, "stance": 5, "arm": -56, "arm2": 80, "glasses": true},
		"slash": {"arm": 8, "ext": 2.0},
		"thrust": {"arm": 8, "ext": 2.0},
		"lowwind": {"lean": 14, "crouch": 5, "stance": 9, "arm": 70, "arm2": 0, "kick": 0.0},
		"slash_up": {"lean": -8, "crouch": 0, "stance": 8, "arm": -46, "arm2": 40, "kick": 0.0, "ext": 1.5},
	}


func torso() -> void:
	trunk("tunic")
	poly([b(0.4, 8.6), b(3.4, 8.2), b(2.0, 3.2)], "shirt")
	dln(b(0.2, 8.6), b(1.9, 3.2), "tunic2", 0.9)
	dln(b(1.9, 3.0), b(1.8, -0.8), "tunic2", 0.6)
	ddot(b(2.0, 5.2), 0.4, "tunic2")
	dln(b(-2.4, 6.0), b(-0.8, 6.1), "shirt", 0.7)  # a pocket square
	poly([b(-3.4, 0.6), b(3.4, 0.6), hip + Vector2(3.6, 2.6), hip + Vector2(-3.8 - hf * 0.3, 2.8)], "tunic")


func face() -> void:
	ln(b(0.2, 8.0), head, "skin", 3.4)
	# the bow tie
	poly([b(0.6, 9.2), b(2.0, 8.4), b(0.6, 7.4)], "tie")
	poly([b(3.4, 9.0), b(2.0, 8.4), b(3.4, 7.3)], "tie")
	dot(h(0, -0.3), 3.1, "skin")
	poly([h(-1.6, 0.0), h(3.1, 0.0), h(3.1, 2.6), h(2.0, 3.4), h(-0.8, 3.0)], "skin")  # a square jaw
	poly([h(-3.2, 0.4), h(-3.3, -1.6), h(-1.6, -3.5), h(1.4, -3.5), h(2.8, -2.2), h(-1.0, -1.8), h(-2.0, 0.4)], "hair")
	ln(h(-1.6, -0.6), h(3.4, -0.6), "glass", 0.8)
	poly([h(0.6, -1.1), h(3.7, -1.1), h(3.4, 0.7), h(1.2, 0.7)], "glass")
	dln(h(1.4, 0.2), h(2.4, -0.8), Color(0.7, 0.85, 1.0, 0.6), 0.6)
	var s := float(p.get("shine", 0.0))
	if s > 0.0:
		dpoly([h(0.8, -1.0), h(3.5, -1.0), h(3.2, 0.6), h(1.3, 0.6)], Color(1, 1, 1, s))
	dln(h(1.8, 2.2), h(3.0, 2.2), dk("skin", 0.45), 0.6)
	dln(h(-1.6, 0.6), h(-2.0, 2.4), "shirt", 0.5)
	dln(h(-2.0, 2.4), h(-1.5, 3.6), "shirt", 0.5)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	if not rear and p.get("glasses", false):
		to = h(4.2, 0.4)
	ln(from, to, dk("tunic", 0.25) if rear else "tunic", arm_w)
	if not rear:
		dln(from + Vector2(-0.6, 1.2), from.lerp(to, 0.8) + Vector2(-0.2, 1.0), "tunic2", 0.7)
	dln(from.lerp(to, 0.82), from.lerp(to, 0.86), "shirt", 2.6)
	dot(to, 1.9, dk("skin", 0.12) if rear else "skin")
