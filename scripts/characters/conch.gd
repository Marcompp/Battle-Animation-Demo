extends "res://scripts/characters/character.gd"
## An old merman: bald crown, a long white beard, a coral circlet, a sea-green tail coiled
## under him, and a great spiral conch. "blow" puts the conch to his lips.


func _init() -> void:
	arm_w = 2.5
	waist = 3.0
	chest = 3.4
	hefty = false
	arm2_rest = 120


func poses() -> Dictionary:
	return {
		"idle": {"lean": 4, "crouch": 0, "stance": 0, "arm": 66, "sword": -30, "arm2": 120},
		"ready": {"lean": 6, "crouch": 0, "stance": 0, "arm": 30, "sword": -40, "arm2": 110},
		"cast": {"lean": -6, "crouch": 0, "stance": 0, "arm": 0, "sword": 0, "blow": true, "arm2": 70},
		"cast_up": {"lean": -14, "crouch": 0, "stance": 0, "arm": 0, "sword": 0, "blow": true, "arm2": 40},
		"crit_ready": {"lean": -4, "crouch": 0, "stance": 0, "arm": -70, "sword": -80, "arm2": -60},
		"windup": {"lean": -8, "arm": -110, "sword": -110, "arm2": 140},
		"slash": {"lean": 16, "arm": 24, "sword": 10, "arm2": 150},
		"thrust": {"lean": 18, "arm": 0, "sword": 0, "arm2": 150, "ext": 1.0},
		"run": {"lean": 22, "crouch": 0, "arm": 60, "sword": -20, "arm2": 140},
		"run2": {"lean": 20, "crouch": 0, "arm": 66, "sword": -14, "arm2": 130},
		"dodge": {"lean": -18, "arm": 50, "sword": -30, "arm2": 150},
		"hurt": {"lean": -18, "arm": 70, "sword": 40, "arm2": 150},
		"fallen": {"lean": -30, "crouch": 6, "arm": 90, "sword": 60, "arm2": 160},
	}


## The conch goes to his lips.
func _skeleton() -> void:
	super()
	if p.get("blow", false):
		hand = h(4.4, 2.8)
		sw = Vector2.from_angle(deg_to_rad(-10.0))


func behind() -> void:
	# the tail: down from the hip, along the ground behind him and up into the fluke
	var s := sin(f.t * 2.2) * 0.8
	var x := hip.x
	var spine := [hip + Vector2(0, 1.0), Vector2(x + 1.4, -5.0), Vector2(x - 1.0, -1.8), Vector2(x - 6.0, -1.4), Vector2(x - 10.0, -2.6 + s * 0.4), Vector2(x - 12.4, -5.4 + s)]
	var wd := [3.4, 3.0, 2.6, 2.0, 1.4, 0.9]
	var top := []
	var bot := []
	for i in spine.size():
		var a: Vector2 = spine[maxi(i - 1, 0)]
		var bb: Vector2 = spine[mini(i + 1, spine.size() - 1)]
		var d := (bb - a).normalized()
		var n := Vector2(d.y, -d.x)
		top.append(spine[i] + n * wd[i])
		bot.push_front(spine[i] - n * wd[i])
	poly(top + bot, "scale")
	for i in range(1, spine.size() - 1):
		dln(spine[i], spine[i + 1], "scale2", 0.8)
	var e: Vector2 = spine[spine.size() - 1]
	poly([e, e + Vector2(-4.0, -4.0 + s), e + Vector2(-1.4, -0.6), e + Vector2(-4.6, 2.6 + s * 0.5)], "fin")


func leg(_k: Vector2, _ft: Vector2, _rear: bool) -> void:
	pass


func torso() -> void:
	trunk("skin")
	dln(b(-0.6, 5.6), b(2.6, 5.4), dk("skin", 0.25), 0.6)
	# scales where the skin gives way to tail
	poly([b(-waist, 1.6), b(waist, 1.6), b(waist + 0.4, -1.0), b(-waist - 0.2, -1.0)], "scale")
	for i in 3:
		ddot(b(-1.8 + i * 1.8, 0.6), 0.7, "scale2")
	ln(b(-waist, 2.0), b(waist, 2.0), "belt", 1.0)


func face() -> void:
	skull()
	poly([h(-3.2, 0.8), h(-3.4, -1.0), h(-2.0, -1.0), h(-1.6, 1.6)], "hair")
	eye()
	dln(h(0.8, -1.4), h(2.6, -1.4), "hair", 0.9)
	# the beard, down to his chest
	var s := sin(f.t * 2.0) * 0.4 - hf * 0.3
	poly([h(-0.8, 1.0), h(3.4, 1.0), h(3.2, 4.0), h(1.8 + s, 8.6), h(0.4 + s, 6.6), h(-0.4, 3.0)], "hair")
	dln(h(1.6, 2.4), h(1.4 + s, 6.8), dk("hair", 0.2), 0.5)
	dln(h(1.8, 1.6), h(3.3, 1.4), dk("skin", 0.4), 0.6)
	# the coral circlet
	ln(h(-3.0, -2.0), h(2.8, -2.4), "coral", 0.9)
	ln(h(-0.4, -2.3), h(-0.8, -4.2), "coral", 0.8)
	ln(h(1.6, -2.4), h(2.2, -4.0), "coral", 0.8)


## The conch, its mouth at the front hand.
func weapon() -> void:
	var d := sw
	var n := Vector2(d.y, -d.x)
	var at := hand
	poly([at - d * 1.0 + n * 1.2, at + d * 3.2 + n * 2.8, at + d * 6.4 + n * 2.0, at + d * 7.6 - n * 0.4, at + d * 5.0 - n * 2.4, at + d * 1.2 - n * 1.6], "shell")
	dpoly([at + d * 3.2 - n * 0.4, at + d * 6.4 + n * 1.4, at + d * 7.0 - n * 0.4, at + d * 4.6 - n * 1.6], "shell2")
	for i in 3:
		dln(at + d * (2.0 + i * 1.8) + n * (2.4 - i * 0.2), at + d * (2.8 + i * 1.8) - n * (1.4 - i * 0.2), dk("shell", 0.25), 0.5)
	f._tip = f._tp(at + d * 7.6 if not p.get("blow", false) else at + d * 7.6 - n * 0.4)
