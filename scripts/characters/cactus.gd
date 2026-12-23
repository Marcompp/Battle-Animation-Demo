extends "res://scripts/characters/character.gd"
## The cactus monster: a walking saguaro. A thick ribbed green column for a body, its rounded
## top the head, with a scowling little face and a pink flower on its crown; two arms that bend
## up at the elbow as a saguaro's do, and stubby root legs, like the mushroom monster's
## (mushroom.gd). Spines stand out all over it. It punches with its spiny fists, and shoots
## its spines.
##
## Pose keys: "swell" (0 to 1, it puffs up and the spines bristle out longer), "hug" (0 to 1,
## both arms wrapped forward round whoever is in front of it), "maw" (0 to 1, the mouth open).


func _init() -> void:
	arm_w = 3.0
	leg_w = 3.0
	waist = 4.2
	chest = 4.2
	arm_len = 6.0
	arm2_rest = -110
	shadow = 11.0


func poses() -> Dictionary:
	return {
		"idle": {"lean": 0, "crouch": 0, "stance": 4, "arm": -70, "arm2": -110},
		"ready": {"lean": 6, "crouch": 1, "stance": 6, "arm": -35, "arm2": -120},
		"run": {"lean": 16, "arm": -30, "arm2": -130},
		"run2": {"lean": 15, "arm": -45, "arm2": -115},
		"windup": {"lean": -12, "crouch": 2, "arm": -150, "arm2": -100},
		"slash": {"lean": 22, "crouch": 3, "stance": 9, "arm": 0, "ext": 2.0, "arm2": -130, "maw": 0.6},
		"lowwind": {"lean": 14, "crouch": 4, "arm": 120, "arm2": -110},
		"slash_up": {"lean": -4, "arm": -62, "ext": 1.5, "arm2": -120, "maw": 0.6},
		"thrust_wind": {"lean": -8, "arm": 170, "arm2": -110},
		"thrust": {"lean": 24, "stance": 10, "arm": 5, "ext": 2.5, "arm2": -120, "maw": 0.6},
		"crit_ready": {"lean": -4, "crouch": 1, "stance": 5, "arm": -95, "arm2": -88, "swell": 1.0, "maw": 0.8},
		"crit_dash": {"lean": 30, "arm": -20, "arm2": -140},
		"charge": {"lean": 30, "arm": -20, "arm2": -140},
		"hurt": {"lean": -18, "arm": -110, "arm2": -150, "squint": true},
		"dodge": {"lean": -22, "arm": -80, "arm2": -135},
		"jump": {"lean": -6, "arm": -80, "arm2": -110},
		"plunge": {"lean": 24, "arm": 20, "arm2": -150},
		"fallen": {"arm": 100, "arm2": 160, "squint": true},
	}


## Short legs: everything above the hips sits 3 lower than a man's; "hug" brings both hands
## round in front.
func _skeleton() -> void:
	super()
	var drop := Vector2(0, 3.0)
	hip += drop
	sh += drop
	head += drop
	hand += drop
	back += drop
	var crouch := float(p["crouch"])
	fk = (hip + ff) * 0.5 + Vector2(1.0 + crouch * 0.4, 0)
	bk = (hip + bf) * 0.5 + Vector2(0.4 + crouch * 0.2, 0)
	var hg := clampf(float(p.get("hug", 0.0)), 0.0, 1.0)
	if hg > 0.0:
		hand = hand.lerp(b(chest + 6.4, 4.6), hg)
		back = back.lerp(b(chest + 5.6, 5.6), hg)


func sw_() -> float:
	return clampf(float(p.get("swell", 0.0)), 0.0, 1.0)


## Spines: n little ticks from u to v, standing out to the side "out" (a unit vector).
func spines(u: Vector2, v: Vector2, n: int, out: Vector2, length: float, flat: bool) -> void:
	for i in n:
		var q := u.lerp(v, (i + 0.5) / n)
		var tip := q + out.rotated(0.35 if i % 2 == 0 else -0.35) * length
		if flat:
			dln(q, tip, "spine", 0.4)
		else:
			ln(q, tip, "spine", 0.4)


## Stubby root legs, the column's foot over them.
func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var q: Variant = dk("green", 0.2) if rear else "green2"
	ln(hip, k, q, leg_w)
	ln(k, ft + Vector2(0, -1.0), q, leg_w - 0.4)
	var rc: Variant = dk("root", 0.2) if rear else "root"
	for i in 3:
		var dx := -2.2 + i * 2.2
		ln(ft + Vector2(dx * 0.3, -1.0), ft + Vector2(dx, 0.3), rc, 0.9)


