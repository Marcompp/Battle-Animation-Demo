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
	"thrust_wind": {"lean": -6, "crouch": 3, "stance": 9,  "arm": 165,  "sword": 0,   "hair": 1},
	"thrust":     {"lean": 26,  "crouch": 4, "stance": 13, "arm": 10,   "sword": 0,   "hair": 4},
	"charge":     {"lean": 40,  "crouch": 5, "stance": 12, "arm": 30,   "sword": 2,   "hair": 6},
	"crouch_low": {"lean": 12,  "crouch": 7, "stance": 9,  "arm": 140,  "sword": 170, "hair": 1},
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
var skills: Dictionary = {}  # skill name -> proc chance %
var base_skills: Dictionary = {}  # restored on every reset (demo scenes may add skills)
var shielded := false  # Pavise is blocking the current blow
var parried := false   # Parry is halving the current blow
var miracled := false  # Miracle is holding on at 1 HP through the current blow
var proc_name := ""
# body / weapon build
var weapon_type := "sword"  # "sword", "axe", "spear", "bow", "staff" or "tome"
var reach := 34.0  # striking distance with this weapon
var helmet := false
var hood := false
var mounted := false   # rides a horse (drawn under the rider)
var camel := false     # the mount is a camel: taller, one hump, long curved neck
var front_pad := 0.0   # extra room attackers keep from this unit's body
var winged := false    # the mount is a pegasus: wings, and it hovers
var armored := false   # full plate: closed helm, tower shield, thick limbs
var horns := false     # horned great-helm (armored only)
var hover := 6.0       # pegasus float height (drawn only; shadow stays down)
var robe := false  # long skirt down to the ankles
var broom := false      # sits side-saddle on a flying broom (hovers)
var witch_hat := false  # tall pointed hat with a wide brim
var wand := false       # casts with a wand instead of a tome
var dancer := false     # sash ribbons, raised free arm, skirt flares ("flare" pose key)
var mitre := false      # priest: two-peaked mitre and a gold stole
var spells: Array = []  # tome users cycle through these
var spell_i := 0
var long_hair := true
var cape := true
var bulk := 0.0  # extra torso width
var def := 0  # only matters for Luna, which ignores it
var proc_t := 0.0  # >0 while a skill proc is being shown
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
var _pivot := PIVOT
var _base := Vector2.ZERO
var _tip := Vector2.ZERO


func _ready() -> void:
	scale = Vector2.ONE * S
	set_pose("idle")


## Spear users hold their weapon differently in the "resting" poses.
const SPEAR_POSES := {
	"idle":  {"lean": 2,  "crouch": 1, "stance": 4, "arm": 80,  "sword": -82},
	"ready": {"lean": 10, "crouch": 3, "stance": 8, "arm": 140, "sword": -8},
	"run":   {"lean": 30, "crouch": 3, "stance": 8, "arm": 130, "sword": -5, "hair": 4},
	"run2":  {"lean": 28, "crouch": 1, "stance": 2, "arm": 125, "sword": -3, "hair": 5},
}


## The holy staff is long: the smite ends with the head forward-down at the
## foe instead of buried in the ground.
const HOLY_POSES := {
	"slash": {"lean": 28, "crouch": 5, "stance": 11, "arm": 35, "sword": 28, "hair": 4},
}


## Fencers stand side-on, en garde: rapier point forward, free hand raised.
const RAPIER_POSES := {
	"idle":  {"lean": 0,  "crouch": 1, "stance": 6,  "arm": 60,  "sword": -55},
	"ready": {"lean": 4,  "crouch": 3, "stance": 11, "arm": 15,  "sword": -12},
	"thrust_wind": {"lean": -4, "crouch": 4, "stance": 9, "arm": 160, "sword": -4, "hair": 1},
	"thrust": {"lean": 22, "crouch": 5, "stance": 15, "arm": 5,  "sword": -2,  "hair": 4},
}


## Tome users hold the book in front; "open" spreads its pages while casting.
const TOME_POSES := {
	"idle":    {"lean": 2,  "crouch": 1, "stance": 4, "arm": 70,  "sword": 0},
	"ready":   {"lean": 4,  "crouch": 2, "stance": 5, "arm": 35,  "sword": 0},
	"cast":    {"lean": -4, "crouch": 2, "stance": 7, "arm": -5,  "sword": 0, "open": true, "hair": 2},
	"cast_up": {"lean": -8, "crouch": 1, "stance": 7, "arm": -60, "sword": 0, "open": true, "hair": 3},
}

## Bow users: "sword" is the aim direction, "draw" the string pull (0..1) and
## "nock" whether an arrow sits on the string.
const BOW_POSES := {
	"idle":  {"lean": 2, "crouch": 1, "stance": 4, "arm": 0, "sword": 70, "draw": 0.0},
	"ready": {"lean": 4, "crouch": 2, "stance": 6, "arm": 0, "sword": 15, "draw": 0.2, "nock": true},
	"aim":   {"lean": 0, "crouch": 2, "stance": 7, "arm": 0, "sword": 0,  "draw": 1.0, "nock": true},
}


