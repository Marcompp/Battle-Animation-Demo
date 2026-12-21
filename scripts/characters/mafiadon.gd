extends "res://scripts/characters/gunner.gd"
## A mob boss: a white fedora, a black double-breasted suit with a red carnation, a
## gold ring, a heavy jaw and a drum-fed submachine gun held at the hip.


func _init() -> void:
	arm_w = 2.6
	leg_w = 2.8
	waist = 3.4
	chest = 3.6


func poses() -> Dictionary:
	var q := gun_poses(true)
	q["aim"] = {"lean": -6, "crouch": 3, "stance": 8, "arm": 30, "sword": 0}
	q["ready"] = {"lean": 2, "crouch": 2, "stance": 7, "arm": 40, "sword": 10}
	q["idle"] = {"lean": 0, "crouch": 1, "stance": 5, "arm": 70, "sword": 40}
	return q


func _skeleton() -> void:
	super()
	both_hands(3.0, 7.0)


func torso() -> void:
	trunk("coat")
	poly([b(waist, 0.4), b(-waist, 0.4), b(-waist - 0.2, -1.4), b(waist + 0.2, -1.4)], "coat")
	# lapels, white tie on black, a red carnation
	poly([b(-0.2, 8.4), b(1.8, 8.4), b(0.8, 4.0)], "tunic")
	ln(b(0.8, 8.2), b(0.8, 4.6), "band", 0.8)
	for i in 2:
		for j in 2:
			ddot(b(-1.0 + i * 2.4, 3.6 - j * 1.8), 0.45, "gold")
	ddot(b(-2.0, 7.4), 0.9, "rose")


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var q: Variant = dk("coat", 0.2) if rear else "coat"
	ln(hip, k, q, leg_w + 0.2)
	ln(k, ft + Vector2(0, -1), q, leg_w)
	shoe(k, ft, rear, "boots")


func face() -> void:
	skull()
	eye()
	# a heavy jaw, jowls and greying temples
	poly([h(-0.6, 1.2), h(3.2, 1.0), h(3.0, 2.8), h(0.6, 3.6)], "skin")
	dln(h(1.6, 2.2), h(2.8, 2.0), dk("skin", 0.35), 0.5)
	dln(h(1.2, 1.0), h(2.8, 0.9), "hair", 0.7)
	poly([h(-3.2, 1.0), h(-3.4, -1.4), h(-1.2, -1.6), h(-0.8, 1.0)], "hair")
	brim_hat("hat", "band", 5.0, 2.8, 0.8)


func weapon() -> void:
	var mz := long_gun(12.0, "grip", "blade", 1.6)
	var n := Vector2(sw.y, -sw.x)
	# the drum magazine under it, the fore-grip in front
	dot(hand + sw * 3.0 - n * 2.2, 2.2, "iron")
	ddot(hand + sw * 3.0 - n * 2.2, 0.8, dk("iron", -0.4))
	for i in 4:
		dln(hand + sw * (6.0 + i * 1.3) + n * 1.2, hand + sw * (6.0 + i * 1.3) + n * 0.2, "iron", 0.5)
	flash_at(mz)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	ln(from, to, dk("coat", 0.18) if rear else "coat", arm_w)
	dot(to, 1.6, dk("skin", 0.15) if rear else "skin")
	if not rear:
		ddot(to + Vector2(0.4, -0.6), 0.55, "gold")  # the ring
