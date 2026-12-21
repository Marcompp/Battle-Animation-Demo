extends "res://scripts/characters/gunner.gd"
## A little grey alien: a big bald head, huge black eyes, a skinny body in a silver
## jumpsuit, three long fingers, and a ray pistol. Pose key "psi" makes its head glow.


func _init() -> void:
	arm_w = 1.6
	leg_w = 1.8
	waist = 1.8
	chest = 2.2
	arm_len = 6.0
	arm2_rest = 110


func poses() -> Dictionary:
	var q := gun_poses(false)
	q["aim"] = {"lean": -2, "crouch": 1, "stance": 6, "arm": 0, "sword": 0, "ext": 1.2}
	q["idle"] = {"lean": 0, "crouch": 0, "stance": 4, "arm": 70, "sword": 50}
	return q


func torso() -> void:
	trunk("tunic")
	ln(b(-waist, 0.6), b(waist, 0.6), "band", 0.9)
	dln(b(-chest + 0.4, 7.2), b(chest - 0.4, 7.2), "band", 0.6)
	ddot(b(0.4, 5.6), 0.7, "glow")


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var q: Variant = dk("tunic", 0.2) if rear else "tunic"
	ln(hip, k, q, leg_w)
	ln(k, ft + Vector2(0, -1), q, leg_w - 0.2)
	shoe(k, ft, rear, "boots")


func face() -> void:
	# a thin neck and the great head, wider above
	ln(b(0.2, 8.0), head, "skin", 1.2)
	var gl := float(p.get("psi", 0.0))
	if gl > 0.0 and not mono:
		dot(h(0.2, -1.6), 6.4 + gl * 1.4, Color(0.6, 1.0, 0.7, 0.35 * gl))
	dot(h(0.2, -1.6), 4.4, "skin")
	poly([h(-3.4, 0.0), h(3.8, 0.0), h(2.0, 3.2), h(0.6, 3.8), h(-1.6, 2.6)], "skin")
	# the eyes: big black almonds, tilted
	poly([h(0.6, -0.6), h(3.4, -1.6), h(4.0, 0.0), h(2.4, 1.2), h(0.8, 0.8)], "eye")
	ddot(h(3.0, -0.8), 0.5, Color(1, 1, 1, 0.7))
	dln(h(2.4, 2.4), h(3.2, 2.2), dk("skin", 0.35), 0.4)
	dln(h(-2.0, -4.0), h(1.0, -4.6), dk("skin", -0.2), 0.6)


func weapon() -> void:
	var mz := pistol(4.2, "blade", "iron")
	var r := (mz - hand).normalized()
	var n := Vector2(r.y, -r.x)
	ln(mz - r * 1.0 + n * 1.2, mz + n * 1.2, "blade", 0.6)
	ln(mz - r * 1.0 - n * 0.8, mz - n * 0.8, "blade", 0.6)
	ddot(mz, 0.8, "glow")
	f._tip = f._tp(mz + r * 0.6)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	ln(from, to, dk("skin", 0.18) if rear else "skin", arm_w)
	dln(from, from.lerp(to, 0.4), dk("tunic", 0.18) if rear else "tunic", arm_w + 0.3)
	dot(to, 1.1, dk("skin", 0.18) if rear else "skin")
