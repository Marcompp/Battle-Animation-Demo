extends "res://scripts/characters/character.gd"
## A warlock: a gaunt man who has signed for his power. Ram's horns on a bone-browed cowl, a
## thin black beard, skulls for shoulder guards, a ragged black robe over fel-green rags, the
## contract itself chained at his hip, and green fel fire alight in both hands. "blaze" (0 to 1)
## makes the fire in them roar.


func _init() -> void:
	arm_w = 2.1
	waist = 2.4
	chest = 3.4
	arm_len = 6.4
	arm2_rest = 120
	K = 1.05


func poses() -> Dictionary:
	return {
		"idle": {"lean": 8, "crouch": 1, "stance": 4, "arm": 46, "sword": 0, "arm2": 112, "nod": 4},
		"ready": {"lean": 12, "crouch": 2, "stance": 6, "arm": 16, "sword": 0, "arm2": 140},
		"cast": {"lean": -4, "crouch": 1, "stance": 7, "arm": -50, "sword": 0, "arm2": -130, "blaze": 0.6},
		"cast_up": {"lean": 16, "crouch": 3, "stance": 9, "arm": 0, "sword": 0, "arm2": 160, "ext": 1.0, "blaze": 0.4},
		"crit_ready": {"lean": -8, "crouch": 0, "stance": 6, "arm": -46, "sword": 0, "arm2": -134, "blaze": 1.0, "nod": -10},
		"windup": {"lean": -12, "crouch": 2, "stance": 7, "arm": -130, "sword": 0, "arm2": 60, "blaze": 0.6},
		"slash": {"lean": 22, "crouch": 4, "stance": 11, "arm": 26, "sword": 0, "arm2": 170, "blaze": 0.4},
		"thrust": {"lean": 18, "crouch": 3, "stance": 11, "arm": 0, "sword": 0, "arm2": 170, "ext": 1.0, "blaze": 0.4},
		"run": {"lean": 22, "arm": 60, "sword": 0, "arm2": 150, "hair": 4},
		"run2": {"lean": 21, "arm": 66, "sword": 0, "arm2": 140, "hair": 5},
		"jump": {"arm": -60, "sword": 0, "arm2": -120},
		"dodge": {"lean": -18, "arm": 40, "sword": 0, "arm2": 150, "hair": 4},
		"hurt": {"lean": -18, "arm": 70, "sword": 0, "arm2": 150},
		"fallen": {"arm": 84, "sword": 0, "arm2": 160, "out": true},
	}


func behind() -> void:
	var s := sin(f.t * 2.4) * 0.6
	poly([b(-1.0, 8.4), b(-chest - 0.4, 7.0), hip + Vector2(-5.4 - hf * 0.6, 0.0), hip + Vector2(-8.0 - hf * 1.2, 7.4 + s), hip + Vector2(-5.6 - hf, 5.4), hip + Vector2(-5.0 - hf * 0.8, 9.0 - s), hip + Vector2(-2.4, 4.0)], dk("tunic", 0.3))


func torso() -> void:
	skirt("tunic", 1.6)
	# the hem in tatters, green showing through
	var x1 := maxf(bf.x, minf(ff.x, 13.0)) + 2.0
	var x0 := minf(bf.x, ff.x) - 2.0 - hf * 0.5
	for i in 4:
		var x := lerpf(x0 + 1.0, x1 - 1.0, i / 3.0)
		poly([Vector2(x - 1.6, -2.4), Vector2(x + 1.6, -2.4), Vector2(x + sin(f.t * 2.0 + i) * 0.4, 0.2)], "tunic")
	dpoly([b(0.6, 0.6), b(2.0, 0.6), Vector2(x1 - 0.6, -3.0), Vector2(x1 - 2.4, -5.0), Vector2(x1 - 3.6, -2.4)], "cloth")
	trunk("tunic")
	dpoly([b(0.4, 7.8), b(2.2, 7.6), b(1.6, 1.4), b(0.6, 1.4)], "cloth")
	ln(b(-waist - 0.2, 1.0), b(waist + 0.2, 1.0), "belt", 1.4)
	# the contract, on its chain
	var c0 := b(-1.2, 0.8) + Vector2(0, 3.4 + sin(f.t * 1.8) * 0.2)
	dln(b(-0.8, 1.0), c0, "chain", 0.6)
	ln(c0 + Vector2(-1.8, 0.4), c0 + Vector2(1.8, 0.8), "paper", 2.0)
	ddot(c0 + Vector2(0, 0.6), 0.8, "seal")


