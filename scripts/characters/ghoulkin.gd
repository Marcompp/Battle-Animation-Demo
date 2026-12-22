extends "res://scripts/characters/character.gd"
## Shared by the ghouls (ghoul, giantghoul, ghoulpoderio, ghoullorde): bodies of black
## shadow, rimmed in a faint violet, and the white bone mask with its red mark and a jaw
## that opens. The two smaller kinds are shapeless blobs, drawn by blob(). Not a character
## of its own: there is no class "ghoulkin".

var gw := 1.0  ## a blob's width and height scale (see bp())
var gh := 1.0
var gk := 0.0  ## how far a blob's top leans forward over its base (a shear)


func _init() -> void:
	wisps = true  # a ghoul goes up in wisps when it dies; its own _init() calls super() first


## A point on a blob: x forward, y up from the middle of its base, which stays on the ground
## while the top leans.
func bp(x: float, y: float) -> Vector2:
	return Vector2(x * gw + y * gh * gk, -y * gh)


## A point on a mask whose middle is at c: x forward, y down, s its scale, turned by r, and
## mirrored when sd is -1.
func mp(c: Vector2, s: float, r: float, sd: float, x: float, y: float) -> Vector2:
	return c + Vector2(x * sd, y).rotated(r) * s


## The white mask: a brow with one slanted eye hole, a red mark down it, a row of teeth,
## and a lower jaw that swings open by "jaw" (0 to 1). The middle of the face is at c.
func mask(c: Vector2, s: float, jaw: float, r := 0.0, sd := 1.0) -> void:
	var hinge := mp(c, s, r, sd, -1.2, 0.4)
	var jr := r + jaw * 0.75 * sd
	var J := func(x: float, y: float) -> Vector2: return hinge + (Vector2(x * sd, y) - Vector2(-1.2 * sd, 0.4)).rotated(jr) * s
	# the inside of the mouth, when it is open
	if jaw > 0.05:
		dpoly([mp(c, s, r, sd, -0.8, 0.8), mp(c, s, r, sd, 3.6, 0.8), J.call(3.6, 0.8), J.call(-0.8, 0.8)], Color(0.35, 0.02, 0.06))
	# the jaw
	poly([J.call(-1.6, 0.8), J.call(3.6, 0.8), J.call(3.0, 2.6), J.call(0.4, 3.0), J.call(-1.2, 2.0)], "mask")
	if not mono:
		for i in 4:
			var x := 0.6 + i * 0.8
			dpoly([J.call(x - 0.3, 0.9), J.call(x + 0.3, 0.9), J.call(x, 0.2)], "mask")
		dln(J.call(-1.0, 1.9), J.call(2.8, 2.5), "mask2", 0.4 * s)
	# the brow
	poly([mp(c, s, r, sd, -1.8, -3.0), mp(c, s, r, sd, 0.8, -3.6), mp(c, s, r, sd, 2.8, -2.8), mp(c, s, r, sd, 3.8, -1.0), mp(c, s, r, sd, 3.8, 0.8), mp(c, s, r, sd, -1.6, 0.8), mp(c, s, r, sd, -2.4, -1.0)], "mask")
	if mono:
		return
	for i in 4:
		var x := 0.6 + i * 0.8
		dpoly([mp(c, s, r, sd, x - 0.3, 0.7), mp(c, s, r, sd, x + 0.3, 0.7), mp(c, s, r, sd, x, 1.4)], "mask")
	dpoly([mp(c, s, r, sd, 1.3, -1.7), mp(c, s, r, sd, 3.3, -1.5), mp(c, s, r, sd, 2.9, -0.4), mp(c, s, r, sd, 1.6, -0.6)], Color(0.05, 0.03, 0.08))
	ddot(mp(c, s, r, sd, 2.4, -1.0), 0.4 * s, "eye")
	dln(mp(c, s, r, sd, 0.2, -3.3), mp(c, s, r, sd, 0.9, -0.3), "mark", 0.55 * s)
	dln(mp(c, s, r, sd, 0.9, -0.3), mp(c, s, r, sd, 0.5, 0.7), "mark", 0.45 * s)
	dln(mp(c, s, r, sd, -1.4, -2.0), mp(c, s, r, sd, -0.2, -2.6), "mask2", 0.4 * s)


## Where the mask's eye is, for f._eye.
func mask_eye(c: Vector2, s: float, r := 0.0, sd := 1.0) -> Vector2:
	return mp(c, s, r, sd, 2.4, -1.0)


