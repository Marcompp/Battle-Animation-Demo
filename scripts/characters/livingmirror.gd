extends "res://scripts/characters/character.gd"
## The living mirror, the one a queen would ask questions of: a tall oval glass in a gilded
## frame, up on two clawed feet, with a pale face looking out of the smoke in it. Draws itself
## whole. It gets about by rocking from foot to foot. The glass cracks when it is down to half
## its HP.
##
## Pose keys: "tilt" (degrees, forward is +), "hop" (px up), "lunge" (px forward), "rock" (true:
## walking), "mouth" (0 to 1), "glow" (0 to 1, the glass alight), "crack" (0 to 1), "hollow" (true:
## the glass is gone out of the frame), "noface" (true), "scowl" (0 to 1).

var ang := 0.0
var off := Vector2.ZERO

const RX := 8.6  ## the frame's half width and height, and its middle
const RY := 12.6
const CY := -20.0


func _init() -> void:
	tall = 6.0
	shadow = 10.0


func poses() -> Dictionary:
	return {
		"idle": {"tilt": 0}, "ready": {"tilt": 3, "scowl": 0.4},
		"run": {"rock": true, "tilt": 6}, "run2": {"rock": true, "tilt": 6},
		"cast": {"tilt": -7, "glow": 0.4, "scowl": 0.6, "mouth": 0.3},
		"cast_up": {"tilt": 9, "lunge": 2, "glow": 1.0, "scowl": 1.0, "mouth": 1.0},
		"windup": {"tilt": -14, "scowl": 1.0}, "slash": {"tilt": 20, "lunge": 3, "scowl": 1.0, "mouth": 0.7},
		"lowwind": {"tilt": -10, "scowl": 0.8}, "slash_up": {"tilt": 14, "lunge": 3, "hop": 3, "scowl": 1.0},
		"thrust_wind": {"tilt": -10, "scowl": 0.8}, "thrust": {"tilt": 14, "lunge": 4, "scowl": 1.0, "mouth": 0.6},
		"charge": {"tilt": 16, "rock": true, "scowl": 1.0}, "crit_dash": {"tilt": 16, "rock": true, "scowl": 1.0},
		"through": {"tilt": 16, "scowl": 1.0}, "plunge": {"tilt": 16, "scowl": 1.0},
		"crit_ready": {"tilt": -3, "hop": 1, "glow": 0.7, "mouth": 0.8, "scowl": 1.0},
		"hurt": {"tilt": -15, "lunge": -2, "mouth": 0.8, "crack": 0.45},
		"dodge": {"tilt": -20, "lunge": -5, "hop": 3},
		"jump": {"hop": 5, "tilt": -4}, "crouch_low": {"tilt": 8, "scowl": 0.5}, "flick": {"tilt": 4},
		"fallen": {"tilt": -84, "hop": 7, "lunge": 9, "crack": 1.0, "mouth": 0.5, "still": true},
	}


## A point of the mirror, tilted about its feet: x forward, y down from the ground line.
func pt(x: float, y: float) -> Vector2:
	return Vector2(x, y).rotated(ang) + off


## An ellipse's points about the middle of the glass.
func oval(rx: float, ry: float, n := 24) -> Array:
	var out: Array = []
	for i in n:
		var t := i * TAU / n
		out.append(pt(cos(t) * rx, CY + sin(t) * ry))
	return out


func draw(pose: Dictionary, cc: Color, flat: bool) -> void:
	p = animate(pose)
	col = cc
	mono = flat
	var tilt := float(p.get("tilt", 0.0))
	var hop := float(p.get("hop", 0.0))
	if p.get("rock", false):
		var s := sin(f.t * 15.0)
		tilt += s * 7.0
		hop += absf(s) * 2.0
	elif not p.get("still", false):
		tilt += sin(f.t * 1.7) * 0.8
	ang = deg_to_rad(tilt)
	off = Vector2(float(p.get("lunge", 0.0)), -hop)
	feet()
	crest()
	poly(oval(RX, RY), "gold")
	dpoly(oval(RX - 0.8, RY - 0.8), "gold_hi")
	dpoly(oval(RX - 1.3, RY - 1.3), "gold")
	dpoly(oval(RX - 2.0, RY - 2.0), "gold2")
	if not mono:
		beads()
		glass()
	f._tip = tp(pt(RX - 3.0, CY))
	f._eye = tp(pt(2.6, CY - 2.6))


