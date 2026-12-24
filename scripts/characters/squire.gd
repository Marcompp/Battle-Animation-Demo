extends "res://scripts/characters/character.gd"
## A squire: a lad in a padded tan gambeson under a short tabard in his knight's blue and gold
## (the knight's livery), a dented kettle hat, a mop of red hair, a waterskin at his hip and a
## plain ash spear. Pose key "lance" (true) puts his knight's great striped lance in his hands
## in place of the spear: too long and too heavy for him, held couched under the arm.


func _init() -> void:
	arm_w = 2.2
	leg_w = 2.3
	waist = 2.4
	chest = 2.9


func poses() -> Dictionary:
	return {
		"idle": {"lean": 4, "crouch": 1, "stance": 5, "arm": 80, "sword": -84, "arm2": 100},
		"ready": {"lean": 12, "crouch": 4, "stance": 9, "arm": 140, "sword": -6},
		"crit_ready": {"lean": -2, "crouch": 1, "stance": 5, "arm": -40, "sword": -84, "arm2": 70},
		"jump": {"arm": -30, "sword": -60},
		"hurt": {"arm": 100, "sword": -60, "arm2": 140},
		"fallen": {"arm": 100, "sword": 160, "arm2": 150},
	}


func _skeleton() -> void:
	super()
	if p.get("lance", false):
		# couched: the hand at the hip, the rear hand steadying it further back
		hand = b(2.4, 3.2)
		back = b(-1.6, 4.0)
		sw = Vector2.from_angle(deg_to_rad(clampf(float(p.get("sword", 0.0)), -20.0, 20.0)))
	else:
		both_hands(-9.0, 2.0)


func behind() -> void:
	# the waterskin on its cord at the back hip
	ln(b(-2.2, 6.8), b(-3.4, 0.6), "belt", 0.6)
	dot(b(-3.6, -0.4), 1.8, "skin2")
	ddot(b(-3.2, 0.4), 0.6, dk("skin2", -0.3))


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var s := 0.2 if rear else 0.0
	ln(hip, k, dk("pants", s), leg_w + 0.2)
	ln(k, ft + Vector2(0, -1), dk("pants", s), leg_w)
	ln(k.lerp(ft, 0.45), ft + Vector2(0, -1), dk("boots", s), leg_w + 0.4)
	shoe(k, ft, rear, "boots")


func torso() -> void:
	trunk("gambeson")
	# the quilting of the gambeson, showing under the tabard's edge
	poly([b(-waist - 0.2, 0.8), b(waist + 0.2, 0.8), b(waist + 1.0 + hf * 0.1, -2.6), b(-waist - 1.0 - hf * 0.3, -2.6)], "gambeson")
	for i in 3:
		dln(b(-waist + 0.4 + i * 2.0, 0.6), b(-waist + 0.2 + i * 2.2, -2.2), dk("gambeson", 0.25), 0.5)
	# the tabard, split blue and gold
	poly([b(-1.8, 8.4), b(1.8, 8.4), b(2.0, -1.6), b(-1.8, -1.4)], "tunic")
	dpoly([b(0.1, 8.4), b(1.8, 8.4), b(2.0, -1.6), b(0.1, -1.5)], "gold")
	ln(b(-waist - 0.1, 1.0), b(waist + 0.1, 1.0), "belt", 1.1)


func face() -> void:
	skull()
	eye()
	dln(h(1.8, 2.0), h(2.6, 1.9), dk("skin", 0.35), 0.5)
	ddot(h(1.0, 0.9), 0.4, "freckle")
	ddot(h(2.0, 1.0), 0.4, "freckle")
	# the red mop of hair under the hat
	poly([h(-3.4, 1.6), h(-3.6, -1.2), h(2.6, -2.0), h(3.4, -0.6), h(1.8, -0.8), h(0.8, 0.0), h(-1.0, -0.4), h(-2.0, 1.8)], "hair")
	# the kettle hat: a round crown and a broad brim, dented
	poly([h(-2.8, -1.6), h(-2.4, -4.0), h(0.0, -5.0), h(2.4, -4.0), h(2.8, -1.6)], "steel")
	poly([h(-4.8, -1.0), h(4.8, -1.0), h(4.2, -2.0), h(-4.2, -2.0)], "steel")
	dln(h(-1.6, -3.8), h(0.8, -4.6), "steel_hi", 0.6)
	ddot(h(1.4, -3.0), 0.5, dk("steel", 0.35))


func weapon() -> void:
	if p.get("noweapon", false):
		return  # thrown (_javelin): the hands are empty
	var n := Vector2(sw.y, -sw.x)
	if p.get("lance", false):
		# the knight's lance, blue and gold in bands, a vamplate guarding the hand
		var lt := hand + sw * 34.0
		ln(hand - sw * 6.0, lt, "gold", 2.2)
		for i in 7:
			ln(hand + sw * (2.0 + i * 4.6), hand + sw * (4.3 + i * 4.6), "tunic", 2.2)
		poly([lt + n * 1.2, lt + sw * 4.0, lt - n * 1.2], "blade")
		poly([hand + sw * 1.0 + n * 3.4, hand + sw * 3.6 + n * 1.2, hand + sw * 3.6 - n * 1.2, hand + sw * 1.0 - n * 3.4], "steel")
		f._tip = f._tp(lt + sw * 4.0)
		return
	var tip := hand + sw * 15.0
	ln(hand - sw * 10.0, tip, "grip", 1.2)
	poly([tip + n * 1.3, tip + sw * 1.6 + n * 0.9, tip + sw * 6.0, tip + sw * 1.6 - n * 0.9, tip - n * 1.3], "blade")
	dln(tip + sw * 0.6, tip + sw * 5.0, "blade_hi", 0.5)
	ln(tip - sw * 0.4 - n * 1.0, tip - sw * 0.4 + n * 1.0, "belt", 0.9)
	f._tip = f._tp(tip + sw * 6.0)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var s := 0.18 if rear else 0.0
	ln(from, to, dk("gambeson", s), arm_w + 0.2)
	dln(from.lerp(to, 0.5) + Vector2(-0.8, -0.6), from.lerp(to, 0.5) + Vector2(0.8, 0.6), dk("gambeson", s + 0.25), 0.5)
	dot(to, 1.4, dk("skin", s))
