extends "res://scripts/characters/character.gd"
## The master of disguise, today got up in a ginger wig, false glasses, a false nose and a false
## moustache, under a tall mustard hat. The long teal coat is full of costumes, spare faces hang
## off his belt, and there is a dagger up the sleeve.
## Pose keys: "nocoat" and "nohat" (true) take those off (the wig goes with the hat: there is a
## bald man in shirt and braces under it all), "swirl" (0 to 1) sweeps the coat out.


func _init() -> void:
	arm_w = 2.3
	leg_w = 2.3
	waist = 2.5
	chest = 3.0
	arm2_rest = 120


func poses() -> Dictionary:
	return {
		"idle": {"lean": 3, "crouch": 1, "stance": 4, "arm": 58, "sword": -34, "arm2": 40},
		"ready": {"lean": 14, "crouch": 4, "stance": 8, "arm": 24, "sword": -20, "arm2": 140},
		"run": {"lean": 28, "arm": 130, "sword": 170, "arm2": 20},
		"run2": {"lean": 26, "arm": 124, "sword": 174, "arm2": 30},
		"windup": {"lean": -6, "arm": -122, "sword": -100, "arm2": 30},
		"slash": {"lean": 28, "arm": 26, "sword": 40, "arm2": 160, "swirl": 0.6},
		"lowwind": {"arm": 112, "sword": 140, "arm2": 30},
		"slash_up": {"lean": -2, "arm": -44, "sword": -58, "arm2": 150, "swirl": 0.5},
		"thrust_wind": {"arm": 166, "sword": 0, "arm2": 20},
		"thrust": {"lean": 26, "arm": 4, "sword": 0, "arm2": 160, "ext": 0.8},
		"crit_ready": {"lean": -2, "crouch": 0, "stance": 5, "arm": -10, "sword": -70, "arm2": -150, "swirl": 1.0},
		"jump": {"arm": -30, "sword": -30, "arm2": 160, "swirl": 0.8},
		"dodge": {"lean": -24, "arm": 50, "sword": -20, "arm2": 150, "swirl": 0.8},
		"hurt": {"arm": 80, "sword": 50, "arm2": 130},
		"fallen": {"arm": 90, "sword": 150, "arm2": 150},
	}


func behind() -> void:
	if p.get("nocoat", false):
		return
	var s := sin(f.t * 2.2) * 0.6
	var q := float(p.get("swirl", 0.0))
	poly([b(1.0, 8.6), b(-3.4, 8.0), b(-4.0 - hf * 0.4 - q * 2.0, 1.0), Vector2(hip.x - 6.4 - hf * 1.0 - q * 5.0 + s, -2.6 - q * 3.0), Vector2(hip.x - 2.6 - hf * 0.4 - q, -1.6), Vector2(hip.x + 1.0, -4.0), b(1.0, 0.0)], "tunic2")
	dpoly([b(-1.0, 1.0), Vector2(hip.x - 4.6 - hf * 0.8 - q * 3.6 + s, -3.4 - q * 2.4), Vector2(hip.x - 2.8 - hf * 0.4 - q, -2.4), b(0.6, 0.0)], "lining")


func torso() -> void:
	if p.get("nocoat", false):
		trunk("shirt")
		dln(b(-1.4, 8.2), b(-1.0, 0.6), "band", 0.9)
		dln(b(1.6, 8.4), b(1.6, 0.6), "band", 0.9)
	else:
		trunk("tunic")
		# the front skirts of the coat, open over the lining
		var x1 := lerpf(hip.x, fk.x, 0.8) + 2.4 + float(p.get("swirl", 0.0)) * 2.0
		poly([b(-waist, 1.4), b(waist, 1.4), Vector2(x1, hip.y + 7.4), Vector2(x1 - 2.6, hip.y + 7.8), b(0.8, -1.0), Vector2(hip.x - 2.6 - hf * 0.4, hip.y + 7.6), b(-waist - 0.4, 0.0)], "tunic")
		dln(b(1.2, 0.4), Vector2(x1 - 2.2, hip.y + 7.2), "lining", 0.9)
		dpoly([b(0.4, 8.6), b(2.8, 8.0), b(1.4, 3.6)], "shirt")
		dln(b(0.2, 8.4), b(1.4, 3.4), "lining", 1.0)
		# patches, sewn on from other coats
		dpoly([b(-2.2, 6.2), b(-0.6, 6.4), b(-0.8, 4.6), b(-2.3, 4.6)], "band")
	ln(b(-waist - 0.2, 1.0), b(waist + 0.2, 1.0), "belt", 1.3)
	spare(b(-1.7, -1.2), "bone")
	spare(b(1.5, -1.4), "devil")


