extends "res://scripts/characters/character.gd"
## A pikeman of the pike-and-shot era: a steel morion with a tall comb and a brim peaked fore
## and aft, a buff leather coat under a breastplate and tassets, a red sash, grey breeches and
## stockings, and a pike far longer than the halberdier's halberd or the Swiss guard's. "choke"
## slides both hands up the shaft for close work.


func _init() -> void:
	arm_w = 2.6
	leg_w = 2.6
	waist = 2.8
	chest = 3.5


func poses() -> Dictionary:
	return {
		"idle": {"lean": 0, "crouch": 0, "stance": 5, "arm": 30, "sword": -88, "arm2": 110},
		"ready": {"lean": 10, "crouch": 3, "stance": 10, "arm": 50, "sword": -4},
		"run": {"arm": 100, "sword": -70},
		"run2": {"arm": 96, "sword": -68},
		"windup": {"arm": -100, "sword": -150},
		"slash": {"arm": 30, "sword": 24},
		"lowwind": {"arm": 110, "sword": 160},
		"slash_up": {"arm": -34, "sword": -54},
		"thrust_wind": {"arm": 140, "sword": -2},
		"thrust": {"arm": 10, "sword": 0, "ext": 1.0},
		"charge": {"arm": 20, "sword": 2},
		"crit_ready": {"lean": -2, "crouch": 0, "stance": 6, "arm": 10, "sword": -88, "arm2": 110},
		"jump": {"arm": -60, "sword": -40},
		"dodge": {"arm": 80, "sword": -60},
		"hurt": {"arm": 70, "sword": -40},
		"fallen": {"arm": 60, "sword": -6},
	}


func _skeleton() -> void:
	super()
	if p.get("choke", false):
		both_hands(-5.0, 5.0)
	else:
		both_hands(-11.0, -3.0)


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var s := 0.2 if rear else 0.0
	ln(hip, k, dk("pants", s), leg_w + 0.6)
	dot(k, 1.8, dk("pants", s))
	ln(k, ft + Vector2(0, -1), dk("stocking", s), leg_w - 0.4)
	shoe(k, ft, rear, "boots")


func torso() -> void:
	trunk("coat")
	var fl := hf * 0.3
	poly([b(-3.0, 1.6), b(3.0, 1.6), hip + Vector2(3.8, 4.6), hip + Vector2(-4.0 - fl, 4.6)], "coat")
	# breastplate and tassets
	poly([b(-3.2, 7.6), b(-2.2, 8.6), b(2.4, 8.6), b(3.8, 6.6), b(3.6, 3.4), b(2.4, 1.6), b(-2.6, 1.6)], "steel")
	dln(b(1.8, 8.2), b(2.6, 2.4), "blade_hi", 0.8)
	dln(b(0.6, 8.4), b(0.6, 2.0), "steel2", 0.6)
	poly([b(-1.4, 1.8), b(3.6, 1.8), hip + Vector2(4.4, 3.6), hip + Vector2(0.4, 4.0)], "steel")
	dln(hip + Vector2(0.8, 2.6), hip + Vector2(4.0, 2.4), "steel2", 0.6)
	# the sash, over the shoulder
	ln(b(-2.8, 8.4), b(3.2, 1.8), "sash", 1.3)
	ribbon([b(-2.8, 1.6), b(-4.2 - hf * 0.5, 0.4), b(-4.8 - hf, -1.6)], "sash", 1.0, 0.7)


func face() -> void:
	skull()
	poly([h(-3.2, 1.6), h(-3.4, -0.6), h(-1.4, -1.0), h(-1.2, 1.6)], "hair")
	dln(h(1.2, 1.8), h(3.0, 1.6), "hair", 0.9)  # a moustache
	ddot(h(2.6, 2.8), 0.6, "hair")
	eye()
	# the morion: a round crown, a tall comb, the brim swept up to points front and back
	poly([h(-3.0, -1.4), h(-2.6, -3.6), h(0.0, -4.6), h(2.6, -3.8), h(3.2, -1.6)], "steel")
	poly([h(-2.4, -3.8), h(-1.2, -6.6), h(1.4, -6.8), h(2.4, -4.0)], "steel")
	poly([h(-6.4, -3.2), h(-3.2, -1.2), h(3.4, -1.4), h(6.6, -3.4), h(4.0, -2.0), h(-4.0, -1.8)], "steel")
	dln(h(-1.0, -6.2), h(1.6, -4.0), "blade_hi", 0.6)
	dln(h(-2.6, -1.8), h(2.8, -2.0), "steel2", 0.6)


## The pike: a long ash shaft, a small leaf head on long steel cheeks.
func weapon() -> void:
	var n := Vector2(sw.y, -sw.x)
	var tip := hand + sw * 29.0
	ln(hand - sw * 13.0, tip, "grip", 1.1)
	ln(tip - sw * 3.0, tip, "steel", 0.8)
	poly([tip + n * 1.0, tip + sw * 3.6, tip - n * 1.0], "blade")
	dln(tip, tip + sw * 3.2, "blade_hi", 0.4)
	f._tip = f._tp(tip + sw * 3.6)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var s := 0.18 if rear else 0.0
	ln(from, to, dk("coat", s), arm_w)
	ln(from, from.lerp(to, 0.4), dk("sleeve", s), arm_w + 0.3)
	dot(to, 1.5, dk("glove", s))
