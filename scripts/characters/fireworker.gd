extends "res://scripts/characters/character.gd"
## A fireworker: a red cap with a gold knob, a padded red jacket fastened with gold frogs,
## black trousers, cloth shoes, a smudge of soot on the cheek, a bamboo rack of rockets on
## his back, a rocket on its stick in his hand and a smouldering joss stick in the other
## to light the fuses. Pose keys: "rockets" how many are left on the rack (5 when full),
## "held" false for an empty hand, "lit" a fuse spitting sparks.


func _init() -> void:
	arm_w = 2.4
	waist = 3.0
	chest = 3.4


func poses() -> Dictionary:
	return {
		"idle": {"lean": 2, "crouch": 1, "stance": 5, "arm": 50, "sword": -60, "arm2": 70},
		"ready": {"lean": 4, "crouch": 2, "stance": 6, "arm": 20, "sword": -30, "arm2": 40},
		"aim": {"lean": -2, "crouch": 2, "stance": 8, "arm": -10, "sword": -22, "arm2": -20, "lit": true},
		"crit_ready": {"lean": -6, "crouch": 1, "stance": 6, "arm": -50, "sword": -70, "arm2": 20},
		"run": {"lean": 22, "arm": 60, "sword": -50, "arm2": 120, "hair": 4},
		"run2": {"lean": 20, "arm": 64, "sword": -54, "arm2": 115, "hair": 5},
		"windup": {"arm": -120, "sword": -100, "arm2": 120},
		"slash": {"arm": 30, "sword": 10, "arm2": 140},
		"jump": {"arm": -60, "sword": -70, "arm2": 120},
		"dodge": {"arm": 50, "sword": -60, "arm2": 140},
		"hurt": {"arm": 70, "sword": -30, "arm2": 150},
		"fallen": {"arm": 90, "sword": -10, "arm2": 160},
	}


func behind() -> void:
	# the rack on his back: a bamboo frame, the rockets standing up in it, sticks below
	var n := int(p.get("rockets", 5))
	var base := b(-chest - 0.6, 1.0)
	ln(base, base + up * 11.0, "bamboo", 1.0)
	ln(base + up * 3.0 - fwd * 0.6, base + up * 3.0 + fwd * 3.6, "bamboo", 0.8)
	ln(base + up * 8.0 - fwd * 0.6, base + up * 8.0 + fwd * 3.6, "bamboo", 0.8)
	for i in n:
		var x := -1.2 + i * 1.1 - 2.0
		var r := b(-chest + x, 6.0 + (i % 2) * 1.2)
		ln(r - up * 6.0, r, "bamboo", 0.5)
		rocket(r, up, i % 3)


## A rocket on its stick: the paper tube from u along d, a cone at the head, its colour
## band by kind.
func rocket(u: Vector2, d: Vector2, kind: int) -> void:
	var tube: String = ["paper", "paper2", "paper3"][kind]
	ln(u, u + d * 3.4, tube, 1.4)
	poly([u + d * 3.4 + Vector2(d.y, -d.x) * 0.8, u + d * 5.0, u + d * 3.4 - Vector2(d.y, -d.x) * 0.8], "gold")
	dln(u + d * 1.4 + Vector2(d.y, -d.x) * 0.7, u + d * 1.4 - Vector2(d.y, -d.x) * 0.7, "gold", 0.5)


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var q: Variant = dk("pants", 0.2) if rear else "pants"
	ln(hip, k, q, leg_w + 0.3)
	ln(k, ft + Vector2(0, -1), q, leg_w)
	foot(k, ft, rear)


func torso() -> void:
	# the padded jacket, quilted, fastened across with frogs
	poly([b(-chest, 7.6), b(-chest + 1.0, 8.8), b(chest - 1.0, 8.8), b(chest, 7.4), b(waist + 0.6, -2.4), b(-waist - 0.6, -2.4)], "tunic")
	for i in 3:
		ddot(b(1.4, 6.6 - i * 2.4), 0.6, "gold")
		dln(b(0.4, 6.6 - i * 2.4), b(2.4, 6.6 - i * 2.4), "gold", 0.5)
	dln(b(-chest + 0.6, 4.2), b(chest - 0.6, 4.0), dk("tunic", 0.2), 0.5)
	dpoly([b(-1.2, 8.8), b(2.0, 8.8), b(1.6, 7.8), b(-0.8, 7.8)], "tunic2")  # the collar
	# a strap for the rack
	dln(b(-chest + 0.4, 8.2), b(waist - 0.4, -1.0), "bamboo", 0.8)


func face() -> void:
	skull()
	eye()
	ddot(h(1.2, 1.6), 0.8, Color(0.25, 0.22, 0.22, 0.6))  # soot
	dln(h(2.2, 2.0), h(2.9, 1.9), dk("skin", 0.3), 0.5)
	poly([h(-3.2, 1.0), h(-3.4, -1.4), h(-1.4, -2.0), h(-0.8, 0.6)], "hair")
	# the round cap and its knob
	poly([h(-3.4, -1.6), h(3.4, -1.8), h(2.8, -3.8), h(0.0, -4.6), h(-2.8, -3.6)], "hat")
	dln(h(-3.4, -1.8), h(3.4, -2.0), "gold", 0.7)
	dot(h(0.0, -5.0), 0.9, "gold")


func weapon() -> void:
	# the joss stick in the rear hand, its tip glowing
	var jd := Vector2.from_angle(deg_to_rad(float(p.get("arm2", 70.0)) - 70.0))
	dln(back, back + jd * 4.0, "bamboo", 0.5)
	ddot(back + jd * 4.0, 0.5, Color(1.0, 0.5, 0.2))
	if not p.get("held", true):
		f._tip = f._tp(hand)
		return
	ln(hand - sw * 6.0, hand + sw * 1.0, "bamboo", 0.6)
	rocket(hand + sw * 1.0, sw, 0)
	if p.get("lit", false) and not mono:
		var q := hand + sw * 0.8
		for i in 3:
			var d := Vector2.from_angle(f.t * 23.0 + i * 2.1)
			ln(q, q + d * 1.4, Color(1.0, 0.85, 0.3), 0.4)
	f._tip = f._tp(hand + sw * 6.0)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var s := 0.18 if rear else 0.0
	ln(from, to, dk("tunic", s), arm_w + 0.3)
	dln(from.lerp(to, 0.86), from.lerp(to, 0.96), dk("tunic2", s), arm_w + 0.5)  # the cuff
	dot(to, 1.4, dk("skin", 0.15 + s))
