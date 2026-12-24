extends "res://scripts/characters/gunner.gd"
## An ikko-ikki, one of the armed peasant-monk leagues: a white cloth hood wound over the
## head and across the mouth, a black monk's robe over white, baggy trousers bound at the
## shin, straw sandals, prayer beads, a white banner on a pole at the back with its prayer
## brushed down it, and a matchlock (a tanegashima) with its match glowing ("match").


func _init() -> void:
	arm_w = 2.5
	leg_w = 2.8
	waist = 2.9
	chest = 3.3


func poses() -> Dictionary:
	return gun_poses(true)


func _skeleton() -> void:
	super()
	both_hands(4.0, 10.0)


func behind() -> void:
	# the banner pole, up from the back, and the banner hanging from its crossbar
	var s := sin(f.t * 2.4) * 0.5
	var foot_ := b(-2.6, 2.0)
	var top := b(-3.2, 27.0)
	ln(foot_, top, "pole", 1.0)
	var w := hf * 0.5
	var bar := top - fwd * 3.6 - Vector2(w, 0)
	ln(top, bar, "pole", 0.8)
	var lo := 7.0
	poly([top - up * 0.4, bar - up * 0.4, bar - up * lo + Vector2(-w * 0.6, s), top - up * lo + Vector2(-w * 0.2, -s * 0.5)], "flag")
	for i in 3:
		var y := 1.4 + i * 1.9
		dln(top.lerp(bar, 0.5) - up * y + Vector2(-w * 0.3 * y / lo, 0), top.lerp(bar, 0.5) - up * (y + 1.1) + Vector2(-w * 0.3 * y / lo, 0), "ink", 0.9)


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	# baggy to the knee, bound in white below it
	var q: Variant = dk("pants", 0.2) if rear else "pants"
	ln(hip, k, q, leg_w + 0.8)
	dot(k, 2.0, q)
	ln(k, ft + Vector2(0, -1), dk("wrap", 0.2) if rear else "wrap", 2.1)
	foot(k, ft, rear)


func foot(k: Vector2, ft: Vector2, rear: bool) -> void:
	shoe(k, ft, rear, "boots")
	dln(ft + Vector2(-0.6, -1.8), ft + Vector2(1.4, -0.6), dk("boots", 0.35), 0.5)


func torso() -> void:
	# the white under-robe shows at the neck; the black robe over it falls past the hips
	poly([b(-chest, 7.6), b(-chest + 1.0, 8.8), b(chest - 1.0, 8.8), b(chest, 7.4), b(waist + 0.6, -3.2), b(-waist - 0.8, -3.2)], "coat")
	dpoly([b(-0.6, 8.8), b(2.4, 8.8), b(1.0, 5.2)], "tunic")
	dln(b(2.3, 8.6), b(0.4, 3.0), dk("coat", -0.25), 0.5)
	ln(b(-waist - 0.2, 0.8), b(waist + 0.4, 0.8), "belt", 1.4)
	# the beads, a long loop down the chest
	for i in 7:
		var k := i / 6.0
		ddot(b(lerpf(-1.6, 2.6, k), 8.2 - sin(k * PI) * 4.4), 0.65, "bead")
	ddot(b(0.6, 3.4), 0.9, "gold")


func face() -> void:
	skull()
	eye()
	# the hood: wound over the crown and the back of the head, hanging to the shoulders
	poly([h(-3.8, 4.4), h(-4.0, -0.8), h(-2.2, -3.9), h(1.2, -4.0), h(3.4, -2.2), h(3.3, -1.3), h(0.6, -1.6), h(-0.6, 0.6), h(-1.0, 4.6)], "hood")
	dln(h(-2.6, -2.6), h(2.6, -2.8), dk("hood", 0.15), 0.6)
	# and across the mouth and chin, up to just under the eye
	poly([h(0.0, 0.9), h(3.5, 0.8), h(3.3, 3.0), h(1.4, 4.2), h(-0.4, 3.6)], "hood")
	dln(h(0.6, 2.2), h(3.2, 2.0), dk("hood", 0.15), 0.5)
	# its loose end, out behind
	var s := sin(f.t * 3.0) * 0.5
	ribbon([h(-3.4, 2.6), h(-5.6 - hf * 0.5, 4.0 + s), h(-7.6 - hf * 1.0, 5.6 - s)], "hood", 1.6, 0.9)


func weapon() -> void:
	var mz := long_gun(17.0, "grip", "blade", 1.5)
	var n := Vector2(sw.y, -sw.x)
	# brass bands on the stock, the serpentine and its match
	dln(hand + sw * 4.0 + n * 0.2, hand + sw * 4.0 - n * 1.0, "gold", 0.6)
	dln(hand + sw * 9.0 + n * 0.3, hand + sw * 9.0 - n * 0.9, "gold", 0.6)
	var m := hand + sw * 1.4 + n * 1.4
	dln(hand + sw * 0.2 - n * 0.6, m, "blade", 0.6)
	if p.get("match", false) or p.has("flash") or sw.y > -0.5:
		ddot(m, 0.6, Color(1.0, 0.5, 0.15))
	flash_at(mz)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	# a wide black sleeve, tied back at the wrist
	var v := (to - from).normalized()
	var q: Variant = dk("coat", 0.2) if rear else "coat"
	ln(from, to - v * 1.0, q, arm_w + 0.5)
	dln(to - v * 1.6, to - v * 0.9, "tunic", arm_w)
	dot(to, 1.5, dk("skin", 0.15) if rear else "skin")
