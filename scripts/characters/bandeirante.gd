extends "res://scripts/characters/gunner.gd"
## A bandeirante: a wide slouch hat, a beard, a quilted cotton gambeson down to the
## thigh, tall boots, a matchlock arquebus with its slow match glowing ("match"), and a
## machete for clearing the way, out with pose key "machete".


func _init() -> void:
	arm_w = 2.6
	leg_w = 2.8
	waist = 3.0
	chest = 3.5


func poses() -> Dictionary:
	var q := gun_poses(true)
	q["windup"] = {"lean": -8, "crouch": 2, "stance": 8, "arm": -120, "sword": -150, "machete": true}
	q["slash"] = {"lean": 28, "crouch": 5, "stance": 11, "arm": 40, "sword": 62, "machete": true}
	q["slash_up"] = {"lean": -4, "crouch": 1, "stance": 8, "arm": -55, "sword": -75, "machete": true}
	q["lowwind"] = {"lean": 20, "crouch": 5, "stance": 10, "arm": 110, "sword": 150, "machete": true}
	return q


func _skeleton() -> void:
	super()
	if not p.get("machete", false):
		both_hands(4.0, 10.0)


func behind() -> void:
	if p.get("machete", false):
		ln(b(-3.8, 0.4), b(2.0, 11.4), "grip", 1.8)


func foot(k: Vector2, ft: Vector2, rear: bool) -> void:
	ln(k.lerp(ft, 0.1), ft + Vector2(0, -1.2), dk("boots", 0.2) if rear else "boots", leg_w + 0.5)
	shoe(k, ft, rear, "boots")


func torso() -> void:
	# the gambeson, quilted in rows, past the hips
	poly([b(-chest, 7.6), b(-chest + 1.0, 8.8), b(chest - 1.0, 8.8), b(chest, 7.4), b(waist + 0.8, -3.0), b(-waist - 1.0, -3.0)], "coat")
	for i in 5:
		dln(b(-chest + 0.4, 7.0 - i * 2.0), b(chest - 0.4, 7.0 - i * 2.0), dk("coat", 0.2), 0.5)
	dln(b(0.0, 8.6), b(0.4, -2.8), dk("coat", 0.25), 0.5)
	ln(b(-waist - 0.2, 0.8), b(waist + 0.4, 0.8), "belt", 1.4)
	# the powder flask on its cord
	ln(b(chest - 0.8, 7.6), b(waist + 0.6, 1.4), "belt", 0.6)
	dot(b(waist + 0.8, 0.6), 1.1, "gold")


func face() -> void:
	skull()
	eye()
	poly([h(-0.6, 0.6), h(3.2, 0.6), h(3.0, 2.6), h(1.2, 4.2), h(-0.6, 3.0)], "hair")  # beard
	dln(h(1.6, 1.4), h(3.0, 1.4), dk("hair", 0.3), 0.6)
	poly([h(-3.2, 1.0), h(-3.4, -1.6), h(-1.4, -2.4), h(-0.8, 0.4)], "hair")
	brim_hat("hat", "band", 6.2, 2.8, 0.4)
	# the brim slouches at the back
	poly([h(-6.2, -2.0), h(-4.0, -1.4), h(-6.6, -0.6)], "hat")


func weapon() -> void:
	if p.get("machete", false):
		ln(hand - sw * 1.2, hand + sw * 1.2, "grip", 1.5)
		blade(hand + sw * 1.2, sw, 9.0, 2.0, 0.8)
		f._tip = f._tp(hand + sw * 10.0)
		return
	var mz := long_gun(17.0, "grip", "blade", 1.6)
	var n := Vector2(sw.y, -sw.x)
	# the serpentine and its match, glowing at the end
	var m := hand + sw * 1.4 + n * 1.4
	dln(hand + sw * 0.2 - n * 0.6, m, "blade", 0.6)
	if p.get("match", false) or p.has("flash") or sw.y > -0.5:
		ddot(m, 0.6, Color(1.0, 0.5, 0.15))
	flash_at(mz)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	ln(from, to, dk("coat", 0.18) if rear else "coat", arm_w)
	dot(to, 1.5, dk("skin", 0.15) if rear else "skin")
