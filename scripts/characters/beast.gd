extends "res://scripts/characters/character.gd"
## Shared by the four-legged beasts (giant rat, lion, manticore, rhino, hippo, boar, killer
## rabbit): a body on four legs seen from the side, the head on the front of it. Replaces
## draw(). Not a character of its own: there is no class "beast".
##
## Pose keys: "gallop" (the legs cycle), "rise" (0 to 1, up on the hind legs), "maw" (0 to
## 1, the jaw open), "dip" (0 to 1, head down to gore), "toss" (0 to 1, head flung up),
## "paw" (0 to 1, the near forepaw raised to strike), "lunge" (px forward), "sink" (px lower, crouched), "hop" (0 to 1, legs tucked, in the
## air), "squint" (eyes shut), "down" (lying on its side: fallen).
## Palette keys: "fur", "fur2" (darker), "belly", "paw", "eye".

var blen := 9.0  ## half the body's length
var bodyh := 5.5  ## half the body's depth
var legh := 8.0  ## from the belly to the ground
var legw := 2.4
var gait := 13.0  ## how fast the legs cycle at a gallop
var hoff := Vector2(3.0, -2.0)  ## the head's centre, from the top front of the body
var turn := 1.0  ## how far the head swings with dip and toss
var hsc := 1.0  ## the head's scale: everything drawn through R() grows about its centre
var neckw := 1.0  ## how thick the neck is (0: none, the head sits on the body)

var cy := 0.0  ## the body's middle, y
var neck := Vector2.ZERO  ## where the head turns
var hc := Vector2.ZERO  ## the head's centre, before it turns
var ang := 0.0  ## the head's turn, radians
var ph := 0.0
var gal := false
var down := 0.0
var hop := 0.0
var rise := 0.0
var maw := 0.0


## The shared poses: a beast's version of every pose fighter.gd asks for. A beast
## changes these with its own poses(), which are merged over them.
func base_poses() -> Dictionary:
	return {
		"idle": {}, "ready": {"maw": 0.1, "sink": 1.0},
		"run": {"gallop": true, "hair": 4}, "run2": {"gallop": true, "hair": 5},
		"windup": {"rise": 0.55, "maw": 0.6, "paw": 1.0, "lunge": -2},
		"slash": {"lunge": 7, "maw": 1.0, "dip": 0.5, "paw": 0.5},
		"lowwind": {"lunge": -3, "dip": 0.8, "sink": 2.0, "maw": 0.3},
		"slash_up": {"lunge": 5, "maw": 1.0, "toss": 0.7, "rise": 0.25, "paw": 0.8},
		"hurt": {"lunge": -3, "toss": 0.5, "maw": 0.4, "squint": true},
		"dodge": {"lunge": -5, "rise": 0.2, "toss": 0.2},
		"crit_ready": {"rise": 0.7, "maw": 1.0, "toss": 0.6},
		"crit_dash": {"gallop": true, "maw": 0.6, "dip": 0.3, "hair": 7},
		"jump": {"hop": 1.0, "maw": 0.6},
		"plunge": {"lunge": 6, "maw": 1.0, "dip": 0.6, "hop": 0.6},
		"through": {"gallop": true, "maw": 1.0, "lunge": 4},
		"flick": {"maw": 0.2},
		"thrust_wind": {"lunge": -4, "maw": 0.4, "sink": 2.0},
		"thrust": {"lunge": 7, "maw": 1.0, "dip": 0.2},
		"charge": {"gallop": true, "dip": 0.7, "hair": 6},
		"crouch_low": {"sink": 3.0, "dip": 0.6},
		"fallen": {"down": 1.0, "squint": true},
	}


func poses() -> Dictionary:
	var out := base_poses()
	var own := beast_poses()
	for k: String in own:
		var q: Dictionary = out.get(k, {}).duplicate()
		q.merge(own[k], true)
		out[k] = q
	return out


