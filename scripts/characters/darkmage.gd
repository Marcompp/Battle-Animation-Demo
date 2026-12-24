extends "res://scripts/characters/character.gd"
## A dark mage: the mage's hooded robe (Serin's) in wine red and black, silver hair spilling out
## of the hood, violet eyes alight in its shadow, and a black tome that nobody holds: it floats
## over her front hand. "open" (0 to 1) opens the book.


func _init() -> void:
	arm_w = 2.2
	waist = 2.4
	chest = 3.0
	arm2_rest = 100


func poses() -> Dictionary:
	return {
		"idle": {"lean": 0, "crouch": 0, "stance": 3, "arm": 34, "sword": 0, "arm2": 96},
		"ready": {"lean": 3, "crouch": 1, "stance": 5, "arm": 18, "sword": 0, "arm2": 120},
		"cast": {"lean": -4, "crouch": 1, "stance": 6, "arm": 4, "sword": 0, "arm2": -130, "open": 1.0},
		"cast_up": {"lean": 10, "crouch": 2, "stance": 8, "arm": 24, "sword": 0, "arm2": -20, "ext2": 3.0, "open": 1.0},
		"crit_ready": {"lean": -6, "crouch": 0, "stance": 4, "arm": 20, "sword": 0, "arm2": -120, "open": 1.0, "hair": 3},
		"windup": {"lean": -10, "crouch": 1, "stance": 7, "arm": 40, "sword": 0, "arm2": -130, "open": 1.0},
		"slash": {"lean": 16, "crouch": 3, "stance": 10, "arm": 30, "sword": 0, "arm2": 10, "ext2": 3.0},
		"thrust": {"lean": 14, "crouch": 2, "stance": 10, "arm": 20, "sword": 0, "arm2": -4, "ext2": 3.0},
		"run": {"lean": 16, "arm": 40, "sword": 0, "arm2": 150, "hair": 4},
		"run2": {"lean": 15, "arm": 46, "sword": 0, "arm2": 140, "hair": 5},
		"jump": {"arm": 20, "sword": 0, "arm2": -120},
		"dodge": {"lean": -18, "arm": 40, "sword": 0, "arm2": 150, "hair": 4},
		"hurt": {"lean": -16, "arm": 60, "sword": 0, "arm2": 150},
		"fallen": {"arm": 80, "sword": 0, "arm2": 160, "shut": true},
	}


func _skeleton() -> void:
	super()
	back += (back - (sh - fwd * 0.5)).normalized() * float(p.get("ext2", 0.0))


func behind() -> void:
	# a short cape with a ragged hem
	var s := sin(f.t * 2.0) * 0.5
	poly([b(-1.0, 8.6), b(-chest - 0.6, 7.4), hip + Vector2(-5.0 - hf * 0.6, -1.0), hip + Vector2(-6.8 - hf * 1.2, 5.0 + s), hip + Vector2(-4.6 - hf, 3.4), hip + Vector2(-3.8 - hf * 0.8, 6.4 - s), hip + Vector2(-1.4, 2.0)], "coat")


func torso() -> void:
	skirt("tunic", 0.8)
	# the black panel down the front, and a violet hem
	var x1 := maxf(bf.x, minf(ff.x, 13.0)) + 1.6
	dpoly([b(0.4, 1.0), b(waist, 1.0), Vector2(x1, -1.2), Vector2(x1 - 4.0, -1.0)], "tunic2")
	dln(Vector2(x1 - 4.0, -1.0), b(0.4, 1.0), "trim", 0.6)
	trunk("tunic")
	dpoly([b(0.6, 8.0), b(chest - 0.2, 7.2), b(waist, 1.0), b(0.6, 1.0)], "tunic2")
	ln(b(-waist, 1.0), b(waist, 1.0), "trim", 1.0)
	ddot(b(1.4, 1.0), 0.8, "glow")
	poly([b(-chest - 0.8, 7.0), b(-1.6, 9.4), b(1.8, 9.4), b(chest + 0.6, 7.2), b(0.8, 6.0)], "coat")


