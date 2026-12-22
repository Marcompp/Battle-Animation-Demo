extends "res://scripts/characters/character.gd"
## An orc shaman: green skin, tusks, a black topknot, white paint across the eyes, a wolf-fur
## mantle and a necklace of bones, a hide kilt and wrapped shins, and a long staff topped by
## a horned skull whose eyes burn green. "jaw" (0 to 1) opens the skull's mouth.


func _init() -> void:
	arm_w = 2.9
	leg_w = 3.0
	waist = 3.2
	chest = 3.9
	arm2_rest = 100


func poses() -> Dictionary:
	return {
		"idle": {"lean": 6, "crouch": 2, "stance": 5, "arm": 50, "sword": -84, "arm2": 100},
		"ready": {"lean": 10, "crouch": 3, "stance": 7, "arm": 30, "sword": -70, "arm2": 80},
		"cast": {"lean": -2, "crouch": 2, "stance": 7, "arm": -40, "sword": -80, "arm2": -40},
		"cast_up": {"lean": 10, "crouch": 3, "stance": 8, "arm": -20, "sword": -30, "arm2": 40},
		"crit_ready": {"lean": -6, "crouch": 1, "stance": 5, "arm": -100, "sword": -90, "arm2": -110},
		"windup": {"lean": -10, "crouch": 2, "stance": 8, "arm": -130, "sword": -160, "arm2": -90},
		"slash": {"lean": 22, "crouch": 4, "stance": 11, "arm": 30, "sword": 40, "arm2": 120},
		"slash_up": {"lean": 4, "crouch": 2, "stance": 9, "arm": -50, "sword": -60, "arm2": 120},
		"thrust": {"lean": 18, "crouch": 3, "stance": 12, "arm": -2, "sword": 0, "arm2": 150, "ext": 1.0},
		"run": {"lean": 18, "arm": 50, "sword": -60, "arm2": 130, "hair": 4},
		"run2": {"lean": 17, "arm": 56, "sword": -56, "arm2": 120, "hair": 5},
		"jump": {"arm": -60, "sword": -80, "arm2": -100},
		"dodge": {"lean": -18, "arm": 40, "sword": -70, "arm2": 140},
		"hurt": {"lean": -16, "arm": 70, "sword": -40, "arm2": 150},
		"fallen": {"arm": 90, "sword": 160, "arm2": 160},
	}


func behind() -> void:
	# the topknot's tail
	var s := sin(f.t * 3.0) * 0.4
	ribbon([h(-1.2, -3.6), h(-3.6 - hf * 0.6, -3.0), h(-5.0 - hf, 0.4 + s)], "hair", 1.4, 0.7)


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var q: Variant = dk("skin", 0.2) if rear else "skin"
	ln(hip, k, q, leg_w + 0.2)
	ln(k, ft + Vector2(0, -1), dk("wrap", 0.2) if rear else "wrap", leg_w - 0.2)
	dln(k.lerp(ft, 0.3) + Vector2(-1.2, 0), k.lerp(ft, 0.4) + Vector2(1.2, 0), dk("wrap", 0.3), 0.4)
	dln(k.lerp(ft, 0.6) + Vector2(-1.2, 0), k.lerp(ft, 0.7) + Vector2(1.2, 0), dk("wrap", 0.3), 0.4)
	foot(k, ft, rear)


