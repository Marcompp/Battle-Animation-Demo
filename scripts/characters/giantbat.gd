extends "res://scripts/characters/character.gd"
## A giant bat: a furry dusk-brown body the size of a dog, great pointed ears, a pug snout
## with white fangs, red eyes, and leathery wings wider than a man is tall, which never stop
## beating. It hangs in the air and fights with its fangs. Replaces draw().
##
## Pose keys: "tilt" (degrees, + is head down); "wing" (-1 down to 1 up) holds the wings,
## and without it they beat ("beat", how fast); "wrap" (0 to 1) sweeps them forward as if
## to fold round something; "jaw" (0 to 1) opens the mouth; "squint" shuts the eyes;
## "down" lays it on the ground.

var span := 19.0  ## one wing's length
var ctr := Vector2.ZERO
var tilt := 0.0


func _init() -> void:
	tall = 2.0


func poses() -> Dictionary:
	return {
		"idle": {"tilt": 0.0, "beat": 0.9},
		"ready": {"tilt": 8.0, "jaw": 0.2},
		"run": {"tilt": 20.0, "beat": 1.4, "hair": 4},
		"run2": {"tilt": 18.0, "beat": 1.4, "hair": 5},
		"windup": {"tilt": -16.0, "wing": 1.0, "jaw": 1.0},
		"slash": {"tilt": 24.0, "wing": -0.6, "jaw": 0.1},
		"lowwind": {"tilt": 22.0, "wing": 0.8, "jaw": 0.8},
		"slash_up": {"tilt": -14.0, "wing": -0.5, "jaw": 0.1},
		"thrust": {"tilt": 20.0, "wing": -0.3, "jaw": 0.6},
		"crit_ready": {"tilt": -8.0, "wing": 1.0, "jaw": 1.0},
		"crit_dash": {"tilt": 24.0, "wing": 0.2, "jaw": 1.0, "hair": 6},
		"plunge": {"tilt": 50.0, "wing": 0.9, "jaw": 1.0},
		"jump": {"tilt": -6.0, "wing": 1.0},
		"dodge": {"tilt": -24.0, "wing": 0.8},
		"hurt": {"tilt": -22.0, "wing": 0.5, "squint": true, "jaw": 0.4},
		"fallen": {"tilt": -14.0, "wing": -0.3, "squint": true, "down": true},
	}


func draw(pose: Dictionary, cc: Color, flat: bool) -> void:
	p = animate(pose)
	col = cc
	mono = flat
	hf = float(p.get("hair", 0.0)) + sin(f.t * 7.0) * 0.6
	tilt = deg_to_rad(float(p.get("tilt", float(p["lean"]) * 0.5)))
	var down := bool(p.get("down", false))
	ctr = Vector2(0, -4.0) if down else Vector2(0, -17.0 - sin(f.t * 6.0) * 1.4)
	fwd = Vector2(1, 0).rotated(tilt)
	up = Vector2(0, -1).rotated(tilt)
	var e := wing_e(0.0)
	wing(r(-0.6, -1.8), e, true)
	legs(true)
	body()
	legs(false)
	wing(r(0.4, -1.6), e, false)


## A point from the body's middle: x forward, y down, turned with the tilt.
func r(x: float, y: float) -> Vector2:
	return ctr + Vector2(x, y).rotated(tilt)


func wing_e(ph: float) -> float:
	if p.has("wing"):
		return float(p["wing"])
	return sin(f.t * 12.0 * float(p.get("beat", 1.0)) + ph) * 0.9 + 0.1


## A bat wing: the arm to the wrist, three long fingers, the membrane scalloped between
## them and back to the flank. "wrap" swings the whole wing forward.
func wing(root: Vector2, e: float, rear: bool) -> void:
	var wr_ := clampf(float(p.get("wrap", 0.0)), 0.0, 1.0)
	var L := span * (0.9 if rear else 1.0)
	var dir := Vector2(-0.35, -e).normalized().lerp(Vector2(0.8, -0.2), wr_).normalized()
	var wrist := root + dir * L * 0.45
	var sweep := dir.rotated(-0.5 + wr_ * 1.6)
	var f1 := wrist + sweep * L * 0.6
	var f2 := wrist + sweep.rotated(-0.7 + wr_ * 0.9) * L * 0.55
	var f3 := wrist + sweep.rotated(-1.4 + wr_ * 1.5) * L * 0.45
	var flank := r(-4.6, 2.2)
	var mem: Variant = dk("membrane", 0.25) if rear else "membrane"
	var bone: Variant = dk("bone", 0.35) if rear else "bone"
	poly([root, wrist, f1, wrist.lerp((f1 + f2) * 0.5, 0.65), f2, wrist.lerp((f2 + f3) * 0.5, 0.65), f3, flank.lerp(f3, 0.4) + Vector2(0, 1.0), flank], mem)
	ln(root, wrist, bone, 1.3)
	ln(wrist, f1, bone, 0.8)
	ln(wrist, f2, bone, 0.7)
	ln(wrist, f3, bone, 0.6)
	dot(wrist, 0.8, "claw")


