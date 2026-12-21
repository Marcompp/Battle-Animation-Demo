extends "res://scripts/characters/character.gd"
## A keyblader: a boy with wild teal hair, a short white hooded jacket over black, blue
## shorts, very large yellow shoes, and a sword that is a key. "twin" puts a second,
## darker one in his other hand ("sword2" aims it); "noweapon" leaves the first one out.


func _init() -> void:
	arm_w = 2.3
	leg_w = 2.6
	waist = 2.4
	chest = 2.9
	arm2_rest = 150


func poses() -> Dictionary:
	return {
		"idle": {"lean": -2, "crouch": 0, "stance": 5, "arm": 50, "arm2": 110, "sword": 130},
		"ready": {"lean": 14, "crouch": 5, "stance": 10, "arm": 40, "arm2": 120, "sword": -20},
		"windup": {"arm": -124, "sword": -146, "arm2": 10},
		"slash": {"arm": 30, "sword": 42, "arm2": 170, "sword2": 200},
		"lowwind": {"arm2": 30},
		"slash_up": {"arm": -42, "sword": -62, "arm2": 130},
		"thrust": {"arm": 0, "sword": 0, "arm2": 165},
		"crit_ready": {"lean": -2, "crouch": 0, "stance": 6, "arm": -34, "sword": -72, "arm2": 120},
		"jump": {"lean": 4, "arm": -40, "sword": -80, "arm2": 160, "kick": 0.5, "kang": 40.0},
		"plunge": {"arm": 60, "sword": 80, "arm2": -120},
		"hurt": {"arm": 62, "sword": 20},
		"fallen": {"arm": 86, "sword": 4, "arm2": 160},
	}


func behind() -> void:
	# the hood, down
	poly([b(-1.4, 9.4), b(-4.4, 8.4), b(-4.6, 5.8), b(-2.0, 5.6)], "tunic2")
	if p.get("twin", false):
		key_blade(back, Vector2.from_angle(deg_to_rad(float(p.get("sword2", 160.0)))), "dark", "darkgold")


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	# baggy shorts to the knee, a bare shin
	ln(k, ft + Vector2(0, -1), dk("skin", 0.15) if rear else "skin", 2.0)
	poly([hip + Vector2(-2.0, 0), hip + Vector2(2.2, 0), k + Vector2(2.6, 0.8), k + Vector2(-2.6, 1.4)], dk("pants", 0.2) if rear else "pants")
	dln(k + Vector2(-2.0, 0.4), k + Vector2(2.0, 0.0), "gold", 0.6)
	foot(k, ft, rear)


func foot(k: Vector2, ft: Vector2, rear: bool) -> void:
	var r := 0.0
	if not rear and float(p.get("kick", 0.0)) > 0.3:
		r = (ft - k).angle() - PI / 2.0
	var pts: Array = []
	for v: Vector2 in [Vector2(-2.2, -3.0), Vector2(1.6, -3.0), Vector2(4.6, -1.4), Vector2(4.6, 0.3), Vector2(-2.4, 0.3)]:
		pts.append(ft + v.rotated(r))
	poly(pts, dk("boots", 0.2) if rear else "boots")
	dln(pts[3], pts[4], "eye", 0.7)
	dln(ft + Vector2(0.4, -2.4).rotated(r), ft + Vector2(2.0, -0.6).rotated(r), "band", 0.9)


func torso() -> void:
	trunk("under")
	poly([b(-chest - 0.2, 7.4), b(-chest + 0.8, 8.8), b(0.4, 8.8), b(-0.2, 3.0), b(-waist - 0.4, 2.8)], "tunic")
	poly([b(2.2, 8.7), b(chest + 0.2, 7.2), b(waist + 0.3, 3.0), b(1.9, 3.0)], "tunic")
	dln(b(-2.8, 3.2), b(-0.2, 3.3), "band", 0.9)
	ln(b(-2.4, 0.4), b(2.4, 0.4), "belt", 1.3)
	dln(b(0.2, 8.4), b(1.2, 6.6), "blade", 0.6)
	ddot(b(1.3, 6.0), 1.0, "gold")


func face() -> void:
	skull()
	var fl := hf * 0.5
	for v: Vector2 in [Vector2(-5.0, 2.4), Vector2(-6.6, -0.6), Vector2(-5.8, -4.0), Vector2(-3.0, -6.8), Vector2(0.8, -7.0), Vector2(3.8, -5.2)]:
		var n := v.normalized().orthogonal() * 1.7
		poly([h(v.x * 0.35 - n.x, v.y * 0.35 - n.y), h(v.x * 0.35 + n.x, v.y * 0.35 + n.y), h(v.x - fl, v.y)], "hair")
	poly([h(-3.4, 1.0), h(-3.5, -1.8), h(-1.4, -3.8), h(1.8, -3.8), h(3.4, -2.2), h(3.2, 0.0), h(2.2, -1.6), h(1.4, -0.4), h(0.4, -1.8), h(-1.0, 0.4), h(-1.6, 1.4)], "hair")
	dln(h(-2.4, -2.4), h(-4.4, -3.2), "hair2", 0.7)
	dln(h(-0.6, -3.2), h(-1.6, -5.2), "hair2", 0.7)
	eye()


## A key as long as his arm, held at u: a square guard, a shaft, and three teeth.
func key_blade(u: Vector2, d: Vector2, k: String, g: String) -> Vector2:
	var n := Vector2(-d.y, d.x)  # the teeth's side
	ln(u - d * 2.6, u + d * 2.4, "grip", 1.2)
	ln(u - d * 2.6 - n * 2.4, u - d * 2.6 + n * 2.4, g, 1.3)
	ln(u + d * 2.6 - n * 2.4, u + d * 2.6 + n * 2.4, g, 1.3)
	ln(u - d * 2.6 - n * 2.4, u + d * 2.6 - n * 2.4, g, 1.2)
	ln(u - d * 2.6 + n * 2.4, u + d * 2.6 + n * 2.4, g, 1.2)
	var tip := u + d * 16.0
	ln(u + d * 3.0, tip, k, 1.8)
	dln(u + d * 3.6 - n * 0.3, tip - n * 0.3, "blade_hi", 0.5)
	ln(tip - d * 0.6, tip - d * 0.6 + n * 3.6, k, 1.2)
	ln(tip - d * 2.6, tip - d * 2.6 + n * 2.6, k, 1.2)
	ln(tip - d * 4.6, tip - d * 4.6 + n * 3.6, k, 1.2)
	ln(tip - d * 0.6 + n * 3.4, tip - d * 2.0 + n * 3.8, k, 1.0)
	return tip


func weapon() -> void:
	if p.get("noweapon", false):
		f._tip = f._tp(hand)
		return
	f._tip = f._tp(key_blade(hand, sw, "blade", "gold"))


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	ln(from, from.lerp(to, 0.45), "arm2" if rear else "arm", arm_w + 0.5)
	ln(from.lerp(to, 0.4), to, dk("skin", 0.12) if rear else "skin", 2.0)
	dot(to, 1.6, "under")  # gloves