func face() -> void:
	# the hood, its peak thrown back, and the dark inside it
	poly([h(-3.6, 3.8), h(-4.4, -0.6), h(-6.6 - hf * 0.3, -4.4), h(-2.2, -4.8), h(1.6, -4.8), h(4.0, -2.4), h(3.8, 0.6), h(3.0, 3.6)], "coat")
	dpoly([h(-0.4, 3.2), h(-0.8, -1.6), h(1.4, -3.4), h(3.4, -1.8), h(3.4, 0.8), h(2.4, 3.2)], "shade")
	dpoly([h(0.2, 0.7), h(3.2, 0.5), h(3.0, 2.0), h(2.0, 3.4), h(0.6, 2.8)], "skin")
	dln(h(1.8, 2.0), h(2.6, 1.9), "lip", 0.7)
	dln(h(0.6, -0.6), h(1.6, -0.3), "eye", 1.0)
	dln(h(2.4, -0.3), h(3.2, -0.6), "eye", 1.0)
	# a lock of hair out of the hood, over the shoulder
	var s := sin(f.t * 2.0) * 0.4
	ribbon([h(-0.6, 1.8), h(-0.8 - hf * 0.1, 5.4), h(-0.2 - hf * 0.4 + s, 9.6)], "hair", 1.6, 0.9)


## The book: it hangs in the air over the hand, leaves turning when it is open.
func weapon() -> void:
	if p.get("shut", false):
		var q := Vector2(hip.x + 7.0, -1.2)
		poly([q + Vector2(-3.4, -1.0), q + Vector2(3.4, -1.0), q + Vector2(3.4, 1.0), q + Vector2(-3.4, 1.0)], "book")
		f._tip = f._tp(q)
		return
	var c0 := hand + Vector2(1.6, -4.2 + sin(f.t * 2.4) * 0.6)
	var o := clampf(float(p.get("open", 0.0)), 0.0, 1.0)
	if not mono:
		dot(c0, 4.6 + o * 1.8, Color(f.pal["glow"], 0.16 + o * 0.16))
	if o < 0.3:
		poly([c0 + Vector2(-1.8, -2.8), c0 + Vector2(1.9, -2.4), c0 + Vector2(1.9, 2.8), c0 + Vector2(-1.8, 2.4)], "book")
		dln(c0 + Vector2(1.9, -2.0), c0 + Vector2(1.9, 2.4), "page", 0.7)
		ddot(c0, 0.8, "glow")
	else:
		var w := 4.2 * o
		poly([c0 + Vector2(-w, -2.6), c0 + Vector2(0, -1.6), c0 + Vector2(w, -2.6), c0 + Vector2(w, 2.2), c0 + Vector2(0, 3.2), c0 + Vector2(-w, 2.2)], "book")
		dpoly([c0 + Vector2(-w + 0.6, -2.4), c0 + Vector2(0, -1.4), c0 + Vector2(w - 0.6, -2.4), c0 + Vector2(w - 0.6, 1.4), c0 + Vector2(0, 2.3), c0 + Vector2(-w + 0.6, 1.4)], "page")
		dln(c0 + Vector2(0, -1.4), c0 + Vector2(0, 2.3), "book", 0.5)
		var turn := fmod(f.t * 1.6, 1.0)
		dln(c0 + Vector2(0, -1.4), c0 + Vector2(lerpf(w, -w, turn), -2.4 - sin(turn * PI) * 2.6), "glow", 0.7)
	f._tip = f._tp(c0)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var v := (to - from).normalized()
	var n := Vector2(v.y, -v.x)
	poly([from + n * 1.2, to - v * 1.0 + n * 1.1, to - v * 0.4 - n * 3.0, from - n * 1.2], dk("tunic", 0.2) if rear else "tunic")
	dln(to - v * 1.0 + n * 1.0, to - v * 0.4 - n * 2.8, "trim", 0.7)
	dot(to, 1.3, dk("skin", 0.15) if rear else "skin")
	if rear and float(p.get("open", 0.0)) > 0.5:
		ddot(to + v * 1.4, 1.5, Color(f.pal["glow"], 0.5))
