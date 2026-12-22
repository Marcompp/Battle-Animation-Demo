extends "res://scripts/characters/character.gd"
## A harpy harpist: wings for arms, with hands at the wrist; long tawny hair, a short sky
## blue dress, yellow bird legs with black talons, and a small gilded harp held in the rear
## hand against her chest. The front hand plucks it. "fly" lifts her and spreads the wings.


func _init() -> void:
	arm_w = 1.9
	leg_w = 1.6
	waist = 2.2
	chest = 2.7
	arm2_rest = 60


func poses() -> Dictionary:
	return {
		"idle": {"lean": -2, "crouch": 0, "stance": 3, "arm": 40, "sword": 0, "arm2": 60},
		"ready": {"lean": 2, "crouch": 1, "stance": 5, "arm": 20, "sword": 0, "arm2": 50},
		"cast": {"lean": -4, "crouch": 0, "stance": 5, "arm": 4, "sword": 0, "arm2": 50},
		"cast_up": {"lean": 6, "crouch": 0, "stance": 5, "arm": -24, "sword": 0, "arm2": 40},
		"crit_ready": {"lean": -6, "crouch": 0, "stance": 3, "arm": -60, "sword": 0, "arm2": 40, "fly": 1.0},
		"windup": {"arm": -110, "arm2": 40},
		"slash": {"lean": 14, "arm": 20, "arm2": 40},
		"run": {"lean": 20, "arm": 100, "arm2": 60, "fly": 0.6},
		"run2": {"lean": 20, "arm": 110, "arm2": 60, "fly": 0.6},
		"jump": {"arm": -70, "arm2": 40, "fly": 1.0},
		"dodge": {"lean": -18, "arm": -40, "arm2": 40, "fly": 0.6},
		"hurt": {"lean": -18, "arm": 80, "arm2": 70},
		"fallen": {"lean": -30, "arm": 100, "arm2": 90},
	}


func _skeleton() -> void:
	super()
	var fl := float(p.get("fly", 0.0))
	if fl > 0.0:
		var lift := Vector2(0, -fl * (5.0 + sin(f.t * 9.0) * 1.2))
		for v in ["hip", "sh", "head", "hand", "back", "ff", "bf", "fk", "bk"]:
			set(v, get(v) + lift)
		ff += Vector2(-1.0, -1.4) * fl  # the talons tuck up
		bf += Vector2(1.0, -1.0) * fl


func behind() -> void:
	# the far wing, and the hair
	var fl := float(p.get("fly", 0.0))
	var flap := sin(f.t * (16.0 if fl > 0.0 else 2.0)) * (6.0 if fl > 0.0 else 1.0)
	wing(sh - fwd * 1.2, -1.0, flap, fl, true)
	var s := sin(f.t * 2.4) * 0.5
	poly([h(-0.4, -3.4), h(-3.4, -2.6), h(-4.6, 2.0), h(-5.6 - hf, 7.6 + s), h(-3.4 - hf * 0.6, 8.6), h(-1.6, 4.0)], "hair")


## A feathered wing from the shoulder, back and up; "flap" (px) swings its tip.
func wing(root: Vector2, side: float, flap: float, fl: float, rear: bool) -> void:
	var k: Variant = dk("wing", 0.2) if rear else "wing"
	var tip := root + Vector2(-9.0 - fl * 3.0, -5.0 - flap - fl * 4.0)
	var mid := root + Vector2(-5.0, -2.0 - flap * 0.5)
	poly([root + Vector2(0, 1.2), mid + Vector2(0, -1.0), tip, mid + Vector2(-2.4, 5.0), root + Vector2(-2.0, 5.0)], k)
	for i in 3:
		dln(mid + Vector2(-0.6 * i, 1.0 + i * 1.2), mid + Vector2(-3.6 - i, 4.6 + i * 0.6), dk("wing", 0.35), 0.5)
	ddot(tip, 0.7, "wing2")


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	# a feathered thigh, then the bird's shank and toes
	ln(hip, k, dk("wing", 0.2) if rear else "wing", leg_w + 1.2)
	var q: Variant = dk("talon", 0.15) if rear else "talon"
	ln(k, ft + Vector2(0, -0.8), q, leg_w - 0.5)
	for v: Vector2 in [Vector2(2.6, 0.2), Vector2(1.0, 0.4), Vector2(-1.6, 0.2)]:
		ln(ft + Vector2(0, -0.6), ft + v, q, 0.8)
		dln(ft + v, ft + v + Vector2(signf(v.x) * 0.6, 0.4), "claw", 0.6)


func torso() -> void:
	# a short dress, flaring
	poly([b(-waist, 1.0), b(waist, 1.0), b(waist + 2.2, -3.6), b(0.0, -3.0), b(-waist - 2.4 - hf * 0.3, -3.6)], "tunic")
	dln(b(waist + 1.6, -3.0), b(-waist - 1.8, -3.0), "gold", 0.6)
	trunk("tunic")
	poly([b(-chest, 7.6), b(chest, 7.6), b(chest - 0.4, 8.6), b(-chest + 0.6, 8.6)], "skin")
	dln(b(-2.2, 2.4), b(2.2, 2.4), "gold", 0.7)


func face() -> void:
	skull()
	eye()
	dln(h(2.0, 1.8), h(2.8, 1.7), "lip", 0.8)
	poly([h(-3.4, 2.6), h(-3.6, -1.4), h(-1.8, -3.6), h(1.2, -3.8), h(3.4, -2.2), h(3.2, -1.2), h(0.4, -1.8), h(-1.0, -0.4), h(-1.4, 2.8)], "hair")
	poly([h(-1.6, -3.4), h(-3.6, -6.0), h(-0.6, -4.0)], "wing")  # a feather crest
	ddot(h(-2.6, -4.6), 0.5, "wing2")


## The harp in the rear hand: a gilded pillar and neck, a soundbox, five strings.
func weapon() -> void:
	var bse := back + Vector2(0.6, 1.4)
	var top := bse + Vector2(-0.4, -7.0)
	var neck := top + Vector2(4.2, 1.8)
	var box := bse + Vector2(3.4, -1.0)
	ln(bse, top, "gold", 0.8)
	ln(top, top.lerp(neck, 0.5) + Vector2(0, -0.8), "gold", 0.8)
	ln(top.lerp(neck, 0.5) + Vector2(0, -0.8), neck, "gold", 0.8)
	ln(neck, box, "harpwood", 1.2)
	for i in 4:
		var q := (i + 1) / 5.0
		dln(top.lerp(neck, q), bse.lerp(box, q), "string", 0.4)
	f._tip = f._tp(top.lerp(box, 0.5))


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	ln(from, to, dk("skin", 0.15) if rear else "skin", arm_w)
	# the flight feathers hang from the forearm
	var v := (to - from).normalized()
	var k: Variant = dk("wing", 0.2) if rear else "wing"
	var m := from.lerp(to, 0.35)
	poly([m, to - v * 0.6, to - v * 0.6 + Vector2(-1.2, 4.6), m + Vector2(-2.6, 5.8), from + Vector2(-1.2, 3.0)], k)
	dln(m + Vector2(-0.8, 2.6), to + Vector2(-1.4, 3.6), dk("wing", 0.35), 0.5)
	dot(to, 1.2, dk("skin", 0.15) if rear else "skin")


func front() -> void:
	var fl := float(p.get("fly", 0.0))
	if fl > 0.0:
		wing(sh + fwd * 0.4, 1.0, sin(f.t * 16.0 + 0.6) * 6.0, fl, false)
