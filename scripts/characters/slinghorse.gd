extends "res://scripts/characters/character.gd"
## A sling horseman: a light rider on a small dappled grey, bare-armed in a sheepskin vest, a
## striped head-wrap with its tail flying, a bag of stones at the hip, and a leather sling.
## Pose keys as the slinger's: "whirl" spins it overhead, "sling" fixes the pouch's angle,
## "loaded" puts a stone in it.


func _init() -> void:
	mount = "horse"
	arm_w = 2.2
	chest = 3.0
	waist = 2.6
	arm2_rest = 120


func behind() -> void:
	var s := sin(f.t * 3.4) * 0.6
	ribbon([h(-2.6, -1.6), h(-5.6 - hf * 0.5, -0.4 + s), h(-8.6 - hf * 1.1, 1.0 - s), h(-10.8 - hf * 1.6, 2.6 + s)], "wrap", 1.8, 0.9)


func torso() -> void:
	trunk("tunic")
	# the fleece, open down the front
	poly([b(-chest, 7.4), b(-chest + 1.0, 8.6), b(0.2, 8.4), b(0.6, 1.0), b(-waist, 0.0)], "fleece")
	poly([b(chest - 1.0, 8.6), b(chest, 7.2), b(waist, 0.0), b(1.8, 1.0), b(1.6, 8.0)], "fleece")
	for i in 4:
		ddot(b(-2.4 + (i % 2) * 1.0, 1.8 + i * 1.6), 0.5, dk("fleece", 0.2))
	ln(b(-waist, 0.4), b(waist, 0.4), "belt", 1.1)
	# the bag of stones
	dot(b(-2.0, -1.4), 1.6, "bag")
	dln(b(-2.0, 0.2), b(-2.2, -0.6), "cord", 0.5)


func seat() -> void:
	var knee := hip + Vector2(4.5, 1.5)
	var ft := hip + Vector2(3.5, 7.5)
	ln(hip, knee, "pants", 2.5)
	ln(knee, ft, "pants", 2.2)
	# soft boots, wrapped up the shin
	ln(knee.lerp(ft, 0.45), ft, "boots", 2.4)
	dln(knee.lerp(ft, 0.55) + Vector2(-1.2, 0), knee.lerp(ft, 0.6) + Vector2(1.2, 0.4), "cord", 0.5)
	shoe(knee, ft + Vector2(0, 1), false, "boots")


func face() -> void:
	skull()
	eye()
	dln(h(1.4, -1.6), h(3.0, -1.2), "hair", 0.7)
	dln(h(2.0, 2.2), h(3.2, 2.0), dk("skin", 0.25), 0.5)
	# a lick of hair, then the head-wrap over it, striped
	poly([h(-3.0, 1.6), h(-3.2, -1.0), h(-1.6, 0.2), h(-1.8, 2.4)], "hair")
	poly([h(-3.4, -0.4), h(-3.0, -2.8), h(-0.6, -4.2), h(2.4, -3.6), h(3.4, -1.8), h(1.4, -1.6), h(-1.4, -1.0)], "wrap")
	dln(h(-3.0, -1.6), h(2.8, -2.6), "wrap2", 0.8)
	dln(h(-2.6, -3.0), h(1.4, -3.8), "wrap2", 0.6)


func weapon() -> void:
	var wl := float(p.get("whirl", 0.0))
	var pouch: Vector2
	if wl > 0.0:
		# a flat ring spun over the head, the cords sweeping round from the fist
		var ang: float = f.t * (14.0 + wl * 16.0)
		var oc := hand + Vector2(-1.0, -3.4)
		pouch = oc + Vector2(cos(ang) * 7.4, sin(ang) * 2.2)
		if not mono:
			var rc: Color = f.pal["cord"]
			rc.a = minf(0.6, 0.35 * wl)
			var prv := oc + Vector2(7.4, 0)
			for i in range(1, 17):
				var a2 := TAU * i / 16.0
				var nx := oc + Vector2(cos(a2) * 7.4, sin(a2) * 2.2)
				ln(prv, nx, rc, 0.5)
				prv = nx
	elif p.has("sling"):
		pouch = hand + Vector2.from_angle(deg_to_rad(float(p["sling"]))) * 6.6
	else:
		pouch = hand + Vector2(sin(f.t * 2.2) * 0.8, 6.0)
	var side := (pouch - hand).orthogonal().normalized() * 0.7
	ln(hand, pouch + side, "cord", 0.5)
	ln(hand, pouch - side, "cord", 0.5)
	dot(pouch, 1.1, "bag")
	if p.get("loaded", false):
		dot(pouch + Vector2(0, -0.3), 0.8, "stone")
	f._tip = f._tp(pouch)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var s := 0.18 if rear else 0.0
	ln(from, to, dk("skin", s), arm_w)
	dln(from.lerp(to, 0.7), from.lerp(to, 0.8), dk("cord", s), arm_w + 0.2)
	dot(to, 1.5, dk("skin", 0.1 + s))
	if not rear:
		dot(from, 2.0, "fleece")


func mount_body() -> void:
	super()
	if mono:
		return
	# dapples on the grey, and a plaited mane
	for q: Vector2 in [Vector2(-9, -19), Vector2(-6.4, -21), Vector2(-7.8, -16.6), Vector2(7.4, -18), Vector2(9.2, -20.6)]:
		dot(q, 0.9, dk("horse", -0.18))
	for i in 3:
		dot(Vector2(8.0, -24.4).lerp(Vector2(11.4, -31.0), i / 2.0), 0.7, "wrap")
