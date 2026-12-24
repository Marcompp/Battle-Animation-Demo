extends "res://scripts/characters/sawyer.gd"
## The chainsaw low elf: a low-elf tinker, small like Nix and Rhix and slate blue, with copper
## pigtails sticking out under the brass goggles every low-elf wears (hers pulled down over
## her eyes), patched overalls, big gloves and bigger boots, and a magitek chainsaw nearly as
## long as she is, the crystal in its engine glowing green like Nix's gun. It is a bit too
## much saw for her: she leans back against its weight, and when it runs, it pulls her
## along (_b17_saw_drag_in).


func _init() -> void:
	arm_w = 2.0
	leg_w = 2.3
	waist = 2.3
	chest = 2.7
	arm_len = 5.6


func poses() -> Dictionary:
	var q := saw_poses()
	q["idle"] = {"lean": -4, "crouch": 2, "stance": 6, "arm": 64, "sword": -30}
	q["ready"] = {"lean": 4, "crouch": 4, "stance": 9, "arm": 44, "sword": -12}
	q["crit_dash"] = {"lean": 14, "crouch": 6, "stance": 13, "arm": 20, "sword": 4, "rev": 1.0, "hair": 7}
	return q


func behind() -> void:
	# the pigtails, flying back
	var s := sin(f.t * 5.0) * 0.5
	ribbon([h(-2.6, -1.0), h(-5.2 - hf * 0.4, -2.2 + s), h(-6.8 - hf * 0.8, -1.0 + s)], "hair", 1.5, 0.8)
	ribbon([h(-2.4, 1.4), h(-4.8 - hf * 0.4, 2.6 - s), h(-6.2 - hf * 0.8, 4.0 - s)], dk("hair", 0.2), 1.4, 0.7)
	dot(h(-2.8, -0.8), 0.8, "band")
	dot(h(-2.6, 1.4), 0.8, "band")


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var s := 0.2 if rear else 0.0
	ln(hip, k, dk("pants", s), leg_w + 0.3)
	ln(k, ft + Vector2(0, -1), dk("pants", s), leg_w + 0.1)
	ln(k.lerp(ft, 0.5), ft + Vector2(0, -1.2), dk("boots", s), leg_w + 0.8)
	var r := 0.0
	if not rear and float(p.get("kick", 0.0)) > 0.3:
		r = (ft - k).angle() - PI / 2.0
	var pts: Array = []
	for v: Vector2 in [Vector2(-2.0, -2.4), Vector2(1.4, -2.4), Vector2(3.8, -1.0), Vector2(3.8, 0.3), Vector2(-2.2, 0.3)]:
		pts.append(ft + v.rotated(r))
	poly(pts, dk("boots", s))
	dln(ft + Vector2(-2.0, -0.2), ft + Vector2(3.6, -0.2), dk("boots", 0.4), 0.6)  # a thick sole
	if not rear:
		dpoly([k + Vector2(-1.2, -0.8), k + Vector2(1.2, -0.8), k + Vector2(1.0, 1.0), k + Vector2(-1.0, 1.0)], "patch")


func torso() -> void:
	trunk("tunic")  # the shirt
	# the overalls' bib, and the straps over the shoulders
	poly([b(-waist, 0.2), b(waist, 0.2), b(waist - 0.3, 5.6), b(-waist + 0.6, 5.6)], "pants")
	ln(b(-waist + 0.8, 5.4), b(-chest + 1.2, 8.4), "pants", 0.9)
	ln(b(waist - 0.6, 5.4), b(chest - 1.0, 8.4), "pants", 0.9)
	ddot(b(-waist + 0.9, 5.2), 0.5, "gold")
	ddot(b(waist - 0.7, 5.2), 0.5, "gold")
	dpoly([b(-1.0, 4.4), b(1.2, 4.4), b(1.0, 2.6), b(-0.8, 2.6)], dk("pants", 0.2))  # the pocket
	dln(b(0.6, 4.4), b(1.0, 6.6), "gold", 0.6)  # a screwdriver in it
	ln(b(-waist, 0.4), b(waist, 0.4), "belt", 1.1)  # a tool belt
	dot(b(-waist + 0.2, -0.4), 1.1, "belt")


func face() -> void:
	skull()
	dln(h(1.2, 1.8), h(2.8, 1.5), dk("skin", 0.5), 0.6)  # a grin
	ddot(h(2.9, 1.2), 0.35, Color("#f4f0e8"))
	ear("skin", 5.6, 2.8)
	# a copper fringe, cut with whatever was to hand
	poly([h(-3.2, 1.0), h(-3.4, -2.4), h(-1.0, -4.0), h(1.8, -3.8), h(3.6, -2.2), h(2.4, -1.6), h(1.6, -2.4), h(0.8, -1.4), h(-0.6, -2.0), h(-1.6, 0.4)], "hair")
	dln(h(-2.0, -3.0), h(1.2, -3.4), dk("hair", -0.3), 0.6)
	# the goggles, down over her eyes
	ln(h(-3.4, -1.2), h(1.0, -0.8), "belt", 0.9)
	dot(h(1.9, -0.6), 1.5, "brass")
	ddot(h(1.9, -0.6), 0.9, "glow")
	ddot(h(1.6, -0.9), 0.3, Color(1, 1, 1))
	ddot(h(-0.2, -0.6), 0.9, dk("brass", 0.2))


func weapon() -> void:
	chainsaw(hand, sw, 12.0)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var s := 0.18 if rear else 0.0
	var el := from.lerp(to, 0.5)
	ln(from, el, dk("tunic", s), arm_w + 0.2)  # sleeves rolled to the elbow
	ln(el, to, dk("skin", s), arm_w - 0.2)
	dot(to, 1.8, dk("glove", s))
	dln(to - (to - from).normalized() * 1.6 + (to - from).orthogonal().normalized() * 1.2, to - (to - from).normalized() * 1.6 - (to - from).orthogonal().normalized() * 1.2, dk("glove", s + 0.25), 0.6)
