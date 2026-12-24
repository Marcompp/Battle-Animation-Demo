extends "res://scripts/characters/character.gd"
## A wizard, the road-worn sort (the archmage, Meridius, is the court sort): patched grey robes,
## a grey beard tucked into a rope belt, a wide hat with its crown bent over, and a staff that is
## still mostly tree, its roots closed round a crystal. The crystal burns in the colour of the
## spell that comes next ("elem" 0 to 3 shows another; "lit", 0 to 1, how bright).

const ELEM := [Color("#ff7a2a"), Color("#8adcff"), Color("#ffe85a"), Color("#8cf08c")]  ## fire, ice, lightning, wind


func _init() -> void:
	arm_w = 2.3
	waist = 2.9
	chest = 3.1
	arm2_rest = 100


func poses() -> Dictionary:
	return {
		"idle": {"lean": 6, "crouch": 1, "stance": 4, "arm": 24, "sword": -86, "arm2": 74},
		"ready": {"lean": 8, "crouch": 2, "stance": 6, "arm": 14, "sword": -74},
		"cast": {"lean": -4, "crouch": 1, "stance": 7, "arm": -28, "sword": -84, "arm2": -150, "lit": 0.7},
		"cast_up": {"lean": 14, "crouch": 3, "stance": 9, "arm": 4, "sword": -30, "arm2": 150, "ext": 0.6, "lit": 1.0},
		"crit_ready": {"lean": -8, "crouch": 0, "stance": 6, "arm": -44, "sword": -84, "arm2": -140, "lit": 1.0},
		"windup": {"lean": -12, "crouch": 2, "stance": 8, "arm": -110, "sword": -140},
		"slash": {"lean": 20, "crouch": 4, "stance": 11, "arm": 24, "sword": 26},
		"slash_up": {"lean": -4, "crouch": 1, "stance": 8, "arm": -30, "sword": -50},
		"thrust": {"lean": 18, "crouch": 3, "stance": 11, "arm": 0, "sword": 0},
		"run": {"lean": 20, "arm": 50, "sword": -50, "arm2": 140, "hair": 3},
		"run2": {"lean": 19, "arm": 56, "sword": -54, "arm2": 130, "hair": 4},
		"jump": {"arm": -40, "sword": -80, "arm2": -130},
		"dodge": {"lean": -16, "arm": 30, "sword": -70, "arm2": 150},
		"hurt": {"lean": -16, "arm": 50, "sword": -50, "arm2": 150},
		"fallen": {"arm": 80, "sword": 4, "arm2": 160},
	}


func _skeleton() -> void:
	super()
	both_hands(-8.0, 6.0)


func elem() -> int:
	return int(p.get("elem", f.spell_i % 4))


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	foot(k, ft, rear)


func torso() -> void:
	skirt("tunic", 1.4)
	var x1 := maxf(bf.x, minf(ff.x, 13.0)) + 1.0
	dln(Vector2(hip.x + 0.4, hip.y + 2.0), Vector2(x1 - 3.6, -2.2), "tunic2", 0.8)
	dln(Vector2(hip.x - 1.6, hip.y + 2.0), Vector2(minf(bf.x, ff.x) + 0.6, -2.2), "tunic2", 0.8)
	# two patches, sewn on in a hurry
	dpoly([Vector2(x1 - 3.0, -5.2), Vector2(x1 - 0.8, -4.8), Vector2(x1 - 0.8, -2.8), Vector2(x1 - 2.8, -3.0)], "patch")
	trunk("tunic")
	# a travelling cloak over the shoulders
	poly([b(-chest - 0.8, 3.0 - hf * 0.1), b(-chest - 0.4, 8.0), b(-1.0, 9.6), b(1.6, 9.4), b(chest + 0.4, 7.0), b(1.0, 5.6), b(-1.0, 3.4)], "coat")
	ln(b(-waist - 0.2, 1.0), b(waist + 0.3, 1.0), "rope", 1.2)
	dln(b(waist - 1.0, 0.8), b(waist - 0.6, -2.8), "rope", 0.7)
	# a pouch
	dot(b(-1.6, -0.4), 1.4, "patch")


