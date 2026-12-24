extends "res://scripts/characters/character.gd"
## A thief: slight and quick, a charcoal hood and a scarf over the nose and mouth leaving only
## the eyes, a short ragged cape, a patched leather jerkin, soft boots, a bulging sack of loot
## slung on the back, and a dirk. "coin" (true) shows a stolen purse in the rear hand.


func _init() -> void:
	arm_w = 2.0
	leg_w = 2.2
	waist = 2.2
	chest = 2.7
	arm2_rest = 140


func poses() -> Dictionary:
	return {
		"idle": {"lean": 10, "crouch": 3, "stance": 5, "arm": 50, "sword": -20, "arm2": 120},
		"ready": {"lean": 22, "crouch": 6, "stance": 9, "arm": 24, "sword": -10, "arm2": 150, "nod": -8},
		"run": {"lean": 42, "crouch": 5, "arm": 140, "sword": 175, "arm2": 170, "nod": -24},
		"run2": {"lean": 40, "crouch": 3, "arm": 135, "sword": 178, "arm2": 175, "nod": -24},
		"windup": {"lean": -4, "arm": -130, "sword": -110, "arm2": 30},
		"slash": {"lean": 32, "arm": 24, "sword": 40, "arm2": 170, "nod": -14},
		"slash_up": {"arm2": 160},
		"thrust": {"lean": 30, "arm": 2, "sword": 0, "arm2": 170, "nod": -16},
		"crit_ready": {"lean": 6, "crouch": 4, "stance": 8, "arm": -24, "sword": -64, "arm2": 150},
		"jump": {"lean": 10, "arm": -40, "sword": 20, "arm2": 160, "kick": 0.4, "kang": 60.0},
		"hurt": {"arm2": 120},
	}


func behind() -> void:
	# the loot sack, slung high on the back
	var s := sin(f.t * 3.0) * 0.3
	var m := b(-chest - 1.6, 6.4 + s)
	poly([m + Vector2(-2.6, -3.0), m + Vector2(1.6, -3.6), m + Vector2(3.0, 0.4), m + Vector2(1.6, 3.4), m + Vector2(-2.4, 3.2), m + Vector2(-3.6, 0.0)], "sack")
	dln(m + Vector2(-1.0, -3.0), m + Vector2(1.4, 2.6), dk("sack", 0.25), 0.6)
	ddot(m + Vector2(-1.4, 1.6), 0.6, "gold")
	ln(m + Vector2(1.2, -3.6), m + Vector2(0.4, -5.2), "sack", 1.2)  # the neck, tied
	# the ragged cape
	var cs := sin(f.t * 4.0) * 0.6
	poly([b(-1.4, 9.0), b(1.0, 8.8), b(-2.0, 4.0), hip + Vector2(-3.8 - hf * 0.9, 3.0 + cs), hip + Vector2(-5.0 - hf * 1.2, 4.6 - cs), hip + Vector2(-6.4 - hf * 1.4, 3.4 + cs), b(-chest - 1.4, 6.0)], "cloak")


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var s := 0.2 if rear else 0.0
	ln(hip, k, dk("pants", s), leg_w + 0.1)
	ln(k, ft + Vector2(0, -1), dk("pants", s), leg_w - 0.1)
	ln(k.lerp(ft, 0.3), ft + Vector2(0, -1), dk("boots", s), leg_w + 0.3)
	dln(k.lerp(ft, 0.55) - Vector2(1.0, 0), k.lerp(ft, 0.55) + Vector2(1.2, 0), dk("boots", s + 0.3), 0.5)
	shoe(k, ft, rear, "boots")


func torso() -> void:
	trunk("tunic")
	poly([b(-waist, 1.0), b(waist, 1.0), b(waist + 0.6 + hf * 0.1, -2.4), b(-waist - 0.8 - hf * 0.3, -2.4)], "tunic")
	dpoly([b(-1.6, 6.0), b(0.2, 6.2), b(0.0, 4.4), b(-1.6, 4.4)], "tunic2")  # a patch
	ln(b(-waist - 0.1, 1.0), b(waist + 0.1, 1.0), "belt", 1.2)
	ln(b(-chest + 0.4, 8.0), b(waist, 1.2), "belt", 0.8)  # the sack's strap
	dot(b(1.6, -0.4), 1.2, "purse")


func face() -> void:
	skull()
	dln(h(1.4, -0.6), h(2.4, -0.6), "eye", 1.0)
	# the scarf over nose and mouth
	poly([h(-1.0, 0.2), h(3.6, 0.2), h(3.4, 2.6), h(1.0, 3.6), h(-2.4, 3.0)], "scarf")
	dln(h(0.4, 1.2), h(3.2, 1.4), dk("scarf", 0.3), 0.5)
	# the hood
	poly([h(-3.8, 2.6), h(-4.0, -1.0), h(-2.4, -4.0), h(1.0, -4.4), h(3.4, -2.8), h(3.8, -1.4), h(1.2, -1.8), h(-0.6, -1.2), h(-1.6, 2.0)], "cloak")
	ribbon([h(-3.6, -1.4), h(-5.4 - hf * 0.5, 0.4), h(-6.4 - hf * 0.9, 2.6)], "cloak", 1.8, 0.8)


func weapon() -> void:
	var n := Vector2(sw.y, -sw.x)
	ln(hand - sw * 1.6, hand + sw * 1.0, "grip", 1.3)
	ln(hand + sw * 1.0 + n * 1.6, hand + sw * 1.0 - n * 1.6, "steel", 0.9)
	poly([hand + sw * 1.2 + n * 0.9, hand + sw * 7.0 + n * 0.8, hand + sw * 9.6, hand + sw * 7.0 - n * 0.8, hand + sw * 1.2 - n * 0.9], "blade")
	dln(hand + sw * 1.6, hand + sw * 8.8, "blade_hi", 0.5)
	f._tip = f._tp(hand + sw * 9.6)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var s := 0.15 if rear else 0.0
	ln(from, to, dk("tunic", s), arm_w)
	ln(from.lerp(to, 0.6), to, dk("glove", s), arm_w + 0.3)
	dot(to, 1.3, dk("glove", s))
	if rear and p.get("coin", false):
		dot(to + Vector2(0.4, 1.4), 1.6, "purse")
		ddot(to + Vector2(0.6, 1.0), 0.5, "gold")
