extends "res://scripts/characters/character.gd"
## A kasa-obake: an old oil-paper umbrella come to life. Folded shut, its red paper is its
## body, with one big eye in the middle and a wide mouth with a long tongue lolling out;
## two thin little arms stick out of the folds, and its handle is a single hairy leg on a
## wooden geta. It hops everywhere. Opened, it spreads into a dome, and it can spin.
## Replaces draw().
##
## Pose keys: "open" (0 to 1, the canopy spread), "spin" (the ribs whirl round), "hop" (0 to
## 1, the leg bent to spring), "tilt" (degrees, the whole umbrella leaning, positive
## forward), "tongue" (px the tongue shoots out; 0 lets it loll), "tang" (degrees it aims,
## positive down), "maw" (0 to 1), "arm" / "arm2" (degrees of the near and far little arm),
## "wide" (the eye stretched wide), "squint", "down" (fallen on its side).


func _init() -> void:
	shadow = 8.0


func poses() -> Dictionary:
	return {
		"idle": {"arm": 30.0, "arm2": 150.0}, "ready": {"hop": 0.3, "arm": -10.0, "arm2": 190.0, "tilt": 6.0},
		"run": {"hop": 0.6, "tilt": 12.0, "arm": 60.0, "arm2": 120.0}, "run2": {"hop": 0.1, "tilt": 8.0, "arm": 40.0, "arm2": 140.0},
		"windup": {"hop": 0.5, "tilt": -12.0, "maw": 0.8, "arm": -60.0, "arm2": 220.0},
		"slash": {"tilt": 18.0, "maw": 1.0, "tongue": 22.0, "tang": 10.0, "arm": 10.0, "arm2": 170.0},
		"lowwind": {"hop": 0.8, "tilt": 4.0, "maw": 0.5},
		"slash_up": {"tilt": 10.0, "maw": 1.0, "tongue": 20.0, "tang": -30.0, "arm": -40.0},
		"thrust_wind": {"hop": 0.6, "tilt": -8.0, "maw": 0.7, "arm": -30.0},
		"thrust": {"tilt": 16.0, "maw": 1.0, "tongue": 26.0, "tang": 0.0},
		"hurt": {"tilt": -18.0, "maw": 0.6, "squint": true, "arm": -80.0, "arm2": 240.0},
		"dodge": {"hop": 0.4, "tilt": -16.0, "arm": -60.0, "arm2": 230.0},
		"crit_ready": {"open": 1.0, "hop": 0.2, "maw": 1.0, "wide": true, "arm": -60.0, "arm2": 240.0},
		"crit_dash": {"hop": 0.6, "tilt": 14.0, "maw": 0.6}, "charge": {"hop": 0.6, "tilt": 16.0, "maw": 0.6},
		"through": {"open": 1.0, "spin": true, "tilt": 10.0, "maw": 1.0},
		"jump": {"hop": 0.0, "tilt": 4.0, "arm": -50.0, "arm2": 230.0}, "plunge": {"tilt": 30.0, "maw": 1.0, "tongue": 18.0, "tang": 40.0},
		"flick": {"tilt": 8.0, "maw": 0.8, "tongue": 16.0, "tang": -10.0}, "crouch_low": {"hop": 1.0, "tilt": 6.0},
		"fallen": {"down": 1.0, "squint": true},
	}


# The paper's outline, tip to handle, down its near side: folded shut, and spread open.
const SHUT := [Vector2(0, -34), Vector2(1.6, -31), Vector2(3.2, -27), Vector2(4.8, -23), Vector2(6.0, -19),
	Vector2(6.6, -15), Vector2(6.2, -12), Vector2(4.4, -10.2), Vector2(1.4, -9.4)]
const SPREAD := [Vector2(0, -28.5), Vector2(4.0, -28.0), Vector2(7.6, -26.6), Vector2(10.8, -24.4), Vector2(13.2, -21.6),
	Vector2(14.8, -18.6), Vector2(15.2, -17.2), Vector2(8.0, -18.0), Vector2(1.4, -18.6)]


