extends "res://scripts/characters/character.gd"
## A cave elf sentinel: short and tan, in plate the grey of slate, a lit crystal on the brow
## of the helmet, a dark purple braid out of the back of it, a crystal-headed spear, and a
## round shield cut from a geode. "bash" holds the shield in front of everything; "ball"
## (radians) curls up behind it and rolls; "noshield" has left it standing somewhere.


func _init() -> void:
	arm_w = 2.8
	leg_w = 2.9
	waist = 3.0
	chest = 3.8
	arm2_rest = 10


func poses() -> Dictionary:
	return {
		"idle": {"lean": 0, "crouch": 1, "stance": 5, "arm": 150, "sword": -84, "arm2": 40},
		"ready": {"lean": 10, "crouch": 4, "stance": 9, "arm": 168, "sword": -6, "arm2": 8},
		"run": {"arm": 160, "sword": -4, "arm2": 0},
		"run2": {"arm": 156, "sword": -2, "arm2": 2},
		"windup": {"arm": -140, "sword": -30, "arm2": 10},
		"slash": {"arm": 30, "sword": 24, "arm2": 130},
		"lowwind": {"arm": 140, "sword": 10, "arm2": 6},
		"slash_up": {"arm": -30, "sword": -44, "arm2": 120},
		"thrust_wind": {"arm": 172, "sword": -2, "arm2": 0},
		"thrust": {"arm": 6, "sword": 0, "arm2": 130},
		"crit_ready": {"lean": -2, "crouch": 1, "stance": 7, "arm": 172, "sword": -78, "arm2": 6},
		"jump": {"arm": -110, "sword": 30, "arm2": 20},
		"dodge": {"arm": 120, "sword": -20, "arm2": 0},
		"hurt": {"arm": 70, "sword": -30, "arm2": 140},
		"fallen": {"arm": 60, "sword": -4, "arm2": 150},
	}


func draw(pose: Dictionary, c0: Color, flat: bool) -> void:
	if not pose.has("ball"):
		super(pose, c0, flat)
		return
	# curled up behind the shield: a boulder with a braid
	p = pose
	col = c0
	mono = flat
	var m := Vector2(0, -8.6)
	var a := float(p["ball"])
	f._tip = f._tp(m)
	f._eye = f._tp(m)
	var tail := Vector2.from_angle(a + 2.4)
	ribbon([m + tail * 7.0, m + tail.rotated(-0.5) * 11.0, m + tail.rotated(-0.9) * 12.5], "hair", 2.4, 1.2)
	dot(m, 8.6, "plate2")
	ddot(m, 7.8, "plate")
	geode(m, Vector2.from_angle(a), 7.0)


## The geode shield, centred on m, u its "up": a rind of stone round a bed of crystal.
func geode(m: Vector2, u: Vector2, r: float) -> void:
	var rim: Array = []
	var inner: Array = []
	for i in 10:
		var d := u.rotated(i * TAU / 10.0)
		rim.append(m + d * r * (1.0 if i % 2 == 0 else 0.93))
		inner.append(m + d * r * (0.72 if i % 2 == 0 else 0.6))
	poly(rim, "stone")
	dpoly(inner, "gem2")
	for i in 5:
		var d := u.rotated(i * TAU / 5.0 + 0.3)
		var n := Vector2(d.y, -d.x)
		dpoly([m + n * r * 0.1, m + d * r * 0.56, m - n * r * 0.13], "gem" if i % 2 == 0 else "gem3")
	ddot(m, r * 0.14, "blade_hi")


func shield() -> void:
	if not p.get("noshield", false):
		geode(back + Vector2(1.6, 0.4), up, 7.2)


