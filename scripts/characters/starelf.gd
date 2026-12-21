extends "res://scripts/characters/character.gd"
## A star elf shaman: skin the violet of the hour after sunset, eyes like two lamps, pale
## blue lines painted on her, night-dark braids with stars caught in them, two tall feathers,
## a fringed dress, and a staff with a ring of silver round a star.


func _init() -> void:
	arm_w = 2.1
	leg_w = 2.2
	waist = 2.2
	chest = 2.7
	arm2_rest = 110


func poses() -> Dictionary:
	return {
		"idle": {"lean": 0, "crouch": 1, "stance": 4, "arm": 34, "sword": -86, "arm2": 84},
		"ready": {"lean": 4, "crouch": 2, "stance": 6, "arm": 20, "sword": -72, "arm2": 110},
		"cast": {"lean": -2, "crouch": 2, "stance": 7, "arm": 2, "sword": -60, "arm2": 150},
		"cast_up": {"lean": -8, "crouch": 1, "stance": 7, "arm": -40, "sword": -74, "arm2": -30},
		"crit_ready": {"lean": -4, "crouch": 1, "stance": 5, "arm": -26, "sword": -88, "arm2": -140},
		"windup": {"arm": -110, "sword": -130, "arm2": 60},
		"slash": {"lean": 22, "arm": 20, "sword": 16, "arm2": 150},
		"thrust": {"lean": 20, "arm": 2, "sword": -4, "arm2": 160},
		"dodge": {"arm": 40, "sword": -60, "arm2": 160},
		"hurt": {"lean": -20, "arm": 50, "sword": -40, "arm2": 160},
		"fallen": {"arm": 70, "sword": -4, "arm2": 160},
	}


func behind() -> void:
	var s := sin(f.t * 2.2) * 0.6
	ribbon([h(-2.2, -0.6), h(-5.0 - hf * 0.5, 3.6 + s), h(-6.2 - hf * 1.1, 9.0 - s), h(-6.0 - hf * 1.5, 14.0 + s)], "hair", 3.2, 1.6)
	for i in 3:
		var tw := 0.5 + 0.35 * sin(f.t * 5.0 + i * 2.1)
		ddot(h(-4.4 - i * 0.8 - hf * (0.4 + i * 0.4), 3.0 + i * 3.8), tw, "glow")
	# the feathers
	for i in 2:
		var q := h(-1.4 - i * 1.6, -3.0)
		var e := h(-4.4 - i * 2.6 - hf * 0.4, -10.4 + i * 2.4 + s * 0.6)
		ln(q, e, "fur", 1.7)
		dln(q.lerp(e, 0.72), e, "mark", 1.6)


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var s := 0.2 if rear else 0.0
	ln(hip, k, dk("skin", s), leg_w + 0.2)
	ln(k, ft + Vector2(0, -1), dk("skin", s), leg_w - 0.2)
	dln(k + Vector2(-1.0, 1.2), k + Vector2(1.0, 1.6), dk("mark", s), 0.8)
	ln(k.lerp(ft, 0.5), ft + Vector2(0, -1.4), dk("boots", s), leg_w + 0.7)
	dln(k.lerp(ft, 0.5) - Vector2(1.3, 0), k.lerp(ft, 0.5) + Vector2(1.3, 0), dk("fur", s), 0.9)
	foot(k, ft, rear)


func torso() -> void:
	trunk("tunic")
	poly([b(-2.3, 1.2), b(2.3, 1.2), hip + Vector2(4.4, 5.0), hip + Vector2(-4.4 - hf * 0.4, 5.4)], "tunic")
	for i in 6:
		var x := -4.0 + i * 1.6
		ln(hip + Vector2(x, 5.0), hip + Vector2(x - hf * 0.4, 7.0 + (i % 2) * 0.6), "tunic2", 0.9)
	dln(b(-2.6, 7.0), b(2.6, 6.4), "mark", 0.9)
	dln(hip + Vector2(-3.6, 3.4), hip + Vector2(3.6, 3.2), "mark", 0.8)
	ln(b(-2.2, 1.4), b(2.2, 1.4), "belt", 1.4)
	ddot(b(1.0, 1.4), 1.0, "gold")
	for i in 3:
		ddot(b(0.4 + i * 0.7, 7.6 - i * 0.7), 0.6, "glow")


func face() -> void:
	skull()
	ddot(h(1.8, -0.1), 1.3, "glow")
	ddot(h(2.0, -0.1), 0.6, "blade_hi")
	dln(h(0.8, 1.6), h(2.9, 1.4), "mark", 0.8)
	dln(h(1.2, 2.5), h(2.6, 2.3), "mark", 0.6)
	poly([h(-3.2, 2.6), h(-3.9, -1.0), h(-2.0, -3.9), h(1.4, -3.9), h(3.3, -2.0), h(1.4, -2.0), h(-0.4, -0.8), h(-0.9, 2.6)], "hair")
	ear("skin", 5.8, 2.8)
	dln(h(-3.4, -1.9), h(3.2, -2.5), "tunic", 1.2)
	ddot(h(2.0, -2.4), 0.8, "mark")


func weapon() -> void:
	var u := hand + sw * 11.0
	ln(hand - sw * 11.0, u, "grip", 1.4)
	var m := u + sw * 4.4
	for i in 12:
		var a0 := i * TAU / 12.0
		ln(m + Vector2.from_angle(a0) * 4.2, m + Vector2.from_angle(a0 + TAU / 12.0) * 4.2, "blade", 1.1)
	star(m, 2.9 + sin(f.t * 4.0) * 0.4, "glow")
	ln(u - sw * 1.0, u - sw * 1.0 + Vector2(-2.6 - hf * 0.3, 3.4), "fur", 1.3)
	f._tip = f._tp(m)


## A four-pointed star at m.
func star(m: Vector2, r: float, k: Variant) -> void:
	var pts: Array = []
	for i in 8:
		pts.append(m + Vector2.from_angle(i * TAU / 8.0) * (r if i % 2 == 0 else r * 0.38))
	poly(pts, k)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var s := 0.18 if rear else 0.0
	ln(from, to, dk("skin", s), arm_w)
	var v := (to - from).normalized()
	var n := Vector2(v.y, -v.x)
	for i in 2:
		var m := from.lerp(to, 0.4 + i * 0.22)
		dln(m - n, m + n, dk("mark", s), 0.8)
	dot(to, 1.4, dk("skin", s))
