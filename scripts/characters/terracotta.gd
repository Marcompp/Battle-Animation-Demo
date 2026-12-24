extends "res://scripts/characters/character.gd"
## A terracotta warrior, a clay soldier of the buried army, walking: all of him fired clay,
## with only traces of the old paint (red at the hems, green on the robe), a topknot tied
## to one side, a moustache, a vest of lamellar plates studded with rivets over a robe to
## the knee, puttees and square-toed shoes, and a bronze ge: a dagger-axe, its blade set
## across the end of a long shaft. Pose key "cracks" (0 to 1) shows him crazed with cracks.


func _init() -> void:
	arm_w = 2.6
	leg_w = 2.8
	waist = 3.1
	chest = 3.6


func poses() -> Dictionary:
	return {
		# stiff as a statue: an upright guard, the ge held straight up
		"idle": {"lean": 0, "crouch": 0, "stance": 5, "arm": 70, "sword": -90},
		"ready": {"lean": 6, "crouch": 2, "stance": 8, "arm": 40, "sword": -30},
		"crit_ready": {"lean": 0, "crouch": 1, "stance": 7, "arm": 60, "sword": -86},
		"run": {"lean": 18, "arm": 80, "sword": -40},
		"run2": {"lean": 16, "arm": 76, "sword": -36},
		"windup": {"arm": -110, "sword": -140},
		"slash": {"arm": 40, "sword": 50},
		"lowwind": {"arm": 110, "sword": 150},
		"slash_up": {"arm": -50, "sword": -70},
		"thrust_wind": {"arm": 140, "sword": -4},
		"thrust": {"arm": 12, "sword": 0},
		"jump": {"arm": -60, "sword": -100},
		"hurt": {"arm": 76, "sword": -50},
		"fallen": {"arm": 70, "sword": -10},
	}


## A statue topples over its toes, not about its middle: with pose key "rot" he turns
## about the front of his feet.
func draw(pose: Dictionary, c0: Color, flat: bool) -> void:
	if pose.has("rot"):
		f._pivot = Vector2(4, 0)
	super(pose, c0, flat)


func _skeleton() -> void:
	super()
	both_hands(-9.0, 6.0)


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var s := 0.18 if rear else 0.0
	ln(hip, k, dk("pants", s), leg_w + 0.2)
	ln(k, ft + Vector2(0, -1), dk("clay2", s), leg_w)
	# the puttees, wound in bands
	for i in 3:
		dln(k.lerp(ft, 0.2 + i * 0.22) + Vector2(-1.3, 0.4), k.lerp(ft, 0.2 + i * 0.22) + Vector2(1.3, -0.4), dk("clay2", s + 0.2), 0.5)
	foot(k, ft, rear)


func foot(k: Vector2, ft: Vector2, rear: bool) -> void:
	shoe(k, ft, rear, "boots")
	ddot(ft + Vector2(2.6, -1.2), 0.6, dk("boots", 0.3))  # the turned-up square toe


func torso() -> void:
	# the robe, flaring to the knee, a trace of red paint at the hem
	var x1 := maxf(ff.x, 3.0) * 0.4 + 2.0
	var x0 := minf(bf.x, -3.0) * 0.4 - 2.0 - hf * 0.3
	poly([b(-waist, 1.0), b(waist, 1.0), Vector2(hip.x + x1, hip.y + 5.6), Vector2(hip.x + x0, hip.y + 5.6)], "tunic")
	dln(Vector2(hip.x + x0 + 0.4, hip.y + 5.0), Vector2(hip.x + x1 - 0.4, hip.y + 5.0), "red", 0.8)
	dln(hip + Vector2(0.4, 1.0), hip + Vector2(0.6, 6.0), dk("tunic", 0.2), 0.5)
	# the vest of plates, rows of them, a rivet at every corner
	trunk("clay")
	for r in 4:
		var y := 1.4 + r * 1.8
		dln(b(-chest + 0.3, y), b(chest - 0.3, y - 0.1), "clay2", 0.5)
		for i in 4:
			ddot(b(-chest + 0.9 + i * (chest * 2.0 - 1.8) / 3.0, y + 0.9), 0.35, "clay3")
	ln(b(-waist - 0.2, 0.4), b(waist + 0.2, 0.4), "clay2", 1.2)
	dln(b(-chest + 0.4, 8.4), b(chest - 0.6, 8.4), "green", 0.6)
	_cracks(b(-1.0, 6.0), 0)


