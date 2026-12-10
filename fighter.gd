extends Node2D
## A procedurally drawn swordsman. Poses are snapped key-frames (no tweening),
## the way SNES-era battle animations hold each cel for a few frames.
## All pose angles are in degrees, for a fighter facing right:
## 0 = forward, 90 = down, -90 = up, 180 = behind.

const S := 1.35  # draw scale of the figure
const PIVOT := Vector2(0, -13)

const POSES := {
	"idle":       {"lean": 4,   "crouch": 1, "stance": 4,  "arm": 60,   "sword": -50},
	"ready":      {"lean": 14,  "crouch": 3, "stance": 7,  "arm": 35,   "sword": -15},
	"run":        {"lean": 32,  "crouch": 3, "stance": 8,  "arm": 120,  "sword": 165, "hair": 4},
	"run2":       {"lean": 30,  "crouch": 1, "stance": 2,  "arm": 115,  "sword": 172, "hair": 5},
	"windup":     {"lean": -8,  "crouch": 2, "stance": 8,  "arm": -125, "sword": -155, "hair": 2},
	"slash":      {"lean": 30,  "crouch": 5, "stance": 11, "arm": 40,   "sword": 65,  "hair": 4},
	"lowwind":    {"lean": 22,  "crouch": 5, "stance": 10, "arm": 110,  "sword": 150, "hair": 3},
	"slash_up":   {"lean": -4,  "crouch": 1, "stance": 8,  "arm": -55,  "sword": -75, "hair": 3},
	"hurt":       {"lean": -22, "crouch": 3, "stance": 6,  "arm": 85,   "sword": 125, "hair": -2},
	"dodge":      {"lean": -32, "crouch": 4, "stance": 9,  "arm": 55,   "sword": -25, "hair": 6},
	"crit_ready": {"lean": 0,   "crouch": 0, "stance": 3,  "arm": -80,  "sword": -90},
	"crit_dash":  {"lean": 48,  "crouch": 6, "stance": 13, "arm": 150,  "sword": 178, "hair": 7},
	"jump":       {"lean": -10, "crouch": 0, "stance": 2,  "arm": -70,  "sword": -85, "hair": 2},
	"plunge":     {"lean": 32,  "crouch": 0, "stance": 4,  "arm": 50,   "sword": 95,  "hair": -4},
	"through":    {"lean": 42,  "crouch": 6, "stance": 13, "arm": 15,   "sword": 8,   "hair": 7},
	"flick":      {"lean": 2,   "crouch": 1, "stance": 6,  "arm": 75,   "sword": 110, "hair": 1},
	"fallen":     {"lean": -38, "crouch": 7, "stance": 8,  "arm": 100,  "sword": 150, "hair": -3},
}

var facing := 1
var home_facing := 1
var home_x := 0.0
var ground_y := 150.0
var pose: Dictionary = {}
var pal: Dictionary = {}
var display_name := ""
var weapon := ""
var max_hp := 30
var hp := 30
var shown_hp := 30
var dmg := 8
var hit := 80
var crt := 10
var flash := 0.0
var alpha := 1.0
var glint := 0.0
var trail := false
var stance := "neutral"   # neutral / low / high / dodged -> picks the next strike
var reacting := false
var ghost_col := Color(0.6, 0.85, 1.0)
var ghosts: Array = []
var t := 0.0

var _rot := 0.0
var _base := Vector2.ZERO
var _tip := Vector2.ZERO


func _ready() -> void:
	scale = Vector2.ONE * S
	set_pose("idle")


func set_pose(n: String, extra: Dictionary = {}) -> void:
	pose = POSES[n].duplicate()
	pose.merge(extra, true)


func _process(delta: float) -> void:
	t += delta
	flash = maxf(0.0, flash - delta * 5.0)
	glint = maxf(0.0, glint - delta * 1.5)
	if trail:
		ghosts.append({"pos": position, "pose": pose.duplicate(), "facing": facing, "life": 1.0})
	for g in ghosts:
		g["life"] -= delta * 4.0
	ghosts = ghosts.filter(func(g): return g["life"] > 0.0)
	queue_redraw()


