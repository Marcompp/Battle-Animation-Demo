extends "res://scripts/characters/character.gd"
## A unicorn maiden: a white gown spread over the unicorn's flank, long pale gold hair, a
## silver circlet with a moonstone, and a slender crystal wand. The unicorn is white with a
## long silver mane and a spiral horn of pale gold. Pose key "shine" (0 to 1) lights the horn.


const HORN := Vector2(20.6, -41.6)  ## the horn's tip, in figure space (crits.gd aims from it)


func _init() -> void:
	mount = "horse"
	arm_w = 2.0
	chest = 2.8
	waist = 2.3
	arm2_rest = 100


func poses() -> Dictionary:
	return {
		"idle": {"arm": 60, "sword": -40},
		"ready": {"arm": 40, "sword": -30},
		"cast": {"arm": -4, "sword": -10, "arm2": 150},
		"cast_up": {"arm": -60, "sword": -80, "arm2": 160},
		"crit_ready": {"arm": -50, "sword": -80, "arm2": 150},
	}


func behind() -> void:
	var s := sin(f.t * 2.2) * 0.6
	ribbon([h(-2.0, -1.6), h(-4.6 - hf * 0.5, 2.6 + s), h(-5.6 - hf * 1.0, 8.4 - s), h(-6.4 - hf * 1.4, 13.6 + s), h(-7.6 - hf * 1.8, 17.6)], "hair", 3.6, 1.6)


func mount_body() -> void:
	super()
	var s := sin(f.t * 3.0) * 0.5
	# a long silver mane down the neck, and a forelock
	for i in 3:
		var q := Vector2(12.0, -33.0).lerp(Vector2(6.6, -24.4), i / 2.6)
		ribbon([q, q + Vector2(-2.4 - hf * 0.4, 2.6 + s), q + Vector2(-4.0 - hf * 0.8, 5.6 - s)], "mane", 1.6, 0.7)
	ribbon([Vector2(13.4, -33.6), Vector2(15.2 - hf * 0.2, -31.6 + s), Vector2(15.4 - hf * 0.4, -29.6)], "mane", 1.2, 0.6)
	# the horn
	var sh2 := float(p.get("shine", 0.0))
	var base := Vector2(15.0, -34.0)
	var tip := HORN
	if sh2 > 0.0 and not mono:
		dot(tip.lerp(base, 0.3), 3.0 + sh2 * 4.0, Color(1.0, 0.95, 0.75, 0.25 * sh2))
	poly([base + Vector2(-1.0, 0.4), base + Vector2(1.2, -0.2), tip], "horn")
	for i in 4:
		var k := 0.15 + i * 0.2
		dln(base.lerp(tip, k) + Vector2(-0.7, 0.1), base.lerp(tip, k + 0.08) + Vector2(0.7, -0.2), "horn2", 0.5)
	if sh2 > 0.0 and not mono:
		dot(tip, 0.8 + sh2 * 1.0, Color(1, 1, 1))
	# a few feathers of hair over the hooves
	if not mono:
		for x: float in [-9.0, 7.0]:
			dot(Vector2(x + 0.6, -0.8), 0.9, "mane")


func torso() -> void:
	trunk("gown")
	dln(b(-chest + 0.6, 7.6), b(chest - 0.6, 7.6), "gold", 0.6)
	ln(b(-waist, 1.2), b(waist, 1.2), "gold", 0.8)


## Side-saddle: the gown spills over the near flank in place of a leg.
func seat() -> void:
	var w := hf * 0.5
	var s := sin(f.t * 2.6) * 0.4
	poly([b(-waist, 1.4), b(waist, 1.4), hip + Vector2(6.0, 2.6), hip + Vector2(6.4, 9.6 + s), hip + Vector2(2.0, 10.6 - s), hip + Vector2(-2.6, 10.2 + s), hip + Vector2(-5.6 - w, 8.4)], "gown")
	dpoly([hip + Vector2(1.2, 3.0), hip + Vector2(5.4, 3.2), hip + Vector2(5.8, 9.4 + s), hip + Vector2(2.4, 9.8 - s)], "gown2")
	dln(hip + Vector2(6.4, 9.6 + s), hip + Vector2(-2.6, 10.2 + s), "gold", 0.6)
	shoe(hip + Vector2(5.0, 4.0), hip + Vector2(6.4, 11.6), false, "boots")


func face() -> void:
	skull()
	eye()
	dln(h(2.4, 2.0), h(3.2, 1.8), "lip", 0.6)
	poly([h(-3.2, 1.6), h(-3.4, -1.6), h(-1.2, -3.6), h(2.2, -3.4), h(3.4, -1.6), h(1.4, -2.2), h(-0.6, -1.2), h(-1.6, 2.8)], "hair")
	ln(h(-3.0, -2.2), h(2.6, -2.8), "silver", 0.8)
	ddot(h(2.2, -2.8), 0.8, "gem")


func weapon() -> void:
	ln(hand - sw * 1.6, hand + sw * 5.6, "silver", 0.9)
	var q := hand + sw * 6.4
	poly([q - sw * 1.0, q + Vector2(sw.y, -sw.x) * 1.0, q + sw * 2.0, q - Vector2(sw.y, -sw.x) * 1.0], "gem")
	ddot(q + sw * 0.4, 0.5, Color(1, 1, 1))
	f._tip = f._tp(q + sw * 2.0)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var s := 0.15 if rear else 0.0
	ln(from, to, dk("skin", s), arm_w)
	ln(from, from.lerp(to, 0.45), dk("gown", s), arm_w + 0.8)
	# a long hanging sleeve
	poly([from.lerp(to, 0.25), from.lerp(to, 0.5), from.lerp(to, 0.45) + Vector2(-1.4 - hf * 0.4, 4.4)], dk("gown", s + 0.08))
	dot(to, 1.3, dk("skin", 0.1 + s))
