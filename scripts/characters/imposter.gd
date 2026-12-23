extends "res://scripts/characters/character.gd"
## The imposter: something out of the deep places wearing the shape of a person, not quite well
## enough. A tall, gaunt figure in a long hooded robe of dusk grey; under the hood a smooth pale
## mask with two violet-lit eye holes and nothing else. Its sleeves end in bunches of tentacles,
## and more of them writhe out from under the hem where feet should be. The front sleeve's
## longest tentacle is its weapon, swung like a whip (as the warden's chain is), so a whip's
## poses work: "lash", "wang", "aim", "wlen", "wrap" and "crack". This shape is seldom seen:
## Mimic takes the foe's as the battle starts (see _b15_shift in crits.gd).
##
## Pose keys: "unmask" (0 to 1, the mask lifts away from what is underneath: a ring of teeth
## round a dark hole, and a cluster of small eyes), "spread" (0 to 1, tentacles burst out from
## under the robe and splay round it).


func _init() -> void:
	arm_w = 1.9
	leg_w = 2.2
	waist = 2.5
	chest = 3.0
	arm_len = 6.4
	arm2_rest = 100
	K = 1.1
	tall = 3.0


func poses() -> Dictionary:
	return {
		"idle": {"lean": 6, "crouch": 0, "stance": 3, "arm": 80, "sword": 90, "arm2": 100},
		"ready": {"lean": 12, "crouch": 1, "stance": 5, "arm": 40, "sword": 30, "arm2": 110},
		"crit_ready": {"lean": -2, "crouch": 0, "stance": 4, "arm": -40, "sword": -60, "arm2": 130, "spread": 0.4},
		"run": {"lean": 18, "arm": 100, "sword": 150, "arm2": 140, "hair": 4},
		"run2": {"lean": 17, "arm": 104, "sword": 155, "arm2": 135, "hair": 5},
		"dodge": {"lean": -20, "arm": 60, "sword": 90, "arm2": 150, "hair": 4},
		"hurt": {"lean": -20, "arm": 80, "sword": 120, "arm2": 150},
		"fallen": {"arm": 90, "sword": 150, "arm2": 160},
	}


## Points along a writhing tentacle from root, "length" long in n steps, heading along dir and
## curling by "bend" radians towards its tip; "wave" is how much it squirms, "ph" its phase.
func curl_pts(root: Vector2, dir: Vector2, length: float, n: int, wave: float, ph: float, bend := 0.0) -> Array:
	var pts := [root]
	var q := root
	for i in n:
		var u := float(i + 1) / n
		var d := dir.rotated(bend * u + sin(f.t * 3.0 + ph - u * 4.0) * wave * u)
		q += d * length / n
		pts.append(q)
	return pts


## A tentacle through pts, w0 thick at the root and w1 at the tip, a row of suckers under it.
func tentacle(pts: Array, w0: float, w1: float, k: Variant, suckers := true) -> void:
	var n := pts.size() - 1
	for i in n:
		ln(pts[i], pts[i + 1], k, lerpf(w0, w1, float(i) / maxf(1.0, n - 1.0)))
	if suckers and not mono:
		for i in range(1, n):
			var d: Vector2 = (pts[i + 1] - pts[i]).normalized()
			ddot(pts[i] + Vector2(-d.y, d.x) * lerpf(w0, w1, float(i) / n) * 0.35, 0.32, "sucker")


## The back of the hood and robe, and the tentacles under the hem (splayed out by "spread").
func behind() -> void:
	poly([h(-1.6, -3.8), h(-4.0, -1.0), b(-chest - 1.2 - hf * 0.4, 6.0), b(-chest - 0.4, 8.6)], dk("robe", 0.2))
	var sp := clampf(float(p.get("spread", 0.0)), 0.0, 1.0)
	for i in 5:
		var x := lerpf(-4.0, 5.0, i / 4.0) + hip.x
		var root := Vector2(x, -1.6)
		var out := Vector2(1.0 if i >= 2 else -1.0, 0.0)
		var dir := (out + Vector2(0, 0.6)).normalized().lerp(Vector2(out.x * 0.6, -1.0).normalized(), sp).normalized()
		var length := lerpf(4.0 + (i % 2) * 1.5, 16.0 + (i % 3) * 3.0, sp)
		var pts := curl_pts(root, dir, length, 6, 0.5 + sp * 0.4, i * 1.7, -out.x * (0.6 + sp * 0.8))
		tentacle(pts, 1.5 + sp * 0.6, 0.5, "tent2" if i % 2 == 0 else "tent", sp > 0.3)


## No feet show: the robe reaches the ground.
func leg(_k: Vector2, _ft: Vector2, _rear: bool) -> void:
	pass


## The robe: to the ground, a cord at the waist, the hood's edge about the shoulders.
func torso() -> void:
	skirt("robe", 0.3)
	trunk("robe")
	dln(b(chest - 0.6, 7.6), b(waist + 0.6, -1.0), dk("robe", 0.25), 0.6)
	dln(b(-0.6, 6.0), Vector2(hip.x + 0.4, -1.0), dk("robe", 0.2), 0.5)
	ln(b(-waist - 0.1, 0.8), b(waist + 0.1, 1.0), "robe2", 1.0)
	dln(b(waist - 0.4, 0.9), b(waist + 0.6, -2.6 + sin(f.t * 2.0) * 0.3), "robe2", 0.6)
	poly([b(-chest - 0.4, 7.4), b(chest + 0.2, 7.6), b(chest - 0.4, 9.2), b(-chest + 0.2, 9.4)], "robe2")


