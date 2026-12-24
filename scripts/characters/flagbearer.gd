extends "res://scripts/characters/character.gd"
## A flagbearer: a long red braid, a steel gorget over a crimson brigandine studded with gold,
## a white shirt, and her company's colours, a long swallow-tailed banner nailed below the
## head of a spear. The banner streams back as she moves: "spread" (0 to 1) holds it out flat,
## "furl" (0 to 1) wraps it round the shaft.


func _init() -> void:
	arm_w = 2.3
	leg_w = 2.5
	waist = 2.5
	chest = 3.1


func poses() -> Dictionary:
	return {
		"idle": {"lean": 0, "crouch": 0, "stance": 5, "arm": 30, "sword": -84, "arm2": 100},
		"ready": {"lean": 8, "crouch": 3, "stance": 9, "arm": 50, "sword": -30},
		"run": {"arm": 90, "sword": -60, "spread": 0.6},
		"run2": {"arm": 86, "sword": -58, "spread": 0.6},
		"windup": {"arm": -100, "sword": -150},
		"slash": {"arm": 30, "sword": 24},
		"lowwind": {"arm": 110, "sword": 160},
		"slash_up": {"arm": -34, "sword": -54},
		"thrust_wind": {"arm": 140, "sword": -2, "furl": 0.6},
		"thrust": {"arm": 10, "sword": 0, "spread": 0.8},
		"charge": {"arm": 20, "sword": 4, "spread": 1.0},
		"crit_ready": {"lean": -4, "crouch": 0, "stance": 6, "arm": -20, "sword": -88, "arm2": 100, "spread": 1.0},
		"jump": {"arm": -60, "sword": -60},
		"dodge": {"arm": 80, "sword": -60},
		"hurt": {"arm": 70, "sword": -40},
		"fallen": {"arm": 60, "sword": -6, "furl": 1.0},
	}


func _skeleton() -> void:
	super()
	both_hands(-9.0, -3.0)


func behind() -> void:
	var s := sin(f.t * 2.2) * 0.8
	var r := h(-2.6, -1.0)
	ribbon([r, r + Vector2(-2.0 - hf * 0.4, 2.0), r + Vector2(-3.0 - hf * 0.9 + s * 0.5, 6.0 - hf * 0.3), r + Vector2(-3.4 - hf * 1.5 + s, 10.0 - hf * 0.6)], "hair", 2.0, 1.2)
	ddot(r + Vector2(-3.4 - hf * 1.5 + s, 10.0 - hf * 0.6), 0.9, "gold")


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var s := 0.2 if rear else 0.0
	ln(hip, k, dk("pants", s), leg_w + 0.2)
	ln(k, ft + Vector2(0, -1), dk("pants", s), leg_w)
	ln(k.lerp(ft, 0.1), ft + Vector2(0, -1), dk("boots", s), leg_w + 0.5)
	shoe(k, ft, rear, "boots")


func torso() -> void:
	trunk("tunic")
	var fl := hf * 0.3
	poly([b(-2.6, 1.6), b(2.6, 1.6), hip + Vector2(3.6, 4.4), hip + Vector2(-3.6 - fl, 4.4)], "tunic")
	for r in 3:
		for i in 3:
			ddot(b(-1.6 + i * 1.6, 2.4 + r * 2.0), 0.4, "gold")
	ln(b(-2.6, 1.4), b(2.6, 1.4), "belt", 1.4)
	ddot(b(1.4, 1.4), 0.7, "gold")
	# the gorget
	poly([b(-2.4, 9.2), b(2.6, 9.2), b(3.0, 7.6), b(-2.6, 7.6)], "steel")
	dln(b(-2.0, 8.0), b(2.6, 8.0), "blade_hi", 0.5)


func face() -> void:
	skull()
	poly([h(-3.4, 1.4), h(-3.6, -1.4), h(-1.4, -3.8), h(1.6, -3.8), h(3.3, -1.8), h(2.4, -1.6), h(0.4, -2.4), h(-1.0, -0.6), h(-1.6, 1.4)], "hair")
	eye()
	dln(h(1.8, 2.0), h(2.8, 1.9), dk("skin", 0.35), 0.5)


## The spear and its banner.
func weapon() -> void:
	var n := Vector2(sw.y, -sw.x)
	var top := hand + sw * 24.0
	ln(hand - sw * 9.0, top, "grip", 1.2)
	poly([top + n * 1.1, top + sw * 4.4, top - n * 1.1], "blade")
	dln(top, top + sw * 4.0, "blade_hi", 0.4)
	ddot(top - sw * 0.4, 0.8, "gold")
	f._tip = f._tp(top + sw * 4.4)
	banner(hand + sw * 23.0, hand + sw * 15.0)


## The banner, nailed along the shaft from a0 (top) to a1, its free end streaming back.
func banner(a0: Vector2, a1: Vector2) -> void:
	var fu := clampf(float(p.get("furl", 0.0)), 0.0, 1.0)
	var sp := clampf(float(p.get("spread", 0.0)), 0.0, 1.0)
	var t: float = f.t * 5.0
	var L := lerpf(10.0 + hf * 0.4, 13.0, sp) * (1.0 - fu * 0.85)
	var droop := lerpf(6.0, 0.6, sp) * (1.0 - fu)
	var w := Vector2(-L, droop)
	var top: Array = []
	var bot: Array = []
	for i in 5:
		var k := i / 4.0
		var wave := Vector2(0, sin(t - k * 3.0) * 1.2 * k * (1.0 - fu))
		top.append(a0 + w * k + wave)
		bot.push_front(a1 + w * k + wave + Vector2(0, k * 1.0))
	var notch := (Vector2(top[4]) + Vector2(bot[0])) * 0.5 - w.normalized() * 3.0 * (1.0 - fu)
	poly(top + [notch] + bot, "flag")
	if fu < 0.5:
		# a gold border along the shaft, and the emblem: a gold cross
		dln(a0 + w * 0.08, a1 + w * 0.08, "flag2", 1.0)
		var m: Vector2 = (Vector2(top[2]) + Vector2(bot[2])) * 0.5
		dln(m + Vector2(0, -2.2), m + Vector2(0, 2.2), "emblem", 1.0)
		dln(m + Vector2(-1.8, -0.6), m + Vector2(1.8, -0.6), "emblem", 1.0)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var s := 0.18 if rear else 0.0
	ln(from, to, dk("shirt", s), arm_w)
	ln(from, from.lerp(to, 0.35), dk("tunic", s), arm_w + 0.4)
	dot(to, 1.5, dk("glove", s))
