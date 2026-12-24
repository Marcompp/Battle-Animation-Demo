extends "res://scripts/characters/spirit.gd"
## A wraith, what is left of someone who died hating: a hooded shroud, near black and torn to
## ribbons, with nothing in the hood but two red eyes and a gleam of teeth. Long bare arms of
## bone end in talons. Bigger and more ragged than the other ghosts, who are pale.
##
## Pose key "swell" (0 to 1) makes it rear up to nearly twice its size.


func _init() -> void:
	super()
	K = 1.12
	arm_w = 1.6
	waist = 3.0
	chest = 4.0
	arm_len = 7.4
	arm2_rest = 100
	float_h = 5.0
	tail_len = 10.0


func poses() -> Dictionary:
	return {
		"idle": {"lean": 10, "crouch": 0, "stance": 3, "arm": 66, "sword": 60, "arm2": 96},
		"ready": {"lean": 18, "crouch": 1, "stance": 4, "arm": 24, "sword": 10, "arm2": 60},
		"windup": {"lean": -4, "arm": -116, "sword": -130, "arm2": 40},
		"slash": {"lean": 30, "arm": 36, "sword": 60, "arm2": 150, "ext": 1.0},
		"lowwind": {"lean": 22, "arm": 122, "sword": 140, "arm2": 30},
		"slash_up": {"lean": 0, "arm": -48, "sword": -60, "arm2": 130, "ext": 1.0},
		"thrust": {"lean": 28, "arm": 4, "sword": 0, "arm2": 20, "ext": 1.4},
		"crit_ready": {"lean": -8, "crouch": 0, "stance": 3, "arm": -40, "sword": -50, "arm2": -140},
		"run": {"lean": 34, "arm": 30, "sword": 20, "arm2": 150, "hair": 6},
		"run2": {"lean": 33, "arm": 36, "sword": 26, "arm2": 144, "hair": 7},
		"charge": {"lean": 40, "arm": 0, "sword": 0, "arm2": 14, "hair": 7},
		"jump": {"lean": 6, "arm": -70, "sword": -70, "arm2": -110, "hair": 3},
		"dodge": {"lean": -18, "arm": 60, "sword": 60, "arm2": 150, "hair": 4},
		"hurt": {"lean": -18, "arm": 84, "sword": 90, "arm2": 150},
		"fallen": {"arm": 90, "sword": 120, "arm2": 160},
	}


func draw(pose: Dictionary, c0: Color, flat: bool) -> void:
	K = 1.12 * (1.0 + 0.75 * clampf(float(pose.get("swell", 0.0)), 0.0, 1.0))
	super(pose, c0, flat)


func behind() -> void:
	# the shroud's back, streaming off in long torn strips
	for i in 5:
		var r := b(-chest + 0.6 + i * 0.5, 7.2 - i * 2.0)
		var s := sin(f.t * 3.4 + i * 1.3)
		var run := 6.4 + (i % 2) * 2.6
		ribbon([r, r + Vector2(-run * 0.45 - hf * 0.4, 1.2 + i * 0.7 + s * 0.5), r + Vector2(-run - hf * 1.1, 3.4 + i * 1.0 + s * 1.4)], "robe2" if i % 2 == 0 else "rag", 2.6, 0.7)


func torso() -> void:
	tail("robe2", waist + 0.8)
	trunk("robe")
	# a mantle over the shoulders and rags down the front, each to its own length
	poly([b(-chest - 1.0, 6.0), b(-chest, 9.0), b(chest - 0.6, 9.0), b(chest + 0.8, 6.0), b(1.6, 7.0), b(0.2, 4.8), b(-1.6, 6.8)], "rag")
	for i in 4:
		var x := lerpf(-waist, waist, i / 3.0)
		var lo := -4.4 - ((i * 7) % 3) * 1.8 + sin(f.t * 3.0 + i) * 0.5
		poly([b(x - 1.2, 1.2), b(x + 1.2, 1.2), b(x + 0.3 - hf * 0.2, lo)], "robe" if i % 2 == 0 else "rag")
	# ribs showing where the cloth has gone
	for i in 3:
		dln(b(0.6, 5.0 - i * 1.3), b(2.8 - i * 0.2, 4.6 - i * 1.3), "bone2", 0.6)


func face() -> void:
	# the hood, drawn out to a point behind, and the dark inside it
	poly([h(-0.6, 4.4), h(-4.0, 3.4), h(-7.4 - hf * 0.6, -1.4 + sin(f.t * 2.6) * 0.5), h(-3.2, -3.8), h(0.8, -4.8), h(3.8, -3.2), h(4.6, -0.6), h(3.6, 2.6), h(1.8, 4.4)], "robe")
	dpoly([h(0.4, -2.6), h(3.2, -2.4), h(3.8, -0.4), h(3.0, 2.6), h(1.2, 3.4), h(-0.2, 1.4)], "hollow")
	dln(h(-3.0, -3.0), h(0.8, -4.0), "rag", 0.7)
	# burning eyes, narrowed, and teeth
	dln(h(0.7, -0.9), h(1.7, -0.3), "eye", 1.0)
	dln(h(2.5, -0.3), h(3.4, -0.9), "eye", 1.0)
	var j := float(p.get("jaw", 0.0))
	for i in 3:
		dln(h(1.0 + i * 0.8, 1.7), h(1.0 + i * 0.8, 2.4 + j * 0.8), "bone", 0.5)
	f._eye = tp(h(2.6, -0.5))


## No weapon but the talons.
func weapon() -> void:
	f._tip = tp(hand + sw * 3.0)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var q: Variant = "bone2" if rear else "bone"
	var el := from.lerp(to, 0.5) + Vector2(-0.4, 0.8)
	ln(el, to, q, arm_w - 0.4)
	# a torn sleeve to the elbow, its strips trailing
	var d := (to - from).normalized()
	var n := d.orthogonal()
	var k: Variant = "robe2" if rear else "robe"
	ln(from, el, k, 2.8)
	poly([el + n * 1.6, el - n * 1.6, el + Vector2(-2.2 - hf * 0.4, 4.4 + sin(f.t * 4.0) * 0.5), el + Vector2(-0.6, 2.2)], k)
	dot(to, 1.2, q)
	for i in 4:
		var a := d.rotated(deg_to_rad(-36.0 + i * 24.0))
		ln(to, to + a * 2.0, q, 0.7)
		ln(to + a * 2.0, to + a * 2.0 + a.rotated(0.35) * 1.8, q, 0.5)