func set_pose(n: String, extra: Dictionary = {}) -> void:
	if weapon_type == "tome" and TOME_POSES.has(n):
		pose = TOME_POSES[n].duplicate()
	elif weapon_type == "bow" and BOW_POSES.has(n):
		pose = BOW_POSES[n].duplicate()
	elif weapon_type == "holystaff" and HOLY_POSES.has(n):
		pose = HOLY_POSES[n].duplicate()
	elif weapon_type == "rapier" and RAPIER_POSES.has(n):
		pose = RAPIER_POSES[n].duplicate()
	elif weapon_type == "spear" and SPEAR_POSES.has(n):
		pose = SPEAR_POSES[n].duplicate()
	else:
		pose = POSES[n].duplicate()
	pose.merge(extra, true)


func _process(delta: float) -> void:
	t += delta
	flash = maxf(0.0, flash - delta * 5.0)
	glint = maxf(0.0, glint - delta * 1.5)
	proc_t = maxf(0.0, proc_t - delta)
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
	draw_circle(Vector2.ZERO, 17.0 if mounted else (12.0 if broom else 9.0), Color(0, 0, 0, 0.28 * alpha))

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
	_pivot = PIVOT
	if mounted:
		# rearing tips horse and rider back around the hind hooves
		_pivot = Vector2(-9, -2)
		# (a tall camel only half-rears, or its head would leave the screen)
		_rot += deg_to_rad(float(p.get("rear", 0.0)) * (0.55 if camel else 1.0))
	if winged or broom:
		_base.y -= hover + sin(t * 3.0) * 1.2 + (4.0 if p.get("gallop", false) else 0.0)
	var lean := deg_to_rad(float(p["lean"]))
	var crouch := float(p["crouch"])
	var st := float(p["stance"])
	var hf := float(p.get("hair", 0.0)) + sin(t * 7.0) * 0.6
	var cf := hf * 0.6
	var up := Vector2(0, -1).rotated(lean)
	var fwd := Vector2(1, 0).rotated(lean)
	var hip := Vector2(-1, -25 + crouch * 0.3) if mounted else Vector2(0, -11 + crouch)
	if broom:
		hip = Vector2(0, -12 + crouch * 0.3)
	elif camel:
		hip = Vector2(-2, -35 + crouch * 0.3)  # perched on the hump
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
	var back_hand := hand
	if weapon_type == "bow":
		# bow arm points along the aim; the string hand pulls back toward the chest
		hand = sh + fwd * 0.5 + sw_d * 6.0
		back_hand = hand - sw_d * (2.5 + float(p.get("draw", 0.0)) * 5.5)
	var bw := bulk
	var lw := 1.0 if armored else 0.0
	if armored and weapon_type != "bow":
		back_hand = sh + fwd * 4.0 + Vector2(0, 3.5)  # shield arm held across the body
	elif weapon_type == "rapier":
		back_hand = sh - fwd * 4.5 + up * 3.0  # free hand raised behind, en garde
	elif dancer:
		back_hand = sh - fwd * 3.0 + up * 6.0  # free arm lifted high, palm to the sky
	if dancer:
		# silk sash ribbons streaming from the waist and the raised hand
		var w1 := sin(t * 5.0) * 1.5
		var w2 := sin(t * 5.0 + 1.3) * 2.0
		var rc := _c("ribbon", col, mono)
		var rc2 := _c("ribbon2", col, mono)
		_line(hip - fwd * 2.0, hip + Vector2(-8.0 - hf, 3.5 + w1), rc, 1.4)
		_line(hip + Vector2(-8.0 - hf, 3.5 + w1), hip + Vector2(-14.0 - hf * 1.5, 1.5 + w2), rc, 1.2)
		_line(hip - fwd * 1.5, hip + Vector2(-7.0 - hf, 6.0 + w2), rc2, 1.2)
		_line(hip + Vector2(-7.0 - hf, 6.0 + w2), hip + Vector2(-12.0 - hf * 1.5, 7.5 + w1), rc2, 1.0)
		_line(back_hand, back_hand + Vector2(-5.0 - hf, 2.0 + w1), rc2, 1.0)
		_line(back_hand + Vector2(-5.0 - hf, 2.0 + w1), back_hand + Vector2(-10.0 - hf * 1.4, 1.0 + w2), rc2, 0.9)

	if mounted:
		if camel:
			_camel(p, col, mono)
		else:
			_horse(p, col, mono)
	elif broom:
		_broom(hip, p, col, mono)
	# long hair flowing behind
	if long_hair:
		_poly([head + Vector2(0.5, -3.4), head + Vector2(-3.4, -1.5), head + Vector2(-5.5 - hf, 6.5),
			head + Vector2(-2.0 - hf * 0.5, 7.5), head + Vector2(-0.5, 1.5)], _c("hair", col, mono))
	if armored and weapon_type == "bow":
		# an archer in plate slings a smaller tower shield across the back
		var bc := sh.lerp(hip, 0.4) - fwd * 4.0
		var bv := up * 6.0
		var bx := fwd * 3.0
		_poly([bc - bx + bv, bc + bx + bv, bc + bx - bv * 0.6, bc - bv * 1.05, bc - bx - bv * 0.6], _c("gold", col, mono))
		_poly([bc - bx * 0.7 + bv * 0.82, bc + bx * 0.7 + bv * 0.82, bc + bx * 0.7 - bv * 0.5,
			bc - bv * 0.86, bc - bx * 0.7 - bv * 0.5], _c("shield", col, mono))
		_line(bc + bv * 0.5, bc - bv * 0.5, _c("gold", col, mono), 1.0)
	# back arm
	_line(sh - fwd * 1.5, back_hand, _c("arm2", col, mono), 2.0 + bw * 0.4)
	if weapon_type == "bow":
		_circ(back_hand, 1.2, _c("skin", col, mono))
	if mounted or broom:
		# seated: only the near leg shows, thigh forward, shin down the flank
		var knee := hip + Vector2(4.5, 1.5)
		var foot := hip + Vector2(3.5, 7.5)
		_line(hip, knee, _c("pants", col, mono), 2.6)
		_line(knee, foot, _c("pants", col, mono), 2.4)
		if robe:
			_poly([hip - fwd * 3.0, hip + fwd * 3.2, knee + Vector2(1.5, 3.5), hip + Vector2(-4.5 - cf, 7.0)], _c("coat", col, mono))
		_boot(foot + Vector2(0, 1), _c("boots", col, mono))
	else:
		# back leg
		_line(hip, bk, _c("pants", col, mono), 2.6 + lw)
		_line(bk, bf + Vector2(0, -1), _c("pants", col, mono), 2.4 + lw)
		_boot(bf, _c("boots", col, mono))
		# coat skirt (a robe reaches the ankles and covers both legs)
		var rl := 2.5 if robe else 0.0
		var fl := float(p.get("flare", 0.0))  # spinning lifts the hem outward
		var skirt := [hip - fwd * 3.2, hip + fwd * 3.2, hip + Vector2(4.5 + rl * 0.4 + fl, 7.5 + rl - fl * 0.5),
			hip + Vector2(-6.0 - cf - rl * 0.4 - fl, 8.5 + rl - fl * 0.5)]
		_poly(skirt, _c("coat", col, mono))
		# front leg
		_line(hip, fk, _c("pants", col, mono), 2.6 + lw)
		_line(fk, ff + Vector2(0, -1), _c("pants", col, mono), 2.4 + lw)
		if armored:
			_circ(fk, 1.8, _c("helm", col, mono))  # knee cop
		_boot(ff, _c("boots", col, mono))
		if robe:
			_poly(skirt, _c("coat", col, mono))
	# torso + coat back panel + belt
	_poly([hip - fwd * (2.6 + bw * 0.6), hip + fwd * (2.6 + bw * 0.6), sh + fwd * (3.0 + bw), sh - fwd * (3.0 + bw)], _c("tunic", col, mono))
	if cape:
		_poly([sh - fwd * 3.2, sh - fwd * 0.5, hip - fwd * 1.0, hip + Vector2(-6.0 - cf, 8.5), hip - fwd * 3.5], _c("coat", col, mono))
	_line(hip - fwd * (2.8 + bw * 0.6) + up, hip + fwd * (2.8 + bw * 0.6) + up, _c("belt", col, mono), 1.5)
	if mitre:
		# stole hanging down the front of the robe
		_line(sh + fwd * 1.8, hip + fwd * 2.2 + Vector2(0, 7.0), _c("gold", col, mono), 1.2)
	if armored:
		# pauldron, then the tower shield on the far arm, in front of the body
		_circ(sh + fwd * 0.3, 3.2, _c("helm", col, mono))
	if armored and weapon_type != "bow":
		var sc := back_hand
		var sv := up * 7.0
		var sx := fwd * 4.2
		_poly([sc - sx + sv, sc + sx + sv, sc + sx - sv * 0.6, sc - sv * 1.05, sc - sx - sv * 0.6], _c("gold", col, mono))
		_poly([sc - sx * 0.75 + sv * 0.85, sc + sx * 0.75 + sv * 0.85, sc + sx * 0.75 - sv * 0.5,
			sc - sv * 0.88, sc - sx * 0.75 - sv * 0.5], _c("shield", col, mono))
		_line(sc + sv * 0.55, sc - sv * 0.55, _c("gold", col, mono), 1.0)
		_line(sc - sx * 0.45 + sv * 0.15, sc + sx * 0.45 + sv * 0.15, _c("gold", col, mono), 1.0)
	# head
	_circ(head, 3.3, _c("skin", col, mono))
	if armored:
		# closed great-helm with a visor slit and a crest
		_poly([head + Vector2(-2.0, -3.8), head + Vector2(-7.0 - hf, -1.0), head + Vector2(-2.6, -1.8)], _c("band", col, mono))
		_circ(head + Vector2(-0.2, -0.3), 3.9, _c("helm", col, mono))
		_poly([head + Vector2(-3.4, 0.0), head + Vector2(3.9, -0.6), head + Vector2(3.6, 3.6), head + Vector2(-2.8, 3.8)], _c("helm", col, mono))
		_line(head + Vector2(0.3, 0.2), head + Vector2(3.8, -0.1), _c("eye", col, mono), 1.0)
		if horns:
			# a curved horn on each side of the helm, the far one darker
			var hc := _c("horn", col, mono)
			_line(head + Vector2(-2.6, -2.6), head + Vector2(-5.0, -6.0), hc.darkened(0.25), 1.6)
			_line(head + Vector2(-5.0, -6.0), head + Vector2(-3.6, -9.0), hc.darkened(0.25), 1.1)
			_line(head + Vector2(1.6, -3.2), head + Vector2(3.6, -6.8), hc, 1.7)
			_line(head + Vector2(3.6, -6.8), head + Vector2(2.4, -9.8), hc, 1.1)
	elif mitre:
		_circ(head + Vector2(-0.9, -1.0), 3.0, _c("hair", col, mono))
		_poly([head + Vector2(-3.2, -2.4), head + Vector2(3.0, -2.8), head + Vector2(2.6, -7.6),
			head + Vector2(0.3, -5.8), head + Vector2(-2.3, -8.6)], _c("helm", col, mono))
		_line(head + Vector2(-3.2, -2.6), head + Vector2(3.0, -3.0), _c("gold", col, mono), 1.2)
		_line(head + Vector2(0.1, -3.4), head + Vector2(-0.1, -6.2), _c("gold", col, mono), 0.9)
		_line(head + Vector2(-1.0, -5.0), head + Vector2(1.0, -5.2), _c("gold", col, mono), 0.9)
	elif witch_hat:
		# hair, then a wide brim and a tall cone that bends back in the wind
		_circ(head + Vector2(-0.9, -1.0), 3.0, _c("hair", col, mono))
		_poly([head + Vector2(-3.6, -2.2), head + Vector2(3.4, -3.0), head + Vector2(-0.6, -6.0),
			head + Vector2(-5.0 - hf * 0.6, -12.0), head + Vector2(-2.6, -5.5)], _c("helm", col, mono))
		_line(head + Vector2(-3.3, -3.0), head + Vector2(3.0, -3.6), _c("band", col, mono), 1.2)
		_line(head + Vector2(-6.5, -2.0), head + Vector2(6.2, -3.2), _c("helm", col, mono), 1.4)
	elif hood:
		# pointed hood falling back, face framed in front, a wisp of fringe
		_circ(head + Vector2(-0.5, -0.6), 3.8, _c("helm", col, mono))
		_poly([head + Vector2(-2.0, -3.4), head + Vector2(-7.5 - hf * 0.5, 0.5), head + Vector2(-3.6, 0.8)], _c("helm", col, mono))
		_circ(head + Vector2(1.4, 0.8), 2.0, _c("skin", col, mono))
		_line(head + Vector2(0.2, -1.6), head + Vector2(2.8, -1.0), _c("hair", col, mono), 1.0)
	elif helmet:
		# plume, steel cap with brim, open face
		_poly([head + Vector2(-0.5, -4.2), head + Vector2(-6.5 - hf, -3.0), head + Vector2(-1.5, -2.4)], _c("band", col, mono))
		_circ(head + Vector2(-0.4, -0.8), 3.5, _c("helm", col, mono))
		_line(head + Vector2(-3.8, 0.2), head + Vector2(3.6, -0.6), _c("helm", col, mono), 1.4)
		_circ(head + Vector2(1.3, 0.9), 1.9, _c("skin", col, mono))
	else:
		_circ(head + Vector2(-0.9, -1.0), 3.0, _c("hair", col, mono))
		_poly([head + Vector2(-1, -3.6), head + Vector2(2.8, -2.2), head + Vector2(1.2, -0.8)], _c("hair", col, mono))
		_line(head + Vector2(-3.0, -1.6), head + Vector2(3.0, -1.6), _c("band", col, mono), 1.0)
	if not mono and not armored:
		draw_rect(Rect2(_tp(head + Vector2(1.6, -0.4)), Vector2(1, 1)), _c("eye", col, mono))
	if p.get("noweapon", false):
		_tip = _tp(hand)
	elif weapon_type == "tome" and wand:
		_wand(hand, bool(p.get("open", false)), col, mono)
	elif weapon_type == "tome":
		_tome(hand, bool(p.get("open", false)), col, mono)
	elif weapon_type == "staff":
		_staff(hand, sw_d, col, mono, int(p.get("echo", 0)))
	elif weapon_type == "bow":
		_bow(hand, back_hand, sw_d, perp, col, mono, bool(p.get("nock", false)))
	elif weapon_type == "spear":
		_spear(hand, sw_d, perp, col, mono, int(p.get("echo", 0)))
	elif weapon_type == "axe":
		_axe(hand, sw_d, perp, col, mono, int(p.get("echo", 0)))
	elif weapon_type == "dagger":
		_dagger(hand, sw_d, perp, col, mono, int(p.get("echo", 0)))
	elif weapon_type == "holystaff":
		_holystaff(hand, sw_d, perp, col, mono, int(p.get("echo", 0)))
	elif weapon_type == "rapier":
		_rapier(hand, sw_d, perp, col, mono, int(p.get("echo", 0)))
	else:
		_sword(hand, sw_d, perp, col, mono, int(p.get("echo", 0)))
	# front arm + hand
	_line(sh + fwd * 0.5, hand, _c("arm", col, mono), 2.2 + bw * 0.4)
	_circ(hand, 1.3 + bw * 0.2, _c("skin", col, mono))


