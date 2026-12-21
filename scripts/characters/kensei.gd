extends "res://scripts/characters/character.gd"
## A sword saint: silver hair in a high ponytail, an ivory kimono with a crimson
## collar, plum hakama. The katana stays in its scabbard until it is needed: "sheathed"
## keeps it there, and "out" 0..1 shows how much of the blade has been drawn. "both"
## puts the rear hand on the hilt too.


func _init() -> void:
	arm_w = 2.4
	waist = 2.4
	chest = 2.9
	arm2_rest = 150


func poses() -> Dictionary:
	return {
		"idle": {"lean": 2, "crouch": 1, "stance": 5, "arm": 62, "arm2": 74},
		"ready": {"lean": 6, "crouch": 3, "stance": 9, "arm": 38, "sword": -48, "both": true},
		"run": {"arm": 80, "arm2": 90, "sheathed": true},
		"run2": {"arm": 80, "arm2": 90, "sheathed": true},
		"windup": {"lean": -6, "crouch": 2, "stance": 8, "arm": -118, "sword": -140, "both": true},
		"slash": {"lean": 24, "both": true},
		"lowwind": {"both": true},
		"slash_up": {"lean": -6, "arm": -40, "sword": -66, "both": true},
		"crit_ready": {"lean": 10, "crouch": 5, "stance": 11, "arm": 60, "arm2": 72, "sheathed": true},
		"jump": {"arm": -40, "sword": -80, "both": true},
		"dodge": {"sheathed": true, "arm": 70, "arm2": 80},
		"flick": {"arm": 50, "sword": 70, "arm2": 100},
		"hurt": {"arm": 60, "sword": 22},
		"fallen": {"arm": 80, "sword": 12},
	}


func _skeleton() -> void:
	super()
	if p.get("both", false):
		back = hand - sw * 2.4


func behind() -> void:
	# the ponytail, high and long
	var s := sin(f.t * 2.2) * 0.8
	var r := h(-2.2, -2.8)
	ribbon([r, r + Vector2(-2.6 - hf * 0.4, -1.2), r + Vector2(-4.8 - hf * 0.9, 2.2 - hf * 0.3), r + Vector2(-5.4 - hf * 1.6 + s, 6.6 - hf * 0.7), r + Vector2(-4.6 - hf * 2.1 + s * 1.6, 10.6 - hf * 1.1)], "hair", 2.6, 1.2)


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	# hakama: wide, and pleated
	var q: Variant = dk("pants", 0.25) if rear else "pants"
	var lo := ft + Vector2(0, -1.6)
	poly([hip + Vector2(-1.8, 0), hip + Vector2(2.0, 0), k + Vector2(2.4, 0), lo + Vector2(2.9, 0), lo + Vector2(-2.9 - hf * 0.3, 0), k + Vector2(-2.2, 0)], q)
	dln(hip + Vector2(0.6, 1), lo + Vector2(0.6, -0.6), dk("pants", 0.35), 0.6)
	shoe(k, ft, rear, "boots")


func torso() -> void:
	trunk("tunic")
	dln(b(-0.8, 8.6), b(1.6, 4.4), "band", 1.0)
	dln(b(2.4, 8.4), b(0.2, 5.4), "band", 1.0)
	dln(b(-2.6, 6.6), b(-2.0, 2.4), "tunic2", 0.8)
	ln(b(-2.6, 0.9), b(2.6, 0.9), "belt", 2.0)
	ln(b(1.8, 1.0), b(-7.6, -2.8), "saya", 1.6)
	dln(b(-1.4, -0.3), b(-2.4, -0.7), "gold", 1.6)


func face() -> void:
	skull()
	poly([h(-3.4, 1.2), h(-3.6, -1.6), h(-1.6, -3.9), h(1.4, -3.8), h(3.2, -1.9), h(2.8, -1.0), h(0.6, -1.9), h(-0.8, -0.2), h(-1.6, 1.4)], "hair")
	ln(h(-0.9, -0.8), h(-1.0, 3.6), "hair", 1.1)  # a loose lock by the ear
	ddot(h(-2.6, -2.8), 1.1, "band")
	eye()
	dln(h(1.0, -1.3), h(2.5, -1.2), "hair2", 0.6)


func weapon() -> void:
	if p.get("sheathed", false):
		var o := float(p.get("out", 0.0))
		var d := (fwd * 0.93 + up * 0.37).normalized()
		var g := b(1.8, 1.0) + d * 3.0 * o
		if o > 0.0:
			ln(b(1.8, 1.0), g, "blade_hi", 1.1)
		ln(g, g + d * 4.4, "grip", 1.4)
		ddot(g, 1.1, "gold")
		f._tip = f._tp(g + d * 1.0)
		return
	ln(hand - sw * 3.4, hand + sw * 0.8, "grip", 1.4)
	var n := Vector2(sw.y, -sw.x)
	ln(hand + sw * 1.1 - n * 1.4, hand + sw * 1.1 + n * 1.4, "gold", 1.0)
	f._tip = f._tp(blade(hand + sw * 1.4, sw, 15.0, 1.5, 1.8))


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	# wide sleeves
	var v := (to - from).normalized()
	var n := Vector2(v.y, -v.x)
	poly([from + n * 1.3, from.lerp(to, 0.7) + n * 1.5, from.lerp(to, 0.62) - n * 2.7, from - n * 1.4], "arm2" if rear else "arm")
	ln(from.lerp(to, 0.6), to, dk("skin", 0.12) if rear else "skin", 1.7)
	dot(to, 1.4, dk("skin", 0.12) if rear else "skin")
