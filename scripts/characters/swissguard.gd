extends "res://scripts/characters/character.gd"
## A Swiss guard: the blue, gold and red stripes, puffed at the sleeve and the thigh, a
## white ruff, a steel morion with a red ostrich plume, and a gilded partisan.


func _init() -> void:
	arm_w = 2.6
	leg_w = 2.5
	waist = 2.8
	chest = 3.5


func poses() -> Dictionary:
	return {
		"idle": {"lean": -2, "crouch": 0, "stance": 3, "arm": 16, "sword": -88, "arm2": 96},
		"ready": {"lean": 6, "crouch": 3, "stance": 9, "arm": 62, "sword": -20},
		"run": {"arm": 110, "sword": -22},
		"run2": {"arm": 106, "sword": -20},
		"windup": {"arm": -104, "sword": -146},
		"slash": {"arm": 28, "sword": 22},
		"lowwind": {"arm": 112, "sword": 160},
		"slash_up": {"arm": -34, "sword": -54},
		"thrust_wind": {"arm": 124, "sword": -2},
		"thrust": {"arm": 10, "sword": -2},
		"crit_ready": {"lean": -4, "crouch": 0, "stance": 2, "arm": 4, "sword": -90, "arm2": 96},
		"jump": {"arm": -90, "sword": -130},
		"hurt": {"arm": 70, "sword": -34},
		"fallen": {"arm": 60, "sword": -4},
	}


func _skeleton() -> void:
	super()
	both_hands(-9.0, 7.0)


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var s := 0.2 if rear else 0.0
	ln(k, ft + Vector2(0, -1), dk("blue", s), leg_w - 0.2)
	dln(k.lerp(ft, 0.1) + Vector2(0.4, 0), ft + Vector2(0.4, -2.0), dk("yellow", s), 0.9)
	foot(k, ft, rear)
	# the breeches: a pumpkin, in stripes
	var m := hip.lerp(k, 0.55)
	dot(m, 3.1, dk("blue", s))
	ln(hip, k, dk("blue", s), 4.4)
	var v := (k - hip).normalized()
	var n := Vector2(v.y, -v.x)
	dln(hip + v * 1.0 + n * 1.0, k + n * 1.1, dk("yellow", s), 1.1)
	dln(hip + v * 1.0 - n * 1.2, k - n * 1.2, dk("red", s), 1.0)
	ln(k - n * 1.9, k + n * 1.9, dk("yellow", s), 1.0)


func torso() -> void:
	trunk("blue")
	dln(b(-2.4, 8.0), b(-1.8, 1.0), "yellow", 1.2)
	dln(b(-0.7, 8.2), b(-0.4, 1.0), "red", 1.0)
	dln(b(1.0, 8.2), b(1.0, 1.0), "yellow", 1.2)
	dln(b(2.7, 7.8), b(2.3, 1.0), "red", 1.0)
	ln(b(-3.0, 0.8), b(2.9, 0.8), "belt", 1.4)
	ddot(b(1.6, 0.8), 0.9, "gold")


func face() -> void:
	skull()
	for i in 5:
		var a := i / 4.0
		dot(h(lerpf(-3.4, 3.2, a), 3.6 + sin(a * PI) * 0.7), 1.3, "white" if i % 2 == 0 else "white2")
	poly([h(-3.2, -1.4), h(-1.0, -1.4), h(-1.4, 1.6), h(-2.9, 1.6)], "hair")
	eye()
	dln(h(1.4, 1.7), h(3.0, 1.6), "hair", 0.8)
	# the plume, lying back off the crest
	var s := sin(f.t * 2.2) * 0.5
	ribbon([h(-1.4, -6.4), h(-4.6 - hf * 0.4, -7.8 + s), h(-7.8 - hf * 0.8, -6.0 + s), h(-9.0 - hf * 1.1, -2.6 + s * 1.5)], "red", 2.9, 2.0)
	dln(h(-2.0, -6.8), h(-7.4 - hf * 0.8, -6.2 + s), dk("red", -0.3), 0.7)
	# the morion: a boat with a comb along the top
	poly([h(-3.4, -2.2), h(-3.0, -4.8), h(-0.2, -6.2), h(2.6, -4.8), h(3.2, -2.4)], "steel")
	poly([h(-6.8, -3.4), h(-3.4, -2.6), h(3.2, -2.8), h(7.0, -4.4), h(4.8, -1.8), h(0.0, -1.0), h(-4.6, -1.4)], "steel")
	poly([h(-3.2, -4.4), h(-1.4, -7.2), h(1.2, -7.4), h(3.0, -4.8), h(0.2, -5.8)], "steel2")
	dln(h(-5.8, -2.6), h(0.0, -1.7), "gold", 0.6)
	dln(h(0.0, -1.7), h(6.0, -3.3), "gold", 0.6)


func weapon() -> void:
	if p.get("noweapon", false):
		return  # thrown (_javelin): the hands are empty
	var e := Vector2(-sw.y, sw.x)
	var u := hand + sw * 11.0
	ln(hand - sw * 13.0, u, "grip", 1.4)
	ln(u - sw * 2.0, u - sw * 0.6, "red", 2.8)  # the tassel
	# a long leaf of a blade, with a wing on each side at the root
	poly([u - sw * 0.4 + e * 0.8, u + sw * 1.4 + e * 4.0, u + sw * 3.4 + e * 3.2, u + sw * 2.6 + e * 1.8, u + sw * 11.0, u + sw * 2.6 - e * 1.8, u + sw * 3.4 - e * 3.2, u + sw * 1.4 - e * 4.0, u - sw * 0.4 - e * 0.8], "blade")
	dln(u + sw * 0.4, u + sw * 9.0, "gold", 0.8)
	f._tip = f._tp(u + sw * 10.5)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var s := 0.2 if rear else 0.0
	ln(from, to, dk("blue", s), arm_w)
	var v := (to - from).normalized()
	var n := Vector2(v.y, -v.x)
	var m := from.lerp(to, 0.3)
	dot(m, 2.6, dk("blue", s))
	dln(m - v * 2.0 + n * 0.9, m + v * 2.0 + n * 0.9, dk("yellow", s), 1.0)
	dln(m - v * 2.0 - n * 1.0, m + v * 2.0 - n * 1.0, dk("red", s), 0.9)
	ln(from.lerp(to, 0.74), from.lerp(to, 0.86), dk("white", s), 2.9)
	dot(to, 1.6, dk("white", s))
