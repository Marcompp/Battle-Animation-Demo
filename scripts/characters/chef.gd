extends "res://scripts/characters/character.gd"
## A chef: a tall pleated toque, a white double-breasted jacket, a red neckerchief, a long
## apron over checked trousers, a butcher's cleaver like the pigman's in one hand and a black
## iron frying pan in the other. "pan" (degrees) aims the pan's arm where "arm2" would; with
## "flame" (0 to 1) the pan is alight.


func _init() -> void:
	arm_w = 2.6
	leg_w = 2.8
	waist = 3.4
	chest = 3.6
	arm2_rest = 110


func poses() -> Dictionary:
	return {
		"idle": {"lean": 2, "crouch": 1, "stance": 5, "arm": 50, "sword": -40, "arm2": 30},
		"ready": {"lean": 10, "crouch": 3, "stance": 8, "arm": 20, "sword": -50, "arm2": 10},
		"run": {"arm": 100, "sword": -60, "arm2": 150},
		"run2": {"arm": 96, "sword": -56, "arm2": 160},
		"windup": {"arm": -120, "sword": -150, "arm2": 30},
		"slash": {"arm": 40, "sword": 70, "arm2": 140},
		"lowwind": {"arm2": 30},
		"slash_up": {"arm2": 140},
		"thrust_wind": {"arm2": 20},
		"thrust": {"arm2": 150},
		"crit_ready": {"lean": 0, "crouch": 1, "stance": 6, "arm": -50, "sword": -90, "arm2": -50},
		"jump": {"arm": -70, "sword": -100, "arm2": -30},
		"dodge": {"arm": 60, "sword": -40, "arm2": 160},
		"hurt": {"arm": 70, "sword": 20, "arm2": 150},
		"fallen": {"arm": 80, "sword": 30, "arm2": 160},
	}


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var s := 0.2 if rear else 0.0
	ln(hip, k, dk("pants", s), leg_w + 0.2)
	ln(k, ft + Vector2(0, -1), dk("pants", s), leg_w)
	# the check
	for i in 3:
		ddot(hip.lerp(k, 0.3 + i * 0.3), 0.6, dk("pants2", s))
		ddot(k.lerp(ft, 0.2 + i * 0.25), 0.6, dk("pants2", s))
	shoe(k, ft, rear, "boots")


func torso() -> void:
	trunk("tunic")
	# double-breasted: two rows of buttons
	for i in 3:
		ddot(b(0.4, 6.8 - i * 1.8), 0.5, "tunic2")
		ddot(b(2.4, 6.8 - i * 1.8), 0.5, "tunic2")
	dln(b(1.4, 8.4), b(1.4, 1.4), dk("tunic", 0.12), 0.6)
	# the apron, long, over the front leg
	var fl := hf * 0.3
	poly([b(-waist + 1.0, 1.8), b(waist + 0.4, 1.8), hip + Vector2(waist + 1.2, 5.0), hip + Vector2(-waist + 0.6 - fl, 5.2)], "apron")
	dln(hip + Vector2(-waist + 0.8 - fl, 5.0), hip + Vector2(waist + 1.0, 4.8), dk("apron", 0.15), 0.6)
	ln(b(-waist, 1.8), b(waist, 1.8), "apron", 1.2)
	ribbon([b(-waist, 1.8), b(-waist - 2.4 - hf * 0.4, 0.6), b(-waist - 3.2 - hf * 0.8, -1.4)], "apron", 0.9, 0.7)
	# the neckerchief
	poly([b(-1.8, 8.8), b(2.6, 8.8), b(1.6, 6.8), b(0.4, 6.0)], "band")


func face() -> void:
	skull()
	# a fine moustache, its ends turned up
	dln(h(1.0, 1.6), h(3.2, 1.4), "hair", 0.9)
	dln(h(3.2, 1.4), h(3.8, 0.6), "hair", 0.6)
	poly([h(-3.2, 1.2), h(-3.4, -1.4), h(-1.6, -1.8), h(-1.2, 1.2)], "hair")
	eye()
	# the toque: a band, and a tall puffed crown over it
	poly([h(-3.4, -1.4), h(3.2, -1.6), h(3.0, -3.4), h(-3.2, -3.2)], "hat")
	poly([h(-3.6, -3.0), h(-4.6, -6.4), h(-3.8, -9.4), h(-1.0, -10.6), h(2.0, -10.4), h(4.2, -8.6), h(4.4, -5.6), h(3.2, -3.2)], "hat")
	for x: float in [-2.2, 0.2, 2.4]:
		dln(h(x, -3.6), h(x * 1.1, -9.4), dk("hat", 0.12), 0.6)


## The cleaver, as the pigman's: a broad square blade on a short handle.
func weapon() -> void:
	var n := Vector2(sw.y, -sw.x)
	ln(hand - sw * 1.6, hand + sw * 2.4, "grip", 1.3)
	var b0 := hand + sw * 2.2
	poly([b0 + n * 0.6, b0 + sw * 6.6 + n * 0.8, b0 + sw * 6.8 - n * 3.6, b0 - n * 3.4], "blade")
	dln(b0 + sw * 0.2 - n * 3.2, b0 + sw * 6.6 - n * 3.4, "blade_hi", 0.6)
	ddot(b0 + sw * 5.6, 0.5, dk("blade", 0.4))
	f._tip = f._tp(b0 + sw * 6.8 - n * 3.6)


## The frying pan in the rear hand, held out along the arm.
func pan() -> void:
	var d := (back - (sh - fwd * 0.5)).normalized()
	ln(back - d * 0.6, back + d * 4.6, "iron", 1.3)
	var m := back + d * 8.0
	dot(m, 3.6, "iron")
	ddot(m, 2.7, dk("iron", -0.25))
	ddot(m + d.orthogonal() * 1.2 - d * 0.8, 0.8, dk("iron", -0.5))
	var fl := float(p.get("flame", 0.0))
	if fl > 0.0 and not mono:
		var s := sin(f.t * 20.0)
		poly([m - d.orthogonal() * 3.0, m + Vector2(s, -6.0 * fl), m + Vector2(-1.2, -9.0 * fl), m + Vector2(1.6 - s, -4.0 * fl), m + d.orthogonal() * 3.0], Color(1.0, 0.55, 0.15))
		poly([m - d.orthogonal() * 1.6, m + Vector2(s * 0.5, -4.0 * fl), m + d.orthogonal() * 1.6], Color(1.0, 0.92, 0.5))


func front() -> void:
	pan()


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var s := 0.15 if rear else 0.0
	ln(from, to, dk("tunic", s + 0.05), arm_w)
	dln(from.lerp(to, 0.7), from.lerp(to, 0.78), dk("tunic", s + 0.25), arm_w)  # rolled sleeve
	dot(to, 1.5, dk("skin", s))
