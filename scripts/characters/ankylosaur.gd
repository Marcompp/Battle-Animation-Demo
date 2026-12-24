extends "res://scripts/characters/beast.gd"
## An ankylosaurus, drawn to stand beside the stegosaur (stegosaur.gd) and the old triceratops,
## and as long as either, only lower: a broad, low dome of a shell, set with rows of bony plates
## and a ridge of spikes, great spikes jutting out along the flank, short thick legs, a wide
## wedge of a head armoured on top with horns at its back corners, and a long, stiff tail held
## low and level, ending in a great two-lobed club of bone, which is what it fights with.
## Like the stegosaur it strikes rump-first (CRITS "rear").
##
## Pose keys, besides the beasts' (see beast.gd): "swing" (-1 to 1, as the stegosaur's: the
## club raised high to strike, at rest, or swung out level behind it).


func _init() -> void:
	blen = 14.5
	bodyh = 6.6
	legh = 6.4
	legw = 4.6
	gait = 8.0
	hoff = Vector2(3.0, 6.2)
	turn = 0.5
	hsc = 1.6
	neckw = 1.2
	shadow = 24.0
	tall = 12.0
	hefty = true
	K = 1.2


func beast_poses() -> Dictionary:
	return {
		"ready": {"maw": 0.0, "sink": 0.5, "swing": -0.1},
		"windup": {"rise": 0.0, "paw": 0.0, "maw": 0.3, "swing": -1.0, "lunge": 0},
		"slash": {"maw": 0.2, "dip": 0.2, "paw": 0.0, "swing": 1.0, "lunge": -3},
		"lowwind": {"swing": -0.6, "dip": 0.4},
		"slash_up": {"rise": 0.0, "paw": 0.0, "swing": 0.8, "toss": 0.3},
		"thrust_wind": {"swing": -0.8},
		"thrust": {"maw": 0.2, "dip": 0.3, "swing": 1.0, "lunge": -3},
		"crit_ready": {"rise": 0.08, "maw": 0.6, "toss": 0.4, "swing": -0.7},
		"dodge": {"lunge": -4, "rise": 0.08, "toss": 0.2},
		"hurt": {"swing": 0.2, "rise": 0.08},
	}


## Where the shell runs, from the rump (u 0) to the shoulders (u 1): its front and back ends
## hang a little past the body.
func shell_x(u: float) -> float:
	return lerpf(-blen - 2.0, blen + 0.6, u)


## The top of the shell at u: a broad, low dome, highest just behind the middle.
func shell_y(u: float) -> float:
	var uu := clampf(u, 0.0, 1.0)
	return lerpf(skirt_y() - 1.0, cy - bodyh - 2.4, pow(sin(uu * PI), 0.45))


## The shell's lower edge, hanging down over the tops of the legs.
func skirt_y() -> float:
	return cy + bodyh * 0.5


