extends "res://scripts/characters/character.gd"
## A philosopher: a bald crown with a white fringe and a long white beard, a white chiton to
## the ankles with a blue himation over the rear shoulder, and sandals. The front hand points
## (the spells go where he points); the rear hand holds a scroll, which "unroll" opens. "rap"
## puts the scroll, rolled up, in the front hand, to rap with.


func _init() -> void:
	arm_w = 2.1
	waist = 2.7
	chest = 3.0
	arm2_rest = 70


func poses() -> Dictionary:
	return {
		"idle": {"lean": -2, "crouch": 0, "stance": 3, "arm": 84, "sword": 84, "arm2": 70},
		"ready": {"lean": 2, "crouch": 1, "stance": 5, "arm": 20, "sword": 20, "arm2": 60},
		"cast": {"lean": -4, "crouch": 0, "stance": 6, "arm": -30, "sword": -30, "arm2": 50, "unroll": true},
		"cast_up": {"lean": 6, "crouch": 1, "stance": 7, "arm": -4, "sword": -4, "arm2": 40, "unroll": true, "ext": 0.6},
		"crit_ready": {"lean": -6, "crouch": 0, "stance": 4, "arm": -88, "sword": -88, "arm2": 60, "unroll": true},
		"windup": {"lean": -8, "crouch": 1, "stance": 7, "arm": -120, "sword": -130, "arm2": 120, "rap": true},
		"slash": {"lean": 14, "crouch": 2, "stance": 10, "arm": 30, "sword": 40, "arm2": 150, "rap": true},
		"thrust": {"lean": 16, "crouch": 2, "stance": 11, "arm": 0, "sword": 0, "arm2": 160, "ext": 1.0, "rap": true},
		"run": {"lean": 14, "arm": 70, "sword": 70, "arm2": 110, "hair": 3},
		"run2": {"lean": 13, "arm": 76, "sword": 76, "arm2": 100, "hair": 4},
		"jump": {"arm": -60, "sword": -60, "arm2": 120},
		"dodge": {"lean": -18, "arm": 50, "sword": 50, "arm2": 140},
		"hurt": {"lean": -16, "arm": 70, "sword": 70, "arm2": 150},
		"fallen": {"arm": 90, "sword": 90, "arm2": 160},
	}


func behind() -> void:
	# the end of the himation, hanging off the rear shoulder
	var s := sin(f.t * 2.0) * 0.3
	poly([b(-chest + 0.2, 8.4), b(-chest - 0.6, 5.0), hip + Vector2(-4.2 - hf * 0.6 + s, -1.0), hip + Vector2(-2.6 - hf * 0.4, 0.4), b(-1.0, 6.0)], "coat")


func torso() -> void:
	skirt("tunic", 1.0)
	dln(Vector2(hip.x + 0.6, hip.y + 2.0), Vector2(hip.x + 1.6, -2.0), "tunic2", 0.6)
	dln(Vector2(hip.x - 1.2, hip.y + 2.0), Vector2(hip.x - 1.6, -2.0), "tunic2", 0.6)
	trunk("tunic")
	# the himation: over the rear shoulder, across the chest, round the hips
	poly([b(-chest, 8.6), b(-0.6, 8.6), b(chest, 2.0), b(waist + 0.6, -2.4), b(-waist - 0.4, -3.6), b(-chest, 2.0)], "coat")
	dln(b(-0.6, 8.4), b(chest - 0.2, 2.2), dk("coat", 0.3), 0.6)
	dln(b(-chest + 0.4, 4.0), b(waist, -1.0), dk("coat", 0.3), 0.5)
	dln(b(-waist, -3.2), b(waist + 0.4, -2.0), "gold", 0.5)


func face() -> void:
	skull()
	# the fringe round the back, the bald crown left bare
	poly([h(-1.8, -2.0), h(-3.4, -1.0), h(-3.6, 1.4), h(-2.0, 2.6), h(-1.6, 0.6)], "hair")
	eye()
	dln(h(0.8, -1.4), h(2.6, -1.2), "hair", 0.8)  # the brow
	# the beard, long and full
	var w := sin(f.t * 2.0) * 0.2 - hf * 0.1
	poly([h(-1.4, 1.2), h(0.8, 1.4), h(3.2, 1.0), h(3.2, 3.0), h(2.2 + w, 6.0), h(0.8 + w, 8.4), h(-0.2, 5.4), h(-1.6, 3.0)], "hair")
	dln(h(1.6, 1.4), h(3.2, 1.0), dk("hair", 0.15), 0.7)
	dln(h(1.4, 3.4), h(1.0 + w, 7.0), dk("hair", 0.12), 0.5)


func weapon() -> void:
	var ad := (hand - sh).normalized()
	if p.get("rap", false):
		_scroll(hand, sw, false)
		f._tip = f._tp(hand + sw * 3.0)
		return
	# the pointing finger
	dln(hand, hand + ad * 1.8, "skin", 0.7)
	f._tip = f._tp(hand + ad * 2.4)


## The scroll at q along d: rolled up, or open and hanging from the hand, lit.
func _scroll(q: Vector2, d: Vector2, open: bool) -> void:
	if not open:
		ln(q - d * 2.6, q + d * 2.6, "scroll", 2.0)
		dot(q - d * 2.6, 1.1, "scroll2")
		dot(q + d * 2.6, 1.1, "scroll2")
		return
	var top := q + Vector2(-2.4, 0)
	var bot := top + Vector2(0.4, 7.6)
	poly([top, top + Vector2(5.0, 0), bot + Vector2(5.0, 0), bot], "scroll")
	ln(top + Vector2(-0.6, 0), top + Vector2(5.6, 0), "scroll2", 1.2)
	ln(bot + Vector2(-0.6, 0), bot + Vector2(5.6, 0), "scroll2", 1.2)
	for i in 4:
		dln(top + Vector2(1.0, 1.6 + i * 1.5), top + Vector2(4.0 - (i % 2) * 0.8, 1.6 + i * 1.5), Color(0.55, 0.45, 0.3), 0.4)
	dpoly([top + Vector2(2.0, 3.0), top + Vector2(3.4, 5.6), top + Vector2(0.8, 5.6)], Color(f.pal["glow"], 0.7))


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var k: Variant = dk("tunic", 0.12) if rear else "tunic"
	ln(from, from.lerp(to, 0.45), k, arm_w + 0.3)  # a short sleeve
	ln(from.lerp(to, 0.4), to, dk("skin", 0.15) if rear else "skin", arm_w - 0.3)
	dot(to, 1.3, dk("skin", 0.15) if rear else "skin")


## The scroll in the rear hand, held out in front of him.
func front() -> void:
	if not p.get("rap", false):
		_scroll(back, Vector2(0.5, 0.87), p.get("unroll", false))
