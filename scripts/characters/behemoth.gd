extends "res://scripts/characters/beast.gd"
## The behemoth: a demon beast the size of a house, built like a bull with a mountain of a
## hump. A black mane, a head carried low under two huge horns that sweep forward, a pair of
## smaller ones curling back, stubby bat wings on the shoulders, a tail with a flame at its
## tip, and embers glowing in the cracks of a crimson hide.
##
## Pose keys beyond beast.gd's: "burn" (0 to 1, the cracks and the eyes blaze).

var burn := 0.0


func _init() -> void:
	hefty = true
	tall = 24.0
	shadow = 20.0
	K = 1.8
	blen = 11.5
	bodyh = 7.5
	legh = 6.0
	legw = 4.2
	gait = 10.0
	hoff = Vector2(2.5, 3.5)
	hsc = 1.6
	neckw = 1.3
	turn = 0.9


func beast_poses() -> Dictionary:
	return {
		"ready": {"maw": 0.2, "sink": 1.0, "dip": 0.2},
		"windup": {"rise": 0.35, "maw": 0.6, "paw": 0.0, "dip": 0.0, "toss": 0.3},
		"slash": {"lunge": 8, "maw": 0.6, "dip": 0.9, "paw": 0.0},
		"lowwind": {"lunge": -4, "dip": 1.0, "sink": 2.0, "maw": 0.3},
		"slash_up": {"lunge": 6, "maw": 0.8, "toss": 0.9, "rise": 0.2, "paw": 0.0},
		"thrust": {"lunge": 8, "maw": 0.6, "dip": 0.7},
		"crit_ready": {"rise": 0.45, "maw": 1.0, "toss": 0.5, "burn": 1.0, "paw": 0.0},
		"charge": {"gallop": true, "dip": 1.0, "hair": 6, "burn": 0.6},
		"crit_dash": {"gallop": true, "dip": 0.9, "hair": 7, "burn": 0.8},
	}


func draw(pose: Dictionary, cc: Color, flat: bool) -> void:
	burn = clampf(float(pose.get("burn", 0.0)), 0.0, 1.0)
	super(pose, cc, flat)


## The far wing, folded behind the hump.
func behind() -> void:
	_wing(Vector2(1.0, cy - bodyh - 3.0), true)


## The body: barrel, rump and a great hump over the shoulders, the belly paler, embers in
## the cracks; the near wing on top.
func body() -> void:
	poly(oval(Vector2(0, cy), blen, bodyh, 16), "fur")
	poly([Vector2(-6.0, cy - bodyh + 1.0), Vector2(-2.0, cy - bodyh - 3.5), Vector2(4.0, cy - bodyh - 6.0), Vector2(9.0, cy - bodyh - 3.4), Vector2(blen, cy - 1.0), Vector2(2.0, cy)], "fur")
	dpoly(oval(Vector2(1.0, cy + bodyh * 0.6), blen * 0.7, bodyh * 0.32, 12), "belly")
	# the mane along the hump and down the neck
	var mane: Array = [Vector2(-3.0, cy - bodyh - 1.6)]
	for i in 7:
		var x := -2.0 + i * 2.0
		var y := cy - bodyh - 4.4 + absf(i - 3.0) * 0.6
		mane.append(Vector2(x - 0.5 - hf * 0.2, y - (1.8 if i % 2 == 0 else 0.4)))
	mane.append(Vector2(blen + 1.0, cy - 1.0))
	mane.append(Vector2(blen - 2.0, cy - bodyh + 2.0))
	poly(mane, "mane")
	# embers in the cracks of the hide
	var ec := Color(1.0, 0.4 + burn * 0.4, 0.1, 0.4 + burn * 0.6)
	dln(Vector2(-7.0, cy - 2.0), Vector2(-4.0, cy + 1.0), ec, 0.6 + burn * 0.4)
	dln(Vector2(-4.0, cy + 1.0), Vector2(-5.0, cy + 3.0), ec, 0.6 + burn * 0.4)
	dln(Vector2(2.0, cy - 3.0), Vector2(4.0, cy), ec, 0.6 + burn * 0.4)
	dln(Vector2(4.0, cy), Vector2(7.0, cy + 1.0), ec, 0.6 + burn * 0.4)
	dln(Vector2(-9.0, cy + 2.0), Vector2(-8.0, cy + 4.0), ec, 0.5)
	_wing(Vector2(2.5, cy - bodyh - 3.6), false)


