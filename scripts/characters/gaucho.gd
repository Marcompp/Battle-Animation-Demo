extends "res://scripts/characters/gunner.gd"
## A gaucho of the pampas: a flat black hat with a chin cord, a drooping moustache, a red and
## brown striped poncho, a white shirt, baggy grey bombachas tucked into soft boots, a silver
## belt, and a braided rawhide whip. "facon" puts his long knife in the hand in its place,
## with the poncho wrapped round the rear arm as a shield; "bolas" whirls the bolas overhead.


func _init() -> void:
	arm_w = 2.4
	leg_w = 2.7
	waist = 2.8
	chest = 3.3
	arm2_rest = 120


func poses() -> Dictionary:
	return {
		"idle": {"lean": 2, "crouch": 0, "stance": 5, "arm": 70, "sword": 70, "arm2": 120},
		"ready": {"lean": 4, "crouch": 2, "stance": 8, "arm": 40, "sword": 40, "arm2": 130},
		"crit_ready": {"lean": -4, "crouch": 0, "stance": 5, "arm": -70, "sword": -80, "arm2": 120},
		"run": {"lean": 20, "arm": 70, "sword": 70, "arm2": 140, "hair": 4},
		"run2": {"lean": 19, "arm": 76, "sword": 76, "arm2": 130, "hair": 5},
		"dodge": {"lean": -18, "arm": 50, "sword": 60, "arm2": 150},
		"hurt": {"lean": -18, "arm": 70, "sword": 90, "arm2": 150},
		"fallen": {"arm": 90, "sword": 150, "arm2": 160},
	}


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var q: Variant = dk("pants", 0.2) if rear else "pants"
	var m := hip.lerp(k, 0.5)
	poly([hip + Vector2(-1.8, 0), hip + Vector2(1.8, 0), m + Vector2(2.6, 0), k + Vector2(2.2, 0.0), k + Vector2(-2.2, 0.0), m + Vector2(-2.4, 0)], q)
	ln(k, ft + Vector2(0, -1.0), dk("boots", 0.2) if rear else "boots", leg_w)
	foot(k, ft, rear)


func torso() -> void:
	trunk("shirt")
	poly([b(-waist, 1.4), b(waist, 1.4), b(waist, -0.2), b(-waist, -0.2)], "belt")
	for i in 3:
		ddot(b(-1.6 + i * 1.6, 0.6), 0.5, "silver")
	if p.get("facon", false):
		return
	# the poncho, from the neck to below the waist
	var s := sin(f.t * 2.0) * 0.4
	poly([b(-chest - 0.4, 8.2), b(chest + 0.6, 8.0), b(chest + 2.4, 1.6), b(0.6, -1.4 + s), b(-chest - 2.0 - hf * 0.5, 1.2)], "poncho")
	for i in 3:
		var y := 5.6 - i * 2.0
		dln(b(-chest - 0.8 - i * 0.4, y), b(chest + 1.0 + i * 0.4, y - 0.2), "poncho2", 0.7)
	dln(b(chest + 2.2, 1.4), b(0.6, -1.2 + s), "poncho2", 0.6)


func face() -> void:
	skull()
	poly([h(-3.2, 1.6), h(-3.4, -1.2), h(-0.8, -1.4), h(-1.6, 1.8)], "hair")
	eye()
	dln(h(1.0, -1.4), h(2.6, -1.4), "hair", 0.8)
	poly([h(1.2, 1.2), h(3.6, 1.0), h(3.8, 2.8), h(3.2, 2.0), h(1.4, 2.0)], "hair")  # the moustache
	dln(h(-1.4, 0.4), h(1.6, 4.0), "band", 0.4)  # the chin cord
	brim_hat("hat", "band", 4.8, 2.0, 0.0)


func weapon() -> void:
	if p.get("facon", false):
		ln(hand - sw * 2.2, hand + sw * 0.6, "grip", 1.4)
		ln(hand + sw * 0.6 - Vector2(sw.y, -sw.x) * 1.0, hand + sw * 0.6 + Vector2(sw.y, -sw.x) * 1.0, "silver", 0.8)
		f._tip = f._tp(blade(hand + sw * 0.8, sw, 10.0, 1.1))
		return
	if p.has("bolas"):
		var a := float(p["bolas"])
		var top := hand + Vector2(0, -1.0)
		for i in 3:
			var q := top + Vector2.from_angle(a + i * TAU / 3.0) * Vector2(6.0, 2.4) + Vector2(0, -1.0)
			ln(top, q, "rope", 0.5)
			dot(q, 1.1, "stone")
		f._tip = f._tp(top)
		return
	f._whip(hand, sw, p, col, mono, int(p.get("echo", 0)))


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	ln(from, to, dk("shirt", 0.15) if rear else "shirt", arm_w)
	if rear and p.get("facon", false):
		# the poncho wound round the forearm
		var v := (to - from).normalized()
		var n := Vector2(v.y, -v.x)
		var m := from.lerp(to, 0.4)
		poly([m + n * 2.4, to + n * 2.6, to + v * 1.0 - n * 2.4 + Vector2(0, 3.0), m - n * 2.2 + Vector2(0, 2.0)], "poncho")
		dln(m + n * 1.6, to - n * 1.0 + Vector2(0, 2.0), "poncho2", 0.7)
	dot(to, 1.6, dk("skin", 0.15) if rear else "skin")
