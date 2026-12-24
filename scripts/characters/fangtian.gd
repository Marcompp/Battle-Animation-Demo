extends "res://scripts/characters/character.gd"
## A halberd warlord on a great red horse: gilded scale armour, a red war cloak, a gold crown
## with two long pheasant plumes arching back from it, and a ji: a spear point with a crescent
## blade beside it, a red tassel under the head, on a long shaft held in both hands.


func _init() -> void:
	mount = "horse"
	arm_w = 2.6
	chest = 3.6
	waist = 3.0


func poses() -> Dictionary:
	return {
		"idle": {"arm": 50, "sword": -64},
		"ready": {"arm": 30, "sword": -14},
		"crit_ready": {"arm": -40, "sword": -100},
	}


func _skeleton() -> void:
	super()
	both_hands(-9.0, -4.0)


func behind() -> void:
	# the war cloak, blown back over the horse's rump
	var s := sin(f.t * 2.6) * 0.7
	var w := hf * 0.9
	poly([b(0.6, 8.6), b(-3.6, 7.8), Vector2(hip.x - 6.0 - w * 0.6, hip.y + 2.0), Vector2(hip.x - 11.0 - w * 1.4, hip.y + 6.6 + s), Vector2(hip.x - 7.6 - w, hip.y + 8.0 - s), Vector2(hip.x - 3.6 - w * 0.5, hip.y + 6.0), hip + Vector2(-0.6, 1.0)], "cape")
	dln(b(-2.6, 6.4), Vector2(hip.x - 9.4 - w * 1.2, hip.y + 6.0 + s), dk("cape", 0.25), 0.8)
	# the plumes, two long bows of feather over the back
	for i in 2:
		var o := i * 1.4
		var q := [h(-0.6 - o, -3.6), h(-4.0 - o - hf * 0.3, -11.0 + o + s), h(-10.0 - o - hf * 0.8, -12.6 + o * 1.4 - s), h(-15.0 - o - hf * 1.2, -8.0 + o * 1.6 + s), h(-17.4 - o - hf * 1.5, -2.6 + o * 1.8)]
		ribbon(q, "plume", 1.4, 0.7)
		for k in 4:
			dln(q[k].lerp(q[k + 1], 0.45), q[k].lerp(q[k + 1], 0.6), "plume2", 1.2)


func torso() -> void:
	trunk("armor")
	for i in 4:
		var y := 1.6 + i * 1.7
		dln(b(-chest + 0.6, y), b(chest - 0.4, y - 0.2), "armor2", 0.6)
	dpoly([b(0.4, 7.8), b(2.4, 7.0), b(1.6, 4.4), b(0.2, 5.0)], "gold")
	ln(b(-waist, 0.6), b(waist, 0.6), "belt", 1.3)
	ddot(b(1.0, 0.6), 0.8, "gold")


func seat() -> void:
	var knee := hip + Vector2(4.5, 1.5)
	var ft := hip + Vector2(3.5, 7.5)
	ln(hip, knee, "pants", 2.6)
	ln(knee, ft, "pants", 2.3)
	# a tasset of scales over the thigh, and a high boot
	poly([b(-2.4, 0.8), b(2.8, 0.6), knee + Vector2(1.2, -0.4), knee + Vector2(-1.4, 1.6)], "armor")
	dln(hip + Vector2(0.4, 0.4), knee + Vector2(0.2, 0.6), "armor2", 0.6)
	ln(knee.lerp(ft, 0.35), ft, "boots", 2.6)
	shoe(knee, ft + Vector2(0, 1), false, "boots")


func face() -> void:
	skull()
	# a hard, square jaw and a scowl
	dln(h(1.0, -1.6), h(3.2, -1.0), dk("hair", 0.1), 0.8)
	eye()
	dln(h(2.2, 2.0), h(3.0, 1.8), dk("skin", 0.3), 0.6)
	# the hair, bound up under the crown
	poly([h(-3.2, 0.8), h(-3.0, -2.4), h(-0.6, -3.6), h(2.0, -3.0), h(0.8, -2.0), h(-1.4, -1.2), h(-2.0, 1.4)], "hair")
	poly([h(-2.4, -2.2), h(-1.6, -4.6), h(1.8, -4.6), h(2.6, -2.2)], "gold")
	dln(h(-1.8, -3.0), h(2.2, -3.0), "gem", 0.9)
	ln(h(0.2, -4.6), h(0.0, -5.6), "gold", 1.0)


func weapon() -> void:
	if p.get("noweapon", false):
		return  # thrown (_javelin): the hands are empty
	var n := Vector2(sw.y, -sw.x)
	var tip := hand + sw * 17.0
	var e := int(p.get("echo", 0))
	if e > 0 and not mono:
		for i in range(1, e + 1):
			var ec: Color = f.pal["blade"]
			ec.a = 0.4 / i
			for s in [-1, 1]:
				var d := sw.rotated(deg_to_rad(s * i * 16.0))
				ln(hand + d * 14.0, hand + d * 22.0, ec, 2.4)
	ln(hand - sw * 13.0, tip, "grip", 1.3)
	dot(hand - sw * 13.0, 0.9, "gold")
	ln(tip - sw * 1.6, tip, "gold", 1.6)
	ribbon([tip - sw * 1.0, tip - sw * 2.0 + Vector2(-hf * 0.4, 2.4), tip - sw * 3.4 + Vector2(-hf * 0.9, 4.0)], "tassel", 1.6, 0.8)
	poly([tip + n * 1.2, tip + sw * 7.0, tip - n * 1.2], "blade")
	dln(tip + sw * 0.4, tip + sw * 6.2, "blade_hi", 0.5)
	# the crescent, its hollow facing out from the shaft
	var cc := tip + sw * 0.6
	poly([cc - n * 0.6, cc - n * 3.2 + sw * 3.6, cc - n * 2.4 + sw * 1.4, cc - n * 3.0 - sw * 0.8, cc - n * 2.6 - sw * 3.2, cc - n * 0.6 - sw * 1.6], "blade")
	dln(cc - n * 3.0 + sw * 3.2, cc - n * 2.9 - sw * 2.8, "blade_hi", 0.5)
	f._tip = f._tp(tip + sw * 7.0)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var s := 0.18 if rear else 0.0
	ln(from, to, dk("tunic", s), arm_w)
	ln(from.lerp(to, 0.55), from.lerp(to, 0.9), dk("armor", s), arm_w + 0.3)
	dot(to, 1.6, dk("skin", 0.15 + s))
	if not rear:
		poly([from + Vector2(-2.4, -1.2), from + Vector2(0.6, -2.4), from + Vector2(2.8, -0.4), from + Vector2(1.6, 2.0), from + Vector2(-1.8, 1.6)], "gold")
		dln(from + Vector2(-1.6, 0.4), from + Vector2(2.0, 0.0), "armor2", 0.6)


func mount_body() -> void:
	super()
	# a red tassel hanging under the horse's jaw, and a gilded brow band
	var sw2 := sin(f.t * 5.0) * 0.4 + (0.9 if p.get("gallop", false) else 0.0)
	ln(Vector2(14.6, -27.4), Vector2(14.0 - sw2, -24.0), "tassel", 1.4)
	dln(Vector2(12.6, -32.6), Vector2(16.2, -31.6), "gold", 0.8)
