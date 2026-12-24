extends "res://scripts/characters/spirit.gd"
## A genie: big, blue and bare-chested, bald but for a long black topknot, with a short
## pointed beard, a gold hoop in one ear, gold cuffs at the wrists, a short purple vest and
## a red sash. From the sash down he is a curl of blue smoke. He fights with magic from the
## fingertips.


func _init() -> void:
	super()
	arm_w = 2.8
	waist = 2.6
	chest = 4.0
	arm2_rest = 115
	float_h = 6.0
	tail_len = 11.0


func poses() -> Dictionary:
	return {
		"idle": {"lean": 0, "crouch": 0, "stance": 3, "arm": 110, "sword": 0, "arm2": 70},
		"ready": {"lean": 6, "crouch": 1, "stance": 5, "arm": 20, "sword": 0, "arm2": 100},
		"cast": {"lean": -8, "crouch": 0, "stance": 5, "arm": -60, "sword": 0, "arm2": -120},
		"cast_up": {"lean": 12, "crouch": 2, "stance": 7, "arm": -4, "sword": 0, "arm2": 150, "ext": 0.8},
		"crit_ready": {"lean": -10, "crouch": 0, "stance": 4, "arm": -110, "sword": 0, "arm2": -70},
		"windup": {"lean": -12, "crouch": 1, "stance": 7, "arm": -140, "sword": 0, "arm2": 150},
		"slash": {"lean": 24, "crouch": 3, "stance": 9, "arm": 30, "sword": 0, "arm2": 160},
		"thrust": {"lean": 18, "crouch": 2, "stance": 10, "arm": 0, "sword": 0, "arm2": 160, "ext": 1.4},
		"run": {"lean": 20, "arm": 60, "sword": 0, "arm2": 140, "hair": 5},
		"run2": {"lean": 19, "arm": 64, "sword": 0, "arm2": 135, "hair": 6},
		"jump": {"arm": -60, "sword": 0, "arm2": -100},
		"dodge": {"lean": -18, "arm": 50, "sword": 0, "arm2": 150, "hair": 4},
		"hurt": {"lean": -16, "arm": 70, "sword": 0, "arm2": 150},
		"fallen": {"arm": 90, "sword": 0, "arm2": 160},
	}


func behind() -> void:
	# the topknot, streaming back
	var s := sin(f.t * 3.0) * 0.6
	var t0 := h(-0.8, -3.4)
	ribbon([t0, t0 + Vector2(-2.6 - hf * 0.4, -1.4), t0 + Vector2(-4.8 - hf * 0.8, 0.8 + s), t0 + Vector2(-6.2 - hf * 1.2, 4.0 + s)], "hair", 1.6, 0.7)


func torso() -> void:
	tail("smoke", waist + 0.6)
	if not mono:
		var s := sin(f.t * 3.0)
		dln(hip + Vector2(2.0, 2.0), hip + Vector2(-0.6 - hf * 0.3, 5.6 + s * 0.3), "smoke2", 0.6)
		dln(hip + Vector2(0.2, 6.0), hip + Vector2(-2.6 - hf * 0.5, 8.8 + s * 0.4), "smoke2", 0.5)
	trunk("skin")
	dln(b(0.6, 6.6), b(3.6, 6.0), dk("skin", 0.25), 0.6)
	dln(b(1.6, 4.0), b(3.2, 3.8), dk("skin", 0.2), 0.5)
	dln(b(1.6, 2.4), b(3.2, 2.2), dk("skin", 0.2), 0.5)
	# the short vest, open down the front
	poly([b(-chest - 0.2, 8.4), b(-0.4, 8.6), b(0.2, 4.0), b(-waist, 2.4)], "vest")
	poly([b(chest - 0.6, 8.2), b(chest + 0.2, 7.0), b(chest - 0.6, 4.2), b(2.4, 6.8)], "vest")
	dln(b(-0.4, 8.6), b(0.2, 4.0), "gold", 0.4)
	# the sash, its end hanging
	poly([b(-waist - 0.3, 1.8), b(waist + 0.3, 1.8), b(waist + 0.6, -0.6), b(-waist - 0.6, -0.6)], "sash")
	poly([b(waist - 0.4, 0.6), b(waist + 1.2 - hf * 0.2, -3.8), b(waist - 1.4, -3.0)], dk("sash", 0.15))


func face() -> void:
	skull()
	# the eye under a heavy brow, a broad nose, the grin
	ddot(h(1.8, -0.5), 0.8, Color(1, 1, 1))
	ddot(h(2.0, -0.5), 0.45, "eye")
	dln(h(0.6, -1.5), h(3.0, -1.4), dk("skin", 0.45), 0.8)
	dln(h(1.6, 1.4), h(3.0, 1.2), dk("skin", 0.45), 0.5)
	# the pointed beard, and the knot of hair on the crown
	poly([h(0.4, 1.8), h(3.2, 1.4), h(2.0, 3.4), h(0.8, 5.0), h(0.4, 3.0)], "hair")
	dot(h(-0.6, -3.4), 1.1, "hair")
	dln(h(-1.4, -3.2), h(0.2, -3.6), "gold", 0.6)
	# the ear and its gold hoop
	poly([h(-0.6, -1.2), h(-2.2, -2.6), h(-1.6, 0.4)], dk("skin", 0.1))
	dln(h(-1.4, 0.6), h(-1.8, 2.4), "gold", 0.5)
	dln(h(-1.8, 2.4), h(-0.8, 2.6), "gold", 0.5)


## A glint of magic on the fingertips.
func weapon() -> void:
	var ad := (hand - sh).normalized()
	ddot(hand + ad * 1.6, 1.2 + sin(f.t * 9.0) * 0.3, Color(f.pal["glow"], 0.7))
	ddot(hand + ad * 1.6, 0.5, Color(1, 1, 1))
	f._tip = f._tp(hand + ad * 1.8)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var q: Variant = dk("skin", 0.15) if rear else "skin"
	ln(from, to, q, arm_w)
	ln(from.lerp(to, 0.75), from.lerp(to, 0.92), "cuff", arm_w + 0.5)
	dot(to, 1.7, q)
