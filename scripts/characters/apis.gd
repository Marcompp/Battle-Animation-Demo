extends "res://scripts/characters/character.gd"
## An apis: a bee girl, short, with black skin, huge glossy bug eyes, two antennae and
## cream-coloured hair; a yellow and black striped shell over her body, two pairs of glassy
## wings that never stop buzzing, and a striped abdomen behind her with the stinger she
## fights with. She hovers a little off the ground. "sting" (0 to 1) swings the abdomen
## forward under her, the stinger pointing at the foe.


func _init() -> void:
	arm_w = 1.8
	leg_w = 1.8
	waist = 2.0
	chest = 2.6
	arm_len = 5.6
	arm2_rest = 110


func poses() -> Dictionary:
	return {
		"idle": {"lean": 2, "crouch": 0, "stance": 3, "arm": 60, "arm2": 110},
		"ready": {"lean": 8, "crouch": 1, "stance": 4, "arm": 30, "arm2": 70, "sting": 0.15},
		"run": {"lean": 30, "crouch": 0, "stance": 3, "arm": 130, "arm2": 150, "hair": 5},
		"run2": {"lean": 28, "crouch": 0, "stance": 2, "arm": 125, "arm2": 145, "hair": 6},
		"windup": {"lean": -14, "crouch": 0, "stance": 4, "arm": -60, "arm2": 160, "sting": -0.2},
		"slash": {"lean": 22, "crouch": 2, "stance": 5, "arm": 120, "arm2": 150, "sting": 1.0},
		"lowwind": {"lean": 18, "crouch": 3, "stance": 4, "arm": 110, "arm2": 150, "sting": 0.0},
		"slash_up": {"lean": -6, "crouch": 0, "stance": 4, "arm": -40, "arm2": 140, "sting": 1.0, "kang": -20},
		"thrust": {"lean": 24, "crouch": 2, "stance": 4, "arm": 130, "arm2": 150, "sting": 1.0},
		"crit_ready": {"lean": -4, "crouch": 0, "stance": 3, "arm": -50, "arm2": 160, "sting": 0.3},
		"jump": {"lean": -6, "arm": -40, "arm2": 150},
		"dodge": {"lean": -24, "arm": 50, "arm2": 160},
		"hurt": {"lean": -22, "arm": 80, "arm2": 160},
		"fallen": {"lean": -36, "arm": 100, "arm2": 170},
	}


## Draws her hovering a few units up, bobbing (but down on the ground once fallen).
func draw(pose: Dictionary, cc: Color, flat: bool) -> void:
	var down := float(pose.get("crouch", 0.0)) >= 7.0
	if not down:
		f._base.y -= 4.0 + sin(f.t * 5.0) * 0.8
	super(pose, cc, flat)


func behind() -> void:
	# two pairs of glassy wings off the shoulder blades, a blur of beats
	var bz := sin(f.t * 60.0)
	var r := b(-1.0, 7.4)
	for k in 2:
		var a := deg_to_rad(-140.0 + k * 40.0 + bz * 10.0)
		var d := Vector2.from_angle(a).rotated(atan2(fwd.y, fwd.x))
		var n := Vector2(-d.y, d.x)
		var ln_ := 11.0 - k * 3.0
		dpoly([r, r + d * ln_ * 0.45 + n * 3.0, r + d * ln_, r + d * ln_ * 0.55 - n * 1.8], "wingglass")
		dln(r, r + d * ln_ * 0.95, "vein", 0.5)
		dln(r + d * ln_ * 0.45 + n * 3.0, r + d * ln_, "vein", 0.4)
	# the back of the hair
	poly([h(-0.6, -3.4), h(-3.6, -2.4), h(-4.2 - hf * 0.3, 2.4), h(-2.0, 3.6), h(-1.0, 1.0)], "hair")
	if float(p.get("sting", 0.0)) < 0.5:
		abdomen()


