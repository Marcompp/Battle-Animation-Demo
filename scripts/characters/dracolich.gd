extends "res://scripts/characters/beast.gd"
## A dracolich: a dragon's skeleton walking again. A long bony neck and tail of vertebrae,
## a horned skull with green fire in the sockets, a ribcage with a soul burning in it, and
## wings that are only finger bones and rags of membrane. It comes apart when it dies.
##
## Pose keys beyond beast.gd's: "flap" (0 to 1, the wings raised and spread) and "fire"
## (0 to 1, green flame in the jaws and the ribs, for its breath).

var fire := 0.0


func _init() -> void:
	hefty = true
	bones = true
	tall = 18.0
	shadow = 18.0
	K = 1.5
	blen = 10.0
	bodyh = 4.6
	legh = 9.5
	legw = 1.4
	gait = 11.0
	hoff = Vector2(7.0, -9.0)
	hsc = 1.15
	turn = 0.9


func beast_poses() -> Dictionary:
	return {
		"idle": {"flap": 0.15}, "ready": {"maw": 0.3, "sink": 1.0, "flap": 0.3},
		"run": {"gallop": true, "flap": 0.6}, "run2": {"gallop": true, "flap": 0.8},
		"windup": {"rise": 0.35, "maw": 0.8, "paw": 1.0, "flap": 0.9},
		"slash": {"lunge": 7, "maw": 1.0, "dip": 0.6, "paw": 0.6, "flap": 0.5},
		"crit_ready": {"rise": 0.5, "maw": 1.0, "toss": 0.5, "flap": 1.0, "fire": 0.7},
		"hurt": {"flap": 0.2},
		"dodge": {"flap": 1.0, "rise": 0.3},
		"jump": {"flap": 1.0}, "plunge": {"flap": 0.8},
	}


func draw(pose: Dictionary, cc: Color, flat: bool) -> void:
	fire = clampf(float(pose.get("fire", 0.0)), 0.0, 1.0)
	super(pose, cc, flat)


## The far wing, behind everything.
func behind() -> void:
	_wing(Vector2(blen - 5.0, cy - bodyh + 0.5) + Vector2(-1.5, -1.0), true)


## The near wing, raised over the back so the ribs show under it.
func front() -> void:
	_wing(Vector2(blen - 5.0, cy - bodyh + 0.5), false)


## A wing: an arm bone up from the shoulder, three long finger bones fanned out from the
## wrist, and torn membrane between them. "flap" raises and spreads it.
func _wing(sh0: Vector2, rear: bool) -> void:
	var fl := clampf(float(p.get("flap", 0.0)), 0.0, 1.0) * (1.0 - down)
	var beat := sin(f.t * (10.0 if gal else 2.0)) * (0.12 if gal else 0.04)
	var a0 := deg_to_rad(lerpf(-120.0, -80.0, fl)) + beat
	var wrist := sh0 + Vector2.from_angle(a0) * (7.0 + fl * 3.0)
	var bone: Variant = "bone2" if rear else "bone"
	var tips: Array[Vector2] = []
	for i in 3:
		tips.append(wrist + Vector2.from_angle(a0 - deg_to_rad(110.0 - i * 30.0 - fl * 20.0)) * (14.0 - i * 2.5 + fl * 4.0))
	var memb: Variant = "wing2" if rear else "wing"
	for i in 2:
		var u := tips[i]
		var v := tips[i + 1]
		var sag := wrist.lerp(u.lerp(v, 0.5), 0.55) + Vector2(0, 2.5)
		poly([wrist, u, u.lerp(sag, 0.4) + Vector2(0.6, 1.2), sag, v.lerp(sag, 0.5) + Vector2(-0.4, 1.0), v], memb)
	poly([wrist, tips[2], tips[2].lerp(sh0, 0.5) + Vector2(1.0, 3.0), sh0 + Vector2(-2.0, 1.0)], memb)
	ln(sh0, wrist, bone, 1.6)
	dot(wrist, 1.1, bone)
	for t0 in tips:
		ln(wrist, t0, bone, 0.9)
		dot(t0, 0.6, bone)


## The body is a spine and a ribcage, with the soul burning green inside it.
func body() -> void:
	var sp0 := Vector2(-blen, cy - bodyh * 0.6)
	var sp1 := Vector2(blen - 1.0, cy - bodyh * 0.9)
	# the soul
	if not mono:
		var gl := 0.45 + fire * 0.45 + sin(f.t * 4.0) * 0.08
		dot(Vector2(1.0, cy + 0.6), 3.6 + fire * 1.6, Color(0.35, 1.0, 0.55, 0.25 * gl))
		dot(Vector2(1.0, cy + 0.8), 2.0 + fire, Color(0.45, 1.0, 0.6, 0.75 * gl))
		dot(Vector2(1.2, cy + 0.6), 0.9 + fire * 0.5, Color(0.85, 1.0, 0.9, gl))
	# ribs: arcs hanging from the spine
	for i in 6:
		var x := -5.0 + i * 2.6
		var top := sp0.lerp(sp1, (x + blen) / (2.0 * blen - 1.0))
		var deep := bodyh * (1.5 - absf(i - 2.5) * 0.18)
		var mid := top + Vector2(-1.4, deep * 0.6)
		var bot := top + Vector2(0.4, deep)
		ln(top, mid, "bone", 1.1)
		ln(mid, bot, "bone", 1.0)
	# the breastbone, the hips
	ln(Vector2(-3.0, cy + bodyh * 0.95), Vector2(blen - 1.0, cy + bodyh * 0.7), "bone2", 1.0)
	poly([Vector2(-blen - 1.0, cy - bodyh * 0.9), Vector2(-blen + 3.6, cy - bodyh * 0.8), Vector2(-blen + 3.0, cy + bodyh * 0.4), Vector2(-blen - 0.6, cy + bodyh * 0.2)], "bone")
	ddot(Vector2(-blen + 1.4, cy - bodyh * 0.2), 0.8, "rot")
	# the spine, knob by knob
	for i in 9:
		var q := sp0.lerp(sp1, i / 8.0)
		dot(q, 1.4, "bone")
		ln(q, q + Vector2(-0.6, -2.0), "bone", 0.8)
	poly([sp1 + Vector2(-1.6, -0.8), sp1 + Vector2(1.8, -0.8), sp1 + Vector2(1.6, 3.4), sp1 + Vector2(-1.4, 3.4)], "bone")


