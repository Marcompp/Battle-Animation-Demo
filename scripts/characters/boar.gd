extends "res://scripts/characters/beast.gd"
## A boar: a wedge of a body, high and bristling at the shoulders, low at the rump, dark
## brown, with a crest of stiff bristles, a long snout with a pink disc, and white tusks
## that curve up out of the jaw.


func _init() -> void:
	blen = 10.0
	bodyh = 6.5
	legh = 6.0
	legw = 2.8
	gait = 15.0
	hoff = Vector2(1.0, 2.0)
	turn = 0.9
	shadow = 14.0
	tall = 6.0
	hefty = true
	hsc = 1.15
	K = 1.15


func beast_poses() -> Dictionary:
	return {"slash": {"maw": 0.3, "dip": 0.4}, "slash_up": {"maw": 0.3, "toss": 0.8},
		"thrust": {"maw": 0.2, "dip": 0.5}, "crit_ready": {"rise": 0.3, "toss": 0.4, "maw": 0.6}}


func paw(ft: Vector2, rear: bool) -> void:
	var k: Variant = dk("paw", 0.25) if rear else "paw"
	poly([ft + Vector2(-1.0, -1.4), ft + Vector2(1.0, -1.4), ft + Vector2(1.4, 0.0), ft + Vector2(-1.2, 0.0)], k)
	dln(ft + Vector2(0.2, -0.8), ft + Vector2(0.2, 0.0), dk("paw", 0.5), 0.4)


func body() -> void:
	var b := float(p.get("bristle", 0.0))
	poly([Vector2(-blen, cy + 1.0), Vector2(-blen + 1.0, cy - bodyh + 2.0), Vector2(2.0, cy - bodyh - 1.6), Vector2(blen - 1.0, cy - bodyh),
		Vector2(blen + 0.4, cy + 2.0), Vector2(blen - 3.0, cy + bodyh), Vector2(-blen + 2.0, cy + bodyh - 0.6)], "fur")
	dpoly([Vector2(-blen + 3.0, cy + bodyh - 1.0), Vector2(blen - 3.0, cy + bodyh - 0.4), Vector2(blen - 1.0, cy + 2.6), Vector2(-blen + 3.0, cy + 3.0)], "belly")
	# the crest of bristles along the spine, standing up when it is angry
	for i in 8:
		var x := -5.0 + i * 1.8
		var top := Vector2(x, cy - bodyh + 1.6 - minf(i, 4) * 0.8 + (0.0 if i < 5 else (i - 4) * 0.3))
		poly([top + Vector2(-0.8, 0.6), top + Vector2(-0.6 - hf * 0.2, -1.8 - b * 1.6 - (i % 2) * 0.6), top + Vector2(0.8, 0.6)], "fur2")


func tail() -> void:
	var r0 := Vector2(-blen + 0.4, cy - 0.5)
	var w := sin(f.t * 6.0) * 0.6
	ribbon([r0, r0 + Vector2(-1.6, 0.6 + w), r0 + Vector2(-1.2, 2.2 + w), r0 + Vector2(-2.0, 3.2)], "fur2", 0.8, 0.6)


func head_() -> void:
	poly([R(hc + Vector2(-1.4, -2.6)), R(hc + Vector2(-0.8, -5.2)), R(hc + Vector2(0.8, -2.6))], "fur2")
	poly([R(hc + Vector2(-3.0, -2.8)), R(hc + Vector2(1.0, -3.0)), R(hc + Vector2(6.6, -0.6)), R(hc + Vector2(6.8, 1.6)), R(hc + Vector2(-2.6, 2.6))], "fur")
	dpoly(hoval(hc + Vector2(6.8, 0.5), 0.6, 1.2, 8), "snout")
	jaw(hc + Vector2(1.0, 1.8), 4.6)
	# the tusks, curving up out of the jaw
	var t0 := R(hc + Vector2(4.4, 1.6))
	var t1 := R(hc + Vector2(6.0, 1.0))
	var t2 := R(hc + Vector2(6.0, -1.4))
	ln(t0, t1, "fang", 1.1)
	ln(t1, t2, "fang", 0.8)
	eye_at(hc + Vector2(1.6, -1.0), 0.6)
	f._tip = tp(t2)
