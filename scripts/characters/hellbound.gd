extends "res://scripts/characters/character.gd"
## The hellbound: a man burnt black, wrapped head to foot in hellfire that never goes out.
## Embers glow through the cracks in his skin, and his eyes are two white coals. Iron
## shackles on both wrists: the chain on his front hand is his weapon, ending in a hook; the
## one on his rear hand sags to the ground and runs down into a glowing crack, binding him
## to the Underworld. The chain is drawn like the ghost's (ghost.gd), so a whip's poses work.
##
## Pose keys: "blaze" (0 to 1, the fire roars up higher and brighter), and the whip's "lash",
## "wang", "aim", "wlen", "wrap" and "crack" for the front chain.


func _init() -> void:
	arm_w = 2.4
	leg_w = 2.6
	waist = 2.6
	chest = 3.4
	arm2_rest = 120


func poses() -> Dictionary:
	return {
		"idle": {"lean": 6, "crouch": 1, "stance": 4, "arm": 70, "sword": 70, "arm2": 120},
		"ready": {"lean": 12, "crouch": 2, "stance": 6, "arm": 40, "sword": 40, "arm2": 130},
		"crit_ready": {"lean": -6, "crouch": 0, "stance": 4, "arm": -70, "sword": -80, "arm2": 130, "blaze": 1.0},
		"run": {"lean": 22, "arm": 60, "sword": 80, "arm2": 150},
		"run2": {"lean": 21, "arm": 64, "sword": 84, "arm2": 145},
		"dodge": {"lean": -20, "arm": 50, "sword": 60, "arm2": 150},
		"hurt": {"lean": -18, "arm": 70, "sword": 90, "arm2": 150},
		"fallen": {"arm": 90, "sword": 150, "arm2": 160},
	}


## A flame licking up from u, h px tall, its tip swaying with the time; "ph" staggers them.
func flame(u: Vector2, w: float, hgt: float, ph: float, c0: Color) -> void:
	if mono:
		return
	var s := sin(f.t * 9.0 + ph) * 1.2
	var k := fmod(f.t * 2.4 + ph * 0.37, 1.0)
	var tall_h := hgt * (0.75 + 0.25 * sin(f.t * 7.0 + ph * 1.3))
	dpoly([u + Vector2(-w, 0.6), u + Vector2(w, 0.6), u + Vector2(w * 0.4 + s * 0.4, -tall_h * 0.55), u + Vector2(s - hf * 0.3, -tall_h)],
		Color(c0.r, c0.g, c0.b, c0.a * (1.0 - k * 0.3)))


## The fire behind him, and the rear chain dragging down into the ground.
func behind() -> void:
	var bl := clampf(float(p.get("blaze", 0.0)), 0.0, 1.0)
	if not mono:
		var outer := Color(0.85, 0.2, 0.05, 0.75)
		var mid := Color(1.0, 0.5, 0.1, 0.85)
		for i in 7:
			var u := b(lerpf(-chest - 1.0, chest, i / 6.0), 2.0 + (i % 3) * 3.0)
			flame(u, 2.4, 9.0 + bl * 8.0 + (i % 2) * 3.0, i * 1.7, outer)
		for i in 4:
			flame(h(-2.0 + i * 1.4, -2.0), 2.0, 7.0 + bl * 6.0 + i % 2 * 2.0, i * 2.3 + 0.5, mid)
	# the chain from the rear shackle, sagging down into the crack it comes out of
	var g := Vector2(back.x - 9.0, 0.0)
	var pts: Array = []
	for i in 9:
		var k := i / 8.0
		pts.append(back.lerp(g, k) + Vector2(sin(f.t * 2.0) * 0.6 * k, sin(k * PI) * 2.4))
	chain(pts, 1.0)
	if not mono:
		dln(g + Vector2(-3.0, 0.0), g + Vector2(3.0, 0.0), Color(1.0, 0.55, 0.1), 1.2)
		dln(g + Vector2(-1.6, 0.0), g + Vector2(1.6, 0.0), Color(1.0, 0.9, 0.5), 0.6)
		flame(g, 1.6, 5.0 + bl * 3.0, 4.0, Color(1.0, 0.4, 0.08, 0.8))


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var q: Variant = dk("char", 0.25) if rear else "char"
	ln(hip, k, q, leg_w)
	ln(k, ft + Vector2(0.4, -1.2), q, leg_w - 0.3)
	poly([ft + Vector2(-1.2, -1.8), ft + Vector2(1.0, -1.6), ft + Vector2(2.8, 0.2), ft + Vector2(-1.2, 0.2)], q)
	if not rear:
		dln(hip.lerp(k, 0.4), k + Vector2(0.4, 0.4), "ember", 0.5)
		dln(k, k.lerp(ft, 0.5) + Vector2(0.4, 0), "ember", 0.4)
	flame(ft + Vector2(0.6, -0.6), 1.6, 4.0, 3.1 if rear else 5.3, Color(1.0, 0.45, 0.1, 0.8))


