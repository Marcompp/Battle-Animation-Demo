extends "res://scripts/characters/character.gd"
## The hylian hero: a young swordsman with pointed ears and fair hair, in a green tunic belted
## at the waist and a long green cap whose tip trails behind him, pale leggings, brown boots and
## gauntlets, a straight sword in the front hand and a blue kite shield on the rear arm. Pose
## key "guard" (0 to 1) brings the shield round in front of him (CRITS "block" uses it when
## Aegis takes a blow); "glow" (0 to 1) charges the blade with light.


func _init() -> void:
	arm_w = 2.2
	leg_w = 2.4
	waist = 2.4
	chest = 3.0
	arm2_rest = 100


func poses() -> Dictionary:
	return {
		"idle": {"lean": 6, "crouch": 2, "stance": 6, "arm": 56, "sword": -36, "arm2": 74},
		"ready": {"lean": 14, "crouch": 4, "stance": 9, "arm": 36, "sword": -14, "arm2": 40},
		"run": {"lean": 30, "crouch": 3, "arm": 120, "sword": 166, "arm2": 60},
		"run2": {"lean": 28, "crouch": 1, "arm": 114, "sword": 172, "arm2": 66},
		"crit_ready": {"lean": 4, "crouch": 2, "stance": 7, "arm": -76, "sword": -90, "arm2": 30},
		"crit_dash": {"arm": 150, "sword": 178, "arm2": 40, "guard": 0.5},
		"charge": {"arm": 24, "sword": 4, "arm2": 30, "guard": 0.6},
		"hurt": {"arm": 86, "sword": 124, "arm2": 110},
		"dodge": {"arm": 50, "sword": -30, "guard": 1.0},
		"jump": {"arm": -70, "sword": -86, "arm2": 20},
		"fallen": {"arm": 100, "sword": 150, "arm2": 150},
	}


## The kite shield on the rear arm: blue, a steel rim, a gold device in a diamond.
func shield(at: Vector2, s: float) -> void:
	var u := Vector2(0, -1)
	var r := Vector2(1, 0)
	var pts := [at + u * 4.0 * s - r * 2.8 * s, at + u * 4.4 * s + r * 2.8 * s, at + r * 3.0 * s + u * 1.0 * s, at - u * 4.6 * s, at - r * 3.0 * s + u * 1.0 * s]
	poly(pts, "steel")
	var inner: Array = []
	for v: Vector2 in pts:
		inner.append(at + (v - at) * 0.78)
	poly(inner, "shield")
	dpoly([at + u * 2.0 * s, at + r * 1.2 * s, at - u * 1.0 * s, at - r * 1.2 * s], "gold")
	ddot(at + u * 0.5 * s, 0.4 * s, "shield")
	dln(at + u * 3.2 * s - r * 2.0 * s, at + u * 3.4 * s + r * 1.2 * s, dk("shield", -0.35), 0.5)


func behind() -> void:
	# the tip of the cap, trailing back
	var s := sin(f.t * 3.5) * 0.6
	ribbon([h(-2.6, -2.6), h(-5.6 - hf * 0.4, -1.6 + s), h(-8.2 - hf * 0.9, 0.6 + s), h(-9.6 - hf * 1.2, 2.8)], "cap", 2.6, 0.8)


## The shield goes on the rear arm, behind the body, unless it is held up in front.
func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	if rear and float(p.get("guard", 0.0)) < 0.5:
		shield(back + Vector2(-0.4, 0.4), 1.0)
	var s := 0.2 if rear else 0.0
	ln(hip, k, dk("pants", s), leg_w + 0.2)
	ln(k, ft + Vector2(0, -1), dk("pants", s), leg_w)
	ln(k.lerp(ft, 0.35), ft + Vector2(0, -1), dk("boots", s), leg_w + 0.5)
	dln(k.lerp(ft, 0.35) - Vector2(1.4, 0), k.lerp(ft, 0.35) + Vector2(1.6, 0), dk("boots", s + 0.25), 0.7)  # the cuff
	shoe(k, ft, rear, "boots")


func torso() -> void:
	trunk("tunic")
	# the hem, to mid-thigh
	poly([b(-waist - 0.3, 0.6), b(waist + 0.4, 0.6), b(waist + 1.4 + hf * 0.1, -3.6), b(0.4, -3.0), b(-waist - 1.2 - hf * 0.3, -3.6)], "tunic")
	dpoly([b(0.4, -3.0), b(waist + 1.4, -3.6), b(waist + 0.4, 0.6), b(1.0, 0.6)], "tunic2")
	ln(b(-waist - 0.1, 0.6), b(waist + 0.1, 0.8), "belt", 1.2)
	ddot(b(0.8, 0.7), 0.7, "gold")
	dln(b(-chest + 0.6, 8.0), b(waist - 0.2, 1.2), "belt", 0.7)  # the baldric
	dpoly([b(-0.8, 8.8), b(1.6, 8.8), b(0.4, 7.4)], "pants")  # the undershirt at the neck


func face() -> void:
	skull()
	eye()
	dln(h(1.6, 2.0), h(2.6, 1.9), dk("skin", 0.35), 0.5)
	ear("skin", 5.2, 2.4)
	# fair hair under the cap, the fringe swept to the side
	poly([h(-3.2, 0.8), h(-3.0, -2.0), h(0.2, -2.6), h(3.4, -2.0), h(3.6, -0.6), h(2.4, -1.0), h(2.0, 0.2), h(1.0, -1.0), h(-0.8, 0.2), h(-1.6, 1.6)], "hair")
	dln(h(2.2, -1.4), h(3.0, 0.4), dk("hair", 0.2), 0.5)
	# the cap
	poly([h(-3.4, -1.2), h(-2.6, -3.6), h(0.4, -4.4), h(3.2, -3.0), h(3.4, -2.0), h(-0.4, -2.4)], "cap")
	dln(h(-2.6, -1.8), h(3.2, -2.2), dk("cap", 0.25), 0.6)


func weapon() -> void:
	var n := Vector2(sw.y, -sw.x)
	ln(hand - sw * 1.8, hand + sw * 0.8, "grip", 1.2)
	dot(hand - sw * 2.2, 0.8, "steel")
	ln(hand + sw * 1.0 + n * 2.0, hand + sw * 1.0 - n * 2.0, "steel", 1.0)
	var tip := blade(hand + sw * 1.4, sw, 10.6, 1.8)
	var g := float(p.get("glow", 0.0))
	if g > 0.0 and not mono:
		ln(hand + sw * 1.6, tip, Color(0.7, 0.95, 1.0, 0.45 * g), 3.4)
		dln(hand + sw * 1.6, tip, Color(1, 1, 1, 0.8 * g), 0.8)
		dot(tip, 1.2 + g * 1.4, Color(0.85, 1.0, 1.0, 0.7 * g))
	f._tip = tp(tip)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var s := 0.18 if rear else 0.0
	ln(from, from.lerp(to, 0.4), dk("tunic", s), arm_w + 0.3)  # short tunic sleeve
	ln(from.lerp(to, 0.4), to, dk("pants", s), arm_w - 0.1)  # the undershirt
	ln(from.lerp(to, 0.72), to, dk("glove", s), arm_w + 0.3)  # gauntlet
	dot(to, 1.5, dk("glove", s))


func front() -> void:
	var g := float(p.get("guard", 0.0))
	if g >= 0.5:
		shield(b(4.6 + g, 5.4), 1.05)
