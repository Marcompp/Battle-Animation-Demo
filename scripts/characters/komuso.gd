extends "res://scripts/characters/character.gd"
## A komuso, a monk of emptiness: a woven basket over his whole head, a grey robe with a
## dark stole, straw sandals, and a long bamboo flute with a heavy root end. "play" puts
## the flute to the slit in the basket, both hands on it; otherwise he holds it like a club.


func _init() -> void:
	arm_w = 2.2
	waist = 2.6
	chest = 3.0
	arm2_rest = 100


func poses() -> Dictionary:
	return {
		"idle": {"lean": 0, "crouch": 0, "stance": 4, "arm": 76, "sword": 96, "arm2": 100},
		"ready": {"lean": 2, "crouch": 1, "stance": 6, "arm": 40, "sword": 30, "play": true},
		"cast": {"lean": -2, "crouch": 1, "stance": 6, "arm": 40, "sword": 30, "play": true},
		"cast_up": {"lean": -10, "crouch": 0, "stance": 6, "arm": 40, "sword": 30, "play": true},
		"crit_ready": {"lean": 0, "crouch": 0, "stance": 4, "arm": 40, "sword": 30, "play": true},
		"windup": {"lean": -8, "arm": -120, "sword": -140, "arm2": -100},
		"slash": {"lean": 16, "stance": 11, "arm": 30, "sword": 40, "arm2": 150},
		"slash_up": {"lean": 6, "arm": -40, "sword": -60, "arm2": 160},
		"thrust": {"lean": 18, "stance": 12, "arm": 4, "sword": 0, "arm2": 160},
		"run": {"lean": 16, "arm": 70, "sword": 100, "arm2": 130},
		"run2": {"lean": 15, "arm": 76, "sword": 96, "arm2": 120},
		"dodge": {"lean": -18, "arm": 60, "sword": 90, "arm2": 140},
		"hurt": {"lean": -16, "arm": 70, "sword": 110, "arm2": 150},
		"fallen": {"arm": 90, "sword": 160, "arm2": 160},
	}


## The flute is played down and forward from the basket's slit.
func _skeleton() -> void:
	super()
	if p.get("play", false):
		var m := h(3.6, 1.6)
		var d := Vector2.from_angle(deg_to_rad(58.0 + float(p["lean"]) * 0.5))
		sw = d
		hand = m + d * 8.0
		back = m + d * 3.6


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var q: Variant = dk("pants", 0.2) if rear else "pants"
	ln(hip, k, q, leg_w + 0.4)
	ln(k, ft + Vector2(0, -1.4), q, leg_w + 0.2)
	ln(ft + Vector2(0, -1.6), ft + Vector2(0, -0.4), "skin", 1.4)
	poly([ft + Vector2(-1.8, -0.6), ft + Vector2(2.6, -0.6), ft + Vector2(2.8, 0.3), ft + Vector2(-2.0, 0.3)], dk("straw", 0.2) if rear else "straw")


func torso() -> void:
	# the robe falls to the shin
	var lo := -3.0
	poly([b(-waist, 1.0), b(waist, 1.0), Vector2(hip.x + 4.8, lo), Vector2(hip.x - 4.6 - hf * 0.4, lo)], "tunic")
	dln(Vector2(hip.x + 0.6, hip.y + 1.0), Vector2(hip.x + 1.4, lo), "tunic2", 0.8)
	trunk("tunic")
	# the stole over the left shoulder, and the obi
	poly([b(-2.6, 8.4), b(-0.6, 8.6), b(2.8, 2.6), b(1.2, 2.0)], "kesa")
	dln(b(-1.4, 8.2), b(1.8, 2.6), dk("kesa", -0.25), 0.6)
	poly([b(-2.9, 2.4), b(2.9, 2.4), b(2.8, 0.6), b(-2.8, 0.6)], "belt")


func face() -> void:
	ln(b(0.2, 8.0), head, "skin", 2.2)
	# the tengai: a deep basket of woven reed, down to the shoulders
	var pts := [h(-4.0, 4.0), h(-4.8, 0.4), h(-4.2, -3.2), h(-2.2, -5.4), h(0.4, -6.0), h(2.8, -5.2), h(4.4, -3.0), h(4.8, 0.6), h(4.2, 4.0)]
	poly(pts, "straw")
	for i in 5:
		var y := -4.2 + i * 1.8
		var w := 3.6 + (0.9 if i > 0 else 0.0)
		dln(h(-w, y), h(w, y), dk("straw", 0.25), 0.5)
	dln(h(-4.0, 4.0), h(4.2, 4.0), dk("straw", 0.4), 0.9)
	dpoly([h(2.6, 0.4), h(4.6, 0.2), h(4.7, 1.2), h(2.6, 1.4)], dk("straw", 0.55))  # the slit


func weapon() -> void:
	# bamboo, with the knobbed root end in the hand or at the far end
	var root := hand - sw * 2.4
	var tip := hand + sw * 11.0
	if p.get("play", false):
		root = hand + sw * 4.0
		tip = hand - sw * 8.2
	ln(root, tip, "grip", 1.4)
	dot(root, 1.5, dk("grip", 0.15))
	for i in 3:
		var q := tip.lerp(root, 0.25 + i * 0.25)
		dln(q - Vector2(sw.y, -sw.x) * 0.7, q + Vector2(sw.y, -sw.x) * 0.7, dk("grip", 0.35), 0.5)
	f._tip = f._tp(root if p.get("play", false) else tip)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	# wide sleeves
	var v := (to - from).normalized()
	var n := Vector2(v.y, -v.x)
	var k: Variant = dk("tunic", 0.12) if rear else "tunic"
	poly([from + n * 1.3, to - v * 1.0 + n * 1.6, to - v * 0.4 + Vector2(0, 2.4), to - v * 2.6 + Vector2(0, 2.8), from - n * 1.3], k)
	dot(to, 1.3, dk("skin", 0.15) if rear else "skin")