## A beast's changes to base_poses(), by pose name.
func beast_poses() -> Dictionary:
	return {}


func draw(pose: Dictionary, cc: Color, flat: bool) -> void:
	p = animate(pose)
	col = cc
	mono = flat
	hf = float(p.get("hair", 0.0)) + sin(f.t * 7.0) * 0.6
	gal = bool(p.get("gallop", false))
	ph = f.t * gait if gal else 0.0
	down = clampf(float(p.get("down", 0.0)), 0.0, 1.0)
	hop = clampf(float(p.get("hop", 0.0)), 0.0, 1.0)
	rise = clampf(float(p.get("rise", 0.0)), 0.0, 1.0) * (1.0 - down)
	maw = float(p.get("maw", 0.0))
	f._base.x += float(p.get("lunge", 0.0)) * K
	var lift := legh * (1.0 - down * 0.85) + bodyh
	cy = -lift + float(p.get("sink", 0.0)) * (1.0 - down) + sin(f.t * 2.6) * 0.25
	if gal:
		cy -= absf(sin(ph)) * 1.2
	f._pivot = Vector2(-blen + 1.0, 0.0) * K
	f._rot += -rise * deg_to_rad(36.0) + down * deg_to_rad(6.0)
	neck = Vector2(blen - 1.5, cy - bodyh * 0.4)
	hc = Vector2(blen + hoff.x, cy - bodyh + hoff.y)
	ang = (float(p.get("dip", 0.0)) * 0.5 - float(p.get("toss", 0.0)) * 0.55) * turn
	if down > 0.5:
		ang = 0.25
	f._tip = tp(R(hc + Vector2(4.0, 1.0)))
	f._eye = tp(R(hc))
	behind()
	tail()
	limb(Vector2(-blen + 2.0, cy + bodyh * 0.3), ph + 0.6, false, true)
	limb(Vector2(blen - 2.5, cy + bodyh * 0.3), ph + PI, true, true)
	body()
	neck_()
	head_()
	limb(Vector2(-blen + 2.6, cy + bodyh * 0.3), ph, false, false)
	limb(Vector2(blen - 2.0, cy + bodyh * 0.3), ph + PI + 0.6, true, false)
	front()


## A point of the head, scaled by hsc about its centre and turned about the neck by dip
## and toss.
func R(v: Vector2) -> Vector2:
	return neck + ((v - hc) * hsc + hc - neck).rotated(ang)


## The neck: a thick wedge from the top of the shoulders and the chest up into the back
## and throat of the head, so the head grows out of the body.
func neck_() -> void:
	if neckw <= 0.0:
		return
	var w := neckw
	poly([Vector2(blen - 7.0 * w, cy - bodyh + 0.6), R(hc + Vector2(-2.6, -2.2) * w), R(hc + Vector2(0.6, -1.0)),
		R(hc + Vector2(1.0, 2.4)), Vector2(blen + 0.6, cy + bodyh * 0.35), Vector2(blen - 3.0, cy + bodyh * 0.2)], "fur")


## An oval of n points round c, rx by ry, turned "rot" radians.
func oval(c0: Vector2, rx: float, ry: float, n := 12, rot := 0.0) -> Array:
	var pts: Array = []
	for i in n:
		var a := TAU * i / n
		pts.append(c0 + Vector2(cos(a) * rx, sin(a) * ry).rotated(rot))
	return pts


## An oval on the head: centred on R(c0), its radii grown with hsc.
func hoval(c0: Vector2, rx: float, ry: float, n := 10) -> Array:
	return oval(R(c0), rx * hsc, ry * hsc, n)


