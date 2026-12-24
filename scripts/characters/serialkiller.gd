extends "res://scripts/characters/sawyer.gd"
## The serial killer: a big, hunched man in a scuffed white hockey mask with red chevrons
## over the eyes, a stained olive work jacket over grey coveralls, heavy boots, a few strands
## of lank hair behind the strap, and a chainsaw (sawyer.gd). He never runs: _b17_stalk_in
## walks him up to his foe.


func _init() -> void:
	arm_w = 2.8
	leg_w = 3.0
	waist = 3.2
	chest = 3.9
	arm_len = 6.4
	tall = 2.0
	K = 1.08


func poses() -> Dictionary:
	var q := saw_poses()
	q["idle"] = {"lean": 12, "crouch": 2, "stance": 5, "arm": 74, "sword": -18, "nod": 10}
	q["ready"] = {"lean": 16, "crouch": 3, "stance": 7, "arm": 50, "sword": -6, "nod": 6}
	return q


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var s := 0.2 if rear else 0.0
	ln(hip, k, dk("pants", s), leg_w + 0.3)
	ln(k, ft + Vector2(0, -1), dk("pants", s), leg_w)
	ln(k.lerp(ft, 0.55), ft + Vector2(0, -1), dk("boots", s), leg_w + 0.4)
	shoe(k, ft, rear, "boots")
	if not rear:
		dln(k + Vector2(-1.0, -0.4), k + Vector2(1.2, 0.2), dk("pants", 0.25), 0.6)  # a patch on the knee


func torso() -> void:
	trunk("pants")  # the coveralls, seen down the open front
	# the jacket, hanging open
	poly([b(-chest, 7.4), b(-chest + 1.0, 8.6), b(0.6, 8.6), b(0.2, -1.0), b(-waist + 0.4, -1.4), b(-waist - 0.4, 0.2)], "coat")
	poly([b(chest - 1.0, 8.6), b(chest, 7.2), b(waist + 0.4, -0.2), b(waist - 0.4, -1.2), b(1.8, -1.0), b(1.8, 8.6)], "coat")
	dln(b(1.8, 8.4), b(1.8, -0.8), dk("coat", 0.3), 0.5)
	ddot(b(2.6, 3.0), 0.7, dk("coat", 0.3))  # a pocket flap
	# old stains
	dpoly([b(2.0, 5.6), b(3.2, 5.0), b(2.6, 3.8), b(2.2, 4.4)], "stain")
	dpoly([b(-1.0, 1.6), b(0.4, 2.2), b(0.2, 0.6)], "stain")
	# the collar turned up
	poly([b(-chest + 0.6, 7.8), b(-1.6, 10.0), b(0.6, 9.0), b(0.6, 8.0)], dk("coat", 0.12))


func face() -> void:
	ln(b(0.2, 8.0), head, "skin", 2.6)
	dot(h(0, 0), 3.2, "skin")
	# lank hair behind the strap
	poly([h(-3.2, -1.6), h(-1.0, -3.3), h(-0.6, -2.0), h(-2.4, 0.0), h(-3.6, 2.6), h(-4.0, 0.4)], "hair")
	ribbon([h(-3.0, 0.2), h(-4.0, 2.4), h(-4.6 - hf * 0.3, 4.2)], "hair", 0.7, 0.4)
	# the mask, over the whole front of the head
	poly([h(-0.8, -3.3), h(1.6, -3.6), h(3.4, -2.4), h(4.0, 0.0), h(3.6, 2.6), h(2.0, 3.6), h(0.0, 3.2), h(-0.8, 1.0)], "mask")
	dpoly([h(-0.4, -3.0), h(1.4, -3.3), h(1.0, -1.8), h(-0.2, -1.2)], dk("mask", -0.4))
	dln(h(-0.8, -1.0), h(-3.2, -0.6), "strap", 0.8)  # the strap
	# eye holes, and the red chevrons over them
	ddot(h(2.4, -0.6), 0.75, "eye")
	ddot(h(0.9, -0.5), 0.55, "eye")
	dpoly([h(1.6, -2.2), h(3.2, -1.8), h(2.4, -1.4)], "band")
	dpoly([h(0.2, -2.2), h(1.3, -2.0), h(0.7, -1.5)], "band")
	dpoly([h(3.4, 1.0), h(2.6, 1.8), h(3.2, 2.0)], "band")
	# the breathing holes
	for i in 3:
		ddot(h(2.0 + i * 0.6, 1.6 + i * 0.3), 0.25, dk("mask", 0.55))
		ddot(h(1.4 + i * 0.6, 2.4 + i * 0.2), 0.25, dk("mask", 0.55))
	dln(h(3.2, -0.2), h(2.8, 0.8), dk("mask", 0.3), 0.4)  # a crack


func weapon() -> void:
	chainsaw(hand, sw, 13.0)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var s := 0.18 if rear else 0.0
	var el := from.lerp(to, 0.5) + (to - from).orthogonal().normalized() * -0.6
	ln(from, el, dk("coat", s), arm_w + 0.3)
	ln(el, to, dk("coat", s), arm_w)
	dot(to, 1.7, dk("glove", s))
