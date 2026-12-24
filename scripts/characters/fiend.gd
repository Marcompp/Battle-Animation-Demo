extends "res://scripts/characters/character.gd"
## A fiend: a demon as big as an ogre, all red muscle, hunched under heavy black horns that
## curl forward, burning yellow eyes and fangs, great bat wings, a barbed tail, goat legs
## ending in cloven hooves, and long hooked claws on both hands. It fights with the claws.
## "spread" (0 to 1) opens the wings wide; "burn" (0 to 1) sets the claws alight.


func _init() -> void:
	arm_w = 3.4
	leg_w = 3.4
	waist = 3.6
	chest = 4.8
	arm_len = 7.4
	arm2_rest = 70.0
	hefty = true
	tall = 8.0
	shadow = 12.0
	K = 1.3


func poses() -> Dictionary:
	return {
		"idle": {"lean": 14, "crouch": 3, "stance": 7, "arm": 70, "arm2": 95},
		"ready": {"lean": 22, "crouch": 4, "stance": 9, "arm": 15, "arm2": 40, "spread": 0.2},
		"run": {"lean": 36, "arm": 150, "arm2": 160, "spread": 0.4},
		"run2": {"lean": 34, "arm": 140, "arm2": 165, "spread": 0.4},
		"windup": {"lean": -6, "arm": -130, "arm2": 150, "spread": 0.5},
		"slash": {"lean": 32, "arm": 50, "arm2": -20, "spread": 0.3},
		"lowwind": {"lean": 24, "arm": 125, "arm2": 40},
		"slash_up": {"lean": -6, "arm": -60, "arm2": 120, "spread": 0.5},
		"thrust_wind": {"arm": 165, "arm2": 30},
		"thrust": {"arm": 5, "arm2": 150, "ext": 1.5},
		"crit_ready": {"lean": 6, "crouch": 3, "stance": 8, "arm": -40, "arm2": -140, "spread": 1.0, "burn": 0.6},
		"hurt": {"arm": 90, "arm2": 120, "spread": 0.3},
		"dodge": {"arm": 40, "arm2": 120, "spread": 0.7},
		"jump": {"arm": -40, "arm2": -130, "spread": 1.0},
		"plunge": {"lean": 34, "arm": 60, "arm2": 30, "spread": 0.9},
		"crit_dash": {"arm": 160, "arm2": 170, "spread": 0.8},
		"charge": {"arm": 20, "arm2": 160, "spread": 0.6},
		"through": {"arm": 10, "arm2": 170, "spread": 0.7},
		"fallen": {"arm": 110, "arm2": 150, "spread": 0.0},
	}


func behind() -> void:
	# the tail, and the far wing
	var s := sin(f.t * 2.2)
	var t0 := b(-waist + 0.6, 0.6)
	var t1 := t0 + Vector2(-4.0 - hf * 0.5, 4.0)
	var t2 := t1 + Vector2(-5.0, 1.0 + s)
	var t3 := t2 + Vector2(-2.4, -3.6 - s)
	ribbon([t0, t1, t2, t3], "skin2", 1.8, 0.9)
	poly([t3 + Vector2(-1.8, 0.8), t3 + Vector2(0.2, -3.0), t3 + Vector2(1.8, 0.8), t3 + Vector2(0.0, 0.0)], "horn")
	wing(b(-2.0, 7.6), true)


## A great bat wing from the shoulder blade: arm bone, four fingers, membrane scalloped
## between them. "spread" opens it out and up.
func wing(root: Vector2, rear: bool) -> void:
	var sp := float(p.get("spread", 0.0))
	var bt := sin(f.t * (12.0 if sp > 0.7 else 1.6)) * (0.16 if sp > 0.7 else 0.04)
	var a := lerpf(-108.0, -150.0, sp) + bt * 57.0 + (8.0 if rear else 0.0)
	var d := Vector2.from_angle(deg_to_rad(a))
	var L := lerpf(8.0, 12.0, sp)
	var wr := root + d * L
	var fs: Array[Vector2] = []
	for i in 4:
		fs.append(wr + d.rotated(0.4 - i * (0.55 + sp * 0.12)) * (7.0 + sp * 7.0 - i * 1.0))
	var bk := root + d.rotated(-2.0) * 5.0
	var mem: Variant = "wing2" if rear else "wing"
	var pts: Array = [root, wr, fs[0]]
	for i in 3:
		pts.append(wr.lerp((fs[i] + fs[i + 1]) * 0.5, 0.62))
		pts.append(fs[i + 1])
	pts.append(bk)
	poly(pts, mem)
	var bone: Variant = dk("skin2", 0.3) if rear else "skin2"
	ln(root, wr, bone, 1.5)
	for q in fs:
		ln(wr, q, bone, 0.8)
	poly([wr + Vector2(-0.6, 0.0), wr + Vector2(0.6, 0.0), wr + d * 2.2], "horn")


