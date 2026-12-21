extends "res://scripts/characters/character.gd"
## The Demigod: the skin of a lion he killed with his hands, its head for a hood and its paws
## tied on his chest, a white kilt, a great deal of shoulder, and an olive club.
## "charged" lights the club up; "noweapon" leaves both hands free.


func _init() -> void:
	arm_w = 3.5
	leg_w = 3.3
	waist = 3.2
	chest = 4.7
	arm2_rest = 60


func poses() -> Dictionary:
	return {
		"idle": {"lean": -2, "crouch": 0, "stance": 7, "arm": 60, "sword": 56, "arm2": 110},
		"ready": {"lean": 8, "crouch": 3, "stance": 10, "arm": -10, "sword": -50, "arm2": 40},
		"run": {"arm2": 60},
		"run2": {"arm2": 66},
		"windup": {"arm": -122, "sword": -140, "arm2": 0},
		"slash": {"arm": 28, "sword": 34, "arm2": 140},
		"lowwind": {"arm": 112, "sword": 150, "arm2": 30},
		"slash_up": {"arm": -36, "sword": -56, "arm2": 130},
		"thrust": {"arm": 4, "sword": 0, "arm2": 140},
		"crit_ready": {"lean": -4, "crouch": 0, "stance": 8, "arm": -66, "sword": -84, "arm2": 120},
		"jump": {"arm": -100, "sword": -126, "arm2": 20},
		"hurt": {"arm": 60, "sword": 30, "arm2": 140},
		"fallen": {"arm": 70, "sword": 8, "arm2": 150},
	}


func behind() -> void:
	# the skin down his back, and the tail of it
	var s := sin(f.t * 2.2) * 0.5
	poly([b(-1.0, 9.6), b(2.0, 9.0), hip + Vector2(-2.6 - hf * 0.6, 4.0), hip + Vector2(-4.6 - hf * 1.2 + s, 7.6 - hf * 0.5), hip + Vector2(-7.8 - hf * 1.5 + s, 5.6 - hf * 0.6), b(-5.4, 5.0)], "pelt")
	var r := hip + Vector2(-6.0 - hf * 1.3 + s, 5.8 - hf * 0.5)
	ribbon([r, r + Vector2(-2.4 - hf * 0.4, 1.8 + s), r + Vector2(-5.0 - hf * 0.7, 0.6 + s * 2.0)], "pelt", 1.2, 1.0)
	dot(r + Vector2(-5.4 - hf * 0.7, 0.2 + s * 2.0), 1.4, "mane")


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var q: Variant = dk("skin", 0.18) if rear else "skin"
	ln(hip, k, q, leg_w + 0.6)
	ln(k, ft + Vector2(0, -1), q, leg_w - 0.4)
	foot(k, ft, rear)
	for i in 2:
		var m := k.lerp(ft, 0.45 + i * 0.22)
		dln(m + Vector2(-1.4, 0.5), m + Vector2(1.4, -0.5), "boots", 0.7)


func torso() -> void:
	trunk("skin")
	dln(b(-0.4, 4.9), b(4.2, 4.7), dk("skin", 0.22), 0.8)
	dln(b(1.2, 4.0), b(1.2, 1.6), dk("skin", 0.22), 0.7)
	dln(b(-0.4, 3.0), b(2.8, 2.9), dk("skin", 0.18), 0.6)
	var fl := hf * 0.4
	poly([b(-3.3, 1.0), b(3.4, 1.0), hip + Vector2(5.0, 5.6), hip + Vector2(-4.4 - fl, 5.8)], "tunic")
	for i in 3:
		dln(b(-2.0 + i * 2.0, 0.4), hip + Vector2(-2.6 + i * 2.6 - fl * 0.5, 5.0), "tunic2", 0.8)
	ln(b(-3.4, 1.0), b(3.4, 1.0), "gold", 1.6)
	# the paws, knotted
	ln(b(-4.0, 8.8), b(1.0, 7.2), "pelt", 2.2)
	ln(b(4.2, 8.4), b(1.0, 7.2), "pelt", 2.0)
	ln(b(1.0, 7.2), b(0.0, 5.0), "pelt", 1.5)
	ln(b(1.0, 7.2), b(2.4, 5.2), "pelt", 1.5)
	ddot(b(1.0, 7.2), 1.0, "mane")


func face() -> void:
	skull()
	# a short beard, and curls at the brow
	poly([h(-1.0, 1.0), h(1.0, 1.7), h(3.2, 1.2), h(3.0, 3.4), h(1.2, 4.0), h(-1.0, 3.0)], "hair")
	dln(h(1.8, 2.0), h(3.0, 1.9), dk("skin", 0.35), 0.6)
	eye()
	dln(h(0.9, -1.6), h(2.9, -1.4), "hair", 0.9)
	# the mane round his face
	for v: Vector2 in [Vector2(-1.4, 3.6), Vector2(-3.0, 2.2), Vector2(-3.8, 0.2), Vector2(-3.8, -2.0), Vector2(-2.6, -4.0)]:
		dot(h(v.x - hf * 0.1, v.y), 1.9, "mane")
	# the lion's upper jaw, for a peak
	poly([h(-2.8, -2.4), h(-2.8, -5.6), h(0.4, -6.6), h(3.2, -5.4), h(5.8, -3.8), h(5.8, -2.2), h(0.4, -2.0)], "pelt")
	dot(h(-1.6, -6.4), 1.4, "pelt")
	ddot(h(-1.6, -6.4), 0.7, "mane")
	ddot(h(5.4, -3.6), 0.8, "eye")
	dln(h(2.0, -4.8), h(3.2, -4.4), "eye", 0.7)
	for x: float in [2.6, 4.8]:
		poly([h(x - 0.7, -2.4), h(x + 0.7, -2.4), h(x, -0.7)], "fang")


func weapon() -> void:
	if p.get("noweapon", false):
		return
	var n := Vector2(sw.y, -sw.x)
	var on: bool = p.get("charged", false)
	var k: Variant = Color(1.0, 0.95, 0.55) if on else "club"
	poly([hand - sw * 3.0 + n * 0.9, hand + sw * 5.0 + n * 1.3, hand + sw * 11.0 + n * 2.9, hand + sw * 14.6 + n * 2.5, hand + sw * 16.0, hand + sw * 14.6 - n * 2.5, hand + sw * 11.0 - n * 2.9, hand + sw * 5.0 - n * 1.3, hand - sw * 3.0 - n * 0.9], k)
	for v: Vector2 in [Vector2(8.0, 2.4), Vector2(12.4, 3.0), Vector2(10.4, -2.9), Vector2(14.4, -2.2)]:
		dot(hand + sw * v.x + n * v.y, 1.0, k)
	if on:
		dln(hand + sw * 3.0, hand + sw * 14.0, Color.WHITE, 1.6)
	else:
		dln(hand + sw * 4.0 + n * 0.4, hand + sw * 14.0 + n * 1.2, "club2", 0.9)
		ddot(hand + sw * 11.6 - n * 0.8, 0.8, "club2")
	f._tip = f._tp(hand + sw * 15.0)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var q: Variant = dk("skin", 0.15) if rear else "skin"
	dot(from, 2.6, q)
	ln(from, from.lerp(to, 0.55), q, arm_w + 0.6)
	ln(from, to, q, arm_w - 0.5)
	ln(from.lerp(to, 0.66), from.lerp(to, 0.88), "gold", 3.0)
	dot(to, 1.9, q)
