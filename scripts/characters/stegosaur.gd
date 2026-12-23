extends "res://scripts/characters/beast.gd"
## A stegosaur, drawn to stand beside the old triceratops and T-rex: a deep body arched high
## over the hips, short front legs and long hind ones, a small beaked head carried low, two
## rows of great bony plates up the back, and a heavy tail ending in four long spikes (the
## thagomizer), which is what it fights with.
##
## Pose keys, besides the beasts' (see beast.gd): "swing" (-1 to 1: the tail raised high to
## strike, at rest, or lashed out level behind it) and "flush" (0 to 1, blood rushes into the
## plates and they burn red, like the triceratops's frill).


func _init() -> void:
	blen = 12.0
	bodyh = 7.0
	legh = 7.0
	legw = 3.4
	gait = 10.0
	hoff = Vector2(2.0, 6.0)
	turn = 0.6
	hsc = 0.95
	neckw = 0.8
	shadow = 20.0
	tall = 14.0
	hefty = true
	K = 1.2


func beast_poses() -> Dictionary:
	return {
		"ready": {"maw": 0.0, "sink": 1.0, "swing": -0.2},
		"windup": {"rise": 0.0, "paw": 0.0, "maw": 0.3, "swing": -1.0, "lunge": 0},
		"slash": {"maw": 0.2, "dip": 0.2, "paw": 0.0, "swing": 1.0, "lunge": -3},
		"lowwind": {"swing": -0.6, "dip": 0.4},
		"slash_up": {"rise": 0.0, "paw": 0.0, "swing": 0.8, "toss": 0.3},
		"thrust_wind": {"swing": -0.8},
		"thrust": {"maw": 0.2, "dip": 0.3, "swing": 1.0, "lunge": -3},
		"crit_ready": {"rise": 0.15, "maw": 0.6, "toss": 0.4, "swing": -0.6, "flush": 1.0},
		"hurt": {"swing": 0.2},
	}


## The plates, two rows of them, behind the line of the back; the far row darker.
func behind() -> void:
	var fl := clampf(float(p.get("flush", 0.0)), 0.0, 1.0)
	var pk: Color = (f.pal["plate"] as Color).lerp(f.pal["flush"], fl)
	for row in 2:
		var off := 1.6 if row == 0 else 0.0
		var k: Color = pk.darkened(0.3) if row == 0 else pk
		for i in 5:
			var u := (i + 0.25 + off * 0.32) / 5.2
			var base := spine(u) + Vector2(0, 1.0)
			var hgt := (3.6 + sin(u * PI) * 5.6) * (0.85 if row == 0 else 1.0)
			var lean := Vector2(-0.35 - hf * 0.08, -1.0).normalized()
			var top := base + lean * hgt
			var mid := base + lean * hgt * 0.5
			var w := 1.1 + sin(u * PI) * 1.1
			poly([base + Vector2(-w * 0.6, 0.0), mid + Vector2(-w, 0.0), top, mid + Vector2(w, 0.0), base + Vector2(w * 0.6, 0.0)], k)
			if row == 1:
				dln(base, top + lean * -1.0, k.darkened(0.25), 0.5)
				if fl > 0.0:
					dln(mid + Vector2(w * 0.5, 0.0), top + lean * -0.6, k.lightened(0.3), 0.4)


## A point on the ridge of the back, u from 0 (the shoulders) to 1 (the root of the tail).
func spine(u: float) -> Vector2:
	var x := lerpf(blen - 3.0, -blen + 1.0, u)
	var y := cy - bodyh * 0.6 - sin(clampf(u * 1.15, 0.0, 1.0) * PI) * 4.0 + u * 1.6
	return Vector2(x, y)


