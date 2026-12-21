extends "res://scripts/characters/character.gd"
## An iron pagoda: heavy cavalry in black iron lamellar from the crown of a tall spiked helm to
## the horse's hooves. A red horsehair tassel on the spike, an iron mask, a mail curtain over
## the neck, and a flanged iron mace. The horse wears a lamellar coat and an iron face plate.


func _init() -> void:
	mount = "horse"
	arm_w = 3.0
	chest = 4.0
	waist = 3.4
	arm2_rest = 70


func poses() -> Dictionary:
	return {
		"idle": {"arm": 60, "sword": -50},
		"ready": {"arm": 36, "sword": -30},
		"crit_ready": {"arm": -70, "sword": -120},
	}


func behind() -> void:
	# the tassel off the helm's spike
	var s := sin(f.t * 3.0) * 0.6
	ribbon([h(0.2, -8.2), h(-2.6 - hf * 0.4, -7.4 + s), h(-5.0 - hf * 0.9, -5.0 - s), h(-6.4 - hf * 1.3, -1.8 + s)], "tassel", 2.0, 1.0)


func torso() -> void:
	trunk("plate")
	# rows of lamellae
	for i in 5:
		var y := 0.8 + i * 1.5
		dln(b(-chest + 0.4, y), b(chest - 0.3, y - 0.1), "plate2", 0.6)
		for k in 4:
			var x := -chest + 1.0 + k * 1.9 + (i % 2) * 0.9
			ddot(b(x, y + 0.7), 0.3, "rivet")
	dln(b(1.6, 8.0), b(2.2, 1.0), "rivet", 0.6)
	ln(b(-waist, 0.4), b(waist, 0.4), "belt", 1.4)
	ddot(b(1.4, 0.4), 0.9, "gold")


func seat() -> void:
	var knee := hip + Vector2(4.5, 1.5)
	var ft := hip + Vector2(3.5, 7.5)
	ln(hip, knee, "plate2", 3.0)
	ln(knee, ft, "plate", 2.6)
	# a long lamellar skirt over the thigh, down to the knee
	poly([b(-3.6, 1.0), b(3.6, 0.8), knee + Vector2(2.2, 1.4), knee + Vector2(-1.2, 2.8), hip + Vector2(-4.4 - hf * 0.3, 4.2)], "plate")
	for i in 2:
		dln(hip + Vector2(-3.4, 1.4 + i * 1.4), knee + Vector2(1.4, -0.4 + i * 1.4), "plate2", 0.6)
	shoe(knee, ft + Vector2(0, 1), false, "boots")


func face() -> void:
	skull()
	# the mail curtain over the neck and shoulders
	poly([h(-3.4, -0.2), h(-4.8, 4.6), h(-1.0, 5.6), h(1.6, 4.2), h(0.6, 0.8)], "plate2")
	for i in 3:
		dln(h(-4.2 + i * 1.2, 1.2), h(-4.0 + i * 1.4, 4.8), "rivet", 0.5)
	# the tall helm, a ridge down the front and a brim
	poly([h(-3.5, 0.0), h(-3.2, -2.8), h(-1.4, -5.6), h(0.2, -7.6), h(1.6, -5.6), h(3.2, -2.8), h(3.8, 0.0)], "plate")
	dln(h(0.2, -7.4), h(0.8, -1.0), "rivet", 0.6)
	ln(h(-3.8, -0.4), h(4.4, -0.4), "plate2", 1.0)
	ln(h(0.2, -7.4), h(0.2, -8.8), "gold", 0.9)
	# the iron mask: a frown of a face, the eyes dark slits in it
	poly([h(0.8, 0.2), h(3.8, 0.0), h(3.6, 2.4), h(2.4, 3.4), h(0.8, 3.0)], "mask")
	dln(h(1.8, 0.8), h(3.6, 0.8), "eye", 0.9)
	dln(h(2.4, 2.4), h(3.4, 2.2), dk("mask", 0.4), 0.5)


