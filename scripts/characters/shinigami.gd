extends "res://scripts/characters/spirit.gd"
## A shinigami, a ferrywoman of the dead: pale, in a rose kimono with a dark sash, her light
## blue hair tied up high. She rides side-saddle on a long oar the way the old witch rides her
## broom, and hops off it to swing it: pose key "swing" puts the oar in both hands, floating.


func _init() -> void:
	super()
	arm_w = 2.0
	waist = 2.2
	chest = 2.8
	arm2_rest = 110
	float_h = 7.0


func poses() -> Dictionary:
	return {
		"idle": {"lean": 0, "crouch": 0, "stance": 3, "arm": 50, "sword": 0, "arm2": 130},
		"ready": {"lean": 8, "crouch": 0, "stance": 4, "arm": 46, "sword": 0, "arm2": 126},
		"cast": {"lean": 0, "arm": -50, "sword": 0, "arm2": 130},
		"run": {"lean": 22, "arm": 40, "sword": 0, "arm2": 120, "hair": 6, "tilt": -4},
		"run2": {"lean": 21, "arm": 42, "sword": 0, "arm2": 118, "hair": 7, "tilt": -3},
		"charge": {"lean": 30, "arm": 34, "sword": 0, "arm2": 110, "hair": 8, "tilt": 0},
		"windup": {"lean": -10, "arm": -120, "sword": -140, "swing": true},
		"slash": {"lean": 24, "arm": 36, "sword": 56, "swing": true},
		"lowwind": {"lean": 16, "arm": 112, "sword": 146, "swing": true},
		"slash_up": {"lean": -6, "arm": -46, "sword": -64, "swing": true},
		"thrust_wind": {"lean": -4, "arm": 160, "sword": 0, "swing": true},
		"thrust": {"lean": 20, "arm": 4, "sword": 0, "swing": true},
		"crit_ready": {"lean": -4, "crouch": 0, "stance": 3, "arm": -60, "sword": -84, "swing": true},
		"jump": {"lean": -6, "arm": -90, "sword": -120, "swing": true},
		"dodge": {"lean": -16, "arm": 50, "sword": 0, "arm2": 140, "hair": 4, "tilt": -14},
		"hurt": {"lean": -18, "arm": 60, "sword": 0, "arm2": 150, "tilt": -8},
		"fallen": {"lean": -30, "crouch": 3, "arm": 80, "sword": 0, "arm2": 150},
	}


func _skeleton() -> void:
	super()
	if p.get("swing", false):
		both_hands(-7.0, -2.8)


## The oar from u along d: a long shaft, a cross grip at the near end, a broad flat blade at the far.
func oar(u: Vector2, d: Vector2, length: float) -> Vector2:
	var n := Vector2(d.y, -d.x)
	var m := u + d * (length - 9.0)
	ln(u, m, "grip", 1.5)
	ln(u - n * 1.4, u + n * 1.4, "grip", 1.2)
	var e := u + d * length
	poly([m - d * 0.6 + n * 0.7, m + d * 2.4 + n * 2.3, e - d * 1.0 + n * 2.3, e + n * 1.2, e - n * 1.2, e - d * 1.0 - n * 2.3, m + d * 2.4 - n * 2.3, m - d * 0.6 - n * 0.7], "oar")
	dln(m + d * 0.4, e - d * 1.4, dk("oar", 0.25), 0.7)
	dln(m + d * 2.8 + n * 1.7, e - d * 1.2 + n * 1.7, dk("oar", -0.3), 0.5)
	dln(m - d * 1.4 - n * 0.9, m - d * 1.4 + n * 0.9, "band", 1.1)  # a cord round the neck of it
	return e


func behind() -> void:
	var s := sin(f.t * 2.4) * 0.7
	# the ponytail, tied high
	var r := h(-2.0, -3.4)
	ribbon([r, r + Vector2(-3.0 - hf * 0.4, -1.0), r + Vector2(-5.2 - hf * 0.9, 2.2 - hf * 0.2), r + Vector2(-5.4 - hf * 1.4 + s, 6.4 - hf * 0.5), r + Vector2(-4.2 - hf * 1.8 + s * 1.5, 10.0 - hf * 0.8)], "hair", 2.8, 1.0)
	if not p.get("swing", false):
		var d := Vector2.from_angle(deg_to_rad(float(p.get("tilt", -5.0))))
		oar(hip + d * 13.0 + Vector2(0, 1.4), -d, 28.0)
		f._tip = tp(hip + d * 13.0 + Vector2(0, 1.4))
	# the sash's bow at her back
	poly([b(-waist, 2.6), b(-waist - 3.0, 4.2), b(-waist - 3.4 - hf * 0.2, 1.6)], "belt")
	poly([b(-waist, 1.8), b(-waist - 2.6 - hf * 0.4, -3.4), b(-waist - 0.8, -2.8)], "belt")


