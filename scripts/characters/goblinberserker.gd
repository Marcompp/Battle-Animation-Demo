extends "res://scripts/characters/character.gd"
## A goblin berserker: an orange mohawk, red war paint across the eyes and a red hand on his
## bare chest, tusks, a fur kilt, and an axe made for somebody twice his height.
## "noweapon" is while the axe is elsewhere; "fly" (0 to 1) streams his legs out behind him;
## "slab" is with a piece of the ground stuck on the axe.


func _init() -> void:
	arm_w = 2.6
	leg_w = 2.5
	waist = 2.7
	chest = 3.4


func poses() -> Dictionary:
	return {
		"idle": {"lean": 16, "crouch": 4, "stance": 7, "arm": 62, "sword": -48, "nod": -8},
		"ready": {"lean": 22, "crouch": 5, "stance": 10, "arm": 70, "sword": -28, "nod": -12},
		"run": {"lean": 36, "crouch": 5, "arm": 100, "sword": 200, "nod": -24},
		"run2": {"lean": 34, "crouch": 3, "arm": 96, "sword": 206, "nod": -24},
		"windup": {"lean": -12, "crouch": 3, "stance": 9, "arm": -110, "sword": -150},
		"slash": {"lean": 36, "crouch": 6, "stance": 13, "arm": 6, "sword": 2, "nod": -20},
		"lowwind": {"lean": 24, "crouch": 6, "arm": 112, "sword": 160},
		"slash_up": {"lean": -8, "arm": -40, "sword": -58},
		"thrust": {"arm": 14, "sword": 0},
		"crit_ready": {"lean": -10, "crouch": 3, "stance": 9, "arm": -66, "sword": -96, "nod": -14},
		"jump": {"lean": 4, "arm": -96, "sword": -130, "kick": 0.4, "kang": 50.0},
		"plunge": {"arm": 20, "sword": 16},
		"dodge": {"arm": 60, "sword": -40},
		"hurt": {"arm": 74, "sword": -30, "arm2": 150},
		"fallen": {"arm": 60, "sword": -18, "arm2": 160},
	}


func _skeleton() -> void:
	super()
	var k := float(p.get("fly", 0.0))
	if k > 0.0:
		var s := sin(f.t * 30.0) * 1.6
		ff = ff.lerp(hip + Vector2(-10.5, -1.0 + s), k)
		bf = bf.lerp(hip + Vector2(-10.0, 2.6 - s), k)
		fk = fk.lerp(hip + Vector2(-5.0, -1.4 + s * 0.4), k)
		bk = bk.lerp(hip + Vector2(-5.0, 2.0 - s * 0.4), k)
	if not p.get("noweapon", false):
		both_hands(-6.5, 6.5)


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var q: Variant = dk("skin", 0.2) if rear else "skin"
	ln(hip, k, q, leg_w + 0.4)
	ln(k, ft + Vector2(0, -1), q, leg_w - 0.2)
	ln(k.lerp(ft, 0.5), k.lerp(ft, 0.78), dk("wrap", 0.25) if rear else "wrap", leg_w + 0.2)
	foot(k, ft, rear)


func foot(_k: Vector2, ft: Vector2, rear: bool) -> void:
	# big bare feet
	poly([ft + Vector2(-1.8, -1.8), ft + Vector2(1.2, -2.0), ft + Vector2(4.2, -0.8), ft + Vector2(4.4, 0.3), ft + Vector2(-2.0, 0.3)], dk("skin", 0.2) if rear else "skin")
	dln(ft + Vector2(3.0, -0.6), ft + Vector2(3.0, 0.2), dk("skin", 0.4), 0.5)


func torso() -> void:
	trunk("skin")
	dln(b(-2.0, 2.4), b(1.8, 2.2), dk("skin", 0.25), 0.6)
	# the red hand
	ddot(b(1.0, 4.6), 1.3, "paint")
	for i in 3:
		dln(b(1.0, 4.8), b(-0.2 + i * 1.2, 6.8), "paint", 0.7)
	# a kilt of somebody's fur
	var x := hf * 0.4
	poly([b(-2.9, 1.4), b(2.9, 1.4), hip + Vector2(4.4, 3.4), hip + Vector2(2.8, 3.0), hip + Vector2(1.8, 5.0), hip + Vector2(0.4, 3.4), hip + Vector2(-1.2 - x, 5.2), hip + Vector2(-2.4 - x, 3.4), hip + Vector2(-4.4 - x, 4.4)], "fur")
	ln(b(-2.8, 1.2), b(2.8, 1.2), "belt", 1.4)
	ddot(b(1.8, 1.2), 1.0, "bone")