func torso() -> void:
	trunk("skin")
	dln(b(0.8, 6.6), b(2.8, 6.0), dk("skin", 0.2), 0.6)
	dln(b(0.6, 3.6), b(2.6, 3.4), dk("skin", 0.2), 0.5)
	# the hide kilt
	poly([b(-waist - 0.2, 1.0), b(waist + 0.2, 1.0), b(waist + 1.0, -4.4), b(1.0, -3.6), b(-0.6, -4.8), b(-waist - 0.8 - hf * 0.3, -4.0)], "tunic")
	poly([b(-waist - 0.2, 1.2), b(waist + 0.2, 1.2), b(waist + 0.2, -0.2), b(-waist - 0.2, -0.2)], "belt")
	# the fur mantle
	poly([b(-chest - 0.8, 6.0), b(-chest, 9.4), b(0.0, 10.0), b(chest + 0.6, 9.0), b(chest + 0.4, 7.4), b(1.0, 7.0), b(-1.4, 5.4)], "fur")
	for i in 4:
		dln(b(-chest + i * 1.8, 7.0 - absf(i - 1.5) * 0.4), b(-chest + i * 1.8 - 0.4, 5.8 - absf(i - 1.5) * 0.4), dk("fur", 0.25), 0.5)
	# bones on a cord
	dln(b(0.0, 8.8), b(2.6, 6.4), "grip", 0.4)
	for i in 3:
		ddot(b(0.8 + i * 0.8, 7.8 - i * 0.7), 0.55, "bone")


func face() -> void:
	skull()
	# a heavy brow and jaw
	poly([h(0.4, -1.6), h(3.4, -1.6), h(3.6, -0.6), h(0.8, -0.8)], dk("skin", 0.12))
	poly([h(-1.0, 1.0), h(3.4, 0.8), h(3.6, 2.8), h(1.6, 3.6), h(-1.0, 2.8)], "skin")
	dln(h(0.2, -0.6), h(3.4, -0.4), "paint", 1.0)  # the white stripe across the eyes
	ddot(h(1.9, -0.4), 0.55, "eye")
	# tusks
	poly([h(2.4, 2.0), h(2.8, 0.2), h(3.4, 1.8)], "bone")
	poly([h(0.8, 2.2), h(1.0, 0.8), h(1.6, 2.2)], dk("bone", 0.15))
	# the ear, pointed back
	poly([h(-0.6, -0.8), h(-4.0, -2.2), h(-1.2, 0.8)], dk("skin", 0.08))
	# the topknot
	poly([h(-2.4, -2.0), h(-1.6, -3.8), h(0.2, -3.6), h(0.6, -2.6)], "hair")
	dot(h(-1.0, -4.2), 1.2, "hair")
	dln(h(-1.8, -3.6), h(0.0, -3.6), "band", 0.6)


## The staff and its horned skull, the skull at the far end from the grip.
func weapon() -> void:
	var lo := hand - sw * 12.0
	var top := hand + sw * 8.0
	ln(lo, top, "grip", 1.2)
	dln(hand + sw * 5.0, hand + sw * 6.4, "band", 1.6)
	var n := Vector2(sw.y, -sw.x)
	var c := top + sw * 2.0
	var jaw := clampf(float(p.get("jaw", 0.0)), 0.0, 1.0)
	# horns, swept out and up from the crown
	ln(c - n * 1.0, c - n * 2.8 + sw * 1.8, "bone", 0.8)
	ln(c + n * 1.0, c + n * 2.8 + sw * 1.8, "bone", 0.8)
	dot(c, 2.4, "bone")
	var fw := Vector2(1, 0)  # the skull looks the way he does
	var jd := fw.rotated(jaw * 0.8)
	poly([c + fw * 1.0 + Vector2(0, 0.8), c + fw * 1.0 + jd * 2.8 + Vector2(0, 1.6), c + Vector2(-0.6, 2.4), c + Vector2(-1.0, 1.0)], dk("bone", 0.1))
	ddot(c + fw * 0.8 + Vector2(0, -0.4), 0.8, "glow")
	ddot(c + fw * 0.8 + Vector2(0, -0.4), 0.45, Color(1, 1, 1))
	dln(c + fw * 2.0 + Vector2(0, 1.0), c + fw * 2.0 + Vector2(0, 1.6), "eye", 0.4)
	f._tip = f._tp(c + fw * 2.4)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var q: Variant = dk("skin", 0.15) if rear else "skin"
	ln(from, to, q, arm_w)
	dln(from.lerp(to, 0.7), from.lerp(to, 0.8), "band", arm_w + 0.2)
	dot(to, 1.7, q)