func behind() -> void:
	var s := sin(f.t * 2.6) * 0.5
	ribbon([h(-2.4, 0.4), h(-4.6 - hf * 0.5, 3.4 + s), h(-5.4 - hf * 1.0, 7.4 - s), h(-4.8 - hf * 1.3, 10.6 + s)], "hair", 2.6, 1.5)
	dln(h(-4.4 - hf * 0.5, 4.8), h(-6.0 - hf * 0.6, 4.4), "gem", 0.9)
	dln(h(-4.6 - hf * 1.0, 8.0), h(-6.4 - hf * 1.0, 7.8), "gem", 0.9)
	if not p.get("bash", false):
		shield()


func front() -> void:
	if p.get("bash", false):
		shield()


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var s := 0.2 if rear else 0.0
	ln(hip, k, dk("plate2", s), leg_w + 0.4)
	ln(k, ft + Vector2(0, -1), dk("plate", s), leg_w)
	dot(k, 1.9, dk("plate", s))
	ddot(k + Vector2(0.5, -0.2), 0.7, dk("gem", s))
	foot(k, ft, rear)


func torso() -> void:
	trunk("plate")
	dpoly([b(-3.4, 6.8), b(-0.6, 8.4), b(-0.8, 1.4), b(-2.8, 1.4)], "plate2")
	# facets
	dln(b(-0.4, 5.0), b(3.2, 6.6), "plate_hi", 0.7)
	dln(b(-0.4, 5.0), b(2.8, 1.8), "plate2", 0.7)
	poly([b(-3.1, 1.6), b(3.1, 1.6), hip + Vector2(4.2, 3.4), hip + Vector2(1.6, 4.4), hip + Vector2(-1.0, 3.6), hip + Vector2(-4.0, 4.2)], "plate2")
	ln(b(-3.0, 1.4), b(3.0, 1.4), "belt", 1.4)
	ddot(b(1.4, 1.4), 1.0, "gem")


func face() -> void:
	skull()
	poly([h(0.2, 0.8), h(3.0, 1.0), h(2.4, 3.2), h(0.4, 3.2)], "skin")
	eye()
	dln(h(1.8, 1.8), h(2.8, 1.7), dk("skin", 0.35), 0.6)
	# an open helmet, its cheek guard, and a crest of stubby crystals
	poly([h(-3.8, 2.8), h(-3.9, -1.6), h(-2.2, -4.0), h(1.0, -4.5), h(3.7, -2.8), h(3.9, -1.4), h(0.8, -1.4), h(0.2, 0.4), h(0.4, 3.0), h(-1.4, 3.6)], "plate")
	dln(h(-3.2, -1.2), h(3.6, -1.9), "plate2", 0.8)
	ear("skin", 5.4, 1.6)
	poly([h(-2.8, -3.2), h(-3.4, -6.4), h(-1.2, -4.0)], "gem3")
	poly([h(-1.4, -3.8), h(-0.8, -7.6), h(0.8, -4.0)], "gem")
	ddot(h(2.9, -2.6), 1.1, "gem")
	ddot(h(3.1, -2.7), 0.5, "blade_hi")


func weapon() -> void:
	if p.get("noweapon", false):
		return  # thrown (_javelin): the hands are empty
	var n := Vector2(sw.y, -sw.x)
	var u := hand + sw * 12.0
	ln(hand - sw * 11.0, u, "grip", 1.4)
	ln(u - sw * 1.6, u + sw * 0.4, "plate2", 2.2)
	poly([u + n * 1.2, u + sw * 2.6 + n * 2.1, u + sw * 9.0, u + sw * 2.0 - n * 2.1, u - n * 1.2], "blade")
	dln(u + sw * 0.6, u + sw * 8.4, "blade_hi", 0.8)
	f._tip = f._tp(u + sw * 9.0)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var s := 0.2 if rear else 0.0
	ln(from, to, dk("plate2", s), arm_w)
	ln(from.lerp(to, 0.5), from.lerp(to, 0.9), dk("plate", s), arm_w + 0.3)
	dot(to, 1.6, dk("skin", s))
	dot(from + Vector2(0, 0.2), 2.5, dk("plate", s))
	ddot(from + Vector2(0.4, -0.4), 0.8, dk("gem", s))
