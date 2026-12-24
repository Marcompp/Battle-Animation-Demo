extends "res://scripts/characters/character.gd"
## An onna-bugeisha, a woman of a samurai house armed to defend it: a white headband with
## its tails flying, long black hair tied low and down her back, a white kimono with its
## sleeves bound back by a red cord crossed over the chest, a wide dark hakama, and a
## naginata on a black lacquered shaft. Pose key "echo" (1 to 3) leaves blurred copies
## of the blade behind it, for a whirl.


func _init() -> void:
	arm_w = 2.2
	leg_w = 2.4
	waist = 2.4
	chest = 2.9


func poses() -> Dictionary:
	return {
		"idle": {"lean": 2, "crouch": 2, "stance": 7, "arm": 46, "sword": -42},
		"ready": {"lean": 10, "crouch": 4, "stance": 10, "arm": 52, "sword": -12},
		"crit_ready": {"lean": -2, "crouch": 3, "stance": 9, "arm": -30, "sword": -62},
		"run": {"lean": 26, "arm": 100, "sword": 176},
		"run2": {"lean": 24, "arm": 96, "sword": 172},
		"windup": {"arm": -110, "sword": -150},
		"slash": {"arm": 34, "sword": 30},
		"lowwind": {"arm": 120, "sword": 164},
		"slash_up": {"arm": -40, "sword": -60},
		"thrust_wind": {"arm": 130, "sword": -4},
		"thrust": {"arm": 12, "sword": -2},
		"jump": {"arm": -80, "sword": -120},
		"hurt": {"arm": 70, "sword": -30},
		"fallen": {"arm": 70, "sword": -6},
	}


func _skeleton() -> void:
	super()
	both_hands(-9.0, 7.0)


func behind() -> void:
	# the long tail of hair down her back, and the headband's tails
	var s := sin(f.t * 2.2) * 0.5
	ribbon([h(-2.8, 1.6), h(-4.0 - hf * 0.3, 5.0), b(-4.2 - hf * 0.7, 4.0 + s), b(-5.0 - hf * 1.2, 0.0 - s)], "hair", 2.4, 1.2)
	ddot(h(-3.2, 2.8), 0.9, "band")
	for i in 2:
		var o := i * 1.2
		ribbon([h(-3.0, -1.6 + o * 0.5), h(-5.4 - hf * 0.6, -1.2 + o + s), h(-7.8 - hf * 1.2, -0.2 + o * 1.4 - s)], "band", 0.9, 0.6)


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	# the hakama: each leg a wide pleated fall from the hip to the ankle
	var q: Variant = dk("pants", 0.2) if rear else "pants"
	var lo := ft + Vector2(0, -0.8)
	var d := (lo - hip).normalized()
	var n := Vector2(-d.y, d.x)
	poly([hip + n * 1.6, k + n * 2.0, lo + n * 2.8, lo - n * 2.8, k - n * 2.0, hip - n * 1.6], q)
	dln(k, lo + n * 0.6, dk("pants", 0.35), 0.5)
	foot(k, ft, rear)


func foot(k: Vector2, ft: Vector2, rear: bool) -> void:
	shoe(k, ft, rear, "boots")


func torso() -> void:
	trunk("tunic")
	poly([b(-waist - 0.4, 3.2), b(waist + 0.4, 3.2), b(waist + 0.6, -0.4), b(-waist - 0.6, -0.4)], "pants")
	# the collar crossed left over right
	dln(b(-0.8, 8.6), b(1.6, 4.6), dk("tunic", 0.25), 0.6)
	dln(b(2.2, 8.4), b(1.4, 6.2), dk("tunic", 0.25), 0.5)
	# the red cord that binds the sleeves back, crossed on the chest
	dln(b(-chest + 0.4, 8.2), b(chest - 0.6, 3.6), "tasuki", 0.7)
	dln(b(chest - 0.6, 8.2), b(-chest + 0.6, 3.6), "tasuki", 0.7)
	ln(b(-waist - 0.3, 3.0), b(waist + 0.4, 3.0), "belt", 1.0)


func face() -> void:
	skull()
	dln(h(1.6, -0.8), h(1.6, 0.5), "eye", 0.9)
	dln(h(1.2, -1.3), h(2.4, -1.4), "eye", 0.5)
	dln(h(2.2, 1.9), h(2.8, 1.8), "lip", 0.7)
	# hair parted and swept back, a lock by the cheek
	poly([h(-3.4, 2.4), h(-3.8, -1.0), h(-2.0, -3.8), h(1.2, -3.9), h(3.3, -2.0), h(2.8, -1.2), h(1.0, -2.0), h(-0.6, -1.4), h(-0.8, 1.0), h(-1.2, 2.6)], "hair")
	dln(h(0.4, -1.6), h(0.0, 1.8), "hair", 0.6)
	# the headband
	ln(h(-3.6, -1.4), h(3.4, -2.4), "band", 1.1)


func weapon() -> void:
	if p.get("noweapon", false):
		return
	var u := hand + sw * 10.0
	var e := int(p.get("echo", 0))
	if e > 0 and not mono:
		for i in range(1, e + 1):
			var ec: Color = f.pal["blade"]
			ec.a = 0.4 / i
			for s in [-1, 1]:
				var d := sw.rotated(deg_to_rad(s * i * 18.0))
				ln(hand + d * 11.0, hand + d * 19.0, ec, 2.2)
	ln(hand - sw * 12.0, u, "grip", 1.3)
	ln(hand - sw * 12.6, hand - sw * 11.4, "gold", 1.6)
	ln(u - sw * 1.2, u + sw * 0.3, "gold", 2.4)
	f._tip = f._tp(blade(u + sw * 0.3, sw, 10.0, 2.1, 3.0))


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	# the sleeve bound back to the elbow, the forearm bare
	var el := from.lerp(to, 0.5)
	ln(from, el, dk("tunic", 0.15) if rear else "tunic", arm_w + 0.4)
	ln(el, to, dk("skin", 0.15) if rear else "skin", arm_w - 0.4)
	dot(to, 1.4, dk("skin", 0.15) if rear else "skin")