func _axe(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool, echo: int) -> void:
	# haft, then a flared head on the cutting side (+perp) and a back spike
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			for s in [-1, 1]:
				var ed := sw_d.rotated(deg_to_rad(s * i * 22.0))
				var ec: Color = pal["blade"]
				ec.a = col.a * 0.4 / i
				_line(hand, hand + ed * 13.0, ec, 2.0)
	_line(hand - sw_d * 3.0, hand + sw_d * 13.0, _c("grip", col, mono), 1.8)
	var T := hand + sw_d * 11.0
	_poly([T - sw_d * 2.5 + perp * 0.8, T + sw_d * 1.5 + perp * 0.8, T + sw_d * 3.5 + perp * 5.5, T - sw_d * 4.5 + perp * 5.5], _c("blade", col, mono))
	_poly([T - sw_d * 1.2 - perp * 0.8, T + sw_d * 1.2 - perp * 0.8, T - perp * 3.0], _c("blade", col, mono))
	if not mono:
		_line(T + sw_d * 3.2 + perp * 5.2, T - sw_d * 4.2 + perp * 5.2, _c("blade_hi", col, mono), 0.8)
	_tip = _tp(T + perp * 3.0)


func _wand(hand: Vector2, open: bool, col: Color, mono: bool) -> void:
	var d := Vector2(1, -0.55).normalized()
	_line(hand - d * 1.5, hand + d * 7.5, _c("grip", col, mono), 1.2)
	var tip := hand + d * 8.0
	if open and not mono:
		draw_circle(_tp(tip), 3.5, Color(0.85, 0.5, 1.0, 0.35 * col.a))
	_circ(tip, 1.0, _c("gold", col, mono))
	_tip = _tp(tip)


