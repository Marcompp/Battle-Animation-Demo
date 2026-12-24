extends "res://scripts/characters/character.gd"
## The boogieman: a tall, stooped man made of shadow. The roster sets shady, so it is drawn the
## way the Dark Elf's shade is in Your Own Shadow: flat black-violet rimmed with paler light,
## two red eyes. Only its outline shows, so all of it is outline: a battered, wide-brimmed hat
## pulled low, a ragged coat to the knees that sways though there is no wind, long arms held
## out from it with longer fingers, thin legs on pointed feet, and wisps coming off the
## shoulders. A pale grin sits under the eyes (shade_marks). Pose key "grin" (0 to 1) opens it.


func _init() -> void:
	arm_w = 1.9
	leg_w = 2.0
	waist = 2.4
	chest = 3.0
	arm_len = 7.8
	arm2_rest = 100.0
	tall = 3.0
	wisps = true
	K = 1.12


func poses() -> Dictionary:
	return {
		"idle": {"lean": 16, "crouch": 2, "stance": 7, "arm": 48, "arm2": 128},
		"ready": {"lean": 22, "crouch": 3, "stance": 9, "arm": 20, "arm2": 140, "grin": 0.4},
		"run": {"lean": 38, "arm": 150, "arm2": 165},
		"run2": {"lean": 36, "arm": 140, "arm2": 170},
		"windup": {"lean": -4, "arm": -135, "arm2": 150, "grin": 0.6},
		"slash": {"lean": 34, "arm": 55, "arm2": -10, "grin": 0.8},
		"lowwind": {"lean": 26, "arm": 130, "arm2": 40},
		"slash_up": {"lean": -8, "arm": -65, "arm2": 125, "grin": 0.8},
		"thrust_wind": {"arm": 170, "arm2": 40},
		"thrust": {"arm": 5, "arm2": 160, "ext": 2.0, "grin": 0.8},
		"flick": {"arm": -30, "arm2": 150, "ext": 1.0},
		"crit_ready": {"lean": 4, "crouch": 2, "stance": 8, "arm": -50, "arm2": -130, "grin": 1.0},
		"crit_dash": {"arm": 165, "arm2": 170},
		"charge": {"arm": 20, "arm2": 165},
		"hurt": {"arm": 100, "arm2": 130, "grin": 0.0},
		"dodge": {"arm": 60, "arm2": 130},
		"jump": {"arm": -60, "arm2": -120},
		"plunge": {"lean": 34, "arm": 60, "arm2": 30, "grin": 1.0},
		"fallen": {"arm": 110, "arm2": 150, "grin": 0.0},
	}


## Wisps of shadow peeling off the shoulders and the back of the coat, drifting up.
func behind() -> void:
	for i in 3:
		var ph := fmod(f.t * 0.55 + i * 0.33, 1.0)
		var r := b(-1.4 - i * 0.6, 7.6 - i * 3.0)
		var q := r + Vector2(-2.0 - ph * 3.4 - hf * 0.4, -3.0 - ph * 8.0)
		var m := r.lerp(q, 0.5) + Vector2(sin(f.t * 3.0 + i * 2.0) * 1.2, 0.0)
		ribbon([r, m, q], "skin", 1.6 * (1.0 - ph * 0.5), 0.2)


## Thin legs.
func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	ln(hip, k, "skin", leg_w)
	ln(k, ft + Vector2(0, -1), "skin", leg_w - 0.4)
	foot(k, ft, rear)


## Long pointed feet, the toes curling up a little.
func foot(k: Vector2, ft: Vector2, rear: bool) -> void:
	var r := 0.0
	if not rear and float(p.get("kick", 0.0)) > 0.3:
		r = (ft - k).angle() - PI / 2.0
	var pts: Array = []
	for v: Vector2 in [Vector2(-1.4, -1.6), Vector2(1.0, -1.6), Vector2(4.4, -0.8), Vector2(5.2, -1.6), Vector2(4.6, 0.3), Vector2(-1.6, 0.3)]:
		pts.append(ft + v.rotated(r))
	poly(pts, "skin")


