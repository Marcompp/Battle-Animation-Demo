extends "res://scripts/characters/character.gd"
## A wildborn: a woman raised by wolves, with wolf ears, a wolf's tail and a mane of wild
## grey hair, in a hide wrap, clawed fingers. She stands and runs on all fours (pose key
## "fours": her hands on the ground, "pace" strides them). Pose key "wolf" turns her into
## a wolf for a while: fighter.gd's own (_wolf, as the old wolf Ashfang is drawn), which
## reads the wolf's keys "gallop", "maw", "rise", "dip", "howl" and "lunge".


func _init() -> void:
	arm_w = 2.1
	leg_w = 2.5
	waist = 2.4
	chest = 2.8
	arm_len = 6.4


func poses() -> Dictionary:
	return {
		"idle": {"lean": 62, "crouch": 3, "stance": 7, "arm": 90, "sword": 0, "fours": true, "nod": -6},
		"ready": {"lean": 68, "crouch": 4, "stance": 8, "arm": 90, "sword": 0, "fours": true, "nod": -10},
		"run": {"lean": 74, "crouch": 3, "stance": 10, "arm": 90, "sword": 0, "fours": true, "pace": true, "hair": 5, "nod": -14},
		"run2": {"lean": 74, "crouch": 2, "stance": 4, "arm": 90, "sword": 0, "fours": true, "pace": true, "hair": 6, "nod": -14},
		"windup": {"lean": -6, "crouch": 3, "stance": 8, "arm": -120, "arm2": -150, "sword": 0, "hair": 2},
		"slash": {"lean": 46, "crouch": 6, "stance": 13, "arm": 30, "arm2": 70, "sword": 0, "ext": 1.5, "hair": 4, "nod": -20},
		"lowwind": {"lean": 70, "crouch": 6, "stance": 9, "arm": 90, "sword": 0, "fours": true, "nod": -12},
		"slash_up": {"lean": 6, "crouch": 1, "stance": 9, "arm": -60, "arm2": -20, "sword": 0, "hair": 3},
		"thrust_wind": {"lean": 72, "crouch": 7, "stance": 7, "arm": 90, "sword": 0, "fours": true, "nod": -12},
		"thrust": {"lean": 58, "crouch": 4, "stance": 14, "arm": 0, "arm2": 20, "sword": 0, "ext": 2.0, "hair": 5, "nod": -24},
		"charge": {"lean": 76, "crouch": 3, "stance": 11, "arm": 90, "sword": 0, "fours": true, "pace": true, "hair": 6, "nod": -16},
		"crit_dash": {"lean": 76, "crouch": 3, "stance": 12, "arm": 90, "sword": 0, "fours": true, "pace": true, "hair": 7, "nod": -16},
		"crit_ready": {"lean": -4, "crouch": 2, "stance": 6, "arm": -100, "arm2": -140, "sword": 0, "nod": -30},
		"crouch_low": {"lean": 72, "crouch": 7, "stance": 8, "arm": 90, "sword": 0, "fours": true, "nod": -10},
		"jump": {"lean": 30, "crouch": 0, "stance": 4, "arm": -20, "arm2": -50, "sword": 0, "kick": 0.4, "kang": 60.0, "hair": 3},
		"plunge": {"lean": 50, "crouch": 2, "stance": 6, "arm": 40, "arm2": 70, "sword": 0, "ext": 1.5, "hair": -3, "nod": -20},
		"dodge": {"lean": 40, "crouch": 6, "stance": 10, "arm": 110, "arm2": 130, "sword": 0, "hair": 5},
		"hurt": {"arm2": 110},
	}


func draw(pose: Dictionary, cc: Color, flat: bool) -> void:
	if pose.get("wolf", false):
		p = animate(pose)
		col = cc
		mono = flat
		f._wolf(p, col, mono)
		return
	super(pose, cc, flat)


## On all fours: both hands planted under the shoulders, striding if "pace".
func _skeleton() -> void:
	super()
	if not p.get("fours", false):
		return
	var s := sin(f.t * 15.0) * 2.6 if p.get("pace", false) else 0.0
	hand = Vector2(sh.x + 2.4 + s, -1.0)
	back = Vector2(sh.x - 0.6 - s, -1.0)


