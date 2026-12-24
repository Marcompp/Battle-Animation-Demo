extends "res://scripts/characters/bowyer.gd"
## A hunter: a brown felt cap with a long pheasant feather, a short beard, a rust-red doublet
## over a green shirt, a falconer's heavy gauntlet on the rear arm, a hunting bow, and his
## falcon perched on his rear shoulder. "nofalcon" (true) leaves the shoulder empty (the bird
## is out hunting: _draw_b20_falcon in crits.gd draws it flying).


func _init() -> void:
	super()
	bow_len = 9.6


func poses() -> Dictionary:
	var q := archer_poses()
	q["crit_ready"] = {"lean": 0, "crouch": 3, "stance": 8, "arm": 30, "sword": 40, "arm2": -60}
	return q


## The falcon sitting, side on, facing the same way he does: brown back, barred cream
## breast, a dark hood of a face with a yellow beak.
func falcon(at: Vector2) -> void:
	var s := sin(f.t * 1.6) * 0.3
	poly([at + Vector2(-1.4, 0.6), at + Vector2(-3.8, 4.4), at + Vector2(-2.6, 4.8), at + Vector2(-0.6, 1.6)], "falcon2")  # the tail
	poly([at + Vector2(-2.0, -0.6), at + Vector2(0.4, -3.4 + s), at + Vector2(2.2, -2.4 + s), at + Vector2(2.0, 0.6), at + Vector2(0.0, 1.6)], "falcon")
	dpoly([at + Vector2(0.6, -2.2 + s), at + Vector2(2.0, -2.0 + s), at + Vector2(1.8, 0.4), at + Vector2(0.4, 1.0)], "breast")
	dln(at + Vector2(0.8, -0.8), at + Vector2(1.8, -0.8), "falcon2", 0.4)
	dot(at + Vector2(1.4, -3.8 + s), 1.4, "falcon2")  # the head
	poly([at + Vector2(2.4, -4.2 + s), at + Vector2(3.6, -3.6 + s), at + Vector2(2.6, -3.0 + s)], "talon")
	ddot(at + Vector2(1.8, -4.1 + s), 0.4, "talon")
	dln(at + Vector2(-1.6, -0.4), at + Vector2(-0.4, -2.0 + s), dk("falcon", 0.3), 0.6)


func behind() -> void:
	quiver()
	if not p.get("nofalcon", false):
		falcon(b(-chest - 1.6, 12.2))


func torso() -> void:
	trunk("tunic")
	# the doublet's skirt, and the green shirt at the neck
	poly([b(-waist, 1.0), b(waist, 1.0), b(waist + 0.8 + hf * 0.1, -2.8), b(-waist - 0.8 - hf * 0.3, -2.8)], "tunic")
	for i in 3:
		dln(b(-waist + 0.6 + i * 2.0, 0.6), b(-waist + 0.3 + i * 2.3, -2.6), "tunic2", 0.5)
	dpoly([b(-0.6, 8.8), b(1.8, 8.8), b(0.6, 7.2)], "shirt")
	ln(b(-waist - 0.1, 1.0), b(waist + 0.1, 1.0), "belt", 1.3)
	# a horn on the belt
	ln(b(1.4, 0.0), b(2.8, -1.6), "horn", 1.4)
	ddot(b(2.8, -1.6), 0.7, "gold")


func face() -> void:
	skull()
	eye()
	# the short beard
	poly([h(0.4, 1.0), h(3.0, 1.0), h(2.6, 2.8), h(1.0, 3.4), h(-1.4, 2.0)], "hair")
	poly([h(-3.4, 1.0), h(-3.4, -1.2), h(-1.6, -1.2), h(-2.0, 1.4)], "hair")
	# the felt cap, peaked at the front, its brim turned up, the feather swept back
	poly([h(-3.8, -0.8), h(-3.0, -3.6), h(0.4, -4.4), h(3.6, -2.6), h(5.0, -1.4), h(3.0, -1.0), h(-1.0, -1.6)], "cap")
	dln(h(-3.6, -1.2), h(3.2, -1.4), dk("cap", 0.3), 0.7)
	var s := sin(f.t * 2.6) * 0.4
	ribbon([h(-1.0, -3.2), h(-4.4 - hf * 0.5, -5.4 + s), h(-8.0 - hf * 1.0, -6.6 + s)], "feather", 1.4, 0.6)
	dln(h(-2.0, -3.8), h(-6.4 - hf * 0.8, -6.0 + s), "feather2", 0.4)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	if not rear:
		super(from, to, rear)
		return
	ln(from, to, dk("tunic", 0.18), arm_w)
	ln(from.lerp(to, 0.45), to, "gauntlet", arm_w + 1.0)  # the falconer's glove, to the elbow
	dot(to, 1.8, "gauntlet")
	dln(from.lerp(to, 0.5), from.lerp(to, 0.5) + Vector2(0.4, 1.2), dk("gauntlet", 0.3), 0.6)
