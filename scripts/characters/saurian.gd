extends "res://scripts/characters/character.gd"
## A horned saurian: a tall green man with a triceratops's head (Trigg's three horns and
## frill on a man's shoulders), a beak, a ridged back, a short thick tail, and a caveman's
## spotted hide (like Thag's). He fights with his horns: the horn poses drop his head into
## a butt.


func _init() -> void:
	K = 1.12
	tall = 4.0
	arm_w = 3.0
	leg_w = 3.2
	waist = 3.2
	chest = 3.8
	arm2_rest = 110


func poses() -> Dictionary:
	return {
		"idle": {"lean": 8, "crouch": 2, "stance": 7, "arm": 70, "arm2": 110, "nod": 0},
		"ready": {"lean": 24, "crouch": 4, "stance": 9, "arm": 60, "arm2": 100, "nod": 20},
		"run": {"nod": 24},
		"run2": {"nod": 24},
		"slash": {"lean": 36, "crouch": 5, "stance": 12, "nod": 40},
		"thrust": {"lean": 34, "crouch": 5, "stance": 13, "nod": 36},
		"charge": {"lean": 38, "crouch": 5, "stance": 12, "nod": 40},
		"lowwind": {"lean": 30, "crouch": 6, "stance": 10, "nod": 40},
		"slash_up": {"nod": -30},
		"crit_ready": {"lean": -6, "crouch": 2, "stance": 7, "arm": -80, "arm2": -110, "nod": -24},
		"crit_dash": {"lean": 42, "crouch": 6, "stance": 13, "arm": 110, "arm2": 130, "nod": 42},
	}


func behind() -> void:
	# a short heavy tail
	var r0 := b(-waist + 0.4, 0.4)
	var s := sin(f.t * 2.4) * 0.4
	ribbon([r0, r0 + Vector2(-3.0 - hf * 0.2, 2.0 + s), r0 + Vector2(-5.6 - hf * 0.4, 4.4 + s)], dk("skin", 0.1), 3.0, 1.2)


func torso() -> void:
	trunk("skin")
	dpoly([b(-chest + 1.2, 7.0), b(chest - 0.6, 7.0), b(waist - 0.6, 1.6), b(-waist + 1.2, 1.6)], "belly")
	# bony ridges down the back
	for i in 3:
		var q := b(-chest + 0.2, 7.0 - i * 2.4)
		poly([q + up * 0.6, q - fwd * 1.4 + up * 0.2, q - up * 1.2], dk("skin", 0.25))
	# a spotted hide over one shoulder, and a hide skirt
	poly([b(chest - 0.4, 8.4), b(chest + 0.4, 7.0), b(-chest + 1.2, 1.8), b(-chest + 0.2, 3.6)], "hide")
	poly([b(-waist - 0.4, 1.4), b(waist + 0.4, 1.4), b(waist + 1.0, -2.8), b(0.4, -1.8), b(-1.0, -3.0), b(-waist - 0.8, -2.0)], "hide")
	for v: Vector2 in [Vector2(-1.0, 5.0), Vector2(1.6, 6.8), Vector2(0.6, -0.8), Vector2(-1.8, -1.6)]:
		ddot(b(v.x, v.y), 0.6, "spot")


func face() -> void:
	ln(b(0.2, 8.0), head, "skin", 2.8)
	# the frill: a broad fan behind the head, studded round its edge
	var fr: Array = []
	for i in 7:
		var a := deg_to_rad(150.0 + i * 25.0)
		fr.append(h(-1.6, -0.6) + Vector2.from_angle(a + nod) * 5.6)
	poly([h(-0.4, 1.4)] + fr, "frill")
	for i in 7:
		ddot(fr[i], 0.6, "horn")
	dpoly([h(-0.8, 0.6), fr[2].lerp(h(-1.6, -0.6), 0.4), fr[4].lerp(h(-1.6, -0.6), 0.4)], dk("frill", 0.2))
	# the head: a long face down to a hooked beak
	poly([h(-2.2, 2.4), h(-2.4, -1.0), h(0.0, -2.8), h(3.4, -1.6), h(5.6, 0.2), h(6.4, 1.4), h(5.6, 2.6), h(2.0, 3.2)], "skin")
	poly([h(5.0, 0.2), h(6.8, 1.0), h(6.2, 2.8), h(5.0, 2.4)], "beak")
	dln(h(2.0, 2.4), h(5.2, 2.0), dk("skin", 0.4), 0.5)
	# the nose horn and the two long brow horns
	poly([h(4.0, -0.8), h(5.4, -2.6), h(5.0, -0.2)], "horn")
	poly([h(0.6, -2.4), h(6.6, -4.6), h(1.8, -1.4)], "horn")
	poly([h(-0.6, -2.6), h(4.6, -5.6), h(0.6, -2.0)], dk("horn", 0.2))
	ddot(h(1.6, -0.9), 0.7, "eye")
	dln(h(0.8, -1.7), h(2.6, -1.4), dk("skin", 0.35), 0.6)
	f._tip = f._tp(h(6.6, -4.6) * K)


func weapon() -> void:
	pass


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var q: Variant = dk("skin", 0.2) if rear else "skin"
	ln(from, to, q, arm_w)
	dln(from.lerp(to, 0.7), from.lerp(to, 0.8), "bone", 2.8)  # a bone bangle
	dot(to, 1.8, q)


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var q: Variant = dk("skin", 0.2) if rear else "skin"
	ln(hip, k, q, leg_w + 0.3)
	ln(k, ft + Vector2(0, -1), q, leg_w)
	# a broad three-toed foot
	poly([ft + Vector2(-1.8, -1.8), ft + Vector2(1.6, -2.0), ft + Vector2(3.8, -0.4), ft + Vector2(3.8, 0.3), ft + Vector2(-2.0, 0.3)], q)
	dln(ft + Vector2(3.4, 0.0), ft + Vector2(4.4, 0.2), "horn", 0.5)