## A flying broom under the rider: the stick runs beneath the hip, the
## bristles fan out behind and flutter faster in flight.
func _broom(hip: Vector2, p: Dictionary, col: Color, mono: bool) -> void:
	var fly: bool = p.get("gallop", false)
	var fl := sin(t * (20.0 if fly else 6.0)) * (1.5 if fly else 0.6)
	var a := hip + Vector2(13, -0.5)
	var b := hip + Vector2(-12, 2.0)
	_line(a, b, _c("grip", col, mono), 1.6)
	var sc := _c("straw", col, mono)
	_poly([b + Vector2(1, -1.5), b + Vector2(1, 1.5), b + Vector2(-8, 4.0 + fl), b + Vector2(-10, 1.0 + fl * 0.5),
		b + Vector2(-9, -2.5 + fl * 0.3)], sc)
	_line(b + Vector2(0.5, -1.8), b + Vector2(0.5, 1.8), _c("band", col, mono), 1.2)
	if not mono:
		_line(b + Vector2(-2, 0), b + Vector2(-8, 1.5 + fl * 0.5), sc.darkened(0.25), 0.8)


func _tome(hand: Vector2, open: bool, col: Color, mono: bool) -> void:
	if open:
		if not mono:
			draw_circle(_tp(hand + Vector2(0.5, -1)), 6.0, Color(1, 1, 0.8, 0.25 * col.a))
		_poly([hand + Vector2(-4.5, -2.6), hand + Vector2(5.5, -2.6), hand + Vector2(5.5, 2.4), hand + Vector2(-4.5, 2.4)], _c("grip", col, mono))
		_poly([hand + Vector2(-3.8, -2.0), hand + Vector2(0.5, -1.0), hand + Vector2(0.5, 1.8), hand + Vector2(-3.8, 1.4)], _c("blade", col, mono))
		_poly([hand + Vector2(0.5, -1.0), hand + Vector2(4.8, -2.0), hand + Vector2(4.8, 1.4), hand + Vector2(0.5, 1.8)], _c("blade", col, mono))
		_tip = _tp(hand + Vector2(0.5, -4))
	else:
		_poly([hand + Vector2(-1.5, -3.5), hand + Vector2(3.0, -3.5), hand + Vector2(3.0, 2.5), hand + Vector2(-1.5, 2.5)], _c("grip", col, mono))
		_line(hand + Vector2(2.6, -3.0), hand + Vector2(2.6, 2.0), _c("blade", col, mono), 0.8)
		_line(hand + Vector2(-1.5, -0.5), hand + Vector2(3.0, -0.5), _c("gold", col, mono), 0.8)
		_tip = _tp(hand + Vector2(0.5, -3.5))


