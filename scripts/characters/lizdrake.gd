extends "res://scripts/characters/character.gd"
## A lizardman drake rider: green-scaled, a long toothy snout, a crest of red spines down the
## back of the head, his tail hanging over the drake's flank. A leather harness hung with
## teeth, and a spear with a jagged head of knapped obsidian. The drake under him snaps
## along with his blows.


func _init() -> void:
	mount = "drake"
	saddle = Vector2(-4, -28)
	arm_w = 2.6
	chest = 3.4
	arm2_rest = 70


func poses() -> Dictionary:
	return {
		"idle": {"arm": 50, "sword": -70},
		"ready": {"maw": 0.1},
		"windup": {"maw": 0.4},
		"slash": {"maw": 0.9},
		"thrust": {"maw": 0.9, "jaw": 0.6},
		"thrust_wind": {"maw": 0.3},
		"charge": {"maw": 0.6, "jaw": 0.4},
		"crit_ready": {"arm": -60, "sword": -96, "maw": 1.0, "jaw": 1.0},
		"hurt": {"maw": 0.5, "jaw": 0.5},
		"jump": {"tuck": true},
		"plunge": {"tuck": true},
	}


func behind() -> void:
	# his tail, down over the drake's flank
	var s := sin(f.t * 2.4) * 0.8
	ribbon([hip + Vector2(-2.0, 1.0), hip + Vector2(-6.0 - hf * 0.3, 4.0 + s * 0.4), hip + Vector2(-9.0 - hf * 0.5, 8.0 + s), hip + Vector2(-10.0 - hf * 0.6, 11.5 + s)], "skin", 2.4, 0.8)


func seat() -> void:
	var knee := hip + Vector2(4.5, 1.8)
	var ft := hip + Vector2(3.0, 7.6)
	ln(hip, knee, "skin", leg_w)
	ln(knee, ft, "skin", leg_w - 0.4)
	# a clawed bare foot
	poly([ft + Vector2(-1.4, -1.0), ft + Vector2(2.6, -0.6), ft + Vector2(3.4, 0.6), ft + Vector2(-1.4, 0.6)], "skin")
	dln(ft + Vector2(3.0, 0.4), ft + Vector2(4.0, 1.0), "claw", 0.6)
	poly([b(-waist, 1.0), b(waist + 0.4, 1.0), knee + Vector2(0.6, -1.0), hip + Vector2(-2.6, 3.0)], "pants")


func torso() -> void:
	trunk("skin")
	# pale belly scales, banded
	dpoly([b(0.4, 7.0), b(chest - 0.4, 6.8), b(waist - 0.2, 0.2), b(0.6, 0.0)], "scale")
	for i in 4:
		dln(b(0.6, 1.4 + i * 1.6), b(waist, 1.4 + i * 1.6), dk("scale", 0.2), 0.4)
	# the harness: a strap over the shoulder, a belt, and a string of teeth
	ln(b(-chest + 0.6, 8.0), b(waist - 0.2, 0.8), "belt", 1.1)
	ln(b(-waist, 0.6), b(waist, 0.6), "belt", 1.2)
	for i in 4:
		var q := b(-1.0 + i * 1.2, 7.2 - absf(i - 1.5) * 0.4)
		dpoly([q, q + Vector2(0.5, 0), q + Vector2(0.2, 1.2)], "claw")


func face() -> void:
	ln(b(0.2, 8.0), head, "skin", 2.4)
	# the crest: spines down the back of the head
	for i in 4:
		var r := h(-1.6 - i * 0.6, -2.6 + i * 1.4)
		poly([r + Vector2(0.8, 0.2), r + Vector2(-2.0 - hf * 0.2, -1.6 + i * 0.3), r + Vector2(-0.2, 1.4)], "crest")
	dot(h(-0.4, 0.0), 2.9, "skin")
	# the snout, with the lower jaw dropping open on its own hinge
	var jaw := clampf(float(p.get("jaw", 0.0)), 0.0, 1.0)
	poly([h(0.6, -2.2), h(4.6, -1.6), h(7.4, -0.6), h(7.6, 0.6), h(1.4, 0.8)], "skin")
	var hj := h(1.0, 0.8)
	var jd := (h(7.2, 0.8) - hj).normalized().rotated(jaw * 0.6)
	var jn := Vector2(-jd.y, jd.x)
	if jaw > 0.1:
		dpoly([hj, h(7.4, 0.6), hj + jd * 6.0], Color(0.5, 0.1, 0.12))
	poly([hj, hj + jd * 6.2, hj + jd * 5.6 + jn * 1.4, hj + jn * 1.8], "scale")
	for i in 3:
		ddot(h(3.0 + i * 1.6, 0.9), 0.35, "claw")
	ddot(h(7.0, -0.6), 0.35, dk("skin", 0.5))
	# a slit-pupilled yellow eye under a heavy brow
	dln(h(0.4, -1.8), h(2.6, -1.6), dk("skin", 0.35), 0.8)
	ddot(h(1.6, -1.0), 0.75, "iris")
	dln(h(1.6, -1.6), h(1.6, -0.4), "eye", 0.4)


func weapon() -> void:
	if p.get("noweapon", false):
		return  # thrown (_javelin): the hands are empty
	var n := Vector2(sw.y, -sw.x)
	var e := int(p.get("echo", 0))
	var top := hand + sw * 13.0
	if e > 0 and not mono:
		for i in range(1, e + 1):
			var ec: Color = f.pal["blade"]
			ec.a = 0.35 / i
			ln(top - sw * (4.0 * i), top - sw * (4.0 * i) + sw * 5.0, ec, 2.2)
	ln(hand - sw * 9.0, top, "grip", 1.2)
	# lashings and a jagged black stone head
	dln(top - sw * 0.4 + n * 0.8, top + sw * 0.6 - n * 0.8, "belt", 0.7)
	dln(top - sw * 1.4 + n * 0.8, top - sw * 0.4 - n * 0.8, "belt", 0.7)
	var tip := top + sw * 7.0
	poly([top + n * 1.6, top + sw * 2.0 + n * 2.0, top + sw * 3.6 + n * 1.2, tip, top + sw * 3.4 - n * 1.4, top + sw * 1.6 - n * 2.0, top - n * 1.6], "blade")
	dln(top + sw * 1.0, tip - sw * 0.6, "blade_hi", 0.5)
	# a feather tied under the head
	var s := sin(f.t * 4.0) * 0.5
	ribbon([top - sw * 1.0, top - sw * 2.6 + Vector2(-hf * 0.3, 1.4 + s), top - sw * 3.8 + Vector2(-hf * 0.6, 3.0)], "crest", 1.3, 0.7)
	f._tip = f._tp(tip)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	ln(from, to, dk("skin", 0.2) if rear else "skin", arm_w)
	if not rear:
		ln(from.lerp(to, 0.55), from.lerp(to, 0.85), "belt", arm_w + 0.3)
	dot(to, 1.6, dk("skin", 0.25) if rear else dk("skin", 0.1))
