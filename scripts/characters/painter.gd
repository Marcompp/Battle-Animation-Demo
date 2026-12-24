extends "res://scripts/characters/character.gd"
## A painter: a young woman in a floppy red beret and a long cream smock spattered with every
## colour, a loose bun of copper hair with a spare brush stuck through it, sleeves rolled up.
## She paints with a long brush in the front hand, a wooden palette with dabs of colour on the
## rear arm, and what she paints comes off the canvas: her paint is magic.
##
## Pose key "hue" (0 to 4) says which of the five colours (PAINTS) is on the brush.

const PAINTS := [Color("#e8403a"), Color("#3a78e0"), Color("#f0c838"), Color("#38b058"), Color("#a848d0")]


func _init() -> void:
	arm_w = 2.0
	leg_w = 2.3
	waist = 2.5
	chest = 2.9
	arm2_rest = 130


func poses() -> Dictionary:
	return {
		"idle": {"lean": 2, "crouch": 1, "stance": 4, "arm": 64, "sword": -60, "arm2": 130},
		"ready": {"lean": 6, "crouch": 2, "stance": 6, "arm": 30, "sword": -30, "arm2": 150},
		"cast": {"lean": -2, "crouch": 2, "stance": 7, "arm": -30, "sword": -70, "arm2": 160, "hair": 2},
		"cast_up": {"lean": 8, "crouch": 2, "stance": 8, "arm": 30, "sword": 20, "arm2": 150, "hair": 3},
		"windup": {"lean": -8, "arm": -120, "sword": -150, "arm2": 160},
		"slash": {"lean": 22, "arm": 40, "sword": 60, "arm2": 140},
		"crit_ready": {"lean": -6, "crouch": 0, "stance": 5, "arm": -80, "sword": -100, "arm2": 150},
		"run": {"lean": 20, "arm": 70, "sword": -40, "arm2": 150, "hair": 4},
		"run2": {"lean": 19, "arm": 76, "sword": -44, "arm2": 145, "hair": 5},
		"dodge": {"lean": -20, "arm": 60, "sword": -60, "arm2": 160, "hair": 4},
		"hurt": {"lean": -18, "arm": 80, "sword": -20, "arm2": 160},
		"fallen": {"arm": 90, "sword": 150, "arm2": 160},
	}


## The colour on the brush now.
func paint() -> Color:
	return PAINTS[int(p.get("hue", 0)) % PAINTS.size()]


func behind() -> void:
	# the bun, a brush through it
	dot(h(-2.6, -1.8), 1.8, "hair")
	dln(h(-4.6, -4.0), h(-0.8, 0.2), "grip", 0.5)
	ddot(h(-4.8, -4.2), 0.6, PAINTS[1])
	# the palette on the rear arm, behind her
	var at := back + Vector2(-0.6, 0.6)
	poly([at + Vector2(-3.6, -1.0), at + Vector2(-1.6, -2.6), at + Vector2(2.4, -2.2), at + Vector2(3.6, 0.0), at + Vector2(2.0, 2.0), at + Vector2(-2.6, 1.8)], "wood")
	dot(at + Vector2(-0.4, 0.2), 0.7, dk("wood", 0.35))  # the thumb hole
	for i in 5:
		var q := at + Vector2(-2.6 + i * 1.4, -1.2 + absf(i - 2.0) * 0.4 + (1.6 if i == 4 else 0.0))
		ddot(q, 0.6, PAINTS[i])


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var s := 0.2 if rear else 0.0
	ln(hip, k, dk("pants", s), leg_w + 0.1)
	ln(k, ft + Vector2(0, -1), dk("pants", s), leg_w)
	shoe(k, ft, rear, "boots")


func torso() -> void:
	trunk("tunic")
	# the smock, to the knee, loose and spattered
	poly([b(-waist - 0.4, 1.4), b(waist + 0.6, 1.4), b(waist + 1.8 + hf * 0.1, -5.6), b(-waist - 1.6 - hf * 0.3, -5.6)], "tunic")
	dln(b(waist + 1.4, -5.4), b(-waist - 1.2, -5.4), "tunic2", 0.6)
	var spots := [Vector2(1.2, 5.6), Vector2(-1.4, 3.0), Vector2(2.0, 1.0), Vector2(-0.6, -2.4), Vector2(2.4, -4.0), Vector2(-2.4, -4.6), Vector2(0.4, 7.4)]
	for i in spots.size():
		ddot(b(spots[i].x, spots[i].y), 0.45 + (i % 3) * 0.15, PAINTS[i % PAINTS.size()])
	# a big front pocket with brushes in it
	dpoly([b(0.0, 0.2), b(2.8, 0.2), b(2.8, -2.0), b(0.0, -2.0)], "tunic2")
	dln(b(0.8, 0.0), b(0.4, 1.8), "grip", 0.5)
	dln(b(1.8, 0.0), b(2.2, 2.0), "grip", 0.5)
	# a neckerchief
	poly([b(-1.2, 8.8), b(2.0, 8.8), b(0.6, 6.8)], "band")


func face() -> void:
	skull()
	eye()
	ddot(h(2.6, 1.0), 0.5, dk("skin", -0.2))
	dln(h(1.6, 2.0), h(2.4, 2.0), dk("skin", 0.35), 0.5)
	ddot(h(0.6, 1.0), 0.4, PAINTS[1])  # a smudge of paint on the cheek
	# copper hair at the temple, and the beret, floppy, tipped to the back
	poly([h(-3.2, 1.0), h(-3.0, -1.6), h(1.6, -2.6), h(3.0, -1.6), h(1.4, -1.6), h(0.0, -0.8), h(-1.6, 1.4)], "hair")
	poly([h(-4.6, -1.2), h(-3.8, -3.6), h(-0.4, -4.8), h(3.2, -3.8), h(3.4, -2.6), h(0.0, -2.2)], "beret")
	dln(h(-0.2, -4.8), h(-0.2, -5.6), dk("beret", 0.2), 0.6)


## The long brush: a thin handle, a ferrule, a tuft of bristles wet with the colour of the
## moment.
func weapon() -> void:
	var tip := hand + sw * 9.0
	ln(hand - sw * 2.4, hand + sw * 6.0, "grip", 0.9)
	ln(hand + sw * 6.0, hand + sw * 7.2, "steel", 1.1)
	var n := Vector2(sw.y, -sw.x)
	poly([hand + sw * 7.0 + n * 0.8, hand + sw * 7.0 - n * 0.8, tip], "bristle")
	poly([hand + sw * 7.9 + n * 0.6, hand + sw * 7.9 - n * 0.6, tip], paint())
	f._tip = tp(tip)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var s := 0.15 if rear else 0.0
	ln(from, from.lerp(to, 0.5), dk("tunic", s), arm_w + 0.4)  # sleeves rolled to the elbow
	ln(from.lerp(to, 0.42), from.lerp(to, 0.52), dk("tunic2", s), arm_w + 0.6)
	ln(from.lerp(to, 0.5), to, dk("skin", s), arm_w - 0.2)
	dot(to, 1.3, dk("skin", s))
