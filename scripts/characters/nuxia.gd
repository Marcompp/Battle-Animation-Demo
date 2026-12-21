extends "res://scripts/characters/character.gd"
## A nuxia, a lady of the rivers and lakes: white robes edged in red, long sleeves, and a
## wide bamboo hat with a gauze veil round the back of it. A slim straight jian with a
## red tassel. "nohat" takes the hat off (it is in the air).


func _init() -> void:
	arm_w = 2.2
	waist = 2.1
	chest = 2.7
	arm2_rest = 165


func poses() -> Dictionary:
	return {
		"idle": {"lean": 0, "crouch": 0, "stance": 4, "arm": 70, "arm2": 110, "sword": 128},
		"ready": {"lean": 2, "crouch": 3, "stance": 9, "arm": 14, "arm2": -140, "sword": -12},
		"run": {"lean": 26, "arm": 120, "sword": 172, "arm2": 160},
		"run2": {"lean": 24, "arm": 115, "sword": 178, "arm2": 170},
		"windup": {"lean": -10, "crouch": 2, "arm": -128, "sword": -165, "arm2": 0},
		"slash": {"lean": 22, "arm": 28, "sword": 36, "arm2": -160},
		"slash_up": {"lean": -8, "arm": -44, "sword": -58, "arm2": 150},
		"thrust_wind": {"arm": 170, "arm2": -6},
		"thrust": {"lean": 22, "stance": 14, "arm": 2, "sword": 0, "arm2": -165},
		"crit_ready": {"lean": -4, "crouch": 0, "stance": 2, "arm": -38, "arm2": 170, "sword": -80, "kick": 0.45, "kang": 30.0},
		"jump": {"lean": -6, "arm": -30, "sword": -40, "arm2": 160, "kick": 0.4, "kang": 40.0},
		"hurt": {"arm": 66, "sword": 24, "arm2": 150},
		"fallen": {"arm": 80, "sword": 10, "arm2": 160},
	}


func behind() -> void:
	# long hair down the back, and a sash that is always blowing
	var s := sin(f.t * 2.0) * 0.7
	var r := h(-2.2, 0.4)
	ribbon([r, r + Vector2(-1.4 - hf * 0.6, 4.4), r + Vector2(-1.8 - hf * 1.3 + s * 0.5, 9.0 - hf * 0.6), r + Vector2(-1.6 - hf * 1.8 + s, 12.6 - hf)], "hair", 3.0, 1.4)
	var w := b(-1.8, 1.0)
	ribbon([w, w + Vector2(-3.6 - hf * 0.6, 2.4 + s), w + Vector2(-7.0 - hf * 1.2, 3.4 - s), w + Vector2(-10.0 - hf * 1.6, 6.4 + s - hf)], "band", 1.6, 1.0)


func torso() -> void:
	skirt("tunic2", 2.2)
	trunk("tunic")
	poly([b(-2.2, 1.2), b(2.2, 1.2), hip + Vector2(3.0, 5.6), hip + Vector2(0.6, 4.6), hip + Vector2(-3.4 - hf * 0.5, 6.6)], "tunic")
	dln(b(0.0, 8.6), b(1.8, 4.6), "band", 0.9)
	dln(b(2.4, 8.2), b(0.8, 5.8), "band", 0.9)
	ln(b(-2.3, 1.6), b(2.3, 1.6), "band", 2.0)
	ln(b(1.0, 1.0), hip + Vector2(1.8 - hf * 0.5, 5.4), "band", 1.0)


func face() -> void:
	skull()
	poly([h(-3.4, 1.8), h(-3.5, -1.4), h(-1.6, -3.7), h(1.4, -3.7), h(3.2, -2.0), h(2.4, -0.9), h(0.4, -1.6), h(-1.0, 0.0), h(-1.4, 2.4)], "hair")
	eye()
	dln(h(2.2, 1.7), h(2.9, 1.6), "band", 0.8)
	if p.get("nohat", false):
		ln(h(-1.4, -3.6), h(-1.6, -5.2), "hair", 2.4)
		dln(h(-3.2, -4.6), h(0.4, -4.4), "gold", 0.8)
	else:
		hat()


## The hat, its gauze hanging behind.
func hat() -> void:
	var s := sin(f.t * 2.6) * 0.5
	dpoly([h(-6.8, -2.0), h(-1.2, -2.0), h(-1.6, 3.4), h(-5.6 - hf * 0.7 + s, 6.2 - hf * 0.4), h(-7.6 - hf * 0.9, 4.0)], Color(1.0, 1.0, 1.0, 0.32))
	poly([h(-7.6, -1.6), h(-0.4, -6.4), h(0.6, -6.4), h(7.2, -2.4), h(6.8, -1.6), h(-7.0, -0.9)], "straw")
	dln(h(-6.8, -1.6), h(6.6, -2.2), "straw2", 0.8)
	dln(h(0.0, -6.0), h(-3.4, -1.9), "straw2", 0.6)
	dln(h(0.2, -6.0), h(2.8, -2.2), "straw2", 0.6)


func weapon() -> void:
	var n := Vector2(sw.y, -sw.x)
	var s := sin(f.t * 5.0) * 0.8
	ln(hand - sw * 3.0, hand + sw * 1.0, "grip", 1.3)
	ribbon([hand - sw * 3.0, hand - sw * 4.4 + Vector2(-hf * 0.5, 1.6), hand - sw * 4.8 + Vector2(-hf + s, 4.4)], "band", 1.0, 1.4)
	ln(hand + sw * 1.2 - n * 1.6, hand + sw * 1.2 + n * 1.6, "gold", 1.0)
	f._tip = f._tp(blade(hand + sw * 1.4, sw, 15.5, 1.3))


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	# sleeves that widen to the wrist and hang
	var v := (to - from).normalized()
	var n := Vector2(v.y, -v.x)
	var s := sin(f.t * 3.0 + (1.0 if rear else 0.0)) * 0.5
	var cuff := from.lerp(to, 0.85)
	var low := cuff - n * 1.2 + Vector2(-0.6 - hf * 0.4 + s, 3.8)
	poly([from + n * 1.2, cuff + n * 1.2, low, from.lerp(to, 0.45) - n * 1.6, from - n * 1.2], "arm2" if rear else "arm")
	dln(cuff + n * 1.2, low, "band", 0.8)
	dot(to, 1.3, dk("skin", 0.1) if rear else "skin")
