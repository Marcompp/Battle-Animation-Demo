extends "res://scripts/characters/lion.gd"
## A chimera, made like the manticore (manticore.gd) on the lion's body (lion.gd): a tawny lion
## with a dark red mane, a shaggy white goat's head and neck rising out of the middle of its
## back, horns swept back, and for a tail a green snake with a head of its own. Three heads,
## as the old cerberus has three: the lion bites and claws, the goat breathes fire, the snake
## strikes.
##
## Pose keys besides the beast's: "goat" (0 to 1, the goat's head thrust forward, mouth open,
## to breathe fire), "snake" (0 to 1, the snake swung up over the back to strike forward).


func _init() -> void:
	super()
	shadow = 17.0
	tall = 12.0


func beast_poses() -> Dictionary:
	return {
		"ready": {"maw": 0.1, "sink": 1.0, "snake": 0.1},
		"windup": {"snake": 0.3, "goat": 0.2}, "thrust_wind": {"snake": 0.2},
		"thrust": {"snake": 1.0}, "crit_ready": {"rise": 0.5, "toss": 0.9, "goat": 0.6, "snake": 0.4},
		"hurt": {"goat": 0.0, "snake": 0.0},
	}


var snake_pt := Vector2.ZERO  ## where the snake's mouth was last drawn
var goat_pt := Vector2.ZERO  ## where the goat's mouth was last drawn


## The snake: from the rump in an S, its head up and looking forward; swung up over the back
## to strike as "snake" grows.
func tail() -> void:
	var s := clampf(float(p.get("snake", 0.0)), 0.0, 1.0) * (1.0 - down)
	var r0 := Vector2(-blen + 0.5, cy - bodyh * 0.5)
	var rest := [Vector2(0, 0), Vector2(-3.6, 1.8), Vector2(-7.0, 0.4), Vector2(-8.6, -3.4), Vector2(-7.6, -7.4), Vector2(-5.0, -9.6)]
	var stab := [Vector2(0, 0), Vector2(-2.2, -5.0), Vector2(0.4, -10.6), Vector2(5.6, -14.4), Vector2(11.6, -14.6), Vector2(16.4, -11.0)]
	var pts: Array = []
	for i in 6:
		var w := sin(f.t * 2.2 + i * 0.7) * 0.18 * i
		pts.append(r0 + (rest[i] as Vector2).lerp(stab[i], s) + Vector2(w, w * 0.5))
	for i in pts.size() - 1:
		ln(pts[i], pts[i + 1], "snake" if i % 2 == 0 else "snake2", 2.6 - i * 0.22)
	for i in range(1, 5):
		ddot((pts[i] as Vector2).lerp(pts[i + 1], 0.5), 0.5, "snake2")
	# the head, looking along the last stretch of the neck, turned forward
	var nk: Vector2 = pts[5]
	var v: Vector2 = (nk - (pts[4] as Vector2)).normalized()
	v = v.slerp(Vector2(1, 0.35).normalized(), 0.6 - s * 0.3)
	var n := Vector2(v.y, -v.x)
	var hc0 := nk + v * 1.4
	poly([hc0 - v * 1.6 + n * 1.3, hc0 + v * 1.8 + n * 0.7, hc0 + v * 2.6, hc0 + v * 1.8 - n * 0.9, hc0 - v * 1.6 - n * 1.2], "snake")
	ddot(hc0 + n * 0.5, 0.45, "sneye")
	var mouth := hc0 + v * 2.6
	if s > 0.5:
		dpoly([hc0 + v * 0.8 - n * 0.2, mouth, hc0 + v * 1.0 - n * 1.6], "mouth")
		dln(hc0 + v * 1.6, hc0 + v * 1.4 - n * 1.4, "fang", 0.4)
	elif sin(f.t * 5.0) > 0.4:
		dln(mouth, mouth + v * 1.4, "mouth", 0.3)
		dln(mouth + v * 1.4, mouth + v * 2.0 + n * 0.5, "mouth", 0.3)
		dln(mouth + v * 1.4, mouth + v * 2.0 - n * 0.5, "mouth", 0.3)
	snake_pt = mouth


## The goat: its neck out of the middle of the back, the head over the lion's shoulders,
## shaggy and bearded, horns swept back; thrust forward with its mouth open by "goat".
func front() -> void:
	var g := clampf(float(p.get("goat", 0.0)), 0.0, 1.0) * (1.0 - down)
	var root := Vector2(-2.0, cy - bodyh + 1.4)
	var G := root + Vector2(2.4, -8.4).lerp(Vector2(7.0, -7.6), g)
	var ga := lerpf(0.15, 0.55, g) + sin(f.t * 1.8) * 0.04  # the face tips down and forward
	var U := func(x: float, y: float) -> Vector2: return G + Vector2(x, y).rotated(ga)
	ln(root, G + Vector2(-0.6, 0.6), "goat", 4.0)
	for i in 3:
		var at := root.lerp(G, 0.25 + i * 0.25)
		dln(at + Vector2(-1.6, 0.2), at + Vector2(-2.6 - hf * 0.2, 1.4), "goat2", 0.6)
	# the far horn, the head, the beard, the near horn
	ribbon([U.call(-0.4, -1.4), U.call(-2.6, -3.4), U.call(-5.0, -2.8), U.call(-5.8, -0.6)], dk("ghorn", 0.25), 1.2, 0.5)
	poly([U.call(-1.8, -1.4), U.call(1.0, -2.0), U.call(4.6, -0.2), U.call(5.0, 1.2), U.call(2.4, 1.8), U.call(-1.6, 1.4)], "goat")
	var jaw_open := g * 0.5
	if jaw_open > 0.1:
		dpoly([U.call(2.0, 1.2), U.call(5.0, 1.0), U.call(4.4, 1.0 + jaw_open * 3.0)], "mouth")
	poly([U.call(1.6, 1.4), U.call(3.2, 1.6 + jaw_open * 2.0), U.call(2.0, 4.6), U.call(1.2, 2.2)], "goat2")
	poly([U.call(-1.2, -0.4), U.call(-3.4, 0.6), U.call(-1.0, 0.6)], "goat2")
	ribbon([U.call(0.2, -1.6), U.call(-2.2, -3.8), U.call(-4.8, -3.2), U.call(-5.6, -1.0)], "ghorn", 1.4, 0.6)
	dln(U.call(-1.4, -2.6), U.call(-2.0, -3.4), dk("ghorn", -0.3), 0.4)
	if p.get("squint", false) or down > 0.5:
		dln(U.call(0.8, -0.6), U.call(1.8, -0.6), "nose", 0.5)
	else:
		ddot(U.call(1.4, -0.6), 0.55, "eye")
		dln(U.call(1.0, -0.6), U.call(1.9, -0.6), "nose", 0.3)
	ddot(U.call(4.6, 0.2), 0.35, "nose")
	goat_pt = U.call(5.2, 1.0)
	if g > 0.5:
		f._tip = tp(goat_pt)
	elif clampf(float(p.get("snake", 0.0)), 0.0, 1.0) > 0.5:
		f._tip = tp(snake_pt)
