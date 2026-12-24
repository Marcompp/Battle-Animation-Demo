extends "res://scripts/characters/character.gd"
## An ifrit: a great red demon of fire. Horns through a gold-pinned turban, burning eyes, a
## pointed black beard, smoke-dark bat wings and a tail, a bare chest, gold armbands and sash,
## and wide sirwal trousers. Flame licks up from the turban. He fights with fire from the
## hands; "blade" conjures a curved sword of flame in the front one.


func _init() -> void:
	arm_w = 2.9
	leg_w = 3.0
	waist = 3.0
	chest = 4.0
	arm2_rest = 110


func poses() -> Dictionary:
	return {
		"idle": {"lean": 2, "crouch": 1, "stance": 5, "arm": 60, "sword": -40, "arm2": 110},
		"ready": {"lean": 6, "crouch": 2, "stance": 7, "arm": 20, "sword": -30, "arm2": 60},
		"cast": {"lean": -6, "crouch": 1, "stance": 7, "arm": -60, "sword": -70, "arm2": -120},
		"cast_up": {"lean": 10, "crouch": 3, "stance": 8, "arm": -4, "sword": 0, "arm2": 150, "ext": 0.8},
		"crit_ready": {"lean": -10, "crouch": 0, "stance": 5, "arm": -110, "sword": -90, "arm2": -70},
		"windup": {"lean": -10, "crouch": 2, "stance": 8, "arm": -130, "sword": -160, "arm2": -60},
		"slash": {"lean": 22, "crouch": 4, "stance": 11, "arm": 30, "sword": 50, "arm2": 150},
		"slash_up": {"lean": 4, "crouch": 2, "stance": 9, "arm": -50, "sword": -70, "arm2": 150},
		"thrust": {"lean": 18, "crouch": 3, "stance": 12, "arm": 0, "sword": 0, "arm2": 160, "ext": 1.0},
		"run": {"lean": 18, "arm": 60, "sword": -30, "arm2": 130, "hair": 4},
		"run2": {"lean": 17, "arm": 66, "sword": -26, "arm2": 120, "hair": 5},
		"jump": {"arm": -60, "sword": -80, "arm2": -100},
		"dodge": {"lean": -18, "arm": 50, "sword": -40, "arm2": 150},
		"hurt": {"lean": -16, "arm": 70, "sword": 40, "arm2": 150},
		"fallen": {"arm": 90, "sword": 150, "arm2": 160},
	}


func behind() -> void:
	var s := sin(f.t * 2.6) * 0.8
	var spread := 1.0 + float(p.get("wings", 0.0))
	# bat wings, dark as smoke
	var r := sh - fwd * 2.4
	var tip := r + Vector2(-6.0, -8.0 - s) * spread
	poly([r, tip, r + Vector2(-8.4, -3.0 - s) * spread, r + Vector2(-10.6, 0.6) * spread, r + Vector2(-7.0, 1.4) * spread, r + Vector2(-5.2, 4.6), r + Vector2(-2.0, 4.0)], "wing")
	dln(r, tip, dk("wing", -0.3), 0.7)
	dln(r, r + Vector2(-10.6, 0.6) * spread, dk("wing", -0.3), 0.5)
	# the tail, ending in a lick of flame
	var t0 := b(-waist, 0.6)
	var t1 := t0 + Vector2(-4.4 - hf, 3.6)
	var t2 := t1 + Vector2(-3.4, -3.0 + s)
	ribbon([t0, t1, t2], "skin", 1.4, 0.8)
	poly([t2 + Vector2(0.4, -1.2), t2 + Vector2(-1.4, -3.4 - s), t2 + Vector2(-1.2, 0.6)], "flame")


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	# wide sirwal trousers, gathered at the ankle
	var q: Variant = dk("pants", 0.2) if rear else "pants"
	var m := hip.lerp(k, 0.5)
	poly([hip + Vector2(-2.0, 0), hip + Vector2(2.0, 0), m + Vector2(2.8, 0), k + Vector2(2.6, 0.4), ft + Vector2(1.6, -2.0), ft + Vector2(-1.4, -2.0), k + Vector2(-2.4, 0.4), m + Vector2(-2.8, 0)], q)
	dln(ft + Vector2(-1.4, -2.0), ft + Vector2(1.6, -2.0), "gold", 0.7)
	shoe(k, ft, rear, "boots")


