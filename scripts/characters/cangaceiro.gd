extends "res://scripts/characters/gunner.gd"
## A cangaceiro: the leather half-moon hat turned up at the front, stamped with a star,
## cartridge belts crossed over the chest, a leather jerkin and a lever rifle; a long
## knife rides at the belt and comes out with pose key "knife" (the rifle slung).


func _init() -> void:
	arm_w = 2.3
	leg_w = 2.6
	waist = 2.6
	chest = 3.2


func poses() -> Dictionary:
	var q := gun_poses(true)
	q["slash"] = {"lean": 26, "crouch": 4, "stance": 11, "arm": 20, "sword": 10, "knife": true}
	q["thrust"] = {"lean": 26, "crouch": 4, "stance": 13, "arm": 4, "sword": 0, "knife": true, "ext": 1.5}
	q["windup"] = {"lean": -6, "crouch": 2, "stance": 8, "arm": -100, "sword": -130, "knife": true}
	return q


func _skeleton() -> void:
	super()
	if not p.get("knife", false):
		both_hands(3.0, 9.0)


func behind() -> void:
	if p.get("knife", false):
		# the rifle slung across the back
		ln(b(-3.6, 0.6), b(1.8, 11.0), "grip", 1.6)
		dln(b(-3.0, 1.6), b(2.2, 11.6), "blade", 0.6)


func torso() -> void:
	trunk("coat")
	# the cartridge belts, crossed
	ln(b(-chest + 0.4, 8.0), b(waist - 0.2, 0.8), "belt", 1.3)
	ln(b(chest - 0.4, 8.0), b(-waist + 0.2, 0.8), "belt", 1.3)
	for i in 5:
		ddot(b(-chest + 0.9 + i * 1.2, 7.0 - i * 1.4), 0.45, "gold")
		ddot(b(chest - 0.9 - i * 1.2, 7.0 - i * 1.4), 0.45, "gold")
	ln(b(-waist, 0.4), b(waist, 0.4), "belt", 1.6)
	dot(b(waist - 0.6, 0.4), 0.8, "gold")
	if not p.get("knife", false):
		# the knife in its sheath at the hip
		ln(b(waist - 1.0, 0.0), b(waist + 2.6, -4.0), "belt", 1.1)
	dln(b(-0.4, 8.0), b(0.4, 1.4), "tunic", 0.6)


func face() -> void:
	skull()
	eye()
	dln(h(1.0, 1.6), h(3.0, 1.4), "hair", 0.9)  # moustache
	poly([h(-3.0, 1.6), h(-3.4, -1.2), h(-1.0, -2.6), h(-0.8, 0.6)], "hair")
	# the half-moon hat: a brim folded up in front and behind, the star on it
	poly([h(-5.6, -1.0), h(-4.0, -2.4), h(0.0, -3.0), h(4.0, -2.4), h(5.6, -1.0), h(5.0, -3.8), h(2.6, -5.6), h(0.0, -6.0), h(-2.6, -5.6), h(-5.0, -3.8)], "hat")
	dln(h(-5.0, -1.6), h(5.0, -1.6), dk("hat", 0.3), 0.6)
	var c0 := h(0.2, -4.2)
	var pts: Array = []
	for i in 10:
		pts.append(c0 + Vector2.from_angle(-PI / 2.0 + i * TAU / 10.0) * (1.3 if i % 2 == 0 else 0.6))
	dpoly(pts, "gold")


func weapon() -> void:
	if p.get("knife", false):
		ln(hand - sw * 1.2, hand + sw * 1.4, "grip", 1.4)
		blade(hand + sw * 1.4, sw, 8.0, 1.2, -0.6)
		f._tip = f._tp(hand + sw * 9.4)
		return
	var mz := long_gun(14.0, "grip", "blade")
	# the lever loop under the grip
	var n := Vector2(sw.y, -sw.x)
	dln(hand - n * 1.2, hand - n * 2.4 + sw * 1.6, "blade", 0.6)
	flash_at(mz)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	ln(from, to, dk("coat", 0.18) if rear else "coat", arm_w)
	dot(to, 1.4, dk("skin", 0.15) if rear else "skin")