func _staff(hand: Vector2, sw_d: Vector2, col: Color, mono: bool, echo: int) -> void:
	# quarterstaff gripped at the middle: it reaches out on both sides
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			for s in [-1, 1]:
				var ed := sw_d.rotated(deg_to_rad(s * i * 24.0))
				var ec: Color = pal["grip"]
				ec.a = col.a * 0.4 / i
				_line(hand - ed * 13.0, hand + ed * 15.0, ec, 1.6)
	_line(hand - sw_d * 13.0, hand + sw_d * 15.0, _c("grip", col, mono), 1.8)
	_line(hand + sw_d * 13.0, hand + sw_d * 15.5, _c("gold", col, mono), 2.2)
	_line(hand - sw_d * 11.0, hand - sw_d * 13.5, _c("gold", col, mono), 2.2)
	_tip = _tp(hand + sw_d * 15.5)


func _bow(hand: Vector2, string_hand: Vector2, aim: Vector2, perp: Vector2, col: Color, mono: bool, nock: bool) -> void:
	# limbs curve forward from the grip; the string runs tip -> string hand -> tip
	var pts: Array = []
	for i in 9:
		var k := -1.0 + i * 0.25
		pts.append(hand + perp * 8.5 * k + aim * 3.0 * (1.0 - k * k))
	var bc := _c("grip", col, mono)
	for i in 8:
		_line(pts[i], pts[i + 1], bc, 1.5)
	var sc := col if mono else Color(0.92, 0.9, 0.8, col.a)
	_line(pts[0], string_hand, sc, 0.6)
	_line(pts[8], string_hand, sc, 0.6)
	if nock:
		_line(string_hand, string_hand + aim * 13.0, _c("grip", col, mono), 0.9)
		_poly([string_hand + aim * 13.0 + perp * 1.2, string_hand + aim * 15.5, string_hand + aim * 13.0 - perp * 1.2], _c("blade", col, mono))
		_tip = _tp(string_hand + aim * 15.5)
	else:
		_tip = _tp(pts[0])


