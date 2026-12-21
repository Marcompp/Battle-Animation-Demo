extends "res://scripts/characters/character.gd"
## A magitek drone: a round iron hull on two humming rotors, one red lens for an eye,
## and a beam turret slung underneath. No body, so draw() is its own. Pose keys: "lean"
## tilts it, "sword" aims the turret, "alt" is how high it floats (15 by default),
## "spin" (0 to 1) turns it into a blur for a ram, "charge" (0 to 1) heats the turret.


func _init() -> void:
	arm_len = 6.0


func poses() -> Dictionary:
	return {
		"idle": {"lean": 0, "sword": 30},
		"ready": {"lean": 6, "sword": 10},
		"aim": {"lean": 4, "sword": 0},
		"crit_ready": {"lean": -6, "sword": -20, "alt": 20},
		"run": {"lean": 22, "sword": 10, "alt": 13},
		"run2": {"lean": 20, "sword": 10, "alt": 14},
		"charge": {"lean": 30, "sword": 0, "alt": 12},
		"crit_dash": {"lean": 30, "sword": 0, "alt": 12},
		"jump": {"lean": -6, "sword": 20, "alt": 24},
		"dodge": {"lean": -24, "sword": 40, "alt": 18},
		"hurt": {"lean": -24, "sword": 60, "alt": 12},
		"fallen": {"lean": -60, "sword": 90, "alt": 3.6},
		"slash": {"lean": 24, "sword": 20},
		"thrust": {"lean": 20, "sword": 0},
	}


func draw(pose: Dictionary, c0: Color, flat: bool) -> void:
	p = animate(pose)
	col = c0
	mono = flat
	var alt := float(p.get("alt", 15.0))
	var bob := sin(f.t * 3.0) * 1.2 if alt > 6.0 else 0.0
	var tilt := deg_to_rad(float(p["lean"])) * 0.6
	var c0p := Vector2(0, -alt - bob)
	var r := func(v: Vector2) -> Vector2: return c0p + v.rotated(tilt)
	sw = Vector2.from_angle(deg_to_rad(float(p["sword"])) + tilt)
	var spin := float(p.get("spin", 0.0))
	# the rotors: struts up and a blur of blades over each
	for s in [-1.0, 1.0]:
		var hub: Vector2 = r.call(Vector2(s * 5.4, -4.4))
		ln(r.call(Vector2(s * 2.6, -3.0)), hub, "iron", 1.0)
		var w := 3.4 + sin(f.t * 60.0 + s) * 0.6
		ln(hub - Vector2(w, 0).rotated(tilt), hub + Vector2(w, 0).rotated(tilt), Color(0.8, 0.85, 0.9, 0.55) if not mono else col, 0.7)
		dot(hub, 0.7, "iron")
	# the turret under the hull
	var base_pt: Vector2 = r.call(Vector2(0.6, 3.8))
	var mz := base_pt + sw * 6.4
	ln(base_pt, mz, "iron", 1.6)
	dln(base_pt + sw * 1.0, mz, dk("iron", -0.35), 0.5)
	var heat := float(p.get("charge", 0.0))
	dot(mz, 0.9 + heat * 0.8, "glow" if heat > 0.0 else "iron")
	f._tip = f._tp(mz)
	# the hull
	dot(c0p, 5.2, "tunic")
	dpoly([r.call(Vector2(-5.0, 1.0)), r.call(Vector2(5.0, 1.0)), r.call(Vector2(3.6, 4.2)), r.call(Vector2(-3.6, 4.2))], "tunic2")
	ln(r.call(Vector2(-5.0, 0.6)), r.call(Vector2(5.0, 0.6)), "band", 0.9)
	for i in 3:
		ddot(r.call(Vector2(-3.0 + i * 1.6, -2.6)), 0.4, dk("tunic", 0.3))
	# the lens
	var lens: Vector2 = r.call(Vector2(3.0, -0.6))
	dot(lens, 1.8, "iron")
	dot(lens, 1.2, "glow")
	ddot(lens + Vector2(0.4, -0.4), 0.4, Color(1, 0.9, 0.85))
	f._eye = f._tp(lens)
	if spin > 0.0 and not mono:
		for i in 3:
			var a: float = f.t * 30.0 + i * TAU / 3.0
			ln(c0p + Vector2.from_angle(a) * 2.0, c0p + Vector2.from_angle(a + 0.8) * 6.6, Color(1, 1, 1, 0.5 * spin), 0.8)
	hand = base_pt
	head = c0p
	hip = c0p
