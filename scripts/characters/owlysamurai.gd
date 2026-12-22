extends "res://scripts/characters/owlkin.gd"
## An owly samurai: a round grey owlet with a white facial disc and a stern brow, under a
## wide straw cone hat, a crimson sash round his middle. He keeps to the ground and keeps
## his katana under one wing: "sheathed" holds it in its black scabbard there, and "out"
## (0 to 1) shows how much of the blade is drawn.


func _init() -> void:
	rb = 6.8
	arm_wing = true


func poses() -> Dictionary:
	return {
		"idle": {"lean": 2, "crouch": 1, "stance": 3, "arm": 80, "sword": -10, "sheathed": true},
		"ready": {"lean": 6, "crouch": 2, "stance": 4, "arm": 30, "sword": -40},
		"run": {"lean": 14, "crouch": 2, "stance": 6, "arm": 90, "sword": 170, "hop": 1.5},
		"run2": {"lean": 12, "crouch": 1, "stance": 2, "arm": 96, "sword": 172},
		"windup": {"lean": -8, "arm": -120, "sword": -150},
		"slash": {"lean": 20, "arm": 30, "sword": 60},
		"lowwind": {"lean": 16, "crouch": 5, "arm": 120, "sword": 160},
		"slash_up": {"lean": -6, "arm": -70, "sword": -80},
		"iai": {"lean": 16, "crouch": 7, "stance": 5, "arm": 80, "sword": -10, "sheathed": true},
		"iai_cut": {"lean": 30, "crouch": 6, "stance": 7, "arm": -2, "sword": -2},
		"sheathe": {"lean": 2, "crouch": 2, "arm": 80, "sword": -10, "sheathed": true, "out": 1.0},
		"crit_ready": {"lean": 10, "crouch": 5, "stance": 5, "arm": 80, "sword": -10, "sheathed": true},
		"jump": {"lean": -6, "arm": -60, "sword": -80, "spread": 1.0},
		"dodge": {"lean": -24, "arm": 70, "sword": 20},
		"hurt": {"lean": -22, "crouch": 3, "arm": 70, "sword": 30, "squint": 1.0},
		"fallen": {"tilt": -70.0, "crouch": 4, "arm": 90, "sword": 20, "squint": 1.0},
	}


func body() -> void:
	super()
	# the crimson sash
	ln(o(-rb + 0.4, -2.6), o(rb - 0.3, -2.8), "sash", 1.4)
	dln(o(-rb + 0.6, -3.1), o(rb - 0.5, -3.3), dk("sash", 0.35), 0.5)


func brows() -> void:
	# a stern brow over each eye
	dln(o(1.8, 4.6), o(4.8, 3.8), "eye", 0.7)
	dln(o(-1.4, 4.6), o(1.0, 4.4), "eye", 0.6)


func front() -> void:
	# the wide straw cone hat, tied under the chin
	var a := o(-rb - 1.6, rb - 0.6)
	var z := o(rb + 1.8, rb - 1.0)
	poly([a, o(0.4, rb + 4.6), z, o(0.4, rb - 1.6)], "hat")
	dln(a, z, dk("hat", 0.3), 0.6)
	dln(o(0.4, rb + 4.6), o(-3.6, rb - 0.6), dk("hat", 0.2), 0.4)
	dln(o(0.4, rb + 4.6), o(4.0, rb - 0.8), dk("hat", 0.2), 0.4)
	dln(o(-3.0, rb - 1.0), o(-2.2, 0.8), "cord", 0.4)


## The katana: under the wing in its scabbard, or drawn in the wingtip.
func weapon() -> void:
	if p.get("sheathed", false):
		var out := float(p.get("out", 0.0))
		var d := (fwd * 0.94 + up * 0.34).normalized()
		var g := o(1.6, -2.0) + d * 2.4 * out
		ln(g - d * 9.0, g, "scabbard", 1.6)
		ln(g, g + d * 3.6, "grip", 1.3)
		ddot(g, 0.9, "gold")
		f._tip = f._tp(g + d * 3.6)
		return
	var n := Vector2(sw.y, -sw.x)
	ln(hand - sw * 3.4, hand, "grip", 1.3)
	ln(hand - n * 1.2, hand + n * 1.2, "gold", 0.9)
	var tip := blade(hand, sw, 12.0, 1.3, 0.8)
	f._tip = f._tp(tip)
	# the empty scabbard stays under the wing
	var d2 := (fwd * 0.94 + up * 0.34).normalized()
	ln(o(1.6, -2.0) - d2 * 9.0, o(1.6, -2.0), "scabbard", 1.6)
