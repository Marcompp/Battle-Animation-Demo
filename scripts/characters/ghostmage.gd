extends "res://scripts/characters/spirit.gd"
## A ghost mage: the see-through spirit of an old wizard, in a robe gone ragged at the hem
## where it thins into mist, a tall crooked hat, a long wispy beard, and a staff with a
## lantern hung from its crook, burning with green ghostfire. Pose key "flare" (0 to 1)
## makes the lantern blaze up; "open" swings its door wide.


func _init() -> void:
	super()
	arm_w = 2.1
	waist = 2.6
	chest = 3.0
	arm2_rest = 110
	float_h = 6.0
	tail_len = 10.0


func poses() -> Dictionary:
	return {
		"idle": {"lean": 2, "crouch": 0, "stance": 3, "arm": 60, "sword": -84, "arm2": 110},
		"ready": {"lean": 4, "crouch": 1, "stance": 5, "arm": 40, "sword": -70, "arm2": 130},
		"cast": {"lean": -4, "crouch": 1, "stance": 6, "arm": 10, "sword": -60, "arm2": 150, "flare": 0.6},
		"cast_up": {"lean": -8, "crouch": 0, "stance": 6, "arm": -40, "sword": -80, "arm2": 30, "flare": 1.0},
		"crit_ready": {"lean": -6, "crouch": 0, "stance": 4, "arm": -60, "sword": -86, "arm2": 40, "flare": 1.0},
		"run": {"lean": 20, "arm": 50, "sword": -60, "arm2": 150, "hair": 5},
		"run2": {"lean": 19, "arm": 54, "sword": -64, "arm2": 145, "hair": 6},
		"dodge": {"lean": -20, "arm": 50, "sword": -70, "arm2": 150, "hair": 4},
		"hurt": {"lean": -18, "arm": 70, "sword": -40, "arm2": 150},
		"fallen": {"arm": 90, "sword": -10, "arm2": 160},
	}


func behind() -> void:
	# the beard's long end and the hat's tip, blown back
	var s := sin(f.t * 2.0) * 0.6
	ribbon([h(1.6, 3.0), h(1.0 - hf * 0.3, 6.6 + s), h(-0.6 - hf * 0.8, 9.6 - s)], "hair", 2.0, 0.8)
	# ragged ends of the robe trailing off into the mist
	poly([b(-waist, 1.0), b(-waist - 2.0 - hf * 0.5, -5.0), b(-waist - 0.4, -3.8), b(-waist + 1.0, -6.2), b(-waist + 1.4, -2.6)], dk("tunic", 0.15))


func torso() -> void:
	tail("wisp", waist + 0.4)
	trunk("tunic")
	dln(b(0.8, 8.6), b(1.2, 0.6), "trim", 0.7)
	ln(b(-waist - 0.2, 1.4), b(waist + 0.2, 1.4), "belt", 1.0)
	ddot(b(1.0, 1.4), 0.6, "glow")
	# ragged hem where the robe fades
	for i in 3:
		dln(b(-waist + 0.6 + i * 1.8, -0.6), b(-waist + 0.2 + i * 1.8, -2.4 - (i % 2) * 1.2), dk("tunic", 0.2), 0.7)


func face() -> void:
	skull()
	# hollow eyes lit from inside
	ddot(h(1.6, -0.4), 0.9, "eye")
	ddot(h(1.7, -0.4), 0.45, "glow")
	dln(h(0.6, -1.4), h(2.6, -1.0), "hair", 0.7)
	# the beard
	poly([h(-0.4, 1.0), h(3.2, 0.8), h(3.0, 3.4), h(1.6, 5.4), h(0.4, 3.6)], "hair")
	# the hat: a wide brim and a tall crown that bends back
	poly([h(-5.0, -2.2), h(5.4, -2.6), h(4.8, -1.4), h(-4.6, -1.2)], "hat")
	var bend := -hf * 0.4 + sin(f.t * 1.6) * 0.4
	poly([h(-2.8, -2.2), h(3.0, -2.4), h(1.4, -6.0), h(-1.6 + bend, -9.0), h(-4.4 + bend * 1.5, -9.6), h(-1.8, -6.2)], "hat")
	dln(h(-2.6, -2.8), h(2.8, -3.0), "trim", 0.8)


func weapon() -> void:
	var top := hand + sw * 10.0
	ln(hand - sw * 9.0, top, "grip", 1.1)
	# the crook, and the lantern hanging from it
	var n := Vector2(sw.y, -sw.x)
	var crook := top + sw * 1.4 - n * 2.4
	ln(top, top + sw * 1.6 - n * 0.6, "grip", 1.0)
	ln(top + sw * 1.6 - n * 0.6, crook, "grip", 1.0)
	var sway := sin(f.t * 2.6) * 0.5 - hf * 0.2
	var lp := crook + Vector2(sway, 2.6)
	ln(crook, lp + Vector2(0, -1.4), "chain", 0.5)
	poly([lp + Vector2(-1.4, -1.4), lp + Vector2(1.4, -1.4), lp + Vector2(1.7, 1.6), lp + Vector2(-1.7, 1.6)], "lantern")
	var fl := float(p.get("flare", 0.0))
	if not mono:
		var g: Color = f.pal["glow"]
		g.a = 0.25 + fl * 0.35
		dot(lp + Vector2(0, 0.2), 2.6 + fl * 2.6, g)
	ddot(lp + Vector2(0, 0.2), 1.0 + fl * 0.4, "glow")
	ddot(lp + Vector2(0, 0.0), 0.45, Color(0.9, 1.0, 0.9))
	dln(lp + Vector2(-1.5, 1.7), lp + Vector2(1.5, 1.7), "lantern", 0.7)
	f._tip = f._tp(lp)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	# a wide sleeve, hanging open
	var v := (to - from).normalized()
	var n := Vector2(v.y, -v.x)
	poly([from + n * 1.1, to - v * 1.0 + n * 1.0, to - v * 0.6 - n * 3.0, from - n * 1.1], dk("tunic", 0.12) if rear else "tunic")
	dot(to, 1.2, dk("skin", 0.12) if rear else "skin")
