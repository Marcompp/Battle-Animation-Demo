extends "res://scripts/characters/character.gd"
## A gentleman: a grey bowler, a waxed moustache, a monocle, a bottle green tailcoat over
## a burgundy waistcoat, and spats. The cane has a sword in it: "cane" keeps it sheathed.
## "nohat" takes the hat off, and "hathand" puts it in his rear hand.


func _init() -> void:
	arm_w = 2.4
	waist = 2.6
	chest = 3.1
	arm2_rest = 155


func poses() -> Dictionary:
	return {
		"idle": {"lean": 0, "crouch": 0, "stance": 3, "arm": 52, "arm2": 100, "sword": 90, "cane": true},
		"ready": {"lean": 0, "crouch": 2, "stance": 9, "arm": 14, "arm2": 168, "sword": -14},
		"run": {"lean": 14, "arm": 60, "sword": -20, "arm2": 150, "cane": true},
		"run2": {"lean": 13, "arm": 70, "sword": -12, "arm2": 130, "cane": true},
		"thrust_wind": {"lean": -8, "arm": 165, "sword": -2, "arm2": 40},
		"thrust": {"lean": 20, "stance": 15, "arm": 2, "sword": -1, "arm2": 170},
		"windup": {"lean": -6, "arm": -122, "sword": -140},
		"slash": {"lean": 18, "arm": 26, "sword": 32},
		"slash_up": {"arm": -40, "sword": -54},
		"crit_ready": {"lean": 0, "crouch": 0, "stance": 3, "arm": 20, "arm2": 110, "sword": -78, "cane": true},
		"jump": {"arm": -30, "sword": -40},
		"dodge": {"lean": -22, "arm": 40, "sword": -10, "cane": true},
		"hurt": {"arm": 60, "sword": 22},
		"fallen": {"arm": 80, "sword": 14, "cane": true},
	}


func behind() -> void:
	# the tails of the coat
	var s := sin(f.t * 2.4) * 0.3
	poly([b(-2.8, 1.4), b(0.4, 1.0), hip + Vector2(-0.8 - hf * 0.3, 6.6), hip + Vector2(-2.0 - hf * 0.6, 5.2), hip + Vector2(-4.6 - hf * 0.8 + s, 7.8 - hf * 0.2)], "arm2")


func foot(k: Vector2, ft: Vector2, rear: bool) -> void:
	super(k, ft, rear)
	var v := (k - ft).normalized()
	ln(ft + v * 2.6, ft + v * 1.2, dk("shirt", 0.2) if rear else "shirt", 2.6)


func torso() -> void:
	trunk("tunic")
	poly([b(0.2, 8.6), b(2.8, 8.2), b(2.9, 4.4), b(2.5, 0.0), b(0.6, 0.0)], "vest")
	poly([b(0.8, 8.8), b(2.6, 8.4), b(1.9, 5.8)], "shirt")
	dln(b(1.6, 8.0), b(2.0, 6.0), "tie", 1.2)
	dln(b(0.2, 8.6), b(0.7, 0.2), "tunic2", 0.9)
	dln(b(1.0, 3.2), b(2.4, 2.4), "gold", 0.7)  # the watch chain
	dln(b(-2.6, 6.0), b(-2.2, 1.0), "tunic2", 0.8)


func face() -> void:
	skull()
	poly([h(-3.2, 1.2), h(-3.3, -1.2), h(-0.6, -1.4), h(-1.6, 1.6)], "hair")
	ln(h(1.0, 1.4), h(3.4, 1.2), "hair", 1.1)
	ln(h(3.4, 1.2), h(4.4, 0.4), "hair", 0.8)
	eye()
	dln(h(0.8, 0.9), h(2.6, 0.9), "gold", 0.6)  # the monocle
	dln(h(0.6, 0.6), h(-0.4, 2.8), "gold", 0.5)
	if p.get("nohat", false):
		poly([h(-3.4, -0.4), h(-3.0, -2.6), h(-0.6, -3.9), h(2.0, -3.6), h(3.0, -2.0), h(0.4, -2.2), h(-1.6, -0.4)], "hair")
	else:
		bowler(h(0, -2.2), nod)


## The hat, the middle of its brim at u, turned by r.
func bowler(u: Vector2, r: float) -> void:
	var pts: Array = []
	for i in 9:
		var a := PI + i / 8.0 * PI
		pts.append(u + Vector2(cos(a) * 3.3, sin(a) * 3.7 - 0.2).rotated(r))
	poly(pts, "hat")
	ln(u + Vector2(-4.6, 0.0).rotated(r), u + Vector2(4.6, -0.2).rotated(r), "hat", 1.3)
	dln(u + Vector2(-3.1, -1.0).rotated(r), u + Vector2(3.1, -1.1).rotated(r), "tie", 1.0)
	dln(u + Vector2(-1.4, -3.0).rotated(r), u + Vector2(0.4, -3.3).rotated(r), dk("hat", -0.3), 0.7)


func weapon() -> void:
	var n := Vector2(sw.y, -sw.x)
	if p.get("cane", false):
		# the whole stick, held by its silver knob
		var tip := hand + sw * 13.5
		ln(hand - sw * 0.6, tip, "grip", 1.4)
		ln(tip - sw * 1.4, tip, "gold", 1.4)
		dot(hand - sw * 1.4, 1.5, "gold")
		f._tip = f._tp(hand - sw * 1.4)
		return
	ln(hand - sw * 2.4, hand + sw * 1.2, "grip", 1.4)
	dot(hand - sw * 2.8, 1.4, "gold")
	ln(hand + sw * 1.3 - n * 1.0, hand + sw * 1.3 + n * 1.0, "gold", 0.9)
	f._tip = f._tp(blade(hand + sw * 1.4, sw, 15.0, 1.1))


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	ln(from, to, "arm2" if rear else "arm", arm_w)
	ln(from.lerp(to, 0.78), from.lerp(to, 0.9), "shirt", 2.2)
	dot(to, 1.5, "shirt")  # white gloves
	var v := (to - from).normalized()
	if rear and p.get("hathand", false):
		bowler(to + v * 1.6, v.angle() + PI / 2.0)
	elif rear and not p.get("cane", false):
		# the empty half of the cane
		v = v.rotated(-0.5)
		ln(to - v * 1.4, to + v * 9.0, "grip", 1.4)
		ln(to + v * 7.8, to + v * 9.0, "gold", 1.4)
