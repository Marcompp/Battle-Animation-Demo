extends "res://scripts/characters/character.gd"
## A demon guitarist: crimson skin, black spiked hair between curling horns, small bat wings,
## a spade-tipped tail, a studded black vest and leather trousers, and a flame-red V guitar.
## The front hand strums at the body; the rear hand frets the neck. "neckhold" grips it by the
## neck instead, body out front, for swinging.


func _init() -> void:
	arm_w = 2.3
	waist = 2.6
	chest = 3.3


func poses() -> Dictionary:
	return {
		"idle": {"lean": 2, "crouch": 1, "stance": 5, "arm": 60, "sword": -30},
		"ready": {"lean": 4, "crouch": 2, "stance": 8, "arm": 56, "sword": -26},
		"cast": {"lean": -6, "crouch": 2, "stance": 8, "arm": 60, "sword": -40},
		"cast_up": {"lean": -18, "crouch": 3, "stance": 9, "arm": 60, "sword": -62},
		"crit_ready": {"lean": -12, "crouch": 0, "stance": 5, "arm": 50, "sword": -80},
		"windup": {"lean": -10, "arm": -120, "sword": -110, "neckhold": true, "arm2": -110},
		"slash": {"lean": 22, "stance": 12, "arm": 30, "sword": 40, "neckhold": true, "arm2": 30},
		"slash_up": {"lean": 6, "arm": -40, "sword": -50, "neckhold": true, "arm2": -40},
		"run": {"lean": 18, "arm": 64, "sword": -30},
		"run2": {"lean": 17, "arm": 66, "sword": -26},
		"jump": {"arm": 50, "sword": -60},
		"dodge": {"lean": -18, "arm": 60, "sword": -40},
		"hurt": {"lean": -18, "arm": 70, "sword": -10},
		"fallen": {"arm": 90, "sword": 20},
	}


## The rear hand on the neck, unless it holds the guitar by the neck already.
func _skeleton() -> void:
	super()
	if not p.get("neckhold", false):
		back = hand + sw * 7.0


func behind() -> void:
	var s := sin(f.t * 3.0) * 0.8
	# bat wings
	var r := sh - fwd * 2.0
	poly([r, r + Vector2(-5.0, -6.0 - s), r + Vector2(-6.4, -1.0 - s), r + Vector2(-8.6, 1.0), r + Vector2(-5.0, 2.0), r + Vector2(-3.2, 4.4)], "wing")
	dln(r, r + Vector2(-5.0, -6.0 - s), dk("wing", 0.4), 0.6)
	# the tail
	var t0 := b(-waist, 0.6)
	var t1 := t0 + Vector2(-4.0 - hf, 3.0)
	var t2 := t1 + Vector2(-3.0, -3.0 + s)
	ribbon([t0, t1, t2], "skin", 1.2, 0.7)
	poly([t2 + Vector2(0, -1.6), t2 + Vector2(-2.2, 0.0), t2 + Vector2(0, 1.6), t2 + Vector2(-0.6, 0.0)], "skin")


func torso() -> void:
	trunk("skin")
	poly([b(-chest, 7.4), b(-chest + 1.0, 8.6), b(-0.2, 8.6), b(0.4, 0.0), b(-waist, 0.0)], "tunic")
	poly([b(chest, 7.2), b(chest - 1.0, 8.6), b(2.0, 8.6), b(1.6, 0.0), b(waist, 0.0)], "tunic")
	for i in 3:
		ddot(b(-0.6, 2.0 + i * 2.4), 0.5, "metal")
	poly([b(-waist, 0.8), b(waist, 0.8), b(waist, -0.6), b(-waist, -0.6)], "belt")
	ddot(b(0.6, 0.1), 0.6, "metal")


func face() -> void:
	skull()
	eye()
	dln(h(1.6, 1.8), h(3.0, 1.4), dk("skin", 0.4), 0.6)
	# horns, curling forward
	poly([h(-1.6, -2.6), h(-3.6, -5.2), h(-2.0, -7.2), h(-0.6, -6.6), h(-2.0, -5.6), h(-0.2, -3.0)], "horn")
	poly([h(1.0, -3.0), h(1.8, -6.0), h(3.6, -7.0), h(2.8, -5.4), h(2.4, -3.0)], "horn")
	# spikes of black hair, back and up
	poly([h(-3.2, 1.2), h(-3.8, -1.0), h(-7.0 - hf, -1.8), h(-4.4, -2.6), h(-6.0 - hf, -4.6), h(-2.6, -3.6), h(-1.8, -5.8), h(0.0, -3.8), h(2.6, -3.4), h(0.4, -2.2), h(-1.6, -0.4)], "hair")


## The V guitar: body at the hand, the neck out along sw (or the reverse when held by the neck).
func weapon() -> void:
	var held: bool = p.get("neckhold", false)
	var d := sw
	var body := hand
	if held:
		body = hand + d * 9.0
		d = -d
	var n := Vector2(d.y, -d.x)
	var hd := body + d * 13.0
	poly([body + d * 2.4, body - d * 3.4 + n * 6.0, body - d * 6.0 + n * 4.6, body - d * 1.6, body - d * 6.0 - n * 4.6, body - d * 3.4 - n * 6.0], "guitar")
	dpoly([body - d * 0.4 + n * 0.8, body - d * 3.2 + n * 4.6, body - d * 4.0 + n * 3.8, body - d * 1.2], "guitar2")
	ln(body + d * 1.4, hd, "neck", 1.1)
	poly([hd - n * 0.8, hd + d * 2.6 - n * 1.6, hd + d * 3.0 + n * 0.6, hd + n * 0.9], "guitar")
	dln(body - d * 1.4, hd, "metal", 0.3)
	ddot(body - d * 0.6, 0.6, "metal")
	f._tip = f._tp(hd + d * 2.6 if not held else body - d * 3.0)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	ln(from, to, dk("skin", 0.15) if rear else "skin", arm_w)
	ln(from.lerp(to, 0.7), from.lerp(to, 0.82), "metal", 2.1)  # a studded cuff
	dot(to, 1.5, dk("skin", 0.15) if rear else "skin")
	dot(to + (to - from).normalized() * 0.6, 0.6, "claw")
