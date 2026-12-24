extends "res://scripts/characters/character.gd"
## A mathemagician: a scholar's black square cap with a gold tassel, round glasses, a copper bun
## with a pencil through it, a dark green gown ruled like graph paper with a white collar, and a
## pair of brass compasses as long as her arm. "spread" (0 to 1) opens their legs. Figures drift
## round her when she works ("sums", 0 to 1).


func _init() -> void:
	arm_w = 2.0
	leg_w = 2.2
	waist = 2.2
	chest = 2.8
	arm2_rest = 110


func poses() -> Dictionary:
	return {
		"idle": {"lean": 0, "crouch": 0, "stance": 3, "arm": 40, "sword": -50, "arm2": 40, "sums": 0.5},
		"ready": {"lean": 4, "crouch": 1, "stance": 6, "arm": 18, "sword": -34, "arm2": 120, "sums": 0.5},
		"cast": {"lean": -4, "crouch": 1, "stance": 6, "arm": -40, "sword": -70, "arm2": 150, "sums": 1.0, "spread": 0.5},
		"cast_up": {"lean": 10, "crouch": 2, "stance": 8, "arm": 0, "sword": -6, "arm2": 160, "ext": 0.8, "sums": 0.6, "spread": 0.2},
		"crit_ready": {"lean": -4, "crouch": 0, "stance": 4, "arm": -30, "sword": -80, "arm2": -140, "sums": 1.0, "spread": 1.0},
		"windup": {"lean": -12, "crouch": 1, "stance": 7, "arm": -120, "sword": -140, "arm2": 40},
		"slash": {"lean": 18, "crouch": 3, "stance": 10, "arm": 26, "sword": 30, "arm2": 160},
		"slash_up": {"lean": -4, "crouch": 1, "stance": 8, "arm": -40, "sword": -54, "arm2": 150},
		"thrust": {"lean": 16, "crouch": 2, "stance": 11, "arm": 0, "sword": 0, "arm2": 170, "ext": 1.0},
		"run": {"lean": 16, "arm": 50, "sword": -20, "arm2": 150, "hair": 3},
		"run2": {"lean": 15, "arm": 56, "sword": -16, "arm2": 140, "hair": 4},
		"jump": {"arm": -60, "sword": -80, "arm2": -120},
		"dodge": {"lean": -18, "arm": 40, "sword": -40, "arm2": 150},
		"hurt": {"lean": -16, "arm": 60, "sword": 20, "arm2": 150},
		"fallen": {"arm": 84, "sword": 6, "arm2": 160},
	}


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	foot(k, ft, rear)


func torso() -> void:
	skirt("tunic", 2.0)
	var x1 := maxf(bf.x, minf(ff.x, 13.0)) + 2.0
	var x0 := minf(bf.x, ff.x) - 2.0 - hf * 0.5
	# ruled in squares, hem to waist
	for i in 4:
		var u := (i + 0.5) / 4.0
		dln(b(lerpf(-waist, waist, u), 0.6), Vector2(lerpf(x0, x1, u), -2.2), "rule", 0.45)
	for i in 3:
		var u := (i + 0.6) / 3.0
		var y := lerpf(hip.y, -1.8, u)
		dln(Vector2(lerpf(hip.x - waist, x0, u) + 0.4, y), Vector2(lerpf(hip.x + waist, x1, u) - 0.4, y), "rule", 0.45)
	trunk("tunic")
	for i in 3:
		dln(b(-waist, 2.4 + i * 2.0), b(waist + 0.3, 2.4 + i * 2.0), "rule", 0.45)
	dln(b(-0.4, 0.4), b(-0.4, 8.0), "rule", 0.45)
	ln(b(-waist, 0.8), b(waist, 0.8), "gold", 0.9)
	# the collar, and a loose bow
	poly([b(-1.0, 9.2), b(2.4, 9.0), b(2.8, 7.2), b(1.4, 6.4), b(0.2, 7.4)], "shirt")
	dpoly([b(1.2, 7.6), b(2.8, 6.4), b(1.8, 4.8), b(0.8, 6.2)], "band")


