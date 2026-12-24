extends "res://scripts/characters/spirit.gd"
## A specter: hardly a body at all. A great long hollow face, stretched by a wail, hangs in a
## collar of lilac mist that thins to a tail, and two big hands float free in front of it with
## no arms to hold them. Pose keys: "wail" (0 to 1) drags the mouth open; "flare" is the light
## in the eyes (1 by default), which gutters out when it absconds with the ghost mage's trick;
## "reach_to" (a figure point) sends the front hand there, "reach2" the rear one; "grab"
## closes the fingers; "loom" (0 to 1) swells the face.


func _init() -> void:
	super()
	arm_len = 9.0
	arm2_rest = 80
	float_h = 6.0
	tail_len = 11.0
	waist = 2.6
	chest = 3.4


func poses() -> Dictionary:
	return {
		"idle": {"lean": 4, "crouch": 0, "stance": 3, "arm": 44, "sword": 30, "arm2": 110},
		"ready": {"lean": 12, "crouch": 1, "stance": 4, "arm": 14, "sword": -10, "arm2": 60},
		"windup": {"lean": -8, "arm": -110, "sword": -100, "arm2": 40},
		"slash": {"lean": 26, "arm": 30, "sword": 50, "arm2": 110, "ext": 4.0, "wail": 0.6},
		"lowwind": {"lean": 16, "arm": 116, "sword": 120, "arm2": 20},
		"slash_up": {"lean": -2, "arm": -34, "sword": -50, "arm2": 100, "ext": 4.0, "wail": 0.6},
		"thrust": {"lean": 18, "arm": 2, "sword": 0, "arm2": 60, "ext": 5.0},
		"cast_up": {"lean": -6, "crouch": 0, "stance": 4, "arm": -40, "sword": -60, "arm2": -140, "wail": 0.8},
		"crit_ready": {"lean": -6, "crouch": 0, "stance": 3, "arm": -50, "sword": -70, "arm2": -130, "wail": 0.8},
		"run": {"lean": 30, "arm": 20, "sword": 10, "arm2": 50, "hair": 5},
		"run2": {"lean": 29, "arm": 26, "sword": 14, "arm2": 44, "hair": 6},
		"jump": {"arm": -60, "sword": -60, "arm2": -120},
		"dodge": {"lean": -20, "arm": 40, "sword": 40, "arm2": 140, "hair": 4},
		"hurt": {"lean": -20, "arm": 80, "sword": 90, "arm2": 150, "wail": 1.0},
		"fallen": {"arm": 80, "sword": 100, "arm2": 150},
	}


func _skeleton() -> void:
	super()
	head += up * 1.6
	if p.has("reach_to"):
		hand = Vector2(p["reach_to"]) + Vector2(0, float_h)
	if p.has("reach2"):
		back = Vector2(p["reach2"]) + Vector2(0, float_h)


func behind() -> void:
	# mist for hair, drawn up and back off the crown
	var z := 1.0 + 0.9 * float(p.get("loom", 0.0))
	for i in 3:
		var s := sin(f.t * 2.6 + i * 1.1)
		var r := h(-1.6 - i * 0.9, -4.6 + i * 2.6)
		r = head + (r - head) * z
		ribbon([r, r + Vector2(-2.6 - hf * 0.5, -1.4 - i * 0.2 + s * 0.6), r + Vector2(-4.8 - hf * 0.9, -3.4 + i * 0.3 + s * 1.0), r + Vector2(-5.6 - hf * 1.2, -6.2 + i * 0.8 + s * 1.4)], "mist" if i != 1 else "mist2", 4.0 * z, 0.7)


