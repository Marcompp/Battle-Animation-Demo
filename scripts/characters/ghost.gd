extends "res://scripts/characters/spirit.gd"
## A ghost: a pale, see-through gentleman in a frock coat and cravat, hollow-eyed, his hair
## lifting as if under water. Shackles on his wrists and a chain across his chest; the length
## he swings ends in a heavy padlock. Below the waist he trails away into mist.


func _init() -> void:
	super()
	arm_w = 2.2
	waist = 2.6
	chest = 3.2
	arm2_rest = 120
	float_h = 5.0
	tail_len = 9.5


func poses() -> Dictionary:
	return {
		"idle": {"lean": 2, "crouch": 0, "stance": 3, "arm": 70, "sword": 70, "arm2": 120},
		"ready": {"lean": 8, "crouch": 1, "stance": 5, "arm": 40, "sword": 40, "arm2": 130},
		"crit_ready": {"lean": -4, "crouch": 0, "stance": 3, "arm": -70, "sword": -80, "arm2": 120},
		"run": {"lean": 22, "arm": 60, "sword": 80, "arm2": 150, "hair": 5},
		"run2": {"lean": 21, "arm": 64, "sword": 84, "arm2": 145, "hair": 6},
		"dodge": {"lean": -20, "arm": 50, "sword": 60, "arm2": 150, "hair": 4},
		"hurt": {"lean": -18, "arm": 70, "sword": 90, "arm2": 150},
		"fallen": {"arm": 90, "sword": 150, "arm2": 160},
	}


func behind() -> void:
	var s := sin(f.t * 2.2) * 0.8
	# hair drifting up and back, as if under water
	for i in 3:
		var r := h(-1.6 - i * 0.6, -2.4 + i * 0.9)
		ribbon([r, r + Vector2(-2.6 - hf * 0.4, -1.8 + s * (0.6 + i * 0.2)), r + Vector2(-4.8 - hf * 0.8, -1.2 + s * (1.0 + i * 0.3))], "hair", 1.4, 0.5)
	# the coat tails, fading into the mist
	poly([b(-waist, 1.6), b(-waist - 1.6 - hf * 0.4, -4.6), b(-waist + 1.2, -3.4)], dk("coat", 0.15))


func torso() -> void:
	tail("wisp", waist + 0.2)
	trunk("coat")
	# the waistcoat and the cravat
	poly([b(0.6, 7.6), b(chest - 0.4, 7.2), b(waist - 0.2, 0.6), b(0.8, 0.8)], "tunic")
	poly([b(0.4, 8.6), b(2.4, 8.4), b(2.0, 6.2), b(1.0, 5.4)], "cravat")
	ddot(b(1.0, 4.0), 0.35, "chain2")
	ddot(b(1.1, 2.6), 0.35, "chain2")
	# a chain across the chest, shoulder to hip
	var pts: Array = []
	for i in 7:
		pts.append(b(lerpf(-chest + 0.2, waist, i / 6.0), lerpf(7.6, 1.0, i / 6.0)))
	chain(pts, 0.8)


func face() -> void:
	skull()
	# hollow eyes and a mouth open in a moan
	ddot(h(1.6, -0.4), 0.9, "eye")
	ddot(h(2.2, 1.7), 0.6, "eye")
	dln(h(0.6, -1.4), h(2.6, -1.2), dk("skin", 0.3), 0.5)
	# hair swept back off the brow, and sideburns
	poly([h(-3.2, 0.4), h(-3.4, -1.8), h(-1.8, -3.4), h(1.0, -3.4), h(2.6, -2.4), h(0.6, -2.2), h(-1.0, -1.0), h(-1.4, 1.2)], "hair")
	dln(h(-0.6, -0.4), h(-0.4, 1.4), "hair", 0.7)


## The length of chain he swings, a padlock on the end: hanging from the fist, swung out
## (pose key "lash", aimed by "aim" or "wang") or wound round the foe ("wrap").
func weapon() -> void:
	var pts: Array = []
	if p.has("wrap"):
		var T: Vector2 = p["wrap"]
		for i in 13:
			var k := i / 12.0
			pts.append(hand.lerp(T, k) + Vector2(0, sin(k * PI) * 1.6))
		chain(pts, 1.1)
		for k in 2:
			var cc := T + Vector2(0, -1.4 + k * 2.6)
			var prev := cc + Vector2(3.4, 0)
			for i in range(1, 11):
				var q := cc + Vector2(cos(i * TAU / 10.0) * 3.4, sin(i * TAU / 10.0) * 1.0)
				ln(prev, q, "chain2", 0.8)
				prev = q
		f._tip = f._tp(T)
		return
	var lash := clampf(float(p.get("lash", 0.0)), 0.0, 1.0)
	if lash < 0.12:
		var s := sin(f.t * 2.0) * 0.4
		pts = [hand, hand + Vector2(0.8, 2.6), hand + Vector2(0.6, 5.2), hand + Vector2(-0.4 - hf * 0.3, 7.6 + s)]
	else:
		var wd := Vector2.from_angle(deg_to_rad(float(p.get("wang", 0.0))))
		if p.has("aim"):
			wd = (Vector2(p["aim"]) - hand).normalized()
		var hd := sw.slerp(wd, 0.8) if lash > 0.5 else sw
		var length := lerpf(10.0, float(p.get("wlen", 34.0)), lash)
		if p.has("aim"):
			length = lerpf(10.0, (Vector2(p["aim"]) - hand).length(), lash)
		pts = f._whip_pts(hand, hd, wd, length, lash, (1.0 - lash) * 3.2)
	chain(pts, 1.1)
	var q: Vector2 = pts[pts.size() - 1]
	padlock(q)
	if p.get("crack", false) and not mono:
		f._star(f._tp(q), 4.0, Color(0.8, 1.0, 1.0, col.a))
	f._tip = f._tp(q)


## Links of chain along pts: a dark line, with a bright link at every point and between.
func chain(pts: Array, w: float) -> void:
	for i in pts.size() - 1:
		ln(pts[i], pts[i + 1], "chain2", w)
	if mono:
		return
	for i in pts.size() - 1:
		var u: Vector2 = pts[i]
		var v: Vector2 = pts[i + 1]
		ddot(u, w * 0.6, "chain")
		ddot(u.lerp(v, 0.5), w * 0.45, "chain2")


## The padlock hanging from the end of the chain at q.
func padlock(q: Vector2) -> void:
	dot(q, 0.8, "chain2")
	poly([q + Vector2(-1.3, 0.6), q + Vector2(1.3, 0.6), q + Vector2(1.3, 3.0), q + Vector2(-1.3, 3.0)], "lock")
	ddot(q + Vector2(0, 1.7), 0.4, Color(0.1, 0.1, 0.1))
	dln(q + Vector2(-1.3, 0.8), q + Vector2(1.3, 0.8), dk("lock", -0.3), 0.4)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var q: Variant = dk("coat", 0.15) if rear else "coat"
	ln(from, to, q, arm_w)
	ln(from.lerp(to, 0.82), from.lerp(to, 0.95), "chain2", arm_w + 0.5)  # the shackle
	dot(to, 1.3, dk("skin", 0.15) if rear else "skin")
