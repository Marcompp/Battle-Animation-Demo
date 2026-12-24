extends "res://scripts/characters/character.gd"
## A seamstress: grey-streaked hair in a bun stuck through with pins, round spectacles, a long
## plum dress with a white apron, a yellow tape measure round her neck, a pincushion on her
## wrist, and a pair of tailor's shears as long as her arm, held in both hands. "open" (0 to
## 1) parts the blades.


func _init() -> void:
	arm_w = 2.2
	leg_w = 2.4
	waist = 2.4
	chest = 3.0


func poses() -> Dictionary:
	return {
		"idle": {"lean": 2, "crouch": 1, "stance": 4, "arm": 50, "sword": -30, "open": 0.0},
		"ready": {"lean": 10, "crouch": 3, "stance": 8, "arm": 20, "sword": -6, "open": 0.4},
		"run": {"arm": 80, "sword": -10},
		"run2": {"arm": 76, "sword": -8},
		"windup": {"arm": -110, "sword": -130, "open": 0.8},
		"slash": {"arm": 30, "sword": 30, "open": 0.0},
		"lowwind": {"open": 0.7},
		"slash_up": {"open": 0.0},
		"thrust_wind": {"arm": 150, "sword": 0, "open": 0.8},
		"thrust": {"arm": 4, "sword": 0, "open": 0.0},
		"crit_ready": {"lean": 0, "crouch": 1, "stance": 5, "arm": -40, "sword": -80, "open": 0.9},
		"jump": {"arm": -60, "sword": -70, "open": 0.6},
		"dodge": {"arm": 70, "sword": -30},
		"hurt": {"arm": 70, "sword": 20},
		"fallen": {"arm": 80, "sword": 30},
	}


func _skeleton() -> void:
	super()
	if not p.has("arm2"):
		back = hand - sw * 1.2 + Vector2(sw.y, -sw.x) * 1.4


func behind() -> void:
	# the bun, and the pins through it
	dot(h(-2.8, -2.2), 2.0, "hair")
	ln(h(-4.6, -4.4), h(-1.2, -1.0), "steel", 0.5)
	ddot(h(-4.6, -4.4), 0.6, "band")
	ln(h(-5.0, -2.0), h(-1.0, -3.4), "steel", 0.5)
	ddot(h(-5.0, -2.0), 0.6, "gold")


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	shoe(k, ft, rear, "boots")


func torso() -> void:
	skirt("tunic", 1.0)
	trunk("tunic")
	dln(b(-1.4, 6.6), b(-1.0, 2.0), "tunic2", 0.8)
	# the apron
	poly([b(-1.0, 6.4), b(3.0, 6.4), b(3.2, 1.0), b(-1.2, 1.0)], "apron")
	var lo := Vector2(maxf(bf.x, minf(ff.x, 13.0)) + 1.0, -2.6)
	poly([b(-1.6, 1.2), b(waist + 0.6, 1.2), lo, Vector2(hip.x - 1.6, -2.4)], "apron")
	ln(b(-waist, 1.2), b(waist, 1.2), "apron", 1.0)
	# the tape measure, round the neck and hanging down both sides
	ln(b(-1.6, 8.6), b(-1.0, 4.4), "tape", 0.8)
	ln(b(2.0, 8.6), b(2.4, 3.6), "tape", 0.8)
	for i in 3:
		ddot(b(2.4 - i * 0.1, 7.6 - i * 1.4), 0.3, dk("tape", 0.5))


func face() -> void:
	skull()
	poly([h(-3.4, 1.0), h(-3.4, -1.8), h(-1.2, -3.6), h(1.6, -3.6), h(3.2, -2.0), h(1.6, -2.2), h(-0.6, -1.4), h(-1.6, 1.0)], "hair")
	dln(h(-1.4, -3.2), h(1.4, -3.2), dk("hair", -0.3), 0.6)
	eye()
	# the spectacles
	dln(h(1.6, -0.2) + Vector2(-1.0, 0), h(3.0, -0.2), "steel", 0.5)
	ddot(h(2.0, -0.2), 1.0, Color(0.85, 0.92, 1.0, 0.5))
	dln(h(-0.6, -0.4), h(1.0, -0.2), "steel", 0.4)
	dln(h(1.4, 2.0), h(2.6, 2.0), dk("skin", 0.35), 0.5)


## The shears: two long blades on a rivet, a ring for each hand behind it.
func weapon() -> void:
	var o := clampf(float(p.get("open", 0.3)), 0.0, 1.0)
	var piv := hand + sw * 3.0
	for s: float in [1.0, -1.0]:
		var d := sw.rotated(deg_to_rad(s * o * 22.0))
		var n := Vector2(d.y, -d.x) * s
		poly([piv + n * 0.9, piv + d * 12.0 + n * 0.4, piv + d * 13.4, piv - n * 0.8], "blade" if s > 0.0 else dk("blade", 0.18))
		dln(piv - n * 0.4, piv + d * 13.0, "blade_hi", 0.5)
		var r := piv - sw.rotated(deg_to_rad(-s * o * 22.0)) * 3.4 - Vector2(sw.y, -sw.x) * s * 1.0
		ln(piv, r, "grip", 1.2)
		dot(r, 1.4, "grip")
		ddot(r, 0.6, dk("grip", -0.5))
	ddot(piv, 0.7, "gold")
	f._tip = f._tp(piv + sw * 13.4)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var s := 0.15 if rear else 0.0
	ln(from, to, dk("tunic", s), arm_w)
	dot(to, 1.4, dk("skin", s))
	if not rear:
		# the pincushion, strapped to the wrist
		var q := from.lerp(to, 0.8)
		dot(q, 1.5, "cushion")
		for i in 3:
			dln(q + Vector2(-1.0 + i, -1.0), q + Vector2(-1.4 + i * 1.2, -2.4), "steel", 0.4)