func weapon() -> void:
	var n := Vector2(sw.y, -sw.x)
	var e := int(p.get("echo", 0))
	var top := hand + sw * 10.0
	if e > 0 and not mono:
		for i in range(1, e + 1):
			var ec: Color = f.pal["plate"]
			ec.a = 0.4 / i
			for s in [-1, 1]:
				dot(hand + sw.rotated(deg_to_rad(s * i * 20.0)) * 10.0, 2.4, ec)
	ln(hand - sw * 3.0, top, "grip", 1.5)
	dot(hand - sw * 3.2, 0.9, "plate")
	# the head: a fat iron knob with six flanges
	for k in 3:
		var d := sw.rotated(deg_to_rad(-60.0 + k * 60.0))
		var q := n.rotated(deg_to_rad(-30.0 + k * 30.0))
		poly([top + d * 1.0 + q * 0.4, top + q * 3.6, top - d * 1.0 + q * 0.4], "plate")
		poly([top + d * 1.0 - q * 0.4, top - q * 3.6, top - d * 1.0 - q * 0.4], "plate")
	dot(top, 2.2, "plate")
	ddot(top - sw * 0.4 + n * 0.6, 0.8, "blade_hi")
	ln(top + sw * 1.8, top + sw * 3.6, "plate", 1.2)
	f._tip = f._tp(top + sw * 3.6)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var s := 0.2 if rear else 0.0
	ln(from, to, dk("plate2", s), arm_w)
	ln(from.lerp(to, 0.5), from.lerp(to, 0.95), dk("plate", s), arm_w + 0.3)
	dot(to, 1.8, dk("plate2", s))
	if not rear:
		poly([from + Vector2(-3.0, -1.4), from + Vector2(0.4, -2.8), from + Vector2(3.0, -0.8), from + Vector2(2.4, 2.2), from + Vector2(-2.6, 2.4)], "plate")
		dln(from + Vector2(-2.4, 0.4), from + Vector2(2.6, 0.2), "plate2", 0.6)
		dln(from + Vector2(-2.2, 1.6), from + Vector2(2.2, 1.4), "plate2", 0.6)


func mount_body() -> void:
	super()
	var gallop: bool = p.get("gallop", false)
	var dw := sin(f.t * 5.0) * 0.3 + (0.7 if gallop else 0.0)
	# the horse's lamellar coat: neck, barrel and rump, down to a ragged hem
	poly([Vector2(-13.4, -21.2), Vector2(-4, -24.6), Vector2(6, -24.6), Vector2(11.4, -21.6), Vector2(12.4, -15.0),
		Vector2(9, -13.0 - dw), Vector2(4, -13.8), Vector2(-1, -12.8 - dw), Vector2(-6, -13.8), Vector2(-10, -13.0 - dw), Vector2(-13.6, -14.6)], "barding")
	poly([Vector2(6, -22.6), Vector2(11, -32), Vector2(14.6, -31), Vector2(12.4, -19)], "barding")
	for i in 4:
		var y := -22.0 + i * 2.2
		dln(Vector2(-12.6, y + 0.6), Vector2(11.6, y), "plate2", 0.6)
	for i in 3:
		dln(Vector2(7.4 + i * 0.6, -23.0 - i * 2.6), Vector2(12.4 + i * 0.4, -21.8 - i * 2.8), "plate2", 0.5)
	dln(Vector2(-13.2, -14.4), Vector2(12.2, -15.0), "gold", 0.6)
	# the face plate, with a little spike
	poly([Vector2(11.4, -33.2), Vector2(15.2, -34.2), Vector2(19.4, -28.6), Vector2(17.6, -26.2), Vector2(13.2, -28.6)], "plate")
	dln(Vector2(12.6, -32.6), Vector2(18.6, -27.4), "rivet", 0.6)
	ln(Vector2(14.2, -33.4), Vector2(15.4, -36.0), "plate", 0.9)
	if not mono:
		dot(Vector2(16.0, -30.6), 0.6, Color(0.9, 0.2, 0.1))
