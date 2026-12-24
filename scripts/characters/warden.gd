extends "res://scripts/characters/character.gd"
## The warden of a grim old prison: a thickset, grey-moustached man in a long slate coat with
## two rows of brass buttons, a peaked cap with a badge, black gloves and boots, and a great
## ring of keys at his belt. He fights with a length of heavy chain that ends in an open iron
## cuff. The chain is drawn like the ghost's and the hellbound's (ghost.gd), so a whip's poses
## work: "lash", "wang", "aim", "wlen", "wrap" and "crack".


func _init() -> void:
	arm_w = 2.7
	leg_w = 2.8
	waist = 3.2
	chest = 3.6
	arm2_rest = 105


func poses() -> Dictionary:
	return {
		"idle": {"lean": 4, "crouch": 1, "stance": 5, "arm": 66, "sword": 70, "arm2": 105},
		"ready": {"lean": 10, "crouch": 2, "stance": 7, "arm": 40, "sword": 40, "arm2": 120},
		"crit_ready": {"lean": -4, "crouch": 1, "stance": 6, "arm": -70, "sword": -80, "arm2": 120},
		"run": {"lean": 22, "arm": 60, "sword": 80, "arm2": 150},
		"run2": {"lean": 21, "arm": 64, "sword": 84, "arm2": 145},
		"dodge": {"lean": -18, "arm": 50, "sword": 60, "arm2": 150},
		"hurt": {"lean": -18, "arm": 70, "sword": 90, "arm2": 150},
		"fallen": {"arm": 90, "sword": 150, "arm2": 160},
	}


func behind() -> void:
	# the coat's skirts behind the legs
	poly([b(-waist, 1.0), b(-waist - 1.8 - hf * 0.4, -7.0), b(0.0, -7.0), b(0.0, 0.0)], dk("coat", 0.18))


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var s := 0.2 if rear else 0.0
	ln(hip, k, dk("pants", s), leg_w + 0.2)
	ln(k, ft + Vector2(0, -1), dk("pants", s), leg_w)
	ln(k.lerp(ft, 0.4), ft + Vector2(0, -1), dk("boots", s), leg_w + 0.4)  # boots to the shin
	shoe(k, ft, rear, "boots")


func torso() -> void:
	trunk("coat")
	# the coat's front skirt, to the knee
	poly([b(-0.4, 1.0), b(waist + 0.4, 1.0), b(waist + 1.4 + hf * 0.1, -7.0), b(-0.2, -7.0)], "coat")
	dln(b(0.8, 8.0), b(1.0, -6.8), dk("coat", 0.3), 0.5)
	for i in 4:
		ddot(b(0.0, 7.2 - i * 1.8), 0.45, "gold")
		ddot(b(2.2, 7.0 - i * 1.8), 0.45, "gold")
	# the belt, and the ring of keys hanging from it
	ln(b(-waist - 0.1, 1.2), b(waist + 0.1, 1.4), "belt", 1.4)
	ddot(b(1.2, 1.3), 0.6, "gold")
	var kr := b(-1.0, -0.6)
	var prev := kr + Vector2(1.4, 0)
	for i in range(1, 9):
		var q := kr + Vector2(cos(i * TAU / 8.0) * 1.4, sin(i * TAU / 8.0) * 1.4)
		ln(prev, q, "brass", 0.5)
		prev = q
	var sw2 := sin(f.t * 3.0) * 0.4
	for i in 3:
		var a := deg_to_rad(70.0 + i * 25.0)
		var top := kr + Vector2(cos(a), sin(a)) * 1.4
		var end := top + Vector2(cos(a) * 0.6 + sw2 * 0.3, 2.6)
		ln(top, end, "brass", 0.5)
		dln(end, end + Vector2(0.6, 0), "brass", 0.5)
	# the collar, standing up
	poly([b(-chest + 0.6, 8.4), b(chest - 0.6, 8.4), b(chest - 0.8, 9.6), b(-chest + 0.8, 9.6)], dk("coat", 0.25))


func face() -> void:
	ln(b(0.2, 8.0), head, "skin", 2.4)
	dot(h(0, 0), 3.1, "skin")
	# a hard eye under a heavy brow, a big grey moustache, jowls
	eye()
	dln(h(0.8, -1.4), h(2.8, -1.0), "hair", 0.7)
	poly([h(1.4, 1.2), h(3.6, 1.0), h(3.8, 2.2), h(2.6, 1.8), h(1.6, 2.4)], "hair")
	dln(h(0.4, 2.4), h(1.6, 3.0), dk("skin", 0.25), 0.5)
	poly([h(-3.2, 1.2), h(-3.2, -0.8), h(-1.6, -0.6), h(-1.4, 1.4)], "hair")  # grey at the temple
	# the peaked cap, a badge on the band
	poly([h(-3.6, -1.0), h(-3.2, -3.4), h(-0.4, -4.4), h(2.6, -4.0), h(3.2, -2.2), h(-1.0, -1.6)], "cap")
	poly([h(0.8, -1.8), h(3.2, -2.2), h(4.8, -1.2), h(2.4, -1.0)], dk("cap", 0.4))  # the peak
	dln(h(-3.4, -1.6), h(3.0, -2.2), dk("cap", 0.3), 0.6)
	ddot(h(1.2, -3.0), 0.55, "gold")


## The chain, an open iron cuff on its end: hanging from the fist, swung out (pose key "lash",
## aimed by "aim" or "wang") or wound round the foe ("wrap"), as the ghost's.
func weapon() -> void:
	var pts: Array = []
	if p.has("wrap"):
		var T: Vector2 = p["wrap"]
		for i in 13:
			var k := i / 12.0
			pts.append(hand.lerp(T, k) + Vector2(0, sin(k * PI) * 1.6))
		chain(pts, 1.2)
		for k in 3:
			var cc := T + Vector2(0, -2.4 + k * 2.4)
			var prev := cc + Vector2(3.4, 0)
			for i in range(1, 11):
				var q := cc + Vector2(cos(i * TAU / 10.0) * 3.4, sin(i * TAU / 10.0) * 1.0)
				ln(prev, q, "chain2", 0.9)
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
	chain(pts, 1.2)
	var q: Vector2 = pts[pts.size() - 1]
	cuff(q, (q - (pts[pts.size() - 2] as Vector2)).normalized())
	if p.get("crack", false) and not mono:
		f._star(f._tp(q), 4.0, Color(1.0, 1.0, 0.9, col.a))
	f._tip = f._tp(q)


## Links of chain along pts, as the ghost's: a dark line, a bright link at every point.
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


## The open iron cuff at the end of the chain at q, hanging along d.
func cuff(q: Vector2, d: Vector2) -> void:
	dot(q, 0.8, "chain2")
	var c0 := q + d * 2.0
	var prev := c0 + d.rotated(deg_to_rad(200.0)) * 1.8
	for i in range(1, 9):
		var nq := c0 + d.rotated(deg_to_rad(200.0 + i * 37.0)) * 1.8
		ln(prev, nq, "iron", 0.9)
		prev = nq
	ddot(c0 + d * 1.6, 0.5, "iron")  # the lock


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var s := 0.15 if rear else 0.0
	ln(from, to, dk("coat", s), arm_w)
	ln(from.lerp(to, 0.8), from.lerp(to, 0.88), dk("coat", s + 0.3), arm_w + 0.3)  # the cuff
	dot(to, 1.6, dk("glove", s))
