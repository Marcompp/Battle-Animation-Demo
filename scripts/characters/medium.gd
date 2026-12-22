extends "res://scripts/characters/character.gd"
## A medium: a violet headscarf with a fringe of coins, dark curls, hoop earrings, a fringed
## shawl over a blouse, a long layered skirt, and a crystal ball floating over the front palm,
## lit from inside by whatever is in there.


func _init() -> void:
	arm_w = 2.0
	waist = 2.3
	chest = 2.8
	arm2_rest = 120


func poses() -> Dictionary:
	return {
		"idle": {"lean": -2, "crouch": 0, "stance": 3, "arm": 30, "sword": 0, "arm2": 120},
		"ready": {"lean": 2, "crouch": 1, "stance": 5, "arm": 10, "sword": 0, "arm2": 40},
		"cast": {"lean": -6, "crouch": 1, "stance": 6, "arm": -40, "sword": 0, "arm2": -60},
		"cast_up": {"lean": 8, "crouch": 2, "stance": 7, "arm": -6, "sword": 0, "arm2": 150, "ext": 1.0},
		"crit_ready": {"lean": -6, "crouch": 0, "stance": 4, "arm": -100, "sword": 0, "arm2": -80},
		"windup": {"lean": -10, "crouch": 1, "stance": 7, "arm": -130, "sword": 0, "arm2": 150},
		"slash": {"lean": 14, "crouch": 3, "stance": 10, "arm": 20, "sword": 0, "arm2": 160},
		"thrust": {"lean": 16, "crouch": 2, "stance": 11, "arm": 0, "sword": 0, "arm2": 160, "ext": 1.4},
		"run": {"lean": 14, "arm": 40, "sword": 0, "arm2": 130, "hair": 4},
		"run2": {"lean": 13, "arm": 46, "sword": 0, "arm2": 120, "hair": 5},
		"jump": {"arm": -60, "sword": 0, "arm2": -100},
		"dodge": {"lean": -18, "arm": 30, "sword": 0, "arm2": 150, "hair": 4},
		"hurt": {"lean": -16, "arm": 70, "sword": 0, "arm2": 150},
		"fallen": {"arm": 90, "sword": 0, "arm2": 160},
	}


func behind() -> void:
	var s := sin(f.t * 2.0) * 0.4
	# curls down the back, and the tail of the scarf
	poly([h(-1.0, -2.6), h(-3.6, -1.4), h(-4.4, 3.0), h(-5.0 - hf * 0.6, 6.6 + s), h(-2.6, 6.0), h(-1.4, 2.0)], "hair")
	ribbon([h(-3.2, -0.8), h(-5.0 - hf * 0.6, 1.6 + s), h(-6.2 - hf, 4.4 + s)], "scarf", 1.6, 0.8)
	# the shawl's point down the back
	poly([b(-chest, 8.4), b(-chest - 0.8 - hf * 0.3, 2.0), b(-0.4, 4.6)], "shawl")


func torso() -> void:
	skirt("tunic", 0.8)
	var x1 := maxf(bf.x, minf(ff.x, 13.0)) + 2.0
	var x0 := minf(bf.x, ff.x) - 2.0 - hf * 0.5
	poly([b(-waist - 0.4, 0.6), b(waist + 0.4, 0.6), Vector2(x1 - 0.6, -5.0), Vector2(x0 + 0.4, -5.4)], "tunic2")
	dln(Vector2(x0 + 0.4, -5.4), Vector2(x1 - 0.6, -5.0), "gold", 0.5)
	trunk("blouse")
	# the shawl over the shoulders, fringe along its edge
	poly([b(-chest - 0.4, 8.8), b(chest + 0.2, 8.8), b(chest, 6.0), b(0.6, 4.0), b(-chest, 5.0)], "shawl")
	if not mono:
		for i in 5:
			var q := b(lerpf(-chest + 0.4, 0.4, i / 4.0), lerpf(5.0, 4.0, i / 4.0))
			dln(q, q + Vector2(-hf * 0.1, 1.2), "fringe", 0.4)
	poly([b(-waist - 0.2, 1.0), b(waist + 0.2, 1.0), b(waist + 0.2, -0.2), b(-waist - 0.2, -0.2)], "belt")


func face() -> void:
	skull()
	eye()
	dln(h(1.0, -1.0), h(2.6, -1.0), "kohl", 0.5)
	dln(h(2.0, 1.8), h(2.8, 1.7), "lip", 0.8)
	poly([h(0.4, -2.4), h(2.8, -2.0), h(3.2, -0.6), h(1.8, -1.6), h(0.0, -1.4)], "hair")  # curls on the brow
	# the scarf, knotted at the back, coins along its edge
	poly([h(-3.6, 1.0), h(-3.6, -1.6), h(-2.0, -3.6), h(1.0, -3.8), h(3.0, -2.6), h(2.4, -2.0), h(-0.4, -2.2), h(-2.2, 0.6)], "scarf")
	for i in 4:
		ddot(h(-1.4 + i * 1.2, -2.0 - absf(i - 1.5) * 0.2), 0.45, "gold")
	# the hoop earring
	dln(h(-0.2, 0.6), h(-0.6, 2.4), "gold", 0.4)
	dln(h(-0.6, 2.4), h(0.4, 2.6), "gold", 0.4)


## The crystal ball, floating just above the front palm.
func weapon() -> void:
	var c := hand + Vector2(0.4, -3.0 + sin(f.t * 3.0) * 0.3)
	dot(c, 2.6, "crystal")
	ddot(c, 1.6, Color(f.pal["glow"], 0.6 + sin(f.t * 5.0) * 0.2))
	ddot(c + Vector2(-0.9, -0.9), 0.6, Color(1, 1, 1, 0.9))
	f._tip = f._tp(c)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	ln(from, from.lerp(to, 0.6), dk("blouse", 0.15) if rear else "blouse", arm_w + 0.4)
	ln(from.lerp(to, 0.55), to, dk("skin", 0.15) if rear else "skin", arm_w - 0.3)
	dln(from.lerp(to, 0.85), from.lerp(to, 0.9), "gold", 1.8)
	dot(to, 1.2, dk("skin", 0.15) if rear else "skin")
