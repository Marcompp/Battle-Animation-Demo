extends "res://scripts/characters/character.gd"
## A gargoyle: a hunched brute of grey stone, cracked and mossy, with curling horns,
## pointed ears, glowing ember eyes, leathery bat wings, a long tail with a barbed tip,
## clawed feet and a ragged loincloth. It fights with a heavy spear of dark iron.
## "spread" (0 to 1) opens the wings wide; "noweapon" leaves the hands empty.


func _init() -> void:
	arm_w = 2.8
	leg_w = 3.0
	waist = 2.9
	chest = 3.8
	arm_len = 6.4


func poses() -> Dictionary:
	return {
		"idle": {"lean": 16, "crouch": 3, "stance": 6, "arm": 75, "sword": -80, "arm2": 100},
		"ready": {"lean": 20, "crouch": 4, "stance": 8, "arm": 140, "sword": -8},
		"run": {"lean": 34, "spread": 0.4},
		"run2": {"lean": 32, "spread": 0.4},
		"crit_ready": {"lean": 6, "crouch": 2, "stance": 6, "arm": -40, "sword": -84, "arm2": 70, "spread": 1.0},
		"jump": {"lean": 4, "arm": -30, "sword": -60, "spread": 1.0},
		"plunge": {"lean": 30, "arm": 60, "sword": 80, "spread": 0.8},
		"dodge": {"spread": 0.5},
		"hurt": {"spread": 0.3},
	}


func _skeleton() -> void:
	super()
	both_hands(-9.0, 2.0)


func behind() -> void:
	# the tail, curling behind, and the far wing
	var s := sin(f.t * 2.0)
	var t0 := b(-waist + 0.4, 0.4)
	var t1 := t0 + Vector2(-4.0 - hf * 0.4, 3.4)
	var t2 := t1 + Vector2(-4.2, 0.4 + s * 0.8)
	var t3 := t2 + Vector2(-2.4, -3.0 - s)
	ribbon([t0, t1, t2, t3], dk("skin", 0.15), 1.8, 0.8)
	poly([t3 + Vector2(-1.4, 0.6), t3 + Vector2(0.2, -2.6), t3 + Vector2(1.4, 0.6)], dk("skin", 0.15))
	wing(b(-1.6, 7.4), true)


## A bat wing of stone-grey leather from the shoulder: an arm bone to the wrist, three
## fingers fanning out, the membrane scalloped between them. "spread" opens it.
func wing(root: Vector2, rear: bool) -> void:
	var sp := float(p.get("spread", 0.0))
	var bt := sin(f.t * (14.0 if sp > 0.7 else 1.6)) * (0.18 if sp > 0.7 else 0.04)
	var a := lerpf(-112.0, -150.0, sp) + bt * 57.0 + (6.0 if rear else 0.0)
	var d := Vector2.from_angle(deg_to_rad(a))
	var L := lerpf(7.0, 11.0, sp)
	var wr := root + d * L
	var f1 := wr + d.rotated(0.35) * (5.0 + sp * 6.0)
	var f2 := wr + d.rotated(-0.5 - sp * 0.2) * (5.0 + sp * 5.0)
	var f3 := wr + d.rotated(-1.3 - sp * 0.3) * (4.0 + sp * 4.0)
	var bk := root + d.rotated(-1.9) * 4.0
	var mem: Variant = dk("membrane", 0.25) if rear else "membrane"
	var bone: Variant = dk("skin", 0.3) if rear else dk("skin", 0.1)
	poly([root, wr, f1, wr.lerp((f1 + f2) * 0.5, 0.6), f2, wr.lerp((f2 + f3) * 0.5, 0.6), f3, bk], mem)
	ln(root, wr, bone, 1.4)
	ln(wr, f1, bone, 0.9)
	ln(wr, f2, bone, 0.8)
	ln(wr, f3, bone, 0.7)
	ddot(wr, 0.9, "claw")


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	# thick digitigrade legs of stone, clawed feet
	var q: Variant = dk("skin", 0.2) if rear else "skin"
	var hk := k + Vector2(-1.4, 2.6)
	ln(hip, k, q, leg_w + 0.4)
	ln(k, hk, q, leg_w - 0.4)
	ln(hk, ft + Vector2(0, -0.8), q, leg_w - 0.9)
	for v: Vector2 in [Vector2(2.8, 0.3), Vector2(1.6, 0.4), Vector2(-1.2, 0.3)]:
		ln(ft + Vector2(0, -0.6), ft + v, q, 0.9)
		dln(ft + v, ft + v + Vector2(signf(v.x) * 0.7, 0.3), "claw", 0.7)