func face() -> void:
	# the bun, a pencil through it
	dot(h(-4.0, -0.4), 2.1, "hair")
	ln(h(-6.4, -2.6), h(-1.8, 1.6), "pencil", 0.8)
	skull()
	poly([h(-3.6, 1.4), h(-3.6, -1.8), h(-1.4, -3.4), h(1.8, -3.4), h(3.2, -2.0), h(0.6, -1.6), h(-1.0, 0.0), h(-1.4, 2.0)], "hair")
	dln(h(-2.6, -0.8), h(-0.6, -2.4), dk("hair", 0.25), 0.6)
	# the glasses catch the light
	ddot(h(1.9, 0.0), 1.5, "gold")
	ddot(h(1.9, 0.0), 1.0, "lens")
	dln(h(0.6, -0.1), h(-1.2, -0.3), "gold", 0.5)
	dln(h(2.0, 2.0), h(2.8, 1.8), "lip", 0.7)
	# the cap: a square board, and the tassel swinging off its corner
	poly([h(-2.8, -2.4), h(2.8, -2.4), h(2.6, -4.4), h(-2.6, -4.4)], "cap")
	poly([h(-6.4, -4.2), h(-0.6, -6.6), h(6.6, -4.8), h(0.8, -3.0)], "cap")
	dln(h(-5.4, -4.4), h(0.8, -3.6), dk("cap", -0.3), 0.6)
	dln(h(0.8, -3.6), h(5.4, -4.8), dk("cap", -0.3), 0.6)
	var s := sin(f.t * 2.2) * 0.5 - hf * 0.3
	dln(h(0.0, -4.8), h(-4.4, -4.4), "gold", 0.6)
	ln(h(-4.4, -4.4), h(-4.8 + s, -1.6), "gold", 0.8)
	ln(h(-4.8 + s, -1.6), h(-4.9 + s * 1.3, -0.4), "gold", 1.4)


## The compasses: a knob, a hinge, and two brass legs, a needle on one and chalk on the other.
func weapon() -> void:
	var o := deg_to_rad(8.0 + 17.0 * clampf(float(p.get("spread", 0.0)), 0.0, 1.0))
	var r := hand + sw * 1.4
	ln(hand - sw * 2.4, r, "gold", 1.1)
	dot(r, 1.5, "gold")
	var u := r + sw.rotated(-o) * 11.0
	var v := r + sw.rotated(o) * 11.0
	ln(r, u, "gold", 0.9)
	ln(r, v, "gold", 0.9)
	dln(r + sw.rotated(-o) * 6.0, r + sw.rotated(o) * 6.0, "gold_hi", 0.7)
	ln(u, u + sw.rotated(-o) * 2.0, "blade", 0.7)
	ln(v, v + sw.rotated(o) * 1.8, "chalk", 1.0)
	f._tip = f._tp((u + v) * 0.5 + sw * 1.6)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var v := (to - from).normalized()
	var n := Vector2(v.y, -v.x)
	poly([from + n * 1.1, to - v * 1.6 + n * 1.0, to - v * 1.0 - n * 2.8, from - n * 1.1], dk("tunic", 0.2) if rear else dk("tunic", -0.07))
	dln(to - v * 1.8 + n * 0.9, to - v * 1.2 - n * 2.4, "shirt", 0.8)
	dot(to, 1.3, dk("skin", 0.15) if rear else "skin")


## A figure, 3 by 5 dots of light, at q.
func _digit(q: Vector2, n: int, a: float) -> void:
	var g: String = ["111101101101111", "010110010010111", "111001111100111", "111001111001111", "101101111001001", "111100111001111", "111100111101111", "111001001010010", "111101111101111", "111101111001111"][n]
	for i in 15:
		if g[i] == "1":
			var o := q + Vector2(i % 3, i / 3) * 0.75
			dln(o, o + Vector2(0.75, 0), Color(f.pal["glow"], a), 0.75)


func front() -> void:
	var k := float(p.get("sums", 0.0))
	if k <= 0.0 or mono:
		return
	for i in 4:
		var a: float = f.t * 1.1 + i * TAU / 4.0
		var q := b(0, 6.0) + Vector2(cos(a) * 10.0, sin(a) * 3.2 - 2.0)
		_digit(q, int(f.t * 1.5 + i * 3.7) % 10, k * (0.55 + 0.4 * sin(a)))
