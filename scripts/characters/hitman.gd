extends "res://scripts/characters/gunner.gd"
## A hitman: a white fedora with a black band, a pale grey suit, black shirt, white tie,
## dark glasses, and a long suppressed pistol in one hand.


func _init() -> void:
	arm_w = 2.2
	leg_w = 2.5
	waist = 2.4
	chest = 3.0
	arm2_rest = 100


func poses() -> Dictionary:
	var q := gun_poses(false)
	q["aim"] = {"lean": -1, "crouch": 1, "stance": 6, "arm": 0, "sword": 0, "ext": 1.6}
	q["idle"] = {"lean": 2, "crouch": 0, "stance": 4, "arm": 84, "sword": 88}
	return q


func torso() -> void:
	trunk("coat")
	# the black shirt in the open lapels, and the tie
	poly([b(-0.6, 8.4), b(1.8, 8.4), b(1.0, 3.0), b(0.0, 3.0)], "tunic")
	ln(b(0.6, 8.2), b(0.5, 3.6), "band", 0.8)
	dln(b(-0.8, 8.4), b(0.2, 3.0), dk("coat", 0.3), 0.5)
	dln(b(2.0, 8.4), b(1.2, 3.0), dk("coat", 0.3), 0.5)
	poly([b(-waist, 0.4), b(waist, 0.4), b(waist + 0.4, -2.0), b(-waist - 0.4, -2.0)], "coat")


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var q: Variant = dk("coat", 0.2) if rear else "coat"
	ln(hip, k, q, leg_w + 0.2)
	ln(k, ft + Vector2(0, -1), q, leg_w)
	shoe(k, ft, rear, "boots")


func face() -> void:
	skull()
	dln(h(0.6, -0.6), h(3.0, -0.6), "eye", 1.1)  # the glasses
	dln(h(1.4, 2.0), h(2.6, 2.0), dk("skin", 0.4), 0.5)
	poly([h(-3.2, 1.2), h(-3.4, -1.4), h(-1.2, -1.6), h(-0.8, 1.0)], "hair")
	brim_hat("hat", "band", 4.6, 2.6, 0.8)
	poly([h(3.0, -1.4), h(5.4, -2.6), h(5.2, -1.6)], "hat")  # the brim snapped down in front


func weapon() -> void:
	var mz := pistol(5.0, "blade", "grip")
	var r := (mz - hand).normalized()
	ln(mz, mz + r * 4.0, "iron", 1.5)  # the suppressor
	f._tip = f._tp(mz + r * 4.0)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	ln(from, to, dk("coat", 0.18) if rear else "coat", arm_w)
	dln(from.lerp(to, 0.86), to, "tunic", arm_w)
	dot(to, 1.3, dk("skin", 0.15) if rear else "skin")
