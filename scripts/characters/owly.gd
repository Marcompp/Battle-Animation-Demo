extends "res://scripts/characters/owlkin.gd"
## An owly: a round little owlet in tawny brown with a cream belly, amber eyes and a red
## scarf whose ends fly behind it. It fights with its talons, flying in for every blow.


func _init() -> void:
	rb = 6.6


func poses() -> Dictionary:
	return {
		"idle": {"lean": 0, "crouch": 1, "stance": 3},
		"ready": {"lean": 6, "crouch": 2, "stance": 4},
		"run": {"lean": 16, "fly": 1.0, "hair": 5},
		"run2": {"lean": 14, "fly": 1.0, "hair": 6},
		"windup": {"lean": -12, "fly": 1.0, "spread": 1.0},
		"slash": {"lean": 22, "fly": 1.0, "kick": 1.0, "kang": 15},
		"lowwind": {"lean": 14, "crouch": 6, "stance": 5},
		"slash_up": {"lean": -8, "fly": 0.8, "kick": 1.0, "kang": -30},
		"thrust": {"lean": 26, "fly": 1.0, "kick": 1.0, "kang": 5},
		"crit_ready": {"lean": -4, "crouch": 0, "stance": 3, "spread": 1.0, "glare": 0.4},
		"crit_dash": {"lean": 30, "fly": 1.0, "kick": 1.0, "kang": 30, "hair": 7},
		"plunge": {"lean": 34, "fly": 1.0, "kick": 1.0, "kang": 40, "hair": 6},
		"jump": {"lean": -6, "fly": 1.0},
		"dodge": {"lean": -22, "fly": 0.6, "hair": 6},
		"hurt": {"lean": -24, "crouch": 3, "squint": 1.0},
		"fallen": {"tilt": -70.0, "crouch": 4, "squint": 1.0},
	}


func behind() -> void:
	# the scarf's ends, streaming back
	var s := sin(f.t * 6.0) * 0.8
	var k := o(-1.6, 0.2)
	ribbon([k, k + Vector2(-3.0 - hf * 0.6, 1.0 + s), k + Vector2(-6.0 - hf * 1.2, 0.4 - s)], "scarf", 1.4, 0.8)


func front() -> void:
	# the scarf, round the place a neck would be
	ln(o(-4.6, 0.4), o(5.0, -0.6), "scarf", 1.5)
	dln(o(-4.4, 0.0), o(4.8, -1.0), dk("scarf", 0.3), 0.5)