## Two bowed legs ending in claws, each round a ball, and the turned stem between them.
func feet() -> void:
	for s: float in [-1.0, 1.0]:
		var k: Variant = "gold2" if s < 0.0 else "gold"
		ribbon([pt(s * 1.6, -9.0), pt(s * 5.0, -7.4), pt(s * 6.4, -4.2), pt(s * 7.2, -1.6)], k, 3.0, 2.2)
		dot(pt(s * 7.6, -1.3), 1.6, k)
		for i in 3:
			ln(pt(s * 7.2 + i - 1.0, -1.8), pt(s * 7.6 + (i - 1) * 1.9, 0.0), k, 0.9)
		ddot(pt(s * 7.8, -1.0), 0.8, "band")
	dot(pt(0, -7.4), 2.4, "gold2")
	ddot(pt(0.4, -7.8), 1.1, "gold_hi")


## The top of the frame: a fan of gilt leaves with a red stone in it, and a scroll at each side.
func crest() -> void:
	var top := CY - RY
	for i in 5:
		var a := deg_to_rad(-90.0 + (i - 2) * 33.0)
		var l: float = [4.0, 5.4, 6.6, 5.4, 4.0][i]
		var u := Vector2.from_angle(a)
		var n := u.orthogonal()
		var c0 := Vector2(0, top + 1.0)
		var pts: Array = []
		for v: Vector2 in [c0 - n * 1.5, c0 + u * l * 0.6 - n * 1.7, c0 + u * l, c0 + u * l * 0.6 + n * 1.7, c0 + n * 1.5]:
			pts.append(pt(v.x, v.y))
		poly(pts, "gold" if i % 2 == 0 else "gold2")
	dot(pt(0, top - 0.4), 1.8, "gold")
	ddot(pt(0, top - 0.4), 1.2, "band")
	ddot(pt(-0.4, top - 0.8), 0.4, Color(1, 1, 1))
	for s: float in [-1.0, 1.0]:
		for q: Vector2 in [Vector2(RX + 0.4, CY - 4.0), Vector2(RX + 0.8, CY + 1.5), Vector2(RX - 1.4, CY + 8.0)]:
			dot(pt(s * q.x, q.y), 1.7, "gold")
			ddot(pt(s * q.x, q.y), 0.7, "gold2")


## Studs of light round the frame.
func beads() -> void:
	for i in 12:
		var t := i * TAU / 12.0 + 0.26
		ddot(pt(cos(t) * (RX - 1.0), CY + sin(t) * (RY - 1.0)), 0.45, "gold_hi")


