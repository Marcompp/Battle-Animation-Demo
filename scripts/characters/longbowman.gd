extends "res://scripts/characters/bowyer.gd"
## A yeoman longbowman: an iron kettle hat, a padded white jack with a red cross on it, hose,
## a bag of arrows at the hip, a lead maul hanging from the belt, and a yew bow nearly as tall
## as he is, taller than the batch 20 ranger's. "maul" puts the maul in his rear hand.


func _init() -> void:
	super()
	arm_w = 2.4
	chest = 3.2
	waist = 2.6
	bow_len = 13.0
	bow_curve = 2.6


func poses() -> Dictionary:
	var q := archer_poses()
	q["idle"] = {"lean": 2, "crouch": 1, "stance": 6, "arm": 66, "sword": 6, "arm2": 100}
	return q


func held() -> bool:
	return not p.get("maul", false) and super()


func behind() -> void:
	# the arrow bag, at the back of the hip
	poly([b(-2.0, 2.6), b(-4.6, 2.2), b(-4.4, -2.6), b(-2.4, -2.4)], "quiver")
	for i in 3:
		ln(b(-2.6 - i * 0.7, 2.4), b(-2.4 - i * 1.0, 6.0), "fletch", 0.9)


func torso() -> void:
	trunk("tunic")
	var fl := hf * 0.3
	poly([b(-waist, 1.4), b(waist, 1.4), hip + Vector2(waist + 1.4, 4.6), hip + Vector2(-waist - 1.2 - fl, 4.6)], "tunic")
	for i in 4:
		dln(b(-2.4, 7.6 - i * 1.8), b(2.6, 7.4 - i * 1.8), dk("tunic", 0.12), 0.5)
	# the red cross
	dln(b(0.8, 8.0), b(0.8, 2.8), "cross", 1.2)
	dln(b(-1.4, 6.0), b(3.0, 6.0), "cross", 1.2)
	ln(b(-waist - 0.1, 1.2), b(waist + 0.1, 1.2), "belt", 1.2)
	if not p.get("maul", false):
		ln(b(1.6, 1.0), b(2.2, -3.4), "grip", 0.9)
		poly([b(1.0, -3.0), b(3.4, -3.4), b(3.4, -5.0), b(1.0, -4.6)], "lead")


func face() -> void:
	skull()
	poly([h(-3.2, 1.4), h(-3.4, -0.8), h(-1.2, -1.2), h(-1.0, 1.4)], "hair")
	dpoly([h(0.6, 1.6), h(3.0, 1.4), h(2.6, 3.0), h(0.6, 2.8)], dk("hair", -0.1))  # a short beard
	eye()
	# the kettle hat: a domed crown and a broad sloping brim
	poly([h(-2.8, -1.4), h(-2.4, -3.8), h(0.2, -4.8), h(2.6, -3.8), h(3.0, -1.6)], "steel")
	poly([h(-5.4, -0.2), h(-2.8, -1.8), h(3.0, -2.0), h(5.6, -0.4), h(5.2, 0.2), h(-5.0, 0.4)], "steel")
	dln(h(-1.4, -4.0), h(1.4, -4.2), "blade_hi", 0.6)
	dln(h(-2.6, -1.6), h(2.8, -1.8), dk("steel", 0.3), 0.6)


func weapon() -> void:
	bow()
	if p.get("maul", false):
		var d := Vector2.from_angle(deg_to_rad(float(p.get("arm2", 0.0))))
		var e := back + d * 5.0
		ln(back - d * 1.4, e, "grip", 1.0)
		var n := Vector2(d.y, -d.x)
		poly([e + n * 2.0 - d * 0.6, e + n * 2.0 + d * 1.6, e - n * 1.6 + d * 1.6, e - n * 1.6 - d * 0.6], "lead")


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var s := 0.18 if rear else 0.0
	ln(from, to, dk("tunic", s), arm_w)
	if not rear:
		ln(from.lerp(to, 0.55), to, "bracer", arm_w + 0.2)
	dot(to, 1.4, dk("skin", s))
