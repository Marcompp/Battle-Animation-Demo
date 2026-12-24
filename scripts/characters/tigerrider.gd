extends "res://scripts/characters/character.gd"
## A tiger rider: a Korean warrior woman astride a great tiger. Black hair in a low bun with a
## gold pin and long red ribbon tails, a dark blue coat studded with brass over a red skirt,
## and a woldo, a long glaive with a crescent blade and a red tassel. The tiger snarls and
## lunges along with her blows.


func _init() -> void:
	mount = "tiger"
	saddle = Vector2(-3, -27)
	arm2_rest = 60


func poses() -> Dictionary:
	return {
		"idle": {"arm": 50, "sword": -72},
		"ready": {"arm": 30, "sword": -28, "maw": 0.1},
		"windup": {"maw": 0.45},
		"slash": {"maw": 0.8, "lunge": 3},
		"slash_up": {"maw": 0.6, "lunge": 2},
		"thrust_wind": {"maw": 0.3, "lunge": -2},
		"thrust": {"maw": 0.7, "lunge": 4},
		"charge": {"maw": 0.6},
		"crit_ready": {"arm": -60, "sword": -100, "maw": 1.0, "howl": 0.5},
		"hurt": {"maw": 0.4, "lunge": -3},
		"dodge": {"lunge": -6},
		"fallen": {"down": 1.0},
	}


func behind() -> void:
	# the ribbon tails from the bun, streaming back
	var s := sin(f.t * 3.4) * 0.7
	ribbon([h(-2.6, 0.6), h(-5.0 - hf * 0.5, 3.0 + s), h(-7.4 - hf, 5.4 - s), h(-9.6 - hf * 1.4, 6.6 + s)], "band", 1.3, 0.8)
	ribbon([h(-2.4, 1.0), h(-4.4 - hf * 0.4, 4.4 - s), h(-6.4 - hf * 0.8, 7.6 + s), h(-8.0 - hf * 1.2, 9.4 - s)], dk("band", 0.2), 1.1, 0.7)


func seat() -> void:
	var knee := hip + Vector2(4.5, 1.5)
	var ft := hip + Vector2(3.5, 7.5)
	# the red skirt falls over the thigh
	poly([b(-waist, 0.6), b(waist, 0.6), knee + Vector2(2.0, 1.2), knee + Vector2(-0.6, 3.2), hip + Vector2(-3.8 - hf * 0.3, 4.6)], "skirt")
	ln(knee + Vector2(0, 1.6), ft, "pants", leg_w - 0.4)
	shoe(knee, ft + Vector2(0, 1), false, "boots")


func torso() -> void:
	trunk("tunic")
	# the coat's crossed front and a row of brass studs either side of it
	dln(b(-1.6, 8.4), b(2.2, 2.0), dk("tunic", 0.35), 0.8)
	for i in 3:
		ddot(b(-1.6, 2.0 + i * 2.2), 0.35, "gold")
		ddot(b(1.8, 1.6 + i * 2.2), 0.35, "gold")
	ln(b(-waist, 0.4), b(waist, 0.4), "belt", 1.4)
	dln(b(1.0, 0.0), b(1.6, -2.4), "belt", 0.7)


func face() -> void:
	skull()
	# hair: swept back from a centre part into a low bun at the nape, a gold pin through it
	poly([h(-3.3, 0.4), h(-3.1, -2.2), h(-1.0, -3.4), h(1.6, -3.2), h(3.2, -1.6), h(1.2, -2.0), h(-0.8, -1.0), h(-1.6, 1.4)], "hair")
	dot(h(-3.4, 1.0), 1.9, "hair")
	ln(h(-5.4, 0.2), h(-1.6, 1.8), "gold", 0.6)
	eye()
	dln(h(1.2, -1.3), h(2.4, -1.4), "hair", 0.5)
	ddot(h(2.6, 1.8), 0.35, dk("skin", 0.25))


func weapon() -> void:
	if p.get("noweapon", false):
		return  # thrown (_javelin): the hands are empty
	var n := Vector2(sw.y, -sw.x)
	var e := int(p.get("echo", 0))
	var top := hand + sw * 12.0
	if e > 0 and not mono:
		for i in range(1, e + 1):
			var ec: Color = f.pal["blade_hi"]
			ec.a = 0.35 / i
			for s in [-1, 1]:
				var d2 := sw.rotated(deg_to_rad(s * i * 16.0))
				ln(hand + d2 * 12.0, hand + d2 * 20.0, ec, 2.0)
	ln(hand - sw * 11.0, top, "grip", 1.2)
	ln(hand - sw * 11.0, hand - sw * 12.4, "gold", 1.3)
	# the crescent blade, its back notched, and the dragon-head collar
	ln(top - sw * 0.6, top + sw * 0.8, "gold", 1.8)
	var tip := blade(top + sw * 0.6, sw, 8.6, 2.8, 2.6)
	dpoly([top + sw * 3.0 + n * 1.4, top + sw * 4.2 + n * 2.6, top + sw * 4.6 + n * 1.2], "blade")
	# the tassel under the collar
	var s := sin(f.t * 4.0) * 0.5
	ribbon([top - sw * 0.8, top - sw * 2.4 - n * 0.4 + Vector2(-hf * 0.3, 1.0 + s), top - sw * 3.6 - n * 0.6 + Vector2(-hf * 0.5, 2.6)], "band", 1.4, 0.8)
	f._tip = f._tp(tip)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	ln(from, to, dk("tunic", 0.2) if rear else "tunic", arm_w)
	ln(from.lerp(to, 0.8), to, dk("cuff", 0.2) if rear else "cuff", arm_w + 0.2)
	dot(to, 1.5, dk("skin", 0.15) if rear else "skin")
