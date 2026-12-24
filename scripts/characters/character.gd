extends RefCounted
## The drawing of one newer character. Each has a file here named after its class id
## (sumo.gd draws "sumo"), which Fighter.load_look() finds by itself: no flags, and
## nothing to add to fighter.gd. This base works out the skeleton and draws a plain
## barehanded figure; a character overrides poses() and the layers it needs.
##
## Everything is in figure space: facing right, feet at y = 0, about 27 units tall.
## Colours are palette keys ("skin") or Colors. The d- helpers (dln, dpoly, ddot) are
## for small details, left out of the one-colour outline, flash and afterimages.

var f  ## the Fighter being drawn
var p: Dictionary  ## its pose
var col: Color
var mono: bool

var hip: Vector2
var sh: Vector2
var head: Vector2
var fwd: Vector2  ## along the lean: towards the chest
var up: Vector2  ## along the lean: towards the head
var hand: Vector2
var back: Vector2  ## the rear hand
var ff: Vector2  ## front foot, back foot, and their knees
var bf: Vector2
var fk: Vector2
var bk: Vector2
var sw: Vector2  ## the way the weapon points (pose key "sword")
var hf: float  ## hair and cloth blown back by movement
var nod := 0.0  ## the head's tilt, radians (pose key "nod", degrees)

## Build, set in _init().
var arm_w := 2.4
var leg_w := 2.7
var waist := 2.8  ## half widths of the trunk
var chest := 3.2
var arm_len := 6.0
var arm2_rest: Variant = null  ## where the rear arm hangs (degrees) in a pose with no "arm2"
var hefty := false  ## too big to be thrown around (see _hefty() in animations.gd)
var bones := false  ## made of bones: it comes apart when it dies, as a skeleton does (die() in animations.gd)
var wisps := false  ## a spirit: it dissipates into wisps when it dies (die() in animations.gd)
var tall := 0.0  ## extra height over a man on foot, px, for _tall() in animations.gd (a horse is 14)
var shadow := 0.0  ## radius of the ground shadow, if not a man's (9; a horse's is 17, an elephant's 22)
## Drawing scale: ln, dot, poly and tp() grow everything by K about the feet. Use it rather
## than the roster's size to make a figure bigger, so its outline stays one pixel thick.
var K := 1.0
## What the figure rides or stands on. "": its own two legs. "horse": seated on the horse
## that fighter.gd draws (mount_body()), only the near leg showing (seat()). "centaur": a
## horse's body in place of the legs. Either way the roster still sets mounted = true (and
## winged for a pegasus, which also lifts it off the ground); pose keys "gallop" and "rear"
## work as for the older riders. The older beasts can be ridden too: "tiger", "reindeer",
## "drake" and "fish" draw fighter.gd's own (a fish swims in the air, f.hover up).
var mount := ""
## Where a rider's hip sits on a mount other than the centaur's (the horse's saddle by default).
var saddle := Vector2(-1, -25)


## Changes to the shared poses, by pose name: {"idle": {"arm": 20}}. "arm2" (degrees)
## aims the rear arm; without it the rear fist guards the chin, or hangs at arm2_rest.
## "ext" lengthens the front one, for a punch at full stretch.
func poses() -> Dictionary:
	return {}


## A last change to the pose before it is drawn, for idle motion. Return a copy.
func animate(q: Dictionary) -> Dictionary:
	return q


func draw(pose: Dictionary, c0: Color, flat: bool) -> void:
	p = animate(pose)
	col = c0
	mono = flat
	if mount != "":
		_mount_frame()
	_skeleton()
	f._tip = f._tp(hand + sw * 2.0)
	f._eye = f._tp(h(1.6, -0.2))
	behind()
	if mount == "":
		arm(sh - fwd * (chest - 1.6), back, true)
		leg(bk, bf, true)
		leg(fk, ff, false)
	else:
		var pv: Vector2 = f._pivot
		var ey: Vector2 = f._eye
		mount_body()
		f._pivot = pv  # the beasts move these for themselves
		f._eye = ey
		arm(sh - fwd * (chest - 1.6), back, true)
		if mount != "centaur":
			seat()
	torso()
	face()
	weapon()
	arm(sh + fwd * 0.5, hand, false)
	front()


## Rearing tips horse and rider back around the hind hooves, as in fighter.gd's _figure();
## a winged mount floats.
func _mount_frame() -> void:
	f._pivot = Vector2(-9, -2)
	f._rot += deg_to_rad(float(p.get("rear", 0.0)))
	if f.winged or mount == "fish":
		f._base.y -= f.hover + sin(f.t * 3.0) * 1.2 + (4.0 if p.get("gallop", false) else 0.0)


