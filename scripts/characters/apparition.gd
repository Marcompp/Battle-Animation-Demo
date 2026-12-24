extends "res://scripts/characters/spirit.gd"
## The apparition: a woman long dead, in a grave-white shroud that trails away into mist below
## the waist, a long veil over her head and down her back, black hair spilling out from under
## it. Under the veil there is only dark and two cold points of light. Thin bare arms, and
## long tattered sleeves that drift behind them. She fights with her touch, which is cold.
##
## Pose key "unveil" (0 to 1) throws the veil back off a white, hollow face with a mouth
## open in a silent scream.


func _init() -> void:
	super()
	arm_w = 1.8
	leg_w = 2.2
	waist = 2.2
	chest = 2.8
	arm_len = 6.6
	arm2_rest = 112
	float_h = 6.0
	tail_len = 11.0


func poses() -> Dictionary:
	return {
		"idle": {"lean": 3, "crouch": 0, "stance": 3, "arm": 82, "sword": 82, "arm2": 104},
		"ready": {"lean": 10, "crouch": 1, "stance": 4, "arm": 16, "sword": 10, "arm2": 30, "ext": 0.8},
		"windup": {"lean": -6, "arm": -110, "sword": -120, "arm2": -150},
		"slash": {"lean": 26, "arm": 34, "sword": 50, "arm2": 60, "ext": 1.2},
		"lowwind": {"lean": 16, "arm": 120, "sword": 130, "arm2": 150},
		"slash_up": {"lean": -6, "arm": -50, "sword": -60, "arm2": -20, "ext": 1.0},
		"thrust": {"lean": 24, "arm": 4, "sword": 0, "arm2": 10, "ext": 1.6},
		"crit_ready": {"lean": -4, "crouch": 0, "stance": 3, "arm": -80, "sword": -90, "arm2": -100},
		"run": {"lean": 24, "arm": 150, "sword": 160, "arm2": 160, "hair": 6},
		"run2": {"lean": 23, "arm": 146, "sword": 156, "arm2": 156, "hair": 7},
		"crit_dash": {"lean": 30, "arm": 10, "sword": 10, "arm2": 20, "ext": 1.2, "hair": 8},
		"charge": {"lean": 30, "arm": 6, "sword": 6, "arm2": 16, "ext": 1.2},
		"dodge": {"lean": -18, "arm": 120, "sword": 120, "arm2": 150, "hair": 5},
		"hurt": {"lean": -18, "arm": 100, "sword": 100, "arm2": 150},
		"fallen": {"arm": 100, "sword": 150, "arm2": 160},
	}


func behind() -> void:
	var s := sin(f.t * 2.0) * 0.7
	var un := clampf(float(p.get("unveil", 0.0)), 0.0, 1.0)
	# long black hair, drifting as if under water
	for i in 4:
		var r := h(-1.8 - i * 0.4, -1.0 + i * 1.2)
		ribbon([r, r + Vector2(-2.0 - hf * 0.4, 3.0 + s * 0.6), r + Vector2(-3.2 - hf * 0.8, 6.2 + s * (0.8 + i * 0.2)),
			r + Vector2(-4.6 - hf * 1.1, 9.0 + i * 0.6 + s)], "hair", 1.6, 0.6)
	# the veil, down her back; thrown back, it billows behind her head
	var v0 := h(-2.4, -2.8)
	var fly := Vector2(-3.0 - hf * 0.5 - un * 4.0, -un * 3.0)
	poly([h(-1.0, -3.6), v0 + fly * 0.4 + Vector2(-1.0, 0.0), b(-chest - 2.0 - hf * 0.6, 1.0) + fly * 0.6 + Vector2(0, s),
		b(-chest - 3.6 - hf * 0.9, -3.0) + fly + Vector2(0, s * 1.4), b(-chest + 0.4, 2.0), b(-chest + 0.6, 7.0)], "veil")
	dln(v0 + Vector2(-0.6, 1.0), b(-chest - 2.4 - hf * 0.7, -1.4) + fly * 0.8, dk("veil", 0.12), 0.5)
	# the trailing sleeve of the rear arm
	sleeve(sh - fwd * (chest - 1.6), back, true)


