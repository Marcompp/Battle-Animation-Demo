extends "res://scripts/characters/character.gd"
## A yuki-onna, the woman in the snow: white kimono, black hair straight down to where her
## feet would be if she had any, lips as blue as her hands. She floats, and the hem of her
## goes to drifting snow.


func _init() -> void:
	wisps = true  # she goes to drifting wisps when she dies
	arm_w = 2.0
	waist = 2.2
	chest = 2.6
	arm2_rest = 80


func poses() -> Dictionary:
	return {
		"idle": {"lean": -2, "crouch": 0, "stance": 2, "arm": 74, "sword": 0, "arm2": 96},
		"ready": {"lean": 2, "crouch": 0, "stance": 3, "arm": 40, "sword": 0, "arm2": 80},
		"cast": {"lean": -4, "crouch": 0, "stance": 3, "arm": 4, "sword": 0, "arm2": 40},
		"cast_up": {"lean": 10, "crouch": 0, "stance": 3, "arm": -14, "sword": 0, "arm2": 10},
		"crit_ready": {"lean": -6, "crouch": 0, "stance": 2, "arm": -40, "sword": 0, "arm2": -140},
		"run": {"lean": 26, "crouch": 0, "arm": 110, "arm2": 140},
		"run2": {"lean": 26, "crouch": 0, "arm": 110, "arm2": 140},
		"windup": {"arm": -110, "arm2": 60},
		"slash": {"lean": 18, "crouch": 0, "arm": 20, "arm2": 150},
		"thrust": {"lean": 20, "crouch": 0, "arm": 0, "arm2": 150},
		"dodge": {"arm": 60, "arm2": 150, "crouch": 0},
		"hurt": {"lean": -20, "crouch": 0, "arm": 60, "arm2": 150},
		"fallen": {"lean": -34, "crouch": 7, "arm": 90, "arm2": 160},
	}


func _skeleton() -> void:
	super()
	# off the ground, and never quite still
	var lift := Vector2(0, -2.6 + sin(f.t * 1.8) * 0.8)
	if float(p["crouch"]) > 5.0:
		lift = Vector2.ZERO
	hip += lift
	sh += lift
	head += lift
	hand += lift
	back += lift


func behind() -> void:
	var s := sin(f.t * 1.6) * 0.6
	if float(p["crouch"]) > 5.0:
		# down: it lies in a heap behind her
		poly([h(0.4, -3.6), h(-3.4, -2.8), h(-5.0, 2.0), h(-9.0, 7.0), Vector2(hip.x - 13.0, 0.0), Vector2(hip.x - 3.0, 0.0), h(0.6, 3.0)], "hair")
		return
	poly([h(0.4, -3.6), h(-3.4, -2.8), h(-4.6, 1.6), h(-5.4 - hf * 0.6, 8.0 + s), h(-6.6 - hf * 1.4, 17.0 + s), h(-5.2 - hf * 1.2, 16.0), h(-4.0 - hf * 1.0, 19.0 - s), h(-2.6 - hf * 0.7, 15.6), h(-1.0, 8.0), h(0.6, 3.0)], "hair")


func leg(_k: Vector2, _ft: Vector2, _rear: bool) -> void:
	pass


func torso() -> void:
	# the kimono narrows, trails back and comes apart
	var s := sin(f.t * 2.0) * 0.8
	var w := hf * 0.8
	var lo := minf(hip.y + 9.6, -0.6)
	poly([b(-2.3, 1.0), b(2.3, 1.0), Vector2(hip.x + 3.4, hip.y + 4.0), Vector2(hip.x + 1.8 - w * 0.5, lo - 2.0), Vector2(hip.x - 1.4 - w + s, lo), Vector2(hip.x - 3.0 - w * 0.8, lo - 2.6), Vector2(hip.x - 6.6 - w * 1.5 + s, lo - 0.6), Vector2(hip.x - 3.8 - w * 0.4, hip.y + 3.6)], "tunic")
	dpoly([Vector2(hip.x + 2.6, hip.y + 5.0), Vector2(hip.x + 1.8 - w * 0.5, lo - 2.0), Vector2(hip.x - 1.4 - w + s, lo), Vector2(hip.x - 1.0 - w * 0.4, lo - 3.0)], "tunic2")
	for i in 4:
		var q := fmod(f.t * 0.7 + i * 0.27, 1.0)
		ddot(Vector2(hip.x - 2.0 - w - q * 5.0 + i, lo - 1.0 + sin(q * 9.0 + i)), 0.9 * (1.0 - q), "ice")
	trunk("tunic")
	dln(b(-0.8, 8.4), b(1.8, 3.4), "tunic2", 0.9)
	dln(b(2.0, 8.0), b(0.8, 6.0), "tunic2", 0.9)
	poly([b(-2.5, 3.6), b(2.5, 3.6), b(2.4, 0.8), b(-2.4, 0.8)], "sash")
	dln(b(-2.4, 2.2), b(2.4, 2.2), "gold", 0.7)
	poly([b(-2.4, 3.8), b(-5.2, 4.0), b(-5.0, 0.8), b(-2.4, 1.0)], "sash")


func face() -> void:
	skull()
	eye()
	dln(h(2.0, 1.8), h(2.8, 1.7), "lip", 0.9)
	# cut straight across the brow, straight down the side
	poly([h(-3.4, 5.4), h(-3.9, -1.0), h(-2.2, -3.9), h(1.4, -4.0), h(3.4, -2.2), h(3.3, -1.2), h(-0.2, -1.2), h(-0.4, 5.0)], "hair")
	dln(h(-2.4, -2.8), h(0.8, -3.3), "hair2", 0.8)
	# a comb of ice
	poly([h(-3.0, -2.8), h(-3.8, -5.6), h(-2.0, -4.2), h(-1.4, -6.6), h(-0.4, -4.0)], "ice")


func weapon() -> void:
	f._tip = f._tp(hand + Vector2.from_angle(deg_to_rad(float(p["arm"]))) * 2.0)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	# a sleeve that hangs to her knee
	var v := (to - from).normalized()
	var n := Vector2(v.y, -v.x)
	var sway := Vector2(-hf * 0.4 + sin(f.t * 2.0 + (1.0 if rear else 0.0)) * 0.5, 0)
	var m := to - v * 0.8
	poly([from + n * 1.2, m + n * 1.2, m + Vector2(0.6, 6.4) + sway, m + Vector2(-3.0, 6.0) + sway, from - n * 1.2], dk("tunic", 0.12) if rear else "tunic")
	dln(m + n, m + Vector2(0.4, 6.0) + sway, "tunic2", 0.9)
	dot(to, 1.3, dk("skin", 0.12 if rear else 0.0))