## A stubby bat wing on the shoulder: bone spars and a ragged membrane, half folded.
func _wing(r0: Vector2, rear: bool) -> void:
	var fl := 0.3 + (0.4 if gal else 0.0) + sin(f.t * (12.0 if gal else 1.8)) * (0.25 if gal else 0.05)
	var el := r0 + Vector2(-2.0, -5.0 - fl * 2.0)
	var t0 := el + Vector2(-7.0, -1.0 + fl * 2.0)
	var t1 := el + Vector2(-8.0, 3.0 + fl)
	var t2 := el + Vector2(-6.0, 6.0)
	var w: Variant = "wing2" if rear else "wing"
	poly([r0, el, t0, t0.lerp(t1, 0.5) + Vector2(1.6, 0.4), t1, t1.lerp(t2, 0.5) + Vector2(1.4, 0.0), t2, r0 + Vector2(-3.0, 1.0)], w)
	var spar: Variant = dk("wing", 0.4) if not rear else dk("wing2", 0.3)
	ln(r0, el, spar, 1.2)
	for q: Vector2 in [t0, t1, t2]:
		ln(el, q, spar, 0.7)
	poly([el + Vector2(-0.6, 0), el + Vector2(0.8, 0), el + Vector2(0.6, -2.0)], "horn")


## The tail: long and whip-thin, with a lick of flame at the end.
func tail() -> void:
	var r0 := Vector2(-blen + 0.5, cy - bodyh * 0.4)
	var pts: Array = [r0]
	for i in 4:
		var k := (i + 1) / 4.0
		pts.append(r0 + Vector2(-k * 9.0 - hf * k * 0.6, -k * 3.0 + k * k * 9.0 + sin(f.t * 3.0 - k * 2.0) * k * 1.2))
	ribbon(pts, "fur", 2.4, 1.0)
	var e: Vector2 = pts[4]
	var fl := sin(f.t * 14.0) * 0.4
	poly([e + Vector2(0.6, -0.6), e + Vector2(-2.0, -3.0 + fl), e + Vector2(-3.4, -0.2), e + Vector2(-1.4, 1.2)], Color(1.0, 0.45, 0.12))
	dpoly([e + Vector2(0.2, -0.4), e + Vector2(-1.6, -1.8 + fl), e + Vector2(-2.2, -0.2)], Color(1.0, 0.85, 0.35))


## A pillar of a leg, ending in a cloven black hoof.
func paw(ft: Vector2, rear: bool) -> void:
	var k: Variant = dk("paw", 0.25) if rear else "paw"
	poly([ft + Vector2(-2.0, -2.0), ft + Vector2(1.8, -2.0), ft + Vector2(2.6, 0.0), ft + Vector2(-2.0, 0.0)], k)
	dln(ft + Vector2(0.4, -1.4), ft + Vector2(0.6, 0.0), dk("paw", 0.5), 0.5)


## The head: broad and low, a heavy brow, a snout with fangs; the great horns rising from
## the crown and curving forward.
func head_() -> void:
	# the far great horn, behind the skull
	ribbon([R(hc + Vector2(0.4, -2.4)), R(hc + Vector2(-0.6, -4.2)), R(hc + Vector2(0.4, -5.9)), R(hc + Vector2(2.8, -6.6))], dk("horn", 0.3), 1.1 * hsc, 0.35)
	poly(hoval(hc, 3.4, 3.0, 10), "fur")
	poly([R(hc + Vector2(0.6, -2.0)), R(hc + Vector2(5.4, -0.6)), R(hc + Vector2(5.6, 1.6)), R(hc + Vector2(0.8, 1.8))], "fur")
	jaw(hc + Vector2(0.6, 1.6), 4.4, "fur")
	if maw > 0.25:
		dpoly([R(hc + Vector2(3.6, 1.6)), R(hc + Vector2(4.4, 1.6)), R(hc + Vector2(4.0, 3.0))], "teeth")
		dpoly([R(hc + Vector2(1.6, 1.6)), R(hc + Vector2(2.4, 1.6)), R(hc + Vector2(2.0, 2.8))], "teeth")
	# a tusk from the lower lip
	poly([R(hc + Vector2(4.2, 2.0)), R(hc + Vector2(5.0, 2.0)), R(hc + Vector2(5.8, -0.4))], "teeth")
	ddot(R(hc + Vector2(5.1, 0.0)), 0.5, "mane")
	# the brow, and the eye glowing under it
	poly([R(hc + Vector2(-0.6, -2.8)), R(hc + Vector2(3.4, -2.2)), R(hc + Vector2(3.2, -1.2)), R(hc + Vector2(-0.2, -1.6))], "fur2")
	var e := hc + Vector2(2.0, -1.0)
	if p.get("squint", false) or down > 0.5:
		dln(R(e + Vector2(-0.6, 0)), R(e + Vector2(0.6, 0.2)), "mane", 0.6)
	else:
		ddot(R(e), 0.7, "eye")
		if burn > 0.1 and not mono:
			dot(R(e), 1.4, Color(1.0, 0.7, 0.2, 0.35 * burn))
	# the great horn: up out of the crown, then curving forward to a point over the snout
	var hpts: Array = [R(hc + Vector2(1.6, -2.6)), R(hc + Vector2(0.8, -4.6)), R(hc + Vector2(2.0, -6.4)), R(hc + Vector2(4.6, -7.0))]
	ribbon(hpts, "horn", 1.25 * hsc, 0.4)
	dln(hpts[1], hpts[2], "horn2", 0.6)
	f._tip = tp(hpts[3])
