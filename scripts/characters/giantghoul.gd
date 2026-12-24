extends "res://scripts/characters/ghoulkin.gd"
## A giant ghoul: an unstable ghoul that has swallowed many souls, all fighting for control
## inside. A huge black mass with one great mask on its front, and smaller masks and clawed
## arms pushing out of it all over, each with a mind of its own.

const GS := 2.4  ## times the size of the plain ghoul


func _init() -> void:
	super()
	hefty = true
	tall = 12.0
	arm_len = 5.0


func poses() -> Dictionary:
	return {
		"idle": {"lean": 4, "crouch": 1, "arm": 40, "arm2": 150, "jaw": 0.0},
		"ready": {"lean": 10, "crouch": 2, "arm": 20, "arm2": 160, "jaw": 0.1},
		"run": {"lean": 14, "crouch": 3, "arm": 50, "arm2": 165, "hair": 3, "jaw": 0.1},
		"run2": {"lean": 12, "crouch": 1, "arm": 56, "arm2": 160, "hair": 4, "jaw": 0.0},
		"windup": {"lean": -10, "crouch": 0, "arm": -80, "arm2": 120, "jaw": 1.0},
		"lowwind": {"lean": 14, "crouch": 4, "arm": 80, "arm2": 170, "jaw": 0.8},
		"slash": {"lean": 22, "crouch": 3, "arm": 30, "arm2": 170, "jaw": 0.2},
		"slash_up": {"lean": 2, "crouch": 0, "arm": -50, "arm2": 150, "jaw": 0.2},
		"thrust": {"lean": 22, "crouch": 3, "arm": 10, "arm2": 170, "jaw": 0.6},
		"crit_ready": {"lean": -6, "crouch": 0, "arm": -40, "arm2": 120, "jaw": 0.7},
		"jump": {"lean": 6, "crouch": 0, "arm": -30, "arm2": 140, "jaw": 0.6},
		"dodge": {"lean": -16, "crouch": 3, "arm": 60, "arm2": 160, "hair": 3, "jaw": 0.0},
		"hurt": {"lean": -14, "crouch": 3, "arm": 80, "arm2": 160, "jaw": 0.5},
		"fallen": {"lean": -6, "crouch": 7, "arm": 100, "arm2": 170, "jaw": 0.7},
	}


func draw(pose: Dictionary, c0: Color, flat: bool) -> void:
	p = animate(pose)
	col = c0
	mono = flat
	blob(GS)


func inner(mr: float) -> void:
	# the swallowed: arms clawing their way out of the top and back
	for k in 2:
		var root := bp([-3.8, -5.6][k], [14.0, 8.0][k])
		var ang := deg_to_rad([-110.0, -160.0][k] + sin(f.t * (1.6 + k * 0.5) + k) * 14.0)
		var tip2 := root + Vector2.from_angle(ang) * (4.0 + k) * 1.6
		ribbon([root, root.lerp(tip2, 0.5) + Vector2(sin(f.t * 3.0 + k), 0), tip2], "shade", 2.2, 1.0)
		claws(tip2, Vector2.from_angle(ang), 1.1)
	# and their masks, half sunk in it, each mouthing on its own
	var sub := [[-2.2, 11.6, 1.2, -1.0, 0.3], [-3.6, 5.2, 1.1, 1.0, -0.2], [0.8, 5.0, 0.9, 1.0, 0.4]]
	for k in sub.size():
		var m: Array = sub[k]
		var jaw := 0.5 + 0.5 * sin(f.t * (2.0 + k * 0.7) + k * 2.0)
		mask(bp(m[0], m[1]), m[2], jaw, mr + float(m[4]), m[3])