func face() -> void:
	skull()
	eye()
	dln(h(1.0, -1.4), h(2.8, -1.2), dk("skin", 0.35), 0.5)
	# the moustache, curled up at the ends, and a tuft on the chin
	dln(h(1.4, 1.6), h(3.2, 1.4), "hair", 0.7)
	dln(h(1.4, 1.6), h(0.8, 0.9), "hair", 0.6)
	dln(h(2.4, 2.8), h(2.6, 3.4), "hair", 0.6)
	# the hair, combed tight, plaited at the back, and the knot tied to one side
	poly([h(-3.3, 1.8), h(-3.6, -1.2), h(-1.8, -3.6), h(1.4, -3.8), h(3.2, -2.2), h(2.6, -1.6), h(0.4, -2.2), h(-1.0, -1.0), h(-1.4, 2.0)], "hair")
	for i in 3:
		dln(h(-3.2 + i * 0.3, -0.6 + i * 1.0), h(-2.0 + i * 0.3, -0.2 + i * 1.0), dk("hair", 0.3), 0.5)
	dot(h(1.0, -4.8), 1.5, "hair")
	dln(h(-0.4, -4.0), h(2.0, -4.4), "red", 0.6)
	_cracks(h(-0.4, -0.8), 1)


## Cracks crazing the clay near u, if pose key "cracks" is on: kind 0 on the trunk,
## 1 on the head.
func _cracks(u: Vector2, kind: int) -> void:
	var k := float(p.get("cracks", 0.0))
	if k <= 0.0 or mono:
		return
	var cc: Color = dk("clay2", 0.45)
	cc.a = k
	var w := 0.5
	if kind == 0:
		dln(u, u + fwd * 2.0 - up * 1.6, cc, w)
		dln(u + fwd * 2.0 - up * 1.6, u + fwd * 1.4 - up * 3.8, cc, w)
		dln(u + fwd * 2.0 - up * 1.6, u + fwd * 3.6 - up * 2.2, cc, w)
		dln(u - fwd * 1.6 + up * 1.4, u, cc, w)
	else:
		dln(u, u + Vector2(1.2, 1.4), cc, w)
		dln(u + Vector2(1.2, 1.4), u + Vector2(0.8, 2.8), cc, w)
		dln(u, u + Vector2(-1.0, -1.0), cc, w)


func weapon() -> void:
	if p.get("noweapon", false):
		return  # thrown (_javelin): the hands are empty
	var n := Vector2(sw.y, -sw.x)  # the back of the blade, when the shaft is upright
	var top := hand + sw * 12.0
	ln(hand - sw * 13.0, top + sw * 0.6, "grip", 1.3)
	ln(hand - sw * 13.6, hand - sw * 12.4, "bronze2", 1.6)
	# the dagger-blade, set across the shaft and jutting out from it
	var root := top - sw * 1.2
	poly([root + sw * 1.0 + n * 1.2, root + sw * 1.0, root - n * 5.6 + sw * 0.2, root - n * 7.4 - sw * 0.6, root - n * 5.4 - sw * 1.2, root - sw * 1.4, root - sw * 1.4 + n * 1.2], "bronze")
	dln(root - n * 0.6 - sw * 0.6, root - n * 6.6 - sw * 0.4, "blade_hi", 0.5)
	# a short point on top, and the binding that holds the blade on
	poly([top + n * 0.7, top + sw * 3.2, top - n * 0.7], "bronze")
	dln(root + sw * 0.4 + n * 0.8, root - sw * 0.8 + n * 0.8, "red", 0.7)
	f._tip = f._tp(root - n * 7.4)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var s := 0.18 if rear else 0.0
	ln(from, to, dk("tunic", s), arm_w)
	dot(to, 1.6, dk("skin", 0.15 + s))
	# the shoulder plates, two rows
	var o := -0.4 if rear else 0.3
	poly([from + Vector2(-2.4 + o, -1.4), from + Vector2(2.2 + o, -1.4), from + Vector2(2.6 + o, 2.8), from + Vector2(-2.8 + o, 2.8)], dk("clay", s))
	dln(from + Vector2(-2.6 + o, 0.8), from + Vector2(2.4 + o, 0.8), dk("clay2", s), 0.5)
	ddot(from + Vector2(-1.6 + o, 2.0), 0.35, "clay3")
	ddot(from + Vector2(1.6 + o, 2.0), 0.35, "clay3")
