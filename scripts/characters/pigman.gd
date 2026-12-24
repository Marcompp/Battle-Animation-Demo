extends "res://scripts/characters/character.gd"
## A pigman: goblin-sized, pink and round-bellied, with a pig's head (a flat snout, little
## eyes, floppy ears, two stubby tusks), a patched leather jerkin, a curly tail, trotters
## for feet, and a butcher's cleaver.


func _init() -> void:
	arm_w = 2.4
	leg_w = 2.6
	waist = 3.4
	chest = 3.2
	arm_len = 5.4
	arm2_rest = 120


func poses() -> Dictionary:
	return {
		"idle": {"lean": 6, "crouch": 2, "stance": 6, "arm": 60, "sword": -40, "nod": -4},
		"ready": {"lean": 16, "crouch": 4, "stance": 8, "arm": 30, "sword": -50, "nod": -10},
		"run": {"lean": 36, "crouch": 3, "arm": 120, "sword": 170, "nod": -20},
		"run2": {"lean": 34, "crouch": 1, "arm": 110, "sword": 175, "nod": -20},
		"charge": {"lean": 56, "crouch": 5, "stance": 12, "arm": 150, "sword": 180, "nod": -36, "hair": 6},
		"crit_dash": {"lean": 56, "crouch": 5, "stance": 12, "arm": 150, "sword": 180, "nod": -36, "hair": 7},
		"crouch_low": {"lean": 50, "crouch": 7, "stance": 9, "arm": 130, "sword": 170, "nod": -30},
		"crit_ready": {"lean": -4, "crouch": 2, "stance": 7, "arm": -100, "sword": -110},
	}


func behind() -> void:
	# a curly tail
	var r0 := b(-waist + 0.2, 0.6)
	var s := sin(f.t * 6.0) * 0.4
	ribbon([r0, r0 + Vector2(-1.8, -0.6 + s), r0 + Vector2(-2.6, -2.0), r0 + Vector2(-1.6, -2.8 + s), r0 + Vector2(-1.0, -1.8)], "skin", 1.0, 0.8)


func foot(_k: Vector2, ft: Vector2, rear: bool) -> void:
	# dark trotters
	var q: Variant = dk("hoof", 0.2) if rear else "hoof"
	poly([ft + Vector2(-1.4, -2.0), ft + Vector2(1.6, -2.0), ft + Vector2(2.4, 0.3), ft + Vector2(-1.6, 0.3)], q)
	dln(ft + Vector2(0.6, -0.6), ft + Vector2(0.6, 0.3), dk("hoof", 0.4), 0.5)


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var q: Variant = dk("skin", 0.2) if rear else "skin"
	ln(hip, k, dk("pants", 0.2) if rear else "pants", leg_w + 0.4)
	ln(k, ft + Vector2(0, -1), q, leg_w)
	foot(k, ft, rear)


func torso() -> void:
	# a round pink belly under a short leather jerkin
	trunk("skin")
	poly([b(-waist, 0.2), b(waist + 0.8, 1.6), b(waist + 1.4, 4.0), b(chest, 6.4), b(chest - 1.0, 8.2), b(-chest, 7.6)], "skin")
	poly([b(-chest, 7.6), b(-chest + 1.0, 8.6), b(0.6, 8.6), b(0.0, 1.0), b(-waist, 0.0)], "tunic")
	poly([b(chest - 1.6, 8.4), b(chest - 0.6, 7.6), b(1.6, 2.0), b(1.0, 2.0)], "tunic")
	ddot(b(-1.4, 5.0), 0.8, "patch")
	ln(b(-waist - 0.2, 0.6), b(waist + 0.8, 1.2), "belt", 1.4)
	ddot(b(1.6, 1.0), 0.6, "gold")
	ln(hip + Vector2(-waist, -0.4), hip + Vector2(waist + 0.6, -0.4), "pants", 2.2)


func face() -> void:
	ln(b(0.2, 8.0), head, "skin", 2.4)
	dot(h(0, 0.2), 3.6, "skin")
	# the snout: short and broad, ending in a flat disc with two nostrils
	poly([h(2.2, -0.8), h(4.2, -1.0), h(4.4, 2.2), h(2.4, 2.2)], "skin")
	poly([h(4.0, -1.4), h(5.0, -1.2), h(5.2, 0.6), h(5.0, 2.4), h(4.0, 2.6)], "snout")
	ddot(h(4.8, -0.2), 0.45, dk("snout", 0.5))
	ddot(h(4.8, 1.4), 0.45, dk("snout", 0.5))
	# a little tusk, the mouth, a small eye under a heavy brow
	dln(h(2.6, 2.2), h(4.6, 2.0), dk("skin", 0.4), 0.5)
	poly([h(3.8, 2.2), h(4.4, 2.0), h(4.4, 0.8)], "tusk")
	ddot(h(1.6, -1.0), 0.6, "eye")
	dln(h(0.8, -1.9), h(2.6, -1.6), dk("skin", 0.3), 0.6)
	# floppy ears
	var s := sin(f.t * 3.0) * 0.3 - hf * 0.1
	poly([h(-0.4, -2.6), h(-1.8 - hf * 0.2, -5.2 + s), h(1.4, -4.6 + s), h(1.2, -2.8)], "skin")
	dpoly([h(-0.2, -2.9), h(-1.2, -4.6 + s), h(0.8, -4.2 + s)], "inner")
	# a few bristles on the crown
	for i in 3:
		dln(h(-2.4 + i * 1.0, -3.0), h(-2.8 + i * 1.0 - hf * 0.2, -4.0), "bristle", 0.4)


## A butcher's cleaver: a broad square blade on a short handle.
func weapon() -> void:
	var n := Vector2(sw.y, -sw.x) * (-1.0 if p.get("upflip", false) else 1.0)  # (turned round on the upswing, so the edge leads)
	ln(hand - sw * 1.6, hand + sw * 2.4, "grip", 1.3)
	var b0 := hand + sw * 2.2
	poly([b0 + n * 0.6, b0 + sw * 6.6 + n * 0.8, b0 + sw * 6.8 - n * 3.6, b0 - n * 3.4], "blade")
	dln(b0 + sw * 0.2 - n * 3.2, b0 + sw * 6.6 - n * 3.4, "blade_hi", 0.6)
	ddot(b0 + sw * 5.6, 0.5, dk("blade", 0.4))
	f._tip = f._tp((b0 + sw * 6.8 - n * 3.6) * K)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var q: Variant = dk("skin", 0.15) if rear else "skin"
	ln(from, to, q, arm_w)
	dot(to, 1.5, dk("hoof", 0.2) if rear else "hoof")