func behind() -> void:
	# the tail, from the small of the back: low and bushy, up when she is roused
	var r0 := b(-waist + 0.4, 0.8)
	var up_ := -2.0 if p.get("fours", false) else 2.0
	var w := sin(f.t * 3.0) * 0.8
	ribbon([r0, r0 + Vector2(-3.2 - hf * 0.3, up_ * 0.5 + 0.6), r0 + Vector2(-6.0 - hf * 0.6, up_ + 1.4 + w), r0 + Vector2(-8.0 - hf * 0.8, up_ + 2.6 + w)], "hair", 2.6, 2.2)
	dot(r0 + Vector2(-8.0 - hf * 0.8, up_ + 2.6 + w), 1.2, "tailtip")
	# the far side of the mane
	ribbon([h(-1.6, -2.0), h(-4.6 - hf * 0.4, 0.4), h(-6.0 - hf * 0.8, 3.6 + sin(f.t * 2.6) * 0.4)], dk("hair", 0.2), 3.4, 1.6)


func torso() -> void:
	trunk("skin")
	# a hide wrap round the chest, and a ragged loincloth
	poly([b(-chest + 0.2, 6.8), b(chest, 6.6), b(chest - 0.4, 3.6), b(-chest + 0.6, 3.8)], "hide")
	poly([b(-waist - 0.2, 1.2), b(waist + 0.2, 1.2), b(waist + 0.8, -2.4), b(0.6, -1.4), b(-0.6, -2.8), b(-waist - 0.6, -1.6)], "hide")
	dln(b(-chest + 0.6, 6.8), b(chest - 0.4, 6.6), dk("hide", 0.3), 0.5)
	dln(b(-waist, 1.0), b(waist, 1.0), dk("hide", 0.3), 0.6)


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var q: Variant = dk("skin", 0.2) if rear else "skin"
	ln(hip, k, q, leg_w + 0.2)
	ln(k, ft + Vector2(0, -1), q, leg_w)
	# bare feet, up on the balls of them
	poly([ft + Vector2(-1.2, -2.2), ft + Vector2(1.4, -1.2), ft + Vector2(3.4, -0.4), ft + Vector2(3.4, 0.3), ft + Vector2(-0.6, 0.3)], q)
	dln(k + Vector2(-0.6, -0.8), k + Vector2(0.6, 0.6), "band", 0.8)


func face() -> void:
	skull()
	# wild hair over the brow, and the near side of the mane down the neck
	poly([h(-3.4, 1.6), h(-3.6, -1.6), h(-1.6, -3.6), h(1.6, -3.4), h(3.2, -1.6), h(2.0, -1.8), h(0.4, -2.2), h(-1.0, -0.8), h(-1.6, 2.6)], "hair")
	ribbon([h(-2.4, 0.0), h(-3.4 - hf * 0.3, 3.4), h(-2.6 - hf * 0.5, 6.4)], "hair", 2.6, 1.2)
	# wolf ears, laid back a little
	for e in 2:
		var o := Vector2(-1.8 * e, 0.0)
		poly([h(-0.4, -2.6) + o, h(-1.4, -6.6) + o, h(1.2, -3.2) + o], "hair" if e == 0 else dk("hair", 0.2))
		if e == 0:
			dpoly([h(-0.2, -2.9), h(-1.0, -5.6), h(0.6, -3.2)], "inner")
	# amber eye, a fierce brow, a fang showing
	ddot(h(1.7, -0.3), 0.7, "eye")
	dln(h(0.8, -1.2), h(2.6, -0.8), dk("hair", 0.2), 0.6)
	dln(h(1.4, 1.6), h(2.6, 1.5), dk("skin", 0.35), 0.5)
	ddot(h(2.2, 1.9), 0.35, "fang")
	dln(h(2.0, 0.4), h(2.8, 0.2), "band", 0.5)  # a war stripe on the cheek


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var q: Variant = dk("skin", 0.2) if rear else "skin"
	ln(from, to, q, arm_w)
	dln(from.lerp(to, 0.6), from.lerp(to, 0.7), "band", 2.4)
	dot(to, 1.4, q)
	# three claws, out past the fingers
	var d := (to - from).normalized()
	if p.get("fours", false):
		d = Vector2(1, 0)
	var n := Vector2(d.y, -d.x)
	for i in 3:
		dln(to + n * (i - 1) * 0.7, to + d * 2.0 + n * (i - 1) * 0.9, "claw", 0.45)
	if not rear:
		f._tip = f._tp((to + d * 2.0) * K)
