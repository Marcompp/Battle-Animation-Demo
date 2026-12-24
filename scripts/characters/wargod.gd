extends "res://scripts/characters/manyarms.gd"
## The god of combat: tall and bearded, a gold laurel crown, a gold breastplate over a white
## chiton, and the signs of a god from east and west together: a crimson hagoromo floating
## in a loop over his shoulders, and a second pair of arms, golden light, raised behind him.
## He fights with a spear made of lightning. "ghost" (0 to 1) brightens the arms of light.


func _init() -> void:
	arm_w = 2.4
	leg_w = 2.7
	waist = 2.8
	chest = 3.6
	arm_len = 6.4
	K = 1.2
	xw = 1.6
	top = 7.4
	rest_near = [-60.0]
	rest_far = [-125.0]


func poses() -> Dictionary:
	return {
		"idle": {"lean": 2, "crouch": 1, "stance": 4, "arm": 60, "sword": -66, "fan": 1.0},
		"ready": {"lean": 10, "crouch": 3, "stance": 8, "arm": 140, "sword": -8, "fan": 1.0},
		"run": {"arm": 130, "sword": -5, "fan": 0.6}, "run2": {"arm": 125, "sword": -3, "fan": 0.6},
		"crit_ready": {"arm": -70, "sword": -95, "fan": 1.0, "ghost": 1.0},
		"windup": {"fan": 0.9},
		"thrust": {"ext": 1.0},
	}


func _skeleton() -> void:
	super()
	both_hands(-8.0, 3.0)


## The hagoromo's loop over his head and its tails, his hair, and the arms of light.
func behind() -> void:
	var s := sin(f.t * 1.8)
	var l0 := b(-chest + 0.6, 7.6)
	var l1 := b(chest - 0.6, 8.0)
	var loop: Array = [l1]
	for i in 7:
		var a := PI * i / 6.0
		loop.append(head + Vector2(cos(a) * 7.0 - hf * 0.3 * (1.0 - cos(a)) * 0.5, -sin(a) * 5.0 - 2.0 + s * 0.4))
	loop.append(l0)
	ribbon(loop, "sash", 1.4, 1.4)
	ribbon([l0, l0 + Vector2(-3.0 - hf * 0.5, 4.0), l0 + Vector2(-5.4 - hf, 8.6 + s), l0 + Vector2(-8.0 - hf * 1.4, 11.0 + s * 1.4)], "sash2", 1.4, 0.8)
	ribbon([h(-1.4, -1.6), h(-3.6 - hf * 0.3, 1.0), h(-3.6 - hf * 0.5, 4.2)], "hair", 3.0, 1.8)
	extra_arms(true)
	extra_arms(false)


## Gold greaves and sandals.
func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var q: Variant = dk("skin", 0.15) if rear else "skin"
	ln(hip, k, q, leg_w + 0.2)
	ln(k, ft + Vector2(0, -1.0), dk("gold", 0.25) if rear else "gold", leg_w)
	shoe(k, ft, rear, "boots")


## A white chiton to the knee, strips of gold pteruges over it, the gold breastplate.
func torso() -> void:
	poly([b(-waist - 0.4, 1.0), b(waist + 0.4, 1.0), b(waist + 1.8, -4.4), b(-waist - 1.6 - hf * 0.3, -4.6)], "tunic")
	for i in 4:
		var x := -waist + 0.4 + i * 1.7
		poly([b(x - 0.6, 0.8), b(x + 0.6, 0.8), b(x + 0.8 + i * 0.2, -3.0), b(x - 0.4 + i * 0.2, -3.0)], "coat" if i % 2 == 0 else "tunic2")
	trunk("coat")
	dln(b(0.6, 6.4), b(chest - 0.4, 6.8), dk("coat", 0.3), 0.6)
	dln(b(1.0, 4.6), b(1.0, 1.4), dk("coat", 0.3), 0.5)
	dln(b(-waist, 1.0), b(waist, 1.0), "band", 1.0)


## A bearded face under a gold laurel crown.
func face() -> void:
	skull()
	poly([h(-3.0, -1.0), h(-1.0, -3.4), h(2.4, -3.2), h(2.8, -1.8), h(-0.6, -1.8), h(-2.2, 0.6)], "hair")
	eye()
	dln(h(0.8, -1.4), h(2.6, -1.2), dk("hair", 0.2), 0.5)
	poly([h(-0.6, 0.4), h(2.6, 0.8), h(3.2, 1.6), h(2.2, 4.8 + hf * 0.1), h(0.6, 4.6), h(-0.8, 2.4)], "hair")
	dln(h(2.0, 1.4), h(3.0, 1.5), dk("skin", 0.3), 0.4)
	# the laurel: a band of gold leaves round the brow
	for i in 5:
		var at := h(-2.4 + i * 1.2, -2.6 + absf(i - 2.0) * 0.25)
		poly([at + Vector2(-0.8, 0.2), at + Vector2(0.2, -1.0), at + Vector2(0.8, 0.2)], "laurel")
	dln(h(-2.8, -2.2), h(2.6, -2.3), dk("laurel", 0.3), 0.5)


## The lightning spear: a crackling bolt for a shaft, a head of white fire.
func weapon() -> void:
	var n := Vector2(sw.y, -sw.x)
	var b0 := hand - sw * 11.0
	var tip := hand + sw * 13.0
	var pts: Array = []
	for i in 9:
		var k := i / 8.0
		var j := sin(f.t * 40.0 + i * 2.3) * 0.7 if i > 0 and i < 8 else 0.0
		pts.append(b0.lerp(tip, k) + n * j)
	if not mono:
		for i in 8:
			ln(pts[i], pts[i + 1], Color(0.55, 0.8, 1.0, 0.35), 2.6)
	for i in 8:
		ln(pts[i], pts[i + 1], "bolt", 1.2)
		dln(pts[i], pts[i + 1], Color.WHITE, 0.5)
	poly([tip + n * 1.6, tip + sw * 2.0 + n * 0.6, tip + sw * 6.5, tip + sw * 2.0 - n * 0.6, tip - n * 1.6, tip + sw * 1.0], "blade")
	dln(tip + sw * 0.6, tip + sw * 5.6, "blade_hi", 0.6)
	poly([b0 - n * 1.0, b0 - sw * 2.4, b0 + n * 1.0], "bolt")
	f._tip = tp(tip + sw * 6.5)


## The arms of light: open hands, raised.
func extra_arm(root: Vector2, to: Vector2, rear: bool, _i: int) -> void:
	var g := clampf(float(p.get("ghost", 0.0)), 0.0, 1.0)
	var c0: Color = f.pal["ghost"]
	c0.a = (0.55 if rear else 0.75) + g * 0.25
	var el := root.lerp(to, 0.5) + (to - root).orthogonal().normalized() * 0.6
	if not mono:
		ln(root, el, Color(1.0, 0.9, 0.5, 0.25 + g * 0.2), xw + 1.4)
		ln(el, to, Color(1.0, 0.9, 0.5, 0.25 + g * 0.2), xw + 1.2)
		ln(root, el, c0, xw)
		ln(el, to, c0, xw - 0.2)
		var d := (to - root).normalized()
		for k in 3:
			ln(to, to + d.rotated(-0.5 + k * 0.5) * 1.8, c0, 0.6)
