extends "res://scripts/characters/character.gd"
## A triton: a short, stocky fishman, a round fish's head on the shoulders with one great eye,
## a fin for a crest and gill slits. Blue-green scales and a pale belly, a kelp kilt, a shell
## on one shoulder, and a barbed bronze harpoon with a coil of line at the butt.


func _init() -> void:
	arm_w = 2.5
	leg_w = 2.8
	chest = 3.6
	waist = 3.2
	arm2_rest = 55


func poses() -> Dictionary:
	return {
		"idle": {"arm": 45, "sword": -70},
		"crit_ready": {"arm": -40, "sword": -60},
	}


func torso() -> void:
	trunk("skin")
	dpoly([b(0.2, 7.2), b(chest - 0.4, 7.0), b(waist - 0.2, 0.4), b(0.4, 0.2)], "belly")
	for i in 4:
		for k in 2:
			ddot(b(-2.0 + k * 1.4 + (i % 2) * 0.7, 1.6 + i * 1.7), 0.35, dk("skin", 0.25))
	# kelp kilt: ragged strips from the belt
	ln(b(-waist, 0.6), b(waist, 0.6), "belt", 1.2)
	var s := sin(f.t * 3.0) * 0.4
	for i in 4:
		var x := -waist + 0.6 + i * 1.7
		ln(b(x, 0.4), b(x - 0.4 - hf * 0.15, -3.6 + s * (i % 2)), "kelp" if i % 2 == 0 else dk("kelp", 0.2), 1.3)


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var q: Variant = dk("skin", 0.2) if rear else "skin"
	ln(hip, k, q, leg_w + 0.2)
	ln(k, ft + Vector2(0, -1), q, leg_w)
	foot(k, ft, rear)


## A webbed fin of a foot.
func foot(k: Vector2, ft: Vector2, rear: bool) -> void:
	var q: Variant = dk("fin", 0.2) if rear else "fin"
	poly([ft + Vector2(-1.4, -1.6), ft + Vector2(1.0, -1.4), ft + Vector2(3.8, -0.2), ft + Vector2(3.4, 0.4), ft + Vector2(-1.6, 0.4)], q)


func face() -> void:
	fish_head()


## The fish's head, shared with the fish rider: a round skull running straight into the neck,
## a fin crest, gill slits, a wide downturned mouth and one great round eye.
func fish_head() -> void:
	ln(b(0.4, 8.0), head + Vector2(0, 1.0), "skin", 3.2)
	# the crest: a spiny fin from brow to nape
	var s := sin(f.t * 4.0) * 0.4
	poly([h(1.4, -3.0), h(0.2, -5.6 + s), h(-1.8, -5.2 - s), h(-3.6, -3.6 + s), h(-4.6, -1.2), h(-2.6, -1.6)], "fin")
	for i in 3:
		dln(h(0.6 - i * 1.6, -2.8), h(0.2 - i * 1.8, -5.0), dk("fin", 0.3), 0.4)
	# head: rounder and longer than a man's, the mouth at the front
	poly([h(-3.2, 1.4), h(-3.2, -1.6), h(-1.4, -3.2), h(1.6, -3.4), h(3.8, -2.0), h(4.8, 0.0), h(4.4, 2.0), h(1.0, 3.0), h(-2.0, 2.8)], "skin")
	dpoly([h(1.6, 1.6), h(4.4, 1.4), h(4.0, 2.4), h(1.0, 3.0)], "belly")
	dln(h(2.4, 1.2), h(4.8, 0.6), dk("skin", 0.45), 0.6)
	# gills
	for i in 2:
		dln(h(-1.2 - i * 1.0, -0.6), h(-0.8 - i * 1.0, 2.0), dk("skin", 0.35), 0.5)
	# the eye
	dot(h(1.8, -1.2), 1.3, "eyewhite")
	ddot(h(2.1, -1.1), 0.7, "eye")
	f._eye = f._tp(h(1.8, -1.2))


## The harpoon, or with pose key "thrown" only the line running out of the empty hand.
func weapon() -> void:
	if p.get("thrown", false) or p.get("noweapon", false):  # (noweapon: thrown by _javelin)
		f._tip = f._tp(hand)
		return
	var n := Vector2(sw.y, -sw.x)
	var e := int(p.get("echo", 0))
	var top := hand + sw * 11.0
	if e > 0 and not mono:
		for i in range(1, e + 1):
			var ec: Color = f.pal["blade"]
			ec.a = 0.35 / i
			ln(top - sw * (4.0 * i), top - sw * (4.0 * i) + sw * 5.0, ec, 2.0)
	ln(hand - sw * 9.0, top, "grip", 1.2)
	# the coil of line at the butt
	ddot(hand - sw * 8.0 + n * 1.0, 1.5, "rope")
	ddot(hand - sw * 8.0 + n * 1.0, 0.7, dk("rope", 0.4))
	# a bronze head, barbed both sides
	var tip := top + sw * 6.0
	poly([top + n * 0.7, tip, top - n * 0.7], "blade")
	poly([top + sw * 1.6 + n * 0.6, top + sw * 0.2 + n * 2.4, top + sw * 2.6 + n * 0.4], "blade")
	poly([top + sw * 1.6 - n * 0.6, top + sw * 0.2 - n * 2.4, top + sw * 2.6 - n * 0.4], "blade")
	dln(top + sw * 2.0, tip - sw * 0.6, "blade_hi", 0.5)
	f._tip = f._tp(tip)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	ln(from, to, dk("skin", 0.2) if rear else "skin", arm_w)
	# a fin off the back of the forearm
	var m := from.lerp(to, 0.6)
	var d := (to - from).normalized()
	poly([m - d * 1.4, m - d * 0.2 + Vector2(d.y, -d.x) * -2.4, m + d * 1.4], dk("fin", 0.2) if rear else "fin")
	dot(to, 1.6, dk("skin", 0.3) if rear else dk("skin", 0.1))
	if not rear:
		# a scallop shell on the shoulder
		poly([from + Vector2(-2.8, 1.2), from + Vector2(-2.0, -2.0), from + Vector2(0.4, -3.0), from + Vector2(2.6, -1.8), from + Vector2(2.8, 1.4)], "shell")
		for i in 3:
			dln(from + Vector2(0.0, 1.0), from + Vector2(-1.8 + i * 1.8, -2.2 + absf(i - 1) * 0.6), dk("shell", 0.3), 0.4)
