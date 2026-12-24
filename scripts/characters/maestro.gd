extends "res://scripts/characters/character.gd"
## A maestro: a shock of white hair, a black tailcoat with long tails, white tie, and a
## slender baton with a cork handle. Both arms conduct, so most poses aim the rear one too.


func _init() -> void:
	arm_w = 2.2
	waist = 2.6
	chest = 3.1
	arm2_rest = 110


func poses() -> Dictionary:
	return {
		"idle": {"lean": -2, "crouch": 0, "stance": 3, "arm": 60, "sword": 20, "arm2": 110},
		"ready": {"lean": 0, "crouch": 1, "stance": 6, "arm": 10, "sword": -30, "arm2": 30},
		"cast": {"lean": -4, "crouch": 0, "stance": 6, "arm": -60, "sword": -80, "arm2": -40},
		"cast_up": {"lean": 10, "crouch": 2, "stance": 7, "arm": 24, "sword": 50, "arm2": 40},
		"crit_ready": {"lean": -8, "crouch": 0, "stance": 4, "arm": -100, "sword": -100, "arm2": -80},
		"windup": {"lean": -6, "arm": -110, "sword": -120, "arm2": -60},
		"slash": {"lean": 14, "stance": 10, "arm": 20, "sword": 30, "arm2": 150},
		"thrust": {"lean": 16, "stance": 11, "arm": 0, "sword": 0, "arm2": 160, "ext": 1.0},
		"run": {"lean": 16, "arm": 60, "sword": 10, "arm2": 130, "hair": 4},
		"run2": {"lean": 15, "arm": 66, "sword": 16, "arm2": 120, "hair": 5},
		"dodge": {"lean": -20, "arm": 40, "sword": -20, "arm2": 150},
		"hurt": {"lean": -16, "arm": 70, "sword": 90, "arm2": 150},
		"fallen": {"arm": 90, "sword": 150, "arm2": 160},
	}


func behind() -> void:
	# the tails, and the hair blown back
	var s := sin(f.t * 2.4) * 0.3
	poly([b(-2.8, 1.6), b(0.2, 1.0), hip + Vector2(-0.6 - hf * 0.3, 7.6), hip + Vector2(-2.0 - hf * 0.6, 6.0), hip + Vector2(-4.4 - hf * 0.8 + s, 8.6 - hf * 0.2)], "tunic2")


func torso() -> void:
	trunk("tunic")
	poly([b(0.0, 8.6), b(2.9, 8.2), b(2.8, 3.2), b(1.0, 2.0)], "shirt")
	dln(b(1.2, 6.8), b(1.4, 3.6), dk("shirt", 0.15), 0.5)
	poly([b(1.0, 8.8), b(2.8, 9.2), b(2.8, 8.2), b(1.0, 8.4)], "shirt")  # the white tie
	dpoly([b(1.4, 8.2), b(2.4, 8.6), b(2.4, 7.8)], dk("shirt", 0.1))
	dln(b(-0.2, 8.4), b(1.2, 1.0), "tunic2", 0.9)


func face() -> void:
	# the mane, standing out every way
	var w := hf * 0.5 + sin(f.t * 5.0) * 0.3
	poly([h(-1.0, -3.2), h(-3.4 - w, -4.8), h(-3.0 - w, -3.0), h(-5.6 - w, -2.6), h(-3.8 - w, -1.2), h(-5.6 - w, 0.8), h(-3.4, 1.0), h(-4.0 - w, 3.0), h(-1.8, 1.4)], "hair")
	skull()
	eye()
	poly([h(-3.2, 1.0), h(-3.4, -1.8), h(-1.6, -3.6), h(1.0, -3.8), h(2.6, -2.8), h(0.6, -2.4), h(-1.4, -0.6), h(-1.8, 1.4)], "hair")
	poly([h(0.2, -3.6), h(-0.6, -5.4), h(1.4, -4.0), h(2.4, -5.2), h(2.4, -3.2)], "hair")
	dln(h(1.0, -1.4), h(2.6, -1.6), "hair", 0.8)  # the brow
	dln(h(1.8, 1.8), h(3.0, 1.6), dk("skin", 0.3), 0.6)


func weapon() -> void:
	ln(hand - sw * 1.6, hand + sw * 0.6, "cork", 1.4)
	var tip := hand + sw * 10.0
	ln(hand + sw * 0.6, tip, "baton", 0.7)
	f._tip = f._tp(tip)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	ln(from, to, "arm2" if rear else "arm", arm_w)
	ln(from.lerp(to, 0.82), from.lerp(to, 0.94), "shirt", 2.2)
	dot(to, 1.4, dk("skin", 0.15) if rear else "skin")
