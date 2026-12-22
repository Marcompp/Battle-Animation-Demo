extends "res://scripts/characters/harpykin.gd"
## A garuda: a harpy with the head of a great bird of prey, white-feathered with a hooked
## gold beak, under a tall golden crown; crimson wings, a golden body hung with jewels and
## a red dhoti, and a long spear with a flame-shaped golden head and a red tassel.
## "noweapon" leaves the hands empty (the spear is thrown).


func _init() -> void:
	arm_w = 2.1
	leg_w = 1.8
	waist = 2.4
	chest = 3.1
	wing_len = 1.25
	feather_k = "wing"


func poses() -> Dictionary:
	return {
		"idle": {"lean": 2, "crouch": 1, "stance": 5, "arm": 75, "sword": -80, "arm2": 100},
		"ready": {"lean": 10, "crouch": 3, "stance": 8, "arm": 140, "sword": -8},
		"crit_ready": {"lean": -2, "crouch": 0, "stance": 4, "arm": -40, "sword": -84, "arm2": 70, "fly": 1.0},
		"plunge": {"lean": 30, "arm": 60, "sword": 70, "fly": 1.0},
		"jump": {"arm": -30, "sword": -60, "fly": 1.0},
		"dodge": {"fly": 0.6},
	}


func _skeleton() -> void:
	super()
	both_hands(-9.0, 2.0)


func hair_back() -> void:
	# a mane of long feathers behind the head
	var s := sin(f.t * 2.4) * 0.4
	poly([h(-1.0, -3.0), h(-4.4, -2.6), h(-6.4 - hf * 0.6, 1.4 + s), h(-5.0 - hf * 0.4, 4.6), h(-2.8, 5.4), h(-1.0, 2.0)], "wing")
	dln(h(-3.0, -1.6), h(-5.6 - hf * 0.5, 2.0 + s), "wing2", 0.6)


func torso() -> void:
	# the dhoti, then the golden body with its necklace
	poly([b(-waist, 1.0), b(waist, 1.0), b(waist + 1.2, -4.0), b(0.4, -3.4), b(-waist - 1.0 - hf * 0.3, -4.0)], "tunic")
	dln(b(0.2, 0.6), b(0.6, -3.4), "tunic2", 0.6)
	trunk("skin")
	dln(b(-waist, 1.2), b(waist, 1.2), "gold", 1.0)
	ln(b(-chest + 0.6, 7.8), b(0.6, 5.6), "gold", 0.9)
	ln(b(0.6, 5.6), b(chest - 0.4, 7.6), "gold", 0.9)
	ddot(b(0.6, 5.4), 0.8, "gem")


func face() -> void:
	# a bird's head: white feathers, a fierce eye, a hooked beak
	ln(b(0.2, 8.0), head, "face", 2.4)
	dot(h(0, 0), 3.1, "face")
	poly([h(2.0, -1.4), h(5.2, -0.6), h(6.2, 0.8), h(5.4, 2.4), h(4.8, 1.2), h(2.6, 1.6)], "beak")
	dln(h(2.6, 0.6), h(5.0, 0.8), dk("beak", 0.35), 0.5)
	dln(h(0.6, -1.2), h(2.6, -0.8), "eye", 0.9)
	ddot(h(1.7, -0.4), 0.7, "eyecol")
	ddot(h(1.9, -0.4), 0.35, "eye")
	# the tall crown, tiered to a point
	poly([h(-2.6, -2.2), h(2.4, -2.2), h(2.0, -4.2), h(1.0, -5.0), h(0.4, -7.4), h(-0.6, -5.0), h(-1.8, -4.4)], "gold")
	ddot(h(0.0, -3.4), 0.7, "gem")
	dln(h(-2.4, -2.8), h(2.2, -2.8), dk("gold", 0.3), 0.5)


## The spear: a long red-lacquered shaft, a flame-shaped golden head and a red tassel.
func weapon() -> void:
	if p.get("noweapon", false):
		return
	var n := Vector2(sw.y, -sw.x)
	var tip := hand + sw * 15.0
	ln(hand - sw * 11.0, tip, "grip", 1.2)
	poly([tip + n * 1.4, tip + sw * 2.0 + n * 0.6, tip + sw * 6.0, tip + sw * 2.4 - n * 1.0, tip - n * 1.4], "blade")
	dln(tip, tip + sw * 5.0, "blade_hi", 0.5)
	ln(tip - n * 1.8, tip + n * 1.8, "gold", 0.9)
	var tas := tip - sw * 0.6
	ln(tas, tas + Vector2(-1.2 - hf * 0.4, 3.0), "tassel", 1.0)
	f._tip = f._tp(tip + sw * 6.0)
