extends "res://scripts/characters/character.gd"
## A prophet, the leader of a cult: long white robes with a red sash, bare feet, wild white
## hair and beard, staring eyes, and a tall staff topped by a gilded disc with an eye in it.
## Pose key "lit" (0 to 1) makes the eye on the staff blaze.


func _init() -> void:
	arm_w = 2.2
	waist = 2.6
	chest = 3.1
	arm2_rest = 110


func poses() -> Dictionary:
	return {
		"idle": {"lean": 0, "crouch": 0, "stance": 4, "arm": 70, "sword": -88, "arm2": 110},
		"ready": {"lean": 4, "crouch": 1, "stance": 5, "arm": 50, "sword": -80, "arm2": 140},
		"cast": {"lean": -4, "crouch": 1, "stance": 6, "arm": 20, "sword": -60, "arm2": 160, "lit": 0.6},
		"cast_up": {"lean": -10, "crouch": 0, "stance": 6, "arm": -60, "sword": -84, "arm2": -120, "lit": 1.0},
		"crit_ready": {"lean": -8, "crouch": 0, "stance": 5, "arm": -70, "sword": -90, "arm2": -40, "lit": 1.0},
		"run": {"lean": 18, "arm": 60, "sword": -70, "arm2": 150, "hair": 5},
		"run2": {"lean": 17, "arm": 64, "sword": -74, "arm2": 145, "hair": 6},
		"dodge": {"lean": -20, "arm": 60, "sword": -80, "arm2": 150, "hair": 4},
		"hurt": {"lean": -18, "arm": 70, "sword": -50, "arm2": 150},
		"fallen": {"arm": 90, "sword": -10, "arm2": 160},
	}


func behind() -> void:
	# wild hair streaming back
	var s := sin(f.t * 2.2) * 0.5
	for i in 3:
		var r := h(-2.4, -2.0 + i * 1.6)
		ribbon([r, r + Vector2(-2.6 - hf * 0.4, 0.6 + s * (0.5 + i * 0.3)), r + Vector2(-4.6 - hf * 0.8, 2.0 + i * 0.4 - s)], "hair", 1.5, 0.6)


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	# bare feet under the hem
	poly([ft + Vector2(-1.4, -1.6), ft + Vector2(1.0, -1.6), ft + Vector2(2.8, -0.4), ft + Vector2(2.8, 0.3), ft + Vector2(-1.6, 0.3)], dk("skin", 0.2) if rear else "skin")


func torso() -> void:
	skirt("tunic", 0.8)
	dpoly([b(0.4, 1.0), b(1.6, 1.0), Vector2(maxf(ff.x, bf.x) + 0.8, -1.0), Vector2(ff.x - 1.6, -1.0)], "tunic2")
	trunk("tunic")
	dln(b(-0.6, 8.6), b(1.8, 4.6), "tunic2", 0.6)
	# the sash, over the shoulder and round the waist, its ends hanging
	ln(b(-chest + 0.4, 8.2), b(waist, 1.6), "sash", 1.2)
	ln(b(-waist - 0.2, 1.4), b(waist + 0.2, 1.4), "sash", 1.3)
	ribbon([b(waist - 0.4, 1.0), b(waist + 0.2 - hf * 0.2, -2.6), b(waist - 0.4 - hf * 0.5, -5.4)], "sash", 1.0, 0.7)
	# a pendant: the same eye as the staff
	ddot(b(1.2, 5.8), 0.9, "gold")
	ddot(b(1.3, 5.8), 0.4, "eye")


func face() -> void:
	skull()
	# wide, staring eyes under heavy brows
	ddot(h(1.6, -0.4), 0.8, Color(1, 1, 1))
	ddot(h(1.8, -0.4), 0.45, "eye")
	dln(h(0.4, -1.6), h(2.8, -1.4), "hair", 0.9)
	# the beard, long and full
	poly([h(-0.6, 0.6), h(3.2, 0.6), h(3.4, 3.0), h(2.0, 6.2), h(0.6, 5.0), h(-0.4, 3.0)], "hair")
	dln(h(2.0, 1.8), h(2.8, 1.8), dk("hair", 0.4), 0.6)
	poly([h(-3.4, 1.6), h(-3.8, -1.2), h(-2.0, -3.8), h(1.0, -3.9), h(2.8, -2.6), h(1.6, -2.2), h(-0.6, -2.4), h(-1.2, 0.0), h(-1.6, 2.0)], "hair")


func weapon() -> void:
	var top := hand + sw * 12.0
	ln(hand - sw * 12.0, top, "grip", 1.2)
	# the disc, and the eye in it
	var c := top + sw * 2.4
	dot(c, 2.6, "gold")
	for i in 8:
		var d := Vector2.from_angle(i * TAU / 8.0 + f.t * 0.4)
		dln(c + d * 2.4, c + d * 3.6, "gold", 0.6)
	var lit := float(p.get("lit", 0.0))
	if lit > 0.0 and not mono:
		var g: Color = f.pal["glow"]
		g.a = 0.35 * lit
		dot(c, 4.0 + lit * 2.0, g)
	poly([c + Vector2(-2.0, 0), c + Vector2(0, -1.2), c + Vector2(2.0, 0), c + Vector2(0, 1.2)], Color(1, 1, 1))
	ddot(c, 0.7, "eye" if lit < 0.5 else "glow")
	f._tip = f._tp(c)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var v := (to - from).normalized()
	var n := Vector2(v.y, -v.x)
	poly([from + n * 1.1, to - v * 1.0 + n * 1.0, to - v * 0.6 - n * 2.6, from - n * 1.1], dk("tunic", 0.12) if rear else "tunic")
	dot(to, 1.3, dk("skin", 0.12) if rear else "skin")