## Where a leg's foot is: planted, striding at a gallop, tucked in a hop or a rear, or
## stuck out from a body lying on its side.
func foot_at(top: Vector2, phase: float, fore: bool) -> Vector2:
	var L := cy + bodyh * 0.3
	L = -L  # from the top of the leg to the ground
	if down > 0.5:
		return top + Vector2(4.0 if fore else -3.0, bodyh * 0.6)
	if hop > 0.0:
		return Vector2(top.x, 0.0).lerp(top + Vector2(3.0 if fore else -3.0, L * 0.5), hop)
	if fore and rise > 0.2:
		return top + Vector2(3.0, L * 0.55)
	if gal:
		return Vector2(top.x + sin(phase) * L * 0.4, -maxf(0.0, cos(phase)) * L * 0.3)
	return Vector2(top.x + (0.6 if fore else -0.6), 0.0)


## One leg: thigh and shin, the knee bent the way the beast's knees go, and the paw.
func limb(top: Vector2, phase: float, fore: bool, rear: bool) -> void:
	var k: Variant = dk("fur", 0.25) if rear else "fur"
	var ft := foot_at(top, phase, fore)
	var pw := clampf(float(p.get("paw", 0.0)), 0.0, 1.0) * (1.0 - down)
	if fore and not rear and pw > 0.05:
		ft = top.lerp(top + Vector2(legh * 0.8, -1.0), pw).lerp(ft, 1.0 - pw)
	var kn := top.lerp(ft, 0.5) + Vector2(-1.0 if fore else 1.4, 0.0)
	ln(top + Vector2(0, -1.0), kn, k, legw + 0.9)
	ln(kn, ft + Vector2(0, -0.8), k, legw)
	paw(ft, rear)


## The paw at the bottom of a leg.
func paw(ft: Vector2, rear: bool) -> void:
	poly([ft + Vector2(-1.4, -1.6), ft + Vector2(1.4, -1.6), ft + Vector2(2.4, 0.0), ft + Vector2(-1.4, 0.0)], dk("paw", 0.25) if rear else "paw")


## The body: a barrel, paler underneath.
func body() -> void:
	poly(oval(Vector2(0, cy), blen, bodyh, 14), "fur")
	dpoly(oval(Vector2(0.5, cy + bodyh * 0.55), blen * 0.75, bodyh * 0.35, 10), "belly")


## The tail, from the rump.
func tail() -> void:
	var r0 := Vector2(-blen + 0.5, cy - bodyh * 0.4)
	ribbon([r0, r0 + Vector2(-3.0 - hf * 0.3, 1.0), r0 + Vector2(-5.0 - hf * 0.6, 3.0 + sin(f.t * 3.0))], "fur", 1.6, 0.8)


## The head: a round skull, a snout, an ear, an eye, a jaw that opens with "maw".
func head_() -> void:
	poly(oval(R(hc), 3.2, 3.0, 10), "fur")
	poly([R(hc + Vector2(1.0, -1.6)), R(hc + Vector2(5.4, -0.2)), R(hc + Vector2(5.4, 1.2)), R(hc + Vector2(1.0, 1.0))], "fur")
	jaw(hc + Vector2(1.0, 1.0), 4.0)
	eye_at(hc + Vector2(1.2, -1.0))


## The lower jaw, hinged at j and "length" long, dropped by "maw".
func jaw(j: Vector2, length: float, k := "fur") -> void:
	var a := clampf(maw, 0.0, 1.6) * 0.6
	var v := Vector2(1, 0).rotated(a)
	poly([R(j), R(j + v * length), R(j + v * length + Vector2(-0.4, 1.0).rotated(a)), R(j + Vector2(0, 1.4))], dk(k, 0.1))
	if maw > 0.3:
		dpoly([R(j + Vector2(0.5, -0.1)), R(j + Vector2(length, -0.1)), R(j + v * length * 0.9)], "mouth")


## An eye at e; shut in a squint.
func eye_at(e: Vector2, r := 0.7) -> void:
	if p.get("squint", false) or down > 0.5:
		dln(R(e + Vector2(-0.6, 0)), R(e + Vector2(0.6, 0.2)), "eye", 0.6)
	else:
		ddot(R(e), r, "eye")
