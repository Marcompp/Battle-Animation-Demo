extends "res://scripts/characters/gunner.gd"
## A boomerang hunter from the outback: a battered wide hat, a khaki shirt with the
## sleeves rolled, shorts and boots, a red neckerchief, and a hooked wooden boomerang.
## Pose key "thrown" empties the hand (the boomerang is in flight, drawn as an effect).


func _init() -> void:
	arm_w = 2.3
	leg_w = 2.5
	waist = 2.5
	chest = 3.1
	arm2_rest = 105


func poses() -> Dictionary:
	return {
		"idle": {"lean": 3, "crouch": 1, "stance": 5, "arm": 80, "sword": 110},
		"ready": {"lean": 8, "crouch": 3, "stance": 8, "arm": 40, "sword": -30},
		"aim": {"lean": -10, "crouch": 3, "stance": 9, "arm": -150, "sword": -120, "arm2": 20},
		"slash": {"lean": 22, "crouch": 4, "stance": 11, "arm": 20, "sword": 30, "thrown": true, "arm2": 150},
		"slash_up": {"lean": -4, "crouch": 2, "stance": 7, "arm": -30, "sword": -60},
		"crit_ready": {"lean": 0, "crouch": 1, "stance": 5, "arm": -70, "sword": -100},
		"jump": {"arm": -60, "sword": -80},
		"hurt": {"arm": 80, "sword": 120},
		"fallen": {"arm": 96, "sword": 160},
	}


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var s := 0.18 if rear else 0.0
	ln(hip, hip.lerp(k, 0.9), dk("pants", s), leg_w + 0.6)
	ln(hip.lerp(k, 0.9), k, dk("skin", s), leg_w - 0.2)
	ln(k, ft + Vector2(0, -1), dk("skin", s), leg_w - 0.4)
	ln(k.lerp(ft, 0.55), ft + Vector2(0, -1), dk("boots", s), leg_w + 0.2)
	shoe(k, ft, rear, "boots")


func torso() -> void:
	trunk("tunic")
	dln(b(0.6, 8.2), b(0.6, 1.0), dk("tunic", 0.25), 0.5)
	ddot(b(-1.6, 6.4), 0.8, dk("tunic", 0.2))  # a pocket
	ln(b(-waist, 0.6), b(waist, 0.6), "belt", 1.2)
	# the neckerchief
	poly([b(-1.8, 8.6), b(2.2, 8.6), b(0.6, 6.4)], "band")


func face() -> void:
	skull()
	eye()
	dln(h(0.8, 1.6), h(3.0, 1.8), dk("skin", 0.35), 0.5)  # stubble
	dln(h(0.4, 2.6), h(2.4, 2.8), dk("skin", 0.3), 0.6)
	poly([h(-3.2, 1.2), h(-3.4, -1.4), h(-1.2, -1.6), h(-0.8, 1.0)], "hair")
	brim_hat("hat", "band2", 5.6, 2.4, 0.6)
	poly([h(-5.6, -2.0), h(-4.4, -1.6), h(-5.4, -0.8)], "hat")  # the brim bent down on one side
	for i in 3:
		ddot(h(-1.0 + i * 1.2, -2.6), 0.4, Color("#e8d8a8"))  # corks on strings, swinging
		dln(h(-1.0 + i * 1.2, -2.2), h(-1.2 + i * 1.2 + sin(f.t * 4.0 + i) * 0.4, -0.2), "band2", 0.3)


func weapon() -> void:
	if p.get("thrown", false):
		f._tip = f._tp(hand + sw * 2.0)
		return
	var n := Vector2(sw.y, -sw.x)
	var e := hand + sw * 6.0 + n * 3.4
	poly([hand - sw * 1.0 - n * 0.8, hand + sw * 0.4 + n * 0.8, e + sw * 0.4, e + sw * 1.4 - n * 1.2, hand + sw * 1.2 - n * 0.8], "wood")
	dln(hand + sw * 0.6 + n * 0.2, e + sw * 0.4 - n * 0.4, dk("wood", -0.3), 0.5)
	dpoly([e + sw * 0.4 - n * 0.4, e + sw * 1.2 - n * 1.0, e - sw * 0.6 - n * 0.4], "band")
	f._tip = f._tp(e + sw * 1.2)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var s := 0.18 if rear else 0.0
	ln(from, from.lerp(to, 0.45), dk("tunic", s), arm_w + 0.2)
	ln(from.lerp(to, 0.45), to, dk("skin", s), arm_w - 0.2)
	dot(to, 1.4, dk("skin", s + 0.05))
