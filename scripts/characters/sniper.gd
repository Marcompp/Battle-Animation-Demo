extends "res://scripts/characters/gunner.gd"
## A winter sniper: a white snow smock with its hood up, a grey scarf pulled up over the mouth,
## white overtrousers tucked into felt boots, white mittens, and a long bolt-action rifle with a
## short scope, drawn with the batch 7 shooters' long gun.


func _init() -> void:
	arm_w = 2.4
	leg_w = 2.6
	waist = 2.7
	chest = 3.2
	arm2_rest = 110


func poses() -> Dictionary:
	var q := gun_poses(true)
	q["aim"] = {"lean": -2, "crouch": 3, "stance": 9, "arm": 2, "sword": 0, "ext": 1.0}
	return q


func _skeleton() -> void:
	super()
	if not p.has("arm2"):
		back = hand + sw * 6.0


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var s := 0.2 if rear else 0.0
	ln(hip, k, dk("pants", s), leg_w + 0.4)
	ln(k, ft + Vector2(0, -1), dk("pants", s), leg_w + 0.2)
	ln(k.lerp(ft, 0.55), ft + Vector2(0, -1), dk("boots", s), leg_w + 0.6)
	shoe(k, ft, rear, "boots")


func torso() -> void:
	trunk("coat")
	var fl := hf * 0.4
	poly([b(-waist, 1.4), b(waist, 1.4), hip + Vector2(waist + 1.6, 6.0), hip + Vector2(-waist - 1.4 - fl, 6.0)], "coat")
	dln(b(1.0, 8.4), hip + Vector2(1.6, 5.4), dk("coat", 0.15), 0.6)
	ln(b(-waist, 1.2), b(waist, 1.2), "belt", 1.2)
	dpoly([b(1.4, 2.0), b(3.0, 2.0), b(3.0, 0.6), b(1.4, 0.6)], "pouch")
	dpoly([b(-1.0, 2.0), b(0.6, 2.0), b(0.6, 0.6), b(-1.0, 0.6)], "pouch")


func face() -> void:
	skull()
	# the scarf over the mouth, the eyes in a slot of shadow
	poly([h(-1.0, 0.6), h(3.4, 0.4), h(3.2, 3.2), h(-0.4, 3.6)], "scarf")
	dln(h(0.0, 1.6), h(3.2, 1.4), dk("scarf", 0.2), 0.5)
	dpoly([h(0.2, -1.6), h(3.2, -1.4), h(3.2, 0.4), h(0.2, 0.6)], dk("skin", 0.3))
	dln(h(1.6, -0.6), h(2.6, -0.6), "eye", 0.9)
	# the hood, up and close round the face
	poly([h(-3.8, 2.6), h(-4.2, -1.4), h(-2.0, -4.2), h(1.4, -4.4), h(3.8, -2.4), h(3.6, -1.4), h(1.2, -2.0), h(-0.4, -1.0), h(-0.8, 2.6), h(-2.2, 4.0)], "coat")
	dln(h(-2.0, -3.6), h(3.2, -2.0), dk("coat", 0.12), 0.6)


func weapon() -> void:
	var mz := long_gun(17.0, "stock", "barrel", 1.2)
	var n := Vector2(sw.y, -sw.x)
	var kick := float(p.get("recoil", 0.0))
	var at := hand - sw * kick * 1.2
	# the scope, on its mounts over the action
	ln(at + sw * 0.8 + n * 1.4, at + sw * 1.0 + n * 2.0, "barrel", 0.6)
	ln(at + sw * 4.0 + n * 1.2, at + sw * 4.2 + n * 2.0, "barrel", 0.6)
	ln(at - sw * 0.6 + n * 2.3, at + sw * 5.6 + n * 2.3, "barrel", 1.3)
	ddot(at + sw * 5.6 + n * 2.3, 0.6, "lens")
	# the bolt handle
	dln(at - sw * 0.4, at - sw * 0.6 - n * 1.4, "barrel", 0.6)
	flash_at(mz)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var s := 0.15 if rear else 0.0
	ln(from, to, dk("coat", s), arm_w)
	dot(to, 1.6, dk("glove", s))
