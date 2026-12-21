extends "res://scripts/characters/character.gd"
## A pegasus sage: a woman in a sky-blue robe with a white mantle, a copper ponytail, a silver
## feather behind each ear, and a staff topped with a pair of little silver wings round a
## storm-blue orb. She rides a white pegasus (winged in the roster).


func _init() -> void:
	mount = "horse"
	arm_w = 2.0
	chest = 2.8
	waist = 2.4
	arm2_rest = 110


func poses() -> Dictionary:
	return {
		"idle": {"arm": 60, "sword": -76},
		"ready": {"arm": 36, "sword": -64},
		"cast": {"arm": -6, "sword": -24, "arm2": 150},
		"cast_up": {"arm": -70, "sword": -94, "arm2": 150},
		"crit_ready": {"arm": -60, "sword": -90, "arm2": 160},
	}


func behind() -> void:
	var s := sin(f.t * 2.8) * 0.6
	ribbon([h(-2.4, -2.2), h(-5.0 - hf * 0.5, -1.2 + s), h(-7.4 - hf * 1.0, 2.2 - s), h(-8.6 - hf * 1.5, 6.4 + s)], "hair", 2.6, 1.0)
	# the mantle, out behind
	poly([b(0.6, 8.6), b(-3.2, 7.8), Vector2(hip.x - 5.0 - hf * 0.6, hip.y + 2.4), Vector2(hip.x - 8.6 - hf * 1.3, hip.y + 5.4 + s), Vector2(hip.x - 3.0 - hf * 0.5, hip.y + 4.4), hip + Vector2(-0.4, 1.0)], "mantle")


func torso() -> void:
	trunk("tunic")
	poly([b(-chest, 7.4), b(-chest + 1.0, 8.6), b(chest - 1.0, 8.6), b(chest, 7.2), b(1.0, 5.2), b(-1.4, 5.4)], "mantle")
	ln(b(-waist, 1.0), b(waist, 1.0), "belt", 0.9)
	ddot(b(0.8, 1.0), 0.7, "orb")


func seat() -> void:
	var knee := hip + Vector2(4.5, 1.5)
	var ft := hip + Vector2(3.5, 7.5)
	# the robe parted over the leg
	poly([b(-waist, 1.0), b(waist, 1.0), knee + Vector2(1.6, 0.4), knee + Vector2(1.0, 4.4), hip + Vector2(-4.0 - hf * 0.5, 6.0)], "tunic")
	dln(knee + Vector2(1.6, 0.4), knee + Vector2(1.0, 4.4), "silver", 0.5)
	ln(knee + Vector2(0.4, 2.0), ft, "boots", 2.1)
	shoe(knee, ft + Vector2(0, 1), false, "boots")


func face() -> void:
	skull()
	eye()
	dln(h(2.4, 2.0), h(3.2, 1.8), "lip", 0.6)
	poly([h(-3.2, 1.4), h(-3.4, -1.6), h(-1.2, -3.6), h(2.4, -3.2), h(3.6, -1.0), h(1.8, -2.0), h(-0.6, -1.4), h(-1.8, 2.0)], "hair")
	# the feather behind the ear
	poly([h(-1.4, 0.0), h(-5.0 - hf * 0.3, -4.2), h(-3.8, -4.8), h(-0.6, -0.8)], "silver")


func weapon() -> void:
	var n := Vector2(sw.y, -sw.x)
	var top := hand + sw * 8.0
	ln(hand - sw * 9.0, top, "grip", 1.1)
	dot(hand - sw * 9.0, 0.7, "silver")
	# two little wings round the orb
	for s in [-1.0, 1.0]:
		var o: Vector2 = n * s
		poly([top + o * 0.6, top + o * 3.4 - sw * 1.0, top + o * 4.0 + sw * 1.4, top + o * 1.2 + sw * 1.6], "silver")
		dln(top + o * 1.2, top + o * 3.6, dk("silver", 0.3), 0.4)
	dot(top + sw * 1.6, 1.6, "orb")
	ddot(top + sw * 1.2 + n * 0.5, 0.5, Color(1, 1, 1))
	f._tip = f._tp(top + sw * 1.6)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var s := 0.15 if rear else 0.0
	ln(from, to, dk("tunic", s), arm_w + 0.3)
	ln(from.lerp(to, 0.8), to, dk("silver", s), arm_w + 0.4)
	dot(to, 1.3, dk("skin", 0.1 + s))