## The neck: a chain of vertebrae arching up from the shoulders to the back of the skull.
func neck_() -> void:
	var a := Vector2(blen - 1.0, cy - bodyh * 0.9)
	var b := R(hc + Vector2(-2.6, 0.6))
	var c := a.lerp(b, 0.5) + Vector2(-2.5, -2.0)
	for i in 8:
		var u := i / 7.0
		var q := a.lerp(c, u).lerp(c.lerp(b, u), u)
		dot(q, 1.6 - u * 0.4, "bone")
		dln(q + Vector2(-0.4, -1.2), q + Vector2(-1.2, -2.4), "bone2", 0.6)


## The tail: vertebrae all the way down, ending in a spade of bone.
func tail() -> void:
	var r0 := Vector2(-blen - 0.5, cy - bodyh * 0.6)
	var prev := r0
	for i in 10:
		var u := (i + 1) / 10.0
		var q := r0 + Vector2(-u * 18.0 - hf * u * 0.5, u * u * 10.0 + sin(f.t * 2.0 - u * 3.0) * u * 1.4)
		q.y = minf(q.y, -1.0)
		ln(prev, q, "bone2", 1.0)
		dot(q, 1.3 - u * 0.6, "bone")
		prev = q
	poly([prev + Vector2(1.0, -1.6), prev + Vector2(-3.4, 0.0), prev + Vector2(1.0, 1.6)], "bone")


## A leg of bare bones, ending in a clawed foot.
func limb(top: Vector2, phase: float, fore: bool, rear: bool) -> void:
	var k: Variant = "bone2" if rear else "bone"
	var ft := foot_at(top, phase, fore)
	var pw := clampf(float(p.get("paw", 0.0)), 0.0, 1.0) * (1.0 - down)
	if fore and not rear and pw > 0.05:
		ft = top.lerp(top + Vector2(legh * 0.9, -2.0), pw).lerp(ft, 1.0 - pw)
	var kn := top.lerp(ft, 0.5) + Vector2(-2.0 if fore else 2.4, 0.0)
	dot(top, 1.8, k)
	ln(top, kn, k, 1.5)
	dot(kn, 1.0, k)
	ln(kn, ft + Vector2(0, -0.8), k, 1.1)
	for i in 3:
		ln(ft + Vector2(-0.6, -0.8), ft + Vector2(0.6 + i * 1.0, 0.0), k, 0.7)


## The skull: long-snouted, swept-back horns, empty sockets with green fire in them, and a
## jaw of bare teeth; green flame spills out of it with "fire".
func head_() -> void:
	var mx := clampf(maw, 0.0, 1.2)
	if (mx > 0.3 and fire > 0.05) and not mono:
		for i in 3:
			ddot(R(hc + Vector2(5.0 + i * 1.6, 1.4 + mx)), 1.4 - i * 0.3, Color(0.4, 1.0, 0.55, 0.7 * fire))
	jaw(hc + Vector2(-0.4, 1.2), 6.2, "bone2")
	if mx > 0.2:
		for i in 4:
			dpoly([R(hc + Vector2(1.6 + i * 1.2, 1.3)), R(hc + Vector2(2.2 + i * 1.2, 1.3)), R(hc + Vector2(1.9 + i * 1.2, 0.3))], "bone")
	poly([R(hc + Vector2(-3.0, -1.6)), R(hc + Vector2(-0.6, -3.0)), R(hc + Vector2(3.6, -1.8)), R(hc + Vector2(6.6, -0.6)), R(hc + Vector2(6.8, 0.8)), R(hc + Vector2(-0.4, 1.4)), R(hc + Vector2(-2.8, 0.6))], "bone")
	for i in 4:
		dpoly([R(hc + Vector2(1.8 + i * 1.2, 0.9)), R(hc + Vector2(2.4 + i * 1.2, 0.9)), R(hc + Vector2(2.1 + i * 1.2, 2.0))], "bone")
	# the horns
	poly([R(hc + Vector2(-1.8, -2.2)), R(hc + Vector2(-0.6, -2.8)), R(hc + Vector2(-6.4, -5.0))], "bone2")
	poly([R(hc + Vector2(-2.6, -1.0)), R(hc + Vector2(-1.8, -1.8)), R(hc + Vector2(-6.0, -1.6))], dk("bone2", 0.2))
	# nose hole and the socket
	ddot(R(hc + Vector2(5.8, -0.4)), 0.4, "rot")
	var e := hc + Vector2(1.0, -1.0)
	ddot(R(e), 1.0, "rot")
	if not (p.get("squint", false) or down > 0.5):
		ddot(R(e + Vector2(0.2, 0.0)), 0.6, "soul")
		if not mono:
			dot(R(e + Vector2(-0.4, -0.6)), 0.5 + fire * 0.4, Color(0.6, 1.0, 0.7, 0.6))
