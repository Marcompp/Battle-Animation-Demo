extends "res://scripts/characters/character.gd"
## A sea elf witch: pale blue skin, teal hair that moves as if she were still under water, a
## witch's hat grown out of a spiral shell, a gown with a frilled hem like a sea slug's, bare
## feet with a little fin at each ankle, and a staff of red coral with a pearl in the fork of it.


func _init() -> void:
	arm_w = 2.1
	waist = 2.2
	chest = 2.8
	arm2_rest = 120


func poses() -> Dictionary:
	return {
		"idle": {"lean": 0, "crouch": 1, "stance": 4, "arm": 30, "sword": -84, "arm2": 100},
		"ready": {"lean": 4, "crouch": 2, "stance": 6, "arm": 18, "sword": -68, "arm2": 120},
		"cast": {"lean": -4, "crouch": 2, "stance": 7, "arm": 4, "sword": -56, "arm2": 150},
		"cast_up": {"lean": -6, "crouch": 1, "stance": 7, "arm": -34, "sword": -62, "arm2": -20},
		"crit_ready": {"lean": -2, "crouch": 1, "stance": 5, "arm": -20, "sword": -84, "arm2": -150},
		"windup": {"arm": -110, "sword": -130, "arm2": 60},
		"slash": {"lean": 22, "arm": 20, "sword": 10, "arm2": 150},
		"thrust": {"lean": 22, "arm": 4, "sword": -4, "arm2": 160},
		"dodge": {"arm": 40, "sword": -60, "arm2": 160},
		"hurt": {"lean": -20, "arm": 50, "sword": -40, "arm2": 160},
		"fallen": {"arm": 70, "sword": -4, "arm2": 160},
	}


func behind() -> void:
	# hair adrift
	for i in 3:
		var s := sin(f.t * 1.7 + i * 1.3) * 1.2
		ribbon([h(-1.8, -1.4 + i * 0.8), h(-5.6 - hf * 0.5, i * 2.6 + s), h(-8.0 - hf * 1.0, 1.4 + i * 4.0 - s), h(-9.6 - hf * 1.4 + i, 4.8 + i * 4.0 + s)], "hair" if i != 1 else dk("hair", 0.2), 3.2, 1.2)


## A slender bare leg: the gown hides all but the shin, the foot, and the fin at the ankle.
func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var q: Variant = dk("skin", 0.2) if rear else "skin"
	ln(hip, k, q, leg_w)
	ln(k, ft + Vector2(0, -1), q, leg_w - 0.5)
	shoe(k, ft, rear, "skin")
	var v := (ft - k).normalized()
	var ank := ft + Vector2(0, -1.6)
	poly([ank, ank - v * 2.6, ank - v * 1.2 + Vector2(-2.6, 0.4)], dk("fin", 0.2) if rear else "fin")


func torso() -> void:
	# the gown, to just above the ankles, and its hem frilled like a sea slug's
	skirt("tunic", 4.2)
	var x0 := minf(bf.x, ff.x) - 2.0 - hf * 0.5
	var x1 := maxf(bf.x, minf(ff.x, 13.0)) + 2.0
	for i in 5:
		var x := lerpf(x0, x1, i / 4.0)
		var s := sin(f.t * 2.4 + i * 1.7) * 0.5
		poly([Vector2(x - 1.6, -4.6), Vector2(x + 1.6, -4.6), Vector2(x + 0.4, -2.6 + s), Vector2(x - 0.6, -2.8 - s)], "tunic2" if i % 2 == 0 else "fin")
	dln(Vector2(x0 + 0.6, -4.6), Vector2(x1 - 0.6, -4.6), "sash", 0.6)
	trunk("tunic")
	dpoly([b(0.8, 8.2), b(2.8, 7.0), b(1.4, 5.0)], "skin")
	dln(b(1.2, 5.0), b(0.8, 1.6), "gold", 0.6)
	ln(b(-2.2, 1.0), b(2.2, 1.0), "sash", 1.6)
	poly([b(-1.8, 1.0), b(-0.4, 0.6), hip + Vector2(-2.0 - hf * 0.4, 6.0), hip + Vector2(-3.8 - hf * 0.5, 5.0)], "sash")
	dot(b(0.8, 8.2), 0.9, "pearl")


func face() -> void:
	skull()
	eye()
	dln(h(2.0, 1.7), h(2.8, 1.6), "sash", 0.8)
	poly([h(-3.2, 2.6), h(-3.8, -1.0), h(-1.0, -3.2), h(3.2, -2.6), h(1.4, -1.6), h(-0.2, -0.8), h(-0.8, 2.6)], "hair")
	ear("fin", 5.4, 2.2)
	dln(h(-1.4, -0.4), h(-5.0, -0.6), "hair2", 0.6)
	# the hat: a brim like a clam's lip, and a whorl to a point
	poly([h(-6.8, -1.6), h(-4.4, -3.4), h(0.0, -4.0), h(4.0, -3.8), h(6.6, -2.4), h(4.4, -2.2), h(2.2, -2.8), h(0.0, -2.0), h(-2.4, -2.6), h(-4.6, -1.4)], "shell2")
	poly([h(-3.6, -3.2), h(-3.0, -6.0), h(-3.4, -9.2), h(-5.6, -11.6), h(-1.6, -10.0), h(0.8, -7.0), h(3.4, -3.6)], "shell")
	dln(h(-3.0, -5.2), h(2.2, -4.8), "shell2", 0.9)
	dln(h(-3.0, -7.4), h(0.6, -7.0), "shell2", 0.8)
	dln(h(-3.4, -9.2), h(-1.4, -9.4), "shell2", 0.7)
	dot(h(2.8, -3.4), 1.0, "pearl")


func weapon() -> void:
	var n := Vector2(sw.y, -sw.x)
	var u := hand + sw * 11.0
	ln(hand - sw * 11.0, u, "coral", 1.6)
	# the fork, and twigs of it on the way up
	ln(u - sw * 0.6, u + sw * 2.6 + n * 3.0, "coral", 1.5)
	ln(u + sw * 2.6 + n * 3.0, u + sw * 6.4 + n * 2.6, "coral", 1.1)
	ln(u - sw * 0.6, u + sw * 2.4 - n * 3.0, "coral", 1.5)
	ln(u + sw * 2.4 - n * 3.0, u + sw * 5.4 - n * 3.6, "coral", 1.1)
	ln(u - sw * 4.6, u - sw * 2.8 + n * 2.2, "coral", 1.0)
	ln(u - sw * 7.0, u - sw * 5.4 - n * 2.0, "coral", 1.0)
	dot(u + sw * 3.4, 2.0, "pearl")
	ddot(u + sw * 3.8 + n * 0.5, 0.8, "blade_hi")
	f._tip = f._tp(u + sw * 3.4)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var s := 0.18 if rear else 0.0
	ln(from, to, dk("skin", s), arm_w)
	ln(from, from.lerp(to, 0.45), dk("tunic", s), arm_w + 0.6)
	var v := (to - from).normalized()
	var n := Vector2(v.y, -v.x)
	poly([from.lerp(to, 0.7) + n, from.lerp(to, 0.7) - n * 1.0, from.lerp(to, 0.5) - n * 3.4], dk("fin", s))
	dot(to, 1.4, dk("skin", s))
