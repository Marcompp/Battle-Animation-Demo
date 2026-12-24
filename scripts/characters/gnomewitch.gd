extends "res://scripts/characters/character.gd"
## A gnome witch: a tiny old gnome woman with a gnome's big round nose and rosy cheeks,
## long white hair, a tall crooked witch's hat (like Hesper's) with a patch on it, a
## shawl over a long patched dress, and a crooked wand tipped with a green spark.


func _init() -> void:
	arm_w = 2.0
	leg_w = 2.2
	waist = 2.8
	chest = 3.0
	arm_len = 5.6
	arm2_rest = 120


func poses() -> Dictionary:
	return {
		"idle": {"lean": 8, "crouch": 2, "stance": 4, "arm": 50, "sword": -60, "nod": -4},
		"ready": {"lean": 10, "crouch": 3, "stance": 5, "arm": 20, "sword": -40, "nod": -6},
		"cast": {"lean": 0, "crouch": 2, "stance": 6, "arm": -10, "sword": -10, "arm2": 30},
		"cast_up": {"lean": -6, "crouch": 1, "stance": 6, "arm": -70, "sword": -80, "arm2": -20},
		"crit_ready": {"lean": -4, "crouch": 2, "stance": 6, "arm": -60, "sword": -70, "arm2": -130},
	}


func behind() -> void:
	# the long white hair down her back
	var s := sin(f.t * 2.4) * 0.4
	ribbon([h(-2.0, 0.0), h(-3.6 - hf * 0.3, 3.4 + s), h(-3.4 - hf * 0.6, 7.0 + s)], "hair", 3.4, 2.0)


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	ln(hip, k, dk("pants", 0.2) if rear else "pants", leg_w)
	ln(k, ft + Vector2(0, -1), dk("pants", 0.2) if rear else "pants", leg_w - 0.2)
	foot(k, ft, rear)


func torso() -> void:
	trunk("tunic")
	skirt("robe", 1.0)
	dpoly([b(1.0, -3.0), b(2.6, -3.0), b(2.6, -4.6), b(1.0, -4.6)], "patch")
	dln(b(1.0, -3.8), b(2.6, -3.8), dk("patch", 0.3), 0.3)
	# the shawl, knotted at the chest
	poly([b(-chest - 0.4, 8.4), b(chest + 0.4, 8.2), b(chest - 0.2, 5.0), b(0.8, 3.6), b(-chest + 0.6, 4.6)], "shawl")
	ddot(b(0.8, 4.4), 0.7, dk("shawl", 0.3))
	ln(b(-waist, 1.0), b(waist, 1.0), "belt", 0.9)
	dot(b(waist - 0.2, 0.0), 1.0, "potion")
	ddot(b(waist - 0.4, -0.2), 0.4, Color(0.85, 1.0, 0.7))


func face() -> void:
	ln(b(0.2, 8.0), head, "skin", 2.0)
	dot(h(0, 0), 3.2, "skin")
	# the white hair framing the face
	poly([h(-3.4, 2.2), h(-3.6, -1.4), h(-1.8, -2.8), h(0.6, -2.6), h(-0.6, -1.4), h(-1.4, 2.6)], "hair")
	# the big round nose, rosy cheek, squinting eye, a wart
	dot(h(3.2, 0.6), 1.6, dk("skin", 0.05))
	ddot(h(3.4, 0.3), 0.5, dk("skin", -0.25))
	ddot(h(1.2, 1.2), 0.8, "cheek")
	dln(h(1.0, -0.8), h(2.2, -0.6), "eye", 0.6)
	ddot(h(2.6, 2.4), 0.35, dk("skin", 0.3))
	dln(h(1.4, 2.4), h(2.4, 2.6), dk("skin", 0.35), 0.4)
	# the hat: a broad brim and a tall crooked cone with a patch
	var s := sin(f.t * 1.8) * 0.4 - hf * 0.2
	poly([h(-5.0, -1.4), h(5.0, -1.8), h(4.4, -0.8), h(-4.6, -0.6)], "hat")
	poly([h(-2.8, -1.6), h(-1.0, -6.0), h(-2.6 + s, -9.4), h(-5.4 + s * 2.0, -10.6), h(-1.4, -8.0), h(0.8, -5.6), h(2.8, -1.8)], "hat")
	poly([h(-2.6, -2.6), h(2.6, -2.8), h(2.4, -1.8), h(-2.6, -1.6)], "band")
	dpoly([h(-0.6, -5.2), h(0.6, -5.4), h(0.4, -4.2), h(-0.8, -4.0)], "patch")


## A crooked little wand with a green spark at its tip.
func weapon() -> void:
	var tip := hand + sw * 6.4 + Vector2(sw.y, -sw.x) * 0.4
	ln(hand - sw * 1.2, hand + sw * 3.2, "grip", 0.9)
	ln(hand + sw * 3.2, tip, "grip", 0.7)
	if not mono:
		dot(tip, 1.8, Color(0.5, 1.0, 0.4, 0.25 + sin(f.t * 6.0) * 0.1))
	ddot(tip, 0.7, "glow")
	f._tip = tp(tip)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	ln(from, to, dk("tunic", 0.2) if rear else "tunic", arm_w)
	dot(to, 1.3, dk("skin", 0.15) if rear else "skin")
