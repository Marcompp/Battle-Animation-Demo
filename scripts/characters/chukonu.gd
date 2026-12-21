extends "res://scripts/characters/gunner.gd"
## A chu-ko-nu crossbowwoman: hair in a bun with a red ribbon, a lacquered lamellar vest
## over red, and a repeating crossbow with its bolts in a box on top. Pose key "pump"
## (0 to 1) hauls the lever back, which spans the string and drops the next bolt in.


func _init() -> void:
	arm_w = 2.2
	leg_w = 2.5
	waist = 2.4
	chest = 3.0


func poses() -> Dictionary:
	var q := gun_poses(true)
	q["idle"] = {"lean": 3, "crouch": 1, "stance": 5, "arm": 50, "sword": -10}
	q["ready"] = {"lean": 6, "crouch": 2, "stance": 7, "arm": 22, "sword": 0, "pump": 0.0}
	q["aim"] = {"lean": -1, "crouch": 3, "stance": 8, "arm": 8, "sword": 0, "ext": 0.5}
	q["crit_ready"] = {"lean": 0, "crouch": 1, "stance": 5, "arm": -24, "sword": -40}
	return q


## The rear hand is on the lever, all the way back when "pump" is 1.
func _skeleton() -> void:
	super()
	var n := Vector2(sw.y, -sw.x)
	var k := float(p.get("pump", 0.0))
	back = hand + sw * (4.0 - k * 6.0) + n * (4.4 + k * 1.2)


func behind() -> void:
	# the bun and its ribbon tails
	dot(h(-2.2, -2.6), 1.9, "hair")
	ribbon([h(-3.0, -2.4), h(-5.2 - hf * 0.4, -0.6), h(-6.6 - hf * 0.8, 1.6)], "band", 1.1, 0.5)


func torso() -> void:
	trunk("tunic")
	poly([b(-chest + 0.2, 7.6), b(chest - 0.4, 7.4), b(waist, 1.2), b(-waist, 1.2)], "coat")
	for r in 3:
		for i in 3:
			ddot(b(-1.6 + i * 1.5 + (r % 2) * 0.6, 6.2 - r * 1.8), 0.6, "gold")
	ln(b(-waist, 0.6), b(waist, 0.6), "belt", 1.2)
	poly([b(-waist, 0.2), b(waist, 0.2), b(waist + 1.4, -3.6), b(-waist - 0.8, -3.4)], "tunic2")


func face() -> void:
	skull()
	eye()
	poly([h(-3.2, 1.4), h(-3.4, -1.8), h(-1.6, -3.4), h(1.6, -3.4), h(3.2, -1.6), h(1.2, -2.0), h(-1.0, -1.4), h(-1.6, 1.4)], "hair")
	dln(h(-2.6, -3.2), h(-1.0, -3.6), "band", 0.8)


func weapon() -> void:
	var n := Vector2(sw.y, -sw.x)
	var k := float(p.get("pump", 0.0))
	var at := hand - sw * float(p.get("recoil", 0.0)) * 1.0
	# the stock under the forearm, and the tiller out in front
	poly([at + n * 0.8 - sw * 4.6, at + n * 0.8 + sw * 9.0, at - n * 0.6 + sw * 9.0, at - n * 1.6 - sw * 4.0], "grip")
	# the prod, crosswise at the front, and its string drawn back to the box
	var pr := at + sw * 8.4
	ln(pr - sw * 0.6 + n * 5.6, pr, "grip", 1.1)
	ln(pr, pr - sw * 0.6 - n * 5.6, "grip", 1.1)
	var nut := at + sw * (5.4 - (1.0 - k) * 0.0) + n * 1.0
	dln(pr - sw * 0.6 + n * 5.6, nut, "rope", 0.5)
	dln(pr - sw * 0.6 - n * 5.6, nut, "rope", 0.5)
	# the magazine on top, bolts showing
	poly([at + n * 0.8 + sw * 0.6, at + n * 0.8 + sw * 7.0, at + n * 3.4 + sw * 6.4, at + n * 3.4 + sw * 0.8], "coat")
	for i in 3:
		dln(at + n * (3.4 + i * 0.4) + sw * (1.4 + i * 1.4), at + n * (4.4 + i * 0.4) + sw * (1.8 + i * 1.4), "blade", 0.5)
	# the lever, from its pivot at the front of the box to the rear hand
	ln(at + n * 1.4 + sw * 6.6, back, "gold", 0.9)
	f._tip = f._tp(at + sw * 9.4 + n * 1.2)
	if k < 0.3:
		dln(at + n * 1.2 + sw * 6.0, at + n * 1.2 + sw * 9.6, "blade", 0.6)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	ln(from, to, dk("tunic", 0.18) if rear else "tunic", arm_w)
	ln(from.lerp(to, 0.7), to, dk("coat", 0.18) if rear else "coat", arm_w + 0.3)
	dot(to, 1.4, dk("skin", 0.15) if rear else "skin")
