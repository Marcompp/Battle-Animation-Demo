extends "res://scripts/characters/beast.gd"
## A giant rat: a hunched grey-brown body, a long naked pink tail, round pink ears, a
## pointed snout with whiskers, and yellow front teeth that show when it bites.


func _init() -> void:
	blen = 9.0
	bodyh = 5.5
	legh = 5.0
	legw = 2.4
	gait = 16.0
	hoff = Vector2(1.0, -0.5)
	shadow = 13.0
	hsc = 1.2
	neckw = 0.9
	K = 1.2


func beast_poses() -> Dictionary:
	return {"idle": {"sink": 0.5}, "ready": {"sink": 1.5}}


## The hunched back: high at the haunch, low at the shoulder.
func body() -> void:
	poly([Vector2(-blen, cy + 2.0), Vector2(-blen + 1.0, cy - 3.0), Vector2(-3.0, cy - bodyh - 1.0), Vector2(2.0, cy - bodyh), Vector2(blen, cy - 1.5),
		Vector2(blen, cy + 2.5), Vector2(3.0, cy + bodyh), Vector2(-5.0, cy + bodyh)], "fur")
	dpoly([Vector2(-4.0, cy + bodyh - 0.6), Vector2(3.0, cy + bodyh - 0.6), Vector2(blen - 0.6, cy + 2.4), Vector2(2.0, cy + 2.6)], "belly")
	for i in 4:
		dln(Vector2(-5.0 + i * 2.6, cy - bodyh + 0.6 + absf(i - 1.5) * 0.5), Vector2(-6.0 + i * 2.6, cy - bodyh + 2.0), "fur2", 0.5)


## The long tail, bare and pink, trailing in a low curve.
func tail() -> void:
	var r0 := Vector2(-blen + 0.5, cy + 1.0)
	var w := sin(f.t * 3.0) * 1.2
	ribbon([r0, r0 + Vector2(-4.0, 3.0), r0 + Vector2(-9.0 - hf * 0.3, 4.6 + w), r0 + Vector2(-13.0 - hf * 0.6, 3.0 + w * 1.6), r0 + Vector2(-15.0 - hf, 0.4 + w)], "tail", 1.2, 0.5)


func head_() -> void:
	# the ear behind, round and pink inside
	poly(hoval(hc + Vector2(-1.2, -2.6), 1.8, 1.9, 8), "fur2")
	dpoly(hoval(hc + Vector2(-1.1, -2.5), 1.1, 1.2, 8), "inner")
	poly(hoval(hc, 2.8, 2.4, 10), "fur")
	poly([R(hc + Vector2(0.6, -1.8)), R(hc + Vector2(6.2, 0.2)), R(hc + Vector2(5.8, 1.0)), R(hc + Vector2(0.6, 1.8))], "fur")
	dot(R(hc + Vector2(6.0, 0.4)), 0.7, "nose")
	jaw(hc + Vector2(1.0, 1.2), 4.0)
	# the long front teeth
	poly([R(hc + Vector2(4.6, 0.9)), R(hc + Vector2(5.4, 0.9)), R(hc + Vector2(5.2, 2.2 + maw * 0.4)), R(hc + Vector2(4.7, 2.2 + maw * 0.4))], "fang")
	for k in [-0.3, 0.3]:
		dln(R(hc + Vector2(4.4, 0.2)), R(hc + Vector2(7.6, k * 3.0)), "whisker", 0.4)
	eye_at(hc + Vector2(1.4, -0.8), 0.8)
	f._tip = tp(R(hc + Vector2(6.0, 1.4)))