## The column: from the hips up through the head, ribbed, spined, swelling with "swell".
func torso() -> void:
	var s := 1.0 + sw_() * 0.12
	var pts := [b(-4.0 * s, -1.4), b(4.0 * s, -1.4), b(4.6 * s, 3.6), b(4.5 * s, 8.6), h(3.9 * s, 0.6), h(3.2 * s, -2.4), h(1.4, -3.9),
		h(-1.4, -3.9), h(-3.2 * s, -2.4), h(-3.9 * s, 0.6), b(-4.5 * s, 8.6), b(-4.6 * s, 3.6)]
	poly(pts, "green")
	# the ribs, light and dark, and spines along them
	for i in 5:
		var x := (-3.2 + i * 1.6) * s
		var top := h(x * 0.75, -2.8 + absf(x) * 0.2)
		var bot := b(x, -0.8)
		dln(bot, top, "green2" if i % 2 == 0 else "rib", 0.8 if i % 2 == 0 else 0.6)
		if i % 2 == 1:
			spines(bot, top, 5, (fwd * (0.4 if x > 0.0 else -0.4) + up * 0.3).normalized(), 1.0 + sw_() * 0.8, true)
	# spines round the edge, standing out of the outline
	var L := 1.1 + sw_() * 1.2
	spines(b(4.6 * s, 0.0), b(4.5 * s, 8.4), 4, fwd, L, false)
	spines(b(-4.6 * s, 0.0), b(-4.5 * s, 8.4), 4, -fwd, L, false)
	spines(h(3.9 * s, 0.4), h(1.6, -3.8), 3, (fwd + up).normalized(), L, false)
	spines(h(-3.9 * s, 0.4), h(-1.6, -3.8), 3, (up - fwd).normalized(), L, false)


## The face low on the head, scowling, and the flower on top.
func face() -> void:
	var sq: bool = p.get("squint", false)
	var maw := clampf(float(p.get("maw", 0.0)), 0.0, 1.0)
	for e: Vector2 in [Vector2(1.6, -0.2), Vector2(3.1, -0.1)]:
		if sq:
			dln(h(e.x - 0.5, e.y), h(e.x + 0.5, e.y + 0.1), "eye", 0.6)
		else:
			ddot(h(e.x, e.y), 0.55, "eye")
	dln(h(0.9, -1.2), h(2.0, -0.8), "green2", 0.7)
	dln(h(2.6, -0.8), h(3.6, -1.1), "green2", 0.7)
	if maw > 0.2:
		dpoly([h(1.6, 1.4), h(3.4, 1.2), h(3.2, 1.4 + maw * 1.4), h(1.9, 1.6 + maw * 1.2)], "mouth")
	else:
		dln(h(1.7, 1.6), h(3.3, 1.3), "mouth", 0.6)
	# the flower: petals round a yellow heart
	var fc := h(0.2, -4.2)
	var bob := sin(f.t * 2.0) * 0.2
	for i in 5:
		var a := -PI * 0.5 + (i - 2) * 0.62
		dot(fc + Vector2.from_angle(a) * 1.3 + Vector2(0, bob), 1.0, "flower")
	ddot(fc + Vector2(0, bob), 0.7, "flower2")
	f._eye = tp(h(3.1, -0.1))


## A saguaro arm: out from the side of the column, bending up at the elbow if the fist is
## high, a round spiny end for a fist.
func arm(_from: Vector2, to: Vector2, rear: bool) -> void:
	var root := b(-3.2, 5.0) if rear else b(3.8, 4.6)
	var k: Variant = dk("green", 0.22) if rear else "green"
	var elbow := root.lerp(to, 0.5)
	if to.y < root.y - 1.5 and p.get("hug", 0.0) == 0.0:
		elbow = Vector2(lerpf(root.x, to.x, 0.9), lerpf(root.y, to.y, 0.15))
	ln(root, elbow, k, arm_w)
	ln(elbow, to, k, arm_w - 0.3)
	dot(elbow, (arm_w - 0.2) * 0.5, k)
	dot(to, 1.6 + sw_() * 0.3, k)
	if not rear:
		dln(root.lerp(elbow, 0.2), elbow, "green2", 0.5)
		dln(elbow, to, "rib", 0.4)
	var d := (to - elbow).normalized()
	var n := Vector2(d.y, -d.x)
	spines(elbow, to, 3, n, 1.0 + sw_() * 0.8, rear)
	spines(elbow, to, 3, -n, 1.0 + sw_() * 0.8, rear)
	spines(to, to + d * 0.1, 1, d, 1.2 + sw_() * 0.8, rear)
	if not rear:
		f._tip = tp(to + d * 1.6)