func draw(pose: Dictionary, cc: Color, flat: bool) -> void:
	p = animate(pose)
	col = cc
	mono = flat
	var op := clampf(float(p.get("open", 0.0)), 0.0, 1.0)
	var hop := clampf(float(p.get("hop", 0.0)), 0.0, 1.0)
	var down := clampf(float(p.get("down", 0.0)), 0.0, 1.0)
	var maw := clampf(float(p.get("maw", 0.0)), 0.0, 1.0)
	var bob := sin(f.t * 4.0) * 0.5 * (1.0 - down)
	f._pivot = Vector2(0, -1)
	f._rot += deg_to_rad(float(p.get("tilt", 0.0)) + down * -84.0)
	f._base.y += down * 3.0
	var o := Vector2(0, hop * 4.0 - bob)  # the body's offset: down as the leg bends
	# the leg: a hairy shin from the handle to the geta, bent at the knee to hop
	var top := Vector2(0, -9.4) + o
	var ft := Vector2(0, -1.6)
	var knee := top.lerp(ft, 0.5) + Vector2(hop * 3.0 + 0.4, 0)
	ln(top, knee, "leg", 1.8)
	ln(knee, ft, "leg", 1.6)
	if not mono:
		for i in 3:
			var u := top.lerp(knee, 0.3 + i * 0.25)
			dln(u, u + Vector2(-1.2, 0.5), dk("leg", 0.3), 0.4)
	# the geta: a wooden board on two teeth, the thong between the toes
	poly([ft + Vector2(-3.0, -0.6), ft + Vector2(3.4, -0.6), ft + Vector2(3.4, 0.6), ft + Vector2(-3.0, 0.6)], "geta")
	ln(ft + Vector2(-1.8, 0.6), ft + Vector2(-1.8, 1.6), "geta", 1.0)
	ln(ft + Vector2(1.8, 0.6), ft + Vector2(1.8, 1.6), "geta", 1.0)
	dot(ft + Vector2(0.8, -0.9), 1.0, "leg")
	dln(ft + Vector2(0.6, -1.4), ft + Vector2(1.6, -0.6), "thong", 0.5)
	# the far little arm, behind the paper
	_arm(Vector2(-4.6, -15.0).lerp(Vector2(-1.0, -14.0), op) + o, float(p.get("arm2", 150.0)), true)
	# the shaft, seen below the canopy when it is open
	if op > 0.05:
		ln(Vector2(0, -19.0) + o, top, "rib", 1.2)
	# the paper: shut, or spread into a dome
	var side: Array = []
	for i in SHUT.size():
		side.append((SHUT[i] as Vector2).lerp(SPREAD[i], op) + o)
	var outline: Array = side.duplicate()
	for i in range(SHUT.size() - 1, -1, -1):
		var q: Vector2 = side[i]
		outline.append(Vector2(-q.x + 2.0 * o.x, q.y))
	poly(outline, "paper")
	if not mono:
		_folds(side, op, o)
	# the finial on the tip
	var tip: Vector2 = side[0]
	ln(tip, tip + Vector2(0, -2.4), "rib", 1.0)
	dot(tip + Vector2(0, -2.6), 0.8, "rib")
	# the eye and the mouth
	var E := Vector2(1.6, -21.0).lerp(Vector2(2.6, -23.6), op) + o
	var M := Vector2(3.6, -14.4).lerp(Vector2(9.0, -18.8), op) + o
	_eye_(E, down)
	_mouth(M, maw, down)
	_arm(Vector2(5.4, -15.0).lerp(Vector2(1.0, -14.0), op) + o, float(p.get("arm", 30.0)), false)


