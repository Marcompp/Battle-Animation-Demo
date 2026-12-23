extends "res://scripts/characters/character.gd"
## A saint: a serene young woman in a long white gown, a blue mantle over her head and
## shoulders lined with gold, a white lily in her rear hand, and behind her head a halo, a
## disc of golden light. Her magic is that light: from her raised hand, and from the halo.
##
## Pose keys: "lit" (0 to 1) makes the halo blaze; "nohalo" leaves it off her head (it is
## out of her hands in a critical); "pray" puts the hands together before her.


func _init() -> void:
	arm_w = 2.0
	leg_w = 2.3
	waist = 2.4
	chest = 2.8
	arm2_rest = 112


func poses() -> Dictionary:
	return {
		"idle": {"lean": 0, "crouch": 0, "stance": 3, "arm": 74, "sword": 0, "arm2": 112},
		"ready": {"lean": 4, "crouch": 1, "stance": 4, "arm": 20, "sword": 0, "arm2": 120},
		"cast": {"lean": -2, "crouch": 1, "stance": 5, "arm": -10, "sword": 0, "arm2": 130, "lit": 0.6},
		"cast_up": {"lean": -6, "crouch": 0, "stance": 5, "arm": -60, "sword": 0, "arm2": 140, "lit": 1.0},
		"crit_ready": {"lean": -6, "crouch": 0, "stance": 4, "arm": -80, "sword": 0, "arm2": -100, "lit": 1.0},
		"windup": {"lean": -8, "arm": -120, "arm2": 140},
		"slash": {"lean": 18, "arm": 20, "arm2": 130},
		"run": {"lean": 16, "arm": 60, "arm2": 150, "hair": 4},
		"run2": {"lean": 15, "arm": 64, "arm2": 145, "hair": 5},
		"dodge": {"lean": -18, "arm": 60, "arm2": 150, "hair": 4},
		"hurt": {"lean": -18, "arm": 80, "arm2": 150},
		"fallen": {"arm": 90, "arm2": 160},
	}


## Praying hands meet before the chest.
func _skeleton() -> void:
	super()
	if p.get("pray", false):
		hand = b(chest + 2.2, 6.4)
		back = b(chest + 1.8, 6.0)


func behind() -> void:
	if not p.get("nohalo", false):
		halo(h(-1.4, -1.2), 1.0)
	# the mantle, falling down her back
	poly([h(-1.6, -3.4), h(-3.6, -1.0), b(-chest - 1.6 - hf * 0.5, 2.0), b(-chest - 2.4 - hf * 0.8, -4.0), b(-chest + 0.6, -2.0), b(-chest + 0.4, 8.0)], "mantle")
	dln(h(-3.6, -1.0), b(-chest - 2.2 - hf * 0.8, -3.6), "gold", 0.6)


## The halo: a disc of light round c, s its size; brighter with "lit".
func halo(c0: Vector2, s: float) -> void:
	var lit := clampf(float(p.get("lit", 0.3)), 0.0, 1.0)
	if not mono:
		dot(c0, (4.8 + lit * 1.2) * s, Color(1.0, 0.92, 0.55, 0.25 + lit * 0.25))
	var prev := c0 + Vector2(4.4 * s, 0)
	for i in range(1, 17):
		var q := c0 + Vector2(cos(i * TAU / 16.0), sin(i * TAU / 16.0)) * 4.4 * s
		ln(prev, q, "halo", 0.9)
		prev = q
	if not mono and lit > 0.5:
		for i in 8:
			var a: float = i * TAU / 8.0 + f.t * 0.6
			dln(c0 + Vector2(cos(a), sin(a)) * 5.0 * s, c0 + Vector2(cos(a), sin(a)) * (6.0 + lit) * s, Color(1.0, 0.95, 0.7, 0.6), 0.5)


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	# bare feet under the hem
	poly([ft + Vector2(-1.4, -1.4), ft + Vector2(1.0, -1.4), ft + Vector2(2.6, -0.3), ft + Vector2(2.6, 0.3), ft + Vector2(-1.6, 0.3)], dk("skin", 0.2) if rear else "skin")


func torso() -> void:
	skirt("tunic", 0.8)
	dln(b(1.0, 0.0), Vector2(ff.x * 0.6, -0.8), "tunic2", 0.6)
	trunk("tunic")
	# the mantle over the shoulders, closed with a gold clasp, its gold edge
	poly([b(-chest - 0.4, 9.0), b(chest + 0.2, 9.0), b(chest + 0.6, 6.4), b(1.2, 4.4), b(-chest - 0.6, 5.4)], "mantle")
	dln(b(chest + 0.6, 6.4), b(1.2, 4.4), "gold", 0.5)
	ddot(b(1.0, 8.2), 0.6, "gold")
	# a gold cord at the waist
	ln(b(-waist - 0.1, 1.8), b(waist + 0.1, 1.8), "gold", 0.7)
	ribbon([b(waist - 0.6, 1.6), b(waist - 0.4 - hf * 0.2, -1.6), b(waist - 0.8 - hf * 0.4, -3.8)], "gold", 0.6, 0.4)


func face() -> void:
	skull()
	# eyes lowered, serene; a small mouth
	dln(h(1.2, -0.2), h(2.2, 0.0), "eye", 0.6)
	dln(h(1.8, 1.9), h(2.5, 1.9), dk("skin", 0.3), 0.4)
	# hair under the mantle, and the mantle over the head
	poly([h(-2.6, 1.2), h(-2.4, -1.4), h(1.6, -2.4), h(2.6, -1.4), h(0.6, -1.2), h(-0.8, 0.4), h(-1.0, 2.0)], "hair")
	poly([h(-3.6, 2.4), h(-3.4, -1.6), h(-1.2, -3.6), h(1.8, -3.4), h(3.0, -2.4), h(0.6, -2.4), h(-1.6, -1.0), h(-2.0, 2.6)], "mantle")
	dln(h(-1.6, -1.0), h(3.0, -2.4), "gold", 0.4)


## The lily in the rear hand; the front hand is open, raised to bless or to cast.
func weapon() -> void:
	f._tip = tp(hand + Vector2.from_angle(deg_to_rad(float(p.get("arm", 0.0)))) * 1.6)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var s := 0.15 if rear else 0.0
	ln(from, to, dk("tunic", s), arm_w)
	# the wide sleeve's hanging edge
	var el := from.lerp(to, 0.7)
	poly([el, to, to + Vector2(-0.4, 2.2)], dk("tunic", s + 0.08))
	dot(to, 1.2, dk("skin", s))
	if rear and not p.get("pray", false):
		ln(to + Vector2(0, 1.2), to + Vector2(1.6, -6.0), "stem", 0.5)
		for k in 3:
			var a := deg_to_rad(-60.0 - 60.0 * k)
			poly([to + Vector2(1.6, -6.0), to + Vector2(1.6, -6.0) + Vector2(cos(a), sin(a)) * 2.0 + Vector2(0, -0.6), to + Vector2(2.4, -6.6)], "lily")
	elif not rear and p.get("lit", 0.0) > 0.5 and not mono:
		dot(to, 2.0, Color(1.0, 0.95, 0.7, 0.4))
