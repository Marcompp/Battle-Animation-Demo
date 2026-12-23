extends "res://scripts/characters/character.gd"
## A knight: full plate, a visored bascinet with a blue plume, a blue surcoat with a gold
## chevron, a heater shield in the same colours on the rear arm and a plain longsword.
## Pose key "guard" (0 to 1) brings the shield round in front (CRITS "block" uses it, as for
## the hylian hero); "hilt" (true) holds the sword by the blade, crossguard first, for a
## murder stroke.


func _init() -> void:
	arm_w = 2.8
	leg_w = 2.8
	waist = 3.0
	chest = 3.8
	arm2_rest = 60


func poses() -> Dictionary:
	return {
		"idle": {"lean": 2, "crouch": 1, "stance": 5, "arm": 70, "sword": 70, "arm2": 50},
		"ready": {"lean": 8, "crouch": 3, "stance": 9, "arm": 20, "sword": -40, "arm2": 30},
		"run": {"arm": 110, "sword": -60, "arm2": 30, "guard": 0.6},
		"run2": {"arm": 104, "sword": -56, "arm2": 30, "guard": 0.6},
		"windup": {"arm": -118, "sword": -140, "arm2": 30},
		"slash": {"arm": 28, "sword": 40, "arm2": 120},
		"lowwind": {"arm": 112, "sword": 146, "arm2": 30},
		"slash_up": {"arm": -42, "sword": -62, "arm2": 120},
		"thrust_wind": {"arm": 168, "sword": 0, "arm2": 30},
		"thrust": {"arm": 4, "sword": 0, "arm2": 120},
		"charge": {"arm": 120, "sword": -50, "arm2": 30, "guard": 1.0},
		"crit_ready": {"lean": -2, "crouch": 0, "stance": 5, "arm": -40, "sword": -88, "arm2": 40},
		"crit_dash": {"arm": 140, "sword": -40, "guard": 1.0},
		"jump": {"arm": -100, "sword": -120, "arm2": 30},
		"dodge": {"arm": 90, "sword": 40, "guard": 1.0},
		"hurt": {"arm": 70, "sword": 30, "arm2": 130},
		"fallen": {"arm": 80, "sword": 10, "arm2": 150},
	}


## The heater shield: flat across the top, curving to a point; blue with a gold chevron.
func shield(at: Vector2, s: float) -> void:
	var u := Vector2(0, -1)
	var r := Vector2(1, 0)
	var pts := [at + u * 4.6 * s - r * 3.6 * s, at + u * 4.6 * s + r * 3.6 * s, at + r * 3.4 * s - u * 0.6 * s, at + r * 1.8 * s - u * 3.6 * s, at - u * 5.4 * s, at - r * 1.8 * s - u * 3.6 * s, at - r * 3.4 * s - u * 0.6 * s]
	poly(pts, "steel")
	var inner: Array = []
	for v: Vector2 in pts:
		inner.append(at + (v - at) * 0.8)
	poly(inner, "shield")
	dln(at - r * 2.6 * s - u * 0.4 * s, at + u * 2.4 * s, "gold", 1.4 * s)
	dln(at + u * 2.4 * s, at + r * 2.6 * s - u * 0.4 * s, "gold", 1.4 * s)
	dln(at + u * 3.8 * s - r * 2.6 * s, at + u * 3.8 * s + r * 2.2 * s, dk("shield", -0.3), 0.5)


func behind() -> void:
	# the plume streaming from the crown of the helm
	var s := sin(f.t * 3.0) * 0.5
	ribbon([h(-0.6, -4.2), h(-3.6 - hf * 0.4, -5.0 + s), h(-6.6 - hf * 0.8, -3.6 + s), h(-8.4 - hf * 1.1, -1.0)], "plume", 2.6, 1.0)
	if float(p.get("guard", 0.0)) < 0.5:
		shield(back + Vector2(-0.6, 0.8), 1.0)


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var s := 0.25 if rear else 0.0
	ln(hip, k, dk("steel", s), leg_w + 0.3)
	ln(k, ft + Vector2(0, -1), dk("steel", s), leg_w)
	dot(k, 1.7, dk("steel2", s))  # the knee cop
	ddot(k + Vector2(0.6, -0.4), 0.6, dk("steel", s - 0.3))
	shoe(k, ft, rear, "steel2")


