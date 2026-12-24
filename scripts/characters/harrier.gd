extends "res://scripts/characters/character.gd"
## A harrier: a pegasus archer in grey-green leathers and a padded jerkin, short dark hair
## under a band with a hawk's feather in it, a long red scarf, a quiver on her back, and a
## horn-tipped recurve bow. She rides a dun pegasus with brown-barred wings (winged in the
## roster). Bow pose keys: "draw" pulls the string, "nock" puts an arrow on it.


func _init() -> void:
	mount = "horse"
	arm_w = 2.1
	chest = 2.9
	waist = 2.4


func behind() -> void:
	var s := sin(f.t * 3.4) * 0.6
	ribbon([b(-1.0, 8.2), b(-4.0 - hf * 0.6, 7.4 + s), Vector2(hip.x - 8.0 - hf * 1.3, hip.y - 6.6 - s), Vector2(hip.x - 11.4 - hf * 1.8, hip.y - 5.0 + s)], "scarf", 1.8, 1.0)
	# the quiver, fletchings up over the shoulder
	var q0 := b(-2.6, 2.0)
	var q1 := b(-1.0, 9.6)
	ln(q0, q1, "quiver", 2.2)
	for i in 3:
		ln(q1 + up * 0.4 + fwd * (i - 1.0) * 0.7, q1 + up * 2.0 + fwd * (i - 1.0) * 0.9, "fletch", 0.8)


func torso() -> void:
	trunk("tunic")
	dpoly([b(-chest + 0.6, 7.2), b(chest - 0.6, 7.2), b(waist - 0.4, 2.6), b(-waist + 0.4, 2.6)], "tunic2")
	for i in 3:
		dln(b(-chest + 0.8, 3.4 + i * 1.3), b(chest - 0.6, 3.4 + i * 1.3), dk("tunic2", 0.25), 0.5)
	ln(b(-waist, 0.8), b(waist, 0.8), "belt", 1.0)
	ln(b(-2.4, 8.2), b(2.6, 0.8), "belt", 0.7)


func face() -> void:
	skull()
	eye()
	dln(h(1.2, -1.6), h(3.0, -1.4), "hair", 0.7)
	poly([h(-3.2, 1.8), h(-3.4, -1.6), h(-1.2, -3.6), h(2.4, -3.2), h(3.4, -1.4), h(1.0, -1.8), h(-1.0, -0.8), h(-2.0, 2.4)], "hair")
	ln(h(-3.2, -1.8), h(3.0, -2.6), "band", 0.8)
	# the hawk feather, standing up behind
	poly([h(-2.6, -2.2), h(-5.4 - hf * 0.3, -7.6), h(-4.0, -7.8), h(-1.6, -2.6)], "fletch")
	dln(h(-2.8, -3.0), h(-4.6 - hf * 0.2, -6.8), dk("fletch", 0.4), 0.4)


func held() -> bool:
	return p.get("nock", false) or float(p.get("draw", 0.0)) > 0.0


func weapon() -> void:
	var n := Vector2(sw.y, -sw.x)
	var pull := float(p.get("draw", 0.0))
	var pts: Array = []
	for i in 9:
		var k := -1.0 + i * 0.25
		# a recurve: the limbs bow back, then the tips flick forward
		var bend := 3.0 * (1.0 - k * k) - pull * 1.4 * k * k - (0.0 if absf(k) < 0.8 else (absf(k) - 0.8) * 9.0)
		pts.append(hand + n * (9.0 - pull * 0.8) * k + sw * bend)
	for i in 8:
		ln(pts[i], pts[i + 1], "bow", 1.4)
	dln(pts[3], pts[5], "grip", 1.8)
	ddot(pts[0], 0.6, "horn")
	ddot(pts[8], 0.6, "horn")
	var mid: Vector2 = back if held() else (pts[1] + pts[7]) * 0.5
	ln(pts[1], mid, "string", 0.5)
	ln(pts[7], mid, "string", 0.5)
	f._tip = f._tp(pts[0])
	if p.get("nock", false):
		ln(back, back + sw * 14.0, "grip", 0.8)
		poly([back + sw * 14.0 + n * 1.2, back + sw * 16.6, back + sw * 14.0 - n * 1.2], "blade")
		dln(back + n * 0.8, back + sw * 2.2 + n * 0.3, "fletch", 0.8)
		f._tip = f._tp(back + sw * 16.6)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var s := 0.18 if rear else 0.0
	ln(from, to, dk("tunic", s), arm_w)
	ln(from.lerp(to, 0.6), to, dk("glove", s), arm_w + 0.3)
	dot(to, 1.4, dk("glove", s))
