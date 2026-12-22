extends "res://scripts/characters/character.gd"
## A longneck saurian: a tall yellow-orange woman with a sauropod's long neck and small
## blunt head, a darker stripe down her back, a long tail, a cavewoman's hide top and skirt,
## and her fists bound in hide. Pose key "crane" (degrees) swings the neck back or forward.


func _init() -> void:
	K = 1.08
	tall = 10.0
	arm_w = 2.7
	leg_w = 3.0
	waist = 2.8
	chest = 3.4


func poses() -> Dictionary:
	return {
		"idle": {"crane": -6},
		"ready": {"crane": 6},
		"windup": {"crane": -24},
		"slash": {"crane": 20},
		"thrust": {"crane": 22},
		"thrust_wind": {"crane": -20},
		"charge": {"crane": 26},
		"crit_ready": {"crane": -14},
		"hurt": {"crane": -30},
		"slash_up": {"crane": -10},
	}


## The neck lifts the head well clear of the shoulders, leaning with "crane".
func _skeleton() -> void:
	super()
	var cr := deg_to_rad(float(p.get("crane", 0.0)))
	head = sh + (up * 10.0 + fwd * 3.0).rotated(cr)


func behind() -> void:
	# the long tail, sweeping down and out behind
	var r0 := b(-waist + 0.4, 0.6)
	var s := sin(f.t * 2.0) * 0.8
	ribbon([r0, r0 + Vector2(-4.0 - hf * 0.2, 3.0), r0 + Vector2(-8.0 - hf * 0.5, 6.4 + s * 0.5), r0 + Vector2(-12.0 - hf * 0.8, 8.8 + s)], "skin", 3.0, 0.8)
	dln(r0 + Vector2(-1.0, -0.4), r0 + Vector2(-8.0 - hf * 0.5, 5.6 + s * 0.5), "stripe", 0.8)


func torso() -> void:
	trunk("skin")
	dpoly([b(-chest + 1.0, 7.0), b(chest - 0.6, 7.0), b(waist - 0.6, 1.6), b(-waist + 1.0, 1.6)], "belly")
	dln(b(-chest + 0.4, 7.6), b(-waist + 0.4, 1.0), "stripe", 1.0)
	# a hide top and a hide skirt with a ragged hem
	poly([b(-chest + 0.2, 7.4), b(chest, 7.2), b(chest - 0.2, 4.2), b(-chest + 0.4, 4.4)], "hide")
	poly([b(-waist - 0.4, 1.4), b(waist + 0.4, 1.4), b(waist + 1.2, -3.2), b(0.6, -2.2), b(-0.6, -3.6), b(-waist - 1.0, -2.4)], "hide")
	ddot(b(1.0, 5.8), 0.6, "spot")
	ddot(b(-1.4, -1.0), 0.6, "spot")
	ddot(b(1.8, -2.0), 0.5, "spot")


func face() -> void:
	# the long neck, thick at the shoulders and narrowing up to the head
	var n0 := b(0.4, 7.6)
	var mid := n0.lerp(head, 0.5) + fwd * 0.6
	poly([n0 - fwd * 2.4, n0 + fwd * 2.4, mid + fwd * 1.6, head + fwd * 1.2 + up * -0.6, head - fwd * 1.4, mid - fwd * 1.6], "skin")
	dln(n0 + fwd * 1.8, head + fwd * 1.0, "belly", 1.0)
	dln(n0 - fwd * 2.0, head - fwd * 1.2, "stripe", 0.8)
	# a small blunt head, a gentle eye, and a string of bone beads round the neck
	poly([h(-2.2, 1.2), h(-2.2, -1.2), h(-0.4, -2.4), h(2.4, -2.0), h(4.4, -0.6), h(4.6, 1.0), h(3.6, 1.8), h(-0.6, 2.2)], "skin")
	dln(h(1.0, 1.0), h(4.2, 0.8), dk("skin", 0.4), 0.5)
	ddot(h(4.0, -0.6), 0.35, dk("skin", 0.5))
	ddot(h(1.0, -0.8), 0.7, "eye")
	ddot(h(1.2, -1.0), 0.25, Color.WHITE)
	dln(h(0.2, -1.6), h(1.8, -1.6), dk("skin", 0.3), 0.4)
	for i in 4:
		ddot(n0.lerp(head, 0.18) + fwd * (-1.6 + i * 1.1), 0.5, "bone")


func weapon() -> void:
	pass


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var q: Variant = dk("skin", 0.2) if rear else "skin"
	ln(from, to, q, arm_w)
	dot(to, 1.9, dk("hide", 0.2) if rear else "hide")
	dln(to + Vector2(-1.2, -0.6), to + Vector2(1.2, 0.6), dk("hide", 0.35), 0.4)
	if not rear:
		f._tip = tp(to)


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var q: Variant = dk("skin", 0.2) if rear else "skin"
	ln(hip, k, q, leg_w + 0.3)
	ln(k, ft + Vector2(0, -1), q, leg_w)
	# round, elephant-like feet
	poly([ft + Vector2(-2.0, -2.0), ft + Vector2(2.0, -2.0), ft + Vector2(2.8, 0.3), ft + Vector2(-2.2, 0.3)], q)
	for i in 3:
		ddot(ft + Vector2(1.0 + i * 0.7 - 0.6, -0.2), 0.35, "nail")