func _draw() -> void:
	# ground shadow stays on the floor during jumps
	var gy := (ground_y - position.y) / S
	draw_set_transform(Vector2(0, gy), 0.0, Vector2(1, 0.3))
	draw_circle(Vector2.ZERO, 9.0, Color(0, 0, 0, 0.28 * alpha))

	for g in ghosts:
		var gc := ghost_col
		gc.a = g["life"] * 0.35 * alpha
		_figure(g["pose"], (g["pos"] - position) / S, g["facing"], gc, true)

	if alpha > 0.01:
		var oc := Color(0.07, 0.04, 0.1, alpha)
		for o in [Vector2(-1, 0), Vector2(1, 0), Vector2(0, -1), Vector2(0, 1)]:
			_figure(pose, o / S, facing, oc, true)
		_figure(pose, Vector2.ZERO, facing, Color(1, 1, 1, alpha), false)
		if flash > 0.0:
			_figure(pose, Vector2.ZERO, facing, Color(1, 1, 1, flash * alpha), true)
		if glint > 0.0:
			_star(_tip, 2.0 + glint * 6.0, Color(1, 1, 0.85, minf(1.0, glint * 1.5)))
	draw_set_transform(Vector2.ZERO)


func _c(k: String, col: Color, mono: bool) -> Color:
	if mono:
		return col
	var c: Color = pal[k]
	c.a *= col.a
	return c


