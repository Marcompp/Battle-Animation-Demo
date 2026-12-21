extends "res://scripts/characters/character.gd"
## A green elf: leaf-green skin, violet eyes, a mane of dark blue hair, a jaguar's pelt
## across her chest, a skirt of leaves, no shoes, and a bow of living vine.
## "draw" (0 to 1) pulls the string back and "nock" puts an arrow on it.


func _init() -> void:
	arm_w = 2.1
	leg_w = 2.4
	waist = 2.1
	chest = 2.8
	arm2_rest = 120


func poses() -> Dictionary:
	return {
		"idle": {"lean": 8, "crouch": 3, "stance": 6, "arm": 40, "sword": 40, "arm2": 100, "nod": -6},
		"ready": {"lean": 10, "crouch": 5, "stance": 9, "arm": 16, "sword": 10, "draw": 0.25, "nock": true},
		"aim": {"lean": -4, "crouch": 5, "stance": 10, "arm": 0, "sword": 0, "draw": 1.0, "nock": true},
		"run": {"lean": 46, "crouch": 6, "arm": 130, "sword": 120, "arm2": 160, "nod": -30},
		"run2": {"lean": 44, "crouch": 4, "arm": 126, "sword": 124, "arm2": 150, "nod": -30},
		"crit_ready": {"lean": 0, "crouch": 4, "stance": 9, "arm": -30, "sword": -40, "draw": 0.3, "nock": true},
		"jump": {"arm": -20, "sword": -10, "draw": 0.3, "nock": true},
		"dodge": {"arm": 40, "sword": 30, "arm2": 150},
		"hurt": {"arm": 60, "sword": 40, "arm2": 150},
		"fallen": {"arm": 70, "sword": 60, "arm2": 160},
	}


func _skeleton() -> void:
	super()
	if held():
		back = hand - sw * (2.0 + 9.0 * float(p.get("draw", 0.0)))


## Whether her rear hand is on the string.
func held() -> bool:
	return p.get("nock", false) or float(p.get("draw", 0.0)) > 0.0


func behind() -> void:
	var s := sin(f.t * 2.4) * 0.6
	poly([h(-0.6, -4.2), h(-4.4, -4.6), h(-5.0 - hf * 0.3, -1.6), h(-7.6 - hf * 0.6, -0.4 + s), h(-6.6 - hf * 0.7, 3.0), h(-9.0 - hf * 1.1, 6.0 - s), h(-6.4 - hf * 0.8, 7.0), h(-6.8 - hf * 1.1, 10.8 + s), h(-3.6 - hf * 0.4, 8.0), h(-1.6, 9.0), h(-0.4, 1.0)], "hair")
	dln(h(-3.4, -2.0), h(-6.8 - hf * 0.8, 5.2), "hair2", 0.9)
	# the quiver
	ln(b(-1.0, 1.6), b(-4.4, 8.4), "belt", 3.0)
	for i in 3:
		ln(b(-4.6 + i * 0.9, 8.6), b(-5.8 + i * 1.1, 11.4), "petal" if i % 2 == 0 else "leaf2", 1.0)


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var s := 0.2 if rear else 0.0
	ln(hip, k, dk("skin", s), leg_w + 0.4)
	ln(k, ft + Vector2(0, -1), dk("skin", s), leg_w - 0.2)
	poly([ft + Vector2(-1.4, -1.6), ft + Vector2(1.0, -1.8), ft + Vector2(3.0, -0.5), ft + Vector2(3.0, 0.3), ft + Vector2(-1.6, 0.3)], dk("skin", s))
	dln(k.lerp(ft, 0.55) + Vector2(-1.2, 0.4), k.lerp(ft, 0.55) + Vector2(1.2, -0.4), dk("leaf2", s), 0.9)
	dln(k.lerp(ft, 0.75) + Vector2(-1.2, 0.4), k.lerp(ft, 0.75) + Vector2(1.2, -0.4), dk("leaf2", s), 0.9)


