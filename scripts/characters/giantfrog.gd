extends "res://scripts/characters/character.gd"
## A giant frog, big as a pony: a squat green body with dark spots and a yellow belly, two great
## bulging gold eyes on top of a wide head, a throat that puffs out, long hind legs folded under
## it and short front ones. Its weapon is its tongue, which shoots out and lashes like a whip
## (the kasa-obake's licks, done with a whip's poses): "lash", "wang", "aim", "wlen", "wrap"
## and "crack". Replaces draw().
##
## Pose keys: "hop" (0 to 1, the hind legs kicked out straight behind, as in a leap), "squash"
## (0 to 1, crouched flat to spring), "tilt" (degrees, the body tipped nose-up), "maw" (0 to
## 1, the mouth open), "puff" (0 to 1, the throat blown out), "squint", "down" (fallen).


func _init() -> void:
	K = 1.2
	shadow = 13.0


func poses() -> Dictionary:
	return {
		"idle": {"lash": 0.0}, "ready": {"lash": 0.0, "squash": 0.3, "tilt": 4.0},
		"run": {"hop": 0.8, "tilt": 18.0, "lash": 0.0}, "run2": {"hop": 0.4, "tilt": 10.0, "lash": 0.0},
		"windup": {"lash": 0.0, "squash": 0.6, "tilt": -6.0, "puff": 0.6},
		"slash": {"lash": 1.0, "wang": 4.0, "maw": 1.0, "tilt": 10.0},
		"lowwind": {"lash": 0.0, "squash": 0.8, "tilt": -4.0, "puff": 0.4},
		"slash_up": {"lash": 1.0, "wang": -16.0, "maw": 1.0, "tilt": 16.0},
		"thrust_wind": {"lash": 0.0, "squash": 0.6, "puff": 0.8},
		"thrust": {"lash": 1.0, "wang": 0.0, "maw": 1.0, "tilt": 8.0},
		"hurt": {"lash": 0.0, "tilt": -14.0, "maw": 0.4, "squint": true},
		"dodge": {"lash": 0.0, "hop": 0.6, "tilt": -10.0},
		"crit_ready": {"lash": 0.0, "squash": 0.5, "puff": 1.0, "tilt": 6.0, "maw": 0.3},
		"crit_dash": {"lash": 0.0, "hop": 0.9, "tilt": 16.0}, "charge": {"lash": 0.0, "hop": 0.9, "tilt": 16.0},
		"through": {"lash": 0.0, "hop": 1.0, "tilt": 10.0, "maw": 0.6},
		"jump": {"lash": 0.0, "hop": 1.0, "tilt": 24.0}, "plunge": {"lash": 0.0, "hop": 0.7, "tilt": -20.0, "maw": 0.6},
		"flick": {"lash": 0.9, "wang": 20.0, "maw": 1.0},
		"crouch_low": {"lash": 0.0, "squash": 1.0},
		"fallen": {"lash": 0.0, "down": 1.0, "squint": true},
	}


var C := Vector2.ZERO  ## the body's middle
var rot := 0.0  ## the body's tip, radians (negative: nose up)


## A point of the body, from its middle, tipped with it.
func T(x: float, y: float) -> Vector2:
	return C + Vector2(x, y).rotated(rot)


