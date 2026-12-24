extends "res://scripts/characters/character.gd"
## A demon rider: crimson skin, two great black horns swept back, burning eyes and a mane of
## black hair, bare-chested under one spiked black pauldron, a chain for a belt. He rides a
## thestral, the skeletal winged horse, and swings a two-headed black axe whose edges glow.


func _init() -> void:
	mount = "horse"
	arm_w = 2.8
	chest = 3.8
	waist = 3.0
	arm2_rest = 65


func poses() -> Dictionary:
	return {
		"idle": {"arm": 55, "sword": -60},
		"ready": {"arm": 30, "sword": -40},
		"crit_ready": {"arm": -70, "sword": -110},
	}


func behind() -> void:
	# the mane, flickering back like smoke
	var s := sin(f.t * 5.0) * 0.6
	poly([h(-1.0, -2.6), h(-5.6 - hf * 0.6, -1.4 + s), h(-7.6 - hf, 2.4 - s), h(-5.4 - hf * 0.8, 4.6 + s), h(-2.0, 3.4)], "hair")


func seat() -> void:
	var knee := hip + Vector2(4.5, 1.5)
	var ft := hip + Vector2(3.5, 7.5)
	ln(hip, knee, "pants", leg_w)
	ln(knee, ft, "pants", leg_w - 0.2)
	shoe(knee, ft + Vector2(0, 1), false, "boots")
	ddot(knee + Vector2(0.6, -0.4), 0.8, "iron")


func torso() -> void:
	trunk("skin")
	# a hard chest and belly, scarred
	dln(b(0.4, 7.0), b(0.6, 1.0), dk("skin", 0.3), 0.6)
	dln(b(-2.4, 5.0), b(chest - 0.6, 5.2), dk("skin", 0.3), 0.5)
	dln(b(-1.4, 3.0), b(1.0, 6.0), dk("skin", 0.25), 0.4)
	# a chain belt and a loincloth flap
	ln(b(-waist, 0.6), b(waist, 0.6), "iron", 1.3)
	for i in 4:
		ddot(b(-waist + 0.8 + i * 1.6, 0.6), 0.45, "chain")
	poly([b(0.4, 0.2), b(2.8, 0.2), b(2.4, -3.2), b(0.8, -3.0)], "pants")


func face() -> void:
	skull()
	# horns: from the temples, back and then curving up
	var hn := [h(-0.4, -2.6), h(-3.2, -4.8), h(-5.8, -5.0), h(-7.2, -7.4), h(-6.8, -9.6)]
	ribbon(hn, "horn", 2.0, 0.6)
	dln(hn[0], hn[2], dk("horn", -0.3), 0.4)
	# a heavy brow and burning eyes, a fang
	poly([h(0.4, -2.0), h(3.4, -1.6), h(3.4, -0.6), h(0.6, -0.8)], dk("skin", 0.25))
	dln(h(1.6, -0.3), h(3.0, -0.4), "eye", 1.0)
	if not mono:
		dot(h(2.4, -0.3), 1.2, Color(1.0, 0.6, 0.1, 0.25))
	dpoly([h(2.4, 1.6), h(3.0, 1.6), h(2.7, 2.6)], "fang")


func weapon() -> void:
	var n := Vector2(sw.y, -sw.x) * (-1.0 if p.get("upflip", false) else 1.0)  # (turned round on the upswing, so the edge leads)
	var e := int(p.get("echo", 0))
	var top := hand + sw * 9.0
	if e > 0 and not mono:
		for i in range(1, e + 1):
			var ec: Color = f.pal["glow"]
			ec.a = 0.3 / i
			for s in [-1, 1]:
				var d2 := sw.rotated(deg_to_rad(s * i * 18.0))
				dot(hand + d2 * 9.0 + Vector2(d2.y, -d2.x) * -3.0, 3.0, ec)
	ln(hand - sw * 5.0, top + sw * 2.0, "grip", 1.4)
	ln(hand - sw * 5.0, hand - sw * 6.0, "iron", 1.6)
	# two crescent heads, the front one bigger, edges glowing
	var front_edge := [top - n * 0.6 + sw * 1.4, top - n * 3.6 + sw * 3.6, top - n * 6.0 + sw * 1.0, top - n * 5.6 - sw * 3.2, top - n * 3.4 - sw * 2.6, top - n * 0.6 - sw * 1.4]
	poly(front_edge, "blade")
	dln(front_edge[1], front_edge[2], "glow", 0.9)
	dln(front_edge[2], front_edge[3], "glow", 0.9)
	poly([top + n * 0.6 + sw * 1.0, top + n * 3.6 + sw * 2.2, top + n * 3.8 - sw * 2.0, top + n * 0.6 - sw * 1.0], "blade")
	dln(top + n * 3.6 + sw * 2.2, top + n * 3.8 - sw * 2.0, "glow", 0.7)
	poly([top + sw * 2.0 - n * 0.6, top + sw * 4.4, top + sw * 2.0 + n * 0.6], "iron")
	f._tip = f._tp(top - n * 6.0 + sw * 1.0)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	ln(from, to, dk("skin", 0.2) if rear else "skin", arm_w)
	ln(from.lerp(to, 0.7), from.lerp(to, 0.95), dk("iron", 0.2) if rear else "iron", arm_w + 0.3)
	dot(to, 1.7, dk("skin", 0.3) if rear else dk("skin", 0.1))
	if not rear:
		# the spiked pauldron
		poly([from + Vector2(-3.0, -0.8), from + Vector2(-0.4, -3.0), from + Vector2(3.0, -1.4), from + Vector2(2.4, 2.0), from + Vector2(-2.6, 2.0)], "iron")
		poly([from + Vector2(-1.0, -2.4), from + Vector2(-1.6, -5.6), from + Vector2(0.6, -2.8)], "horn")
		poly([from + Vector2(1.4, -2.0), from + Vector2(2.8, -4.6), from + Vector2(2.6, -1.4)], "horn")
