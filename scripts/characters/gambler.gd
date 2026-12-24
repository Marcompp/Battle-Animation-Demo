extends "res://scripts/characters/character.gd"
## A gambler: slicked black hair in a tail, a dealer's green visor, a violet tailcoat over a
## gold waistcoat and a ruffled shirt. He fights with a fan of razor-edged cards. "one" leaves
## a single card in his hand, "noweapon" none, and "chip" has him toss a gold chip in the other.


func _init() -> void:
	arm_w = 2.4
	waist = 2.4
	chest = 3.0
	arm2_rest = 150


func poses() -> Dictionary:
	return {
		"idle": {"lean": -3, "crouch": 0, "stance": 4, "arm": 148, "sword": 165, "arm2": 38, "chip": true},
		"ready": {"lean": 8, "crouch": 3, "stance": 9, "arm": 24, "sword": -30, "arm2": 160},
		"run": {"lean": 26, "arm": 130, "sword": 170, "arm2": 30},
		"run2": {"lean": 24, "arm": 120, "sword": 175, "arm2": 60},
		"windup": {"lean": -10, "arm": -140, "sword": -120, "arm2": 20},
		"slash": {"lean": 24, "arm": 24, "sword": 24, "arm2": -165},
		"lowwind": {"arm": 120, "sword": 130, "arm2": 20},
		"slash_up": {"arm": -46, "sword": -50, "arm2": 145},
		"thrust": {"lean": 24, "stance": 15, "arm": 2, "ext": 1.0, "sword": -2, "arm2": 170},
		"crit_ready": {"lean": -6, "crouch": 0, "stance": 4, "arm": -38, "sword": -70, "arm2": 120},
		"jump": {"arm": -50, "sword": -60, "arm2": 170},
		"dodge": {"arm": 40, "sword": -10, "arm2": 160},
		"hurt": {"arm": 60, "sword": 30, "arm2": 130},
		"fallen": {"arm": 80, "sword": 20, "arm2": 160},
	}


func behind() -> void:
	# the tail of hair, and two long tails to the coat
	var s := sin(f.t * 2.4) * 0.5
	ribbon([h(-2.6, -0.4), h(-4.6 - hf * 0.4, 1.6), h(-5.0 - hf * 0.9 + s, 5.2 - hf * 0.3)], "hair", 1.9, 1.0)
	poly([b(-2.9, 2.0), b(1.0, 1.0), hip + Vector2(0.4 - hf * 0.3, 7.4), hip + Vector2(-2.0 - hf * 0.5, 5.6), hip + Vector2(-5.2 - hf * 0.9 + s, 8.8 - hf * 0.3)], "arm2")
	dln(hip + Vector2(0.2 - hf * 0.3, 7.0), hip + Vector2(-2.0 - hf * 0.5, 5.4), "gold", 0.7)
	dln(hip + Vector2(-2.0 - hf * 0.5, 5.4), hip + Vector2(-4.9 - hf * 0.9 + s, 8.5 - hf * 0.3), "gold", 0.7)


func torso() -> void:
	trunk("tunic")
	poly([b(0.0, 8.6), b(2.6, 8.2), b(2.8, 4.4), b(2.3, -0.2), b(0.4, -0.2)], "vest")
	poly([b(0.6, 8.8), b(2.7, 8.4), b(2.0, 4.8)], "shirt")
	ddot(b(2.0, 7.4), 1.1, "shirt")
	ddot(b(2.3, 6.0), 0.9, "shirt")
	dln(b(1.3, 6.9), b(2.2, 6.7), dk("shirt", 0.2), 0.5)
	dln(b(1.5, 3.6), b(1.4, 0.4), dk("vest", 0.3), 0.6)
	dln(b(0.0, 8.6), b(0.3, 0.0), "gold", 0.8)
	dln(b(-2.4, 6.0), b(-2.0, 1.0), "tunic2", 0.8)


func face() -> void:
	skull()
	poly([h(-3.2, 1.2), h(-3.4, -1.4), h(-2.0, -3.4), h(0.6, -3.7), h(2.6, -2.4), h(0.0, -1.6), h(-1.4, 1.4)], "hair")
	dln(h(-1.8, -2.7), h(0.8, -3.0), dk("hair", -0.3), 0.6)
	eye()
	dln(h(1.0, 1.4), h(2.8, 1.2), "hair", 0.7)  # a pencil moustache
	# the visor: a band round the head and a green peak
	ln(h(-3.0, -1.4), h(2.8, -1.8), dk("visor", 0.45), 1.1)
	poly([h(1.0, -2.5), h(2.9, -2.4), h(5.8, -0.9), h(2.8, -1.2)], "visor")
	dln(h(3.0, -2.1), h(5.2, -1.1), dk("visor", -0.45), 0.6)


## One card, its foot at u, pointing along v.
func card(u: Vector2, v: Vector2, pip: String) -> void:
	var n := Vector2(v.y, -v.x) * 1.9
	poly([u - n, u + n, u + n + v * 6.0, u - n + v * 6.0], "blade")
	dln(u + n, u + n + v * 6.0, dk("blade", 0.55), 0.6)
	ddot(u + v * 3.9, 0.9, pip)


func weapon() -> void:
	if p.get("noweapon", false):
		return
	var u := hand + sw * 0.6
	if p.get("one", false):
		card(u, sw, "grip")
	else:
		for i in 4:
			card(u, sw.rotated(deg_to_rad(-39.0 + i * 26.0)), "band" if i % 2 == 0 else "grip")
	f._tip = f._tp(u + sw * 6.0)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	ln(from, to, "arm2" if rear else "arm", arm_w)
	dln(from.lerp(to, 0.42), from.lerp(to, 0.56), "band", 2.5)  # an arm garter
	ln(from.lerp(to, 0.76), from.lerp(to, 0.9), "shirt", 2.7)
	dot(to, 1.5, dk("skin", 0.15) if rear else "skin")


func front() -> void:
	if not p.get("chip", false):
		return
	# up off the thumb, over and over, and back down; then a rest
	var k := minf(1.0, fmod(f.t, 1.5) / 0.75)
	var at := back + Vector2(1.4, -2.0 - sin(k * PI) * 4.5)
	var w := maxf(0.35, absf(cos(k * TAU * 2.0))) * 1.5
	poly([at + Vector2(-1.5, 0), at + Vector2(0, -w), at + Vector2(1.5, 0), at + Vector2(0, w)], "gold")
