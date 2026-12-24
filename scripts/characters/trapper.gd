extends "res://scripts/characters/bowyer.gd"
## A trapper: a fur cap with a ringed tail hanging down the back, a thick black beard, a
## fringed buckskin coat, a fox pelt over one shoulder, a short recurve bow, and an iron
## leg-hold trap hung on his belt (the hobgoblin's kind of trap, smaller). "notrap" (true)
## takes it off the belt: it is out on the ground.


func _init() -> void:
	super()
	bow_len = 8.0
	bow_curve = 2.8
	recurve = true
	chest = 3.2
	waist = 2.6


func poses() -> Dictionary:
	var q := archer_poses()
	q["idle"] = {"lean": 8, "crouch": 3, "stance": 6, "arm": 50, "sword": 50, "arm2": 100}
	return q


func behind() -> void:
	quiver()
	# the cap's tail, ringed
	var s := sin(f.t * 2.4) * 0.5
	var pts := [h(-2.6, -1.4), h(-4.4 - hf * 0.3, 1.0 + s), h(-5.0 - hf * 0.6, 3.8), h(-5.2 - hf * 0.9, 6.6 + s)]
	ribbon(pts, "fur", 2.4, 1.8)
	for i in 3:
		var q: Vector2 = pts[i].lerp(pts[i + 1], 0.6)
		dln(q + Vector2(-1.0, -0.2), q + Vector2(1.0, 0.2), "fur2", 0.9)
	dot(pts[3], 1.0, "fur2")


func torso() -> void:
	trunk("tunic")
	# the coat's skirt, fringed
	poly([b(-waist, 1.0), b(waist, 1.0), b(waist + 1.0 + hf * 0.1, -3.6), b(-waist - 1.2 - hf * 0.3, -3.6)], "tunic")
	for i in 5:
		var x := -waist - 0.8 + i * 1.3
		ln(b(x, -3.4), b(x - 0.3 - hf * 0.1, -4.8), "tunic2", 0.6)
	# fringe across the chest
	for i in 4:
		dln(b(-2.4 + i * 1.4, 6.6), b(-2.6 + i * 1.4, 5.2), "tunic2", 0.5)
	ln(b(-waist - 0.1, 1.0), b(waist + 0.1, 1.0), "belt", 1.3)
	ddot(b(1.2, 1.0), 0.7, "steel")
	# the fox pelt over the front shoulder, its head on his chest
	poly([b(-1.6, 9.0), b(chest, 8.4), b(chest + 0.6, 6.0), b(1.6, 5.0), b(0.6, 7.0)], "pelt")
	poly([b(1.4, 5.6), b(3.4, 5.4), b(2.0, 4.0)], "pelt")
	ddot(b(2.0, 5.0), 0.4, "eye")
	# the trap on the belt
	if not p.get("notrap", false):
		var t := b(-1.6, -0.8)
		ln(t + Vector2(-2.0, 0), t + Vector2(2.0, 0), "steel", 1.2)
		ln(t + Vector2(-2.0, 0), t + Vector2(-1.4, 2.6), "steel", 0.8)
		ln(t + Vector2(2.0, 0), t + Vector2(1.4, 2.6), "steel", 0.8)
		ln(t + Vector2(-1.4, 2.6), t + Vector2(1.4, 2.6), "steel", 0.8)
		dln(b(-1.0, 1.0), t, "steel2", 0.5)


func face() -> void:
	skull()
	eye()
	# the black beard
	poly([h(0.6, 0.9), h(3.2, 1.0), h(3.0, 2.6), h(1.8, 3.9), h(-0.2, 3.5), h(-1.2, 1.6)], "hair")
	dln(h(1.6, 0.8), h(3.4, 1.0), dk("hair", -0.2), 0.5)
	# the fur cap
	poly([h(-3.8, 0.0), h(-3.6, -2.8), h(-1.6, -4.6), h(1.4, -4.6), h(3.4, -3.0), h(3.8, -1.0), h(1.0, -1.6), h(-1.4, -1.2)], "fur")
	dln(h(-3.0, -2.2), h(3.0, -2.6), "fur2", 0.6)
	dln(h(-1.0, -4.0), h(1.0, -4.2), dk("fur", -0.25), 0.5)