func torso() -> void:
	var s := sin(f.t * 3.0) * 0.4
	if p.get("swing", false):
		# off the oar: the kimono hangs straight, her feet trailing under it
		for k in 2:
			tabi(hip + Vector2(-1.2 - hf * 0.5 + k * 1.8, 10.6 + s * (1.0 - k)), k == 0)
		poly([b(-waist, 1.0), b(waist, 1.0), hip + Vector2(waist + 1.2, 5.0), hip + Vector2(2.4 - hf * 0.5, 9.6 + s), hip + Vector2(-3.2 - hf * 0.6, 9.8 + s), hip + Vector2(-waist - 0.8 - hf * 0.2, 5.0)], "tunic")
		dln(b(0.8, 0.6), hip + Vector2(0.8 - hf * 0.4, 9.4), dk("tunic", 0.25), 0.7)
		dln(hip + Vector2(-2.8 - hf * 0.6, 9.2 + s), hip + Vector2(2.2 - hf * 0.5, 9.0 + s), "trim", 0.7)
	else:
		# side-saddle: thighs forward along the shaft, shins hanging over it, crossed at the ankle
		for k in 2:
			tabi(hip + Vector2(2.4 + k * 2.0 - hf * 0.2, 9.0 + s * (1.0 - k)), k == 0)
		poly([b(-waist - 0.2, 1.0), b(waist, 1.0), hip + Vector2(5.8, 1.0), hip + Vector2(6.6, 3.4), hip + Vector2(5.8 - hf * 0.2, 8.0 + s), hip + Vector2(1.4 - hf * 0.3, 8.2 + s), hip + Vector2(0.6, 4.2), hip + Vector2(-2.8, 2.4)], "tunic")
		dln(hip + Vector2(1.8, 3.2), hip + Vector2(3.4, 7.6), dk("tunic", 0.25), 0.7)
		dln(hip + Vector2(1.6 - hf * 0.3, 7.5 + s), hip + Vector2(5.6 - hf * 0.2, 7.4 + s), "trim", 0.7)
	trunk("tunic")
	# the crossed collar, white under rose, and the broad sash
	dln(b(-0.8, 8.6), b(1.6, 5.0), "trim", 1.0)
	dln(b(2.4, 8.4), b(0.6, 5.8), "trim", 1.0)
	poly([b(-waist - 0.3, 3.4), b(waist + 0.4, 3.4), b(waist + 0.2, 0.6), b(-waist - 0.2, 0.6)], "belt")
	dln(b(-waist, 2.0), b(waist + 0.2, 2.0), "band", 0.7)


## A small white foot in a split sock and a straw sandal.
func tabi(q: Vector2, rear: bool) -> void:
	poly([q + Vector2(-1.0, -2.6), q + Vector2(1.0, -2.6), q + Vector2(2.6, 0.0), q + Vector2(-0.8, 0.2)], dk("trim", 0.15) if rear else "trim")
	dln(q + Vector2(-0.8, 0.3), q + Vector2(2.6, 0.1), "oar", 0.6)


func face() -> void:
	skull()
	ddot(h(1.7, -0.1), 0.75, "eye")
	dln(h(1.0, -1.1), h(2.5, -1.0), dk("hair", 0.4), 0.4)
	dln(h(2.0, 1.7), h(2.8, 1.6), "band", 0.6)
	# hair swept up off the neck, a fringe, and a long lock before the ear
	poly([h(-3.0, 1.4), h(-3.6, -1.4), h(-1.8, -3.9), h(1.4, -3.9), h(3.4, -2.0), h(3.0, -0.8), h(1.8, -2.0), h(0.4, -1.2), h(-0.8, -0.6), h(-1.4, 1.2)], "hair")
	ribbon([h(-0.5, -0.8), h(-0.7, 1.8), h(-0.9 - hf * 0.1, 4.2)], "hair", 1.1, 0.6)
	dot(h(-2.0, -3.4), 1.1, "band")
	dln(h(-1.6, -3.0), h(0.8, -3.2), dk("hair", -0.35), 0.5)


func weapon() -> void:
	if p.get("swing", false):
		f._tip = tp(oar(hand - sw * 7.0, sw, 27.0))
	else:
		f._tip = tp(hip + Vector2(13.0, 0.4))


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	# a wide sleeve hanging from the forearm
	var v := (to - from).normalized()
	var n := Vector2(v.y, -v.x)
	if n.y > 0.0:
		n = -n
	var k: Variant = dk("tunic", 0.2) if rear else dk("tunic", -0.08)
	poly([from + n * 1.2, to - v * 1.4 + n * 1.1, to - v * 1.2 - n * 1.2, to - v * 1.8 + Vector2(-0.6 - hf * 0.3, 4.4), from.lerp(to, 0.35) + Vector2(-0.2 - hf * 0.2, 2.6), from - n * 1.2], k)
	dln(to - v * 1.4 + n * 1.0, to - v * 1.8 + Vector2(-0.6 - hf * 0.3, 4.2), "trim", 0.5)
	dot(to, 1.3, dk("skin", 0.12) if rear else "skin")
