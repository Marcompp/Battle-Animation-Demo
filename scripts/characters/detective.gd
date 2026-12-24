extends "res://scripts/characters/gunner.gd"
## A detective: a checked cap with flaps, a long tan coat with a short cape over the
## shoulders, a pipe, a snub revolver in the front hand and a magnifying glass in the
## rear one. Pose key "lens" holds the glass up to the eye.


func _init() -> void:
	arm_w = 2.2
	leg_w = 2.5
	waist = 2.6
	chest = 3.0
	arm2_rest = 110


func poses() -> Dictionary:
	var q := gun_poses(false)
	q["aim"] = {"lean": -1, "crouch": 1, "stance": 6, "arm": 0, "sword": 0, "ext": 1.4}
	return q


func _skeleton() -> void:
	super()
	if p.get("lens", false):
		back = head + fwd * 3.6 + up * 0.2


func behind() -> void:
	# the coat's tails
	poly([b(-waist, 1.0), b(waist, 1.0), b(waist + 2.0, -7.2), b(-waist - 1.6 - hf * 0.5, -6.8)], dk("coat", 0.12))


func torso() -> void:
	trunk("coat")
	# the cape over the shoulders
	poly([b(-chest - 0.8, 8.6), b(chest + 0.8, 8.6), b(chest + 1.6, 4.6), b(-chest - 1.6 - hf * 0.3, 4.4)], "cape")
	dln(b(-chest - 1.0, 5.6), b(chest + 1.2, 5.6), dk("cape", 0.25), 0.5)
	ln(b(-waist, 1.0), b(waist, 1.0), "belt", 1.0)


func face() -> void:
	skull()
	eye()
	poly([h(-3.2, 1.2), h(-3.4, -1.2), h(-1.2, -1.4), h(-0.8, 1.0)], "hair")
	# the cap: two peaks and the flaps
	poly([h(-3.6, -1.0), h(-3.2, -3.4), h(0.0, -4.4), h(3.2, -3.4), h(3.6, -1.0)], "hat")
	poly([h(3.0, -1.4), h(5.2, -1.0), h(3.4, -0.4)], "hat")
	poly([h(-3.0, -1.4), h(-5.0, -0.8), h(-3.4, -0.2)], "hat")
	for i in 3:
		dln(h(-2.6 + i * 2.0, -3.6), h(-2.2 + i * 2.0, -1.2), dk("hat", 0.3), 0.5)
	dln(h(-1.6, -1.4), h(-1.6, 1.6), "hat", 1.0)  # the ear flap
	# the pipe
	dln(h(2.4, 2.0), h(4.4, 2.6), "grip", 0.7)
	ddot(h(4.6, 2.0), 0.8, "grip")


func weapon() -> void:
	var mz := pistol(4.0, "blade", "grip")
	dot(hand + (mz - hand) * 0.45 + Vector2(sw.y, -sw.x) * 1.2, 1.0, "blade")  # the cylinder
	flash_at(mz)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	ln(from, to, dk("coat", 0.18) if rear else "coat", arm_w)
	dot(to, 1.3, dk("skin", 0.15) if rear else "skin")
	if rear:
		# the magnifying glass
		var up2 := Vector2(0.4, -1).normalized()
		ln(to, to + up2 * 2.4, "grip", 0.8)
		dot(to + up2 * 4.2, 2.0, "gold")
		dot(to + up2 * 4.2, 1.4, Color(0.75, 0.9, 1.0, 0.9))
		ddot(to + up2 * 4.2 + Vector2(-0.5, -0.5), 0.4, Color.WHITE)
