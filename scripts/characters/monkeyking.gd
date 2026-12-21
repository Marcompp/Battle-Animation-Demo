extends "res://scripts/characters/character.gd"
## The Monkey King: gold fur and a red heart of a face, a circlet with two long pheasant
## plumes, a red scarf over gold mail, a tail that is never still. His staff is as long
## as he says it is: "grow" multiplies its length ahead of the hand, "thick" its width.


func _init() -> void:
	arm_w = 2.6
	leg_w = 2.7
	waist = 2.6
	chest = 3.1


func poses() -> Dictionary:
	return {
		"idle": {"lean": 10, "crouch": 4, "stance": 8, "arm": 30, "arm2": -128, "sword": -66},
		"ready": {"lean": 14, "crouch": 5, "stance": 10},
		"crit_ready": {"lean": -4, "crouch": 1, "stance": 2, "arm": -50, "arm2": 160, "sword": -80, "kick": 0.5, "kang": 30.0},
	}


func behind() -> void:
	# the tail: an S, its tip curling
	var s := sin(f.t * 2.8)
	var r := b(-2.4, -0.6)
	var pts := [r, r + Vector2(-3.6 - hf * 0.4, 1.8), r + Vector2(-7.2 - hf * 0.8, 0.4 + s * 0.6), r + Vector2(-8.8 - hf, -3.6 + s), r + Vector2(-7.0 - hf + s * 0.8, -6.6 + s), r + Vector2(-5.2 - hf + s, -5.4 + s)]
	ribbon(pts, "fur", 1.7, 1.2)
	# plumes, sweeping up and back
	for i in 2:
		var q := h(-0.6 + i * 1.8, -3.4)
		var w := sin(f.t * 2.2 + i) * 0.8 - hf * 0.7
		ribbon([q, q + Vector2(-1.4 + w * 0.3, -4.4), q + Vector2(-4.4 + w, -8.0), q + Vector2(-8.6 + w * 1.6, -9.0 + i * 1.4), q + Vector2(-11.6 + w * 2.0, -7.0 + i * 1.6)], "plume", 1.1, 0.8)


func torso() -> void:
	trunk("tunic")
	for i in 3:
		dln(b(-2.8 + i * 0.1, 6.4 - i * 1.8), b(2.9 - i * 0.1, 6.2 - i * 1.8), "tunic2", 0.7)
	var fl := hf * 0.5
	# a tiger skin round the hips
	poly([b(-2.8, 1.2), b(2.8, 1.2), hip + Vector2(4.0, 4.4), hip + Vector2(0.6, 3.6), hip + Vector2(-3.8 - fl, 5.2)], "pelt")
	dln(hip + Vector2(-2.2, 0.6), hip + Vector2(-2.6, 3.4), "eye", 0.7)
	dln(hip + Vector2(0.2, 0.6), hip + Vector2(0.3, 2.8), "eye", 0.7)
	dln(hip + Vector2(2.2, 0.6), hip + Vector2(2.8, 2.8), "eye", 0.7)
	ln(b(-2.8, 1.2), b(2.8, 1.2), "band", 1.4)
	ln(b(-2.6, 8.4), b(2.8, 7.8), "band", 2.2)
	ribbon([b(-2.4, 8.2), b(-5.4 - hf, 6.6 + sin(f.t * 3.4) * 0.6), b(-7.8 - hf * 1.6, 5.0 + sin(f.t * 3.4 + 1.0))], "band", 1.6, 1.0)


func face() -> void:
	dot(h(-0.3, -0.1), 3.7, "fur")
	poly([h(-3.6, 0.0), h(-4.8, 1.8), h(-2.8, 2.0), h(-2.6, 3.8), h(0.2, 3.4)], "fur")
	dot(h(-1.9, 0.0), 1.3, "face")  # an ear
	dot(h(1.7, -0.8), 1.8, "face")
	dot(h(1.6, 1.5), 1.9, "skin")  # the muzzle
	dln(h(1.6, 2.1), h(3.3, 1.7), "eye", 0.6)
	ddot(h(2.0, -0.8), 1.0, "glow")
	ddot(h(2.3, -0.8), 0.5, "eye")
	ln(h(-3.5, -1.8), h(3.1, -2.4), "gold", 1.2)
	ddot(h(2.0, -2.4), 0.8, "band")


func weapon() -> void:
	if p.get("noweapon", false):
		return
	var w := 1.7 * float(p.get("thick", 1.0))
	var u := hand - sw * 9.0
	var v := hand + sw * 13.0 * float(p.get("grow", 1.0))
	ln(u, v, "staff", w)
	ln(u, u + sw * 3.0, "gold", w + 0.3)
	ln(v, v - sw * 3.0 * maxf(1.0, w * 0.4), "gold", w + 0.3)
	dln(u + sw * 4.0, v - sw * 4.0, dk("staff", -0.35), w * 0.28)
	f._tip = f._tp(v)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	ln(from, to, "arm2" if rear else "arm", arm_w)
	ln(from.lerp(to, 0.55), from.lerp(to, 0.85), "gold", 2.7)
	dot(to, 1.5, "fur")