## The creases of the folded paper, or the ribs of the spread canopy (whirling with "spin").
func _folds(side: Array, op: float, o: Vector2) -> void:
	if op < 0.5:
		for k in 3:
			var x := -3.6 + k * 3.0
			dln(Vector2(x * 0.3, -31.0) + o, Vector2(x, -12.0) + o, "paper2", 0.6)
		dln(Vector2(-5.6, -11.6) + o, Vector2(5.6, -11.6) + o, "paper2", 0.8)  # the tie round the folds
		dln(Vector2(-4.0, -10.4) + o, Vector2(4.0, -10.4) + o, "band", 0.9)
		return
	var ph: float = f.t * 14.0 if p.get("spin", false) else 0.3
	var top: Vector2 = side[0]
	for k in 8:
		var a := ph + k * TAU / 8.0
		if cos(a) < -0.1:
			continue  # this rib is round the far side
		var x := sin(a) * 15.0
		var rim := Vector2(x, -17.4 + absf(sin(a)) * -0.4) + o
		dln(top, rim, "paper2", 0.6)
		dln(rim, Vector2(0, -18.8) + o, "rib", 0.4)
	dln(Vector2(-15.0, -17.4) + o, Vector2(15.0, -17.4) + o, "band", 0.8)


## The one big eye: white, a dark iris looking ahead, a heavy lid.
func _eye_(e: Vector2, down: float) -> void:
	f._eye = tp(e)
	if p.get("squint", false) or down > 0.5:
		dln(e + Vector2(-2.2, 0.0), e + Vector2(2.2, -0.2), "lid", 0.8)
		return
	var r := 2.8 if p.get("wide", false) else 2.3
	dot(e, r, "eyew")
	ddot(e + Vector2(0.7, 0.2), r * 0.5, "iris")
	ddot(e + Vector2(0.9, 0.2), r * 0.24, Color(0.05, 0.02, 0.02))
	if not p.get("wide", false):
		dln(e + Vector2(-2.4, -1.2), e + Vector2(2.4, -1.4), "lid", 0.7)


## The wide mouth and its tongue: lolling down, or shot out "tongue" px along "tang".
func _mouth(m: Vector2, maw: float, down: float) -> void:
	var ml := Vector2(-2.6, 0.4)
	if maw > 0.15:
		poly([m + ml, m + Vector2(2.2, -0.6), m + Vector2(2.4, 0.4 + maw * 1.6), m + Vector2(-1.8, 0.8 + maw * 1.4)], "mouth")
		dln(m + Vector2(0.4, -0.4), m + Vector2(0.4, 0.4), "teeth", 0.5)
	else:
		dln(m + ml, m + Vector2(2.4, -0.4), "mouth", 0.8)
	var out := float(p.get("tongue", 0.0))
	var t0 := m + Vector2(0.8, 0.6 + maw * 0.6)
	var pts: Array = []
	if out > 0.5:
		var d := Vector2.from_angle(deg_to_rad(float(p.get("tang", 10.0))))
		var nrm := d.orthogonal()
		for i in 9:
			var k := i / 8.0
			pts.append(t0 + d * out * k + nrm * sin(k * PI) * 2.0 + nrm * sin(f.t * 16.0 - k * 6.0) * 0.6 * k)
	elif down < 0.5:
		var s := sin(f.t * 3.0) * 0.6
		pts = [t0, t0 + Vector2(0.8, 1.6), t0 + Vector2(0.6 + s * 0.4, 3.4), t0 + Vector2(-0.2 + s, 5.0)]
	if pts.is_empty():
		return
	for i in pts.size() - 1:
		ln(pts[i], pts[i + 1], "tongue", lerpf(1.8, 1.3, i / float(pts.size() - 1)))
	var q: Vector2 = pts[pts.size() - 1]
	dot(q, 1.1, "tongue")
	dln(pts[0], pts[pts.size() - 2].lerp(q, 0.5), dk("tongue", 0.25), 0.4)
	f._tip = tp(q)


## A thin little arm out of the folds, three fingers at the end, aimed "deg" degrees.
func _arm(from: Vector2, deg: float, rear: bool) -> void:
	var d := Vector2.from_angle(deg_to_rad(deg))
	var el := from + d * 3.0 + Vector2(0, 1.0)
	var hd := el + d.rotated(0.4) * 3.0
	var k: Variant = dk("leg", 0.3) if rear else "leg"
	ln(from, el, k, 1.0)
	ln(el, hd, k, 0.9)
	for i in 3:
		ln(hd, hd + d.rotated((i - 1) * 0.6) * 1.4, k, 0.6)