## A skull for a shoulder guard at q.
func _skull(q: Vector2, s: float, rear: bool) -> void:
	var k: Variant = dk("bone", 0.25) if rear else "bone"
	dot(q, 2.0 * s, k)
	poly([q + Vector2(0.2, 0.4) * s, q + Vector2(2.2, 0.2) * s, q + Vector2(1.8, 2.4) * s, q + Vector2(0.4, 2.4) * s], k)
	ln(q + Vector2(-1.0, -1.4) * s, q + Vector2(-2.6, -4.4) * s, k, 1.0)
	ddot(q + Vector2(0.8, -0.1) * s, 0.7 * s, "glow")


func face() -> void:
	skull()
	# hollow cheek, a pointed beard, eyes that burn
	dln(h(0.8, 1.2), h(1.8, 2.2), dk("skin", 0.35), 0.8)
	poly([h(0.2, 1.8), h(3.2, 1.6), h(3.0, 4.0), h(2.6, 7.4), h(1.0, 4.2)], "hair")
	ddot(h(1.8, -0.5), 1.0, dk("skin", 0.55))
	ddot(h(2.0, -0.5), 0.6, "eye")
	# the cowl, a ridge of bone for its brow, and the horns curling back from it
	poly([h(-3.0, 4.2), h(-3.9, 0.0), h(-3.0, -3.4), h(0.6, -4.2), h(3.2, -2.2), h(0.8, -1.8), h(-0.6, 0.4), h(-0.8, 3.4)], "tunic")
	ln(h(-0.4, -2.6), h(3.2, -1.8), "bone", 1.1)
	ribbon([h(0.2, -3.4), h(-1.8, -6.6), h(-5.0, -7.0), h(-7.0, -4.4), h(-6.2, -2.0)], "horn", 2.2, 0.8)
	dln(h(-1.4, -5.6), h(-2.4, -6.8), dk("horn", 0.35), 0.6)
	dln(h(-3.8, -6.0), h(-4.2, -7.8), dk("horn", 0.35), 0.6)


## Fel fire standing up out of a palm at q.
func _fire(q: Vector2, s: float) -> void:
	if mono or s <= 0.0:
		return
	dot(q + Vector2(0, -1.4) * s, 2.8 * s, Color(f.pal["glow"], 0.22))
	for o in 3:
		var w: float = [1.9, 1.3, 0.7][o] * s
		var ht: float = [6.0, 4.2, 2.4][o] * s * (1.0 + 0.16 * sin(f.t * 21.0 + o * 2.0 + q.x))
		var lean := sin(f.t * 13.0 + o) * 0.6 * s - hf * 0.4
		poly([q + Vector2(-w, 0), q + Vector2(0, w * 0.7), q + Vector2(w, 0), q + Vector2(w * 0.5 + lean * 0.5, -ht * 0.5), q + Vector2(lean, -ht), q + Vector2(-w * 0.8 + lean * 0.4, -ht * 0.45)], ["flame", "flame2", "flame3"][o])


func weapon() -> void:
	f._tip = tp(hand + Vector2(1.0, -2.0))


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var k: Variant = dk("tunic", 0.25) if rear else dk("tunic", -0.06)
	ln(from, from.lerp(to, 0.6), k, arm_w + 0.3)
	var u := from.lerp(to, 0.6)
	poly([from.lerp(to, 0.4) + Vector2(0, 0.8), u + Vector2(1.2, 0), u + Vector2(-0.4 - hf * 0.3, 3.6)], k)
	ln(u, to, dk("skin", 0.18) if rear else "skin", 1.5)
	dot(to, 1.3, dk("skin", 0.18) if rear else "skin")
	_skull(from + Vector2(-0.8, 0.6), 0.8, rear)
	if not p.get("out", false):
		_fire(to + (to - from).normalized() * 0.8, 0.75 + float(p.get("blaze", 0.0)) * 0.7)