func _figure(p: Dictionary, off: Vector2, fc: int, col: Color, mono: bool) -> void:
	draw_set_transform(off, 0.0, Vector2(fc, 1))
	_rot = deg_to_rad(float(p.get("rot", 0.0)))
	_base = Vector2(float(p.get("ox", 0.0)), float(p.get("oy", 0.0)))
	var lean := deg_to_rad(float(p["lean"]))
	var crouch := float(p["crouch"])
	var st := float(p["stance"])
	var hf := float(p.get("hair", 0.0)) + sin(t * 7.0) * 0.6
	var cf := hf * 0.6
	var up := Vector2(0, -1).rotated(lean)
	var fwd := Vector2(1, 0).rotated(lean)
	var hip := Vector2(0, -11 + crouch)
	var sh := hip + up * 8.0
	var head := sh + up * 4.2 + fwd * 0.4
	var ff := Vector2(st, 0)
	var bf := Vector2(-st * 0.8, 0)
	var fk := (hip + ff) * 0.5 + Vector2(1.5 + crouch * 0.5, 0)
	var bk := (hip + bf) * 0.5 + Vector2(0.5 + crouch * 0.3, 0)
	var arm_d := Vector2.from_angle(deg_to_rad(float(p["arm"])))
	var hand := sh + fwd * 0.5 + arm_d * 6.0
	var sw_d := Vector2.from_angle(deg_to_rad(float(p["sword"])))
	var perp := Vector2(-sw_d.y, sw_d.x)

	# long hair flowing behind
	_poly([head + Vector2(0.5, -3.4), head + Vector2(-3.4, -1.5), head + Vector2(-5.5 - hf, 6.5),
		head + Vector2(-2.0 - hf * 0.5, 7.5), head + Vector2(-0.5, 1.5)], _c("hair", col, mono))
	# back arm
	_line(sh - fwd * 1.5, hand, _c("tunic2", col, mono), 2.0)
	# back leg
	_line(hip, bk, _c("pants", col, mono), 2.6)
	_line(bk, bf + Vector2(0, -1), _c("pants", col, mono), 2.4)
	_boot(bf, _c("boots", col, mono))
	# coat skirt
	_poly([hip - fwd * 3.2, hip + fwd * 3.2, hip + Vector2(4.5, 7.5), hip + Vector2(-6.0 - cf, 8.5)], _c("coat", col, mono))
	# front leg
	_line(hip, fk, _c("pants", col, mono), 2.6)
	_line(fk, ff + Vector2(0, -1), _c("pants", col, mono), 2.4)
	_boot(ff, _c("boots", col, mono))
	# torso + coat back panel + belt
	_poly([hip - fwd * 2.6, hip + fwd * 2.6, sh + fwd * 3.0, sh - fwd * 3.0], _c("tunic", col, mono))
	_poly([sh - fwd * 3.2, sh - fwd * 0.5, hip - fwd * 1.0, hip + Vector2(-6.0 - cf, 8.5), hip - fwd * 3.5], _c("coat", col, mono))
	_line(hip - fwd * 2.8 + up, hip + fwd * 2.8 + up, _c("belt", col, mono), 1.5)
	# head
	_circ(head, 3.3, _c("skin", col, mono))
	_circ(head + Vector2(-0.9, -1.0), 3.0, _c("hair", col, mono))
	_poly([head + Vector2(-1, -3.6), head + Vector2(2.8, -2.2), head + Vector2(1.2, -0.8)], _c("hair", col, mono))
	_line(head + Vector2(-3.0, -1.6), head + Vector2(3.0, -1.6), _c("band", col, mono), 1.0)
	if not mono:
		draw_rect(Rect2(_tp(head + Vector2(1.6, -0.4)), Vector2(1, 1)), _c("eye", col, mono))
	# sword (with optional motion-blur echoes)
	var echo := int(p.get("echo", 0))
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			for s in [-1, 1]:
				var ed := sw_d.rotated(deg_to_rad(s * i * 22.0))
				var ec: Color = pal["blade"]
				ec.a = col.a * 0.45 / i
				_line(hand, hand + ed * 16.0, ec, 2.0)
	_line(hand, hand + sw_d * 16.0, _c("blade", col, mono), 2.0)
	if not mono:
		_line(hand + sw_d * 2.0 + perp * 0.5, hand + sw_d * 15.0 + perp * 0.5, _c("blade_hi", col, mono), 0.8)
	_line(hand - sw_d * 3.0, hand, _c("grip", col, mono), 1.8)
	_line(hand + perp * 2.2, hand - perp * 2.2, _c("gold", col, mono), 1.5)
	_tip = _tp(hand + sw_d * 16.0)
	# front arm + hand
	_line(sh + fwd * 0.5, hand, _c("tunic", col, mono), 2.2)
	_circ(hand, 1.3, _c("skin", col, mono))


func _tp(v: Vector2) -> Vector2:
	return _base + PIVOT + (v - PIVOT).rotated(_rot)


func _poly(pts: Array, col: Color) -> void:
	var pv := PackedVector2Array()
	for v in pts:
		pv.append(_tp(v))
	draw_colored_polygon(pv, col)


func _line(a: Vector2, b: Vector2, col: Color, w: float) -> void:
	var ta := _tp(a)
	var tb := _tp(b)
	draw_line(ta, tb, col, w)
	if w >= 1.8:
		draw_circle(ta, w * 0.5, col)
		draw_circle(tb, w * 0.5, col)


func _circ(c: Vector2, r: float, col: Color) -> void:
	draw_circle(_tp(c), r, col)


func _boot(f: Vector2, col: Color) -> void:
	_poly([f + Vector2(-1.5, -2.5), f + Vector2(2.5, -2.5), f + Vector2(2.5, 0), f + Vector2(-1.5, 0)], col)


func _star(c: Vector2, s: float, col: Color) -> void:
	draw_colored_polygon(PackedVector2Array([c + Vector2(0, -s), c + Vector2(s * 0.22, 0), c + Vector2(0, s), c + Vector2(-s * 0.22, 0)]), col)
	draw_colored_polygon(PackedVector2Array([c + Vector2(-s, 0), c + Vector2(0, -s * 0.22), c + Vector2(s, 0), c + Vector2(0, s * 0.22)]), col)
