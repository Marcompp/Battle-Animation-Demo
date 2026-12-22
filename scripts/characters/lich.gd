extends "res://scripts/characters/character.gd"
## A lich: a skeleton sorcerer in a long violet robe with gold trim, a tall pointed collar
## and a spiked iron crown. Green fire burns in the eye sockets, and the robe hangs open over
## the ribs. His staff ends in a bony claw clutching the phylactery, a green gem that holds
## his soul.


func _init() -> void:
	bones = true
	arm_w = 1.8
	waist = 2.4
	chest = 3.0
	arm2_rest = 120


func poses() -> Dictionary:
	return {
		"idle": {"lean": 2, "crouch": 0, "stance": 3, "arm": 70, "sword": -95, "arm2": 120},
		"ready": {"lean": 6, "crouch": 1, "stance": 5, "arm": 40, "sword": -80, "arm2": 60},
		"cast": {"lean": -6, "crouch": 1, "stance": 6, "arm": -40, "sword": -95, "arm2": -60},
		"cast_up": {"lean": 10, "crouch": 2, "stance": 7, "arm": -10, "sword": -30, "arm2": 150, "ext": 0.6},
		"crit_ready": {"lean": -6, "crouch": 0, "stance": 4, "arm": -100, "sword": -100, "arm2": -80},
		"windup": {"lean": -10, "crouch": 1, "stance": 7, "arm": -130, "sword": -150, "arm2": 150},
		"slash": {"lean": 16, "crouch": 3, "stance": 10, "arm": 30, "sword": 40, "arm2": 160},
		"slash_up": {"lean": 2, "crouch": 1, "stance": 8, "arm": -50, "sword": -70, "arm2": 150},
		"thrust": {"lean": 16, "crouch": 2, "stance": 11, "arm": 0, "sword": 0, "arm2": 160, "ext": 1.2},
		"run": {"lean": 14, "arm": 50, "sword": -60, "arm2": 130, "hair": 4},
		"run2": {"lean": 13, "arm": 56, "sword": -56, "arm2": 120, "hair": 5},
		"jump": {"arm": -60, "sword": -90, "arm2": -100},
		"dodge": {"lean": -18, "arm": 40, "sword": -70, "arm2": 150, "hair": 4},
		"hurt": {"lean": -16, "arm": 70, "sword": 20, "arm2": 150},
		"fallen": {"arm": 90, "sword": 150, "arm2": 160},
	}


func behind() -> void:
	# the tall collar standing up behind the skull, and the robe's tattered back
	poly([b(-chest - 0.4, 7.4), b(-chest - 1.6, 12.4), b(-chest + 0.4, 10.6), b(-1.0, 13.4), b(0.4, 9.4)], "robe2")
	var s := sin(f.t * 2.0) * 0.5
	poly([b(-chest, 7.0), b(-chest - 1.4 - hf * 0.5, -2.0), b(-chest - 2.6 - hf, -9.0 + s), b(-chest + 0.4, -8.0), b(-0.6, 2.0)], "robe2")


func leg(_k: Vector2, ft: Vector2, rear: bool) -> void:
	# only the bony feet show under the robe
	var q: Variant = "bone2" if rear else "bone"
	ln(ft + Vector2(-0.6, -1.4), ft + Vector2(2.4, -0.2), q, 0.9)
	ln(ft + Vector2(-0.6, -1.4), ft + Vector2(-0.8, -2.6), q, 0.9)


func torso() -> void:
	skirt("robe", 1.2)
	var x1 := maxf(bf.x, minf(ff.x, 13.0)) + 2.0
	var x0 := minf(bf.x, ff.x) - 2.0 - hf * 0.5
	# a ragged hem
	if not mono:
		for i in 4:
			var x := lerpf(x0 + 0.6, x1 - 0.6, i / 3.0)
			dpoly([Vector2(x - 0.7, -1.3), Vector2(x + 0.7, -1.3), Vector2(x, -0.2)], "robe")
	dln(Vector2(x0 + 0.4, -1.6), Vector2(x1 - 0.4, -1.6), "trim", 0.5)
	trunk("robe")
	# open over the ribs
	dpoly([b(-0.2, 8.4), b(2.6, 8.2), b(1.2, 2.2)], Color(0.06, 0.04, 0.08))
	for i in 3:
		dln(b(0.2, 7.2 - i * 1.4), b(2.0 - i * 0.3, 6.8 - i * 1.4), "bone", 0.5)
	dln(b(-0.2, 8.4), b(1.2, 2.2), "trim", 0.5)
	dln(b(2.6, 8.2), b(1.2, 2.2), "trim", 0.5)
	poly([b(-waist - 0.2, 1.0), b(waist + 0.2, 1.0), b(waist + 0.2, -0.2), b(-waist - 0.2, -0.2)], "belt")
	ddot(b(0.8, 0.4), 0.7, "bone")


func face() -> void:
	ln(b(0.2, 8.0), head, "bone2", 1.4)
	dot(h(0, 0), 3.0, "bone")
	poly([h(0.4, 1.2), h(3.0, 1.0), h(2.6, 3.0), h(0.6, 3.0)], "bone")  # the jaw
	dot(h(1.8, -0.4), 1.1, Color(0.06, 0.04, 0.08))
	ddot(h(1.9, -0.4), 0.55, "eye")
	ddot(h(3.0, 0.6), 0.4, Color(0.06, 0.04, 0.08))
	for i in 3:
		dln(h(0.9 + i * 0.7, 1.4), h(0.9 + i * 0.7, 2.4), "bone2", 0.35)
	dln(h(0.6, 1.9), h(2.9, 1.8), "bone2", 0.35)
	# the spiked crown
	poly([h(-3.0, -1.8), h(-2.8, -4.6), h(-1.8, -3.2), h(-0.8, -5.6), h(0.4, -3.4), h(1.6, -5.4), h(2.2, -3.0), h(3.0, -4.0), h(3.2, -1.8)], "crown")
	dln(h(-3.0, -2.2), h(3.2, -2.2), dk("crown", 0.3), 0.6)
	ddot(h(0.4, -2.6), 0.5, "gem")


## The staff, its head a bony claw round the phylactery.
func weapon() -> void:
	var top := hand + sw * 10.0
	ln(hand - sw * 9.0, top, "grip", 1.2)
	var n := Vector2(-sw.y, sw.x)
	var g := top + sw * 2.0
	for k in 3:
		var a := (k - 1) * 1.6
		ln(top, g + n * a - sw * 0.2, "bone", 0.6)
		ln(g + n * a - sw * 0.2, g + n * a * 0.4 + sw * 1.6, "bone", 0.5)
	dot(g + sw * 0.4, 1.3, "gem")
	ddot(g + sw * 0.4, 2.2, Color(f.pal["glow"], 0.25 + sin(f.t * 4.0) * 0.1))
	ddot(g + sw * 0.4 - n * 0.4, 0.45, Color(1, 1, 1, 0.9))
	f._tip = f._tp(g + sw * 0.4)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var q: Variant = "robe2" if rear else "robe"
	ln(from, from.lerp(to, 0.7), q, arm_w + 0.4)
	poly([from.lerp(to, 0.55) + (to - from).orthogonal().normalized() * 1.6, from.lerp(to, 0.8) + (to - from).orthogonal().normalized() * 2.0, from.lerp(to, 0.8) - (to - from).orthogonal().normalized() * 2.0, from.lerp(to, 0.55) - (to - from).orthogonal().normalized() * 1.6], q)
	ln(from.lerp(to, 0.8), to, "bone2" if rear else "bone", 0.8)
	dot(to, 1.0, "bone2" if rear else "bone")
