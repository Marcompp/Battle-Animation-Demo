extends "res://scripts/characters/beast.gd"
## The tarrasque of the old river legend: a beast as big as a hill, under a great domed
## shell set with bone spikes, on six short thick legs; a maned, horned head with a mouth
## full of teeth, and a scaly tail ending in a barb.
##
## Pose keys beyond beast.gd's: "sting" (0 to 1, the tail arched up over the shell, barb
## forward), "stab" (0 to 1, the arched tail driven down at the foe), "tuck" (0 to 1, head, legs and tail drawn into the shell) and "roll" (degrees
## the tucked shell has turned).

var tk := 0.0


func _init() -> void:
	hefty = true
	tall = 22.0
	shadow = 18.0
	K = 1.75
	blen = 13.0
	bodyh = 8.0
	legh = 6.0
	legw = 3.4
	gait = 9.0
	hoff = Vector2(3.5, 1.0)
	hsc = 1.45
	neckw = 1.2
	turn = 0.8


func beast_poses() -> Dictionary:
	return {
		"ready": {"maw": 0.2, "sink": 0.6, "sting": 0.15},
		"windup": {"rise": 0.25, "maw": 0.7, "paw": 0.0, "sting": 0.4},
		"slash": {"lunge": 6, "maw": 1.0, "dip": 0.5, "paw": 0.0},
		"slash_up": {"lunge": 4, "maw": 1.0, "toss": 0.6, "rise": 0.15, "paw": 0.0},
		"crit_ready": {"rise": 0.3, "maw": 1.0, "toss": 0.5, "sting": 0.7},
		"thrust_wind": {"sting": 0.8, "lunge": -3, "maw": 0.4},
		"thrust": {"sting": 1.0, "stab": 1.0, "lunge": 5, "maw": 0.8},
	}


func draw(pose: Dictionary, cc: Color, flat: bool) -> void:
	p = animate(pose)
	col = cc
	mono = flat
	tk = clampf(float(p.get("tuck", 0.0)), 0.0, 1.0)
	hf = float(p.get("hair", 0.0)) + sin(f.t * 7.0) * 0.6
	gal = bool(p.get("gallop", false)) and tk < 0.5
	ph = f.t * gait if gal else 0.0
	down = clampf(float(p.get("down", 0.0)), 0.0, 1.0)
	hop = 0.0
	rise = clampf(float(p.get("rise", 0.0)), 0.0, 1.0) * (1.0 - down) * (1.0 - tk)
	maw = float(p.get("maw", 0.0)) * (1.0 - tk)
	f._base.x += float(p.get("lunge", 0.0)) * K
	var lift := lerpf(legh * (1.0 - down * 0.7), -1.2, tk) + bodyh
	cy = -lift + float(p.get("sink", 0.0)) * (1.0 - down) * (1.0 - tk) + sin(f.t * 2.0) * 0.25 * (1.0 - tk)
	if gal:
		cy -= absf(sin(ph)) * 0.8
	if tk > 0.0:
		f._pivot = Vector2(0.0, cy) * K
		f._rot += deg_to_rad(float(p.get("roll", 0.0)))
	else:
		f._pivot = Vector2(-blen + 1.0, 0.0) * K
		f._rot += -rise * deg_to_rad(20.0) + down * deg_to_rad(4.0)
	neck = Vector2(blen - 3.0, cy - bodyh * 0.2)
	hc = Vector2(blen + hoff.x, cy - bodyh * 0.5 + hoff.y).lerp(Vector2(blen - 4.0, cy + 1.0), tk)
	ang = (float(p.get("dip", 0.0)) * 0.5 - float(p.get("toss", 0.0)) * 0.55) * turn
	if down > 0.5:
		ang = 0.3
	f._tip = tp(R(hc + Vector2(5.0, 1.5)))
	f._eye = tp(R(hc))
	if tk < 0.7:
		tail()
		limb(Vector2(-blen + 3.0, cy + bodyh * 0.5), ph + 0.6, false, true)
		limb(Vector2(0.5, cy + bodyh * 0.6), ph + 2.0, false, true)
		limb(Vector2(blen - 3.5, cy + bodyh * 0.5), ph + PI, true, true)
	if tk < 0.9:
		neck_()
		head_()
	body()
	if tk < 0.7:
		limb(Vector2(-blen + 3.6, cy + bodyh * 0.5), ph, false, false)
		limb(Vector2(-0.5, cy + bodyh * 0.6), ph + PI + 1.4, false, false)
		limb(Vector2(blen - 3.0, cy + bodyh * 0.5), ph + PI + 0.6, true, false)
	elif not mono:
		# the shell shut: dark gaps where the head and legs went in
		for x: float in [-8.0, 0.0, 8.0]:
			ddot(Vector2(x, cy + bodyh * 0.75), 1.6, dk("shell2", 0.4))