func _spear(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool, echo: int) -> void:
	# long shaft gripped near its middle, leaf-shaped steel tip
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			for s in [-1, 1]:
				var ed := sw_d.rotated(deg_to_rad(s * i * 14.0))
				var ec: Color = pal["blade"]
				ec.a = col.a * 0.4 / i
				_line(hand, hand + ed * 20.0, ec, 1.6)
	_line(hand - sw_d * 9.0, hand + sw_d * 17.0, _c("grip", col, mono), 1.5)
	var T := hand + sw_d * 17.0
	_poly([T - perp * 1.6, T + sw_d * 5.0, T + perp * 1.6, T - sw_d * 1.0], _c("blade", col, mono))
	_line(T - perp * 2.0, T + perp * 2.0, _c("gold", col, mono), 1.0)
	if not mono:
		_line(T, T + sw_d * 4.0, _c("blade_hi", col, mono), 0.8)
	_tip = _tp(T + sw_d * 5.0)


func _sword(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool, echo: int) -> void:
	# sword (with optional motion-blur echoes)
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


func _holystaff(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool, echo: int) -> void:
	# long shaft held near the butt, a gold ring head with a gem and two
	# small wings; swung like a mace
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			for s in [-1, 1]:
				var ed := sw_d.rotated(deg_to_rad(s * i * 20.0))
				var ec: Color = pal["gold"]
				ec.a = col.a * 0.4 / i
				_line(hand, hand + ed * 17.0, ec, 1.6)
	_line(hand - sw_d * 4.0, hand + sw_d * 14.0, _c("grip", col, mono), 1.6)
	var h := hand + sw_d * 17.0
	var g := _c("gold", col, mono)
	_line(h - sw_d * 3.0 + perp * 2.6, h - sw_d * 4.5 + perp * 4.5, g, 1.0)
	_line(h - sw_d * 3.0 - perp * 2.6, h - sw_d * 4.5 - perp * 4.5, g, 1.0)
	_circ(h, 3.0, g)
	_circ(h, 1.7, _c("gem", col, mono))
	if not mono:
		draw_rect(Rect2(_tp(h + Vector2(-0.6, -0.8)), Vector2(1, 1)), Color(1, 1, 1, col.a))
	_tip = _tp(h)