func draw(pose: Dictionary, cc: Color, flat: bool) -> void:
	p = animate(pose)
	col = cc
	mono = flat
	var down := clampf(float(p.get("down", 0.0)), 0.0, 1.0)
	var hop := clampf(float(p.get("hop", 0.0)), 0.0, 1.0)
	var sq := maxf(clampf(float(p.get("squash", 0.0)), 0.0, 1.0), down)
	var maw := clampf(float(p.get("maw", 0.0)), 0.0, 1.0)
	var puff := clampf(float(p.get("puff", 0.0)), 0.0, 1.0)
	var breath := sin(f.t * 3.0) * 0.5 + 0.5
	puff = maxf(puff, breath * 0.25 * (1.0 - down))
	rot = -deg_to_rad(float(p.get("tilt", 0.0))) * (1.0 - down)
	C = Vector2(-1.0, -9.0 + sq * 2.6 - hop * 1.0)
	var lash := clampf(float(p.get("lash", 0.0)), 0.0, 1.0)
	if lash > 0.12 or p.has("wrap"):
		maw = maxf(maw, 0.8)
	# the far legs, darker, behind the body
	hind(true, hop, sq, down)
	fore(true, hop, down)
	# the body: a squat oval, the belly under it, spots over the back
	var body: Array = []
	for i in 16:
		var a := TAU * i / 16.0
		body.append(T(cos(a) * 9.0, sin(a) * (6.0 - sq * 0.8)))
	poly(body, "frog")
	dpoly([T(-6.0, 3.0 - sq * 0.4), T(0.0, 5.6 - sq * 0.8), T(6.0, 4.6), T(7.0, 2.0), T(0.0, 2.6), T(-6.0, 1.8)], "belly")
	for q: Vector2 in [Vector2(-5.0, -3.4), Vector2(-1.4, -4.6), Vector2(-3.0, -1.0), Vector2(1.6, -2.4), Vector2(-6.6, -0.4)]:
		ddot(T(q.x, q.y), 0.9, "spot")
	dln(T(-7.0, -2.0), T(4.0, -5.0), dk("frog", -0.2), 0.6)
	# the throat, puffing out under the jaw
	if puff > 0.05:
		dot(T(7.4, 3.6 + puff * 0.6), 1.2 + puff * 3.2, dk("belly", -0.12))
	frog_head(maw, down)
	hind(false, hop, sq, down)
	fore(false, hop, down)
	tongue(maw)


## The head: wide and flat on the front of the body, the mouth's long line, two bulging eyes.
func frog_head(maw: float, down: float) -> void:
	var hd: Array = [T(3.0, -4.8), T(8.0, -5.2), T(12.2, -2.2), T(12.6, 0.2), T(9.0, 1.6), T(3.0, 1.2)]
	poly(hd, "frog")
	var mc := T(4.6, 0.4)
	var snout := T(12.4, -0.2)
	var a := maw * 0.5
	var low := mc + (snout - mc).rotated(a)
	if maw > 0.1:
		poly([mc, snout, low, mc + Vector2(0, 1.4).rotated(rot)], "mouth")
		poly([mc, low, low + Vector2(-0.6, 1.4).rotated(rot + a), mc + Vector2(0, 1.6).rotated(rot)], dk("belly", 0.05))
	else:
		dln(mc, snout, dk("frog", 0.4), 0.7)
	ddot(T(11.4, -2.4), 0.35, dk("frog", 0.45))  # the nostril
	# the eyes, bulging up off the top of the head: the far one behind the near one
	for far in [true, false]:
		var e := T(6.0 - (1.6 if far else 0.0), -5.6 - (0.5 if far else 0.0))
		dot(e, 2.4, dk("frog", 0.2) if far else "frog")
		if far:
			continue
		if p.get("squint", false) or down > 0.5:
			dln(e + Vector2(-1.4, 0.2), e + Vector2(1.4, 0.0), "pupil", 0.7)
		else:
			ddot(e + Vector2(0.3, -0.2), 1.7, "eye")
			dln(e + Vector2(-0.7, -0.2), e + Vector2(1.3, -0.2), "pupil", 0.7)
			ddot(e + Vector2(0.9, -1.0), 0.35, Color(1, 1, 1, 0.9))
		f._eye = tp(e)
	f._tip = tp(snout)


