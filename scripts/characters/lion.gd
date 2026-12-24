extends "res://scripts/characters/beast.gd"
## A lion: a long tawny body, a pale belly, a great dark mane round the head and down
## the chest, and a tufted tail.


func _init() -> void:
	blen = 11.0
	bodyh = 6.0
	legh = 10.0
	legw = 3.2
	hoff = Vector2(1.0, -2.5)
	shadow = 16.0
	tall = 10.0
	hefty = true
	hsc = 1.25
	K = 1.15


func beast_poses() -> Dictionary:
	return {"crit_ready": {"rise": 0.5, "toss": 0.9}}


## The tail: low, rising at the end into a black tuft.
func tail() -> void:
	var r0 := Vector2(-blen + 0.5, cy - bodyh * 0.5)
	var w := sin(f.t * 2.2) * 1.4
	var pts := [r0, r0 + Vector2(-4.0, 3.0), r0 + Vector2(-8.0 - hf * 0.3, 5.0 + w * 0.4), r0 + Vector2(-11.0 - hf * 0.6, 3.0 + w)]
	ribbon(pts, "fur", 1.5, 1.0)
	dot(pts[3], 1.5, "mane")


func body() -> void:
	poly([Vector2(-blen, cy - 1.0), Vector2(-blen + 2.0, cy - bodyh), Vector2(blen - 3.0, cy - bodyh - 0.6), Vector2(blen, cy - 2.0),
		Vector2(blen, cy + 3.0), Vector2(blen - 3.0, cy + bodyh), Vector2(-blen + 2.0, cy + bodyh - 0.6), Vector2(-blen, cy + 2.0)], "fur")
	dpoly([Vector2(-blen + 3.0, cy + bodyh - 1.2), Vector2(blen - 3.0, cy + bodyh - 0.4), Vector2(blen - 2.0, cy + 3.6), Vector2(-blen + 3.0, cy + 3.8)], "belly")
	ddot(Vector2(-blen + 3.0, cy - 0.5), 2.6, "fur2")


func head_() -> void:
	mane_(hc)
	poly(hoval(hc, 3.2, 3.0, 10), "fur")
	poly([R(hc + Vector2(1.0, -1.4)), R(hc + Vector2(5.0, -0.4)), R(hc + Vector2(5.2, 1.6)), R(hc + Vector2(1.0, 1.4))], "fur")
	dpoly([R(hc + Vector2(2.6, 0.4)), R(hc + Vector2(5.2, 0.6)), R(hc + Vector2(5.2, 1.6)), R(hc + Vector2(2.6, 1.6))], "belly")
	dot(R(hc + Vector2(5.2, 0.0)), 0.8, "nose")
	jaw(hc + Vector2(1.2, 1.6), 4.0)
	if maw > 0.4:
		dpoly([R(hc + Vector2(4.4, 1.5)), R(hc + Vector2(4.9, 1.5)), R(hc + Vector2(4.6, 2.6))], "fang")
	poly(hoval(hc + Vector2(-0.6, -2.8), 1.0, 1.0, 6), "fur")
	eye_at(hc + Vector2(1.6, -0.8))
	dln(R(hc + Vector2(0.6, -1.6)), R(hc + Vector2(2.6, -1.2)), "fur2", 0.6)
	f._tip = tp(R(hc + Vector2(5.4, 1.8)))


## The mane: a shaggy ring of dark locks round the face, longest down the chest.
func mane_(c0: Vector2) -> void:
	var n := 11
	for i in n:
		var a := PI * 0.35 + TAU * i / n
		var L := 5.6 + (1.8 if sin(a) > 0.2 else 0.0) + sin(f.t * 3.0 + i) * 0.3
		var v := Vector2(cos(a), sin(a))
		poly([R(c0 + v.rotated(0.4) * 2.0), R(c0 + v * L + Vector2(-hf * 0.3, 0)), R(c0 + v.rotated(-0.4) * 2.0)], "mane" if i % 2 == 0 else dk("mane", 0.2))
	poly(hoval(c0 + Vector2(-0.4, 0.4), 4.6, 4.6, 12), "mane")
