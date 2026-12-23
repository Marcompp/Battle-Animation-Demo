extends "res://scripts/characters/character.gd"
## A barbarian from the cold north: a big, bare-chested swordsman with a mane of black hair
## held by a leather band, war paint across his eyes, a wolf pelt over his shoulders, a fur
## loincloth and fur-wrapped boots, leather bracers, and a greatsword that takes both hands.


func _init() -> void:
	arm_w = 3.0
	leg_w = 3.1
	waist = 3.0
	chest = 3.9
	arm_len = 6.4


func poses() -> Dictionary:
	return {
		"idle": {"lean": 6, "crouch": 2, "stance": 7, "arm": 70, "sword": -60},
		"ready": {"lean": 14, "crouch": 4, "stance": 9, "arm": 40, "sword": -40},
		"windup": {"lean": -10, "crouch": 3, "stance": 9, "arm": -130, "sword": -170},
		"slash": {"lean": 32, "crouch": 6, "stance": 12, "arm": 46, "sword": 80},
		"lowwind": {"lean": 22, "crouch": 6, "stance": 11, "arm": 120, "sword": 160},
		"slash_up": {"lean": -6, "crouch": 1, "stance": 9, "arm": -60, "sword": -84},
		"crit_ready": {"lean": -4, "crouch": 1, "stance": 6, "arm": -84, "sword": -92},
		"run": {"lean": 28, "crouch": 3, "stance": 9, "arm": 100, "sword": 150, "hair": 5},
		"run2": {"lean": 26, "crouch": 1, "stance": 3, "arm": 96, "sword": 156, "hair": 6},
		"crit_dash": {"lean": 40, "arm": 120, "sword": 170, "hair": 8},
		"charge": {"lean": 36, "arm": 40, "sword": 10},
		"hurt": {"lean": -20, "arm": 86, "sword": 120},
		"jump": {"lean": -12, "arm": -120, "sword": -160},
		"fallen": {"arm": 100, "sword": 160},
	}


## The greatsword is held in both fists, the rear one below the front on the long grip.
func _skeleton() -> void:
	super()
	both_hands(-3.4, -1.6)


func behind() -> void:
	var s := sin(f.t * 2.6) * 0.5
	# the mane, down past the shoulders
	for i in 4:
		var r := h(-2.4, -2.0 + i * 1.3)
		ribbon([r, r + Vector2(-2.0 - hf * 0.4, 2.0 + s * 0.4), r + Vector2(-3.0 - hf * 0.8, 4.6 + i * 0.3 + s)], "hair", 1.8, 0.8)
	# the wolf pelt's tail and hind legs, hanging down his back
	ribbon([b(-chest - 0.2, 7.6), b(-chest - 1.4 - hf * 0.3, 3.6), b(-chest - 1.6 - hf * 0.6, -0.4 + s)], "pelt", 2.6, 1.2)
	dln(b(-chest - 1.4 - hf * 0.4, 1.0), b(-chest - 1.6 - hf * 0.6, -0.4 + s), "pelt2", 1.0)


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var s := 0.2 if rear else 0.0
	ln(hip, k, dk("skin", s), leg_w + 0.3)
	ln(k, ft + Vector2(0, -1), dk("skin", s), leg_w)
	# fur wrapped round the shins, bound with thongs
	ln(k.lerp(ft, 0.3), ft + Vector2(0, -1), dk("fur", s), leg_w + 0.9)
	dln(k.lerp(ft, 0.45) - Vector2(1.4, 0), k.lerp(ft, 0.45) + Vector2(1.6, 0), dk("belt", s), 0.5)
	dln(k.lerp(ft, 0.7) - Vector2(1.4, 0), k.lerp(ft, 0.7) + Vector2(1.6, 0), dk("belt", s), 0.5)
	shoe(k, ft, rear, "fur")