## A hind leg: the thigh, the shin folded back under it, the long webbed foot; kicked out
## straight behind by "hop".
func hind(far: bool, hop: float, sq: float, down: float) -> void:
	var k: Variant = dk("frog", 0.25) if far else "frog"
	var hp := T(-5.4 - (1.2 if far else 0.0), 1.6)
	var ox := -1.2 if far else 0.0
	var kn := Vector2(C.x + 2.6 + ox, -3.4 + sq * 1.4).lerp(hp + Vector2(-6.0, 3.6), hop)
	var an := Vector2(C.x - 7.0 + ox, -1.4).lerp(hp + Vector2(-12.0, 5.6), hop)
	var toe := Vector2(C.x - 0.6 + ox, 0.0).lerp(hp + Vector2(-18.0, 6.8), hop)
	if down > 0.5:
		kn = hp + Vector2(-4.0, 3.4)
		an = hp + Vector2(-10.0, 4.0)
		toe = Vector2(an.x - 4.0, 0.0)
	ln(hp, kn, k, 4.6)
	dot(hp, 3.0, k)
	ln(kn, an, k, 2.6)
	ln(an, toe, k, 1.6)
	var d := (toe - an).normalized()
	for i in 3:
		ln(toe, toe + d.rotated((i - 1) * 0.4) * 2.2, dk("frog2", 0.1) if far else "frog2", 0.8)
	if not far:
		dpoly([toe + d.rotated(-0.4) * 2.2, toe, toe + d.rotated(0.4) * 2.2], "frog2")


## A front leg: short, from the chest to the ground, splayed fingers.
func fore(far: bool, hop: float, down: float) -> void:
	var k: Variant = dk("frog", 0.25) if far else "frog"
	var sh0 := T(5.2 - (1.0 if far else 0.0), 3.0)
	var hd := Vector2(C.x + 8.2 - (1.4 if far else 0.0), 0.0).lerp(sh0 + Vector2(-2.6, 4.0), hop)
	if down > 0.5:
		hd = sh0 + Vector2(4.0, 3.0)
	var el := sh0.lerp(hd, 0.5) + Vector2(-0.8, 0.0)
	ln(sh0, el, k, 2.0)
	ln(el, hd, k, 1.6)
	for i in 3:
		ln(hd, hd + Vector2(-0.8 + i * 0.9, 0.4), "frog2", 0.6)


## The tongue: out of the mouth along "wang" or to "aim", lashed by "lash"; or wound round the
## foe ("wrap"). Back in the mouth when not lashing.
func tongue(_maw: float) -> void:
	var M := T(10.6, 0.4)
	var pts: Array = []
	if p.has("wrap"):
		var Tw: Vector2 = Vector2(p["wrap"]) / K
		for i in 11:
			var k := i / 10.0
			pts.append(M.lerp(Tw, k) + Vector2(0, sin(k * PI) * 1.4))
		for i in pts.size() - 1:
			ln(pts[i], pts[i + 1], "tongue", lerpf(1.8, 1.3, i / 10.0))
		for r in 2:
			var cc := Tw + Vector2(0, -1.4 + r * 2.8)
			var prev := cc + Vector2(3.4, 0)
			for i in range(1, 11):
				var q := cc + Vector2(cos(i * TAU / 10.0) * 3.4, sin(i * TAU / 10.0) * 1.0)
				ln(prev, q, "tongue" if i > 5 else dk("tongue", 0.25), 1.2)
				prev = q
		f._tip = tp(Tw)
		return
	var lash := clampf(float(p.get("lash", 0.0)), 0.0, 1.0)
	if lash < 0.12:
		return
	var wd := Vector2.from_angle(deg_to_rad(float(p.get("wang", 0.0))))
	if p.has("aim"):
		wd = (Vector2(p["aim"]) / K - M).normalized()
	var length := lerpf(4.0, float(p.get("wlen", 28.0)), lash)
	if p.has("aim"):
		length = lerpf(4.0, (Vector2(p["aim"]) / K - M).length(), lash)
	var hd := Vector2.from_angle(rot).slerp(wd, 0.7)
	pts = f._whip_pts(M, hd, wd, length, lash, (1.0 - lash) * 2.0)
	for i in pts.size() - 1:
		ln(pts[i], pts[i + 1], "tongue", lerpf(1.9, 1.4, float(i) / (pts.size() - 1)))
	var q: Vector2 = pts[pts.size() - 1]
	dot(q, 1.6, "tongue")
	dln(pts[1], pts[pts.size() - 2], dk("tongue", 0.25), 0.4)
	if p.get("crack", false) and not mono:
		f._star(tp(q), 3.0, Color(1.0, 0.85, 0.9, col.a))
	f._tip = tp(q)