func torso() -> void:
	# the ragged loincloth, then the barrel chest of stone, cracked
	poly([b(-waist, 1.0), b(waist, 1.0), b(waist + 0.4, -3.6), b(1.2, -2.8), b(0.2, -4.2), b(-1.0, -3.0), b(-waist - 0.4 - hf * 0.3, -3.8)], "tunic")
	poly([b(-chest, 7.2), b(-chest + 1.0, 9.0), b(chest - 0.6, 9.2), b(chest + 0.4, 7.0), b(waist + 0.2, 0.0), b(waist - 0.6, -1.2), b(-waist + 0.6, -1.2), b(-waist, 0.0)], "skin")
	dpoly([b(chest - 1.2, 8.0), b(chest - 0.2, 6.6), b(waist - 0.2, 1.4), b(0.6, 2.0), b(0.4, 6.6)], "skin_hi")
	dln(b(-0.6, 6.8), b(1.2, 4.4), "crack", 0.5)
	dln(b(1.2, 4.4), b(0.4, 2.6), "crack", 0.5)
	dln(b(-2.4, 3.4), b(-1.2, 2.0), "crack", 0.5)
	ddot(b(-2.6, 7.6), 0.9, "moss")
	ddot(b(-1.8, 8.2), 0.6, "moss")
	dln(b(-waist, 1.0), b(waist, 1.0), "belt", 0.9)


func face() -> void:
	# a heavy brow, a snout with tusks, horns curling back, a pointed ear
	ln(b(0.6, 8.4), head, "skin", 3.0)
	dot(h(0, 0), 3.3, "skin")
	poly([h(1.4, -0.6), h(4.8, 0.2), h(5.0, 1.8), h(3.6, 2.8), h(1.0, 2.6)], "skin")
	dpoly([h(1.2, -1.6), h(4.2, -1.0), h(3.6, -0.2), h(1.4, -0.4)], dk("skin", 0.25))
	ddot(h(2.6, -0.5), 0.7, "eye")
	ddot(h(2.6, -0.5), 1.2, Color(1.0, 0.5, 0.2, 0.3))
	dln(h(4.2, 0.6), h(4.8, 0.8), "crack", 0.5)
	ln(h(3.2, 2.4), h(3.6, 0.8), "claw", 0.6)  # a tusk
	dln(h(1.6, 2.2), h(4.4, 2.0), dk("skin", 0.4), 0.5)
	poly([h(-1.0, -1.6), h(-6.0, -3.2), h(-2.2, 0.2)], "skin")  # the ear
	var hk: Variant = "horn"
	ribbon([h(-0.4, -2.8), h(-2.2, -5.0), h(-4.6, -5.2), h(-5.6, -3.4)], hk, 1.8, 0.7)
	ribbon([h(1.2, -2.8), h(0.4, -5.2), h(-1.2, -6.4)], hk, 1.4, 0.6)


## The heavy spear: a thick iron-shod shaft and a broad, barbed head.
func weapon() -> void:
	wing(b(0.2, 7.8), false)
	if p.get("noweapon", false):
		return
	var n := Vector2(sw.y, -sw.x)
	var tip := hand + sw * 14.0
	ln(hand - sw * 11.0, tip, "grip", 1.4)
	ln(hand - sw * 11.0, hand - sw * 9.0, "iron", 1.8)
	poly([tip + n * 1.8, tip + sw * 3.0 + n * 1.0, tip + sw * 7.0, tip + sw * 3.0 - n * 1.0, tip - n * 1.8, tip + sw * 1.2], "blade")
	dln(tip + sw * 0.6, tip + sw * 6.0, "blade_hi", 0.5)
	f._tip = f._tp(tip + sw * 7.0)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var q: Variant = dk("skin", 0.2) if rear else "skin"
	ln(from, to, q, arm_w)
	dot(from, arm_w * 0.6, q)
	dot(to, 1.6, q)
	dln(to, to + Vector2(1.2, 0.8), "claw", 0.5)

