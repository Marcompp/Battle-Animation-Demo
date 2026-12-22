extends "res://scripts/characters/character.gd"
## A leprechaun: a little old man with a bushy red beard, a tall green hat with a gold
## buckle, a green tailcoat over a gold waistcoat, white stockings, buckled shoes, a clay
## pipe in his teeth, and a knobbly blackthorn shillelagh.


func _init() -> void:
	arm_w = 2.0
	leg_w = 2.2
	waist = 2.6
	chest = 3.0
	arm_len = 5.6
	arm2_rest = 130


func poses() -> Dictionary:
	return {
		"idle": {"lean": 4, "crouch": 1, "stance": 5, "arm": 50, "sword": -70},
		"ready": {"lean": 12, "crouch": 3, "stance": 8, "arm": 20, "sword": -60, "nod": -6},
		"crit_ready": {"lean": -4, "crouch": 1, "stance": 6, "arm": -90, "arm2": -150, "sword": -100},
	}


func behind() -> void:
	# the coat's tails
	var s := sin(f.t * 4.0) * 0.3
	poly([b(-chest + 0.4, 2.0), b(-waist + 0.6, -1.0), b(-waist - 1.2 - hf * 0.4, -4.4 + s), b(-waist + 1.2 - hf * 0.2, -4.0), b(0.0, 1.0)], dk("coat", 0.2))


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	# green breeches to the knee, white stockings below
	ln(hip, k, dk("pants", 0.2) if rear else "pants", leg_w + 0.4)
	ln(k, ft + Vector2(0, -1), dk("stocking", 0.15) if rear else "stocking", leg_w - 0.2)
	foot(k, ft, rear)


func foot(k: Vector2, ft: Vector2, rear: bool) -> void:
	shoe(k, ft, rear, "boots")
	ddot(ft + Vector2(0.6, -1.4), 0.6, "gold")


func torso() -> void:
	trunk("coat")
	poly([b(-0.6, 8.0), b(chest - 0.6, 8.0), b(waist - 0.4, 0.6), b(-0.2, 0.6)], "vest")
	for i in 3:
		ddot(b(0.6, 6.4 - i * 2.0), 0.4, "gold")
	ln(b(-waist, 1.0), b(waist, 1.0), "belt", 1.1)
	poly([b(0.6, 1.6), b(1.8, 1.6), b(1.8, 0.4), b(0.6, 0.4)], "gold")


func face() -> void:
	skull()
	# a red nose, a merry eye, and a great red beard and side-whiskers
	dot(h(3.0, 0.4), 0.9, dk("skin", 0.1))
	ddot(h(3.0, 0.4), 0.6, "nose")
	ddot(h(1.6, -0.6), 0.55, "eye")
	dln(h(0.8, -1.5), h(2.4, -1.4), "beard", 0.6)
	poly([h(-2.4, -0.6), h(-1.2, 0.6), h(0.6, 1.2), h(3.4, 1.0), h(3.2, 3.4), h(1.6, 5.4), h(-0.2, 5.0), h(-2.0, 3.0)], "beard")
	dln(h(0.0, 2.6), h(1.0, 4.4), dk("beard", 0.25), 0.4)
	# the clay pipe
	dln(h(2.6, 1.8), h(5.0, 2.4), "pipe", 0.6)
	ddot(h(5.2, 2.0), 0.7, "pipe")
	# the tall hat with a buckle, its brim tipped forward
	poly([h(-3.8, -1.8), h(4.0, -2.2), h(4.0, -1.4), h(-3.8, -1.0)], "hat")
	poly([h(-2.4, -1.8), h(-2.8, -7.6), h(2.6, -8.0), h(2.8, -2.0)], "hat")
	poly([h(-2.4, -3.0), h(2.7, -3.2), h(2.7, -2.0), h(-2.4, -1.8)], "band")
	dpoly([h(-0.4, -3.2), h(1.2, -3.3), h(1.2, -1.9), h(-0.4, -1.8)], "gold")
	dpoly([h(0.0, -2.8), h(0.8, -2.8), h(0.8, -2.3), h(0.0, -2.3)], "band")
	# a sprig of clover in the band
	ddot(h(-2.0, -3.6), 0.6, "clover")
	ddot(h(-1.4, -3.9), 0.6, "clover")


## The shillelagh: a short blackthorn club, knobbed and knotted.
func weapon() -> void:
	ln(hand - sw * 2.0, hand + sw * 8.0, "grip", 1.3)
	dot(hand + sw * 8.6, 1.9, "grip")
	ddot(hand + sw * 8.2 + Vector2(sw.y, -sw.x) * 0.6, 0.6, dk("grip", -0.25))
	for i in 3:
		ddot(hand + sw * (2.0 + i * 2.0) + Vector2(sw.y, -sw.x) * (0.8 if i % 2 == 0 else -0.8), 0.45, dk("grip", 0.3))
	f._tip = tp(hand + sw * 9.6)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	ln(from, to, dk("coat", 0.2) if rear else "coat", arm_w)
	dln(from.lerp(to, 0.85), to, "cuff", arm_w)
	dot(to, 1.3, dk("skin", 0.15) if rear else "skin")
