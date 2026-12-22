extends "res://scripts/characters/character.gd"
## A shark that swims through the air: a grey spindle of a body with a white belly, a tall
## dorsal fin, a forked tail that sweeps side to side, gill slits, a flat black eye, and
## an underslung mouth full of rows of teeth.
##
## Pose keys: "maw" (0 to 1), "tilt" (degrees, + nose down), "swim" (tail beat speed),
## "roll" (radians, turns it over along its length: a death roll), "lift" (px up),
## "squint", "down" (lying on the ground).

var ctr := Vector2.ZERO
var tilt := 0.0
var roll := 0.0


func _init() -> void:
	tall = 8.0
	shadow = 13.0
	K = 1.9
	hefty = true


func poses() -> Dictionary:
	return {
		"idle": {"tilt": 0.0, "swim": 1.0}, "ready": {"tilt": 4.0, "maw": 0.1},
		"run": {"tilt": 6.0, "swim": 2.2, "hair": 4}, "run2": {"tilt": 4.0, "swim": 2.2, "hair": 5},
		"windup": {"tilt": -14.0, "maw": 0.7, "lift": 3.0}, "slash": {"tilt": 10.0, "maw": 1.0},
		"lowwind": {"tilt": 14.0, "maw": 0.4}, "slash_up": {"tilt": -18.0, "maw": 1.0},
		"hurt": {"tilt": -16.0, "maw": 0.4, "squint": true}, "dodge": {"tilt": -20.0, "lift": 6.0},
		"crit_ready": {"tilt": -10.0, "maw": 1.0, "swim": 2.0}, "crit_dash": {"tilt": 6.0, "maw": 1.0, "swim": 3.0, "hair": 7},
		"jump": {"tilt": -24.0, "maw": 0.6, "swim": 2.0}, "plunge": {"tilt": 40.0, "maw": 1.0},
		"through": {"tilt": 4.0, "maw": 1.0, "swim": 3.0}, "flick": {}, "thrust_wind": {"tilt": -8.0, "maw": 0.5},
		"thrust": {"tilt": 6.0, "maw": 1.0}, "charge": {"tilt": 8.0, "maw": 0.8, "swim": 3.0}, "crouch_low": {"tilt": 10.0},
		"fallen": {"down": true, "squint": true},
	}


## A point of the body from its middle: x forward, y down; rolled, then tilted.
func P(x: float, y: float) -> Vector2:
	return ctr + Vector2(x, y * cos(roll)).rotated(tilt)


func draw(pose: Dictionary, cc: Color, flat: bool) -> void:
	p = animate(pose)
	col = cc
	mono = flat
	hf = float(p.get("hair", 0.0)) + sin(f.t * 7.0) * 0.6
	var down := bool(p.get("down", false))
	tilt = deg_to_rad(float(p.get("tilt", 0.0)))
	roll = float(p.get("roll", 0.0))
	var bob := sin(f.t * 2.4) * 1.4
	ctr = Vector2(0, -5.0) if down else Vector2(0, -12.5 - bob - float(p.get("lift", 0.0)))
	if down:
		tilt = deg_to_rad(4.0)
		roll = 2.6
	var sp := float(p.get("swim", 1.0))
	var wag := sin(f.t * 5.0 * sp) * (0.0 if down else 1.0)
	var belly_up := cos(roll) < 0.0
	var top_k := "belly" if belly_up else "fur"
	var bot_k := "fur" if belly_up else "belly"
	# far pectoral fin
	poly([P(3.0, 2.0), P(-1.0, 2.6), P(-2.0, 7.0)], dk("fur", 0.25))
	# tail: two lobes, sweeping
	var tb := P(-13.0, 0.0)
	poly([P(-11.0, -1.4), tb + Vector2(-5.0, -7.0 + wag * 1.6 - hf * 0.1).rotated(tilt), tb + Vector2(-2.6, 0.0).rotated(tilt), P(-11.0, 1.0)], dk(top_k, 0.1))
	poly([P(-11.0, 0.4), tb + Vector2(-2.6, 0.0).rotated(tilt), tb + Vector2(-4.0, 5.0 + wag * 1.2).rotated(tilt), P(-11.0, 1.4)], dk(top_k, 0.2))
	# dorsal fin
	poly([P(-1.0, -3.6), P(2.6, -3.8), P(-2.6, -10.0 + wag * 0.2)], top_k)
	# the body: upper and lower halves
	var o := clampf(float(p.get("maw", 0.0)), 0.0, 1.0)
	poly([P(13.0, -0.4), P(10.0, -3.4), P(3.0, -4.6), P(-6.0, -3.2), P(-12.0, -0.8), P(-12.0, 0.6), P(-6.0, 2.4), P(4.0, 3.4), P(9.0, 2.0)], top_k)
	dpoly([P(10.0, 0.6), P(9.0, 2.0), P(4.0, 3.4), P(-6.0, 2.4), P(-11.0, 0.6), P(-4.0, 1.0), P(4.0, 1.2)], bot_k)
	# the mouth: an underslung jaw that drops, with rows of teeth
	var j0 := P(5.0, 2.2)
	var jt := P(11.0, 2.0 + o * 3.6)
	poly([j0, P(11.6, 1.2), jt, P(5.0, 3.4 + o * 1.2)], bot_k)
	if o > 0.2:
		dpoly([P(5.6, 1.6), P(11.8, 0.6), P(11.2, 1.8 + o * 3.2), P(5.6, 2.8)], "mouth")
		for i in 4:
			var x := 6.4 + i * 1.4
			dpoly([P(x, 1.2 - i * 0.12), P(x + 0.8, 1.2 - i * 0.12), P(x + 0.4, 2.2)], "fang")
			dpoly([P(x, 2.0 + o * 3.0 * (x - 5.0) / 6.0), P(x + 0.8, 2.0 + o * 3.0 * (x - 5.0) / 6.0), P(x + 0.4, 1.0 + o * 3.0 * (x - 5.0) / 6.0)], "fang")
	# gill slits, the eye
	for i in 3:
		dln(P(3.0 - i * 1.2, -1.6), P(2.6 - i * 1.2, 1.0), dk("fur", 0.3), 0.5)
	var ey := P(8.6, -1.4)
	if p.get("squint", false) or down:
		dln(ey + Vector2(-0.6, 0), ey + Vector2(0.6, 0.2), "eye", 0.6)
	else:
		ddot(ey, 0.8, "eye")
	f._eye = tp(ey)
	# near pectoral fin
	poly([P(4.0, 2.2), P(0.0, 2.8), P(-1.6, 8.0 + wag * 0.3)], "fur")
	f._tip = tp(P(11.0, 1.8 + o * 1.8))