func _rapier(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool, echo: int) -> void:
	# long needle blade, swept guard looping over the hand
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			for s in [-1, 1]:
				var ed := sw_d.rotated(deg_to_rad(s * i * 14.0))
				var ec: Color = pal["blade"]
				ec.a = col.a * 0.45 / i
				_line(hand, hand + ed * 19.0, ec, 1.0)
	_line(hand, hand + sw_d * 19.0, _c("blade", col, mono), 1.1)
	if not mono:
		_line(hand + sw_d * 2.0, hand + sw_d * 12.0, _c("blade_hi", col, mono), 0.6)
	_line(hand - sw_d * 2.5, hand, _c("grip", col, mono), 1.6)
	var g := _c("gold", col, mono)
	_line(hand + sw_d * 1.2 + perp * 2.0, hand - sw_d * 1.5 + perp * 2.4, g, 0.9)
	_line(hand - sw_d * 1.5 + perp * 2.4, hand - sw_d * 2.6, g, 0.9)
	_line(hand + perp * 1.8, hand - perp * 1.8, g, 1.1)
	_tip = _tp(hand + sw_d * 19.0)


func _dagger(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool, echo: int) -> void:
	# short, slim blade with a small crossguard
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			for s in [-1, 1]:
				var ed := sw_d.rotated(deg_to_rad(s * i * 26.0))
				var ec: Color = pal["blade"]
				ec.a = col.a * 0.45 / i
				_line(hand, hand + ed * 9.0, ec, 1.6)
	_line(hand, hand + sw_d * 9.0, _c("blade", col, mono), 1.6)
	if not mono:
		_line(hand + sw_d * 1.5 + perp * 0.4, hand + sw_d * 8.0 + perp * 0.4, _c("blade_hi", col, mono), 0.7)
	_line(hand - sw_d * 2.0, hand, _c("grip", col, mono), 1.6)
	_line(hand + perp * 1.6, hand - perp * 1.6, _c("gold", col, mono), 1.2)
	_tip = _tp(hand + sw_d * 9.0)


func _tp(v: Vector2) -> Vector2:
	return _base + _pivot + (v - _pivot).rotated(_rot)


## The horse: pose keys "gallop" (bool, legs cycle) and "rear" (degrees,
## negative lifts the forehand; front legs tuck while rearing).
func _horse(p: Dictionary, col: Color, mono: bool) -> void:
	var gallop: bool = p.get("gallop", false)
	var ph := t * 3.2 if gallop else 0.0
	var rearing := float(p.get("rear", 0.0)) != 0.0
	var hc := _c("horse", col, mono)
	var hc2 := _c("horse2", col, mono)
	var mc := _c("mane", col, mono)
	var flow := (3.0 if gallop else 0.0) + sin(t * 6.0) * 0.8
	# a pegasus in flight tucks its forelegs and trails its hind legs
	var fly := winged and gallop
	var flap := sin(t * (16.0 if gallop else 5.0))
	if winged:
		_wing(flap + 0.35, _c("wing2", col, mono))
	# tail and far-side legs
	_poly([Vector2(-12, -21), Vector2(-19 - flow, -13 + flow * 0.3), Vector2(-16 - flow, -10), Vector2(-12.5, -17)], mc)
	if fly:
		_hleg_trail(Vector2(-8, -15), hc2, col, mono)
	else:
		_hleg(Vector2(-8, -15), ph + 0.5, gallop, false, hc2, col, mono)
	_hleg(Vector2(8, -15), ph, gallop and not fly, rearing or fly, hc2, col, mono)
	# body, neck, head, ear, mane, saddle blanket
	_poly([Vector2(-13, -17), Vector2(-11, -22), Vector2(-4, -24), Vector2(6, -24), Vector2(11, -21),
		Vector2(12, -16), Vector2(6, -13), Vector2(-8, -13)], hc)
	_poly([Vector2(6, -22), Vector2(11, -32), Vector2(15, -31), Vector2(12, -18)], hc)
	_poly([Vector2(11, -33), Vector2(15, -34), Vector2(20, -28), Vector2(18, -25.5), Vector2(13, -28)], hc)
	_poly([Vector2(12, -33), Vector2(13, -36.5), Vector2(14.5, -33)], hc)
	_line(Vector2(7, -23), Vector2(12, -33), mc, 1.8)
	_poly([Vector2(-6, -24.5), Vector2(4, -24.5), Vector2(4, -19), Vector2(-6, -19)], _c("coat", col, mono))
	if not mono:
		draw_rect(Rect2(_tp(Vector2(16, -30.5)), Vector2(1, 1)), Color(0.05, 0.03, 0.03, col.a))
	# near-side legs
	if fly:
		_hleg_trail(Vector2(-10, -15), hc, col, mono)
	else:
		_hleg(Vector2(-10, -15), ph, gallop, false, hc, col, mono)
	_hleg(Vector2(6, -15), ph + 0.5, gallop and not fly, rearing or fly, hc, col, mono)
	if winged:
		_wing(flap, _c("wing", col, mono))