## A faint violet rim along the edge pts of a shadow shape.
func rim(pts: Array, w: float) -> void:
	if mono:
		return
	for i in pts.size() - 1:
		ln(pts[i], pts[i + 1], "rim", w)


## A shapeless ghoul, gs times the size of the plain one (about 16 units tall at 1), with a
## tendril for each arm and the mask on its front. Pose keys: "lean" tips the top forward,
## "crouch" squashes it, "arm" and "arm2" aim the tendrils, "jaw" opens the mouth.
func blob(gs: float) -> void:
	var lean := deg_to_rad(float(p["lean"]))
	var sq := clampf(1.0 - float(p["crouch"]) * 0.06, 0.5, 1.0)
	hf = float(p.get("hair", 0.0)) + sin(f.t * 7.0) * 0.6
	gw = gs * (1.0 + (1.0 - sq) * 0.7)
	gh = gs * sq
	gk = clampf(tan(lean * 0.7), -0.7, 0.9)
	var w := sin(f.t * 4.0)
	var mr := atan(gk) * 0.8
	up = Vector2(0, -1)
	fwd = Vector2(1, 0)
	# the rear tendril
	var sp2 := bp(0.6, 10.0)
	var b2 := sp2 + Vector2.from_angle(deg_to_rad(float(p.get("arm2", 150.0)))) * 5.4 * gs
	ribbon([sp2, sp2.lerp(b2, 0.5) + Vector2(0, w * 0.5 * gs), b2], dk("shade", 0.25) if not mono else "shade", 2.2 * gs, 1.0 * gs)
	claws(b2, (b2 - sp2).normalized(), gs * 0.8)
	# wisps streaming off the back
	for k in 2:
		var r0 := bp(-2.4 - k * 2.4, 14.6 - k * 3.8)
		ribbon([r0, r0 + Vector2(-2.2 - hf * 0.6, -2.4 - w * 0.6) * gs, r0 + Vector2(-3.8 - hf, -5.0 - w) * gs], "shade", 2.0 * gs, 0.5 * gs)
	# the body
	var outline: Array = []
	var shape := [Vector2(5.6, 0.0), Vector2(6.0, 3.5), Vector2(5.6, 8.0), Vector2(4.4, 12.0), Vector2(2.0, 15.0), Vector2(-1.0, 16.0),
		Vector2(-3.8, 14.6), Vector2(-5.4, 11.0), Vector2(-6.0, 6.5), Vector2(-6.8 - hf * 0.5, 3.0 + w * 0.4), Vector2(-8.2 - hf, 0.6),
		Vector2(-5.2, 0.0), Vector2(-3.8, 0.9), Vector2(-2.4, 0.0), Vector2(-0.8, 0.8), Vector2(1.0, 0.0), Vector2(2.6, 0.7), Vector2(4.2, 0.0)]
	for i in shape.size():
		var v: Vector2 = shape[i]
		outline.append(bp(v.x + sin(f.t * 3.0 + i * 1.7) * 0.25, v.y))
	poly(outline, "shade")
	rim(outline.slice(0, 11), 0.5 * gs)
	dpoly([bp(0.6, 13.6), bp(3.0, 12.2), bp(1.2, 10.6)], "shade2")
	inner(mr)
	# the front tendril and its claws
	var sp := bp(3.0, 9.0)
	var hd := sp + Vector2.from_angle(deg_to_rad(float(p["arm"]))) * (5.8 + float(p.get("ext", 0.0))) * gs
	ribbon([sp, sp.lerp(hd, 0.5) + Vector2(0, -w * 0.5 * gs), hd], "shade", 2.4 * gs, 1.2 * gs)
	rim([sp.lerp(hd, 0.3), hd], 0.4 * gs)
	claws(hd, (hd - sp).normalized(), gs)
	hand = hd
	# the mask
	var mc := bp(3.2, 11.2)
	var ms := 0.95 * gs
	var jaw := float(p.get("jaw", 0.0))
	mask(mc, ms, jaw, mr)
	f._eye = f._tp(mask_eye(mc, ms, mr))
	f._tip = f._tp(mp(mc, ms, mr, 1.0, 3.4, 1.4))


## Anything more on a blob's body, over it and under the front tendril and mask; mr is how
## far the mask is turned.
func inner(_mr: float) -> void:
	pass


## Three small white claws from the tip of a tendril at u, pointing along d.
func claws(u: Vector2, d: Vector2, s: float) -> void:
	for k in 3:
		var a := d.rotated((k - 1) * 0.45)
		ln(u, u + a * 1.6 * s + a.orthogonal() * 0.3 * s, "mask", 0.55 * s)
