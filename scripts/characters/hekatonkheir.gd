extends "res://scripts/characters/manyarms.gd"
## A hekatonkheir: a titan as tall as an ogre, slate-blue, with six pairs of arms fanned out
## from his shoulders, burning orange eyes in a craggy face, a wild dark mane and beard,
## and the broken iron cuffs of the prison he was chained in. He fights with all his fists.


func _init() -> void:
	arm_w = 2.8
	leg_w = 3.4
	waist = 3.4
	chest = 4.6
	arm_len = 7.0
	hefty = true
	tall = 10.0
	shadow = 12.0
	K = 1.55
	drop = 1.0
	rest_near = [-50.0, -18.0, 14.0, 46.0, 78.0]
	top = 8.0
	xlen = 1.35
	xw = 2.1
	rest_far = [-130.0, -162.0, 166.0, 134.0, 102.0]


func poses() -> Dictionary:
	return {
		"idle": {"lean": 6, "fan": 0.8, "arm": 55, "arm2": 120},
		"ready": {"lean": 12, "fan": 0.6, "arm": 15, "arm2": 40},
		"run": {"fan": 0.3, "arm2": 160}, "run2": {"fan": 0.3, "arm2": 150},
		"windup": {"fan": 0.4, "arm2": -40},
		"slash": {"fists": 0.6, "arm2": 150},
		"thrust": {"fists": 0.8, "arm2": 160, "ext": 1.0},
		"thrust_wind": {"fan": 0.2, "arm2": 120},
		"lowwind": {"fan": 0.5, "arm2": 100},
		"slash_up": {"fists": 0.4, "arm2": 120},
		"crit_ready": {"lean": 2, "fan": 1.0, "arm": -70, "arm2": -110},
		"hurt": {"fan": 0.9, "arm2": 130},
		"dodge": {"fan": 0.7, "arm2": 120},
		"jump": {"hold": 0.6, "arm": -80, "arm2": -100},
		"plunge": {"fists": 0.7, "arm": 70, "arm2": 60},
		"fallen": {"fan": 1.0, "arm": 120, "arm2": 160},
	}


func behind() -> void:
	# the mane down his back, then the far arms
	ribbon([h(-1.6, -1.8), h(-4.8 - hf * 0.4, 1.4), h(-5.6 - hf * 0.6, 5.6)], "hair", 3.6, 1.8)
	extra_arms(true)
	extra_arms(false)


## Thick legs, bare feet broad as stones.
func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var q: Variant = "skin2" if rear else "skin"
	ln(hip, k, q, leg_w + 0.6)
	ln(k, ft + Vector2(0, -1.2), q, leg_w)
	poly([ft + Vector2(-2.0, -2.2), ft + Vector2(1.6, -2.2), ft + Vector2(3.4, -0.6), ft + Vector2(3.4, 0.3), ft + Vector2(-2.2, 0.3)], q)


## A loincloth on a rope, the barrel of a chest, rock-hard and seamed.
func torso() -> void:
	poly([b(-waist, 1.0), b(waist, 1.0), b(waist + 0.8, -4.6), b(1.0, -3.6), b(-1.0, -4.8), b(-waist - 0.8 - hf * 0.3, -4.4)], "loin")
	poly([b(-chest, 7.0), b(-chest + 1.0, 9.4), b(chest - 0.4, 9.6), b(chest + 0.6, 6.8), b(waist + 0.4, 0.4), b(waist - 0.6, -1.2), b(-waist + 0.6, -1.2), b(-waist, 0.4)], "skin")
	dln(b(0.6, 7.0), b(chest - 0.2, 7.2), "skin2", 0.7)
	dln(b(1.4, 5.0), b(1.2, 1.0), "skin2", 0.6)
	dln(b(-waist, 1.0), b(waist, 1.0), "belt", 1.0)


## A craggy face, burning eyes under a heavy brow, a beard like a rockslide.
func face() -> void:
	ln(b(0.6, 8.6), head, "skin", 3.2)
	dot(h(0, 0), 3.3, "skin")
	poly([h(-3.0, -2.4), h(0.0, -4.0), h(2.6, -3.4), h(1.0, -2.4), h(-1.4, -1.8)], "hair")
	poly([h(0.6, -1.0), h(3.8, -0.4), h(3.6, 1.4), h(0.8, 1.2)], "skin")
	dpoly([h(0.8, -1.8), h(3.6, -1.2), h(3.4, -0.6), h(1.0, -0.8)], "skin2")
	ddot(h(2.4, -0.4), 0.7, "eye")
	ddot(h(2.4, -0.4), 1.3, Color(1.0, 0.6, 0.15, 0.35))
	poly([h(-0.8, 0.6), h(3.6, 1.2), h(3.0, 3.8), h(1.0, 5.4 + hf * 0.1), h(-0.6, 3.6)], "hair")
	dln(h(1.6, 1.8), h(3.0, 1.6), dk("hair", -0.3), 0.4)


## His own arms: the front one ends in a broken iron cuff and a dangling link of chain.
func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var q: Variant = "arm2" if rear else "arm"
	var el := from.lerp(to, 0.5) + (to - from).orthogonal().normalized() * -0.6
	ln(from, el, q, arm_w + 0.6)
	ln(el, to, q, arm_w + 0.2)
	dot(from, arm_w * 0.7, q)
	dot(to, 2.0, dk("skin", 0.15) if rear else "skin")
	var d := (to - from).normalized()
	var cuff := to - d * 1.6
	ln(cuff - d * 0.9, cuff + d * 0.6, "iron2" if rear else "iron", arm_w + 1.0)
	if not rear:
		dln(cuff, cuff + Vector2(-0.6, 2.4 + sin(f.t * 3.0) * 0.3), "iron2", 0.7)
		ddot(cuff + Vector2(-0.6, 2.8), 0.6, "iron2")


## The extra arms: bare, a little slimmer than his own, a cuff on every wrist.
func extra_arm(root: Vector2, to: Vector2, rear: bool, i: int) -> void:
	super(root, to, rear, i)
	var d := (to - root).normalized()
	dln(to - d * 2.0, to - d * 1.0, "iron2" if rear else "iron", arm_w)
