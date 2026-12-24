extends "res://scripts/characters/character.gd"
## A giant jellyfish drifting through the air: a glassy violet bell that pulses, a glow
## inside it, a scalloped rim, two frilled mouth arms and long trailing tentacles that
## sway and can reach out to sting.
##
## Pose keys: "lash" (0 to 1) reaches the tentacles out forward; "pulse" (0 to 1) squeezes
## the bell; "lift" (px up); "glow" (0 to 1, brighter); "down" (collapsed on the ground).

var ctr := Vector2.ZERO


func _init() -> void:
	tall = 10.0
	shadow = 11.0


func poses() -> Dictionary:
	return {
		"idle": {}, "ready": {"lash": 0.1}, "run": {"pulse": 0.8, "hair": 6}, "run2": {"pulse": 0.2, "hair": 6},
		"windup": {"pulse": 1.0, "lash": -0.4, "lift": 4.0}, "slash": {"lash": 1.0, "pulse": 0.0, "glow": 0.6},
		"lowwind": {"pulse": 0.8, "lash": -0.2}, "slash_up": {"lash": 0.8, "glow": 0.6},
		"hurt": {"pulse": 0.6, "lift": -2.0, "hair": -3}, "dodge": {"pulse": 1.0, "lift": 8.0, "hair": -4},
		"crit_ready": {"pulse": 1.0, "glow": 1.0, "lift": 6.0}, "crit_dash": {"pulse": 0.9, "hair": 8},
		"jump": {"pulse": 1.0, "lift": 8.0}, "plunge": {"lash": 0.6}, "through": {"lash": 0.9, "hair": 6},
		"flick": {"lash": 0.4}, "thrust_wind": {"pulse": 0.8, "lash": -0.3}, "thrust": {"lash": 1.0, "glow": 0.6},
		"charge": {"pulse": 0.6, "hair": 7}, "crouch_low": {"pulse": 0.4},
		"fallen": {"down": true},
	}


func draw(pose: Dictionary, cc: Color, flat: bool) -> void:
	p = animate(pose)
	col = cc
	mono = flat
	hf = float(p.get("hair", 0.0)) + sin(f.t * 3.0) * 1.0
	var down := bool(p.get("down", false))
	var pulse := clampf(float(p.get("pulse", 0.0)) + (sin(f.t * 3.4) * 0.5 + 0.5) * 0.35, 0.0, 1.0)
	var lash := float(p.get("lash", 0.0))
	var glow := float(p.get("glow", 0.0))
	ctr = Vector2(0, -6.0) if down else Vector2(0, -31.0 - sin(f.t * 1.7) * 1.6 - float(p.get("lift", 0.0)) + pulse * 1.4)
	var rx := 9.0 - pulse * 1.8 + (2.0 if down else 0.0)
	var ry := 9.0 + pulse * 1.6 - (5.0 if down else 0.0)
	# tentacles, from the rim down: they trail back as it moves and reach out to lash
	var tip := ctr
	for i in 6:
		var x0 := lerpf(-rx + 1.6, rx - 1.6, i / 5.0)
		var pts: Array = []
		var L := 26.0 if not down else 10.0
		for k in 7:
			var q := k / 6.0
			var sway := sin(f.t * 2.0 + i * 1.3 + q * 3.0) * 1.6 * q
			var hang := Vector2(x0 - hf * q * 1.4 + sway, q * L)
			var reach := Vector2(x0 + q * (24.0 + i * 1.2), q * (6.0 + i * 1.4) + sin(q * PI) * -3.0)
			var pt := hang.lerp(reach, clampf(lash, 0.0, 1.0)) if lash >= 0.0 else hang + Vector2(lash * q * 6.0, 0)
			if down:
				pt = Vector2(x0 * (1.0 + q * 1.4), minf(q * 4.0, 5.0))
			pts.append(ctr + pt)
		ribbon(pts, "tentacle" if i % 2 == 0 else dk("tentacle", 0.2), 0.9, 0.4)
		if i == 5:
			tip = pts[6]
	# the frilled mouth arms, thicker and shorter
	for s in [-1.0, 1.0]:
		var pts: Array = []
		for k in 5:
			var q := k / 4.0
			var w := sin(f.t * 2.6 + q * 4.0 + s) * 1.4
			var pt := Vector2(s * 2.0 + w - hf * q, q * 15.0)
			if lash > 0.0:
				pt = pt.lerp(Vector2(q * 14.0, q * 6.0 + w), lash * 0.6)
			if down:
				pt = Vector2(s * 2.0 + q * 4.0 * s, minf(q * 3.0, 4.0))
			pts.append(ctr + pt)
		ribbon(pts, "arms", 2.2, 1.0)
		for k in range(1, 5):
			dln(pts[k] + Vector2(-1.2, 0), pts[k] + Vector2(1.2, 0.4), dk("arms", -0.2), 0.5)
	# the bell: a dome, a scalloped rim, the glow inside
	var dome: Array = []
	for i in 13:
		var a := PI + PI * i / 12.0
		dome.append(ctr + Vector2(cos(a) * rx, sin(a) * ry))
	for i in 6:
		var x := lerpf(rx, -rx, (i + 0.5) / 6.0)
		dome.append(ctr + Vector2(x, 1.4 + (0.6 if i % 2 == 0 else 0.0)))
	poly(dome, "bell")
	dpoly([ctr + Vector2(-rx * 0.6, -ry * 0.3), ctr + Vector2(0, -ry * 0.8), ctr + Vector2(rx * 0.6, -ry * 0.3), ctr + Vector2(0, -0.6)], Color(f.pal["glow"], 0.35 + glow * 0.5))
	for k in [-0.45, 0.0, 0.45]:
		dln(ctr + Vector2(rx * k * 0.4, -ry * 0.3), ctr + Vector2(rx * k * 1.3, 0.6), dk("bell", -0.35), 0.5)
	ddot(ctr + Vector2(-rx * 0.3, -ry * 0.62), 1.2, Color(1, 1, 1, 0.5))
	f._eye = f._tp(ctr + Vector2(2.0, -ry * 0.4))
	f._tip = f._tp(tip)
