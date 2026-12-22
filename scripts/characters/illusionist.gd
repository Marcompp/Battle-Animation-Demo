extends "res://scripts/characters/character.gd"
## An illusionist: a tall black top hat with a violet band, a white masquerade mask with a
## plume, a violet-lined black cape, a tailcoat and white gloves, and a black wand tipped
## white at both ends.


func _init() -> void:
	arm_w = 2.2
	waist = 2.5
	chest = 3.0
	arm2_rest = 130


func poses() -> Dictionary:
	return {
		"idle": {"lean": 0, "crouch": 0, "stance": 4, "arm": 50, "sword": -40, "arm2": 130},
		"ready": {"lean": 2, "crouch": 1, "stance": 6, "arm": 20, "sword": -20, "arm2": 150},
		"cast": {"lean": -4, "crouch": 0, "stance": 6, "arm": -40, "sword": -60, "arm2": 170},
		"cast_up": {"lean": 10, "crouch": 2, "stance": 7, "arm": 4, "sword": 0, "arm2": 160, "ext": 0.6},
		"crit_ready": {"lean": -6, "crouch": 0, "stance": 4, "arm": -80, "sword": -90, "arm2": -150, "cape": 1.0},
		"windup": {"lean": -6, "arm": -110, "sword": -120, "arm2": 150},
		"slash": {"lean": 14, "stance": 10, "arm": 20, "sword": 20, "arm2": 160},
		"thrust": {"lean": 16, "stance": 11, "arm": 0, "sword": 0, "arm2": 160, "ext": 1.0},
		"run": {"lean": 16, "arm": 60, "sword": -20, "arm2": 140},
		"run2": {"lean": 15, "arm": 66, "sword": -14, "arm2": 130},
		"dodge": {"lean": -20, "arm": 40, "sword": -30, "arm2": -160, "cape": 0.7},
		"hurt": {"lean": -16, "arm": 70, "sword": 60, "arm2": 150},
		"fallen": {"arm": 90, "sword": 150, "arm2": 160},
	}


func behind() -> void:
	# the cape; "cape" (0 to 1) sweeps it up on the rear arm
	var cp := float(p.get("cape", 0.0))
	var s := sin(f.t * 2.0) * 0.5
	var r := sh - fwd * 1.0
	var lo := Vector2(hip.x - 3.0 - hf * 1.2 + s, -1.0)
	var lo2 := Vector2(hip.x - 1.2, -0.6)
	if cp > 0.0:
		lo = lo.lerp(back + Vector2(-1.0, 2.0), cp)
		lo2 = lo2.lerp(back + Vector2(3.0, 6.0), cp)
	poly([r + Vector2(1.4, 0.6), r + Vector2(-2.6, 0.0), lo, lo2], "cape")
	dpoly([r + Vector2(0.6, 0.0), lo.lerp(r, 0.15), lo, lo.lerp(lo2, 0.4)], "cape2")


func torso() -> void:
	trunk("tunic")
	poly([b(0.2, 8.6), b(2.9, 8.2), b(2.8, 3.6), b(1.2, 2.4)], "shirt")
	poly([b(1.0, 8.8), b(2.8, 9.2), b(2.8, 8.2), b(1.0, 8.4)], "cape2")  # bow tie
	dln(b(0.0, 8.4), b(1.2, 1.0), "cape2", 0.8)


func face() -> void:
	skull()
	poly([h(-3.2, 1.6), h(-3.4, -1.4), h(-0.8, -1.4), h(-1.4, 1.8)], "hair")
	eye()
	dln(h(2.0, 1.8), h(3.0, 1.6), dk("skin", 0.35), 0.6)
	# the mask, round the eye, and its plume
	poly([h(-0.6, -1.2), h(3.4, -1.4), h(3.3, 0.2), h(2.2, 0.8), h(1.2, 0.0), h(-0.6, 0.6)], "mask")
	dln(h(1.6, -0.7), h(1.6, 0.4), "eye", 0.9)
	dln(h(-0.6, -0.4), h(3.2, -0.6), "gold", 0.4)
	ribbon([h(-0.4, -1.0), h(-2.4, -3.6), h(-4.6 - hf * 0.5, -4.6)], "plume", 1.2, 0.5)
	# the top hat
	poly([h(-4.0, -2.0), h(4.6, -2.2), h(4.2, -1.4), h(-3.8, -1.2)], "hat")
	poly([h(-2.4, -2.0), h(2.6, -2.1), h(2.8, -8.6), h(-2.4, -8.4)], "hat")
	dln(h(-2.4, -3.0), h(2.6, -3.1), "cape2", 1.1)
	dln(h(1.6, -8.0), h(2.0, -3.6), dk("hat", -0.3), 0.5)


func weapon() -> void:
	var tip := hand + sw * 9.0
	ln(hand - sw * 2.0, tip, "wand", 1.1)
	ln(tip - sw * 1.6, tip, "shirt", 1.1)
	ln(hand - sw * 2.0, hand - sw * 0.8, "shirt", 1.1)
	f._tip = f._tp(tip)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	ln(from, to, "arm2" if rear else "arm", arm_w)
	ln(from.lerp(to, 0.82), from.lerp(to, 0.94), "shirt", 2.1)
	dot(to, 1.5, "shirt")
