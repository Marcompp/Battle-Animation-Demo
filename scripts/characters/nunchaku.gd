extends "res://scripts/characters/character.gd"
## A street-taught nunchaku fighter: bleached spikes, a red headband, a violet
## sleeveless gi, taped forearms. The front stick follows "sword"; the free one hangs,
## or trails the swing by "fold" degrees. "whirl" 0..1 spins it into a blurred disc.


func _init() -> void:
	arm_w = 2.6
	waist = 2.6
	chest = 3.4


func poses() -> Dictionary:
	return {
		"idle": {"lean": 4, "crouch": 2, "stance": 8, "arm": 14, "arm2": 40, "sword": -50, "fold": 140},
		"ready": {"lean": 8, "crouch": 4, "stance": 10, "arm": -20, "arm2": 60, "sword": -40, "whirl": 0.8},
		"crit_ready": {"lean": -4, "crouch": 5, "stance": 11, "arm": -62, "arm2": 160, "sword": -90, "whirl": 1.0},
		"windup": {"lean": -10, "crouch": 3, "stance": 9, "arm": -120, "arm2": 20, "sword": -150, "fold": 60},
		"slash": {"lean": 24, "crouch": 4, "stance": 12, "arm": 14, "arm2": 150, "sword": 10, "fold": 24},
		"thrust": {"arm": 0, "arm2": 170, "sword": 0, "fold": 0},
		"lowwind": {"lean": 10, "crouch": 5, "stance": 9, "arm": 110, "arm2": 10, "sword": 130, "fold": -60, "kick": 0.0},
		"slash_up": {"lean": -6, "crouch": 1, "stance": 9, "arm": -48, "arm2": 120, "sword": -56, "fold": -24, "kick": 0.0},
		"plunge": {"arm": -70, "sword": -100, "fold": 50},
		"flick": {"arm": -60, "arm2": 160, "sword": -80, "whirl": 1.0},
		"hurt": {"sword": 60, "fold": 40},
		"fallen": {"sword": 100, "fold": 30},
	}


func torso() -> void:
	trunk("tunic")
	poly([b(0.4, 8.6), b(2.8, 8.2), b(1.6, 3.6)], "skin")
	dln(b(0.2, 8.6), b(1.8, 3.4), "gold", 0.8)
	var fl := hf * 0.4
	poly([b(-2.8, 1.0), b(2.8, 1.0), hip + Vector2(3.4, 3.4), hip + Vector2(-3.4 - fl, 3.6)], "tunic")
	ln(b(-2.8, 1.0), b(2.8, 1.0), "belt", 1.6)
	ln(b(1.0, 0.8), b(1.6 - fl, -3.6), "belt", 1.0)
	# frayed edges where the sleeves were
	dln(b(-3.2, 7.4), b(-2.2, 8.8), dk("tunic", -0.35), 0.8)


func face() -> void:
	skull()
	var fl := hf * 0.6
	for v: Vector2 in [Vector2(-5.6, 0.6), Vector2(-5.8, -2.6), Vector2(-4.2, -5.6), Vector2(-1.2, -7.0), Vector2(2.2, -6.2)]:
		var n := v.normalized().orthogonal() * 1.6
		poly([h(v.x * 0.4 - n.x, v.y * 0.4 - n.y), h(v.x * 0.4 + n.x, v.y * 0.4 + n.y), h(v.x - fl, v.y)], "hair")
	poly([h(-3.4, 1.0), h(-3.4, -1.8), h(-1.4, -3.8), h(1.8, -3.6), h(3.0, -1.6), h(0.0, -1.4), h(-1.6, 1.0)], "hair")
	ln(h(-3.2, -0.8), h(3.1, -1.8), "band", 1.3)
	ribbon([h(-3.2, -0.8), h(-5.8 - fl, 0.6 + sin(f.t * 4.0) * 0.5), h(-8.0 - fl * 1.6, 0.4 + sin(f.t * 4.0 + 1.0))], "band", 1.0, 0.8)
	eye()


func weapon() -> void:
	if p.get("noweapon", false):
		return
	var tip := hand + sw * 5.2
	ln(hand - sw * 1.4, tip, "grip", 1.8)
	dln(hand + sw * 3.6, tip, "gold", 1.8)
	var wh := float(p.get("whirl", 0.0))
	if wh > 0.0:
		# the free stick going round the end of the held one
		var a: float = f.t * 26.0
		if not mono:
			f.draw_circle(f._tp(tip), 7.4, Color(0.9, 0.85, 0.75, 0.13 * wh * col.a))
			f.draw_arc(f._tp(tip), 7.2, a - 2.0, a, 10, Color(1, 0.95, 0.8, 0.5 * wh * col.a), 1.0)
		_free(tip, Vector2.from_angle(a))
	elif p.has("fold"):
		_free(tip, sw.rotated(deg_to_rad(float(p["fold"]))))
	else:
		_free(tip, Vector2(0, 1).rotated(sin(f.t * 4.0) * 0.25))


func _free(from: Vector2, d: Vector2) -> void:
	ln(from, from + d * 1.9, "blade", 0.7)
	ln(from + d * 1.9, from + d * 8.2, "grip", 1.8)
	dln(from + d * 1.9, from + d * 3.2, "gold", 1.8)
	f._tip = f._tp(from + d * 8.2)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var q: Variant = dk("skin", 0.15) if rear else "skin"
	ln(from, to, q, arm_w)
	ln(from.lerp(to, 0.55), to, "wrap", 2.4)
	dot(to, 1.5, q)