## The body: a pale belly under a dome of plates, rows of bony scutes over it, a ridge of
## spikes along the top, and great spikes jutting out along the flank.
func body() -> void:
	var sy := skirt_y()
	poly([Vector2(-blen + 1.0, cy - bodyh * 0.4), Vector2(blen - 0.4, cy - bodyh * 0.4),
		Vector2(blen - 1.0, cy + bodyh * 0.7), Vector2(-blen + 1.6, cy + bodyh * 0.7)], "fur")
	dpoly([Vector2(-blen + 2.4, cy + bodyh * 0.7 - 1.0), Vector2(blen - 2.0, cy + bodyh * 0.7 - 1.2),
		Vector2(blen - 1.8, cy + bodyh * 0.7), Vector2(-blen + 2.4, cy + bodyh * 0.7)], "belly")
	# the dome
	var shell: Array = []
	for i in 17:
		var u := i / 16.0
		shell.append(Vector2(shell_x(u), shell_y(u)))
	shell.append(Vector2(shell_x(1.0) - 0.4, sy + 0.4))
	shell.append(Vector2(shell_x(0.0) + 0.6, sy + 0.4))
	poly(shell, "plate")
	# bands across it, between the rows of scutes
	for i in 6:
		var u := 0.16 + i * 0.137
		var x := shell_x(u)
		dln(Vector2(x - 0.6, sy - 0.2), Vector2(x + 0.2, shell_y(u) + 0.6), dk("plate", 0.3), 0.5)
	# the scutes: oval plates in rows, each with a keel; the low row the biggest
	for row in 2:
		var y0: float = [0.72, 0.3][row]
		var rx: float = [2.0, 1.6][row]
		var nn := 5 - row
		for i in nn:
			var u := 0.1 + (i + 0.5) * 0.8 / nn
			var x := shell_x(u)
			var y := lerpf(sy, shell_y(u), y0)
			if mono:
				continue
			poly(oval(Vector2(x, y), rx + 0.35, rx * 0.72 + 0.3, 8), dk("plate", 0.35))
			poly(oval(Vector2(x, y), rx, rx * 0.72, 8), dk("plate", -0.12))
			ddot(Vector2(x - rx * 0.2, y - rx * 0.2), rx * 0.3, dk("plate", -0.3))
	dln(Vector2(shell_x(0.0) + 0.6, sy + 0.2), Vector2(shell_x(1.0) - 0.4, sy + 0.2), dk("plate", 0.4), 0.9)
	# the ridge of spikes along the top
	for i in 7:
		var u := 0.14 + i * 0.12
		var at := Vector2(shell_x(u), shell_y(u) + 0.6)
		var h := 2.4 + (0.6 if i in [2, 3, 4] else 0.0)
		poly([at + Vector2(-1.3, 0.2), at + Vector2(1.3, 0.2), at + Vector2(-0.4, -h)], "spike")
		dln(at + Vector2(0.4, 0.0), at + Vector2(-0.2, -h * 0.7), dk("spike", 0.3), 0.4)
	# the great flank spikes, longest at the shoulder, pointing out and back (the front ones forward)
	var lens := [3.6, 4.2, 4.4, 4.8, 6.4]
	for i in 5:
		var x := lerpf(shell_x(0.08), shell_x(0.9), i / 4.0)
		var at := Vector2(x, sy - 0.4)
		var L: float = lens[i]
		var tip := at + (Vector2(L * 0.45, L * 0.85) if i == 4 else Vector2(-L * 0.5, L * 0.85))
		poly([at + Vector2(-2.0, -0.6), at + Vector2(2.0, -0.6), tip], "spike")
		dln(at + Vector2(0.2, 0.0), tip.lerp(at, 0.35), dk("spike", 0.3), 0.4)


## The tail: thick, stiff and plated, held low and level; raised to strike, or swung out
## behind. The club at its end is two great lobes of bone.
func tail() -> void:
	var sw_ := clampf(float(p.get("swing", 0.0)), -1.0, 1.0)
	var r0 := Vector2(-blen + 0.6, cy - 0.4)
	var a0 := deg_to_rad(2.0 - sw_ * 40.0 if sw_ < 0.0 else 2.0 - sw_ * 8.0)
	var curl := deg_to_rad(-1.0 - maxf(0.0, -sw_) * 8.0 + sin(f.t * 1.6) * 1.2)
	var seg := 5.0 + maxf(0.0, sw_) * 0.9
	var d := Vector2(-1, 0).rotated(a0)
	var pts := [r0]
	var q := r0
	for i in 4:
		q += d * seg
		pts.append(q)
		d = d.rotated(-curl)
	var ws := [7.4, 5.6, 4.2, 3.2]
	for i in 4:
		ln(pts[i], pts[i + 1], "fur" if i < 3 else "fur2", ws[i])
	for i in range(1, 4):
		var at: Vector2 = pts[i]
		var dd: Vector2 = ((pts[i + 1] as Vector2) - at).normalized()
		var n := Vector2(dd.y, -dd.x)
		if n.y > 0.0:
			n = -n
		# a spike on top, and one jutting out from the side
		poly([at + dd * 1.3 + n * ws[i] * 0.4, at - dd * 1.3 + n * ws[i] * 0.4, at + n * (ws[i] * 0.5 + 1.5) + dd * 0.6], "spike")
		poly([at + dd * 1.0 - n * ws[i] * 0.1, at - dd * 1.0 - n * ws[i] * 0.1, at - n * ws[i] * 0.2 + dd * 2.0 + Vector2(0, 1.4)], dk("spike", 0.15))
		dln(at - n * ws[i] * 0.45, at + n * ws[i] * 0.45, dk("fur", 0.25), 0.6)
	# the club: two great lobes of bone either side of the tip, knobbed
	var tip: Vector2 = pts[4]
	var back_: Vector2 = (tip - (pts[3] as Vector2)).normalized()
	var side := Vector2(back_.y, -back_.x)
	var cc := tip + back_ * 2.2
	poly(oval(cc + side * 1.8, 3.8, 3.0, 12, back_.angle()), dk("club", 0.25))
	poly(oval(cc - side * 1.4, 4.0, 3.2, 12, back_.angle()), "club")
	poly(oval(cc + back_ * 2.6, 1.8, 2.2, 8, back_.angle()), dk("club", 0.1))
	dln(cc - back_ * 2.6 + side * 0.2, cc + back_ * 2.8 + side * 0.2, dk("club", 0.4), 0.7)
	ddot(cc - side * 2.2 + back_ * 0.8, 0.9, dk("club", -0.3))
	ddot(cc - side * 0.6 - back_ * 1.2, 0.6, dk("club", -0.2))
	f._tip = tp(cc + back_ * 3.6)


