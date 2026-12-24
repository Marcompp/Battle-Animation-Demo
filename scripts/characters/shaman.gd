extends "res://scripts/characters/character.gd"
## A shaman: a headdress of antlers with a fringe of beads over the eyes, two long braids, a
## long hide coat hung with fringes and little metal discs, a round frame drum in the rear
## hand and a fur-padded beater in the front one. Her spirits are pale blue.


func _init() -> void:
	arm_w = 2.2
	waist = 2.4
	chest = 2.9
	arm2_rest = 40


func poses() -> Dictionary:
	return {
		"idle": {"lean": 0, "crouch": 0, "stance": 3, "arm": 70, "sword": 60, "arm2": 40},
		"ready": {"lean": 4, "crouch": 1, "stance": 5, "arm": 10, "sword": -40, "arm2": 10},
		"cast": {"lean": -4, "crouch": 1, "stance": 6, "arm": -80, "sword": -110, "arm2": -20},
		"cast_up": {"lean": 6, "crouch": 2, "stance": 7, "arm": -10, "sword": 30, "arm2": -20},
		"crit_ready": {"lean": -8, "crouch": 0, "stance": 4, "arm": -110, "sword": -130, "arm2": 0},
		"windup": {"lean": -8, "crouch": 1, "stance": 7, "arm": -130, "sword": -150, "arm2": -10},
		"slash": {"lean": 14, "crouch": 3, "stance": 10, "arm": 30, "sword": 60, "arm2": 20},
		"slash_up": {"lean": 2, "crouch": 1, "stance": 8, "arm": -50, "sword": -70, "arm2": 30},
		"lowwind": {"lean": 18, "crouch": 4, "stance": 9, "arm": 110, "sword": 150, "arm2": 30},
		"thrust": {"lean": 14, "crouch": 2, "stance": 11, "arm": 0, "sword": 0, "arm2": -10, "ext": 0.8},
		"run": {"lean": 14, "arm": 60, "sword": 60, "arm2": 60, "hair": 4},
		"run2": {"lean": 13, "arm": 66, "sword": 70, "arm2": 50, "hair": 5},
		"jump": {"arm": -60, "sword": -80, "arm2": -40},
		"dodge": {"lean": -18, "arm": 50, "sword": 30, "arm2": 70, "hair": 4},
		"hurt": {"lean": -16, "arm": 70, "sword": 90, "arm2": 120},
		"fallen": {"arm": 90, "sword": 150, "arm2": 150},
	}


func behind() -> void:
	# the braids
	var s := sin(f.t * 2.2) * 0.4
	ribbon([h(-2.6, 0.6), h(-3.4 - hf * 0.5, 4.0), h(-3.6 - hf, 7.4 + s), h(-3.4 - hf * 1.2, 10.0 + s)], "hair", 1.3, 0.9)
	ddot(h(-3.4 - hf * 1.2, 10.4 + s), 0.6, "band")


func torso() -> void:
	skirt("coat", 1.4)
	var x1 := maxf(bf.x, minf(ff.x, 13.0)) + 2.0
	var x0 := minf(bf.x, ff.x) - 2.0 - hf * 0.5
	# fringe along the hem
	if not mono:
		for i in 7:
			var x := lerpf(x0 + 0.4, x1 - 0.4, i / 6.0)
			dln(Vector2(x, -1.6), Vector2(x - hf * 0.2, -0.2 + sin(f.t * 4.0 + i) * 0.2), "fringe", 0.5)
	trunk("coat")
	poly([b(-waist, 1.0), b(waist, 1.0), b(waist, -0.4), b(-waist, -0.4)], "belt")
	dln(b(0.4, 8.4), b(0.6, -0.4), dk("coat", 0.3), 0.6)
	for i in 3:
		ddot(b(1.6, 6.6 - i * 2.0), 0.6, "metal")
	ddot(b(-1.2, -1.6), 0.6, "metal")
	ddot(b(2.0, -2.0), 0.6, "metal")


func face() -> void:
	skull()
	eye()
	poly([h(-3.2, 2.0), h(-3.4, -1.0), h(-1.4, -2.8), h(1.6, -2.6), h(-0.4, -1.6), h(-1.4, 2.0)], "hair")
	dln(h(2.0, 1.8), h(2.8, 1.7), dk("skin", 0.35), 0.5)
	# the band and its antlers
	ln(h(-3.2, -1.8), h(3.0, -2.2), "band", 1.0)
	var lt := h(0.0, -2.6)
	ln(lt, lt + Vector2(1.0, -4.4), "antler", 0.8)
	ln(lt + Vector2(0.6, -2.6), lt + Vector2(2.8, -3.8), "antler", 0.6)
	ln(lt + Vector2(1.0, -4.4), lt + Vector2(2.6, -6.0), "antler", 0.6)
	ln(lt + Vector2(1.0, -4.4), lt + Vector2(-0.2, -6.6), "antler", 0.6)
	var rt := h(-1.6, -2.4)
	ln(rt, rt + Vector2(-2.0, -4.0), "antler", 0.8)
	ln(rt + Vector2(-1.2, -2.4), rt + Vector2(-3.6, -2.8), "antler", 0.6)
	ln(rt + Vector2(-2.0, -4.0), rt + Vector2(-1.4, -6.2), "antler", 0.6)
	# beads hanging over the eyes
	for i in 4:
		var x := 0.6 + i * 0.8
		dln(h(x, -2.0), h(x, -0.2 + (i % 2) * 0.4), "bead", 0.4)
		ddot(h(x, -0.1 + (i % 2) * 0.4), 0.35, "metal")


## The beater: a short curved stick with a fur pad.
func weapon() -> void:
	ln(hand - sw * 1.0, hand + sw * 5.0, "grip", 0.8)
	dot(hand + sw * 5.4, 1.2, "fur")
	f._tip = f._tp(hand + sw * 5.8)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var k: Variant = dk("coat", 0.15) if rear else "coat"
	ln(from, to, k, arm_w)
	var v := (to - from).normalized()
	dln(to - v * 1.8, to - v * 1.8 + Vector2(0, 1.6), "fringe", 0.5)
	dot(to, 1.3, dk("skin", 0.15) if rear else "skin")
	if rear:
		_drum(to)


## The frame drum, held edge-on by the rim: a hide face, the rim and a few painted marks.
func _drum(q: Vector2) -> void:
	var c := q + Vector2(1.6, -0.6)
	dot(c, 4.4, "rim")
	dot(c, 3.8, "hide")
	dln(c + Vector2(-2.0, 0.0), c + Vector2(2.0, 0.0), "paint", 0.5)
	dln(c + Vector2(0.0, -2.0), c + Vector2(0.0, 2.0), "paint", 0.5)
	ddot(c, 0.8, "paint")
	ddot(c + Vector2(-1.6, -1.6), 0.4, "paint")
	ddot(c + Vector2(1.6, 1.6), 0.4, "paint")