func face() -> void:
	skull()
	var w := sin(f.t * 2.0) * 0.3 - hf * 0.12
	# a big nose, brows like eaves, and all that beard
	poly([h(-3.4, 2.4), h(-3.6, -1.6), h(-1.0, -2.4), h(-0.8, 1.6)], "hair")
	poly([h(2.4, -0.8), h(4.8, 0.9), h(2.6, 1.4)], "skin")
	eye()
	poly([h(-1.8, 1.2), h(1.2, 1.7), h(3.6, 1.2), h(3.6, 3.4), h(2.8 + w, 8.2), h(1.2 + w, 11.4), h(-0.2 + w, 8.0), h(-1.8, 4.0)], "hair")
	dln(h(0.6, 3.0), h(1.0 + w, 9.0), dk("hair", 0.18), 0.6)
	dln(h(2.2, 3.0), h(1.9 + w, 7.6), dk("hair", 0.18), 0.6)
	dln(h(1.4, 1.8), h(3.6, 1.3), "hair2", 0.9)
	dln(h(0.8, -1.5), h(3.0, -1.2), "hair2", 1.1)
	# the hat: a brim like a table, and a crown that gave up half way
	var s := sin(f.t * 1.8) * 0.4
	poly([h(-3.2, -2.2), h(3.2, -2.2), h(1.6, -6.4), h(-0.6, -9.6), h(-4.6 - hf * 0.3, -10.6 + s), h(-7.0 - hf * 0.5, -7.8 + s), h(-4.6 - hf * 0.3, -8.4 + s), h(-2.8, -6.4)], "hat")
	ln(h(-6.8, -1.2), h(0.0, -2.5), "hat", 1.5)
	ln(h(0.0, -2.5), h(6.6, -1.7), "hat", 1.5)
	dln(h(-3.0, -3.0), h(3.0, -3.0), "band", 1.0)
	dln(h(-2.0, -6.6), h(0.6, -7.0), dk("hat", 0.3), 0.7)
	ddot(h(1.6, -3.0), 0.8, "gold")


func weapon() -> void:
	var n := Vector2(sw.y, -sw.x)
	var top := hand + sw * 11.0
	# a crooked shaft, thicker towards the head
	ln(hand - sw * 12.0, hand - sw * 3.0 + n * 0.5, "grip", 1.1)
	ln(hand - sw * 3.0 + n * 0.5, hand + sw * 5.0 - n * 0.4, "grip", 1.4)
	ln(hand + sw * 5.0 - n * 0.4, top, "grip", 1.7)
	ln(hand + sw * 6.0, hand + sw * 7.6 + n * 2.2, "grip", 0.9)
	var c0 := top + sw * 2.6
	var g: Color = ELEM[elem()]
	var lit := float(p.get("lit", 0.0))
	if not mono:
		dot(c0, 3.6 + lit * 2.6 + sin(f.t * 6.0) * 0.3, Color(g, 0.2 + lit * 0.14))
	poly([c0 - sw * 2.2, c0 + n * 1.6, c0 + sw * 2.6, c0 - n * 1.6], g)
	dln(c0 - sw * 1.0 + n * 0.5, c0 + sw * 1.6, Color(1, 1, 1, 0.9), 0.7)
	# the roots, closed round it
	ln(top, c0 + n * 2.4 - sw * 0.4, "grip", 1.2)
	ln(c0 + n * 2.4 - sw * 0.4, c0 + n * 1.3 + sw * 2.4, "grip", 0.9)
	ln(top, c0 - n * 2.4 - sw * 0.4, "grip", 1.2)
	ln(c0 - n * 2.4 - sw * 0.4, c0 - n * 1.5 + sw * 1.8, "grip", 0.9)
	f._tip = f._tp(c0)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var v := (to - from).normalized()
	var n := Vector2(v.y, -v.x)
	poly([from + n * 1.3, to - v * 1.0 + n * 1.2, to - v * 0.6 - n * 2.8, from - n * 1.3], dk("tunic", 0.2) if rear else dk("tunic", -0.08))
	dot(to, 1.4, dk("skin", 0.15) if rear else "skin")
