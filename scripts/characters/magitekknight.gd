extends "res://scripts/characters/character.gd"
## A magitek knight: steel plate with brass fittings, a crystal core glowing in the chest,
## a closed helm with a lit visor slit, two vents on the back that puff steam, and a broad
## magitek blade with a glowing channel down its middle and a crystal at the guard: it cuts
## like a sword and fires bolts from its tip. Pose key "charge" (0 to 1) fills the channel.


func _init() -> void:
	arm_w = 2.8
	leg_w = 3.0
	waist = 3.2
	chest = 4.0


func poses() -> Dictionary:
	return {
		"idle": {"lean": 2, "crouch": 1, "stance": 6, "arm": 50, "sword": -60},
		"ready": {"lean": 8, "crouch": 3, "stance": 8, "arm": 40, "sword": -20},
		"crit_ready": {"lean": -2, "crouch": 2, "stance": 8, "arm": -70, "sword": -90, "charge": 0.6},
	}


func _skeleton() -> void:
	super()
	both_hands(-4.0, -2.0)


func behind() -> void:
	# the back vents
	for i in 2:
		var v := b(-chest - 0.4, 6.6 - i * 2.4)
		poly([v + up * 0.8, v - fwd * 2.2 + up * 1.2, v - fwd * 2.2 - up * 0.4, v - up * 0.6], "steel2")
		dln(v - fwd * 2.0 + up * 0.8, v - fwd * 2.0, "brass", 0.6)


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var s := 0.18 if rear else 0.0
	ln(hip, k, dk("steel2", s), leg_w + 0.3)
	ln(k, ft + Vector2(0, -1), dk("steel", s), leg_w)
	dot(k, 1.9, dk("brass", s))
	shoe(k, ft, rear, "steel2")


func torso() -> void:
	trunk("steel")
	dpoly([b(-chest + 0.8, 8.2), b(chest - 0.8, 8.0), b(chest - 1.4, 6.4), b(-chest + 1.4, 6.6)], dk("steel", -0.2))
	# the tassets
	poly([b(-waist - 0.4, 0.6), b(waist + 0.6, 0.6), b(waist + 1.2, -2.8), b(-waist - 1.0, -2.8)], "steel2")
	dln(b(-waist - 0.6, -1.2), b(waist + 0.8, -1.2), "brass", 0.5)
	ln(b(-waist - 0.2, 0.9), b(waist + 0.2, 0.9), "brass", 1.0)
	# the core, in a brass ring, and the pipes that run from it
	var cc := b(1.0, 5.0)
	dot(cc, 1.7, "brass")
	ddot(cc, 1.1, "crystal")
	ddot(cc + Vector2(-0.3, -0.3), 0.4, Color(1, 1, 1))
	dln(cc + fwd * -1.6, b(-chest + 0.6, 7.6), "brass", 0.5)
	dln(cc + fwd * -1.4 - up * 0.8, b(-chest + 0.6, 2.4), "brass", 0.5)


func face() -> void:
	# the helm: rounded, a crest of brass, the visor slit glowing
	ln(b(0.2, 8.0), head, "steel2", 2.4)
	dot(h(0, 0), 3.3, "steel")
	poly([h(-3.4, 0.6), h(-3.2, 3.0), h(2.8, 3.2), h(3.4, 0.8)], "steel")
	dln(h(0.6, -0.4), h(3.2, -0.6), "glow", 0.9)
	dln(h(1.6, 0.6), h(3.0, 1.6), "steel2", 0.5)
	poly([h(-1.6, -3.2), h(1.2, -3.4), h(-3.2, -6.0), h(-4.0, -5.0)], "brass")


func weapon() -> void:
	var n := Vector2(sw.y, -sw.x)
	ln(hand - sw * 3.4, hand + sw * 1.2, "grip", 1.4)
	dot(hand - sw * 3.6, 0.9, "brass")
	# the guard, with its crystal
	ln(hand + sw * 1.2 + n * 2.4, hand + sw * 1.2 - n * 2.4, "brass", 1.2)
	ddot(hand + sw * 1.2, 0.8, "crystal")
	var u := hand + sw * 1.8
	var tip := u + sw * 14.0
	poly([u + n * 1.5, u + sw * 12.0 + n * 1.5, tip, u + sw * 12.0 - n * 1.5, u - n * 1.5], "blade")
	dln(u - n * 1.4, u + sw * 12.0 - n * 1.4, "blade_hi", 0.5)
	# the channel down the middle, glowing more as it charges
	var ch := float(p.get("charge", 0.0))
	var g: Color = f.pal["glow"]
	g.a = 0.45 + ch * 0.55
	dln(u + sw * 0.6, u + sw * lerpf(4.0, 12.6, maxf(ch, 0.3)), g, 0.7 + ch * 0.4)
	if ch > 0.0 and not mono:
		var hz := g
		hz.a = 0.25 * ch
		dot(tip - sw * 2.0, 1.6 + ch * 2.2, hz)
	f._tip = f._tp(tip)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var s := 0.18 if rear else 0.0
	ln(from, to, dk("steel2", s), arm_w)
	ln(from.lerp(to, 0.5), to, dk("steel", s), arm_w + 0.3)
	dot(to, 1.7, dk("steel2", s))
	# the pauldron
	var o := -0.6 if rear else 0.4
	poly([from + Vector2(-2.8 + o, -1.8), from + Vector2(2.6 + o, -2.0), from + Vector2(3.0 + o, 2.2), from + Vector2(-3.0 + o, 2.4)], dk("steel", s - 0.1))
	dln(from + Vector2(-2.8 + o, 2.0), from + Vector2(2.8 + o, 1.8), dk("brass", s), 0.6)
