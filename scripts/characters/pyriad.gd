extends "res://scripts/characters/character.gd"
## A pyriad, a nymph of fire: hair that is a living flame, streaming up and back, a short
## ember-red dress with a ragged, smouldering hem, charcoal bangles, bare feet. "flare" (0 to
## 1) makes the flame of her hair blaze up to twice its size.


func _init() -> void:
	arm_w = 1.9
	leg_w = 2.3
	waist = 2.1
	chest = 2.7
	arm2_rest = 140


func poses() -> Dictionary:
	return {
		"idle": {"lean": 0, "crouch": 0, "stance": 4, "arm": 40, "sword": 0, "arm2": 150},
		"ready": {"lean": 4, "crouch": 1, "stance": 6, "arm": 10, "sword": 0, "arm2": 160},
		"cast": {"lean": -6, "crouch": 1, "stance": 6, "arm": -90, "sword": 0, "arm2": -100},
		"cast_up": {"lean": 10, "crouch": 2, "stance": 8, "arm": -4, "sword": 0, "arm2": 170, "ext": 0.8},
		"crit_ready": {"lean": -8, "crouch": 0, "stance": 4, "arm": -110, "sword": 0, "arm2": -70, "flare": 0.5},
		"windup": {"lean": -14, "crouch": 1, "stance": 7, "arm": -140, "sword": 0, "arm2": -50},
		"slash": {"lean": 18, "crouch": 3, "stance": 10, "arm": 20, "sword": 0, "arm2": 170},
		"thrust": {"lean": 16, "crouch": 2, "stance": 11, "arm": 0, "sword": 0, "arm2": 170, "ext": 1.0},
		"run": {"lean": 16, "arm": 30, "sword": 0, "arm2": 160, "hair": 4},
		"run2": {"lean": 15, "arm": 36, "sword": 0, "arm2": 150, "hair": 5},
		"jump": {"arm": -70, "sword": 0, "arm2": -110},
		"dodge": {"lean": -20, "arm": 40, "sword": 0, "arm2": 150, "hair": 4},
		"hurt": {"lean": -16, "arm": 70, "sword": 0, "arm2": 150},
		"fallen": {"arm": 90, "sword": 0, "arm2": 160},
	}


## The flame of her hair, tongues licking up and back.
func behind() -> void:
	var k := 1.0 + clampf(float(p.get("flare", 0.0)), 0.0, 1.0)
	for j in 4:

		var ph: float = f.t * (8.0 + j) + j * 1.7
		var base := h(-2.6 + j * 1.3, -2.0 + absf(j - 1.5) * 0.6)
		var tip := base + Vector2(-3.0 - j * 1.4 - hf * 1.4, -5.0 + j * 1.6) * k + Vector2(sin(ph) * 1.0, cos(ph * 1.3) * 0.8)
		var side := Vector2(1.6, 0.4)
		poly([base - side, base.lerp(tip, 0.5) + Vector2(sin(ph) * 0.6, 0) - side * 0.6, tip, base.lerp(tip, 0.5) + side * 0.4, base + side], "flame" if j % 2 == 0 else "flame2")
	dpoly([h(-2.0, -2.4), h(-4.0 - hf, -6.0) * 1.0 + Vector2(sin(f.t * 11.0), 0), h(-0.6, -2.8)], "flame3")


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var q: Variant = dk("skin", 0.2) if rear else "skin"
	ln(hip, k, q, leg_w + 0.2)
	ln(k, ft + Vector2(0, -1), q, leg_w)
	dln(k.lerp(ft, 0.85) + Vector2(-1.0, 0), k.lerp(ft, 0.85) + Vector2(1.0, 0), "char", 0.6)
	shoe(k, ft, rear, "skin")


func torso() -> void:
	trunk("tunic")
	# the short dress, its hem ragged and glowing
	var s := sin(f.t * 6.0) * 0.4
	poly([b(-waist - 0.2, 1.0), b(waist + 0.2, 1.0), b(waist + 1.6, -4.4), b(1.6, -3.4 + s), b(0.4, -5.0), b(-0.8, -3.6 - s), b(-waist - 1.4 - hf * 0.3, -4.6)], "tunic")
	dln(b(waist + 1.6, -4.4), b(1.6, -3.4 + s), "flame", 0.6)
	dln(b(0.4, -5.0), b(-0.8, -3.6 - s), "flame", 0.6)
	dln(b(-waist, 0.8), b(waist, 0.8), "char", 0.7)
	poly([b(-chest, 8.6), b(chest, 8.4), b(chest - 0.4, 7.0), b(-chest + 0.4, 7.0)], "skin")
	ddot(b(1.4, 5.0), 0.4, "flame2")


func face() -> void:
	skull()
	ddot(h(1.8, -0.3), 0.6, "eye")
	dln(h(1.0, -1.0), h(2.6, -1.1), dk("skin", 0.4), 0.5)
	dln(h(2.0, 1.8), h(2.8, 1.7), "lip", 0.7)
	poly([h(-3.4, 1.2), h(-3.4, -1.4), h(-1.6, -3.6), h(1.4, -3.6), h(3.2, -2.0), h(2.6, -1.4), h(0.4, -2.2), h(-1.2, -0.6), h(-1.6, 1.4)], "flame")
	dpoly([h(-1.4, -3.0), h(1.4, -3.2), h(2.4, -2.2), h(0.0, -2.4)], "flame2")


func weapon() -> void:
	var ad := (hand - sh).normalized()
	ddot(hand + ad * 1.6, 1.2 + sin(f.t * 12.0) * 0.3, Color(f.pal["flame"], 0.7))
	ddot(hand + ad * 1.6, 0.6, "flame3")
	f._tip = f._tp(hand + ad * 1.8)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	ln(from, to, dk("skin", 0.15) if rear else "skin", arm_w)
	dln(from.lerp(to, 0.78), from.lerp(to, 0.84), "char", 1.6)
	dot(to, 1.2, dk("skin", 0.15) if rear else "skin")
