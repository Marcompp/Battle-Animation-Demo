extends "res://scripts/characters/ghoulkin.gd"
## A ghoul: a corrupted spirit from the underworld, a shapeless black shadow about half as
## tall as a man, with a white bone mask on its front and two clawed tendrils. It bites.


func _init() -> void:
	super()
	arm_len = 5.0


func poses() -> Dictionary:
	return {
		"idle": {"lean": 6, "crouch": 1, "arm": 40, "arm2": 150, "jaw": 0.0},
		"ready": {"lean": 16, "crouch": 2, "arm": 20, "arm2": 160, "jaw": 0.1},
		"run": {"lean": 26, "crouch": 3, "arm": 60, "arm2": 170, "hair": 5, "jaw": 0.1},
		"run2": {"lean": 22, "crouch": 1, "arm": 70, "arm2": 165, "hair": 6, "jaw": 0.0},
		"windup": {"lean": -14, "crouch": 0, "arm": -60, "arm2": 120, "jaw": 1.0},
		"lowwind": {"lean": 20, "crouch": 5, "arm": 80, "arm2": 170, "jaw": 0.8},
		"slash": {"lean": 34, "crouch": 3, "arm": 10, "arm2": 170, "jaw": 0.15},
		"slash_up": {"lean": 4, "crouch": 0, "arm": -50, "arm2": 150, "jaw": 0.15},
		"thrust": {"lean": 36, "crouch": 3, "arm": 0, "arm2": 170, "jaw": 0.5},
		"crit_ready": {"lean": -8, "crouch": 0, "arm": -40, "arm2": 120, "jaw": 0.6},
		"jump": {"lean": 10, "crouch": 0, "arm": -30, "arm2": 140, "jaw": 0.6},
		"dodge": {"lean": -26, "crouch": 4, "arm": 60, "arm2": 160, "hair": 5, "jaw": 0.0},
		"hurt": {"lean": -22, "crouch": 3, "arm": 80, "arm2": 160, "jaw": 0.4},
		"fallen": {"lean": -10, "crouch": 7, "arm": 100, "arm2": 170, "jaw": 0.6},
	}


func draw(pose: Dictionary, c0: Color, flat: bool) -> void:
	p = animate(pose)
	col = c0
	mono = flat
	blob(1.0)
