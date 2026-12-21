extends "res://scripts/characters/character.gd"
## A goblin duelist: a scarlet doublet with a ruff he has to look over, bucket boots, a
## thin black moustache, and a hat a good deal bigger than he is, with an ostrich plume.
## "nohat" is without it; "hip" plants the rear hand there.


func _init() -> void:
	arm_w = 2.2
	leg_w = 2.4
	waist = 2.5
	chest = 2.9
	arm2_rest = -140


func poses() -> Dictionary:
	return {
		"idle": {"lean": -8, "crouch": 1, "stance": 6, "arm": 46, "arm2": 76, "sword": 40, "hip": true},
		"ready": {"lean": -2, "crouch": 3, "stance": 10, "arm": 12, "arm2": -128, "sword": -14},
		"thrust_wind": {"lean": -10, "arm": 160, "arm2": -20},
		"thrust": {"lean": 24, "stance": 15, "arm": 0, "arm2": -165, "sword": -2},
		"windup": {"arm": -120, "sword": -136, "arm2": 0},
		"slash": {"lean": 20, "arm": 24, "sword": 28, "arm2": -150},
		"slash_up": {"arm": -38, "sword": -52, "arm2": 160},
		"crit_ready": {"lean": -10, "crouch": 1, "stance": 7, "arm": -26, "sword": -74, "arm2": 76, "hip": true},
		"jump": {"arm": -28, "sword": -30, "arm2": 170, "kick": 0.4, "kang": 50.0},
		"hurt": {"arm": 60, "sword": 20, "arm2": 160},
		"fallen": {"arm": 76, "sword": 8, "arm2": 165},
	}


func _skeleton() -> void:
	super()
	if p.get("hip", false):
		back = b(-2.4, 1.4)


func behind() -> void:
	# a half cape off one shoulder
	var s := sin(f.t * 2.4) * 0.6
	poly([b(-2.6, 8.8), b(0.6, 8.8), hip + Vector2(-1.8 - hf * 0.6, 2.4), hip + Vector2(-6.4 - hf * 1.4 + s, 4.0 - hf * 0.6), b(-4.0, 5.0)], "cape")


func foot(k: Vector2, ft: Vector2, rear: bool) -> void:
	var q: Variant = dk("boots", 0.2) if rear else "boots"
	var top := k.lerp(ft, 0.25)
	ln(k.lerp(ft, 0.35), ft + Vector2(0, -1), q, 2.8)
	ln(top + Vector2(-1.8, 0), top + Vector2(1.8, 0), q, 1.7)
	super(k, ft, rear)


func torso() -> void:
	trunk("tunic")
	for i in 3:
		ddot(b(1.6, 6.0 - i * 1.9), 0.6, "gold")
	dln(b(-0.6, 7.6), b(-0.4, 1.4), "tunic2", 0.8)
	poly([b(-2.7, 1.0), b(2.7, 1.0), hip + Vector2(3.6, 2.8), hip + Vector2(-3.4 - hf * 0.3, 3.0)], "tunic")
	ln(b(-2.7, 1.0), b(2.7, 1.0), "belt", 1.4)
	ddot(b(1.8, 1.0), 0.9, "gold")


func face() -> void:
	ln(b(0.2, 8.0), head, "skin", 2.2)
	# the ruff
	for i in 6:
		var a := i / 5.0
		dot(h(lerpf(-3.8, 3.8, a), 3.7 + sin(a * PI) * 0.8), 1.4, "lace" if i % 2 == 0 else "lace2")
	dot(h(0, -0.2), 3.6, "skin")
	poly([h(2.4, -1.0), h(7.0, 0.4), h(6.6, 1.2), h(2.4, 1.0)], "skin")
	poly([h(-1.4, -1.2), h(-8.0, -2.6 + sin(f.t * 4.0) * 0.4), h(-1.8, 1.4)], "skin")
	dln(h(-2.0, -0.4), h(-5.8, -1.8), dk("skin", 0.3), 0.7)
	ln(h(2.6, 1.7), h(5.6, 2.6), "hair", 0.8)  # the moustache
	ln(h(5.6, 2.6), h(6.6, 1.8), "hair", 0.7)
	ddot(h(1.8, -0.8), 1.1, "glow")
	dln(h(2.0, -1.3), h(2.0, -0.3), "eye", 0.7)
	dln(h(0.8, -2.0), h(3.0, -1.9), "hair", 0.8)
	if p.get("nohat", false):
		for x: float in [-1.6, 0.0, 1.4]:
			ln(h(x, -3.2), h(x * 1.6 - 0.4, -5.2), "hair", 0.8)  # three hairs
		return
	var s := sin(f.t * 2.0) * 0.6
	ribbon([h(-0.6, -5.4), h(-3.4 - hf * 0.4, -8.4 + s), h(-7.6 - hf * 0.9, -7.8 + s), h(-10.6 - hf * 1.3, -4.6 + s * 1.6)], "plume", 2.6, 1.8)
	dln(h(-1.0, -5.8), h(-7.0 - hf * 0.9, -7.6 + s), "lace2", 0.6)
	poly([h(-6.8, -3.4), h(-3.0, -3.8), h(-2.6, -6.6), h(2.2, -6.8), h(2.8, -3.8), h(7.4, -4.6), h(6.0, -2.4), h(0.0, -1.9), h(-5.6, -2.0)], "hat")
	dln(h(-2.8, -4.2), h(2.8, -4.3), "gold", 1.0)


func weapon() -> void:
	var n := Vector2(sw.y, -sw.x)
	ln(hand - sw * 2.2, hand + sw * 1.0, "grip", 1.3)
	ln(hand + sw * 1.3 - n * 2.0, hand + sw * 1.3 + n * 2.0, "gold", 1.1)
	ln(hand + sw * 1.3 - n * 2.0, hand - sw * 1.8 - n * 1.4, "gold", 0.8)  # the knuckle bow
	var u := hand + sw * 1.4
	var tip := u + sw * 17.0
	ln(u, u + sw * 9.0, "blade", 1.1)
	ln(u + sw * 9.0, tip, "blade", 0.8)
	dln(u + sw * 0.6, u + sw * 9.0, "blade_hi", 0.5)
	f._tip = f._tp(tip)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var q: Variant = "arm2" if rear else "arm"
	if rear and p.get("hip", false):
		var e := from.lerp(to, 0.5) - fwd * 3.4
		ln(from, e, q, arm_w)
		ln(e, to, q, 2.0)
		dot(to, 1.4, dk("skin", 0.15))
		return
	dot(from.lerp(to, 0.25), 1.9, q)  # a puffed shoulder
	ln(from, to, q, arm_w)
	ln(from.lerp(to, 0.76), from.lerp(to, 0.92), "lace", 2.4)
	dot(to, 1.5, dk("skin", 0.15) if rear else "skin")