func torso() -> void:
	trunk("skin")
	dln(b(0.6, 7.0), b(3.4, 6.4), dk("skin", 0.25), 0.6)
	dln(b(1.4, 4.2), b(3.0, 4.0), dk("skin", 0.2), 0.5)
	dln(b(1.4, 2.4), b(3.0, 2.2), dk("skin", 0.2), 0.5)
	# the sash, its end hanging
	poly([b(-waist - 0.2, 1.6), b(waist + 0.4, 1.6), b(waist + 0.4, -0.6), b(-waist - 0.2, -0.6)], "sash")
	poly([b(-waist, 0.4), b(-waist - 1.4 - hf * 0.4, -4.4), b(-waist + 0.4, -4.0)], dk("sash", 0.15))
	ddot(b(0.8, 0.5), 0.8, "gem")


func face() -> void:
	skull()
	ddot(h(1.8, -0.4), 0.9, "eye")
	ddot(h(1.9, -0.4), 0.45, Color(1, 1, 1))
	dln(h(0.6, -1.6), h(3.0, -1.0), dk("skin", 0.45), 0.8)
	# the beard: black and pointed
	poly([h(0.0, 1.4), h(3.2, 1.2), h(2.4, 3.4), h(1.4, 6.0), h(0.6, 3.0)], "hair")
	dln(h(1.4, 1.4), h(3.2, 1.8), "hair", 0.6)
	# flame from the crown, the horns, then the turban round them
	var s := sin(f.t * 9.0) * 0.6
	poly([h(-2.0, -4.0), h(-1.8 - hf * 0.6, -8.6 + s), h(-0.6, -6.6), h(0.2 - hf * 0.4, -9.4 - s), h(0.8, -6.0), h(2.0 - hf * 0.3, -7.6 + s), h(1.6, -4.0)], "flame")
	dpoly([h(-1.0, -4.4), h(-0.4 - hf * 0.4, -7.4 - s), h(0.6, -4.4)], "flame2")
	poly([h(-2.0, -2.6), h(-4.4, -4.8), h(-4.6, -7.0), h(-3.0, -5.2), h(-0.8, -3.6)], "horn")
	poly([h(1.6, -2.8), h(3.4, -4.6), h(4.4, -6.6), h(3.0, -3.0), h(2.4, -2.0)], "horn")
	poly([h(-3.4, -1.2), h(-3.6, -3.4), h(-2.0, -5.0), h(1.4, -5.2), h(3.4, -3.8), h(3.2, -2.2), h(-0.4, -2.0)], "turban")
	dln(h(-3.0, -2.2), h(3.0, -3.2), dk("turban", 0.2), 0.6)
	dln(h(-2.4, -3.8), h(2.6, -4.6), dk("turban", 0.2), 0.5)
	ddot(h(2.4, -3.2), 0.8, "gold")
	ddot(h(2.4, -3.2), 0.4, "gem")


func weapon() -> void:
	if p.get("blade", false):
		ln(hand - sw * 1.2, hand + sw * 1.2, "gold", 1.4)
		var tip := blade(hand + sw * 1.2, sw, 13.0, 2.0, 2.4)
		var n := Vector2(sw.y, -sw.x)
		if not mono:
			for i in 4:
				var q := hand + sw * (3.0 + i * 3.0) + n * (0.3 * i * i * 0.2)
				dpoly([q + n * 0.8, q - sw * 1.4 + n * (2.6 + sin(f.t * 12.0 + i) * 0.6), q - sw * 2.0], "flame")
		f._tip = f._tp(tip)
		return
	var ad := (hand - sh).normalized()
	ddot(hand + ad * 1.6, 1.4 + sin(f.t * 10.0) * 0.3, Color(f.pal["flame"], 0.8))
	ddot(hand + ad * 1.6, 0.7, "flame2")
	f._tip = f._tp(hand + ad * 1.8)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var q: Variant = dk("skin", 0.15) if rear else "skin"
	ln(from, to, q, arm_w)
	ln(from.lerp(to, 0.25), from.lerp(to, 0.35), "gold", arm_w + 0.3)
	ln(from.lerp(to, 0.8), from.lerp(to, 0.9), "gold", arm_w + 0.3)
	dot(to, 1.7, q)
