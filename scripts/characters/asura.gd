extends "res://scripts/characters/manyarms.gd"
## An asura: a red-skinned warrior demigod with three faces (the calm one forward, a fierce
## one looking back) under a gold crown and a black topknot, six arms with gold armlets, a
## saffron dhoti and a teal sash, and a ring of fire behind his head. He fights with all six
## fists. "blaze" (0 to 1) flares the halo; "wrath" turns the front face fierce too.


func _init() -> void:
	arm_w = 2.3
	leg_w = 2.6
	waist = 2.6
	chest = 3.6
	arm_len = 6.4
	K = 1.12
	xlen = 1.15
	xw = 1.8
	top = 7.8
	drop = 2.6
	rest_near = [-35.0, 40.0]
	rest_far = [-150.0, 140.0]


func poses() -> Dictionary:
	return {
		"idle": {"lean": 4, "arm": 50, "arm2": 110, "fan": 1.0},
		"ready": {"lean": 10, "arm": 5, "arm2": -20, "fan": 0.8},
		"windup": {"fan": 0.6, "arm2": -40},
		"slash": {"fists": 0.5, "arm2": 150},
		"thrust": {"fists": 0.7, "arm2": 160},
		"crit_ready": {"fan": 1.0, "arm": -80, "arm2": -100, "blaze": 1.0, "wrath": true},
		"jump": {"hold": 0.4},
		"plunge": {"fists": 0.8, "arm": 80, "arm2": 70},
	}


## The ring of fire behind his head, the sash's tails, and the extra arms.
func behind() -> void:
	var bl := clampf(float(p.get("blaze", 0.0)), 0.0, 1.0)
	var c0 := h(-0.8, -1.4)
	var r := 6.8 + bl * 1.5
	if not mono:
		for i in 13:
			var a: float = PI * 0.8 + PI * 1.4 * i / 12.0  # an arc over the head, open below
			var q := c0 + Vector2(cos(a), sin(a)) * r
			var fl: float = 1.0 + sin(f.t * 9.0 + i * 1.7) * 0.4 + bl * 0.7
			dot(q, fl, "halo")
			dot(q + Vector2(cos(a), sin(a)) * fl * 0.7 + Vector2(0, -0.6), fl * 0.55, "halo2")
	ribbon([b(-waist + 0.4, 1.0), b(-waist - 2.0 - hf * 0.4, -2.0), b(-waist - 3.6 - hf * 0.8, -5.6 + sin(f.t * 3.0) * 0.6)], "sash", 1.6, 0.8)
	extra_arms(true)
	extra_arms(false)


## Bare legs under a saffron dhoti, bare feet, gold anklets.
func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var q: Variant = dk("pants", 0.2) if rear else "pants"
	ln(hip, k, q, leg_w + 1.0)
	ln(k, k.lerp(ft, 0.55), q, leg_w + 0.4)
	ln(k.lerp(ft, 0.5), ft + Vector2(0, -1.0), "skin2" if rear else "skin", leg_w - 0.6)
	ddot(ft + Vector2(0, -1.6), 0.9, "gold")
	shoe(k, ft, rear, "skin")


## A bare red chest, a gold collar, the teal sash knotted at the waist.
func torso() -> void:
	trunk("skin")
	dln(b(0.4, 6.6), b(chest - 0.4, 6.8), "skin2", 0.6)
	dln(b(1.0, 4.4), b(1.0, 1.6), "skin2", 0.5)
	dln(b(-chest + 1.0, 8.2), b(chest - 0.6, 8.0), "gold", 0.8)
	poly([b(-waist, 1.4), b(waist, 1.4), b(waist, -0.2), b(-waist, -0.2)], "sash")
	poly([b(waist - 0.6, 0.4), b(waist + 1.2, -3.0 - hf * 0.1), b(waist - 0.4, -3.2)], "sash")


## Three faces: the calm one forward, a fierce one turned back on the far side of the head
## (its brow, eye and fang show behind the ear), a gold crown, a black topknot.
func face() -> void:
	skull()
	# the face looking back: a jutting brow, a glaring eye, a fang
	poly([h(-2.4, -1.6), h(-4.4, -0.6), h(-4.0, 1.4), h(-2.6, 2.2)], "skin2")
	ddot(h(-3.4, -0.2), 0.6, "eye")
	dln(h(-3.0, -1.2), h(-4.2, -0.6), Color(0.1, 0.05, 0.05), 0.5)
	dln(h(-3.6, 1.6), h(-3.8, 2.4), "blade", 0.4)
	# the forward face
	if p.get("wrath", false):
		dln(h(1.0, -1.4), h(2.6, -0.8), Color(0.1, 0.05, 0.05), 0.6)
		ddot(h(1.9, -0.4), 0.6, "eye")
		dln(h(1.8, 1.6), h(2.8, 1.6), Color(0.3, 0.05, 0.05), 0.6)
	else:
		dln(h(1.4, -0.6), h(2.4, -0.6), Color(0.1, 0.05, 0.05), 0.5)
		ddot(h(2.0, 1.6), 0.4, Color(0.4, 0.1, 0.1))
	ddot(h(0.2, -1.6), 0.5, "gold")  # the mark on the brow
	# the crown and the topknot
	poly([h(-2.8, -2.2), h(2.6, -2.2), h(2.8, -3.2), h(1.6, -3.0), h(0.8, -4.6), h(0.0, -3.0), h(-1.0, -4.6), h(-1.6, -3.0), h(-2.8, -3.4)], "gold")
	dot(h(-0.6, -5.4), 1.6, "hair")
	ddot(h(-0.6, -4.4), 0.6, "gold")


## His own arms, with gold armlets.
func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	super(from, to, rear)
	ddot(to - (to - from).normalized() * 1.4, arm_w * 0.4, "gold")


## The extra arms: gold at the wrist.
func extra_arm(root: Vector2, to: Vector2, rear: bool, i: int) -> void:
	super(root, to, rear, i)
	ddot(to - (to - root).normalized() * 1.4, 0.8, "gold")