## Small hind legs trailing back, clawed feet curled.
func legs(rear: bool) -> void:
	var top := r(-3.0 if rear else -2.0, 3.4)
	var ft := top + Vector2(-2.6, 3.0) if not p.get("down", false) else top + Vector2(1.4, 1.6)
	ln(top, ft, dk("fur", 0.3) if rear else dk("fur", 0.1), 1.0)
	dln(ft, ft + Vector2(0.8, 0.8), "claw", 0.5)
	dln(ft, ft + Vector2(-0.4, 1.0), "claw", 0.5)


## The furry body and the head: ears, eyes, snout, and the fangs in the open mouth.
func body() -> void:
	var pts: Array = []
	for i in 16:
		var a := i * TAU / 16.0
		pts.append(r(cos(a) * 6.2 - 0.6, sin(a) * 4.4))
	poly(pts, "fur")
	dpoly([r(4.6, 0.6), r(3.2, 3.6), r(-1.2, 4.2), r(0.2, 1.2)], "fur2")
	var hc := r(5.8, -2.6)
	var hv := Vector2(1, 0).rotated(tilt * 0.6)
	var hn := Vector2(-hv.y, hv.x)
	dot(hc, 3.3, "fur")
	# the great ears
	for k in 2:
		var b0 := hc - hn * 2.2 - hv * (1.8 - k * 1.6)
		var s := sin(f.t * 3.0 + k) * 0.3
		poly([b0 - hv * 1.2, b0 - hn * (6.4 - k * 0.6) - hv * (1.4 + s), b0 + hv * 1.4], dk("fur", 0.2) if k == 0 else "fur")
		dpoly([b0 - hv * 0.5 - hn * 0.7, b0 - hn * (5.0 - k * 0.6) - hv * (1.1 + s), b0 + hv * 0.7 - hn * 0.7], "inner")
	# the snout and the jaw
	var jaw := float(p.get("jaw", 0.0))
	var sn := hc + hv * 2.8 + hn * 0.3
	poly([hc + hv * 1.0 - hn * 1.2, sn + hv * 1.0 - hn * 0.2, sn + hv * 0.8 + hn * 0.8, hc + hv * 1.2 + hn * 1.0], "fur")
	ddot(sn + hv * 0.9 - hn * 0.1, 0.4, "nose")
	var jv := hv.rotated(0.7 * jaw)
	var jb := hc + hv * 0.8 + hn * 1.0
	poly([jb, jb + jv * 2.6 + hn * 0.2, jb + hn * 1.2], dk("fur", 0.1))
	if jaw > 0.1:
		dpoly([sn + hv * 0.6 + hn * 0.8, jb + jv * 2.4 + hn * 0.1, jb + hv * 0.4], "mouth")
	# the fangs
	ln(sn + hv * 0.6 + hn * 0.7, sn + hv * 0.5 + hn * 1.8, "fang", 0.6)
	ln(sn + hv * 0.0 + hn * 0.7, sn + hv * -0.1 + hn * 1.6, "fang", 0.5)
	f._tip = f._tp(sn + hv * 0.6 + hn * 1.6)
	if p.get("squint", false):
		dln(hc + hv * 0.6 - hn * 0.6, hc + hv * 1.8 - hn * 0.4, "eye", 0.6)
	else:
		ddot(hc + hv * 1.2 - hn * 0.6, 0.7, "eye")
		ddot(hc + hv * 1.35 - hn * 0.75, 0.3, Color(1, 0.9, 0.9))
	f._eye = f._tp(hc + hv * 1.2 - hn * 0.6)
