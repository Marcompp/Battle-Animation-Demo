extends "res://scripts/characters/beast.gd"
## A tanuki: a round, short-legged raccoon dog, grey-brown with dark legs, a black mask
## round the eyes, a fat belly, a bushy dark-tipped tail, and the leaf on its head it
## changes shape with. Pose key "drum" (0 to 1): up on its hind legs, a forepaw on the belly.


func _init() -> void:
	blen = 8.5
	bodyh = 6.0
	legh = 5.5
	legw = 2.6
	hoff = Vector2(1.5, -1.0)
	gait = 16.0
	shadow = 12.0
	hsc = 1.1


func beast_poses() -> Dictionary:
	return {
		"crit_ready": {"rise": 0.9, "maw": 0.4, "toss": 0.3, "drum": 1.0},
		"windup": {"rise": 0.5, "maw": 0.7, "paw": 0.4},
	}


## Up on its hind legs for the belly drum: more upright than the other beasts rear.
func animate(q: Dictionary) -> Dictionary:
	var dr := float(q.get("drum", 0.0))
	if dr <= 0.0:
		return q
	var o := q.duplicate()
	o["rise"] = maxf(float(q.get("rise", 0.0)), dr)
	o["paw"] = maxf(float(q.get("paw", 0.0)), dr * 0.3)
	return o


## The tail: thick and bushy, swinging low behind, dark at the tip.
func tail() -> void:
	var r0 := Vector2(-blen + 0.8, cy - bodyh * 0.2)
	var w := sin(f.t * 2.4) * 1.0
	var pts := [r0, r0 + Vector2(-3.0, 1.0), r0 + Vector2(-6.0 - hf * 0.3, 2.6 + w * 0.5), r0 + Vector2(-8.4 - hf * 0.6, 4.0 + w)]
	ribbon(pts, "fur", 3.4, 3.0)
	dot(pts[3], 1.9, "fur2")
	dln(pts[1], pts[2], dk("fur", 0.2), 0.8)


func body() -> void:
	poly(oval(Vector2(0, cy), blen, bodyh, 16), "fur")
	poly(oval(Vector2(1.5, cy + bodyh * 0.4), blen * 0.62, bodyh * 0.62, 12), "belly")
	dpoly([Vector2(-blen + 2.0, cy - bodyh + 1.0), Vector2(blen - 3.0, cy - bodyh + 0.4), Vector2(blen - 4.0, cy - bodyh + 2.2), Vector2(-blen + 2.6, cy - bodyh + 2.6)], "fur2")


## Dark stockings on all four legs.
func limb(top: Vector2, phase: float, fore: bool, rear: bool) -> void:
	var k: Variant = dk("leg", 0.25) if rear else "leg"
	var ft := foot_at(top, phase, fore)
	var pw := clampf(float(p.get("paw", 0.0)), 0.0, 1.0) * (1.0 - down)
	if fore and not rear and pw > 0.05:
		ft = top.lerp(top + Vector2(legh * 0.9, -1.0), pw).lerp(ft, 1.0 - pw)
	if fore and not rear and float(p.get("drum", 0.0)) > 0.3:
		ft = top + Vector2(-1.0, 3.6)  # the forepaw on the belly
	var kn := top.lerp(ft, 0.5) + Vector2(-0.8 if fore else 1.0, 0.0)
	ln(top + Vector2(0, -1.0), kn, k, legw + 0.9)
	ln(kn, ft + Vector2(0, -0.8), k, legw)
	paw(ft, rear)


func paw(ft: Vector2, rear: bool) -> void:
	poly([ft + Vector2(-1.4, -1.6), ft + Vector2(1.4, -1.6), ft + Vector2(2.2, 0.0), ft + Vector2(-1.4, 0.0)], dk("leg", 0.35) if rear else dk("leg", 0.1))


func head_() -> void:
	# round cheeks of fur, a short pointed muzzle
	poly(hoval(hc, 3.6, 3.2, 12), "fur")
	poly(hoval(hc + Vector2(-0.6, 1.6), 3.4, 1.8, 10), "belly")
	poly([R(hc + Vector2(1.6, -1.0)), R(hc + Vector2(5.4, 0.4)), R(hc + Vector2(5.4, 1.6)), R(hc + Vector2(1.6, 1.8))], "belly")
	dot(R(hc + Vector2(5.4, 0.6)), 0.8, "nose")
	jaw(hc + Vector2(1.6, 1.6), 3.6, "belly")
	# the mask round the eye
	dpoly([R(hc + Vector2(0.0, -1.4)), R(hc + Vector2(2.8, -1.2)), R(hc + Vector2(3.2, 0.2)), R(hc + Vector2(1.6, 1.0)), R(hc + Vector2(-0.4, 0.2))], "mask")
	# small round ears
	poly(hoval(hc + Vector2(-1.4, -2.8), 1.2, 1.2, 8), "fur2")
	ddot(R(hc + Vector2(-1.3, -2.7)), 0.5, "mask")
	if p.get("squint", false) or down > 0.5:
		dln(R(hc + Vector2(1.0, -0.3)), R(hc + Vector2(2.4, -0.2)), "eye", 0.6)
	else:
		ddot(R(hc + Vector2(1.7, -0.3)), 0.7, "eye")
		ddot(R(hc + Vector2(1.9, -0.5)), 0.3, Color.WHITE)
	# the leaf on its head
	var lb := hc + Vector2(0.4, -3.2)
	var sw := sin(f.t * 2.2) * 0.2
	poly([R(lb), R(lb + Vector2(-1.4, -2.0 + sw)), R(lb + Vector2(0.2, -4.6 + sw)), R(lb + Vector2(1.6, -2.0 + sw))], "leaf")
	dln(R(lb), R(lb + Vector2(0.2, -4.0 + sw)), dk("leaf", 0.3), 0.4)
	f._tip = tp(R(hc + Vector2(5.0, 2.0)))
