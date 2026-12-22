extends "res://scripts/characters/character.gd"
## The giant boomerang: an Aboriginal Australian hunter, broad and strong, with lines and dots
## of white clay paint on his chest, arms and legs, a red headband, a curly beard, a hair-string
## belt with a red ochre apron, and bare feet. He carries a hunting boomerang as long as his arm
## and half again, carved and painted, that he swings like a club and throws in long loops.
## Rusty the boomerang hunter throws one that fits in his hand; this is the other kind.
## Pose key "thrown" empties his hand (the boomerang is in flight, an effect); "two" puts
## both hands on it.


func _init() -> void:
	arm_w = 2.7
	leg_w = 2.8
	waist = 2.8
	chest = 3.6
	arm_len = 6.2
	arm2_rest = 100
	K = 1.06


func poses() -> Dictionary:
	return {
		"idle": {"lean": 4, "crouch": 2, "stance": 6, "arm": 72, "sword": -62},
		"ready": {"lean": 10, "crouch": 3, "stance": 8, "arm": 32, "sword": -36, "arm2": 70},
		"run": {"lean": 30, "crouch": 3, "arm": 80, "sword": -40, "arm2": 160},
		"run2": {"lean": 28, "crouch": 1, "arm": 74, "sword": -44, "arm2": 165},
		"windup": {"lean": -8, "arm": -125, "sword": -165, "two": true},
		"slash": {"lean": 30, "crouch": 5, "stance": 11, "arm": 40, "sword": 58, "two": true},
		"lowwind": {"arm": 120, "sword": 160, "arm2": 40},
		"slash_up": {"lean": -4, "arm": -55, "sword": -80, "arm2": 150},
		"thrust": {"arm": 12, "sword": 8, "arm2": 160},
		"crit_ready": {"lean": 0, "crouch": 1, "stance": 6, "arm": -78, "sword": -96, "arm2": 40},
		"jump": {"arm": -70, "sword": -100, "arm2": -120},
		"hurt": {"arm": 82, "sword": 120},
		"fallen": {"arm": 100, "sword": 160},
	}


func _skeleton() -> void:
	super()
	if p.get("two", false) and not p.get("thrown", false):
		both_hands(1.5, 6.0)


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var s := 0.2 if rear else 0.0
	ln(hip, k, dk("skin", s), leg_w + 0.3)
	ln(k, ft + Vector2(0, -1), dk("skin", s), leg_w)
	dln(hip.lerp(k, 0.5) + Vector2(-1.2, 0.0), hip.lerp(k, 0.5) + Vector2(1.4, 0.4), "paint", 0.6)
	dln(hip.lerp(k, 0.75) + Vector2(-1.2, 0.0), hip.lerp(k, 0.75) + Vector2(1.4, 0.4), "paint", 0.6)
	ddot(k.lerp(ft, 0.4), 0.4, "paint")
	shoe(k, ft, rear, "skin")


func torso() -> void:
	trunk("skin")
	dln(b(-waist + 0.4, 2.0), b(waist - 0.2, 2.6), dk("skin", 0.25), 0.5)
	# clay paint: three bands across the chest, dots between them
	for i in 3:
		dln(b(-chest + 0.8, 7.6 - i * 1.6), b(chest - 0.4, 7.2 - i * 1.6), "paint", 0.55)
	for i in 4:
		ddot(b(-1.6 + i * 1.2, 2.8), 0.35, "paint")
	# the belt and the apron
	ln(b(-waist, 0.4), b(waist, 0.4), "belt", 1.1)
	poly([b(waist - 2.2, 0.4), b(waist + 0.6, 0.4), b(waist + 1.0, -3.6), b(waist - 1.8, -3.4)], "tunic")
	dln(b(waist - 1.4, 0.0), b(waist - 0.8, -3.2), dk("tunic", 0.25), 0.5)


func face() -> void:
	skull()
	eye()
	dln(h(2.8, 0.4), h(3.4, 0.6), dk("skin", 0.3), 0.6)  # a broad nose
	# curly hair and beard
	poly([h(-3.4, 1.4), h(-3.6, -1.6), h(-1.8, -3.6), h(1.2, -3.8), h(3.0, -2.6), h(1.6, -2.0), h(-0.4, -2.2), h(-1.0, 0.6)], "hair")
	for v: Vector2 in [Vector2(-2.6, -3.0), Vector2(-0.4, -3.8), Vector2(1.6, -3.4), Vector2(-3.6, -0.4)]:
		dot(h(v.x, v.y), 1.0, "hair")
	poly([h(0.6, 1.0), h(1.6, 1.8), h(3.2, 1.8), h(3.0, 3.6), h(1.0, 4.0), h(-0.4, 2.8)], "hair")
	# the headband, its ends hanging behind
	ln(h(-3.4, -1.6), h(2.8, -2.4), "band", 1.1)
	ribbon([h(-3.4, -1.4), h(-5.0 - hf * 0.4, -0.2), h(-5.6 - hf * 0.8, 1.6)], "band", 0.9, 0.5)
	# clay dots across the cheek
	for i in 3:
		ddot(h(1.0 + i * 0.7, 0.8), 0.3, "paint")


## The boomerang, from his hand along sw to the elbow, then bent forward to the far end.
func weapon() -> void:
	if p.get("thrown", false):
		f._tip = tp(hand + sw * 2.0)
		return
	var n := Vector2(sw.y, -sw.x)
	var d2 := sw.rotated(1.15)
	var p0 := hand - sw * 1.6
	var el := hand + sw * 9.0
	var p2 := el + d2 * 8.0
	var pts := [p0, hand + sw * 4.0 + n * 0.5, el, el.lerp(p2, 0.5) + d2.orthogonal() * -0.4, p2]
	ribbon(pts, "wood", 2.2, 1.5)
	dot(el, 1.3, "wood")
	dot(p2, 0.8, "wood")
	# carved and painted
	dln(hand + sw * 1.0 + n * 0.3, el - sw * 0.6 + n * 0.3, dk("wood", 0.3), 0.4)
	dln(el + d2 * 0.8 + d2.orthogonal() * -0.2, p2 - d2 * 0.8, dk("wood", 0.3), 0.4)
	for i in 4:
		ddot(hand.lerp(el, 0.3 + i * 0.2) - n * 0.4, 0.35, "paint")
		ddot(el.lerp(p2, 0.2 + i * 0.2), 0.35, "ochre")
	f._tip = tp(p2)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var s := 0.18 if rear else 0.0
	ln(from, to, dk("skin", s), arm_w)
	dln(from.lerp(to, 0.25) + (to - from).orthogonal().normalized() * 1.2, from.lerp(to, 0.25) - (to - from).orthogonal().normalized() * 1.2, "band", 0.9)
	ddot(from.lerp(to, 0.6), 0.4, "paint")
	dot(to, 1.6, dk("skin", s + 0.05))
