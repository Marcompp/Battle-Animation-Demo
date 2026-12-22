extends "res://scripts/characters/character.gd"
## A belly dancer: long black hair, a jewelled top and a hip scarf hung with gold coins,
## billowing rose harem trousers, bangles, bare feet, and a long sheer veil held between her
## hands that floats over her head. "twirl" (0 to 1) swings the veil round her.


func _init() -> void:
	arm_w = 1.9
	leg_w = 2.4
	waist = 2.1
	chest = 2.7
	arm2_rest = 150


func poses() -> Dictionary:
	return {
		"idle": {"lean": -2, "crouch": 0, "stance": 3, "arm": 6, "sword": 0, "arm2": 176},
		"ready": {"lean": 0, "crouch": 1, "stance": 5, "arm": -14, "sword": 0, "arm2": -168},
		"cast": {"lean": -6, "crouch": 1, "stance": 6, "arm": -60, "sword": 0, "arm2": -120},
		"cast_up": {"lean": 10, "crouch": 2, "stance": 7, "arm": 0, "sword": 0, "arm2": 170},
		"crit_ready": {"lean": -4, "crouch": 0, "stance": 3, "arm": -100, "sword": 0, "arm2": -80},
		"windup": {"lean": -10, "arm": -150, "arm2": -60},
		"slash": {"lean": 16, "stance": 10, "arm": 10, "arm2": 170},
		"slash_up": {"lean": 4, "arm": -60, "arm2": 150},
		"run": {"lean": 16, "arm": -20, "arm2": 180, "hair": 4},
		"run2": {"lean": 15, "arm": -14, "arm2": 186, "hair": 5},
		"jump": {"arm": -80, "arm2": -100},
		"dodge": {"lean": -20, "arm": -60, "arm2": -130, "hair": 4},
		"hurt": {"lean": -18, "arm": 70, "arm2": 150},
		"fallen": {"arm": 90, "arm2": 160},
	}


## The hips sway while she is not doing anything else.
func animate(q: Dictionary) -> Dictionary:
	var r := q.duplicate()
	if float(r.get("crouch", 0)) < 4.0:
		r["lean"] = float(r["lean"]) + sin(f.t * 4.0) * 3.0
	return r


func behind() -> void:
	var s := sin(f.t * 2.0) * 0.6
	poly([h(-0.6, -3.4), h(-3.4, -2.6), h(-4.4, 2.0), h(-5.4 - hf, 9.0 + s), h(-3.2 - hf * 0.7, 10.0), h(-1.6, 4.0)], "hair")
	veil()


## The veil: a sheer arc from hand to hand, over her head, fluttering.
func veil() -> void:
	if mono:
		return
	var tw := float(p.get("twirl", 0.0))
	var top := head + Vector2(-2.0 - hf * 0.8, -9.0 + sin(f.t * 3.0) * 1.0)
	if tw > 0.0:
		top = head + Vector2(cos(f.t * 14.0) * 11.0, -3.0 + sin(f.t * 14.0) * 4.0)
	var pts := []
	for i in 9:
		var q := i / 8.0
		var m := back.lerp(hand, q)
		var c2 := back.lerp(top, q * 2.0) if q < 0.5 else top.lerp(hand, q * 2.0 - 1.0)
		pts.append(m.lerp(c2, sin(q * PI)) + Vector2(0, sin(f.t * 6.0 + q * 6.0) * 0.6))
	for i in 8:
		var a: Vector2 = pts[i]
		var bb: Vector2 = pts[i + 1]
		poly([a, bb, bb + Vector2(-0.6 - hf * 0.2, 3.0), a + Vector2(-0.6 - hf * 0.2, 3.0)], "veil")
		ln(a, bb, dk("veil", -0.4), 0.6)


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	# puffed trousers gathered at the ankle
	var q: Variant = dk("pants", 0.2) if rear else "pants"
	var m := hip.lerp(k, 0.5)
	poly([hip + Vector2(-1.6, 0), hip + Vector2(1.6, 0), m + Vector2(2.4, 0), k + Vector2(2.2, 0.4), ft + Vector2(1.6, -1.6), ft + Vector2(-1.4, -1.6), k + Vector2(-2.2, 0.4), m + Vector2(-2.4, 0)], q)
	dln(ft + Vector2(-1.4, -1.6), ft + Vector2(1.6, -1.6), "gold", 0.6)
	poly([ft + Vector2(-1.4, -1.4), ft + Vector2(2.4, -0.6), ft + Vector2(2.6, 0.3), ft + Vector2(-1.6, 0.3)], dk("skin", 0.15) if rear else "skin")


func torso() -> void:
	trunk("skin")
	poly([b(-chest, 7.4), b(chest, 7.2), b(chest - 0.4, 5.6), b(-chest + 0.4, 5.6)], "top")
	dln(b(-chest + 0.4, 5.6), b(chest - 0.4, 5.6), "gold", 0.6)
	ddot(b(1.0, 6.4), 0.6, "gem")
	ddot(b(0.4, 3.0), 0.4, dk("skin", 0.3))  # navel
	# the hip scarf, coins along its hem
	poly([b(-waist - 0.4, 1.6), b(waist + 0.4, 1.6), b(waist + 1.2, -1.6), b(0.6, -3.4), b(-waist - 1.0 - hf * 0.3, -1.8)], "tunic")
	for i in 5:
		var q := i / 4.0
		ddot(b(lerpf(-waist - 0.8, waist + 1.0, q), -1.6 - sin(q * PI) * 1.4), 0.6, "gold")


func face() -> void:
	skull()
	eye()
	dln(h(1.0, -0.9), h(2.4, -0.9), "kohl", 0.5)
	dln(h(2.0, 1.8), h(2.8, 1.7), "lip", 0.8)
	poly([h(-3.4, 2.6), h(-3.6, -1.4), h(-1.8, -3.6), h(1.2, -3.8), h(3.4, -2.0), h(3.0, -1.2), h(0.6, -2.0), h(-1.0, -0.6), h(-1.4, 2.8)], "hair")
	dln(h(-1.4, -3.0), h(2.6, -2.8), "gold", 0.6)  # the circlet
	ddot(h(2.0, -2.8), 0.6, "gem")


func weapon() -> void:
	f._tip = f._tp(hand + Vector2.from_angle(deg_to_rad(float(p["arm"]))) * 1.6)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	ln(from, to, dk("skin", 0.15) if rear else "skin", arm_w)
	var v := (to - from).normalized()
	dln(to - v * 1.6 - Vector2(v.y, -v.x) * 1.0, to - v * 1.6 + Vector2(v.y, -v.x) * 1.0, "gold", 0.7)
	dot(to, 1.2, dk("skin", 0.15) if rear else "skin")
