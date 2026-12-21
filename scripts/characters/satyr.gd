extends "res://scripts/characters/gunner.gd"
## A satyr: curled ram's horns in a mop of curls, a pointed beard, a bare chest under a
## fawnskin, shaggy goat legs bent backwards at the hock, hooves, a little tail, and a
## sling. Pose keys as for the slinger: "whirl" spins the sling overhead, "loaded" puts
## a stone in its pouch.


func _init() -> void:
	arm_w = 2.2
	leg_w = 2.8
	waist = 2.4
	chest = 3.0
	arm2_rest = 110


func poses() -> Dictionary:
	return {
		"idle": {"lean": 4, "crouch": 2, "stance": 5, "arm": 75, "sword": 90, "loaded": true},
		"ready": {"lean": 8, "crouch": 3, "stance": 7, "arm": 60, "sword": 90, "loaded": true},
		"aim": {"lean": -4, "crouch": 2, "stance": 8, "arm": -60, "sword": -90, "whirl": 1.0, "loaded": true},
		"slash": {"lean": 16, "crouch": 3, "stance": 10, "arm": -6, "sword": -10, "loaded": false},
		"crit_ready": {"lean": 0, "crouch": 2, "stance": 5, "arm": -70, "sword": -90, "whirl": 0.5, "loaded": true},
		"charge": {"lean": 52, "crouch": 6, "stance": 12, "arm": 120, "sword": 150, "nod": 30},
		"jump": {"lean": -10, "arm": -40, "sword": -90, "loaded": true},
		"hurt": {"arm": 90, "sword": 120},
		"fallen": {"arm": 100, "sword": 150},
	}


func behind() -> void:
	ribbon([b(-waist + 0.4, 0.6), b(-waist - 1.6, 1.6 + sin(f.t * 9.0) * 0.6), b(-waist - 2.4, 2.4)], "fur", 1.4, 0.6)


## Goat legs: the thigh forward, the hock back, a long cannon down to the hoof.
func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var s := 0.18 if rear else 0.0
	var knee := hip.lerp(ft, 0.33) + Vector2(2.4, 0)
	var hock := hip.lerp(ft, 0.68) + Vector2(-1.8, 0)
	if float(p.get("kick", 0.0)) > 0.3:
		knee = k
		hock = k.lerp(ft, 0.5)
	ln(hip, knee, dk("fur", s), leg_w + 0.8)
	ln(knee, hock, dk("fur", s), leg_w)
	ln(hock, ft + Vector2(0.6, -1.4), dk("fur", s), leg_w - 1.0)
	poly([ft + Vector2(-0.6, -1.6), ft + Vector2(1.8, -1.6), ft + Vector2(2.2, 0.3), ft + Vector2(-0.8, 0.3)], dk("boots", s))
	dln(ft + Vector2(0.8, -1.2), ft + Vector2(0.8, 0.2), dk("boots", s + 0.3), 0.4)


func torso() -> void:
	trunk("skin")
	dln(b(-1.0, 6.0), b(1.4, 6.0), dk("skin", 0.2), 0.5)
	# the fawnskin over one shoulder
	poly([b(-chest, 8.2), b(-1.0, 8.6), b(chest - 0.2, 2.0), b(waist, -0.6), b(waist - 1.6, -0.6), b(-chest + 0.6, 4.6)], "coat")
	for q: Vector2 in [Vector2(-1.6, 6.4), Vector2(0.4, 4.2), Vector2(1.6, 1.6)]:
		ddot(b(q.x, q.y), 0.5, dk("coat", -0.3))
	poly([b(-waist, 0.8), b(waist, 0.8), b(waist + 0.6, -1.6), b(-waist - 0.6, -1.6)], "fur")


func face() -> void:
	skull()
	eye()
	poly([h(0.4, 1.6), h(3.0, 1.4), h(1.6, 5.0)], "hair")  # the pointed beard
	# curls
	for q: Vector2 in [Vector2(-2.6, -2.2), Vector2(-0.6, -3.2), Vector2(1.6, -3.0), Vector2(-3.2, 0.0)]:
		dot(h(q.x, q.y), 1.5, "hair")
	ear("skin", 2.6, 1.2)
	# the horn, curling back and down around the ear
	var pts: Array = []
	for i in 7:
		var a := -PI * 0.55 - i * 0.55
		pts.append(h(-0.8, -2.0) + Vector2.from_angle(a) * (3.2 - i * 0.32) + Vector2(-1.2, 0.4) * i * 0.2)
	ribbon(pts, "horn", 1.4, 0.5)


func weapon() -> void:
	var w := float(p.get("whirl", 0.0))
	var pouch: Vector2
	if w > 0.0:
		var a: float = f.t * (14.0 + w * 10.0)
		pouch = hand + Vector2(cos(a) * 6.0, sin(a) * 2.4 - 1.0)
		ln(hand, pouch, "rope", 0.5)
	else:
		pouch = hand + sw * 6.0
		ln(hand, pouch + Vector2(-0.6, 0), "rope", 0.5)
		ln(hand, pouch + Vector2(0.6, 0), "rope", 0.5)
	dot(pouch, 1.0, "belt")
	if p.get("loaded", false):
		ddot(pouch, 0.6, "blade")
	f._tip = f._tp(pouch)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	ln(from, to, dk("skin", 0.18) if rear else "skin", arm_w)
	dot(to, 1.4, dk("skin", 0.18) if rear else "skin")
