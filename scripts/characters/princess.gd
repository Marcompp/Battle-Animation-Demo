extends "res://scripts/characters/character.gd"
## A princess: long golden hair, a jewelled crown, a pink ball gown with puffed sleeves
## and a bell skirt to the floor, a rose at her breast, long white gloves, and a great
## double-bitted battle axe nearly as tall as she is. Pose key "flare" (0 to 1) swings the
## skirt out wide, as it does when she spins.


func _init() -> void:
	arm_w = 2.0
	waist = 2.0
	chest = 2.6
	arm2_rest = 100


func poses() -> Dictionary:
	return {
		# the axe resting back on her shoulder, as if it weighed nothing
		"idle": {"lean": 0, "crouch": 0, "stance": 3, "arm": 72, "sword": -112},
		"ready": {"lean": 8, "crouch": 2, "stance": 6, "arm": 40, "sword": -56},
		"crit_ready": {"lean": -4, "crouch": 1, "stance": 5, "arm": -40, "sword": -96},
		"run": {"lean": 20, "arm": 80, "sword": -120, "flare": 0.3},
		"run2": {"lean": 18, "arm": 76, "sword": -116, "flare": 0.4},
		"windup": {"arm": -120, "sword": -150},
		"slash": {"arm": 36, "sword": 56, "flare": 0.3},
		"lowwind": {"arm": 120, "sword": 160},
		"slash_up": {"arm": -50, "sword": -76, "flare": 0.2},
		"jump": {"arm": -70, "sword": -110, "flare": 0.6},
		"plunge": {"flare": 0.7},
		"dodge": {"arm": 60, "sword": -100, "flare": 0.4},
		"hurt": {"arm": 76, "sword": -60, "arm2": 150},
		"fallen": {"arm": 80, "sword": -20, "arm2": 160},
	}


func _skeleton() -> void:
	super()
	both_hands(-9.0, 4.0)


func behind() -> void:
	var s := sin(f.t * 2.0) * 0.5
	poly([h(-0.6, -3.4), h(-3.6, -2.6), h(-4.8 - hf * 0.3, 2.4), b(-4.6 - hf * 0.8, 3.0 + s), b(-5.6 - hf * 1.3, -0.4 + s), b(-3.0 - hf * 0.9, 0.6 - s), b(-1.6, 5.0), h(0.4, 3.0)], "hair")
	dln(h(-3.2, 0.8), b(-4.0 - hf * 0.9, 1.4), "hair2", 0.7)


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	foot(k, ft, rear)


func torso() -> void:
	# the bell skirt, wider and higher at the hem the more it flares
	var fl := float(p.get("flare", 0.0))
	var lift := fl * 4.0
	var half := 8.0 + fl * 5.0
	var c0 := (ff.x + bf.x) * 0.5
	var lx := c0 - half - hf * 0.4
	var rx := c0 + half
	var hem := -0.2 - lift
	poly([b(-waist, 1.2), b(waist, 1.2), Vector2(hip.x + waist + 3.2 + fl * 2.0, hip.y + 4.0 - lift * 0.5), Vector2(rx, hem), Vector2(rx - 2.0, hem + 0.8), Vector2(lx + 2.0, hem + 0.8), Vector2(lx, hem), Vector2(hip.x - waist - 3.4 - fl * 2.0, hip.y + 4.0 - lift * 0.5)], "tunic")
	# the ruffle at the hem, and the folds
	poly([Vector2(lx + 0.4, hem - 2.0), Vector2(rx - 0.4, hem - 2.0), Vector2(rx, hem), Vector2(lx, hem)], "tunic2")
	for i in 4:
		var x := lerpf(lx + 2.0, rx - 2.0, (i + 0.5) / 4.0)
		dln(Vector2(lerpf(hip.x, x, 0.3), hip.y + 3.0), Vector2(x, hem - 2.2), dk("tunic", 0.18), 0.6)
	# the panniers puffed at the hips, and the bodice
	poly([b(-waist - 0.4, 2.0), b(waist + 0.4, 2.0), b(waist + 2.8, -1.4), b(waist + 1.4, -2.8), b(-waist - 1.6, -2.8), b(-waist - 3.0, -1.4)], "tunic2")
	trunk("tunic")
	dpoly([b(-chest + 0.6, 8.6), b(chest - 0.6, 8.6), b(chest - 1.0, 7.6), b(-chest + 1.0, 7.6)], "skin")
	dln(b(-chest + 0.6, 7.6), b(chest - 0.8, 7.6), "lace", 0.7)
	ln(b(-waist, 1.2), b(waist, 1.2), "tunic2", 1.0)
	# the rose at her breast
	ddot(b(0.8, 6.6), 1.0, "rose")
	ddot(b(1.0, 6.8), 0.45, dk("rose", 0.35))
	dln(b(0.6, 5.8), b(1.4, 5.4), "leaf", 0.6)