## The body: arched highest over the hips, deep in the belly, pale beneath.
func body() -> void:
	var pts: Array = []
	for i in 9:
		pts.append(spine(i / 8.0) + Vector2(0, 0.6))
	pts.append(Vector2(-blen - 1.0, cy + 1.0))
	pts.append(Vector2(-blen + 2.0, cy + bodyh))
	pts.append(Vector2(blen - 3.0, cy + bodyh - 0.6))
	pts.append(Vector2(blen + 0.6, cy + 1.0))
	pts.reverse()
	poly(pts, "fur")
	dpoly([Vector2(-blen + 2.6, cy + bodyh - 1.6), Vector2(blen - 3.4, cy + bodyh - 2.0), Vector2(blen - 3.2, cy + bodyh - 0.8), Vector2(-blen + 2.6, cy + bodyh - 0.4)], "belly")
	# the hide: a few dark bands over the back, and knobs along the flank
	for i in 4:
		var s := spine(0.2 + i * 0.2)
		dln(s + Vector2(0, 1.6), s + Vector2(1.6, 5.4 + (i % 2)), "fur2", 1.0)
	for q: Vector2 in [Vector2(-7.0, 0.6), Vector2(-2.0, 2.4), Vector2(3.0, 1.0), Vector2(7.0, 2.6)]:
		ddot(Vector2(q.x, cy + q.y), 0.6, "fur2")


## The tail, heavy at the root, held off the ground; raised to strike, or lashed out level.
## The four spikes stand out from its tip, up and back.
func tail() -> void:
	var sw_ := clampf(float(p.get("swing", 0.0)), -1.0, 1.0)
	var r0 := Vector2(-blen + 1.0, cy - 1.0)
	var a0 := deg_to_rad(12.0 - sw_ * 34.0 if sw_ < 0.0 else 12.0 - sw_ * 10.0)
	var curl := deg_to_rad(-8.0 - maxf(0.0, -sw_) * 16.0 + maxf(0.0, sw_) * 8.0 + sin(f.t * 2.0) * 2.0)
	var seg := 5.0 + maxf(0.0, sw_) * 0.8
	var d := Vector2(-1, 0).rotated(a0)
	var pts := [r0]
	var q := r0
	for i in 4:
		q += d * seg
		pts.append(q)
		d = d.rotated(-curl)
	var ws := [6.6, 4.8, 3.2, 2.0]
	for i in 4:
		ln(pts[i], pts[i + 1], "fur" if i < 3 else "fur2", ws[i])
	dln(pts[1], pts[3], "fur2", 0.8)
	# the spikes: two pairs, near and far
	var tip: Vector2 = pts[4]
	var back_: Vector2 = (tip - (pts[3] as Vector2)).normalized()
	var upn := Vector2(back_.y, -back_.x)
	if upn.y > 0.0:
		upn = -upn
	for k in 2:
		var at: Vector2 = (pts[3] as Vector2).lerp(tip, 0.45 + k * 0.5)
		for side in [0.6, -0.6]:
			var out: Vector2 = (upn * side + back_ * 0.7).normalized() if side > 0.0 else (upn * 0.3 + back_ * 0.9).normalized()
			var c0: Variant = "horn" if side > 0.0 else dk("horn", 0.3)
			poly([at + back_ * 0.8, at - back_ * 0.8, at + out * 5.6], c0)
	f._tip = tp(tip + back_ * 3.0)


## The head: small and low, a horny beak, a little eye.
func head_() -> void:
	poly(hoval(hc, 3.0, 2.4), "fur")
	poly([R(hc + Vector2(1.0, -2.0)), R(hc + Vector2(4.8, -0.6)), R(hc + Vector2(5.4, 1.0)), R(hc + Vector2(1.0, 1.4))], "fur")
	poly([R(hc + Vector2(4.0, -0.8)), R(hc + Vector2(5.8, 0.0)), R(hc + Vector2(5.6, 1.4)), R(hc + Vector2(4.0, 1.2))], "horn")
	jaw(hc + Vector2(1.0, 1.2), 4.4)
	eye_at(hc + Vector2(1.0, -0.6), 0.6)
	dln(R(hc + Vector2(-0.4, -1.8)), R(hc + Vector2(2.2, -1.6)), "fur2", 0.6)


## Hooves: broad, round, with blunt toenails.
func paw(ft: Vector2, rear: bool) -> void:
	var k: Variant = dk("paw", 0.25) if rear else "paw"
	poly([ft + Vector2(-2.0, -1.8), ft + Vector2(2.0, -1.8), ft + Vector2(2.6, 0.0), ft + Vector2(-2.2, 0.0)], k)
	for x in [-0.6, 0.8, 2.0]:
		ddot(ft + Vector2(x, -0.4), 0.5, "horn")
