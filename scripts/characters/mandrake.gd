extends "res://scripts/characters/character.gd"
## A mandrake: a root pulled out of the earth that walks, about half a man's height. A fat,
## pale, wrinkled tuber for a body, with two hollow black eyes and a hole of a mouth in it, a
## great tuft of leaves sprouting from its crown, and thin forked roots for arms and legs. It
## fights with its scream, sound magic like the musicians' (komuso.gd and the rest).
##
## Pose keys: "scream" (0 to 1, the mouth stretched wide), "wilt" (0 to 1, the leaves droop).


func _init() -> void:
	arm_w = 1.5
	leg_w = 1.5
	waist = 3.0
	chest = 3.4
	arm_len = 5.0
	arm2_rest = 120
	shadow = 7.0
	K = 0.8


func poses() -> Dictionary:
	return {
		"idle": {"lean": 2, "crouch": 0, "stance": 3, "arm": 70, "sword": 0, "arm2": 115},
		"ready": {"lean": 6, "crouch": 1, "stance": 5, "arm": 30, "sword": 0, "arm2": 140},
		"cast": {"lean": -6, "crouch": 1, "stance": 6, "arm": -20, "sword": 0, "arm2": -160, "scream": 0.6},
		"cast_up": {"lean": -12, "crouch": 0, "stance": 6, "arm": -70, "sword": 0, "arm2": -115, "scream": 1.0},
		"crit_ready": {"lean": -8, "crouch": 2, "stance": 5, "arm": -100, "sword": 0, "arm2": -80, "scream": 0.4},
		"windup": {"lean": -10, "arm": -120, "arm2": 150},
		"slash": {"lean": 20, "arm": 20, "arm2": 150, "scream": 0.5},
		"run": {"lean": 18, "arm": 120, "arm2": 160, "hair": 4},
		"run2": {"lean": 16, "arm": 110, "arm2": 165, "hair": 5},
		"dodge": {"lean": -20, "arm": 60, "arm2": 150, "hair": 4},
		"hurt": {"lean": -18, "arm": 100, "arm2": 160, "squint": true, "scream": 0.3},
		"jump": {"lean": -8, "arm": -80, "arm2": -110, "scream": 0.3},
		"plunge": {"lean": 24, "arm": 40, "arm2": 160},
		"fallen": {"arm": 100, "arm2": 160, "squint": true, "wilt": 1.0},
	}


## Short legs: everything above the hips sits 5 lower than a man's.
func _skeleton() -> void:
	super()
	var drop := Vector2(0, 5.0)
	hip += drop
	sh += drop
	head += drop
	hand += drop
	back += drop
	fk = (hip + ff) * 0.5 + Vector2(1.0, 0)
	bk = (hip + bf) * 0.5 + Vector2(0.4, 0)


## One leaf from the crown at "at", "length" long, leaning along "a" (radians), "w" wide.
func leaf(at: Vector2, a: float, length: float, w: float, k: Variant) -> void:
	var d := Vector2.from_angle(a)
	var n := Vector2(d.y, -d.x)
	var mid := at + d * length * 0.5
	var tip := at + d * length + n * 0.6
	poly([at, mid + n * w, tip, mid - n * w * 0.7], k)
	dln(at, tip, dk("leaf2", 0.2), 0.4)


## The leaves, in two layers round the crown: these behind the body.
func behind() -> void:
	leaves(true)


func front() -> void:
	leaves(false)


func leaves(rear: bool) -> void:
	var wl := clampf(float(p.get("wilt", 0.0)), 0.0, 1.0)
	var crown := h(-0.2, -3.0)
	var sway := sin(f.t * 2.4) * 0.12
	var lean := atan2(up.x, -up.y)
	var angs := [-2.5, -1.95, -1.35, -0.75] if rear else [-2.2, -1.6, -1.05]
	for i in angs.size():
		var a: float = angs[i] + sway * (1.0 if i % 2 == 0 else -1.0) - hf * 0.03 + lean
		a = lerpf(a, PI * 0.5 + (0.9 if a < -PI * 0.5 else -0.9), wl * 0.6)
		var length := (9.0 if rear else 8.0) - absf(i - angs.size() * 0.5) * 0.8
		leaf(crown, a, length, 2.0, "leaf2" if rear else "leaf")


