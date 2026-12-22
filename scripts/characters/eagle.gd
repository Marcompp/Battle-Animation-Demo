extends "res://scripts/characters/raptor.gd"
## An eagle: a giant one, dark brown with a white head and tail, a hooked yellow beak and
## yellow feet with black talons. It hangs in the air, beating its wings, and strikes with
## its talons.


func _init() -> void:
	span = 15.0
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
		"crit_ready": {"tilt": -10.0, "wing": 1.0, "beak": 1.0},
		"crit_dash": {"tilt": 22.0, "wing": 0.3, "talon": 1.0, "tang": 15.0, "hair": 6},
		"plunge": {"tilt": 50.0, "wing": 0.9, "talon": 1.0, "tang": 60.0},
		"jump": {"tilt": -6.0, "wing": 1.0},
		"dodge": {"tilt": -24.0, "wing": 0.8},
		"hurt": {"tilt": -24.0, "wing": 0.4, "squint": true},
		"fallen": {"tilt": -16.0, "wing": -0.2, "squint": true, "down": true},
	}