## A short thick leg ending in a broad clawed foot; shorter as it tucks in.
func limb(top: Vector2, phase: float, fore: bool, rear: bool) -> void:
	var k: Variant = dk("fur", 0.25) if rear else "fur"
	var ft := foot_at(top, phase, fore)
	ft = ft.lerp(top + Vector2(0, 1.0), tk)
	var kn := top.lerp(ft, 0.5) + Vector2(-1.2 if fore else 1.2, 0.0)
	ln(top + Vector2(0, -1.5), kn, k, legw + 1.6)
	ln(kn, ft + Vector2(0, -0.8), k, legw + 0.6)
	poly([ft + Vector2(-2.2, -1.8), ft + Vector2(1.8, -1.8), ft + Vector2(3.0, 0.0), ft + Vector2(-2.4, 0.0)], dk("paw", 0.25) if rear else "paw")
	for i in 3:
		dln(ft + Vector2(0.6 + i * 0.9, -0.3), ft + Vector2(1.4 + i * 0.9, 0.2), "claw", 0.6)


## The shell: a high dome of plates over a pale scaly underside, with bone spikes along
## its curve and one ridge of bigger ones down the middle.
func body() -> void:
	var c0 := Vector2(0, cy)
	# the underside, between the legs
	poly([c0 + Vector2(-blen + 1.0, bodyh * 0.3), c0 + Vector2(blen - 1.0, bodyh * 0.3), c0 + Vector2(blen - 3.0, bodyh * 0.85), c0 + Vector2(-blen + 3.0, bodyh * 0.85)], "belly")
	var dome: Array = []
	for i in 15:
		var a := PI + PI * i / 14.0
		dome.append(c0 + Vector2(cos(a) * (blen + 1.5), sin(a) * (bodyh + 3.0) + bodyh * 0.45))
	poly(dome, "shell")
	# the plates of the shell
	for i in 4:
		var x := -9.0 + i * 6.0
		dpoly([c0 + Vector2(x - 2.4, -bodyh * 0.6), c0 + Vector2(x, -bodyh * 1.15 + absf(i - 1.5) * 1.2), c0 + Vector2(x + 2.4, -bodyh * 0.6), c0 + Vector2(x, -bodyh * 0.1)], "shell2")
	dln(c0 + Vector2(-blen - 1.0, bodyh * 0.45), c0 + Vector2(blen + 1.0, bodyh * 0.45), dk("shell2", 0.2), 1.4)
	# spikes all round the rim and up the crest
	for i in range(1, 14):
		var a := PI + PI * i / 14.0
		var at := c0 + Vector2(cos(a) * (blen + 1.5), sin(a) * (bodyh + 3.0) + bodyh * 0.45)
		var out := Vector2(cos(a) * 0.7, sin(a)).normalized()
		var hgt := 3.6 if i % 2 == 0 else 2.2
		poly([at - out.orthogonal() * 1.2, at + out * hgt, at + out.orthogonal() * 1.2], "spike")
		dln(at, at + out * hgt * 0.6, dk("spike", 0.3), 0.5)