func torso() -> void:
	trunk("char")
	# a loincloth of burnt rags
	poly([b(-waist - 0.4, 1.0), b(waist + 0.6, 1.0), b(waist + 0.2, -3.4), b(1.0, -2.0), b(-0.6, -3.8), b(-waist - 0.2, -2.0)], "rag")
	# embers glowing through the cracks in his skin
	dln(b(-0.4, 7.0), b(0.8, 4.6), "ember", 0.6)
	dln(b(0.8, 4.6), b(0.0, 2.4), "ember", 0.6)
	dln(b(0.8, 4.6), b(2.4, 3.8), "ember", 0.5)
	dln(b(-1.8, 6.0), b(-2.4, 3.4), "ember", 0.5)
	ddot(b(1.2, 6.2), 0.5, "ember2")


func face() -> void:
	skull()
	# a crown of fire for hair
	for i in 4:
		var r := h(-2.2 + i * 1.2, -2.6 + absf(i - 1.5) * 0.4)
		var s := sin(f.t * 8.0 + i * 1.9) * 0.8
		poly([r + Vector2(-1.2, 0.6), r + Vector2(1.2, 0.6), r + Vector2(-1.0 - hf * 0.4 + s, -3.6 - (i % 2) * 1.2)], "fire")
	dln(h(-2.6, -2.2), h(2.4, -2.4), "fire2", 0.8)
	# white-hot eyes, a mouth of embers
	ddot(h(1.7, -0.4), 0.8, "eyes")
	ddot(h(0.1, -0.5), 0.6, dk("eyes", 0.2))
	dln(h(0.8, 1.6), h(2.8, 1.4), "ember", 0.6)
	dln(h(-1.4, 0.2), h(-0.6, 1.8), "ember", 0.4)


## The front chain, a hook on its end: hanging from the fist, swung out (pose key "lash",
## aimed by "aim" or "wang") or wound round the foe ("wrap"), as the ghost's.
func weapon() -> void:
	var pts: Array = []
	var bl := clampf(float(p.get("blaze", 0.0)), 0.0, 1.0)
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
		_chain_fire(pts, bl)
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
	_chain_fire(pts, bl)
	var q: Vector2 = pts[pts.size() - 1]
	var qd := (q - (pts[pts.size() - 2] as Vector2)).normalized()
	hook(q, qd)
	if p.get("crack", false) and not mono:
		f._star(f._tp(q), 4.0, Color(1.0, 0.85, 0.5, col.a))
	f._tip = f._tp(q)


## Flames running along the chain, more of them in a blaze.
func _chain_fire(pts: Array, bl: float) -> void:
	if mono:
		return
	var step := 2 if bl > 0.5 else 3
	for i in range(1, pts.size(), step):
		flame(pts[i], 1.0, 2.6 + bl * 2.4, i * 1.3, Color(1.0, 0.5, 0.1, 0.7))


## An iron hook at q, the chain running into it along d.
func hook(q: Vector2, d: Vector2) -> void:
	var n := d.orthogonal()
	if n.y < 0.0:
		n = -n
	dot(q, 0.9, "chain2")
	ln(q, q + d * 2.4, "iron", 1.1)
	ln(q + d * 2.4, q + d * 2.6 + n * 2.0, "iron", 1.0)
	ln(q + d * 2.6 + n * 2.0, q + d * 1.2 + n * 2.6, "iron", 0.8)
	dln(q + d * 0.6, q + d * 2.2, dk("iron", -0.4), 0.4)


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


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var q: Variant = dk("char", 0.25) if rear else "char"
	ln(from, to, q, arm_w)
	if not rear:
		dln(from.lerp(to, 0.2), from.lerp(to, 0.6), "ember", 0.5)
	ln(from.lerp(to, 0.78), from.lerp(to, 0.95), "iron", arm_w + 0.6)  # the shackle
	dot(to, 1.3, q)


## Flames licking up over the front of him.
func front() -> void:
	var bl := clampf(float(p.get("blaze", 0.0)), 0.0, 1.0)
	var c0 := Color(1.0, 0.6, 0.15, 0.55 + bl * 0.2)
	flame(b(chest - 0.4, 4.0), 1.4, 5.0 + bl * 4.0, 0.9, c0)
	flame(b(-0.6, 1.0), 1.6, 6.0 + bl * 4.0, 2.7, c0)
	flame(hand + Vector2(0, -0.6), 1.0, 3.6 + bl * 3.0, 6.1, Color(1.0, 0.75, 0.3, 0.7))
	flame(b(0.4, -4.0), 1.2, 4.0, 4.4, Color(1.0, 0.45, 0.1, 0.5))
