extends "res://scripts/characters/character.gd"
## An enlightened one: he sits cross-legged on the air and never stands. Blue-black curls
## with a topknot, long earlobes, eyes half shut, a saffron robe over the rear shoulder and
## across the lap, and a ring of light behind the head. The hands do the fighting: the front
## one opens into a palm of light.


func _init() -> void:
	arm_w = 2.2
	waist = 3.0
	chest = 3.3
	arm2_rest = 70


func poses() -> Dictionary:
	return {
		"idle": {"lean": 0, "crouch": 0, "stance": 0, "arm": 80, "sword": 0, "arm2": 70},
		"ready": {"lean": 2, "crouch": 0, "stance": 0, "arm": 40, "sword": -60, "arm2": 70},
		"cast": {"lean": -4, "crouch": 0, "stance": 0, "arm": -50, "sword": -90, "arm2": 70},
		"cast_up": {"lean": 6, "crouch": 0, "stance": 0, "arm": -6, "sword": -90, "arm2": 70, "ext": 0.8},
		"crit_ready": {"lean": 0, "crouch": 0, "stance": 0, "arm": -70, "sword": -90, "arm2": -110},
		"windup": {"lean": -6, "crouch": 0, "stance": 0, "arm": -120, "sword": -90, "arm2": 70},
		"slash": {"lean": 10, "crouch": 0, "stance": 0, "arm": 20, "sword": -90, "arm2": 70},
		"slash_up": {"lean": 2, "crouch": 0, "stance": 0, "arm": -50, "sword": -90, "arm2": 70},
		"thrust": {"lean": 8, "crouch": 0, "stance": 0, "arm": -4, "sword": -90, "arm2": 70, "ext": 1.2, "finger": true},
		"run": {"lean": 8, "crouch": 0, "stance": 0, "arm": 80, "sword": 0, "arm2": 70},
		"run2": {"lean": 8, "crouch": 0, "stance": 0, "arm": 80, "sword": 0, "arm2": 70},
		"jump": {"lean": 0, "crouch": 0, "stance": 0, "arm": 80, "sword": 0, "arm2": 70},
		"dodge": {"lean": -14, "crouch": 0, "stance": 0, "arm": 60, "sword": 0, "arm2": 70},
		"hurt": {"lean": -16, "crouch": 0, "stance": 0, "arm": 70, "sword": 0, "arm2": 120},
		"fallen": {"lean": -30, "crouch": 0, "stance": 0, "arm": 100, "sword": 0, "arm2": 150},
	}


## He floats a little off the ground, seated, rising and falling with his breath.
func draw(pose: Dictionary, c0: Color, flat: bool) -> void:
	var lift := 0.0 if float(pose.get("lean", 0.0)) <= -29.0 else 1.5 + sin(f.t * 1.6) * 1.0
	f._base.y += 4.0 - lift
	super(pose, c0, flat)


func behind() -> void:
	# the ring of light
	var c: Color = f.pal["glow"]
	ddot(h(-1.0, -0.4), 5.6, Color(c, 0.22))
	ddot(h(-1.0, -0.4), 4.6, Color(c, 0.18))


## Both legs folded under him: thighs forward, shins crossed back to the hip.
func leg(_k: Vector2, _ft: Vector2, rear: bool) -> void:
	var q: Variant = dk("skin", 0.2) if rear else "skin"
	var dn := -up
	var knee := hip + fwd * (5.6 if rear else 6.2) + dn * (1.2 if rear else 2.0)
	var ft := hip + fwd * (1.4 if rear else 2.4) + dn * (2.6 if rear else 1.6)
	ln(hip, knee, q, leg_w + 0.6)
	ln(knee, ft, q, leg_w)
	if not rear:
		ddot(hip + fwd * 3.2 + dn * 0.6, 1.0, dk("skin", 0.1))  # the sole turned up


func torso() -> void:
	trunk("skin")
	var dn := -up
	# the robe over the lap, down past the knees
	poly([b(-waist - 0.4, 1.2), b(waist + 0.4, 1.6), hip + fwd * 7.2 + dn * 0.6, hip + fwd * 7.4 + dn * 2.8, hip + fwd * 2.0 + dn * 3.6, hip - fwd * 3.4 + dn * 3.0], "robe")
	dln(hip + fwd * 1.0 + dn * 1.2, hip + fwd * 6.6 + dn * 1.6, "robe2", 0.5)
	dln(hip - fwd * 1.8 + dn * 2.4, hip + fwd * 4.0 + dn * 3.0, "robe2", 0.5)
	# over the rear shoulder and across the chest
	poly([b(-chest, 8.6), b(-0.4, 8.6), b(chest - 0.2, 3.0), b(waist + 0.2, 0.0), b(-waist, 0.0), b(-chest, 3.0)], "robe")
	dln(b(-0.4, 8.4), b(chest - 0.4, 3.2), "robe2", 0.6)
	ddot(b(1.8, 6.6), 0.4, dk("skin", 0.3))


func face() -> void:
	skull()
	# the curls and the topknot
	poly([h(-3.2, 0.6), h(-3.4, -1.6), h(-2.2, -3.2), h(0.4, -3.6), h(2.4, -3.0), h(3.0, -1.8), h(1.0, -2.0), h(-1.2, -1.4), h(-1.6, 0.8)], "hair")
	dot(h(-0.6, -4.0), 1.8, "hair")
	for i in 4:
		ddot(h(-2.4 + i * 1.4, -2.6 + absf(i - 1.5) * 0.3), 0.5, dk("hair", -0.3))
	# the long earlobe
	poly([h(-0.4, -0.4), h(0.4, -0.2), h(0.4, 3.0), h(-0.4, 3.4)], dk("skin", 0.08))
	# half-shut eyes, the dot on the brow, a small smile
	dln(h(1.2, -0.3), h(2.4, 0.0), "eye", 0.6)
	ddot(h(2.6, -1.6), 0.4, "gold")
	dln(h(2.0, 1.8), h(2.8, 1.6), dk("skin", 0.35), 0.5)


## The front hand: an open palm, fingers up, or one finger out.
func weapon() -> void:
	var ad := (hand - sh).normalized()
	if p.get("finger", false):
		dln(hand, hand + ad * 2.2, "skin", 0.7)
		f._tip = f._tp(hand + ad * 2.6)
		return
	var upv := Vector2(ad.y, -ad.x) if ad.x >= 0.0 else Vector2(-ad.y, ad.x)
	poly([hand + ad * 0.4 - upv * 0.8, hand + ad * 1.6 - upv * 0.4, hand + ad * 1.6 + upv * 2.4, hand + ad * 0.6 + upv * 2.6, hand - ad * 0.4 + upv * 1.0], "skin")
	f._tip = f._tp(hand + ad * 1.8 + upv * 1.0)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	if rear:
		ln(from, to, "robe2", arm_w)
	else:
		ln(from, to, "skin", arm_w)
		dln(from.lerp(to, 0.75), from.lerp(to, 0.82), "gold", 2.0)
	dot(to, 1.3, dk("skin", 0.15) if rear else "skin")
