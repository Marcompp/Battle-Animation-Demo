extends "res://scripts/characters/character.gd"
## A stratioti, a light horseman from the Balkan hills hired out for raids: a tall felt
## hat, a thick moustache, a mail shirt under a short cloak thrown over one shoulder, a
## small round shield on the rear arm, a curved sabre in its scabbard, and a long light
## lance with a forked pennant below the point, on a dappled grey horse.


func _init() -> void:
	mount = "horse"
	arm_w = 2.4
	chest = 3.3
	waist = 2.8
	arm2_rest = 70


func poses() -> Dictionary:
	return {
		"idle": {"arm": 70, "sword": -84},
		"ready": {"arm": 34, "sword": -16},
		"crit_ready": {"arm": -36, "sword": -96},
		# the lance couched under the arm, level, for the charge
		"charge": {"lean": 14, "arm": 32, "sword": 2, "hair": 6},
	}


func behind() -> void:
	# the cloak, off the rear shoulder and out behind
	var s := sin(f.t * 2.8) * 0.6
	var w := hf * 0.8
	poly([b(-1.0, 8.6), b(-3.4, 7.6), Vector2(hip.x - 5.6 - w * 0.6, hip.y + 1.6), Vector2(hip.x - 8.6 - w * 1.2, hip.y + 4.4 + s), Vector2(hip.x - 4.8 - w * 0.8, hip.y + 5.0 - s), b(-2.0, 1.0)], "cloak")
	dln(b(-2.6, 6.6), Vector2(hip.x - 7.4 - w, hip.y + 3.8 + s), dk("cloak", 0.25), 0.7)
	# the sabre's scabbard down the horse's flank
	ln(hip + Vector2(-2.0, 1.0), hip + Vector2(-8.6, 6.8), "scab", 1.4)
	dln(hip + Vector2(-2.6, 1.4), hip + Vector2(-3.4, 2.2), "gold", 1.2)
	ln(hip + Vector2(-2.0, 1.0), hip + Vector2(-0.4, -0.6), "grip", 1.0)


func torso() -> void:
	trunk("mail")
	for i in 4:
		var y := 1.2 + i * 1.8
		for k in 4:
			ddot(b(-chest + 1.0 + k * (chest * 2.0 - 2.0) / 3.0 + (i % 2) * 0.6, y), 0.35, "mail2")
	ln(b(-waist - 0.2, 0.8), b(waist + 0.2, 0.8), "belt", 1.4)
	ddot(b(0.8, 0.8), 0.7, "gold")
	# the cloak's fall over the near shoulder, pinned
	dpoly([b(-chest, 8.6), b(chest - 0.8, 8.6), b(0.6, 6.8), b(-chest, 6.0)], "cloak")
	ddot(b(1.0, 7.6), 0.7, "gold")


func seat() -> void:
	var knee := hip + Vector2(4.5, 1.5)
	var ft := hip + Vector2(3.5, 7.5)
	ln(hip, knee, "pants", 2.6)
	ln(knee, ft, "pants", 2.3)
	ln(knee.lerp(ft, 0.4), ft, "boots", 2.6)
	shoe(knee, ft + Vector2(0, 1), false, "boots")


func face() -> void:
	skull()
	eye()
	dln(h(1.0, -1.5), h(3.0, -1.1), dk("hair", 0.1), 0.7)
	# the moustache, long and drooping
	poly([h(1.2, 1.2), h(3.4, 1.0), h(3.6, 2.8), h(2.8, 2.0), h(1.6, 2.0)], "hair")
	poly([h(-3.2, 1.0), h(-3.4, -1.4), h(-1.4, -2.2), h(-0.8, 0.6)], "hair")
	# the tall felt hat, a little wider at the top, with a fur band
	poly([h(-2.8, -1.6), h(3.0, -1.8), h(3.5, -8.4), h(-3.1, -8.2)], "hat")
	dln(h(2.0, -2.6), h(2.4, -7.8), dk("hat", 0.2), 0.6)
	ln(h(-3.0, -2.0), h(3.2, -2.2), "fur", 1.6)


func weapon() -> void:
	if p.get("noweapon", false):
		return  # thrown (_javelin): the hands are empty
	var n := Vector2(sw.y, -sw.x)
	var tip := hand + sw * 24.0
	ln(hand - sw * 8.0, tip, "grip", 1.1)
	ln(hand - sw * 1.4, hand + sw * 1.4, dk("grip", 0.3), 1.6)
	poly([tip + n * 1.0, tip + sw * 5.0, tip - n * 1.0], "blade")
	dln(tip + sw * 0.4, tip + sw * 4.4, "blade_hi", 0.5)
	# the pennant, forked, streaming back from just under the point
	var s := sin(f.t * 8.0) * 0.6
	var w := 1.0 + hf * 0.25
	var a := tip - sw * 0.6
	var b2 := tip - sw * 4.0
	var back := -sw * (5.0 + hf * 0.6)
	poly([a, a + back * w + n * (0.8 + s), b2 + back * 0.5 * w + n * (1.2 - s), b2 + back * w + n * (2.6 + s), b2], "flag")
	dln(a + back * 0.2, b2 + back * 0.4, "flag2", 0.6)
	f._tip = f._tp(tip + sw * 5.0)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var s := 0.18 if rear else 0.0
	ln(from, to, dk("mail", s), arm_w)
	dot(to, 1.5, dk("skin", 0.15 + s))
	if rear:
		# the round shield on the forearm
		var m := from.lerp(to, 0.7)
		dot(m, 3.6, dk("shield", 0.1))
		dot(m, 2.6, "shield")
		ddot(m, 0.9, "gold")
		dln(m + Vector2(-2.6, 0), m + Vector2(2.6, 0), dk("shield", 0.35), 0.5)
