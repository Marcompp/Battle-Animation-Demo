extends "res://scripts/characters/raptor.gd"
## A phoenix: a great bird of fire, crimson and gold, its wingtips and long tail plumes
## burning, a crest of flame on its head and a golden beak. It strikes with its talons and
## throws fire. "blaze" (0 to 1) wraps it in a glow of flame.


func _init() -> void:
	span = 14.0
	tall = 4.0


func poses() -> Dictionary:
	return {
		"idle": {"tilt": 0.0, "beat": 0.8},
		"ready": {"tilt": 6.0},
		"run": {"tilt": 18.0, "beat": 1.3, "hair": 4},
		"run2": {"tilt": 16.0, "beat": 1.3, "hair": 5},
		"windup": {"tilt": -18.0, "wing": 1.0, "talon": 0.4, "tang": 70.0},
		"slash": {"tilt": 16.0, "wing": -0.6, "talon": 1.0, "tang": 30.0},
		"lowwind": {"tilt": 20.0, "wing": 0.7, "talon": 0.2},
		"slash_up": {"tilt": -16.0, "wing": -0.4, "talon": 1.0, "tang": -10.0},
		"thrust": {"tilt": 10.0, "wing": -0.2, "talon": 1.0, "tang": 20.0},
		"crit_ready": {"tilt": -10.0, "wing": 1.0, "beak": 1.0, "blaze": 0.6},
		"crit_dash": {"tilt": 22.0, "wing": 0.3, "talon": 1.0, "tang": 15.0, "hair": 6, "blaze": 1.0},
		"plunge": {"tilt": 50.0, "wing": 0.9, "talon": 1.0, "tang": 60.0},
		"jump": {"tilt": -6.0, "wing": 1.0},
		"dodge": {"tilt": -24.0, "wing": 0.8},
		"hurt": {"tilt": -24.0, "wing": 0.4, "squint": true},
		"fallen": {"tilt": -16.0, "wing": -0.2, "squint": true, "down": true},
	}


func behind() -> void:
	var bz := float(p.get("blaze", 0.0))
	if bz > 0.0 and not mono:
		dot(ctr, 12.0 + sin(f.t * 9.0), Color(1.0, 0.55, 0.15, 0.22 * bz))
		dot(ctr, 8.0, Color(1.0, 0.85, 0.35, 0.22 * bz))
	# the long tail plumes, flickering at their ends
	var base := r(-6.0, 0.4)
	for i in 3:
		var s := sin(f.t * 6.0 + i * 1.7)
		var v := (-fwd).rotated(-0.15 + i * 0.18)
		var m := base + v * 7.0 + Vector2(-hf * 0.4, 1.0 + s * 0.6)
		var e := base + v * 14.0 + Vector2(-hf * 0.8, 2.6 + s * 1.4 + i)
		ribbon([base, m, e], "tail", 1.6, 0.6)
		dot(e, 1.2, "flame")
		ddot(e, 0.6, "flame2")


func wing(root: Vector2, e: float, rear: bool) -> void:
	super(root, e, rear)
	if p.get("fold", false) or mono:
		return
	# flames licking off the trailing edge
	var dir := Vector2(-0.45, -e).normalized()
	var wrist := root + dir * span * 0.45 + fwd * 2.0
	var tip := wrist + Vector2(-0.8, -e * 0.4).normalized() * span * 0.6
	for i in 3:
		var q := tip.lerp(root, 0.2 + i * 0.22)
		var fl := sin(f.t * 12.0 + i * 2.0) * 0.8
		dpoly([q + Vector2(-1.0, 0.6), q + Vector2(-2.2 - hf * 0.3, 3.0 + fl), q + Vector2(0.6, 1.2)], "flame" if not rear else dk("flame", 0.2))


func crest(hc: Vector2, hv: Vector2, hn: Vector2) -> void:
	for i in 3:
		var s := sin(f.t * 8.0 + i * 1.3) * 0.6
		var root := hc - hn * 2.0 - hv * (0.4 + i * 0.9)
		var tp := root - hn * (3.6 - i * 0.6) - hv * (2.0 + i * 1.2) + Vector2(-hf * 0.3, s)
		ribbon([root, root.lerp(tp, 0.5) + hv * 0.4, tp], "flame", 1.2, 0.4)
		ddot(tp, 0.5, "flame2")
