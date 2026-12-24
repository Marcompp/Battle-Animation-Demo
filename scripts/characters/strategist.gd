extends "res://scripts/characters/character.gd"
## A scholar general: a tall black guan cap, a long thin beard, a pale robe to the ankles with
## indigo trim and wide sleeves, the rear hand folded behind his back, and a crane-feather fan
## in the front hand. "shut" folds the fan to a stick.


func _init() -> void:
	arm_w = 2.4
	waist = 2.6
	chest = 3.0
	arm2_rest = 125


func poses() -> Dictionary:
	return {
		"idle": {"lean": -2, "crouch": 0, "stance": 3, "arm": 50, "sword": -70},
		"ready": {"lean": 2, "crouch": 1, "stance": 5, "arm": 30, "sword": -60},
		"cast": {"lean": -6, "crouch": 1, "stance": 6, "arm": -100, "sword": -130},
		"cast_up": {"lean": 10, "crouch": 2, "stance": 8, "arm": 10, "sword": 20},
		"crit_ready": {"lean": -4, "crouch": 0, "stance": 4, "arm": 70, "sword": -90},
		"windup": {"lean": -10, "crouch": 1, "stance": 7, "arm": -130, "sword": -150},
		"slash": {"lean": 16, "crouch": 3, "stance": 10, "arm": 30, "sword": 40},
		"slash_up": {"lean": 2, "crouch": 1, "stance": 8, "arm": -50, "sword": -70},
		"thrust": {"lean": 14, "crouch": 2, "stance": 11, "arm": 0, "sword": 0, "ext": 1.0, "shut": true},
		"run": {"lean": 14, "arm": 60, "sword": -60, "hair": 3},
		"run2": {"lean": 13, "arm": 66, "sword": -56, "hair": 4},
		"jump": {"arm": -60, "sword": -90},
		"dodge": {"lean": -18, "arm": 40, "sword": -60, "hair": 3},
		"hurt": {"lean": -16, "arm": 70, "sword": 40},
		"fallen": {"arm": 90, "sword": 150},
	}


func behind() -> void:
	# the long sleeve of the rear arm, hanging from behind his back
	var s := sin(f.t * 2.2) * 0.3
	poly([back + Vector2(-0.6, -1.4), back + Vector2(1.4, -0.8), back + Vector2(0.8 - hf * 0.3, 3.4 + s), back + Vector2(-1.8 - hf * 0.5, 3.0 + s)], dk("coat", 0.15))


func torso() -> void:
	skirt("tunic", 1.0)
	var x1 := maxf(bf.x, minf(ff.x, 13.0)) + 2.0
	var x0 := minf(bf.x, ff.x) - 2.0 - hf * 0.5
	dln(Vector2(x0, -1.2), Vector2(x1, -1.2), "trim", 1.0)  # the hem
	trunk("tunic")
	# the outer robe crossed over, its edge trimmed
	poly([b(-chest, 7.4), b(-chest + 1.0, 8.6), b(0.6, 8.6), b(chest, 2.0), b(waist, -1.0), b(-waist, -1.0)], "coat")
	ln(b(0.4, 8.6), b(chest - 0.2, 2.2), "trim", 0.9)
	poly([b(-waist - 0.2, 1.0), b(waist + 0.2, 1.0), b(waist + 0.2, -0.4), b(-waist - 0.2, -0.4)], "belt")
	dln(b(1.2, -0.2), b(1.6, -4.0), "belt", 0.6)
	ddot(b(1.0, 0.3), 0.6, "gold")


func face() -> void:
	skull()
	eye()
	dln(h(0.8, -1.4), h(2.6, -1.4), "hair", 0.6)
	# hair drawn up under the cap
	poly([h(-3.2, 1.0), h(-3.4, -1.6), h(-1.4, -3.2), h(1.6, -3.0), h(-0.6, -1.8), h(-1.6, 1.2)], "hair")
	# the guan: a tall black cap, its ridge leaning back, a pin through it
	poly([h(-2.8, -2.0), h(-2.6, -5.8), h(-1.6, -7.2), h(0.6, -6.6), h(1.4, -3.4), h(1.6, -2.6)], "hat")
	dln(h(-1.6, -7.0), h(0.4, -3.0), dk("hat", -0.3), 0.5)
	ln(h(-4.6, -4.4), h(2.6, -4.6), "gold", 0.6)
	# moustache and a long thin beard
	dln(h(1.4, 1.4), h(3.0, 2.0), "hair", 0.6)
	var w := sin(f.t * 2.0) * 0.3 - hf * 0.2
	ribbon([h(1.6, 2.0), h(1.4 + w * 0.5, 4.4), h(0.8 + w, 7.4)], "hair", 1.1, 0.4)


func weapon() -> void:
	ln(hand - sw * 0.6, hand + sw * 2.0, "grip", 0.9)
	if p.get("shut", false):
		ln(hand + sw * 1.6, hand + sw * 8.0, "fan", 1.4)
		dln(hand + sw * 1.6, hand + sw * 8.0, "fan2", 0.4)
		f._tip = f._tp(hand + sw * 8.0)
		return
	# the fan: a spread of long white feathers
	var n := Vector2(sw.y, -sw.x)
	var base := hand + sw * 1.8
	var pts := [base]
	for i in 7:
		var ang := lerpf(-0.75, 0.75, i / 6.0) + sin(f.t * 3.0 + i) * 0.02
		var v := sw.rotated(ang)
		pts.append(base + v * (7.2 - absf(i - 3.0) * 0.35))
	poly(pts, "fan")
	for i in 6:
		dln(base, pts[i + 1], "fan2", 0.35)
	dln(base + sw.rotated(-0.7) * 2.0, base + sw.rotated(0.7) * 2.0, "gold", 0.6)
	f._tip = f._tp(base + sw * 6.0 + n * 0.0)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var k: Variant = dk("coat", 0.15) if rear else "coat"
	ln(from, to, k, arm_w)
	if not rear:
		# the wide sleeve, open at the wrist
		var v := (to - from).normalized()
		poly([to - v * 2.6 + Vector2(-v.y, v.x) * 1.2, to - v * 0.4 + Vector2(-v.y, v.x) * 2.0, to - v * 0.4 + Vector2(0, 3.0 + hf * 0.2), to - v * 2.6 + Vector2(0, 2.4)], k)
		dln(to - v * 0.4 + Vector2(-v.y, v.x) * 2.0, to - v * 0.4 + Vector2(0, 3.0), "trim", 0.6)
	dot(to, 1.3, dk("skin", 0.15) if rear else "skin")
