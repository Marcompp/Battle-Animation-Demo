extends "res://scripts/characters/character.gd"
## The sludge monster: a heap of toxic sludge in the shape of a hunched brute, a cousin of the
## slimes (Gloop, the slime shifter) gone bad in a drain. It rises out of its own puddle
## with no legs, its shoulders slumping into great dripping arms; a lump of a head with two
## sickly yellow eyes and a slack mouth; bubbles rise and pop in it, and there is junk stuck in
## it: a fish's bones, a rusted can. Pose key "melt" (0 to 1) sinks it into its puddle, and
## "glob" (0 to 1) swells a great ball of sludge between its hands.

var sq := 1.0  ## how far it stands up out of the puddle (1: all the way)


func _init() -> void:
	arm_w = 3.2
	leg_w = 3.0
	waist = 3.8
	chest = 4.4
	arm_len = 6.6
	arm2_rest = 104
	tall = 2.0
	shadow = 11.0
	K = 1.1


func poses() -> Dictionary:
	return {
		"idle": {"lean": 14, "crouch": 2, "stance": 5, "arm": 82, "arm2": 102},
		"ready": {"lean": 18, "crouch": 3, "stance": 6, "arm": 52, "arm2": 78},
		"run": {"lean": 26, "crouch": 3, "arm": 104, "arm2": 124},
		"run2": {"lean": 24, "crouch": 2, "arm": 96, "arm2": 132},
		"windup": {"lean": -6, "arm": -120, "arm2": 150},
		"slash": {"lean": 28, "arm": 26, "arm2": 140, "ext": 2.2},
		"lowwind": {"lean": 22, "arm": 130, "arm2": 60},
		"slash_up": {"lean": -2, "arm": -52, "arm2": 130, "ext": 1.6},
		"thrust_wind": {"arm": 160, "arm2": 40},
		"thrust": {"arm": 6, "arm2": 150, "ext": 2.6},
		"crit_ready": {"lean": 4, "crouch": 1, "arm": -60, "arm2": -110},
		"hurt": {"arm": 96, "arm2": 120},
		"dodge": {"arm": 70, "arm2": 120},
		"jump": {"arm": -60, "arm2": -110},
		"fallen": {"lean": -10, "arm": 110, "arm2": 150, "melt": 0.6},
	}


func draw(pose: Dictionary, c0: Color, flat: bool) -> void:
	var m := clampf(float(pose.get("melt", 0.0)), 0.0, 1.0)
	if m >= 0.95:
		p = animate(pose)
		col = c0
		mono = flat
		_skeleton()
		puddle(m)
		ddot(Vector2(2.4, -1.6), 0.6, "eye")
		ddot(Vector2(4.4, -1.4), 0.5, "eye")
		f._tip = tp(Vector2(8.0, -1.0))
		f._eye = tp(Vector2(3.0, -1.6))
		return
	super(pose, c0, flat)


## The skeleton pressed down into the puddle as it melts.
func _skeleton() -> void:
	super()
	sq = 1.0 - clampf(float(p.get("melt", 0.0)), 0.0, 1.0) * 0.85
	for k in ["hip", "sh", "head", "hand", "back", "fk", "bk", "ff", "bf"]:
		var v: Vector2 = get(k)
		set(k, Vector2(v.x * (2.0 - sq), v.y * sq))


func b(x: float, y: float) -> Vector2:
	return hip + fwd * x + up * y * sq


func h(x: float, y: float) -> Vector2:
	return head + Vector2(x, y * sq).rotated(nod)


## The puddle it stands in, wider the further it has melted.
func puddle(m: float) -> void:
	var w := 9.0 + m * 9.0
	var pts: Array = []
	for i in 14:
		var t := TAU * i / 14.0
		var wob := 1.0 + sin(f.t * 2.0 + i * 1.7) * 0.06
		pts.append(Vector2(cos(t) * w * wob + hip.x * 0.3, sin(t) * (1.4 + m * 1.2) - 0.6 - m * 0.8))
	poly(pts, "goo2")
	dpoly([Vector2(-w * 0.5, -1.0 - m), Vector2(w * 0.3, -1.6 - m * 1.2), Vector2(w * 0.6, -0.8)], "goo")
	if not mono:
		var k := fmod(f.t * 0.7, 1.0)
		ddot(Vector2(-w * 0.4 + k * w * 0.8, -1.2 - m), 0.5 * (1.0 - k), "bubble")


func behind() -> void:
	puddle(clampf(float(p.get("melt", 0.0)), 0.0, 1.0))


## No legs: the body rises out of a puddle in a spreading mound.
func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	if rear:
		return
	var lo := Vector2(hip.x, -0.4)
	poly([b(-waist - 0.4, 1.4), b(waist + 0.6, 1.4), lo + Vector2(7.0, 0), lo + Vector2(4.0, -1.6), lo + Vector2(0.4, 0.2), lo + Vector2(-3.4, -1.2), lo + Vector2(-7.0, 0)], "goo")
	dpoly([lo + Vector2(-5.6, -0.2), lo + Vector2(-2.6, -2.6), lo + Vector2(-1.0, -0.4)], "goo2")


