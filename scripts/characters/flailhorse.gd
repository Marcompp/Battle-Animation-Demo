extends "res://scripts/characters/character.gd"
## A flail horseman: a knight in mail under a black and gold surcoat, a flat-topped great helm
## with a gold cross for its vision slits and a crest of black and gold plumes, riding a horse
## draped to the hocks in his colours (the roster's caparison). He swings a morning star: a
## short haft and a chain to a spiked iron ball. Pose keys as the flail's: "fling", "chain",
## "aim" with "reach".


func _init() -> void:
	mount = "horse"
	arm_w = 2.7
	chest = 3.6
	waist = 3.0
	arm2_rest = 60


func behind() -> void:
	var s := sin(f.t * 3.0) * 0.5
	for i in 3:
		var q := h(-1.0 + i * 1.0, -5.6)
		ribbon([q, q + Vector2(-2.4 - hf * 0.4 - i * 0.6, -2.0 + s + i * 0.6), q + Vector2(-5.0 - hf * 1.0 - i * 0.8, 0.2 - s + i * 1.2)], "plume" if i % 2 == 0 else "gold", 1.6, 0.8)


func torso() -> void:
	trunk("mail")
	# the surcoat, quartered black and gold
	poly([b(-chest + 0.4, 7.6), b(chest - 0.4, 7.4), b(waist, 0.0), b(-waist, 0.0)], "tunic")
	dpoly([b(0.2, 7.5), b(chest - 0.4, 7.4), b(waist - 0.2, 3.8), b(0.2, 3.8)], "gold")
	dpoly([b(-waist + 0.2, 3.8), b(0.2, 3.8), b(0.2, 0.2), b(-waist, 0.2)], "gold")
	ln(b(-waist, 0.6), b(waist, 0.6), "belt", 1.2)


func seat() -> void:
	var knee := hip + Vector2(4.5, 1.5)
	var ft := hip + Vector2(3.5, 7.5)
	ln(hip, knee, "mail", 2.6)
	ln(knee, ft, "mail", 2.3)
	# the surcoat's skirt over the thigh, and a steel knee cop
	poly([b(-3.0, 1.0), b(3.0, 0.8), knee + Vector2(1.4, 0.6), hip + Vector2(-3.6 - hf * 0.4, 4.4)], "tunic")
	dpoly([b(0.0, 0.8), b(3.0, 0.8), knee + Vector2(1.4, 0.6), hip + Vector2(1.6, 3.0)], "gold")
	dot(knee, 1.6, "helm")
	shoe(knee, ft + Vector2(0, 1), false, "boots")


func face() -> void:
	# a great helm: no face at all, a box of steel with a gold cross on its front
	ln(b(0.2, 8.0), head, "mail", 2.6)
	poly([h(-3.4, -3.6), h(3.8, -3.6), h(4.0, 3.4), h(-3.2, 3.6)], "helm")
	dpoly([h(-3.2, -3.6), h(-0.6, -3.6), h(-0.8, 3.5), h(-3.0, 3.6)], dk("helm", 0.2))
	ln(h(1.2, -0.6), h(4.0, -0.6), "eye", 1.0)
	dln(h(2.6, -3.2), h(2.6, 3.0), "gold", 0.9)
	dln(h(1.0, -0.6), h(4.0, -0.6), "gold", 0.4)
	for i in 3:
		ddot(h(3.0, 1.2 + i * 0.7), 0.3, "eye")


func weapon() -> void:
	var top := hand + sw * 6.0
	var cd: Vector2
	var l := 10.0
	if p.has("aim"):
		var av: Vector2 = Vector2(p["aim"]) - top
		cd = av.normalized()
		l = lerpf(10.0, av.length(), clampf(float(p.get("reach", 1.0)), 0.0, 1.0))
	elif p.has("chain"):
		cd = Vector2.from_angle(deg_to_rad(float(p["chain"])))
	else:
		var hang := Vector2(0.15, 1.0).normalized().rotated(sin(f.t * 3.0) * 0.12)
		cd = hang.slerp(sw, clampf(float(p.get("fling", 0.0)), 0.0, 1.0))
	var e := int(p.get("echo", 0))
	if e > 0 and not mono:
		for i in range(1, e + 1):
			var ec: Color = f.pal["iron"]
			ec.a = 0.45 / i
			dot(top + cd.rotated(deg_to_rad(-i * 26.0)) * l, 2.6, ec)
	ln(hand - sw * 2.5, top, "grip", 1.8)
	dot(top, 0.9, "gold")
	var links := maxi(5, int(l / 2.5))
	for i in range(1, links):
		dot(top + cd * l * i / links, 0.55, "blade")
	var B := top + cd * l
	for k in 6:
		ln(B, B + Vector2.from_angle(k * TAU / 6.0 + 0.3) * 3.9, "blade", 0.9)
	dot(B, 2.6, "iron")
	ddot(B + Vector2(-0.8, -0.8), 0.8, "blade_hi")
	f._tip = f._tp(B)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var s := 0.2 if rear else 0.0
	ln(from, to, dk("mail", s), arm_w)
	dot(to, 1.7, dk("boots", s))
	if not rear:
		dot(from, 2.6, "helm")
		dln(from + Vector2(-1.8, 0.8), from + Vector2(2.0, 0.6), dk("helm", 0.3), 0.6)
