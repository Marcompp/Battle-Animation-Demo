extends "res://scripts/characters/harpykin.gd"
## A cupid: a harpy with light pink wings, golden curls, a short white chiton with a rose
## sash, and a small gilded bow that shoots heart-tipped arrows from a quiver on her back.
## "draw" (0 to 1) pulls the string back and "nock" puts an arrow on it.


func _init() -> void:
	arm_w = 1.9
	leg_w = 1.6
	waist = 2.1
	chest = 2.6
	arm2_rest = 110


func poses() -> Dictionary:
	return {
		"idle": {"lean": 2, "crouch": 1, "stance": 4, "arm": 40, "sword": 60, "arm2": 100},
		"ready": {"lean": 4, "crouch": 1, "stance": 5, "arm": 10, "sword": 8, "draw": 0.25, "nock": true},
		"aim": {"lean": -2, "crouch": 1, "stance": 6, "arm": 0, "sword": 0, "draw": 1.0, "nock": true},
		"crit_ready": {"lean": -4, "crouch": 0, "stance": 3, "arm": -30, "sword": -40, "draw": 0.3, "nock": true, "fly": 1.0},
		"windup": {"arm": -100, "sword": -120, "arm2": 60},
		"slash": {"lean": 16, "arm": 30, "sword": 40, "arm2": 120},
		"run": {"lean": 20, "arm": 110, "sword": 100, "arm2": 150, "fly": 0.6},
		"run2": {"lean": 20, "arm": 116, "sword": 104, "arm2": 150, "fly": 0.6},
		"jump": {"arm": -20, "sword": -10, "draw": 0.3, "nock": true, "fly": 1.0},
		"dodge": {"lean": -18, "arm": 30, "sword": 40, "arm2": 150, "fly": 0.6},
		"hurt": {"arm": 60, "sword": 50, "arm2": 150},
		"fallen": {"arm": 80, "sword": 70, "arm2": 160},
	}


func _skeleton() -> void:
	super()
	if held():
		back = hand - sw * (2.0 + 8.0 * float(p.get("draw", 0.0)))


## Whether her rear hand is on the string.
func held() -> bool:
	return p.get("nock", false) or float(p.get("draw", 0.0)) > 0.0


func hair_back() -> void:
	# the quiver, fletched with hearts
	ln(b(-1.2, 1.8), b(-4.2, 8.6), "quiver", 2.6)
	for i in 3:
		var t := b(-4.4 + i * 0.9, 9.0) + up * 0.6
		ln(b(-3.6 + i * 0.6, 7.6), t, "string", 0.6)
		ddot(t, 0.7, "heart")
	# the back curls
	var s := sin(f.t * 2.4) * 0.4
	poly([h(-0.6, -3.6), h(-3.8, -3.0), h(-4.8 - hf * 0.3, 0.6), h(-4.0 - hf * 0.5, 3.4 + s), h(-1.6, 2.6)], "hair")
	ddot(h(-4.0 - hf * 0.3, 0.4), 1.1, "hair2")
	ddot(h(-3.4 - hf * 0.4, 2.6 + s), 1.0, "hair2")


func torso() -> void:
	# a short chiton, its hem flaring
	poly([b(-waist, 1.0), b(waist, 1.0), b(waist + 1.8, -3.2), b(0.0, -2.6), b(-waist - 2.0 - hf * 0.3, -3.2)], "tunic")
	dln(b(waist + 1.2, -2.6), b(-waist - 1.4, -2.6), "tunic2", 0.6)
	trunk("tunic")
	poly([b(-chest + 0.4, 8.6), b(chest - 0.6, 8.6), b(chest - 0.4, 7.4), b(-chest + 0.6, 7.6)], "skin")
	# the rose sash, over one shoulder
	ln(b(-chest + 0.6, 7.6), b(waist - 0.2, 1.4), "sash", 1.2)
	dln(b(-2.0, 1.2), b(2.0, 1.2), "gold", 0.6)


func face() -> void:
	skull()
	eye()
	ddot(h(1.4, 1.2), 0.7, "blush")
	dln(h(2.1, 1.9), h(2.8, 1.8), "lip", 0.7)
	# golden curls, round and full
	poly([h(-3.4, 2.0), h(-3.8, -1.6), h(-2.2, -3.8), h(0.8, -4.0), h(3.2, -2.8), h(3.4, -1.4), h(1.4, -2.0), h(-0.6, -1.0), h(-1.2, 2.4)], "hair")
	for q: Vector2 in [Vector2(-2.6, -3.0), Vector2(-0.2, -3.6), Vector2(2.2, -3.0), Vector2(-3.4, -0.6)]:
		dot(h(q.x, q.y), 1.1, "hair")
		ddot(h(q.x + 0.3, q.y + 0.2), 0.5, "hair2")
	# a little feather crest, pink
	poly([h(-1.4, -3.6), h(-3.0, -6.2), h(-0.2, -4.2)], "wing")


## The gilded bow, bent in a double curve, and a heart-tipped arrow on the string.
func weapon() -> void:
	var n := Vector2(sw.y, -sw.x)
	var pull := float(p.get("draw", 0.0))
	var pts: Array = []
	for i in 9:
		var k := -1.0 + i * 0.25
		pts.append(hand + n * (7.6 - pull * 0.6) * k + sw * (2.8 * (1.0 - k * k) - pull * 1.2 * k * k) - sw * 0.9 * sin(k * PI) * absf(k))
	for i in 8:
		ln(pts[i], pts[i + 1], "gold", 1.2)
	ddot(pts[0], 0.6, "heart")
	ddot(pts[8], 0.6, "heart")
	var mid: Vector2 = back if held() else (pts[0] + pts[8]) * 0.5
	dln(pts[0], mid, "string", 0.5)
	dln(pts[8], mid, "string", 0.5)
	f._tip = f._tp(pts[0])
	if p.get("nock", false):
		var hd := back + sw * 13.0
		ln(back, hd, "grip", 0.8)
		poly([hd + n * 1.4 - sw * 0.4, hd + sw * 2.4, hd - n * 1.4 - sw * 0.4, hd + sw * 0.4], "heart")
		ddot(hd + n * 0.7, 0.6, "heart")
		ddot(hd - n * 0.7, 0.6, "heart")
		dln(back + sw * 0.4 + n, back + sw * 2.4 + n * 0.4, "wing", 0.8)
		f._tip = f._tp(hd + sw * 2.4)