## A lumpy hulk of sludge with things stuck in it, bubbling.
func torso() -> void:
	poly([b(-chest, 7.0), b(-chest + 0.6, 9.2), b(0.4, 10.0), b(chest - 0.4, 9.0), b(chest + 0.6, 6.0), b(waist + 0.8, 2.6), b(waist + 0.4, -0.6), b(-waist, -0.6), b(-waist - 0.6, 3.0)], "goo")
	dpoly([b(-chest + 0.6, 7.6), b(-1.0, 9.4), b(-1.6, 6.0), b(-chest + 0.4, 4.4)], dk("goo", -0.15))
	dpoly([b(1.0, 1.0), b(waist + 0.4, 1.8), b(waist, -0.4), b(0.6, -0.4)], "goo2")
	# junk: a fish's bones, a rusted can
	dln(b(-2.4, 4.0), b(-0.2, 3.4), "bone", 0.5)
	for i in 3:
		dln(b(-2.0 + i * 0.7, 4.6), b(-1.8 + i * 0.7, 2.8), "bone", 0.3)
	dpoly([b(1.6, 6.6), b(3.0, 6.4), b(3.2, 4.8), b(1.8, 5.0)], "can")
	dln(b(1.7, 5.8), b(3.1, 5.6), dk("can", -0.3), 0.4)
	# bubbles rising and popping
	if not mono:
		for i in 3:
			var k := fmod(f.t * 0.5 + i * 0.37, 1.0)
			var at := b(-2.0 + i * 1.8, 1.0 + k * 8.0)
			ddot(at, 0.3 + k * 0.6, "bubble")
			if k > 0.9:
				ddot(at, 0.9, Color(0.9, 1.0, 0.6, 0.6))


## A lump of a head sunk into the shoulders: two yellow eyes, a slack mouth, drool.
func face() -> void:
	dot(h(0.4, 0.6), 3.0, "goo")
	dpoly([h(-0.6, -2.0), h(3.4, -1.8), h(3.0, -0.8), h(-0.4, -1.0)], dk("goo", 0.2))  # the brow
	ddot(h(2.4, -0.4), 0.85, "eye")
	ddot(h(0.9, -0.3), 0.7, "eye")
	ddot(h(2.6, -0.5), 0.3, Color(1, 1, 0.9))
	dpoly([h(1.0, 1.6), h(3.4, 1.4), h(3.0, 2.8), h(1.6, 3.0)], "mouth")
	var k := fmod(f.t * 0.8, 1.0)
	ddot(h(2.6, 3.2 + k * 3.0), 0.5 * (1.0 - k * 0.6), "goo")


## Great slumping arms, thickest at the shoulder, ending in fists of sludge that drip.
func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var q: Variant = "goo2" if rear else dk("goo", -0.14)
	var el := from.lerp(to, 0.5) + (to - from).orthogonal().normalized() * -0.8
	ln(from, el, q, arm_w + 0.6)
	ln(el, to, q, arm_w)
	dot(to, 2.3, q)
	if not rear:
		# a shadow along the underside, so the arm stands off the body
		var side := (to - from).orthogonal().normalized()
		if side.y < 0.0:
			side = -side
		dln(from + side * (arm_w * 0.5 + 0.2), el + side * (arm_w * 0.5 + 0.2), "goo2", 0.7)
		dln(el + side * (arm_w * 0.5), to + side * 1.6, "goo2", 0.7)
	if not mono:
		var k := fmod(f.t * 0.9 + (0.5 if rear else 0.0), 1.0)
		ddot(to + Vector2(0.4, 1.6 + k * 4.0), 0.5 * (1.0 - k * 0.5), q)
	if not rear:
		f._tip = tp(to + (to - from).normalized() * 2.0)


## The ball of sludge growing between the raised hands.
func front() -> void:
	var g := float(p.get("glob", 0.0))
	if g <= 0.0:
		return
	var r := 2.0 + g * 6.5
	var at := hand.lerp(back, 0.5) + up * (1.0 + g * 4.0)
	var pts: Array = []
	var rim: Array = []
	for i in 12:
		var t := TAU * i / 12.0
		var wob := 1.0 + sin(f.t * 6.0 + i * 2.1) * 0.08
		pts.append(at + Vector2.from_angle(t) * r * wob)
		rim.append(at + Vector2.from_angle(t) * (r * wob + 0.8))
	poly(rim, "goo2")
	poly(pts, dk("goo", -0.12))
	dpoly([at + Vector2(-r * 0.5, -r * 0.4), at + Vector2(0, -r * 0.8), at + Vector2(r * 0.3, -r * 0.3)], dk("goo", -0.2))
	ddot(at + Vector2(r * 0.2, r * 0.2), 0.8, "bubble")
	f._tip = tp(at)
