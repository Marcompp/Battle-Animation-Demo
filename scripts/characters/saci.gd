extends "res://scripts/characters/character.gd"
## The saci: a boy with one leg and a red cap whose point flops behind him, a clay pipe in
## his teeth, red shorts and bare feet. He hops everywhere, and fights with the wind.


func _init() -> void:
	arm_w = 1.9
	leg_w = 2.4
	waist = 2.2
	chest = 2.7
	arm2_rest = 110


func poses() -> Dictionary:
	return {
		"idle": {"lean": 4, "crouch": 1, "stance": 1, "arm": 70, "sword": 0, "arm2": 110},
		"ready": {"lean": 8, "crouch": 2, "stance": 1, "arm": 40, "sword": 0, "arm2": 120},
		"cast": {"lean": -4, "crouch": 1, "stance": 1, "arm": -80, "sword": -90, "arm2": 130},
		"cast_up": {"lean": 10, "crouch": 2, "stance": 1, "arm": -4, "sword": 0, "arm2": 150, "ext": 0.6},
		"crit_ready": {"lean": 0, "crouch": 0, "stance": 1, "arm": -100, "sword": -90, "arm2": -80},
		"windup": {"lean": -8, "crouch": 3, "stance": 1, "arm": -120, "sword": -90, "arm2": 160},
		"slash": {"lean": 16, "crouch": 2, "stance": 1, "arm": 20, "sword": 0, "arm2": 160},
		"thrust": {"lean": 14, "crouch": 2, "stance": 1, "arm": 0, "sword": 0, "arm2": 160, "ext": 1.0},
		"run": {"lean": 16, "crouch": 2, "stance": 1, "arm": 60, "sword": 0, "arm2": 140, "hair": 4},
		"run2": {"lean": 14, "crouch": 0, "stance": 1, "arm": 70, "sword": 0, "arm2": 130, "hair": 5},
		"jump": {"lean": 0, "crouch": 0, "stance": 1, "arm": -70, "sword": 0, "arm2": -110, "hair": 3},
		"dodge": {"lean": -20, "crouch": 1, "stance": 1, "arm": 50, "sword": 0, "arm2": 150, "hair": 4},
		"hurt": {"lean": -18, "crouch": 2, "stance": 1, "arm": 70, "sword": 0, "arm2": 150},
		"fallen": {"crouch": 4, "stance": 2, "arm": 100, "sword": 0, "arm2": 160},
	}


## A hop on every stride.
func animate(q: Dictionary) -> Dictionary:
	var r := q.duplicate()
	if float(r.get("hair", 0.0)) >= 4.0 and not r.has("kick"):
		r["oy"] = float(r.get("oy", 0.0)) - absf(sin(f.t * 13.0)) * 3.0
	return r


func behind() -> void:
	# the smoke from the pipe, drifting up
	if mono:
		return
	for i in 3:
		var k := fmod(f.t * 0.6 + i / 3.0, 1.0)
		ddot(h(5.6 - k * 2.0 - hf * k, -1.0 - k * 7.0) + Vector2(sin(k * 9.0 + i) * 0.8, 0), 0.6 + k * 1.0, Color(0.85, 0.85, 0.85, 0.5 * (1.0 - k)))


## One leg only: the front one, under him.
func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	if rear:
		return
	ln(hip, hip.lerp(k, 0.55), "pants", leg_w + 0.6)
	ln(hip.lerp(k, 0.45), k, "skin", leg_w)
	ln(k, ft + Vector2(0, -1), "skin", leg_w - 0.2)
	foot(k, ft, false)


func foot(k: Vector2, ft: Vector2, rear: bool) -> void:
	shoe(k, ft, rear, "skin")


func torso() -> void:
	trunk("skin")
	poly([b(-waist - 0.2, 0.8), b(waist + 0.2, 0.8), b(waist + 0.4, -2.0), b(-waist - 0.4, -2.0)], "pants")
	dln(b(-waist, 0.6), b(waist, 0.6), dk("pants", 0.3), 0.6)
	dln(b(1.0, 5.6), b(2.4, 5.4), dk("skin", 0.2), 0.5)


func face() -> void:
	skull()
	poly([h(-3.2, 1.4), h(-3.4, -1.0), h(-1.6, -2.6), h(-2.4, 0.0), h(-1.8, 1.8)], "hair")
	eye()
	dln(h(1.0, -1.4), h(2.4, -1.6), "hair", 0.5)
	dln(h(2.0, 1.8), h(2.9, 1.5), dk("skin", 0.4), 0.5)  # a grin round the pipe
	# the pipe
	ln(h(2.8, 1.6), h(5.0, 1.2), "pipe", 0.7)
	poly([h(4.6, 1.4), h(4.6, -0.8), h(6.0, -0.8), h(5.8, 1.4)], "pipe")
	ddot(h(5.3, -0.8), 0.5, Color(1.0, 0.5, 0.2))
	# the red cap, its point flopping back
	var s := sin(f.t * 4.0) * 0.5
	var tip := h(-6.8 - hf * 0.8, 1.0 + s)
	poly([h(-3.2, -0.6), h(-2.6, -3.0), h(0.4, -4.0), h(2.8, -3.0), h(3.2, -1.6), h(-1.0, -2.0)], "cap")
	poly([h(-2.4, -3.2), h(0.6, -4.0), h(-3.6 - hf * 0.4, -3.6), tip, h(-3.4, -1.0)], "cap")
	dln(h(-3.0, -1.0), h(3.2, -1.8), dk("cap", 0.3), 0.6)
	ddot(tip, 0.7, dk("cap", 0.25))


func weapon() -> void:
	var ad := (hand - sh).normalized()
	f._tip = f._tp(hand + ad * 1.6)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	ln(from, to, dk("skin", 0.15) if rear else "skin", arm_w)
	dot(to, 1.2, dk("skin", 0.15) if rear else "skin")
