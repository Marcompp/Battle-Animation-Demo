extends "res://scripts/characters/character.gd"
## A ronin, a samurai with no lord: a wide straw hat low over the eyes, a rough topknot and
## stubble, a faded grey kimono with a patch on it, frayed dark hakama, straw sandals, and a
## plain katana in a worn scabbard. Like the kensei's, the sword stays sheathed until it is
## needed: "sheathed" keeps it there, "out" 0..1 is how much of it is drawn, "both" puts the
## rear hand on the hilt too. "nohat" is after he has thrown the hat.


func _init() -> void:
	arm_w = 2.5
	waist = 2.6
	chest = 3.2
	arm2_rest = 150


func poses() -> Dictionary:
	return {
		"idle": {"lean": 4, "crouch": 1, "stance": 5, "arm": 70, "arm2": 80, "sheathed": true},
		"ready": {"lean": 8, "crouch": 3, "stance": 9, "arm": 36, "sword": -40, "both": true},
		"run": {"arm": 80, "arm2": 100, "sheathed": true},
		"run2": {"arm": 80, "arm2": 96, "sheathed": true},
		"windup": {"lean": -6, "crouch": 2, "stance": 8, "arm": -118, "sword": -140, "both": true},
		"slash": {"lean": 24, "both": true},
		"lowwind": {"both": true},
		"slash_up": {"lean": -6, "arm": -40, "sword": -66, "both": true},
		"thrust_wind": {"both": true},
		"thrust": {"both": true},
		"crit_ready": {"lean": 12, "crouch": 5, "stance": 10, "arm": 62, "arm2": 74, "sheathed": true},
		"jump": {"arm": -40, "sword": -80, "both": true},
		"dodge": {"arm": 70, "arm2": 80, "sheathed": true},
		"hurt": {"arm": 60, "sword": 22},
		"fallen": {"arm": 80, "sword": 12},
	}


func _skeleton() -> void:
	super()
	if p.get("both", false):
		back = hand - sw * 2.4


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var q: Variant = dk("pants", 0.25) if rear else "pants"
	var lo := ft + Vector2(0, -1.8)
	poly([hip + Vector2(-1.8, 0), hip + Vector2(2.0, 0), k + Vector2(2.2, 0), lo + Vector2(2.6, 0), lo + Vector2(-0.4, 0.6), lo + Vector2(-2.6 - hf * 0.3, 0), k + Vector2(-2.0, 0)], q)
	dln(hip + Vector2(0.6, 1), lo + Vector2(0.6, -0.6), dk("pants", 0.4), 0.6)
	ln(lo + Vector2(0, 0.4), ft + Vector2(0, -0.6), dk("skin", 0.2 if rear else 0.0), 1.6)
	shoe(k, ft, rear, "straw")


func torso() -> void:
	trunk("tunic")
	dln(b(-0.6, 8.6), b(1.8, 4.4), "tunic2", 1.0)
	dln(b(2.4, 8.4), b(0.4, 5.4), "tunic2", 1.0)
	dpoly([b(-2.8, 5.4), b(-1.0, 5.6), b(-1.0, 3.6), b(-2.8, 3.4)], "patch")
	ln(b(-2.8, 0.9), b(2.8, 0.9), "belt", 1.8)
	ln(b(1.8, 1.0), b(-7.4, -2.8), "saya", 1.6)
	dln(b(-3.4, -0.6), b(-4.4, -1.0), dk("saya", -0.3), 1.6)


func face() -> void:
	skull()
	# stubble, the topknot
	dpoly([h(0.2, 1.4), h(3.0, 1.2), h(2.6, 3.0), h(0.4, 2.8)], dk("skin", 0.3))
	dln(h(1.4, 2.0), h(2.6, 2.0), dk("skin", 0.5), 0.5)
	poly([h(-3.4, 1.0), h(-3.4, -1.6), h(-1.2, -3.0), h(-0.6, -0.4), h(-1.6, 1.0)], "hair")
	ln(h(-3.0, 1.0), h(-3.6, 3.4), "hair", 0.8)  # a loose lock
	eye()
	if p.get("nohat", false):
		poly([h(-1.6, -3.0), h(1.8, -3.6), h(3.0, -2.0), h(0.6, -2.0)], "hair")
		dot(h(-1.4, -4.2), 1.2, "hair")
		return
	hat(h(0, -2.0), 1.0)


## The straw hat, a wide shallow cone, centred on c ("s" scales it).
func hat(c: Vector2, s: float) -> void:
	poly([c + Vector2(-7.4, 1.2) * s, c + Vector2(-0.4, -3.2) * s, c + Vector2(7.2, 1.0) * s, c + Vector2(6.8, 2.0) * s, c + Vector2(-7.0, 2.2) * s], "hat")
	dln(c + Vector2(-6.6, 1.4) * s, c + Vector2(6.6, 1.2) * s, dk("hat", 0.3), 0.6)
	dln(c + Vector2(-0.4, -3.0) * s, c + Vector2(3.4, 1.2) * s, dk("hat", 0.2), 0.5)
	dln(c + Vector2(-0.4, -3.0) * s, c + Vector2(-3.8, 1.2) * s, dk("hat", -0.15), 0.5)


func weapon() -> void:
	if p.get("sheathed", false):
		var o := float(p.get("out", 0.0))
		var d := (fwd * 0.93 + up * 0.37).normalized()
		var g := b(1.8, 1.0) + d * 3.0 * o
		if o > 0.0:
			ln(b(1.8, 1.0), g, "blade_hi", 1.1)
		ln(g, g + d * 4.4, "grip", 1.4)
		ddot(g, 1.0, "tsuba")
		f._tip = f._tp(g + d * 1.0)
		return
	ln(hand - sw * 3.4, hand + sw * 0.8, "grip", 1.4)
	var n := Vector2(sw.y, -sw.x)
	ln(hand + sw * 1.1 - n * 1.3, hand + sw * 1.1 + n * 1.3, "tsuba", 1.0)
	f._tip = f._tp(blade(hand + sw * 1.4, sw, 15.0, 1.5, 1.8))


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var v := (to - from).normalized()
	var n := Vector2(v.y, -v.x)
	var k: Variant = dk("tunic", 0.18) if rear else "tunic"
	poly([from + n * 1.3, from.lerp(to, 0.65) + n * 1.4, from.lerp(to, 0.58) - n * 2.4, from - n * 1.4], k)
	ln(from.lerp(to, 0.58), to, dk("skin", 0.12) if rear else "skin", 1.7)
	dot(to, 1.4, dk("skin", 0.12) if rear else "skin")
