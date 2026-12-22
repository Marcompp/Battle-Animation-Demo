extends "res://scripts/characters/harpykin.gd"
## A harpy knight: a male harpy with slate-blue wings, a steel breastplate over a blue
## surcoat, a round helm with a crest of feathers, a kite shield on the rear arm and an
## arming sword. "bash" (0 to 1) shoves the shield out in front.


func _init() -> void:
	arm_w = 2.2
	leg_w = 1.8
	waist = 2.6
	chest = 3.3
	arm2_rest = 50
	wing_len = 1.15


func poses() -> Dictionary:
	return {
		"idle": {"lean": 4, "crouch": 1, "stance": 5, "arm": 60, "sword": -40, "arm2": 60},
		"ready": {"lean": 12, "crouch": 3, "stance": 8, "arm": 36, "sword": -20, "arm2": 30},
		"crit_ready": {"lean": 2, "crouch": 1, "stance": 5, "arm": -70, "sword": -95, "arm2": 20},
		"charge": {"lean": 30, "crouch": 2, "stance": 6, "arm": 120, "sword": 170, "arm2": 0, "bash": 1.0, "fly": 0.7},
		"run": {"arm": 100, "sword": 150, "arm2": 40},
		"run2": {"arm": 110, "sword": 160, "arm2": 40},
		"jump": {"arm": -60, "sword": -80, "arm2": 30, "fly": 1.0},
		"dodge": {"arm2": 10},
		"hurt": {"arm2": 70},
		"fallen": {"arm2": 90},
	}


func _skeleton() -> void:
	super()
	var bs := float(p.get("bash", 0.0))
	if bs > 0.0:
		back = back.lerp(sh + fwd * 6.4 + up * -2.0, bs)


func hair_back() -> void:
	# the surcoat's tail, blown back
	poly([b(-waist, 1.0), b(-waist - 1.0 - hf * 0.6, -4.6), b(-waist + 1.6, -4.2), b(0.0, 0.0)], "tunic2")


func torso() -> void:
	# the surcoat skirt, then the breastplate over it
	poly([b(-waist, 1.0), b(waist, 1.0), b(waist + 1.2, -4.0), b(-waist - 0.6 - hf * 0.3, -4.0)], "tunic")
	dln(b(0.4, 0.6), b(0.6, -3.8), "tunic2", 0.7)
	trunk("plate")
	dpoly([b(chest - 1.2, 8.0), b(chest - 0.4, 6.8), b(waist - 0.4, 1.6), b(0.6, 1.6), b(0.8, 7.6)], "plate_hi")
	dln(b(-waist, 1.2), b(waist, 1.2), "belt", 1.0)
	ddot(b(waist - 0.6, 1.2), 0.6, "gold")


func face() -> void:
	skull()
	eye()
	dln(h(2.0, 1.8), h(2.8, 1.8), dk("skin", 0.4), 0.6)
	# the round helm with a nasal and a crest of feathers
	poly([h(-3.4, 0.6), h(-3.6, -1.8), h(-2.2, -3.6), h(0.6, -4.0), h(3.0, -3.0), h(3.6, -1.0), h(3.4, -0.4), h(-0.8, -0.8), h(-1.6, 0.8)], "plate")
	ln(h(2.6, -1.0), h(2.9, 1.0), "plate", 0.9)
	dln(h(-3.2, -0.6), h(3.2, -1.2), "gold", 0.6)
	dln(h(-0.4, -3.6), h(1.8, -3.2), "plate_hi", 0.6)
	poly([h(-1.0, -3.8), h(-4.6, -6.2 - hf * 0.2), h(-6.0 - hf * 0.6, -3.4), h(-2.6, -2.4)], "wing")
	dln(h(-1.6, -3.4), h(-5.0 - hf * 0.4, -4.6), "wing2", 0.6)


## The arming sword in front, and the kite shield on the rear arm.
func weapon() -> void:
	shield()
	blade(hand + sw * 1.0, sw, 13.0, 1.6)
	var n := Vector2(sw.y, -sw.x)
	ln(hand - n * 2.0, hand + n * 2.0, "gold", 1.0)
	ln(hand, hand - sw * 2.0, "grip", 1.2)
	ddot(hand - sw * 2.4, 0.8, "gold")
	f._tip = f._tp(hand + sw * 14.0)


## The kite shield on the rear arm, its face to the foe.
func shield() -> void:
	var c := back + fwd * 1.6
	var pts := [c + up * 5.0 + fwd * -0.6, c + up * 4.0 + fwd * 2.2, c + up * -1.0 + fwd * 2.4, c + up * -6.0 + fwd * 0.6, c + up * -1.0 + fwd * -1.4]
	poly(pts, "shield")
	dpoly([c + up * 3.6 + fwd * 0.2, c + up * 3.0 + fwd * 1.6, c + up * -0.6 + fwd * 1.7, c + up * -4.2 + fwd * 0.6, c + up * -0.6 + fwd * -0.4], "shield2")
	dln(c + up * 4.4 + fwd * 0.6, c + up * -5.0 + fwd * 0.6, "gold", 0.6)
	dln(c + up * 1.6 + fwd * -0.6, c + up * 1.2 + fwd * 2.0, "gold", 0.6)
