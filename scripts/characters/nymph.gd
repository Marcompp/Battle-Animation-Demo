extends "res://scripts/characters/character.gd"
## A nymph of the woods: long auburn hair with a flower in it, two fine antennae, small
## clear wings that flicker, a dress of overlapping leaves, a vine round the arm, bare feet.


func _init() -> void:
	arm_w = 1.8
	leg_w = 2.3
	waist = 2.0
	chest = 2.6
	arm2_rest = 140


func poses() -> Dictionary:
	return {
		"idle": {"lean": -2, "crouch": 0, "stance": 3, "arm": 40, "sword": 0, "arm2": 150},
		"ready": {"lean": 2, "crouch": 1, "stance": 5, "arm": 14, "sword": 0, "arm2": 160},
		"cast": {"lean": -6, "crouch": 1, "stance": 6, "arm": -80, "sword": 0, "arm2": -110},
		"cast_up": {"lean": 8, "crouch": 2, "stance": 7, "arm": -6, "sword": 0, "arm2": 170, "ext": 0.8},
		"crit_ready": {"lean": -6, "crouch": 0, "stance": 3, "arm": -100, "sword": 0, "arm2": -80},
		"crouch_low": {"lean": 30, "crouch": 7, "stance": 8, "arm": 80, "sword": 0, "arm2": 100},
		"windup": {"lean": -12, "crouch": 1, "stance": 7, "arm": -140, "sword": 0, "arm2": -60},
		"slash": {"lean": 16, "crouch": 3, "stance": 10, "arm": 20, "sword": 0, "arm2": 160},
		"thrust": {"lean": 16, "crouch": 2, "stance": 11, "arm": 0, "sword": 0, "arm2": 160, "ext": 1.0},
		"run": {"lean": 14, "arm": 40, "sword": 0, "arm2": 150, "hair": 4},
		"run2": {"lean": 13, "arm": 46, "sword": 0, "arm2": 140, "hair": 5},
		"jump": {"arm": -70, "sword": 0, "arm2": -110},
		"dodge": {"lean": -18, "arm": 40, "sword": 0, "arm2": 150, "hair": 4},
		"hurt": {"lean": -16, "arm": 70, "sword": 0, "arm2": 150},
		"fallen": {"arm": 90, "sword": 0, "arm2": 160},
	}


func behind() -> void:
	# the wings, flickering
	if not mono:
		var fl := 0.6 + absf(sin(f.t * 16.0)) * 0.4
		var r := sh - fwd * 1.6
		for w in [Vector2(-6.0, -6.0), Vector2(-6.4, 1.6)]:
			var tip: Vector2 = r + w * fl
			dpoly([r, r.lerp(tip, 0.5) + Vector2(w.y, -w.x).normalized() * 1.8, tip, r.lerp(tip, 0.5) - Vector2(w.y, -w.x).normalized() * 1.4], "wing")
			dln(r, tip, dk("wing", -0.4), 0.4)
	# long hair down the back
	var s := sin(f.t * 2.0) * 0.5
	poly([h(-0.8, -3.0), h(-3.6, -1.6), h(-4.6, 3.4), h(-5.6 - hf, 9.6 + s), h(-3.0 - hf * 0.6, 10.4), h(-1.6, 4.4)], "hair")


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var q: Variant = dk("skin", 0.2) if rear else "skin"
	ln(hip, k, q, leg_w + 0.2)
	ln(k, ft + Vector2(0, -1), q, leg_w)
	dln(k.lerp(ft, 0.6) + Vector2(-1.0, -0.4), k.lerp(ft, 0.7) + Vector2(1.0, 0.4), "vine", 0.5)
	shoe(k, ft, rear, "skin")


func torso() -> void:
	trunk("skin")
	# the leaf dress: a bodice, and a skirt of leaves that sway
	poly([b(-chest, 7.4), b(chest, 7.2), b(waist, 0.0), b(-waist, 0.0)], "tunic")
	for i in 5:
		var x := lerpf(-waist - 0.6, waist + 0.8, i / 4.0)
		var sw2 := sin(f.t * 3.0 + i) * 0.3 - hf * 0.15
		poly([b(x - 1.2, 1.0), b(x + 1.2, 1.0), b(x + 0.6 + sw2, -3.6 - (i % 2) * 0.8), b(x + sw2, -4.4 - (i % 2) * 0.8)], "tunic" if i % 2 == 0 else "tunic2")
		dln(b(x, 0.8), b(x + sw2 * 0.7, -3.4 - (i % 2) * 0.8), dk("tunic", 0.3), 0.3)
	for i in 3:
		dpoly([b(-chest + 0.6 + i * 1.8, 7.6), b(-chest + 1.6 + i * 1.8, 8.8), b(-chest + 2.4 + i * 1.8, 7.4)], "tunic2")


func face() -> void:
	skull()
	eye()
	dln(h(2.0, 1.8), h(2.8, 1.7), "lip", 0.7)
	poly([h(-3.4, 2.6), h(-3.6, -1.4), h(-1.8, -3.6), h(1.4, -3.8), h(3.4, -2.0), h(3.0, -1.0), h(0.6, -2.2), h(-1.0, -0.6), h(-1.4, 2.8)], "hair")
	# the antennae
	var s := sin(f.t * 3.0) * 0.4
	dln(h(0.6, -3.4), h(2.4, -6.6 + s), "antenna", 0.4)
	dln(h(-0.6, -3.6), h(0.4, -7.0 - s), "antenna", 0.4)
	ddot(h(2.4, -6.6 + s), 0.6, "bloom")
	ddot(h(0.4, -7.0 - s), 0.6, "bloom")
	# a flower behind the ear
	for i in 5:
		ddot(h(-1.8, -1.6) + Vector2.from_angle(i * TAU / 5.0 + 0.3) * 0.9, 0.6, "bloom")
	ddot(h(-1.8, -1.6), 0.45, "gold")


func weapon() -> void:
	var ad := (hand - sh).normalized()
	ddot(hand + ad * 1.4, 0.8, Color(f.pal["glow"], 0.6))
	f._tip = f._tp(hand + ad * 1.6)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	ln(from, to, dk("skin", 0.15) if rear else "skin", arm_w)
	if not rear:
		for i in 3:
			var q := from.lerp(to, 0.3 + i * 0.22)
			dln(q + Vector2(-0.8, -0.6), q + Vector2(0.8, 0.6), "vine", 0.5)
		ddot(from.lerp(to, 0.55) + Vector2(0, -0.9), 0.5, "tunic2")
	dot(to, 1.1, dk("skin", 0.15) if rear else "skin")