func torso() -> void:
	trunk("skin")
	# the muscles of a bare chest and belly
	dln(b(0.6, 7.4), b(0.6, 4.6), dk("skin", 0.25), 0.5)
	dln(b(-2.4, 5.0), b(2.8, 5.2), dk("skin", 0.22), 0.5)
	dln(b(-0.6, 3.6), b(1.8, 3.6), dk("skin", 0.18), 0.4)
	dln(b(-0.6, 2.2), b(1.8, 2.2), dk("skin", 0.18), 0.4)
	# a scar across the chest
	dln(b(-1.8, 7.2), b(2.4, 4.8), dk("skin", -0.25), 0.5)
	# the loincloth of fur, and a heavy belt with a bronze boss
	poly([b(-waist - 0.4, 1.2), b(waist + 0.6, 1.2), b(waist + 1.2 + hf * 0.1, -3.8), b(1.4, -2.8), b(0.2, -4.4), b(-1.0, -2.8), b(-waist - 1.0 - hf * 0.3, -3.8)], "fur")
	dln(b(-0.6, -0.4), b(-0.4, -3.4), dk("fur", 0.25), 0.5)
	dln(b(1.8, -0.2), b(2.2, -3.2), dk("fur", 0.25), 0.5)
	ln(b(-waist - 0.2, 0.8), b(waist + 0.2, 1.0), "belt", 1.5)
	dot(b(1.0, 0.9), 1.0, "gold")
	# the wolf pelt round his shoulders, its head on the near one
	poly([b(-chest - 0.6, 6.8), b(-chest - 0.2, 9.2), b(chest - 1.0, 9.4), b(chest + 0.6, 8.0), b(chest - 0.6, 6.6), b(0.4, 7.4), b(-1.6, 6.4)], "pelt")
	dln(b(-chest + 0.4, 7.2), b(chest - 0.6, 7.4), "pelt2", 0.6)
	poly([b(chest - 1.6, 9.2), b(chest + 1.6, 9.6), b(chest + 2.2, 8.4), b(chest + 0.4, 7.6)], "pelt")
	dpoly([b(chest - 1.0, 9.4), b(chest - 0.4, 10.6), b(chest + 0.4, 9.4)], "pelt2")  # an ear
	ddot(b(chest + 0.6, 8.8), 0.35, "eye")


func face() -> void:
	ln(b(0.2, 8.0), head, "skin", 2.8)
	dot(h(0, 0), 3.2, "skin")
	# heavy jaw, stubble, a scowl
	dpoly([h(0.6, 1.4), h(3.2, 1.0), h(3.0, 2.6), h(0.8, 3.0)], dk("skin", 0.2))
	dln(h(1.6, 2.0), h(2.8, 1.8), dk("skin", 0.45), 0.5)
	# war paint across the eyes
	dln(h(1.2, -0.2), h(1.0, 2.2), "paint", 0.6)
	dln(h(2.2, -0.1), h(2.0, 2.0), "paint", 0.6)
	eye()
	dln(h(1.0, -1.5), h(2.8, -1.1), "hair", 0.6)  # the brow
	# the mane: swept back, a band across the forehead
	poly([h(-3.4, 1.4), h(-3.4, -1.6), h(-1.8, -3.4), h(1.0, -3.6), h(3.0, -2.6), h(2.8, -1.8), h(0.6, -2.2), h(-1.0, -1.2), h(-1.4, 1.0)], "hair")
	ln(h(-3.2, -1.6), h(2.8, -2.4), "belt", 0.9)


## The greatsword: a long grip wound in leather, a broad iron crossguard, a wide blade.
func weapon() -> void:
	var n := Vector2(sw.y, -sw.x)
	ln(hand - sw * 4.2, hand + sw * 0.8, "grip", 1.4)
	dot(hand - sw * 4.6, 1.0, "gold")
	ln(hand + sw * 1.0 + n * 2.8, hand + sw * 1.0 - n * 2.8, "steel", 1.3)
	var tip := blade(hand + sw * 1.5, sw, 15.0, 2.6)
	dln(hand + sw * 2.0, hand + sw * 12.0, dk("blade", 0.2), 0.5)  # the fuller
	f._tip = tp(tip)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var s := 0.15 if rear else 0.0
	ln(from, to, dk("skin", s), arm_w)
	ln(from.lerp(to, 0.62), from.lerp(to, 0.92), dk("bracer", s), arm_w + 0.5)
	dot(to, 1.7, dk("skin", s + 0.1))
