extends "res://scripts/characters/character.gd"
## The mirror knight: a dullahan like Sir Averil (no head, a ghost-light burning up out of the
## gorget), but his plate is polished to mirrors. It is cut in facets, each catching the light in
## its turn, over a night-blue cape; a round mirror for a shield and a great crescent axe.
## Pose keys: "guard" (0 to 1) brings the mirror round in front (CRITS "block" uses it),
## "shine" (0 to 1) lights the whole harness up.


func _init() -> void:
	arm_w = 3.1
	leg_w = 3.2
	waist = 3.3
	chest = 4.5
	arm2_rest = 60


func poses() -> Dictionary:
	return {
		"idle": {"lean": 2, "crouch": 1, "stance": 6, "arm": 62, "sword": -62, "arm2": 48},
		"ready": {"lean": 8, "crouch": 3, "stance": 9, "arm": 24, "sword": -52, "arm2": 30},
		"run": {"lean": 22, "arm": 112, "sword": -70, "arm2": 26, "guard": 0.6},
		"run2": {"lean": 20, "arm": 106, "sword": -66, "arm2": 26, "guard": 0.6},
		"windup": {"lean": -8, "arm": -120, "sword": -140, "arm2": 30},
		"slash": {"lean": 26, "arm": 30, "sword": 44, "arm2": 130},
		"lowwind": {"arm": 112, "sword": 146, "arm2": 30},
		"slash_up": {"arm": -44, "sword": -62, "arm2": 125},
		"thrust_wind": {"arm": 168, "sword": 0, "arm2": 30},
		"thrust": {"arm": 4, "sword": 0, "arm2": 125},
		"charge": {"arm": 120, "sword": -50, "guard": 1.0},
		"crit_dash": {"lean": 34, "arm": 140, "sword": -40, "guard": 1.0},
		"crit_ready": {"lean": -2, "crouch": 0, "stance": 6, "arm": -62, "sword": -88, "arm2": 36, "shine": 0.6},
		"jump": {"arm": -100, "sword": -120, "arm2": 30},
		"dodge": {"arm": 90, "sword": 30, "guard": 1.0},
		"hurt": {"arm": 70, "sword": 20, "arm2": 130},
		"fallen": {"arm": 80, "sword": 10, "arm2": 150},
	}


## One facet of polished plate: a mirror, so its light changes as it moves. "i" is its place in
## the order the glints run round him.
func facet(pts: Array, i: float) -> void:
	var g := pow(maxf(0.0, sin(f.t * 1.9 - i * 0.75)), 6.0)
	var k := fposmod(i * 0.618, 1.0) * 0.9
	var q: Color = f.pal["plate2"].lerp(f.pal["plate"], k)
	if fposmod(i, 3.0) == 1.0:
		q = f.pal["sky"]
	dpoly(pts, q.lerp(Color(1, 1, 1), clampf(g * 0.9 + float(p.get("shine", 0.0)) * 0.8, 0.0, 1.0)))


## A limb of plate from u to v: dark edge, bright middle, a line of light down it.
func plate(u: Vector2, v: Vector2, w: float, i: float, s: float) -> void:
	ln(u, v, dk("plate2", s), w)
	var n := (v - u).orthogonal().normalized() * w * 0.16
	var g := pow(maxf(0.0, sin(f.t * 1.9 - i * 0.75)), 6.0)
	var q: Color = f.pal["plate"]
	dln(u.lerp(v, 0.08) - n, v - n, q.darkened(s).lerp(Color(1, 1, 1), clampf(g + float(p.get("shine", 0.0)), 0.0, 1.0)), w * 0.5)
	dln(u.lerp(v, 0.2) - n * 1.6, v.lerp(u, 0.25) - n * 1.6, dk("glint", s), 0.6)


## The round mirror on his arm: a silver rim, and the sky and the ground in the glass.
func shield(at: Vector2, r: float) -> void:
	dot(at, r + 0.9, "rim")
	ddot(at, r, "sky")
	var pts: Array = []
	for i in 9:
		pts.append(at + Vector2.from_angle(PI * i / 8.0 + 0.25) * r)
	dpoly(pts, "plate2")
	var s := fposmod(f.t * 0.45, 2.2) - 0.6  # the light going across it
	var x := clampf(lerpf(-r, r, s), -r * 0.75, r * 0.75)
	var h2 := sqrt(maxf(0.0, r * r - x * x)) * 0.9
	dln(at + Vector2(x + r * 0.2, -h2 * 0.8), at + Vector2(x - r * 0.2, h2 * 0.8), "glint", 1.4)
	dln(at + Vector2(-r * 0.6, -r * 0.35), at + Vector2(-r * 0.1, -r * 0.75), "glint", 0.9)
	var sh2 := float(p.get("shine", 0.0))
	if sh2 > 0.0:
		ddot(at, r, Color(1, 1, 1, sh2 * 0.7))


