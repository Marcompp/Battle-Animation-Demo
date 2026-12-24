extends "res://scripts/characters/character.gd"
## Not a character: the chainsaw the batch 17 sawyers share, the serial killer and the
## chainsaw low elf (no class is called "sawyer", so nobody is drawn by this file itself),
## as gunner.gd is for the batch 7 shooters. The front hand holds the rear grip, and the rear
## hand takes the top handle unless the pose aims it with "arm2".
##
## Pose key "rev" (0 to 1) runs the chain fast and shakes the saw in the hands, with exhaust.
## Palette keys: "saw" (the engine housing), "bar" (the guide bar), "chain", and "glow" if the
## engine has a magitek crystal in it.


## How a sawyer holds the saw in the shared poses: low at the hip, the bar up and forward.
func saw_poses() -> Dictionary:
	return {
		"idle": {"lean": 8, "crouch": 2, "stance": 5, "arm": 70, "sword": -22},
		"ready": {"lean": 14, "crouch": 3, "stance": 8, "arm": 46, "sword": -8},
		"run": {"lean": 30, "crouch": 3, "stance": 8, "arm": 62, "sword": -6, "hair": 4},
		"run2": {"lean": 28, "crouch": 1, "stance": 3, "arm": 58, "sword": -10, "hair": 5},
		"windup": {"lean": -8, "crouch": 2, "stance": 8, "arm": -120, "sword": -150},
		"slash": {"lean": 30, "crouch": 5, "stance": 11, "arm": 40, "sword": 46},
		"lowwind": {"lean": 20, "crouch": 5, "stance": 10, "arm": 115, "sword": 150},
		"slash_up": {"lean": -4, "crouch": 1, "stance": 8, "arm": -50, "sword": -72},
		"thrust_wind": {"lean": -6, "crouch": 3, "stance": 9, "arm": 120, "sword": -4},
		"thrust": {"lean": 26, "crouch": 4, "stance": 13, "arm": 18, "sword": 2, "ext": 0.8},
		"crit_ready": {"lean": 2, "crouch": 1, "stance": 6, "arm": -40, "sword": -70, "rev": 1.0},
		"crit_dash": {"lean": 40, "crouch": 6, "stance": 13, "arm": 40, "sword": 6, "rev": 1.0},
		"charge": {"lean": 36, "crouch": 5, "stance": 12, "arm": 30, "sword": 4, "rev": 1.0},
		"jump": {"lean": -8, "arm": -60, "sword": -80},
		"hurt": {"arm": 82, "sword": 112},
		"fallen": {"arm": 100, "sword": 160},
	}


## The rear hand on the top handle.
func _skeleton() -> void:
	super()
	if not p.has("arm2"):
		var n := Vector2(sw.y, -sw.x)
		back = hand + sw * 2.4 + n * 3.0


## The chainsaw held by its rear grip at "at", pointing along d, its bar "length" long.
## Sets the tip at the nose of the bar and returns it.
func chainsaw(at: Vector2, d: Vector2, length: float) -> Vector2:
	var rev := float(p.get("rev", 0.0))
	if rev > 0.0:
		at += Vector2(sin(f.t * 97.0), cos(f.t * 83.0)) * 0.35 * rev
	var n := Vector2(d.y, -d.x)  # up, when the saw is level
	var b0 := at + d * 5.0  # where the bar leaves the engine
	var nose := b0 + d * length
	# the bar, wrapped in its chain
	ln(b0, nose, "chain", 2.8)
	dot(nose, 1.4, "chain")
	dln(b0 + d * 0.4, nose - d * 0.2, "bar", 1.6)
	ddot(nose, 0.7, "bar")
	# the teeth running round it
	var ph := fmod(f.t * (1.5 + rev * 10.0), 1.0)
	var teeth := int(length / 1.6)
	for i in teeth:
		var q := (i + ph) / teeth
		ddot(b0.lerp(nose, q) + n * 1.35, 0.32, dk("chain", -0.5))
		ddot(nose.lerp(b0, q) - n * 1.35, 0.32, dk("chain", -0.5))
	# the engine: a squat housing ahead of the grip, with the top handle over it
	poly([at - d * 0.6 - n * 1.2, at + d * 5.6 - n * 1.6, at + d * 6.0 + n * 1.4, at + d * 4.4 + n * 2.4, at + d * 0.8 + n * 2.2, at - d * 0.8 + n * 0.8], "saw")
	dpoly([at + d * 0.8 + n * 2.0, at + d * 4.4 + n * 2.2, at + d * 5.4 + n * 1.2, at + d * 1.0 + n * 1.0], dk("saw", -0.25))
	dln(at + d * 2.0 - n * 0.6, at + d * 4.6 - n * 0.8, dk("saw", 0.35), 0.5)  # cooling slots
	ln(at + d * 1.2 + n * 2.2, at + d * 1.8 + n * 3.8, "grip", 0.9)
	ln(at + d * 1.8 + n * 3.8, at + d * 4.0 + n * 3.6, "grip", 0.9)
	ln(at + d * 4.0 + n * 3.6, at + d * 4.4 + n * 2.3, "grip", 0.9)
	if f.pal.has("glow"):
		ddot(at + d * 3.2 + n * 0.4, 1.0, dk("glow", 0.3))
		ddot(at + d * 3.2 + n * 0.4, 0.6, "glow")
	# exhaust, while it runs hard
	if rev > 0.5 and not mono:
		for i in 2:
			var k := fmod(f.t * 2.2 + i * 0.5, 1.0)
			dot(at + d * 0.2 + n * (1.6 + k * 5.0) - d * k * 2.0, 0.7 + k * 1.2, Color(0.7, 0.7, 0.72, 0.5 * (1.0 - k)))
	f._tip = tp(nose + d * 1.2)
	return nose