func torso() -> void:
	tail("wisp", waist + 0.6)
	trunk("shroud")
	# the shroud's folds, and a hem of rags at the waist where she thins to mist
	dln(b(0.6, 8.0), b(1.0, 0.4), dk("shroud", 0.14), 0.5)
	dln(b(-1.4, 7.6), b(-1.6, 0.4), dk("shroud", 0.14), 0.5)
	for i in 4:
		var x := lerpf(-waist - 0.4, waist + 0.4, i / 3.0)
		poly([b(x - 1.0, 0.6), b(x + 1.0, 0.6), b(x - 0.2 - hf * 0.2, -2.6 - (i % 2) * 1.4 + sin(f.t * 3.0 + i) * 0.4)], "shroud")
	dpoly([b(-1.0, 8.8), b(1.6, 8.8), b(0.4, 7.2)], dk("shroud", 0.2))  # the neckline


func face() -> void:
	var un := clampf(float(p.get("unveil", 0.0)), 0.0, 1.0)
	ln(b(0.2, 8.0), head, "skin", 2.0)
	dot(h(0, 0), 3.0, "skin")
	if un > 0.5:
		# the face beneath: white, hollow-eyed, the mouth open wide
		dot(h(2.0, -0.6), 0.9, "hollow")
		dot(h(-0.2, -0.6), 0.7, "hollow")
		ddot(h(2.0, -0.6), 0.4, "eye")
		poly([h(0.8, 1.0), h(2.4, 0.9), h(2.2, 2.9), h(1.0, 3.0)], "hollow")
		dln(h(1.2, -2.6), h(2.8, -1.8), dk("skin", 0.25), 0.4)
		poly([h(-3.2, 1.0), h(-3.2, -1.6), h(-1.6, -3.2), h(0.8, -3.2), h(-0.6, -2.0), h(-1.8, 0.0)], "hair")
	else:
		# in the shadow of the veil, a dark face and two points of cold light
		dpoly([h(0.2, -1.6), h(2.8, -1.6), h(3.2, 0.6), h(2.6, 2.8), h(0.6, 3.0)], "hollow")
		ddot(h(2.1, -0.3), 0.6, "eye")
		ddot(h(0.9, -0.3), 0.5, "eye")
		# the veil: over the crown and the brow, hanging past the cheek and down the back
		poly([h(-3.6, 3.0), h(-3.6, -1.4), h(-1.6, -3.6), h(1.6, -3.6), h(3.4, -2.4), h(3.6, -1.2), h(1.2, -1.6), h(-0.2, 0.0), h(-0.6, 3.4)], "veil")
		dln(h(-0.2, 0.0), h(-0.6, 3.2), dk("veil", 0.18), 0.5)
		dln(h(-2.0, -3.0), h(3.2, -1.8), dk("veil", -0.3), 0.4)
		# black hair spilling out from under it, over the shoulder
		var s := sin(f.t * 2.0) * 0.4
		ribbon([h(0.2, 1.8), b(1.4 - hf * 0.2, 7.0), b(1.6 - hf * 0.3, 4.6 + s), b(1.0 - hf * 0.4, 2.6 + s)], "hair", 1.4, 0.6)
	f._eye = tp(h(2.0, -0.4))


## No weapon: her hands are the danger. The tip is the front hand, rimed with frost.
func weapon() -> void:
	dln(hand, hand + sw * 1.6, Color(0.85, 0.97, 1.0, 0.6), 1.6)
	f._tip = tp(hand + sw * 1.4)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	if not rear:
		sleeve(from, to, false)
	var q: Variant = dk("skin", 0.15) if rear else "skin"
	ln(from.lerp(to, 0.45), to, q, arm_w - 0.5)
	# long fingers
	var d := (to - from).normalized()
	for k in 3:
		var a := d.rotated(deg_to_rad(-22.0 + k * 22.0))
		ln(to, to + a * 1.8, q, 0.5)


## A sleeve to the elbow, its torn end trailing back with the movement.
func sleeve(from: Vector2, to: Vector2, rear: bool) -> void:
	var q: Variant = dk("shroud", 0.15) if rear else "shroud"
	var el := from.lerp(to, 0.5)
	ln(from, el, q, arm_w + 0.4)
	var d := (to - from).normalized()
	var s := sin(f.t * 3.0 + (1.0 if rear else 0.0)) * 0.6
	poly([el + d.orthogonal() * 1.2, el - d.orthogonal() * 1.2, el + Vector2(-2.6 - hf * 0.5, 3.4 + s), el + Vector2(-1.0 - hf * 0.3, 2.0 + s)], q)
