extends "res://scripts/characters/beast.gd"
## A nekomata: a great black cat, lean like the tiger and as proud as the sphinx, with a pale
## blaze on its chest, tall ears, slit gold eyes, and its tail split in two, each tip
## burning with a wisp of violet onibi.


func _init() -> void:
	blen = 9.5
	bodyh = 4.6
	legh = 8.5
	legw = 2.2
	hoff = Vector2(2.2, -2.4)
	gait = 14.0
	shadow = 13.0
	tall = 4.0
	hsc = 1.05
	neckw = 0.9


func beast_poses() -> Dictionary:
	return {
		"crit_ready": {"rise": 0.75, "maw": 1.0, "toss": 0.4, "paw": 1.0},
		"ready": {"sink": 2.0, "maw": 0.0},
		"idle": {"sink": 0.5},
	}


## The two tails: each rises and curls the other way, with a wisp of onibi at the tip.
func tail() -> void:
	var r0 := Vector2(-blen + 0.6, cy - bodyh * 0.6)
	for k in 2:
		var s := 1.0 if k == 0 else -1.0
		var w := sin(f.t * 2.0 + k * 1.7) * 1.2
		var pts := [r0, r0 + Vector2(-3.0, -2.0), r0 + Vector2(-4.6 - hf * 0.4 + s * 1.2, -6.0 + w * 0.4),
			r0 + Vector2(-4.0 - hf * 0.7 + s * 3.0, -10.0 + w), r0 + Vector2(-2.6 - hf * 0.8 + s * 4.2, -12.0 + w)]
		ribbon(pts, "fur" if k == 0 else dk("fur", 0.2), 1.6, 1.0)
		_onibi(pts[4] + Vector2(0, -1.2), k)


## A small wisp of violet ghost-fire.
func _onibi(at: Vector2, k: int) -> void:
	var fl := sin(f.t * 10.0 + k * 2.0) * 0.6
	if not mono:
		dot(at, 2.6, Color(0.7, 0.45, 1.0, 0.25))
	poly([at + Vector2(-1.4, 0.6), at + Vector2(1.4, 0.6), at + Vector2(0.4 + fl, -3.6)], "fire")
	dot(at + Vector2(0, 0.4), 1.3, "fire")
	ddot(at + Vector2(0, 0.6), 0.6, Color(0.95, 0.9, 1.0))


func body() -> void:
	poly([Vector2(-blen, cy - 0.4), Vector2(-blen + 2.0, cy - bodyh), Vector2(-1.0, cy - bodyh - 0.6), Vector2(blen - 2.0, cy - bodyh + 0.2),
		Vector2(blen + 0.6, cy - 1.0), Vector2(blen, cy + 2.6), Vector2(blen - 3.0, cy + bodyh), Vector2(-2.0, cy + bodyh - 1.6), Vector2(-blen + 1.6, cy + bodyh - 0.6)], "fur")
	dpoly([Vector2(blen - 3.4, cy + 0.2), Vector2(blen + 0.4, cy - 0.4), Vector2(blen, cy + 2.4), Vector2(blen - 2.6, cy + bodyh - 0.6)], "belly")
	dln(Vector2(-blen + 2.0, cy - bodyh + 0.8), Vector2(blen - 3.0, cy - bodyh + 0.8), dk("fur", -0.15), 0.5)


func paw(ft: Vector2, rear: bool) -> void:
	poly([ft + Vector2(-1.2, -1.4), ft + Vector2(1.2, -1.4), ft + Vector2(2.0, 0.0), ft + Vector2(-1.2, 0.0)], dk("fur", 0.25) if rear else "fur")
	if not rear and float(p.get("paw", 0.0)) > 0.3:
		for i in 3:
			dln(ft + Vector2(1.6, -1.2 + i * 0.6), ft + Vector2(2.8, -1.6 + i * 0.8), "claw", 0.4)


func head_() -> void:
	poly(hoval(hc, 3.0, 2.7, 10), "fur")
	poly([R(hc + Vector2(1.0, -1.2)), R(hc + Vector2(4.4, 0.0)), R(hc + Vector2(4.2, 1.4)), R(hc + Vector2(1.0, 1.6))], "fur")
	dot(R(hc + Vector2(4.3, 0.2)), 0.6, "nose")
	jaw(hc + Vector2(1.2, 1.5), 3.2)
	if maw > 0.4:
		dpoly([R(hc + Vector2(3.4, 1.4)), R(hc + Vector2(3.9, 1.4)), R(hc + Vector2(3.6, 2.4))], "fang")
	# tall pointed ears, pink inside
	for e in 2:
		var o := Vector2(-2.0 * e, 0.0)
		var e0 := hc + Vector2(-0.6, -2.0) + o
		poly([R(e0), R(e0 + Vector2(0.6, -4.2)), R(e0 + Vector2(2.4, -0.6))], "fur" if e == 0 else dk("fur", 0.2))
		if e == 0:
			dpoly([R(e0 + Vector2(0.5, -0.4)), R(e0 + Vector2(0.7, -3.0)), R(e0 + Vector2(1.7, -0.6))], "inner")
	# a slit gold eye, whiskers
	if p.get("squint", false) or down > 0.5:
		dln(R(hc + Vector2(1.2, -0.6)), R(hc + Vector2(2.6, -0.4)), "eye", 0.6)
	else:
		dpoly([R(hc + Vector2(1.0, -0.6)), R(hc + Vector2(1.9, -1.2)), R(hc + Vector2(2.8, -0.6)), R(hc + Vector2(1.9, -0.1))], "eye")
		dln(R(hc + Vector2(1.9, -1.1)), R(hc + Vector2(1.9, -0.2)), "pupil", 0.4)
	for i in 2:
		dln(R(hc + Vector2(3.6, 0.8 + i * 0.6)), R(hc + Vector2(6.6, 0.4 + i * 1.2)), "whisker", 0.3)
	f._tip = tp(R(hc + Vector2(4.4, 1.8)))
