extends "res://scripts/characters/character.gd"
## A toy soldier, life size: a tall black hat with a gold badge, round red cheeks, a red
## coat with white crossed belts, legs that do not bend, a pop gun with a bayonet, and a
## brass key in his back. "key" is how far it has turned (radians); "sway" rocks all of
## him on his feet (degrees).


func _init() -> void:
	arm_w = 2.6
	leg_w = 3.0
	waist = 3.2
	chest = 3.5
	arm2_rest = 84


func poses() -> Dictionary:
	return {
		"idle": {"lean": 0, "crouch": 0, "stance": 2, "arm": 24, "sword": -82, "arm2": 88},
		"ready": {"lean": 2, "crouch": 0, "stance": 6, "arm": 50, "sword": -14},
		"run": {"lean": 2, "crouch": 0, "stance": 7, "arm": 56, "sword": -10},
		"run2": {"lean": 2, "crouch": 0, "stance": 2, "arm": 56, "sword": -10},
		"windup": {"lean": -8, "crouch": 0, "arm": -100, "sword": -140},
		"slash": {"lean": 20, "crouch": 1, "arm": 28, "sword": 24},
		"lowwind": {"lean": 10, "crouch": 1, "arm": 110, "sword": 158},
		"slash_up": {"lean": -4, "crouch": 0, "arm": -30, "sword": -50},
		"thrust_wind": {"lean": -6, "crouch": 0, "arm": 120, "sword": -4},
		"thrust": {"lean": 16, "crouch": 1, "stance": 10, "arm": 14, "sword": -2},
		"crit_ready": {"lean": -2, "crouch": 0, "stance": 2, "arm": 4, "sword": -72, "arm2": -60},
		"charge": {"lean": 12, "crouch": 0, "arm": 30, "sword": 0},
		"crouch_low": {"lean": 10, "crouch": 3, "arm": 110, "sword": -20},
		"jump": {"crouch": 0, "arm": -90, "sword": -130},
		"dodge": {"lean": -24, "crouch": 0, "arm": 60, "sword": -20},
		"hurt": {"lean": -18, "crouch": 0, "arm": 70, "sword": -40},
		"fallen": {"lean": -30, "crouch": 5, "arm": 60, "sword": -8},
	}


func animate(q: Dictionary) -> Dictionary:
	var s := float(q.get("sway", 0.0))
	if s == 0.0:
		return q
	q = q.duplicate()
	q["lean"] = float(q["lean"]) + s
	return q


func _skeleton() -> void:
	super()
	both_hands(-7.0, 8.0)


func behind() -> void:
	# the key: a stem and two loops, turning, so they narrow and widen
	var u := b(-3.0, 4.6)
	var e := b(-6.6, 4.8)
	ln(u, e, "gold", 1.4)
	var w := cos(float(p.get("key", f.t * 1.6)))
	for s: float in [-1.0, 1.0]:
		var m := e - fwd * 1.0 + up * w * 2.7 * s
		dot(m, 1.2 + absf(w) * 0.9, "gold")
		ddot(m, 0.3 + absf(w) * 0.6, dk("gold", 0.55))


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	# straight as a chair's
	var q: Variant = dk("pants", 0.2) if rear else "pants"
	var a := hip + Vector2(-0.8 if rear else 0.8, 0)
	ln(a, ft + Vector2(0, -1), q, leg_w)
	dln(a.lerp(ft, 0.15) + Vector2(0.2, 0), ft + Vector2(0.2, -4.0), "red", 0.7)
	ln(a.lerp(ft, 0.66), ft + Vector2(0, -1), dk("boots", 0.2) if rear else "boots", leg_w + 0.2)
	foot(k, ft, rear)


func torso() -> void:
	trunk("red")
	poly([b(-3.2, 1.0), b(-0.4, 1.0), hip + Vector2(-1.6, 4.2), hip + Vector2(-4.6 - hf * 0.2, 4.2)], "red2")
	dln(b(-2.8, 7.8), b(2.8, 1.6), "white", 1.4)
	dln(b(3.0, 7.6), b(-2.6, 1.6), "white", 1.4)
	ddot(b(0.2, 4.6), 1.1, "gold")
	ln(b(-3.2, 0.9), b(3.2, 0.9), "white", 1.4)


func face() -> void:
	ln(b(0.2, 8.0), head, "skin", 2.4)
	ln(b(-2.0, 8.7), b(2.4, 8.6), "gold", 1.3)
	dot(h(0, 0.2), 3.3, "skin")
	ddot(h(0.6, 1.3), 1.1, "cheek")
	ddot(h(1.8, -0.4), 0.8, "eye")
	dln(h(1.0, -1.7), h(2.6, -1.8), "hair", 0.7)
	ln(h(1.6, 1.4), h(3.7, 0.9), "hair", 0.8)
	# the join of his jaw
	dln(h(1.2, 2.2), h(1.2, 3.3), dk("skin", 0.4), 0.5)
	poly([h(-3.5, -1.2), h(-3.0, -3.0), h(-1.8, 1.2), h(-3.0, 1.0)], "hair")
	# the hat
	poly([h(-3.5, -1.8), h(-3.9, -8.4), h(3.5, -8.8), h(3.2, -2.2)], "hat")
	ln(h(-3.4, -2.0), h(4.6, -2.5), "gold", 1.0)
	ln(h(-3.8, -8.4), h(3.4, -8.8), "gold", 0.8)
	ddot(h(1.4, -5.4), 1.3, "gold")
	ln(h(1.6, -8.8), h(1.6, -12.2), "red", 1.7)
	dot(h(1.6, -12.4), 1.2, "white")


func weapon() -> void:
	if p.get("noweapon", false):
		return
	var e := Vector2(-sw.y, sw.x)
	var m := hand + sw * 9.0
	# the stock, the barrel and the bayonet
	poly([hand - sw * 1.0 - e * 0.8, hand - sw * 7.0 - e * 0.4, hand - sw * 7.4 + e * 2.8, hand - sw * 1.0 + e * 1.2], "wood")
	ln(hand - sw * 1.4, hand + sw * 6.0, "wood", 2.0)
	ln(hand + sw * 1.0 - e * 0.7, m - e * 0.7, "iron", 1.5)
	dln(hand + sw * 3.0 - e * 0.9, hand + sw * 4.4 - e * 0.9, "gold", 1.4)
	poly([m - e * 0.1, m - e * 1.4, m + sw * 8.0 - e * 0.6], "blade")
	dln(m - e * 0.9, m + sw * 7.0 - e * 0.7, "blade_hi", 0.5)
	f._tip = f._tp(m + sw * 7.6 - e * 0.6)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var q: Variant = dk("red", 0.22) if rear else "red"
	ln(from, to, q, arm_w)
	ln(from + Vector2(-1.9, -1.2), from + Vector2(1.9, -1.2), "gold", 1.4)
	ln(from.lerp(to, 0.7), from.lerp(to, 0.84), "white", 2.8)
	dot(to, 1.6, "skin" if not rear else dk("skin", 0.15))
