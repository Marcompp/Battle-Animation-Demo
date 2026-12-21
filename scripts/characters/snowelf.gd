extends "res://scripts/characters/character.gd"
## A snow elf maiden: hair of the palest blue down to her knees, skin like milk, eyes with no
## pupil in them, a white gown with a collar of fur, and a slim wand with one flake of snow
## at the end that never melts.


func _init() -> void:
	arm_w = 2.0
	waist = 2.0
	chest = 2.6
	arm2_rest = 110


func poses() -> Dictionary:
	return {
		"idle": {"lean": 0, "crouch": 0, "stance": 3, "arm": 44, "sword": -50, "arm2": 74},
		"ready": {"lean": 2, "crouch": 1, "stance": 5, "arm": 22, "sword": -44, "arm2": 100},
		"cast": {"lean": -2, "crouch": 1, "stance": 6, "arm": 0, "sword": -30, "arm2": 150},
		"cast_up": {"lean": -8, "crouch": 0, "stance": 6, "arm": -40, "sword": -58, "arm2": 20},
		"crit_ready": {"lean": -2, "crouch": 0, "stance": 4, "arm": -30, "sword": -80, "arm2": 40},
		"windup": {"arm": -110, "sword": -120, "arm2": 60},
		"slash": {"lean": 18, "arm": 20, "sword": 16, "arm2": 150},
		"thrust": {"lean": 16, "arm": 0, "sword": 0, "arm2": 160},
		"dodge": {"arm": 40, "sword": -40, "arm2": 160},
		"hurt": {"lean": -20, "arm": 50, "sword": 0, "arm2": 150},
		"fallen": {"arm": 70, "sword": 10, "arm2": 160},
	}


func behind() -> void:
	var s := sin(f.t * 2.0) * 0.6
	poly([h(-0.6, -3.4), h(-3.6, -2.4), h(-5.0 - hf * 0.3, 2.6), h(-5.8 - hf * 0.8, 8.0 + s), h(-7.4 - hf * 1.4, 14.6 + s), h(-5.2 - hf * 1.1, 13.2), h(-3.8 - hf * 0.9, 16.4 - s), h(-2.0 - hf * 0.4, 9.0), h(0.6, 3.0)], "hair")
	dln(h(-3.4, 1.0), h(-5.4 - hf * 0.9, 11.6), "hair2", 0.8)


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	foot(k, ft, rear)


func torso() -> void:
	skirt("tunic", 1.0)
	dpoly([b(0.6, 0.8), b(2.0, 0.8), Vector2(maxf(ff.x, bf.x) + 1.4, -1.6), Vector2(ff.x - 2.2, -1.4)], "tunic2")
	for i in 3:
		ddot(Vector2(lerpf(minf(bf.x, ff.x), maxf(bf.x, ff.x), i * 0.5), -2.8), 0.6, "ice")
	trunk("tunic")
	dln(b(-1.8, 5.6), b(2.0, 3.4), "tunic2", 0.8)
	ln(b(-2.0, 1.6), b(2.0, 1.6), "ice", 1.2)
	ddot(b(1.0, 1.6), 0.8, "gold")
	for i in 5:
		dot(b(-3.0 + i * 1.5, 8.0 + sin(i * 2.0) * 0.3), 1.6, "fur" if i % 2 == 0 else "fur2")


func face() -> void:
	skull()
	# lavender all the way across, with only a line to say where it stops
	dln(h(1.6, -1.0), h(1.6, 0.9), "lash", 1.7)
	dln(h(1.8, -0.4), h(1.8, 0.7), "iris", 1.2)
	dln(h(2.1, 1.9), h(2.8, 1.8), "lip", 0.7)
	poly([h(-3.4, 3.0), h(-3.9, -1.0), h(-2.0, -3.9), h(1.2, -4.0), h(3.4, -2.0), h(3.0, -0.6), h(1.4, -2.2), h(-0.4, -1.4), h(-0.8, 0.4), h(-1.0, 5.0)], "hair")
	dln(h(-2.4, -2.4), h(0.8, -3.2), "hair2", 0.8)
	ear("skin", 5.4, 2.6)
	# a thin circlet, one drop of ice on the brow
	dln(h(-3.2, -2.2), h(3.2, -2.3), "gold", 0.6)
	ddot(h(2.9, -2.0), 0.8, "ice")


## A flake of snow at m, r along the arm of it, turned by "a".
func flake(m: Vector2, r: float, a: float) -> void:
	for i in 3:
		var d := Vector2.from_angle(a + i * PI / 3.0)
		ln(m - d * r, m + d * r, "blade", 0.9)
	ddot(m, r * 0.3, "blade_hi")


func weapon() -> void:
	ln(hand - sw * 3.0, hand + sw * 8.6, "grip", 1.0)
	flake(hand + sw * 11.0, 3.2, f.t * 0.6)
	f._tip = f._tp(hand + sw * 11.0)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var v := (to - from).normalized()
	var n := Vector2(v.y, -v.x)
	poly([from + n * 1.1, to - v * 1.2 + n * 1.1, to - v * 0.8 - n * 3.6, from - n * 1.1], dk("tunic2", 0.08) if rear else "tunic")
	dln(to - v * 1.0 + n * 1.0, to - v * 0.7 - n * 3.2, "ice", 0.8)
	dot(to, 1.3, dk("skin", 0.12 if rear else 0.0))
