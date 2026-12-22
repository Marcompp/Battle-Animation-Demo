extends "res://scripts/characters/character.gd"
## Shared by the great birds (eagle, phoenix): a bird of prey seen from the side, bigger
## than a man is tall wing to wing, that hangs in the air beating its wings and fights with
## its talons. Replaces draw(). Not a character of its own: there is no class "raptor".
##
## Pose keys: "tilt" (degrees, + is head down) pitches the body; "wing" (-1 down to 1 up)
## holds the wings at one height, and without it they beat ("beat" is how fast); "fold"
## closes them along the body; "talon" (0 to 1) reaches the feet out along "tang"
## (degrees); "beak" (0 to 1) opens it; "squint" shuts the eye; "down" puts it on the
## ground (fallen), and "perch" stands it there on its feet.

var span := 15.0  ## one wing's length
var ctr := Vector2.ZERO  ## the middle of the body
var tilt := 0.0
var hipp := Vector2.ZERO
var feet := Vector2.ZERO


func draw(pose: Dictionary, cc: Color, flat: bool) -> void:
	p = animate(pose)
	col = cc
	mono = flat
	hf = float(p.get("hair", 0.0)) + sin(f.t * 7.0) * 0.6
	tilt = deg_to_rad(float(p.get("tilt", float(p["lean"]) * 0.5)))
	var down := bool(p.get("down", false))
	var perch := bool(p.get("perch", false))
	var bob := sin(f.t * 5.0) * 1.2
	if down:
		ctr = Vector2(0, -4.0)
	elif perch:
		ctr = Vector2(0, -10.0)
	else:
		ctr = Vector2(0, -17.0 - bob)
	fwd = Vector2(1, 0).rotated(tilt)
	up = Vector2(0, -1).rotated(tilt)
	hipp = r(0.6, 3.0)
	var tl := clampf(float(p.get("talon", 0.0)), 0.0, 1.0)
	if perch:
		feet = Vector2(hipp.x + 0.6, 0)
	elif down:
		feet = r(2.0, 3.6)
	else:
		var rest := hipp + Vector2(-3.0, 5.0)
		var reach := hipp + Vector2.from_angle(deg_to_rad(float(p.get("tang", 40.0)))) * 9.0
		feet = rest.lerp(reach, tl)
	var e := wing_e(0.0)
	f._tip = f._tp(feet + Vector2(2.0, 0.6))
	behind()
	wing(r(-0.4, -2.6), wing_e(0.5) if not p.has("wing") else e, true)
	tail()
	leg(hipp + fwd * -1.2, feet + Vector2(-1.4, -0.4), true)
	body()
	head_()
	leg(hipp, feet, false)
	wing(r(0.6, -2.4), e, false)
	front()


## A point from the body's middle: x forward, y down, turned with the tilt.
func r(x: float, y: float) -> Vector2:
	return ctr + Vector2(x, y).rotated(tilt)


## The wings' height now, -1 (down) to 1 (up): held by "wing", or beating.
func wing_e(ph: float) -> float:
	if p.has("wing"):
		return float(p["wing"])
	var sp := float(p.get("beat", 1.0))
	return sin(f.t * 11.0 * sp + ph) * 0.85 + 0.15


## A wing from root: the arm to the wrist, then a fan of primaries to the tip, the
## trailing edge back to the body. Folded, it lies along the side.
func wing(root: Vector2, e: float, rear: bool) -> void:
	var k: Variant = dk("wing", 0.25) if rear else "wing"
	var k2: Variant = dk("wing2", 0.25) if rear else "wing2"
	if p.get("fold", false):
		if rear:
			return
		poly([root + up * 0.6, r(-6.0, -1.6), r(-11.0, 0.6), r(-7.0, 2.0), r(-1.0, 1.8)], k)
		poly([r(-6.0, -0.4), r(-12.6, 1.2), r(-7.0, 1.8)], k2)
		return
	var L := span * (0.92 if rear else 1.0)
	var dir := Vector2(-0.45, -e).normalized()
	var wrist := root + dir * L * 0.45 + fwd * 2.0
	var tip := wrist + Vector2(-0.8, -e * 0.4).normalized() * L * 0.6
	var trail1 := tip.lerp(root, 0.35) + Vector2(-1.2, 3.0 - e * 1.2)
	var trail2 := tip.lerp(root, 0.7) + Vector2(-2.0, 2.4 - e * 0.6)
	poly([root + fwd * 1.6, wrist, tip, trail1, trail2, root + fwd * -2.4 + up * -1.0], k)
	# the primaries, fingered at the tip
	for i in 4:
		var q := tip.lerp(trail1, i / 4.0)
		var v := (q - wrist).normalized()
		poly([q - v * 3.2 + v.orthogonal() * 0.8, q + v * 1.6, q - v * 3.2 - v.orthogonal() * 0.8], k2)
	dln(root, wrist, dk("wing", 0.35), 0.6)
	dln(wrist.lerp(tip, 0.2), trail2.lerp(trail1, 0.5), dk("wing", 0.35), 0.5)


