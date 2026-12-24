extends "res://scripts/characters/character.gd"
## A secutor, the gladiator who does the chasing: an egg of a helmet with nothing on it
## for a net to catch, two round holes to see out of, a tall red shield, a quilted sword arm,
## one greave and a short sword. "bash" holds the shield in front of everything.


func _init() -> void:
	arm_w = 3.0
	leg_w = 3.0
	waist = 3.0
	chest = 4.0
	arm2_rest = 10


func poses() -> Dictionary:
	return {
		"idle": {"lean": 2, "crouch": 1, "stance": 6, "arm": 70, "sword": -20, "arm2": 24},
		"ready": {"lean": 10, "crouch": 4, "stance": 9, "arm": 150, "sword": -4, "arm2": 6},
		"run": {"arm2": 0, "arm": 140, "sword": 0},
		"run2": {"arm2": 2, "arm": 136, "sword": 2},
		"windup": {"arm": -130, "sword": -110, "arm2": 6},
		"slash": {"arm": 24, "sword": 34, "arm2": 130},
		"lowwind": {"arm": 120, "sword": 130, "arm2": 4},
		"slash_up": {"arm": -34, "sword": -56, "arm2": 130},
		"thrust_wind": {"arm": 160, "sword": 0, "arm2": 0},
		"thrust": {"arm": 6, "sword": 0, "arm2": 120},
		"crit_ready": {"lean": -2, "crouch": 1, "stance": 7, "arm": -40, "sword": -80, "arm2": 20},
		"jump": {"arm": -100, "sword": -110, "arm2": 20},
		"dodge": {"arm": 110, "sword": 40, "arm2": 0},
		"hurt": {"arm": 60, "sword": 20, "arm2": 140},
		"fallen": {"arm": 76, "sword": 4, "arm2": 150},
	}


## The shield, side on to three-quarters, with its bronze boss.
func shield() -> void:
	var m := back + Vector2(1.6, 0.8)
	var v := fwd.lerp(Vector2.RIGHT, 0.6).normalized()
	var u := Vector2(v.y, -v.x)
	poly([m - v * 3.6 + u * 7.6, m + v * 2.6 + u * 7.8, m + v * 4.2 + u * 6.4, m + v * 4.2 - u * 6.8, m + v * 2.6 - u * 8.2, m - v * 3.6 - u * 8.0], "shield")
	dln(m - v * 3.2 + u * 7.2, m + v * 3.6 + u * 7.0, "gold", 0.9)
	dln(m - v * 3.2 - u * 7.6, m + v * 3.6 - u * 7.4, "gold", 0.9)
	dln(m + v * 0.4 + u * 6.4, m + v * 0.4 - u * 6.8, "gold", 0.6)
	for s: float in [-1.0, 1.0]:
		dln(m + v * 0.4 + u * s * 2.4, m + v * 3.2 + u * s * 5.4, "gold", 0.6)
		dln(m + v * 0.4 + u * s * 2.4, m - v * 2.4 + u * s * 5.4, "gold", 0.6)
	ddot(m + v * 0.6, 1.9, "gold")
	ddot(m + v * 0.9 + u * 0.4, 0.8, "blade_hi")


func behind() -> void:
	if not p.get("bash", false):
		shield()


func front() -> void:
	if p.get("bash", false):
		shield()


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var q: Variant = dk("skin", 0.18) if rear else "skin"
	ln(hip, k, q, leg_w + 0.4)
	ln(k, ft + Vector2(0, -1), q, leg_w - 0.3)
	if not rear:
		ln(k.lerp(ft, 0.05), k.lerp(ft, 0.85), "gold", leg_w + 0.1)
		dln(k.lerp(ft, 0.1) + Vector2(0.8, 0), k.lerp(ft, 0.8) + Vector2(0.8, 0), "blade_hi", 0.6)
	else:
		ln(k.lerp(ft, 0.5), k.lerp(ft, 0.8), dk("wrap", 0.2), leg_w - 0.1)
	foot(k, ft, rear)


func torso() -> void:
	trunk("skin")
	dln(b(0.0, 5.0), b(3.4, 4.8), dk("skin", 0.22), 0.7)
	dln(b(1.0, 3.8), b(1.0, 2.0), dk("skin", 0.22), 0.7)
	var fl := hf * 0.4
	poly([b(-2.9, 1.2), b(3.0, 1.2), hip + Vector2(3.8, 3.8), hip + Vector2(1.0, 6.2), hip + Vector2(-1.4 - fl, 4.4), hip + Vector2(-3.8 - fl, 4.6)], "cloth")
	poly([b(-3.1, 2.4), b(3.2, 2.4), b(3.1, 0.2), b(-3.0, 0.2)], "belt")
	for i in 3:
		ddot(b(-1.8 + i * 1.9, 1.3), 0.7, "gold")


func face() -> void:
	ln(b(0.2, 8.0), head, "skin", 2.4)
	poly([h(-3.6, 0.2), h(-3.2, -3.0), h(-0.8, -5.0), h(1.8, -4.6), h(3.6, -2.0), h(3.9, 1.0), h(2.8, 4.0), h(0.4, 4.4), h(-2.0, 3.2), h(-4.6, 4.0)], "helm")
	# a low smooth fin, front to back
	poly([h(-3.6, -2.4), h(-1.6, -6.4), h(1.4, -6.4), h(3.0, -3.8), h(0.6, -5.0)], "helm2")
	dln(h(-3.2, -0.4), h(-1.0, 3.2), "helm2", 1.0)
	dln(h(0.0, -3.8), h(2.4, -2.6), "blade_hi", 0.8)
	ddot(h(1.6, -0.6), 1.2, "helm2")
	ddot(h(1.7, -0.6), 0.8, "eye")
	ddot(h(3.6, -0.5), 0.6, "eye")


func weapon() -> void:
	ln(hand - sw * 2.4, hand + sw * 1.0, "grip", 1.5)
	dot(hand - sw * 2.8, 1.2, "gold")
	var n := Vector2(sw.y, -sw.x)
	ln(hand + sw * 1.3 - n * 1.8, hand + sw * 1.3 + n * 1.8, "gold", 1.4)
	f._tip = f._tp(blade(hand + sw * 1.6, sw, 11.0, 2.7))


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	if rear:
		ln(from, to, dk("skin", 0.15), arm_w)
		dot(to, 1.7, dk("skin", 0.15))
		return
	ln(from, to, "wrap", arm_w + 0.4)
	var n := (to - from).normalized().orthogonal() * 1.6
	for i in 4:
		var m := from.lerp(to, 0.2 + i * 0.2)
		dln(m - n, m + n, "belt", 0.6)
	dot(to, 1.7, "skin")
