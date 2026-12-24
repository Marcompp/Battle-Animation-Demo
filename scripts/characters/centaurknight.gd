extends "res://scripts/characters/character.gd"
## A centaur knight: plate from the man's crown to the horse's withers, a barrel of the horse
## half under a blue caparison with a white star on it, a crested great helm, a kite shield on
## the rear arm, and a long-hafted war hammer.


func _init() -> void:
	mount = "centaur"
	arm_w = 3.0
	chest = 4.2
	waist = 3.4
	arm2_rest = 60


func poses() -> Dictionary:
	return {
		"idle": {"arm": 60, "sword": -60, "arm2": 70},
		"ready": {"arm": 30, "sword": -40, "arm2": 40},
		"crit_ready": {"arm": -80, "sword": -130, "arm2": 30},
	}


func behind() -> void:
	var s := sin(f.t * 2.8) * 0.5
	ribbon([h(-0.4, -4.4), h(-3.4 - hf * 0.4, -6.2 + s), h(-7.0 - hf * 0.9, -4.4 - s), h(-9.0 - hf * 1.3, -0.8 + s)], "crest", 2.2, 1.0)


func mount_body() -> void:
	super()
	var gallop: bool = p.get("gallop", false)
	var dw := sin(f.t * 5.0) * 0.4 + (0.8 if gallop else 0.0)
	# the caparison, scalloped at the hem, and a peytral of plate across the chest
	poly([Vector2(-13.2, -21.4), Vector2(-4, -23.8), Vector2(3, -23.8), Vector2(9.4, -24.6), Vector2(12.6, -21.0), Vector2(12.4, -14.6),
		Vector2(9, -12.2 - dw), Vector2(5.4, -13.8), Vector2(2, -12.0 - dw), Vector2(-1.4, -13.8), Vector2(-5, -12.0 - dw),
		Vector2(-8.4, -13.8), Vector2(-11.6, -12.4 - dw), Vector2(-14.4 - dw, -16.4)], "drape")
	ln(Vector2(-13.0, -14.2), Vector2(12.2, -14.4), "gold", 0.7)
	dln(Vector2(-13.0, -21.2), Vector2(-4, -23.6), "gold", 0.7)
	if not mono:
		var c0 := Vector2(-4.0, -18.6)
		for i in 4:
			var d := Vector2.from_angle(i * PI / 4.0)
			ln(c0 - d * 2.6, c0 + d * 2.6, "band", 0.9)
	poly([Vector2(5.6, -25.0), Vector2(10.4, -25.2), Vector2(13.2, -21.0), Vector2(12.6, -16.8), Vector2(8.0, -17.8)], "plate")
	dln(Vector2(6.6, -23.6), Vector2(12.2, -18.6), "plate2", 0.6)


func torso() -> void:
	trunk("plate")
	dpoly([b(-chest + 0.4, 7.0), b(-1.0, 8.4), b(-1.2, 1.0), b(-waist + 0.4, 0.6)], "plate2")
	dln(b(1.4, 8.0), b(1.8, 1.6), "blade_hi", 0.7)
	ln(b(-waist, 0.6), b(waist, 0.6), "gold", 1.2)
	# a fauld of lames down over where man meets horse
	poly([b(-waist - 0.4, 0.8), b(waist + 0.4, 0.8), b(waist + 1.0, -2.6), b(-waist - 0.8, -2.4)], "plate")
	dln(b(-waist, -0.8), b(waist + 0.6, -0.9), "plate2", 0.6)


func face() -> void:
	ln(b(0.2, 8.0), head, "plate2", 2.8)
	# a great helm, rounded on top, a slit across and a cross of breaths below it
	poly([h(-3.4, -2.6), h(-1.6, -4.4), h(1.8, -4.4), h(3.8, -2.6), h(4.1, 3.4), h(-3.2, 3.6)], "plate")
	dpoly([h(-3.2, -2.4), h(-0.8, -4.2), h(-0.8, 3.5), h(-3.0, 3.6)], "plate2")
	ln(h(1.0, -0.8), h(4.1, -0.8), "eye", 1.1)
	dln(h(2.6, -4.2), h(2.6, -1.4), "gold", 0.7)
	for i in 2:
		ddot(h(3.0, 1.4 + i * 0.9), 0.35, "eye")
		ddot(h(2.0, 1.4 + i * 0.9), 0.35, "eye")


func weapon() -> void:
	var n := Vector2(sw.y, -sw.x) * (-1.0 if p.get("upflip", false) else 1.0)  # (turned round on the upswing, so the edge leads)
	var e := int(p.get("echo", 0))
	if e > 0 and not mono:
		for i in range(1, e + 1):
			for s in [-1, 1]:
				var d := sw.rotated(deg_to_rad(s * i * 22.0))
				var ec: Color = f.pal["blade"]
				ec.a = 0.4 / i
				ln(hand + d * 11.0, hand + d * 16.0, ec, 3.4)
	ln(hand - sw * 4.0, hand + sw * 15.0, "grip", 1.6)
	var H := hand + sw * 13.6
	# a square head, a flat face forward and a hooked beak behind
	poly([H - sw * 2.4 + n * 0.4, H + sw * 2.4 + n * 0.4, H + sw * 2.6 + n * 4.6, H - sw * 2.6 + n * 4.6], "blade")
	poly([H - sw * 1.1 - n * 0.4, H + sw * 1.1 - n * 0.4, H - sw * 0.6 - n * 4.0], "blade")
	ln(H + sw * 1.8, H + sw * 3.8, "blade", 1.2)
	dln(H - sw * 2.4 + n * 4.4, H + sw * 2.4 + n * 4.4, "blade_hi", 0.6)
	dln(H - sw * 2.4 + n * 0.8, H + sw * 2.4 + n * 0.8, "gold", 0.6)
	f._tip = f._tp(H + n * 4.6)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var s := 0.2 if rear else 0.0
	ln(from, to, dk("plate2", s), arm_w)
	ln(from.lerp(to, 0.5), from.lerp(to, 0.95), dk("plate", s), arm_w + 0.3)
	dot(to, 1.8, dk("plate2", s))
	if rear:
		# the kite shield, hung on the rear arm
		var c0 := to + Vector2(1.0, 1.0)
		poly([c0 + Vector2(-3.6, -5.4), c0 + Vector2(3.8, -5.4), c0 + Vector2(4.2, -1.0), c0 + Vector2(0.4, 8.0), c0 + Vector2(-4.0, -1.0)], "shield")
		dpoly([c0 + Vector2(-2.6, -4.6), c0 + Vector2(2.8, -4.6), c0 + Vector2(3.2, -1.2), c0 + Vector2(0.4, 6.4), c0 + Vector2(-3.0, -1.2)], "drape")
		dln(c0 + Vector2(0.2, -4.6), c0 + Vector2(0.4, 6.0), "band", 0.9)
		dln(c0 + Vector2(-2.8, -1.6), c0 + Vector2(3.2, -1.6), "band", 0.9)
		ln(c0 + Vector2(-3.6, -5.4), c0 + Vector2(3.8, -5.4), "gold", 0.7)
	else:
		poly([from + Vector2(-3.2, -1.4), from + Vector2(0.4, -3.0), from + Vector2(3.2, -0.8), from + Vector2(2.6, 2.4), from + Vector2(-2.8, 2.6)], "plate")
		dln(from + Vector2(-2.6, 0.6), from + Vector2(2.8, 0.4), "plate2", 0.6)