func torso() -> void:
	tail("mist2", chest)
	# a collar of mist, scalloped, where shoulders would be
	poly([b(-chest - 1.6 - hf * 0.3, 4.6), b(-chest, 8.6), b(0.0, 9.6), b(chest, 8.4), b(chest + 1.2, 5.0), b(2.0, 5.8), b(0.8, 1.0), b(-1.0, 4.6), b(-2.0, 1.4)], "mist")
	poly([b(-chest, 6.6), b(chest, 6.6), b(waist + 0.2, 0.6), b(-waist - 0.2, 0.6)], "mist2")
	for i in 3:
		dln(b(-1.8 + i * 1.8, 5.4), b(-1.4 + i * 1.3 - hf * 0.2, -1.6 - (i % 2) * 1.4), "mist", 0.7)


func face() -> void:
	var w := clampf(float(p.get("wail", 0.15)), 0.0, 1.0)
	var z := 1.0 + 0.9 * clampf(float(p.get("loom", 0.0)), 0.0, 1.0)
	var H := func(x: float, y: float) -> Vector2: return head + Vector2(x, y).rotated(nod) * z
	# a long face: a high brow, hollow cheeks, a chin dragged down by the wail
	poly([H.call(-3.6, -4.4), H.call(-1.4, -6.8), H.call(1.8, -6.8), H.call(4.4, -4.6), H.call(5.0, -1.4), H.call(4.0, 1.4),
		H.call(4.0, 4.0 + w * 2.6), H.call(1.8, 5.6 + w * 3.4), H.call(-0.6, 4.6 + w * 2.6), H.call(-2.2, 1.6), H.call(-4.2, -1.0)], "skin")
	if mono:
		f._eye = tp(H.call(2.6, -1.6))
		return
	dpoly([H.call(-2.4, 0.8), H.call(-0.8, 1.2), H.call(-0.6, 4.0 + w * 2.0)], "shade")
	# the eyes: great drooping holes with a light far down in each
	for x: float in [-0.4, 3.2]:
		dpoly([H.call(x - 1.4, -2.6), H.call(x + 0.2, -3.6), H.call(x + 1.3, -2.4), H.call(x + 1.0, 0.0), H.call(x - 0.4, 0.9), H.call(x - 1.4, -0.6)], "hollow")
		var fl := clampf(float(p.get("flare", 1.0)), 0.0, 1.0)
		if fl > 0.05:
			ddot(H.call(x + 0.1, -1.4), 0.75 * fl * z, "eye")
	# the mouth
	dpoly([H.call(0.6, 2.4), H.call(1.8, 1.8), H.call(3.0, 2.4), H.call(3.0, 3.6 + w * 2.2), H.call(1.8, 4.4 + w * 3.0), H.call(0.6, 3.6 + w * 2.2)], "hollow")
	dln(H.call(-1.0, -4.8), H.call(0.4, -4.4), "shade", 0.6)
	dln(H.call(2.4, -4.4), H.call(3.8, -4.8), "shade", 0.6)
	f._eye = tp(H.call(2.6, -1.4))


func weapon() -> void:
	f._tip = tp(hand + sw * 3.0)


## A hand with no arm: a broad palm, long fingers, and a wisp of mist where the wrist ends.
func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var d := (to - from).normalized()
	if not rear:
		d = d.slerp(sw, 0.6).normalized() if d.dot(sw) > -0.9 else sw
	var n := d.orthogonal()
	var q: Variant = dk("skin", 0.16) if rear else "skin"
	var s := sin(f.t * 5.0 + (2.0 if rear else 0.0)) * 0.6
	ribbon([to - d * 0.6, to - d * 2.6 + n * s * 0.6, to - d * 5.4 + n * s * 1.6], "mist2" if rear else "mist", 2.6, 0.6)
	dot(to, 1.9, q)
	var g: bool = p.get("grab", false)
	for i in 4:
		var a := d.rotated(deg_to_rad(-42.0 + i * 26.0))
		var k := to + a * 2.8
		ln(to + a * 1.0, k, q, 1.0)
		ln(k, k + (a.rotated(1.3 if g else 0.3) * 1.9), q, 0.7)
	if not rear and not mono:
		dln(to - d * 0.8 - n * 0.6, to + d * 0.6 - n * 0.4, "shade", 0.5)