## Goat legs: a thick thigh, the shank bent back, a cloven hoof.
func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var q: Variant = "skin2" if rear else "skin"
	var hk := k + Vector2(-2.0, 3.0)
	ln(hip, k, q, leg_w + 0.6)
	ln(k, hk, q, leg_w - 0.4)
	ln(hk, ft + Vector2(0, -1.4), q, leg_w - 1.2)
	poly([ft + Vector2(-1.6, -1.8), ft + Vector2(1.4, -1.8), ft + Vector2(2.2, 0.3), ft + Vector2(-1.8, 0.3)], dk("horn", 0.1) if rear else "horn")
	dln(ft + Vector2(0.4, -1.2), ft + Vector2(0.6, 0.3), "horn2", 0.4)


## A loincloth of black hide, then the slab of a chest, the belly ridged.
func torso() -> void:
	poly([b(-waist, 1.0), b(waist, 1.0), b(waist + 0.6, -4.0), b(1.6, -3.0), b(0.4, -5.0), b(-1.0, -3.4), b(-waist - 0.6 - hf * 0.3, -4.4)], "loin")
	poly([b(-chest, 7.0), b(-chest + 1.2, 9.2), b(chest - 0.4, 9.4), b(chest + 0.8, 6.8), b(waist + 0.4, 0.4), b(waist - 0.6, -1.2), b(-waist + 0.6, -1.2), b(-waist, 0.4)], "skin")
	dln(b(1.0, 6.4), b(chest - 0.2, 6.8), "skin2", 0.7)
	for i in 3:
		dln(b(0.8, 4.2 - i * 1.5), b(waist - 0.4, 4.0 - i * 1.5), "skin2", 0.5)
	dln(b(-waist, 1.0), b(waist, 1.0), "belt", 1.0)


## The head: a heavy jaw, fangs, burning eyes under a brow, a pointed ear and two black
## horns curling up and forward.
func face() -> void:
	ln(b(0.6, 8.6), head, "skin", 3.4)
	dot(h(0, 0), 3.3, "skin")
	poly([h(0.6, -1.0), h(4.0, -0.2), h(4.4, 1.6), h(3.2, 3.2), h(0.4, 3.0)], "skin")
	dpoly([h(1.0, -1.8), h(4.2, -1.0), h(3.6, -0.2), h(1.2, -0.6)], "skin2")
	ddot(h(2.6, -0.4), 0.7, "eye")
	ddot(h(2.6, -0.4), 1.4, Color(1.0, 0.8, 0.2, 0.3))
	dpoly([h(2.0, 2.0), h(4.0, 1.8), h(3.6, 2.6), h(2.2, 2.8)], "mouth")
	dln(h(2.4, 2.0), h(2.6, 3.0), "fang", 0.5)
	dln(h(3.4, 1.9), h(3.4, 2.8), "fang", 0.5)
	poly([h(-1.0, -1.2), h(-5.2, -2.8), h(-2.0, 0.4)], "skin")
	ribbon([h(0.4, -2.6), h(-1.4, -5.0), h(-0.4, -7.4), h(2.0, -8.0), h(3.6, -6.8)], "horn", 2.0, 0.6)
	ribbon([h(-1.4, -2.4), h(-3.6, -4.4), h(-3.4, -6.6), h(-1.8, -7.4)], dk("horn", -0.15), 1.6, 0.5)


## The near wing goes between the head and the front arm.
func weapon() -> void:
	wing(b(0.0, 8.0), false)


## A great arm ending in long hooked claws, curved along the way the hand points.
func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var q: Variant = "skin2" if rear else "skin"
	var el := from.lerp(to, 0.5) + (to - from).orthogonal().normalized() * -0.8
	ln(from, el, q, arm_w + 0.4)
	ln(el, to, q, arm_w)
	dot(from, arm_w * 0.65, q)
	dot(to, 1.8, q)
	var d := (to - from).normalized()
	var burn := float(p.get("burn", 0.0))
	for i in 3:
		var base := to + d.orthogonal() * (i - 1) * 0.9
		var mid := base + d * 1.8 + d.orthogonal() * 0.3
		var tip := mid + d.rotated(0.6) * 1.6
		ln(base, mid, "claw", 0.7)
		ln(mid, tip, "claw", 0.5)
		if burn > 0.05 and not mono:
			dot(tip, 0.6 + burn * 0.8, Color(1.0, 0.5, 0.15, 0.5 * burn))
	if not rear:
		f._tip = tp(to + d * 3.4)