## The head: a broad, low wedge, plated on top, with a horn at each back corner (one up, one
## down), a horny beak, and a small eye under a heavy brow.
func head_() -> void:
	poly([R(hc + Vector2(-2.4, -2.2)), R(hc + Vector2(-5.8, -3.6)), R(hc + Vector2(-1.8, -0.8))], "horn")
	poly([R(hc + Vector2(-3.4, -2.6)), R(hc + Vector2(1.0, -3.2)), R(hc + Vector2(4.4, -1.8)), R(hc + Vector2(5.8, 0.2)),
		R(hc + Vector2(5.0, 1.6)), R(hc + Vector2(1.0, 2.4)), R(hc + Vector2(-3.2, 2.2))], "fur")
	poly([R(hc + Vector2(-2.0, 1.2)), R(hc + Vector2(-5.2, 3.2)), R(hc + Vector2(-1.4, 2.4))], dk("horn", 0.2))
	# plates over the top of the skull
	poly([R(hc + Vector2(-3.2, -2.7)), R(hc + Vector2(1.0, -3.4)), R(hc + Vector2(4.2, -2.0)), R(hc + Vector2(2.4, -1.4)),
		R(hc + Vector2(-2.8, -1.5))], "plate")
	for x in [-1.8, 0.2, 2.2]:
		ddot(R(hc + Vector2(x, -2.4 + absf(x) * 0.08)), 0.55, dk("plate", 0.3))
	# the beak
	poly([R(hc + Vector2(4.8, -0.8)), R(hc + Vector2(6.8, 0.4)), R(hc + Vector2(5.8, 1.8)), R(hc + Vector2(4.4, 1.2))], "horn")
	ddot(R(hc + Vector2(5.0, -0.2)), 0.45, dk("fur", 0.4))
	jaw(hc + Vector2(1.2, 1.8), 4.4)
	eye_at(hc + Vector2(1.6, -0.5), 0.7)
	dln(R(hc + Vector2(0.4, -1.4)), R(hc + Vector2(3.0, -1.0)), dk("plate", 0.3), 0.6)


## Feet like an elephant's: broad and round, blunt nails.
func paw(ft: Vector2, rear: bool) -> void:
	var k: Variant = dk("paw", 0.25) if rear else "paw"
	poly([ft + Vector2(-2.8, -2.2), ft + Vector2(2.8, -2.2), ft + Vector2(3.4, 0.0), ft + Vector2(-3.0, 0.0)], k)
	for x in [-1.2, 0.4, 2.0]:
		ddot(ft + Vector2(x, -0.4), 0.6, "horn")
