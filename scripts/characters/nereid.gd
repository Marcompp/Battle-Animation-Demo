extends "res://scripts/characters/character.gd"
## A nereid, a nymph of the sea: pale sea-tinted skin, hair that is running water, falling
## and curling behind her with foam along it, a sea-green gown with a hem like a breaking
## wave, shells at the shoulder, bare feet. "lash" (0 to 1) sends the water of her hair out
## ahead of her, at "aim" (figure space), as a whip.


func _init() -> void:
	arm_w = 1.9
	waist = 2.1
	chest = 2.7
	arm2_rest = 140


func poses() -> Dictionary:
	return {
		"idle": {"lean": -2, "crouch": 0, "stance": 3, "arm": 50, "sword": 0, "arm2": 140},
		"ready": {"lean": 2, "crouch": 1, "stance": 5, "arm": 20, "sword": 0, "arm2": 150},
		"cast": {"lean": -6, "crouch": 1, "stance": 6, "arm": -70, "sword": 0, "arm2": -110},
		"cast_up": {"lean": 8, "crouch": 2, "stance": 7, "arm": -6, "sword": 0, "arm2": 160, "ext": 0.8},
		"crit_ready": {"lean": -6, "crouch": 0, "stance": 3, "arm": -100, "sword": 0, "arm2": -80},
		"windup": {"lean": -12, "crouch": 1, "stance": 7, "arm": -140, "sword": 0, "arm2": -60},
		"slash": {"lean": 16, "crouch": 3, "stance": 10, "arm": 20, "sword": 0, "arm2": 160},
		"thrust": {"lean": 16, "crouch": 2, "stance": 11, "arm": 0, "sword": 0, "arm2": 160, "ext": 1.0},
		"run": {"lean": 14, "arm": 40, "sword": 0, "arm2": 150, "hair": 4},
		"run2": {"lean": 13, "arm": 46, "sword": 0, "arm2": 140, "hair": 5},
		"jump": {"arm": -70, "sword": 0, "arm2": -110},
		"dodge": {"lean": -18, "arm": 40, "sword": 0, "arm2": 150, "hair": 4},
		"hurt": {"lean": -16, "arm": 70, "sword": 0, "arm2": 150},
		"fallen": {"arm": 90, "sword": 0, "arm2": 160},
	}


## Three streams of water down her back, rippling, foam at their edges.
func behind() -> void:
	var lash := clampf(float(p.get("lash", 0.0)), 0.0, 1.0)
	for j in 3:
		var pts := []
		var aim: Vector2 = p.get("aim", Vector2(20, -16))
		for i in 7:
			var q := i / 6.0
			var rest := h(-2.0 - q * (4.0 + hf) - j * 0.8, -1.0 + q * (11.0 - j * 1.6)) + Vector2(sin(f.t * 4.0 + q * 5.0 + j) * 0.8 * q, 0)
			var out := h(-1.0, -2.0).lerp(aim + Vector2(0, (j - 1) * 2.0 * (1.0 - q)), q) + Vector2(0, sin(q * PI) * -6.0 + sin(f.t * 20.0 + q * 8.0) * 0.6)
			pts.append(rest.lerp(out, lash))
		ribbon(pts, "water" if j != 1 else "water2", 2.2 - j * 0.3, 0.9)
		if not mono:
			for i in 3:
				ddot(pts[2 + i * 2], 0.5, "foam")


func torso() -> void:
	skirt("tunic", 0.6)
	var x1 := maxf(bf.x, minf(ff.x, 13.0)) + 2.0
	var x0 := minf(bf.x, ff.x) - 2.0 - hf * 0.5
	# the hem breaks like a wave
	if not mono:
		for i in 4:
			var x := lerpf(x0, x1, (i + 0.5) / 4.0)
			dpoly([Vector2(x - 1.6, -0.6), Vector2(x - 0.2, -2.4 - sin(f.t * 3.0 + i) * 0.3), Vector2(x + 1.4, -1.2), Vector2(x + 0.4, -0.6)], "foam")
	trunk("tunic")
	dln(b(-waist, 1.0), b(waist, 1.0), "tunic2", 0.8)
	poly([b(-chest, 8.6), b(chest, 8.4), b(chest - 0.4, 6.6), b(-chest + 0.4, 6.6)], "skin")
	ddot(b(-1.6, 8.0), 1.0, "shell")
	ddot(b(-1.6, 8.0), 0.5, dk("shell", 0.2))


func face() -> void:
	skull()
	eye()
	dln(h(2.0, 1.8), h(2.8, 1.7), "lip", 0.7)
	# water over the crown, flowing back into the streams
	poly([h(-3.4, 1.6), h(-3.6, -1.2), h(-1.8, -3.6), h(1.2, -3.8), h(3.2, -2.2), h(2.8, -1.4), h(0.6, -2.2), h(-1.0, -1.0), h(-1.6, 1.8)], "water")
	dln(h(-1.4, -3.0), h(2.0, -2.8), "foam", 0.6)
	dln(h(-2.8, -1.0), h(-1.4, -2.6), "water2", 0.5)
	ddot(h(-0.4, -0.6), 0.7, "shell")


func weapon() -> void:
	var ad := (hand - sh).normalized()
	ddot(hand + ad * 1.4, 1.0, Color(f.pal["foam"], 0.6))
	f._tip = f._tp(hand + ad * 1.6)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	ln(from, to, dk("skin", 0.15) if rear else "skin", arm_w)
	dln(from.lerp(to, 0.8), from.lerp(to, 0.86), "shell", 1.6)
	dot(to, 1.2, dk("skin", 0.15) if rear else "skin")