## A spare face hanging off the belt.
func spare(at: Vector2, k: String) -> void:
	poly([at + Vector2(-1.4, -1.5), at + Vector2(1.4, -1.5), at + Vector2(1.2, 0.8), at + Vector2(0, 2.0), at + Vector2(-1.2, 0.8)], k)
	ddot(at + Vector2(-0.6, -0.4), 0.4, "eye")
	ddot(at + Vector2(0.6, -0.4), 0.4, "eye")


func face() -> void:
	ln(b(0.2, 8.0), head, "skin", 2.2)
	dot(h(0, 0), 3.1, "skin")
	if not p.get("nocoat", false):
		# the collar, turned up
		poly([b(-3.2, 7.6), b(-3.0, 11.2), b(-0.6, 9.2), b(2.4, 8.4), b(1.0, 7.4)], "tunic2")
	if not p.get("nohat", false):
		# the wig: a ginger frizz sticking out all round
		for q: Vector2 in [Vector2(-3.0, -1.2), Vector2(-3.7, 0.5), Vector2(-2.9, 1.9)]:
			dot(h(q.x, q.y), 1.7, "wig")
	# round glasses, eyebrows, a great pink nose and a moustache, all one piece
	ln(h(1.3, 2.1), h(4.2, 2.0), "hair", 1.3)
	dln(h(0.2, -2.3), h(3.0, -2.5), "hair", 0.8)
	ddot(h(1.3, -0.7), 1.5, "shirt")
	ddot(h(1.8, -0.6), 0.6, "eye")
	dln(h(-1.6, -0.8), h(0.2, -0.7), "hair", 0.5)
	dot(h(3.7, 0.3), 1.3, "nose")
	if not p.get("nohat", false):
		hat(h(0, -2.4), nod)


## The hat, the middle of its brim at u, turned by r.
func hat(u: Vector2, r: float) -> void:
	var pts: Array = []
	for v: Vector2 in [Vector2(-3.0, 0.2), Vector2(-2.6, -4.8), Vector2(-0.6, -5.8), Vector2(2.4, -5.0), Vector2(3.0, 0.0)]:
		pts.append(u + v.rotated(r))
	poly(pts, "hat")
	ln(u + Vector2(-4.8, 0.2).rotated(r), u + Vector2(4.8, 0.0).rotated(r), "hat", 1.3)
	dln(u + Vector2(-2.9, -1.2).rotated(r), u + Vector2(2.9, -1.4).rotated(r), "band", 1.3)


func weapon() -> void:
	var n := Vector2(sw.y, -sw.x)
	ln(hand - sw * 2.0, hand + sw * 0.9, "grip", 1.3)
	dot(hand - sw * 2.4, 0.9, "gold")
	ln(hand + sw * 1.1 - n * 1.8, hand + sw * 1.1 + n * 1.8, "gold", 1.1)
	f._tip = f._tp(blade(hand + sw * 1.4, sw, 9.0, 1.9))


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var s := 0.18 if rear else 0.0
	ln(from, to, dk("shirt" if p.get("nocoat", false) else "tunic", s), arm_w)
	if not p.get("nocoat", false):
		ln(from.lerp(to, 0.74), from.lerp(to, 0.94), dk("lining", s), 2.8)
	dot(to, 1.5, dk("shirt", s))