func face() -> void:
	skull()
	dln(h(1.6, -0.8), h(1.6, 0.6), "eye", 1.0)
	dln(h(1.3, -1.3), h(2.5, -1.2), "eye", 0.5)
	dln(h(2.2, 1.9), h(2.9, 1.8), "lip", 0.8)
	ddot(h(1.2, 1.0), 0.6, "blush")
	# golden hair, a full fringe, curling at the shoulder
	poly([h(-3.4, 3.4), h(-3.9, -1.0), h(-2.0, -3.9), h(1.4, -4.0), h(3.5, -2.0), h(3.2, -0.8), h(1.8, -1.8), h(0.6, -1.4), h(-0.8, -0.6), h(-0.6, 3.6)], "hair")
	dln(h(-2.2, -2.8), h(1.2, -3.4), "hair2", 0.6)
	ddot(h(-0.2, 2.6), 0.5, "gold")  # an earring
	# the crown, three points with a jewel on each
	poly([h(-2.6, -3.2), h(-2.6, -5.6), h(-1.4, -4.6), h(-0.2, -6.6), h(1.0, -4.6), h(2.2, -5.6), h(2.2, -3.2)], "gold")
	ddot(h(-0.2, -5.4), 0.6, "rose")
	ddot(h(-2.2, -4.8), 0.45, "gem")
	ddot(h(1.8, -4.8), 0.45, "gem")
	dln(h(-2.6, -3.6), h(2.2, -3.6), dk("gold", 0.3), 0.5)


func weapon() -> void:
	var n := Vector2(sw.y, -sw.x)
	var e := int(p.get("echo", 0))
	var c := hand + sw * 10.5
	if e > 0 and not mono:
		for i in range(1, e + 1):
			var ec: Color = f.pal["blade"]
			ec.a = 0.38 / i
			var d := sw.rotated(deg_to_rad(-i * 20.0))
			ln(hand + d * 8.0, hand + d * 12.0, ec, 6.0)
	ln(hand - sw * 9.0, c + sw * 2.0, "grip", 1.4)
	ln(hand - sw * 9.6, hand - sw * 8.6, "gold", 1.6)
	# two broad crescent bits, one each side of the head
	for s in [-1.0, 1.0]:
		var o: Vector2 = n * s
		poly([c + sw * 1.6 + o * 0.6, c + sw * 3.6 + o * 4.6, c + o * 5.4, c - sw * 3.6 + o * 4.6, c - sw * 1.6 + o * 0.6], "blade")
		dln(c + sw * 3.4 + o * 4.6, c - sw * 3.4 + o * 4.6, "blade_hi", 0.6)
	dot(c, 1.2, "gold")
	ddot(c, 0.55, "rose")
	f._tip = f._tp(c - n * 5.4)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var s := 0.15 if rear else 0.0
	ln(from, to, dk("glove", s), arm_w)
	dot(to, 1.4, dk("glove", s))
	# the puffed sleeve at the shoulder
	dot(from + (to - from).normalized() * 0.8, 2.3, dk("tunic", s + 0.05))
	dln(from + Vector2(-1.4, 1.2), from + Vector2(1.6, 1.6), dk("tunic2", s), 0.6)
