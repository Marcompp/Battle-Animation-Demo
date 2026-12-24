extends "res://scripts/characters/character.gd"
## A will-o'-wisp: a ball of blue marsh fire with a sly, hollow-eyed face in it, hanging in the
## air at a man's waist, and two sparks of the same fire circling it that do for hands. It is
## all flame, so it draws itself.
##
## Pose keys: "flare" (0 to 1) blazes up, "shrink" (0 to 1) gutters down to a spark, "jaw"
## (0 to 1) opens the grin into a laugh.


func _init() -> void:
	wisps = true
	shadow = 6.0


func poses() -> Dictionary:
	return {
		"idle": {"lean": 0, "crouch": 0, "arm": 20, "arm2": 160},
		"ready": {"lean": 10, "crouch": 0, "arm": 0, "arm2": 150},
		"cast": {"lean": -14, "crouch": 1, "arm": -80, "arm2": -120, "flare": 0.4, "jaw": 0.4},
		"cast_up": {"lean": 18, "crouch": 0, "arm": -4, "arm2": 40, "flare": 0.7, "jaw": 1.0},
		"crit_ready": {"lean": 0, "crouch": -2, "arm": -50, "arm2": -130, "flare": 1.0, "jaw": 1.0},
		"windup": {"lean": -16, "arm": -120, "arm2": 170},
		"slash": {"lean": 24, "arm": 20, "arm2": 50, "flare": 0.5},
		"run": {"lean": 30, "arm": 150, "arm2": 190, "hair": 5},
		"run2": {"lean": 28, "arm": 160, "arm2": 180, "hair": 6},
		"dodge": {"lean": -30, "arm": 40, "arm2": 150, "hair": 3, "shrink": 0.3},
		"hurt": {"lean": -26, "arm": 70, "arm2": 140, "shrink": 0.25, "sad": true},
		"fallen": {"lean": -20, "crouch": 5, "arm": 80, "arm2": 110, "shrink": 0.4, "sad": true},
	}


func draw(pose: Dictionary, c0: Color, flat: bool) -> void:
	p = animate(pose)
	col = c0
	mono = flat
	hf = float(p.get("hair", 0.0)) + sin(f.t * 7.0) * 0.6
	f._base.y -= 7.0 + sin(f.t * 2.4) * 1.4
	var lean := float(p["lean"])
	var s := (1.0 + 0.4 * float(p.get("flare", 0.0))) * (1.0 - 0.75 * clampf(float(p.get("shrink", 0.0)), 0.0, 1.0))
	var m := Vector2(lean * 0.14, -9.0 + float(p["crouch"]) * 0.8)
	hip = m
	sh = m
	head = m
	var drift := -lean * 0.12 - hf * 0.9
	hand = m + orbit("arm", 0.0) * (9.6 + float(p.get("ext", 0.0)))
	back = m + orbit("arm2", 2.0) * 9.2
	spark(back, 1.7 * s + 0.4, drift)
	# the body: three flames, one inside the other
	flame(m, 6.4 * s, 13.5 * s, drift, "flame")
	flame(m + Vector2(0.2, 0.5) * s, 5.0 * s, 9.6 * s, drift * 0.8, "flame2")
	if not mono:
		flame(m + Vector2(0.4, 1.0) * s, 3.7 * s, 6.0 * s, drift * 0.5, "flame3")
		visage(m, s)
	spark(hand, 2.0 * s + 0.4, drift)
	f._tip = f._tp(hand)
	f._eye = f._tp(m + Vector2(2.4, -0.8) * s)


## The way from the middle to one of the circling sparks: where the pose aims it, swaying a little.
func orbit(key: String, ph: float) -> Vector2:
	return Vector2.from_angle(deg_to_rad(float(p.get(key, 160.0))) + sin(f.t * 2.6 + ph) * 0.3)


## A flame round at the foot, r across, its tongues ht tall and blown back by "drift".
func flame(m: Vector2, r: float, ht: float, drift: float, k: Variant) -> void:
	if r < 0.4:
		return
	var a := sin(f.t * 9.0 + r)
	var q := sin(f.t * 12.0 + r * 2.0)
	var pts: Array = []
	for i in 9:
		pts.append(m + Vector2.from_angle(deg_to_rad(-12.0 + i * 25.5)) * r)
	pts.append(m + Vector2(-r * 0.95 + drift * 0.5, -ht * 0.62 + q * 0.5))  # the rear tongue
	pts.append(m + Vector2(-r * 0.4 + drift * 0.3, -ht * 0.5))
	pts.append(m + Vector2(r * 0.06 + drift + a * 0.5, -ht - a * 0.6))  # the tall one
	pts.append(m + Vector2(r * 0.42 + drift * 0.3, -ht * 0.5))
	pts.append(m + Vector2(r * 0.85 + drift * 0.4, -ht * 0.66 - q * 0.5))  # the front one
	poly(pts, k)


## The face in the fire: two slanted hollows, and a crooked grin.
func visage(m: Vector2, s: float) -> void:
	var sad: bool = p.get("sad", false)
	for x: float in [-0.6, 2.7]:
		var c0 := m + Vector2(x, -0.9) * s
		var t0 := (0.7 if x < 0.0 else -0.7) * (-1.0 if sad else 1.0)
		dpoly([c0 + Vector2(-1.0, -0.9 - t0 * 0.8) * s, c0 + Vector2(1.0, -0.9 + t0 * 0.8) * s, c0 + Vector2(0.8, 1.0) * s, c0 + Vector2(-0.8, 1.0) * s], "eye")
	var j := clampf(float(p.get("jaw", 0.0)), 0.0, 1.0)
	if sad:
		dln(m + Vector2(-0.2, 2.9) * s, m + Vector2(2.6, 2.7) * s, "eye", 0.8 * s)
		return
	dpoly([m + Vector2(-1.8, 1.4) * s, m + Vector2(0.0, 2.2) * s, m + Vector2(2.2, 2.2) * s, m + Vector2(4.2, 1.1) * s,
		m + Vector2(2.8, 3.2 + j * 1.6) * s, m + Vector2(0.4, 3.4 + j * 1.6) * s], "eye")


## One of the two small fires that circle it.
func spark(u: Vector2, r: float, drift: float) -> void:
	flame(u, r, r * 2.4, drift * 0.5, "flame")
	if not mono:
		flame(u + Vector2(0, 0.2), r * 0.62, r * 1.4, drift * 0.3, "flame3")