func _skeleton() -> void:
	var lean := deg_to_rad(float(p["lean"])) * (0.6 if mount == "centaur" else 1.0)
	var crouch := float(p["crouch"])
	var st := float(p["stance"])
	hf = float(p.get("hair", 0.0)) + sin(f.t * 7.0) * 0.6
	nod = deg_to_rad(float(p.get("nod", 0.0)))
	up = Vector2(0, -1).rotated(lean)
	fwd = Vector2(1, 0).rotated(lean)
	hip = Vector2(0, -11 + crouch)
	if mount == "centaur":
		hip = Vector2(8, -24 + crouch * 0.3)  # the waist rises out of the horse's chest
	elif mount != "":
		hip = saddle + Vector2(0, crouch * 0.3)
	sh = hip + up * (10.0 if mount == "centaur" else 8.0)
	head = sh + up * 4.2 + fwd * 0.4
	ff = Vector2(st, 0)
	bf = Vector2(-st * 0.8, 0)
	fk = (hip + ff) * 0.5 + Vector2(1.5 + crouch * 0.5, 0)
	bk = (hip + bf) * 0.5 + Vector2(0.5 + crouch * 0.3, 0)
	var kk := clampf(float(p.get("kick", 0.0)), 0.0, 1.0)
	if kk > 0.0:
		var kd := Vector2.from_angle(deg_to_rad(float(p.get("kang", 0.0))))
		ff = ff.lerp(hip + kd * 12.5, kk)
		fk = fk.lerp(hip.lerp(ff, 0.5) + Vector2(kd.y, -kd.x) * 1.2, kk)
	var ad := Vector2.from_angle(deg_to_rad(float(p["arm"])))
	hand = sh + fwd * 0.5 + ad * (arm_len + float(p.get("ext", 0.0)))
	if p.has("arm2"):
		back = sh - fwd * 0.5 + Vector2.from_angle(deg_to_rad(float(p["arm2"]))) * arm_len
	elif arm2_rest != null:
		back = sh - fwd * 0.5 + Vector2.from_angle(deg_to_rad(float(arm2_rest))) * arm_len
	else:
		back = sh + fwd * 2.6 + up * 2.0 + ad * 0.6
	sw = Vector2.from_angle(deg_to_rad(float(p["sword"])))


## Puts the rear hand on the shaft of a weapon held in both, at whichever point of it is
## easiest to reach: from "lo" to "hi" along it from the front hand. Call it at the end of
## _skeleton(). A pose with an "arm2" of its own keeps that.
func both_hands(lo := -8.0, hi := 8.0) -> void:
	if p.has("arm2"):
		return
	var from := sh - fwd * 0.5
	var best := INF
	for i in 17:
		var k := lerpf(lo, hi, i / 16.0)
		var q := hand + sw * k
		var off := absf(q.distance_to(from) - arm_len)
		if absf(k) > 2.8 and off < best:
			best = off
			back = q


# ---- points and drawing ----

## A point on the trunk: x forward, y up from the hip (the shoulders are at 8).
func b(x: float, y: float) -> Vector2:
	return hip + fwd * x + up * y


## A point on the head from its centre: x forward, y DOWN. The skull is about 3 in radius.
func h(x: float, y: float) -> Vector2:
	return head + Vector2(x, y).rotated(nod)


func c(k: Variant) -> Color:
	if k is String:
		return f._c(k, col, mono)
	if mono:
		return col
	var q: Color = k
	q.a *= col.a
	return q


## A palette colour darkened by s (or lightened, if s is negative).
func dk(k: String, s: float) -> Color:
	var q: Color = f.pal[k]
	return q.darkened(s) if s >= 0.0 else q.lightened(-s)


func ln(u: Vector2, v: Vector2, k: Variant, w: float) -> void:
	f._line(u * K, v * K, c(k), w * K)


func dot(u: Vector2, r: float, k: Variant) -> void:
	f._circ(u * K, r * K, c(k))


func poly(pts: Array, k: Variant) -> void:
	if K != 1.0:
		var q: Array = []
		for v: Vector2 in pts:
			q.append(v * K)
		pts = q
	f._poly_safe(pts, c(k))


## A figure point on screen, as the fighter keeps _tip and _eye: f._tp() after the scale K.
func tp(v: Vector2) -> Vector2:
	return f._tp(v * K)


func dln(u: Vector2, v: Vector2, k: Variant, w: float) -> void:
	if not mono:
		ln(u, v, k, w)


func ddot(u: Vector2, r: float, k: Variant) -> void:
	if not mono:
		dot(u, r, k)


func dpoly(pts: Array, k: Variant) -> void:
	if not mono:
		poly(pts, k)


## A tapering tail of cloth or hair through pts, w0 wide at the start and w1 at the end.
func ribbon(pts: Array, k: Variant, w0: float, w1: float) -> void:
	for i in pts.size() - 1:
		ln(pts[i], pts[i + 1], k, lerpf(w0, w1, float(i) / maxf(1.0, pts.size() - 2.0)))