func torso() -> void:
	trunk("steel")
	# the surcoat, to the knee, slit at the front
	var x1 := lerpf(hip.x, fk.x, 0.8) + 2.6
	var x0 := lerpf(hip.x, bk.x, 0.9) - 2.8 - hf * 0.5
	poly([b(-3.0, 7.6), b(-1.6, 8.6), b(2.2, 8.6), b(3.2, 7.2), b(3.0, 1.2), Vector2(x1, hip.y + 6.6), Vector2((x0 + x1) * 0.5 + 0.6, hip.y + 5.4), Vector2(x0, hip.y + 6.8), b(-3.0, 1.2)], "tunic")
	dln(b(0.4, 0.4), Vector2((x0 + x1) * 0.5 + 0.6, hip.y + 5.2), "tunic2", 0.9)
	dln(b(-2.4, 4.2), b(0.4, 6.6), "gold", 1.2)
	dln(b(0.4, 6.6), b(3.0, 4.2), "gold", 1.2)
	ln(b(-3.1, 1.0), b(3.0, 1.0), "belt", 1.3)
	ddot(b(1.8, 1.0), 0.8, "gold")
	# the pauldron's edge
	dln(b(-1.6, 8.8), b(2.6, 8.6), "steel2", 1.0)


func face() -> void:
	ln(b(0.2, 8.0), head, "steel2", 3.6)
	# a bascinet: rounded skull, the visor drawn out to a snout
	poly([h(-3.4, -2.0), h(-2.2, -4.0), h(0.6, -4.4), h(2.8, -3.2), h(3.6, -1.0), h(5.4, 0.6), h(3.4, 2.4), h(0.6, 3.8), h(-3.0, 3.6), h(-3.8, 0.8)], "steel")
	dln(h(-2.6, -3.4), h(1.0, -3.8), "steel_hi", 0.8)
	dln(h(0.4, -1.4), h(4.6, 0.2), "eye", 0.9)  # the sight
	dln(h(0.6, -2.6), h(0.6, 3.4), "steel2", 0.6)  # the visor's hinge
	for i in 3:
		ddot(h(2.8 + i * 0.6, 1.4 + i * 0.2), 0.3, "eye")


func weapon() -> void:
	var n := Vector2(sw.y, -sw.x)
	if p.get("hilt", false):
		# reversed: hands on the blade, the crossguard and pommel swung like a hammer
		blade(hand + sw * 0.4, -sw, 13.0, 2.2)
		ln(hand + sw * 1.0, hand + sw * 3.6, "grip", 1.4)
		ln(hand + sw * 1.0 - n * 3.2, hand + sw * 1.0 + n * 3.2, "gold", 1.5)
		dot(hand + sw * 4.2, 1.4, "gold")
		f._tip = f._tp(hand + sw * 4.2)
		return
	ln(hand - sw * 2.8, hand + sw * 1.0, "grip", 1.4)
	dot(hand - sw * 3.4, 1.2, "gold")
	ln(hand + sw * 1.4 - n * 3.0, hand + sw * 1.4 + n * 3.0, "gold", 1.4)
	f._tip = f._tp(blade(hand + sw * 1.8, sw, 15.0, 2.3))
	dln(hand + sw * 3.0, hand + sw * 12.0, "steel2", 0.6)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var s := 0.25 if rear else 0.0
	ln(from, to, dk("steel", s), arm_w)
	dot(from, 2.0, dk("steel2", s))  # pauldron
	dot(from.lerp(to, 0.5), 1.5, dk("steel2", s))  # elbow cop
	dot(to, 1.8, dk("steel2", s))  # gauntlet


func front() -> void:
	var g := float(p.get("guard", 0.0))
	if g >= 0.5:
		shield(b(4.8 + g, 5.0), 1.05)