## The striped abdomen from the back of the waist, and its stinger. "sting" swings it
## from hanging down and back to curled forward under her, aimed along "kang".
func abdomen() -> void:
	var s := clampf(float(p.get("sting", 0.0)), -0.3, 1.0)
	var ang := lerpf(158.0, float(p.get("kang", 30.0)), maxf(0.0, s)) - minf(0.0, s) * 40.0
	var d := Vector2.from_angle(deg_to_rad(ang))
	var n := Vector2(-d.y, d.x)
	var r0 := b(-waist * 0.8 + s * 2.0, 1.4 - s * 1.6)
	var L := 8.4
	var pts: Array = []
	for i in 9:
		var t := i / 8.0
		var w := sin(minf(1.0, t * 1.15) * PI) * 3.0 + 0.5
		pts.append(r0 + d * L * t + n * w)
	for i in 9:
		var t := 1.0 - i / 8.0
		var w := sin(minf(1.0, t * 1.15) * PI) * 3.0 + 0.5
		pts.append(r0 + d * L * t - n * w)
	poly(pts, "tunic")
	for i in 3:
		var t := 0.3 + i * 0.22
		var w := sin(minf(1.0, t * 1.15) * PI) * 3.0 + 0.3
		ln(r0 + d * L * t + n * w, r0 + d * L * t - n * w, "stripe", 1.1)
	var tip := r0 + d * (L + 3.4)
	poly([r0 + d * (L - 0.6) + n * 0.8, tip, r0 + d * (L - 0.6) - n * 0.8], "stinger")
	f._tip = f._tp(tip)


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	# slim black legs, the feet pointed down as she hovers
	var q: Variant = dk("skin", -0.1) if rear else "skin"
	ln(hip, k, "tunic2" if not rear else dk("tunic2", 0.2), leg_w + 0.6)
	ln(k, ft + Vector2(0, -0.6), q, leg_w - 0.4)
	ln(ft + Vector2(0, -0.8), ft + Vector2(1.6, 0.2), q, 0.9)


func torso() -> void:
	# the striped shell, a fuzzy collar
	trunk("tunic")
	for y in [2.0, 4.6]:
		ln(b(-waist - 0.2, y), b(waist + 0.2, y + 0.2), "stripe", 1.2)
	poly([b(-chest, 7.0), b(chest, 7.0), b(chest - 0.4, 8.8), b(-chest + 0.4, 8.8)], "fuzz")
	poly([b(-waist, 0.6), b(waist, 0.6), b(waist + 0.4, -1.6), b(-waist - 0.4, -1.6)], "tunic2")


func face() -> void:
	skull()
	# the great bug eye, shining
	poly([h(0.0, -2.2), h(2.6, -2.4), h(3.6, -0.4), h(2.8, 1.6), h(0.6, 1.2), h(-0.4, -0.6)], "bugeye")
	ddot(h(1.4, -1.3), 0.7, "eyehi")
	ddot(h(2.6, -0.6), 0.4, "eyehi")
	dln(h(0.6, 0.4), h(2.6, 0.8), dk("bugeye", 0.3), 0.4)
	dln(h(2.4, 2.4), h(3.1, 2.3), "lip", 0.6)
	# cream hair, a fringe swept back
	poly([h(-3.4, 2.2), h(-3.8, -1.4), h(-2.4, -3.8), h(0.4, -4.0), h(2.0, -3.4), h(0.2, -2.6), h(-1.0, -1.4), h(-1.6, 2.6)], "hair")
	dln(h(-2.6, -2.8), h(-3.0, 1.2), "hair2", 0.5)
	# the antennae, bobbing
	var s := sin(f.t * 4.0) * 0.5
	for k in 2:
		var a := h(0.8 + k * 0.8, -3.4)
		var m := a + Vector2(0.8 + k * 0.6, -2.4)
		var e := m + Vector2(1.8 - hf * 0.3, -0.6 + s)
		dln(a, m, "stripe", 0.5)
		dln(m, e, "stripe", 0.5)
		dot(e, 0.7, "stripe")


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var q: Variant = dk("skin", -0.1) if rear else "skin"
	ln(from, from.lerp(to, 0.45), dk("tunic", 0.2) if rear else "tunic", arm_w + 0.3)
	ln(from.lerp(to, 0.4), to, q, arm_w)
	dot(to, 1.2, q)


func front() -> void:
	if float(p.get("sting", 0.0)) >= 0.5:
		abdomen()