## A blade from u along the unit vector d, "length" long and w wide, its edge on the
## forward side. "bend" is how far the tip curves back from it (0: straight). Returns the tip.
func blade(u: Vector2, d: Vector2, length: float, w: float, bend := 0.0) -> Vector2:
	var n := Vector2(d.y, -d.x)  # towards the back of the blade
	var top: Array = []
	var edge: Array = []
	for i in 6:
		var q := i / 6.0
		var m := u + d * length * q + n * bend * q * q
		top.append(m + n * w * 0.5)
		edge.push_front(m - n * w * 0.5)
	var tip := u + d * length + n * bend
	poly(top + [tip] + edge, "blade")
	for i in 5:
		dln(edge[i], edge[i + 1], "blade_hi", 0.6)
	dln(edge[0], tip, "blade_hi", 0.6)
	return tip


## An elf's ear, laid back from the side of the head: "length" long, its tip "lift" up.
func ear(k: String, length := 5.0, lift := 3.0) -> void:
	poly([h(0.4, -1.7), h(-1.4 - length, -0.8 - lift), h(-2.6, -0.2), h(-0.4, 1.8)], k)
	dln(h(-0.6, 0.0), h(-0.8 - length * 0.7, -0.5 - lift * 0.7), dk(k, 0.3), 0.8)


## A long skirt or robe from the waist down over both legs, its hem "hem" above the feet.
func skirt(k: Variant, hem := 1.5) -> void:
	var lo := -hem
	var x1 := maxf(bf.x, minf(ff.x, 13.0)) + 2.0
	var x0 := minf(bf.x, ff.x) - 2.0 - hf * 0.5
	poly([b(-waist, 1.0), b(waist, 1.0), Vector2(lerpf(hip.x + waist, x1, 0.7), hip.y * 0.45), Vector2(x1, lo), Vector2((x0 + x1) * 0.5, lo + 0.8), Vector2(x0, lo), Vector2(lerpf(hip.x - waist, x0, 0.65), hip.y * 0.45)], k)


# ---- the layers, back to front ----

func behind() -> void:
	pass


## The mount, drawn after behind() and before the rear arm: fighter.gd's horse (wings and
## all, for a winged one) or centaur body. Override it to dress the horse or to draw
## something else; f._base can shift it.
func mount_body() -> void:
	match mount:
		"centaur":
			f._centaur_body(p, col, mono)
		"tiger":
			f._tiger(p, col, mono)
		"reindeer":
			f._reindeer(p, col, mono)
		"drake":
			f._drake(p, col, mono)
		"fish":
			f._fish(p, col, mono)
		_:
			f._horse(p, col, mono)


## A rider's near leg: thigh forward along the saddle, shin down the flank.
func seat() -> void:
	var knee := hip + Vector2(4.5, 1.5)
	var ft := hip + Vector2(3.5, 7.5)
	ln(hip, knee, "pants", leg_w - 0.1)
	ln(knee, ft, "pants", leg_w - 0.3)
	shoe(knee, ft + Vector2(0, 1), false, "boots")


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var q: Variant = dk("pants", 0.2) if rear else "pants"
	ln(hip, k, q, leg_w + 0.2)
	ln(k, ft + Vector2(0, -1), q, leg_w)
	foot(k, ft, rear)


## The shoe: flat on the ground, or square to the shin on a leg that is kicking.
func foot(k: Vector2, ft: Vector2, rear: bool) -> void:
	shoe(k, ft, rear, "boots")


func shoe(k: Vector2, ft: Vector2, rear: bool, key: String) -> void:
	var r := 0.0
	if not rear and float(p.get("kick", 0.0)) > 0.3:
		r = (ft - k).angle() - PI / 2.0
	var pts: Array = []
	for v: Vector2 in [Vector2(-1.6, -2.0), Vector2(1.2, -2.0), Vector2(3.1, -0.6), Vector2(3.1, 0.3), Vector2(-1.8, 0.3)]:
		pts.append(ft + v.rotated(r))
	poly(pts, dk(key, 0.2) if rear else key)


## The trunk as one shape, in palette colour k.
func trunk(k: Variant) -> void:
	poly([b(-chest, 7.4), b(-chest + 1.0, 8.6), b(chest - 1.0, 8.6), b(chest, 7.2), b(waist, 0.0), b(waist - 0.6, -1.2), b(-waist + 0.6, -1.2), b(-waist, 0.0)], k)


func torso() -> void:
	trunk("tunic")


func face() -> void:
	skull()
	eye()


func skull() -> void:
	ln(b(0.2, 8.0), head, "skin", 2.2)
	dot(h(0, 0), 3.1, "skin")


func eye() -> void:
	dln(h(1.7, -0.7), h(1.7, 0.6), "eye", 0.9)


func weapon() -> void:
	pass


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	ln(from, to, "arm2" if rear else "arm", arm_w)
	dot(to, 1.6, dk("skin", 0.15) if rear else "skin")


func front() -> void:
	pass
