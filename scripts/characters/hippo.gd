extends "res://scripts/characters/beast.gd"
## A hippo: a vast barrel of a purple-grey body on stumpy legs, pink in the creases, a
## huge square head with little ears and eyes on top, and a mouth that opens wider than
## anything should, showing great tusks.


func _init() -> void:
	blen = 12.5
	bodyh = 8.0
	legh = 5.0
	legw = 4.2
	gait = 10.0
	hoff = Vector2(0.5, 2.5)
	turn = 0.6
	shadow = 19.0
	tall = 10.0
	hefty = true
	hsc = 1.2
	neckw = 1.3
	K = 1.25


func beast_poses() -> Dictionary:
	return {"slash": {"maw": 1.3}, "thrust": {"maw": 1.3}, "crit_ready": {"maw": 1.6, "toss": 0.7, "rise": 0.25}}


func paw(ft: Vector2, rear: bool) -> void:
	poly([ft + Vector2(-2.2, -1.6), ft + Vector2(2.2, -1.6), ft + Vector2(2.4, 0.0), ft + Vector2(-2.2, 0.0)], dk("paw", 0.25) if rear else "paw")


func body() -> void:
	poly(oval(Vector2(0, cy), blen, bodyh, 16), "fur")
	dpoly(oval(Vector2(1.0, cy + bodyh * 0.6), blen * 0.8, bodyh * 0.32, 12), "belly")
	ddot(Vector2(-3.0, cy - bodyh * 0.4), 1.2, dk("fur", -0.15))


func tail() -> void:
	var r0 := Vector2(-blen + 0.4, cy - 1.0)
	ribbon([r0, r0 + Vector2(-1.6, 1.6 + sin(f.t * 4.0) * 0.5)], "fur2", 1.2, 0.8)


func head_() -> void:
	var o := clampf(maw, 0.0, 1.6)
	var a := o * 0.55
	# the upper head, tipping back as the mouth opens
	var hinge := hc + Vector2(-1.0, 1.0)
	var up_ := func(v: Vector2) -> Vector2: return R(hinge + (v - hinge).rotated(-a * 0.6))
	# the lower jaw, dropping
	var lo := func(v: Vector2) -> Vector2: return R(hinge + (v - hinge).rotated(a * 0.6))
	poly([lo.call(hc + Vector2(-2.0, 1.0)), lo.call(hc + Vector2(8.0, 1.2)), lo.call(hc + Vector2(8.2, 3.6)), lo.call(hc + Vector2(-1.6, 3.6))], "fur")
	if o > 0.2:
		dpoly([lo.call(hc + Vector2(-0.8, 1.2)), lo.call(hc + Vector2(7.6, 1.4)), up_.call(hc + Vector2(7.6, 0.8)), up_.call(hc + Vector2(-0.8, 0.8))], "mouth")
		poly([lo.call(hc + Vector2(6.4, 1.4)), lo.call(hc + Vector2(7.6, 1.4)), lo.call(hc + Vector2(7.2, -1.4 * o))], "fang")
		poly([lo.call(hc + Vector2(2.4, 1.4)), lo.call(hc + Vector2(3.4, 1.4)), lo.call(hc + Vector2(3.0, -0.6 * o))], "fang")
		poly([up_.call(hc + Vector2(6.0, 0.8)), up_.call(hc + Vector2(7.0, 0.8)), up_.call(hc + Vector2(6.6, 2.0 * o))], "fang")
	poly([up_.call(hc + Vector2(-3.0, -3.0)), up_.call(hc + Vector2(3.0, -3.6)), up_.call(hc + Vector2(8.6, -1.6)), up_.call(hc + Vector2(8.6, 0.8)), up_.call(hc + Vector2(-2.0, 1.0))], "fur")
	dpoly(oval(up_.call(hc + Vector2(7.4, -1.6)), 1.6, 1.0, 8), "belly")
	ddot(up_.call(hc + Vector2(8.0, -1.8)), 0.4, "fur2")
	poly(oval(up_.call(hc + Vector2(-0.8, -3.6)), 0.9, 1.1, 6), "fur2")
	poly(oval(up_.call(hc + Vector2(1.6, -3.4)), 1.2, 1.0, 8), "fur")
	if p.get("squint", false) or down > 0.5:
		dln(up_.call(hc + Vector2(1.0, -3.6)), up_.call(hc + Vector2(2.2, -3.4)), "eye", 0.5)
	else:
		ddot(up_.call(hc + Vector2(1.8, -3.6)), 0.6, "eye")
	f._eye = tp(up_.call(hc + Vector2(1.8, -3.6)))
	f._tip = tp(lo.call(hc + Vector2(8.2, 2.0)))