## Thin forked roots for legs, a few root hairs at the end.
func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var q: Variant = dk("root2", 0.2) if rear else "root2"
	ln(hip, k, q, leg_w)
	ln(k, ft + Vector2(0, -0.6), q, leg_w - 0.3)
	for i in 3:
		ln(ft + Vector2(0, -0.6), ft + Vector2(-1.6 + i * 1.6, 0.2), q, 0.6)


## The tuber: fat and round, tapering at the bottom; its top is the head.
func torso() -> void:
	var pts := [b(-1.4, -2.2), b(1.4, -2.2), b(3.4, 1.6), b(4.0, 5.8), h(3.4, 0.8), h(2.8, -2.0), h(0.8, -3.3),
		h(-1.6, -3.2), h(-3.2, -1.4), h(-3.5, 1.2), b(-4.0, 5.8), b(-3.5, 1.6)]
	poly(pts, "root")
	# wrinkles, and a few root hairs standing out of the outline
	for i in 4:
		var y := 0.6 + i * 1.7
		dln(b(-2.8 + i * 0.3, y), b(-0.6 + i * 0.4, y + 0.6), "root2", 0.5)
	dln(b(1.8, 0.0), b(2.8, 2.6), "root2", 0.5)
	for q: Array in [[b(3.8, 3.6), fwd], [b(-3.8, 3.0), -fwd], [b(-3.0, 0.6), -fwd + Vector2(0, 0.6)], [b(0.4, -2.2), Vector2(0.3, 1.0)]]:
		var at: Vector2 = q[0]
		var d: Vector2 = (q[1] as Vector2).normalized()
		ln(at, at + d * 1.4, "root2", 0.4)


## Two hollow black eyes and a hole of a mouth, stretched wide by "scream".
func face() -> void:
	var sc := clampf(float(p.get("scream", 0.0)), 0.0, 1.0)
	if p.get("squint", false):
		dln(h(0.7, -0.6), h(1.8, -0.4), "eye", 0.6)
		dln(h(2.4, -0.4), h(3.4, -0.6), "eye", 0.6)
	else:
		dpoly(oval_at(h(1.0, -0.7), 0.75, 0.95 + sc * 0.25), "eye")
		dpoly(oval_at(h(2.9, -0.6), 0.7, 0.9 + sc * 0.25), "eye")
		if sc > 0.5:
			dln(h(0.4, -1.8), h(1.6, -1.3), "root2", 0.5)
			dln(h(3.4, -1.6), h(2.4, -1.2), "root2", 0.5)
	var mc := h(2.1, 1.5 + sc * 0.4)
	poly(oval_at(mc, 0.7 + sc * 0.9, 0.45 + sc * 1.6), "mouth")
	f._tip = tp(mc + fwd * 1.2)
	f._eye = tp(h(2.9, -0.5))


## An oval of points about c0.
func oval_at(c0: Vector2, rx: float, ry: float) -> Array:
	var pts: Array = []
	for i in 10:
		var a := TAU * i / 10.0
		pts.append(c0 + Vector2(cos(a) * rx, sin(a) * ry))
	return pts


## A thin root arm with root fingers.
func arm(_from: Vector2, to: Vector2, rear: bool) -> void:
	var q: Variant = dk("root2", 0.35) if rear else dk("root2", 0.15)
	var root := b(-2.6, 4.6) if rear else b(3.0, 4.4)
	ln(root, to, q, arm_w)
	var d := (to - root).normalized()
	for i in 3:
		ln(to, to + d.rotated((i - 1) * 0.55) * 1.4, q, 0.5)
