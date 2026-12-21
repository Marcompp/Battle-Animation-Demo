extends "res://scripts/characters/character.gd"
## An old drunken master: a red nose, a long white moustache and wisps of hair, a
## patched blue robe hanging open, and a wine gourd. He is never still, or upright.
## Pose keys: "nogourd" (it is in the air), "swig" (drinking), "reel" 0..1 (the sway).


func _init() -> void:
	waist = 2.8
	chest = 3.0
	leg_w = 3.0


func poses() -> Dictionary:
	return {
		"idle": {"lean": 0, "crouch": 3, "stance": 7, "arm": 30, "arm2": 150, "reel": 1.0},
		"ready": {"lean": 6, "crouch": 5, "stance": 9, "arm": -12, "arm2": 170, "reel": 0.6},
		"crit_ready": {"lean": -24, "crouch": 4, "stance": 8, "arm": 30, "arm2": -42, "swig": true, "nod": -30},
		"windup": {"lean": -16, "crouch": 5, "stance": 9, "arm": 150, "arm2": 40},
		"slash": {"lean": 30, "crouch": 5, "stance": 12, "arm": 0, "arm2": 200},
		"thrust": {"lean": 38, "crouch": 5, "stance": 13, "arm": -6, "arm2": 190},
		"lowwind": {"lean": -20, "crouch": 7, "stance": 8, "arm": 60, "arm2": 160, "kick": 0.3, "kang": 40.0},
		"slash_up": {"lean": -50, "crouch": 4, "stance": 4, "arm": 80, "arm2": 170, "kick": 1.0, "kang": -40.0},
		"dodge": {"lean": -44, "crouch": 6, "arm": 30, "arm2": 140},
	}


## A slow figure of eight, feet planted and everything above them sliding about.
func animate(q: Dictionary) -> Dictionary:
	var r := float(q.get("reel", 0.0))
	if r <= 0.0:
		return q
	q = q.duplicate()
	var s := sin(f.t * 1.9)
	q["lean"] = float(q["lean"]) + s * 17.0 * r
	q["crouch"] = float(q["crouch"]) + (0.5 + 0.5 * sin(f.t * 3.8)) * 2.4 * r
	q["arm"] = float(q["arm"]) - s * 28.0 * r
	q["arm2"] = float(q.get("arm2", 160.0)) + sin(f.t * 1.9 + 1.0) * 26.0 * r
	q["nod"] = -s * 16.0 * r
	return q


func torso() -> void:
	trunk("tunic")
	poly([b(0.2, 8.4), b(2.6, 8.2), b(2.2, 3.4), b(1.4, 2.2)], "skin")  # hanging open
	var fl := hf * 0.5 + sin(f.t * 3.0) * 0.4
	poly([b(-3.0, 0.6), b(3.0, 0.6), hip + Vector2(4.4, 5.4), hip + Vector2(1.4, 4.4), hip + Vector2(-1.4, 6.4), hip + Vector2(-4.6 - fl, 5.2)], "tunic")
	dpoly([b(-2.4, 4.8), b(-0.6, 5.0), b(-0.8, 3.0), b(-2.5, 2.9)], "patch")
	dpoly([hip + Vector2(1.0, 1.4), hip + Vector2(2.8, 1.6), hip + Vector2(2.9, 3.6), hip + Vector2(1.2, 3.4)], "patch")
	ln(b(-2.9, 0.8), b(3.0, 0.8), "belt", 1.5)
	ln(b(-1.8, 0.4), b(-3.0 - fl, -4.2), "belt", 0.9)


func face() -> void:
	skull()
	var s := sin(f.t * 2.6) * 0.5 - hf * 0.3
	# bald on top, long and white at the back
	poly([h(-1.8, -2.2), h(-3.3, -1.0), h(-4.4 + s, 3.8), h(-3.0 + s, 5.4), h(-1.6, 2.6)], "hair")
	ln(h(-1.4, -3.1), h(-2.0, -4.6), "hair", 1.5)
	ln(h(2.2, 1.5), h(3.4 + s * 0.6, 4.8), "hair", 0.9)
	ln(h(1.4, 1.6), h(1.4 + s, 5.2), "hair", 0.9)
	ln(h(0.8, 3.0), h(0.4 + s, 6.4), "hair", 1.1)
	ddot(h(3.0, 0.5), 1.1, "nose")
	ddot(h(1.0, 1.0), 0.9, Color(0.95, 0.4, 0.35, 0.55))
	dln(h(1.0, -1.7), h(2.8, -1.4), "hair", 0.9)
	dln(h(1.2, -0.3), h(2.3, -0.2), "eye", 0.7)  # half shut


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	if rear and not p.get("nogourd", false):
		var g := to + Vector2(0.2, 2.6)
		if p.get("swig", false):
			g = to + Vector2(1.2, -1.6)
			ln(g, h(3.0, 1.4), "gourd", 1.2)
		dot(g + Vector2(0, 0.8), 2.5, "gourd")
		dot(g + Vector2(0, -2.0), 1.6, "gourd")
		dln(g + Vector2(-1.2, -0.7), g + Vector2(1.2, -0.7), "band", 1.0)
		ddot(g + Vector2(-0.8, 0.2), 0.7, dk("gourd", -0.4))
	# wide sleeves
	var q: Variant = "arm2" if rear else "arm"
	var v := (to - from).normalized()
	var n := Vector2(v.y, -v.x)
	poly([from + n * 1.4, from.lerp(to, 0.78) + n * 1.8, from.lerp(to, 0.74) - n * 2.5, from - n * 1.4], q)
	ln(from.lerp(to, 0.7), to, "skin", 1.8)
	dot(to, 1.4, "skin")
	if not rear:
		dln(to, to + v * 1.5 + n * 0.8, "skin", 0.9)  # the hand crooked, as if round a cup