## A dromedary: long knobbly legs, a single hump under a fringed saddle
## blanket, and a neck that dips forward before rising to the head.
func _camel(p: Dictionary, col: Color, mono: bool) -> void:
	var gallop: bool = p.get("gallop", false)
	var ph := t * 2.6 if gallop else 0.0
	var hc := _c("horse", col, mono)
	var hc2 := _c("horse2", col, mono)
	var mc := _c("mane", col, mono)
	var sway := sin(t * 6.0) * 0.8
	# tail and far-side legs (a camel paces: both legs on one side move together)
	_line(Vector2(-12, -28), Vector2(-14.5, -21 + sway), hc2, 1.2)
	_circ(Vector2(-14.5, -20.5 + sway), 1.3, mc)
	_hleg(Vector2(-8, -23), ph + 0.5, gallop, false, hc2, col, mono, 23.0)
	_hleg(Vector2(7, -23), ph + 0.5, gallop, false, hc2, col, mono, 23.0)
	# barrel, hump, neck, head, ear
	_poly([Vector2(-13, -26), Vector2(-11, -30), Vector2(-6, -33), Vector2(-1, -38), Vector2(4, -33),
		Vector2(9, -31), Vector2(11, -27), Vector2(8, -22), Vector2(-9, -22)], hc)
	_poly([Vector2(7, -31), Vector2(12, -25), Vector2(16, -25.5), Vector2(19, -32), Vector2(21, -39),
		Vector2(18, -40), Vector2(16, -33), Vector2(12, -28.5)], hc)
	_poly([Vector2(17, -41), Vector2(22, -42), Vector2(27.5, -38.5), Vector2(27, -36.5), Vector2(21, -37)], hc)
	_poly([Vector2(17.5, -41), Vector2(18, -43.5), Vector2(19.5, -41.5)], hc2)
	# saddle blanket draped over the hump, with a fringe
	_poly([Vector2(-7, -34.5), Vector2(-1, -39.5), Vector2(5, -34.5), Vector2(5, -29), Vector2(-7, -29)], _c("coat", col, mono))
	_line(Vector2(-7, -29), Vector2(5, -29), _c("band", col, mono), 1.2)
	if not mono:
		for i in 5:
			_line(Vector2(-6 + i * 2.6, -28.5), Vector2(-6 + i * 2.6, -26.5 + sway * 0.3), _c("band", col, mono), 0.8)
		draw_rect(Rect2(_tp(Vector2(23, -40)), Vector2(1, 1)), Color(0.05, 0.03, 0.03, col.a))
		# bridle rope to the rider's hands
		_line(Vector2(25, -38), Vector2(5, -40), _c("band", col, mono), 0.7)
	# near-side legs
	_hleg(Vector2(-10, -23), ph, gallop, false, hc, col, mono, 23.0)
	_hleg(Vector2(5, -23), ph, gallop, false, hc, col, mono, 23.0)


## A feathered wing rooted at the withers; flap in -1..1 (up..down).
func _wing(flap: float, c: Color) -> void:
	var root := Vector2(-3, -23)
	var a := deg_to_rad(-128.0 + flap * 45.0)  # -128 = swept up and back
	var d := Vector2.from_angle(a)
	var n := Vector2(-d.y, d.x)
	var tip := root + d * 25.0
	_poly([root + Vector2(-5, 0), root + Vector2(5, 0), root + d * 11.0 + n * 4.0,
		tip + n * 1.5, tip - n * 1.5, root + d * 19.0 - n * 6.0, root + d * 14.0 - n * 4.5,
		root + d * 9.0 - n * 6.5, root + d * 5.0 - n * 4.0], c)
	_line(root, tip, c.darkened(0.12), 1.0)


func _hleg_trail(top: Vector2, c: Color, col: Color, mono: bool) -> void:
	var knee := top + Vector2(-4, 6)
	var foot := top + Vector2(-9, 9)
	_line(top, knee, c, 2.4)
	_line(knee, foot, c, 1.8)
	_line(foot, foot + Vector2(-1.5, 0), col if mono else Color(0.15, 0.1, 0.08, col.a), 1.6)


func _hleg(top: Vector2, phase: float, gallop: bool, tucked: bool, c: Color, col: Color, mono: bool, ln := 15.0) -> void:
	var swing := sin(phase * TAU) * 5.0 if gallop else 0.0
	var foot := top + Vector2(swing, ln)
	if gallop:
		foot.y -= maxf(0.0, cos(phase * TAU)) * 3.0
	var knee := top + Vector2(swing * 0.5 + 1.0, ln * 0.5)
	if tucked:
		knee = top + Vector2(4, 5)
		foot = top + Vector2(2, 9)
	_line(top, knee, c, 2.4)
	_line(knee, foot, c, 1.8)
	if ln > 15.0:
		_circ(knee, 1.3, c)  # knobbly camel knee
	_line(foot, foot + Vector2(1.5, 0), col if mono else Color(0.15, 0.1, 0.08, col.a), 1.6)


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