## The tail: thick and scaly, sweeping back from under the shell; with "sting" it arches up
## over the back and the barb points forward over the head.
func tail() -> void:
	var s := clampf(float(p.get("sting", 0.0)), 0.0, 1.0)
	var stab := clampf(float(p.get("stab", 0.0)), 0.0, 1.0)
	var r0 := Vector2(-blen + 1.0, cy + bodyh * 0.2)
	var pts: Array[Vector2] = []
	for i in 7:
		var k := i / 6.0
		var low := r0 + Vector2(-k * 14.0 - hf * k * 0.4, k * 4.0 + sin(f.t * 2.0 - k * 2.0) * k * 0.8)
		var a := lerpf(PI * 0.95, PI * 1.85, k)
		var high := Vector2(-2.0, cy - 2.0) + Vector2(cos(a) * (blen + 4.0 + k * 3.0), sin(a) * (bodyh + 6.0 + k * 3.0))
		var q := low.lerp(high, s * smoothstep(0.0, 0.35, k))
		q += Vector2(14.0, 10.0) * stab * k * k  # driven forward and down at the foe
		q.y = minf(q.y, -1.0)
		pts.append(q)
	for i in 6:
		ln(pts[i], pts[i + 1], "fur", 7.5 - i * 0.8)
	for i in range(1, 6):
		var d0 := (pts[i + 1] - pts[i]).normalized()
		dln(pts[i] - d0.orthogonal() * 1.4, pts[i] + d0.orthogonal() * 1.0, "fur2", 0.7)
	# the barb
	var d1 := (pts[6] - pts[5]).normalized()
	poly([pts[6] + d1.orthogonal() * 2.0, pts[6] + d1 * 5.0, pts[6] - d1.orthogonal() * 2.0], "spike")
	poly([pts[6] - d1 * 1.0, pts[6] - d1 * 2.4 + d1.orthogonal() * 2.8, pts[6] + d1 * 0.4], "spike")
	if s > 0.5:
		f._tip = tp(pts[6] + d1 * 5.0)


## The head: a lion's mane of rust-red spikes behind a broad horned reptile face, and jaws
## full of teeth.
func head_() -> void:
	var tsc := 1.0 - tk * 0.4
	# the mane
	var mane: Array = []
	for i in 12:
		var a := PI * 0.4 + TAU * i / 12.0 * 0.85
		var r := (4.6 if i % 2 == 0 else 3.2) * tsc
		mane.append(R(hc + Vector2(-1.4, -0.2) + Vector2(cos(a), sin(a)) * r + Vector2(-hf * 0.1, 0)))
	poly(mane, "mane")
	for i in 4:
		dln(R(hc + Vector2(-2.5, -3.0 + i * 1.8)), R(hc + Vector2(-5.0 - hf * 0.1, -3.4 + i * 2.2)), "mane2", 0.6)
	# skull and snout
	poly(hoval(hc, 2.8 * tsc, 2.6 * tsc, 10), "fur")
	poly([R(hc + Vector2(0.6, -1.8)), R(hc + Vector2(5.2, -0.8)), R(hc + Vector2(5.6, 1.0)), R(hc + Vector2(0.6, 1.2))], "fur")
	jaw(hc + Vector2(0.6, 1.0), 4.6, "fur")
	if maw > 0.25:
		for i in 3:
			dpoly([R(hc + Vector2(1.8 + i * 1.2, 1.1)), R(hc + Vector2(2.5 + i * 1.2, 1.1)), R(hc + Vector2(2.1 + i * 1.2, 2.2))], "teeth")
	# two horns curving forward over the brow, and a smaller pair behind
	poly([R(hc + Vector2(-0.2, -2.2)), R(hc + Vector2(1.2, -2.6)), R(hc + Vector2(3.6, -5.6)), R(hc + Vector2(2.2, -5.2))], "spike")
	poly([R(hc + Vector2(-2.0, -1.8)), R(hc + Vector2(-0.8, -2.4)), R(hc + Vector2(-2.6, -5.0))], dk("spike", 0.2))
	ddot(R(hc + Vector2(5.0, -0.4)), 0.4, "fur2")
	eye_at(hc + Vector2(1.6, -0.9), 0.7)