## What is in the glass: dark, smoke going round, the face, the light and the cracks.
func glass() -> void:
	var rx := RX - 2.4
	var ry := RY - 2.4
	if p.get("hollow", false):
		poly(oval(rx, ry), "void")
		# splinters left standing in the frame
		for i in 9:
			var t := i * TAU / 9.0 + 0.3
			var l := 0.55 + 0.17 * (i % 3)
			poly([pt(cos(t - 0.2) * rx, CY + sin(t - 0.2) * ry), pt(cos(t) * rx * l, CY + sin(t) * ry * l), pt(cos(t + 0.16) * rx, CY + sin(t + 0.16) * ry)], "glass_hi")
		return
	poly(oval(rx, ry), "coat")
	for i in 3:
		var y := CY + 5.6 - i * 5.4
		var s := sin(f.t * 1.1 + i * 2.1)
		var q: Color = f.pal["smoke"]
		ribbon([pt(-rx * 0.72, y + s), pt(-1.8, y - 1.8 - s), pt(1.8, y + 1.2 + s), pt(rx * 0.7, y - 1.0 - s)], Color(q, 0.5), 2.4, 1.2)
	if not p.get("noface", false):
		mask()
	var glow := float(p.get("glow", 0.0))
	if glow > 0.0:
		poly(oval(rx, ry), Color(0.85, 0.97, 1.0, glow * 0.5))
	# the light lying across it
	poly([pt(-4.6, CY - 3.2), pt(-1.0, CY - 8.4), pt(0.4, CY - 8.8), pt(-5.0, CY - 0.4)], Color(1, 1, 1, 0.34))
	var crack := float(p.get("crack", 0.0))
	if f.hp * 2 <= f.max_hp:
		crack = maxf(crack, 0.55)
	if crack > 0.0:
		var c0 := Vector2(-1.6, CY - 3.0)
		for i in 7:
			var u := Vector2.from_angle(i * TAU / 7.0 + 0.5)
			var a1 := c0 + u * 4.2 * crack
			var a2 := a1 + u.rotated(0.5 if i % 2 == 0 else -0.5) * 5.6 * crack
			# kept inside the glass
			var r := Vector2(a2.x / rx, (a2.y - CY) / ry).length()
			if r > 0.96:
				a2 = Vector2(a2.x / r, CY + (a2.y - CY) / r) * Vector2(0.96, 1.0)
			ln(pt(c0.x, c0.y), pt(a1.x, a1.y), "glass_hi", 0.7)
			ln(pt(a1.x, a1.y), pt(a2.x, a2.y), "glass_hi", 0.6)


## The face: a long pale mask with hollow eyes, turned a little toward the foe.
func mask() -> void:
	var m := float(p.get("mouth", 0.0))
	var w := float(p.get("scowl", 0.0))
	var x := 0.9
	var y := CY + 0.2 + sin(f.t * 1.3) * 0.3
	poly([pt(x - 3.4, y - 4.6), pt(x - 1.6, y - 6.6), pt(x + 1.6, y - 6.6), pt(x + 3.3, y - 4.6), pt(x + 3.4, y - 0.6), pt(x + 2.0, y + 4.2 + m), pt(x + 0.4, y + 6.0 + m), pt(x - 1.4, y + 4.4 + m), pt(x - 3.4, y - 0.4)], "face")
	poly([pt(x - 3.4, y - 4.6), pt(x - 1.8, y - 6.4), pt(x - 2.0, y + 0.4), pt(x - 1.0, y + 4.6 + m), pt(x - 1.6, y + 4.2 + m), pt(x - 3.4, y - 0.4)], "face2")
	for s: float in [-1.0, 1.0]:
		var e := Vector2(x + 0.3 + s * 1.6, y - 2.2)
		poly([pt(e.x - 1.2, e.y), pt(e.x, e.y - 1.1), pt(e.x + 1.2, e.y), pt(e.x, e.y + 0.9)], "void")
		ddot(pt(e.x + 0.3, e.y), 0.5, "eye")
		# the brows come down in the middle as it frowns
		ln(pt(e.x - s * 1.2, e.y - 1.7 + w * 0.9), pt(e.x + s * 1.4, e.y - 2.1 - w * 0.5), "void", 0.7)
	ln(pt(x + 0.5, y - 1.2), pt(x + 0.8, y + 0.8), "face2", 0.7)
	if m > 0.1:
		poly([pt(x - 0.9, y + 2.6), pt(x + 0.4, y + 2.2), pt(x + 1.7, y + 2.6), pt(x + 1.3, y + 3.2 + m * 1.6), pt(x - 0.5, y + 3.2 + m * 1.6)], "void")
	else:
		ln(pt(x - 1.0, y + 3.0), pt(x + 1.7, y + 2.9), "void", 0.7)
