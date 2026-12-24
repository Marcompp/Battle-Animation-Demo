extends "res://scripts/characters/character.gd"
## A rune knight: a big northerner in blackened mail and plate under a grey wolf-fur mantle,
## a nasal helm, a braided red-blond beard, and a greatsword held in both hands with runes cut
## down the blade. Pose key "glow" (0 to 1) lights the runes ice-blue (the ones the varangian
## cuts in the air with his axe are the same letters).


func _init() -> void:
	arm_w = 2.8
	leg_w = 2.9
	waist = 3.1
	chest = 4.0


func poses() -> Dictionary:
	return {
		"idle": {"lean": 2, "crouch": 1, "stance": 5, "arm": 80, "sword": -80},
		"ready": {"lean": 10, "crouch": 4, "stance": 9, "arm": 60, "sword": -50},
		"run": {"arm": 120, "sword": -40},
		"run2": {"arm": 116, "sword": -36},
		"crit_ready": {"lean": -2, "crouch": 1, "stance": 6, "arm": -70, "sword": -90, "glow": 1.0},
		"hurt": {"arm": 80, "sword": -30},
		"fallen": {"arm": 90, "sword": 170, "arm2": 150},
	}


func _skeleton() -> void:
	super()
	both_hands(-3.8, -2.0)


func behind() -> void:
	# the fur mantle, hanging from the shoulders
	var s := sin(f.t * 2.0) * 0.4
	poly([b(-chest, 9.0), b(1.4, 9.4), b(-1.6, 4.0), hip + Vector2(-3.0 - hf * 0.6, 3.0), hip + Vector2(-6.2 - hf * 1.2 + s, 5.2), hip + Vector2(-5.6 - hf * 1.0, 0.4), b(-chest - 1.4, 5.0)], "fur")
	for i in 4:
		dln(b(-chest + 0.4 - i * 0.6, 8.2 - i * 1.6), hip + Vector2(-3.8 - i * 0.6 - hf * 0.8, 3.6 - i * 0.8), "fur2", 0.6)


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var s := 0.25 if rear else 0.0
	ln(hip, k, dk("mail", s), leg_w + 0.3)
	ln(k, ft + Vector2(0, -1), dk("steel", s), leg_w)
	dot(k, 1.7, dk("steel", s))
	ln(k.lerp(ft, 0.5), ft + Vector2(0, -1.2), dk("boots", s), leg_w + 0.6)
	shoe(k, ft, rear, "boots")


func torso() -> void:
	trunk("mail")
	# the mail skirt to the knee
	var x1 := lerpf(hip.x, fk.x, 0.7) + 2.4
	var x0 := lerpf(hip.x, bk.x, 0.8) - 2.6 - hf * 0.4
	poly([b(-3.1, 1.0), b(3.1, 1.0), Vector2(x1, hip.y + 5.6), Vector2(x0, hip.y + 5.8)], "mail")
	dln(Vector2(x0 + 0.6, hip.y + 5.0), Vector2(x1 - 0.4, hip.y + 4.8), "mail2", 0.6)
	# the plate over the chest, a rune on it
	poly([b(-chest + 0.6, 8.0), b(chest - 0.2, 8.0), b(chest - 0.6, 3.0), b(-chest + 1.0, 3.0)], "steel")
	dln(b(0.8, 7.2), b(0.8, 3.8), "rune", 0.7)
	dln(b(0.8, 6.8), b(2.2, 5.6), "rune", 0.7)
	dln(b(0.8, 5.8), b(2.2, 4.6), "rune", 0.7)
	ln(b(-3.2, 1.6), b(3.2, 1.6), "belt", 1.5)
	dot(b(1.6, 1.6), 1.0, "gold")


func face() -> void:
	skull()
	eye()
	# the beard, braided at the end, and the moustache
	poly([h(0.4, 1.0), h(3.4, 0.8), h(3.4, 3.4), h(2.0, 5.4), h(-0.6, 5.0), h(-2.0, 2.4)], "hair")
	ribbon([h(1.2, 4.6), h(1.4, 6.4), h(1.0, 7.6)], "hair", 1.6, 1.0)
	ddot(h(1.1, 6.6), 0.6, "gold")
	dln(h(1.6, 1.4), h(3.4, 1.8), dk("hair", 0.3), 0.6)
	# the nasal helm: a pointed steel cap and a bar down the nose, a fur-edged rim
	poly([h(-3.6, -0.4), h(-3.0, -3.4), h(0.0, -5.6), h(3.0, -3.4), h(3.6, -0.6)], "steel")
	dln(h(-2.4, -3.0), h(0.0, -5.0), "steel_hi", 0.6)
	ln(h(-3.8, -0.4), h(3.8, -0.6), "steel2", 1.1)
	ln(h(2.4, -0.8), h(2.8, 1.4), "steel2", 1.0)
	dln(h(-3.6, -0.2), h(-3.4, 2.4), "fur", 1.4)


func weapon() -> void:
	var n := Vector2(sw.y, -sw.x)
	ln(hand - sw * 5.2, hand + sw * 1.0, "grip", 1.5)
	dot(hand - sw * 5.8, 1.3, "steel2")
	ln(hand + sw * 1.4 - n * 3.6, hand + sw * 1.4 + n * 3.6, "steel2", 1.5)
	var tip := blade(hand + sw * 1.8, sw, 19.0, 2.8)
	var g := float(p.get("glow", 0.0))
	# the runes down the fuller
	var rc: Color = f.pal["rune"].lerp(Color(0.75, 0.95, 1.0), g)
	for i in 4:
		var q := hand + sw * (4.4 + i * 3.4)
		dln(q - sw * 1.0, q + sw * 1.0, rc, 0.7)
		dln(q, q + sw * 0.6 + n * (0.8 if i % 2 == 0 else -0.8), rc, 0.6)
	if g > 0.0 and not mono:
		ln(hand + sw * 2.0, tip, Color(0.6, 0.9, 1.0, 0.35 * g), 4.2)
		dot(tip, 1.0 + g * 1.4, Color(0.8, 0.97, 1.0, 0.6 * g))
	f._tip = tp(tip)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var s := 0.25 if rear else 0.0
	ln(from, to, dk("mail", s), arm_w)
	dot(from, 2.1, dk("steel", s))
	ln(from.lerp(to, 0.65), to, dk("steel", s), arm_w + 0.2)
	dot(to, 1.8, dk("glove", s))