func face() -> void:
	ln(b(0.2, 8.0), head, "skin", 2.4)
	# the mohawk
	var s := sin(f.t * 5.0) * 0.4
	for i in 5:
		var a := deg_to_rad(-52.0 - i * 32.0)
		var v := Vector2.from_angle(a)
		var tip := v * (7.8 - absf(i - 1.5) * 0.4) + Vector2(-1.2 - hf * 0.35 + s, 0)
		var w := Vector2(-v.y, v.x) * 1.5
		poly([h(v.x * 3.0 - w.x, v.y * 3.0 - w.y), h(tip.x, tip.y), h(v.x * 3.0 + w.x, v.y * 3.0 + w.y)], "hair")
	dot(h(0, 0), 3.8, "skin")
	poly([h(-0.8, 1.6), h(3.4, 1.2), h(4.4, 3.0), h(2.6, 4.6), h(0.2, 4.2)], "skin")  # the jaw
	poly([h(2.6, -0.8), h(6.8, 0.6), h(6.4, 1.5), h(2.6, 1.4)], "skin")  # the nose
	# war paint, and the eye in it
	dpoly([h(-0.6, -2.0), h(3.4, -1.8), h(3.7, 0.2), h(-0.8, 0.4)], "paint")
	ddot(h(2.0, -0.8), 1.2, "glow")
	ddot(h(2.4, -0.7), 0.5, "eye")
	# a mouthful
	dpoly([h(0.8, 2.0), h(4.0, 1.8), h(3.8, 3.2), h(1.4, 3.4)], "eye")
	dln(h(1.7, 3.4), h(1.6, 2.0), "bone", 0.8)
	ln(h(3.7, 3.2), h(4.2, 1.2), "bone", 0.9)
	# the ear, with a ring
	poly([h(-1.0, -1.6), h(-8.0, -3.6 + sin(f.t * 5.0) * 0.4), h(-1.6, 1.2)], "skin")
	dln(h(-2.0, -0.7), h(-5.8, -2.5), dk("skin", 0.3), 0.7)
	ddot(h(-4.4, -0.6), 0.8, "gold")


func weapon() -> void:
	if p.get("noweapon", false):
		return
	var n := Vector2(sw.y, -sw.x) * (-1.0 if p.get("upflip", false) else 1.0)  # (turned round on the upswing, so the edge leads)
	var u := hand + sw * 12.0
	ln(hand - sw * 7.5, u + sw * 3.0, "grip", 1.6)
	dln(hand - sw * 7.0, hand - sw * 4.6, "wrap", 1.7)
	# along the shaft, and out from it on the side of the edge
	var pts: Array = []
	for v: Vector2 in [Vector2(-2.4, 0.0), Vector2(-6.6, 7.4), Vector2(-3.4, 9.6), Vector2(-1.8, 8.2), Vector2(0.6, 10.4), Vector2(5.4, 9.0), Vector2(8.0, 5.4), Vector2(2.6, 0.0)]:
		pts.append(u + sw * v.x - n * v.y)
	poly(pts, "blade")
	poly([u - sw * 1.8, u + sw * 0.4 + n * 5.0, u + sw * 2.0], "blade")  # a spike behind
	for i in range(1, 6):
		dln(pts[i], pts[i + 1], "blade_hi", 0.9)
	dln(u - sw * 1.0 - n * 3.0, u + sw * 2.4 - n * 5.0, "rust", 1.1)
	ln(u - sw * 2.2, u + sw * 2.2, "belt", 2.4)
	f._tip = f._tp(u + sw * 5.0 - n * 8.0)
	if p.get("slab", false):
		var m := u + sw * 3.0 - n * 4.0
		var rock: Array = []
		for v: Vector2 in [Vector2(-9, -5), Vector2(-3, -8), Vector2(5, -7), Vector2(10, -2), Vector2(8, 5), Vector2(2, 7), Vector2(-6, 6), Vector2(-10, 1)]:
			rock.append(m + sw * v.x * 1.45 - n * v.y * 1.3)
		poly(rock, "earth")
		dpoly([rock[3], rock[4], rock[5], rock[6], m - n * 3.0], "earth2")
		ln(rock[4], rock[5], "grass", 2.6)
		ln(rock[5], rock[6], "grass", 2.6)
		ddot(m + sw * 3.0 + n * 2.0, 1.3, "stone")
		ddot(m - sw * 4.0 + n * 1.0, 1.0, "stone")


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var q: Variant = dk("skin", 0.15) if rear else "skin"
	ln(from, to, q, arm_w)
	ln(from.lerp(to, 0.55), from.lerp(to, 0.85), dk("wrap", 0.25) if rear else "wrap", 2.6)
	dot(to, 1.7, q)