## The hood, the dark under it, and the mask; lifted away, what the mask was hiding.
func face() -> void:
	var um := clampf(float(p.get("unmask", 0.0)), 0.0, 1.0)
	ln(b(0.2, 8.0), head, "robe2", 2.2)
	poly([h(-3.6, 2.6), h(-4.2, -0.8), h(-2.6, -3.9), h(0.6, -4.5), h(3.2, -3.0), h(4.0, -0.6), h(3.8, 2.8), h(0.4, 3.6)], "robe")
	poly([h(0.4, -2.8), h(3.4, -1.9), h(3.6, 2.4), h(0.6, 2.9)], "maw")
	if um > 0.15 and not mono:
		# a ring of teeth round a dark hole, and small eyes crowded above it, all lit
		var mc := h(2.4, 1.2)
		for i in 8:
			var a := TAU * i / 8.0
			var at := mc + Vector2(cos(a) * 0.9, sin(a) * 1.1)
			var to := mc + Vector2(cos(a) * 0.3, sin(a) * 0.4)
			var side := (to - at).orthogonal().normalized() * 0.32
			dpoly([at + side, at - side, at.lerp(to, 0.8)], "teeth")
		for q: Vector2 in [Vector2(1.4, -1.6), Vector2(2.6, -1.9), Vector2(3.2, -0.9), Vector2(1.9, -0.7), Vector2(1.1, -0.3)]:
			ddot(h(q.x, q.y), 0.42, "glow")
		dot(h(2.3, -1.2), 2.0, Color(0.75, 0.4, 1.0, 0.25 * um))
	# the mask: lifted up and away from the face as "unmask" grows
	var lift := up * um * 6.0 - fwd * um * 2.0
	var tilt := -um * 0.7
	var M := func(x: float, y: float) -> Vector2: return head + (Vector2(x, y).rotated(nod + tilt)) + lift
	poly([M.call(0.9, -2.5), M.call(3.0, -2.0), M.call(3.7, -0.2), M.call(3.4, 1.6), M.call(2.6, 2.7), M.call(1.1, 2.7)], "mask")
	dpoly([M.call(0.9, 1.4), M.call(3.2, 1.2), M.call(2.6, 2.7), M.call(1.1, 2.7)], "mask2")
	dln(M.call(3.5, -0.4), M.call(3.7, 0.6), "mask2", 0.5)
	var e: Vector2 = M.call(2.5, -0.5)
	if not mono:
		if p.get("squint", false):
			dln(e + Vector2(-0.6, 0), e + Vector2(0.6, 0.1), "maw", 0.5)
		else:
			ddot(e, 0.75, "maw")
			ddot(e, 0.45, "eye")
			dot(e, 1.4, Color(0.75, 0.45, 1.0, 0.25))
	f._eye = tp(e)


## A sleeve to the wrist, and a bunch of short tentacles hanging out of the cuff.
func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var k: Variant = dk("robe", 0.2) if rear else "robe"
	var d := (to - from).normalized()
	ln(from, to, k, arm_w)
	poly([to - d * 1.6 + d.orthogonal() * 1.3, to + d.orthogonal() * 1.7, to - d.orthogonal() * 1.7, to - d * 1.6 - d.orthogonal() * 1.3], k)
	var hang := (d + Vector2(0, 1.2)).normalized()
	for i in 3:
		if not rear and i == 1:
			continue  # the long one is the weapon
		var pts := curl_pts(to + d * 0.6, hang.rotated((i - 1) * 0.45), 3.2 + (i % 2) * 0.8, 4, 0.5, i * 2.1 + (3.0 if rear else 0.0), (i - 1) * 0.5)
		tentacle(pts, 0.9, 0.4, "tent2" if rear else "tent", false)


## The long tentacle from the front sleeve: hanging, lashed out like a whip, or wound round
## the foe ("wrap").
func weapon() -> void:
	var pts: Array = []
	if p.has("wrap"):
		var T: Vector2 = Vector2(p["wrap"]) / K
		for i in 13:
			var k := i / 12.0
			pts.append(hand.lerp(T, k) + Vector2(0, sin(k * PI) * 2.2 + sin(f.t * 6.0 + k * 8.0) * 0.4))
		tentacle(pts, 1.6, 1.0, "tent")
		for r in 2:
			var cc := T + Vector2(0, -1.6 + r * 3.0)
			var prev := cc + Vector2(3.6, 0)
			for i in range(1, 11):
				var q := cc + Vector2(cos(i * TAU / 10.0) * 3.6, sin(i * TAU / 10.0) * 1.1)
				ln(prev, q, "tent" if i > 5 else "tent2", 1.1)
				prev = q
		f._tip = tp(T)
		return
	var lash := clampf(float(p.get("lash", 0.0)), 0.0, 1.0)
	if lash < 0.12:
		pts = curl_pts(hand, Vector2(0.25, 1.0).normalized(), 8.0, 6, 0.5, 0.0, 0.8)
	else:
		var wd := Vector2.from_angle(deg_to_rad(float(p.get("wang", 0.0))))
		if p.has("aim"):
			wd = (Vector2(p["aim"]) / K - hand).normalized()
		var hd := sw.slerp(wd, 0.8) if lash > 0.5 else sw
		var length := lerpf(10.0, float(p.get("wlen", 30.0)), lash)
		if p.has("aim"):
			length = lerpf(10.0, (Vector2(p["aim"]) / K - hand).length(), lash)
		pts = f._whip_pts(hand, hd, wd, length, lash, (1.0 - lash) * 3.2)
	tentacle(pts, 1.6, 0.5, "tent")
	var q: Vector2 = pts[pts.size() - 1]
	if p.get("crack", false) and not mono:
		f._star(tp(q), 4.0, Color(0.85, 0.6, 1.0, col.a))
	f._tip = tp(q)
