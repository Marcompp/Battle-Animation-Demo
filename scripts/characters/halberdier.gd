extends "res://scripts/characters/character.gd"
## A town halberdier: a kettle hat over a mail hood, a breastplate, a coat half green and
## half white, and a halberd: a spike at the end of it, an axe on one side and a hook on
## the other. "flip" turns the hook to the front.


func _init() -> void:
	arm_w = 2.7
	leg_w = 2.7
	waist = 2.9
	chest = 3.6


func poses() -> Dictionary:
	return {
		"idle": {"lean": 0, "crouch": 0, "stance": 5, "arm": 20, "sword": -86, "arm2": 100},
		"ready": {"lean": 8, "crouch": 3, "stance": 9, "arm": 62, "sword": -24},
		"run": {"arm": 110, "sword": -26},
		"run2": {"arm": 106, "sword": -24},
		"windup": {"arm": -104, "sword": -146},
		"slash": {"arm": 28, "sword": 24},
		"lowwind": {"arm": 112, "sword": 160},
		"slash_up": {"arm": -34, "sword": -54},
		"thrust_wind": {"arm": 124, "sword": -4},
		"thrust": {"arm": 12, "sword": -2},
		"crit_ready": {"lean": -2, "crouch": 0, "stance": 6, "arm": -6, "sword": -84, "arm2": 100},
		"jump": {"arm": -90, "sword": -130},
		"hurt": {"arm": 70, "sword": -34},
		"fallen": {"arm": 60, "sword": -4},
	}


func _skeleton() -> void:
	super()
	both_hands(-9.0, 7.0)


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	# one leg of each colour
	var q: Variant = dk("white", 0.2) if rear else "tunic"
	ln(hip, k, q, leg_w + 0.4)
	ln(k, ft + Vector2(0, -1), q, leg_w - 0.2)
	foot(k, ft, rear)
	dot(k, 1.5, "steel2" if rear else "steel")


func torso() -> void:
	trunk("tunic")
	var fl := hf * 0.35
	poly([b(-2.9, 1.0), b(0.2, 1.0), hip + Vector2(0.4 - fl * 0.5, 5.4), hip + Vector2(-4.4 - fl, 5.4)], "white")
	poly([b(0.2, 1.0), b(2.9, 1.0), hip + Vector2(4.4, 5.2), hip + Vector2(0.4 - fl * 0.5, 5.4)], "tunic")
	# the breastplate
	poly([b(-3.4, 7.6), b(-2.4, 8.7), b(2.6, 8.6), b(4.1, 6.4), b(3.8, 3.4), b(2.7, 1.6), b(-2.7, 1.6)], "steel")
	dln(b(2.0, 8.2), b(2.8, 2.4), "blade_hi", 0.9)
	dln(b(-2.8, 7.0), b(-2.4, 2.0), "steel2", 1.2)
	ln(b(-2.9, 1.0), b(3.0, 1.0), "belt", 1.4)
	ddot(b(1.8, 1.0), 0.9, "gold")


func face() -> void:
	skull()
	# the mail hood, down over the shoulders
	poly([h(-3.5, -1.6), h(0.0, -2.4), h(-0.2, 1.8), h(1.8, 3.0), h(2.8, 5.0), h(-3.6, 5.2), h(-4.0, 2.0)], "mail")
	for i in 3:
		dln(h(-3.0 + i * 0.4, 0.2 + i * 1.5), h(-0.6 + i * 0.8, 0.4 + i * 1.5), "steel2", 0.5)
	eye()
	dln(h(1.6, 2.0), h(2.8, 1.9), "hair", 0.9)
	# the kettle hat
	poly([h(-3.5, -2.2), h(-3.0, -4.4), h(-0.4, -5.6), h(2.4, -4.6), h(3.2, -2.4)], "steel")
	poly([h(-6.0, -0.9), h(-3.6, -2.7), h(3.4, -2.9), h(6.4, -1.5), h(3.0, -1.7), h(-3.0, -1.4)], "steel")
	dln(h(-5.2, -1.2), h(5.6, -1.7), "steel2", 0.7)
	dln(h(0.4, -5.0), h(2.0, -3.4), "blade_hi", 0.7)


func weapon() -> void:
	if p.get("noweapon", false):
		return  # thrown (_javelin): the hands are empty
	var e := Vector2(-sw.y, sw.x)  # the axe's side
	if p.get("flip", false):
		e = -e
	var u := hand + sw * 11.0
	ln(hand - sw * 12.0, u + sw * 2.0, "grip", 1.4)
	ln(hand + sw * 6.0, u, "steel2", 1.5)
	# the axe
	poly([u - sw * 0.6 + e * 0.4, u - sw * 2.6 + e * 4.6, u + sw * 0.4 + e * 5.6, u + sw * 4.0 + e * 4.8, u + sw * 2.6 + e * 0.4], "blade")
	dln(u - sw * 2.4 + e * 4.7, u + sw * 0.4 + e * 5.4, "blade_hi", 0.8)
	dln(u + sw * 0.4 + e * 5.4, u + sw * 3.8 + e * 4.7, "blade_hi", 0.8)
	# the hook
	poly([u + sw * 2.4 - e * 0.4, u + sw * 1.8 - e * 3.4, u - sw * 1.4 - e * 5.0, u - sw * 0.2 - e * 2.4, u - sw * 0.2 - e * 0.4], "blade")
	# the spike
	poly([u + sw * 2.0 + e * 1.1, u + sw * 2.0 - e * 1.1, u + sw * 10.0], "blade")
	dln(u + sw * 2.4, u + sw * 9.0, "blade_hi", 0.5)
	f._tip = f._tp(u + sw * 9.5)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	ln(from, to, dk("white", 0.2) if rear else "tunic", arm_w)
	dot(from, 2.2, "steel2" if rear else "steel")
	ln(from.lerp(to, 0.6), from.lerp(to, 0.9), "steel2" if rear else "steel", 2.6)
	dot(to, 1.6, dk("skin", 0.15) if rear else "skin")