## The tail: a fan of long feathers back from the rump.
func tail() -> void:
	var base := r(-6.0, 0.6)
	for i in 3:
		var a := -0.25 + i * 0.25
		var v := (-fwd).rotated(a) + Vector2(0, 0.25)
		poly([base + up * 1.2, base + v * 7.0 + v.orthogonal() * 1.4 + Vector2(-hf * 0.3, 0), base + v * 7.6, base - up * 1.0], "tail")


func leg(top: Vector2, ft: Vector2, rear: bool) -> void:
	var q: Variant = dk("talon", 0.2) if rear else "talon"
	var ff_: Variant = dk("body", 0.25) if rear else "body2"
	var kn := top.lerp(ft, 0.4) + Vector2(-1.0, 0)
	ln(top, kn, ff_, 2.6)  # the feathered thigh
	ln(kn, ft, q, 1.1)
	var kd := (ft - kn).normalized()
	var reach := float(p.get("talon", 0.0)) > 0.3
	for a in [-0.9, 0.0, 0.9]:
		var v := kd.rotated(a * (1.4 if reach else 1.0))
		if not reach and not p.get("perch", false) and not p.get("down", false):
			v = kd.rotated(a * 0.5)  # curled, hanging
		var t := ft + v * 2.2
		ln(ft, t, q, 0.8)
		dln(t, t + v.rotated(0.9) * 1.0, "claw", 0.7)
	if p.get("perch", false):
		ln(ft, ft + Vector2(2.6, 0), q, 0.8)
		ln(ft, ft + Vector2(-1.6, 0), q, 0.8)


## The body: a heavy chest tapering to the rump, paler underneath.
func body() -> void:
	var pts := [r(6.0, -2.2), r(4.0, -3.8), r(0.0, -3.6), r(-4.6, -2.0), r(-7.0, 0.2), r(-5.0, 2.2), r(0.0, 3.8), r(4.0, 3.4), r(6.6, 1.0)]
	poly(pts, "body")
	dpoly([r(6.2, -0.4), r(6.0, 1.4), r(3.6, 3.2), r(-0.4, 3.4), r(1.0, 1.0), r(3.6, -0.2)], "belly")
	for i in 3:
		dln(r(1.6 + i * 1.4, 1.4 + i * 0.3), r(2.4 + i * 1.4, 2.0 + i * 0.3), "body2", 0.5)


## The head: round, on the front of the chest, a hooked beak, a fierce eye under a brow.
func head_() -> void:
	var hc := r(7.4, -4.0)
	var hv := Vector2(1, 0).rotated(tilt * 0.5)
	var hn := Vector2(-hv.y, hv.x)
	poly([r(4.0, -3.6), r(6.4, -1.4), hc + hn * 2.6, hc - hn * 2.4], "head")
	dot(hc, 2.7, "head")
	var bo := float(p.get("beak", 0.0))
	var bt := hc + hv * 2.0
	var tip := bt + hv * 3.2 + hn * 1.6
	poly([bt - hn * 1.4, bt + hv * 2.2 - hn * 0.8, tip, bt + hn * 0.8 + hv * 0.6], "beak")
	if bo > 0.05:
		var lo := (hv.rotated(0.5 * bo))
		poly([bt + hn * 0.6, bt + lo * 2.8 + hn * 1.0, bt + hn * 1.4], dk("beak", 0.15))
	if p.get("squint", false):
		dln(hc + hv * 0.6 - hn * 0.6, hc + hv * 2.0 - hn * 0.8, "eye", 0.7)
	else:
		ddot(hc + hv * 1.0 - hn * 0.6, 0.85, "eyecol")
		ddot(hc + hv * 1.25 - hn * 0.6, 0.45, "eye")
	dln(hc + hv * -0.2 - hn * 1.4, hc + hv * 2.2 - hn * 1.0, dk("head", 0.35), 0.7)  # the brow
	f._eye = f._tp(hc + hv * 1.0 - hn * 0.6)
	crest(hc, hv, hn)


## Anything on top of the head (the phoenix's plume).
func crest(_hc: Vector2, _hv: Vector2, _hn: Vector2) -> void:
	pass