func behind() -> void:
	var s := sin(f.t * 2.2) * 0.6
	poly([b(-chest + 2.0, 9.0), b(-chest - 1.0, 7.0), b(-chest - 2.4 - hf * 0.6, 0.0), Vector2(hip.x - 8.0 - hf * 1.3 + s, -1.6), Vector2(hip.x - 5.0 - hf * 0.9, -2.8), Vector2(hip.x - 2.6 - hf * 0.6 - s, -1.0), b(0.0, 1.0)], "coat")
	dln(b(-chest - 0.4, 6.0), Vector2(hip.x - 5.6 - hf * 1.0, -4.0), dk("coat", -0.2), 1.0)
	if float(p.get("guard", 0.0)) < 0.5:
		shield(back + Vector2(-0.4, 0.6), 4.6)


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var s := 0.28 if rear else 0.0
	plate(hip, k, leg_w + 0.4, 5.0 if rear else 7.0, s)
	plate(k, ft + Vector2(0, -1), leg_w + 0.1, 6.0 if rear else 8.0, s)
	dot(k + Vector2(0.4, 0), 2.0, dk("rim", s))
	ddot(k + Vector2(0.8, -0.5), 0.8, dk("glint", s))
	shoe(k, ft, rear, "plate2")


func torso() -> void:
	trunk("plate2")
	# the breastplate, cut like a gem about one point
	var c0 := b(1.2, 5.0)
	var ring := [b(-chest + 0.5, 7.6), b(-1.0, 8.6), b(chest - 1.0, 8.4), b(chest - 0.2, 6.4), b(waist + 0.3, 3.0), b(1.2, 1.4), b(-waist + 0.4, 2.6)]
	for i in ring.size():
		facet([c0, ring[i], ring[(i + 1) % ring.size()]], i)
	# the tassets, flaring at the hip
	poly([b(-waist - 0.3, 1.2), b(waist + 0.3, 1.2), b(waist + 1.8, -3.4), b(0.6, -2.2), b(-waist - 1.6, -3.4)], "plate2")
	facet([b(-waist, 0.8), b(-0.2, 0.8), b(0.2, -2.0), b(-waist - 1.0, -2.8)], 4)
	facet([b(0.2, 0.8), b(waist, 0.8), b(waist + 1.2, -2.8), b(0.8, -2.0)], 9)
	ln(b(-waist - 0.2, 1.2), b(waist + 0.3, 1.2), "belt", 1.2)
	ddot(b(1.4, 1.2), 0.9, "gem")


## No head: the open collar of the gorget, dark inside, and the ghost-light burning in it.
func face() -> void:
	var g := b(0.2, 9.4)
	poly([g - fwd * 3.0, g + fwd * 3.2, g + fwd * 2.7 + up * 2.2, g - fwd * 2.7 + up * 2.2], "tunic2")
	dln(g - fwd * 2.6 + up * 0.3, g + fwd * 2.8 + up * 0.3, "rim", 0.8)
	dln(g - fwd * 2.1 + up * 2.0, g + fwd * 2.2 + up * 2.0, Color(0.05, 0.06, 0.12), 1.2)
	f._wisp(g + up * 2.4, up, hf, col, mono, 1.15)
	f._eye = f._tp(g + up * 4.0)


## A broad crescent of mirror on a long dark haft, a spike behind it.
func weapon() -> void:
	var up := -1.0 if p.get("upflip", false) else 1.0
	var n := Vector2(-sw.y, sw.x) * up  # the cutting side (turned round on the upswing, so the edge leads)
	ln(hand - sw * 4.6, hand + sw * 14.6, "grip", 1.7)
	dot(hand - sw * 5.0, 1.2, "rim")
	var t := hand + sw * 11.6
	poly([t - sw * 1.7 + n * 0.6, t + sw * 1.7 + n * 0.6, t + sw * 3.6 + n * 3.0, t + sw * 5.4 + n * 4.2, t + sw * 3.0 + n * 6.4, t + n * 7.2, t - sw * 3.0 + n * 6.4, t - sw * 5.4 + n * 4.2, t - sw * 3.6 + n * 3.0], "blade")
	poly([t - sw * 1.4 - n * 0.6, t + sw * 1.4 - n * 0.6, t - n * 4.0], "blade")
	dpoly([t - sw * 0.9 + n * 1.0, t + sw * 0.9 + n * 1.0, t + sw * 2.4 + n * 4.2, t - sw * 2.4 + n * 4.2], "sky")
	dln(t + sw * 1.6 + n * 1.6, t - sw * 1.8 + n * 4.6, "glint", 0.8)
	dln(t + sw * 5.0 + n * 4.3, t + sw * 2.6 + n * 6.2, "blade_hi", 0.7)
	dln(t + sw * 2.6 + n * 6.2, t - sw * 2.6 + n * 6.2, "blade_hi", 0.9)
	dln(t - sw * 2.6 + n * 6.2, t - sw * 5.0 + n * 4.3, "blade_hi", 0.7)
	f._tip = tp(t + n * 5.0)
	var e := int(p.get("echo", 0))
	if e > 0 and not mono:
		for i in range(1, e + 1):
			var v := sw.rotated(-i * 0.3 * up)
			ln(hand + v * 7.0, hand + v * 15.0, Color(0.85, 0.95, 1.0, 0.36 / i), 4.0)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var s := 0.28 if rear else 0.0
	plate(from, to, arm_w, 2.0 if rear else 10.0, s)
	# a big round pauldron, and the gauntlet
	dot(from + up * 0.1, 2.7, dk("plate2", s + 0.12))
	ddot(from + up * 0.3, 1.9, dk("sky", s + 0.1))
	ddot(from + up * 1.0 - fwd * 0.6, 0.8, dk("glint", s))
	dot(to, 1.9, dk("plate2", s))


func front() -> void:
	var g := float(p.get("guard", 0.0))
	if g >= 0.5:
		shield(b(5.0 + g, 5.0), 5.0)