func torso() -> void:
	trunk("skin")
	poly([b(-2.9, 7.2), b(-1.6, 8.5), b(-0.2, 8.4), b(2.9, 6.4), b(2.2, 4.4), b(-2.4, 4.6)], "pelt")
	for q: Vector2 in [Vector2(-1.6, 6.8), Vector2(0.4, 6.2), Vector2(-0.6, 5.2), Vector2(1.8, 5.4)]:
		ddot(b(q.x, q.y), 0.6, "spot")
	for i in 5:
		var x := -2.6 + i * 1.3
		var e := hip + Vector2(x * 1.7 - hf * 0.3, 4.8 + (i % 2) * 1.4)
		var m := b(x, 1.0)
		poly([m + Vector2(-0.8, 0), e.lerp(m, 0.4) + Vector2(-1.3, 0), e, e.lerp(m, 0.4) + Vector2(1.3, 0), m + Vector2(0.8, 0)], "leaf" if i % 2 == 0 else "leaf2")
	ln(b(-2.2, 1.0), b(2.2, 1.0), "belt", 1.0)
	for i in 4:
		ddot(b(-1.4 + i * 1.0, 7.9), 0.6, "bone")


func face() -> void:
	skull()
	dln(h(1.3, -0.4), h(2.6, -0.4), "bone", 1.4)
	dln(h(2.0, -1.0), h(2.0, 0.4), "eye", 1.1)
	dln(h(0.8, 1.3), h(2.9, 1.5), "petal", 0.7)
	dln(h(1.9, 2.3), h(2.7, 2.2), dk("skin", 0.45), 0.6)
	poly([h(-3.0, 2.8), h(-4.0, -1.0), h(-3.2, -4.6), h(-1.0, -4.2), h(0.6, -5.6), h(1.8, -4.0), h(4.0, -3.0), h(2.8, -1.4), h(1.4, -2.2), h(-0.2, -1.0), h(-0.8, 2.8)], "hair")
	ear("skin", 5.8, 2.4)
	# a flower over it
	for i in 4:
		dot(h(-2.6, -3.8) + Vector2.from_angle(i * TAU / 4.0) * 0.9, 0.8, "petal")
	ddot(h(-2.6, -3.8), 0.6, "gold")


func weapon() -> void:
	var n := Vector2(sw.y, -sw.x)
	var pull := float(p.get("draw", 0.0))
	var pts: Array = []
	for i in 9:
		var k := -1.0 + i * 0.25
		pts.append(hand + n * (9.4 - pull * 0.8) * k + sw * (3.4 * (1.0 - k * k) - pull * 1.4 * k * k))
	for i in 8:
		ln(pts[i], pts[i + 1], "vine", 1.7)
	# the ends of it still growing
	ln(pts[0], pts[0] + sw * 2.6 - n * 0.6, "vine", 1.0)
	ln(pts[8], pts[8] + sw * 2.6 + n * 0.6, "vine", 1.0)
	poly([pts[2], pts[2] + sw * 3.0 - n * 1.6, pts[2] + sw * 3.2 + n * 0.8], "leaf")
	poly([pts[6], pts[6] + sw * 3.0 + n * 1.6, pts[6] + sw * 3.2 - n * 0.8], "leaf")
	var mid: Vector2 = back if held() else (pts[0] + pts[8]) * 0.5
	ln(pts[0], mid, "bone", 0.6)
	ln(pts[8], mid, "bone", 0.6)
	f._tip = f._tp(pts[0])
	if p.get("nock", false):
		ln(back, back + sw * 14.0, "belt", 0.9)
		poly([back + sw * 14.0 + n * 1.3, back + sw * 17.0, back + sw * 14.0 - n * 1.3], "blade")
		ln(back + sw * 0.4 + n, back + sw * 2.4 + n * 0.4, "petal", 0.8)
		f._tip = f._tp(back + sw * 17.0)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var s := 0.18 if rear else 0.0
	ln(from, to, dk("skin", s), arm_w)
	ln(from.lerp(to, 0.6), from.lerp(to, 0.85), dk("leaf2", s), arm_w + 0.4)
	dot(to, 1.4, dk("skin", s))
