extends "res://scripts/characters/gunner.gd"
## An astronaut: a puffy white suit with orange patches, a life-support pack, a round
## helmet with a gold visor, and a stubby magitek ray gun. Pose key "jets" lights the
## pack (0 to 1).


func _init() -> void:
	arm_w = 3.0
	leg_w = 3.2
	waist = 3.2
	chest = 3.6
	arm2_rest = 105


func poses() -> Dictionary:
	var q := gun_poses(false)
	q["aim"] = {"lean": -1, "crouch": 2, "stance": 7, "arm": 0, "sword": 0, "ext": 1.0}
	q["idle"] = {"lean": 2, "crouch": 1, "stance": 5, "arm": 74, "sword": 40}
	return q


func behind() -> void:
	# the pack
	poly([b(-chest - 0.6, 9.2), b(-chest + 1.2, 9.6), b(-chest + 1.2, 1.4), b(-chest - 2.8, 1.6), b(-chest - 3.0, 8.6)], "iron")
	dln(b(-chest - 2.0, 7.6), b(-chest - 2.0, 3.0), dk("iron", 0.3), 0.6)
	var j := float(p.get("jets", 0.0))
	if j > 0.0:
		var fl := 3.0 + j * 5.0 + sin(f.t * 40.0) * 1.2
		poly([b(-chest - 2.6, 1.6), b(-chest - 0.4, 1.6), b(-chest - 1.5, 1.6 - fl)], Color(1.0, 0.6, 0.2))
		dpoly([b(-chest - 2.0, 1.6), b(-chest - 1.0, 1.6), b(-chest - 1.5, 1.6 - fl * 0.6)], Color(1.0, 0.95, 0.6))


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var q: Variant = dk("tunic", 0.18) if rear else "tunic"
	ln(hip, k, q, leg_w + 0.4)
	ln(k, ft + Vector2(0, -1.2), q, leg_w)
	dln(k + Vector2(-1.2, 0), k + Vector2(1.2, 0), "band", 0.8)
	shoe(k, ft, rear, "boots")


func torso() -> void:
	trunk("tunic")
	dpoly([b(-1.6, 6.8), b(1.8, 6.8), b(1.8, 3.6), b(-1.6, 3.6)], "iron")  # the chest box
	ddot(b(-0.6, 5.8), 0.5, Color(1, 0.3, 0.2))
	ddot(b(0.8, 5.8), 0.5, Color(0.3, 1, 0.4))
	ln(b(-waist, 0.6), b(waist, 0.6), "band", 1.2)


func face() -> void:
	# the helmet: a white ring and a gold visor across most of it
	ln(b(0.2, 8.0), head, "tunic", 3.0)
	dot(h(0, 0), 4.2, "tunic")
	dot(h(0.8, 0.2), 3.0, "visor")
	ddot(h(1.6, -1.0), 0.9, Color(1, 1, 0.9, 0.8))
	dln(h(-0.6, 1.6), h(1.4, 2.4), dk("visor", -0.3), 0.5)
	f._eye = f._tp(h(1.6, 0.0))


func weapon() -> void:
	var mz := pistol(4.6, "iron", "grip")
	var r := (mz - hand).normalized()
	dot(mz - r * 1.4, 1.3, "iron")
	ddot(mz - r * 1.4, 0.7, "glow")
	dln(mz, mz + r * 1.0, "glow", 1.0)
	f._tip = f._tp(mz + r * 1.0)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	ln(from, to, dk("tunic", 0.18) if rear else "tunic", arm_w)
	dln(from.lerp(to, 0.5) - Vector2(0.8, 0), from.lerp(to, 0.5) + Vector2(0.8, 0), "band", 0.8)
	dot(to, 1.8, dk("boots", 0.15) if rear else "boots")
