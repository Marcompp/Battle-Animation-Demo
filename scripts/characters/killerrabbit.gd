extends "res://scripts/characters/beast.gd"
## A killer rabbit: an ordinary small white rabbit, fluffy tail and long ears, until it
## opens its mouth. Red eyes, and a set of fangs far too big for it.


func _init() -> void:
	blen = 4.6
	bodyh = 3.8
	legh = 1.6
	legw = 1.6
	gait = 18.0
	hoff = Vector2(0.6, 1.0)
	shadow = 6.0
	neckw = 0.0


func beast_poses() -> Dictionary:
	return {"idle": {"sink": 0.4}, "ready": {"sink": 0.8, "maw": 0.0}, "run": {"gallop": false, "hop": 0.8}, "run2": {"gallop": false, "hop": 0.4},
		"crit_dash": {"gallop": false, "hop": 1.0, "maw": 1.0}, "charge": {"gallop": false, "hop": 1.0, "maw": 1.0}}


func body() -> void:
	poly(oval(Vector2(-0.6, cy), blen, bodyh, 14), "fur")
	poly(oval(Vector2(-blen + 1.6, cy + 0.6), 2.8, 3.0, 10), "fur")  # the haunch
	dpoly(oval(Vector2(0.8, cy + bodyh * 0.5), blen * 0.6, bodyh * 0.35, 10), "belly")


func tail() -> void:
	poly(oval(Vector2(-blen - 0.4, cy - 1.4), 1.6, 1.5, 8), "belly")


func head_() -> void:
	var tw := sin(f.t * 5.0) * 0.08
	var ears_back := clampf(maw, 0.0, 1.0) * 0.6 + hf * 0.05
	for rear in [true, false]:
		var base_ := hc + Vector2(-0.6 if rear else 0.4, -2.0)
		var a := deg_to_rad(-100.0) - ears_back - (0.25 if rear else 0.0) + tw
		var v := Vector2.from_angle(a)
		var k: Variant = dk("fur", 0.2) if rear else "fur"
		poly([R(base_ + v.orthogonal() * 0.9), R(base_ + v * 6.5 + v.orthogonal() * 0.6), R(base_ + v * 7.2), R(base_ - v.orthogonal() * 0.9)], k)
		if not rear:
			dln(R(base_ + v * 1.0), R(base_ + v * 6.0), "inner", 0.6)
	poly(hoval(hc, 2.6, 2.3, 10), "fur")
	poly(hoval(hc + Vector2(2.0, 0.6), 1.6, 1.3, 8), "fur")
	ddot(R(hc + Vector2(3.4, 0.2 + sin(f.t * 12.0) * 0.1)), 0.45, "nose")
	jaw(hc + Vector2(1.6, 1.2), 2.4)
	if maw > 0.3:
		for x in [2.4, 3.2]:
			poly([R(hc + Vector2(x, 1.0)), R(hc + Vector2(x + 0.6, 1.0)), R(hc + Vector2(x + 0.3, 2.2 + maw * 0.6))], "fang")
	eye_at(hc + Vector2(0.8, -0.6), 0.8)
	f._tip = tp(R(hc + Vector2(3.4, 1.6)))
