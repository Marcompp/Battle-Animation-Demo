extends "res://scripts/characters/character.gd"
## A revenant: a dead man who came back as himself. The zombie's grey-green skin, stitches and
## torn shirt, but he stands up straight in a long brown leather coat with the collar turned
## up, his hair is combed, and one eye still has a light in it. A felling axe in both hands.


func _init() -> void:
	arm_w = 2.9
	leg_w = 3.0
	waist = 3.1
	chest = 4.0
	arm2_rest = 100


func poses() -> Dictionary:
	return {
		"idle": {"lean": 5, "crouch": 1, "stance": 5, "arm": 64, "sword": -62},
		"ready": {"lean": 12, "crouch": 2, "stance": 8, "arm": 34, "sword": -46},
		"run": {"lean": 20, "arm": 74, "sword": -30, "hair": 3},
		"run2": {"lean": 19, "arm": 78, "sword": -26, "hair": 4},
		"windup": {"lean": -10, "arm": -122, "sword": -150},
		"slash": {"lean": 28, "arm": 38, "sword": 62},
		"lowwind": {"lean": 18, "arm": 118, "sword": 156},
		"slash_up": {"lean": -6, "arm": -48, "sword": -70},
		"thrust_wind": {"lean": -4, "arm": 150, "sword": -10},
		"crit_ready": {"lean": -2, "crouch": 0, "stance": 5, "arm": -50, "sword": -96},
		"jump": {"arm": -90, "sword": -120},
		"dodge": {"lean": -20, "arm": 60, "sword": -40},
		"hurt": {"lean": -18, "arm": 74, "sword": 40, "arm2": 150},
		"fallen": {"arm": 84, "sword": 30, "arm2": 160},
	}


func _skeleton() -> void:
	super()
	both_hands(-7.0, 5.0)


func behind() -> void:
	# the back of the coat, long, split and frayed
	var s := sin(f.t * 2.4) * 0.5
	poly([b(-chest, 7.6), b(-chest - 1.0 - hf * 0.3, 1.0), Vector2(hip.x - 6.0 - hf * 0.9, -4.4 + s), Vector2(hip.x - 4.4 - hf * 0.7, -5.4), Vector2(hip.x - 3.4 - hf * 0.6, -3.4 + s),
		Vector2(hip.x - 1.4, -5.0), b(1.0, 1.0)], "coat2")


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	super(k, ft, rear)
	# a torn knee, the skin showing
	if not rear:
		ddot(k + Vector2(0.4, 0), 1.0, "skin")
	dln(k.lerp(ft, 0.55) + Vector2(-1.4, 0), k.lerp(ft, 0.55) + Vector2(1.4, 0), "boots", 1.2)


func torso() -> void:
	trunk("tunic")
	# ribs through the ragged shirt, and an old wound
	for i in 2:
		dln(b(0.6, 4.6 - i * 1.4), b(2.6, 4.2 - i * 1.4), "skin", 0.8)
	ddot(b(1.0, 6.4), 0.9, "wound")
	ln(b(-waist, 0.6), b(waist, 0.6), "belt", 1.4)
	ddot(b(1.6, 0.6), 0.8, "gold")
	# the coat, open: the near side hangs from the shoulder over the hip and thigh
	var s := sin(f.t * 2.4 + 1.0) * 0.5
	poly([b(-chest - 0.2, 7.6), b(-chest + 0.8, 9.0), b(-0.4, 8.8), b(-0.2, 3.0), b(-0.8, 0.0), hip + Vector2(-0.4 - hf * 0.3, 6.6 + s), hip + Vector2(-2.6 - hf * 0.5, 5.6), hip + Vector2(-4.2 - hf * 0.6, 6.8 + s), b(-waist - 0.8, 0.4)], "coat")
	dln(b(-0.5, 8.4), b(-0.9, 0.2), dk("coat", -0.25), 0.6)
	dln(b(-2.4, 2.4), b(-1.2, 2.2), "coat2", 0.8)  # a pocket
	poly([b(chest - 1.2, 8.8), b(chest + 0.2, 7.4), b(waist + 0.3, 1.0), b(waist - 0.7, 1.0), b(chest - 1.4, 6.4)], "coat")


func face() -> void:
	skull()
	# the turned-up collar
	poly([b(-chest + 0.4, 8.2), b(-chest - 0.2, 11.6), b(-1.0, 10.4), b(0.6, 8.6)], "coat")
	poly([b(1.0, 8.4), b(2.6, 9.8), b(3.0, 7.6)], "coat")
	# a sunken cheek, stitches along the jaw, the dead eye and the living one
	dpoly([h(-0.4, 0.8), h(1.4, 1.0), h(0.8, 2.6)], dk("skin", 0.22))
	dln(h(0.4, 2.2), h(2.8, 1.8), "wound", 0.5)
	for i in 3:
		dln(h(0.9 + i * 0.7, 1.6), h(0.9 + i * 0.7, 2.5), "wound", 0.4)
	ddot(h(1.9, -0.5), 1.15, dk("skin", 0.55))
	ddot(h(2.0, -0.5), 0.65, "eye")
	dln(h(0.9, -1.6), h(3.0, -1.2), "hair", 0.7)
	# hair combed back, thin at the temple, and sideburns
	poly([h(-3.2, 1.8), h(-3.7, -1.2), h(-2.2, -3.6), h(0.8, -4.1), h(3.0, -3.0), h(1.4, -2.4), h(-0.6, -2.0), h(-0.8, 0.6), h(-1.6, 1.0)], "hair")
	dln(h(-2.8, -2.0), h(0.8, -3.2), dk("hair", -0.3), 0.5)


## A felling axe: a long curved haft, a single heavy bit with a bright edge.
func weapon() -> void:
	var n := Vector2(sw.y, -sw.x) * (-1.0 if p.get("upflip", false) else 1.0)  # (turned round on the upswing, so the edge leads)
	var top := hand + sw * 12.0
	ln(hand - sw * 8.0, hand + sw * 2.0 + n * 0.3, "grip", 1.4)
	ln(hand + sw * 2.0 + n * 0.3, top, "grip", 1.4)
	poly([top - sw * 3.2 + n * 1.6, top + sw * 0.8 + n * 1.6, top + sw * 0.9 - n * 1.6, top + sw * 2.4 - n * 5.4, top - sw * 0.6 - n * 6.2, top - sw * 4.4 - n * 5.0, top - sw * 3.0 - n * 1.6], "blade")
	dln(top + sw * 2.2 - n * 5.2, top - sw * 0.6 - n * 5.9, "blade_hi", 0.8)
	dln(top - sw * 0.6 - n * 5.9, top - sw * 4.2 - n * 4.9, "blade_hi", 0.8)
	ddot(top - sw * 1.2 - n * 2.6, 0.7, "rust")
	dln(top - sw * 2.8 + n * 0.6, top + sw * 0.6 + n * 0.6, dk("blade", 0.35), 0.8)
	f._tip = tp(top - sw * 0.8 - n * 6.0)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var q: Variant = "coat2" if rear else dk("coat", -0.06)
	ln(from, from.lerp(to, 0.82), q, arm_w)
	dln(from.lerp(to, 0.68), from.lerp(to, 0.78), "coat2", arm_w)
	dot(to, 1.6, dk("skin", 0.18) if rear else "skin")