## The ragged coat: narrow at the shoulders, flaring a little to a hem of torn points at the
## knees, its tails blown out behind.
func torso() -> void:
	var s := sin(f.t * 2.4)
	var front := hip.x + waist + 1.4
	var rear := hip.x - waist - 3.6 - hf * 0.8
	var pts: Array = [b(-chest + 0.4, 8.8), b(chest - 0.6, 8.8), b(chest + 0.2, 6.6), b(waist + 0.4, 0.0)]
	for i in 7:
		var u := i / 6.0
		var x := lerpf(front, rear, u) + s * 0.6 * u
		var y := hip.y + 5.0 + (2.4 if i % 2 == 1 else 0.0) * (0.6 + u * 0.4) - sin(f.t * 3.0 + i) * 0.5 * u - u * u * 1.6
		pts.append(Vector2(x, y))
	pts.append(b(-waist - 1.0 - hf * 0.2, 0.4))
	pts.append(b(-chest - 0.4, 6.4))
	poly(pts, "coat")
	# the collar standing up behind the neck
	poly([b(-chest + 0.6, 8.2), b(-0.6, 9.4), b(-1.6, 11.4), b(-chest - 0.6, 10.2)], "coat")


## A long narrow head with a jutting chin, under a battered hat: a wide brim dipping at the
## front, a crooked crown, a wisp trailing off the back of it.
func face() -> void:
	ln(b(0.2, 8.4), head, "skin", 1.8)
	dot(h(0, 0.4), 2.6, "skin")
	poly([h(-1.4, 1.2), h(2.4, 0.6), h(3.2, 2.4), h(2.2, 3.8), h(0.2, 3.6)], "skin")
	var s := sin(f.t * 2.0) * 0.3
	poly([h(-6.6, -1.4 + s), h(-2.0, -2.2), h(3.0, -2.4), h(6.6, -1.0), h(6.8, -0.2), h(2.6, -1.4), h(-2.0, -1.2), h(-6.4, -0.6 + s)], "skin")
	poly([h(-2.8, -1.8), h(2.4, -2.0), h(2.0, -5.6), h(0.6, -6.8), h(-0.6, -6.2), h(-2.4, -5.0)], "skin")
	ribbon([h(-2.6, -2.6), h(-5.0 - hf * 0.4, -3.6), h(-8.0 - hf * 0.7, -3.0 + s * 2.0)], "skin", 1.2, 0.2)


## A long thin arm, the elbow bent, and four long fingers ending in points.
func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var el := from.lerp(to, 0.5) + (to - from).orthogonal().normalized() * -0.9
	ln(from, el, "skin", arm_w)
	ln(el, to, "skin", arm_w - 0.3)
	var d := (to - from).normalized()
	for i in 4:
		var base := to + d.orthogonal() * (i - 1.5) * 0.7
		var mid := base + d.rotated((i - 1.5) * 0.25) * 2.4
		var tip := mid + d.rotated((i - 1.5) * 0.25 + 0.5) * 2.0
		ln(base, mid, "skin", 0.7)
		ln(mid, tip, "skin", 0.45)
	if not rear:
		f._tip = tp(to + d * 4.0)


## The grin: a thin pale crescent under the eyes, wider and toothier as "grin" opens.
## Called by the fighter after the shade is drawn (Fighter._draw_shade).
func shade_marks(a: float) -> void:
	var g := clampf(float(p.get("grin", 0.25)), 0.0, 1.0)
	var top: Array = []
	var bot: Array = []
	for i in 7:
		var u := i / 6.0
		var x := lerpf(-0.4, 3.4, u)
		var y := 1.3 + sin(u * PI) * (0.5 + g * 0.6) - u * 0.5
		top.append(_kp(h(x, y)))
		bot.push_front(_kp(h(x, y + 0.35 + sin(u * PI) * (0.5 + g * 1.4))))
	f._poly_safe(top + bot, Color(0.93, 0.85, 1.0, 0.9 * a))
	if g > 0.3:
		for i in 3:
			var x := 0.8 + i * 0.9
			f._line(_kp(h(x, 1.6)), _kp(h(x + 0.2, 2.2 + g * 0.8)), Color(0.06, 0.02, 0.12, a), 0.35)


## A figure point scaled by K, for drawing straight onto the fighter.
func _kp(v: Vector2) -> Vector2:
	return v * K
