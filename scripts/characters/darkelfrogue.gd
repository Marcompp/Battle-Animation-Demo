extends "res://scripts/characters/character.gd"
## A dark elf rogue: mauve skin, white hair in a long high tail, the lower half of the face
## behind a crimson mask, a short cloak cut like a web, and two hooked knives like a
## spider's fangs, wet at the tips ("sword2" aims the rear one).


func _init() -> void:
	arm_w = 2.2
	leg_w = 2.4
	waist = 2.3
	chest = 3.0
	arm2_rest = 150


func poses() -> Dictionary:
	return {
		"idle": {"lean": 4, "crouch": 2, "stance": 5, "arm": 44, "arm2": 110, "sword": -30, "sword2": 10},
		"ready": {"lean": 16, "crouch": 5, "stance": 9, "arm": 14, "arm2": 40, "sword": -50, "sword2": -10, "nod": -6},
		"run": {"lean": 44, "crouch": 6, "arm": 150, "arm2": 172, "sword": 175, "sword2": 190, "nod": -26},
		"run2": {"lean": 42, "crouch": 4, "arm": 146, "arm2": 176, "sword": 178, "sword2": 194, "nod": -26},
		"windup": {"lean": -6, "arm": -122, "arm2": -150, "sword": -120, "sword2": -140},
		"slash": {"lean": 34, "arm": 26, "arm2": 60, "sword": 16, "sword2": 40, "nod": -14},
		"lowwind": {"arm": 116, "arm2": 140, "sword": 120, "sword2": 140},
		"slash_up": {"lean": -4, "arm": -44, "arm2": -14, "sword": -70, "sword2": -40},
		"thrust": {"lean": 30, "arm": 2, "arm2": 16, "sword": 4, "sword2": 14, "nod": -14},
		"crit_ready": {"lean": 2, "crouch": 4, "stance": 9, "arm": -20, "arm2": -160, "sword": -80, "sword2": -100},
		"jump": {"lean": 6, "arm": -70, "arm2": -120, "sword": -60, "sword2": -100, "kick": 0.4, "kang": 60.0},
		"hurt": {"sword2": 110},
		"fallen": {"sword": 0, "sword2": 170},
	}


func behind() -> void:
	fang(back, Vector2.from_angle(deg_to_rad(float(p.get("sword2", 160.0)))))
	# the tail of hair, from high on the crown
	var s := sin(f.t * 3.0) * 0.6
	ribbon([h(-2.2, -3.4), h(-5.2 - hf * 0.4, -4.4 + s), h(-7.4 - hf * 1.0, -0.6 - s), h(-8.0 - hf * 1.4, 5.0 + s), h(-7.2 - hf * 1.7, 10.0 - s)], "hair", 3.0, 1.3)
	dln(h(-5.6 - hf * 0.5, -3.4 + s), h(-7.6 - hf * 1.2, 3.0), "hair2", 0.8)
	# the cloak, scalloped along the hem
	var w := hf * 0.8
	poly([b(-1.0, 8.6), b(-3.4, 7.6), b(-6.0, 1.0) + Vector2(-w, s), b(-7.0, -4.4) + Vector2(-w * 1.6, 0), b(-5.0, -2.6) + Vector2(-w * 1.2, s), b(-3.6, -5.0) + Vector2(-w, 0), b(-2.0, -2.2), b(-0.6, -4.0)], "cloak")
	dln(b(-2.4, 7.0), b(-6.2, -3.4) + Vector2(-w * 1.5, 0), "web", 0.6)
	dln(b(-3.6, 4.4), b(-1.4, 3.8), "web", 0.6)
	dln(b(-4.8, 1.0) + Vector2(-w * 0.7, 0), b(-1.6, 0.2), "web", 0.6)


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	super(k, ft, rear)
	ln(k, ft + Vector2(0, -1.2), dk("boots", 0.2 if rear else 0.0), leg_w + 0.2)
	if not rear:
		dln(k.lerp(ft, 0.3) - Vector2(1.2, 0), k.lerp(ft, 0.3) + Vector2(1.2, 0), "band", 0.7)


func torso() -> void:
	trunk("tunic")
	dpoly([b(0.4, 8.0), b(2.9, 7.2), b(2.2, 1.8), b(1.0, 1.8)], "tunic2")
	dln(b(-2.6, 6.8), b(2.0, 1.8), "band", 1.0)
	ln(b(-2.4, 0.9), b(2.4, 0.9), "belt", 1.4)
	ddot(b(1.0, 0.9), 0.9, "gold")
	poly([b(-1.4, 0.4), b(2.0, 0.4), hip + Vector2(2.6, 4.6), hip + Vector2(0.8, 5.6), hip + Vector2(-1.4 - hf * 0.3, 4.4)], "band")
	ln(b(-2.6, 8.0), b(2.0, 8.4), "cloak", 2.0)


func face() -> void:
	skull()
	poly([h(-3.4, 1.4), h(-3.7, -1.6), h(-1.8, -4.0), h(1.4, -3.9), h(3.3, -2.0), h(1.6, -1.9), h(-0.6, -1.0), h(-1.2, 1.4)], "hair")
	dot(h(-2.0, -3.4), 1.3, "band")
	dln(h(1.0, -0.8), h(2.8, -0.5), "eye", 1.2)
	poly([h(-0.8, 1.0), h(3.4, 0.6), h(3.0, 2.8), h(1.2, 3.4), h(-0.8, 2.6)], "band")
	ear("skin", 6.0, 3.0)
	ddot(h(-2.6, -0.4), 0.6, "gold")


## A knife hooked like a fang, held at u, pointing along d; the drop on it is venom.
func fang(u: Vector2, d: Vector2) -> Vector2:
	var n := Vector2(d.y, -d.x)
	ln(u - d * 2.0, u + d * 1.0, "grip", 1.4)
	ln(u + d * 1.2 - n * 1.6, u + d * 1.2 + n * 1.2, "gold", 0.9)
	var tip := u + d * 9.4 - n * 3.6
	poly([u + d * 1.4 + n * 1.2, u + d * 5.4 + n * 1.8, u + d * 8.6 - n * 0.2, tip, u + d * 6.6 - n * 2.0, u + d * 4.0 - n * 1.3, u + d * 1.4 - n * 1.2], "blade")
	dln(u + d * 4.0 - n * 0.9, u + d * 6.6 - n * 1.5, "blade_hi", 0.6)
	dln(u + d * 6.6 - n * 1.5, tip, "blade_hi", 0.6)
	ddot(tip, 0.8, "glow")
	return tip


func weapon() -> void:
	f._tip = f._tp(fang(hand, sw))


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var s := 0.18 if rear else 0.0
	ln(from, to, dk("skin", s), arm_w)
	ln(from.lerp(to, 0.45), from.lerp(to, 0.9), dk("tunic", s), arm_w + 0.3)
	dot(to, 1.5, dk("tunic2", s))
