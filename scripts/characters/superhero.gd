extends "res://scripts/characters/character.gd"
## A superhero: royal blue tights, a gold star on the chest, a red domino mask, and a
## gold cape. Pose keys: "soar" 0..1 streams the cape straight out behind in flight;
## "akimbo" plants both fists on the hips.


func _init() -> void:
	arm_w = 3.0
	leg_w = 3.0
	waist = 2.6
	chest = 4.4


func poses() -> Dictionary:
	return {
		"idle": {"lean": -3, "crouch": 0, "stance": 6, "arm": 104, "arm2": 70, "akimbo": true},
		"ready": {"lean": 8, "crouch": 3, "stance": 9, "arm": -16, "arm2": 20},
		"crit_ready": {"lean": -4, "crouch": 1, "stance": 7, "arm": -58, "arm2": 70},
		"slash": {"arm": 6, "ext": 2.4},
		"thrust": {"arm": 6, "ext": 2.4},
		"lowwind": {"lean": 16, "crouch": 6, "stance": 10, "arm": 80, "arm2": 10, "kick": 0.0},
		"slash_up": {"lean": -10, "crouch": 0, "stance": 7, "arm": -54, "arm2": 90, "kick": 0.0, "ext": 2.0},
	}


func _skeleton() -> void:
	super()
	if p.get("akimbo", false):
		hand = b(2.2, 0.8)
		back = b(-4.0, 1.0)


func behind() -> void:
	var so := float(p.get("soar", 0.0))
	var s := sin(f.t * 3.0) * 0.9
	var s2 := sin(f.t * 9.0) * so
	var u := b(-chest + 0.6, 8.4)
	var v := b(1.6, 8.6)
	var lo := hip + Vector2(-7.4 - hf * 1.6 + s, 8.4 - hf * 0.7)
	var lo2 := hip + Vector2(-0.8 - hf * 0.8 + s * 0.4, 8.8 - hf * 0.4)
	if so > 0.0:
		lo = lo.lerp(b(-6.4 + s2, -15.0), so)
		lo2 = lo2.lerp(b(1.0 + s2 * 0.6, -15.6), so)
	poly([u, v, v.lerp(lo2, 0.5) + fwd * 0.6, lo2, lo2.lerp(lo, 0.5) + Vector2(0, -1.0), lo, u.lerp(lo, 0.5) - fwd * 1.2], "cape")
	dln(u.lerp(v, 0.4), lo.lerp(lo2, 0.35) + Vector2(0, -1.0), "cape2", 1.0)


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	super(k, ft, rear)
	ln(k.lerp(ft, 0.35), ft + Vector2(0, -1), dk("boots", 0.2) if rear else "boots", leg_w + 0.1)


func torso() -> void:
	trunk("tunic")
	dln(b(-3.6, 5.0), b(-2.2, 1.0), "tunic2", 1.0)
	poly([b(-waist - 0.2, 0.6), b(waist + 0.2, 0.6), b(waist, -1.6), b(0.4, -2.8), b(-waist, -1.6)], "band")
	ln(b(-2.8, 0.9), b(2.8, 0.9), "gold", 1.4)
	# the star
	var m := b(1.2, 5.4)
	var pts: Array = []
	for i in 10:
		pts.append(m + (up * (2.4 if i % 2 == 0 else 1.0)).rotated(i * PI / 5.0))
	poly(pts, "gold")
	ln(b(-3.2, 8.4), b(3.0, 8.2), "cape", 1.6)


func face() -> void:
	ln(b(0.2, 8.0), head, "skin", 2.8)
	dot(h(0, 0), 3.0, "skin")
	poly([h(-0.4, 0.6), h(3.0, 0.4), h(3.2, 2.6), h(2.0, 3.6), h(0.0, 3.0)], "skin")  # the chin
	poly([h(-3.3, 1.2), h(-3.4, -1.6), h(-1.4, -3.9), h(1.8, -4.4), h(3.6, -3.2), h(2.8, -1.8), h(0.2, -1.8), h(-1.6, 0.8)], "hair")
	dln(h(-1.4, -3.0), h(1.8, -3.5), "hair2", 0.8)
	poly([h(-2.0, -1.2), h(3.4, -1.6), h(3.3, 0.4), h(1.6, 0.6), h(-1.0, 0.0)], "band")
	dln(h(1.7, -0.6), h(2.7, -0.6), "blade_hi", 0.9)
	dln(h(1.8, 2.1), h(3.0, 1.8), "blade_hi", 0.8)  # the smile


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var q: Variant = dk("gold", 0.2) if rear else "gold"
	if p.get("akimbo", false):
		var e := from.lerp(to, 0.5) + fwd * (-3.0 if rear else 3.6)
		ln(from, e, "arm2" if rear else "arm", arm_w)
		ln(e, to, q, 2.6)
		dot(to, 1.7, q)
		return
	ln(from, to, "arm2" if rear else "arm", arm_w)
	ln(from.lerp(to, 0.5), to, q, 3.0)
	dot(to, 2.0, q)
